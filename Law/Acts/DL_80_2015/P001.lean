import Law.Common

/-!
# RJIGT (DL 80/2015): procedure rules of programmes and plans (arts. 29, 36-37, 44, 47-50, 58, 66, 72, 72-A, 72-B, 78, 81, 83, 85-86, 88-89, 91-92)

## Articles formalized
29 (suspension of un-updated plans, declaration, funding suspension), 36 n.º 2 (concertation meeting),
37 n.º 3 (public discussion), 44 n.os 4, 6, 47 n.º 3, 48 n.º 1-2, 49 n.os 3, 9-11, 50 n.os 1-2, 58 n.os 1, 3-4,
66 n.º 3, 72 (reclassification to urban land), 72-A (simplified reclassification), 72-B (housing reclassification),
78 n.os 1, 4, 81 n.os 2-3, 83 n.º 5, 85 n.º 1, 86 n.º 3, 88 n.º 2, 89 n.os 2-3, 7, 91 n.os 2-3, 92.

## Modelling choices and readings
* Periods in days are nominal calendar days: the last day is trigger + n (`Date.addDays`), with no suspension rule, except
  art. 29 n.º 2 where the statute says "dia útil" and a caller-supplied calendar `isBD` is used (holidays are not in the text).
  "Prazo de n dias" for the duration of a public discussion is a `Nat` number of days (the text does not say whether the
  first day counts).
* "Sob pena de não serem considerados" (arts. 47, 48, 49, 66, 78): an opinion issued after trigger + 20 days is not considered.
* "Sob pena de se considerar favorável" (arts. 49 n.º 11, 58 n.º 4): a binding CNT opinion not issued within 30 days of
  receipt of the request is deemed favourable; an opinion issued late is read as no longer displacing the deemed
  favourable one (`cntOutcome`).
* Art. 85 n.º 1 does not say from when the 15 days run; the trigger is a caller-supplied date (the end of the
  consultative committee's follow-up).
* Art. 72 n.º 12: "quatro anos a contar da data de publicação" uses `addYears`, which clamps 29 February.
* Art. 72 n.º 14 and 72-A n.º 7: lapse is automatic once the deadline has passed with the operations not carried out;
  the "total or partial" extent and the acquired urban titles are separate inputs/outputs, not decided.
* Art. 72-B n.os 2-3 exclusions are `Bool` inputs (the area falls in the excluded class); the lists of classes are not
  enumerated (the REN/RAN classes in n.º 3 are in other statutes).
* Judgment facts ("fundamentadas", "razões excecionais", "tenham formal e fundamentadamente discordado", "necessárias")
  are `Bool` inputs.
* Art. 72-B n.º 1 b): "pelo menos 700/1000" is `1000 * public ≥ 700 * total`.

## Findings
None. (Art. 72 n.º 10 says "a reclassificação a que se refere o número anterior" while n.º 9 is revoked; this is a dangling
reference left by the revocation, not a rule that can be tested.)

## Left out
Art. 29 n.º 2 publicity medium; art. 36 n.os 1, 3; art. 37 n.os 1, 2, 4; art. 44 n.os 1-3, 5; art. 47 n.os 1-2; art. 48 n.os 3-5;
art. 49 n.os 1-2, 4-8, 12 (composition, content of opinions); art. 50 n.os 3-5; art. 58 n.º 2; art. 66 n.os 1-2; art. 72 n.os 3, 5,
6, 7, 8, 9, 10, 11 (partly), 15, 16; art. 72-A n.os 2 b), 4-6, 9; art. 72-B n.os 4-5, 6, 8-10, 13-15, 17; art. 78 n.os 2-3;
art. 81 n.º 1, 4; art. 83 n.os 1-4, 6-8; art. 85 n.os 2-4; art. 86 n.os 4; art. 88 n.º 1; art. 89 n.os 1, 4-6;
art. 91 n.os 1, 4-6; art. 92 n.º 1 (completion).
-/

namespace Law.Acts.DL_80_2015.P001

open Law

/-! ## Helpers -/

/-- Date `k` years later; 29 February is clamped to the last day of the target February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- `a` is not after `b`. -/
def onOrBefore (a b : Date) : Bool := decide (a ≤ b)

/-- `a` is strictly before `b`. -/
def strictlyBefore (a b : Date) : Bool := decide (a < b)

/-- Last day of a period of `n` days counted from `trigger`. -/
def lastDay (trigger : Date) (n : Nat) : Date := trigger.addDays n

/-- Previous business day strictly before day number `d` (days since 0000-03-01), with a search budget. -/
def prevBDDay (isBD : Date → Bool) : Nat → Nat → Nat
  | 0, d => d
  | f + 1, d => if d = 0 then 0 else if isBD (Date.ofDays (d - 1)) then d - 1 else prevBDDay isBD f (d - 1)

/-- The `n`-th business day before day number `d`. -/
def nthBDBeforeDay (isBD : Date → Bool) (d : Nat) : Nat → Nat
  | 0 => d
  | n + 1 => prevBDDay isBD 4000 (nthBDBeforeDay isBD d n)

theorem prevBDDay_le (isBD : Date → Bool) (f d : Nat) : prevBDDay isBD f d ≤ d := by
  induction f generalizing d with
  | zero => simp [prevBDDay]
  | succ f ih =>
    simp only [prevBDDay]
    split
    · omega
    · split
      · omega
      · have := ih (d - 1); omega

/-- Counting business days backwards never moves forward in time. -/
theorem nthBDBeforeDay_le (isBD : Date → Bool) (d n : Nat) : nthBDBeforeDay isBD d n ≤ d := by
  induction n with
  | zero => simp [nthBDBeforeDay]
  | succ n ih =>
    simp only [nthBDBeforeDay]
    have := prevBDDay_le isBD 4000 (nthBDBeforeDay isBD d n)
    omega

/-- Generic "sob pena de não serem considerados": an opinion counts only if issued within `n` days of the request. -/
def opinionCounted (request issued : Date) (n : Nat) : Bool := onOrBefore issued (lastDay request n)

/-- Outcome of a binding opinion subject to deemed-favourable silence. -/
inductive Sense where
  | favourable
  | unfavourable
  deriving DecidableEq, Repr

/-- Binding opinion with a deadline of `n` days from receipt of the request: an opinion issued in time has the sense
given; otherwise, once the deadline has passed, it is deemed favourable; before that it is still pending. -/
def deemedOutcome (n : Nat) (received : Date) (issued : Option (Date × Sense)) (today : Date) : Option Sense :=
  match issued with
  | some (d, s) => if onOrBefore d (lastDay received n) then some s
                   else if strictlyBefore (lastDay received n) today then some .favourable else none
  | none => if strictlyBefore (lastDay received n) today then some .favourable else none

/-! ## Art. 29 -/

/-- Source: DL 80/2015 [corpo] art. 29 n.º 1 (vigor 2021-04-01). The plan norms that should have been altered are suspended
once the update deadline has passed without the update (art. 29 n.º 3: until the update takes place). -/
def planNormsSuspended (deadline : Date) (updatedOn : Option Date) (today : Date) : Bool :=
  strictlyBefore deadline today &&
    match updatedOn with
    | none => true
    | some u => strictlyBefore today u

/-- Source: DL 80/2015 [corpo] art. 29 n.º 1 (vigor 2021-04-01). In the area covered by suspended norms no act or operation
implying occupation, use or transformation of the soil may take place. -/
def landUseActPermitted (suspended : Bool) : Bool := !suspended

/-- Source: DL 80/2015 [corpo] art. 29 n.º 3 (vigor 2021-04-01). The suspension runs "desde o fim do prazo de atualização
até à atualização": it starts the day after the deadline and ends on the update date. -/
def suspensionStart (deadline : Date) : Date := deadline.addDays 1

/-- Source: DL 80/2015 [corpo] art. 29 n.º 2 (vigor 2021-04-01). The CCDR must issue the declaration identifying the
suspended norms on the day after the end of the update period. -/
def declarationDay (deadline : Date) : Date := deadline.addDays 1

/-- Source: DL 80/2015 [corpo] art. 29 n.º 2 (vigor 2021-04-01). The declaration must be published in the Diário da República
and on the collaborative platform within 10 days (of its issue). -/
def declarationPublicationLimit (declaration : Date) : Date := declaration.addDays 10

/-- Source: DL 80/2015 [corpo] art. 29 n.º 2 (vigor 2021-04-01). The câmara municipal must be heard at the latest on the 20th
business day before the end of the update period (day numbers; `isBD` is the business-day calendar). -/
def hearingLatestDay (isBD : Date → Bool) (deadline : Date) : Nat := nthBDBeforeDay isBD deadline.toDays 20

/-- Source: DL 80/2015 [corpo] art. 29 n.º 2 (vigor 2021-04-01). The hearing took place in time. -/
def hearingTimely (isBD : Date → Bool) (deadline hearing : Date) : Bool :=
  decide (hearing.toDays ≤ hearingLatestDay isBD deadline)

/-- Source: DL 80/2015 [corpo] art. 29 n.º 4 (vigor 2021-04-01). Lack of initiative, or delay attributable to the entity,
suspends its right to apply for Community and national funding, and contracts-programa are not concluded, until the update
process is concluded. -/
def fundingSuspended (noInitiative delayAttributable processConcluded : Bool) : Bool :=
  (noInitiative || delayAttributable) && !processConcluded

/-- Source: DL 80/2015 [corpo] art. 29 n.º 5 (vigor 2021-04-01). The entity has 15 days from the CCDR request to present
documents proving initiative and that the delay is not attributable to it. -/
def proofDocumentsDue (request : Date) : Date := request.addDays 15

/-- Source: DL 80/2015 [corpo] art. 29 n.º 6 (vigor 2021-04-01). If the documents were not presented (in time), the CCDR
communicates the suspension to the entities and to the funding bodies. -/
def suspensionMustBeCommunicated (request : Date) (documentsOn : Option Date) (today : Date) : Bool :=
  strictlyBefore (proofDocumentsDue request) today &&
    match documentsOn with
    | none => true
    | some d => strictlyBefore (proofDocumentsDue request) d

/-- The declaration is due after the update period ends, so the suspension (art. 29 n.º 3) starts the same day the CCDR
must issue the declaration: the declaration is declaratory, the suspension does not wait for it. -/
theorem declaration_same_day_as_suspension_start (deadline : Date) :
    declarationDay deadline = suspensionStart deadline := rfl

/-- If the hearing was timely it was before the end of the update period. -/
theorem hearingTimely_before_deadline (isBD : Date → Bool) (deadline hearing : Date)
    (h : hearingTimely isBD deadline hearing = true) : hearing.toDays ≤ deadline.toDays := by
  unfold hearingTimely hearingLatestDay at h
  have := nthBDBeforeDay_le isBD deadline.toDays 20
  have := of_decide_eq_true h
  omega

/-! ## Arts. 36 and 37 (national programme) -/

/-- Source: DL 80/2015 [corpo] art. 36 n.º 2 (vigor 1900-01-01). The Government must hold the concertation meeting within
20 days after the later of the two opinions (consultative committee, Comissão Nacional do Território). -/
def concertationMeetingDeadline (committeeOpinion cntOpinion : Date) : Date :=
  lastDay (if onOrBefore committeeOpinion cntOpinion then cntOpinion else committeeOpinion) 20

/-- Source: DL 80/2015 [corpo] art. 36 n.º 2 (vigor 1900-01-01). A meeting is owed only if some entity formally and
groundedly disagreed. -/
def concertationMeetingOwed (someEntityFormallyDisagreed : Bool) : Bool := someEntityFormallyDisagreed

/-- Source: DL 80/2015 [corpo] art. 37 n.º 3 (vigor 1900-01-01). The public-discussion period of the national programme is
announced at least 15 days ahead and lasts at least 30 days. -/
def nationalProgrammeDiscussionValid (noticeDays durationDays : Nat) : Bool :=
  decide (15 ≤ noticeDays) && decide (30 ≤ durationDays)

/-! ## Art. 44 (special programmes) -/

/-- Source: DL 80/2015 [corpo] art. 44 n.º 4 (vigor 1900-01-01). The management regulation must be approved by the
responsible entity within 30 days of publication of the programme. -/
def regulationApprovalDeadline (programmePublished : Date) : Date := programmePublished.addDays 30

/-- Source: DL 80/2015 [corpo] art. 44 n.º 4 (vigor 1900-01-01). The regulation is regular if it went through public
discussion and was approved in time. -/
def regulationRegular (publicDiscussionHeld : Bool) (programmePublished approved : Date) : Bool :=
  publicDiscussionHeld && onOrBefore approved (regulationApprovalDeadline programmePublished)

/-- Source: DL 80/2015 [corpo] art. 44 n.º 6 (vigor 1900-01-01). Norms of special programmes that classify or qualify the use of
soil are null. -/
def specialProgrammeNormValid (classifiesOrQualifiesSoil : Bool) : Bool := !classifiesOrQualifiesSoil

/-! ## Opinions with a 20-day period (arts. 47, 48, 49, 66, 78) -/

/-- Source: DL 80/2015 [corpo] art. 47 n.º 3 (vigor 1900-01-01). Opinions requested on the environmental assessment of a
programme are issued within 20 days, otherwise they are not considered. -/
def art47Counted (request issued : Date) : Bool := opinionCounted request issued 20

/-- Source: DL 80/2015 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Entities consulted on a sectoral programme have 20 days;
after that, they are deemed to have nothing to oppose. -/
def sectoralNothingToOppose (request : Date) (issued : Option Date) (today : Date) : Bool :=
  match issued with
  | some _ => false
  | none => strictlyBefore (lastDay request 20) today

/-- Source: DL 80/2015 [corpo] art. 48 n.º 2 (vigor 1900-01-01). Environmental-assessment opinions on a sectoral programme
are issued within 20 days, otherwise not considered. -/
def art48Counted (request issued : Date) : Bool := opinionCounted request issued 20

/-- Source: DL 80/2015 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Environmental-assessment opinions on a special programme are
issued within 20 days, otherwise not considered. -/
def art49Counted (request issued : Date) : Bool := opinionCounted request issued 20

/-- Source: DL 80/2015 [corpo] art. 66 n.º 3 (vigor 1900-01-01). Opinions requested under art. 66 (intermunicipal/municipal
programme or plan) are issued within 20 days, otherwise not considered. -/
def art66Counted (request issued : Date) : Bool := opinionCounted request issued 20

/-- Source: DL 80/2015 [corpo] art. 78 n.º 4 (vigor 1900-01-01). Opinions on the scope of the environmental assessment of
an urbanisation or detail plan are issued within 20 days, otherwise not considered. -/
def art78Counted (request issued : Date) : Bool := opinionCounted request issued 20

/-- Source: DL 80/2015 [corpo] art. 78 n.º 1 (vigor 1900-01-01). Urbanisation and detail plans need environmental assessment
only if determined likely to have significant environmental effects, or if they frame projects subject to impact or
incidence assessment. -/
def urbanPlanNeedsEnvAssessment (likelySignificantEffects framesAssessedProjects : Bool) : Bool :=
  likelySignificantEffects || framesAssessedProjects

/-! ## Art. 49 (special programmes: concertation) -/

/-- Source: DL 80/2015 [corpo] art. 49 n.º 9 (vigor 1900-01-01). The responsible entity must hold the concertation meeting
within 15 days of the committee opinion. -/
def art49MeetingDeadline (committeeOpinion : Date) : Date := lastDay committeeOpinion 15

/-- Source: DL 80/2015 [corpo] art. 49 n.º 9 (vigor 1900-01-01). The meeting is owed if some entity of the committee formally
and groundedly disagreed. -/
def art49MeetingOwed (someEntityFormallyDisagreed : Bool) : Bool := someEntityFormallyDisagreed

/-- Source: DL 80/2015 [corpo] art. 49 n.º 10 (vigor 1900-01-01). Without consensus the CCDR must submit the proposal to the
CNT, whose opinion binds the responsible entity. -/
def art49SubmitToCNT (consensusReached : Bool) : Bool := !consensusReached

/-- Source: DL 80/2015 [corpo] art. 49 n.º 11 (vigor 1900-01-01). The CNT opinion must be issued within 30 days of receipt
of the request, otherwise the proposal is deemed favourable. -/
def art49CntOutcome (received : Date) (issued : Option (Date × Sense)) (today : Date) : Option Sense :=
  deemedOutcome 30 received issued today

/-! ## Art. 50 -/

/-- Source: DL 80/2015 [corpo] art. 50 n.os 1-2 (vigor 1900-01-01). Public discussion of a sectoral or special programme is
announced 5 days ahead and lasts at least 20 days. -/
def programmeDiscussionValid (noticeDays durationDays : Nat) : Bool :=
  decide (5 ≤ noticeDays) && decide (20 ≤ durationDays)

/-! ## Art. 58 (regional programmes) -/

/-- Source: DL 80/2015 [corpo] art. 58 n.º 1 (vigor 1900-01-01). The CCDR holds the concertation meeting within 15 days of the
committee opinion. -/
def art58MeetingDeadline (committeeOpinion : Date) : Date := lastDay committeeOpinion 15

/-- Source: DL 80/2015 [corpo] art. 58 n.os 3-4 (vigor 1900-01-01). Without consensus the CCDR submits to the CNT (binding);
the CNT opinion is due within 30 days of receipt, otherwise it is deemed favourable. -/
def art58CntOutcome (consensusReached : Bool) (received : Date) (issued : Option (Date × Sense)) (today : Date) :
    Option Sense :=
  if consensusReached then none else deemedOutcome 30 received issued today

/-! ## Art. 72 (reclassification to urban land) -/

/-- Source: DL 80/2015 [corpo] art. 72 n.º 2 (vigor 2025-04-14). The reclassification deliberation must fix the charges of the
urbanisation operations, the execution deadline and the conditions of redistribution of benefits and charges. -/
def reclassificationDeliberationComplete (fixesCharges fixesDeadline fixesRedistribution : Bool) : Bool :=
  fixesCharges && fixesDeadline && fixesRedistribution

/-- Source: DL 80/2015 [corpo] art. 72 n.º 4 (vigor 2025-04-14). The deliberation must show the impact on infrastructures
with the charges of reinforcing and maintaining them (a), and the economic and financial viability (b). -/
def reclassificationPublicInterestShown (infrastructureImpactShown viabilityShown : Bool) : Bool :=
  infrastructureImpactShown && viabilityShown

/-- Source: DL 80/2015 [corpo] art. 72 n.º 12 (vigor 2025-04-14). The urbanisation works must be completed within four years
of the publication of the deliberation in the 2.ª série (before any extension). -/
def urbanisationWorksDeadline (published : Date) : Date := addYears published 4

/-- Source: DL 80/2015 [corpo] art. 72 n.º 13 (vigor 2025-04-14). The period may be extended once, by one year, for
exceptional, duly grounded reasons, and only if the operations have already begun. -/
def urbanisationExtensionAllowed (alreadyExtended exceptionalGrounded operationsBegun : Bool) : Bool :=
  !alreadyExtended && exceptionalGrounded && operationsBegun

/-- Source: DL 80/2015 [corpo] art. 72 n.º 13 (vigor 2025-04-14). The deadline after at most one extension. -/
def urbanisationEffectiveDeadline (published : Date) (extended : Bool) : Date :=
  addYears published (if extended then 5 else 4)

/-- Source: DL 80/2015 [corpo] art. 72 n.º 14 (vigor 2025-04-14). After the (extended) period, failure to carry out the planned
operations automatically lapses the urban classification, in whole or in part (acquired urban titles unaffected). -/
def urbanClassificationLapses (effectiveDeadline today : Date) (operationsCarriedOut : Bool) : Bool :=
  strictlyBefore effectiveDeadline today && !operationsCarriedOut

/-- Source: DL 80/2015 [corpo] art. 72 n.º 11 (vigor 2025-04-14). In the cases of n.os 5 and 6, the PDM adaptation update is
carried out only after the urbanisation operations of the detail plan have been executed. -/
def pdmAdaptationAllowed (detailPlanExecuted : Bool) : Bool := detailPlanExecuted

/-! ## Art. 72-A (simplified procedure) -/

/-- Source: DL 80/2015 [corpo] art. 72-A n.º 1 (vigor 1900-01-01). Simplified reclassification of rustic to urban land
(economic activities) is possible when the land is for industry, storage, logistics, support services or dry ports, and the
space is not in sensitive areas, REN or RAN. -/
def simplifiedReclassificationAllowed (industrialOrLogisticUse inSensitiveArea inREN inRAN : Bool) : Bool :=
  industrialOrLogisticUse && !inSensitiveArea && !inREN && !inRAN

/-- Source: DL 80/2015 [corpo] art. 72-A n.º 2 a) (vigor 1900-01-01). The single public consultation lasts at least 10 days. -/
def simplifiedConsultationValid (durationDays : Nat) : Bool := decide (10 ≤ durationDays)

/-- Source: DL 80/2015 [corpo] art. 72-A n.º 3 (vigor 1900-01-01). The procedural conference is convened together with the
sending of the draft for publication and must take place during the public consultation. -/
def simplifiedConferenceValid (convened sentForPublication consultationStart consultationEnd conference : Date) : Bool :=
  decide (convened = sentForPublication) && onOrBefore consultationStart conference && onOrBefore conference consultationEnd

/-- Source: DL 80/2015 [corpo] art. 72-A n.º 7 (vigor 1900-01-01). Five years from publication to carry out the operations,
else the urban classification lapses automatically. -/
def simplifiedDeadline (published : Date) (extended : Bool) : Date :=
  addYears published (if extended then 10 else 5)

/-- Source: DL 80/2015 [corpo] art. 72-A n.º 8 (vigor 1900-01-01). The period may be extended once for an equal period by the
municipal assembly; the extension is mandatory if the operations hold the necessary title. -/
def simplifiedExtensionGranted (alreadyExtended assemblyDeliberated operationsHaveTitle : Bool) : Bool :=
  !alreadyExtended && (assemblyDeliberated || operationsHaveTitle)

/-! ## Art. 72-B (housing reclassification) -/

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 1 b) (vigor 2025-04-14). At least 700/1000 of the above-ground construction area
is for public housing, affordable rent or controlled-cost housing. -/
def housingShareSufficient (qualifyingArea totalArea : Nat) : Bool := decide (700 * totalArea ≤ 1000 * qualifyingArea)

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 1 (vigor 2025-04-14). The five cumulative conditions of the housing
reclassification: contiguity (a), housing share (b), execution unit (c), infrastructure (d), compatibility with local housing
instruments where they exist (e, given as already evaluated). -/
def housingReclassificationConditions (contiguous : Bool) (qualifyingArea totalArea : Nat)
    (executionUnit infrastructureGuaranteed compatibleWithHousingStrategy : Bool) : Bool :=
  contiguous && housingShareSufficient qualifyingArea totalArea && executionUnit && infrastructureGuaranteed &&
    compatibleWithHousingStrategy

/-- Source: DL 80/2015 [corpo] art. 72-B n.os 2-3 (vigor 2025-04-14). Excluded areas: classified areas, hazard zones of
major-accident establishments, special coastal programmes/reservoirs/estuaries, flood-risk areas, hydro-agricultural works
(n.º 2) and the REN classes and RAN land of n.º 3. -/
structure Exclusions where
  classifiedArea : Bool
  majorAccidentHazardZone : Bool
  coastalReservoirEstuaryProgramme : Bool
  floodRisk : Bool
  hydroAgricultural : Bool
  renExcludedClass : Bool
  ranLand : Bool

/-- Source: DL 80/2015 [corpo] art. 72-B n.os 2-3 (vigor 2025-04-14). The area is eligible only if none of the exclusions applies. -/
def exclusionsClear (e : Exclusions) : Bool :=
  !e.classifiedArea && !e.majorAccidentHazardZone && !e.coastalReservoirEstuaryProgramme && !e.floodRisk &&
    !e.hydroAgricultural && !e.renExcludedClass && !e.ranLand

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 1 (vigor 2025-04-14). A municipality may reclassify under this article iff the
conditions of n.º 1 hold and no exclusion of n.os 2-3 applies. -/
def housingReclassificationAllowed (conditionsHold : Bool) (e : Exclusions) : Bool := conditionsHold && exclusionsClear e

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 7 (vigor 2025-04-14). The urban classification lapses under art. 72 n.os 12 to 14
with the necessary adaptations: four years (plus at most one year once) from publication. -/
def housingLapses (published : Date) (extended : Bool) (today : Date) (operationsCarriedOut : Bool) : Bool :=
  urbanClassificationLapses (urbanisationEffectiveDeadline published extended) today operationsCarriedOut

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 11 (vigor 2025-04-14). Transfers or encumbrances of the affordable/controlled-cost
buildings are voidable (anulabilidade) if made without the mention of those facts and of the definitive registration, or in
breach of the maximum price limits. -/
def housingTransactionVoidable (mentionsFactsAndRegistration withinPriceLimits : Bool) : Bool :=
  !mentionsFactsAndRegistration || !withinPriceLimits

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 12 (vigor 2025-04-14). The municipality has a pre-emption right after the first
transfer, that is, on the second and later transfers. -/
def municipalPreemption (transferNumber : Nat) : Bool := decide (2 ≤ transferNumber)

/-- Source: DL 80/2015 [corpo] art. 72-B n.º 16 (vigor 2025-04-14). If the property is exclusively public, the elements of
art. 72 n.º 4 are dispensed with. -/
def art72n4Required (exclusivelyPublic : Bool) : Bool := !exclusivelyPublic

/-- With no extension the general regime allows 4 years, the simplified procedure 5 years; with the single extension 5 versus
10 years. The simplified procedure is more permissive in both cases. -/
theorem simplified_longer_than_general (p : Date) :
    (urbanisationEffectiveDeadline p false).y + 1 = (simplifiedDeadline p false).y ∧
    (urbanisationEffectiveDeadline p true).y + 5 = (simplifiedDeadline p true).y := by
  simp [urbanisationEffectiveDeadline, simplifiedDeadline, addYears]

/-- The housing share condition is monotone in the qualifying area. -/
theorem housingShare_mono (q q' t : Nat) (h : q ≤ q') (hs : housingShareSufficient q t = true) :
    housingShareSufficient q' t = true := by
  simp only [housingShareSufficient, decide_eq_true_eq] at *
  omega

/-- Exactly 70 % qualifies (the threshold is inclusive: "pelo menos"). -/
theorem housingShare_70 (t : Nat) (h : t % 10 = 0) : housingShareSufficient (7 * (t / 10)) t = true := by
  simp only [housingShareSufficient, decide_eq_true_eq]
  omega

/-- The exclusions are unconditional: any single one blocks the reclassification even when the n.º 1 conditions hold. -/
theorem excluded_area_blocks (e : Exclusions) (h : e.floodRisk = true) :
    housingReclassificationAllowed true e = false := by
  simp [housingReclassificationAllowed, exclusionsClear, h]

/-- Silence reading: a late unfavourable CNT opinion is displaced by the deemed-favourable outcome once the 30 days have
passed (depends on reading "sob pena de se considerar favorável" as covering late opinions). -/
theorem late_unfavourable_becomes_favourable (received d today : Date)
    (hl : strictlyBefore (lastDay received 30) d = true) (ht : strictlyBefore (lastDay received 30) today = true) :
    deemedOutcome 30 received (some (d, .unfavourable)) today = some .favourable := by
  have h : onOrBefore d (lastDay received 30) = false := by
    have h1 : (lastDay received 30).key < d.key := of_decide_eq_true hl
    simp only [onOrBefore, decide_eq_false_iff_not]
    intro h'
    have h2 : d.key ≤ (lastDay received 30).key := h'
    omega
  simp [deemedOutcome, h, ht]

/-! ## Art. 81 (planning contracts) -/

/-- Source: DL 80/2015 [corpo] art. 81 n.º 2 (vigor 1900-01-01). The deliberation to conclude a planning contract must state
the local-interest reasons (a), the timeliness against the terms of reference and the PDM programming (b), and, if needed,
the necessary alterations to the plans in force (c). -/
def planningContractDeliberationValid (statesInterest statesTimeliness alterationNeeded statesAlteration : Bool) : Bool :=
  statesInterest && statesTimeliness && (!alterationNeeded || statesAlteration)

/-- Source: DL 80/2015 [corpo] art. 81 n.º 3 (vigor 1900-01-01). The contract proposal and the deliberation are put to public
discussion for at least 10 days. -/
def planningContractDiscussionValid (durationDays : Nat) : Bool := decide (10 ≤ durationDays)

/-! ## Arts. 83, 85, 86, 88 -/

/-- Source: DL 80/2015 [corpo] art. 83 n.º 5 (vigor 1900-01-01). The PDM consultative committee is constituted within 15 days of
the request of the câmara municipal to the CCDR. -/
def pdmCommitteeConstitutionDeadline (request : Date) : Date := lastDay request 15

/-- Source: DL 80/2015 [corpo] art. 85 n.º 1 (vigor 2024-03-04). The CCDR issues the final opinion within 15 days (from the
trigger date supplied: the end of the committee's follow-up). -/
def finalOpinionDeadline (trigger : Date) : Date := lastDay trigger 15

/-- Source: DL 80/2015 [corpo] art. 86 n.º 3 (vigor 2024-03-04). Within 5 days of receiving the plan proposal the CCDR forwards
the documents to all entities. -/
def forwardingDeadline (received : Date) : Date := lastDay received 5

/-- Source: DL 80/2015 [corpo] art. 86 n.º 3 (vigor 2024-03-04). The procedural conference takes place within 15 days of the
dispatch of the documents. -/
def conferenceDeadline (dispatched : Date) : Date := lastDay dispatched 15

/-- If the CCDR forwards on its deadline, the conference falls at the latest 20 days after receipt of the plan. -/
theorem conference_at_most_20_days_after_receipt (received : Date) :
    conferenceDeadline (forwardingDeadline received) = (received.addDays 5).addDays 15 := rfl

/-- Source: DL 80/2015 [corpo] art. 88 n.º 2 (vigor 1900-01-01). The deliberation to elaborate the plan sets a period of at
least 15 days for suggestions and information. -/
def suggestionPeriodValid (days : Nat) : Bool := decide (15 ≤ days)

/-! ## Art. 89 (public discussion of municipal plans) -/

/-- Kind of municipal plan. -/
inductive MunicipalPlan where
  | pdm
  | urbanisation
  | detail
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 89 n.º 2 (vigor 1900-01-01). Minimum public-discussion period: 30 days for the PDM, 20 days
for urbanisation and detail plans. -/
def minDiscussionDays : MunicipalPlan → Nat
  | .pdm => 30
  | .urbanisation => 20
  | .detail => 20

/-- Source: DL 80/2015 [corpo] art. 89 n.º 2 (vigor 1900-01-01). The discussion is announced at least 5 days ahead and lasts at
least the minimum for the plan kind. -/
def municipalDiscussionValid (k : MunicipalPlan) (noticeDays durationDays : Nat) : Bool :=
  decide (5 ≤ noticeDays) && decide (minDiscussionDays k ≤ durationDays)

/-- Source: DL 80/2015 [corpo] art. 89 n.º 3 (vigor 1900-01-01). A reasoned reply is owed to those who invoke nonconformity
with programmes/plans (a), with legal provisions (b), or injury of subjective rights (c). -/
def reasonedReplyOwed (nonconformityPlans nonconformityLaw injuryOfRights : Bool) : Bool :=
  nonconformityPlans || nonconformityLaw || injuryOfRights

/-- Source: DL 80/2015 [corpo] art. 89 n.º 7 (vigor 1900-01-01). All meetings of the câmara and the assembly about the
elaboration or approval of a municipal plan are public. -/
def meetingMustBePublic (concernsMunicipalPlan : Bool) : Bool := concernsMunicipalPlan

/-! ## Art. 91 (ratification) -/

/-- Source: DL 80/2015 [corpo] art. 91 n.º 2 (vigor 2021-04-01). Ratification of PDM provisions by the Government is
exceptional: it occurs only on request of the elaborating body, when an incompatibility or nonconformity was raised in the
procedure. -/
def ratificationAdmissible (requestedByElaboratingBody incompatibilityRaised : Bool) : Bool :=
  requestedByElaboratingBody && incompatibilityRaised

/-- Source: DL 80/2015 [corpo] art. 91 n.º 3 (vigor 2021-04-01). The reasoned opinions of the CCDR and of the programme's
authority are due within 15 days of receipt of the ratification proposal. -/
def ratificationOpinionDeadline (received : Date) : Date := lastDay received 15

/-! ## Art. 92 (publication deadline) -/

/-- Source: DL 80/2015 [corpo] art. 92 n.º 2 (vigor 2024-03-04). Maximum days between approval and publication: PDM 45,
urbanisation plan 30, detail plan 25. -/
def maxDaysToPublish : MunicipalPlan → Nat
  | .pdm => 45
  | .urbanisation => 30
  | .detail => 25

/-- Source: DL 80/2015 [corpo] art. 92 n.º 3 (vigor 2024-03-04). The periods are suspended in the cases of art. 91 n.º 2
(ratification); suspended days do not count. -/
def publicationInTime (k : MunicipalPlan) (elapsedDays suspendedDays : Nat) : Bool :=
  decide (elapsedDays - suspendedDays ≤ maxDaysToPublish k)

/-- The maximum periods strictly decrease from PDM to urbanisation plan to detail plan. -/
theorem publication_limits_decrease :
    maxDaysToPublish .detail < maxDaysToPublish .urbanisation ∧ maxDaysToPublish .urbanisation < maxDaysToPublish .pdm := by
  decide

/-- Ratification suspension can only help: if publication is in time without discounting suspended days, it is in time with them. -/
theorem suspension_never_hurts (k : MunicipalPlan) (e s : Nat) (h : publicationInTime k e 0 = true) :
    publicationInTime k e s = true := by
  simp only [publicationInTime, decide_eq_true_eq, Nat.sub_zero] at *
  omega

/-- Public discussion lasts longer for the PDM than for other municipal plans. -/
theorem pdm_discussion_longest (k : MunicipalPlan) : minDiscussionDays k ≤ minDiscussionDays .pdm := by
  cases k <;> decide

end Law.Acts.DL_80_2015.P001
