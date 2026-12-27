import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 318/2011 (Regulamento do SIPAC: seguro de colheitas, fundo de calamidades, compensação de
# sinistralidade), batch 007

The Portaria approved the regulation in its annex; by decreto art. 3 it "entra em vigor a 1 de Janeiro de 2012 e
cessa os seus efeitos em 31 de Dezembro de 2013, sem prejuízo da eficácia dos contratos celebrados ao abrigo do
Regulamento". The rules are formalized as written (they govern the contracts concluded in 2012-2013);
`regulationInForce` records the window.

## Articles formalized (all [anexo])
* 1: insurable crops and the age / area / density / isolated-tree limits; the 30 % straw allowance for cereals;
  the young-olive regime of al. l) (irrigation, density, producer's information).
* 3: when a prior favourable opinion of the regional services is required (citrus, avocado, tamarillo, kiwi with
  capital ≥ 2 500 €, forcing, floriculture in case of doubt, industrial tomato with persistent rain, nurseries).
* 5: the covered risks; the quantitative tests in e) (wind > 80 km/h, trees downed within 5 km) and f) (≥ 10 mm in
  ten minutes, local rainfall), the crop restrictions of i) and j) (and art. 7 n.º 2, read from the DB, for joint
  contracting of i)/j)).
* 8: frost / snow coverage regime per crop (unrestricted, phenological stage, calendar date of annex I).
* 13: the 60-day deadline for publishing the uniform policy; the 5 % / 30 % minimum-loss option.
* 16: insured value; the maximum acceptable expected yield (6-year mean without the worst year, + 20 %); when a
  price justification may be demanded (declared price ≥ 120 % of the market price).
* 18: indemnity: damage base (n.º 2), single-event 48 h window (n.º 3), deductions, 80 %, the 5 % / 30 % threshold
  with the 75 € minimum, the renewal-phase alternative (e), the payment timing (n.º 5).
* 19: premium subsidy: 25 % / 30 % (cereals) base, annex III add-ons as an input, caps 70 % / 50 %, the d) raise
  to 62 % (group iv, region D) / 67 % (group iv, region E), the n.º 3 subsidy base.
* 22: the tomador pays the premium net of subsidy and at least 30 % of the commercial premium.
* 23: definition of agricultural calamity of climatic origin (≥ 50 % generalised loss vs the regional 6-year mean
  without the worst year).
* 28: farmers' contribution to the calamity fund, 0,2 % of the insured value.
* 29: insurers' remuneration, 10 % of the fund revenue collected.
* 32: loss-ratio compensation by region (85 % above 110 % / 80 % / 65 % of premiums; cherry with fruit-cracking
  85 % / 65 % in A-C / D), with the b) adjustments (expenses ≤ 10 % of premiums, 80 % limit for OCM contracts,
  net premiums).
* 33: optional adhesion, no reinsurance of the State's share, opt-out deadlines (31 Dec of the previous year;
  30 March 2012 for 2012 OCM contracts).
* 34: insurers' contribution, 6,3 % (A-C), 9 % (D), 10,8 % (E) of processed premiums.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentages of amounts are kept exact (units of
  10⁻⁵ cent, `scaled`); the act never says how to round.
* Plantation age runs from the day of planting to the day of assessment, from date to date (DL
  47344/1966 [anexo] art. 279 c)): "a partir do n.º ano de plantação" from the day on which n−1
  years end; "decorridos que sejam 2 anos" from the day on which two end; "idade superior a 3 anos e
  inferior a 6 anos" from the day after three end to the day before six end.
* Yields are natural numbers in any fixed unit; the "média ... dos últimos seis anos, excluindo o ano de menor
  produtividade" is (sum − min)/5, compared by cross-multiplication (no rounding) or floored where a value is needed.
* Judgement facts (adequate techniques, doubts about adaptability, "fenómenos ... de carácter excepcional",
  "viável a renovação", phenological stage reached) are `Bool` inputs. Annex I dates, annex III add-ons and the
  reference tariff (missing / despacho) are parameters.
* 18 n.º 4 e): read as replacing the 80 % rule (the indemnity "corresponde aos encargos suportados" plus the
  deferral losses). 18 n.º 3 "nas quarenta e oito horas seguintes": ≤ 48 h after the first damage.
* 19 d) "pode ... ser aumentado até 62 % / 67 %": the raised cap is an input, clamped to [50 %, 62 % / 67 %].

## Findings
* Art. 34 b): the premiums for the contribution must be "em conformidade com o referido na subalínea
  ii), da alínea b) do artigo 32.º", but 32 b) ii) concerns the 80 % limit on indemnities of OCM
  contracts and says nothing of premiums; which premiums count (incl. subsidies, net of refunds,
  cancellations, taxes) is in b) iii). The finding is the reference to the wrong subalínea.
  `contribution_base_readings_differ` only shows that the number matters: it compares net premiums
  (b) iii)) with gross processed premiums, the module's choice for a reference that supplies no
  base.

## Notes (not findings)
* 1 g): the "enxerto pronto" exception ("decorridos que sejam 2 anos") coincides with the general "a partir do
  3.º ano" under this reading (`vine_graft_exception_vacuous`).
* 1 j)/l): from the 5th year (48 months) an olive grove is insurable under j) without l)'s irrigation / density
  conditions; l) only adds the time from after three years to before four
  (`young_olive_only_route_before_48`, `olive_l_not_needed_from_48`).
* 8: floriculture and nurseries are listed in art. 1 but appear in no regime of art. 8 (`frost_regime_missing`).
  8 b) i) XII ("Beterraba açucareira;") names no stage.
* 19 c)/d) cap ≤ 70 % so, when the subsidy base does not exceed the commercial premium, art. 22's 30 % floor
  never binds (`art22_floor_implied`).
* 32 / 34: compensation thresholds fall and contribution rates rise from A-C to D to E (`region_monotone`).
* 13 n.º 2 deadline: 60 days after 2011-12-30 is 2012-02-28 (`policy_deadline_value`).
* 8 b) i) XIV: "Beterraba de Primavera - a partir do aparecimento das 8 primeiras folhas, quando
  pelo menos 50 % das plantas apresentem 10 ou mais folhas". The stage name (8 leaves) and its test
  (10 leaves) disagree when 50 % of the plants have 8 or 9 leaves (`spring_beet_readings_differ`);
  under the "10 leaves" reading XIV is identical to XIII (autumn beet, `spring_beet_B_eq_autumn`).
  This is not a finding: Portaria 65/2014, art. 3, revoked this act, and its art. 4 applies the new
  rules to the contracts concluded from 1 January 2014. The new act has the same wording (anexo art.
  20 n.º 2 a) xiv)), and `Law/Acts/Portaria_65_2014/P007.lean` treats it there.
* 32 a) iii): cherry contracts with fruit-cracking cover in region E are left out of the region-E
  computation and their compensation "é calculado separadamente", but the act (searched for
  "fendilhamento") gives no percentage or method (A-C: 85 % above 85 %; D: 85 % above 65 %),
  `regionE_cherry_no_threshold`. This is not a finding: Portaria 65/2014, art. 3, revoked this act,
  and the expression did not pass to the new one.

## Left out
* 16 n.º 1 (expected yields, market prices) and 18 n.º 1 are definitional; 18 n.º 6 (despacho may change the
  thresholds) is reflected only by making the thresholds the act's defaults. 18 n.º 4 d) (several harvests:
  monthly distribution of expected revenue) is an input (`alreadyHarvested`). 32 b) iv)-v) (aggregation per
  insurer and region; joint SIPAC + OCM set) are about grouping and are not modelled beyond per-region sums.
-/

namespace Law.Acts.Portaria_318_2011.P007

open Law
open Law.Prazos (addMonths)

/-- Source: Portaria 318/2011 [decreto] art. 3 (vigor 1900-01-01). The regulation applies from 2012-01-01 and
ceases its effects on 2013-12-31 (contracts already concluded keep their effects). -/
def regulationInForce (t : Date) : Bool := decide (Date.mk 2012 1 1 ≤ t) && decide (t ≤ Date.mk 2013 12 31)

/-! ## Art. 1 — insurable crops -/

/-- Crop groups of art. 1 (split where art. 8 treats them differently). -/
inductive Crop where
  | cerealWinter      -- trigo, centeio, cevada, aveia, triticale, alpista
  | cerealSummer      -- milho, arroz, sorgo
  | legumeGrain | oilseed
  | vegFrostSensitive | vegFrostResistant
  | flaxHopsCotton | potato | vine
  | pome | stone | olive
  | walnut | hazel | almond | chestnut | carob
  | tobacco | citrus | kiwi | fig | forcing | sugarBeet
  | blueberryRaspberry  -- mirtilo, framboesa, amora
  | elder | floriculture | persimmon | loquat | avocado | tamarillo
  | industrialTomato | strawberryTree | nursery
  deriving DecidableEq, Repr

open Crop

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). Minimum plantation year ("a partir do n.º ano de
plantação") per crop; `none` = no age limit. -/
def minPlantationYear : Crop → Option Nat
  | vine => some 3 | pome => some 3 | stone => some 3 | olive => some 5
  | walnut => some 4 | hazel => some 4 | almond => some 4 | chestnut => some 5 | carob => some 8
  | citrus => some 3 | kiwi => some 3 | fig => some 5 | blueberryRaspberry => some 2 | elder => some 4
  | persimmon => some 3 | loquat => some 4 | avocado => some 3 | tamarillo => some 2
  | strawberryTree => some 5
  | _ => none

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). Minimum area in m² (j, m ii, p, q, cc). -/
def minAreaM2 : Crop → Nat
  | olive => 5000 | almond => 5000 | kiwi => 1000 | fig => 5000 | strawberryTree => 5000
  | _ => 0

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). Isolated trees / plants not insurable
(j, m ii, p, q, cc). -/
def isolatedBanned : Crop → Bool
  | olive | almond | kiwi | fig | strawberryTree => true
  | _ => false

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). Minimum density in trees per ha ("densidade
inferior a 40 / 100 árvores por ha" not insurable). -/
def minDensity : Crop → Nat
  | olive => 40 | almond => 100
  | _ => 0

/-- Facts about a plot offered for insurance. -/
structure Plot where
  crop : Crop
  /-- the day of planting -/
  plantedOn : Date
  /-- the day on which the plot is assessed -/
  today : Date
  areaM2 : Nat
  treesPerHa : Nat
  isolated : Bool
  /-- vine: casta «produtor directo» or «vinha americana» -/
  directProducer : Bool := false
  /-- vine installed with «enxerto pronto» -/
  graftedReady : Bool := false
  /-- almond: more than one variety of simultaneous flowering -/
  multiVariety : Bool := true
  /-- tamarillo: anti-frost protection -/
  frostProtection : Bool := true
  /-- nursery: licensed viveirista, replanting, open air, no public sale, not research -/
  nurseryConditions : Bool := true
  /-- olive (l): irrigated -/
  irrigated : Bool := false
  /-- olive (l): rooted in nebulisation greenhouses and single trunk -/
  nebulisedSingleTrunk : Bool := false
  /-- olive (l): conducted as a shrub -/
  shrub : Bool := false
  /-- olive (l): producer's additional information presented at contract -/
  additionalInfo : Bool := false

/-- Source: Portaria 318/2011 [anexo] art. 1 g) (vigor 1900-01-01). Age test, with the vine «enxerto pronto»
alternative ("decorridos que sejam 2 anos"). -/
def ageOk (p : Plot) : Bool :=
  match minPlantationYear p.crop with
  | none => true
  | some n =>
    decide (addMonths p.plantedOn (12 * (n - 1)) ≤ p.today) ||
      (p.crop == vine && p.graftedReady && decide (addMonths p.plantedOn 24 ≤ p.today))

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). General eligibility (all alíneas except the
young-olive route of l)). -/
def eligibleGeneral (p : Plot) : Bool :=
  ageOk p && decide (minAreaM2 p.crop ≤ p.areaM2) && !(isolatedBanned p.crop && p.isolated)
    && decide (minDensity p.crop ≤ p.treesPerHa)
    && (p.crop != vine || !p.directProducer)
    && (p.crop != almond || p.multiVariety)
    && (p.crop != tamarillo || p.frostProtection)
    && (p.crop != nursery || p.nurseryConditions)

/-- Source: Portaria 318/2011 [anexo] art. 1 l) (vigor 1900-01-01). Young olive grove (3 < age < 6 years),
irrigated, density > 200 (nebulised, single trunk) or > 1 000 (shrub), with the producer's information. -/
def eligibleYoungOlive (p : Plot) : Bool :=
  p.crop == olive && decide (addMonths p.plantedOn 36 < p.today) &&
    decide (p.today < addMonths p.plantedOn 72) && p.irrigated
    && ((p.nebulisedSingleTrunk && decide (200 < p.treesPerHa)) || (p.shrub && decide (1000 < p.treesPerHa)))
    && p.additionalInfo

/-- Source: Portaria 318/2011 [anexo] art. 1 (vigor 1900-01-01). Insurable plot. -/
def eligible (p : Plot) : Bool := eligibleGeneral p || eligibleYoungOlive p

/-- Source: Portaria 318/2011 [anexo] art. 1 a) (vigor 1900-01-01). Straw may be included up to 30 % of the
cereal's value. -/
def strawAllowed (cerealValue straw : Cents) : Prop := straw * 100 ≤ cerealValue * 30

/-- Note: the vine «enxerto pronto» alternative never changes the outcome (24 months = 3rd year). -/
theorem vine_graft_exception_vacuous (p : Plot) (h : p.crop = vine) :
    ageOk p = decide (addMonths p.plantedOn 24 ≤ p.today) := by
  simp only [ageOk, h, minPlantationYear]
  cases p.graftedReady <;> simp

/-- Note: below 48 months (before the 5th year) an olive grove is insurable only through l). -/
theorem young_olive_only_route_before_48 (p : Plot) (ho : p.crop = olive)
    (hm : p.today < addMonths p.plantedOn 48)
    (he : eligible p = true) : eligibleYoungOlive p = true := by
  simp only [eligible, eligibleGeneral, ageOk, ho, minPlantationYear, Bool.or_eq_true] at he
  rcases he with h | h
  · simp [Date.instLE, Date.instLT] at h hm
    omega
  · exact h

/-- Note: from 48 months a non-irrigated, 0,5 ha, 40 trees/ha grove is insurable under j), so l)'s conditions
are not needed. -/
theorem olive_l_not_needed_from_48 :
    eligible
      { crop := olive, plantedOn := ⟨2021, 1, 10⟩, today := ⟨2026, 1, 10⟩, areaM2 := 5000,
        treesPerHa := 40, isolated := false } = true ∧
    eligibleYoungOlive
      { crop := olive, plantedOn := ⟨2021, 1, 10⟩, today := ⟨2026, 1, 10⟩, areaM2 := 5000,
        treesPerHa := 40, isolated := false } = false := by decide

/-- Planted on 10 January 2023: an irrigated young grove falls under l) from 11 January 2026. -/
example : [10, 11].map (fun d => eligibleYoungOlive
    { crop := olive, plantedOn := ⟨2023, 1, 10⟩, today := ⟨2026, 1, d⟩, areaM2 := 100,
      treesPerHa := 300, isolated := false, irrigated := true, nebulisedSingleTrunk := true,
      additionalInfo := true }) = [false, true] := by decide

/-! ## Art. 3 — prior opinion of the regional services -/

/-- Source: Portaria 318/2011 [anexo] art. 3 (vigor 1900-01-01). A prior favourable opinion is needed:
n.º 1 citrus, avocado, tamarillo; n.º 2 kiwi with capital ≥ 2 500 €; n.º 3 forcing; n.º 4 open-air floriculture
when there are doubts on adaptability; n.º 5 industrial tomato when persistent rain is contracted; n.º 6 nurseries. -/
def priorOpinionRequired (c : Crop) (capital : Cents) (floricultureDoubt persistentRainContracted : Bool) : Bool :=
  match c with
  | citrus | avocado | tamarillo | forcing | nursery => true
  | kiwi => decide (250000 ≤ capital)
  | floriculture => floricultureDoubt
  | industrialTomato => persistentRainContracted
  | _ => false

/-! ## Art. 5 (and art. 7 n.º 2) — covered risks -/

inductive Risk where
  | fire | lightning | explosion | hail | tornado | cloudburst | frost | snow | cherryCracking | persistentRain
  deriving DecidableEq, Repr

/-- Source: Portaria 318/2011 [anexo] art. 5 e) (vigor 1900-01-01). Tornado: rotating storm reaching the ground,
or wind with instantaneous speed > 80 km/h, or wind that destroys / fells trees within 5 km of the insured goods. -/
def tornadoEvent (rotatingColumn : Bool) (windKmh : Nat) (treesDownWithin5km : Bool) : Bool :=
  rotatingColumn || decide (80 < windKmh) || treesDownWithin5km

/-- Source: Portaria 318/2011 [anexo] art. 5 f) (vigor 1900-01-01). Cloudburst: ≥ 10 mm in ten minutes (rain in
tenths of mm); flooding damage covered only if caused by rain fallen at the place itself. -/
def cloudburstEvent (rainTenthsMmIn10min : Nat) : Bool := decide (100 ≤ rainTenthsMmIn10min)

/-- Source: Portaria 318/2011 [anexo] art. 5 f) (vigor 1900-01-01). Flood damage covered within a cloudburst. -/
def cloudburstFloodCovered (rainTenthsMmIn10min : Nat) (rainFellLocally : Bool) : Bool :=
  cloudburstEvent rainTenthsMmIn10min && rainFellLocally

/-- Source: Portaria 318/2011 [anexo] art. 5 i) j) (vigor 1900-01-01). Crop restriction of the special risks:
fruit cracking only for cherry; persistent rain only for industrial tomato, generalised in the concelho and with
one of the effects i)-iv). -/
def riskAvailable (r : Risk) (c : Crop) (isCherry generalisedInConcelho listedEffect : Bool) : Bool :=
  match r with
  | .cherryCracking => c == stone && isCherry
  | .persistentRain => c == industrialTomato && generalisedInConcelho && listedEffect
  | _ => true

/-- Source: Portaria 318/2011 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Fruit cracking and persistent rain may be
contracted only together with all risks a) to h) of art. 5. -/
def specialRisksJointlyOk (contracted : Risk → Bool) : Bool :=
  !(contracted .cherryCracking || contracted .persistentRain) ||
    [Risk.fire, .lightning, .explosion, .hail, .tornado, .cloudburst, .frost, .snow].all contracted

/-! ## Art. 8 — frost and snow -/

inductive FrostRegime where
  | unrestricted | phenological | calendar | none
  deriving DecidableEq, Repr

/-- Source: Portaria 318/2011 [anexo] art. 8 (vigor 1900-01-01). Regime of the frost / snow cover per crop:
a) unrestricted; b) i) from a phenological stage; b) ii) from the annex I date. -/
def frostRegime : Crop → FrostRegime
  | forcing | citrus | hazel | carob | avocado | tamarillo | cerealSummer | oilseed | vegFrostResistant =>
      .unrestricted
  | cerealWinter | pome | chestnut | walnut | almond | stone | olive | kiwi | vine | sugarBeet
  | industrialTomato | blueberryRaspberry | elder | strawberryTree => .phenological
  | tobacco | potato | flaxHopsCotton | vegFrostSensitive | legumeGrain | fig | persimmon | loquat => .calendar
  | floriculture | nursery => .none

/-- Source: Portaria 318/2011 [anexo] art. 8 (vigor 1900-01-01). Frost / snow damage covered at date `t`
(within the contract dates), given whether the phenological stage was reached and the annex I start date. -/
def frostCovered (c : Crop) (stageReached : Bool) (annexIStart t : Date) : Bool :=
  match frostRegime c with
  | .unrestricted => true
  | .phenological => stageReached
  | .calendar => decide (annexIStart ≤ t)
  | .none => false

/-- Note: only floriculture and nurseries have no art. 8 regime. -/
theorem frost_regime_missing (c : Crop) : frostRegime c = .none ↔ c = floriculture ∨ c = nursery := by
  cases c <;> simp [frostRegime]

/-- Source: Portaria 318/2011 [anexo] art. 8 b) i) XIII (vigor 1900-01-01). Autumn beet: from 10 leaves on at
least 50 % of the plants (`leaves50` = leaves reached by at least half of the plants). -/
def autumnBeetStage (leaves50 : Nat) : Bool := decide (10 ≤ leaves50)

/-- Source: Portaria 318/2011 [anexo] art. 8 b) i) XIV (vigor 1900-01-01). Spring beet, reading A (the stage
named: "aparecimento das 8 primeiras folhas"). -/
def springBeetStageA (leaves50 : Nat) : Bool := decide (8 ≤ leaves50)

/-- Source: Portaria 318/2011 [anexo] art. 8 b) i) XIV (vigor 1900-01-01). Spring beet, reading B (the defining
test: "pelo menos 50 % das plantas apresentem 10 ou mais folhas"). -/
def springBeetStageB (leaves50 : Nat) : Bool := decide (10 ≤ leaves50)

/-- The two readings of XIV differ exactly when half the plants have 8 or 9 leaves. Not a finding:
Portaria 65/2014, art. 3, revoked this act (see the notes). -/
theorem spring_beet_readings_differ (n : Nat) :
    springBeetStageA n ≠ springBeetStageB n ↔ n = 8 ∨ n = 9 := by
  simp only [springBeetStageA, springBeetStageB]
  by_cases h1 : 8 ≤ n <;> by_cases h2 : 10 ≤ n <;> simp [h1, h2] <;> omega

/-- Under reading B the spring-beet rule is the autumn-beet rule. -/
theorem spring_beet_B_eq_autumn : springBeetStageB = autumnBeetStage := rfl

/-! ## Art. 13 — contracting -/

/-- Source: Portaria 318/2011 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The uniform policy must be published within
60 days of the Portaria's publication (Diário da República of 2011-12-30). -/
def policyDeadline : Date := Date.addDays ⟨2011, 12, 30⟩ 60

theorem policy_deadline_value : policyDeadline = ⟨2012, 2, 28⟩ := by decide

/-- Source: Portaria 318/2011 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The farmer's minimum-loss option. -/
inductive MinLoss where
  | five | thirty
  deriving DecidableEq, Repr

/-- Source: Portaria 318/2011 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Minimum loss, 5 % or 30 % of the insured
value. -/
def MinLoss.rate : MinLoss → Rate
  | .five => 5000
  | .thirty => 30000

/-! ## Arts. 16, 18, 23 — yields -/

/-- Yields of the last six years. -/
structure SixYears where
  y1 : Nat
  y2 : Nat
  y3 : Nat
  y4 : Nat
  y5 : Nat
  y6 : Nat
  deriving Repr

def SixYears.sum (s : SixYears) : Nat := s.y1 + s.y2 + s.y3 + s.y4 + s.y5 + s.y6
def SixYears.worst (s : SixYears) : Nat := min s.y1 (min s.y2 (min s.y3 (min s.y4 (min s.y5 s.y6))))
/-- Sum of the five best years (the mean is this over 5). -/
def SixYears.best5 (s : SixYears) : Nat := s.sum - s.worst

/-- Source: Portaria 318/2011 [anexo] art. 16 n.º 3 (vigor 1900-01-01). The declared expected yield is acceptable
if ≤ the mean of the last six years without the worst one, + 20 % (exact comparison); without records, a
declaration of the regional services attests it. -/
def expectedYieldAcceptable (declared : Nat) (records : Option SixYears) (servicesAttest : Bool) : Bool :=
  match records with
  | some s => decide (declared * 500 ≤ s.best5 * 120)
  | none => servicesAttest

/-- Source: Portaria 318/2011 [anexo] art. 16 n.º 4 (vigor 1900-01-01). A price justification may be demanded when
the declared price exceeds the regional market price by 20 % or more. -/
def priceJustificationDue (declared market : Cents) : Bool := decide (market * 120 ≤ declared * 100)

/-- Source: Portaria 318/2011 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Transport costs are left out of the
insured value when a loss would spare them. -/
def insuredValue (production : Nat) (price : Cents) (transport : Cents) (transportSparedOnLoss : Bool) : Cents :=
  production * price + (if transportSparedOnLoss then 0 else transport)

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Yield used for the damage: the real one;
failing it, the 6-year mean without the worst year + 20 % (floored); failing that, the services' declaration;
the fallbacks are capped at the insured's declaration. -/
def damageYield (real : Option Nat) (records : Option SixYears) (servicesYield declared : Nat) : Nat :=
  match real with
  | some r => r
  | none =>
    match records with
    | some s => min declared (s.best5 * 120 / 500)
    | none => min declared servicesYield

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Losses with the same cause within the 48
hours after the first damage form a single event (time in minutes after the first damage). -/
def sameEvent (sameCause : Bool) (minutesAfterFirst : Nat) : Bool := sameCause && decide (minutesAfterFirst ≤ 48 * 60)

/-- Source: Portaria 318/2011 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Calamity of climatic origin: exclusively
climatic, exceptional phenomena causing a generalised loss of at least 50 % against the regional 6-year mean
without the worst year (no + 20 %); n.º 1 the risks must be uninsurable. -/
def agriculturalCalamity (climaticExceptional generalised uninsurable : Bool) (actual : Nat) (regional : SixYears) :
    Bool :=
  climaticExceptional && generalised && uninsurable && decide (actual * 10 ≤ regional.best5)

/-! ## Art. 18 — indemnity -/

/-- Inputs of an indemnity computation (per insured item). -/
structure Claim where
  insured : Cents
  /-- damage valued under n.º 1-2 -/
  damage : Cents
  /-- cultivation / harvest costs not incurred -/
  costsSaved : Cents
  /-- transport not made -/
  transportSaved : Cents
  transportIncluded : Bool
  /-- d): value of harvests already made -/
  alreadyHarvested : Cents := 0
  option : MinLoss
  /-- e): renewal of the crop technically and economically viable -/
  renewalPhase : Bool := false
  /-- e): costs borne up to the event -/
  costsBorne : Cents := 0
  /-- e): losses from the deferral of the harvest -/
  deferralLoss : Cents := 0

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Loss actually suffered: damage minus
unincurred costs, minus transport not made if included in the insured value, minus harvests already made (d). -/
def Claim.loss (c : Claim) : Cents :=
  c.damage - c.costsSaved - (if c.transportIncluded then c.transportSaved else 0) - c.alreadyHarvested

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 4 b) (vigor 1900-01-01). Not indemnifiable below 5 % / 30 % of
the insured value (per the art. 13 n.º 3 option), with a minimum of 75 €. -/
def belowThreshold (c : Claim) : Bool :=
  decide (c.loss * 100000 < c.insured * c.option.rate) || decide (c.loss < 7500)

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 4 a) c) e) (vigor 1900-01-01). Indemnity in units of 10⁻⁵ cent:
80 % of the whole loss once the threshold is reached (c), nothing below it (b); in the renewal phase (e), the costs
borne plus deferral losses. -/
def indemnity (c : Claim) : Int :=
  if c.renewalPhase then (c.costsBorne + c.deferralLoss) * 100000
  else if belowThreshold c then 0
  else scaled c.loss 80000

/-- Source: Portaria 318/2011 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Payment not before the normal marketing
season, unless the event occurred in the renewal phase. -/
def paymentAllowed (renewalPhase : Bool) (seasonStart t : Date) : Bool := renewalPhase || decide (seasonStart ≤ t)

/-- The franchise is not deductible: one cent of loss more at the threshold triggers 80 % of the whole loss. -/
theorem indemnity_cliff :
    let base : Claim := { insured := 100000, damage := 29999, costsSaved := 0, transportSaved := 0,
                          transportIncluded := false, option := .thirty }
    indemnity base = 0 ∧ indemnity { base with damage := 30000 } = scaled 24000 100000 := by decide

/-- The 75 € minimum dominates the percentage threshold when the percentage of the insured value is below 75 €. -/
theorem min75_binds (c : Claim) (h : c.loss < 7500) : belowThreshold c = true := by
  simp [belowThreshold, h]

/-! ## Arts. 19, 22 — premium subsidy -/

inductive Region where
  | A | B | C | D | E
  deriving DecidableEq, Repr

/-- Source: Portaria 318/2011 [anexo] art. 19 n.º 2 a) (vigor 2012-03-21). Base-cover subsidy: 25 %, 30 % for
cereals. -/
def baseSubsidy (cereal : Bool) : Rate := if cereal then 30000 else 25000

/-- Source: Portaria 318/2011 [anexo] art. 19 n.º 2 d) (vigor 2012-03-21). Ceiling up to which the 5 %-option cap
may be raised: collective contracts, group iv of annex I, budget available; region D 62 %, region E 67 %. -/
def raisedCeiling (collective : Bool) (region : Region) (group : Nat) (budget : Bool) : Option Rate :=
  if collective && budget && group == 4 then
    (match region with | .D => some 62000 | .E => some 67000 | _ => none)
  else none

/-- Source: Portaria 318/2011 [anexo] art. 19 n.º 2 c) (vigor 2012-03-21). Cap: 70 % with the 30 % option,
50 % with the 5 % option, raised under d) to the cap actually set (`raised`, clamped to the d) ceiling). -/
def subsidyCap (opt : MinLoss) (collective : Bool) (region : Region) (group : Nat) (budget : Bool) (raised : Rate) :
    Rate :=
  match opt with
  | .thirty => 70000
  | .five =>
    match raisedCeiling collective region group budget with
    | some m => max 50000 (min raised m)
    | none => 50000

/-- Source: Portaria 318/2011 [anexo] art. 19 n.º 2 (vigor 2012-03-21). Subsidy rate: base + annex III add-ons
(cumulative, b), capped (c, d). -/
def subsidyRate (cereal : Bool) (annexIII : Rate) (cap : Rate) : Rate := min (baseSubsidy cereal + annexIII) cap

/-- Source: Portaria 318/2011 [anexo] art. 19 n.º 3 (vigor 2012-03-21). Subsidy base: premium net of taxes,
para-fiscal charges and policy cost, limited to the reference-tariff premium. -/
def subsidyBase (premium taxes policyCost referencePremium : Cents) : Cents :=
  min (premium - taxes - policyCost) referencePremium

/-- Source: Portaria 318/2011 [anexo] art. 22 (vigor 1900-01-01). The tomador pays the premium net of the subsidy,
but at least 30 % of the commercial premium (units of 10⁻⁵ cent). -/
def tomadorPays (commercial : Cents) (subsidy : Int) : Int :=
  max (commercial * 100000 - subsidy) (scaled commercial 30000)

theorem raisedCeiling_le (col : Bool) (r : Region) (g : Nat) (b : Bool) (m : Rate)
    (h : raisedCeiling col r g b = some m) : m ≤ 67000 := by
  unfold raisedCeiling at h
  split at h
  · cases r <;> simp at h <;> subst h <;> decide
  · simp at h

/-- Every cap is at most 70 % (so the 5 % option never gets more than the 30 % option). -/
theorem cap_le_70 (o : MinLoss) (col : Bool) (r : Region) (g : Nat) (b : Bool) (x : Rate) :
    subsidyCap o col r g b x ≤ 70000 := by
  cases o
  · simp only [subsidyCap]
    split
    · rename_i m hm
      have := raisedCeiling_le col r g b m hm
      simp only [Rate] at *
      omega
    · decide
  · show (70000 : Int) ≤ 70000; decide

/-- Note: when the subsidy base does not exceed the commercial premium, art. 22's 30 % floor never binds. -/
theorem art22_floor_implied (commercial base : Cents) (rate : Rate) (hb0 : 0 ≤ base) (hb : base ≤ commercial)
    (hr0 : 0 ≤ rate) (hr : rate ≤ 70000) :
    tomadorPays commercial (scaled base rate) = commercial * 100000 - scaled base rate := by
  unfold tomadorPays scaled
  have h1 : base * rate ≤ commercial * rate := Int.mul_le_mul_of_nonneg_right hb hr0
  have h2 : commercial * rate ≤ commercial * 70000 :=
    Int.mul_le_mul_of_nonneg_left hr (Int.le_trans hb0 hb)
  simp only [Cents, Rate] at *
  omega

/-! ## Arts. 28, 29 — calamity fund -/

/-- Source: Portaria 318/2011 [anexo] art. 28 (vigor 1900-01-01). Farmer's contribution: 0,2 % of the insured
value, collected with the premium (10⁻⁵ cent). -/
def farmerContribution (insured : Cents) : Int := scaled insured 200

/-- Source: Portaria 318/2011 [anexo] art. 29 (vigor 1900-01-01). Insurers' remuneration: 10 % of the fund
revenue collected on contracts whose tomador paid the contribution (10⁻⁵ cent). -/
def insurerRemuneration (revenue : Cents) : Int := scaled revenue 10000

/-- Per contract the insurer's remuneration is 0,02 % of the insured value. -/
theorem remuneration_is_002pct (insured : Cents) :
    scaled (farmerContribution insured) 10000 = scaled insured 20 * 100000 := by
  simp only [farmerContribution, scaled]
  rw [Int.mul_assoc, Int.mul_assoc]; rfl

/-! ## Arts. 32-34 — loss-ratio compensation -/

/-- Source: Portaria 318/2011 [anexo] art. 32 a) (vigor 2012-03-21). Threshold (% of premiums) above which 85 % of
indemnities is compensated: A-C 110 %, D 80 %, E 65 %. -/
def thresholdStd : Region → Rate
  | .A | .B | .C => 110000
  | .D => 80000
  | .E => 65000

/-- Source: Portaria 318/2011 [anexo] art. 32 a) (vigor 2012-03-21). Threshold for cherry contracts with
fruit-cracking cover: A-C 85 %, D 65 %; E "calculado separadamente" with no method given (`none`). -/
def thresholdCherry : Region → Option Rate
  | .A | .B | .C => some 85000
  | .D => some 65000
  | .E => none

/-- Source: Portaria 318/2011 [anexo] art. 32 b) i) ii) (vigor 2012-03-21). Indemnities counted: paid indemnities
(OCM contracts counted at the 80 % limit of art. 18 n.º 4 a), or the policy's lower rate) plus expert / settlement
expenses up to 10 % of premiums (10⁻⁵ cent). `ocmLoss` = losses of OCM contracts, `ocmRate` their policy rate. -/
def countedIndemnities (sipacPaid ocmLoss : Cents) (ocmRate : Rate) (expenses premiums : Cents) : Int :=
  sipacPaid * 100000 + scaled ocmLoss (min ocmRate 80000) + min (expenses * 100000) (scaled premiums 10000)

/-- Source: Portaria 318/2011 [anexo] art. 32 b) iii) (vigor 2012-03-21). Premiums counted: total premiums incl.
subsidies, net of refunds and cancellations, minus taxes and charges. -/
def netPremiums (total refunds cancellations taxes : Cents) : Cents := total - refunds - cancellations - taxes

/-- Source: Portaria 318/2011 [anexo] art. 32 a) (vigor 2012-03-21). State compensation: 85 % of the indemnities
(10⁻⁵ cent) in excess of `thr` % of the premiums; result in units of 10⁻¹⁰ cent. -/
def compensation (indemn : Int) (premiums : Cents) (thr : Rate) : Int :=
  85000 * max 0 (indemn - scaled premiums thr)

/-- Source: Portaria 318/2011 [anexo] art. 32 a) (vigor 2012-03-21). Compensation for a region's contract pool;
`none` when the pool has no computable rule (cherry fruit-cracking contracts of region E). -/
def regionCompensation (r : Region) (cherryCracking : Bool) (indemn : Int) (premiums : Cents) : Option Int :=
  if cherryCracking then (thresholdCherry r).map (compensation indemn premiums)
  else some (compensation indemn premiums (thresholdStd r))

/-- The act gives no rule to compute the compensation of the region E cherry fruit-cracking
contracts, unlike A-D. Not a finding: Portaria 65/2014, art. 3, revoked this act (see the notes). -/
theorem regionE_cherry_no_threshold (i : Int) (p : Cents) :
    regionCompensation .E true i p = none ∧
    ∀ r, r ≠ .E → (regionCompensation r true i p).isSome := by
  refine ⟨rfl, ?_⟩
  intro r hr; cases r <;> simp_all [regionCompensation, thresholdCherry]

/-- Source: Portaria 318/2011 [anexo] art. 33 n.º 2 n.º 3 (vigor 2012-03-21). Opt-out notice to IFAP: by 31
December of the previous year; for 2012 OCM contracts, by 30 March 2012. -/
def optOutTimely (year : Nat) (ocm2012 : Bool) (notice : Date) : Bool :=
  if ocm2012 && year == 2012 then decide (notice ≤ ⟨2012, 3, 30⟩)
  else decide (notice ≤ ⟨year - 1, 12, 31⟩)

/-- Source: Portaria 318/2011 [anexo] art. 33 n.º 1 (vigor 2012-03-21). An adhering insurer may not reinsure the
State's share. -/
def reinsuranceAllowed (adhered reinsuresStateShare : Bool) : Bool := !(adhered && reinsuresStateShare)

/-- Source: Portaria 318/2011 [anexo] art. 34 a) (vigor 1900-01-01). Insurers' contribution rate on processed
premiums: A-C 6,3 %, D 9 %, E 10,8 % (adhesion covers all regions). -/
def contributionRate : Region → Rate
  | .A | .B | .C => 6300
  | .D => 9000
  | .E => 10800

/-- Source: Portaria 318/2011 [anexo] art. 34 (vigor 1900-01-01). Contribution (10⁻⁵ cent) on a premium base. -/
def insurerContribution (r : Region) (premiumBase : Cents) : Int := scaled premiumBase (contributionRate r)

/-- Source: Portaria 318/2011 [anexo] art. 34 b) (vigor 1900-01-01). Letter of art. 34 b): 32 b)
ii) says nothing about premiums. The gross processed premiums are the module's choice of base, for
comparison only; the text does not give them. -/
def contributionLiteral (r : Region) (total _refunds _cancellations _taxes : Cents) : Int :=
  insurerContribution r total

/-- Source: Portaria 318/2011 [anexo] art. 34 b) (vigor 1900-01-01). Intended reading: premiums as in 32 b) iii). -/
def contributionIntended (r : Region) (total refunds cancellations taxes : Cents) : Int :=
  insurerContribution r (netPremiums total refunds cancellations taxes)

/-- The base of 32 b) iii) and gross premiums (the module's choice for the letter of art. 34 b),
which cites 32 b) ii)) differ whenever refunds, cancellations or taxes are positive. -/
theorem contribution_base_readings_differ (r : Region) (t f c x : Cents) (h : 0 < f + c + x) :
    contributionIntended r t f c x < contributionLiteral r t f c x := by
  unfold contributionIntended contributionLiteral insurerContribution netPremiums scaled
  simp only [Cents] at h
  have hr : 0 < contributionRate r := by cases r <;> decide
  have : (t - f - c - x) * contributionRate r < t * contributionRate r :=
    Int.mul_lt_mul_of_pos_right (by omega) hr
  exact this

/-- Note: compensation thresholds fall and contribution rates rise with the risk of the region. -/
theorem region_monotone :
    thresholdStd .E < thresholdStd .D ∧ thresholdStd .D < thresholdStd .A ∧
    contributionRate .A < contributionRate .D ∧ contributionRate .D < contributionRate .E ∧
    (∀ r t, thresholdCherry r = some t → t < thresholdStd r) := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  intro r t h; cases r <;> simp [thresholdCherry] at h <;> subst h <;> decide

end Law.Acts.Portaria_318_2011.P007
