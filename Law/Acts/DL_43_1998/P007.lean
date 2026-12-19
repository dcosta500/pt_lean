import Law.Common

/-!
# Contribuição especial (DL 43/98): duration and allocation of revenue, valuation commission, rates, collection,
# instalments, annulment

## Articles formalized
DL 43/1998 [decreto] art. 4 (20-year duration; 30 % to municipalities; Marvila / Portela de Sacavém / Sacavém split
with Parque EXPO 98; n.º 4 restriction to DL 54/95). Regulation [anexo] art. 5 (incompatibilities in the valuation
commission, oath, substitution of the taxpayer), 8 (valuation period of at most 15 days), 10 (rates 30 % / 20 %),
13 (no assessment below 5000$00), 16 (24-hour remittance), 18 (instalments), 26 (refund on annulment; no annulment
below 2000$00).

## Modelling choices and readings
* Amounts are in escudos (`Nat`); the act predates the euro and its thresholds are stated in escudos.
* Revenue shares (decreto art. 4) are exact fractions in thirtieths of the amount collected: 30 % = 9/30,
  2/3 = 20/30, 30 % of 1/3 = 3/30. The State keeps the remainder (n.º 1: "receita do Estado").
* Decreto art. 4 n.º 4: the EXPO share applies only to contribution "devida durante a vigência do Decreto-Lei
  n.º 54/95"; this is a `Bool` input. For contribution in those parishes not due during DL 54/95 the text gives no
  destination for the two thirds; main reading (`shareSpecialParishes`): n.º 3 b) still governs the municipality
  (3/30) and the rest stays with the State under n.º 1. `leituras_n4_diferem` shows that the alternative reading
  (fall back on n.º 2, 9/30) gives the municipality three times more. Note, not a finding: n.º 1 makes any
  unallocated amount State revenue, so no money is left without an owner.
* Duration (n.º 1): the start date is not in the batch text; the start year is a parameter.
* Anexo art. 5: kinship is `(line, degree)`; barred when in the direct line (any degree) or collateral up to the
  4.º grau. "Motivo justificado" (n.º 4) is a `Bool` input.
* Anexo art. 8: the chefe fixes the period; it may exceed 15 days only with "motivo devidamente justificado"
  (`Bool` input).
* Anexo art. 10: rates in milli-percent (`Rate`), applied to the increase in value (art. 1, outside the batch, read
  from the DB: the contribution falls on "o aumento de valor").
* Anexo art. 18: a plan is valid when requested within the voluntary period, has 1..24 monthly instalments and each
  principal instalment is at least 50000$00; late-payment interest (rate outside the text) is added on top.
  n.º 5: missing one instalment makes all later ones due at once.
* Anexo art. 26 n.º 3 (juros indemnizatórios under LGT art. 43 / CPT) is a pure reference and is not computed.

## Notes (not findings)
* Anexo art. 8 opens with "a declaração referida no número anterior" but has no numbered paragraphs; it means
  art. 7 n.º 1 (read from the DB). Drafting slip, no effect.
* Decreto art. 4 n.º 3 names "Portela de Sacavém"; anexo art. 1 n.º 1 a) 4) lists "Portela" (Loures). Same parish.
* Thresholds are consistent: no assessment below 5000$00 (art. 13), no annulment below 2000$00 (art. 26 n.º 2),
  and the 50000$00 floor of art. 18 means a debt below 100000$00 cannot be split (`prestacoes_exigem_100000`).

## Findings
None.

## Left out
Anexo art. 5 n.º 3 (the oath is only an act before the chefe; its absence feeds n.º 4), art. 18 n.º 4 (where to
obtain the payment document and pay), art. 26 n.º 3 (reference only).
-/

namespace Law.Acts.DL_43_1998.P007

open Law

abbrev Escudos := Nat

/-! ## Decreto art. 4 — duration and allocation -/

/-- Source: DL 43/1998 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The contribution lasts 20 years from its start
year (a parameter). -/
def duracaoAnos : Nat := 20

/-- Source: DL 43/1998 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Contribution still in force in `year`. -/
def emVigor (startYear year : Nat) : Bool := startYear ≤ year && year < startYear + duracaoAnos

/-- Shares of the amount collected, in thirtieths. -/
structure Shares where
  expo : Nat
  municipio : Nat
  estado : Nat
  deriving DecidableEq, Repr

/-- Source: DL 43/1998 [decreto] art. 4 n.º 2 (vigor 1900-01-01). General areas: 30 % (9/30) to the municipality,
rest to the State. -/
def shareGeneral : Shares := ⟨0, 9, 21⟩

/-- Source: DL 43/1998 [decreto] art. 4 n.º 3 n.º 4 (vigor 1900-01-01). Marvila, Portela de Sacavém, Sacavém:
2/3 to Parque EXPO 98 (only for contribution due under DL 54/95), 30 % of the other third to the municipality,
rest to the State (main reading). -/
def shareSpecialParishes (dueUnderDL54_95 : Bool) : Shares :=
  if dueUnderDL54_95 then ⟨20, 3, 7⟩ else ⟨0, 3, 27⟩

/-- Alternative reading of n.º 4: contribution not due under DL 54/95 falls back on n.º 2. -/
def shareSpecialParishesAlt (dueUnderDL54_95 : Bool) : Shares :=
  if dueUnderDL54_95 then ⟨20, 3, 7⟩ else shareGeneral

/-- Source: DL 43/1998 [decreto] art. 4 n.º 2 n.º 3 (vigor 1900-01-01). Share applicable to a property. -/
def shareFor (inSpecialParish dueUnderDL54_95 : Bool) : Shares :=
  if inSpecialParish then shareSpecialParishes dueUnderDL54_95 else shareGeneral

/-- Amount for a share (thirtieths, rounded down). -/
def portion (collected : Escudos) (s : Nat) : Escudos := collected * s / 30

theorem shares_sum_30 (sp due : Bool) :
    (shareFor sp due).expo + (shareFor sp due).municipio + (shareFor sp due).estado = 30 := by
  cases sp <;> cases due <;> decide

/-- In the special parishes the municipality gets 10 % of the collection (30 % of a third), against 30 % elsewhere. -/
theorem municipio_especial_um_terco (due : Bool) :
    (shareSpecialParishes due).municipio * 3 = shareGeneral.municipio := by cases due <;> rfl

theorem leituras_n4_diferem :
    (shareSpecialParishes false).municipio = 3 ∧ (shareSpecialParishesAlt false).municipio = 9 := ⟨rfl, rfl⟩

/-! ## Anexo art. 5 — incompatibilities, substitution -/

inductive Line | recta | colateral
  deriving DecidableEq, Repr

/-- A kinship (by blood or affinity): line and degree. -/
structure Kin where
  line : Line
  degree : Nat
  deriving DecidableEq, Repr

/-- Source: DL 43/1998 [anexo] art. 5 n.º 1 n.º 2 (vigor 1900-01-01). Relevant kinship: direct line, any degree;
collateral up to the 4.º grau. -/
def kinBars (k : Kin) : Bool :=
  match k.line with
  | .recta => true
  | .colateral => k.degree ≤ 4

/-- Source: DL 43/1998 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Two members may sit together unless related. -/
def maySitTogether (kinship : Option Kin) : Bool :=
  match kinship with
  | none => true
  | some k => !kinBars k

/-- Source: DL 43/1998 [anexo] art. 5 n.º 2 (vigor 1900-01-01). An expert may intervene in valuing a property unless
it is his, his relative's, or one he administers. -/
def expertMayValue (ownsIt administersIt : Bool) (ownerKinship : Option Kin) : Bool :=
  !ownsIt && !administersIt && maySitTogether ownerKinship

/-- Source: DL 43/1998 [anexo] art. 5 n.º 3 n.º 4 (vigor 1900-01-01). The taxpayer (or representative) is replaced by an
expert named by the chefe when, without justified reason, he does not take the oath or does not attend. -/
def taxpayerReplaced (tookOath attended justifiedReason : Bool) : Bool :=
  (!tookOath || !attended) && !justifiedReason

theorem colateral_quinto_grau_permitido : maySitTogether (some ⟨.colateral, 5⟩) = true := rfl

theorem recta_qualquer_grau (d : Nat) : maySitTogether (some ⟨.recta, d⟩) = false := rfl

/-! ## Anexo art. 8 — valuation period -/

/-- Source: DL 43/1998 [anexo] art. 8 (vigor 1900-01-01). The period fixed by the chefe may not exceed 15 days,
save duly justified reason. -/
def prazoAvaliacaoValido (dias : Nat) (motivoJustificado : Bool) : Bool := dias ≤ 15 || motivoJustificado

/-! ## Anexo art. 10 — rates -/

inductive Area | a | b
  deriving DecidableEq, Repr

/-- Source: DL 43/1998 [anexo] art. 10 (vigor 1900-01-01). Rate in milli-percent: area a) 30 %, area b) 20 %. -/
def taxa : Area → Rate
  | .a => 30000
  | .b => 20000

/-- Source: DL 43/1998 [anexo] art. 10 (vigor 1900-01-01). Contribution on an increase in value, in units of
10⁻⁵ escudo (exact). -/
def contribuicaoScaled (aumento : Int) (ar : Area) : Int := aumento * taxa ar

theorem area_a_paga_mais (x : Int) (h : 0 < x) : contribuicaoScaled x .b < contribuicaoScaled x .a := by
  simp only [contribuicaoScaled, taxa]; omega

/-! ## Anexo art. 13 and 26 — minimum amounts, refund -/

/-- Source: DL 43/1998 [anexo] art. 13 (vigor 1900-01-01). No assessment (even additional) below 5000$00. -/
def liquidacaoEfectuada (montante : Escudos) : Bool := 5000 ≤ montante

/-- Source: DL 43/1998 [anexo] art. 26 n.º 2 (vigor 1900-01-01). No annulment below 2000$00. -/
def anulacaoAdmitida (montante : Escudos) : Bool := 2000 ≤ montante

/-- Source: DL 43/1998 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Refund when the assessment is annulled (ex officio or
by a final decision) and the contribution was paid. -/
def reembolso (anuladaOficiosamente decisaoTransitada pago : Bool) : Bool :=
  (anuladaOficiosamente || decisaoTransitada) && pago

/-! ## Anexo art. 16 — remittance -/

/-- Source: DL 43/1998 [anexo] art. 16 (vigor 1900-01-01). The treasury remits the original collection document to
the tax office within 24 hours of payment. -/
def remessaATempo (horasDesdePagamento : Nat) : Bool := horasDesdePagamento ≤ 24

/-! ## Anexo art. 18 — instalments -/

/-- Source: DL 43/1998 [anexo] art. 18 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Valid plan: requested within the voluntary
period, 1..24 monthly instalments, each principal instalment at least 50000$00 (interest added on top). -/
def planoValido (requeridoNoPrazo : Bool) (prestacoes : List Escudos) : Bool :=
  requeridoNoPrazo && 1 ≤ prestacoes.length && prestacoes.length ≤ 24 && prestacoes.all (50000 ≤ ·)

/-- Source: DL 43/1998 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Amount of instalment = principal + late interest
(interest from the voluntary deadline to the month of payment; computed outside the text). -/
def valorPrestacao (principal jurosMora : Escudos) : Escudos := principal + jurosMora

/-- Source: DL 43/1998 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Once instalment `k` (0-based) is missed, instalment
`j` is due immediately iff `j > k`. -/
def vencimentoImediato (falhada j : Nat) : Bool := falhada < j

/-- Lower bound on the debt of any valid plan: at least 50000$00 per instalment. -/
theorem plano_total_minimo (r : Bool) (p : List Nat) (hv : planoValido r p = true) :
    50000 * p.length ≤ p.sum := by
  have hall : ∀ x ∈ p, 50000 ≤ x := by
    simp [planoValido] at hv
    exact hv.2
  clear hv
  induction p with
  | nil => simp
  | cons x xs ih =>
    simp only [List.length_cons, List.sum_cons]
    have hx : 50000 ≤ x := hall x (by simp)
    have h2 : 50000 * xs.length ≤ xs.sum := ih (fun y hy => hall y (by simp [hy]))
    omega

/-- A debt split in at least two valid instalments is at least 100000$00. -/
theorem prestacoes_exigem_100000 (r : Bool) (p : List Nat) (hv : planoValido r p = true)
    (h2 : 2 ≤ p.length) : 100000 ≤ p.sum := by
  have := plano_total_minimo r p hv
  omega

end Law.Acts.DL_43_1998.P007
