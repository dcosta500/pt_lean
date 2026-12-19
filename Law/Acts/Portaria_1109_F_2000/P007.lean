import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1109-F/2000 [anexo] (AGRIS sub-measures) — aid form, contract and execution periods

## Articles formalized
* art. 6, 19, 34 — aid is a non-reimbursable incentive of 100 % of eligible expenses (`aidAmount`).
* art. 12, 25, 40 — the IFADAP contract must be signed within 30 days of the notification of the
  approval to the applicant *and* to IFADAP (`contractDeadline`, `contractInTime`).
* art. 14 (Chapter II) and art. 27 (Chapter III) — start within 1 year and conclude within 2 years of
  contract signature; the AGRIS coordinator may extend "os prazos" when duly justified, with no cap
  (`exec1427Compliant`).
* art. 42 (Chapter IV) — start within 6 months of signature of the contract or financing
  convention; conclusion by the approved deadline; the coordinator may extend only the conclusion
  deadline, in exceptional and justified cases, by at most one more year (`exec42Compliant`).

## Modelling choices and readings
* Periods in years/months end on the corresponding day (CC 279 c)), via `Law.Prazos.addMonths`.
* The 30-day contract period is counted through an abstract end-day function `endOf start n`
  (day numbers, `Date.toDays`), since the article does not say whether days are working days; the
  CPA counting (`Law.Prazos.cpaEnd`) is one admissible instance, not asserted here.
* Art. 12/25/40 count from "notificação ao interessado e àquele Instituto": two notifications that
  may fall on different days. Reading `later` counts from the later one (the period cannot run
  before both are notified), reading `earlier` from the first. `contract_readings_differ` shows the
  readings give different results whenever the notifications differ and `endOf` is strictly
  monotone in its start.
* Art. 42 n.º 2: "contrato ou da convenção de financiamento" — the signature date of whichever
  instrument applies is a single input.
* Judgment inputs: "devidamente fundamentados" / "excepcionais" are `Bool`s; the coordinator's grant
  is an `Option Date` (new deadline).
* The "início da execução" (start of physical works) is an input date.

## Theorems
* `start42_before_start1427`: the Chapter IV start deadline (6 months) is strictly earlier than the
  Chapter II/III one (1 year), for every signature date.
* `ext1427_uncapped`: under art. 14/27 any conclusion date can be made compliant by a justified
  extension (no ceiling in the text), whereas `ext42_capped`: under art. 42 a compliant conclusion
  is never later than one year after the approved deadline.
* `ext42_start_not_extendable`: under art. 42 the start deadline cannot be extended.

## Notes (not findings)
* Art. 27 n.º 1 says "um **ou** dois anos, respectivamente", art. 14 n.º 1 "um **e** dois anos": the
  "respectivamente" makes both mean 1 year to start and 2 years to conclude; a drafting slip.
* The different extension regimes across chapters (uncapped vs capped at one year, both deadlines vs
  conclusion only) are deliberate per sub-measure, not a conflict.
* Art. 12/25/40 n.º 2 are revoked; nothing left out.
-/

namespace Law.Acts.Portaria_1109_F_2000.P007

open Law

/-! ## Aid form and value (art. 6, 19, 34) -/

/-- Source: Portaria 1109-F/2000 [anexo] art. 6 (vigor 1900-01-01). Aid rate: 100 % of eligible expenses (milli-percent). -/
def aidRate : Rate := 100000

/-- Source: Portaria 1109-F/2000 [anexo] art. 19 (vigor 1900-01-01). Non-reimbursable aid = 100 % of eligible expenses. -/
def aidAmount (eligible : Cents) : Cents := scaled eligible aidRate / 100000

/-- Source: Portaria 1109-F/2000 [anexo] art. 34 (vigor 1900-01-01). The aid equals the eligible expenses; no own contribution is required on the eligible base. -/
theorem aidAmount_eq (e : Cents) : aidAmount e = e := by
  unfold aidAmount scaled aidRate Cents at *
  rw [Int.mul_ediv_cancel _ (by decide)]

/-- Aid is non-reimbursable: the amount to be repaid on regular execution is zero. -/
def aidRepayable : Cents := 0

/-! ## Contract (art. 12, 25, 40) -/

/-- Source: Portaria 1109-F/2000 [anexo] art. 12 n.º 1 (vigor 2003-10-18). Maximum period to sign the IFADAP contract: 30 days. -/
def contractDays : Nat := 30

/-- Reading of the trigger "notificação ao interessado e àquele Instituto". -/
inductive NotifReading | later | earlier
  deriving DecidableEq, Repr

/-- Source: Portaria 1109-F/2000 [anexo] art. 25 n.º 1 (vigor 2003-10-18). Last day to sign the contract: 30 days counted (by `endOf`) from the relevant notification of the approval (day numbers). -/
def contractDeadline (endOf : Nat → Nat → Nat) (r : NotifReading) (notifApplicant notifIFADAP : Nat) : Nat :=
  let start := match r with
    | .later => max notifApplicant notifIFADAP
    | .earlier => min notifApplicant notifIFADAP
  endOf start contractDays

/-- Source: Portaria 1109-F/2000 [anexo] art. 40 n.º 1 (vigor 2003-10-18). The contract is signed in time iff signed on or before the deadline. -/
def contractInTime (endOf : Nat → Nat → Nat) (r : NotifReading) (nA nI signed : Nat) : Bool :=
  decide (signed ≤ contractDeadline endOf r nA nI)

/-- The two readings of the trigger differ whenever the notifications fall on different days and
the counting is strictly increasing in its start day. -/
theorem contract_readings_differ (endOf : Nat → Nat → Nat)
    (hmono : ∀ a b n, a < b → endOf a n < endOf b n) (nA nI : Nat) (h : nA ≠ nI) :
    contractDeadline endOf .earlier nA nI < contractDeadline endOf .later nA nI := by
  unfold contractDeadline
  apply hmono
  simp only [Nat.min_def, Nat.max_def]
  split <;> omega

/-! ## Execution, Chapters II and III (art. 14, 27) -/

/-- Source: Portaria 1109-F/2000 [anexo] art. 14 n.º 1 (vigor 2006-01-24). Start deadline: one year after contract signature. -/
def start1427 (signed : Date) : Date := Law.Prazos.addMonths signed 12

/-- Source: Portaria 1109-F/2000 [anexo] art. 27 n.º 1 (vigor 2006-01-24). Conclusion deadline: two years after contract signature. -/
def end1427 (signed : Date) : Date := Law.Prazos.addMonths signed 24

/-- Source: Portaria 1109-F/2000 [anexo] art. 14 n.º 2 (vigor 2006-01-24). Compliance with the execution periods; a justified extension granted by the AGRIS coordinator replaces either deadline, without a ceiling. -/
def exec1427Compliant (signed started concluded : Date) (justified : Bool)
    (extStart extEnd : Option Date) : Bool :=
  let sDl := if justified then (extStart.getD (start1427 signed)) else start1427 signed
  let eDl := if justified then (extEnd.getD (end1427 signed)) else end1427 signed
  decide (started ≤ sDl) && decide (concluded ≤ eDl)

/-- Source: Portaria 1109-F/2000 [anexo] art. 27 n.º 2 (vigor 2006-01-24). No ceiling on the extension: any start/conclusion dates can be made compliant by a justified extension. -/
theorem ext1427_uncapped (signed started concluded : Date) :
    exec1427Compliant signed started concluded true (some started) (some concluded) = true := by
  have a : started ≤ started := Nat.le_refl _
  have b : concluded ≤ concluded := Nat.le_refl _
  simp [exec1427Compliant, a, b]

/-! ## Execution, Chapter IV (art. 42) -/

/-- Source: Portaria 1109-F/2000 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Start deadline: six months after signature of the contract or financing convention. -/
def start42 (signed : Date) : Date := Law.Prazos.addMonths signed 6

/-- Source: Portaria 1109-F/2000 [anexo] art. 42 n.ºs 1, 3, 4 (vigor 1900-01-01). Compliance: start within 6 months (not extendable); conclusion by the approved deadline, extendable in exceptional and justified cases by at most one more year (`extMonths` ≤ 12). -/
def exec42Compliant (signed started concluded approvedEnd : Date)
    (exceptionalJustified : Bool) (extMonths : Nat) : Bool :=
  let eDl := if exceptionalJustified && decide (extMonths ≤ 12)
    then Law.Prazos.addMonths approvedEnd extMonths else approvedEnd
  decide (started ≤ start42 signed) && decide (concluded ≤ eDl)

theorem ext42_start_not_extendable (signed started concluded approvedEnd : Date) (x : Bool) (k : Nat)
    (h : exec42Compliant signed started concluded approvedEnd x k = true) :
    started ≤ start42 signed := by
  unfold exec42Compliant at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

private theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

private theorem key_lt (y m j k D1 D2 : Nat) (hjk : j < k) (hD : D1 ≤ 31) :
    (y + (m + j) / 12) * 10000 + ((m + j) % 12 + 1) * 100 + D1
      < (y + (m + k) / 12) * 10000 + ((m + k) % 12 + 1) * 100 + D2 := by
  simp only [Nat.add_mul]
  omega

/-- Adding more months gives a strictly later date (sortable key), for any date. -/
private theorem addMonths_lt (t : Date) (j k : Nat) (hjk : j < k) :
    (Law.Prazos.addMonths t j).key < (Law.Prazos.addMonths t k).key := by
  unfold Law.Prazos.addMonths Date.key
  exact key_lt _ _ _ _ _ _ hjk (Nat.le_trans (Nat.min_le_right _ _) (dim_le _ _))

/-- Source: Portaria 1109-F/2000 [anexo] art. 42 n.º 4 (vigor 1900-01-01). The extension is capped: a compliant conclusion is never later than one year after the approved deadline (for a valid approved date). -/
theorem ext42_capped (signed started concluded approvedEnd : Date) (x : Bool) (k : Nat)
    (hv : approvedEnd.valid = true)
    (h : exec42Compliant signed started concluded approvedEnd x k = true) :
    concluded ≤ Law.Prazos.addMonths approvedEnd 12 := by
  unfold exec42Compliant at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  show concluded.key ≤ _
  split at h2
  · rename_i hc
    rcases Nat.lt_or_eq_of_le hc.2 with hlt | heq
    · exact Nat.le_of_lt (Nat.lt_of_le_of_lt h2 (addMonths_lt approvedEnd k 12 hlt))
    · subst heq; exact h2
  · have h2' : concluded.key ≤ approvedEnd.key := h2
    refine Nat.le_trans h2' ?_
    cases approvedEnd with
    | mk y m d =>
      simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
      have hd := dim_le y m
      unfold Law.Prazos.addMonths Date.key
      simp only [Nat.add_mul]
      omega

/-- The Chapter IV start deadline (6 months) is strictly earlier than that of Chapters II/III
(1 year), for every signature date. -/
theorem start42_before_start1427 (t : Date) : start42 t < start1427 t :=
  addMonths_lt t 6 12 (by decide)

end Law.Acts.Portaria_1109_F_2000.P007
