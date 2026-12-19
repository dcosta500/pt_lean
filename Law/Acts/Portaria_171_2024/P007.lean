import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 171/2024 — apoio à apicultura para a polinização (PEPAC), batch 007

## Articles formalized (text from `data/dre.sqlite3`)
* art. 4-A — commitment period of three consecutive years, extendable year by year (`commitYears`).
* art. 5 — eligibility of applicants and the moment each condition is assessed: n.º 1 a), c), d)
  and n.º 2 at submission, n.º 1 b) (tax / social security) up to the first payment request
  (`applicantEligible`).
* art. 6 — eligibility of operations: at least 10 hives per application, at most 100 hives per
  apiary, apiaries georeferenced in SNIRA (`operationEligible`).
* art. 10 — parecer within 45 working days and decision within 60 working days of the
  application deadline; communication within 5 working days of the decision (`parecerDeadline`,
  `decisionDeadline`, `communicationDeadline`).
* art. 11 — acceptance term within 30 working days of notification, on pain of lapse save
  justified reason accepted by the managing authority (`approvalLapses`).
* art. 12 n.ºs 3, 5, 6 — transhumance conditions (`transhumanceOk`, two readings) and grounds
  for revocation (`revocationGround`).
* art. 14 n.ºs 2–4 — annual payment request in the 30 days after the DGAV declaration period,
  extendable by IFAP; in the PEPAC closure year, no later than six months before closure
  (`paymentRequestTimely`).
* art. 15 n.º 1 — IFAP parecer within 45 working days of submission (`paymentParecerDeadline`).
* art. 18 n.ºs 3–6 — reduction plus additional sanction when the declared/validated gap exceeds
  20 %, capped at the whole aid; force majeure keeps the year's payment, computed on the last
  declaration before the event (`art18Payment`, `forceMajeureBase`).

## Modelling choices and readings
* Days are `Date.toDays` numbers; "dias úteis" are counted with `Law.Prazos.addC C.biz` for an
  arbitrary calendar `C` (the national one is `Law.Prazos.pt`). The `addC` result is itself a
  working day, so no transfer rule is needed.
* Art. 14 n.º 2 says "nos 30 dias subsequentes" without "úteis". Two readings are kept:
  continuous days (`windowCalendar`) and CPA-style working days (`windowWorking`);
  `windowWorking_ge` shows the working-day reading is never shorter.
* Art. 12 n.º 3 a) compares a number of hives with "25 % dos apiários objeto de apoio". Reading
  `literal` compares installed hives with 25 % of the *number of apiaries*; reading `hives`
  compares them with 25 % of the *hives* in the supported apiaries. `transhumance_readings_differ`
  shows they diverge (the literal reading is almost always met). Drafting note, not a finding:
  the intended comparison is evidently hive-to-hive.
* Art. 18 n.º 3: "diferença entre o montante declarado e o montante validado superior a 20 %"
  does not say 20 % of what; `Base.declared` and `Base.validated` are both kept
  (`art18_bases_differ`). The aid claimed is taken to be the declared amount, so "reduzido na
  mesma proporção" removes exactly the difference, and the sanction is again the difference;
  n.º 4 caps the sum at the declared aid. Below the threshold n.º 3 does not apply; the model then
  pays the validated amount (other reductions of anexo II, n.º 2, are not modelled; anexo II is
  not in this batch).
* Facts left to judgment ("motivo justificado", "casos excecionais e devidamente justificados",
  force majeure "devidamente comprovada") are `Bool` inputs.

## Theorems
* `art18_cliff`: crossing the 20 % threshold by one cent drops the payment from 8000 to 5998
  cents (declared 10000) — a cliff built into n.º 3.
* `art18_pay_bounds`, `art18_total_loss`: payment stays within [0, declared] (n.º 4) and is zero
  once the validated amount is at most half the declared one.
* `decision_after_parecer`, `decision_eq_parecer_plus15`, `communication_le_65`: the decision
  deadline lies exactly 15 working days after the parecer deadline (the room for the CPA hearing
  of n.º 4), and a timely decision is communicated within 65 working days of the application
  deadline.
* `no_two_consecutive_single_miss`: one missed annual request in the three-year period is not, by
  itself, a ground under art. 12 n.º 5.
* `closure_year_conflict`: if the six-months-before-closure limit falls before the DGAV
  declaration period ends, no request can satisfy both art. 14 n.º 2 and n.º 4.

## Notes (not findings)
* Art. 12 n.º 2 b) and art. 5 n.º 2 e) speak of "três anos"; an extension under art. 4-A n.º 2 is
  covered by art. 7-A n.º 1 (read in this session: the initial-period rules apply to the extension
  "com as devidas adaptações").
* Art. 12 n.º 6 cites "n.ºs 2 e 3 do artigo seguinte": art. 13 n.ºs 2–3 (read in this session) do
  set the end of execution (31 December of the last year / of the extension year), so the
  reference is correct.
* Art. 6 c) is revoked. Art. 10 n.º 2, art. 15 n.ºs 2–5 and art. 18 n.ºs 1–2 are procedural or
  referential and are covered only through the docstrings of the rules above.

## Findings
None.
-/

namespace Law.Acts.Portaria_171_2024.P007

open Law Law.Prazos

/-! ## Art. 4-A — commitment period -/

/-- Source: Portaria 171/2024 [decreto] art. 4-A n.ºs 1–2 (vigor 1900-01-01). Commitment of three
consecutive years, plus one year per annual extension decided by the PEPAC managing authority. -/
def commitYears (extensions : Nat) : Nat := 3 + extensions

theorem commitYears_ge_three (e : Nat) : 3 ≤ commitYears e := by unfold commitYears; omega

/-! ## Art. 5 — eligibility of applicants -/

/-- Facts about an applicant. `…AtSubmission` are assessed on the submission date;
`taxRegularByFirstPayment` is the n.º 1 b) condition assessed up to the first payment request. -/
structure Applicant where
  legalPerson : Bool
  legallyConstituted : Bool
  taxRegularByFirstPayment : Bool
  repaymentsRegularOrGuarantee : Bool
  sameApplicationPendingOrApproved : Bool
  withdrewSameApplication : Bool
  convictedFeaderFeaga : Bool
  registeredApiculturalHolding : Bool
  activityRegisterUpdated : Bool
  annualStockDeclaration : Bool
  commitsThreeYears : Bool

/-- Source: Portaria 171/2024 [decreto] art. 5 n.ºs 1–4 (vigor 1900-01-01). Conditions of n.º 1
a), c), d) and n.º 2 a)–e) at submission (n.º 3); n.º 1 b) may be met up to the first payment
request (n.º 4). Constitution matters only for legal persons; a duplicate application bars unless
withdrawn. -/
def applicantEligible (a : Applicant) : Bool :=
  (!a.legalPerson || a.legallyConstituted) &&
  a.taxRegularByFirstPayment &&
  a.repaymentsRegularOrGuarantee &&
  (!a.sameApplicationPendingOrApproved || a.withdrewSameApplication) &&
  !a.convictedFeaderFeaga &&
  a.registeredApiculturalHolding &&
  a.activityRegisterUpdated &&
  a.annualStockDeclaration &&
  a.commitsThreeYears

/-! ## Art. 6 — eligibility of operations -/

/-- Source: Portaria 171/2024 [decreto] art. 6 a)–b) (vigor 2026-09-09). `apiaries` lists the hives
of each apiary: at least 10 hives in the application, no apiary above 100, all georeferenced in
SNIRA (c) revoked). -/
def operationEligible (apiaries : List Nat) (georeferenced : Bool) : Bool :=
  decide (10 ≤ apiaries.sum) && apiaries.all (· ≤ 100) && georeferenced

theorem sum_le_of_all (l : List Nat) (h : l.all (· ≤ 100) = true) : l.sum ≤ 100 * l.length := by
  induction l with
  | nil => simp
  | cons x t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [List.sum_cons, List.length_cons]; omega

/-- An eligible operation has between 10 and 100·(number of apiaries) hives; so at least one
apiary, and more than one apiary is needed only above 100 hives. -/
theorem operation_bounds (l : List Nat) (g : Bool) (h : operationEligible l g = true) :
    10 ≤ l.sum ∧ l.sum ≤ 100 * l.length ∧ 1 ≤ l.length := by
  simp only [operationEligible, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_le_of_all l h.1.2
  refine ⟨h.1.1, this, ?_⟩; omega

/-! ## Art. 10 — analysis and decision of applications -/

/-- Source: Portaria 171/2024 [decreto] art. 10 n.ºs 1, 3 (vigor 1900-01-01). Parecer within 45
working days from the application deadline `d`. -/
def parecerDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 45

/-- Source: Portaria 171/2024 [decreto] art. 10 n.ºs 4–5 (vigor 1900-01-01). Decision, after the
CPA hearing, within 60 working days from the application deadline. -/
def decisionDeadline (C : Cal) (d : Nat) : Nat := addC C.biz d 60

/-- Source: Portaria 171/2024 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Communication within 5
working days of the decision date. -/
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

theorem decision_after_parecer (C : Cal) (d : Nat) : parecerDeadline C d < decisionDeadline C d :=
  addC_strict _ _ (by decide)

theorem decision_eq_parecer_plus15 (C : Cal) (d : Nat) :
    decisionDeadline C d = addC C.biz (parecerDeadline C d) 15 := by
  unfold decisionDeadline parecerDeadline; rw [← addC_add]

theorem communication_le_65 (C : Cal) (d dec : Nat) (h : dec ≤ decisionDeadline C d) :
    communicationDeadline C dec ≤ addC C.biz d 65 := by
  unfold communicationDeadline
  rw [show 65 = 60 + 5 from rfl, addC_add]
  exact addC_mono_s _ h 5

/-! ## Art. 11 — acceptance term -/

/-- Source: Portaria 171/2024 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Approval lapses when the
acceptance term is not submitted within 30 working days of the notification `n`, unless a justified
reason not attributable to the beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (n : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  let timely := match submitted with
    | some s => decide (s ≤ addC C.biz n 30)
    | none => false
  !timely && !justifiedAccepted

/-! ## Art. 12 — obligations, transhumance, revocation -/

inductive TranshumanceReading | literal | hives
  deriving DecidableEq

/-- Source: Portaria 171/2024 [decreto] art. 12 n.º 3 (vigor 1900-01-01). With transhumance:
installed hives ≥ 25 % of the supported apiaries (two readings of the comparison base), and the
apiaries recover their initial size afterwards. -/
def transhumanceOk (r : TranshumanceReading) (installedHives nApiaries supportedHives : Nat)
    (recoveredSize : Bool) : Bool :=
  let base := match r with
    | .literal => nApiaries
    | .hives => supportedHives
  decide (installedHives * 100 ≥ base * 25) && recoveredSize

/-- Two apiaries of 50 hives, one hive installed: met on the literal reading, not on the hive one. -/
theorem transhumance_readings_differ :
    transhumanceOk .literal 1 2 100 true = true ∧ transhumanceOk .hives 1 2 100 true = false := by
  decide

/-- Two consecutive years without the annual payment request. -/
def twoConsecutiveMisses : List Bool → Bool
  | a :: b :: t => (!a && !b) || twoConsecutiveMisses (b :: t)
  | _ => false

/-- Source: Portaria 171/2024 [decreto] art. 12 n.ºs 2 a), 5–6 (vigor 1900-01-01). Grounds that may
determine revocation: no payment request (n.º 2 a) in two consecutive years — a year whose request
was filed within a deadline extended under art. 14 n.º 3 counts as filed — or failure of the
execution deadlines of art. 13 n.ºs 2–3. `filedPerYear` lists, year by year, whether the request
was filed. -/
def revocationGround (filedPerYear : List Bool) (executionDeadlineMissed : Bool) : Bool :=
  twoConsecutiveMisses filedPerYear || executionDeadlineMissed

theorem no_two_consecutive_single_miss :
    ∀ a b c : Bool, [a, b, c].count false ≤ 1 → revocationGround [a, b, c] false = false := by
  decide

/-! ## Art. 14 — payment requests -/

/-- Source: Portaria 171/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Reading "dias seguidos":
the request is due in the 30 days after the end `e` of the DGAV declaration period. -/
def windowCalendar (e : Nat) : Nat := e + 30

/-- Source: Portaria 171/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Reading "dias úteis"
(CPA counting) of the same 30-day window. -/
def windowWorking (C : Cal) (e : Nat) : Nat := addC C.biz e 30

theorem windowWorking_ge (C : Cal) (e : Nat) : windowCalendar e ≤ windowWorking C e :=
  addC_ge _ _ _

/-- Six months before a date (last day of the month if the day does not exist). -/
def sixMonthsBefore (t : Date) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - 6
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 171/2024 [decreto] art. 14 n.ºs 2–4 (vigor 1900-01-01). A request filed on day
`s` is timely if it falls after the end `e` of the DGAV period and by `deadline` (one of the two
readings above), or IFAP authorised an extension to `extendedTo` (n.º 3); in the PEPAC closure year
it must also be filed no later than six months before the closure date (n.º 4). -/
def paymentRequestTimely (s e deadline : Nat) (extendedTo : Option Nat)
    (closure : Option Date) : Bool :=
  let n2 := decide (e < s) &&
    (decide (s ≤ deadline) || match extendedTo with | some x => decide (s ≤ x) | none => false)
  let n4 := match closure with
    | some c => decide (s ≤ (sixMonthsBefore c).toDays)
    | none => true
  n2 && n4

/-- If the six-months limit falls on or before the end of the DGAV declaration period, no request
satisfies both n.º 2 and n.º 4 in the closure year. -/
theorem closure_year_conflict (s e d : Nat) (x : Option Nat) (c : Date)
    (h : (sixMonthsBefore c).toDays ≤ e) : paymentRequestTimely s e d x (some c) = false := by
  unfold paymentRequestTimely
  by_cases h1 : e < s
  · have : ¬ s ≤ (sixMonthsBefore c).toDays := by omega
    simp [this]
  · simp [h1]

/-! ## Art. 15 — analysis of payment requests -/

/-- Source: Portaria 171/2024 [decreto] art. 15 n.ºs 1, 3–4 (vigor 1900-01-01). IFAP parecer, which
sets the amount to pay, within 45 working days of the submission day `s`. -/
def paymentParecerDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 45

/-! ## Art. 18 — reductions and exclusions -/

inductive Base | declared | validated
  deriving DecidableEq

/-- Source: Portaria 171/2024 [decreto] art. 18 n.º 3 (vigor 2026-01-08). The gap between declared
and validated amounts exceeds 20 % of the chosen base. -/
def overThreshold (b : Base) (declared validated : Cents) : Bool :=
  let base := match b with | .declared => declared | .validated => validated
  decide ((declared - validated) * 100 > base * 20)

/-- Source: Portaria 171/2024 [decreto] art. 18 n.ºs 3–4 (vigor 2026-01-08). Above the threshold the
aid is reduced by the proportion of the gap (= the gap, when the aid is the declared amount) and an
additional sanction equal to the gap is applied, the sum capped at the whole aid; otherwise the
validated amount is paid. -/
def art18Payment (b : Base) (declared validated : Cents) : Cents :=
  if overThreshold b declared validated then
    declared - min declared (2 * (declared - validated))
  else validated

theorem art18_cliff :
    art18Payment .declared 10000 8000 = 8000 ∧ art18Payment .declared 10000 7999 = 5998 := by
  decide

theorem art18_bases_differ :
    art18Payment .declared 100 82 = 82 ∧ art18Payment .validated 100 82 = 64 := by decide

theorem art18_pay_bounds (b : Base) (d v : Cents) (h0 : 0 ≤ v) (h1 : v ≤ d) :
    0 ≤ art18Payment b d v ∧ art18Payment b d v ≤ d := by
  unfold art18Payment Cents at *
  split
  · have := Int.min_le_left d (2 * (d - v)); have := Int.le_min.mpr ⟨Int.le_trans h0 h1, (by omega : (0:Int) ≤ 2 * (d - v))⟩
    omega
  · omega

theorem art18_total_loss (b : Base) (d v : Cents) (h1 : 2 * v ≤ d) (hd : 0 < d) :
    art18Payment b d v = 0 := by
  unfold Cents at *
  have ho : overThreshold b d v = true := by
    have k1 : d * 20 < (d - v) * 100 := by omega
    have k2 : v * 20 < (d - v) * 100 := by omega
    cases b
    · simp only [overThreshold, decide_eq_true_eq, gt_iff_lt]; exact k1
    · simp only [overThreshold, decide_eq_true_eq, gt_iff_lt]; exact k2
  have hm : min d (2 * (d - v)) = d := Int.min_eq_left (by omega)
  simp only [art18Payment, ho, if_true, hm]; omega

/-- Source: Portaria 171/2024 [decreto] art. 18 n.ºs 5–6 (vigor 2026-01-08). After a duly proven
force majeure or exceptional circumstance, the beneficiary keeps the payment of that year if the
payment request was filed; the aid is based on the last annual stock declaration (hives) made before
the event. `declarations` are (day, hives) pairs; `none` means no payment right. -/
def forceMajeureBase (declarations : List (Nat × Nat)) (eventDay : Nat) (proven requestFiled : Bool) :
    Option Nat :=
  if proven && requestFiled then
    (declarations.filter (fun p => p.1 < eventDay)).foldl
      (fun acc p => match acc with
        | some (d, _) => if d ≤ p.1 then some p else acc
        | none => some p) none |>.map (·.2)
  else none

end Law.Acts.Portaria_171_2024.P007
