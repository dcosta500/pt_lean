import Law.Common

/-!
# Portaria 196/98 (Regulamento de ajudas a sectores agrícolas), part 13

## Articles formalized
Anexo: 4 (general beneficiary conditions, 5-year continuity, simplified accounts, 5000-contos exemption, joint
applications), 6 (olive-grove actions with density thresholds), 9 (olive-grove minimum areas, 20 % slope limit,
5-year technical norms), 10 (olive-grove aid rates, 70 contos/ha uprooting premium, complementary planting/grafting
premium by area band, 50/30/20 instalments, one-year deadline), 16 and 17 (fruit trees: 65 %/50 %, 40 % ceiling on
specific equipment, one-year deadline), 20 and 21 (horticulture mechanisation and structures, 30 ha / 70 cv,
10 ha tomato, 2 ha planters), 23 and 24 (greenhouses: 2500 m² / 350 m², 40 %/55 %), 27 and 28 (rice: 5 ha with
0,5 ha plots, 70 ha, 250 t; 55 %/40 %), 32 (55 %/40 %), 36 (pollination: amount per colony and colonies per ha),
38 and 40 (bovine/equine breeding: eligible aids, non-cumulation, tiered CN premium, one-off premiums, equine cost
ceilings by points), 42 and 43 (small ruminants: milking parlour herd sizes, rates and premiums), 47 and 48
(Alentejano pig: 10 sows, 50 pigs, 60 trees/ha, 1-2,5 ha per animal, tiered premium), 51 (55 %/40 %,
100 contos/ha/year for at most 3 years), 55 and 56 (intensive pigs and poultry: registration, 20 sows / 200 pigs,
licensed treatment, 50 % subsidy vs interest subsidy), 59 (vineyards: 0,5 ha / 1 ha continuous).
Triaged: none.

## Modelling choices and readings
* Money is in centavos of escudo (`Cents`, so 1$00 = 100 and 1 conto = 1000$00 = 100000); rates are milli-percent
  (`Rate`, 1 % = 1000). Percentage aids are kept exact with `scaled` (units of 10⁻⁵ centavo).
* Areas are integer m² (1 ha = 10000 m²). Per-hectare premiums are `rate * m² / 10000`, floored to the centavo
  (the statute does not round). Livestock units (CN) are in hundredths of a CN.
* Tiered premiums (10 n.º 2, 40 n.º 1 b) i), 43 n.º 1 b) i), 48 a)) are read marginally: each band's rate applies to
  the units inside that band; units above the last band earn nothing. For 10 n.º 2 the whole-area reading (one rate
  for the whole area, chosen by its band) is also given: it has a cliff at 10 ha (`art10_wholeArea_cliff`) and
  agrees with the marginal reading only up to 10 ha (`art10_readings_agree_upto10ha`, `art10_readings_differ`).
  For 48 a) the whole-herd reading likewise drops from 200000$00 at 50 sows to 153000$00 at 51
  (`art48_wholeHerd_cliff`). The text does not settle these; the marginal reading is the only monotone one.
* Aid types named only by position in articles outside the batch (art. 26, 34, 41, 45, 50, 54) are enum constructors
  named by that position; nothing about their content is asserted.
* Judgement conditions (professional capacity, recommended varieties, sanitary state, plan approved by INIA, ...)
  are `Bool` inputs. The joint-application minimum dimension of 4 n.º 3 is a parameter (set in other chapters).
* "Densidade média de 60 árvores por hectare" (47 b) i)) is read as a minimum average density.
* One-year deadlines (10 n.º 3, 16 n.º 3, 51 n.º 3) and the 5-year periods end on the corresponding day of the
  later year (29 February → 28 February in a common year).

## Notes (not findings)
* 10 n.º 2 b) reads «100000$0000» and «50000$0000»: a DB/typing artefact for 100000$00 and 50000$00 (the a) items
  are written 150000$00 / 75000$00); encoded as 100000$00 and 50000$00.
* 23 a) i) and b) ii) read «2500 m» and «350 m»: the exponent was lost; read as m².
* 9 e) restricts irrigation only «em novas plantações ou em olivais adultos»; the irrigation that 9 c) requires for
  densification is not named there, so the 20 % slope limit is not applied to densification.
* 10 n.º 2 says nothing about planted/grafted area above 20 ha; under either reading no premium accrues on it.
* With the 40 % ceiling of 17 a) iii), a fruit-planting project never gets a blended rate below 59 %
  (`art17_blended_rate_ge_59`).
* 40 n.º 1 b) i) and 43 n.º 1 b) i) are the same schedule (`art40_eq_art43_adultFemale`).

## Findings
None.

## Left out
Annex II premium table cited by 16 n.º 2 (not in this batch); the interest-subsidy line of Portaria 431/95 (56 n.º 2)
is only selected, not computed; the content of the technical-norms sheet (9 g)).
-/

namespace Law.Acts.Portaria_196_1998.P013

open Law

/-! ## Units and shared helpers -/

/-- One hectare in m². -/
def ha : Nat := 10000

/-- `n` years after `t`, ending on the corresponding day (29 Feb → 28 Feb in a common year). -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.m = 2 ∧ t.d = 29 ∧ ¬ Date.isLeap y then ⟨y, 2, 28⟩ else ⟨y, t.m, t.d⟩

/-- Per-hectare amount `rate` (centavos/ha) applied to `m2` square metres, floored to the centavo. -/
def perHa (rate : Int) (m2 : Int) : Cents := rate * m2 / 10000

/-- Marginal two-band schedule: `r1` per unit up to `t1`, `r2` per unit from `t1` to `t2`, nothing above. -/
def tier2 (r1 r2 t1 t2 x : Int) : Int :=
  if x ≤ 0 then 0
  else if x ≤ t1 then r1 * x
  else if x ≤ t2 then r1 * t1 + r2 * (x - t1)
  else r1 * t1 + r2 * (t2 - t1)

/-! ## Art. 4 — general beneficiary conditions -/

/-- Source: Portaria 196/1998 [anexo] art. 4 n.º 2 (vigor 1900-01-01). 5000 contos, in centavos. -/
def art4_smallProjectLimit : Cents := 5000 * 100000

/-- Facts about an applicant relevant to art. 4. -/
structure Applicant where
  isFarmer : Bool               -- agricultor, em nome individual ou colectivo
  professionalCapacity : Bool   -- "capacidade profissional bastante" (judgement)
  commitsContinuity5y : Bool    -- 4 n.º 1 b)
  commitsAccounts : Bool        -- 4 n.º 1 c) (Portaria 715/86)
  investment : Cents
  deriving Repr

/-- Source: Portaria 196/1998 [anexo] art. 4 n.º 1 n.º 2 (vigor 1900-01-01). General eligibility (save special
regimes): farmer, continuity commitment always; capacity and accounts only if investment ≥ 5000 contos. -/
def art4_eligible (a : Applicant) : Bool :=
  a.isFarmer && a.commitsContinuity5y &&
  (decide (a.investment < art4_smallProjectLimit) || (a.professionalCapacity && a.commitsAccounts))

/-- Source: Portaria 196/1998 [anexo] art. 4 n.º 1 b) (vigor 1900-01-01). End of the 5-year continuity period,
counted from the date of the aid contract. -/
def art4_continuityEnd (contract : Date) : Date := addYears contract 5

/-- Source: Portaria 196/1998 [anexo] art. 4 n.º 1 c) (vigor 1900-01-01). Accounts are due from the year after
the contract year until the end of the continuity period. -/
def art4_accountsRequiredInYear (contract : Date) (year : Nat) : Bool :=
  contract.y + 1 ≤ year && year ≤ (art4_continuityEnd contract).y

/-- Source: Portaria 196/1998 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Joint applications: the members must
together hold the minimum dimension (a parameter set by the later chapters). -/
def art4_jointOk (sizes : List Nat) (minDimension : Nat) : Bool :=
  decide (minDimension ≤ sizes.foldl (· + ·) 0)

theorem art4_small_project_needs_no_capacity (a : Applicant)
    (h1 : a.isFarmer = true) (h2 : a.commitsContinuity5y = true) (h3 : a.investment < art4_smallProjectLimit) :
    art4_eligible a = true := by
  simp [art4_eligible, h1, h2, h3]

/-! ## Art. 6, 9, 10 — olive groves -/

/-- Olive-grove actions of art. 6. -/
inductive OliveAction
  | plantacao | enxertia | adensamento | regaAdulto | arranque | mecanizacao
  deriving DecidableEq, Repr

/-- Facts about an olive-grove project. -/
structure OliveProject where
  action : OliveAction
  areaM2 : Nat
  tableOrDualVariety : Bool      -- azeitona de mesa ou dupla aptidão
  recommendedVariety : Bool      -- 9 a)
  withIrrigation : Bool
  slopeMilliPct : Nat            -- declive, milli-percent
  aligned : Bool
  extreme : Bool                 -- olival extreme (9 d))
  densityBefore : Nat            -- árvores/ha
  densityAfter : Nat             -- árvores/ha after densification
  trunksHealthy : Bool
  replacedByOtherCrops : Bool    -- 6 b)
  commitsNorms5y : Bool          -- 9 g)
  deriving Repr

/-- Source: Portaria 196/1998 [anexo] art. 9 e) (vigor 1999-03-05). Irrigation not eligible on slopes over 20 %. -/
def art9_maxSlope : Nat := 20000

/-- Source: Portaria 196/1998 [anexo] art. 6 (vigor 1900-01-01). Kind-specific eligibility of olive-grove actions
(variety, density thresholds 100 / 60 → 100 trees/ha, replacement crops). -/
def art6_eligible (p : OliveProject) : Bool :=
  match p.action with
  | .plantacao => p.tableOrDualVariety
  | .enxertia => p.aligned && decide (100 ≤ p.densityBefore)
  | .adensamento => p.aligned && decide (60 ≤ p.densityBefore) && decide (100 ≤ p.densityAfter)
  | .regaAdulto => p.tableOrDualVariety
  | .arranque => p.replacedByOtherCrops
  | .mecanizacao => true

/-- Source: Portaria 196/1998 [anexo] art. 9 (vigor 1999-03-05). Additional conditions: 1 ha minima, recommended
varieties, irrigation required for densification, adult-grove irrigation conditions, 20 % slope limit, 5-year
technical norms for restructuring. -/
def art9_conditions (p : OliveProject) : Bool :=
  let oneHa := decide (ha ≤ p.areaM2)
  let slopeOk := decide (p.slopeMilliPct ≤ art9_maxSlope)
  let restructuring := match p.action with
    | .plantacao | .enxertia | .adensamento | .regaAdulto => true
    | _ => false
  let specific := match p.action with
    | .plantacao => p.recommendedVariety && oneHa && (!p.withIrrigation || slopeOk)
    | .enxertia => oneHa
    | .adensamento => oneHa && p.withIrrigation
    | .regaAdulto => oneHa && p.extreme && p.aligned && decide (100 ≤ p.densityBefore) &&
        p.trunksHealthy && slopeOk
    | .arranque => true
    | .mecanizacao => oneHa
  specific && (!restructuring || p.commitsNorms5y)

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 1 a) c) (vigor 1999-03-05). Subsidy rates: restructuring 65 %,
mechanisation 50 % of eligible expenses (none for uprooting, which gets a premium). -/
def art10_rate : OliveAction → Rate
  | .plantacao | .enxertia | .adensamento | .regaAdulto => 65000
  | .mecanizacao => 50000
  | .arranque => 0

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 1 b) (vigor 1999-03-05). Uprooting premium 70 contos/ha. -/
def art10_uprootPerHa : Cents := 70 * 100000

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 1 b) (vigor 1999-03-05). Uprooting premium; for dispersed trees
1 ha counts as 40 trees. -/
def art10_uprootPremium (areaM2 : Nat) (dispersedTrees : Option Nat) : Cents :=
  match dispersedTrees with
  | none => perHa art10_uprootPerHa areaM2
  | some n => art10_uprootPerHa * n / 40

theorem art10_uproot_per_tree (n : Nat) : art10_uprootPremium 0 (some n) = 175000 * n := by
  simp only [art10_uprootPremium, art10_uprootPerHa]
  unfold Cents at *
  omega

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 2 (vigor 1999-03-05). Complementary premium per ha (centavos):
planted 150000$00 up to 10 ha, 75000$00 from 10 to 20 ha; grafted 100000$00 / 50000$00. -/
def art10_bandRates (grafted : Bool) : Int × Int :=
  if grafted then (10000000, 5000000) else (15000000, 7500000)

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 2 (vigor 1999-03-05). Complementary premium, marginal reading. -/
def art10_premiumMarginal (grafted : Bool) (areaM2 : Int) : Cents :=
  let (r1, r2) := art10_bandRates grafted
  tier2 r1 r2 100000 200000 areaM2 / 10000

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 2 (vigor 1999-03-05). Complementary premium, whole-area reading
(the band of the total area fixes one rate for all hectares). -/
def art10_premiumWhole (grafted : Bool) (areaM2 : Int) : Cents :=
  let (r1, r2) := art10_bandRates grafted
  if areaM2 ≤ 100000 then perHa r1 areaM2 else if areaM2 ≤ 200000 then perHa r2 areaM2 else 0

theorem art10_marginal_monotone (g : Bool) (a b : Int) (h : a ≤ b) :
    art10_premiumMarginal g a ≤ art10_premiumMarginal g b := by
  cases g <;> simp only [art10_premiumMarginal, art10_bandRates, tier2, Bool.false_eq_true, ite_true,
    ite_false] <;> unfold Cents at * <;> (repeat' split) <;> omega

theorem art10_marginal_capped (g : Bool) (a : Int) (h : 200000 ≤ a) :
    art10_premiumMarginal g a = art10_premiumMarginal g 200000 := by
  cases g <;> simp only [art10_premiumMarginal, art10_bandRates, tier2, Bool.false_eq_true, ite_true,
    ite_false] <;> unfold Cents at * <;> (repeat' split) <;> omega

theorem art10_readings_agree_upto10ha (g : Bool) (a : Int) (h0 : 0 ≤ a) (h : a ≤ 100000) :
    art10_premiumMarginal g a = art10_premiumWhole g a := by
  cases g <;> simp only [art10_premiumMarginal, art10_premiumWhole, art10_bandRates, tier2, perHa,
    Bool.false_eq_true, ite_true, ite_false] <;> unfold Cents at * <;> (repeat' split) <;> omega

theorem art10_readings_differ (g : Bool) (a : Int) (h1 : 100000 < a) (h2 : a ≤ 200000) :
    art10_premiumWhole g a < art10_premiumMarginal g a := by
  cases g <;> simp only [art10_premiumMarginal, art10_premiumWhole, art10_bandRates, tier2, perHa,
    Bool.false_eq_true, ite_true, ite_false] <;> unfold Cents at * <;> (repeat' split) <;> omega

/-- Under the whole-area reading 10 ha planted earns 1500000$00 but 10,0001 ha only about 750007$50. -/
theorem art10_wholeArea_cliff :
    art10_premiumWhole false 100000 = 150000000 ∧ art10_premiumWhole false 100001 = 75000750 := by
  decide

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 3 (vigor 1999-03-05). Three annual instalments of 50 %, 30 %,
20 % of the premium (floored to the centavo). -/
def art10_instalments (premium : Cents) : List Cents :=
  [premium * 50 / 100, premium * 30 / 100, premium * 20 / 100]

/-- Source: Portaria 196/1998 [anexo] art. 10 n.º 3 (vigor 1999-03-05). The first instalment is due within one year
of the first payment of the investment aid. -/
def art10_firstInstalmentInTime (firstAidPayment payment : Date) : Bool :=
  decide (payment ≤ addYears firstAidPayment 1)

/-! ## Art. 16, 17 — fruit trees -/

/-- Source: Portaria 196/1998 [anexo] art. 16 n.º 1 (vigor 1900-01-01). 65 % of eligible expenses, 50 % for
specific equipment (exact). -/
def art16_aid (other specificEquipment : Cents) : Int :=
  scaled other 65000 + scaled specificEquipment 50000

/-- Source: Portaria 196/1998 [anexo] art. 16 n.º 3 (vigor 1900-01-01). First premium instalment due within one year
of the first investment-aid payment. -/
def art16_firstInstalmentInTime (firstAidPayment payment : Date) : Bool :=
  decide (payment ≤ addYears firstAidPayment 1)

/-- Source: Portaria 196/1998 [anexo] art. 17 a) (vigor 1900-01-01). Fruit planting: specific equipment is eligible
only as a complement to installation/irrigation expenses and up to 40 % of total project expenses. -/
def art17_equipmentEligible (installIrrigation equipment total : Cents) : Bool :=
  decide (0 < installIrrigation) && decide (equipment * 100 ≤ total * 40)

/-- With equipment at most 40 % of the project, the blended rate is at least 59 %. -/
theorem art17_blended_rate_ge_59 (o e : Int) (h : e * 100 ≤ (o + e) * 40) :
    (o + e) * 59000 ≤ art16_aid o e := by
  simp only [art16_aid, scaled]; omega

/-! ## Art. 20, 21 — horticulture mechanisation and structures -/

/-- Source: Portaria 196/1998 [anexo] art. 20 (vigor 1900-01-01). Mechanisation 40 %; structures 40 % on equipment
and 55 % on other eligible expenses. -/
def art20_aid (mechanisation structEquipment structOther : Cents) : Int :=
  scaled mechanisation 40000 + scaled structEquipment 40000 + scaled structOther 55000

/-- Machine classes of art. 21 n.º 1 a). -/
inductive HortMachine
  | colheitaAutomotriz | colheitaRebocavel | plantadoresEtc
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 21 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Self-propelled harvesters need
≥ 30 ha and ≥ 70 cv; trailed harvesters for processing tomato need ≥ 10 ha of tomato; planters etc. need projects
of ≥ 2 ha. -/
def art21_machineEligible (m : HortMachine) (cropAreaM2 powerCv : Nat) (processingTomato : Bool)
    (tomatoAreaM2 projectAreaM2 : Nat) : Bool :=
  match m with
  | .colheitaAutomotriz => decide (30 * ha ≤ cropAreaM2) && decide (70 ≤ powerCv)
  | .colheitaRebocavel => !processingTomato || decide (10 * ha ≤ tomatoAreaM2)
  | .plantadoresEtc => decide (2 * ha ≤ projectAreaM2)

/-! ## Art. 23, 24 — greenhouses -/

/-- Source: Portaria 196/1998 [anexo] art. 23 (vigor 1900-01-01). Crop installation: ≥ 2500 m² and crops lasting
more than one year (months); environmental/phytosanitary improvement: actual improvement and ≥ 350 m². -/
def art23_eligible (installation : Bool) (areaM2 cropMonths : Nat) (improvesControl : Bool) : Bool :=
  if installation then decide (2500 ≤ areaM2) && decide (12 < cropMonths)
  else improvesControl && decide (350 ≤ areaM2)

/-- Source: Portaria 196/1998 [anexo] art. 24 (vigor 1900-01-01). 40 % on equipment, 55 % otherwise. -/
def art24_aid (equipment other : Cents) : Int := scaled equipment 40000 + scaled other 55000

/-! ## Art. 27, 28 — rice -/

/-- Aids of art. 26, by alínea. -/
inductive Art26Aid | a | b | c
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 27 (vigor 1900-01-01). a): project ≥ 5 ha with every plot ≥ 0,5 ha;
b): ≥ 70 ha of rice held; c): ≥ 250 t of rice per year. -/
def art27_eligible (aid : Art26Aid) (projectAreaM2 : Nat) (plotsM2 : List Nat) (riceAreaM2 riceTonnes : Nat) :
    Bool :=
  match aid with
  | .a => decide (5 * ha ≤ projectAreaM2) && plotsM2.all (fun p => decide (5000 ≤ p))
  | .b => decide (70 * ha ≤ riceAreaM2)
  | .c => decide (250 ≤ riceTonnes)

/-- Source: Portaria 196/1998 [anexo] art. 28 (vigor 1900-01-01). 55 % for art. 26 a) and c) (except machines and
equipment under c)), 40 % otherwise. -/
def art28_rate (aid : Art26Aid) (machinesEquipment : Bool) : Rate :=
  match aid with
  | .a => 55000
  | .c => if machinesEquipment then 40000 else 55000
  | .b => 40000

/-! ## Art. 32 -/

/-- Source: Portaria 196/1998 [anexo] art. 32 (vigor 1900-01-01). 55 % of eligible expenses, 40 % on machinery and
equipment. -/
def art32_aid (machinery other : Cents) : Int := scaled machinery 40000 + scaled other 55000

/-! ## Art. 36 — beekeeping / pollination -/

/-- Pollinated crops of art. 36. -/
inductive PollCrop
  | macieira | kiwi | morangueiro | estufa | pereira | cerejeira | amendoeira | meloeiro | girassol
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 36 n.º 1 a) (vigor 1900-01-01). Constructions 55 %, equipment and
animals 40 %. -/
def art36_investAid (constructions equipmentAnimals : Cents) : Int :=
  scaled constructions 55000 + scaled equipmentAnimals 40000

/-- Source: Portaria 196/1998 [anexo] art. 36 n.º 1 b) (vigor 1900-01-01). Aid per colony (centavos). -/
def art36_perColony : PollCrop → Cents
  | .macieira | .kiwi | .morangueiro | .estufa => 150000
  | .pereira | .cerejeira => 100000
  | .amendoeira | .meloeiro => 75000
  | .girassol => 50000

/-- Source: Portaria 196/1998 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Maximum colonies per ha (almond: 4 in the
south, 6 in the north). -/
def art36_maxPerHa (north : Bool) : PollCrop → Nat
  | .morangueiro => 2
  | .macieira | .meloeiro | .girassol => 3
  | .pereira | .cerejeira => 4
  | .amendoeira => if north then 6 else 4
  | .estufa => 6
  | .kiwi => 9

/-- Source: Portaria 196/1998 [anexo] art. 36 n.º 1 b) n.º 2 (vigor 1900-01-01). Pollination aid: per-colony amount
on the colonies placed, up to the per-hectare ceiling (whole colonies). -/
def art36_pollinationAid (c : PollCrop) (north : Bool) (colonies areaM2 : Nat) : Cents :=
  art36_perColony c * (min colonies (art36_maxPerHa north c * areaM2 / ha) : Nat)

/-- Highest pollination aid per hectare: kiwi, 9 × 1500$00 = 13500$00. -/
theorem art36_max_per_ha (c : PollCrop) (north : Bool) (n : Nat) :
    art36_pollinationAid c north n ha ≤ 1350000 := by
  have hm : ∀ k : Nat, k ≤ 9 → min n (k * ha / ha) ≤ 9 := by
    intro k hk; simp only [ha]; omega
  cases c <;> cases north <;>
    simp only [art36_pollinationAid, art36_perColony, art36_maxPerHa, Bool.false_eq_true, ite_true, ite_false] <;>
    first
    | (have := hm 2 (by decide); unfold Cents; omega)
    | (have := hm 3 (by decide); unfold Cents; omega)
    | (have := hm 4 (by decide); unfold Cents; omega)
    | (have := hm 6 (by decide); unfold Cents; omega)
    | (have := hm 9 (by decide); unfold Cents; omega)

/-! ## Art. 38, 40 — bovine and equine breeding -/

/-- Source: Portaria 196/1998 [anexo] art. 38 n.º 1 a) (vigor 1900-01-01). First acquisition of a male breeder:
tested or approved, registered (equines: in the LR), used in reproduction for at least one year. -/
def art38_acquisitionEligible (firstAcquisition testedOrApproved registered : Bool) (monthsInReproduction : Nat) :
    Bool :=
  firstAcquisition && testedOrApproved && registered && decide (12 ≤ monthsInReproduction)

/-- Source: Portaria 196/1998 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Maintenance aids (n.º 1 b)) are not
cumulable with agri-environmental aids for endangered native breeds. -/
def art38_maintenanceAllowed (receivesAgriEnvEndangered : Bool) : Bool := !receivesAgriEnvEndangered

/-- Source: Portaria 196/1998 [anexo] art. 40 n.º 1 b) i) (vigor 1900-01-01). Adult-female premium per year:
10000$00/CN up to 50 CN, 6000$00/CN from 50 to 100 CN (CN in hundredths, marginal reading). -/
def art40_adultFemalePremium (cn100 : Int) : Cents :=
  tier2 1000000 600000 5000 10000 cn100 / 100

/-- Source: Portaria 196/1998 [anexo] art. 40 n.º 1 b) ii) iii) iv) (vigor 1900-01-01). One-off premiums: heifer
9000$00, bull calf 50000$00 (approved in test, used ≥ 1 year), semen-donor bull 200000$00. -/
def art40_oneOff (kind : Fin 3) : Cents := match kind with
  | 0 => 900000 | 1 => 5000000 | 2 => 20000000

/-- Source: Portaria 196/1998 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Adult-female premium for at most five
years; rearing and donor premiums once in the animal's life after the qualifying event. -/
def art40_adultFemaleYearAllowed (yearsAlreadyPaid : Nat) : Bool := decide (yearsAlreadyPaid < 5)

/-- Equine breeds of art. 40 n.º 3. -/
inductive Equine | lusitana | sorraia | garrana
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 40 n.º 1 a) n.º 3 (vigor 1900-01-01). Acquisition aid: 50 % of the
breeder's cost; for equines the eligible cost is capped at 10000$00 / 6000$00 / 4000$00 per LR point. -/
def art40_acquisitionAid (cost : Cents) (equine : Option (Equine × Nat)) : Int :=
  let eligible := match equine with
    | none => cost
    | some (b, pts) =>
      let perPt : Int := match b with | .lusitana => 1000000 | .sorraia => 600000 | .garrana => 400000
      min cost (perPt * pts)
  scaled eligible 50000

theorem art40_adultFemale_capped (x : Int) (h : 10000 ≤ x) :
    art40_adultFemalePremium x = 80000000 := by
  simp only [art40_adultFemalePremium, tier2]; unfold Cents at * <;> (repeat' split) <;> omega

/-! ## Art. 42, 43 — small ruminants -/

/-- Source: Portaria 196/1998 [anexo] art. 42 a) (vigor 1900-01-01). Milking parlours: native-breed herd of
≥ 35 females (mobile or manual milking) or ≥ 100 (fixed mechanical milking). -/
def art42_parlourEligible (fixedMechanical : Bool) (nativeFemales : Nat) : Bool :=
  decide ((if fixedMechanical then 100 else 35) ≤ nativeFemales)

/-- Source: Portaria 196/1998 [anexo] art. 42 b) (vigor 1900-01-01). Maintenance/rearing aids: native-breed
breeders in an INIA-approved improvement plan. -/
def art42_breedingEligible (nativeBreed inApprovedPlan : Bool) : Bool := nativeBreed && inApprovedPlan

/-- Source: Portaria 196/1998 [anexo] art. 43 n.º 1 a) (vigor 1900-01-01). Milking parlours 65 %, equipment 50 %. -/
def art43_parlourAid (other equipment : Cents) : Int := scaled other 65000 + scaled equipment 50000

/-- Source: Portaria 196/1998 [anexo] art. 43 n.º 1 b) i) (vigor 1900-01-01). Adult-female premium, same bands as
art. 40 (10000$00/CN to 50 CN, 6000$00/CN 50-100 CN). -/
def art43_adultFemalePremium (cn100 : Int) : Cents :=
  tier2 1000000 600000 5000 10000 cn100 / 100

theorem art40_eq_art43_adultFemale (x : Int) : art40_adultFemalePremium x = art43_adultFemalePremium x := rfl

/-- Source: Portaria 196/1998 [anexo] art. 43 n.º 1 b) ii) n.º 2 b) (vigor 1900-01-01). Rearing female premium
1200$00, once in life after LA/RZ registration and first offspring. -/
def art43_rearingPremium (registered firstOffspring alreadyPaid : Bool) : Cents :=
  if registered && firstOffspring && !alreadyPaid then 120000 else 0

/-- Source: Portaria 196/1998 [anexo] art. 43 n.º 1 c) n.º 3 (vigor 1900-01-01). 4500$00 per young female, at the
end of the first lactation, for daughters of a progeny-tested male. -/
def art43_progenyPremium (daughterOfTestedMale endOfFirstLactation : Bool) : Cents :=
  if daughterOfTestedMale && endOfFirstLactation then 450000 else 0

/-- Source: Portaria 196/1998 [anexo] art. 43 n.º 2 a) (vigor 1900-01-01). Adult-female premium for at most five
years. -/
def art43_adultFemaleYearAllowed (yearsAlreadyPaid : Nat) : Bool := decide (yearsAlreadyPaid < 5)

/-! ## Art. 47, 48 — Alentejano pig -/

/-- Aids of art. 45, by alínea. -/
inductive Art45Aid | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 47 (vigor 1900-01-01). Extensive system plus: for art. 45 b) c), ≥ 10
registered sows with ≥ 1 pure-line farrowing a year; for art. 45 d), ≥ 50 pigs fattened in cork/holm-oak montado
of average density ≥ 60 trees/ha, on an area (ha) between 1 and 2,5 times the number of pigs. -/
def art47_eligible (aid : Art45Aid) (extensive : Bool) (registeredSows : Nat) (pureLineFarrowing : Bool)
    (pigs treesPerHa areaM2 : Nat) : Bool :=
  extensive &&
  match aid with
  | .b | .c => decide (10 ≤ registeredSows) && pureLineFarrowing
  | .d => decide (50 ≤ pigs) && decide (60 ≤ treesPerHa) &&
      decide (pigs * ha ≤ areaM2) && decide (2 * areaM2 ≤ 5 * pigs * ha)
  | .a => true

/-- Source: Portaria 196/1998 [anexo] art. 48 a) (vigor 1900-01-01). Annual premium: 4000$00 per breeder up to 50,
3000$00 per breeder from 51 to 100 (marginal reading). -/
def art48_maintenancePremium (n : Int) : Cents := tier2 400000 300000 50 100 n

/-- Source: Portaria 196/1998 [anexo] art. 48 a) (vigor 1900-01-01). Whole-herd reading of the same schedule. -/
def art48_maintenancePremiumWhole (n : Int) : Cents :=
  if n ≤ 50 then 400000 * n else if n ≤ 100 then 300000 * n else 0

/-- Source: Portaria 196/1998 [anexo] art. 48 b) c) d) (vigor 1900-01-01). Purchase 50 %, installation and
fattening in montado 65 %. -/
def art48_aid (purchase installation fattening : Cents) : Int :=
  scaled purchase 50000 + scaled installation 65000 + scaled fattening 65000

theorem art48_wholeHerd_cliff :
    art48_maintenancePremiumWhole 50 = 20000000 ∧ art48_maintenancePremiumWhole 51 = 15300000 ∧
    art48_maintenancePremium 51 = 20300000 := by decide

/-! ## Art. 51 -/

/-- Source: Portaria 196/1998 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Land improvements, buildings and planting
55 %; fixed operating capital 40 %. -/
def art51_aid (landBuildingsPlanting fixedCapital : Cents) : Int :=
  scaled landBuildingsPlanting 55000 + scaled fixedCapital 40000

/-- Source: Portaria 196/1998 [anexo] art. 51 n.º 2 (vigor 1900-01-01). For the crop of art. 50 n.º 1 f): 100 contos
per ha per year, for at most three years. -/
def art51_supplement (isArt50f : Bool) (areaM2 : Nat) (yearIndex : Nat) : Cents :=
  if isArt50f && yearIndex < 3 then perHa (100 * 100000) areaM2 else 0

/-- Source: Portaria 196/1998 [anexo] art. 51 n.º 3 (vigor 1900-01-01). First instalment within one year of the
first investment-aid payment. -/
def art51_firstInstalmentInTime (firstAidPayment payment : Date) : Bool :=
  decide (payment ≤ addYears firstAidPayment 1)

/-! ## Art. 55, 56 — intensive pigs and poultry -/

/-- Project types of art. 54, by position (a) i)-iv), b) i), b) other). -/
inductive Art54Project | a_i | a_ii | a_iii | a_iv | b_i | b_other
  deriving DecidableEq, Repr

/-- Facts about a holding under chapter IV. -/
structure IntensiveHolding where
  registered : Bool
  art4Ok : Bool                    -- conditions of the alíneas of art. 4
  isPig : Bool
  sanitaryDefences : Bool
  municipalAndHealthOpinions : Bool
  environmentOpinionIfNeeded : Bool -- DRARN opinion, where treatment is built/licensed
  sowCapacity : Nat
  fatteningCapacity : Nat
  licensedTreatment : Bool
  projectIncludesTreatment : Bool
  poultryQualifying : Bool         -- 55 n.º 2 d) establishment type or licensor imposition
  deriving Repr

/-- Source: Portaria 196/1998 [anexo] art. 55 (vigor 1900-01-01). Eligibility under chapter IV: registered holding,
art. 4 conditions, pig-holding opinions, 20 sows / 200 fattening pigs for individual treatment, licensed or included
treatment for a) ii)-iv), qualifying poultry establishment for b) i). -/
def art55_eligible (h : IntensiveHolding) (p : Art54Project) : Bool :=
  h.registered && h.art4Ok &&
  (!h.isPig || (h.sanitaryDefences && h.municipalAndHealthOpinions && h.environmentOpinionIfNeeded)) &&
  match p with
  | .a_i => decide (20 ≤ h.sowCapacity) || decide (200 ≤ h.fatteningCapacity)
  | .a_ii | .a_iii | .a_iv => h.licensedTreatment || h.projectIncludesTreatment
  | .b_i => h.poultryQualifying
  | .b_other => true

/-- Form of aid under art. 56. -/
inductive Art56Form | subsidy (rate : Rate) | interestSubsidy
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 56 (vigor 1900-01-01). a) i) and b) i): 50 % non-repayable subsidy;
others: interest subsidy under the Portaria 431/95 credit line. -/
def art56_form : Art54Project → Art56Form
  | .a_i | .b_i => .subsidy 50000
  | _ => .interestSubsidy

/-! ## Art. 59 — vineyards -/

/-- Source: Portaria 196/1998 [anexo] art. 59 (vigor 1900-01-01). Minimum continuous area 0,5 ha (1 ha for joint
applications) and legalised vines. -/
def art59_eligible (joint legalised : Bool) (continuousAreaM2 : Nat) : Bool :=
  legalised && decide ((if joint then ha else 5000) ≤ continuousAreaM2)

end Law.Acts.Portaria_196_1998.P013
