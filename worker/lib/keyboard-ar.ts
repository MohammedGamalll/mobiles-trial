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

/** Original text plus the Arabic-layout reading, when they differ. */
export function searchVariants(raw: string) {
  const s = String(raw || "").trim();
  if (!s) return [];
  const ar = enKeyboardToAr(s);
  if (!ar || ar === s || ar === s.toLowerCase()) return [s];
  return [s, ar];
}

export function textMatches(hay: unknown, q: string) {
  const variants = searchVariants(q);
  if (!variants.length) return true;
  const h = String(hay ?? "").toLowerCase();
  return variants.some((v) => h.includes(v.toLowerCase()));
}
