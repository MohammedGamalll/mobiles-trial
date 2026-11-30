import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import { useApp, type Lookups } from "../context";
import { dict } from "../i18n";
import type { Product } from "../hooks/usePOSLogic";
import { binText, lastSupplierName } from "../lib/place";

export function productFilterValue(
  p: Product,
  col: string,
  lang: string,
  pickPrice: (p: Product) => number,
): string {
  const t = lang === "ar" ? dict.ar : dict.en;
  const name = (lang === "ar" ? p.name_ar : p.name_en) || p.name_ar || "";
  if (col === "name") return name;
  if (col === "category") {
    return String(p.quality || (lang === "ar" ? p.category_ar : p.category_en) || p.category_ar || "").trim();
  }
  if (col === "sku") return [p.sku, p.barcode].filter(Boolean).join(" / ");
  if (col === "warehouse") return p.warehouse || p.location_name || "";
  if (col === "box") return p.box || "";
  if (col === "shelf") return binText(p);
  if (col === "selling") {
    const n = Number(p.selling_price || 0);
    return n ? String(n) : "";
  }
  if (col === "min") return p.min_selling_price != null && Number(p.min_selling_price) ? String(p.min_selling_price) : "";
  if (col === "wholesale") return p.wholesale_price != null && Number(p.wholesale_price) ? String(p.wholesale_price) : "";
  if (col === "kind") return p.kind === "service" ? t.services : p.kind ? t.products : "";
  if (col === "partType") return (lang === "ar" ? p.part_type_ar : p.part_type_en) || p.part_type_ar || "";
  if (col === "brand") return (lang === "ar" ? p.brand_ar : p.brand_en) || p.brand_ar || "";
  if (col === "supplier") return lastSupplierName(p);
  if (col === "bin") return binText(p);
  if (col === "model") return (p.models || []).map((m) => m.name).filter(Boolean).join(", ");
  if (col === "location") return p.location_name || p.warehouse || "";
  if (col === "reserved") return String(Number(p.reserved_stock || 0) || 0);
  if (col === "minStock") return String(Number((p as Product & { min_stock?: number }).min_stock || 0) || 0);
  return "";
}

export function applyPosHeaderFilters(
  rows: Product[],
  filters: Record<string, string>,
  lang: string,
  pickPrice: (p: Product) => number,
): Product[] {
  return rows.filter((p) =>
    Object.entries(filters).every(([col, val]) => {
      if (!val) return true;
      if (col === "model") return (p.models || []).some((m) => m.name === val);
      return productFilterValue(p, col, lang, pickPrice) === val;
    }),
  );
}

function lookupName(row: { name_ar?: string; name_en?: string; name?: string }, lang: string) {
  return String((lang === "ar" ? row.name_ar || row.name : row.name_en || row.name_ar || row.name) || "").trim();
}

export function headerFilterChoices(
  rows: Product[],
  col: string,
  lang: string,
  pickPrice: (p: Product) => number,
  lookups?: Lookups | null,
  facets?: Record<string, string[]>,
): string[] {
  const set = new Set<string>(uniqueFilterValues(rows, col, lang, pickPrice));
  for (const v of facets?.[col] || []) if (v) set.add(String(v));
  if (col === "bin") for (const v of facets?.shelf || []) if (v) set.add(String(v));
  const addNames = (list?: { name_ar?: string; name_en?: string; name?: string }[]) => {
    for (const row of list || []) {
      const name = lookupName(row, lang);
      if (name) set.add(name);
    }
  };
  if (col === "partType") addNames(lookups?.part_types);
  if (col === "brand") addNames(lookups?.brands);
  if (col === "category") {
    for (const q of lookups?.qualities || []) if (q.name) set.add(String(q.name).trim());
    addNames(lookups?.categories);
  }
  if (col === "supplier") for (const s of lookups?.suppliers || []) if (s.name) set.add(s.name);
  if (col === "warehouse" || col === "box" || col === "shelf" || col === "bin") {
    for (const loc of lookups?.locations || []) {
      if (col === "warehouse") {
        const name = String(loc.warehouse || (loc.kind === "warehouse" ? loc.name : "") || "").trim();
        if (name) set.add(name);
      } else if (col === "box") {
        const name = String(loc.box || "").trim();
        if (name) set.add(name);
      } else {
        const name = binText(loc);
        if (name) set.add(name);
      }
    }
  }
  return [...set].sort((a, b) => a.localeCompare(b, lang === "ar" ? "ar" : "en", { numeric: true }));
}

export function uniqueFilterValues(rows: Product[], col: string, lang: string, pickPrice: (p: Product) => number): string[] {
  const set = new Set<string>();
  for (const p of rows) {
    const v = productFilterValue(p, col, lang, pickPrice);
    if (v) set.add(v);
  }
  return [...set].sort((a, b) => a.localeCompare(b, lang === "ar" ? "ar" : "en", { numeric: true }));
}

export function PosHeaderFilter({
  column,
  label,
  values,
  value,
  onChange,
  className = "",
}: {
  column: string;
  label: string;
  values: string[];
  value: string;
  onChange: (v: string) => void;
  className?: string;
}) {
  const { tr } = useApp();
  const [open, setOpen] = useState(false);
  const thRef = useRef<HTMLTableCellElement>(null);
  const btnRef = useRef<HTMLButtonElement>(null);
  const menuRef = useRef<HTMLDivElement>(null);
  const [box, setBox] = useState({ top: 0, left: 0, width: 220, maxHeight: 360 });

  function place() {
    const el = btnRef.current;
    if (!el) return;
    const r = el.getBoundingClientRect();
    const width = Math.max(220, Math.min(320, r.width));
    let left = r.left;
    if (left + width > window.innerWidth - 8) left = Math.max(8, window.innerWidth - width - 8);
    if (left < 8) left = 8;
    const spaceBelow = window.innerHeight - r.bottom - 8;
    const spaceAbove = r.top - 8;
    const maxHeight = Math.max(180, Math.min(window.innerHeight * 0.7, Math.max(spaceBelow, spaceAbove)));
    const top = spaceBelow < 180 && spaceAbove > spaceBelow ? Math.max(8, r.top - 4 - maxHeight) : r.bottom + 4;
    setBox({ top, left, width, maxHeight });
  }

  useEffect(() => {
    if (!open) return;
    place();
    const close = (e: MouseEvent) => {
      const t = e.target as Node;
      if (thRef.current?.contains(t) || menuRef.current?.contains(t)) return;
      setOpen(false);
    };
    const onMove = () => place();
    document.addEventListener("mousedown", close);
    window.addEventListener("scroll", onMove, true);
    window.addEventListener("resize", onMove);
    return () => {
      document.removeEventListener("mousedown", close);
      window.removeEventListener("scroll", onMove, true);
      window.removeEventListener("resize", onMove);
    };
  }, [open]);

  return (
    <th ref={thRef} className={`relative ${className}`}>
      <button
        ref={btnRef}
        type="button"
        className="inline-flex max-w-full flex-col items-start gap-0.5 text-start font-black leading-tight"
        onClick={() => setOpen((v) => !v)}
        aria-expanded={open}
        aria-haspopup="listbox"
        data-col={column}
      >
        <span className="whitespace-nowrap">{label}</span>
        <span
          className={`no-print max-w-[8.5rem] truncate text-[11px] leading-tight ${
            value
              ? "rounded-md bg-amber-400 px-1.5 py-0.5 font-black text-black shadow-sm"
              : "font-semibold text-current opacity-75"
          }`}
        >
          {value || tr("all")}
        </span>
      </button>
      {open
        ? createPortal(
            <div
              ref={menuRef}
              className="fixed z-[200] overflow-auto rounded-lg border border-slate-200 bg-white p-1 text-slate-900 shadow-xl dark:border-[var(--border)] dark:bg-[var(--surface)] dark:text-[var(--text)]"
              style={{ top: box.top, left: box.left, minWidth: box.width, maxHeight: box.maxHeight }}
            >
              <button
                type="button"
                className={`block w-full whitespace-nowrap rounded-md px-2 py-1.5 text-start text-xs ${!value ? "bg-slate-100 font-bold dark:bg-white/10" : "hover:bg-slate-50 dark:hover:bg-white/5"}`}
                onClick={() => { onChange(""); setOpen(false); }}
              >
                {tr("all")}
              </button>
              {values.map((v) => (
                <button
                  key={v}
                  type="button"
                  className={`block w-full whitespace-nowrap rounded-md px-2 py-1.5 text-start text-xs ${value === v ? "bg-slate-100 font-bold dark:bg-white/10" : "hover:bg-slate-50 dark:hover:bg-white/5"}`}
                  onClick={() => { onChange(v); setOpen(false); }}
                >
                  {v}
                </button>
              ))}
            </div>,
            document.body,
          )
        : null}
    </th>
  );
}

export function ColFilterHint({ label, hint }: { label: string; hint?: string }) {
  return (
    <span className="flex min-w-0 flex-col gap-0.5 leading-tight">
      <span>{label}</span>
      {hint ? <span className="max-w-[9rem] truncate rounded-md bg-amber-400 px-1.5 py-0.5 text-[11px] font-black text-black">{hint}</span> : null}
    </span>
  );
}
