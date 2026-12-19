import Law.Common

/-!
# Portaria 54-I/2023 (apoios associados ao rendimento e pagamento específico para o algodão), batch 007

## Articles formalized
Diploma: 3 (definitions: novilha, vaca, pequeno ruminante, OP, falsa sementeira), 6 (minimum requirements for
direct payments: 0,5 ha or € 100 of coupled animal payments), 11 (suckler cow: conditions, 18/24-month calving
window, Anexo I exclusion, 20 % / 40 % heifer cap with the 2-5 animal exception), 13 (small ruminants: minimum 10
eligible animals), 15 (dairy cow: delivery of milk, 16-month calving window, Anexo I breeds, 20 % heifer cap),
18 (rice: 0,5 ha, flooding, sown by 30 June), 18-A (fallow with false seeding, 33 % cap), 25 (straw cereals: 1 ha,
0,75 / 1,5 t/ha, OP channel, 31 March data deadline), 27 (grain maize: 1 ha, 7 t/ha, OP channel), 31 (certified seed
multiplication: 0,3 ha, 30 June proof for spring-summer species), 33 (cotton: conditions, districts, two-year
rotation limit, quality), 35 (payment: unit amount x count, envelope, cotton formula with 360 ha base area and
proportional reduction, 20 % organic uplift for seeds), 37 (reductions: animal identification, 20 % / 30 % animal
bands, area tolerance and 1,5x penalty, candidate-area ceiling).
Triaged: none.

## Modelling choices and readings
* Areas are in square metres (`Nat`, 1 ha = 10 000 m²), production in kg, money in cents.
* Annex contents (Anexo I breeds, Anexo IV species, Anexo V/VII unit amounts, Anexo VI/VIII envelopes, Anexo IX
  varieties) and the art. 9 n.º 2 retention exception are inputs; nothing from them is restated here.
* "em função do envelope financeiro" (35 n.º 2-4) is read as a pro-rata reduction when total demand exceeds the
  envelope (`envelopeAdjusted`); the portaria does not state the mechanism.
* "Tenham parido nos últimos N meses": calving date in `[ref - N months, ref]`, with the reference date an input
  (the article does not fix it); day-of-month clipped to month length.
* Heifer cap (11 n.º 2/4, 15 n.º 2): the base "número de animais elegíveis ao pagamento" is read as cows plus the
  heifers admitted, so the admitted number is the largest `k` (not above the candidates) for which the cap holds with
  total `cows + k` (`eligibleHeifers`). The 2-5 exception is tested on that same total. Heifers must also meet the
  identification, retention and breed conditions of the cows. `heifer_exception_binds_in_drought`: under the 40 %
  drought cap the exception lowers a 5-animal holding to 1 heifer while 6 animals allow 2.
* 11 n.º 5 (24 months the year after a drought) applies to the suckler payment of art. 11 only.
* 25 n.º 1 b)/c) are alternatives by crop and d)/e) alternatives by marketing channel (e) applies "nas situações não
  abrangidas na alínea anterior"); same for 27 n.º 1 c)/d).
* 25 n.º 3 / 27 n.º 3: OP data submitted after 31 March of the following year is not considered, so the productivity
  test fails.
* 31 n.º 2: for spring-summer species the DGAV approval may be shown up to 30 June; for others it must be shown with
  the application (an input).
* 33 n.º 3 "mais de dois anos consecutivos": eligible iff at most one immediately preceding consecutive year of cotton.
* 37 n.º 4 applies only when declared > determined; otherwise the base is the declared number. 37 n.º 6 b) "superior a
  50 %" is read as 50 % of the determined area, as in a). Where none of 37 n.º 6 a)-c) applies (difference above
  0,1 ha but at most 3 % and at most 2 ha) the aid is on the determined area.
* 37 n.º 3 b) "apenas um animal ... tiver perdido dois meios" is a holding-level condition: if two or more animals
  lost both marks none of them is saved (`two_animals_lost_both_marks_none_saved`).

## Notes (not findings)
* 37 n.º 6 a) and c) overlap: candidate 1 ha, determined 0,9 ha gives a 0,1 ha difference that is > 3 % of the
  determined area (a) and ≤ 0,1 ha and ≤ 20 % of the candidate area (c). Applying c) first (a deeming rule, read here as
  prior) pays 1 ha; applying a) pays 0,75 ha (`area_tolerance_readings_differ`). The text gives no order; c) as a
  "considera-se" rule on the input is the natural reading. c) never overlaps b) (`area_tolerance_excludes_b`).
* 35 n.º 4 multiplies hectares by 2,2 t/ha and by a reference amount "por hectare"; the units do not compose (a per
  tonne amount would), but the number obtained is the same, so this changes nothing.
* 11 n.º 3 excludes the Anexo I breeds and 15 n.º 1 d) requires them: no cow qualifies for both
  (`suckler_and_dairy_disjoint`).
* 37 n.º 4 and n.º 6 have intended cliffs (20 % / 30 % for animals, 50 % for area) shown by `animal_band_cliff`.
* The definitions of «efetivo elegível» (3 a)) and OP (3 c), by reference to Portarias 298/2019 and 123/2021) are
  carried as inputs.

## Findings
None.

## Left out
Title IV of Reg. (UE) 2021/2116 and other national reductions (37 n.º 1), definitions of Portaria 54-L/2023
(37 n.º 8), the Anexo III contract model, the SIGC procedure of 35 n.º 1, and the ginning company's own quality
criteria (33 n.º 5, an input).
-/

namespace Law.Acts.Portaria_54_I_2023.P007

open Law

/-! ### Dates -/

/-- Date `n` months before `t`, day clipped to the month length. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - n
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Calved within the last `n` months before reference date `ref`. -/
def calvedWithin (calving ref : Date) (n : Nat) : Bool :=
  decide (subMonths ref n ≤ calving) && decide (calving ≤ ref)

/-! ### Art. 3 — definitions -/

inductive Species | bovine | caprine | ovine | other
  deriving DecidableEq, Repr

structure Animal where
  species : Species
  female : Bool
  ageMonths : Nat
  hasCalved : Bool
  deriving Repr

/-- Source: Portaria 54-I/2023 [decreto] art. 3 b) (vigor 2026-01-01). «Novilha»: bovine female aged 8 months or
more that has not calved. -/
def isNovilha (a : Animal) : Bool :=
  a.species == .bovine && a.female && 8 ≤ a.ageMonths && !a.hasCalved

/-- Source: Portaria 54-I/2023 [decreto] art. 3 e) (vigor 2026-01-01). «Vaca»: bovine female that has calved. -/
def isVaca (a : Animal) : Bool :=
  a.species == .bovine && a.female && a.hasCalved

/-- Source: Portaria 54-I/2023 [decreto] art. 3 d) (vigor 2026-01-01). «Pequeno ruminante»: caprine or ovine female
aged at least one year. -/
def isPequenoRuminante (a : Animal) : Bool :=
  (a.species == .caprine || a.species == .ovine) && a.female && 12 ≤ a.ageMonths

/-- Source: Portaria 54-I/2023 [decreto] art. 3 f) (vigor 2026-01-01). «Falsa sementeira»: seedbed prepared as for
normal sowing (usual tillage and irrigation), no sowing, weeds induced and removed exclusively mechanically. -/
structure FalseSeeding where
  seedbedPreparedAsNormal : Bool
  noSowing : Bool
  weedsRemovedOnlyMechanically : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 3 f) (vigor 2026-01-01). Whether a practice is a false seeding. -/
def FalseSeeding.valid (f : FalseSeeding) : Bool :=
  f.seedbedPreparedAsNormal && f.noSowing && f.weedsRemovedOnlyMechanically

theorem vaca_novilha_disjoint (a : Animal) : ¬ (isVaca a = true ∧ isNovilha a = true) := by
  cases a with
  | mk s f age c => cases c <;> simp [isVaca, isNovilha]

/-! ### Art. 6 — minimum requirements -/

/-- Source: Portaria 54-I/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Active farmer with eligible area ≥ 0,5 ha
(before reductions), or (n.º 2) with coupled animal payments requested/granted ≥ € 100 in the calendar year. -/
def directPaymentsMinimum (activeFarmer : Bool) (eligibleAreaM2 : Nat) (animalPaymentsCents : Nat) : Bool :=
  activeFarmer && (5000 ≤ eligibleAreaM2 || 10000 ≤ animalPaymentsCents)

/-! ### Art. 11 / 15 — bovines -/

structure Bovine where
  animal : Animal
  sniraRegistered : Bool
  /-- held during the retention period, or covered by art. 9 n.º 2 (input) -/
  retainedOrExcused : Bool
  calvingDate : Option Date
  beefBreedOrCross : Bool
  inSucklerHerd : Bool
  anexoIBreed : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 11 n.º 1 (vigor 2024-03-05). Suckler cow conditions a)-d), Anexo I
exclusion (n.º 3), calving window 18 months, or 24 months in the year after a declared severe/extreme drought (n.º 5). -/
def sucklerCowEligible (yearAfterDrought : Bool) (ref : Date) (b : Bovine) : Bool :=
  isVaca b.animal && b.sniraRegistered && b.retainedOrExcused &&
  (match b.calvingDate with
   | some d => calvedWithin d ref (if yearAfterDrought then 24 else 18)
   | none => false) &&
  b.beefBreedOrCross && b.inSucklerHerd && !b.anexoIBreed

/-- Source: Portaria 54-I/2023 [decreto] art. 11 n.º 2 (vigor 2024-03-05). Candidate heifer for the suckler payment
(identification, retention and breed conditions as for cows). -/
def sucklerHeiferCandidate (b : Bovine) : Bool :=
  isNovilha b.animal && b.sniraRegistered && b.retainedOrExcused &&
  b.beefBreedOrCross && b.inSucklerHerd && !b.anexoIBreed

/-- Source: Portaria 54-I/2023 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Dairy cow conditions a)-d), for a farmer who
delivers milk or dairy products during the retention period; calving within 16 months; Anexo I breed or cross. -/
def dairyCowEligible (deliversMilk : Bool) (ref : Date) (b : Bovine) : Bool :=
  deliversMilk && isVaca b.animal && b.sniraRegistered && b.retainedOrExcused &&
  (match b.calvingDate with
   | some d => calvedWithin d ref 16
   | none => false) &&
  b.anexoIBreed

/-- Source: Portaria 54-I/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Candidate heifer for the dairy payment. -/
def dairyHeiferCandidate (deliversMilk : Bool) (b : Bovine) : Bool :=
  deliversMilk && isNovilha b.animal && b.sniraRegistered && b.retainedOrExcused && b.anexoIBreed

/-- Cap test for `k` heifers next to `cows` cows: with total `n = cows + k` in 2..5 at most one heifer, otherwise
`k ≤ pct % · n`. -/
def heiferCapOk (pct cows k : Nat) : Bool :=
  let n := cows + k
  if 2 ≤ n && n ≤ 5 then k ≤ 1 else 100 * k ≤ pct * n

/-- Largest `k ≤ h` satisfying `p`, or 0. -/
def findMax (p : Nat → Bool) : Nat → Nat
  | 0 => 0
  | k + 1 => if p (k + 1) then k + 1 else findMax p k

theorem findMax_le (p : Nat → Bool) (h : Nat) : findMax p h ≤ h := by
  induction h with
  | zero => simp [findMax]
  | succ k ih => simp only [findMax]; split <;> omega

/-- Source: Portaria 54-I/2023 [decreto] art. 11 n.º 2 (vigor 2024-03-05). Heifers admitted: up to 20 % of the
eligible animals (40 % under declared severe/extreme drought, n.º 4); holdings with 2-5 eligible animals: one heifer. -/
def sucklerHeifersAdmitted (drought : Bool) (cows candidates : Nat) : Nat :=
  findMax (heiferCapOk (if drought then 40 else 20) cows) candidates

/-- Source: Portaria 54-I/2023 [decreto] art. 11 n.º 4 (vigor 2024-03-05). Number of animals eligible for the suckler
payment: eligible cows plus admitted heifers (40 % cap in declared drought). -/
def sucklerEligibleCount (drought yearAfterDrought : Bool) (ref : Date) (herd : List Bovine) : Nat :=
  let cows := (herd.filter (sucklerCowEligible yearAfterDrought ref)).length
  let hs := (herd.filter sucklerHeiferCandidate).length
  cows + sucklerHeifersAdmitted drought cows hs

/-- Source: Portaria 54-I/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Number of animals eligible for the dairy
payment: eligible cows plus heifers up to 20 % (one heifer for 2-5 animals). -/
def dairyEligibleCount (deliversMilk : Bool) (ref : Date) (herd : List Bovine) : Nat :=
  let cows := (herd.filter (dairyCowEligible deliversMilk ref)).length
  let hs := (herd.filter (dairyHeiferCandidate deliversMilk)).length
  cows + findMax (heiferCapOk 20 cows) hs

/-- Anexo I breeds are excluded from the suckler payment and required for the dairy payment. -/
theorem suckler_and_dairy_disjoint (y dm : Bool) (r1 r2 : Date) (b : Bovine) :
    ¬ (sucklerCowEligible y r1 b = true ∧ dairyCowEligible dm r2 b = true) := by
  intro ⟨h1, h2⟩
  simp only [sucklerCowEligible, dairyCowEligible, Bool.and_eq_true, Bool.not_eq_true'] at h1 h2
  rw [h1.2] at h2
  exact Bool.false_ne_true h2.2

theorem heifers_admitted_le (d : Bool) (c h : Nat) : sucklerHeifersAdmitted d c h ≤ h :=
  findMax_le _ _

/-- Under the 40 % drought cap the 2-5 exception restricts: 3 cows + 2 heifers → 1 heifer (4 animals), while 4 cows +
2 heifers → 2 heifers (6 animals). Without drought both get 1. -/
theorem heifer_exception_binds_in_drought :
    sucklerHeifersAdmitted true 3 2 = 1 ∧ sucklerHeifersAdmitted true 4 2 = 2 ∧
    sucklerHeifersAdmitted false 3 2 = 1 ∧ sucklerHeifersAdmitted false 4 2 = 1 := by decide

/-- Outside the 2-5 exception, the 20 % cap on the total is `4 · heifers ≤ cows` (checked for herds up to 40). -/
theorem heifer_cap_general_bounded :
    ∀ c < 40, ∀ h < 12, 6 ≤ c + sucklerHeifersAdmitted false c h →
      4 * sucklerHeifersAdmitted false c h ≤ c := by decide

/-! ### Art. 13 — small ruminants -/

structure SmallRuminant where
  animal : Animal
  sniraRegistered : Bool
  retainedOrExcused : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 13 (vigor 1900-01-01). Eligible ewes/goats (identified in SNIRA,
retained), counted only if the holding totals at least 10 eligible animals. -/
def smallRuminantEligibleCount (flock : List SmallRuminant) : Nat :=
  let n := (flock.filter fun s =>
    isPequenoRuminante s.animal && s.sniraRegistered && s.retainedOrExcused).length
  if 10 ≤ n then n else 0

/-! ### Art. 18 / 18-A — rice -/

structure RiceClaim where
  eligibleAreaM2 : Nat
  fullySownWithRice : Bool
  systematisedForRice : Bool
  floodingOnlyIrrigation : Bool
  sowingDate : Date
  keptUntilMilkyGrain : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 18 (vigor 1900-01-01). Rice payment: ≥ 0,5 ha wholly sown/planted with
rice on systematised subparcels irrigated only by flooding, sown by 30 June of the PU year and kept to milky grain. -/
def riceEligible (puYear : Nat) (c : RiceClaim) : Bool :=
  5000 ≤ c.eligibleAreaM2 && c.fullySownWithRice && c.systematisedForRice && c.floodingOnlyIrrigation &&
  decide (c.sowingDate ≤ ⟨puYear, 6, 30⟩) && c.keptUntilMilkyGrain

/-- Source: Portaria 54-I/2023 [decreto] art. 18-A n.º 1 (vigor 2026-01-01). A fallow subparcel may be claimed by a rice
beneficiary, within the commitment, under false seeding, if wholly sown with rice in the two preceding years. -/
def riceFallowSubparcelEligible (riceBeneficiary inCommitment : Bool) (fs : FalseSeeding)
    (fullRiceYearMinus1 fullRiceYearMinus2 : Bool) : Bool :=
  riceBeneficiary && inCommitment && fs.valid && fullRiceYearMinus1 && fullRiceYearMinus2

/-- Source: Portaria 54-I/2023 [decreto] art. 18-A n.º 2 (vigor 2026-01-01). Fallow area claimed ≤ 33 % of the total
area eligible for the rice payment. -/
def riceFallowCapOk (fallowM2 totalEligibleM2 : Nat) : Bool :=
  100 * fallowM2 ≤ 33 * totalEligibleM2

/-! ### Art. 25 / 27 — cereals and maize -/

inductive Cereal | aveia | centeio | triticale | cevada | trigoDuro | trigoMole
  deriving DecidableEq, Repr

/-- Source: Portaria 54-I/2023 [decreto] art. 25 n.º 1 b) (vigor 1900-01-01). Minimum yield in kg/ha: 750 for oats,
rye, triticale; 1 500 for barley, durum and soft wheat (n.º 1 c)). -/
def cerealMinKgPerHa : Cereal → Nat
  | .aveia | .centeio | .triticale => 750
  | .cevada | .trigoDuro | .trigoMole => 1500

/-- Production (kg) over area (m²) reaches `minKgHa`. -/
def yieldOk (productionKg areaM2 minKgHa : Nat) : Bool :=
  minKgHa * areaM2 ≤ productionKg * 10000

/-- Source: Portaria 54-I/2023 [decreto] art. 25 n.º 3 (vigor 1900-01-01). OP data counts only if made available on
iDigital by 31 March of the following year (same rule in art. 27 n.º 3). -/
def opDataCounted (claimYear : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ ⟨claimYear + 1, 3, 31⟩)

structure CropClaim where
  areaM2 : Nat
  productionKg : Nat
  opDataSubmitted : Date
  /-- member of a recognised OP or producer associated to a legal-person member -/
  opMember : Bool
  /-- contract with an OP under Anexo III -/
  opContract : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Straw cereals: ≥ 1 ha, crop-specific
minimum yield (verified on OP data by 31 March of year+1), marketed through an OP as member or by contract (n.º 2). -/
def cerealEligible (claimYear : Nat) (crop : Cereal) (c : CropClaim) : Bool :=
  10000 ≤ c.areaM2 &&
  opDataCounted claimYear c.opDataSubmitted && yieldOk c.productionKg c.areaM2 (cerealMinKgPerHa crop) &&
  (c.opMember || c.opContract)

/-- Source: Portaria 54-I/2023 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Grain maize: ≥ 1 ha, ≥ 7 t/ha (OP data by
31 March of year+1, n.º 3), marketed through an OP as member or by contract (n.º 2). -/
def maizeEligible (claimYear : Nat) (c : CropClaim) : Bool :=
  10000 ≤ c.areaM2 &&
  opDataCounted claimYear c.opDataSubmitted && yieldOk c.productionKg c.areaM2 7000 &&
  (c.opMember || c.opContract)

/-! ### Art. 31 — certified seed multiplication -/

structure SeedClaim where
  dgavApproved : Bool
  springSummer : Bool
  approvalShownWithApplication : Bool
  approvalShownOn : Option Date
  certifiedAreaM2 : Nat
  catalogueVarietyFromBaseSeedAnexoIV : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 31 n.º 1 (vigor 2024-03-05). DGAV-approved multiplication fields
(for spring-summer species shown up to 30 June of the application year, n.º 2), ≥ 0,3 ha, catalogue variety from
first-generation/base/pre-base seed of an Anexo IV species. -/
def seedEligible (year : Nat) (s : SeedClaim) : Bool :=
  s.dgavApproved &&
  (s.approvalShownWithApplication ||
    (s.springSummer && match s.approvalShownOn with
      | some d => decide (d ≤ ⟨year, 6, 30⟩)
      | none => false)) &&
  3000 ≤ s.certifiedAreaM2 && s.catalogueVarietyFromBaseSeedAnexoIV

/-! ### Art. 33 — cotton -/

inductive District | beja | casteloBranco | evora | faro | portalegre | other
  deriving DecidableEq, Repr

structure CottonClaim where
  ncCode520100 : Bool
  irrigatedKeptToBollOpeningHarvested : Bool
  plantsPerHa : Nat
  anexoIXVariety : Bool
  district : District
  /-- immediately preceding consecutive years with cotton on the same subparcel -/
  priorConsecutiveCottonYears : Nat
  /-- delivered to and accepted by an authorised ginning company under contract (n.º 4), with declaration (n.º 5) -/
  deliveredAcceptedByGinner : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Cotton conditions a)-d), districts (n.º 2),
at most two consecutive years on the subparcel (n.º 3), sound and marketable quality via ginner (n.º 4-5). -/
def cottonEligible (c : CottonClaim) : Bool :=
  c.ncCode520100 && c.irrigatedKeptToBollOpeningHarvested && 100000 ≤ c.plantsPerHa && c.anexoIXVariety &&
  c.district != .other && c.priorConsecutiveCottonYears ≤ 1 && c.deliveredAcceptedByGinner

/-! ### Art. 35 — payment -/

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 2 (vigor 2026-01-01). Animal coupled support: eligible animals
times the Anexo V indicative unit amount (before the envelope adjustment). -/
def animalPaymentBase (eligibleAnimals : Nat) (unitCents : Nat) : Nat := eligibleAnimals * unitCents

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 3 (vigor 2026-01-01). Area coupled support: eligible area (m²)
times the Anexo VII indicative unit value per ha, floored to the cent. -/
def areaPaymentBase (eligibleAreaM2 : Nat) (unitCentsPerHa : Nat) : Nat := eligibleAreaM2 * unitCentsPerHa / 10000

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 2 (vigor 2026-01-01). "Em função do envelope": read as pro-rata
reduction when total demand exceeds the annual envelope (Anexo VI/VIII). -/
def envelopeAdjusted (base totalDemand envelope : Nat) : Nat :=
  if totalDemand ≤ envelope then base else base * envelope / totalDemand

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 5 (vigor 2026-01-01). Cotton paid area: reduced proportionally
when the total candidate area exceeds the 360 ha base area (n.º 4). -/
def cottonPaidAreaM2 (areaM2 totalCandidateM2 : Nat) : Nat :=
  if totalCandidateM2 ≤ 3600000 then areaM2 else areaM2 * 3600000 / totalCandidateM2

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 4 (vigor 2026-01-01). Cotton payment: paid hectares × 2,2 t/ha ×
€ 223,32, in cents floored, before the envelope adjustment. -/
def cottonPaymentBase (areaM2 totalCandidateM2 : Nat) : Nat :=
  cottonPaidAreaM2 areaM2 totalCandidateM2 * 22332 * 22 / 100000

/-- Source: Portaria 54-I/2023 [decreto] art. 35 n.º 6 (vigor 2026-01-01). Seed multiplication unit value: Anexo VII
value raised by 20 % for certified organic seed. -/
def seedUnitValue (anexoVIICents : Nat) (organicCertified : Bool) : Nat :=
  if organicCertified then anexoVIICents * 120 / 100 else anexoVIICents

theorem cotton_paid_area_le (a t : Nat) : cottonPaidAreaM2 a t ≤ a := by
  unfold cottonPaidAreaM2
  split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm t a]; exact Nat.mul_le_mul_left a (by omega))

/-- 100 ha of cotton (no overshoot) pays € 49 130,40 before the envelope. -/
example : cottonPaymentBase 1000000 3000000 = 4913040 := by decide

theorem envelope_never_raises (b t e : Nat) : envelopeAdjusted b t e ≤ b := by
  unfold envelopeAdjusted
  split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm t b]; exact Nat.mul_le_mul_left b (by omega))

/-! ### Art. 37 — reductions -/

structure TaggedAnimal where
  correctlyIdentified : Bool
  /-- number of identification means lost (0, 1 or 2) -/
  marksLost : Nat
  identifiedByOtherElements : Bool
  identifiableByRegisterPassportDb : Bool
  correctiveStepsBeforeAnnouncement : Bool

/-- Source: Portaria 54-I/2023 [decreto] art. 37 n.º 3 (vigor 2026-01-01). Determined animals: correctly identified, or
one mark lost but identified by the other elements (a), or the only animal that lost both marks, identifiable by
register/passport/database and with proof of prior corrective steps (b). -/
def determinedAnimals (xs : List TaggedAnimal) : Nat :=
  let onlyOneLostTwo := (xs.filter fun a => 2 ≤ a.marksLost).length == 1
  (xs.filter fun a =>
    a.correctlyIdentified ||
    (a.marksLost == 1 && a.identifiedByOtherElements) ||
    (2 ≤ a.marksLost && onlyOneLostTwo && a.identifiableByRegisterPassportDb &&
      a.correctiveStepsBeforeAnnouncement)).length

/-- Source: Portaria 54-I/2023 [decreto] art. 37 n.º 4 (vigor 2026-01-01). Animal aid base: difference ≤ 20 % of the
determined number → determined − difference; > 20 % and ≤ 30 % → determined − 2 × difference; > 30 % → nothing. -/
def animalAidBase (declared determined : Nat) : Nat :=
  if declared ≤ determined then declared
  else
    let diff := declared - determined
    if 5 * diff ≤ determined then determined - diff
    else if 10 * diff ≤ 3 * determined then determined - 2 * diff
    else 0

/-- Source: Portaria 54-I/2023 [decreto] art. 37 n.º 6 (vigor 2026-01-01). Area aid base (m²), tolerance c) applied
first: candidate area kept if difference ≤ 0,1 ha and ≤ 20 % of the candidate; > 50 % of determined → nothing (b);
> 3 % of determined or > 2 ha → determined − 1,5 × difference (a); candidate cap when determined is larger (n.º 7). -/
def areaAidBase (candidate determined : Nat) : Nat :=
  if candidate ≤ determined then candidate
  else
    let diff := candidate - determined
    if diff ≤ 1000 && 100 * diff ≤ 20 * candidate then candidate
    else if 100 * diff > 50 * determined then 0
    else if 100 * diff > 3 * determined || diff > 20000 then determined - 3 * diff / 2
    else determined

/-- Alternative order for 37 n.º 6: a)/b) before the c) tolerance. -/
def areaAidBasePenaltyFirst (candidate determined : Nat) : Nat :=
  if candidate ≤ determined then candidate
  else
    let diff := candidate - determined
    if 100 * diff > 50 * determined then 0
    else if 100 * diff > 3 * determined || diff > 20000 then determined - 3 * diff / 2
    else if diff ≤ 1000 && 100 * diff ≤ 20 * candidate then candidate
    else determined

theorem animal_aid_le_declared (d k : Nat) : animalAidBase d k ≤ d := by
  unfold animalAidBase; dsimp only; split <;> (try split) <;> (try split) <;> omega

theorem animal_aid_le_determined (d k : Nat) : animalAidBase d k ≤ k := by
  unfold animalAidBase; dsimp only; split <;> (try split) <;> (try split) <;> omega

/-- The 20 % and 30 % bands are cliffs: with 100 determined, declaring 120 pays 80, 121 pays 58, 130 pays 40, 131 pays 0. -/
theorem animal_band_cliff :
    animalAidBase 120 100 = 80 ∧ animalAidBase 121 100 = 58 ∧
    animalAidBase 130 100 = 40 ∧ animalAidBase 131 100 = 0 := by decide

/-- Two animals that each lost both marks: neither is saved, even with full proof. -/
theorem two_animals_lost_both_marks_none_saved :
    determinedAnimals [⟨false, 2, true, true, true⟩, ⟨false, 2, true, true, true⟩] = 0 ∧
    determinedAnimals [⟨false, 2, true, true, true⟩] = 1 := by decide

theorem area_aid_le_candidate (c d : Nat) : areaAidBase c d ≤ c := by
  unfold areaAidBase; dsimp only; split <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- The c) tolerance and the b) exclusion never overlap. -/
theorem area_tolerance_excludes_b (c d : Nat) (hcd : d < c)
    (h1 : c - d ≤ 1000) (h2 : 100 * (c - d) ≤ 20 * c) : ¬ (100 * (c - d) > 50 * d) := by
  omega

/-- 37 n.º 6 a) and c) overlap: candidate 1 ha, determined 0,9 ha. Tolerance first pays 1 ha; penalty first 0,75 ha. -/
theorem area_tolerance_readings_differ :
    areaAidBase 10000 9000 = 10000 ∧ areaAidBasePenaltyFirst 10000 9000 = 7500 := by decide

end Law.Acts.Portaria_54_I_2023.P007
