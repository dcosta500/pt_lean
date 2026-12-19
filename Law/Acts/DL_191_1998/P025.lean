import Law.Common

/-!
# DL 191/1998 (meios de salvação), decreto arts. 2, 7, 9, 9-B, 12, 16, 18, 19, 20, 23 and
# Regulamento (anexo n.º 1) arts. 3, 4, 7, 9, 10, 12, 15, 18, 20, 22, 23, 28, 31, 33

## Articles formalized
* decreto 2: the computable definitions: passenger vessel (> 12 passengers, h), new/existing vessel (keel laid after
  the entry into force, f/g), "comprimento" (the larger of 96 % of the waterline length and stem-to-rudder-axis, o).
* decreto 7: type-approval certificate valid five years from issue, lost if the equipment stops matching the prototype.
* decreto 9: safety plan required on passenger vessels and vessels longer than 24 m, posted where accessible.
* decreto 9-B: emergency instructions required on passenger vessels and propelled vessels of GT >= 100; posting places
  and contents (item a) only "se relevante").
* decreto 12: who must carry maintenance instructions; monthly training per crew member; extra familiarisation drill
  when more than 25 % of the crew is replaced at once; launching falls renewed at most every five years; weekly engine
  run of at least three minutes ahead and astern.
* decreto 16: coimas revert 60 % to the State and 40 % to the entidade autuante.
* decreto 18, 19, 20: coima frames (500-3500, 250-2500, 125-1250, 50-750 euros).
* decreto 23: entry into force 30 days after publication (1998-07-10), i.e. 1998-08-09.
* anexo 3, 15 (cargo ships) and 9 (passenger ships): number of rescue boats and the < 24 m exemption.
* anexo 4: smoke signals for >= 24 m / >= 45 m, buoy line length (two readings), lifejackets, immersion suits and
  thermal aids (n.ºs 6-10).
* anexo 7: survival craft capacity of passenger ships (30 % lifeboats + rafts to 100 %, plus 25 % rafts; or the
  110 %/100 % raft alternative for GT < 500 or < 200 persons).
* anexo 10, 20: adult lifejackets 100 %, child lifejackets 10 %; lights on new vessels' jackets; suits for the
  rescue-boat crew.
* anexo 12, 18: line-throwing appliance for ships of length >= 24 m.
* anexo 22, 23: small cargo ships (subcapítulo 5): rafts for all (rigid floats inside port bars), exemptions;
  buoys and jackets.
* anexo 28, 31, 33: ocean and coastal tugs: buoys, jackets, suits/thermal aids, rafts.

## Modelling choices and readings
* Counts are `Nat`. Lengths and heights are in hundredths of a millimetre (`LenH`) so that the 96 % of art. 2 o) is
  exact; `m * 100000` is `m` metres.
* Percent capacity rules are encoded without division: "capacidade para pelo menos 30 %" is `100 * cap >= 30 * n`.
* "Possuir bóias / coletes / fatos para X" is read as "at least X".
* Judgment facts ("número suficiente", "capacidade de manobra suficiente", "se relevante", uniform distribution,
  whether equipment matches the prototype) are `Bool` inputs.
* decreto 2 f): "posterior à data da entrada em vigor" is strict: a keel laid on 1998-08-09 makes an existing vessel.
* decreto 7: "cinco anos contados a partir da data de emissão" — valid from the issue date up to (excluding) the same
  calendar day five years later. The DGPNTM declaration of n.º 3 is procedural; loss of validity (n.º 2) is modelled
  as taking effect on non-conformity.
* anexo 4 n.º 4: «de comprimento igual a duas vezes a altura de colocação ... ou igual a 30 m, se este comprimento for
  superior a 30 m». Read literally, "este comprimento" is twice the height, which gives min(2h, 30 m) (`lineLiteral`);
  the other reading is a 30 m floor, max(2h, 30 m) (`lineFloor`). `line_readings_differ` shows they agree only when
  2h = 30 m. The literal reading is used; the text is ambiguous, so this is a note, not a finding.
* anexo 4 n.ºs 6-9: the suits of n.º 7 count towards n.º 6 (n.º 9), so the suit requirement is max(n.º 6, n.º 7).
  Thermal aids are owed for lifeboat occupants without a suit; the number of suits allocated to them is an input.
* anexo 7: compliance is (n.º 1 and n.º 2) or (eligible for n.º 3 and n.º 3).

## Findings
None.

## Notes
* decreto 20 n.º 1 f) punishes sailing with liferafts or hydrostatic release units «não inspeccionados, violando o
  disposto no n.º 5 do artigo 12.º»; their servicing periodicity is in art. 12 n.º 7, while n.º 5 is the weekly
  inspection of survival craft. The conduct described in f) still applies by its own words, so this is a stale
  cross-reference (probably renumbering), not a gap.
* decreto 16 n.º 1 names the DGPNTM and n.º 2 the IPTM, I. P. (successor bodies in different amendments); art. 7 n.º 3
  likewise keeps DGPNTM. No effect on the rules.
* decreto 9 uses "superior a 24 m" while anexo 12/18 use "igual ou superior a 24 m": a cargo ship of exactly 24 m needs
  a line-throwing appliance but no safety plan (`exactly_24m_cargo`). Threshold choice, no inconsistency.
* anexo 4 n.ºs 2 and 3 both demand "duas" smoke-signal buoys; n.º 3 adds only the bridge release for >= 45 m
  (`smoke_count_same_45`). anexo 4 n.ºs 9 and 10 cite "n.os 7 e 8" for suits, but n.º 8 requires none (it only
  exempts); harmless drafting slip.
* anexo 3 (subcapítulo 1) and anexo 15 (subcapítulo 3) differ only by condition c) of the < 24 m exemption and by the
  lifeboat substitution of 15 n.º 3; they govern different subcapítulos (`exempt15_implies_exempt3`).
* anexo 7 n.º 3 is open to "GT < 500 **ou** < 200 persons", so a large ship carrying fewer than 200 persons may use
  the raft-only alternative, which needs 110 % total capacity against 125 % under n.ºs 1-2 (`main_route_125`).

## Left out
The missing buoy tables of anexo 4 n.º 1, 10 n.º 1 and 20 n.º 1 ("ver documento original"); technical requirements
of the referenced chapters/articles (14-16, 24, 74, 75, 80, 82, 152) and of the Convention; decreto 12 n.º 7
periodicity (in DL 103/95, not read); decreto 16 n.ºs 1-2 (competence); the remaining definitions of decreto 2
(descriptive).
-/

namespace Law.Acts.DL_191_1998.P025

open Law

/-- Length/height unit: hundredths of a millimetre. -/
abbrev LenH := Nat

/-- `m` metres in `LenH`. -/
def metres (m : Nat) : LenH := m * 100000

/-! ## Decreto art. 23 and art. 2 -/

/-- Publication date of DL 191/98 (Diário da República n.º 157/1998, Série I-A de 1998-07-10). -/
def publication : Date := ⟨1998, 7, 10⟩

/-- Source: DL 191/1998 [decreto] art. 23 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 30

theorem entryIntoForce_eq : entryIntoForce = ⟨1998, 8, 9⟩ := by decide +kernel

/-- Source: DL 191/1998 [decreto] art. 2 n.º 1 h) (vigor 2011-01-23). Passenger vessel: carries more than 12 passengers. -/
def isPassengerVessel (passengers : Nat) : Bool := passengers > 12

/-- Source: DL 191/1998 [decreto] art. 2 n.º 1 f) (vigor 2011-01-23). New vessel: keel laid (or equivalent stage)
strictly after the entry into force; otherwise existing (g). -/
def isNewVessel (keelLaid : Date) : Bool := decide (entryIntoForce < keelLaid)

theorem keel_on_entry_day_is_existing : isNewVessel ⟨1998, 8, 9⟩ = false := by decide +kernel

/-- Measurements for art. 2 o). -/
structure LengthData where
  /-- total length on the waterline at 85 % of the least moulded depth -/
  waterlineTotal : LenH
  /-- fore side of stem to the axis of the rudder stock on that waterline -/
  stemToRudder : LenH

/-- Source: DL 191/1998 [decreto] art. 2 n.º 1 o) (vigor 2011-01-23). "Comprimento", times 100 (exact):
the larger of 96 % of the waterline total length and the stem-to-rudder-axis length. -/
def length100 (d : LengthData) : Nat := max (96 * d.waterlineTotal) (100 * d.stemToRudder)

/-- `length >= m` metres. -/
def lengthGe (d : LengthData) (m : Nat) : Bool := length100 d ≥ 100 * metres m
/-- `length > m` metres. -/
def lengthGt (d : LengthData) (m : Nat) : Bool := length100 d > 100 * metres m

theorem length_ge_96pct (d : LengthData) : 96 * d.waterlineTotal ≤ length100 d := Nat.le_max_left _ _

/-! ## Decreto art. 7 -/

/-- Source: DL 191/1998 [decreto] art. 7 n.ºs 1-2 (vigor 1900-01-01). A type-approval certificate is valid for five
years from its issue date and loses validity if the equipment no longer matches the approved prototype. -/
def certificateValid (issue today : Date) (matchesPrototype : Bool) : Bool :=
  decide (issue ≤ today) && decide (today < ⟨issue.y + 5, issue.m, issue.d⟩) && matchesPrototype

theorem certificate_invalid_after_five_years (issue today : Date) (b : Bool)
    (h : ¬ today < ⟨issue.y + 5, issue.m, issue.d⟩) : certificateValid issue today b = false := by
  simp [certificateValid, h]

/-! ## Decreto art. 9 and 9-B -/

/-- Source: DL 191/1998 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A DGPNTM-approved safety plan is required on
passenger vessels and on vessels longer than 24 m. -/
def safetyPlanRequired (passengers : Nat) (d : LengthData) : Bool :=
  isPassengerVessel passengers || lengthGt d 24

/-- Source: DL 191/1998 [decreto] art. 9 n.ºs 1-2 (vigor 1900-01-01). Compliance: if required, the plan is on board,
approved, contains the three items and is posted in accessible places. -/
def safetyPlanCompliant (passengers : Nat) (d : LengthData)
    (onBoardApproved hasLocations hasExits hasSignage postedAccessible : Bool) : Bool :=
  !safetyPlanRequired passengers d ||
    (onBoardApproved && hasLocations && hasExits && hasSignage && postedAccessible)

/-- Source: DL 191/1998 [decreto] art. 9-B n.º 1 (vigor 2011-01-23). Emergency instructions for non-passengers are
required on passenger vessels and on propelled vessels of gross tonnage >= 100. -/
def emergencyInstructionsRequired (passengers gt : Nat) (propelled : Bool) : Bool :=
  isPassengerVessel passengers || (propelled && gt ≥ 100)

/-- Contents of the muster list / emergency instructions (art. 9-B n.º 2 a)-h)). -/
structure MusterList where
  postedBridge : Bool
  postedEngineRoom : Bool
  postedAccommodation : Bool
  alarmSignals : Bool
  closingOpenings : Bool
  fireFighting : Bool
  damageControl : Bool
  survivalCraft : Bool
  communications : Bool
  passengerControl : Bool
  maintenanceResponsible : Bool

/-- Source: DL 191/1998 [decreto] art. 9-B n.º 2 (vigor 2011-01-23). Posting in bridge, engine room and
accommodation, and items a)-h); item a) only when relevant for the vessel (judgment input). -/
def musterListCompliant (alarmRelevant : Bool) (m : MusterList) : Bool :=
  m.postedBridge && m.postedEngineRoom && m.postedAccommodation &&
  (!alarmRelevant || m.alarmSignals) && m.closingOpenings && m.fireFighting && m.damageControl &&
  m.survivalCraft && m.communications && m.passengerControl && m.maintenanceResponsible

/-! ## Decreto art. 12 -/

/-- Source: DL 191/1998 [decreto] art. 12 n.ºs 1-2 (vigor 2011-01-23). Vessels that must carry maintenance
instructions and keep a training programme: passenger vessels and propelled vessels of GT >= 100. -/
def maintenanceInstructionsRequired (passengers gt : Nat) (propelled : Bool) : Bool :=
  isPassengerVessel passengers || (propelled && gt ≥ 100)

theorem art12_same_scope_as_9B (p g : Nat) (pr : Bool) :
    maintenanceInstructionsRequired p g pr = emergencyInstructionsRequired p g pr := rfl

/-- Source: DL 191/1998 [decreto] art. 12 n.º 3 a) (vigor 2011-01-23). Each crew member takes part in at least one
drill of the programme every month. -/
def monthlyTrainingOk (drillsThisMonth : Nat) : Bool := drillsThisMonth ≥ 1

/-- Source: DL 191/1998 [decreto] art. 12 n.º 3 b) (vigor 2011-01-23). An extra familiarisation drill before the
voyage is owed when more than 25 % of the crew is replaced simultaneously. -/
def familiarisationDrillRequired (crew replacedAtOnce : Nat) : Bool := 100 * replacedAtOnce > 25 * crew

theorem quarter_replaced_no_drill (k : Nat) : familiarisationDrillRequired (4 * k) k = false := by
  simp [familiarisationDrillRequired]; omega

/-- Source: DL 191/1998 [decreto] art. 12 n.º 4 (vigor 2011-01-23). Launching-appliance falls are renewed at intervals
not exceeding five years (here in months: at most 60). -/
def fallsRenewalOk (monthsSinceRenewal : Nat) : Bool := monthsSinceRenewal ≤ 5 * 12

/-- Source: DL 191/1998 [decreto] art. 12 n.º 5 a) (vigor 2011-01-23). Weekly engine run of lifeboats and rescue boats:
at least three minutes ahead and astern, at most seven days between tests. -/
def weeklyEngineTestOk (minutesAhead minutesAstern daysSinceLast : Nat) : Bool :=
  minutesAhead ≥ 3 && minutesAstern ≥ 3 && daysSinceLast ≤ 7

/-! ## Decreto art. 16, 18, 19, 20 -/

/-- Source: DL 191/1998 [decreto] art. 16 n.º 3 (vigor 2011-01-23). Revenue from coimas: 60 % to the State, 40 % to the
entidade autuante; in hundredths of a cent (exact). -/
def coimaSplit (amount : Cents) : Int × Int := (amount * 60, amount * 40)

theorem coimaSplit_total (x : Cents) : (coimaSplit x).1 + (coimaSplit x).2 = 100 * x := by
  simp [coimaSplit]; omega

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents

/-- Source: DL 191/1998 [decreto] art. 18 (vigor 2011-01-23). Sailing without survival craft or rescue boats
(violation of art. 3): 500 to 3500 euros, on the comandante/mestre/arrais. -/
def frameNoSurvivalCraft : Frame := ⟨50000, 350000⟩

/-- Source: DL 191/1998 [decreto] art. 19 (vigor 2011-01-23). Sailing without buoys, lifejackets, distress signals and
other lifesaving appliances (art. 3): 250 to 2500 euros. -/
def frameNoOtherAppliances : Frame := ⟨25000, 250000⟩

/-- Source: DL 191/1998 [decreto] art. 20 n.º 1 (vigor 2011-01-23). Unapproved appliances (art. 4 n.º 1), no safety
plan (art. 9 n.º 1), unmarked appliances (art. 10 n.º 3), improper stowage (art. 11), no maintenance instructions
(art. 12 n.º 1), uninspected liferafts/HRUs: 125 to 1250 euros. -/
def frameOther : Frame := ⟨12500, 125000⟩

/-- Source: DL 191/1998 [decreto] art. 20 n.º 2 (vigor 2011-01-23). Persons on board not wearing lifejacket/buoyancy
aid in operation (anexo art. 70 n.º 4): 50 to 750 euros. -/
def frameNoJacketWorn : Frame := ⟨5000, 75000⟩

/-- Offences of arts. 18-20. -/
inductive Offence
  | noSurvivalCraft | noOtherAppliances
  | unapproved | noSafetyPlan | unmarked | badStowage | noMaintenanceInstr | uninspectedRafts
  | jacketNotWorn
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [decreto] art. 20 n.º 1 a)-f) (vigor 2011-01-23). Frame applicable to each offence. -/
def frameOf : Offence → Frame
  | .noSurvivalCraft => frameNoSurvivalCraft
  | .noOtherAppliances => frameNoOtherAppliances
  | .jacketNotWorn => frameNoJacketWorn
  | _ => frameOther

def withinFrame (o : Offence) (c : Cents) : Bool := (frameOf o).min ≤ c && c ≤ (frameOf o).max

theorem frames_wellformed (o : Offence) : (frameOf o).min < (frameOf o).max := by
  cases o <;> decide

/-- The four frames are strictly ordered in both bounds. -/
theorem frames_ordered :
    frameNoJacketWorn.min < frameOther.min ∧ frameOther.min < frameNoOtherAppliances.min ∧
    frameNoOtherAppliances.min < frameNoSurvivalCraft.min ∧
    frameNoJacketWorn.max < frameOther.max ∧ frameOther.max < frameNoOtherAppliances.max ∧
    frameNoOtherAppliances.max < frameNoSurvivalCraft.max := by decide

/-! ## Anexo: rescue boats (arts. 3, 9, 15) -/

/-- Source: DL 191/1998 [anexo] art. 3 (vigor 2011-01-23). Cargo ships (subcapítulo 1): at least one rescue boat;
none if length < 24 m with recovery equipment observable from the bridge. -/
def rescueBoatsCargo3 (d : LengthData) (recoveryEquip observableFromBridge : Bool) : Nat :=
  if !lengthGe d 24 && recoveryEquip && observableFromBridge then 0 else 1

/-- Source: DL 191/1998 [anexo] art. 15 n.ºs 1-2 (vigor 1900-01-01). Cargo ships (subcapítulo 3): as art. 3 but the
exemption also needs sufficient manoeuvrability (c). -/
def rescueBoatsCargo15 (d : LengthData) (recoveryEquip observableFromBridge manoeuvrable : Bool) : Nat :=
  if !lengthGe d 24 && recoveryEquip && observableFromBridge && manoeuvrable then 0 else 1

theorem exempt15_implies_exempt3 (d : LengthData) (a b c : Bool) :
    rescueBoatsCargo3 d a b ≤ rescueBoatsCargo15 d a b c := by
  unfold rescueBoatsCargo3 rescueBoatsCargo15
  cases lengthGe d 24 <;> cases a <;> cases b <;> cases c <;> decide

/-- Source: DL 191/1998 [anexo] art. 9 n.ºs 1-3 (vigor 1900-01-01). Passenger ships: two rescue boats (one each side)
if GT >= 500, one if GT < 500; none if length < 24 m and a)-c) hold. -/
def rescueBoatsPassenger (gt : Nat) (d : LengthData) (recoveryEquip observableFromBridge manoeuvrable : Bool) : Nat :=
  if !lengthGe d 24 && recoveryEquip && observableFromBridge && manoeuvrable then 0
  else if gt ≥ 500 then 2 else 1

/-- Source: DL 191/1998 [anexo] art. 9 n.º 4 (vigor 1900-01-01) and art. 15 n.º 3 (vigor 1900-01-01). Requirement met by
rescue boats plus lifeboats that meet the rescue-boat requirements; for two boats, one on each side. -/
def rescueBoatsOk (required portBoats stbdBoats : Nat) : Bool :=
  if required = 2 then portBoats ≥ 1 && stbdBoats ≥ 1 else portBoats + stbdBoats ≥ required

/-! ## Anexo: line-throwing appliance (arts. 12, 18) -/

/-- Source: DL 191/1998 [anexo] art. 12 (vigor 1900-01-01); DL 191/1998 [anexo] art. 18 (vigor 1900-01-01).
Passenger and cargo ships of length >= 24 m carry a line-throwing appliance. -/
def lineThrowingRequired (d : LengthData) : Bool := lengthGe d 24

/-- At exactly 24 m a cargo ship needs a line-throwing appliance but no safety plan. -/
theorem exactly_24m_cargo :
    let d : LengthData := ⟨0, metres 24⟩
    lineThrowingRequired d = true ∧ safetyPlanRequired 0 d = false := by decide

/-! ## Anexo art. 4: cargo ships, individual appliances -/

/-- Source: DL 191/1998 [anexo] art. 4 n.ºs 2-3 (vigor 2011-01-23). Light buoys that must also carry a self-activating
smoke signal: two from 24 m; from 45 m they must also be releasable from the bridge. -/
def smokeBuoys (d : LengthData) : Nat := if lengthGe d 24 then 2 else 0

def smokeBridgeRelease (d : LengthData) : Bool := lengthGe d 45

theorem smoke_count_same_45 (d : LengthData) (h : lengthGe d 45 = true) : smokeBuoys d = 2 := by
  simp [lengthGe, metres] at h
  simp [smokeBuoys, lengthGe, metres]; omega

/-- Source: DL 191/1998 [anexo] art. 4 n.º 4 (vigor 2011-01-23). Buoyant line length, literal reading: twice the
stowage height above the light waterline, or 30 m if that length exceeds 30 m. -/
def lineLiteral (height : LenH) : LenH := min (2 * height) (metres 30)

/-- Alternative reading of anexo art. 4 n.º 4: 30 m as a floor. -/
def lineFloor (height : LenH) : LenH := max (2 * height) (metres 30)

theorem line_readings_differ (ht : Nat) : lineLiteral ht = lineFloor ht ↔ 2 * ht = metres 30 := by
  show min (2 * ht) (30 * 100000) = max (2 * ht) (30 * 100000) ↔ 2 * ht = 30 * 100000
  rw [Nat.min_def, Nat.max_def]; split <;> omega

/-- Source: DL 191/1998 [anexo] art. 4 n.º 4 (vigor 2011-01-23). At least one buoy with buoyant line on each side. -/
def lineBuoysOk (port stbd : Nat) : Bool := port ≥ 1 && stbd ≥ 1

/-- Source: DL 191/1998 [anexo] art. 4 n.º 5 (vigor 2011-01-23). One adult lifejacket per person, plus a sufficient
number for the watch (judgment input). -/
def cargoJacketsOk (persons adultJackets : Nat) (watchJacketsSufficient : Bool) : Bool :=
  adultJackets ≥ persons && watchJacketsSufficient

/-- Inputs for anexo art. 4 n.ºs 6-10. -/
structure SuitInputs where
  persons : Nat
  rescueBoatCrew : Nat
  /-- persons accommodated in lifeboats, davit-launched rafts, or equivalent dry-boarding rafts (n.º 6 a)-c)) -/
  accommodatedDry : Nat
  lifeboats : Nat
  lifeboatOccupants : Nat
  /-- totally enclosed lifeboats for everyone on each side, or free-fall lifeboats for everyone (n.º 8) -/
  enclosedOrFreeFallForAll : Bool
  /-- navigates constantly between 30ºN and 30ºS (n.º 10) -/
  tropical : Bool

/-- Source: DL 191/1998 [anexo] art. 4 n.º 6 (vigor 2011-01-23). Suits for the rescue-boat crew plus everyone not
accommodated in lifeboats / dry-boarding rafts. -/
def suitsN6 (s : SuitInputs) : Nat := s.rescueBoatCrew + (s.persons - s.accommodatedDry)

/-- Source: DL 191/1998 [anexo] art. 4 n.ºs 7, 8, 10 (vigor 2011-01-23). Three suits per lifeboat, not required with
enclosed/free-fall lifeboats for all (n.º 8) or in the tropics (n.º 10). -/
def suitsN7 (s : SuitInputs) : Nat :=
  if s.enclosedOrFreeFallForAll || s.tropical then 0 else 3 * s.lifeboats

/-- Source: DL 191/1998 [anexo] art. 4 n.º 9 (vigor 2011-01-23). Suits of n.º 7 count towards n.º 6. -/
def suitsRequired (s : SuitInputs) : Nat := max (suitsN6 s) (suitsN7 s)

/-- Source: DL 191/1998 [anexo] art. 4 n.ºs 7-8 (vigor 2011-01-23). Thermal aids for lifeboat occupants without a
suit; none under the n.º 8 exemption (the tropical exemption of n.º 10 covers only suits). -/
def thermalAidsRequired (s : SuitInputs) (suitsForLifeboatOccupants : Nat) : Nat :=
  if s.enclosedOrFreeFallForAll then 0 else s.lifeboatOccupants - suitsForLifeboatOccupants

theorem tropical_keeps_n6 (s : SuitInputs) : suitsN6 s ≤ suitsRequired { s with tropical := true } :=
  Nat.le_max_left _ _

/-! ## Anexo art. 7: passenger ships, survival craft -/

structure SurvivalCraft where
  persons : Nat
  gt : Nat
  isNew : Bool
  lifeboatPort : Nat
  lifeboatStbd : Nat
  /-- capacity of the SOLAS rafts of n.º 1 -/
  rafts1 : Nat
  /-- capacity of the additional SOLAS rafts of n.º 2 -/
  rafts2 : Nat
  uniformLifeboats : Bool
  raftLaunchersEqualPerSide : Bool
  launchersPort2 : Nat
  launchersStbd2 : Nat

/-- Source: DL 191/1998 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Lifeboats for >= 30 % uniformly on each side, rafts
completing 100 %; on new ships raft launching appliances equally on each side. -/
def craftN1 (c : SurvivalCraft) : Bool :=
  100 * (c.lifeboatPort + c.lifeboatStbd) ≥ 30 * c.persons && c.uniformLifeboats &&
  c.lifeboatPort + c.lifeboatStbd + c.rafts1 ≥ c.persons && (!c.isNew || c.raftLaunchersEqualPerSide)

/-- Source: DL 191/1998 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Additional SOLAS rafts for >= 25 %; on new ships
served by at least one launching appliance on each side. -/
def craftN2 (c : SurvivalCraft) : Bool :=
  100 * c.rafts2 ≥ 25 * c.persons && (!c.isNew || (c.launchersPort2 ≥ 1 && c.launchersStbd2 ≥ 1))

/-- Source: DL 191/1998 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Alternative for GT < 500 or fewer than 200 persons. -/
def altEligible (c : SurvivalCraft) : Bool := c.gt < 500 || c.persons < 200

/-- Source: DL 191/1998 [anexo] art. 7 n.º 3 a)-b) (vigor 1900-01-01). SOLAS rafts for 110 % (new) or 100 % (existing). -/
def craftN3 (c : SurvivalCraft) : Bool :=
  if c.isNew then 100 * (c.rafts1 + c.rafts2) ≥ 110 * c.persons
  else c.rafts1 + c.rafts2 ≥ c.persons

/-- Source: DL 191/1998 [anexo] art. 7 (vigor 1900-01-01). Overall survival-craft compliance. -/
def craftCompliant (c : SurvivalCraft) : Bool := (craftN1 c && craftN2 c) || (altEligible c && craftN3 c)

/-- The main route needs at least 125 % total capacity. -/
theorem main_route_125 (c : SurvivalCraft) (h1 : craftN1 c = true) (h2 : craftN2 c = true) :
    100 * (c.lifeboatPort + c.lifeboatStbd + c.rafts1 + c.rafts2) ≥ 125 * c.persons := by
  simp [craftN1, craftN2] at h1 h2; omega

theorem big_ship_no_alternative (c : SurvivalCraft) (hg : c.gt ≥ 500) (hp : c.persons ≥ 200) :
    craftCompliant c = (craftN1 c && craftN2 c) := by
  have : altEligible c = false := by
    simp [altEligible, Nat.not_lt.mpr hg, Nat.not_lt.mpr hp]
  simp [craftCompliant, this]

/-! ## Anexo arts. 10, 20: passenger ships, individual appliances -/

/-- Source: DL 191/1998 [anexo] art. 10 n.º 2 (vigor 2011-01-23); DL 191/1998 [anexo] art. 20 n.º 2 (vigor 2011-01-23).
Adult lifejackets for 100 % and child lifejackets for 10 % of persons on board. -/
def passengerJacketsOk (persons adult child : Nat) : Bool := adult ≥ persons && 10 * child ≥ persons

/-- Source: DL 191/1998 [anexo] art. 10 n.ºs 3-5 (vigor 2011-01-23). Watch jackets (sufficient: judgment), lights on
jackets of new vessels, suits for the rescue-boat crew. -/
def passengerOtherOk (isNew jacketsHaveLights watchSufficient : Bool) (rescueCrew suits : Nat) : Bool :=
  watchSufficient && (!isNew || jacketsHaveLights) && suits ≥ rescueCrew

/-! ## Anexo arts. 22, 23: small cargo ships (subcapítulo 5) -/

/-- Source: DL 191/1998 [anexo] art. 22 (vigor 2001-10-18). Inflatable rafts for all persons; rigid floats allowed if
operating only inside port bars; exempt: open boats under 9 m or at most two persons. -/
def smallCargoCraftOk (d : LengthData) (openBoat insideBarsOnly : Bool) (persons raftCap rigidFloatCap : Nat) : Bool :=
  (openBoat && !lengthGe d 9) || persons ≤ 2 || raftCap ≥ persons ||
    (insideBarsOnly && rigidFloatCap ≥ persons)

/-- Source: DL 191/1998 [anexo] art. 23 (vigor 2001-10-18). One light buoy (dispensable on open boats under 9 m in
daylight navigation only), one buoy with a 30 m line, adult lifejackets for 100 %. -/
def smallCargoIndividualOk (d : LengthData) (openBoat dayOnly : Bool)
    (lightBuoys lineBuoys : Nat) (lineLen : LenH) (persons adultJackets : Nat) : Bool :=
  (lightBuoys ≥ 1 || (openBoat && !lengthGe d 9 && dayOnly)) && lineBuoys ≥ 1 && lineLen ≥ metres 30 &&
    adultJackets ≥ persons

/-! ## Anexo arts. 28, 31, 33: tugs -/

/-- Source: DL 191/1998 [anexo] art. 28 n.ºs 1-2 (vigor 2011-01-23); DL 191/1998 [anexo] art. 33 (vigor 1900-01-01).
Ocean and coastal tugs: a light buoy and a 30 m line buoy on each side; lifejackets for 100 %. -/
def tugIndividualOk (lightPort lightStbd linePort lineStbd : Nat) (lineLen : LenH) (persons jackets : Nat) : Bool :=
  lightPort ≥ 1 && lightStbd ≥ 1 && linePort ≥ 1 && lineStbd ≥ 1 && lineLen ≥ metres 30 && jackets ≥ persons

/-- Source: DL 191/1998 [anexo] art. 28 n.º 3 (vigor 2011-01-23). Ocean tugs: suits for the rescue-boat crew and
thermal aids for everyone else. -/
def oceanTugSuitsOk (persons rescueCrew suits thermalAids : Nat) : Bool :=
  suits ≥ rescueCrew && thermalAids ≥ persons - rescueCrew

/-- Source: DL 191/1998 [anexo] art. 31 (vigor 1900-01-01). Coastal tugs >= 24 m: SOLAS rafts for everyone on each side;
under 24 m: SOLAS or simplified rafts for everyone. -/
def coastalTugRaftsOk (d : LengthData) (persons solasPort solasStbd simplified : Nat) : Bool :=
  if lengthGe d 24 then solasPort ≥ persons && solasStbd ≥ persons
  else solasPort + solasStbd + simplified ≥ persons

/-- From 24 m a coastal tug carries raft capacity for 200 % of the persons on board. -/
theorem coastal_tug_200 (d : LengthData) (n p s x : Nat) (h24 : lengthGe d 24 = true)
    (h : coastalTugRaftsOk d n p s x = true) : p + s ≥ 2 * n := by
  simp [coastalTugRaftsOk, h24] at h; omega

end Law.Acts.DL_191_1998.P025
