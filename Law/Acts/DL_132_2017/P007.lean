import Law.Common

/-!
# DL 132/2017: maximum weights and dimensions of vehicles in circulation (batch 007)

## Articles formalized
* decreto 6: the in-circulation measurement window (until 2021-05-27, n.º 1) and the biennial report to the
  Commission due by 30 September of the year after each two-year period (n.º 4); "número adequado" (n.º 3) is a
  `Bool` input.
* anexo 2: the computable definitions: conditioned-transport wall thickness (≥ 45 mm), tare (driver and guide at
  75 kg each, driver excluded for mopeds, motorcycles, tricycles, quadricycles), the 45-foot / 150 km intermodal
  test and its 44 t articulated-vehicle extension, Euro-Modular (≥ 6 axles), zero-emission (< 1 g CO₂/kWh or /km).
* anexo 3: the length, width and height tables, the semitrailer kingpin distances (n.º 6) with the pre-1991
  grandfather rule (n.º 7), the truck-trailer cargo lengths (n.º 8) and the +150 mm intermodal allowance (n.º 10).
* anexo 5, 6: aerodynamic rear devices and cabins that may exceed art. 3 n.º 2 lengths (homologation above 500 mm,
  at most 200 mm when folded, never on Euro-Modular; cabins only from three years after entry into force).
* anexo 7, 8: devices excluded from length / width measurement, with their numeric limits (200 mm; 10 mm,
  radii 5 mm and 2,5 mm).
* anexo 11, 13: the 60 t regimes for timber, port traffic, terephthalic acid and agricultural products, and the
  44 t campaign regime of 13 n.º 4.
* anexo 14: single, double and triple axle ceilings and the 12 t / 10 t special regime of n.º 5.
* anexo 15: towable weight of motor vehicles and agricultural tractors (minimum of the applicable values) and the
  trailer ceiling in a combination (n.º 3).
* anexo 16, 17, 18: Euro-Modular authorisation (72 t, 32 m, > 60 t needs > 25,25 m and two O4 semitrailers on a
  dolly, ≤ 2 towed O4, ≤ 3 options per position, dangerous goods, insurance, 2-year validity), vehicle requirements
  (tractor GCW ≥ 40 t, drive-axle 11,5 t alternative to 25 %) and route requirements (25 km undivided-road limit).
* anexo 20, 21, 22: drawbar distance 3,00 m, centre-of-gravity 5 % rule, rear overhang ≤ 2/3 wheelbase, 1200 mm
  sweep, 200 mm sideboards and hubs, plates above 3500 kg, combination length; drive-axle 25 %, front-axle
  20 % / 15 %, 4-axle gross ≤ 5 × extreme-axle distance, light-goods payload ≥ 10 %; seat width 400 mm, three front
  seats from 1000 mm, 75 kg / 68 kg per seat.

## Units and modelling choices
* Lengths in mm, masses in kg (`Nat`). Then "toneladas ≤ 5 × metros" (21 n.º 3) is exactly `kg ≤ 5 * mm`.
* Percentages are cross-multiplied (25 % ⇒ `4 * drive ≥ gross`).
* 15 n.º 1 b): "Metade da tara ..., não podendo exceder 750 kg nos veículos destinados a atrelar reboques sem travão"
  is read as the value for unbraked trailers only. The other reading (half the tare always among the values) makes
  alíneas c)–e) never binding (`art15_universal_halfTare_kills_c`), so it is rejected.
* 15 n.º 1 c): for ≤ 3500 kg vehicles towing braked trailers the value is the vehicle's gross weight; for off-road
  vehicles it is 1,5 × gross weight capped at 3500 kg.
* 18 n.º 5: "distâncias até 25 quilómetros, no início e no fim" is read as ≤ 25 km at each end.
* 14 n.º 3: the bands "de 1 m a 1,29 m", "de 1,3 m a 1,79 m" are read at centimetre precision (distances rounded
  down to whole cm). Literally, at mm precision, ]1,29 m; 1,30 m[ and ]1,79 m; 1,80 m[ fall in no band
  (`art14_double_literal_gap`). Treated as a drafting artefact (note), since the bands are written in cm.
* Judgments ("tecnicamente preparados", "melhore o desempenho", "garanta a estabilidade", "única solução viável",
  "parecer prévio favorável") are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* anexo 16 shows two numberings: n.º 1-3 (annual authorisation, absolute dangerous-goods ban) followed by
  n.º 2-13 of the amended text (authorisation valid up to two years, ban unless a portaria allows). This is a DB
  consolidation artefact; the later text (2 years, portaria exception) is encoded.
* anexo 16 (second) n.º 2 says O4 semitrailers "previstos no n.º 7"; the O4 category is in n.º 9. Harmless.
* anexo 3 n.º 10 says "sem prejuízo do cumprimento do disposto no artigo 6.º" (cab devices) and anexo 11 n.º 5 /
  13 n.º 3 point only to "o número anterior" (n.º 4 / n.º 2), while 14 n.º 5 lists the n.º 1 / n.º 3 products too;
  either way every 60 t vehicle ends up with the 12 t / 10 t axle ceilings. Not findings.
* 11 n.º 3 and n.º 4 do not repeat the "tecnicamente preparados" condition of n.º 1; art. 10 n.º 1 imposes it on all
  maximum weights, so it is required throughout.
* 17 n.º 8's 11,5 t alternative only relaxes 21 n.º 1 above 46 t (`art17_relief_only_above_46t`).
* 21 n.º 3 with art. 10 n.º 2 c): a 4-axle motor vehicle reaches the 32 t ceiling only if its extreme axles are at
  least 6,4 m apart (`art21_fourAxle_32t_needs_6400mm`).
* decreto 6 n.º 1: the measurement window closed on 2021-05-27 (`decreto6_window_closed`).
* anexo 11 n.º 1, 3, 4 and 13 n.º 1-2 allow «um peso bruto máximo de 60 t» (13 n.º 1: «o peso bruto
  máximo de 60 t») to combinations «com cinco ou mais eixos», and 14 n.º 5 a maximum per axle of
  12 t, or 10 t on the front axle of the motor vehicle. This was a finding and was withdrawn: they
  are two maxima that apply together. With five axles the limit per axle decides, at 58 t
  (`art14_five_axles_cannot_reach_60t`), and 60 t can be reached with six
  (`art14_six_axles_can_reach_60t`).

## Left out
decreto 6 n.º 2 (permitted equipment), 2 a), c), d), h)-j), n), 2 n.º 2 (pure definitions or references to the
Código da Estrada), 3 n.º 1, 5, 9 (statements without a separate value), 5 n.º 4 a)-b) (operational judgments),
13 n.º 5, 16 n.º 4, 5, 7 (references / validity conditions without values), 17 n.º 2 a)-g) individually (one `Bool`
each, conjoined), 17 n.º 4-7, 20 n.º 6, 7, 11 and 21 n.º 5 (IMT competence, documentation).
-/

namespace Law.Acts.DL_132_2017.P007

open Law

/-! ## Decreto art. 6 — weight controls -/

/-- Source: DL 132/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Last day of the specific in-circulation measurements. -/
def measurementDeadline : Date := ⟨2021, 5, 27⟩

/-- Source: DL 132/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Specific measurements are due on date `t` only up to 2021-05-27. -/
def measurementsDue (t : Date) : Bool := decide (t ≤ measurementDeadline)

theorem decreto6_window_closed : measurementsDue snapshot = false := by decide

/-- Source: DL 132/2017 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Report on the two-year period ending with
calendar year `endYear` (years `endYear-1`, `endYear`) is due by 30 September of the following year. -/
def reportDeadline (endYear : Nat) : Date := ⟨endYear + 1, 9, 30⟩

/-- Content of the biennial report (n.º 4 a)-b)) and its sending date. -/
structure Report where
  controls : Nat          -- n.º 4 a)
  overloaded : Nat        -- n.º 4 b)
  sentOn : Date

/-- Source: DL 132/2017 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Report sent by the deadline (overloaded count
within the controls performed), with n.º 3 annual controls adequate and proportional (judgment input). -/
def reportOk (endYear : Nat) (r : Report) (adequateAnnualControls : Bool) : Bool :=
  adequateAnnualControls && decide (r.sentOn ≤ reportDeadline endYear) && decide (r.overloaded ≤ r.controls)

/-! ## Anexo art. 2 — definitions -/

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 b) (vigor 2023-07-22). Conditioned transport: temperature-controlled
superstructure with side walls (insulation included) at least 45 mm thick. -/
def isConditioned (tempControlled : Bool) (wallMm : Nat) : Bool := tempControlled && decide (45 ≤ wallMm)

inductive VClass | moto2_3_4 | ligeiro | pesadoMerc | pesadoPass
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 e) (vigor 2023-07-22). Tare: running-order mass (fluids, 90 % fuel,
tools, spare wheel as input `baseKg`) plus the driver (75 kg) except mopeds/motorcycles/tricycles, quadricycles, plus
the guide (75 kg) in heavy passenger vehicles with a dedicated guide seat. -/
def taraKg (c : VClass) (baseKg : Nat) (guideSeat : Bool) : Nat :=
  baseKg + (if c = .moto2_3_4 then 0 else 75) + (if c = .pesadoPass && guideSeat then 75 else 0)

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 f) (vigor 2023-07-22). Gross weight = tare + load. -/
def pesoBruto (tara carga : Nat) : Nat := tara + carga

/-- 45 feet in mm (45 × 304,8 mm). -/
def ft45mm : Nat := 13716

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 m) (vigor 2023-07-22). Intermodal operation: containers/swap bodies of
total length ≤ 45 ft; combined transport (a) or maritime/inland-waterway transport (b) whose initial or final
road leg is ≤ 150 km in the Union, or longer to reach the nearest suitable terminal for 5- or 6-axle articulated
vehicles of 2+3 or 3+2/3 axles at 44 t. -/
def isIntermodal (combined maritime : Bool) (containerMm roadKm motorAxles semiAxles grossKg : Nat)
    (toNearestTerminal : Bool) : Bool :=
  decide (containerMm ≤ ft45mm) &&
    (combined ||
      (maritime &&
        (decide (roadKm ≤ 150) ||
          (toNearestTerminal &&
            ((motorAxles == 2 && semiAxles == 3) || (motorAxles == 3 && (semiAxles == 2 || semiAxles == 3))) &&
            decide (grossKg ≤ 44000)))))

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 o) (vigor 2023-07-22). Euro-Modular: goods combination with 6 or more
axles whose elements each respect the regulation's limits. -/
def isEuroModular (axles : Nat) (elementsWithinLimits : Bool) : Bool := decide (6 ≤ axles) && elementsWithinLimits

/-- Source: DL 132/2017 [anexo] art. 2 n.º 1 p) (vigor 2023-07-22). Zero-emission heavy vehicle: no ICE, or ICE
below 1 g CO₂/kWh or below 1 g CO₂/km (emissions in mg). -/
def isZeroEmission (hasICE : Bool) (mgPerKWh mgPerKm : Nat) : Bool :=
  !hasICE || decide (mgPerKWh < 1000) || decide (mgPerKm < 1000)

/-! ## Anexo art. 3 — maximum dimensions -/

inductive LenCat
  | motor2plus | reboque | pass2 | pass3plus | passArticulado | semirreboqueConj | reboqueConj
  | comboioTuristico | maquina
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 3 n.º 2 (vigor 2026-09-30). Maximum length (mm) by category. -/
def maxLength : LenCat → Nat
  | .motor2plus => 12000 | .reboque => 12000 | .pass2 => 13500 | .pass3plus => 15000
  | .passArticulado => 18750 | .semirreboqueConj => 16500 | .reboqueConj => 18750
  | .comboioTuristico => 18750 | .maquina => 20000

/-- Source: DL 132/2017 [anexo] art. 3 n.º 10 (vigor 2026-09-30). Length limit with the +150 mm allowance for
45-ft containers/swap bodies in an intermodal operation. -/
def maxLengthWith (c : LenCat) (carries45ft intermodal : Bool) : Nat :=
  maxLength c + (if carries45ft && intermodal then 150 else 0)

inductive WidthCat | geral | condicionado | maquina deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 3 n.º 3 (vigor 2026-09-30). Maximum width (mm). -/
def maxWidth : WidthCat → Nat | .geral => 2550 | .condicionado => 2600 | .maquina => 3000

inductive HeightCat | motorReboque | passClasseI | transpAutomoveis | contentorISO45 | maquina | transpAvariados
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 3 n.º 4 (vigor 2026-09-30). Maximum height including load (mm). -/
def maxHeight : HeightCat → Nat
  | .motorReboque => 4250 | .passClasseI => 4200 | .transpAutomoveis => 4600
  | .contentorISO45 => 4600 | .maquina => 4500 | .transpAvariados => 4500

/-- Source: DL 132/2017 [anexo] art. 3 n.º 6 (vigor 2026-09-30). Semitrailer: kingpin to rear ≤ 12,00 m, kingpin
to any front point ≤ 2,04 m. n.º 7: semitrailers in circulation before 1991-01-01 failing these comply if the
whole combination is ≤ 15,50 m. -/
def semitrailerOk (kingpinRear kingpinFront : Nat) (inServiceBefore1991 : Bool) (combLen : Nat) : Bool :=
  (decide (kingpinRear ≤ 12000) && decide (kingpinFront ≤ 2040)) ||
    (inServiceBefore1991 && decide (combLen ≤ 15500))

/-- Source: DL 132/2017 [anexo] art. 3 n.º 8 (vigor 2026-09-30). Truck-trailer: cargo length minus the gap ≤ 15,65 m;
cargo length including the gap ≤ 16,40 m. -/
def truckTrailerOk (cargoSpan gap : Nat) : Bool :=
  decide (cargoSpan - gap ≤ 15650) && decide (cargoSpan ≤ 16400)

/-- The grandfathered combination length is within the ordinary semitrailer-combination limit. -/
theorem art3_grandfather_within_ordinary : 15500 < maxLength .semirreboqueConj := by decide

/-! ## Anexo art. 5, 6 — aerodynamic devices -/

/-- Source: DL 132/2017 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Rear aerodynamic devices may make the vehicle exceed
art. 3 n.º 2 if: type-approved; n.º 2 art. 4 n.º 1 manoeuvrability met and no gain in cargo length; n.º 3 devices
over 500 mm homologated; n.º 4 c) folded excess ≤ 200 mm; n.º 5 never on Euro-Modular bodies. -/
def rearDeviceOk (deviceMm foldedExcessMm : Nat) (homologated meetsArt4n1 cargoLengthIncreased euroModular : Bool) :
    Bool :=
  (decide (deviceMm ≤ 500) || homologated) && meetsArt4n1 && !cargoLengthIncreased &&
    decide (foldedExcessMm ≤ 200) && !euroModular

/-- Source: DL 132/2017 [decreto] art. 8 (vigor 1900-01-01). Entry into force the day after publication
(published 2017-10-11, per the DB header), i.e. 2017-10-12. -/
def entryIntoForce : Date := ⟨2017, 10, 12⟩

/-- Source: DL 132/2017 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Cabin extension allowed only from three years after
entry into force (2020-10-12). -/
def cabinFrom : Date := ⟨entryIntoForce.y + 3, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DL 132/2017 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Aerodynamic cabin may exceed art. 3 n.º 2 lengths:
from `cabinFrom`, not Euro-Modular, EU approval, improved aerodynamics/efficiency/safety; n.º 2 art. 4 n.º 1 met
and no increase of load capacity. -/
def cabinExtensionOk (t : Date) (euroModular approved improves meetsArt4n1 loadCapacityIncreased : Bool) : Bool :=
  decide (cabinFrom ≤ t) && !euroModular && approved && improves && meetsArt4n1 && !loadCapacityIncreased

/-! ## Anexo art. 7, 8 — devices excluded from measurement -/

inductive LenDevice
  | limpaParaBrisas | matricula | selagem | fixacaoOleados | luzes | retrovisores | admissaoAr | batentes
  | degraus | borrachas | plataforma | engate
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 7 (vigor 1900-01-01). Device disregarded for length; platforms/ramps (k) only
if in running order and protruding ≤ 200 mm. -/
def excludedFromLength (d : LenDevice) (protrusionMm : Nat) (runningOrder : Bool) : Bool :=
  match d with
  | .plataforma => runningOrder && decide (protrusionMm ≤ 200)
  | _ => true

inductive WidthDevice
  | luzes | selagem | fixacaoOleados | pressaoPneus | antiprojecao | retrovisores | degrausRetrateis
  | pneuDefletido | rampaM2M3
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 8 (vigor 1900-01-01). Device disregarded for width; i) ramps/lifts on M2/M3 only
if ≤ 10 mm beyond the side, corner radius ≥ 5 mm and edge radius ≥ 2,5 mm (radii in tenths of mm). -/
def excludedFromWidth (d : WidthDevice) (isM2M3 runningOrder : Bool) (protrusionMm cornerTenths edgeTenths : Nat) :
    Bool :=
  match d with
  | .rampaM2M3 =>
      isM2M3 && runningOrder && decide (protrusionMm ≤ 10) && decide (50 ≤ cornerTenths) && decide (25 ≤ edgeTenths)
  | _ => true

/-! ## Anexo art. 11, 13 — 60 t and 44 t regimes -/

inductive Cargo
  | lenhosoFlorestal | lenhoso | papel | ceramica | siderurgia | minerio | vitivinicola | fruticola
  | pecuaria | cereaisRacao | quimicoPTA | outra
  deriving DecidableEq, Repr

/-- Goods listed in art. 11 n.º 3 (timber incl. forest timber, paper/pulp, ceramics, steel, ores, wine, fruit and
vegetables, livestock, feed cereals and oilseeds). -/
def cargo11n3 : Cargo → Bool
  | .quimicoPTA | .outra => false
  | _ => true

/-- Goods listed in art. 13 (wine, fruit/vegetables, livestock, cereals). -/
def cargo13 : Cargo → Bool
  | .vitivinicola | .fruticola | .pecuaria | .cereaisRacao => true
  | _ => false

inductive Containment | solto | doisISO20 | umISO40 | umISO20 | outro deriving DecidableEq, Repr

/-- Non-containerised, or two 20-ft or one 40-ft ISO container. -/
def containment60 : Containment → Bool
  | .solto | .doisISO20 | .umISO40 => true
  | _ => false

structure Haul where
  axles : Nat
  cargo : Cargo
  exclusive : Bool          -- "exclusivamente"
  containment : Containment
  prepared : Bool           -- "tecnicamente preparados" (art. 10 n.º 1)
  registered60 : Bool       -- 60 t entered in the registration certificate
  fromProduction : Bool     -- 13 n.º 1
  portOD : Bool             -- origin or destination a national port (11 n.º 3)
  toProcessing : Bool       -- destination concentration/processing units (13 n.º 2)
  inCampaign : Bool         -- during the agricultural campaign

/-- Source: DL 132/2017 [anexo] art. 11 n.º 1 (vigor 2023-07-22). Forest timber, technically prepared, 60 t in the
certificate. n.º 3: listed goods, containment condition, national port origin/destination. n.º 4: purified
terephthalic acid in one 20-ft ISO container. All need ≥ 5 axles and exclusive transport. -/
def art11_60t (h : Haul) : Bool :=
  decide (5 ≤ h.axles) && h.exclusive &&
    ((h.cargo == .lenhosoFlorestal && h.prepared && h.registered60) ||
     (cargo11n3 h.cargo && containment60 h.containment && h.portOD) ||
     (h.cargo == .quimicoPTA && h.containment == .umISO20))

/-- Source: DL 132/2017 [anexo] art. 13 n.º 1 (vigor 2023-07-22). Produce from production, prepared, 60 t in the
certificate; n.º 2: listed goods, containment condition, to processing units, during the campaign except livestock
and feed cereals/oilseeds (all year). ≥ 5 axles, exclusive. -/
def art13_60t (h : Haul) : Bool :=
  decide (5 ≤ h.axles) && h.exclusive && cargo13 h.cargo &&
    ((h.fromProduction && h.prepared && h.registered60) ||
     (containment60 h.containment && h.toProcessing &&
       (h.inCampaign || h.cargo == .pecuaria || h.cargo == .cereaisRacao)))

/-- Source: DL 132/2017 [anexo] art. 13 n.º 4 (vigor 2023-07-22). During campaigns, non-containerised loads in
vehicles not prepared for 60 t may go up to 44 t. -/
def art13_campaign44t (h : Haul) : Bool :=
  h.inCampaign && cargo13 h.cargo && h.containment == .solto && !h.prepared

/-- Source: DL 132/2017 [anexo] art. 11 n.º 1 (vigor 2023-07-22). Special gross ceiling (kg) from art. 11/13, if any. -/
def specialGross (h : Haul) : Option Nat :=
  if art11_60t h || art13_60t h then some 60000
  else if art13_campaign44t h then some 44000 else none

/-! ## Anexo art. 14 — axle ceilings -/

/-- Source: DL 132/2017 [anexo] art. 14 n.º 2 (vigor 2023-07-22). Single axle: non-driven 10 t, driven 12 t
(alínea a) revoked). -/
def singleAxleMax (driven : Bool) : Nat := if driven then 12000 else 10000

/-- Source: DL 132/2017 [anexo] art. 14 n.º 3 (vigor 2023-07-22). Double axle by spacing d, read at cm precision. -/
def doubleAxleMax (dMm : Nat) : Nat :=
  let cm := dMm / 10
  if cm < 100 then 12000 else if cm ≤ 129 then 17000 else if cm ≤ 179 then 19000 else 20000

/-- Source: DL 132/2017 [anexo] art. 14 n.º 3 (vigor 2023-07-22). Literal mm reading: `none` where no band applies. -/
def doubleAxleMaxLiteral (dMm : Nat) : Option Nat :=
  if dMm < 1000 then some 12000
  else if dMm ≤ 1290 then some 17000
  else if 1300 ≤ dMm ∧ dMm ≤ 1790 then some 19000
  else if 1800 ≤ dMm then some 20000 else none

theorem art14_double_literal_gap : doubleAxleMaxLiteral 1295 = none ∧ doubleAxleMaxLiteral 1795 = none := by decide

theorem art14_double_monotone (a b : Nat) (h : a ≤ b) : doubleAxleMax a ≤ doubleAxleMax b := by
  have : a / 10 ≤ b / 10 := Nat.div_le_div_right h
  simp only [doubleAxleMax]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: DL 132/2017 [anexo] art. 14 n.º 4 (vigor 2023-07-22). Triple axle by extreme spacing D: < 2,6 m 21 t,
else 24 t. -/
def tripleAxleMax (dMm : Nat) : Nat := if dMm < 2600 then 21000 else 24000

/-- Source: DL 132/2017 [anexo] art. 14 n.º 5 (vigor 2023-07-22). Axle ceiling for the art. 11/13 regimes: 12 t,
10 t on the motor vehicle's front axle. -/
def specialAxleMax (frontOfMotor : Bool) : Nat := if frontOfMotor then 10000 else 12000

/-- Not a finding: on five axles the limits per axle sum to 58 t, below the 60 t of art. 11/13. Both
are maxima and apply together. -/
theorem art14_five_axles_cannot_reach_60t (a b c d e : Nat)
    (ha : a ≤ specialAxleMax true) (hb : b ≤ specialAxleMax false) (hc : c ≤ specialAxleMax false)
    (hd : d ≤ specialAxleMax false) (he : e ≤ specialAxleMax false) : a + b + c + d + e < 60000 := by
  simp [specialAxleMax] at ha hb hc hd he; omega

/-- On six axles the limits per axle allow the 60 t. -/
theorem art14_six_axles_can_reach_60t :
    60000 ≤ specialAxleMax true + 5 * specialAxleMax false := by decide

/-! ## Anexo art. 15 — towable weight -/

inductive TrailerBrake | semTravao | servico | inercia | continua deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Value fixed by alíneas b)-e) for a motor vehicle
(not a tractor), or `none` if no alínea applies. -/
def motorCap (tara pb : Nat) (brake : TrailerBrake) (offRoad : Bool) : Option Nat :=
  match brake with
  | .semTravao => some (min (tara / 2) 750)
  | .servico | .inercia | .continua =>
      if pb ≤ 3500 then (if offRoad then some (min (3 * pb / 2) 3500) else some pb)
      else match brake with
        | .inercia => some 3500
        | .continua => some (3 * pb / 2)
        | _ => none

/-- Source: DL 132/2017 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Towable weight = least of the technical maximum
(a) and the applicable value of b)-e). -/
def towableMotor (techMax tara pb : Nat) (brake : TrailerBrake) (offRoad : Bool) : Nat :=
  match motorCap tara pb brake offRoad with
  | some c => min techMax c
  | none => techMax

/-- Rejected reading: half the tare always among the values. Then, whenever tare ≤ gross weight (always true),
the value of c) (the gross weight) never binds. -/
theorem art15_universal_halfTare_kills_c (techMax tara pb : Nat) (h : tara ≤ pb) (hp : 0 < pb) :
    min techMax (min (tara / 2) pb) = min techMax (tara / 2) := by
  have : tara / 2 < pb := by omega
  rw [Nat.min_eq_left (Nat.le_of_lt this)]

theorem art15_unbraked_le_750 (techMax tara pb : Nat) (o : Bool) :
    towableMotor techMax tara pb .semTravao o ≤ 750 := by
  simp only [towableMotor, motorCap]; omega

inductive TractorBrake | mecanico | hidraulicoPneumatico deriving DecidableEq, Repr
inductive TractorTrailerBrake | semTravao | inercia | continua | mecanica | hidraulicaPneumatica
  deriving DecidableEq, Repr

/-- Source: DL 132/2017 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Agricultural tractors: 750 kg unbraked; 3 × gross
capped 3500 kg (inertia); 4 × gross (mechanical tractor, continuous trailer; hydraulic/pneumatic tractor, mechanical
trailer); 6 × gross (hydraulic/pneumatic both). -/
def tractorCap (pb : Nat) (tb : TractorBrake) (rb : TractorTrailerBrake) : Option Nat :=
  match rb, tb with
  | .semTravao, _ => some 750
  | .inercia, _ => some (min (3 * pb) 3500)
  | .continua, .mecanico => some (4 * pb)
  | .mecanica, .hidraulicoPneumatico => some (4 * pb)
  | .hidraulicaPneumatica, .hidraulicoPneumatico => some (6 * pb)
  | _, _ => none

/-- Source: DL 132/2017 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Tractor towable weight = least of the technical
maximum and the applicable value. -/
def towableTractor (techMax pb : Nat) (tb : TractorBrake) (rb : TractorTrailerBrake) : Nat :=
  match tractorCap pb tb rb with
  | some c => min techMax c
  | none => techMax

/-- Source: DL 132/2017 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Trailer/semitrailer gross in a combination: its
documented value if ≤ the motor vehicle's towable weight, otherwise the towable weight. -/
def trailerGrossInCombination (trailerDoc towable : Nat) : Nat :=
  if trailerDoc ≤ towable then trailerDoc else towable

theorem art15n3_is_min (a b : Nat) : trailerGrossInCombination a b = min a b := by
  simp only [trailerGrossInCombination]; split <;> omega

/-! ## Anexo art. 16, 17, 18 — Euro-Modular -/

structure EMRequest where
  massKg : Nat
  lengthMm : Nat
  twoO4SemisOnDolly : Bool
  towedO4 : Nat
  maxOptionsPerPosition : Nat
  dangerous : Bool
  portariaCovers : Bool
  loadWithinPlan : Bool
  loadStable : Bool
  insurance : Bool
  routeOk : Bool          -- art. 18
  vehiclesOk : Bool       -- art. 17

/-- Source: DL 132/2017 [anexo] art. 16 n.º 1 (vigor 2026-09-30). Euro-Modular authorisation: ≤ 72 t and ≤ 32 m;
(n.º 2) above 60 t longer than 25,25 m with two O4 semitrailers on a dolly; (n.º 9) ≤ 2 towed O4; (n.º 10) ≤ 3
options per position; (n.º 6) dangerous goods only under portaria; (n.º 11) load within plan; (n.º 12) stable;
(n.º 13) insurance; (n.º 3 with art. 18 n.º 1) route opinion. -/
def emAuthorisable (r : EMRequest) : Bool :=
  decide (r.massKg ≤ 72000) && decide (r.lengthMm ≤ 32000) &&
    (decide (r.massKg ≤ 60000) || (decide (25250 < r.lengthMm) && r.twoO4SemisOnDolly)) &&
    decide (r.towedO4 ≤ 2) && decide (r.maxOptionsPerPosition ≤ 3) &&
    (!r.dangerous || r.portariaCovers) && r.loadWithinPlan && r.loadStable && r.insurance &&
    r.routeOk && r.vehiclesOk

/-- Source: DL 132/2017 [anexo] art. 16 n.º 3 (vigor 2026-09-30). Maximum validity of the authorisation, in months. -/
def emValidityMaxMonths : Nat := 24

theorem art16_heavy_needs_long (r : EMRequest) (h : emAuthorisable r = true) (hm : 60000 < r.massKg) :
    25250 < r.lengthMm := by
  simp only [emAuthorisable, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  omega

/-- Source: DL 132/2017 [anexo] art. 17 n.º 8 (vigor 2026-09-30). Drive-axle load: at least 25 % of the gross (art. 21
n.º 1), or below that if 11,5 t sit on the drive axle (start on 8 % grades). -/
def emDriveAxleOk (driveKg grossKg : Nat) : Bool := decide (grossKg ≤ 4 * driveKg) || decide (11500 ≤ driveKg)

/-- Source: DL 132/2017 [anexo] art. 17 n.º 1 (vigor 2026-09-30). Vehicle requirements: valid registrations (n.º 1),
technical equipment of n.º 2 a)-g), tractor GCW ≥ 40 t (n.º 3), approval of intermediate O4 (n.º 4-5), yellow
beacons (n.º 7), drive axle (n.º 8). -/
def emVehiclesOk (registered techEquip o4Approved beacons : Bool) (tractorGcwKg driveKg grossKg : Nat) : Bool :=
  registered && techEquip && decide (40000 ≤ tractorGcwKg) && o4Approved && beacons && emDriveAxleOk driveKg grossKg

theorem art17_relief_only_above_46t (d g : Nat) (hg : g ≤ 46000) :
    emDriveAxleOk d g = true ↔ g ≤ 4 * d := by
  simp only [emDriveAxleOk, Bool.or_eq_true, decide_eq_true_eq]; omega

/-- Source: DL 132/2017 [anexo] art. 18 n.º 1 (vigor 2026-09-30). Route: favourable opinion of infrastructure
managers; (n.º 2) motorways or separated carriageways; (n.º 3-4) undivided roads only as sole access to loading
points in ports/industrial parks/logistics centres; (n.º 5) above 25,25 m, undivided ≤ 25 km at each end. -/
def emRouteOk (opinion usesUndivided onlyViableAccess pointsInPortsEtc : Bool) (lengthMm startKm endKm : Nat) : Bool :=
  opinion &&
    (!usesUndivided ||
      (onlyViableAccess && pointsInPortsEtc &&
        (decide (lengthMm ≤ 25250) || (decide (startKm ≤ 25) && decide (endKm ≤ 25)))))

/-! ## Anexo art. 20 — other dimensional characteristics -/

/-- Source: DL 132/2017 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Truck-trailer: rear axle of the motor vehicle to
front axle of the trailer ≥ 3,00 m, except M1/N1 motor vehicles, tractors, or O1/O2 trailers. -/
def drawbarGapOk (exempt : Bool) (gapMm : Nat) : Bool := exempt || decide (3000 ≤ gapMm)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Centre of gravity of body+load+passengers ahead of
the rear axle by `aheadMm` (negative = behind): heavy ≥ 5 % of wheelbase; light not behind. -/
def cgOk (heavy : Bool) (aheadMm : Int) (wheelbaseMm : Nat) : Bool :=
  if heavy then decide ((wheelbaseMm : Int) ≤ 20 * aheadMm) else decide (0 ≤ aheadMm)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Body overhang behind the rear axle ≤ 2/3 of the
wheelbase (goods and heavy passenger vehicles), unless special body with IMT authorisation. -/
def overhangOk (overhangMm wheelbaseMm : Nat) (specialAuthorised : Bool) : Bool :=
  specialAuthorised || decide (3 * overhangMm ≤ 2 * wheelbaseMm)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Special bodies: at full lock no part beyond a plane
1200 mm from the side. n.º 5: sideboards ≥ 200 mm. n.º 8: animal-drawn hubs/lanterns ≤ 200 mm beyond each side. -/
def sweepOk (sweepMm : Nat) : Bool := decide (sweepMm ≤ 1200)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 5 (vigor 1900-01-01). Open-body sideboards at least 200 mm high. -/
def sideboardOk (heightMm : Nat) : Bool := decide (200 ≤ heightMm)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 8 (vigor 1900-01-01). Animal-drawn vehicles: hubs and lanterns may
protrude up to 200 mm on each side. -/
def animalHubOk (protrusionMm : Nat) : Bool := decide (protrusionMm ≤ 200)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 9 (vigor 1900-01-01). Dimension plate required for heavy vehicles,
trailers and semitrailers above 3500 kg gross. -/
def plateRequired (grossKg : Nat) : Bool := decide (3500 < grossKg)

/-- Source: DL 132/2017 [anexo] art. 20 n.º 10 (vigor 1900-01-01). Combination length = front-to-coupling of the
motor vehicle + coupling-to-rear of the trailer/semitrailer. -/
def combinationLength (frontToCoupling couplingToRear : Nat) : Nat := frontToCoupling + couplingToRear

/-! ## Anexo art. 21 — other weight characteristics -/

/-- Source: DL 132/2017 [anexo] art. 21 n.º 1 (vigor 2026-09-30). Drive axle(s) carry ≥ 25 % of the gross weight. -/
def driveAxleOk (driveKg grossKg : Nat) : Bool := decide (grossKg ≤ 4 * driveKg)

/-- Source: DL 132/2017 [anexo] art. 21 n.º 2 (vigor 2026-09-30). Front axle ≥ 20 % (one rear axle) or ≥ 15 %
(more rear axles) of the total gross weight. -/
def frontAxleOk (rearAxles frontKg grossKg : Nat) : Bool :=
  if rearAxles ≤ 1 then decide (grossKg ≤ 5 * frontKg) else decide (3 * grossKg ≤ 20 * frontKg)

/-- Source: DL 132/2017 [anexo] art. 21 n.º 3 (vigor 2026-09-30). 4-axle motor vehicles: gross (t) ≤ 5 × extreme-axle
distance (m), i.e. kg ≤ 5 × mm; except open body, concrete mixer, fire-fighting. -/
def fourAxleOk (exempt : Bool) (grossKg extremeMm : Nat) : Bool := exempt || decide (grossKg ≤ 5 * extremeMm)

/-- Source: DL 132/2017 [anexo] art. 10 n.º 2 c) (vigor 2023-07-22). Gross ceiling of a motor vehicle with four or
more axles (other than heavy passenger vehicles): 32 t. -/
def fourAxleCeiling : Nat := 32000

theorem art21_fourAxle_32t_needs_6400mm (m : Nat) :
    fourAxleOk false fourAxleCeiling m = true ↔ 6400 ≤ m := by
  simp only [fourAxleOk, fourAxleCeiling, Bool.false_or, decide_eq_true_eq]; omega

/-- Source: DL 132/2017 [anexo] art. 21 n.º 4 (vigor 2026-09-30). Light goods vehicles with separate cab-chassis:
after bodywork, payload ≥ 10 % of gross. -/
def payloadOk (payloadKg grossKg : Nat) : Bool := decide (grossKg ≤ 10 * payloadKg)

/-! ## Anexo art. 22 — seating capacity -/

/-- Source: DL 132/2017 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Passenger seats on a bench: 400 mm per passenger. -/
def benchSeats (widthMm : Nat) : Nat := widthMm / 400

/-- Source: DL 132/2017 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Front bench: two seats beside the driver only if the
steering-wheel plane is ≥ 1000 mm from the farthest door (and the 400 mm rule holds). -/
def frontPassengers (benchWidthMm steeringToDoorMm : Nat) : Nat :=
  if 1000 ≤ steeringToDoorMm then min 2 (benchSeats benchWidthMm) else min 1 (benchSeats benchWidthMm)

/-- Source: DL 132/2017 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Resultant of passenger weights ahead of the rear axle
by ≥ 5 % of the wheelbase. -/
def seatDistributionOk (aheadMm : Int) (wheelbaseMm : Nat) : Bool := decide ((wheelbaseMm : Int) ≤ 20 * aheadMm)

/-- Source: DL 132/2017 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Mass per seat: 75 kg driver, 68 kg per passenger. -/
def occupantMassKg (passengers : Nat) : Nat := 75 + 68 * passengers

theorem art22_front_three_needs_1000 (w s : Nat) (h : s < 1000) : frontPassengers w s ≤ 1 := by
  simp only [frontPassengers, if_neg (by omega : ¬ 1000 ≤ s)]; omega

end Law.Acts.DL_132_2017.P007
