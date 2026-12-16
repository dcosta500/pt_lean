import Law.Common

/-!
# DL 132/2002 — Regulation on the installation of lighting and light-signalling devices on two- and
# three-wheel motor vehicles (anexo), batch 032

## Articles formalized (all, [anexo])
Chapter III (Secção II): 113 (vertical angles, indicators), 118 (flasher timing and frequency), 119 (number of
brake lights), 121 (brake-light location), 122 (brake-light angles), 129 (front position-lamp location),
130 (front position-lamp angles), 137 (rear position-lamp location), 138 (rear position-lamp angles),
145 (non-triangular rear reflector location), 146 (rear reflector angles), 155 (side reflector location),
156 (side reflector angles), 167-A (number of daytime running lamps), 167-C (DRL location, DRL dimming next to
the front indicator), 167-F (DRL switching logic).
Chapter IV (Secção II): 171 (main-beam location), 180 (dipped-beam location), 182 (dipped-beam aim),
188 (indicator location, spacing table by intensity), 189 (vertical angles, indicators), 194 (flasher timing and
frequency), 197 (brake-light location), 198 (brake-light angles).

## Modelling choices and readings
* Lengths in mm (`Nat`), lateral positions of reference centres as signed offsets (`Int`, mm) from the median
  longitudinal plane; "centred" = offset 0, "symmetric" = offsets sum to 0. Angles in whole degrees, times in ms,
  flash frequency in periods per minute, luminous intensity in cd, illuminance in lux, aim in tenths of a percent.
* Visibility angles are minimum extents of the field of geometric visibility ("deve ter 15º"); the downward
  reduction to 5º ("podendo ... ser reduzido") applies only when the mounting height is strictly below 750 mm.
* Art. 118/194 n.º 4-5: the engine regime is a percentage of the regime at the vehicle's maximum speed; at exactly
  50 % both paragraphs apply and both bands must hold (their intersection is the n.º 4 band, `ac_bands_at_50`).
  A regime below the manufacturer's idle or above 100 % is not regulated (frequency unconstrained).
  The anti-visibility requirement of annexes VII / XI (front indicators not visible from the rear, etc.) is a
  `Bool` input; the annexes themselves are not in the DB text.
* Art. 119 c) / 167-A: the top-centre S3/S4 brake light is read as optional ("pode ser montada"), conditioned on
  a `Bool` input that it meets UNECE Regulation 48 for M1 vehicles; it does not count toward a) / b).
* Art. 121 n.º 1: the 600 / 400 mm spacing applies when there are two brake lights on a vehicle with two rear
  wheels; 400 mm only if the maximum width is strictly below 1300 mm.
* Art. 188 n.º 1: the table is read by tiers — an indicator whose minimum intensity reaches 90 / 175 / 250 / 400 cd
  needs 75 / 40 / 20 mm / no minimum to the nearest dipped beam; d) «=<20 mm» is read as "20 mm or less is
  allowed", i.e. no minimum. Intensities below 90 cd are not covered by the table (`none`). The 240 mm spacing
  applies only to illuminating surfaces outside the planes tangent to the headlamp(s) (a `Bool` input).
* Art. 167-F: modelled as a one-step decision over the current state. Mandatory switch-off (n.º 3) prevails over
  everything; the n.º 1 exceptions and a valid manual deactivation (n.º 2) allow the DRL to stay off; otherwise
  the DRL must be on with the main switch. Between 1000 and 7000 lux (n.º 3 d) the previous automatic state is
  kept (hysteresis), given as an input. Whether the speedometer is "claramente legível" is a `Bool` input.
* Judgment criteria (art. 155 n.º 3 "não possa ser tapado", art. 167-C c) / 171 n.º 2 / 180 n.º 3 "não causar
  incómodo") are `Bool` inputs.

## Notes (not findings)
* Art. 119 a) uses "largura total não superior a 1300 mm" and art. 121 n.º 1 grants the 400 mm reduction only
  for width "inferior a 1300 mm": a twin-rear-wheel vehicle exactly 1300 mm wide may fit one or two brake lights,
  but two must be 600 mm apart (`width1300_two_lights_need_600`). A boundary difference, not a conflict.
* Art. 167-F n.º 2 says the DRL "devem ser automaticamente reativadas" above 10 km/h or after 100 m, while
  n.º 3 b) / c) require switch-off with front fog lamps or headlamps on; read literally they collide
  (`manual_reactivation_vs_fog`). Read as n.º 3 prevailing (the obvious reading), there is no gap.
* Art. 118 n.º 1 / 194 n.º 1 are measurement conditions, encoded only as a premise in the docstring.
* Art. 167-A a) says "largura global", b) "largura total" — same quantity assumed.
* Art. 129 a) i) and ii) produce the same placement rule (centred unless another front lamp is beside it,
  then symmetric) — redundancy, encoded once (`frontCentringOk`).
* Art. 167-C d): "esteja desligada" lacks a subject (the DRL); read as the DRL on that side.

## Findings
None.

## Left out
Art. 113 n.º 1 and 189 n.º 1 (horizontal angles only in annexes VIII / XII, not in the DB text); annexes VII / XI
(zones); the content of art. 5 n.º 4, art. 10 n.os 10-11 and art. 134 to which arts. 188 and 167-F refer;
UNECE Regulation 48 itself.
-/

namespace Law.Acts.DL_132_2002.P032

/-! ## Shared helpers -/

/-- Height band check: `lo ≤ h ≤ hi` (mm above the ground). -/
def inBand (lo hi h : Nat) : Bool := lo ≤ h && h ≤ hi

/-- Minimum downward vertical visibility angle (degrees): 15º, reducible to 5º when the lamp is lower than
750 mm. Pattern shared by the "Visibilidade geométrica" articles below. -/
def minDownAngle (heightMm : Nat) : Nat := if heightMm < 750 then 5 else 15

/-- Vertical visibility rule shared by all "Visibilidade geométrica" articles: 15º up, and 15º down
(or 5º if the height is below 750 mm). -/
def verticalOk (heightMm up down : Nat) : Bool := 15 ≤ up && minDownAngle heightMm ≤ down

/-- Lateral placement: one lamp centred on the median plane (offset 0) or a pair symmetric about it. -/
def centredOrSymmetric (pair : Bool) (x1 x2 : Int) : Bool := if pair then x1 + x2 == 0 else x1 == 0

/-- Front-lamp width rule used by arts. 129, 167-C, 171, 180: a lamp of this function is centred, unless another
front lamp is mounted beside it (then the two reference centres are symmetric), and two lamps of this function are
symmetric. Whether the single lamp is independent or mutually incorporated does not change the rule. -/
def frontCentringOk (count : Nat) (otherBeside : Bool) (x1 x2 : Int) : Bool :=
  if count = 2 then x1 + x2 == 0
  else if count = 1 then (if otherBeside then x1 + x2 == 0 else x1 == 0)
  else false

/-! ## Chapter III -/

/-- Source: DL 132/2002 [anexo] art. 113 n.º 2 (vigor 1900-01-01). Vertical angles of the direction indicators
(chapter III): 15º up and down, 5º down if the lights are below 750 mm. -/
def art113VerticalOk (heightMm up down : Nat) : Bool := verticalOk heightMm up down

/-- Inputs for a direction-indicator flasher test (arts. 118 / 194). -/
structure FlasherTest where
  /-- Indicators fed with direct current (otherwise alternating current). -/
  dc : Bool
  /-- Delay from operating the control to the light switching on, ms. -/
  onDelayMs : Nat
  /-- Delay from operating the control to the first extinction, ms. -/
  firstOffMs : Nat
  /-- Flash frequency, periods per minute. -/
  freq : Nat
  /-- Engine regime, % of the regime at maximum vehicle speed (AC case). -/
  regimePct : Nat
  /-- Manufacturer's idle regime, same unit. -/
  idlePct : Nat
  /-- Same-side indicators flash at the same frequency and in phase. -/
  sameSideInPhase : Bool
  /-- Front indicators not visible from the rear (and vice versa) in the annex zones. -/
  zonesRespected : Bool
  /-- One indicator has failed other than by short circuit. -/
  oneFailed : Bool
  /-- With one failed, the other keeps flashing or stays lit. -/
  otherFlashingOrLit : Bool

/-- Frequency bands (periods per minute) applicable to AC indicators at a given regime: n.º 4 (50–100 %):
90 ± 30; n.º 5 (idle–50 %): 90 + 30 down to 90 − 45. Both apply at exactly 50 %. -/
def acBands (idlePct regimePct : Nat) : List (Nat × Nat) :=
  (if 50 ≤ regimePct && regimePct ≤ 100 then [(60, 120)] else []) ++
  (if idlePct ≤ regimePct && regimePct ≤ 50 then [(45, 120)] else [])

/-- Source: DL 132/2002 [anexo] art. 118 n.º 2 a 6 (vigor 1900-01-01). Flasher requirements (chapter III),
measured with the generator feeding only engine and lighting circuits (n.º 1): light on within 1 s and first
extinction within 1,5 s; DC: 90 ± 30 per minute, same side same frequency and in phase; AC: bands by regime,
simultaneous or alternate flashing allowed but the annex VII zones must be respected; after a failure (not by
short circuit) the other light keeps flashing or stays lit at any frequency. -/
def flasherOk (t : FlasherTest) : Bool :=
  t.onDelayMs ≤ 1000 && t.firstOffMs ≤ 1500 &&
  (if t.oneFailed then t.otherFlashingOrLit
   else if t.dc then (60 ≤ t.freq && t.freq ≤ 120) && t.sameSideInPhase
   else (acBands t.idlePct t.regimePct).all (fun b => b.1 ≤ t.freq && t.freq ≤ b.2) && t.zonesRespected)

/-- Source: DL 132/2002 [anexo] art. 119 (vigor 2014-09-16). Number of brake lights: one or two if the total
width is ≤ 1300 mm, two if wider; c) an extra top-centre S3/S4 brake light is optional and allowed only if it meets
UNECE Regulation 48 for M1 vehicles. -/
def art119Ok (widthMm mainCount : Nat) (hasS3S4 s3s4MeetsR48M1 : Bool) : Bool :=
  (if widthMm ≤ 1300 then mainCount = 1 || mainCount = 2 else mainCount = 2) &&
  (!hasS3S4 || s3s4MeetsR48M1)

/-- Minimum spacing (mm) between the two brake lights of a twin-rear-wheel vehicle (art. 121 n.º 1). -/
def art121MinGap (maxWidthMm : Nat) : Nat := if maxWidthMm < 1300 then 400 else 600

/-- Source: DL 132/2002 [anexo] art. 121 (vigor 1900-01-01). Brake-light location (chapter III): one light centred
or two symmetric; two brake lights on a twin-rear-wheel vehicle at least 600 mm apart (400 mm if the maximum width
is below 1300 mm); 250–1500 mm above the ground; at the rear. -/
def art121Ok (count : Nat) (x1 x2 : Int) (twoRearWheels : Bool) (maxWidthMm gapMm heightMm : Nat)
    (atRear : Bool) : Bool :=
  centredOrSymmetric (count = 2) x1 x2 &&
  (!(count = 2 && twoRearWheels) || art121MinGap maxWidthMm ≤ gapMm) &&
  inBand 250 1500 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 122 (vigor 1900-01-01). Brake-light angles (chapter III): 45º left and
right; 15º up and down, 5º down below 750 mm. -/
def art122Ok (heightMm left right up down : Nat) : Bool :=
  45 ≤ left && 45 ≤ right && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 129 (vigor 2014-09-16). Front position-lamp location: width rule of
`frontCentringOk`; with two lamps, outer edge of the light-emitting surface within 400 mm of the vehicle's extreme
width; 350–1200 mm above the ground; at the front. -/
def art129Ok (count : Nat) (otherBeside : Bool) (x1 x2 : Int) (edgeToSideMm heightMm : Nat)
    (atFront : Bool) : Bool :=
  frontCentringOk count otherBeside x1 x2 &&
  (count != 2 || edgeToSideMm ≤ 400) &&
  inBand 350 1200 heightMm && atFront

/-- Required horizontal angles (outward, inward) for position lamps: 80º/80º with one lamp, 80º outward and 45º
inward with two (arts. 130 / 138 n.º 1). -/
def positionHorizReq (count : Nat) : Nat × Nat := if count = 2 then (80, 45) else (80, 80)

/-- Source: DL 132/2002 [anexo] art. 130 (vigor 1900-01-01). Front position-lamp angles: 80º each side (one lamp)
or 80º outward / 45º inward (two); 15º up and down, 5º down below 750 mm. -/
def art130Ok (count heightMm outward inward up down : Nat) : Bool :=
  (positionHorizReq count).1 ≤ outward && (positionHorizReq count).2 ≤ inward && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 137 (vigor 2014-09-16). Rear position-lamp location: one centred or two
symmetric; for twin-rear-wheel vehicles wider than 1300 mm, outer edges within 400 mm of the extreme width;
250–1500 mm above the ground; at the rear. -/
def art137Ok (count : Nat) (x1 x2 : Int) (twoRearWheels : Bool) (widthMm edgeToSideMm heightMm : Nat)
    (atRear : Bool) : Bool :=
  centredOrSymmetric (count = 2) x1 x2 &&
  (!(twoRearWheels && 1300 < widthMm) || edgeToSideMm ≤ 400) &&
  inBand 250 1500 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 138 (vigor 1900-01-01). Rear position-lamp angles: as art. 130. -/
def art138Ok (count heightMm outward inward up down : Nat) : Bool :=
  (positionHorizReq count).1 ≤ outward && (positionHorizReq count).2 ≤ inward && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 145 (vigor 2014-09-16). Non-triangular rear reflector location: one centred
or two symmetric; with two, outer edges within 400 mm of the extreme width; 250–900 mm above the ground; at the rear. -/
def art145Ok (count : Nat) (x1 x2 : Int) (edgeToSideMm heightMm : Nat) (atRear : Bool) : Bool :=
  centredOrSymmetric (count = 2) x1 x2 &&
  (count != 2 || edgeToSideMm ≤ 400) &&
  inBand 250 900 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 146 (vigor 1900-01-01). Rear reflector angles: 30º left and right; 15º up
and down, 5º down below 750 mm. -/
def art146Ok (heightMm left right up down : Nat) : Bool :=
  30 ≤ left && 30 ≤ right && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 155 (vigor 1900-01-01). Non-triangular side reflectors: no width rule;
300–900 mm above the ground; placed so that rider, passenger or clothing cannot normally cover them (judgment). -/
def art155Ok (heightMm : Nat) (cannotBeCovered : Bool) : Bool :=
  inBand 300 900 heightMm && cannotBeCovered

/-- Source: DL 132/2002 [anexo] art. 156 (vigor 1900-01-01). Side reflector angles: 30º forward and rearward;
15º up and down, 5º down below 750 mm. -/
def art156Ok (heightMm forward rearward up down : Nat) : Bool :=
  30 ≤ forward && 30 ≤ rearward && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 167-A (vigor 1900-01-01). Number of daytime running lamps: one or two if the
width is ≤ 1300 mm, two if wider. -/
def art167ACountOk (widthMm count : Nat) : Bool :=
  if widthMm ≤ 1300 then count = 1 || count = 2 else count = 2

/-- Source: DL 132/2002 [anexo] art. 167-C a) a c) (vigor 1900-01-01). DRL location: width rule of
`frontCentringOk`; inner edges at least 500 mm apart on vehicles wider than 1300 mm (two lamps); 250–1500 mm above
the ground; at the front, deemed met if the light causes no discomfort to the rider. -/
def art167CLocationOk (count : Nat) (otherBeside : Bool) (x1 x2 : Int) (widthMm innerGapMm heightMm : Nat)
    (noDiscomfort : Bool) : Bool :=
  frontCentringOk count otherBeside x1 x2 &&
  (!(1300 < widthMm && count = 2) || 500 ≤ innerGapMm) &&
  inBand 250 1500 heightMm && noDiscomfort

/-- Source: DL 132/2002 [anexo] art. 167-C d) (vigor 1900-01-01). If the front indicator is 40 mm or less from the
DRL, while that indicator is activated (on and off cycle) the DRL on that side is off or at most 140 cd. -/
def art167CIndicatorOk (distMm : Nat) (indicatorActive drlOn : Bool) (drlCd : Nat) : Bool :=
  !(distMm ≤ 40 && indicatorActive) || !drlOn || drlCd ≤ 140

/-- State of the vehicle for the DRL switching logic of art. 167-F. -/
structure DrlState where
  mainSwitchOn : Bool
  /-- n.º 1 a) automatic transmission in park. -/
  parkPosition : Bool
  /-- n.º 1 b) hand brake applied. -/
  handbrake : Bool
  /-- n.º 1 c) not yet moved since the last manual activation of main switch and propulsion. -/
  beforeFirstMove : Bool
  /-- n.º 2 the rider switched the DRL off manually. -/
  manuallyOff : Bool
  speedKmh : Nat
  /-- Distance travelled since the manual switch-off, m. -/
  distSinceManualOffM : Nat
  fogFrontOn : Bool
  headlampsOn : Bool
  /-- Headlamps used only for intermittent flashing signals. -/
  headlampsFlashingOnly : Bool
  ambientLux : Nat
  /-- Speedometer still clearly legible (e.g. always illuminated) — judgment input. -/
  speedometerLegible : Bool
  /-- Green non-flashing tell-tale per art. 134 or a specific green DRL tell-tale. -/
  greenTellTale : Bool
  /-- Previous automatic low-light state (dipped beam engaged automatically). -/
  prevAutoDipped : Bool

/-- n.º 3 d) automatic low-light mode: engaged below 1000 lux, released at 7000 lux or more, otherwise unchanged;
only when the speedometer stays legible and there is no green tell-tale. -/
def autoDipped (s : DrlState) : Bool :=
  s.speedometerLegible && !s.greenTellTale &&
  (if s.ambientLux < 1000 then true else if 7000 ≤ s.ambientLux then false else s.prevAutoDipped)

/-- n.º 3: cases where the DRL must be switched off automatically. -/
def drlMustBeOff (s : DrlState) : Bool :=
  !s.mainSwitchOn || s.fogFrontOn || (s.headlampsOn && !s.headlampsFlashingOnly) || autoDipped s

/-- n.º 2: a manual switch-off is valid only at ≤ 10 km/h and lapses above 10 km/h or after more than 100 m. -/
def manualOffValid (s : DrlState) : Bool :=
  s.manuallyOff && s.speedKmh ≤ 10 && s.distSinceManualOffM ≤ 100

/-- Source: DL 132/2002 [anexo] art. 167-F (vigor 1900-01-01). DRL switching: with the main switch on the DRL must
be lit, except (n.º 1) in park, with the hand brake on or before the first move, or (n.º 2) after a manual
switch-off that has not lapsed; and it must be off (n.º 3) with the main switch off, front fog lamps on,
headlamps on (other than flashing) or in automatic low-light mode. Result: `some true` = must be on,
`some false` = must be off, `none` = either is allowed. -/
def drlRequired (s : DrlState) : Option Bool :=
  if drlMustBeOff s then some false
  else if s.parkPosition || s.handbrake || s.beforeFirstMove || manualOffValid s then none
  else some true

/-- Source: DL 132/2002 [anexo] art. 167-F n.º 3 d) i) e ii) (vigor 1900-01-01). Timing in automatic low-light
mode: dipped beam on within 2 s of the drop below 1000 lux; on return to ≥ 7000 lux, dipped beam off within 5 to
300 s. -/
def autoTimingOk (dippedOnDelayMs dippedOffDelayMs : Nat) : Bool :=
  dippedOnDelayMs ≤ 2000 && 5000 ≤ dippedOffDelayMs && dippedOffDelayMs ≤ 300000

/-! ## Chapter IV -/

/-- Source: DL 132/2002 [anexo] art. 171 (vigor 1900-01-01). Main-beam location: width rule of `frontCentringOk`
(the "beside" lamp in b) being an independent dipped beam); at the front, deemed met if no discomfort to the rider;
independent main beam within 200 mm of the dipped beam's illuminating surface; two main beams at most 200 mm
apart. -/
def art171Ok (count : Nat) (otherBeside : Bool) (x1 x2 : Int) (noDiscomfort independent : Bool)
    (toDippedMm betweenMm : Nat) : Bool :=
  frontCentringOk count otherBeside x1 x2 && noDiscomfort &&
  (!independent || toDippedMm ≤ 200) && (count != 2 || betweenMm ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 180 (vigor 1900-01-01). Dipped-beam location: width rule of
`frontCentringOk`; 500–1200 mm above the ground; at the front, deemed met if no discomfort; two dipped beams at
most 200 mm apart. -/
def art180Ok (count : Nat) (otherBeside : Bool) (x1 x2 : Int) (heightMm : Nat) (noDiscomfort : Bool)
    (betweenMm : Nat) : Bool :=
  frontCentringOk count otherBeside x1 x2 && inBand 500 1200 heightMm && noDiscomfort &&
  (count != 2 || betweenMm ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 182 (vigor 1900-01-01). Dipped-beam aim: forward (may turn with the steering);
vertical inclination between −0,5 % and −2,5 % (in tenths of a percent: −25 … −5), unless an external adjuster is
fitted. -/
def art182Ok (forward : Bool) (aimTenthsPct : Int) (externalAdjuster : Bool) : Bool :=
  forward && (externalAdjuster || (-25 ≤ aimTenthsPct && aimTenthsPct ≤ -5))

/-- Source: DL 132/2002 [anexo] art. 188 n.º 1 a) a d) (vigor 1900-01-01). Minimum distance (mm) between a front
indicator and the nearest dipped beam by the indicator's minimum intensity: 90 cd → 75, 175 cd → 40,
250 cd → 20, 400 cd → no minimum (`some 0`); below 90 cd not covered (`none`). -/
def indicatorMinGap (minCd : Nat) : Option Nat :=
  if 400 ≤ minCd then some 0
  else if 250 ≤ minCd then some 20
  else if 175 ≤ minCd then some 40
  else if 90 ≤ minCd then some 75
  else none

/-- Source: DL 132/2002 [anexo] art. 188 (vigor 1900-01-01). Indicator location (chapter IV): front indicators
outside the headlamp tangent planes at least 240 mm apart, and at least the tabled distance from the nearest dipped
beam; rear indicators' inner edges at least 180 mm apart; 350–1200 mm above the ground; rear indicators' reference
centre within 300 mm of the rearmost point. -/
def art188Ok (outsideHeadlampPlanes : Bool) (frontBetweenMm minCd toDippedMm rearInnerGapMm heightMm
    rearFromEndMm : Nat) : Bool :=
  (!outsideHeadlampPlanes || 240 ≤ frontBetweenMm) &&
  (match indicatorMinGap minCd with | some g => g ≤ toDippedMm | none => false) &&
  180 ≤ rearInnerGapMm && inBand 350 1200 heightMm && rearFromEndMm ≤ 300

/-- Source: DL 132/2002 [anexo] art. 189 n.º 2 (vigor 1900-01-01). Vertical angles of the indicators (chapter IV):
15º up and down, 5º down below 750 mm. -/
def art189VerticalOk (heightMm up down : Nat) : Bool := verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 194 n.º 2 a 6 (vigor 1900-01-01). Flasher requirements (chapter IV): the same
text as art. 118, with annex XI zones instead of annex VII. -/
def flasherOkCh4 (t : FlasherTest) : Bool := flasherOk t

/-- Source: DL 132/2002 [anexo] art. 197 (vigor 1900-01-01). Brake-light location (chapter IV): one centred or two
symmetric; 250–1500 mm above the ground; at the rear (no spacing rule, unlike art. 121). -/
def art197Ok (count : Nat) (x1 x2 : Int) (heightMm : Nat) (atRear : Bool) : Bool :=
  centredOrSymmetric (count = 2) x1 x2 && inBand 250 1500 heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 198 (vigor 1900-01-01). Brake-light angles (chapter IV): 45º left and right;
15º up and down, 5º down below 750 mm. -/
def art198Ok (heightMm left right up down : Nat) : Bool :=
  45 ≤ left && 45 ≤ right && verticalOk heightMm up down

/-! ## Theorems -/

/-- The 5º reduction is reachable for every lamp with a height band in this batch: each band contains heights
both below and at/above 750 mm (brake 250–1500, front position 350–1200, rear reflector 250–900, side reflector
300–900, indicators 350–1200). -/
theorem reduction_reachable :
    [(250, 1500), (350, 1200), (250, 900), (300, 900)].all
      (fun b => inBand b.1 b.2 b.1 && b.1 < 750 && inBand b.1 b.2 750) = true := by decide

/-- The required downward angle never increases as the lamp is lowered. -/
theorem minDownAngle_mono (h h' : Nat) (hh : h ≤ h') : minDownAngle h ≤ minDownAngle h' := by
  unfold minDownAngle; split <;> split <;> omega

/-- AC bands: at exactly 50 % both n.º 4 and n.º 5 apply, so the binding band is 60–120. -/
theorem ac_bands_at_50 (idle : Nat) (hi : idle ≤ 50) : acBands idle 50 = [(60, 120), (45, 120)] := by
  unfold acBands; simp [hi]

/-- The low-regime AC band (n.º 5) is wider than the DC / high-regime band: frequencies 45–59 per minute are
allowed only at low engine regime. -/
theorem low_regime_band_wider (f : Nat) :
    (60 ≤ f ∧ f ≤ 120) → (45 ≤ f ∧ f ≤ 120) := by omega

/-- After a failure (n.º 6) the frequency is unconstrained. -/
theorem failure_frequency_free (t : FlasherTest) (hf : t.oneFailed = true) (hl : t.otherFlashingOrLit = true)
    (h1 : t.onDelayMs ≤ 1000) (h2 : t.firstOffMs ≤ 1500) (f : Nat) : flasherOk { t with freq := f } = true := by
  simp [flasherOk, hf, hl, h1, h2]

/-- Art. 119 vs art. 121 boundary: a twin-rear-wheel vehicle exactly 1300 mm wide may fit two brake lights
(art. 119 a)) but they must be 600 mm apart — the 400 mm reduction needs width below 1300 mm. -/
theorem width1300_two_lights_need_600 :
    art119Ok 1300 2 false false = true ∧ art121MinGap 1300 = 600 ∧ art121MinGap 1299 = 400 := by decide

/-- Art. 119 and art. 167-A impose the same count rule on brake lights and DRL. -/
theorem brake_and_drl_counts_agree (w n : Nat) : art119Ok w n false false = art167ACountOk w n := by
  unfold art119Ok art167ACountOk; split <;> simp

/-- Art. 188 table: the required clearance to the dipped beam is non-increasing in the indicator's intensity. -/
theorem indicatorMinGap_antitone (a b ga gb : Nat) (hab : a ≤ b) (ha : indicatorMinGap a = some ga)
    (hb : indicatorMinGap b = some gb) : gb ≤ ga := by
  unfold indicatorMinGap at ha hb
  repeat' split at ha
  all_goals repeat' split at hb
  all_goals (simp only [Option.some.injEq, reduceCtorEq] at ha hb <;> omega)

/-- Art. 188 table: an indicator below 90 cd cannot satisfy the front spacing rule at any distance. -/
theorem weak_indicator_never_ok (cd : Nat) (h : cd < 90) (o d r ht e : Nat) (p : Bool) :
    art188Ok p o cd d r ht e = false := by
  have : indicatorMinGap cd = none := by unfold indicatorMinGap; simp only [show ¬ 400 ≤ cd by omega, show ¬ 250 ≤ cd by omega, show ¬ 175 ≤ cd by omega, show ¬ 90 ≤ cd by omega, if_false]
  simp [art188Ok, this]

/-- Art. 167-F n.º 3 d): the automatic low-light thresholds leave a hysteresis band, so no illuminance both
engages and releases the mode. -/
theorem lux_thresholds_disjoint (lux : Nat) : ¬ (lux < 1000 ∧ 7000 ≤ lux) := by omega

/-- Art. 167-F n.º 2: a manual switch-off never survives above 10 km/h. -/
theorem manual_off_lapses (s : DrlState) (h : 10 < s.speedKmh) : manualOffValid s = false := by
  simp [manualOffValid]; intro _; omega

/-- Art. 167-F: with the main switch on, no exception and no automatic switch-off, the DRL must be lit above
10 km/h even if the rider switched it off. -/
theorem drl_on_when_moving (s : DrlState) (hoff : drlMustBeOff s = false) (hp : s.parkPosition = false)
    (hb : s.handbrake = false) (hf : s.beforeFirstMove = false) (hv : 10 < s.speedKmh) :
    drlRequired s = some true := by
  simp [drlRequired, hoff, hp, hb, hf, manual_off_lapses s hv]

/-- Literal collision in art. 167-F: n.º 2's reactivation condition (speed above 10 km/h after a manual
switch-off) and n.º 3 b)'s switch-off condition (front fog lamps on) can hold together; the model lets n.º 3
prevail. -/
theorem manual_reactivation_vs_fog :
    ∃ s : DrlState, s.manuallyOff = true ∧ 10 < s.speedKmh ∧ s.fogFrontOn = true ∧ s.mainSwitchOn = true ∧
      drlRequired s = some false :=
  ⟨{ mainSwitchOn := true, parkPosition := false, handbrake := false, beforeFirstMove := false,
     manuallyOff := true, speedKmh := 50, distSinceManualOffM := 500, fogFrontOn := true, headlampsOn := false,
     headlampsFlashingOnly := false, ambientLux := 20000, speedometerLegible := true, greenTellTale := false,
     prevAutoDipped := false }, rfl, by decide, rfl, rfl, rfl⟩

/-- Art. 167-F n.º 3 d) ii): the 5–300 s dipped-beam release window is non-empty and starts after the 2 s
engagement limit. -/
theorem auto_timing_window : autoTimingOk 2000 5000 = true ∧ autoTimingOk 2000 300000 = true ∧
    autoTimingOk 0 4999 = false := by decide

/-- Art. 182: a dipped beam aimed horizontally (0 %) is non-compliant unless an external adjuster is fitted. -/
theorem horizontal_aim_needs_adjuster : art182Ok true 0 false = false ∧ art182Ok true 0 true = true := by decide

end Law.Acts.DL_132_2002.P032
