import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 56/2018 (Regime Geral dos Organismos de Investimento Coletivo), anexo II, part 5:
# feeder UCITS, OII asset rules, OIAnF, leverage supervision, control of unlisted companies

## Articles formalized
arts. 181, 184, 191, 192, 193, 194, 195, 202 (UCITS master/feeder, notification for marketing abroad);
arts. 205 to 208, 211, 212, 214, 215, 218 (assets and limits of real-estate OII, OIAVM, OIAnF);
arts. 223, 224, 225 (leverage supervision, scope and notification duties on control of unlisted companies).
All vigor dates are 1900-01-01 in the DB.

## Modelling choices and readings
* Money is `Cents`. Percentages of the total asset are tested by cross-multiplication (`atMostPct`, `atLeastPct`,
  `atLeastFrac`), so nothing is rounded.
* Months. "dois meses", "três meses", "um mês" are calendar months; `addMonths` keeps the day of the month and, when
  it does not exist in the target month, uses the last day of that month (a reading: the statute does not say).
  "dias" are counted as calendar days (`Date.addDays`) except art. 225 n.º 3, which says "dias úteis" and therefore takes
  the business-day calendar as an input (`isBusinessDay`). A period "a contar de" an event starts the day after it.
* Facts left to judgment (significant changes considered by the CMVM, adequacy of internal rules, "motivo", the art. 177
  limit that is outside this batch, art. 21 adaptations) are `Bool` or `Nat` inputs.
* Art. 191 n.º 2 and art. 193 n.º 4: when the master gave notice with more than 5 (resp. 4) months of lead before the
  effective date, the feeder "pode remeter" up to three months before that date. This is read as the deadline then being
  `effect - 3 months` instead of `info + 2 (resp. 1) months`. "Antecedência superior a cinco meses" is read as
  `info < effect - 5 months`, counted back from the effective date (`subMonths`).
* Art. 211 n.º 5: the limits a), b), d), e), f) are tested on the average of the last six month-end values and only from
  the third year of activity. The average is taken item by item (sum of six snapshots, compared with the sum of six totals),
  not as an average of six ratios; the two can differ and the text does not say which is meant.
* Art. 212 n.º 1: the "adaptações" replace the limits of art. 211 n.º 1 c), e), h) (single asset 20 % -> 25 %, related
  counterparties 20 % -> 25 %, debt 25 % -> 33 %) and add a construction cap; "alínea e) do n.º 1 do artigo anterior"
  in 212 n.º 1 c) is read as the related-counterparty class of 211 n.º 1 e) i) and ii). Art. 212 n.º 2: after a capital increase
  the minimum of 211 n.º 1 a) applies only from one year after it.
* Art. 214 n.º 1 a): the relaxation allows non-EU/non-OECD properties up to 10 % of total assets; the 25 % cap of art. 211
  n.º 1 g) on all properties outside the Union is read as still applying.
* Art. 223 n.º 11 exempts credit institutions from "os números anteriores"; this is read as exempting them also from the
  duties of n.ºs 4 and 5, and from the notification of n.º 9.
* Art. 224 n.º 3: "sem prejuízo do disposto nos números anteriores" is read as keeping the exclusions of n.º 2 (SMEs and
  real-estate special purpose vehicles) also for the threshold duty on non-control stakes.
* Art. 225 n.º 1: "atinja ou ultrapasse ou desça abaixo": a threshold `t` is reported when the new share is at least `t`
  and the old one below it, or the old one at least `t` and the new one below it.

## Findings
None. Art. 224 n.º 5 (control only above 50 %) and art. 225 n.º 1 (50 % is a notification threshold) are consistent:
exactly 50 % is reported under n.º 1 but is not control (`control_needs_more_than_half`).

## Left out
Content lists that are pure documentation of text (art. 184 n.º 1 b) to g) are Bool checklist fields only), arts. 181 n.º 1
document content, art. 205 n.º 4 and art. 211 n.º 7 (CMVM regulatory power), art. 223 n.ºs 1 to 3, 6 to 8 and 10 (information
flows between authorities), art. 225 n.ºs 5 to 7 beyond the checklist, art. 202 n.º 5 (CMVM verification: a judgment of
conformity, an input), and the art. 21 and art. 177 cross-references.
-/

namespace Law.Acts.DL_56_2018.P005

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- `x` is at most `p` percent of `total`. -/
def atMostPct (x total : Cents) (p : Nat) : Bool := decide (x * 100 ≤ (p : Int) * total)
/-- `x` is at least `p` percent of `total`. -/
def atLeastPct (x total : Cents) (p : Nat) : Bool := decide ((p : Int) * total ≤ x * 100)
/-- `x` is at least `n/d` of `total`. -/
def atLeastFrac (x total : Cents) (n d : Nat) : Bool := decide ((n : Int) * total ≤ x * (d : Int))
/-- `x` is at most `n/d` of `total`. -/
def atMostFrac (x total : Cents) (n d : Nat) : Bool := decide (x * (d : Int) ≤ (n : Int) * total)

/-- Calendar months later, same day or the last day of the month when it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Calendar months earlier, same day or the last day of the month when it does not exist. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) - k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def Date.max' (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 181 -/

/-- The kinds of outcome for a feeder when its master is liquidated, merged or split. -/
inductive Outcome
  | staysFeederOfSuccessor      -- art. 181 n.º 9 a)
  | investsInOtherMaster        -- art. 181 n.º 7 a) / n.º 9 b)
  | convertsToOtherType         -- art. 181 n.º 7 b) / n.º 9 c)
  | liquidated
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 2 (vigor 1900-01-01). Until the master-feeder contract is in force the feeder may not hold units of the master above the art. 177 n.º 1 limit (a parameter, in percent of the feeder's net assets). -/
def feederInvestmentWithinLimit (contractInForce : Bool) (invested nav : Cents) (limitPct : Nat) : Bool :=
  contractInForce || atMostPct invested nav limitPct

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 1 (vigor 1900-01-01). The master provides the feeder, on the basis of the contract (art. 180 n.º 3 b), all documents and information the feeder needs. -/
def masterDutyOfInformationMet (masterProvidesAllDocsAndInfo : Bool) : Bool := masterProvidesAllDocsAndInfo

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 4 (vigor 1900-01-01). The master-feeder relationship is covered when there is a contract, or, if both have the same management entity, internal conduct rules that guarantee compliance. -/
def relationshipCovered (hasContract sameManager internalRulesGuaranteeCompliance : Bool) : Bool :=
  hasContract || (sameManager && internalRulesGuaranteeCompliance)

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 3 (vigor 1900-01-01). The contract is made available to all participants, on request and free of charge. -/
def contractAccessOk (toAllParticipants onRequest freeOfCharge : Bool) : Bool :=
  toAllParticipants && onRequest && freeOfCharge

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 5 (vigor 1900-01-01). Master and feeder take adequate measures to coordinate the date of calculation and publication of the unit value (to avoid arbitrage): modelled as the two being the same date, a reading of "coordenar". -/
def navCoordinated (masterCalcDate feederCalcDate masterPubDate feederPubDate : Date) : Bool :=
  decide (masterCalcDate = feederCalcDate) && decide (masterPubDate = feederPubDate)

/-- A suspension: of redemption or of subscription, over a period of dates (inclusive). -/
inductive Op | redemption | subscription deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 6 (vigor 1900-01-01). If the master provisionally suspends redemption or subscription (on its own initiative or at its authority's request), each feeder has the right to suspend the same operation during the same period; read as: the feeder's suspension is covered when it is of the same operation and lies within the master's period. -/
def feederMaySuspend (masterSuspends : Option (Op × Date × Date)) (op : Op) (from_ to_ : Date) : Bool :=
  match masterSuspends with
  | none => false
  | some (mop, mf, mt) => decide (mop = op) && decide (mf ≤ from_) && decide (to_ ≤ mt)

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 7 a) (vigor 1900-01-01). Minimum share of the feeder's net asset value in units of a master (85 %). -/
def feederMinimumPct : Nat := 85

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 7 (vigor 1900-01-01). On liquidation of the master, an outcome other than liquidation of the Portuguese feeder is allowed only with the CMVM authorization of a) (at least 85 % in another master) or b) (conversion). -/
def allowedOnMasterLiquidation (authA authB : Bool) : Outcome → Bool
  | .liquidated => true
  | .investsInOtherMaster => authA
  | .convertsToOtherType => authB
  | .staysFeederOfSuccessor => false

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 9 (vigor 1900-01-01). On merger or split of the master, the Portuguese feeder is liquidated unless the CMVM authorizes a) staying a feeder, b) at least 85 % in another master, or c) conversion. -/
def allowedOnMasterMergerOrSplit (authA authB authC : Bool) : Outcome → Bool
  | .liquidated => true
  | .staysFeederOfSuccessor => authA
  | .investsInOtherMaster => authB
  | .convertsToOtherType => authC

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 7 e n.º 9 (vigor 1900-01-01). The effective outcome: the preferred one if allowed, otherwise liquidation. -/
def effectiveOutcome (allowed : Outcome → Bool) (preferred : Outcome) : Outcome :=
  if allowed preferred then preferred else .liquidated

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 7 a) e n.º 9 b) (vigor 1900-01-01). The "other master" investment condition: at least 85 % of the net asset value in units of that other master. -/
def otherMasterInvestmentOk (inOtherMaster nav : Cents) : Bool := atLeastPct inOtherMaster nav feederMinimumPct

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 8 (vigor 1900-01-01). Earliest date the master may be liquidated: three months after it has informed all participants and the CMVM (the later of the two). -/
def earliestMasterLiquidation (informedParticipants informedCmvm : Date) : Date :=
  addMonths (Date.max' informedParticipants informedCmvm) 3

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 10 (vigor 1900-01-01). A merger or split of the master takes effect only if all participants and the CMVM were given the art. 36 information (or equivalent) at least 60 days before the proposed effective date. -/
def masterMergerOrSplitEffective (informedParticipants informedCmvm effective : Date) (infoIsArt36OrEquivalent : Bool) : Bool :=
  infoIsArt36OrEquivalent && decide (Date.addDays informedParticipants 60 ≤ effective)
    && decide (Date.addDays informedCmvm 60 ≤ effective)

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 11 (vigor 1900-01-01). The master must authorize its feeders to redeem all their units before the merger or split takes effect, except where the feeder stays a feeder (n.º 9 a)). -/
def masterMustAllowFullRedemption (outcome : Outcome) : Bool := decide (outcome ≠ .staysFeederOfSuccessor)

/-- Source: DL 56/2018 [anexo2] art. 181 n.º 12 (vigor 1900-01-01). The CMVM decides the requests of n.ºs 7 and 9 within 15 days (read as counted from the request). -/
def cmvmDecisionDeadline181 (request : Date) : Date := Date.addDays request 15

/-! ## Art. 184 -/

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 1 a) (vigor 1900-01-01). The feeder invests permanently 85 % or more of its net asset value in units of the master. -/
def feederHoldsRequiredShare (inMaster nav : Cents) : Bool := atLeastPct inMaster nav feederMinimumPct

/-- The extra items of the feeder's prospectus (art. 184 n.º 1 a) to g)). -/
structure FeederProspectus where
  statementFeederOf85Pct : Bool
  objectivePolicyRiskAndPerformanceDivergence : Bool
  descriptionOfMaster : Bool
  summaryOfContractOrInternalRules : Bool
  howToGetMoreInfoOnMasterAndContract : Bool
  feesRetrocessionsAndTotalCharges : Bool
  taxConsequences : Bool

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 1 (vigor 1900-01-01). The feeder's prospectus has the scheme A information plus items a) to g). -/
def FeederProspectus.complete (schemeA : Bool) (p : FeederProspectus) : Bool :=
  schemeA && p.statementFeederOf85Pct && p.objectivePolicyRiskAndPerformanceDivergence && p.descriptionOfMaster
    && p.summaryOfContractOrInternalRules && p.howToGetMoreInfoOnMasterAndContract
    && p.feesRetrocessionsAndTotalCharges && p.taxConsequences

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 2 e n.º 3 (vigor 1900-01-01). Feeder's annual accounts include scheme B plus a statement of total charges of feeder and master; annual and half-yearly reports say how the master's can be obtained. -/
def feederReportsOk (schemeB totalChargesStatement annualSaysHowToObtain halfYearlySaysHowToObtain : Bool) : Bool :=
  schemeB && totalChargesStatement && annualSaysHowToObtain && halfYearlySaysHowToObtain

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 4 (vigor 1900-01-01). A Portuguese-authorized feeder sends the CMVM the master's prospectus (and amendments), key investor document (and amendments), and annual and half-yearly reports. -/
def feederFilingsToCmvmOk (prospectusAndAmendments kiidAndAmendments annualReport halfYearlyReport : Bool) : Bool :=
  prospectusAndAmendments && kiidAndAmendments && annualReport && halfYearlyReport

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 5 (vigor 1900-01-01). Every advertisement of the feeder names the master in which it permanently invests 85 % or more. -/
def advertisementOk (namesMaster : Bool) : Bool := namesMaster

/-- Source: DL 56/2018 [anexo2] art. 184 n.º 6 (vigor 1900-01-01). On an investor's request the feeder gives, free of charge, a paper copy of the master's prospectus and annual and half-yearly reports. -/
def paperCopyDutyMet (requested : Bool) (delivered freeOfCharge : Bool) : Bool := !requested || (delivered && freeOfCharge)

/-! ## Arts. 191 and 193: the feeder's filing deadlines -/

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. Deadline for the
feeder's manager to file with the CMVM after the master's manager informed it. When the information
came more than `leadMonths` before the effective date, the feeder may file until `relaxMonths`
before that date; otherwise, `baseMonths` after the information. -/
def filingDeadline (info effect : Date) (baseMonths leadMonths relaxMonths : Nat) : Date :=
  if info < subMonths effect leadMonths then subMonths effect relaxMonths
  else addMonths info baseMonths

/-- Information on 29 February for 30 July is given exactly five months before, not more. -/
example : filingDeadline ⟨2024, 2, 29⟩ ⟨2024, 7, 30⟩ 2 5 3 = ⟨2024, 4, 29⟩ := by decide

/-- Source: DL 56/2018 [anexo2] art. 191 n.º 1 e n.º 2 (vigor 1900-01-01). Deadline for the feeder's manager to send the CMVM the art. 191 n.º 1 elements after being informed of the master's liquidation decision: two months from the information, or, if the information came more than five months before the liquidation takes effect, three months before that date. -/
def liquidationFilingDeadline (info effect : Date) : Date := filingDeadline info effect 2 5 3

/-- What the feeder's manager sends (art. 191 n.º 1): one of three intentions. -/
inductive LiquidationIntent
  | investInOtherMaster | convert | liquidate
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 191 n.º 1 (vigor 1900-01-01). Elements the feeder's manager must send, by intention: a) authorization request, request for amendment of the constitutive documents, and the art. 180 documents; b) request for amendment of the documents; c) a communication of the intention. The result is the count of required items. -/
def liquidationFilingItems : LiquidationIntent → Nat
  | .investInOtherMaster => 3
  | .convert => 1
  | .liquidate => 1

/-- Source: DL 56/2018 [anexo2] art. 191 n.º 1 (vigor 1900-01-01). The filing is in time when it is sent by the deadline. -/
def liquidationFilingInTime (info effect filed : Date) : Bool := decide (filed ≤ liquidationFilingDeadline info effect)

/-- Source: DL 56/2018 [anexo2] art. 191 n.º 3 (vigor 1900-01-01). The feeder's manager must tell participants "imediatamente" of the intention to liquidate: modelled as the same day as the decision (a reading of "imediatamente"). -/
def participantsInformedImmediately (decided informed : Date) : Bool := decide (informed ≤ decided)

/-- Source: DL 56/2018 [anexo2] art. 193 n.º 1 e n.º 4 (vigor 1900-01-01). Deadline for the feeder's manager to send the CMVM the art. 193 n.º 1 elements after being informed of the master's merger or split: one month from the information, or, if the information came more than four months before the effective date, three months before that date. -/
def mergerFilingDeadline (info effect : Date) : Date := filingDeadline info effect 1 4 3

/-- The intentions of art. 193 n.º 1 a) to d). -/
inductive MergerIntent
  | continueFeederOfSame | feederOfOtherOrInvest85 | convert | liquidate
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 193 n.º 1 (vigor 1900-01-01). Items required: a) request for authorization and, if applicable, for amendments (2 items; the second only if applicable); b) request for the investment, for the amendments, and the art. 180 n.ºs 4 and 5 documents (3); c) request for approval of the amendments (1); d) a communication (1). Count of the required items, with `amendmentsApplicable` for a) ii). -/
def mergerFilingItems (amendmentsApplicable : Bool) : MergerIntent → Nat
  | .continueFeederOfSame => if amendmentsApplicable then 2 else 1
  | .feederOfOtherOrInvest85 => 3
  | .convert => 1
  | .liquidate => 1

/-- Source: DL 56/2018 [anexo2] art. 193 n.º 2 (vigor 1900-01-01). The feeder remains a feeder of the same master if the master is the incorporating entity in a merger, or, in a split, the master does not undergo significant changes as one of the resulting organisms (as considered by the CMVM). -/
def remainsFeederOfSameMaster (masterIsIncorporating : Bool) (isSplit : Bool) (masterSuffersSignificantChangeAccordingToCmvm : Bool) : Bool :=
  masterIsIncorporating || (isSplit && !masterSuffersSignificantChangeAccordingToCmvm)

/-- Source: DL 56/2018 [anexo2] art. 193 n.º 3 (vigor 1900-01-01). The feeder becomes a feeder of another master resulting from the merger or split if the master is the incorporated entity and the feeder becomes a participant of the incorporating one, or in a split it becomes a participant of a resulting organism significantly different from the master (as considered by the CMVM). -/
def becomesFeederOfOtherMaster (masterIsIncorporated feederBecomesParticipantOfIncorporating : Bool)
    (isSplit feederBecomesParticipantOfSignificantlyDifferentResult : Bool) : Bool :=
  (masterIsIncorporated && feederBecomesParticipantOfIncorporating) || (isSplit && feederBecomesParticipantOfSignificantlyDifferentResult)

/-- Source: DL 56/2018 [anexo2] art. 193 n.º 5 (vigor 1900-01-01). The feeder's manager informs immediately its participants and the master's manager of an intention to liquidate. -/
def liquidationIntentCommunicated (toParticipants toMasterManager : Bool) : Bool := toParticipants && toMasterManager

/-! ## Arts. 192 and 194 -/

/-- Source: DL 56/2018 [anexo2] art. 192 n.º 1 (vigor 1900-01-01). The CMVM notifies its decision within 15 days from delivery of the elements of art. 191 n.º 1 a) or b) (there is no authorization to decide for c)). -/
def cmvmDecisionDeadline192 (intent : LiquidationIntent) (delivered : Date) : Option Date :=
  match intent with
  | .liquidate => none
  | _ => some (Date.addDays delivered 15)

/-- Source: DL 56/2018 [anexo2] art. 192 n.º 4 (vigor 1900-01-01). If the liquidation proceeds are paid before the feeder starts investing in another master or under its new policy, the CMVM grants the authorization on these conditions: a) proceeds received in cash, or in kind (wholly or partly) when the feeder's manager so wishes and the contract (or internal rules and the liquidation decision) allows; b) cash may be reinvested only for effective cash management before that start date. -/
def authorizationConditions192 (paidBeforeStart : Bool) (inKind wholly : Bool) (feederWantsKind contractOrRulesAllowKind : Bool)
    (cashReinvestedOnlyForCashManagement : Bool) : Bool :=
  !paidBeforeStart || (((!inKind) || (feederWantsKind && contractOrRulesAllowKind)) && cashReinvestedOnlyForCashManagement)

/-- Source: DL 56/2018 [anexo2] art. 192 n.º 2 e n.º 3 (vigor 1900-01-01). Feeder's manager informs the master's manager as soon as CMVM approval is received, and takes the measures for art. 195 as soon as possible after the art. 191 n.º 1 a) authorizations. -/
def feederFollowUpDone (informedMasterManagerOnApproval takesArt195Measures : Bool) : Bool :=
  informedMasterManagerOnApproval && takesArt195Measures

/-- Source: DL 56/2018 [anexo2] art. 192 n.º 5 (vigor 1900-01-01). If proceeds are received in kind the feeder may at any time convert any part of them into cash. -/
def mayConvertInKindAnytime (receivedInKind : Bool) : Bool := receivedInKind

/-- Source: DL 56/2018 [anexo2] art. 194 n.º 1 (vigor 1900-01-01). The CMVM notifies its decision within 15 days from delivery of all the documents of art. 193 n.º 1 a) to c) (not d), a mere communication). -/
def cmvmDecisionDeadline194 (intent : MergerIntent) (allDocsDelivered : Date) : Option Date :=
  match intent with
  | .liquidate => none
  | _ => some (Date.addDays allDocsDelivered 15)

/-- The business day before `d` (searching backwards at most 366 days; returns `d` itself if none is found). -/
def previousBusinessDay (isBusinessDay : Date → Bool) (d : Date) : Date :=
  let rec go : Nat → Nat → Date
    | 0, _ => d
    | fuel + 1, k => if isBusinessDay (Date.ofDays (d.toDays - k)) then Date.ofDays (d.toDays - k) else go fuel (k + 1)
  go 366 1

/-- Source: DL 56/2018 [anexo2] art. 194 n.º 4 e n.º 5 (vigor 1900-01-01). In the cases of art. 193 n.º 1 b) and c) the Portuguese feeder's manager exercises the right to redeem its units in the master when the CMVM has not granted the authorizations by the business day before the last day on which it can request redemption before the merger or split takes effect; it must also do so to protect its own participants' right to redeem (n.º 5, art. 195 n.º 1 d)). -/
def mustRequestRedemption (isBusinessDay : Date → Bool) (intent : MergerIntent) (authorizationsGranted : Bool)
    (today lastDayToRedeem : Date) (protectsParticipantsRedemptionRight : Bool) : Bool :=
  (decide (intent = .feederOfOtherOrInvest85) || decide (intent = .convert))
    && ((!authorizationsGranted && decide (previousBusinessDay isBusinessDay lastDayToRedeem ≤ today))
        || protectsParticipantsRedemptionRight)

/-- Source: DL 56/2018 [anexo2] art. 194 n.º 6 e n.º 2 e n.º 3 (vigor 1900-01-01). Before redeeming the feeder's manager considers alternatives that avoid or reduce trading costs; informs the master's manager when it receives the CMVM authorization; and takes the measures for art. 195 after the authorizations under art. 193 n.º 1 b). -/
def feederMergerFollowUpDone (consideredAlternatives informedMasterManager takesArt195Measures : Bool) : Bool :=
  consideredAlternatives && informedMasterManager && takesArt195Measures

/-- Source: DL 56/2018 [anexo2] art. 194 n.º 7 e n.º 8 (vigor 1900-01-01). On a redemption request the proceeds are made available in cash, or wholly or partly in kind when the feeder's manager so wishes and the contract allows; the feeder may convert in-kind assets into cash at any time. -/
def redemptionPaymentAllowed (inKind : Bool) (feederWantsKind contractAllowsKind : Bool) : Bool :=
  !inKind || (feederWantsKind && contractAllowsKind)

/-- Source: DL 56/2018 [anexo2] art. 194 n.º 9 (vigor 1900-01-01). The CMVM grants the authorization only on condition that cash held or received under n.º 7 is reinvested, before the feeder begins investing in another master or under its new policy, only for ordinary and efficient management. -/
def mayGrantArt194Authorization (cashReinvestmentOnlyForOrdinaryEfficientManagement : Bool) : Bool :=
  cashReinvestmentOnlyForOrdinaryEfficientManagement

/-! ## Art. 195 -/

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 1 (vigor 1900-01-01). Items the feeder gives all participants when an existing UCITS converts to a feeder or its master changes. -/
structure ConversionNotice where
  statementOfCmvmAuthorization : Bool
  kiidOfFeederAndMaster : Bool
  startDateOrDateLimitExceeded : Bool
  statementOfRedemptionRightWithin30Days : Bool

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 1 (vigor 1900-01-01). The notice is complete when it has items a) to d). -/
def ConversionNotice.complete (n : ConversionNotice) : Bool :=
  n.statementOfCmvmAuthorization && n.kiidOfFeederAndMaster && n.startDateOrDateLimitExceeded && n.statementOfRedemptionRightWithin30Days

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 3 (vigor 1900-01-01). The information is given at least 30 days before the date of n.º 1 c). -/
def noticeInTime (given startDate : Date) : Bool := decide (Date.addDays given 30 ≤ startDate)

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 5 (vigor 1900-01-01). The feeder may not exceed the art. 177 n.º 1 limit before the 30-day period ends (the earliest permitted date is `given + 30 days`). -/
def mayExceedLimitOn (given today : Date) : Bool := decide (Date.addDays given 30 ≤ today)

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 2 (vigor 1900-01-01). The participants' redemption right, free of charges other than those retained to cover disinvestment costs, is exercisable from the moment the information is presented, for 30 days (n.º 1 d)). -/
def participantMayRedeemFree (given today : Date) : Bool :=
  decide (given ≤ today) && decide (today ≤ Date.addDays given 30)

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 4 (vigor 1900-01-01). For a feeder authorized in another Member State and marketed in Portugal, the information is given in Portuguese or in another language accepted by the CMVM, with a translation faithful to the original. -/
def languageOk (marketedInPortugalAuthorizedElsewhere : Bool) (inPortugueseOrAcceptedLanguage translationFaithful : Bool) : Bool :=
  !marketedInPortugalAuthorizedElsewhere || (inPortugueseOrAcceptedLanguage && translationFaithful)

/-- Source: DL 56/2018 [anexo2] art. 195 n.º 6 (vigor 1900-01-01). The information is given in the manner of art. 37 n.ºs 3 and 4 (an input). -/
def mannerOfArt37Followed (followed : Bool) : Bool := followed

/-! ## Art. 202 -/

/-- Source: DL 56/2018 [anexo2] art. 202 n.º 1 a n.º 4 (vigor 1900-01-01). The notification file for marketing abroad is complete: notification letter (with the category information if applicable), a mention if the manager markets, the constitutive documents, the latest annual report and any half-yearly reports if applicable, and the electronic-access information. -/
structure NotificationFile where
  letterInRegulation584_2010Form : Bool
  mentionsManagerMarkets : Bool   -- required only if the manager markets
  managerMarkets : Bool
  constitutiveDocuments : Bool
  reportsAttached : Bool          -- annual and half-yearly, if applicable
  reportsApplicable : Bool
  electronicAccessInfo : Bool

def NotificationFile.complete (f : NotificationFile) : Bool :=
  f.letterInRegulation584_2010Form && (!f.managerMarkets || f.mentionsManagerMarkets) && f.constitutiveDocuments
    && (!f.reportsApplicable || f.reportsAttached) && f.electronicAccessInfo

/-- Source: DL 56/2018 [anexo2] art. 202 n.º 6 (vigor 1900-01-01). The CMVM transmits the documentation and the certificate within 10 days of receiving the letter and the complete documentation; `none` while the documentation is not complete (the period does not start). -/
def transmissionDeadline (completeDocsReceived : Option Date) : Option Date :=
  completeDocsReceived.map (fun d => Date.addDays d 10)

/-- Source: DL 56/2018 [anexo2] art. 202 n.º 8 (vigor 1900-01-01). The UCITS may access the host Member State's market from the date the CMVM notifies it that the documentation was transmitted (n.º 7); marketing before that is not allowed (n.º 1). -/
def mayMarketAbroadOn (notifiedOfTransmission : Option Date) (today : Date) : Bool :=
  match notifiedOfTransmission with
  | none => false
  | some d => decide (d ≤ today)

/-- Source: DL 56/2018 [anexo2] art. 202 n.º 9 (vigor 1900-01-01). The notification letter and certificate are in a language customary in international finance. -/
def languageOfNotificationOk (customaryInInternationalFinance : Bool) : Bool := customaryInInternationalFinance

/-- Source: DL 56/2018 [anexo2] art. 202 n.º 5 (vigor 1900-01-01). The CMVM transmits only after it has found the documentation conforming and complete (an input). -/
def cmvmMayTransmit (conformityAndCompletenessVerified : Bool) : Bool := conformityAndCompletenessVerified

/-! ## Art. 205 -/

/-- A property company considered for the assets of an OII (art. 205 n.º 1). -/
structure PropertyCompany where
  objectOnlyActivitiesOiiMayDoDirectly : Bool
  assets : Cents
  eligibleImmovables : Cents
  holdsSharesInOtherCompanies : Bool
  seatAndCentralAdminInEligibleState : Bool
  accountsUnderEquivalentRegime : Bool
  contractuallyCommittedToProvideInfo : Bool
  principlesEquivalentApplied : Bool
  admittedToTradingOnRegulatedMarketOrMtf : Bool

/-- Source: DL 56/2018 [anexo2] art. 205 n.º 1 (vigor 1900-01-01). A holding in a property company may be part of an OII's assets only if a) to g) hold, and, for open OII, h) the shares are admitted to trading. -/
def PropertyCompany.eligible (c : PropertyCompany) (openOii : Bool) : Bool :=
  c.objectOnlyActivitiesOiiMayDoDirectly
    && atLeastFrac c.eligibleImmovables c.assets 2 3
    && !c.holdsSharesInOtherCompanies
    && c.seatAndCentralAdminInEligibleState
    && c.accountsUnderEquivalentRegime
    && c.contractuallyCommittedToProvideInfo
    && c.principlesEquivalentApplied
    && (!openOii || c.admittedToTradingOnRegulatedMarketOrMtf)

/-- Source: DL 56/2018 [anexo2] art. 205 n.º 2 (vigor 1900-01-01). The OII discloses in the notes to the financial statements all information on those companies (as CMVM regulation defines). -/
def propertyCompanyDisclosureOk (disclosed : Bool) : Bool := disclosed

/-- Source: DL 56/2018 [anexo2] art. 205 n.º 3 (vigor 1900-01-01). The manager must prevent non-compliance and, where it occurs, end it within the CMVM's deadline. -/
def breachCuredInTime (breachEnded cmvmDeadline : Date) : Bool := decide (breachEnded ≤ cmvmDeadline)

/-! ## Art. 206 -/

/-- Source: DL 56/2018 [anexo2] art. 206 n.º 2 (vigor 1900-01-01). Units of other OII acquired for an organism may not exceed 25 % of that organism's total assets. -/
def unitsLimitOnAssets (unitsHeld totalAssets : Cents) : Bool := atMostPct unitsHeld totalAssets 25

/-- Source: DL 56/2018 [anexo2] art. 206 n.º 3 (vigor 1900-01-01). Across all organisms it manages, the manager may not hold more than 25 % of the units of one OII. -/
def unitsLimitOnIssuer (heldByManagerInAllOrganisms unitsIssued : Nat) : Bool := decide (heldByManagerInAllOrganisms * 100 ≤ 25 * unitsIssued)

/-- Source: DL 56/2018 [anexo2] art. 206 n.º 4 (vigor 1900-01-01). Units that may be held by an open OII are only units of open OII or units admitted to trading on a regulated market or MTF. -/
def unitsEligibleForOpenOii (unitsOfOpenOii admittedToTrading : Bool) : Bool := unitsOfOpenOii || admittedToTrading

/-! ## Art. 207 -/

/-- Source: DL 56/2018 [anexo2] art. 207 n.º 1 e n.º 2 (vigor 1900-01-01). Derivatives are allowed to hedge the risk of assets under management when the underlying and maturity correspond to the assets and liabilities held; other kinds only with CMVM authorization on a reasoned request of the manager. -/
def derivativeAllowed (hedgesRiskOfManagedAssets underlyingCorresponds maturityCorresponds cmvmAuthorizedOtherKind : Bool) : Bool :=
  (hedgesRiskOfManagedAssets && underlyingCorresponds && maturityCorresponds) || cmvmAuthorizedOtherKind

/-- Source: DL 56/2018 [anexo2] art. 207 n.º 3 (vigor 1900-01-01). The exposure to the underlying assets may not exceed the OII's net asset value. -/
def derivativeExposureOk (exposure netAssets : Cents) : Bool := decide (exposure ≤ netAssets)

/-- Source: DL 56/2018 [anexo2] art. 207 n.º 4 (vigor 1900-01-01). With over-the-counter derivatives the exposure to each counterparty (measured as in n.º 3) may not exceed one third of the OII's net assets. -/
def otcCounterpartyExposureOk (exposureToCounterparty netAssets : Cents) : Bool := atMostFrac exposureToCounterparty netAssets 1 3

/-! ## Art. 208 -/

/-- Kinds of asset for the definition of liquidity. -/
inductive LiquidAsset
  | bankDepositWithdrawableAnytime
  | certificateOfDeposit
  | moneyMarketUnits           -- mercado monetário or mercado monetário de curto prazo
  | memberStateInstrument (residualMaturityMonths : Nat)
  | other

/-- Source: DL 56/2018 [anexo2] art. 208 n.º 2 (vigor 1900-01-01). What counts as liquidity: deposits withdrawable at any time, certificates of deposit, units of money-market funds, and instruments issued or guaranteed by a Member State with residual maturity below 12 months. -/
def LiquidAsset.isLiquidity : LiquidAsset → Bool
  | .bankDepositWithdrawableAnytime => true
  | .certificateOfDeposit => true
  | .moneyMarketUnits => true
  | .memberStateInstrument m => decide (m < 12)
  | .other => false

/-! ## Arts. 211, 212 and 214: limits on the assets of real-estate OII -/

/-- Snapshot of an OII's balance for the limits of art. 211. All amounts in cents. -/
structure Portfolio where
  total : Cents
  realEstateAssets : Cents            -- direct real estate assets (ativos imobiliários)
  immovables : Cents                  -- imóveis
  propertyCompanyHoldings : Cents     -- participações em sociedades imobiliárias (n.º 4)
  unitsOfOtherOii : Cents             -- unidades de participação de outros OII (n.º 4)
  largestSingleAsset : Cents          -- largest imóvel or other real estate asset, with n.º 3 aggregation applied
  leased : Cents                      -- imóveis arrendados ou em exploração onerosa
  leasedToRelatedParties : Cents      -- ... when the counterparties are in 211 n.º 1 e) i) or ii)
  listedPropertyCompanies : Cents     -- participações em sociedades imobiliárias admitidas à negociação
  immovablesOutsideEU : Cents         -- includes those outside both the EU and the OECD
  immovablesOutsideEUAndOECD : Cents
  debt : Cents                        -- endividamento
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 4 (vigor 1900-01-01). Holdings in property companies and units of other OII count toward the minimum holding of real estate assets of the acquiring organism. -/
def Portfolio.realEstateForMinimum (p : Portfolio) : Cents := p.realEstateAssets + p.propertyCompanyHoldings + p.unitsOfOtherOii

/-- The limits of art. 211 n.º 1 as parameters, in percent of the total asset (except the two fractions, in thirds). -/
structure Limits where
  minRealEstateNum : Nat
  minRealEstateDen : Nat
  minImmovablesNum : Nat
  minImmovablesDen : Nat
  maxSinglePct : Nat
  minLeasedPct : Nat
  maxLeasedRelatedPct : Nat
  maxListedCompaniesPct : Nat
  maxOutsideEuPct : Nat
  maxDebtPct : Nat
  deriving Repr

/-- The letters of art. 211 n.º 1. -/
inductive L211 | a | b | c | d | e | f | g | h deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 1 (vigor 1900-01-01). The limits of the open OII: a) real estate assets at least 2/3; b) immovables at least 1/3; c) a single asset at most 20 %; d) leased immovables at least 10 %; e) leased to related counterparties at most 20 %; f) listed property companies at most 25 %; g) outside the EU at most 25 %; h) debt at most 25 %. -/
def openLimits : Limits where
  minRealEstateNum := 2
  minRealEstateDen := 3
  minImmovablesNum := 1
  minImmovablesDen := 3
  maxSinglePct := 20
  minLeasedPct := 10
  maxLeasedRelatedPct := 20
  maxListedCompaniesPct := 25
  maxOutsideEuPct := 25
  maxDebtPct := 25

/-- Source: DL 56/2018 [anexo2] art. 212 n.º 1 b) c) d) (vigor 1900-01-01). The adapted limits of closed, publicly subscribed OII: single asset 25 %, leased to related counterparties 25 %, debt 33 %; the rest as art. 211. -/
def closedPublicLimits : Limits :=
  { openLimits with maxSinglePct := 25, maxLeasedRelatedPct := 25, maxDebtPct := 33 }

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 1 (vigor 1900-01-01). Whether limit `l` is met by the portfolio `p` under the limits `L`. Limit g) also requires that nothing is held outside the EU and the OECD. -/
def Limits.letterOk (L : Limits) (p : Portfolio) : L211 → Bool
  | .a => atLeastFrac p.realEstateForMinimum p.total L.minRealEstateNum L.minRealEstateDen
  | .b => atLeastFrac p.immovables p.total L.minImmovablesNum L.minImmovablesDen
  | .c => atMostPct p.largestSingleAsset p.total L.maxSinglePct
  | .d => atLeastPct p.leased p.total L.minLeasedPct
  | .e => atMostPct p.leasedToRelatedParties p.total L.maxLeasedRelatedPct
  | .f => atMostPct p.listedPropertyCompanies p.total L.maxListedCompaniesPct
  | .g => decide (p.immovablesOutsideEUAndOECD = 0) && atMostPct p.immovablesOutsideEU p.total L.maxOutsideEuPct
  | .h => atMostPct p.debt p.total L.maxDebtPct

def allLetters : List L211 := [.a, .b, .c, .d, .e, .f, .g, .h]

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 5 (vigor 1900-01-01). The limits a), b), d), e), f) are measured on the average of the six last month-end values (here: the sum of six snapshots against the sum of six totals) and apply from the first two years of activity on; the others are measured on the current snapshot. -/
def usesSixMonthAverage : L211 → Bool
  | .a | .b | .d | .e | .f => true
  | .c | .g | .h => false

/-- Sum of two snapshots, item by item. -/
def Portfolio.add (s p : Portfolio) : Portfolio :=
  ⟨s.total + p.total, s.realEstateAssets + p.realEstateAssets, s.immovables + p.immovables,
   s.propertyCompanyHoldings + p.propertyCompanyHoldings, s.unitsOfOtherOii + p.unitsOfOtherOii,
   s.largestSingleAsset + p.largestSingleAsset, s.leased + p.leased,
   s.leasedToRelatedParties + p.leasedToRelatedParties, s.listedPropertyCompanies + p.listedPropertyCompanies,
   s.immovablesOutsideEU + p.immovablesOutsideEU, s.immovablesOutsideEUAndOECD + p.immovablesOutsideEUAndOECD,
   s.debt + p.debt⟩

/-- Sum of month-end snapshots, item by item. -/
def sumSnapshots (l : List Portfolio) : Portfolio :=
  l.foldl Portfolio.add ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 5 e n.º 6 (vigor 1900-01-01). Letter `x` is complied with: it is skipped during the first 24 months of activity when it is one of the averaged limits, is waived when the CMVM authorized a transitory structure (n.º 6, per letter), and is otherwise measured on the six-month average or the current snapshot. `lastSix` are the last six month-end snapshots (most recent first, at least one). -/
def letterComplied (L : Limits) (activityMonths : Nat) (waived : L211 → Bool) (current : Portfolio) (lastSix : List Portfolio)
    (x : L211) : Bool :=
  waived x || (usesSixMonthAverage x && decide (activityMonths < 24)) ||
    (if usesSixMonthAverage x then L.letterOk (sumSnapshots lastSix) x else L.letterOk current x)

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 1 (vigor 1900-01-01). The open OII complies when every letter is complied with. -/
def openOiiComplies (activityMonths : Nat) (waived : L211 → Bool) (current : Portfolio) (lastSix : List Portfolio) : Bool :=
  allLetters.all (letterComplied openLimits activityMonths waived current lastSix)

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 2 (vigor 1900-01-01). Open OII must have enough liquidity to satisfy redemption obligations (liquidity at least the redemptions due). -/
def openOiiLiquiditySufficient (liquidity redemptionsDue : Cents) : Bool := decide (redemptionsDue ≤ liquidity)

/-- Source: DL 56/2018 [anexo2] art. 211 n.º 3 (vigor 1900-01-01). For the 20 % limit, an immovable is the set of autonomous units of one building in horizontal property, or the set of contiguous buildings functionally linked by common parts: the value of one "imóvel" is the sum of its parts. -/
def aggregatedImmovableValue (parts : List Cents) : Cents := parts.foldl (· + ·) 0

/-- Source: DL 56/2018 [anexo2] art. 212 n.º 1 a) (vigor 1900-01-01). Construction projects, taken together, may not exceed 50 % of total assets, or 60 % when they are all for rehabilitation of buildings (a reading: the 60 % applies when the projects are all rehabilitation, the text does not say what happens with a mix). `allRehabilitation` says that the projects are all for rehabilitation. -/
def constructionLimitAllOrNothing (construction total : Cents) (allRehabilitation : Bool) : Bool :=
  atMostPct construction total (if allRehabilitation then 60 else 50)

/-- Source: DL 56/2018 [anexo2] art. 212 n.º 2 (vigor 1900-01-01). After a capital increase of a closed public OII, the limit of art. 211 n.º 1 a) applies only from one year after it. -/
def limitAApplies (capitalIncrease : Option Date) (today : Date) : Bool :=
  match capitalIncrease with
  | none => true
  | some d => decide (addMonths d 12 ≤ today)

/-- Source: DL 56/2018 [anexo2] art. 214 n.º 1 (vigor 1900-01-01). Private-subscription OII with more than five participants, not exclusively professional investors: limits a) and g) of art. 211 (with up to 10 % in properties outside the EU and the OECD) and d) of art. 212 (debt at most 33 %). -/
def privateWideRulesOk (participants : Nat) (onlyProfessionals : Bool) (p : Portfolio) : Bool :=
  !(decide (5 < participants) && !onlyProfessionals) ||
    (openLimits.letterOk p .a
      && atMostPct p.immovablesOutsideEU p.total 25
      && atMostPct p.immovablesOutsideEUAndOECD p.total 10
      && atMostPct p.debt p.total 33)

/-- Source: DL 56/2018 [anexo2] art. 214 n.º 2 (vigor 1900-01-01). Other private-subscription OII: limit a) of art. 211, and the art. 19 n.º 4 b) ii) rule unless the management regulation fixes a maximum offer period of up to 90 days and schedules the financial settlements. Returns whether art. 19 n.º 4 b) ii) applies. -/
def art19n4bIIApplies (maxOfferDays : Option Nat) (schedulesSettlements : Bool) : Bool :=
  !(match maxOfferDays with | none => false | some n => decide (n ≤ 90)) || !schedulesSettlements

/-- Source: DL 56/2018 [anexo2] art. 214 n.º 2 (vigor 1900-01-01). Other private-subscription OII: limit a) of art. 211 applies. -/
def privateNarrowRulesOk (p : Portfolio) : Bool := openLimits.letterOk p .a

/-! ## Art. 215 -/

/-- Source: DL 56/2018 [anexo2] art. 215 n.º 2 (vigor 1900-01-01). Assets eligible for special real-estate OII beyond those of OII in general: mixed or rustic buildings, bare rights to exploit immovables, and derivatives for any purpose. -/
inductive SpecialAsset | mixedOrRusticBuilding | rightToExploitImmovable | derivativeAnyPurpose | otherOiiAsset
  deriving DecidableEq, Repr

def SpecialAsset.eligibleSpecial : SpecialAsset → Bool
  | .otherOiiAsset => false
  | _ => true

/-- Source: DL 56/2018 [anexo2] art. 215 n.º 3 a) (vigor 1900-01-01). Open special OII are subject to the minimum leasing limit of art. 211 n.º 1 d) unless they plan to invest 50 % or more of total assets in units of OII. -/
def specialLeasingLimitOk (isOpen : Bool) (plannedUnitsOfOii leased total : Cents) : Bool :=
  !isOpen || atLeastPct plannedUnitsOfOii total 50 || atLeastPct leased total openLimits.minLeasedPct

/-- Source: DL 56/2018 [anexo2] art. 215 n.º 3 b) (vigor 1900-01-01). Debt limit: 25 % if open (art. 211 n.º 1 h)), 33 % if closed with public subscription (art. 212 n.º 1 d)). -/
def specialDebtLimitOk (isOpen : Bool) (debt total : Cents) : Bool :=
  atMostPct debt total (if isOpen then openLimits.maxDebtPct else closedPublicLimits.maxDebtPct)

/-- Source: DL 56/2018 [anexo2] art. 215 n.º 5 e n.º 6 (vigor 1900-01-01). For open or closed-public special OII holding rustic buildings: at most 20 % of total assets in one municipality and 30 % in contiguous municipalities; both become 50 % if the OII has insurance covering its assets. `oneMunicipality` and `contiguousGroup` are the largest exposures of each kind. -/
def ruralLimitsOk (insured : Bool) (oneMunicipality contiguousGroup total : Cents) : Bool :=
  atMostPct oneMunicipality total (if insured then 50 else 20) && atMostPct contiguousGroup total (if insured then 50 else 30)

/-- Source: DL 56/2018 [anexo2] art. 215 n.º 1 e n.º 4 (vigor 1900-01-01). Special OII are marketed to specific segments defined in the management regulation and prospectus; when the investment policy sets no limit, those for the OII of the respective kind apply (parameter `kindLimitOk`). -/
def specialOiiOk (segmentsDefined : Bool) (policyDefinesLimits : Bool) (policyLimitsOk kindLimitOk : Bool) : Bool :=
  segmentsDefined && (if policyDefinesLimits then policyLimitsOk else kindLimitOk)

/-! ## Art. 218 -/

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 1 (vigor 1900-01-01). An OIAnF invests at least 30 % of its net asset value in non-financial assets that are durable goods of determinable value, and at most 25 % in immovables, OII units and shares of property companies not traded on a regulated market. -/
def oianfInvestsOk (durableNonFinancial immovablesAndOiiAndUnlistedPropCos nav : Cents) : Bool :=
  atLeastPct durableNonFinancial nav 30 && atMostPct immovablesAndOiiAndUnlistedPropCos nav 25

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 2 (vigor 1900-01-01). An OIAVM invests in units of OII and shares of property companies only up to 10 % of net asset value (without prejudice to art. 2 n.º 1 aa) ii) 1.º), modelled by the input `coveredByArt2Exception`). -/
def oiavmInvestsOk (unitsAndPropCoShares nav : Cents) (coveredByArt2Exception : Bool) : Bool :=
  coveredByArt2Exception || atMostPct unitsAndPropCoShares nav 10

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 3 (vigor 1900-01-01). The constitutive documents of OIAVM and OIAnF spell out the limits per asset or entity, on lending and repo, on derivatives (including on commodities), on short sales with conditions, and the maximum debt. -/
structure ConstitutiveDocs where
  limitsPerAssetOrEntity : Bool
  limitsOnLendingAndRepo : Bool
  limitsOnDerivatives : Bool
  limitsOnShortSalesAndConditions : Bool
  maxDebt : Bool

def ConstitutiveDocs.complete (d : ConstitutiveDocs) : Bool :=
  d.limitsPerAssetOrEntity && d.limitsOnLendingAndRepo && d.limitsOnDerivatives && d.limitsOnShortSalesAndConditions && d.maxDebt

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 4 (vigor 1900-01-01). When the investment policy fixes no limits, the limits of the subsection II of section I of chapter II of title III apply (an input). -/
def defaultLimitsApply (policyFixesLimits : Bool) : Bool := !policyFixesLimits

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 5 (vigor 1900-01-01). Art. 205 n.º 1 b) to d) apply to the OIAnF: the company's assets are at least two thirds eligible immovables, it holds no shares in other companies, and has its seat and central administration in an eligible state. -/
def PropertyCompany.eligibleForOianf (c : PropertyCompany) : Bool :=
  atLeastFrac c.eligibleImmovables c.assets 2 3 && !c.holdsSharesInOtherCompanies && c.seatAndCentralAdminInEligibleState

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 6 (vigor 1900-01-01). Across all the OIAnF it manages, the manager may not hold more than 25 % of the units of one OII or shares of one property company. -/
def oianfManagerHoldingOk (heldByManager issued : Nat) : Bool := decide (heldByManager * 100 ≤ 25 * issued)

/-- Source: DL 56/2018 [anexo2] art. 218 n.º 7 (vigor 1900-01-01). An OIAnF may invest in units of a closed OII only if its duration is not longer than the OIAnF's (durations in months). -/
def oianfMayInvestInClosedOii (oiiDurationMonths oianfDurationMonths : Nat) : Bool := decide (oiiDurationMonths ≤ oianfDurationMonths)

/-! ## Art. 223 -/

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 11 (vigor 1900-01-01). The art. 223 duties do not apply to a manager that is a credit institution. -/
def art223Applies (managerIsCreditInstitution : Bool) : Bool := !managerIsCreditInstitution

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 4 (vigor 1900-01-01). The manager demonstrates that its leverage limits for each alternative fund it manages are reasonable and complied with at all times. -/
def leverageDutyMet (managerIsCreditInstitution limitsDemonstrablyReasonable compliedAtAllTimes : Bool) : Bool :=
  !art223Applies managerIsCreditInstitution || (limitsDemonstrablyReasonable && compliedAtAllTimes)

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 5 (vigor 1900-01-01). The CMVM imposes leverage limits or other management restrictions when it considers it necessary for the integrity and stability of the financial system, taking into account the assessment of n.º 1 and the Banco de Portugal's binding opinion (n.º 7 a)). -/
def cmvmMustImposeLimits (managerIsCreditInstitution necessaryForStability : Bool) : Bool :=
  art223Applies managerIsCreditInstitution && necessaryForStability

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 8 e n.º 9 (vigor 1900-01-01). The notification of the restrictions to ESMA, ESRB and the home authority is made at least 10 days before the date from which the measure (or its renewal) is to take effect, unless exceptional circumstances; it must give details, reasons and the start date. -/
def notificationTimely (notified effective : Date) (exceptionalCircumstances : Bool) : Bool :=
  exceptionalCircumstances || decide (Date.addDays notified 10 ≤ effective)

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 9 b) (vigor 1900-01-01). The notification includes details of the proposed measure, its reasons and the start date. -/
def notificationContentOk (details reasons startDate : Bool) : Bool := details && reasons && startDate

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 2 e n.º 3 (vigor 1900-01-01). The CMVM passes the art. 222 information to the ESRB, ESMA and the competent authorities of the other Member States concerned, and without delay tells the authorities of the directly concerned Member States whether a manager or fund may be a significant source of counterparty risk to a credit institution or another systemically important institution. -/
def cmvmSharesLeverageInformation (esrb esma otherAuthorities : Bool) : Bool := esrb && esma && otherAuthorities

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 6 e n.º 7 (vigor 1900-01-01). The CMVM sends the Banco de Portugal the information with its opinion; the Banco de Portugal returns a binding opinion on the need for and content of the restrictions: restrictions under n.º 5 are imposed only if that opinion says they are needed. -/
def restrictionsMayBeImposed (bancoDePortugalBindingOpinionSaysNeeded : Bool) : Bool := bancoDePortugalBindingOpinionSaysNeeded

/-- Source: DL 56/2018 [anexo2] art. 223 n.º 10 (vigor 1900-01-01). If the CMVM proposes or adopts measures contrary to ESMA's opinion it informs ESMA with its reasons and asks for prior notice if ESMA decides to publish them. -/
def contraryToEsmaOpinionDutyMet (contrary : Bool) (informedWithReasons askedForPriorNotice : Bool) : Bool :=
  !contrary || (informedWithReasons && askedForPriorNotice)

/-! ## Arts. 224 and 225 -/

/-- Voting rights counted for control (art. 224 n.º 5), as numbers of votes. -/
structure Votes where
  direct : Nat
  ofControlledCompanies : Nat
  ofPersonsActingOnBehalf : Nat
  totalAttached : Nat   -- all shares with voting rights, including those whose exercise is suspended (n.º 6)

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 5 e n.º 6 (vigor 1900-01-01). A control position in an unlisted company is more than 50 % of the voting rights, counting the OIA's own, those of controlled companies and those of persons acting in their own name on behalf of the OIA or of a controlled company, over all shares with voting rights even if their exercise is suspended. -/
def hasControl (v : Votes) : Bool := decide (2 * (v.direct + v.ofControlledCompanies + v.ofPersonsActingOnBehalf) > v.totalAttached)

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 2 (vigor 1900-01-01). Excluded unlisted companies: SMEs under Recommendation 2003/361/CE, and special-purpose entities for buying, holding or managing real estate. -/
def excludedCompany (isSme isRealEstateSpecialPurposeEntity : Bool) : Bool := isSme || isRealEstateSpecialPurposeEntity

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 1 (vigor 1900-01-01). The section applies to a manager that manages OIA which (alone or jointly under an agreement to acquire control) acquire control of an unlisted company, or that cooperates with other managers under an agreement whereby the OIA managed together acquire such control; not to excluded companies. -/
def sectionAppliesToManager (controlAcquiredAloneOrJointly cooperatesUnderAgreementForControl isSme isRealEstateSpe : Bool) : Bool :=
  (controlAcquiredAloneOrJointly || cooperatesUnderAgreementForControl) && !excludedCompany isSme isRealEstateSpe

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 3 (vigor 1900-01-01). Art. 225 n.º 1 also applies to managers whose OIA acquire a non-controlling stake in an unlisted company (the exclusions of n.º 2 being kept, a reading). -/
def art225n1AppliesToStake (isSme isRealEstateSpe : Bool) : Bool := !excludedCompany isSme isRealEstateSpe

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 4 (vigor 1900-01-01). The section also applies to managers whose OIA acquire control of a company with seat in the Union whose shares are admitted to trading on a regulated market, as provided in arts. 226 and 228 (with n.ºs 1 and 2 adapted) and in art. 187 CVM for control. -/
def sectionAppliesToListed (controlOfEuListedCompany : Bool) : Bool := controlOfEuListedCompany

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 8 (vigor 1900-01-01). The section applies only insofar as the rules on qualifying holdings and mandatory takeover bids of the Código dos Valores Mobiliários do not apply. -/
def sectionApplies224n8 (cvmQualifyingHoldingOrMandatoryBidRulesApply : Bool) : Bool := !cvmQualifyingHoldingOrMandatoryBidRulesApply

/-- Source: DL 56/2018 [anexo2] art. 224 n.º 7 (vigor 1900-01-01). The section is without prejudice to arts. 412 and 413 of the Código do Trabalho on confidential information (an input). -/
def labourCodeConfidentialityPreserved (preserved : Bool) : Bool := preserved

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 1 (vigor 1900-01-01). The thresholds of voting rights (milli-percent) whose reaching, passing or falling below must be reported to the CMVM: 10 %, 20 %, 30 %, 50 %, 75 %. -/
def thresholds : List Nat := [10000, 20000, 30000, 50000, 75000]

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 1 (vigor 1900-01-01). The thresholds crossed when the share of voting rights (milli-percent) goes from `old` to `new`: reached or exceeded from below, or fallen below from at-or-above. -/
def crossedThresholds (old new : Nat) : List Nat :=
  thresholds.filter (fun t => (old < t && t ≤ new) || (t ≤ old && new < t))

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 1 (vigor 1900-01-01). A report to the CMVM is due iff at least one threshold is crossed. -/
def thresholdReportDue (old new : Nat) : Bool := !(crossedThresholds old new).isEmpty

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 3 (vigor 1900-01-01). The notifications of n.ºs 1 and 2 are made as fast as possible and at most within 10 business days from the day the threshold is reached, passed or fallen below, or control acquired. -/
def notificationInTime (isBusinessDay : Date → Bool) (event notified : Date) : Bool :=
  decide (event ≤ notified) &&
    dentroDeDiasUteis (porData isBusinessDay) event 10 notified

/-- From Friday, 9 January 2026, the ten business days end on Friday the 23rd: Saturday is late. -/
example : [23, 24].map (fun d => notificationInTime (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 2 (vigor 1900-01-01). On acquiring control the manager notifies the unlisted company, the shareholders whose identity and address it has or can obtain, and the CMVM. -/
def controlNotifiedToAll (company shareholders cmvm : Bool) : Bool := company && shareholders && cmvm

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 4 (vigor 1900-01-01). Content of the control notification: a) resulting voting situation; b) conditions of acquisition; c) date; d) identity of the manager; e) conflict-of-interest policy; f) internal and external communication policy. -/
structure ControlNotification where
  votingSituation : Bool
  conditionsOfAcquisition : Bool
  dateOfAcquisition : Bool
  managerIdentity : Bool
  conflictOfInterestPolicy : Bool
  communicationPolicy : Bool

def ControlNotification.complete (n : ControlNotification) : Bool :=
  n.votingSituation && n.conditionsOfAcquisition && n.dateOfAcquisition && n.managerIdentity && n.conflictOfInterestPolicy && n.communicationPolicy

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 5 e n.º 6 (vigor 1900-01-01). The manager discloses its intentions on the company's future and the likely effects on employment to the company and to shareholders, and asks the company (with best efforts) to inform employee representatives, or the employees, of the control acquisition and of that information. -/
def employmentDisclosuresOk (toCompany toShareholders requestedEmployeeInformation : Bool) : Bool :=
  toCompany && toShareholders && requestedEmployeeInformation

/-- Source: DL 56/2018 [anexo2] art. 225 n.º 7 (vigor 1900-01-01). The manager gives the CMVM and the OIA's participants information on the financing of the control acquisition. -/
def financingInformationGiven (toCmvm toParticipants : Bool) : Bool := toCmvm && toParticipants

/-! ## Theorems -/

/-- On liquidation of a master, a feeder without any CMVM authorization ends up liquidated whatever it wished. -/
theorem no_authorization_means_liquidation (o : Outcome) :
    effectiveOutcome (allowedOnMasterLiquidation false false) o = .liquidated := by
  cases o <;> simp [effectiveOutcome, allowedOnMasterLiquidation]

/-- Art. 181 n.º 7 offers no way for the feeder to stay a feeder of the same master (the master is gone). -/
theorem liquidation_never_stays_feeder (a b : Bool) (h : allowedOnMasterLiquidation a b .staysFeederOfSuccessor = true) : False := by
  simp [allowedOnMasterLiquidation] at h

/-- The only case where the master need not allow full redemption is the feeder staying a feeder (n.º 11). -/
theorem full_redemption_unless_stays (o : Outcome) :
    masterMustAllowFullRedemption o = false ↔ o = .staysFeederOfSuccessor := by
  cases o <;> simp [masterMustAllowFullRedemption]

/-- The art. 181 n.º 10 notice (60 days) is shorter than the art. 181 n.º 8 notice (three months) in every month
(a month has at least 28 days, and the shortest three consecutive months have 89 days): a merger can take effect sooner
than a liquidation could. Checked on every start date of 2024 to 2027. -/
theorem merger_notice_shorter_than_liquidation_notice_bounded :
    ((List.range 1461).all fun k =>
      let d := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + k)
      decide (Date.addDays d 60 < earliestMasterLiquidation d d)) = true := by
  decide +kernel

/-- With the art. 191 n.º 1 deadline (two months), the CMVM's 15 days (art. 192 n.º 1) still end before the earliest
liquidation date of art. 181 n.º 8, so the three provisions are jointly satisfiable. Checked on every information date of
2024 to 2027. -/
theorem liquidation_timetable_fits_bounded :
    ((List.range 1461).all fun k =>
      let d := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + k)
      decide (Date.addDays (addMonths d 2) 15 ≤ earliestMasterLiquidation d d)) = true := by
  decide +kernel

/-- Same for a merger: filing within one month (art. 193 n.º 1) plus the CMVM's 15 days (art. 194 n.º 1) end within the
60 days of art. 181 n.º 10 (so the CMVM's answer comes before the earliest effective date). -/
theorem merger_timetable_fits_bounded :
    ((List.range 1461).all fun k =>
      let d := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + k)
      decide (Date.addDays (addMonths d 1) 15 ≤ Date.addDays d 60)) = true := by
  decide +kernel

/-- Arts. 191 n.º 2 and 193 n.º 4 never shorten the filing time: for the four days that follow
the lead period, which include the earliest effective date that triggers the relaxation, the
deadline is not earlier than the basic one. Checked on every information date of 2024 to 2027. -/
theorem relaxation_never_shortens_bounded :
    ((List.range 1461).all fun k => (List.range 4).all fun j =>
      let d := Date.ofDays (Date.toDays ⟨2024, 1, 1⟩ + k)
      let e5 := Date.addDays (addMonths d 5) (j + 1)
      let e4 := Date.addDays (addMonths d 4) (j + 1)
      decide (addMonths d 2 ≤ liquidationFilingDeadline d e5)
        && decide (addMonths d 1 ≤ mergerFilingDeadline d e4)
        && (j != 3 || decide (d < subMonths e5 5 ∧ d < subMonths e4 4))) = true := by
  decide +kernel

/-- Art. 195 n.º 3 and n.º 5 are the same condition: if the information is given in time for the date of n.º 1 c), the
feeder may exceed the limit on that date. -/
theorem notice_in_time_allows_investment (given start : Date) (h : noticeInTime given start = true) :
    mayExceedLimitOn given start = true := by
  simpa [noticeInTime, mayExceedLimitOn] using h

/-- The participants' free redemption window of art. 195 closes no later than the start date when the notice is in time. -/
theorem redemption_window_closes_before_start (given start today : Date) (h : noticeInTime given start = true)
    (hw : participantMayRedeemFree given today = true) : today ≤ start := by
  simp [noticeInTime, participantMayRedeemFree] at h hw
  exact Nat.le_trans hw.2 h

/-- The feeder's minimum (85 %) is stricter than the art. 177 style cap only by parameter: 85 % is not 100 %, so a feeder
holding exactly 85 % of its assets in the master satisfies art. 184 n.º 1 a) while having 15 % elsewhere. -/
theorem feeder_may_hold_other_assets : feederHoldsRequiredShare 85 100 = true := by decide

/-- Art. 205 n.º 1 h): the listing condition binds only open OII. A closed OII may hold an unlisted property company
that is otherwise eligible, an open one may not. -/
theorem listing_only_for_open (c : PropertyCompany) (h : c.admittedToTradingOnRegulatedMarketOrMtf = false) :
    c.eligible true = false := by
  simp [PropertyCompany.eligible, h]

theorem closed_does_not_need_listing (c : PropertyCompany) (h : c.eligible true = true) : c.eligible false = true := by
  simp [PropertyCompany.eligible] at h ⊢
  obtain ⟨⟨⟨⟨⟨⟨⟨a, b⟩, c1⟩, d⟩, e⟩, f⟩, g⟩, _⟩ := h
  exact ⟨⟨⟨⟨⟨⟨a, b⟩, c1⟩, d⟩, e⟩, f⟩, g⟩

/-- Art. 207: if all derivatives are over the counter with only two counterparties, total exposure is at most two thirds
of the net assets, whatever n.º 3 would allow: n.º 3 alone allows 100 %, n.º 4 makes the full amount reachable only with at
least three counterparties. -/
theorem two_otc_counterparties_cap (a b nav : Int) (ha : otcCounterpartyExposureOk a nav = true)
    (hb : otcCounterpartyExposureOk b nav = true) : 3 * (a + b) ≤ 2 * nav := by
  unfold otcCounterpartyExposureOk atMostFrac at ha hb
  have ha' := of_decide_eq_true ha
  have hb' := of_decide_eq_true hb
  have h1 : a * 3 ≤ nav := by simpa using ha'
  have h2 : b * 3 ≤ nav := by simpa using hb'
  omega

/-- Art. 211 n.º 1 d) and e): the minimum of leased immovables (10 %) is below the cap on those leased to related
parties (20 %), so the two are compatible. -/
theorem leased_min_below_related_cap : openLimits.minLeasedPct ≤ openLimits.maxLeasedRelatedPct := by decide

/-- Art. 212 only loosens: each adapted limit of closed public OII is at least the open one. -/
theorem closed_public_limits_loosen :
    openLimits.maxSinglePct ≤ closedPublicLimits.maxSinglePct
    ∧ openLimits.maxLeasedRelatedPct ≤ closedPublicLimits.maxLeasedRelatedPct
    ∧ openLimits.maxDebtPct ≤ closedPublicLimits.maxDebtPct := by decide

/-- Art. 211 n.º 1 a)/b): the immovable minimum (1/3) is implied by neither the real-estate minimum (2/3) alone: an open OII
may satisfy a) with only units and property-company holdings (n.º 4) and fail b). -/
theorem a_does_not_imply_b : ∃ p : Portfolio, openLimits.letterOk p .a = true ∧ openLimits.letterOk p .b = false :=
  ⟨⟨100, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0⟩, by decide, by decide⟩

/-- Art. 211 n.º 5: during the first two years the averaged limits do not bind, even for an obviously non-compliant portfolio
(here with no real estate at all); the non-averaged limits still do. -/
theorem first_two_years_averaged_limits_waived (x : L211) (cur : Portfolio) (six : List Portfolio)
    (hx : usesSixMonthAverage x = true) (m : Nat) (hm : m < 24) :
    letterComplied openLimits m (fun _ => false) cur six x = true := by
  simp [letterComplied, hx, hm]

/-- Art. 212 n.º 1 a): with only rehabilitation the limit is 60 %, without it 50 %: 55 % construction is allowed only for
rehabilitation. -/
theorem construction_55_only_if_rehabilitation :
    constructionLimitAllOrNothing 55 100 true = true ∧ constructionLimitAllOrNothing 55 100 false = false := by decide

/-- Art. 215 n.º 5: without insurance an exposure of 25 % in one municipality fails while 30 % spread over contiguous ones is within the second limit. -/
theorem rural_without_insurance_contiguous_looser : ruralLimitsOk false 25 25 100 = false ∧ ruralLimitsOk false 20 30 100 = true := by decide

/-- Art. 224 n.º 5 versus art. 225 n.º 1: exactly 50 % of the voting rights is a notification threshold but is not control. -/
theorem control_needs_more_than_half :
    thresholdReportDue 49000 50000 = true ∧ hasControl ⟨50, 0, 0, 100⟩ = false ∧ hasControl ⟨51, 0, 0, 100⟩ = true := by decide

/-- Art. 225 n.º 1: a change in the same band, away from any threshold, requires no report; going from 9 % to 76 % reports all
five thresholds. -/
theorem threshold_examples :
    thresholdReportDue 11000 19000 = false ∧ crossedThresholds 9000 76000 = thresholds := by decide

/-- Art. 225 n.º 1 is symmetric: the thresholds crossed going up equal those crossed going down, except at the boundary where
reaching a threshold from below counts (10 % reached) but falling back to exactly 10 % from above does not. -/
theorem reaching_vs_returning_to_threshold :
    crossedThresholds 9000 10000 = [10000] ∧ crossedThresholds 11000 10000 = [] := by decide

/-- Art. 225 n.º 3: a notification on the day of the event is in time; with no business days at all it is always in time
(a calendar with no business day makes the deadline vacuous). -/
theorem same_day_notification_in_time (isBD : Date → Bool) (d : Date) : notificationInTime isBD d d = true := by
  simp [notificationInTime, dentroDeDiasUteis, Law.Prazos.dentroDeUteis, Law.Prazos.uteisEntre]
  exact Nat.le_refl _

/-- Art. 223 n.º 11: a credit-institution manager owes none of the leverage duties of n.ºs 4 and 5. -/
theorem credit_institution_exempt (a b c : Bool) :
    leverageDutyMet true a b = true ∧ cmvmMustImposeLimits true c = false := by
  simp [leverageDutyMet, cmvmMustImposeLimits, art223Applies]

/-- Art. 202 n.º 6: the 10-day period never starts while documentation is incomplete, so the CMVM has no deadline then. -/
theorem no_deadline_without_complete_docs : transmissionDeadline none = none := rfl

end Law.Acts.DL_56_2018.P005
