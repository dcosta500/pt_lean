import Law.Common

/-!
# DR 90/1984 — Regulamento de Segurança de Redes de Distribuição de Energia Eléctrica em Baixa Tensão, batch 027

## Articles formalized ([anexo])
109 (LV and 2nd-class HV lines on common supports), 110 (LV / bare telecom lines on different supports),
112 (LV / insulated telecom lines on the same surface), 115 (underground road crossings), 117 (underground
railway crossings), 118 (LV / HV underground cables), 119 (LV / telecom underground cables), 120 (gas,
water and sewer pipes), 121 (lightning conductors of buildings), 124 (school, sports, recreational and camping
grounds), 134 (earthing of the neutral), 135 (indirect contacts), 136 (global neutral earth resistance),
139 (earthing conductor sections), 147 (insulated earthing conductors), 148 (electrode burial depth),
149 (electrode contact surface), 153 (extra neutral earthing, Capítulo XV), 155 (neutral earth resistance,
Capítulo XV), 156 (5 s fault clearing), 157 (provisional installations), 162 (inspection periodicity).

Triaged: art. 130 (decisive formula "ver documento original"), art. 167 (live work: wholly judgment).

## Modelling choices and readings
* Lengths in centimetres (`Nat`), long lengths (network length) in metres, sections in mm², resistances in
  tenths of an ohm (`deciohm`), voltages in kV, times in seconds, forces in daN, periods in years.
* Judgment conditions ("casos devidamente justificados", "sempre que possível", "risco de ... tensões de passo
  perigosas", "sem custos exagerados") are `Bool` inputs. Compliance with other articles (art. 56 n.º 2,
  art. 93 n.os 2 e 3, the HV line regulation, the earthing rules) is an opaque `Bool` input; nothing about
  their content is assumed.
* Art. 109 n.º 1 b): required gap = max(HV conductor spacing, 2 m).
* Art. 115 n.º 3: "com um mínimo correspondente ao diâmetro de 100 mm" is read as an inner diameter of at
  least 100 mm, cumulative with the 3× rule on cross-section areas (the caller supplies the inner area).
* Art. 121 n.º 3: distance (m) ≥ R (Ω) / 5, kept exact with d in cm and R in deciohm as d_cm ≥ 2·R_dΩ.
* Art. 162: the due date keeps the day and month of the last inspection (a 29 February date is the caller's
  concern).
* Art. 134 n.º 2 b): modelled on one main line as the list of distances between successive earthing points
  (from the transformer station to the end); each must be ≤ 300 m.
* Art. 155: "10 Ω em cada quilómetro ou fracção" read as: the line is split into stretches of at most 1 km and
  the neutral earth resistance of each stretch is ≤ 10 Ω.

## Notes (not findings)
* Art. 155 (global ≤ 5 Ω) is stricter than art. 136 (global ≤ 10 Ω); where both apply the stricter governs
  (`art155_implies_art136`). Likewise art. 121 n.º 5 allows a combined lightning/network earth up to 10 Ω, which
  art. 155 tightens to 5 Ω where it applies (`combined_earth_art121_not_enough_for_art155`).
* Art. 134 n.º 3 (≥ 1 earth per 1000 m) never binds on a main line already meeting n.º 2 b) (≤ 300 m stretches):
  `spacing_rule_implies_density_rule`. It only adds something for networks counted as a whole.
* Art. 153 n.º 1 adds an end-of-line earth for main lines of 200–300 m that art. 134 n.º 2 b) alone would not
  require (`art153_adds_for_200_to_300m`).
* Art. 119 b) (telecom: separation below 0,40 m) is stricter than art. 118 a) (HV cables: below 0,25 m):
  a LV cable at 0,30 m needs a partition from a telecom cable but not from an HV cable
  (`telecom_separation_stricter_than_hv`). A design choice, not an inconsistency.
* Art. 121 n.º 6 refers to "n.os 2 e 3 ... naqueles apoios", but n.º 2 speaks of conductors, not supports;
  the evident target is the supports of n.os 3 and 4. Art. 134 n.º 5 bans neutral earthing on supports near
  lightning conductors anyway, so nothing changes.
* Art. 120: the DB text has a) b) without a "1 -" before "2 -" (DB/numbering artefact).
* Art. 149 n.º 3: quadro 14.1 (minimum electrode dimensions) is not in the DB; only the n.º 2 surface
  minimum and the n.º 4 equivalence are encoded.

## Findings
None.

## Left out
Art. 130 (formula image), art. 167 (judgment). Commentaries ("Comentário") are not operative and are not
encoded, except where noted.
-/

namespace Law.Acts.DR_90_1984.P027

/-! ## Art. 109 — LV and HV (2nd class) lines on common supports -/

/-- Kind of the LV conductors. -/
inductive LvConductor where
  | bare
  | insulated   -- insulated, self-supporting or messenger-suspended cables (incl. "torçada")
  deriving Repr, DecidableEq

/-- Inputs for art. 109 n.º 1 (HV line in bare conductors). -/
structure CommonSupportBare where
  justifiedAndAccepted : Bool
  lvBelowHv : Bool
  /-- distance between the nearest conductors of the two lines, cm -/
  gapCm : Nat
  /-- spacing between the HV line's own conductors, cm -/
  hvSpacingCm : Nat
  lv : LvConductor
  /-- bare LV: insulators' short-duration wet power-frequency withstand, kV -/
  insulatorWithstandKV : Nat
  /-- insulated LV: dielectric test voltage the insulation / sheath withstands, kV -/
  insulationTestKV : Nat
  /-- insulation test matches the conductor type -/
  testMatchesType : Bool
  warningDeviceEachSupport : Bool
  deriving Repr

/-- Source: DR 90/1984 [anexo] art. 109 n.º 1 b) (vigor 1900-01-01). Minimum gap: the HV conductor spacing, at least 2 m (cm). -/
def art109MinGap (hvSpacingCm : Nat) : Nat := max hvSpacingCm 200

/-- Source: DR 90/1984 [anexo] art. 109 n.º 1 (vigor 1900-01-01). LV and bare-conductor 2nd-class HV on common supports: only if justified and accepted, and a)–e) all met. -/
def art109n1Ok (s : CommonSupportBare) : Bool :=
  s.justifiedAndAccepted && s.lvBelowHv && art109MinGap s.hvSpacingCm ≤ s.gapCm &&
  (match s.lv with
   | .bare => 6 ≤ s.insulatorWithstandKV
   | .insulated => s.testMatchesType && 6 ≤ s.insulationTestKV) &&
  s.warningDeviceEachSupport

/-- Inputs for art. 109 n.º 2 (HV line in insulated cable). -/
structure CommonSupportCable where
  lv : LvConductor
  insulatorWithstandKV : Nat
  insulationTestKV : Nat
  testMatchesType : Bool
  /-- withstand of the element insulating the HV cable's tensioner from the support, kV -/
  tensionerInsulationKV : Nat
  conductiveSupport : Bool
  deriving Repr

/-- Source: DR 90/1984 [anexo] art. 109 n.º 2 (vigor 1900-01-01). LV with 2nd-class HV in insulated cable on common supports: at least one of a) (n.º 1 c)/d) levels), b) tensioner insulated at 6 kV, c) non-conductive support. -/
def art109n2Ok (s : CommonSupportCable) : Bool :=
  (match s.lv with
   | .bare => 6 ≤ s.insulatorWithstandKV
   | .insulated => s.testMatchesType && 6 ≤ s.insulationTestKV) ||
  6 ≤ s.tensionerInsulationKV || !s.conductiveSupport

/-- Source: DR 90/1984 [anexo] art. 109 n.º 3 (vigor 1900-01-01). LV lines feeding signalling of HV supports follow the HV line regulation (opaque input). -/
def art109n3Ok (complyHvLineRegulation : Bool) : Bool := complyHvLineRegulation

/-- Under n.º 1 the two lines are always at least 2 m apart, whatever the HV spacing. -/
theorem art109_gap_at_least_2m (s : CommonSupportBare) (h : art109n1Ok s = true) : 200 ≤ s.gapCm := by
  simp only [art109n1Ok, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 := h.1.1.1.2
  have h2 : 200 ≤ art109MinGap s.hvSpacingCm := Nat.le_max_right _ _
  omega

/-! ## Arts. 110 and 112 — LV and telecom lines -/

/-- Source: DR 90/1984 [anexo] art. 110 n.º 1 (vigor 1900-01-01). Bare telecom line on different supports: min 1 m, reducible to 0,30 m if LV is above and its fixing points are ≤ 2 m apart (cm). -/
def art110MinGap (lvAbove : Bool) (fixingSpanCm : Nat) : Nat :=
  if lvAbove && fixingSpanCm ≤ 200 then 30 else 100

/-- Source: DR 90/1984 [anexo] art. 110 n.º 2 (vigor 1900-01-01). Horizontal-projection distance below 1 m: LV must pass above all telecom conductors whenever possible; otherwise (n.º 3) an art. 93 n.º 2 solution, with any guard ≥ 0,70 m from the telecom conductors and fully separating the lines. -/
def art110CrossingOk (horizCm : Nat) (lvAbove possible : Bool)
    (art93n2Solution usesGuard guardPerArt93n3 : Bool) (guardToTelecomCm : Nat)
    (guardSeparatesFully : Bool) : Bool :=
  decide (100 ≤ horizCm) || (possible && lvAbove) ||
  (!possible && art93n2Solution &&
    (!usesGuard || (guardPerArt93n3 && 70 ≤ guardToTelecomCm && guardSeparatesFully)))

/-- Source: DR 90/1984 [anexo] art. 110 n.º 1 (vigor 1900-01-01). Gap check for art. 110 n.º 1. -/
def art110GapOk (lvAbove : Bool) (fixingSpanCm gapCm : Nat) : Bool :=
  art110MinGap lvAbove fixingSpanCm ≤ gapCm

/-- The 0,30 m reduction is only available when the LV line is above. -/
theorem art110_reduction_needs_lv_above (span gap : Nat) (h : gap < 100)
    (ok : art110GapOk false span gap = true) : False := by
  simp [art110GapOk, art110MinGap] at ok; omega

/-- Source: DR 90/1984 [anexo] art. 112 (vigor 1900-01-01). Insulated LV and telecom lines along the same surface of buildings or rigid structures: at least 0,05 m apart (cm). -/
def art112Ok (gapCm : Nat) : Bool := 5 ≤ gapCm

/-! ## Arts. 115 and 117 — underground crossings of roads and railways -/

/-- Inputs for art. 115. -/
structure RoadCrossing where
  depthCm : Nat
  installedPerArt56n2 : Bool
  /-- "tanto quanto possível" perpendicular: perpendicular, or not possible -/
  perpendicularOrImpossible : Bool
  /-- n.º 2: tubes robust, durable, debris-proof, allow pulling cables (judgment) -/
  tubesSuitable : Bool
  tubeInnerDiameterMm : Nat
  tubeInnerAreaMm2 : Nat
  cableAreasMm2 : List Nat
  deriving Repr

/-- Source: DR 90/1984 [anexo] art. 115 n.º 3 (vigor 1900-01-01). Tube inner section ≥ 3 × the sum of the cables' sections, with a minimum of a 100 mm diameter. -/
def art115TubeOk (innerDiameterMm innerAreaMm2 : Nat) (cables : List Nat) : Bool :=
  3 * cables.foldl (· + ·) 0 ≤ innerAreaMm2 && 100 ≤ innerDiameterMm

/-- Source: DR 90/1984 [anexo] art. 115 n.º 1 (vigor 1900-01-01). Road crossing: burial ≥ 1 m, art. 56 n.º 2 conditions, perpendicular as far as possible, tubes per n.os 2–3. -/
def art115Ok (c : RoadCrossing) : Bool :=
  100 ≤ c.depthCm && c.installedPerArt56n2 && c.perpendicularOrImpossible && c.tubesSuitable &&
  art115TubeOk c.tubeInnerDiameterMm c.tubeInnerAreaMm2 c.cableAreasMm2

/-- Source: DR 90/1984 [anexo] art. 117 n.º 1 (vigor 1900-01-01). Railway crossing: ≥ 1,30 m below the sleeper underside, located/referenced, cables per arts. 56/115 n.os 2–3 or covered channels; n.º 2: not required when on bridge or viaduct decks. -/
def art117Ok (onBridgeDeck : Bool) (depthBelowSleeperCm : Nat)
    (normalOrImpossible referenced inTubesOrChannels : Bool) : Bool :=
  onBridgeDeck ||
  (130 ≤ depthBelowSleeperCm && normalOrImpossible && referenced && inTubesOrChannels)

/-- A crossing deep enough for a railway is deep enough for a road. -/
theorem rail_depth_exceeds_road (d : Nat) (h : 130 ≤ d) : 100 ≤ d := by omega

/-! ## Arts. 118–120 — underground neighbourhoods -/

/-- Source: DR 90/1984 [anexo] art. 118 a) (vigor 1900-01-01). LV and HV cables closer than 0,25 m must be separated by robust, incombustible partitions (cm); b) LV cables of different entities are treated the same way. -/
def art118Ok (distanceCm : Nat) (separated : Bool) : Bool := 25 ≤ distanceCm || separated

/-- Source: DR 90/1984 [anexo] art. 119 (vigor 1900-01-01). LV / telecom cables: a) crossings ≥ 0,20 m; b) neighbourhoods closer than 0,40 m horizontally need robust incombustible partitions (cm). -/
def art119Ok (crossing : Bool) (distanceCm : Nat) (separated : Bool) : Bool :=
  if crossing then 20 ≤ distanceCm else 40 ≤ distanceCm || separated

/-- Source: DR 90/1984 [anexo] art. 120 (vigor 1900-01-01). Gas, water, sewer pipes: ≥ 0,20 m, reducible in justified special cases with an efficient partition; near gas, ventilation measures (n.º 2). -/
def art120Ok (distanceCm : Nat) (justified partition gasPipe ventilated : Bool) : Bool :=
  (20 ≤ distanceCm || (justified && partition)) && (!gasPipe || ventilated)

/-- At 0,30 m an unseparated LV cable is fine next to an HV cable but not next to a telecom cable. -/
theorem telecom_separation_stricter_than_hv :
    art118Ok 30 false = true ∧ art119Ok false 30 false = false := by decide

/-- Whenever an unseparated neighbourhood is acceptable for telecom, it is acceptable for HV. -/
theorem telecom_ok_implies_hv_ok (d : Nat) (sep : Bool) (h : art119Ok false d sep = true) :
    art118Ok d sep = true := by
  cases sep <;> simp_all [art118Ok, art119Ok] <;> omega

/-! ## Art. 121 — lightning conductors of buildings -/

/-- Inputs for art. 121. -/
structure LightningInput where
  /-- distance network conductors – lightning mast / circuit, cm -/
  conductorDistCm : Nat
  /-- distance supports (postaletes, consolas) – lightning circuit, cm -/
  supportDistCm : Nat
  /-- earth electrode resistance of the overvoltage protection, deciohm -/
  lightningEarthDOhm : Nat
  supportsOnSameMetalStructure : Bool
  supportsBonded : Bool
  lightningEarthPerRules : Bool
  /-- copper earthing conductor section of the lightning installation, mm² -/
  lightningConductorCopperMm2 : Nat
  separateEarthsFeasible : Bool
  earthsSeparate : Bool
  /-- global resistance of the joined earths, deciohm -/
  combinedEarthDOhm : Nat
  neutralEarthedOnTheseSupports : Bool
  deriving Repr

/-- Source: DR 90/1984 [anexo] art. 121 n.º 3 (vigor 1900-01-01). Supports at a distance (m) ≥ 1/5 of the earth resistance (Ω): with cm and deciohm, d ≥ 2·R. -/
def art121SupportDistOk (distCm rDOhm : Nat) : Bool := 2 * rDOhm ≤ distCm

/-- Source: DR 90/1984 [anexo] art. 121 n.os 2–6 (vigor 1900-01-01). Network vs building lightning conductors: ≥ 1 m from conductors; supports per n.º 3 or bonded (n.º 4, Cu ≥ 25 mm²); separate earths, or joined at ≤ 10 Ω when separation is not feasible; no neutral earthing on these supports. -/
def art121Ok (l : LightningInput) : Bool :=
  100 ≤ l.conductorDistCm &&
  (if l.supportsOnSameMetalStructure then
      l.supportsBonded && l.lightningEarthPerRules && 25 ≤ l.lightningConductorCopperMm2
   else art121SupportDistOk l.supportDistCm l.lightningEarthDOhm) &&
  (l.earthsSeparate || (!l.separateEarthsFeasible && l.combinedEarthDOhm ≤ 100)) &&
  !l.neutralEarthedOnTheseSupports

/-- Source: DR 90/1984 [anexo] art. 121 n.º 7 (vigor 1900-01-01). Lightning electrodes near underground cables whose sheaths are not bonded: bond solidly, or keep ≥ 0,50 m (cm). -/
def art121n7Ok (sheathBonded : Bool) (distCm : Nat) : Bool := sheathBonded || 50 ≤ distCm

/-- The support distance grows with the earth resistance: a 10 Ω electrode needs 2 m. -/
theorem art121_support_distance_monotone (d r r' : Nat) (hr : r' ≤ r)
    (h : art121SupportDistOk d r = true) : art121SupportDistOk d r' = true := by
  simp [art121SupportDistOk] at *; omega

/-! ## Art. 124 — open-air school, sports, recreational grounds and camp sites -/

/-- Kind of open-air ground. -/
inductive Ground where
  | camping
  | other
  deriving Repr, DecidableEq

/-- Source: DR 90/1984 [anexo] art. 124 n.º 2 (vigor 1900-01-01). Minimum ground clearance of the aerial crossing: 5 m on camp sites, 7 m elsewhere (cm). -/
def art124Clearance : Ground → Nat
  | .camping => 500
  | .other => 700

/-- Source: DR 90/1984 [anexo] art. 124 (vigor 1900-01-01). Aerial crossing: only bundled / self-supporting / messenger cables, breaking force ≥ 500 daN, clearance per n.º 2, out of projectile reach on shooting grounds; bare conductors ≥ 2,5 m horizontally from the fence (n.º 3). -/
def art124Ok (g : Ground) (crossingInsulated : Bool) (breakingDaN clearanceCm : Nat)
    (shootingGround outOfReach : Bool) (bareNearby : Bool) (bareToFenceCm : Nat) : Bool :=
  crossingInsulated && 500 ≤ breakingDaN && art124Clearance g ≤ clearanceCm &&
  (!shootingGround || outOfReach) && (!bareNearby || 250 ≤ bareToFenceCm)

/-! ## Arts. 134–136 — earthing of the neutral and indirect contacts -/

/-- Source: DR 90/1984 [anexo] art. 134 n.º 2 b) (vigor 1900-01-01). On each main line no stretch longer than 300 m without a neutral earth (stretch lengths in m). -/
def art134SpacingOk (stretchesM : List Nat) : Bool := stretchesM.all (· ≤ 300)

/-- Source: DR 90/1984 [anexo] art. 134 n.º 3 (vigor 1900-01-01). At least one neutral earth per 1000 m of network: earths · 1000 ≥ length (m). -/
def art134DensityOk (earths networkLengthM : Nat) : Bool := networkLengthM ≤ 1000 * earths

/-- Source: DR 90/1984 [anexo] art. 134 n.os 2 a), 4 e 5 (vigor 1900-01-01). Per-support check: earth at singular points; on a non-metal, non-concrete support the phase insulator brackets are bonded to the neutral; never on supports shared with HV or near building lightning conductors. -/
def art134SupportOk (singularPoint earthedHere nonMetalNonConcrete bracketsBonded
    sharedWithHv nearLightning : Bool) : Bool :=
  (!singularPoint || earthedHere) &&
  (!(earthedHere && nonMetalNonConcrete) || bracketsBonded) &&
  !(earthedHere && (sharedWithHv || nearLightning))

/-- Sum of a list of stretch lengths. -/
def total (xs : List Nat) : Nat := xs.foldr (· + ·) 0

/-- On a main line meeting the 300 m rule, with one earth at the end of each stretch, the 1000 m density rule
holds automatically. -/
theorem spacing_rule_implies_density_rule (xs : List Nat) (h : art134SpacingOk xs = true) :
    art134DensityOk xs.length (total xs) = true := by
  simp only [art134DensityOk, decide_eq_true_eq]
  induction xs with
  | nil => simp [total]
  | cons x xs ih =>
    simp only [art134SpacingOk, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [total, List.foldr_cons, List.length_cons] at *
    omega

/-- Source: DR 90/1984 [anexo] art. 135 (vigor 1900-01-01). Indirect contacts: neutral directly earthed and each mass bonded to the neutral, unless double / reinforced insulation; simultaneously accessible masses on the same protective conductor. -/
def art135Ok (neutralEarthed : Bool) (masses : List (Bool × Bool))
    (accessiblePairsSameConductor : Bool) : Bool :=
  neutralEarthed && masses.all (fun (doubleInsulated, bonded) => doubleInsulated || bonded) &&
  accessiblePairsSameConductor

/-- Source: DR 90/1984 [anexo] art. 136 (vigor 1900-01-01). Global neutral earth resistance ≤ 10 Ω (deciohm). -/
def art136Ok (globalDOhm : Nat) : Bool := globalDOhm ≤ 100

/-! ## Arts. 139, 147–149 — earthing conductors and electrodes -/

/-- Source: DR 90/1984 [anexo] art. 139 (vigor 1900-01-01). Copper earthing conductors ≥ 16 mm² above ground and ≥ 25 mm² from the removable links to the electrodes; other metals: electrically equivalent section, given as its copper-equivalent mm². -/
def art139Ok (buried : Bool) (copperEquivMm2 : Nat) : Bool :=
  (if buried then 25 else 16) ≤ copperEquivMm2

/-- Source: DR 90/1984 [anexo] art. 147 (vigor 1900-01-01). Insulated earthing conductors required on dangerous step-voltage risk or when earths must be kept distinct; then a double or reinforced sheath, mechanical class ≥ M5 (number), no metal sheath, armour or screen. -/
def art147Ok (stepRisk distinctEarths insulated doubleOrReinforced : Bool) (mechClass : Nat)
    (metalSheathArmourScreen : Bool) : Bool :=
  !(stepRisk || distinctEarths) ||
  (insulated && doubleOrReinforced && 5 ≤ mechClass && !metalSheathArmourScreen)

/-- Electrode shape. -/
inductive Electrode where
  | plate
  | rod
  | tube
  | profile
  | cableOrStrip
  deriving Repr, DecidableEq

/-- Source: DR 90/1984 [anexo] art. 148 (vigor 1900-01-01). Depth of the top of the electrode below ground: ≥ 0,80 m for plates, rods, tubes, profiles (vertical); ≥ 0,60 m for cables or strips (cm). -/
def art148MinDepth : Electrode → Nat
  | .cableOrStrip => 60
  | _ => 80

/-- Source: DR 90/1984 [anexo] art. 149 n.º 2 (vigor 1900-01-01). Contact surface ≥ 1 m² for plates and for horizontal cables / strips (cm²); quadro 14.1 not in the DB. -/
def art149SurfaceOk (e : Electrode) (surfaceCm2 : Nat) : Bool :=
  match e with
  | .plate | .cableOrStrip => 10000 ≤ surfaceCm2
  | _ => true

/-- Source: DR 90/1984 [anexo] art. 149 n.º 4 (vigor 1900-01-01). Materials corrosion-resistant by themselves to class C3 use the copper dimensions. -/
def art149DimensionClass (isCopper corrosionC3 : Bool) : Bool := isCopper || corrosionC3

/-- Above-ground copper may be thinner than buried copper, never the reverse. -/
theorem art139_buried_stricter (s : Nat) (h : art139Ok true s = true) : art139Ok false s = true := by
  simp [art139Ok] at *; omega

/-! ## Arts. 153, 155, 156 — Capítulo XV -/

/-- Source: DR 90/1984 [anexo] art. 153 n.os 1–3 (vigor 1900-01-01). Main lines longer than 200 m: neutral earth at or near the end (besides art. 134); underground: at all accessible points; service boxes near metal water pipes: neutral bonded to them. -/
def art153Ok (mainLineM : Nat) (endEarthed underground allAccessibleEarthed nearWaterPipe
    bondedToPipe : Bool) : Bool :=
  (mainLineM ≤ 200 || endEarthed) && (!underground || allAccessibleEarthed) &&
  (!nearWaterPipe || bondedToPipe)

/-- Source: DR 90/1984 [anexo] art. 155 (vigor 1900-01-01). Neutral earth ≤ 10 Ω for each km or fraction of main lines and branches, and global ≤ 5 Ω (deciohm). -/
def art155Ok (perKmDOhm : List Nat) (globalDOhm : Nat) : Bool :=
  perKmDOhm.all (· ≤ 100) && globalDOhm ≤ 50

/-- Source: DR 90/1984 [anexo] art. 156 (vigor 1900-01-01). Any phase–neutral short circuit trips the protection in ≤ 5 s (times in ms). -/
def art156Ok (tripTimesMs : List Nat) : Bool := tripTimesMs.all (· ≤ 5000)

theorem art155_implies_art136 (xs : List Nat) (g : Nat) (h : art155Ok xs g = true) :
    art136Ok g = true := by
  simp [art155Ok, art136Ok] at *; omega

/-- A combined lightning/network earth of 8 Ω satisfies art. 121 n.º 5 but not the art. 155 global limit. -/
theorem combined_earth_art121_not_enough_for_art155 :
    (80 ≤ 100) ∧ art155Ok [] 80 = false := by decide

/-- A 250 m main line with one earth at its origin meets art. 134 n.º 2 b) but not art. 153 n.º 1. -/
theorem art153_adds_for_200_to_300m :
    art134SpacingOk [250] = true ∧ art153Ok 250 false false false false false = false := by decide

/-! ## Arts. 157 and 162 — provisional installations and maintenance -/

/-- Kind of prescription of the Regulation, for the waiver of art. 157 n.º 1. -/
inductive Prescription where
  | specialLocationArts122to124
  | protectionOfInstallationsAndPersons
  | other
  deriving Repr, DecidableEq

/-- Source: DR 90/1984 [anexo] art. 157 n.º 1 (vigor 1900-01-01). The Government inspectorate may waive prescriptions for provisional installations, except those for the art. 122–124 locations and protection of installations and persons. -/
def art157Waivable : Prescription → Bool
  | .other => true
  | _ => false

/-- Cable kinds for provisional installations. -/
inductive ProvisionalCable where
  | flexibleAtLeast213200
  | rigidMessengerOrSelfSupporting
  | bundled
  | other
  deriving Repr, DecidableEq

/-- Source: DR 90/1984 [anexo] art. 157 n.º 2 (vigor 1900-01-01). Only flexible cables at least as good as code 213 200, rigid messenger/self-supporting cables and bundled conductors. -/
def art157CableAllowed : ProvisionalCable → Bool
  | .other => false
  | _ => true

/-- Source: DR 90/1984 [anexo] art. 157 n.º 3 (vigor 1900-01-01). Arts. 159 and 160 do not apply to provisional installations that meet the Regulation in full. -/
def art157Arts159_160Apply (meetsRegulationFully : Bool) : Bool := !meetsRegulationFully

/-- Network kind for inspection periodicity. -/
inductive NetworkKind where
  | aerial
  | underground
  deriving Repr, DecidableEq

/-- Source: DR 90/1984 [anexo] art. 162 n.º 2 (vigor 1900-01-01). Maximum interval between inspections: 5 years (aerial), 10 years (underground); the adequate interval for the site (judgment) is capped by it. -/
def art162MaxYears : NetworkKind → Nat
  | .aerial => 5
  | .underground => 10

/-- Source: DR 90/1984 [anexo] art. 162 n.º 2 (vigor 1900-01-01). Next inspection due date: the adequate interval chosen for the site, capped at the maximum, counted from the last inspection. -/
def art162Due (k : NetworkKind) (last : Date) (adequateYears : Nat) : Date :=
  { last with y := last.y + min adequateYears (art162MaxYears k) }

theorem art162_never_beyond_cap (k : NetworkKind) (last : Date) (a : Nat) :
    (art162Due k last a).y ≤ last.y + art162MaxYears k := by
  simp [art162Due]; omega

end Law.Acts.DR_90_1984.P027
