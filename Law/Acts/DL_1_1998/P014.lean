import Law.Common

/-!
# DL 1/1998 [anexo] — teaching-career statute (ECD), batch 014

Articles 104–108, 110, 118, 120, 127 (formalized); 128, 135 (triaged).

## Articles formalized
* art. 104 — attendance bonus: 30 days of pensionable service per school year without absences
  (strike, maternity/paternity, union activity and legal-duty absences disregarded, n.º 3), total cap of
  24 months, or, at the teacher's option, 8 days of leave in the next school year.
* art. 105 — unpaid leave up to 90 days: eligibility (definitive post, ≥ 3 years of effective service),
  periods of 30/60/90 days, 3-year bar on a new leave of the same kind, return only after full enjoyment.
* art. 106 — one-year unpaid leave: must coincide with the school year; counts for pension, survivors
  and ADSE only if contributions are kept.
* art. 107 — long-term unpaid leave: eligibility (≥ 5 years), school-year alignment, return request
  by the end of September of the school year before the return.
* art. 108 — sabbatical: eligibility conditions (necessary, not sufficient: "pode ser concedida").
* art. 110 — equiparação a bolseiro: 50 % of the maximum period deducted from the art. 54 n.os 1–2
  bonuses; obligation to serve 50 % of the period.
* art. 118 — age limit 65 from 1992-01-01 for pre-school and 1st-cycle teachers; other levels follow
  the general civil-service limit (parameter).
* art. 120 / 127 — special and transitional full-pension voluntary retirement for monodocência teachers.

## Modelling choices and readings
* Art. 104 n.º 1 "não pode ser superior a 24 meses": the bonus is granted in days, the cap in months;
  we read 24 months as 24 × 30 = 720 days, so the cap is reached after 24 qualifying years.
* Art. 104 n.º 2: each year's bonus is either taken as service time or exchanged for 8 days of leave;
  exchanged years do not count toward the 720-day total.
* Art. 105 n.º 3 "no prazo de três anos": counted in civil years from the year the previous leave was
  taken; a new leave is barred while fewer than 3 years have elapsed.
* Art. 107 n.º 4 "até ao final do mês de Setembro do ano lectivo anterior": a school year is named by the
  civil year in which it starts; returning in school year Y needs the request by 30 September of Y − 1.
* Art. 110 n.º 2: periods in months; the deduction is applied with natural-number truncation (a bonus
  cannot become negative — the text is silent; see `equiparacao_wipes_doctor_bonus`).
* Art. 120 / 127: service is counted in whole years after removing the periods of arts. 36 and 37
  (non-teaching functions, unpaid leaves, loss of seniority), given as inputs.
* Monodocência, "efectivo exercício", grade "Satisfaz", vacancy availability are Bool inputs.

## Notes (not findings)
* Art. 105 n.º 1 "em cada ano civil" is implied by the stricter 3-year bar of n.º 3
  (`bar3_implies_once_per_civil_year`).
* Art. 120 and 127 overlap; neither dominates: 127 allows retirement at 52 but needs 32 years
  (`art127_only_case`, `art120_only_case`); a 127 teacher who is ≥ 55 gains nothing from 127
  (`art127_subsumed_at_55`).
* Art. 110 n.º 1 is a pure reference to DL 272/88 and DL 282/89 and is not modelled.

## Left out
Art. 106 n.º 1 / 107 n.º 2 alignment is modelled as an equality check with the school-year dates
(inputs). Art. 128 and 135 are triaged (regulation mandates addressed to the Government).

No findings.
-/

namespace Law.Acts.DL_1_1998.P014

open Law

/-! ## Art. 104 — attendance bonus -/

/-- Reasons for an absence, as far as art. 104 n.º 3 distinguishes them. -/
inductive AbsenceReason
  | strike | parenthood | unionActivity | legalDuty | other
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 104 n.º 3 (vigor 1900-01-01). Absences disregarded for the attendance bonus. -/
def AbsenceReason.disregarded : AbsenceReason → Bool
  | .strike | .parenthood | .unionActivity | .legalDuty => true
  | .other => false

/-- One school year of a teacher, for art. 104. -/
structure SchoolYear where
  effectiveTeaching : Bool
  absences : List AbsenceReason
  /-- n.º 2: the teacher opted for 8 days of leave instead of the 30-day bonus. -/
  optsForLeave : Bool

/-- Source: DL 1/1998 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Year qualifies: effective teaching and no absence other than the n.º 3 ones. -/
def qualifies (s : SchoolYear) : Bool :=
  s.effectiveTeaching && s.absences.all AbsenceReason.disregarded

/-- Source: DL 1/1998 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Annual bonus of 30 days of pensionable service. -/
def annualBonusDays : Nat := 30

/-- Source: DL 1/1998 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Total cap of 24 months, read as 720 days. -/
def bonusCapDays : Nat := 24 * 30

/-- Source: DL 1/1998 [anexo] art. 104 n.º 2 (vigor 1900-01-01). Leave days in the following school year when the teacher opts out of the bonus. -/
def leaveDaysInstead : Nat := 8

/-- Source: DL 1/1998 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Years counting toward the service bonus (qualifying, not exchanged under n.º 2). -/
def bonusYears (ys : List SchoolYear) : Nat :=
  (ys.filter fun s => qualifies s && !s.optsForLeave).length

/-- Source: DL 1/1998 [anexo] art. 104 n.º 1 (vigor 1900-01-01). Total pensionable bonus in days, capped. -/
def totalBonusDays (ys : List SchoolYear) : Nat :=
  min bonusCapDays (annualBonusDays * bonusYears ys)

/-- Source: DL 1/1998 [anexo] art. 104 n.º 2 (vigor 1900-01-01). Leave days earned in the next school year for a given year. -/
def leaveEarned (s : SchoolYear) : Nat :=
  if qualifies s && s.optsForLeave then leaveDaysInstead else 0

theorem totalBonus_le_cap (ys : List SchoolYear) : totalBonusDays ys ≤ 720 := by
  unfold totalBonusDays bonusCapDays; omega

/-- The cap is reached exactly after 24 qualifying years; a 25th year earns no service time. -/
theorem cap_reached_after_24 (n : Nat) (h : 24 ≤ n) : min bonusCapDays (annualBonusDays * n) = 720 := by
  unfold bonusCapDays annualBonusDays; omega

/-- A year whose only absences are strike days still qualifies (n.º 3). -/
theorem strike_absences_do_not_disqualify (k : Nat) :
    qualifies ⟨true, List.replicate k .strike, false⟩ = true := by
  simp [qualifies, AbsenceReason.disregarded]

/-- A single non-disregarded absence (e.g. a justified sick day) forfeits the year's bonus. -/
theorem one_other_absence_forfeits (as : List AbsenceReason) :
    qualifies ⟨true, AbsenceReason.other :: as, false⟩ = false := by
  simp [qualifies, AbsenceReason.disregarded]

/-! ## Art. 105 — unpaid leave up to 90 days -/

/-- Source: DL 1/1998 [anexo] art. 105 n.º 1 (vigor 1900-01-01). Minimum effective teaching service (years). -/
def leave90MinYears : Nat := 3

/-- Source: DL 1/1998 [anexo] art. 105 n.º 2 (vigor 1900-01-01). Authorised periods: 30, 60 or 90 days. -/
def leave90ValidDuration (d : Nat) : Bool := d == 30 || d == 60 || d == 90

/-- Source: DL 1/1998 [anexo] art. 105 n.º 3 (vigor 1900-01-01). Bar on a new 90-day leave within 3 years of the last one. -/
def leave90Barred (lastLeaveYear? : Option Nat) (year : Nat) : Bool :=
  match lastLeaveYear? with
  | none => false
  | some y => year < y + 3

/-- Source: DL 1/1998 [anexo] art. 105 n.os 1-3 (vigor 1900-01-01). A request for leave up to 90 days may be granted. -/
def leave90Allowed (definitivePost : Bool) (serviceYears : Nat) (duration : Nat)
    (lastLeaveYear? : Option Nat) (year : Nat) : Bool :=
  definitivePost && leave90MinYears ≤ serviceYears && leave90ValidDuration duration
    && !leave90Barred lastLeaveYear? year

/-- Source: DL 1/1998 [anexo] art. 105 n.º 4 (vigor 1900-01-01). Return allowed only after the full leave has been enjoyed. -/
def leave90MayReturn (granted enjoyed : Nat) : Bool := granted ≤ enjoyed

/-- n.º 1 "em cada ano civil" is implied by n.º 3: two leaves in the same civil year are always barred. -/
theorem bar3_implies_once_per_civil_year (y : Nat) : leave90Barred (some y) y = true := by
  simp [leave90Barred]

theorem leave90_allowed_again_after_3 (y : Nat) : leave90Barred (some y) (y + 3) = false := by
  simp [leave90Barred]

/-! ## Art. 106 — one-year unpaid leave -/

/-- Source: DL 1/1998 [anexo] art. 106 n.º 1 (vigor 1900-01-01). Leave start and end must coincide with the school year. -/
def leave1yAligned (start stop schoolStart schoolEnd : Date) : Bool :=
  start == schoolStart && stop == schoolEnd

/-- Source: DL 1/1998 [anexo] art. 106 n.º 2 (vigor 1900-01-01). Leave time counts for pension, survivors and ADSE iff contributions are kept. -/
def leave1yCountsForPension (keepsContributions : Bool) : Bool := keepsContributions

/-! ## Art. 107 — long-term unpaid leave -/

/-- Source: DL 1/1998 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Eligibility: definitive post and ≥ 5 years of effective service. -/
def longLeaveEligible (definitivePost : Bool) (serviceYears : Nat) : Bool :=
  definitivePost && 5 ≤ serviceYears

/-- Source: DL 1/1998 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Start and end must coincide with the school year. -/
def longLeaveAligned (start stop schoolStart schoolEnd : Date) : Bool :=
  start == schoolStart && stop == schoolEnd

/-- Source: DL 1/1998 [anexo] art. 107 n.º 4 (vigor 1900-01-01). Deadline for a return request for the school year starting in civil year `y`: 30 September of `y − 1`. -/
def returnRequestDeadline (y : Nat) : Date := ⟨y - 1, 9, 30⟩

/-- Source: DL 1/1998 [anexo] art. 107 n.º 4 (vigor 1900-01-01). Return request is timely. -/
def returnRequestTimely (filed : Date) (y : Nat) : Bool := decide (filed ≤ returnRequestDeadline y)

/-- Source: DL 1/1998 [anexo] art. 107 n.os 3, 5, 6 (vigor 1900-01-01). Outcome: return to a vacancy, else stays on leave (with rights kept) unless placed by competition. -/
def longLeaveOutcome (timely vacancy placedByCompetition : Bool) : String :=
  if timely && vacancy then "returns to original quadro"
  else if placedByCompetition then "placed by competition"
  else "remains on long-term leave"

/-- The request must be filed at least eleven months before 1 September of the return year. -/
theorem return_deadline_before_september (y : Nat) (hy : 1 ≤ y) :
    returnRequestDeadline y < (⟨y, 9, 1⟩ : Date) := by
  show (y - 1) * 10000 + 9 * 100 + 30 < y * 10000 + 9 * 100 + 1
  omega

/-! ## Art. 108 — sabbatical -/

/-- Source: DL 1/1998 [anexo] art. 108 n.º 1 (vigor 1900-01-01). Necessary conditions for a sabbatical (grant is discretionary). -/
def sabbaticalEligible (definitivePost satisfaz : Bool) (uninterruptedYears : Nat) : Bool :=
  definitivePost && satisfaz && 8 ≤ uninterruptedYears

/-! ## Art. 110 — equiparação a bolseiro -/

/-- Art. 54 n.os 1–2 bonuses, as read from the DB for art. 110 n.º 2. -/
inductive DegreeBonus
  | masterFromLic   -- art. 54 n.º 1: 4 years
  | doctorFromLic   -- art. 54 n.º 2: 6 years
  | doctorFromMaster -- art. 54 n.º 2: 2 years
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 54 n.os 1-2 (vigor 1900-01-01). Career bonus in months for a master's (4 y) or doctorate (6 y from licenciatura, 2 y from master's). -/
def DegreeBonus.months : DegreeBonus → Nat
  | .masterFromLic => 48
  | .doctorFromLic => 72
  | .doctorFromMaster => 24

/-- Source: DL 1/1998 [anexo] art. 110 n.º 2 (vigor 1900-01-01). Bonus after deducting 50 % of the maximum equiparação period (months, truncated at 0). -/
def bonusAfterEquiparacao (b : DegreeBonus) (equipMonths : Nat) : Nat :=
  b.months - equipMonths / 2

/-- Source: DL 1/1998 [anexo] art. 110 n.º 3 (vigor 1900-01-01). Months of service owed in non-higher education: 50 % of the equiparação period. -/
def serviceOwedMonths (equipMonths : Nat) : Nat := equipMonths / 2

/-- A 4-year equiparação wipes out the doctorate-from-master's bonus; 12 years wipe every bonus. -/
theorem equiparacao_wipes_doctor_bonus :
    bonusAfterEquiparacao .doctorFromMaster 48 = 0 ∧
    ∀ b, bonusAfterEquiparacao b 144 = 0 := by
  refine ⟨rfl, ?_⟩; intro b; cases b <;> rfl

theorem bonusAfterEquiparacao_antitone (b : DegreeBonus) (m n : Nat) (h : m ≤ n) :
    bonusAfterEquiparacao b n ≤ bonusAfterEquiparacao b m := by
  unfold bonusAfterEquiparacao
  have : m / 2 ≤ n / 2 := Nat.div_le_div_right h
  omega

/-! ## Art. 118 — age limit -/

/-- Teaching level, as distinguished by art. 118. -/
inductive Level | preschoolOrFirstCycle | other
  deriving DecidableEq, Repr

/-- Source: DL 1/1998 [anexo] art. 118 n.os 1-2 (vigor 1900-01-01). Age limit for teaching functions on a given date; `generalLimit` is the civil-service limit (parameter). -/
def ageLimit (lvl : Level) (generalLimit : Nat) (today : Date) : Option Nat :=
  match lvl with
  | .preschoolOrFirstCycle => if (⟨1992, 1, 1⟩ : Date) ≤ today then some 65 else none
  | .other => some generalLimit

/-- Source: DL 1/1998 [anexo] art. 118 n.º 2 (vigor 1900-01-01). A reduction of the general limit takes effect only at the start of the school year. -/
def reductionEffective (today schoolYearStart : Date) : Bool := decide (schoolYearStart ≤ today)

/-! ## Art. 120 / 127 — full-pension retirement for monodocência teachers -/

/-- Source: DL 1/1998 [anexo] art. 120 n.º 2 (vigor 1900-01-01). Counted service: gross years minus the periods of arts. 36 and 37. -/
def countedService (gross excluded : Nat) : Nat := gross - excluded

/-- Source: DL 1/1998 [anexo] art. 120 n.º 1 (vigor 1900-01-01). Voluntary full-pension retirement: monodocência, ≥ 55 years of age, ≥ 30 years of counted service. -/
def art120Eligible (monodocencia : Bool) (age gross excluded : Nat) : Bool :=
  monodocencia && 55 ≤ age && 30 ≤ countedService gross excluded

/-- Source: DL 1/1998 [anexo] art. 127 n.os 1-2 (vigor 1900-01-01). Transitional regime: ≥ 14 years at transition, then 32 years of counted service and ≥ 52 years of age. -/
def art127Eligible (monodocencia : Bool) (yearsAtTransition age gross excluded : Nat) : Bool :=
  monodocencia && 14 ≤ yearsAtTransition && 52 ≤ age && 32 ≤ countedService gross excluded

/-- Only art. 127 helps: age 52–54 with 32 years. -/
theorem art127_only_case :
    art127Eligible true 14 52 32 0 = true ∧ art120Eligible true 52 32 0 = false := by decide

/-- Only art. 120 helps: 30–31 years at 55. -/
theorem art120_only_case :
    art120Eligible true 55 30 0 = true ∧ art127Eligible true 20 55 30 0 = false := by decide

/-- At 55 or more, art. 127 adds nothing to art. 120. -/
theorem art127_subsumed_at_55 (m : Bool) (t a g e : Nat) (ha : 55 ≤ a)
    (h : art127Eligible m t a g e = true) : art120Eligible m a g e = true := by
  simp only [art127Eligible, art120Eligible, countedService, Bool.and_eq_true,
    decide_eq_true_eq] at *
  obtain ⟨⟨⟨hm, _⟩, _⟩, hs⟩ := h
  exact ⟨⟨hm, ha⟩, by omega⟩

end Law.Acts.DL_1_1998.P014
