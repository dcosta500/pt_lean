import Law.Common

/-!
# DL 224/84 (annex: tabela de emolumentos do registo) — arts. 17, 18, 19

## Articles formalized (`DL 224/1984 [anexo]`)
17, 18, 19 (the whole batch).

## Modelling choices and readings
* Money is in whole escudos (`Esc := Int`; "500$00" is `500`), because the text is from 1984 and has no centavos.
  The rate in art. 17 is in milli-percent (`Law.Rate`, 3 % = `3000`).
* Art. 17: the 3 % is applied to the total collected in the month and deducted at the end of that month. The text does
  not say how to round; `reembolsoScaled` is exact (in units of 10⁻³ escudo) and `reembolsoFloor` rounds down.
* Art. 18 n.º 1: the four alíneas are read as cumulative by the purpose of the request: a) 500$00 for a request about
  registry acts, b) 200$00 for each act after the first, c) 200$00 if the request is also to obtain a certidão,
  d) 500$00 if it is also addressed to other offices. The text does not say whether c) and d) replace a); the cumulative
  reading is used (each alínea names its own "quando").
* Art. 18 n.º 2: the DB text has two versions side by side: the lead-in ("acresce o emolumento variável de 500$00 a
  1000$00, segundo a complexidade") and alíneas a) and b) (1000$00 for the study, plus 2000$00 or 5000$00 if it goes
  beyond viability). Both are formalized (`estudoCorpo`, `estudoAlineas`), with the complexity as an input. They are
  not combined. `alineas_exceed_corpo` shows that they give different amounts whenever the study goes beyond viability;
  it is not claimed that the law contradicts itself, since the alíneas are probably a later wording of the same rule.
* Art. 18 n.º 4 and 5: the emolumentos are shared among the staff in proportion to their category salaries; the
  maximum monthly amount (fixed by despacho, so a parameter) is read as a limit per employee. Integer division
  floors.
* Art. 19 n.º 1 (no extensive interpretation) is encoded as: an emolumento is due only if it is in the table.
  Art. 19 n.º 2: in doubt, the lowest candidate is charged.

## Findings
None.

## Left out
Art. 68 of DL 519-F2/79 (cited in art. 18 n.º 1) is not read; the despacho that fixes the cap is a parameter.
-/

namespace Law.Acts.DL_224_1984.P003

open Law

/-- Amount in whole escudos. -/
abbrev Esc := Int

/-! ### Art. 17 -/

/-- Source: DL 224/1984 [anexo] art. 17 (vigor 1900-01-01). Refund rate: 3 % (milli-percent). -/
def taxaReembolso : Rate := 3000

/-- Source: DL 224/1984 [anexo] art. 17 (vigor 1900-01-01). The refund for a month: 3 % of the total amount collected
in that month, exact, in units of 10⁻⁵ escudo (total × rate). -/
def reembolsoScaled (totalMes : Esc) : Int := totalMes * taxaReembolso

/-- Source: DL 224/1984 [anexo] art. 17 (vigor 1900-01-01). The refund rounded down to whole escudos; it is deducted
at the end of the month. -/
def reembolsoFloor (totalMes : Esc) : Esc := totalMes * taxaReembolso / 100000

/-- Source: DL 224/1984 [anexo] art. 17 (vigor 1900-01-01). Amount left after the end-of-month deduction. -/
def liquidoMes (totalMes : Esc) : Esc := totalMes - reembolsoFloor totalMes

/-! ### Art. 18 n.º 1 -/

/-- What the person asks for in the request or requisition form. -/
structure Pedido where
  /-- number of registry acts requested -/
  nActos : Nat
  /-- the request is to obtain a certidão -/
  certidao : Bool
  /-- the request is addressed to other offices -/
  outrasReparticoes : Bool

/-- Source: DL 224/1984 [anexo] art. 18 n.º 1 a), b), c), d) (vigor 1991-11-01). Emolumento for studying and organising
the pre-registry file and filling in the requisition: a) 500$00 for any registry act, b) 200$00 for each act beyond the
first, c) 200$00 for a certidão, d) 500$00 for other offices (read as cumulative). -/
def emolumentoPedido (p : Pedido) : Esc :=
  (if p.nActos ≥ 1 then 500 + 200 * ((p.nActos : Int) - 1) else 0)
  + (if p.certidao then 200 else 0)
  + (if p.outrasReparticoes then 500 else 0)

/-! ### Art. 18 n.º 2 -/

/-- Source: DL 224/1984 [anexo] art. 18 n.º 2 (vigor 1991-11-01). Lead-in version: if the study goes beyond the
viability appreciation, a variable emolumento from 500$00 to 1000$00 according to complexity (`complexidade` is the
amount chosen; it is clamped into the range). -/
def estudoCorpo (alemViabilidade : Bool) (complexidade : Int) : Int :=
  if alemViabilidade then max 500 (min 1000 complexidade) else 0

/-- Source: DL 224/1984 [anexo] art. 18 n.º 2 a), b) (vigor 1991-11-01). Alíneas version: a) 1000$00 for the study and
organisation of the pre-registry file; b) if the study goes beyond viability, 2000$00 per requisition of up to two
acts, 5000$00 for three or more. -/
def estudoAlineas (alemViabilidade : Bool) (nActos : Nat) : Int :=
  1000 + (if alemViabilidade then (if nActos ≤ 2 then 2000 else 5000) else 0)

/-- The two wordings of n.º 2 differ whenever the study goes beyond viability: the alíneas version is always above the
lead-in's maximum of 1000$00. -/
theorem alineas_exceed_corpo (nActos : Nat) (c : Int) :
    estudoCorpo true c < estudoAlineas true nActos := by
  unfold estudoCorpo estudoAlineas
  simp only [if_true]
  split <;> omega

/-- Within viability the lead-in charges nothing while the alíneas version still charges 1000$00. -/
theorem corpo_vs_alineas_within_viability (n : Nat) (c : Int) :
    estudoCorpo false c = 0 ∧ estudoAlineas false n = 1000 := by
  simp [estudoCorpo, estudoAlineas]

/-- The lead-in amount is always between 500$00 and 1000$00 when it applies. -/
theorem corpo_bounds (c : Int) : 500 ≤ estudoCorpo true c ∧ estudoCorpo true c ≤ 1000 := by
  unfold estudoCorpo; simp only [if_true]
  constructor <;> omega

/-! ### Art. 18 n.º 3 -/

/-- Source: DL 224/1984 [anexo] art. 18 n.º 3 (vigor 1991-11-01). 2000$00 for perfecting the registry file, when the
diligence results in documents being joined in a complementary presentation to cure deficiencies, without a new
registry request and without being a ground for refusal. -/
def emolumentoAperfeicoamento (juntaDocumentos novoPedido motivoRecusa : Bool) : Esc :=
  if juntaDocumentos && !novoPedido && !motivoRecusa then 2000 else 0

/-! ### Art. 18 n.º 4 and 5 -/

/-- Source: DL 224/1984 [anexo] art. 18 n.º 4, n.º 5 (vigor 1991-11-01). The emolumentos are personal: they go to the
staff of the office in proportion to their category salaries (floor division), and what an employee receives in a month
is at most `tecto` (the maximum fixed by despacho do Ministro da Justiça, a parameter; read as per employee). -/
def quotaFuncionario (totalEmolumentos : Esc) (vencimentos : List Nat) (v : Nat) (tecto : Esc) : Esc :=
  let soma : Int := (vencimentos.foldl (· + ·) 0 : Nat)
  if soma = 0 then 0 else min tecto (totalEmolumentos * (v : Int) / soma)

/-- The cap of n.º 5 is never exceeded by any employee's share (when the cap is not negative). -/
theorem quota_le_tecto (t : Esc) (vs : List Nat) (v : Nat) (tecto : Esc) (h : 0 ≤ tecto) :
    quotaFuncionario t vs v tecto ≤ tecto := by
  unfold quotaFuncionario
  simp only
  split
  · exact h
  · exact Int.min_le_left _ _

/-! ### Art. 19 -/

/-- Source: DL 224/1984 [anexo] art. 19 n.º 1 (vigor 1900-01-01). No extensive interpretation, even by identity or
majority of reason: an emolumento is chargeable only if the table lists it. -/
def devido (tabela : List String) (emolumento : String) : Bool := tabela.contains emolumento

/-- Source: DL 224/1984 [anexo] art. 19 n.º 2 (vigor 1900-01-01). When it is doubtful whether one emolumento or
another is due, the smaller is charged (nothing when there is no candidate). -/
def emolumentoEmDuvida (candidatos : List Esc) : Esc :=
  match candidatos with
  | [] => 0
  | c :: cs => cs.foldl min c

/-- In doubt, the amount charged is never above any candidate. -/
theorem duvida_le_candidato (c : Esc) (cs : List Esc) (x : Esc) (hx : x ∈ c :: cs) :
    emolumentoEmDuvida (c :: cs) ≤ x := by
  unfold emolumentoEmDuvida
  have key : ∀ (l : List Esc) (a : Esc), l.foldl min a ≤ a ∧ ∀ y ∈ l, l.foldl min a ≤ y := by
    intro l
    induction l with
    | nil => intro a; simp
    | cons h t ih =>
      intro a
      obtain ⟨h1, h2⟩ := ih (min a h)
      refine ⟨by simp only [List.foldl_cons]; exact Int.le_trans h1 (Int.min_le_left a h), ?_⟩
      intro y hy
      simp only [List.foldl_cons]
      rcases List.mem_cons.mp hy with rfl | hy
      · exact Int.le_trans h1 (Int.min_le_right _ _)
      · exact h2 y hy
  obtain ⟨k1, k2⟩ := key cs c
  rcases List.mem_cons.mp hx with rfl | hx
  · exact k1
  · exact k2 x hx

end Law.Acts.DL_224_1984.P003
