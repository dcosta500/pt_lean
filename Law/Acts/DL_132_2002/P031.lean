import Law.Common

/-!
# DL 132/2002 (Regulamento da instalação dos dispositivos de iluminação e de sinalização luminosa
# dos veículos de duas ou três rodas) — batch 031

## Articles formalized (all from `[anexo]`)
* art. 3 (definitions: the 60 % rule for a «luz única», the light functions n.os 7–19),
* art. 4 (which illuminating-surface definition applies to which light function),
* art. 12 (homologation; exemption for low-power mopeds; retro-reflective additions; auxiliary light sources;
  engine-linked activation tied to the main control switch),
* Capítulo II: art. 16, 24, 32, 33, 38, 41, 42, 49, 50, 57, 58, 65, 66, 71, 72, 81, 82
  (lateral placement, mounting heights, separations, visibility angles, flashing timing and frequency),
* Capítulo III: art. 96, 104, 109-A, 112.

Units: lengths in mm (`Nat`), angles in whole degrees, luminous intensity in cd, times in ms, flashing
frequency in periods per minute, headlamp inclinations in **tenths of a percent downward** (`15` = −1,5 %).

## Modelling choices and readings
* A height band `⟨lo, hi⟩` is inclusive at both ends («no mínimo», «no máximo»).
* «pode ser reduzido a 5º, se a altura … for inferior a 750 mm»: the required downward vertical angle is 5º
  below 750 mm and 15º otherwise (`minDownAngle`). The concession is reachable for every light that has it
  (`downAngleConcession_reachable`).
* Art. 32 n.º 1 / 112 n.º 1 table: the indicator's rated minimum intensity selects the highest row not above it;
  «=<20 mm» (400 cd) is read as «no minimum separation» (`0`). Below 90 cd no row applies (`none`).
* Art. 16/24/96/104 lateral placement share one rule (`lateralFront`); art. 49 a) for front position lamps omits
  the «ao lado» clause and b) has no exception (`lateralPosFront`); `lateralPosFront_vs_lateralFront` gives the
  exact differences. In art. 104 a) ii) the exception applies when *any* other front light is beside it; in
  art. 16/24/96 b) only an independent light of the other beam type; the Bool input `otherBeside` stands for
  whichever light the article names.
* Art. 38 n.os 4–5 (alternating current) overlap at exactly 50 % of the regime; the bands are nested so the
  overlap is harmless (`ac_bands_nested`). No frequency rule is stated for regimes outside idle..100 % (`none`).
* Art. 109-A n.os 5–6: «entre -1,5 % e 2,0 %» is read as −1,5 % … −2,0 % (missing minus sign; read literally the
  change is harmless because n.os 2–4 never allow an initial setting above −1,0 %). The two conditions of each
  number overlap at an initial −1,5 %, where both apply (`aim_at_15_both_apply`). The device permission in
  n.º 5 (external manual adjuster) and n.º 6 (automatic leveller) is modelled as an explicit permission only.

## Notes (not findings)
* Art. 4 n.º 2 says «abertura total do retro-reflector» where the context (headlamp definition) means the
  reflector; harmless.
* Art. 4 (vigor 1900-01-01) was not updated when art. 3 n.º 19 (daytime running light) was added, so no
  illuminating-surface definition covers it (`surfaceDef_none_iff_drl`).
* Art. 104 a) i) speaks of «luz de estrada» inside the dipped-beam article and iv) constrains the *front position*
  lamps' outer edges; both are formalized literally.
* Art. 109-A n.os 2/3 overlap at exactly 0,8 m (nested ranges, harmless).
* Art. 65 n.º 3 is a judgment input.

## Findings
* Art. 109-A n.º 4 (drafting error): «cujo ponto mais baixo se encontra a, no máximo, 1,0 m do
  solo». N.os 2 to 4 set three height bands in a row: n.º 2 up to 0,8 m («no máximo», rightly),
  n.º 3 «entre 0,8 m e 1,0 m», and n.º 4, which should start at 1,0 m and so is the only one that
  should say «no mínimo». As it stands it goes back over n.os 2 and 3, which already cover every
  lamp up to 1,0 m, while art. 104 b) allows dipped beams up to «1200 mm, no máximo, acima do
  solo». With «no mínimo» in n.º 4 every height has a band (`intended_partition`). As written, the
  lamps above 1,0 m and up to 1,2 m have no rule on the initial inclination
  (`literal_above_1m_unconstrained`, `above_1m_is_legal_height`). It is not claimed that n.º 4
  narrows n.os 2 and 3, which are the special rules up to 1,0 m:
  `initInclinationOkLiteral_low_iff` and `initInclinationOkLiteral_mid_rejects_10` only show what
  adding n.º 4 to them would give. Art. 367-A n.º 4 repeats the error. DL 139/2014, which added
  both articles, is not in the DB, so it was not checked whether a rectification corrects them.

## Left out
* Art. 3 n.os 1, 3 to 15 and 17 to 21: definitions with no condition to compute (n.os 7 to 19 only
  name `LightFn`).
* Art. 4 n.º 1 and the geometric content of n.os 2 to 4 (projections, 98 % of the intensity):
  measurement definitions.
* Art. 16 n.º 2, 24 n.º 3, 41 n.º 3, 49 n.º 3, 57 n.º 3, 71 n.º 3, 81 n.º 3, 96 n.º 2 and 104 c):
  the placement lengthwise.
* Art. 33 n.º 1: the horizontal angles are only in anexo IV, which is not in the DB text.
* Art. 38 n.º 1 (conditions of measurement) and the visibility zones of n.os 4 b) and 5 b),
  defined in anexo III.
-/

namespace Law.Acts.DL_132_2002.P031

/-! ## Shared vocabulary -/

/-- An inclusive interval `[lo, hi]`. -/
structure Band where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def Band.mem (b : Band) (x : Nat) : Bool := b.lo ≤ x && x ≤ b.hi

/-- Light functions defined in art. 3 n.os 7–19. -/
inductive LightFn
  | estrada | cruzamento | indicador | travagem | presencaFrente | presencaRetaguarda
  | nevoeiroFrente | nevoeiroRetaguarda | marchaAtras | sinalPerigo | chapaMatricula | reflector
  | circulacaoDiurna
  deriving DecidableEq, Repr

/-! ## Art. 3 — definitions -/

/-- Source: DL 132/2002 [anexo] art. 3 n.º 2 (vigor 2014-09-16). Two lights with the same function count as a
«luz única» when their illuminating surfaces occupy at least 60 % of the smallest circumscribing rectangle
(areas in any common unit); each must then be approved as type «D» when approval is required. -/
def countsAsSingleLight (sameFunction : Bool) (surfaceArea rectArea : Nat) : Bool :=
  sameFunction && 60 * rectArea ≤ 100 * surfaceArea

/-- Source: DL 132/2002 [anexo] art. 3 n.º 16 (vigor 2014-09-16). The hazard signal is the simultaneous
operation of *all* direction indicators. -/
def isHazardSignal (indicatorsOn : List Bool) : Bool :=
  !indicatorsOn.isEmpty && indicatorsOn.all id

/-! ## Art. 4 — which illuminating-surface definition applies -/

inductive SurfaceDef
  | lighting       -- n.º 2: lighting devices (art. 3 n.os 7, 8, 13, 15)
  | signalling     -- n.º 3: light-signalling devices (art. 3 n.os 9–12, 14, 16, 17)
  | retroReflector -- n.º 4: retro-reflectors (art. 3 n.º 18)
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 4 n.os 2–4 (vigor 1900-01-01). The illuminating-surface definition that
each art. 3 light function refers to; the daytime running light (art. 3 n.º 19) is not listed. -/
def surfaceDef : LightFn → Option SurfaceDef
  | .estrada | .cruzamento | .nevoeiroFrente | .marchaAtras => some .lighting
  | .indicador | .travagem | .presencaFrente | .presencaRetaguarda | .nevoeiroRetaguarda
  | .sinalPerigo | .chapaMatricula => some .signalling
  | .reflector => some .retroReflector
  | .circulacaoDiurna => none

/-- Every light function has an illuminating-surface definition except the daytime running light, added to
art. 3 after art. 4 was last amended. -/
theorem surfaceDef_none_iff_drl (f : LightFn) : (surfaceDef f).isNone = true ↔ f = .circulacaoDiurna := by
  cases f <;> decide

/-! ## Art. 12 — homologation -/

/-- Source: DL 132/2002 [anexo] art. 12 n.º 2 (vigor 2014-09-16). Mopeds with power ≤ 0,5 kW (500 W) and
maximum speed ≤ 25 km/h may carry non-approved dipped-beam and/or rear position lamps. -/
def exemptFromApproval (isMoped : Bool) (powerW vmaxKmh : Nat) (f : LightFn) : Bool :=
  isMoped && powerW ≤ 500 && vmaxKmh ≤ 25 && (f == .cruzamento || f == .presencaRetaguarda)

/-- Source: DL 132/2002 [anexo] art. 12 n.os 1–3 (vigor 2014-09-16). A lighting device is lawful if approved,
or if exempt under n.º 2 and the manufacturer declares compliance with ISO 6742/1 (n.º 3). -/
def deviceLawful (approved isMoped : Bool) (powerW vmaxKmh : Nat) (f : LightFn) (isoDeclared : Bool) : Bool :=
  approved || (exemptFromApproval isMoped powerW vmaxKmh f && isoDeclared)

/-- The exemption covers only dipped-beam and rear position lamps: every other function needs approval. -/
theorem exemption_only_two_functions (m : Bool) (p v : Nat) (f : LightFn)
    (hf : f ≠ .cruzamento ∧ f ≠ .presencaRetaguarda) (iso : Bool) :
    deviceLawful false m p v f iso = false := by
  cases f <;> simp_all [deviceLawful, exemptFromApproval]

inductive Category | L1e | L2e | L3e | L4e | L5e | other
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 12 n.º 4 (vigor 2014-09-16). Additional side and rear retro-reflective
devices/materials are allowed only on L1e and L3e and only if they do not affect the mandatory devices. -/
def extraRetroReflectiveAllowed (c : Category) (affectsMandatory : Bool) : Bool :=
  (c == .L1e || c == .L3e) && !affectsMandatory

/-- Source: DL 132/2002 [anexo] art. 12 n.º 5 (vigor 2014-09-16). Retro-reflective material on luggage
compartments and panniers must be the same colour as the lighting device at that point. -/
def luggageRetroReflectiveAllowed (sameColourAsLocalDevice : Bool) : Bool := sameColourAsLocalDevice

inductive AuxPurpose | controls | telltales | indicators | cabin | otherPurpose
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 12 n.º 6 (vigor 2014-09-16). An auxiliary light source whose light can be
seen directly or indirectly in normal driving is forbidden, except for lighting controls, telltales, indicators
or the passenger compartment. -/
def auxLightAllowed (observableInNormalDriving : Bool) (p : AuxPurpose) : Bool :=
  !observableInNormalDriving || p != .otherPurpose

inductive Trigger | engine | mainControlSwitch | otherTrigger
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 12 n.os 7–8 (vigor 2014-09-16). When automatic switching-on of the main
beam or activation of the daytime running light is tied to the engine running, it is to be read as tied to the
main control switch (in particular for electric/alternative propulsion and stop/start systems). -/
def effectiveTrigger : Trigger → Trigger
  | .engine => .mainControlSwitch
  | t => t

/-! ## Lateral placement (art. 16, 24, 41, 49, 57, 71, 81, 96, 104) -/

/-- How a front light is mounted relative to other front lights. -/
inductive FrontArrangement
  | independentAboveBelow           -- independent, above or below another front light
  | independentBeside               -- independent, beside another front light
  | incorporated (otherBeside : Bool) -- single light mutually incorporated with another front light;
                                    -- `otherBeside`: the other light named in b)/ii) is mounted beside it
  | pairIncorporated                -- two such lights, one or both mutually incorporated
  deriving DecidableEq, Repr

inductive Lateral | onMedianPlane | symmetric | unconstrained
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Lateral placement of the main beam (Cap. II);
the same rule is used for art. 24 n.º 1, art. 96 n.º 1 and art. 104 a) i)–iii). -/
def lateralFront : FrontArrangement → Lateral
  | .independentAboveBelow => .onMedianPlane
  | .independentBeside => .symmetric
  | .incorporated true => .symmetric
  | .incorporated false => .onMedianPlane
  | .pairIncorporated => .symmetric

/-- Source: DL 132/2002 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Lateral placement of the dipped beam (Cap. II). -/
def lateralDippedII : FrontArrangement → Lateral := lateralFront

/-- Source: DL 132/2002 [anexo] art. 96 n.º 1 (vigor 1900-01-01). Lateral placement of the main beam (Cap. III). -/
def lateralMainIII : FrontArrangement → Lateral := lateralFront

/-- Source: DL 132/2002 [anexo] art. 104 a) i)–iii) (vigor 2014-09-16). Lateral placement of the dipped beam
(Cap. III). -/
def lateralDippedIII : FrontArrangement → Lateral := lateralFront

/-- Source: DL 132/2002 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Lateral placement of front position lamps:
a) only constrains the above/below case; b) has no exception for a light beside it. -/
def lateralPosFront : FrontArrangement → Lateral
  | .independentAboveBelow => .onMedianPlane
  | .independentBeside => .unconstrained
  | .incorporated _ => .onMedianPlane
  | .pairIncorporated => .symmetric

/-- Front position lamps differ from the beam rule in exactly two arrangements. -/
theorem lateralPosFront_vs_lateralFront (a : FrontArrangement) :
    lateralPosFront a ≠ lateralFront a ↔ (a = .independentBeside ∨ a = .incorporated true) := by
  cases a with
  | incorporated b => cases b <;> decide
  | _ => decide

/-- Source: DL 132/2002 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Stop lamps: one lamp on the median plane, two
lamps symmetric. Same rule in art. 57 n.º 1 for rear position lamps. -/
def lateralRear (count : Nat) : Lateral :=
  if count = 1 then .onMedianPlane else if count = 2 then .symmetric else .unconstrained

/-- Source: DL 132/2002 [anexo] art. 57 n.º 1 (vigor 1900-01-01). Rear position lamps: as stop lamps. -/
def lateralRearPos (count : Nat) : Lateral := lateralRear count

/-- Source: DL 132/2002 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Non-triangular rear reflector: reference centre
on the median plane. Same rule for the non-triangular front reflector in art. 81 n.º 1. -/
def lateralRearReflector : Lateral := .onMedianPlane

/-- Source: DL 132/2002 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Non-triangular front reflector: on the median plane. -/
def lateralFrontReflector : Lateral := .onMedianPlane

/-- Source: DL 132/2002 [anexo] art. 65 n.os 1, 3 (vigor 1900-01-01). Non-triangular side reflectors: no width
requirement; lengthwise they must not be coverable by rider/passenger or their clothing (judgment input). -/
def sideReflectorPlacementOk (coverableByOccupants : Bool) : Lateral × Bool :=
  (.unconstrained, !coverableByOccupants)

/-! ## Mounting heights (mm above the ground) -/

/-- Source: DL 132/2002 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Dipped beam (Cap. II): 500–1200 mm. -/
def hDippedII : Band := ⟨500, 1200⟩
/-- Source: DL 132/2002 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Direction indicators (Cap. II): 350–1200 mm. -/
def hIndicatorII : Band := ⟨350, 1200⟩
/-- Source: DL 132/2002 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Stop lamps (Cap. II): 250–1500 mm. -/
def hStopII : Band := ⟨250, 1500⟩
/-- Source: DL 132/2002 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Front position lamps (Cap. II): 350–1200 mm. -/
def hPosFrontII : Band := ⟨350, 1200⟩
/-- Source: DL 132/2002 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Rear position lamps (Cap. II): 250–1500 mm. -/
def hPosRearII : Band := ⟨250, 1500⟩
/-- Source: DL 132/2002 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Non-triangular side reflectors: 300–900 mm. -/
def hSideReflII : Band := ⟨300, 900⟩
/-- Source: DL 132/2002 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Non-triangular rear reflector: 250–900 mm. -/
def hRearReflII : Band := ⟨250, 900⟩
/-- Source: DL 132/2002 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Non-triangular front reflector: 400–1200 mm. -/
def hFrontReflII : Band := ⟨400, 1200⟩
/-- Source: DL 132/2002 [anexo] art. 104 b) (vigor 2014-09-16). Dipped beam (Cap. III): 500–1200 mm. -/
def hDippedIII : Band := ⟨500, 1200⟩
/-- Source: DL 132/2002 [anexo] art. 112 n.º 2 (vigor 1900-01-01). Direction indicators (Cap. III): 350–1500 mm. -/
def hIndicatorIII : Band := ⟨350, 1500⟩

/-! ## Vertical / horizontal visibility angles -/

/-- Source: DL 132/2002 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Required vertical angle below the horizontal:
15º, reducible to 5º when the light is lower than 750 mm (the upward angle is always 15º). The same rule is in
art. 42 n.º 2, 50 n.º 2, 58 n.º 2, 66 n.º 2, 72 n.º 2 and 82 n.º 2. -/
def minDownAngle (heightMm : Nat) : Nat := if heightMm < 750 then 5 else 15

/-- Source: DL 132/2002 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Upward vertical angle: 15º. -/
def upAngle : Nat := 15

/-- Horizontal angles as (outward/left/forward, inward/right/rearward) in degrees. -/
structure HAngles where
  a : Nat
  b : Nat
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 42 n.os 1–2 (vigor 1900-01-01). Stop lamp: 45º left and right; vertical as
`minDownAngle`. -/
def hStopAngles : HAngles := ⟨45, 45⟩

/-- Source: DL 132/2002 [anexo] art. 50 n.os 1–2 (vigor 1900-01-01). Front position lamp: one lamp 80º/80º; two
lamps 80º outward, 45º inward. Same in art. 58 n.º 1 for rear position lamps. -/
def hPosAngles (count : Nat) : HAngles := if count = 1 then ⟨80, 80⟩ else ⟨80, 45⟩

/-- Source: DL 132/2002 [anexo] art. 58 n.os 1–2 (vigor 1900-01-01). Rear position lamp: as front position lamp. -/
def hPosRearAngles (count : Nat) : HAngles := hPosAngles count

/-- Source: DL 132/2002 [anexo] art. 66 n.os 1–2 (vigor 1900-01-01). Side reflector: 30º forward and rearward. -/
def hSideReflAngles : HAngles := ⟨30, 30⟩

/-- Source: DL 132/2002 [anexo] art. 72 n.os 1–2 (vigor 1900-01-01). Rear reflector: 30º left and right. -/
def hRearReflAngles : HAngles := ⟨30, 30⟩

/-- Source: DL 132/2002 [anexo] art. 82 n.os 1–2 (vigor 1900-01-01). Front reflector: 30º left and right. -/
def hFrontReflAngles : HAngles := ⟨30, 30⟩

/-- For every light with the 750 mm concession, its permitted mounting band straddles 750 mm: the 5º concession
is available to some lawful mountings and not to others. -/
theorem downAngleConcession_reachable :
    ∀ b ∈ [hIndicatorII, hStopII, hPosFrontII, hPosRearII, hSideReflII, hRearReflII, hFrontReflII],
      b.lo < 750 ∧ 750 ≤ b.hi ∧ minDownAngle b.lo = 5 ∧ minDownAngle b.hi = 15 := by
  decide

/-! ## Separations and distances -/

/-- Source: DL 132/2002 [anexo] art. 32 n.º 1 a)–d) (vigor 1900-01-01). Minimum separation (mm) between the
illuminating surfaces of a front direction indicator and the nearest dipped beam, by the indicator's rated
minimum intensity (cd); «=<20 mm» at 400 cd read as no minimum. Same table in art. 112 n.º 1 a)–d). -/
def minIndicatorDippedGap (cd : Nat) : Option Nat :=
  if 400 ≤ cd then some 0
  else if 250 ≤ cd then some 20
  else if 175 ≤ cd then some 40
  else if 90 ≤ cd then some 75
  else none

/-- A stronger indicator never needs a larger gap to the dipped beam. -/
theorem minIndicatorDippedGap_antitone (c d g g' : Nat) (h : c ≤ d)
    (hc : minIndicatorDippedGap c = some g) (hd : minIndicatorDippedGap d = some g') : g' ≤ g := by
  unfold minIndicatorDippedGap at hc hd
  by_cases a1 : 400 ≤ c <;> by_cases a2 : 250 ≤ c <;> by_cases a3 : 175 ≤ c <;> by_cases a4 : 90 ≤ c <;>
  by_cases b1 : 400 ≤ d <;> by_cases b2 : 250 ≤ d <;> by_cases b3 : 175 ≤ d <;> by_cases b4 : 90 ≤ d <;>
  simp [a1, a2, a3, a4, b1, b2, b3, b4] at hc hd <;> omega

/-- Below 90 cd the table gives no separation at all. -/
theorem minIndicatorDippedGap_below_90 (cd : Nat) (h : cd < 90) : minIndicatorDippedGap cd = none := by
  unfold minIndicatorDippedGap
  repeat (split <;> try omega)
  rfl

/-- Source: DL 132/2002 [anexo] art. 32 n.os 1–4 (vigor 1900-01-01). Placement of direction indicators (Cap. II):
front indicators ≥ 240 mm apart (surfaces outside the headlamp tangent planes) and the gap to the dipped beam per
the table; rear indicators' inner edges ≥ 180 mm apart; height 350–1200 mm; rear indicators' reference centre at
most 300 mm forward of the rear extremity. -/
def indicatorsOkII (frontGap : Nat) (outsideHeadlampPlanes : Bool) (cd gapToDipped rearInnerGap height
    rearCentreFromRear : Nat) : Bool :=
  240 ≤ frontGap && outsideHeadlampPlanes &&
  (match minIndicatorDippedGap cd with | some g => g ≤ gapToDipped | none => false) &&
  180 ≤ rearInnerGap && hIndicatorII.mem height && rearCentreFromRear ≤ 300

/-- Source: DL 132/2002 [anexo] art. 112 n.os 1–2 (vigor 1900-01-01). Placement of direction indicators (Cap. III):
outermost edges ≤ 400 mm from the vehicle's overall-width extremity, inner edges ≥ 500 mm apart, gap to the dipped
beam per the table, height 350–1500 mm. -/
def indicatorsOkIII (outerToEdge innerGap cd gapToDipped height : Nat) : Bool :=
  outerToEdge ≤ 400 && 500 ≤ innerGap &&
  (match minIndicatorDippedGap cd with | some g => g ≤ gapToDipped | none => false) &&
  hIndicatorIII.mem height

/-- Source: DL 132/2002 [anexo] art. 16 n.os 3–4 (vigor 1900-01-01). Main beam (Cap. II): an independent main beam's
illuminating surface edge ≤ 200 mm from the dipped beam's; two main beams' surfaces ≤ 200 mm apart. -/
def mainBeamGapsOkII (independent : Bool) (gapToDipped : Nat) (twoMainBeams : Bool) (gapBetween : Nat) : Bool :=
  (!independent || gapToDipped ≤ 200) && (!twoMainBeams || gapBetween ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 24 n.os 2, 4 (vigor 1900-01-01). Dipped beam (Cap. II): height 500–1200 mm;
two dipped beams' surfaces ≤ 200 mm apart. -/
def dippedOkII (height : Nat) (twoDipped : Bool) (gapBetween : Nat) : Bool :=
  hDippedII.mem height && (!twoDipped || gapBetween ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 96 n.º 3 (vigor 1900-01-01). Main beam (Cap. III): a single independent main
beam's surface edge ≤ 200 mm from the dipped beam's, for each pair. -/
def mainBeamGapOkIII (singleIndependent : Bool) (gapToDipped : Nat) : Bool :=
  !singleIndependent || gapToDipped ≤ 200

/-- Source: DL 132/2002 [anexo] art. 104 a) iv), b) (vigor 2014-09-16). Dipped beam (Cap. III): height
500–1200 mm; with two dipped beams the outer edges of the outermost front position lamps are ≤ 400 mm from the
overall-width extremities. -/
def dippedOkIII (height : Nat) (twoDipped : Bool) (posLampOuterToEdge : Nat) : Bool :=
  hDippedIII.mem height && (!twoDipped || posLampOuterToEdge ≤ 400)

/-! ## Art. 38 — flashing of direction indicators -/

/-- Source: DL 132/2002 [anexo] art. 38 n.º 2 (vigor 1900-01-01). After the control is operated the lamp lights
within 1 s and first goes out within 1,5 s. -/
def flashTimingOk (onDelayMs firstOffMs : Nat) : Bool := onDelayMs ≤ 1000 && firstOffMs ≤ 1500

inductive Supply | dc | ac
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 38 n.os 3–5 (vigor 1900-01-01). Required flashing frequency band (periods per
minute). DC: 90 ± 30. AC with engine regime 50–100 % of the regime at maximum speed: 90 ± 30; AC between idle and
50 %: 90 − 45 … 90 + 30. `regimePct` is the engine regime as a percentage of that at maximum speed. Where both
AC numbers apply (exactly 50 %) the n.º 4 band is returned (it is contained in the n.º 5 band). -/
def flashBand (s : Supply) (atOrAboveIdle : Bool) (regimePct : Nat) : Option Band :=
  match s with
  | .dc => some ⟨60, 120⟩
  | .ac =>
    if 50 ≤ regimePct ∧ regimePct ≤ 100 then some ⟨60, 120⟩
    else if atOrAboveIdle ∧ regimePct < 50 then some ⟨45, 120⟩
    else none

/-- The low-regime AC band contains the high-regime band, so the overlap at 50 % creates no conflict. -/
theorem ac_bands_nested (f : Nat) : (Band.mk 60 120).mem f = true → (Band.mk 45 120).mem f = true := by
  simp [Band.mem]; omega

/-- Source: DL 132/2002 [anexo] art. 38 n.os 3 b), 4 b), 5 b) (vigor 1900-01-01). Same-side indicators: with DC they
must flash at the same frequency and in phase; with AC they may flash simultaneously or alternately. -/
def sameSidePhaseOk (s : Supply) (inPhase : Bool) : Bool :=
  match s with
  | .dc => inPhase
  | .ac => true

/-- Source: DL 132/2002 [anexo] art. 38 n.º 6 (vigor 1900-01-01). When one indicator fails other than by short
circuit, the other must keep flashing or stay lit (frequency then free); a short-circuit failure is not covered. -/
def failureBehaviourOk (shortCircuit : Bool) (otherFlashingOrLit : Bool) : Bool :=
  shortCircuit || otherFlashingOrLit

/-! ## Art. 109-A — dipped-beam inclination (Cap. III) -/

/-- Source: DL 132/2002 [anexo] art. 109-A n.º 1 (vigor 2014-09-16). A horizontal inclination adjustment system
(HIAS) is allowed on vehicles that lean in bends if every pertinent UNECE R53 HIAS requirement is met. -/
def hiasAllowed (leansInBends meetsR53Hias : Bool) : Bool := leansInBends && meetsR53Hias

/-- Source: DL 132/2002 [anexo] art. 109-A n.os 2–4 (vigor 2014-09-16). Initial downward inclination `d` (tenths
of %) for a dipped beam whose light-exit surface's lowest point is at `h` mm, **as written**: every applicable number
must be satisfied, n.º 4 reading «no máximo, 1,0 m». -/
def initInclinationOkLiteral (h d : Nat) : Bool :=
  (!(h ≤ 800) || (10 ≤ d && d ≤ 15)) &&
  (!(800 ≤ h && h ≤ 1000) || (10 ≤ d && d ≤ 20)) &&
  (!(h ≤ 1000) || (15 ≤ d && d ≤ 20))

/-- Source: DL 132/2002 [anexo] art. 109-A n.os 2–4 (vigor 2014-09-16). Same, reading n.º 4 as «no mínimo, 1,0 m». -/
def initInclinationOkIntended (h d : Nat) : Bool :=
  (!(h ≤ 800) || (10 ≤ d && d ≤ 15)) &&
  (!(800 ≤ h && h ≤ 1000) || (10 ≤ d && d ≤ 20)) &&
  (!(1000 ≤ h) || (15 ≤ d && d ≤ 20))

/-- If n.º 4 as written («no máximo») is added to n.º 2, a lamp at ≤ 0,8 m passes only at exactly
−1,5 %. This shows the drafting error; the law does not ask for it, since n.º 2 is the special
rule. -/
theorem initInclinationOkLiteral_low_iff (h d : Nat) (hh : h ≤ 800) :
    initInclinationOkLiteral h d = true ↔ d = 15 := by
  unfold initInclinationOkLiteral
  by_cases h1 : 800 ≤ h <;> simp [hh, h1] <;> omega

/-- If n.º 4 as written is added to n.º 3, a lamp between 0,8 m and 1,0 m fails at −1,0 %, which
n.º 3 allows. This shows the drafting error; the law does not ask for it, since n.º 3 is the
special rule. -/
theorem initInclinationOkLiteral_mid_rejects_10 (h : Nat) (h1 : 800 < h) (h2 : h < 1000) :
    initInclinationOkLiteral h 10 = false ∧ initInclinationOkIntended h 10 = true := by
  unfold initInclinationOkLiteral initInclinationOkIntended
  have a : ¬ h ≤ 800 := by omega
  have b : ¬ 1000 ≤ h := by omega
  have c : h ≤ 1000 := by omega
  have e : 800 ≤ h := by omega
  simp [a, b, c, e]

/-- **Finding.** As written, a lamp whose lowest point is above 1,0 m has no initial-inclination
rule (even 0 % passes). -/
theorem literal_above_1m_unconstrained (h d : Nat) (hh : 1000 < h) : initInclinationOkLiteral h d = true := by
  unfold initInclinationOkLiteral
  have a : ¬ h ≤ 800 := by omega
  have b : ¬ h ≤ 1000 := by omega
  simp [a, b]

/-- Such lamps are lawful: art. 104 b) allows dipped beams up to 1 200 mm. -/
theorem above_1m_is_legal_height : hDippedIII.mem 1100 = true ∧ initInclinationOkLiteral 1100 0 = true := by
  decide

/-- Under the «no mínimo» reading every height has a non-empty band and the n.º 2 band is kept whole. -/
theorem intended_partition (h : Nat) :
    (∃ d, initInclinationOkIntended h d = true) ∧
    (h ≤ 800 → initInclinationOkIntended h 10 = true ∧ initInclinationOkIntended h 15 = true) := by
  refine ⟨⟨15, ?_⟩, fun hh => ?_⟩
  · unfold initInclinationOkIntended
    by_cases a : h ≤ 800 <;> by_cases b : 800 ≤ h <;> by_cases c : h ≤ 1000 <;> by_cases e : 1000 ≤ h <;>
      simp [a, b, c, e]
  · unfold initInclinationOkIntended
    have : ¬ 1000 ≤ h := by omega
    by_cases b : 800 ≤ h <;> simp [hh, b, this]

/-- Source: DL 132/2002 [anexo] art. 109-A n.os 5–6 (vigor 2014-09-16). Vertical inclination `d` under every load
condition, given the initial setting `init` (both in tenths of % downward): −0,5 … −2,5 % for an initial −1,0 …
−1,5 %, and −1,0 … −3,0 % for an initial −1,5 … −2,0 %; both apply when the initial setting is exactly −1,5 %. -/
def loadInclinationOk (init d : Nat) : Bool :=
  (!(10 ≤ init && init ≤ 15) || (5 ≤ d && d ≤ 25)) &&
  (!(15 ≤ init && init ≤ 20) || (10 ≤ d && d ≤ 30))

/-- At an initial −1,5 % both numbers apply and the permitted range is their intersection −1,0 … −2,5 %. -/
theorem aim_at_15_both_apply (d : Nat) : loadInclinationOk 15 d = true ↔ 10 ≤ d ∧ d ≤ 25 := by
  simp [loadInclinationOk]; omega

inductive AimDevice
  | externalManual (needsExtraTools : Bool)
  | leveller (fullyAutomatic : Bool) (responseMs : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 109-A n.os 5–6 (vigor 2014-09-16). Device expressly permitted to meet the
load-condition range: flux ≤ 2000 lm — an external adjuster needing no tools beyond those supplied; flux > 2000 lm —
a headlamp leveller that is fully automatic with response time under 30 s. -/
def aimDevicePermitted (fluxLm : Nat) : AimDevice → Bool
  | .externalManual tools => fluxLm ≤ 2000 && !tools
  | .leveller auto ms => 2000 < fluxLm && auto && ms < 30000

/-- A manual adjuster is never permitted above 2000 lm, whatever the tools. -/
theorem manual_never_above_2000 (f : Nat) (hf : 2000 < f) (t : Bool) :
    aimDevicePermitted f (.externalManual t) = false := by
  simp [aimDevicePermitted]; omega

end Law.Acts.DL_132_2002.P031
