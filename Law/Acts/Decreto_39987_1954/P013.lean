import Law.Common

/-!
# Decreto 39987/1954 (Regulamento do Código da Estrada, 1954): signs, parking, vehicle construction (batch 013)

## Articles formalized
* 1: placement of graphic signs (lateral distance, height) and the fines for disobeying signals (50$; pedestrians
  2$50, raised to 25$ when condemned in court).
* 4: danger signs: triangle side ≥ 60 cm, border = 1/15 of the side, placement 150–250 m before the danger
  (with the two exempt signs and the "condições locais" escape), lighting of level-crossing signs.
* 5: regulation signs: circle diameter ≥ 40 cm, colour scheme by sign (border 1/6, bar 1/5), and the weight
  limits of signs 12.º, 15.º, 16.º counted on vehicle + load + passengers.
* 7: information signs: squares ≥ 40 cm (a–c), rectangles with the shorter side horizontal and an inscribed
  square ≥ 30 cm (d–g).
* 12: the 24-hour parking period running 02:00 to 02:00 with a single fee per period; private car parks
  (authorization conditions, cancellation on contravention).
* 14: seating capacity (front bench, rear bench, mobile seats; heavy passenger vehicles by weight per place
  80/70/40 kg; motorcycles by 120 cm³; goods-vehicle cabins), gross weight capped by the legal limits, payload of
  converted cars at 80 kg per place.
* 16: exhaust noise ≤ 95 fons, exhaust clearances, fuel rule, replacement-engine fiche, fines.
* 17: mounting heights and distances of lights, reflectors, brake lights and direction indicators, headlight aim
  (cut-off ≤ 2/3 of lamp height at 10 m), fines 200$ / 100$.
* 19: wheelbase definition for three- and four-axle layouts; front-axle load ≥ 20 % / 15 % of gross weight.
* 20: bodies: approval requirement, centre of gravity, rear overhang 50 % (60 % by authorization), body vs chassis
  rails, last-seat position, cargo bed of mixed vehicles, tailboards, interior heights, fines.
* 21: doors and windows: plastic ignition threshold, door and step dimensions, emergency exit, driver door, rear
  window, fines.
* 22: windscreen of heavy vehicles (height, view of road, pillar obstruction), fines.
* 23: driver seat distances in heavy vehicles, cabin requirement and its exceptions, cabin gap.
* 24: passenger seats: load resultant ahead of the rear axle, standing places, seat spacing (school transport
  reductions), motorcycle pillion fine.
* 25: aisle widths.
* 30: heavy public passenger vehicles: body width over the track, aisle heights, doors, fiscal seat plate, seat
  dimensions, bell code, first-aid box exemption, fines 500$ / 1.000$.

## Modelling choices and readings
* Lengths in cm (`Nat`), weights in kg, noise in fons, money in centavos of escudo (`Nat`; 2$50 = 250).
* Percentages of the wheelbase are checked by cross-multiplication (`100 * x ≤ 50 * wheelbase`), no rounding.
* Facts left to judgment ("casos excepcionais", "condições locais", "tráfego muito intenso", "dificuldades na
  utilização do travão", authorizations of the DGTT or the Minister) are `Bool` inputs.
* Art. 12 n.º 1: times are minutes counted from 00:00 of a reference day; the fee period index is
  `(t + 22·60) / (24·60)`, so each period starts at 02:00. A fee is due for every period touched.
* Art. 14 n.º 2 a) / n.º 5 a): "1 m ou 1,10 m ... conforme a alavanca ... estiver ou não situada na coluna do volante
  ou no painel fronteiro" is read as: lever on the column or the dashboard → the smaller distance.
* Art. 14 n.º 2 b): base capacity is `width / 40`; with armrests the bench may take 3 (≥ 115 cm) or 4 (≥ 155 cm).
* Art. 14 n.º 3: places by weight are capped at `(gross − tare) / weight per place`; the text says only "tendo em
  atenção o peso bruto", so this is the weight cap, not the full capacity decision (which also depends on the
  project and arts. 20, 23–25, 30).
* Art. 14 n.º 4 b): if the engine cannot start the loaded vehicle on a 9 % ramp the text gives no capacity; the
  function returns `none`.

## Notes (not findings)
* Art. 1 n.º 2: outside localities in a mountain region both the 2 m maximum (axis) and the 60 cm minimum
  (edge) apply; they are measured from different points of the sign, and we keep both as stated.
* Art. 1 n.º 3: the 50$ fine covers the graphic signs of arts. 4 and 5 only; information signs (art. 7) carry no
  fine in this batch. The stop signal of agents is punished "nos termos do n.º 4 do artigo 2.º do Código da
  Estrada", which is not restated here.
* Art. 5: the border width of the blue signs 23.º–25.º is not fixed (the 1/6 rule is stated for the white
  prohibition signs).
* Art. 14 n.º 2 b): the 3/4-place exception allows 38.3 cm / 38.7 cm per passenger, below the 40 cm base; this is
  a deliberate relaxation (`rear_bench_exception_effective`).
* Art. 14 n.º 5 a) is stricter for goods-vehicle cabins (110/130 cm) than n.º 2 a) for passenger cars
  (100/110 cm) (`cabin_front_bench_stricter`).
* Art. 20 n.º 4: the 55 % limit for the last seat back exceeds the 50 % ordinary body overhang, so for vehicles
  without the 60 % authorization the seat limit adds nothing beyond the body itself.
* Art. 21 n.º 6 / 30 n.º 2: the interurban single door (vão ≥ 1 m, free space ≥ 80 cm) is stricter than the
  general 80 cm door and 60 cm free space of art. 21 n.º 5 (`interurban_door_stricter`); art. 30 n.º 6 seats
  (42 × 43 cm) are stricter than art. 24 n.º 2 cushions (40 × 40 cm). No conflict.
* Art. 22 n.º 2 and several numbers of arts. 14, 17, 19, 23, 24 n.º 1–4, 25 carry no fine of their own.
* Art. 17 n.º 12 (glass diameter excluded from the measures except maximum heights) is a measuring convention,
  recorded in `measureIncludesGlass`.

## Findings
None.

## Left out
* Documentary requirements (catalogues, drawings at 1/10, tables of tyres), descriptive sign lists beyond the
  enumeration, colour words of art. 4 n.º 2 barriers, art. 30 n.º 10 box contents (encoded only as the duty to
  carry the box), art. 30 n.º 11 advertising locations (judgment).
-/

namespace Law.Acts.Decreto_39987_1954.P013

/-! ## Art. 1: placement of signs and fines -/

/-- Source: Decreto 39987/1954 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Lateral placement of a graphic sign:
outside localities the axis is at most 200 cm from the carriageway edge; inside localities or in mountain regions
the nearest edge of the sign is at least 60 cm from the carriageway limit; exceptional cases are exempt. -/
def lateralOk (insideLocality mountain exceptional : Bool) (axisDist edgeDist : Nat) : Bool :=
  exceptional ||
    ((insideLocality || axisDist ≤ 200) && (!(insideLocality || mountain) || 60 ≤ edgeDist))

/-- Source: Decreto 39987/1954 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Danger and regulation signs: on the
right-hand side, height above ground at most 220 cm and, outside localities, at least 60 cm. -/
def heightOk (insideLocality rightSide : Bool) (h : Nat) : Bool :=
  rightSide && h ≤ 220 && (insideLocality || 60 ≤ h)

/-- Kinds of signal disobeyed (art. 1 n.º 3). -/
inductive Disobeyed where
  | agentStop          -- stop signal by an agent, or the light signal of art. 3 n.º 2 a)
  | otherAgentOrLight  -- other indications of agents or the light signals of art. 3
  | graphicArt4or5     -- graphic signs of arts. 4 and 5
  | pedestrian         -- pedestrians disobeying signs addressed to them
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Fine in centavos: 50$ for drivers
(other than the agent-stop case, which is punished under the Código da Estrada, `none` here); pedestrians 2$50,
raised to 25$ when, not paying voluntarily, they are condemned in court. -/
def art1Fine : Disobeyed → (condemnedInCourt : Bool) → Option Nat
  | .agentStop, _ => none
  | .otherAgentOrLight, _ => some 5000
  | .graphicArt4or5, _ => some 5000
  | .pedestrian, c => some (if c then 2500 else 250)

/-- Going to court multiplies the pedestrian fine by ten. -/
theorem pedestrian_court_tenfold : art1Fine .pedestrian true = (art1Fine .pedestrian false).map (· * 10) := rfl

/-- In a mountain region outside localities both lateral constraints bind together. -/
theorem mountain_outside_both_bind (a e : Nat) :
    lateralOk false true false a e = true ↔ a ≤ 200 ∧ 60 ≤ e := by
  simp [lateralOk]

/-! ## Art. 4: danger signs -/

/-- Source: Decreto 39987/1954 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The danger signs a) to u). -/
inductive DangerSign where
  | pavimentoIrregular | curvasPerigosas | curvaDireita | curvaEsquerda | curvaDireitaContra
  | curvaEsquerdaContra | cruzamento | pnComGuarda | pnSemGuarda | descidaPerigosa | passagemEstreita
  | ponteMovel | trabalhos | escorregadio | travessiaPeoes | animais | criancas | cruzamentoSemPrioridade
  | perigosVarios | aproximacaoPrioridade
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 4 n.º 1 e n.º 3 (vigor 1900-01-01). Triangle side ≥ 60 cm, border
exactly 1/15 of the side (checked as `15 * border = side`). -/
def dangerGeometryOk (side border : Nat) : Bool := 60 ≤ side && 15 * border == side

/-- Source: Decreto 39987/1954 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Placement 150–250 m before the point
signalled, unless local conditions do not permit it; pedestrian-crossing and children signs are exempt. -/
def dangerDistanceOk (s : DangerSign) (localConditionsPrevent : Bool) (metres : Nat) : Bool :=
  s == .travessiaPeoes || s == .criancas || localConditionsPrevent || (150 ≤ metres && metres ≤ 250)

/-- Source: Decreto 39987/1954 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Level-crossing signs must be lit or
reflectorised where night traffic is very intense. -/
def mustBeLit (s : DangerSign) (intenseNightTraffic : Bool) : Bool :=
  (s == .pnComGuarda || s == .pnSemGuarda) && intenseNightTraffic

/-- Source: Decreto 39987/1954 [decreto] art. 4 n.º 1 u) (vigor 1900-01-01). Optional distance plate under the
"aproximação de estrada com prioridade" sign: 20 cm × 30 cm. -/
def priorityPlate : Nat × Nat := (20, 30)

/-- At the minimum side the border is 4 cm. -/
theorem min_danger_border : dangerGeometryOk 60 4 = true := rfl

/-- The 150–250 m window does not bind the children sign even at 10 m. -/
theorem children_sign_exempt : dangerDistanceOk .criancas false 10 = true := rfl

/-! ## Art. 5: regulation signs -/

/-- Regulation-sign groups relevant to colour (art. 5). -/
inductive RegSign where
  | prohibition (n : Nat)   -- n.º n.º of al. a), 1..25
  | obligation (n : Nat)    -- n.º of al. b), 1..4
  deriving DecidableEq, Repr

/-- Colour schemes of art. 5. -/
inductive RegScheme where
  | whiteRedBorder   -- white, red border = 1/6 of diameter, black symbols
  | redWhiteBar      -- red with a white horizontal bar = 1/5 of diameter
  | blueRedBorder    -- blue with red border, white letters
  | blueWhite        -- blue with white figures
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 5 (vigor 1900-01-01). Colour scheme of each regulation sign:
sign 2.º red with white bar; 23.º–25.º blue with red border; other prohibition signs white with red border;
obligation signs blue with white figures. -/
def regScheme : RegSign → RegScheme
  | .prohibition 2 => .redWhiteBar
  | .prohibition n => if 23 ≤ n ∧ n ≤ 25 then .blueRedBorder else .whiteRedBorder
  | .obligation _ => .blueWhite

/-- Source: Decreto 39987/1954 [decreto] art. 5 (vigor 1900-01-01). Geometry: diameter ≥ 40 cm; for the
white/red signs the border is 1/6 of the diameter, for sign 2.º the bar is 1/5. -/
def regGeometryOk (s : RegSign) (diameter border bar : Nat) : Bool :=
  40 ≤ diameter &&
    match regScheme s with
    | .whiteRedBorder => 6 * border == diameter
    | .redWhiteBar => 5 * bar == diameter
    | _ => true

/-- Source: Decreto 39987/1954 [decreto] art. 5 (vigor 1900-01-01). For signs 12.º, 15.º and 16.º the limit
includes the vehicle, its load and its passengers: entry is barred when the total exceeds the limit (kg). -/
def weightSignBars (tare load passengers limit : Nat) : Bool := tare + load + passengers > limit

/-- Passengers count: an empty-load vehicle can be barred by its passengers alone. -/
theorem passengers_count_toward_limit : weightSignBars 3400 0 200 3500 = true := rfl

/-! ## Art. 7: information signs -/

/-- Source: Decreto 39987/1954 [decreto] art. 7 (vigor 1900-01-01). Signs a)–c): square, side ≥ 40 cm. Signs
d)–g): rectangle with the shorter side horizontal and an inscribed square (side = shorter side) ≥ 30 cm. -/
def infoGeometryOk (squareKind : Bool) (width height : Nat) : Bool :=
  if squareKind then width == height && 40 ≤ width
  else width < height && 30 ≤ width

/-! ## Art. 12: parking -/

/-- Source: Decreto 39987/1954 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Index of the 24-hour parking period
(02:00 to 02:00) containing minute `t` counted from 00:00 of a reference day. -/
def parkingPeriod (t : Nat) : Nat := (t + 22 * 60) / (24 * 60)

/-- Source: Decreto 39987/1954 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Number of fees for parking from `a`
to `b` (one single fee per period, valid in every park of the locality). -/
def parkingFees (a b : Nat) : Nat := parkingPeriod b - parkingPeriod a + 1

/-- Source: Decreto 39987/1954 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Private car parks: authorization only
if minimum safety and comfort and no hindrance to traffic; a contravention cancels the authorization. -/
def privateParkAuthorized (requested safeAndComfortable noHindrance contravention : Bool) : Bool :=
  requested && safeAndComfortable && noHindrance && !contravention

/-- Cliff at 02:00: two minutes of parking (01:59 to 02:01) cost two fees. -/
theorem parking_cliff_at_two : parkingFees (60 + 59) (2 * 60 + 1) = 2 := by decide

/-- Nearly a full day (02:00 to 01:59 next day) costs one fee. -/
theorem parking_full_period_one_fee : parkingFees 120 (24 * 60 + 119) = 1 := by decide

/-- Fees never fall when the stay is extended. -/
theorem parking_fees_mono (a b c : Nat) (h : b ≤ c) : parkingFees a b ≤ parkingFees a c := by
  unfold parkingFees parkingPeriod
  have : (b + 22 * 60) / (24 * 60) ≤ (c + 22 * 60) / (24 * 60) := Nat.div_le_div_right (by omega)
  omega

/-! ## Art. 14: seating capacity and gross weight -/

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Lotação includes the driver; peso
bruto is tare plus the load the vehicle may carry. -/
def pesoBruto (tare load : Nat) : Nat := tare + load

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 2 a) e n.º 5 a) (vigor 1900-01-01). Two places beside the
driver on the front bench iff the steering-axis plane is ≥ 30 cm from the nearer door and ≥ `far` from the other,
where `far` is 100/110 cm (passenger cars) or 110/130 cm (goods-vehicle cabins), the smaller value when the gear
lever is on the steering column or the dashboard; and the handbrake stays usable. Otherwise one place. -/
def frontBesideDriver (cabin leverOnColumnOrPanel handbrakeHindered : Bool) (nearDoor farDoor : Nat) : Nat :=
  let far := if cabin then (if leverOnColumnOrPanel then 110 else 130)
             else (if leverOnColumnOrPanel then 100 else 110)
  if 30 ≤ nearDoor && far ≤ farDoor && !handbrakeHindered then 2 else 1

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 2 b) (vigor 1900-01-01). Rear bench of a light passenger car:
40 cm per passenger; with armrests at both ends it may take 3 places from 115 cm and 4 from 155 cm. -/
def rearBenchPlaces (width : Nat) (armrests : Bool) : Nat :=
  let base := width / 40
  if armrests then max base (if 155 ≤ width then 4 else if 115 ≤ width then 3 else 0) else base

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 5 b) (vigor 1900-01-01). Seats behind the driver in goods
cabins: 40 cm per passenger. -/
def cabinRearPlaces (width : Nat) : Nat := width / 40

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 2 c) (vigor 1900-01-01). Mobile seats take three places
only when juxtaposed without gap and at least 120 cm wide in total; otherwise at most two. -/
def mobileSeatMax (continuous : Bool) (totalWidth : Nat) : Nat :=
  if continuous && 120 ≤ totalWidth then 3 else 2

/-- Use of a heavy passenger or mixed vehicle (art. 14 n.º 3). -/
inductive PassengerUse where
  | withBaggage | withoutBaggage | schoolChildren
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Weight per place: 80, 70 or 40 kg. -/
def kgPerPlace : PassengerUse → Nat
  | .withBaggage => 80
  | .withoutBaggage => 70
  | .schoolChildren => 40

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Weight cap on the number of places of
heavy passenger and mixed vehicles: payload (gross − tare) divided by the weight per place. -/
def placesByWeight (u : PassengerUse) (gross tare : Nat) : Nat := (gross - tare) / kgPerPlace u

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Capacity fixed at the first inspection
may change only after repairs or alterations justifying it, with prior DGTT approval of the project. -/
def capacityMayChange (justifyingRepair projectApproved : Bool) : Bool := justifyingRepair && projectApproved

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Motorcycle capacity: below 120 cm³
only the driver; from 120 cm³ the manufacturer's figure, provided the engine starts the loaded vehicle on a ramp
of at least 9 %; otherwise the text fixes nothing (`none`). -/
def motorcycleCapacity (cc manufacturer : Nat) (startsOn9pct : Bool) : Option Nat :=
  if cc < 120 then some 1 else if startsOn9pct then some manufacturer else none

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Gross weight: the manufacturer's,
reduced to the legal limit when it exceeds it. -/
def grossWeight (manufacturer legalLimit : Nat) : Nat := min manufacturer legalLimit

/-- Source: Decreto 39987/1954 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Converted passenger cars: payload
corresponding to passenger capacity counted at 80 kg per place. -/
def convertedPayload (places : Nat) : Nat := 80 * places

/-- The armrest exception matters: a 115 cm bench takes 3 with armrests, 2 without. -/
theorem rear_bench_exception_effective :
    rearBenchPlaces 115 true = 3 ∧ rearBenchPlaces 115 false = 2 ∧
    rearBenchPlaces 155 true = 4 ∧ rearBenchPlaces 155 false = 3 := by decide

/-- Goods-vehicle cabins need more room for two places beside the driver than passenger cars. -/
theorem cabin_front_bench_stricter (lever hb : Bool) (n f : Nat) :
    frontBesideDriver true lever hb n f = 2 → frontBesideDriver false lever hb n f = 2 := by
  cases lever <;> cases hb <;> simp [frontBesideDriver] <;> omega

/-- School transport allows twice as many places as baggage transport on the same payload. -/
theorem school_places_double (g t : Nat) :
    2 * placesByWeight .withBaggage g t ≤ placesByWeight .schoolChildren g t := by
  simp only [placesByWeight, kgPerPlace]; omega

/-- The gross weight never exceeds the legal limit. -/
theorem gross_weight_capped (m l : Nat) : grossWeight m l ≤ l := Nat.min_le_right m l

/-! ## Art. 16: engines -/

/-- Source: Decreto 39987/1954 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Exhaust device in good order:
noise at 10 m with engine at full throttle ≤ 95 fons; silencer and pipe ≥ 10 cm from combustible material;
explosive/liquid-fuel carriers exhaust to the left with a flame guard. -/
def exhaustOk (fons clearance : Nat) (dangerousCargo exhaustLeft flameGuard : Bool) : Bool :=
  fons ≤ 95 && 10 ≤ clearance && (!dangerousCargo || (exhaustLeft && flameGuard))

/-- Fine-bearing contraventions of art. 16. -/
inductive Art16Breach where
  | exhaust | fuel | ficheMissing | ficheNotShownIn8Days | unapprovedDevice
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 16 n.º 1, n.º 2, n.º 5 e n.º 6 (vigor 1900-01-01). Fines in
centavos: exhaust 500$, fuel 5.000$, missing engine fiche 40$ (200$ if not presented within eight days),
unapproved device 500$. -/
def art16Fine : Art16Breach → Nat
  | .exhaust => 50000
  | .fuel => 500000
  | .ficheMissing => 4000
  | .ficheNotShownIn8Days => 20000
  | .unapprovedDevice => 50000

/-- Source: Decreto 39987/1954 [decreto] art. 16 n.º 5 (vigor 1900-01-01). The escalated fiche fine applies when
more than eight days pass without presenting it. -/
def ficheFine (daysWithoutPresenting : Nat) : Nat :=
  if daysWithoutPresenting > 8 then art16Fine .ficheNotShownIn8Days else art16Fine .ficheMissing

/-- Source: Decreto 39987/1954 [decreto] art. 16 n.º 3 (vigor 1900-01-01). An engine of different make or fuel
makes the vehicle "reconstruído" in the registration. -/
def reconstruido (differentMake differentFuel : Bool) : Bool := differentMake || differentFuel

/-- Late presentation multiplies the fiche fine by five. -/
theorem fiche_fivefold : ficheFine 9 = 5 * ficheFine 8 := rfl

/-! ## Art. 17: lighting -/

/-- An inclusive height interval in cm. -/
structure Band where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def Band.mem (b : Band) (h : Nat) : Bool := b.lo ≤ h && h ≤ b.hi

/-- Lamps whose mounting is regulated in art. 17. -/
inductive Lamp where
  | frontPosition | rearPosition | dipped | rearReflector | sideReflectorHeavy | brake
  | indicatorArm | indicatorSingle | indicatorDouble
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 4, n.º 5, n.º 6, n.º 8 e n.º 9 (vigor 1900-01-01). Height
bands above ground: front lights ≤ 155; rear lights 40–190; dipped headlights 60–120; rear and side reflectors
40–120; brake light 40–155; indicators a) and b) 50–190, c) 40–190. -/
def lampBand : Lamp → Band
  | .frontPosition => ⟨0, 155⟩
  | .rearPosition => ⟨40, 190⟩
  | .dipped => ⟨60, 120⟩
  | .rearReflector => ⟨40, 120⟩
  | .sideReflectorHeavy => ⟨40, 120⟩
  | .brake => ⟨40, 155⟩
  | .indicatorArm => ⟨50, 190⟩
  | .indicatorSingle => ⟨50, 190⟩
  | .indicatorDouble => ⟨40, 190⟩

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 4, n.º 6 e n.º 9 c) (vigor 1900-01-01). Lateral limits:
position lights and rear reflectors at most 40 cm from the outer edge; minimum lights of cars, rear reflectors and
type-c indicators at least 30 cm from the longitudinal plane of symmetry. -/
def lateralLampOk (l : Lamp) (fromEdge fromCentre : Nat) : Bool :=
  (!(l == .frontPosition || l == .rearPosition || l == .rearReflector) || fromEdge ≤ 40) &&
  (!(l == .frontPosition || l == .rearReflector || l == .indicatorDouble) || 30 ≤ fromCentre)

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 9 a) (vigor 1900-01-01). Arm indicators: at least 15 cm. -/
def armLengthOk (len : Nat) : Bool := 15 ≤ len

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Dipped headlights are well aimed when,
on a target 10 m ahead, the cut-off line is at most 2/3 of the lamp height above ground. -/
def dippedAimOk (lampHeight cutoffHeight : Nat) : Bool := 3 * cutoffHeight ≤ 2 * lampHeight

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 12 (vigor 1900-01-01). Placement measures exclude the glass
diameter except for maximum heights. -/
def measureIncludesGlass (isMaxHeight : Bool) : Bool := isMaxHeight

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 10 (vigor 1900-01-01). Optional lights at the same level as
or below the corresponding regulatory lights. -/
def optionalLightOk (optionalH regulatoryH : Nat) : Bool := optionalH ≤ regulatoryH

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 13 (vigor 1900-01-01). Fine 200$ for lights, 100$ for
reflectors (centavos). -/
def art17Fine (reflector : Bool) : Nat := if reflector then 10000 else 20000

/-- Source: Decreto 39987/1954 [decreto] art. 17 n.º 9 (vigor 1900-01-01). Which bands an indicator type uses. -/
def indicatorBand (type : Fin 3) : Band :=
  lampBand (match type with | 0 => .indicatorArm | 1 => .indicatorSingle | _ => .indicatorDouble)

/-- Every band is non-empty, and the type-c indicators may be mounted lower than a) and b) (40–49 cm). -/
theorem bands_nonempty_and_typeC_lower :
    (∀ l : Lamp, (lampBand l).lo ≤ (lampBand l).hi) ∧
    (indicatorBand 2).mem 45 = true ∧ (indicatorBand 0).mem 45 = false := by
  refine ⟨fun l => by cases l <;> decide, by decide, by decide⟩

/-- Any dipped-headlight height allowed by n.º 5 also satisfies the front ≤ 155 cm ceiling of n.º 4. -/
theorem dipped_within_front_ceiling (h : Nat) :
    (lampBand .dipped).mem h = true → (lampBand .frontPosition).mem h = true := by
  simp [Band.mem, lampBand]; omega

/-! ## Art. 19: axles -/

/-- Source: Decreto 39987/1954 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Wheelbase in cm from axle positions
(cm from the front) for: one front + two rear axles (to the midpoint of the rear axles); two front + one rear
(from the first front axle to the rear axle); two front + two rear (first front axle to the midpoint of the rear
pair). Returned doubled to avoid halving. -/
def wheelbaseX2 : List Nat → List Nat → Option Nat
  | [f], [r1, r2] => some (r1 + r2 - 2 * f)
  | [f1, _], [r] => some (2 * (r - f1))
  | [f1, _], [r1, r2] => some (r1 + r2 - 2 * f1)
  | [f], [r] => some (2 * (r - f))
  | _, _ => none

/-- Source: Decreto 39987/1954 [decreto] art. 19 n.º 2 (vigor 1900-01-01). The front axle carries at least 20 %
of the gross weight (one rear axle) or 15 % (more rear axles). -/
def frontLoadOk (rearAxles frontLoad gross : Nat) : Bool :=
  100 * frontLoad ≥ (if rearAxles ≤ 1 then 20 else 15) * gross

/-- Adding a rear axle relaxes the front-load requirement. -/
theorem front_load_relaxed (f g : Nat) : frontLoadOk 1 f g = true → frontLoadOk 2 f g = true := by
  simp [frontLoadOk]; omega

/-! ## Art. 20: bodies -/

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Prior project approval is required
for every body except open bodies for heavy goods vehicles or trailers; building without it: 5.000$. -/
def bodyNeedsApproval (openBody heavyGoodsOrTrailer : Bool) : Bool := !(openBody && heavyGoodsOrTrailer)

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Body centre of gravity: heavy vehicles,
ahead of the rear axle by ≥ 5 % of the wheelbase; light vehicles, not behind the rear axle. `ahead` is the
signed distance ahead of the rear axle (cm). -/
def bodyCgOk (heavy : Bool) (ahead : Int) (wheelbase : Nat) : Bool :=
  if heavy then 100 * ahead ≥ 5 * (wheelbase : Int) else ahead ≥ 0

/-- Vehicle classes for the overhang rule (art. 20 n.º 4). -/
inductive OverhangClass where
  | ordinary | heavyGoodsCabForward | heavyPassengerOrMixed
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Rear overhang of the body behind the
rear axle: at most 50 % of the wheelbase; with DGTT authorization, up to the manufacturer's figure and at most
60 % for cab-forward heavy goods vehicles and heavy passenger/mixed vehicles (the latter only if the vehicle
inscribes its tightest curve with the body counted at 50 %). In all cases the body exceeds the chassis rails by
at most 60 cm and the last seat back is at most 55 % of the wheelbase behind the rear axle. -/
def overhangOk (c : OverhangClass) (authorized turnsAt50 : Bool)
    (overhang wheelbase manufacturer bodyLen railLen lastSeat : Nat) : Bool :=
  let ext := match c with
    | .ordinary => false
    | .heavyGoodsCabForward => authorized
    | .heavyPassengerOrMixed => authorized && turnsAt50
  (100 * overhang ≤ 50 * wheelbase ||
    (ext && overhang ≤ manufacturer && 100 * overhang ≤ 60 * wheelbase)) &&
  bodyLen ≤ railLen + 60 && 100 * lastSeat ≤ 55 * wheelbase

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Mixed vehicles: cargo bed ≥ 40 % of
the wheelbase. -/
def cargoBedOk (bed wheelbase : Nat) : Bool := 100 * bed ≥ 40 * wheelbase

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 6 (vigor 1900-01-01). Open goods bodies: tailboards ≥ 45 cm,
perpendicular to the ground when open. -/
def tailboardOk (h : Nat) (perpendicularWhenOpen : Bool) : Bool := 45 ≤ h && perpendicularWhenOpen

/-- Body types with a minimum interior height (art. 20 n.º 7). -/
inductive ClosedBody where
  | heavyPrivatePassenger | ambulance | funerary | lightMixed
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Minimum interior height: 160, 120,
130 cm; light mixed 115 cm, of which 90 ceiling-to-seat and 25 seat-to-floor. -/
def minInteriorHeight : ClosedBody → Nat
  | .heavyPrivatePassenger => 160
  | .ambulance => 120
  | .funerary => 130
  | .lightMixed => 115

def lightMixedSplitOk (ceilingToSeat seatToFloor : Nat) : Bool :=
  90 ≤ ceilingToSeat && 25 ≤ seatToFloor && minInteriorHeight .lightMixed ≤ ceilingToSeat + seatToFloor

/-- Fine-bearing numbers of art. 20. -/
inductive Art20Breach where
  | noApproval | tailboard | ventilation | colour
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 2, n.º 6, n.º 8 e n.º 12 (vigor 1900-01-01). Fines in
centavos: unapproved body 5.000$, tailboards 200$, ventilation/watertightness 500$, colour/advertising 500$. -/
def art20Fine : Art20Breach → Nat
  | .noApproval => 500000
  | .tailboard => 20000
  | .ventilation => 50000
  | .colour => 50000

/-- Source: Decreto 39987/1954 [decreto] art. 20 n.º 11 (vigor 1900-01-01). Mixed bodies on right-hand-drive
vehicles only if a door is opened in the right panel behind the driver's. -/
def mixedBodyApprovable (rightHandDrive rightRearDoor : Bool) : Bool := !rightHandDrive || rightRearDoor

/-- The light-mixed split is exactly the total: meeting both parts meets the 115 cm minimum. -/
theorem light_mixed_parts_suffice (a b : Nat) (ha : 90 ≤ a) (hb : 25 ≤ b) : lightMixedSplitOk a b = true := by
  simp [lightMixedSplitOk, minInteriorHeight]; omega

/-- Without authorization an ordinary vehicle with 55 % overhang fails, while an authorized cab-forward heavy
goods vehicle may have it. -/
theorem overhang_authorization_matters :
    overhangOk .ordinary false false 275 500 300 800 800 0 = false ∧
    overhangOk .heavyGoodsCabForward true false 275 500 300 800 800 0 = true := by decide

/-! ## Art. 21: doors and windows -/

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Window material: safety glass, or
plastic that is colourless, transparent and not inflammable below 300 ºC. -/
def windowMaterialOk (safetyGlass plastic colourlessTransparent : Bool) (ignitionC : Nat) : Bool :=
  safetyGlass || (plastic && colourlessTransparent && 300 ≤ ignitionC)

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Heavy passenger and mixed vehicles:
door opening ≥ 80 × 170 cm; first step ≤ 45 cm (empty vehicle); other steps ≤ 30 cm; free passage beside boarding
aids ≥ 60 cm. -/
def passengerDoorOk (width height firstStep otherStep freeSpace : Nat) : Bool :=
  80 ≤ width && 170 ≤ height && firstStep ≤ 45 && otherStep ≤ 30 && 60 ≤ freeSpace

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 6 (vigor 1900-01-01). Emergency door ≥ 65 × 140 cm, opening
outwards, with a sign in letters ≥ 3 cm; on school buses at the rear of the left panel. -/
def emergencyDoorOk (width height letters : Nat) (opensOutward schoolBus rearLeft : Bool) : Bool :=
  65 ≤ width && 140 ≤ height && 3 ≤ letters && opensOutward && (!schoolBus || rearLeft)

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 7 (vigor 1900-01-01). Driver door of closed heavy goods
vehicles ≥ 65 cm wide at mid-height. -/
def driverDoorOk (width : Nat) : Bool := 65 ≤ width

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 9 (vigor 1900-01-01). Rear window of heavy vehicles at least
70 × 30 cm (passengers) or 50 × 25 cm (goods). -/
def rearWindowOk (passengers : Bool) (w h : Nat) : Bool :=
  if passengers then 70 ≤ w && 30 ≤ h else 50 ≤ w && 25 ≤ h

/-- Fine-bearing numbers of art. 21. -/
inductive Art21Breach where
  | material | locks | emergency | goodsDoors | windows
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 21 n.º 2, n.º 3, n.º 6, n.º 7 e n.º 8 (vigor 1900-01-01). Fines in
centavos: 500$ (n.º 2, 3, 6), 100$ (n.º 7, 8). -/
def art21Fine : Art21Breach → Nat
  | .material => 50000
  | .locks => 50000
  | .emergency => 50000
  | .goodsDoors => 10000
  | .windows => 10000

/-! ## Art. 22: windscreens -/

/-- Source: Decreto 39987/1954 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Heavy vehicles: windscreen glass
≥ 40 cm high, road visible from 350 cm ahead of the front plane, pillars obstructing ≤ 11 cm. -/
def heavyWindscreenOk (height roadVisibleFrom pillar : Nat) : Bool :=
  40 ≤ height && roadVisibleFrom ≤ 350 && pillar ≤ 11

/-- Source: Decreto 39987/1954 [decreto] art. 22 n.º 1 e n.º 3 (vigor 1900-01-01). Fines in centavos: glass 500$,
inclination / sun visor / wiper 100$. -/
def art22Fine (glass : Bool) : Nat := if glass then 50000 else 10000

/-! ## Art. 23: driver's place -/

/-- Source: Decreto 39987/1954 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Heavy vehicles, minimum distances:
pedals–seat back 95, seat–roof 95, wheel–seat back 32, wheel rim–seat top 20 (cm). -/
def driverSeatOk (pedals roof wheelBack rimSeat : Nat) : Bool :=
  95 ≤ pedals && 95 ≤ roof && 32 ≤ wheelBack && 20 ≤ rimSeat

/-- Vehicle uses for the cabin rule (art. 23 n.º 3). -/
inductive CabinUse where
  | agriculturalTractor | cleaningOrBreakdown | otherTractor | goods | passengers | other
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Tractors and goods/passenger vehicles
need a rigid cabin when the driver is not inside the body, except agricultural tractors and urban-cleaning or
breakdown vehicles; an independent cabin is at least 3 cm from the body. -/
def cabinRequired (u : CabinUse) (driverInsideBody : Bool) : Bool :=
  !driverInsideBody && (u == .otherTractor || u == .goods || u == .passengers)

def cabinGapOk (independent : Bool) (gap : Nat) : Bool := !independent || 3 ≤ gap

/-! ## Art. 24: passenger places -/

/-- Source: Decreto 39987/1954 [decreto] art. 24 n.º 1 (vigor 1900-01-01). The resultant of passengers' weights
lies ahead of the rear axle by at least 5 % of the wheelbase. -/
def passengerResultantOk (ahead : Int) (wheelbase : Nat) : Bool := 100 * ahead ≥ 5 * (wheelbase : Int)

/-- Source: Decreto 39987/1954 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Standing passengers only on platforms
of heavy urban public-transport vehicles, at 50 × 30 cm each: number allowed on a platform of `area` cm². -/
def standingPlaces (urbanPublicPlatform : Bool) (area : Nat) : Nat :=
  if urbanPublicPlatform then area / (50 * 30) else 0

/-- Source: Decreto 39987/1954 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Seat spacing ≥ 77 cm, cushion ≥ 40 × 40,
seats ≥ 25 cm from doors; school-only vehicles 65 cm and 40 × 35 cm (seat width 40). -/
def seatSpacingOk (schoolOnly : Bool) (pitch cushionW cushionD doorGap : Nat) : Bool :=
  25 ≤ doorGap &&
    (if schoolOnly then 65 ≤ pitch && 40 ≤ cushionW && 35 ≤ cushionD
     else 77 ≤ pitch && 40 ≤ cushionW && 40 ≤ cushionD)

/-- Source: Decreto 39987/1954 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Motorcycle pillion without handhold or
footrest: 200$ (centavos). -/
def pillionFine : Nat := 20000

/-- Outside urban public platforms no one may stand, whatever the area. -/
theorem no_standing_elsewhere (a : Nat) : standingPlaces false a = 0 := rfl

/-! ## Art. 25: aisles -/

/-- Source: Decreto 39987/1954 [decreto] art. 25 (vigor 1900-01-01). Aisles in front of doors ≥ 60 cm; others
≥ 36 cm, or ≥ 40 cm in heavy vehicles on urban routes. -/
def aisleOk (inFrontOfDoor urbanHeavy : Bool) (w : Nat) : Bool :=
  if inFrontOfDoor then 60 ≤ w else if urbanHeavy then 40 ≤ w else 36 ≤ w

/-! ## Art. 30: heavy public passenger vehicles -/

/-- Service type (art. 30). -/
inductive Service where
  | collective | urban | urbanDoubleDeck | interurban
  deriving DecidableEq, Repr

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 1 b) (vigor 1900-01-01). Body may exceed the widest track by
≤ 12 cm per side; minimum height along the central aisle: 180 cm (collective), 200 cm (urban), 175 cm (urban
double-deck). Interurban vehicles are collective transport for this purpose. -/
def minAisleHeight : Service → Nat
  | .collective => 180
  | .interurban => 180
  | .urban => 200
  | .urbanDoubleDeck => 175

def bodyWidthOk (bodyWidth trackWidth : Nat) : Bool := bodyWidth ≤ trackWidth + 2 * 12

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Doors: two in the right panel unless
the DGTT authorizes otherwise; interurban single door in the middle of the right panel, opening ≥ 100 cm, free
passage ≥ 80 cm. -/
def publicDoorsOk (s : Service) (doors opening free : Nat) (authorized : Bool) : Bool :=
  doors == 2 || authorized || (s == .interurban && doors == 1 && 100 ≤ opening && 80 ≤ free)

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 4 (vigor 1900-01-01). "Fiscalização" plate 20 × 2,5 cm with
letters 2,5 × 1,25 cm (in hundredths of a cm). -/
def fiscalPlate : (Nat × Nat) × (Nat × Nat) := ((2000, 250), (250, 125))

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 6 (vigor 1900-01-01). Seats: length ≥ 42, width ≥ 43,
cushion ≥ 9, back ≥ 50, seat height ≥ 40 cm, back–seat angle ≥ 94º; last seat ≥ 85 cm from the rear panel. -/
def publicSeatOk (len width cushion back height angle lastToPanel : Nat) : Bool :=
  42 ≤ len && 43 ≤ width && 9 ≤ cushion && 50 ≤ back && 40 ≤ height && 94 ≤ angle && 85 ≤ lastToPanel

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 9 (vigor 1900-01-01). Bell code: one ring stops, two rings
restart. -/
def bellMeaning : Nat → Option String
  | 1 => some "paragem"
  | 2 => some "recomeço da marcha"
  | _ => none

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 10 (vigor 1900-01-01). First-aid box required except for
vehicles used exclusively in urban transport. -/
def firstAidRequired (exclusivelyUrban : Bool) : Bool := !exclusivelyUrban

/-- Source: Decreto 39987/1954 [decreto] art. 30 n.º 12 (vigor 1900-01-01). Fine in centavos by number breached:
1.000$ for n.º 10, 500$ for n.º 1–9 and 11. -/
def art30Fine (n : Nat) : Option Nat :=
  if n = 10 then some 100000 else if 1 ≤ n ∧ n ≤ 11 then some 50000 else none

/-- The interurban single door is stricter than the general door and free-space minima of art. 21 n.º 5. -/
theorem interurban_door_stricter (o f : Nat) (h : 100 ≤ o ∧ 80 ≤ f) : 80 ≤ o ∧ 60 ≤ f := by omega

/-- Public-transport seats (art. 30 n.º 6) satisfy the general cushion minima of art. 24 n.º 2. -/
theorem public_seat_meets_general (l w c b h a p : Nat) (hs : publicSeatOk l w c b h a p = true) :
    40 ≤ l ∧ 40 ≤ w := by
  simp [publicSeatOk] at hs; omega

/-- The first-aid box breach costs double the other art. 30 breaches. -/
theorem first_aid_double : art30Fine 10 = (art30Fine 9).map (· * 2) := by decide

end Law.Acts.Decreto_39987_1954.P013
