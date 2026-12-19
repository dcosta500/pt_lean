import Law.Common

/-!
# Decreto 42895/1960 (Regulamento de Segurança de Subestações e Postos de Transformação e de Seccionamento),
batch 013: earths, interruption, conductors, passages, overvoltage, short-circuit and earth-fault protection,
operating poles, switchboards, protection against accidental contact, passageways

## Articles formalized
* art. 25 (resistência de terra): the measuring set-up of the comments (alternating generator, voltmeter above
  10 000 Ω, practical spacings 40 m / 20 m for a single rod or plate, the general 10 r–30 r band).
* art. 26 (zona de influência): a point is in the zone iff its potential varies by more than 5 % of the electrode's;
  for the hemispherical electrode of the comment (v = V₀·r/l) this is exactly l < 20 r.
* art. 27 (terras distintas): V_YB ≤ 0,05 V_XB; it is the exact complement of art. 26.
* art. 39 (interrupção): all phases simultaneously; § 2 side of the transformer on which the cut-off devices go
  (100 kVA cliff in postos de transformação, free choice in subestações).
* art. 40 § único: minimum copper diameter 6 mm (span ≤ 1 m), 8 mm (1 m < span ≤ 1,5 m).
* art. 48: minimum free width of passages, 0,80 m (bare LV parts on one side) / 1,20 m (both sides).
* art. 54: which earth the LV circuits, telecom circuits and LV neutral go to (body, § 3, § 4, § 6).
* art. 57: minimum sections of earth conductors (16 / 35 mm² with ≥ 7 wires / 4 mm² / incorporated wire), § 4
  insulation test voltage ≥ max(2 kV, fault voltage), § 3 no insulation on protective-earth conductors.
* art. 58: § 1 water mains as LV service electrode iff ≤ 1 Ω; § 2 < 20 Ω at all times; § 3 contact surface ≥ 1 m².
* art. 59: burial depths and minimum dimensions of electrodes by type and material; § 2 distinct earths ≥ 3 m apart.
* art. 60: yearly measurement in June–September; every 5 years for extensive electrodes normally ≤ 1 Ω.
* art. 61 § 1 and § 2: surge arresters mandatory in postos fed by overhead networks; connected downstream of the
  entry disconnector when inside the posto.
* art. 62: number of protected phases (§ 2), conditions on the devices (§ 3), dispensations (§ 5, § 6, § 7).
* art. 65: maximum duration of earth faults, 3 s (§ 1), 3 min for very resistant faults under § 3, no time limit
  under the industrial derogation of § 4.
* art. 70: operating poles, ≥ 0,50 m of insulating material beyond the handle, test voltage ≥ 5 × service voltage.
* art. 71: 0,80 m rear clearance for switchboards wider than 1 m whose connections are not reachable from the front.
* art. 73: bare HV parts indoors (height 220 cm + 1 cm/kV, min. 2,50 m in passage/work places; cells or guards
  ≥ 2 m), § 1 enclosures.
* art. 75: passages (free height 2 m, width 0,80 m), § único stairs 0,70 m and wall ladders 0,50 m.

## Modelling choices and readings
* Lengths are in millimetres, sections in mm², resistances in milliohms, voltages in volts, powers in kVA,
  times in seconds, all `Nat`. Comparisons are exact.
* Art. 25 n.º 2 "bastará, em geral, afastar entre si os eléctrodos de 10 r a 30 r": the band's upper end (30 r) is
  taken as the spacing that suffices in every case covered; whether a spacing inside the band suffices is left to the
  input `bandSpacingAdequate`. For an X with more than one element, "aumentar convenientemente" is the judgment input
  `increasedSpacingAdequate`.
* Art. 26 and 27 compare potential variations given as natural numbers (any unit, the same for both).
* Art. 54 "ultrapassem a zona de influência", art. 60 "não ultrapasse normalmente 1 Ω", art. 62 § 7 "tenham
  características que assegurem a protecção", art. 65 § 4 "consequências graves" and the other judgment words are
  `Bool` inputs.
* Art. 62 § 5: the closing sentence "Para esse efeito ... medidas que excluam na prática o perigo" is read as
  applying to both alíneas a) and b).
* Art. 59: plate and strip thicknesses (and strip sections) are given only for copper and iron, so for another material
  `electrodeDimsOk` returns `none` (not decided by the article); rods, tubes and cables apply "para qualquer material".
* Art. 73 a): "220 cm + 1 cm por kilovolt" is computed exactly as 100·h ≥ 220 000 + V (h in mm, V in volts).

## Notes (not findings)
* Art. 26/27 use the same 5 % threshold with complementary inequalities (`distinct_iff_not_inZone`): two earths are
  distinct exactly when one is outside the other's zone of influence. Consistent.
* Art. 40 § único gives no minimum diameter for spans above 1,5 m (`minCopperDiameter` is `none` there); the body's
  general "secção ... convenientes" governs. A gap, not a contradiction.
* Art. 58 § 3 (contact surface ≥ 1 m²) is not met by a single rod of the art. 59 minimum diameter (20 mm) unless it is
  roughly 16 m long (`min_rod_cannot_reach_contact_surface`); art. 59 § 1 allows associating electrodes, so the
  minima of art. 59 are simply not sufficient alone. Harmless.
* Art. 61 comment 2 a) contemplates an earth whose resistance cannot be brought below 20 Ω, which art. 58 § 2 forbids
  "em qualquer ocasião"; the comment is explanatory only and the § 1 duty to fit arresters is unconditional for postos
  fed by overhead networks, so nothing changes.
* Art. 73: below 30 kV the 2,50 m floor of a) is what binds in passage/work places; from 30 kV the formula binds
  (`passage_floor_binds_below_30kV`).
* Figures 1 and 2 ("ver documento original") are illustrations; the rules are in the text.

## Left out
* The purely descriptive parts of the comments (physics of the earth resistance, recommendations, examples), the
  general "sempre que se justifique" duties (art. 61 body, art. 57 § 7), the materials of art. 58 body and the
  qualitative requirements of art. 39 § 4, art. 57 § 6, art. 73 § 2, art. 62 § 6 b) (dispensation at the discretion of
  the Government inspection is an input).
-/

namespace Law.Acts.Decreto_42895_1960.P013

/-! ## Art. 25 — resistência de terra (measuring set-up) -/

/-- Shape of the earth electrode X being measured. -/
inductive ElectrodeShape where
  | rodOrPlate
  | multiElement
  | other
  deriving DecidableEq, Repr

/-- A measuring set-up for the earth resistance of X with auxiliary electrodes A (current) and B (voltage). -/
structure EarthMeasurement where
  shape : ElectrodeShape
  /-- radius (mm) of a sphere centred on the ground surface enclosing X -/
  r : Nat
  distAX : Nat
  distBX : Nat
  distBA : Nat
  generatorAlternating : Bool
  /-- internal resistance of the voltmeter, ohms -/
  voltmeterOhms : Nat
  /-- spacing inside the 10 r–30 r band judged adequate "em geral" -/
  bandSpacingAdequate : Bool
  /-- X with several elements: spacings "aumentadas convenientemente" -/
  increasedSpacingAdequate : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 25 (vigor 1900-01-01). Comment n.º 3: alternating generator and voltmeter
internal resistance above 10 000 Ω. -/
def instrumentsOk (m : EarthMeasurement) : Bool :=
  m.generatorAlternating && decide (m.voltmeterOhms > 10000)

/-- Source: Decreto 42895/1960 [anexo] art. 25 (vigor 1900-01-01). Comment n.º 2: electrode spacing sufficient for the
quotient V_XB / I_XA to reach its limit (10 r–30 r in general; practical minima 40 m A–X and 20 m from B to each of the
others for a single rod or plate; increased for several elements). -/
def spacingOk (m : EarthMeasurement) : Bool :=
  let minD := min m.distAX (min m.distBX m.distBA)
  let general := decide (30 * m.r ≤ minD) || (decide (10 * m.r ≤ minD) && m.bandSpacingAdequate)
  match m.shape with
  | .rodOrPlate => general || (decide (40000 ≤ m.distAX) && decide (20000 ≤ m.distBX) && decide (20000 ≤ m.distBA))
  | .multiElement => m.increasedSpacingAdequate
  | .other => general

/-- Source: Decreto 42895/1960 [anexo] art. 25 (vigor 1900-01-01). A measurement set-up per the comments. -/
def measurementValid (m : EarthMeasurement) : Bool := instrumentsOk m && spacingOk m

/-- For a single rod or plate the practical 40 m / 20 m spacings suffice whatever r is. -/
theorem practical_spacing_suffices (m : EarthMeasurement) (h : m.shape = .rodOrPlate)
    (h1 : 40000 ≤ m.distAX) (h2 : 20000 ≤ m.distBX) (h3 : 20000 ≤ m.distBA) : spacingOk m = true := by
  simp [spacingOk, h, h1, h2, h3]

/-! ## Art. 26 and 27 — zona de influência, terras distintas -/

/-- Source: Decreto 42895/1960 [anexo] art. 26 (vigor 1900-01-01). A point whose soil potential varies by `v` is in the
zone of influence of an electrode whose potential varies by `V` iff v > 5 % of V. -/
def inZone (v V : Nat) : Prop := 100 * v > 5 * V

instance (v V : Nat) : Decidable (inZone v V) := by unfold inZone; infer_instance

/-- Source: Decreto 42895/1960 [anexo] art. 27 (vigor 1900-01-01). Earth circuits X and Y are distinct iff
V_YB ≤ 0,05 V_XB when current flows between X and A. -/
def distinct (vYB vXB : Nat) : Prop := 100 * vYB ≤ 5 * vXB

instance (a b : Nat) : Decidable (distinct a b) := by unfold distinct; infer_instance

/-- Art. 27 is the exact complement of art. 26: Y is distinct from X iff Y is outside X's zone of influence. -/
theorem distinct_iff_not_inZone (vY vX : Nat) : distinct vY vX ↔ ¬ inZone vY vX := by
  unfold distinct inZone; omega

/-- Art. 26 comment: for a hemispherical electrode of radius r, the potential at distance l is v = V₀ · r / l
(`v * l = V₀ * r`). With V₀ > 0 and l > 0 the point is in the zone of influence iff l < 20 r. -/
theorem hemispherical_zone (v V₀ r l : Nat) (hl : 0 < l) (hV : 0 < V₀) (hv : v * l = V₀ * r) :
    inZone v V₀ ↔ l < 20 * r := by
  unfold inZone
  constructor
  · intro h
    have h1 : 5 * V₀ * l < 100 * v * l := Nat.mul_lt_mul_of_pos_right h hl
    have h2 : 100 * v * l = (20 * r) * (5 * V₀) := by
      rw [Nat.mul_assoc, hv, Nat.mul_mul_mul_comm, Nat.mul_comm r V₀]
    have h3 : l * (5 * V₀) < (20 * r) * (5 * V₀) := by
      rw [← h2, Nat.mul_comm l]; exact h1
    exact Nat.lt_of_mul_lt_mul_right h3
  · intro h
    have h1 : l * (5 * V₀) < (20 * r) * (5 * V₀) := Nat.mul_lt_mul_of_pos_right h (by omega)
    have h2 : 100 * v * l = (20 * r) * (5 * V₀) := by
      rw [Nat.mul_assoc, hv, Nat.mul_mul_mul_comm, Nat.mul_comm r V₀]
    have h3 : 5 * V₀ * l < 100 * v * l := by rw [h2, Nat.mul_comm (5 * V₀)]; exact h1
    exact Nat.lt_of_mul_lt_mul_right h3

/-! ## Art. 39 — interrupção das instalações -/

inductive Installation where
  | postoTransformacao
  | subestacao
  deriving DecidableEq, Repr

inductive Side where
  | high
  | low
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 39 (vigor 1900-01-01). Body: devices cutting all phases simultaneously,
on load. § 2: in a posto, transformers ≤ 100 kVA may have them on either side (on the LV side only if completed by
operating the HV disconnector); above 100 kVA on the HV side; in a subestação either side whatever the power. -/
def cutOffPlacementOk (inst : Installation) (kva : Nat) (side : Side) (allPhasesSimultaneous onLoad : Bool)
    (hvDisconnectorCompletes : Bool) : Bool :=
  allPhasesSimultaneous && onLoad &&
  match inst with
  | .subestacao => true
  | .postoTransformacao =>
    if kva ≤ 100 then (side == .high) || hvDisconnectorCompletes else side == .high

/-- The 100 kVA cliff: in a posto, LV-side placement is lawful at 100 kVA and unlawful at 101 kVA. -/
theorem posto_lv_cliff :
    cutOffPlacementOk .postoTransformacao 100 .low true true true = true ∧
    cutOffPlacementOk .postoTransformacao 101 .low true true true = false := by decide

/-! ## Art. 40 — rigid copper conductors -/

/-- Source: Decreto 42895/1960 [anexo] art. 40 § único (vigor 1900-01-01). Minimum copper diameter (mm) by span
between supports (mm): 6 mm up to 1 m, 8 mm above 1 m up to 1,5 m; no figure above 1,5 m. -/
def minCopperDiameter (span : Nat) : Option Nat :=
  if span ≤ 1000 then some 6 else if span ≤ 1500 then some 8 else none

/-- Source: Decreto 42895/1960 [anexo] art. 40 § único (vigor 1900-01-01). Compliance of a copper bar; `none` beyond
1,5 m. -/
def copperDiameterOk (span diameter : Nat) : Option Bool :=
  (minCopperDiameter span).map (fun d => decide (d ≤ diameter))

theorem minCopperDiameter_monotone (a b : Nat) (hab : a ≤ b) (hb : b ≤ 1500) :
    ∃ da db, minCopperDiameter a = some da ∧ minCopperDiameter b = some db ∧ da ≤ db := by
  unfold minCopperDiameter
  by_cases ha1 : a ≤ 1000 <;> by_cases hb1 : b ≤ 1000
  · exact ⟨6, 6, by simp [ha1], by simp [hb1], Nat.le_refl _⟩
  · exact ⟨6, 8, by simp [ha1], by simp [hb1, hb], by decide⟩
  · omega
  · exact ⟨8, 8, by simp [ha1, show a ≤ 1500 by omega], by simp [hb1, hb], Nat.le_refl _⟩

/-! ## Art. 48 — largura mínima das passagens -/

/-- Source: Decreto 42895/1960 [anexo] art. 48 (vigor 1900-01-01). Minimum free width (mm) of a passage with bare
accessible LV parts on one side (0,80 m) or on both sides (1,20 m); no constraint from this article otherwise. -/
def minPassageWidth (sidesWithBareLV : Nat) : Nat :=
  if sidesWithBareLV = 0 then 0 else if sidesWithBareLV = 1 then 800 else 1200

/-! ## Art. 54 — earthing of LV and telecom circuits -/

inductive Earth where
  | lvService
  | hvService
  | protective
  | separate
  deriving DecidableEq, Repr

structure Art54Facts where
  /-- the LV (or telecom) circuits go beyond the zone of influence of the protective earth -/
  beyondProtectiveZone : Bool
  /-- HV circuits connected to others outside that zone, or to the HV service earth -/
  hvLinkedOutsideOrToHvService : Bool
  /-- posto linked to underground LV networks (§ 3) -/
  undergroundLvNetwork : Bool
  /-- resistance of the protective earth, mΩ -/
  protectiveEarthMilliohm : Nat
  /-- private installations served by the LV network are earthed through the neutral (§ 4) -/
  privateEarthedViaNeutral : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 54 § 3 (vigor 1977-02-23). The § 3 conditions: underground LV network and
protective earth ≤ 1 Ω. -/
def par3Conditions (f : Art54Facts) : Bool :=
  f.undergroundLvNetwork && decide (f.protectiveEarthMilliohm ≤ 1000)

/-- Source: Decreto 42895/1960 [anexo] art. 54 (vigor 1977-02-23). Earths the LV neutral may be connected to: body
(LV service earth when the conditions hold), § 3 (option of the protective earth), § 4 (protective earth mandatory when
§ 3 holds and private installations are earthed through the neutral). Outside the body's conditions the article does
not choose (`none`). -/
def allowedNeutralEarths (f : Art54Facts) : Option (List Earth) :=
  if par3Conditions f && f.privateEarthedViaNeutral then some [.protective]
  else if f.beyondProtectiveZone && f.hvLinkedOutsideOrToHvService then
    if par3Conditions f then some [.lvService, .protective] else some [.lvService]
  else none

/-- Source: Decreto 42895/1960 [anexo] art. 54 (vigor 1977-02-23). Second paragraph: telecom circuits in the same
conditions go to a separate earth or to the LV service earth. -/
def telecomEarthOk (f : Art54Facts) (e : Earth) : Bool :=
  if f.beyondProtectiveZone && f.hvLinkedOutsideOrToHvService then e == .separate || e == .lvService else true

/-- Source: Decreto 42895/1960 [anexo] art. 54 § 6 (vigor 1977-02-23). LV neutrals permanently earthed: no cut-off or
protection device may interrupt the connection. -/
def neutralConnectionOk (permanentlyEarthed interruptibleByDevice : Bool) : Bool :=
  permanentlyEarthed && !interruptibleByDevice

/-- § 4 overrides the body: under § 3 with private installations earthed via the neutral, the LV service earth is not
allowed even when the body's conditions hold. -/
theorem par4_excludes_lvService (f : Art54Facts) (h3 : par3Conditions f = true)
    (h4 : f.privateEarthedViaNeutral = true) : allowedNeutralEarths f = some [.protective] := by
  simp [allowedNeutralEarths, h3, h4]

/-! ## Art. 57 — earth conductors -/

inductive ConductorUse where
  /-- inside buildings (indoor installations) or above ground (outdoor installations) -/
  | general
  /-- from the removable link of art. 56 § 4 to the electrode -/
  | linkToElectrode
  /-- § 1: secondaries of measuring transformers, measuring apparatus, lighting/signalling/control apparatus -/
  | auxiliary
  /-- § 2: earth wire incorporated in a multicore lighting/signalling/control cable -/
  | incorporatedWire
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 57 (vigor 1900-01-01). Minimum copper (or electrically equivalent)
section, mm²: 16 general, 35 from the removable link to the electrode, 4 under § 1, none under § 2. -/
def minEarthConductorSection : ConductorUse → Nat
  | .general => 16
  | .linkToElectrode => 35
  | .auxiliary => 4
  | .incorporatedWire => 0

/-- Source: Decreto 42895/1960 [anexo] art. 57 (vigor 1900-01-01). Section check, with the "cabo de, pelo menos, sete
fios" requirement on the link-to-electrode stretch. `equivCopperSection` is the copper-equivalent section. -/
def earthConductorOk (use : ConductorUse) (equivCopperSection wires : Nat) : Bool :=
  decide (minEarthConductorSection use ≤ equivCopperSection) &&
  (use != .linkToElectrode || decide (7 ≤ wires))

/-- Source: Decreto 42895/1960 [anexo] art. 57 § 4 (vigor 1900-01-01). Insulation test voltage (V, industrial
frequency) of earth conductors within the zone of influence of distinct earths: at least 2 kV and at least the fault
voltage that may appear. -/
def insulationTestOk (testVolts faultVolts : Nat) : Bool :=
  decide (2000 ≤ testVolts) && decide (faultVolts ≤ testVolts)

/-- Source: Decreto 42895/1960 [anexo] art. 57 § 3 (vigor 1900-01-01). Conductors of the protective earth are not
insulated. -/
def protectiveConductorOk (insulated : Bool) : Bool := !insulated

/-! ## Art. 58 — earth electrodes -/

/-- Source: Decreto 42895/1960 [anexo] art. 58 § 1 (vigor 1900-01-01). The water mains may be the LV service earth
electrode iff its earth resistance does not exceed 1 Ω. -/
def waterMainsAsLvElectrode (milliohm : Nat) : Bool := decide (milliohm ≤ 1000)

/-- Source: Decreto 42895/1960 [anexo] art. 58 (vigor 1900-01-01). § 2: earth resistance below 20 Ω at all times
(checked on the worst measurement); § 3: contact surface at least 1 m² (given in mm²). -/
def electrodeOk (worstMilliohm contactMm2 : Nat) : Bool :=
  decide (worstMilliohm < 20000) && decide (1000000 ≤ contactMm2)

/-! ## Art. 59 — placement and minimum dimensions of electrodes -/

inductive Material where
  | copper
  | iron
  | other
  deriving DecidableEq, Repr

inductive ElectrodeType where
  | plate (m : Material) (thickness : Nat)
  | strip (m : Material) (thickness sec : Nat)
  | rod (diameter length : Nat)
  | tube (diameter length : Nat)
  | cable (sec : Nat)
  deriving Repr

/-- Source: Decreto 42895/1960 [anexo] art. 59 (vigor 1900-01-01). Minimum depth (mm) between ground surface and the
electrode: 0,80 m for plates, tubes and rods (buried vertically), 0,60 m for strips and cables. -/
def minDepth : ElectrodeType → Nat
  | .plate .. | .rod .. | .tube .. => 800
  | .strip .. | .cable .. => 600

/-- Source: Decreto 42895/1960 [anexo] art. 59 (vigor 1900-01-01). Minimum dimensions: plates 2 mm Cu / 3 mm Fe;
strips 3 mm and 90 mm² Cu / 5 mm and 150 mm² Fe; rods 20 mm and tubes 50 mm diameter, 2 m long, any material; cables
50 mm², any material. `none` for plates or strips of another material (not fixed by the article). -/
def electrodeDimsOk : ElectrodeType → Option Bool
  | .plate .copper t => some (decide (2 ≤ t))
  | .plate .iron t => some (decide (3 ≤ t))
  | .plate .other _ => none
  | .strip .copper t s => some (decide (3 ≤ t) && decide (90 ≤ s))
  | .strip .iron t s => some (decide (5 ≤ t) && decide (150 ≤ s))
  | .strip .other _ _ => none
  | .rod d l => some (decide (20 ≤ d) && decide (2000 ≤ l))
  | .tube d l => some (decide (50 ≤ d) && decide (2000 ≤ l))
  | .cable s => some (decide (50 ≤ s))

/-- Source: Decreto 42895/1960 [anexo] art. 59 (vigor 1900-01-01). Depth and dimensions together. -/
def electrodePlacementOk (e : ElectrodeType) (depth : Nat) : Option Bool :=
  (electrodeDimsOk e).map (fun ok => ok && decide (minDepth e ≤ depth))

/-- Source: Decreto 42895/1960 [anexo] art. 59 § 2 (vigor 1900-01-01). Electrodes and bare buried earth conductors of
distinct earths at least 3 m apart. -/
def distinctEarthsSeparationOk (distance : Nat) : Bool := decide (3000 ≤ distance)

/-- Iron always needs more than copper: an iron plate or strip that passes also passes as copper. -/
theorem iron_stricter_than_copper (t s : Nat) :
    (electrodeDimsOk (.plate .iron t) = some true → electrodeDimsOk (.plate .copper t) = some true) ∧
    (electrodeDimsOk (.strip .iron t s) = some true → electrodeDimsOk (.strip .copper t s) = some true) := by
  simp [electrodeDimsOk]; omega

/-- Art. 58 § 3 vs art. 59: the lateral surface of a rod of the minimum diameter (20 mm) is π·20·L mm², below
(22/7)·20·L; for any length up to 15 m this stays below 1 m², so a single minimum-diameter rod of the art. 59 minimum
length (2 m) is far from the 1 m² of art. 58 § 3 (association under art. 59 § 1 is needed). -/
theorem min_rod_cannot_reach_contact_surface (L : Nat) (hL : L ≤ 15000) :
    22 * 20 * L < 7 * 1000000 := by omega

/-! ## Art. 60 — verificação dos eléctrodos -/

/-- Source: Decreto 42895/1960 [anexo] art. 60 (vigor 1900-01-01). Interval in years between measurements: yearly;
every five years for extensive electrodes whose resistance does not normally exceed 1 Ω (§ único). -/
def measurementIntervalYears (extensive normallyAtMostOneOhm : Bool) : Nat :=
  if extensive && normallyAtMostOneOhm then 5 else 1

/-- Source: Decreto 42895/1960 [anexo] art. 60 (vigor 1900-01-01). A measurement counts if made in June, July, August
or September and recorded in the special register. -/
def measurementCounts (month : Nat) (recorded : Bool) : Bool :=
  decide (6 ≤ month) && decide (month ≤ 9) && recorded

/-- Source: Decreto 42895/1960 [anexo] art. 60 (vigor 1900-01-01). Up to date in `year` if the last counting
measurement was made in a year within the interval. -/
def verificationUpToDate (extensive normallyAtMostOneOhm : Bool) (lastYear year : Nat) : Bool :=
  decide (year < lastYear + measurementIntervalYears extensive normallyAtMostOneOhm)

/-! ## Art. 61 — sobretensões -/

/-- Source: Decreto 42895/1960 [anexo] art. 61 (vigor 1977-02-23). § 1: arresters mandatory in postos de transformação
fed by overhead networks; § 2: if installed inside the posto, connected downstream of the entry disconnector. -/
def surgeProtectionOk (isPosto fedByOverhead hasArresters arrestersInside downstreamOfEntryDisconnector : Bool) :
    Bool :=
  (!(isPosto && fedByOverhead) || hasArresters) &&
  (!(hasArresters && arrestersInside) || downstreamOfEntryDisconnector)

/-! ## Art. 62 — curtos-circuitos -/

inductive ProtectionDevice where
  | fuses
  | breakers
  deriving DecidableEq, Repr

inductive NeutralRegime where
  /-- isolated or with extinction coil -/
  | isolatedOrCoil
  /-- earthed directly or through a low limiting impedance -/
  | earthed
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 2 (vigor 1985-12-05). Number of phases that must carry short-circuit
protection in three-phase networks: fuses 3; breakers 2 with isolated/coil neutral or with earthed neutral and
zero-sequence overcurrent protection; 3 with earthed neutral without it. -/
def phasesRequired (dev : ProtectionDevice) (n : NeutralRegime) (homopolar : Bool) : Nat :=
  match dev, n with
  | .fuses, _ => 3
  | .breakers, .isolatedOrCoil => 2
  | .breakers, .earthed => if homopolar then 2 else 3

/-- Two phases suffice exactly with breakers and either a non-earthed neutral or zero-sequence protection. -/
theorem two_phases_iff (dev : ProtectionDevice) (n : NeutralRegime) (h : Bool) :
    phasesRequired dev n h = 2 ↔ dev = .breakers ∧ (n = .isolatedOrCoil ∨ h = true) := by
  cases dev <;> cases n <;> cases h <;> simp [phasesRequired]

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 3 (vigor 1985-12-05). Breaking capacity ≥ prospective short-circuit
current; detects faults at the farthest point; cut time < time for conductors to reach the maximum temperature. -/
def deviceOk (breakingCapacityA prospectiveA : Nat) (detectsFarthest : Bool) (cutTimeMs thermalLimitMs : Nat) :
    Bool :=
  decide (prospectiveA ≤ breakingCapacityA) && detectsFarthest && decide (cutTimeMs < thermalLimitMs)

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 5 (vigor 1985-12-05). Dispensation: a) unbranched links from power
transformer or rectifier secondaries to their distribution board, protected there; b) circuits whose interruption is
dangerous or inconvenient; in both cases with measures excluding short circuits and away from combustibles. -/
def par5Dispensed (unbranchedSecondaryLink protectedAtBoard interruptionHazardous measuresTaken
    nearCombustibles : Bool) : Bool :=
  ((unbranchedSecondaryLink && protectedAtBoard) || interruptionHazardous) && measuresTaken && !nearCombustibles

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 6 (vigor 1985-12-05). Whether a line end must carry short-circuit
protection: a) every outgoing line of a subestação; b) every LV outgoing line of a posto, except meshed underground
public networks dispensed by the inspection; c) incoming HV lines of a subestação may go without, with busbar and a
single incoming line and protected outgoing feeders, or without busbar and transformers not in parallel on the
secondary; d) ring-fed installations may go without on all line ends. -/
def lineProtectionRequired (inst : Installation) (outgoing lv ringFed : Bool)
    (meshedUndergroundDispensed : Bool)
    (hasBusbar singleIncoming feedersProtected transformersParallelSecondary : Bool) : Bool :=
  if ringFed then false
  else match inst with
    | .subestacao =>
      if outgoing then true
      else !((hasBusbar && singleIncoming && feedersProtected) ||
             (!hasBusbar && !transformersParallelSecondary))
    | .postoTransformacao =>
      if outgoing && lv then !meshedUndergroundDispensed else false

/-- Facts for dispensing primary-side transformer protection under art. 62 § 7. -/
structure TransformerFacts where
  inst : Installation
  primaryKV : Nat
  kva : Nat
  singleTransformer : Bool
  /-- d): transformers forming a block with their supply lines -/
  blockWithLines : Bool
  /-- remote-end devices have characteristics that ensure the transformer's protection -/
  remoteEndProtects : Bool
  /-- specific internal-fault devices tripping the remote breakers -/
  internalFaultTripsRemote : Bool
  /-- e): supply network belongs to the same entity -/
  sameEntityNetwork : Bool
  /-- f): posto built to a type design made or approved by the inspection -/
  typeDesign : Bool
  /-- g): posto fed in antenna by a single underground cable -/
  antennaCable : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 7 (vigor 1985-12-05). Primary-side short-circuit protection in the
installation itself may be dispensed: d) block transformers in subestações, remote ends protecting, and (if primary
≥ 60 kV or power > 5000 kVA) internal-fault devices tripping the remote breakers; e) single transformer ≤ 30 kV and
≤ 2500 kVA in a subestação, same-entity network, remote ends protecting; f) single transformer ≤ 250 kVA in a posto to
type design; g) single transformer in a posto fed in antenna by underground cable, remote end protecting. -/
def primaryProtectionDispensable (t : TransformerFacts) : Bool :=
  let d := t.inst == .subestacao && t.blockWithLines && t.remoteEndProtects &&
    (!(decide (60 ≤ t.primaryKV) || decide (5000 < t.kva)) || t.internalFaultTripsRemote)
  let e := t.inst == .subestacao && t.singleTransformer && decide (t.primaryKV ≤ 30) && decide (t.kva ≤ 2500) &&
    t.sameEntityNetwork && t.remoteEndProtects
  let f := t.inst == .postoTransformacao && t.singleTransformer && decide (t.kva ≤ 250) && t.typeDesign
  let g := t.inst == .postoTransformacao && t.singleTransformer && t.antennaCable && t.remoteEndProtects
  d || e || f || g

/-- Source: Decreto 42895/1960 [anexo] art. 62 § 7 f) (vigor 1985-12-05). Under f) the specific internal-fault devices
are also dispensed. -/
def internalFaultDevicesDispensed (t : TransformerFacts) : Bool :=
  t.inst == .postoTransformacao && t.singleTransformer && decide (t.kva ≤ 250) && t.typeDesign

/-! ## Art. 65 — defeitos à terra -/

structure EarthFaultFacts where
  veryResistant : Bool
  /-- § 3 a): outgoing feeders with selective earth protection within 3 s -/
  selectiveFeederProtection : Bool
  /-- § 3 b): high-sensitivity detector at the busbar -/
  busbarSensitiveDetector : Bool
  /-- § 4 body: industrial network where sudden stop may cause grave consequences -/
  industrialGraveConsequences : Bool
  /-- § 4 a) to g), cumulative -/
  undergroundCables : Bool
  privateOrNoUpstreamPropagation : Bool
  neutralIsolatedOrCoil : Bool
  busbarDetectorAndFeederIdentification : Bool
  operationLimitedToIdentification : Bool
  insulationForTemporaryFault : Bool
  touchStepMeasures : Bool

/-- Source: Decreto 42895/1960 [anexo] art. 65 (vigor 1985-12-05). Maximum duration (s) of an earth fault before
automatic elimination: 3 s (§ 1); 3 min for very resistant faults when § 3 a) and b) hold; `none` (no time limit)
under the § 4 industrial derogation when all of a) to g) hold. -/
def maxFaultDuration (f : EarthFaultFacts) : Option Nat :=
  if f.industrialGraveConsequences && f.undergroundCables && f.privateOrNoUpstreamPropagation &&
     f.neutralIsolatedOrCoil && f.busbarDetectorAndFeederIdentification && f.operationLimitedToIdentification &&
     f.insulationForTemporaryFault && f.touchStepMeasures then none
  else if f.veryResistant && f.selectiveFeederProtection && f.busbarSensitiveDetector then some 180
  else some 3

/-- Source: Decreto 42895/1960 [anexo] art. 65 (vigor 1985-12-05). Compliance of an actual elimination time. -/
def faultEliminationOk (f : EarthFaultFacts) (seconds : Nat) : Bool :=
  match maxFaultDuration f with
  | none => true
  | some m => decide (seconds ≤ m)

/-- Without the § 4 derogation the limit is never above 3 minutes, and it is 3 s unless both § 3 conditions hold. -/
theorem fault_limit_bounds (f : EarthFaultFacts) (h : f.industrialGraveConsequences = false) :
    ∃ m, maxFaultDuration f = some m ∧ m ≤ 180 ∧
      (m ≠ 3 → f.selectiveFeederProtection = true ∧ f.busbarSensitiveDetector = true) := by
  unfold maxFaultDuration
  cases f.veryResistant <;> cases f.selectiveFeederProtection <;> cases f.busbarSensitiveDetector <;> simp [h]

/-! ## Art. 70, 71 — varas de manobra, quadros -/

/-- Source: Decreto 42895/1960 [anexo] art. 70 (vigor 1900-01-01). Operating pole: at least 0,50 m of insulating
material besides the handle; insulation test voltage at least five times the service voltage of the gear operated. -/
def operatingPoleOk (insulatingLengthMm testVolts serviceVolts : Nat) : Bool :=
  decide (500 ≤ insulatingLengthMm) && decide (5 * serviceVolts ≤ testVolts)

/-- Source: Decreto 42895/1960 [anexo] art. 71 (vigor 1900-01-01). If connections are not accessible from the front
and the board is wider than 1 m, a free rear space of at least 0,80 m across the whole width. -/
def switchboardRearOk (frontAccessible : Bool) (widthMm rearSpaceMm : Nat) : Bool :=
  frontAccessible || decide (widthMm ≤ 1000) || decide (800 ≤ rearSpaceMm)

/-! ## Art. 73 — bare HV parts indoors -/

/-- Source: Decreto 42895/1960 [anexo] art. 73 a) (vigor 1900-01-01). Height (mm) above the floor of bare HV parts:
at least 220 cm + 1 cm per kV of service voltage, and at least 2,50 m in passage or work places. -/
def heightOk (heightMm serviceVolts : Nat) (passageOrWork : Bool) : Bool :=
  decide (220000 + serviceVolts ≤ 100 * heightMm) && (!passageOrWork || decide (2500 ≤ heightMm))

/-- Source: Decreto 42895/1960 [anexo] art. 73 b) (vigor 1900-01-01). Inside cells or behind guards; in passage or work
places the guards not less than 2 m from the floor. -/
def guardedOk (inCellOrGuarded : Bool) (guardHeightMm : Nat) (passageOrWork : Bool) : Bool :=
  inCellOrGuarded && (!passageOrWork || decide (2000 ≤ guardHeightMm))

/-- Source: Decreto 42895/1960 [anexo] art. 73 (vigor 1900-01-01). Bare HV parts are allowed indoors only under a) or
b). -/
def bareHvPartsAllowed (heightMm serviceVolts : Nat) (passageOrWork inCellOrGuarded : Bool) (guardHeightMm : Nat) :
    Bool :=
  heightOk heightMm serviceVolts passageOrWork || guardedOk inCellOrGuarded guardHeightMm passageOrWork

inductive Enclosure where
  /-- doors of sheet or mesh, total height -/
  | door (heightMm : Nat)
  /-- fences starting at `bottomMm` and reaching `topMm` -/
  | fence (bottomMm topMm : Nat)
  /-- gates or balustrades -/
  | gate (heightMm : Nat)
  deriving Repr

/-- Source: Decreto 42895/1960 [anexo] art. 73 § 1 (vigor 1900-01-01). Cell enclosures: doors ≥ 1,60 m; fences from at
most 0,80 m up to at least 1,60 m, only if no bare conductor inside is below 0,80 m; gates or balustrades 0,90 m
(read as a minimum). -/
def enclosureOk (e : Enclosure) (lowestBareConductorMm : Nat) : Bool :=
  match e with
  | .door h => decide (1600 ≤ h)
  | .fence b t => decide (b ≤ 800) && decide (1600 ≤ t) && decide (800 ≤ lowestBareConductorMm)
  | .gate h => decide (900 ≤ h)

/-- In passage or work places the 2,50 m floor of a) binds up to 30 kV; from 30 kV the per-kV formula is the binding
one (both coincide at 30 kV). -/
theorem passage_floor_binds_below_30kV (h V : Nat) :
    (V ≤ 30000 → (heightOk h V true = true ↔ 2500 ≤ h)) ∧
    (30000 ≤ V → (heightOk h V true = true ↔ 220000 + V ≤ 100 * h)) := by
  constructor <;> intro hV <;> simp [heightOk] <;> omega

/-! ## Art. 75 — locais de passagem -/

/-- Source: Decreto 42895/1960 [anexo] art. 75 (vigor 1900-01-01). Corridors and passage places: free height ≥ 2 m and
a free width ≥ 0,80 m in front of operating handles or of the enclosures of art. 73 § 1. -/
def passageOk (freeHeightMm freeWidthMm : Nat) : Bool :=
  decide (2000 ≤ freeHeightMm) && decide (800 ≤ freeWidthMm)

inductive StairKind where
  | stair
  | wallLadder
  deriving DecidableEq, Repr

/-- Source: Decreto 42895/1960 [anexo] art. 75 § único (vigor 1900-01-01). Communication between floors: stairs at
least 0,70 m wide; wall ladders at least 0,50 m wide with openings protected by balustrades, only for access to
underground installations or floors without frequent operations. -/
def stairOk (k : StairKind) (widthMm : Nat) (undergroundOrInfrequent openingsBalustraded : Bool) : Bool :=
  match k with
  | .stair => decide (700 ≤ widthMm)
  | .wallLadder => undergroundOrInfrequent && openingsBalustraded && decide (500 ≤ widthMm)

end Law.Acts.Decreto_42895_1960.P013
