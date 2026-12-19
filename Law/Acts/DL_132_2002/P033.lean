import Law.Common

/-!
# DL 132/2002 — lighting and light-signalling installation on two- and three-wheel vehicles, batch 033

Regulation annexed to DL 132/2002 (Capítulos IV and V, Secção II): location, geometric visibility, orientation
and other prescriptions for position lamps, rear fog lamps, reflectors, main/dipped beams, direction indicators
and stop lamps.

## Articles formalized (all, [anexo])
205, 213, 229, 249, 255, 262, 271, 279, 288, 296, 304, 320, 340 (location: width arrangement, height band,
length, edge distances); 206, 214, 250, 256, 280 n.º 2, 289, 297, 305, 341 (geometric visibility);
273 (dipped-beam orientation, −0,5 % … −2,5 %); 285 (indicator timing and flashing frequency).

## Modelling choices and readings
* Lengths in whole millimetres (`Nat`), angles in whole degrees, times in milliseconds, flashing frequency in
  periods per minute, beam inclination in tenths of a percent (`Int`, −0,5 % = −5).
* Height bands are closed intervals ("a X mm, no mínimo, e a Y mm, no máximo").
* Visibility angles are minima the lamp must cover. "podendo o ângulo vertical abaixo da horizontal ser reduzido
  a 5º, se a altura ... for inferior a 750 mm" is a permission: the required downward angle is 5º below 750 mm
  (strictly) and 15º otherwise (`minDownAngle`).
* Width arrangements ("acima, abaixo ou ao lado de outra luz", "incorporada mutuamente", two lamps) are an
  enumeration `Arrangement`; the rule returns whether the reference centre must lie in the median longitudinal
  plane or be symmetric with the other lamp.
* Art. 279 n.º 1 d) "=<20 mm" for a 400 cd indicator, in a list headed "é necessária uma distância mínima",
  is read as "no minimum beyond 20 mm" (required minimum 0). Intensities between the listed values use the
  next lower listed value; below 90 cd the table gives no distance (`none`).
* Art. 285: the 50 % engine-speed point is in both n.º 4 ("entre 50% e 100%") and n.º 5 ("entre ... marcha lenta
  ... e 50%"). Main reading: n.º 4 governs at 50 % (both closed intervals, the stricter one wins);
  `ac_50pct_readings_differ` shows the frequencies 45–59 where the other reading differs.
  Failure of one indicator (n.º 6, short circuit excepted) lifts the frequency requirement.
* Judgment conditions (no glare to the rider via mirrors, reflector not concealable by rider or clothing,
  in phase / not visible in the anexo XV zones) are `Bool` inputs.

## Notes (not findings)
* Art. 262 n.º 1 b) and 271 n.º 1 b): a reciprocally incorporated beam "deve ... centro de referência ... no
  plano longitudinal médio; se ... também equipado com uma luz ... independente, instalada ao lado ..., os
  respectivos centros ... simétricos". Read cumulatively the two demands are unsatisfiable for two distinct
  side-by-side lamps (`incorporated_cumulative_unsatisfiable`); read as an exception (the natural reading) they
  are coherent. Encoded as an exception.
* Art. 262 mixes "motociclo" and "veículo" for the median plane, and n.º 1 c) says "centros geométricos" where the
  parallel art. 271 n.º 1 c) says "centros de referência". Drafting variation only.
* Art. 279 n.º 1 c) "urna" for "uma" (DB/OCR artefact).
* Every height band in this batch straddles 750 mm, so both branches of the downward-angle rule are reachable
  for every lamp (`all_bands_straddle_750`).
* Art. 280 n.º 1 horizontal angles are in anexo XVI (not in this article's text); only n.º 2 is formalized.

## Findings
None.

## Left out
Art. 279 / 285 references to anexos XV and XVI (zones, horizontal angles); art. 320 n.º 1 depends on the
direction of traffic of the registering Member State (input).
-/

namespace Law.Acts.DL_132_2002.P033

/-! ## Shared building blocks -/

/-- A closed height band above the ground, in mm. -/
structure Band where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def Band.contains (b : Band) (h : Nat) : Bool := b.lo ≤ h && h ≤ b.hi

/-- Source: DL 132/2002 [anexo] art. 206 n.º 2 (vigor 1900-01-01). Required downward vertical angle: 15º, reducible to 5º below 750 mm. -/
def minDownAngle (heightMm : Nat) : Nat := if heightMm < 750 then 5 else 15

/-- Source: DL 132/2002 [anexo] art. 214 n.º 2 (vigor 1900-01-01). Vertical visibility: 15º up, downward per `minDownAngle`. -/
def verticalOk (heightMm up down : Nat) : Bool := 15 ≤ up && minDownAngle heightMm ≤ down

/-- How a lamp is mounted relative to other front/rear lamps (width rules). -/
inductive Arrangement
  | stackedWithOther      -- independent, above or below another lamp
  | besideOther           -- independent, beside another lamp
  | incorporated          -- reciprocally incorporated with another lamp
  | twoLamps              -- two lamps of the function (one or both possibly incorporated)
  deriving DecidableEq, Repr

inductive WidthReq
  | medianPlane
  | symmetric
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 205 n.º 1 a) b) c) (vigor 1900-01-01). Width rule for the front position lamp(s). -/
def frontPosWidth : Arrangement → WidthReq
  | .stackedWithOther => .medianPlane
  | .besideOther => .symmetric
  | .incorporated => .medianPlane
  | .twoLamps => .symmetric

/-- Number of lamps of one function. -/
inductive Count
  | one
  | two
  deriving DecidableEq, Repr

/-- Horizontal angles (outward/left, inward/right). -/
structure HAngles where
  outward : Nat
  inward : Nat
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 206 n.º 1 (vigor 1900-01-01). Front position lamps: 80º/80º for one lamp, 80º out / 45º in for two. -/
def frontPosH : Count → HAngles
  | .one => ⟨80, 80⟩
  | .two => ⟨80, 45⟩

/-- Source: DL 132/2002 [anexo] art. 214 n.º 1 (vigor 1900-01-01). Rear position lamps: same horizontal angles as the front ones. -/
def rearPosH : Count → HAngles := frontPosH

def HAngles.covers (req got : HAngles) : Bool := req.outward ≤ got.outward && req.inward ≤ got.inward

/-! ## Capítulo IV -/

/-- Source: DL 132/2002 [anexo] art. 205 n.º 2 (vigor 1900-01-01). Front position lamps: 350–1200 mm. -/
def frontPosBand205 : Band := ⟨350, 1200⟩

/-- Source: DL 132/2002 [anexo] art. 205 n.º 3 (vigor 1900-01-01). Full location check for a front position lamp (length: at the front). -/
def frontPos205Ok (arr : Arrangement) (req : WidthReq) (heightMm : Nat) (atFront : Bool) : Bool :=
  frontPosWidth arr == req && frontPosBand205.contains heightMm && atFront

/-- Source: DL 132/2002 [anexo] art. 213 n.º 1 (vigor 1900-01-01). Rear position lamp width: one → median plane, two → symmetric. -/
def rearPosWidth213 : Count → WidthReq
  | .one => .medianPlane
  | .two => .symmetric

/-- Source: DL 132/2002 [anexo] art. 213 n.º 2 (vigor 1900-01-01). Rear position lamps: 250–1500 mm. -/
def rearPosBand213 : Band := ⟨250, 1500⟩

/-- Source: DL 132/2002 [anexo] art. 213 n.º 3 (vigor 1900-01-01). Full location check for rear position lamps (at the rear). -/
def rearPos213Ok (c : Count) (req : WidthReq) (heightMm : Nat) (atRear : Bool) : Bool :=
  rearPosWidth213 c == req && rearPosBand213.contains heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 229 n.º 1 (vigor 1900-01-01). Rear fog lamp width: independent stacked or incorporated → median plane; beside → symmetric. -/
def rearFogWidth229 : Arrangement → WidthReq
  | .stackedWithOther => .medianPlane
  | .besideOther => .symmetric
  | .incorporated => .medianPlane
  | .twoLamps => .symmetric

/-- Source: DL 132/2002 [anexo] art. 229 n.º 2 (vigor 1900-01-01). Rear fog lamp: 250–900 mm. -/
def rearFogBand229 : Band := ⟨250, 900⟩

/-- Source: DL 132/2002 [anexo] art. 229 n.º 3 n.º 4 (vigor 1900-01-01). Rear fog lamp: at the rear, ≥ 100 mm from the stop lamp's illuminating surface. -/
def rearFog229Ok (heightMm distToStopMm : Nat) (atRear : Bool) : Bool :=
  rearFogBand229.contains heightMm && atRear && 100 ≤ distToStopMm

/-- Source: DL 132/2002 [anexo] art. 249 n.º 2 (vigor 1900-01-01). Non-triangular side reflectors: 300–900 mm (no width rule, n.º 1). -/
def sideReflBand249 : Band := ⟨300, 900⟩

/-- Source: DL 132/2002 [anexo] art. 249 n.º 3 (vigor 1900-01-01). Side reflector: in band and not concealable by rider, passenger or clothing. -/
def sideRefl249Ok (heightMm : Nat) (notConcealable : Bool) : Bool :=
  sideReflBand249.contains heightMm && notConcealable

/-- Source: DL 132/2002 [anexo] art. 250 n.º 1 (vigor 1900-01-01). Side reflectors: 30º forward and rearward. -/
def sideReflH250 : HAngles := ⟨30, 30⟩

/-- Source: DL 132/2002 [anexo] art. 250 n.º 2 (vigor 1900-01-01). Side reflector vertical visibility. -/
def sideRefl250V (heightMm up down : Nat) : Bool := verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 255 n.º 2 (vigor 1900-01-01). Rear non-triangular reflector: 250–900 mm. -/
def rearReflBand255 : Band := ⟨250, 900⟩

/-- Source: DL 132/2002 [anexo] art. 255 n.º 1 n.º 3 (vigor 1900-01-01). Rear reflector: median plane, in band, at the rear. -/
def rearRefl255Ok (req : WidthReq) (heightMm : Nat) (atRear : Bool) : Bool :=
  req == .medianPlane && rearReflBand255.contains heightMm && atRear

/-- Source: DL 132/2002 [anexo] art. 256 n.º 1 n.º 2 (vigor 1900-01-01). Rear reflector: 30º left and right; vertical 15º, 5º below 750 mm. -/
def rearRefl256Ok (heightMm left right up down : Nat) : Bool :=
  (⟨30, 30⟩ : HAngles).covers ⟨left, right⟩ && verticalOk heightMm up down

/-! ## Capítulo V -/

/-- Source: DL 132/2002 [anexo] art. 262 n.º 1 a) b) c) (vigor 1900-01-01). Main-beam width rule; `dippedBeside` = an independent dipped beam is installed beside an incorporated main beam (exception reading). -/
def mainBeamWidth (arr : Arrangement) (dippedBeside : Bool) : WidthReq :=
  match arr with
  | .stackedWithOther => .medianPlane
  | .besideOther => .symmetric
  | .incorporated => if dippedBeside then .symmetric else .medianPlane
  | .twoLamps => .symmetric

/-- Source: DL 132/2002 [anexo] art. 262 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Main beam: at the front (= no glare to the rider), ≤ 200 mm edge gap to dipped beam if independent, ≤ 200 mm between two main beams. -/
def mainBeam262Ok (noGlareToRider : Bool) (independent : Bool) (gapToDippedMm : Nat)
    (two : Bool) (gapBetweenMm : Nat) : Bool :=
  noGlareToRider && (!independent || gapToDippedMm ≤ 200) && (!two || gapBetweenMm ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 271 n.º 1 a) b) c) (vigor 1900-01-01). Dipped-beam width rule (mirror of art. 262 n.º 1). -/
def dippedBeamWidth (arr : Arrangement) (mainBeside : Bool) : WidthReq :=
  mainBeamWidth arr mainBeside

/-- Source: DL 132/2002 [anexo] art. 271 n.º 2 (vigor 1900-01-01). Dipped beam: 500–1200 mm. -/
def dippedBand271 : Band := ⟨500, 1200⟩

/-- Source: DL 132/2002 [anexo] art. 271 n.º 3 n.º 4 (vigor 1900-01-01). Dipped beam: in band, no glare to the rider, ≤ 200 mm between two dipped beams. -/
def dipped271Ok (heightMm : Nat) (noGlareToRider two : Bool) (gapBetweenMm : Nat) : Bool :=
  dippedBand271.contains heightMm && noGlareToRider && (!two || gapBetweenMm ≤ 200)

/-- Source: DL 132/2002 [anexo] art. 273 n.º 2 (vigor 1900-01-01). Vertical aim in tenths of a percent: −25 … −5, unless an internal adjustment device is fitted. -/
def dippedAimOk (internalAdjuster : Bool) (aimTenthsPct : Int) : Bool :=
  internalAdjuster || (-25 ≤ aimTenthsPct && aimTenthsPct ≤ -5)

/-- Source: DL 132/2002 [anexo] art. 279 n.º 1 a) b) c) d) (vigor 1900-01-01). Minimum gap indicator–dipped beam by indicator minimum intensity (cd); `none` below 90 cd. -/
def indicatorGapMin (cd : Nat) : Option Nat :=
  if 400 ≤ cd then some 0
  else if 250 ≤ cd then some 20
  else if 175 ≤ cd then some 40
  else if 90 ≤ cd then some 75
  else none

/-- Source: DL 132/2002 [anexo] art. 279 n.º 1 n.º 2 (vigor 1900-01-01). Indicator location: outer edge ≤ 400 mm from width extremity, inner edges ≥ 500 mm apart, gap to dipped beam, rear centre ≤ 300 mm forward of the rear extremity, sidecar indicator behind the sidecar axle. -/
def indicator279Ok (outerToExtremityMm innerSepMm cd gapToDippedMm rearForwardMm : Nat)
    (onSidecar behindSidecarAxle : Bool) : Bool :=
  outerToExtremityMm ≤ 400 && 500 ≤ innerSepMm &&
  (match indicatorGapMin cd with
   | some g => g ≤ gapToDippedMm
   | none => false) &&
  rearForwardMm ≤ 300 && (!onSidecar || behindSidecarAxle)

/-- Source: DL 132/2002 [anexo] art. 280 n.º 2 (vigor 1900-01-01). Indicator vertical visibility (horizontal angles in anexo XVI). -/
def indicator280V (heightMm up down : Nat) : Bool := verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 285 n.º 2 (vigor 1900-01-01). Lamp lights within 1 s of actuation and first goes out within 1,5 s. -/
def indicatorTimingOk (onMs firstOffMs : Nat) : Bool := onMs ≤ 1000 && firstOffMs ≤ 1500

inductive Supply
  | dc
  | ac
  deriving DecidableEq, Repr

/-- Source: DL 132/2002 [anexo] art. 285 n.º 3 a) n.º 4 a) n.º 5 a) n.º 6 (vigor 1900-01-01). Flashing frequency band (per minute): 60–120 (DC, AC at 50–100 %), 45–120 (AC from idle to below 50 %); free after one indicator fails (not by short circuit). `regimePct` is engine speed as % of the speed at maximum vehicle speed, `aboveIdle` = at or above the manufacturer's idle speed. -/
def flashFreqOk (s : Supply) (regimePct : Nat) (aboveIdle : Bool) (otherFailedNotShort : Bool)
    (perMin : Nat) : Bool :=
  if otherFailedNotShort then true
  else match s with
    | .dc => 60 ≤ perMin && perMin ≤ 120
    | .ac =>
      if 50 ≤ regimePct && regimePct ≤ 100 then 60 ≤ perMin && perMin ≤ 120
      else if aboveIdle && regimePct < 50 then 45 ≤ perMin && perMin ≤ 120
      else true   -- outside the regimes regulated by n.º 4-5

/-- Alternative reading of art. 285 n.º 4-5 at exactly 50 %: n.º 5 (laxer) governs. -/
def flashFreqOkAlt (regimePct : Nat) (aboveIdle : Bool) (perMin : Nat) : Bool :=
  if 50 < regimePct && regimePct ≤ 100 then 60 ≤ perMin && perMin ≤ 120
  else if aboveIdle && regimePct ≤ 50 then 45 ≤ perMin && perMin ≤ 120
  else true

/-- Source: DL 132/2002 [anexo] art. 288 n.º 2 (vigor 1900-01-01). Stop lamps: 250–1500 mm. -/
def stopBand288 : Band := ⟨250, 1500⟩

/-- Source: DL 132/2002 [anexo] art. 288 n.º 1 n.º 3 (vigor 1900-01-01). Stop lamps: outer edge ≤ 400 mm from the width extremity, in band, at the rear, a third lamp symmetric to the non-sidecar one. -/
def stop288Ok (outerToExtremityMm heightMm : Nat) (atRear : Bool) (third thirdSymmetric : Bool) : Bool :=
  outerToExtremityMm ≤ 400 && stopBand288.contains heightMm && atRear && (!third || thirdSymmetric)

/-- Source: DL 132/2002 [anexo] art. 289 n.º 1 (vigor 1900-01-01). Stop lamp horizontal angles: 45º/45º; on the sidecar 45º out / 10º in. -/
def stopH289 (onSidecar : Bool) : HAngles := if onSidecar then ⟨45, 10⟩ else ⟨45, 45⟩

/-- Source: DL 132/2002 [anexo] art. 289 n.º 2 (vigor 1900-01-01). Stop lamp vertical visibility. -/
def stop289V (heightMm up down : Nat) : Bool := verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 296 n.º 2 (vigor 1900-01-01). Front position lamps (Cap. V): 350–1200 mm. -/
def frontPosBand296 : Band := ⟨350, 1200⟩

/-- Source: DL 132/2002 [anexo] art. 296 n.º 1 n.º 3 (vigor 1900-01-01). Front position lamps: outer edge ≤ 400 mm from width extremity, third symmetric, at the front. -/
def frontPos296Ok (outerToExtremityMm heightMm : Nat) (atFront third thirdSymmetric : Bool) : Bool :=
  outerToExtremityMm ≤ 400 && frontPosBand296.contains heightMm && atFront && (!third || thirdSymmetric)

/-- Source: DL 132/2002 [anexo] art. 297 n.º 1 n.º 2 (vigor 1900-01-01). Front position lamps: 80º out / 45º in; vertical 15º (5º below 750 mm). -/
def frontPos297Ok (heightMm out inn up down : Nat) : Bool :=
  (⟨80, 45⟩ : HAngles).covers ⟨out, inn⟩ && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 304 n.º 2 (vigor 1900-01-01). Rear position lamps (Cap. V): 250–1500 mm. -/
def rearPosBand304 : Band := ⟨250, 1500⟩

/-- Source: DL 132/2002 [anexo] art. 304 n.º 1 n.º 3 (vigor 1900-01-01). Rear position lamps: outer edge ≤ 400 mm, third symmetric, at the rear. -/
def rearPos304Ok (outerToExtremityMm heightMm : Nat) (atRear third thirdSymmetric : Bool) : Bool :=
  outerToExtremityMm ≤ 400 && rearPosBand304.contains heightMm && atRear && (!third || thirdSymmetric)

/-- Source: DL 132/2002 [anexo] art. 305 n.º 1 n.º 2 (vigor 1900-01-01). Rear position lamps: 80º out / 45º in; vertical 15º (5º below 750 mm). -/
def rearPos305Ok (heightMm out inn up down : Nat) : Bool :=
  (⟨80, 45⟩ : HAngles).covers ⟨out, inn⟩ && verticalOk heightMm up down

/-- Source: DL 132/2002 [anexo] art. 320 n.º 2 (vigor 1900-01-01). Rear fog lamps (Cap. V): 250–900 mm. -/
def rearFogBand320 : Band := ⟨250, 900⟩

/-- Source: DL 132/2002 [anexo] art. 320 n.º 1 n.º 3 n.º 4 (vigor 1900-01-01). Rear fog: a single lamp on the side opposite the prescribed traffic side, at the rear, ≥ 100 mm from the stop lamp. -/
def rearFog320Ok (single onOppositeSideToTraffic : Bool) (heightMm distToStopMm : Nat) (atRear : Bool) : Bool :=
  (!single || onOppositeSideToTraffic) && rearFogBand320.contains heightMm && atRear && 100 ≤ distToStopMm

/-- Source: DL 132/2002 [anexo] art. 340 n.º 2 (vigor 1900-01-01). Side reflectors (Cap. V): 300–900 mm (no width rule, n.º 1). -/
def sideReflBand340 : Band := ⟨300, 900⟩

/-- Source: DL 132/2002 [anexo] art. 340 n.º 3 (vigor 1900-01-01). Side reflector: in band and not concealable by rider, passenger or clothing. -/
def sideRefl340Ok (heightMm : Nat) (notConcealable : Bool) : Bool :=
  sideReflBand340.contains heightMm && notConcealable

/-- Source: DL 132/2002 [anexo] art. 341 n.º 1 n.º 2 (vigor 1900-01-01). Side reflectors: 30º forward and rearward; vertical 15º (5º below 750 mm). -/
def sideRefl341Ok (heightMm fwd back up down : Nat) : Bool :=
  (⟨30, 30⟩ : HAngles).covers ⟨fwd, back⟩ && verticalOk heightMm up down

/-! ## Theorems -/

/-- The downward-angle relief has a cliff at 750 mm: 749 mm needs 5º, 750 mm needs 15º. -/
theorem minDown_cliff : minDownAngle 749 = 5 ∧ minDownAngle 750 = 15 := by decide

/-- Every height band of this batch straddles 750 mm, so both branches of the vertical-angle rule are live. -/
theorem all_bands_straddle_750 :
    [frontPosBand205, rearPosBand213, rearFogBand229, sideReflBand249, rearReflBand255, dippedBand271,
     stopBand288, frontPosBand296, rearPosBand304, rearFogBand320, sideReflBand340].all
      (fun b => b.lo < 750 && 750 ≤ b.hi) = true := by decide

/-- Cap. IV and Cap. V use the same bands for the same functions. -/
theorem bands_consistent_IV_V :
    frontPosBand205 = frontPosBand296 ∧ rearPosBand213 = rearPosBand304 ∧
    rearFogBand229 = rearFogBand320 ∧ sideReflBand249 = sideReflBand340 := by decide

/-- The indicator–dipped gap table is antitone in intensity: a brighter indicator never needs a larger gap. -/
theorem indicatorGap_antitone (a b : Nat) (h : a ≤ b) (ga gb : Nat)
    (ha : indicatorGapMin a = some ga) (hb : indicatorGapMin b = some gb) : gb ≤ ga := by
  unfold indicatorGapMin at ha hb
  repeat' split at ha
  all_goals repeat' split at hb
  all_goals (simp only [Option.some.injEq, reduceCtorEq] at ha hb <;> omega)

/-- Below 90 cd art. 279 n.º 1 gives no distance, so such an indicator can never satisfy the location rule. -/
theorem indicator_below_90cd_never_ok (o s cd g r : Nat) (sc b : Bool) (h : cd < 90) :
    indicator279Ok o s cd g r sc b = false := by
  have : indicatorGapMin cd = none := by
    unfold indicatorGapMin
    have h1 : ¬ 400 ≤ cd := by omega
    have h2 : ¬ 250 ≤ cd := by omega
    have h3 : ¬ 175 ≤ cd := by omega
    have h4 : ¬ 90 ≤ cd := by omega
    simp [h1, h2, h3, h4]
  simp [indicator279Ok, this]

/-- The AC low-regime band (n.º 5) strictly contains the DC / high-regime band (n.º 3-4). -/
theorem ac_low_band_contains_high (f : Nat) :
    flashFreqOk .ac 60 true false f = true → flashFreqOk .ac 30 true false f = true := by
  simp [flashFreqOk]; omega

theorem ac_low_band_strictly_wider :
    flashFreqOk .ac 30 true false 50 = true ∧ flashFreqOk .ac 60 true false 50 = false := by decide

/-- At exactly 50 % engine speed the two readings of art. 285 n.º 4-5 part exactly for 45–59 flashes/min. -/
theorem ac_50pct_readings_differ (f : Nat) :
    flashFreqOk .ac 50 true false f ≠ flashFreqOkAlt 50 true f ↔ 45 ≤ f ∧ f < 60 := by
  simp only [flashFreqOk, flashFreqOkAlt]
  by_cases h1 : 45 ≤ f <;> by_cases h2 : 60 ≤ f <;> by_cases h3 : f ≤ 120 <;> simp [h1, h2, h3] <;> omega

/-- Away from 50 % the two readings agree. -/
theorem ac_readings_agree_off_50 (r f : Nat) (b : Bool) (h : r ≠ 50) :
    flashFreqOk .ac r b false f = flashFreqOkAlt r b f := by
  simp only [flashFreqOk, flashFreqOkAlt]
  have h0 : decide (50 ≤ r) = decide (50 < r) := by
    by_cases h1 : 50 < r
    · simp [h1, Nat.le_of_lt h1]
    · have : ¬ 50 ≤ r := by omega
      simp [h1, this]
  have h0' : decide (r < 50) = decide (r ≤ 50) := by
    by_cases h1 : r < 50
    · simp [h1, Nat.le_of_lt h1]
    · have : ¬ r ≤ 50 := by omega
      simp [h1, this]
  simp only [h0, h0', Bool.false_eq_true, if_false]

/-- Art. 262 / 271 n.º 1 b) read cumulatively ("centre in the median plane" AND "centres symmetric") forces the
two lamps' lateral offsets to coincide, so it is unsatisfiable for two distinct side-by-side lamps. -/
theorem incorporated_cumulative_unsatisfiable (xMain xDip : Int)
    (hMedian : xMain = 0) (hSym : xDip = -xMain) : xMain = xDip := by omega

/-- The aim window of art. 273 n.º 2 is non-empty and excludes horizontal aim. -/
theorem aim_window : dippedAimOk false (-10) = true ∧ dippedAimOk false 0 = false := by decide

end Law.Acts.DL_132_2002.P033
