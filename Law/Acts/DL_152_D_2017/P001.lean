import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 152-D/2017 (specific waste streams: packaging, oils, tyres, EEE, batteries, vehicles, furniture, self-care)
# arts. 2, 3, 7, 8, 9, 10: scope, numeric definitions, management systems, qualification, individual and integrated systems

## Articles formalized
* art. 2: scope of the EEE stream (the six categories of n.º 1 e) with their size / function tests, the exclusions of n.º 5),
  oils (n.º 4), batteries (n.º 6), vehicles (n.º 7) and the provisions that apply to "outros veículos" (n.º 3).
* art. 3 n.º 1: the definitions that carry a decidable test: al. z) EEE voltage limits, al. hh) large fixed installation,
  al. ii) grandes superfícies (2000 m²), al. jjj)/kkk) light and very light plastic bags (50 µm / 15 µm), al. nn) button cell,
  al. pp) portable battery, al. t) embalador, al. uu) produtor do produto (sub-als. i to iv), al. vvv)/www) veículo and VFV,
  al. mm) outros veículos.
* art. 7: which management mechanism each operator must use (n.ºs 1, 3) and the 31 December 2024 report (n.º 5).
* art. 8: qualification requirements, the SIR exception (n.º 4), annual proof by 31 March and the six-month exception (n.º 5).
* art. 9: individual system: guarantee (n.ºs 2, 4, 5, 7, 8), authorisation term (n.º 11), grant condition (n.º 12),
  the 120 / 90-day deadlines (n.ºs 15 second, 16, 17), release of responsibility (n.º 10), exclusion (n.º 20).
* art. 10: integrated system: written contract (n.º 3), termination (n.º 4), duty and power to refuse (n.ºs 5, 6),
  release of responsibility (n.º 7), payment mechanism (n.º 2).

## Modelling choices and readings
* Lengths are whole centimetres, thickness is whole micrometres, areas whole m² / cm²; the statute's strict comparisons
  ("superior a", "inferior a") are kept strict and the boundaries are proved.
* Art. 2 n.º 1 e): categories 1, 2, 3 are not given an order, and cat. 4, 5, 6 only exclude 1-3 (and 6 for 5). So `eeeCategories`
  returns the LIST of categories an item matches; it is never empty (`eeeCategories_nonempty`), exactly one of 4/5/6 matches when
  none of 1-3 does (`eeeCategories_456_exclusive`), and 1-3 can overlap (`eeeCategories_overlap_possible`): the statute does not
  say which prevails (the annex of the diploma is not in this batch).
* Art. 2 n.º 1 e) ii): "ecrãs, monitores e equipamentos com ecrãs de superfície superior a 100 cm2". Literal reading:
  every screen / monitor, plus equipment whose screen exceeds 100 cm² (`cat2`). Restrictive reading: the 100 cm² applies to all
  three (`cat2Restrictive`); `cat2_readings_differ` gives the case.
* Art. 2 n.º 5 g): "excluindo veículos elétricos de duas rodas que não se encontrem homologados" is read as an exception to the
  exclusion: a non-homologated electric two-wheeler is NOT excluded. Art. 2 n.º 5 f): large fixed installations are excluded,
  except equipment "que não seja concebido e instalado especificamente como parte de tais instalações".
* Art. 2 n.º 5 b) and i) are conjunctions of all the conditions listed.
* Art. 3 al. kkk): "muito leve" requires thickness below 15 µm AND (hygiene necessity OR primary packaging of bulk food that helps
  avoid waste). Whether the condition holds is a `Bool` input.
* Art. 3 al. uu): the producer test is the disjunction of sub-als. i-iv; a pure financer is not a producer unless one of them
  holds (`producer_financer_only`).
* Art. 3 al. www): "VFV" is read as a vehicle (al. vvv) that is waste under the RGGR; whether it is waste is an input.
* Art. 7: n.º 1 covers producers, packers using non-reusable packaging and suppliers of non-reusable service packaging;
  n.º 3 covers packers using reusable packaging. `requiredMechanisms` returns [] for a supplier of REUSABLE service packaging,
  which neither paragraph mentions (`reusable_service_supplier_unregulated`); no other provision of the batch fills it, and
  this is reported as a note, not as a finding, since the diploma may regulate it elsewhere.
* Periods: the act has no general rule. It says «dias úteis» (arts. 11, 12, 85 and 97-A), «dias
  consecutivos» (arts. 9, 16 n.º 7 and 30-G) or «dias seguidos» (art. 30-F). A period of the
  administrative procedure without those words runs in working days, unless it is longer than six
  months (DL 4/2015 [anexo] art. 87 c) and d)). «Consecutivos» says how the days are counted, and
  not what happens to the last one.
* The end of the opinion and of the decision (art. 9 n.ºs 15 to 17) passes to the next day on which
  the service is open, also from a Saturday (DL 4/2015 [anexo] art. 87 f)). The proof of 31 March
  (art. 8 n.º 5) and the guarantee (art. 9 n.º 4) pass from a Sunday or holiday (Código Civil, arts.
  279 e) and 296).
* Art. 9 n.º 4: the 30 days for the guarantee are consecutive: the authorisation has been given, and
  the guarantee is a condition of it. Other reading: a period of the procedure, in working days.
* Art. 8 n.º 5: "há menos de seis meses" at 31 March is read as: the start date plus six calendar
  months is after 31 March («nessa data»), even when the last day for the proof is later.
* Art. 9 n.º 5: the guarantee may be revised when the reference value changes by MORE than 10 % (strict), measured against
  the old value.
* Art. 9 n.º 11: "não superior a 10 anos, excecionalmente prorrogável por um ano" gives a maximum of 11 years in total.
* Art. 9 n.º 12: "é concedida desde que" is encoded as: if technical and financial capacity are demonstrated the authorisation
  must be granted (other statutory conditions are not stated in this paragraph).
* Art. 9 numbering: the DB text has two paragraphs numbered 15 and the second refers to "requerimento previsto no n.º 13"
  (the application is in n.º 14), and n.º 17 speaks of "renovação de licença" for what is an authorisation. These are drafting
  slips; they are read as: second n.º 15 = joint opinion within 120 days; n.º 16 = decision within 120 days.
  Whether the two 120-day periods run in parallel (both from the application) or one after the other (decision from the opinion)
  is not stated; `decisionLatestParallel` / `decisionLatestSequential` encode both and `decision_readings_differ` shows they differ.
* Art. 10 n.º 4: "só se decorrido um ano completo de vigência, produzindo efeitos a 1 de janeiro do ano seguinte". Reading A: the
  full year must have elapsed when the termination is notified; reading B: it must have elapsed on the effective date
  (1 January of the year after notice). A implies B (`termination_A_implies_B`), B is strictly weaker (`termination_readings_differ`).

## Findings
None.

## Left out
Art. 2 n.º 1 a)-d), f)-i) and n.º 2 (plain scope listings and cross-reference to annex I); most definitions of art. 3
(pure vocabulary or cross-references to other acts); art. 7 n.º 4 (study); art. 8 n.ºs 1-3 (APA competence and publicity);
art. 9 n.ºs 1, 3, 6, 9, 13, 14, 18, 19 and the content lists of n.ºs 11 and 15 (organisational); art. 10 n.º 1.
Arts. 9 n.º 10 and 10 n.º 7: the responsibility only ends with the declaration that another assumes
it (RGGR), which is a fact and not a test.
-/

namespace Law.Acts.DL_152_D_2017.P001

open Law
open Law.Prazos (addMonths calendario cpaEnd emFalta fimDoPrazo passaFim)

/-- Last of `n` consecutive days of a period of the administrative procedure. If the service is
closed on it, it passes to the next working day.
Source: DL 4/2015 [anexo] art. 87 b), f) (vigor 1900-01-01). -/
def fimConsecutivos (inicio : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true inicio.toDays n)

/-! ## Art. 3: definitions with a decidable content -/

/-- Kind of current an equipment is designed for. -/
inductive Current | alternating | direct
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 z) (vigor 2024-03-27). EEE: depends on current or fields, rated voltage
not above 1 000 V (a.c.) or 1 500 V (d.c.). -/
def isEEE (dependsOnCurrentOrFields : Bool) (c : Current) (ratedVolts : Nat) : Bool :=
  dependsOnCurrentOrFields &&
    (match c with
     | .alternating => ratedVolts ≤ 1000
     | .direct => ratedVolts ≤ 1500)

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 hh) (vigor 2024-03-27). Large fixed installation: the three cumulative
conditions i) to iii) (the "grande dimensão" of the combination is an input). -/
def isLargeFixedInstallation (large assembledByProfessionals permanentElementOfBuilding onlyReplaceableBySameType : Bool) : Bool :=
  large && assembledByProfessionals && permanentElementOfBuilding && onlyReplaceableBySameType

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 ii) (vigor 2024-03-27). Grande superfície comercial: a retail
establishment with a continuous sales area of at least 2 000 m². -/
def isGrandeSuperficie (retailEstablishment : Bool) (continuousSalesAreaM2 : Nat) : Bool :=
  retailEstablishment && decide (2000 ≤ continuousSalesAreaM2)

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 jjj) (vigor 2024-03-27). Light plastic bag: plastic bag with a wall
thickness below 50 micrometres. -/
def isLightPlasticBag (isPlasticBag : Bool) (wallMicrometres : Nat) : Bool :=
  isPlasticBag && decide (wallMicrometres < 50)

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 kkk) (vigor 2024-03-27). Very light plastic bag: wall thickness below 15
micrometres and (necessary for hygiene, or primary packaging of bulk food where this helps avoid food waste). -/
def isVeryLightPlasticBag (isPlasticBag : Bool) (wallMicrometres : Nat) (hygieneNecessary bulkFoodPrimaryAvoidingWaste : Bool) : Bool :=
  isPlasticBag && decide (wallMicrometres < 15) && (hygieneNecessary || bulkFoodPrimaryAvoidingWaste)

/-- Every very light plastic bag is also a light one (15 < 50). -/
theorem veryLight_implies_light (p : Bool) (w : Nat) (h b : Bool) :
    isVeryLightPlasticBag p w h b = true → isLightPlasticBag p w = true := by
  unfold isVeryLightPlasticBag isLightPlasticBag
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨hp, hw⟩, _⟩
  exact ⟨hp, by omega⟩

/-- The thresholds are strict: 49 µm is light, 50 µm is not; 14 µm can be very light, 15 µm cannot. -/
theorem plasticBag_boundaries :
    isLightPlasticBag true 49 = true ∧ isLightPlasticBag true 50 = false ∧
    isVeryLightPlasticBag true 14 true false = true ∧ isVeryLightPlasticBag true 15 true true = false := by
  decide

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 nn) (vigor 2024-03-27). Button cell: small portable cylindrical cell whose
diameter exceeds its height (used for special purposes; that purpose is an input). -/
def isButtonCell (smallPortableCylindrical : Bool) (diameterMm heightMm : Nat) (specialPurpose : Bool) : Bool :=
  smallPortableCylindrical && decide (heightMm < diameterMm) && specialPurpose

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 pp) (vigor 2024-03-27). Portable cell or accumulator: hermetically sealed,
hand-carriable, and neither an industrial battery nor an automotive battery. -/
def isPortableBattery (sealed handCarried industrial automotive : Bool) : Bool :=
  sealed && handCarried && !industrial && !automotive

/-- A portable battery is never industrial nor automotive. -/
theorem portable_not_industrial_nor_automotive (s h i a : Bool) :
    isPortableBattery s h i a = true → i = false ∧ a = false := by
  unfold isPortableBattery
  cases i <;> cases a <;> simp

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 t) (vigor 2024-03-27). Embalador: packs or has products packed, or imports /
acquires intra-EU packaged products, and is responsible for placing them on the market. -/
def isEmbalador (packsOrHasPacked importsOrAcquiresPackaged responsibleForPlacingOnMarket : Bool) : Bool :=
  (packsOrHasPacked || importsOrAcquiresPackaged) && responsibleForPlacingOnMarket

/-- Facts about a person for the "produtor do produto" test. -/
structure ProducerFacts where
  /-- established in national territory -/
  establishedInPT : Bool
  /-- only finances under a financing agreement (al. b) -/
  onlyFinancing : Bool
  /-- designs, makes, assembles, processes or labels the product, or has it designed, made or packed -/
  makesOrHasMade : Bool
  /-- places it on the market under its own name or brand -/
  ownNameOrBrand : Bool
  /-- resells / rents / otherwise makes available, under own name or brand, a product made by other suppliers -/
  resellsOthersUnderOwnBrand : Bool
  /-- the producer's brand (sub-al. i) is affixed to the product -/
  producerBrandAffixed : Bool
  /-- places on the market a product coming from another Member State or a third country (new, used first transaction,
  second hand, or prepared for reuse) -/
  placesImportedOrIntraEU : Bool
  /-- established in another Member State or a third country and sells to end users in Portugal by distance communication -/
  distanceSellerFromAbroadToPT : Bool

/-- Sub-al. i): established in PT, designs/makes/... and places on the market under own name or brand. -/
def producerI (f : ProducerFacts) : Bool := f.establishedInPT && f.makesOrHasMade && f.ownNameOrBrand
/-- Sub-al. ii): established in PT, resells under own name or brand a product of other suppliers; the reseller is not a producer
by this sub-paragraph if the producer's brand is affixed as in sub-al. i). -/
def producerII (f : ProducerFacts) : Bool := f.establishedInPT && f.resellsOthersUnderOwnBrand && !f.producerBrandAffixed
/-- Sub-al. iii): established in PT, places on the market a product from another Member State or third country. -/
def producerIII (f : ProducerFacts) : Bool := f.establishedInPT && f.placesImportedOrIntraEU
/-- Sub-al. iv): established abroad, sells to end users in Portugal by distance communication. -/
def producerIV (f : ProducerFacts) : Bool := !f.establishedInPT && f.distanceSellerFromAbroadToPT

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 uu) (vigor 2024-03-27). Produtor do produto: satisfies one of sub-als. i to iv;
mere financing under a financing agreement does not make a producer. -/
def isProdutor (f : ProducerFacts) : Bool := producerI f || producerII f || producerIII f || producerIV f

/-- A person who only finances and satisfies none of i-iv is not a producer. -/
theorem producer_financer_only (f : ProducerFacts) (h : f.onlyFinancing = true)
    (h1 : producerI f = false) (h2 : producerII f = false) (h3 : producerIII f = false) (h4 : producerIV f = false) :
    isProdutor f = false := by
  simp [isProdutor, h1, h2, h3, h4]

/-- Sub-paragraphs i-iii require establishment in Portugal, iv requires establishment abroad: no one satisfies both groups. -/
theorem producer_domestic_foreign_disjoint (f : ProducerFacts) :
    ¬ (producerIV f = true ∧ (producerI f = true ∨ producerII f = true ∨ producerIII f = true)) := by
  unfold producerI producerII producerIII producerIV
  cases f.establishedInPT <;> simp

/-- Road-vehicle classes used by the definition of "veículo". -/
inductive VehicleClass
  | m1 | n1 | motorThreeWheeler | motorTricycle | otherRoad
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 vvv) (vigor 2024-03-27). Veículo: category M1 or N1, or a motor three-wheeler,
excluding motor tricycles. -/
def isVeiculo : VehicleClass → Bool
  | .m1 => true
  | .n1 => true
  | .motorThreeWheeler => true
  | .motorTricycle => false
  | .otherRoad => false

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 mm) (vigor 2024-03-27). "Outros veículos": road vehicles classified in categories
other than those of the definition of veículo. -/
def isOutroVeiculo (c : VehicleClass) : Bool := !isVeiculo c

/-- Source: DL 152-D/2017 [decreto] art. 3 n.º 1 www) (vigor 2024-03-27). VFV: a veículo that is waste under the RGGR. -/
def isVFV (c : VehicleClass) (isWaste : Bool) : Bool := isVeiculo c && isWaste

/-- A motor tricycle is an "outro veículo", never a veículo. -/
theorem tricycle_is_outro : isOutroVeiculo .motorTricycle = true ∧ isVeiculo .motorTricycle = false := by decide

/-- "Veículo" and "outro veículo" partition the vehicle classes. -/
theorem veiculo_xor_outro (c : VehicleClass) : isVeiculo c = !isOutroVeiculo c := by
  simp [isOutroVeiculo]

/-! ## Art. 2: scope -/

/-- Facts used to place electrical and electronic equipment in the categories of art. 2 n.º 1 e). -/
structure EEEItem where
  temperatureRegulation : Bool
  isScreenOrMonitor : Bool
  /-- surface of the screen, in cm² (0 if none) -/
  screenCm2 : Nat
  isLamp : Bool
  /-- largest external dimension, cm -/
  maxExternalDimCm : Nat
  /-- computing and telecommunications equipment -/
  isIct : Bool

/-- Category 2, literal reading: screens, monitors, and equipment with screens over 100 cm². -/
def cat2 (e : EEEItem) : Bool := e.isScreenOrMonitor || decide (100 < e.screenCm2)
/-- Category 2, restrictive reading: the 100 cm² limit applies to screens and monitors too. -/
def cat2Restrictive (e : EEEItem) : Bool := decide (100 < e.screenCm2)

theorem cat2_readings_differ :
    ∃ e : EEEItem, cat2 e = true ∧ cat2Restrictive e = false :=
  ⟨⟨false, true, 80, false, 40, false⟩, by decide, by decide⟩

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 1 e) (vigor 2024-03-27). The categories 1 to 6 an item matches: 1 temperature
regulation; 2 screens/monitors/screened equipment over 100 cm²; 3 lamps; 4 any external dimension over 50 cm (not 1-3);
5 no dimension over 50 cm (not 1, 2, 3, 6); 6 small ICT, no dimension over 50 cm. -/
def eeeCategories (e : EEEItem) : List Nat :=
  let big := decide (50 < e.maxExternalDimCm)
  let c1 := e.temperatureRegulation
  let c2 := cat2 e
  let c3 := e.isLamp
  let c123 := c1 || c2 || c3
  (if c1 then [1] else []) ++ (if c2 then [2] else []) ++ (if c3 then [3] else []) ++
  (if big && !c123 then [4] else []) ++
  (if !big && !c123 && !e.isIct then [5] else []) ++
  (if !big && e.isIct then [6] else [])

/-- No item falls outside the six categories. -/
theorem eeeCategories_nonempty (e : EEEItem) : eeeCategories e ≠ [] := by
  unfold eeeCategories
  cases h1 : e.temperatureRegulation <;> cases h2 : cat2 e <;> cases h3 : e.isLamp <;>
    cases h4 : decide (50 < e.maxExternalDimCm) <;> cases h5 : e.isIct <;> simp [h1, h2, h3, h4, h5]

/-- Items outside categories 1-3 are in exactly one of 4, 5, 6. -/
theorem eeeCategories_456_exclusive (e : EEEItem)
    (h1 : e.temperatureRegulation = false) (h2 : cat2 e = false) (h3 : e.isLamp = false) :
    (eeeCategories e = [4] ∨ eeeCategories e = [5] ∨ eeeCategories e = [6]) := by
  unfold eeeCategories
  cases h4 : decide (50 < e.maxExternalDimCm) <;> cases h5 : e.isIct <;> simp [h1, h2, h3, h4, h5]

/-- Categories 1 to 3 are not mutually exclusive in the text: a fridge with a screen over 100 cm² matches 1 and 2. -/
theorem eeeCategories_overlap_possible :
    ∃ e : EEEItem, 1 ∈ eeeCategories e ∧ 2 ∈ eeeCategories e :=
  ⟨⟨true, false, 150, false, 180, false⟩, by decide, by decide⟩

/-- Facts for the exclusions of art. 2 n.º 5 (EEE stream). -/
structure EEEExclusionFacts where
  militaryOrStateSecurity : Bool
  designedAsComponentOnly : Bool
  hostExcludedOrNotCovered : Bool
  onlyWorksWhenIntegrated : Bool
  incandescentLamp : Bool
  designedOnlyForSpace : Bool
  largeFixedIndustrialTool : Bool
  partOfLargeFixedInstallation : Bool
  designedAndInstalledSpecificallyAsPartOfIt : Bool
  meansOfTransport : Bool
  electricTwoWheeler : Bool
  homologated : Bool
  nonRoadMobileMachineProfessionalOnly : Bool
  designedForRandD : Bool
  madeAvailableOnlyBusinessToBusiness : Bool
  medicalDeviceExpectedInfectiousBeforeEndOfLife : Bool
  activeImplantableMedicalDevice : Bool

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 5 (vigor 2024-03-27). EEE excluded from the scope of the EEE stream: any of
al. a) to k) (b requires all three of its conditions, i both of its; f and g have their exceptions). -/
def eeeExcluded (x : EEEExclusionFacts) : Bool :=
  x.militaryOrStateSecurity ||
  (x.designedAsComponentOnly && x.hostExcludedOrNotCovered && x.onlyWorksWhenIntegrated) ||
  x.incandescentLamp ||
  x.designedOnlyForSpace ||
  x.largeFixedIndustrialTool ||
  (x.partOfLargeFixedInstallation && x.designedAndInstalledSpecificallyAsPartOfIt) ||
  (x.meansOfTransport && !(x.electricTwoWheeler && !x.homologated)) ||
  x.nonRoadMobileMachineProfessionalOnly ||
  (x.designedForRandD && x.madeAvailableOnlyBusinessToBusiness) ||
  x.medicalDeviceExpectedInfectiousBeforeEndOfLife ||
  x.activeImplantableMedicalDevice

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 1 e) (vigor 2024-03-27). An EEE item is within the EEE stream when it matches a
category of al. e) and no exclusion of n.º 5 applies. -/
def eeeInScope (e : EEEItem) (x : EEEExclusionFacts) : Bool :=
  !(eeeCategories e).isEmpty && !eeeExcluded x

/-- Every item is in scope unless an exclusion applies (the categories never leave a gap). -/
theorem eeeInScope_iff (e : EEEItem) (x : EEEExclusionFacts) : eeeInScope e x = !eeeExcluded x := by
  have h := eeeCategories_nonempty e
  unfold eeeInScope
  cases hl : eeeCategories e with
  | nil => exact absurd hl h
  | cons a t => simp

/-- A non-homologated electric two-wheeler used as means of transport is not excluded by al. g). -/
theorem two_wheeler_not_homologated_in_scope (x : EEEExclusionFacts)
    (h : x.meansOfTransport = true) (h2 : x.electricTwoWheeler = true) (h3 : x.homologated = false)
    (hs : x.militaryOrStateSecurity = false) (hb : x.designedAsComponentOnly = false)
    (hi : x.incandescentLamp = false) (hsp : x.designedOnlyForSpace = false) (ht : x.largeFixedIndustrialTool = false)
    (hf : x.partOfLargeFixedInstallation = false) (hm : x.nonRoadMobileMachineProfessionalOnly = false)
    (hr : x.designedForRandD = false) (hj : x.medicalDeviceExpectedInfectiousBeforeEndOfLife = false)
    (hk : x.activeImplantableMedicalDevice = false) :
    eeeExcluded x = false := by
  simp [eeeExcluded, h, h2, h3, hs, hb, hi, hsp, ht, hf, hm, hr, hj, hk]

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 4 (vigor 2024-03-27). Oils stream: used mineral oils containing PCB/PCT (covered
by DL 277/99) are excluded, except for the recycling and reprocessing operations of the article on those operations. -/
def oilInScope (usedMineralOilWithPcb : Bool) (recyclingOrReprocessingOperation : Bool) : Bool :=
  !usedMineralOilWithPcb || recyclingOrReprocessingOperation

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 6 (vigor 2024-03-27). Batteries stream: batteries and accumulators used in
exclusively military apparatus or in apparatus designed only for space are excluded. -/
def batteryInScope (inExclusivelyMilitaryApparatus inSpaceOnlyApparatus : Bool) : Bool :=
  !inExclusivelyMilitaryApparatus && !inSpaceOnlyApparatus

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 7 (vigor 2024-03-27). Vehicles stream (n.º 1 g): rail, nautical and aeronautical
vehicles are excluded. -/
def vehicleStreamInScope (isRailNauticalOrAeronautical : Bool) : Bool := !isRailNauticalOrAeronautical

/-- Source: DL 152-D/2017 [decreto] art. 2 n.º 3 (vigor 2024-03-27). Provisions that also apply to "outros veículos":
art. 6; art. 80 n.º 1; art. 81 n.ºs 1, 2, 4, 5; art. 83 n.ºs 7, 8; arts. 85, 86, 87. `n = none` asks about the whole article. -/
def appliesToOutrosVeiculos (art : Nat) (n : Option Nat) : Bool :=
  match art, n with
  | 6, _ => true
  | 80, some 1 => true
  | 81, some k => k == 1 || k == 2 || k == 4 || k == 5
  | 83, some k => k == 7 || k == 8
  | 85, _ => true
  | 86, _ => true
  | 87, _ => true
  | _, _ => false

theorem outros_veiculos_examples :
    appliesToOutrosVeiculos 81 (some 3) = false ∧ appliesToOutrosVeiculos 81 (some 4) = true ∧
    appliesToOutrosVeiculos 83 (some 6) = false ∧ appliesToOutrosVeiculos 86 none = true := by
  decide

/-! ## Art. 7: management mechanisms -/

/-- Roles bound by the management duty. -/
inductive Role | produtorProduto | embalador | fornecedorEmbalagemServico
  deriving DecidableEq, Repr

/-- Waste-management mechanisms. -/
inductive Mechanism | individual | integrado | reutilizacao
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 7 n.ºs 1, 3 (vigor 2024-03-27). Mechanism(s) the role must use: producers, and
packers / service-packaging suppliers using non-reusable packaging, must use an individual or an integrated system; packers using
reusable packaging must use a reuse system. A supplier of reusable service packaging is not mentioned. -/
def requiredMechanisms (r : Role) (reusablePackaging : Bool) : List Mechanism :=
  match r, reusablePackaging with
  | .produtorProduto, _ => [.individual, .integrado]
  | .embalador, false => [.individual, .integrado]
  | .embalador, true => [.reutilizacao]
  | .fornecedorEmbalagemServico, false => [.individual, .integrado]
  | .fornecedorEmbalagemServico, true => []

/-- Literal text: no mechanism is prescribed for a supplier of reusable service packaging. -/
theorem reusable_service_supplier_unregulated :
    requiredMechanisms .fornecedorEmbalagemServico true = [] := rfl

/-- A reusable-packaging packer is never offered the individual or integrated system. -/
theorem reusable_packer_only_reuse :
    requiredMechanisms .embalador true = [.reutilizacao] := rfl

/-- Source: DL 152-D/2017 [decreto] art. 7 n.º 5 (vigor 2024-03-27). The Government must present the report of the study to
the Assembleia da República by 31 December 2024 (inclusive). -/
def reportDeadline : Date := ⟨2024, 12, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 7 n.º 5 (vigor 2024-03-27). The report is on time if presented on or before the deadline. -/
def reportOnTime (presented : Date) : Bool := decide (presented ≤ reportDeadline)

/-! ## Art. 8: qualification of treatment operators -/

/-- Source: DL 152-D/2017 [decreto] art. 8 n.ºs 1, 4 (vigor 2024-03-27). Qualification requirements apply to waste treatment
operators (including storage) in the specific streams, except those operating inside an industrial establishment under the
SIR, unless the installation is a waste treatment installation extrinsic to the industrial activity. -/
def qualificationRequired (treatsWasteInSpecificStreams insideSirIndustrialEstablishment extrinsicToIndustrialActivity : Bool) : Bool :=
  treatsWasteInSpecificStreams && (!insideSirIndustrialEstablishment || extrinsicToIndustrialActivity)

/-- The day the law names for the proof of year `y`: 31 March. -/
def proofDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: DL 152-D/2017 [decreto] art. 8 n.º 5 (vigor 2024-03-27). Last day for the proof of year
`y`: 31 March, passed from a Sunday or holiday. -/
def lastProofDay (y : Nat) : Date := passaFim (proofDeadline y)

/-- Source: DL 152-D/2017 [decreto] art. 8 n.º 5 (vigor 2024-03-27). The operator must prove, by 31 March each year, compliance
for the previous year, unless it has been operating for less than six months on that date (start + 6 months after 31 March). -/
def proofDueExempt (activityStart : Date) (y : Nat) : Bool := decide (proofDeadline y < addMonths activityStart 6)

/-- Source: DL 152-D/2017 [decreto] art. 8 n.º 5 (vigor 2024-03-27). On day `hoje`, the licence may
be totally or partially suspended (RGGR): the last day has passed, a qualified operator did not
prove compliance by it (`proofDate`) and is not within the six-month exception. -/
def licenceSuspendable (required : Bool) (activityStart : Date) (y : Nat) (hoje : Date)
    (proofDate : Option Date) : Bool :=
  required && !proofDueExempt activityStart y && emFalta (lastProofDay y) hoje proofDate

theorem exempt_boundary :
    proofDueExempt ⟨2023, 10, 1⟩ 2024 = true ∧ proofDueExempt ⟨2023, 9, 30⟩ 2024 = false ∧
    proofDueExempt ⟨2023, 8, 31⟩ 2024 = false := by
  decide

/-- 31 March 2024 was Easter Sunday: the proof of 1 April is in time, and that of the 2nd is late.
In 2025 it was a Monday, and the proof of 1 April is late. -/
theorem proof_last_day :
    [1, 2].map (fun d => licenceSuspendable true ⟨2020, 1, 1⟩ 2024 ⟨2024, 6, 1⟩
      (some ⟨2024, 4, d⟩)) = [false, true] ∧
    licenceSuspendable true ⟨2020, 1, 1⟩ 2025 ⟨2025, 6, 1⟩ (some ⟨2025, 4, 1⟩) = true := by
  decide +kernel

/-- Nothing is missing before the last day has passed. -/
theorem not_suspendable_before_last_day (r : Bool) (a hoje : Date) (y : Nat) (p : Option Date)
    (h : ¬ lastProofDay y < hoje) : licenceSuspendable r a y hoje p = false := by
  simp [licenceSuspendable, Law.Prazos.nada_em_falta_no_prazo _ hoje p h]

/-- The proof of 2030 is not missing in 2026. -/
example : licenceSuspendable true ⟨2020, 1, 1⟩ 2030 ⟨2026, 12, 27⟩ none = false := by
  decide +kernel

/-- An operator not subject to the qualification duty is never suspended for lack of proof. -/
theorem not_required_never_suspendable (a hoje : Date) (y : Nat) (p : Option Date) :
    licenceSuspendable false a y hoje p = false := by
  simp [licenceSuspendable]

/-! ## Art. 9: individual system -/

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 4 (vigor 2024-03-27). The guarantee for the first year of the authorisation is
due within 30 days of its grant. -/
def firstGuaranteeDeadline (granted : Date) : Date := fimDoPrazo granted 30

/-- Granted on 6 February 2026: the 30th day is Sunday, 8 March. -/
example : firstGuaranteeDeadline ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 4 (vigor 2024-03-27). The first-year guarantee is on time if provided by the deadline. -/
def firstGuaranteeOnTime (granted provided : Date) : Bool := decide (provided ≤ firstGuaranteeDeadline granted)

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 5 (vigor 2024-03-27). The guarantee value may be revised if the reference value
changes by more than 10 % (strictly) relative to the old reference value. -/
def guaranteeRevisable (oldRef newRef : Nat) : Bool :=
  decide (oldRef < 10 * (if oldRef ≤ newRef then newRef - oldRef else oldRef - newRef))

theorem revision_threshold_strict :
    guaranteeRevisable 1000 1100 = false ∧ guaranteeRevisable 1000 1101 = true ∧
    guaranteeRevisable 1000 900 = false ∧ guaranteeRevisable 1000 899 = true := by
  decide

/-- Source: DL 152-D/2017 [decreto] art. 9 n.ºs 7, 8 (vigor 2024-03-27). Consequences of guarantee defaults: breach of the
authorisation obligations permits (does not require) partial or total execution of the guarantee; failure to present or keep the
guarantee requires revocation (cassação) of the authorisation. -/
structure GuaranteeOutcome where
  mayExecuteGuarantee : Bool
  mustRevokeAuthorisation : Bool
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 9 n.ºs 7, 8 (vigor 2024-03-27). Outcome given a breach of
the authorisation obligations and a failure to present or keep the guarantee. The first guarantee is
only missing after `firstGuaranteeDeadline`. -/
def guaranteeOutcome (breachedAuthorisation guaranteeMissing : Bool) : GuaranteeOutcome :=
  ⟨breachedAuthorisation, guaranteeMissing⟩

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 11 (vigor 2024-03-27). Maximum authorisation term in years: 10, extendable
exceptionally by one year (11). -/
def maxAuthorisationYears (extended : Bool) : Nat := if extended then 11 else 10

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 11 (vigor 2024-03-27). A term is permitted if within the maximum. -/
def authorisationTermOk (years : Nat) (extended : Bool) : Bool := decide (years ≤ maxAuthorisationYears extended)

theorem authorisation_term_bounds :
    authorisationTermOk 10 false = true ∧ authorisationTermOk 11 false = false ∧
    authorisationTermOk 11 true = true ∧ authorisationTermOk 12 true = false := by
  decide

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 12 (vigor 2024-03-27). The authorisation is granted provided the applicant
demonstrates technical and financial capacity to set up the collection network and route the waste to treatment. -/
def mustGrantAuthorisation (technicalCapacity financialCapacity : Bool) : Bool := technicalCapacity && financialCapacity

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 15 (vigor 2024-03-27). Latest date of the joint opinion of APA and DGAE: 120
consecutive days from the application (second paragraph numbered 15 in the text). -/
def opinionLatest (applied : Date) : Date := fimConsecutivos applied 120

/-- Source: DL 152-D/2017 [decreto] art. 9 n.ºs 16, 17 (vigor 2024-03-27). Decision period in days: 120 consecutive days, 90 for a
renewal. -/
def decisionDays (renewal : Bool) : Nat := if renewal then 90 else 120

/-- Source: DL 152-D/2017 [decreto] art. 9 n.ºs 16, 17 (vigor 2024-03-27). Decision deadline if the period runs from the
application (parallel reading). -/
def decisionLatestParallel (applied : Date) (renewal : Bool) : Date :=
  fimConsecutivos applied (decisionDays renewal)

/-- Source: DL 152-D/2017 [decreto] art. 9 n.ºs 15, 16, 17 (vigor 2024-03-27). Decision deadline if the period runs from the
joint opinion, issued at the latest deadline (sequential reading). -/
def decisionLatestSequential (applied : Date) (renewal : Bool) : Date :=
  fimConsecutivos (opinionLatest applied) (decisionDays renewal)

theorem decision_readings_differ :
    decisionLatestParallel ⟨2024, 1, 1⟩ false ≠ decisionLatestSequential ⟨2024, 1, 1⟩ false := by
  decide +kernel

/-- Applied on 14 November 2025: the 120th day is Saturday, 14 March. A renewal applied for on 15
December: the 90th day is Sunday, 15 March. Both end on Monday the 16th. -/
example : opinionLatest ⟨2025, 11, 14⟩ = ⟨2026, 3, 16⟩ ∧
    decisionLatestParallel ⟨2025, 11, 14⟩ false = ⟨2026, 3, 16⟩ ∧
    decisionLatestParallel ⟨2025, 12, 15⟩ true = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Renewals are decided in strictly fewer days than first authorisations. -/
theorem renewal_shorter : decisionDays true < decisionDays false := by decide

/-- Source: DL 152-D/2017 [decreto] art. 9 n.º 20 (vigor 2024-03-27). The individual-system rules do not apply to the deposit and
refund system for non-reusable beverage packaging. -/
def individualRulesApply (isDepositRefundSystemNonReusableBeverage : Bool) : Bool := !isDepositRefundSystemNonReusableBeverage

/-! ## Art. 10: integrated system -/

/-- Source: DL 152-D/2017 [decreto] art. 10 n.º 2 (vigor 2020-12-15). Responsibility is transferred by paying the financial
contributions to the managing entity. -/
def responsibilityTransferred (contractConcluded paidFinancialContributions : Bool) : Bool :=
  contractConcluded && paidFinancialContributions

/-- Mandatory contents (al. a to h) of the transfer contract. -/
structure ContractContent where
  identifiesProducts : Bool
  controlActions : Bool
  financialPaymentsAndUpdate : Bool
  periodicInformationAndCertification : Bool
  cooperateInPreventionPlan : Bool
  declarationMechanisms : Bool
  managerReportsResults : Bool
  informationToTreatmentFacilities : Bool

/-- Source: DL 152-D/2017 [decreto] art. 10 n.º 3 (vigor 2020-12-15). The written contract is valid only if it contains all
eight mandatory items a) to h) and lasts as long as the managing entity's licence. -/
def contractValid (c : ContractContent) (contractTermMonths licenceTermMonths : Nat) : Bool :=
  c.identifiesProducts && c.controlActions && c.financialPaymentsAndUpdate && c.periodicInformationAndCertification &&
  c.cooperateInPreventionPlan && c.declarationMechanisms && c.managerReportsResults && c.informationToTreatmentFacilities &&
  decide (contractTermMonths = licenceTermMonths)

/-- Effective date of a termination notified on `notice`: 1 January of the following year. -/
def terminationEffective (notice : Date) : Date := ⟨notice.y + 1, 1, 1⟩

/-- Source: DL 152-D/2017 [decreto] art. 10 n.º 4 (vigor 2020-12-15). Termination clause, reading A: a full year of the contract
must have elapsed when the termination is notified; it takes effect on 1 January of the following year. -/
def terminationAllowedA (start notice : Date) : Bool := decide (addMonths start 12 ≤ notice)

/-- Source: DL 152-D/2017 [decreto] art. 10 n.º 4 (vigor 2020-12-15). Termination clause, reading B: a full year must have
elapsed on the effective date (1 January of the year after the notice). -/
def terminationAllowedB (start notice : Date) : Bool := decide (addMonths start 12 ≤ terminationEffective notice)

/-- For a valid notice date, reading A implies reading B (B is the weaker condition). -/
theorem termination_A_implies_B (start notice : Date) (hv : notice.valid = true) :
    terminationAllowedA start notice = true → terminationAllowedB start notice = true := by
  unfold terminationAllowedA terminationAllowedB terminationEffective
  simp only [decide_eq_true_eq]
  intro h
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  have hd := hv.2
  have hm := hv.1.1.2
  have h' : (addMonths start 12).key ≤ notice.key := h
  show (addMonths start 12).key ≤ (Date.mk (notice.y + 1) 1 1).key
  unfold Date.key at h' ⊢
  have h31 : Date.daysInMonth notice.y notice.m ≤ 31 := by
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  simp only []
  omega

theorem termination_readings_differ :
    ∃ start notice : Date, terminationAllowedA start notice = false ∧ terminationAllowedB start notice = true :=
  ⟨⟨2023, 6, 15⟩, ⟨2024, 3, 1⟩, by decide, by decide⟩

/-- What the managing entity does when asked for a contract (art. 10 n.ºs 5 and 6). -/
inductive ContractAnswer
  | mustRefuse
  | mayRefuse
  | noGroundToRefuse
  deriving DecidableEq, Repr

/-- Source: DL 152-D/2017 [decreto] art. 10 n.ºs 5, 6 (vigor 2020-12-15). A producer, packer or
supplier in default of the registration duty gets no contract, new or renewed. One in default of the
contributions of the previous year to another managing entity of the stream may be refused. -/
def contractAnswer (registrationDefault paymentDefaultToOtherEntity : Bool) : ContractAnswer :=
  if registrationDefault then .mustRefuse
  else if paymentDefaultToOtherEntity then .mayRefuse
  else .noGroundToRefuse

/-- The registration default prevails: the entity has no choice, whatever the payments. -/
theorem registration_default_forbids (b : Bool) : contractAnswer true b = .mustRefuse := rfl

theorem payment_default_alone_not_forbidden : contractAnswer false true = .mayRefuse := rfl

end Law.Acts.DL_152_D_2017.P001
