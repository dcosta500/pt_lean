import Law.Common

/-!
# DL 57/2017 (radio equipment: placing on the market) — batch P001

Articles formalized (text and `vigor` read from `data/dre.sqlite3`): art. 3 (definitions that have decidable
content), art. 11 (manufacturer's duties and the "importer/distributor deemed manufacturer" rule), art. 12
(authorised representative), art. 13 (importer's duties, deemed manufacturer), art. 15 (identification of the
economic operator, 10 years), art. 22 n.º 5 and n.º 4 (notification, two-week objection window), art. 27
(request for notification, 5-day request to IPAC), art. 30 (notification procedure), art. 35 (market
surveillance procedure), arts. 44 and 45 (coima frames, offence catalogue, accessory sanction of forfeiture).

## Modelling choices and readings
* Letters of an `alínea` are `Char`s; the number of an `n.º` is a `Nat`.
* Facts the text leaves to judgment ("quando considerar apropriado", "quando considere ou tenha motivos para
  crer", "risco") are Boolean inputs of `OperatorSituation`; whether a duty was performed is the input
  `done : Char → Bool`.
* "Dias" and "semanas" are counted as calendar days (7 per week); the text does not say "dias úteis".
  "Durante 10 anos a contar da data" is read as: the duty lasts up to and including the day on which the 10th
  anniversary falls (`retentionEnd`); a 29 February start is clamped to 28 February.
* "Nas duas semanas seguintes" to a notification: the window is the 14 days after the notification date
  (day 1 to day 14); an objection on day 14 still blocks, the body may start from day 15.
* Company size (micro/small/medium/large) is an input (`Size`); its definition is outside this act.
* Art. 3: only definitions with a decidable core are encoded (hertzian waves, radio equipment, the roles of
  manufacturer, importer, distributor, authorised representative, recall v. withdrawal, making available).
  Definitions that merely point to a Regulation or another act (a, d, e, i, l, m, n, p, q, t, u, v, w, x on
  their face) are not separately encoded.
* Art. 35: "operador económico" and "autoridade" duties of cooperation (n.º 2, n.º 7, n.º 14) have no
  decidable condition beyond the corrective-measure deadline of n.º 3 / n.º 8 and are left to the
  coima articles. n.º 5 (reading of Regulation 765/2008) is reference only.
  Drafting observation (not formalized as a theorem): n.º 13 starts the three months on receipt of "as
  informações referidas no n.º 7", but n.º 7 is an operator duty and contains no information; the information
  communications are in n.º 9 and n.º 10. `ProvisionalMeasure.justified` counts from receipt of the n.º 9
  communication.

## FINDINGS
* `mandate_sanction_mismatch`, `mandate_delegating_e_conforms`, `mandate_delegating_b_not_sanctioned`:
  art. 12 n.º 2 forbids the manufacturer to delegate duties a) to d) of art. 11 n.º 1, but art. 44 n.º 2 o)
  sanctions "a designação de mandatário para o exercício dos deveres previstos nas alíneas a), c), d) e e)
  ... em violação do disposto no n.º 2 do artigo 12.º". Delegating e) (declaration and CE marking) is listed
  as an offence although art. 12 n.º 2 does not forbid it (so it is not "em violação" of it), while delegating
  b) (use in a Member State) is forbidden but not listed. Depends on reading the letters as printed (no
  other paragraph or cited article corrects them) and on reading "em violação do disposto" as a condition.

## Observations (not findings)
* `art44_art11_uncited`, `art45_art13_uncited`: no offence cites art. 11 n.º 1 c) (technical documentation;
  reached only via the reference to art. 21 in art. 44 n.º 3 f)) nor art. 13 n.º 2 c); the latter is
  plausibly covered by art. 45 n.º 2 b) ("informações ... referidas no artigo 11.º").
* `frame_adjacent_gravities_overlap`: for every size the leve and grave frames overlap, and so do grave and
  muito grave; `frame_all_ten_to_one`: every maximum is exactly ten times the minimum.
* `arts_44_45_same_frames`: the three frames of art. 44 and of art. 45 are identical.
* `importer_readings_differ`: art. 11 n.º 2 b) (alteration "em desconformidade com a atual legislação") and
  art. 13 n.º 3 b) (alteration such that conformity "possa ser afetada") are different triggers; for an
  importer the second is broader and both apply.

## Left out
Art. 3 definitions listed above; art. 22 n.º 1–3 (competence of IPQ), art. 22 n.º 4 and art. 30 n.º 2 only as
the "uses the Commission's electronic tool" condition; art. 35 n.º 2, n.º 5, n.º 7, n.º 14 (see above).
-/

namespace Law.Acts.DL_57_2017.P001

open Law

/-! ## Calendar helpers -/

/-- `n` calendar months after `t`, day clamped to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of the "10 anos a contar da data" retention/identification periods (see header). -/
def retentionEnd (start : Date) : Date := addMonths start 120

/-- Number of calendar days in `w` weeks. -/
def weeks (w : Nat) : Nat := 7 * w

/-- Cents from euros. -/
def eur (x : Nat) : Cents := (x : Int) * 100

/-! ## Article 3 — Definições -/

/-- Source: DL 57/2017 [decreto] art. 3 r) (vigor 1900-01-01). Hertzian waves: electromagnetic waves with frequency below 3 000 GHz (input in milli-GHz) that propagate without artificial guides. -/
def isHertzianWave (freqMilliGHz : Nat) (propagatesWithoutArtificialGuide : Bool) : Bool :=
  decide (freqMilliGHz < 3000 * 1000) && propagatesWithoutArtificialGuide

/-- Facts about a product used by the definition of radio equipment. -/
structure ProductFacts where
  electricalOrElectronic : Bool
  /-- intentionally transmits and/or receives hertzian waves for radiocommunication and/or radiodetermination -/
  intentionallyTransmitsOrReceives : Bool
  /-- must be fitted with an accessory (such as an antenna) to transmit/receive intentionally for those purposes -/
  needsAccessoryToTransmitOrReceive : Bool

/-- Source: DL 57/2017 [decreto] art. 3 h) (vigor 1900-01-01). Radio equipment: an electrical or electronic product that intentionally transmits/receives hertzian waves for radiocommunication/radiodetermination, or that must be fitted with an accessory to do so. -/
def isRadioEquipment (p : ProductFacts) : Bool :=
  p.electricalOrElectronic && (p.intentionallyTransmitsOrReceives || p.needsAccessoryToTransmitOrReceive)

/-- Facts about a person used by the role definitions of article 3. -/
structure PersonFacts where
  establishedInEU : Bool
  manufacturesOrHasDesignedOrManufactured : Bool
  marketsUnderOwnNameOrBrand : Bool
  placesThirdCountryEquipmentOnEUMarket : Bool
  writtenMandateFromManufacturer : Bool
  makesAvailableOnMarket : Bool

/-- Source: DL 57/2017 [decreto] art. 3 j) (vigor 1900-01-01). Manufacturer: makes or has designed/made radio equipment and markets it under own name or brand. -/
def isManufacturer (p : PersonFacts) : Bool :=
  p.manufacturesOrHasDesignedOrManufactured && p.marketsUnderOwnNameOrBrand

/-- Source: DL 57/2017 [decreto] art. 3 k) (vigor 1900-01-01). Importer: person established in the EU who places equipment from third countries on the EU market. -/
def isImporter (p : PersonFacts) : Bool :=
  p.establishedInEU && p.placesThirdCountryEquipmentOnEUMarket

/-- Source: DL 57/2017 [decreto] art. 3 o) (vigor 1900-01-01). Authorised representative: person established in the EU mandated in writing by the manufacturer. -/
def isAuthorisedRepresentative (p : PersonFacts) : Bool :=
  p.establishedInEU && p.writtenMandateFromManufacturer

/-- Source: DL 57/2017 [decreto] art. 3 g) (vigor 1900-01-01). Distributor: a person in the supply chain, other than the manufacturer or the importer, who makes equipment available on the market. -/
def isDistributor (p : PersonFacts) : Bool :=
  p.makesAvailableOnMarket && !isManufacturer p && !isImporter p

/-- Source: DL 57/2017 [decreto] art. 3 s) (vigor 1900-01-01). Economic operators: the manufacturer, the authorised representative, the importer and the distributor. -/
def isEconomicOperator (p : PersonFacts) : Bool :=
  isManufacturer p || isAuthorisedRepresentative p || isImporter p || isDistributor p

/-- Source: DL 57/2017 [decreto] art. 3 f) (vigor 1900-01-01). Making available on the market: offering for distribution, consumption or use in the EU in the course of a commercial activity, whether paid or free of charge (so the price is irrelevant). -/
def madeAvailableOnMarket (offeredForDistributionConsumptionOrUse inCommercialActivity : Bool) : Bool :=
  offeredForDistributionConsumptionOrUse && inCommercialActivity

/-- The two measures of article 3 y) and z). -/
inductive MeasureKind | recall | withdrawal
  deriving DecidableEq, Repr

/-- Source: DL 57/2017 [decreto] art. 3 y) (vigor 1900-01-01); art. 3 z) (vigor 1900-01-01). Recall obtains the return of equipment already made available to the end user; withdrawal prevents the making available of equipment still in the supply chain. -/
def measureKind (alreadyWithEndUser : Bool) : MeasureKind :=
  if alreadyWithEndUser then .recall else .withdrawal

/-! ## Situation of an operator (articles 11 and 13) -/

/-- What an operator did and which triggers of its duties hold. `done c` says the duty of alínea `c` was performed. -/
structure OperatorSituation where
  done : Char → Bool
  emitsHertzianWavesIntentionally : Bool
  /-- restrictions on putting into service or requirements of authorisation of use exist -/
  hasUseRestrictions : Bool
  /-- the equipment is one of those referred to in the n.º 4 of article 4 (charging capabilities) -/
  chargingEquipment : Bool
  /-- considers or has reasons to believe the equipment is not in conformity -/
  considersNonConforming : Bool
  presentsRisk : Bool
  /-- considers sampling tests appropriate given the risk (judgment) -/
  samplingAppropriate : Bool
  /-- a reasoned request for information/documentation from the market surveillance authority was made -/
  reasonedRequest : Bool
  /-- the market surveillance authority asked for cooperation -/
  cooperationRequested : Bool

/-- Alíneas a) to w) of art. 11 n.º 1. -/
def art11Letters : List Char :=
  ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r','s','t','u','v','w']

/-- Alíneas a) to q) of art. 13 n.º 2. -/
def art13Letters : List Char :=
  ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q']

/-- Source: DL 57/2017 [decreto] art. 11 n.º 1 (vigor 2024-04-06). Whether the manufacturer's duty of alínea `c` is triggered: always, except the conditional ones (n) only if it emits intentionally, (p) only with use restrictions, (u)(v)(w) only for charging equipment, (i) when sampling is appropriate, (q) when it considers the equipment non-conforming, (r) if it presents a risk, (s) on reasoned request, (t) on request for cooperation. -/
def duty11Applies (s : OperatorSituation) (c : Char) : Bool :=
  if c ∉ art11Letters then false else
  match c with
  | 'i' => s.samplingAppropriate
  | 'n' => s.emitsHertzianWavesIntentionally
  | 'p' => s.hasUseRestrictions
  | 'q' => s.considersNonConforming
  | 'r' => s.presentsRisk
  | 's' => s.reasonedRequest
  | 't' => s.cooperationRequested
  | 'u' | 'v' | 'w' => s.chargingEquipment
  | _ => true

/-- Source: DL 57/2017 [decreto] art. 11 n.º 1 (vigor 2024-04-06). The manufacturer breaches the duty of alínea `c` iff it applies and was not performed. -/
def breached11 (s : OperatorSituation) (c : Char) : Bool :=
  duty11Applies s c && !s.done c

/-- Source: DL 57/2017 [decreto] art. 11 n.º 1 f) (vigor 2024-04-06). Technical documentation and EU declaration of conformity must be kept for 10 years from placing on the market: the duty still runs on `today` iff `today` is not after `retentionEnd placed`. -/
def mustStillKeepDocumentation (placedOnMarket today : Date) : Bool :=
  decide (today ≤ retentionEnd placedOnMarket)

/-- Source: DL 57/2017 [decreto] art. 11 n.º 2 (vigor 2024-04-06). An importer or distributor is deemed a manufacturer (and bound by the same duties) when it places equipment on the market in its own name or under its own brand, or alters equipment already on the market in non-conformity with the legislation. -/
def deemedManufacturer11 (isImporterOrDistributor ownNameOrBrand alterationBreachesLegislation : Bool) : Bool :=
  isImporterOrDistributor && (ownNameOrBrand || alterationBreachesLegislation)

/-! ## Article 12 — Mandatário -/

/-- A manufacturer's mandate: written or not, the art. 11 n.º 1 duties it delegates, the acts it permits. -/
structure Mandate where
  inWriting : Bool
  delegatedDuties : List Char
  /-- which of the acts a), b), c) of art. 12 n.º 3 the mandate allows -/
  permittedActs : List Char

/-- Alíneas of art. 11 n.º 1 that "não podem ser objeto de mandato" (art. 12 n.º 2): a) to d). -/
def nonDelegableDuties : List Char := ['a','b','c','d']

/-- The acts a), b), c) that the mandate must permit (art. 12 n.º 3). -/
def mandatoryMandateActs : List Char := ['a','b','c']

/-- Source: DL 57/2017 [decreto] art. 12 n.º 1 (vigor 2022-12-29); art. 12 n.º 2 (vigor 2022-12-29); art. 12 n.º 3 (vigor 2022-12-29). The mandate is designated in writing, does not delegate duties a) to d) of the manufacturer, and permits at least acts a), b) and c). -/
def mandateConforms (m : Mandate) : Bool :=
  m.inWriting &&
  m.delegatedDuties.all (fun d => d ∉ nonDelegableDuties) &&
  mandatoryMandateActs.all (fun a => a ∈ m.permittedActs)

/-- Source: DL 57/2017 [decreto] art. 12 n.º 3 a) (vigor 2022-12-29). The mandatary must be able to keep the declaration and technical documentation at the authorities' disposal for 10 years from placing on the market. -/
def mandataryMustHoldDocuments (placedOnMarket today : Date) : Bool :=
  decide (today ≤ retentionEnd placedOnMarket)

/-! ## Article 13 — Deveres do importador -/

/-- Source: DL 57/2017 [decreto] art. 13 n.º 1 (vigor 2024-04-06). An importer may place on the market only equipment conforming to the essential requirements. -/
def importerMayPlace (conformsToEssentialRequirements : Bool) : Bool :=
  conformsToEssentialRequirements

/-- Source: DL 57/2017 [decreto] art. 13 n.º 2 (vigor 2024-04-06). Whether the importer's duty of alínea `c` is triggered: (d) and (k) when it considers the equipment non-conforming, (e) and (l) if there is a risk, (j) when sampling is appropriate, (n) on reasoned request, (o) on request for cooperation, (p) and (q) for charging equipment; the others always. -/
def duty13Applies (s : OperatorSituation) (c : Char) : Bool :=
  if c ∉ art13Letters then false else
  match c with
  | 'd' | 'k' => s.considersNonConforming
  | 'e' | 'l' => s.presentsRisk
  | 'j' => s.samplingAppropriate
  | 'n' => s.reasonedRequest
  | 'o' => s.cooperationRequested
  | 'p' | 'q' => s.chargingEquipment
  | _ => true

/-- Source: DL 57/2017 [decreto] art. 13 n.º 2 (vigor 2024-04-06). The importer breaches the duty of alínea `c` iff it applies and was not performed. -/
def breached13 (s : OperatorSituation) (c : Char) : Bool :=
  duty13Applies s c && !s.done c

/-- Source: DL 57/2017 [decreto] art. 13 n.º 2 m) (vigor 2024-04-06). The importer keeps a copy of the declaration of conformity for 10 years from placing on the market. -/
def importerMustKeepDeclaration (placedOnMarket today : Date) : Bool :=
  decide (today ≤ retentionEnd placedOnMarket)

/-- Source: DL 57/2017 [decreto] art. 13 n.º 3 (vigor 2024-04-06). An importer is deemed a manufacturer (bound by the manufacturer's duties) when it places equipment on the market in its own name or brand, or alters equipment already on the market so that conformity may be affected. -/
def deemedManufacturer13 (ownNameOrBrand alterationMayAffectConformity : Bool) : Bool :=
  ownNameOrBrand || alterationMayAffectConformity

/-! ## Article 15 — Identificação do operador económico -/

/-- Source: DL 57/2017 [decreto] art. 15 n.º 1 (vigor 1900-01-01); art. 15 n.º 2 (vigor 1900-01-01). On request of the market surveillance authorities the operator must identify who supplied it and whom it supplied, and must be able to do so for 10 years after the equipment was supplied to it, respectively after it supplied it (`supplyDate` is that date). -/
def mustBeAbleToIdentify (supplyDate today : Date) : Bool :=
  decide (today ≤ retentionEnd supplyDate)

/-! ## Articles 22, 27, 30 — notification of conformity assessment bodies -/

/-- Number of days of the two-week objection window. -/
def objectionWindowDays : Nat := weeks 2

/-- A body may start its activity only if, in the window after the notification (days 1 to 14), the
Commission and the Member States raised no objection, and the window is over. -/
def mayStartActivity (notified : Date) (objections : List Date) (today : Date) : Bool :=
  let e := notified.addDays objectionWindowDays
  decide (e < today) && !(objections.any fun o => decide (notified < o) && decide (o ≤ e))

/-- Source: DL 57/2017 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Bodies may start the activities for which notification was requested only if, in the two weeks following, neither the Commission nor the Member States raised objections. -/
def mayStartActivityArt22 (notified : Date) (objections : List Date) (today : Date) : Bool :=
  mayStartActivity notified objections today

/-- Source: DL 57/2017 [decreto] art. 22 n.º 4 (vigor 1900-01-01); art. 30 n.º 2 (vigor 1900-01-01). Notification of the Commission uses the electronic notification tool created and managed by the Commission. -/
def notificationMeansValid (usesCommissionElectronicTool : Bool) : Bool :=
  usesCommissionElectronicTool

/-- Channels for the request for notification (art. 27 n.º 1 and n.º 2). -/
inductive RequestChannel
  | balcaoDoEmpreendedor
  | ipqPortalForm
  | otherMeansProvidedByLaw
  deriving DecidableEq, Repr

/-- Source: DL 57/2017 [decreto] art. 27 n.º 1 (vigor 1900-01-01); art. 27 n.º 2 (vigor 1900-01-01). The request goes through the standard electronic form on the Balcão do Empreendedor; only if the electronic platforms are unavailable may another legal means (such as the IPQ portal form) be used. -/
def requestChannelValid (platformsUnavailable : Bool) : RequestChannel → Bool
  | .balcaoDoEmpreendedor => true
  | .ipqPortalForm => platformsUnavailable
  | .otherMeansProvidedByLaw => platformsUnavailable

/-- Source: DL 57/2017 [decreto] art. 27 n.º 3 (vigor 1900-01-01). IPQ asks IPAC within five days after the form is submitted (counted as calendar days, see header). -/
def ipacRequestDeadline (formSubmitted : Date) : Date :=
  formSubmitted.addDays 5

/-- Source: DL 57/2017 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The request to IPAC is timely iff made no later than `ipacRequestDeadline`. -/
def ipacRequestTimely (formSubmitted requested : Date) : Bool :=
  decide (requested ≤ ipacRequestDeadline formSubmitted)

/-- Source: DL 57/2017 [decreto] art. 27 n.º 3 a) (vigor 1900-01-01); art. 27 n.º 3 b) (vigor 1900-01-01). The accreditation certificate and technical annex must attest both that the applicant meets the requirements of the accreditation article and its competence for the modules and equipment types concerned. -/
def accreditationAttestationSufficient (attestsRequirementsMet attestsCompetenceForModulesAndEquipment : Bool) : Bool :=
  attestsRequirementsMet && attestsCompetenceForModulesAndEquipment

/-- Source: DL 57/2017 [decreto] art. 30 n.º 1 (vigor 1900-01-01). IPQ may notify only bodies that meet the requirements of the accreditation article. -/
def ipqMayNotify (bodyMeetsRequirements : Bool) : Bool :=
  bodyMeetsRequirements

/-- Contents of a notification (art. 30 n.º 3). -/
structure Notification where
  detailsOfConformityActivities : Bool
  conformityModules : Bool
  radioEquipmentConcerned : Bool
  relevantCompetenceCertificate : Bool

/-- Source: DL 57/2017 [decreto] art. 30 n.º 3 (vigor 1900-01-01). The notification must contain details of the activities, the modules, the equipment concerned and the competence certification. -/
def notificationComplete (n : Notification) : Bool :=
  n.detailsOfConformityActivities && n.conformityModules && n.radioEquipmentConcerned && n.relevantCompetenceCertificate

/-- Source: DL 57/2017 [decreto] art. 30 n.º 4 (vigor 1900-01-01). A body may act as notified body only if neither the Commission nor the Member States object in the two weeks following the notification. -/
def mayActAsNotifiedBody (notified : Date) (objections : List Date) (today : Date) : Bool :=
  mayStartActivity notified objections today

/-! ## Article 35 — Procedimento (equipamentos que apresentam risco / não cumprem) -/

/-- Source: DL 57/2017 [decreto] art. 35 n.º 1 (vigor 2024-04-06). The authorities must carry out an assessment of the equipment covering all relevant requirements when they consider it presents a risk to health, safety or other public-interest aspects, or fails at least one essential requirement. -/
def mustAssess (representsRisk failsAnEssentialRequirement : Bool) : Bool :=
  representsRisk || failsAnEssentialRequirement

/-- Source: DL 57/2017 [decreto] art. 35 n.º 3 (vigor 2024-04-06); art. 35 n.º 4 (vigor 2024-04-06). If the assessment finds non-compliance the authority must immediately require the operator to take corrective measures, withdraw or recall within a reasonable term it sets, proportionate to the risk, and must report the results and measures to the notified body concerned. Both obligations arise exactly when non-compliance is found. -/
def mustRequireCorrectiveMeasures (nonComplianceFound : Bool) : Bool :=
  nonComplianceFound

/-- Source: DL 57/2017 [decreto] art. 35 n.º 6 (vigor 2024-04-06). The authority must tell the Commission and the other Member States the results and measures when it considers the non-compliance is not limited to national territory. -/
def mustInformCommissionOfAssessment (nonComplianceFound notLimitedToNationalTerritory : Bool) : Bool :=
  nonComplianceFound && notLimitedToNationalTerritory

/-- Source: DL 57/2017 [decreto] art. 35 n.º 8 (vigor 2024-04-06). The authorities adopt provisional measures (prohibit or restrict making available, withdraw, recall) when the operator did not adopt the corrective measures within the term fixed under n.º 3; modelled as: non-compliance was found, the term has ended before `today`, and no adequate measure was adopted. -/
def mustAdoptProvisionalMeasures (nonComplianceFound : Bool) (deadline today : Date) (operatorAdoptedMeasures : Bool) : Bool :=
  nonComplianceFound && decide (deadline < today) && !operatorAdoptedMeasures

/-- Source: DL 57/2017 [decreto] art. 35 n.º 9 (vigor 2024-04-06). Whoever adopts provisional measures must immediately inform the Commission and the other Member States. -/
def mustInformOfProvisionalMeasures (provisionalMeasuresAdopted : Bool) : Bool :=
  provisionalMeasuresAdopted

/-- Items of the information of n.º 9 (n.º 10 a) to d)). -/
structure ProvisionalMeasureInfo where
  identificationAndOrigin : Bool
  natureOfNonComplianceAndRisk : Bool
  natureAndDurationOfNationalMeasures : Bool
  operatorsArguments : Bool

/-- Source: DL 57/2017 [decreto] art. 35 n.º 10 (vigor 2024-04-06). The information must contain, among other things, identification and origin, the nature of the alleged non-compliance and risk, the nature and duration of the national measures and the operator's arguments. -/
def provisionalInfoHasRequiredItems (i : ProvisionalMeasureInfo) : Bool :=
  i.identificationAndOrigin && i.natureOfNonComplianceAndRisk && i.natureAndDurationOfNationalMeasures && i.operatorsArguments

/-- Possible causes of non-compliance the authority must indicate (n.º 11). -/
inductive NonComplianceCause
  | essentialRequirementsNotMet
  | harmonisedStandardsDeficient
  deriving DecidableEq, Repr

/-- Source: DL 57/2017 [decreto] art. 35 n.º 11 (vigor 2024-04-06). The authority must also say whether the non-compliance is due to failing the essential requirements or to a deficiency of the harmonised standards (the cause is then one of two values). -/
def causeIndicated (c : Option NonComplianceCause) : Bool :=
  c.isSome

/-- Source: DL 57/2017 [decreto] art. 35 n.º 12 (vigor 2024-04-06). Every authority other than the one that started the procedure must immediately inform the Commission and the other Member States of the measures, additional data and any disagreement. -/
def mustInformUnderN12 (startedTheProcedure : Bool) : Bool :=
  !startedTheProcedure

/-- Source: DL 57/2017 [decreto] art. 35 n.º 13 (vigor 2024-04-06). A provisional measure is deemed justified if, within three months of receipt of the information, neither the Member States nor the Commission raised objections (the information counted is the one of n.º 9, see header). -/
def provisionalMeasureJustified (informationReceived : Date) (objections : List Date) (today : Date) : Bool :=
  let e := addMonths informationReceived 3
  decide (e < today) && !(objections.any fun o => decide (informationReceived ≤ o) && decide (o ≤ e))

/-! ## Articles 44 and 45 — coimas -/

/-- Gravity classes of the contraordenações. -/
inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Offender: natural person or company of a given size. -/
inductive Size | natural | micro | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DL 57/2017 [decreto] art. 44 n.º 4 (vigor 2024-04-06); art. 44 n.º 5 (vigor 2024-04-06); art. 44 n.º 6 (vigor 2024-04-06). Coima frame (minimum, maximum), in cents, by gravity and size of the offender. -/
def art44Frame : Gravity → Size → Cents × Cents
  | .leve, .natural => (eur 200, eur 2000)
  | .leve, .micro => (eur 400, eur 4000)
  | .leve, .small => (eur 1000, eur 10000)
  | .leve, .medium => (eur 2000, eur 20000)
  | .leve, .large => (eur 5000, eur 50000)
  | .grave, .natural => (eur 750, eur 7500)
  | .grave, .micro => (eur 1000, eur 10000)
  | .grave, .small => (eur 2500, eur 25000)
  | .grave, .medium => (eur 5000, eur 50000)
  | .grave, .large => (eur 12500, eur 125000)
  | .muitoGrave, .natural => (eur 1500, eur 15000)
  | .muitoGrave, .micro => (eur 2000, eur 20000)
  | .muitoGrave, .small => (eur 5000, eur 50000)
  | .muitoGrave, .medium => (eur 10000, eur 100000)
  | .muitoGrave, .large => (eur 25000, eur 250000)

/-- Source: DL 57/2017 [decreto] art. 45 n.º 4 (vigor 2024-04-06); art. 45 n.º 5 (vigor 2024-04-06); art. 45 n.º 6 (vigor 2024-04-06). Coima frame (minimum, maximum), in cents, for importers; the table is stated again in the text. -/
def art45Frame : Gravity → Size → Cents × Cents
  | .leve, .natural => (eur 200, eur 2000)
  | .leve, .micro => (eur 400, eur 4000)
  | .leve, .small => (eur 1000, eur 10000)
  | .leve, .medium => (eur 2000, eur 20000)
  | .leve, .large => (eur 5000, eur 50000)
  | .grave, .natural => (eur 750, eur 7500)
  | .grave, .micro => (eur 1000, eur 10000)
  | .grave, .small => (eur 2500, eur 25000)
  | .grave, .medium => (eur 5000, eur 50000)
  | .grave, .large => (eur 12500, eur 125000)
  | .muitoGrave, .natural => (eur 1500, eur 15000)
  | .muitoGrave, .micro => (eur 2000, eur 20000)
  | .muitoGrave, .small => (eur 5000, eur 50000)
  | .muitoGrave, .medium => (eur 10000, eur 100000)
  | .muitoGrave, .large => (eur 25000, eur 250000)

/-- Source: DL 57/2017 [decreto] art. 44 n.º 4 (vigor 2024-04-06). A coima is within the frame iff minimum ≤ amount ≤ maximum. -/
def withinFrame (frame : Gravity → Size → Cents × Cents) (g : Gravity) (s : Size) (amount : Cents) : Bool :=
  decide ((frame g s).1 ≤ amount) && decide (amount ≤ (frame g s).2)

/-- An offence is identified by the number of the n.º and the alínea. -/
abbrev Para := Nat × Char

def lettersAtoR : List Char :=
  ['a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r']

/-- Source: DL 57/2017 [decreto] art. 44 n.º 1 (vigor 2024-04-06); art. 44 n.º 2 (vigor 2024-04-06); art. 44 n.º 3 (vigor 2024-04-06). The offences of the manufacturer or authorised representative: n.º 1 a), b) (leves), n.º 2 a) to r) (graves), n.º 3 a) to r) (muito graves). -/
def art44Offences : List Para :=
  [(1, 'a'), (1, 'b')] ++ lettersAtoR.map (fun c => (2, c)) ++ lettersAtoR.map (fun c => (3, c))

/-- Source: DL 57/2017 [decreto] art. 44 n.º 1 (vigor 2024-04-06); art. 44 n.º 2 (vigor 2024-04-06); art. 44 n.º 3 (vigor 2024-04-06). Gravity of an offence is given by the number of the n.º: 1 leve, 2 grave, 3 muito grave. -/
def art44Gravity : Nat → Option Gravity
  | 1 => some .leve
  | 2 => some .grave
  | 3 => some .muitoGrave
  | _ => none

/-- Source: DL 57/2017 [decreto] art. 44 n.º 7 (vigor 2024-04-06). Offences for which forfeiture of the equipment to the State may be applied as an accessory sanction: n.º 2 a), b), c), e) to n) and r); n.º 3 c), d), e), j), k), m) and o). -/
def art44Forfeitable : List Para :=
  (['a','b','c','e','f','g','h','i','j','k','l','m','n','r'].map (fun c => (2, c))) ++
  (['c','d','e','j','k','m','o'].map (fun c => (3, c)))

/-- Source: DL 57/2017 [decreto] art. 44 n.º 7 (vigor 2024-04-06). The accessory sanction is available iff the offence is in the list. -/
def art44ForfeitureAvailable (p : Para) : Bool :=
  art44Forfeitable.contains p

/-- Source: DL 57/2017 [decreto] art. 44 n.º 2 (vigor 2024-04-06); art. 44 n.º 3 (vigor 2024-04-06). The alíneas of art. 11 n.º 1 that each offence cites as violated (only those that cite a duty of art. 11 n.º 1; for n.º 3 f) both f) and s)). -/
def art44Art11Links : Nat → Char → List Char
  | 2, 'c' => ['e']
  | 2, 'd' => ['i']
  | 2, 'e' => ['j']
  | 2, 'f' => ['k']
  | 2, 'g' => ['l']
  | 2, 'h' => ['m']
  | 2, 'i' => ['n']
  | 2, 'j' => ['o']
  | 2, 'k' => ['p']
  | 2, 'l' => ['u']
  | 2, 'm' => ['v']
  | 2, 'n' => ['w']
  | 3, 'd' => ['a']
  | 3, 'e' => ['b']
  | 3, 'f' => ['f', 's']
  | 3, 'g' => ['d']
  | 3, 'h' => ['e']
  | 3, 'i' => ['f']
  | 3, 'j' => ['g']
  | 3, 'k' => ['h']
  | 3, 'l' => ['i']
  | 3, 'm' => ['q']
  | 3, 'n' => ['r']
  | 3, 'o' => ['t']
  | _, _ => []

/-- Source: DL 57/2017 [decreto] art. 44 n.º 2 o) (vigor 2024-04-06). The duties of art. 11 n.º 1 for whose exercise designating a mandatary is listed as an offence (grave): a), c), d) and e). -/
def art44MandateDuties : List Char := ['a', 'c', 'd', 'e']

/-- Source: DL 57/2017 [decreto] art. 44 n.º 2 o) (vigor 2024-04-06). The offence as worded: the mandate delegates one of the duties a), c), d), e). -/
def art44_2o_applies (m : Mandate) : Bool :=
  m.delegatedDuties.any (fun d => d ∈ art44MandateDuties)

/-- Source: DL 57/2017 [decreto] art. 44 n.º 2 p) (vigor 2024-04-06). Issuing a mandate that does not provide for all the acts a), b), c) of art. 12 n.º 3 is a grave offence. -/
def art44_2p_applies (m : Mandate) : Bool :=
  !(mandatoryMandateActs.all (fun a => a ∈ m.permittedActs))

/-- The offences of the importer: n.º 1 a); n.º 2 a) to g); n.º 3 a) to n). -/
def lettersAtoG : List Char := ['a','b','c','d','e','f','g']
def lettersAtoN : List Char := ['a','b','c','d','e','f','g','h','i','j','k','l','m','n']

/-- Source: DL 57/2017 [decreto] art. 45 n.º 1 (vigor 2024-04-06); art. 45 n.º 2 (vigor 2024-04-06); art. 45 n.º 3 (vigor 2024-04-06). The offences of the importer: n.º 1 a) (leve), n.º 2 a) to g) (graves), n.º 3 a) to n) (muito graves). -/
def art45Offences : List Para :=
  [(1, 'a')] ++ lettersAtoG.map (fun c => (2, c)) ++ lettersAtoN.map (fun c => (3, c))

/-- Source: DL 57/2017 [decreto] art. 45 n.º 1 (vigor 2024-04-06); art. 45 n.º 2 (vigor 2024-04-06); art. 45 n.º 3 (vigor 2024-04-06). Gravity from the number of the n.º, as in art. 44. -/
def art45Gravity : Nat → Option Gravity := art44Gravity

/-- Source: DL 57/2017 [decreto] art. 45 n.º 7 (vigor 2024-04-06). Offences allowing forfeiture of the equipment: n.º 2 a) to g) and n.º 3 a), b), c), d), f) and h). -/
def art45Forfeitable : List Para :=
  (lettersAtoG.map (fun c => (2, c))) ++ (['a','b','c','d','f','h'].map (fun c => (3, c)))

/-- Source: DL 57/2017 [decreto] art. 45 n.º 7 (vigor 2024-04-06). The accessory sanction is available iff the offence is in the list. -/
def art45ForfeitureAvailable (p : Para) : Bool :=
  art45Forfeitable.contains p

/-- Source: DL 57/2017 [decreto] art. 45 n.º 2 (vigor 2024-04-06); art. 45 n.º 3 (vigor 2024-04-06). The alíneas of art. 13 n.º 2 that each importer offence cites as violated. -/
def art45Art13Links : Nat → Char → List Char
  | 2, 'b' => ['b']
  | 2, 'c' => ['f']
  | 2, 'd' => ['g']
  | 2, 'e' => ['h']
  | 2, 'f' => ['p']
  | 2, 'g' => ['q']
  | 3, 'b' => ['a']
  | 3, 'c' => ['b']
  | 3, 'd' => ['d']
  | 3, 'e' => ['e']
  | 3, 'f' => ['i']
  | 3, 'g' => ['j']
  | 3, 'h' => ['k']
  | 3, 'i' => ['l']
  | 3, 'j' => ['m']
  | 3, 'k' => ['n']
  | 3, 'l' => ['o']
  | _, _ => []

/-- Source: DL 57/2017 [decreto] art. 45 n.º 2 b) (vigor 2024-04-06); art. 45 n.º 3 c) (vigor 2024-04-06). Violating the duties of art. 13 n.º 2 b) is grave, except the duty to verify that the manufacturer drew up the technical documentation, which is muito grave. -/
def art13_2b_gravity (concernsTechnicalDocumentation : Bool) : Gravity :=
  if concernsTechnicalDocumentation then .muitoGrave else .grave

/-- Source: DL 57/2017 [decreto] art. 45 n.º 4 (vigor 2024-04-06); art. 45 n.º 5 (vigor 2024-04-06); art. 45 n.º 6 (vigor 2024-04-06). Gravity-and-frame of the coima for an importer offence `p` committed by an offender of size `s`, if `p` is an offence of the article. -/
def art45FrameOf (p : Para) (s : Size) : Option (Cents × Cents) :=
  if p ∈ art45Offences then (art45Gravity p.1).map (fun g => art45Frame g s) else none

/-- Source: DL 57/2017 [decreto] art. 44 n.º 4 (vigor 2024-04-06). Gravity-and-frame of the coima for a manufacturer/mandatary offence `p` committed by an offender of size `s`, if `p` is an offence of the article. -/
def art44FrameOf (p : Para) (s : Size) : Option (Cents × Cents) :=
  if p ∈ art44Offences then (art44Gravity p.1).map (fun g => art44Frame g s) else none

/-! ## Theorems -/

theorem arts_44_45_same_frames : ∀ g s, art44Frame g s = art45Frame g s := by
  intro g s; cases g <;> cases s <;> rfl

theorem frame_min_le_max : ∀ g s, (art44Frame g s).1 ≤ (art44Frame g s).2 := by
  intro g s; cases g <;> cases s <;> decide

/-- Every maximum is exactly ten times the minimum. -/
theorem frame_all_ten_to_one : ∀ g s, (art44Frame g s).2 = 10 * (art44Frame g s).1 := by
  intro g s; cases g <;> cases s <;> decide

/-- Frames grow with the size of the offender (same gravity), for minimum and maximum. -/
theorem frame_mono_size : ∀ g,
    (art44Frame g .natural).1 ≤ (art44Frame g .micro).1 ∧ (art44Frame g .micro).1 ≤ (art44Frame g .small).1 ∧
    (art44Frame g .small).1 ≤ (art44Frame g .medium).1 ∧ (art44Frame g .medium).1 ≤ (art44Frame g .large).1 ∧
    (art44Frame g .natural).2 ≤ (art44Frame g .micro).2 ∧ (art44Frame g .micro).2 ≤ (art44Frame g .small).2 ∧
    (art44Frame g .small).2 ≤ (art44Frame g .medium).2 ∧ (art44Frame g .medium).2 ≤ (art44Frame g .large).2 := by
  intro g; cases g <;> decide

/-- Frames grow with gravity (same size), for minimum and maximum. -/
theorem frame_mono_gravity : ∀ s,
    (art44Frame .leve s).1 ≤ (art44Frame .grave s).1 ∧ (art44Frame .grave s).1 ≤ (art44Frame .muitoGrave s).1 ∧
    (art44Frame .leve s).2 ≤ (art44Frame .grave s).2 ∧ (art44Frame .grave s).2 ≤ (art44Frame .muitoGrave s).2 := by
  intro s; cases s <;> decide

/-- Adjacent gravities overlap for every size: the maximum of the lighter class exceeds the minimum of the
heavier one, so the gravity class does not by itself fix the amount. -/
theorem frame_adjacent_gravities_overlap : ∀ s,
    (art44Frame .grave s).1 < (art44Frame .leve s).2 ∧ (art44Frame .muitoGrave s).1 < (art44Frame .grave s).2 := by
  intro s; cases s <;> decide

/-- A leve coima on a large company can exceed the maximum grave coima on a natural person. -/
theorem leve_large_exceeds_grave_natural : (art44Frame .grave .natural).2 < (art44Frame .leve .large).2 := by decide

/-- The offence gravity classes cover exactly the numbered paragraphs 1 to 3. -/
theorem art44_offences_have_gravity : art44Offences.all (fun p => (art44Gravity p.1).isSome) = true := by decide

theorem art45_offences_have_gravity : art45Offences.all (fun p => (art45Gravity p.1).isSome) = true := by decide

theorem art44_offence_count : art44Offences.length = 38 := by decide

theorem art45_offence_count : art45Offences.length = 22 := by decide

/-- Every offence listed for forfeiture is an offence of the article. -/
theorem art44_forfeitable_are_offences : art44Forfeitable.all (fun p => art44Offences.contains p) = true := by decide

theorem art45_forfeitable_are_offences : art45Forfeitable.all (fun p => art45Offences.contains p) = true := by decide

/-- No leve offence of art. 44 allows forfeiture, and none of the n.º 2 offences d), o), p), q) either. -/
theorem art44_forfeiture_not_for_leves : art44Offences.all
    (fun p => !(art44ForfeitureAvailable p) || decide (p.1 ≠ 1)) = true := by decide

theorem art44_forfeiture_excludes_2dopq :
    art44ForfeitureAvailable (2, 'd') = false ∧ art44ForfeitureAvailable (2, 'o') = false ∧
    art44ForfeitureAvailable (2, 'p') = false ∧ art44ForfeitureAvailable (2, 'q') = false := by decide

/-- Every duty of art. 11 n.º 1 except c) is cited by some offence of art. 44. -/
theorem art44_art11_uncited :
    art11Letters.filter (fun d => !(art44Offences.any fun p => d ∈ art44Art11Links p.1 p.2)) = ['c'] := by decide

/-- Every duty of art. 13 n.º 2 except c) is cited by some offence of art. 45. -/
theorem art45_art13_uncited :
    art13Letters.filter (fun d => !(art45Offences.any fun p => d ∈ art45Art13Links p.1 p.2)) = ['c'] := by decide

/-- FINDING: the duties a mandate may not cover (art. 12 n.º 2) and the duties whose delegation is
an offence (art. 44 n.º 2 o)) differ: delegating e) is listed as an offence though permitted;
delegating b) is forbidden but not listed. Art. 44 n.º 2 o) also asks for a breach of art. 12 n.º 2
(«em violação do disposto»), which `art44_2o_applies` does not encode: with it, the mention of e)
has no effect. -/
theorem mandate_sanction_mismatch :
    art44MandateDuties.filter (fun d => d ∉ nonDelegableDuties) = ['e'] ∧
    nonDelegableDuties.filter (fun d => d ∉ art44MandateDuties) = ['b'] := by decide

theorem mandate_delegating_e_conforms :
    mandateConforms ⟨true, ['e'], ['a', 'b', 'c']⟩ = true ∧ art44_2o_applies ⟨true, ['e'], ['a', 'b', 'c']⟩ = true := by
  decide

theorem mandate_delegating_b_not_sanctioned :
    mandateConforms ⟨true, ['b'], ['a', 'b', 'c']⟩ = false ∧ art44_2o_applies ⟨true, ['b'], ['a', 'b', 'c']⟩ = false := by
  decide

/-- A mandate lacking one of the mandatory acts is both non-conforming (art. 12) and a grave offence (art. 44 n.º 2 p)). -/
theorem mandate_missing_act_sanctioned (m : Mandate)
    (hm : art44_2p_applies m = true) : mandateConforms m = false := by
  unfold art44_2p_applies at hm
  unfold mandateConforms
  simp at hm
  simp [hm]

/-- The two "deemed manufacturer" triggers for an importer differ: an alteration that may affect conformity
without breaching the legislation makes it a manufacturer under art. 13 n.º 3 but not under art. 11 n.º 2. -/
theorem importer_readings_differ :
    deemedManufacturer13 false true = true ∧ deemedManufacturer11 true false false = false := by decide

/-- Under art. 11 n.º 2 the rule needs the person to be an importer or a distributor. -/
theorem manufacturer_deeming_needs_role (a b : Bool) : deemedManufacturer11 false a b = false := by
  simp [deemedManufacturer11]

/-- Duty to keep documents: still running on the 10th anniversary, over the day after. -/
theorem retention_boundary :
    mustStillKeepDocumentation ⟨2020, 5, 10⟩ ⟨2030, 5, 10⟩ = true ∧
    mustStillKeepDocumentation ⟨2020, 5, 10⟩ ⟨2030, 5, 11⟩ = false := by decide

/-- A leap-day start is clamped to 28 February. -/
theorem retention_leap_day : retentionEnd ⟨2016, 2, 29⟩ = ⟨2026, 2, 28⟩ := by decide

/-- With no objection, the body may start iff the window (14 days) is over. -/
theorem start_iff_window_over (n t : Date) :
    mayStartActivity n [] t = true ↔ n.addDays 14 < t := by
  simp [mayStartActivity, objectionWindowDays, weeks]

theorem start_boundary :
    mayStartActivity ⟨2024, 3, 1⟩ [] ⟨2024, 3, 15⟩ = false ∧ mayStartActivity ⟨2024, 3, 1⟩ [] ⟨2024, 3, 16⟩ = true := by
  decide

/-- An objection on the last day of the window (day 14) blocks; one on day 15 does not. -/
theorem objection_boundary :
    mayStartActivity ⟨2024, 3, 1⟩ [⟨2024, 3, 15⟩] ⟨2024, 4, 1⟩ = false ∧
    mayStartActivity ⟨2024, 3, 1⟩ [⟨2024, 3, 16⟩] ⟨2024, 4, 1⟩ = true := by
  decide

/-- Deemed justification of a provisional measure after three months without objection. -/
theorem provisional_boundary :
    provisionalMeasureJustified ⟨2024, 1, 31⟩ [] ⟨2024, 4, 30⟩ = false ∧
    provisionalMeasureJustified ⟨2024, 1, 31⟩ [] ⟨2024, 5, 1⟩ = true := by
  decide

end Law.Acts.DL_57_2017.P001
