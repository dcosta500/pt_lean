import Law.Common
import Law.Prazos.Counting

/-!
# DL 291/2007 (seguro obrigatório de responsabilidade civil automóvel), batch 013

## Articles formalized
1.º-A (scope: speed and weight thresholds, wheelchairs, "circulação"), 5 (State of the risk for exported or imported
vehicles, 30 days), 12 (minimum insured capital), 14 (exclusions), 18 (special acceptance conditions, three
refusals, 6 months to 3 years suspension), 20 (claims-history declaration: 15 days, 5 years, 30 days notice),
21 (alienation of the vehicle: end of cover, 24 h notice, compensation), 29 (insurance certificates: 60 days, 90
days, 5 working days, payment before issue), 32 (scope of the claims-settlement chapter, 60 days for goods),
34 (8-day notice, penalty), 36 (deadlines for material damage, halving and doubling), 37 (deadlines for bodily
injury, 90-day cap), 39 (reasonable proposal for bodily injury, rate of interest, 3 months of future losses),
41 (total loss), 43 (payment in 8 working days, interest at twice the legal rate), 49 (FGA cover, significant
bodily injury), 50 (well-founded conflict FGA/insurer, 25 % increment), 57.º-D (claims against an insurer in
insolvency seated in another Member State, 3 months), 57.º-E (reimbursement within 6 months), 60 (advances to the
FGA up to 10 %), 64 (who must be sued, coima 200-2000 €, income basis), 71 (FGA answer in 2 months, subsidiarity),
74 (accidents abroad, 2 months to identify the insurer), 76 (information kept for 7 years).

## Modelling choices and readings
* Money is in cents, rates in milli-percent (`Law.Common`). Periods are kept symbolic (`Period`): the counting of
  calendar or working days is not done here. Facts left to judgment are named `Bool` inputs.
* 1.º-A: the trailers "ainda que não atrelados" are in scope when the towing vehicle is (`trailerOfInScope`).
* 12 / 32 n.º 1 / 64 n.º 1: "dentro do capital mínimo" and "danos indemnizáveis totais excedam o capital mínimo" are
  read per category (bodily against 6 450 000 €, material against 1 300 000 €). The other reading, the sum against
  the sum of both capitals, differs in exact cases (`capital_leituras_diferem`).
* 21 n.º 3: "montante do prémio correspondente ao período" is read pro rata temporis by days.
* 34 n.º 1 a): the 8 days run from the occurrence, or from knowledge of it if later.
* 36: the deadlines of n.º 1 b) to e) are in working days counted from the end of the 2-day period of a) (d) counts
  from the conclusion of the peritagens). Halving (n.º 6 a)) and doubling (n.º 6 b)) commute on every one of these
  deadlines (`ajuste_comuta`). Suspension for suspected fraud (n.º 8) is modelled as "no running deadline".
* 37 n.º 3: the art. 36 deadlines are counted from the claim; the doubling of 36 n.º 6 b) is capped at 90. If the
  90 are working days, as the doubled deadlines are, the cap never bites (`teto90_inutil_em_dias_uteis`); it only
  matters if the 90 are calendar days. Not claimed as a finding: the text does not say which unit applies.
* 39 n.º 3 against 38 n.º 3: following the TIAIPDC system lowers the interest from twice the legal rate to the legal
  rate (`taxa_tabela_metade`).
* 41 n.º 1 c): age in whole days; "menos ou mais de dois anos" leaves a vehicle exactly two years old in neither
  branch. We return `none` for that day (first reading of the finding below).
* 50: the increment of 25 % applies to the interest only ("incrementados estes últimos em 25 %").
* 57.º-D: partially quantified damage satisfies both n.º 3 a) iii) and b) iv); n.º 5 sends it to a)
  (`art57D_parcial_proposta`).

## Findings
* 41 n.º 1 c): depends on the reading. The threshold is 100 % or 120 % «consoante se trate
  respectivamente de um veículo com menos ou mais de dois anos».
  - Exactly two years is a case of its own, with the age in whole days: on that day the vehicle has
    no threshold (`perda_total_idade_dois_anos_lacuna`).
  - The two years end only at the end of that day (Código Civil art. 279 c), «termina às 24 horas do
    dia que corresponda»): until then the vehicle has less than two years, and afterwards more. No
    defect. No theorem encodes this reading.

## Left out
The content of the certificates (29 n.ºs 2, 4-8, 11-14), regulatory powers (29 n.º 13, 76 n.º 7), the information duties
of 41 n.º 4 and 71 n.º 2, the register contents of 76 n.ºs 1-4 and 6, the five-yearly revision of 12 n.º 3
(no amount given). Art. 20 n.º 1 ends in an incomplete clause ("ou, na ausência desses acidentes.") in the DB text;
only the 15 days and 5 years are encoded.
-/

namespace Law.Acts.DL_291_2007.P013

open Law

/-- A period as the statute states it (counting rules are not applied here). -/
inductive Period where
  | days (n : Nat)
  | workingDays (n : Nat)
  | months (n : Nat)
  | years (n : Nat)
  | hours (n : Nat)
  deriving DecidableEq, Repr

/-! ## Art. 1.º-A — scope -/

structure Vehicle where
  motorised : Bool          -- "acionável por uma força mecânica"
  onRails : Bool
  maxDesignSpeedKmh : Nat
  netWeightKg : Nat
  wheelchairForDisabled : Bool
  deriving Repr

/-- Source: DL 291/2007 [corpo] art. 1-A n.º 1 (vigor 1900-01-01). Speed > 25 km/h, or weight > 25 kg and speed > 14 km/h; not on rails; wheelchairs excluded (n.º 2). -/
def inScope (v : Vehicle) : Bool :=
  v.motorised && !v.onRails && !v.wheelchairForDisabled &&
  (decide (v.maxDesignSpeedKmh > 25) || (decide (v.netWeightKg > 25) && decide (v.maxDesignSpeedKmh > 14)))

/-- Source: DL 291/2007 [corpo] art. 1-A n.º 1 (vigor 1900-01-01). A trailer, coupled or not, follows its towing vehicle. -/
def trailerOfInScope (towing : Vehicle) : Bool := inScope towing

/-- Source: DL 291/2007 [corpo] art. 1-A n.º 3 (vigor 1900-01-01). In circulation iff used consistently with its usual transport function; terrain and parked/moving are irrelevant. -/
def inCirculation (usedAsTransport : Bool) (_parked : Bool) (_offRoad : Bool) : Bool := usedAsTransport

theorem slow_never_in_scope (v : Vehicle) (h : v.maxDesignSpeedKmh ≤ 14) : inScope v = false := by
  simp [inScope]; exact fun _ _ _ => ⟨by omega, fun _ => by omega⟩

/-- Between 15 and 25 km/h scope turns on the 25 kg weight cliff. -/
theorem weight_cliff :
    inScope ⟨true, false, 20, 25, false⟩ = false ∧ inScope ⟨true, false, 20, 26, false⟩ = true := by decide

/-! ## Art. 5 — State of the risk -/

inductive RiskState | registration | destination deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 5 n.º 1 (vigor 2025-03-25). The destination State may be chosen only for 30 days from acceptance of delivery; otherwise the State of registration. n.º 2 extends this to vehicles coming from a Member State. -/
def riskState (choosesDestination : Bool) (daysSinceAcceptance : Nat) : RiskState :=
  if choosesDestination && daysSinceAcceptance < 30 then .destination else .registration

/-- Source: DL 291/2007 [corpo] art. 5 n.º 3 (vigor 2025-03-25). The FGA pays for accidents of such vehicles within the 30 days when circulation is not insured. -/
def fgaCoversTransit (daysSinceAcceptance : Nat) (insured : Bool) : Bool :=
  decide (daysSinceAcceptance < 30) && !insured

/-! ## Art. 12 — minimum capital -/

/-- Source: DL 291/2007 [corpo] art. 12 n.º 1 a) (vigor 2025-03-25). 6 450 000 € per accident for bodily injury. -/
def capitalBodily : Cents := 645000000

/-- Source: DL 291/2007 [corpo] art. 12 n.º 1 b) (vigor 2025-03-25). 1 300 000 € per accident for material damage. -/
def capitalMaterial : Cents := 130000000

/-- Per-category reading: every category within its capital. -/
def withinCapital (bodily material : Cents) : Bool :=
  decide (bodily ≤ capitalBodily) && decide (material ≤ capitalMaterial)

/-- Global reading: the total within the sum of both capitals. -/
def withinCapitalGlobal (bodily material : Cents) : Bool :=
  decide (bodily + material ≤ capitalBodily + capitalMaterial)

theorem capital_leituras_diferem :
    withinCapital 0 200000000 = false ∧ withinCapitalGlobal 0 200000000 = true := by decide

theorem capital_porCategoria_implica_global (b m : Cents) (h : withinCapital b m = true) :
    withinCapitalGlobal b m = true := by
  simp only [withinCapital, withinCapitalGlobal, capitalBodily, capitalMaterial, Bool.and_eq_true,
    decide_eq_true_eq, Cents] at *; omega

/-! ## Art. 14 — exclusions -/

structure Victim where
  isResponsibleDriver : Bool
  isPolicyholder : Bool
  isInsuredCoOwner : Bool                -- c): any person whose liability is covered
  isCompanyOrRepresentativeOfLiable : Bool   -- d), in the exercise of functions
  spouseAscendantDescendantAdopted : Bool    -- e), of a) to c)
  otherRelativeUpTo3rdDegree : Bool          -- e), of a) to c)
  cohabitsOrDependent : Bool
  derivedClaimUnderCC495_496_499 : Bool      -- f)
  passengerCarriedIllegally : Bool           -- g)
  deriving Repr

/-- Source: DL 291/2007 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Persons whose material damage is excluded; other relatives up to the 3rd degree only when cohabiting or dependent. -/
def materialDamageExcluded (v : Victim) : Bool :=
  v.isResponsibleDriver || v.isPolicyholder || v.isInsuredCoOwner || v.isCompanyOrRepresentativeOfLiable ||
  v.spouseAscendantDescendantAdopted || (v.otherRelativeUpTo3rdDegree && v.cohabitsOrDependent) ||
  v.derivedClaimUnderCC495_496_499 || v.passengerCarriedIllegally

/-- Source: DL 291/2007 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Bodily injury of the responsible driver (and damage derived from it) is excluded; other victims' bodily injury is not excluded by this article. -/
def bodilyInjuryExcluded (v : Victim) : Bool := v.isResponsibleDriver

/-- Source: DL 291/2007 [corpo] art. 14 n.º 3 (vigor 1900-01-01). On death of a person in n.º 2 e) or f), no compensation goes to the person responsible for the accident. -/
def deathCompensationToResponsibleExcluded (deceasedInEorF : Bool) (claimantIsResponsible : Bool) : Bool :=
  deceasedInEorF && claimantIsResponsible

inductive DamageKind | ownVehicle | carriedGoods | loadingToThirdParties | nuclear | sportsEvent | other
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Excluded damage; damage at sports events is covered only by an art. 8 insurance. -/
def kindExcluded (k : DamageKind) (art8Insurance : Bool) : Bool :=
  match k with
  | .sportsEvent => !art8Insurance
  | .other => false
  | _ => true

/-! ## Art. 18 — special acceptance conditions -/

/-- Source: DL 291/2007 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The proponent may go to the ISP after at least three refusals. -/
def mayApplyToISP (refusals : Nat) : Bool := decide (3 ≤ refusals)

/-- Source: DL 291/2007 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Suspension of the motor-liability line for an insurer that refuses: 6 months to 3 years. -/
def suspensionMonthsValid (months : Nat) : Bool := decide (6 ≤ months) && decide (months ≤ 36)

/-- Source: DL 291/2007 [corpo] art. 18 n.º 3 (vigor 1900-01-01). No intermediary and no commission in such contracts. -/
def commissionAllowed (underArt18 : Bool) : Bool := !underArt18

/-! ## Art. 20 — claims-history declaration -/

/-- Source: DL 291/2007 [corpo] art. 20 n.º 1 (vigor 2025-03-25). Delivered within 15 days of the request, covering the last 5 years of the contract. -/
def historyDeadline : Period := .days 15
def historyCoverageYears : Nat := 5

/-- Source: DL 291/2007 [corpo] art. 20 n.º 3 (vigor 2025-03-25). When the insurer ends the contract it informs the policyholder at least 30 days before. -/
def cessationNoticeOk (insurerInitiative : Bool) (daysBeforeCessation : Nat) : Bool :=
  !insurerInitiative || decide (30 ≤ daysBeforeCessation)

/-- Source: DL 291/2007 [corpo] art. 20 n.º 4 (vigor 2025-03-25). Foreign history is included if it concerns the same period and proof was delivered. -/
def includeForeignHistory (samePeriod proofDelivered : Bool) : Bool := samePeriod && proofDelivered

/-! ## Art. 21 — alienation -/

/-- Source: DL 291/2007 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The contract ends at 24:00 of the day of alienation unless used by the original policyholder for a new vehicle. Day numbers are absolute. -/
def coverEndsAfterDay (alienationDay : Nat) (reusedForNewVehicle : Bool) : Option Nat :=
  if reusedForNewVehicle then none else some alienationDay

/-- Source: DL 291/2007 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Written notice to the insurer within 24 hours. -/
def alienationNotice : Period := .hours 24

/-- Source: DL 291/2007 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Without notice the insurer gets the premium for the time from alienation to the end of the annuity (pro rata by days, in units of 1/annuityDays cent). -/
def alienationCompensation (noticeGiven : Bool) (annualPremium : Cents) (daysLeftInAnnuity : Nat) : Int :=
  if noticeGiven then 0 else annualPremium * daysLeftInAnnuity

theorem alienationCompensation_le (p : Cents) (hp : 0 ≤ p) (d annuity : Nat) (h : d ≤ annuity) (n : Bool) :
    alienationCompensation n p d ≤ p * annuity := by
  unfold alienationCompensation; split
  · exact Int.mul_nonneg hp (Int.natCast_nonneg _)
  · exact Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr h) hp

/-! ## Art. 29 — certificates -/

/-- Source: DL 291/2007 [corpo] art. 29 n.º 1 (vigor 2025-03-25). The international certificate is issued on payment, within at most 60 days of the contract. -/
def certificateDeadline : Period := .days 60

/-- Source: DL 291/2007 [corpo] art. 29 n.º 9 (vigor 2025-03-25). Validity of the provisional certificate in days: up to the 60 days of n.º 1 (n.º 3), or at most 90 if the insurer opted to issue only after fractions of at least a four-month period. -/
def provisionalValidityDays (optionN9 : Bool) : Nat := if optionN9 then 90 else 60

/-- Source: DL 291/2007 [corpo] art. 29 n.º 9 b) (vigor 2025-03-25). Under the option, the certificate is issued on request in 5 working days, free of charge. -/
def onRequestDeadline : Period := .workingDays 5

/-- Source: DL 291/2007 [corpo] art. 29 n.º 9 (vigor 2025-03-25). The option covers fractions of the premium of four months or more. -/
def fractionQualifies (fractionMonths : Nat) : Bool := decide (4 ≤ fractionMonths)

/-- Source: DL 291/2007 [corpo] art. 29 n.º 10 (vigor 2025-03-25). No proof of insurance before the premium is paid. -/
def mayIssueProof (premiumPaid : Bool) : Bool := premiumPaid

/-! ## Art. 32 — scope of the settlement chapter -/

/-- Source: DL 291/2007 [corpo] art. 32 n.º 1 (vigor 1900-01-01). The chapter does not apply when total compensable damage exceeds the minimum capital (per-category reading). -/
def chapterApplies (bodily material : Cents) : Bool := withinCapital bodily material

/-- Source: DL 291/2007 [corpo] art. 32 n.º 2 (vigor 1900-01-01). For carried goods or loss of use only arts. 38 and 40 apply, and the deadline of 36 n.º 1 e) is 60 days. -/
def responsibilityDeadline (goodsOrLossOfUse : Bool) : Period :=
  if goodsOrLossOfUse then .days 60 else .workingDays 30

/-- Source: DL 291/2007 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Deadlines may be exceeded when settlement is abroad under Portuguese law and duly justified. -/
def mayExceedDeadlines (portugueseLaw settlementAbroad justified : Bool) : Bool :=
  portugueseLaw && settlementAbroad && justified

/-! ## Art. 34 — policyholder's duties -/

/-- Source: DL 291/2007 [corpo] art. 34 n.º 1 a) (vigor 1900-01-01). The claim is notified at most 8 days from the occurrence or from knowledge of it (absolute day numbers); the latest admissible day. -/
def notificationLastDay (occurrence knowledge : Nat) : Nat := max occurrence knowledge + 8

/-- Source: DL 291/2007 [corpo] art. 34 n.º 3 (vigor 1900-01-01). If the policyholder does not report within 8 days of being notified, he owes a penalty equal to the commercial premium of the year, save non-attributable absolute impossibility. -/
def lateReportPenalty (daysAfterNotification : Nat) (reported : Bool) (absoluteImpossibility : Bool)
    (commercialPremium : Cents) : Cents :=
  if !reported && 8 < daysAfterNotification && !absoluteImpossibility then commercialPremium else 0

/-! ## Art. 36 — material damage deadlines (working days) -/

inductive Step | firstContact | concludeSurvey | concludeSurveyDismantling | reports | responsibility
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Base working days: a) 2; b) 8 and c) 12 after the end of a); d) 4 after conclusion; e) 30 from the end of a). -/
def baseWorkingDays : Step → Nat
  | .firstContact => 2
  | .concludeSurvey => 8
  | .concludeSurveyDismantling => 12
  | .reports => 4
  | .responsibility => 30

/-- Source: DL 291/2007 [corpo] art. 36 n.º 6 (vigor 1900-01-01). b) to e) halve with an amicable declaration and double with exceptional weather or accident numbers; n.º 8 suspends all deadlines during a fraud investigation (`none`). -/
def adjustedWorkingDays (s : Step) (amicable exceptional fraudInvestigation : Bool) : Option Nat :=
  if fraudInvestigation then none else
  match s with
  | .firstContact => some 2
  | s =>
    let h := if amicable then baseWorkingDays s / 2 else baseWorkingDays s
    some (if exceptional then 2 * h else h)

/-- Applying doubling before halving gives the same deadlines (all base values are even). -/
theorem ajuste_comuta (s : Step) : (2 * baseWorkingDays s) / 2 = 2 * (baseWorkingDays s / 2) := by
  cases s <;> decide

/-- Source: DL 291/2007 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Without effective direction of the repair (n.º 3: workshop chosen by the insurer and accepted), b) and c) run from workshop availability and owner authorisation. -/
def surveyStartsFromWorkshop (workshopByInsurer acceptedByVictim : Bool) : Bool :=
  !(workshopByInsurer && acceptedByVictim)

/-- Source: DL 291/2007 [corpo] art. 36 n.º 4 (vigor 1900-01-01). 5 working days to contest an assumption of responsibility; n.º 5: final decision 2 working days after. -/
def contestPeriod : Period := .workingDays 5
def finalDecisionPeriod : Period := .workingDays 2

/-! ## Art. 37 — bodily injury deadlines -/

/-- Source: DL 291/2007 [corpo] art. 37 n.º 1 a) (vigor 1900-01-01). Medical examination: 20 days from the claim, or 60 days from the notice if no claim yet. -/
def examInfoDeadline (claimMade : Bool) : Period := if claimMade then .days 20 else .days 60

/-- Source: DL 291/2007 [corpo] art. 37 n.º 1 b) (vigor 1900-01-01). The examination report is made available within 10 days of receipt. -/
def examReportDeadline : Period := .days 10

inductive BodilyAnswer | final | provisional deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 37 n.º 1 c) (vigor 1900-01-01). Within 45 days of the claim; final if clinical discharge exists and damage is fully quantifiable, otherwise a provisional proposal (n.º 2 a)). -/
def bodilyAnswer (dischargeReport fullyQuantifiable : Bool) : BodilyAnswer :=
  if dischargeReport && fullyQuantifiable then .final else .provisional

/-- Source: DL 291/2007 [corpo] art. 37 n.º 2 b) (vigor 1900-01-01). After an accepted provisional proposal, consolidated assumption within 15 days of knowing the discharge report or of the date of full quantification, if later (absolute days). -/
def consolidatedLastDay (dischargeKnown quantifiableFrom : Nat) : Nat := max dischargeKnown quantifiableFrom + 15

/-- Source: DL 291/2007 [corpo] art. 37 n.º 3 (vigor 1900-01-01). The art. 36 deadlines apply from the claim; the doubling of 36 n.º 6 b) has a maximum of 90. -/
def bodilyDoubledDays (base : Nat) : Nat := min (2 * base) 90

theorem teto90_inutil_em_dias_uteis (s : Step) : bodilyDoubledDays (baseWorkingDays s) = 2 * baseWorkingDays s := by
  cases s <;> decide

/-- Source: DL 291/2007 [corpo] art. 37 n.º 5 (vigor 1900-01-01). Without authorisation (n.º 4) the insurer asks again 30 days after knowing of the accident if no claim was made. -/
def askAgain (daysSinceKnowledge : Nat) (authorised claimMade : Bool) : Bool :=
  !authorised && !claimMade && decide (30 ≤ daysSinceKnowledge)

/-! ## Art. 39 — reasonable proposal (bodily injury) -/

/-- Source: DL 291/2007 [corpo] art. 39 n.º 3 (vigor 1900-01-01). Rate on the difference offered/awarded: the legal rate if the proposal followed the TIAIPDC system, otherwise twice it (art. 38 n.º 3 via n.º 2). -/
def interestRateOnDifference (legal : Rate) (followedTable : Bool) : Rate :=
  if followedTable then legal else 2 * legal

theorem taxa_tabela_metade (r : Rate) : 2 * interestRateOnDifference r true = interestRateOnDifference r false := by
  simp [interestRateOnDifference]

/-- Source: DL 291/2007 [corpo] art. 39 n.º 4 (vigor 1900-01-01). Future losses may be limited to the 3 months after the proposal unless the clinical picture is already known (`none` = no limit). -/
def futureLossMonths (clinicalPictureKnown : Bool) : Option Nat := if clinicalPictureKnown then none else some 3

/-- Source: DL 291/2007 [corpo] art. 39 n.º 1 (vigor 1900-01-01). The answer of 37 n.º 1 c) or n.º 2 b) is a reasonable proposal when liability is not contested and the damage is quantifiable at least in part. -/
def mustBeReasonableProposal (contested quantifiable : Bool) : Bool := !contested && quantifiable

/-! ## Art. 41 — total loss -/

/-- Source: DL 291/2007 [corpo] art. 41 n.º 1 c) (vigor 1900-01-01). Threshold in % of market value: 100 under two years, 120 over two years; `none` for a vehicle exactly two years old. `ageDays` against `twoYearsDays`. -/
def totalLossThresholdPct (ageDays twoYearsDays : Nat) : Option Nat :=
  if ageDays < twoYearsDays then some 100 else if ageDays > twoYearsDays then some 120 else none

/-- Source: DL 291/2007 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Total loss: disappearance or destruction, unsafe or impossible repair, or repair + salvage above the threshold of the market value. -/
def totalLoss (destroyed repairImpossible : Bool) (repair salvage marketValue : Cents)
    (ageDays twoYearsDays : Nat) : Option Bool :=
  if destroyed || repairImpossible then some true else
  (totalLossThresholdPct ageDays twoYearsDays).map fun p => decide ((repair + salvage) * 100 > marketValue * p)

/-- Finding that depends on the reading: if exactly two years is a case of its own, the vehicle has
no threshold on that day. If the two years end only at the end of the day, there is no defect. -/
theorem perda_total_idade_dois_anos_lacuna (r s v : Cents) (n : Nat) :
    totalLoss false false r s v n n = none := by
  simp [totalLoss, totalLossThresholdPct]

/-- Source: DL 291/2007 [corpo] art. 41 n.º 3 (vigor 1900-01-01). Compensation: market value before the accident less the salvage if the owner keeps it. -/
def totalLossCompensation (marketValue salvage : Cents) (ownerKeepsSalvage : Bool) : Cents :=
  if ownerKeepsSalvage then marketValue - salvage else marketValue

/-! ## Art. 43 — payment -/

/-- Source: DL 291/2007 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Payment within 8 working days of assuming responsibility, unless otherwise agreed (`none`). -/
def paymentDeadline (agreedOtherwise : Bool) : Option Period :=
  if agreedOtherwise then none else some (.workingDays 8)

/-- Source: DL 291/2007 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Default interest at twice the legal rate on the unpaid amount for the days late; result in 10⁻⁵ cent·day/year units (divide by 365·100000). -/
def lateInterestScaled (unpaid : Cents) (legal : Rate) (daysLate : Nat) : Int :=
  scaled unpaid (2 * legal) * daysLate

/-- Source: DL 291/2007 [corpo] art. 43 n.º 4 (vigor 1900-01-01). When the insurer acquires the salvage, payment depends on delivery of the vehicle documents. -/
def paymentDue (totalLossInsurerBuysSalvage documentsDelivered : Bool) : Bool :=
  !totalLossInsurerBuysSalvage || documentsDelivered

/-! ## Art. 49 — FGA cover -/

/-- Source: DL 291/2007 [corpo] art. 49 n.º 2 (vigor 2025-03-25). Significant bodily injury: death or ≥ 7 days in hospital, ≥ 60 days absolute temporary incapacity, or ≥ 15 % permanent partial incapacity (milli-percent). -/
def significantInjury (death : Bool) (hospitalDays absTempIncapDays : Nat) (permPartial : Rate) : Bool :=
  death || decide (7 ≤ hospitalDays) || decide (60 ≤ absTempIncapDays) || decide (15000 ≤ permPartial)

/-- Source: DL 291/2007 [corpo] art. 49 n.º 1 (vigor 2025-03-25). Whether the FGA guarantees bodily / material damage, by situation of the causing vehicle. -/
def fgaCovers (bodily : Bool) (identified insured insurerInsolvent : Bool) (significant : Bool) : Bool :=
  insurerInsolvent ||
  (if bodily then !identified || !insured
   else (identified && !insured) || (!identified && significant))

/-- Source: DL 291/2007 [corpo] art. 49 n.º 1 (vigor 2025-03-25). FGA pays up to the minimum capital of art. 12. -/
def fgaPays (bodily : Bool) (claim : Cents) : Cents :=
  min claim (if bodily then capitalBodily else capitalMaterial)

theorem fga_material_unidentified_needs_significant :
    fgaCovers false false false false false = false ∧ fgaCovers false false false false true = true := by decide

/-! ## Art. 50 — well-founded conflict -/

/-- Source: DL 291/2007 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Insurer reimburses the FGA: amount paid plus legal-rate interest, the interest increased by 25 % unless the insurer accepts without court action (n.º 3). Units 10⁻⁵ cent. -/
def conflictReimbursementScaled (paid interest : Cents) (acceptsWithoutCourt : Bool) : Int :=
  scaled paid 100000 + scaled interest (if acceptsWithoutCourt then 100000 else 125000)

/-- Source: DL 291/2007 [corpo] art. 50 n.º 2 (vigor 1900-01-01). The FGA communicates the conflict within 20 working days of knowing of the accident. -/
def conflictNotice : Period := .workingDays 20

/-! ## Art. 57.º-D / 57.º-E — insolvent insurers -/

inductive FgaAnswer | proposal | reasonedReply deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 57-D n.º 3 (vigor 1900-01-01). Within 3 months: a reasoned proposal if responsible, not contested and damage at least partly quantified (n.º 5), otherwise a reasoned reply. -/
def fgaAnswer (responsible contests : Bool) (quantified : Nat) : FgaAnswer :=
  -- quantified: 0 = not at all, 1 = partially, 2 = totally
  if responsible && !contests && 0 < quantified then .proposal else .reasonedReply

theorem art57D_parcial_proposta : fgaAnswer true false 1 = .proposal := rfl

/-- Source: DL 291/2007 [corpo] art. 57-D n.º 4 (vigor 1900-01-01). Payment within 3 months of acceptance of the proposal (also for partial quantification, n.º 5); response deadline 3 months from the claim. -/
def insolvencyPaymentDeadline : Period := .months 3

/-- Source: DL 291/2007 [corpo] art. 57-E n.º 2 (vigor 1900-01-01). Reimbursement of the foreign body: the agreed period, or 6 months from the request. -/
def reimbursementPeriod (agreed : Option Period) : Period := agreed.getD (.months 6)

/-! ## Art. 60 — advances -/

/-- Source: DL 291/2007 [corpo] art. 60 n.º 1 (vigor 1900-01-01). Advances requested from insurers are capped at 10 % of the art. 58 n.º 1 a) amount collected in the previous year (in 10⁻⁵ cent). -/
def advanceAllowed (requested collectedPrevYear : Cents) : Bool :=
  decide (requested * 100000 ≤ scaled collectedPrevYear 10000)

/-! ## Art. 64 — parties and income -/

inductive Defendants | insurerOnly | insurerAndLiable | liableOnly deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 64 n.º 1 (vigor 2008-08-11). With insurance: claims within the minimum capital only against the insurer, above it against insurer and liable person; n.º 3: insurer not identifiable through no fault of the victim, the liable person directly. -/
def defendants (insurerIdentifiable : Bool) (bodily material : Cents) : Defendants :=
  if !insurerIdentifiable then .liableOnly
  else if withinCapital bodily material then .insurerOnly else .insurerAndLiable

/-- Source: DL 291/2007 [corpo] art. 64 n.º 5 (vigor 2008-08-11). Coima 200 € to 2 000 € for failing to identify the insurer in the period set by the court. -/
def coimaMin : Cents := 20000
def coimaMax : Cents := 200000

/-- Source: DL 291/2007 [corpo] art. 64 n.º 8 (vigor 2008-08-11). Monthly income basis: proven net income, but the RMMG when there is no declaration, no fixed profession, or income below the RMMG. -/
def incomeBasis (rmmg : Cents) (declared : Option Cents) (fixedProfession : Bool) : Cents :=
  match declared with
  | some x => if fixedProfession && rmmg ≤ x then x else rmmg
  | none => rmmg

/-- Source: DL 291/2007 [corpo] art. 64 n.º 9 (vigor 2008-08-11). Unemployed with a profession: the more favourable of the CPI-updated 3-year average and the unemployment benefit; n.º 8 floor still applies. -/
def unemployedIncomeBasis (rmmg avg3yUpdated benefit : Cents) : Cents :=
  max rmmg (max avg3yUpdated benefit)

theorem incomeBasis_ge_rmmg (r : Cents) (d : Option Cents) (f : Bool) : r ≤ incomeBasis r d f := by
  unfold incomeBasis; split
  · split
    · next h => simp only [Cents] at *; simp at h; omega
    · exact Int.le_refl _
  · exact Int.le_refl _

/-! ## Art. 71 / 74 — accidents abroad -/

/-- Source: DL 291/2007 [corpo] art. 71 n.º 1 (vigor 2025-03-25). The FGA answers within 2 months; n.º 4: it intervenes only on non-performance by the insurer or liable person, and may stop if the insurer gave a reasoned answer. -/
def fgaIntervenes (insurerOrLiablePerformed insurerReasonedAnswer : Bool) : Bool :=
  !insurerOrLiablePerformed && !insurerReasonedAnswer
def fgaAnswerDeadline : Period := .months 2

/-- Source: DL 291/2007 [corpo] art. 74 n.º 1 (vigor 1900-01-01). Resident victims of accidents in another Member State (or by green-card third-country vehicles, n.º 2) may claim from the FGA if the vehicle is unidentified or the insurer is not identified within 2 months. -/
def mayClaimFga (residentPT accidentAbroad vehicleIdentified : Bool) (monthsWithoutInsurer : Nat) (insurerIdentified : Bool) : Bool :=
  residentPT && accidentAbroad && (!vehicleIdentified || (!insurerIdentified && decide (2 ≤ monthsWithoutInsurer)))

inductive ReimbursedBy | fundOfParkingState | fundOfAccidentState deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 74 n.º 4 (vigor 1900-01-01). The FGA claims from the fund of the parking State if the insurer is unknown, or of the accident State if the vehicle is unknown or from a third country. -/
def reimbursedBy (vehicleIdentified thirdCountry : Bool) : ReimbursedBy :=
  if !vehicleIdentified || thirdCountry then .fundOfAccidentState else .fundOfParkingState

/-! ## Art. 76 — retention -/

/-- Source: DL 291/2007 [corpo] art. 76 n.º 5 (vigor 1900-01-01). Information a) to c) is kept for 7 years from the lapse of registration or end of the contract. -/
def mustRetain (endOfRegistrationOrContract today : Date) : Bool :=
  decide (today < Law.Prazos.addMonths endOfRegistrationOrContract 84)

end Law.Acts.DL_291_2007.P013
