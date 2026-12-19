import Law.Common

/-!
# Decreto 513/1970 (Regulamento de Segurança de Elevadores Eléctricos), batch 014

## Articles formalized (all in `[anexo]`)
* 58 (suspension cable diameter ≥ 8 mm), 59 (sheave/drum to cable diameter ratio ≥ 40),
  60 (safety factors 12 / 16 / 8 for cables, 6 for chains; `γ = Frk·n / P`; counterweight load on drum lifts),
  61 (traction: no lifting on buffers, slip ≤ 2 cm in the two test cases, 125 % load),
  63 (tension equalisers; electric slack device for two cables / chains; goods-lift exemption ≥ 0,60 m / ≤ 100 kg),
  65 (lift safety gear: progressive above 1 m/s, ≤ 2,5 g; counterweight gear rules at 1 and 1,50 m/s),
  66 (goods-lift safety gear: progressive and governor-operated above 1,50 m/s),
  67 (overspeed governor: the 0,60 m/s ceiling below 0,40 m/s, the counterweight trip window of + 0..20 %,
  rope ≥ 6 mm with safety factor 5, sealing),
  71 (guide deflection ≤ 0,5 cm), 72 (buffers: types by speed, stroke 0,10 V² / 0,05 V², spring load 2-3 ×,
  hydraulic buffer duties), 76 (counterweight clearances, rigid and rope guides), 77 (doorless cabins:
  ≤ 2 cm, transom 7-12 cm below 2,50 m), 80 (clearance ≥ 4 cm), 81 (brake duties, 125 % test load),
  83 (speed ≤ nominal + 5 %), 97 (notices; characters ≥ 2 cm), 106 (trapdoor lifts: 1500 kgf/m², 17 cm,
  0,25 m/s, opening / closing sequence), 107 (construction lifts: exemption conditions, fence 1,80 m / 0,70 m),
  109 (rope replacement: > 10 % broken wires in one lay length, concentrated breaks, corrosion),
  111 (existing 1936 lifts: provisions that apply, enclosure options, dispensation).

## Modelling choices and readings
* All quantities are natural numbers in fixed units: lengths in mm, speeds in mm/s, masses in kg,
  decelerations in milli-g, loads / forces in any one consistent unit. Ratios are cross-multiplied
  (e.g. `γ ≥ k` is `Frk·n ≥ k·P`), so no rounding is introduced.
* Engineering facts that the text states as duties ("protegido contra o accionamento abusivo", "selados",
  "suficientemente pequeno", "sem deformação permanente") are `Bool` inputs of compliance records.
* Art. 60 n.º 1 only fixes factors for passenger lifts with two or with three or more cables. A lift with one
  cable is not reachable: art. 57 n.º 1 (read from the DB, defined locally) requires at least two cables
  (`passenger_factor_total`). Going from two to three cables halves the required per-cable strength
  (`third_cable_halves_per_cable_strength`), a policy choice, not a finding.
* Art. 63 n.º 2 exempts the goods lift from the whole of n.º 1 (equalisers and slack device). Its 100 kg
  threshold matches art. 57 n.º 2; noted only.
* Art. 67 n.º 1: the decisive table is "(ver documento original)". The table is a parameter `tableTrip`; the
  rule encoded is "within the table, or, for nominal speed < 0,40 m/s, above it but ≤ 0,60 m/s".
* Art. 72 n.º 5: with V in mm/s the minimum strokes in mm are `V²/10000` (spring) and `V²/20000` (hydraulic),
  kept cross-multiplied. At the 1,50 m/s cut-over a spring buffer needs 225 mm (`spring_stroke_at_cutover`).
* Art. 76 n.º 2: with rope guides the cabin clearance must be both `> shaft clearance` and
  `≥ 7 cm + 2/1000 L`. The second bound alone does not imply the first (`rope_cabin_floor_not_enough`), so
  both are kept.
* Art. 97 n.º 2 refers to lifts "nas condições dos n.os 3 e 4 do artigo 42.º"; that condition is a `Bool` input.
* Art. 109: "superior a 10 por cento" is strict (`10·broken > total`).
* Art. 111 n.º 2 c) "Painéis de rede metálica ou de material idêntico ao instalado anteriormente": if "idêntico
  ao instalado anteriormente" qualifies only "material", any metal mesh qualifies under c) and the 3 mm /
  75 mm limits of b) never bind (`mesh_limits_dead_under_broad_reading`). Under the narrow reading c) is a
  grandfathering of the existing material. The ambiguity is noted; not claimed as a finding.

## Findings
None.

## Left out
* Art. 60 comentário (definition of characteristic breaking force), art. 111 comentários: explanatory.
* Art. 106 n.º 1 and art. 107 n.º 1 (disapplication of other articles) are encoded only as the list of
  disapplied provisions; art. 107 n.º 3 and art. 111 n.º 3 (government discretion) are `Bool` inputs.
-/

namespace Law.Acts.Decreto_513_1970.P014

/-! ## Arts. 57-60: suspension cables -/

/-- Source: Decreto 513/1970 [anexo] art. 58 (vigor 1900-01-01). Suspension cable diameter (mm) not below 8 mm. -/
def cableDiameterOk (dMm : Nat) : Bool := 8 ≤ dMm

/-- Source: Decreto 513/1970 [anexo] art. 59 (vigor 1900-01-01). Sheave / drum diameter over nominal cable diameter ≥ 40. -/
def sheaveRatioOk (sheaveMm cableMm : Nat) : Bool := 40 * cableMm ≤ sheaveMm

/-- Arts. 58 and 59 together force a sheave or drum of at least 320 mm. -/
theorem sheave_at_least_320 (D d : Nat) (h1 : cableDiameterOk d = true) (h2 : sheaveRatioOk D d = true) :
    320 ≤ D := by
  simp [cableDiameterOk, sheaveRatioOk] at h1 h2; omega

/-- Kind of installation (ascensor = passenger lift, monta-cargas = goods lift). -/
inductive LiftKind | ascensor | montaCargas
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 57 n.º 1 (vigor 1900-01-01). Passenger lifts use at least two suspension cables (cabin, and counterweight on drum lifts). -/
def minCablesAscensor : Nat := 2

/-- Source: Decreto 513/1970 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Minimum safety factor of suspension cables by kind and number of cables (`none` = case not covered). -/
def minCableFactor : LiftKind → Nat → Option Nat
  | .montaCargas, _ => some 8
  | .ascensor, n => if 3 ≤ n then some 12 else if n = 2 then some 16 else none

/-- Source: Decreto 513/1970 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Minimum safety factor of suspension chains. -/
def minChainFactor : Nat := 6

/-- Source: Decreto 513/1970 [anexo] art. 60 n.º 3 (vigor 1900-01-01). `γ = Frk·n / P ≥ k`, cross-multiplied: characteristic breaking force `frk` per section, `n` sections, maximum static suspended load `p`. -/
def factorAtLeast (frk n p k : Nat) : Bool := k * p ≤ frk * n

/-- Source: Decreto 513/1970 [anexo] art. 60 n.º 3 (vigor 1900-01-01). Load `P`: nominal load + cabin + cables / chains + other elements. -/
def suspendedLoad (nominal cabin ropes others : Nat) : Nat := nominal + cabin + ropes + others

/-- Source: Decreto 513/1970 [anexo] art. 60 n.º 4 (vigor 1900-01-01). Drum lifts with counterweight: load for the counterweight cables = counterweight + those cables + other elements. -/
def counterweightLoad (counterweight ropes others : Nat) : Nat := counterweight + ropes + others

/-- Source: Decreto 513/1970 [anexo] art. 60 n.ºs 1 e 3 (vigor 1900-01-01). Cable compliance; an uncovered case is not compliant. -/
def cablesComply (kind : LiftKind) (nCables frk p : Nat) : Bool :=
  match minCableFactor kind nCables with
  | some k => factorAtLeast frk nCables p k
  | none => false

/-- Source: Decreto 513/1970 [anexo] art. 60 n.ºs 2 e 3 (vigor 1900-01-01). Chain compliance. -/
def chainsComply (nChains frk p : Nat) : Bool := factorAtLeast frk nChains p minChainFactor

/-- With the art. 57 minimum, art. 60 n.º 1 fixes a factor for every passenger lift. -/
theorem passenger_factor_total (n : Nat) (h : minCablesAscensor ≤ n) :
    (minCableFactor .ascensor n).isSome = true := by
  simp [minCablesAscensor] at h
  unfold minCableFactor
  by_cases h3 : 3 ≤ n
  · simp [h3]
  · have : n = 2 := by omega
    simp [this]

/-- The only gap of art. 60 n.º 1 is the one-cable (or zero-cable) passenger lift, excluded by art. 57. -/
theorem passenger_factor_gap (n : Nat) :
    minCableFactor .ascensor n = none ↔ n < minCablesAscensor := by
  unfold minCableFactor minCablesAscensor
  by_cases h3 : 3 ≤ n
  · simp [h3]; omega
  · by_cases h2 : n = 2
    · simp [h2]
    · simp [h3, h2]; omega

/-- Per-cable strength `4P` suffices with three cables, while two cables need `8P` each. -/
theorem third_cable_halves_per_cable_strength (p : Nat) :
    cablesComply .ascensor 3 (4 * p) p = true ∧ cablesComply .ascensor 2 (8 * p) p = true ∧
    (0 < p → cablesComply .ascensor 2 (8 * p - 1) p = false) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [cablesComply, minCableFactor, factorAtLeast]; omega
  · simp [cablesComply, minCableFactor, factorAtLeast]; omega
  · intro hp; simp [cablesComply, minCableFactor, factorAtLeast]; omega

/-- Compliance is antitone in the load: a heavier load never makes cables compliant. -/
theorem cables_antitone_load (kind : LiftKind) (n frk p q : Nat) (hpq : p ≤ q)
    (h : cablesComply kind n frk q = true) : cablesComply kind n frk p = true := by
  unfold cablesComply at *
  split at h
  · rename_i k hk
    simp [hk, factorAtLeast] at *
    exact Nat.le_trans (Nat.mul_le_mul_left k hpq) h
  · simp at h

/-! ## Art. 61: traction -/

/-- Source: Decreto 513/1970 [anexo] art. 61 n.º 3 a) (vigor 1900-01-01). Test load: nominal load plus 25 % (kept ×100). -/
def overloadTestX100 (nominal : Nat) : Nat := 125 * nominal

/-- Source: Decreto 513/1970 [anexo] art. 61 (vigor 1900-01-01). Traction compliance of a traction-sheave lift: no lifting while the other side rests on the buffers (n.ºs 1-2), slip ≤ 2 cm in the two stop tests (n.º 3). -/
structure TractionTest where
  cabinLiftedWithCwtOnBuffers : Bool
  cwtLiftedWithCabinOnBuffers : Bool
  slipDownOverloadMm : Nat   -- n.º 3 a): stop going down with nominal + 25 %
  slipUpEmptyMm : Nat        -- n.º 3 b): stop going up, empty

/-- Source: Decreto 513/1970 [anexo] art. 61 n.ºs 1-3 (vigor 1900-01-01). All traction duties met. -/
def tractionOk (t : TractionTest) : Bool :=
  !t.cabinLiftedWithCwtOnBuffers && !t.cwtLiftedWithCabinOnBuffers &&
  t.slipDownOverloadMm ≤ 20 && t.slipUpEmptyMm ≤ 20

/-! ## Art. 63: load sharing -/

/-- Source: Decreto 513/1970 [anexo] art. 63 n.º 2 (vigor 1980-11-12). Goods-lift exemption: landing sill ≥ 0,60 m above floor and cabin + nominal load ≤ 100 kg. -/
def loadSharingExempt (kind : LiftKind) (sillMm cabinKg nominalKg : Nat) : Bool :=
  kind == .montaCargas && 600 ≤ sillMm && cabinKg + nominalKg ≤ 100

/-- Source: Decreto 513/1970 [anexo] art. 63 n.º 1 (vigor 1980-11-12). Duties: (equalising devices, electric stop device for unequal stretch / slack); the electric device only with exactly two cables or chains. -/
def loadSharingDuties (kind : LiftKind) (nMembers sillMm cabinKg nominalKg : Nat) : Bool × Bool :=
  if loadSharingExempt kind sillMm cabinKg nominalKg then (false, false)
  else (true, nMembers == 2)

/-- Source: Decreto 513/1970 [anexo] art. 63 (vigor 1980-11-12). Compliance with the load-sharing duties. -/
def loadSharingOk (kind : LiftKind) (nMembers sillMm cabinKg nominalKg : Nat)
    (hasEqualisers hasSlackDevice : Bool) : Bool :=
  let d := loadSharingDuties kind nMembers sillMm cabinKg nominalKg
  (!d.1 || hasEqualisers) && (!d.2 || hasSlackDevice)

/-- A passenger lift is never exempt under art. 63 n.º 2. -/
theorem ascensor_never_exempt (s c n : Nat) : loadSharingExempt .ascensor s c n = false := by
  simp [loadSharingExempt]

/-! ## Arts. 65-67: safety gear and overspeed governor -/

/-- Source: Decreto 513/1970 [anexo] art. 65 n.ºs 1-2 (vigor 1900-01-01). Cabin safety gear of a passenger lift (speeds mm/s, deceleration milli-g with 100 kg in the cabin). -/
structure CabinGear where
  governorOperated : Bool
  stopsDescendingWithNominal : Bool
  progressive : Bool          -- "acção não instantânea"
  decelMilliG : Nat
  protectedFromTampering : Bool

/-- Source: Decreto 513/1970 [anexo] art. 65 n.ºs 1, 2 e 4 (vigor 1900-01-01). Above 1 m/s: progressive and ≤ 2,5 g. -/
def cabinGearOk (vNom : Nat) (g : CabinGear) : Bool :=
  g.governorOperated && g.stopsDescendingWithNominal && g.protectedFromTampering &&
  (vNom ≤ 1000 || (g.progressive && g.decelMilliG ≤ 2500))

/-- Counterweight safety gear (passenger or goods lift). -/
structure CwtGear where
  stopsDescending : Bool
  progressive : Bool
  governorOperated : Bool
  protectedFromTampering : Bool

/-- Source: Decreto 513/1970 [anexo] art. 65 n.ºs 3 e 4 (vigor 1900-01-01). Counterweight gear of a passenger lift: progressive above 1 m/s, governor-operated above 1,50 m/s. -/
def ascensorCwtGearOk (vNom : Nat) (g : CwtGear) : Bool :=
  g.stopsDescending && g.protectedFromTampering &&
  (vNom ≤ 1000 || g.progressive) && (vNom ≤ 1500 || g.governorOperated)

/-- Source: Decreto 513/1970 [anexo] art. 66 (vigor 1900-01-01). Goods-lift gear (cabin loaded with nominal load, or counterweight): progressive and governor-operated above 1,50 m/s. -/
def montaCargasGearOk (vNom : Nat) (g : CwtGear) : Bool :=
  g.stopsDescending && g.protectedFromTampering &&
  (vNom ≤ 1500 || (g.progressive && g.governorOperated))

/-- Between 1 and 1,50 m/s a passenger-lift counterweight gear must be progressive, a goods-lift one need not. -/
theorem cwt_gear_band_differs :
    let g : CwtGear := ⟨true, false, false, true⟩
    ascensorCwtGearOk 1200 g = false ∧ montaCargasGearOk 1200 g = true := by decide

/-- Source: Decreto 513/1970 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Cabin governor trip speed: within the (missing) table `tableTrip`, or, for nominal speed < 0,40 m/s, above it but ≤ 0,60 m/s. -/
def cabinTripOk (tableTrip : Nat → Nat) (vNom trip : Nat) : Bool :=
  trip ≤ tableTrip vNom || (vNom < 400 && trip ≤ 600)

/-- Source: Decreto 513/1970 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Counterweight governor trip: above the cabin's maximum trip speed, by at most 20 %. -/
def cwtTripOk (cabinMaxTrip cwtTrip : Nat) : Bool :=
  cabinMaxTrip < cwtTrip && 100 * cwtTrip ≤ 120 * cabinMaxTrip

/-- Source: Decreto 513/1970 [anexo] art. 67 n.ºs 3-5 (vigor 1900-01-01). Governor rope ≥ 6 mm with safety factor ≥ 5 on its maximum force; flexible, rust-protected, short trip delay, sealed (inputs). -/
def governorRopeOk (dMm frk maxForce : Nat) (flexibleProtected shortDelay sealed : Bool) : Bool :=
  6 ≤ dMm && factorAtLeast frk 1 maxForce 5 && flexibleProtected && shortDelay && sealed

/-- The relaxation of art. 67 n.º 1 never permits more than 0,60 m/s beyond the table. -/
theorem slow_trip_cap (t : Nat → Nat) (v trip : Nat) (h : cabinTripOk t v trip = true)
    (hx : t v < trip) : v < 400 ∧ trip ≤ 600 := by
  simp [cabinTripOk] at h; omega

/-- The art. 67 n.º 2 window is non-empty for every cabin trip speed of at least 5 mm/s (integer units). -/
theorem cwt_window_nonempty (c : Nat) (hc : 5 ≤ c) : cwtTripOk c (c + 1) = true := by
  simp [cwtTripOk]; omega

/-! ## Arts. 71-72: guides and buffers -/

/-- Source: Decreto 513/1970 [anexo] art. 71 (vigor 1900-01-01). Computed guide deflection (half nominal load, offset a quarter axis) ≤ 0,5 cm. -/
def guideDeflectionOk (deflMm10 : Nat) : Bool := deflMm10 ≤ 50   -- tenths of mm

/-- Buffer damper type. -/
inductive Damper | spring | hydraulic
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 72 n.º 3 (vigor 1970-11-30). Passenger lifts: spring or hydraulic up to 1,50 m/s, hydraulic above. -/
def damperAllowed (vNom : Nat) : Damper → Bool
  | .spring => vNom ≤ 1500
  | .hydraulic => true

/-- Source: Decreto 513/1970 [anexo] art. 72 n.º 5 (vigor 1970-11-30). Minimum stroke `0,10 V²` (spring) or `0,05 V²` (hydraulic) m, V in m/s; with V in mm/s and stroke in mm: `stroke·10000 ≥ V²` resp. `stroke·20000 ≥ V²`. -/
def strokeOk (vNom strokeMm : Nat) : Damper → Bool
  | .spring => vNom * vNom ≤ 10000 * strokeMm
  | .hydraulic => vNom * vNom ≤ 20000 * strokeMm

/-- Source: Decreto 513/1970 [anexo] art. 72 n.º 6 (vigor 1970-11-30). Spring buffer: smallest static load fully compressing it between 2 and 3 times the loaded-cabin (or counterweight) weight. -/
def springLoadOk (fullCompressLoad weight : Nat) : Bool :=
  2 * weight ≤ fullCompressLoad && fullCompressLoad ≤ 3 * weight

/-- Source: Decreto 513/1970 [anexo] art. 72 n.º 7 (vigor 1970-11-30). Hydraulic buffer: ≤ 2,5 g with 100 kg, operation tied to plunger return, oil-level check. -/
def hydraulicDutiesOk (decelMilliG : Nat) (returnInterlock levelCheck : Bool) : Bool :=
  decelMilliG ≤ 2500 && returnInterlock && levelCheck

/-- Source: Decreto 513/1970 [anexo] art. 72 n.ºs 1-2 (vigor 1970-11-30). Buffers at the pit always; also at the top for drum or chain lifts. -/
def topBuffersRequired (drumOrChain : Bool) : Bool := drumOrChain

/-- Source: Decreto 513/1970 [anexo] art. 72 n.ºs 3, 5-7 (vigor 1970-11-30). A passenger-lift buffer complies. -/
def ascensorBufferOk (vNom strokeMm : Nat) (d : Damper) (fullCompressLoad weight decelMilliG : Nat)
    (returnInterlock levelCheck : Bool) : Bool :=
  damperAllowed vNom d && strokeOk vNom strokeMm d &&
  (match d with
   | .spring => springLoadOk fullCompressLoad weight
   | .hydraulic => hydraulicDutiesOk decelMilliG returnInterlock levelCheck)

/-- At the 1,50 m/s cut-over a spring buffer needs a stroke of 225 mm, a hydraulic one 112,5 mm (113 in whole mm). -/
theorem spring_stroke_at_cutover :
    strokeOk 1500 225 .spring = true ∧ strokeOk 1500 224 .spring = false ∧
    strokeOk 1500 113 .hydraulic = true ∧ strokeOk 1500 112 .hydraulic = false := by decide

/-- A spring stroke always also satisfies the hydraulic minimum. -/
theorem spring_stroke_suffices_hydraulic (v s : Nat) (h : strokeOk v s .spring = true) :
    strokeOk v s .hydraulic = true := by
  simp [strokeOk] at *; omega

/-! ## Arts. 76, 77, 80: clearances (mm) -/

/-- Guide type of the counterweight. -/
inductive CwtGuides | rigid | rope
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 76 n.ºs 1-2 (vigor 1900-01-01). Counterweight clearances to the shaft and to the cabin; `L` = distance between rigid fixings of rope guides (art. 15 partitions count as shaft walls, n.º 3). -/
def cwtClearanceOk (g : CwtGuides) (toShaft toCabin L : Nat) : Bool :=
  match g with
  | .rigid => 40 ≤ toShaft && 50 ≤ toCabin
  | .rope => 50000 + 2 * L ≤ 1000 * toShaft && toShaft < toCabin && 70000 + 2 * L ≤ 1000 * toCabin

/-- The 7 cm + 2/1000 L floor alone does not secure "superior à folga entre o contrapeso e a caixa". -/
theorem rope_cabin_floor_not_enough :
    70000 + 2 * 0 ≤ 1000 * 70 ∧ cwtClearanceOk .rope 80 70 0 = false := by decide

/-- Source: Decreto 513/1970 [anexo] art. 77 (vigor 1900-01-01). Doorless cabin: sill / uprights ≤ 2 cm from the facing wall; transom 7-12 cm if the clear access height is < 2,50 m. -/
def doorlessClearanceOk (sillGap accessHeight transomGap : Nat) : Bool :=
  sillGap ≤ 20 && (2500 ≤ accessHeight || (70 ≤ transomGap && transomGap ≤ 120))

/-- Source: Decreto 513/1970 [anexo] art. 80 (vigor 1900-01-01). Cabin to walls without accesses, and to art. 15 partitions: ≥ 4 cm. -/
def sideClearanceOk (gap : Nat) : Bool := 40 ≤ gap

/-! ## Arts. 81, 83: brake and speed -/

/-- Source: Decreto 513/1970 [anexo] art. 81 (vigor 1900-01-01). Brake duties. -/
structure Brake where
  autoMechanicalOnPowerLoss : Bool   -- n.º 1
  actsOnWormOrSheaveShaft : Bool     -- n.º 2
  stopsDescending125AtNominal : Bool -- n.º 3
  releasedByPermanentCurrent : Bool  -- n.º 4
  appliesOnCircuitCut : Bool         -- n.º 4
  notFedByTractionMotor : Bool       -- n.º 4, relevant only if the motor can generate
  manualApply : Bool                 -- n.º 5
  manualReleaseHoldToRun : Bool      -- n.º 5

/-- Source: Decreto 513/1970 [anexo] art. 81 n.ºs 1-5 (vigor 1900-01-01). Brake compliance; the generator clause only binds if the traction motor can work as a generator. -/
def brakeOk (motorCanGenerate : Bool) (b : Brake) : Bool :=
  b.autoMechanicalOnPowerLoss && b.actsOnWormOrSheaveShaft && b.stopsDescending125AtNominal &&
  b.releasedByPermanentCurrent && b.appliesOnCircuitCut &&
  (!motorCanGenerate || b.notFedByTractionMotor) && b.manualApply && b.manualReleaseHoldToRun

/-- Source: Decreto 513/1970 [anexo] art. 83 (vigor 1900-01-01). Speed with half nominal load, mid-travel, outside acceleration: ≤ nominal + 5 %. -/
def speedOk (vNom vMeasured : Nat) : Bool := 100 * vMeasured ≤ 105 * vNom

/-! ## Art. 97: notices -/

/-- Source: Decreto 513/1970 [anexo] art. 97 (vigor 1900-01-01). Notices in a passenger-lift cabin. -/
structure Notices where
  capacityPersonsAndKg : Bool
  maintainerNameAddressPhone : Bool
  charHeightMm : Nat
  childrenUnder10Notice : Bool
  keepAwayFromAccess : Bool

/-- Source: Decreto 513/1970 [anexo] art. 97 n.ºs 1-4 (vigor 1900-01-01). Bed lifts and lifts under art. 42 n.ºs 3-4 need ≥ 2 cm characters; doorless cabins need the keep-away instruction. -/
def noticesOk (bedLiftOrArt42 doorless : Bool) (n : Notices) : Bool :=
  n.capacityPersonsAndKg && n.maintainerNameAddressPhone &&
  (!bedLiftOrArt42 || 20 ≤ n.charHeightMm) && n.childrenUnder10Notice &&
  (!doorless || n.keepAwayFromAccess)

/-- Source: Decreto 513/1970 [anexo] art. 97 n.º 3 (vigor 1900-01-01). Age below which unaccompanied children should not use the lift. -/
def childNoticeAge : Nat := 10

/-! ## Art. 106: trapdoor lifts -/

/-- Source: Decreto 513/1970 [anexo] art. 106 n.º 1 (vigor 1970-11-30). Provisions disapplied: n.ºs 1 and 2 of arts. 16 and 17 (article, number). -/
def trapdoorDisapplied : List (Nat × Nat) := [(16, 1), (16, 2), (17, 1), (17, 2)]

/-- Source: Decreto 513/1970 [anexo] art. 106 n.ºs 2-7 (vigor 1970-11-30). Trapdoor lift design record. -/
structure Trapdoor where
  flushAndClosed : Bool
  ratedLoadKgfM2 : Nat
  opensOnlyAfterSillPassesUnlockZone : Bool
  closesBeforeSillReachesUnlockZone : Bool
  stopDeviceRoofMm : Nat           -- roof height above floor when the not-closed device stops the cabin
  holdToRunAtTopLanding : Bool
  trapdoorPhaseSpeed : Nat         -- mm/s
  controlsSeeTrapdoor : Bool

/-- Source: Decreto 513/1970 [anexo] art. 106 n.ºs 2-7 (vigor 1970-11-30). Load ≥ 1500 kgf/m², stop with roof ≤ 17 cm above floor, ≤ 0,25 m/s on hold-to-run while the trapdoor is not closed. -/
def trapdoorOk (t : Trapdoor) : Bool :=
  t.flushAndClosed && 1500 ≤ t.ratedLoadKgfM2 && t.opensOnlyAfterSillPassesUnlockZone &&
  t.closesBeforeSillReachesUnlockZone && t.stopDeviceRoofMm ≤ 170 && t.holdToRunAtTopLanding &&
  t.trapdoorPhaseSpeed ≤ 250 && t.controlsSeeTrapdoor

/-! ## Art. 107: construction lifts -/

/-- Source: Decreto 513/1970 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Arts. 9 and 13 are dispensed if: attendant operation, shaft fenced ≥ 1,80 m high extending ≥ 0,70 m beyond the areas, material guards, cabin doors. -/
def constructionExempt (attendant : Bool) (fenceHeightMm fenceLateralMm : Nat) (guards cabinDoors : Bool) : Bool :=
  attendant && 1800 ≤ fenceHeightMm && 700 ≤ fenceLateralMm && guards && cabinDoors

/-- Source: Decreto 513/1970 [anexo] art. 107 n.ºs 1-3 (vigor 1900-01-01). Whether provision (art, n.º) applies to a construction lift: art. 4 n.º 2 never; arts. 9 and 13 unless exempt; otherwise unless the inspectorate authorised a simplification (input). -/
def appliesToConstructionLift (art n : Nat) (exempt simplified : Bool) : Bool :=
  if art = 4 ∧ n = 2 then false
  else if art = 9 ∨ art = 13 then !exempt && !simplified
  else !simplified

/-! ## Art. 109: rope replacement -/

/-- Source: Decreto 513/1970 [anexo] art. 109 (vigor 1900-01-01). Immediate replacement when broken wires in one lay length exceed 10 % of all wires, or concentrated breaks, or marked corrosion. -/
def mustReplaceRope (brokenInLay totalWires : Nat) (concentrated corroded : Bool) : Bool :=
  totalWires < 10 * brokenInLay || concentrated || corroded

/-- Exactly 10 % broken does not by itself trigger replacement. -/
theorem ten_percent_not_enough (t : Nat) : mustReplaceRope t (10 * t) false false = false := by
  simp [mustReplaceRope]

/-! ## Art. 111: existing lifts -/

/-- Chapters of the regulation applied to lifts under the 1936 regulation. -/
inductive Topic | doorLocking | noticesInstructions | maintenance | other
  deriving DecidableEq, Repr

/-- Source: Decreto 513/1970 [anexo] art. 111 n.º 1 (vigor 1980-11-12). Provisions applicable to lifts lawfully installed under Decreto 26591: door locking and its check, notices, maintenance. -/
def appliesToExisting : Topic → Bool
  | .doorLocking | .noticesInstructions | .maintenance => true
  | .other => false

/-- Enclosure processes of art. 111 n.º 2. -/
inductive Enclosure
  | walls (meetsArts9and13 : Bool)
  | mesh (wireMm10 meshXmm meshYmm : Nat)   -- wire in tenths of mm
  | panelsAsBefore (metalMesh identicalToPrevious : Bool)

/-- Source: Decreto 513/1970 [anexo] art. 111 n.º 2 a)-c) (vigor 1980-11-12). Process valid; `broad` reads c) as "any metal mesh, or material identical to the previous". -/
def enclosureOk (broad : Bool) : Enclosure → Bool
  | .walls ok => ok
  | .mesh w x y => 30 ≤ w && x ≤ 75 && y ≤ 75
  | .panelsAsBefore metal ident => if broad then metal || ident else ident

/-- Source: Decreto 513/1970 [anexo] art. 111 n.ºs 2-3 (vigor 1980-11-12). An existing open-shaft lift complies if fully enclosed by a valid process or dispensed by the inspectorate. -/
def existingShaftOk (broad openShaft fullHeight dispensed : Bool) (e : Enclosure) : Bool :=
  !openShaft || dispensed || (fullHeight && enclosureOk broad e)

/-- Under the broad reading of c), any metal mesh is valid, so the limits of b) never bind. -/
theorem mesh_limits_dead_under_broad_reading (w x y : Nat) :
    enclosureOk true (.panelsAsBefore true false) = true ∧
    (enclosureOk true (.mesh w x y) = true → enclosureOk true (.panelsAsBefore true false) = true) := by
  simp [enclosureOk]

/-- Under the narrow reading a non-identical thin mesh is rejected. -/
theorem narrow_reading_rejects_thin_mesh :
    enclosureOk false (.panelsAsBefore true false) = false ∧ enclosureOk false (.mesh 20 75 75) = false := by
  decide

end Law.Acts.Decreto_513_1970.P014
