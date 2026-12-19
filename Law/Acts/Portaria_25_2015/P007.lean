import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 25/2015 — agri-environmental aid: organic farming and integrated production (batch 007)

Articles formalized (all `[decreto]`): 3 (definitions with a decidable content), 5 (duration of
commitments), 11 (organic-farming commitments), 12 (integrated-production eligibility), 14
(integrated-production commitments), 16 (minimum stocking for forage area, successive area tiers),
17 (increases / majorações), 21 (change of the application), 22 (extinction of commitments),
24 (reductions and exclusions), 25 (transition), 26 (2015/2017 derogations).

Units and modelling choices:
* Areas are in square metres (`Nat`): 0,5 ha = 5 000 m², 2 ha = 20 000 m².
* Livestock is in hundredths of a CN (`centiCN`); stocking limits in centi-CN per ha. A herd `h` on
  area `a` respects a ceiling `L` CN/ha iff `h * 10000 ≤ L * a`.
* Money in `Cents`; percentage increases computed exactly in `scaled` units (10⁻⁵ cent); the
  statute gives no rounding rule.
* Business-day periods (arts. 21 n.º 3, 22 n.º 3) use `Law.Prazos.addC` over the national calendar.
* "No prazo de um ano após o início do compromisso" (arts. 11 n.º 4, 14 n.º 5): the commitment starts
  on 1 January of the application year (art. 5 n.º 4), and the year is taken to end on 1 January of
  the following year (corresponding day).
* Judgment calls (significant part of the farm, force majeure not listed, IFAP accepting a late
  communication, foreseeability of expropriation) are `Bool` inputs.
* The amounts per ha (annexes II–IV) are not in this batch: art. 16 n.º 6 is formalized as a generic
  successive-tier computation over a tier list given as a parameter.

Readings and notes (no findings):
* Art. 17 n.ºs 3–4: whether the 10 % for the cereal group replaces or adds to the general 5 % is not
  said. Both readings are encoded (`groupIncreaseReplace`, `groupIncreaseCumulative`); they differ
  for every positive amount (`group_readings_differ`).
* Art. 17 n.º 6 is read as a cap on the amount of the increases per hectare. Under that reading the
  250 € floor of n.º 1 cannot be honoured on permanent pasture below 5 556 m², or on temporary crops
  below 4 167 m² (`floor_exceeds_cap_pasture`, `floor_exceeds_cap_temporary`). n.º 6 governs
  ("não pode ultrapassar" applies to "a aplicação das majorações previstas nos números
  anteriores"), so this is an interaction, not a contradiction.
* Art. 11 n.º 2 / art. 14 n.º 2: the stocking ceiling has a cliff at 2 ha (`stocking_cliff_2ha`): a
  2 ha farm may graze 6 CN, a mountain farm one m² larger only about 4 CN.
* Art. 16 n.º 4 counts only the beneficiary's own animals ("do próprio"), while arts. 11/14 n.º 2
  count own or third-party animals. The two windows are compatible on forage area of 100 m² or more
  (`min_le_max_forage`).
* Art. 24 n.º 3 says loss of membership returns "a majoração prevista no artigo 17.º"; read
  literally this is every art. 17 increase, but only n.ºs 3–4 depend on membership. Encoded as the
  membership-based increases with the literal reading kept as an alternative.
* Art. 24 n.º 5: the separate diploma was due 45 days after publication (2015-02-09); computed as a
  continuous period (`diplomaDeadline`).
* Art. 3: only definitions with a decidable criterion are encoded (retention period, permanent crops,
  permanent pasture, agricultural / forage surface). The rest are references to other acts.

Left out: art. 24 n.º 4 (reductions under condicionality law not in this batch), art. 16 n.ºs 1–3
(pointers to annexes II–IV).
-/

namespace Law.Acts.Portaria_25_2015.P007

open Law

/-! ## Art. 3 — definitions -/

inductive Species | bovine | ovine | caprine | other
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 3 p) (vigor 2018-02-13). Retention period: 1 January to
30 April of each year, for bovines, ovines and caprines only. -/
def inRetentionPeriod (s : Species) (t : Date) : Bool :=
  s != .other && decide (Date.key ⟨t.y, 1, 1⟩ ≤ t.key) && decide (t.key ≤ Date.key ⟨t.y, 4, 30⟩)

inductive LandUse | arable | permanentPasture | permanentCrop | other
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 3 f) (vigor 2018-02-13). Permanent crop: non-rotating,
not meadow/pasture, occupying the land five or more years and giving several harvests. -/
def isPermanentCrop (rotating isPasture : Bool) (years : Nat) (severalHarvests : Bool) : Bool :=
  !rotating && !isPasture && decide (5 ≤ years) && severalHarvests

/-- Source: Portaria 25/2015 [decreto] art. 3 q) (vigor 2018-02-13). Permanent meadow/pasture:
herbaceous forage for five years or more outside the rotation, or shrub-covered land. -/
def isPermanentPasture (herbaceousForage inRotation shrubCover : Bool) (years : Nat) : Bool :=
  (herbaceousForage && decide (5 ≤ years) && !inRotation) || shrubCover

/-- Source: Portaria 25/2015 [decreto] art. 3 t) (vigor 2018-02-13). Agricultural surface: arable
land, permanent meadow/pasture or permanent crops. -/
def isAgriculturalSurface : LandUse → Bool
  | .arable | .permanentPasture | .permanentCrop => true
  | .other => false

/-- Source: Portaria 25/2015 [decreto] art. 3 v) (vigor 2018-02-13). Eligible forage surface:
temporary forage crops, permanent pasture without predominant shrubs, grazed cork-oak undercover,
and, in organic farming, local-practice permanent pasture. -/
def isEligibleForage (temporaryForage permPasture shrubPredominant grazedCorkUndercover
    organic localPracticePasture : Bool) : Bool :=
  temporaryForage || (permPasture && !shrubPredominant) || grazedCorkUndercover ||
    (organic && localPracticePasture)

/-! ## Art. 5 — duration -/

/-- Source: Portaria 25/2015 [decreto] art. 5 n.º 1 (vigor 2022-01-01). Five-year commitment,
extendable (n.º 2) by up to three years on request and decision of the managing authority. -/
def commitmentYears (extension : Nat) (requested authorised : Bool) : Option Nat :=
  if extension = 0 then some 5
  else if requested && authorised && extension ≤ 3 then some (5 + extension) else none

/-- Source: Portaria 25/2015 [decreto] art. 5 n.º 4 (vigor 2022-01-01). Effects start on 1 January
of the application year; each year runs to 31 December. Returns (start, end) of the commitment. -/
def commitmentSpan (appYear years : Nat) : Date × Date :=
  (⟨appYear, 1, 1⟩, ⟨appYear + years - 1, 12, 31⟩)

/-- Source: Portaria 25/2015 [decreto] art. 5 n.º 3 (vigor 2022-01-01). Conversion lasts at most
three years, then organic farming until the end. Returns the organic-phase years if valid. -/
def organicPhaseYears (total conversion : Nat) : Option Nat :=
  if conversion ≤ 3 ∧ conversion ≤ total then some (total - conversion) else none

theorem organic_phase_at_least_two (ext c : Nat) (n : Nat) (hc : c ≤ 3)
    (h : commitmentYears ext true true = some n) : organicPhaseYears n c = some (n - c) ∧ 2 ≤ n - c := by
  unfold commitmentYears at h
  split at h
  · cases h; unfold organicPhaseYears; simp; omega
  · split at h
    · cases h; unfold organicPhaseYears; simp; omega
    · cases h

theorem commitment_at_most_eight (ext : Nat) (r a : Bool) (n : Nat)
    (h : commitmentYears ext r a = some n) : 5 ≤ n ∧ n ≤ 8 := by
  unfold commitmentYears at h
  split at h
  · cases h; omega
  · split at h
    · cases h; rename_i h2; simp at h2; omega
    · cases h

/-! ## Arts. 11 and 14 — stocking ceilings, plant densities, training -/

/-- Source: Portaria 25/2015 [decreto] art. 11 n.º 2 (vigor 2022-01-01). Stocking ceiling for
organic farming.
Source: Portaria 25/2015 [decreto] art. 14 n.º 2 (vigor 2015-10-21). Identical ceiling for
integrated production. Herd in centi-CN (own or third-party, grazing, during the retention period);
≤ 2 ha: 3 CN/ha of agricultural area; > 2 ha mountain: 2 CN/ha of agricultural area; > 2 ha
elsewhere: 2 CN/ha of forage area. -/
def stockingOk (herd agriArea forageArea : Nat) (mountain : Bool) : Bool :=
  if agriArea ≤ 20000 then decide (herd * 10000 ≤ 300 * agriArea)
  else if mountain then decide (herd * 10000 ≤ 200 * agriArea)
  else decide (herd * 10000 ≤ 200 * forageArea)

/-- At exactly 2 ha a 6 CN herd is allowed; one m² more (mountain) and it is not. -/
theorem stocking_cliff_2ha :
    stockingOk 600 20000 20000 true = true ∧ stockingOk 600 20001 20001 true = false ∧
    stockingOk 401 20001 20001 true = false := by decide

/-- Permanent-crop groups of arts. 11 n.º 3 / 14 n.º 3. -/
inductive Crop | pome_citrus_stone | smallFruit | actinidia | otherFresh | nuts_olive | vine
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 11 n.º 3 (vigor 2022-01-01). Minimum plants per ha.
Source: Portaria 25/2015 [decreto] art. 14 n.º 3 (vigor 2015-10-21). Same table. Cherry falls in
"outros frutos frescos" (80) and elderberry likewise; vine 2 000, or 1 000 in pergola or in the
Região Demarcada dos Vinhos Verdes. -/
def minDensity (c : Crop) (pergolaOrVinhoVerde : Bool) : Nat :=
  match c with
  | .pome_citrus_stone => 200
  | .smallFruit => 1000
  | .actinidia => 400
  | .otherFresh => 80
  | .nuts_olive => 60
  | .vine => if pergolaOrVinhoVerde then 1000 else 2000

/-- Source: Portaria 25/2015 [decreto] art. 11 n.º 3 (vigor 2022-01-01). Density check per
subparcel (plants on `area` m²). -/
def densityOk (c : Crop) (pv : Bool) (plants area : Nat) : Bool :=
  decide (minDensity c pv * area ≤ plants * 10000)

/-- Source: Portaria 25/2015 [decreto] art. 11 n.º 4 (vigor 2022-01-01). Training for the
conversion commitment: within one year of its start, unless completed before the application.
Source: Portaria 25/2015 [decreto] art. 11 n.º 5 (vigor 2022-01-01). Commitments started in 2021:
until the 2022 PU submission date (`pu2022`).
Source: Portaria 25/2015 [decreto] art. 26 n.º 2 (vigor 2017-01-01). Commitments started in 2015:
until 30 April 2017. -/
def organicTrainingDeadline (startYear : Nat) (pu2022 : Date) : Date :=
  if startYear = 2015 then ⟨2017, 4, 30⟩
  else if startYear = 2021 then pu2022
  else ⟨startYear + 1, 1, 1⟩

def organicTrainingOk (startYear : Nat) (pu2022 applicationDate : Date)
    (completed : Option Date) : Bool :=
  match completed with
  | none => false
  | some d => decide (d < applicationDate) || decide (d ≤ organicTrainingDeadline startYear pu2022)

/-- Source: Portaria 25/2015 [decreto] art. 14 n.º 5 (vigor 2015-10-21). Training for integrated
production: within one year of the start, unless completed before the application; for 2015
commitments extended to 30 April 2017 by art. 26 n.º 2. (Art. 11 n.º 5's 2021 derogation is not
extended to integrated production.) -/
def ipTrainingDeadline (startYear : Nat) : Date :=
  if startYear = 2015 then ⟨2017, 4, 30⟩ else ⟨startYear + 1, 1, 1⟩

/-- The 2015 derogation is a real extension over the ordinary one-year deadline. -/
theorem derogation_2015_extends : Date.key ⟨2016, 1, 1⟩ < (ipTrainingDeadline 2015).key := by decide

/-- Source: Portaria 25/2015 [decreto] art. 14 n.º 4 (vigor 2015-10-21). Extra conditions for
irrigated permanent crops other than vine: soil analysis (with organic matter) in the fourth
commitment year, inter-row cover kept, minimum tillage in the inter-row, cutting without burying or
herbicides. -/
def ipIrrigatedOk (irrigatedPermanentNonVine : Bool) (startYear : Nat) (analysisYear : Option Nat)
    (coverKept minTillage cutNoHerbicide : Bool) : Bool :=
  !irrigatedPermanentNonVine ||
    (analysisYear == some (startYear + 3) && coverKept && minTillage && cutNoHerbicide)

/-- Source: Portaria 25/2015 [decreto] art. 14 n.º 6 (vigor 2015-10-21). On reference parcels with
IQFP above two, tillage to install permanent crops must follow contour lines. -/
def contourOk (iqfp : Nat) (installingPermanent followsContour : Bool) : Bool :=
  !(decide (2 < iqfp) && installingPermanent) || followsContour

/-! ## Art. 12 — eligibility for integrated production -/

/-- Source: Portaria 25/2015 [decreto] art. 12 (vigor 2018-05-22). Eligibility: a person of art. 7
n.º 2, ≥ 0,5 ha eligible agricultural area, under a recognised control body, and, for irrigated
permanent crops other than vine, a soil analysis (with organic matter) not older than three years
before the application date. -/
def ipEligible (art7n2 : Bool) (area : Nat) (underControl : Bool) (irrigatedPermanentNonVine : Bool)
    (application : Date) (analysis : Option Date) (hasOrganicMatter : Bool) : Bool :=
  art7n2 && decide (5000 ≤ area) && underControl &&
    (!irrigatedPermanentNonVine ||
      match analysis with
      | none => false
      | some d => hasOrganicMatter &&
          decide (Date.key ⟨application.y - 3, application.m, application.d⟩ ≤ d.key) &&
          decide (d.key ≤ application.key))

/-! ## Art. 16 — forage minimum stocking and successive tiers -/

/-- Source: Portaria 25/2015 [decreto] art. 16 n.º 4 (vigor 2018-06-01). Forage area counts only if
own grazing bovines/ovines/caprines reach 0,2 CN/ha of forage area in the retention period;
n.º 7: 0,1 CN/ha under recognised extreme or severe drought; n.º 5: force majeure of art. 22 n.º 2
g), h), i) keeps the full forage payment. -/
def forageCounts (ownHerd forageArea : Nat) (drought forceMajeureGHI : Bool) : Bool :=
  forceMajeureGHI ||
    decide ((if drought then 10 else 20) * forageArea ≤ ownHerd * 10000)

/-- The minimum (art. 16) never exceeds the ceiling (arts. 11/14) on forage area, so the two
windows overlap for every farm whose ceiling is measured on forage area. -/
theorem min_le_max_forage (forage : Nat) (hf : 100 ≤ forage) :
    ∃ herd, forageCounts herd forage false false = true ∧
      stockingOk herd 20001 forage false = true := by
  refine ⟨forage * 20 / 10000 + 1, ?_, ?_⟩ <;> simp [forageCounts, stockingOk] <;> omega

/-- Source: Portaria 25/2015 [decreto] art. 16 n.º 6 (vigor 2018-06-01). Total aid by successive
application of the area tiers: each tier is (width m², rate cents/ha); result in cents × 10⁻⁴. -/
def tiered : List (Nat × Int) → Nat → Int
  | [], _ => 0
  | (w, r) :: ts, a => (Nat.min a w : Int) * r + tiered ts (a - w)

/-- With non-negative rates, more area never yields less aid. -/
theorem tiered_mono (ts : List (Nat × Int)) (hr : ∀ p ∈ ts, 0 ≤ p.2) :
    ∀ a b, a ≤ b → tiered ts a ≤ tiered ts b := by
  induction ts with
  | nil => intro a b _; simp [tiered]
  | cons p ts ih =>
    intro a b hab
    obtain ⟨w, r⟩ := p
    have hr0 : 0 ≤ r := hr (w, r) (by simp)
    have ih' := ih (fun q hq => hr q (by simp [hq])) (a - w) (b - w) (by omega)
    simp only [tiered]
    have hm : ((Nat.min a w : Nat) : Int) ≤ ((Nat.min b w : Nat) : Int) := by
      simp only [Nat.min_def]; split <;> split <;> omega
    have := Int.mul_le_mul_of_nonneg_right hm hr0
    omega

/-! ## Art. 17 — increases -/

/-- Source: Portaria 25/2015 [decreto] art. 17 n.º 1 (vigor 2017-01-01). 15 % increase for
technical assistance, between 250 € and 1 750 €; n.º 2: under cumulation of aids the floor does not
apply, the ceiling does. In `scaled` units (10⁻⁵ cent). -/
def techIncrease (total : Cents) (assisted cumulation : Bool) : Int :=
  if !assisted then 0 else
  let raw := scaled total 15000
  let lo : Int := if cumulation then 0 else 25000 * 100000
  let hi : Int := 175000 * 100000
  max lo (min raw hi)

/-- Source: Portaria 25/2015 [decreto] art. 17 n.º 3 (vigor 2017-01-01). 5 % per crop group for
members of a recognised producer group; n.º 4: 10 % for the group including cereals; n.º 5:
recognition must exist at the end of the application period. Reading: 10 % replaces 5 %. -/
def groupIncreaseReplace (groupTotal : Cents) (member : Bool) (recognised periodEnd : Date)
    (cereals : Bool) : Int :=
  if member && decide (recognised ≤ periodEnd) then
    scaled groupTotal (if cereals then 10000 else 5000) else 0

/-- Source: Portaria 25/2015 [decreto] art. 17 n.º 4 (vigor 2017-01-01). Alternative reading:
the cereal 10 % adds to the general 5 % of n.º 3. -/
def groupIncreaseCumulative (groupTotal : Cents) (member : Bool) (recognised periodEnd : Date)
    (cereals : Bool) : Int :=
  if member && decide (recognised ≤ periodEnd) then
    scaled groupTotal (if cereals then 15000 else 5000) else 0

theorem group_readings_differ (t : Cents) (ht : 0 < t) (r e : Date) (h : r ≤ e) :
    groupIncreaseReplace t true r e true ≠ groupIncreaseCumulative t true r e true := by
  have : decide (r ≤ e) = true := decide_eq_true h
  simp only [groupIncreaseReplace, groupIncreaseCumulative, this, scaled, Bool.true_and, if_true]
  unfold Cents at ht
  omega

inductive CropClass | permanent | temporary | pasture
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 17 n.º 6 (vigor 2017-01-01). Cap on the increases:
900 €/ha permanent crops, 600 €/ha temporary crops/rice/horticulture, 450 €/ha permanent pasture.
Returns the cap for `area` m² in `scaled` units (10⁻⁵ cent). -/
def increaseCap (c : CropClass) (area : Nat) : Int :=
  let perHa : Int := match c with | .permanent => 90000 | .temporary => 60000 | .pasture => 45000
  perHa * area * 10

/-- Total increases after the cap of n.º 6. -/
def cappedIncreases (c : CropClass) (area : Nat) (increases : Int) : Int :=
  min increases (increaseCap c area)

theorem floor_exceeds_cap_pasture (a : Nat) (ha : a ≤ 5555) :
    increaseCap .pasture a < 25000 * 100000 := by
  simp [increaseCap]; omega

theorem floor_exceeds_cap_temporary (a : Nat) (ha : a ≤ 4166) :
    increaseCap .temporary a < 25000 * 100000 := by
  simp [increaseCap]; omega

/-! ## Art. 21 — change of the application -/

/-- Source: Portaria 25/2015 [decreto] art. 21 n.º 1 (vigor 2021-01-01). Area may be increased at
the annual payment request if, at application time, it was under land consolidation (Lei 111/2015)
or hydro-agricultural works, as certified by DGADR (n.º 2). -/
def areaIncreaseAllowed (atPaymentRequest blockedByConsolidation blockedByWorks dgadrCertified : Bool) :
    Bool :=
  atPaymentRequest && (blockedByConsolidation || blockedByWorks) && dgadrCertified

inductive AlterCase | partConsolidationOrExpropriation | catastrophe | phytosanitary
  | livestockBuildings | epizootic | herdCauses
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 21 n.º 3 (vigor 2021-01-01). In cases a)–f) the
application may be changed without returning aid until 15 business days after the event (day
numbers as `Date.toDays`). `qualifies` carries the judgment parts (significant part of the farm,
not attributable to the beneficiary, impossible to keep or replace the animals). -/
def alterationTimely (_c : AlterCase) (qualifies : Bool) (event filed : Date) : Bool :=
  qualifies && decide (filed.toDays ≤ Prazos.addC Prazos.pt.biz event.toDays 15)

/-! ## Art. 22 — extinction of commitments -/

inductive ForceMajeure | death | incapacity | familyMember | expropriation | catastrophe
  | phytosanitary | livestockBuildings | epizootic | herdCauses | otherRecognised
  deriving DecidableEq, Repr

/-- Source: Portaria 25/2015 [decreto] art. 22 n.º 2 b) (vigor 1900-01-01). Professional incapacity
longer than three months (duration given as whole months plus extra days). -/
def incapacityOverThreeMonths (months extraDays : Nat) : Bool :=
  decide (3 < months) || (months == 3 && decide (0 < extraDays))

/-- Source: Portaria 25/2015 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Extinction without
returning aid on integral consolidation, if changing the application under art. 21 n.º 3 is not
possible; n.º 2: force majeure (non-exhaustive list, "nomeadamente"), each with its own condition
in `conditionMet`. -/
def extinguishedWithoutReturn (integralConsolidation alterationPossible : Bool)
    (fm : Option ForceMajeure) (conditionMet : Bool) : Bool :=
  (integralConsolidation && !alterationPossible) || (fm.isSome && conditionMet)

/-- Source: Portaria 25/2015 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Force majeure must be
communicated in writing to IFAP within 15 business days of the event; later only if justified and
accepted by IFAP. -/
def communicationOk (event sent : Date) (inWriting justifiedAndAccepted : Bool) : Bool :=
  inWriting &&
    (decide (sent.toDays ≤ Prazos.addC Prazos.pt.biz event.toDays 15) || justifiedAndAccepted)

/-- Source: Portaria 25/2015 [decreto] art. 22 n.º 4 (vigor 1900-01-01). In the cases of n.ºs 1–2
the full payment of the year of the event is kept if the payment request was lodged. -/
def fullPaymentOfYear (case12 : Bool) (requestLodged : Bool) : Bool := case12 && requestLodged

/-- Source: Portaria 25/2015 [decreto] art. 22 n.º 5 (vigor 1900-01-01). If mandatory rules change
(Reg. 1305/2013 art. 48) and the beneficiary refuses the adaptation, the commitment ends with no
return for the period complied with. Result: `some` amount to return when the commitment ceases
(the aid for non-complied periods only), `none` when the beneficiary accepts and it continues. -/
def returnOnRefusal (receivedForNonCompliedPeriod : Cents) (refusesAdaptation : Bool) :
    Option Cents :=
  if refusesAdaptation then some receivedForNonCompliedPeriod else none

/-! ## Art. 24 — reductions and exclusions -/

/-- Two consecutive years without a payment request, `requested[i]` = request lodged in year `i`. -/
def twoConsecutiveMissing : List Bool → Bool
  | a :: b :: rest => (!a && !b) || twoConsecutiveMissing (b :: rest)
  | _ => false

/-- Source: Portaria 25/2015 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Total return of the aid
and extinction of the commitment on breach of any eligibility criterion or no payment request in
two consecutive years. -/
def totalReturn (eligibilityBreached : Bool) (requested : List Bool) : Bool :=
  eligibilityBreached || twoConsecutiveMissing requested

/-- A single missed year never triggers total return by itself. -/
theorem one_missed_year_safe (n m : Nat) :
    totalReturn false (List.replicate n true ++ false :: List.replicate m true) = false := by
  unfold totalReturn
  simp only [Bool.false_or]
  induction n with
  | zero =>
    cases m with
    | zero => rfl
    | succ m =>
      simp [List.replicate, twoConsecutiveMissing]
      induction m with
      | zero => rfl
      | succ k ih => simp [List.replicate, twoConsecutiveMissing] at *; exact ih
  | succ n ih =>
    cases n with
    | zero => simp [List.replicate, twoConsecutiveMissing] at *; exact ih
    | succ k => simp [List.replicate, twoConsecutiveMissing] at *; exact ih

/-- Source: Portaria 25/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Loss of membership of the
producer group returns the art. 17 increase: membership-based increases (n.ºs 3–4) by default,
all art. 17 increases under the literal reading. -/
def increaseToReturn (lostMembership literal : Bool) (techInc groupInc : Int) : Int :=
  if !lostMembership then 0 else if literal then techInc + groupInc else groupInc

/-- Source: Portaria 25/2015 [decreto] art. 24 n.º 5 (vigor 1900-01-01). The diploma on breaches
and reductions was due within 45 days of publication (2015-02-09). -/
def diplomaDeadline : Date := Date.addDays ⟨2015, 2, 9⟩ 45

example : diplomaDeadline = ⟨2015, 3, 26⟩ := by decide

/-! ## Art. 25 — transition -/

/-- Source: Portaria 25/2015 [decreto] art. 25 n.º 1 (vigor 1900-01-01). 2011 commitments (Portaria
229-B/2008) continue under this portaria if the supported area falls by no more than 10 % and the
payment request is in the 2015 PU; n.º 2: without the 2015 request they cease without return.
Result: `some true` = continues, `some false` = ceases without return, `none` = not covered. -/
def transition (commitmentYear origArea newArea : Nat) (pu2015Request : Bool) : Option Bool :=
  if commitmentYear ≠ 2011 then none
  else if !pu2015Request then some false
  else if (origArea - newArea) * 100 ≤ 10 * origArea then some true
  else none

/-! ## Art. 26 — 2015 and 2017 derogations -/

/-- Source: Portaria 25/2015 [decreto] art. 26 n.º 1 (vigor 2017-01-01). In 2015 and 2017 the
commitment of art. 11 n.º 1 a) regarding the condition of art. 9 a) takes effect at the start of
the PU application period of that year instead of 1 January (art. 5 n.º 4). -/
def effectDate (appYear : Nat) (puStart2015 puStart2017 : Date) : Date :=
  if appYear = 2015 then puStart2015 else if appYear = 2017 then puStart2017 else ⟨appYear, 1, 1⟩

end Law.Acts.Portaria_25_2015.P007
