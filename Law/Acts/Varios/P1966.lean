import Law.Common

/-!
# Varios batch 1966: Portaria 164-A/2022, Portaria 160-A/2022 (energy compensation for fisheries and aquaculture),
# Portaria 335-A/2023 (rest of the informal carer), Portaria 279/2024 (housing support after the 2024 fires),
# Regimento do Conselho de Estado (DR 261/1984), Regulamento 944/2023 (Portugal 2030 incentive payments)

## Articles formalized
* Portaria 164-A/2022 art. 4 (in force 2022-06-27, effects until 2022-07-03).
* Portaria 160-A/2022 anexo arts. 5 (eligibility), 6 (30 % flat rate, 100 % maximum rate, index revision, cost
  evidence, rateio), 7 (application deadlines and admissible combinations of periods), 8 (EUR 10 M budget and sector
  split), 9 (20 / 40 business-day deadlines, prior hearing), 11 (five-year maintenance), 13 (exclusion grounds and
  full recovery window).
* Portaria 335-A/2023 arts. 3 (30 / 120 days of rest), 7 (65 % / 25 % / annex percentages in the RNCCI), 9 (20 %
  reduction, exemption with foster families), 11 (Social Security share: agreed value or 140 %, minus family share).
* Portaria 279/2024 arts. 3, 5, 6, 7, 8, 10, 11.
* Regimento do Conselho de Estado arts. 5 (3-day notice), 8 (quorum), 13 (30-year secrecy of the minutes).
* Regulamento 944/2023 arts. 3 (payment types) and 4 (payment modalities, 5 % PTRI before PTAP, 95 % cap, two
  reimbursement claims by 31 October, switching restrictions).

## Modelling choices and readings
* Money in `Cents`; percentages via `scaled` (units of 10⁻⁵ cent), exact; no statute here says how to round.
* Business days: a day Monday–Friday not in a caller-supplied holiday list; the day of the triggering event is not
  counted (`addBusinessDays`). Holidays are a parameter (no list is read from the DB).
* Portaria 160-A/2022 entered into force on 2022-06-18 (decreto art. 2: day after publication on 2022-06-17).
* Portaria 160-A/2022 art. 6: the fixed amounts of anexo II are "ver documento original" in the DB, so they are
  parameters; the 30 % flat rate is applied to the 2019 average monthly energy cost per month compensated.
  n.º 5 b) (aquaculture) is read as: production surveys, unless the firm has only simplified accounting or the
  surveys show less energy cost than the tax return, in which case the accountant's declaration.
* Portaria 335-A/2023 art. 7 n.º 3: «25 % de comparticipação familiar» is read as 25 % of the per capita income
  (replacing the 65 % of n.º 2), still capped by the price table. The annex boundaries print as "(menor que)" on
  both sides in the DB (75 %, 100 % and 150 % of IAS would fall in no bracket); read as upper bounds inclusive.
* Portaria 279/2024 art. 7: support = (rent to be supported, capped at the municipal median) − (rent of the month
  before the fires), never negative. Art. 8 n.º 4 "um mês a contar da sua aquisição" ends on the same day of the
  next month (clamped to the month's length). Art. 11: entry into force = publication (2024-10-29) + 5 days.
* Regimento art. 13: the 30-year period ends on the same calendar day 30 years after the end of the mandate.
* Regulamento 944/2023 art. 4 n.º 9–11 are encoded as a switching relation between modalities (n.º 7 a)–d)).

## Findings
None.

## Notes (not findings)
* Portaria 335-A/2023 art. 9 n.º 2 says the ERPI family share is «reduzida em 20 %» «nos termos do artigo 12.º»;
  art. 12 n.º 1 sets the ERPI range for carer rest at 55–70 % instead of 75–90 %, a 20-point cut, not a 20 % cut
  (`erpi_relative_cut_differs_from_art12`). Art. 9 defers to art. 12, whose figures govern.
* Portaria 335-A/2023 art. 7 n.º 3: a child just above 50 % of IAS pays 65 % instead of 25 % of RC
  (`child_rule_cliff`): a design cliff, not an inconsistency.
* Regulamento 944/2023 art. 4 n.º 9–11 restrict switching away from modalities a) and d) only; a beneficiary on c)
  (PTA-Fatura) may switch freely (`switch_from_fatura_free`).
* Portaria 164-A/2022 and Portaria 160-A/2022 are spent temporary measures (2022); formalized as stated.
* Portaria 160-A/2022 art. 8 n.º 1: the three sector amounts add up exactly to the EUR 10 M total (`sectors_sum`).

## Left out
Purely procedural parts: 160-A art. 9 n.º 1, 3, 6 (who analyses and to whom it is communicated); 335-A art. 3 n.º 3
(who draws up the PIE), art. 11 n.º 4, 6, 7; 279/2024 art. 6 n.º 2–3 (eligible expense list kept as a `Bool`), art. 8
n.º 1–3; Regimento art. 5 n.º 3, art. 13 n.º 1–3, 7; Regulamento 944/2023 art. 4 n.º 1, 6.
-/

namespace Law.Acts.Varios.P1966

open Law

/-! ## Calendar helpers -/

/-- A business day: Monday to Friday and not a listed holiday. -/
def isBusinessDay (holidays : List Date) (t : Date) : Bool :=
  decide (t.weekday < 5) && !holidays.contains t

/-- Next business day after `t` (bounded search). -/
def nextBusinessDay (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay holidays u then u else nextBusinessDay holidays u fuel

/-- `k` business days after `t` (the day of `t` is not counted). -/
def addBusinessDays (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBusinessDay holidays (addBusinessDays holidays t k) 30

theorem addBusinessDays_add (hol : List Date) (t : Date) (m n : Nat) :
    addBusinessDays hol t (m + n) = addBusinessDays hol (addBusinessDays hol t m) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    show nextBusinessDay hol (addBusinessDays hol t (m + n)) 30 = _
    rw [ih]; rfl

/-- Same calendar day `n` years later (29 February kept as is). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Same day of the next month, clamped to that month's length. -/
def addOneMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, t.d⟩
  else ⟨t.y, t.m + 1, min t.d (Date.daysInMonth t.y (t.m + 1))⟩

/-! ## Portaria 164-A/2022 -/

/-- Source: Portaria 164-A/2022 [corpo] art. 4 (vigor 1900-01-01). The portaria is in force from 2022-06-27 and produces effects until 2022-07-03. -/
def p164aProducesEffects (d : Date) : Bool :=
  decide ((⟨2022, 6, 27⟩ : Date) ≤ d) && decide (d ≤ (⟨2022, 7, 3⟩ : Date))

/-! ## Portaria 160-A/2022 (anexo: compensation regime) -/

/-- Compensation periods of anexo art. 4 a)–c). -/
inductive Period
  | a  -- 24 Feb – 30 Jun 2022
  | b  -- 1 Jul – 31 Aug 2022
  | c  -- months between 1 Sep and 31 Dec 2022
  deriving DecidableEq, Repr

inductive Sector
  | fishing
  | aquaculture
  | processing
  deriving DecidableEq, Repr

/-- Facts about an applicant firm relevant to art. 5. -/
structure Applicant where
  holdsVesselTitleOrLicence : Bool
  licenceActiveThroughPeriod : Bool
  taxAndSocialSecurityRegular : Bool
  euFundsRegular : Bool
  /-- Aquaculture: obligations of DL 40/2017 art. 32 n.º 1 met for the reference period(s). -/
  aquacultureReportingMet : Bool
  isSME : Bool
  /-- Situations making support inadmissible under EU rules (e.g. art. 10 Reg. 508/2014). -/
  inadmissibleUnderEU : Bool
  /-- DGRM-confirmed activity days in period a), in period b), and in each compensated month of c). -/
  daysA : Nat
  daysB : Nat
  daysPerMonthC : List Nat
  deriving Repr

/-- Source: Portaria 160-A/2022 [anexo] art. 5 e) (vigor 2022-11-04). Minimum fishing activity: 20 days in a), 10 days in b), 5 days in each compensated month of c). -/
def fishingActivityOk (p : Period) (x : Applicant) : Bool :=
  match p with
  | .a => decide (20 ≤ x.daysA)
  | .b => decide (10 ≤ x.daysB)
  | .c => x.daysPerMonthC.all (fun n => decide (5 ≤ n))

/-- Source: Portaria 160-A/2022 [anexo] art. 5 (vigor 2022-11-04). Eligibility of the firm: a)–d), h) for all; e) fishing, f) aquaculture, g) processing must be an SME. -/
def eligible (s : Sector) (p : Period) (x : Applicant) : Bool :=
  x.holdsVesselTitleOrLicence && x.licenceActiveThroughPeriod && x.taxAndSocialSecurityRegular &&
  x.euFundsRegular && !x.inadmissibleUnderEU &&
  match s with
  | .fishing => fishingActivityOk p x
  | .aquaculture => x.aquacultureReportingMet
  | .processing => x.isSME

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 1 (vigor 2022-08-26). Flat rate of 30 % of the 2019 average monthly energy cost. -/
def flatRate : Rate := 30000

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 1 (vigor 2022-08-26). Flat-rate compensation for `months` months, in 10⁻⁵ cent (the anexo II fixed amounts are the alternative, a parameter). -/
def flatRateCompensation (avgMonthlyCost2019 : Cents) (months : Nat) : Int :=
  scaled avgMonthlyCost2019 flatRate * months

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 2 (vigor 2022-08-26). Maximum support rate 100 %: support may not exceed the eligible amount. -/
def withinMaxRate (support eligibleAmount : Cents) : Bool := decide (support ≤ eligibleAmount)

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 3 (vigor 2022-08-26). If the energy index varies significantly in the compensation period, the amount is revised (n.º 4); otherwise the amount computed on the Feb-2022 index stands. -/
def revisedAmount (amountFeb2022Index revised : Int) (significantVariation : Bool) : Int :=
  if significantVariation then revised else amountFeb2022Index

inductive CostEvidence
  | fleetReport
  | accountantDeclaration
  | productionSurveys
  deriving DecidableEq, Repr

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 5 (vigor 2022-08-26). Evidence of the 2019 average monthly energy cost, by sector. -/
def costEvidence (s : Sector) (simplifiedAccountingOnly surveysBelowTaxReturn : Bool) : CostEvidence :=
  match s with
  | .fishing => .fleetReport
  | .aquaculture =>
    if simplifiedAccountingOnly || surveysBelowTaxReturn then .accountantDeclaration else .productionSurveys
  | .processing => .accountantDeclaration

/-- Source: Portaria 160-A/2022 [anexo] art. 6 n.º 6 (vigor 2022-08-26). Rateio: when approvable requests exceed the funds, each support is scaled by available / total requested. -/
def prorated (requested totalRequested available : Nat) : Nat :=
  if totalRequested ≤ available then requested else requested * available / totalRequested

theorem prorated_le (r t a : Nat) : prorated r t a ≤ r := by
  unfold prorated
  split
  · exact Nat.le_refl _
  · rename_i h
    have h2 : r * a ≤ t * r := by rw [Nat.mul_comm t r]; exact Nat.mul_le_mul_left r (by omega)
    exact Nat.div_le_of_le_mul h2

/-- Source: Portaria 160-A/2022 [decreto] art. 2 (vigor 1900-01-01). In force the day after publication (published 2022-06-17). -/
def p160aEntryIntoForce : Date := (⟨2022, 6, 17⟩ : Date).addDays 1

/-- Source: Portaria 160-A/2022 [anexo] art. 7 n.º 1 (vigor 2022-11-04). Deadline for applications: 30 business days from entry into force; n.º 2: applications covering period b) or c), even partly, follow the deadline in the call. -/
def applicationDeadline (holidays : List Date) (periods : List Period) (callDeadline : Date) : Date :=
  if periods.any (fun p => p != .a) then callDeadline
  else addBusinessDays holidays p160aEntryIntoForce 30

/-- Source: Portaria 160-A/2022 [anexo] art. 7 n.º 3 (vigor 2022-11-04). Admissible set of periods in one application: no period already applied for (one application per period); n.º 4: period a) may be joined only to a b) application. -/
def periodsAdmissible (periods : List Period) (alreadyApplied : Period → Bool) : Bool :=
  !periods.isEmpty && periods.all (fun p => !alreadyApplied p) &&
  (if periods.contains .a && periods.any (fun p => p != .a) then periods.contains .b else true)

/-- Source: Portaria 160-A/2022 [anexo] art. 7 n.º 5 (vigor 2022-11-04). Period c) is first granted by reanalysis of approved operations; a new call opens only if funds remain. -/
def newCallForPeriodC (remainingFunds : Nat) : Bool := decide (0 < remainingFunds)

/-- Source: Portaria 160-A/2022 [anexo] art. 8 n.º 1 (vigor 2022-08-26). Global budget EUR 10 000 000 (cents). -/
def globalBudget : Cents := 1000000000

/-- Source: Portaria 160-A/2022 [anexo] art. 8 n.º 1 (vigor 2022-08-26). Indicative split: fishing 5 000 000, aquaculture 500 000, processing 4 500 000 euros (cents); n.º 2–3: adjustable and reinforceable by the manager. -/
def sectorBudget : Sector → Cents
  | .fishing => 500000000
  | .aquaculture => 50000000
  | .processing => 450000000

theorem sectors_sum :
    sectorBudget .fishing + sectorBudget .aquaculture + sectorBudget .processing = globalBudget := by decide

/-- Source: Portaria 160-A/2022 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Opinion of the technical secretariat: 20 business days from the application deadline. -/
def opinionDeadline (holidays : List Date) (applicationDeadline : Date) : Date :=
  addBusinessDays holidays applicationDeadline 20

/-- Source: Portaria 160-A/2022 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Decision of the manager: 40 business days from the application deadline. -/
def decisionDeadline (holidays : List Date) (applicationDeadline : Date) : Date :=
  addBusinessDays holidays applicationDeadline 40

/-- The manager has exactly 20 business days after the latest opinion date. -/
theorem decision_20_after_opinion (hol : List Date) (dl : Date) :
    decisionDeadline hol dl = addBusinessDays hol (opinionDeadline hol dl) 20 := by
  unfold decisionDeadline opinionDeadline
  exact addBusinessDays_add hol dl 20 20

/-- Source: Portaria 160-A/2022 [anexo] art. 9 n.º 4 (vigor 1900-01-01). A final decision intending total or partial refusal is valid only after a prior hearing. -/
def decisionProcedureOk (intendsRefusal heardBefore : Bool) : Bool := !intendsRefusal || heardBefore

/-- Source: Portaria 160-A/2022 [anexo] art. 11 b) (vigor 2022-08-26). Admissibility conditions must be kept at least until five years after payment. -/
def maintenanceEnd (payment : Date) : Date := addYears payment 5

/-- Source: Portaria 160-A/2022 [anexo] art. 11 (vigor 2022-08-26). Obligations met: changes reported (a) and conditions kept up to `d` while within the five-year period (b). -/
def obligationsMet (payment d : Date) (changesReported conditionsKept : Bool) : Bool :=
  changesReported && (decide (maintenanceEnd payment < d) || conditionsKept)

/-- Source: Portaria 160-A/2022 [anexo] art. 13 n.º 1 (vigor 2022-08-26). Grounds for reduction or exclusion: breach of obligations, or false, inexact or incomplete information. -/
def exclusionGround (breach falseInformation : Bool) : Bool := breach || falseInformation

/-- Source: Portaria 160-A/2022 [anexo] art. 13 n.º 2 (vigor 2022-08-26). An art. 10 Reg. 508/2014 situation between approval and five years after payment: the whole amount paid is recovered. -/
def recovered (approval payment event : Date) (paid : Cents) : Cents :=
  if approval ≤ event ∧ event ≤ addYears payment 5 then paid else 0

/-- The recovery window of art. 13 n.º 2 covers the whole art. 11 b) maintenance period. -/
theorem recovery_covers_maintenance (approval payment d : Date) (paid : Cents)
    (h1 : approval ≤ payment) (h2 : payment ≤ d) (h3 : d ≤ maintenanceEnd payment) :
    recovered approval payment d paid = paid := by
  have h : approval ≤ d := Nat.le_trans h1 h2
  simp [recovered, h, show d ≤ addYears payment 5 from h3]

/-! ## Portaria 335-A/2023 (rest of the informal carer) -/

/-- Source: Portaria 335-A/2023 [decreto] art. 3 n.º 1 (vigor 2026-01-22). Rest period up to 30 days per civil year; n.º 2: up to 120 days in SAD and other non-residential responses. -/
def maxRestDays (nonResidential : Bool) : Nat := if nonResidential then 120 else 30

/-- Source: Portaria 335-A/2023 [decreto] art. 3 (vigor 2026-01-22). The rest days defined in the PIE for a civil year are allowed; n.º 4: referral needs the consent declaration in the PIE. -/
def restPlanOk (daysInYear : Nat) (nonResidential referral consentInPIE : Bool) : Bool :=
  decide (daysInYear ≤ maxRestDays nonResidential) && (!referral || consentInPIE)

/-- Source: Portaria 335-A/2023 [anexo] Anexo (vigor 1900-01-01). Percentage applied to per capita income (RC) by IAS bracket: ≤50 % → 10, ≤75 % → 15, ≤100 % → 22,5, ≤150 % → 30, above → 40. -/
def annexRate (rc ias : Cents) : Rate :=
  if 2 * rc ≤ ias then 10000
  else if 4 * rc ≤ 3 * ias then 15000
  else if rc ≤ ias then 22500
  else if 2 * rc ≤ 3 * ias then 30000
  else 40000

inductive RnccUnit
  | longTermMaintenance
  | mentalHealthResidential
  deriving DecidableEq, Repr

/-- Source: Portaria 335-A/2023 [decreto] art. 7 n.º 3 (vigor 2026-01-22). Percentage of RC paid during carer rest: long-term units 65 % (n.º 2), 25 % for a child up to 18 with RC ≤ 50 % IAS (n.º 3); mental-health residential units the annex percentage (n.º 4). -/
def rnccRate (u : RnccUnit) (age : Nat) (rc ias : Cents) : Rate :=
  match u with
  | .longTermMaintenance => if age ≤ 18 ∧ 2 * rc ≤ ias then 25000 else 65000
  | .mentalHealthResidential => annexRate rc ias

/-- Source: Portaria 335-A/2023 [decreto] art. 7 n.º 2 (vigor 2026-01-22). User payment during carer rest (10⁻⁵ cent): 65 % of RC in long-term units; n.º 3: 25 % for a child up to 18 with RC ≤ 50 % IAS; n.º 4: annex percentage in mental-health residential units; always capped by the social-care price. -/
def userPayment (u : RnccUnit) (age : Nat) (rc ias socialCarePrice : Cents) : Int :=
  min (scaled rc (rnccRate u age rc ias)) (scaled socialCarePrice 100000)

/-- Source: Portaria 335-A/2023 [decreto] art. 7 n.º 5 (vigor 2026-01-22). Social Security share: social-care charges minus the user payment (10⁻⁵ cent). -/
def rnccSocialSecurityShare (u : RnccUnit) (age : Nat) (rc ias socialCarePrice : Cents) : Int :=
  scaled socialCarePrice 100000 - userPayment u age rc ias socialCarePrice

theorem rncc_share_nonneg (u : RnccUnit) (age : Nat) (rc ias p : Cents) :
    0 ≤ rnccSocialSecurityShare u age rc ias p := by
  unfold rnccSocialSecurityShare userPayment
  have := Int.min_le_right (scaled rc (rnccRate u age rc ias)) (scaled p 100000)
  omega

/-- Cliff at 50 % IAS for a child in a long-term unit: with IAS = 500 €, RC 250,00 € pays 25 %, RC 250,01 € pays 65 %. -/
theorem child_rule_cliff :
    userPayment .longTermMaintenance 10 25000 50000 1000000 = 625000000 ∧
    userPayment .longTermMaintenance 10 25001 50000 1000000 = 1625065000 := by decide

/-- Source: Portaria 335-A/2023 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Family share in ERPI, LR, SAD for carer rest reduced by 20 % (10⁻⁵ cent); n.º 3: exempt when hosted by a foster family and RC ≤ 50 % IAS. -/
def restFamilyShare (fosterFamily : Bool) (baseShare rc ias : Cents) : Int :=
  if fosterFamily then (if 2 * rc ≤ ias then 0 else scaled baseShare 100000)
  else scaled baseShare 80000

/-- Source: Portaria 335-A/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). ERPI family-share percentage range: 75–90 % normally, 55–70 % for carer rest (milli-percent). -/
def erpiRange (carerRest : Bool) : Rate × Rate := if carerRest then (55000, 70000) else (75000, 90000)

/-- A relative 20 % cut of 75–90 % gives 60–72 %, not art. 12's 55–70 %. -/
theorem erpi_relative_cut_differs_from_art12 :
    ((erpiRange false).1 * 80 / 100, (erpiRange false).2 * 80 / 100) ≠ erpiRange true ∧
    ((erpiRange false).1 - 20000, (erpiRange false).2 - 20000) = erpiRange true := by decide

inductive SocialResponse
  | erpi
  | lr
  | sadOrNonResidential
  deriving DecidableEq, Repr

/-- Source: Portaria 335-A/2023 [decreto] art. 11 n.º 1 (vigor 2026-01-22). Monthly Social Security contribution (10⁻⁵ cent): ERPI and LR (n.º 2) the agreed monthly value; n.º 3: SAD 140 % of the agreement value; n.º 5: minus the family share. -/
def responseSocialSecurityShare (r : SocialResponse) (agreedValue : Cents) (familyShare : Int) : Int :=
  let base := match r with
    | .erpi | .lr => scaled agreedValue 100000
    | .sadOrNonResidential => scaled agreedValue 140000
  base - familyShare

/-! ## Portaria 279/2024 (housing support after the fires) -/

/-- Supports of DL 59-A/2024 art. 16 n.º 7, by alínea. -/
inductive HousingSupport
  | n7a
  | n7b
  | n7c
  deriving DecidableEq, Repr

/-- Source: Portaria 279/2024 [corpo] art. 3 (vigor 1900-01-01). Application file: a) and b) need proof of ownership and that the dwelling was the permanent residence (plus art. 16 n.º 3 a)–b) DL 59-A/2024, an input); c) needs rent proofs for the last three months. -/
def applicationComplete (s : HousingSupport) (ownershipProof permanentResidence art16n3Met : Bool)
    (monthsOfRentProved : Nat) : Bool :=
  match s with
  | .n7a | .n7b => ownershipProof && permanentResidence && art16n3Met
  | .n7c => decide (3 ≤ monthsOfRentProved)

/-- Source: Portaria 279/2024 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Price per m² within 75 % of the latest national median (INE) at approval. -/
def withinPerM2Cap (pricePerM2 median : Cents) : Bool := decide (pricePerM2 * 100 ≤ median * 75)

/-- Source: Portaria 279/2024 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Equipment cap: EUR 4000 for T0 plus EUR 500 per extra typology, up to EUR 6000 (cents). -/
def equipmentCap (typology : Nat) : Cents := min (400000 + 50000 * typology) 600000

theorem equipmentCap_saturates (n : Nat) (h : 4 ≤ n) : equipmentCap n = 600000 := by
  unfold equipmentCap
  exact Int.min_eq_right (show (600000 : Int) ≤ 400000 + 50000 * (n : Int) by omega)

/-- Source: Portaria 279/2024 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Construction support (10⁻⁵ cent): 100 % up to EUR 150 000 (VAT incl.), 85 % of the excess. -/
def constructionSupport (cost : Cents) : Int :=
  scaled (min cost 15000000) 100000 + scaled (max (cost - 15000000) 0) 85000

theorem constructionSupport_bounds (cost : Int) (h : 0 ≤ cost) :
    scaled cost 85000 ≤ constructionSupport cost ∧ constructionSupport cost ≤ scaled cost 100000 := by
  unfold constructionSupport scaled
  by_cases hc : cost ≤ 15000000
  · rw [Int.min_eq_left hc, Int.max_eq_right (show cost - 15000000 ≤ 0 by omega)]; omega
  · rw [Int.min_eq_right (show (15000000 : Int) ≤ cost by omega),
      Int.max_eq_left (show (0 : Int) ≤ cost - 15000000 by omega)]; omega

/-- Source: Portaria 279/2024 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Only the listed expense types (demolition and safety works, works, land in DL 59-A/2024 art. 16 n.º 14 cases, materials, projects, supervision, notarial acts) are covered; n.º 4: paid to the municipality only with the beneficiary's authorisation. -/
def constructionPayeeOk (toMunicipality beneficiaryAuthorised : Bool) : Bool :=
  !toMunicipality || beneficiaryAuthorised

/-- Source: Portaria 279/2024 [corpo] art. 7 (vigor 1900-01-01). Rent support: 100 % of the difference between the new rent (capped at the municipal median of the previous quarter) and the rent of the month before the fires. -/
def rentSupport (rentBefore newRent medianRent : Cents) : Cents :=
  max (min newRent medianRent - rentBefore) 0

/-- Source: Portaria 279/2024 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Equipment support based on the damage estimate, within the art. 5 n.º 2 cap. -/
def equipmentSupport (damageEstimate : Cents) (typology : Nat) : Cents :=
  min damageEstimate (equipmentCap typology)

/-- Source: Portaria 279/2024 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Paid directly to the beneficiary: invoices delivered within one month of acquisition, otherwise (n.º 5) the whole amount received must be returned. -/
def equipmentRefundDue (paidDirectly : Bool) (acquisition invoicesDelivered : Option Date) (received : Cents) : Cents :=
  if !paidDirectly then 0 else
  match acquisition, invoicesDelivered with
  | some a, some i => if i ≤ addOneMonth a then 0 else received
  | some _, none => received
  | none, _ => 0

/-- Source: Portaria 279/2024 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Construction support paid in instalments: 50 % at the contract, 40 % after receipts exceeding the first instalment, 10 % at the end of works with joint report and proof of registration (10⁻⁵ cent). -/
def constructionPaid (support : Cents) (contractSigned : Bool) (receiptsTotal : Cents) (finalReportAndRegistration : Bool) : Int :=
  (if contractSigned then scaled support 50000 else 0) +
  (if contractSigned ∧ receiptsTotal * 100000 > scaled support 50000 then scaled support 40000 else 0) +
  (if contractSigned ∧ receiptsTotal * 100000 > scaled support 50000 ∧ finalReportAndRegistration
    then scaled support 10000 else 0)

theorem constructionPaid_full (s r : Cents) (h : r * 100000 > scaled s 50000) :
    constructionPaid s true r true = scaled s 100000 := by
  simp [constructionPaid, h]; unfold scaled; omega

/-- Source: Portaria 279/2024 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The first two rents and deposit are paid on presenting the (promissory) lease; n.º 3: later rents need proof of payment of the previous month's rent. -/
def rentPaymentDue (monthIndex : Nat) (leasePresented previousRentProved : Bool) : Bool :=
  if monthIndex < 2 then leasePresented else leasePresented && previousRentProved

/-- Source: Portaria 279/2024 [corpo] art. 11 (vigor 1900-01-01). In force five days after publication (2024-10-29). -/
def p279EntryIntoForce : Date := (⟨2024, 10, 29⟩ : Date).addDays 5

/-! ## Regimento do Conselho de Estado (DR 261/1984) -/

/-- Source: Regimento - Diário da República 261/1984 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Convocation at least 3 days ahead and in writing (n.º 2), save exceptional urgency; day, hour and agenda always stated. -/
def convocationOk (sent meeting : Date) (exceptionalUrgency written statesDayHourAgenda : Bool) : Bool :=
  statesDayHourAgenda && (exceptionalUrgency || (decide (sent.addDays 3 ≤ meeting) && written))

/-- Source: Regimento - Diário da República 261/1984 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Quorum: majority of members in office at first call; n.º 2: any number at a new call with the same agenda and art. 5 n.º 1 notice. -/
def canMeet (present inOffice : Nat) (newCallAfterNoQuorum sameAgenda noticeOk : Bool) : Bool :=
  decide (inOffice < 2 * present) || (newCallAfterNoQuorum && sameAgenda && noticeOk)

/-- Source: Regimento - Diário da República 261/1984 [corpo] art. 13 n.º 4 (vigor 2026-04-24). Minutes may be consulted only after 30 years from the end of the mandate, on request to the President (n.º 6), or before in exceptional cases decided by the President (n.º 5). -/
def minutesAccessible (mandateEnd d : Date) (presidentExceptional requestToPresident : Bool) : Bool :=
  presidentExceptional || (decide (addYears mandateEnd 30 < d) && requestToPresident)

/-! ## Regulamento 944/2023 (Portugal 2030 incentive payments) -/

inductive PaymentType
  | ptaGuarantee        -- advance against guarantee
  | ptapPublicGuarantee -- advance against BPF public guarantee
  | ptaInvoice          -- advance against unpaid invoices
  | ptrInterim
  | ptrFinal
  deriving DecidableEq, Repr

/-- Source: Regulamento 944/2023 [decreto] art. 3 (vigor 2025-08-24). Advances (a–c) are paid without validated paid expenditure; PTR (d) against expenditure incurred and paid. -/
def isAdvance : PaymentType → Bool
  | .ptaGuarantee | .ptapPublicGuarantee | .ptaInvoice => true
  | _ => false

/-- Source: Regulamento 944/2023 [decreto] art. 3 b) (vigor 2025-08-24). PTAP requires a reimbursement claim of at least 5 % of the approved eligible investment (also art. 4 n.º 3 b), n.º 7 d)). -/
def ptapThresholdMet (acceptedPTRI approvedEligibleInvestment : Cents) : Bool :=
  decide (approvedEligibleInvestment ≤ 20 * acceptedPTRI)

/-- Source: Regulamento 944/2023 [decreto] art. 4 n.º 3 (vigor 2026-01-01). Conditions for each advance: guarantee (a), single public guarantee plus accepted 5 % PTRI (b), unpaid invoices (c); n.º 4: start of works verified first. -/
def advanceAllowed (t : PaymentType) (worksStarted guarantee singlePublicGuarantee invoices : Bool)
    (acceptedPTRI approvedEligibleInvestment : Cents) : Bool :=
  worksStarted &&
  match t with
  | .ptaGuarantee => guarantee
  | .ptapPublicGuarantee => singlePublicGuarantee && ptapThresholdMet acceptedPTRI approvedEligibleInvestment
  | .ptaInvoice => invoices
  | _ => false

/-- Source: Regulamento 944/2023 [decreto] art. 4 n.º 5 a) (vigor 2026-01-01). Advances plus interim reimbursements within the managing authority's ceiling, itself at most 95 % of the approved incentive (or of the lower incentive from reported execution). -/
def interimCapOk (advances interim agCeiling approved executionIncentive : Cents) : Bool :=
  let base := min approved executionIncentive
  decide (agCeiling * 100 ≤ base * 95) && decide (advances + interim ≤ agCeiling)

/-- Source: Regulamento 944/2023 [decreto] art. 4 n.º 5 a) (vigor 2026-01-01). At least two reimbursement claims submitted by 31 October of each civil year. -/
def annualClaimsOk (claimsByOct31 : Nat) : Bool := decide (2 ≤ claimsByOct31)

/-- Source: Regulamento 944/2023 [decreto] art. 4 n.º 5 b) (vigor 2026-01-01). Later PTRIs after a PTAP justify the advance and reduce it by the same amount. -/
def remainingPTAP (advance laterPTRI : Cents) : Cents := max (advance - laterPTRI) 0

/-- Payment modalities of art. 4 n.º 7. -/
inductive Modality
  | guarantee        -- a) PTA-Garantia, PTRI, PTRF
  | reimbursement    -- b) PTRI, PTRF
  | invoice          -- c) PTA-Fatura, PTRI, PTRF
  | publicGuarantee  -- d) 5 % PTRI, PTAP, PTRI, PTRF
  deriving DecidableEq, Repr

/-- Source: Regulamento 944/2023 [decreto] art. 4 n.º 8 (vigor 2026-01-01). Switching modality during execution, if compatible with art. 11 n.º 1 e) Portaria 103-A/2023; n.º 9–11: from a) or d) to c), from d) to a), from a) to d) only with full justification of the guarantee advance and prior authorisation. -/
def switchAllowed (current next : Modality) (compatible fullyJustified priorAuthorisation : Bool) : Bool :=
  compatible &&
  match current, next with
  | .guarantee, .invoice | .publicGuarantee, .invoice
  | .publicGuarantee, .guarantee | .guarantee, .publicGuarantee => fullyJustified && priorAuthorisation
  | _, _ => true

theorem switch_from_fatura_free (next : Modality) (j a : Bool) :
    switchAllowed .invoice next true j a = true := by cases next <;> rfl

theorem switch_to_reimbursement_free (cur : Modality) (j a : Bool) :
    switchAllowed cur .reimbursement true j a = true := by cases cur <;> rfl

end Law.Acts.Varios.P1966
