import Law.Common

/-!
# DL 318/1999 (technical investigation of civil aviation accidents and incidents, GPIAA): definitions,
notification, reports, reopening, costs, coimas

## Articles formalized
2 (definitions: acidente, lesão grave, lesão mortal, aeronave civil / de Estado, incidente, incidente grave),
17 (who must notify, which aircraft, 6 h / 48 h deadlines, duty for occurrences abroad), 25 (preliminary report within
30 days), 26 (final report: anonymity, 12-month publication target "se possível"), 28 (reopening within 10 years of
homologation), 29 (documents kept 10 years from the last homologation), 30 (operator bears expert costs; 90-day
reimbursement), 31 (coima for late reimbursement: 1/10 to 1/2 of the amount, clamped by fixed floors and caps),
32 (coima frames; halved for non-serious incidents), 33 (accessory sanctions only for accidents and serious incidents),
34 (40 % of coima revenue to GPIAA), 35 (installation effective 60 days after the director's appointment; the old office
keeps working until then).

## Modelling choices and readings
* Money in escudos (`Escudos := Nat`), as written in the 1999 text; no euro conversion is applied.
* Hours since the occurrence (art. 17 n.º 3) are `Nat`. Day periods use `Date.addDays`. Year periods (art. 26 n.º 4,
  12 months; arts. 28 and 29, 10 years) add to the year field (`plusYears`); a 29 February start is not normalised.
* Art. 2 "acidente": the exclusions after item 1) remove the person criterion; those after item 2) remove the damage
  criterion. The engine exclusion ("falhas ou avarias do motor, quando os danos se limitem ao motor ...") is read as one
  condition: damage limited to the engine, its cowlings or accessories. Judgment facts (significant change in
  characteristics, "reparação importante", imminence of an accident) are `Bool` inputs.
* Art. 2 "lesão grave": hospitalisation "por um período superior a quarenta e oito horas" is `48 < hours`, starting
  "no prazo de sete dias" is `startDay ≤ 7`. "Mais de 5 % da superfície do corpo" is `5 < pct`.
* Art. 31: the proportional frame [amount/10, amount/2] is clamped into the fixed floor/cap. Read literally as an
  intersection the frame is empty for small or large amounts (`art31_literal_empty_small`,
  `art31_literal_empty_large`); the "nunca inferior / nunca superior" clauses resolve this, so the clamped frame is
  always non-empty (`art31_frame_nonempty`). Lower bound rounded up, upper bound rounded down to the escudo.
* Art. 32 n.º 2: "incidente não grave" halves both limits (integer halving; all limits are even). Accidents and serious
  incidents keep the n.º 1 frame.

## Notes (not findings)
* Art. 2 defines "lesão grave" and "lesão mortal" as injuries suffered "durante um acidente", while "acidente" itself is
  defined through those injuries. The circularity is harmless: the injury tests are applied to the occurrence being
  classified (as in Annex 13).
* Art. 32 n.º 1 sanctions breaches of art. 17 only "por parte do piloto comandante, do proprietário ou do operador":
  the duties of airport directors and air traffic controllers (art. 17 n.º 2 c), d)), of police and military authorities
  (n.º 4) and of crew members other than the commander (n.º 5) carry no coima (`art32_controller_not_liable`). Read as a
  deliberate choice (public officials), not a finding.
* Art. 31 (legal person cap 9 000 000$00) is far above art. 32 (3 000 000$00); different offences.
* Art. 28 and art. 29 fit together: documents are always still held whenever a reopening is due
  (`art29_docs_held_during_reopening_window`), and a reopening only extends retention (`art29_reopening_extends`).
* Art. 34 n.º 2: the split is exact (`art34_split_exact`).
* Art. 35 n.os 1 and 2 are transitional; n.º 3 (60 days) is encoded with n.º 2's continuity rule.

## Findings
None.

## Left out
Art. 2 definitions with no decidable content (Estados, investigadores, AIP, Convenção, recomendação, relatório preliminar,
reparação importante as a judgment input); art. 17 n.º 7 (form of notifications); art. 25 n.os 1, 3, 4 and art. 26
n.os 1, 3 (content, competence, dissemination: only the decidable conditions are encoded); art. 34 n.os 1, 3, 4
(competence, general regime); art. 35 n.º 1 (transfer of assets).
-/

namespace Law.Acts.DL_318_1999.P007

open Law

abbrev Escudos := Nat

/-- Add whole years to a date (year field only; 29 February not normalised). -/
def plusYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

theorem plusYears_key (t : Date) (n : Nat) : (plusYears t n).key = t.key + n * 10000 := by
  simp [plusYears, Date.key, Nat.add_mul]; omega

/-! ## Art. 2 — definitions -/

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Lesão grave": any of the six listed consequences. -/
structure InjuryFacts where
  hospitalHours : Nat          -- length of hospitalisation
  hospitalStartDay : Nat       -- days after the injury when hospitalisation began
  fractureNonSimpleFingerNose : Bool   -- fracture other than simple fracture of fingers or nose
  severeLaceration : Bool      -- lacerations causing severe haemorrhage, nerve, muscle or tendon damage
  internalOrgan : Bool
  burn2or3Degree : Bool
  burnBodyPct : Nat            -- percentage of body surface burnt (any degree)
  infectionOrRadiation : Bool  -- proven exposure to infection or harmful radiation
  deriving Repr

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Lesão grave" test (items 1 to 6). -/
def lesaoGrave (i : InjuryFacts) : Bool :=
  (decide (48 < i.hospitalHours) && decide (i.hospitalStartDay ≤ 7))
  || i.fractureNonSimpleFingerNose || i.severeLaceration || i.internalOrgan
  || i.burn2or3Degree || decide (5 < i.burnBodyPct) || i.infectionOrRadiation

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Lesão mortal": the injury necessarily and directly causes
death immediately or within 30 days of the accident (`deathDay` = days after the accident). -/
def lesaoMortal (causesDeathDirectly : Bool) (deathDay : Option Nat) : Bool :=
  causesDeathDirectly && match deathDay with
    | some k => decide (k ≤ 30)
    | none => false

/-- Circumstances of item 1) a) to c) and the exclusions that follow it. -/
structure PersonFacts where
  fatalOrSerious : Bool
  onBoard : Bool
  directContact : Bool      -- including parts detached from the aircraft
  jetBlast : Bool
  naturalCauses : Bool
  selfOrThirdPartyInflicted : Bool
  stowawayOutsideNormalAreas : Bool
  deriving Repr

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Acidente" item 1): fatal or serious injury in a listed
circumstance, unless one of the exclusions applies. -/
def personCriterion (p : PersonFacts) : Bool :=
  p.fatalOrSerious && (p.onBoard || p.directContact || p.jetBlast)
  && !(p.naturalCauses || p.selfOrThirdPartyInflicted || p.stowawayOutsideNormalAreas)

structure DamageFacts where
  damageOrStructuralFailure : Bool
  altersCharacteristics : Bool    -- 2) a)
  majorRepairOrReplacement : Bool -- 2) b)
  limitedToEngine : Bool          -- engine failure, damage limited to engine, cowlings or accessories
  limitedToMinorParts : Bool      -- propellers, wing tips, antennas, tyres, brakes, fairings, small dents or holes
  deriving Repr

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Acidente" item 2): damage with consequence a) or b),
unless limited to the engine or to the listed minor parts. -/
def damageCriterion (d : DamageFacts) : Bool :=
  d.damageOrStructuralFailure && (d.altersCharacteristics || d.majorRepairOrReplacement)
  && !(d.limitedToEngine || d.limitedToMinorParts)

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Acidente": an occurrence linked to the operation of an
aircraft between boarding with intent to fly and disembarkation of all, with item 1), 2) or 3). -/
def acidente (inOperationWindow : Bool) (p : PersonFacts) (d : DamageFacts) (missingOrInaccessible : Bool) : Bool :=
  inOperationWindow && (personCriterion p || damageCriterion d || missingOrInaccessible)

inductive Event | accident | seriousIncident | incident
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). Classification: "incidente" is an occurrence that is not an
accident and affects or may affect safety; "incidente grave" when circumstances show an accident was imminent. -/
def classify (isAccident affectsSafety accidentImminent : Bool) : Option Event :=
  if isAccident then some .accident
  else if affectsSafety then (if accidentImminent then some .seriousIncident else some .incident)
  else none

/-- Source: DL 318/1999 [corpo] art. 2 (vigor 1900-01-01). "Aeronave de Estado": used in military, customs or police
services; "aeronave civil" is any other aircraft at the time of the occurrence. -/
def aeronaveCivil (military customs police : Bool) : Bool := !(military || customs || police)

/-- Engine-only damage never makes an accident by itself (needs a person criterion or disappearance). -/
theorem engine_only_damage_not_accident (w : Bool) (p : PersonFacts) (d : DamageFacts) (m : Bool)
    (he : d.limitedToEngine = true) (hp : personCriterion p = false) (hm : m = false) :
    acidente w p d m = false := by
  simp [acidente, damageCriterion, he, hp, hm]

/-- A stowaway hidden outside normal areas never triggers item 1), whatever the injury. -/
theorem stowaway_excluded (p : PersonFacts) (h : p.stowawayOutsideNormalAreas = true) :
    personCriterion p = false := by
  simp [personCriterion, h]

/-- Exactly 48 hours of hospitalisation is not enough; 49 hours starting on day 7 is. -/
theorem lesaoGrave_48h_edge (i : InjuryFacts) (h0 : i.fractureNonSimpleFingerNose = false)
    (h1 : i.severeLaceration = false) (h2 : i.internalOrgan = false) (h3 : i.burn2or3Degree = false)
    (h4 : i.burnBodyPct ≤ 5) (h5 : i.infectionOrRadiation = false) :
    lesaoGrave { i with hospitalHours := 48 } = false ∧
    lesaoGrave { i with hospitalHours := 49, hospitalStartDay := 7 } = true := by
  have : decide (5 < i.burnBodyPct) = false := by simp; omega
  simp [lesaoGrave, h0, h1, h2, h3, h5, this]

/-! ## Art. 17 — notification -/

/-- Source: DL 318/1999 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Aircraft types expressly covered. -/
inductive AircraftType | mannedBalloon | airship | glider | aeroplane | helicopter | gyroplane | ultralight
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Notification is compulsory for every accident and
incident in Portuguese territory or airspace, whatever the registration or nationality mark. -/
def notificationCompulsory (_t : AircraftType) (inPortugueseJurisdiction : Bool) (_ev : Event) : Bool :=
  inPortugueseJurisdiction

/-- Source: DL 318/1999 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Entities bound to notify. -/
inductive Notifier | commander | operatorOrOwner | aerodromeDirector | atcController | policeMilitary
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Who must notify an occurrence in Portugal
(c) and d) only where the occurrence is in their area; police and military under n.º 4). -/
def mustNotify (n : Notifier) (inTheirArea : Bool) : Bool :=
  match n with
  | .commander | .operatorOrOwner => true
  | .aerodromeDirector | .atcController => inTheirArea
  | .policeMilitary => inTheirArea

/-- Source: DL 318/1999 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Deadline to notify GPIAA, in hours after the
occurrence: 6 h for accidents and serious incidents, 48 h for the others. -/
def notifyDeadlineHours : Event → Nat
  | .accident | .seriousIncident => 6
  | .incident => 48

/-- Source: DL 318/1999 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Notification on time. -/
def notifiedOnTime (ev : Event) (hoursAfter : Nat) : Bool := decide (hoursAfter ≤ notifyDeadlineHours ev)

/-- Source: DL 318/1999 [corpo] art. 17 n.º 6 (vigor 1900-01-01). Occurrence abroad: GPIAA must be informed (as soon
as possible, no fixed period) only of accidents and serious incidents, with a Portuguese-registered aircraft or one
operated by an operator seated or resident in Portugal. -/
def mustInformAbroad (ev : Event) (ptRegistered ptOperator : Bool) : Bool :=
  (ev != .incident) && (ptRegistered || ptOperator)

theorem abroad_minor_incident_no_duty (r o : Bool) : mustInformAbroad .incident r o = false := by
  simp [mustInformAbroad]

/-! ## Art. 25, 26 — reports -/

/-- Source: DL 318/1999 [corpo] art. 25 n.º 2 (vigor 1900-01-01). GPIAA sends the preliminary report within 30 days
after the date of the accident. -/
def preliminaryReportDeadline (accident : Date) : Date := accident.addDays 30

def preliminaryReportOnTime (accident sent : Date) : Bool := decide (sent ≤ preliminaryReportDeadline accident)

/-- Source: DL 318/1999 [corpo] art. 25 n.º 3 (vigor 1900-01-01). An interim report with recommendations is due when
an urgent prevention need is detected during the investigation. -/
def interimReportDue (urgentPreventionNeed : Bool) : Bool := urgentPreventionNeed

/-- Source: DL 318/1999 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Publication target: 12 months from the accident,
"se possível". Publication later than the target is a breach only if earlier publication was possible. -/
def finalReportTarget (accident : Date) : Date := plusYears accident 1

/-- Source: DL 318/1999 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Breach of the publication target. -/
def finalReportLate (accident published : Date) (timelyWasPossible : Bool) : Bool :=
  timelyWasPossible && decide (finalReportTarget accident < published)

/-- Source: DL 318/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The final report must not identify the persons
involved. -/
def finalReportCompliant (identifiesPersons : Bool) : Bool := !identifiesPersons

theorem finalReport_impossible_never_late (a p : Date) : finalReportLate a p false = false := rfl

/-! ## Art. 28, 29 — reopening and retention -/

/-- Source: DL 318/1999 [corpo] art. 28 (vigor 1900-01-01). GPIAA must reopen when new facts or relevant evidence
arise within the 10 years after homologation of the final report. -/
def mustReopen (homologation factsArise : Date) (newFacts : Bool) : Bool :=
  newFacts && decide (homologation ≤ factsArise) && decide (factsArise ≤ plusYears homologation 10)

/-- Source: DL 318/1999 [corpo] art. 29 (vigor 1900-01-01). Documentation kept 10 years from homologation of the final
report or, after a reopening, of the report from the reopening. -/
def retentionEnd (homologation : Date) (reopenedHomologation : Option Date) : Date :=
  plusYears (reopenedHomologation.getD homologation) 10

/-- Whenever a reopening is due, the documentation of the first investigation is still held. -/
theorem art29_docs_held_during_reopening_window (h e : Date) (hr : mustReopen h e true = true) :
    e ≤ retentionEnd h none := by
  simp [mustReopen] at hr
  exact hr.2

/-- A reopening (homologated no earlier than the original report) can only extend retention. -/
theorem art29_reopening_extends (h h' : Date) (hle : h ≤ h') :
    retentionEnd h none ≤ retentionEnd h (some h') := by
  show (plusYears h 10).key ≤ (plusYears h' 10).key
  rw [plusYears_key, plusYears_key]
  have : h.key ≤ h'.key := hle
  omega

/-! ## Art. 30, 31 — costs and the late-reimbursement coima -/

/-- Source: DL 318/1999 [corpo] art. 30 n.os 1 a 3 (vigor 1900-01-01). Expert costs are borne by the operator; what
GPIAA advanced must be reimbursed within 90 days of the notification. -/
def reimbursementDeadline (notified : Date) : Date := notified.addDays 90

/-- Source: DL 318/1999 [corpo] art. 31 (vigor 1900-01-01). Offence: reimbursement not made within the legal period
(negligence included). `paid = none` means not paid at all. -/
def lateReimbursementOffence (notified : Date) (paid : Option Date) : Bool :=
  match paid with
  | none => true
  | some p => decide (reimbursementDeadline notified < p)

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Escudos
  hi : Escudos
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 31 (vigor 1900-01-01). Fixed floor and cap: 50 000$00–750 000$00 (natural
person), 100 000$00–9 000 000$00 (legal person). -/
def art31Bounds : Person → Frame
  | .singular => ⟨50000, 750000⟩
  | .colectiva => ⟨100000, 9000000⟩

def clampTo (b : Frame) (x : Nat) : Nat := min b.hi (max b.lo x)

/-- Source: DL 318/1999 [corpo] art. 31 (vigor 1900-01-01). Coima frame: one tenth to one half of the unpaid
reimbursement, each limit clamped into the fixed floor and cap. -/
def art31Frame (p : Person) (unpaid : Escudos) : Frame :=
  let b := art31Bounds p
  ⟨clampTo b ((unpaid + 9) / 10), clampTo b (unpaid / 2)⟩

/-- Literal intersection reading: [max(amount/10, floor), min(amount/2, cap)]. -/
def art31Literal (p : Person) (unpaid : Escudos) : Frame :=
  let b := art31Bounds p
  ⟨max b.lo ((unpaid + 9) / 10), min b.hi (unpaid / 2)⟩

theorem art31_frame_nonempty (p : Person) (u : Escudos) : (art31Frame p u).lo ≤ (art31Frame p u).hi := by
  unfold Escudos at *; cases p <;> simp only [art31Frame, art31Bounds, clampTo] <;> omega

theorem art31_frame_within_bounds (p : Person) (u : Escudos) :
    (art31Bounds p).lo ≤ (art31Frame p u).lo ∧ (art31Frame p u).hi ≤ (art31Bounds p).hi := by
  unfold Escudos at *; cases p <;> simp only [art31Frame, art31Bounds, clampTo] <;> omega

/-- Read as a pure intersection, the frame is empty when half the debt is under the floor. -/
theorem art31_literal_empty_small (u : Escudos) (h : u < 100000) :
    (art31Literal .singular u).hi < (art31Literal .singular u).lo := by
  simp only [art31Literal, art31Bounds]; unfold Escudos at *; omega

/-- ... and when a tenth of the debt exceeds the cap. -/
theorem art31_literal_empty_large (u : Escudos) (h : 7500000 < u) :
    (art31Literal .singular u).hi < (art31Literal .singular u).lo := by
  simp only [art31Literal, art31Bounds]; unfold Escudos at *; omega

/-! ## Art. 32, 33, 34 — coimas, accessory sanctions, revenue -/

/-- Source: DL 318/1999 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Offenders liable for breach of art. 17 n.os 1, 2, 3,
5 and 6: commander, owner or operator of the aircraft involved. -/
def art32Liable : Notifier → Bool
  | .commander | .operatorOrOwner => true
  | _ => false

theorem art32_controller_not_liable : art32Liable .atcController = false ∧ art32Liable .aerodromeDirector = false :=
  ⟨rfl, rfl⟩

/-- Source: DL 318/1999 [corpo] art. 32 n.os 1 e 2 (vigor 1900-01-01). Frame: 200 000$00–750 000$00 (natural person),
500 000$00–3 000 000$00 (legal person); both limits halved for a non-serious incident. -/
def art32Frame (p : Person) (ev : Event) : Frame :=
  let base : Frame := match p with
    | .singular => ⟨200000, 750000⟩
    | .colectiva => ⟨500000, 3000000⟩
  if ev = .incident then ⟨base.lo / 2, base.hi / 2⟩ else base

/-- The halved legal-person frame overlaps the full natural-person frame. -/
theorem art32_halved_colectiva_vs_singular :
    art32Frame .colectiva .incident = ⟨250000, 1500000⟩ ∧ art32Frame .singular .accident = ⟨200000, 750000⟩ := by
  decide

/-- Source: DL 318/1999 [corpo] art. 33 (vigor 1900-01-01). Accessory sanctions. -/
inductive Accessory | suspendLicences | suspendAirworthiness | banForeignFlights
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 33 (vigor 1900-01-01). Available only for accidents and serious incidents punished
under art. 32 n.º 1; b) only for national aircraft owned/operated by the offender; c) only for foreign operators or
owners of foreign-registered aircraft. -/
def accessoryAvailable (ev : Event) (offenceUnder32_1 : Bool) (s : Accessory)
    (nationalAircraft foreignOperatorOrAircraft : Bool) : Bool :=
  (ev != .incident) && offenceUnder32_1 &&
  match s with
  | .suspendLicences => true
  | .suspendAirworthiness => nationalAircraft
  | .banForeignFlights => foreignOperatorOrAircraft

theorem no_accessory_for_minor_incident (o : Bool) (s : Accessory) (n f : Bool) :
    accessoryAvailable .incident o s n f = false := by
  simp [accessoryAvailable]

/-- Source: DL 318/1999 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Coima revenue: 40 % to GPIAA, the rest to the State
(in units of 1/100 escudo, exact). -/
def revenueGPIAA (coima : Escudos) : Nat := coima * 40
def revenueState (coima : Escudos) : Nat := coima * 100 - revenueGPIAA coima

theorem art34_split_exact (c : Escudos) : revenueGPIAA c + revenueState c = c * 100 := by
  simp [revenueGPIAA, revenueState]; omega

/-! ## Art. 35 — transition -/

/-- Source: DL 318/1999 [corpo] art. 35 n.º 3 (vigor 1900-01-01). GPIAA installation becomes effective 60 days after
the appointment of its director. -/
def installationDate (directorAppointed : Date) : Date := directorAppointed.addDays 60

inductive Office | gpsa | gpiaa
  deriving DecidableEq, Repr

/-- Source: DL 318/1999 [corpo] art. 35 n.os 2 e 3 (vigor 1900-01-01). Until installation the Gabinete de Prevenção e
Segurança Aeronáutica keeps working; from installation on, GPIAA. -/
def officeInCharge (directorAppointed today : Date) : Office :=
  if today < installationDate directorAppointed then .gpsa else .gpiaa

end Law.Acts.DL_318_1999.P007
