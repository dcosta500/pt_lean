import Law.Common

/-!
# DL 47/2013 (trabalhadores dos serviços periféricos externos do MNE), batch 007

## Articles formalized
* [decreto] 10: hierarchical appeal from exclusion within 5 working days (n.º 4), suspensive effect for the appellant
  (n.º 5), 8-working-day decision period with tacit rejection ending the suspension (n.º 6), no reclamação (n.º 7).
* [decreto] 15: 15 % deduction from base monthly pay for State-provided housing.
* [decreto] 16: definitive change of workplace by agreement or on the n.º 2 grounds (n.º 1, 2), right to resolve
  (n.º 3), installation allowance of one / two base salaries and its exclusions (n.º 4 a), 5), removal weight limits
  (n.º 4 b)), destination pay table (n.º 6), interpolation for pay between positions or above the last (n.º 7), swap
  mobility (n.º 9), 10 free days (n.º 10).
* [decreto] 17: three fixed holidays plus head-of-mission days up to the public-service total (n.º 1), multilateral
  exception (n.º 2), 8-working-day appeal by workers' representatives (n.º 3), excess local holidays by dispatch and
  compensated in banco de horas (n.º 4).
* [decreto] 20: sickness checks after more than 30 consecutive days or signs of fraud (n.º 1, 2), effect of the report
  (n.º 3), three-doctor reassessment commission with tie-breaking vote (n.º 4), default (n.º 5).
* [decreto] 22: limitation of the right to start disciplinary proceedings (n.º 2), suspension up to six months and its
  cumulative conditions (n.º 3, 4), 18-month limitation of the proceedings (n.º 5), suspensions incl. translation up
  to three months (n.º 6, 7), notice by edital effective on the 3rd working day (n.º 9).
* [decreto] 26: 10-day publicity, age over 18, grade-1 qualification and interview for residence workers.
* [decreto] 27: written contract; fixed term renewable twice, at most three years, never converted (n.º 2); 15 %
  housing deduction (n.º 3); no meal allowance when food is supplied (n.º 4).
* [decreto] 28: daily breaks ≥ 4 h and night rest ≥ 8 consecutive hours (n.º 1), 44 h weekly (n.º 2), written record
  within 5 days of interrupted night rest (n.º 3), 1 + ½ weekly rest days (n.º 4), holidays (n.º 5, 6).
* [decreto] 30: additional caducity grounds, incl. age 70.
* [decreto] 32: abandonment after 10 consecutive days without communication, force-majeure exception, effect only
  after communication to the notified address.
* [decreto] 33: 120-working-day conclusion and one-year limitation (n.º 1), 90-day reporting (n.º 2), preventive
  suspension up to 90 working days (n.º 4), 20 / 10 / 30 working-day steps (n.º 5-7), 10-working-day appeal with
  suspensive effect unless grave prejudice (n.º 8), edital (n.º 9).
* [decreto] 36: substitution of the chanceler and 40 % supplement from the 31st day (n.º 3).
* [decreto] 38: three-year renewable commission (n.º 1); cessation grounds (n.º 4), 90-day notice (a)), request with
  90 days' notice deemed granted after 60 days (h)), prior hearing for f) (n.º 5).
* [decreto] 40: eligibility for chanceler (n.º 1) and the external fallback with its three conditions (n.º 2).
* [decreto] 41: 10-working-day application period (n.º 1), 20-day / 30-day jury periods (n.º 2, 5), jury composition
  (n.º 3), no suspensive effect (n.º 9), exclusion for missing notification address (n.º 13).
* [decreto] 48: application to existing contracts and its exceptions (n.º 1), sickness checks under the RPSC after
  more than 60 days (n.º 5).

## Modelling choices and readings
* Money in cents, rates in milli-percent (15 % = 15000, 40 % = 40000); exact products, no rounding (the text has none).
* Working-day periods take the number of elapsed working days as an input (no calendar); calendar-day periods take
  elapsed days. One year / 18 months / months use a local `addMonths` that clamps the day to the end of the month.
* Judgment facts ("fundamentada conveniência", "competência técnica", "grave prejuízo") are `Bool` inputs.
* External quantities are parameters: the number of holidays of other public workers (art. 17, 28), the grade-1
  qualification of art. 4 (art. 26), the RCTFP caducity grounds (art. 30), the base pay amounts.
* 16 n.º 5: "apenas há lugar ao pagamento de um abono" read as one abono (of one base salary) to each transferred
  member of the couple, i.e. the doubling is lost; the alternative (one abono for both) is not encoded.
* 16 n.º 7: "posição remuneratória imediatamente inferior" is used in both tables; destination pay =
  lower destination position × pay / lower origin position, kept exact as a cross-multiplied predicate.
* 22 n.º 2: the right lapses on the first of a), b), c) to be met.
* 33 n.º 4: the chief may suspend once 5 working days pass without a contrary indication from the IGDC.
* 36 n.º 3: "até ao limite da remuneração devida ao chanceler substituído" has two readings: the supplement alone is
  capped, or substitute's base + supplement is capped. Both are encoded; `art36_readings_differ`.

## Findings
None.

## Notes (not findings)
* 10 n.º 6: without a decision the suspension lasts at most 8 working days from the filing
  (`art10_suspension_bounded`).
* 15 and 27 n.º 3 apply the same 15 % to the two worker groups; 48 n.º 1 b) exempts only the 27 n.º 3 deduction for
  pre-2000-03-01 recruits (`art48_exemption_only_residence_deduction`).
* 17 n.º 1: the head of mission chooses exactly `total - 3` days (`art17_chosen_days`).
* 20 n.º 4: with three doctors, the tie-breaking vote only matters when one abstains (`art20_no_tie_without_abstention`).
* 20 n.º 1 (RGSS) uses "mais de 30 dias", 48 n.º 5 (RPSC) "mais de 60 dias" (`art20_art48_thresholds_differ`).
* 26 n.º 2: "idade superior a 18 anos" read literally excludes an 18-year-old (`art26_eighteen_excluded`).
* 28: the 4 h + 8 h minimum rest leaves at most 12 h of work a day; over 5½ days that exceeds 44 h, so the weekly
  cap binds (`art28_daily_max`, `art28_weekly_cap_binds`).
* 33: the n.º 5-7 steps take 60 working days, so the 120-day deadline holds only if the notification of the nota de
  culpa takes at most 60 working days (`art33_chain_fits_iff`).
* 38 n.º 4 h): the tacit grant always precedes the earliest requested end date (`art38_tacit_before_end`).
* 41 n.º 4 allows reclamação at admission while 10 n.º 7 excludes it: different procedures (workers vs chanceler).
* Left out as pure competence: 10 n.º 1-3; 16 n.º 8, 11, 12; 22 n.º 1, 8; 27 n.º 1 (beyond the written form); 28 n.º 7;
  33 n.º 3, 10; 36 n.º 1, 2, 4, 5; 38 n.º 2, 3; 41 n.º 6-8, 10-12; 48 n.º 2-4.
-/

namespace Law.Acts.DL_47_2013.P007

open Law

/-- Month arithmetic with the day clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 10 — appeal from exclusion -/

/-- Source: DL 47/2013 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Appeal from exclusion within five working days. -/
def art10AppealPeriodWD : Nat := 5

/-- Source: DL 47/2013 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Decision period of eight working days. -/
def art10DecisionPeriodWD : Nat := 8

/-- Source: DL 47/2013 [decreto] art. 10 n.º 4 (vigor 1900-01-01). An appeal is timely if filed within 5 working days
of the exclusion. -/
def art10AppealTimely (wdSinceExclusion : Nat) : Bool := wdSinceExclusion ≤ art10AppealPeriodWD

/-- State of an appeal. -/
inductive AppealState | pending | granted | rejected | tacitlyRejected
  deriving DecidableEq, Repr

/-- Source: DL 47/2013 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Appeal state after `wd` working days from filing:
an express decision (`decision = some true/false`) taken within the period, otherwise tacit rejection after 8 days. -/
def art10AppealState (decision : Option Bool) (wd : Nat) : AppealState :=
  match decision with
  | some true => .granted
  | some false => .rejected
  | none => if wd > art10DecisionPeriodWD then .tacitlyRejected else .pending

/-- Source: DL 47/2013 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The exclusion's effects are suspended for the
appellant while a timely appeal is pending (the procedure itself continues). -/
def art10ExclusionSuspended (timely : Bool) (decision : Option Bool) (wd : Nat) : Bool :=
  timely && art10AppealState decision wd == .pending

/-- Source: DL 47/2013 [decreto] art. 10 n.º 7 (vigor 1900-01-01). No reclamação in the procedure. -/
def art10ReclamacaoAllowed : Bool := false

theorem art10_suspension_bounded (t : Bool) (wd : Nat) (h : wd > 8) :
    art10ExclusionSuspended t none wd = false := by
  simp [art10ExclusionSuspended, art10AppealState, art10DecisionPeriodWD, show wd > 8 from h]

/-! ## Art. 15 and 27 — housing deductions -/

/-- Source: DL 47/2013 [decreto] art. 15 (vigor 1900-01-01). 15 % of base monthly pay deducted when State housing is
provided (besides mandatory legal deductions), exact in units of 10⁻⁵ cent. -/
def art15HousingDeduction (statehousing : Bool) (basePay : Cents) : Int :=
  if statehousing then scaled basePay 15000 else 0

/-- Source: DL 47/2013 [decreto] art. 48 n.º 1 b) (vigor 1900-01-01). Recruited before 1 March 2000 and already
lodged in the official residence: the art. 27 n.º 3 deduction does not apply. -/
def art48ResidenceDeductionExempt (recruited : Date) (alreadyLodged : Bool) : Bool :=
  alreadyLodged && decide (recruited < ⟨2000, 3, 1⟩)

/-- Source: DL 47/2013 [decreto] art. 27 n.º 3 (vigor 1900-01-01). 15 % deduction for residence workers lodged in the
official residence, unless exempt under art. 48 n.º 1 b). -/
def art27ResidenceDeduction (lodged : Bool) (recruited : Date) (basePay : Cents) : Int :=
  if lodged && !art48ResidenceDeductionExempt recruited lodged then scaled basePay 15000 else 0

theorem art48_exemption_only_residence_deduction (p : Cents) (r : Date) (h : r < ⟨2000, 3, 1⟩) :
    art27ResidenceDeduction true r p = 0 ∧ art15HousingDeduction true p = p * 15000 := by
  simp [art27ResidenceDeduction, art48ResidenceDeductionExempt, art15HousingDeduction, scaled, h]

/-- Source: DL 47/2013 [decreto] art. 27 n.º 4 (vigor 1900-01-01). No meal allowance when food is supplied. -/
def art27MealAllowanceDue (foodSupplied : Bool) : Bool := !foodSupplied

/-! ## Art. 27 n.º 2 — fixed-term contracts -/

/-- Source: DL 47/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). A fixed-term contract (initial term and renewals,
in months) is valid with at most two renewals and total duration ≤ 36 months; it never converts to indefinite. -/
def art27FixedTermValid (initial : Nat) (renewals : List Nat) : Bool :=
  renewals.length ≤ 2 && initial + renewals.sum ≤ 36

/-- Source: DL 47/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Conversion into an indefinite contract never
happens. -/
def art27ConvertsToIndefinite (_initial : Nat) (_renewals : List Nat) : Bool := false

/-! ## Art. 16 — change of workplace -/

/-- Grounds of art. 16 n.º 2. -/
inductive Art16Ground | serviceConvenience | spsChange | restructuring | personaNonGrata
  deriving DecidableEq, Repr

/-- Source: DL 47/2013 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Definitive change possible by agreement or, under
n.º 2, on one of its grounds (a) only if «fundamentada»). -/
def art16ChangeAllowed (agreement : Bool) (ground : Option Art16Ground) (reasoned : Bool) : Bool :=
  agreement ||
  match ground with
  | some .serviceConvenience => reasoned
  | some _ => true
  | none => false

/-- Source: DL 47/2013 [decreto] art. 16 n.º 3 (vigor 1900-01-01). A change imposed under n.º 2 always gives the
worker the right to resolve the contract. -/
def art16RightToResolve (imposed : Bool) : Bool := imposed

/-- Source: DL 47/2013 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Allowances are due only for grounds a) to c). -/
def art16AllowanceGround : Art16Ground → Bool
  | .personaNonGrata => false
  | _ => true

/-- Source: DL 47/2013 [decreto] art. 16 n.º 4 a) e n.º 5 (vigor 1900-01-01). Installation allowance (cents): one
destination base salary, two with household, but one if the household includes a worker transferred at the same
time; nothing with State housing or without change of residence, or for ground d). -/
def art16InstallationAllowance (g : Art16Ground) (destBasePay : Cents) (stateHousing residenceChange household
    spouseTransferred : Bool) : Cents :=
  if !art16AllowanceGround g || stateHousing || !residenceChange then 0
  else if household && !spouseTransferred then 2 * destBasePay
  else destBasePay

/-- Source: DL 47/2013 [decreto] art. 16 n.º 4 b) (vigor 1900-01-01). Weight limit (kg) for transported goods, plus
the car if any. -/
def art16WeightLimitKg (household : Bool) : Nat := if household then 2000 else 1000

/-- Source: DL 47/2013 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Destination pay for a worker between positions or
above the last: same percentage over the immediately lower position. Exact predicate
`dest / lowerDest = pay / lowerOrigin`. -/
def art16InterpolatedPay (pay lowerOrigin lowerDest dest : Int) : Prop :=
  dest * lowerOrigin = lowerDest * pay

theorem art16_interpolation_consistent_with_n6 (lo ld : Int) :
    art16InterpolatedPay lo lo ld ld := by
  simp [art16InterpolatedPay, Int.mul_comm]

theorem art16_interpolation_monotone (p₁ p₂ lo ld d₁ d₂ : Int) (hlo : 0 < lo) (hld : 0 ≤ ld)
    (h₁ : art16InterpolatedPay p₁ lo ld d₁) (h₂ : art16InterpolatedPay p₂ lo ld d₂) (hp : p₁ ≤ p₂) :
    d₁ ≤ d₂ := by
  unfold art16InterpolatedPay at *
  have : ld * p₁ ≤ ld * p₂ := Int.mul_le_mul_of_nonneg_left hp hld
  have h : d₁ * lo ≤ d₂ * lo := by rw [h₁, h₂]; exact this
  exact Int.le_of_mul_le_mul_right h hlo

theorem art16_no_allowance_persona_non_grata (p : Cents) (a b c d : Bool) :
    art16InstallationAllowance .personaNonGrata p a b c d = 0 := by
  simp [art16InstallationAllowance, art16AllowanceGround]

/-- Source: DL 47/2013 [decreto] art. 16 n.º 9 (vigor 1900-01-01). Swap between workers: same category, both heads
agree, favourable dispatch; no cost to the State. -/
def art16SwapAllowed (sameCategory headsAgree dispatch : Bool) : Bool :=
  sameCategory && headsAgree && dispatch

/-- Source: DL 47/2013 [decreto] art. 16 n.º 10 (vigor 1900-01-01). Ten free days (in one or two periods) when the
change implies a change of residence. -/
def art16FreeDays (residenceChange : Bool) : Nat := if residenceChange then 10 else 0

/-! ## Art. 17 and 28 n.º 5 — holidays -/

/-- Source: DL 47/2013 [decreto] art. 17 n.º 1 (vigor 2013-09-01). Fixed holidays: 25 April, 10 June, 25 December. -/
def art17FixedHolidays : List (Nat × Nat) := [(4, 25), (6, 10), (12, 25)]

/-- Source: DL 47/2013 [decreto] art. 17 n.º 1 e n.º 2 (vigor 2013-09-01). Days chosen by the head of the bilateral
mission to reach `total` (other public workers' count, a parameter); not applicable to multilateral missions with
their own chancery (they follow the organisation's days). -/
def art17ChosenDays (multilateral : Bool) (total : Nat) : Option Nat :=
  if multilateral then none else some (total - art17FixedHolidays.length)

theorem art17_chosen_days (n : Nat) (h : 3 ≤ n) :
    art17ChosenDays false n = some (n - 3) ∧ (n - 3) + art17FixedHolidays.length = n := by
  simp [art17ChosenDays, art17FixedHolidays]; omega

/-- Source: DL 47/2013 [decreto] art. 17 n.º 3 (vigor 2013-09-01). Appeal by the workers' commission or union
representatives within 8 working days of posting. -/
def art17AppealTimely (byRepresentatives : Bool) (wdSincePosting : Nat) : Bool :=
  byRepresentatives && wdSincePosting ≤ 8

/-- Source: DL 47/2013 [decreto] art. 17 n.º 4 (vigor 2013-09-01). Local holidays beyond `total` need a reasoned
ministerial dispatch on the head's proposal; the excess days are compensated in banco de horas (hours to repay). -/
def art17ExcessHolidaysAllowed (taken total : Nat) (proposal dispatch : Bool) : Bool :=
  taken ≤ total || (proposal && dispatch)

/-- Source: DL 47/2013 [decreto] art. 17 n.º 4 (vigor 2013-09-01). Number of excess holidays to be compensated. -/
def art17DaysToCompensate (taken total : Nat) : Nat := taken - total

/-- Source: DL 47/2013 [decreto] art. 28 n.º 5 e n.º 6 (vigor 2013-09-01). Residence workers: all holidays are chosen
by the head of mission to reach `total`; excess allowed only by dispatch, then compensated. -/
def art28HolidaysAllowed (taken total : Nat) (proposal dispatch : Bool) : Bool :=
  taken ≤ total || (proposal && dispatch)

/-! ## Art. 20 and 48 n.º 5 — sickness checks -/

/-- Social security regime of the worker. -/
inductive Regime | rgss | local | rpsc
  deriving DecidableEq, Repr

/-- Source: DL 47/2013 [decreto] art. 20 n.º 1 e n.º 2 (vigor 1900-01-01). Check is triggered after more than 30
consecutive days of sickness absence or signs of fraud (RGSS and local regime). -/
def art20CheckTriggered (consecutiveDays : Nat) (fraudSigns : Bool) : Bool :=
  consecutiveDays > 30 || fraudSigns

/-- Source: DL 47/2013 [decreto] art. 48 n.º 5 (vigor 1900-01-01). For RPSC workers, until its regulation: more than
60 consecutive days or signs of fraud. -/
def art48RpscCheckTriggered (consecutiveDays : Nat) (fraudSigns : Bool) : Bool :=
  consecutiveDays > 60 || fraudSigns

/-- Who designates the doctor. -/
inductive Designator | headDirect | localServices | headFallback | none
  deriving DecidableEq, Repr

/-- Source: DL 47/2013 [decreto] art. 20 n.º 1 e n.º 2 (vigor 1900-01-01). RGSS: the head may designate directly;
local regime: the head asks the local services and designates only if they do not. -/
def art20Designator (r : Regime) (triggered localServicesActed : Bool) : Designator :=
  if !triggered then .none else
  match r with
  | .rgss => .headDirect
  | .local => if localServicesActed then .localServices else .headFallback
  | .rpsc => .headDirect

theorem art20_art48_thresholds_differ :
    art20CheckTriggered 45 false = true ∧ art48RpscCheckTriggered 45 false = false := by decide

/-- Source: DL 47/2013 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Reassessment commission: reporting doctor (tie
breaker), worker's doctor, MNE's doctor. Votes `some true` = confirms the report, `none` = abstains. Result: report
confirmed? -/
def art20CommissionConfirms (reporter worker mne : Option Bool) : Bool :=
  let votes := [reporter, worker, mne]
  let yes := (votes.filter (· == some true)).length
  let no := (votes.filter (· == some false)).length
  if yes ≠ no then decide (yes > no) else reporter == some true

theorem art20_no_tie_without_abstention (a b c : Bool) :
    art20CommissionConfirms (some a) (some b) (some c) =
      decide (([a, b, c].filter id).length ≥ 2) := by
  cases a <;> cases b <;> cases c <;> decide

/-- Source: DL 47/2013 [decreto] art. 20 n.º 5 (vigor 1900-01-01). If the worker does not designate a doctor or the
doctor does not attend, the n.º 3 decision stands. -/
def art20ReportStands (workerDoctorPresent : Bool) (commissionConfirms : Bool) : Bool :=
  !workerDoctorPresent || commissionConfirms

/-! ## Art. 22 — limitation in disciplinary matters (SPE workers) -/

/-- Source: DL 47/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The right to start proceedings has lapsed if: a)
one year has passed since the infraction (with the n.º 3 suspension added, in days); b) 60 days since IGDC
knowledge without proceedings; c) the hierarchical superior did not report to the IGDC within 90 days of knowledge. -/
def art22RightLapsed (infraction today : Date) (suspensionDays : Nat)
    (igdcKnowledgeDays : Option Nat) (instituted : Bool) (superiorKnowledgeDays : Option Nat)
    (reportedToIgdc : Bool) : Bool :=
  decide (Date.addDays (addMonths infraction 12) suspensionDays < today) ||
  (match igdcKnowledgeDays with | some d => !instituted && d > 60 | none => false) ||
  (match superiorKnowledgeDays with | some d => !reportedToIgdc && d > 90 | none => false)

/-- Source: DL 47/2013 [decreto] art. 22 n.º 3 e n.º 4 (vigor 1900-01-01). Suspension of the n.º 2 period, in days:
applies only when all n.º 4 conditions hold (inquiry within 60 days of the suspicion, proceedings within 60 days of
receipt, right not yet lapsed), capped at six months (`sixMonthsDays`). -/
def art22SuspensionDays (requestedDays inquiryDelay proceedingsDelay sixMonthsDays : Nat)
    (notLapsed : Bool) : Nat :=
  if inquiryDelay ≤ 60 && proceedingsDelay ≤ 60 && notLapsed then min requestedDays sixMonthsDays else 0

theorem art22_suspension_capped (r a b s : Nat) (n : Bool) : art22SuspensionDays r a b s n ≤ s := by
  unfold art22SuspensionDays; split <;> omega

/-- Source: DL 47/2013 [decreto] art. 22 n.º 5 a n.º 7 (vigor 1900-01-01). Proceedings lapse 18 months after
institution (plus suspension days) without notification of the final decision; translation suspension counts at
most three months (`threeMonthsDays`). -/
def art22ProceedingsLapsed (instituted today : Date) (notified : Bool)
    (judicialDays dilationDays translationDays threeMonthsDays : Nat) : Bool :=
  !notified &&
  decide (Date.addDays (addMonths instituted 18)
    (judicialDays + dilationDays + min translationDays threeMonthsDays) < today)

/-- Source: DL 47/2013 [decreto] art. 22 n.º 9 (vigor 1900-01-01). Notice by edital takes effect on the 3rd working
day after posting (index of working day after posting). -/
def art22EditalEffectiveWD : Nat := 3

/-! ## Art. 26 — recruitment of residence workers -/

/-- Source: DL 47/2013 [decreto] art. 26 n.º 1 e n.º 2 (vigor 1900-01-01). Eligible: need publicised for 10 days,
age above 18, grade-1 qualification (art. 4, input), adequate knowledge, interview held. -/
def art26Eligible (publicityDays age : Nat) (grade1Qual knowledge interview : Bool) : Bool :=
  publicityDays ≥ 10 && age > 18 && grade1Qual && knowledge && interview

theorem art26_eighteen_excluded : art26Eligible 10 18 true true true = false := by decide

/-! ## Art. 28 — working time of residence workers -/

/-- Source: DL 47/2013 [decreto] art. 28 n.º 1 (vigor 2013-09-01). A day schedule (hours) is lawful if breaks total
≥ 4 h and night rest ≥ 8 consecutive h. -/
def art28DayLawful (breaksH nightRestH : Nat) : Bool := breaksH ≥ 4 && nightRestH ≥ 8

/-- Source: DL 47/2013 [decreto] art. 28 n.º 2 (vigor 2013-09-01). Weekly normal working time ≤ 44 h. -/
def art28WeekLawful (weeklyH : Nat) : Bool := weeklyH ≤ 44

/-- Source: DL 47/2013 [decreto] art. 28 n.º 1 (vigor 2013-09-01). Maximum daily work time left by the minimum rest. -/
def art28MaxDailyWork (breaksH nightRestH : Nat) : Nat := 24 - breaksH - nightRestH

theorem art28_daily_max (b n : Nat) (h : art28DayLawful b n = true) : art28MaxDailyWork b n ≤ 12 := by
  simp [art28DayLawful, art28MaxDailyWork] at *; omega

/-- Source: DL 47/2013 [decreto] art. 28 n.º 4 (vigor 2013-09-01). Weekly rest: one mandatory day plus half a
complementary day; working half-days in a week. -/
def art28WorkingHalfDays : Nat := 14 - 2 - 1

theorem art28_weekly_cap_binds : art28WorkingHalfDays * 12 / 2 > 44 := by decide

/-- Source: DL 47/2013 [decreto] art. 28 n.º 3 (vigor 2013-09-01). Night rest may be interrupted only for serious,
irregular force-majeure reasons, recorded in writing and handed over within 5 days. -/
def art28InterruptionLawful (forceMajeure recorded : Bool) (daysToHandOver : Nat) : Bool :=
  forceMajeure && recorded && daysToHandOver ≤ 5

/-! ## Art. 30 — caducity -/

/-- Source: DL 47/2013 [decreto] art. 30 (vigor 1900-01-01). Contract lapses on the RCTFP grounds (input) or: a)
persona non grata / residence permit refused; b) extinction etc. of the SPE unless art. 16 mobility occurs; c)
retirement, old age, invalidity, or age 70. -/
def art30Lapses (rctfp personaNonGrata permitRefused restructuring mobility retired : Bool) (age : Nat) : Bool :=
  rctfp || personaNonGrata || permitRefused || (restructuring && !mobility) || retired || age ≥ 70

/-! ## Art. 32 — abandonment -/

/-- Source: DL 47/2013 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Abandonment: non-exercise with intent not to
return (input), in particular 10 consecutive days of absence without communication of the reason, unless force
majeure prevented the communication. -/
def art32Abandonment (otherIntentFacts : Bool) (absenceDays : Nat) (communicated forceMajeure : Bool) : Bool :=
  otherIntentFacts || (absenceDays ≥ 10 && !communicated && !forceMajeure)

/-- Source: DL 47/2013 [decreto] art. 32 n.º 2 e n.º 3 (vigor 1900-01-01). The State may invoke the termination (with
the RCTFP art. 285 indemnity) only after sending a communication to the worker's notification address. -/
def art32TerminationInvocable (abandonment communicationSent : Bool) : Bool :=
  abandonment && communicationSent

/-! ## Art. 33 — disciplinary action (residence workers) -/

/-- Source: DL 47/2013 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Proceedings must conclude within 120 working days
of the IGDC's detailed knowledge. -/
def art33ConclusionWD : Nat := 120

/-- Source: DL 47/2013 [decreto] art. 33 n.º 1 e n.º 2 (vigor 1900-01-01). Lapse: one year since the infraction, or no
auto de notícia to the IGDC within 90 days of knowledge. -/
def art33Lapsed (infraction today : Date) (daysSinceKnowledge : Nat) (reported : Bool) : Bool :=
  decide (addMonths infraction 12 < today) || (!reported && daysSinceKnowledge > 90)

/-- Source: DL 47/2013 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Preventive suspension by the head: only after 5
working days without contrary indication from the IGDC, and for at most 90 working days. -/
def art33SuspensionAllowed (wdSinceCommunication : Nat) (igdcObjected : Bool) (durationWD : Nat) : Bool :=
  wdSinceCommunication ≥ 5 && !igdcObjected && durationWD ≤ 90

/-- Source: DL 47/2013 [decreto] art. 33 n.º 5 a n.º 7 (vigor 1900-01-01). Working days used by nota de culpa (20),
defence (10) and decision (30), plus the notification delay `notifWD`. -/
def art33ChainWD (notifWD : Nat) : Nat := 20 + notifWD + 10 + 30

theorem art33_chain_fits_iff (n : Nat) : art33ChainWD n ≤ art33ConclusionWD ↔ n ≤ 60 := by
  simp [art33ChainWD, art33ConclusionWD]; omega

/-- Source: DL 47/2013 [decreto] art. 33 n.º 8 (vigor 1900-01-01). Appeal within 10 working days, suspensive unless
the decider finds, with reasons, that non-immediate execution gravely harms the public interest. -/
def art33AppealSuspensive (wdSinceDecision : Nat) (graveHarm : Bool) : Bool :=
  wdSinceDecision ≤ 10 && !graveHarm

/-- Source: DL 47/2013 [decreto] art. 33 n.º 9 (vigor 1900-01-01). Edital notice effective on the 3rd working day. -/
def art33EditalEffectiveWD : Nat := 3

/-! ## Art. 36 — substitution of the chanceler -/

/-- Source: DL 47/2013 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Supplement is due from the 31st day of absence
(consecutive or interpolated). -/
def art36SupplementDue (absenceDays : Nat) : Bool := absenceDays > 30

/-- Source: DL 47/2013 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Reading A: 40 % of the substitute's base pay,
the supplement itself capped at the chanceler's pay (units of 10⁻⁵ cent). -/
def art36SupplementCapOnSupplement (days : Nat) (subBase chancelerPay : Cents) : Int :=
  if art36SupplementDue days then min (scaled subBase 40000) (chancelerPay * 100000) else 0

/-- Source: DL 47/2013 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Reading B: substitute's base + supplement capped at
the chanceler's pay (units of 10⁻⁵ cent). -/
def art36SupplementCapOnTotal (days : Nat) (subBase chancelerPay : Cents) : Int :=
  if art36SupplementDue days then
    max 0 (min (scaled subBase 40000) (chancelerPay * 100000 - subBase * 100000))
  else 0

theorem art36_readings_differ :
    art36SupplementCapOnSupplement 31 200000 250000 = 8000000000 ∧
    art36SupplementCapOnTotal 31 200000 250000 = 5000000000 := by decide

theorem art36_nothing_up_to_30 (d : Nat) (s c : Cents) (h : d ≤ 30) :
    art36SupplementCapOnSupplement d s c = 0 ∧ art36SupplementCapOnTotal d s c = 0 := by
  simp [art36SupplementCapOnSupplement, art36SupplementCapOnTotal, art36SupplementDue]; omega

/-! ## Art. 38 — commission of service -/

/-- Source: DL 47/2013 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Commission of three years, renewable for equal
periods: end of the current term. -/
def art38TermEnd (start : Date) (renewals : Nat) : Date := addMonths start (36 * (renewals + 1))

/-- Cessation grounds of art. 38 n.º 4. -/
inductive Art38Ground
  | convenience (noticeDays : Nat)
  | termNotRenewed
  | otherOffice (suspensionCase : Bool)
  | reorganisation (expresslyKept : Bool)
  | incompatibility
  | report (heard : Bool)
  | disciplinarySanction
  | request (noticeDays : Nat)

/-- Source: DL 47/2013 [decreto] art. 38 n.º 4 e n.º 5 (vigor 1900-01-01). Whether the ground validly ends the
commission: a) with 90 days' notice; c) except during suspension; d) unless expressly kept; f) only after hearing;
h) with at least 90 days' notice. -/
def art38Ceases : Art38Ground → Bool
  | .convenience n => n ≥ 90
  | .termNotRenewed => true
  | .otherOffice s => !s
  | .reorganisation k => !k
  | .incompatibility => true
  | .report heard => heard
  | .disciplinarySanction => true
  | .request n => n ≥ 90

/-- Source: DL 47/2013 [decreto] art. 38 n.º 4 h) (vigor 1900-01-01). A request is deemed granted 60 days after
filing. -/
def art38TacitGrantDay : Nat := 60

theorem art38_tacit_before_end (n : Nat) (h : art38Ceases (.request n) = true) : art38TacitGrantDay < n := by
  simp [art38Ceases, art38TacitGrantDay] at *; omega

/-! ## Art. 40 — recruitment of chanceleres -/

/-- Source: DL 47/2013 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Ordinary eligibility: Portuguese, language, and a)
técnico superior with ≥ 3 years of public employment and competence, or b) SPE worker with licenciatura or chief
functions in the last six years. -/
def art40Eligible (portuguese language : Bool) (tecnicoSuperior : Bool) (yearsPublic : Nat) (competence : Bool)
    (speWorker licenciatura : Bool) (chiefYearsAgo : Option Nat) : Bool :=
  portuguese && language &&
  ((tecnicoSuperior && yearsPublic ≥ 3 && competence) ||
   (speWorker && (licenciatura || (match chiefYearsAgo with | some k => k ≤ 6 | none => false))))

/-- Source: DL 47/2013 [decreto] art. 40 n.º 2 (vigor 1900-01-01). External fallback after a deserted or fruitless
procedure: Portuguese, licenciatura, ≥ 3 years direction experience, language, and a) proposal, b) within quota,
c) authorisation. -/
def art40ExternalEligible (priorFailed portuguese licenciatura : Bool) (directionYears : Nat)
    (language proposal withinQuota authorised : Bool) : Bool :=
  priorFailed && portuguese && licenciatura && directionYears ≥ 3 && language && proposal && withinQuota &&
  authorised

theorem art40_external_needs_failure (p l : Bool) (y : Nat) (a b c d : Bool) :
    art40ExternalEligible false p l y a b c d = false := by simp [art40ExternalEligible]

/-! ## Art. 41 — procedure for chanceleres -/

/-- Source: DL 47/2013 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Applications within 10 working days. -/
def art41ApplicationTimely (wd : Nat) : Bool := wd ≤ 10

/-- Source: DL 47/2013 [decreto] art. 41 n.º 2 e n.º 5 (vigor 1900-01-01). Jury periods: 20 days for screening, 30
days to select. -/
def art41JuryPeriods : Nat × Nat := (20, 30)

/-- Source: DL 47/2013 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Jury composition: one president (1st-grade
superior director), two effective members (2nd grade), at least two substitutes (intermediate directors). -/
def art41JuryValid (president effective substitutes : Nat) : Bool :=
  president == 1 && effective == 2 && substitutes ≥ 2

/-- Source: DL 47/2013 [decreto] art. 41 n.º 9 (vigor 1900-01-01). Administrative appeals have no suspensive effect. -/
def art41AppealSuspensive : Bool := false

/-- Source: DL 47/2013 [decreto] art. 41 n.º 13 (vigor 1900-01-01). A candidate who gives no notification address is
excluded. -/
def art41Admissible (addressGiven : Bool) : Bool := addressGiven

/-! ## Art. 48 n.º 1 — application in time -/

/-- Source: DL 47/2013 [decreto] art. 48 n.º 1 a) (vigor 1900-01-01). The new regime applies to existing contracts,
except to probation periods and disciplinary limitation periods already running at its entry into force. -/
def art48NewRegimeGovernsPeriod (periodRunningAtEntry : Bool) : Bool := !periodRunningAtEntry

end Law.Acts.DL_47_2013.P007
