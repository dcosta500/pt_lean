import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 247/2025 (PEPAC, LEADER / DLBC support), chapter VII: candidaturas, acceptance, obligations,
# execution, payment requests, reductions

## Articles formalized
46 (opinion and decision on candidaturas: who decides, 45 / 60 / 5 / 10 / 5 working-day periods),
47 (termo de aceitação: 30 working days, caducidade), 48 (beneficiaries' obligations: retention, 5-year
locks, start proof, 90-day non-interruption, 24-month professional capacity, revocation grounds),
49 (6 / 24 months to start / conclude), 51 (payment requests: payment means, advance ≤ 50 % with a 100 %
guarantee, 10 % minimum, 90 working-day interim, 90-day final request, PEPAC closure cutoff),
52 (45 working-day opinion on payment requests), 55 n.ºs 3–4 (10 % declared/validated reduction, cap).
Nothing is triaged.

## Modelling choices and readings
* Days are `Date.toDays` numbers. "Dias úteis" are counted with `Law.Prazos.addC C.biz` (start day
  excluded, Saturdays, Sundays and holidays skipped, as in CPA art. 87 b)–c)); the transfer of an end
  falling on a tolerância de ponto (CPA 87 f)–g)) is left out. "Dias seguidos" are plain day numbers.
  Months use `Law.Prazos.addMonths` (CC 279 c)); "seis meses antes" uses the mirror `subMonths`.
* A deadline "no prazo de n dias" is met when the act day is `≤` the computed last day.
* Judgment inputs (`justified`, "casos excecionais e devidamente justificados", the AG's acceptance,
  extensions) are `Bool`/`Nat` inputs. An authorised extension of art. 49 is a number of extra months.
* Art. 46 n.º 2: a candidatura is "conflicted" if presented by the GAL, by the EG of a GAL without legal
  personality, by an OG or ETL member, or by a person under CPA art. 69 n.º 1 b) (an input flag).
* Art. 51 n.º 5 "de forma proporcional": each request deducts `advance · request / approved` (Int division,
  the statute does not say how to round).
* Art. 51 n.º 14 "No ano do encerramento": read as a flag on the request (`closureRegime`); the closure
  date itself is published by IFAP, so it is an input.
* Art. 55 n.º 3 "diferença … superior a 10 %" does not say 10 % of what: reading `byValidated` (base =
  validated amount) and `byDeclared` (base = declared). "Reduzido na mesma proporção" is read as paying on
  the validated amount, the "redução adicional" as a further deduction of the difference; n.º 4 (sum of
  reductions ≤ the whole support) floors the payment at 0. Amounts are in support terms (Cents).

## Theorems (no findings claimed)
* `confirmation_within_75`: a decision taken on time (46 n.º 6) is confirmed and notified (46 n.º 7) at
  the latest 75 working days after the data-limite.
* `interim_window_ge_124`, `nonInterruption_binds_first`: art. 51 n.º 7 (90 working days from the
  liquidation of the previous request) always allows ≥ 124 calendar days, so art. 48 n.º 2 f) (a request
  every 90 "dias seguidos", revocation ground under 48 n.º 5) always bites first: art. 51 n.º 7 is never the
  binding limit when 48 f) applies. Both can be complied with, so this is a note, not a finding.
* `startProof_needs_10pct`: under 48 n.º 2 a) start is proved by a non-advance payment request, which under
  51 n.º 6 must be ≥ 10 % of the approved public expenditure (unless it is the pre-submission first
  request or the operation is unit-cost only): "starting" in fact requires executing and paying ~10 %.
* `at_most_ten_requests`: with the 10 % floor, at most 10 regular requests fit in the approved amount.
* `readings55_differ`, `cliff55`, `pay55_bounds`, `cap55_binds_iff`: the two readings of 55 n.º 3 differ;
  one more cent declared can cost 11 % of the support; the n.º 4 floor binds exactly when the declared
  amount is at least twice the validated one.

## Notes (not findings)
* 46 n.ºs 6–7 give a decision deadline only for the GAL's órgão de gestão; for n.º 2 candidaturas decided by
  the AG president (n.º 4) the portaria sets no decision period, and n.º 7 (confirmation by that same
  president) is then idle. CPA general rules fill the gap.
* 46 n.º 3 is consistent with DL 12/2023 art. 11 n.º 4 (read: a single request for clarifications), and
  47 n.º 2 repeats DL 12/2023 art. 12 n.º 2 (read: 30 working days, same exception).
* 48 n.º 2 c) "conta bancária única, ainda que não exclusiva" vs 51 n.º 3 "conta bancária específica afeta à
  operação": loose wording, read as the same single account.
* 51 n.ºs 11–13 are revoked in the DB text.

## Left out
48 n.º 1 a)–c), e)–j), n.º 2 b)–d), n.º 3 (qualitative duties, only listed as `Bool` obligations where they
carry a revocation ground); 51 n.ºs 1–2 (electronic submission); 52 n.º 5 and 55 n.ºs 1–2 (references to
Reg. (UE) 2021/2116, Portaria 54-L/2023 and annex XV, which is not in this batch).
-/

namespace Law.Acts.Portaria_247_2025.P014
open Law Law.Date Law.Prazos

/-! ## Common pieces -/

/-- Last day of a period of `n` working days after day `s` (start excluded), calendar `C`. -/
def du (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-- `t` minus `k` months, day clamped to the end of the month (mirror of CC 279 c)). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

/-! ## Art. 46 — opinion and decision on candidaturas -/

/-- Who presents the candidatura (art. 46 n.º 2). -/
inductive Applicant
  | gal | egOfGalWithoutLP | ogMember | etlMember | cpa69b | other
  deriving DecidableEq, Repr

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Candidaturas whose opinion is
moved from the ETL to the PEPAC managing authority (GAL, EG of a GAL without legal personality, OG / ETL
members, persons under CPA art. 69 n.º 1 b)). -/
def conflicted : Applicant → Bool
  | .other => false
  | _ => true

inductive Body
  | etl | managingAuthority | galOG | agPresident
  deriving DecidableEq, Repr

/-- Source: Portaria 247/2025 [decreto] art. 46 n.ºs 1, 2 (vigor 1900-01-01). Body issuing the opinion:
the ETL, or the PEPAC managing authority (or its delegate) in n.º 2 cases. -/
def opinionBy (a : Applicant) : Body := if conflicted a then .managingAuthority else .etl

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Decision body: the GAL's órgão de
gestão, or in n.º 2 cases the president of the AG's Comissão Diretiva. -/
def decisionBy (a : Applicant) : Body := if conflicted a then .agPresident else .galOG

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Opinion within 45 working days
from the data-limite of submission. -/
def opinionDeadline (C : Cal) (dataLimite : Nat) : Nat := du C dataLimite 45

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 6 (vigor 1900-01-01). GAL OG decision within 60 working
days from the data-limite; registration in SI PEPAC within 5 working days of the decision. -/
def decisionDeadline (C : Cal) (dataLimite : Nat) : Nat := du C dataLimite 60
def registrationDeadline (C : Cal) (decision : Nat) : Nat := du C decision 5

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 7 (vigor 1900-01-01). The decision takes effect only on
confirmation by the AG president, within 10 working days of the decision, notified in the following 5. -/
def confirmationDeadline (C : Cal) (decision : Nat) : Nat := du C decision 10
def notificationDeadline (C : Cal) (decision : Nat) : Nat := du C (confirmationDeadline C decision) 5
def decisionEffective (confirmed : Bool) : Bool := confirmed

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 3 (vigor 1900-01-01). Failure to deliver requested
documents or to answer is a ground for non-approval (only when a request was made). -/
def nonApprovalGround46 (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 247/2025 [decreto] art. 46 n.º 5 (vigor 1900-01-01). The final decision requires a
prior hearing of the applicant. -/
def finalDecisionLawful (heard : Bool) : Bool := heard

theorem confirmation_within_75 (C : Cal) (dl dec : Nat) (h : dec ≤ decisionDeadline C dl) :
    confirmationDeadline C dec ≤ du C dl 70 ∧ notificationDeadline C dec ≤ du C dl 75 := by
  have e1 := addC_add C.biz dl 60 10
  have e2 := addC_add C.biz dl 70 5
  rw [show (60:Nat) + 10 = 70 from rfl] at e1
  rw [show (70:Nat) + 5 = 75 from rfl] at e2
  unfold confirmationDeadline notificationDeadline du
  unfold decisionDeadline du at h
  have h1 : addC C.biz dec 10 ≤ addC C.biz (addC C.biz dl 60) 10 := addC_mono_s C.biz h 10
  have h2 : addC C.biz (addC C.biz dec 10) 5 ≤ addC C.biz (addC C.biz dl 70) 5 :=
    by rw [e1]; exact addC_mono_s C.biz h1 5
  rw [e1, e2]; exact ⟨h1, h2⟩

/-! ## Art. 47 — termo de aceitação -/

/-- Source: Portaria 247/2025 [decreto] art. 47 n.º 2 (vigor 1900-01-01). The approval lapses unless the
termo is submitted within 30 working days of the notification of its availability, save a justified
reason not attributable to the beneficiary and accepted by the AG. -/
def acceptanceDeadline (C : Cal) (notif : Nat) : Nat := du C notif 30
def approvalLapses (C : Cal) (notif : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submitted with
    | none => true
    | some s => decide (acceptanceDeadline C notif < s)

/-! ## Art. 49 — execution periods -/

/-- Source: Portaria 247/2025 [decreto] art. 49 n.ºs 1, 2 (vigor 1900-01-01). Start within 6 and conclude
within 24 months of the authenticated termo de aceitação, unless the aviso provides otherwise
(`aviso`), plus any extension (`ext` months) authorised by the AG president. -/
def startDeadline (accept : Date) (aviso : Option Nat) (ext : Nat) : Date :=
  addMonths accept (aviso.getD 6 + ext)
def concludeDeadline (accept : Date) (aviso : Option Nat) (ext : Nat) : Date :=
  addMonths accept (aviso.getD 24 + ext)

/-! ## Art. 51 — payment requests -/

structure PayReq where
  day : Nat          -- submission day (toDays)
  advance : Bool     -- request "a título de adiantamento"
  amount : Cents     -- public expenditure requested
  preSubmissionFirst : Bool  -- first request, for expenses before the candidatura

/-- Source: Portaria 247/2025 [decreto] art. 51 n.º 3 (vigor 2026-09-09). Only expenses paid by transfer,
debit or cheque, proven by the statement of the operation's account, are accepted. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq
def expenseAccepted (unitCostOnly : Bool) (m : PayMeans) (onStatement : Bool) : Bool :=
  unitCostOnly || ((m == .transfer || m == .debit || m == .cheque) && onStatement)

/-- Source: Portaria 247/2025 [decreto] art. 51 n.º 4 (vigor 2026-09-09). Advance ≤ 50 % of the approved
public expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (adv approved guarantee : Cents) : Bool :=
  decide (0 ≤ adv) && decide (2 * adv ≤ approved) && decide (adv ≤ guarantee)

/-- Source: Portaria 247/2025 [decreto] art. 51 n.º 5 (vigor 2026-09-09). Proportional regularisation of
the advance in each request (rounding not stated: Int division). -/
def advanceDeduction (adv request approved : Cents) : Cents := adv * request / approved

/-- Source: Portaria 247/2025 [decreto] art. 51 n.ºs 6, 10 (vigor 2026-09-09). Each request ≥ 10 % of the
approved public expenditure, except the first one for pre-submission expenses; not applicable to
operations approved only with unit costs. -/
def minAmountOk (unitCostOnly : Bool) (approved : Cents) (r : PayReq) : Bool :=
  unitCostOnly || r.preSubmissionFirst || decide (approved ≤ 10 * r.amount)

/-- Source: Portaria 247/2025 [decreto] art. 51 n.ºs 7, 10 (vigor 2026-09-09). Interim requests within 90
working days of the liquidation of the previous one (not for unit-cost-only operations). -/
def interimDeadline (C : Cal) (prevLiquidation : Nat) : Nat := du C prevLiquidation 90
def interimOk (C : Cal) (unitCostOnly : Bool) (prevLiquidation sub : Nat) : Bool :=
  unitCostOnly || decide (sub ≤ interimDeadline C prevLiquidation)

/-- Source: Portaria 247/2025 [decreto] art. 51 n.ºs 8, 9, 14 (vigor 2026-09-09). The last request within
90 consecutive days of the conclusion (plus any IFAP extension `ext`), on pain of rejection; under the
PEPAC closure regime also no later than six months before the published closure date. -/
def lastRequestOk (conclusion sub : Date) (ext : Nat) (closure : Option Date) : Bool :=
  decide (sub.toDays ≤ conclusion.toDays + 90 + ext) &&
    match closure with
    | none => true
    | some c => decide (sub ≤ subMonths c 6)

/-! ## Art. 48 — obligations -/

/-- Source: Portaria 247/2025 [decreto] art. 48 n.º 1 d) (vigor 2026-09-09). Keep documents three years
from the closure (or EC acceptance of the closure declaration), or longer if national or State-aid law says. -/
def retentionEnd (closureBase : Date) (longer : Option Date) : Date :=
  let base := addMonths closureBase 36
  match longer with
  | some o => if base < o then o else base
  | none => base

/-- Source: Portaria 247/2025 [decreto] art. 48 n.º 2 e), g) (vigor 2026-09-09). For five years from the
liquidation of the last payment: no lease or sale of co-financed assets without AG authorisation (e), and
ownership of the investment parcels kept (g). -/
def lockEnd (lastLiquidation : Date) : Date := addMonths lastLiquidation 60
def mayLeaseOrSell (lastLiquidation t : Date) (authorised : Bool) : Bool :=
  authorised || decide (lockEnd lastLiquidation < t)

/-- Source: Portaria 247/2025 [decreto] art. 48 n.º 2 a), n.º 6 (vigor 2026-09-09). Start proved by a
non-advance payment request within the start deadline, or (unit-cost operations only) a dated geo-referenced
photo / other document within it. -/
def startProven (reqs : List PayReq) (deadline : Nat) (unitCostOnly altProof : Bool) : Bool :=
  reqs.any (fun r => !r.advance && decide (r.day ≤ deadline)) || (unitCostOnly && altProof)

/-- Source: Portaria 247/2025 [decreto] art. 48 n.º 2 f) (vigor 2026-09-09). No interruption longer than 90
consecutive days: consecutive non-advance request days (from the reference day) at most 90 days apart. -/
def noGapOver90 : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a + 90) && noGapOver90 (b :: rest)
  | _ => true

/-- Source: Portaria 247/2025 [decreto] art. 48 n.º 2 h) (vigor 2026-09-09). Chapter IV supports:
professional capacity within 24 months of acceptance, or by the last payment request if earlier. -/
def capacityDeadline (accept : Date) (lastRequest : Option Date) : Date :=
  let d := addMonths accept 24
  match lastRequest with
  | some l => if l < d then l else d
  | none => d

/-- Source: Portaria 247/2025 [decreto] art. 48 n.ºs 4, 5, 7, 8 (vigor 2026-09-09). Grounds liable to
revoke the approval: missed start proof or non-interruption (48 n.º 2 a), f), unless extended), a late
last request (art. 51 n.º 8, unless extended under n.º 9), missed art. 49 execution periods. -/
def revocationGround (startOk nonInterruptionOk lastRequestOk executionOk : Bool) : Bool :=
  !startOk || !nonInterruptionOk || !lastRequestOk || !executionOk

/-! ## Art. 52 — analysis of payment requests -/

/-- Source: Portaria 247/2025 [decreto] art. 52 n.ºs 1, 2 (vigor 1900-01-01). Opinion within 45 working
days of submission; missing complementary elements are a ground for non-approval of the request. -/
def payOpinionDeadline (C : Cal) (sub : Nat) : Nat := du C sub 45
def payNonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 55 — reductions -/

inductive Base55 | byValidated | byDeclared
  deriving DecidableEq

/-- Source: Portaria 247/2025 [decreto] art. 55 n.ºs 3, 4 (vigor 1900-01-01). If declared − validated
exceeds 10 % (of the base), pay validated minus the difference; total reductions never beyond the support. -/
def exceeds55 (b : Base55) (declared validated : Cents) : Bool :=
  let base := match b with | .byValidated => validated | .byDeclared => declared
  decide (base < 10 * (declared - validated))
def pay55 (b : Base55) (declared validated : Cents) : Cents :=
  if exceeds55 b declared validated then max 0 (validated - (declared - validated)) else validated

/-! ## Theorems -/

/-- 90 working days always span at least 124 calendar days, whatever the holiday calendar. -/
theorem interim_window_ge_124 (C : Cal) (liq : Nat) : liq + 124 ≤ interimDeadline C liq := by
  have h1 := (bizW_bounds liq 90 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) liq 90
  unfold interimDeadline du; omega

/-- Art. 48 n.º 2 f) is always stricter than art. 51 n.º 7: a request that respects the 90-day
non-interruption limit counted from the previous submission is always inside the 51 n.º 7 window, and that
window outlasts the 48 f) one by ≥ 34 days. -/
theorem nonInterruption_binds_first (C : Cal) (prevSub liq sub : Nat) (hl : prevSub ≤ liq)
    (h : sub ≤ prevSub + 90) : interimOk C false liq sub = true ∧ prevSub + 90 + 34 ≤ interimDeadline C liq := by
  have := interim_window_ge_124 C liq
  refine ⟨?_, by omega⟩
  simp [interimOk]; omega

/-- A regular (non-exempt) request proving start under 48 n.º 2 a) must be ≥ 10 % of the approved public
expenditure (51 n.º 6). -/
theorem startProof_needs_10pct (approved : Cents) (r : PayReq) (hr : r.preSubmissionFirst = false)
    (h : minAmountOk false approved r = true) : approved ≤ 10 * r.amount := by
  simp [minAmountOk, hr] at h; exact h

theorem sum_floor (A : Int) : ∀ l : List Int, (∀ x ∈ l, A ≤ 10 * x) → l.length * A ≤ 10 * l.sum
  | [], _ => by simp
  | x :: xs, h => by
    have hx := h x (by simp)
    have ih := sum_floor A xs (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, List.sum_cons]
    rw [Int.natCast_add, Int.add_mul]; simp; omega

/-- With the 10 % floor (51 n.º 6), at most 10 regular requests fit in a positive approved amount. -/
theorem at_most_ten_requests (A : Int) (hA : 0 < A) (l : List Int) (h : ∀ x ∈ l, A ≤ 10 * x)
    (hs : l.sum ≤ A) : l.length ≤ 10 := by
  have := sum_floor A l h
  have h2 : (l.length : Int) * A ≤ 10 * A := by omega
  have h3 : (l.length : Int) ≤ 10 := Int.le_of_mul_le_mul_right h2 hA
  omega

/-- The two readings of 55 n.º 3 differ: 111 declared, 100 validated. -/
theorem readings55_differ : pay55 .byValidated 111 100 = 89 ∧ pay55 .byDeclared 111 100 = 100 := by
  decide

/-- Cliff: one more unit declared (110 → 111 on 100 validated) costs 11 % of the support. -/
theorem cliff55 : pay55 .byValidated 110 100 = 100 ∧ pay55 .byValidated 111 100 = 89 := by decide

/-- The payment is never negative (n.º 4) and never above the validated amount. -/
theorem pay55_bounds (b : Base55) (d v : Cents) (hv : 0 ≤ v) : 0 ≤ pay55 b d v ∧ pay55 b d v ≤ v := by
  unfold pay55
  split
  · rename_i h
    cases b <;> simp [exceeds55] at h <;> unfold Cents at * <;> omega
  · unfold Cents at *; omega

/-- When the reduction applies, the n.º 4 floor binds exactly when declared ≥ 2 · validated. -/
theorem cap55_binds_iff (b : Base55) (d v : Cents) (h : exceeds55 b d v = true) :
    pay55 b d v = 0 ↔ 2 * v ≤ d := by
  simp only [pay55, h, if_true]; unfold Cents at *; omega

end Law.Acts.Portaria_247_2025.P014
