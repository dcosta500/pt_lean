import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1880: DRR 21/1987/M anexo (Caniçal free zone licences), DRR 6/2011/A (Azores projects of regional
# interest, PIR), Lei 67/2003 (temporary protection), Lei 40/2007 art. 12 (associations "na hora"), Lei 3/2009
# (former combatants' pension benefits), Lei 6/2015 arts. 6-10 (simple road fuels: supervision, coimas)

## Articles formalized
* DRR 21/1987/M anexo art. 8 (5-year minimum term, extensions >= 2 years asked >= 6 months ahead, all fees due on
  early stop), art. 10 (fee collection schedule, ZFI pro rata and monthly instalments, 30-day cure, refund,
  consequences of non-payment), art. 13 (6-month continuity window or free reversion), art. 14 (licence conditions,
  6-month start for international services), art. 17 (8-day opinions, then submission), art. 33 (fine frame 1/12 to
  12/12 of the annual fee, 30 days voluntary payment).
* DRR 6/2011/A art. 2 (PIR access: 5 000 000 EUR threshold, island halving, Terceira until 2019-12-31, 5-of-7
  domains, strategic route 2-of-4), art. 3 n.º 1 (30 working days), art. 6 (20 / 15 working days, archiving,
  extension), art. 7 n.º 3 (5 working days), art. 9 n.º 2-3 (180-day lapse, loss of status), art. 10 n.os 3-5.
* Lei 67/2003 art. 2 f) (unaccompanied minor), art. 6 (exclusion; serious crime = prison > 3 years), art. 7
  (1 year + 6-month automatic extensions up to 1 year; further only by Council decision).
* Lei 40/2007 art. 12 (24-hour follow-up duties; paper documents only without electronic archive).
* Lei 3/2009 art. 5 (7 % of the social pension per year, 1/12 per month, 14 monthly amounts paid in October),
  art. 6 (eligibility for the lifetime increase), art. 8 (112,50 / 150 / 225 EUR supplement), art. 12 (conditions at
  the due date, age-65 presumption, due on 1 October).
* Lei 6/2015 art. 6 n.os 3-4 (60 days after month end; report by end of Q1), art. 7 (coima frames, negligence
  halves), art. 9 (destination of coimas), art. 10 (evaluation within 3 years of entry into force).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Fractions kept exact by scaling (`...X12` = twelfths of a cent).
* Working-day counts (DRR 6/2011/A) and hours (Lei 40/2007) are inputs counted by the caller; we compare with the
  limit. Month periods use `addMonths` (same day, clamped to month end); day periods exclude the start day.
* DRR 21/1987/M art. 8 n.º 2 "todas as taxas devidas pela totalidade desse prazo": annual fees for every licensed
  year plus every extension already granted, regardless of the years actually used.
* DRR 21/1987/M art. 10 n.os 5-6: n.º 6 (caducidade on non-payment) is read as operating after the 30-day cure of
  n.º 5 has failed; read on its own, one late instalment would already end the authorisation and make n.º 5 moot.
* DRR 6/2011/A art. 9 n.º 2 "decorridos 180 dias sobre a sua comunicação": lapse from the day after comm + 180.
* Lei 3/2009 art. 5: the 7 %-of-social-pension figure (per year of service, 1/12 per month) is read as a monthly
  amount and the October payment as 14 times it ("correspondendo a 14 mensalidades").
* Lei 67/2003 art. 7 n.º 1: "prorrogada por períodos de seis meses, até ao limite máximo de um ano" bounds the
  extensions (at most two), so the automatic maximum is 24 months.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* DRR 6/2011/A art. 2 n.º 1 a) requires an investment «superior a 5 000 000 de euros» and n.º 3
  opens the strategic route to projects «com um valor de investimento inferior ao limite»: a project
  of exactly the limit fits neither route, however strategic (`pir_gap_at_threshold`). Both
  expressions exclude the limit itself, and n.os 2 and 5 only halve the limit, so the gap moves with
  it.

## Notes (not findings)
* DRR 21/1987/M art. 14 n.º 3 says "Sem prejuízo do disposto no n.º 2 do artigo 10.º", which the DB shows as revoked:
  harmless dead reference.
* DRR 21/1987/M art. 10 n.º 6 says "taxa atual anual": drafting slip for "taxa anual".
* DRR 6/2011/A art. 9 n.º 3 is truncated in the DB ("a perda do respetiv"); read as loss of PIR status, which art. 10
  n.º 4 confirms ("perda do estatuto PIR").
* Lei 3/2009 art. 8 n.º 4 a) "até 11 meses" is read for a positive bonification; the bands cover every whole month.
* Lei 6/2015 art. 10: the law entered into force on 2015-01-17 (art. 11 n.º 1, publication 2015-01-16), so the
  evaluation was due by 2018-01-17 (`evaluation_deadline_date`).

## Left out
DRR 21/1987/M art. 17 n.os 1, 5-6 (contents of the application: list), fee amounts (Portaria, art. 9 n.º 2).
DRR 6/2011/A art. 3 n.º 2, art. 6 n.os 1-2, art. 7 n.os 1-2, art. 9 n.os 1, 4, art. 10 n.os 1-2 (competences,
contents, effects without a decidable condition). Lei 67/2003 art. 2 a)-e), g)-h) (definitions without a number),
art. 6 n.os 2-4, 6-7 (judgment, competence, appeal). Lei 3/2009 art. 8 n.os 1-2 (principle). Lei 6/2015 art. 6
n.os 1, 2, 5 (competences); art. 7 n.º 3 attenuation is left to DL 433/82 (not read here).
-/

namespace Law.Acts.Varios.P1880

open Law
open Law.Prazos (mesesAntes)

/-- Add `k` months to a date, keeping the day and clamping it to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## DRR 21/1987/M anexo -/

/-- Source: DRR 21/1987/M [anexo] art. 8 n.º 1 (vigor 1900-01-01). The initial licence term is at least five years. -/
def initialTermValid (years : Nat) : Bool := 5 ≤ years

/-- Source: DRR 21/1987/M [anexo] art. 8 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. An extension is for at least two years and must be requested at
least six months before the end of the current term. -/
def extensionValid (years : Nat) (request termEnd : Date) : Bool :=
  decide (2 ≤ years) && decide (request ≤ mesesAntes termEnd 6)

/-- Request of 31 August for a term on 28 February: the last day was 28 August. -/
example : extensionValid 2 ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DRR 21/1987/M [anexo] art. 8 n.º 2 (vigor 1900-01-01). On total and definitive early stop, the concessionaire is owed the annual fees for the whole licensed term and for the extensions already granted. -/
def feesOwedOnEarlyStop (annualFee : Cents) (licensedYears grantedExtensionYears : Nat) : Cents :=
  annualFee * ((licensedYears + grantedExtensionYears : Nat) : Int)

/-- Stopping early never reduces what is owed: the amount does not depend on the years actually used. -/
theorem early_stop_no_reduction (fee : Cents) (lic ext : Nat) (h : 0 ≤ fee) :
    fee * (lic : Int) ≤ feesOwedOnEarlyStop fee lic ext := by
  unfold feesOwedOnEarlyStop Cents at *
  have : (lic : Int) ≤ ((lic + ext : Nat) : Int) := by omega
  exact Int.mul_le_mul_of_nonneg_left this h

/-- Holder category in DRR 21/1987/M art. 10. -/
inductive Holder | zfi | other
  deriving DecidableEq, Repr

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 1 b) (vigor 2024-02-03). Annual operating fee charged on issue of the licence, in twelfths of a cent: ZFI pro rata the months of validity in the calendar year (i); others a full first year (ii). -/
def firstOperatingFeeX12 (h : Holder) (annualFee : Cents) (monthsInYear : Nat) : Int :=
  match h with
  | .zfi => annualFee * (min monthsInYear 12 : Nat)
  | .other => annualFee * 12

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 1 c) (vigor 2024-02-03). Due date of the next annual fee: ZFI in January of each year (i); others twelve months after the previous due date (ii). -/
def nextFeeDue (h : Holder) (prevDue : Date) : Date :=
  match h with
  | .zfi => ⟨prevDue.y + 1, 1, 1⟩
  | .other => addMonths prevDue 12

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 4 (vigor 2024-02-03). ZFI holders pay in equal monthly instalments (twelfths of the annual fee) by the last day of the month concerned. -/
def zfiInstalmentDue (y m : Nat) : Date := lastDay y m

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 4 (vigor 2024-02-03). Instalment for month (y, m) paid on time. -/
def zfiInstalmentOnTime (y m : Nat) (paid : Date) : Bool := decide (paid ≤ zfiInstalmentDue y m)

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 3 (vigor 2024-02-03). Refund of the installation fee when authorisation is refused for a reason not attributable to the applicant. -/
def installationRefund (refused attributableToApplicant : Bool) (paid : Cents) : Cents :=
  if refused && !attributableToApplicant then paid else 0

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 5 (vigor 2024-02-03). A missed ZFI instalment makes the following ones fall due if it is not paid within 30 days of the notification. -/
def remainingAccelerated (missed : Bool) (notified : Date) (cured : Option Date) : Bool :=
  missed && match cured with
    | none => true
    | some p => decide (notified.addDays 30 < p)

/-- Consequence of non-payment of the annual fee (DRR 21/1987/M art. 10 n.os 6-7). -/
inductive NonPayment
  | lapseAndEnforcement          -- ZFI: authorisation lapses, enforced collection starts
  | suspendedThenLapse           -- others: suspended until enforcement ends, then declared lapsed
  | suspendedThenContinue        -- others: suspended, holder asked to continue
  deriving DecidableEq, Repr

/-- Source: DRR 21/1987/M [anexo] art. 10 n.º 6 (vigor 2024-02-03). ZFI: lapse of the authorisation and coercive collection of all sums owed. Source: DRR 21/1987/M [anexo] art. 10 n.º 7 (vigor 2024-02-03). Others: suspension until coercive collection ends, then lapse unless the holder asks for continuity. -/
def nonPaymentEffect (h : Holder) (holderRequestsContinuity : Bool) : NonPayment :=
  match h with
  | .zfi => .lapseAndEnforcement
  | .other => if holderRequestsContinuity then .suspendedThenContinue else .suspendedThenLapse

theorem zfi_first_fee_le_full (fee : Cents) (h : 0 ≤ fee) (k : Nat) :
    firstOperatingFeeX12 .zfi fee k ≤ firstOperatingFeeX12 .other fee 0 := by
  unfold firstOperatingFeeX12 Cents at *
  have : ((min k 12 : Nat) : Int) ≤ 12 := by omega
  exact Int.mul_le_mul_of_nonneg_left this h

/-- What happens when a licence ends (DRR 21/1987/M art. 13). -/
inductive EndOfLicence | thirdPartyLicensing | freeReversion | pending
  deriving DecidableEq, Repr

/-- Source: DRR 21/1987/M [anexo] art. 13 n.os 1-3 (vigor 1900-01-01). When the licence ends (term, extensions or definitive stop), the user has six months to arrange continuity by a third party, who must then go through licensing (arts. 17 ff.); otherwise buildings and fixed installations revert free of charge, without compensation or retention. -/
def endOfLicence (ended today : Date) (thirdPartyArranged : Option Date) : EndOfLicence :=
  match thirdPartyArranged with
  | some d => if decide (d ≤ addMonths ended 6) then .thirdPartyLicensing else .freeReversion
  | none => if decide (addMonths ended 6 < today) then .freeReversion else .pending

/-- Source: DRR 21/1987/M [anexo] art. 14 n.º 2 (vigor 2016-11-24). Without conditions or deadlines in the licence, it is granted in the exact terms of the application and the term indicated there. -/
def effectiveTerm (licenceTerm : Option Nat) (requestedTerm : Nat) : Nat := licenceTerm.getD requestedTerm

/-- Source: DRR 21/1987/M [anexo] art. 14 n.º 3 (vigor 2016-11-24). An applicant may withdraw when it disagrees with new conditions or deadlines imposed. -/
def mayWithdraw (newConditionsImposed disagrees : Bool) : Bool := newConditionsImposed && disagrees

/-- Source: DRR 21/1987/M [anexo] art. 14 n.º 5 (vigor 2016-11-24). International-services licensees must start within six months of the authorising despacho, or the despacho lapses. -/
def intlServicesDespachoLapsed (despacho today : Date) (started : Option Date) : Bool :=
  match started with
  | some s => decide (addMonths despacho 6 < s)
  | none => decide (addMonths despacho 6 < today)

/-- Source: DRR 21/1987/M [anexo] art. 17 n.º 3 (vigor 2016-11-24). Consulted entities give their opinion within eight days. Source: DRR 21/1987/M [anexo] art. 17 n.º 4 (vigor 2016-11-24). The file goes to the Regional Secretary once all opinions are in or the eight days have passed. -/
def readyForDecision (allOpinionsReceived : Bool) (sent today : Date) : Bool :=
  allOpinionsReceived || decide (sent.addDays 8 < today)

/-- Source: DRR 21/1987/M [anexo] art. 17 n.º 2 (vigor 2016-11-24). The application is filed in duplicate with the concessionaire. -/
def applicationCopies : Nat := 2

/-- Fine frame in twelfths of a cent. -/
structure FrameX12 where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Source: DRR 21/1987/M [anexo] art. 33 n.º 1 (vigor 1987-09-06). Breach of licence obligations: fine from 1/12 to 12/12 of the annual operating fee (twelfths of a cent). -/
def fineFrame (annualFee : Cents) : FrameX12 := ⟨annualFee, 12 * annualFee⟩

/-- Source: DRR 21/1987/M [anexo] art. 33 n.º 2 (vigor 1987-09-06). A fine unpaid 30 days after notification goes to tax enforcement. -/
def fineToEnforcement (notified today : Date) (paid : Bool) : Bool :=
  !paid && decide (notified.addDays 30 < today)

/-- The maximum fine is the whole annual fee, twelve times the minimum. -/
theorem fine_max_is_twelve_min (fee : Cents) : (fineFrame fee).hi = 12 * (fineFrame fee).lo := rfl

/-! ## DRR 6/2011/A -/

/-- Islands of the Azores. -/
inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 2 (vigor 2015-03-03). Islands where the investment threshold is halved. -/
def smallIsland : Island → Bool
  | .santaMaria | .graciosa | .saoJorge | .pico | .faial | .flores | .corvo => true
  | _ => false

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 1 a) (vigor 2015-03-03). Base threshold: 5 000 000 EUR. -/
def baseThreshold : Cents := 500000000

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 2 (vigor 2015-03-03). Threshold halved on the listed islands. Source: DRR 6/2011/A [corpo] art. 2 n.º 5 (vigor 2015-03-03). Also halved on Terceira for applications filed until 2019-12-31. -/
def threshold (i : Island) (filed : Date) : Cents :=
  if smallIsland i || (i == .terceira && decide (filed ≤ ⟨2019, 12, 31⟩)) then baseThreshold / 2
  else baseThreshold

/-- The seven impact domains of DRR 6/2011/A art. 2 n.º 1 f). -/
structure Domains where
  tradableIntl : Bool
  tradableInnovation : Bool
  tradableDynamic : Bool
  dragChannels : Bool
  dragEndogenous : Bool
  dragValueChain : Bool
  techCooperation : Bool
  techCommonRD : Bool
  directJobs : Nat
  regionalImpact : Bool
  externalBalance : Bool
  energyManagement : Bool
  energyDiversification : Bool

def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 1 f) (vigor 2015-03-03). Number of domains with positive impact: i) one of three; ii) two of three; iii) one of two; iv) at least ten direct jobs; v); vi); vii) one of two. -/
def domainCount (d : Domains) : Nat :=
  b2n (d.tradableIntl || d.tradableInnovation || d.tradableDynamic) +
  b2n (decide (2 ≤ b2n d.dragChannels + b2n d.dragEndogenous + b2n d.dragValueChain)) +
  b2n (d.techCooperation || d.techCommonRD) +
  b2n (decide (10 ≤ d.directJobs)) +
  b2n d.regionalImpact + b2n d.externalBalance +
  b2n (d.energyManagement || d.energyDiversification)

/-- Qualitative requirements b)-e) of DRR 6/2011/A art. 2 n.º 1 (judgment inputs). -/
structure Qualitative where
  incentiveFit : Bool
  reliablePromoter : Bool
  strategicPriorities : Bool
  sustainable : Bool

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 1 (vigor 2015-03-03). General route: investment above the threshold, b)-e), and at least five domains. -/
def generalRoute (i : Island) (filed : Date) (inv : Cents) (q : Qualitative) (d : Domains) : Bool :=
  decide (inv > threshold i filed) && q.incentiveFit && q.reliablePromoter && q.strategicPriorities &&
    q.sustainable && decide (5 ≤ domainCount d)

/-- Source: DRR 6/2011/A [corpo] art. 2 n.º 3 (vigor 2015-03-03). Strategic route: investment below the threshold and at least two of: patent-based innovation, environmental interest, >= 50 % turnover outside the Region, >= 20 jobs. Source: DRR 6/2011/A [corpo] art. 2 n.º 4 (vigor 2015-03-03). Recognised by joint despacho. -/
def strategicRoute (i : Island) (filed : Date) (inv : Cents) (patent envInterest : Bool)
    (exportTurnover turnover : Cents) (jobs : Nat) (jointDespacho : Bool) : Bool :=
  decide (inv < threshold i filed) &&
    decide (2 ≤ b2n patent + b2n envInterest + b2n (decide (2 * exportTurnover ≥ turnover)) +
      b2n (decide (20 ≤ jobs))) && jointDespacho

/-- Finding: an investment of exactly the threshold fits neither route, whatever the island and the
date (the halved thresholds of n.os 2 and 5 included). -/
theorem pir_gap_at_threshold (i : Island) (filed : Date) (q : Qualitative) (d : Domains)
    (p e : Bool) (x t : Cents) (j : Nat) (jd : Bool) :
    generalRoute i filed (threshold i filed) q d = false ∧
    strategicRoute i filed (threshold i filed) p e x t j jd = false := by
  simp [generalRoute, strategicRoute]

/-- The halvings never stack: the threshold is always either 5 M EUR or 2,5 M EUR. -/
theorem threshold_two_values (i : Island) (f : Date) :
    threshold i f = 500000000 ∨ threshold i f = 250000000 := by
  unfold threshold baseThreshold; split <;> decide

/-- The Terceira reduction ended with applications filed in 2019. -/
theorem terceira_full_after_2019 (f : Date) (h : (⟨2019, 12, 31⟩ : Date) < f) :
    threshold .terceira f = baseThreshold := by
  have : ¬ (f ≤ ⟨2019, 12, 31⟩) := by
    intro h'
    have h1 : (⟨2019, 12, 31⟩ : Date).key < f.key := h
    have h2 : f.key ≤ (⟨2019, 12, 31⟩ : Date).key := h'
    omega
  simp [threshold, smallIsland, this]

/-- Source: DRR 6/2011/A [corpo] art. 3 n.º 1 (vigor 2014-12-16). The CAA-PIR issues its proposal within 30 working days of the application. -/
def caaProposalOnTime (workingDays : Nat) : Bool := workingDays ≤ 30

/-- Outcome of a request for additional elements (DRR 6/2011/A art. 6). -/
inductive InstructionOutcome | proceeds | archived | extended
  deriving DecidableEq, Repr

/-- Source: DRR 6/2011/A [corpo] art. 6 n.º 3 (vigor 2014-12-16). SDEA may ask for additional elements within at most 20 working days. -/
def requestForElementsOnTime (workingDays : Nat) : Bool := workingDays ≤ 20

/-- Source: DRR 6/2011/A [corpo] art. 6 n.º 4 (vigor 2014-12-16). The applicant sends them within 15 working days; n.º 5: failure attributable to the applicant means archiving; n.º 6: an extension may be asked when the delay is not attributable to it. -/
def instructionOutcome (replyWorkingDays : Option Nat) (attributable extensionAsked : Bool) : InstructionOutcome :=
  match replyWorkingDays with
  | some w => if w ≤ 15 then .proceeds
              else if attributable then .archived
              else if extensionAsked then .extended else .proceeds
  | none => if attributable then .archived else if extensionAsked then .extended else .proceeds

/-- Source: DRR 6/2011/A [corpo] art. 7 n.º 3 (vigor 2014-12-16). The recognition is notified within five working days after publication in the Jornal Oficial. -/
def recognitionNotifiedOnTime (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: DRR 6/2011/A [corpo] art. 9 n.º 2 (vigor 2014-12-16). The recognition lapses automatically if, 180 days after its communication, the schedule has not started through the promoter's fault. Source: DRR 6/2011/A [corpo] art. 9 n.º 3 (vigor 2014-12-16). Breach by the promoter of a legal duty in the indispensable procedures means loss of status at any stage. -/
def pirStatusLost (communicated today : Date) (started promoterFault breachOfDuty : Bool) : Bool :=
  breachOfDuty || (!started && promoterFault && decide (communicated.addDays 180 < today))

/-- Source: DRR 6/2011/A [corpo] art. 10 n.º 3 (vigor 1900-01-01). Participating entities answer SDEA within at most ten working days. -/
def entityInfoOnTime (workingDays : Nat) : Bool := workingDays ≤ 10

/-- Source: DRR 6/2011/A [corpo] art. 10 n.º 4 (vigor 1900-01-01). Schedule breach attributable to the promoter: after notification, missing the deadline fixed by SDEA means loss of PIR status. Source: DRR 6/2011/A [corpo] art. 10 n.º 5 (vigor 1900-01-01). Follow-up ends when the project's activity starts. -/
def statusLostAfterNotice (attributable notified : Bool) (fixedDeadline : Option Date) (done : Option Date)
    (today : Date) : Bool :=
  attributable && notified && match fixedDeadline with
    | none => false
    | some dl => match done with
      | some d => decide (dl < d)
      | none => decide (dl < today)

/-- Source: DRR 6/2011/A [corpo] art. 10 n.º 5 (vigor 1900-01-01). Follow-up is active until activity starts. -/
def followUpActive (recognised activityStarted : Bool) : Bool := recognised && !activityStarted

/-! ## Lei 67/2003 -/

/-- Source: Lei 67/2003 [decreto] art. 2 f) (vigor 1900-01-01). Unaccompanied minor: third-country national or stateless person under 18 who entered without a responsible adult and is not yet in that person's care, or was abandoned after entry. -/
def unaccompaniedMinor (thirdCountryOrStateless : Bool) (age : Nat)
    (enteredWithoutAdult takenInCharge abandonedAfterEntry : Bool) : Bool :=
  thirdCountryOrStateless && decide (age < 18) &&
    ((enteredWithoutAdult && !takenInCharge) || abandonedAfterEntry)

/-- Source: Lei 67/2003 [decreto] art. 6 n.º 5 (vigor 2023-10-29). Serious common-law crime: punishable with imprisonment above three years (maximum penalty in months). -/
def seriousCommonCrime (maxPrisonMonths : Nat) : Bool := 36 < maxPrisonMonths

/-- Inputs for the exclusion clauses of Lei 67/2003 art. 6 n.º 1. -/
structure ExclusionFacts where
  warCrimeEtc : Bool               -- a) i), strong reasons
  seriousCrimeAbroadMaxMonths : Option Nat  -- a) ii), strong reasons, before admission
  contraryToUN : Bool              -- a) iii)
  dangerToSecurity : Bool          -- b), serious reasons
  convictedFinalMaxMonths : Option Nat      -- b), final conviction
  seriousThreat : Bool             -- b)

/-- Source: Lei 67/2003 [decreto] art. 6 n.º 1 (vigor 2023-10-29). A person is excluded from temporary protection if any clause applies; "crime grave" read with n.º 5. -/
def excluded (f : ExclusionFacts) : Bool :=
  f.warCrimeEtc || (f.seriousCrimeAbroadMaxMonths.map seriousCommonCrime).getD false || f.contraryToUN ||
    f.dangerToSecurity || (f.convictedFinalMaxMonths.map seriousCommonCrime).getD false || f.seriousThreat

theorem three_years_not_serious : seriousCommonCrime 36 = false := rfl

/-- Source: Lei 67/2003 [decreto] art. 7 n.º 1 (vigor 2025-02-27). One year, automatically extendable by six-month periods up to one year (at most two extensions); n.º 2: beyond that only by Council decision, for the period it sets. Total months. -/
def protectionMonths (autoExtensions : Nat) (councilMonths : Nat) : Nat :=
  12 + 6 * min autoExtensions 2 + councilMonths

theorem automatic_max_24 (k : Nat) : protectionMonths k 0 ≤ 24 := by
  unfold protectionMonths; omega

/-! ## Lei 40/2007 -/

/-- Source: Lei 40/2007 [corpo] art. 12 n.os 1-2 (vigor 1900-01-01). The registry's follow-up duties (and the sending of documents) must be done within 24 hours of the end of the procedure. -/
def followUpOnTime (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 24

/-- Source: Lei 40/2007 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The documents of art. 7 n.º 1 g) are sent to the commercial registry only where electronic archiving is not ensured. -/
def mustSendDocuments (electronicArchive : Bool) : Bool := !electronicArchive

/-! ## Lei 3/2009 -/

/-- Source: Lei 3/2009 [decreto] art. 5 n.º 1 (vigor 2021-01-01). Special complement: 7 % of the social pension per year of service, one twelfth of that per month. Months of service in; result in units of 10⁻⁵ cent / 12 (exact). -/
def complementMonthlyX12 (socialPension : Cents) (serviceMonths : Nat) : Int :=
  socialPension * 7000 * serviceMonths

/-- Source: Lei 3/2009 [decreto] art. 5 n.º 2 (vigor 2021-01-01). Paid once a year in October, equal to 14 monthly amounts. -/
def complementAnnualX12 (socialPension : Cents) (serviceMonths : Nat) : Int :=
  14 * complementMonthlyX12 socialPension serviceMonths

/-- A full year counts exactly 7 %: twelve months equal one year. -/
theorem year_equals_twelve_months (ps : Cents) (y : Nat) :
    complementMonthlyX12 ps (12 * y) = 12 * (ps * 7000 * y) := by
  unfold complementMonthlyX12; push_cast; rw [Int.mul_comm 12 (ps * 7000 * (y : Int))]; simp only [Int.mul_assoc, Int.mul_comm 12 (y : Int)]

/-- Source: Lei 3/2009 [decreto] art. 6 (vigor 1900-01-01). Lifetime increase: a) social-security pensioners who paid contributions under DL 311/97; b) CGA pensioners with service in special conditions counted until 2004-07-02 or later upon payment of quotas. -/
def lifetimeIncreaseEligible (ssPensionerPaidDL311 : Bool) (cgaSpecialService : Bool)
    (countedOn : Option Date) (quotasPaid : Bool) : Bool :=
  ssPensionerPaidDL311 ||
    (cgaSpecialService && match countedOn with
      | some d => decide (d ≤ ⟨2004, 7, 2⟩) || quotasPaid
      | none => false)

/-- Source: Lei 3/2009 [decreto] art. 8 n.º 4 (vigor 2026-01-01). Annual special supplement by months of bonification: up to 11 → 112,50 EUR; 12-23 → 150 EUR; 24 or more → 225 EUR. -/
def supplementAmount (bonusMonths : Nat) : Cents :=
  if bonusMonths ≤ 11 then 11250 else if bonusMonths ≤ 23 then 15000 else 22500

/-- Source: Lei 3/2009 [decreto] art. 8 n.º 3 (vigor 2026-01-01). Beneficiaries: invalidity or old-age pensioners (retired) among art. 2 combatants without the benefits of arts. 5-7; n.º 5: paid yearly in October. -/
def supplementEligible (pensioner hasEarlierBenefits : Bool) : Bool := pensioner && !hasEarlierBenefits

theorem supplement_monotone (a b : Nat) (h : a ≤ b) : supplementAmount a ≤ supplementAmount b := by
  unfold supplementAmount
  split <;> split <;> (try split) <;> (try split) <;> first | decide | omega

/-- Source: Lei 3/2009 [decreto] art. 12 n.º 3 (vigor 1900-01-01). For beneficiaries of art. 2 d)-e), old-age pensioner status is presumed from age 65, unless proven earlier by the paying entity. -/
def pensionerForSupplement (isArt2DorE : Bool) (age : Nat) (provenPensioner : Bool) : Bool :=
  provenPensioner || (isArt2DorE && decide (65 ≤ age))

/-- Source: Lei 3/2009 [decreto] art. 12 n.º 1 (vigor 1900-01-01). At the due date the combatant must be a pensioner (unless the benefit is the free counting of service time) and have applied; n.º 2: no recognition before MDN certification of the service time. -/
def benefitRight (pensioner freeCountingOnly applied certified : Bool) : Bool :=
  (pensioner || freeCountingOnly) && applied && certified

/-- Source: Lei 3/2009 [decreto] art. 12 n.º 5 (vigor 1900-01-01). The cash benefits fall due in full on 1 October. -/
def benefitDueDate (year : Nat) : Date := ⟨year, 10, 1⟩

/-! ## Lei 6/2015 -/

/-- Source: Lei 6/2015 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Filling stations send the monthly data within 60 days after the end of the month. -/
def monthlyReportDeadline (y m : Nat) : Date := (lastDay y m).addDays 60

/-- Source: Lei 6/2015 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The annual report is due by the end of the first quarter of the following year. -/
def annualReportDeadline (year : Nat) : Date := ⟨year + 1, 3, 31⟩

/-- Offender type in Lei 6/2015 art. 7. -/
inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- Coima frame in half-cents (so halving stays exact). -/
structure FrameX2 where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Source: Lei 6/2015 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Coima 6 000-20 000 EUR (natural) or 20 000-60 000 EUR (legal persons). Source: Lei 6/2015 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Negligence halves both limits. In half-cents. -/
def coimaFrame (p : Person) (negligent : Bool) : FrameX2 :=
  let (a, b) : Int × Int := match p with
    | .natural => (600000, 2000000)
    | .legal => (2000000, 6000000)
  if negligent then ⟨a, b⟩ else ⟨2 * a, 2 * b⟩

/-- Source: Lei 6/2015 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Attempt is punished within the frame of the completed offence, specially attenuated (attenuation per DL 433/82, n.º 4). -/
def attemptFrame (p : Person) : FrameX2 := coimaFrame p false

/-- A negligent legal person's maximum exceeds an intentional natural person's maximum, and the frames overlap. -/
theorem negligent_legal_vs_natural :
    (coimaFrame .legal true).hi > (coimaFrame .natural false).hi ∧
    (coimaFrame .legal true).lo ≤ (coimaFrame .natural false).hi := by decide

/-- Who applied the coima (Lei 6/2015 art. 9). -/
inductive Authority | mayor | dgeg
  deriving DecidableEq, Repr

/-- Shares of a coima, in milli-percent. -/
structure Split where
  municipality : Rate
  state : Rate
  inspector : Rate
  dgeg : Rate
  supervisor : Rate
  deriving DecidableEq, Repr

/-- Source: Lei 6/2015 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Coimas applied by the mayor go wholly to the municipality. Source: Lei 6/2015 [corpo] art. 9 n.º 2 (vigor 1900-01-01). DGEG coimas: 60 % State, 20 % inspecting entity, 10 % DGEG, 10 % supervisor. -/
def coimaSplit : Authority → Split
  | .mayor => ⟨100000, 0, 0, 0, 0⟩
  | .dgeg => ⟨0, 60000, 20000, 10000, 10000⟩

theorem split_complete (a : Authority) :
    let s := coimaSplit a
    s.municipality + s.state + s.inspector + s.dgeg + s.supervisor = 100000 := by
  cases a <;> decide

/-- Source: Lei 6/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 11/2015 of 2015-01-16, DB row header). -/
def entryIntoForce : Date := (⟨2015, 1, 16⟩ : Date).addDays 1

/-- Source: Lei 6/2015 [corpo] art. 10 (vigor 1900-01-01). The supervisor evaluates the law's effects within three years of its entry into force. -/
def evaluationDeadline : Date := addMonths entryIntoForce 36

theorem evaluation_deadline_date : evaluationDeadline = ⟨2018, 1, 17⟩ := by decide +kernel

end Law.Acts.Varios.P1880
