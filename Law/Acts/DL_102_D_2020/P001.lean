import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 102-D/2020 (regime geral da gestão de resíduos; regime da deposição em aterro), batch 001

## Articles formalized
Decreto-lei body: art. 10 n.os 3 to 5 (reporting to the Commission), art. 11 (transitional rules), art. 12
(transitional licensing of landfills), art. 13 (transfer of files).
Anexo I (RGGR): art. 2 n.os 2 and 3 (exclusions), 6-A (REACH notification), 11 (collection by
public systems),
13 (EPR requirements), 18 and 19 (plans), 23 (food waste), 26 (hazardous waste minimisation), 27 (recycling targets),
28 (recycled content in works), 29 n.º 2 a) and 35 n.º 2 (storage), 30 (bio-waste), 35 n.os 3 to 5
(collection).

## Modelling choices and readings
* Entry into force of the decreto-lei (`inForce`) is a parameter: the act gives no date for it, only
  that it "produz efeitos a 1 de julho de 2021" (art. 19). The examples take that day.
* Neither the decreto-lei nor the RGGR has a rule for counting periods. The 90 days of art. 13 of
  the decreto-lei and the 120 and 60 days of art. 18 n.º 2 are for acts of an administrative
  procedure and count in working days (Código do Procedimento Administrativo, art. 87 c)). The other
  reading counts consecutive days.
* "N months/years" after a date is `Law.Prazos.addMonths`. "Até" a date includes that date. The end
  of a duty to report or to do one act, and a fixed date for it, pass from a Sunday or holiday to
  the next working day (Código Civil, arts. 279 e) and 296).
* The three years of storage (arts. 29 n.º 2 a) and 35 n.º 2) run between two dates and do not pass;
  the last day counts. Those of the contract of art. 11 n.º 6 are a duration, in months.
* Do not pass: the dates by which a continuing duty starts (arts. 23 n.os 1 and 2 and 30 n.º 1),
  read as an entry into force, and the periodicities (arts. 19 n.º 2 and 26 n.º 2). The other
  reading passes both: 31 December 2023, a Sunday, to 2 January 2024.
* Art. 10 n.º 3: the 18 months run from the end of the reference year (31 December of `y`), so they
  end on 30 June of `y+2`.
* Art. 11 n.º 3 of the decreto-lei speaks only of 2019 to 2021. The current regime has effects from
  1 July 2021, so it is given from 2022 on, and nothing for the years before 2019.
* Art. 12 n.º 3: the text applies the new regime to procedures "iniciados após" the entry into force and the old rules
  to those started "antes dessa data"; a procedure started on the entry date itself is in neither group
  (`procLicenciamento_gap`). Modelled as a third outcome, not as a finding (a one-day drafting artefact).
* Art. 6-A n.º 2: "superior a 0,1 %" is strict, 0,1 % = 100 milli-percent.
* Art. 11 n.º 2: "nomeadamente" makes (a) and (b) examples, so absence of supply is `abusive ∧ inviabilizes`, and
  the examples are not required.
* Anexo I, art. 11 n.º 3: the opinions are "obrigatórios", which is not binding (Código do
  Procedimento Administrativo, art. 91 n.º 2): they must have been given, whatever they say.
* Art. 13 n.º 3: a) is a lower bound (contribution covers the net costs), c) an upper bound (only necessary costs);
  n.º 4 lifts a) for the EEE, end-of-life vehicle and battery streams. Art. 13 n.º 5: where
  the sharing is justified, the minimum of a) falls to 80 % of the costs of a). The other reading
  takes the "custos necessários" to be those of c).
* Art. 13 n.º 2 as stored in the DB has an unnumbered paragraph between c) and e) (should be d)) and n.º 5 shows
  "80/prct."; both are text artefacts, read as d) and 80 %.
* Art. 27 n.º 1: "Até 2025/2030/2035" is read as: the target applies in every year from the stated year on. Before 2025
  the 50 % target of a) applies.
* Art. 28 n.º 5: the 10 % is measured on one common unit (e.g. mass) of materials applied in the work; the text does not say which unit.
* Art. 19 n.º 2: both limits are applied, a review once the midpoint is reached and one every six
  years. The midpoint is counted in days; with no review yet, the six years run from the start.
* Yearly quantities are in kilograms, so that 25,4 t is above 25 t. Art. 30 n.º 1: "mais de 25
  t/ano" is strict, so exactly 25 t falls in the later deadline (`biorresiduos_cliff`).
* Facts left to judgment (suitability for collection, "manifestamente abusivas", safe outlet) are `Bool` inputs.

## Findings
None.

## Left out
Art. 9, art. 17, art. 21 (triage); art. 17 a) also keeps arts. 5 n.º 2 and 58 of DL 178/2006 in
force until 31 December 2021, in line with `feeRegime`. Art. 10 n.os 1, 2; art. 12 n.º 2; art. 6-A
n.os 1, 5 to 7; art. 11 n.os 8, 9; art. 13 n.os 1, 2, 6 (optional), 8 to 10, 12; art. 18 n.os 1,
3, 4, 5; art. 19 n.º 4; art. 26 n.os 2 (partly), 4; art. 27 n.os 2 to 5; art. 28 n.os 1 to 4, 6;
art. 29 n.º 1 and n.º 2 b) to f); art. 30 n.os 2, 3, 6; art. 35 n.º 1 (duties of public bodies and
technical norms).
-/

namespace Law.Acts.DL_102_D_2020.P001

open Law
open Law.Prazos (addMonths fimDiasUteis passaFim)

/-! ## Decreto-lei, art. 10 -/

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Last day for the APA's data on
the targets of art. 8 n.º 1 anexo II: 18 months from the end of reference year `y`. -/
def reportDeadline (y : Nat) : Date := passaFim (addMonths ⟨y, 12, 31⟩ 18)

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The report for reference year `y` is on time if sent by the deadline. -/
def reportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ reportDeadline y)

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Data on the target of art. 8
n.º 1 a) anexo II are reported to the Commission by 1 January 2025. -/
def reportTargetAOnTime (sent : Date) : Bool := decide (sent ≤ passaFim ⟨2025, 1, 1⟩)

/-- 30 June 2024 is a Sunday and 1 January 2025 a holiday. -/
example : reportDeadline 2022 = ⟨2024, 7, 1⟩ ∧
    [2, 3].map (fun d => reportTargetAOnTime ⟨2025, 1, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 102-D/2020 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The first reference year for the target of art. 8 n.º 1 b) is 2020: earlier years do not count. -/
def validReferenceYearB (y : Nat) : Bool := decide (2020 ≤ y)

/-! ## Decreto-lei, art. 11 -/

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 1 (vigor 1900-01-01). From 1 January 2022 the scope of municipal waste is that of art. 10 RGGR. -/
def scopeOfUrbanWasteFromArt10 (d : Date) : Bool := decide (⟨2022, 1, 1⟩ ≤ d)

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Last day of the re-examination
inspection owed by establishments whose licence has no expiry date: three years from the entry into
force. -/
def reexameDeadline (inForce : Date) : Date := passaFim (addMonths inForce (3 * 12))

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Inspection is on time (or not owed if the licence has an expiry date). -/
def vistoriaReexameOk (licenceHasExpiry : Bool) (inForce inspected : Date) : Bool :=
  licenceHasExpiry || decide (inspected ≤ reexameDeadline inForce)

/-- Regime under which the waste management fee is assessed. -/
inductive FeeRegime where
  | dl178_2006 | currentRegime
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The fee for calendar years
2019, 2020 and 2021 is assessed under DL 178/2006; the article says nothing of the years before. -/
def feeRegime (year : Nat) : Option FeeRegime :=
  if 2022 ≤ year then some .currentRegime
  else if 2019 ≤ year then some .dl178_2006
  else none

example : [2018, 2019, 2021, 2022].map feeRegime =
    [none, some .dl178_2006, some .dl178_2006, some .currentRegime] := by decide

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

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Landfills licensed without an
expiry date are re-examined (art. 65 RGGR) within one year of entry into force. -/
def aterroReexameOk (licenceHasExpiry : Bool) (inForce inspected : Date) : Bool :=
  licenceHasExpiry || decide (inspected ≤ passaFim (addMonths inForce 12))

/-- Source: DL 102-D/2020 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Establishments with no
electronic file under LUA must fill in the SILiAmb form within five years of entry into force. -/
def formularioSiliambOk (hasElectronicDossier : Bool) (inForce filled : Date) : Bool :=
  hasElectronicDossier || decide (filled ≤ passaFim (addMonths inForce (5 * 12)))

/-! ## Decreto-lei, art. 13 -/

/-- Source: DL 102-D/2020 [decreto] art. 13 (vigor 1900-01-01). Files of landfills technically tied
to an establishment under the Sistema da Indústria Responsável are sent to the licensing entities
within 90 working days of entry into force. -/
def processosTransferidos (inForce sent : Date) : Bool := decide (sent ≤ fimDiasUteis inForce 90)

/-- From 1 July 2021 the 90 working days end on 8 November. -/
example : [8, 9].map (fun d => processosTransferidos ⟨2021, 7, 1⟩ ⟨2021, 11, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Anexo I, art. 2 -/

/-- Source: DL 102-D/2020 [anexo] art. 2 n.º 2 a) (vigor 2023-02-11). Geologically stored CO₂ is excluded only below 100 000 t in total and for research, development or testing; otherwise only the capture-and-transport-for-storage limb applies. -/
def co2StorageExcludedByQuantity (tonnes : Nat) (forResearchOrTesting : Bool) : Bool :=
  decide (tonnes < 100000) && forResearchOrTesting

/-- What art. 2 n.os 2 b) to g) and 3 exclude, with the facts each exclusion needs. -/
inductive ExcludedMaterial where
  /-- n.º 2 b): land in situ, unexcavated soil and buildings. -/
  | landInSitu (remediation : Bool)
  /-- n.º 2 c): clean soil and natural materials excavated in construction works. -/
  | excavatedSoil (naturalStateForConstruction onExcavationSite : Bool)
  /-- n.º 2 d). -/
  | radioactive
  /-- n.º 2 e). -/
  | explosives
  /-- n.º 2 f): faecal matter outside n.º 3 c), straw and other natural non-hazardous material. -/
  | naturalFarmMaterial (usedInFarmingForestryOrEnergy harmlessMethods : Bool)
  /-- n.º 2 g): sediments moved inside surface waters. -/
  | sediments (forWaterOrLandManagement shownNonHazardous : Bool)
  /-- n.º 3 a). -/
  | wastewater
  /-- n.º 3 b): waste of the extractive industries. -/
  | extractive (underDL10_2010 : Bool)
  /-- n.º 3 c): animal by-products. -/
  | animalByProducts (toIncinerationLandfillBiogasOrCompost : Bool)
  /-- n.º 3 d): carcasses of animals not slaughtered. -/
  | carcasses (disposedUnderReg1069_2009 : Bool)
  /-- n.º 3 e): feed materials. -/
  | feedMaterials (withAnimalByProducts : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 2 n.º 2 b) to g), n.º 3 (vigor 2023-02-11). The material is
outside the regime. -/
def excludedFromRegime : ExcludedMaterial → Bool
  | .landInSitu remediation => !remediation
  | .excavatedSoil naturalState onSite => naturalState && onSite
  | .radioactive | .explosives | .wastewater => true
  | .naturalFarmMaterial used harmless => used && harmless
  | .sediments management nonHazardous => management && nonHazardous
  | .extractive underDL10_2010 => underDL10_2010
  | .animalByProducts treated => !treated
  | .carcasses disposed => disposed
  | .feedMaterials withByProducts => !withByProducts

/-- Animal by-products sent to a composting unit, and contaminated soil under remediation, are
inside the regime. -/
example : [ExcludedMaterial.animalByProducts true, .animalByProducts false, .landInSitu true].map
    excludedFromRegime = [false, true, false] := by decide

/-! ## Anexo I, art. 6-A -/

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 2 (vigor 2024-03-27). A supplier of an article containing a candidate-list substance above 0,1 % m/m (100 milli-percent, strict) must notify ECHA under art. 33 REACH. -/
def mustNotifyEcha (isArticleSupplier containsCandidateSubstance : Bool) (concMilliPct : Nat) : Bool :=
  isArticleSupplier && containsCandidateSubstance && decide (100 < concMilliPct)

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 3 (vigor 2024-03-27). Notification (and any update) precedes the placing on the market. -/
def notifiedBeforeMarket (notified placed : Date) : Bool := decide (notified ≤ placed)

/-- Source: DL 102-D/2020 [anexo] art. 6-A n.º 4 (vigor 2024-03-27). When new substances join the
list, the notification is due at most three months after the listing enters into force. -/
def newSubstanceDeadline (listingInForce : Date) : Date := passaFim (addMonths listingInForce 3)

/-- Three months from 5 January 2026 end on Easter Sunday. -/
example : newSubstanceDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-! ## Anexo I, art. 11 -/

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 1 (vigor 2026-11-01). A public waste system may collect, transport and treat waste outside the public-service reserve only if all of: (a) request, (b) proven absence of private offer, (c) waste suitable in quality and quantity. -/
def publicSystemMayServe (requested noPrivateOffer suitable : Bool) : Bool :=
  requested && noPrivateOffer && suitable

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 2 (vigor 2026-11-01). Absence of private offer: the commercial terms are manifestly abusive and objectively make access unviable (inequitable pricing or restrictive practices are examples, not required). -/
def absenceOfPrivateOffer (manifestlyAbusive objectivelyUnviable : Bool) : Bool :=
  manifestlyAbusive && objectivelyUnviable

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 3 (vigor 2026-11-01). The activity comes after the
opinions of AdC, ANR and ERSAR, given whatever their content, and, where applicable, needs the
owner entity's authorisation. -/
def activityAuthorised (opinionAdC opinionANR opinionERSAR authRequired authGranted : Bool) :
    Bool :=
  opinionAdC && opinionANR && opinionERSAR && (!authRequired || authGranted)

/-- Source: DL 102-D/2020 [anexo] art. 11 n.º 4 c) (vigor 2026-11-01). The consideration must cover
the activity's full costs, on terms compatible with those of the market (a judgment, input). -/
def considerationAdequate (consideration costs : Cents) (marketTerms : Bool) : Bool :=
  decide (costs ≤ consideration) && marketTerms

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

/-- The costs of art. 13 n.º 3, in cents. -/
structure ProducerCosts where
  /-- a) i): separate collection, transport and treatment. -/
  collectionTreatment : Cents
  /-- a) i): revenues from reuse, sales and unclaimed deposits. -/
  revenues : Cents
  /-- a) ii). -/
  info : Cents
  /-- a) iii). -/
  data : Cents
  /-- c): the necessary cost of an economically efficient management. -/
  necessary : Cents

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 3 a) (vigor 2025-05-23). -/
def netCost (c : ProducerCosts) : Cents :=
  c.collectionTreatment - c.revenues + c.info + c.data

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 3 a), n.º 5 (vigor 2025-05-23). The producers bear the
net cost; at least 80 % of it when the sharing with waste producers or distributors is justified
(`sharingJustified`, a judgment on the management and the viability of the regime). -/
def coversCosts (sharingJustified : Bool) (contribution : Cents) (c : ProducerCosts) : Bool :=
  if sharingJustified then decide (80 * netCost c ≤ 100 * contribution)
  else decide (netCost c ≤ contribution)

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 3 a) and c), n.º 4, n.º 5 (vigor 2025-05-23).
Producers' financial contribution: it covers the costs of a) except for the exempt streams, and
never exceeds the necessary cost of efficient management. -/
def contributionCompliant (s : Stream) (sharingJustified : Bool) (contribution : Cents)
    (c : ProducerCosts) : Bool :=
  (s != .other || coversCosts sharingJustified contribution c) &&
    decide (contribution ≤ c.necessary)

/-- With costs of 100 euros, a contribution of 80 euros complies only if the sharing is justified,
and one of 79 euros never does. -/
example : [(true, 8000), (false, 8000), (true, 7900)].map (fun (shared, paid) =>
    contributionCompliant .other shared paid ⟨10000, 0, 0, 0, 10000⟩) = [true, false, false] := by
  decide

/-- Source: DL 102-D/2020 [anexo] art. 13 n.os 6 and 7 (vigor 2025-05-23). An authorised representative established in Portugal is optional for producers in another Member State (n.º 6) and mandatory for distance sellers to end users in Portugal from another Member State or a third country (n.º 7). -/
def representativeRequired (distanceSellerToEndUsersInPT establishedInPortugal : Bool) : Bool :=
  distanceSellerToEndUsersInPT && !establishedInPortugal

/-- Source: DL 102-D/2020 [anexo] art. 13 n.º 11 (vigor 2025-05-23). Existing EPR systems must comply with the art. 13 requirements by 5 January 2023. -/
def existingSystemCompliantByDeadline (compliantFrom : Date) : Bool := decide (compliantFrom ≤ ⟨2023, 1, 5⟩)

/-- Where n.º 3 a) applies without sharing, a contribution is feasible only if net cost does not
exceed the necessary cost: otherwise a) and c) cannot both hold. -/
theorem contribution_a_c_conflict (contribution : Cents) (c : ProducerCosts)
    (h : contributionCompliant .other false contribution c = true) :
    netCost c ≤ c.necessary := by
  simp [contributionCompliant, coversCosts] at h
  exact Int.le_trans h.1 h.2

/-- For the exempt streams n.º 4 removes the lower bound, so zero contribution passes when the
necessary cost is non-negative. -/
theorem contribution_exempt_zero (sharingJustified : Bool) (c : ProducerCosts)
    (h : 0 ≤ c.necessary) : contributionCompliant .eee sharingJustified 0 c = true := by
  simp [contributionCompliant]
  omega

/-! ## Anexo I, arts. 18 and 19 -/

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). Municipal, intermunicipal and
multimunicipal action plans are prepared by 31 December 2023. -/
def planPreparedOnTime (prepared : Date) : Bool := decide (prepared ≤ passaFim ⟨2023, 12, 31⟩)

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). The ANR (or regional authority)
approves within 120 working days of submission. -/
def planApprovalOnTime (submitted approved : Date) : Bool :=
  decide (approved ≤ fimDiasUteis submitted 120)

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 2 (vigor 2025-05-23). Opinion of the ARR and ERSAR
within 60 working days (read as running from submission, the text gives no other start). -/
def planOpinionOnTime (submitted opinion : Date) : Bool :=
  decide (opinion ≤ fimDiasUteis submitted 60)

/-- 31 December 2023 is a Sunday. Of a plan submitted on 2 March 2026, the opinion is due by 27 May
and the approval by 21 August. -/
example : [2, 3].map (fun d => planPreparedOnTime ⟨2024, 1, d⟩) = [true, false] ∧
    [27, 28].map (fun d => planOpinionOnTime ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩) = [true, false] ∧
    [21, 24].map (fun d => planApprovalOnTime ⟨2026, 3, 2⟩ ⟨2026, 8, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 18 n.º 6 (vigor 2025-05-23). Municipal waste projects are financeable only if provided for in an approved plan. -/
def projectFinanceable (inApprovedPlan : Bool) : Bool := inApprovedPlan

/-- The day is at or after the midpoint of a plan that runs from `start` to `finish`. -/
def pastMidpoint (start finish day : Date) : Bool :=
  decide (start.toDays + finish.toDays ≤ 2 * day.toDays)

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 2 (vigor 2025-05-23). On `today` an assessment of a
national plan or prevention programme is due: its midpoint is reached and there was none since, or
six years have passed since the last one (or since the start, if there was none). -/
def nationalReviewDue (start finish : Date) (lastReview : Option Date) (today : Date) : Bool :=
  (pastMidpoint start finish today && !lastReview.any (pastMidpoint start finish)) ||
    decide (addMonths (lastReview.getD start) (6 * 12) ≤ today)

/-- A plan of 2020 to 2030 reaches its midpoint on 2 July 2025. In a plan of 2019 to 2030 last
assessed on 1 March 2026, past the midpoint, the next one is due on 1 March 2032. -/
example : [1, 2].map (fun d => nationalReviewDue ⟨2020, 1, 1⟩ ⟨2030, 12, 31⟩ none ⟨2025, 7, d⟩) =
      [false, true] ∧
    [(2032, 2, 29), (2032, 3, 1)].map (fun (y, m, d) => nationalReviewDue ⟨2019, 1, 1⟩
      ⟨2030, 12, 31⟩ (some ⟨2026, 3, 1⟩) ⟨y, m, d⟩) = [false, true] := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 3 (vigor 2025-05-23). Municipal action plans are
reviewed within eight months of approval of the revised national municipal-waste plan. -/
def actionPlanReviewDeadline (nationalApproval : Date) : Date :=
  passaFim (addMonths nationalApproval 8)

/-- Source: DL 102-D/2020 [anexo] art. 19 n.º 5 (vigor 2025-05-23). Results of assessments and
revisions are published within three months of the end of the assessment or approval of the
revision. -/
def publicationDeadline (assessmentEnd : Date) : Date := passaFim (addMonths assessmentEnd 3)

/-- Both periods end on a Sunday: 6 September and 5 April 2026. -/
example : actionPlanReviewDeadline ⟨2026, 1, 6⟩ = ⟨2026, 9, 7⟩ ∧
    publicationDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ := by
  decide +kernel

/-! ## Anexo I, art. 23 -/

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 1 (vigor 2025-05-23). Restaurants producing more than
9 t of bio-waste a year (in kilograms) must adopt food-waste measures by 31 December 2023. -/
def restaurantMustAct (biowasteKgPerYear : Nat) : Bool := decide (9000 < biowasteKgPerYear)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 2 (vigor 2025-05-23). Agri-food industries, caterers, supermarkets and hypermarkets with more than 10 employees must adopt measures by 31 December 2023. -/
def otherSectorMustAct (employees : Nat) : Bool := decide (10 < employees)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.os 1 and 2 (vigor 2025-05-23). Measures adopted by 31 December 2023. -/
def foodWasteMeasuresOnTime (adopted : Date) : Bool := decide (adopted ≤ ⟨2023, 12, 31⟩)

/-- Source: DL 102-D/2020 [anexo] art. 23 n.º 4 (vigor 2025-05-23). From 1 January 2024 retailers, food producers, wholesalers and restaurants may not discard still-consumable food where safe outlets exist. -/
def discardProhibited (inCoveredSector stillConsumable safeOutletExists : Bool) (d : Date) : Bool :=
  decide (⟨2024, 1, 1⟩ ≤ d) && inCoveredSector && stillConsumable && safeOutletExists

/-! ## Anexo I, art. 26 -/

/-- Source: DL 102-D/2020 [anexo] art. 26 n.os 1 and 3 (vigor 2023-02-11). Producers of more than
1000 t of hazardous waste a year (in kilograms) submit a six-year minimisation plan to ANR, unless
the installation is under DL 127/2013. -/
def minimisationPlanDue (hazardousKgPerYear : Nat) (underDL127_2013 : Bool) : Bool :=
  decide (1000000 < hazardousKgPerYear) && !underDL127_2013

/-- Source: DL 102-D/2020 [anexo] art. 26 n.º 1 (vigor 2023-02-11). The plan is submitted by 1
January 2024. -/
def minimisationPlanOnTime (submitted : Date) : Bool :=
  decide (submitted ≤ passaFim ⟨2024, 1, 1⟩)

example : [2, 3].map (fun d => minimisationPlanOnTime ⟨2024, 1, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 26 n.º 2 (vigor 2023-02-11). Status reports to ANR every five
years (read as from the submission of the plan). -/
def nextStatusReport (planSubmitted : Date) : Date := addMonths planSubmitted (5 * 12)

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

/-- Source: DL 102-D/2020 [anexo] art. 29 n.º 2 a) (vigor 2023-02-11). Waste stored at the place of
production since `since`, by producers outside art. 9 n.º 2, may still be there on `day`: at most
three years, unless a licensing regime approves other conditions. -/
def productionSiteStorageOk (licensingRegimeSetsOtherTerms : Bool) (since day : Date) : Bool :=
  licensingRegimeSetsOtherTerms || decide (day ≤ addMonths since (3 * 12))

/-- Source: DL 102-D/2020 [anexo] art. 35 n.º 2 (vigor 2026-11-01). Preliminary storage at the
facility lasts at most three years. -/
def preliminaryStorageOk (since day : Date) : Bool := decide (day ≤ addMonths since (3 * 12))

/-- Three years and one day are more than three years. -/
example : [10, 11].map (fun d => preliminaryStorageOk ⟨2023, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false] := by decide

/-- The producer's limit and that of the collection network are the same three years. -/
theorem storage_limits_agree (since day : Date) :
    productionSiteStorageOk false since day = preliminaryStorageOk since day := by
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

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Restaurant and industrial
bio-waste producers must separate at source by 31 December 2022 if above 25 t a year (in kilograms),
otherwise by 31 December 2023. -/
def biowasteSeparationDeadline (kgPerYear : Nat) : Date :=
  if 25000 < kgPerYear then ⟨2022, 12, 31⟩ else ⟨2023, 12, 31⟩

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Separation is on time if done by
the deadline. -/
def biowasteSeparatedOnTime (kgPerYear : Nat) (done : Date) : Bool :=
  decide (done ≤ biowasteSeparationDeadline kgPerYear)

/-- Exactly 25 t a year falls in the later deadline, 25,4 t in the earlier one. -/
theorem biorresiduos_cliff :
    biowasteSeparationDeadline 25000 = ⟨2023, 12, 31⟩ ∧
      biowasteSeparationDeadline 25400 = ⟨2022, 12, 31⟩ := by
  decide

/-- Last day for the ANR to set the quality levels for bio-waste and to publish the technical norms
of the collection centres: one year from the publication.

Source: DL 102-D/2020 [anexo] art. 30 n.º 4 (vigor 1900-01-01).
Source: DL 102-D/2020 [anexo] art. 35 n.º 4 (vigor 2026-11-01). -/
def anrNormsDeadline (publication : Date) : Date := passaFim (addMonths publication 12)

/-- The act was published on 10 December 2020. -/
example : anrNormsDeadline ⟨2020, 12, 10⟩ = ⟨2021, 12, 10⟩ := by decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 30 n.º 5 (vigor 1900-01-01). Home and community composting and other local solutions need no licence under art. 59 but must follow art. 66's general rules and be registered with the municipal system. -/
def localCompostingLawful (followsArt66 registered : Bool) : Bool := followsArt66 && registered

end Law.Acts.DL_102_D_2020.P001
