/** QWERTY key typed while the Arabic keyboard layout was intended. tghji → فلاته */
const EN_AR: Record<string, string> = {
  q: "ض",
  w: "ص",
  e: "ث",
  r: "ق",
  t: "ف",
  y: "غ",
  u: "ع",
  i: "ه",
  o: "خ",
  p: "ح",
  "[": "ج",
  "]": "د",
  a: "ش",
  s: "س",
  d: "ي",
  f: "ب",
  g: "ل",
  h: "ا",
  j: "ت",
  k: "ن",
  l: "م",
  ";": "ك",
  "'": "ط",
  z: "ئ",
  x: "ء",
  c: "ؤ",
  v: "ر",
  b: "لا",
  n: "ى",
  m: "ة",
  ",": "و",
  ".": "ز",
  "/": "ظ",
  "`": "ذ",
};

export function enKeyboardToAr(raw: string) {
  const s = String(raw || "").trim().toLowerCase();
  if (!s) return "";
  let out = "";
  let mapped = 0;
  for (const ch of s) {
    if (ch === " ") {
      out += " ";
      continue;
    }
    const ar = EN_AR[ch];
    if (ar) {
      out += ar;
      mapped += 1;
      continue;
    }
    if (ch >= "0" && ch <= "9") {
      out += ch;
      continue;
    }
    return "";
  }
  return mapped ? out : "";
}

const AR_EN = Object.entries(EN_AR)
  .map(([en, ar]) => [ar, en] as const)
  .sort((a, b) => b[0].length - a[0].length);

/** Arabic keys typed while the English layout was intended. خححخ → oppo */
export function arKeyboardToEn(raw: string) {
  const s = String(raw || "").trim();
  if (!s) return "";
  let out = "";
  let mapped = 0;
  for (let i = 0; i < s.length; ) {
    const ch = s[i];
    if (ch === " ") {
      out += " ";
      i += 1;
      continue;
    }
    if (ch >= "0" && ch <= "9") {
      out += ch;
      i += 1;
      continue;
    }
    const hit = AR_EN.find(([ar]) => s.startsWith(ar, i));
    if (!hit) return "";
    out += hit[1];
    mapped += 1;
    i += hit[0].length;
  }
  return mapped ? out : "";
}

/** Original text, plus the other keyboard layout when it differs. */
export function searchVariants(raw: string) {
  const s = String(raw || "").trim();
  if (!s) return [];
  const out = [s];
  for (const v of [enKeyboardToAr(s), arKeyboardToEn(s)]) {
    if (!v) continue;
    if (out.some((x) => x.toLowerCase() === v.toLowerCase())) continue;
    out.push(v);
  }
  return out;
}

export function textMatches(hay: unknown, q: string) {
  const variants = searchVariants(q);
  if (!variants.length) return true;
  const h = String(hay ?? "").toLowerCase();
  return variants.some((v) => h.includes(v.toLowerCase()));
}
