import Law.Common

/-!
# Varios batch 1918: Portaria 281/2019 art. 11, Portaria 51/2022 arts. 3 to 6, RCM 55-A/2020 (annex)
# arts. 4, 5, 7, 14, 16, 17, 22, DLR 4/1990/M arts. 3, 5, DLR 4/2008/A arts. 2, 3, DLR 25/2008/A art. 3,
# DLR 7/2015/M arts. 6, 7, DLR 25/2021/A art. 4, DL 465/1980 arts. 4 to 7

## Articles formalized
* Portaria 281/2019 art. 11 and DLR 25/2021/A art. 4 (entry into force N days after publication).
* Portaria 51/2022 (commercial fishing, ria de Aveiro): art. 3 (vessel power at most 40 kW, authorised
  pedestrian fishers), art. 4 (dimensional limits of every listed gear and the auxiliaries of n.º 2), art. 5
  (closed seasons for bivalves and annelids, override by despacho, n.º 4 bans), art. 6 (the numeric
  conditions: half of the wet bed, 75 m free channel, 24 h soak, daylight-only foot gathering, camboa zones,
  100 m from bathing beaches, reporting duty of n.º 3).
* RCM 55-A/2020 annex: art. 4 (mandatory telework), art. 5 (closing times in the Lisbon Metropolitan Area),
  art. 7 (two-thirds occupancy of vehicles with more than five seats), art. 14 (20/10 person event limit),
  art. 16 (72 h RT-PCR test, 38 ºC screening, regional airports excluded), art. 17 (restaurants),
  art. 22 (cultural venues).
* DLR 4/1990/M art. 3 (insularity allowance € 662,00 and its update base IAS + 30 %), art. 5 (twelfths).
* DLR 4/2008/A art. 2 (COMPAMID beneficiaries), art. 3 n.ºs 2, 3 (period, minimum 50 % of the regional RMMG);
  DLR 25/2008/A art. 3 (permanent residence, more than 183 days).
* DLR 7/2015/M art. 6 n.º 1 (4 CN ceiling for «detenção caseira»), art. 7 (deadline 2020-03-31).
* DL 465/1980 arts. 4 to 7 (careers: pay letters, entry conditions, years for promotion).

## Modelling choices and readings
* Days are `Nat`; "N dias após / a contar da publicação": the act enters into force on publication + N.
  Publication dates are those of the DB headers (2019-08-30, 2021-08-12).
* Portaria 51/2022 art. 4: lengths in millimetres, weights in grams, counts as `Nat`; "máximo" inclusive,
  "mínimo" inclusive. Art. 4 n.º 1 l): the 70 mm minimum mesh of the central panel is read as applying both
  inside and outside the annex I area; whether the net is in that area is an input (the annex map is not used).
  Gear licensing (arts. 39 ff. of DL 73/2020, not read) is an input.
* Art. 5: the closed seasons of n.º 2 are whole calendar days (0 h of the first to 24 h of the last day);
  the despacho of n.ºs 1 and 3 is a `Bool` input that can add a closure; altering the n.º 2 seasons is
  represented by an override input.
* Art. 6 n.º 1 k): an hourly schedule (`List Bool`, true = net in the water). The literal reading
  ("24 horas consecutivas em cada período de 36 horas") checks the longest consecutive run in every 36-hour
  window; the alternative reading checks the total hours laid in every 36-hour window.
* RCM 55-A/2020 art. 5: times in minutes since midnight; a closing time after midnight (01:00) is 25·60.
  Which category an establishment falls in is an input. Art. 5 n.º 16 makes the article prevail over the rest
  of the regime, so art. 17 n.º 1 d) (closing at 01:00) only governs restaurants through the n.º 2 a) exemption.
* RCM 55-A/2020 art. 14: "em número superior a 20 ou 10" — at most 20 (alert) or 10 (contingency) allowed;
  other situations are outside the article (`none`).
* DLR 4/1990/M art. 5: months of service are full months plus a remainder in days; a remainder of more than
  15 days counts as one month (n.º 3); capped at 12. The allowance is kept exact as `value · months` over 12.
* DLR 4/2008/A art. 2: per-capita income and the regional RMMG are parameters, both in cents per year/month;
  "não ultrapasse" is inclusive. Incapacity grades are in percent. Art. 3 n.º 2: granted in November of year Y,
  in force until 31 October of Y + 1.
* DLR 7/2015/M art. 6: the CN equivalences of annex II and the per-species maxima of annex I are
  "ver documento original" in the DB; they are inputs (CN in thousandths). The 4 CN ceiling is encoded.
* DL 465/1980: "classificação de serviço não inferior a Bom" is a `Bool` input; years are whole years.

## Findings
* `soak_literal_allows_near_continuous` (depends on the reading): by Portaria 51/2022 art. 6 n.º 1
  k) «As redes não podem permanecer caladas por mais de 24 horas consecutivas em cada período de 36
  horas». If the limit is only on the consecutive hours, a net soaked 24 h, lifted for 1 h and
  soaked again 24 h complies, although it is in the water 35 of 36 hours, and the 36-hour period
  adds nothing. If «em cada período de 36 horas» has a use, the other 12 hours are a rest, the net
  can be in the water at most 24 hours in every 36 (`soakOkCumulative`), that schedule is forbidden
  and the defect disappears. For another fishery Portaria 330/2026 art. 5 n.º 1 e) writes the rest
  out: «sendo obrigatório um intervalo mínimo de 12 horas antes de voltarem a ser caladas». The text
  of k) is that of Portaria 437/2023, which is not in the DB.

## Notes (not findings)
* Portaria 51/2022 art. 6 n.º 2 refers to «zonas definidas no artigo 1.º»; art. 1 (read in this session) is the
  object, the zones are in art. 2. Both describe the ria de Aveiro waters, so nothing changes.
* Portaria 51/2022 art. 4 uses «camaroeiro» for two devices: the crab lift net of n.º 1 q) (at most 20 per vessel)
  and the xalavar of n.º 2 (two per vessel). The descriptions differ, so the limits are attached to the device.
* RCM 55-A/2020 art. 5 n.º 3: supermarkets may stay open until 22:00 but cannot sell alcohol from 20:00, so the
  alcohol cut-off is 20:00 for every establishment in the n.º 1 regime (`supermarket_alcohol_cutoff_20h`).
  n.º 6 (24 h establishments reopen at 6:00) and n.º 7 (no opening before 10:00 "em qualquer caso") can both
  apply; the "em qualquer caso" resolves it in favour of 10:00.
* RCM 55-A/2020 art. 7 only covers vehicles with more than five seats: a six-seat vehicle may carry 4 people
  (non-household), a five-seat one 5 (`six_seater_carries_fewer_than_five_seater`). A design cliff.
* DLR 4/2008/A art. 2 n.º 3 and DLR 25/2008/A art. 3 give the same definition of permanent residence
  (both encoded by `permanentResident`).
* DLR 4/1990/M art. 5: a remainder of 15 days adds nothing, 16 days adds a full twelfth (`twelfths_cliff`).

## Left out
Portaria 51/2022 art. 4 n.º 1 n), o) (no dimensions), art. 5 n.º 5 and art. 6 n.º 1 a)-c), f)-j), n.º 2 a), c)
as plain bans by place or manner (encoded only through inputs where they have a number); RCM 55-A/2020 art. 4
n.ºs 4, 5, art. 5 n.ºs 9, 13 to 15, art. 14 n.ºs 2 to 5, art. 16 n.ºs 3, 6, art. 17 n.ºs 2 to 4, art. 22 n.ºs 2, 3
(guidance, competence); DLR 4/2008/A art. 3 n.º 1 (competence); DLR 7/2015/M art. 6 n.º 2 and art. 7 n.º 2
(portaria, opinions); DL 465/1980 art. 6 n.ºs 4, 5, art. 7 n.º 4 (transitions, remissions).
-/

namespace Law.Acts.Varios.P1918

open Law

/-! ## Entry into force -/

/-- Source: Portaria 281/2019 [corpo] art. 11 (vigor 1900-01-01). Enters into force 120 days after publication
(DR of 2019-08-30). -/
def portaria281_2019_inForce : Date := Date.addDays ⟨2019, 8, 30⟩ 120

theorem portaria281_2019_inForce_date : portaria281_2019_inForce = ⟨2019, 12, 28⟩ := by decide

/-- Source: DLR 25/2021/A [decreto] art. 4 (vigor 1900-01-01). Enters into force 30 days after publication
(DR of 2021-08-12). -/
def dlr25_2021_inForce : Date := Date.addDays ⟨2021, 8, 12⟩ 30

theorem dlr25_2021_inForce_date : dlr25_2021_inForce = ⟨2021, 9, 11⟩ := by decide

/-! ## Portaria 51/2022 — fishing in the ria de Aveiro -/

/-- Source: Portaria 51/2022 [decreto] art. 3 (vigor 2023-12-15). Who may fish commercially in the zones:
vessels of total propulsion power at most 40 kW (power in watts), or pedestrian fishers/gatherers authorised by
the DGRM. -/
def mayFish (byVessel : Bool) (powerW : Nat) (dgrmAuthorisedPedestrian : Bool) : Bool :=
  if byVessel then decide (powerW ≤ 40000) else dgrmAuthorisedPedestrian

/-- Source: Portaria 51/2022 [decreto] art. 4 n.º 1 (vigor 2023-12-15). The gears and implements allowed. -/
inductive Gear
  | handLine | minhocada | corrico | espinel | piteira | toneira | galricho | camboa | chinchorro
  | engaco | berbigoeiraSaco | berbigoeiraGrelha | tresmalhoDeriva | tresmalhoFundo | faca | sacho
  | ancinhoMao | camaroeiro
  deriving DecidableEq, Repr

/-- Measured characteristics of a gear (millimetres, grams, counts); fields irrelevant to a gear are ignored. -/
structure GearSpec where
  hooks : Nat := 0            -- hooks per line / per gear / per piteira
  hookOpening : Nat := 0      -- mm
  length : Nat := 0           -- main length (madre, trap, sack, net, rake bar, piteira, ...) in mm
  height : Nat := 0           -- net height / sack height in mm
  mesh : Nat := 0             -- mm
  units : Nat := 0            -- number of gears (per fisher, per vessel, total)
  perTeia : Nat := 0          -- galrichos per teia
  mouth : Nat := 0            -- camboa mouth / camaroeiro ring diameter in mm
  sleeveLength : Nat := 0     -- camboa sleeve / chinchorro wing length in mm
  sleeveHeight : Nat := 0     -- camboa sleeve height in mm
  sleeveMesh : Nat := 0       -- camboa sleeve mesh in mm
  teeth : Nat := 0
  teethLength : Nat := 0      -- mm
  teethSpacing : Nat := 0     -- mm
  pole : Nat := 0             -- pole / handle length in mm
  weight : Nat := 0           -- grams
  gridSpacing : Nat := 0      -- mm
  sackLength : Nat := 0       -- mm (berbigoeira de saco)
  inAnnexIArea : Bool := false
  deriving Repr

/-- Source: Portaria 51/2022 [decreto] art. 4 n.º 1 a) to q) (vigor 2023-12-15). Dimensional limits of each
gear. `n)` and `o)` (knife, sacho) carry no number; `b)` (minhocada) neither. -/
def gearOk : Gear → GearSpec → Bool
  | .handLine, s => s.hooks ≤ 3 && 8 ≤ s.hookOpening
  | .minhocada, _ => true
  | .corrico, s => 8 ≤ s.hookOpening
  | .espinel, s => s.length ≤ 100000 && 8 ≤ s.hookOpening && s.hooks ≤ 80 && s.units ≤ 12
  | .piteira, s => s.length ≤ 250 && s.hooks ≤ 9 && s.units ≤ 2
  | .toneira, s => s.units ≤ 2
  | .galricho, s => s.length ≤ 700 && 20 ≤ s.mesh && s.perTeia ≤ 20 && s.units ≤ 50
  | .camboa, s => s.length ≤ 5000 && s.mouth ≤ 600 && 60 ≤ s.mesh &&
      s.sleeveLength ≤ 10000 && s.sleeveHeight ≤ 1500 && 70 ≤ s.sleeveMesh
  | .chinchorro, s => s.sleeveLength ≤ 25000 && s.length ≤ 5000 && 20 ≤ s.mesh
  | .engaco, s => s.teeth ≤ 5 && s.length ≤ 350 && s.pole ≤ 8000
  -- k) common limits: pole ≤ 14 m, weight ≤ 6 kg; i) and ii) the specific ones
  | .berbigoeiraSaco, s => s.pole ≤ 14000 && s.weight ≤ 6000 && s.length ≤ 1000 && s.teeth ≤ 48 &&
      s.teethLength ≤ 100 && 15 ≤ s.teethSpacing && 35 ≤ s.mesh && s.sackLength ≤ 2500
  | .berbigoeiraGrelha, s => s.pole ≤ 14000 && s.weight ≤ 6000 && s.length ≤ 500 &&
      s.teethLength ≤ 120 && 15 ≤ s.teethSpacing && 16 ≤ s.gridSpacing
  | .tresmalhoDeriva, s =>
      (if s.inAnnexIArea then s.length ≤ 150000 && s.height ≤ 4000
       else s.length ≤ 300000 && s.height ≤ 2000) && 70 ≤ s.mesh && s.units ≤ 1
  -- m) length per panel, up to two "caçadas" of up to eight panels each (units = panels in the longest caçada,
  --    perTeia = number of caçadas)
  | .tresmalhoFundo, s => s.length ≤ 50000 && s.height ≤ 750 && 80 ≤ s.mesh && s.perTeia ≤ 2 && s.units ≤ 8
  | .faca, _ => true
  | .sacho, _ => true
  | .ancinhoMao, s => s.length ≤ 300 && 8 ≤ s.teeth && s.teeth ≤ 10 && s.teethLength ≤ 100 &&
      15 ≤ s.teethSpacing && s.pole ≤ 250
  | .camaroeiro, s => s.mouth ≤ 600 && s.height ≤ 400 && 20 ≤ s.mesh && s.units ≤ 20

/-- Source: Portaria 51/2022 [decreto] art. 4 n.º 1 (vigor 2023-12-15). A gear may be used only if listed,
licensed under DL 73/2020 (input) and within its limits. -/
def gearAllowed (g : Gear) (s : GearSpec) (licensed : Bool) : Bool := licensed && gearOk g s

/-- Source: Portaria 51/2022 [decreto] art. 4 n.º 2 (vigor 2023-12-15). Auxiliaries: bicheiro and xalavar
(mesh at least 20 mm), at most two units of each per vessel. -/
def auxiliaryOk (isXalavar : Bool) (mesh units : Nat) : Bool :=
  units ≤ 2 && (!isXalavar || 20 ≤ mesh)

/-- The drift trammel net inside the annex I area may be twice as high but only half as long. -/
theorem driftNet_annex_tradeoff :
    gearOk .tresmalhoDeriva { length := 300000, height := 2000, mesh := 70, units := 1 } = true ∧
    gearOk .tresmalhoDeriva { length := 300000, height := 2000, mesh := 70, units := 1, inAnnexIArea := true }
      = false ∧
    gearOk .tresmalhoDeriva { length := 150000, height := 4000, mesh := 70, units := 1, inAnnexIArea := true }
      = true := by decide

/-- Species groups with a closed season fixed in art. 5 n.º 2. -/
inductive Species | bivalve | annelid | other
  deriving DecidableEq, Repr

/-- Source: Portaria 51/2022 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Statutory closed seasons:
bivalves (natural banks) 15 July – 31 August; the listed annelids 1 March – 31 July, every year. -/
def statutoryClosed : Species → Date → Bool
  | .bivalve, t => (t.m == 7 && 15 ≤ t.d) || t.m == 8
  | .annelid, t => 3 ≤ t.m && t.m ≤ 7
  | .other, _ => false

/-- Source: Portaria 51/2022 [decreto] art. 5 n.ºs 1 to 4 (vigor 1900-01-01). A species is closed when the
statutory season applies (unless a despacho has altered it: `override = some b`), or a despacho of n.º 1 or
n.º 3 closes it. In a closed period the gear for the species, keeping on board, landing and sale are banned
(n.º 4). -/
def closed (sp : Species) (t : Date) (override : Option Bool) (despachoClosure : Bool) : Bool :=
  (match override with
   | some b => b
   | none => statutoryClosed sp t) || despachoClosure

/-- Both closed seasons cover 15–31 July. -/
theorem closed_seasons_overlap (y d : Nat) (h1 : 15 ≤ d) :
    statutoryClosed .bivalve ⟨y, 7, d⟩ = true ∧ statutoryClosed .annelid ⟨y, 7, d⟩ = true := by
  simp [statutoryClosed]; omega

/-- Source: Portaria 51/2022 [decreto] art. 6 n.º 1 d), e), l), n.º 2 b), d) (vigor 2023-12-15). Numeric
siting conditions: a gear may obstruct at most half of the wet bed (or of each arm/channel); drift gear must leave
a free channel at least 75 m wide on the west side; foot gathering only between sunrise and sunset (minutes);
camboa only in the rio Antuã and rio Velho zone; no fishing in a bathing zone in season less than 100 m from
the beach line (distances in metres). -/
def sitingOk (obstructedWidth bedWidth : Nat) (driftGear : Bool) (freeChannelWest : Nat)
    (footGathering : Bool) (minute sunrise sunset : Nat) (isCamboa inAntuaOrVelho : Bool)
    (bathingZoneInSeason : Bool) (distanceToBeach : Nat) : Bool :=
  2 * obstructedWidth ≤ bedWidth &&
  (!driftGear || 75 ≤ freeChannelWest) &&
  (!footGathering || (sunrise ≤ minute && minute ≤ sunset)) &&
  (!isCamboa || inAntuaOrVelho) &&
  (!bathingZoneInSeason || 100 ≤ distanceToBeach)

/-- Longest run of consecutive `true`s. -/
def maxRun : List Bool → Nat
  | l => (l.foldl (fun (p : Nat × Nat) b => if b then (p.1 + 1, max p.2 (p.1 + 1)) else (0, p.2)) (0, 0)).2

/-- All windows of 36 consecutive hours (the whole list if shorter). -/
def windows36 (l : List Bool) : List (List Bool) :=
  if l.length ≤ 36 then [l] else (List.range (l.length - 35)).map (fun i => (l.drop i).take 36)

/-- Source: Portaria 51/2022 [decreto] art. 6 n.º 1 k) (vigor 2023-12-15). Literal reading: in every 36-hour
period no net stays in the water more than 24 consecutive hours. -/
def soakOkLiteral (l : List Bool) : Bool := (windows36 l).all (fun w => maxRun w ≤ 24)

/-- Source: Portaria 51/2022 [decreto] art. 6 n.º 1 k) (vigor 2023-12-15). Alternative (cumulative) reading:
at most 24 hours in the water in every 36-hour period. -/
def soakOkCumulative (l : List Bool) : Bool := (windows36 l).all (fun w => w.count true ≤ 24)

/-- Finding (depends on the reading): 24 h in, 1 h out, 24 h in passes if only the consecutive hours
are limited. There is no defect if the net can soak at most 24 hours in every 36: the schedule
fails. -/
theorem soak_literal_allows_near_continuous :
    let s := List.replicate 24 true ++ [false] ++ List.replicate 24 true
    soakOkLiteral s = true ∧ soakOkCumulative s = false := by decide

/-- Source: Portaria 51/2022 [decreto] art. 6 n.º 3 (vigor 2023-12-15). The harbour master must be told
immediately when force majeure prevents compliance with n.º 1 k), or when gear is abandoned in the water. -/
def mustNotifyCapitania (forceMajeurePreventsSoakLimit gearAbandoned : Bool) : Bool :=
  forceMajeurePreventsSoakLimit || gearAbandoned

/-! ## RCM 55-A/2020 (annex) — COVID-19 regime -/

/-- Source: RCM 55-A/2020 [anexo] art. 4 n.ºs 2, 3 (vigor 1900-01-01). Telework is mandatory, whenever the
functions allow it: on the worker's request if immunocompromised/chronically ill under DL 10-A/2020 art. 25-A
(with medical certificate) or disabled with incapacity of at least 60 %; regardless of request when the premises
do not allow compliance with DGS/ACT guidance. -/
def teleworkMandatory (functionsAllow requested certifiedVulnerable : Bool) (incapacityPct : Nat)
    (premisesNonCompliant : Bool) : Bool :=
  functionsAllow &&
    ((requested && (certifiedVulnerable || decide (60 ≤ incapacityPct))) || premisesNonCompliant)

/-- Establishment categories in the Lisbon Metropolitan Area (art. 5). -/
inductive AmlEst
  | retailOrService          -- n.º 1 general rule (incl. shopping centres and art. 25 ones)
  | exempt                   -- n.º 2 a)-f), h): not bound by the 20:00 closing
  | rentACar                 -- n.º 2 g)
  | supermarket              -- n.º 3
  | fuelStation              -- n.ºs 4, 5
  deriving DecidableEq, Repr

/-- Source: RCM 55-A/2020 [anexo] art. 5 n.ºs 1 to 4 (vigor 1900-01-01). Closing time (minutes since midnight
of the day of opening; `none` = not bound by this article). Rent-a-car may close at 01:00 (25·60) and reopen at
06:00. Fuel stations may close at 22:00 or keep only fuel sales afterwards (n.º 5). -/
def amlClosing : AmlEst → Option Nat
  | .retailOrService => some (20 * 60)
  | .exempt => none
  | .rentACar => none
  | .supermarket => some (22 * 60)
  | .fuelStation => some (22 * 60)

/-- Source: RCM 55-A/2020 [anexo] art. 5 n.ºs 3, 10 (vigor 1900-01-01). Alcohol sale allowed at minute `t`
for supermarkets (not between 20:00 and 22:00, nor after closing) and never at fuel stations / service areas. -/
def amlAlcoholSaleAllowed (e : AmlEst) (t : Nat) : Bool :=
  match e with
  | .fuelStation => false
  | .supermarket => t < 20 * 60
  | .retailOrService => t < 20 * 60
  | _ => true

theorem supermarket_alcohol_cutoff_20h (t : Nat) :
    amlAlcoholSaleAllowed .supermarket t = amlAlcoholSaleAllowed .retailOrService t := rfl

/-- Source: RCM 55-A/2020 [anexo] art. 5 n.ºs 6 to 8 (vigor 1900-01-01). Earliest opening (minutes): 10:00 for
establishments that resumed under the listed RCMs or under this regime, unless in the n.º 8 list; otherwise
06:00 for those habitually open 24 h and forced to close at 20:00; `none` = no rule here. -/
def amlEarliestOpening (resumedUnderListedRcm inN8List habitually24h : Bool) : Option Nat :=
  if resumedUnderListedRcm && !inN8List then some (10 * 60)
  else if habitually24h then some (6 * 60) else none

/-- Source: RCM 55-A/2020 [anexo] art. 5 n.ºs 11, 12 (vigor 1900-01-01). Drinking alcohol in public outdoor
spaces is banned, except on licensed restaurant/bar terraces; after 20:00 only with a meal. -/
def amlOutdoorDrinkingAllowed (licensedTerrace withMeal : Bool) (t : Nat) : Bool :=
  licensedTerrace && (t ≤ 20 * 60 || withMeal)

/-- Source: RCM 55-A/2020 [anexo] art. 7 (vigor 1900-01-01). Private vehicles with more than five seats may
carry at most two thirds of their capacity, unless all occupants are of the same household. -/
def vehicleOccupancyOk (seats occupants : Nat) (sameHousehold : Bool) : Bool :=
  sameHousehold || seats ≤ 5 || 3 * occupants ≤ 2 * seats

theorem six_seater_carries_fewer_than_five_seater :
    vehicleOccupancyOk 5 5 false = true ∧ vehicleOccupancyOk 6 5 false = false ∧
    vehicleOccupancyOk 6 4 false = true := by decide

/-- Declared situation at the place of an event. -/
inductive Situation | alerta | contingencia | other
  deriving DecidableEq, Repr

/-- Source: RCM 55-A/2020 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Maximum gathering: 20 under alert, 10 under
contingency (unless same household); `none` = article silent. -/
def eventLimit : Situation → Option Nat
  | .alerta => some 20
  | .contingencia => some 10
  | .other => none

/-- Source: RCM 55-A/2020 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Whether an event may be held (DGS
guidance events of n.º 2 and joint ministerial authorisations of n.º 5 are an input `specialRegime`). -/
def eventAllowed (s : Situation) (people : Nat) (sameHousehold specialRegime : Bool) : Bool :=
  sameHousehold || specialRegime ||
    match eventLimit s with
    | some n => decide (people ≤ n)
    | none => true

/-- Source: RCM 55-A/2020 [anexo] art. 16 n.ºs 1, 2 (vigor 1900-01-01). Passenger from a listed country:
boarding allowed with a negative RT-PCR taken within the 72 h before boarding (`hoursBefore`); without it,
nationals, legal residents and diplomats are tested on arrival at their own expense, others are refused. -/
inductive ArrivalOutcome | board | testOnArrival | refused
  deriving DecidableEq, Repr

def arrivalOutcome (fromListedCountry : Bool) (negativeTest : Bool) (hoursBefore : Nat)
    (nationalResidentOrDiplomat : Bool) : ArrivalOutcome :=
  if !fromListedCountry || (negativeTest && hoursBefore ≤ 72) then .board
  else if nationalResidentOrDiplomat then .testOnArrival else .refused

/-- Source: RCM 55-A/2020 [anexo] art. 16 n.ºs 4, 5, 8 (vigor 1900-01-01). Temperature screening on arrival
(tenths of ºC): at 38.0 ºC or more the passenger goes to re-measurement; not applied at the airports of the
Azores and Madeira. -/
def needsRemeasurement (regionalAirport : Bool) (tempTenths : Nat) : Bool :=
  !regionalAirport && 380 ≤ tempTenths

/-- Source: RCM 55-A/2020 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Restaurant may operate at minute `t`
(25·60 = 01:00 of the next day): DGS rules and booking (inputs); indoor occupancy at most 50 % of capacity, or
barriers between facing clients and 1.5 m (1500 mm) between tables; no new admissions from 00:00; closed at
01:00. -/
def restaurantOk (dgsRules booking : Bool) (occupancy capacity : Nat) (barriers : Bool) (tableGapMm : Nat)
    (t : Nat) (newAdmission : Bool) : Bool :=
  dgsRules && booking &&
  (2 * occupancy ≤ capacity || (barriers && 1500 ≤ tableGapMm)) &&
  t < 25 * 60 && (!newAdmission || t < 24 * 60)

/-- Source: RCM 55-A/2020 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Cultural venues: indoors one empty seat
between non-cohabiting spectators (staggered rows) and at least 2 m from the stage; outdoors identified seats
1.5 m apart and 2 m from the stage (distances in mm); other conditions are inputs. -/
def culturalOk (outdoor : Bool) (seatGapRespected : Bool) (spacingMm stageGapMm : Nat) (hasStage : Bool)
    (otherConditions : Bool) : Bool :=
  otherConditions && (!hasStage || 2000 ≤ stageGapMm) &&
  (if outdoor then 1500 ≤ spacingMm else seatGapRespected)

/-! ## DLR 4/1990/M — Madeira insularity allowance -/

/-- Source: DLR 4/1990/M [corpo] art. 3 n.º 1 (vigor 2024-07-30). Insularity allowance € 662,00 (cents). -/
def insularityAllowance : Cents := 66200

/-- Source: DLR 4/1990/M [corpo] art. 3 n.º 4 (vigor 2024-07-30). Update base: IAS plus the 30 % insularity
over-cost (exact, in 10⁻⁵ cent: IAS × 130 %). -/
def insularityUpdateBase (ias : Cents) : Int := scaled ias 130000

/-- Source: DLR 4/1990/M [corpo] art. 5 n.ºs 2, 3 (vigor 2025-07-03). Number of twelfths: complete months of
service, plus one if the remaining days exceed 15, at most 12. -/
def twelfths (fullMonths remDays : Nat) : Nat := min 12 (fullMonths + if 15 < remDays then 1 else 0)

/-- Source: DLR 4/1990/M [corpo] art. 5 n.ºs 1, 2 (vigor 2025-07-03). Allowance numerator over 12 (exact):
proportional in the listed cases, full otherwise. -/
def allowanceTimes12 (value : Cents) (proportionalCase : Bool) (fullMonths remDays : Nat) : Int :=
  if proportionalCase then value * (twelfths fullMonths remDays : Int) else value * 12

/-- The proportional allowance never exceeds the full one. -/
theorem proportional_le_full (v : Cents) (hv : 0 ≤ v) (b : Bool) (m r : Nat) :
    allowanceTimes12 v b m r ≤ allowanceTimes12 v false m r := by
  unfold allowanceTimes12 twelfths
  cases b <;> simp
  have h : ((min 12 (m + if 15 < r then 1 else 0) : Nat) : Int) ≤ 12 := by
    have := Nat.min_le_left 12 (m + if 15 < r then 1 else 0); omega
  exact Int.mul_le_mul_of_nonneg_left h hv

theorem twelfths_cliff (m : Nat) (h : m < 12) : twelfths m 15 = m ∧ twelfths m 16 = m + 1 := by
  unfold twelfths; simp; omega

/-- Cases of art. 5 n.º 1. -/
inductive PropCase | admission | cessation | suspension | officeStartLoss | officeEndRegain | mobility
  | integration
  deriving DecidableEq, Repr

/-- Source: DLR 4/1990/M [corpo] art. 5 n.º 1 c), n.º 4 (vigor 2025-07-03). Suspension counts only if not for
illness; the proportional part is paid with the last salary, except on admission and on regaining the right at
the end of office. -/
def paidWithLastSalary : PropCase → Bool
  | .admission => false
  | .officeEndRegain => false
  | _ => true

def suspensionProportional (byWorker illness : Bool) : Bool := byWorker && !illness

/-! ## DLR 4/2008/A, DLR 25/2008/A — COMPAMID, permanent residence -/

/-- Source: DLR 4/2008/A [corpo] art. 2 n.º 3 (vigor 2022-01-01). Permanent residence: residence in the Azores
or more than 183 days there, habitual residence and tax registration there. Same definition in
Source: DLR 25/2008/A [corpo] art. 3 (vigor 1900-01-01). -/
def permanentResident (residesInRegion : Bool) (daysInRegion : Nat) (habitualResidenceThere taxRegisteredThere : Bool) :
    Bool :=
  (residesInRegion || 183 < daysInRegion) && habitualResidenceThere && taxRegisteredThere

/-- Source: DLR 4/2008/A [corpo] art. 2 n.ºs 1, 2, 4 (vigor 2022-01-01). COMPAMID beneficiary: pensioner,
permanent resident, aged 65 or more, or holder of the PSI with multi-use incapacity at least 80 % (or a former
social pension holder moved to the PSI without the certificate, n.º 4), or of an invalidity pension; annual
per-capita income (including a de facto partner, n.º 2) at most 14 × the regional RMMG. -/
def compamidEligible (pensioner resident : Bool) (age : Nat) (psi : Bool) (incapacityPct : Nat)
    (psiFromSocialPensionNoCert invalidityPension : Bool) (perCapitaIncome rmmg : Cents) : Bool :=
  pensioner && resident &&
  (decide (65 ≤ age) || (psi && decide (80 ≤ incapacityPct)) || psiFromSocialPensionNoCert || invalidityPension) &&
  decide (perCapitaIncome ≤ 14 * rmmg)

/-- Source: DLR 4/2008/A [corpo] art. 3 n.º 3 (vigor 2022-01-01). Minimum COMPAMID: 50 % of the regional RMMG
(exact, 10⁻⁵ cent). -/
def compamidMin (rmmg : Cents) : Int := scaled rmmg 50000

/-- Source: DLR 4/2008/A [corpo] art. 3 n.º 2 (vigor 2022-01-01). The COMPAMID granted in November of year `y`
is in force until October of `y + 1`. -/
def compamidInForce (y : Nat) (t : Date) : Bool :=
  decide ((⟨y, 11, 1⟩ : Date) ≤ t) && decide (t ≤ (⟨y + 1, 10, 31⟩ : Date))

/-- Age is not required for a PSI holder with 80 % incapacity. -/
theorem psi_any_age (r : Cents) (h : 0 ≤ r) :
    compamidEligible true true 20 true 80 false false 0 r = true := by
  unfold Cents at *
  simp [compamidEligible]; exact Int.mul_nonneg (by decide) h

/-! ## DLR 7/2015/M — livestock -/

/-- Source: DLR 7/2015/M [decreto] art. 6 n.º 1 (vigor 2019-09-11). «Detenção caseira»: total livestock units
per installation at most 4 CN (CN in thousandths, from the annex II table given as input) and each species
within its annex I maximum (input). -/
def detencaoCaseiraOk (cnPerAnimal : List (Nat × Nat)) (withinSpeciesMax : Bool) : Bool :=
  withinSpeciesMax && (cnPerAnimal.foldl (fun acc p => acc + p.1 * p.2) 0) ≤ 4000

/-- Source: DLR 7/2015/M [decreto] art. 7 n.º 1 (vigor 2019-09-11). Activities already licensed without a valid
title, consistent with land-use plans, had until 2020-03-31 to update registration and apply for legalisation. -/
def legalisationInTime (consistentWithPlans : Bool) (applied : Date) : Bool :=
  consistentWithPlans && decide (applied ≤ (⟨2020, 3, 31⟩ : Date))

/-! ## DL 465/1980 — careers -/

inductive Cat | second | first | principal
  deriving DecidableEq, Repr

inductive Career | tesoureiro | secretarioRecepcionista | auxiliarTecnico | fiscalObras
  deriving DecidableEq, Repr

/-- Source: DL 465/1980 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Tesoureiro: H, I, J.
Source: DL 465/1980 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Secretário-recepcionista: J, L, M.
Source: DL 465/1980 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Auxiliar técnico administrativo: N, Q, S.
Source: DL 465/1980 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Fiscal de obras (públicas): L, N, P. -/
def letter : Career → Cat → Char
  | .tesoureiro, .principal => 'H' | .tesoureiro, .first => 'I' | .tesoureiro, .second => 'J'
  | .secretarioRecepcionista, .principal => 'J' | .secretarioRecepcionista, .first => 'L'
  | .secretarioRecepcionista, .second => 'M'
  | .auxiliarTecnico, .principal => 'N' | .auxiliarTecnico, .first => 'Q' | .auxiliarTecnico, .second => 'S'
  | .fiscalObras, .principal => 'L' | .fiscalObras, .first => 'N' | .fiscalObras, .second => 'P'

/-- Source: DL 465/1980 [corpo] art. 4 n.º 3 (vigor 1900-01-01). 5 years.
Source: DL 465/1980 [corpo] art. 5 n.º 3 (vigor 1900-01-01). 3 years.
Source: DL 465/1980 [corpo] art. 6 n.º 3 (vigor 1900-01-01). 5 years.
Source: DL 465/1980 [corpo] art. 7 n.º 3 (vigor 1900-01-01). 3 years.
Minimum years in the category below for promotion. -/
def promotionYears : Career → Nat
  | .tesoureiro => 5 | .secretarioRecepcionista => 3 | .auxiliarTecnico => 5 | .fiscalObras => 3

/-- Source: DL 465/1980 [corpo] art. 4 n.ºs 3, 4 (vigor 1900-01-01). Promotion: minimum years in the
category immediately below and service rating not below Bom; art. 4 does not apply to the Fazenda Pública
treasuries. -/
def mayPromote (c : Career) (years : Nat) (atLeastBom : Bool) (fazendaPublica : Bool := false) : Bool :=
  !(c == .tesoureiro && fazendaPublica) && decide (promotionYears c ≤ years) && atLeastBom

/-- Source: DL 465/1980 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Entry as tesoureiro: segundo-oficial with the
general secondary course and at least 3 years in that category.
Source: DL 465/1980 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Secretary: course, filing and typing (inputs).
Source: DL 465/1980 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Auxiliary: compulsory schooling and training.
Source: DL 465/1980 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Fiscal: skilled or semi-skilled worker of the area,
compulsory schooling, at least 4 years of practice. -/
def mayEnter : Career → (qualifications : Bool) → (yearsPrior : Nat) → Bool
  | .tesoureiro, q, y => q && decide (3 ≤ y)
  | .secretarioRecepcionista, q, _ => q
  | .auxiliarTecnico, q, _ => q
  | .fiscalObras, q, y => q && decide (4 ≤ y)

/-- Minimum years from 2.ª classe to principal: 10 for tesoureiro and auxiliary, 6 for the other two. -/
theorem years_to_principal :
    2 * promotionYears .tesoureiro = 10 ∧ 2 * promotionYears .auxiliarTecnico = 10 ∧
    2 * promotionYears .secretarioRecepcionista = 6 ∧ 2 * promotionYears .fiscalObras = 6 := by decide

/-- The tesoureiro de 2.ª classe sits at the same letter as the secretário-recepcionista principal. -/
theorem tesoureiro_second_eq_secretary_principal :
    letter .tesoureiro .second = letter .secretarioRecepcionista .principal := rfl

end Law.Acts.Varios.P1918
