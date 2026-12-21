import Law.Common

/-!
# Portaria 360/2024 (agri-environment support: integrated production and organic farming), part 7

## Articles formalized
Diploma: 7 (three-year commitment, 1 January to 31 December, 3-year cap on «conversão para agricultura biológica»
counting earlier years, transition to «manutenção», extension on approval), 14-A and 19-A (fallow rice subparcels
under «sementeira falsa»: two prior years fully under rice, 33 % area cap), 15 (successive area tiers, 15 % uplift for
technical assistance capped at € 1 750, rice regeneration paid up to 33 %), 19 (obligations, training substitutable
by the art. 20 n.º 7 contract, maximum stocking density 3,000 / 2,000 CN/ha), 20 (tiers, minimum stocking 0,200 CN/ha
or 0,100 CN/ha in epizootic / drought, 15 % uplift capped at € 1 750, rice regeneration paid up to 33 %),
25 (extinction without refund: land consolidation, force majeure, full payment for the year of the event, unilateral
revocation on a change of rules), 28 (area penalties of n.º 2, total refund of n.º 3, over-determined area of n.º 6).
Triaged: none.

## Modelling choices and readings
* Areas are in square metres (`Nat`, 1 ha = 10 000 m²); livestock in thousandths of a CN (milli-CN); money in cents;
  uplifts are kept exact in units of 10⁻⁵ cent (`Law.scaled`), since the statute does not say how to round.
* The €/ha amounts and tier limits of anexos IV, VI and VII are not in this batch: the tier table is a parameter
  (`Tier` list of upper bound and rate); area above the last tier bound is not paid.
* 7: commitment years are numbered 0, 1, 2 from the application year; `priorConversionYears` counts the years already
  spent in conversion under the PEPAC eco-scheme and the previous programming period (n.º 3).
* 14-A / 19-A n.º 2 and 15 n.º 5 / 20 n.º 9: «33 % do total da superfície candidata no grupo de pagamento ao arroz» is
  the input `riceGroupArea` (whether it includes the fallow subparcels is left to the caller).
* 19 n.º 3: c) covers «restantes zonas desfavorecidas e ... zonas não desfavorecidas», i.e. every non-mountain farm
  above 2 ha, so the three alíneas are exhaustive (`maxStocking` is total).
* 25 n.º 2: the list of force majeure cases is «designadamente», so it is sufficient, not exhaustive; other recognised
  cases are a `Bool` input. Judgement terms («parte significativa», «não previsível», «incúria») are `Bool` inputs.
* 28 n.º 2 b): «superior a 50 %» does not say 50 % of what; read as 50 % of the determined area, as in a).
  Under the other reading (50 % of the candidate area) a band falls between a) and b) (`n28_b_candidateReading_gap`).
* 28 n.º 2: a difference that is ≤ 3 % of the determined area and ≤ 2 ha (and outside c)) gets no penalty: aid is on
  the determined area. a) has a cliff at the threshold (`n28_cliff_at_threshold`) and at 50 % (`n28_cliff_at_half`).

## Notes (not findings)
* 20 n.º 4 counts the animals «do próprio, em pastoreio», n.º 6 counts «a totalidade dos animais» of the exploration;
  n.º 6 is the specific computation rule and is followed (`n20_readings_differ` shows the two can differ).
* 14-A and 19-A are verbatim the same rule for the two chapters; one definition encodes both.
* 15 n.º 4 and 20 n.º 8 are revoked. 28 n.º 4-5 defer to a further diploma; n.º 7 imports definitions of
  Portaria 54-L/2023 art. 1-A (not needed here).
* 14-A n.º 2 and 15 n.º 5 use the same 33 % cap, so an area admitted under 14-A is fully paid
  (`rice_admitted_fully_paid`).

## Findings
* 28 n.º 2 a) and c) (depends on the reading) overlap: a difference ≤ 0,1 ha that is above 3 % of
  the determined area but ≤ 20 % of the candidate area falls under both. n.º 2 states no order
  between them.
  - If both apply on the same footing, a) pays determined − 1,5 × difference and c) («considera-se a
    superfície determinada igual à candidata») pays the full candidate area. With 1,0 ha candidate
    and 0,9 ha determined, a) gives 0,75 ha and c) 1,0 ha (`n28_a_c_overlap`).
  - If c) is a prior tolerance for small differences, applied first (`n28_areaX2`), no difference is
    left for a) and the defect disappears.

## Left out
Content of the OT, the TRACES certificate, the registry formats, the anexo V densities, the IFAP communication
procedure of 25 n.º 3, and the reductions of 28 n.º 4-5 (left to another diploma).
-/

namespace Law.Acts.Portaria_360_2024.P007

open Law

/-! ## Art. 7 — duration of commitments -/

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Base commitment length in years. -/
def baseCommitmentYears : Nat := 3

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Commitment length: 3 years, plus any
extension the managing authority approved (`extensionApproved` years, 0 if none). -/
def commitmentYears (extensionApproved : Nat) : Nat := baseCommitmentYears + extensionApproved

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Each commitment year runs from 1 January to
31 December; the commitment starts on 1 January of the application year. -/
def commitmentYearStart (applicationYear k : Nat) : Date := ⟨applicationYear + k, 1, 1⟩

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Last day of commitment year `k`. -/
def commitmentYearEnd (applicationYear k : Nat) : Date := ⟨applicationYear + k, 12, 31⟩

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Last day of the whole commitment. -/
def commitmentEnd (applicationYear extensionApproved : Nat) : Date :=
  commitmentYearEnd applicationYear (commitmentYears extensionApproved - 1)

inductive OrganicCommitment | conversion | maintenance
  deriving DecidableEq, Repr

/-- Source: Portaria 360/2024 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Conversion lasts at most 3 years in total,
counting earlier conversion years (PEPAC eco-scheme, previous programming period); then (n.º 4) the beneficiary moves to
«manutenção em agricultura biológica» until the end of the commitment. -/
def organicCommitmentInYear (priorConversionYears k : Nat) : OrganicCommitment :=
  if priorConversionYears + k < 3 then .conversion else .maintenance

/-- Conversion never goes beyond the third year counted in total. -/
theorem conversion_at_most_three (p k : Nat) (h : organicCommitmentInYear p k = .conversion) : p + k < 3 := by
  unfold organicCommitmentInYear at h
  split at h <;> simp_all

/-- Once in maintenance, the beneficiary never returns to conversion. -/
theorem maintenance_persists (p k j : Nat) (h : organicCommitmentInYear p k = .maintenance) (hj : k ≤ j) :
    organicCommitmentInYear p j = .maintenance := by
  unfold organicCommitmentInYear at *
  split at h
  · simp at h
  · rw [if_neg (by omega)]

/-! ## Art. 14-A / 19-A — productive regeneration of rice fields -/

/-- Source: Portaria 360/2024 [decreto] art. 14-A n.º 1 e n.º 2 (vigor 2026-01-01). A fallow subparcel under
«sementeira falsa» may be applied for if it was fully sown/planted with rice in both of the two years before the
application year, and the fallow area is at most 33 % of the area applied for in the rice payment group.
Source: Portaria 360/2024 [decreto] art. 19-A n.º 1 e n.º 2 (vigor 2026-01-01). Same rule for organic farming. -/
def riceFallowAdmissible (fullyRiceYearMinus1 fullyRiceYearMinus2 falseSowing : Bool)
    (fallowArea riceGroupArea : Nat) : Bool :=
  fullyRiceYearMinus1 && fullyRiceYearMinus2 && falseSowing && decide (100 * fallowArea ≤ 33 * riceGroupArea)

/-- Source: Portaria 360/2024 [decreto] art. 15 n.º 5 (vigor 2026-01-01). Paid rice-regeneration area: eligible
hectares up to 33 % of the area applied for in the rice payment group (in m², floor).
Source: Portaria 360/2024 [decreto] art. 20 n.º 9 (vigor 2026-01-01). Same cap for organic farming. -/
def riceRegenPaidArea (eligibleArea riceGroupArea : Nat) : Nat :=
  min eligibleArea (33 * riceGroupArea / 100)

/-- An area admitted under 14-A n.º 2 is never cut by the 15 n.º 5 cap. -/
theorem rice_admitted_fully_paid (a b c : Bool) (fallow group : Nat)
    (h : riceFallowAdmissible a b c fallow group = true) : riceRegenPaidArea fallow group = fallow := by
  simp [riceFallowAdmissible] at h
  unfold riceRegenPaidArea
  have : fallow ≤ 33 * group / 100 := by omega
  omega

/-! ## Art. 15 / 20 — amounts -/

/-- A tier: upper bound of the area band (m²) and amount in cents per hectare. -/
structure Tier where
  upTo : Nat
  centsPerHa : Int

/-- Source: Portaria 360/2024 [decreto] art. 15 n.º 2 (vigor 2026-01-01). Annual amount by successive application of
the area tiers of a crop group (tier table from anexo IV is a parameter); result in 10⁻⁴ cent (m² × cents/ha).
Source: Portaria 360/2024 [decreto] art. 20 n.º 3 (vigor 2026-01-01). Same method with anexos VI / VII. -/
def tieredAmount : List Tier → Nat → Nat → Int
  | [], _, _ => 0
  | t :: ts, lower, area =>
      let inBand := min area t.upTo - min area lower
      (inBand : Int) * t.centsPerHa + tieredAmount ts (max lower t.upTo) area

/-- Source: Portaria 360/2024 [decreto] art. 15 n.º 3 (vigor 2026-01-01). Uplift for technical assistance by a listed
integrated-production technician: 15 % of the total amount, at most € 1 750 (exact, units 10⁻⁵ cent).
Source: Portaria 360/2024 [decreto] art. 20 n.º 7 (vigor 2026-01-01). Same uplift for organic-farming technicians. -/
def uplift (hasTechnicalAssistanceContract : Bool) (total : Cents) : Int :=
  if hasTechnicalAssistanceContract then min (scaled total 15000) (scaled 175000 100000) else 0

/-- The € 1 750 cap binds exactly when the total exceeds € 11 666,66(6). -/
theorem uplift_cap_binds (total : Cents) :
    uplift true total = scaled 175000 100000 ↔ 3 * total ≥ 3500000 := by
  unfold uplift scaled
  simp only [if_true, Int.min_def]
  split <;> rename_i h <;> unfold Cents at * <;> constructor <;> intro h' <;> omega

/-- Source: Portaria 360/2024 [decreto] art. 20 n.º 4 e n.º 5 (vigor 2026-01-01). Minimum stocking density for forage
area to be paid: 0,200 CN/ha, or 0,100 CN/ha under recognised epizootic or extreme/severe drought (milli-CN per ha). -/
def minStockingMilliCN (epizooticOrDrought : Bool) : Nat := if epizooticOrDrought then 100 else 200

/-- Source: Portaria 360/2024 [decreto] art. 20 n.º 4, n.º 5 e n.º 6 (vigor 2026-01-01). Forage area counts for payment
if the stock (all bovine, ovine, caprine, porcine and equine animals of the exploration, n.º 6, in milli-CN) per hectare
of forage area reaches the minimum. -/
def forageAreaPaid (epizooticOrDrought : Bool) (totalHerdMilliCN forageAreaM2 : Nat) : Bool :=
  decide (totalHerdMilliCN * 10000 ≥ minStockingMilliCN epizooticOrDrought * forageAreaM2)

/-- n.º 4 (own grazing animals only) and n.º 6 (all animals) can give different outcomes. -/
theorem n20_readings_differ :
    forageAreaPaid false 200 10000 = true ∧ forageAreaPaid false 100 10000 = false := by decide

/-! ## Art. 19 — obligations of organic beneficiaries -/

/-- Source: Portaria 360/2024 [decreto] art. 19 n.º 1 e n.º 2 (vigor 2026-01-01). All obligations a)–g); the training of
g) may be replaced during the commitment by the art. 20 n.º 7 technical assistance contract. -/
def obligationsMet (eligibility organicArea register dataShared regEU2018_848 minDensities training
    assistanceContract : Bool) : Bool :=
  eligibility && organicArea && register && dataShared && regEU2018_848 && minDensities &&
    (training || assistanceContract)

/-- Source: Portaria 360/2024 [decreto] art. 19 n.º 3 (vigor 2026-01-01). Maximum stocking density during the retention
period (own or third-party grazing animals): ≤ 2 ha → 3,000 CN/ha of agricultural area; mountain > 2 ha → 2,000 CN/ha
of agricultural area; other zones > 2 ha → 2,000 CN/ha of forage area. -/
def maxStockingOK (mountain : Bool) (herdMilliCN agriAreaM2 forageAreaM2 : Nat) : Bool :=
  if agriAreaM2 ≤ 20000 then decide (herdMilliCN * 10000 ≤ 3000 * agriAreaM2)
  else if mountain then decide (herdMilliCN * 10000 ≤ 2000 * agriAreaM2)
  else decide (herdMilliCN * 10000 ≤ 2000 * forageAreaM2)

/-- The art. 19 n.º 3 maximum and the art. 20 n.º 4 minimum leave room: 10 ha of forage on a 10 ha non-mountain farm with 10 CN is within both bounds. -/
theorem stocking_window_example :
    maxStockingOK false 10000 100000 100000 = true ∧ forageAreaPaid false 10000 100000 = true := by decide

/-! ## Art. 25 — extinction of commitments -/

/-- Source: Portaria 360/2024 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Listed force majeure cases (non-exhaustive,
«designadamente»); incapacity counts only if longer than three months. -/
structure ForceMajeure where
  death : Bool
  incapacityMonths : Nat
  familyMemberDeathOrLongIncapacity : Bool   -- c), significant share of work, family farm
  unforeseeableSignificantExpropriation : Bool
  significantCatastrophe : Bool
  phytosanitary : Bool
  livestockBuildingsDestroyedNotImputable : Bool
  epizooticNotNegligent : Bool
  herdLossCannotReplace : Bool
  otherRecognised : Bool

/-- Source: Portaria 360/2024 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Whether a force majeure case exists. -/
def ForceMajeure.holds (f : ForceMajeure) : Bool :=
  f.death || decide (f.incapacityMonths > 3) || f.familyMemberDeathOrLongIncapacity ||
    f.unforeseeableSignificantExpropriation || f.significantCatastrophe || f.phytosanitary ||
    f.livestockBuildingsDestroyedNotImputable || f.epizooticNotNegligent || f.herdLossCannotReplace ||
    f.otherRecognised

/-- Source: Portaria 360/2024 [decreto] art. 25 n.º 1 e n.º 2 (vigor 1900-01-01). Commitments end without refund on
integral land consolidation (or similar public intervention, Lei 111/2015) when the application cannot be amended under
art. 24, or in a force majeure case. -/
def extinguishedWithoutRefund (landConsolidation applicationAmendable : Bool) (f : ForceMajeure) : Bool :=
  (landConsolidation && !applicationAmendable) || f.holds

/-- Source: Portaria 360/2024 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Full payment for the year of the event in the
cases of n.º 1 and n.º 2, if the payment claim was filed. -/
def fullPaymentForEventYear (landConsolidation applicationAmendable : Bool) (f : ForceMajeure)
    (paymentClaimFiled : Bool) : Bool :=
  extinguishedWithoutRefund landConsolidation applicationAmendable f && paymentClaimFiled

/-- Source: Portaria 360/2024 [decreto] art. 25 n.º 5 (vigor 1900-01-01). On a change of mandatory standards under
Reg. (UE) 2021/2115 art. 70 n.º 7 the beneficiary may revoke unilaterally, with no refund for the effective period. -/
def mayRevokeWithoutRefund (mandatoryRulesChanged : Bool) : Bool := mandatoryRulesChanged

/-- Incapacity of exactly three months is not enough under b). -/
theorem incapacity_three_months_not_enough :
    ({ death := false, incapacityMonths := 3, familyMemberDeathOrLongIncapacity := false,
       unforeseeableSignificantExpropriation := false, significantCatastrophe := false, phytosanitary := false,
       livestockBuildingsDestroyedNotImputable := false, epizooticNotNegligent := false,
       herdLossCannotReplace := false, otherRecognised := false } : ForceMajeure).holds = false := by decide

/-! ## Art. 28 — reductions and exclusions -/

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 2 a) (vigor 2026-01-01). Threshold test of a): difference above 3 %
of the determined area or above 2 ha, and at most 50 % of the determined area. -/
def n28_a_applies (candidate determined : Nat) : Bool :=
  let diff := candidate - determined
  determined < candidate && (decide (100 * diff > 3 * determined) || decide (diff > 20000)) &&
    decide (2 * diff ≤ determined)

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 2 b) (vigor 2026-01-01). No aid if the difference exceeds 50 %
(read: of the determined area). -/
def n28_b_applies (candidate determined : Nat) : Bool :=
  determined < candidate && decide (2 * (candidate - determined) > determined)

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 2 c) (vigor 2026-01-01). Tolerance: difference ≤ 0,1 ha and not more
than 20 % of the candidate area → determined area taken as equal to the candidate area. -/
def n28_c_applies (candidate determined : Nat) : Bool :=
  let diff := candidate - determined
  determined < candidate && decide (diff ≤ 1000) && decide (5 * diff ≤ candidate)

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 2 a) (vigor 2026-01-01). Area on which aid is computed under a):
determined − 1,5 × difference, in half-m² (×2) to stay exact. -/
def n28_a_areaX2 (candidate determined : Nat) : Int :=
  2 * (determined : Int) - 3 * ((candidate : Int) - determined)

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 2 e n.º 6 (vigor 2026-01-01). Area basis (×2, half-m²) for the aid
after on-the-spot checks, with c) applied first (one of the two readings, see `n28_a_c_overlap`); determined ≥
candidate uses the candidate area (n.º 6); a difference below the a) thresholds pays the determined area. -/
def n28_areaX2 (candidate determined : Nat) : Int :=
  if candidate ≤ determined then 2 * (candidate : Int)
  else if n28_c_applies candidate determined then 2 * (candidate : Int)
  else if n28_b_applies candidate determined then 0
  else if n28_a_applies candidate determined then n28_a_areaX2 candidate determined
  else 2 * (determined : Int)

/-- Source: Portaria 360/2024 [decreto] art. 28 n.º 3 (vigor 2026-01-01). Full refund and extinction of the commitment
on breach of any eligibility criterion or no payment claim in two consecutive years. -/
def totalRefund (eligibilityBreached noClaimTwoConsecutiveYears : Bool) : Bool :=
  eligibilityBreached || noClaimTwoConsecutiveYears

/-- Finding (depends on the reading): a) and c) overlap. 1,0 ha candidate, 0,9 ha determined: a)
gives 0,75 ha, c) gives 1,0 ha. If c) is a prior tolerance, applied first, only its result
counts. -/
theorem n28_a_c_overlap :
    n28_a_applies 10000 9000 = true ∧ n28_c_applies 10000 9000 = true ∧
    n28_a_areaX2 10000 9000 = 2 * 7500 ∧ n28_areaX2 10000 9000 = 2 * 10000 := by decide

/-- b) and c) never overlap: c) caps the difference at 20 % of the candidate area. -/
theorem n28_b_c_disjoint (c d : Nat) : ¬ (n28_b_applies c d = true ∧ n28_c_applies c d = true) := by
  simp [n28_b_applies, n28_c_applies]
  omega

/-- a) never drives the area negative: at most 50 % difference leaves at least a quarter of the determined area. -/
theorem n28_a_nonneg (c d : Nat) (h : n28_a_applies c d = true) : n28_a_areaX2 c d ≥ (d : Int) / 2 := by
  simp [n28_a_applies] at h
  unfold n28_a_areaX2
  omega

/-- Cliff at the 3 % threshold: 10 ha determined, 10,30 ha candidate is paid on 10 ha; 10,31 ha on 9,535 ha. -/
theorem n28_cliff_at_threshold :
    n28_areaX2 103000 100000 = 2 * 100000 ∧ n28_areaX2 103100 100000 = 2 * 100000 - 3 * 3100 := by decide

/-- Cliff at 50 %: 10 ha determined, 15 ha candidate is paid on 2,5 ha; 15,0001 ha on nothing. -/
theorem n28_cliff_at_half :
    n28_areaX2 150000 100000 = 2 * 25000 ∧ n28_areaX2 150001 100000 = 0 := by decide

/-- If b) is read as 50 % of the candidate area, a band (10 ha determined, 18 ha candidate) falls in neither a) nor b). -/
theorem n28_b_candidateReading_gap :
    let c := 180000; let d := 100000
    ¬ (2 * (c - d) ≤ d) ∧ ¬ (2 * (c - d) > c) := by decide

end Law.Acts.Portaria_360_2024.P007
