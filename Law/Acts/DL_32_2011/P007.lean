import Law.Common

/-!
# DL 32/2011 — holiday camps (campos de férias), batch 007

## Articles formalized ([corpo])
1 (definition: groups aged 6–18, organising entity), 2 (exclusions: school activities, sports competitions,
programmes of fewer than 5 consecutive days or 5 hours a day; scouts/guides), 5 (prior communication: content,
10-day decision with tacit start, 10-day duty to report changes under pain of caducidade, indefinite validity),
11 (premises: when a safety-and-hygiene inspection is required, beaches, inspection window 12 months – 30 days
before opening), 12 (opening notice ≥ 20 working days before, its content, 48-hour notice to police/health/fire,
5-day correction request), 16 (monitor ratios during activities and rest, minimum two at rest),
22 (split of coima proceeds 60/20/10/10), 23 (accessory sanctions, ≤ 2 years from the final decision),
25 (60-day deadline for the implementing portarias).

## Modelling choices and readings
* Ages are whole years. Art. 1 n.º 2 a) "entre os 6 e os 18 anos" and art. 16 n.º 2 b) / 3 b)
  "entre os 10 anos e os 18 anos" are read as inclusive.
* Art. 2 n.º 1 c): excluded when consecutive days < 5 **or** hours per day < 5 (literal "ou").
* Art. 16, mixed-age groups: the text does not say how to combine bands. Main reading: each band is counted
  separately and the ceilings added (`monitorsActivity`, `monitorsRest`). The rest minimum of two (n.º 4)
  applies to the whole camp.
* Art. 5 n.º 3–4: the 10-day period has no stated counting rule; days elapsed since the communication are an
  input. Art. 5 n.º 5: "no prazo máximo de 10 dias" counted from the change (trigger not stated; input).
* Art. 11 n.º 9: "12 meses" counted as the same calendar day one year earlier (no normalisation of 29 Feb);
  "30 dias" in calendar days.
* Art. 12 n.º 1: working days = Monday–Friday minus a holiday predicate (input); the notice day itself is not
  counted, the start day is not counted. Art. 12 n.º 3: 48 hours measured in hours (input timestamps in hours).
* Art. 25: the 60-day period has no stated trigger; read from the entry into force (input date). The rule is
  spent (2011), formalized for completeness.
* Judgment calls (gravidade, culpa, "dúvidas" on safety, beach safety guaranteed) are Bool inputs.

## Notes (not findings)
* Art. 16 n.º 4 (two monitors at rest) means a camp of ≤ 6 children under 10 (or ≤ 10 aged 10–18) needs more
  monitors at rest than during activities (`rest_exceeds_activity_small`). Otherwise rest never needs more than
  activity (`rest_le_max_two_activity`). Intended safety floor.
* Art. 12 n.º 2 g) requires the inspection report in the opening notice, which is due ≥ 20 working days
  before the start; art. 11 n.º 9 separately requires the inspection ≥ 30 days before opening. Both are
  cumulative; no conflict.
* Art. 22 shares sum to 100 % (`split_total`); rounding of indivisible amounts is not regulated: shares are
  floored and the remainder is reported separately (`split_remainder_lt`).
* Art. 22 names "IPDJ, I. P." while arts. 5 and 12 still name "IPJ, I. P." (art. 22 was amended later,
  vigor 2021-07-28); a renaming artefact, not a finding.
* Art. 16 n.º 2 b) / 3 b) cover ages 10–18; with art. 1 limiting participants to 6–18 the two bands cover
  every admissible age exactly once (`bands_partition`).

## Findings
None.

## Left out
Art. 1 n.º 3 (conformity with DL 92/2010: declaratory), art. 11 n.º 2 (RJUE prior control and the joint
portaria requirements: outside the text), art. 12 n.º 4 (file contents: list only, encoded as a checklist
count), art. 16 n.º 5 (transport ratio from special legislation), art. 16 n.º 6 (duties: not decidable).
-/

namespace Law.Acts.DL_32_2011.P007

open Law

/-! ## Art. 1 — scope -/

/-- Source: DL 32/2011 [corpo] art. 1 n.º 2 a) (vigor 1900-01-01). Admissible participant age: 6 to 18 inclusive. -/
def ageAdmissible (age : Nat) : Bool := 6 ≤ age && age ≤ 18

/-- Source: DL 32/2011 [corpo] art. 1 n.º 2 a)-b) (vigor 1900-01-01). An initiative is a campo de férias when it
is exclusively for children/young people aged 6–18, runs for a determined period with an organised educational,
cultural, sporting or recreational programme, and the organiser has qualified technical staff. -/
def isCampoDeFerias (ages : List Nat) (determinedPeriod organisedProgramme qualifiedStaff : Bool) : Bool :=
  !ages.isEmpty && ages.all ageAdmissible && determinedPeriod && organisedProgramme && qualifiedStaff

/-! ## Art. 2 — exclusions -/

/-- Kind of organiser / activity relevant to art. 2. -/
inductive Activity
  | schoolAction          -- n.º 1 a): school activities, incl. ATL within school hours
  | sportsCompetition     -- n.º 1 b): competitions by clubs, associations, federations
  | scoutsForMembers      -- n.º 2: scouts/guides for their (or other scout) members
  | scoutsExpressCamp     -- n.º 2 exception: scouts expressly organising a holiday camp
  | other
  deriving DecidableEq, Repr

/-- Source: DL 32/2011 [corpo] art. 2 n.º 1 c) (vigor 1900-01-01). Short programme: fewer than five consecutive
days or fewer than five hours a day. -/
def shortProgramme (consecutiveDays hoursPerDay : Nat) : Bool := consecutiveDays < 5 || hoursPerDay < 5

/-- Source: DL 32/2011 [corpo] art. 2 n.º 1-2 (vigor 1900-01-01). The regime applies unless the activity is
excluded (school action, sports competition, short programme) or is a scout/guide activity for scout members
not expressly organised as a holiday camp. -/
def regimeApplies (a : Activity) (consecutiveDays hoursPerDay : Nat) : Bool :=
  match a with
  | .schoolAction | .sportsCompetition | .scoutsForMembers => false
  | .scoutsExpressCamp | .other => !shortProgramme consecutiveDays hoursPerDay

/-- Five days of five hours is the smallest programme inside the regime; one hour or one day less leaves it. -/
theorem short_boundary :
    regimeApplies .other 5 5 = true ∧ regimeApplies .other 4 24 = false ∧
      regimeApplies .other 30 4 = false := by decide

/-- Inside the regime iff at least 5 days and at least 5 hours a day (for non-excluded organisers). -/
theorem applies_iff (d h : Nat) : regimeApplies .other d h = true ↔ 5 ≤ d ∧ 5 ≤ h := by
  simp [regimeApplies, shortProgramme]

/-! ## Art. 5 — prior communication -/

/-- Source: DL 32/2011 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Required elements: NIF, internal regulation and
pedagogical project, declaration identifying at least one coordinator. -/
def communicationComplete (hasNif hasRegulationAndProject : Bool) (coordinators : Nat) : Bool :=
  hasNif && hasRegulationAndProject && 1 ≤ coordinators

/-- Source: DL 32/2011 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Decision period of the IPJ on the communication. -/
def decisionPeriodDays : Nat := 10

/-- Decision state on the prior communication. -/
inductive Decision | none | favourable | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 32/2011 [corpo] art. 5 n.º 3-4 (vigor 1900-01-01). The activity may start after a favourable
decision, or once the 10-day period has elapsed with no decision (tacit start). -/
def mayStart (d : Decision) (daysElapsed : Nat) : Bool :=
  match d with
  | .favourable => true
  | .unfavourable => false
  | .none => decisionPeriodDays < daysElapsed

/-- Source: DL 32/2011 [corpo] art. 5 n.º 5-6 (vigor 1900-01-01). Registration has indefinite validity but lapses
(with the communication) if a change to the n.º 2 elements is not reported within 10 days; also ends on
revocation. `changeUnreportedDays` = days since an unreported change (none = no pending change). -/
def registrationValid (revoked : Bool) (changeUnreportedDays : Option Nat) : Bool :=
  !revoked &&
    match changeUnreportedDays with
    | none => true
    | some k => k ≤ 10

/-- Silence never blocks: once 11 days pass without a decision, the activity may start. -/
theorem tacit_start (k : Nat) (h : 10 < k) : mayStart .none k = true := by
  simp [mayStart, decisionPeriodDays]; omega

/-! ## Art. 11 — premises -/

/-- Source: DL 32/2011 [corpo] art. 11 n.º 4-5 (vigor 1900-01-01). A safety-and-hygiene inspection by a certified
entity is required for premises used for accommodation/overnight stays, and for premises with another purpose
used for camp activities outside the area covered by prior control. -/
def inspectionRequired (accommodation otherPurposeOutsideControlledArea : Bool) : Bool :=
  accommodation || otherPurposeOutsideControlledArea

/-- Source: DL 32/2011 [corpo] art. 11 n.º 9 (vigor 1900-01-01). The inspection must take place at most 12 months
and at least 30 days before the opening. -/
def inspectionInWindow (inspection opening : Date) : Bool :=
  inspection.toDays + 30 ≤ opening.toDays && opening ≤ { inspection with y := inspection.y + 1 }

/-- Source: DL 32/2011 [corpo] art. 11 n.º 8 (vigor 1900-01-01). Beach activities only on concessioned beaches or
where safety is guaranteed by a public-law legal person. -/
def beachAllowed (concessioned safetyByPublicEntity : Bool) : Bool := concessioned || safetyByPublicEntity

/-- Source: DL 32/2011 [corpo] art. 11 n.º 4-5, 9 (vigor 1900-01-01). Premises are cleared for a camp when either
no inspection is required, or a certified inspection took place inside the window. -/
def premisesCleared (accommodation otherPurposeOutside : Bool) (certifiedInspection : Option Date)
    (opening : Date) : Bool :=
  !inspectionRequired accommodation otherPurposeOutside ||
    match certifiedInspection with
    | none => false
    | some i => inspectionInWindow i opening

/-- The window is real: an inspection 31 days before opening passes, 29 days does not, two years does not. -/
theorem inspection_window_examples :
    inspectionInWindow ⟨2026, 6, 1⟩ ⟨2026, 7, 2⟩ = true ∧
      inspectionInWindow ⟨2026, 6, 3⟩ ⟨2026, 7, 2⟩ = false ∧
      inspectionInWindow ⟨2024, 7, 1⟩ ⟨2026, 7, 2⟩ = false := by decide

/-! ## Art. 12 — opening notice -/

/-- Monday–Friday and not a holiday (day numbers as `Date.toDays`; `Date.weekday` convention 0 = Monday). -/
def isWorkingDay (holiday : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !holiday n

/-- Working days strictly between day `a` and day `b`. -/
def workingDaysBetween (holiday : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter fun i => i ≠ 0 && isWorkingDay holiday (a + i)).length

/-- Source: DL 32/2011 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The opening of each camp is notified to the IPJ at
least 20 working days before the activities start. -/
def openingNoticeTimely (holiday : Nat → Bool) (notice start : Date) : Bool :=
  20 ≤ workingDaysBetween holiday notice.toDays start.toDays

/-- Source: DL 32/2011 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The opening notice must contain the seven
elements a) to g) (schedule, staff, min/max participants, min/max ages, price, premises, inspection report). -/
def openingNoticeComplete (elements : Fin 7 → Bool) : Bool :=
  (List.finRange 7).all elements

/-- Source: DL 32/2011 [corpo] art. 12 n.º 2 c)-d) (vigor 1900-01-01) with art. 1 n.º 2 a). The declared age
limits must be ordered and lie within 6–18; participant numbers ordered. -/
def declaredLimitsConsistent (minP maxP minAge maxAge : Nat) : Bool :=
  minP ≤ maxP && minAge ≤ maxAge && ageAdmissible minAge && ageAdmissible maxAge

/-- Source: DL 32/2011 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Police, health delegates and fire brigades of the
area are informed at least 48 hours before the start (times in hours). -/
def localNoticeTimely (noticeHour startHour : Nat) : Bool := noticeHour + 48 ≤ startHour

/-- Source: DL 32/2011 [corpo] art. 12 n.º 5 (vigor 1900-01-01). When the n.º 2 information is deficient, the IPJ
must request correction within at most five days (informing the ASAE). -/
def correctionRequestTimely (daysSinceNotice : Nat) : Bool := daysSinceNotice ≤ 5

/-- 20 working days always span more than 20 calendar days (weekends intervene). -/
theorem notice_needs_more_than_20_calendar_days (hol : Nat → Bool) (a b : Nat)
    (h : 20 ≤ workingDaysBetween hol a b) : 20 < b - a := by
  unfold workingDaysBetween at h
  have h1 := List.length_filter_le (fun i => i ≠ 0 && isWorkingDay hol (a + i)) (List.range (b - a))
  have h2 : ((List.range (b - a)).filter fun i => i ≠ 0 && isWorkingDay hol (a + i)).length < b - a := by
    cases hb : b - a with
    | zero => simp [hb] at h
    | succ k =>
      rw [List.range_succ_eq_map, List.filter_cons]
      simp only [ne_eq, not_true_eq_false, decide_false, Bool.false_and, Bool.false_eq_true, ite_false]
      have := List.length_filter_le (fun i => decide (i ≠ 0) && isWorkingDay hol (a + i))
        (List.map Nat.succ (List.range k))
      simp at this ⊢; omega
  omega

/-! ## Art. 16 — monitors -/

/-- Ceiling division. -/
def ceilDiv (n k : Nat) : Nat := (n + k - 1) / k

/-- Source: DL 32/2011 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Minimum monitors during activities: one per six
participants under 10, one per ten aged 10–18 (bands counted separately and added). -/
def monitorsActivity (under10 from10to18 : Nat) : Nat := ceilDiv under10 6 + ceilDiv from10to18 10

/-- Source: DL 32/2011 [corpo] art. 16 n.º 3-4 (vigor 1900-01-01). Minimum monitors during rest: one per 18 under
10, one per 25 aged 10–18, and never fewer than two. -/
def monitorsRest (under10 from10to18 : Nat) : Nat := max 2 (ceilDiv under10 18 + ceilDiv from10to18 25)

/-- Source: DL 32/2011 [corpo] art. 16 n.º 2-4 (vigor 1900-01-01). Staffing is compliant when both minima are met. -/
def staffingOk (under10 from10to18 activityMonitors restMonitors : Nat) : Bool :=
  monitorsActivity under10 from10to18 ≤ activityMonitors && monitorsRest under10 from10to18 ≤ restMonitors

/-- The two age bands of art. 16 cover every age admitted by art. 1 exactly once. -/
theorem bands_partition :
    ∀ a : Fin 30, ageAdmissible a.val = true →
      ((a.val < 10) ≠ (10 ≤ a.val ∧ a.val ≤ 18)) := by decide

/-- Rest never requires more than activity, except for the floor of two. -/
theorem rest_le_max_two_activity (u o : Nat) : monitorsRest u o ≤ max 2 (monitorsActivity u o) := by
  unfold monitorsRest monitorsActivity ceilDiv
  have h1 : (u + 18 - 1) / 18 ≤ (u + 6 - 1) / 6 := by omega
  have h2 : (o + 25 - 1) / 25 ≤ (o + 10 - 1) / 10 := by omega
  omega

/-- Small camps need more monitors at rest than during activities (floor of two in n.º 4). -/
theorem rest_exceeds_activity_small :
    monitorsActivity 6 0 = 1 ∧ monitorsRest 6 0 = 2 ∧ monitorsActivity 0 10 = 1 ∧ monitorsRest 0 10 = 2 := by
  decide

/-- The activity requirement is monotone in group size. -/
theorem activity_monotone (u u' o o' : Nat) (hu : u ≤ u') (ho : o ≤ o') :
    monitorsActivity u o ≤ monitorsActivity u' o' := by
  unfold monitorsActivity ceilDiv; omega

/-! ## Art. 22 — proceeds of coimas -/

/-- Recipients of coima proceeds. -/
inductive Recipient | estado | asae | entidadeDecisora | ipdj
  deriving DecidableEq, Repr

/-- Source: DL 32/2011 [corpo] art. 22 (vigor 2021-07-28). Share of the proceeds in milli-percent: 60 % State,
20 % ASAE, 10 % deciding entity, 10 % IPDJ. -/
def share : Recipient → Rate
  | .estado => 60000
  | .asae => 20000
  | .entidadeDecisora => 10000
  | .ipdj => 10000

/-- Source: DL 32/2011 [corpo] art. 22 (vigor 2021-07-28). Amount for a recipient, floored to the cent. -/
def amountFor (total : Cents) (r : Recipient) : Cents := scaled total (share r) / 100000

theorem split_total : share .estado + share .asae + share .entidadeDecisora + share .ipdj = 100000 := by decide

/-- Flooring loses less than four cents in all. -/
theorem split_remainder_lt (t : Cents) :
    0 ≤ t - (amountFor t .estado + amountFor t .asae + amountFor t .entidadeDecisora + amountFor t .ipdj) ∧
      t - (amountFor t .estado + amountFor t .asae + amountFor t .entidadeDecisora + amountFor t .ipdj) < 4 := by
  simp only [amountFor, scaled, share]
  unfold Cents at *
  omega

/-! ## Art. 23 — accessory sanctions -/

/-- Accessory sanctions of art. 23 n.º 1. -/
inductive Accessory | suspendRegistration | banActivity | closePremises
  deriving DecidableEq, Repr

/-- Source: DL 32/2011 [corpo] art. 23 n.º 1-2 (vigor 1900-01-01). An accessory sanction may be imposed only when
justified by the gravity and the fault (judgment input), for at most two years (24 months) counted from the final
conviction. -/
def accessoryLawful (_s : Accessory) (justifiedByGravityAndFault : Bool) (months : Nat) : Bool :=
  justifiedByGravityAndFault && months ≤ 24

/-- Source: DL 32/2011 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Last day the sanction can run: two years after the
final decision. -/
def accessoryEnd (finalDecision : Date) : Date := { finalDecision with y := finalDecision.y + 2 }

/-! ## Art. 25 — regulations -/

/-- Source: DL 32/2011 [corpo] art. 25 (vigor 1900-01-01). The portarias of art. 11 n.º 2, art. 14 n.º 3 and
art. 18 are due within 60 days (counted from the entry into force, an input). -/
def portariaTimely (entryIntoForce publication : Date) : Bool :=
  publication.toDays ≤ entryIntoForce.toDays + 60

end Law.Acts.DL_32_2011.P007
