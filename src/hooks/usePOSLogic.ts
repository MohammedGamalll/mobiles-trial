import { useEffect, useRef, useState } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import { useApp } from "../context";
import { get, post } from "../lib/api";
import { apiMessage } from "../lib/errors";
import { playSound } from "../lib/sounds";
import { parsePageSize } from "../components/PageSizeControl";
import { textMatches } from "../lib/keyboard-ar";

export const OPEN_HELD_STATUSES = ["held", "quote", "order"] as const;

export function isOpenHeld(status?: string) {
  return (OPEN_HELD_STATUSES as readonly string[]).includes(String(status || ""));
}

const POS_RESUME_KEY = "motamayez_pos_resume";

export function rememberResumeInvoice(id: number) {
  if (!id) return;
  try { sessionStorage.setItem(POS_RESUME_KEY, String(id)); } catch { /* ignore */ }
}

export function clearResumeInvoice() {
  try { sessionStorage.removeItem(POS_RESUME_KEY); } catch { /* ignore */ }
}

function peekResumeInvoice() {
  try { return Number(sessionStorage.getItem(POS_RESUME_KEY) || 0) || 0; } catch { return 0; }
}

function newClientToken() {
  return globalThis.crypto?.randomUUID?.() || `t-${Date.now()}-${Math.random().toString(36).slice(2)}`;
}

export type Unit = { id?: number; name: string; factor: number; barcode?: string; selling_price: number; is_base?: number };

export type Product = {
  id: number;
  name_ar: string;
  name_en: string;
  sku: string;
  barcode?: string;
  extra_code1?: string;
  extra_code2?: string;
  selling_price: number;
  wholesale_price: number;
  min_selling_price: number;
  price_2?: number;
  price_3?: number;
  price_4?: number;
  discount_pct?: number;
  available: number;
  stock_status: string;
  brand_id?: number;
  brand_ar?: string;
  brand_en?: string;
  part_type_id?: number;
  part_type_ar?: string;
  part_type_en?: string;
  category_ar?: string;
  category_en?: string;
  quality?: string;
  location_name?: string;
  warehouse?: string;
  rack?: string;
  shelf?: string;
  drawer?: string;
  box?: string;
  supplier_name?: string;
  last_supplier_name?: string;
  current_stock?: number;
  reserved_stock?: string | number;
  purchase_price?: number;
  last_purchase_price?: number;
  models?: { name: string }[];
  kind?: string;
  track_serial?: number;
  no_qty?: number;
  quick_list?: number;
  non_stock?: number;
  unit?: string;
  units?: Unit[];
  image_url?: string;
};

export type Line = Product & {
  qty: number;
  unit_price: number;
  discount: number;
  batch_id: number | null;
  serials: string[];
  unit_name: string;
  unit_factor: number;
};

export type PartyKind = "customer" | "supplier" | "agent";

function todayIso() {
  return new Date().toLocaleDateString("en-CA", { timeZone: "Africa/Cairo" });
}

function printedItems(items: any[] | undefined, lines: Line[]) {
  const rows = items?.length ? items : lines;
  return rows.map((it: any) => {
    const pid = Number(it.product_id || it.id || 0);
    const line = lines.find((l) => Number(l.id) === pid);
    if (!line) return it;
    return {
      ...it,
      product_name: it.product_name || line.name_ar,
      name_ar: it.name_ar || line.name_ar,
      name_en: it.name_en || line.name_en,
      quality: it.quality || line.quality || null,
      category_ar: it.category_ar || line.category_ar || null,
      category_en: it.category_en || line.category_en || null,
      part_type_ar: it.part_type_ar || line.part_type_ar || null,
      part_type_en: it.part_type_en || line.part_type_en || null,
      brand_ar: it.brand_ar || line.brand_ar || null,
      brand_en: it.brand_en || line.brand_en || null,
      supplier_name: it.supplier_name || line.supplier_name || null,
      last_supplier_name: it.last_supplier_name || line.last_supplier_name || null,
    };
  });
}

export function usePOSLogic(variant: "modern" | "classic" = "modern") {
  const { tr, lang, lookups, can, settings, branchId, warehouseId, refreshLookups } = useApp();
  const showCost = can("costs.view");
  const nav = useNavigate();
  const [params, setParams] = useSearchParams();
  const quoteMode = params.get("mode") === "quote";
  const [q, setQ] = useState("");
  const [catalog, setCatalog] = useState<Product[]>([]);
  const [typeFilter, setTypeFilter] = useState<number | "">("");
  const [kindFilter, setKindFilter] = useState<"" | "product" | "service">("");
  const [cart, setCart] = useState<Line[]>([]);
  const [sel, setSel] = useState(0);
  const [type, setType] = useState<"normal" | "delivery">("normal");
  const [customerQ, setCustomerQ] = useState("");
  const [customers, setCustomers] = useState<any[]>([]);
  const [custPool, setCustPool] = useState<any[]>([]);
  const [custListOpen, setCustListOpen] = useState(false);
  const [customer, setCustomer] = useState<any>(null);
  const [walkIn, setWalkIn] = useState("");
  const [method, setMethod] = useState("cash");
  const [cashAccountId, setCashAccountId] = useState<number | "">("");
  const [agentId, setAgentId] = useState<number | "">("");
  const [address, setAddress] = useState("");
  const [area, setArea] = useState("");
  const [time, setTime] = useState("");
  const [paid, setPaid] = useState(0);
  const [discount, setDiscount] = useState(0);
  const [discMode, setDiscMode] = useState<"egp" | "pct">("egp");
  const [invDate, setInvDate] = useState(todayIso());
  const [extrasOpen, setExtrasOpen] = useState(false);
  const [extraAmount, setExtraAmount] = useState(0);
  const [notes, setNotes] = useState("");
  const [due, setDue] = useState("");
  const [taxOn, setTaxOn] = useState(settings.tax_enabled === "1");
  const [taxRate, setTaxRate] = useState(Number(settings.tax_rate || 14));
  const [pays, setPays] = useState<{ method: string; amount: number }[]>([]);
  const [held, setHeld] = useState<any[]>([]);
  const [heldOpen, setHeldOpen] = useState(false);
  const [heldTab, setHeldTab] = useState<"held" | "print" | "wa">("held");
  const [todayInv, setTodayInv] = useState<any[]>([]);
  const [todayStats, setTodayStats] = useState({ sales_today: 0, collected_today: 0, credit_today: 0, invoices_today: 0, expenses_today: 0, expected_cash: 0 });
  const [stockTick, setStockTick] = useState(0);
  const [doneOpen, setDoneOpen] = useState(false);
  const [doneInv, setDoneInv] = useState<any>(null);
  const [waOpen, setWaOpen] = useState(false);
  const [waPreview, setWaPreview] = useState<any>(null);
  const [waMsg, setWaMsg] = useState("");
  const [printSnap, setPrintSnap] = useState<any | null>(null);
  const [holdPrintTick, setHoldPrintTick] = useState(0);
  const [salePrintTick, setSalePrintTick] = useState(0);
  const [holdShare, setHoldShare] = useState<any>(null);
  const [courierGate, setCourierGate] = useState<any>(null);
  const [brandFilter, setBrandFilter] = useState<number | "">("");
  const [catFilter, setCatFilter] = useState<number | "">("");
  const [picked, setPicked] = useState<number | null>(null);
  const [clock, setClock] = useState(() => new Date());
  const [offers, setOffers] = useState<any[]>([]);
  const [listId, setListId] = useState<number | "">("");
  const [err, setErr] = useState("");
  const [busy, setBusy] = useState(false);
  const [custOpen, setCustOpen] = useState(false);
  const [retOpen, setRetOpen] = useState(false);
  const [retNo, setRetNo] = useState("");
  const [retInv, setRetInv] = useState<any>(null);
  const [retItems, setRetItems] = useState<any[]>([]);
  const [newCust, setNewCust] = useState({ name: "", phone: "", address: "", area: "" });
  const [qtyField, setQtyField] = useState(1);
  const [priceField, setPriceField] = useState("");
  const [partyKind, setPartyKind] = useState<PartyKind>("customer");
  const [accountCode, setAccountCode] = useState("");
  const [suppliers, setSuppliers] = useState<any[]>([]);
  const [supplier, setSupplier] = useState<any>(null);
  const [forceGoods, setForceGoods] = useState(false);
  const [catalogLoading, setCatalogLoading] = useState(true);
  const [columnFilters, setColumnFilters] = useState<Record<string, string>>({});
  const [facets, setFacets] = useState<Record<string, string[]>>({});
  const [catalogError, setCatalogError] = useState("");
  const [catalogPage, setCatalogPage] = useState(1);
  const [catalogTotal, setCatalogTotal] = useState(0);
  const [catalogPageSize, setCatalogPageSizeState] = useState(() => {
    try {
      return parsePageSize(localStorage.getItem("motamayez_pos_page_size"), 50);
    } catch {
      return 50;
    }
  });
  function setColumnFilter(col: string, value: string) {
    setColumnFilters((prev) => {
      const next = { ...prev };
      if (value) next[col] = value;
      else delete next[col];
      return next;
    });
  }
  function setCatalogPageSize(n: number) {
    setCatalogPageSizeState(n);
    setCatalogPage(1);
    try { localStorage.setItem("motamayez_pos_page_size", String(n)); } catch { /* ignore */ }
  }
  const heldFromUrl = Number(params.get("held") || 0) || 0;
  const [resumeInvoiceId, setResumeInvoiceId] = useState<number | null>(heldFromUrl || null);
  const resumeRef = useRef<number | null>(heldFromUrl || null);
  const resumeReadyRef = useRef(false);
  const clientTokenRef = useRef(newClientToken());
  const [resuming, setResuming] = useState(false);
  const searchRef = useRef<HTMLInputElement>(null);
  const customerRef = useRef<HTMLInputElement>(null);
  const qtyRef = useRef<HTMLInputElement>(null);
  const priceRef = useRef<HTMLInputElement>(null);
  const extraRef = useRef<HTMLInputElement>(null);
  const custBlurRef = useRef<number>(0);
  const catalogRef = useRef<Product[]>([]);
  const browseRef = useRef<Product[]>([]);
  const pickedRef = useRef<number | null>(null);
  const pickRef = useRef<(p: Product) => void>(() => {});
  useEffect(() => {
    get<{ data: any[] }>("/api/offers").then((r) => setOffers(r.data || [])).catch(() => {});
    get<Record<string, string[]>>("/api/products/facets").then((r) => setFacets(r || {})).catch(() => {});
    searchRef.current?.focus();
  }, [listId]);

  useEffect(() => {
    const t = setInterval(() => setClock(new Date()), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    setCatalogPage(1);
  }, [q, listId, kindFilter, typeFilter, brandFilter, catFilter, warehouseId, columnFilters]);

  useEffect(() => {
    let live = true;
    const t = setTimeout(() => {
      const p = new URLSearchParams();
      p.set("page", String(catalogPage));
      p.set("pageSize", String(catalogPageSize));
      p.set("active", "1");
      p.set("pos", "1");
      if (listId) p.set("price_list_id", String(listId));
      if (q.trim()) p.set("q", q.trim());
      if (kindFilter) p.set("kind", kindFilter);
      if (typeFilter) p.set("part_type_id", String(typeFilter));
      if (brandFilter) p.set("brand_id", String(brandFilter));
      if (catFilter) p.set("category_id", String(catFilter));
      if (warehouseId) p.set("location_id", String(warehouseId));
      for (const [key, value] of Object.entries(columnFilters)) {
        if (value) p.set(`hf_${key}`, value);
      }
      setCatalogLoading(true);
      setCatalogError("");
      get<{ data: Product[]; total?: number }>(`/api/products?${p}`).then((r) => {
        if (!live) return;
        setCatalog(r.data || []);
        setCatalogTotal(Number(r.total) || 0);
      }).catch((e) => {
        if (!live) return;
        setCatalogError(apiMessage(tr, e));
        setCatalogTotal(0);
      }).finally(() => {
        if (live) setCatalogLoading(false);
      });
    }, 250);
    return () => { live = false; clearTimeout(t); };
  }, [q, listId, kindFilter, typeFilter, brandFilter, catFilter, stockTick, warehouseId, catalogPage, catalogPageSize, columnFilters, tr]);

  useEffect(() => {
    const heldId = Number(params.get("held") || 0);
    if (!heldId) return;
    beginResumeHeld(heldId);
    let live = true;
    get<{ data: any }>(`/api/invoices/${heldId}`).then((r) => {
      if (!live) return;
      const inv = r.data;
      if (!["held", "quote", "order"].includes(inv?.status)) {
        resumeReadyRef.current = false;
        resumeRef.current = null;
        setResumeInvoiceId(null);
        clearResumeInvoice();
        setResuming(false);
        setErr(apiMessage(tr, { message: "not_held" }));
        return;
      }
      setType(inv.type === "delivery" ? "delivery" : "normal");
      setDiscount(inv.discount || 0);
      setDiscMode("egp");
      setExtraAmount(Number(inv.extra_amount || 0));
      setNotes(inv.notes || "");
      setForceGoods(true);
      if (inv.customer_id) {
        setCustomer({
          id: inv.customer_id,
          name: inv.customer_name,
          phone: inv.customer_phone,
          whatsapp: inv.customer_whatsapp,
          address: inv.address,
          area: inv.area,
        });
        setCustomerQ("");
        setWalkIn("");
      } else {
        setCustomer(null);
        setWalkIn(inv.customer_name || "");
        setCustomerQ(inv.customer_name || "");
      }
      setAddress(inv.address || "");
      setArea(inv.area || "");
      setAgentId(inv.delivery_agent_id || "");
      setMethod(inv.payment_method === "credit" ? "credit" : (inv.payment_method || "cash"));
      setCart((inv.items || []).map((it: any) => {
        const pid = Number(it.product_id || 0);
        const cat = catalogRef.current.find((p) => p.id === pid);
        return {
          ...(cat || {
            name_ar: it.product_name,
            name_en: it.product_name,
            sku: it.sku,
            selling_price: it.unit_price,
            wholesale_price: it.unit_price,
            min_selling_price: 0,
            available: 9999,
            stock_status: "in",
            kind: it.item_kind,
          }),
          id: pid,
          name_ar: it.product_name || cat?.name_ar || "",
          name_en: it.product_name || cat?.name_en || "",
          sku: it.sku || cat?.sku || "",
          qty: Number(it.quantity) || 0,
          unit_price: Number(it.unit_price) || 0,
          discount: it.discount || 0,
          quality: it.quality || cat?.quality,
          category_ar: it.category_ar || cat?.category_ar,
          category_en: it.category_en || cat?.category_en,
          part_type_ar: it.part_type_ar || cat?.part_type_ar,
          part_type_en: it.part_type_en || cat?.part_type_en,
          brand_ar: it.brand_ar || cat?.brand_ar,
          brand_en: it.brand_en || cat?.brand_en,
          supplier_name: it.supplier_name || cat?.supplier_name,
          last_supplier_name: it.last_supplier_name || cat?.last_supplier_name,
          batch_id: null,
          serials: [],
          unit_name: it.unit_name || cat?.unit || "",
          unit_factor: Number(it.unit_factor || cat?.units?.[0]?.factor || 1) || 1,
        };
      }));
      resumeReadyRef.current = true;
      setResuming(false);
    }).catch((e) => {
      if (!live) return;
      resumeReadyRef.current = false;
      resumeRef.current = null;
      setResumeInvoiceId(null);
      clearResumeInvoice();
      setResuming(false);
      setErr(apiMessage(tr, e));
    });
    return () => { live = false; };
  }, [params.get("held")]);

  const exchangeMode = params.get("exchange") === "1";

  useEffect(() => {
    if (params.get("held")) return;
    const cid = Number(params.get("customer") || 0);
    const walk = String(params.get("walkin") || "").trim();
    if (!cid && !walk && !exchangeMode) return;
    if (exchangeMode) {
      setPartyKind("customer");
      setNotes((n) => n || "exchange");
    }
    if (walk && !cid) {
      setCustomer(null);
      setWalkIn(walk);
      setCustomerQ(walk);
    }
    if (!cid) return;
    let live = true;
    get<{ data: any }>(`/api/customers/${cid}`).then((r) => {
      if (!live || !r.data?.id) return;
      setPartyKind("customer");
      setCustomer(r.data);
      setCustomerQ("");
      setWalkIn("");
      setAccountCode(String(r.data.id));
      setAddress(r.data.address || "");
      setArea(r.data.area || "");
      if (r.data.price_list_id) setListId(Number(r.data.price_list_id));
    }).catch(() => {});
    return () => { live = false; };
  }, [params.get("customer"), params.get("walkin"), params.get("exchange")]);

  useEffect(() => {
    get<{ data: any[] }>("/api/customers?pageSize=80").then((r) => {
      const rows = r.data || [];
      setCustPool(rows);
      setCustomers(rows);
    }).catch(() => {});
    get<{ data: any[] }>("/api/suppliers?pageSize=80").then((r) => setSuppliers(r.data || [])).catch(() => {});
  }, []);

  useEffect(() => {
    if (!custListOpen) return;
    const qv = customerQ.trim();
    if (partyKind === "supplier") {
      if (!qv) return;
      const tmr = setTimeout(() => {
        get<{ data: any[] }>(`/api/suppliers?pageSize=50&q=${encodeURIComponent(qv)}`).then((r) => setSuppliers(r.data || [])).catch(() => {});
      }, 200);
      return () => clearTimeout(tmr);
    }
    const local = qv
      ? custPool.filter((c) => [c.name, c.phone, c.whatsapp, c.area, c.city, String(c.id)].some((v) => textMatches(v, qv)))
      : custPool;
    setCustomers(local);
    if (!qv) return;
    const tmr = setTimeout(() => {
      get<{ data: any[] }>(`/api/customers?pageSize=50&q=${encodeURIComponent(qv)}`).then((r) => setCustomers(r.data || local)).catch(() => {});
    }, 200);
    return () => clearTimeout(tmr);
  }, [customerQ, custListOpen, custPool, partyKind]);

  const visible = catalog;

  function offerDisc(productId: number, qty: number, price: number) {
    const hit = offers.filter((o) => Number(o.product_id) === productId && qty >= Number(o.min_qty)).sort((a, b) => Number(b.min_qty) - Number(a.min_qty))[0];
    if (!hit) return 0;
    const base = qty * price;
    return hit.discount_type === "fixed" ? Number(hit.discount_value) : Math.round((base * Number(hit.discount_value)) / 100 * 100) / 100;
  }

  function unitForScan(p: Product, scan: string): Unit | undefined {
    const s = scan.trim();
    return (p.units || []).find((u) => u.barcode && u.barcode === s);
  }

  function pickPrice(p: Product, unit?: Unit) {
    if (unit && Number(unit.selling_price) > 0) return Number(unit.selling_price);
    let price = Number(p.selling_price || 0);
    if (customer?.discount_pct) price = Math.round(price * (1 - Number(customer.discount_pct) / 100) * 100) / 100;
    if (p.discount_pct) price = Math.round(price * (1 - Number(p.discount_pct) / 100) * 100) / 100;
    return price;
  }

  function pickProduct(p: Product) {
    setPicked(p.id);
    setQtyField((n) => n || 1);
    setPriceField(String(pickPrice(p)));
  }

  function locLines(p: Product) {
    const rows: string[] = [];
    if (p.warehouse) rows.push(`${tr("warehouse")}: ${p.warehouse}`);
    if (p.drawer) rows.push(`${tr("bay")}: ${p.drawer}`);
    if (p.rack) rows.push(`${tr("locRack")}: ${p.rack}`);
    if (p.shelf) rows.push(`${tr("locColumn")}: ${p.shelf}`);
    if (p.box) rows.push(`${tr("box")}: ${p.box}`);
    return rows;
  }

  function canSell(p: Product) {
    return p.kind === "service" || !!p.non_stock || Number(p.available) > 0;
  }

  function add(p: Product, opts?: { qty?: number; price?: number; unit?: Unit }) {
    const cap = p.kind === "service" || p.non_stock ? 9999 : p.available;
    if (cap <= 0 && !p.non_stock) {
      playSound("err");
      setErr(tr("insufficient"));
      return;
    }
    const unit = opts?.unit;
    const qtyAdd = p.no_qty ? 1 : Math.max(1, Number(opts?.qty || qtyField || 1));
    const price = opts?.price != null && opts.price !== 0 ? Number(opts.price) : (priceField ? Number(priceField) : pickPrice(p, unit));
    setForceGoods(true);
    setCart((prev) => {
      const i = prev.findIndex((x) => x.id === p.id && x.unit_factor === (unit?.factor || x.unit_factor || 1) && x.unit_name === (unit?.name || x.unit_name || ""));
      if (i >= 0 && !p.track_serial) {
        const next = [...prev];
        const qty = Math.min(next[i].qty + qtyAdd, cap);
        next[i] = { ...next[i], qty, unit_price: price || next[i].unit_price, discount: offerDisc(p.id, qty, price || next[i].unit_price) };
        setSel(i);
        return next;
      }
      const line: Line = {
        ...p,
        qty: Math.min(qtyAdd, cap),
        unit_price: price,
        discount: offerDisc(p.id, qtyAdd, price),
        batch_id: null,
        serials: [],
        unit_name: unit?.name || p.unit || "",
        unit_factor: Number(unit?.factor || 1) || 1,
      };
      setSel(prev.length);
      return [...prev, line];
    });
    playSound("ok");
    setErr("");
    if (settings.use_last_customer_price === "1" && customer?.id && !opts?.price && !priceField) {
      get<{ price: number | null }>(`/api/invoices/last-price?customer_id=${customer.id}&product_id=${p.id}`).then((r) => {
        if (r.price == null) return;
        setCart((c) => c.map((x) => (x.id === p.id ? { ...x, unit_price: Number(r.price) } : x)));
      }).catch(() => {});
    }
    setQ("");
    setQtyField(1);
    setPriceField("");
    searchRef.current?.focus();
  }

  function addFromSearch() {
    const scan = q.trim();
    const list = browseRef.current.length ? browseRef.current : visible;
    const matchesScan = (p: Product) =>
      p.sku === scan || p.barcode === scan || p.extra_code1 === scan || p.extra_code2 === scan
      || (p.units || []).some((u) => u.barcode === scan);
    if (scan) {
      const exact = list.find(matchesScan) || visible.find(matchesScan);
      if (exact) {
        add(exact, { unit: unitForScan(exact, scan), qty: qtyField, price: priceField ? Number(priceField) : undefined });
        return;
      }
    }
    const chosen = list.find((x) => x.id === picked) || (scan ? list[0] : null);
    if (!chosen) {
      if (!scan) setForceGoods(true);
      else {
        playSound("err");
        setErr(tr("productNotFound"));
      }
      return;
    }
    add(chosen, { qty: qtyField, price: priceField ? Number(priceField) : undefined });
  }

  function addPicked() {
    addFromSearch();
  }

  function beginResumeHeld(id: number) {
    const n = Number(id) || 0;
    if (!n) return;
    resumeRef.current = n;
    resumeReadyRef.current = false;
    setResumeInvoiceId(n);
    rememberResumeInvoice(n);
    setCart([]);
    setResuming(true);
    setErr("");
  }

  function clearHeldQuery() {
    if (!params.get("held")) return;
    const next = new URLSearchParams(params);
    next.delete("held");
    setParams(next, { replace: true });
  }

  function clearCart() {
    setCart([]);
    setDiscount(0);
    setDiscMode("egp");
    setExtraAmount(0);
    setNotes("");
    setPaid(0);
    setPays([]);
    setErr("");
    setSel(0);
    setForceGoods(false);
    setPicked(null);
    resumeRef.current = null;
    resumeReadyRef.current = false;
    setResumeInvoiceId(null);
    setResuming(false);
    clearResumeInvoice();
    clearHeldQuery();
    searchRef.current?.focus();
  }

  const subtotal = cart.reduce((s, l) => s + l.qty * l.unit_price, 0);
  const lineDisc = cart.reduce((s, l) => s + l.discount, 0);
  const discAmt = discMode === "pct"
    ? Math.round((subtotal * Number(discount || 0) / 100) * 100) / 100
    : Number(discount || 0);
  const taxAmount = taxOn ? Math.round(Math.max(0, subtotal - discAmt - lineDisc) * (taxRate / 100) * 100) / 100 : 0;
  const total = Math.max(0, subtotal - discAmt - lineDisc + taxAmount + Number(extraAmount || 0));
  const splitPaid = pays.reduce((s, p) => s + (Number(p.amount) || 0), 0);
  const remaining = method === "credit" || type === "delivery" || pays.length
    ? Math.max(0, total - (splitPaid || paid))
    : Math.max(0, total - (paid || total));
  const creditNeedCustomer = method === "credit" && !customer && !quoteMode;
  const paidInvalid = method === "credit" && (Number(paid) < 0 || Number(paid) > total + 0.001);

  function setPayMethod(next: string) {
    setMethod((cur) => {
      if (next === "credit" && cur !== "credit") setPaid(0);
      return next;
    });
  }
  const printRows = printSnap?.items || cart;
  const printTotal = printSnap?.total ?? total;
  const printExtra = Number(printSnap?.extra_amount ?? printSnap?.extra ?? extraAmount ?? 0);
  const agentRow = (lookups?.delivery_agents || []).find((a) => a.id === agentId);
  const printInvoice = printSnap || {
    number: doneInv?.number,
    date: doneInv?.date || invDate,
    type,
    items: cart,
    subtotal,
    discount: discAmt,
    tax_amount: taxAmount,
    tax_rate: taxOn ? taxRate : 0,
    extra_amount: Number(extraAmount || 0),
    total,
    paid: splitPaid || paid,
    remaining,
    notes,
    payment_method: method,
    customer_name: customer?.name || walkIn || customerQ,
    customer_phone: customer?.phone || newCust.phone,
    customer_whatsapp: customer?.whatsapp || customer?.phone || newCust.phone,
    address: address || customer?.address,
    area: area || customer?.area,
    city: (customer as { city?: string } | null)?.city,
    delivery_agent_name: agentRow?.name,
    delivery_agent_code: agentRow?.code,
    delivery_agent_phone: (agentRow as { phone?: string } | undefined)?.phone,
    expected_delivery_time: time,
  };
  const cartModelNames = new Set(cart.flatMap((l) => (l.models || []).map((m) => m.name)));
  const related = visible.filter((p) => !cart.some((c) => c.id === p.id) && (p.models || []).some((m) => cartModelNames.has(m.name))).slice(0, 8);
  const waEnabled = settings.whatsapp_enabled !== "0";
  const showGoods = forceGoods || !!q.trim() || cart.length > 0;
  const cartQty = (id: number) => cart.filter((l) => l.id === id).reduce((s, l) => s + l.qty, 0);

  async function loadToday() {
    const r = await get<{
      sales_today: number;
      collected_today: number;
      credit_today: number;
      invoices_today: number;
      expenses_today?: number;
      expected_cash?: number;
      invoices: any[];
    }>(await (async () => {
      const cur = await get<{ shift?: { id: number } | null }>("/api/shifts/current").catch(() => ({ shift: null }));
      return cur.shift?.id ? `/api/pos/today?shift_id=${cur.shift.id}` : "/api/pos/today";
    })());
    setTodayStats({
      sales_today: Number(r.sales_today) || 0,
      collected_today: Number(r.collected_today) || 0,
      credit_today: Number(r.credit_today) || 0,
      invoices_today: Number(r.invoices_today) || 0,
      expenses_today: Number(r.expenses_today) || 0,
      expected_cash: Number(r.expected_cash) || 0,
    });
    setTodayInv(r.invoices || []);
  }

  async function loadHeldList() {
    const qs = "pageSize=200&period=all";
    const [heldInv, quoteInv, orderInv, todayInvRes] = await Promise.all([
      get<{ data: any[] }>(`/api/invoices?status=held&${qs}`),
      get<{ data: any[] }>(`/api/invoices?status=quote&${qs}`),
      get<{ data: any[] }>(`/api/invoices?status=order&${qs}`),
      get<{ data: any[] }>("/api/invoices?period=today&pageSize=200"),
    ]);
    const skip = new Set(["cancelled", "void", "draft"]);
    const byId = new Map<number, any>();
    for (const row of [...(heldInv.data || []), ...(quoteInv.data || []), ...(orderInv.data || []), ...(todayInvRes.data || [])]) {
      if (!row?.id || skip.has(String(row.status || ""))) continue;
      const prev = byId.get(row.id);
      if (!prev || isOpenHeld(row.status)) byId.set(row.id, row);
    }
    const all = [...byId.values()];
    const open = all.filter((r) => isOpenHeld(r.status)).sort((a, b) => Number(b.id) - Number(a.id));
    const closed = all.filter((r) => !isOpenHeld(r.status)).sort((a, b) => Number(b.id) - Number(a.id));
    setHeld([...open, ...closed]);
  }

  useEffect(() => {
    loadToday().catch(() => {});
    loadHeldList().catch(() => {});
  }, []);

  async function openHeld() {
    await loadHeldList().catch(() => {});
    await loadToday().catch(() => {});
    setHeldTab("held");
    setHeldOpen(true);
  }

  async function cancelHeld(id: number) {
    try {
      await post(`/api/invoices/${id}/cancel`);
      await loadHeldList();
      await loadToday().catch(() => {});
    } catch (e) {
      setErr(apiMessage(tr, e));
    }
  }

  function openCourierGate(inv: any) {
    const agent = Number(inv?.delivery_agent_id || 0);
    if (!agent) return false;
    setCourierGate({
      invoiceId: Number(inv.id),
      agentId: agent,
      number: inv.number || "",
      total: Number(inv.total || 0),
      phone: inv.customer_phone || inv.customer_whatsapp || "",
      customerName: inv.customer_name || "",
      outcome: "delivered",
      collected: Number(inv.remaining > 0 ? inv.remaining : inv.total || 0),
      rating: 5,
      onTime: true,
      chargeTo: "courier",
    });
    return true;
  }

  function shareSale(inv: any) {
    const phone = inv?.customer_phone || inv?.customer_whatsapp;
    if (!phone) return;
    setHoldShare({ ...inv, customer_phone: phone, title: "فاتورة بيع" });
  }

  function printSale(inv: any) {
    setPrintSnap({ ...(inv || {}), print_title: inv?.print_title });
    setSalePrintTick((n) => n + 1);
  }

  async function saveCourierGate() {
    if (!courierGate) return;
    setBusy(true);
    setErr("");
    try {
      if (!courierGate.settled) {
        await post("/api/delivery/settle", {
          delivery_agent_id: courierGate.agentId,
          cash_account_id: cashAccountId || null,
          orders: [{
            invoice_id: courierGate.invoiceId,
            outcome: courierGate.outcome,
            collected: courierGate.outcome === "delivered" ? Number(courierGate.collected || 0) : 0,
            charge_to: courierGate.chargeTo,
            cash_account_id: cashAccountId || null,
          }],
        });
        setCourierGate({ ...courierGate, settled: true });
      }
      await post("/api/delivery/ratings", {
        agent_id: courierGate.agentId,
        invoice_id: courierGate.invoiceId,
        rating: courierGate.rating,
        on_time: courierGate.onTime ? 1 : 0,
      });
      const fresh = await get<{ data: any }>(`/api/invoices/${courierGate.invoiceId}`);
      const data = { ...(fresh.data || {}), title: "فاتورة بيع" };
      printSale(data);
      shareSale(data);
      setCourierGate(null);
      setHeldOpen(false);
      setStockTick((n) => n + 1);
      await loadHeldList().catch(() => {});
      await loadToday().catch(() => {});
      playSound("done");
    } catch (e) {
      playSound("err");
      setErr(apiMessage(tr, e));
    } finally {
      setBusy(false);
    }
  }

  async function finalizeHeld(id: number, mode: "pay" | "credit" = "pay") {
    const row = held.find((h) => Number(h.id) === id);
    if (row && openCourierGate(row)) {
      setHeldOpen(false);
      return;
    }
    setBusy(true);
    setErr("");
    try {
      const res = await post<{ data: any }>(`/api/invoices/${id}/finalize`, mode === "credit"
        ? { payment_method: "credit", unpaid: true, paid: 0, cash_account_id: cashAccountId || null }
        : { payment_method: "cash", cash_account_id: cashAccountId || null });
      const data = { ...(res.data || {}), title: "فاتورة بيع" };
      printSale(data);
      shareSale(data);
      setDoneInv(res.data);
      setDoneOpen(true);
      playSound("done");
      setStockTick((n) => n + 1);
      await loadHeldList();
      await loadToday().catch(() => {});
    } catch (e) {
      playSound("err");
      setErr(apiMessage(tr, e));
    } finally {
      setBusy(false);
    }
  }

  async function previewWa(invoiceId: number) {
    try {
      const r = await get<any>(`/api/invoices/${invoiceId}/whatsapp?type=invoice_created&lang=${lang}`);
      setWaPreview({ ...r, invoice_id: invoiceId });
      setWaMsg(r.message || "");
      setWaOpen(true);
    } catch (e) {
      playSound("err");
      setErr(apiMessage(tr, e));
    }
  }

  function cartItems() {
    return cart.map((l) => ({
      product_id: l.id,
      quantity: l.qty,
      unit_price: l.unit_price,
      discount: l.discount,
      batch_id: l.batch_id,
      serials: l.serials,
      unit_name: l.unit_name,
      unit_factor: l.unit_factor,
    }));
  }

  async function ensureCustomerForCredit() {
    if (customer?.id) return customer;
    const typed = String(walkIn || customerQ || newCust.name || "").trim();
    if (typed) {
      const hit = [...customers, ...custPool].find((c) => String(c.name || "").trim().toLowerCase() === typed.toLowerCase());
      if (hit?.id) {
        applyParty(hit, "customer");
        return hit;
      }
    }
    if (!typed) return null;
    const r = await post<{ id: number }>("/api/customers", {
      name: typed,
      phone: newCust.phone || null,
      address: address || newCust.address || null,
      area: area || newCust.area || null,
      payment_terms: "credit",
      account_kind: "credit",
    });
    const created = {
      id: r.id,
      name: typed,
      phone: newCust.phone,
      address,
      area,
      whatsapp: newCust.phone,
      current_balance: 0,
      payment_terms: "credit",
    };
    setCustomer(created);
    setCustomerQ("");
    setWalkIn("");
    setCustPool((rows) => [created, ...rows]);
    setCustomers((rows) => [created, ...rows]);
    return created;
  }

  async function submitCredit(opts?: { print?: boolean }) {
    setMethod("credit");
    const downPayment = paid;
    let party = customer;
    try {
      party = await ensureCustomerForCredit();
    } catch (e) {
      playSound("err");
      setErr(apiMessage(tr, e));
      setCustListOpen(true);
      return;
    }
    if (!party?.id) {
      playSound("err");
      setErr(tr("errCustomerRequired"));
      setCustListOpen(true);
      return;
    }
    await submit({ method: "credit", paid: downPayment, customer: party, print: opts?.print });
  }

  async function submit(opts?: { paid?: number; method?: string; hold?: boolean; quote?: boolean; order?: boolean; print?: boolean; customer?: any }) {
    const payMethod = opts?.method ?? method;
    const party = opts?.customer ?? customer;
    if (payMethod === "credit" && !party && !opts?.hold && !opts?.quote && !opts?.order && type !== "delivery") {
      playSound("err");
      setErr(tr("errCustomerRequired"));
      return;
    }
    const paidAmt = opts?.paid ?? paid;
    const asQuote = !!(opts?.quote || quoteMode);
    const deliveryHold = type === "delivery" && !asQuote && !opts?.order;
    if ((opts?.hold || deliveryHold) && !Number(agentId)) {
      playSound("err");
      setErr(tr("errCourierRequired"));
      return;
    }
    if (payMethod === "credit" && !opts?.hold && !asQuote && !opts?.order && (Number(paidAmt) < 0 || Number(paidAmt) > total + 0.001)) {
      playSound("err");
      setErr(tr("errPaidRange"));
      return;
    }
    const cashOut = splitPaid || paidAmt || 0;
    if (!opts?.hold && !asQuote && !opts?.order && cashOut > total + 0.001 && !party && type !== "delivery") {
      playSound("err");
      setErr(tr("errCustomerRequired"));
      return;
    }
    setBusy(true);
    setErr("");
    const resumeId = resumeReadyRef.current ? (Number(resumeRef.current || resumeInvoiceId || 0) || 0) : 0;
    try {
      const body = {
        type,
        hold: !!opts?.hold || (type === "delivery" && !asQuote && !opts?.order),
        quote: asQuote && !opts?.hold && !opts?.order,
        order: !!opts?.order,
        reserve: asQuote,
        branch_id: branchId || null,
        customer_id: party?.id || null,
        customer_name: party?.name || walkIn || customerQ || null,
        customer_phone: party?.phone || newCust.phone,
        customer_whatsapp: party?.whatsapp || party?.phone || newCust.phone,
        address: address || party?.address,
        area: area || party?.area,
        delivery_agent_id: type === "delivery" ? agentId || null : null,
        expected_delivery_time: time || null,
        payment_method: payMethod,
        cash_account_id: cashAccountId || null,
        location_id: warehouseId || null,
        extra_amount: extraAmount || 0,
        paid: payMethod === "credit" || type === "delivery" ? (splitPaid || paidAmt) : splitPaid || paidAmt || total,
        surplus_mode: "wallet" as const,
        payments: pays.filter((p) => p.amount > 0),
        tax_rate: taxOn ? taxRate : 0,
        price_list_id: listId || party?.price_list_id || null,
        discount: can("sales.discount") ? discAmt : 0,
        due_date: payMethod === "credit" ? (due || invDate || null) : (due || null),
        notes,
        items: cartItems(),
        resume_id: resumeId || null,
        client_token: clientTokenRef.current,
      };
      const res = await post<{ data: any }>("/api/invoices", body);
      clientTokenRef.current = newClientToken();
      if (opts?.hold) {
        const data = res.data || {};
        const agent = (lookups?.delivery_agents || []).find((a) => a.id === Number(data.delivery_agent_id || agentId || 0));
        const snap = {
          ...data,
          print_title: "فاتورة معلقة / بيان أسعار",
          items: printedItems(data.items, cart),
          customer_name: data.customer_name || party?.name || walkIn || customerQ,
          customer_phone: data.customer_phone || party?.phone || newCust.phone,
          customer_whatsapp: data.customer_whatsapp || party?.whatsapp || party?.phone || newCust.phone,
          delivery_agent_name: data.delivery_agent_name || agent?.name || null,
          delivery_agent_code: data.delivery_agent_code || agent?.code || null,
          delivery_agent_phone: data.delivery_agent_phone || agent?.phone || null,
          subtotal: data.subtotal ?? subtotal,
          discount: data.discount ?? discAmt,
          total: data.total ?? total,
        };
        setPrintSnap(snap);
        setHoldPrintTick((n) => n + 1);
        const phone = snap.customer_phone || snap.customer_whatsapp;
        setHoldShare(phone ? snap : null);
        playSound("ok");
        clearCart();
        void loadHeldList();
        return;
      }
      playSound("done");
      const sold = {
        ...(res.data || {}),
        items: printedItems(res.data?.items, cart),
        total: res.data?.total ?? total,
        extra_amount: res.data?.extra_amount ?? Number(extraAmount || 0),
        subtotal: res.data?.subtotal ?? subtotal,
        discount: res.data?.discount ?? discAmt,
        tax_amount: res.data?.tax_amount ?? taxAmount,
        type: res.data?.type || type,
        customer_name: res.data?.customer_name || party?.name || walkIn || customerQ,
        customer_phone: res.data?.customer_phone || party?.phone || newCust.phone,
        customer_whatsapp: res.data?.customer_whatsapp || party?.whatsapp || party?.phone || newCust.phone,
        address: res.data?.address || address || party?.address,
        area: res.data?.area || area || party?.area,
        city: res.data?.city || (party as { city?: string } | null)?.city,
        notes: res.data?.notes || notes,
        payment_method: res.data?.payment_method || payMethod,
        title: "فاتورة بيع",
      };
      setPrintSnap(sold);
      setDoneInv(res.data || sold);
      setStockTick((n) => n + 1);
      await loadToday().catch(() => {});
      if (party?.id) {
        try {
          const fresh = await get<{ data: any }>(`/api/customers/${party.id}`);
          if (fresh.data) setCustomer({ ...party, current_balance: fresh.data.current_balance });
        } catch {
          /* keep prior snapshot */
        }
      }
      clearCart();
      setDoneOpen(true);
      if (opts?.print) setSalePrintTick((n) => n + 1);
      shareSale(sold);
    } catch (e: any) {
      playSound("err");
      setErr(apiMessage(tr, e));
    } finally {
      setBusy(false);
    }
  }

  async function holdInvoice() {
    if (!cart.length || resuming || busy) return;
    if (type === "delivery" && !Number(agentId)) {
      playSound("err");
      setErr(tr("errCourierRequired"));
      return;
    }
    await submit({ hold: true });
  }

  async function submitInvoiceReturn(exchange = false) {
    if (!retInv) return;
    try {
      let lines = retItems.filter((x) => x.qty > 0);
      if (exchange && !lines.length) {
        lines = retItems.filter((x) => x.max > 0).map((x) => ({ ...x, qty: x.max }));
        setRetItems(retItems.map((x) => (x.max > 0 && x.qty <= 0 ? { ...x, qty: x.max } : x)));
      }
      if (!lines.length) {
        playSound("err");
        setErr(tr("errNoItems"));
        return;
      }
      await post(`/api/invoices/${retInv.id}/returns`, {
        reason: exchange ? "exchange" : "",
        items: lines.map((x) => ({ invoice_item_id: x.invoice_item_id, qty: x.qty })),
      });
      playSound("done");
      setStockTick((n) => n + 1);
      await loadToday().catch(() => {});
      if (exchange) {
        if (retInv.customer_id) {
          setPartyKind("customer");
          setCustomer({
            id: retInv.customer_id,
            name: retInv.customer_name,
            phone: retInv.customer_phone,
            whatsapp: retInv.customer_whatsapp,
            address: retInv.address,
            area: retInv.area,
          });
          setCustomerQ("");
          setWalkIn("");
          setAddress(retInv.address || "");
          setArea(retInv.area || "");
        } else if (retInv.customer_name) {
          setCustomer(null);
          setWalkIn(retInv.customer_name);
          setCustomerQ(retInv.customer_name);
        }
        setNotes((n) => n || "exchange");
      }
      setRetOpen(false);
      setRetInv(null);
      setErr("");
      searchRef.current?.focus();
    } catch (e) {
      playSound("err");
      setErr(apiMessage(tr, e));
    }
  }

  async function saveAccount() {
    const name = (newCust.name || customerQ || walkIn || customer?.name || "").trim();
    if (!name) {
      setErr(tr("errNameRequired"));
      return;
    }
    setBusy(true);
    setErr("");
    try {
      if (partyKind === "supplier") {
        const r = await post<{ id: number }>("/api/suppliers", { name, phone: newCust.phone, address });
        setSupplier({ id: r.id, name, phone: newCust.phone, address });
        setWalkIn(name);
        setCustomer(null);
      } else if (partyKind === "agent") {
        const hit = (lookups?.delivery_agents || []).find((a) =>
          a.name === name || String(a.id) === accountCode || a.code === accountCode,
        );
        if (hit) setAgentId(hit.id);
        setWalkIn(name);
      } else {
        const r = await post<{ id: number }>("/api/customers", { name, phone: newCust.phone, address, area });
        setCustomer({ id: r.id, name, phone: newCust.phone, address, area, whatsapp: newCust.phone });
        setCustomerQ("");
        setWalkIn("");
      }
    } catch (e) {
      setErr(apiMessage(tr, e));
    } finally {
      setBusy(false);
    }
  }

  function applyParty(row: any, kind = partyKind) {
    if (kind === "supplier") {
      setSupplier(row);
      setWalkIn(row.name || "");
      setAccountCode(String(row.id || ""));
      setNewCust((c) => ({ ...c, name: row.name || "", phone: row.phone || "", address: row.address || "" }));
      setAddress(row.address || "");
      setCustomer(null);
      return;
    }
    if (kind === "agent") {
      setAgentId(row.id);
      setWalkIn(row.name || "");
      setAccountCode(String(row.code || row.id || ""));
      setNewCust((c) => ({ ...c, name: row.name || "", phone: row.phone || "" }));
      return;
    }
    setCustomer(row);
    setCustomerQ("");
    setWalkIn("");
    setAccountCode(String(row.id || ""));
    setAddress(row.address || "");
    setArea(row.area || "");
    setNewCust({ name: row.name || "", phone: row.phone || "", address: row.address || "", area: row.area || "" });
    if (row.price_list_id) setListId(Number(row.price_list_id));
  }

  const submitRef = useRef(submit);
  submitRef.current = submit;
  const submitCreditRef = useRef(submitCredit);
  submitCreditRef.current = submitCredit;
  const holdRef = useRef(holdInvoice);
  holdRef.current = holdInvoice;
  const cartRef = useRef(cart);
  cartRef.current = cart;
  const selRef = useRef(sel);
  selRef.current = sel;
  catalogRef.current = catalog;
  pickedRef.current = picked;
  pickRef.current = pickProduct;

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const tag = (e.target as HTMLElement)?.tagName;
      if (tag === "TEXTAREA") return;
      if (variant === "classic") {
        if (e.key === "F12") {
          e.preventDefault();
          if (cartRef.current.length) void submitRef.current({ print: true });
        } else if (e.key === "F8") {
          e.preventDefault();
          if (cartRef.current.length) void submitCreditRef.current();
        } else if (e.key === "F11") {
          e.preventDefault();
          if (cartRef.current.length) void submitRef.current({ paid: undefined, method: "cash", print: false });
        } else if (e.key === "F9") {
          e.preventDefault();
          void submitRef.current();
        } else if (e.key === "F10") {
          e.preventDefault();
          clearCart();
        } else if (e.key === "F4") {
          e.preventDefault();
          if (cartRef.current.length) void submitRef.current({ print: true });
          else window.print();
        }
      } else if (e.key === "F12") {
        e.preventDefault();
        clearCart();
      } else if (e.key === "F11") {
        e.preventDefault();
        if (cartRef.current.length) void submitRef.current({ print: true });
      } else if (e.key === "F9") {
        e.preventDefault();
        void submitRef.current();
      } else if (e.key === "F10") {
        e.preventDefault();
        if (cartRef.current.length) void submitRef.current({ print: true });
        else window.print();
      } else if (e.key === "F4") {
        e.preventDefault();
        clearCart();
      }
      if (e.key === "F5") {
        e.preventDefault();
        setExtrasOpen(true);
        setTimeout(() => {
          qtyRef.current?.focus();
          qtyRef.current?.select();
        }, 50);
      } else if (e.key === "F6") {
        e.preventDefault();
        setExtrasOpen(true);
        setTimeout(() => {
          priceRef.current?.focus();
          priceRef.current?.select();
        }, 50);
      } else if (e.key === "F7") {
        e.preventDefault();
        setExtrasOpen(true);
        setTimeout(() => {
          extraRef.current?.focus();
          extraRef.current?.select();
        }, 50);
      } else if (e.key === "F8") {
        e.preventDefault();
        const i = selRef.current;
        setCart((c) => c.filter((_, idx) => idx !== i));
        setSel((s) => Math.max(0, s - 1));
      } else if (e.key === "ArrowDown" || e.key === "ArrowUp") {
        if (tag === "INPUT" && (e.target as HTMLElement) !== searchRef.current) return;
        const list = browseRef.current.length ? browseRef.current : catalogRef.current;
        if (!list.length) return;
        e.preventDefault();
        const idx = list.findIndex((p) => p.id === pickedRef.current);
        const next = idx < 0
          ? (e.key === "ArrowDown" ? 0 : list.length - 1)
          : e.key === "ArrowDown"
            ? (idx + 1) % list.length
            : (idx - 1 + list.length) % list.length;
        const row = list[next];
        if (!row) return;
        pickRef.current(row);
        requestAnimationFrame(() => {
          document.querySelector(`tr[data-pos-row="${row.id}"]`)?.scrollIntoView({ block: "nearest" });
        });
      } else if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "p") {
        e.preventDefault();
        window.print();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [variant]);

  const partyHits = partyKind === "supplier"
    ? suppliers
    : partyKind === "agent"
      ? (lookups?.delivery_agents || []).filter((a) => {
        const qv = customerQ.trim().toLowerCase();
        if (!qv) return true;
        return [a.name, a.code, a.phone, String(a.id)].some((v) => textMatches(v, qv));
      })
      : customers;

  return {
    tr, lang, lookups, can, refreshLookups, nav, quoteMode, exchangeMode, showCost,
    q, setQ, catalog, typeFilter, setTypeFilter, kindFilter, setKindFilter,
    cart, setCart, sel, setSel, type, setType,
    customerQ, setCustomerQ, customers, custListOpen, setCustListOpen,
    customer, setCustomer, walkIn, setWalkIn, method, setMethod: setPayMethod,
    cashAccountId, setCashAccountId, agentId, setAgentId,
    address, setAddress, area, setArea, time, setTime, paid, setPaid,
    discount, setDiscount, discMode, setDiscMode, invDate, setInvDate,
    extrasOpen, setExtrasOpen, extraAmount, setExtraAmount, notes, setNotes,
    due, setDue, taxOn, setTaxOn, taxRate, setTaxRate, pays, setPays,
    held, heldOpenCount: held.filter((h) => isOpenHeld(h.status)).length, heldOpen, setHeldOpen, heldTab, setHeldTab, todayInv, todayStats,
    doneOpen, setDoneOpen, doneInv, waOpen, setWaOpen, waPreview, waMsg, setWaMsg,
    brandFilter, setBrandFilter, catFilter, setCatFilter, picked, setPicked, clock,
    listId, setListId,
    err, setErr, busy, resuming, custOpen, setCustOpen,
    retOpen, setRetOpen, retNo, setRetNo, retInv, setRetInv, retItems, setRetItems,
    newCust, setNewCust, qtyField, setQtyField, priceField, setPriceField,
    partyKind, setPartyKind, accountCode, setAccountCode, supplier, setSupplier,
    forceGoods, setForceGoods, showGoods, partyHits, applyParty, saveAccount, addPicked,
    catalogLoading, catalogError, catalogPage, setCatalogPage, catalogTotal, catalogPageSize, setCatalogPageSize,
    columnFilters, setColumnFilter, facets,
    reloadCatalog: () => setStockTick((n) => n + 1),
    searchRef, customerRef, qtyRef, priceRef, extraRef, custBlurRef, browseRef,
    visible, offerDisc, pickPrice, pickProduct, locLines, canSell, add, addFromSearch, clearCart,
    subtotal, discAmt, taxAmount, total, remaining, creditNeedCustomer, paidInvalid,
    printRows, printTotal, printExtra, printInvoice, holdPrintTick, salePrintTick, holdShare, setHoldShare, courierGate, setCourierGate, saveCourierGate, related, waEnabled, cartQty,
    loadToday, loadHeldList, setStockTick, openHeld, cancelHeld, finalizeHeld, previewWa, submit, submitCredit, holdInvoice, submitInvoiceReturn,
    beginResumeHeld,
  };
}
