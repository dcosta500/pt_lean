import Law.Common

/-!
# DRR 22/2023/A batch 007 — Azores incentive measure for strategic investment (SIDIS): scope,
beneficiary and operation eligibility, eligible expenses, selection threshold, incentive rate,
changes, obligations, opinions and payment

## Articles formalized (text read from `data/dre.sqlite3`)
* `[decreto] art. 2`: eligible CAE activities (alíneas a)–k)), the 50 000 € minimum, the
  per-activity restrictions (n.os 2–5, 7–11), tourism animation (n.º 12), space (n.º 13), the
  primary-production exclusion (n.º 14), annex-I processing above 4 000 000 € (n.º 15), Azores
  location (n.º 16) (`caeActivity`, `art2Eligible`).
* `[decreto] art. 6`: beneficiary requirements, AF = Cpe/Ale ≥ 25 %, balance choice and
  maintenance of interim indicators (`beneficiaryEligible`).
* `[decreto] art. 7`: execution period (3 years, 2 up to 200 000 €), minimum own capital 25 % by
  either formula (`maxDurationYears`, `executionEnd*`, `ownCapitalOk`).
* `[decreto] art. 8`: caps on eligible expenses (n.º 1 a), c), f), g), i); n.º 4 a)–f); n.º 5
  cumulative 175 000 €; n.º 6 large-firm 50 % limit; n.º 7 limits frozen at approval; n.os 8–9
  relocation net of residual value).
* `[decreto] art. 10` n.º 2: selection only with MP ≥ 3,00 (`selectable`).
* `[decreto] art. 11`: base rate by island / concelho (40 / 45 / 50 %), plus prémio de realização,
  capped by the ESB ceilings (50 / 60 / 70 %) and by 7 000 000 € per project (`incentive`).
* `[decreto] art. 12`: changes needing a new decision; calendar update ≤ 12 months, justified,
  with penalty on the prémio (`needsNewDecision`, `calendarUpdateAllowed`).
* `[decreto] art. 13`: 5 / 7-year assignment period, no alienation/encumbrance without
  authorisation (bank-guarantee case), start within 90 working days unless extended.
* `[decreto] art. 15` n.º 2: opinions within 10 working days of the request.
* `[decreto] art. 17` n.º 3: proof of full payment within 30 working days of an advance against
  invoice.

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Percentage caps are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent); absolute amounts are multiplied by `100000` to compare.
* CAE codes are 5-digit subclass numbers; division = first two digits, group = first three.
* Working-day counts are `Nat` inputs (no holiday calendar). Year periods add to the year field
  (a 29 February start is not normalised).
* Judgement facts (export contribution, binding tourism opinion, "investigação aplicada",
  "devidamente fundamentados", certified interim balance…) are `Bool` inputs.
* Art. 2 n.º 1 e) "com investimento elegível até 1 000 000" is read as a cap on the eligible
  investment of restaurant projects (`restaurantEligibleBase`), not as an access condition.
* Art. 2 n.º 1's "investimentos superiores a 50 000" is applied to the n.º 1 path only; n.os 12,
  13 and 15 are separate "ainda / igualmente" paths (n.º 15 has its own 4 000 000 € floor).
* Art. 7 n.º 3 "uma das fórmulas": the requirement is met when either formula reaches 25 %.
* Art. 8 n.º 1 f) "com exceção das CAE do grupo 521 …": read as lifting the 200 000 € ceiling for
  those CAE (`vehicleCapExemptLogistics = true`); the other reading (excluding them) is the
  `false` branch.
* Art. 11 n.º 1: the three concelhos of São Miguel fall literally under both a) and b); b) as the
  special rule prevails (`art11_ab_overlap`).
* The prémio de realização (anexo II, outside this batch) is a parameter `premium : Rate`; the
  anexo II items read in this session add up to at most 25 %, used only as a hypothesis.

## Theorems
* `art8_n5_nonbinding_upto_2M`, `art8_n5_binds_at_3M`: the 175 000 € cumulative cap of art. 8 n.º 5
  can only bite once eligible investment exceeds 2 000 000 € (only alínea c) has no absolute cap).
* `ownCapital_formula_b_redundant`: for a firm meeting art. 6 c), formula b) of art. 7 n.º 3 never
  succeeds where formula a) fails (mediant property).
* `large_zoneC_premium_absorbed`: for large firms in Santa Maria / Graciosa / São Jorge / Flores /
  Corvo the ESB ceiling (50 %) equals the base rate, so any prémio de realização is worth nothing.
* `small_never_capped_zoneAB`, `small_zoneC_capped_above_20`: when the ESB ceiling binds for small
  firms (premium ≤ 25 %).
* `incentive_le_7M`, `art13_and_art7_same_threshold`, `execution_readings_differ`.

## Notes (not findings)
* Art. 2 n.º 10 refers to "a atividade de educação a que se refere a alínea g) do n.º 1", but
  education is alínea h) (g) is fairs, subclass 82300). The activity is named, so the rule is
  applied to h) (`art2_n10_ref_slip`).
* Art. 2 n.º 1 j) and k) list subclasses 86992 and 96230 already contained in groups 869 and 962
  (`j_subclass_redundant`, `k_subclass_redundant`).
* Art. 7 n.º 1 b) "a contar da data da notificação da decisão ou, se anterior a esta, da
  data-limite…" read literally starts the period at the earlier date; the evident sense is that
  execution ends at the earlier of notification + period and the programme deadline. They differ
  only when the programme deadline precedes the notification (`execution_readings_differ`).
* Art. 2 n.º 15 overlaps with n.º 1 a) (division 10 food industry) for food-processing projects;
  it only adds projects outside the listed CAE.

## Left out
* The content of anexo I (merit formula) and anexo II (premium items) — other batches.
* The conditions of DLR 20/2023/A arts. 5, 7, 14, 15 referred to by arts. 6, 7, 13, 17.
-/

namespace Law.Acts.DRR_22_2023_A.P007
open Law

/-! ## Art. 2 — scope -/

def division (cae : Nat) : Nat := cae / 1000
def group (cae : Nat) : Nat := cae / 100

/-- Activities of art. 2 n.º 1 a)–k). -/
inductive Activity
  | industry | waste | logistics | lodging | restaurant | research | fairs | education
  | health | thermal | wellness
  deriving DecidableEq, Repr

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 1 (vigor 2025-10-30). CAE Rev.4 subclass → alínea a)–k) of n.º 1. -/
def caeActivity (c : Nat) : Option Activity :=
  if 10 ≤ division c ∧ division c ≤ 33 ∧ division c ≠ 12 ∧ division c ≠ 18 ∧ division c ≠ 19
     ∧ group c ≠ 222 ∧ group c ≠ 241 then some .industry
  else if division c = 38 then some .waste
  else if group c = 521 ∨ c = 52250 ∨ c = 52261 ∨ c = 52262 ∨ c = 52310 then some .logistics
  else if division c = 55 then some .lodging
  else if division c = 56 then some .restaurant
  else if division c = 72 then some .research
  else if c = 82300 then some .fairs
  else if c = 85320 then some .education
  else if group c = 861 ∨ c = 86210 ∨ c = 86220 then some .health
  else if group c = 869 ∨ c = 86992 then some .thermal
  else if group c = 962 ∨ c = 96230 then some .wellness
  else none

inductive LodgingKind | installation | expansion | remodel
  deriving DecidableEq, Repr

structure Art2Project where
  cae : Nat
  investment : Cents
  inAzores : Bool
  -- n.º 2
  exportBaseContribution : Bool
  -- n.os 3–5
  lodgingKind : LodgingKind
  starsCurrent : Option Nat      -- `some k` if classified with k stars
  promotesReclassUp : Bool
  tourismOpinionFavourable : Bool -- binding prior opinion (n.os 5, 8, 12)
  offerDiffInnovQual : Bool
  -- n.os 7–8
  restaurantInstallRemodelExpand : Bool
  regionalTourismOffer : Bool
  -- n.º 9
  appliedResearch : Bool
  -- n.os 10–11
  educationInstallOrDiversify : Bool
  analogousOfferInRegion : Bool
  educationWorksOnlyInInstallation : Bool
  -- n.º 12
  animacaoListed : Bool
  -- n.º 13
  spaceRecognised : Bool
  -- n.º 14
  primaryAnnexI : Bool
  onlyInternationalisation : Bool
  -- n.º 15
  annexIProcessingInnovation : Bool
  onFarmMostlyOwnRawMaterial : Bool
  producerOrganisation : Bool

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 2 (vigor 2025-10-30). Activity-specific restrictions of n.os 2–5 and 7–11. -/
def activityRestrictionOk (p : Art2Project) : Activity → Bool
  | .industry => p.exportBaseContribution
  | .lodging =>
      (match p.lodgingKind, p.starsCurrent with
       | .remodel, some k => decide (1 ≤ k ∧ k ≤ 5) → p.promotesReclassUp
       | _, _ => true) && p.offerDiffInnovQual && p.tourismOpinionFavourable
  | .restaurant => p.restaurantInstallRemodelExpand && p.regionalTourismOffer && p.tourismOpinionFavourable
  | .research => p.appliedResearch
  | .education => p.educationInstallOrDiversify && !p.analogousOfferInRegion
                  && p.educationWorksOnlyInInstallation
  | _ => true

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 1 e) (vigor 2025-10-30). Restaurant projects: eligible investment counted up to 1 000 000 €. -/
def restaurantEligibleBase (ie : Cents) : Cents := min ie 100000000

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 12 (vigor 2025-10-30). Tourism animation path (except 93212, 93291, 93292). -/
def animacaoPath (p : Art2Project) : Bool :=
  p.animacaoListed && p.cae != 93212 && p.cae != 93291 && p.cae != 93292
  && p.regionalTourismOffer && p.tourismOpinionFavourable

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 15 (vigor 2025-10-30). Annex-I / forest processing innovation above 4 000 000 €. -/
def annexIPath (p : Art2Project) : Bool :=
  p.annexIProcessingInnovation && decide (p.investment > 400000000)
  && !p.onFarmMostlyOwnRawMaterial && !p.producerOrganisation

/-- Source: DRR 22/2023/A [decreto] art. 2 n.º 14 (vigor 2025-10-30). Primary agricultural production excluded unless exclusively internationalisation; n.º 16 Azores only. -/
def art2Eligible (p : Art2Project) : Bool :=
  let n1 := match caeActivity p.cae with
    | some a => decide (p.investment > 5000000) && activityRestrictionOk p a
    | none => false
  p.inAzores && (!p.primaryAnnexI || p.onlyInternationalisation)
  && (n1 || animacaoPath p || p.spaceRecognised || annexIPath p)

theorem j_subclass_redundant : group 86992 = 869 := by decide
theorem k_subclass_redundant : group 96230 = 962 := by decide

/-- Art. 2 n.º 10 names alínea g), which is fairs, not education (note). -/
theorem art2_n10_ref_slip :
    caeActivity 82300 = some .fairs ∧ caeActivity 85320 = some .education := by decide

theorem industry_exclusions :
    caeActivity 12000 = none ∧ caeActivity 19200 = none ∧ caeActivity 22210 = none
    ∧ caeActivity 24100 = none ∧ caeActivity 10110 = some .industry := by decide

/-! ## Art. 6 — beneficiaries -/

/-- `num / den ≥ pct %` by cross-multiplication (den > 0). -/
def ratioAtLeast (num den : Cents) (pct : Int) : Bool := decide (0 < den ∧ 100 * num ≥ pct * den)

structure Balance where
  equity : Cents   -- Cpe
  assets : Cents   -- Ale (ativo líquido)

/-- Source: DRR 22/2023/A [decreto] art. 6 (vigor 2025-10-30). Beneficiary requirements a)–f): not in difficulty, no pending investment for the same establishment, AF = Cpe/Ale ≥ 25 % on the previous year's balance or a certified later interim balance, interim indicators maintained to the acceptance signature. -/
def beneficiaryEligible (inDifficulty pendingSameEstablishment : Bool)
    (prevYear : Balance) (interim : Option Balance) (interimCertified interimMaintained : Bool) : Bool :=
  !inDifficulty && !pendingSameEstablishment &&
  (ratioAtLeast prevYear.equity prevYear.assets 25 ||
    match interim with
    | some b => interimCertified && interimMaintained && ratioAtLeast b.equity b.assets 25
    | none => false)

/-! ## Art. 7 — operations -/

/-- Source: DRR 22/2023/A [decreto] art. 7 n.º 1 b) (vigor 2025-10-30). Maximum execution period in years: 2 up to 200 000 €, else 3. -/
def maxDurationYears (ie : Cents) : Nat := if ie ≤ 20000000 then 2 else 3

def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Source: DRR 22/2023/A [decreto] art. 7 n.º 1 b) (vigor 2025-10-30). Literal reading: period counted from the earlier of notification and programme deadline. -/
def executionEndLiteral (ie : Cents) (notif deadline : Date) : Date :=
  addYears (if deadline < notif then deadline else notif) (maxDurationYears ie)

/-- Source: DRR 22/2023/A [decreto] art. 7 n.º 1 b) (vigor 2025-10-30). Purposive reading: end at the earlier of notification + period and the programme deadline. -/
def executionEndPurposive (ie : Cents) (notif deadline : Date) : Date :=
  let e := addYears notif (maxDurationYears ie)
  if deadline < e then deadline else e

theorem execution_readings_differ :
    executionEndLiteral 30000000 ⟨2030, 6, 1⟩ ⟨2030, 1, 1⟩ = ⟨2033, 1, 1⟩ ∧
    executionEndPurposive 30000000 ⟨2030, 6, 1⟩ ⟨2030, 1, 1⟩ = ⟨2030, 1, 1⟩ := by decide

/-- Source: DRR 22/2023/A [decreto] art. 7 n.º 2 (vigor 2025-10-30). Own capital ≥ 25 % by formula a) [(Cpe+Cpp)/(ALe+Ip)] or b) (Cpp/Ip) of n.º 3, inputs per n.os 4–6. -/
def ownCapitalOk (cpe ale cpp ip : Cents) : Bool :=
  ratioAtLeast (cpe + cpp) (ale + ip) 25 || ratioAtLeast cpp ip 25

/-- For a firm already meeting art. 6 c), formula b) never rescues a failing formula a). -/
theorem ownCapital_formula_b_redundant (cpe ale cpp ip : Cents) (hale : 0 < ale)
    (h6 : ratioAtLeast cpe ale 25 = true) (hb : ratioAtLeast cpp ip 25 = true) :
    ratioAtLeast (cpe + cpp) (ale + ip) 25 = true := by
  simp only [ratioAtLeast, decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-! ## Art. 8 — eligible expenses (caps in units of 10⁻⁵ cent) -/

def eur (c : Cents) : Int := c * 100000

/-- `min (r % of base, abs)`, exact. -/
def pctCap (base : Cents) (r : Rate) (abs : Cents) : Int := min (scaled base r) (eur abs)

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 1 a) (vigor 2025-10-30). Degraded property: 30 % of acquisition value, max 125 000 €. -/
def degradedPropertyEligible (value : Cents) : Int := pctCap value 30000 12500000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 1 c) (vigor 2025-10-30). Traditional construction up to 60 % of eligible investment. -/
def traditionalConstructionCap (ie : Cents) : Int := scaled ie 60000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 1 f) (vigor 2025-10-30). Transport equipment (non-fossil, essential, not rent-without-driver): 200 000 € ceiling, lifted for group 521 and subclasses 52250/52261/52262/52310 under the chosen reading. -/
def vehicleEligible (cost : Cents) (cae : Nat) (nonFossil essential notRental : Bool)
    (vehicleCapExemptLogistics : Bool) : Cents :=
  let logistics := group cae = 521 ∨ cae = 52250 ∨ cae = 52261 ∨ cae = 52262 ∨ cae = 52310
  if !(nonFossil && essential && notRental) then 0
  else if logistics then (if vehicleCapExemptLogistics then cost else 0)
  else min cost 20000000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 1 g) (vigor 2025-10-30). Tourism animation vehicles: 40 000 € per light vehicle, 250 000 € overall. -/
def animacaoVehiclesEligible (lightCosts : List Cents) (otherCost : Cents) : Cents :=
  min ((lightCosts.map (fun c => min c 4000000)).foldl (· + ·) 0 + otherCost) 25000000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 1 i) (vigor 2025-10-30). Software and licences up to 200 000 €. -/
def softwareEligible (cost : Cents) : Cents := min cost 20000000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 4 (vigor 2025-10-30). Caps of alíneas a) 2 %/30 000 €, b) 10 %/50 000 €, c) 4 %, d) 1,5 %/15 000 €. -/
def capA (ie : Cents) : Int := pctCap ie 2000 3000000
def capB (ie : Cents) : Int := pctCap ie 10000 5000000
def capC (ie : Cents) : Int := scaled ie 4000
def capD (ie : Cents) : Int := pctCap ie 1500 1500000

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 4 e) (vigor 2025-10-30). DNSH studies: max 15 000 €; f) video: only if eligible expense > 500 000 €, ≥ 1 minute, max 1 500 €. -/
def dnshEligible (cost : Cents) : Cents := min cost 1500000
def videoEligible (cost ie : Cents) (seconds : Nat) : Cents :=
  if ie > 50000000 ∧ seconds ≥ 60 then min cost 150000 else 0

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 5 (vigor 2025-10-30). n.º 4 a)–d) together at most 175 000 € (inputs already capped individually). -/
def commonADEligible (a b c d : Int) : Int := min (a + b + c + d) (eur 17500000)

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 6 (vigor 2025-10-30). Large firms: listed soft expenses together ≤ 50 % of eligible investment. -/
def largeSoftCapOk (isLarge : Bool) (listedSum ie : Cents) : Bool :=
  !isLarge || decide (2 * listedSum ≤ ie)

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 7 (vigor 2025-10-30). Percentage limits are fixed on the approved eligible investment and kept in absolute value during execution. -/
def frozenCap (cap : Cents → Int) (approvedIe _currentIe : Cents) : Int := cap approvedIe

/-- Source: DRR 22/2023/A [decreto] art. 8 n.º 8 (vigor 2025-10-30). Relocation within the Azores: investment minus residual value (n.º 9: initial value minus accumulated amortisation). -/
def relocationEligible (investment initialValue accAmort : Cents) : Cents :=
  investment - (initialValue - accAmort)

theorem art8_n5_nonbinding_upto_2M (ie : Cents) (h0 : 0 ≤ ie) (h : ie ≤ 200000000) :
    capA ie + capB ie + capC ie + capD ie ≤ eur 17500000 := by
  simp only [capA, capB, capC, capD, pctCap, scaled, eur]
  unfold Cents at *
  omega

theorem art8_n5_binds_at_3M :
    capA 300000000 + capB 300000000 + capC 300000000 + capD 300000000 > eur 17500000 := by
  decide

/-! ## Art. 10 — selection -/

/-- Source: DRR 22/2023/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Only projects with final merit score ≥ 3,00 (score in hundredths). -/
def selectable (mpHundredths : Int) : Bool := decide (mpHundredths ≥ 300)

/-! ## Art. 11 — incentive -/

inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr
inductive SMConcelho | nordeste | vilaFranca | povoacao | other
  deriving DecidableEq, Repr
inductive Size | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DRR 22/2023/A [decreto] art. 11 n.º 1 (vigor 2025-10-30). Base rate: a) 40 % São Miguel / Terceira; b) 45 % Faial, Pico and Nordeste, Vila Franca do Campo, Povoação (b) prevails); c) 50 % other islands. -/
def baseRate : Island → SMConcelho → Rate
  | .saoMiguel, .other => 40000
  | .saoMiguel, _ => 45000
  | .terceira, _ => 40000
  | .faial, _ => 45000
  | .pico, _ => 45000
  | _, _ => 50000

/-- Literal membership in alínea a) / b): the three concelhos fall under both. -/
def inA (i : Island) : Bool := i == .saoMiguel || i == .terceira
def inB (i : Island) (c : SMConcelho) : Bool :=
  i == .faial || i == .pico || (i == .saoMiguel && c != .other)
theorem art11_ab_overlap : inA .saoMiguel = true ∧ inB .saoMiguel .nordeste = true := by decide

/-- Source: DRR 22/2023/A [decreto] art. 11 n.º 5 (vigor 2025-10-30). ESB ceilings: 50 % large, 60 % medium, 70 % small. -/
def esbCap : Size → Rate
  | .large => 50000 | .medium => 60000 | .small => 70000

/-- Source: DRR 22/2023/A [decreto] art. 11 n.º 2 (vigor 2025-10-30). Base rate plus prémio de realização (n.º 3, anexo II percentage), capped by the ESB ceiling of n.º 5. -/
def totalRate (i : Island) (c : SMConcelho) (s : Size) (premium : Rate) : Rate :=
  min (baseRate i c + premium) (esbCap s)

/-- Source: DRR 22/2023/A [decreto] art. 11 n.º 4 (vigor 2025-10-30). Non-repayable grant = rate × eligible expenses, at most 7 000 000 € (10⁻⁵ cent units). -/
def incentive (i : Island) (c : SMConcelho) (s : Size) (premium : Rate) (eligible : Cents) : Int :=
  min (scaled eligible (totalRate i c s premium)) (eur 700000000)

theorem incentive_le_7M (i c s p e) : incentive i c s p e ≤ eur 700000000 := by
  unfold incentive; omega

def zoneC (i : Island) : Bool :=
  i == .santaMaria || i == .graciosa || i == .saoJorge || i == .flores || i == .corvo

theorem large_zoneC_premium_absorbed (i : Island) (c : SMConcelho) (p : Rate)
    (hi : zoneC i = true) (hp : 0 ≤ p) : totalRate i c .large p = 50000 := by
  unfold Rate at *
  cases i <;> simp [zoneC] at hi <;> simp only [totalRate, baseRate, esbCap] <;> omega

theorem small_never_capped_zoneAB (i : Island) (c : SMConcelho) (p : Rate)
    (hi : zoneC i = false) (hp : p ≤ 25000) : totalRate i c .small p = baseRate i c + p := by
  unfold Rate at *
  cases i <;> cases c <;> simp [zoneC] at hi <;> simp only [totalRate, baseRate, esbCap] <;> omega

theorem small_zoneC_capped_above_20 (c : SMConcelho) (p : Rate) (hp : 20000 < p) :
    totalRate .flores c .small p = 70000 := by
  unfold Rate at *
  simp only [totalRate, baseRate, esbCap]; omega

/-! ## Art. 12 — changes -/

inductive ChangedElement | eligibleCost | annualisedIncentiveOrRate | calendar | other
  deriving DecidableEq, Repr

/-- Source: DRR 22/2023/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). Changes to eligible cost or to the annualised incentive / co-financing rate need a new decision. -/
def needsNewDecision : ChangedElement → Bool
  | .eligibleCost | .annualisedIncentiveOrRate => true
  | _ => false

/-- Source: DRR 22/2023/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). Calendar update only when duly justified and up to 12 months; it entails a penalty on the prémio de realização. -/
def calendarUpdateAllowed (justified : Bool) (months : Nat) : Bool := justified && decide (months ≤ 12)
def calendarUpdatePenalisesPremium (months : Nat) : Bool := decide (months > 0)

/-! ## Art. 13 — obligations -/

/-- Source: DRR 22/2023/A [decreto] art. 13 n.º 1 a) (vigor 2025-04-15). Assignment to activity and location: 5 years up to 200 000 € eligible, 7 above, from final-balance payment. -/
def lockInYears (ie : Cents) : Nat := if ie ≤ 20000000 then 5 else 7
def lockInEnd (ie : Cents) (finalPayment : Date) : Date := addYears finalPayment (lockInYears ie)

/-- Art. 7 n.º 1 b) and art. 13 n.º 1 a) switch at the same 200 000 € point, both inclusive. -/
theorem art13_and_art7_same_threshold (ie : Cents) :
    (lockInYears ie = 5 ↔ maxDurationYears ie = 2) := by
  unfold lockInYears maxDurationYears; split <;> simp

/-- Source: DRR 22/2023/A [decreto] art. 13 n.º 1 b) (vigor 2025-04-15). Alienation / encumbrance needs authorisation; n.º 2: an encumbrance to secure bank finance is authorised only if shared with the public funders. -/
def disposalLawful (authorised forBankFinance sharedWithPublicFunders : Bool) : Bool :=
  authorised && (!forBankFinance || sharedWithPublicFunders)

/-- Source: DRR 22/2023/A [decreto] art. 13 n.º 1 c) (vigor 2025-04-15). Start within 90 working days of the operation start date in the decision, unless extended at the beneficiary's justified request (n.º 3). -/
def startOnTime (workingDaysElapsed : Nat) (extensionGranted : Bool) : Bool :=
  decide (workingDaysElapsed ≤ 90) || extensionGranted

/-! ## Arts. 15 and 17 — deadlines -/

/-- Source: DRR 22/2023/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Opinions issued within 10 working days of the request (only when requested under n.º 1). -/
def opinionOnTime (requested : Bool) (workingDaysSinceRequest : Nat) : Bool :=
  !requested || decide (workingDaysSinceRequest ≤ 10)

/-- Source: DRR 22/2023/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). After an advance against invoice (n.º 2), proof of full payment within 30 working days of the advance. -/
def advanceProofOnTime (advanceAgainstInvoice : Bool) (workingDaysSinceAdvance : Nat) : Bool :=
  !advanceAgainstInvoice || decide (workingDaysSinceAdvance ≤ 30)

end Law.Acts.DRR_22_2023_A.P007
