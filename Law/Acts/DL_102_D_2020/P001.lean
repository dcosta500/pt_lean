import Law.Common

/-!
# Decreto-Lei n.º 102-D/2020 (regime geral da gestão de resíduos; regime da deposição em aterro), batch 001

## Articles formalized
Decreto-lei body: art. 10 n.os 3 to 5 (reporting to the Commission), art. 11 (transitional rules), art. 12
(transitional licensing of landfills), art. 13 (transfer of files).
Anexo I (RGGR): art. 2 n.º 2 a) (CO₂ exclusion), 6-A (REACH notification), 11 (collection by public systems),
13 (EPR requirements), 18 and 19 (plans), 23 (food waste), 26 (hazardous waste minimisation), 27 (recycling targets),
28 (recycled content in works), 29 n.º 2 a) and 35 n.º 2 (storage), 30 (bio-waste), 35 n.os 3 and 5 (collection).

## Modelling choices and readings
* Entry into force of the decreto-lei (`inForce`) is a parameter; the DB text does not give it in these articles.
* "N months/years" after a date is calendar arithmetic (`addMonths`, `addYears`); if the day does not exist in the
  target month it is clamped to the last day of that month. "Até" a date includes that date.
* Art. 10 n.º 3: the 18 months run from the end of the reference year (31 December of `y`), so the deadline is 30 June of `y+2`.
* Art. 12 n.º 3: the text applies the new regime to procedures "iniciados após" the entry into force and the old rules
  to those started "antes dessa data"; a procedure started on the entry date itself is in neither group
  (`procLicenciamento_gap`). Modelled as a third outcome, not as a finding (a one-day drafting artefact).
* Art. 6-A n.º 2: "superior a 0,1 %" is strict, 0,1 % = 100 milli-percent.
* Art. 11 n.º 2: "nomeadamente" makes (a) and (b) examples, so absence of supply is `abusive ∧ inviabilizes`, and
  the examples are not required.
* Art. 13 n.º 3: a) is a lower bound (contribution covers the net costs), c) an upper bound (only necessary costs);
  n.º 4 lifts a) for the EEE, end-of-life vehicle and battery streams. Art. 13 n.º 5: the 80 % is of the "custos
  necessários" of n.º 3 a), as a share of the total in cents.
* Art. 13 n.º 2 as stored in the DB has an unnumbered paragraph between c) and e) (should be d)) and n.º 5 shows
  "80/prct."; both are text artefacts, read as d) and 80 %.
* Art. 27 n.º 1: "Até 2025/2030/2035" is read as: the target applies in every year from the stated year on. Before 2025
  the 50 % target of a) applies.
* Art. 28 n.º 5: the 10 % is measured on one common unit (e.g. mass) of materials applied in the work; the text does not say which unit.
* Art. 30 n.º 1: "mais de 25 t/ano" is strict, so exactly 25 t falls in the later deadline (`biorresiduos_cliff`).
* Facts left to judgment (suitability for collection, "manifestamente abusivas", safe outlet) are `Bool` inputs.

## Findings
None.

## Left out
Art. 9, art. 17 (triage); art. 10 n.os 1, 2; art. 12 n.os 2; art. 2 beyond n.º 2 a); art. 6-A n.os 1, 5 to 7; art. 11 n.os 3, 4, 8, 9;
art. 13 n.os 1, 2, 6 (optional), 8 to 10, 12; art. 18 n.os 1, 3, 4, 5; art. 19 n.º 4; art. 21; art. 26 n.os 2 (partly), 4; art. 27 n.os 2 to 5;
art. 28 n.os 1 to 4, 6; art. 29 n.º 1 and n.º 2 b) to f); art. 30 n.os 2 to 4, 6; art. 35 n.os 1, 4 (duties of public bodies and technical norms).
-/

namespace Law.Acts.DL_102_D_2020.P001

open Law

/-! ## Calendar helpers -/

/-- Add `k` months to a date, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years to a date, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Decreto-lei, art. 10 -/

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). APA's data on the targets of art. 8 n.º 1 anexo II are sent to the Commission within 18 months of the end of reference year `y`. -/
def reportDeadline (y : Nat) : Date := addMonths ⟨y, 12, 31⟩ 18

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The report for reference year `y` is on time if sent by the deadline. -/
def reportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ reportDeadline y)

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Data on the target of art. 8 n.º 1 a) anexo II are reported to the Commission by 1 January 2025. -/
def reportTargetA_onTime (sent : Date) : Bool := decide (sent ≤ ⟨2025, 1, 1⟩)

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The first reference year for the target of art. 8 n.º 1 b) is 2020: earlier years do not count. -/
def validReferenceYearB (y : Nat) : Bool := decide (2020 ≤ y)

/-! ## Decreto-lei, art. 11 -/

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 1 (vigor 1900-01-01). From 1 January 2022 the scope of municipal waste is that of art. 10 RGGR. -/
def scopeOfUrbanWasteFromArt10 (d : Date) : Bool := decide (⟨2022, 1, 1⟩ ≤ d)

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 2 (vigor 1900-01-01). A re-examination inspection is owed by establishments whose licence has no expiry date; it must be held within three years of entry into force. -/
def reexameDeadline (inForce : Date) : Date := addYears inForce 3

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Inspection is on time (or not owed if the licence has an expiry date). -/
def vistoriaReexameOk (licenceHasExpiry : Bool) (inForce inspected : Date) : Bool :=
  licenceHasExpiry || decide (inspected ≤ reexameDeadline inForce)

/-- Regime under which the waste management fee is assessed. -/
inductive FeeRegime where
  | dl178_2006 | currentRegime
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The fee for calendar years 2019, 2020 and 2021 is assessed under DL 178/2006. -/
def feeRegime (year : Nat) : FeeRegime :=
  if 2019 ≤ year ∧ year ≤ 2021 then .dl178_2006 else .currentRegime

/-! ## Decreto-lei, art. 12 -/

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Licences issued under DL 152/2002 or DL 183/2009 remain valid until the end of their term. -/
def licenceStillValid (issuedUnderOldDLs : Bool) (termEnd today : Date) : Bool :=
  issuedUnderOldDLs && decide (today ≤ termEnd)

/-- Which rules govern a landfill licensing procedure. -/
inductive Regime where
  | newDecree | rulesInForceAtSubmission | neither
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Procedures started after entry into force follow this decree-law; those started before follow the rules in force at submission. -/
def procLicenciamento (inForce submitted : Date) : Regime :=
  if inForce < submitted then .newDecree
  else if submitted < inForce then .rulesInForceAtSubmission
  else .neither

/-- A procedure submitted on the very day of entry into force is covered by neither limb of the text. -/
theorem procLicenciamento_gap (d : Date) : procLicenciamento d d = .neither := by
  have h : ¬ d < d := Nat.lt_irrefl d.key
  simp [procLicenciamento, h]

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Landfills licensed without an expiry date are re-examined (art. 65 RGGR) within one year of entry into force. -/
def aterroReexameOk (licenceHasExpiry : Bool) (inForce inspected : Date) : Bool :=
  licenceHasExpiry || decide (inspected ≤ addYears inForce 1)

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Establishments with no electronic file under LUA must fill in the SILiAmb form within five years of entry into force. -/
def formularioSiliambOk (hasElectronicDossier : Bool) (inForce filled : Date) : Bool :=
  hasElectronicDossier || decide (filled ≤ addYears inForce 5)

/-! ## Decreto-lei, art. 13 -/

/-- Source: DL 102-D/2020 [decreto] art. 13 (vigor 1900-01-01). Files of landfills technically tied to an establishment under the Sistema da Indústria Responsável are sent to the licensing entities within 90 days of entry into force. -/
def processosTransferidos (inForce sent : Date) : Bool :=
  decide (sent.toDays ≤ inForce.toDays + 90)

/-! ## Anexo I, art. 2 -/

/-- Source: DL 102-D/2020 [anexo] art. 2 n.º 2 a) (vigor 2023-02-11). Geologically stored CO₂ is excluded only below 100 000 t in total and for research, development or testing; otherwise only the capture-and-transport-for-storage limb applies. -/
def co2StorageExcludedByQuantity (tonnes : Nat) (forResearchOrTesting : Bool) : Bool :=
  decide (tonnes < 100000) && forResearchOrTesting

/-! ## Anexo I, art. 6-A -/

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 2 (vigor 2024-03-27). A supplier of an article containing a candidate-list substance above 0,1 % m/m (100 milli-percent, strict) must notify ECHA under art. 33 REACH. -/
def mustNotifyEcha (isArticleSupplier containsCandidateSubstance : Bool) (concMilliPct : Nat) : Bool :=
  isArticleSupplier && containsCandidateSubstance && decide (100 < concMilliPct)

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 3 (vigor 2024-03-27). Notification (and any update) precedes the placing on the market. -/
def notifiedBeforeMarket (notified placed : Date) : Bool := decide (notified ≤ placed)

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 4 (vigor 2024-03-27). When new substances join the list, the notification is due at most three months after the listing enters into force. -/
def newSubstanceDeadline (listingInForce : Date) : Date := addMonths listingInForce 3

/-! ## Anexo I, art. 11 -/

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 1 (vigor 2026-11-01). A public waste system may collect, transport and treat waste outside the public-service reserve only if all of: (a) request, (b) proven absence of private offer, (c) waste suitable in quality and quantity. -/
def publicSystemMayServe (requested noPrivateOffer suitable : Bool) : Bool :=
  requested && noPrivateOffer && suitable

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 2 (vigor 2026-11-01). Absence of private offer: the commercial terms are manifestly abusive and objectively make access unviable (inequitable pricing or restrictive practices are examples, not required). -/
def absenceOfPrivateOffer (manifestlyAbusive objectivelyUnviable : Bool) : Bool :=
  manifestlyAbusive && objectivelyUnviable

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 3 (vigor 2026-11-01). The activity needs the favourable opinions of AdC, ANR and ERSAR, and, where applicable, the owner entity's authorisation. -/
def activityAuthorised (parAdC parANR parERSAR authRequired authGranted : Bool) : Bool :=
  parAdC && parANR && parERSAR && (!authRequired || authGranted)

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 4 (vigor 2026-11-01). The consideration must cover the activity's full costs. -/
def considerationCoversCosts (consideration costs : Cents) : Bool := decide (costs ≤ consideration)

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 6 (vigor 2026-11-01). The contract lasts at most three years (36 months) and must end when any n.º 1 condition ceases. -/
def contractDurationOk (months : Nat) : Bool := decide (months ≤ 36)

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 6 (vigor 2026-11-01). The contract must cease when any of conditions (a) to (c) of n.º 1 no longer holds. -/
def contractMustCease (requested noPrivateOffer suitable : Bool) : Bool :=
  !publicSystemMayServe requested noPrivateOffer suitable

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 7 (vigor 2026-11-01). Ending of the contract's effects makes the authorisation lapse. -/
def authorisationLapsed (contractEffectsEnded : Bool) : Bool := contractEffectsEnded

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 5 (vigor 2026-11-01). The producer sends the totality of the waste covered by the request to the system. -/
def deliversAllWaste (covered delivered : Nat) : Bool := decide (covered ≤ delivered)

/-! ## Anexo I, art. 13 -/

/-- Streams to which n.º 3 a) does not apply (n.º 4). -/
inductive Stream where
  | eee | endOfLifeVehicles | batteries | other
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 3 a) and c), n.º 4 (vigor 2025-05-23). Producer's financial contribution: at least the net cost (collection, transport, treatment less revenues; information; data) except for the exempt streams, and never more than the necessary cost of efficient management. -/
def contributionCompliant (s : Stream) (contribution collectionTreatment revenues info data necessary : Cents) : Bool :=
  (s != .other || decide (collectionTreatment - revenues + info + data ≤ contribution))
    && decide (contribution ≤ necessary)

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 5 (vigor 2025-05-23). Cost may be shared with waste producers or distributors if producers of the products bear at least 80 % of the necessary costs. -/
def costSharingOk (producerShare totalNecessary : Cents) : Bool := decide (80 * totalNecessary ≤ 100 * producerShare)

/-- Source: DL 102-D/2020 [anexo] art. 13 n.os 6 and 7 (vigor 2025-05-23). An authorised representative established in Portugal is optional for producers in another Member State (n.º 6) and mandatory for distance sellers to end users in Portugal from another Member State or a third country (n.º 7). -/
def representativeRequired (distanceSellerToEndUsersInPT establishedInPortugal : Bool) : Bool :=
  distanceSellerToEndUsersInPT && !establishedInPortugal

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 11 (vigor 2025-05-23). Existing EPR systems must comply with the art. 13 requirements by 5 January 2023. -/
def existingSystemCompliantByDeadline (compliantFrom : Date) : Bool := decide (compliantFrom ≤ ⟨2023, 1, 5⟩)

/-- Under n.º 5, a producer share below 80 % is never compliant, however large the total. -/
theorem costSharing_requires80 (p t : Cents) (h : costSharingOk p t = true) : 80 * t ≤ 100 * p := by
  simpa [costSharingOk] using h

/-- Where n.º 3 a) applies, a contribution is feasible only if net cost does not exceed the necessary cost: otherwise a) and c) cannot both hold. -/
theorem contribution_a_c_conflict (ct rev info data nec c : Cents)
    (h : contributionCompliant .other c ct rev info data nec = true)
    : ct - rev + info + data ≤ nec := by
  simp [contributionCompliant] at h
  exact Int.le_trans h.1 h.2

/-- For the exempt streams n.º 4 removes the lower bound, so zero contribution passes when the necessary cost is non-negative. -/
theorem contribution_exempt_zero (ct rev info data nec : Cents) (h : 0 ≤ nec) :
    contributionCompliant .eee 0 ct rev info data nec = true := by
  simp [contributionCompliant]; omega

/-! ## Anexo I, arts. 18 and 19 -/

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). Municipal, intermunicipal and multimunicipal action plans are prepared by 31 December 2023. -/
def planPreparedOnTime (prepared : Date) : Bool := decide (prepared ≤ ⟨2023, 12, 31⟩)

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). The ANR (or regional authority) approves within 120 days of submission; ARR and ERSAR opinions are due within 60 days. -/
def planApprovalOnTime (submitted approved : Date) : Bool := decide (approved.toDays ≤ submitted.toDays + 120)

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). Opinion of the ARR and ERSAR within 60 days (read as running from submission, the text gives no other start). -/
def planOpinionOnTime (submitted opinion : Date) : Bool := decide (opinion.toDays ≤ submitted.toDays + 60)

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 6 (vigor 2025-05-23). Municipal waste projects are financeable only if provided for in an approved plan. -/
def projectFinanceable (inApprovedPlan : Bool) : Bool := inApprovedPlan

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 2 (vigor 2025-05-23). A national plan or prevention programme must be assessed (and revised if needed) at least once once its midpoint is reached, and at the latest six years after the previous assessment; years are counted from the start of the plan. -/
def nationalReviewDue (horizonYears sinceStartYears sinceLastReviewYears : Nat) (reviewedSinceMidpoint : Bool) : Bool :=
  (decide (2 * sinceStartYears ≥ horizonYears) && !reviewedSinceMidpoint) || decide (6 < sinceLastReviewYears)

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 3 (vigor 2025-05-23). Municipal action plans are reviewed within eight months of approval of the revised national municipal-waste plan. -/
def actionPlanReviewDeadline (nationalApproval : Date) : Date := addMonths nationalApproval 8

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 5 (vigor 2025-05-23). Results of assessments and revisions are published within three months of the end of the assessment or approval of the revision. -/
def publicationDeadline (assessmentEnd : Date) : Date := addMonths assessmentEnd 3

/-! ## Anexo I, art. 23 -/

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 1 (vigor 2025-05-23). Restaurants producing more than 9 t/year of bio-waste must adopt food-waste measures by 31 December 2023. -/
def restaurantMustAct (biowasteTonnesPerYear : Nat) : Bool := decide (9 < biowasteTonnesPerYear)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 2 (vigor 2025-05-23). Agri-food industries, caterers, supermarkets and hypermarkets with more than 10 employees must adopt measures by 31 December 2023. -/
def otherSectorMustAct (employees : Nat) : Bool := decide (10 < employees)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.os 1 and 2 (vigor 2025-05-23). Measures adopted by 31 December 2023. -/
def foodWasteMeasuresOnTime (adopted : Date) : Bool := decide (adopted ≤ ⟨2023, 12, 31⟩)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 4 (vigor 2025-05-23). From 1 January 2024 retailers, food producers, wholesalers and restaurants may not discard still-consumable food where safe outlets exist. -/
def discardProhibited (inCoveredSector stillConsumable safeOutletExists : Bool) (d : Date) : Bool :=
  decide (⟨2024, 1, 1⟩ ≤ d) && inCoveredSector && stillConsumable && safeOutletExists

/-! ## Anexo I, art. 26 -/

/-- Source: DL 102-D/2020 [anexo] art. 26 n.os 1 and 3 (vigor 2023-02-11). Producers of more than 1000 t/year of hazardous waste submit a six-year minimisation plan to ANR by 1 January 2024, unless the installation is under DL 127/2013. -/
def minimisationPlanDue (hazardousTonnesPerYear : Nat) (underDL127_2013 : Bool) : Bool :=
  decide (1000 < hazardousTonnesPerYear) && !underDL127_2013

/-- Source: DL 102-D/2020 [anexo] art. 26 n.º 1 (vigor 2023-02-11). The plan is submitted by 1 January 2024. -/
def minimisationPlanOnTime (submitted : Date) : Bool := decide (submitted ≤ ⟨2024, 1, 1⟩)

/-- Source: DL 102-D/2020 [anexo] art. 26 n.º 2 (vigor 2023-02-11). Status reports to ANR every five years (read as from the submission of the plan). -/
def nextStatusReport (planSubmitted : Date) : Date := addYears planSubmitted 5

/-! ## Anexo I, art. 27 -/

/-- Source: DL 102-D/2020 [anexo] art. 27 n.º 1 a), c), d), e) (vigor 2024-03-27). Minimum percentage (milli-percent) by weight of municipal waste prepared for reuse and recycled: 50 % now, 55 % from 2025, 60 % from 2030, 65 % from 2035. -/
def municipalTarget (year : Nat) : Nat :=
  if 2035 ≤ year then 65000 else if 2030 ≤ year then 60000 else if 2025 ≤ year then 55000 else 50000

/-- Source: DL 102-D/2020 [anexo] art. 27 n.º 1 b) (vigor 2024-03-27). Minimum 70 % (70000 milli-percent) by weight of material recovery of non-hazardous construction and demolition waste, excluding natural materials of LER 17 05 04. -/
def cdTarget : Nat := 70000

/-- Source: DL 102-D/2020 [anexo] art. 27 n.º 1 (vigor 2024-03-27). The municipal target is met in `year` when the achieved rate reaches the minimum. -/
def municipalTargetMet (year achievedMilliPct : Nat) : Bool := decide (municipalTarget year ≤ achievedMilliPct)

/-- The municipal target never decreases over time. -/
theorem municipalTarget_mono (a b : Nat) (h : a ≤ b) : municipalTarget a ≤ municipalTarget b := by
  unfold municipalTarget
  repeat' split
  all_goals omega

/-- The target is always between 50 % and 65 %. -/
theorem municipalTarget_bounds (y : Nat) : 50000 ≤ municipalTarget y ∧ municipalTarget y ≤ 65000 := by
  unfold municipalTarget
  repeat' split
  all_goals omega

/-! ## Anexo I, art. 28 -/

/-- Source: DL 102-D/2020 [anexo] art. 28 n.º 5 (vigor 2026-11-01). At least 10 % of the materials applied in public works contracts must be recycled or contain recycled materials. -/
def recycledShareOk (recycled total : Nat) : Bool := decide (10 * total ≤ 100 * recycled)

/-- Source: DL 102-D/2020 [anexo] art. 28 n.os 7 and 8 (vigor 2026-11-01). Recycled materials must be certified (or documented), except waste recovered on site, which needs no certification. -/
def recycledMaterialDocumented (recoveredOnSite certified documentedAlternative : Bool) : Bool :=
  recoveredOnSite || certified || documentedAlternative

/-- Source: DL 102-D/2020 [anexo] art. 28 n.º 9 (vigor 2026-11-01). If the 10 % cannot be met, the PPGRCD must say so and give the technical justification. -/
def ppgrcdOk (shareMet impossibilityStated technicalJustification : Bool) : Bool :=
  shareMet || (impossibilityStated && technicalJustification)

/-! ## Anexo I, arts. 29, 35 -/

/-- Source: DL 102-D/2020 [anexo] art. 29 n.º 2 a) (vigor 2023-02-11). Waste producers outside art. 9 n.º 2 may store at the place of production at most three years (36 months), unless a licensing regime approves other conditions. -/
def productionSiteStorageOk (licensingRegimeSetsOtherTerms : Bool) (months : Nat) : Bool :=
  licensingRegimeSetsOtherTerms || decide (months ≤ 36)

/-- Source: DL 102-D/2020 [anexo] art. 35 n.º 2 (vigor 2026-11-01). Preliminary storage at the facility lasts at most three years (36 months). -/
def preliminaryStorageOk (months : Nat) : Bool := decide (months ≤ 36)

/-- Art. 29 n.º 2 a) and art. 35 n.º 2 give the same three-year limit when no licensing regime sets other conditions. -/
theorem storage_limits_agree (m : Nat) : productionSiteStorageOk false m = preliminaryStorageOk m := by
  simp [productionSiteStorageOk, preliminaryStorageOk]

/-- Source: DL 102-D/2020 [anexo] art. 35 n.º 3 (vigor 2026-11-01). Municipal and multimunicipal systems must receive all waste, hazardous included, whose management is theirs by law. -/
def systemMustReceive (managementIsTheirsByLaw : Bool) (_hazardous : Bool) : Bool := managementIsTheirsByLaw

/-- Who may hold and operate a collection centre (art. 35 n.º 5). -/
inductive CentreOperator where
  | producerItself | sigreManager | municipalSystem | other
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 35 n.º 5 (vigor 2026-11-01). Collection centres are held and operated exclusively by the producer itself, managing entities of integrated specific-waste-stream systems (directly or indirectly) or municipal, intermunicipal or multimunicipal systems. -/
def centreOperatorAllowed (o : CentreOperator) : Bool := o != .other

/-! ## Anexo I, art. 30 -/

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Restaurant and industrial bio-waste producers must separate at source by 31 December 2022 if above 25 t/year, otherwise by 31 December 2023. -/
def biowasteSeparationDeadline (tonnesPerYear : Nat) : Date :=
  if 25 < tonnesPerYear then ⟨2022, 12, 31⟩ else ⟨2023, 12, 31⟩

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Separation is on time if done by the deadline. -/
def biowasteSeparatedOnTime (tonnesPerYear : Nat) (done : Date) : Bool :=
  decide (done ≤ biowasteSeparationDeadline tonnesPerYear)

/-- Exactly 25 t/year falls in the later deadline, 26 t in the earlier one. -/
theorem biorresiduos_cliff :
    biowasteSeparationDeadline 25 = ⟨2023, 12, 31⟩ ∧ biowasteSeparationDeadline 26 = ⟨2022, 12, 31⟩ := by
  decide

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 5 (vigor 1900-01-01). Home and community composting and other local solutions need no licence under art. 59 but must follow art. 66's general rules and be registered with the municipal system. -/
def localCompostingLawful (followsArt66 registered : Bool) : Bool := followsArt66 && registered

end Law.Acts.DL_102_D_2020.P001
