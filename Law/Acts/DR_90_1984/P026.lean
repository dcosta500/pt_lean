import Law.Common

/-!
# DR 90/1984 (Regulamento de Segurança de Redes de Distribuição de Energia Eléctrica em Baixa
# Tensão), batch 026: public lighting, crossings and neighbourhoods (arts. 70–108)

## Articles formalized (all `[anexo]`, vigor 1900-01-01)
* art. 70 (wiring of lighting columns: 450 V/750 V, copper ≥ 1,5 mm², no splices, no traction on
  terminals, protected lantern entries; n.º 3: flexible 300 V/500 V cable inside columns when the
  ballasts sit in the lanterns),
* art. 71 (public-lighting circuits: voltage drop within art. 9 n.º 4; derivations not bare and
  ≥ 4 mm²; power factor «adequado», ≥ 0,85 per the comentário),
* art. 73 (road crossings: 6 m; motorways 7 m), art. 75 (crossing spans ≤ 50 m «em regra»),
* art. 77 (poles at road crossings: fall must not reach the carriageway; ≥ 5 m from the motorway
  zone; n.º 2 national roads),
* art. 78 (water crossings: H = h + 1 with minimum 6 m; non-navigable 3 m above high water and 5 m
  above low water), art. 79 (cable-cars: 2 m above, 3 m below),
* art. 83 (non-electrified railways: 7 m above rails), art. 84 (rail spans ≤ 50 m; angle ≥ 75°),
  art. 85 (poles near railways; n.º 2 reduction),
* art. 88 (crossings with urban traction lines: 1,30 m; guard at 0,70 m or insulated line at 0,50 m;
  0,30 m above the espia on common supports; breaking force ≥ 500 daN; n.º 4),
* art. 89 (LV/LV crossings on different supports: 1 m / 0,25 m / 0,50 m), art. 90 and art. 107
  (crossings and neighbourhoods on a common support: art. 51 distances),
* art. 92 (LV/HV crossing: D = 1,5 + (U + 0,5 L)/100, min 2 m; 2 m to supports; HV cables 2 m),
* art. 93 (LV/telecom on different supports: LV above as a rule; telecom above with one of three
  solutions; guard-wire / net construction by crossing angle), art. 95 (insulated telecom lines:
  breaking force below / above 500 daN), art. 96 (LV/telecom on a common support),
* art. 98 (neighbourhood of roads: ground clearance of art. 47, and art. 77 n.º 2),
* art. 100 (non-electrified railways 1,50 m), art. 103 (electrified railways 2 m; no span from which
  conductors can reach live parts), art. 105 (urban traction neighbourhood: 1,30 m; reduction;
  common support 0,75 m / 0,25 m), art. 106 (LV/LV neighbourhood: 2 m; both insulated 0,05 m),
  art. 108 (LV/HV neighbourhood: D = 1,5 + U/100, min 2 m; HV cables 2 m).
* Out-of-batch facts read in this session (DB): art. 9 n.º 4 (±8 % of nominal voltage, for art. 71
  n.º 1), art. 47 n.ºs 1–4 (ground clearance 5 m / 3 m / 2,25 m / 2 m, for art. 98), art. 51 n.ºs 1,
  3, 4, 5 (distances between conductors, for arts. 90 and 107; its n.º 2 formula is
  «(ver documento original)» and is a parameter here), art. 94 n.º 2 (0,50 m, for art. 95).

## Modelling choices and readings
* Lengths in millimetres (`Nat`), sections in tenths of mm², voltages in V (cables) or kV (HV lines),
  forces in daN, angles in degrees, power factor in thousandths. Formula inputs of arts. 92 and 108
  (U in kV, L in m) are naturals; the formulas are linear, so `1500 + 10 U + 5 L` mm is exact.
* «Não possam atingir» (arts. 77, 85): the pole's fall reach (an input, essentially its height) is
  strictly below its distance to the carriageway / nearest rail.
* «Em regra» (arts. 75, 84 n.º 1, 71 n.º 5) and every «adequado», «devidamente justificados»,
  «projectos-tipo», «acordo prévio» are `Bool` inputs.
* Art. 78 b): both conditions apply together; levels are heights over a common datum.
* Art. 88 n.º 1 is read as two conditions: the 1,30 m clearance and one of the solutions a)/b).
  Read literally, the 1,30 m binds «os condutores … e os elementos sob tensão» in every direction,
  which makes the 0,70 m and 0,50 m heights of a)/b) never binding (`art88_literal_alineas_subsumed`);
  the likely intent (cf. art. 105 n.º 1 «em projecção horizontal … 1,30 m») is horizontal clearance.
  Both are encoded (`art88Ok` takes the clearance measure as an input).
* Art. 95: «inferior a 500 daN» and «superior a 500 daN» are read strictly (see Findings).
* Art. 98 points to art. 47, whose n.ºs 2–4 relax the 5 m for ramais only; those reductions are kept.

## Findings
* `art95_gap_at_500`: art. 95 treats the resistant element as a bare telecom conductor «se a sua
  força de rotura for inferior a 500 daN» and sends to art. 94 n.º 2 «Se a força de rotura for
  superior a 500 daN». An element rated exactly 500 daN is in neither sentence (art. 88 n.º 3, in
  the same regulation, uses «não … inferior a 500 daN», so it is a realistic rating). Only this gap
  between the two sentences is claimed. That the crossing has no rule is not: a contrario of the
  first sentence the element is not a bare conductor, and the general distances of art. 94 n.º 1
  apply.

## Notes (not findings)
* `htCrossing_ge_htNeighbour`, `htCrossing_floor_binds_iff`: the art. 92 crossing distance is never
  below the art. 108 neighbourhood distance; the 2 m floor of art. 92 binds iff 2U + L < 100.
* `art106_vs_art89`: two bare LV lines must stay 2 m apart when running side by side but only 1 m
  where they cross; for two insulated lines it is the reverse (0,05 m vs 0,25 m). Different geometry;
  recorded, not a finding.
* Art. 77 n.º 1 covers «vias rápidas e auto-estradas», but the 5 m floor is stated only «em relação ao
  limite da zona da auto-estrada»; for vias rápidas only the fall rule applies (as encoded).
* Art. 85 n.º 2 and art. 105 n.º 2 allow reductions with no stated floor (`art105_reduction_unbounded`).
* Art. 95's reference to «n.º 2 do artigo anterior» (art. 94 n.º 2) reduces the distance only when the
  LV line is insulated; with a bare LV line art. 94 n.º 1 a) (1 m) remains. Read as written.
* Art. 70 b) sets no minimum section for non-copper conductors. The comentários (cable type FVV,
  road-administration practice in arts. 77 and 98) are informative and not encoded, except the
  0,85 power-factor reading of art. 71.

## Left out
Art. 70 n.º 2, art. 71 n.ºs 3, 4, 6 and art. 77 n.º 2 as content (only as `Bool` inputs); the art. 51
n.º 2 formula (missing in the DB).
-/

namespace Law.Acts.DR_90_1984.P026

/-! ## Art. 70 — wiring of lighting columns -/

structure ColumnWiring where
  /-- a): bundled insulated conductors (torçada) or cables. -/
  bundledOrCable : Bool
  /-- Rated voltage U0/U in volts. -/
  ratedU0 : Nat
  ratedU : Nat
  copper : Bool
  /-- Cross-section in tenths of mm². -/
  section10 : Nat
  noSplices : Bool
  noTractionOnTerminals : Bool
  lanternEntriesProtected : Bool
  /-- n.º 2: complies with the projectos-tipo. -/
  typeProjectOk : Bool
  /-- n.º 3 facts. -/
  ballastsInLanterns : Bool
  insideColumn : Bool
  flexibleCable : Bool

/-- Source: DR 90/1984 [anexo] art. 70 n.º 1 a) (vigor 1900-01-01). Rating ≥ 450 V/750 V, or (n.º 3) flexible cable ≥ 300 V/500 V inside the column when the ballasts are in the lanterns. -/
def art70RatingOk (w : ColumnWiring) : Bool :=
  (w.bundledOrCable && w.ratedU0 ≥ 450 && w.ratedU ≥ 750) ||
  (w.ballastsInLanterns && w.insideColumn && w.flexibleCable && w.ratedU0 ≥ 300 && w.ratedU ≥ 500)

/-- Source: DR 90/1984 [anexo] art. 70 n.º 1 b) (vigor 1900-01-01). Wiring of lighting columns: rating (incl. n.º 3), copper ≥ 1,5 mm², no splices, no traction on terminals, protected lantern entries, projectos-tipo (n.º 2). -/
def art70Ok (w : ColumnWiring) : Bool :=
  art70RatingOk w && (!w.copper || w.section10 ≥ 15) && w.noSplices &&
  w.noTractionOnTerminals && w.lanternEntriesProtected && w.typeProjectOk

/-- Source: DR 90/1984 [anexo] art. 70 n.º 3 (vigor 1900-01-01). The n.º 3 relaxation: 300 V/500 V flexible cable allowed only inside the column with ballasts in the lantern. -/
def art70n3Applies (w : ColumnWiring) : Bool :=
  w.ballastsInLanterns && w.insideColumn && w.flexibleCable

/-- Outside the n.º 3 case a cable rated below 450 V/750 V is never accepted. -/
theorem art70_low_rating_needs_n3 (w : ColumnWiring) (h : w.ratedU0 < 450) (hok : art70Ok w = true) :
    art70n3Applies w = true := by
  rcases w with ⟨b, u0, u, c, s, n1, n2, n3, t, bl, ic, fl⟩
  cases bl <;> cases ic <;> cases fl <;> simp_all [art70Ok, art70RatingOk, art70n3Applies] <;> omega

/-! ## Art. 71 — public-lighting circuits -/

structure LightingCircuit where
  nominalV : Nat
  /-- Voltage drop at the farthest point, worst conditions (V). -/
  worstDropV : Nat
  derivationBare : Bool
  /-- Derivation section in tenths of mm². -/
  derivationSection10 : Nat
  typeProjectOk : Bool
  lampCharacteristicsConsidered : Bool
  /-- n.º 5 «valor adequado» (in rule); see `art71PfCommentMin`. -/
  powerFactorAdequate : Bool
  crossingRulesOk : Bool

/-- Source: DR 90/1984 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Voltage variation at any point ≤ 8 % of nominal (as a percentage). -/
def art9MaxVariationPct : Nat := 8

/-- Source: DR 90/1984 [anexo] art. 71 n.º 5 (vigor 1900-01-01). Comentário: power factor «adequado» when not below 0,85 (thousandths). -/
def art71PfCommentMin : Nat := 850

/-- Power factor adequacy under the comentário reading. -/
def pfAdequateByComment (pfThousandths : Nat) : Bool := pfThousandths ≥ art71PfCommentMin

/-- Source: DR 90/1984 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Public lighting circuit: drop ≤ art. 9 n.º 4 limit (n.º 1), derivations not bare and ≥ 4 mm² (n.º 2), n.ºs 3–6 as inputs. -/
def art71Ok (c : LightingCircuit) : Bool :=
  c.worstDropV * 100 ≤ art9MaxVariationPct * c.nominalV &&
  !c.derivationBare && c.derivationSection10 ≥ 40 &&
  c.typeProjectOk && c.lampCharacteristicsConsidered && c.powerFactorAdequate && c.crossingRulesOk

/-- Derivations to columns (≥ 4 mm², art. 71) are never thinner than the copper inside columns
    (≥ 1,5 mm², art. 70). -/
theorem art71_derivation_ge_art70 (c : LightingCircuit) (h : art71Ok c = true) :
    c.derivationSection10 ≥ 15 := by
  simp [art71Ok] at h; omega

/-! ## Ground clearance: art. 73 (crossings), art. 47 via art. 98 (neighbourhoods) -/

inductive Road
  | motorway
  /-- Roads, streets or paths, public or private, with motor or animal-drawn traffic. -/
  | other
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Conductor-to-ground minimum over road crossings: 6 m; motorways 7 m (n.º 2). -/
def art73CrossingMin : Road → Nat
  | .motorway => 7000
  | .other => 6000

/-- Where the conductor runs, for art. 47. -/
inductive Art47Case
  | general
  /-- n.º 2: ramal over the plot it supplies. -/
  | ramalOverOwnPlot
  /-- n.º 3: torçada ramal on a façade. -/
  | ramalTorcadaFacade
  /-- n.º 4: cable ramal on a façade. -/
  | ramalCableFacade
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Ground clearance 5 m (save art. 73); ramais 3 m / 2,25 m / 2 m (n.ºs 2–4). -/
def art47GroundMin : Art47Case → Nat
  | .general => 5000
  | .ramalOverOwnPlot => 3000
  | .ramalTorcadaFacade => 2250
  | .ramalCableFacade => 2000

/-- Source: DR 90/1984 [anexo] art. 98 (vigor 1900-01-01). Near roads: ground clearance per art. 47, plus art. 77 n.º 2 (no harm to traffic, water flow, tree planting). -/
def art98Ok (case : Art47Case) (groundClearance : Nat)
    (noTrafficHarm noWaterObstruction noPlantingHindrance : Bool) : Bool :=
  groundClearance ≥ art47GroundMin case && noTrafficHarm && noWaterObstruction && noPlantingHindrance

/-- A crossing always needs at least 1 m more ground clearance than any neighbourhood case. -/
theorem crossing_exceeds_neighbourhood (r : Road) (c : Art47Case) :
    art73CrossingMin r ≥ art47GroundMin c + 1000 := by
  cases r <;> cases c <;> decide

/-! ## Spans: arts. 75, 84 -/

/-- Source: DR 90/1984 [anexo] art. 75 (vigor 1900-01-01). Road crossing spans ≤ 50 m, as a rule (`exception` = justified departure). -/
def art75SpanOk (span : Nat) (exception : Bool) : Bool := span ≤ 50000 || exception

/-- Source: DR 90/1984 [anexo] art. 84 n.º 1 (vigor 1900-01-01). Railway crossing spans ≤ 50 m as a rule; n.º 2 angle with the track ≥ 75° unless following a way crossing at a smaller angle. -/
def art84Ok (span : Nat) (exception : Bool) (angleDeg : Nat) (alongCrossingWay : Bool) : Bool :=
  (span ≤ 50000 || exception) && (angleDeg ≥ 75 || alongCrossingWay)

/-! ## Pole siting: arts. 77, 85 -/

structure PoleSiting where
  /-- Fall reach of the pole in any direction. -/
  fallReach : Nat
  /-- Distance to the carriageway (art. 77) or nearest rail (art. 85). -/
  distToProtected : Nat
  /-- Distance to the limit of the motorway / railway zone. -/
  distToZoneLimit : Nat

/-- Source: DR 90/1984 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Poles of crossings of vias rápidas/motorways: fall cannot reach the carriageway; motorway: ≥ 5 m from the zone limit. -/
def art77n1Ok (p : PoleSiting) (isMotorway : Bool) : Bool :=
  p.fallReach < p.distToProtected && (!isMotorway || p.distToZoneLimit ≥ 5000)

/-- Source: DR 90/1984 [anexo] art. 77 n.º 2 (vigor 1900-01-01). National-road crossing poles: no harm to traffic, water flow or tree planting (judgment inputs). -/
def art77n2Ok (noTrafficHarm noWaterObstruction noPlantingHindrance : Bool) : Bool :=
  noTrafficHarm && noWaterObstruction && noPlantingHindrance

/-- Source: DR 90/1984 [anexo] art. 85 n.º 1 (vigor 1900-01-01). Poles at non-electrified railway crossings: fall cannot reach the nearest rail, ≥ 5 m from the railway zone; n.º 2 reduction if serving the railway and justified. -/
def art85Ok (p : PoleSiting) (servesRailway justified : Bool) : Bool :=
  (p.fallReach < p.distToProtected && p.distToZoneLimit ≥ 5000) || (servesRailway && justified)

/-! ## Water crossings and cable-cars: arts. 78, 79 -/

/-- Source: DR 90/1984 [anexo] art. 78 a) (vigor 1900-01-01). Navigable stretch: height above highest water H = h + 1 m, minimum 6 m (h = tallest boat). -/
def art78NavigableMin (boatHeight : Nat) : Nat := max (boatHeight + 1000) 6000

/-- Source: DR 90/1984 [anexo] art. 78 b) (vigor 1900-01-01). Non-navigable: ≥ 3 m above highest water and ≥ 5 m above low water (levels over a common datum). -/
def art78NonNavigableOk (conductor highWater lowWater : Nat) : Bool :=
  conductor ≥ highWater + 3000 && conductor ≥ lowWater + 5000

/-- The low-water condition of art. 78 b) is the binding one exactly when the high and low water
    levels differ by at most 2 m. -/
theorem art78_lowwater_binds_iff (high low : Nat) :
    (max (high + 3000) (low + 5000) = low + 5000) ↔ high ≤ low + 2000 := by
  omega

inductive CableCarSide | linesAbove | linesBelow
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 79 (vigor 1900-01-01). Distance to a cable-car installation: 2 m if the lines pass above, 3 m if below. -/
def art79Min : CableCarSide → Nat
  | .linesAbove => 2000
  | .linesBelow => 3000

/-! ## Railways: arts. 83, 100, 103 -/

/-- Source: DR 90/1984 [anexo] art. 83 (vigor 1900-01-01). Crossing a non-electrified railway: conductors ≥ 7 m above the rails. -/
def art83Ok (heightAboveRails : Nat) : Bool := heightAboveRails ≥ 7000

/-- Source: DR 90/1984 [anexo] art. 100 (vigor 1900-01-01). Neighbourhood of non-electrified railways: horizontal distance to the rolling-stock profile ≥ 1,50 m. -/
def art100Ok (horizontal : Nat) : Bool := horizontal ≥ 1500

/-- Source: DR 90/1984 [anexo] art. 103 (vigor 1900-01-01). Electrified railways: horizontal ≥ 2 m to the rolling stock and contact line; no span from which conductors can reach live parts by pole failure or conductor break. -/
def art103Ok (horizontal : Nat) (canReachLiveParts : Bool) : Bool :=
  horizontal ≥ 2000 && !canReachLiveParts

/-- Any placement acceptable next to an electrified railway is acceptable next to a
    non-electrified one. -/
theorem art103_stricter_than_art100 (h : Nat) (b : Bool) (hok : art103Ok h b = true) :
    art100Ok h = true := by
  simp [art103Ok, art100Ok] at *; omega

/-! ## LV conductor kinds -/

/-- Bare conductors, or insulated (torçada, self-supporting cables, messenger-suspended cables). -/
inductive LineKind | bare | insulated
  deriving DecidableEq, Repr

/-! ## Art. 88 — crossing urban/suburban traction lines -/

inductive TractionSolution
  /-- a): guard of ≥ 2 wires, symmetric, earthed or insulated for the contact-line voltage. -/
  | guard (heightAboveLive : Nat) (wires : Nat) (symmetric earthedOrInsulated : Bool)
    (insulatedGuard preventsContactOnBreak : Bool)
  /-- b): torçada / self-supporting / messenger cables on the LV line. -/
  | insulatedLine (heightAboveLive : Nat)

/-- Source: DR 90/1984 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Clearance 1,30 m to live parts; guard at ≥ 0,70 m (≥ 2 wires; n.º 4 if insulated) or insulated line at ≥ 0,50 m; on common supports ≥ 0,30 m over the espia (n.º 2); breaking force ≥ 500 daN (n.º 3). -/
def art88Ok (clearance : Nat) (sol : TractionSolution) (commonSupports : Bool)
    (aboveEspia : Nat) (breakingForceDaN : Nat) : Bool :=
  clearance ≥ 1300 && breakingForceDaN ≥ 500 &&
  match sol with
  | .guard h w sym earth ins prevents =>
      h ≥ 700 && w ≥ 2 && sym && earth && (!ins || prevents)
  | .insulatedLine h => h ≥ 500 && (!commonSupports || aboveEspia ≥ 300)

/-- Literal reading of art. 88 n.º 1: if the 1,30 m binds the distance in every direction, the
    vertical heights of a) and b) are at least the clearance, so their 0,70 m and 0,50 m floors never
    bind. -/
theorem art88_literal_alineas_subsumed (minDist vertical : Nat) (hle : minDist ≤ vertical)
    (h : minDist ≥ 1300) : vertical ≥ 700 ∧ vertical ≥ 500 := by omega

/-! ## Arts. 89, 106 — LV/LV on different supports -/

/-- Source: DR 90/1984 [anexo] art. 89 n.º 1 (vigor 1900-01-01). LV/LV crossing, different supports: bare/bare 1 m; insulated/insulated 0,25 m (n.º 2); any other case 0,50 m (n.º 3). -/
def art89Min : LineKind → LineKind → Nat
  | .bare, .bare => 1000
  | .insulated, .insulated => 250
  | _, _ => 500

/-- Replacing a line by an insulated one never raises the art. 89 distance. -/
theorem art89_monotone (a b : LineKind) :
    art89Min .insulated b ≤ art89Min a b ∧ art89Min a .insulated ≤ art89Min a b := by
  cases a <;> cases b <;> decide

/-- Source: DR 90/1984 [anexo] art. 106 n.º 1 (vigor 1900-01-01). LV/LV neighbourhood, different supports: 2 m; 0,05 m if both insulated (n.º 2). -/
def art106Min : LineKind → LineKind → Nat
  | .insulated, .insulated => 50
  | _, _ => 2000

/-- Bare lines must be farther apart side by side than crossing; insulated lines the reverse. -/
theorem art106_vs_art89 :
    art106Min .bare .bare > art89Min .bare .bare ∧
    art106Min .insulated .insulated < art89Min .insulated .insulated := by decide

/-! ## Arts. 90, 107 — common supports, via art. 51 -/

/-- Pair of conductors for art. 51. -/
inductive Art51Pair
  /-- n.º 1: bare conductors. -/
  | bareBare
  /-- n.º 3: derived bare conductor vs conductor of different polarity of the main run. -/
  | bareDerivation
  /-- n.º 4: torçada of distinct canalizações. -/
  | torcadaTorcada
  /-- n.º 4: messenger-suspended cables. -/
  | suspendedCables
  /-- n.º 5: bare vs torçada / self-supporting / suspended cables. -/
  | bareInsulated
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Minimum distances between conductors: 0,25 m; derivations 0,10 m (n.º 3); torçada 0,05 m, suspended cables 0,10 m (n.º 4); bare/insulated 0,10 m (n.º 5); n.º 2 (snow zones or spans > 50 m) is a formula missing from the DB: parameter `n2Min`. -/
def art51Min (p : Art51Pair) (snowOrLongSpan : Bool) (n2Min : Nat) : Nat :=
  match p with
  | .bareBare => if snowOrLongSpan then max 250 n2Min else 250
  | .bareDerivation => 100
  | .torcadaTorcada => 50
  | .suspendedCables => 100
  | .bareInsulated => 100

/-- Source: DR 90/1984 [anexo] art. 90 (vigor 1900-01-01). LV/LV crossing on a common support: art. 51 distances. -/
def art90Ok (p : Art51Pair) (snowOrLongSpan : Bool) (n2Min dist : Nat) : Bool :=
  dist ≥ art51Min p snowOrLongSpan n2Min

/-- Source: DR 90/1984 [anexo] art. 107 (vigor 1900-01-01). LV/LV neighbourhood on common supports: art. 51 distances. -/
def art107Ok (p : Art51Pair) (snowOrLongSpan : Bool) (n2Min dist : Nat) : Bool :=
  dist ≥ art51Min p snowOrLongSpan n2Min

/-! ## Arts. 92, 108 — LV and HV lines -/

/-- Source: DR 90/1984 [anexo] art. 92 n.º 1 a) (vigor 1900-01-01). D = 1,5 + (U + 0,5 L)/100 m, in mm: 1500 + 10 U + 5 L (U kV of the upper line, L m to its nearest support). -/
def art92Formula (U L : Nat) : Nat := 1500 + 10 * U + 5 * L

/-- Source: DR 90/1984 [anexo] art. 92 n.º 2 (vigor 1900-01-01). LV/HV crossing between conductors: max(2 m, formula); 2 m if the HV line is in insulated cables. -/
def art92CrossingMin (hvCable : Bool) (U L : Nat) : Nat :=
  if hvCable then 2000 else max 2000 (art92Formula U L)

/-- Source: DR 90/1984 [anexo] art. 92 n.º 1 b) (vigor 1900-01-01). Lower line (max sag, wind) to the supports of the other: 2 m. -/
def art92SupportMin : Nat := 2000

/-- Source: DR 90/1984 [anexo] art. 108 n.º 1 (vigor 1900-01-01). LV/HV neighbourhood, horizontal: max(2 m, 1,5 + U/100 m); 2 m for HV cables (n.º 2). -/
def art108Min (hvCable : Bool) (U : Nat) : Nat :=
  if hvCable then 2000 else max 2000 (1500 + 10 * U)

theorem htCrossing_ge_htNeighbour (c : Bool) (U L : Nat) :
    art92CrossingMin c U L ≥ art108Min c U := by
  cases c <;> simp only [art92CrossingMin, art108Min, art92Formula, if_true, if_false, Bool.false_eq_true] <;> omega

theorem htCrossing_floor_binds_iff (U L : Nat) :
    art92CrossingMin false U L = 2000 ↔ 2 * U + L ≤ 100 := by
  simp only [art92CrossingMin, art92Formula, if_false, Bool.false_eq_true]; omega

theorem art92_monotone (U U' L L' : Nat) (hU : U ≤ U') (hL : L ≤ L') :
    art92CrossingMin false U L ≤ art92CrossingMin false U' L' := by
  simp only [art92CrossingMin, art92Formula, if_false, Bool.false_eq_true]; omega

/-! ## Arts. 93, 95, 96 — LV and telecommunication lines -/

/-- Guard device of art. 93 n.º 3. -/
structure GuardDevice where
  wires : Nat
  /-- Distance of the guard wires from the LV conductors. -/
  distToLV : Nat
  /-- Horizontal distance between the outer guard wires' vertical planes. -/
  outerSeparation : Nat
  outerNotInsideLVOuter : Bool
  /-- Offset of each outer guard plane from the outer LV conductor. -/
  outerOffset : Nat
  /-- ≤ 30° crossings: net mesh size, and coverage of the zone within 1 m horizontally. -/
  meshSize : Nat
  netCoversZone : Bool
  earthedProperly : Bool

/-- Source: DR 90/1984 [anexo] art. 93 n.º 3 (vigor 1900-01-01). Guard: angle > 30°: ≥ 2 wires ≥ 0,20 m from LV, outer planes ≥ 0,20 m apart, not inside, ≤ 0,10 m off; angle ≤ 30°: plus a net with mesh ≤ 0,50 m covering the zone < 1 m. -/
def art93GuardOk (angleDeg : Nat) (g : GuardDevice) : Bool :=
  let wiresOk := g.wires ≥ 2 && g.distToLV ≥ 200 && g.outerSeparation ≥ 200 &&
    g.outerNotInsideLVOuter && g.outerOffset ≤ 100
  g.earthedProperly && wiresOk && (angleDeg > 30 || (g.meshSize ≤ 500 && g.netCoversZone))

inductive TelecomAboveSolution
  /-- a): guard device, only if both lines are bare. -/
  | guard (g : GuardDevice)
  /-- b): insulated LV line. -/
  | insulatedLV
  /-- c): weather-resistant insulated telecom conductors. -/
  | insulatedTelecom

/-- Source: DR 90/1984 [anexo] art. 93 n.º 1 (vigor 1900-01-01). LV above telecom (different supports) as a rule; telecom above only with technical/cost difficulty and one of the n.º 2 solutions. -/
def art93Ok (lvAbove : Bool) (difficulty : Bool) (bothBare : Bool) (angleDeg : Nat)
    (sol : Option TelecomAboveSolution) : Bool :=
  lvAbove ||
  (difficulty && match sol with
    | some (.guard g) => bothBare && art93GuardOk angleDeg g
    | some .insulatedLV => true
    | some .insulatedTelecom => true
    | none => false)

/-- What art. 95 sends an insulated telecom line passing above to. -/
inductive Art95Regime
  /-- Treated as a bare telecom conductor: one of the solutions of art. 93 n.º 2. -/
  | asBareArt93n2
  /-- Art. 94 n.º 2. -/
  | art94n2
  deriving DecidableEq, Repr

/-- Source: DR 90/1984 [anexo] art. 95 (vigor 1900-01-01). Breaking force of the resistant element
< 500 daN → art. 93 n.º 2; > 500 daN → art. 94 n.º 2; exactly 500: in neither sentence (`none`), so
only the general distances of art. 94 n.º 1 apply. -/
def art95Regime (breakingForceDaN : Nat) : Option Art95Regime :=
  if breakingForceDaN < 500 then some .asBareArt93n2
  else if breakingForceDaN > 500 then some .art94n2
  else none

/-- Finding, in the two sentences of art. 95 only: they classify every breaking force except exactly
500 daN. The crossing still has a rule, the general distances of art. 94 n.º 1. -/
theorem art95_gap_at_500 :
    art95Regime 500 = none ∧ ∀ f, f ≠ 500 → (art95Regime f).isSome := by
  refine ⟨by decide, fun f hf => ?_⟩
  unfold art95Regime
  by_cases h1 : f < 500
  · simp [h1]
  · have : f > 500 := by omega
    simp [h1, this]

/-- Source: DR 90/1984 [anexo] art. 94 n.º 2 (vigor 1900-01-01). Conductor distance LV/telecom crossing: 1 m, reducible to 0,50 m with an insulated LV line. -/
def art94ConductorMin : LineKind → Nat
  | .bare => 1000
  | .insulated => 500

/-- Source: DR 90/1984 [anexo] art. 96 n.º 1 (vigor 1900-01-01). LV/telecom crossing on a common support: LV always above; ≥ 0,75 m (bare) or ≥ 0,25 m (insulated) (n.º 2). -/
def art96Min : LineKind → Nat
  | .bare => 750
  | .insulated => 250

def art96Ok (lvAbove : Bool) (k : LineKind) (dist : Nat) : Bool := lvAbove && dist ≥ art96Min k

/-! ## Art. 105 — neighbourhood of urban/suburban traction lines -/

/-- Source: DR 90/1984 [anexo] art. 105 n.º 1 (vigor 1900-01-01). Horizontal ≥ 1,30 m to live parts of the contact line; n.º 2 reduction if insulated and with prior agreement (no floor stated). -/
def art105HorizontalOk (horizontal : Nat) (k : LineKind) (priorAgreement : Bool) : Bool :=
  horizontal ≥ 1300 || (k == .insulated && priorAgreement)

/-- Source: DR 90/1984 [anexo] art. 105 n.º 3 (vigor 1900-01-01). Same support as the traction line: LV above the contact-line fixing point, vertical ≥ 0,75 m (bare) / 0,25 m (insulated). -/
def art105SameSupportMin : LineKind → Nat
  | .bare => 750
  | .insulated => 250

def art105SameSupportOk (aboveFixing : Bool) (k : LineKind) (vertical : Nat) : Bool :=
  aboveFixing && vertical ≥ art105SameSupportMin k

/-- Art. 96 (telecom, common support) and art. 105 n.º 3 (traction, same support) use the same
    vertical distances. -/
theorem art96_eq_art105n3 (k : LineKind) : art96Min k = art105SameSupportMin k := by
  cases k <;> rfl

/-- Art. 105 n.º 2 has no floor: with an insulated line and agreement any horizontal distance passes. -/
theorem art105_reduction_unbounded (d : Nat) : art105HorizontalOk d .insulated true = true := by
  simp [art105HorizontalOk]

end Law.Acts.DR_90_1984.P026
