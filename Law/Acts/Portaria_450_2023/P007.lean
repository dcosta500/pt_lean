import Law.Common

/-!
# Portaria 450/2023 — residential care homes for children and young people (casas de acolhimento), batch 007

## Articles formalized (all [corpo])
4 (who may be placed: age bands < 18 / < 21 / up to 25; sibling non-separation unless a court decides otherwise),
6 (residential units: preferred ceiling of 15; duties b)–c) yield to a contrary court decision),
9 (autonomy units: at most 7 young people, each aged 15 or more, with an autonomy project),
10-A (120-day deadline to regulate the therapeutic units),
21 (24 h, every day, immediate admission),
24 (contents of the individual file; retention until two years after the measure ends),
30 (council of 30, six proposals per district centre, 60-day designation deadline, meeting frequencies),
34 (evaluation of each home at least every two years),
38 (monthly study grant: covered costs, top-up only over other grants, duration = cycle + 1 school year).

## Modelling choices and readings
* Ages are whole years (`Nat`). Art. 4 n.º 2 "até aos 25 anos" is ambiguous: main reading = age < 25 (until the
  25th birthday); the inclusive reading (age ≤ 25) is also encoded and `upTo25_readings_differ` shows they part
  only at age 25.
* Art. 4 n.º 2, third branch (education / training up to 25) is read literally: it does not require that the
  intervention began before 18 (the text defers to the LPCJP, which is not read here).
* Art. 6 n.º 1 "preferencialmente, até 15": a soft target, encoded as a Bool `withinPreferredSize`, not a hard cap.
* Art. 21: compliance = 24 hours open, every day of the year, and admission delay 0 (in hours, an input).
* Art. 24 n.º 2 / art. 34 n.º 2: "anos" counted as calendar anniversaries (`addYears`; 29 February not normalised).
* Art. 30 n.º 4: 60 consecutive days from the publication date (DR 2023-12-22, as shown by the DB header);
  whether the publication day itself counts is not stated: we add 60 days to the publication date (2024-02-20).
* Art. 30 n.º 6 "pelo menos, uma vez por quadrimestre": the year is split in three quadrimesters; compliance needs
  ≥ 1 council meeting in each, hence ≥ 3 a year (`council_min_three_per_year`).
* Art. 38: all amounts are monthly cents. "propina", equipment, transport and (if needed) housing are summed; under
  n.º 2 the grant covers only what other grants (DGES social action or complementary) do not, floored at 0.
  "com aproveitamento" is a Bool input; n.º 3 (technical-professional education) applies the same rule.
  Duration (n.º 4) = years of the cycle being attended + 1 school year.

## Notes (not findings)
* Art. 10-A was added by Portaria 197/2025 (DB `amended_by` note, in force 2025-04-22). Its n.º 2 counts 120 days
  "sobre a entrada em vigor da presente portaria". Read in the consolidated Portaria 450/2023, whose art. 40 puts
  entry into force on the day after publication (2023-12-23), the deadline is 2024-04-21, a year before the article
  itself existed (`deadline10A_literal_before_article`). The evident intent is the amending portaria (deadline
  2025-08-20). This is a consolidation artefact of "presente portaria" carried over from the amending act, so it is
  recorded as a note; both readings are encoded.
* Art. 30 n.º 3 "cindo NUTS" is a typo for "cinco" (DB text kept as is). Six proposals per district centre against
  30 seats: the number of district centres is not in this batch, so no comparison is made.
* Art. 9 (≥ 15, up to 7) sits inside art. 4: a 15–17-year-old in an autonomy unit is within the < 18 band
  (`autonomy_age_in_band`), and 7 < 15 (`autonomy_smaller_than_residential`).
* Art. 4 n.º 2: for a young person in education or training, the "< 21 with continuation request" branch adds
  nothing (`educ_branch_subsumes_21`).

## Findings
None.

## Left out
Art. 6 n.º 2 and n.º 3 a), d), e), f) and art. 34 n.º 3–4 (qualitative duties, no decidable condition beyond the
encoded court-decision exception); the substance of the LPCJP, DL 164/2019, Lei 58/2019 and DL 64/2007, which these
articles only cite; art. 30 n.º 1, 2, 5, 7 (creation, composition and presidency: organisational).
-/

namespace Law.Acts.Portaria_450_2023.P007

open Law

/-- Calendar-anniversary year addition (29 February is not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 4 — who may be placed -/

/-- Facts about a child or young person relevant to art. 4 n.º 2. -/
structure Youth where
  age : Nat
  /-- continuation of an intervention begun before 18 has been requested -/
  continuationRequested : Bool
  /-- an educational or vocational-training process is ongoing -/
  inEducationOrTraining : Bool
  deriving Repr

/-- Source: Portaria 450/2023 [corpo] art. 4 n.º 2 (vigor 2025-04-22). Age eligibility for placement: < 18; or < 21
with a continuation request; or up to 25 (read as < 25) while an education/training process lasts. -/
def ageEligible (y : Youth) : Bool :=
  y.age < 18 || (y.age < 21 && y.continuationRequested) || (y.age < 25 && y.inEducationOrTraining)

/-- Source: Portaria 450/2023 [corpo] art. 4 n.º 2 (vigor 2025-04-22). Alternative inclusive reading of
"até aos 25 anos" (age ≤ 25). -/
def ageEligibleInclusive (y : Youth) : Bool :=
  y.age < 18 || (y.age < 21 && y.continuationRequested) || (y.age ≤ 25 && y.inEducationOrTraining)

/-- The two readings of "até aos 25 anos" differ exactly for a 25-year-old in education or training. -/
theorem upTo25_readings_differ (y : Youth) :
    ageEligible y ≠ ageEligibleInclusive y ↔ (y.age = 25 ∧ y.inEducationOrTraining = true) := by
  cases y with
  | mk a c e =>
    simp only [ageEligible, ageEligibleInclusive]
    by_cases h25 : a = 25
    · subst h25; cases c <;> cases e <;> decide
    · have hd : decide (a < 25) = decide (a ≤ 25) := by
        apply decide_eq_decide.mpr; omega
      cases c <;> cases e <;> simp [hd, h25]

/-- For someone in education or training, the continuation-request branch adds nothing. -/
theorem educ_branch_subsumes_21 (y : Youth) (h : y.inEducationOrTraining = true) :
    ageEligible y = (y.age < 25) := by
  cases y with
  | mk a c e =>
    simp only at h; subst h
    simp only [ageEligible]
    cases c <;> simp <;> omega

/-- Nobody is eligible at 25 or older under the main reading. -/
theorem no_placement_from_25 (y : Youth) (h : 25 ≤ y.age) : ageEligible y = false := by
  cases y with
  | mk a c e =>
    simp only at h
    simp only [ageEligible, decide_eq_false (show ¬ a < 18 by omega), decide_eq_false (show ¬ a < 21 by omega),
      decide_eq_false (show ¬ a < 25 by omega), Bool.false_and, Bool.false_or]

/-- Source: Portaria 450/2023 [corpo] art. 4 n.º 3 (vigor 2025-04-22). Siblings, or children sharing table and
home, must be placed in the same home unless a court decides otherwise. -/
def siblingPlacementOk (siblingsOrCommunion sameHome courtDecidedOtherwise : Bool) : Bool :=
  !siblingsOrCommunion || sameHome || courtDecidedOtherwise

/-! ## Art. 6 — residential units -/

/-- Source: Portaria 450/2023 [corpo] art. 6 n.º 1 (vigor 2025-04-22). Preferred (soft) size of a residential
unit: up to 15 children or young people. -/
def withinPreferredSize (residents : Nat) : Bool := residents ≤ 15

/-- Source: Portaria 450/2023 [corpo] art. 6 n.º 3 b) c) (vigor 2025-04-22). The duties to preserve affective
relations (b) and to involve and train the family (c) apply unless a court has decided otherwise. -/
def familyDutiesApply (courtDecidedOtherwise : Bool) : Bool := !courtDecidedOtherwise

/-! ## Art. 9 — autonomy units -/

/-- Source: Portaria 450/2023 [corpo] art. 9 (vigor 2025-04-22). A young person may be in an autonomy unit if
aged 15 or more with an autonomisation project. -/
def autonomyMemberOk (age : Nat) (hasAutonomyProject : Bool) : Bool := 15 ≤ age && hasAutonomyProject

/-- Source: Portaria 450/2023 [corpo] art. 9 (vigor 2025-04-22). An autonomy unit is lawful when it holds at most
seven young people and each of them qualifies (pairs of age and project flag). -/
def autonomyUnitOk (members : List (Nat × Bool)) : Bool :=
  members.length ≤ 7 && members.all (fun m => autonomyMemberOk m.1 m.2)

theorem autonomy_smaller_than_residential (members : List (Nat × Bool)) (h : autonomyUnitOk members = true) :
    withinPreferredSize members.length = true := by
  simp only [autonomyUnitOk, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [withinPreferredSize, decide_eq_true_eq]
  omega

/-- A 15–17-year-old in an autonomy unit is inside the art. 4 n.º 2 under-18 band. -/
theorem autonomy_age_in_band (y : Youth) (p : Bool) (_h : autonomyMemberOk y.age p = true) (h18 : y.age < 18) :
    ageEligible y = true := by
  simp [ageEligible, h18]

/-! ## Art. 10-A — therapeutic units: regulation deadline -/

/-- Source: Portaria 450/2023 [corpo] art. 10-A n.º 2 (vigor 2025-04-22). Deadline to regulate the therapeutic
units: 120 days after the entry into force of "a presente portaria" (date as a parameter). -/
def deadline10A (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-- Source: Portaria 450/2023 [corpo] art. 40 (vigor 1900-01-01). Entry into force: the day after publication
(DR 2023-12-22), i.e. 2023-12-23. -/
def entryIntoForce450 : Date := Date.addDays ⟨2023, 12, 22⟩ 1

/-- Date from which art. 10-A is in force (DB vigor of the article, added by Portaria 197/2025). -/
def article10AInForce : Date := ⟨2025, 4, 22⟩

/-- Read literally against art. 40, the 120-day deadline (2024-04-21) expired before art. 10-A existed. -/
theorem deadline10A_literal_before_article :
    deadline10A entryIntoForce450 = ⟨2024, 4, 21⟩ ∧ deadline10A entryIntoForce450 < article10AInForce := by
  decide +kernel

/-- Intended reading (entry into force of the amending portaria): 2025-08-20. -/
theorem deadline10A_amending : deadline10A article10AInForce = ⟨2025, 8, 20⟩ := by decide +kernel

/-! ## Art. 21 — opening hours -/

/-- Source: Portaria 450/2023 [corpo] art. 21 (vigor 1900-01-01). Homes run 24 h a day, every day of the year,
and must admit at the very moment it is needed (admission delay 0). -/
def openingCompliant (hoursPerDay : Nat) (openEveryDay : Bool) (admissionDelayHours : Nat) : Bool :=
  hoursPerDay == 24 && openEveryDay && admissionDelayHours == 0

/-! ## Art. 24 — individual file -/

/-- Which items of art. 24 n.º 1 are present in a file, plus the facts that make conditional items due. -/
structure IndividualFile where
  personalData : Bool          -- a)
  emergencyContact : Bool      -- b)
  affectiveContacts : Bool     -- c)
  agreementOrDecision : Bool   -- d)
  socioFamilyReport : Bool     -- e)
  visitsRegime : Bool          -- f)
  healthData : Bool            -- g)
  schoolInfo : Bool            -- h)
  schoolApplicable : Bool      -- h) "quando aplicável"
  bankInfo : Bool              -- i)
  hasBankOrValuables : Bool    -- i) "sempre que existam"
  peculioDeed : Bool           -- j)
  hasLeft : Bool               -- j) "no momento da saída"
  deriving Repr

/-- Source: Portaria 450/2023 [corpo] art. 24 n.º 1 (vigor 2025-04-22). The file holds items a)–g) always,
h) when applicable, i) when there are accounts or valuables, j) once the young person has left. -/
def fileComplete (f : IndividualFile) : Bool :=
  f.personalData && f.emergencyContact && f.affectiveContacts && f.agreementOrDecision &&
  f.socioFamilyReport && f.visitsRegime && f.healthData &&
  (!f.schoolApplicable || f.schoolInfo) && (!f.hasBankOrValuables || f.bankInfo) &&
  (!f.hasLeft || f.peculioDeed)

/-- Source: Portaria 450/2023 [corpo] art. 24 n.º 2 (vigor 2025-04-22). The file must be kept until two years after
the measure ends: retention is required on any date up to that anniversary. -/
def mustRetain (measureEnded : Date) (today : Date) : Bool := today ≤ addYears measureEnded 2

/-! ## Art. 30 — council and assembly -/

/-- Source: Portaria 450/2023 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Council size and proposals per district
centre. -/
def councilSize : Nat := 30
/-- Source: Portaria 450/2023 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Each district centre proposes six. -/
def proposalsPerDistrictCentre : Nat := 6

/-- Source: Portaria 450/2023 [corpo] art. 30 n.º 3 (vigor 1900-01-01). The council is well composed when it has 30
members, each with a residential-care measure applied, and every one of the five NUTS is represented. -/
def councilComposed (memberHasMeasure : List Bool) (nutsRepresented : Fin 5 → Bool) : Bool :=
  memberHasMeasure.length == councilSize && memberHasMeasure.all id &&
  (List.finRange 5).all nutsRepresented

/-- Source: Portaria 450/2023 [corpo] art. 30 n.º 4 (vigor 1900-01-01). Councillors must be designated within 60
days of publication (DR 2023-12-22). -/
def designationDeadline : Date := Date.addDays ⟨2023, 12, 22⟩ 60

theorem designationDeadline_value : designationDeadline = ⟨2024, 2, 20⟩ := by decide +kernel

/-- Source: Portaria 450/2023 [corpo] art. 30 n.º 6 (vigor 1900-01-01). In a year, the assembly meets at least
once and the council at least once in each of the three quadrimesters. -/
def meetingsCompliant (assemblyMeetings : Nat) (councilPerQuadrimester : Fin 3 → Nat) : Bool :=
  1 ≤ assemblyMeetings && 1 ≤ councilPerQuadrimester 0 && 1 ≤ councilPerQuadrimester 1 &&
    1 ≤ councilPerQuadrimester 2

theorem council_min_three_per_year (a : Nat) (c : Fin 3 → Nat) (h : meetingsCompliant a c = true) :
    3 ≤ c 0 + c 1 + c 2 := by
  simp only [meetingsCompliant, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Art. 34 — evaluation -/

/-- Source: Portaria 450/2023 [corpo] art. 34 n.º 2 (vigor 2025-04-22). The ISS must evaluate each home at least
every two years: an evaluation is due by the second anniversary of the previous one. -/
def evaluationOverdue (lastEvaluation today : Date) : Bool := addYears lastEvaluation 2 < today

/-! ## Art. 38 — study grant -/

/-- Monthly costs (cents) relevant to art. 38 n.º 1. -/
structure StudyCosts where
  tuition : Cents
  equipment : Cents
  transport : Cents
  housing : Cents
  housingNeeded : Bool
  deriving Repr

/-- Source: Portaria 450/2023 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Costs the grant is meant to cover:
tuition, essential equipment, transport and, if needed, housing (subsistence stays with the home). -/
def coveredCosts (c : StudyCosts) : Cents :=
  c.tuition + c.equipment + c.transport + (if c.housingNeeded then c.housing else 0)

/-- Source: Portaria 450/2023 [corpo] art. 38 n.º 1-3 (vigor 1900-01-01). Monthly grant: due to a young person in
care attending higher (or, n.º 3, technical-professional) education with success; it covers only what other
grants do not (n.º 2), never negative. -/
def monthlyGrant (inCare attendsHigherOrTechPro withSuccess : Bool) (c : StudyCosts) (otherGrants : Cents) :
    Cents :=
  if inCare && attendsHigherOrTechPro && withSuccess then max 0 (coveredCosts c - otherGrants) else 0

/-- Source: Portaria 450/2023 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Duration of the grant in school years:
the cycle being attended plus one. -/
def grantDurationYears (cycleYears : Nat) : Nat := cycleYears + 1

/-- With nonnegative inputs the art. 38 grant plus other grants covers the listed costs, and the grant never
exceeds them. -/
theorem grant_tops_up (c : StudyCosts) (o : Cents) (ho : 0 ≤ o) :
    coveredCosts c ≤ monthlyGrant true true true c o + o ∧
    monthlyGrant true true true c o ≤ max 0 (coveredCosts c) := by
  simp only [monthlyGrant, Bool.and_self, ite_true]
  unfold Cents at *
  constructor <;> omega

/-- More other grants never increase the art. 38 grant. -/
theorem grant_antitone_other (a b s : Bool) (c : StudyCosts) (o₁ o₂ : Cents) (h : o₁ ≤ o₂) :
    monthlyGrant a b s c o₂ ≤ monthlyGrant a b s c o₁ := by
  unfold monthlyGrant
  unfold Cents at *
  split <;> omega

end Law.Acts.Portaria_450_2023.P007
