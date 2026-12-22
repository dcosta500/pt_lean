import Law.Common

/-!
# Portaria 142/2011 (Regulamento técnico da RNTGN, gasodutos de transporte de gás natural), part 13

## Articles formalized
Decreto: 2 (partial revocation of Portaria 390/94 for service pressures above 20 bar).
Anexo: 1 (scope: diameter ≥ 100 mm and operating pressure > 20 bar, plus RNTGN PRPs), 6 (location categories,
building-density indices, 220 m extension, ban on category 4), 10 (warning tape and line markers), 11 (MOP ≤ design
pressure, 2,5 % regulator tolerance), 12 (PMA ≤ 115 % MOP), 19 (25 m / 75 m safety distances, quadro II reduction,
P + 25 % thickening), 20 (burial depth 0,8 m / 1 m), 23 (PRP types, the 20 % of the hand-over
pressure, fence distances, wall thicknesses, ventilation, relief devices, vent height, heaters), 25
(mitred bends), 26 (block-valve intervals),
27 (cathodic protection potentials, coating dielectric strength), 30 (pipe factory tests), 33 (insulating joints),
36 (barriers under overhead lines), 39 (crossings and parallels), 41 (field cold bends), 42 (weld inspection),
49 (horizontal boring), 50 (directional drilling), 52 (strength and tightness tests).
Triaged: none.

## Modelling choices and readings
* Pressures in millibar (`Nat`, 1 bar = 1000), lengths in millimetres (`Nat`) unless the name says metres; percentages
  are compared by cross-multiplication, so no rounding is involved.
* Art. 6 n.º 4: the 10 km index is the arithmetic mean of 10 per-km indices; `d10 < 8` is encoded exactly as
  `sum < 80`. The per-km index at the point (`d1`) is a separate input. Category 4 is tested first (cumulative
  conditions of n.º 9), then 3, 2, 1; a site that meets none of these criteria gets `none`, which
  means category 1 or 2, by the body of n.º 7, without saying which.
* Art. 6 n.º 6 a): a higher category within 220 m of a point governs that point (`governingCategory`).
* Art. 19 c): quadro II is missing from the DB ("ver documento original"), so the reduced distances are a parameter.
  c) i) "P aumentado de 25 %" is read as a design pressure of at least 1,25 P.
* Art. 23 n.º 4 b): the text lacks words (see Findings). `handoverOkLiteral` keeps it as printed;
  `handoverOkMarginAbove` fills it in one possible way, a margin of 20 % above the maximum.
* Art. 23 n.º 5 b) and n.º 10 d) say "referida no número anterior" but mean the preceding alínea (a) and c)).
* Art. 23 n.º 10 c): "a mais de 15 m" is strict; halved means strictly more than 7,5 m.
* Art. 27 n.º 3 c): "inferior a (mais negativo que) - 0,85 V" is read strictly (off-potential < −850 mV).
* Art. 30 n.º 2 b): impact-test temperature = design temperature, "no mínimo 0ºC", read as max(design, 0 °C).
* Art. 41 n.º 3: "entre DN 200 e DN 400" read as exclusive, so a) covers DN ≤ 200 and c) DN ≥ 400 with no overlap.
* Art. 52: quadro V (strength-test pressures) is missing; the water-test limits are parameters. The air test of
  n.º 8 (1,1 × PMS) replaces the category-3 conditions in the cases of n.º 7 unless the inspector decides otherwise.
* Judgement criteria ("adequado", "devidamente justificados", "o mais perto possível", acceptance by the licensing
  entity/inspector) are `Bool` inputs.

## Notes (not findings)
* Decreto art. 2 revokes Portaria 390/94 for every combustible-gas transmission pipeline above 20 bar, while the new
  Regulation covers only natural-gas pipelines of diameter ≥ 100 mm (art. 1 n.º 2). Pipelines above 20 bar with
  diameter < 100 mm, or carrying another combustible gas, fall under neither (`revogacao_mais_ampla_que_ambito`).
  Whether another instrument covers them was not checked, and the DB now shows Portaria 390/94 wholly revoked
  (vigor 2025-05-22), so this is recorded as a note.
* Art. 11 n.º 3 lets the actual pressure exceed MOP by 2,5 %; with MOP = design pressure (allowed by n.º 1 c)) the
  pipeline may run above its design pressure (`tolerancia_excede_pressao_projeto`); it stays inside the 15 % PMA
  ceiling of art. 12 (`tolerancia_dentro_pma_maxima`).
* Art. 23 n.º 9 e) "nunca inferior a 3 m ou 1 m acima do telhado" admits an alternative and a cumulative reading;
  they differ (`chamine_leituras_diferem`).
* Art. 25 n.º 2 c) is not a prohibition case but a requirement (100 % NDT of the welds); encoded as a condition.
* Art. 39 n.º 2 b) says "outras tubagens" where a) says "outras infra-estruturas"; read as the same.
* Art. 12 fig. 1 and art. 19 fig. 2 are missing images; the operative rules are in the text.

## Findings
* Art. 6 n.º 7 puts in categories 1 and 2 «todas as localizações não compreendidas nas categorias 3
  e 4», but its alíneas do not split them all: a) needs d10 < 8 and d1 < 13 and b) needs d10 ≥ 8 and
  13 ≤ d1 < 28. A site with d10 < 8 and 13 ≤ d1 < 28, or with d10 ≥ 8 and d1 < 13, or with d1 ≥ 28
  and buildings above three floors without the cumulative category-4 conditions, is in category 1 or
  2 by the body of n.º 7, but neither a) nor b) places it, and the text does not say in which of the
  two it falls (`classificacao_lacuna_geral`, `classificacao_lacunas`). The category decides the
  block-valve interval (art. 26: 30 km vs 20 km) and the test pressures (art. 52), so the gap is
  operative (`lacuna_afeta_intervalo_valvulas`).
* Art. 23 n.º 4 b): the RNTGN operator ensures «que a pressão de operação não ultrapasse 20 % da
  pressão máxima admissível de operação prevista para esse ponto». The defect is only one of
  drafting: words are missing in «não ultrapasse 20 %», and the text does not say which margin it
  meant to set. It does not mean that the point can only run at up to 20 % of its maximum pressure,
  so there is no conflict with art. 11 n.os 2-3, which allow operation at the PMO (plus 2,5 %).
  `ligacao_leituras_diferem` and `ligacao_literal_exclui_pressao_maxima` show only that the words as
  printed cannot be what was meant.

## Left out
The documentation lists of art. 50 n.º 1, 2 and 6, the inspection/report duties of art. 52 n.º 12-14, the EN
standards referred to (EN 12186, EN 334, EN 12732, EN 12327, EN 10208-2, EN 837) and the formulas of art. 17 and
quadro IV (art. 30), which are not in the batch text or are missing images.
-/

namespace Law.Acts.Portaria_142_2011.P013

open Law

-- Units: pressures are `Nat` millibar (1 bar = 1000 mbar), lengths `Nat` millimetres unless a name says `M`
-- (metres). Plain `Nat` is used (not abbreviations) so that `omega` sees the hypotheses.

/-! ## Scope (anexo art. 1) and partial revocation (decreto art. 2) -/

inductive GasKind where
  | natural
  | otherCombustible
  deriving DecidableEq, Repr

structure Pipeline where
  gas : GasKind
  diameter : Nat
  /-- Operating (service) pressure. -/
  pressure : Nat
  deriving Repr

inductive Infra where
  | pipeline (p : Pipeline)
  /-- A pressure regulation station; the flag says whether it belongs to the RNTGN. -/
  | prp (inRNTGN : Bool)

/-- Source: Portaria 142/2011 [anexo] art. 1 n.º 2 (vigor 1900-01-01). The Regulation applies to natural-gas
transmission pipelines with diameter ≥ 100 mm and operating pressure > 20 bar, and to the PRPs of the RNTGN. -/
def regulationApplies : Infra → Bool
  | .pipeline p => p.gas == .natural && 100 ≤ p.diameter && 20000 < p.pressure
  | .prp r => r

/-- Source: Portaria 390/1994 [anexo] art. 2 n.º 1 (vigor 2025-05-22). Former scope: combustible-gas transmission
pipelines with service pressure above 4 bar. -/
def oldRegulationScope (p : Pipeline) : Bool := 4000 < p.pressure

/-- Source: Portaria 142/2011 [decreto] art. 2 (vigor 2011-04-11). Portaria 390/94 is revoked as regards
combustible-gas transmission pipelines with service pressure above 20 bar. -/
def oldRegulationRevokedFor (p : Pipeline) : Bool := 20000 < p.pressure

/-- Portaria 390/94 still governs `p` after 2011 (as far as decreto art. 2 is concerned). -/
def oldRegulationStillApplies (p : Pipeline) : Bool := oldRegulationScope p && !oldRegulationRevokedFor p

/-- Every pipeline under the new Regulation was taken out of the old one: no overlap. -/
theorem novo_ambito_implica_revogacao (p : Pipeline) :
    regulationApplies (.pipeline p) = true → oldRegulationStillApplies p = false := by
  cases p with
  | mk g d pr =>
    simp only [regulationApplies, oldRegulationStillApplies, oldRegulationRevokedFor, Bool.and_eq_true,
      decide_eq_true_eq]
    intro h
    simp [h.2]

/-- Note: the revocation is wider than the new scope; a small-diameter (or non-natural-gas) pipeline above 20 bar
is governed by neither regulation. -/
theorem revogacao_mais_ampla_que_ambito (p : Pipeline) (h : 20000 < p.pressure)
    (hd : p.diameter < 100 ∨ p.gas = .otherCombustible) :
    oldRegulationStillApplies p = false ∧ regulationApplies (.pipeline p) = false := by
  cases p with
  | mk g d pr =>
    simp only at h hd
    constructor
    · simp [oldRegulationStillApplies, oldRegulationRevokedFor, h]
    · rcases hd with hd | hd
      · cases g <;> simp [regulationApplies]
        all_goals omega
      · subst hd; simp [regulationApplies]

/-! ## Location categories (art. 6) -/

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Width (m) of the 1 km strip in which buildings
are counted: 0,4 km each side of the axis.
Source: Portaria 142/2011 [anexo] art. 6 n.º 5 (vigor 1900-01-01). For a bundle, 0,4 km from the outermost axes
(`outerAxesSpacing` = distance in m between them, 0 for a single pipeline). -/
def countingStripWidthM (outerAxesSpacing : Nat) : Nat := 400 + outerAxesSpacing + 400

structure Site where
  /-- The 10 per-km building-density indices of art. 6 n.º 4. -/
  kmIndices : List Nat
  /-- Per-km index at the point. -/
  d1 : Nat
  /-- Height of the buildings counted, in floors above ground. -/
  maxFloors : Nat
  residentialOrCommercial : Bool
  predominantFourPlusFloors : Bool
  heavyTraffic : Bool
  numerousUndergroundInstallations : Bool

/-- Sum of the 10 per-km indices; the 10 km index is this sum / 10. -/
def sumIndices (s : Site) : Nat := s.kmIndices.foldr (· + ·) 0

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 4 (vigor 1900-01-01). The 10 km index is the arithmetic mean of the
10 per-km indices; `d10 < 8` iff the sum is below 80.
Source: Portaria 142/2011 [anexo] art. 6 n.º 7 (vigor 1900-01-01). a) category 1: d10 < 8 and d1 < 13. -/
def isCat1 (s : Site) : Bool := sumIndices s < 80 && s.d1 < 13

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 7 b) (vigor 1900-01-01). Category 2: d10 ≥ 8 and 13 ≤ d1 < 28. -/
def isCat2 (s : Site) : Bool := 80 ≤ sumIndices s && 13 ≤ s.d1 && s.d1 < 28

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 8 (vigor 1900-01-01). Category 3: residential/commercial zone with
d1 ≥ 28 and buildings of at most three floors. -/
def isCat3 (s : Site) : Bool := s.residentialOrCommercial && 28 ≤ s.d1 && s.maxFloors ≤ 3

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 9 (vigor 1900-01-01). Category 4: cumulative conditions a)-c). -/
def isCat4 (s : Site) : Bool :=
  s.predominantFourPlusFloors && s.heavyTraffic && s.numerousUndergroundInstallations

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Classification into four
categories; `none` when neither n.º 7 a) or b) nor n.os 8 and 9 place the site: by the body of n.º 7
it is then in category 1 or 2, and the text does not say which. -/
def category (s : Site) : Option Nat :=
  if isCat4 s then some 4 else if isCat3 s then some 3
  else if isCat2 s then some 2 else if isCat1 s then some 1 else none

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 6 a) (vigor 1900-01-01). The construction type of a higher category
extends at least 220 m on each side: `nearby` lists (category, distance in m) of neighbouring locations. -/
def governingCategory (here : Nat) (nearby : List (Nat × Nat)) : Nat :=
  nearby.foldl (fun acc cd => if cd.2 ≤ 220 then max acc cd.1 else acc) here

/-- Source: Portaria 142/2011 [anexo] art. 6 n.º 10 (vigor 1900-01-01). RNTGN pipelines may not be laid in
category-4 locations. -/
def sitingAllowed (s : Site) : Bool := category s != some 4

theorem categoria4_proibida (s : Site) (h : isCat4 s = true) : sitingAllowed s = false := by
  simp [sitingAllowed, category, h]

/-- Finding (general form): neither n.º 7 a) nor b) places a site with a low 10 km index and a
medium per-km index. It is in category 1 or 2, by the body of n.º 7, and the text does not say
which. -/
theorem classificacao_lacuna_geral (s : Site) (h10 : sumIndices s < 80) (h1 : 13 ≤ s.d1) (h2 : s.d1 < 28)
    (h4 : isCat4 s = false) : category s = none := by
  have h3 : isCat3 s = false := by simp [isCat3]; intro _ h; omega
  have hc2 : isCat2 s = false := by simp [isCat2]; intro h; omega
  have hc1 : isCat1 s = false := by simp [isCat1]; intro _; omega
  simp [category, h4, h3, hc2, hc1]

/-- A rural site: no category-4 or residential features. -/
def ruralSite (idx : List Nat) (d1 floors : Nat) (resid : Bool) : Site :=
  ⟨idx, d1, floors, resid, false, false, false⟩

/-- Finding: three concrete sites in category 1 or 2 that neither n.º 7 a) nor b) places —
(i) d10 = 6,5, d1 = 20; (ii) d10 = 9,1, d1 = 10; (iii) d1 = 30 in a residential zone with five-floor
buildings, without category-4 conditions. -/
theorem classificacao_lacunas :
    category (ruralSite [20, 5, 5, 5, 5, 5, 5, 5, 5, 5] 20 1 false) = none ∧
    category (ruralSite [10, 9, 9, 9, 9, 9, 9, 9, 9, 9] 10 1 false) = none ∧
    category (ruralSite [30, 30, 30, 30, 30, 30, 30, 30, 30, 30] 30 5 true) = none := by
  decide

/-! ## Block valves (art. 26) -/

/-- Source: Portaria 142/2011 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Maximum interval (km) between block valves:
30 km in category 1, 20 km in category 2, 10 km in category 3; no value otherwise. -/
def maxValveIntervalKm : Nat → Option Nat
  | 1 => some 30
  | 2 => some 20
  | 3 => some 10
  | _ => none

/-- Source: Portaria 142/2011 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The licensing entity may accept a different
interval with equivalent safety.
Source: Portaria 142/2011 [anexo] art. 26 n.º 3 (vigor 1900-01-01). Every branch has a block valve as near as possible
to the connection.
Source: Portaria 142/2011 [anexo] art. 26 n.º 4 (vigor 1900-01-01). At least one purge valve between two block
valves. `intervalM` is the interval in metres. -/
def valveSpacingOk (cat intervalM : Nat) (equivalentSafetyAccepted branchValvesNearConnection : Bool)
    (purgeValves : Nat) : Bool :=
  (equivalentSafetyAccepted ||
    match maxValveIntervalKm cat with
    | some k => intervalM ≤ k * 1000
    | none => false) &&
  branchValvesNearConnection && 1 ≤ purgeValves

/-- Finding consequence: for a site that neither n.º 7 a) nor b) places, the text does not say
whether the interval is the 30 km of category 1 or the 20 km of category 2. -/
theorem lacuna_afeta_intervalo_valvulas :
    category (ruralSite [20, 5, 5, 5, 5, 5, 5, 5, 5, 5] 20 1 false) = none ∧
    valveSpacingOk 1 25000 false true 1 = true ∧ valveSpacingOk 2 25000 false true 1 = false := by
  decide

/-! ## Signalling (art. 10) -/

structure Signalling where
  tapeYellow : Bool
  tapeHeightAboveTop : Nat
  tapeWidth : Nat
  inscriptionInterval : Nat
  outsideUrbanNucleus : Bool
  markersPresent : Bool
  maxMarkerSpacingM : Nat
  markersIntervisible : Bool
  markersAtBendVertices : Bool
  /-- At rail, road and water crossings, markers show operator name and emergency phone. -/
  crossingMarkersInformative : Bool

/-- Source: Portaria 142/2011 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Yellow tape 0,3 m above the pipe top, at
least 0,2 m wide, «Atenção - Gás» every ≤ 1 m.
Source: Portaria 142/2011 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Line markers outside urban nuclei.
Source: Portaria 142/2011 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Spacing ≤ 500 m, neighbours visible.
Source: Portaria 142/2011 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Markers at bend vertices.
Source: Portaria 142/2011 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Name and emergency phone at crossings. -/
def signallingOk (s : Signalling) : Bool :=
  s.tapeYellow && s.tapeHeightAboveTop == 300 && 200 ≤ s.tapeWidth && s.inscriptionInterval ≤ 1000 &&
  (!s.outsideUrbanNucleus ||
    (s.markersPresent && s.maxMarkerSpacingM ≤ 500 && s.markersIntervisible && s.markersAtBendVertices &&
      s.crossingMarkersInformative))

/-! ## Pressures (art. 11, 12) -/

/-- Source: Portaria 142/2011 [anexo] art. 11 n.º 1 c) (vigor 1900-01-01). The maximum operating pressure does not
exceed the design pressure. -/
def mopWithinDesign (mop design : Nat) : Bool := mop ≤ design

/-- Source: Portaria 142/2011 [anexo] art. 11 n.º 2 (vigor 1900-01-01). In normal operation the pressure does not
exceed the MOP anywhere.
Source: Portaria 142/2011 [anexo] art. 11 n.º 3 (vigor 1900-01-01). When operating at or near MOP, the MOP may be
exceeded by at most 2,5 % (regulator tolerance). -/
def operatingPressureOk (p mop : Nat) (nearMop : Bool) : Bool :=
  if nearMop then 1000 * p ≤ 1025 * mop else p ≤ mop

/-- Source: Portaria 142/2011 [anexo] art. 12 c) (vigor 1900-01-01). The maximum accidental pressure is at most 15 %
above MOP (a lower value may be chosen).
Source: Portaria 142/2011 [anexo] art. 12 a) (vigor 1900-01-01). Limitation system approved by the RNTGN operator.
Source: Portaria 142/2011 [anexo] art. 12 b) (vigor 1900-01-01). Set so that the PMA is not exceeded. -/
def limitationSystemOk (pma mop setPoint : Nat) (approvedByOperator : Bool) : Bool :=
  100 * pma ≤ 115 * mop && setPoint ≤ pma && approvedByOperator

/-- Note: with MOP = design pressure, the 2,5 % tolerance lets the pressure exceed the design pressure. -/
theorem tolerancia_excede_pressao_projeto :
    mopWithinDesign 80000 80000 = true ∧ operatingPressureOk 82000 80000 true = true ∧ 80000 < 82000 := by
  decide

/-- The tolerance band always lies inside the maximum PMA allowed by art. 12. -/
theorem tolerancia_dentro_pma_maxima (p mop : Nat) (n : Bool) (h : operatingPressureOk p mop n = true) :
    100 * p ≤ 115 * mop := by
  cases n <;> simp [operatingPressureOk] at h
  all_goals omega

/-! ## Safety distances (art. 19) -/

inductive Neighbour where
  | inhabitedBuilding
  | publicOrRiskBuilding
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 19 a) (vigor 1900-01-01). 25 m to inhabited buildings.
Source: Portaria 142/2011 [anexo] art. 19 b) (vigor 1900-01-01). 75 m to buildings receiving the public or with
particular fire/explosion risks. In metres. -/
def baseDistanceM : Neighbour → Nat
  | .inhabitedBuilding => 25
  | .publicOrRiskBuilding => 75

/-- Source: Portaria 142/2011 [anexo] art. 19 c) (vigor 1900-01-01). i) wall thickness computed with P increased by
25 %: the pressure used must be at least 1,25 P. -/
def thickeningPressureOk (pUsed p : Nat) : Bool := 5 * p ≤ 4 * pUsed

/-- Source: Portaria 142/2011 [anexo] art. 19 c) (vigor 1900-01-01). The base distance may be reduced to the quadro II
value (missing from the DB, parameter `quadroII`, metres) if a supplementary measure i) or ii) is adopted.
Source: Portaria 142/2011 [anexo] art. 19 d) (vigor 1900-01-01). With a protection element, the distance is measured
from its ends (the input `distM` is then that distance). -/
def axisDistanceOk (k : Neighbour) (distM : Nat) (thickened extraProtection : Bool)
    (quadroII : Neighbour → Nat) : Bool :=
  baseDistanceM k ≤ distM || ((thickened || extraProtection) && quadroII k ≤ distM)

/-! ## Depth (art. 20) -/

/-- Source: Portaria 142/2011 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Normal depth at least 0,8 m.
Source: Portaria 142/2011 [anexo] art. 20 n.º 2 (vigor 1900-01-01). 1 m under railways and major roads, with sleeve.
Source: Portaria 142/2011 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Reduced depth in justified special cases, with no
collision and adequate protection. -/
def depthOk (railOrMajorRoad : Bool) (depth : Nat) (sleeve specialJustified noCollision adequateProtection : Bool) :
    Bool :=
  (if railOrMajorRoad then 1000 ≤ depth && sleeve else 800 ≤ depth) ||
  (specialJustified && noCollision && adequateProtection)

/-! ## Pressure regulation stations (art. 23) -/

inductive PrpType where
  /-- Open-air regulation equipment. -/
  | A
  /-- Equipment inside its own building. -/
  | B
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 4 b) (vigor 1900-01-01). The words as printed,
with the slip: the operating pressure does not exceed 20 % of the maximum admissible operating
pressure at the hand-over point. -/
def handoverOkLiteral (p maop : Nat) : Bool := 100 * p ≤ 20 * maop

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 4 b) (vigor 1900-01-01). One way to supply the
missing words: not more than 20 % above the maximum admissible operating pressure. The text does not
say that this is the margin. -/
def handoverOkMarginAbove (p maop : Nat) : Bool := 100 * p ≤ 120 * maop

/-- Finding (missing words): the words as printed and the text with a margin of 20 % above the
maximum differ for every pressure between 20 % and 120 % of the maximum. -/
theorem ligacao_leituras_diferem (p maop : Nat) (h1 : 20 * maop < 100 * p) (h2 : 100 * p ≤ 120 * maop) :
    handoverOkLiteral p maop = false ∧ handoverOkMarginAbove p maop = true := by
  simp [handoverOkLiteral, handoverOkMarginAbove]; omega

/-- Finding (missing words): the words as printed would forbid operating at the maximum admissible
pressure, which art. 11 n.os 2-3 allow. An illustration of the slip, not a conflict between the two
articles. -/
theorem ligacao_literal_exclui_pressao_maxima (maop : Nat) (h : 0 < maop) :
    operatingPressureOk maop maop true = true ∧ handoverOkLiteral maop maop = false := by
  simp [operatingPressureOk, handoverOkLiteral]; omega

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 5 (vigor 1900-01-01). a) type A ≥ 10 m from the fence, b) halved
with masonry or earth protection; c) type B building walls ≥ 2 m; d) exterior non-buried components ≥ 2 m. -/
def prpFenceDistancesOk (t : PrpType) (stationToFence : Nat) (protection : Bool) (exteriorComponentsToFence : Nat) :
    Bool :=
  (match t with
   | .A => (if protection then 5000 else 10000) ≤ stationToFence
   | .B => 2000 ≤ stationToFence) &&
  2000 ≤ exteriorComponentsToFence

inductive WallMaterial where
  | plainConcrete
  | reinforcedConcrete
  | brick
  deriving DecidableEq, Repr

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 6 a) (vigor 1900-01-01). Minimum wall thickness of type-B
buildings: 0,20 m plain concrete, 0,15 m reinforced concrete, 0,44 m brick. -/
def minWallThickness : WallMaterial → Nat
  | .plainConcrete => 200
  | .reinforcedConcrete => 150
  | .brick => 440

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 6 c) (vigor 1900-01-01). Upper openings ≥ 10 % of plan area, plus
openings near the ground.
Source: Portaria 142/2011 [anexo] art. 23 n.º 6 d) (vigor 1900-01-01). Openings protected by metal mesh. -/
def ventilationOk (upperOpeningArea planArea : Nat) (groundOpenings meshProtected : Bool) : Bool :=
  planArea ≤ 10 * upperOpeningArea && groundOpenings && meshProtected

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 9 d) (vigor 1900-01-01). Downstream relief device: useful diameter
≥ 1/10 of the pipe diameter, set at most 110 % of the maximum service pressure. -/
def reliefDeviceOk (usefulDiameter pipeDiameter : Nat) (setPressure maxService : Nat) : Bool :=
  pipeDiameter ≤ 10 * usefulDiameter && 100 * setPressure ≤ 110 * maxService

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 9 e) (vigor 1900-01-01). Vent outlet «nunca inferior a 3 m ou 1 m
acima do telhado»: alternative reading (either suffices). Heights in mm above ground. -/
def ventHeightOkAlternative (h roof : Nat) : Bool := 3000 ≤ h || roof + 1000 ≤ h

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 9 e) (vigor 1900-01-01). Cumulative reading (both). -/
def ventHeightOkCumulative (h roof : Nat) : Bool := 3000 ≤ h && roof + 1000 ≤ h

theorem chamine_leituras_diferem :
    ventHeightOkAlternative 4000 5000 = true ∧ ventHeightOkCumulative 4000 5000 = false := by decide

/-- Source: Portaria 142/2011 [anexo] art. 23 n.º 10 (vigor 1900-01-01). a) no direct-flame heaters; b) boilers in
their own compartment with ≥ 30 min fire resistance; c) type A: boilers more than 15 m from outside buildings;
d) halved with protective walls kept at least 1,5 m from the equipment. -/
def heaterOk (t : PrpType) (directFlame : Bool) (fireResistanceMin : Nat) (boilerToBuildings : Nat)
    (protection : Bool) (protectionToEquipment : Nat) : Bool :=
  !directFlame && 30 ≤ fireResistanceMin &&
  (match t with
   | .B => true
   | .A => 15000 < boilerToBuildings || (protection && 1500 ≤ protectionToEquipment && 7500 < boilerToBuildings))

/-! ## Bends (art. 25, 41) -/

/-- Source: Portaria 142/2011 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). Mitred bends only exceptionally.
Source: Portaria 142/2011 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Forbidden when the hoop stress at maximum service
pressure is ≥ 40 % of SMYS or the angle exceeds 12º 30' (750 arc-minutes); welds 100 % NDT. -/
def mitredBendAllowed (hoopStress smys angleArcMin : Nat) (exceptional welds100NDT : Bool) : Bool :=
  exceptional && 100 * hoopStress < 40 * smys && angleArcMin ≤ 750 && welds100NDT

/-- Source: Portaria 142/2011 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Minimum cold-bend radius as a multiple of
the outside diameter: 20 for DN ≤ 200, 30 between DN 200 and DN 400, 40 for DN ≥ 400. -/
def minColdBendFactor (dn : Nat) : Nat := if dn ≤ 200 then 20 else if dn < 400 then 30 else 40

/-- Source: Portaria 142/2011 [anexo] art. 41 n.º 4 (vigor 1900-01-01). Ovality ≤ 2,5 % of OD; wrinkle depth < 1 % of
the peak distance.
Source: Portaria 142/2011 [anexo] art. 41 n.º 6 (vigor 1900-01-01). A bend test before work starts.
Source: Portaria 142/2011 [anexo] art. 41 n.º 7 (vigor 1900-01-01). No girth welds in the bend; straight length
≥ max(OD, 0,5 m) each side. -/
def coldBendOk (dn : Nat) (od radius ovality wrinkleDepth peakDistance straightEachSide : Nat)
    (testBendDone girthWeldInBend : Bool) : Bool :=
  minColdBendFactor dn * od ≤ radius && 1000 * ovality ≤ 25 * od && 100 * wrinkleDepth < peakDistance &&
  testBendDone && !girthWeldInBend && max od 500 ≤ straightEachSide

theorem fator_curva_monotono (a b : Nat) (h : a ≤ b) : minColdBendFactor a ≤ minColdBendFactor b := by
  unfold minColdBendFactor; split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## Corrosion protection (art. 27) -/

/-- Source: Portaria 142/2011 [anexo] art. 27 n.º 2 c) (vigor 1900-01-01). Coating dielectric strength: 5 kV plus
5 kV per mm of insulating layer, up to 25 kV. Thickness in µm, result in volts. -/
def requiredDielectricV (thicknessUm : Nat) : Nat := min 25000 (5000 + 5 * thicknessUm)

theorem rigidez_teto_4mm (t : Nat) (h : 4000 ≤ t) : requiredDielectricV t = 25000 := by
  unfold requiredDielectricV; omega

/-- Source: Portaria 142/2011 [anexo] art. 27 n.º 3 c) (vigor 1900-01-01). Instant-off pipe-to-soil potential vs
Cu/CuSO4 more negative than −850 mV, or −950 mV with sulphate-reducing bacteria. In mV. -/
def cpPotentialOk (offPotentialMv : Int) (sulphateReducingBacteria : Bool) : Bool :=
  if sulphateReducingBacteria then offPotentialMv < -950 else offPotentialMv < -850

/-- Source: Portaria 142/2011 [anexo] art. 27 n.º 1 b) (vigor 1900-01-01). Buried or submerged steel needs coating and
cathodic protection.
Source: Portaria 142/2011 [anexo] art. 27 n.º 1 c) (vigor 1900-01-01). CP may be dispensed for sections with an
efficient, defect-free coating, electrically isolated by insulating joints. -/
def cathodicProtectionRequired (buriedSteel efficientCoating isolatedByJoints noCoatingDefects : Bool) : Bool :=
  buriedSteel && !(efficientCoating && isolatedByJoints && noCoatingDefects)

/-! ## Pipes and joints (art. 30, 33) -/

/-- Source: Portaria 142/2011 [anexo] art. 30 n.º 2 b) (vigor 1900-01-01). Impact-test temperature: the design
temperature, at least 0 °C. -/
def impactTestTemp (designTempC : Int) : Int := max designTempC 0

/-- Source: Portaria 142/2011 [anexo] art. 30 n.º 2 d) (vigor 1900-01-01). Yield/tensile ratio ≤ 0,90.
Source: Portaria 142/2011 [anexo] art. 30 n.º 2 e) (vigor 1900-01-01). Weld hardness ≤ 350 HV 10.
Source: Portaria 142/2011 [anexo] art. 30 n.º 3 a) (vigor 1900-01-01). Test hoop stress between 95 % and 100 % SMYS.
Source: Portaria 142/2011 [anexo] art. 30 n.º 4 a) (vigor 1900-01-01). Hydraulic test pressure at most 210 bar. -/
def pipeFactoryTestsOk (yieldS tensileS hardnessHV testStress smys : Nat) (hydroTest : Nat) : Bool :=
  100 * yieldS ≤ 90 * tensileS && hardnessHV ≤ 350 && 95 * smys ≤ 100 * testStress && testStress ≤ smys &&
  hydroTest ≤ 210000

/-- Source: Portaria 142/2011 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Functional test.
Source: Portaria 142/2011 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Hydraulic test ≥ 5 min at ≥ 1,5 × design
pressure, without axial-compression end sealing.
Source: Portaria 142/2011 [anexo] art. 33 n.º 3 (vigor 1900-01-01). Dry, 1 min at ≥ 5000 V AC, no corona or
breakdown, leakage ≤ 2 mA; afterwards ≥ 0,1 MΩ at ≥ 500 V DC. -/
def insulatingJointOk (functionalTest : Bool) (hydroSeconds : Nat) (hydroP designP : Nat) (axialSealing : Bool)
    (acSeconds acVolts leakageMicroA : Nat) (corona : Bool) (resistanceOhm dcVolts : Nat) : Bool :=
  functionalTest && 300 ≤ hydroSeconds && 3 * designP ≤ 2 * hydroP && !axialSealing &&
  60 ≤ acSeconds && 5000 ≤ acVolts && !corona && leakageMicroA ≤ 2000 &&
  100000 ≤ resistanceOhm && 500 ≤ dcVolts

/-! ## Construction (art. 36, 39, 42, 49, 50) -/

/-- Source: Portaria 142/2011 [anexo] art. 36 n.º 3 (vigor 1900-01-01). Under overhead lines, barriers or signs at
least 10 m on each side of the line. -/
def overheadLineBarriersOk (underOverheadLine : Bool) (leftM rightM : Nat) : Bool :=
  !underOverheadLine || (10 ≤ leftM && 10 ≤ rightM)

/-- Source: Portaria 142/2011 [anexo] art. 39 n.º 1 (vigor 1900-01-01). At least 0,8 m from other infrastructures.
Source: Portaria 142/2011 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Otherwise a sleeve extending on each side at
least 1 m (gas above) or 3 m (gas below). -/
def proximityOk (dist : Nat) (sleeve gasAbove : Bool) (sleeveExtension : Nat) : Bool :=
  800 ≤ dist || (sleeve && (if gasAbove then 1000 else 3000) ≤ sleeveExtension)

/-- Source: Portaria 142/2011 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Parallel runs: distance between surfaces at
least the burial depth, unless a continuous barrier protects the gas pipe. -/
def parallelOk (dist depth : Nat) (barrier : Bool) : Bool := depth ≤ dist || barrier

/-- Source: Portaria 142/2011 [anexo] art. 42 n.º 3 (vigor 1900-01-01). Share of welds to inspect (%): 100 % in dense
areas, special constructions, aerial sections, tie-ins or after a defect; otherwise the EN 12732 minimum. -/
def weldInspectionPct (denseArea specialConstruction aerial tieIn defectFound : Bool) (en12732Min : Nat) : Nat :=
  if denseArea || specialConstruction || aerial || tieIn || defectFound then 100 else en12732Min

/-- Source: Portaria 142/2011 [anexo] art. 49 n.º 3 (vigor 1900-01-01). Horizontal boring with sleeve: bit diameter
at most 2 % above the pipe outside diameter. -/
def boringBitOk (withSleeve : Bool) (bit od : Nat) : Bool := !withSleeve || 100 * bit ≤ 102 * od

/-- Source: Portaria 142/2011 [anexo] art. 50 n.º 3 (vigor 1900-01-01). Directional drilling: radius ≥ 1000 DN unless
authorised by the design with admissible longitudinal stresses.
Source: Portaria 142/2011 [anexo] art. 50 n.º 5 a) (vigor 1900-01-01). Pilot-hole tolerance 2 m lateral, 1 m
vertical. -/
def directionalDrillingOk (dn : Nat) (radius : Nat) (authorisedByDesign : Bool) (lateralDev verticalDev : Nat) : Bool :=
  (1000 * dn ≤ radius || authorisedByDesign) && lateralDev ≤ 2000 && verticalDev ≤ 1000

/-! ## Tests (art. 52) -/

/-- Source: Portaria 142/2011 [anexo] art. 52 n.º 5 c) (vigor 1900-01-01). Antifreeze if ground temperature near the
pipe is below 2 °C (tenths of °C).
Source: Portaria 142/2011 [anexo] art. 52 n.º 5 e) (vigor 1900-01-01). Instruments of accuracy class at most 0,6 %
(tenths of %). -/
def testPreparationOk (groundTempDeciC : Int) (antifreeze : Bool) (accuracyClassDeciPct : Nat) : Bool :=
  (decide (20 ≤ groundTempDeciC) || antifreeze) && accuracyClassDeciPct ≤ 6

/-- Source: Portaria 142/2011 [anexo] art. 52 n.º 7 (vigor 1900-01-01). The category-3 conditions of quadro V do not
apply (unless the inspector decides otherwise) if the ground is at or below 0 °C, water is lacking, or relief forces
excessive sectioning. -/
def airTestCase (cat : Nat) (groundAtOrBelowZero noSuitableWater excessiveSectioning inspectorOverrides : Bool) :
    Bool :=
  cat == 3 && (groundAtOrBelowZero || noSuitableWater || excessiveSectioning) && !inspectorOverrides

/-- Source: Portaria 142/2011 [anexo] art. 52 n.º 8 (vigor 1900-01-01). In those cases, the strength test is with air
at 1,1 × the maximum service pressure.
Source: Portaria 142/2011 [anexo] art. 52 n.º 9 (vigor 1900-01-01). Strength tests last at least one hour.
Source: Portaria 142/2011 [anexo] art. 52 n.º 6 (vigor 1900-01-01). Otherwise the quadro V conditions (missing from
the DB: `quadroVOk`). -/
def strengthTestOk (airCase : Bool) (withAir : Bool) (p pms : Nat) (minutes : Nat) (quadroVOk : Bool) : Bool :=
  (if airCase then withAir && 10 * p == 11 * pms else quadroVOk) && 60 ≤ minutes

/-- Source: Portaria 142/2011 [anexo] art. 52 n.º 10 (vigor 1900-01-01). c) after an air/gas strength test, tightness
with the same fluid at the maximum service pressure; b) with water, within the quadro V water limits; d) 24 h after
temperature stabilisation, reducible with the inspector's acceptance. -/
def tightnessTestOk (strengthWithGas sameFluid : Bool) (p pms : Nat) (withWater waterLimitsOk : Bool)
    (hours : Nat) (reductionAccepted : Bool) : Bool :=
  (!strengthWithGas || (sameFluid && p == pms)) && (!withWater || waterLimitsOk) &&
  (24 ≤ hours || reductionAccepted)

/-- Source: Portaria 142/2011 [anexo] art. 52 n.º 11 d) (vigor 1900-01-01). Short prefabricated sections: prior
strength test holding at least the test pressure for four hours. -/
def preTestOk (p testP : Nat) (hours : Nat) : Bool := testP ≤ p && 4 ≤ hours

end Law.Acts.Portaria_142_2011.P013
