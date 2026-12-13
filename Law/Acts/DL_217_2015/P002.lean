import Law.Common

/-!
# DL 217/2015 (regime jurídico do acesso e exercício da atividade ferroviária) — charging exceptions, capacity
# allocation, framework agreements, congested infrastructure, regulator, fines

## Articles formalized (`DL 217/2015 [decreto]`)
32, 38, 42, 45, 46, 48, 50, 51, 52, 56, 60, 62 (the whole batch).

## Modelling choices and readings
* Periods in "dias" or "dias úteis" are modelled as the number of elapsed days (resp. business days) as a `Nat`
  input; the statute gives no counting rule in these articles, so the calendar is the caller's. Periods in months or
  years are computed on `Law.Date` (`addMonths`, `subMonths`, day clamped to the end of the month).
* Matters left to judgment (that a segment "pode pagar", that an investment "aumenta a eficácia", that
  circumstances are "não imputáveis", "razões não económicas") are `Bool`/`Nat` inputs.
* 32 n.º 2: a segment that can pay at least direct cost plus a market-bearable markup is excluded if the charge
  exceeds what it can pay; compliant means no such segment is excluded.
* 32 n.º 8 to n.º 10: differentiation is allowed on the corridors of Reg. (UE) 2016/919 (n.º 8) and on other lines
  (n.º 10), is not applicable to the specified lines when used by ETCS-equipped trains (n.º 9), and must not raise
  the total revenue of the manager (n.º 8).
* 42 n.º 7 to n.º 10: duration in years. Up to 5 is the rule; above 5 needs the justification of n.º 8; above 15
  needs the specialised-infrastructure case of n.º 9 plus the exceptional circumstance of n.º 10. The text of n.º 7
  also lets the manager accept a longer period without a stated cap and n.º 9 states the 15 years only for
  specialised infrastructure; the reading `capAll = false` caps only that case, `capAll = true` caps every
  agreement (n.º 10 then being the only way past 15). Default is `capAll = true`.
* 51 n.º 3 and n.º 4: charges are suspended when the failure occurs and no AMT-approved exception applies.
* 56: only the decidable provisions are encoded: deadlines (n.º 9, n.º 11, n.º 12), consultation interval (n.º 8),
  binding force and nullity (n.º 14, n.º 15), suspensive effect of appeal (n.º 17), publicity (n.º 18). Competence
  lists (n.º 1-7, 10, 13, 16, 19-24) are organisational and left out.
* 60: the fine frame is by infraction; negligence is punishable (n.º 3) with the same frame (the article gives no
  reduction). Natural or legal person is not distinguished by this article.
* 62: the State receives the remainder when the 40 % share does not divide exactly.

## Observations (not findings)
* `art60_d_eq_i`: alíneas d) and i) of art. 60 n.º 1 are the same infraction, worded identically.
* `art42_readings_differ`: a 20-year agreement for non-specialised infrastructure is allowed or not depending on
  the reading of n.º 7 / n.º 9.
* `art60_frames_disjoint`: the n.º 2 frame lies wholly below the n.º 1 frame.

## Findings
None.

## Left out
* 32 n.º 1 (the principles "eficácia, transparência, não discriminação" and market conditions), the content of the
  pairs of annex VI, 38 n.º 1, n.º 5, n.º 6, 42 n.º 3-6 content ("necessidades comerciais legítimas"), 45 n.º 1, n.º 2,
  n.º 4, n.º 5, 46 n.º 1-3, n.º 6-8, 48 n.º 2, 50 n.º 1-2, 51 n.º 2 (contents of the plan).
-/

namespace Law.Acts.DL_217_2015.P002

open Law

/-! ## Month arithmetic on dates -/

/-- Add `k` months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` months, clamping the day to the length of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) - k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Article 32 -/

/-- Market segments of art. 32 n.º 4. -/
inductive Segment
  | freight
  | passengerPSO
  | passengerOther
  /-- A further segment (by product or passengers carried, n.º 4 a), or a not-yet-served one, n.º 4 b)). -/
  | other (notServedNow : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 217/2015 [decreto] art. 32 n.º 4 (vigor 2019-01-01). The segment list must contain at least freight,
passenger PSO and other passenger; a segment not served now may be listed but gets no surcharge. -/
def segmentListValid (l : List Segment) : Bool :=
  l.contains .freight && l.contains .passengerPSO && l.contains .passengerOther

/-- Source: DL 217/2015 [decreto] art. 32 n.º 4 b) (vigor 2019-01-01). A segment not exploited at present
(`other true`) may not carry a surcharge. -/
def surchargeAllowedForSegment (s : Segment) : Bool :=
  match s with
  | .other true => false
  | _ => true

/-- Source: DL 217/2015 [decreto] art. 32 n.º 5 (vigor 2019-01-01). The list is published in the network
statement and reviewed at least every five years: the next review is due by `lastReview` plus 60 months. -/
def reviewOnTime (lastReview nextReview : Date) (published : Bool) : Bool :=
  published && nextReview ≤ addMonths lastReview 60

/-- Source: DL 217/2015 [decreto] art. 32 n.º 2 (vigor 2019-01-01). A segment able to pay at least direct cost plus
a market-bearable markup must not be excluded: if it can pay that, the charge must not exceed what it can pay.
All in cents. -/
def segmentNotExcluded (directCost markup canPay charge : Int) : Bool :=
  !(directCost + markup ≤ canPay) || charge ≤ canPay

/-- Source: DL 217/2015 [decreto] art. 32 n.º 1 and n.º 3 (vigor 2019-01-01). Surcharges may be applied only
when market conditions allow, to recover full cost, and, before approval, after assessing the pertinence for
specific segments (the annex VI pairs). Surcharges beyond the full cost are not covered. Cents. -/
def surchargeAllowed (marketAllows assessedPairs : Bool) (fullCost chargesWithoutSurcharge surcharge : Int) : Bool :=
  marketAllows && assessedPairs && 0 ≤ surcharge && chargesWithoutSurcharge + surcharge ≤ fullCost

/-- Source: DL 217/2015 [decreto] art. 32 n.º 6 (vigor 2019-01-01). Freight to or from third countries on a
network whose gauge differs from the main EU gauge may carry higher charges to reach full cost recovery. -/
def higherChargeThirdCountryFreight (isFreight toFromThirdCountry gaugeDiffers : Bool) : Bool :=
  isFreight && toFromThirdCountry && gaugeDiffers

/-- Source: DL 217/2015 [decreto] art. 32 n.º 7 (vigor 2019-01-01). Higher charges on specific investment
projects, future or completed after 31 December 1988, based on long-term costs, if they raise efficiency or
cost-effectiveness (or both) and could not otherwise be carried out. -/
def higherChargeInvestment (future : Bool) (completion : Date) (raisesEfficiency couldNotOtherwise : Bool) : Bool :=
  (future || ⟨1988, 12, 31⟩ < completion) && raisesEfficiency && couldNotOtherwise

/-- Source: DL 217/2015 [decreto] art. 32 n.º 8, n.º 9 and n.º 10 (vigor 2019-01-01). ETCS differentiation: allowed
on corridors of Reg. 2016/919 (n.º 8) and on other lines (n.º 10); not applicable to the lines specified in the
Regulation when used by ETCS-equipped trains (n.º 9); total revenue must not increase (n.º 8). -/
def etcsDifferentiationAllowed (specifiedLine usedByEtcsTrain : Bool) (revenueBefore revenueAfter : Int) : Bool :=
  !(specifiedLine && usedByEtcsTrain) && revenueAfter ≤ revenueBefore

/-- Source: DL 217/2015 [decreto] art. 32 n.º 11 (vigor 2019-01-01). In the same segment, comparable services are
subject to the same charge. -/
def sameChargeForComparable (sameSegment comparable : Bool) (charge1 charge2 : Int) : Bool :=
  !(sameSegment && comparable) || charge1 == charge2

/-- Source: DL 217/2015 [decreto] art. 32 n.º 12 (vigor 2019-01-01). The manager must show, in the network
statement and without breaching commercial secrecy, that the scheme respects n.º 11. -/
def nonDiscriminationDemonstrated (shownInStatement : Bool) (satisfiesN11 : Bool) : Bool :=
  shownInStatement && satisfiesN11

/-- Source: DL 217/2015 [decreto] art. 32 n.º 13 (vigor 2019-01-01). Essential changes to the charging scheme must
be made public at least three months before the end of the deadline for publishing the network statement
(art. 27 n.º 6). -/
def essentialChangePublishedInTime (published statementDeadline : Date) : Bool :=
  published ≤ subMonths statementDeadline 3

/-! ## Article 38 -/

/-- Source: DL 217/2015 [decreto] art. 38 n.º 2 and n.º 3 (vigor 2019-01-01). Transfer of allocated capacity is
prohibited and the act void; the applicant is excluded from any new allocation. Use by a railway undertaking
acting for a non-undertaking applicant is not a transfer. -/
structure CapacityUse where
  actedForOtherParty : Bool
  userIsRailwayUndertaking : Bool
  applicantIsRailwayUndertaking : Bool

def isTransfer (u : CapacityUse) : Bool :=
  u.actedForOtherParty &&
    !(u.userIsRailwayUndertaking && !u.applicantIsRailwayUndertaking)

/-- The legal consequences of a transfer. -/
structure TransferEffect where
  void : Bool
  applicantExcluded : Bool
  deriving DecidableEq, Repr

def transferEffect (u : CapacityUse) : TransferEffect :=
  if isTransfer u then ⟨true, true⟩ else ⟨false, false⟩

/-- Source: DL 217/2015 [decreto] art. 38 n.º 4 (vigor 2019-01-01). A path right may not outlast the timetable
period; framework agreements (n.º 5) are the exception for longer capacity use. -/
def pathRightWithinTimetable (rightEnd timetableEnd : Date) : Bool := rightEnd ≤ timetableEnd

/-- Source: DL 217/2015 [decreto] art. 38 n.º 7 (vigor 2019-01-01). An applicant requesting capacity for a
passenger service whose access is limited under art. 11 must inform the manager and the AMT at least 18 months
before the timetable enters into force. -/
def informedInTimeForLimitedAccess (informed timetableStart : Date) : Bool :=
  informed ≤ subMonths timetableStart 18

/-- Source: DL 217/2015 [decreto] art. 38 n.º 8 (vigor 2019-01-01). The AMT must see that the authorities and
undertakings of a), b) and c) are informed within 10 days of the request (calendar days elapsed). -/
def amtInformedInTime (daysSinceRequest : Nat) : Bool := daysSinceRequest ≤ 10

/-! ## Article 42 -/

/-- Facts about a framework agreement. Durations in years. -/
structure FrameworkAgreement where
  inWriting : Bool
  amtPriorApproval : Bool
  competitionAuthorityHeard : Bool
  years : Nat
  /-- n.º 8: justified by commercial contracts, investments or specific risks -/
  justifiedByContractsOrInvestment : Bool
  /-- n.º 9: specialised infrastructure with substantial long-term investments, duly grounded by the applicant -/
  specialisedInfrastructure : Bool
  /-- n.º 10: exceptional circumstances (long-term investments, amortisation plan) -/
  exceptionalCircumstances : Bool
  /-- n.º 3 and n.º 4: no detailed paths, does not preclude use by others -/
  noDetailedPathsAndDoesNotBlockOthers : Bool
  /-- n.º 5: can be amended or limited to improve use of the infrastructure -/
  amendableForBetterUse : Bool

/-- Source: DL 217/2015 [decreto] art. 42 n.º 1, n.º 2, n.º 3, n.º 4 and n.º 5 (vigor 1900-01-01). Formal
requirements: written, prior AMT approval after hearing the Competition Authority, no detailed paths and not
blocking others, amendable. -/
def formalOk (a : FrameworkAgreement) : Bool :=
  a.inWriting && a.amtPriorApproval && a.competitionAuthorityHeard &&
    a.noDetailedPathsAndDoesNotBlockOthers && a.amendableForBetterUse

/-- Source: DL 217/2015 [decreto] art. 42 n.º 7, n.º 8, n.º 9 and n.º 10 (vigor 1900-01-01). Duration: normally five
years; above five needs the n.º 8 justification; above fifteen needs specialised infrastructure (n.º 9 cap
exceeded under n.º 10 exceptional circumstances). `capAll` selects the reading in the header. -/
def durationOk (capAll : Bool) (a : FrameworkAgreement) : Bool :=
  if a.years ≤ 5 then true
  else if a.years ≤ 15 then
    a.justifiedByContractsOrInvestment
  else if capAll then
    a.justifiedByContractsOrInvestment && a.exceptionalCircumstances
  else
    a.justifiedByContractsOrInvestment && (!a.specialisedInfrastructure || a.exceptionalCircumstances)

/-- Source: DL 217/2015 [decreto] art. 42 n.º 7 (vigor 1900-01-01). Renewal: by periods equal to the initial
duration, so a renewal of `r` years is within the rule when `r ≤ initial`. -/
def renewalOk (initialYears renewalYears : Nat) : Bool := renewalYears ≤ initialYears

/-- Source: DL 217/2015 [decreto] art. 42 n.º 1 to n.º 10 (vigor 1900-01-01). A framework agreement is valid when
the formal requirements and the duration rule hold. -/
def validAgreement (capAll : Bool) (a : FrameworkAgreement) : Bool := formalOk a && durationOk capAll a

/-- Source: DL 217/2015 [decreto] art. 42 n.º 11 b) (vigor 1900-01-01). In the long agreements of n.º 9 and n.º 10,
the manager may reduce reserved capacity used below the threshold quota of art. 52 for at least 30 consecutive
days. -/
def mayReduceReservedCapacity (longAgreement : Bool) (consecutiveDaysBelowQuota : Nat) : Bool :=
  longAgreement && 30 ≤ consecutiveDaysBelowQuota

/-! ## Article 45 -/

/-- Source: DL 217/2015 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Written comments on the draft timetable are
admitted within 30 consecutive days of its release. -/
def commentInTime (daysSinceRelease : Nat) : Bool := daysSinceRelease ≤ 30

/-! ## Article 46 -/

/-- Source: DL 217/2015 [decreto] art. 46 n.º 4 and n.º 5 (vigor 1900-01-01). The information (requested paths,
preliminary allocations, alternatives, criteria) is released free of charge within 30 business days of the
consultations, without disclosing the identity of other applicants unless they consented. -/
def informationRelease (businessDaysSinceConsultations : Nat) (free : Bool) (identityDisclosed consented : Bool) : Bool :=
  businessDaysSinceConsultations ≤ 30 && free && (!identityDisclosed || consented)

/-- Source: DL 217/2015 [decreto] art. 46 n.º 9 (vigor 1900-01-01). When the rapid dispute resolution system is
triggered, the decision is due within 10 business days. -/
def rapidDecisionInTime (businessDaysSinceTrigger : Nat) : Bool := businessDaysSinceTrigger ≤ 10

/-! ## Article 48 -/

/-- Source: DL 217/2015 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The manager answers ad hoc path requests as
soon as possible and never later than five business days. -/
def adHocAnswerInTime (businessDaysToAnswer : Nat) : Bool := businessDaysToAnswer ≤ 5

/-- Source: DL 217/2015 [decreto] art. 48 n.º 2 and n.º 3 (vigor 1900-01-01). Spare capacity information must
reach every applicant who wishes to use it; the manager assesses, when necessary, keeping a reserve in the final
timetable. -/
def spareCapacityInfoOk (informedAllInterested : Bool) (assessmentNeeded assessmentDone : Bool) : Bool :=
  informedAllInterested && (!assessmentNeeded || assessmentDone)

/-! ## Article 50 -/

/-- Source: DL 217/2015 [decreto] art. 50 n.º 3 (vigor 1900-01-01). The capacity analysis must be complete within
six months of the infrastructure having been identified as congested. -/
def capacityAnalysisDeadline (identified : Date) : Date := addMonths identified 6

def capacityAnalysisInTime (identified completed : Date) : Bool :=
  completed ≤ capacityAnalysisDeadline identified

/-! ## Article 51 -/

/-- Source: DL 217/2015 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Once six months have elapsed from the
conclusion of the analysis, the manager must present a capacity enhancement plan (subject to prior IMT
approval); the date from which it is overdue is the day after six months. -/
def planDueDate (analysisConcluded : Date) : Date := addMonths analysisConcluded 6

def planOverdue (analysisConcluded today : Date) (planPresented : Bool) : Bool :=
  !planPresented && planDueDate analysisConcluded < today

/-- Source: DL 217/2015 [decreto] art. 51 n.º 2 (vigor 1900-01-01). The plan follows consultation of the users of
the congested infrastructure and identifies items a) to e). -/
def planContentOk (consultedUsers causes traffic constraints optionsCosts costBenefitMeasuresCalendar : Bool) : Bool :=
  consultedUsers && causes && traffic && constraints && optionsCosts && costBenefitMeasuresCalendar

/-- Source: DL 217/2015 [decreto] art. 51 n.º 3 and n.º 4 (vigor 1900-01-01). Charges on the infrastructure are
suspended (art. 31 n.º 4) when no plan is presented or no progress is made, unless the AMT approves continued
application because the plan could not be carried out for reasons not attributable to the manager or the options
are not economically or financially viable. -/
def chargesSuspended (noPlan noProgress : Bool) (amtApproved notImputable notViable : Bool) : Bool :=
  (noPlan || noProgress) && !(amtApproved && (notImputable || notViable))

/-! ## Article 52 -/

/-- Source: DL 217/2015 [decreto] art. 52 n.º 1 (vigor 1900-01-01). The conditions in which previous levels of
use of the paths are taken into account in priorities must be in the network statement. -/
def priorityConditionsPublished (inStatement : Bool) : Bool := inStatement

/-- Source: DL 217/2015 [decreto] art. 52 n.º 2 (vigor 1900-01-01). On congested infrastructure the manager must
require surrender of a path used, for at least 30 consecutive days, less than the threshold quota in the network
statement, unless caused by non-economic reasons beyond the applicant's control. -/
def mustRequireSurrender (congested : Bool) (consecutiveDaysBelowQuota : Nat) (nonEconomicBeyondControl : Bool) : Bool :=
  congested && 30 ≤ consecutiveDaysBelowQuota && !nonEconomicBeyondControl

/-! ## Article 56 -/

/-- Source: DL 217/2015 [decreto] art. 56 n.º 8 (vigor 2026-11-12). The AMT consults the representatives of rail
freight and passenger users periodically and at least every two years (24 months). -/
def consultationOnTime (last next : Date) : Bool := next ≤ addMonths last 24

/-- Source: DL 217/2015 [decreto] art. 56 n.º 9 (vigor 2026-11-12). Information requested by the AMT is due within
30 business days; in exceptional circumstances the AMT may grant a temporary extension of at most 15 business
days. -/
def informationDeadline (extensionGranted : Bool) (extensionDays : Nat) : Nat :=
  if extensionGranted then 30 + min extensionDays 15 else 30

def informationInTime (extensionGranted : Bool) (extensionDays businessDaysTaken : Nat) : Bool :=
  businessDaysTaken ≤ informationDeadline extensionGranted extensionDays

/-- Source: DL 217/2015 [decreto] art. 56 n.º 11 (vigor 2026-11-12). After a complaint, consultations with all
relevant parties start within 30 days of receipt. -/
def consultationsStartedInTime (daysSinceComplaint : Nat) : Bool := daysSinceComplaint ≤ 30

/-- Source: DL 217/2015 [decreto] art. 56 n.º 12 (vigor 2026-11-12). The AMT's reasoned decision on a complaint is
due within 45 business days of receiving all relevant information. -/
def complaintDecisionInTime (businessDaysSinceAllInfo : Nat) : Bool := businessDaysSinceAllInfo ≤ 45

/-- Source: DL 217/2015 [decreto] art. 56 n.º 14 and n.º 15 (vigor 2026-11-12). AMT decisions bind all parties and
admit no administrative challenge; acts contrary to them are void. -/
structure DecisionStatus where
  bindingOnParties : Bool
  administrativeChallengeAdmitted : Bool

def amtDecisionStatus : DecisionStatus := ⟨true, false⟩

def actVoid (contraryToAmtDecision : Bool) : Bool := contraryToAmtDecision

/-- Source: DL 217/2015 [decreto] art. 56 n.º 17 (vigor 2026-11-12). Appeal from an AMT decision has suspensive
effect only if the decision may cause irreparable or manifestly excessive harm to the appellant. -/
def appealSuspends (irreparableOrManifestlyExcessiveHarm : Bool) : Bool := irreparableOrManifestlyExcessiveHarm

/-- Source: DL 217/2015 [decreto] art. 56 n.º 7 (vigor 2026-11-12). Negotiating the level of charges between
applicants and the manager is allowed only under AMT supervision. -/
def chargeNegotiationAllowed (underAmtSupervision : Bool) : Bool := underAmtSupervision

/-- Source: DL 217/2015 [decreto] art. 56 n.º 16 (vigor 2026-11-12). On appeal against a refusal or the conditions of
a capacity offer, the AMT either confirms the decision or orders it altered under its guidelines. -/
inductive AppealOutcome
  | confirm
  | alterAccordingToGuidelines
  deriving DecidableEq, Repr

/-! ## Article 60 -/

/-- Infractions of art. 60. -/
inductive Infraction
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w | x
  /-- n.º 2: breach of information duties not covered by n.º 1 -/
  | residualInfoDuty
  deriving DecidableEq, Repr

/-- Source: DL 217/2015 [decreto] art. 60 n.º 1 and n.º 2 (vigor 2019-01-01). Fine frame in euros: 10 000 to
44 800 for the alíneas a) to x) of n.º 1; 1 000 to 5 000 for the residual information duties of n.º 2. -/
def fineFrameEuros : Infraction → Nat × Nat
  | .residualInfoDuty => (1000, 5000)
  | _ => (10000, 44800)

/-- Source: DL 217/2015 [decreto] art. 60 n.º 3 (vigor 2019-01-01). Negligence is punishable; the article states no
reduction, so the frame is the same for negligent conduct. -/
def fineFrameFor (inf : Infraction) (_negligent : Bool) : Nat × Nat := fineFrameEuros inf

/-- Source: DL 217/2015 [decreto] art. 60 n.º 1 and n.º 2 (vigor 2019-01-01). A fine in euros is within the frame. -/
def fineWithinFrame (inf : Infraction) (euros : Nat) : Bool :=
  (fineFrameEuros inf).1 ≤ euros && euros ≤ (fineFrameEuros inf).2

theorem art60_frames_disjoint (inf : Infraction) (h : inf ≠ .residualInfoDuty) :
    (fineFrameEuros .residualInfoDuty).2 < (fineFrameEuros inf).1 := by
  cases inf <;> simp [fineFrameEuros] at *

/-- Alíneas d) and i) of n.º 1 have the same frame and, as worded, the same object. -/
theorem art60_d_eq_i : fineFrameEuros .d = fineFrameEuros .i := rfl

theorem art60_frame_ordered (inf : Infraction) : (fineFrameEuros inf).1 ≤ (fineFrameEuros inf).2 := by
  cases inf <;> simp [fineFrameEuros]

/-! ## Article 62 -/

/-- Source: DL 217/2015 [decreto] art. 62 (vigor 1900-01-01). Proceeds of fines (cents): 40 % to the authority
applying the fine (own revenue), 60 % to the State (the remainder if not exactly divisible). -/
def authorityShare (total : Int) : Int := total * 40 / 100

def stateShare (total : Int) : Int := total - authorityShare total

theorem art62_split_exact (t : Int) : authorityShare t + stateShare t = t := by
  unfold stateShare authorityShare; omega

theorem art62_state_ge_authority (t : Int) (h : 0 ≤ t) : authorityShare t ≤ stateShare t := by
  unfold stateShare authorityShare; omega

/-! ## Theorems -/

theorem art32_n13_earlier (p d : Date) (h : essentialChangePublishedInTime p d = true) :
    p ≤ subMonths d 3 := by simpa [essentialChangePublishedInTime] using h

/-- A transfer always has both consequences; non-transfer has none. -/
theorem art38_transfer_effect (u : CapacityUse) :
    (transferEffect u).void = isTransfer u ∧ (transferEffect u).applicantExcluded = isTransfer u := by
  unfold transferEffect; cases h : isTransfer u <;> simp

/-- A railway undertaking using capacity for a non-undertaking applicant is not a transfer. -/
theorem art38_n3_not_transfer (u : CapacityUse) (h1 : u.userIsRailwayUndertaking = true)
    (h2 : u.applicantIsRailwayUndertaking = false) : isTransfer u = false := by
  simp [isTransfer, h1, h2]

/-- Differences between the two readings of art. 42 n.º 9: a 20-year agreement for non-specialised infrastructure,
justified under n.º 8 but with no exceptional circumstances. -/
theorem art42_readings_differ :
    ∃ a : FrameworkAgreement, durationOk true a ≠ durationOk false a := by
  refine ⟨⟨true, true, true, 20, true, false, false, true, true⟩, ?_⟩
  decide

/-- Under both readings, up to five years needs nothing further. -/
theorem art42_five_years_free (cap : Bool) (a : FrameworkAgreement) (h : a.years ≤ 5) :
    durationOk cap a = true := by simp [durationOk, h]

/-- Under the cap reading, above 15 years requires the exceptional circumstances. -/
theorem art42_above15_needs_exception (a : FrameworkAgreement) (h : 15 < a.years)
    (ok : durationOk true a = true) : a.exceptionalCircumstances = true := by
  have : ¬ a.years ≤ 5 := by omega
  have h2 : ¬ a.years ≤ 15 := by omega
  simp [durationOk, this, h2] at ok
  exact ok.2

/-- An unexplained agreement above five years is invalid under both readings. -/
theorem art42_above5_needs_justification (cap : Bool) (a : FrameworkAgreement) (h : 5 < a.years)
    (nj : a.justifiedByContractsOrInvestment = false) : durationOk cap a = false := by
  have : ¬ a.years ≤ 5 := by omega
  cases cap <;> by_cases h2 : a.years ≤ 15 <;> simp [durationOk, this, h2, nj]

/-- Art. 51 n.º 3/4: suspension only happens on a failure, and an approved exception for a non-attributable
reason always prevents it. -/
theorem art51_suspension_needs_failure (a b c d e : Bool) (h : chargesSuspended a b c d e = true) :
    a = true ∨ b = true := by
  cases a <;> cases b <;> simp_all [chargesSuspended]

theorem art51_exception_prevents (a b d e : Bool) (h : d = true ∨ e = true) :
    chargesSuspended a b true d e = false := by
  cases a <;> cases b <;> cases d <;> cases e <;> simp_all [chargesSuspended]

/-- Congestion is required for surrender under art. 52 n.º 2. -/
theorem art52_needs_congestion (n : Nat) (x : Bool) : mustRequireSurrender false n x = false := by
  simp [mustRequireSurrender]

/-- Art. 56 n.º 9: the maximum total is 45 business days, never more. -/
theorem art56_n9_max (b : Bool) (n : Nat) : informationDeadline b n ≤ 45 := by
  unfold informationDeadline; split <;> omega

/-- Art. 32 n.º 9 and 10: ETCS differentiation never applies to a specified line used by an ETCS train. -/
theorem art32_etcs_not_for_specified (r1 r2 : Int) :
    etcsDifferentiationAllowed true true r1 r2 = false := by
  simp [etcsDifferentiationAllowed]

/-- A surcharge never takes charges above full cost. -/
theorem art32_surcharge_bounded (m a : Bool) (f c s : Int) (h : surchargeAllowed m a f c s = true) :
    c + s ≤ f := by
  simp [surchargeAllowed] at h
  omega

example : fineWithinFrame .a 10000 = true := by simp [fineWithinFrame, fineFrameEuros]
example : fineWithinFrame .residualInfoDuty 5001 = false := by simp [fineWithinFrame, fineFrameEuros]
example : subMonths ⟨2027, 3, 31⟩ 1 = ⟨2027, 2, 28⟩ := by decide

end Law.Acts.DL_217_2015.P002
