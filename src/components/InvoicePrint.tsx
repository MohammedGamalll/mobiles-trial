import { Fragment } from "react";
import { useApp } from "../context";
import {
  collectDue,
  deliveryDisplayStatus,
  money,
  num,
  statusLabel,
} from "../lib/format";

export type InvoicePrintItem = {
  id?: number | string;
  product_name?: string;
  name_ar?: string;
  name_en?: string;
  sku?: string;
  product_sku?: string;
  quantity?: number;
  qty?: number;
  unit_price?: number;
  discount?: number;
  total?: number;
  unit_name?: string;
  quality?: string | null;
  category_ar?: string | null;
  category_en?: string | null;
  part_type_ar?: string | null;
  part_type_en?: string | null;
  brand_ar?: string | null;
  brand_en?: string | null;
  supplier_name?: string | null;
  last_supplier_name?: string | null;
};

export type InvoicePrintModel = {
  number?: string | null;
  date?: string | null;
  type?: string | null;
  status?: string | null;
  delivery_status?: string | null;
  customer_name?: string | null;
  customer_phone?: string | null;
  customer_whatsapp?: string | null;
  address?: string | null;
  area?: string | null;
  city?: string | null;
  notes?: string | null;
  sales_agent_name?: string | null;
  sales_agent_code?: string | null;
  delivery_agent_name?: string | null;
  delivery_agent_code?: string | null;
  delivery_agent_phone?: string | null;
  expected_delivery_time?: string | null;
  payment_method?: string | null;
  subtotal?: number | null;
  discount?: number | null;
  tax_amount?: number | null;
  tax_rate?: number | null;
  extra_amount?: number | null;
  total?: number | null;
  paid?: number | null;
  remaining?: number | null;
  returned_total?: number | null;
  items?: InvoicePrintItem[] | null;
  payments?: { id?: number; method?: string; amount?: number }[] | null;
  created_at?: string | null;
  due_date?: string | null;
  cashier_name?: string | null;
  balance_before?: number | null;
  balance_after?: number | null;
};

export function PrintBrandFooter() {
  return (
    <div className="print-brand-footer">
      Powered by Pixel01 ----- 01034029665
    </div>
  );
}

function itemName(item: InvoicePrintItem, lang: string) {
  return (
    item.product_name ||
    (lang === "ar" ? item.name_ar : item.name_en) ||
    item.name_ar ||
    item.name_en ||
    ""
  );
}

function itemQty(item: InvoicePrintItem) {
  return Number(item.quantity ?? item.qty ?? 0);
}

function itemTotal(item: InvoicePrintItem) {
  const qty = itemQty(item);
  const price = Number(item.unit_price || 0);
  const disc = Number(item.discount || 0);
  return Number(item.total ?? qty * price - disc);
}

function itemBits(item: InvoicePrintItem, lang: string) {
  const category = String(
    item.quality ||
      (lang === "ar" ? item.category_ar : item.category_en) ||
      item.category_ar ||
      "",
  ).trim();
  const type = String(
    (lang === "ar" ? item.part_type_ar : item.part_type_en) ||
      item.part_type_ar ||
      "",
  ).trim();
  const brand = String(
    (lang === "ar" ? item.brand_ar : item.brand_en) || item.brand_ar || "",
  ).trim();
  const supplier = String(
    item.supplier_name || item.last_supplier_name || "",
  ).trim();
  const sku = String(item.sku || item.product_sku || "").trim();
  return { category, type, brand, supplier, sku };
}

export function InvoicePrint({
  inv,
  title,
  screen = false,
}: {
  inv: InvoicePrintModel;
  title?: string;
  screen?: boolean;
}) {
  const { tr, lang, settings, user } = useApp();
  const items = inv.items || [];
  const isDelivery = inv.type === "delivery";
  const extra = Number(inv.extra_amount || 0);
  const subtotal = Number(
    inv.subtotal ??
      items.reduce((s, i) => s + itemQty(i) * Number(i.unit_price || 0), 0),
  );
  const discount = Number(inv.discount || 0);
  const tax = Number(inv.tax_amount || 0);
  const total = Number(inv.total ?? subtotal - discount + tax + extra);
  const paid = Number(inv.paid || 0);
  const remaining = isDelivery
    ? collectDue({ total, paid, remaining: inv.remaining })
    : Number(inv.remaining ?? Math.max(0, total - paid));
  const returned = Number(inv.returned_total || 0);
  const customerName = inv.customer_name || tr("walkIn");
  const extraLabel = isDelivery ? tr("deliveryFee") : tr("extraAmount");

  return (
    <div className={`inv-print ${screen ? "" : "print-only"}`}>
      <div className="inv-print-head">
        <div className="inv-print-brand">
          {settings.logo_url ? <img src={settings.logo_url} alt="" /> : null}
          <div className="inv-print-brand-text">
            <div className="inv-print-title">{tr("app")}</div>
            <div className="inv-print-store">
              {settings.store_name_ar || settings.store_name || tr("app")}
            </div>
            {settings.store_address ? (
              <div>{settings.store_address}</div>
            ) : null}
            {settings.store_phone ? <div>{settings.store_phone}</div> : null}
            {settings.invoice_header ? (
              <div className="inv-print-note">{settings.invoice_header}</div>
            ) : null}
          </div>
        </div>
        <div className="inv-print-side">
          <div className="inv-print-doc">
            {title || (isDelivery ? tr("deliverySale") : tr("invoice"))}
          </div>
          {inv.number ? (
            <div>
              <b>{tr("invoiceNo")}:</b> {inv.number}
            </div>
          ) : null}
          {inv.date ? (
            <div>
              <b>{tr("invoiceDate")}:</b> {inv.date}
            </div>
          ) : null}
          {inv.status || inv.delivery_status ? (
            <div>{statusLabel(deliveryDisplayStatus(inv), lang)}</div>
          ) : null}
          {inv.payment_method ? (
            <div className="thermal-hide">
              <b>{tr("payMethod")}:</b> {inv.payment_method}
            </div>
          ) : null}
        </div>
      </div>

      <div className={`inv-print-meta${isDelivery ? " is-split" : ""}`}>
        <section className="inv-print-box">
          <div className="inv-print-strong">{customerName}</div>
          {inv.customer_phone ? (
            <div>
              {tr("phone")}: {inv.customer_phone}
            </div>
          ) : null}
          {inv.customer_whatsapp &&
          inv.customer_whatsapp !== inv.customer_phone ? (
            <div className="thermal-hide">
              {tr("whatsapp")}: {inv.customer_whatsapp}
            </div>
          ) : null}
          {inv.city ? (
            <div className="thermal-hide">
              {tr("city")}: {inv.city}
            </div>
          ) : null}
          {inv.area ? (
            <div className="thermal-hide">
              {tr("area")}: {inv.area}
            </div>
          ) : null}
          {inv.address ? (
            <div>
              {tr("address")}: {inv.address}
            </div>
          ) : null}
        </section>
        {isDelivery ? (
          <section className="inv-print-box">
            {inv.delivery_agent_name ? (
              <div>
                {tr("agent")}: <b>{inv.delivery_agent_name}</b>
              </div>
            ) : null}
            {inv.delivery_agent_code ? (
              <div className="thermal-hide">
                {tr("agentCode")}: {inv.delivery_agent_code}
              </div>
            ) : null}
            {inv.delivery_agent_phone ? (
              <div>
                {tr("phone")}: {inv.delivery_agent_phone}
              </div>
            ) : null}
            {inv.expected_delivery_time ? (
              <div className="thermal-hide">
                {tr("expectedTime")}: {inv.expected_delivery_time}
              </div>
            ) : null}
            {inv.area ? (
              <div className="thermal-hide">
                {tr("area")}: {inv.area}
              </div>
            ) : null}
            {inv.address ? (
              <div className="thermal-hide">
                {tr("address")}: {inv.address}
              </div>
            ) : null}
            {extra ? (
              <div className="thermal-hide">
                {tr("deliveryFee")}: <b>{money(extra, lang)}</b>
              </div>
            ) : null}
          </section>
        ) : null}
      </div>

      <table className="inv-print-table">
        <thead>
          <tr>
            <th className="is-n">#</th>
            <th>{tr("items")}</th>
            <th className="is-price">{tr("sellingPrice")}</th>
            <th className="is-qty">{tr("qty")}</th>
            <th className="is-disc">{tr("discount")}</th>
            <th className="is-amt">{tr("total")}</th>
          </tr>
        </thead>
        <tbody>
          {items.length ? (
            items.map((item, i) => {
              const bits = itemBits(item, lang);
              const lineMeta = [
                bits.category,
                bits.type,
                bits.brand,
                bits.supplier,
              ]
                .filter(Boolean)
                .join(" · ");
              return (
                <tr key={item.id ?? i}>
                  <td className="is-n">{i + 1}</td>
                  <td className="inv-print-item">
                    <div className="inv-print-strong">
                      {itemName(item, lang)}
                    </div>
                    {lineMeta ? (
                      <div className="inv-print-line-meta">{lineMeta}</div>
                    ) : null}
                    {bits.category || bits.type || bits.brand ? (
                      <div className="inv-print-itemmeta">
                        {bits.category ? (
                          <span className="inv-print-chip">
                            {bits.category}
                          </span>
                        ) : null}
                        {bits.type ? (
                          <span className="inv-print-chip">{bits.type}</span>
                        ) : null}
                        {bits.brand ? (
                          <span className="inv-print-chip">{bits.brand}</span>
                        ) : null}
                      </div>
                    ) : null}
                    {bits.supplier || bits.sku || item.unit_name ? (
                      <div className="inv-print-muted">
                        {[
                          bits.supplier
                            ? `${tr("supplier")}: ${bits.supplier}`
                            : "",
                        ]
                          .filter(Boolean)
                          .join(" · ")}
                      </div>
                    ) : null}
                  </td>
                  <td className="is-price">{money(item.unit_price, lang)}</td>
                  <td className="is-qty">{num(itemQty(item), lang)}</td>
                  <td className="is-disc">
                    {Number(item.discount) ? money(item.discount, lang) : "—"}
                  </td>
                  <td className="is-amt inv-print-strong">
                    {money(itemTotal(item), lang)}
                  </td>
                </tr>
              );
            })
          ) : (
            <tr>
              <td colSpan={6}>{tr("noData")}</td>
            </tr>
          )}
        </tbody>
      </table>

      <div className="inv-print-foot">
        <div className="inv-print-notes thermal-hide">
          {inv.notes ? (
            <div>
              <b>{tr("notes")}:</b> {inv.notes}
            </div>
          ) : null}
          {(inv.payments || []).length ? (
            <div>
              <b>{tr("payments")}</b>
              {(inv.payments || []).map((p, i) => (
                <div key={p.id ?? i}>
                  {p.method}: {money(p.amount, lang)}
                </div>
              ))}
            </div>
          ) : null}
        </div>
        <div className="inv-print-tot">
          <div>
            <span>{tr("subtotal")}</span>
            <b>{money(subtotal, lang)}</b>
          </div>
          {isDelivery || extra ? (
            <div>
              <span>{isDelivery ? tr("deliveryFee") : extraLabel}</span>
              <b>{money(extra, lang)}</b>
            </div>
          ) : null}
          {discount ? (
            <div className="thermal-hide">
              <span>{tr("discount")}</span>
              <b>{money(discount, lang)}</b>
            </div>
          ) : null}
          {tax ? (
            <div className="thermal-hide">
              <span>
                {tr("tax")}
                {inv.tax_rate ? ` (${inv.tax_rate}%)` : ""}
              </span>
              <b>{money(tax, lang)}</b>
            </div>
          ) : null}
          {returned ? (
            <div className="thermal-hide">
              <span>{tr("returnedAmount")}</span>
              <b>{money(returned, lang)}</b>
            </div>
          ) : null}
          <div className="is-grand">
            <span>{returned ? tr("netTotal") : tr("total")}</span>
            <b>{money(total, lang)}</b>
          </div>
          {inv.payment_method ? (
            <div className="inv-print-pay">
              <span>{tr("payMethod")}</span>
              <b>{inv.payment_method}</b>
            </div>
          ) : null}
          <div>
            <span>{tr("paid")}</span>
            <b>{money(paid, lang)}</b>
          </div>
          <div>
            <span>{tr("remaining")}</span>
            <b>{money(remaining, lang)}</b>
          </div>
        </div>
      </div>

      <div className="inv-print-thanks">
        {settings.invoice_footer || tr("thanks")}
      </div>
      <PrintBrandFooter />
      <ThermalSlip
        inv={inv}
        items={items}
        cashier={inv.cashier_name || user?.full_name || ""}
        settings={settings}
      />
    </div>
  );
}

function slipDate(v?: string | null) {
  const s = String(v || "").slice(0, 10);
  const m = s.match(/^(\d{4})-(\d{2})-(\d{2})$/);
  return m ? `${m[1]}/${m[2]}/${m[3]}` : s;
}

function slipClock(v?: string | null) {
  const m = String(v || "").match(/(\d{2}):(\d{2})/);
  if (!m) return "";
  let h = Number(m[1]);
  const ap = h >= 12 ? "PM" : "AM";
  h = h % 12 || 12;
  return `${h}:${m[2]} ${ap}`;
}

function slipAmt(n: number) {
  return Number(n || 0).toLocaleString("en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
}

function slipQty(n: number) {
  return Number.isInteger(n) ? String(n) : slipAmt(n);
}

function slipKind(inv: InvoicePrintModel) {
  const remaining = Number(inv.remaining || 0);
  const paid = Number(inv.paid || 0);
  if (inv.status === "quote") return "عرض سعر";
  if (inv.status === "held" || inv.status === "order") return "معلقة";
  if (remaining <= 0.005) return "نقدي";
  if (paid > 0.005) return "جزئي";
  return "آجل";
}

function ThermalSlip({
  inv,
  items,
  cashier,
  settings,
}: {
  inv: InvoicePrintModel;
  items: InvoicePrintItem[];
  cashier: string;
  settings: Record<string, string>;
}) {
  const { lang } = useApp();
  const store = settings.store_name_ar || settings.store_name || "المتميز";
  const due = slipDate(inv.due_date || inv.date);
  const showBalance = inv.balance_before != null && inv.balance_after != null;
  const discount = Number(inv.discount || 0);
  const extra = Number(inv.extra_amount || 0);
  return (
    <div className="slip">
      <div className="slip-shop">{store}</div>
      <div className="slip-doc">فاتورة بيع</div>
      <div className="slip-grid">
        <div>
          <span>رقم الفاتورة</span>
          <b className="slip-ltr">{inv.number || ""}</b>
        </div>
        <div>
          <span>التاريخ</span>
          <b className="slip-ltr">{slipDate(inv.date)}</b>
        </div>
        <div>
          <span>نوع الفاتورة</span>
          <b>{slipKind(inv)}</b>
        </div>
        <div>
          <span>الوقت</span>
          <b className="slip-ltr">{slipClock(inv.created_at)}</b>
        </div>
        <div>
          <span>كاشير</span>
          <b>{cashier}</b>
        </div>
        <div>
          <span>تستحق</span>
          <b className="slip-ltr">{due}</b>
        </div>
        <div>
          <span>العميل</span>
          <b>{inv.customer_name || ""}</b>
        </div>
        <div>
          <span>الموبايل</span>
          <b className="slip-ltr">{inv.customer_phone || ""}</b>
        </div>
        <div>
          <span>الطيار</span>
          <b>{inv.delivery_agent_name || ""}</b>
        </div>
        <div>
          <span>رقم الطيار</span>
          <b className="slip-ltr">{inv.delivery_agent_code || ""}</b>
        </div>
      </div>
      <table className="slip-table">
        <thead>
          <tr>
            <th>اسم الصنف</th>
            <th>كمية</th>
            <th>السعر</th>
            <th>الإجمالي</th>
          </tr>
        </thead>
        <tbody>
          {items.map((item, i) => {
            const bits = itemBits(item, lang);
            const meta = [
              bits.category ? `التصنيف: ${bits.category}` : "",
              bits.type ? `النوع: ${bits.type}` : "",
              bits.brand ? `الماركة: ${bits.brand}` : "",
              bits.supplier ? `المورد: ${bits.supplier}` : "",
            ]
              .filter(Boolean)
              .join("  ");
            return (
              <Fragment key={item.id ?? i}>
                <tr>
                  <td>
                    <div className="slip-name">{itemName(item, lang)}</div>
                  </td>
                  <td className="slip-num">{slipQty(itemQty(item))}</td>
                  <td className="slip-num">
                    {slipAmt(Number(item.unit_price || 0))}
                  </td>
                  <td className="slip-num">{slipAmt(itemTotal(item))}</td>
                </tr>
                {meta ? (
                  <tr className="slip-meta-row">
                    <td colSpan={4}>{meta}</td>
                  </tr>
                ) : null}
              </Fragment>
            );
          })}
        </tbody>
      </table>
      <div className="slip-sum">
        {discount > 0 ? (
          <div>
            <span>الخصم</span>
            <b>{slipAmt(discount)}</b>
          </div>
        ) : null}
        {extra > 0 ? (
          <div>
            <span>{inv.type === "delivery" ? "رسوم التوصيل" : "إضافي"}</span>
            <b>{slipAmt(extra)}</b>
          </div>
        ) : null}
        <div className="is-strong">
          <span>المطلوب</span>
          <b>{slipAmt(Number(inv.total || 0))}</b>
        </div>
        <div>
          <span>يشمل ضريبة القيمة المضافة</span>
          <b>{slipAmt(Number(inv.tax_amount || 0))}</b>
        </div>
        <div>
          <span>المدفوع</span>
          <b>{slipAmt(Number(inv.paid || 0))}</b>
        </div>
        <div>
          <span>الآجل</span>
          <b>{slipAmt(Number(inv.remaining || 0))}</b>
        </div>
        {showBalance ? (
          <>
            <div>
              <span>الرصيد السابق</span>
              <b>{slipAmt(Number(inv.balance_before))}</b>
            </div>
            <div className="is-strong">
              <span>الرصيد الحالي</span>
              <b>{slipAmt(Number(inv.balance_after))}</b>
            </div>
          </>
        ) : null}
      </div>
      <div className="slip-thanks">شكرا لزيارتكم</div>
      {settings.store_address ? (
        <div className="slip-foot">{settings.store_address}</div>
      ) : null}
      <div className="slip-foot">رقم المحل : 01141530313</div>
      <div className="slip-foot">رقم الكاش : 01101103293</div>
    </div>
  );
}
