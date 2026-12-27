import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 61/2013 (troca automática de informações, DAC2/DAC7/DAC8 definitions) — batch 002

## Articles formalized
Context `decreto`, all of them definition articles: 4-H (account holder, related entity,
supporting document, identification service), 4-J (platform operators), 4-L (further definitions for platform
operators, indirect control), 4-M (reportable crypto-asset, electronic money), 4-O (reportable transaction),
4-P (crypto-asset user, reportable person, active entity, passive income), 4-Q (excluded person, financial
institution, insurance notions).

## Modelling choices and readings
* A definition that is a pure list of conditions is a `Bool` function whose arguments are the facts the text mentions.
  Facts the text leaves to judgment ("a contento da autoridade", "determinado de forma adequada", "conhecimento nem
  motivos para presumir") are `Bool` inputs. Pure naming clauses (what "NIF" or "Entidade" means) are encoded as the
  decidable test they imply, or are left to the module header when nothing can be decided from them.
* Percentages are `Rate` (milli-percent, 100 % = 100000). "Mais de 50 %" is strictly greater than 50000; "menos de
  50 %" strictly smaller; "igual ou superior a 20 %" and "50 %" in art. 4-Q n.º 2 and 3 are `≥`.
* Control (art. 4-H n.º 8, 4-L n.º 2): "mais de 50 % dos votos e do valor" is read as both conditions together.
  Art. 4-L n.º 3 speaks only of "50 % do capital" when multiplying indirect stakes; we multiply both the value
  stake and the voting stake, and apply the rule that more than 50 % of the votes counts as 100 % to the voting stake
  at each level. A chain with no holding gives no control.
* Art. 4-L n.º 2: `controlsThroughChain` takes one chain. It does not add up a direct and an
  indirect holding, or the holdings through several chains.
* Art. 4-J n.º 1 c): "tenha previamente demonstrado, e demonstre até 31 de janeiro de cada ano" is
  read as two requirements: an earlier demonstration, and one for each year, which serves that year
  only. The demonstration to the authority is counted as a communication to the tax authority: the
  end passes from a Saturday, Sunday or holiday (Portuguese calendar). In the other readings it
  passes only from a Sunday or holiday, or not at all.
* Art. 4-O b): `isExchangeTransaction` takes the left side to be the crypto-asset, so a purchase of
  crypto-assets with euros is entered with the euros on the right.
* Art. 4-P n.º 1 d) e f): a relationship established "em 31 de dezembro de 2025" began by that day
  and had not ended before it.
* Art. 4-P n.º 1 k) iii): "não cumpra este critério após o decurso de um período de 24 meses": the
  criterion holds up to the day that ends the 24th month from the initial constitution. It is a
  duration, so that day does not move off a Sunday or holiday.
* Art. 4-P n.º 1 k) i): both percentages are strict "menos de 50 %", so an entity with no gross income at all
  does not satisfy (i) (0 < 0 is false); see `zero_income_never_active_by_i`.
* Art. 4-Q n.º 2 and 3: the shorter of the three-year period ending 31 December of the previous year and the
  entity's existence; the start of that period is computed by `testPeriodStart`. Its end,
  31 December of the previous year, is not computed.
* Art. 4-Q n.º 1 h) (`isInternationalOrganisation`, read as in batch 001, art. 4-B n.º 4): an agency
  wholly owned by an organisation that meets the conditions needs no headquarters agreement of its
  own. In the other reading "que tenha um acordo de sede" binds the agency too.
* Art. 4-J n.º 1 d) i): the clause "e não seja um operador de plataforma qualificado" is attached only to sub-subalínea 3)
  and to subalínea ii), as written. `qualified_operator_can_still_report` shows the consequence (the same wording
  as the directive's; not reported as a finding).
* Art. 4-P n.º 5 and art. 4-Q n.º 4 (consistency with Lei 83/2017) are interpretive instructions
  that point to another act; not encoded. Art. 4-P n.º 1 j) is `isControllingPersonOfArrangement`.

## Findings
None.

## Left out
Art. 4-H n.º 5 ("Procedimentos AML/KYC" depend on art. 28 of the annex, outside the batch) is encoded only as the
conjunction it states. The lists in art. 4-P n.º 1 i) (portaria, Commission list) are inputs.
-/

namespace Law.Acts.DL_61_2013.P002

open Law
open Law.Prazos (addMonths passaFimDiaUtil)

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-- "Mais de 50 %" of the votes and of the value (art. 4-H n.º 8, 4-L n.º 2). -/
def controls (votes value : Rate) : Bool := decide (50000 < votes) && decide (50000 < value)

/-! ## Art. 4-H -/
namespace H

/-- Facts about a person who appears as holder of a financial account. -/
structure HolderFacts where
  registeredByManagingFI : Bool
  isFinancialInstitution : Bool
  holdsForAnotherAsAgent : Bool

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 1 e n.º 2 (vigor 2026-06-08). A person is an account holder if registered or identified as such by the managing financial institution, unless, not being a financial institution, it holds the account for another as representative, custodian, nominee, signatory, investment adviser or intermediary. -/
def isAccountHolder (f : HolderFacts) : Bool :=
  f.registeredByManagingFI && !(!f.isFinancialInstitution && f.holdsForAnotherAsAgent)

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 2 (vigor 2026-06-08). When the registered person is such an agent, the other person (the principal) is equated to the account holder. -/
def principalEquatedToHolder (f : HolderFacts) : Bool :=
  f.registeredByManagingFI && !f.isFinancialInstitution && f.holdsForAnotherAsAgent

/-- Exactly one of the two applies to a registered person: either the person is the holder or the principal is. -/
theorem holder_xor_principal (f : HolderFacts) (h : f.registeredByManagingFI = true) :
    isAccountHolder f = !principalEquatedToHolder f := by
  cases f with | mk a b c => cases a <;> cases b <;> cases c <;> simp_all [isAccountHolder, principalEquatedToHolder]

/-- A party to a cash-value insurance contract or annuity contract. -/
structure PartyFacts where
  entitledToCashValue : Bool
  canChangeBeneficiary : Bool
  namedBeneficiary : Bool
  entitledToPaymentUnderContract : Bool

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 3 (vigor 2026-06-08). Holder of a cash-value insurance or annuity contract: whoever may benefit from the surrender value or change the beneficiary; if nobody can, any person named as beneficiary and any person entitled to payment under the contract. -/
def isHolderOfMonetizableContract (parties : List PartyFacts) (p : PartyFacts) : Bool :=
  if parties.any (fun q => q.entitledToCashValue || q.canChangeBeneficiary) then
    p.entitledToCashValue || p.canChangeBeneficiary
  else
    p.namedBeneficiary || p.entitledToPaymentUnderContract

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 4 (vigor 2026-06-08). On maturity of the contract each person entitled to receive a payment is equated to the account holder. -/
def equatedToHolderAtMaturity (p : PartyFacts) : Bool := p.entitledToPaymentUnderContract

/-- A named beneficiary without rights is not a holder when someone else can dispose of the cash value, but becomes
equated to one at maturity if entitled to a payment. -/
theorem named_beneficiary_only_at_maturity (q p : PartyFacts)
    (hq : q.entitledToCashValue = true) (hp1 : p.entitledToCashValue = false) (hp2 : p.canChangeBeneficiary = false)
    (_hp3 : p.namedBeneficiary = true) (hp4 : p.entitledToPaymentUnderContract = true) :
    isHolderOfMonetizableContract [q, p] p = false ∧ equatedToHolderAtMaturity p = true := by
  simp [isHolderOfMonetizableContract, equatedToHolderAtMaturity, hq, hp1, hp2, hp4]

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 5 (vigor 2026-06-08). "Procedimentos AML/KYC": the customer due-diligence procedures a reporting financial institution must follow (or analogous requirements) under the conditions of art. 28 of the annex. -/
def isAmlKycProcedure (customerDueDiligenceOrAnalogous : Bool) (art28ConditionsMet : Bool) : Bool :=
  customerDueDiligenceOrAnalogous && art28ConditionsMet

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 6 (vigor 2026-06-08). "Entidade": a legal person or a legal arrangement (company, partnership, trust, foundation). -/
def isEntity (legalPerson legalArrangement : Bool) : Bool := legalPerson || legalArrangement

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 7 a) e b) e n.º 8 (vigor 2026-06-08). One entity controls another when it holds directly or indirectly more than 50 % of the votes and of the value; the stakes are (votes, value). -/
def controlsEntity (stake : Rate × Rate) : Bool := controls stake.1 stake.2

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 7 (vigor 2026-06-08). "Entidade relacionada": a controls b, b controls a, both under common control (the same controller holds control of both), or both are investment entities under common management that performs their due diligence. -/
def relatedEntities (aStakeInB bStakeInA : Rate × Rate) (controllerStakeInA controllerStakeInB : Rate × Rate)
    (bothInvestmentEntities commonManagement managementDoesDueDiligence : Bool) : Bool :=
  controlsEntity aStakeInB || controlsEntity bStakeInA ||
  (controlsEntity controllerStakeInA && controlsEntity controllerStakeInB) ||
  (bothInvestmentEntities && commonManagement && managementDoesDueDiligence)

/-- Exactly 50 % of the votes and of the value is not control. -/
theorem fifty_percent_is_not_control : controlsEntity (50000, 50000) = false := by decide

/-- Votes alone are not enough: the text requires the votes and the value. -/
theorem votes_without_value_is_not_control : controlsEntity (80000, 50000) = false := by decide

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 9 (vigor 2026-06-08). "NIF": the tax identification number, or its functional equivalent where there is none. -/
def nif (taxId : Option String) (functionalEquivalent : Option String) : Option String :=
  match taxId with
  | some n => some n
  | none => functionalEquivalent

/-- Facts about a candidate "documento comprovativo". -/
inductive Doc where
  /-- a) certificate of residence from an authorised public body of the declared jurisdiction -/
  | residenceCertificate (issuedByAuthorisedPublicBody : Bool)
  /-- b) natural person: valid identification of an authorised public body showing the name, commonly used for identification -/
  | personId (validAndIssuedByPublicBody showsName commonlyUsedForId isNaturalPerson : Bool)
  /-- c) entity: official documentation of a public body showing name and principal-establishment address in the jurisdiction of declared residence or of incorporation -/
  | entityDocument (officialFromPublicBody showsName showsPrincipalAddressInResidenceOrIncorporation isEntityHolder : Bool)
  /-- d) audited financial statement, third-party credit report, bankruptcy filing or securities regulator report -/
  | financialOrCreditReport (isOneOfThose : Bool)

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 10 (vigor 2026-06-08). A "documento comprovativo" is any one of the four documents of alíneas a) to d), each with its conditions. -/
def isSupportingDocument : Doc → Bool
  | .residenceCertificate p => p
  | .personId v n c nat => v && n && c && nat
  | .entityDocument o n a e => o && n && a && e
  | .financialOrCreditReport b => b

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 11 e n.º 12 (vigor 2026-06-08). For a pre-existing entity account the institution may also use a classification in its records as supporting document if it is based on a standard industry coding system, was recorded in the ordinary course for AML/KYC or other non-tax regulatory purposes, and was implemented before the date used to classify the account as pre-existing (n.º 11), provided the institution neither knows nor has reason to presume it is incorrect or unreliable (n.º 12). -/
def classificationUsableAsSupportingDocument (preExistingEntityAccount standardIndustryCoding recordedForAmlOrRegulatoryNotTax
    implementedBeforeCutoff knowsOrHasReasonToPresumeUnreliable : Bool) : Bool :=
  preExistingEntityAccount && standardIndustryCoding && recordedForAmlOrRegulatoryNotTax && implementedBeforeCutoff &&
    !knowsOrHasReasonToPresumeUnreliable

/-- A classification that the institution has reason to doubt is never usable, whatever else holds. -/
theorem doubted_classification_unusable (a b c d : Bool) :
    classificationUsableAsSupportingDocument a b c d true = false := by
  simp [classificationUsableAsSupportingDocument]

/-- Source: DL 61/2013 [decreto] art. 4-H n.º 13 (vigor 2026-06-08). "Serviço de identificação": an electronic process made available free of charge by a Member State or the Union to a reporting financial institution to determine the identity and tax residence of an account holder or controlling person. -/
def isIdentificationService (electronicProcess freeOfCharge providedByMemberStateOrUnion toReportingFI forIdentityAndTaxResidence : Bool) : Bool :=
  electronicProcess && freeOfCharge && providedByMemberStateOrUnion && toReportingFI && forIdentityAndTaxResidence

end H

/-! ## Art. 4-J -/
namespace J

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 a) e n.º 2 (vigor 2023-07-27). A platform is software that connects sellers to users for a relevant activity (including any collection and payment mechanism), but not software that, without any other intervention in the activity, exclusively processes payments, lets users offer or promote an activity, or redirects users to a platform. -/
def isPlatform (isSoftware connectsSellersToUsers otherInterventionInActivity onlyPaymentsOrPromotionOrRedirect : Bool) : Bool :=
  isSoftware && connectsSellersToUsers && !(!otherInterventionInActivity && onlyPaymentsOrPromotionOrRedirect)

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 b) (vigor 2023-07-27). Platform operator: an entity that contracts with sellers to make all or part of a platform available. -/
def isPlatformOperator (isEntity contractsWithSellersToProvidePlatform : Bool) : Bool :=
  isEntity && contractsWithSellersToProvidePlatform

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 c) (vigor 2023-07-27). Excluded operator for `year`:
one that demonstrated beforehand and whose demonstration for that year is made by 31 January (passed
from a Saturday, Sunday or holiday), to the authority's satisfaction. -/
def isExcludedOperator (demonstratedBefore : Bool) (year demonstrationYear : Nat)
    (demonstrationDate : Date) (authoritySatisfied : Bool) : Bool :=
  demonstratedBefore && demonstrationYear == year
    && decide (demonstrationDate ≤ passaFimDiaUtil ⟨year, 1, 31⟩) && authoritySatisfied

/-- 31 January 2027 is a Sunday, so 1 February is in time and 2 February is late. -/
example : isExcludedOperator true 2027 2027 ⟨2027, 2, 1⟩ true = true ∧
    isExcludedOperator true 2027 2027 ⟨2027, 2, 2⟩ true = false := by
  decide +kernel

/-- A demonstration for 2024 does not serve for 2027. -/
example : isExcludedOperator true 2027 2024 ⟨2024, 1, 20⟩ true = false := by
  decide +kernel

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 h) e n.º 3 (vigor 2023-07-27). Relevant activity kinds. -/
inductive ActivityKind where
  | rentalOfImmovableProperty | personalService | saleOfGoods | rentalOfTransport
  deriving DecidableEq

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 h) e n.º 3 (vigor 2023-07-27). A relevant activity is an activity done for consideration that is one of the four kinds, not done by a seller as employee of the platform operator or of an entity related to it. -/
def isRelevantActivity (forConsideration : Bool) (kind : Option ActivityKind) (sellerIsEmployeeOfOperatorOrRelated : Bool) : Bool :=
  forConsideration && kind.isSome && !sellerIsEmployeeOfOperatorOrRelated

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 g) (vigor 2023-07-27). Qualified competent-authority agreement in force: it requires mandatory automatic exchange of information equivalent to art. 12 of annex II and the equivalence is confirmed by a Commission implementing act (art. 5 of Regulation (EU) 182/2011). -/
def isQualifiedAgreement (agreementWithNonUnionJurisdiction requiresEquivalentExchange equivalenceConfirmedByImplementingAct inForce : Bool) : Bool :=
  agreementWithNonUnionJurisdiction && requiresEquivalentExchange && equivalenceConfirmedByImplementingAct && inForce

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 i) (vigor 2023-07-27). Qualified relevant activity: a relevant activity subject to automatic exchange under a qualified agreement in force. -/
def isQualifiedRelevantActivity (relevant subjectToExchangeUnderQualifiedAgreement : Bool) : Bool :=
  relevant && subjectToExchangeUnderQualifiedAgreement

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 f) (vigor 2023-07-27). Qualified non-Union jurisdiction: a non-Union jurisdiction with a qualified agreement with the competent authorities of every Member State identified as reportable jurisdiction in a list it published; each pair is (agreement in force with that Member State, Member State identified in the list). -/
def isQualifiedNonUnionJurisdiction (isNonUnion : Bool) (memberStates : List (Bool × Bool)) : Bool :=
  isNonUnion && memberStates.all (fun p => !p.2 || p.1)

/-- A Member State that is not in the list needs no agreement; one that is in it does. -/
example : isQualifiedNonUnionJurisdiction true [(true, true), (false, false)] = true ∧
    isQualifiedNonUnionJurisdiction true [(true, true), (false, true)] = false := by
  decide

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 e) (vigor 2023-07-27). Qualified non-Union platform operator: one all of whose facilitated relevant activities are qualified, and which is tax resident in a qualified non-Union jurisdiction or, if not, is incorporated or has its seat or place of effective management there. -/
def isQualifiedNonUnionOperator (allActivitiesQualified residentInQualified incorporatedInQualified seatInQualified : Bool) : Bool :=
  allActivitiesQualified && (residentInQualified || (!residentInQualified && (incorporatedInQualified || seatInQualified)))

/-- Facts for the reporting-operator test. -/
structure OperatorFacts where
  excluded : Bool
  taxResidentInMemberState : Bool
  incorporatedInMemberState : Bool
  seatOrEffectiveManagementInMemberState : Bool
  permanentEstablishmentInMemberState : Bool
  qualifiedNonUnion : Bool
  facilitatesActivityByReportableSellersOrImmovablePropertyInMemberState : Bool

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 d) (vigor 2023-07-27). Reporting platform operator: not excluded and either (i) tax resident in a Member State or, failing that, incorporated there, with seat or effective management there, or with a permanent establishment there and not a qualified non-Union operator; or (ii) none of those, but facilitating a relevant activity by reportable sellers or one involving immovable property in a Member State, and not a qualified non-Union operator. -/
def isReportingOperator (o : OperatorFacts) : Bool :=
  !o.excluded &&
    (o.taxResidentInMemberState ||
      (!o.taxResidentInMemberState &&
        (o.incorporatedInMemberState || o.seatOrEffectiveManagementInMemberState ||
          (o.permanentEstablishmentInMemberState && !o.qualifiedNonUnion))) ||
      (!o.taxResidentInMemberState && !o.incorporatedInMemberState && !o.seatOrEffectiveManagementInMemberState &&
        !o.permanentEstablishmentInMemberState &&
        o.facilitatesActivityByReportableSellersOrImmovablePropertyInMemberState && !o.qualifiedNonUnion))

/-- A qualified non-Union operator incorporated in a Member State and not tax resident in one is still a reporting
operator by subalínea i) 1), because the exclusion of qualified operators is written only on 3) and ii). -/
theorem qualified_operator_can_still_report :
    ∃ o : OperatorFacts, o.qualifiedNonUnion = true ∧ isReportingOperator o = true :=
  ⟨⟨false, false, true, false, false, true, true⟩, rfl, rfl⟩

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 j) (vigor 2023-07-27). Consideration: compensation in any form, net of fees, commissions or taxes withheld or charged by the reporting operator, paid or credited to a seller for the relevant activity; the amount must be known or reasonably knowable by the operator. Returns `none` when the amount is not known or reasonably knowable. -/
def considerationAmount (paidOrCredited feesCommissionsTaxes : Cents) (knownOrReasonablyKnowable : Bool) : Option Cents :=
  if knownOrReasonablyKnowable then some (paidOrCredited - feesCommissionsTaxes) else none

/-- Source: DL 61/2013 [decreto] art. 4-J n.º 1 k) (vigor 2023-07-27). Personal service: work paid per unit of time or per task, done by one or more natural persons acting independently or for an entity, at a user's request, online or offline, after being facilitated through a platform. -/
def isPersonalService (paidPerTimeOrTask byNaturalPersons atUserRequest facilitatedThroughPlatform : Bool) : Bool :=
  paidPerTimeOrTask && byNaturalPersons && atUserRequest && facilitatedThroughPlatform

end J

/-! ## Art. 4-L -/
namespace L

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 a) (vigor 2026-06-08). Entity: a legal person or a legal arrangement. -/
def isEntity (legalPerson legalArrangement : Bool) : Bool := legalPerson || legalArrangement

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 b) (vigor 2026-06-08). Public entity: the government of a Member State or other jurisdiction, a political subdivision, or an agency or instrument wholly owned by one or several of these. -/
def isPublicEntity (isGovernmentOrSubdivision agencyWhollyOwnedByPublicEntities : Bool) : Bool :=
  isGovernmentOrSubdivision || agencyWhollyOwnedByPublicEntities

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 c) (vigor 2026-06-08). NIF of the seller: the tax number issued by the Member State or jurisdiction of residence of the seller, or its equivalent when there is none. -/
def sellerNif (issuedTaxNumber equivalent : Option String) : Option String :=
  match issuedTaxNumber with
  | some n => some n
  | none => equivalent

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 e) (vigor 2026-06-08). Main address: the address of the main residence of a natural-person seller, or of the registered office of an entity seller. -/
def mainAddress (isNaturalPerson : Bool) (mainResidence registeredOffice : String) : String :=
  if isNaturalPerson then mainResidence else registeredOffice

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 f) (vigor 2026-06-08). Reportable period: the calendar year to which a report relates. -/
def inReportablePeriod (reportYear : Nat) (d : Date) : Bool := d.y == reportYear

/-- A unit of real estate offered for rent. -/
structure Unit where
  address : String
  owner : String
  seller : String
  offeredOnPlatform : Bool

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 g) (vigor 2026-06-08). Two units belong to the same advertised property if they are at the same address, held by the same owner, and offered for rent on the platform by the same seller. -/
def sameAdvertisedProperty (a b : Unit) : Bool :=
  a.address == b.address && a.owner == b.owner && a.seller == b.seller && a.offeredOnPlatform && b.offeredOnPlatform

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 h) (vigor 2026-06-08). Financial account identifier: the unique number or reference of the bank or similar payment-services account into which the consideration is paid or credited, made available to the operator. -/
def isFinancialAccountIdentifier (uniqueReference accountIsBankOrSimilarPayment considerationPaidIntoIt availableToOperator : Bool) : Bool :=
  uniqueReference && accountIsBankOrSimilarPayment && considerationPaidIntoIt && availableToOperator

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 i) (vigor 2026-06-08). Good: a tangible good. -/
def isGood (tangible : Bool) : Bool := tangible

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 d) (vigor 2026-06-08). VAT number: the unique number identifying a taxable person or non-taxable legal entity registered for VAT. -/
def isVatNumber (uniqueNumber identifiesRegisteredTaxableOrLegalEntity : Bool) : Bool :=
  uniqueNumber && identifiesRegisteredTaxableOrLegalEntity

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 1 j) (vigor 2026-06-08). Identification service for platform operators: a free electronic process made available by a Member State or the Union to a reporting operator to determine the identity and tax residence of a seller. -/
def isIdentificationService (electronicProcess freeOfCharge providedByMemberStateOrUnion toReportingOperator forIdentityAndTaxResidenceOfSeller : Bool) : Bool :=
  electronicProcess && freeOfCharge && providedByMemberStateOrUnion && toReportingOperator && forIdentityAndTaxResidenceOfSeller

/-- Denominator for a product of `n` stakes in milli-percent. -/
def den (rs : List Rate) : Int := (100000 : Int) ^ rs.length

/-- Numerator of the product of stakes in milli-percent. -/
def num (rs : List Rate) : Int := rs.foldr (· * ·) 1

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 2 e n.º 3 (vigor 2026-06-08). The product of the
stakes along a chain of holdings exceeds 50 %; an empty chain is no holding. -/
def chainExceedsHalf (rs : List Rate) : Bool := !rs.isEmpty && decide (num rs * 2 > den rs)

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 3 (vigor 2026-06-08). Voting stake at one level: more than 50 % of the votes counts as 100 %. -/
def effectiveVotes (r : Rate) : Rate := if 50000 < r then full else r

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 2 e n.º 3 (vigor 2026-06-08). Control through one
chain of holdings, (value, votes) per level: the product of the value stakes and that of the
effective voting stakes both exceed 50 %. Direct and indirect holdings are not added up. -/
def controlsThroughChain (chain : List (Rate × Rate)) : Bool :=
  chainExceedsHalf (chain.map (·.1)) && chainExceedsHalf (chain.map (fun p => effectiveVotes p.2))

/-- Source: DL 61/2013 [decreto] art. 4-L n.º 2 (vigor 2026-06-08). Related entities for platform operators: one controls the other, or both are under common control (the same controller controls both through chains). -/
def relatedEntities (aInB bInA : List (Rate × Rate)) (controllerInA controllerInB : List (Rate × Rate)) : Bool :=
  controlsThroughChain aInB || controlsThroughChain bInA ||
  (controlsThroughChain controllerInA && controlsThroughChain controllerInB)

theorem num_full (rs : List Rate) (h : ∀ r ∈ rs, r = full) : num rs = den rs := by
  induction rs with
  | nil => simp [num, den]
  | cons a t ih =>
    have ha : a = full := h a (by simp)
    have ht := ih (fun r hr => h r (by simp [hr]))
    simp only [num, den, List.foldr_cons, List.length_cons] at *
    rw [ha, Int.pow_succ, ht]
    simp [full, Int.mul_comm]

/-- Voting control is inherited through any number of levels as soon as each level holds a majority
of the votes: a majority counts as 100 %, so the product is 100 % for every chain with a holding. -/
theorem majority_votes_chain (chain : List (Rate × Rate)) (hne : chain ≠ [])
    (h : ∀ p ∈ chain, 50000 < p.2) :
    chainExceedsHalf (chain.map (fun p => effectiveVotes p.2)) = true := by
  have hall : ∀ r ∈ chain.map (fun p => effectiveVotes p.2), r = full := by
    intro r hr
    simp only [List.mem_map] at hr
    obtain ⟨p, hp, rfl⟩ := hr
    simp [effectiveVotes, h p hp]
  have := num_full _ hall
  have he : (chain.map (fun p => effectiveVotes p.2)).isEmpty = false := by simpa using hne
  simp only [chainExceedsHalf, this, he, Bool.not_false, Bool.true_and, decide_eq_true_eq]
  have hd : 0 < den (chain.map (fun p => effectiveVotes p.2)) := by
    simp [den]; exact Int.pow_pos (by decide)
  omega

/-- But majority votes at each level do not give control if the value stakes multiply to 50 % or less: two levels of
51 % of the value (26,01 %) with majority votes are not control, since the text asks for votes and value. -/
theorem votes_majority_value_diluted :
    controlsThroughChain [(51000, 51000), (51000, 51000)] = false := by decide

/-- A direct 50 % stake is not enough, while 50,001 % is. -/
theorem direct_stake_threshold :
    controlsThroughChain [(50000, 50000)] = false ∧ controlsThroughChain [(50001, 50001)] = true := by decide

/-- With no holding at all there is no control, and the two entities are not related. -/
example : controlsThroughChain [] = false ∧ relatedEntities [] [] [] [] = false := by decide

end L

/-! ## Art. 4-M -/
namespace M

/-- Source: DL 61/2013 [decreto] art. 4-M n.º 1 b) e c) (vigor 2026-06-08). Central bank digital currency: digital fiat currency issued by a central bank or other monetary authority. -/
def isCbdc (digitalFiat issuedByCentralBankOrMonetaryAuthority : Bool) : Bool := digitalFiat && issuedByCentralBankOrMonetaryAuthority

/-- Source: DL 61/2013 [decreto] art. 4-M n.º 3 (vigor 2026-06-08). A product is not created with the sole purpose of facilitating a transfer of funds if, in the ordinary course of business of the issuing entity, the funds are held more than 60 days after receipt of the instructions or, with no instructions, more than 60 days after receipt of the funds. `daysSinceInstructions` is `none` when there are no instructions. -/
def heldTooLong (daysSinceInstructions : Option Nat) (daysSinceFunds : Nat) : Bool :=
  match daysSinceInstructions with
  | some d => decide (d > 60)
  | none => decide (daysSinceFunds > 60)

/-- Source: DL 61/2013 [decreto] art. 4-M n.º 2 e n.º 3 (vigor 2026-06-08). A product is created solely to facilitate a transfer of funds from a customer to another person on the customer's instructions if that is its purpose and the funds are not held for more than 60 days. -/
def createdSolelyForTransfer (purposeIsTransferOnly : Bool) (daysSinceInstructions : Option Nat) (daysSinceFunds : Nat) : Bool :=
  purposeIsTransferOnly && !heldTooLong daysSinceInstructions daysSinceFunds

/-- Source: DL 61/2013 [decreto] art. 4-M n.º 1 e) e n.º 2 (vigor 2026-06-08). Electronic money: a crypto-asset that is a digital representation of a single fiat currency, issued on receipt of funds for payment transactions, represented by a claim on the issuer in that currency, accepted by persons other than the issuer, and redeemable at any time at par on the holder's request by regulatory requirement; products created solely to facilitate a transfer are not electronic money. -/
def isElectronicMoney (singleFiatRepresentation issuedOnReceiptOfFunds claimOnIssuerSameCurrency acceptedByOthers redeemableAtPar : Bool)
    (solelyForTransfer : Bool) : Bool :=
  singleFiatRepresentation && issuedOnReceiptOfFunds && claimOnIssuerSameCurrency && acceptedByOthers && redeemableAtPar &&
    !solelyForTransfer

/-- Source: DL 61/2013 [decreto] art. 4-M n.º 1 a) e d) (vigor 2026-06-08). Reportable crypto-asset: any crypto-asset (MiCA art. 3(1)(5)) that is not a CBDC, not electronic money, and not one that the reporting provider has adequately determined cannot be used for payment or investment. -/
def isReportableCryptoAsset (isCryptoAsset isCbdc isEMoney adequatelyDeterminedNotForPaymentOrInvestment : Bool) : Bool :=
  isCryptoAsset && !isCbdc && !isEMoney && !adequatelyDeterminedNotForPaymentOrInvestment

/-- The 60-day line: holding funds for exactly 60 days still counts as transfer-only, 61 days does not. -/
theorem sixty_day_boundary :
    heldTooLong none 60 = false ∧ heldTooLong none 61 = true ∧
    heldTooLong (some 60) 500 = false ∧ heldTooLong (some 61) 0 = true := by decide

/-- When instructions exist, only the time since the instructions counts, however long the funds were held before. -/
theorem instructions_override_funds_age (d : Nat) (f : Nat) :
    heldTooLong (some d) f = decide (d > 60) := rfl

end M

/-! ## Art. 4-O -/
namespace O

/-- Source: DL 61/2013 [decreto] art. 4-O alínea e) (vigor 2026-06-08). Fiat currency: the official currency of a jurisdiction issued by it or by its central bank or monetary authority, in notes and coins or in digital forms including bank reserves, CBDC and commercial bank money and electronic money products. -/
def isFiatCurrency (officialCurrencyOfJurisdiction issuedByJurisdictionOrItsCentralBank : Bool) : Bool :=
  officialCurrencyOfJurisdiction && issuedByJurisdictionOrItsCentralBank

/-- Source: DL 61/2013 [decreto] art. 4-O alínea b) (vigor 2026-06-08). Exchange transaction: any exchange between reportable crypto-assets and fiat currencies, or between one or more forms of reportable crypto-assets. -/
def isExchangeTransaction (leftReportableCrypto rightReportableCrypto rightFiat : Bool) : Bool :=
  leftReportableCrypto && (rightFiat || rightReportableCrypto)

/-- Source: DL 61/2013 [decreto] art. 4-O alínea d) (vigor 2026-06-08). Transfer: a transaction moving a reportable crypto-asset to or from the address or account of a crypto-asset user that is not an account held by the reporting provider on that user's behalf, when the provider, from what it knows at the time, cannot determine that it is an exchange transaction. -/
def isTransfer (movesReportableCrypto : Bool) (toOrFromAddressNotHeldByProviderForUser : Bool) (providerCanDetermineExchange : Bool) : Bool :=
  movesReportableCrypto && toOrFromAddressNotHeldByProviderForUser && !providerCanDetermineExchange

/-- Source: DL 61/2013 [decreto] art. 4-O alínea a) (vigor 2026-06-08). Reportable transaction: any exchange transaction and any transfer of reportable crypto-assets. -/
def isReportableTransaction (exchange transfer : Bool) : Bool := exchange || transfer

/-- Source: DL 61/2013 [decreto] art. 4-O alínea c) (vigor 2026-06-08). Reportable retail payment transaction: a transfer of reportable crypto-assets in consideration for goods or services worth more than USD 50 000 (or the equivalent in another currency). The value is given in US cents. -/
def isReportableRetailPayment (isTransferOfReportableCrypto : Bool) (valueUsdCents : Cents) : Bool :=
  isTransferOfReportableCrypto && decide (valueUsdCents > 5000000)

/-- Exactly USD 50 000 is not above the threshold. -/
theorem retail_threshold_is_strict :
    isReportableRetailPayment true 5000000 = false ∧ isReportableRetailPayment true 5000001 = true := by decide

end O

/-! ## Art. 4-P -/
namespace P

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 d) e f) (vigor 2026-06-08). Pre-existing user: the
relationship with the reporting provider is established on 31 December 2025: it began by that day
and had not ended before it. -/
def isPreExisting (establishedOn : Date) (endedOn : Option Date) : Bool :=
  decide (establishedOn ≤ ⟨2025, 12, 31⟩) && endedOn.all fun e => decide (⟨2025, 12, 31⟩ ≤ e)

/-- A relationship that ended in June 2024 did not exist on 31 December 2025. -/
example : isPreExisting ⟨2020, 1, 1⟩ (some ⟨2024, 6, 30⟩) = false ∧
    isPreExisting ⟨2020, 1, 1⟩ (some ⟨2025, 12, 31⟩) = true ∧
    isPreExisting ⟨2020, 1, 1⟩ none = true := by
  decide

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 b) e n.º 2 (vigor 2026-06-08). Crypto-asset user: a natural person or entity that is a customer of a reporting provider for reportable transactions, other than a non-financial agent (representative, custodian, nominee, signatory, adviser or intermediary) acting for another, who is then the user. -/
def isCryptoAssetUser (isCustomerForReportableTransactions isFinancialInstitutionOrReportingProvider actsForAnotherAsAgent : Bool) : Bool :=
  isCustomerForReportableTransactions && !(!isFinancialInstitutionOrReportingProvider && actsForAnotherAsAgent)

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 3 (vigor 2026-06-08). When the provider carries out reportable retail payment transactions for a merchant, the merchant's customer (the counterparty) is also treated as the user for that transaction if the provider must verify that customer's identity because of the transaction under the anti-money-laundering law. -/
def merchantCounterpartyIsUser (providerPerformsRetailPaymentsForMerchant mustVerifyIdentityUnderAmlLaw : Bool) : Bool :=
  providerPerformsRetailPaymentsForMerchant && mustVerifyIdentityUnderAmlLaw

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 h) e n.º 4 (vigor 2026-06-08). Person of a reportable jurisdiction: tax resident in it under its law, or the estate of a deceased who was resident. An entity without tax residence (partnership, LLC or similar) is resident where its place of effective management is. -/
def isPersonOfReportableJurisdiction (taxResident : Bool) (estateOfResidentDeceased : Bool) (entityWithoutTaxResidence : Bool)
    (effectiveManagementInJurisdiction : Bool) : Bool :=
  if entityWithoutTaxResidence then effectiveManagementInJurisdiction else taxResident || estateOfResidentDeceased

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 i) (vigor 2026-06-08). Reportable jurisdiction: a Member State, or a non-Union jurisdiction with which Portugal has an agreement obliging it to supply information corresponding to art. 1 of annex III and which is on the portaria list (notified to the Commission and the Secretariat), or with which the Union has such an agreement and which is on the Commission's list. -/
def isReportableJurisdiction (isMemberState : Bool) (portugalAgreementAndOnNotifiedList : Bool) (unionAgreementAndOnCommissionList : Bool) : Bool :=
  isMemberState || portugalAgreementAndOnNotifiedList || unionAgreementAndOnCommissionList

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 a) e g) (vigor 2026-06-08). Reportable person: a person of a reportable jurisdiction who is not an excluded person; a reportable user is a crypto-asset user who is a reportable person. -/
def isReportableUser (isUser personOfReportableJurisdiction isExcludedPerson : Bool) : Bool :=
  isUser && personOfReportableJurisdiction && !isExcludedPerson

/-- Roles in a trust or similar arrangement. -/
inductive TrustRole where
  | settlor | trustee | protector | beneficiary | beneficiaryClass | otherUltimateControl | other
  deriving DecidableEq

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 j) (vigor 2026-06-08). Controlling person of a trust: settlors, trustees, protectors (if any), beneficiaries or classes of beneficiaries, and any other natural person with ultimate effective control; for other arrangements, the persons in similar or equivalent positions. -/
def isControllingPersonOfArrangement (isNaturalPerson : Bool) (role : TrustRole) (similarPositionInOtherArrangement : Bool) : Bool :=
  isNaturalPerson && (role != TrustRole.other || similarPositionInOtherArrangement)

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 l) e n.º 6 (vigor 2026-06-08). The ten categories of passive income. -/
inductive IncomeKind where
  | dividends | interest | rentsAndRoyalties | annuities | reportableCryptoIncome | gainsOnFinancialOrCrypto
  | gainsOnDerivatives | currencyGains | swaps | monetizableInsurance | other
  deriving DecidableEq

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 l) e n.º 6 (vigor 2026-06-08). Gross income is passive if it falls in one of the categories, except rents and royalties obtained in an active business conducted at least partly by the entity's employees; and not passive are the income of an entity that regularly acts as intermediary in financial assets or reportable crypto-assets from transactions in the ordinary course of that role, and income from assets held to invest the capital of an insurance company. -/
def isPassiveIncome (kind : IncomeKind) (rentsFromActiveBusinessWithEmployees intermediaryOrdinaryCourse insuranceCapitalAssets : Bool) : Bool :=
  kind != IncomeKind.other &&
  !(kind == IncomeKind.rentsAndRoyalties && rentsFromActiveBusinessWithEmployees) &&
  !intermediaryOrdinaryCourse && !insuranceCapitalAssets

/-- Facts for the non-profit criterion vi). -/
structure NonProfitFacts where
  exclusivePurposeOrAssociationType : Bool
  exemptFromIncomeTax : Bool
  noOwnersOrBeneficiariesOfIncomeOrAssets : Bool
  lawOrDocumentsForbidDistributionToNonCharities : Bool
  liquidationAssetsToPublicEntityOrNonProfit : Bool

/-- Facts for the active-entity criteria. -/
structure ActiveFacts where
  passiveGrossIncome : Cents
  totalGrossIncomePreviousYear : Cents
  passiveAssets : Cents
  totalAssetsPreviousYear : Cents
  holdsSubsidiariesNonFi : Bool
  operatesOrPresentsAsInvestmentFund : Bool
  noActivityYetButInvestsForNonFi : Bool
  /-- The day of the initial constitution. -/
  constitutedOn : Date
  notFiInLastFiveYearsAndLiquidatingOrRestructuring : Bool
  treasuryForRelatedNonFiAndGroupNotFi : Bool
  nonProfit : NonProfitFacts

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) i) (vigor 2026-06-08). Criterion i): passive gross income of the previous calendar year below 50 % of gross income and passive assets below 50 % of assets. -/
def activeByI (f : ActiveFacts) : Bool :=
  decide (2 * f.passiveGrossIncome < f.totalGrossIncomePreviousYear) && decide (2 * f.passiveAssets < f.totalAssetsPreviousYear)

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) ii) (vigor 2026-06-08). Criterion ii): activities consist substantially in holding the outstanding shares of, or financing and providing services to, subsidiaries that are not financial institutions; excluded if it operates or presents itself as an investment fund (private equity, venture capital, leveraged buy-out or similar). -/
def activeByII (f : ActiveFacts) : Bool := f.holdsSubsidiariesNonFi && !f.operatesOrPresentsAsInvestmentFund

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) iii) (vigor 2026-06-08). Criterion iii): no
activity yet, invests capital to carry on a non-financial activity, and the 24 months from the
initial constitution have not ended before `hoje`. -/
def activeByIII (f : ActiveFacts) (hoje : Date) : Bool :=
  f.noActivityYetButInvestsForNonFi && decide (hoje ≤ addMonths f.constitutedOn 24)

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) iv) (vigor 2026-06-08). Criterion iv): not a financial institution in the last five years and liquidating assets or restructuring to continue or resume a non-financial activity. -/
def activeByIV (f : ActiveFacts) : Bool := f.notFiInLastFiveYearsAndLiquidatingOrRestructuring

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) v) (vigor 2026-06-08). Criterion v): main activity is financing and hedging with or for related non-financial entities, none for non-related entities, and the group's main activity is not that of a financial institution. -/
def activeByV (f : ActiveFacts) : Bool := f.treasuryForRelatedNonFiAndGroupNotFi

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) vi) (vigor 2026-06-08). Criterion vi): all five non-profit requirements together. -/
def activeByVI (f : ActiveFacts) : Bool :=
  let n := f.nonProfit
  n.exclusivePurposeOrAssociationType && n.exemptFromIncomeTax && n.noOwnersOrBeneficiariesOfIncomeOrAssets &&
  n.lawOrDocumentsForbidDistributionToNonCharities && n.liquidationAssetsToPublicEntityOrNonProfit

/-- Source: DL 61/2013 [decreto] art. 4-P n.º 1 k) (vigor 2026-06-08). Active entity: meets any one of the criteria i) to vi). -/
def isActiveEntity (f : ActiveFacts) (hoje : Date) : Bool :=
  activeByI f || activeByII f || activeByIII f hoje || activeByIV f || activeByV f || activeByVI f

/-- An entity with no gross income in the previous year cannot satisfy criterion i): "menos de 50 %" of zero is not
satisfiable. -/
theorem zero_income_never_active_by_i (f : ActiveFacts) (h : f.totalGrossIncomePreviousYear = 0) (hp : 0 ≤ f.passiveGrossIncome) :
    activeByI f = false := by
  have : ¬ (2 * f.passiveGrossIncome < f.totalGrossIncomePreviousYear) := by
    have key : ∀ x : Int, 0 ≤ x → ¬ 2 * x < 0 := by intro x hx; omega
    rw [h]; exact key _ hp
  simp [activeByI, this]

/-- The 24-month window of criterion iii): for an entity constituted on 10 January 2024 it holds on
10 January 2026 and fails from the next day on, also while only 24 whole months have passed. -/
theorem start_up_window (f : ActiveFacts) (h : f.noActivityYetButInvestsForNonFi = true) :
    [⟨2026, 1, 10⟩, ⟨2026, 1, 11⟩, ⟨2026, 2, 5⟩].map
      (activeByIII { f with constitutedOn := ⟨2024, 1, 10⟩ }) = [true, false, false] := by
  have e : ∀ d, activeByIII { f with constitutedOn := ⟨2024, 1, 10⟩ } d
      = decide (d ≤ addMonths ⟨2024, 1, 10⟩ 24) := fun d => by
    simp [activeByIII, h]
  simp only [List.map, e]
  decide

end P

/-! ## Art. 4-Q -/
namespace Q

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 2 e n.º 3 (vigor 2026-06-08). Start of the test period: the shorter of the three years ending on 31 December of the year before `year` and the existence of the entity, so the later of 1 January of `year - 3` and the date of formation. -/
def testPeriodStart (year : Nat) (formation : Date) : Date :=
  if formation ≤ ⟨year - 3, 1, 1⟩ then ⟨year - 3, 1, 1⟩ else formation

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 2 (vigor 2026-06-08). Custodial institution test: gross income from holding financial assets for third parties and related financial services is at least 20 % of gross income over the test period. -/
def substantialCustodialActivity (custodialIncome grossIncome : Cents) : Bool :=
  decide (100 * custodialIncome ≥ 20 * grossIncome)

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 c) e n.º 2 (vigor 2026-06-08). Custodial institution: an entity whose business consists, in a substantial part, in holding financial assets for others. -/
def isCustodialInstitution (custodialIncome grossIncome : Cents) : Bool := substantialCustodialActivity custodialIncome grossIncome

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 d) (vigor 2026-06-08). Depository institution: accepts deposits in the ordinary course of banking or similar business, or holds electronic money or central bank digital currency for customers' benefit. -/
def isDepositoryInstitution (acceptsDeposits holdsEMoneyOrCbdcForCustomers : Bool) : Bool := acceptsDeposits || holdsEMoneyOrCbdcForCustomers

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 3 a) (vigor 2026-06-08). Primary activity / principal income test: gross income from the relevant activities is at least 50 % of gross income over the test period. -/
def principalActivityTest (relevantIncome grossIncome : Cents) : Bool := decide (100 * relevantIncome ≥ 50 * grossIncome)

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 e) e n.º 3 (vigor 2026-06-08). Investment entity: (i) primary activity (50 % test) of trading, portfolio management or other investing or managing of financial assets, cash or reportable crypto-assets on behalf of customers (not mere exchange services), or (ii) gross income primarily (50 % test) from investing or trading in financial assets or reportable crypto-assets while managed by a depository institution, custodial institution, specified insurance company or an investment entity of type (i); never an entity that is an active entity by criteria ii) to v) of art. 4-P n.º 1 k). -/
def isInvestmentEntity (primaryActivityOnBehalfOfCustomers : Bool) (primaryActivityIsOnlyExchangeServices : Bool)
    (incomePrimarilyFromInvesting : Bool) (managedByFiOfTheListedKinds : Bool) (activeByCriteriaIIToV : Bool) : Bool :=
  (primaryActivityOnBehalfOfCustomers && !primaryActivityIsOnlyExchangeServices ||
    incomePrimarilyFromInvesting && managedByFiOfTheListedKinds) && !activeByCriteriaIIToV

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 b) e f) (vigor 2026-06-08). Financial institution: custodial institution, depository institution, investment entity or specified insurance company; the last is an insurer or the holding company of an insurer that issues, or must make payments under, a cash-value insurance contract or an annuity contract. -/
def isFinancialInstitution (custodial depository investmentEntity : Bool) (isInsurerOrHolding issuesOrPaysMonetizableOrAnnuity : Bool) : Bool :=
  custodial || depository || investmentEntity || (isInsurerOrHolding && issuesOrPaysMonetizableOrAnnuity)

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 g) e n.º 5 (vigor 2026-06-08). Public entity: a
government, political subdivision or wholly owned agency; or an integral part or a controlled
entity, these two only if no income inures to natural persons. -/
def isPublicEntity (governmentSubdivisionOrWhollyOwnedAgency : Bool)
    (integralPart : Bool) (integralNetIncomeToJurisdictionAccounts : Bool) (integralPersonIsPrivateIndividual : Bool)
    (controlled : Bool) (controlledWhollyOwnedAndControlled controlledIncomeToPublicAccounts controlledAssetsRevert : Bool)
    (incomeInuresToNaturalPersons : Bool) : Bool :=
  governmentSubdivisionOrWhollyOwnedAgency ||
    !incomeInuresToNaturalPersons &&
      ((integralPart && integralNetIncomeToJurisdictionAccounts
          && !integralPersonIsPrivateIndividual)
        || (controlled && controlledWhollyOwnedAndControlled && controlledIncomeToPublicAccounts
          && controlledAssetsRevert))

/-- A government or municipality stays a public entity whatever the income does; an integral part
or a controlled entity does not. -/
example : isPublicEntity true false false false false false false false true = true ∧
    isPublicEntity false true true false false false false false true = false ∧
    isPublicEntity false false false false true true true true true = false := by
  decide

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 6 (vigor 2026-06-08). Income inures to natural persons: not if they merely benefit from a public programme carried out in the general interest or related to public administration, but yes if the income comes from using a public entity for a commercial activity such as commercial banking providing financial services to natural persons. `otherwiseInures` covers any other case, on which the text is silent. -/
def incomeInuresToNaturalPersons (beneficiariesOfPublicProgramme programmeForGeneralInterest : Bool)
    (commercialActivityForIndividuals otherwiseInures : Bool) : Bool :=
  commercialActivityForIndividuals || (otherwiseInures && !(beneficiariesOfPublicProgramme && programmeForGeneralInterest))

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 h) (vigor 2026-06-08). International organisation:
an intergovernmental or supranational organisation of governments with a headquarters agreement, or
an agency wholly owned by such an organisation; no income may inure to natural persons. -/
def isInternationalOrganisation (orgOfGovernments headquartersAgreement incomeToNaturalPersons
    agencyOfSuchOrg : Bool) : Bool :=
  (orgOfGovernments && headquartersAgreement || agencyOfSuchOrg) && !incomeToNaturalPersons

/-- Art. 4-Q n.º 1 h): a wholly owned agency of such an organisation needs no headquarters
agreement of its own; the organisation does. -/
example : isInternationalOrganisation false false false true = true ∧
    isInternationalOrganisation true false false false = false := by
  decide

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 a) (vigor 2026-06-08). Excluded person: an entity whose securities are regularly traded on an established securities market; an entity related to it; a public entity; an international organisation; a central bank; or a financial institution that is not an investment entity of type e) ii) (one that is managed by another financial institution). -/
def isExcludedPerson (regularlyTradedOnEstablishedMarket relatedToSuchEntity publicEntity internationalOrganisation centralBank : Bool)
    (isFinancialInstitution isInvestmentEntityOfTypeEII : Bool) : Bool :=
  regularlyTradedOnEstablishedMarket || relatedToSuchEntity || publicEntity || internationalOrganisation || centralBank ||
    (isFinancialInstitution && !isInvestmentEntityOfTypeEII)

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 i) e n.º 7 (vigor 2026-06-08). Financial asset: a security, partnership interest, commodity, swap, insurance or annuity contract or any right (futures, forwards, options) in these or in reportable crypto-assets; but not a non-debt right in immovable property. -/
def isFinancialAsset (isListedKind : Bool) (isNonDebtRightInImmovableProperty : Bool) : Bool :=
  isListedKind && !isNonDebtRightInImmovableProperty

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 j) e n.º 8 (vigor 2026-06-08). Equity interest of a financial institution that is a trust: held by any person treated as settlor or beneficiary of all or part of the trust, or by any other natural person exercising ultimate effective control; a reportable person is a beneficiary if entitled to receive, directly or through a nominee, a mandatory or discretionary distribution. -/
def holdsEquityInterestInTrust (treatedAsSettlorOrBeneficiary ultimateEffectiveControlNaturalPerson : Bool) : Bool :=
  treatedAsSettlorOrBeneficiary || ultimateEffectiveControlNaturalPerson

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 j) e n.º 8 (vigor 2026-06-08). A person is a beneficiary of a trust if entitled to receive, directly or indirectly (including through a nominee), a mandatory or discretionary distribution. -/
def isBeneficiaryOfTrust (entitledDirectOrIndirectMandatoryOrDiscretionary : Bool) : Bool := entitledDirectOrIndirectMandatoryOrDiscretionary

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 k) (vigor 2026-06-08). Insurance contract: a contract, other than an annuity contract, under which the issuer agrees to pay an amount on the occurrence of a specified risk (death, illness, accident, liability, property). -/
def isInsuranceContract (isAnnuity : Bool) (issuerPaysOnSpecifiedRisk : Bool) : Bool := !isAnnuity && issuerPaysOnSpecifiedRisk

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 l) (vigor 2026-06-08). Annuity contract: the issuer agrees to make payments for a period determined wholly or partly by the life expectancy of one or more natural persons, or a contract treated as an annuity by the law or practice of the issuing jurisdiction under which payments are for a fixed term. -/
def isAnnuityContract (paymentsDeterminedByLifeExpectancy treatedAsAnnuityByIssuingJurisdiction paymentsForFixedTerm : Bool) : Bool :=
  paymentsDeterminedByLifeExpectancy || (treatedAsAnnuityByIssuingJurisdiction && paymentsForFixedTerm)

/-- Kinds of amount payable under an insurance contract, with the conditions of art. 4-Q n.º 9. -/
inductive PayableKind where
  | other
  /-- a) payable exclusively on the death of an insured under a life insurance contract -/
  | deathOnly (underLifeInsurance : Bool)
  /-- b) benefits for bodily injury or sickness or other indemnification of economic loss on the insured risk -/
  | bodilyOrIndemnity
  /-- c) refund of premium net of charges for cancellation, risk reduction or premium recalculation after an error, under a non-annuity contract that is not investment-linked life insurance -/
  | premiumRefund (nonAnnuityNotInvestmentLinked validReason : Bool)
  /-- d) policyholder dividend other than at termination, under a contract whose only benefits are those of b) -/
  | policyholderDividend (paidOnTermination onlyBenefitsAreBodilyOrIndemnity : Bool)
  /-- e) refund of advance premium or premium deposit for a contract with premiums paid at least annually, not above next year's premium -/
  | advancePremium (premiumPaidAtLeastAnnually notAboveNextYearsPremium : Bool)

/-- An amount payable under the contract. -/
structure Payable where
  kind : PayableKind
  amount : Cents

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 9 (vigor 2026-06-08). Amounts that are excluded from "valor em numerário". -/
def excludedFromCashValue : PayableKind → Bool
  | .other => false
  | .deathOnly l => l
  | .bodilyOrIndemnity => true
  | .premiumRefund n v => n && v
  | .policyholderDividend t o => !t && o
  | .advancePremium a n => a && n

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 n) e n.º 9 (vigor 2026-06-08). Cash value: the greater of the amount the policyholder may receive on surrender or termination (computed without deduction of surrender charges or policy loans, and leaving out the amounts of n.º 9) and the amount the policyholder may borrow under or in respect of the contract. -/
def cashValue (payables : List Payable) (borrowable : Cents) : Cents :=
  max ((payables.filter (fun p => !excludedFromCashValue p.kind)).foldr (fun p acc => p.amount + acc) 0) borrowable

/-- Source: DL 61/2013 [decreto] art. 4-Q n.º 1 m) (vigor 2026-06-08). Cash-value insurance contract: an insurance contract that has a cash value, other than a liability reinsurance contract between two insurers. -/
def isMonetizableInsurance (isInsurance isLiabilityReinsuranceBetweenInsurers : Bool) (payables : List Payable) (borrowable : Cents) : Bool :=
  isInsurance && !isLiabilityReinsuranceBetweenInsurers && decide (0 < cashValue payables borrowable)

/-- A contract whose only amount payable is on death of the insured has no cash value and is not a cash-value
insurance contract, unless the holder may borrow against it. -/
theorem death_only_policy_not_monetizable (n : Cents) :
    isMonetizableInsurance true false [⟨.deathOnly true, n⟩] 0 = false := by
  simp [isMonetizableInsurance, cashValue, excludedFromCashValue]

/-- Exactly 20 % of gross income is already substantial; just below is not. -/
theorem custodial_threshold :
    substantialCustodialActivity 20 100 = true ∧ substantialCustodialActivity 19 100 = false := by decide

/-- A newly formed entity's test period starts on its formation date. -/
theorem young_entity_period_starts_at_formation :
    testPeriodStart 2026 ⟨2025, 6, 1⟩ = ⟨2025, 6, 1⟩ ∧ testPeriodStart 2026 ⟨2000, 6, 1⟩ = ⟨2023, 1, 1⟩ := by decide

end Q

end Law.Acts.DL_61_2013.P002
