import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# RJIGT (DL 80/2015): content of the PDM, alteration, revision, suspension of plans, embargo, preventive measures,
# land reserve, expropriation, indemnity, CNT, reports, transitional rules
(arts. 96 n.º 2, 120, 121, 123, 124, 126, 132, 141, 145, 154, 155 n.º 2, 159, 167, 171, 186, 189, 198, 199, 202, 203, 206)

## Articles formalized
96 n.º 2 (direct applicability of reference indices in consolidated urban zones), 120 (environmental assessment of small
alterations, 20-day opinions), 121 (alteration by adaptation, 60 days), 123 (simplified alteration: grounds, 700/1000,
20 % bonus, consultation, CCDR opinion with tacit deferral), 124 (revision, 3-year wait), 126 (suspension of plans: organ,
content, CCDR opinion, consequences), 132 (who may order embargo/demolition, 20 days to pay), 141 (preventive measures:
duration, extension, cessation, 4-year bar, 10-day opinion), 145 (suspension of procedures, 180 days, exceptions,
which rules apply), 154 (land reserve: deadline, lapse, exception), 155 n.º 1-2 (preference right, 20 % rule),
159 (expropriation, 18 months), 167 (reparcelling, 15 days), 171 (indemnity), 186 n.os 1, 3 (CNT meetings, majority),
189 (state-of-planning reports), 198 n.os 4, 7, 199 (soil classification suspension), 202, 203 (deadlines), 206 (entry into force).
Art. 185 (composition of the CNT) is triaged as organisational.

## Modelling choices and readings
* Dates: the periods in days of the procedures (arts. 120 n.º 4, 121 n.º 3, 123 n.º 11, 126 n.º 4,
  132 n.º 2, 141 n.º 7 and 167 n.º 2) are working days, `lastDay`. The act has no rule of its own,
  and the Código do Procedimento Administrativo applies: DL 4/2015 [anexo] art. 87 c).
* The periods in months and years for an act (arts. 159 n.º 3, 189, 198 n.º 7 and 202 n.º 1) and the
  days that art. 203 gives the legislator are consecutive, and an end on a Sunday or holiday passes
  to the next working day (Código Civil, art. 279 e)), `passaFim`. For the 18 months of art. 159,
  art. 87 d) of DL 4/2015 [anexo] also counts every day, because they are more than six months.
* Waiting periods, the lapse of rights and of land reserves and the length of the measures are not
  periods for an act: they end on the corresponding day. A period "has elapsed" ("decorrido") when
  today is strictly after its last day.
* Art. 145 n.º 3: the 180 days are consecutive, and their end does not pass, because they are the
  length of an effect and not a period for an act. The other reading: they run inside a procedure,
  they are not more than six months, and so they are working days (DL 4/2015 [anexo] art. 87 c)).
* Arts. 123 n.º 3 and 189 n.º 5: the minimum lengths of the public consultation and discussion are
  given as numbers of working days, because they run inside the procedure. The other reading:
  consecutive days, as the length of an effect.
* "Sob pena de não serem considerados" (arts. 120 n.º 4, 141 n.º 7): an opinion counts only if issued on or before the last day.
* Silence (arts. 123 n.º 11, 126 n.º 5): if no opinion is issued by the last day, the proposal
  proceeds (art. 123 "deferimento tácito", art. 126 "parecer favorável"). An opinion issued after
  that day does not change the outcome (the text is silent), and one dated after `today` does not
  count yet.
* Art. 123 n.º 1: read as (does not reclassify to urban land, or the law says so) AND (at least one ground a)-g)).
  Ground a) additionally requires the harmonious-continuity condition of n.º 2.
* Art. 126 n.º 1 c): the suspension of an intermunicipal plan only needs the proposal of the
  executive organ. Only al. b), on municipal plans, says «quando se verifiquem circunstâncias
  excecionais». The other reading: the suspension is exceptional by nature, and c) asks for the same
  circumstances.
* Art. 124 n.º 3: the 3-year wait applies only to revision for adaptation to conditions (n.º 2 a)); revision following
  suspension (n.º 2 b)) is not subject to it.
* Art. 145 n.º 4: "desde que tais obras não originem ou agravem desconformidade ... ou tenham como resultado a melhoria"
  is read as a disjunction (no new/aggravated non-conformity, or improved safety/salubrity). Suspension runs from the first
  day of the public discussion up to the day before the plan enters into force, and no later than day 180 after it started.
* Art. 154 n.º 6: both excuses (plan not executed; owner's failure in urbanistic duties) are Bool
  inputs, either excuses. The first is read as a failure by anyone, the municipality included. The
  other reading: «por parte do proprietário» applies to both, and only the owner's failure excuses.
* Art. 154 n.º 7: «salvo se» is read as an exception to both duties, the declaration of the lapse
  and the new definition of the use. The other reading: it only waives the second, because a
  supplementary regime makes that one unnecessary.
* Art. 171: a claim exists only when compensation (perequação) is not possible (n.º 1); n.os 2, 3, 4 are alternative bases;
  judgment facts ("anormal", "devidamente fundamentadas") are Bool inputs. The 3-year lapse of n.º 9 runs from the entry into
  force of the plan that causes the damage.
* Art. 186 n.º 3: "maioria dos votos dos membros presentes" is read as more than half of those present (abstentions count
  as present); the alternative reading (majority of votes cast) is also defined and the difference proved.
* Art. 199 n.º 3/7: the suspension takes effect through the CCDR decree of n.º 7 (otherwise n.º 8 would be pointless).
* Arts. 202 n.º 1, 203: the statute does not say when the periods start; the caller supplies the
  trigger (for art. 203 the entry into force of the decree-law is the natural reading).
* Art. 206: "60 dias após a data da sua publicação" is publication date + 60 days.

## Findings
* `previous_article_has_no_period`: art. 202 n.º 2 applies «Durante o período definido no artigo
  anterior», but art. 201 defines none. It only says «É extinta a Comissão Nacional da Reserva
  Ecológica Nacional» and who succeeds it.
  - The reference is most plausibly to n.º 1 of the same article («são obrigatoriamente revistos no
    prazo de quatro anos»). DLR 18/2017/M art. 159 n.º 6 says the same with the right reference:
    «Durante os períodos definidos nos n.os 1 e 2 do presente artigo».
  - It can also be to the periods of the reports of art. 189 n.os 1 to 3 («de dois em dois anos»,
    «de quatro em quatro anos»), which n.º 1 cites. No theorem encodes this reading.
  - To the letter, the period is missing, and n.º 2 never applies.

## Left out
Art. 96 n.os 1, 3 (contents of the PDM, enumerations without a decidable condition); art. 120 n.os 2-3 (competence and content of
opinions); art. 121 n.os 1 c), 3 (form), 4 (transmission); art. 123 n.os 3 (second half), 4, 12; art. 124 n.os 1, 5;
art. 126 n.º 4 (conference); art. 132 n.os 1 (sanction competence beyond who), 3 (registration); art. 141 n.os 6;
art. 145 n.os 5-6; art. 155 n.os 3-4; art. 159 n.os 2, 3 a); art. 167 n.os 1, 3; art. 185; art. 186 n.os 2, 4, 5;
art. 198 n.os 1-3, 5, 6; art. 199 n.os 1, 9; art. 202 n.os 2 (second half), 4 (only partly); art. 203 n.os 2, 3 (contents).
-/

namespace Law.Acts.DL_80_2015.P002

open Law
open Law.Prazos (addMonths calendario cpaEnd passaFim)

/-! ## Helpers -/

/-- Date `k` years later; the day is clamped to the length of the target month. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The last of `n` working days after `trigger`, in the administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def lastDay (trigger : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false trigger.toDays n)

/-- A period ending on `last` has elapsed once today is strictly after `last`. -/
def elapsed (last today : Date) : Bool := decide (last < today)

/-- "At least 700/1000": `part / total ≥ 700/1000`, exactly in integers. Without any area it is
false. -/
def atLeast700Permille (part total : Nat) : Bool :=
  decide (0 < total) && decide (700 * total ≤ 1000 * part)

/-- "Sob pena de não serem considerados": an opinion counts only if issued on or before the last day of the period. -/
def opinionCounted (request issued : Date) (n : Nat) : Bool := decide (issued ≤ lastDay request n)

/-- State of an opinion subject to silence. -/
inductive Silence where
  | issuedInTime
  | silenceDeemed
  | pending
  deriving DecidableEq, Repr

/-- Opinion requested on `request` with a deadline of `n` days: issued in time, or, the deadline
having elapsed without one, silence takes effect; otherwise still pending. A late opinion does not
change the outcome, and one dated after `today` does not count yet. -/
def silenceOutcome (n : Nat) (request : Date) (issued : Option Date) (today : Date) : Silence :=
  match issued with
  | some d => if opinionCounted request d n && decide (d ≤ today) then .issuedInTime
              else if elapsed (lastDay request n) today then .silenceDeemed else .pending
  | none => if elapsed (lastDay request n) today then .silenceDeemed else .pending

/-- Request of 1 September 2025, opinion of the 10th: still pending on the 5th. Without an opinion,
silence takes effect after the 29th. -/
example :
    silenceOutcome 20 ⟨2025, 9, 1⟩ (some ⟨2025, 9, 10⟩) ⟨2025, 9, 5⟩ = .pending ∧
    silenceOutcome 20 ⟨2025, 9, 1⟩ (some ⟨2025, 9, 10⟩) ⟨2025, 9, 10⟩ = .issuedInTime ∧
    silenceOutcome 20 ⟨2025, 9, 1⟩ none ⟨2025, 9, 29⟩ = .pending ∧
    silenceOutcome 20 ⟨2025, 9, 1⟩ none ⟨2025, 9, 30⟩ = .silenceDeemed := by decide +kernel

/-- Once the deadline has elapsed an opinion is never pending. -/
theorem silenceOutcome_not_pending_after (n : Nat) (request : Date) (issued : Option Date) (today : Date)
    (h : elapsed (lastDay request n) today = true) : silenceOutcome n request issued today ≠ .pending := by
  unfold silenceOutcome
  cases issued <;> simp [h] <;> split <;> simp

/-- Before the deadline has elapsed silence cannot yet be deemed. -/
theorem silenceOutcome_not_deemed_before (n : Nat) (request : Date) (issued : Option Date) (today : Date)
    (h : elapsed (lastDay request n) today = false) : silenceOutcome n request issued today ≠ .silenceDeemed := by
  unfold silenceOutcome
  cases issued <;> simp [h] <;> split <;> simp

/-! ## Art. 96 -/

/-- Source: DL 80/2015 [corpo] art. 96 n.º 2 (vigor 2024-03-04). In a consolidated urban zone identified in the plan, the
reference indices of urbanisation/detail plans apply directly to urban operations when (a) five years have elapsed since the
PDM entered into force without an urbanisation or detail plan being approved and (b) the PDM's reference parameters define
uses, total (or facade) height and road-network and parking indicators. -/
def referenceIndicesDirectlyApply (consolidatedZone : Bool) (pdmInForce today : Date) (urbanOrDetailPlanApproved : Bool)
    (definesUses definesHeight definesRoadAndParking : Bool) : Bool :=
  consolidatedZone
    && elapsed (addYears pdmInForce 5) today && !urbanOrDetailPlanApproved
    && definesUses && definesHeight && definesRoadAndParking

/-- Approving a detail/urbanisation plan blocks the direct application. -/
theorem referenceIndices_blocked_by_plan (z : Bool) (p t : Date) (u h r : Bool) :
    referenceIndicesDirectlyApply z p t true u h r = false := by
  simp [referenceIndicesDirectlyApply]

/-- Within five years of the PDM's entry into force the indices never apply directly. -/
theorem referenceIndices_not_before_five_years (z : Bool) (p t : Date) (a u h r : Bool)
    (ht : t ≤ addYears p 5) : referenceIndicesDirectlyApply z p t a u h r = false := by
  have : ¬ (addYears p 5 < t) := by
    intro h2
    have h1 : t.key ≤ (addYears p 5).key := ht
    have h3 : (addYears p 5).key < t.key := h2
    omega
  simp [referenceIndicesDirectlyApply, elapsed, this]

/-! ## Art. 120 -/

/-- Source: DL 80/2015 [corpo] art. 120 n.º 1 (vigor 1900-01-01). Small alterations to programmes and plans need an
environmental assessment only if it is determined that they are likely to have significant effects on the environment
(`likelySignificantEffects` is the judgment of the responsible entity under n.º 2). -/
def smallAlterationNeedsEnvironmentalAssessment (likelySignificantEffects : Bool) : Bool := likelySignificantEffects

/-- Source: DL 80/2015 [corpo] art. 120 n.º 4 (vigor 1900-01-01). Opinions requested under the article are issued within
20 days, otherwise they are not considered. -/
def art120OpinionConsidered (request issued : Date) : Bool := opinionCounted request issued 20

/-! ## Art. 121 -/

/-- Source: DL 80/2015 [corpo] art. 121 n.º 1 (vigor 2025-01-29). Adaptation arises from (a) entry into force of laws or
regulations or (b) entry into force of other programmes/plans with which the plan must be compatible or conform
(c is revoked). -/
def adaptationTriggered (lawOrRegulationInForce otherPlanInForce : Bool) : Bool := lawOrRegulationInForce || otherPlanInForce

/-- Source: DL 80/2015 [corpo] art. 121 n.º 2 (vigor 2025-01-29). Adaptation may not involve an autonomous planning decision
and is limited to transposing the content of the act or plan that caused it. -/
def adaptationLawful (involvesAutonomousPlanningDecision onlyTransposesTriggeringContent : Bool) : Bool :=
  !involvesAutonomousPlanningDecision && onlyTransposesTriggeringContent

/-- Source: DL 80/2015 [corpo] art. 121 n.º 3 (vigor 2025-01-29). The declaration is issued within 60 days (of the trigger,
supplied by the caller). -/
def adaptationDeclarationLastDay (trigger : Date) : Date := lastDay trigger 60

/-- Source: DL 80/2015 [corpo] art. 121 n.º 3 (vigor 2025-01-29). The declaration was issued in time. -/
def adaptationDeclarationInTime (trigger declared : Date) : Bool := decide (declared ≤ adaptationDeclarationLastDay trigger)

/-! ## Art. 123 -/

/-- Facts about a proposed alteration, for the simplified regime of art. 123 n.º 1. Areas are above-ground construction areas. -/
structure SimplifiedAlteration where
  reclassifiesToUrbanSoil : Bool
  lawDeterminesSimplified : Bool
  /-- a) i): cessation of administrative easements / public-utility restrictions -/
  servitudeCeased : Bool
  /-- a) ii): deaffectation of real estate from public domain / public-utility purposes -/
  deaffected : Bool
  /-- a) iii): cessation of economic activity/use determining the qualification -/
  activityCeased : Bool
  housingAreaAboveGround : Nat
  totalAreaAboveGround : Nat
  /-- n.º 2: a harmonious regime of land use exists in the continuity of the area -/
  harmoniousContinuity : Bool
  /-- b) -/
  urbanBoundaryOrExecutionChange : Bool
  /-- c) -/
  unitsTypologyOrDesignChange : Bool
  /-- d) -/
  maxHeightOrIndustrialVolumeChange : Bool
  /-- e) cession parameters for public/controlled-cost/affordable housing -/
  adoptsCessionParameters : Bool
  /-- e) parking parameters for operations with ≥ 700/1000 housing -/
  adoptsParkingParameters : Bool
  parkingHousingArea : Nat
  parkingTotalArea : Nat
  /-- f) concretisation of Lei 83/2019 art. 22 n.º 6 b) -/
  concretisesLei83Art22 : Bool
  /-- g) bonus on the construction index, in milli-percent (20 % = 20000), 0 if none -/
  bonusMilliPercent : Nat
  bonusHousingArea : Nat
  bonusTotalArea : Nat

/-- Source: DL 80/2015 [corpo] art. 123 n.º 1 a) and n.º 2 (vigor 2025-04-14). Requalification of the soil: i) cessation of
easements, ii) deaffectation, iii) cessation of activity provided at least 700/1000 of the above-ground area is for public,
affordable or controlled-cost housing; and, by n.º 2, the area has a harmonious land-use regime in its continuity. -/
def groundA (a : SimplifiedAlteration) : Bool :=
  (a.servitudeCeased || a.deaffected
    || (a.activityCeased && atLeast700Permille a.housingAreaAboveGround a.totalAreaAboveGround))
  && a.harmoniousContinuity

/-- Source: DL 80/2015 [corpo] art. 123 n.º 1 e) and g) (vigor 2025-04-14). Ground e): cession parameters, or parking
parameters when ≥ 700/1000 of the building area is for those purposes. Ground g): a bonus of at most 20 % on the construction
index, provided ≥ 700/1000 of the extra above-ground area is for housing of those kinds. -/
def groundEG (a : SimplifiedAlteration) : Bool × Bool :=
  ( a.adoptsCessionParameters
      || (a.adoptsParkingParameters && atLeast700Permille a.parkingHousingArea a.parkingTotalArea),
    decide (0 < a.bonusMilliPercent) && decide (a.bonusMilliPercent ≤ 20000)
      && atLeast700Permille a.bonusHousingArea a.bonusTotalArea )

/-- Source: DL 80/2015 [corpo] art. 123 n.º 1 (vigor 2025-04-14). The alteration is subject to the simplified procedure:
it does not reclassify to urban soil (or the law says so) and results from at least one of the grounds a)-g). -/
def simplifiedRegimeApplies (a : SimplifiedAlteration) : Bool :=
  (!a.reclassifiesToUrbanSoil || a.lawDeterminesSimplified)
  && (groundA a || a.urbanBoundaryOrExecutionChange || a.unitsTypologyOrDesignChange
      || a.maxHeightOrIndustrialVolumeChange || (groundEG a).1 || a.concretisesLei83Art22 || (groundEG a).2)

/-- Source: DL 80/2015 [corpo] art. 123 n.º 3 (vigor 2025-04-14). The proposal is submitted to public consultation for a
minimum of 20 days. -/
def simplifiedConsultationLongEnough (days : Nat) : Bool := decide (20 ≤ days)

/-- Source: DL 80/2015 [corpo] art. 123 n.º 11 (vigor 2025-04-14). The CCDR's non-binding opinion is required unless the land
is exclusively public. -/
def ccdrOpinionRequired (exclusivelyPublicLand : Bool) : Bool := !exclusivelyPublicLand

/-- Source: DL 80/2015 [corpo] art. 123 n.º 11 (vigor 2025-04-14). The opinion is due within 20 days of sending the
proposal, otherwise tacit deferral. -/
def ccdrOpinionState (sent : Date) (issued : Option Date) (today : Date) : Silence := silenceOutcome 20 sent issued today

/-- A bonus above 20 % never qualifies ground g). -/
theorem groundG_bonus_cap (a : SimplifiedAlteration) (h : 20000 < a.bonusMilliPercent) : (groundEG a).2 = false := by
  simp [groundEG]; intro h2; omega

/-- A reclassification to urban soil not covered by a specific legal provision is never simplified. -/
theorem reclassification_excludes_simplified (a : SimplifiedAlteration) (h1 : a.reclassifiesToUrbanSoil = true)
    (h2 : a.lawDeterminesSimplified = false) : simplifiedRegimeApplies a = false := by
  simp [simplifiedRegimeApplies, h1, h2]

/-- The 700/1000 threshold is exactly at 70 %: 7 of 10 qualifies, 69 of 100 does not. -/
theorem atLeast700Permille_boundary :
    atLeast700Permille 7 10 = true ∧ atLeast700Permille 69 100 = false ∧ atLeast700Permille 70 100 = true := by decide

/-! ## Art. 124 -/

/-- Grounds of revision of a municipal or intermunicipal plan (n.º 2). -/
inductive RevisionGround where
  | adequacyToChangedConditions
  | followingSuspension
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 124 n.os 2-4 (vigor 1900-01-01). Revision of a plan for adequacy (n.º 2 a) may happen
only once three years have elapsed since the plan entered into force; revision after suspension (n.º 2 b) has no such wait.
Applies also to sectoral and special programmes (n.º 4). -/
def revisionAllowed (g : RevisionGround) (inForce today : Date) : Bool :=
  match g with
  | .adequacyToChangedConditions => elapsed (addYears inForce 3) today
  | .followingSuspension => true

/-- The 3-year wait is a real restriction: on the day after entry into force, revision for adequacy is barred but revision
after suspension is not. -/
theorem revision_wait_gap :
    revisionAllowed .adequacyToChangedConditions ⟨2020, 1, 1⟩ ⟨2020, 1, 2⟩ = false
    ∧ revisionAllowed .followingSuspension ⟨2020, 1, 1⟩ ⟨2020, 1, 2⟩ = true := by decide

/-- Cliff at the end of the 3 years: revision for adequacy is allowed the day after the anniversary, not on it. -/
theorem revision_cliff :
    revisionAllowed .adequacyToChangedConditions ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ = false
    ∧ revisionAllowed .adequacyToChangedConditions ⟨2020, 1, 1⟩ ⟨2023, 1, 2⟩ = true := by decide

/-! ## Art. 126 -/

/-- Kind of plan being suspended and the organ that decides. -/
inductive SuspensionOrgan where
  | councilOfMinisters
  | assembleiaMunicipal
  | metropolitanCouncilOrIntermunicipalOrMunicipalAssemblies
  deriving DecidableEq, Repr

/-- Kind of plan. -/
inductive PlanKind where
  | municipal
  | intermunicipal
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 126 n.º 1 (vigor 1900-01-01). Valid decision-maker and
conditions: a) Council of Ministers, in exceptional cases of national/regional interest, after
hearing the municipalities; b) municipal plans: the municipal assembly on the câmara's proposal, in
exceptional circumstances; c) intermunicipal plans: the competent organs on the proposal of the
executive ones. -/
def suspensionOrganValid (kind : PlanKind) (organ : SuspensionOrgan) (exceptionalNationalOrRegionalInterest heardAffected
    exceptionalLocalCircumstances proposedByExecutive : Bool) : Bool :=
  match organ with
  | .councilOfMinisters => exceptionalNationalOrRegionalInterest && heardAffected
  | .assembleiaMunicipal => decide (kind = .municipal) && proposedByExecutive && exceptionalLocalCircumstances
  | .metropolitanCouncilOrIntermunicipalOrMunicipalAssemblies =>
      decide (kind = .intermunicipal) && proposedByExecutive

/-- Only the suspension of a municipal plan asks for exceptional local circumstances. -/
theorem intermunicipal_suspension_without_exceptional_circumstances (interest heard : Bool) :
    suspensionOrganValid .intermunicipal .metropolitanCouncilOrIntermunicipalOrMunicipalAssemblies
      interest heard false true = true ∧
    suspensionOrganValid .municipal .assembleiaMunicipal interest heard false true = false := by
  simp [suspensionOrganValid]

/-- Source: DL 80/2015 [corpo] art. 126 n.º 2 (vigor 1900-01-01). The resolution or deliberation must state the grounds, the
period, the territorial scope and expressly indicate the suspended provisions. -/
def suspensionActComplete (hasGrounds hasPeriod hasTerritorialScope listsSuspendedProvisions : Bool) : Bool :=
  hasGrounds && hasPeriod && hasTerritorialScope && listsSuspendedProvisions

/-- Source: DL 80/2015 [corpo] art. 126 n.os 3-5 (vigor 1900-01-01). The CCDR opinion on a proposal under n.º 1 b) or c) is due
within 20 days (improrrogável); not issuing it equals a favourable opinion. -/
def suspensionOpinionState (request : Date) (issued : Option Date) (today : Date) : Silence := silenceOutcome 20 request issued today

/-- Source: DL 80/2015 [corpo] art. 126 n.º 7 (vigor 1900-01-01). A suspension under n.º 1 b) or c) requires preventive
measures to be established and a procedure to elaborate, revise or alter the plan to be opened, which must conclude within the
period in which the preventive measures are in force. -/
def suspensionFollowUpOk (preventiveMeasuresEstablished procedureOpened : Bool) (procedureConcluded measuresEnd : Date) : Bool :=
  preventiveMeasuresEstablished && procedureOpened && decide (procedureConcluded ≤ measuresEnd)

/-- A Council of Ministers resolution can suspend either kind of plan, whereas the municipal assembly cannot suspend an
intermunicipal plan. -/
theorem assembleiaMunicipal_not_intermunicipal (e h c p : Bool) :
    suspensionOrganValid .intermunicipal .assembleiaMunicipal e h c p = false := by
  simp [suspensionOrganValid]

/-! ## Art. 132 -/

/-- Authority that may order an embargo or demolition. -/
inductive EmbargoAuthority where
  | presidenteCamara
  | inspetorGeralIGAMAOT
  | presidenteCCDR
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 132 n.º 1 (vigor 1900-01-01). Embargo of works or demolition may be ordered a) by the
mayor when the works violate an intermunicipal or municipal plan; b) by the Inspector-General (IGAMAOT) when national
interest is at stake, or by the CCDR president when regional interest is at stake. -/
def mayOrderEmbargoOrDemolition (who : EmbargoAuthority) (violatesIntermunicipalOrMunicipalPlan nationalInterest regionalInterest : Bool) : Bool :=
  match who with
  | .presidenteCamara => violatesIntermunicipalOrMunicipalPlan
  | .inspetorGeralIGAMAOT => nationalInterest
  | .presidenteCCDR => regionalInterest

/-- Source: DL 80/2015 [corpo] art. 132 n.º 2 (vigor 1900-01-01). Demolition costs are borne by the
owner of the works; while unpaid after the 20 days from the notification, they are collected
coercively (certificate as executive title). -/
def demolitionCostsCollectedCoercively (notified : Date) (paidOn : Option Date) (today : Date) : Bool :=
  elapsed (lastDay notified 20) today
    && match paidOn with
       | none => true
       | some p => decide (today < p)

/-- Notified on 1 March 2024: the 20th working day is 1 April, because 29 March was Good Friday. -/
theorem demolition_payment_cliff :
    demolitionCostsCollectedCoercively ⟨2024, 3, 1⟩ none ⟨2024, 4, 1⟩ = false
    ∧ demolitionCostsCollectedCoercively ⟨2024, 3, 1⟩ none ⟨2024, 4, 2⟩ = true := by decide +kernel

/-- A debt already paid is not collected, even if it was paid late. -/
theorem demolition_paid_not_collected (notified paid today : Date) (h : paid ≤ today) :
    demolitionCostsCollectedCoercively notified (some paid) today = false := by
  have : ¬ today < paid := Nat.not_lt.mpr h
  simp [demolitionCostsCollectedCoercively, this]

/-! ## Art. 141 -/

/-- Source: DL 80/2015 [corpo] art. 141 n.os 1-2 (vigor 1900-01-01). Duration in months of preventive measures/provisional
norms: the act fixes it, at most 24 months (2 years), extendable by one more year; without fixing, it is 12 months, extendable
by 6 months. -/
def baseDurationMonths (fixed : Option Nat) : Nat := fixed.getD 12

/-- Source: DL 80/2015 [corpo] art. 141 n.os 1-2 (vigor 1900-01-01). The fixed duration is valid when it does not exceed
two years. -/
def fixedDurationValid (fixed : Option Nat) : Bool :=
  match fixed with
  | some m => decide (m ≤ 24)
  | none => true

/-- Source: DL 80/2015 [corpo] art. 141 n.os 1-2 (vigor 1900-01-01). Maximum extension in months: 12 if the act fixed the
duration, 6 if it did not. -/
def maxExtensionMonths (fixed : Option Nat) : Nat :=
  match fixed with
  | some _ => 12
  | none => 6

/-- Source: DL 80/2015 [corpo] art. 141 n.os 1-2 (vigor 1900-01-01). Total months of vigour for a given extension. -/
def totalMonths (fixed : Option Nat) (extension : Nat) : Nat := baseDurationMonths fixed + extension

/-- Source: DL 80/2015 [corpo] art. 141 n.os 1-2, 7 (vigor 1900-01-01). The measures with the given fixed duration (or none)
and extension are lawful. -/
def durationLawful (fixed : Option Nat) (extension : Nat) : Bool :=
  fixedDurationValid fixed && decide (extension ≤ maxExtensionMonths fixed)

/-- Source: DL 80/2015 [corpo] art. 141 n.º 3 (vigor 1900-01-01). Events that end the vigour of the measures. -/
structure CessationEvents where
  revoked : Bool
  periodElapsed : Bool
  planInForce : Bool
  intentionAbandoned : Bool
  interestCeased : Bool

/-- Source: DL 80/2015 [corpo] art. 141 n.º 3 (vigor 1900-01-01). The measures cease on any of the events a)-e). -/
def measuresCease (e : CessationEvents) : Bool :=
  e.revoked || e.periodElapsed || e.planInForce || e.intentionAbandoned || e.interestCeased

/-- Source: DL 80/2015 [corpo] art. 141 n.º 4 (vigor 1900-01-01). Preventive measures must be revoked (wholly or partly) when
they have become unnecessary. -/
def mustRevoke (unnecessary : Bool) : Bool := unnecessary

/-- Source: DL 80/2015 [corpo] art. 141 n.º 5 (vigor 1900-01-01). An area may be covered again only after four years have
elapsed since the previous measures lapsed, save duly grounded exceptional cases. -/
def mayCoverAreaAgain (previousLapse today : Date) (exceptionalGrounded : Bool) : Bool :=
  exceptionalGrounded || elapsed (addYears previousLapse 4) today

/-- Source: DL 80/2015 [corpo] art. 141 n.º 7 (vigor 1900-01-01). For an extension, the CCDR opinion is issued within 10 days,
otherwise it is not considered. -/
def extensionOpinionConsidered (request issued : Date) : Bool := opinionCounted request issued 10

/-- The longest lawful vigour is 36 months with a fixed duration and 18 months without. -/
theorem durationLawful_max (fixed : Option Nat) (ext : Nat) (h : durationLawful fixed ext = true) :
    totalMonths fixed ext ≤ (match fixed with | some _ => 36 | none => 18) := by
  cases fixed <;> simp [durationLawful, fixedDurationValid, maxExtensionMonths, totalMonths, baseDurationMonths] at h ⊢ <;> omega

/-- The default regime is strictly shorter than the longest fixed regime. -/
theorem default_shorter_than_fixed :
    (∀ e, durationLawful none e = true → totalMonths none e < 36) := by
  intro e h
  have := durationLawful_max none e h
  simp at this; omega

/-! ## Art. 145 -/

/-- Which set of urbanistic rules governs the final decision of a suspended procedure. -/
inductive Regime where
  | newRules
  | rulesInForceAtDecision
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 145 n.º 4 (vigor 1900-01-01). A procedure is not suspended when the request is made
under provisional norms or concerns reconstruction/alteration works of existing buildings which do not originate or aggravate
non-conformity with the rules in force, or which improve safety and salubrity. -/
def procedureExempt (underProvisionalNorms reconstructionOrAlteration createsOrAggravatesNonConformity improvesSafetyOrSalubrity : Bool) : Bool :=
  underProvisionalNorms || (reconstructionOrAlteration && (!createsOrAggravatesNonConformity || improvesSafetyOrSalubrity))

/-- Source: DL 80/2015 [corpo] art. 145 n.º 3 (vigor 1900-01-01). Last day of the suspension: 180
consecutive days after the start of the public discussion. -/
def suspensionLimit (discussionStart : Date) : Date := discussionStart.addDays 180

/-- Source: DL 80/2015 [corpo] art. 145 n.os 1, 3, 4 (vigor 1900-01-01). On day `d`, a prior-information, prior-communication
or licensing procedure in an area to be covered by new rules is suspended from the start of the public discussion until the plan
enters into force, but no longer than 180 days after the discussion began, unless exempt. -/
def procedureSuspended (inAreaOfNewRules exempt : Bool) (discussionStart : Date) (planEntry : Option Date) (d : Date) : Bool :=
  inAreaOfNewRules && !exempt && decide (discussionStart ≤ d)
    && decide (d ≤ suspensionLimit discussionStart)
    && match planEntry with
       | none => true
       | some e => decide (d < e)

/-- Source: DL 80/2015 [corpo] art. 145 n.os 2-3 (vigor 1900-01-01). If the new rules enter into force within 180 days of the
start of the discussion the procedure is decided under them; otherwise the suspension ends and the decision follows the rules in
force at the time of the decision. -/
def decisionRegime (discussionStart : Date) (planEntry : Option Date) : Regime :=
  match planEntry with
  | some e => if e ≤ suspensionLimit discussionStart then .newRules else .rulesInForceAtDecision
  | none => .rulesInForceAtDecision

/-- No procedure is suspended after day 180 of the discussion. -/
theorem suspended_within_180 (a b : Bool) (s : Date) (e : Option Date) (d : Date)
    (h : procedureSuspended a b s e d = true) : d ≤ suspensionLimit s := by
  simp [procedureSuspended] at h
  exact h.1.2

/-- A procedure is never suspended on or after the day the plan enters into force. -/
theorem not_suspended_from_entry (a b : Bool) (s : Date) (e d : Date) (h : e ≤ d) :
    procedureSuspended a b s (some e) d = false := by
  have : ¬ d < e := by
    intro h2
    have h1 : e.key ≤ d.key := h
    have h3 : d.key < e.key := h2
    omega
  simp [procedureSuspended, this]

/-- Cliff: a plan entering on day 180 governs the procedure, a plan entering on day 181 does not. -/
theorem decisionRegime_cliff :
    decisionRegime ⟨2024, 1, 1⟩ (some ⟨2024, 6, 29⟩) = .newRules
    ∧ decisionRegime ⟨2024, 1, 1⟩ (some ⟨2024, 6, 30⟩) = .rulesInForceAtDecision := by decide

/-! ## Art. 154 -/

/-- Source: DL 80/2015 [corpo] art. 154 n.os 2-3 (vigor 2024-03-04). The deadline to acquire the properties of a land reserve
is the one fixed in the plan or its programming instrument; failing that, five years from the plan's entry into force. -/
def reserveAcquisitionDeadline (planInForce : Date) (fixed : Option Date) : Date :=
  match fixed with
  | some d => d
  | none => addYears planInForce 5

/-- Source: DL 80/2015 [corpo] art. 154 n.os 5-6 (vigor 2024-03-04). The reserve lapses when the deadline has elapsed without
acquisition, unless the failure results from non-execution of the plan or from the owner's breach of urbanistic duties (e.g.
cessions). -/
def reserveLapsed (deadline : Date) (acquiredOn : Option Date) (today : Date) (failureDueToNonExecutionOfPlan failureDueToOwnerBreach : Bool) : Bool :=
  elapsed deadline today
    && (match acquiredOn with
        | none => true
        | some a => decide (deadline < a))
    && !failureDueToNonExecutionOfPlan && !failureDueToOwnerBreach

/-- Source: DL 80/2015 [corpo] art. 154 n.º 7 (vigor 2024-03-04). The municipality must declare the lapse and redefine the
land use, unless the plan in force already provides for the supplementary land-use regime. -/
def municipalityMustDeclareLapse (lapsed planProvidesSupplementaryRegime : Bool) : Bool := lapsed && !planProvidesSupplementaryRegime

/-- Source: DL 80/2015 [corpo] art. 154 n.º 1 (vigor 2024-03-04). Plans may reserve soil for urban infrastructure, equipment,
green and collective spaces and housing (public, controlled-cost or affordable). -/
def reservePurposeAllowed (infrastructure equipment greenOrCollective publicHousing controlledCostHousing affordableRental : Bool) : Bool :=
  infrastructure || equipment || greenOrCollective || publicHousing || controlledCostHousing || affordableRental

/-- A reserve never lapses while the deadline has not elapsed. -/
theorem reserve_not_lapsed_before_deadline (dl : Date) (a : Option Date) (t : Date) (x y : Bool) (h : t ≤ dl) :
    reserveLapsed dl a t x y = false := by
  have : ¬ dl < t := by
    intro h2
    have h1 : t.key ≤ dl.key := h
    have h3 : dl.key < t.key := h2
    omega
  simp [reserveLapsed, elapsed, this]

/-- If the owner's breach caused the lack of acquisition, the reserve does not lapse, however late. -/
theorem reserve_owner_breach_prevents_lapse (dl : Date) (a : Option Date) (t : Date) (x : Bool) :
    reserveLapsed dl a t x true = false := by
  simp [reserveLapsed]

/-! ## Art. 155 -/

/-- Source: DL 80/2015 [corpo] art. 155 n.º 1 (vigor 1900-01-01). Municipalities have a preference right on onerous transfers of
properties, under private law, within the execution of detail plans or execution units. -/
def municipalPreferenceRight (onerousPrivateLawTransfer withinDetailPlanOrExecutionUnit : Bool) : Bool :=
  onerousPrivateLawTransfer && withinDetailPlanOrExecutionUnit

/-- Source: DL 80/2015 [corpo] art. 155 n.º 2 (vigor 1900-01-01). The right may be exercised with a declaration of
non-acceptance of the agreed price when the appraised value (by an expert from the official list chosen by the pre-emptor) is
lower than the agreed price by at least 20 %, i.e. `100 * value ≤ 80 * price`. -/
def preferenceWithPriceRejectionAllowed (appraisedValue agreedPrice : Cents) : Bool :=
  decide (100 * appraisedValue ≤ 80 * agreedPrice)

/-- Exactly 20 % below qualifies, one cent more does not. -/
theorem preference_threshold :
    preferenceWithPriceRejectionAllowed 80000 100000 = true
    ∧ preferenceWithPriceRejectionAllowed 80001 100000 = false := by decide

/-! ## Art. 159 -/

/-- Source: DL 80/2015 [corpo] art. 159 n.os 1, 5 (vigor 1900-01-01). Land or buildings necessary for the execution of plans or
public works may be expropriated only when an administrative easement or other less harmful means would not suffice. -/
def expropriationAllowed (necessaryForPlanOrPublicWorks lessHarmfulMeansSufficient : Bool) : Bool :=
  necessaryForPlanOrPublicWorks && !lessHarmfulMeansSufficient

/-- Source: DL 80/2015 [corpo] art. 159 n.º 3 b), c) and n.º 4 (vigor 1900-01-01). Last day to start
the works: 18 months after the notification, or the next working day. -/
def worksStartDeadline (notified : Date) : Date := passaFim (addMonths notified 18)

/-- Source: DL 80/2015 [corpo] art. 159 n.º 3 b), c) and n.º 4 (vigor 1900-01-01). The owner
defaulted on the notification to build or rebuild: the 18 months have elapsed without starting the
works, and without legitimate reason. -/
def ownerDefaultedOnNotification (notified : Date) (worksStartedOn : Option Date) (today : Date)
    (legitimateReason : Bool) : Bool :=
  !legitimateReason && elapsed (worksStartDeadline notified) today
    && match worksStartedOn with
       | none => true
       | some s => decide (worksStartDeadline notified < s)

/-- Source: DL 80/2015 [corpo] art. 159 n.º 3 b), c) (vigor 1900-01-01). Expropriation on the grounds of b) (building land adjacent
to public roads in urban areas) or c) (urban buildings to be rebuilt) requires the owner's default after notification. -/
def expropriationForDefaultAllowed (isBuildingLandAdjacentToRoad isBuildingToRebuild defaulted : Bool) : Bool :=
  (isBuildingLandAdjacentToRoad || isBuildingToRebuild) && defaulted

/-- Notified on 10 February 2024: the 18 months end on Sunday, 10 August 2025, and pass to Monday.
Starting the works on that day avoids default. -/
theorem default_cliff :
    ownerDefaultedOnNotification ⟨2024, 2, 10⟩ (some ⟨2025, 8, 11⟩) ⟨2025, 9, 1⟩ false = false
    ∧ ownerDefaultedOnNotification ⟨2024, 2, 10⟩ (some ⟨2025, 8, 12⟩) ⟨2025, 9, 1⟩ false
      = true := by
  decide +kernel

/-! ## Art. 167 -/

/-- Source: DL 80/2015 [corpo] art. 167 n.º 2 (vigor 1900-01-01). An owner's disagreement with the reparcelling project counts
if manifested within 15 days (of notification of the project, supplied by the caller). -/
def disagreementTimely (projectNotified manifested : Date) : Bool := decide (manifested ≤ lastDay projectNotified 15)

/-- Route by which the câmara may acquire the property after a timely disagreement. -/
inductive AcquisitionRoute where
  | privateLaw
  | expropriation
  | notAvailable
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 167 n.º 2 (vigor 1900-01-01). After a timely disagreement the câmara may acquire by private
law or, when that is not possible, by expropriation for public utility. -/
def acquisitionRoute (timelyDisagreement privateLawPossible : Bool) : AcquisitionRoute :=
  if !timelyDisagreement then .notAvailable else if privateLawPossible then .privateLaw else .expropriation

/-! ## Art. 171 -/

/-- Facts about a claim for indemnity for restrictions imposed by territorial plans. -/
structure IndemnityFacts where
  /-- n.º 1: compensation (perequação) is not possible -/
  compensationNotPossible : Bool
  /-- n.º 2: consolidated rights sacrificed, causing lapse/revocation/alteration of a valid licence, prior communication or prior information -/
  consolidatedRightsSacrificed : Bool
  /-- n.º 3: restriction in the certificate of a detail plan with registry effects, caused by its alteration, revision or suspension, during the execution period -/
  detailPlanCertificateRestriction : Bool
  /-- n.º 4: singular restriction on the objective possibilities of use of the soil imposing an abnormal burden or damage -/
  singularAbnormalRestriction : Bool
  /-- n.º 4: the restriction occurs within three years from entry into force -/
  withinThreeYears : Bool
  /-- n.º 5: duly grounded exclusion (physical/natural characteristics, risks, lack of vocation for urbanisation) -/
  excludedByNatureOfSoil : Bool

/-- Source: DL 80/2015 [corpo] art. 171 n.os 1-5 (vigor 1900-01-01). A duty to indemnify exists when compensation is not
possible and the case falls under n.º 2, n.º 3 or n.º 4 (the latter within three years and not excluded by n.º 5). -/
def indemnityDue (f : IndemnityFacts) : Bool :=
  f.compensationNotPossible
    && (f.consolidatedRightsSacrificed || f.detailPlanCertificateRestriction
        || (f.singularAbnormalRestriction && f.withinThreeYears && !f.excludedByNatureOfSoil))

/-- Source: DL 80/2015 [corpo] art. 171 n.º 7 (vigor 1900-01-01). In the situations of n.os 2 to 4, expenses made to carry out a
use allowed by the plan are also indemnifiable if that use is later altered or removed by revision or suspension and the
expenses lost their usefulness. -/
def expensesIndemnifiable (indemnityDueUnderN2toN4 usageLaterAlteredOrRemoved expensesLostUsefulness : Bool) : Bool :=
  indemnityDueUnderN2toN4 && usageLaterAlteredOrRemoved && expensesLostUsefulness

/-- Source: DL 80/2015 [corpo] art. 171 n.º 8 (vigor 1900-01-01). When compensation is not possible, the entity that approved
the plan that directly or indirectly causes the damage pays (`some` the entity, `none` if no indemnity is due). -/
def indemnityPayer (due : Bool) (approvingEntity : α) : Option α := if due then some approvingEntity else none

/-- Source: DL 80/2015 [corpo] art. 171 n.º 9 (vigor 1900-01-01). The right to indemnity lapses
three years from the entry into force of the plan; it is exercisable up to and including the
anniversary day. The other reading: an anniversary on a Sunday or holiday passes to the next working
day (Código Civil, art. 279 e)). -/
def indemnityRightLapsed (planInForce today : Date) : Bool := elapsed (addYears planInForce 3) today

/-- Source: DL 80/2015 [corpo] art. 171 n.os 1, 6 (vigor 1900-01-01). Where compensation by perequação is possible, no indemnity
is due whatever the basis. -/
theorem no_indemnity_if_compensation_possible (f : IndemnityFacts) (h : f.compensationNotPossible = false) :
    indemnityDue f = false := by
  simp [indemnityDue, h]

/-- The n.º 5 exclusions only affect n.º 4: consolidated rights (n.º 2) are indemnified regardless of the nature of the soil. -/
theorem exclusion_does_not_affect_n2 (f : IndemnityFacts) (h1 : f.compensationNotPossible = true)
    (h2 : f.consolidatedRightsSacrificed = true) : indemnityDue { f with excludedByNatureOfSoil := true } = true := by
  simp [indemnityDue, h1, h2]

/-! ## Art. 186 -/

/-- Source: DL 80/2015 [corpo] art. 186 n.º 1 (vigor 1900-01-01). The CNT meets ordinarily every two months: the next ordinary
meeting is due two months after the previous one. -/
def nextOrdinaryMeeting (previous : Date) : Date := addMonths previous 2

/-- Source: DL 80/2015 [corpo] art. 186 n.º 3 (vigor 1900-01-01). Resolutions are taken by majority of the votes of the members
present: here, strictly more than half of the members present vote in favour (abstentions count as present). -/
def resolutionApproved (inFavour present : Nat) : Bool := decide (present < 2 * inFavour)

/-- Alternative reading of art. 186 n.º 3: majority of the votes cast (abstentions are not votes). -/
def resolutionApprovedByVotesCast (inFavour against : Nat) : Bool := decide (against < inFavour)

/-- The two readings of "maioria dos votos dos membros presentes" differ: 2 in favour, 1 against, 3 abstentions of 6 present. -/
theorem readings_differ :
    resolutionApprovedByVotesCast 2 1 = true ∧ resolutionApproved 2 6 = false := by decide

/-- A majority of the members present is always a majority of the votes cast. -/
theorem present_majority_implies_cast_majority (inFavour against abstain : Nat)
    (h : resolutionApproved inFavour (inFavour + against + abstain) = true) :
    resolutionApprovedByVotesCast inFavour against = true := by
  simp [resolutionApproved, resolutionApprovedByVotesCast] at h ⊢
  omega

/-! ## Art. 189 -/

/-- Level at which a report on the state of territorial planning is prepared. -/
inductive ReportLevel where
  | government
  | ccdrRegional
  | municipalOrIntermunicipal
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 189 n.os 1-3 (vigor 1900-01-01). Report periodicity in years: the Government every two
years (to the Assembleia da República), the CCDR (regional) and the municipal/intermunicipal organs every four years. -/
def reportPeriodYears : ReportLevel → Nat
  | .government => 2
  | .ccdrRegional => 4
  | .municipalOrIntermunicipal => 4

/-- Source: DL 80/2015 [corpo] art. 189 n.os 1-3 (vigor 1900-01-01). Due date of the next report, counted from the previous one. -/
def reportDueDate (level : ReportLevel) (previous : Date) : Date :=
  passaFim (addYears previous (reportPeriodYears level))

/-- Source: DL 80/2015 [corpo] art. 189 n.º 5 (vigor 1900-01-01). The public discussion of the report lasts at least 30 days. -/
def reportDiscussionLongEnough (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 80/2015 [corpo] art. 189 n.º 6 (vigor 1900-01-01). If a report was not prepared within its period, the
corresponding programme or plan (national policy programme, regional programmes, municipal and intermunicipal plans) cannot be
revised. -/
def revisionBlockedByMissingReport (level : ReportLevel) (previous : Date) (reportDone : Bool) (today : Date) : Bool :=
  !reportDone && elapsed (reportDueDate level previous) today

/-- The Government's report is more frequent than the regional and municipal ones. -/
theorem government_reports_more_frequent :
    reportPeriodYears .government < reportPeriodYears .ccdrRegional
    ∧ reportPeriodYears .ccdrRegional = reportPeriodYears .municipalOrIntermunicipal := by decide

/-! ## Art. 198 -/

/-- Source: DL 80/2015 [corpo] art. 198 n.º 4 (vigor 2021-04-01). Transposition of special-plan norms does not prevent their
correction or alteration in municipalities where transposition has not yet occurred, provided it does not add difficulty to the
transposition, as attested by a declaration of the câmara municipal. -/
def specialPlanNormsMayBeChanged (transpositionAlreadyDone noAddedDifficulty attestedByCamaraDeclaration : Bool) : Bool :=
  !transpositionAlreadyDone && noAddedDifficulty && attestedByCamaraDeclaration

/-- Source: DL 80/2015 [corpo] art. 198 n.º 7 (vigor 2021-04-01). Special programmes revoking the special plans still in force
must be approved within one year of the end of the period of art. 78 n.º 1 of the Lei de Bases (supplied by the caller). -/
def specialProgrammesDeadline (endOfLeiBasesPeriod : Date) : Date :=
  passaFim (addYears endOfLeiBasesPeriod 1)

/-! ## Art. 199 -/

/-- Facts for the suspension of norms on urbanisable areas (art. 199). -/
structure SoilClassificationFacts where
  /-- date on which rules of classification and qualification were included for the whole municipality, if ever -/
  rulesIncludedOn : Option Date
  areaIsUrbanisable : Bool
  /-- n.º 4 a): the area has acquired urban-soil characteristics -/
  acquiredUrbanCharacteristics : Bool
  /-- n.º 4 b): urbanisation works provided for in detail plan/contract/act are under way -/
  urbanisationWorksInExecution : Bool
  /-- end of the period for those works -/
  worksPeriodEnd : Date
  /-- n.º 4 c): urbanistic parameters already defined by approved prior information or architecture project -/
  parametersAlreadyDefined : Bool
  /-- n.º 6: the operation's purpose falls under arts. 72.º-A or 72.º-B -/
  purposeOfArt72AOr72B : Bool
  /-- n.º 7: CCDR decree after hearing the municipality -/
  decreedAfterHearing : Bool
  /-- n.º 8: municipality demonstrated, with grounds, that revision is concluding or the delay is not attributable to it -/
  municipalityDemonstratedJustification : Bool

/-- 31 December 2024. -/
def classificationDeadline : Date := ⟨2024, 12, 31⟩

/-- Source: DL 80/2015 [corpo] art. 199 n.º 2 (vigor 2025-04-14). The plan is subject to the suspension regime if by
31 December 2024 it had not included the classification and qualification rules for the whole municipality. -/
def subjectToSuspensionRegime (rulesIncludedOn : Option Date) : Bool :=
  match rulesIncludedOn with
  | none => true
  | some d => decide (classificationDeadline < d)

/-- Source: DL 80/2015 [corpo] art. 199 n.os 3-4, 7-8 (vigor 2025-04-14). The norms on the urbanisable area are suspended on
`today` when the plan is subject to the regime, the rules have not been included yet, none of the exceptions of n.º 4 applies
(works exception only until the end of the works period), and the CCDR decreed it after hearing the municipality, which did not
demonstrate the justification of n.º 8. -/
def normsSuspended (f : SoilClassificationFacts) (today : Date) : Bool :=
  subjectToSuspensionRegime f.rulesIncludedOn
    && f.areaIsUrbanisable
    && (match f.rulesIncludedOn with
        | none => true
        | some d => decide (today < d))
    && !f.acquiredUrbanCharacteristics
    && !(f.urbanisationWorksInExecution && decide (today ≤ f.worksPeriodEnd))
    && !f.parametersAlreadyDefined
    && f.decreedAfterHearing && !f.municipalityDemonstratedJustification

/-- Source: DL 80/2015 [corpo] art. 199 n.os 3, 6 (vigor 2025-04-14). While the norms are suspended, acts or operations that
imply occupation, use or transformation of the soil are barred (and null under RJUE art. 69), except operations whose purpose
falls under arts. 72.º-A or 72.º-B. -/
def landUseOperationBarred (f : SoilClassificationFacts) (today : Date) : Bool := normsSuspended f today && !f.purposeOfArt72AOr72B

/-- A municipality that demonstrated the justification of n.º 8 cannot have its norms suspended. -/
theorem justification_prevents_suspension (f : SoilClassificationFacts) (t : Date)
    (h : f.municipalityDemonstratedJustification = true) : normsSuspended f t = false := by
  simp [normsSuspended, h]

/-- Operations under arts. 72.º-A/72.º-B are never barred by the suspension. -/
theorem art72_operations_not_barred (f : SoilClassificationFacts) (t : Date)
    (h : f.purposeOfArt72AOr72B = true) : landUseOperationBarred f t = false := by
  simp [landUseOperationBarred, h]

/-- A plan that included the rules on or before 31 December 2024 is never subject to the regime. -/
theorem not_subject_if_included_in_time (d : Date) (h : d ≤ classificationDeadline) :
    subjectToSuspensionRegime (some d) = false := by
  have : ¬ classificationDeadline < d := by
    intro h2
    have h1 : d.key ≤ classificationDeadline.key := h
    have h3 : classificationDeadline.key < d.key := h2
    omega
  simp [subjectToSuspensionRegime, this]

/-! ## Art. 202 -/

/-- Source: DL 80/2015 [corpo] art. 202 n.º 1 (vigor 1900-01-01). Reports on the state of territorial planning must be revised
within four years (counted from a trigger supplied by the caller). -/
def reportRevisionDeadline (trigger : Date) : Date := passaFim (addYears trigger 4)

/-- What «o período definido no artigo anterior» of art. 202 n.º 2 refers to. -/
inductive PeriodReading202 where
  /-- the four years of n.º 1 of the same article -/
  | fourYearsOfN1
  /-- art. 201, to the letter -/
  | previousArticle
  deriving DecidableEq, Repr

/-- Source: DL 80/2015 [corpo] art. 202 n.os 1, 2 (vigor 1900-01-01). Last day of the period
of art. 202 n.º 2, `none` when the provision referred to defines no period. -/
def periodEnd202 (reading : PeriodReading202) (trigger : Date) : Option Date :=
  match reading with
  | .fourYearsOfN1 => some (reportRevisionDeadline trigger)
  | .previousArticle => none

/-- Source: DL 80/2015 [corpo] art. 202 n.º 2 (vigor 1900-01-01). During the period, when the need
to revise a programme or plan is not grounded in a report on the state of planning, it must be
weighed in an evaluation report prepared for that purpose. The period is the four years of n.º 1,
unless the reference is read to the letter. -/
def evaluationReportRequired (reading : PeriodReading202) (trigger today : Date)
    (revisionGroundedInStateReport : Bool) : Bool :=
  match periodEnd202 reading trigger with
  | some last => decide (today ≤ last) && !revisionGroundedInStateReport
  | none => false

/-- **Finding.** Art. 202 n.º 2 refers to the period of art. 201, and the text of that article has
none. The theorem only shows what follows from each reading: to the letter the evaluation report is
never required; with the four years of n.º 1, it is. -/
theorem previous_article_has_no_period (trigger today : Date) (grounded : Bool) :
    evaluationReportRequired .previousArticle trigger today grounded = false ∧
      evaluationReportRequired .fourYearsOfN1 trigger today grounded =
        (decide (today ≤ reportRevisionDeadline trigger) && !grounded) := ⟨rfl, rfl⟩

/-- Source: DL 80/2015 [corpo] art. 202 n.º 3 (vigor 1900-01-01). Where municipal plans do not determine the dimensioning
parameters for green and collective spaces, roads and equipment, Portaria 216-B/2008 applies. -/
def dimensioningRegime (planDetermines : Bool) : Bool × Bool :=
  (planDetermines, !planDetermines)

/-- Source: DL 80/2015 [corpo] art. 202 n.º 4 (vigor 1900-01-01). The offences of arts. 104 and 113 of DL 380/99 remain in force
until the diploma of art. 131 n.º 5 is published. -/
def oldOffencesInForce (replacingDiplomaPublished : Bool) : Bool := !replacingDiplomaPublished

/-- Exactly one of the plan or the Portaria dimensions the areas. -/
theorem dimensioning_exclusive (b : Bool) : (dimensioningRegime b).1 ≠ (dimensioningRegime b).2 := by
  cases b <;> simp [dimensioningRegime]

/-! ## Art. 203 -/

/-- Source: DL 80/2015 [corpo] art. 203 n.º 1 (vigor 1900-01-01). The regulations on the advisory committee, uniform soil criteria,
interdisciplinary teams and technical concepts are reviewed or approved within 90 days (of the trigger, read as the entry into
force). -/
def regulationsDeadline90 (trigger : Date) : Date := passaFim (trigger.addDays 90)

/-- Source: DL 80/2015 [corpo] art. 203 n.º 2 (vigor 1900-01-01). The four listed decree-laws are reviewed within 180 days. -/
def regulationsDeadline180 (trigger : Date) : Date := passaFim (trigger.addDays 180)

/-- Counted from the entry into force of the decree-law (2015-07-13, art. 206), the 90 days end on
Sunday, 11 October 2015, and pass to Monday; the 180 days end on Saturday, 9 January 2016. -/
theorem regulations_deadlines_2015 :
    regulationsDeadline90 ⟨2015, 7, 13⟩ = ⟨2015, 10, 12⟩ ∧
      regulationsDeadline180 ⟨2015, 7, 13⟩ = ⟨2016, 1, 9⟩ := by decide +kernel

/-! ## Art. 206 -/

/-- Source: DL 80/2015 [corpo] art. 206 (vigor 1900-01-01). The decree-law enters into force 60 days after the date of its
publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 60

/-- Published on 2015-05-14 (Diário da República n.º 93/2015), it enters into force on 2015-07-13. -/
theorem rjigt_entry_into_force : entryIntoForce ⟨2015, 5, 14⟩ = ⟨2015, 7, 13⟩ := by decide

end Law.Acts.DL_80_2015.P002
