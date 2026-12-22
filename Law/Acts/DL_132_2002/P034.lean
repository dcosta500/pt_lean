import Law.Common

/-!
# DL 132/2002 — Regulation on lighting and light-signalling devices of two- and three-wheel vehicles, batch 034

All articles are in the [anexo] (the Regulation). Breadcrumbs from the DB: arts. 346–349-F are in Chapter V,
arts. 353–446 in Chapter VI.

## Articles formalized
346 (non-triangular rear reflector, Ch. V: position), 347 (its visibility), 349-A (number of daytime running
lamps), 349-C (DRL position, interaction with the front direction indicator), 349-F (DRL switching logic,
automatic low-light switch-over with 1000 / 7000 lux hysteresis), 353 (driving beam position), 362 (dipped
beam position), 364 (dipped-beam orientation), 367-A (HIAS, initial aim by mounting height, aim under load),
370 (direction indicators: position, gap to dipped beam by intensity), 371 n.º 2 (indicator vertical
visibility), 376 (indicator timing and flash frequency), 377 (number of stop lamps), 379 (stop-lamp position),
380 (stop-lamp visibility), 387 / 388 (front position lamps), 395 / 396 (rear position lamps), 411 (rear fog
lamp), 419 (reversing lamp), 439 / 440 (non-triangular rear reflector, Ch. VI), 446 (non-triangular side
reflector).

## Modelling choices and readings
* Lengths in mm (`Nat`), angles in whole degrees, times in ms, frequencies in flashes per minute.
  Beam inclinations in tenths of a percent (`Int`, negative = downward): −1,5 % is `-15`.
* "O ângulo ... deve ter 30º" is read as a minimum extent of the field of geometric visibility.
* Every vertical-visibility article uses the same rule: 15° up and down, the downward angle reducible to 5° when
  the lamp is lower than 750 mm (`minDownAngle`); each article has its own definition citing it.
* The four front-lamp width rules (349-C, 353, 362, 387) share one layout classifier (`frontRefRule`): stacked
  single lamp → reference centre on the median plane; side-by-side single lamp, incorporated single lamp with
  another lamp beside it, or two lamps → symmetric about the median plane; otherwise on the median plane.
  Geometry (on median / symmetric) is an input.
* "Considerado cumprido se a luz emitida não causar incómodo ao condutor" (349-C c), 353 n.º 2, 362 c)) is a
  deemed-fulfilment clause: the Bool input `noGlareToDriver` satisfies the "at the front" requirement.
* Art. 364 n.º 2 gives "entre 0,5% e 2,5%" without sign; read as a downward inclination, `[-25, -5]`.
* Art. 370 n.º 1 d) "=<20 mm" for 400 cd is read as "no positive minimum" (`some 0`); an indicator below 90 cd
  has no gap rule (`none`). Intensities between the listed values take the tier of the highest value reached.
* Art. 376: at exactly 50 % of the engine regime n.º 4 and n.º 5 both apply; they are conjoined (n.º 4 wins,
  being narrower). n.º 6: after one indicator fails (not by short circuit) the frequency rule is lifted unless
  the vehicle has a tell-tale ("a não ser que ... avisador").
* Art. 349-F: n.º 3 (automatic deactivation) overrides n.º 1 and n.º 2. Manual switch-off (n.º 2) is effective
  only if made at ≤ 10 km/h and while the speed has not since exceeded 10 km/h nor the distance 100 m.
  n.º 3 d) refers to art. 301.º and art. 10.º n.os 10-11 (not in this batch): their content is not encoded, the
  tell-tale and the "devices required" are Bool inputs.
* Art. 367-A: the manufacturer-declared value is the `aim` input; it must still lie in the band.

## Notes (not findings)
* Art. 362 (dipped beam) a) i) speaks of "luz de estrada", and a) iv) of the edges of the "luzes de presença da
  frente": copy slips from arts. 353 / 387. Read literally iv) constrains the position lamps when there are two
  dipped beams; encoded literally (input `outerEdgeOfPositionLampsMm`).
* Art. 395's chapeau says "luzes de presença da frente" though the article is about rear position lamps.
* Art. 346 (Ch. V) requires inner reflector edges ≥ 500 mm (400 mm if width < 1300 mm); art. 439 (Ch. VI) has no
  inner-gap rule. Different chapters; noted only.
* Width thresholds differ in wording: arts. 349-A, 377 "não superior a 1300 mm"; arts. 346, 379, 411 "inferior a
  1300 mm". At exactly 1300 mm a single lamp is permitted but the reduced 400 mm gap is not.
* Art. 364 n.º 2 (any load, `[-2,5 %, -0,5 %]` unless external adjuster) vs art. 367-A n.º 5 (band
  `[-3,0 %, -1,0 %]` for steeper initial aims, adjuster optional): a lamp at −2,8 % passes 367-A and fails 364
  (`aim364_stricter_than_367A`). 367-A (vigor 2014-09-16) is later and more specific; read as prevailing.
* Art. 371 n.º 1 (horizontal angles) only refers to anexo XX: not formalized.

## Findings
* Art. 367-A n.º 4: misprint in «cujo ponto mais baixo se encontra a, no máximo, 1,0 m do solo».
  N.º 2 covers the heights up to 0,8 m and n.º 3 those between 0,8 m and 1,0 m, so n.º 4 can only be
  the next band, with 1,0 m as its minimum. Art. 109-A n.º 4 (outside this batch) has the same
  misprint. Only the misprint is claimed. The theorems compute its literal result, which nobody
  would defend: up to 0,8 m only −1,5 % is left (`a367A_aimOk_literal_iff_of_le_800`), above 1,0 m
  there is no rule (`a367A_aimOk_literal_eq_true_of_gt_1000`), and the corrected text gives other
  values (`aim_readings_differ`).
* `loadBands_printed_and_corrected_differ_at_minus_17`: minus signs are missing in art. 367-A n.º 5,
  «uma inclinação inicial entre -1,0 % e 1,5 %», and in n.os 5 and 6, «fixada entre -1,5 % e 2,0 %».
  N.os 2 to 4 only admit negative initial aims, and n.º 6 prints the first band with both signs,
  «entre -1,0 % e -1,5 %». Only the misprint is claimed. The theorem computes the bands for an aim
  of −1,7 %: none with the signs as printed, −1,0 / −3,0 % with the signs restored; nobody would
  defend the first result.

## Left out
Anexo XIX / XX zones and angles, UNECE Regulations 48 and 53 contents (Bool inputs), arts. 301.º and 10.º.
-/

namespace Law.Acts.DL_132_2002.P034

/-! ### Shared helpers -/

/-- Closed range `[lo, hi]` on naturals. -/
def within (lo hi x : Nat) : Bool := lo ≤ x && x ≤ hi

/-- Closed range `[lo, hi]` on integers. -/
def withinI (lo hi x : Int) : Bool := lo ≤ x && x ≤ hi

/-- Minimum downward vertical angle: 15°, reducible to 5° below 750 mm mounting height. -/
def minDownAngle (heightMm : Nat) : Nat := if heightMm < 750 then 5 else 15

/-- Extent of the vertical field of geometric visibility, in degrees. -/
structure VertField where
  up : Nat
  down : Nat
  deriving Repr, DecidableEq

/-- Common vertical-visibility test (15° up, 15° / 5° down). -/
def vertOk (heightMm : Nat) (v : VertField) : Bool := 15 ≤ v.up && minDownAngle heightMm ≤ v.down

/-- Layout of a front lamp relative to the others (width rules of arts. 349-C, 353, 362, 387). -/
inductive FrontLayout
  | singleIndepStacked        -- single independent lamp above or below another front lamp
  | singleIndepSideBySide     -- single independent lamp beside another front lamp
  | singleIncorporated        -- single lamp reciprocally incorporated, no other front lamp beside it
  | singleIncorporatedBeside  -- single incorporated lamp with another front lamp mounted beside it
  | pair                      -- two lamps, one or both reciprocally incorporated
  deriving Repr, DecidableEq

/-- Which reference-centre rule a layout must satisfy. -/
inductive RefRule | onMedian | symmetric
  deriving Repr, DecidableEq

/-- Required reference-centre geometry for a front-lamp layout. -/
def frontRefRule : FrontLayout → RefRule
  | .singleIndepStacked => .onMedian
  | .singleIndepSideBySide => .symmetric
  | .singleIncorporated => .onMedian
  | .singleIncorporatedBeside => .symmetric
  | .pair => .symmetric

/-- Actual geometry satisfies the rule. -/
def refOk (r : RefRule) (centredOnMedian symmetric : Bool) : Bool :=
  match r with
  | .onMedian => centredOnMedian
  | .symmetric => symmetric

/-- Rear lamps: one lamp centred on the median plane, two lamps symmetric. -/
def rearRefOk (n : Nat) (centredOnMedian symmetric : Bool) : Bool :=
  if n = 1 then centredOnMedian else if n = 2 then symmetric else false

/-! ### Chapter V -/

/-- Source: DL 132/2002 [anexo] art. 346 n.º 1-3 (vigor 1900-01-01). Non-triangular rear reflector: outer edge ≤ 400 mm from the width end, inner edges ≥ 500 mm apart (400 mm if max width < 1300 mm), height 250–900 mm, at the rear. -/
def a346_positionOk (vehicleMaxWidthMm outerEdgeToEndMm innerEdgeGapMm heightMm : Nat) (atRear : Bool) : Bool :=
  outerEdgeToEndMm ≤ 400 &&
  (if vehicleMaxWidthMm < 1300 then 400 else 500) ≤ innerEdgeGapMm &&
  within 250 900 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 347 n.º 1-2 (vigor 1900-01-01). Visibility of the non-triangular rear reflector: 30° outward, 10° inward, vertical 15° (5° down if below 750 mm). -/
def a347_visibilityOk (heightMm outwardDeg inwardDeg : Nat) (v : VertField) : Bool :=
  30 ≤ outwardDeg && 10 ≤ inwardDeg && vertOk heightMm v

/-- Source: DL 132/2002 [anexo] art. 349-A (vigor 1900-01-01). Number of daytime running lamps: one or two if width ≤ 1300 mm, two if wider. -/
def a349A_countOk (widthMm n : Nat) : Bool :=
  if widthMm ≤ 1300 then n = 1 || n = 2 else n = 2

/-- Source: DL 132/2002 [anexo] art. 349-C a)-c) (vigor 1900-01-01). DRL position: layout rule, inner edges ≥ 500 mm if two lamps on a vehicle wider than 1300 mm, height 250–1500 mm, at the front (deemed met if no glare to the driver). -/
def a349C_positionOk (layout : FrontLayout) (centredOnMedian symmetric : Bool) (widthMm innerEdgeGapMm heightMm : Nat)
    (atFront noGlareToDriver : Bool) : Bool :=
  refOk (frontRefRule layout) centredOnMedian symmetric &&
  (!(layout = .pair && widthMm > 1300) || 500 ≤ innerEdgeGapMm) &&
  within 250 1500 heightMm && (atFront || noGlareToDriver)

/-- Source: DL 132/2002 [anexo] art. 349-C d) (vigor 1900-01-01). If the front indicator is ≤ 40 mm from the DRL, while the indicator is active the DRL on that side is off or at most 140 cd. -/
def a349C_indicatorInteractionOk (distMm : Nat) (indicatorActive drlOff : Bool) (drlCd : Nat) : Bool :=
  !(distMm ≤ 40 && indicatorActive) || drlOff || drlCd ≤ 140

/-- Inputs of the DRL switching logic. -/
structure DrlInputs where
  masterOn : Bool
  autoParkPosition : Bool
  handbrakeOn : Bool
  beforeFirstMove : Bool          -- n.º 1 c): before first move after manual activation of master switch and propulsion
  manuallyOff : Bool
  speedAtManualOffKmh : Nat
  maxSpeedSinceManualOffKmh : Nat
  distanceSinceManualOffM : Nat
  frontFogOn : Bool
  headlampsOn : Bool
  headlampsOnlyFlashing : Bool    -- used only for short intermittent warning flashes
  ambientLux : Nat
  speedoClearlyLegible : Bool
  hasDrlTellTale : Bool           -- green tell-tale (art. 301.º) or specific DRL tell-tale
  deriving Repr

inductive DrlStatus | mustBeOn | mayBeOff | mustBeOff
  deriving Repr, DecidableEq

/-- Source: DL 132/2002 [anexo] art. 349-F n.º 3 (vigor 1900-01-01). Automatic deactivation: master switch off, front fog on, headlamps on (not only flashing), or < 1000 lux with a legible speedometer and no tell-tale. -/
def a349F_autoOff (i : DrlInputs) : Bool :=
  !i.masterOn || i.frontFogOn || (i.headlampsOn && !i.headlampsOnlyFlashing) ||
  (decide (i.ambientLux < 1000) && i.speedoClearlyLegible && !i.hasDrlTellTale)

/-- Source: DL 132/2002 [anexo] art. 349-F n.º 2 (vigor 1900-01-01). Manual switch-off only at ≤ 10 km/h, lapsing once speed exceeds 10 km/h or distance exceeds 100 m. -/
def a349F_manualOffEffective (i : DrlInputs) : Bool :=
  i.manuallyOff && i.speedAtManualOffKmh ≤ 10 && i.maxSpeedSinceManualOffKmh ≤ 10 && i.distanceSinceManualOffM ≤ 100

/-- Source: DL 132/2002 [anexo] art. 349-F n.º 1-3 (vigor 1900-01-01). DRL status: automatic deactivation first, then the permitted-off cases of n.º 1 a)-c) and n.º 2, else on. -/
def a349F_status (i : DrlInputs) : DrlStatus :=
  if a349F_autoOff i then .mustBeOff
  else if i.autoParkPosition || i.handbrakeOn || i.beforeFirstMove || a349F_manualOffEffective i then .mayBeOff
  else .mustBeOn

/-- Source: DL 132/2002 [anexo] art. 349-F n.º 3 d) i)-ii) (vigor 1900-01-01). Automatic dipped-beam state (true = dipped on, DRL off): on below 1000 lux, off from 7000 lux, unchanged in between. -/
def a349F_autoDippedNext (prevDippedOn : Bool) (lux : Nat) : Bool :=
  if lux < 1000 then true else if 7000 ≤ lux then false else prevDippedOn

/-- Source: DL 132/2002 [anexo] art. 349-F n.º 3 d) i)-ii) (vigor 1900-01-01). Switch-over delays: dipped on within 2 s; dipped off between 5 and 300 s. -/
def a349F_delaysOk (switchOnMs switchOffMs : Nat) : Bool :=
  switchOnMs ≤ 2000 && within 5000 300000 switchOffMs

/-! ### Chapter VI -/

/-- Source: DL 132/2002 [anexo] art. 353 n.º 1-3 (vigor 1900-01-01). Driving beam: layout rule, at the front (or no glare), single independent lamp edge ≤ 200 mm from the dipped beam. -/
def a353_positionOk (layout : FrontLayout) (centredOnMedian symmetric : Bool) (atFront noGlareToDriver : Bool)
    (edgeToDippedMm : Nat) : Bool :=
  refOk (frontRefRule layout) centredOnMedian symmetric && (atFront || noGlareToDriver) &&
  (!(layout = .singleIndepStacked || layout = .singleIndepSideBySide) || edgeToDippedMm ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 362 a)-c) (vigor 2014-09-16). Dipped beam: layout rule; with two dipped beams the outer edges of the front position lamps ≤ 400 mm from the width end (literal); height 500–1200 mm; at the front (or no glare). -/
def a362_positionOk (layout : FrontLayout) (centredOnMedian symmetric : Bool) (outerEdgeOfPositionLampsMm heightMm : Nat)
    (atFront noGlareToDriver : Bool) : Bool :=
  refOk (frontRefRule layout) centredOnMedian symmetric &&
  (!(layout = .pair) || outerEdgeOfPositionLampsMm ≤ 400) &&
  within 500 1200 heightMm && (atFront || noGlareToDriver)

/-- Source: DL 132/2002 [anexo] art. 364 n.º 1-2 (vigor 1900-01-01). Dipped beam points forward (may follow steering); vertical aim between −0,5 % and −2,5 % unless an external adjuster is fitted. -/
def a364_orientationOk (forward : Bool) (aim : Int) (externalAdjuster : Bool) : Bool :=
  forward && (externalAdjuster || withinI (-25) (-5) aim)

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 1 (vigor 2014-09-16). HIAS allowed on vehicles that lean in curves if the UNECE R53 HIAS requirements are met. -/
def a367A_hiasPermitted (leansInCurves meetsR53Hias : Bool) : Bool := leansInCurves && meetsR53Hias

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 2-4 (vigor 2014-09-16). Initial aim by height of the lowest point (mm), literal: all applicable numbers conjoined, n.º 4 read "no máximo 1,0 m". -/
def a367A_initialAimOk_literal (h : Nat) (aim : Int) : Bool :=
  (!(h ≤ 800) || withinI (-15) (-10) aim) &&
  (!(800 < h && h ≤ 1000) || withinI (-20) (-10) aim) &&
  (!(h ≤ 1000) || withinI (-20) (-15) aim)

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 2-4 (vigor 2014-09-16). Initial aim, intended reading: n.º 4 applies from 1,0 m upwards. -/
def a367A_initialAimOk_intended (h : Nat) (aim : Int) : Bool :=
  if h ≤ 800 then withinI (-15) (-10) aim
  else if h < 1000 then withinI (-20) (-10) aim
  else withinI (-20) (-15) aim

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 5-6 (vigor 2014-09-16). Load bands applicable to an initial aim, signs as printed (n.º 5 first range −1,0…1,5 %; second range −1,5…2,0 %). -/
def a367A_loadBands_literal (init : Int) (fluxOver2000 : Bool) : List (Int × Int) :=
  let first := if fluxOver2000 then withinI (-15) (-10) init else withinI (-10) 15 init
  (if first then [(-25, -5)] else []) ++ (if withinI (-15) 20 init then [(-30, -10)] else [])

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 5-6 (vigor 2014-09-16). Load bands with minus signs restored: −1,0…−1,5 % → [−2,5, −0,5]; −1,5…−2,0 % → [−3,0, −1,0]. -/
def a367A_loadBands_intended (init : Int) : List (Int × Int) :=
  (if withinI (-15) (-10) init then [(-25, -5)] else []) ++ (if withinI (-20) (-15) init then [(-30, -10)] else [])

/-- Aims measured over all load conditions (lowest and highest) lie in every applicable band. -/
def inBands (bands : List (Int × Int)) (minAim maxAim : Int) : Bool :=
  bands.all fun b => withinI b.1 b.2 minAim && withinI b.1 b.2 maxAim

/-- Source: DL 132/2002 [anexo] art. 367-A n.º 5-6 (vigor 2014-09-16). Correction device: ≤ 2000 lm external adjuster needing only the supplied tools; > 2000 lm levelling device fully automatic with response < 30 s. -/
def a367A_deviceOk (fluxOver2000 usesDevice onlySuppliedTools fullyAutomatic : Bool) (responseS : Nat) : Bool :=
  !usesDevice || (if fluxOver2000 then fullyAutomatic && responseS < 30 else onlySuppliedTools)

/-- Source: DL 132/2002 [anexo] art. 370 n.º 1 a)-d) (vigor 1900-01-01). Minimum gap indicator–dipped beam by minimum indicator intensity: 90 cd 75 mm, 175 cd 40 mm, 250 cd 20 mm, 400 cd no minimum. -/
def a370_minGapToDipped (minIntensityCd : Nat) : Option Nat :=
  if 400 ≤ minIntensityCd then some 0
  else if 250 ≤ minIntensityCd then some 20
  else if 175 ≤ minIntensityCd then some 40
  else if 90 ≤ minIntensityCd then some 75
  else none

/-- Source: DL 132/2002 [anexo] art. 370 n.º 1-2 (vigor 1900-01-01). Direction indicators: outer edge ≤ 400 mm, inner edges ≥ 500 mm, gap to dipped beam per intensity, height 350–1500 mm. -/
def a370_positionOk (outerEdgeToEndMm innerEdgeGapMm gapToDippedMm minIntensityCd heightMm : Nat) : Bool :=
  outerEdgeToEndMm ≤ 400 && 500 ≤ innerEdgeGapMm &&
  (match a370_minGapToDipped minIntensityCd with
   | some g => g ≤ gapToDippedMm
   | none => false) &&
  within 350 1500 heightMm

/-- Source: DL 132/2002 [anexo] art. 371 n.º 2 (vigor 1900-01-01). Direction indicators: vertical visibility 15° (5° down below 750 mm). -/
def a371_verticalOk (heightMm : Nat) (v : VertField) : Bool := vertOk heightMm v

inductive Supply | dc | ac
  deriving Repr, DecidableEq

/-- Source: DL 132/2002 [anexo] art. 376 n.º 2 (vigor 1900-01-01). Indicator switches on within 1 s and first goes out within 1,5 s of actuation. -/
def a376_timingOk (onMs firstOffMs : Nat) : Bool := onMs ≤ 1000 && firstOffMs ≤ 1500

/-- Source: DL 132/2002 [anexo] art. 376 n.º 3-6 (vigor 1900-01-01). Flash frequency: DC 90±30 /min; AC 90±30 at 50–100 % regime, 45–120 between idle and 50 %; lifted after one lamp fails (not by short circuit) unless a tell-tale is fitted. -/
def a376_freqOk (s : Supply) (regimePct idlePct fpm : Nat) (oneFailedNotShort hasTellTale : Bool) : Bool :=
  (oneFailedNotShort && !hasTellTale) ||
  match s with
  | .dc => within 60 120 fpm
  | .ac => (!(within 50 100 regimePct) || within 60 120 fpm) &&
           (!(within idlePct 50 regimePct) || within 45 120 fpm)

/-- Source: DL 132/2002 [anexo] art. 376 n.º 3 b), 6 (vigor 1900-01-01). DC: same-side indicators flash at the same frequency and in phase; after a failure (not short circuit) the other lamp keeps flashing or stays lit. -/
def a376_behaviourOk (s : Supply) (sameSideInPhase oneFailedNotShort otherFlashingOrLit : Bool) : Bool :=
  (s = .ac || sameSideInPhase) && (!oneFailedNotShort || otherFlashingOrLit)

/-- Source: DL 132/2002 [anexo] art. 377 (vigor 2014-09-16). Stop lamps: one or two if width ≤ 1300 mm, two if wider, plus optionally one S3/S4 centre high-mounted lamp meeting UNECE R48 (M1). -/
def a377_countOk (widthMm mainLamps : Nat) (hasS3S4 meetsR48 : Bool) : Bool :=
  (if widthMm ≤ 1300 then mainLamps = 1 || mainLamps = 2 else mainLamps = 2) && (!hasS3S4 || meetsR48)

/-- Source: DL 132/2002 [anexo] art. 379 n.º 1-4 (vigor 1900-01-01). Stop lamps: one on median / two symmetric; two rear wheels → ≥ 600 mm apart (400 if max width < 1300 mm); height 250–1500 mm; at the rear. -/
def a379_positionOk (n : Nat) (centredOnMedian symmetric twoRearWheels : Bool) (maxWidthMm gapMm heightMm : Nat)
    (atRear : Bool) : Bool :=
  rearRefOk n centredOnMedian symmetric &&
  (!(twoRearWheels && n = 2) || (if maxWidthMm < 1300 then 400 else 600) ≤ gapMm) &&
  within 250 1500 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 380 n.º 1-2 (vigor 1900-01-01). Stop lamps: 45° left and right; vertical 15° (5° down below 750 mm). -/
def a380_visibilityOk (heightMm leftDeg rightDeg : Nat) (v : VertField) : Bool :=
  45 ≤ leftDeg && 45 ≤ rightDeg && vertOk heightMm v

/-- Source: DL 132/2002 [anexo] art. 387 a)-c) (vigor 2014-09-16). Front position lamps: layout rule; two lamps → outer edges ≤ 400 mm from width end; height 350–1200 mm; at the front. -/
def a387_positionOk (layout : FrontLayout) (centredOnMedian symmetric : Bool) (outerEdgeToEndMm heightMm : Nat)
    (atFront : Bool) : Bool :=
  refOk (frontRefRule layout) centredOnMedian symmetric &&
  (!(layout = .pair) || outerEdgeToEndMm ≤ 400) && within 350 1200 heightMm && atFront

/-- Horizontal field for position lamps: one lamp 80° each side; two lamps 80° out, 45° in. -/
def positionLampHorizOk (n outwardDeg inwardDeg : Nat) : Bool :=
  80 ≤ outwardDeg && (if n = 1 then 80 else 45) ≤ inwardDeg

/-- Source: DL 132/2002 [anexo] art. 388 n.º 1-2 (vigor 1900-01-01). Front position lamps: 80°/80° single, 80° out / 45° in for two; vertical 15° (5° down below 750 mm). -/
def a388_visibilityOk (n heightMm outwardDeg inwardDeg : Nat) (v : VertField) : Bool :=
  positionLampHorizOk n outwardDeg inwardDeg && vertOk heightMm v

/-- Source: DL 132/2002 [anexo] art. 395 a)-c) (vigor 2014-09-16). Rear position lamps: one on median / two symmetric; two rear wheels and width > 1300 mm → outer edges ≤ 400 mm; height 250–1500 mm; at the rear. -/
def a395_positionOk (n : Nat) (centredOnMedian symmetric twoRearWheels : Bool) (widthMm outerEdgeToEndMm heightMm : Nat)
    (atRear : Bool) : Bool :=
  rearRefOk n centredOnMedian symmetric &&
  (!(twoRearWheels && widthMm > 1300) || outerEdgeToEndMm ≤ 400) &&
  within 250 1500 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 396 n.º 1-2 (vigor 1900-01-01). Rear position lamps: same visibility as front position lamps. -/
def a396_visibilityOk (n heightMm outwardDeg inwardDeg : Nat) (v : VertField) : Bool :=
  positionLampHorizOk n outwardDeg inwardDeg && vertOk heightMm v

/-- Source: DL 132/2002 [anexo] art. 411 n.º 1-4 (vigor 1900-01-01). Rear fog lamp: one on median (or on the side opposite normal traffic) / two symmetric; two rear wheels → ≥ 600 mm apart (400 if max width < 1300 mm); height 250–1000 mm; at rear; ≥ 100 mm from the stop lamp. -/
def a411_positionOk (n : Nat) (centredOnMedian onOppositeSide symmetric twoRearWheels : Bool)
    (maxWidthMm gapMm heightMm gapToStopMm : Nat) (atRear : Bool) : Bool :=
  rearRefOk n (centredOnMedian || onOppositeSide) symmetric &&
  (!(twoRearWheels && n = 2) || (if maxWidthMm < 1300 then 400 else 600) ≤ gapMm) &&
  within 250 1000 heightMm && atRear && 100 ≤ gapToStopMm

/-- Source: DL 132/2002 [anexo] art. 419 n.º 1-3 (vigor 1900-01-01). Reversing lamps: no width rule, height 250–1200 mm, at the rear. -/
def a419_positionOk (heightMm : Nat) (atRear : Bool) : Bool := within 250 1200 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 439 a)-c) (vigor 2014-09-16). Non-triangular rear reflectors (Ch. VI): one on median / two symmetric with outer edges ≤ 400 mm; height 250–900 mm; at the rear. -/
def a439_positionOk (n : Nat) (centredOnMedian symmetric : Bool) (outerEdgeToEndMm heightMm : Nat) (atRear : Bool) : Bool :=
  rearRefOk n centredOnMedian symmetric && (!(n = 2) || outerEdgeToEndMm ≤ 400) &&
  within 250 900 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 440 n.º 1-2 (vigor 1900-01-01). Non-triangular rear reflector: 30° left and right; vertical 15° (5° down below 750 mm). -/
def a440_visibilityOk (heightMm leftDeg rightDeg : Nat) (v : VertField) : Bool :=
  30 ≤ leftDeg && 30 ≤ rightDeg && vertOk heightMm v

/-- Source: DL 132/2002 [anexo] art. 446 n.º 1-3 (vigor 1900-01-01). Non-triangular side reflector: no width rule, height 300–900 mm, not coverable by rider, passenger or clothing. -/
def a446_positionOk (heightMm : Nat) (coverableByOccupants : Bool) : Bool :=
  within 300 900 heightMm && !coverableByOccupants

/-! ### Theorems -/

/-- The 750 mm cliff shared by all vertical-visibility articles: 1 mm higher triples the downward angle. -/
theorem minDown_cliff : minDownAngle 749 = 5 ∧ minDownAngle 750 = 15 := by decide

/-- 349-F: automatic deactivation dominates every permitted-off and must-on case. -/
theorem drl_autoOff_dominates (i : DrlInputs) (h : i.frontFogOn = true) : a349F_status i = .mustBeOff := by
  simp [a349F_status, a349F_autoOff, h]

/-- 349-F: a manual switch-off made above 10 km/h has no effect. -/
theorem drl_manual_off_above_10 (i : DrlInputs) (h : 10 < i.speedAtManualOffKmh) :
    a349F_manualOffEffective i = false := by
  simp [a349F_manualOffEffective]; intros; omega

/-- 349-F n.º 3 d): hysteresis — between 1000 and 7000 lux the state is kept. -/
theorem drl_hysteresis (prev : Bool) (lux : Nat) (h1 : 1000 ≤ lux) (h2 : lux < 7000) :
    a349F_autoDippedNext prev lux = prev := by
  unfold a349F_autoDippedNext
  rw [if_neg (by omega), if_neg (by omega)]

/-- 367-A n.º 4 as printed: up to 0,8 m it overlaps n.º 2 and only −1,5 % is left. Only the misprint
is a finding, not this effect. -/
theorem a367A_aimOk_literal_iff_of_le_800 (h : Nat) (aim : Int) (hh : h ≤ 800) :
    a367A_initialAimOk_literal h aim = true ↔ aim = -15 := by
  simp [a367A_initialAimOk_literal, withinI, hh]; omega

/-- 367-A n.º 4 as printed: above 1,0 m there is no rule for the initial aim. Only the misprint is a
finding, not this effect. -/
theorem a367A_aimOk_literal_eq_true_of_gt_1000 (h : Nat) (aim : Int) (hh : 1000 < h) :
    a367A_initialAimOk_literal h aim = true := by
  simp [a367A_initialAimOk_literal]; omega

/-- Finding: 367-A n.º 4 says «no máximo» where the sequence of n.os 2 to 4 asks for a minimum. The
printed and the corrected text differ both below 0,8 m and above 1,0 m. -/
theorem aim_readings_differ :
    a367A_initialAimOk_literal 700 (-10) = false ∧ a367A_initialAimOk_intended 700 (-10) = true ∧
    a367A_initialAimOk_literal 1200 0 = true ∧ a367A_initialAimOk_intended 1200 0 = false := by decide

/-- Finding: minus signs are missing in art. 367-A n.os 5 and 6. With the signs as printed an
initial aim of −1,7 % has no load band, with the signs restored it has one; that such an aim has no
rule is not claimed. -/
theorem loadBands_printed_and_corrected_differ_at_minus_17 :
    a367A_loadBands_literal (-17) false = [] ∧ a367A_loadBands_literal (-17) true = [] ∧
    a367A_loadBands_intended (-17) = [(-30, -10)] := by decide

/-- 364 vs 367-A: a lamp aimed initially at −1,8 % that dips to −2,8 % under load passes 367-A n.º 5 but fails 364 n.º 2 without an external adjuster. -/
theorem aim364_stricter_than_367A :
    inBands (a367A_loadBands_intended (-18)) (-28) (-18) = true ∧
    a364_orientationOk true (-28) false = false := by decide

/-- 370: the required gap to the dipped beam never grows with indicator intensity. -/
theorem a370_gap_antitone (a b : Nat) (ha : 90 ≤ a) (hab : a ≤ b) :
    ∃ ga gb, a370_minGapToDipped a = some ga ∧ a370_minGapToDipped b = some gb ∧ gb ≤ ga := by
  unfold a370_minGapToDipped
  repeat' split
  all_goals first | (exact ⟨_, _, rfl, rfl, by omega⟩) | omega

/-- 376: the AC low-regime band (n.º 5) contains the 90 ± 30 band (n.º 4); at exactly 50 % both apply. -/
theorem a376_band_nested (f : Nat) (h : within 60 120 f = true) : within 45 120 f = true := by
  simp [within] at *; omega

theorem a376_at_50_pct : a376_freqOk .ac 50 20 50 false false = false := by decide

end Law.Acts.DL_132_2002.P034
