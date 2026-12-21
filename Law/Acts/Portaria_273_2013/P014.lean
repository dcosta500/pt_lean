import Law.Common

/-!
# Portaria 273/2013 (private security regulation), arts. 89-117 (batch 014)

Security measures for credit institutions, shopping centres, jewellers, art galleries, occasional
events, pharmacies and fuel stations, cash-in-transit areas, ATMs, false alarms, alarm grades,
occupancy control and the transitional application of the EN norms.

## Articles formalized
* art. 89 (control room of credit institutions: centralised reception, Alvará C requirements,
  permanent operation, at least 2 operators, trained operators);
* art. 91 (protection devices where valuables are kept/handled; grade >= 3; 5-year transition;
  signage);
* art. 94 (control room of shopping centres; walls FB2; trained operators; phased adaptation
  until 31-03-2016 with a favourable PSP opinion);
* art. 96 (shopping centres: safe place for cash-in-transit operations; alarms grade >= 3), with the
  scope threshold of Lei 34/2013 art. 8 n.º 2 encoded locally;
* art. 97 (jewellers), art. 98 (art galleries, insured value > 15 000 EUR), art. 99 (occasional
  events, insured value >= 15 000 EUR), art. 100 (pharmacies and fuel stations), with the start date
  of Lei 34/2013 art. 68 n.º 7 encoded locally;
* art. 101 (cash-in-transit parking and security area, fallback reserved parking);
* art. 104 n.º 2 and n.º 4 (20 working days to answer a risk notification; urgent reassessment
  after an incident);
* art. 105 (registration of new ATMs; tacit approval after 20 working days without opinion);
* art. 109 (false alarms: report within 10 working days; 3 false alarms in 60 days ->
  deactivation and repair; result within 20 working days);
* art. 111 (EN 50131-1 grades 1-4 by case; 3-year transition for c) and d); PSP may authorise a
  lower grade);
* art. 113-A (automatic people counting from a capacity of 200);
* art. 117 (EN norms applicable one year after entry into force).

## Modelling choices
* Entry into force of the Portaria: art. 125 ("1.º dia do mês seguinte ao da sua publicação"),
  publication 2013-08-20 (DB header) -> 2013-09-01 (`entradaEmVigor`, computed).
* Working-day deadlines are modelled as counts of elapsed working days (`Nat`); the calendar of
  working days is outside the text.
* Judgment facts ("número adequado", "tecnicamente viável", "impossibilidade", "parecer
  favorável", "formação profissional prevista") are `Bool` inputs. EN classes are `Nat` grades.
* Art. 109 n.º 2: "no período de sessenta dias" is read as three alarms whose first and last fall
  less than 60 days apart (day numbers); the boundary (exactly 60 days apart) is a reading choice.
* Art. 111 d) "instalações previstas nos artigos 8.º e 9.º" is read as arts. 8 and 9 of this
  Portaria (Alvará C and D premises; art. 8 n.º 5 already requires grade 4). Read as arts. 8 and
  9 of Lei 34/2013, d) would swallow c) entirely.

## Findings
* `event_at_threshold_covered_gallery_not`, `imported_threshold_kills_equality`: depends on the
  reading. Art. 98 n.º 2 obliges art establishments only if the insured value «seja superior a
  (euro) 15 000»; art. 99 applies the measures laid down for establishments to occasional events
  «quando o valor seguro seja igual ou superior a (euro) 15 000».
  - If art. 99 also imports the threshold of art. 98 n.º 2, its «igual» decides nothing for art
    works (`imported_threshold_kills_equality`).
  - If each article has its own threshold for a different situation, an event with exactly
    15 000 EUR insured is covered and a permanent gallery with the same value is not
    (`event_at_threshold_covered_gallery_not`), a difference that can be accepted. No defect.

## Notes (not findings)
* Art. 94: the DB text has no n.º 1, two n.º 2 and two n.º 3 (an older and a newer wording
  concatenated). Both n.º 2 wordings are encoded; only the second sets a minimum of 2 operators
  (`art94_readings_differ`). Treated as a DB artefact.
* Art. 100 n.º 2: the five-year period for existing establishments has no stated start (art. 97
  n.º 3 counts from the Portaria's entry into force). Two candidate end dates are given
  (`art100_endFromPortaria`, `art100_endFromLei`); they differ by a year.
* Art. 111 a) and b) overlap: an obliged establishment with an acoustic, unconnected system gets
  grade 1 under a) and grade 2 under b) (`art111_ab_overlap`); b) is the more specific rule.
  Art. 111 n.º 2 (3 years) vs art. 91 n.º 2 / art. 97 n.º 3 (5 years) and art. 91's grade 3 vs
  art. 111 d)'s grade 4 for premises keeping valuables are resolved by art. 111's opening «Sem
  prejuízo do disposto na presente portaria».
* Art. 117 lists EN 50132 and 50133, which the current art. 7 n.º 2 no longer lists; spent anyway
  (applicable since 2014-09-01).

## Left out
Arts. 89 n.º 4 and 94 n.º 5 (pure cross-reference to Chapter VII Section II), art. 104 n.º 1 and
n.º 3 (competence/procedure), art. 105 n.º 4 and art. 109 n.º 5 (channel / model approved by
despacho), art. 113-A n.º 2 (technical requirements by despacho); art. 109 n.º 4 refers to
Lei 34/2013 art. 59 n.º 3 d), which was not read, so no penalty is encoded.
-/

namespace Law.Acts.Portaria_273_2013.P014

open Law

/-! ## Dates -/

/-- First day of the month after `d`. -/
def firstOfNextMonth (d : Date) : Date :=
  if d.m = 12 then ⟨d.y + 1, 1, 1⟩ else ⟨d.y, d.m + 1, 1⟩

/-- Publication of Portaria 273/2013 (DR n.º 159/2013, Série I de 2013-08-20, DB header). -/
def publicacao : Date := ⟨2013, 8, 20⟩

/-- Source: Portaria 273/2013 [decreto] art. 125 (vigor 1900-01-01). Enters into force on the first day of the month after publication. -/
def entradaEmVigor : Date := firstOfNextMonth publicacao

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2013, 9, 1⟩ := by decide

/-- Add whole years to a date (the anniversary date). -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Source: Lei 34/2013 [decreto] art. 68 n.º 7 (vigor 1900-01-01). The obligations of art. 8 n.os 3 and 4 (jewellers, art dealers, pharmacies, fuel stations) are enforceable from 2014-09-01. -/
def lei34_art68_n7 : Date := ⟨2014, 9, 1⟩

/-! ## Art. 89 — control room of credit institutions -/

structure ControlRoomCI where
  receivesAllSignals : Bool      -- n.º 1
  meetsAlvaraCRequirements : Bool -- n.º 2
  permanentOperation : Bool      -- n.º 2
  operators : Nat                -- n.º 2
  operatorsAdequate : Bool       -- n.º 2 "em número adequado" (judgment)
  operatorsTrained : Bool        -- n.º 3 (training of Lei 34/2013 art. 18 n.º 10)

/-- Source: Portaria 273/2013 [decreto] art. 89 n.º 1-3 (vigor 2021-02-16). Control room: centralised reception, Alvará C requirements, permanent operation by an adequate number of operators never fewer than 2, all trained. -/
def art89_compliant (c : ControlRoomCI) : Bool :=
  c.receivesAllSignals && c.meetsAlvaraCRequirements && c.permanentOperation &&
  c.operatorsAdequate && decide (2 ≤ c.operators) && c.operatorsTrained

/-- One operator is never enough, whatever the judgment on adequacy. -/
theorem art89_one_operator_fails (c : ControlRoomCI) (h : c.operators ≤ 1) :
    art89_compliant c = false := by
  simp [art89_compliant]
  intro _ _ _ _ h2
  omega

/-! ## Art. 91 — protection devices where valuables are kept and handled -/

structure ValuablesPremises where
  doorsClass : Nat                -- a) EN 1627 resistance class
  doorMagneticContacts : Bool     -- a)
  windowsApplicableViable : Bool  -- b) "se aplicável e tecnicamente viável"
  windowsClass : Nat              -- b)
  windowsElectronic : Bool        -- b)
  vibrationDetection : Bool       -- c)
  intrusionDetection : Bool       -- d)
  connectedToControlRoom : Bool   -- e)
  alarmMeetsArt7n2 : Bool         -- n.º 2
  alarmGrade : Nat                -- n.º 2 EN 50131-1
  signage : Bool                  -- n.º 3

/-- Source: Portaria 273/2013 [decreto] art. 91 n.º 1-3 (vigor 2021-02-16). Devices a)-e) (windows only if applicable and viable), alarm grade at least 3, and visible signage. -/
def art91_compliant (p : ValuablesPremises) : Bool :=
  decide (2 ≤ p.doorsClass) && p.doorMagneticContacts &&
  (!p.windowsApplicableViable || (decide (2 ≤ p.windowsClass) && p.windowsElectronic)) &&
  p.vibrationDetection && p.intrusionDetection && p.connectedToControlRoom &&
  p.alarmMeetsArt7n2 && decide (3 ≤ p.alarmGrade) && p.signage

/-- Source: Portaria 273/2013 [decreto] art. 91 n.º 2 (vigor 2021-02-16). Existing agencies: five years from the Portaria's entry into force; new agencies: at once. -/
def art91_deadlineExisting : Date := addYears entradaEmVigor 5

/-- Source: Portaria 273/2013 [decreto] art. 91 n.º 2 (vigor 2021-02-16). Whether the alarm requirements are enforceable at `today` for a new or an existing agency. -/
def art91_alarmEnforceable (newAgency : Bool) (today : Date) : Bool :=
  newAgency || decide (art91_deadlineExisting ≤ today)

theorem art91_deadlineExisting_eq : art91_deadlineExisting = ⟨2018, 9, 1⟩ := by decide

/-! ## Art. 94 — control room of shopping centres -/

structure ControlRoomSC where
  meetsArt8Items : Bool        -- n.º 2: art. 8 n.º 1 a)-d) and n.º 2 c)
  permanentOperation : Bool
  operators : Nat
  operatorsAdequate : Bool
  wallsFB2 : Bool              -- n.º 3
  operatorsTrained : Bool      -- n.º 4

/-- Source: Portaria 273/2013 [decreto] art. 94 n.º 2-4 (vigor 2021-02-16). First wording of n.º 2: art. 8 items, permanent operation by an adequate number of operators (no minimum), FB2 walls, trained operators. -/
def art94_compliant_first (c : ControlRoomSC) : Bool :=
  c.meetsArt8Items && c.permanentOperation && c.operatorsAdequate && c.wallsFB2 &&
  c.operatorsTrained

/-- Source: Portaria 273/2013 [decreto] art. 94 n.º 2 (vigor 2021-02-16). Second wording of n.º 2 in the DB text: adds a minimum of 2 operators. -/
def art94_compliant_second (c : ControlRoomSC) : Bool :=
  art94_compliant_first c && decide (2 ≤ c.operators)

/-- The two DB wordings differ exactly when a single (judged adequate) operator staffs the room. -/
theorem art94_readings_differ (c : ControlRoomSC) (h1 : art94_compliant_first c = true)
    (h2 : c.operators ≤ 1) : art94_compliant_second c = false := by
  simp [art94_compliant_second, h1]; omega

/-- Source: Portaria 273/2013 [decreto] art. 94 n.º 3 (vigor 2021-02-16). Phased adaptation allowed until 2016-03-31 only with a favourable opinion of the PSP national directorate. -/
def art94_phasedDeadline : Date := ⟨2016, 3, 31⟩

/-- Source: Portaria 273/2013 [decreto] art. 94 n.º 3 (vigor 2021-02-16). Non-compliance is excused at `today` only under a favourable PSP opinion and up to 2016-03-31. -/
def art94_excused (favourablePSPOpinion : Bool) (today : Date) : Bool :=
  favourablePSPOpinion && decide (today ≤ art94_phasedDeadline)

theorem art94_excuse_spent (fav : Bool) (today : Date) (h : (⟨2016, 4, 1⟩ : Date) ≤ today) :
    art94_excused fav today = false := by
  simp only [art94_excused, art94_phasedDeadline, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  intro h'
  have h1 : (⟨2016, 4, 1⟩ : Date).key ≤ today.key := h
  have h2 : today.key ≤ (⟨2016, 3, 31⟩ : Date).key := h'
  simp only [Date.key] at h1 h2
  omega

/-! ## Art. 96 — shopping centres -/

/-- Source: Lei 34/2013 [decreto] art. 8 n.º 2 (vigor 2019-09-06). Entities covered: managers of shopping complexes with gross leasable area >= 20 000 m2 (not retail parks), and large retailers with national accumulated sales area >= 30 000 m2 (counting only stores of at least 2 000 m2). -/
def lei34_art8_n2_covered (shoppingComplex : Bool) (grossLeasableM2 : Nat) (retailPark : Bool)
    (largeRetailer : Bool) (nationalSalesAreaStores2000M2 : Nat) : Bool :=
  (shoppingComplex && decide (20000 ≤ grossLeasableM2) && !retailPark) ||
  (largeRetailer && decide (30000 ≤ nationalSalesAreaStores2000M2))

/-- Source: Portaria 273/2013 [decreto] art. 96 n.º 1-2 (vigor 2021-02-16). Covered entities need a safe place for cash-in-transit operations; installed alarms must meet art. 7 n.º 2 and be at least grade 3. -/
def art96_compliant (covered : Bool) (safePlace : Bool) (alarmInstalled : Bool)
    (alarmMeetsArt7n2 : Bool) (alarmGrade : Nat) : Bool :=
  !covered || (safePlace && (!alarmInstalled || (alarmMeetsArt7n2 && decide (3 ≤ alarmGrade))))

/-! ## Arts. 97-100 — jewellers, art galleries, events, pharmacies and fuel stations -/

/-- Minimum system of arts. 97 n.º 1 and 98 n.º 1 (c) revoked) and video requirements. -/
structure ShopSystem where
  videoSurveillance : Bool    -- a) with art. 31 n.º 7 characteristics, identification, coverage
  intrusionDetection : Bool   -- b)
  publicSignage : Bool        -- art. 31 n.os 5-6 information

/-- Source: Portaria 273/2013 [decreto] art. 97 n.º 1-5 (vigor 2021-02-16). Jewellers: video surveillance, intrusion detection and signage. -/
def art97_compliant (s : ShopSystem) : Bool :=
  s.videoSurveillance && s.intrusionDetection && s.publicSignage

/-- Source: Portaria 273/2013 [decreto] art. 97 n.º 3 (vigor 2021-02-16). New establishments from Lei 34/2013 art. 68 n.º 7's date; existing ones within five years of the Portaria's entry into force. -/
def art97_enforceable (newEstablishment : Bool) (today : Date) : Bool :=
  if newEstablishment then decide (lei34_art68_n7 ≤ today)
  else decide (addYears entradaEmVigor 5 ≤ today)

theorem art97_existing_deadline : addYears entradaEmVigor 5 = ⟨2018, 9, 1⟩ := by decide

/-- 15 000 EUR in cents. -/
def limiar15000 : Cents := 1500000

/-- Source: Portaria 273/2013 [decreto] art. 98 n.º 2 (vigor 2021-02-16). Art galleries are obliged only if the insured value of the works is above 15 000 EUR. -/
def art98_obliged (insuredValue : Cents) : Bool := decide (limiar15000 < insuredValue)

/-- Source: Portaria 273/2013 [decreto] art. 98 n.º 1-5 (vigor 2021-02-16). Art galleries: if obliged, video surveillance, intrusion detection and signage. -/
def art98_compliant (insuredValue : Cents) (s : ShopSystem) : Bool :=
  !art98_obliged insuredValue || (s.videoSurveillance && s.intrusionDetection && s.publicSignage)

inductive EventGoods | preciousMetals | artWorks
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 99 (vigor 1900-01-01). Occasional (non-permanent) events selling precious metals or art works are subject to the shop measures when the insured value is at least 15 000 EUR. -/
def art99_eventCovered (permanentVenue : Bool) (insuredValue : Cents) : Bool :=
  !permanentVenue && decide (limiar15000 ≤ insuredValue)

/-- Alternative reading of art. 99: the imported "measures for establishments" carry their own
scope condition, so for art works art. 98 n.º 2's threshold applies too. -/
def art99_eventCovered_imported (g : EventGoods) (permanentVenue : Bool) (v : Cents) : Bool :=
  art99_eventCovered permanentVenue v && (g != .artWorks || art98_obliged v)

/-- At exactly 15 000 EUR an occasional art event is covered, a permanent gallery is not. If each
article has its own threshold, this is a difference between two situations, not a defect. -/
theorem event_at_threshold_covered_gallery_not :
    art99_eventCovered false limiar15000 = true ∧ art98_obliged limiar15000 = false := by decide

/-- Finding that depends on the reading: if art. 99 also imports the threshold of art. 98 n.º 2, its
«igual» never matters for art works. If each article has its own threshold, there is no defect. -/
theorem imported_threshold_kills_equality (pv : Bool) (v : Cents) :
    art99_eventCovered_imported .artWorks pv v = (!pv && decide (limiar15000 < v)) := by
  unfold art99_eventCovered_imported art99_eventCovered art98_obliged limiar15000
  cases pv <;> simp
  unfold Cents at *; intro h; omega

structure PharmacySystem where
  videoSurveillance : Bool    -- a)
  intrusionDetection : Bool   -- b) first limb
  operatesNonstop : Bool      -- b) "funcione ininterruptamente"
  staffPanicAlarmToARC : Bool -- b) second limb
  publicSignage : Bool        -- n.º 4

/-- Source: Portaria 273/2013 [decreto] art. 100 n.º 1 e n.º 4 (vigor 2021-02-16). Pharmacies and fuel stations: video surveillance; intrusion detection or, if open nonstop, a staff-operated alarm linked to an alarm receiving centre; signage. -/
def art100_compliant (s : PharmacySystem) : Bool :=
  s.videoSurveillance &&
  (s.intrusionDetection || (s.operatesNonstop && s.staffPanicAlarmToARC)) &&
  s.publicSignage

/-- Source: Portaria 273/2013 [decreto] art. 100 n.º 2 (vigor 2021-02-16). Five-year period for existing establishments, if counted from the Portaria's entry into force. -/
def art100_endFromPortaria : Date := addYears entradaEmVigor 5

/-- Source: Portaria 273/2013 [decreto] art. 100 n.º 2 (vigor 2021-02-16). Five-year period for existing establishments, if counted from Lei 34/2013 art. 68 n.º 7's date. -/
def art100_endFromLei : Date := addYears lei34_art68_n7 5

theorem art100_readings : art100_endFromPortaria = ⟨2018, 9, 1⟩ ∧
    art100_endFromLei = ⟨2019, 9, 1⟩ := by decide

/-! ## Art. 101 — cash-in-transit operations -/

structure CITPremises where
  regularCITOperations : Bool       -- n.º 1 trigger
  parkingZone : Bool                -- n.º 1
  securityArea : Bool               -- n.º 1
  securityAreaImpossible : Bool     -- n.º 4 (judgment)
  reservedLoadingParkingNear : Bool -- n.º 4
  devicesArt7n1ab : Bool            -- n.º 2 (video + intrusion detection)
  alarmMeetsArt7n2 : Bool           -- n.º 3
  alarmGrade : Nat                  -- n.º 3

/-- Source: Portaria 273/2013 [decreto] art. 101 n.º 1-4 (vigor 2021-02-16). Entities under Lei 34/2013 arts. 7 n.º 1 / 8 n.º 1 with regular cash-in-transit operations: parking and a security area with art. 7 n.º 1 a)-b) devices and grade >= 3 alarms; if a security area is impossible, reserved loading parking as close as possible to the entry point. -/
def art101_compliant (p : CITPremises) : Bool :=
  !p.regularCITOperations ||
  (p.parkingZone && p.securityArea && p.devicesArt7n1ab && p.alarmMeetsArt7n2 &&
      decide (3 ≤ p.alarmGrade)) ||
  (p.securityAreaImpossible && p.reservedLoadingParkingNear)

/-- Source: Portaria 273/2013 [decreto] art. 101 n.º 5 (vigor 2021-02-16). Any business that holds valuables temporarily on its own premises for collection by a CIT company must have the devices of n.º 2. -/
def art101_n5_compliant (holdsValuablesForCollection devicesArt7n1ab : Bool) : Bool :=
  !holdsValuablesForCollection || devicesArt7n1ab

/-! ## Arts. 104-105 — ATMs -/

/-- Source: Portaria 273/2013 [decreto] art. 104 n.º 2 (vigor 2021-02-16). The security company and the managing credit institution may respond to a notified risk situation within at most 20 working days. -/
def art104_responseInTime (workingDaysSinceNotification : Nat) : Bool :=
  decide (workingDaysSinceNotification ≤ 20)

/-- Source: Portaria 273/2013 [decreto] art. 104 n.º 4 (vigor 2021-02-16). An incident or unlawful act against an ATM or its maintenance triggers an urgent risk reassessment, ex officio or on request. -/
def art104_urgentReassessment (incidentDetected : Bool) : Bool := incidentDetected

inductive ATMRegistration | pending | tacitlyGranted | granted | toMinister
  deriving DecidableEq, Repr

/-- Source: Portaria 273/2013 [decreto] art. 105 n.º 1-3 (vigor 2021-02-16). Registration of a new ATM: the police opinion is due within 20 working days; without an express opinion the request is deemed granted; a reasoned negative opinion sends the case to the minister. -/
def art105_status (opinion : Option Bool) (workingDaysElapsed : Nat) : ATMRegistration :=
  match opinion with
  | some true => .granted
  | some false => .toMinister
  | none => if 20 < workingDaysElapsed then .tacitlyGranted else .pending

/-- Source: Portaria 273/2013 [decreto] art. 105 n.º 1 (vigor 2021-02-16). Registration is conditioned on the art. 103 technical requirements and a prior security assessment by the credit institution. -/
def art105_registered (meetsArt103 priorAssessment : Bool) (opinion : Option Bool) (n : Nat) : Bool :=
  meetsArt103 && priorAssessment &&
  (art105_status opinion n == .granted || art105_status opinion n == .tacitlyGranted)

/-- Silence after 20 working days grants a conforming request. -/
theorem art105_silence_grants (n : Nat) (h : 20 < n) :
    art105_status none n = .tacitlyGranted := by
  simp [art105_status, h]

/-! ## Art. 109 — false alarms -/

/-- Source: Portaria 273/2013 [decreto] art. 109 n.º 1 (vigor 2021-02-16). After a false alarm, the technical report (or statement of user error) is due to the police within 10 working days of the occurrence. -/
def art109_reportInTime (workingDaysSinceOccurrence : Nat) : Bool :=
  decide (workingDaysSinceOccurrence ≤ 10)

/-- Whether some 60-day period contains at least three of the given false-alarm days. -/
def threeWithin60 (days : List Nat) : Bool :=
  days.any (fun a => decide (3 ≤ (days.filter (fun b => decide (a ≤ b ∧ b < a + 60))).length))

/-- Source: Portaria 273/2013 [decreto] art. 109 n.º 2 (vigor 2021-02-16). Three false alarms at the same property, confirmed by the police within sixty days, oblige deactivation of the alarm and a corrective intervention. -/
def art109_mustDeactivate (policeConfirmedFalseAlarmDays : List Nat) : Bool :=
  threeWithin60 policeConfirmedFalseAlarmDays

/-- Source: Portaria 273/2013 [decreto] art. 109 n.º 3 (vigor 2021-02-16). The result of the corrective procedure is due within 20 working days of the trigger. -/
def art109_resultInTime (workingDaysSinceTrigger : Nat) : Bool :=
  decide (workingDaysSinceTrigger ≤ 20)

/-- Two false alarms can never trigger deactivation. -/
theorem art109_two_never (days : List Nat) (h : days.length ≤ 2) :
    art109_mustDeactivate days = false := by
  simp only [art109_mustDeactivate, threeWithin60, List.any_eq_false, decide_eq_true_eq]
  intro a _ h3
  have := List.length_filter_le (fun b => decide (a ≤ b ∧ b < a + 60)) days
  omega

theorem art109_examples :
    art109_mustDeactivate [1, 30, 59] = true ∧ art109_mustDeactivate [1, 30, 61] = false := by
  decide

/-! ## Art. 111 — alarm grades -/

structure AlarmSite where
  acousticSignalling : Bool
  connected : Bool               -- to an alarm receiving centre or control room
  residenceOrNotObliged : Bool   -- b) first case
  obligedToAdoptSystems : Bool   -- b) second case
  lei34Art8Entity : Bool         -- c)
  highRiskInstallation : Bool    -- d) critical infrastructure, military, explosives, arts. 8-9 premises, valuables

/-- Source: Portaria 273/2013 [decreto] art. 111 n.º 1 (vigor 2021-02-16). All EN 50131-1 grades that the four cases a)-d) assign to a site. -/
def art111_grades (s : AlarmSite) : List Nat :=
  (if s.acousticSignalling && !s.connected then [1] else []) ++
  (if (s.residenceOrNotObliged && s.connected) || (s.obligedToAdoptSystems && !s.connected)
    then [2] else []) ++
  (if s.lei34Art8Entity && s.connected then [3] else []) ++
  (if s.highRiskInstallation then [4] else [])

/-- Source: Portaria 273/2013 [decreto] art. 111 n.º 2 (vigor 2021-02-16). Grades of c) and d) bind new installations at once and existing ones three years after entry into force. -/
def art111_cdEnforceable (newInstallation : Bool) (today : Date) : Bool :=
  newInstallation || decide (addYears entradaEmVigor 3 ≤ today)

/-- Source: Portaria 273/2013 [decreto] art. 111 n.º 3 (vigor 2021-02-16). A lower grade is acceptable only by PSP despacho on proof of complementary measures. -/
def art111_gradeOk (required installed : Nat) (pspLowerGradeDespacho : Bool) : Bool :=
  decide (required ≤ installed) || pspLowerGradeDespacho

theorem art111_cd_deadline : addYears entradaEmVigor 3 = ⟨2016, 9, 1⟩ := by decide

/-- a) and b) overlap: an obliged site with an unconnected acoustic system gets grades 1 and 2. -/
theorem art111_ab_overlap :
    art111_grades ⟨true, false, false, true, false, false⟩ = [1, 2] := by decide

/-! ## Art. 113-A — occupancy control -/

/-- Source: Portaria 273/2013 [decreto] art. 113-A n.º 1 (vigor 2021-02-16). Dance venues of Lei 34/2013 art. 9 n.º 1 with a capacity of 200 or more need automatic real-time people counting. -/
def art113A_countingRequired (danceVenue : Bool) (capacity : Nat) : Bool :=
  danceVenue && decide (200 ≤ capacity)

/-! ## Art. 117 — application of the EN norms -/

/-- Source: Portaria 273/2013 [decreto] art. 117 (vigor 1900-01-01). EN 50130, 50131, 50132, 50133, 50136 and CLC/TS 50398 apply one year after entry into force. -/
def art117_normsApplicableFrom : Date := addYears entradaEmVigor 1

theorem art117_date : art117_normsApplicableFrom = ⟨2014, 9, 1⟩ := by decide

end Law.Acts.Portaria_273_2013.P014
