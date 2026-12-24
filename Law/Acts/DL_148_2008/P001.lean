import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 148/2008 (medicamentos veterinários), batch 001

## Articles formalized
Chapter II (autorização de introdução no mercado, AIM): art. 4 (conditions to introduce a product), art. 8
(dispensation of tests, generics, protection periods), art. 10 and 11 (validation, 10 and 210 days, suspensions),
art. 14 (restrictions, annual reappraisal), art. 15 and 16 (validity, lapse, renewal), art. 17 (holder's duties with
numeric deadlines), art. 18 (technical director), art. 19 (laboratory control), art. 22 (variations, tacit approval),
art. 26 (transfer of holder), art. 27 (urgent safety measures), art. 30 (reference/involved member state deadlines),
art. 31 (suspension and notification). Chapter III (fabrico): art. 36 (manufacturing authorisation, qualified person),
art. 38 (holder's obligations, retention), art. 39 (decision deadlines), art. 41 (raw materials).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos e contados nos termos do disposto no artigo 279.º
  do Código Civil» (DL 148/2008 [decreto] art. 122 n.º 4, vigor 2009-10-29). In this batch only
  art. 31 n.º 3 («primeiro dia útil seguinte») says otherwise, and it takes a working-day calendar
  as a parameter: that of the law is the national one, `Law.Prazos.pt.biz`.
* The periods for an act that are computed from a date end on `ccEnd`: an end on a Sunday or a
  holiday moves to the first working day (CC art. 279 e)), and a Saturday counts as one. The 15
  days of art. 27 n.º 4 are two weeks (d)); counted to the letter, they end one day later. The
  60 days of art. 30 n.º 4 are a wait before the DGV may act, and do not move.
* A suspension (arts. 11 n.º 2 and 39 n.º 2) lasts until the answer, at most 120 or 90 days. The
  period to decide grows by those days, and only its new end moves. For art. 39 n.º 2 this is a
  reading. To the letter («mantendo-se a suspensão durante aquele período») the suspension lasts the
  whole period fixed for the answer: with 90 days fixed and an answer on day 10, 90 days and not 10.
  A notice in advance (arts. 14 n.º 2, 16 n.º 2 and 17 n.º 1 g)) is counted back from its date and
  does not move.
* Periods in years are compared on `Date.key` (`y*10000+m*100+d`), so "three years after 29
  February" is never an invalid date.
* An act "no prazo de N dias" is in time up to the last day given by `ccEnd`, and the silence of the
  DGV has its effect only after that day. Only the wait of art. 30 n.º 4 is counted in elapsed days:
  strictly more than 60.
* "Pelo menos" / "no mínimo" is at least; "de seis meses" (art. 4 n.º 5) is read as a minimum interval.
* Art. 10: n.º 2 (invalid if the dossier does not comply) and n.º 3 (deemed valid when no request within 10 days) can
  both speak when the DGV stays silent about a defective dossier. `validityA` lets n.º 3 prevail, `validityB` lets
  n.º 2 prevail; `validity_readings_differ_iff` gives the exact case. Read as a drafting overlap, not a finding:
  n.º 3 is the more specific deeming rule, so `validityA` is the main reading.
* Art. 11 n.º 2: the "limite máximo de 120 dias" is read per request for additional elements; art. 39 n.º 2 uses
  the same per-request pattern with 90. The alternative (120 days in total) is `decisionDeadlineTotalCap`;
  `cap_readings_differ` gives a case. A late answer is treated as no answer (n.º 3: refusal).
* Art. 8 n.º 13: each extension to another food species made within 5 years (at most 5) adds one year; the cap of
  13 years is applied always (it can only bind from the fourth extension on, `three_extensions_stay_below_cap`).
  Art. 8 n.º 1 c): the text speaks of the generic; the 10 years of established use are checked without also requiring
  the product to be a generic of an authorised reference.
* Art. 15 n.º 1: the validity ends on the fifth anniversary (the day itself is outside). Art. 16 n.º 8: an additional
  renewal is five more years from that end, and no additional renewal means no end date.
* Art. 36 n.º 8 to 10: "formação equivalente" (three-year route) is read as requiring the experience of n.º 10;
  the tiers of n.º 10 a) and b) (five- and six-year university training) cannot be reached by the three-year
  route, and holders with four years or more already qualify under n.º 8 (`three_year_route_needs_24_months`,
  `long_training_qualifies_without_experience`). Whether n.º 10 a)/b) was meant for another situation is left open.
* Art. 38 n.º 1 g): "até ao final do 1.º ano subsequente ao termo do prazo de validade" is read as one year after
  the expiry date.
* Judgment facts (health grounds, exceptional circumstances, "adequado") are `Bool` inputs. Facts defined by other
  articles or annexes (annexes of Regulamento (CEE) n.º 2377/90, art. 13 grounds, art. 37) are `Bool` inputs.

## Findings
None. Art. 16 n.º 7 repeats art. 19 n.º 7 word for word ("as análises referidas nos números anteriores"), but art. 16
has no analyses: a drafting slip, not a rule that can be modelled, so it is left out.

## Left out
Art. 4 n.º 2 beyond the need for authorisation; art. 8 n.os 3, 4, 5, 10, 15 (procedural statements or permissions
without a condition to compute); art. 10 n.º 4 and 5, art. 11 n.º 4 (internal routing, register); art. 14 n.º 3;
art. 17 n.º 1 a), b), d), e), f), n.º 2, n.º 4 ("imediatamente", content duties); art. 18 n.º 2 and n.º 3 (content of
duties); art. 19 n.os 1 to 4, 8 and 10 (powers without conditions); art. 22 n.º 2 and 3 (reference to Community
rules); art. 26 n.º 5; art. 27 n.º 3 and 5 (a means of communication); art. 30 n.os 6 to 8; art. 31 n.º 1; art. 36
n.os 5 to 7; art. 38 n.º 1 a), b), d), e), f), i), j), l), m); art. 41 n.º 1 second part and n.os 2, 6.
-/

namespace Law.Acts.DL_148_2008.P001

open Law
open Law.Prazos (ccEnd ccOpen pt roll roll_ge roll_mono)

/-! ## Art. 4: conditions to introduce a veterinary medicine -/

/-- Facts about an AIM application. Annex membership refers to Regulamento (CEE) n.º 2377/90. -/
structure AimApplication where
  dgvAuthorised : Bool
  foodProducing : Bool
  targetEquid : Bool
  substancesInAnnexesIToIII : Bool
  substancesAuthorisedForSpecies : Bool
  monthsSinceValidMrlRequest : Nat
  equidEssential : Bool
  equidDeclaredNotForConsumption : Bool
  safetyIntervalMonths : Nat
  containsAnnexIVSubstance : Bool
  diseaseInApprovedRcmv : Bool
  authorisedEquidProductExists : Bool
  applicantInEEA : Bool

/-- Source: DL 148/2008 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Introduction on the national market depends on the DGV director-general's authorisation. -/
def authorisedByDgv (a : AimApplication) : Prop := a.dgvAuthorised = true

/-- Source: DL 148/2008 [decreto] art. 4 n.º 4 (vigor 1900-01-01). For food-producing animals whose substance is not yet authorised for the species, the AIM application may be filed only six months after a valid MRL request. -/
def mrlWaitRespected (a : AimApplication) : Prop :=
  a.foodProducing = true → a.substancesAuthorisedForSpecies = false → 6 ≤ a.monthsSinceValidMrlRequest

/-- Source: DL 148/2008 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Equid derogation base: essential substance, animal declared not for human consumption, safety interval of at least six months. -/
def equidDerogationBase (a : AimApplication) : Prop :=
  a.targetEquid = true ∧ a.equidEssential = true ∧ a.equidDeclaredNotForConsumption = true ∧
    6 ≤ a.safetyIntervalMonths

/-- Source: DL 148/2008 [decreto] art. 4 n.º 6 (vigor 1900-01-01). The derogation excludes annex IV substances and diseases of the approved RCMV when an authorised equid product exists. -/
def equidDerogationApplies (a : AimApplication) : Prop :=
  equidDerogationBase a ∧ a.containsAnnexIVSubstance = false ∧
    ¬(a.diseaseInApprovedRcmv = true ∧ a.authorisedEquidProductExists = true)

/-- Source: DL 148/2008 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Food-producing animals: only substances of annexes I, II or III, unless the equid derogation applies. -/
def substancesAllowed (a : AimApplication) : Prop :=
  a.foodProducing = true → a.substancesInAnnexesIToIII = true ∨ equidDerogationApplies a

/-- Source: DL 148/2008 [decreto] art. 4 n.º 7 (vigor 1900-01-01). The AIM may be granted only to applicants established in the EEA. -/
def applicantEligible (a : AimApplication) : Prop := a.applicantInEEA = true

/-- Source: DL 148/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01). All Article 4 conditions together; variations also need the director-general's authorisation and belong to the initial AIM. -/
def aimAdmissible (a : AimApplication) : Prop :=
  authorisedByDgv a ∧ substancesAllowed a ∧ mrlWaitRespected a ∧ applicantEligible a

theorem annexIV_blocks_derogation (a : AimApplication) (h : a.containsAnnexIVSubstance = true) :
    ¬ equidDerogationApplies a := by
  intro ⟨_, h2, _⟩; simp [h] at h2

theorem derogation_needs_equid (a : AimApplication) (h : equidDerogationApplies a) :
    a.targetEquid = true := h.1.1

/-- A food-producing non-equid product is admissible only with all substances in annexes I to III. -/
theorem non_equid_food_needs_annexes (a : AimApplication) (hf : a.foodProducing = true)
    (hne : a.targetEquid = false) (h : aimAdmissible a) : a.substancesInAnnexesIToIII = true := by
  have := h.2.1 hf
  rcases this with h1 | ⟨⟨h2, _⟩, _⟩
  · exact h1
  · simp [hne] at h2

theorem non_eea_never_admissible (a : AimApplication) (h : a.applicantInEEA = false) :
    ¬ aimAdmissible a := by
  intro ⟨_, _, _, h4⟩; simp [applicantEligible, h] at h4

/-! ## Art. 8: dispensation of tests, generics, protection periods -/

/-- A pharmaceutical form; `id` identifies the form, the flags are the facts art. 8 n.º 2 b) uses. -/
structure Form where
  id : Nat
  oral : Bool
  immediateRelease : Bool
  deriving DecidableEq

/-- Source: DL 148/2008 [decreto] art. 8 n.º 2 b) (vigor 1900-01-01). Different oral immediate-release forms count as one pharmaceutical form. -/
def sameForm (a b : Form) : Bool :=
  a == b || (a.oral && a.immediateRelease && b.oral && b.immediateRelease)

/-- Source: DL 148/2008 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Salts, esters, isomers etc. are one active substance unless they differ significantly in safety or efficacy. -/
def sameActiveSubstance (isSaltEsterIsomerEtc differsSignificantly : Bool) : Bool :=
  isSaltEsterIsomerEtc && !differsSignificantly

/-- The applicant's claim to be dispensed from safety, residue, pre-clinical and clinical tests. -/
structure DispensationClaim where
  genericOfReference : Bool
  referenceYearsAuthorisedInPortugal : Nat
  referenceYearsAuthorisedElsewhereInEU : Nat
  countryIndicated : Bool
  activeSubstanceYearsWellEstablished : Nat
  efficacyRecognisedSafetyAcceptable : Bool
  adequateBibliographyProvided : Bool

/-- Source: DL 148/2008 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Tests are not required for a generic of a reference authorised at least 8 years (Portugal, or another member state with the country indicated), or for substances in well-established use for at least 10 years with bibliography. -/
def testsDispensed (c : DispensationClaim) : Prop :=
  (c.genericOfReference = true ∧ 8 ≤ c.referenceYearsAuthorisedInPortugal) ∨
  (c.genericOfReference = true ∧ 8 ≤ c.referenceYearsAuthorisedElsewhereInEU ∧ c.countryIndicated = true) ∨
  (10 ≤ c.activeSubstanceYearsWellEstablished ∧ c.efficacyRecognisedSafetyAcceptable = true ∧
    c.adequateBibliographyProvided = true)

/-- Changes of the product relative to its reference (n.º 7). -/
structure ChangesFromReference where
  activeSubstance : Bool
  therapeuticIndications : Bool
  dose : Bool
  pharmaceuticalForm : Bool
  routeOfAdministration : Bool

def ChangesFromReference.any (c : ChangesFromReference) : Bool :=
  c.activeSubstance || c.therapeuticIndications || c.dose || c.pharmaceuticalForm || c.routeOfAdministration

/-- Source: DL 148/2008 [decreto] art. 8 n.º 7 (vigor 1900-01-01). Appropriate tests are required if the product is not a generic, bioequivalence cannot be shown by bioavailability studies, or it changes substance, indications, dose, form or route. -/
def testsRequiredForDifference (isGeneric bioequivalenceShown : Bool) (c : ChangesFromReference) : Prop :=
  isGeneric = false ∨ bioequivalenceShown = false ∨ c.any = true

/-- Source: DL 148/2008 [decreto] art. 8 n.º 6 (vigor 1900-01-01). A new association of known substances needs its own safety, residue, pre-clinical and clinical tests; only references per substance are dispensed. -/
def combinationNeedsOwnTests (substancesAlreadyAuthorised neverCombinedTherapeutically : Bool) : Prop :=
  substancesAlreadyAuthorised = true ∧ neverCombinedTherapeutically = true

/-- Source: DL 148/2008 [decreto] art. 8 n.º 9 (vigor 1900-01-01). A similar biological product that fails the generic definition (materials or process differences) needs the appropriate pre-clinical and clinical tests. -/
def biologicalNeedsOwnTests (similarBiological meetsGenericDefinition : Bool) : Prop :=
  similarBiological = true ∧ meetsGenericDefinition = false

/-- Source: DL 148/2008 [decreto] art. 8 n.º 14 (vigor 1900-01-01). For immunological products, certain target-species field tests may be omitted in exceptional circumstances if they cannot be done for justified reasons. -/
def fieldTestsMayBeOmitted (immunological exceptional cannotBeDoneJustified : Bool) : Prop :=
  immunological = true ∧ exceptional = true ∧ cannotBeDoneJustified = true

/-- Source: DL 148/2008 [decreto] art. 8 n.º 8 (vigor 1900-01-01). Third parties may not rely on new residue studies and clinical trials made for a further food species during three years after the authorisation. -/
def thirdPartyMayRelyOnNewStudies (newStudiesForFurtherFoodSpecies : Bool) (yearsSinceGrant : Nat) : Prop :=
  newStudiesForFurtherFoodSpecies = true → 3 ≤ yearsSinceGrant

/-- Source: DL 148/2008 [decreto] art. 8 n.os 11 e 12 (vigor 1900-01-01). Base period before which a generic may be marketed: 10 years after the reference's first authorisation, 13 for fish, bees or species designated by the Commission. -/
def baseProtectionYears (fishBeesOrDesignated : Bool) : Nat := if fishBeesOrDesignated then 13 else 10

/-- Source: DL 148/2008 [decreto] art. 8 n.º 13 (vigor 1900-01-01). For a new active substance for food species, each extension to another food species within 5 years of the first AIM adds one year, capped at 13, if the holder also applied for the MRLs. -/
def protectionYears (fishBeesOrDesignated newActiveSubstanceForFoodSpecies holderAppliedForMrl : Bool)
    (yearsOfExtensionsAfterFirstAim : List Nat) : Nat :=
  if newActiveSubstanceForFoodSpecies && holderAppliedForMrl then
    min 13 (baseProtectionYears fishBeesOrDesignated + (yearsOfExtensionsAfterFirstAim.filter (· ≤ 5)).length)
  else baseProtectionYears fishBeesOrDesignated

/-- Source: DL 148/2008 [decreto] art. 8 n.º 11 (vigor 1900-01-01). A generic may be marketed only once the protection period has run from the reference's initial authorisation. -/
def genericMayBeMarketed (period yearsSinceReferenceAuthorisation : Nat) : Prop :=
  period ≤ yearsSinceReferenceAuthorisation

theorem protection_le_13 (f n h : Bool) (l : List Nat) : protectionYears f n h l ≤ 13 := by
  unfold protectionYears baseProtectionYears
  cases f <;> cases n <;> cases h <;> simp <;> omega

theorem protection_ge_base (f n h : Bool) (l : List Nat) :
    baseProtectionYears f ≤ protectionYears f n h l := by
  unfold protectionYears baseProtectionYears
  cases f <;> cases n <;> cases h <;> simp <;> omega

theorem three_extensions_stay_below_cap : protectionYears false true true [1, 2, 3] = 13 := by decide

theorem fourth_extension_adds_nothing :
    protectionYears false true true [1, 2, 3, 4] = protectionYears false true true [1, 2, 3] := by decide

theorem extension_after_five_years_ignored :
    protectionYears false true true [1, 6] = 11 := by decide

theorem fish_period_never_extended (n h : Bool) (l : List Nat) :
    protectionYears true n h l = 13 := by
  have h1 := protection_le_13 true n h l
  have h2 := protection_ge_base true n h l
  simp [baseProtectionYears] at h2 ⊢; omega

/-! ## Art. 10: validation of the application -/

inductive Validity | valid | invalid | pending
  deriving DecidableEq, Repr

structure Validation where
  requirementsMet : Bool
  clarificationRequested : Bool
  clarificationPeriodExpired : Bool
  /-- Day numbers (`Date.toDays`) of the receipt and of the check. -/
  received : Nat
  today : Nat

/-- The 10 days of the DGV are over.

Source: DL 148/2008 [decreto] art. 10 n.os 1 e 3 (vigor 1900-01-01); DL 148/2008 [decreto] art. 122
n.º 4 (vigor 2009-10-29). -/
def Validation.periodOver (v : Validation) : Bool := decide (ccEnd pt v.received 10 < v.today)

/-- Source: DL 148/2008 [decreto] art. 10 n.os 1 a 3 (vigor 1900-01-01). Main reading: the DGV checks within 10 days; after a request for elements the file is valid once complete and invalid once the fixed period lapses; after 10 days without request it is deemed valid. -/
def validityA (v : Validation) : Validity :=
  if v.clarificationRequested then
    (if v.requirementsMet then .valid else if v.clarificationPeriodExpired then .invalid else .pending)
  else if v.periodOver then .valid else .pending

/-- Source: DL 148/2008 [decreto] art. 10 n.os 1 a 3 (vigor 1900-01-01). Alternative reading: a non-compliant file is invalid even if the DGV stayed silent for 10 days. -/
def validityB (v : Validation) : Validity :=
  if v.clarificationRequested then
    (if v.requirementsMet then .valid else if v.clarificationPeriodExpired then .invalid else .pending)
  else if v.periodOver then (if v.requirementsMet then .valid else .invalid) else .pending

theorem validity_readings_differ_iff (v : Validation) :
    validityA v ≠ validityB v ↔
      v.clarificationRequested = false ∧ v.periodOver = true ∧ v.requirementsMet = false := by
  unfold validityA validityB
  cases v.clarificationRequested <;> cases v.requirementsMet <;>
    cases v.clarificationPeriodExpired <;> cases v.periodOver <;> simp

/-- Received on 5 March 2026: the tenth day is Sunday the 15th, so on Monday the 16th the DGV may
still ask for elements. -/
example :
    let v (d : Date) : Validation := ⟨true, false, false, Date.toDays ⟨2026, 3, 5⟩, d.toDays⟩
    validityA (v ⟨2026, 3, 16⟩) = .pending ∧ validityA (v ⟨2026, 3, 17⟩) = .valid := by
  decide +kernel

/-! ## Art. 11: decision deadline and suspensions -/

/-- A request by the DGV for additional elements: the day it was made, the period fixed and the day
of the answer (`Date.toDays`). -/
structure InfoRequest where
  requested : Nat
  fixedDays : Nat
  answered : Option Nat

/-- The answer period actually allowed: the fixed period, but at most `maxDays`. -/
def InfoRequest.allowed (maxDays : Nat) (r : InfoRequest) : Nat := min r.fixedDays maxDays

/-- Whether the applicant answered by the end of the period fixed, which moves off a Sunday or a
holiday.

Source: DL 148/2008 [decreto] art. 11 n.º 2 (vigor 1900-01-01); DL 148/2008 [decreto] art. 39
n.º 2 (vigor 2009-10-29); DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def InfoRequest.answeredInTime (maxDays : Nat) (r : InfoRequest) : Bool :=
  r.answered.any fun d => decide (d ≤ ccEnd pt r.requested (r.allowed maxDays))

/-- Days of suspension: from the request to the answer, at most `maxDays`. Without an answer there
is no period left to extend, because the application is refused. -/
def InfoRequest.suspended (maxDays : Nat) (r : InfoRequest) : Nat :=
  match r.answered with
  | some d => min (d - r.requested) maxDays
  | none => 0

/-- Total days of suspension. -/
def totalSuspended (maxDays : Nat) (rs : List InfoRequest) : Nat :=
  (rs.map (InfoRequest.suspended maxDays)).sum

theorem totalSuspended_le (maxDays : Nat) (rs : List InfoRequest) :
    totalSuspended maxDays rs ≤ maxDays * rs.length := by
  induction rs with
  | nil => simp [totalSuspended]
  | cons r t ih =>
    have h1 : r.suspended maxDays ≤ maxDays := by
      unfold InfoRequest.suspended
      split <;> omega
    simp only [totalSuspended, List.map_cons, List.sum_cons, List.length_cons,
      Nat.mul_succ] at ih ⊢
    omega

/-- Some request went unanswered within its period. -/
def anyUnanswered (maxDays : Nat) (rs : List InfoRequest) : Bool :=
  rs.any (fun r => !r.answeredInTime maxDays)

/-- Source: DL 148/2008 [decreto] art. 11 n.º 3 (vigor 1900-01-01). With no answer to a request for elements, the AIM application is refused. -/
def aimRefusedForNoAnswer (rs : List InfoRequest) : Bool := anyUnanswered 120 rs

/-- Last day for the DGV to decide: 210 days from the receipt of a valid application, plus the days
of suspension for each request for elements.

Source: DL 148/2008 [decreto] art. 11 n.os 1 e 2 (vigor 1900-01-01); DL 148/2008 [decreto] art. 122
n.º 4 (vigor 2009-10-29). -/
def decisionDeadline (received : Nat) (rs : List InfoRequest) : Nat :=
  roll (ccOpen pt) (received + 210 + totalSuspended 120 rs)

/-- Source: DL 148/2008 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Alternative reading: the 120-day
maximum applies to all suspensions together. -/
def decisionDeadlineTotalCap (received : Nat) (rs : List InfoRequest) : Nat :=
  roll (ccOpen pt) (received + 210 + min 120 (totalSuspended 120 rs))

theorem decision_deadline_ge_210 (received : Nat) (rs : List InfoRequest) :
    received + 210 ≤ decisionDeadline received rs := by
  have := roll_ge (ccOpen pt) (received + 210 + totalSuspended 120 rs)
  unfold decisionDeadline
  omega

theorem deadline_bound (received : Nat) (rs : List InfoRequest) :
    decisionDeadline received rs ≤ roll (ccOpen pt) (received + 210 + 120 * rs.length) :=
  roll_mono _ (Nat.add_le_add_left (totalSuspended_le 120 rs) _)

/-- Valid application of 2 March 2026 and two requests, each answered after 100 days: the
per-request reading suspends for 200 days, the total-cap reading for 120. -/
theorem cap_readings_differ :
    let d := Date.toDays
    let rs := [InfoRequest.mk (d ⟨2026, 3, 16⟩) 100 (some (d ⟨2026, 6, 24⟩)),
      InfoRequest.mk (d ⟨2026, 7, 1⟩) 100 (some (d ⟨2026, 10, 9⟩))]
    aimRefusedForNoAnswer rs = false ∧
      Date.ofDays (decisionDeadline (d ⟨2026, 3, 2⟩) rs) = ⟨2027, 4, 16⟩ ∧
      Date.ofDays (decisionDeadlineTotalCap (d ⟨2026, 3, 2⟩) rs) = ⟨2027, 1, 26⟩ := by
  decide +kernel

/-! ## Art. 14: authorisation with restrictions -/

inductive Restriction | labelling | officialControl | marker | timeLimitedWithConditions
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Restrictions need public or animal health grounds; a time limit with conditions also needs exceptional circumstances and prior consultation of the applicant. -/
def restrictionPermitted (r : Restriction) (healthGrounds exceptionalCircumstances applicantConsulted : Bool) : Prop :=
  healthGrounds = true ∧
    (r = .timeLimitedWithConditions → exceptionalCircumstances = true ∧ applicantConsulted = true)

/-- Source: DL 148/2008 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The holder's reappraisal request must be filed at the latest 90 days before the term fixed in the decision. -/
def reappraisalRequestOnTime (term request : Date) : Prop := request.toDays + 90 ≤ term.toDays

/-- Source: DL 148/2008 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A restricted AIM is maintained only if the annual reappraisal was requested on time and carried out. -/
def restrictedAimMaintained (term request : Date) (annualReappraisalDone : Bool) : Prop :=
  reappraisalRequestOnTime term request ∧ annualReappraisalDone = true

theorem reappraisal_before_term (term request : Date) (h : reappraisalRequestOnTime term request) :
    request.toDays < term.toDays := by
  unfold reappraisalRequestOnTime at h; omega

/-! ## Art. 15 and 16: validity, lapse and renewal -/

/-- `n` years after `d`, as a `Date.key`. -/
def plusYears (d : Date) (n : Nat) : Nat := d.key + n * 10000

/-- Source: DL 148/2008 [decreto] art. 15 n.º 1 (vigor 1900-01-01). An AIM is valid for five years from the grant. -/
def initialTermEnd (grant : Date) : Nat := plusYears grant 5

/-- Source: DL 148/2008 [decreto] art. 15 n.º 2 (vigor 1900-01-01). A product with an annex III substance may be authorised only for the period of the provisional MRL. -/
def withinProvisionalMrl (containsAnnexIIISubstance : Bool) (authorisedUntil mrlEnd : Date) : Prop :=
  containsAnnexIIISubstance = true → authorisedUntil ≤ mrlEnd

/-- The date from which the three-year lapse periods run: the later of `base` and the last transfer of holder. -/
def countingStart (base : Date) (lastTransfer : Option Date) : Date :=
  match lastTransfer with
  | some t => if base < t then t else base
  | none => base

/-- Source: DL 148/2008 [decreto] art. 15 n.os 3 a), 4 e 5 (vigor 1900-01-01). Lapse if the product is not marketed within three years of the grant (counted again from a transfer); an exceptional extension by the director-general prevents lapse. -/
def lapsesNeverMarketed (grant today : Date) (lastTransfer : Option Date) (everMarketed extended : Bool) : Prop :=
  extended = false ∧ everMarketed = false ∧ plusYears (countingStart grant lastTransfer) 3 ≤ today.key

/-- Source: DL 148/2008 [decreto] art. 15 n.os 3 b), 4 e 5 (vigor 1900-01-01). Lapse if the authorised, marketed product is off the market for three consecutive years (counted again from a transfer). -/
def lapsesOffMarket (offMarketSince today : Date) (lastTransfer : Option Date) (extended : Bool) : Prop :=
  extended = false ∧ plusYears (countingStart offMarketSince lastTransfer) 3 ≤ today.key

theorem countingStart_ge (b : Date) (t : Option Date) : b.key ≤ (countingStart b t).key := by
  cases t with
  | none => simp [countingStart]
  | some t =>
    by_cases hlt : b < t
    · have : b.key < t.key := hlt
      simp only [countingStart, hlt, if_true]
      omega
    · simp [countingStart, hlt]

theorem transfer_postpones_lapse (grant today : Date) (t : Option Date) (m e : Bool)
    (h : lapsesNeverMarketed grant today t m e) : lapsesNeverMarketed grant today none m e := by
  obtain ⟨h1, h2, h3⟩ := h
  refine ⟨h1, h2, ?_⟩
  have := countingStart_ge grant t
  unfold plusYears at h3 ⊢
  simp only [countingStart] at *
  omega

/-- Source: DL 148/2008 [decreto] art. 16 n.º 2 (vigor 2009-10-29). A renewal request must be filed at least 180 days before the end of validity. -/
def renewalFiledOnTime (expiry filed : Date) : Prop := filed.toDays + 180 ≤ expiry.toDays

/-- Source: DL 148/2008 [decreto] art. 16 n.os 3 e 4 (vigor 2009-10-29). Renewal file: consolidated list, updated drafts, periodic safety report, updated documentation when applicable, fee receipt; and no changes to the AIM terms. -/
def renewalFileComplete (consolidatedList updatedDrafts safetyReport : Bool)
    (updatedDocumentationNeeded updatedDocumentationProvided : Bool) (feeReceipt includesChanges : Bool) : Prop :=
  consolidatedList = true ∧ updatedDrafts = true ∧ safetyReport = true ∧
    (updatedDocumentationNeeded = true → updatedDocumentationProvided = true) ∧
    feeReceipt = true ∧ includesChanges = false

/-- Source: DL 148/2008 [decreto] art. 16 n.º 6 (vigor 2009-10-29). Failing to file on time, or a refusal, makes the AIM lapse and be revoked at the end of its term. -/
def aimLapsesAtTermEnd (filedOnTime refused : Bool) : Prop := filedOnTime = false ∨ refused = true

/-- Source: DL 148/2008 [decreto] art. 16 n.º 8 (vigor 2009-10-29). Once renewed, the AIM is valid without limit unless the director-general orders one additional five-year renewal; the result is the end as a `Date.key`, `none` meaning unlimited. -/
def termEndAfterRenewal (grant : Date) (additionalRenewal : Bool) : Option Nat :=
  if additionalRenewal then some (plusYears grant 10) else none

theorem additional_renewal_extends_initial_term (grant : Date) :
    ∃ e, termEndAfterRenewal grant true = some e ∧ initialTermEnd grant < e :=
  ⟨plusYears grant 10, by simp [termEndAfterRenewal], by unfold initialTermEnd plusYears; omega⟩

theorem renewal_deadline_before_expiry (expiry filed : Date) (h : renewalFiledOnTime expiry filed) :
    filed.toDays < expiry.toDays := by
  unfold renewalFiledOnTime at h; omega

/-! ## Art. 17: holder's obligations with numeric conditions -/

/-- A change to the AIM terms prompted by an amendment of the annexes of Regulamento (CEE) n.º
2377/90 is requested within 60 days of its publication.

Source: DL 148/2008 [decreto] art. 17 n.º 1 c) (vigor 1900-01-01);
DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def alterationRequestOnTime (publication request : Date) : Prop :=
  request.toDays ≤ ccEnd pt publication.toDays 60

/-- Source: DL 148/2008 [decreto] art. 17 n.º 1 g) (vigor 1900-01-01). Suspension of marketing must be notified at least 60 days ahead, except for justified exceptional circumstances. -/
def suspensionNoticeOnTime (notice suspension : Date) (exceptionalJustified : Bool) : Prop :=
  exceptionalJustified = true ∨ notice.toDays + 60 ≤ suspension.toDays

/-- Source: DL 148/2008 [decreto] art. 17 n.º 3 a) (vigor 1900-01-01). Every batch of an immunological product needs an OBPR (or OCABR) certificate before marketing. -/
def batchMayBeMarketed (immunological hasCertificate : Bool) : Prop :=
  immunological = true → hasCertificate = true

/-- Source: DL 148/2008 [decreto] art. 17 n.º 3 c) (vigor 1900-01-01). Representative samples of each batch of an immunological product are kept at least until the end of its shelf life. -/
def representativeSamplesKept (shelfLifeEnd keptUntil : Date) : Prop := shelfLifeEnd ≤ keptUntil

/-! ## Art. 18: technical director -/

/-- Facts about the veterinarian a holder or applicant has in service. -/
structure TechnicalDirector where
  isVeterinarian : Bool
  permanentAndContinuous : Bool

/-- Source: DL 148/2008 [decreto] art. 18 n.º 1 (vigor 1900-01-01). An applicant or holder must have a veterinarian in permanent and continuous service as technical director. -/
def directorRequirementMet : Option TechnicalDirector → Prop
  | some d => d.isVeterinarian = true ∧ d.permanentAndContinuous = true
  | none => False

/-- An interruption or change of director is notified to the DGV, by the director and by the
holder, within 30 days of its knowledge or occurrence.

Source: DL 148/2008 [decreto] art. 18 n.º 4 (vigor 1900-01-01);
DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def directorChangeNotified (known directorNotified holderNotified : Date) : Prop :=
  directorNotified.toDays ≤ ccEnd pt known.toDays 30 ∧
    holderNotified.toDays ≤ ccEnd pt known.toDays 30

/-- Known on 6 March 2026: the 30th day is Easter Sunday, 5 April, and the notices of Monday 6 are
in time. -/
theorem director_change_after_easter :
    directorChangeNotified ⟨2026, 3, 6⟩ ⟨2026, 4, 6⟩ ⟨2026, 4, 6⟩ ∧
      ¬ directorChangeNotified ⟨2026, 3, 6⟩ ⟨2026, 4, 7⟩ ⟨2026, 4, 6⟩ := by
  unfold directorChangeNotified
  decide +kernel

/-! ## Art. 19: laboratory control of immunological products -/

/-- The LOCMVI concludes its analyses within 60 days of receiving the samples (day numbers,
`Date.toDays`), unless the Commission is informed that more time is needed.

Source: DL 148/2008 [decreto] art. 19 n.º 7 (vigor 2009-10-29);
DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def analysesOnTime (receivedDay doneDay : Nat) (commissionToldLongerNeeded : Bool) : Prop :=
  commissionToldLongerNeeded = true ∨ doneDay ≤ ccEnd pt receivedDay 60

/-- Source: DL 148/2008 [decreto] art. 19 n.os 5 e 6 (vigor 2009-10-29). The list of LOCMVI tests may be reduced only by agreement of all member states involved; for centrally authorised products also after a favourable Agency opinion. -/
def testListMayBeReduced (centralised allStatesAgree agencyFavourable : Bool) : Prop :=
  allStatesAgree = true ∧ (centralised = true → agencyFavourable = true)

theorem centralised_reduction_needs_agency (a g : Bool) (h : testListMayBeReduced true a g) : g = true :=
  h.2 rfl

/-! ## Art. 22: variations -/

inductive TacitOutcome | tacitlyApproved | pending | refused
  deriving DecidableEq, Repr

/-- A label or leaflet change unrelated to the RCMV is tacitly approved if the DGV, within 30 days
of the request, neither asks for further elements nor expressly refuses with reasons.

Source: DL 148/2008 [decreto] art. 22 n.º 4 (vigor 2009-10-29); DL 148/2008 [decreto] art. 122 n.º 4
(vigor 2009-10-29). -/
def labelChangeOutcome (requested today : Nat) (furtherElementsRequested expressRefusal : Bool) :
    TacitOutcome :=
  if expressRefusal then .refused
  else if furtherElementsRequested then .pending
  else if ccEnd pt requested 30 < today then .tacitlyApproved else .pending

/-- Request of 13 March 2026: the 30th day is Sunday, 12 April, and the DGV may still act on
Monday. -/
example :
    labelChangeOutcome (Date.toDays ⟨2026, 3, 13⟩) (Date.toDays ⟨2026, 4, 13⟩) false false =
      .pending ∧
    labelChangeOutcome (Date.toDays ⟨2026, 3, 13⟩) (Date.toDays ⟨2026, 4, 14⟩) false false =
      .tacitlyApproved := by
  decide +kernel

/-- Source: DL 148/2008 [decreto] art. 22 n.os 1 e 5 (vigor 2009-10-29). A variation needs the GAMV's opinion, except label changes of n.º 4 and minor type IA changes, unless the director-general asks for it. -/
def gamvOpinionRequired (isLabelChange isMinorTypeIA directorGeneralAsks : Bool) : Prop :=
  (isLabelChange = false ∧ isMinorTypeIA = false) ∨ directorGeneralAsks = true

theorem exempt_changes_need_opinion_only_if_asked (l i d : Bool) (h : l = true ∨ i = true) :
    gamvOpinionRequired l i d ↔ d = true := by
  unfold gamvOpinionRequired
  rcases h with h | h <;> simp [h]

theorem tacit_approval_only_after_30_days (s d : Nat) (r e : Bool)
    (h : labelChangeOutcome s d r e = .tacitlyApproved) :
    s + 30 < d ∧ r = false ∧ e = false := by
  have fim : s + 30 ≤ ccEnd pt s 30 := roll_ge _ _
  unfold labelChangeOutcome at h
  cases e <;> cases r <;> simp at h ⊢
  omega

/-! ## Art. 26: transfer of holder -/

structure TransferRequest where
  filedByHolder : Bool
  productAndAimNumber : Bool
  partiesIdentified : Bool
  proposedDate : Bool
  fileAvailableToTransferee : Bool
  draftsForTransferee : Bool
  feesPaid : Bool
  transfereeQualified : Bool
  technicalDirectorDocument : Bool
  scientificDepartmentDocument : Bool
  signedByBothParties : Bool
  transfersRequested : Nat
  transfereeInEEA : Bool

/-- Source: DL 148/2008 [decreto] art. 26 n.os 2 e 3 (vigor 1900-01-01). The request is filed by the holder with all nine elements, and documents c), d), g) and i) are signed by both parties. -/
def requestConforming (r : TransferRequest) : Prop :=
  r.filedByHolder = true ∧ r.productAndAimNumber = true ∧ r.partiesIdentified = true ∧ r.proposedDate = true ∧
  r.fileAvailableToTransferee = true ∧ r.draftsForTransferee = true ∧ r.feesPaid = true ∧
  r.transfereeQualified = true ∧ r.technicalDirectorDocument = true ∧ r.scientificDepartmentDocument = true ∧
  r.signedByBothParties = true

/-- Source: DL 148/2008 [decreto] art. 26 n.º 4 (vigor 1900-01-01). One transfer per request; the transfer is refused if the request does not conform or the transferee is not established in the EEA. -/
def transferRefused (r : TransferRequest) : Prop :=
  r.transfersRequested ≠ 1 ∨ ¬ requestConforming r ∨ r.transfereeInEEA = false

/-- The director-general decides within 60 days of a valid request.

Source: DL 148/2008 [decreto] art. 26 n.º 1 (vigor 1900-01-01);
DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def transferDecisionOnTime (validRequest decision : Date) : Prop :=
  decision.toDays ≤ ccEnd pt validRequest.toDays 60

theorem non_eea_transferee_refused (r : TransferRequest) (h : r.transfereeInEEA = false) : transferRefused r :=
  Or.inr (Or.inr h)

/-! ## Art. 27: urgent safety measures -/

/-- Source: DL 148/2008 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The DGV can prevent or shape urgent measures only within 24 hours of the communication and before the holder implements them. -/
def dgvMayIntervene (hoursSinceCommunication : Nat) (implemented : Bool) : Prop :=
  hoursSinceCommunication ≤ 24 ∧ implemented = false

/-- The variation request is filed within 15 days of the start of implementing the urgent measures.

Source: DL 148/2008 [decreto] art. 27 n.º 4 (vigor 1900-01-01);
DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29). -/
def urgentVariationFiledOnTime (implementationStart filed : Date) : Prop :=
  filed.toDays ≤ ccEnd pt implementationStart.toDays 15

theorem immediate_implementation_closes_window (h : Nat) : ¬ dgvMayIntervene h true := by
  simp [dgvMayIntervene]

/-! ## Art. 30: reference and involved member states -/

inductive Procedure | mutualRecognition | decentralised
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 30 n.º 1 (vigor 1900-01-01). The DGV is reference member state if it granted the first AIM and the applicant so indicates, or if the applicant asks under the decentralised procedure. -/
def dgvIsReferenceState (firstAimGrantedByDgv applicantIndicated requestedUnderDecentralised : Bool) : Prop :=
  (firstAimGrantedByDgv = true ∧ applicantIndicated = true) ∨ requestedUnderDecentralised = true

/-- Source: DL 148/2008 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Days the reference state has for the assessment report: 90 (mutual recognition) or 120 (decentralised). -/
def reportDays : Procedure → Nat
  | .mutualRecognition => 90
  | .decentralised => 120

/-- The reference state closes the procedure if the involved states approve within 90 days of the
notifications; `lastApproval` is the day of the last one.

Source: DL 148/2008 [decreto] art. 30 n.º 2 c) (vigor 1900-01-01); DL 148/2008 [decreto] art. 122
n.º 4 (vigor 2009-10-29). -/
def procedureClosedByApproval (allInvolvedApproved : Bool) (notified lastApproval : Nat) : Prop :=
  allInvolvedApproved = true ∧ lastApproval ≤ ccEnd pt notified 90

/-- As an involved state the DGV approves the report within 90 days of receipt, and decides within
30 days once agreement is reported.

Source: DL 148/2008 [decreto] art. 30 n.º 3 (vigor 1900-01-01); DL 148/2008 [decreto] art. 122 n.º 4
(vigor 2009-10-29). -/
def involvedStateOnTime (reportReceived approved agreementReported decided : Nat) : Prop :=
  approved ≤ ccEnd pt reportReceived 90 ∧ decided ≤ ccEnd pt agreementReported 30

/-- Source: DL 148/2008 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Without agreement and more than 60 days after the divergence was referred to the Coordination Group, the DGV may grant the AIM at the applicant's request if it approved the documents. -/
def mayGrantWithoutAgreement (daysSinceReferral : Nat) (applicantRequests documentsApproved : Bool) : Prop :=
  60 < daysSinceReferral ∧ applicantRequests = true ∧ documentsApproved = true

/-- Worst-case days until the reference state closes the procedure on approval: report, then 90 days. -/
theorem reference_state_closure_bound :
    reportDays .mutualRecognition + 90 = 180 ∧ reportDays .decentralised + 90 = 210 := by decide

theorem decentralised_report_longer : reportDays .mutualRecognition < reportDays .decentralised := by decide

/-! ## Art. 31: suspension -/

/-- `n` is the first working day after `decision` (days counted as `Date.toDays`). -/
def IsNextWorkingDay (isWorkingDay : Nat → Bool) (decision n : Nat) : Prop :=
  decision < n ∧ isWorkingDay n = true ∧ ∀ m, decision < m → m < n → isWorkingDay m = false

/-- Source: DL 148/2008 [decreto] art. 31 n.º 3 (vigor 1900-01-01). The precautionary suspension must be notified at the latest by the end of the first working day after the decision. -/
def suspensionNotifiedOnTime (isWorkingDay : Nat → Bool) (decision notified : Nat) : Prop :=
  ∀ n, IsNextWorkingDay isWorkingDay decision n → notified ≤ n

/-- Source: DL 148/2008 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Public or animal health grounds allow referral to the Agency; a precautionary suspension also needs a case where urgent action is necessary. -/
def precautionarySuspensionPermitted (healthGrounds urgentActionNecessary : Bool) : Prop :=
  healthGrounds = true ∧ urgentActionNecessary = true

theorem next_working_day_unique (w : Nat → Bool) (d n n' : Nat)
    (h : IsNextWorkingDay w d n) (h' : IsNextWorkingDay w d n') : n = n' := by
  obtain ⟨a1, a2, a3⟩ := h
  obtain ⟨b1, b2, b3⟩ := h'
  rcases Nat.lt_trichotomy n n' with hl | he | hg
  · have := b3 n a1 hl; simp [a2] at this
  · exact he
  · have := a3 n' b1 hg; simp [b2] at this

/-! ## Art. 36: manufacturing authorisation -/

inductive Operation
  | totalManufacture | partialManufacture | preparation | dividing | repackaging | presentation | other
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 36 n.º 1 (vigor 2009-10-29). Manufacture (total or partial), division, packaging and presentation need the director-general's authorisation. -/
def Operation.needsAuthorisationByDefault : Operation → Bool
  | .other => false
  | _ => true

/-- Source: DL 148/2008 [decreto] art. 36 n.º 2 (vigor 2009-10-29). Pharmacies are exempt for preparation, division, repackaging and presentation done by pharmacists to dispense medicinal preparations. -/
def manufacturingAuthorisationNeeded (op : Operation) (inPharmacyByPharmacistToDispense : Bool) : Bool :=
  op.needsAuthorisationByDefault &&
    !(inPharmacyByPharmacistToDispense &&
      (op == .preparation || op == .dividing || op == .repackaging || op == .presentation))

theorem manufacture_never_exempt (p : Bool) :
    manufacturingAuthorisationNeeded .totalManufacture p = true ∧
    manufacturingAuthorisationNeeded .partialManufacture p = true := by
  cases p <;> decide

/-- Facts for the application of n.º 3. -/
structure ManufacturingApplication where
  identification : Bool
  seatOrResidence : Bool
  taxNumber : Bool
  seatInOtherMemberState : Bool
  directorWithQualifications : Bool
  directorAcceptanceAndCv : Bool
  establishmentLocation : Bool
  plansAndDescription : Bool
  licenceCopy : Bool
  feeProof : Bool

/-- Source: DL 148/2008 [decreto] art. 36 n.º 3 (vigor 2009-10-29). The application contains all items a) to i); the tax number is not needed if the seat is in another member state. -/
def applicationComplete (a : ManufacturingApplication) : Prop :=
  a.identification = true ∧ a.seatOrResidence = true ∧ (a.taxNumber = true ∨ a.seatInOtherMemberState = true) ∧
  a.directorWithQualifications = true ∧ a.directorAcceptanceAndCv = true ∧ a.establishmentLocation = true ∧
  a.plansAndDescription = true ∧ a.licenceCopy = true ∧ a.feeProof = true

/-- Source: DL 148/2008 [decreto] art. 36 n.º 4 (vigor 2009-10-29). The authorisation covers only the sites, products and forms in the application. -/
def coveredByAuthorisation (sites products forms : List Nat) (site product form : Nat) : Prop :=
  site ∈ sites ∧ product ∈ products ∧ form ∈ forms

/-- Facts about the person qualified under n.º 8 (director técnico). -/
structure Qualification where
  universityYears : Nat
  inListedField : Bool
  coversListedSubjects : Bool
  equivalentDiplomas : Bool
  experienceMonths : Nat
  inServiceAtDirective81_851 : Bool

/-- Source: DL 148/2008 [decreto] art. 36 n.º 10 (vigor 2009-10-29). Required experience for the equivalent training: two years in an authorised factory, or one year with five years of university training, six months with six. -/
def requiredExperienceMonths (universityYears : Nat) : Nat :=
  if 6 ≤ universityYears then 6 else if 5 ≤ universityYears then 12 else 24

/-- Source: DL 148/2008 [decreto] art. 36 n.os 8, 9 e 11 (vigor 2009-10-29). Qualified person: listed field and subjects, with four years of training, or three years if the diplomas are equivalent and the n.º 10 experience is met; people in service at the start of Directive 81/851/CEE are exempt. -/
def qualifiedPerson (q : Qualification) : Prop :=
  q.inServiceAtDirective81_851 = true ∨
  (q.inListedField = true ∧ q.coversListedSubjects = true ∧
    (4 ≤ q.universityYears ∨
      (3 ≤ q.universityYears ∧ q.equivalentDiplomas = true ∧
        requiredExperienceMonths q.universityYears ≤ q.experienceMonths)))

theorem three_year_route_needs_24_months (y : Nat) (h : y < 4) : requiredExperienceMonths y = 24 := by
  unfold requiredExperienceMonths; split <;> try omega
  split <;> omega

theorem long_training_qualifies_without_experience (q : Qualification) (h4 : 4 ≤ q.universityYears)
    (hf : q.inListedField = true) (hs : q.coversListedSubjects = true) : qualifiedPerson q :=
  Or.inr ⟨hf, hs, Or.inl h4⟩

/-! ## Art. 38: obligations of the manufacturing holder -/

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 g) (vigor 1900-01-01). Samples of every batch are kept until one year after the batch's expiry date. -/
def batchSampleRetentionEnd (expiry : Date) : Nat := plusYears expiry 1

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 h) (vigor 1900-01-01). Raw-material samples, except solvents, gases and water, are kept for the same period unless other conditions are set under n.º 2. -/
def rawMaterialSampleRequired (solventGasOrWater : Bool) (otherConditionsSet : Bool) : Prop :=
  solventGasOrWater = false ∧ otherConditionsSet = false

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 n) (vigor 1900-01-01). Transaction records are kept for five years and hold date, name, quantity, recipient, batch and expiry, and AIM number. -/
structure TransactionRecord where
  date : Bool
  productName : Bool
  quantity : Bool
  recipientNameAndAddress : Bool
  batchAndExpiry : Bool
  aimNumber : Bool

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 n) (vigor 1900-01-01). A transaction record is complete when all six items are present. -/
def TransactionRecord.complete (r : TransactionRecord) : Prop :=
  r.date = true ∧ r.productName = true ∧ r.quantity = true ∧ r.recipientNameAndAddress = true ∧
  r.batchAndExpiry = true ∧ r.aimNumber = true

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 n) (vigor 1900-01-01). The retention end of a transaction record, five years after the transaction. -/
def recordRetentionEnd (transaction : Date) : Nat := plusYears transaction 5

/-- Source: DL 148/2008 [decreto] art. 38 n.º 1 c) (vigor 1900-01-01). Products and forms may be supplied only if authorised, and only to wholesalers and other authorised entities. -/
def supplyAllowed (productAndFormAuthorised recipientWholesalerOrAuthorised : Bool) : Prop :=
  productAndFormAuthorised = true ∧ recipientWholesalerOrAuthorised = true

theorem sample_retention_after_expiry (e : Date) : e.key < batchSampleRetentionEnd e := by
  unfold batchSampleRetentionEnd plusYears; omega

theorem records_outlast_samples (d : Date) : batchSampleRetentionEnd d < recordRetentionEnd d := by
  unfold batchSampleRetentionEnd recordRetentionEnd plusYears; omega

/-! ## Art. 39: decision and deadlines for the manufacturing authorisation -/

/-- Last day for the DGV to decide: 90 days from the receipt of a valid application, plus the days
of suspension while the applicant supplies elements.

Source: DL 148/2008 [decreto] art. 39 n.os 1 e 2 (vigor 2009-10-29); DL 148/2008 [decreto] art. 122
n.º 4 (vigor 2009-10-29). -/
def manufacturingDecisionDeadline (received : Nat) (rs : List InfoRequest) : Nat :=
  roll (ccOpen pt) (received + 90 + totalSuspended 90 rs)

/-- Source: DL 148/2008 [decreto] art. 39 n.º 3 (vigor 2009-10-29). The application is deemed refused if a request goes unanswered in time or the requirements are not met. -/
def manufacturingDeemedRefused (rs : List InfoRequest) (requirementsMet : Bool) : Bool :=
  anyUnanswered 90 rs || !requirementsMet

/-- Source: DL 148/2008 [decreto] art. 39 n.º 4 (vigor 2009-10-29). Days to decide on an alteration
of the authorisation: 30, extendable in exceptional cases up to 90. -/
def alterationDays (extendedTo : Option Nat) : Nat :=
  match extendedTo with
  | none => 30
  | some n => max 30 (min n 90)

/-- An alteration is presumed authorised once the period has run without any contrary communication.

Source: DL 148/2008 [decreto] art. 39 n.º 4 (vigor 2009-10-29); DL 148/2008 [decreto] art. 122 n.º 4
(vigor 2009-10-29). -/
def alterationPresumedAuthorised (extendedTo : Option Nat) (requested today : Nat)
    (contraryCommunicated : Bool) : Prop :=
  contraryCommunicated = false ∧ ccEnd pt requested (alterationDays extendedTo) < today

theorem alteration_days_bounds (e : Option Nat) :
    30 ≤ alterationDays e ∧ alterationDays e ≤ 90 := by
  unfold alterationDays; split <;> omega

theorem manufacturing_deadline_bound (received : Nat) (rs : List InfoRequest) :
    manufacturingDecisionDeadline received rs ≤
      roll (ccOpen pt) (received + 90 + 90 * rs.length) :=
  roll_mono _ (Nat.add_le_add_left (totalSuspended_le 90 rs) _)

/-! ## Art. 41: raw materials -/

/-- Source: DL 148/2008 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Raw materials for veterinary medicines may be handed over only to entities authorised to manufacture or prepare them. -/
def rawMaterialTransferAllowed (recipientAuthorisedToManufactureOrPrepare : Bool) : Prop :=
  recipientAuthorisedToManufactureOrPrepare = true

/-- Properties listed in n.º 4. -/
structure SensitiveProperties where
  anabolic : Bool
  antiInfective : Bool
  antiparasitic : Bool
  antiInflammatory : Bool
  hormonal : Bool
  psychotropic : Bool

def SensitiveProperties.any (p : SensitiveProperties) : Bool :=
  p.anabolic || p.antiInfective || p.antiparasitic || p.antiInflammatory || p.hormonal || p.psychotropic

/-- Source: DL 148/2008 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Holding raw materials with anabolic, anti-infective, antiparasitic, anti-inflammatory, hormonal or psychotropic properties for industrial or commercial purposes, usable as veterinary medicines, needs the director-general's authorisation. -/
def possessionNeedsAuthorisation (p : SensitiveProperties) (industrialOrCommercial usableAsVetMedicine : Bool) : Prop :=
  p.any = true ∧ industrialOrCommercial = true ∧ usableAsVetMedicine = true

/-- Source: DL 148/2008 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Possession of raw materials destined to the manufacture of veterinary medicines needs authorisation whatever their properties. -/
def possessionOfDestinedMaterialNeedsAuthorisation (destinedToManufacture : Bool) : Prop :=
  destinedToManufacture = true

/-- Source: DL 148/2008 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Authorised holders of the n.º 4 substances keep chronological records of production, acquisition, transfer and use for at least five years. -/
def recordsKeptLongEnough (yearsKept : Nat) : Prop := 5 ≤ yearsKept

/-- Source: DL 148/2008 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Manufacture of active substances as raw materials includes import and the division, packaging, repackaging and relabelling steps before incorporation. -/
def countsAsActiveSubstanceManufacture (totalOrPartialManufacture import_ dividingOrPackagingBeforeIncorporation : Bool) : Prop :=
  totalOrPartialManufacture = true ∨ import_ = true ∨ dividingOrPackagingBeforeIncorporation = true

/-- The n.º 4 rule reaches material not destined to manufacture, which the n.º 1 rule does not. -/
theorem n4_reaches_beyond_n1 :
    ∃ p, possessionNeedsAuthorisation p true true ∧ ¬ possessionOfDestinedMaterialNeedsAuthorisation false :=
  ⟨⟨true, false, false, false, false, false⟩, by simp [possessionNeedsAuthorisation, SensitiveProperties.any],
    by simp [possessionOfDestinedMaterialNeedsAuthorisation]⟩

end Law.Acts.DL_148_2008.P001
