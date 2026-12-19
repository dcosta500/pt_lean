import Law.Common

/-!
# Portaria 413/1999 — Regulamento do Seguro Escolar, batch 007

## Articles formalized ([corpo])
2 (scope of the school insurance; trips abroad notified ≥ 30 days ahead), 11 (permanent-incapacity indemnity:
100 % = 300 × SMN, optional 30 % moral damages), 12 (payment: term deposit for minors, demand deposit for adults,
annual withdrawals ≤ 5 %), 16 (appeal medical board: 30 days, composition, forfeitable caução), 19 (absence from the
board: 5 working days' notice, liability for costs), 20 (new convocation within 60 days; two unjustified absences
exclude), 22 (road accidents: four cumulative conditions, discretionary extension), 26 (exclusion of rights and
expenses), 28 (premium: 1 % of SMN rounded down to tens of escudos, exemptions, doubling, withheld certificates).

## Modelling choices and readings
* Money: art. 11 in cents (`Law.Common`), the incapacity coefficient as a `Rate` in milli-percent (100 % = 100000);
  the indemnity is kept exact in units of 10⁻⁵ cent (`indemnityScaled`). Art. 11 n.º 4 (30 %) is then exact too:
  `300 · smn · g · 3/10 = 90 · smn · g`. Art. 28 is in escudos (the text rounds "à dezena de escudos"); SMN is a
  parameter.
* Art. 2: the five categories of n.º 1 and the qualifying trip types of n.º 2 are Bool inputs (facts). For n.º 2 the
  insurance covers only damage not covered by the travel-assistance insurance; the amount covered by that other
  insurance is an input (we do not read art. 34).
* Art. 12 n.º 3 "até ao máximo de 5% da verba depositada": two readings — the amount originally deposited
  (`maxWithdrawalOriginal`) or the current balance (`maxWithdrawalBalance`). Under the first, 20 maximal annual
  withdrawals use up the whole deposit (`original_reading_exhausts_in_20_years`); under the second the account is
  never emptied (`balance_reading_never_empties`). The director's authorisation is a Bool input.
* Art. 16 n.º 2 / art. 20 n.º 1 / art. 26 n.º 1 d) / art. 2 n.º 2: periods in calendar days on `Date.toDays`.
  Art. 20 n.º 1 does not say from when the 60 days run: we count from the missed board.
* Art. 19 n.º 1 "antecedência mínima de cinco dias úteis": counted as working days (Mon–Fri minus a holiday
  predicate input) strictly between the communication and the board date.
* Art. 20 n.º 2 "falta injustificada" read through art. 19: an absence without timely, acceptable communication
  that is not excused by force majeure or an unknowable cause.
* Art. 22 n.º 2 "cumpridos os demais requisitos do número anterior": read as b), c) and d) (the requirement that the
  extension relaxes is a), attribution of responsibility to the student).
* Judgment calls ("justificação atendível", "força maior", "decisão fundamentada", "provimento", "conduta
  prejudicial", "devidamente justificadas") are Bool inputs.

## Notes (not findings)
* Art. 22 n.º 1 d) requires the student to be a minor, and n.º 2 keeps that requirement: an adult student run over on
  the way to school is never covered (`adult_never_covered_road`). Likewise a minor accompanied by a parent is never
  covered, but one accompanied by a teacher can be (`accompanied_teacher_vs_parent`). Both are evident policy
  choices (adults and supervised children are left to the general liability regime), not findings.
* Art. 22 n.º 1 a) covers a road accident only when the student is (at least partly) responsible; a blameless student
  hit by an identified driver is outside the school insurance (third-party liability applies). Policy choice.
* Art. 26 n.º 1 d) saves a student who "requested" an appeal board; read literally this includes a request lodged
  after the 30-day period of art. 16 n.º 2. The two periods run from different notifications (indemnity vs. board
  result), so no conflict follows; noted only.
* Art. 28 n.º 2 rounding: the premium is at most 1 % of SMN and less than 10 escudos below it (`premium_bounds`).

## Findings
None.

## Left out
Art. 22 n.º 3 (form of the inquiry), art. 28 n.º 3 (revenue allocation, reference to Portaria 727/93), art. 11 n.º 3
(content of the Tabela Nacional de Incapacidades: the coefficient is an input), art. 2 n.º 2 reference to art. 34.
-/

namespace Law.Acts.Portaria_413_1999.P007

open Law

/-! ### Shared helpers -/

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- Working days strictly between `a` and `b`. -/
def businessDaysBetween (hol : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays - 1)).filter fun k => isBusinessDay hol (a.addDays (k + 1))).length

/-- `t` falls on or before the `k`-th day after `start`. -/
def withinDays (start t : Date) (k : Nat) : Bool := t.toDays ≤ start.toDays + k

/-! ### Art. 2 — scope -/

/-- The categories of art. 2 n.º 1 a)–e) (facts about the person and the activity). -/
structure Scope where
  publicPreschoolOrBasicSecondary : Bool  -- a)
  socioEducationalActivity : Bool         -- b)
  workplaceTraining : Bool                -- c)
  schoolSport : Bool                      -- d)
  holidayLeisureProgramme : Bool          -- e)

/-- Source: Portaria 413/1999 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Covered if in any category a)–e). -/
def coveredDomestic (s : Scope) : Bool :=
  s.publicPreschoolOrBasicSecondary || s.socioEducationalActivity || s.workplaceTraining ||
    s.schoolSport || s.holidayLeisureProgramme

/-- Source: Portaria 413/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Trip abroad covered: study visit, exchange
or school-sport competition, notified to the DRE at least 30 days before departure. -/
def coveredAbroad (qualifyingTrip : Bool) (notified departure : Date) : Bool :=
  qualifyingTrip && notified.toDays + 30 ≤ departure.toDays

/-- Source: Portaria 413/1999 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Abroad, only damage not covered by the
travel-assistance insurance is borne by the school insurance. -/
def abroadCoveredDamage (covered : Bool) (damage travelInsurancePays : Cents) : Cents :=
  if covered then max 0 (damage - travelInsurancePays) else 0

theorem abroad_never_exceeds_residual (c : Bool) (d t : Cents) (ht : 0 ≤ t) :
    abroadCoveredDamage c d t ≤ max 0 (d - t) ∧ abroadCoveredDamage c d t ≤ max 0 d := by
  unfold abroadCoveredDamage Cents at *; cases c <;> simp <;> omega

/-! ### Art. 11 — permanent incapacity indemnity -/

/-- Source: Portaria 413/1999 [corpo] art. 11 n.º 1-2 (vigor 1900-01-01). Indemnity for incapacity coefficient
`g` (milli-percent, 100 % = 100000): 100 % = 300 × SMN at the accident date; exact, in 10⁻⁵ cent. -/
def indemnityScaled (smn : Cents) (g : Rate) : Int := 300 * (smn * g)

/-- Source: Portaria 413/1999 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Optional moral damages, granted on request
by reasoned decision of the director: 30 % of the n.º 1 indemnity (exact, 10⁻⁵ cent). -/
def moralDamagesScaled (granted : Bool) (smn : Cents) (g : Rate) : Int :=
  if granted then 90 * (smn * g) else 0

theorem moral_is_thirty_percent (smn : Cents) (g : Rate) :
    10 * moralDamagesScaled true smn g = 3 * indemnityScaled smn g := by
  unfold moralDamagesScaled indemnityScaled; simp; omega

theorem indemnity_monotone (smn : Cents) (g₁ g₂ : Rate) (hs : 0 ≤ smn) (h : g₁ ≤ g₂) :
    indemnityScaled smn g₁ ≤ indemnityScaled smn g₂ := by
  unfold indemnityScaled
  have := Int.mul_le_mul_of_nonneg_left h hs
  omega

/-- Ceiling: with full incapacity and moral damages the total is 390 × SMN. -/
theorem total_ceiling (smn : Cents) (g : Rate) (b : Bool) (hs : 0 ≤ smn) (h0 : 0 ≤ g) (h1 : g ≤ 100000) :
    indemnityScaled smn g + moralDamagesScaled b smn g ≤ smn * 390 * 100000 := by
  unfold indemnityScaled moralDamagesScaled
  have a : smn * g ≤ smn * 100000 := Int.mul_le_mul_of_nonneg_left h1 hs
  have c0 : 0 ≤ smn * g := Int.mul_nonneg hs h0
  unfold Cents Rate at *
  cases b <;> simp <;> omega

/-! ### Art. 12 — payment -/

inductive Account | term | demand deriving DecidableEq, Repr

/-- Source: Portaria 413/1999 [corpo] art. 12 n.º 1-2 (vigor 1900-01-01). Minor: term deposit at CGD in the
victim's name (after discharge to the DRE); adult: demand deposit. -/
def accountFor (minor : Bool) : Account := if minor then .term else .demand

/-- Source: Portaria 413/1999 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Annual withdrawal cap, reading "verba
depositada" = amount originally deposited (cents, rounded down). -/
def maxWithdrawalOriginal (deposit : Nat) : Nat := deposit * 5 / 100

/-- Source: Portaria 413/1999 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Annual withdrawal cap, reading "verba
depositada" = current balance (cents, rounded down). -/
def maxWithdrawalBalance (balance : Nat) : Nat := balance * 5 / 100

/-- Source: Portaria 413/1999 [corpo] art. 12 n.º 3 (vigor 1900-01-01). A withdrawal is lawful only for a minor's
term deposit, authorised by the director, made by the encarregado de educação, at most once a year and within the
cap. -/
def withdrawalLawful (minor authorised byGuardian firstThisYear : Bool) (cap amount : Nat) : Bool :=
  minor && authorised && byGuardian && firstThisYear && amount ≤ cap

/-- Balance after `n` years of maximal withdrawals under the current-balance reading. -/
def balanceAfter : Nat → Nat → Nat
  | b, 0 => b
  | b, n + 1 => balanceAfter (b - maxWithdrawalBalance b) n

theorem balance_reading_never_empties (b n : Nat) (h : 0 < b) : 0 < balanceAfter b n := by
  induction n generalizing b with
  | zero => simpa [balanceAfter]
  | succ n ih => exact ih _ (by unfold maxWithdrawalBalance; omega)

/-- Under the original-deposit reading, 20 maximal withdrawals take the whole deposit (when it is a multiple of
20 cents). -/
theorem original_reading_exhausts_in_20_years (k : Nat) :
    20 * maxWithdrawalOriginal (20 * k) = 20 * k := by
  unfold maxWithdrawalOriginal; omega

/-! ### Art. 16 — appeal medical board -/

/-- Source: Portaria 413/1999 [corpo] art. 16 n.º 1-2 (vigor 1900-01-01). The appeal (by the victim or legal
representative who disagrees) is in time if lodged within 30 days of notification of the board's result. -/
def appealInTime (notified lodged : Date) : Bool := withinDays notified lodged 30

/-- Source: Portaria 413/1999 [corpo] art. 16 n.º 3 (vigor 1900-01-01). A doctor may sit on the appeal board unless
they sat on the original board, except the victim's attending doctor. -/
def mayJoinAppealBoard (satOnOriginal isAttendingDoctor : Bool) : Bool :=
  !satOnOriginal || isAttendingDoctor

/-- Source: Portaria 413/1999 [corpo] art. 16 n.º 4 (vigor 1900-01-01). The caução (= the board's costs) is
returned if the appeal succeeds, forfeited to the DRE otherwise. Returns the amount returned to the victim. -/
def caucaoReturned (costs : Cents) (appealUpheld : Bool) : Cents := if appealUpheld then costs else 0

/-! ### Arts. 19–20 — absence from the medical board -/

/-- Source: Portaria 413/1999 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Communication of inability to attend is
timely if at least five working days precede the board date. -/
def timelyNotice (hol : Date → Bool) (communicated board : Date) : Bool :=
  5 ≤ businessDaysBetween hol communicated board

/-- Source: Portaria 413/1999 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The victim bears the board's costs unless
there was timely communication with acceptable justification, force majeure duly proven, or a cause that could not
be known earlier. -/
def victimBearsCosts (timely acceptable forceMajeure unknowable : Bool) : Bool :=
  !(timely && acceptable) && !forceMajeure && !unknowable

/-- Source: Portaria 413/1999 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Unjustified absence, read through art. 19. -/
def unjustifiedAbsence (timely acceptable forceMajeure unknowable : Bool) : Bool :=
  victimBearsCosts timely acceptable forceMajeure unknowable

/-- Source: Portaria 413/1999 [corpo] art. 20 n.º 1 (vigor 1900-01-01). After an absence the victim is convened
to a new board within 60 days (counted here from the missed board). -/
def newBoardInTime (missed newBoard : Date) : Bool := withinDays missed newBoard 60

/-- Source: Portaria 413/1999 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Two unjustified absences exclude cover and
oblige refund of amounts received. Returns (excluded, amount to refund). -/
def absenceConsequence (unjustifiedCount : Nat) (received : Cents) : Bool × Cents :=
  if 2 ≤ unjustifiedCount then (true, received) else (false, 0)

/-! ### Art. 22 — road accidents (atropelamento) -/

structure RoadAccident where
  studentResponsible : Bool       -- a) attributed to the student, wholly or in part
  normalRouteAndTime : Bool       -- b) normal route, immediately before/after, walking time
  reportedDay : Nat               -- c) days from accident to report to police/judicial authorities
  minor : Bool                    -- d)
  accompaniedByGuardian : Bool    -- d) accompanied by an adult legally bound to supervise
  guardianIsSchoolStaff : Bool    -- d) that adult is a teacher or school employee

/-- Source: Portaria 413/1999 [corpo] art. 22 n.º 1 d) (vigor 1900-01-01). Minor and not accompanied by a
supervising adult, unless that adult is school staff. -/
def condD (r : RoadAccident) : Bool := r.minor && (!r.accompaniedByGuardian || r.guardianIsSchoolStaff)

/-- Source: Portaria 413/1999 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Conditions b)–d) (report within 15 days). -/
def condBCD (r : RoadAccident) : Bool := r.normalRouteAndTime && r.reportedDay ≤ 15 && condD r

/-- Source: Portaria 413/1999 [corpo] art. 22 n.º 1-2 (vigor 1900-01-01). School accident: all of a)–d), or, by
reasoned director's decision on the authorities' conclusions (e.g. driver unidentifiable), b)–d). -/
def roadAccidentCovered (r : RoadAccident) (directorExtends : Bool) : Bool :=
  (r.studentResponsible && condBCD r) || (directorExtends && condBCD r)

theorem adult_never_covered_road (r : RoadAccident) (b : Bool) (h : r.minor = false) :
    roadAccidentCovered r b = false := by
  simp [roadAccidentCovered, condBCD, condD, h]

theorem accompanied_teacher_vs_parent (r : RoadAccident) (b : Bool) (h : r.accompaniedByGuardian = true) :
    (r.guardianIsSchoolStaff = false → roadAccidentCovered r b = false) ∧
    (r.guardianIsSchoolStaff = true → r.minor = true → r.normalRouteAndTime = true → r.reportedDay ≤ 15 →
      r.studentResponsible = true → roadAccidentCovered r b = true) := by
  constructor
  · intro hs; simp [roadAccidentCovered, condBCD, condD, h, hs]
  · intro hs hm hn hd hr; simp [roadAccidentCovered, condBCD, condD, h, hs, hm, hn, hd, hr]

/-! ### Art. 26 — exclusion -/

/-- Source: Portaria 413/1999 [corpo] art. 26 n.º 1 d) (vigor 1900-01-01). Excluded for not accepting the
indemnity within 30 days of its notification, unless an appeal board was requested. -/
def excludedNonAcceptance (notified today : Date) (accepted appealRequested : Bool) : Bool :=
  !accepted && !appealRequested && !withinDays notified today 30

/-- Source: Portaria 413/1999 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Exclusion of rights: harmful conduct (a),
breach of the Regulation or DRE instructions (b), unauthorised initiatives (c), or non-acceptance (d). -/
def excludedFromRights (harmfulConduct breach unauthorisedInitiative nonAcceptance : Bool) : Bool :=
  harmfulConduct || breach || unauthorisedInitiative || nonAcceptance

/-- Source: Portaria 413/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). An expense is reimbursable only if it
stems from a school accident reported by the school, is duly justified, and is not in clear breach of the
Regulation. -/
def expenseReimbursable (fromReportedAccident justified clearBreach : Bool) : Bool :=
  fromReportedAccident && justified && !clearBreach

/-! ### Art. 28 — premium -/

/-- Source: Portaria 413/1999 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Premium: 1 % of SMN (escudos), rounded
down to the ten escudos. -/
def premium (smnEsc : Nat) : Nat := smnEsc / 1000 * 10

/-- Source: Portaria 413/1999 [corpo] art. 28 n.º 1, 4-5 (vigor 1900-01-01). Amount due: nothing for pre-school,
compulsory schooling or disabled pupils; otherwise the premium at enrolment, doubled if not paid then. -/
def premiumDue (smnEsc : Nat) (exempt paidAtEnrolment : Bool) : Nat :=
  if exempt then 0 else if paidAtEnrolment then premium smnEsc else 2 * premium smnEsc

/-- Source: Portaria 413/1999 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Exemption grounds. -/
def exemptFromPremium (preschool compulsorySchooling disabled : Bool) : Bool :=
  preschool || compulsorySchooling || disabled

/-- Source: Portaria 413/1999 [corpo] art. 28 n.º 6 (vigor 1900-01-01). Certificates, diplomas and marks are
withheld from a non-exempt pupil until the premium is paid. -/
def documentsWithheld (exempt paid : Bool) : Bool := !exempt && !paid

theorem premium_bounds (s : Nat) : 100 * premium s ≤ s ∧ s < 100 * premium s + 1000 := by
  unfold premium; omega

theorem late_premium_double (s : Nat) : premiumDue s false false = 2 * premiumDue s false true := by
  simp [premiumDue]

end Law.Acts.Portaria_413_1999.P007
