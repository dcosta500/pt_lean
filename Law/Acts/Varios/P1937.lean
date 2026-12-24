import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1937: Portaria 29-A/2022 art. 8 (PRR student housing prices), Portaria 282/2023 (Programa Qualifica
# Indústria), Portaria 105/2024 (registration of study cycles), RAR 80-B/1999 (Portugal-Macau transfer of sentenced
# persons), DLR 26/2003/M (Madeira planning), DLR 19/2011/M (vehicle inspection), DLR 20/2012/A (quarry caução),
# DL 42794/1959 art. 20 (PSP social services revenue), DL 3/1974 arts. 3, 11, 12 (spirits seals)

## Articles formalized
* Portaria 29-A/2022 [decreto] art. 8: monthly cap per bed for the three recipient groups.
* Portaria 282/2023 arts. 3 (access requirements a)-j), n.º 2 large firms up to 100 workers), 4 (50 % base rate plus
  one majoração, 70 % ceiling, unit costs 7,12 € and 7,50 €, VF/CE/incentive formulas, 200 hours per worker),
  5 (training-plan constraints; n.º 3 hours not counted for CT art. 131), 10 (non-cumulation),
  15 n.º 5 (evaluation within one year of entry into force), 18 (in force 2023-09-15, effects until 2024-12-31).
* Portaria 105/2024 arts. 6 and 11 (60-day decision, tacit approval), 18 (n.º 1 outside SIMGES, n.º 2 public form
  until 2024-11-01, n.º 4 who publishes which registration).
* RAR 80-B/1999 arts. 3 (transfer conditions, n.º 2 exceptional agreement on c)), 19 (effect of denunciation, n.º 3).
* DLR 26/2003/M arts. 12 (20-day opinion), 15 (ALRAM approval unless budget-alteration driven; 20-day opinion),
  16 (execution reports by the end of the 3rd quarter after the period).
* DLR 19/2011/M arts. 4 (two business days' prior notice), 5 (n.º 1 two-year deadline, start a parameter;
  n.º 2 five-year replacement duty, caducity), 6 (n.º 2 10 / 12,5 / 15 % by year).
* DLR 20/2012/A art. 1 (caução reduced to 25 % until 2023-12-31; suspension for unstarted parcels; existing cauções
  only on request and without execution circumstances; n.º 4 exclusion).
* DL 42794/1959 art. 20 (g: 50 % of PSP receipts without special application; § único ministerial authorisation).
* DL 3/1974 arts. 3 (n.os 3-4 provisional registration, 6-month-old inspection, 60 days from publication),
  11 (n.º 2 halving below price thresholds per capacity class; n.º 3 tax outside the transaction-tax base),
  12 (1$00 to J.N.V./A.G.A., State share, compensation funds).

Triaged: Portaria 105/2024 art. 4 (organisational).

## Modelling choices and readings
* Units: money in cents (escudo amounts in centavos), rates in milli-percent; `scaled` results are in 10⁻⁵ of the unit.
* "No prazo de N dias a contar de X": last day is X + N calendar days (`withinDays`). Months and years are added on
  the calendar with the day clamped (`addMonths`).
* Portaria 29-A/2022 art. 8 c): «não pode exceder mais de 40 % dos valores máximos referidos na alínea anterior» is
  garbled; two readings are modelled (`StaffReading`): the cap is 40 % of the b) cap (literal), or the b) cap may be
  exceeded by at most 40 % (140 %). `staff_readings_differ` shows the gap; under the literal reading staff (who are
  only supletive recipients under art. 4 c)) pay at most 40 % of what students pay (`literal_staff_below_students`).
  Noted, not reported as a finding: the text does not say which reading is meant. The b) cap is a parameter.
* Portaria 282/2023 art. 4 n.º 3: «acrescida de uma das majorações» read as one majoração, the most favourable one
  the applicant qualifies for. Under that reading the 70 % ceiling never binds (`ceiling_never_binds`); it would only
  bind if majorações were cumulated (`cumulative_would_exceed`). Note, not a finding. Large firms (art. 3 n.º 2) get
  no size majoração.
* Portaria 282/2023 art. 3 d): the turnover drops of the single quarters inside the window are an
  input list. h): a conviction bars from the corresponding day 3 years before the
  submission, or the period of the sanction if longer, that day included. i): a non-imputable
  dismissal bars from the corresponding day 3 months before the submission, that day included.
  Art. 10 b) counts its 12 months in the same way.
* Portaria 105/2024 arts. 6/11: the day-counting rule for the 60 days is not in these articles; the elapsed counted
  days are an input. Art. 11 n.º 2 requires notification «no SIMGES», art. 6 n.º 2 any notification.
* Entry into force of Portaria 282/2023 from its art. 18 (day after publication 2023-09-14 → 2023-09-15), the
  publication date from the DB header. DL 3/1974 publication date 1974-01-08 from the DB header.
* DLR 26/2003/M art. 16: for an annual plan of year Y, «até ao final do 3.º trimestre seguinte» is 30 September Y+1
  (both "Q3 of the following year" and "third quarter after the period" give this date).
* DLR 19/2011/M art. 4: «pelo menos, dois dias úteis de antecedência» read as at least two business days in
  [notification day, inspection day); the business-day calendar is an input. Art. 6: years before 2013 are not
  covered by n.º 2 (`none`).
* DL 3/1974 art. 11 n.º 1 table is missing from the DB («ver documento original»), so the base tax is a parameter;
  results of n.º 2 are in half-centavos to keep halving exact. The 3$15 threshold is not exactly half of 6$25
  (3$125), and recipients above 2 l fall in no n.º 2 class: notes only, since the base table is missing.
  Art. 12: the "proportional" J.N.V./A.G.A. amount for other capacities is an input (the reference is not stated).
* Judgement facts (industrial sector, adequacy, "casos excepcionais") are `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
Portaria 282/2023 art. 15 n.os 1-4 (competence, publication); DL 42794/1959 art. 20 other alíneas (pure list of
revenue heads); RAR 80-B/1999 art. 3 n.os 3-4 (declarations); DL 3/1974 art. 3 n.º 2 (portaria to be issued).
-/

namespace Law.Acts.Varios.P1937
open Law
open Law.Prazos (mesesAntes)

/-- Calendar month addition, day clamped to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## Portaria 29-A/2022 art. 8 -/

inductive Recipient
  | publicBolseiro   -- a) displaced scholarship students of public higher education
  | otherStudent     -- b) remaining students of art. 4
  | staff            -- c) researchers, teachers, non-teaching staff (art. 4 c))
  deriving DecidableEq, Repr

inductive StaffReading
  | fortyPercentOf          -- literal: at most 40 % of the b) cap
  | atMostFortyPercentAbove -- at most the b) cap plus 40 %
  deriving DecidableEq, Repr

/-- Source: Portaria 29-A/2022 [decreto] art. 8 (vigor 2024-04-04). Monthly cap per bed in PRR-funded housing, in
10⁻⁵ cent: a) 17,5 % of IAS; b) the complemento de alojamento cap `comp`; c) 40 % of it (or 140 %, other reading). -/
def monthlyCapPerBed (r : StaffReading) (ias comp : Cents) : Recipient → Int
  | .publicBolseiro => scaled ias 17500
  | .otherStudent => scaled comp 100000
  | .staff => match r with
    | .fortyPercentOf => scaled comp 40000
    | .atMostFortyPercentAbove => scaled comp 140000

/-- Source: Portaria 29-A/2022 [decreto] art. 8 (vigor 2024-04-04). A monthly charge (cents) is lawful iff within the cap. -/
def chargeAllowed (r : StaffReading) (ias comp : Cents) (who : Recipient) (charge : Cents) : Bool :=
  decide (scaled charge 100000 ≤ monthlyCapPerBed r ias comp who)

theorem staff_readings_differ (ias comp : Cents) (h : 0 < comp) :
    monthlyCapPerBed .fortyPercentOf ias comp .staff < monthlyCapPerBed .atMostFortyPercentAbove ias comp .staff := by
  simp only [monthlyCapPerBed, scaled]; unfold Cents at *; omega

theorem literal_staff_below_students (ias comp : Cents) (h : 0 < comp) :
    monthlyCapPerBed .fortyPercentOf ias comp .staff < monthlyCapPerBed .fortyPercentOf ias comp .otherStudent := by
  simp only [monthlyCapPerBed, scaled]; unfold Cents at *; omega

/-! ## Portaria 282/2023 -/

/-- Source: Portaria 282/2023 [corpo] art. 18 (vigor 1900-01-01). Entry into force: day after publication (2023-09-14). -/
def p282EntryIntoForce : Date := ⟨2023, 9, 15⟩

/-- Source: Portaria 282/2023 [corpo] art. 18 (vigor 1900-01-01). Last day of effects. -/
def p282EffectsEnd : Date := ⟨2024, 12, 31⟩

/-- Source: Portaria 282/2023 [corpo] art. 18 (vigor 1900-01-01). The portaria produces effects on day `d`. -/
def p282InEffect (d : Date) : Bool := decide (p282EntryIntoForce ≤ d) && decide (d ≤ p282EffectsEnd)

inductive FirmSize | micro | small | medium | large
  deriving DecidableEq, Repr

structure Applicant where
  industrial : Bool
  size : FirmSize
  pmeCertified : Bool
  contribTaxRegular : Bool
  extraordinaryOrderDrop : Bool
  /-- turnover drop (milli-percent) of each single quarter in the window, vs the same period of the previous year -/
  quarterDrops : List Int
  iefpDefault : Bool
  feeiRestitutionsRegular : Bool
  wageArrears : Bool
  /-- date of a grave / very grave labour conviction and the period (months) resulting from its sanction -/
  labourConviction : Option (Date × Nat)
  /-- date of the last dismissal not attributable to the worker -/
  lastNonImputableDismissal : Option Date
  hiresOrOvertimeForCoveredFunctions : Bool
  coveredWorkers : Nat

/-- A conviction bars if it falls «nos últimos três anos», or in the longer period that results from
the sanction, the corresponding day included.

Source: Portaria 282/2023 [corpo] art. 3 n.º 1 h) (vigor 2023-12-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def convictionBars (submission : Date) : Option (Date × Nat) → Bool
  | none => false
  | some (c, months) =>
      decide (mesesAntes submission (max 36 months) ≤ c) && decide (c ≤ submission)

/-- Submission on 15 March 2026: a conviction of 15 March 2023 is still in the three years, and
one of the 14th is not, unless the sanction gives a longer period. -/
example :
    convictionBars ⟨2026, 3, 15⟩ (some (⟨2023, 3, 15⟩, 12)) = true ∧
    convictionBars ⟨2026, 3, 15⟩ (some (⟨2023, 3, 14⟩, 12)) = false ∧
    convictionBars ⟨2026, 3, 15⟩ (some (⟨2023, 3, 14⟩, 48)) = true := by decide

/-- Source: Portaria 282/2023 [corpo] art. 3 n.º 1 i) (vigor 2023-12-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Dismissal (not imputable) in the last 3 months, the
corresponding day included. -/
def dismissalBars (submission : Date) : Option Date → Bool
  | none => false
  | some d => decide (mesesAntes submission 3 ≤ d) && decide (d ≤ submission)

/-- Submitted on 31 May: a dismissal of 28 February bars, and one of the 27th does not. For 15 June,
the window opens on 15 March. -/
example :
    dismissalBars ⟨2026, 5, 31⟩ (some ⟨2026, 2, 28⟩) = true ∧
    dismissalBars ⟨2026, 5, 31⟩ (some ⟨2026, 2, 27⟩) = false ∧
    dismissalBars ⟨2026, 6, 15⟩ (some ⟨2026, 3, 15⟩) = true := by decide

/-- Source: Portaria 282/2023 [corpo] art. 3 n.º 1 b) (vigor 2023-12-01). Size condition with n.º 2: certified PME,
or a large firm whose application covers at most 100 workers. -/
def sizeOk (a : Applicant) : Bool :=
  match a.size with
  | .large => decide (a.coveredWorkers ≤ 100)
  | _ => a.pmeCertified

/-- Source: Portaria 282/2023 [corpo] art. 3 (vigor 2023-12-01). Access requirements a)-j) with n.º 2. -/
def eligible (submission : Date) (a : Applicant) : Bool :=
  a.industrial && sizeOk a && a.contribTaxRegular &&
  (a.extraordinaryOrderDrop && a.quarterDrops.any (fun q => decide (20000 ≤ q))) &&
  !a.iefpDefault && a.feeiRestitutionsRegular && !a.wageArrears &&
  !convictionBars submission a.labourConviction &&
  !dismissalBars submission a.lastNonImputableDismissal &&
  !a.hiresOrOvertimeForCoveredFunctions

theorem large_firm_cap (a : Applicant) (s : Date) (hl : a.size = .large) (h : 100 < a.coveredWorkers) :
    eligible s a = false := by
  have : sizeOk a = false := by simp [sizeOk, hl]; omega
  simp [eligible, this]

theorem drop_19_999_not_enough (a : Applicant) (s : Date) (h : a.quarterDrops = [19999]) :
    eligible s a = false := by
  simp [eligible, h]

inductive Majoracao | none | disadvantaged | mediumFirm | microSmallFirm
  deriving DecidableEq, Repr

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 3 (vigor 2023-12-01). Majoração points (milli-percent). -/
def majoracaoPts : Majoracao → Rate
  | .none => 0
  | .disadvantaged => 10000
  | .mediumFirm => 10000
  | .microSmallFirm => 20000

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 3 (vigor 2023-12-01). Which majoração the applicant qualifies for. -/
def majoracaoAdmissible (size : FirmSize) (disadvantagedTrainees : Bool) : Majoracao → Bool
  | .none => true
  | .disadvantaged => disadvantagedTrainees
  | .mediumFirm => size == .medium
  | .microSmallFirm => size == .micro || size == .small

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 3 (vigor 2023-12-01). Rate = 50 % + one majoração, at most 70 %. -/
def rateWith (m : Majoracao) : Rate := min 70000 (50000 + majoracaoPts m)

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 3 (vigor 2023-12-01). Best admissible rate (one majoração). -/
def incentiveRate (size : FirmSize) (disadv : Bool) : Rate :=
  [Majoracao.none, .disadvantaged, .mediumFirm, .microSmallFirm].foldl
    (fun acc m => if majoracaoAdmissible size disadv m then max acc (rateWith m) else acc) 0

theorem ceiling_never_binds (m : Majoracao) : rateWith m = 50000 + majoracaoPts m := by
  cases m <;> decide

theorem cumulative_would_exceed :
    50000 + majoracaoPts .disadvantaged + majoracaoPts .microSmallFirm > 70000 := by decide

theorem incentiveRate_table :
    incentiveRate .micro true = 70000 ∧ incentiveRate .medium true = 60000 ∧
    incentiveRate .large true = 60000 ∧ incentiveRate .large false = 50000 := by decide

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 4 (vigor 2023-12-01). Unit costs per trainee-hour (cents): CtU1, CtU2. -/
def ctu1 : Cents := 712
def ctu2 : Cents := 750

/-- Source: Portaria 282/2023 [corpo] art. 4 n.º 7 (vigor 2023-12-01). Hours per worker supported. -/
def maxHoursPerWorker : Nat := 200

/-- Source: Portaria 282/2023 [corpo] art. 4 n.os 5-6 (vigor 2023-12-01). VF = trainees × hours. -/
def volume (trainees hours : Nat) : Nat := trainees * hours

/-- Source: Portaria 282/2023 [corpo] art. 4 n.os 5-6 (vigor 2023-12-01). CE = VF×CtU1 + VF×CtU2 (cents). -/
def eligibleCost (vf : Nat) : Cents := vf * ctu1 + vf * ctu2

/-- Source: Portaria 282/2023 [corpo] art. 4 n.os 5, 7 (vigor 2023-12-01). Incentive per application (10⁻⁵ cent):
volume over the hours of each worker, each capped at 200, times CE unit costs and the rate. -/
def incentive (rate : Rate) (hoursPerWorker : List Nat) : Int :=
  scaled (eligibleCost (hoursPerWorker.map (fun h => min h maxHoursPerWorker)).sum) rate

/-- Maximum incentive per worker: 200 h × 14,62 € × 70 % = 2 046,80 €. -/
theorem max_per_worker (h : Nat) (m : Majoracao) :
    incentive (rateWith m) [h] ≤ 204680 * 100000 := by
  have hr : rateWith m ≤ 70000 := by cases m <;> decide
  have hr0 : 0 ≤ rateWith m := by cases m <;> decide
  simp only [incentive, scaled, eligibleCost, ctu1, ctu2, maxHoursPerWorker, List.map, List.sum_cons,
    List.sum_nil]
  have hm : min h 200 ≤ 200 := Nat.min_le_right _ _
  have : ((min h 200 + 0 : Nat) : Int) * 712 + ((min h 200 + 0 : Nat) : Int) * 750 ≤ 292400 := by omega
  have h0 : 0 ≤ ((min h 200 + 0 : Nat) : Int) * 712 + ((min h 200 + 0 : Nat) : Int) * 750 := by omega
  calc (((min h 200 + 0 : Nat) : Int) * 712 + ((min h 200 + 0 : Nat) : Int) * 750) * rateWith m
      ≤ 292400 * rateWith m := Int.mul_le_mul_of_nonneg_right this hr0
    _ ≤ 292400 * 70000 := Int.mul_le_mul_of_nonneg_left hr (by decide)
    _ = 204680 * 100000 := by decide

structure TrainingPlan where
  improvesSkills : Bool
  certifiedTraining : Bool
  totalHours : Nat
  extraCatalogueHours : Nat
  maxHoursAnyWorker : Nat
  duringWorkingHours : Bool
  continuousWeeks : Nat

/-- Source: Portaria 282/2023 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Plan requirements a)-d): up to 75 % of hours
extra-Catálogo, up to 200 hours per worker in working time, at least two continuous weeks. -/
def planOk (p : TrainingPlan) : Bool :=
  p.improvesSkills && p.certifiedTraining && decide (100 * p.extraCatalogueHours ≤ 75 * p.totalHours) &&
  decide (p.maxHoursAnyWorker ≤ 200) && p.duringWorkingHours && decide (2 ≤ p.continuousWeeks)

/-- Source: Portaria 282/2023 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Plan hours never count towards the CT art. 131
continuous-training obligation. -/
def countsForCT131 (_planHours : Nat) : Nat := 0

theorem all_extra_catalogue_rejected (p : TrainingPlan) (h : 0 < p.totalHours)
    (he : p.extraCatalogueHours = p.totalHours) : planOk p = false := by
  have : ¬ (100 * p.extraCatalogueHours ≤ 75 * p.totalHours) := by omega
  simp [planOk, this]

/-- Source: Portaria 282/2023 [corpo] art. 10 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Support barred if the training is already publicly funded, or
the worker's current contract was publicly funded in the last 12 months before `ref`, the
corresponding day included. -/
def cumulationBars (ref : Date) (trainingFunded : Bool) (contractFundingDate : Option Date) : Bool :=
  trainingFunded ||
  match contractFundingDate with
  | none => false
  | some f => decide (mesesAntes ref 12 ≤ f) && decide (f ≤ ref)

/-- On 15 June 2026, a contract funded on 15 June 2025 bars, and one funded on the 14th does not. On
29 February 2028, the window opens on 28 February 2027. -/
example :
    cumulationBars ⟨2026, 6, 15⟩ false (some ⟨2025, 6, 15⟩) = true ∧
    cumulationBars ⟨2026, 6, 15⟩ false (some ⟨2025, 6, 14⟩) = false ∧
    cumulationBars ⟨2028, 2, 29⟩ false (some ⟨2027, 2, 28⟩) = true := by decide

/-- Source: Portaria 282/2023 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Evaluation by the CPCS within one year of
entry into force. -/
def evaluationDeadline : Date := addMonths p282EntryIntoForce 12

theorem evaluation_inside_effects : p282InEffect evaluationDeadline = true := by decide

/-! ## Portaria 105/2024 -/

inductive RegStatus | decided | tacitlyGranted | pending
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2024 [corpo] art. 6 (vigor 1900-01-01). New cycle registration: decision within 60 days of
the start of the procedure; tacit approval once the period ends without notification. -/
def newCycleStatus (countedDays : Nat) (notified : Bool) : RegStatus :=
  if notified then .decided else if 60 < countedDays then .tacitlyGranted else .pending

/-- Source: Portaria 105/2024 [corpo] art. 11 (vigor 1900-01-01). Alteration registration: 60 days from complete
instruction; tacit approval unless notified in SIMGES. -/
def alterationStatus (countedDaysSinceInstruction : Nat) (notifiedInSIMGES : Bool) : RegStatus :=
  if notifiedInSIMGES then .decided else if 60 < countedDaysSinceInstruction then .tacitlyGranted else .pending

/-- Source: Portaria 105/2024 [corpo] art. 18 n.º 1 (vigor 2024-07-12). Registration handled outside SIMGES. -/
def outsideSIMGES (accreditationInSIA3ES : Bool) : Bool := !accreditationInSIA3ES

/-- Source: Portaria 105/2024 [corpo] art. 18 n.º 2 (vigor 2024-07-12). Public form usable until 2024-11-01. -/
def publicFormAllowed (submission : Date) (processInSIA3ES : Bool) : Bool :=
  !processInSIA3ES && decide (submission ≤ (⟨2024, 11, 1⟩ : Date))

inductive RegKind | cycleCreation | cycleAlteration | ctespCreation | ctespAlteration
  deriving DecidableEq, Repr

inductive Publisher | institution | dges
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2024 [corpo] art. 18 n.º 4 (vigor 2024-07-12). Who publishes in the 2.ª série a registration
from procedures not started in SIMGES. -/
def publisher : RegKind → Publisher
  | .cycleCreation => .institution
  | .cycleAlteration => .institution
  | .ctespCreation => .dges
  | .ctespAlteration => .institution

/-! ## RAR 80-B/1999 -/

inductive Executor | macau | portugal
  deriving DecidableEq, Repr

structure TransferCase where
  executor : Executor
  macauResident : Bool
  portugueseNational : Bool
  sentenceFinal : Bool
  pendingProceedings : Bool
  postponementAccepted : Bool
  proceedingsTransmitted : Bool
  receipt : Date
  /-- end of the sentence still to serve; `none` = indeterminate -/
  sentenceEnd : Option Date
  consent : Bool
  dualCriminality : Bool
  partiesAgree : Bool
  exceptionalAgreement : Bool

/-- Source: RAR 80-B/1999 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). More than six months left at receipt, or
indeterminate. -/
def durationOk (c : TransferCase) : Bool :=
  match c.sentenceEnd with
  | none => true
  | some e => decide (addMonths c.receipt 6 < e)

/-- Source: RAR 80-B/1999 [decreto] art. 3 n.os 1-2 (vigor 1900-01-01). Transfer conditions a)-f); n.º 2 lets the
Parties agree to waive c) in exceptional cases. -/
def transferAllowed (c : TransferCase) : Bool :=
  (match c.executor with | .macau => c.macauResident | .portugal => c.portugueseNational) &&
  (c.sentenceFinal && (!c.pendingProceedings || c.postponementAccepted || c.proceedingsTransmitted)) &&
  (durationOk c || c.exceptionalAgreement) &&
  c.consent && c.dualCriminality && c.partiesAgree

theorem exactly_six_months_not_enough (c : TransferCase) (h : c.sentenceEnd = some (addMonths c.receipt 6))
    (hx : c.exceptionalAgreement = false) : transferAllowed c = false := by
  have : ¬ (addMonths c.receipt 6 < addMonths c.receipt 6) := Nat.lt_irrefl _
  simp [transferAllowed, durationOk, h, hx, this]

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: RAR 80-B/1999 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Denunciation takes effect on the first day of the
month after the end of three months from receipt of the notice. -/
def denunciationEffect (receipt : Date) : Date := firstOfNextMonth (addMonths receipt 3)

/-- Source: RAR 80-B/1999 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The Agreement keeps applying to persons
transferred before the denunciation takes effect. -/
def stillApplies (receipt transfer : Date) : Bool := decide (transfer < denunciationEffect receipt)

example : denunciationEffect ⟨2025, 1, 31⟩ = ⟨2025, 5, 1⟩ := by decide
example : denunciationEffect ⟨2025, 10, 1⟩ = ⟨2026, 2, 1⟩ := by decide

/-! ## DLR 26/2003/M -/

/-- Source: DLR 26/2003/M [corpo] art. 12 n.º 2 (vigor 1900-01-01). CES opinion on plan proposals within 20 days of receipt. -/
def planOpinionInTime (receipt opinion : Date) : Bool := withinDays receipt opinion 20

/-- Source: DLR 26/2003/M [corpo] art. 15 n.os 1-2 (vigor 2011-02-23). Annual-plan alterations need ALRAM approval
unless they stem from budget alterations within the Government's competence. -/
def needsALRAM (fromGovBudgetAlteration : Bool) : Bool := !fromGovBudgetAlteration

/-- Source: DLR 26/2003/M [corpo] art. 15 n.º 3 (vigor 2011-02-23). CES opinion due (within 20 days of receipt) only on
alterations submitted to ALRAM. -/
def alterationOpinionOk (fromGovBudgetAlteration : Bool) (receipt : Date) (opinion : Option Date) : Bool :=
  if needsALRAM fromGovBudgetAlteration then
    match opinion with | none => false | some o => withinDays receipt o 20
  else true

/-- Source: DLR 26/2003/M [corpo] art. 16 (vigor 2011-02-23). Execution report of the annual plan of year `y` is due by
the end of the 3rd quarter of the following year. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 9, 30⟩

/-! ## DLR 19/2011/M -/

/-- Number of business days in [a, b). -/
def countBD (isBD : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter (fun k => isBD (Date.addDays a k))).length

/-- Source: DLR 19/2011/M [corpo] art. 4 (vigor 1900-01-01). Inspection of art. 23 Lei 11/2011 vehicles allowed only if
the DRTT was notified at least two business days before. -/
def inspectionNoticeOk (isBD : Date → Bool) (notice inspection : Date) : Bool :=
  decide (2 ≤ countBD isBD notice inspection)

/-- Source: DLR 19/2011/M [corpo] art. 5 n.º 1 (vigor 1900-01-01). Management contracts for existing centres within the
two years of art. 34 Lei 11/2011 (start date a parameter). -/
def contractInTime (start signature : Date) : Bool := decide (signature ≤ addMonths start 24)

inductive Concelho | camaraDeLobos | santaCruz | saoVicente
  deriving DecidableEq, Repr

/-- Source: DLR 19/2011/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Mobile-centre contract lapses if, five years after
signature, fixed centres have not replaced mobile ones in the three concelhos. -/
def mobileContractLapses (signature today : Date) (fixedIn : Concelho → Bool) : Bool :=
  decide (addMonths signature 60 < today) &&
  !(fixedIn .camaraDeLobos && fixedIn .santaCruz && fixedIn .saoVicente)

/-- Source: DLR 19/2011/M [corpo] art. 6 n.º 2 (vigor 2011-07-26). Financial counterpart as % of each inspection fee. -/
def counterpartRate (year : Nat) : Option Rate :=
  if year < 2013 then none else if year = 2013 then some 10000 else if year = 2014 then some 12500 else some 15000

/-- Source: DLR 19/2011/M [corpo] art. 6 n.os 2-3 (vigor 2011-07-26). Monthly counterpart due on a month's fees (10⁻⁵ cent). -/
def monthlyCounterpart (year : Nat) (fees : List Cents) : Option Int :=
  (counterpartRate year).map (fun r => scaled fees.sum r)

theorem counterpartRate_monotone (y1 y2 : Nat) (h : 2013 ≤ y1) (h12 : y1 ≤ y2) :
    ∃ r1 r2, counterpartRate y1 = some r1 ∧ counterpartRate y2 = some r2 ∧ r1 ≤ r2 := by
  unfold counterpartRate
  by_cases a : y1 = 2013 <;> by_cases b : y1 = 2014 <;> by_cases c : y2 = 2013 <;> by_cases d : y2 = 2014 <;>
    simp [a, b, c, d, show ¬ y1 < 2013 by omega, show ¬ y2 < 2013 by omega] <;> omega

/-! ## DLR 20/2012/A -/

structure CautionCase where
  existingAtEntry : Bool
  requested : Bool
  executionCircumstances : Bool
  exhaustedNoRecovery : Bool
  parcelNotStarted : Bool

/-- Source: DLR 20/2012/A [corpo] art. 1 (vigor 1900-01-01). End of the reduced-caução period. -/
def reliefEnd : Date := ⟨2023, 12, 31⟩

/-- Source: DLR 20/2012/A [corpo] art. 1 n.os 3-4 (vigor 1900-01-01). An existing caução benefits only on request,
without execution circumstances, and not for exhausted exploitations without recovery. -/
def reliefApplies (c : CautionCase) : Bool :=
  !c.existingAtEntry || (c.requested && !c.executionCircumstances && !c.exhaustedNoRecovery)

/-- Source: DLR 20/2012/A [corpo] art. 1 (vigor 1900-01-01). Caução required on day `d` (10⁻⁵ cent) given the art. 53
DLR 12/2007/A value `base`: 25 % until 2023-12-31, suspended for licensed parcels not yet exploited. -/
def requiredCaution (d : Date) (c : CautionCase) (base : Cents) : Int :=
  if d ≤ reliefEnd && reliefApplies c then
    (if c.parcelNotStarted then 0 else scaled base 25000)
  else scaled base 100000

theorem no_relief_after_2023 (d : Date) (c : CautionCase) (base : Cents) (h : reliefEnd < d) :
    requiredCaution d c base = scaled base 100000 := by
  have : ¬ d ≤ reliefEnd := fun h' => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [requiredCaution, this]

/-! ## DL 42794/1959 art. 20 -/

/-- Source: DL 42794/1959 [corpo] art. 20 g) (vigor 1962-09-16). Share of PSP receipts without special legal
application going to the PSP social services (10⁻⁵ cent): 50 %. -/
def socialServicesShare (receiptsWithoutSpecialUse : Cents) : Int := scaled receiptsWithoutSpecialUse 50000

inductive Operation | loan | realEstateSale | movableSale | other
  deriving DecidableEq, Repr

/-- Source: DL 42794/1959 [corpo] art. 20 § único (vigor 1962-09-16). Loans and real-estate sales need the Minister's
authorisation. -/
def needsMinisterAuth : Operation → Bool
  | .loan => true
  | .realEstateSale => true
  | _ => false

/-! ## DL 3/1974 -/

/-- Source: DL 3/1974 [corpo] art. 3 n.º 4 (vigor 2000-01-12). Publication date (DB header) from which the 60 days run. -/
def dl3Publication : Date := ⟨1974, 1, 8⟩

/-- Source: DL 3/1974 [corpo] art. 3 n.os 3-4 (vigor 2000-01-12). Provisional registration request: within 60 days of
publication, with an inspection approval less than six months old (counted back from the request:
DL 47344/1966 [anexo] art. 279 c), vigor 1900-01-01) or proof it was requested (when inspection
applies). Otherwise the activity may not continue. -/
def provisionalRequestOk (request : Date) (inspectionApplies : Bool) (approval : Option Date)
    (inspectionRequested : Bool) : Bool :=
  withinDays dl3Publication request 60 &&
  (!inspectionApplies || inspectionRequested ||
    match approval with | none => false | some a => decide (mesesAntes request 6 < a))

/-- Request of 28 February 1974: an approval of 31 August is less than six months old, one of the
28th is not. -/
example :
    provisionalRequestOk ⟨1974, 2, 28⟩ true (some ⟨1973, 8, 31⟩) false = true ∧
    provisionalRequestOk ⟨1974, 2, 28⟩ true (some ⟨1973, 8, 28⟩) false = false := by decide

theorem dl3_last_day : withinDays dl3Publication ⟨1974, 3, 9⟩ 60 = true ∧
    withinDays dl3Publication ⟨1974, 3, 10⟩ 60 = false := by decide

inductive Capacity | over1to2 | from06to1 | from03to06 | from015to03 | below015
  deriving DecidableEq, Repr

/-- Source: DL 3/1974 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Capacity classes (millilitres). -/
def classify (ml : Nat) : Option Capacity :=
  if ml < 150 then some .below015 else if ml < 300 then some .from015to03
  else if ml < 600 then some .from03to06 else if ml ≤ 1000 then some .from06to1
  else if ml ≤ 2000 then some .over1to2 else none

/-- Source: DL 3/1974 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Retail price threshold (centavos, without transaction
tax) below which the seal tax is halved. -/
def halvingThreshold : Capacity → Int
  | .over1to2 => 5000
  | .from06to1 => 2500
  | .from03to06 => 1250
  | .from015to03 => 625
  | .below015 => 315

/-- Source: DL 3/1974 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Seal tax in half-centavos given the base tax of the
missing n.º 1 table: halved when the price is below the threshold. -/
def sealTaxHalves (c : Capacity) (baseTax price : Int) : Int :=
  if price < halvingThreshold c then baseTax else 2 * baseTax

/-- Source: DL 3/1974 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The seal tax is invoiced separately and excluded from
the transaction-tax base. -/
def transactionTaxBase (price _sealTax : Int) : Int := price

theorem classify_total (ml : Nat) (h : ml ≤ 2000) : (classify ml).isSome := by
  unfold classify
  by_cases a : ml < 150 <;> by_cases b : ml < 300 <;> by_cases c : ml < 600 <;> by_cases d : ml ≤ 1000 <;>
    simp [a, b, c, d, h]

inductive Origin | imported | national
  deriving DecidableEq, Repr

/-- Source: DL 3/1974 [corpo] art. 12 n.º 1 (vigor 1900-01-01). J.N.V./A.G.A. amount per recipient (centavos): 1$00 for
0,6 l to 1 l, otherwise the proportional amount `other` (reference not stated). -/
def boardShare (c : Capacity) (other : Int) : Int := if c = .from06to1 then 100 else other

/-- Source: DL 3/1974 [corpo] art. 12 n.º 2 (vigor 1900-01-01). State revenue from the remainder (10⁻⁵ centavo): all of
it for imports, 10 % for national products. -/
def stateShare (o : Origin) (remainder : Int) : Int :=
  match o with
  | .imported => scaled remainder 100000
  | .national => scaled remainder 10000

/-- Source: DL 3/1974 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Compensation funds receive what is left (10⁻⁵ centavo). -/
def fundShare (o : Origin) (remainder : Int) : Int := scaled remainder 100000 - stateShare o remainder

theorem imports_fund_nothing (r : Int) : fundShare .imported r = 0 := by
  simp [fundShare, stateShare]

theorem national_fund_ninety (r : Int) : fundShare .national r = scaled r 90000 := by
  simp only [fundShare, stateShare, scaled]; omega

end Law.Acts.Varios.P1937
