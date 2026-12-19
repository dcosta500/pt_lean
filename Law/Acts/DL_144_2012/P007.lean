import Law.Common

/-!
# DL 144/2012 (inspeção técnica de veículos), articles 3-A, 5, 7, 13, 14, 15, 16, 18

## Articles formalized
* 3-A (definições): b) motor vehicle (design speed above 25 km/h), a) vehicle (motor vehicle not on rails, or its
  trailer), g) vehicle of historic interest (declaration plus the three cumulative conditions i)-iii)).
* 5 (procedimentos): n.º 4 facultative inspections never change the periodicity; n.º 5 approval in extraordinary or
  new-registration inspections valid for 90 days; n.ºs 6-7 when a periodic inspection ficha must be issued.
* 7 (periodicidade): n.º 1 deadline on the day and month of the initial registration (year from anexo I, a
  parameter); n.º 2 semiannual deadline; n.º 3 three-month early window; n.º 4 when an extraordinary inspection
  resets the periodicity; n.º 5 change of periodicity voids the ficha.
* 13 (reprovação): n.º 1 failure rule; n.ºs 2-3 use restrictions; n.ºs 4-6 re-inspection periods (30 / 15 / 30
  days).
* 14 (contraordenações): n.º 2 a)-c) coima frames (250-1250 €, or 120-600 € for motociclo, triciclo, quadriciclo);
  d) the frame of Código da Estrada art. 85 (not read; a parameter).
* 15 n.º 1 (90 days after publication for the regulations), n.º 2 (old regulations survive until replaced),
  18 n.º 1 (entry into force 30 days after publication), 16 (evaluation five years after entry into force).

## Modelling choices and readings
* Publication date 2012-07-11 is taken from the act's DRE header (Diário da República n.º 133/2012, Série I).
  "N dias após a publicação" is read as publication date + N calendar days (no counting rule is stated).
* Art. 7: the year in which an inspection falls due depends on anexo I (not in this batch), so it is an input. Months
  are counted by month index; "três meses anteriores" means from the same day three months before the deadline.
* Art. 7 n.º 2: "no sexto mês após a correspondente inspeção anual" anchors the semiannual deadline on the month of
  the annual inspection actually performed, not on the registration month. Since n.º 3 allows the annual inspection
  up to three months early, the semiannual deadline can move up to three months earlier
  (`semiannual_shift_early`). Read literally; noted, not a finding (the text chooses this anchor deliberately).
* Art. 13 n.º 1: "mais de cinco deficiências do tipo 1" is `> 5`; a vehicle with 1-5 type-1 deficiencies and no
  other cause is approved "com deficiências do tipo 1" (n.º 4).
* Art. 13 n.º 5 is read as applying whenever the reprovação follows an inspection whose earlier deficiencies were
  not corrected in time (`prevNotCorrected`), with the 15-day period replacing the 30 of n.º 4.
* Judgment or external facts (IMT declaration, model no longer manufactured, historic conservation, "dentro da
  periodicidade", IMT deliberation of 5 n.º 7, whether art. 4 n.ºs 2-3 inspections are mandatory) are `Bool` inputs.

## Findings
None.

## Notes
* Art. 5 n.º 6 says the ficha issued after an extraordinary inspection is "sem alteração da mesma [periodicidade]",
  while 7 n.º 4 lets an extraordinary inspection inside the three-month window reset it. `ficha_readings_differ`
  shows the two only diverge in that window; read as 7 n.º 4 being the special rule. Not a finding.
* Art. 7 n.º 1 ties the deadline to "dia e mês" of the initial registration; for a 29 February registration the
  deadline day does not exist in common years (`feb29_deadline_invalid`), and likewise for day 31 in the semiannual
  month of 7 n.º 2. The act does not say how to handle it.
* Art. 15 n.º 1 and 18 n.º 1 are spent dates (2012-10-09 and 2012-08-10); kept as computed facts.

## Left out
Definitions in 3-A c)-f), h)-q) (vocabulary only); 5 n.ºs 1-3 (what is observed, by annex); 14 n.ºs 1 and 3
(competent entities, processing under the Código da Estrada); the vehicle-document seizure of 13 n.º 7 is modelled
only as a Bool consequence (Código da Estrada art. 161 not read).
-/

namespace Law.Acts.DL_144_2012.P007

open Law

/-! ## Article 3-A -/

/-- Source: DL 144/2012 [decreto] art. 3-A b) (vigor 2018-01-01). Motor vehicle: wheeled, with a propulsion engine,
self-moving, and maximum design speed above 25 km/h. -/
def isMotorVehicle (wheeled hasEngine selfPropelled : Bool) (designSpeedKmh : Nat) : Bool :=
  wheeled && hasEngine && selfPropelled && designSpeedKmh > 25

/-- Source: DL 144/2012 [decreto] art. 3-A a) (vigor 2018-01-01). Vehicle: a motor vehicle that does not run on
rails, or its trailer. -/
def isVehicle (motorVehicle onRails isTrailerOfSuch : Bool) : Bool :=
  (motorVehicle && !onRails) || isTrailerOfSuch

/-- Whole years elapsed from `a` to `b` (0 if `b` is before `a`). -/
def yearsElapsed (a b : Date) : Nat :=
  if b.m * 100 + b.d < a.m * 100 + a.d then b.y - a.y - 1 else b.y - a.y

/-- Source: DL 144/2012 [decreto] art. 3-A g) (vigor 2018-01-01). Vehicle of historic interest: declaration by a
public-utility entity recognized by the IMT, and cumulatively i) manufactured OR first registered at least 30 years
before `today`, ii) model no longer manufactured, iii) historically conserved in original state. -/
def isHistoric (declaration : Bool) (manufactured firstRegistered today : Date)
    (modelDiscontinued conservedOriginal : Bool) : Bool :=
  declaration
    && (decide (30 ≤ yearsElapsed manufactured today) || decide (30 ≤ yearsElapsed firstRegistered today))
    && modelDiscontinued && conservedOriginal

/-- 25 km/h exactly is not enough: the threshold is strict. -/
theorem speed_25_not_motor : isMotorVehicle true true true 25 = false ∧ isMotorVehicle true true true 26 = true := by
  decide

/-- Age condition i) is met by either date: a vehicle manufactured 30 years ago qualifies on age even if registered
much later (e.g. an imported vehicle first registered 5 years ago). -/
theorem historic_age_either_date :
    isHistoric true ⟨1990, 1, 1⟩ ⟨2021, 1, 1⟩ ⟨2026, 12, 15⟩ true true = true := by decide

/-- Without the declaration no vehicle is historic, however old. -/
theorem historic_needs_declaration (m r t : Date) (a b : Bool) : isHistoric false m r t a b = false := by
  simp [isHistoric]

/-! ## Article 7 -/

/-- Month index `y*12 + (m-1)` for month arithmetic. -/
def monthIdx (y m : Nat) : Nat := y * 12 + (m - 1)

/-- Year and month from a month index. -/
def ofMonthIdx (i : Nat) : Nat × Nat := (i / 12, i % 12 + 1)

/-- Source: DL 144/2012 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Deadline of a periodic inspection: the day and
month of the initial registration, in the year `dueYear` given by the periodicity of anexo I. -/
def periodicDeadline (initialReg : Date) (dueYear : Nat) : Date := ⟨dueYear, initialReg.m, initialReg.d⟩

/-- Source: DL 144/2012 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Semiannual deadline: the day of the initial
registration, in the sixth month after the corresponding annual inspection. -/
def semiannualDeadline (initialReg annualInspection : Date) : Date :=
  let p := ofMonthIdx (monthIdx annualInspection.y annualInspection.m + 6)
  ⟨p.1, p.2, initialReg.d⟩

/-- Source: DL 144/2012 [decreto] art. 7 n.º 3 (vigor 1900-01-01). First day of the early window: the same day three
months before the deadline. -/
def windowStart (deadline : Date) : Date :=
  let p := ofMonthIdx (monthIdx deadline.y deadline.m - 3)
  ⟨p.1, p.2, deadline.d⟩

/-- Source: DL 144/2012 [decreto] art. 7 n.ºs 1 e 3 (vigor 1900-01-01). A periodic inspection on `t` is on time iff
it falls in the three months before the deadline, up to and including the deadline. -/
def onTime (deadline t : Date) : Bool := decide (windowStart deadline ≤ t) && decide (t ≤ deadline)

/-- Source: DL 144/2012 [decreto] art. 7 n.º 4 (vigor 1900-01-01). An extraordinary inspection resets the
periodicity only when performed in the three months before the deadline of the corresponding periodic inspection. -/
def extraordinaryResetsPeriodicity (deadline t : Date) : Bool := onTime deadline t

/-- Source: DL 144/2012 [decreto] art. 7 n.º 5 (vigor 1900-01-01). After a change of technical characteristics or
use that changes the periodicity, the previous ficha has no effect and the vehicle must be inspected under the new
periodicity. Returns (ficha still valid, new periodic inspection required). -/
def periodicityChange (changed : Bool) : Bool × Bool := (!changed, changed)

/-- Registration 2020-05-31, annual inspection done on time but early (2024-03-01): the semiannual deadline falls on
31 September 2024, a non-existent date. And an annual inspection done three months early pulls the semiannual
deadline three months earlier than one done on the deadline. -/
theorem semiannual_shift_early :
    semiannualDeadline ⟨2020, 5, 31⟩ ⟨2024, 3, 1⟩ = ⟨2024, 9, 31⟩ ∧ (⟨2024, 9, 31⟩ : Date).valid = false ∧
    onTime (periodicDeadline ⟨2020, 5, 31⟩ 2024) ⟨2024, 3, 1⟩ = true ∧
    semiannualDeadline ⟨2020, 5, 31⟩ ⟨2024, 5, 31⟩ = ⟨2024, 11, 31⟩ := by decide

/-- A vehicle first registered on 29 February has no literal deadline day in a common year. -/
theorem feb29_deadline_invalid : (periodicDeadline ⟨2020, 2, 29⟩ 2025).valid = false := by decide

/-- The deadline itself is always inside its own window. -/
theorem deadline_on_time (d : Date) (hm : 1 ≤ d.m) (hm' : d.m ≤ 12) (hy : 1 ≤ d.y) : onTime d d = true := by
  simp only [onTime, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · show (windowStart d).key ≤ d.key
    simp only [windowStart, ofMonthIdx, monthIdx, Date.key]
    omega
  · exact Nat.le_refl _

/-! ## Article 5 -/

/-- Inspection kinds. -/
inductive Kind | periodic | extraordinary | registration | facultative
  deriving DecidableEq, Repr

/-- Source: DL 144/2012 [decreto] art. 5 n.º 5 (vigor 2023-06-05). Approval in an extraordinary or new-registration
inspection is valid for 90 days: last day of validity (none for other kinds). -/
def approvalValidUntil (k : Kind) (approvalDay : Nat) : Option Nat :=
  match k with
  | .extraordinary | .registration => some (approvalDay + 90)
  | _ => none

/-- Source: DL 144/2012 [decreto] art. 5 n.ºs 6 e 7 (vigor 2023-06-05). After an extraordinary or new-registration
inspection a periodic inspection ficha is issued when the vehicle is within its periodicity, unless an IMT
deliberation excludes the case. -/
def issuePeriodicFicha (k : Kind) (withinPeriodicity imtExcluded : Bool) : Bool :=
  (k == .extraordinary || k == .registration) && withinPeriodicity && !imtExcluded

/-- Source: DL 144/2012 [decreto] art. 5 n.º 4 (vigor 2023-06-05), art. 7 n.º 4 (vigor 1900-01-01). Whether an
inspection of kind `k` on `t` changes the periodicity: periodic ones do; facultative never; extraordinary only in
the three-month window. -/
def resetsPeriodicity (k : Kind) (deadline t : Date) : Bool :=
  match k with
  | .periodic => true
  | .facultative => false
  | .extraordinary => extraordinaryResetsPeriodicity deadline t
  | .registration => false

/-- Reading of 5 n.º 6 alone: an extraordinary inspection never changes periodicity. It differs from 7 n.º 4 exactly
when the extraordinary inspection falls in the window. -/
theorem ficha_readings_differ (deadline t : Date) :
    resetsPeriodicity .extraordinary deadline t ≠ false ↔ onTime deadline t = true := by
  simp [resetsPeriodicity, extraordinaryResetsPeriodicity]

/-! ## Article 13 -/

/-- Result of an inspection. -/
structure Findings where
  type1 : Nat
  type2 : Nat
  type3 : Nat
  /-- type-2 deficiency in steering, suspension or braking -/
  type2Critical : Bool
  /-- earlier noted deficiencies (other than the vehicle ID document) not corrected -/
  prevNotCorrected : Bool

/-- Source: DL 144/2012 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Failure: more than five type-1 deficiencies,
any type-2 or type-3 deficiency, or uncorrected earlier deficiencies (vehicle ID document excepted). -/
def reproved (f : Findings) : Bool :=
  f.type1 > 5 || f.type2 + f.type3 ≥ 1 || f.prevNotCorrected

/-- Source: DL 144/2012 [decreto] art. 13 n.º 2 (vigor 1900-01-01). May carry passengers or cargo: not while a
type-2 deficiency in steering, suspension or braking stands unapproved. -/
def mayCarryLoad (f : Findings) : Bool := !(f.type2Critical && f.type2 ≥ 1)

/-- Source: DL 144/2012 [decreto] art. 13 n.º 3 (vigor 1900-01-01). With a type-3 deficiency the vehicle may only
travel to the repair place and back to the inspection centre. -/
def mayTravel (f : Findings) (toRepairOrBack : Bool) : Bool := f.type3 = 0 || toRepairOrBack

/-- Source: DL 144/2012 [decreto] art. 13 n.º 7 (vigor 1900-01-01). Breach of n.º 3 entails seizure of the vehicle
identification document (besides the coima of art. 14 n.º 2 b)). -/
def documentSeized (f : Findings) (toRepairOrBack travelling : Bool) : Bool :=
  travelling && !mayTravel f toRepairOrBack

/-- Source: DL 144/2012 [decreto] art. 13 n.ºs 4, 5 e 6 (vigor 1900-01-01). Days to return for confirmation of the
corrections: 30 after approval with type-1 deficiencies or after failure; 15 after a failure where the previous
deficiencies were not corrected in time; 30 after failing an extraordinary or new-registration inspection; none if
approved clean. -/
def reinspectionDays (k : Kind) (f : Findings) : Option Nat :=
  match k with
  | .extraordinary | .registration => if reproved f then some 30 else none
  | _ =>
    if reproved f then (if f.prevNotCorrected then some 15 else some 30)
    else if f.type1 ≥ 1 then some 30 else none

/-- Approved-with-deficiencies band: up to five type-1 deficiencies and nothing else is a pass. -/
theorem five_type1_pass : reproved ⟨5, 0, 0, false, false⟩ = false ∧ reproved ⟨6, 0, 0, false, false⟩ = true := by
  decide

/-- A single type-2 deficiency fails, while five type-1 do not. -/
theorem one_type2_fails (a : Nat) (c : Bool) : reproved ⟨a, 1, 0, c, false⟩ = true := by
  simp [reproved]

/-- The 15-day period is never longer than the ordinary 30, and only arises after a failure. -/
theorem reinspection_15_only_on_failure (k : Kind) (f : Findings) :
    reinspectionDays k f = some 15 → reproved f = true ∧ f.prevNotCorrected = true := by
  cases k <;> cases h : reproved f <;> cases h2 : f.prevNotCorrected <;>
    simp [reinspectionDays, h, h2] <;> split <;> simp

/-! ## Article 14 -/

/-- Vehicle category for the coima frame. -/
inductive Cat | motoTriQuad | other
  deriving DecidableEq, Repr

/-- Infractions of art. 14 n.º 2. -/
inductive Infraction
  /-- a) use without periodic inspection (art. 7), or without the art. 4 n.ºs 2-3 inspections when mandatory -/
  | noInspection
  /-- b) use in breach of art. 13 n.ºs 2-3 -/
  | breach13
  /-- c) missing extraordinary inspection ordered under Código da Estrada art. 116 -/
  | noExtraordinary
  /-- d) driver not carrying the ficha of art. 9 n.ºs 1, 2 or 4 -/
  | noFicha
  deriving DecidableEq, Repr

/-- Source: DL 144/2012 [decreto] art. 14 n.º 2 a), b), c) e d) (vigor 1900-01-01). Coima frame in cents (min, max):
250-1250 € (120-600 € for motociclo, triciclo, quadriciclo) for a)-c); for d) the frame of Código da Estrada
art. 85, given as parameter `ce85`. -/
def coimaFrame (ce85 : Cents × Cents) : Infraction → Cat → Cents × Cents
  | .noFicha, _ => ce85
  | _, .motoTriQuad => (12000, 60000)
  | _, .other => (25000, 125000)

/-- Source: DL 144/2012 [decreto] art. 14 n.º 2 a) (vigor 1900-01-01). Infraction a) is committed when the vehicle
is used without the periodic inspection due, or without a mandatory art. 4 n.ºs 2-3 inspection. -/
def infractionA (used periodicMissing art4Mandatory art4Missing : Bool) : Bool :=
  used && (periodicMissing || (art4Mandatory && art4Missing))

/-- Source: DL 144/2012 [decreto] art. 14 n.º 2 b) (vigor 1900-01-01), art. 13 n.ºs 2-3 (vigor 1900-01-01).
Infraction b): carrying passengers/cargo against 13 n.º 2, or travelling against 13 n.º 3. -/
def infractionB (f : Findings) (carrying travelling toRepairOrBack : Bool) : Bool :=
  (carrying && !mayCarryLoad f) || (travelling && !mayTravel f toRepairOrBack)

/-- For a)-c) the light-category frame is pointwise below the general one, and each maximum is five times the
minimum. -/
theorem frames_ordered (ce : Cents × Cents) (i : Infraction) (hi : i ≠ .noFicha) :
    (coimaFrame ce i .motoTriQuad).1 < (coimaFrame ce i .other).1 ∧
    (coimaFrame ce i .motoTriQuad).2 < (coimaFrame ce i .other).2 ∧
    (coimaFrame ce i .other).2 = 5 * (coimaFrame ce i .other).1 ∧
    (coimaFrame ce i .motoTriQuad).2 = 5 * (coimaFrame ce i .motoTriQuad).1 := by
  cases i <;> simp_all [coimaFrame]

/-- The two frames overlap: 250 € to 600 € is in both. -/
theorem frames_overlap : (coimaFrame (0, 0) .noInspection .other).1 ≤ (coimaFrame (0, 0) .noInspection .motoTriQuad).2 := by
  decide

/-! ## Articles 15, 16, 18 -/

/-- Source: DL 144/2012 [decreto] art. 18 n.º 1 (vigor 2025-03-13). Publication date (from the DRE header) used by
arts. 15 and 18. -/
def publication : Date := ⟨2012, 7, 11⟩

/-- Source: DL 144/2012 [decreto] art. 18 n.º 1 (vigor 2025-03-13). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 144/2012 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Regulations due within 90 days of publication. -/
def regulationsDeadline : Date := publication.addDays 90

/-- Source: DL 144/2012 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Regulations made under DL 554/99 stay in force
until replaced by the new ones. -/
def oldRegulationInForce (replaced : Bool) : Bool := !replaced

/-- Source: DL 144/2012 [decreto] art. 16 (vigor 1900-01-01). The IMT evaluation is due once five years have passed
since entry into force. -/
def evaluationDue (today : Date) : Bool := decide (5 ≤ yearsElapsed entryIntoForce today)

theorem spent_dates :
    entryIntoForce = ⟨2012, 8, 10⟩ ∧ regulationsDeadline = ⟨2012, 10, 9⟩ ∧
    evaluationDue ⟨2017, 8, 9⟩ = false ∧ evaluationDue ⟨2017, 8, 10⟩ = true := by decide +kernel

end Law.Acts.DL_144_2012.P007
