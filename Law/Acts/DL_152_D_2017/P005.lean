import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 152-D/2017 (fluxos específicos de resíduos): VFV, mobílias, autocuidados, proibições, contraordenações, transitórias

## Articles formalized
85 (cancelamento da matrícula, certificado de destruição), 87 (operadores de gestão de VFV), 87-A (mobílias e colchões),
87-B (autocuidados de saúde), 88 (proibições de colocação no mercado), 90 (classificação de contraordenações dos artigos
do lote, publicidade, cassação), 97-A (prazos de informação à Comissão Europeia), 99 (estudos e avaliações),
100 (qualificação de operadores), 102 (norma transitória).

## Modelling choices and readings
* Facts the statute leaves to other texts are inputs: the content of annexes XVIII and XIX (not in the DB text), the
  public holidays (for "dias úteis"), the entry-into-force date, the coima frame (Lei 50/2006). Art.
  104, outside the batch, says that the decree-law entered into force on 1 January 2018.
* A period or a fixed date for an act ends on the next working day when it ends on a Sunday or
  holiday (Código Civil, arts. 279 e) and 296: `passaFim`, `fimDoPrazo`). Reading of the act's own
  counting rules: see `P001`. The retention period of art. 85 n.º 11 does not move.
* "Dias úteis": Monday to Friday that are not holidays; the day of receipt is not counted ("a contar da data de receção"),
  so day 1 is the day after. Compliance is monotone in the dispatch date (`withinBusinessDays_mono`).
* Art. 85 n.º 2 a): read as certificado de matrícula, or documento de identificação with título de
  registo de propriedade. DL 178-A/2005 art. 19 n.º 1: «O certificado de matrícula substitui o
  livrete e o título de registo de propriedade para todos os efeitos legais». Other reading: the
  title is due with either document.
* Art. 85 n.º 2 with art. 86 (outside the batch): those whom art. 86 exempts hand over no documents,
  but still request the cancellation. The proof that its alíneas b) and c) ask for, that the
  documents went to the IMT, is part of the input `documentsWaived`.
* Art. 87 n.º 5: «nunca excedendo o prazo de 30 dias» is read as a period, so its end moves. Other
  reading: a ceiling that never moves. «Imediatamente após a receção» has no measure in the text and
  is not encoded: `depollutionOnTime` only tests the outer limit.
* Art. 85 n.os 1 and 10: cancellation needs a certificate that is either national (issued under n.º 6 by an operator
  licensed under art. 87) or issued by another Member State containing all annex XVIII information.
* Art. 87 n.º 9 e): the text prohibits parts "que não sejam provenientes de operadores licenciados e não sejam
  acompanhadas de informação sobre o número da licença". Read literally (both negatives together, `partsBanLiteral`)
  the ban is narrower than the evidently intended reading (each requirement stands alone, `partsBanEach`);
  `partsBan_readings_differ` gives the exact cases in which they differ. Both are kept.
* Art. 88 n.º 5 c) hangs under "O disposto na alínea b) do número anterior não é aplicável", but speaks of products that
  do not meet "os requisitos do presente artigo". Reading A (`batteryBanNarrow`): it only lifts the cadmium ban of n.º 4 b);
  reading B (`batteryBanWide`): it lifts the whole of n.º 4 (also mercury). They differ exactly on
  legally-placed-before stock with mercury above 5 ppm, whatever its cadmium
  (`batteryBan_readings_differ`).
  The "data de aplicação das respetivas proibições" is not stated: it is the input `legallyPlacedBefore`.
* Art. 88 n.º 5 b): the exemption for cordless power tools is read as covering batteries placed on the market on or
  before 2016-12-31.
* Art. 88 n.º 1 a) and art. 90: placing on the market with no management system is a very serious
  offence under art. 90 n.º 1 a) and, as a breach of art. 88 n.º 1, a serious one under n.º 2 eeee).
  N.º 1 a) is read as the special rule (`Offence.n1_a`), so `n2_eeee` keeps the rest.
* Art. 90: only the offences that sanction the articles of this batch (85, 87, 88) are enumerated, with their gravity
  class; the rest of the list (over 100 items on other articles) is not encoded. Amounts come from Lei 50/2006, not
  from this text, so the maximum coima is an input. n.º 6 "ultrapasse metade" is read as strictly more than half.
* Art. 97-A n.º 1: 18 months from the end of reference year y (31 December y) end on 30 June y+2
  (clamped to month end), or on the next working day when that is a Sunday.
* Art. 102 is no longer in force. The DB text still brings it, with n.º 1 «O disposto no n.º 2 do
  artigo 11.º não se aplica às entidades gestoras cuja licença se encontra em vigor […]», but DL
  102-D/2020 [decreto] art. 17 h) lists «o artigo 102.º» of this decree-law among the provisions it
  revokes, with effect from 1 July 2021 (art. 19), and its republication reads «(Revogado.)». The
  definitions state what art. 102 said until then.
* Art. 99 and 100: "N meses/anos a contar de" is a calendar-month addition clamped to the month end.
* Art. 87-A/87-B: "até 31 de dezembro de Y" targets are modelled by the minimum percentage that must have been
  reached by the end of year Y; the text sets no intermediate target between 2026 and 2030 for the 40 % level.

## Findings
None. Art. 90 has no offence for art. 87 n.º 9 e), but that is no gap: art. 91 n.º 1 h) makes it a
serious economic offence.

## Left out
Art. 85 n.os 3, 4, 8, 9 (roles of centro de receção and operator, IT platform, no refund right: no
decidable condition beyond the inputs above), art. 90 n.os 4 and 5, art. 97-A n.os 2 to 4, art. 88
n.º 7 (AT competence). Rules that are a single fact: the components of the art. 82 n.º 2 exception
are removed before any other treatment (art. 87 n.º 4); dismantlers carry out annex XIX n.º 2.2 and
shredders meet its n.º 3 (art. 87 n.os 7 and 8); furniture producers answer for the waste circuit
within a management system (art. 87-A n.º 3). Arts. 92 and 98 are in the triage file.
-/

namespace Law.Acts.DL_152_D_2017.P005

open Law
open Law.Prazos (addMonths dentroDeDiasUteis fimDoPrazo mais_cedo_tambem_dentro passaFim
  semFeriados)

/-! ### Calendar helpers -/

/-- `due` is not before `start`, nor after the last of the `n` business days that follow it. -/
def withinBusinessDays (hol : Date → Bool) (start due : Date) (n : Nat) : Prop :=
  start.toDays ≤ due.toDays ∧ dentroDeDiasUteis (semFeriados hol) start n due = true

/-- A later dispatch date can only use up more business days: meeting a business-day deadline is monotone. -/
theorem withinBusinessDays_mono (hol : Date → Bool) (s d d' : Date) (n : Nat)
    (h : withinBusinessDays hol s d n) (hd : d'.toDays ≤ d.toDays) (hs : s.toDays ≤ d'.toDays) :
    withinBusinessDays hol s d' n := by
  exact ⟨hs, mais_cedo_tambem_dentro _ _ _ hd h.2⟩

/-! ### Art. 85: cancelamento da matrícula -/

/-- Facts about the destruction certificate presented to the IMT. -/
structure DestructionCertificate where
  /-- Issued through the APA electronic platform under art. 85 n.º 6. -/
  issuedViaApaPlatform : Bool
  /-- The issuing dismantling operator operates in accordance with art. 87. -/
  issuerOperatesUnderArt87 : Bool
  /-- Issued by another EU Member State. -/
  issuedByOtherMemberState : Bool
  /-- Contains every item of information required by annex XVIII. -/
  hasAllAnnexXVIIIInfo : Bool

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 1 (vigor 2024-03-27). Cancellation of the registration of a VFV requires a national certificate under n.º 6 from an operator under art. 87 (and, by n.º 5 and n.º 10, with annex XVIII content), or a foreign EU certificate with all annex XVIII information. -/
def certificateAcceptedForCancellation (c : DestructionCertificate) : Bool :=
  (c.issuedViaApaPlatform && c.issuerOperatesUnderArt87 && c.hasAllAnnexXVIIIInfo) ||
  (c.issuedByOtherMemberState && c.hasAllAnnexXVIIIInfo)

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 10 (vigor 2024-03-27). A certificate from another Member State is valid for cancellation if it contains all annex XVIII information. -/
def foreignCertificateValid (c : DestructionCertificate) : Bool :=
  c.issuedByOtherMemberState && c.hasAllAnnexXVIIIInfo

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 5 (vigor 2024-03-27). The issued certificate must contain the information required by annex XVIII. -/
def certificateContentCompliant (c : DestructionCertificate) : Bool := c.hasAllAnnexXVIIIInfo

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 6 (vigor 2024-03-27). National destruction certificates must be issued through the APA platform. -/
def certificateIssuedThroughPlatform (c : DestructionCertificate) : Bool := c.issuedViaApaPlatform

/-- What the owner (or other lawful possessor) hands over when delivering the VFV. -/
structure OwnerDelivery where
  registrationCertificate : Bool
  vehicleIdDocument : Bool
  propertyTitle : Bool
  /-- Exempt from handing over the documents (art. 86), with the proof its b) and c) require. -/
  documentsWaived : Bool
  cancellationFormFiled : Bool

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 2 (vigor 2024-03-27). The owner hands over the
certificado de matrícula, or the documento de identificação with the título de registo, unless art.
86 exempts them, and always requests the cancellation by the legal form. -/
def ownerDutiesMet (o : OwnerDelivery) : Bool :=
  (o.documentsWaived || o.registrationCertificate || (o.vehicleIdDocument && o.propertyTitle)) &&
    o.cancellationFormFiled

/-- The certificate alone is enough, and so is an exempt delivery with no documents; the document of
identification needs the title, and nobody is exempt from the form. -/
example : ownerDutiesMet ⟨true, false, false, false, true⟩ = true ∧
    ownerDutiesMet ⟨false, false, false, true, true⟩ = true ∧
    ownerDutiesMet ⟨false, true, false, false, true⟩ = false ∧
    ownerDutiesMet ⟨true, true, true, true, false⟩ = false := by decide

/-- Facts about the operator's dispatch after receiving the VFV. -/
structure Dispatch where
  originalSentToOwner : Bool
  copySentToImt : Bool
  /-- Date the VFV was received and the date the items were sent. -/
  received : Date
  sent : Date

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 7 (vigor 2024-03-27). The operator sends the original to the owner and a copy (with the documents of n.º 2 where due) to the IMT within five business days of receiving the VFV. -/
def dispatchCompliant (hol : Date → Bool) (x : Dispatch) : Prop :=
  x.originalSentToOwner = true ∧ x.copySentToImt = true ∧ withinBusinessDays hol x.received x.sent 5

/-- Source: DL 152-D/2017 [decreto] art. 85 n.º 11 (vigor 2024-03-27). Certificates are kept for not less than five years. -/
def retentionCompliant (retainedYears : Nat) : Prop := 5 ≤ retainedYears

instance (hol : Date → Bool) (s d : Date) (n : Nat) : Decidable (withinBusinessDays hol s d n) := by
  unfold withinBusinessDays; infer_instance

/-- From Friday, 9 January 2026, the five business days end on Friday the 16th: Saturday is late. -/
example : withinBusinessDays (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 1, 16⟩ 5 ∧
    ¬ withinBusinessDays (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 1, 17⟩ 5 := by decide +kernel

/-- With no holidays, a vehicle received on Friday 2024-01-05 may be dispatched until Friday 2024-01-12 (seven calendar days)
but not on Monday 2024-01-15. -/
theorem fridayReceipt_deadline :
    withinBusinessDays (fun _ => false) ⟨2024, 1, 5⟩ ⟨2024, 1, 12⟩ 5 ∧
    ¬ withinBusinessDays (fun _ => false) ⟨2024, 1, 5⟩ ⟨2024, 1, 15⟩ 5 := by
  decide

/-- A foreign certificate with full annex XVIII information is accepted even if no national operator was involved. -/
theorem foreign_accepted_without_national_operator (c : DestructionCertificate)
    (h : foreignCertificateValid c = true) : certificateAcceptedForCancellation c = true := by
  unfold foreignCertificateValid at h
  unfold certificateAcceptedForCancellation
  simp [h]

/-! ### Art. 87: operadores de gestão de VFV -/

/-- Facts about a VFV installation or operator. -/
structure VfvOperator where
  /-- Stores VFV, whether or not it also treats them. -/
  storesVfv : Bool
  isTreatment : Bool
  licensedUnderRGGR : Bool
  meetsAnnexXIXn1 : Bool
  meetsAnnexXIXn2n3 : Bool

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 1 (vigor 2024-03-27). Storage installations must meet the minimum technical requirements of annex XIX n.º 1. -/
def storageLawful (o : VfvOperator) : Bool := !o.storesVfv || o.meetsAnnexXIXn1

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 2 (vigor 2024-03-27). Treatment requires a licence under the RGGR and the technical requirements of annex XIX n.os 2 and 3. -/
def treatmentLawful (o : VfvOperator) : Bool := !o.isTreatment || (o.licensedUnderRGGR && o.meetsAnnexXIXn2n3)

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 3 (vigor 2024-03-27). Dismantling and storage must ensure reuse and recovery and hazardous components are removed and separated so as not to contaminate the shredder waste. -/
def dismantlingConductCompliant (ensuresReuseAndRecovery hazardousRemovedAndSeparated : Bool) : Bool :=
  ensuresReuseAndRecovery && hazardousRemovedAndSeparated

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 5 (vigor 2024-03-27). The outer limit for the annex
XIX n.º 2.1 operations, «nunca excedendo o prazo de 30 dias» after receipt. -/
def depollutionOnTime (received done : Date) : Bool := decide (done ≤ fimDoPrazo received 30)

/-- Received on 6 February 2026: the 30th day is Sunday, 8 March. -/
example : [9, 10].map (fun d => depollutionOnTime ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Facts about a temporary loan of a VFV to a third party (fire brigade, school). -/
structure TemporaryLoan where
  hasPlateOrIdentifiers : Bool
  depollutedUnderAnnex21 : Bool
  declarationToApa : Bool
  declarationToOperator : Bool
  declarationBeforeLoan : Bool
  declarationStatesReasonAndReturnDate : Bool
  declarationExcludesOtherUses : Bool

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 6 (vigor 2024-03-27). A dismantler may lend a VFV only if it has no plate or identifiers and was depolluted, and the recipient previously filed the declaration with APA and the operator. -/
def loanAllowed (l : TemporaryLoan) : Bool :=
  !l.hasPlateOrIdentifiers && l.depollutedUnderAnnex21 &&
  l.declarationToApa && l.declarationToOperator && l.declarationBeforeLoan &&
  l.declarationStatesReasonAndReturnDate && l.declarationExcludesOtherUses

/-- Facts for the prohibitions of n.º 9. -/
structure VfvConduct where
  changesPhysicalForm : Bool
  subjectedTo21and22 : Bool
  wasteIntroducedBeforeCompaction : Bool
  acceptedForShredding : Bool
  shredderSeparatesMetalAndNonMetal : Bool
  isShredding : Bool
  /-- Used parts advertised or sold for reuse. -/
  sellsUsedParts : Bool
  partsFromLicensedDismantler : Bool
  partsCarryLicenceNumber : Bool
  receivesHazardousVfv : Bool
  actsUnderContractWithManagementSystem : Bool

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 a) (vigor 2024-03-27). Prohibited: changing the physical form of VFV not yet subjected to the operations of annex XIX n.os 2.1 and 2.2. -/
def banPhysicalChange (c : VfvConduct) : Bool := c.changesPhysicalForm && !c.subjectedTo21and22

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 b) (vigor 2024-03-27). Prohibited: introducing waste into VFV before compaction or fragmentation. -/
def banWasteIntroduction (c : VfvConduct) : Bool := c.wasteIntroducedBeforeCompaction

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 c) (vigor 2024-03-27). Prohibited: accepting for shredding VFV not previously subjected to annex XIX n.os 2.1 and 2.2. -/
def banAcceptingUntreated (c : VfvConduct) : Bool := c.acceptedForShredding && !c.subjectedTo21and22

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 d) (vigor 2024-03-27). Prohibited: shredding in equipment that does not ensure adequate separation of metallic and non-metallic materials. -/
def banBadShredder (c : VfvConduct) : Bool := c.isShredding && !c.shredderSeparatesMetalAndNonMetal

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 e) (vigor 2024-03-27). Literal reading: prohibited sale of used parts that are neither from a licensed dismantler nor accompanied by the licence number. -/
def partsBanLiteral (c : VfvConduct) : Bool :=
  c.sellsUsedParts && !c.partsFromLicensedDismantler && !c.partsCarryLicenceNumber

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 e) (vigor 2024-03-27). Intended reading: prohibited sale of used parts unless they come from a licensed dismantler and carry its licence number. -/
def partsBanEach (c : VfvConduct) : Bool :=
  c.sellsUsedParts && (!c.partsFromLicensedDismantler || !c.partsCarryLicenceNumber)

/-- Source: DL 152-D/2017 [decreto] art. 87 n.º 9 f) (vigor 2024-03-27). Prohibited: reception of hazardous VFV by waste operators not acting under a contract with the individual or integrated management systems. -/
def banHazardousWithoutContract (c : VfvConduct) : Bool := c.receivesHazardousVfv && !c.actsUnderContractWithManagementSystem

/-- The two readings of art. 87 n.º 9 e) differ exactly when the parts are from a licensed dismantler but carry no licence number,
or carry a licence number but are not from a licensed dismantler. The literal reading is never wider. -/
theorem partsBan_readings_differ (c : VfvConduct) :
    (partsBanLiteral c = true → partsBanEach c = true) ∧
    (partsBanEach c = true ∧ partsBanLiteral c = false ↔
      c.sellsUsedParts = true ∧ c.partsFromLicensedDismantler ≠ c.partsCarryLicenceNumber) := by
  obtain ⟨a, b, d, e, f, g, h, i, j, k, l⟩ := c
  cases h <;> cases i <;> cases j <;> simp [partsBanLiteral, partsBanEach]

/-! ### Art. 87-A and 87-B: metas das mobílias, colchões e autocuidados -/

/-- Source: DL 152-D/2017 [decreto] art. 87-A n.º 1 (vigor 1900-01-01). Furniture and mattress producers must have the extended producer responsibility regime in operation by 2025-12-31. -/
def furnitureEprInTime (operationalOn : Date) : Prop := operationalOn ≤ ⟨2025, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 87-A n.º 2 (vigor 1900-01-01). Minimum share (percent) of the furniture, mattresses and waste placed on the market in a year that must be collected, by the end of year `y`: 25 by 2026, 40 by 2030. -/
def furnitureCollectionPctDue (y : Nat) : Nat := if 2030 ≤ y then 40 else if 2026 ≤ y then 25 else 0

/-- Source: DL 152-D/2017 [decreto] art. 87-A n.º 2 (vigor 1900-01-01). Minimum recycling share (percent) of collected furniture, and separately of collected mattresses, by the end of year `y`: 90 by 2030. -/
def furnitureRecyclingPctDue (y : Nat) : Nat := if 2030 ≤ y then 90 else 0

/-- Integer percentage test: `part` is at least `pct` percent of `whole`. -/
def atLeastPct (part whole pct : Nat) : Prop := pct * whole ≤ 100 * part

/-- The furniture collection and recycling targets never decrease over time. -/
theorem furniture_targets_mono (y y' : Nat) (h : y ≤ y') :
    furnitureCollectionPctDue y ≤ furnitureCollectionPctDue y' ∧
    furnitureRecyclingPctDue y ≤ furnitureRecyclingPctDue y' := by
  unfold furnitureCollectionPctDue furnitureRecyclingPctDue
  constructor <;> (repeat' split) <;> omega

/-- Meeting a higher collection percentage meets any lower one. -/
theorem atLeastPct_mono (part whole p q : Nat) (h : p ≤ q) (hq : atLeastPct part whole q) :
    atLeastPct part whole p := by
  unfold atLeastPct at *
  exact Nat.le_trans (Nat.mul_le_mul_right _ h) hq

/-- Source: DL 152-D/2017 [decreto] art. 87-B n.º 1 (vigor 1900-01-01). Producers of self-care health products must have the extended producer responsibility regime in operation by 2025-12-31. -/
def selfCareEprInTime (operationalOn : Date) : Prop := operationalOn ≤ ⟨2025, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 87-B n.º 2 (vigor 1900-01-01). Producers must ensure a representative network, collection, suitable treatment and, by 2030-12-31, collection of at least 75 % of the home self-care waste placed on the market yearly. -/
def selfCareDutiesMet (y : Nat) (networkOk collectionOk treatmentOk : Bool) (collected placed : Nat) : Prop :=
  networkOk = true ∧ collectionOk = true ∧ treatmentOk = true ∧ (2030 ≤ y → atLeastPct collected placed 75)

/-! ### Art. 88: proibições de colocação no mercado -/

/-- Facts about a product (or packaging) at the time it is placed on the market. -/
structure MarketItem where
  systemAdoptedForItsType : Bool
  registeredUnderArt19n1 : Bool
  carriesLegalMarkings : Bool
  isPackaging : Bool
  packagingMeetsAnnexVIIIAndNorms : Bool
  isBatteryOrAccumulator : Bool
  isPortableBattery : Bool
  mercuryPpm : Nat
  cadmiumPpm : Nat
  forAlarmEmergencyOrMedical : Bool
  isCordlessPowerToolBattery : Bool
  placedOnMarket : Date
  legallyPlacedBefore : Bool

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 1 (vigor 2020-12-15). Placing on the market is prohibited if the producer has not adopted a management system for the product type or is not in compliance with registration. -/
def banNoSystemOrRegistration (x : MarketItem) : Bool := !x.systemAdoptedForItsType || !x.registeredUnderArt19n1

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 3 (vigor 2020-12-15). Placing on the market of packaging that does not meet the essential requirements of annex VIII (as presumed by the harmonised or national norms) is prohibited. -/
def banPackagingNonCompliant (x : MarketItem) : Bool := x.isPackaging && !x.packagingMeetsAnnexVIIIAndNorms

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 4 a) (vigor 2020-12-15). Batteries or accumulators with more than 5 ppm mercury by weight may not be placed on the market. -/
def banMercury (x : MarketItem) : Bool := x.isBatteryOrAccumulator && 5 < x.mercuryPpm

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 4 b) (vigor 2020-12-15). Portable batteries or accumulators with more than 20 ppm cadmium by weight may not be placed on the market. -/
def banCadmiumBase (x : MarketItem) : Bool := x.isBatteryOrAccumulator && x.isPortableBattery && 20 < x.cadmiumPpm

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 5 (vigor 2020-12-15). The cadmium ban does not apply to portable batteries for alarm, emergency or medical use, nor to cordless power tools placed on the market up to 2016-12-31. -/
def cadmiumExempt (x : MarketItem) : Bool :=
  x.forAlarmEmergencyOrMedical || (x.isCordlessPowerToolBattery && x.placedOnMarket ≤ ⟨2016, 12, 31⟩)

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 5 c) (vigor 2020-12-15). Reading A: the stock exemption for items legally placed before the ban lifts only the cadmium ban of n.º 4 b). -/
def batteryBanNarrow (x : MarketItem) : Bool :=
  banMercury x || (banCadmiumBase x && !cadmiumExempt x && !x.legallyPlacedBefore)

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 5 c) (vigor 2020-12-15). Reading B: the stock exemption for items legally placed before the ban lifts the whole of n.º 4 (also mercury). -/
def batteryBanWide (x : MarketItem) : Bool :=
  !x.legallyPlacedBefore && (banMercury x || (banCadmiumBase x && !cadmiumExempt x))

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 2 (vigor 2020-12-15). Making available (including distance sales) is prohibited if the item lacks the legal markings or any n.º 1 condition holds. -/
def banMakingAvailable (x : MarketItem) : Bool := !x.carriesLegalMarkings || banNoSystemOrRegistration x

/-- Source: DL 152-D/2017 [decreto] art. 88 n.º 6 (vigor 2020-12-15). Making available is prohibited if the item lacks the legal markings or any condition of the article holds (here read A for the stock exemption). -/
def banMakingAvailableAny (x : MarketItem) : Bool :=
  !x.carriesLegalMarkings || banNoSystemOrRegistration x || banPackagingNonCompliant x || batteryBanNarrow x

/-- The two readings of art. 88 n.º 5 c) differ exactly on legally-placed-before stock whose mercury
exceeds 5 ppm (the narrow reading still bans it), and the wide reading never bans more. -/
theorem batteryBan_readings_differ (x : MarketItem) :
    (batteryBanWide x = true → batteryBanNarrow x = true) ∧
    (batteryBanNarrow x = true ∧ batteryBanWide x = false ↔
      x.legallyPlacedBefore = true ∧ banMercury x = true) := by
  unfold batteryBanWide batteryBanNarrow
  generalize banMercury x = M
  generalize banCadmiumBase x = C
  generalize cadmiumExempt x = E
  cases x.legallyPlacedBefore <;> cases M <;> cases C <;> cases E <;> simp

/-! ### Art. 90: classificação das contraordenações dos artigos do lote -/

/-- Gravity class of an environmental offence (the coima frames are in Lei 50/2006, not here). -/
inductive Gravity where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The offences of art. 90 that sanction arts. 85, 87 and 88 of this decree-law. -/
inductive Offence where
  | n1_a      -- placing on the market with no management system (art. 88 n.º 1 a))
  | n1_i      -- treatment of VFV without licence or technical requirements (art. 87 n.º 2)
  | n1_l      -- reception of VFV in breach of art. 87 n.º 9 f)
  | n2_xxx    -- breach of the cancellation duty (art. 85 n.os 1 and 2)
  | n2_yyy    -- operator's certificate duties (art. 85 n.os 4, 5, 7 and 9)
  | n2_zzz    -- storage installation requirements (art. 87 n.º 1)
  | n2_aaaa   -- dismantling and storage in breach of art. 87 n.º 3
  | n2_bbbb   -- removal duty of art. 87 n.º 4
  | n2_cccc   -- art. 87 n.os 5, 7 and 8
  | n2_dddd   -- prohibitions of art. 87 n.º 9 a) to d)
  | n2_eeee   -- prohibitions of art. 88 n.os 1 to 4, except n.º 1 a)
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 90 n.os 1 and 2 (vigor 2024-03-27). N.º 1 a), i) and l) are
muito graves; n.º 2 xxx) to eeee) are graves. -/
def Offence.gravity : Offence → Gravity
  | .n1_a | .n1_i | .n1_l => .muitoGrave
  | _ => .grave

/-- Source: DL 152-D/2017 [decreto] art. 90 n.º 6 (vigor 2024-03-27). A conviction for a muito grave or grave offence may be publicised when the concrete coima exceeds half of the abstract maximum. -/
def publicityPermitted (g : Gravity) (fine maxFine : Cents) : Prop :=
  g ≠ .leve ∧ maxFine < 2 * fine

/-- Source: DL 152-D/2017 [decreto] art. 90 n.º 7 (vigor 2024-03-27). Only the offence of n.º 2 p) (arts. 18 n.os 10 and 12) can lead, depending on guilt, to revocation of the management entity's licence. -/
def licenceRevocationPossible (isOffenceN2p : Bool) (guiltJustifies : Bool) : Bool := isOffenceN2p && guiltJustifies

/-- No offence of this batch is leve, so the publicity rule can apply to every one of them. -/
theorem batch_offences_publicisable (o : Offence) (fine maxFine : Cents) (h : maxFine < 2 * fine) :
    publicityPermitted o.gravity fine maxFine := by
  refine ⟨?_, h⟩
  cases o <;> simp [Offence.gravity]

/-! ### Art. 97-A: informação à Comissão Europeia -/

/-- Source: DL 152-D/2017 [decreto] art. 97-A n.º 1 (vigor 1900-01-01). Last day to send the data of
reference year `y`: 18 months from the end of that year (31 December y). -/
def reportDeadline (y : Nat) : Date := passaFim (addMonths ⟨y, 12, 31⟩ 18)

/-- Source: DL 152-D/2017 [decreto] art. 97-A n.º 5 (vigor 1900-01-01). APA publishes the national results within five business days after the Commission validates the report. -/
def resultsPublicationOnTime (hol : Date → Bool) (validated published : Date) : Prop :=
  withinBusinessDays hol validated published 5

/-- The 18 months always end on 30 June of the second following year. -/
theorem dezoitoMeses_eq (y : Nat) : addMonths ⟨y, 12, 31⟩ 18 = ⟨y + 2, 6, 30⟩ := by
  simp [addMonths, Date.daysInMonth]

theorem reportDeadline_from_30_june (y : Nat) : reportDeadline y = passaFim ⟨y + 2, 6, 30⟩ := by
  rw [reportDeadline, dezoitoMeses_eq]

/-- 30 June is a Sunday in 2024 and 2030, and a Monday in 2025. -/
example : [2022, 2023, 2028].map reportDeadline =
    [⟨2024, 7, 1⟩, ⟨2025, 6, 30⟩, ⟨2030, 7, 1⟩] := by decide +kernel

/-! ### Art. 99 and 100 -/

/-- Source: DL 152-D/2017 [decreto] art. 99 n.º 1 (vigor 2024-03-27). APA and DGAE present the
evaluation of the licensing model within three years of the entry into force. -/
def evaluationDeadline (entryIntoForce : Date) : Date := passaFim (addMonths entryIntoForce 36)

/-- Source: DL 152-D/2017 [decreto] art. 99 n.º 2 (vigor 2024-03-27). The Government presents the
textile durability study by 2024-06-30. -/
def textileStudyDeadline : Date := passaFim ⟨2024, 6, 30⟩

/-- 1 January 2021 is a holiday and 30 June 2024 a Sunday. -/
example : evaluationDeadline ⟨2018, 1, 1⟩ = ⟨2021, 1, 2⟩ ∧ textileStudyDeadline = ⟨2024, 7, 1⟩ := by
  decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 99 n.º 3 (vigor 2024-03-27). The Government presents the RCD and other flows study by 2024-12-31. -/
def rcdStudyDeadline : Date := ⟨2024, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 99 n.º 4 (vigor 2024-03-27). The Government presents the deposit-and-refund system study by 2026-12-31. -/
def sdrStudyDeadline : Date := ⟨2026, 12, 31⟩

/-- A study or evaluation is on time when delivered on or before its deadline. -/
def deliveredOnTime (delivered deadline : Date) : Prop := delivered ≤ deadline

/-- Source: DL 152-D/2017 [decreto] art. 100 (vigor 1900-01-01). Operators already operating when the decree-law entered into force must meet the APA qualification requirements within 12 months of APA defining them. -/
def qualificationDeadline (operatingAtEntryIntoForce : Bool) (apaDefinedRequirementsOn : Date) :
    Option Date :=
  if operatingAtEntryIntoForce then some (passaFim (addMonths apaDefinedRequirementsOn 12))
  else none

/-- Requirements defined on 8 March 2025: the 12 months end on Sunday, 8 March 2026. -/
example : qualificationDeadline true ⟨2025, 3, 8⟩ = some ⟨2026, 3, 9⟩ := by decide +kernel

/-- An operator not operating at entry into force gets no transitional deadline from this article. -/
theorem qualification_only_incumbents (d : Date) : qualificationDeadline false d = none := rfl

/-! ### Art. 102: norma transitória (revoked with effect from 1 July 2021; see the header) -/

/-- Facts about a management entity at the entry into force. -/
structure EntityStatus where
  licenceInForce : Bool
  licensingProcessOngoing : Bool

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Art. 11 n.º 2 does not apply to entities with a licence in force or a licensing process under way at the entry into force. -/
def art11n2Exempt (e : EntityStatus) : Bool := e.licenceInForce || e.licensingProcessOngoing

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 2 (vigor 1900-01-01). The caução of art. 9 n.º 2 and art. 11 n.º 6 does not apply to individual and integrated entities whose authorisation or licence is in force, nor to candidates with a process under way. -/
def cautionExempt (e : EntityStatus) : Bool := e.licenceInForce || e.licensingProcessOngoing

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 3 (vigor 1900-01-01). Art. 28 (marking) applies from 2019-01-01. -/
def art28Applies (d : Date) : Prop := ⟨2019, 1, 1⟩ ≤ d

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 4 (vigor 1900-01-01). Producers and distributors must comply with art. 14 n.º 6 within two years of the entry into force. -/
def art14n6Deadline (entryIntoForce : Date) : Date := passaFim (addMonths entryIntoForce 24)

/-- 1 January 2020 is a holiday. -/
example : art14n6Deadline ⟨2018, 1, 1⟩ = ⟨2020, 1, 2⟩ := by decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 5 (vigor 1900-01-01). Whether this transitional
rule puts the entity under the used-tyre targets of art. 52 despite n.os 1 and 2. `false` does not
exempt: to an entity licensed under the decree-law art. 52 applies directly. -/
def art52AppliesByTransitionalRule (e : EntityStatus) : Bool := e.licensingProcessOngoing

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 6 (vigor 1900-01-01). EEE of the categories of art.
2 n.º 1 d) are covered from the entry into force (2018-01-01) until 2018-08-14. -/
def eeeCategoryDCovered (d : Date) : Prop := ⟨2018, 1, 1⟩ ≤ d ∧ d ≤ ⟨2018, 8, 14⟩

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 7 (vigor 1900-01-01). EEE of the categories of art. 2 n.º 1 e) are covered by this decree-law from 2018-08-15. -/
def eeeCategoryECovered (d : Date) : Prop := ⟨2018, 8, 15⟩ ≤ d

/-- Source: DL 152-D/2017 [decreto] art. 102 n.º 8 (vigor 1900-01-01). Art. 6 n.os 2 to 4 and art. 11 n.º 1 d) and n.º 2 c) of DL 366-A/97 keep their effects until 2018-12-31. -/
def oldRegimeStillApplies (d : Date) : Prop := d ≤ ⟨2018, 12, 31⟩

/-- From the entry into force, every date falls under exactly one of the category d) and category e)
coverage rules: no gap and no overlap at 14/15 August 2018. -/
theorem eee_categories_partition (d : Date) (h : ⟨2018, 1, 1⟩ ≤ d) :
    eeeCategoryDCovered d ↔ ¬ eeeCategoryECovered d := by
  unfold eeeCategoryDCovered eeeCategoryECovered
  rw [and_iff_right h]
  show d.key ≤ Date.key ⟨2018, 8, 14⟩ ↔ ¬ Date.key ⟨2018, 8, 15⟩ ≤ d.key
  simp only [Date.key]
  omega

/-- For any real calendar date, the old DL 366-A/97 provisions (until 2018-12-31) and art. 28 of this decree-law (from 2019-01-01) are adjacent: no gap, no overlap. -/
theorem old_regime_art28_adjacent (d : Date) (hm : 1 ≤ d.m ∧ d.m ≤ 12) (hd : 1 ≤ d.d ∧ d.d ≤ 31) : oldRegimeStillApplies d ↔ ¬ art28Applies d := by
  unfold oldRegimeStillApplies art28Applies
  show d.key ≤ Date.key ⟨2018, 12, 31⟩ ↔ ¬ Date.key ⟨2019, 1, 1⟩ ≤ d.key
  simp only [Date.key]
  omega

end Law.Acts.DL_152_D_2017.P005
