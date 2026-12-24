import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria n.º 277-A/2010 (regulamenta o Programa Porta 65) — batch 007

## Articles formalized
Context `decreto`: 2, 7, 7-A, 7-B, 8, 9-A, 12, 13, 14, 16.
Nothing triaged (`results/triage/Portaria_277_A_2010_007.jsonl` is empty).

Outside the batch, read from the DB and defined locally with their own `Source:` line:
DL 308/2007 art. 16-E n.º 3 and 4 (Porta 65 + amount, cited by art. 2 n.º 3) and art. 12 n.º 2 (cessation by the
beneficiary, cited by art. 2 n.º 4).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent; `scaled` products are in 10⁻⁵ cent. No rounding (the text gives none).
* Art. 2 n.º 2: the percentages of quadro I and the score map of quadro V are only "(ver documento original)" in
  the DB (anexo). They are a parameter `pct : Nat → Rate` (score ↦ percentage); the rule formalized is that the
  percentage applies to `min (renda máxima de referência) (renda paga)`.
* Art. 2 n.º 3: the Porta 65 + amount is rent minus the maximum effort rate (35/40/45 % by month band) applied to
  household income (DL 308/2007 art. 16-E n.º 3), bounded by 50 € and 200 € (16-E n.º 4).
* Art. 2 n.º 4: 12 payments, each by day 8 of its month; fewer if the beneficiary ceases the support earlier
  (DL 308/2007 art. 12 n.º 2), modelled as the month after which the beneficiary ceased.
* Art. 7 n.º 6: DL 308/2007 age limits are checked on the first day of the month of submission; art. 7 n.º 1 c)
  (birth-certificate number for under-6s) uses the submission date itself, as its text says.
* Art. 7 n.º 7 and the "dois meses" periods: `addMonths` keeps the day and clamps to the month's last day.
* Interoperability (art. 7 n.º 3–4, 7-A n.º 10–11, 8 n.º 3–4, 9-A n.º 4–5): data obtained by IHRU prevails over
  data supplied by the applicant, and the applicant need not supply it (`effective`, `mustSupply`).
* Art. 7-A n.º 4/7: the drop "superior a 20 %" is strict; the comparison with "os três meses precedentes" uses
  their monthly average (sum / 3); either baseline (preceding quarter or homologous period) suffices ("ou").
* Art. 7-B n.º 2: `R` names both the score component and the monthly income ("Rendimento = 100 − 25 (R/RMMG),
  sendo R, o rendimento mensal"). Read as score component `100 − 25·income/RMMG`. We compute `P·RMMG·100` exactly
  (`rankScaled`), which orders candidates like `P` for a fixed RMMG > 0. Ties are not resolved by the text.
  `score_nonpos_from_four_rmmg`: the income component is ≤ 0 once income ≥ 4 RMMG (whether such households can
  reach this stage depends on DL 308/2007 income limits, not read here — a note, not a finding).
* Art. 7-B n.º 1: approvals in ranking order while the cumulative cost stays within 1/12 of the annual budget
  (`12 · cost ≤ annual`); the deadline is day 20 of the month after the application.
* Art. 12 n.º 2 / art. 14 n.º 1: working days are given by an `isWorkingDay` predicate (holidays are outside the
  text); days are counted from the day after the trigger.
* Art. 13: "quatro períodos ... com início nos meses de Abril, Setembro e Dezembro ... dois períodos consecutivos no
  mês de Abril" is internally consistent (2 + 1 + 1 = 4). `april_first_start_le_15`: since both April periods start
  in April and last ≥ 15 days, the first must start on or before 15 April.
* Art. 14 n.º 1 (45 working days, all of Porta 65) and art. 7-B n.º 1 (Porta 65 - Jovem, day 20 of the next month)
  and art. 14 n.º 2 (carry-over to next year) vs 7-B n.º 3 (carry-over to next month): read as general rule vs the
  later special rule for Porta 65 - Jovem; both are maxima, so no conflict (note). Likewise art. 13's four
  application windows coexist with monthly approval in 7-B (note).
* Art. 16: five years after the last payment, same day/month (29 Feb ↦ 28 Feb).

## Findings
* Art. 9-A n.º 4 (wrong reference): «fica dispensado de facultar os elementos de informação
  previstos no n.º 1», but n.º 1 lists requirements, not information elements. The elements are in
  n.º 2 («são atualizadas com os seguintes elementos de informação»), to which n.º 3 already points
  («previstos no número anterior»; cf. art. 7-A n.º 10, «previstos nos números anteriores»). The
  target is clear, so the applicant is dispensed from the n.º 2 elements that IHRU obtains by
  interoperability (`dispensedIntended`). `art9A_dispensed_literal_eq_false` and
  `art9A_readings_differ` only illustrate what the reference would do if it were followed to n.º 1.

## Left out
* The content of quadros I–V (not in the DB text).
* The documentary lists of art. 7 n.º 1, 7-A n.º 1–5 and 8 n.º 1 beyond the conditional elements modelled
  (`art7A_requiredExtra`, `art8_proofMonths`); art. 8 n.º 2 / 7-A n.º 6 (duodécimos "nas devidas proporções") is
  taken as an input monthly figure.
* Art. 7 n.º 5 / 7-A n.º 12 / 8 n.º 5 / 9-A n.º 6 (applicant regularises with the public entities): no decidable
  condition.
-/

namespace Law.Acts.Portaria_277_A_2010.P007

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day and clamping to the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := (t.m - 1) + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years, same day and month; 29 February becomes 28 February in a common year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Full years of age on date `d` for someone born on `b`. -/
def ageOn (b d : Date) : Nat :=
  d.y - b.y - (if d.m < b.m ∨ (d.m = b.m ∧ d.d < b.d) then 1 else 0)

/-! ## Art. 2 — monthly subsidy -/

/-- Source: Portaria 277-A/2010 [decreto] art. 2 n.º 2 (vigor 2024-09-01). Porta 65 - Jovem: base is the lower of
the maximum reference rent and the rent paid. -/
def jovemBase (rendaMaxRef rendaPaga : Cents) : Cents := min rendaMaxRef rendaPaga

/-- Source: Portaria 277-A/2010 [decreto] art. 2 n.º 2 (vigor 2024-09-01). Porta 65 - Jovem monthly subsidy
(10⁻⁵ cent): quadro I percentage for the quadro V score (parameter `pct`) applied to `jovemBase`. -/
def jovemSubsidy (pct : Nat → Rate) (score : Nat) (rendaMaxRef rendaPaga : Cents) : Int :=
  scaled (jovemBase rendaMaxRef rendaPaga) (pct score)

/-- Rent paid above the maximum reference rent never increases the Porta 65 - Jovem subsidy. -/
theorem jovem_rent_above_cap_irrelevant (pct : Nat → Rate) (s : Nat) (rmr r1 r2 : Cents)
    (h1 : rmr ≤ r1) (h2 : rmr ≤ r2) :
    jovemSubsidy pct s rmr r1 = jovemSubsidy pct s rmr r2 := by
  unfold jovemSubsidy jovemBase
  rw [Int.min_eq_left h1, Int.min_eq_left h2]

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 3 (vigor 1900-01-01). Maximum effort rate by month of support:
35 % (months 1–12), 40 % (13–36), 45 % (37–60); none outside 1–60. -/
def plusEffortRate (month : Nat) : Option Rate :=
  if 1 ≤ month ∧ month ≤ 12 then some 35000
  else if 13 ≤ month ∧ month ≤ 36 then some 40000
  else if 37 ≤ month ∧ month ≤ 60 then some 45000
  else none

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 3 (vigor 1900-01-01). Porta 65 + raw support (10⁻⁵ cent): rent due
minus the effort rate applied to household income. -/
def plusRaw (renda rendimento : Cents) (rate : Rate) : Int :=
  renda * 100000 - scaled rendimento rate

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 4 (vigor 1900-01-01). Monthly support bounded by 50,00 € and
200,00 € (in 10⁻⁵ cent). -/
def plusClamp (x : Int) : Int := max (5000 * 100000) (min (20000 * 100000) x)

/-- Source: Portaria 277-A/2010 [decreto] art. 2 n.º 3 (vigor 2024-09-01). Porta 65 + monthly subsidy computed
under DL 308/2007 art. 16-E n.º 3 (with the bounds of n.º 4); `none` outside months 1–60. -/
def plusSubsidy (renda rendimento : Cents) (month : Nat) : Option Int :=
  (plusEffortRate month).map fun r => plusClamp (plusRaw renda rendimento r)

theorem plusEffortRate_some_iff (m : Nat) : (plusEffortRate m).isSome ↔ 1 ≤ m ∧ m ≤ 60 := by
  unfold plusEffortRate
  by_cases a : 1 ≤ m ∧ m ≤ 12 <;> by_cases b : 13 ≤ m ∧ m ≤ 36 <;>
    by_cases c : 37 ≤ m ∧ m ≤ 60 <;> simp [a, b, c] <;> omega

/-- The support decreases (weakly) with the month band, for non-negative income (16-E n.º 2 "decrescente"). -/
theorem plus_decreasing (renda inc : Cents) (hinc : 0 ≤ inc) (m1 m2 : Nat) (r1 r2 : Rate)
    (h1 : plusEffortRate m1 = some r1) (h2 : plusEffortRate m2 = some r2) (hm : m1 ≤ m2) :
    plusClamp (plusRaw renda inc r2) ≤ plusClamp (plusRaw renda inc r1) := by
  have hr : r1 ≤ r2 := by
    unfold plusEffortRate at h1 h2
    split at h1 <;> split at h2 <;> (try split at h1) <;> (try split at h2) <;>
      (try split at h1) <;> (try split at h2) <;> simp at h1 h2 <;> unfold Rate at * <;> omega
  have : plusRaw renda inc r2 ≤ plusRaw renda inc r1 := by
    unfold plusRaw scaled
    have := Int.mul_le_mul_of_nonneg_left hr hinc
    omega
  unfold plusClamp
  omega

/-- Whatever rent and income, a Porta 65 + payment lies within 50 € and 200 €; in particular a household whose rent
is below its effort share still receives 50 € (a consequence of DL 308/2007 art. 16-E n.º 4, outside this batch). -/
theorem plus_bounds (renda inc : Cents) (m : Nat) (x : Int) (h : plusSubsidy renda inc m = some x) :
    5000 * 100000 ≤ x ∧ x ≤ 20000 * 100000 := by
  unfold plusSubsidy at h
  cases hr : plusEffortRate m with
  | none => simp [hr] at h
  | some r =>
    simp [hr] at h
    subst h
    unfold plusClamp
    omega

/-- Source: Portaria 277-A/2010 [decreto] art. 2 n.º 4 (vigor 2024-09-01). Payment for month `m` of year `y` is on
time iff made in that month by day 8. -/
def paidOnTime (y m : Nat) (pay : Date) : Prop := pay.y = y ∧ pay.m = m ∧ pay.d ≤ 8

instance (y m : Nat) (p : Date) : Decidable (paidOnTime y m p) := by
  unfold paidOnTime; infer_instance

/-- Source: DL 308/2007 [corpo] art. 12 n.º 2 (vigor 2017-11-27). The beneficiary may cease the support at any
moment (`ceasedAfter k`: no payment after the k-th). -/
def ceasedPayments (ceasedAfter : Option Nat) : Nat :=
  match ceasedAfter with
  | none => 12
  | some k => min k 12

/-- Source: Portaria 277-A/2010 [decreto] art. 2 n.º 4 (vigor 2024-09-01). Number of payments: 12, without
prejudice to cessation by the beneficiary (DL 308/2007 art. 12 n.º 2). -/
def numberOfPayments (ceasedAfter : Option Nat) : Nat := ceasedPayments ceasedAfter

theorem numberOfPayments_le_12 (c : Option Nat) : numberOfPayments c ≤ 12 := by
  unfold numberOfPayments ceasedPayments; cases c <;> simp <;> omega

/-! ## Interoperability (art. 7 n.º 3–4, 7-A n.º 10–11, 8 n.º 3–4, 9-A n.º 5) -/

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 4 (vigor 2024-09-01). Data obtained by IHRU through
interoperability prevail over data supplied by the applicant (same rule: 7-A n.º 11, 8 n.º 4, 9-A n.º 5). -/
def effective {α : Type} (fromIHRU fromApplicant : Option α) : Option α :=
  match fromIHRU with
  | some v => some v
  | none => fromApplicant

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 3 (vigor 2024-09-01). The applicant must supply an element of
n.º 1 only if IHRU did not obtain it through interoperability (same rule: 7-A n.º 10). -/
def mustSupply {α : Type} (fromIHRU : Option α) : Bool := fromIHRU.isNone

theorem ihru_prevails {α : Type} (v : α) (a : Option α) : effective (some v) a = some v := rfl

/-! ## Art. 7 — Porta 65 - Jovem applications -/

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 6 (vigor 2024-09-01). Age limits of DL 308/2007 refer to the
first day of the month of submission. -/
def ageReferenceDate (submission : Date) : Date := ⟨submission.y, submission.m, 1⟩

/-- Age that counts for the DL 308/2007 limits. -/
def relevantAge (birth submission : Date) : Nat := ageOn birth (ageReferenceDate submission)

/-- A birthday later in the submission month does not count: born 1989-05-20, applying 2024-05-25, the relevant
age is 34 though the applicant is 35 on the submission date. -/
example : relevantAge ⟨1989, 5, 20⟩ ⟨2024, 5, 25⟩ = 34 ∧ ageOn ⟨1989, 5, 20⟩ ⟨2024, 5, 25⟩ = 35 := by decide

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 1 c) (vigor 2024-09-01). The birth-certificate number is
required for members under 6 on the submission date. -/
def needsBirthCertNumber (birth submission : Date) : Bool := ageOn birth submission < 6

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 7 (vigor 2024-09-01). Payment requires registering the lease
on the Finance portal within two months of publication of results; otherwise the application is excluded. -/
def leaseRegistrationDeadline (resultsPublished : Date) : Date := addMonths resultsPublished 2

/-- Source: Portaria 277-A/2010 [decreto] art. 7 n.º 7 (vigor 2024-09-01). Payment allowed (`true`) or exclusion
(`false`), given the lease registration date if any. -/
def jovemPaymentAllowed (resultsPublished : Date) (registered : Option Date) : Bool :=
  match registered with
  | none => false
  | some r => decide (r ≤ leaseRegistrationDeadline resultsPublished)

example : leaseRegistrationDeadline ⟨2024, 12, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 7-A — Porta 65 + applications: income drop -/

/-- Source: Portaria 277-A/2010 [decreto] art. 7-A n.º 4 (vigor 2023-11-11). Drop "superior a 20 %" of monthly
income `cur` against monthly baseline `base` (strict). -/
def dropOver20 (cur base : Cents) : Prop := cur * 100 < base * 80

/-- Source: Portaria 277-A/2010 [decreto] art. 7-A n.º 7 (vigor 2023-11-11). Eligibility drop: income of the
reference month against the average of the three preceding months (`sum3`) or the homologous month of the
previous year (`homologous`). -/
def incomeDropEligible (cur sum3 homologous : Cents) : Prop :=
  cur * 300 < sum3 * 80 ∨ dropOver20 cur homologous

instance (c s h : Cents) : Decidable (incomeDropEligible c s h) := by
  unfold incomeDropEligible dropOver20; infer_instance

/-- Previous month as (year, month). -/
def prevMonth (y m : Nat) : Nat × Nat := if m ≤ 1 then (y - 1, 12) else (y, m - 1)

/-- Source: Portaria 277-A/2010 [decreto] art. 7-A n.º 4 d) (vigor 2023-11-11). The drop date is the month of
submission or the month before (same reference as n.º 7). -/
def validDropMonth (subY subM dropY dropM : Nat) : Bool :=
  (dropY, dropM) == (subY, subM) || (dropY, dropM) == prevMonth subY subM

/-- Extra information elements of art. 7-A beyond n.º 1. -/
inductive ExtraElement
  | art7d_IRS | art7e_benefits | art8_incomeProof      -- n.º 2 (monoparental)
  | monoparentalProof                                  -- n.º 3
  | incomeEvidence | dropDate | householdChange        -- n.º 4
  | irsOnHouseholdReduction                            -- n.º 8
  deriving DecidableEq, Repr

/-- Source: Portaria 277-A/2010 [decreto] art. 7-A n.º 2, 3, 4 and 8 (vigor 2023-11-11). Extra elements required
by household situation. -/
def art7A_requiredExtra (monoparental dropCase dropByHouseholdChange dropByReduction : Bool) :
    List ExtraElement :=
  (if monoparental then [.art7d_IRS, .art7e_benefits, .art8_incomeProof, .monoparentalProof] else []) ++
  (if dropCase then [.incomeEvidence, .dropDate] else []) ++
  (if dropCase && dropByHouseholdChange then [.householdChange] else []) ++
  (if dropCase && dropByReduction then [.irsOnHouseholdReduction] else [])

/-- With no drop, a drop of exactly 20 % is not enough. -/
example : ¬ dropOver20 800 1000 := by unfold dropOver20; decide

/-- Either baseline suffices: a 30 % drop against the homologous month qualifies even with no drop against the
preceding quarter. -/
example : incomeDropEligible 700 2100 1000 := by decide

/-! ## Art. 7-B — Porta 65 - Jovem approval and ranking -/

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 1 (vigor 2024-09-01). Approval by day 20 of the month after
the application. -/
def jovemApprovalDeadline (application : Date) : Date :=
  let n := addMonths ⟨application.y, application.m, 1⟩ 1
  ⟨n.y, n.m, 20⟩

example : jovemApprovalDeadline ⟨2024, 12, 5⟩ = ⟨2025, 1, 20⟩ := by decide

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 2 (vigor 2024-09-01). `100·A`, A = 1 + 0,7·(candidates − 1)
+ 0,25·(members with disability ≥ 60 %) + 0,25·(dependants in single-parent situation). -/
def householdFactor100 (candidates disabled60 monoDependants : Nat) : Nat :=
  100 + 70 * (candidates - 1) + 25 * disabled60 + 25 * monoDependants

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 2 (vigor 2024-09-01). `RMMG·R` with R = 100 − 25·(income /
RMMG). -/
def incomeScoreScaled (income rmmg : Cents) : Int := 100 * rmmg - 25 * income

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 2 (vigor 2024-09-01). `P = R × A`, scaled by `100·RMMG`. -/
def rankScaled (income rmmg : Cents) (candidates disabled60 monoDependants : Nat) : Int :=
  incomeScoreScaled income rmmg * (householdFactor100 candidates disabled60 monoDependants : Int)

theorem rank_antitone_income (i1 i2 rmmg : Cents) (c d m : Nat) (h : i1 ≤ i2) :
    rankScaled i2 rmmg c d m ≤ rankScaled i1 rmmg c d m := by
  unfold rankScaled incomeScoreScaled
  unfold Cents at *
  have hA : (0 : Int) ≤ (householdFactor100 c d m : Int) := Int.natCast_nonneg _
  exact Int.mul_le_mul_of_nonneg_right (by omega) hA

theorem score_nonpos_from_four_rmmg (inc rmmg : Cents) (h : 4 * rmmg ≤ inc) :
    incomeScoreScaled inc rmmg ≤ 0 := by
  unfold incomeScoreScaled; unfold Cents at *; omega

/-- With a positive income score, more members raise the ranking. -/
theorem rank_monotone_household (inc rmmg : Cents) (c1 c2 d1 d2 m1 m2 : Nat)
    (hs : 0 ≤ incomeScoreScaled inc rmmg) (hc : c1 ≤ c2) (hd : d1 ≤ d2) (hm : m1 ≤ m2) :
    rankScaled inc rmmg c1 d1 m1 ≤ rankScaled inc rmmg c2 d2 m2 := by
  unfold rankScaled
  apply Int.mul_le_mul_of_nonneg_left _ hs
  unfold householdFactor100
  omega

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 1 (vigor 2024-09-01). Number of ranked applications
approved: the longest prefix whose cumulative cost stays within one twelfth of the annual budget. -/
def approvedCount (annual : Cents) (costsInRankOrder : List Cents) : Nat :=
  let rec go (acc : Int) : List Int → Nat
    | [] => 0
    | c :: cs => if 12 * (acc + c) ≤ annual then 1 + go (acc + c) cs else 0
  go 0 costsInRankOrder

/-- Source: Portaria 277-A/2010 [decreto] art. 7-B n.º 3 (vigor 2024-09-01). An application not approved for lack of
budget moves to the next month only with the applicant's authorisation. -/
def jovemCarriesToNextMonth (rejectedForBudget applicantAuthorises : Bool) : Bool :=
  rejectedForBudget && applicantAuthorises

example : approvedCount 1200 [40, 40, 40] = 2 := by decide

/-! ## Art. 8 — proof of income -/

inductive Programme | jovem | plus
  deriving DecidableEq, Repr

/-- Source: Portaria 277-A/2010 [decreto] art. 8 n.º 1 (vigor 1900-01-01). When the IRS declaration is replaced by
recent income proof: Porta 65 - Jovem applicants opting for the last 3 months; Porta 65 + single-parent households
opting for the last 6 months. Returns the period in months, or `none` (IRS declaration not replaced). -/
def art8_proofMonths (p : Programme) (monoparental optsRecentIncome : Bool) : Option Nat :=
  match p with
  | .jovem => if optsRecentIncome then some 3 else none
  | .plus => if monoparental && optsRecentIncome then some 6 else none

theorem art8_plus_requires_monoparental (o : Bool) : art8_proofMonths .plus false o = none := by
  cases o <;> rfl

/-! ## Art. 9-A — subsequent Porta 65 + applications -/

/-- Source: Portaria 277-A/2010 [decreto] art. 9-A n.º 1 (vigor 1900-01-01). Subsequent application: requirements
of DL 308/2007 art. 16-A n.º 1 and 16-D (inputs), and the > 20 % drop maintained where applicable. -/
def subsequentEligible (req16A1 req16D dropApplies dropMaintained : Bool) : Bool :=
  req16A1 && req16D && (!dropApplies || dropMaintained)

/-- Elements listed in art. 9-A n.º 2. -/
inductive SubsequentElement | leaseRegistration | householdComposition | householdIncome
  deriving DecidableEq, Repr

/-- Source: Portaria 277-A/2010 [decreto] art. 9-A n.º 2 (vigor 1900-01-01). Elements to update; the lease
registration proof only if the initial contract has ceased. -/
def subsequentElements (initialContractCeased : Bool) : List SubsequentElement :=
  (if initialContractCeased then [.leaseRegistration] else []) ++ [.householdComposition, .householdIncome]

/-- Elements "previstos no n.º 1" of art. 9-A: n.º 1 lists requirements, no information element. -/
def elementsInN1 : List SubsequentElement := []

/-- Source: Portaria 277-A/2010 [decreto] art. 9-A n.º 4 (vigor 1900-01-01). Illustration of the
wrong reference: the dispensation if it were followed to the elements "previstos no n.º 1". -/
def dispensedLiteral (e : SubsequentElement) (obtainedByIHRU : Bool) : Bool :=
  obtainedByIHRU && elementsInN1.contains e

/-- Source: Portaria 277-A/2010 [decreto] art. 9-A n.º 3 (vigor 1900-01-01). Intended reading (cf. n.º 3, which points
to n.º 2 and "sem prejuízo do disposto no número seguinte"): dispensation covers the n.º 2 elements obtained by IHRU. -/
def dispensedIntended (initialContractCeased : Bool) (e : SubsequentElement) (obtainedByIHRU : Bool) : Bool :=
  obtainedByIHRU && (subsequentElements initialContractCeased).contains e

/-- Illustration of the wrong reference: followed to n.º 1, the dispensation would cover nothing. -/
theorem art9A_dispensed_literal_eq_false (e : SubsequentElement) (b : Bool) :
    dispensedLiteral e b = false := by
  cases b <;> rfl

theorem art9A_readings_differ (c : Bool) :
    dispensedLiteral .householdIncome true = false ∧ dispensedIntended c .householdIncome true = true := by
  cases c <;> decide

/-! ## Art. 12 — clarifications and rejection -/

/-- Source: Portaria 277-A/2010 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Reply within five working days counted
from the date the request was sent through the platform. -/
def replyOnTime (isWorkingDay : Date → Bool) (sent reply : Date) : Bool :=
  decide (sent ≤ reply) && dentroDeDiasUteis (porData isWorkingDay) sent 5 reply

/-- Source: Portaria 277-A/2010 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Eligible only if duly instructed and,
when clarification was requested, answered adequately (judgment input) and on time. -/
def art12_admissible (isWorkingDay : Date → Bool) (dulyInstructed : Bool)
    (request : Option (Date × Option Date)) (adequate : Bool) : Bool :=
  dulyInstructed &&
    match request with
    | none => true
    | some (_, none) => false
    | some (sent, some reply) => adequate && replyOnTime isWorkingDay sent reply

/-- Monday–Friday, no holidays (illustration only). -/
def weekdaysOnly (d : Date) : Bool := Date.weekday d < 5

/-- Request sent on Wednesday 2026-12-09: a reply on Wednesday 2026-12-16 is on time, on Thursday 2026-12-17 not. -/
example : replyOnTime weekdaysOnly ⟨2026, 12, 9⟩ ⟨2026, 12, 16⟩ = true ∧
    replyOnTime weekdaysOnly ⟨2026, 12, 9⟩ ⟨2026, 12, 17⟩ = false := by decide

/-! ## Art. 13 — application periods -/

/-- An application period, first and last day inclusive. -/
structure Period where
  start : Date
  stop : Date
  deriving Repr

/-- Source: Portaria 277-A/2010 [decreto] art. 13 (vigor 1900-01-01). A period lasts at least 15 consecutive days. -/
def Period.longEnough (p : Period) : Prop := p.start.toDays + 15 ≤ p.stop.toDays + 1

/-- Source: Portaria 277-A/2010 [decreto] art. 13 (vigor 1900-01-01). A valid yearly schedule: four periods of at
least 15 days, two consecutive ones starting in April, one in September and one in December. -/
def validSchedule (y : Nat) (a1 a2 s d : Period) : Prop :=
  a1.longEnough ∧ a2.longEnough ∧ s.longEnough ∧ d.longEnough ∧
  a1.start = ⟨y, 4, a1.start.d⟩ ∧ a2.start = ⟨y, 4, a2.start.d⟩ ∧
  s.start = ⟨y, 9, s.start.d⟩ ∧ d.start = ⟨y, 12, d.start.d⟩ ∧
  a1.start.valid ∧ a2.start.valid ∧ s.start.valid ∧ d.start.valid ∧
  a1.stop.toDays < a2.start.toDays

theorem toDays_april (y d : Nat) :
    Date.toDays ⟨y, 4, d⟩ = (365 * y + y / 4 - y / 100 + y / 400 + 31) + (d - 1) := by
  simp [Date.toDays]

/-- The first April period must start on or before 15 April. -/
theorem april_first_start_le_15 (y : Nat) (a1 a2 s d : Period) (h : validSchedule y a1 a2 s d) :
    a1.start.d ≤ 15 := by
  obtain ⟨h1, -, -, -, ha1, ha2, -, -, v1, v2, -, -, hc⟩ := h
  unfold Period.longEnough at h1
  have e1 : a1.start.toDays = Date.toDays ⟨y, 4, a1.start.d⟩ := by rw [← ha1]
  have e2 : a2.start.toDays = Date.toDays ⟨y, 4, a2.start.d⟩ := by rw [← ha2]
  have hv2 : a2.start.d ≤ 30 := by
    rw [ha2] at v2
    simp [Date.valid, Date.daysInMonth] at v2
    omega
  have hv1 : 1 ≤ a1.start.d := by
    rw [ha1] at v1
    simp [Date.valid] at v1
    omega
  rw [toDays_april] at e1 e2
  omega

/-! ## Art. 14 — general approval deadline -/

/-- Source: Portaria 277-A/2010 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Approval within at most 45 working days
from the entry of the duly instructed application. -/
def approvalOnTime (isWorkingDay : Date → Bool) (entry decision : Date) : Bool :=
  decide (entry ≤ decision) && dentroDeDiasUteis (porData isWorkingDay) entry 45 decision

/-- From Friday, 9 January 2026: the reply is due by Friday the 16th and the approval by Friday, 13
March. The Saturdays are late. -/
example :
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (replyOnTime weekdaysOnly ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 3, 13⟩, ⟨2026, 3, 14⟩].map (approvalOnTime weekdaysOnly ⟨2026, 1, 9⟩) =
      [true, false] := by decide +kernel

/-- Source: Portaria 277-A/2010 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Applications not approved for lack of
budget move to the following year only with the applicant's authorisation. -/
def carriesToNextYear (rejectedForBudget applicantAuthorises : Bool) : Bool :=
  rejectedForBudget && applicantAuthorises

/-! ## Art. 16 — document retention -/

/-- Source: Portaria 277-A/2010 [decreto] art. 16 (vigor 1900-01-01). Holders keep the digitised documents for five
years after the last subsidy payment. -/
def retentionUntil (lastPayment : Date) : Date := addYears lastPayment 5

/-- Source: Portaria 277-A/2010 [decreto] art. 16 (vigor 1900-01-01). Whether the holder must still keep the
documents on date `t`. -/
def mustRetain (lastPayment t : Date) : Bool := decide (t ≤ retentionUntil lastPayment)

example : retentionUntil ⟨2024, 2, 29⟩ = ⟨2029, 2, 28⟩ := by decide

end Law.Acts.Portaria_277_A_2010.P007
