import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 50/2015 (PDR 2020, measure 7 "Agricultura e recursos naturais": agri-environmental actions):
# definitions, duration, eligibility, commitments, amounts and changes to the application

## Articles formalized
2 (definitions with numeric content: apiary span, guard dog, montado, traditional olive grove, retention period,
montanheira, permanent pasture, shrub-dominated pasture), 5 (five-year duration, extensions, start on 1 January),
9 and 11-12 (chapter II section I: temporary crops, direct seeding), 15 and 17 (grassing of permanent crops), 23 and 25 (efficient
water use), 30 and 32 (traditional permanent crops, olive reductions), 43 and 45 (lameiros / extensive
pastures), 46, 48, 49 and 51 (montado), 53, 55 and 57 (protection of the Iberian wolf), 62 (chapter VI
commitments), 68 and 70 (bees), 74 (changes to the application).

## Units and modelling choices
* Areas in ares (1 ha = 100 a), so 0,5 ha = 50, 2,5 ha = 250. Livestock in hundredths of a CN (0,2 CN = 20,
  0,75 CN = 75). A stocking limit of `L` hundredths of CN per hectare on `a` ares holds iff
  `100 * cn ≤ L * a` (`withinPerHa`), so nothing is rounded. Shares are compared by cross-multiplication.
* Money in cents (`Cents`). Amounts in annexes V, VIII, X and XI are not in the batch text: the tier table is a
  parameter (`Tier` list), and "aplicação sucessiva dos escalões de área" is `tiered`, returned in units of
  1/100 cent (cents per ha × ares).
* Percent bonuses and reductions are applied multiplicatively and returned scaled by 100 per factor, exact.
* Business days (11 n.ºs 4-5, 74 n.º 3) are counted with `Law.Prazos.addC` on a calendar `Cal`, start day
  excluded. The guard-dog periods of 55 n.º 2 ("30 dias", "5 dias") are read as calendar days (an obligation of
  the beneficiary, not a procedural period); this is a reading.
* Judgment-based facts (DRAP opinion, compaction, infestation, drought recognised by the authorities, annex
  densities, producer-organisation membership) are `Bool` inputs.
* 9 b) / 15 b): "no máximo, até ao limite de três anos anteriores" is read as an analysis dated on or after the
  same calendar day three years before the application and not after it.
* 57: "350 € para o mínimo de 5 CN, acrescendo, por cada CN, 70 €" is read as 70 € per CN above 5 (reading A,
  `apoio57`); counting every CN (reading B) gives the 700 € cap to everyone with a second dog, so the increment
  would be idle (`apoio57_readingB_flat`). Fractions of a CN do not count.
* 70 n.º 1: "num máximo de uma colónia por cada dois hectares" is read as limiting the paid hectares to two per
  colony (reading A, `apoio70`); the alternative reading (no more than one colony per two hectares) is
  `colonyDensityB`. 70 n.º 2: the 5 % bonus is read on top of the capped amount (max 3 150 €); capping after
  the bonus would give 3 000 € (`apoio70_cap_readings`).
* 25 n.ºs 3-4: for a cereal group the 5 % and 10 % bonuses are either cumulative (15 %, reading C, literal) or
  the 10 % replaces the 5 % (reading S). They differ only for a member in a cereal group
  (`apoio25_readings`). Not a finding: an ambiguity of drafting.
* 32 n.º 3: an olive grove with 80 % or more old trees is "olival tradicional" by 2 v) (no reduction); 70-80 %
  loses 10 %, 60-70 % loses 20 %, below 60 % is ineligible (`oliveReduction`).

## Findings
* 62 n.º 5 (wrong reference): «o nível de encabeçamento referido na alínea b) do número anterior
  passa para um mínimo de 0,1 CN/ha de superfície forrageira», but the previous number is n.º 4,
  whose alínea b) is the 10 % woody-vegetation limit. The only minimum stocking in art. 62 is in
  n.º 3 b) («com um encabeçamento mínimo de 0,2 CN por hectare de superfície forrageira»), and
  arts. 43 n.º 2, 48 n.º 2 and 55 n.º 3 have the same rule with the right reference. The target is
  clear, so in drought the minimum is 0,1 CN/ha (`minStock62Intended`, used by `pasture62Ok`).
  `minStock62_readings_differ_in_drought` and `minStock62_literal_drought_example` only illustrate
  what the reference would do if it were followed to n.º 4.
* 11 n.º 1 c): the stocking ceilings i) and ii) apply only to holdings «com dimensão superior a 3
  hectares de superfície agrícola», but art. 9 a) admits those with 3 ha exactly («Candidatem uma
  superfície mínima de três hectares de culturas temporárias, incluindo pousio»). A holding of
  exactly 3 ha of agricultural surface is eligible and has no stocking ceiling at all
  (`stocking11_gap`, `stocking11_uncapped_only_at_3ha`); arts. 17, 43 and 55 cover the lower band
  ("igual ou inferior") explicitly (`stocking17_total`).

## Notes (not findings)
* 11 n.º 1: in the DB text alínea d) is printed between c) and its sub-items i)-ii); read as c) i)-ii), d).
* 23 n.º 1 says "para além do disposto no artigo 5.º" where the parallel articles say "artigo 6.º"
  (conditionality). Art. 6 binds "os beneficiários" on its own terms, so nothing is lost.
* 2 x) defines one retention period (1 Jan-30 Apr) for bovines, ovines and caprines, while 11, 17, 43, 48, 55 and
  62 speak of "o período de retenção para cada espécie"; harmless.
* 5 n.º 3: commitments take effect from 1 January of the application year, i.e. possibly before the application.
* 23 n.º 2: no consequence is stated for non-irrigation in the first year.

## Left out
Purely qualitative definitions of art. 2 (a, c, d, f, i-k, m-n, q-r, t-u, w, cc-ll beyond what is used);
annex tables III, V, VII, VIII, X, XI (parameters); the content of the record-keeping obligations (23 e)-f), 68 c)-d));
the maximum number of colonies under DL 203/2005 (68 e), parameter); stubble rules 11 n.ºs 7-8 are encoded only as
the rice exception.
-/

namespace Law.Acts.Portaria_50_2015.P013

open Law Law.Prazos

/-- Stocking density check: `cn` hundredths of CN on `a` ares within `lim` hundredths of CN per hectare. -/
def withinPerHa (cn a lim : Nat) : Bool := decide (100 * cn ≤ lim * a)

/-- Stocking density floor: at least `lim` hundredths of CN per hectare. -/
def atLeastPerHa (cn a lim : Nat) : Bool := decide (100 * cn ≥ lim * a)

/-- `part` is at most `pct` % of `total`. -/
def pctLe (part total pct : Nat) : Bool := decide (100 * part ≤ pct * total)

/-- `part` is at least `pct` % of `total`. -/
def pctGe (part total pct : Nat) : Bool := decide (100 * part ≥ pct * total)

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 50/2015 [decreto] art. 2 e) (vigor 2016-12-29). Apiary: colonies of one beekeeper whose
first-to-last distance is at most 100 metres. -/
def isApiary (sameKeeper : Bool) (spanMetres : Nat) : Bool := sameKeeper && decide (spanMetres ≤ 100)

inductive Sex | male | female deriving DecidableEq, Repr

/-- Source: Portaria 50/2015 [decreto] art. 2 g) (vigor 2016-12-29). Herd guard dog: minimum weight 35 kg (male) /
30 kg (female) and minimum withers height 60 cm (male) / 57 cm (female). -/
def isGuardDog : Sex → Nat → Nat → Bool
  | .male, kg, cm => decide (kg ≥ 35 ∧ cm ≥ 60)
  | .female, kg, cm => decide (kg ≥ 30 ∧ cm ≥ 57)

/-- Source: Portaria 50/2015 [decreto] art. 2 s) (vigor 2016-12-29). Montado: cork oak, holm oak or Pyrenean oak
represent more than 75 % of the tree cover and the understorey feeds grazing ruminants or montanheira pigs. -/
def isMontado (quercusCover totalCover : Nat) (understoreyGrazed : Bool) : Bool :=
  decide (100 * quercusCover > 75 * totalCover) && understoreyGrazed

/-- Source: Portaria 50/2015 [decreto] art. 2 v) (vigor 2016-12-29). Traditional olive grove: at least 80 % of the
olive trees are 30 years old or more, and the annex VII densities are respected. -/
def isOlivalTradicional (oldTrees totalTrees : Nat) (annexVIIDensity : Bool) : Bool :=
  pctGe oldTrees totalTrees 80 && annexVIIDensity

/-- Source: Portaria 50/2015 [decreto] art. 2 x) (vigor 2016-12-29). Retention period: 1 January to 30 April of each
year (bovines, ovines and caprines); `m`, `d` are month and day. -/
def inRetention (m d : Nat) : Bool := decide (1 ≤ m ∧ m ≤ 4 ∧ 1 ≤ d)

/-- Source: Portaria 50/2015 [decreto] art. 2 z) (vigor 2016-12-29). Montanheira season: 15 November to 15 March
(across the turn of the year). -/
def inMontanheira (m d : Nat) : Bool :=
  decide ((m = 11 ∧ d ≥ 15) ∨ m = 12 ∨ m = 1 ∨ m = 2 ∨ (m = 3 ∧ d ≤ 15))

/-- Source: Portaria 50/2015 [decreto] art. 2 aa) (vigor 2016-12-29). Permanent pasture: grass or herbaceous forage
for five years or more and outside the rotation, or a shrub-covered surface. -/
def isPermanentPasture (yearsUnderGrass : Nat) (inRotation shrubCovered : Bool) : Bool :=
  (decide (yearsUnderGrass ≥ 5) && !inRotation) || shrubCovered

/-- Source: Portaria 50/2015 [decreto] art. 2 bb) (vigor 2016-12-29). Shrub-dominated permanent pasture: mostly
occupied by shrubs taller than 50 cm (`tallShrubArea` counts only those), and fit for grazing. -/
def isShrubPasture (tallShrubArea area : Nat) (grazeable : Bool) : Bool :=
  decide (2 * tallShrubArea > area) && grazeable

/-- The montanheira season and the retention period overlap (1 January to 15 March): pigs in montanheira graze
during the retention period of ruminants. -/
theorem retention_montanheira_overlap :
    (∀ d, 1 ≤ d → d ≤ 15 → inRetention 3 d = true ∧ inMontanheira 3 d = true) ∧
    inRetention 3 16 = true ∧ inMontanheira 3 16 = false := by
  refine ⟨fun d h1 h2 => ⟨?_, ?_⟩, by decide, by decide⟩
  · simp [inRetention]; omega
  · simp [inMontanheira]; omega

/-! ## Art. 5 — duration -/

/-- Source: Portaria 50/2015 [decreto] art. 5 n.º 2 (vigor 2022-01-01). Maximum extension in years: three for action
7.5 "Uso eficiente da água", two otherwise (on request and decision of the managing authority). -/
def maxExtension (action75 : Bool) : Nat := if action75 then 3 else 2

/-- Source: Portaria 50/2015 [decreto] art. 5 n.ºs 1-3 (vigor 2022-01-01). Last day of the commitment: five years
from 1 January of the application year, plus a granted extension (`none` if the extension exceeds the maximum or
was not both requested and decided). -/
def commitmentEnd (applicationYear : Nat) (action75 requested decided : Bool) (ext : Nat) : Option Date :=
  if ext = 0 then some ⟨applicationYear + 4, 12, 31⟩
  else if requested && decided && decide (ext ≤ maxExtension action75) then
    some ⟨applicationYear + 4 + ext, 12, 31⟩
  else none

/-- Source: Portaria 50/2015 [decreto] art. 5 n.º 3 (vigor 2022-01-01). Commitments take effect on 1 January of the
application year. -/
def commitmentStart (applicationYear : Nat) : Date := ⟨applicationYear, 1, 1⟩

/-- The longest possible commitment ends on 31 December of year +7 (action 7.5) or +6 (others). -/
theorem commitment_max (y : Nat) (a r d : Bool) (e : Nat) (t : Date) (h : commitmentEnd y a r d e = some t) :
    t.y ≤ y + 4 + maxExtension a := by
  unfold commitmentEnd at h
  split at h
  · cases h; simp
  · split at h
    · cases h; rename_i hc; simp at hc; simp; omega
    · cases h

/-! ## Arts. 9, 11, 12 — temporary crops, direct seeding -/

/-- Source: Portaria 50/2015 [decreto] art. 9 b) (vigor 1900-01-01). Soil analysis with organic matter dated within
the three years before the application. -/
def analysisRecent (analysis application : Date) (hasOrganicMatter : Bool) : Bool :=
  hasOrganicMatter && decide (analysis ≤ application) &&
    decide ((⟨application.y - 3, application.m, application.d⟩ : Date) ≤ analysis)

/-- Source: Portaria 50/2015 [decreto] art. 9 (vigor 1900-01-01). Eligibility: DL 159/2014 art. 13 criteria
(input), at least 3 ha of temporary crops (fallow included) applied for, and a recent soil analysis. -/
def eligible9 (dl159 : Bool) (tempCropAres : Nat) (analysis application : Date) (om : Bool) : Bool :=
  dl159 && decide (tempCropAres ≥ 300) && analysisRecent analysis application om

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 1 b) (vigor 2015-10-21). At least 25 % of the committed area sown
each year. -/
def sowing11Ok (sownAres committedAres : Nat) : Bool := pctGe sownAres committedAres 25

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 1 c) (vigor 2015-10-21). Stocking ceiling during the retention
period: 2 CN/ha of agricultural surface (mountain) or of forage surface (other zones), only for holdings of more
than 3 ha of agricultural surface; `true` = within the ceiling (or no ceiling applies). -/
def stocking11Ok (mountain : Bool) (agriAres forageAres cn : Nat) : Bool :=
  if agriAres > 300 then
    if mountain then withinPerHa cn agriAres 200 else withinPerHa cn forageAres 200
  else true

/-- Soil-conservation tillage techniques of art. 11 n.º 3. -/
inductive Technique
  | directSeeding | lineTillage
  | subsoiler      -- a) subsoiler, chisel or scarifier
  | minimumTillage -- b)
  | riceWheels     -- c)
  | alternative    -- d)
  deriving DecidableEq, Repr

inductive Crop
  | sunflower | horticultural | hortoIndustrial | cotton | beet | rice | other
  deriving DecidableEq, Repr

/-- Source: Portaria 50/2015 [decreto] art. 11 n.ºs 3 e 5 (vigor 2015-10-21). Whether a technique is admitted:
direct seeding / line tillage always; a) only in the first sowing year after the start and with compaction;
b) only for sunflower, horticultural, horto-industrial, cotton, beet; c) only for rice; d) only with a prior
favourable DRAP opinion. -/
def techniqueAllowed (t : Technique) (crop : Crop) (firstSowingYear compaction drapOpinion : Bool) : Bool :=
  match t with
  | .directSeeding | .lineTillage => true
  | .subsoiler => firstSowingYear && compaction
  | .minimumTillage => decide (crop ∈ [.sunflower, .horticultural, .hortoIndustrial, .cotton, .beet])
  | .riceWheels => decide (crop = .rice)
  | .alternative => drapOpinion

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 6 (vigor 2015-10-21). Use of exceptions a), b) or d) of n.º 3
forfeits the support of that commitment year. -/
def losesYear11 : Technique → Bool
  | .subsoiler | .minimumTillage | .alternative => true
  | _ => false

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 4 (vigor 2015-10-21). Use of exceptions a) or b) must be
communicated to IFAP within 15 business days after it starts (day numbers, `Date.toDays`). -/
def notice11Deadline (C : Cal) (startDay : Nat) : Nat := addC C.biz startDay 15

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 2 (vigor 2015-10-21). Soil analysis in the fourth commitment
year. -/
def soilAnalysisYear11 : Nat := 4

/-- Source: Portaria 50/2015 [decreto] art. 11 n.º 8 (vigor 2015-10-21). Rice stubble may be eliminated only
without inverting the soil; other stubble must be kept (n.º 7). -/
def stubbleOk (crop : Crop) (eliminated inversion : Bool) : Bool :=
  if crop = .rice then !(eliminated && inversion) else !eliminated

/-- The rice-wheel exception c) is the only exception of n.º 3 that does not forfeit the year. -/
theorem only_rice_keeps_support (t : Technique) :
    losesYear11 t = false ↔ t ∈ [.directSeeding, .lineTillage, .riceWheels] := by
  cases t <;> decide

/-- FINDING (art. 11 n.º 1 c) with art. 9 a)): a holding of exactly 3 ha of temporary crops and agricultural
surface is eligible and passes the stocking ceiling with any number of livestock. -/
theorem stocking11_gap (dl159 om mountain : Bool) (an ap : Date) (forage cn : Nat)
    (he : eligible9 dl159 300 an ap om = true) :
    eligible9 dl159 300 an ap om = true ∧ stocking11Ok mountain 300 forage cn = true := by
  exact ⟨he, by simp [stocking11Ok]⟩

/-- The uncapped case of 11 n.º 1 c) is reached by an eligible holding only at exactly 3 ha. -/
theorem stocking11_uncapped_only_at_3ha (dl159 om : Bool) (temp agri : Nat) (an ap : Date)
    (he : eligible9 dl159 temp an ap om = true) (hsub : temp ≤ agri) (hnc : ¬ agri > 300) : agri = 300 := by
  simp [eligible9] at he; omega

/-- Source: Portaria 50/2015 [decreto] art. 12 n.º 1 b) (vigor 2015-10-21). Optional commitment b): autumn-winter
cereals at most 50 % and dicotyledons at least 25 % of the committed area. -/
def optional12bOk (cerealAres dicotAres committedAres : Nat) : Bool :=
  pctLe cerealAres committedAres 50 && pctGe dicotAres committedAres 25

/-- Source: Portaria 50/2015 [decreto] art. 12 n.º 3 (vigor 2015-10-21). Once assumed, optional commitment b) must
be kept to the end: the yearly list of "assumed" flags never goes from `true` back to `false` (also used for
art. 49 n.º 2). -/
def stickyOk : List Bool → Bool
  | [] => true
  | true :: rest => rest.all id
  | false :: rest => stickyOk rest

/-! ## Arts. 15, 17 — grassing of permanent crops -/

/-- Source: Portaria 50/2015 [decreto] art. 15 (vigor 1900-01-01). Eligibility: DL 159/2014 criteria (input), at
least 0,5 ha of permanent crops to be grassed, and a recent soil analysis. -/
def eligible15 (dl159 : Bool) (permCropAres : Nat) (analysis application : Date) (om : Bool) : Bool :=
  dl159 && decide (permCropAres ≥ 50) && analysisRecent analysis application om

/-- Stocking ceiling with a lower band (arts. 17, 43, 55): 3 CN/ha of agricultural surface up to `band` ares; above,
2 CN/ha of agricultural surface (mountain) or of forage surface (other zones). -/
def stockingBand (band : Nat) (mountain : Bool) (agriAres forageAres cn : Nat) : Bool :=
  if agriAres ≤ band then withinPerHa cn agriAres 300
  else if mountain then withinPerHa cn agriAres 200 else withinPerHa cn forageAres 200

/-- Source: Portaria 50/2015 [decreto] art. 17 n.º 1 e) (vigor 2015-10-21). Stocking ceiling with the 2 ha band. -/
def stocking17Ok (mountain : Bool) (agri forage cn : Nat) : Bool := stockingBand 200 mountain agri forage cn

/-- Source: Portaria 50/2015 [decreto] art. 17 n.º 3 (vigor 2015-10-21). Tillage for planting permanent crops must
follow contour lines in parcels with IQFP above two (also 30 f), 62 n.º 2 c) and n.º 4 c)). -/
def contourOk (iqfp : Nat) (contour : Bool) : Bool := decide (iqfp ≤ 2) || contour

/-- Unlike art. 11, the art. 17 ceiling always bites: zero ha with livestock fails, and every size has a limit. -/
theorem stocking17_total (m : Bool) (agri forage cn : Nat) (h : stocking17Ok m agri forage cn = true) :
    100 * cn ≤ 300 * agri ∨ 100 * cn ≤ 200 * forage := by
  unfold stocking17Ok stockingBand withinPerHa at h
  split at h
  · left; simpa using h
  · split at h
    · left; simp at h; omega
    · right; simpa using h

/-! ## Arts. 23, 25 — efficient water use -/

/-- Source: Portaria 50/2015 [decreto] art. 23 n.º 1 d) (vigor 2015-10-21). Annual irrigation consumption shows a
saving of at least 7,5 % against the reference of the irrigation-allowance table (volumes in m³). -/
def waterSavingOk (referenceM3 consumedM3 : Nat) : Bool := decide (1000 * consumedM3 ≤ 925 * referenceM3)

/-- Source: Portaria 50/2015 [decreto] art. 23 n.º 1 b) (vigor 2015-10-21). Class A or B irrigator recognition is
required from the end of the first commitment year (`year` counts from 1; `endOfYear` marks the end). -/
def regantRequired (year : Nat) (endOfYear : Bool) : Bool := decide (year ≥ 2) || (year == 1 && endOfYear)

/-- Source: Portaria 50/2015 [decreto] art. 23 n.º 2 (vigor 2015-10-21). From the second year, not irrigating a
crop for a year forfeits the support for that area in that year, without breaking the commitment. -/
def losesArea23 (year : Nat) (irrigated : Bool) : Bool := decide (year ≥ 2) && !irrigated

/-- One tier of an annex table: width in ares and rate in cents per hectare. -/
structure Tier where
  width : Nat
  rate : Int

/-- Source: Portaria 50/2015 [decreto] art. 25 n.º 2 (vigor 2016-12-29). Successive application of the area tiers
(also arts. 32 n.º 2, 45 n.º 2, 51 n.º 2); area beyond the last tier is unpaid. Result in 1/100 cent. -/
def tiered : List Tier → Nat → Int
  | [], _ => 0
  | t :: ts, a => (min a t.width : Nat) * t.rate + tiered ts (a - t.width)

theorem tiered_mono (ts : List Tier) (hr : ∀ t ∈ ts, 0 ≤ t.rate) (a b : Nat) (hab : a ≤ b) :
    tiered ts a ≤ tiered ts b := by
  induction ts generalizing a b with
  | nil => simp [tiered]
  | cons t ts ih =>
    simp only [tiered]
    have h0 : 0 ≤ t.rate := hr t (by simp)
    have h1 : ((min a t.width : Nat) : Int) ≤ ((min b t.width : Nat) : Int) := by
      have : min a t.width ≤ min b t.width := by omega
      exact_mod_cast this
    have h2 := Int.mul_le_mul_of_nonneg_right h1 h0
    have h3 := ih (fun x hx => hr x (by simp [hx])) (a - t.width) (b - t.width) (by omega)
    omega

/-- Source: Portaria 50/2015 [decreto] art. 25 n.º 5 (vigor 2016-12-29). Producer-organisation bonus condition:
member, and the organisation recognised by the end of the application period (also 32 n.º 5, 45 n.º 4, 51 n.º 4,
70 n.º 3, with the sector condition as input). -/
def bonusEligible (member sectorOk : Bool) (recognised endOfApplication : Date) : Bool :=
  member && sectorOk && decide (recognised ≤ endOfApplication)

inductive Reading25 | cumulative | special deriving DecidableEq, Repr

/-- Source: Portaria 50/2015 [decreto] art. 25 n.ºs 3, 4 e 6 (vigor 2016-12-29). Bonus percentage: 5 % for a
member; for a group including cereals 10 % (cumulative reading: 5 + 10; special reading: 10 only). -/
def bonus25 (r : Reading25) (bonus cereal : Bool) : Nat :=
  if !bonus then 0
  else if cereal then (match r with | .cumulative => 15 | .special => 10)
  else 5

/-- Source: Portaria 50/2015 [decreto] art. 25 n.ºs 1, 3, 4 e 6 (vigor 2016-12-29). Amount of a crop group, scaled
by 10 000: annex V amount `base`, cut to 70 % when cumulated on the same area with 7.1 or 7.2, then the bonus. -/
def apoio25 (r : Reading25) (base : Int) (bonus cereal cumulated : Bool) : Int :=
  base * (if cumulated then 70 else 100) * (100 + bonus25 r bonus cereal)

theorem apoio25_readings (base : Int) (b c k : Bool) :
    (apoio25 .cumulative base b c k ≠ apoio25 .special base b c k) ↔ (b = true ∧ c = true ∧ base ≠ 0) := by
  cases b <;> cases c <;> cases k <;> simp [apoio25, bonus25] <;> omega

/-! ## Arts. 30, 32 — traditional permanent crops -/

/-- Source: Portaria 50/2015 [decreto] art. 30 c) (vigor 2015-10-21). Woody spontaneous vegetation taller than
50 cm may not exceed 10 % of the committed area (also 62 n.º 2 a), n.º 4 b)). -/
def shrubControlOk (tallShrubAres committedAres : Nat) : Bool := pctLe tallShrubAres committedAres 10

/-- Source: Portaria 50/2015 [decreto] art. 30 e) (vigor 2015-10-21). Soil cover required from 15 November to
1 March in subparcels with IQFP below three (also 62 n.º 4 d) without the IQFP condition). -/
def coverRequired30 (iqfp m d : Nat) : Bool :=
  decide (iqfp < 3) && decide ((m = 11 ∧ d ≥ 15) ∨ m = 12 ∨ m = 1 ∨ m = 2 ∨ (m = 3 ∧ d = 1))

/-- Source: Portaria 50/2015 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Reduction (percent) of the "olival
tradicional" support by the share of olive trees aged 30 or more: none from 80 %, 10 % in [70, 80), 20 % in
[60, 70), ineligible (`none`) below 60 %. -/
def oliveReduction (old total : Nat) : Option Nat :=
  if pctGe old total 80 then some 0
  else if pctGe old total 70 then some 10
  else if pctGe old total 60 then some 20
  else none

/-- Source: Portaria 50/2015 [decreto] art. 32 n.ºs 3-4 (vigor 1900-01-01). Olive-grove amount scaled by 10 000:
annex VIII tiered amount, reduced by the share of old trees, then the 5 % bonus. -/
def apoio32Olive (base : Int) (old total : Nat) (bonus : Bool) : Option Int :=
  (oliveReduction old total).map fun r => base * (100 - r : Nat) * (if bonus then 105 else 100)

/-- More old trees never means a larger reduction. -/
theorem oliveReduction_mono (o1 o2 t r1 r2 : Nat) (h : o1 ≤ o2)
    (h1 : oliveReduction o1 t = some r1) (h2 : oliveReduction o2 t = some r2) : r2 ≤ r1 := by
  unfold oliveReduction pctGe at *
  by_cases a1 : 100 * o1 ≥ 80 * t <;> by_cases b1 : 100 * o1 ≥ 70 * t <;> by_cases c1 : 100 * o1 ≥ 60 * t <;>
  by_cases a2 : 100 * o2 ≥ 80 * t <;> by_cases b2 : 100 * o2 ≥ 70 * t <;> by_cases c2 : 100 * o2 ≥ 60 * t <;>
  simp_all <;> omega

/-! ## Arts. 43, 45 — extensive pastures and lameiros -/

/-- Minimum own grazing stock per hectare of forage surface: 0,2 CN, or 0,1 CN in recognised extreme or severe
drought (arts. 43 n.º 2, 48 n.º 2, 55 n.º 3). -/
def minStock (drought : Bool) : Nat := if drought then 10 else 20

/-- Source: Portaria 50/2015 [decreto] art. 43 n.ºs 1 b), c) e 2 (vigor 2018-05-22). Stocking: own grazing stock at
least 0,2 CN/ha of forage surface (0,1 in drought), total within the 2 ha-band ceiling. -/
def stocking43Ok (drought mountain : Bool) (agri forage ownCn totalCn : Nat) : Bool :=
  atLeastPerHa ownCn forage (minStock drought) && stockingBand 200 mountain agri forage totalCn

/-- Source: Portaria 50/2015 [decreto] art. 43 n.º 1 d)-e) (vigor 2018-05-22). No tillage except for infestation
with a favourable DRAP opinion (on contour lines if IQFP > 2); no hay cuts in rain-fed lameiros except with a
favourable DRAP opinion. -/
def practices43Ok (tilled infestation drapTill : Bool) (iqfp : Nat) (contour hayCut rainFed drapHay : Bool) : Bool :=
  (!tilled || (infestation && drapTill && contourOk iqfp contour)) && (!(hayCut && rainFed) || drapHay)

/-- Source: Portaria 50/2015 [decreto] art. 45 n.ºs 3-4 (vigor 1900-01-01). 5 % bonus (scaled by 100) for members of
an organisation recognised for beef, sheep or goat meat by the end of the application period. -/
def apoio45 (base : Int) (member : Bool) (sector : String) (recognised endApp : Date) : Int :=
  base * (if bonusEligible member (decide (sector ∈ ["bovino", "ovino", "caprino"])) recognised endApp
    then 105 else 100)

/-! ## Arts. 46, 48, 49, 51 — montado -/

/-- Source: Portaria 50/2015 [decreto] art. 46 (vigor 2015-10-21). Eligibility: DL 159/2014 criteria (input), at
least 1 ha of montado, with either at least 40 cork oaks per hectare (cork montado) or a cover of at least 10 %
of holm / Pyrenean oak (holm or Pyrenean montado). -/
def eligible46 (dl159 : Bool) (ares corkOaks : Nat) (corkMontado : Bool) (coverPct : Nat) : Bool :=
  dl159 && decide (ares ≥ 100) &&
    (if corkMontado then decide (100 * corkOaks ≥ 40 * ares) else decide (coverPct ≥ 10))

/-- Source: Portaria 50/2015 [decreto] art. 49 n.º 1 a) (vigor 2015-10-21). Forage surface counted for 48 b)-c):
ungrazed montado subparcels (at most 20 % of the committed area, `none` above) are excluded. -/
def countedForage49 (forage ungrazed committed : Nat) : Option Nat :=
  if pctLe ungrazed committed 20 then some (forage - ungrazed) else none

/-- Source: Portaria 50/2015 [decreto] art. 48 n.ºs 1 b), c) e 2 (vigor 2018-05-22). Montado stocking: own stock at
least 0,2 CN/ha of forage surface (0,1 in drought); total at most 0,6 CN/ha, or 0,75 CN/ha when the herd includes
montanheira pigs. -/
def stocking48Ok (drought pigs : Bool) (forage ownCn totalCn : Nat) : Bool :=
  atLeastPerHa ownCn forage (minStock drought) && withinPerHa totalCn forage (if pigs then 75 else 60)

/-- Source: Portaria 50/2015 [decreto] art. 51 n.ºs 3-4 (vigor 1900-01-01). 5 % bonus (scaled by 100) for members of
an organisation recognised for beef, sheep, goat or pig meat by the end of the application period. -/
def apoio51 (base : Int) (member : Bool) (sector : String) (recognised endApp : Date) : Int :=
  base * (if bonusEligible member (decide (sector ∈ ["bovino", "ovino", "caprino", "suino"])) recognised endApp
    then 105 else 100)

/-- Art. 48 floor and ceiling are always compatible: some stock satisfies both on any forage area. -/
theorem stocking48_feasible (dr p : Bool) (forage : Nat) :
    stocking48Ok dr p forage (forage / 5 + 1) (forage / 5 + 1) = true ∨ forage < 100 := by
  by_cases h : forage < 100
  · right; exact h
  · left
    simp only [stocking48Ok, atLeastPerHa, withinPerHa, minStock, Bool.and_eq_true, decide_eq_true_eq]
    cases dr <;> cases p <;> simp <;> omega

/-! ## Arts. 53, 55, 57 — Iberian wolf -/

/-- Source: Portaria 50/2015 [decreto] art. 53 (vigor 2015-10-21). Eligibility: DL 159/2014 criteria (input), at
least 2,50 ha of permanent pasture in the area, at least 5 CN of own bovines/ovines/caprines in the retention
period in holdings of the area, and a guard-dog declaration. -/
def eligible53 (dl159 : Bool) (pastureAres ownCn : Nat) (herdInArea dogDeclaration : Bool) : Bool :=
  dl159 && decide (pastureAres ≥ 250) && decide (ownCn ≥ 500) && herdInArea && dogDeclaration

/-- Source: Portaria 50/2015 [decreto] art. 55 n.ºs 1 b), c) e 3 (vigor 2018-05-22). Stocking: own stock at least
0,2 CN/ha of forage surface (0,1 in drought), total within the ceiling with the 2,5 ha band. -/
def stocking55Ok (drought mountain : Bool) (agri forage ownCn totalCn : Nat) : Bool :=
  atLeastPerHa ownCn forage (minStock drought) && stockingBand 250 mountain agri forage totalCn

/-- Source: Portaria 50/2015 [decreto] art. 55 n.º 2 (vigor 2018-05-22). After the guard dog dies: replace it within
30 days of death and inform IFAP within 5 days after the replacement (calendar days, reading). -/
def dogReplacementOk (death replacement informed : Date) : Bool :=
  decide (replacement ≤ death.addDays 30) && decide (informed ≤ replacement.addDays 5)

/-- Source: Portaria 50/2015 [decreto] art. 57 (vigor 1900-01-01). Wolf-protection amount in cents (reading A):
350 € for the minimum of 5 CN, plus 70 € per whole CN above 5 if there is a second guard dog, capped at 700 €. -/
def apoio57 (cn : Nat) (secondDog : Bool) : Cents :=
  ((if cn < 500 then 0
    else if secondDog then min 70000 (35000 + 7000 * ((cn - 500) / 100)) else 35000 : Nat) : Int)

/-- Reading B of art. 57 (70 € for every CN, on top of 350 €): flat. -/
def apoio57B (cn : Nat) (secondDog : Bool) : Cents :=
  ((if cn < 500 then 0
    else if secondDog then min 70000 (35000 + 7000 * (cn / 100)) else 35000 : Nat) : Int)

/-- Under reading A the 700 € cap is reached exactly at 10 CN, and the amount is 70 € per whole CN in between. -/
theorem apoio57_cap (cn : Nat) (h5 : 500 ≤ cn) :
    (cn < 1000 → apoio57 cn true = ((7000 * (cn / 100) : Nat) : Int)) ∧ (1000 ≤ cn → apoio57 cn true = 70000) := by
  constructor
  · intro h; simp only [apoio57, if_neg (show ¬ cn < 500 by omega), if_true]; congr 1; omega
  · intro h; simp only [apoio57, if_neg (show ¬ cn < 500 by omega), if_true]
    have : min 70000 (35000 + 7000 * ((cn - 500) / 100)) = 70000 := by omega
    rw [this]; rfl

/-- Under reading B every eligible beneficiary with a second dog gets the cap: the increment is idle. -/
theorem apoio57_readingB_flat (cn : Nat) (h5 : 500 ≤ cn) : apoio57B cn true = 70000 := by
  simp only [apoio57B, if_neg (show ¬ cn < 500 by omega), if_true]
  have : min 70000 (35000 + 7000 * (cn / 100)) = 70000 := by omega
  rw [this]; rfl

/-! ## Art. 62 — chapter VI commitments -/

/-- Source: Portaria 50/2015 [decreto] art. 62 n.º 2 b) (vigor 2022-01-01). Fallow subparcels above 1 ha: a strip of
at least 3 m along the boundary cleared each year before 1 July. -/
def fallowStripOk (fallowAres stripMetres : Nat) (clearedBefore : Date) (year : Nat) : Bool :=
  decide (fallowAres ≤ 100) || (decide (stripMetres ≥ 3) && decide (clearedBefore < ⟨year, 7, 1⟩))

/-- Source: Portaria 50/2015 [decreto] art. 62 n.ºs 3 b) e 5 (vigor 2022-01-01). Illustration of the
wrong reference: minimum own stock (hundredths of CN per ha of forage surface) on shrub-dominated
pastures if "a alínea b) do número anterior" were followed to n.º 4 b), a woody-vegetation limit;
the 0,2 CN floor of n.º 3 b) would then not be relaxed. -/
def minStock62Literal (_drought : Bool) : Nat := 20

/-- The rule meant by art. 62 n.º 5 (same as arts. 43, 48, 55): 0,1 CN per ha in drought. -/
def minStock62Intended (drought : Bool) : Nat := minStock drought

/-- Source: Portaria 50/2015 [decreto] art. 62 n.ºs 3 e 5 (vigor 2022-01-01). Shrub-dominated
permanent pasture: no tillage and own grazing stock at least 0,2 CN per ha of forage surface, or
0,1 CN in drought (n.º 5 read as pointing to n.º 3 b), `minStock62Intended`). -/
def pasture62Ok (drought tilled : Bool) (forage ownCn : Nat) : Bool :=
  !tilled && atLeastPerHa ownCn forage (minStock62Intended drought)

/-- Illustration of the wrong reference of art. 62 n.º 5: followed to n.º 4, drought would give no
relief; the rule meant does give it. -/
theorem minStock62_readings_differ_in_drought :
    minStock62Literal true = minStock62Literal false ∧ minStock62Intended true < minStock62Intended false := by
  decide

/-- Illustration of the wrong reference of art. 62 n.º 5: on 10 ha of forage surface in drought, 1,5
CN of own stock is enough, and would be too little if the reference were followed to n.º 4. -/
theorem minStock62_literal_drought_example :
    pasture62Ok true false 1000 150 = true ∧
      atLeastPerHa 150 1000 (minStock62Literal true) = false := by
  decide

/-! ## Arts. 68, 70 — bees -/

/-- Source: Portaria 50/2015 [decreto] art. 68 b), f), g) (vigor 2015-10-21). Beekeeping commitments: at least 50
colonies in the committed subparcels, colonies on the committed surface at least nine months a year, and more
than 1000 m between apiaries (minimum pairwise distance). -/
def bees68Ok (colonies monthsOnSite minDistanceM : Nat) (maxColoniesDL203 : Bool) : Bool :=
  decide (colonies ≥ 50) && decide (monthsOnSite ≥ 9) && decide (minDistanceM > 1000) && maxColoniesDL203

/-- Source: Portaria 50/2015 [decreto] art. 70 n.ºs 1-2 (vigor 1900-01-01). Bee amount scaled by 100 (reading A):
10 € per committed hectare, paid hectares at most two per colony, capped at 3 000 €, then the 5 % honey-sector
bonus. Area in ares, so 10 € per ha = 10 cents per are. -/
def apoio70 (ares colonies : Nat) (bonus : Bool) : Int :=
  (min 300000 (10 * (min ares (200 * colonies) : Nat)) : Int) * (if bonus then 105 else 100)

/-- Alternative reading of 70 n.º 1: at most one colony per two hectares (a colony-density ceiling). -/
def colonyDensityB (ares colonies : Nat) : Bool := decide (200 * colonies ≤ ares)

/-- Capping before or after the bonus: 3 150 € vs 3 000 € for 300 ha and 150 colonies or more. -/
theorem apoio70_cap_readings :
    apoio70 30000 150 true = 315000 * 100 ∧
    min (300000 * 100) ((10 * 30000 : Nat) * 105 : Int) = 300000 * 100 := by decide

/-- Under reading A the minimum 50 colonies of art. 68 b) already support 100 ha (1 000 €); under reading B they
require at least 100 ha. -/
theorem apoio70_min_colonies (ares : Nat) (h : ares ≥ 10000) :
    apoio70 ares 50 false = 100000 * 100 ∧ colonyDensityB ares 50 = true := by
  constructor
  · simp only [apoio70]; rw [show min ares (200 * 50) = 10000 by omega]; decide
  · simp [colonyDensityB]; omega

/-! ## Art. 74 — changes to the application -/

/-- Grounds of art. 74 n.º 3. -/
inductive Ground74
  | consolidation (foreseeable : Bool) -- a) emparcelamento / expropriation
  | catastrophe (significantPart : Bool) -- b)
  | phytosanitary -- c)
  | livestockBuildings (imputable : Bool) -- d)
  | epizootic (negligence : Bool) -- e)
  | herdCircumstances (dogKept : Bool) -- f)

/-- Source: Portaria 50/2015 [decreto] art. 74 n.º 3 (vigor 2018-05-22). Whether a ground admits the change:
a) expropriation not foreseeable when committing; b) affecting a significant part; d) not imputable; e) not from
negligence; f) with the guard-dog commitment of 55 n.º 1 d) kept. -/
def groundOk : Ground74 → Bool
  | .consolidation f => !f
  | .catastrophe s => s
  | .phytosanitary => true
  | .livestockBuildings i => !i
  | .epizootic n => !n
  | .herdCircumstances k => k

/-- Source: Portaria 50/2015 [decreto] art. 74 n.º 3 (vigor 2018-05-22). The change, without refund of the support
already received, is admitted if filed within 15 business days after the occurrence on an admitted ground. -/
def change74Ok (C : Cal) (g : Ground74) (occurrence filed : Nat) : Bool :=
  groundOk g && decide (filed ≤ addC C.biz occurrence 15)

/-- Source: Portaria 50/2015 [decreto] art. 74 n.ºs 1-2 (vigor 2018-05-22). Area increase at the annual payment
request: only for area that at application time was under land consolidation (Lei 111/2015) or hydro-agricultural
works, proved by DGADR. -/
def areaIncrease74Ok (blockedAtApplication dgadrProof : Bool) : Bool := blockedAtApplication && dgadrProof

/-- The 15 business days of 74 n.º 3 always span at least 15 and at most 15 × 65 calendar days. -/
theorem change74_window (C : Cal) (occ : Nat) :
    occ + 15 ≤ addC C.biz occ 15 ∧ addC C.biz occ 15 ≤ occ + 15 * (W + 1) :=
  ⟨addC_ge _ _ _, addC_le _ _ _⟩

end Law.Acts.Portaria_50_2015.P013
