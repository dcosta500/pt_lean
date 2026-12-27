import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 42/2015 — ruminant and big-game livestock farms (REAP), batch 007

## Articles formalized ([corpo])
2 (animal categories by species, sex, age, calving and purpose; sanitary-barrier fence ≥ 1,2 m),
3 (production systems: extensive stocking < 1,4 CN/ha or ≤ 2,8 CN/ha with ⅔ of feed from grazing; fixed classes for
semen centres, testing centres / entrepostos, assembly centres; class 3 not classified by system; artificially
suckled young = half the CN equivalence), 4 (class 1 siting: isolation, 200 m from third parties, 25 m from boundary
and roads, derogation), 10 (class 2 intensive siting: 200 m, 10 m only above 35 CN, derogation),
12 (class 2 equipment; < 75 CN may rely on third parties), 14 (class 2 extensive: retention park 10 m from boundary /
roads, waived < 35 CN for NP, derogation; alíneas extended to NPCM), 15 (< 35 CN reliefs; class 3 regime option),
21 (entreposto installations: fence ≥ 5 m, single entrance, …), 23 (entreposto operation: stay ≤ 30 days, one
sanitary empty period per sector per month, mixed sanitary status only for immediate slaughter, admission rules).

## Modelling choices and readings
* Ages run from the day of birth to the day of assessment, from date to date (DL 47344/1966 [anexo]
  art. 279 c)): "mais de N meses" from the day after the one on which N months end, "menos de N"
  before that day, "até aos N meses" up to and including it.
* Capacities in milli-CN, stocking rates in milli-CN per hectare, distances in metres (fence height in mm).
* Art. 3 n.º 2 c) "podendo este valor atingir 2,8 CN/ha": read as `≤ 2,8`; "dois terços das necessidades" as
  grazing share ≥ ⅔ (cross-multiplied, no rounding).
* Art. 3 n.º 10: the CN equivalence of DL 81/2013 anexo II is a parameter (not read here); the result is given in
  units of 10⁻⁴ CN so the halving is exact.
* Judgment conditions ("local isolado", "condições topográficas … o justifiquem", "exigências de defesa sanitária
  asseguradas", "comprovada urgência") are Bool inputs.
* Art. 14 n.º 3 says the 10 m distance "não é aplicável a NP com capacidade inferior a 35 CN": read literally (NP
  only; a whole exploração under 35 CN is not exempted). The other reading would drop `isNP`.

## Notes (not findings)
* Art. 2 leaves exact-boundary gaps: on the very day it completes 24 months, a bovine that has not
  calved is neither «novilho(a)» (less than 24) nor «vaca»/«touro»/«boi» (more than 24); likewise
  ovines/caprines on the day they complete 12 months (`bovine_gap_at_24`, `ovine_gap_at_12`). The
  gap is that single day; harmless drafting.
* Art. 15 in the DB has alíneas a)–b) without a "1 -" and then "2 -": numbering artefact.
* Art. 21 c) sends class 1 entrepostos to art. 5 (installations) but class 2 to art. 10 (siting), whereas art. 20
  already applies arts. 4.º/10.º to siting; "com as devidas adaptações" — the mismatch removes no rule.

## Findings
None.

## Left out
Art. 4 b)/c) and 10 b)/c) "sem prejuízo de outras distâncias previstas em legislação específica".
-/

namespace Law.Acts.Portaria_42_2015.P007

open Law
open Law.Prazos (addMonths)

/-! ## Art. 2 — categories -/

inductive Species | bovine | ovine | caprine
  deriving DecidableEq, Repr

inductive Sex | female | male
  deriving DecidableEq, Repr

inductive MalePurpose | reproduction | bullfighting | work | meat | other
  deriving DecidableEq, Repr

structure Animal where
  species : Species
  sex : Sex
  born : Date
  today : Date                     -- the day on which the category is assessed
  hasCalved : Bool
  suckling : Bool              -- "em aleitamento"
  purpose : MalePurpose
  inRearingForReproduction : Bool  -- "em recria, destinado à reprodução" (k, l)

/-- Source: Portaria 42/2015 [corpo] art. 2 a) (vigor 1900-01-01). «Vaca»: bovine female > 24 months or has calved. -/
def isVaca (a : Animal) : Bool :=
  a.species = .bovine && a.sex = .female && (decide (addMonths a.born 24 < a.today) || a.hasCalved)

/-- Source: Portaria 42/2015 [corpo] art. 2 b) (vigor 1900-01-01). «Touro»: bovine male > 24 months for breeding or bullfighting. -/
def isTouro (a : Animal) : Bool :=
  a.species = .bovine && a.sex = .male && decide (addMonths a.born 24 < a.today) &&
    (a.purpose = .reproduction || a.purpose = .bullfighting)

/-- Source: Portaria 42/2015 [corpo] art. 2 c) (vigor 1900-01-01). «Novilho(a)»: bovine 6 < age < 24 months, not calved. -/
def isNovilho (a : Animal) : Bool :=
  a.species = .bovine && decide (addMonths a.born 6 < a.today) &&
    decide (a.today < addMonths a.born 24) && !a.hasCalved

/-- Source: Portaria 42/2015 [corpo] art. 2 d) (vigor 1900-01-01). «Boi»: bovine male > 24 months for work or meat. -/
def isBoi (a : Animal) : Bool :=
  a.species = .bovine && a.sex = .male && decide (addMonths a.born 24 < a.today) &&
    (a.purpose = .work || a.purpose = .meat)

/-- Source: Portaria 42/2015 [corpo] art. 2 e) (vigor 1900-01-01). «Vitelo(a)»: bovine young suckling or up to 6 months. -/
def isVitelo (a : Animal) : Bool :=
  a.species = .bovine && (a.suckling || decide (a.today ≤ addMonths a.born 6))

/-- Source: Portaria 42/2015 [corpo] art. 2 f) g) (vigor 1900-01-01). «Ovelha»/«Cabra»: female > 12 months or has calved. -/
def isAdultSmallFemale (a : Animal) : Bool :=
  a.species ≠ .bovine && a.sex = .female && (decide (addMonths a.born 12 < a.today) || a.hasCalved)

/-- Source: Portaria 42/2015 [corpo] art. 2 h) i) (vigor 1900-01-01). «Borrego(a)»/«Cabrito(a)»: suckling or up to 3 months. -/
def isSmallYoung (a : Animal) : Bool :=
  a.species ≠ .bovine && (a.suckling || decide (a.today ≤ addMonths a.born 3))

/-- Source: Portaria 42/2015 [corpo] art. 2 k) l) (vigor 1900-01-01). «Malato(a)»/«Chibo(a)»: 3 < age < 12 months, rearing for breeding. -/
def isRearingSmall (a : Animal) : Bool :=
  a.species ≠ .bovine && decide (addMonths a.born 3 < a.today) &&
    decide (a.today < addMonths a.born 12) && a.inRearingForReproduction

/-- Source: Portaria 42/2015 [corpo] art. 2 m) n) (vigor 1900-01-01). «Carneiro»/«Bode»: male > 12 months for breeding. -/
def isSmallSire (a : Animal) : Bool :=
  a.species ≠ .bovine && a.sex = .male && decide (addMonths a.born 12 < a.today) &&
    a.purpose = .reproduction

/-- Source: Portaria 42/2015 [corpo] art. 2 y) (vigor 1900-01-01). Sanitary barrier: outer fence at least 1,2 m high (mm). -/
def barrierFenceOk (heightMm : Nat) : Bool := decide (1200 ≤ heightMm)

/-- A longer period ends on a later day. -/
theorem addMonths_lt (t : Date) {a b : Nat} (h : a < b) : addMonths t a < addMonths t b := by
  have dim : ∀ y m, min t.d (Date.daysInMonth y m) ≤ 31 := by
    intro y m
    unfold Date.daysInMonth
    (repeat' split) <;> omega
  show Date.key _ < Date.key _
  simp only [addMonths, Date.key]
  have h1 := dim (t.y + (t.m - 1 + a) / 12) ((t.m - 1 + a) % 12 + 1)
  generalize min t.d (Date.daysInMonth _ _) = x at h1 ⊢
  generalize min t.d (Date.daysInMonth _ _) = z
  omega

/-- On the day it completes 24 months, an uncalved bovine falls in no adult/young bovine category
(vitelo, novilho, vaca, touro, boi), whatever its sex or purpose. -/
theorem bovine_gap_at_24 (a : Animal) (hs : a.species = .bovine) (h : a.today = addMonths a.born 24)
    (hc : a.hasCalved = false) (hl : a.suckling = false) :
    isVaca a = false ∧ isTouro a = false ∧ isNovilho a = false ∧ isBoi a = false ∧
      isVitelo a = false := by
  have irr : ¬ addMonths a.born 24 < addMonths a.born 24 := Nat.lt_irrefl _
  have v : ¬ addMonths a.born 24 ≤ addMonths a.born 6 :=
    Nat.not_le.mpr (addMonths_lt a.born (by omega : 6 < 24))
  simp [isVaca, isTouro, isNovilho, isBoi, isVitelo, hs, h, hc, hl, irr, v]

/-- Same gap for an uncalved animal (ovine/caprine) on the day it completes 12 months (neither
adult, young, rearing, nor sire). -/
theorem ovine_gap_at_12 (a : Animal) (h : a.today = addMonths a.born 12)
    (hc : a.hasCalved = false) (hl : a.suckling = false) :
    isAdultSmallFemale a = false ∧ isSmallYoung a = false ∧ isRearingSmall a = false ∧
      isSmallSire a = false := by
  have irr : ¬ addMonths a.born 12 < addMonths a.born 12 := Nat.lt_irrefl _
  have v : ¬ addMonths a.born 12 ≤ addMonths a.born 3 :=
    Nat.not_le.mpr (addMonths_lt a.born (by omega : 3 < 12))
  simp [isAdultSmallFemale, isSmallYoung, isRearingSmall, isSmallSire, h, hc, hl, irr, v]

/-- Born on 10 January 2024: an uncalved female is a cow from 11 January 2026 on. -/
example : [10, 11].map (fun d => isVaca
    ⟨.bovine, .female, ⟨2024, 1, 10⟩, ⟨2026, 1, d⟩, false, false, .other, false⟩) =
      [false, true] := by decide

/-- Vitelo and novilho never overlap by age (≤ 6 vs > 6), except through the "em aleitamento" limb. -/
theorem vitelo_novilho_disjoint_unless_suckling (a : Animal) (hl : a.suckling = false) :
    ¬ (isVitelo a = true ∧ isNovilho a = true) := by
  simp only [isVitelo, isNovilho, hl, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq]
  rintro ⟨⟨_, h6⟩, ⟨⟨_, h7⟩, _⟩, _⟩
  exact Nat.not_le.mpr h7 h6

/-! ## Art. 3 — classification -/

inductive SistemaProducao | intensive | intensiveOutdoor | extensive
  deriving DecidableEq, Repr

/-- Source: Portaria 42/2015 [corpo] art. 3 n.º 2 c) (vigor 1900-01-01). Extensive stocking test: < 1,4 CN/ha, or ≤ 2,8 CN/ha
if grazing covers ⅔ of feed needs (stocking in milli-CN/ha; feed share as grazing/total). -/
def extensiveStockingOk (milliCNperHa grazingFeed totalFeed : Nat) : Bool :=
  decide (milliCNperHa < 1400) ||
    (decide (milliCNperHa ≤ 2800) && decide (3 * grazingFeed ≥ 2 * totalFeed))

/-- The ⅔ condition never matters below 1,4 CN/ha and nothing qualifies above 2,8 CN/ha. -/
theorem extensive_above_cap (s g t : Nat) (h : 2800 < s) : extensiveStockingOk s g t = false := by
  simp [extensiveStockingOk]; omega

inductive Orientation
  | semenCentre | testingCentre | entreposto | assemblyCentre | other
  deriving DecidableEq, Repr

/-- Source: Portaria 42/2015 [corpo] art. 3 n.os 5-7 (vigor 1900-01-01). Classes allowed for special
orientations: semen centre → 1; testing centre / entreposto → 1 or 2; assembly centre → 2; otherwise any (art. 3 n.º 1). -/
def classAllowed : Orientation → Nat → Bool
  | .semenCentre, c => c == 1
  | .testingCentre, c | .entreposto, c => c == 1 || c == 2
  | .assemblyCentre, c => c == 2
  | .other, c => c == 1 || c == 2 || c == 3

/-- Source: Portaria 42/2015 [corpo] art. 3 n.os 8-9 (vigor 1900-01-01). System classification admissible:
class 3 has none; NPCM (big game) only intensive-outdoor or extensive; others any system. -/
def systemClassificationOk (cls : Nat) (bigGame : Bool) (sys : Option SistemaProducao) : Bool :=
  if cls = 3 then sys.isNone
  else match sys with
    | none => false
    | some s => !bigGame || s ≠ .intensive

/-- Source: Portaria 42/2015 [corpo] art. 3 n.º 10 (vigor 1900-01-01). Artificially suckled calves / kids / lambs count half
the anexo II CN equivalence (input in milli-CN; output in 10⁻⁴ CN, exact). -/
def artificialSucklingEquiv (milliCNequiv : Nat) : Nat := milliCNequiv * 5

/-! ## Art. 4 and 10 — siting -/

structure Siting where
  isolated : Bool                 -- a): isolated, not bordering roads or sanitary risks
  isNewFarmOrNP : Bool            -- b): new exploração / NPB / NPOC
  distThirdParty : Nat            -- metres from third-party installations
  isNewBuildOrExpansion : Bool    -- c)
  distBoundaryOrRoad : Nat        -- metres from property boundary / roads
  capacityMilliCN : Nat
  siteJustifies : Bool            -- d): topographic/ecological/structural conditions justify
  sanitaryAssured : Bool          -- d): sanitary defence assured

/-- Source: Portaria 42/2015 [corpo] art. 4 (vigor 1900-01-01). Class 1 siting: isolation and the 200 m / 25 m distances,
the distances derogated when the site justifies it and sanitary defence is assured. -/
def class1SitingOk (s : Siting) : Bool :=
  let derog := s.siteJustifies && s.sanitaryAssured
  s.isolated &&
    (derog || ((!s.isNewFarmOrNP || decide (200 ≤ s.distThirdParty)) &&
               (!s.isNewBuildOrExpansion || decide (25 ≤ s.distBoundaryOrRoad))))

/-- Source: Portaria 42/2015 [corpo] art. 10 (vigor 1900-01-01). Class 2 intensive siting: isolation, 200 m, and 10 m only for
capacity above 35 CN; distances derogable as in art. 4 d). -/
def class2IntensiveSitingOk (s : Siting) : Bool :=
  let derog := s.siteJustifies && s.sanitaryAssured
  s.isolated &&
    (derog || ((!s.isNewFarmOrNP || decide (200 ≤ s.distThirdParty)) &&
               (!(s.isNewBuildOrExpansion && decide (s.capacityMilliCN > 35000)) ||
                  decide (10 ≤ s.distBoundaryOrRoad))))

/-- Class 1 siting compliance implies class 2 intensive compliance (art. 4 is uniformly stricter). -/
theorem class1_implies_class2 (s : Siting) (h : class1SitingOk s = true) :
    class2IntensiveSitingOk s = true := by
  unfold class1SitingOk at h; unfold class2IntensiveSitingOk
  cases hi : s.isolated <;> cases hd : (s.siteJustifies && s.sanitaryAssured) <;>
    cases hn : s.isNewFarmOrNP <;> cases hb : s.isNewBuildOrExpansion <;> simp_all <;> omega

/-! ## Art. 12, 14, 15 — class 2 equipment, extensive farms, small capacity -/

/-- Source: Portaria 42/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Below 75 CN, loading structures, transport and
restraint may be provided by third parties without justification. -/
def class2IntensiveThirdPartyOk (capacityMilliCN : Nat) : Bool := decide (capacityMilliCN < 75000)

/-- Source: Portaria 42/2015 [corpo] art. 14 n.º 1 c), n.º 3 (vigor 1900-01-01). Retention park at least 10 m from boundary and
roads; not applicable to an NP under 35 CN; derogable for larger NP when justified and sanitary defence assured. -/
def retentionParkDistanceOk (isNP : Bool) (capacityMilliCN distM : Nat) (siteJustifies sanitaryAssured : Bool) :
    Bool :=
  (isNP && decide (capacityMilliCN < 35000)) ||
    (isNP && siteJustifies && sanitaryAssured) ||
    decide (10 ≤ distM)

/-- Under the literal reading, an exploração (not an NP) never benefits from the < 35 CN waiver or the derogation. -/
theorem retention_exploracao_strict (c d : Nat) (j s : Bool) :
    retentionParkDistanceOk false c d j s = decide (10 ≤ d) := by
  simp [retentionParkDistanceOk]

/-- Source: Portaria 42/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Alíneas of n.º 1 that apply to explorações and NPCM
(a) only as to installation conditions; b), c), e)–g), j)). -/
def appliesToNPCM (alinea : Char) : Bool := alinea ∈ ['a', 'b', 'c', 'e', 'f', 'g', 'j']

/-- Compartmentalised retention park (d), access points (h) and loading quay (i) do not apply to big game. -/
theorem npcm_exempt : appliesToNPCM 'd' = false ∧ appliesToNPCM 'h' = false ∧ appliesToNPCM 'i' = false := by
  decide

/-- Source: Portaria 42/2015 [corpo] art. 15 a) (vigor 2023-05-25). Under 35 CN, loading structures and restraint may be
provided by third parties without justification. -/
def smallThirdPartyOk (capacityMilliCN : Nat) : Bool := decide (capacityMilliCN < 35000)

/-- Source: Portaria 42/2015 [corpo] art. 15 b) (vigor 2023-05-25). Under 35 CN with accompanied itinerant grazing, extensive
status without forage-area proof if a retention park or fixed housing exists. -/
def itinerantExtensiveOk (capacityMilliCN : Nat) (itinerantGrazing hasParkOrHousing : Bool) : Bool :=
  decide (capacityMilliCN < 35000) && itinerantGrazing && hasParkOrHousing

/-- Source: Portaria 42/2015 [corpo] art. 15 n.º 2 (vigor 2023-05-25). NPB / NPOC with installed capacity under 35 CN in
extensive production may be placed under the class 3 regime. -/
def mayUseClass3Regime (isNPBorNPOC : Bool) (installedMilliCN : Nat)
    (sys : SistemaProducao) : Bool :=
  isNPBorNPOC && decide (installedMilliCN < 35000) && sys = .extensive

/-! ## Art. 21 and 23 — entrepostos -/

structure EntrepostoInstallations where
  fenceDistM : Nat                -- a) fence distance from housing
  singleEntrance : Bool           -- b)
  siteConditionsOk : Bool         -- c) arts. 5.º / 10.º with adaptations (input)
  sectored : Bool                 -- d)
  parks : Bool                    -- e)
  isolationFacilities : Bool      -- f)
  feedStorage : Bool              -- g)
  inspectionQuay : Bool           -- h)
  changingRoomAndOffice : Bool    -- i)
  washingSiteOutsideFence : Bool  -- j) (or alternative systems)
  effluentInfrastructure : Bool   -- k)

/-- Source: Portaria 42/2015 [corpo] art. 21 (vigor 1900-01-01). Entreposto installations: fence at least 5 m from housing
and all cumulative requirements a)–k). -/
def entrepostoInstallationsOk (e : EntrepostoInstallations) : Bool :=
  decide (5 ≤ e.fenceDistM) && e.singleEntrance && e.siteConditionsOk && e.sectored && e.parks &&
    e.isolationFacilities && e.feedStorage && e.inspectionQuay && e.changingRoomAndOffice &&
    e.washingSiteOutsideFence && e.effluentInfrastructure

/-- Source: Portaria 42/2015 [corpo] art. 23 a) (vigor 1900-01-01). Animals stay only as long as indispensable and never over 30 days. -/
def stayOk (days : Nat) (indispensable : Bool) : Bool := indispensable && decide (days ≤ 30)

/-- Source: Portaria 42/2015 [corpo] art. 23 b) (vigor 1900-01-01). At least one full sanitary empty period per independent sector per month. -/
def sanitaryEmptyOk (emptiesThisMonth : Nat) : Bool := decide (1 ≤ emptiesThisMonth)

/-- Source: Portaria 42/2015 [corpo] art. 23 d) e) (vigor 1900-01-01). Admission: identified animals from unrestricted farms with
documents checked; animals of a different sanitary classification only for immediate slaughter. -/
def admissionOk (identified fromUnrestricted docsChecked differentSanitaryClass forImmediateSlaughter : Bool) :
    Bool :=
  identified && fromUnrestricted && docsChecked && (!differentSanitaryClass || forImmediateSlaughter)

/-- A farm with restrictions is never admissible, even for immediate slaughter. -/
theorem restricted_never_admitted (i d c s : Bool) : admissionOk i false d c s = false := by
  simp [admissionOk]

end Law.Acts.Portaria_42_2015.P007
