// Shared by every page: language toggle and small helpers.
const REPO = "https://github.com/luistodobom/pt_lean";

function lang() { return document.documentElement.dataset.lang; }

function setLang(l) {
  document.documentElement.dataset.lang = l;
  document.documentElement.lang = l === "pt" ? "pt-PT" : "en";
  try { localStorage.setItem("lang", l); } catch (e) {}
  document.querySelectorAll(".lang button").forEach(b => b.classList.toggle("on", b.dataset.l === l));
  document.querySelectorAll("[data-ph-pt]").forEach(e => e.placeholder = e.dataset["ph" + (l === "pt" ? "Pt" : "En")]);
  document.dispatchEvent(new CustomEvent("langchange"));
}

(function initLang() {
  let l = new URLSearchParams(location.search).get("lang");
  if (l !== "en" && l !== "pt") { try { l = localStorage.getItem("lang"); } catch (e) {} }
  if (l !== "en" && l !== "pt") l = "pt";  // Portuguese unless the visitor chose English
  setLang(l);
  document.querySelectorAll(".lang button").forEach(b => b.addEventListener("click", () => setLang(b.dataset.l)));
})();

const esc = s => String(s ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
// keep numbers whole: "3 000 €" never breaks across lines
const nobreak = s => s.replace(/(\d) (?=\d{3}\b)/g, "$1\u202f").replace(/(\d) (?=[€%])/g, "$1\u00a0");
const rich = s => nobreak(esc(s)).replace(/`([^`]+)`/g, "<code>$1</code>");
const T = (pt, en) => `<span class="l-pt">${nobreak(pt)}</span><span class="l-en">${nobreak(en)}</span>`;
const both = v => (v && typeof v === "object") ? T(rich(v.pt ?? v.en), rich(v.en ?? v.pt)) : rich(v);
const fmt = n => n.toLocaleString("en-US").replace(/,/g, " ");

const KINDS = {
  CONFLICT: ["Conflito entre normas", "Conflict between rules"],
  GAP: ["Lacuna", "Gap"],
  WRONG_XREF: ["Remissão para o artigo errado", "Reference to the wrong article"],
  BOUNDARY: ["Caso exato no limite", "Exact value at a threshold"],
  DEAD: ["Norma sem aplicação", "Provision that can never apply"],
  AMBIGUITY: ["Redação ambígua", "Ambiguous wording"],
  PENALTY: ["Penas incoerentes", "Inconsistent penalties"],
  TEXT: ["Erro de texto", "Text error"],
  CLIFF: ["Efeito de degrau", "Cliff effect"],
  ARITH: ["Erro de contas", "Arithmetic error"],
  REVOKED_REF: ["Remissão para norma revogada", "Reference to a revoked rule"],
  NOT_ISSUE: ["Observação", "Observation"],
  OTHER: ["Outros", "Other"],
};
const kindName = k => T(...(KINDS[k] || KINDS.OTHER));

// Links to the official text, the same everywhere.
function lawLinks(links, extra = "") {
  if ((!links || !links.length) && !extra) return "";
  links = links || [];
  return `<div class="law"><span class="lbl">${T("Ler na lei:", "Read the law:")}</span>${links.map(l => {
    const lab = typeof l.label === "object" ? both(l.label) : esc(l.label);
    return `<a href="${esc(l.url)}" target="_blank" rel="noopener" title="Diário da República">${lab}</a>`;
  }).join("")}${extra}</div>`;
}
const leanLink = (file, theorems) =>
  `<a class="ext lean" href="${REPO}/blob/main/${encodeURI(file)}" target="_blank" rel="noopener" title="${esc((theorems || []).join(", "))}">${T("Prova em Lean", "Lean proof")}</a>`;
