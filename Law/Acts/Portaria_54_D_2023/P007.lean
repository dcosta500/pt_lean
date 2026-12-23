import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-D/2023 — CAP direct payments (PEPAC Continente), batch 007

## Articles formalized (all [decreto])
3 (young / new farmer age bands), 5 (parcel eligibility: 3-year cut, ≤ 50 % landscape elements, ≤ 30-day
non-agricultural activities with ≥ 10 working days' notice, baldio, 2023 availability date), 6 (minimum
0,5 ha or 100 € animal aid), 9 (conversion and three-step internal convergence, end of rights in 2025),
11 (50 % reduction above 100 000 € after labour costs), 12 (5 % reserve cut, reversion of unused rights,
lowest values first), 13 (access to the national reserve: categories a)–f), training, company rules),
15 (number of rights allocated, caps, baldio stocking ≥ 0,2 CN/ha, priority), 16 (force-majeure
non-reversion), 20 (small-farmer lump sums 500 / 850 / 1050 €), 23 (redistributive beneficiaries ≤ 100 ha),
24 (120 €/ha up to 20 ha), 29 (over-declaration sanctions), 30 (extra force-majeure cases).

## Modelling choices and readings
* Areas in **ares** (1 ha = 100 ares), so 0,1 ha = 10, 0,5 ha = 50, 2 ha = 200, 20 ha = 2000, 100 ha = 10000.
  Payment rights are counted in the same unit (a right per hectare; hundredths of a right). Money in cents.
* Art. 3 g) "entre 18 e 40 anos" read inclusively; with h) "mais de 40" the bands partition ages ≥ 18
  (`young_new_partition`).
* Art. 5 n.º 8 "antecedência mínima de 10 dias úteis" is counted back from the start day: there are
  at least 10 working days (calendar as input) from the communication, whose day counts, to the eve.
* Art. 9: the convergence is stated as exact relations (values ×k), since the statute fixes no rounding.
  The 2026 planned average and the total needed for the raises are inputs. `convergence_quarters`: each of
  the three steps (¼, ⅓, ½ of the then-remaining gap) closes exactly one quarter of the original 2022 gap,
  so a below-average right reaches (v + 3A)/4 by 2025; the last quarter is closed by n.º 4 (uniform value
  from 2026). `reduction_stays_above_avg`: the proportional reduction keeps an above-average right at or
  above the average only if the total raise does not exceed the total excess — the text does not
  guarantee this (it holds when A is a true weighted average; noted, not a finding).
* Art. 11 n.º 1 "redução de 50 % sobre o montante" read as 50 % of the part above 100 000 € (main);
  the "whole amount" reading is encoded and `cap_readings_cliff` shows its cliff. Standardised UTA costs
  (n.º 3 b), n.º 4) use UTA in hundredths, floor-rounded (rounding not stated). A component whose
  declaration was not submitted by the PU deadline is not subtracted.
* Art. 12 n.º 2 a) "aplicando-se a regra a partir do ano de 2022": two readings (window's second year
  ≥ 2022, or both years ≥ 2022); `reversion_2022_readings` gives the only year where they differ.
* Art. 13 n.º 3 / n.º 4: "até cinco / dois anos antes da data mais antiga ... nas fontes" — the lag in years
  between start of activity and that reference date is an input. Company shares in basis points.
* Art. 29: iv) (tolerance, "considera-se a superfície determinada igual à candidata") is applied before
  ii)/iii); n.º 3 (determined > candidate → candidate) first of all. Aid area is returned doubled
  (half-ares) to keep the 1,5× factor exact. iii)'s bare "50 %" read with ii)'s base (determined area).
  When no rule of n.º 2 applies, the aid is computed on the determined area.

## Findings
* Art. 15 n.º 3 c) (depends on the reading): for categories c)–f) of art. 13 n.º 1 the number of
  rights is equal «Ao número de hectares elegíveis declarados pelo agricultor no PU», without the
  deduction that n.º 3 a) and b) make («deduzidos os direitos ao pagamento já detidos») and n.º 6
  makes for the order of the requests. Categories c) and e) are farmers who held rights in
  2018 to 2020.
  - If nothing is deducted, those who still hold rights when they apply end with more rights than
    eligible hectares (`cat_c_overallocates` vs `cat_young_no_overallocation`).
  - If the limit of n.º 8 a) («Ao número de hectares elegíveis detidos pelo agricultor») is on the
    total, counting the rights already held, these are deducted here too and the defect disappears.
    No definition encodes that second reading.
* `redist_sanction_nonmonotone`, `basic_vs_redist_gap`: depends on the reading. In art. 29 n.º 2 b),
  ii) reduces the redistributive aid when the difference is «igual ou inferior a 50 % da superfície
  determinada», and iii) is revoked (Portaria 482-A/2025/1). For the basic income aid, a) iii) gives
  no aid above 50 %.
  - If n.º 2 b) is all there is, an over-declaration above 50 % has no reduction while a smaller one
    has: the redistributive aid is not monotone in the determined area.
  - If the general national provisions that n.º 1 orders to apply, or the rules that n.º 2 keeps
    («sem prejuízo das regras estabelecidas no regulamento dos pedidos de ajuda e de pagamento»),
    cover that range, or if the repeal of iii) was meant to end that sanction, there is no defect.
    No theorem encodes this reading. Regulamento (UE) 2021/2116, which n.º 1 cites, is not in the
    DB.

## Notes (not findings)
* Art. 29 a)/b) ii) and iv) overlap (small areas: e.g. determined 1 ha, candidate 1,1 ha); iv) is a deeming
  rule and is applied first (`tolerance_overlaps_penalty`). In c), a difference ≤ 0,1 ha but > 20 % of the
  candidate area meets neither ii) nor iv); aid then follows the determined area's band.
* Art. 29 a) ii): the reduced area is never negative (`basic_aid_nonneg`).
* Art. 16 only covers non-activation "por um período de dois anos consecutivos"; reserve-origin rights
  revert after one year (art. 12 n.º 2 b)), so art. 16 cannot reach them (`reserve_right_no_art16`);
  the general EU force-majeure regime (Reg. 2021/2116 art. 3) was not read and may cover it.
* Art. 15 n.º 3 b) cites "o artigo anterior" = art. 14 (judicial / final administrative decisions), read
  in the DB; consistent.
* Art. 23 + 24: cliff at 100 ha — 100 ha get 2 400 €, 100,01 ha nothing (`redist_cliff_100ha`), intended.
* Art. 20 + 29 c) ii): an over-declaration of 0,11 ha removes the whole lump sum (`small_cliff`), intended.

## Left out
Art. 3 definitions other than g), h) (purely definitional); art. 5 n.º 3 (sent to the "Nomenclatura"
diploma); art. 12 n.º 1 envelope (anexo II, a parameter); art. 13 n.º 2 d) anexo III exclusions (the
hours are an input counting only non-excluded units); art. 15 n.º 7, 10, 11 (AGN discretion / 2025
redistribution: flags only); the anexo I CN conversion table (CN is an input).
-/

namespace Law.Acts.Portaria_54_D_2023.P007

open Law

/-- Area in ares (1 ha = 100 ares). -/
abbrev Ares := Nat

/-! ## Art. 3 — young and new farmers -/

/-- Source: Portaria 54-D/2023 [decreto] art. 3 g) (vigor 1900-01-01). Young farmer: aged 18–40 (inclusive) and installed for the first time (art. 13). -/
def isYoungFarmer (age : Nat) (firstInstallation : Bool) : Bool :=
  18 ≤ age && age ≤ 40 && firstInstallation

/-- Source: Portaria 54-D/2023 [decreto] art. 3 h) (vigor 1900-01-01). New farmer: over 40, formally holds and directly manages the holding, in the art. 13 conditions. -/
def isNewFarmer (age : Nat) (holderAndManager art13 : Bool) : Bool :=
  age > 40 && holderAndManager && art13

/-- The age bands of art. 3 g) and h) are disjoint and cover every age ≥ 18. -/
theorem young_new_partition (age : Nat) (h : 18 ≤ age) :
    (isYoungFarmer age true = true ∨ isNewFarmer age true true = true) ∧
    ¬ (isYoungFarmer age true = true ∧ isNewFarmer age true true = true) := by
  by_cases h40 : age ≤ 40
  · have : ¬ 40 < age := by omega
    simp [isYoungFarmer, isNewFarmer, h40, h, this]
  · have : 40 < age := by omega
    simp [isYoungFarmer, isNewFarmer, h40, this]

/-! ## Art. 5 — eligibility of agricultural parcels -/

/-- Source: Portaria 54-D/2023 [decreto] art. 5 n.º 4 (vigor 2024-05-25). Permanent pasture eligible if shrubs are controlled: mechanical cut at least every 3 years (waived for livestock holders grazing it), or authorised burning. -/
def pastureShrubControlled (yearsSinceLastCut : Nat) (grazingByOwnLivestock authorisedBurning : Bool) : Bool :=
  yearsSinceLastCut ≤ 3 || grazingByOwnLivestock || authorisedBurning

/-- Source: Portaria 54-D/2023 [decreto] art. 5 n.º 5 c) (vigor 2024-05-25). Linear and landscape elements count as eligible if they occupy ≤ 50 % of the parcel's useful area and do not significantly hinder farming. -/
def landscapeElementsEligible (elementArea usefulArea : Ares) (significantHindrance : Bool) : Bool :=
  2 * elementArea ≤ usefulArea && !significantHindrance

/-- Source: Portaria 54-D/2023 [decreto] art. 5 n.º 6 (vigor 2024-05-25). Baldio grazing subparcels eligible for commoners with a holding mark in the baldio's (or neighbouring) municipality, or associated with the baldio's mark and resident there. -/
def baldioGrazingEligible (commoner ownMarkLocal associatedToBaldioMark residentLocal : Bool) : Bool :=
  commoner && (ownMarkLocal || (associatedToBaldioMark && residentLocal))

/-- Source: Portaria 54-D/2023 [decreto] art. 5 n.º 7 (vigor 2024-05-25). Non-agricultural activities stay in the eligible hectare if they last ≤ 30 days and were communicated beforehand (n.º 8). -/
def nonAgActivityKeepsEligibility (durationDays : Nat) (communicatedInTime : Bool) : Bool :=
  durationDays ≤ 30 && communicatedInTime

/-- Communication at least 10 working days ahead, counted back from the start, identifying
subparcels, start, duration and purpose. Days are `Date.toDays` numbers; `workingDay` is the
calendar.

Source: Portaria 54-D/2023 [decreto] art. 5 n.º 8 (vigor 2024-05-25); DL 4/2015 [anexo] art. 87 b),
c) (vigor 1900-01-01), counted back. -/
def communicationInTime (workingDay : Nat → Bool) (commDay startDay : Nat)
    (contentsComplete : Bool) : Bool :=
  decide (Law.Prazos.addC workingDay (commDay - 1) 10 < startDay) && contentsComplete

/-- For an activity that starts on Friday 27 March 2026, Sunday the 15th is too late and Friday the
13th is in time. -/
example :
    let inTime := fun day : Date =>
      communicationInTime Law.Prazos.pt.biz day.toDays (Date.toDays ⟨2026, 3, 27⟩) true
    inTime ⟨2026, 3, 15⟩ = false ∧ inTime ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: Portaria 54-D/2023 [decreto] art. 5 n.º 1, n.º 9 (vigor 2024-05-25). Date by which subparcels must be at the farmer's disposal: the IFAP date, except in 2023 for PU submitted after 31 May 2023 (last PU submission date). -/
def availabilityDate (year : Nat) (puSubmitted ifapDate lastPUDate : Date) : Date :=
  if year = 2023 ∧ (⟨2023, 5, 31⟩ : Date) < puSubmitted then lastPUDate else ifapDate

/-! ## Art. 6 — minimum requirements -/

/-- Source: Portaria 54-D/2023 [decreto] art. 6 n.º 1, n.º 2 (vigor 1900-01-01). Active farmer with ≥ 0,5 ha eligible, or with ≥ 100 € of coupled animal aid requested in the year (both before reductions). -/
def directPaymentsMinimum (activeFarmer : Bool) (eligible : Ares) (animalAidCents : Cents) : Bool :=
  activeFarmer && (50 ≤ eligible || decide (10000 ≤ animalAidCents))

/-! ## Art. 9 — convergence of the value of payment rights -/

/-- Source: Portaria 54-D/2023 [decreto] art. 9 n.º 1, n.º 4 (vigor 1900-01-01). Rights held on 31-12-2022 convert 1:1 in 2023; rights exist only up to 2025, then a uniform per-hectare value applies. -/
def rightsExist (year : Nat) : Bool := 2023 ≤ year && year ≤ 2025

/-- Source: Portaria 54-D/2023 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Starting value: 2022 basic-payment value plus 2022 greening value, scaled by a proportional factor (milli-percent; exact, units of 10⁻⁵ cent). -/
def adjustedStartValue (bps2022 greening2022 : Cents) (factor : Rate) : Int :=
  scaled (bps2022 + greening2022) factor

/-- Source: Portaria 54-D/2023 [decreto] art. 9 n.º 3 a)–c) (vigor 1900-01-01). Fraction of the remaining gap closed for below-average rights: ¼ in 2023, ⅓ in 2024, ½ in 2025 (denominator returned). -/
def gapDenominator : Nat → Option Nat
  | 2023 => some 4
  | 2024 => some 3
  | 2025 => some 2
  | _ => none

/-- Source: Portaria 54-D/2023 [decreto] art. 9 n.º 3 a) i), b) i), c) i) (vigor 1900-01-01). Raise of a below-average right with gap denominator `k`: `k · new = (k−1)·v + A` (exact relation). -/
def raised (k : Int) (v avg new : Int) : Prop := k * new = (k - 1) * v + avg

/-- Source: Portaria 54-D/2023 [decreto] art. 9 n.º 3 a) ii), b) ii), c) ii) (vigor 1900-01-01). Above-average right reduced by its share of the total raise, proportional to its excess over the average: `red · totalExcess = totalRaise · (v − A)`. -/
def reducedBy (totalRaise totalExcess v avg red : Int) : Prop := red * totalExcess = totalRaise * (v - avg)

/-- Each convergence step closes exactly a quarter of the original gap; after 2025 the right is at (v+3A)/4. -/
theorem convergence_quarters (v avg v1 v2 v3 : Int)
    (h1 : raised 4 v avg v1) (h2 : raised 3 v1 avg v2) (h3 : raised 2 v2 avg v3) :
    4 * (v1 - v) = avg - v ∧ 4 * (v2 - v1) = avg - v ∧ 4 * (v3 - v2) = avg - v ∧ 4 * v3 = v + 3 * avg := by
  simp only [raised] at *
  omega

/-- The reduced right stays at or above the average iff (for any excess) the total raise ≤ total excess. -/
theorem reduction_stays_above_avg (R E v avg red : Int) (hE : 0 < E) (hv : avg ≤ v)
    (hRE : R ≤ E) (h : reducedBy R E v avg red) : avg ≤ v - red := by
  simp only [reducedBy] at h
  have h1 : R * (v - avg) ≤ E * (v - avg) := Int.mul_le_mul_of_nonneg_right hRE (by omega)
  have h2 : red * E ≤ (v - avg) * E := by rw [h, Int.mul_comm (v - avg)]; exact h1
  have := Int.le_of_mul_le_mul_right h2 hE
  omega

/-- If the total raise exceeds the total excess, the right with the largest excess is pushed below average. -/
example : reducedBy 20 10 110 100 20 ∧ 110 - 20 < 100 := by simp [reducedBy]

/-! ## Art. 11 — reduction of the basic income support -/

/-- Source: Portaria 54-D/2023 [decreto] art. 11 n.º 3 b), n.º 4 (vigor 1900-01-01). Standardised labour cost: UTA (hundredths) × INE average cost per UTA, floor-rounded. -/
def standardLabourCost (uta100 : Nat) (costPerUTA : Cents) : Cents := (uta100 : Int) * costPerUTA / 100

/-- Source: Portaria 54-D/2023 [decreto] art. 11 n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Labour costs subtracted: a) salaries declared (or standard cost on force majeure), b) unpaid regular labour at standard cost, c) contracting costs — each only if its declaration was submitted by the PU deadline. -/
def labourDeduction (salaries : Cents) (salariesDeclared forceMajeure : Bool) (salaryUTA100 : Nat)
    (unpaidUTA100 : Nat) (unpaidDeclared : Bool) (contracting : Cents) (contractingProved : Bool)
    (costPerUTA : Cents) : Cents :=
  (if salariesDeclared then salaries
   else if forceMajeure then standardLabourCost salaryUTA100 costPerUTA else 0)
  + (if unpaidDeclared then standardLabourCost unpaidUTA100 costPerUTA else 0)
  + (if contractingProved then contracting else 0)

/-- Source: Portaria 54-D/2023 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Reduction (units of 10⁻⁵ cent): 50 % of the part of (amount − labour) above 100 000 €. -/
def capReductionScaled (amount labour : Cents) : Int :=
  scaled (max 0 (amount - labour - 10000000)) 50000

/-- Payment after the reduction, in units of 10⁻⁵ cent. -/
def capPaymentScaled (amount labour : Cents) : Int := amount * 100000 - capReductionScaled amount labour

/-- Source: Portaria 54-D/2023 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Alternative reading: 50 % of the whole amount once it exceeds 100 000 € (labour ignored for the comparison). -/
def capPaymentWholeScaled (amount : Cents) : Int :=
  if amount > 10000000 then scaled amount 50000 else amount * 100000

/-- Main reading: never pays less than 100 000 € to someone entitled to more, and never cuts more than half. -/
theorem cap_bounds (amount labour : Cents) (h : 0 ≤ labour) (ha : 0 ≤ amount) :
    min amount 10000000 * 100000 ≤ capPaymentScaled amount labour ∧
    capPaymentScaled amount labour * 2 ≥ amount * 100000 := by
  unfold capPaymentScaled capReductionScaled scaled Cents at *
  rw [Int.min_def, Int.max_def]
  split <;> split <;> omega

/-- The whole-amount reading has a cliff: 100 000,01 € pays about 50 000 €, 100 000 € pays 100 000 €. -/
theorem cap_readings_cliff :
    capPaymentWholeScaled 10000001 < capPaymentWholeScaled 10000000 ∧
    capPaymentScaled 10000001 0 > capPaymentScaled 10000000 0 := by decide

/-! ## Art. 12 — national reserve -/

/-- Source: Portaria 54-D/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). 2023 reserve: 5 % linear cut of the indicative basic-income envelope (anexo II, input); exact, units of 10⁻⁵ cent. -/
def reserveCut (year : Nat) (envelope : Cents) : Int :=
  if year = 2023 then scaled envelope 5000 else 0

/-- Source: Portaria 54-D/2023 [decreto] art. 12 n.º 2 a), b), c) (vigor 1900-01-01). Reversion in year `y`: non-reserve rights unused in `y−1` and `y` (window second year ≥ 2022); reserve rights unused in `y ≥ 2023`; or voluntary return. -/
def reverts (fromReserve : Bool) (activated : Nat → Bool) (y : Nat) (voluntary : Bool) : Bool :=
  voluntary ||
  (if fromReserve then 2023 ≤ y && !activated y
   else 2022 ≤ y && !activated (y - 1) && !activated y)

/-- Alternative reading of a): both years of the window must be ≥ 2022. -/
def revertsBothYears (activated : Nat → Bool) (y : Nat) : Bool :=
  2023 ≤ y && !activated (y - 1) && !activated y

/-- The two readings of "a partir do ano de 2022" differ only for the window 2021–2022. -/
theorem reversion_2022_readings (act : Nat → Bool) (y : Nat) :
    reverts false act y false ≠ revertsBothYears act y →
      y = 2022 ∧ act 2021 = false ∧ act 2022 = false := by
  simp only [reverts, revertsBothYears, Bool.false_or, Bool.false_eq_true, ↓reduceIte]
  intro h
  by_cases hy : y = 2022
  · subst hy; cases h1 : act 2021 <;> cases h2 : act 2022 <;> simp_all
  · have : (decide (2022 ≤ y)) = decide (2023 ≤ y) := by
      by_cases h' : 2023 ≤ y
      · simp [h']; omega
      · simp [h']; omega
    rw [this] at h; exact absurd rfl h

/-- Source: Portaria 54-D/2023 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Of a beneficiary's rights to revert, the `k` lowest-valued go first. -/
def lowestFirst (k : Nat) (values : List Nat) : List Nat :=
  (sortAsc values).take k
where
  insertAsc (x : Nat) : List Nat → List Nat
    | [] => [x]
    | y :: ys => if x ≤ y then x :: y :: ys else y :: insertAsc x ys
  sortAsc : List Nat → List Nat
    | [] => []
    | x :: xs => insertAsc x (sortAsc xs)

example : lowestFirst 2 [300, 100, 200] = [100, 200] := by decide

/-! ## Art. 16 + 30 — force majeure -/

/-- Source: Portaria 54-D/2023 [decreto] art. 30 a), b), c) (vigor 1900-01-01). Extra force-majeure cases: verified professional incapacity > 6 months; unforeseeable expropriation of all or an important part of the holding; land consolidation. -/
def art30Case (incapacityMonths : Nat) (incapacityVerified : Bool)
    (expropriated wholeOrImportantPart foreseeableAtApplication : Bool) (consolidation : Bool) : Bool :=
  (incapacityMonths > 6 && incapacityVerified) ||
  (expropriated && wholeOrImportantPart && !foreseeableAtApplication) || consolidation

/-- Source: Portaria 54-D/2023 [decreto] art. 16 n.º 1, n.º 2 (vigor 1900-01-01). Non-reversion: rights unused two consecutive years (`y−1`, `y`) through force majeure, with a reasoned, evidenced request by the end of the PU period of year `y`. -/
def art16Relief (activated : Nat → Bool) (y : Nat) (forceMajeure evidence : Bool)
    (requestDay endPUSecondYear : Nat) : Bool :=
  !activated (y - 1) && !activated y && forceMajeure && evidence && decide (requestDay ≤ endPUSecondYear)

/-- Rights finally revert unless art. 16 relief applies. -/
def revertsAfterRelief (fromReserve : Bool) (act : Nat → Bool) (y : Nat) (fm ev : Bool) (req endPU : Nat) : Bool :=
  reverts fromReserve act y false && !art16Relief act y fm ev req endPU

/-- A reserve right unused only in year y (used in y−1) reverts even under force majeure: art. 16 cannot reach it. -/
theorem reserve_right_no_art16 (act : Nat → Bool) (y : Nat) (hy : 2023 ≤ y)
    (hprev : act (y - 1) = true) (hy' : act y = false) (ev : Bool) (req endPU : Nat) :
    revertsAfterRelief true act y true ev req endPU = true := by
  simp [revertsAfterRelief, reverts, art16Relief, hprev, hy', hy]

/-! ## Art. 13 — access to the national reserve -/

inductive Category | young | new | c | d | e | f | judicial
  deriving DecidableEq, Repr

/-- Training / competences of art. 13 n.º 2. Areas are CNAEF codes. -/
inductive Training
  | qual45 (area : Nat)
  | higher678 (agriForestAnimal : Bool)
  | empresario
  | ruralDev
  | ufcd (base50 : Bool) (otherHoursNotAnnexIII : Nat) (advisory : Bool)
  | qual2 (area : Nat)
  | higherUnits

/-- Source: Portaria 54-D/2023 [decreto] art. 13 n.º 2 a)–f) (vigor 1900-01-01). Required competence; level 2 (e)) counts only for young farmers. -/
def trainingOk (forYoung : Bool) : Training → Bool
  | .qual45 a => a == 621 || a == 622 || a == 623
  | .higher678 b => b
  | .empresario => true
  | .ruralDev => true
  | .ufcd b h adv => b && (150 ≤ h || adv)
  | .qual2 a => forYoung && (a == 621 || a == 622 || a == 623)
  | .higherUnits => true

/-- Inputs for the art. 13 n.º 1 categories (conditions over 2018, 2019 and 2020). -/
structure Applicant where
  active : Bool
  age : Nat
  /-- years between start of activity and the earliest date in official sources (n.º 3/4) -/
  startLag : Nat
  holderAndManager : Bool
  activatedMoreHaThanRights2018_20 : Bool
  noRightsButPU2018_20 : Bool
  inVulnerableZone : Bool
  training : List Training
  priorReserveSameCategory : Bool

/-- Source: Portaria 54-D/2023 [decreto] art. 13 n.º 1 a)–f), n.º 3, n.º 4 (vigor 1900-01-01). The category condition (young: first installation, start ≤ 5 years before; new: start ≤ 2 years before). -/
def categoryCondition (a : Applicant) : Category → Bool
  | .young => isYoungFarmer a.age (a.holderAndManager && a.startLag ≤ 5)
  | .new => isNewFarmer a.age a.holderAndManager (a.startLag ≤ 2)
  | .c => a.activatedMoreHaThanRights2018_20 && a.inVulnerableZone
  | .d => a.noRightsButPU2018_20 && a.inVulnerableZone
  | .e => a.activatedMoreHaThanRights2018_20 && !a.inVulnerableZone
  | .f => a.noRightsButPU2018_20 && !a.inVulnerableZone
  | .judicial => false

/-- Source: Portaria 54-D/2023 [decreto] art. 13 n.º 1, n.º 2 (vigor 1900-01-01). Single allocation 2023–2025, no earlier reserve allocation in the same category, condition met by the PU deadline, training for a)/b). -/
def reserveAccess (a : Applicant) (cat : Category) (year : Nat) : Bool :=
  a.active && 2023 ≤ year && year ≤ 2025 && !a.priorReserveSameCategory && categoryCondition a cat &&
  (match cat with
   | .young => a.training.any (trainingOk true)
   | .new => a.training.any (trainingOk false)
   | _ => true)

/-- A company partner (shares in basis points of capital). -/
structure Partner where
  qualifying : Bool   -- young (n.º 5) or new (n.º 7) farmer
  manager : Bool
  shareBp : Nat
  training : List Training

/-- Source: Portaria 54-D/2023 [decreto] art. 13 n.º 5, n.º 6 (vigor 1900-01-01). Quota company applying under a): young partners are managers, jointly hold a majority, each > 25 %, and at least one has the training. -/
def youngCompanyOk (agriObject : Bool) (ps : List Partner) : Bool :=
  let ys := ps.filter (·.qualifying)
  agriObject && !ys.isEmpty && ys.all (fun p => p.manager && 2500 < p.shareBp) &&
  5000 < (ys.map (·.shareBp)).sum && ys.any (fun p => p.training.any (trainingOk true))

/-- Source: Portaria 54-D/2023 [decreto] art. 13 n.º 7, n.º 8 (vigor 1900-01-01). Quota company applying under b): new-farmer partners are managers, jointly hold a majority, at least one has the training. -/
def newCompanyOk (agriObject : Bool) (ps : List Partner) : Bool :=
  let ys := ps.filter (·.qualifying)
  agriObject && !ys.isEmpty && ys.all (·.manager) &&
  5000 < (ys.map (·.shareBp)).sum && ys.any (fun p => p.training.any (trainingOk false))

theorem sum_gt_of_all (l : List Partner) (h : l.all (fun p => p.manager && 2500 < p.shareBp) = true) :
    2501 * l.length ≤ (l.map (·.shareBp)).sum := by
  induction l with
  | nil => simp
  | cons p t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    have := ih h.2
    omega

/-- Under n.º 5 at most three young partners can qualify (each must hold > 25 %). -/
theorem young_company_at_most_three (ag : Bool) (ps : List Partner)
    (h : youngCompanyOk ag ps = true)
    (htot : ((ps.filter (·.qualifying)).map (·.shareBp)).sum ≤ 10000) :
    (ps.filter (·.qualifying)).length ≤ 3 := by
  simp only [youngCompanyOk, Bool.and_eq_true] at h
  have := sum_gt_of_all _ h.1.1.2
  omega

/-! ## Art. 15 — allocation from the national reserve -/

/-- Source: Portaria 54-D/2023 [decreto] art. 15 n.º 9 (vigor 2024-12-31). Baldio areas: only categories a), b) and art. 14, with own ruminant/equine stocking ≥ 0,2 CN per ha of baldio (CN in hundredths). -/
def baldioAllocationAllowed (cat : Category) (cn100 : Nat) (baldioArea : Ares) : Bool :=
  (cat == .young || cat == .new || cat == .judicial) && baldioArea ≤ 5 * cn100

/-- Source: Portaria 54-D/2023 [decreto] art. 15 n.º 3 a)–c), n.º 8 a), b) (vigor 2024-12-31). Rights allocated (hundredths): a)/b) eligible ha minus rights held; art. 14 min(decision, ha) minus held; c)–f) eligible ha declared (owned or leased); capped by ha owned / leased ≥ 5 years and, in baldio, by use rights. -/
def rightsAllocated (cat : Category) (eligibleHa held judicialN ownedLeased5y : Ares)
    (baldio : Bool) (baldioUseRights : Ares) : Ares :=
  let base := match cat with
    | .young | .new => eligibleHa - held
    | .judicial => min judicialN eligibleHa - held
    | _ => eligibleHa
  let capped := min base ownedLeased5y
  if baldio then min capped baldioUseRights else capped

/-- Source: Portaria 54-D/2023 [decreto] art. 15 n.º 4, n.º 5, n.º 6 (vigor 2024-12-31). Service order: priority categories a)–d) and art. 14 first (linear cut if short), then e), then f); within a shortfall, ascending net eligible hectares. Lower key is served first. -/
def serviceKey (cat : Category) (eligibleHa held : Ares) : Nat × Nat :=
  (match cat with | .e => 1 | .f => 2 | _ => 0, eligibleHa - held)

/-- Source: Portaria 54-D/2023 [decreto] art. 15 n.º 4 (vigor 2024-12-31). Linear reduction of all rights when priority demand exceeds the reserve. -/
def linearCutNeeded (priorityDemand available : Cents) : Bool := decide (available < priorityDemand)

/-- Finding (depends on the reading): if held rights are not deducted for c)–f), a c)/e) holder ends
with more rights than eligible ha. If the limit of n.º 8 a) counts the rights already held, the
defect disappears. -/
theorem cat_c_overallocates (H h : Ares) (hh : 0 < h) :
    H < h + rightsAllocated .c H h 0 H false 0 ∧ H < h + rightsAllocated .e H h 0 H false 0 := by
  simp [rightsAllocated]; omega

/-- For a)/b) the rights held plus allocated equal the eligible hectares exactly. -/
theorem cat_young_no_overallocation (H h : Ares) (h0 : h ≤ H) :
    h + rightsAllocated .young H h 0 H false 0 = H := by
  unfold Ares at *
  simp only [rightsAllocated, Nat.min_def, Bool.false_eq_true, ↓reduceIte]
  split <;> omega

/-- The same holder (10 ha of rights, 15 ha eligible, all owned) gets 15 ha of rights under e), 5 under a). -/
example : rightsAllocated .e 1500 1000 0 1500 false 0 = 1500 ∧
    rightsAllocated .young 1500 1000 0 1500 false 0 = 500 := by decide

/-! ## Art. 20 — small farmers -/

/-- Source: Portaria 54-D/2023 [decreto] art. 20 n.º 1 a)–c) (vigor 1900-01-01). Lump sum: ≤ 1 ha 500 €; > 1 and ≤ 2 ha 850 €; > 2 ha 1050 €. -/
def smallFarmerAmount (ha : Ares) : Cents :=
  if ha ≤ 100 then 50000 else if ha ≤ 200 then 85000 else 105000

/-- Source: Portaria 54-D/2023 [decreto] art. 20 n.º 2 a), b) (vigor 1900-01-01). Hectares counted: with activated rights in 2023–2025, eligible in 2026–2027. -/
def smallFarmerArea (year : Nat) (haWithActivatedRights eligibleHa : Ares) : Option Ares :=
  if 2023 ≤ year ∧ year ≤ 2025 then some haWithActivatedRights
  else if 2026 ≤ year ∧ year ≤ 2027 then some eligibleHa else none

theorem smallFarmerAmount_mono (a b : Ares) (h : a ≤ b) : smallFarmerAmount a ≤ smallFarmerAmount b := by
  unfold smallFarmerAmount Cents Ares at *; split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## Art. 23–24 — redistributive support -/

/-- Source: Portaria 54-D/2023 [decreto] art. 23 a), b) (vigor 1900-01-01). Beneficiaries: active farmers on the mainland with a holding ≤ 100 ha eligible, activating basic-income rights (2023–2025) or receiving basic income on declared eligible ha (2026–2027). -/
def redistBeneficiary (year : Nat) (active mainland activatesRights receivesBasic : Bool) (farmHa : Ares) : Bool :=
  active && mainland && farmHa ≤ 10000 &&
  ((2023 ≤ year && year ≤ 2025 && activatesRights) || (2026 ≤ year && year ≤ 2027 && receivesBasic))

/-- Source: Portaria 54-D/2023 [decreto] art. 24 (vigor 1900-01-01). 120 € per eligible ha (1,20 € per are), up to 20 ha per holding. -/
def redistAmount (eligibleHa : Ares) : Cents := 120 * (min eligibleHa 2000 : Nat)

/-- Payment for a holding of `farmHa` (all eligible) in 2024. -/
def redistPayment (farmHa : Ares) : Cents :=
  if redistBeneficiary 2024 true true true true farmHa then redistAmount farmHa else 0

theorem redist_max (a : Ares) : redistPayment a ≤ 240000 := by
  unfold redistPayment redistAmount Cents at *; split <;> omega

theorem redist_cliff_100ha : redistPayment 10000 = 240000 ∧ redistPayment 10001 = 0 := by decide

/-! ## Art. 29 — over-declaration sanctions -/

/-- Source: Portaria 54-D/2023 [decreto] art. 29 n.º 2 a) iv) (vigor 2026-01-01). Tolerance: difference ≤ 0,1 ha and ≤ 20 % of the candidate area. -/
def tolerated (cand det : Int) : Bool := decide (cand - det ≤ 10 ∧ 5 * (cand - det) ≤ cand)

/-- Source: Portaria 54-D/2023 [decreto] art. 29 n.º 2 a) i)–iv), n.º 3 (vigor 2026-01-01). Basic income: candidate = min(rights, declared); aid area ×2: tolerance → candidate; > 50 % → 0; > 3 % or > 2 ha → determined − 1,5 × difference; else determined. -/
def basicAidX2 (rights declared det : Int) : Int :=
  let c := min rights declared
  if c ≤ det then 2 * c
  else if tolerated c det then 2 * c
  else if 2 * (c - det) > det then 0
  else if 100 * (c - det) > 3 * det ∨ c - det > 200 then 2 * det - 3 * (c - det)
  else 2 * det

/-- Source: Portaria 54-D/2023 [decreto] art. 29 n.º 2 b) i), ii), iv), n.º 3 (vigor 2026-01-01). Redistributive: candidate = min(declared, 20 ha); iii) revoked, so ii) applies only up to 50 %. -/
def redistAidX2 (declared det : Int) : Int :=
  let c := min declared 2000
  if c ≤ det then 2 * c
  else if tolerated c det then 2 * c
  else if 2 * (c - det) ≤ det ∧ (100 * (c - det) > 3 * det ∨ c - det > 200) then 2 * det - 3 * (c - det)
  else 2 * det

/-- Source: Portaria 54-D/2023 [decreto] art. 29 n.º 2 c) i), ii), iv), n.º 3 (vigor 2026-01-01). Small farmers: candidate = min(rights, declared); difference > 0,1 ha → nothing; tolerance → band of the candidate area; else band of the determined area (art. 20). -/
def smallAid (rights declared det : Nat) : Cents :=
  let c := min rights declared
  if c ≤ det then smallFarmerAmount c
  else if c - det > 10 then 0
  else if 5 * (c - det) ≤ c then smallFarmerAmount c
  else smallFarmerAmount det

theorem basic_aid_nonneg (r d det : Int) (hr : 0 ≤ r) (hd : 0 ≤ d) : 0 ≤ basicAidX2 r d det := by
  unfold basicAidX2 tolerated at *
  simp only [Int.min_def]
  split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Finding that depends on the reading: if art. 29 n.º 2 b) is all there is, the redistributive aid
is not monotone in the determined area (20 ha candidate: 12 ha determined → aid on 12 ha; 14 ha →
aid on 5 ha). If the rules kept by n.ºs 1 and 2 cover that range, or the repeal of iii) was meant,
there is no defect. -/
theorem redist_sanction_nonmonotone :
    redistAidX2 2000 1200 = 2 * 1200 ∧ redistAidX2 2000 1400 = 2 * 500 := by decide

/-- By n.º 2 alone, the same over-declaration (> 50 %) gives no basic income aid and leaves the
redistributive aid without reduction. -/
theorem basic_vs_redist_gap : basicAidX2 2000 2000 1200 = 0 ∧ redistAidX2 2000 1200 = 2400 := by decide

/-- ii) and iv) overlap: 1 ha determined, 1,1 ha candidate is > 3 % yet tolerated. -/
theorem tolerance_overlaps_penalty :
    tolerated 110 100 = true ∧ 100 * (110 - 100) > 3 * (100 : Int) ∧ basicAidX2 110 110 100 = 220 := by decide

/-- Over-declaring 0,11 ha loses the whole 1050 € lump sum. -/
theorem small_cliff : smallAid 300 300 289 = 0 ∧ smallAid 289 289 289 = 105000 := by decide

end Law.Acts.Portaria_54_D_2023.P007
