import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 314 to 429: budget execution, COVID supports, tax and authorisation rules

## Articles formalized (Lei 2/2020 [decreto])
* art. 314 (EUR 100 000 campaign and 90-day regulation deadline), 315 (Tribunal de Contas certification by 30 June),
  316 (SNC-AP accounts of 2019, CGA deadline 31 May 2020), 318 n.º 3 to 6 (large fires, exemptions from prior review),
  320 (SAPA review: 45 days, 90 days, first semester), 325 and 325-A (legislative authorisations and their lapse),
  325-D (PPR/PPE/PPR-E redemption), 325-E (CAP advance), 325-F (sickness subsidy 100 % up to 28 days),
  325-G (extraordinary support: eligibility, 1 IAS, July to December, 30-month integration, contributions),
  329 (IRS transitional: art. 2.º-B and non-habitual residents), 333 (environmental deduction, EUR 1 000 cap),
  336 (IRC consignation to the FEFSS), 347 (soft-drink tax: SNS consignation, 3 % AT retention),
  349 (transitional ISP/CO2 percentages by fuel and year, revenue split), 356 (EBF extension to 31 Dec 2020),
  358 (EBF authorisation: 20 % interior jobs, PPF 30 % up to EUR 450), 362 (DLRR authorisation),
  371 (ISP additional per litre, EUR 30 000 000 cap, 3 % retention), 377 (energy-sector levy authorisation, 90 days),
  384 (JMJ donations: 140 % cost, 30 % IRS deduction), 405 (local company board: 3-year mandate),
  429 (the start of effects of art. 13 n.º 2 of DL 137/2014, set by its art. 86, is postponed to 1
  January 2021).

## Modelling choices and readings
* Money is `Cents`; percentages are plain `Nat` percent unless a statute figure needs finer grain (`Rate`, milli-percent).
  Amounts such as IAS, the RMMG, the contribution rate of independent workers and the rates of the Código dos IEC are
  parameters: they are not in these articles.
* Deadlines "até 31 de dezembro de 2020" are read as inclusive (the last valid day is the date named). "Caduca a 31 de
  dezembro de 2020" (arts. 325, 325-A) is read the same way.
* The periods and fixed dates for an act (arts. 314, 315, 316 n.º 3, 320 c), 325-E n.º 1 and 325-G
  n.º 9) are consecutive days, by the Código Civil, art. 279, and an end on a Sunday or holiday
  passes to the next working day (`passaFim`, `fimDoPrazo`). The other reading for art. 314: working
  days, by the Código do Procedimento Administrativo, art. 87. The other fixed dates of acts (arts.
  320, 325-D and 329) are of 2020 and 2021, and none is a Sunday or holiday. The ends of the
  authorisations, of the benefits and of the mandate (arts. 325, 325-A, 356, 377 n.º 4 and 405) are
  durations, and do not pass.
* "Nos primeiros 90 dias de cada ano" (art. 320 c)) ends on the 90th day of the year, 30 March in a
  leap year and 31 March otherwise (`Art320.leap_year_deadline`), or on the working day to which
  that day passes, as in 2030 and 2036.
* Art. 318 n.º 4: the 4 500 hectares are read as the total burnt area of the fire; the 10 % is read per affected concelho
  (burnt area inside the concelho against its area). `Art318.limb4500_subsumed_for_small_concelho` shows that for a fire
  inside one concelho of at most 45 000 ha the 4 500 ha limb adds nothing to the 10 % limb.
* Art. 318 n.º 5: "iniciados no ano de 2020" qualifies only the digital-transition procurements.
* Art. 325-D: the monthly limit is IAS, or 1.5 IAS if some household member is in the situation of e) (n.º 2 read as
  applying whenever e) applies, even if another letter also applies). Mentions of DL 158/2002 art. 4 are not encoded.
* Art. 325-G: "cessação de atividade" is read as stoppage, reduction or suspension of work, or a drop of at least 40 % in
  the services usually provided (`servicesDropPct`). The months paid are those of July to December 2020 that are not
  before the month of the request (n.º 4 effect from the request, n.º 7 July to December). The contribution rate of the
  independent worker is a parameter; one third is paid during the support and the remainder (the part not rounded
  down) is the deferred part (n.º 9).
* Art. 325-G n.º 3: "em alternativa aos apoios extraordinários previstos nos artigos 26.º, 28.º-A e
  28.º-B" is read as admitting whoever has access to only one of those three, if it is worth less
  than 1 IAS; that support is then not received as well. The other reading, by n.º 1 ("que não
  tenham acesso […] aos apoios sociais criados no âmbito das medidas excecionais"): whoever has
  access to any of them is out, and n.º 3 only fixes which one is paid.
* Art. 333 n.º 1: "desde que afetas a utilização pessoal" is read as qualifying the heat pumps only,
  since the production units are already "para autoconsumo". The other reading: it qualifies both.
* Art. 329 n.º 2 to 4: the pairing «31 de março de 2020 ou 2021, por reunirem as respetivas
  condições em 2019 ou 2020, respetivamente» is read as 2020 with conditions in 2019, and 2021
  with conditions in 2020. Anyone outside the groups of n.º 2, or whose period is exhausted, is
  simply under the new wording (the text says nothing else).
* Art. 336: the amount consigned under n.º 3 b) and 4 b) ("50 % da receita consignada", by reference to mapa I) is an
  input. So is the amount of n.º 3 a) and 4 a): not all the IRC assessed for the previous year, only
  the points of it consigned to the fund.
* Art. 349: `none` means "the transitional rule gives no percentage" (before 2020, and after the last year listed). For
  NC 2711 the last listed year is 2023 at 40 %, and for solid fuels 2022 at 100 %; the text does not say what happens
  after. The exclusion of n.º 8 (no CO2 adicionamento in CELE installations) has no last year, and
  starts in 2020. The reading of n.º 4 "com exceção dos usados nas regiões autónomas" is that the
  exclusion attaches to electricity production only (cogeneration and town gas are not excluded).
* Art. 349 n.º 2: the CO2 price basis is `min(25 - p, 5)` EUR/t, with p the price from art. 92.º-A n.º 2 of the Código
  dos IEC; no floor at zero is stated, none is added.
* Art. 371: the 3 % retention is taken from the product of the additional, and the EUR 30 000 000 cap is applied to
  what is left (the text does not say in which order).
* Art. 377 n.º 2: a) and b) are two limits. The rates of the petroleum sectors may go down to zero
  under b); whether they also fit a) does not matter, since b) allows more.
* Art. 429: later budgets postponed the same start again (Lei 75-B/2020, art. 444, to 2022).
* Art. 358 n.º 2 a): the RMMG is applied per job: 20 % of the part of each job's cost above the RMMG, limited to the tax
  assessed (coleta).

## Findings
None. The statute is internally consistent as far as it is computable; the gaps noted above (arts. 349 and 336) are
points the text leaves open, not contradictions.

## Left out
Pure delegations, studies and organisational duties (e.g. art. 325-G n.º 15, art. 325-D n.º 5, art. 349 n.º 11 to 13),
cross-references, and the judgments named in the text ("urgência imperiosa", adequacy of funding) which are inputs.
-/

namespace Law.Acts.Lei_2_2020.P006
open Law
open Law.Prazos (addMonths calendario ccEnd passaFim)

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- Percentage of an amount, rounded down to the cent. -/
def pct (x : Cents) (p : Nat) : Cents := x * p / 100

/-! ## Art. 314 -/
namespace Art314

/-- Source: Lei 2/2020 [decreto] art. 314 (vigor 1900-01-01). Budget of EUR 100 000 for the pet identification campaign, available in 2020 only. -/
def budget (year : Nat) : Cents := if year = 2020 then 10000000 else 0

/-- Source: Lei 2/2020 [decreto] art. 314 (vigor 1900-01-01). The criteria and recipients must be regulated within 90 days of entry into force. -/
def regulationDeadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 90

/-- Source: Lei 2/2020 [decreto] art. 314 (vigor 1900-01-01). The regulation is in time when made no later than the deadline. -/
def regulatedInTime (entryIntoForce regulated : Date) : Bool := decide (regulated ≤ regulationDeadline entryIntoForce)

/-- From the entry into force (1 April 2020) the 90th day is a Tuesday. From 6 April it is a Sunday,
and passes to Monday. -/
example : regulationDeadline ⟨2020, 4, 1⟩ = ⟨2020, 6, 30⟩ ∧
    regulationDeadline ⟨2020, 4, 6⟩ = ⟨2020, 7, 6⟩ := by decide +kernel

end Art314

/-! ## Art. 315 -/
namespace Art315

/-- Source: Lei 2/2020 [decreto] art. 315 n.º 1 (vigor 1900-01-01). Certification of the accounts of year `y` is to be issued by 30 June of `y + 1`. -/
def certificationDeadline (accountsYear : Nat) : Date := passaFim ⟨accountsYear + 1, 6, 30⟩

/-- Source: Lei 2/2020 [decreto] art. 315 n.º 1 (vigor 1900-01-01). Whether the certificate was issued in time. -/
def certifiedInTime (accountsYear : Nat) (issued : Date) : Bool := decide (issued ≤ certificationDeadline accountsYear)

/-- Source: Lei 2/2020 [decreto] art. 315 n.º 2 (vigor 1900-01-01). Until the LEO is fully in force the organic laws' budget rules apply; the Tribunal issues its parecer by 30 June of the next year. -/
def parecerDeadline (accountsYear : Nat) : Date := passaFim ⟨accountsYear + 1, 6, 30⟩

/-- 30 June 2024 is a Sunday. -/
example : certificationDeadline 2023 = ⟨2024, 7, 1⟩ ∧ parecerDeadline 2023 = ⟨2024, 7, 1⟩ ∧
    certificationDeadline 2019 = ⟨2020, 6, 30⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 315 n.º 2 (vigor 1900-01-01). The organic-law regime of n.º 2 applies while the LEO is not fully in force. -/
def organicRegimeApplies (leoFullyInForce : Bool) : Bool := !leoFullyInForce

end Art315

/-! ## Art. 316 -/
namespace Art316

/-- Source: Lei 2/2020 [decreto] art. 316 n.º 1 (vigor 1900-01-01). For the 2019 accounts the exemption of art. 10 n.º 2 DL 192/2015 also covers serviços integrados. -/
def dispensed (accountsYear : Nat) (isServicoIntegrado baseExemption : Bool) : Bool :=
  baseExemption || (accountsYear == 2019 && isServicoIntegrado)

/-- Source: Lei 2/2020 [decreto] art. 316 n.º 2 (vigor 1900-01-01). The 2019 accounts of SNC-AP entities may follow the accounting regime of 2018. -/
def mayUse2018Regime (accountsYear : Nat) (subjectToSNCAP : Bool) : Bool := accountsYear == 2019 && subjectToSNCAP

/-- Source: Lei 2/2020 [decreto] art. 316 n.º 3 (vigor 1900-01-01). CGA may submit its accounts for 2019 in 2020, up to 31 May. -/
def cgaMaySubmit (exerciseYear : Nat) (submitted : Date) : Bool :=
  exerciseYear == 2019 && submitted.y == 2020 && decide (submitted ≤ passaFim ⟨2020, 5, 31⟩)

/-- 31 May 2020 is a Sunday: the accounts may still come on Monday. -/
example : [1, 2].map (fun d => cgaMaySubmit 2019 ⟨2020, 6, d⟩) = [true, false] := by decide +kernel

end Art316

/-! ## Art. 318 -/
namespace Art318

/-- A rural fire: total burnt area in hectares and, per affected concelho, (burnt area, concelho area) in hectares. -/
structure Fire where
  rural : Bool
  totalBurntHa : Nat
  concelhos : List (Nat × Nat)

/-- Source: Lei 2/2020 [decreto] art. 318 n.º 4 (vigor 2020-07-25). Large fire: rural, with at least 4 500 ha burnt or at least 10 % of the area of an affected concelho. -/
def largeFire (f : Fire) : Bool :=
  f.rural && (decide (4500 ≤ f.totalBurntHa) ||
    f.concelhos.any fun c => decide (0 < c.2 ∧ c.2 ≤ 10 * c.1))

/-- Source: Lei 2/2020 [decreto] art. 318 n.º 3 (vigor 2020-07-25). Large fires count as unforeseeable events, only as strictly necessary and out of imperative urgency. -/
def unforeseeable (f : Fire) (strictlyNecessary imperativeUrgency : Bool) : Bool :=
  largeFire f && strictlyNecessary && imperativeUrgency

/-- Procurement procedures named in n.º 5. -/
inductive Procurement
  | fireFightingGoodsOrServices
  | structuralPrevention
  | pngifrScope
  | internationalLogisticSupport
  /-- Lease or acquisition under the Plano de Ação para a Transição Digital, with the year the procedure started. -/
  | digitalTransition (startYear : Nat)
  | other

/-- Source: Lei 2/2020 [decreto] art. 318 n.º 5 (vigor 2020-07-25). Procurements exempt from the prior review of the Tribunal de Contas. -/
def exemptFromPriorReview : Procurement → Bool
  | .digitalTransition y => y == 2020
  | .other => false
  | _ => true

/-- Acts named in n.º 6. -/
inductive Excluded
  | decentralisationTransfer
  | interLocalAgreementExecution
  | competenceDelegationContract
  | other

/-- Source: Lei 2/2020 [decreto] art. 318 n.º 6 (vigor 2020-07-25). Acts outside the scope of prior review (letters a, b and c). -/
def excludedFromPriorReview : Excluded → Bool
  | .other => false
  | _ => true

/-- For a fire inside one concelho of at most 45 000 ha the 4 500 ha limb is implied by the 10 % limb. -/
theorem limb4500_subsumed_for_small_concelho (burnt area : Nat) (h : area ≤ 45000) (h4 : 4500 ≤ burnt) (hpos : 0 < area) :
    0 < area ∧ area ≤ 10 * burnt := by omega

/-- A rural fire of 4 500 ha is always large, whatever the concelhos. -/
theorem large_of_4500 (cs : List (Nat × Nat)) :
    largeFire ⟨true, 4500, cs⟩ = true := by simp [largeFire]

/-- The 10 % limb can make a fire large well below 4 500 ha. -/
example : largeFire ⟨true, 100, [(100, 1000)]⟩ = true := by decide

end Art318

/-! ## Art. 320 -/
namespace Art320

/-- Source: Lei 2/2020 [decreto] art. 320 (vigor 1900-01-01). The SAPA review is to be done in the first semester of 2020, that is by 30 June 2020. -/
def revisionDeadline : Date := ⟨2020, 6, 30⟩

/-- Source: Lei 2/2020 [decreto] art. 320 (vigor 1900-01-01). The revision is in time when concluded by the deadline. -/
def revisionInTime (concluded : Date) : Bool := decide (concluded ≤ revisionDeadline)

/-- Source: Lei 2/2020 [decreto] art. 320 b) (vigor 1900-01-01). Assistive products are delivered within a total of at most 45 days. -/
def deliveryWithinLimit (totalDays : Nat) : Bool := decide (totalDays ≤ 45)

/-- Source: Lei 2/2020 [decreto] art. 320 c) (vigor 1900-01-01). The despacho on amounts for prescribing entities is published in the first 90 days of each year. -/
def amountsDeadline (year : Nat) : Date := passaFim ((⟨year, 1, 1⟩ : Date).addDays 89)

/-- Source: Lei 2/2020 [decreto] art. 320 c) (vigor 1900-01-01). Whether the despacho was published in time. -/
def amountsPublishedInTime (year : Nat) (published : Date) : Bool := decide (published ≤ amountsDeadline year)

/-- The 90th day comes a day earlier in leap years. In 2020 and 2021 it is not a Sunday or holiday,
so it is the last day. -/
theorem leap_year_deadline :
    amountsDeadline 2020 = ⟨2020, 3, 30⟩ ∧ amountsDeadline 2021 = ⟨2021, 3, 31⟩ := by
  decide +kernel

/-- In 2030 and in 2036, a leap year, the 90th day is a Sunday. -/
example : amountsDeadline 2030 = ⟨2030, 4, 1⟩ ∧ amountsDeadline 2036 = ⟨2036, 3, 31⟩ := by
  decide +kernel

end Art320

/-! ## Arts. 325 and 325-A -/
namespace Art325

/-- Source: Lei 2/2020 [decreto] art. 325 n.º 3 (vigor 2020-07-25). The authorisation lapses on 31 December 2020. -/
def authorisationInForce (d : Date) : Bool := decide (d ≤ (⟨2020, 12, 31⟩ : Date))

/-- Source: Lei 2/2020 [decreto] art. 325 n.º 1 (vigor 2020-07-25). Concept of economic misdemeanour: unlawful, censurable act matching a type that breaches access or exercise rules for food or non-food activities and carries a coima. -/
def isEconomicMisdemeanour (unlawful censurable matchesLegalType breachesAccessOrExerciseRule inFoodOrNonFoodSector coimaProvided : Bool) : Bool :=
  unlawful && censurable && matchesLegalType && breachesAccessOrExerciseRule && inFoodOrNonFoodSector && coimaProvided

/-- Classification levels permitted by n.º 2 b). -/
inductive Grade | veryGrave | grave | light

/-- Authorities named by n.º 2 d). -/
inductive Authority | asae | other

/-- Source: Lei 2/2020 [decreto] art. 325 n.º 2 (vigor 2020-07-25). Default principal authority is ASAE unless a law provides otherwise (d); new coima ceilings must exceed the old ones (c). -/
def principalAuthority (otherLawProvides : Bool) : Authority := if otherLawProvides then .other else .asae

/-- Source: Lei 2/2020 [decreto] art. 325 n.º 2 (vigor 2020-07-25). Updating the maximum coima is allowed only upwards ("em montante superior ao fixado"). -/
def coimaCeilingUpdateAllowed (oldMax newMax : Cents) : Bool := decide (oldMax < newMax)

end Art325

namespace Art325A

/-- Source: Lei 2/2020 [decreto] art. 325-A n.º 3 (vigor 2020-07-25). The authorisation lapses on 31 December 2020. -/
def authorisationInForce (d : Date) : Bool := decide (d ≤ (⟨2020, 12, 31⟩ : Date))

/-- Source: Lei 2/2020 [decreto] art. 325-A n.º 2 (vigor 2020-07-25). The employer may reduce normal working time and pay only if in business crisis, defined by a drop in turnover (input). -/
def mayApplyReduction (crisisByTurnoverDrop : Bool) : Bool := crisisByTurnoverDrop

/-- Source: Lei 2/2020 [decreto] art. 325-A n.º 2 b) (vigor 2020-07-25). The reduction lasts one month, extendable monthly up to a maximum of five months. -/
def durationAllowed (months : Nat) : Bool := decide (1 ≤ months ∧ months ≤ 5)

/-- Source: Lei 2/2020 [decreto] art. 325-A n.º 2 e) (vigor 2020-07-25). An employer covered by the support may not distribute dividends in any form. -/
def mayDistributeDividends (coveredBySupport : Bool) : Bool := !coveredBySupport

end Art325A

/-! ## Art. 325-D -/
namespace Art325D

/-- Situation of one household member (letters a to e of n.º 1). -/
structure Situation where
  prophylacticIsolationIllnessOrCare : Bool
  workReducedOrContractSuspended : Bool
  unemployed : Bool
  iefpRegisteredSince : Date
  eligibleIndependentSupport : Bool
  tenantLeaseInForceAt20200331 : Bool
  leaseForOwnPermanentHome : Bool
  benefitingRentDeferral : Bool
  needsValueForDeferredRents : Bool

/-- Letter e): tenant with a lease "para habitação própria e permanente" in force on 31 March 2020,
under rent deferral, needing the value for the deferred rents.
Source: Lei 2/2020 [decreto] art. 325-D n.º 1 e) (vigor 2020-07-25). -/
def tenantCase (s : Situation) : Bool :=
  s.tenantLeaseInForceAt20200331 && s.leaseForOwnPermanentHome && s.benefitingRentDeferral &&
    s.needsValueForDeferredRents

/-- Source: Lei 2/2020 [decreto] art. 325-D n.º 1 (vigor 2020-07-25). One member is in one of the situations a) to e); c) requires IEFP registration since 12 March 2020 at the latest. -/
def situationHolds (s : Situation) : Bool :=
  s.prophylacticIsolationIllnessOrCare || s.workReducedOrContractSuspended ||
  (s.unemployed && decide (s.iefpRegisteredSince ≤ (⟨2020, 3, 12⟩ : Date))) ||
  s.eligibleIndependentSupport || tenantCase s

/-- Source: Lei 2/2020 [decreto] art. 325-D n.º 2 (vigor 2020-07-25). Monthly limit: IAS, or one and a half IAS if letter e) applies to a household member. -/
def monthlyLimit (ias : Cents) (members : List Situation) : Cents :=
  if members.any tenantCase then ias * 3 / 2 else ias

/-- Source: Lei 2/2020 [decreto] art. 325-D n.º 1 (vigor 2020-07-25). Redemption of a PPR, PPE or PPR/E is allowed up to 31 Dec 2020, if some household member is in a listed situation, up to the monthly limit. -/
def redemptionAllowed (ias : Cents) (members : List Situation) (requestDate : Date) (redeemedInMonth : Cents) : Bool :=
  decide (requestDate ≤ (⟨2020, 12, 31⟩ : Date)) && members.any situationHolds && decide (redeemedInMonth ≤ monthlyLimit ias members)

/-- Source: Lei 2/2020 [decreto] art. 325-D n.º 3 (vigor 2020-07-25). The amount redeemed is the participation units times the unit value on the date of the request. -/
def redeemedValue (units : Nat) (unitValueAtRequest : Cents) : Cents := units * unitValueAtRequest

/-- Source: Lei 2/2020 [decreto] art. 325-D n.º 4 (vigor 2020-07-25). Institutions must publicise the possibility by 31 December 2020. -/
def disclosureInTime (published : Date) : Bool := decide (published ≤ (⟨2020, 12, 31⟩ : Date))

/-- The tenant limit is never below the ordinary one and at most half an IAS above it. -/
theorem limit_bounds (ias : Cents) (h : 0 ≤ ias) (m : List Situation) :
    ias ≤ monthlyLimit ias m ∧ monthlyLimit ias m ≤ ias + ias / 2 := by
  unfold monthlyLimit; split <;> constructor <;> (simp only [Cents] at *; omega)

end Art325D

/-! ## Art. 325-E -/
namespace Art325E

/-- Source: Lei 2/2020 [decreto] art. 325-E n.º 1 (vigor 2020-07-25). Advance payment of the Pedido Único 2020 aids is to be made by 15 August 2020. -/
def advanceDeadline : Date := passaFim ⟨2020, 8, 15⟩

/-- Source: Lei 2/2020 [decreto] art. 325-E n.º 1 (vigor 2020-07-25). Whether an advance was paid in time. -/
def advancePaidInTime (paid : Date) : Bool := decide (paid ≤ advanceDeadline)

/-- 15 August 2020 is a holiday and a Saturday: the end passes to Monday. -/
example : advanceDeadline = ⟨2020, 8, 17⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 325-E n.º 2 (vigor 2020-07-25). Basis of the advance: the 2020 claim, or the 2019 history if applications cannot be processed in 2020. -/
def advanceBasis (canProcess2020 : Bool) (claim2020 history2019 : Cents) : Cents :=
  if canProcess2020 then claim2020 else history2019

/-- Source: Lei 2/2020 [decreto] art. 325-E n.º 3 (vigor 2020-07-25). Controls are not waived: once done, the difference to the final entitlement is settled (positive means more to pay out). -/
def settlement (advance finalEntitlement : Cents) : Cents := finalEntitlement - advance

end Art325E

/-! ## Art. 325-F -/
namespace Art325F

/-- Source: Lei 2/2020 [decreto] art. 325-F (vigor 2020-07-25). Sickness or prophylactic-isolation subsidy of 100 % of the reference remuneration, up to 28 days. -/
def subsidy (dailyReference : Cents) (days : Nat) : Cents := dailyReference * (min days 28 : Nat)

/-- Beyond 28 days the subsidy does not grow. -/
theorem capped (r : Cents) (d : Nat) (h : 28 ≤ d) : subsidy r d = r * 28 := by
  unfold subsidy; rw [Nat.min_eq_right h]; rfl

end Art325F

/-! ## Art. 325-G -/
namespace Art325G

/-- One worker's situation. -/
structure Worker where
  noOtherProtection : Bool
  /-- The monthly value of the support of art. 26, 28-A or 28-B of DL 10-A/2020, for whoever has
  access to that one and to no other protection. -/
  onlyReplaceableSupport : Option Cents
  stoppedReducedOrSuspended : Bool
  servicesDropPct : Nat
  incomeLossProved : Bool
  proofPossible : Bool
  honourDeclaration : Bool
  receivesOtherBenefit : Bool

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 3 (vigor 2020-07-25). This support replaces the art.
26, 28-A, 28-B supports of DL 10-A/2020 when their value is lower than 1 IAS. -/
def replacesOtherSupport (otherSupportValue ias : Cents) : Bool := decide (otherSupportValue < ias)

/-- Without other protection, or with only one of the supports that this one replaces.
Source: Lei 2/2020 [decreto] art. 325-G n.os 1 e 3 (vigor 2020-07-25). -/
def unprotected (ias : Cents) (w : Worker) : Bool :=
  w.noOtherProtection || w.onlyReplaceableSupport.any fun v => replacesOtherSupport v ias

/-- Eligible: unprotected, and activity stopped, reduced or suspended, or at least 40 % drop in
services. Source: Lei 2/2020 [decreto] art. 325-G n.os 1 a 3 (vigor 2020-07-25). -/
def eligible (ias : Cents) (w : Worker) : Bool :=
  unprotected ias w && (w.stoppedReducedOrSuspended || decide (40 ≤ w.servicesDropPct))

/-- Loss of income is proved; only if that is not possible, declared on honour.
Source: Lei 2/2020 [decreto] art. 325-G n.º 4 (vigor 2020-07-25). -/
def evidenceAccepted (w : Worker) : Bool :=
  w.incomeLossProved || (!w.proofPossible && w.honourDeclaration)

/-- Not cumulable with unemployment, cessation, reduction or suspension compensation benefits
(`receivesOtherBenefit`; the support that this one replaces is not received as well).
Source: Lei 2/2020 [decreto] art. 325-G n.º 13 (vigor 2020-07-25). -/
def entitled (ias : Cents) (w : Worker) : Bool :=
  eligible ias w && evidenceAccepted w && !w.receivesOtherBenefit

/-- With an IAS of EUR 438.81, a self-employed worker whose only support is that of art. 26 is in
with EUR 300 and out with EUR 438.81. -/
example : [30000, 43881].map (fun v => entitled 43881
    ⟨false, some v, true, 0, true, true, false, false⟩) = [true, false] := by decide

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 4 e 7 (vigor 2020-07-25). Months of 2020 paid: July to December, from the month of the request (effect from the request). -/
def paidMonths (request : Date) : List Nat :=
  ((List.range 6).map (· + 7)).filter fun m => decide (request.y < 2020 ∨ (request.y = 2020 ∧ request.m ≤ m))

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 7 (vigor 2020-07-25). Monthly value of 1 IAS, so the total is IAS times the months paid. -/
def totalSupport (ias : Cents) (request : Date) : Cents := ias * (paidMonths request).length

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 8 e 11 (vigor 2020-07-25). Integration of 30 months after the support, less the months with contributions in the 12 months before the grant. -/
def requiredIntegrationMonths (contributionMonthsInPrior12 : Nat) : Nat := 30 - contributionMonthsInPrior12

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 12 (vigor 2020-07-25). Integration is met by uninterrupted registration (employee, independent, or domestic service) for the required months. -/
def integrationMet (uninterruptedRegisteredMonths contributionMonthsInPrior12 : Nat) : Bool :=
  decide (requiredIntegrationMonths contributionMonthsInPrior12 ≤ uninterruptedRegisteredMonths)

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 9 (vigor 2020-07-25). Contribution during the support: one third of the contribution on the support value. `rate` in milli-percent. -/
def contributionDuring (ias : Cents) (rate : Rate) : Cents := (ias * rate / 100000) / 3

/-- The remainder of the contribution, paid after the support without default interest.
Source: Lei 2/2020 [decreto] art. 325-G n.º 9 (vigor 2020-07-25). -/
def contributionDeferred (ias : Cents) (rate : Rate) : Cents := ias * rate / 100000 - contributionDuring ias rate

/-- Last day to pay the remainder: 12 months from the end of the support.
Source: Lei 2/2020 [decreto] art. 325-G n.º 9 (vigor 2020-07-25). -/
def deferredDeadline (supportEnd : Date) : Date := passaFim (addMonths supportEnd 12)

/-- 31 October 2021 is a Sunday and the next day a holiday. -/
example : deferredDeadline ⟨2020, 10, 31⟩ = ⟨2021, 11, 2⟩ ∧
    deferredDeadline ⟨2020, 12, 31⟩ = ⟨2021, 12, 31⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 10 (vigor 2020-07-25). For the 30 months the contribution base is at least the value of the support. -/
def contributionBase (usualBase ias : Cents) : Cents := max usualBase ias

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 5 (vigor 2020-07-25). False declarations oblige repayment of the support. -/
def mustRepay (falseDeclaration : Bool) : Bool := falseDeclaration

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 6 (vigor 2020-07-25). Undeclared work revealed in the declaration is reported to the ACT. -/
def reportToACT (declarationIndicatesUndeclaredWork : Bool) : Bool := declarationIndicatesUndeclaredWork

/-- Payers named in n.º 14. -/
inductive Payer | socialSecurity | respectiveContributorySystem

/-- Source: Lei 2/2020 [decreto] art. 325-G n.º 14 (vigor 2020-07-25). Workers in another protection system are paid by it. -/
def payer (inSocialSecuritySystem : Bool) : Payer := if inSocialSecuritySystem then .socialSecurity else .respectiveContributorySystem

/-- At most six months are paid. -/
theorem paidMonths_le_six (r : Date) : (paidMonths r).length ≤ 6 := by
  unfold paidMonths
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-- A request up to July 2020 gets all six months. -/
example : (paidMonths ⟨2020, 6, 15⟩).length = 6 := by decide

/-- The integration period is between 18 and 30 months, whatever the contributions in the previous year. -/
theorem integration_bounds (c : Nat) (h : c ≤ 12) :
    18 ≤ requiredIntegrationMonths c ∧ requiredIntegrationMonths c ≤ 30 := by
  unfold requiredIntegrationMonths; omega

/-- The two parts of the contribution add up to the full contribution. -/
theorem contribution_split (ias : Cents) (rate : Rate) :
    contributionDuring ias rate + contributionDeferred ias rate = ias * rate / 100000 := by
  unfold contributionDeferred; simp only [Cents] at *; omega

/-- Exactly 1 IAS of another support keeps that other support (equality does not trigger the replacement). -/
theorem no_replacement_at_equality (ias : Cents) : replacesOtherSupport ias ias = false := by
  simp [replacesOtherSupport]

end Art325G

/-! ## Art. 329 -/
namespace Art329

/-- Source: Lei 2/2020 [decreto] art. 329 n.º 1 (vigor 1900-01-01). Art. 2.º-B IRS applies only if the first year of income after finishing a study cycle is 2020 or later. -/
def art2BApplies (firstIncomeYear : Nat) : Bool := decide (2020 ≤ firstIncomeYear)

/-- A taxpayer relevant for the non-habitual-resident transition. -/
structure Case where
  registeredAtEntry : Bool
  pendingAtEntry : Bool
  residentAtEntry : Bool
  requestDate : Date
  conditionsYear : Nat
  periodExhausted : Bool

/-- Source: Lei 2/2020 [decreto] art. 329 n.º 2 e 4 (vigor 1900-01-01). Resident who asks for registration by 31 March 2020 (conditions met in 2019) or 31 March 2021 (conditions met in 2020). -/
def requestedInTime (c : Case) : Bool :=
  (decide (c.requestDate ≤ (⟨2020, 3, 31⟩ : Date)) && c.conditionsYear == 2019) ||
  (decide (c.requestDate ≤ (⟨2021, 3, 31⟩ : Date)) && c.conditionsYear == 2020)

/-- Source: Lei 2/2020 [decreto] art. 329 n.º 2 (vigor 1900-01-01). Inside the group of n.º 2: already registered or pending, or resident requesting in time. -/
def inTransitionGroup (c : Case) : Bool :=
  c.registeredAtEntry || c.pendingAtEntry || (c.residentAtEntry && requestedInTime c)

/-- Which wording of arts. 22, 72 and 81 IRS applies. -/
inductive Regime | previous | introducedByLei2_2020

/-- Source: Lei 2/2020 [decreto] art. 329 n.º 2 a 5 (vigor 1900-01-01). The old wording continues while the period is not exhausted, unless the taxpayer opts for the new wording in the 2020 return. -/
def applicableRegime (c : Case) (optsForNew : Bool) (optionYear : Nat) : Regime :=
  if inTransitionGroup c && !c.periodExhausted then
    (if optsForNew && optionYear == 2020 then .introducedByLei2_2020 else .previous)
  else .introducedByLei2_2020

/-- Nobody whose period is exhausted keeps the old wording. -/
theorem exhausted_never_previous (c : Case) (o : Bool) (y : Nat) (h : c.periodExhausted = true) :
    applicableRegime c o y = .introducedByLei2_2020 := by
  simp [applicableRegime, h]

end Art329

/-! ## Art. 333 -/
namespace Art333

/-- A purchase for the environmental deduction. -/
structure Purchase where
  renewableSelfConsumptionUnit : Bool
  heatPumpClassAOrAbove : Bool
  personalUse : Bool
  invoiceFromProperlyClassifiedEntity : Bool
  amount : Cents

/-- Eligible: self-consumption unit, or heat pump of class A or above for personal use, with invoice
from an entity with the right activity code. The personal use is read as a condition of the heat
pumps only. Source: Lei 2/2020 [decreto] art. 333 n.os 1 e 2 (vigor 1900-01-01). -/
def eligible (p : Purchase) : Bool :=
  (p.renewableSelfConsumptionUnit || (p.heatPumpClassAOrAbove && p.personalUse)) && p.invoiceFromProperlyClassifiedEntity

/-- Source: Lei 2/2020 [decreto] art. 333 n.º 2 (vigor 1900-01-01). Deduction: a part (`sharePct`, set by the Government) of the eligible spending, with a global maximum of EUR 1 000 per taxpayer. -/
def deduction (sharePct : Nat) (ps : List Purchase) : Cents :=
  min (pct ((ps.filter eligible).foldl (fun a p => a + p.amount) 0) sharePct) 100000

/-- Source: Lei 2/2020 [decreto] art. 333 n.º 3 (vigor 1900-01-01). The authorisation lasts the budget year (2020). -/
def authorisationInForce (d : Date) : Bool := d.y == 2020

/-- The deduction never exceeds EUR 1 000. -/
theorem deduction_le (s : Nat) (ps : List Purchase) : deduction s ps ≤ 100000 := by
  unfold deduction; exact Int.min_le_right _ _

end Art333

/-! ## Art. 336 -/
namespace Art336

/-- Source: Lei 2/2020 [decreto] art. 336 n.º 1 e 2 (vigor 1900-01-01). Percentage points of the IRC rates consigned to the FEFSS (milli-percent): 1.5 pp in 2020, 2 pp from 2021. -/
def consignedPoints (year : Nat) : Rate := if year < 2020 then 0 else if year = 2020 then 1500 else 2000

/-- Transfer in year ≥ 2020: the consigned points of the IRC assessed for the previous year, less
what was already transferred that year, plus 50 % of the revenue consigned for the year itself.
Source: Lei 2/2020 [decreto] art. 336 n.os 3 a 5 (vigor 1900-01-01). -/
def transfer (year : Nat) (consignedAssessedPrevYear alreadyTransferred consignedRevenue : Cents) :
    Cents :=
  if year < 2020 then 0
  else (consignedAssessedPrevYear - alreadyTransferred) + consignedRevenue / 2

/-- The consigned share never decreases and never exceeds 2 percentage points. -/
theorem consignedPoints_mono_bounded (a b : Nat) (h : a ≤ b) :
    consignedPoints a ≤ consignedPoints b ∧ consignedPoints b ≤ 2000 := by
  unfold consignedPoints
  split <;> split <;> (try split) <;> (try split) <;> (simp only [Rate] at *; omega)

end Art336

/-! ## Art. 347 -/
namespace Art347

/-- Where a product was put into consumption. -/
inductive Region | mainland | madeira | azores

/-- Source: Lei 2/2020 [decreto] art. 347 n.º 2 (vigor 1900-01-01). Revenue of the soft-drink tax is consigned to the SNS or the regional health service of where the drinks are put into consumption. -/
def healthDestination : Region → String
  | .mainland => "SNS"
  | .madeira => "Serviço Regional de Saúde da Madeira"
  | .azores => "Serviço Regional de Saúde dos Açores"

/-- Source: Lei 2/2020 [decreto] art. 347 n.º 4 (vigor 1900-01-01). AT keeps 3 % of the tax product to cover collection costs. -/
def atRetention (taxProduct : Cents) : Cents := pct taxProduct 3

/-- Source: Lei 2/2020 [decreto] art. 347 n.º 1 (vigor 1900-01-01). Revenue reverts to the State budget, except regional taxes collected in the autonomous regions, which go to the region. -/
def revertsToStateBudget (collectedInAutonomousRegion : Bool) : Bool := !collectedInAutonomousRegion

/-- Source: Lei 2/2020 [decreto] art. 347 n.º 4 (vigor 1900-01-01). Amount consigned to health after the AT retention. -/
def consignedToHealth (taxProduct : Cents) : Cents := taxProduct - atRetention taxProduct

end Art347

/-! ## Art. 349 -/
namespace Art349

/-- Product groups of the article. -/
inductive Fuel
  | solid      -- NC 2701, 2702 and 2704
  | fuelOil    -- NC 2710 19 61 to 2710 19 69
  | gas2711    -- NC 2711

/-- How a product is used. -/
structure Use where
  electricity : Bool
  cogeneration : Bool
  cityGas : Bool
  mainActivity : Bool
  autonomousRegion : Bool
  cele : Bool
  renewable : Bool

/-- Source: Lei 2/2020 [decreto] art. 349 n.º 1, 4, 6 e 9 (vigor 1900-01-01). Whether use of a product falls in the transitional rule; renewables are outside n.º 4 to 7. -/
def inScope (f : Fuel) (u : Use) : Bool :=
  match f with
  | .solid => (u.electricity || u.cogeneration || u.cityGas) && u.mainActivity
  | .fuelOil => !u.renewable && ((u.electricity && !u.autonomousRegion) || u.cogeneration || u.cityGas)
  | .gas2711 => !u.renewable && u.electricity && !u.autonomousRegion

/-- Source: Lei 2/2020 [decreto] art. 349 n.º 1, 3, 4, 5, 6 e 7 (vigor 1900-01-01). Percentage of the ISP rate (and, before the CELE exclusion, of the CO2 rate) by year; `none` when the text gives none. -/
def percentage : Fuel → Nat → Option Nat
  | .solid, 2020 => some 50
  | .solid, 2021 => some 75
  | .solid, 2022 => some 100
  | .fuelOil, 2020 => some 25
  | .fuelOil, 2021 => some 50
  | .fuelOil, 2022 => some 75
  | .fuelOil, 2023 => some 100
  | .gas2711, 2020 => some 10
  | .gas2711, 2021 => some 20
  | .gas2711, 2022 => some 30
  | .gas2711, 2023 => some 40
  | _, _ => none

/-- Source: Lei 2/2020 [decreto] art. 349 n.º 1 e 4 a 7 (vigor 1900-01-01). Percentage of the ISP rate that applies, if the use is in scope. -/
def ispPercent (f : Fuel) (u : Use) (year : Nat) : Option Nat := if inScope f u then percentage f year else none

/-- Percentage of the CO2 adicionamento: for the products of n.os 4 and 6 in CELE installations it
is not charged at all, from 2020. Source: Lei 2/2020 [decreto] art. 349 n.º 8 (vigor 1900-01-01). -/
def co2Percent (f : Fuel) (u : Use) (year : Nat) : Option Nat :=
  if inScope f u then
    (match f with
     | .solid => percentage f year
     | _ => if u.cele && decide (2020 ≤ year) then some 0 else percentage f year)
  else none

/-- Fuel oil for electricity in a CELE installation: nothing is said before 2020. -/
example : [2019, 2020, 2024].map
    (co2Percent .fuelOil ⟨true, false, false, true, false, true, false⟩) =
    [none, some 0, some 0] := by decide

/-- Source: Lei 2/2020 [decreto] art. 349 n.º 2 (vigor 1900-01-01). CO2 price basis (cents per tonne): reference EUR 25 minus the art. 92.º-A n.º 2 price, at most EUR 5. -/
def co2PriceBasis (art92APrice : Cents) : Cents := min (2500 - art92APrice) 500

/-- Source: Lei 2/2020 [decreto] art. 349 n.º 10 (vigor 1900-01-01). Revenue split: half to the electricity-system fund, half to the Fundo Ambiental. -/
def revenueSplit (revenue : Cents) : Cents × Cents := (revenue / 2, revenue - revenue / 2)

/-- Percentage as a number. -/
def pc (f : Fuel) (y : Nat) : Nat := (percentage f y).getD 0

/-- Each product's percentage never falls from year to year while the table lasts. -/
theorem monotone_while_listed :
    (∀ y ∈ [2020, 2021], pc .solid y ≤ pc .solid (y + 1)) ∧
    (∀ y ∈ [2020, 2021, 2022], pc .fuelOil y ≤ pc .fuelOil (y + 1)) ∧
    (∀ y ∈ [2020, 2021, 2022], pc .gas2711 y ≤ pc .gas2711 (y + 1)) := by decide

/-- In 2020 to 2022 the relief is deepest for NC 2711, then fuel oil, then solid fuels. -/
theorem ordering_by_product :
    ∀ y ∈ [2020, 2021, 2022], pc .gas2711 y ≤ pc .fuelOil y ∧ pc .fuelOil y ≤ pc .solid y := by decide

/-- The CO2 price basis never exceeds EUR 5/t. -/
theorem co2PriceBasis_le (p : Cents) : co2PriceBasis p ≤ 500 := Int.min_le_right _ _

/-- No transition percentage is given for NC 2711 after 2023: the last listed step is 40 %. -/
example : percentage .gas2711 2023 = some 40 ∧ percentage .gas2711 2024 = none := by decide

end Art349

/-! ## Art. 356 -/
namespace Art356

/-- Source: Lei 2/2020 [decreto] art. 356 n.º 1 (vigor 1900-01-01). EBF provisions extended until 31 December 2020 (articles, with "51 b)" for the alínea b) of art. 51). -/
def extended : List String :=
  ["20", "28", "29", "30", "31", "52", "53", "54", "59", "59-A", "59-B", "59-C", "62-B", "63", "64", "51 b)"]

/-- Source: Lei 2/2020 [decreto] art. 356 n.º 1 (vigor 1900-01-01). A listed benefit is in force on `d` if `d` is not after 31 Dec 2020 (it was in force until its original expiry before). -/
def extendedInForce (article : String) (d : Date) : Bool :=
  extended.contains article && decide (d ≤ (⟨2020, 12, 31⟩ : Date))

end Art356

/-! ## Art. 358 -/
namespace Art358

/-- Source: Lei 2/2020 [decreto] art. 358 n.º 2 a) (vigor 1900-01-01). Interior-jobs deduction: 20 % of each job's cost above the RMMG, limited to the tax assessed in the period. -/
def interiorJobsDeduction (rmmg coleta : Cents) (jobCosts : List Cents) : Cents :=
  min (pct (jobCosts.foldl (fun a c => a + max 0 (c - rmmg)) 0) 20) coleta

/-- Source: Lei 2/2020 [decreto] art. 358 n.º 5 b) (vigor 1900-01-01). PPF deduction: 30 % of the money invested in the year, at most EUR 450 per taxpayer. -/
def ppfDeduction (invested : Cents) : Cents := min (pct invested 30) 45000

/-- Source: Lei 2/2020 [decreto] art. 358 n.º 3 (vigor 1900-01-01). The interior-jobs regime is put
in place only after EU approval of the regional aid scheme. -/
def interiorRegimeMayStart (euApproved : Bool) : Bool := euApproved

/-- Source: Lei 2/2020 [decreto] art. 358 n.º 7 (vigor 1900-01-01). The authorisations last the budget year (2020). -/
def authorisationInForce (d : Date) : Bool := d.y == 2020

/-- Source: Lei 2/2020 [decreto] art. 358 n.º 5 a) (vigor 1900-01-01). PPF interest is exempt from IRS. -/
def ppfInterestTaxable : Bool := false

/-- The PPF deduction is capped at EUR 450. -/
theorem ppf_le (x : Cents) : ppfDeduction x ≤ 45000 := Int.min_le_right _ _

/-- The cap is reached from EUR 1 500 invested: more money brings no more deduction. -/
theorem ppf_saturates (x : Cents) (h : 150000 ≤ x) : ppfDeduction x = 45000 := by
  unfold ppfDeduction pct; simp only [Cents] at *; omega

end Art358

/-! ## Art. 362 -/
namespace Art362

/-- Source: Lei 2/2020 [decreto] art. 362 n.º 2 a), b) e 3 (vigor 1900-01-01). New DLRR relevant application: acquisition of a company with a substantially identical main object, holding the majority of voting capital, with a concentration operation within three years, after EU approval. -/
def acquisitionRelevant (similarObject : Bool) (votesHeld totalVotes : Nat) (yearsToConcentration : Option Nat) (euApproved : Bool) : Bool :=
  similarObject && decide (totalVotes < 2 * votesHeld) &&
  (match yearsToConcentration with | some y => decide (y ≤ 3) | none => false) && euApproved

/-- The authorisation to the Government lasts the budget year (2020).
Source: Lei 2/2020 [decreto] art. 362 n.º 4 (vigor 1900-01-01). -/
def authorisationInForce (d : Date) : Bool := d.y == 2020

/-- Small mid caps get the DLRR on the same terms as the entities of art. 28 CFI (classification is
an input). `enacted` is the date on which the Government used the authorisation: the budget year
limits that date, and not the benefit.
Source: Lei 2/2020 [decreto] art. 362 n.os 2 c), 3 e 4 (vigor 1900-01-01). -/
def smallMidCapGetsDLRR (isSmallMidCap euApproved : Bool) (enacted : Date) : Bool :=
  isSmallMidCap && euApproved && authorisationInForce enacted

/-- Exactly half the votes is not a majority. -/
example : acquisitionRelevant true 50 100 (some 2) true = false := by decide

end Art362

/-! ## Art. 371 -/
namespace Art371

/-- Fuels of the additional. -/
inductive Fuel | gasoline | roadDiesel | colouredMarkedDiesel

/-- Source: Lei 2/2020 [decreto] art. 371 n.º 1 (vigor 1900-01-01). Additional per litre in ten-thousandths of a euro: EUR 0.007 for gasoline, EUR 0.0035 for road and coloured-and-marked diesel. -/
def additionalPerLitre : Fuel → Nat
  | .gasoline => 70
  | _ => 35

/-- The unit rate of art. 92 n.º 1 CIEC, of which the additional is part ("integra os valores das
taxas unitárias"): `baseRate` is the rest of that rate, without the additional.
Source: Lei 2/2020 [decreto] art. 371 n.º 2 (vigor 1900-01-01). -/
def unitRate (baseRate : Nat) (f : Fuel) : Nat := baseRate + additionalPerLitre f

/-- Source: Lei 2/2020 [decreto] art. 371 n.º 3 (vigor 1900-01-01). AT retains 3 % of the additional's product as its own revenue. -/
def atRetention (product : Cents) : Cents := pct product 3

/-- Source: Lei 2/2020 [decreto] art. 371 n.º 1 (vigor 1900-01-01). Amount consigned to the fund: the product net of the retention, up to EUR 30 000 000 a year. -/
def consignedToFund (product : Cents) : Cents := min (product - atRetention product) 3000000000

/-- The fund never receives more than EUR 30 000 000. -/
theorem fund_le (p : Cents) : consignedToFund p ≤ 3000000000 := Int.min_le_right _ _

/-- Retention plus consignment never exceed the product (for non-negative products). -/
theorem no_overallocation (p : Cents) (h : 0 ≤ p) : atRetention p + consignedToFund p ≤ p := by
  unfold consignedToFund atRetention pct; simp only [Cents] at *; omega

end Art371

/-! ## Art. 377 -/
namespace Art377

/-- Source: Lei 2/2020 [decreto] art. 377 n.º 4 (vigor 1900-01-01). The authorisation lasts 90 days from its start. -/
def authorisationEnd (start : Date) : Date := start.addDays 90

/-- Source: Lei 2/2020 [decreto] art. 377 n.º 4 (vigor 1900-01-01). Whether the authorisation is still in force. -/
def inForce (start d : Date) : Bool := decide (d ≤ authorisationEnd start)

/-- A rate reduction is within the authorisation if it is not an increase, it does not exceed the
tariff-debt reduction (milli-percent), and ERSE and DGEG were heard.
Source: Lei 2/2020 [decreto] art. 377 n.os 2 a) e 3 (vigor 1900-01-01). -/
def rateReductionAllowed (oldRate newRate : Nat) (debtReductionMilliPct : Nat)
    (erseAndDgegHeard : Bool) : Bool :=
  erseAndDgegHeard && decide (newRate ≤ oldRate) &&
    decide (newRate * 100000 ≥ oldRate * (100000 - debtReductionMilliPct))

/-- The rates of the petroleum sectors (art. 2 f) to i) of the levy) may go down to zero, given the
need to finance the policies of the sector (`financingNeedAllows`) and other measures that replace
the revenue. Source: Lei 2/2020 [decreto] art. 377 n.os 2 b) e 3 (vigor 1900-01-01). -/
def petroleumRateReductionAllowed (oldRate newRate : Nat)
    (financingNeedAllows substituteMeasures erseAndDgegHeard : Bool) : Bool :=
  erseAndDgegHeard && financingNeedAllows && substituteMeasures && decide (newRate ≤ oldRate)

/-- With a tariff debt 5 % lower, a rate of 0.85 % may go down to 0.81 %, but not to zero nor up to
0.90 %. In the petroleum sectors it may go down to zero. -/
example : [810, 0, 900].map (fun r => rateReductionAllowed 850 r 5000 true) =
      [true, false, false] ∧
    [0, 900].map (fun r => petroleumRateReductionAllowed 850 r true true true) =
      [true, false] := by decide

/-- Source: Lei 2/2020 [decreto] art. 377 n.º 2 d) (vigor 1900-01-01). Exemption for renewable electricity from urban waste produced by the waste-management entities. -/
def exemptFromLevy (renewableFromUrbanWaste byWasteManagementEntity : Bool) : Bool :=
  renewableFromUrbanWaste && byWasteManagementEntity

end Art377

/-! ## Art. 384 -/
namespace Art384

/-- Source: Lei 2/2020 [decreto] art. 384 n.º 1 (vigor 1900-01-01). Donations to the JMJ-Lisboa 2022 foundation count as cost for IRC and IRS category B at 140 %. -/
def costRecognised (donation : Cents) : Cents := pct donation 140

/-- Source: Lei 2/2020 [decreto] art. 384 n.º 2 (vigor 1900-01-01). Resident individuals deduct 30 % of donations from IRS tax, if not already counted as cost. -/
def irsDeduction (donation : Cents) (residentIndividual countedAsCost : Bool) : Cents :=
  if residentIndividual && !countedAsCost then pct donation 30 else 0

/-- Source: Lei 2/2020 [decreto] art. 384 n.º 3 (vigor 1900-01-01). No prior recognition is needed. -/
def needsPriorRecognition : Bool := false

/-- Source: Lei 2/2020 [decreto] art. 384 n.º 5 (vigor 1900-01-01). The regime lasts until the event ends. -/
def regimeInForce (d eventEnd : Date) : Bool := decide (d ≤ eventEnd)

/-- A donation counted as cost gets no deduction as well. -/
theorem no_double_benefit (x : Cents) (r : Bool) : irsDeduction x r true = 0 := by
  simp [irsDeduction]

end Art384

/-! ## Art. 405 -/
namespace Art405

/-- Art. 12 n.º 3 of Lei 50/2012 as reworded: mandate of three years (end date for a mandate
beginning on `start`). Source: Lei 2/2020 [decreto] art. 405 (vigor 1900-01-01). -/
def mandateEnd (start : Date) : Date := addMonths start 36

/-- A mandate that begins on 29 February ends on the last day of that month. -/
example : mandateEnd ⟨2024, 2, 29⟩ = ⟨2027, 2, 28⟩ := by decide

/-- Source: Lei 2/2020 [decreto] art. 405 (vigor 1900-01-01). Art. 12 n.º 2 of Lei 50/2012 as reworded: members are named by the câmara municipal and may be dismissed at any time. -/
def mayDismiss (namedByCamara : Bool) : Bool := namedByCamara

end Art405

/-! ## Art. 429 -/
namespace Art429

/-- First day of the effects of art. 13 n.º 2 of DL 137/2014. Its art. 86 says "produz efeitos a
partir de 1 de janeiro de 2016", and that start is postponed to 1 January 2021.
Source: Lei 2/2020 [decreto] art. 429 (vigor 1900-01-01).
Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). -/
def effectsFrom : Date := ⟨2021, 1, 1⟩

/-- Art. 13 n.º 2 of DL 137/2014 produces effects on `d`.
Source: Lei 2/2020 [decreto] art. 429 (vigor 1900-01-01). -/
def art13n2Effective (d : Date) : Bool := decide (effectsFrom ≤ d)

example : [⟨2020, 6, 1⟩, ⟨2020, 12, 31⟩, ⟨2021, 1, 1⟩, ⟨2021, 6, 1⟩].map art13n2Effective =
    [false, false, true, true] := by decide

end Art429

end Law.Acts.Lei_2_2020.P006
