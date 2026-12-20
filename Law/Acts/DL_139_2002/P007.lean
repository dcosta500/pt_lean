import Law.Common

/-!
# DL 139/2002 (Regulamento de Segurança dos Estabelecimentos de Fabrico e de Armazenagem de Produtos
Explosivos), batch 007

## Articles formalized
* [decreto] 6: entry into force 60 days after publication (DR 2002-05-17), without prejudice to art. 3.º
  (whose one-year caducidade period runs from publication, read from the DB in this session).
* [anexo] 9: paiol; provisional paióis and their maximum periods (6 months / 2 years / strictly necessary);
  movable empty provisional paióis; mobile provisional paióis only for transport fixed paiol -> site.
* [anexo] 10 + 16: paiolim kinds and their maximum net active-matter quantities; licensed lotação (16 n.º 1).
* [anexo] 15: special cases for safety distances (column substitutions, 60 % rule for division 1.5 with the
  table minimum kept, igloo paióis, table III inside service zones, grouping of auxiliary constructions,
  offices / intermediate and auxiliary paiolins / laboratories treated as fabrication-line buildings).
* [anexo] 20: stacking (pallets >= 5 cm, piles >= 1 m apart, >= 60 cm from walls and ceilings, reduction to 5 cm,
  base of the top layer <= 160 cm in paióis).
* [anexo] 23: traveses (mandatory for fabrication lines unless dispensed; crown >= 1 m; base gap >= 1 m;
  height above the protected building, or only up to the outer walls for authorised storage-zone paióis).
* [anexo] 26: compartmentation in cells (strong walls >= 30 cm protruding 1 m, rebar A400 >= 12 mm, mesh
  <= 30 cm, concrete >= B30; distances from the largest cell lotação).
* [anexo] 29: distances to overhead lines and antennas (tables VI / VII as parameters, 40 m, 20 m).
* [anexo] 45: coima frames for every número; the lotação-excess tiers of n.º 5.
* [anexo] 46: accessory sanctions and their two-year ceilings.
* [anexo] 49: when the Comissão de Explosivos opinion is mandatory.
* [anexo] 50: distribution of the coima proceeds 10 / 30 / 60 %.

## Modelling choices and readings
* Quantities are naturals: grams of net active matter, centimetres, months, euros (coima frames).
  Proceeds (art. 50) are in cents; the two first shares are floored and the State receives the remainder.
* The safety-distance tables I-III, VI and VII are not in this batch; they are parameters.
* Judgment facts ("devidamente justificados", "adequada", "eficaz", "cerca de 5 cm", "juízo de carácter
  técnico") are `Bool` inputs.
* Art. 9 n.º 3 lists provisional cases "designadamente": other justified cases are allowed (`other`), with no
  ceiling stated in the text.
* Art. 16 n.º 2 c): a commerce paiolim is checked against both caps (50 kg free-use pyrotechnics, 100 000
  cartridges / light ammunition); its other contents have no statutory cap there, only the licensed lotação.
* Art. 26 n.º 3 «espessuras de, pelo menos, 30 cm ou 60 cm»: which of the two applies is not stated; the
  30 cm floor is enforced and the choice is a `Bool` input.
* Art. 45 n.º 5: excess = occupancy - permitted; "excedida em 10% ou menos" is `10*excess <= permitted`, etc.

## Findings
* `excess20_both_tiers`, `excess20_frames_differ`: depends on the reading. Art. 45 n.º 5 b) applies
  «se a lotação for excedida em mais de 10% e até 20% do valor permitido» and c) «se a lotação for
  excedida em 20% ou mais do valor permitido». No rule was found in the act that says which one
  prevails.
  - «até 20%» includes the 20 %, the ordinary meaning: an excess of exactly 20 %, and only that one,
    falls under both, with different frames (250-2 500 / 1 000-25 000 EUR and 500-3 700 /
    2 000-40 000 EUR);
  - c), which names the 20 % directly, fixes the limit, and «até 20%» stops short of it: a single
    tier applies. No defect.

## Notes (not findings)
* Art. 45 n.ºs 3 and 9 both punish art. 22 n.ºs 1-2, with identical frames (`n3_n9_same_frame`): redundant.
* Art. 45 n.º 11 refers to «as normas referidas no número anterior» (art. 24 n.ºs 5-10); its wording is garbled
  but it is read as a privileged frame when the effect results from deficient maintenance, hygiene or cleaning.
* Art. 45 n.º 21 punishes the remaining infractions only when danger or grave compromise results; without it, a
  breach of e.g. art. 23 or 26 carries no coima. A policy choice.
* All singular maxima are <= 3 700 EUR and all colectiva maxima <= 40 000 EUR (`frame_max`).
* Art. 15 n.º 4 lists division 1.5 but gives it no column; n.º 5 confines pure 1.5 paióis to the n.º 3
  reduction (`igloo_no_column_for_15`). Dead mention, harmless.
* Art. 50 shares sum to 100 % (`proceeds_sum`).

## Left out
Definitions with no computable content (art. 9 n.ºs 1-2, 10 n.º 1), the tables themselves, art. 23 n.ºs 1-2, 5,
10-12 beyond the `Bool` material / authorisation inputs, the RSIEE regime reserved by art. 45 n.º 13.
-/

namespace Law.Acts.DL_139_2002.P007

open Law

/-! ## [decreto] art. 6 — entry into force -/

/-- Publication date of DL 139/2002 (DR n.º 114/2002, Série I-A). -/
def publication : Date := ⟨2002, 5, 17⟩

/-- Source: DL 139/2002 [decreto] art. 6 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce (pub : Date) : Date := pub.addDays 60

/-- Source: DL 139/2002 [decreto] art. 3 n.º 1 (vigor 2005-05-24). Day on which the art. 3 one-year caducidade
period ends (counted from publication; kept by art. 6 «sem prejuízo»), as a day number. -/
def caducidadeEndDay (pub : Date) : Nat := (Date.mk (pub.y + 1) pub.m pub.d).toDays

theorem entry_into_force_2002 : entryIntoForce publication = ⟨2002, 7, 16⟩ := by decide +kernel

/-- The art. 3 period runs from publication, so it was already 60 days advanced when the Regulamento entered
into force: only about 10 months remained after entry into force. -/
theorem caducidade_after_entry :
    (entryIntoForce publication).toDays + 305 = caducidadeEndDay publication := by decide +kernel

/-! ## [anexo] art. 9 — paióis -/

inductive ProvCase | trade | works | pyro | other
  deriving DecidableEq, Repr

/-- Request for a provisional paiol. `needMonths` is the period that follows from the arrival / dispatch
date (a), the foreseeable duration of the works (b) or what the event strictly needs (c). -/
structure ProvRequest where
  case : ProvCase
  justified : Bool
  keepsSafety : Bool
  months : Nat
  needMonths : Nat

/-- Source: DL 139/2002 [anexo] art. 9 n.º 3 a)-c) (vigor 1900-01-01). Ceiling, in months, per case. -/
def provCeiling : ProvCase → Option Nat
  | .trade => some 6
  | .works => some 24
  | .pyro => none
  | .other => none

/-- Source: DL 139/2002 [anexo] art. 9 n.º 3 (vigor 1900-01-01). A provisional paiol is allowed when justified,
safe, for no longer than the need, and within the case ceiling. -/
def provisionalAllowed (r : ProvRequest) : Bool :=
  r.justified && r.keepsSafety && decide (r.months ≤ r.needMonths) &&
    match provCeiling r.case with
    | some c => decide (r.months ≤ c)
    | none => true

/-- The 2-year ceiling binds even when the works last longer. -/
theorem works_ceiling_binds (need m : Nat) (h : 24 < m) :
    provisionalAllowed ⟨.works, true, true, m, need⟩ = false := by
  simp [provisionalAllowed, provCeiling]; omega

/-- Source: DL 139/2002 [anexo] art. 9 n.ºs 4-5 (vigor 1900-01-01). A provisional paiol may be moved only when
empty to a safe place; a mobile one only for transport from a fixed supplying paiol to the site of use. -/
def provisionalMoveAllowed (fixedBuilt empty destSafe mobile fromFixedToSite : Bool) : Bool :=
  (fixedBuilt && empty && destSafe) || (mobile && fromFixedToSite)

/-! ## [anexo] arts. 10 and 16 — paiolins -/

inductive PaiolimKind | auxiliary | intermediate | commerce | use
  deriving DecidableEq, Repr

structure PaiolimLoad where
  kind : PaiolimKind
  netGrams : Nat            -- net active matter held
  pyroFreeGrams : Nat       -- commerce: free-use pyrotechnics
  cartridges : Nat          -- commerce: hunting cartridges / light ammunition (units)
  dailyNeedGrams : Nat      -- strictly needed for the daily production (auxiliary)
  dailyProductionGrams : Nat -- one day's production (intermediate)
  licensedGrams : Nat       -- lotação attributed by the licensing authority

/-- Source: DL 139/2002 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Statutory cap per paiolim kind
(also art. 10 n.º 3: an intermediate paiolim holds at most one day of laboração). -/
def paiolimStatutoryOk (p : PaiolimLoad) : Bool :=
  match p.kind with
  | .auxiliary => decide (p.netGrams ≤ p.dailyNeedGrams)
  | .intermediate => decide (p.netGrams ≤ p.dailyProductionGrams)
  | .commerce => decide (p.pyroFreeGrams ≤ 50000) && decide (p.cartridges ≤ 100000)
  | .use => decide (p.netGrams ≤ 100000)

/-- Source: DL 139/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Within the licensed lotação and the
statutory cap. -/
def paiolimWithinLimits (p : PaiolimLoad) : Bool :=
  decide (p.netGrams ≤ p.licensedGrams) && paiolimStatutoryOk p

/-- Source: DL 139/2002 [anexo] art. 10 n.ºs 2 and 4 (vigor 1900-01-01). Fixed paiolins serve fabrication
(auxiliary), commerce or final use; mobile ones serve transport or final use. -/
def paiolimPurposeOk (mobile : Bool) (k : PaiolimKind) (transport : Bool) : Bool :=
  if mobile then transport || k == .use else true

/-- A licence cannot raise a use paiolim above 100 kg. -/
theorem use_cap_overrides_licence (p : PaiolimLoad) (hk : p.kind = .use) (h : 100000 < p.netGrams) :
    paiolimWithinLimits p = false := by
  simp [paiolimWithinLimits, paiolimStatutoryOk, hk]; intro; omega

/-! ## [anexo] art. 15 — special cases for safety distances -/

/-- Columns of the safety-distance tables. -/
inductive Col | d11sem | d11com | d12 | d13semInc | d13comInc | d13col1 | d13col2 | d15
  deriving DecidableEq, Repr

/-- Product classes as used in art. 15. -/
inductive Div | d11sem | d11com | d12inc | d13inc | d12 | d15
  deriving DecidableEq, Repr

/-- Source: DL 139/2002 [anexo] art. 15 n.ºs 1-2 (vigor 1900-01-01). Column to use when design or natural
obstacles effectively reduce projections (`reduced`). -/
def reducedColumn (d : Div) (reduced : Bool) : Option Col :=
  if !reduced then none else
  match d with
  | .d11com => some .d11sem
  | .d12inc | .d13inc => some .d13semInc
  | _ => none

/-- Source: DL 139/2002 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Division 1.5 in tables I-III: 60 % of the
1.1-sem-projecções value, never below the table minimum. -/
def dist15 (value11sem tableMin : Nat) : Nat := max (value11sem * 60 / 100) tableMin

/-- Source: DL 139/2002 [anexo] art. 15 n.ºs 4-5 (vigor 1900-01-01). Table I column for igloo / earth-covered
(>= 2 m, i.e. 200 cm) paióis without initiators or other highly sensitive explosives. -/
def iglooColumn (d : Div) (resistsBlast : Bool) (earthCm : Nat) (noInitiators : Bool) : Option Col :=
  if (resistsBlast || decide (200 ≤ earthCm)) && noInitiators then
    match d with
    | .d11sem | .d12 => some .d13col1
    | .d11com => some .d13col2
    | _ => none
  else none

theorem igloo_no_column_for_15 (r : Bool) (e : Nat) (n : Bool) : iglooColumn .d15 r e n = none := by
  cases r <;> cases n <;> simp [iglooColumn]

/-- The 60 % rule never lowers the distance below the table minimum. -/
theorem dist15_ge_min (v m : Nat) : m ≤ dist15 v m := Nat.le_max_right _ _

inductive Building | fabLine | storage | office | paiolimIntermediate | paiolimAuxiliary | laboratory
  | serviceZone | auxiliaryConstruction
  deriving DecidableEq, Repr

/-- Source: DL 139/2002 [anexo] art. 15 n.º 9 (vigor 1900-01-01). Offices of technical staff in the fabrication
zone, intermediate and auxiliary paiolins and laboratories count as fabrication-line buildings. -/
def distanceClass (b : Building) (officeInFabZone : Bool) : Building :=
  match b with
  | .paiolimIntermediate | .paiolimAuxiliary | .laboratory => .fabLine
  | .office => if officeInFabZone then .fabLine else .office
  | x => x

/-- Source: DL 139/2002 [anexo] art. 15 n.º 6 (vigor 1900-01-01). Buildings inside general-services zones use
table III (identifier 3) towards explosive buildings. -/
def tableFor (b : Building) (defaultTable : Nat) : Nat :=
  if b == .serviceZone then 3 else defaultTable

/-- Source: DL 139/2002 [anexo] art. 15 n.ºs 7-8 (vigor 1900-01-01). Lotação for distance purposes of a building
grouped with neighbouring auxiliary constructions that also hold explosives. -/
def groupedLotacao (building : Nat) (auxWithExplosives : List Nat) : Nat :=
  building + auxWithExplosives.foldl (· + ·) 0

/-! ## [anexo] art. 20 — stacking -/

structure Stacking where
  palletCm : Nat
  pileGapCm : Nat
  wallGapCm : Nat
  ceilingGapCm : Nat
  topLayerBaseCm : Nat
  isPaiol : Bool
  reductionAuthorised : Bool
  noAccessNeeded : Bool
  fixedPaiolim : Bool

/-- Source: DL 139/2002 [anexo] art. 20 (vigor 1900-01-01). Pallets >= 5 cm, piles >= 1 m apart, >= 60 cm from
walls (or >= 5 cm when an authorised reduction applies) and ceilings; in paióis top-layer base <= 160 cm. -/
def stackingOk (s : Stacking) : Bool :=
  let wallMin := if s.reductionAuthorised && (s.noAccessNeeded || s.fixedPaiolim) then 5 else 60
  decide (5 ≤ s.palletCm) && decide (100 ≤ s.pileGapCm) && decide (wallMin ≤ s.wallGapCm) &&
    decide (60 ≤ s.ceilingGapCm) && (!s.isPaiol || decide (s.topLayerBaseCm ≤ 160))

/-! ## [anexo] art. 23 — traveses -/

/-- Source: DL 139/2002 [anexo] art. 23 n.ºs 3-4 (vigor 1900-01-01). Travesamento is mandatory for
fabrication-line buildings unless expressly dispensed (e.g. effective natural obstacles). -/
def travesRequired (fabLine dispensed : Bool) : Bool := fabLine && !dispensed

structure Traves where
  crownCm : Nat
  baseGapCm : Nat
  heightCm : Nat
  buildingHeightCm : Nat
  interceptsTopLine : Bool
  storagePaiol : Bool
  lowHeightAuthorised : Bool
  outerWallCm : Nat
  materialOk : Bool

/-- Source: DL 139/2002 [anexo] art. 23 n.ºs 6-9, 11 (vigor 1900-01-01). Crown >= 1 m, base gap >= 1 m, height
above the building and intercepting the line between building tops, or, for an authorised storage-zone paiol,
at least up to its outer walls; suitable material. -/
def travesOk (t : Traves) : Bool :=
  let heightOk :=
    if t.storagePaiol && t.lowHeightAuthorised then decide (t.outerWallCm ≤ t.heightCm)
    else decide (t.buildingHeightCm < t.heightCm) && t.interceptsTopLine
  decide (100 ≤ t.crownCm) && decide (100 ≤ t.baseGapCm) && heightOk && t.materialOk

/-! ## [anexo] art. 26 — compartmentation in cells -/

structure Cells where
  lotacoes : List Nat
  wallCm : Nat
  protrusionCm : Nat
  thicknessChoiceOk : Bool   -- n.º 3: 30 or 60 cm as needed
  rebarMm : Nat
  meshCm : Nat
  bothFaces : Bool
  coverAbout5 : Bool
  concreteClass : Nat        -- B30 = 30

/-- Source: DL 139/2002 [anexo] art. 26 n.ºs 2-3, 5 (vigor 1900-01-01). Strong-wall requirements. -/
def cellsWallsOk (c : Cells) : Bool :=
  decide (2 ≤ c.lotacoes.length) && decide (30 ≤ c.wallCm) && decide (100 ≤ c.protrusionCm) &&
    (decide (c.lotacoes.length ≤ 2) || c.thicknessChoiceOk) &&
    decide (12 ≤ c.rebarMm) && decide (c.meshCm ≤ 30) && c.bothFaces && c.coverAbout5 &&
    decide (30 ≤ c.concreteClass)

/-- Source: DL 139/2002 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Lotação on which distances are computed:
the largest cell. -/
def cellsDistanceBasis (c : Cells) : Nat := c.lotacoes.foldl max 0

theorem foldl_max_le_sum (l : List Nat) (a b : Nat) (h : a ≤ b) : l.foldl max a ≤ l.foldl (· + ·) b := by
  induction l generalizing a b with
  | nil => simpa using h
  | cons x xs ih => simp only [List.foldl]; apply ih; omega

/-- Compartmentation never computes distances on more than the whole building's lotação. -/
theorem cells_basis_le_total (c : Cells) : cellsDistanceBasis c ≤ c.lotacoes.foldl (· + ·) 0 :=
  foldl_max_le_sum _ 0 0 (Nat.le_refl 0)

/-! ## [anexo] art. 29 — overhead lines and antennas -/

inductive LineKind | antenna | highVoltage | lowVoltageBare | lowVoltageSheathed | telecom
  deriving DecidableEq, Repr

/-- Source: DL 139/2002 [anexo] art. 29 n.ºs 1-3 (vigor 1900-01-01). Minimum distance (m) from an explosive
building; tables VI and VII as parameters; telecom lines may go down to 20 m. -/
def minLineDistance (tabVI tabVII : Nat) : LineKind → Option Nat
  | .antenna => some tabVI
  | .highVoltage => some tabVII
  | .lowVoltageBare => some 40
  | .telecom => some 20
  | .lowVoltageSheathed => none

/-- Source: DL 139/2002 [anexo] art. 29 n.º 4 (vigor 1900-01-01). An electric firing line respects tables VI and
VII towards antennas and high-voltage lines. -/
def firingLineOk (tabVI tabVII distAntenna distHV : Nat) : Bool :=
  decide (tabVI ≤ distAntenna) && decide (tabVII ≤ distHV)

/-! ## [anexo] art. 45 — coimas -/

inductive Who | singular | colectiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def fr (w : Who) (s1 s2 c1 c2 : Nat) : Frame :=
  match w with
  | .singular => ⟨s1, s2⟩
  | .colectiva => ⟨c1, c2⟩

/-- The números (and alíneas) of art. 45. -/
inductive Para
  | n1 | n2 | n3 | n4 | n5a | n5b | n5c | n6a | n6b | n6c | n7a | n7b | n8 | n9 | n10 | n11
  | n12a | n12b | n13 | n14 | n15 | n16a | n16b | n17 | n18 | n19 | n20 | n21
  deriving DecidableEq, Repr

/-- Source: DL 139/2002 [anexo] art. 45 n.ºs 1-21 (vigor 1900-01-01). Coima frame in euros. -/
def frame : Para → Who → Frame
  | .n1, w => fr w 100 1000 500 10000
  | .n2, w => fr w 300 3000 1500 30000
  | .n3, w => fr w 200 2000 1000 20000
  | .n4, w => fr w 200 2000 1000 20000
  | .n5a, w => fr w 100 1000 500 10000
  | .n5b, w => fr w 250 2500 1000 25000
  | .n5c, w => fr w 500 3700 2000 40000
  | .n6a, w => fr w 200 2000 1000 20000
  | .n6b, w => fr w 100 1000 500 10000
  | .n6c, w => fr w 300 3000 1500 30000
  | .n7a, w => fr w 300 3000 1500 30000
  | .n7b, w => fr w 200 2000 1000 20000
  | .n8, w => fr w 100 1000 500 10000
  | .n9, w => fr w 200 2000 1000 20000
  | .n10, w => fr w 200 2000 1000 20000
  | .n11, w => fr w 100 1000 500 10000
  | .n12a, w => fr w 300 3000 1500 30000
  | .n12b, w => fr w 200 2000 1000 20000
  | .n13, w => fr w 200 2000 1000 20000
  | .n14, w => fr w 200 2000 1000 20000
  | .n15, w => fr w 100 1000 500 10000
  | .n16a, w => fr w 100 1000 500 10000
  | .n16b, w => fr w 300 3000 1500 30000
  | .n17, w => fr w 200 2000 1000 20000
  | .n18, w => fr w 100 1000 500 10000
  | .n19, w => fr w 300 3000 1500 30000
  | .n20, w => fr w 200 2000 1000 20000
  | .n21, w => fr w 100 3700 1000 40000

/-- Source: DL 139/2002 [anexo] art. 45 n.ºs 10-11, 21 (vigor 1900-01-01). Applicable número for a breach of
art. 24 n.ºs 5-10 (n.º 11 when caused by deficient maintenance, hygiene or cleaning), and the residual n.º 21,
which applies only when danger or grave compromise of safety results. -/
def art24Para (deficientMaintenance : Bool) : Para := if deficientMaintenance then .n11 else .n10

def residualPara (danger : Bool) : Option Para := if danger then some .n21 else none

/-- Source: DL 139/2002 [anexo] art. 45 n.ºs 15, 17, 18, 20 (vigor 1900-01-01). Subsidiary frames give way to a
higher applicable coima. -/
def subsidiary (own : Frame) (higher : Option Frame) : Frame :=
  match higher with
  | some f => if own.hi < f.hi then f else own
  | none => own

theorem frame_nonempty (p : Para) (w : Who) : (frame p w).lo ≤ (frame p w).hi := by
  cases p <;> cases w <;> decide

theorem frame_colectiva_higher (p : Para) :
    (frame p .singular).lo ≤ (frame p .colectiva).lo ∧ (frame p .singular).hi ≤ (frame p .colectiva).hi := by
  cases p <;> decide

theorem frame_max (p : Para) : (frame p .singular).hi ≤ 3700 ∧ (frame p .colectiva).hi ≤ 40000 := by
  cases p <;> decide

theorem n3_n9_same_frame (w : Who) : frame .n3 w = frame .n9 w := by cases w <;> rfl

/-! ### n.º 5 — excess of lotação -/

/-- Source: DL 139/2002 [anexo] art. 45 n.º 5 a) (vigor 1900-01-01). Excess of 10 % or less. -/
def tierA (permitted occ : Nat) : Prop := permitted < occ ∧ (occ - permitted) * 10 ≤ permitted

/-- Source: DL 139/2002 [anexo] art. 45 n.º 5 b) (vigor 1900-01-01). Excess above 10 % and up to 20 %. -/
def tierB (permitted occ : Nat) : Prop := permitted < (occ - permitted) * 10 ∧ (occ - permitted) * 5 ≤ permitted

/-- Source: DL 139/2002 [anexo] art. 45 n.º 5 c) (vigor 1900-01-01). Excess of 20 % or more. -/
def tierC (permitted occ : Nat) : Prop := permitted < occ ∧ permitted ≤ (occ - permitted) * 5

/-- Every excess falls in at least one tier: no gap. -/
theorem tiers_cover (p o : Nat) (h : p < o) : tierA p o ∨ tierB p o ∨ tierC p o := by
  unfold tierA tierB tierC; omega

/-- Tiers a) and b) are disjoint. -/
theorem tierA_B_disjoint (p o : Nat) : ¬ (tierA p o ∧ tierB p o) := by unfold tierA tierB; omega

/-- Finding that depends on the reading: if «até 20%» includes the 20 %, tiers b) and c) overlap,
and only at an excess of exactly 20 %. No defect if c) alone covers that point. -/
theorem excess20_both_tiers (p o : Nat) : (tierB p o ∧ tierC p o) ↔ (0 < p ∧ (o - p) * 5 = p) := by
  unfold tierB tierC; omega

/-- E.g. 120 kg in a 100 kg unit: both b) and c). -/
example : tierB 100 120 ∧ tierC 100 120 := by unfold tierB tierC; omega

/-- The frames of tiers b) and c) differ, so the overlap at 20 % matters. -/
theorem excess20_frames_differ (w : Who) : frame .n5b w ≠ frame .n5c w := by cases w <;> decide

/-! ## [anexo] art. 46 — accessory sanctions -/

inductive Accessory
  | forfeiture
  | interdictionTechManager (months : Nat)
  | tenderBan
  | closureUntilCorrected
  | suspension (months : Nat)

/-- Source: DL 139/2002 [anexo] art. 46 (vigor 1900-01-01). Accessory sanctions go with a coima; interdiction
of the responsável técnico and suspension of licences last at most two years. -/
def accessoryValid (withCoima : Bool) : Accessory → Bool
  | .interdictionTechManager m => withCoima && decide (m ≤ 24)
  | .suspension m => withCoima && decide (m ≤ 24)
  | _ => withCoima

/-! ## [anexo] art. 49 — opinion of the Comissão de Explosivos -/

/-- Source: DL 139/2002 [anexo] art. 49 (vigor 1900-01-01). The opinion is mandatory when the coima or
accessory sanction presupposes a technical judgment on danger or compromised safety; otherwise it may be
requested. -/
def opinionMandatory (technicalJudgment : Bool) : Bool := technicalJudgment

def opinionObtainedOk (technicalJudgment obtained : Bool) : Bool :=
  !opinionMandatory technicalJudgment || obtained

/-! ## [anexo] art. 50 — proceeds -/

/-- Source: DL 139/2002 [anexo] art. 50 (vigor 1900-01-01). Shares (cents) of the entity that drew up the auto
de notícia (10 %), the entity that applied the coima (30 %) and the State (60 %, here the remainder). -/
def proceeds (amount : Nat) : Nat × Nat × Nat :=
  let a := amount * 10 / 100
  let b := amount * 30 / 100
  (a, b, amount - a - b)

theorem proceeds_sum (x : Nat) : (proceeds x).1 + (proceeds x).2.1 + (proceeds x).2.2 = x := by
  simp only [proceeds]; omega

theorem proceeds_state_ge (x : Nat) : x * 60 / 100 ≤ (proceeds x).2.2 := by
  simp only [proceeds]; omega

end Law.Acts.DL_139_2002.P007
