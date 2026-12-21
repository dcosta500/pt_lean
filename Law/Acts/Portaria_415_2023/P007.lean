import Law.Common

/-!
# Portaria 415/2023 (personal assistance / MAVI), batch 007: arts. 7, 8, 11, 12, 14, 19, 25, 32, 33, 37

## Articles formalized
* art. 7: monthly ceiling of 240 support hours per person (n.º 2); exceptional excess, referred by the technical
  team to the multidisciplinary team of art. 31, capped at 24 hours a day (n.º 3); complementary financing of rent,
  transport and accessibility only when justified in the individual plan (n.º 6).
* art. 8: who may receive personal assistance — age ≥ 14 and certified incapacity ≥ 60 % (n.º 1), or intellectual
  disability / mental illness / autism spectrum regardless of degree (n.º 2).
* art. 11: candidate requirements (age ≥ 18, compulsory schooling, n.º 2), the family-relation bar (n.º 7), the
  selection criteria as judgment inputs (n.ºs 3–4), and the direct-indication route that needs only n.ºs 2 and 7
  (n.º 11).
* art. 12: employment as commission of service (n.º 1); service-provider route capped at 30 % of the CAVI's staff
  and 4 hours a day (n.º 2); substitution of absent commission-of-service assistants (n.º 3).
* art. 14: who may exercise the activity — specific training or RVCC, or an exemption of n.º 4 a)/b), with the
  initial training taking place in the first 30 working days of activity (n.ºs 1, 2, 4).
* art. 19: team size by number of supported persons (n.º 2 a)–c)), at most four members, with the inclusion of a
  person with certified incapacity ≥ 60 % (n.º 4).
* art. 25: operating band 10–50 persons, more than 50 only with a justified case and authorisation (n.ºs 3–4);
  15-day notification deadline from receipt of the request (n.º 5); five-yearly review (n.º 9); pilot CAVIs keep
  their recognition (n.º 8).
* art. 32: external evaluation three years after the start of the MAVI, then every five years (n.º 4).
* art. 33: accumulation with cash benefits except for the art. 5 n.º 1 a) activities (n.º 1), with the listed social
  responses subject to non-duplication (n.º 2 a)–d)), and the six-month residential transition (n.º 2 e)).
* art. 37: the cumulative requirements a)–h) for the managing entity.

Triaged: none.

## Modelling choices and readings
* Judgment calls ("devidamente fundamentadas", "idoneidade adequada", "robustez física", non-duplication of
  activities) are `Bool` inputs.
* Art. 7 n.º 3 is modelled on its purposive reading (the monthly ceiling of n.º 2 may be exceeded), up to
  24 h × days of the month; the literal "horas semanais ... superior ao estabelecido no número anterior" is kept
  separately (`literalWeeklyTrigger`) for the finding below.
* Art. 8 n.º 2 is read as not requiring a certified degree at all; n.º 3 (maiores acompanhados) is read as not
  waiving n.ºs 1–2 but adding procedural guarantees, so it is not an eligibility branch.
* Art. 11 n.º 7: casamento, união de facto and adopção bar at any time ("nem nunca ter tido"); parentesco and
  afinidade bar up to the 2nd degree in the direct line or the 4th degree in the collateral line (the degree limits
  are read as applying to both parentesco and afinidade).
* Art. 12 n.º 2: the 30 % share is computed on the staff count including the person being hired
  (`providers * 100 ≤ 30 * staff`); n.º 3 ("Sem prejuízo do disposto no número seguinte") is read as lifting both
  limits of n.º 2 for substitutions.
* Art. 14: n.º 1 makes the activity depend on prior training, while n.º 2 places the initial training in the first
  30 working days *after* the contract; n.º 2 is read as the specific rule, so activity without training is lawful
  within those 30 working days. The number of working days already elapsed is an input.
* Art. 25 n.º 5: "15 dias" does not say how it is counted; it is modelled as calendar days from the date of
  receipt (`Date.addDays`), start excluded. The prior hearing of n.º 6 is not modelled as suspending it.
* Art. 32 n.º 4 is counted in whole years from the start of the MAVI (start year is an input).
* Art. 37 e): the 50 % stake is a milli-percent `Rate` (50 % = 50000), strictly greater disqualifies.

## Findings
* Art. 7 n.º 3 (depends on the reading) allows exceeding the ceiling when the support «implique um
  número de horas semanais de apoio superior ao estabelecido no número anterior», but n.º 2 sets a
  *monthly* ceiling («240 horas por mês»).
  - If the weekly hours are compared with the figure of 240 (`literalWeeklyTrigger`), the condition
    can never hold, since a week has at most 168 hours, so the exception, and its 24 h/day cap,
    never applies (`art7_literal_exception_unreachable`).
  - If they are compared with the monthly limit converted into weeks, the exception applies and the
    defect disappears. `hoursAllowed` gives it that effect, counting the month as a whole
    (`art7_purposive_exception_reachable`).

## Notes (not findings)
* Art. 19 n.º 2 starts at 10 persons, exactly the minimum of art. 25 n.º 3, and its band c) is open-ended ("ou um
  número superior"), matching art. 25 n.º 4: every CAVI allowed to operate has a defined team size
  (`art19_team_defined_for_operating_cavi`), and team size never exceeds the maximum of four.
* Art. 19 n.º 2 a) "para a 10 a 19 pessoas" has a stray article; harmless.
* Art. 25 n.º 5 refers to the request of n.º 10, which comes after it; harmless ordering.
* Art. 32 n.º 4 says "Para efeitos do referido no número anterior" in n.º 5 — it means n.ºs 3–4; harmless.

## Left out
* Art. 7 n.ºs 1, 4, 5; art. 11 n.ºs 1, 5, 6, 8–10; art. 14 n.ºs 3, 5–7; art. 19 n.ºs 1, 3, 5; art. 25 n.ºs 1–2,
  6–7, 10; art. 32 n.ºs 1–3, 5: competence and procedure with no decidable condition.
-/

namespace Law.Acts.Portaria_415_2023.P007

open Law

/-! ## Art. 7 — support hours -/

/-- Source: Portaria 415/2023 [corpo] art. 7 n.º 2 (vigor 2024-03-05). Monthly ceiling of support hours per person. -/
def monthlyCeiling : Nat := 240

/-- Source: Portaria 415/2023 [corpo] art. 7 n.º 3 (vigor 2024-03-05). Daily cap applicable to the exception. -/
def dailyCap : Nat := 24

/-- Source: Portaria 415/2023 [corpo] art. 7 n.ºs 2–3 (vigor 2024-03-05). Whether `hours` of support in a month of
`daysInMonth` days are allowed: up to 240, or (exceptional, justified and referred to the art. 31 team) up to
24 h a day. -/
def hoursAllowed (exceptionalReferred : Bool) (daysInMonth hours : Nat) : Bool :=
  hours ≤ monthlyCeiling || (exceptionalReferred && hours ≤ dailyCap * daysInMonth)

/-- Source: Portaria 415/2023 [corpo] art. 7 n.º 3 (vigor 2024-03-05). Literal trigger: weekly hours above the
figure "estabelecido no número anterior" (the 240 of n.º 2). -/
def literalWeeklyTrigger (weeklyHoursNeeded : Nat) : Bool := weeklyHoursNeeded > monthlyCeiling

/-- Source: Portaria 415/2023 [corpo] art. 7 n.º 6 (vigor 2024-03-05). Complementary financing of rent, transport
or accessibility only when justified in the individual personal-assistance plan. -/
def complementaryFinancingAllowed (justifiedInPlan : Bool) : Bool := justifiedInPlan

/-- Finding (depends on the reading): a week has at most 24 × 7 = 168 hours, so weekly hours
compared with the figure of 240 never fire the trigger. Compared with the monthly limit converted
into weeks, they can, and the defect disappears. -/
theorem art7_literal_exception_unreachable (w : Nat) (h : w ≤ dailyCap * 7) :
    literalWeeklyTrigger w = false := by
  unfold literalWeeklyTrigger monthlyCeiling
  unfold dailyCap at h
  simp only [decide_eq_false_iff_not]
  omega

/-- Under the purposive (monthly) reading the exception is reachable in every month. -/
theorem art7_purposive_exception_reachable (d : Nat) (hd : 28 ≤ d) :
    hoursAllowed true d (monthlyCeiling + 1) = true ∧ hoursAllowed false d (monthlyCeiling + 1) = false := by
  unfold hoursAllowed monthlyCeiling dailyCap
  constructor
  · simp only [Bool.or_eq_true, Bool.true_and, decide_eq_true_eq]; omega
  · simp

/-- Without the exception, the month length is irrelevant: the ceiling is 240. -/
theorem art7_ordinary_ceiling (d h : Nat) : hoursAllowed false d h = decide (h ≤ 240) := by
  simp [hoursAllowed, monthlyCeiling]

/-! ## Art. 8 — recipients -/

/-- Source: Portaria 415/2023 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Conditions admitted regardless of degree. -/
inductive Condition
  | intellectual | mentalIllness | autismSpectrum | other
  deriving DecidableEq, Repr

/-- Source: Portaria 415/2023 [corpo] art. 8 n.ºs 1–2 (vigor 1900-01-01). Eligibility: age ≥ 14 and either a
certified incapacity (atestado multiúso or Forces card) of at least 60 %, or a condition of n.º 2. Degree in
whole percent. -/
def eligibleRecipient (age : Nat) (certified : Bool) (degree : Nat) (c : Condition) : Bool :=
  14 ≤ age && ((certified && 60 ≤ degree) || c != .other)

/-- The 14-year minimum applies on every branch. -/
theorem art8_age_floor (age : Nat) (cert : Bool) (deg : Nat) (c : Condition) (h : age < 14) :
    eligibleRecipient age cert deg c = false := by
  simp [eligibleRecipient]; omega

/-! ## Art. 11 — recruitment -/

/-- Source: Portaria 415/2023 [corpo] art. 11 n.º 7 (vigor 2024-03-05). Family relation with the recipient. -/
inductive Relation
  | marriage | unionDeFacto | adoption
  | kinshipDirect (degree : Nat) | kinshipCollateral (degree : Nat)
  | affinityDirect (degree : Nat) | affinityCollateral (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 415/2023 [corpo] art. 11 n.º 7 (vigor 2024-03-05). Whether a present or past relation bars
the assistant: marriage, união de facto, adoption always; kinship/affinity up to 2nd degree direct line or 4th
degree collateral line. -/
def relationBars : Relation → Bool
  | .marriage | .unionDeFacto | .adoption => true
  | .kinshipDirect d | .affinityDirect d => d ≤ 2
  | .kinshipCollateral d | .affinityCollateral d => d ≤ 4

/-- Source: Portaria 415/2023 [corpo] art. 11 n.ºs 2, 7 (vigor 2024-03-05). Base requirements: age ≥ 18,
compulsory schooling, and no barring relation (now or ever). -/
def baseRequirements (age : Nat) (compulsorySchooling : Bool) (relations : List Relation) : Bool :=
  18 ≤ age && compulsorySchooling && relations.all (fun r => !relationBars r)

/-- Source: Portaria 415/2023 [corpo] art. 11 n.ºs 3–4, 11 (vigor 2024-03-05). Selection judgment inputs. -/
structure SelectionAssessment where
  suitableIdoneity : Bool
  emotionalBalance : Bool
  physicalRobustness : Bool
  specificCriteriaMet : Bool   -- n.º 4, when defined

/-- Source: Portaria 415/2023 [corpo] art. 11 n.ºs 2–4, 7, 11 (vigor 2024-03-05). Whether a person can be hired:
the base requirements always; the selection criteria of n.ºs 3–4 only when the recipient did not indicate the
assistant directly (n.º 11). -/
def canBeHired (indicatedByRecipient : Bool) (age : Nat) (school : Bool) (rels : List Relation)
    (s : SelectionAssessment) : Bool :=
  baseRequirements age school rels &&
    (indicatedByRecipient ||
      (s.suitableIdoneity && s.emotionalBalance && s.physicalRobustness && s.specificCriteriaMet))

/-- n.º 11: an indicated assistant needs only n.ºs 2 and 7, whatever the selection assessment. -/
theorem art11_indicated_needs_only_base (a : Nat) (sc : Bool) (r : List Relation) (s : SelectionAssessment) :
    canBeHired true a sc r s = baseRequirements a sc r := by
  simp [canBeHired]

/-- n.º 7 applies even to directly indicated assistants: a former spouse is always barred. -/
theorem art11_former_spouse_barred (a : Nat) (sc : Bool) (r : List Relation) (s : SelectionAssessment) (ind : Bool) :
    canBeHired ind a sc (.marriage :: r) s = false := by
  simp [canBeHired, baseRequirements, relationBars]

/-! ## Art. 12 — employment regime -/

/-- Source: Portaria 415/2023 [corpo] art. 12 n.ºs 2–3 (vigor 2024-03-05). Lawfulness of hiring an assistant as a
service provider: either at most 30 % of staff are providers (count after hiring) and at most 4 hours a day, or
a substitution of a commission-of-service assistant absent for illness, parental leave or holidays. -/
def providerHireLawful (providersAfter staffAfter dailyHours : Nat) (substitution : Bool) : Bool :=
  substitution || (providersAfter * 100 ≤ 30 * staffAfter && dailyHours ≤ 4)

/-- Under the reading that n.º 3 lifts both limits, substitutes are uncapped in share and daily hours. -/
theorem art12_substitution_uncapped (p s h : Nat) : providerHireLawful p s h true = true := by
  simp [providerHireLawful]

/-- Outside substitution, a 5-hour day is never lawful for a provider. -/
theorem art12_daily_cap (p s h : Nat) (hh : 4 < h) : providerHireLawful p s h false = false := by
  simp [providerHireLawful]; intro; omega

/-! ## Art. 14 — professional qualification -/

/-- Source: Portaria 415/2023 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Training exemption: a) certificate on the
units of the assistant pathway; b) DL 129/2017 training certificate and effective work performed. -/
def trainingExempt (pathwayCertificate dl129Certificate effectiveWork : Bool) : Bool :=
  pathwayCertificate || (dl129Certificate && effectiveWork)

/-- Source: Portaria 415/2023 [corpo] art. 14 n.ºs 1–2 (vigor 1900-01-01). Whether the assistant may exercise:
specific training or RVCC certification, an exemption, or still within the first 30 working days of activity. -/
def mayExercise (trainedOrRVCC exempt : Bool) (workingDaysElapsed : Nat) : Bool :=
  trainedOrRVCC || exempt || workingDaysElapsed ≤ 30

/-- After 30 working days, an untrained, non-exempt assistant may not exercise. -/
theorem art14_after_window (n : Nat) (h : 30 < n) : mayExercise false false n = false := by
  simp [mayExercise]; omega

/-! ## Art. 19 — technical team -/

/-- Source: Portaria 415/2023 [corpo] art. 19 n.º 2 a)–c) (vigor 2024-03-05). Team size by persons supported:
10–19 → 2, 20–39 → 3, 40 or more → 4; none below 10. -/
def teamSize (persons : Nat) : Option Nat :=
  if persons < 10 then none
  else if persons ≤ 19 then some 2
  else if persons ≤ 39 then some 3
  else some 4

/-- Source: Portaria 415/2023 [corpo] art. 19 n.ºs 2, 4 (vigor 2024-03-05). Team composition is compliant: size per
n.º 2 and at least one member with certified incapacity ≥ 60 %. -/
def teamCompliant (persons members : Nat) (includesDisabledMember : Bool) : Bool :=
  teamSize persons == some members && includesDisabledMember

/-- Source: Portaria 415/2023 [corpo] art. 25 n.ºs 3–4 (vigor 2024-03-05). A CAVI may operate with 10–50
recipients, or more than 50 in a justified case authorised by the art. 31 team. -/
def mayOperate (persons : Nat) (justified authorised : Bool) : Bool :=
  10 ≤ persons && (persons ≤ 50 || (justified && authorised))

/-- Every CAVI allowed to operate has a defined team size, and it never exceeds four. -/
theorem art19_team_defined_for_operating_cavi (n : Nat) (j a : Bool) (h : mayOperate n j a = true) :
    ∃ k, teamSize n = some k ∧ 2 ≤ k ∧ k ≤ 4 := by
  unfold mayOperate at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold teamSize
  by_cases h1 : n < 10
  · omega
  · simp only [h1, if_false]
    by_cases h2 : n ≤ 19
    · exact ⟨2, by simp [h2]⟩
    · by_cases h3 : n ≤ 39
      · exact ⟨3, by simp [h2, h3]⟩
      · exact ⟨4, by simp [h2, h3]⟩

/-- Team size is monotone in the number of persons supported. -/
theorem art19_monotone (a b : Nat) (h10 : 10 ≤ a) (hab : a ≤ b) :
    ∃ x y, teamSize a = some x ∧ teamSize b = some y ∧ x ≤ y := by
  unfold teamSize
  by_cases a1 : a ≤ 19 <;> by_cases a2 : a ≤ 39 <;> by_cases b1 : b ≤ 19 <;> by_cases b2 : b ≤ 39 <;>
    simp [show ¬ a < 10 by omega, show ¬ b < 10 by omega, a1, a2, b1, b2] <;> omega

/-! ## Art. 25 — recognition -/

/-- Source: Portaria 415/2023 [corpo] art. 25 n.º 5 (vigor 2024-03-05). Last day for INR to notify the decision:
15 days after receipt of the request (calendar days, start excluded). -/
def notificationDeadline (receipt : Date) : Date := receipt.addDays 15

/-- Source: Portaria 415/2023 [corpo] art. 25 n.º 9 (vigor 2024-03-05). Review of recognition every five years:
due in year `recognitionYear + 5k`, k ≥ 1. -/
def reviewDue (recognitionYear year : Nat) : Bool :=
  recognitionYear < year && (year - recognitionYear) % 5 == 0

/-- Source: Portaria 415/2023 [corpo] art. 25 n.ºs 2, 8 (vigor 2024-03-05). Recognised: meets the specific
requirements, or is a pilot CAVI under DL 129/2017 whose recognition remains valid. -/
def recognised (meetsRequirements pilotCAVI : Bool) : Bool := meetsRequirements || pilotCAVI

/-- Over 50 recipients needs both justification and authorisation. -/
theorem art25_over_50_needs_both (n : Nat) (h : 50 < n) (j a : Bool) :
    mayOperate n j a = (j && a) := by
  cases j <;> cases a <;> simp [mayOperate] <;> omega

/-! ## Art. 32 — evaluation -/

/-- Source: Portaria 415/2023 [corpo] art. 32 n.º 4 (vigor 1900-01-01). External evaluation due `t` years after
the start of the MAVI: at t = 3, then every five years (8, 13, …). -/
def evaluationDue (yearsSinceStart : Nat) : Bool :=
  3 ≤ yearsSinceStart && (yearsSinceStart - 3) % 5 == 0

theorem art32_schedule :
    (List.range 20).filter evaluationDue = [3, 8, 13, 18] := by decide

/-! ## Art. 33 — accumulation -/

/-- Source: Portaria 415/2023 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Accumulation with the third-person
allowance, dependency supplement or other social-action support, except for the activities of art. 5 n.º 1 a). -/
def cashAccumulable (art5n1aActivity : Bool) : Bool := !art5n1aActivity

/-- Source: Portaria 415/2023 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Social responses of n.º 2. -/
inductive SocialResponse
  | CACI | RAI | SAD | CAARPD | residential
  deriving DecidableEq, Repr

/-- Source: Portaria 415/2023 [corpo] art. 33 n.º 2 a)–e) (vigor 1900-01-01). Accumulation with a social response:
a)–d) when activities and service periods are not duplicated; a residential response only during the six-month
transition after opting for personal assistance. -/
def responseAccumulable (r : SocialResponse) (noDuplication : Bool) (monthsSinceOption : Nat) : Bool :=
  match r with
  | .residential => noDuplication && monthsSinceOption ≤ 6
  | _ => noDuplication

theorem art33_residential_transition_ends (m : Nat) (h : 6 < m) (nd : Bool) :
    responseAccumulable .residential nd m = false := by
  simp [responseAccumulable]; intro; omega

/-! ## Art. 37 — managing entity -/

/-- Source: Portaria 415/2023 [corpo] art. 37 a)–h) (vigor 1900-01-01). Facts about the managing entity. -/
structure Entity where
  registeredIncludingRCBE : Bool
  taxAndSocialSecurityRegular : Bool
  euRestitutionsRegular : Bool
  organisedAccountsIfRequired : Bool
  /-- highest stake (milli-percent) held in the last three years, by itself, spouse, or 1st-degree ascendants or
  descendants, in an entity with irregular EU-fund restitutions -/
  maxStakeIrregularEntityLast3y : Rate
  salaryArrears : Bool
  inInsolvency : Bool
  convictedLabourViolation : Bool

/-- Source: Portaria 415/2023 [corpo] art. 37 a)–h) (vigor 1900-01-01). All requirements are cumulative; e) bars a
stake above 50 %. -/
def entityEligible (e : Entity) : Bool :=
  e.registeredIncludingRCBE && e.taxAndSocialSecurityRegular && e.euRestitutionsRegular &&
  e.organisedAccountsIfRequired && decide (e.maxStakeIrregularEntityLast3y ≤ 50000) &&
  !e.salaryArrears && !e.inInsolvency && !e.convictedLabourViolation

/-- A stake of exactly 50 % does not disqualify; anything above does. -/
theorem art37_stake_boundary (e : Entity) :
    (e.maxStakeIrregularEntityLast3y > 50000 → entityEligible e = false) := by
  intro h
  have h' : ¬ (e.maxStakeIrregularEntityLast3y ≤ 50000) := by unfold Rate at *; omega
  simp [entityEligible, h']

end Law.Acts.Portaria_415_2023.P007
