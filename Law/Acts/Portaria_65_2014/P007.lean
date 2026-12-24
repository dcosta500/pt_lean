import Law.Common

/-!
# Portaria 65/2014 — crop insurance regulation (SIPAC, seguro de colheitas), [anexo], batch 007

## Articles formalized ([anexo])
2 (definitions with numbers: collective contract ≥ 5 farmers, 20 % crop-insurance trigger with 3-year or
olympic 3-of-5 average, tornado > 80 km/h or 5 km radius, tromba-d'água ≥ 10 mm in 10 minutes),
10 (premium support 70 / 60 / 57 %, eligible premium capped by the reference tariff),
13 (insured capital = expected production × price; expected production from GPP table or historic average;
price ≥ +20 % over reference requires proof), 15 (under/over-insurance), 16 (20 % cumulative-loss trigger,
loss base capped at insured production), 17 (crops of the horizontal insurance and their age / area / density
limits, straw up to 30 %), 20 (frost and snow coverage: unrestricted / phenological / calendar),
21 (horizontal indemnity: 80 %, renewal case, payment after marketing season, 48-hour single event, cumulation),
25, 29, 29-D, 29-H, 29-L (special insurances: 15 % / 25 % deductible vs 80 % options per risk, summed by risk),
29-G, 29-J, 29-K (coverage windows; low-temperature fruit-set failure), 30 (loss-ratio trigger 150 % / 85 %),
31 (75 % of the excess, 2 500 000 € annual cap), 32 (adhesion: optional, 31 December deadline, private
reinsurance bar, exceptional exclusion), 33 (8 % contribution).
Triaged: 8 (ASF uniform policy; the 60-day publication deadline is spent).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentages of money are kept exact via `Law.scaled`
  (units of 10⁻⁵ cent); the statute never rounds. Art. 15 n.º 1 proportional rule uses floor division (noted).
* Production quantities are abstract naturals (kg or the value unit chosen by the contract).
* Art. 2 q) / 13 n.º 3 b): "valor médio ... nos últimos cinco anos, excluídos o valor mais elevado e o valor mais
  baixo" = olympic mean (sum − max − min) / 3. The 20 % comparisons are made exactly by cross-multiplication.
* Art. 13 n.º 4 "igual ou superior a 20 % relativamente ao valor ... da tabela": read as declared price ≥ 120 % of
  the reference price.
* Art. 15 / 16 n.º 1 cite "alíneas a) ou b)" / "a) e b)" of art. 13 n.º 3; the two alíneas are alternatives, so
  "e" is read as "ou" (a drafting slip with no effect).
* Art. 17: "a partir do N.º ano de plantação" = plantation year index ≥ N (year 1 = planting year); area
  "0,5 ha" = 5 000 m²; "densidade inferior a X ... não permitido" = density ≥ X allowed. Art. 17 k) speaks of
  "idade ... superior a 3 anos e inferior a 6 anos" (completed years). Under the ordinal reading j) (year ≥ 5,
  i.e. age ≥ 4) already covers every k) age, so k) only helps groves under 0,5 ha; under a reading where
  "N.º ano" = age N, k) adds age 4. `olive_k_redundant_in_age_under_ordinal` / `olive_readings_differ`.
* Art. 20 n.º 2 a) xii "Beterraba açucareira;" carries no stage: it is the heading of xiii (autumn) and xiv
  (spring) sugar beet, a formatting artefact. Art. 20 lists no frost regime for "floricultura ao ar livre",
  "viveiros" and "plantas aromáticas e medicinais" (art. 17 t), aa), ab)); those fall back on the contract dates
  of n.º 1 / special conditions (`art17_crops_without_art20_regime`; note, not a finding).
* Art. 21 n.º 2 "nas quarenta e oito horas seguintes": elapsed time ≤ 48 h (minutes as input).
* Art. 25 etc. "deduzidos em 15 % ou 25 % da produção efetivamente esperada ... estando esta limitada ao valor
  da produção segura": deductible = k % × min(expected production value, insured production value), floored at 0.
* Art. 29-J n.º 4 a) "temperaturas mínimas médias, inferiores ou iguais a 5ºC ... durante 3 dias consecutivos":
  main reading = each of 3 consecutive days has a mean minimum ≤ 5 °C; the alternative (average of the three
  daily minima ≤ 5 °C) is weaker (`lowtemp_each_implies_avg`, `lowtemp_readings_differ`).
* Art. 30 n.º 1 joins the two region groups with "e"; n.º 2 ties each percentage to "as regiões que lhes estão
  associadas", so the main reading tests each group separately; the literal conjunctive reading is also encoded
  (`trigger_readings_differ`). Art. 30 n.º 4 a) literally deducts "das indemnizações pagas" from the premium base;
  we encode it literally (expenses capped at 10 % of premiums) and note that this shrinks the denominator.
* Art. 30 n.º 6 only concerns 2014 contracts (spent); not modelled. Art. 31 annual cap applied to the IFAP total
  for the year.
* Art. 32 n.º 3 lets an insurer exclude special contracts "excecionalmente"; art. 33 n.º 1 says adhesion covers
  "a totalidade dos contratos". Read as general rule + exception (note).
* DB artefact: art. 10 n.º 1 shows two alíneas a): an older a) (60 %, including EAF holders) and the current
  a) (70 % EAF) followed by b) (60 %) and c) (57 %). We formalize the current a)/b)/c).

## Findings
* Art. 10 n.º 1 (depends on the reading): a) gives 70 % to contracts «celebrados por entidades que
  detenham título de reconhecimento do Estatuto da Agricultura Familiar» (EAF), b) gives 60 % to
  collective, prior-year and young-farmer contracts, and c) gives 57 % «nas situações não
  enquadradas na alínea anterior». No paragraph of the article orders them.
  - If each alínea applies by its own words, and the «alínea anterior» of c) is only b), the
    contract of an EAF holder has two rates: 70 % and 60 % if it is also in b)
    (`eaf_matches_a_and_b`), 70 % and 57 % if it is not (`eaf_matches_a_and_c`).
  - If a) prevails as the special rule for EAF holders, and c) is what is left after a) and b), the
    rate is always 70 % and the defect disappears. This is the main reading (`supportRate`).
* Art. 20 n.º 2 a) xiv (depends on the reading): spring beet coverage starts «a partir do
  aparecimento das 8 primeiras folhas, quando pelo menos 50 % das plantas apresentem 10 ou mais
  folhas» (8 vs 10; xiii uses 10 / 10). If each part sets the start, they disagree for plants with
  8–9 leaves, covered under `springBeetStage8` and not under `springBeetStage10`
  (`spring_beet_readings_differ`). If the second part is the condition that counts and the first
  only names the stage, there is a single start, at 10 leaves, and the defect disappears. No
  definition of the anexo chooses.

## Left out
Pure definitions without numbers (art. 2 a), d), h)–p), r)–t), w)–y)); the IFAP calendar table of art. 20
n.º 2 b) (an input); the content of the phenological stages (Bool inputs except where a count is given).
-/

namespace Law.Acts.Portaria_65_2014.P007

open Law

/-! ## Art. 2 — definitions carrying numbers -/

/-- Source: Portaria 65/2014 [anexo] art. 2 e) (vigor 2021-03-17). A collective contract represents a minimum group of five farmers. -/
def isCollectiveGroup (farmers : Nat) : Bool := 5 ≤ farmers

/-- Olympic mean numerator: sum of 5 values minus the highest and the lowest (3 middle values). -/
def olympicSum (a b c d e : Nat) : Nat :=
  let l := [a, b, c, d, e]
  (a + b + c + d + e) - l.foldl max 0 - l.foldl min a

/-- Source: Portaria 65/2014 [anexo] art. 2 q) (vigor 2021-03-17). Crop insurance is triggered by destruction of more than 20 % of average annual production; `sum3` is the sum of the three values averaged (last 3 years, or 3 of 5 after dropping max and min). -/
def cropInsuranceTrigger (destroyed sum3 : Nat) : Bool :=
  -- destroyed > 20 % × sum3 / 3  ⇔  15 × destroyed > sum3
  15 * destroyed > sum3

/-- Source: Portaria 65/2014 [anexo] art. 2 q) (vigor 2021-03-17). Average base chosen: last three years, or olympic 3-of-5. -/
def avgBaseSum (useFive : Bool) (y1 y2 y3 y4 y5 : Nat) : Nat :=
  if useFive then olympicSum y1 y2 y3 y4 y5 else y1 + y2 + y3

/-- Source: Portaria 65/2014 [anexo] art. 2 u) (vigor 2021-03-17). Tornado: violent rotating storm, or wind > 80 km/h, or wind destroying/felling trees within 5 km of the insured goods. -/
def isTornado (rotatingStorm : Bool) (windKmh : Nat) (treesFelledKm : Option Nat) : Bool :=
  rotatingStorm || windKmh > 80 || (match treesFelledKm with | some k => k ≤ 5 | none => false)

/-- Source: Portaria 65/2014 [anexo] art. 2 v) (vigor 2021-03-17). Tromba-d'água: rainfall ≥ 10 mm in ten minutes at the gauge, falling at the site itself (rain in tenths of mm over 10 minutes). -/
def isTrombaDAgua (rainTenthsMmIn10min : Nat) (fellOnSite : Bool) : Bool :=
  rainTenthsMmIn10min ≥ 100 && fellOnSite

theorem trigger_threshold (sum3 : Nat) :
    cropInsuranceTrigger (sum3 / 15 + 1) sum3 = true ∧ cropInsuranceTrigger (sum3 / 15) sum3 = false := by
  unfold cropInsuranceTrigger; constructor <;> simp <;> omega

/-! ## Art. 10 — premium support -/

structure SupportCase where
  collective : Bool
  priorYearInsured : Bool
  eafHolder : Bool          -- título de reconhecimento do Estatuto da Agricultura Familiar
  youngFirstInstall : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 10 n.º 1 a) (vigor 2021-03-17). 70 % for EAF holders. -/
def matchesA (c : SupportCase) : Bool := c.eafHolder
/-- Source: Portaria 65/2014 [anexo] art. 10 n.º 1 b) (vigor 2021-03-17). 60 % for collective, prior-year insured, or young farmers in first installation. -/
def matchesB (c : SupportCase) : Bool := c.collective || c.priorYearInsured || c.youngFirstInstall
/-- Source: Portaria 65/2014 [anexo] art. 10 n.º 1 c) (vigor 2021-03-17). 57 % "nas situações não enquadradas na alínea anterior" (literal: not b)). -/
def matchesC (c : SupportCase) : Bool := !matchesB c

/-- Source: Portaria 65/2014 [anexo] art. 10 n.º 1 (vigor 2021-03-17). Support rate (milli-percent), main reading a) > b) > c). -/
def supportRate (c : SupportCase) : Rate :=
  if matchesA c then 70000 else if matchesB c then 60000 else 57000

/-- Source: Portaria 65/2014 [anexo] art. 10 n.º 2 (vigor 2021-03-17). Eligible premium: premium net of taxes, para-fiscal charges and policy cost, capped at the reference-tariff premium when the insurer's premium is higher. -/
def eligiblePremium (premium taxes policyCost referencePremium : Cents) : Cents :=
  let net := premium - taxes - policyCost
  if net > referencePremium then referencePremium else net

/-- Source: Portaria 65/2014 [anexo] art. 10 (vigor 2021-03-17). Support amount, in 10⁻⁵ cent. -/
def supportAmount (c : SupportCase) (premium taxes policyCost referencePremium : Cents) : Int :=
  scaled (eligiblePremium premium taxes policyCost referencePremium) (supportRate c)

/-- Finding (depends on the reading): by the words of each alínea, an EAF holder outside b) matches
both a) (70 %) and c) (57 %). If a) prevails as the special rule, only the 70 % applies. -/
theorem eaf_matches_a_and_c :
    let c : SupportCase := ⟨false, false, true, false⟩
    matchesA c = true ∧ matchesC c = true := by decide

/-- Finding (depends on the reading): by the words of each alínea, an EAF holder in a collective
contract matches both a) (70 %) and b) (60 %). If a) prevails, only the 70 % applies. -/
theorem eaf_matches_a_and_b :
    let c : SupportCase := ⟨true, false, true, false⟩
    matchesA c = true ∧ matchesB c = true := by decide

/-- Every case is covered by at least one alínea (b and c are complementary). -/
theorem support_total (c : SupportCase) : matchesB c = true ∨ matchesC c = true := by
  cases h : matchesB c <;> simp [matchesC, h]

/-- The support never exceeds 70 % of the reference premium (for non-negative eligible premium). -/
theorem support_le_70_reference (c : SupportCase) (p t k r : Cents) (h0 : 0 ≤ eligiblePremium p t k r) :
    supportAmount c p t k r ≤ r * 70000 := by
  unfold supportAmount scaled at *
  have hr : supportRate c ≤ 70000 := by unfold supportRate; simp only [Rate]; split <;> (try split) <;> omega
  have hrp : 0 ≤ supportRate c := by unfold supportRate; simp only [Rate]; split <;> (try split) <;> omega
  have he : eligiblePremium p t k r ≤ r := by
    unfold eligiblePremium; simp only [Cents] at *; split <;> omega
  have h1 : eligiblePremium p t k r * supportRate c ≤ eligiblePremium p t k r * 70000 :=
    Int.mul_le_mul_of_nonneg_left hr h0
  have h2 : eligiblePremium p t k r * 70000 ≤ r * 70000 :=
    Int.mul_le_mul_of_nonneg_right he (by decide)
  simp only [Cents, Rate] at *; omega

/-! ## Art. 13 — insured capital -/

/-- Source: Portaria 65/2014 [anexo] art. 13 n.º 3 (vigor 2021-03-17). Expected production (×3 to stay exact): GPP reference productivity, or historic 3-year / olympic 3-of-5 average (only if the farmer has a documented history). -/
def expectedProductionX3 (useHistory hasHistory useFive : Bool) (gppTable : Nat) (y1 y2 y3 y4 y5 : Nat) : Nat :=
  if useHistory && hasHistory then avgBaseSum useFive y1 y2 y3 y4 y5 else 3 * gppTable

/-- Source: Portaria 65/2014 [anexo] art. 13 n.º 2 (vigor 2021-03-17). Insured capital = expected production × expected price (×3 scale carried from `expectedProductionX3`). -/
def insuredCapitalX3 (prodX3 : Nat) (price : Cents) : Int := prodX3 * price

/-- Source: Portaria 65/2014 [anexo] art. 13 n.º 4 (vigor 2021-03-17). Proof of the declared price is required when it is ≥ 20 % above the GPP reference price. -/
def priceProofRequired (declared reference : Cents) : Bool := declared * 100 ≥ reference * 120

/-! ## Art. 15 / 16 — under/over-insurance and the 20 % trigger -/

/-- Source: Portaria 65/2014 [anexo] art. 16 n.º 1 (vigor 2021-03-17). Indemnity only if cumulative losses exceed 20 % of average annual production (per insured and parcel / set of parcels). -/
def lossTrigger (cumulativeLoss avgProduction : Nat) : Bool := 100 * cumulativeLoss > 20 * avgProduction

/-- Source: Portaria 65/2014 [anexo] art. 16 n.º 2 (vigor 2021-03-17). Damage base: actual production if determinable, else average production; capped at insured production. -/
def damageBaseProduction (actual : Option Nat) (avgProduction insuredProduction : Nat) : Nat :=
  min (actual.getD avgProduction) insuredProduction

/-- Source: Portaria 65/2014 [anexo] art. 15 n.º 1 (vigor 2021-03-17). Under-insurance: insurer answers proportionally (capital / value); over-insurance (n.º 2): never above the value of the insured object. Floor division (rounding unstated). -/
def insuranceRatioAdjust (damage capital value : Nat) : Nat :=
  if capital < value then damage * capital / value else min damage value

theorem adjust_le_damage (d c v : Nat) : insuranceRatioAdjust d c v ≤ d := by
  unfold insuranceRatioAdjust
  split
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm v d]; exact Nat.mul_le_mul_left d (Nat.le_of_lt h)
  · omega

theorem adjust_le_value (d c v : Nat) (hd : d ≤ v) : insuranceRatioAdjust d c v ≤ v :=
  Nat.le_trans (adjust_le_damage d c v) hd

/-! ## Art. 17 — crops of the horizontal insurance -/

inductive Crop17 where
  | cereais | leguminosas | oleaginosas | horticolas | linhoLupuloAlgodao | batata
  | vinhaUvaMesa | vinhaUvaMesaEnxertoPronto | pomoideas | prunoideas | olival
  | nogueira | aveleira | amendoeira | castanheiro | alfarrobeira | tabaco | citrinos
  | actinidea | figueira | forcagem | beterrabaAcucareira | mirtiloFramboesaAmora | sabugueiro
  | floricultura | diospireiro | nespereira | abacateiro | tamarilho | tomateIndustria
  | medronheiro | viveiros | aromaticas | romanzeira | milhoSilagem
  deriving DecidableEq, Repr

structure Limits where
  minYear : Nat := 1        -- plantation year index
  minAreaM2 : Nat := 0
  minDensityHa : Nat := 0   -- trees per hectare
  noIsolated : Bool := false
  deriving Repr

/-- Source: Portaria 65/2014 [anexo] art. 17 n.º 2 (vigor 2021-03-17). Age / area / density limits per crop (alíneas a)–ad), except k)). -/
def limits : Crop17 → Limits
  | .vinhaUvaMesa => { minYear := 3 }
  | .vinhaUvaMesaEnxertoPronto => { minYear := 3 }   -- "decorridos que sejam dois anos"
  | .pomoideas => { minYear := 3 }
  | .prunoideas => { minYear := 3 }
  | .olival => { minYear := 5, minAreaM2 := 5000, minDensityHa := 45, noIsolated := true }
  | .nogueira => { minYear := 4, minDensityHa := 45, noIsolated := true }
  | .aveleira => { minYear := 4, minDensityHa := 150, noIsolated := true }
  | .amendoeira => { minYear := 3, minAreaM2 := 5000, minDensityHa := 100, noIsolated := true }
  | .castanheiro => { minYear := 5, minDensityHa := 35 }
  | .alfarrobeira => { minYear := 8, minDensityHa := 35 }
  | .citrinos => { minYear := 3, noIsolated := true }
  | .actinidea => { minYear := 3, minAreaM2 := 1000, noIsolated := true }
  | .figueira => { minYear := 5, minAreaM2 := 5000, noIsolated := true }
  | .mirtiloFramboesaAmora => { minYear := 2 }
  | .sabugueiro => { minYear := 4 }
  | .diospireiro => { minYear := 3, noIsolated := true }
  | .nespereira => { minYear := 4, noIsolated := true }
  | .abacateiro => { minYear := 3, noIsolated := true }
  | .tamarilho => { minYear := 2 }
  | .medronheiro => { minYear := 5, minAreaM2 := 5000, noIsolated := true }
  | _ => {}

structure Plot where
  year : Nat          -- plantation year index (1 = year of planting)
  areaM2 : Nat
  densityHa : Nat
  isolated : Bool
  deriving Repr

/-- Source: Portaria 65/2014 [anexo] art. 17 n.º 2 (vigor 2021-03-17). Eligibility for the horizontal insurance; `vineNotDirectProducer` for g) first branch, `tamarilloFrostProtected` for x). -/
def eligible17 (c : Crop17) (p : Plot) (vineNotDirectProducer tamarilloFrostProtected : Bool) : Bool :=
  let l := limits c
  decide (l.minYear ≤ p.year) && decide (l.minAreaM2 ≤ p.areaM2) && decide (l.minDensityHa ≤ p.densityHa)
    && !(l.noIsolated && p.isolated)
    && (c != .vinhaUvaMesa || vineNotDirectProducer)
    && (c != .tamarilho || tamarilloFrostProtected)

/-- Source: Portaria 65/2014 [anexo] art. 17 n.º 2 k) (vigor 2021-03-17). Young olive grove: age > 3 and < 6 years, irrigated, density > 200 (mist-rooted, single trunk) or > 1000 (bush), information supplied at contract. -/
def eligibleYoungOlive (ageYears densityHa : Nat) (irrigated singleTrunkMistRooted bush infoSupplied : Bool) : Bool :=
  decide (3 < ageYears) && decide (ageYears < 6) && irrigated && infoSupplied
    && ((singleTrunkMistRooted && decide (densityHa > 200)) || (bush && decide (densityHa > 1000)))

/-- Source: Portaria 65/2014 [anexo] art. 17 n.º 2 a) (vigor 2021-03-17). A straw amount may be included up to 30 % of the cereal value. -/
def strawAllowed (straw cerealValue : Cents) : Bool := straw * 100 ≤ cerealValue * 30

/-- Ordinal reading: k) ages 4–5 are plantation years 5–6, already ≥ j)'s year 5; with density > 200 ≥ 45,
    a non-isolated grove of ≥ 0,5 ha eligible under k) is eligible under j). -/
theorem olive_k_redundant_in_age_under_ordinal (age d area : Nat) (irr st b inf : Bool)
    (hk : eligibleYoungOlive age d irr st b inf = true) (harea : 5000 ≤ area) :
    eligible17 .olival ⟨age + 1, area, d, false⟩ false false = true := by
  unfold eligibleYoungOlive at hk
  simp [eligible17, limits] at *
  omega

/-- Under the "N.º ano = age N" reading, j) starts at age 5, so k) adds age 4. -/
theorem olive_readings_differ :
    eligibleYoungOlive 4 300 true true false true = true ∧
    eligible17 .olival ⟨4, 10000, 300, false⟩ false false = false := by decide

/-! ## Art. 20 — frost and snow coverage -/

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 1 (vigor 2021-03-17). Crops covered for frost/snow without temporal restriction (subject to contract dates). -/
def frostUnrestricted : List String :=
  ["forcagem", "citrinos", "aveleira", "alfarrobeira", "abacateiro", "tamarilho", "milho (cereal)",
   "milho para silagem", "arroz", "sorgo", "oleaginosas arvenses", "couves", "nabo", "rutabaga", "rabano",
   "rabanete"]

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 a) (vigor 2021-03-17). Crops covered from a phenological stage. -/
def frostPhenological : List String :=
  ["trigo", "centeio", "cevada", "aveia", "triticale", "alpista", "macieira", "pereira", "marmeleiro",
   "castanheiro", "nogueira", "amendoeira", "prunoideas", "oliveira", "actinidea", "vinha uva de mesa",
   "beterraba acucareira", "tomate para industria", "mirtilo", "framboesa", "amora", "sabugueiro",
   "medronheiro"]

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 b) (vigor 2021-03-17). Crops covered from IFAP calendar dates by region. -/
def frostCalendar : List String :=
  ["tabaco", "batata", "lupulo", "cebola", "cenoura", "feijao-verde", "melao", "meloa", "melancia", "alho",
   "beterraba horticola", "abobora", "alface", "pimento", "tomate", "alho-frances", "aipo", "batata-doce",
   "beringela", "chicoria de folhas", "courgette", "couve-brocolo", "couve-chinesa", "couve-flor", "espargo",
   "espinafre", "agriao", "ervilha", "fava", "pepino", "quiabo", "morango", "leguminosas para grao", "figo",
   "linho", "algodao", "diospireiro", "nespereira", "romanzeira"]

inductive FrostRegime | unrestricted | phenological | calendar | none
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 20 (vigor 2021-03-17). Frost/snow regime of a crop. -/
def frostRegime (crop : String) : FrostRegime :=
  if frostUnrestricted.contains crop then .unrestricted
  else if frostPhenological.contains crop then .phenological
  else if frostCalendar.contains crop then .calendar
  else .none

/-- Source: Portaria 65/2014 [anexo] art. 20 (vigor 2021-03-17). Is a frost/snow event covered (within the contract period)? -/
def frostCovered (crop : String) (stageReached calendarDateReached : Bool) : Bool :=
  match frostRegime crop with
  | .unrestricted => true
  | .phenological => stageReached
  | .calendar => calendarDateReached
  | .none => true   -- no temporal restriction stated: contract dates only

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 a) ii)–iv), viii)–xi), xvi), xvii), xix) (vigor
2021-03-17). «em 50 % das árvores», «pelo menos 50 % das árvores», «pelo menos 50 % das plantas» or
«pelo menos 50 % das vides». -/
def atLeastHalf (reached total : Nat) : Bool := 2 * reached ≥ total

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 a) xiii) (vigor 2021-03-17). Autumn beet: ≥ 50 % of plants with ≥ 10 leaves. -/
def autumnBeetStage (plantsWith10 total : Nat) : Bool := atLeastHalf plantsWith10 total

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 a) xiv) (vigor 2021-03-17). Spring beet, reading "8 primeiras folhas": ≥ 50 % of plants with ≥ 8 leaves. -/
def springBeetStage8 (plantsWith8 total : Nat) : Bool := atLeastHalf plantsWith8 total

/-- Source: Portaria 65/2014 [anexo] art. 20 n.º 2 a) xiv) (vigor 2021-03-17). Spring beet, reading "10 ou mais folhas": ≥ 50 % of plants with ≥ 10 leaves. -/
def springBeetStage10 (plantsWith10 total : Nat) : Bool := atLeastHalf plantsWith10 total

/-- Finding (depends on the reading): a field of 100 plants where all have 9 leaves (none with 10)
is covered on the "8 leaves" reading and not on the "10 leaves" reading. If the "10 leaves" test is
the only condition, there is no conflict. -/
theorem spring_beet_readings_differ :
    springBeetStage8 100 100 = true ∧ springBeetStage10 0 100 = false := by decide

/-- The three regime lists of art. 20 are pairwise disjoint (no crop gets two regimes). -/
theorem frost_lists_disjoint :
    frostUnrestricted.all (fun c => !frostPhenological.contains c && !frostCalendar.contains c) = true ∧
    frostPhenological.all (fun c => !frostCalendar.contains c) = true := by decide

/-- Note: art. 17 t), aa), ab) crops get no regime in art. 20. -/
theorem art17_crops_without_art20_regime :
    frostRegime "floricultura ao ar livre" = .none ∧ frostRegime "viveiros" = .none ∧
    frostRegime "plantas aromaticas e medicinais" = .none := by decide

/-! ## Art. 21 — horizontal insurance indemnity -/

/-- Source: Portaria 65/2014 [anexo] art. 21 n.º 2 (vigor 2021-03-17). Losses with the same cause within 48 hours of the first damage form a single event. -/
def sameEvent (sameCause : Bool) (minutesAfterFirstDamage : Nat) : Bool :=
  sameCause && decide (minutesAfterFirstDamage ≤ 48 * 60)

/-- Source: Portaria 65/2014 [anexo] art. 21 n.º 3 (vigor 2021-03-17). Cumulative losses of the single events during the contract, tested against the 20 % threshold (art. 16 n.º 1). -/
def cumulativeTrigger (eventLosses : List Nat) (avgProduction : Nat) : Bool :=
  lossTrigger eventLosses.sum avgProduction

/-- Source: Portaria 65/2014 [anexo] art. 21 n.º 1 (vigor 2021-03-17). Horizontal indemnity (10⁻⁵ cent): if renewal is technically/economically viable, costs incurred plus deferral losses (c)); otherwise 80 % of the loss (a)) after deducting unspent cultivation/harvest costs and applying arts. 15–16. -/
def horizontalIndemnity (triggered renewalViable : Bool) (lossValue unspentCosts capital objectValue : Nat)
    (costsIncurredPlusDeferral : Nat) : Int :=
  if !triggered then 0
  else if renewalViable then scaled costsIncurredPlusDeferral 100000
  else scaled (insuranceRatioAdjust (lossValue - unspentCosts) capital objectValue) 80000

/-- Source: Portaria 65/2014 [anexo] art. 21 n.º 1 d) (vigor 2021-03-17). Indemnities are paid after the start of the normal marketing season. -/
def paymentTimingOk (paymentDate marketingSeasonStart : Date) : Bool := decide (marketingSeasonStart ≤ paymentDate)

/-- Cliff at the 20 % trigger: at exactly 20 % nothing is paid; just above it 80 % of the full loss is paid. -/
theorem horizontal_cliff :
    cumulativeTrigger [20] 100 = false ∧ cumulativeTrigger [21] 100 = true ∧
    horizontalIndemnity (cumulativeTrigger [21] 100) false 21 0 100 100 0 = scaled 21 80000 := by decide

/-- 48-hour boundary of the single-event rule. -/
theorem single_event_boundary : sameEvent true (48 * 60) = true ∧ sameEvent true (48 * 60 + 1) = false := by
  decide

/-! ## Special insurances (arts. 25, 29, 29-D, 29-H, 29-L) -/

inductive Franchise | ded15 | ded25 | pct80
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 25 n.º 1 (vigor 2017-04-11). Indemnity for one risk (10⁻⁵ cent): loss minus 15 % / 25 % of expected production limited to insured production (floored at 0), or 80 % of the loss. -/
def franchiseIndemnity (f : Franchise) (loss expected insured : Cents) : Int :=
  let base := min expected insured
  match f with
  | .ded15 => max 0 (loss * 100000 - base * 15000)
  | .ded25 => max 0 (loss * 100000 - base * 25000)
  | .pct80 => loss * 80000

inductive Risk25 | geada | granizo | quedaNeve | incendio | raio | trombaDAgua | tornado
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 25 n.º 1 (vigor 2017-04-11). Admissible franchise options per risk: frost deductible only; hail deductible or 80 %; others 80 %. -/
def allowed25 : Risk25 → List Franchise
  | .geada => [.ded15, .ded25]
  | .granizo => [.ded15, .ded25, .pct80]
  | _ => [.pct80]

/-- Source: Portaria 65/2014 [anexo] art. 25 n.º 2 (vigor 2017-04-11). Losses assessed separately per risk; indemnity = sum. Options outside `allowed25` contribute 0 (invalid contract choice). -/
def total25 (claims : List (Risk25 × Franchise × Cents)) (expected insured : Cents) : Int :=
  (claims.map fun (r, f, loss) => if (allowed25 r).contains f then franchiseIndemnity f loss expected insured else 0).sum

/-- Source: Portaria 65/2014 [anexo] art. 29-D n.º 1 (vigor 2017-04-11). Frost: deductible only; other risks: 80 %. Sum by risk (n.º 2). -/
def allowed29D (isFrost : Bool) : List Franchise := if isFrost then [.ded15, .ded25] else [.pct80]

inductive Risk29H | fendilhamento | geada | granizo | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 29-H n.º 1 (vigor 2017-04-11). Fruit cracking: deductible; frost and hail: deductible or 80 %; snow, fire, lightning, tromba-d'água, tornado: 80 %. Sum by risk (n.º 2). -/
def allowed29H : Risk29H → List Franchise
  | .fendilhamento => [.ded15, .ded25]
  | .geada | .granizo => [.ded15, .ded25, .pct80]
  | .outro => [.pct80]

/-- Source: Portaria 65/2014 [anexo] art. 29-L n.º 1 (vigor 2017-04-11). Low-temperature fruit-set failure: deductible; other risks: 80 %. Sum by risk (n.º 2). -/
def allowed29L (isFruitSetFailure : Bool) : List Franchise := if isFruitSetFailure then [.ded15, .ded25] else [.pct80]

/-- Source: Portaria 65/2014 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Persistent rain: coverage ending 30 September → 80 % or deductible; ending 15 October → deductible only; other risks (n.º 3): 80 %. -/
def allowed29 (isPersistentRain coverageEndsOct15 : Bool) : List Franchise :=
  if !isPersistentRain then [.pct80]
  else if coverageEndsOct15 then [.ded15, .ded25] else [.pct80, .ded15, .ded25]

/-- Source: Portaria 65/2014 [anexo] art. 29 n.º 4 (vigor 1900-01-01). Losses assessed per risk and summed; n.º 5: if renewal is viable, costs incurred plus deferral losses (10⁻⁵ cent). -/
def total29 (renewalViable : Bool) (costsIncurredPlusDeferral : Cents)
    (claims : List (Bool × Franchise × Cents)) (coverageEndsOct15 : Bool) (expected insured : Cents) : Int :=
  if renewalViable then costsIncurredPlusDeferral * 100000
  else (claims.map fun (rain, f, loss) =>
    if (allowed29 rain coverageEndsOct15).contains f then franchiseIndemnity f loss expected insured else 0).sum

theorem ded25_le_ded15 (loss e i : Cents) (h : 0 ≤ min e i) :
    franchiseIndemnity .ded25 loss e i ≤ franchiseIndemnity .ded15 loss e i := by
  simp only [franchiseIndemnity, Cents] at *; omega

/-- The 80 % option beats the 15 % deductible exactly when 20 % of the loss is at most 15 % of the (capped) expected production. -/
theorem pct80_ge_ded15_iff (loss e i : Cents) (hl : 0 ≤ loss) :
    franchiseIndemnity .ded15 loss e i ≤ franchiseIndemnity .pct80 loss e i ↔ loss * 20 ≤ min e i * 15 := by
  simp only [franchiseIndemnity, Cents] at *; omega

/-! ## Arts. 29-G, 29-J, 29-K — coverage windows -/

/-- Coverage end: the fixed date or harvest completion, whichever comes first. -/
def coverageEnd (fixed : Date) (harvestDone : Option Date) : Date :=
  match harvestDone with
  | some h => if h < fixed then h else fixed
  | none => fixed

/-- Source: Portaria 65/2014 [anexo] art. 29-G (vigor 2017-04-11). Covered after the waiting period, frost/snow only from full bloom (≥ 50 % of trees, n.º 2), until 31 July or end of harvest. -/
def covered29G (year : Nat) (d : Date) (afterWaiting isFrostOrSnow : Bool) (treesInBloom totalTrees : Nat)
    (harvestDone : Option Date) : Bool :=
  afterWaiting && (!isFrostOrSnow || atLeastHalf treesInBloom totalTrees)
    && decide (d ≤ coverageEnd ⟨year, 7, 31⟩ harvestDone)

inductive Risk29K | frostSnow | fruitSetFailure | other
  deriving DecidableEq, Repr

/-- Source: Portaria 65/2014 [anexo] art. 29-K (vigor 2017-04-11). Covered after the waiting period; frost/snow from white bud (50 % of trees), fruit-set failure from stage 'H' (≥ 50 % of trees); until 15 October or end of harvest. -/
def covered29K (year : Nat) (d : Date) (afterWaiting : Bool) (r : Risk29K) (treesAtStage totalTrees : Nat)
    (harvestDone : Option Date) : Bool :=
  afterWaiting && (r == .other || atLeastHalf treesAtStage totalTrees)
    && decide (d ≤ coverageEnd ⟨year, 10, 15⟩ harvestDone)

/-- Source: Portaria 65/2014 [anexo] art. 29-J n.º 4 a) (vigor 2017-04-11). Low temperatures, main reading: three consecutive days each with mean minimum ≤ 5 °C (tenths of °C). -/
def lowTempSpellEach : List Int → Bool
  | a :: b :: c :: rest => (a ≤ 50 && b ≤ 50 && c ≤ 50) || lowTempSpellEach (b :: c :: rest)
  | _ => false

/-- Source: Portaria 65/2014 [anexo] art. 29-J n.º 4 a) (vigor 2017-04-11). Alternative reading: the average of three consecutive daily minima ≤ 5 °C. -/
def lowTempSpellAvg : List Int → Bool
  | a :: b :: c :: rest => (a + b + c ≤ 150) || lowTempSpellAvg (b :: c :: rest)
  | _ => false

/-- Source: Portaria 65/2014 [anexo] art. 29-J n.º 1–3 (vigor 2017-04-11). Fruit-set failure is an insured event: low-temperature spell during stage 'H', fewer viable fruits, sufficient flowering; the contract must cover all horizontal risks plus this one (n.º 2). -/
def fruitSetFailureCovered (temps : List Int) (duringStageH fewerViableFruits enoughFlowering contractCoversAll : Bool) : Bool :=
  contractCoversAll && duringStageH && fewerViableFruits && enoughFlowering && lowTempSpellEach temps

theorem lowtemp_each_implies_avg (l : List Int) : lowTempSpellEach l = true → lowTempSpellAvg l = true := by
  induction l with
  | nil => simp [lowTempSpellEach]
  | cons a t ih =>
    match t, ih with
    | [], _ => simp [lowTempSpellEach]
    | [_], _ => simp [lowTempSpellEach]
    | b :: c :: rest, ih =>
      simp only [lowTempSpellEach, lowTempSpellAvg, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at *
      intro h
      rcases h with ⟨⟨h1, h2⟩, h3⟩ | h
      · left; omega
      · right; exact ih h

theorem lowtemp_readings_differ : lowTempSpellAvg [80, 20, 20] = true ∧ lowTempSpellEach [80, 20, 20] = false := by
  decide

/-! ## Arts. 30–33 — loss-ratio compensation (state reinsurance) -/

/-- Source: Portaria 65/2014 [anexo] art. 30 n.º 4 a) (vigor 2021-03-17). Premium base: total premiums incl. bonuses, net of refunds/cancellations, minus taxes, fees, policy cost, indemnities paid, and claims expenses up to 10 % of premiums (literal). -/
def premiumBase (total refundsCancels taxesFees policyCost indemnitiesPaid claimsExpenses : Cents) : Cents :=
  let capped := if claimsExpenses * 10 > total then total / 10 else claimsExpenses
  total - refundsCancels - taxesFees - policyCost - indemnitiesPaid - capped

/-- Source: Portaria 65/2014 [anexo] art. 30 n.º 1 (vigor 2021-03-17). Region group A+B+C: indemnities > 150 % of premiums. -/
def exceedsABC (indemn premiums : Cents) : Bool := indemn * 100 > premiums * 150
/-- Source: Portaria 65/2014 [anexo] art. 30 n.º 1 (vigor 2021-03-17). Region group D+E: indemnities > 85 % of premiums. -/
def exceedsDE (indemn premiums : Cents) : Bool := indemn * 100 > premiums * 85

/-- Source: Portaria 65/2014 [anexo] art. 30 n.º 1–2 (vigor 2021-03-17). Literal conjunctive reading: both groups must exceed; and the insurer must have adhered for both regimes (n.º 2 a)). -/
def triggerConjunctive (adheredBoth : Bool) (iABC pABC iDE pDE : Cents) : Bool :=
  adheredBoth && exceedsABC iABC pABC && exceedsDE iDE pDE

/-- Source: Portaria 65/2014 [anexo] art. 31 (vigor 2024-12-07). Compensation for one region group, ×10⁻⁴ cent: 75 % of indemnities above the threshold (main reading: each group separately). -/
def groupCompX10000 (thresholdPct : Int) (indemn premiums : Cents) : Int :=
  max 0 (indemn * 100 - premiums * thresholdPct) * 75

/-- Source: Portaria 65/2014 [anexo] art. 31 (vigor 2024-12-07). Annual IFAP cap: 2 500 000 € (cents). -/
def annualCap : Cents := 250000000

/-- Source: Portaria 65/2014 [anexo] art. 31 (vigor 2024-12-07). Per-insurer compensation (×10⁻⁴ cent), per-group reading, insurer adhered for both regimes. -/
def insurerCompX10000 (adheredBoth : Bool) (iABC pABC iDE pDE : Cents) : Int :=
  if adheredBoth then groupCompX10000 150 iABC pABC + groupCompX10000 85 iDE pDE else 0

/-- Source: Portaria 65/2014 [anexo] art. 31 (vigor 2024-12-07). Total paid by IFAP in a year, capped at 2 500 000 € (×10⁻⁴ cent). -/
def ifapTotalX10000 (perInsurer : List Int) : Int := min perInsurer.sum (annualCap * 10000)

theorem trigger_readings_differ :
    insurerCompX10000 true 200 100 0 100 > 0 ∧ triggerConjunctive true 200 100 0 100 = false := by decide

theorem group_comp_zero_iff (t i p : Int) : groupCompX10000 t i p = 0 ↔ i * 100 ≤ p * t := by
  simp only [groupCompX10000]; omega

/-- Source: Portaria 65/2014 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Adhesion for `year` must be declared to IFAP by 31 December of the previous year; insurers already in private reinsurance (partly or wholly) cannot adhere. -/
def adhesionValid (year : Nat) (declared : Date) (privateReinsured : Bool) : Bool :=
  !privateReinsured && decide (declared ≤ ⟨year - 1, 12, 31⟩)

/-- Source: Portaria 65/2014 [anexo] art. 32 n.º 1, 3 (vigor 1900-01-01). Adhesion is optional and bars reinsuring the State's share; special contracts may be excluded only exceptionally, with prior IFAP acceptance and justification. -/
def exclusionOfSpecialContractsAllowed (ifapPriorAcceptance dulyJustified : Bool) : Bool :=
  ifapPriorAcceptance && dulyJustified

/-- Source: Portaria 65/2014 [anexo] art. 32 n.º 1 (vigor 1900-01-01). An adhering insurer may not reinsure the State's share. -/
def reinsuranceOfStateShareAllowed (adhered : Bool) : Bool := !adhered

/-- Source: Portaria 65/2014 [anexo] art. 33 (vigor 2020-03-06). Insurer contribution (10⁻⁵ cent): 8 % of total premiums net of refunds and cancellations, including the bonus, minus taxes, fees and policy cost. -/
def contribution (totalInclBonus refundsCancels taxesFees policyCost : Cents) : Int :=
  scaled (totalInclBonus - refundsCancels - taxesFees - policyCost) 8000

theorem adhesion_deadline :
    adhesionValid 2026 ⟨2025, 12, 31⟩ false = true ∧ adhesionValid 2026 ⟨2026, 1, 1⟩ false = false ∧
    adhesionValid 2026 ⟨2025, 6, 1⟩ true = false := by decide

end Law.Acts.Portaria_65_2014.P007
