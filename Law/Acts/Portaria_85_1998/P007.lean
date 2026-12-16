import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 85/98 (regulamento das ajudas às medidas agro-ambientais), batch 007

## Articles formalized
* 3: groups I to III are paid as annual premiums over five years.
* 4: non-cumulation of aids on the same parcela agrícola (a)-(d), including the exception "protecção integrada"
  + "vinha em socalcos na Região Demarcada do Douro" up to 115 % of the protecção integrada aid; n.º 2
  definition of parcela agrícola (one continuous area, one crop, one farmer).
* 11: access to the luta química aconselhada aid (≥ 1 ha under the avisos system, enrolment, training attended
  or within one year of approval).
* 13: luta química aconselhada aid: 36,2 / 29 / 21,7 ECU/ha by bands (10 ha, 25 ha).
* 16: protecção / produção integrada aid per crop and modulation 100 % / 80 % / 60 % (bands 10 ha, 50 ha).
* 17: access to the agricultura biológica aid (minimum areas 1 / 0,5 / 0,1 ha, notification, training within a
  year unless one campaign already done, control regime).
* 19 n.ºs 2-3: 20 % increase during conversion (2 years annual crops, 3 years perennial crops), and after
  conversion when ≥ 70 % of the production is processed/marketed as biological; n.º 1 base value is a parameter.
* 27 n.ºs 2-3: abandoned forest surface (10 years without use or without the necessary interventions) and
  agricultural land inside a forest patch (≤ 5 ha, ≥ 75 % of the perimeter bordering forest).
* 31: maintenance plan: matos cleaning at least twice in five years, admissible cleaning types (controlled fire
  only for the art. 27 n.º 1 a) measure), other mandatory operations, n.º 5 duty for livestock holdings.
* 32 n.º 2: aid for the art. 27 n.º 1 b) measure, 129,2 / 103,4 ECU/ha (band 5 ha).
* 33: groups of beneficiaries (contiguous, autonomous until candidature, joint management, no member above 75 %,
  art. 31 commitments).
* 35: aid for agricultural land inside forest patches, 84,5 / 67,6 ECU/ha (band 10 ha).
* 36: commitments (no burning in interdicted periods, cleared strip ≥ 3 m, for cereals one harrowing after
  the harvest and by 15 September).
* 40 n.º 2: IFADAP pays by 15 October of each year.

## Modelling choices and readings
* Money in hundredths of an ECU (`ECUc`), areas in ares (1 ha = 100 a; 0,1 ha = 10 a), widths in cm. An aid is
  `rate (ECUc/ha) × area (ares)`, i.e. in units of 10⁻⁴ ECU; no rounding (the text gives none).
* Bands (13, 16 n.º 2, 32 n.º 2, 35): the bands of 13 ("até 10 ha", "de 10 ha a 25 ha") and of 16 n.º 2 overlap
  at exactly 10 ha. Main reading: degressive by tranche (each rate applies to the hectares inside its band),
  under which the overlap is harmless (`lqa_marginal_mono`, `lqa_marginal_boundary`). The alternative reading
  (one rate on the whole area, "até" inclusive) is also encoded: it makes the aid fall when the area grows
  (`lqa_whole_cliff`, `pi_whole_cliff`, `forest_b_whole_cliff`). Neither reading is fixed by the text.
* 4 a): "até ao montante de 115% da ajuda a conceder no âmbito da protecção integrada" is read as a cap on the
  combined aid (PI + socalcos ≤ 115 % of PI); the alternative (socalcos alone ≤ 115 % of PI) is encoded too
  (`cap_readings_differ`).
* 4: only the listed pairs are excluded; the article is symmetric (`notCumulable_symm`).
* 11 c): the one-year period runs from the approval of the candidatura (CC month arithmetic,
  `Law.Prazos.addMonths`). 17 c) does not say what starts the year; read as the same approval date.
* 17 a): each minimum is a separate alternative; areas of different types are not added.
* 19: the conversion year is counted from the start of conversion (1 = first year); the annual proof of the
  70 % share is an input (milli-percent). The two increases never overlap (`increase_at_most_20`).
* 27 n.º 2: "durante os últimos 10 anos" is read as applying to both limbs; years since the last use /
  intervention are `Option Nat` (`none` = never).
* 36 c): "após a colheita" read strictly (harrowing on a later day than the harvest).
* Judgment inputs (Bool): enrolment, notification, control regime, interdicted-period burning, "contíguas",
  "geridas de forma autónoma", silvicultural operations of 31 n.ºs 1-3.

## Notes (not findings)
* 33 opens "Para efeitos do n.º 1 do artigo anterior", but 32 n.º 1 only refers to the anexo VII values, which are
  not in this batch; the groups presumably matter in that annex. Encoded as a standalone definition.
* 36 c): a cereal harvested after 15 September cannot meet the harrowing commitment in that year
  (`late_harvest_impossible`). Whether such cereals are in scope is outside the text; noted, not reported.
* 19 n.º 1 and 32 n.º 1 point to anexos I and VII, not in this batch: their values are parameters.
* 4 c) names aids of Portaria 693/94 only as a measure label; nothing from that act is used.

## Findings
None.

## Left out
40 n.º 1 (contracts with IFADAP: organisational), 31 n.º 3 (optional operations, judgment), the plan's
"alterações propostas pelos serviços oficiais" (procedure).
-/

namespace Law.Acts.Portaria_85_1998.P007

open Law

/-- Hundredths of an ECU. -/
abbrev ECUc := Int

/-! ## Art. 3 -/

/-- Source: Portaria 85/1998 [decreto] art. 3 (vigor 1900-01-01). Groups I-III: an annual premium is due in
year `k` (1-based) of the commitment only for k = 1..5. -/
def premiumDue (group : Nat) (k : Nat) : Bool :=
  (1 ≤ group && group ≤ 3) && (1 ≤ k && k ≤ 5)

theorem premium_count (g : Nat) (hg : 1 ≤ g ∧ g ≤ 3) :
    ((List.range 20).filter (fun k => premiumDue g k)).length = 5 := by
  rcases hg with ⟨h1, h2⟩
  have : g = 1 ∨ g = 2 ∨ g = 3 := by omega
  rcases this with rfl | rfl | rfl <;> decide

/-! ## Art. 4 -/

inductive Measure
  | g1ProtIntegrada | g1ProdIntegrada | g1AgBiologica | g1LutaQuimica
  | g2OlivalTradicional | g2PomarTradicionalSequeiro | g2VinhaSocalcosDouro | g2Other
  | g3TerrasMancha | g3Other
  /-- aid of Portaria 693/94 for demonstration fields in PI/ProdI/AB -/
  | p693Demonstracao
  deriving DecidableEq, Repr

def Measure.group : Measure → Nat
  | .g1ProtIntegrada | .g1ProdIntegrada | .g1AgBiologica | .g1LutaQuimica => 1
  | .g2OlivalTradicional | .g2PomarTradicionalSequeiro | .g2VinhaSocalcosDouro | .g2Other => 2
  | .g3TerrasMancha | .g3Other => 3
  | .p693Demonstracao => 0

def Measure.isPIorProdIorAB : Measure → Bool
  | .g1ProtIntegrada | .g1ProdIntegrada | .g1AgBiologica => true
  | _ => false

/-- Ordered check of art. 4 n.º 1 a)-d) for `x` against `y`. -/
def excludedDir (x y : Measure) : Bool :=
  -- a) PI / ProdI / AB vs groups II-III, except PI with vinha em socalcos Douro
  (x.isPIorProdIorAB && (y.group == 2 || y.group == 3) &&
     !(x == .g1ProtIntegrada && y == .g2VinhaSocalcosDouro)) ||
  -- b) luta química vs olival tradicional and pomares tradicionais de sequeiro
  (x == .g1LutaQuimica && (y == .g2OlivalTradicional || y == .g2PomarTradicionalSequeiro)) ||
  -- c) PI / ProdI / AB vs Portaria 693/94 demonstration fields
  (x.isPIorProdIorAB && y == .p693Demonstracao) ||
  -- d) group II vs group III maintenance of land inside forest patches
  (x.group == 2 && y == .g3TerrasMancha)

/-- Source: Portaria 85/1998 [decreto] art. 4 n.º 1 a)-d) (vigor 1900-01-01). Two aids on the same parcela
agrícola are not cumulable (in either order). -/
def notCumulable (x y : Measure) : Bool := excludedDir x y || excludedDir y x

/-- Source: Portaria 85/1998 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A parcela agrícola: continuous area,
a single crop, a single farmer. -/
structure Parcela where
  continuous : Bool
  crops : Nat
  farmers : Nat

def Parcela.valid (p : Parcela) : Bool := p.continuous && p.crops == 1 && p.farmers == 1

/-- Source: Portaria 85/1998 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). Combined-cap reading: PI + vinha
em socalcos together at most 115 % of the PI aid. Returns the socalcos aid actually payable. -/
def socalcosPayableCombined (pi socalcos : ECUc) : ECUc :=
  max 0 (min socalcos ((pi * 115) / 100 - pi))

/-- Alternative reading of art. 4 n.º 1 a): the socalcos aid alone at most 115 % of the PI aid. -/
def socalcosPayableAlone (pi socalcos : ECUc) : ECUc :=
  max 0 (min socalcos ((pi * 115) / 100))

theorem notCumulable_symm (x y : Measure) : notCumulable x y = notCumulable y x := by
  unfold notCumulable; cases excludedDir x y <;> cases excludedDir y x <;> rfl

theorem pi_socalcos_allowed : notCumulable .g1ProtIntegrada .g2VinhaSocalcosDouro = false := by decide
theorem prodi_socalcos_excluded : notCumulable .g1ProdIntegrada .g2VinhaSocalcosDouro = true := by decide

/-- Under the combined reading the socalcos aid never exceeds 15 % of the PI aid (for PI ≥ 0). -/
theorem combined_cap_15 (pi s : ECUc) (h : 0 ≤ pi) :
    socalcosPayableCombined pi s * 100 ≤ pi * 15 := by
  unfold socalcosPayableCombined ECUc at *; omega

/-- The readings differ, e.g. PI vinha 362,3 ECU and socalcos 200 ECU. -/
theorem cap_readings_differ :
    socalcosPayableCombined 36230 20000 ≠ socalcosPayableAlone 36230 20000 := by decide

/-! ## Banded aids (arts. 13, 16, 32, 35) -/

/-- Tranche reading, two bands: `r1` up to `b` ares, `r2` above. Result: ECUc/ha × ares. -/
def tranche2 (r1 r2 : Int) (b a : Nat) : Int :=
  r1 * (min a b : Nat) + r2 * (a - b : Nat)

/-- Tranche reading, three bands. -/
def tranche3 (r1 r2 r3 : Int) (b1 b2 a : Nat) : Int :=
  r1 * (min a b1 : Nat) + r2 * (min a b2 - b1 : Nat) + r3 * (a - b2 : Nat)

/-- Whole-area reading, inclusive upper bound. -/
def whole2 (r1 r2 : Int) (b a : Nat) : Int := if a ≤ b then r1 * a else r2 * a
def whole3 (r1 r2 r3 : Int) (b1 b2 a : Nat) : Int :=
  if a ≤ b1 then r1 * a else if a ≤ b2 then r2 * a else r3 * a

/-- Source: Portaria 85/1998 [decreto] art. 13 a)-c) (vigor 1900-01-01). Luta química aconselhada:
36,2 ECU/ha up to 10 ha, 29 ECU/ha from 10 to 25 ha, 21,7 ECU/ha above 25 ha (tranche reading). -/
def lqaAid (ares : Nat) : Int := tranche3 3620 2900 2170 1000 2500 ares

/-- Source: Portaria 85/1998 [decreto] art. 13 a)-c) (vigor 1900-01-01). Whole-area reading. -/
def lqaAidWhole (ares : Nat) : Int := whole3 3620 2900 2170 1000 2500 ares

theorem lqa_marginal_mono (a b : Nat) (h : a ≤ b) : lqaAid a ≤ lqaAid b := by
  unfold lqaAid tranche3; omega

/-- At the overlapping 10 ha point both bands give the same tranche total. -/
theorem lqa_marginal_boundary : lqaAid 1000 = 3620 * 1000 := by decide

theorem lqa_whole_cliff : lqaAidWhole 1001 < lqaAidWhole 1000 ∧ lqaAidWhole 2501 < lqaAidWhole 2500 := by
  decide

inductive PICrop | pomoideasPrunoideasCitrinos | vinha | protegidas | horticulturaArLivre
  deriving DecidableEq, Repr

inductive IntegratedMode | protecao (c : PICrop) | producaoPomoideas
  deriving DecidableEq, Repr

/-- Source: Portaria 85/1998 [decreto] art. 16 n.º 1 a)-b) (vigor 1900-01-01). Base aid, ECUc/ha. -/
def piBase : IntegratedMode → Int
  | .protecao .pomoideasPrunoideasCitrinos => 48300
  | .protecao .vinha => 36230
  | .protecao .protegidas => 30190
  | .protecao .horticulturaArLivre => 18110
  | .producaoPomoideas => 57360

/-- Source: Portaria 85/1998 [decreto] art. 16 n.º 2 a)-c) (vigor 1900-01-01). Modulation 100 % up to 10 ha,
80 % from 10 to 50 ha, 60 % above 50 ha (tranche reading); result in ECUc × ares × milli-percent. -/
def piAidScaled (m : IntegratedMode) (ares : Nat) : Int :=
  piBase m * tranche3 100000 80000 60000 1000 5000 ares

/-- Source: Portaria 85/1998 [decreto] art. 16 n.º 2 a)-c) (vigor 1900-01-01). Whole-area reading. -/
def piAidScaledWhole (m : IntegratedMode) (ares : Nat) : Int :=
  piBase m * whole3 100000 80000 60000 1000 5000 ares

theorem pi_marginal_mono (m : IntegratedMode) (a b : Nat) (h : a ≤ b) :
    piAidScaled m a ≤ piAidScaled m b := by
  have hb : 0 ≤ piBase m := by cases m with | protecao c => cases c <;> decide | producaoPomoideas => decide
  unfold piAidScaled
  apply Int.mul_le_mul_of_nonneg_left _ hb
  unfold tranche3; omega

theorem pi_whole_cliff (m : IntegratedMode) :
    piAidScaledWhole m 1001 < piAidScaledWhole m 1000 ∧ piAidScaledWhole m 5001 < piAidScaledWhole m 5000 := by
  cases m with
  | protecao c => cases c <;> decide
  | producaoPomoideas => decide

/-- Source: Portaria 85/1998 [decreto] art. 32 n.º 2 a)-b) (vigor 1900-01-01). Art. 27 n.º 1 b) measure:
129,2 ECU/ha up to 5 ha, 103,4 ECU/ha above (tranche reading). -/
def forestBAid (ares : Nat) : Int := tranche2 12920 10340 500 ares

/-- Source: Portaria 85/1998 [decreto] art. 32 n.º 2 a)-b) (vigor 1900-01-01). Whole-area reading. -/
def forestBAidWhole (ares : Nat) : Int := whole2 12920 10340 500 ares

theorem forest_b_whole_cliff : forestBAidWhole 501 < forestBAidWhole 500 := by decide

/-- Source: Portaria 85/1998 [decreto] art. 35 a)-b) (vigor 1900-01-01). Agricultural land inside forest
patches: 84,5 ECU/ha up to 10 ha, 67,6 ECU/ha above (tranche reading). -/
def manchaAid (ares : Nat) : Int := tranche2 8450 6760 1000 ares

/-- Source: Portaria 85/1998 [decreto] art. 35 a)-b) (vigor 1900-01-01). Whole-area reading. -/
def manchaAidWhole (ares : Nat) : Int := whole2 8450 6760 1000 ares

/-- Art. 27 n.º 3 caps each such land at 5 ha; for an area within that cap the tranche and whole-area
readings of art. 35 coincide (art. 35 b) needs an aggregated area above 10 ha). -/
theorem mancha_single_parcel (a : Nat) (h : a ≤ 500) : manchaAid a = manchaAidWhole a := by
  unfold manchaAid manchaAidWhole tranche2 whole2
  rw [if_pos (by omega)]
  have h1 : min a 1000 = a := by omega
  have h2 : a - 1000 = 0 := by omega
  rw [h1, h2]; simp

/-! ## Art. 11 -/

structure LqaApplicant where
  aresWithAvisos : Nat
  enrolledAvisos : Bool
  attendedBefore : Bool
  approval : Date
  /-- date of attendance of the awareness action after approval, if any -/
  attendedOn : Option Date

/-- Source: Portaria 85/1998 [decreto] art. 11 a)-c) (vigor 1900-01-01). Access to the luta química
aconselhada aid; training already done or within one year of approval. -/
def lqaEligible (p : LqaApplicant) : Bool :=
  decide (100 ≤ p.aresWithAvisos) && p.enrolledAvisos &&
  (p.attendedBefore ||
    match p.attendedOn with
    | some d => decide (d ≤ Law.Prazos.addMonths p.approval 12)
    | none => false)

/-! ## Art. 17 -/

structure BioApplicant where
  aresPerennial : Nat   -- fruticultura, vinha, olival
  aresAnnualOpen : Nat  -- culturas anuais de ar livre
  aresProtected : Nat   -- culturas protegidas
  notifiedDGDR : Bool
  trainedOrCommitted : Bool
  /-- campaigns of biological production already completed at the candidature -/
  campaignsDone : Nat
  underControl : Bool

/-- Source: Portaria 85/1998 [decreto] art. 17 a)-d) (vigor 1900-01-01). Access to the agricultura biológica
aid. -/
def bioEligible (p : BioApplicant) : Bool :=
  (decide (100 ≤ p.aresPerennial) || decide (50 ≤ p.aresAnnualOpen) || decide (10 ≤ p.aresProtected)) &&
  p.notifiedDGDR && (p.trainedOrCommitted || decide (1 ≤ p.campaignsDone)) && p.underControl

/-- Areas are not added across types: 0,9 ha fruit + 0,4 ha annual + 0,09 ha protected fails. -/
theorem bio_no_aggregation :
    bioEligible ⟨90, 40, 9, true, true, 0, true⟩ = false := by decide

/-! ## Art. 19 -/

inductive CropCycle | annual | perennial deriving DecidableEq, Repr

def conversionYears : CropCycle → Nat
  | .annual => 2
  | .perennial => 3

/-- Source: Portaria 85/1998 [decreto] art. 19 n.ºs 2-3 (vigor 1900-01-01). Increase in milli-percent:
20 % in the first 2 (annual) / 3 (perennial) years of conversion; afterwards 20 % if the beneficiary
committed to process/market ≥ 70 % as biological and proves it that year. -/
def bioIncrease (c : CropCycle) (yearSinceConversion : Nat) (committed70 : Bool) (provenShare : Rate) : Rate :=
  if 1 ≤ yearSinceConversion ∧ yearSinceConversion ≤ conversionYears c then 20000
  else if conversionYears c < yearSinceConversion ∧ committed70 ∧ 70000 ≤ provenShare then 20000
  else 0

/-- Source: Portaria 85/1998 [decreto] art. 19 n.ºs 1-3 (vigor 1900-01-01). Aid with the increase applied
to the anexo I value `base` (parameter); ECUc × milli-percent. -/
def bioAidScaled (base : ECUc) (c : CropCycle) (y : Nat) (k : Bool) (s : Rate) : Int :=
  base * (100000 + bioIncrease c y k s)

theorem increase_at_most_20 (c : CropCycle) (y : Nat) (k : Bool) (s : Rate) :
    bioIncrease c y k s = 0 ∨ bioIncrease c y k s = 20000 := by
  unfold bioIncrease; split <;> (try split) <;> simp

/-! ## Art. 27 -/

/-- Source: Portaria 85/1998 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Abandoned forest surface: no forest
use, or none of the necessary interventions, during the last 10 years (`none` = never). -/
def abandoned (yearsSinceUse yearsSinceIntervention : Option Nat) : Bool :=
  let old : Option Nat → Bool := fun o => match o with | none => true | some n => decide (10 ≤ n)
  old yearsSinceUse || old yearsSinceIntervention

/-- Source: Portaria 85/1998 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Agricultural land inside a forest
patch: area ≤ 5 ha and at least 75 % of the perimeter bordering forest (metres). -/
def landInForestPatch (ares perimeter bordering : Nat) : Bool :=
  decide (ares ≤ 500) && decide (bordering ≤ perimeter) && decide (75 * perimeter ≤ 100 * bordering)

/-! ## Art. 31 -/

/-- Measures of art. 27 n.º 1. -/
inductive ForestMeasure | abandoned | abandonedComplementary | autochthonous | landInPatch
  deriving DecidableEq, Repr

inductive Cleaning | manual | mechanical | controlledFire deriving DecidableEq, Repr

/-- Source: Portaria 85/1998 [decreto] art. 31 n.º 4 a)-c) (vigor 1900-01-01). Admissible matos cleaning;
controlled fire only for the art. 27 n.º 1 a) measure. -/
def cleaningAllowed (m : ForestMeasure) : Cleaning → Bool
  | .manual | .mechanical => true
  | .controlledFire => m == .abandoned

structure Plan where
  /-- matos cleanings in the five-year period -/
  cleanings : List Cleaning
  diseasedTreesRemoved : Bool
  riparianVegetationKept : Bool
  siteKeptClean : Bool
  /-- n.º 5: matos incorporated in livestock bedding -/
  mattoInBedding : Bool

/-- Source: Portaria 85/1998 [decreto] art. 31 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Compliance of the
maintenance plan: ≥ 2 admissible matos cleanings in five years, operations b) c), clean surfaces, and for the
art. 27 n.º 1 b) measure with a livestock holding the matos go to the bedding. -/
def planCompliant (m : ForestMeasure) (hasLivestock : Bool) (p : Plan) : Bool :=
  decide (2 ≤ p.cleanings.length) && p.cleanings.all (cleaningAllowed m) &&
  p.diseasedTreesRemoved && p.riparianVegetationKept && p.siteKeptClean &&
  (!(m == .abandonedComplementary && hasLivestock) || p.mattoInBedding)

theorem fire_only_measure_a (m : ForestMeasure) :
    cleaningAllowed m .controlledFire = true ↔ m = .abandoned := by
  cases m <;> decide

/-! ## Art. 33 -/

/-- Source: Portaria 85/1998 [decreto] art. 33 a)-c) (vigor 1900-01-01). Group of beneficiaries: contiguous
surfaces managed autonomously until the candidature, joint management, no member above 75 % of the total,
art. 31 commitments. `holdings` are areas in ares. -/
def validGroup (holdings : List Nat) (contiguous autonomousBefore jointMgmt art31 : Bool) : Bool :=
  let total := holdings.foldl (· + ·) 0
  contiguous && autonomousBefore && jointMgmt && art31 &&
  holdings.all (fun h => decide (100 * h ≤ 75 * total))

theorem single_member_never_group (h : Nat) (hp : 0 < h) (c a j k : Bool) :
    validGroup [h] c a j k = false := by
  unfold validGroup
  simp only [List.foldl, List.all_cons, List.all_nil, Bool.and_true]
  have : decide (100 * h ≤ 75 * (0 + h)) = false := by simp; omega
  rw [this]; simp

/-! ## Art. 36 -/

/-- Source: Portaria 85/1998 [decreto] art. 36 a)-c) (vigor 1900-01-01). Commitments: no burning in
interdicted periods, cleared strip ≥ 3 m (cm), and for cereals at least one harrowing strictly after the
harvest and by 15 September of the year. -/
def art36Compliant (burnedInInterdiction : Bool) (stripCm : Nat) (cereal : Bool) (year : Nat)
    (harvest : Date) (harrowings : List Date) : Bool :=
  !burnedInInterdiction && decide (300 ≤ stripCm) &&
  (!cereal || harrowings.any (fun g => decide (harvest < g) && decide (g ≤ (⟨year, 9, 15⟩ : Date))))

/-- A cereal harvested after 15 September of the year can never meet 36 c) for that year. -/
theorem late_harvest_impossible (y : Nat) (h : Date) (hl : (⟨y, 9, 15⟩ : Date) ≤ h)
    (b : Bool) (s : Nat) (gs : List Date) :
    art36Compliant b s true y h gs = false := by
  unfold art36Compliant
  have : gs.any (fun g => decide (h < g) && decide (g ≤ (⟨y, 9, 15⟩ : Date))) = false := by
    rw [List.any_eq_false]
    intro g _
    simp only [Bool.and_eq_true, decide_eq_true_eq, not_and]
    intro h1 h2
    change Date.key _ ≤ Date.key _ at hl
    change Date.key _ < Date.key _ at h1
    change Date.key _ ≤ Date.key _ at h2
    omega
  simp [this]

/-! ## Art. 40 -/

/-- Source: Portaria 85/1998 [decreto] art. 40 n.º 2 (vigor 1900-01-01). IFADAP pays the year's aid by
15 October of that year. -/
def paidOnTime (year : Nat) (paid : Date) : Bool := decide (paid ≤ (⟨year, 10, 15⟩ : Date))

end Law.Acts.Portaria_85_1998.P007
