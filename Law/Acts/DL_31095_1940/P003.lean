import Law.Common

/-!
# DL 31095/1940 (Código Administrativo), batch 003: personnel of the administrative quadros (Part II, Title I, chs. IV-V)

## Articles formalized (text from `data/dre.sqlite3`)
* Ch. IV: arts. 517 (who grants leave), 520 (two different articles share this number in the DB: activity in the
  quadro, and inactivity outside the quadro), 521, 522, 530, 532, 536, 538, 539, 547, 550, 552.
* Ch. V: arts. 560, 564, 566, 567, 568, 582, 583, 594, 598, 601, 604.

## Modelling choices and readings
* Money is in escudos (`5.000$00` is `5000`), durations in days or months as `Nat`, dates use `Law.Date`.
  Amounts that the statute computes as a percentage are kept exact (hundredths).
* art. 517: items 1 a)/b) and 2 a) are read as applying to leave that is NOT interpolated or abroad, because items 1 c)
  and 2 b) give those cases to the Minister. "até quinze dias em cada ano" is read on the total days of leave
  granted in the year (`daysInYear`).
* art. 520 n.º 2: "até seis ou nove meses" is read as six months continuous or nine months interpolated (as in art. 550
  n.º 4).
* art. 520 n.º 3 / art. 522 b) / art. 520 (second): one year of commission is inclusive (`≤ 12` months is activity).
* art. 521 § 1 versus § 2: § 2 is read as the exception (suspension longer than 60 days opens a vacancy).
* art. 536: times are in minutes. On the last day of a multi-day trip the counted time is the time from 00:00 to the
  arrival, and the period 0-6 h is dropped when arrival is at or before 06:00. Intermediate days are not covered by this
  article: `dayAllowance` returns `none`.
* art. 538/539: `sickDays` is the length of the current spell of sickness (the text does not say per illness or per year).
* art. 550 n.º 4: time not counted is `max (longest block - 6) (total - 9)` months (minimal reading).
* art. 560 § 1: the Código Penal period (as `criminalLimitYears`) is counted from the same date and replaces five years
  when larger.
* art. 568: "primeira condenação" has two readings (`reachedDemotionA`: first conviction of all; `reachedDemotionB`: first
  of the counted ones), they differ (`demotion_readings_differ`).
* art. 582/583: "pena imediatamente inferior" is the next in the list of art. 564.

## Findings
None. Apparent tensions (art. 521 § 1/§ 2; arts. 566/521) are resolved by specificity and are not claimed as findings.

## Left out
Pure organisational parts: competence lists, the addressee "conforme os casos" of art. 552 § 1, publication media.
-/

namespace Law.Acts.DL_31095_1940.P003

open Law

/-- Date `n` calendar years later; the day is clamped to the month's last day (29 February). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 517: competence to grant leave -/

inductive StaffGroup where
  | governoCivil | administracaoBairro | corpoAdministrativo
  deriving DecidableEq, Repr

inductive LeaveOrgan where
  | governadorCivil | directorGeralAPC | ministroInterior | presidenteCorpo | corpoAdministrativo
  deriving DecidableEq, Repr

/-- Facts of a leave request. `unlimited` is licença ilimitada; `daysInYear` the days of leave in the year. -/
structure Leave where
  unlimited : Bool
  daysInYear : Nat
  interpolated : Bool
  abroad : Bool

/-- Source: DL 31095/1940 [anexo2] art. 517 (vigor 1900-01-01). Which organ is competent to grant a leave to an official of a given staff group (items 1 to 4; unlimited leave: item 4, per quadro). `ownQuadro` is true when the official belongs to a quadro privativo of the corpo administrativo, `generalOrPrivGC` when to the quadro geral or a quadro privativo of a governo civil or administração de bairro. -/
def competentForLeave (g : StaffGroup) (ownQuadro generalOrPrivGC : Bool) (l : Leave) (o : LeaveOrgan) : Prop :=
  if l.unlimited then
    (o = LeaveOrgan.ministroInterior ∧ generalOrPrivGC = true ∧ g ≠ StaffGroup.corpoAdministrativo) ∨
    (o = LeaveOrgan.corpoAdministrativo ∧ ownQuadro = true ∧ g = StaffGroup.corpoAdministrativo)
  else
    match g with
    | StaffGroup.governoCivil =>
        (o = LeaveOrgan.governadorCivil ∧ l.daysInYear ≤ 15 ∧ l.interpolated = false ∧ l.abroad = false) ∨
        (o = LeaveOrgan.directorGeralAPC ∧ l.daysInYear ≤ 30 ∧ l.interpolated = false ∧ l.abroad = false) ∨
        (o = LeaveOrgan.ministroInterior ∧ (30 < l.daysInYear ∨ l.interpolated = true ∨ l.abroad = true))
    | StaffGroup.administracaoBairro =>
        (o = LeaveOrgan.directorGeralAPC ∧ l.daysInYear ≤ 30 ∧ l.interpolated = false ∧ l.abroad = false) ∨
        (o = LeaveOrgan.ministroInterior ∧ (30 < l.daysInYear ∨ l.interpolated = true ∨ l.abroad = true))
    | StaffGroup.corpoAdministrativo =>
        (o = LeaveOrgan.presidenteCorpo ∧ l.daysInYear ≤ 15) ∨
        (o = LeaveOrgan.corpoAdministrativo ∧ 15 < l.daysInYear)

/-- For ordinary (limited) leave of a corpo administrativo official, items 3 a) and b) give exactly one organ. -/
theorem corpo_leave_unique (l : Leave) (h : l.unlimited = false) (o o' : LeaveOrgan)
    (ho : competentForLeave .corpoAdministrativo false false l o)
    (ho' : competentForLeave .corpoAdministrativo false false l o') : o = o' := by
  simp [competentForLeave, h] at ho ho'
  rcases ho with ⟨rfl, h1⟩ | ⟨rfl, h1⟩ <;> rcases ho' with ⟨rfl, h2⟩ | ⟨rfl, h2⟩ <;> first | rfl | omega

/-- For a governo civil official, ordinary leave has exactly one competent organ among the three, except that up to
15 days (not interpolated/abroad) both the governor and the director-general are named (a hierarchical overlap). -/
theorem governo_civil_overlap_up_to_15 (l : Leave) (h : l.unlimited = false) (hd : l.daysInYear ≤ 15)
    (hi : l.interpolated = false) (ha : l.abroad = false) :
    competentForLeave .governoCivil false true l .governadorCivil ∧
    competentForLeave .governoCivil false true l .directorGeralAPC := by
  simp [competentForLeave, h, hi, ha]; omega

/-- Over 30 days only the Minister is competent for governo civil staff. -/
theorem governo_civil_over30_only_minister (l : Leave) (h : l.unlimited = false) (hd : 30 < l.daysInYear)
    (o : LeaveOrgan) (ho : competentForLeave .governoCivil false true l o) : o = .ministroInterior := by
  simp [competentForLeave, h] at ho
  rcases ho with ⟨rfl, h1⟩ | ⟨rfl, h1⟩ | ⟨rfl, _⟩ <;> first | rfl | omega

/-! ## Arts. 520, 521, 522: situations in the quadro -/

/-- Sickness record in the reference period: longest continuous block and total (interpolated) months. -/
structure SickRecord where
  longestBlockMonths : Nat
  totalMonths : Nat

/-- Facts for art. 520 (activity in the quadro). `commissionMonths = none` means indeterminate duration. -/
structure ActivityFacts where
  legallyProvidedInOwnCategory : Bool
  effectiveDuty : Bool
  onGraciousLeave : Bool
  onSickLeave : Bool
  sick : SickRecord
  commissionCompetentlyOrdered : Bool
  commissionMonths : Option Nat
  militaryService : Bool

/-- Source: DL 31095/1940 [anexo2] art. 520 (vigor 1900-01-01). Activity in the quadro: legally provided in a post of the official's category and one of the four conditions (effective duty; gracious or sick leave within six continuous or nine interpolated months; competent commission up to one year; military service). -/
def inActivity (f : ActivityFacts) : Bool :=
  f.legallyProvidedInOwnCategory &&
  (f.effectiveDuty ||
   f.onGraciousLeave ||
   (f.onSickLeave && decide (f.sick.longestBlockMonths ≤ 6) && decide (f.sick.totalMonths ≤ 9)) ||
   (f.commissionCompetentlyOrdered && (match f.commissionMonths with | some m => decide (m ≤ 12) | none => false)) ||
   f.militaryService)

/-- Facts for arts. 520 (second) and 522 (inactivity outside the quadro). -/
structure OutsideFacts where
  unlimitedLeave : Bool
  commissionCompetentlyOrdered : Bool
  commissionMonths : Option Nat
  provisionalDirectorLisbonPorto : Bool

/-- Source: DL 31095/1940 [anexo2] art. 520 (vigor 1900-01-01). Inactivity outside the quadro (text of the Subsecção II article): unlimited leave, or extraordinary commission of indeterminate duration or over one year. -/
def inactiveOutsideCore (f : OutsideFacts) : Bool :=
  f.unlimitedLeave ||
  (f.commissionCompetentlyOrdered && (match f.commissionMonths with | some m => decide (12 < m) | none => true))

/-- Source: DL 31095/1940 [anexo2] art. 522 (vigor 1900-01-01). Inactivity outside the quadro: unlimited leave; commission by competent authority of indeterminate duration or over one year; provisional appointment as director de serviços or chefe de repartição of the central services of the Lisbon and Porto câmaras. -/
def inactiveOutside (f : OutsideFacts) : Bool :=
  inactiveOutsideCore f || f.provisionalDirectorLisbonPorto

/-- A competently ordered commission is, by duration, either activity (art. 520 n.º 3) or inactivity outside the quadro
(art. 522 b): exactly one holds, for every duration including exactly one year and indeterminate. -/
theorem commission_split (m : Option Nat) :
    (match m with | some k => decide (k ≤ 12) | none => false) =
    !(match m with | some k => decide (12 < k) | none => true) := by
  cases m with
  | none => simp
  | some k => by_cases h : k ≤ 12 <;> simp [h] <;> omega

/-- Source: DL 31095/1940 [anexo2] art. 520 (vigor 1900-01-01). Second article 520: after one year outside the quadro the official may request the first vacancy of his category and class, and on appointment is at once in activity. -/
def mayRequestFirstVacancy (monthsOutside : Nat) : Bool := 12 ≤ monthsOutside

/-- Source: DL 31095/1940 [anexo2] art. 522 § único (vigor 1900-01-01). Re-entry into the quadro may be requested at any time once a year has elapsed and the reasons have ceased. -/
def mayRequestReingress (monthsOutside : Nat) (motivesCeased : Bool) : Bool := 12 ≤ monthsOutside && motivesCeased

/-- The re-entry request of art. 522 is stricter (needs the motives to have ceased) than the first-vacancy request. -/
theorem reingress_implies_firstVacancy (m : Nat) (c : Bool) :
    mayRequestReingress m c = true → mayRequestFirstVacancy m = true := by
  simp [mayRequestReingress, mayRequestFirstVacancy]; intro h _; exact h

/-- Causes of inactivity in the quadro, art. 521. -/
inductive InsideCause where
  | reingressAwaitingProvision | governorOrPresidentPost | suspensionPenalty | tuberculosisAssistance | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 521 (vigor 1900-01-01). Inactivity in the quadro: a legally invested official transitorily out of his post, and in particular the four listed causes. -/
def inactiveInside (legallyInvested transitorilyOut : Bool) (c : InsideCause) : Bool :=
  (legallyInvested && transitorilyOut) || decide (c ≠ InsideCause.other)

/-- Source: DL 31095/1940 [anexo2] art. 521 § 1, § 2, § 3 (vigor 1900-01-01). Does inactivity in the quadro open a vacancy? Not in general (§ 1) nor for tuberculosis (§ 3); suspension of more than 60 days does (§ 2), up to 60 days inclusive the official returns to his post. -/
def opensVacancyInside (c : InsideCause) (suspensionDays : Nat) : Bool :=
  match c with
  | InsideCause.suspensionPenalty => decide (60 < suspensionDays)
  | _ => false

/-- Source: DL 31095/1940 [anexo2] art. 522 § único (vigor 1900-01-01). Inactivity outside the quadro opens a vacancy in the quadro (art. 520 second: also in the post). -/
def opensVacancyOutside : Bool := true

/-- A suspension of exactly 60 days does not open a vacancy, 61 does. -/
theorem suspension_vacancy_cliff :
    opensVacancyInside .suspensionPenalty 60 = false ∧ opensVacancyInside .suspensionPenalty 61 = true := by decide

/-! ## Art. 530: salary cap, art. 532: payment -/

/-- Source: DL 31095/1940 [anexo2] art. 530 (vigor 1900-01-01). No official may receive more than 95 % of the salary of the immediately higher category or class. Pay counted excludes the items of § 1 (`excluded`). Amounts in escudos. -/
def withinSalaryCap (totalPay excludedPay higherSalary : Nat) : Bool :=
  100 * (totalPay - excludedPay) ≤ 95 * higherSalary

/-- Source: DL 31095/1940 [anexo2] art. 530 § 2 (vigor 1900-01-01). The electoral-census gratification is at most one month of salary per year. -/
def censusBonusOk (bonusInYear monthlySalary : Nat) : Bool := bonusInYear ≤ monthlySalary

/-- Source: DL 31095/1940 [anexo2] art. 530 § 3 (vigor 1900-01-01). Amount to repay (in hundredths of escudo): the part of the counted pay above the 95 % cap. -/
def repaymentHundredths (totalPay excludedPay higherSalary : Nat) : Nat :=
  100 * (totalPay - excludedPay) - 95 * higherSalary

/-- Repayment is due exactly when the cap is breached. -/
theorem repayment_iff_over_cap (t e h : Nat) :
    0 < repaymentHundredths t e h ↔ withinSalaryCap t e h = false := by
  simp [repaymentHundredths, withinSalaryCap]; omega

/-- Source: DL 31095/1940 [anexo2] art. 532 (vigor 1900-01-01). Salary is paid on the last day of each month. -/
def paymentDate (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Causes of interruption in art. 532 § 1. -/
inductive Interruption where
  | death | dismissal | exoneration | transfer | leave | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 532 § 1 (vigor 1900-01-01). Right to salary exists from one day of service. When service is interrupted before thirty days by one of the listed causes, the pro rata twelfth is paid, in hundredths of escudo: monthly salary times days served divided by thirty (exact). `none` when the article does not give it. -/
def proRataHundredths (monthlySalary daysServed : Nat) (c : Interruption) : Option Nat :=
  if 1 ≤ daysServed ∧ daysServed < 30 ∧ c ≠ Interruption.other then some (monthlySalary * daysServed * 100 / 30) else none

/-- Source: DL 31095/1940 [anexo2] art. 532 § 2 (vigor 1900-01-01). Arrears of a deceased official up to 5.000$00 may be paid to the heirs by administrative habilitation. -/
def administrativeHabilitationAllowed (arrears : Nat) : Bool := arrears ≤ 5000

/-! ## Art. 536: ajuda de custo -/

/-- Which day of a trip. `single`: leaving and returning within 24 hours. -/
inductive TripDay where
  | single | first | middle | last
  deriving DecidableEq, Repr

/-- Percentage for a trip within 24 hours (art. 536 n.º 1 and 2), in minutes of displacement. -/
def percentSingle (minutes : Nat) (sleep : Bool) : Nat :=
  if minutes ≤ 240 then 0 else if minutes ≤ 720 then 35 else if sleep then 100 else 70

/-- Counted minutes on the last day of a trip: the period 0-6 h is dropped when arrival is at or before 06:00. -/
def lastDayMinutes (arrivalMinuteOfDay : Nat) : Nat := if arrivalMinuteOfDay ≤ 360 then 0 else arrivalMinuteOfDay

/-- Source: DL 31095/1940 [anexo2] art. 536 (vigor 1970-01-01). Percentage of ajuda de custo for one day of a trip (n.º 1, 2, 3), or `none` for an intermediate day, which the article does not regulate. Never any when the destination is less than 5 km (5000 m) from the sede (n.º 4). `minutes` is the counted displacement time on that day. -/
def dayAllowance (distanceMeters : Nat) (d : TripDay) (minutes : Nat) (sleep : Bool) : Option Nat :=
  if distanceMeters < 5000 then some 0 else
  match d with
  | TripDay.single => some (percentSingle minutes sleep)
  | TripDay.first => if 240 < minutes ∧ minutes ≤ 720 then some 70 else some (percentSingle minutes sleep)
  | TripDay.middle => none
  | TripDay.last => some (percentSingle minutes sleep)

/-- Source: DL 31095/1940 [anexo2] art. 536 (vigor 1970-01-01). Amount in hundredths of the unit of the base allowance fixed for the place. -/
def allowanceHundredths (base percent : Nat) : Nat := base * percent

/-- Cliffs of the single-day table: 4 h 00 gives nothing, 4 h 01 gives 35 %; 12 h 00 gives 35 %, 12 h 01 gives 70 %. -/
theorem single_cliffs :
    percentSingle 240 false = 0 ∧ percentSingle 241 false = 35 ∧ percentSingle 720 false = 35 ∧
    percentSingle 721 false = 70 ∧ percentSingle 721 true = 100 := by decide

/-- The percentage never decreases with the time of displacement. -/
theorem percentSingle_mono (a b : Nat) (s : Bool) (h : a ≤ b) : percentSingle a s ≤ percentSingle b s := by
  unfold percentSingle
  by_cases h1 : a ≤ 240 <;> by_cases h2 : a ≤ 720 <;> by_cases h3 : b ≤ 240 <;> by_cases h4 : b ≤ 720 <;> cases s <;> simp [h1, h2, h3, h4] <;> omega

/-- Under 5 km never any allowance, whatever the trip. -/
theorem short_distance_nothing (d : TripDay) (m : Nat) (s : Bool) (dist : Nat) (h : dist < 5000) :
    dayAllowance dist d m s = some 0 := by simp [dayAllowance, h]

/-- Last-day cliff: arriving at 06:00 counts nothing; arriving at 06:01 counts six hours, i.e. 35 %. -/
theorem last_day_cliff :
    percentSingle (lastDayMinutes 360) false = 0 ∧ percentSingle (lastDayMinutes 361) false = 35 := by decide

/-! ## Arts. 538, 539, 547, 550: pay and seniority -/

/-- Pay-relevant facts of an official (arts. 538, 539). -/
structure PayFacts where
  effectiveExercise : Bool
  graciousLeave : Bool
  sickSpell : Bool
  sickDays : Nat
  tuberculosisAssisted : Bool
  commissionByCompetent : Bool
  commissionMonths : Nat
  commissionHasOwnPay : Bool
  reinstatedBySentence : Bool
  preventiveDetention : Bool

/-- Source: DL 31095/1940 [anexo2] art. 538 (vigor 1900-01-01). Right to salary of category and of exercise: effective exercise; gracious leave; sickness up to 30 days; tuberculosis assistance; commission up to one year without own pay; reinstatement by sentence (for the time wrongly away). -/
def fullPay (f : PayFacts) : Bool :=
  f.effectiveExercise || f.graciousLeave ||
  (f.sickSpell && decide (f.sickDays ≤ 30)) || f.tuberculosisAssisted ||
  (f.commissionByCompetent && decide (f.commissionMonths ≤ 12) && !f.commissionHasOwnPay) ||
  f.reinstatedBySentence

/-- Source: DL 31095/1940 [anexo2] art. 539 (vigor 1900-01-01). Right to salary of category only (exercise pay lost): sickness over 30 days, or preventive detention by the police. -/
def categoryOnlyPay (f : PayFacts) : Bool :=
  (f.sickSpell && decide (30 < f.sickDays)) || f.preventiveDetention

/-- For a spell of sickness alone, day 30 gives full pay and day 31 category pay only: no gap and no overlap. -/
theorem sick_boundary (d : Nat) :
    let f : PayFacts := ⟨false, false, true, d, false, false, 0, false, false, false⟩
    (fullPay f = true ∨ categoryOnlyPay f = true) ∧ ¬ (fullPay f = true ∧ categoryOnlyPay f = true) := by
  simp [fullPay, categoryOnlyPay]; omega

/-- Source: DL 31095/1940 [anexo2] art. 538 § 1 (vigor 1900-01-01). The chefia gratification belongs to whoever actually performs the functions, except in gracious leave or legal impediment of up to 30 days a year of the titular. -/
def substituteGetsChefiaGratification (performs titularOnGraciousLeave titularLegalImpediment : Bool)
    (impedimentDaysInYear : Nat) : Bool :=
  performs && !(titularOnGraciousLeave || (titularLegalImpediment && decide (impedimentDaysInYear ≤ 30)))

/-- Source: DL 31095/1940 [anexo2] art. 538 § 2 (vigor 1900-01-01). When a new post requires moving locality, up to five days between leaving the old post and taking the new one count as effective exercise of the old. -/
def transferGapCountsAsExercise (movesLocality : Bool) (gapDays : Nat) : Bool := movesLocality && decide (gapDays ≤ 5)

/-- Source: DL 31095/1940 [anexo2] art. 547 (vigor 1900-01-01). Official named to another non-cumulable post must declare his option within ten days after the nomination; failing that he is dismissed from the administrative quadros. `declarationDay` = days after nomination. -/
def dismissedForNoOption (cumulable : Bool) (declarationDay : Option Nat) : Bool :=
  !cumulable && (match declarationDay with | some d => decide (10 < d) | none => true)

/-- Source: DL 31095/1940 [anexo2] art. 550 n.º 4 (vigor 1900-01-01). Months of sickness not counted for seniority in a three-year period: the excess over six continuous or nine interpolated months. -/
def sickMonthsNotCounted (s : SickRecord) : Nat := max (s.longestBlockMonths - 6) (s.totalMonths - 9)

/-- Source: DL 31095/1940 [anexo2] art. 550 (vigor 1900-01-01). Seniority in days: total days minus inactivity (n.º 1), days lost by discipline (n.º 2), illegitimate absence (n.º 3) and the sickness excess (n.º 4, in 30-day months); periods assumed disjoint. -/
def seniorityDays (totalDays inactiveDays disciplinaryLostDays illegitimateAbsenceDays : Nat) (s : SickRecord) : Nat :=
  totalDays - (inactiveDays + disciplinaryLostDays + illegitimateAbsenceDays + 30 * sickMonthsNotCounted s)

/-- Nothing of the sickness is discounted exactly when it stays within 6 continuous and 9 total months. -/
theorem sick_not_counted_zero (s : SickRecord) :
    sickMonthsNotCounted s = 0 ↔ s.longestBlockMonths ≤ 6 ∧ s.totalMonths ≤ 9 := by
  unfold sickMonthsNotCounted; omega

/-! ## Art. 552: seniority lists -/

/-- Source: DL 31095/1940 [anexo2] art. 552 § 1 (vigor 1900-01-01). An appeal against the list is in time if made in the thirty days following publication (days numbered from publication). -/
def listAppealInTime (daysAfterPublication : Nat) : Bool := 1 ≤ daysAfterPublication && daysAfterPublication ≤ 30

/-- Source: DL 31095/1940 [anexo2] art. 552 § 2, § 3 (vigor 1900-01-01). The authority decides within thirty days after hearing the Direcção Geral or the official who drew up the list; if it does not decide in that time, or after its decision, a contentious appeal lies. -/
def contentiousAppealOpen (decided : Bool) (daysSinceAppealReceived : Nat) : Bool :=
  decided || decide (30 < daysSinceAppealReceived)

/-! ## Arts. 560, 564: discipline, prescription and penalties -/

/-- Source: DL 31095/1940 [anexo2] art. 560 (vigor 1900-01-01). Years after which disciplinary responsibility prescribes: five, or the longer criminal limitation period when the fact is also a crime (§ 1); `none` (imprescriptible) for the infractions n.os 2, 6, 7, 11 of art. 580 (§ 2). -/
def prescriptionYears (art580Item : Option Nat) (criminalLimitYears : Option Nat) : Option Nat :=
  match art580Item with
  | some n => if n = 2 ∨ n = 6 ∨ n = 7 ∨ n = 11 then none else some (max 5 (criminalLimitYears.getD 0))
  | none => some (max 5 (criminalLimitYears.getD 0))

/-- Source: DL 31095/1940 [anexo2] art. 560 (vigor 1900-01-01). Whether the right to demand responsibility has prescribed on `today`. -/
def disciplinaryPrescribed (infraction today : Date) (art580Item criminalLimitYears : Option Nat) : Bool :=
  match prescriptionYears art580Item criminalLimitYears with
  | none => false
  | some n => decide (addYears infraction n < today)

/-- The infractions n.os 2, 6, 7, 11 of art. 580 never prescribe, whatever the criminal period. -/
theorem imprescriptible_items (n : Nat) (h : n = 2 ∨ n = 6 ∨ n = 7 ∨ n = 11) (c : Option Nat) (i t : Date) :
    disciplinaryPrescribed i t (some n) c = false := by
  simp [disciplinaryPrescribed, prescriptionYears, h]

/-- Disciplinary penalties of art. 564, in increasing order. -/
inductive PenaltyKind where
  | advertencia | repreensao | multa | suspensao | suspensaoLonga | aposentacaoCompulsiva | demissao
  deriving DecidableEq, Repr

/-- Position in the list of art. 564. -/
def PenaltyKind.rank : PenaltyKind → Nat
  | .advertencia => 1 | .repreensao => 2 | .multa => 3 | .suspensao => 4 | .suspensaoLonga => 5
  | .aposentacaoCompulsiva => 6 | .demissao => 7

/-- Source: DL 31095/1940 [anexo2] art. 564 (vigor 1900-01-01). Penalty n.º 3 (multa) is five to thirty days of pay. -/
def multaDaysValid (d : Nat) : Bool := 5 ≤ d && d ≤ 30

/-- Source: DL 31095/1940 [anexo2] art. 564 (vigor 1900-01-01). Which penalty a suspension of exercise and pay of `d` days is: n.º 4 for 10 to 60 days, n.º 5 for 61 to 180, none otherwise. -/
def suspensionKind (d : Nat) : Option PenaltyKind :=
  if 10 ≤ d ∧ d ≤ 60 then some .suspensao else if 60 < d ∧ d ≤ 180 then some .suspensaoLonga else none

/-- Suspensions exist exactly for 10 to 180 days: no suspension of under 10 days. -/
theorem suspension_range (d : Nat) : (suspensionKind d).isSome = true ↔ 10 ≤ d ∧ d ≤ 180 := by
  unfold suspensionKind; by_cases h1 : 10 ≤ d ∧ d ≤ 60 <;> by_cases h2 : 60 < d ∧ d ≤ 180 <;> simp [h1, h2] <;> omega

/-! ## Arts. 566, 567, 568: effects of penalties -/

/-- Source: DL 31095/1940 [anexo2] art. 566 § único n.º 1, 2 b) (vigor 1900-01-01). Days lost for seniority (multa: the days of pay lost; suspension: the days of suspension, also for aposentação). -/
def seniorityLost (p : PenaltyKind) (days : Nat) : Nat :=
  match p with
  | .multa | .suspensao | .suspensaoLonga => days
  | _ => 0

/-- Source: DL 31095/1940 [anexo2] art. 566 § único n.º 2 a), c) (vigor 1900-01-01). Date until which gracious leave and promotion are barred after a suspension (one year from the end of the penalty). -/
def barredUntil (p : PenaltyKind) (endOfPenalty : Date) : Option Date :=
  match p with
  | .suspensao | .suspensaoLonga => some (addYears endOfPenalty 1)
  | _ => none

/-- Source: DL 31095/1940 [anexo2] art. 566 § único n.º 2 d) (vigor 1900-01-01). For quadro geral officials a suspension passes them to inactivity in the quadro and, over 60 days, opens the vacancy without return to the post. -/
def suspensionStatusQuadroGeral (p : PenaltyKind) (quadroGeral : Bool) : Bool × Bool :=
  match p with
  | .suspensao => (quadroGeral, false)
  | .suspensaoLonga => (quadroGeral, quadroGeral)
  | _ => (false, false)

/-- Source: DL 31095/1940 [anexo2] art. 566 § único n.º 3 (vigor 1900-01-01). After dismissal the official loses all rights and may re-enter, be contracted or provided only after rehabilitation by revision of the process. -/
def mayEnterQuadrosAfterDismissal (rehabilitated : Bool) : Bool := rehabilitated

/-- The art. 566 d) consequences for quadro geral are already given for all officials by art. 521 n.º 3 and § 2. -/
theorem d_subsumed_by_521 (p : PenaltyKind) (g : Bool) (days : Nat) (hk : suspensionKind days = some p) :
    ((suspensionStatusQuadroGeral p g).1 = true → inactiveInside true true .suspensionPenalty = true) ∧
    ((suspensionStatusQuadroGeral p g).2 = true → opensVacancyInside .suspensionPenalty days = true) := by
  unfold suspensionKind at hk
  refine ⟨fun _ => by simp [inactiveInside], fun h => ?_⟩
  simp only [opensVacancyInside, decide_eq_true_eq]
  split at hk
  · cases hk; simp [suspensionStatusQuadroGeral] at h
  · split at hk
    · omega
    · cases hk

/-- Source: DL 31095/1940 [anexo2] art. 567 (vigor 1900-01-01). A quadro official placed in inactivity by suspension over 60 days is, after serving it, a compulsory candidate in every concurso for posts of his category and class; meanwhile he serves where the director-geral decides. -/
def compulsoryCandidate (suspensionDays : Nat) (inactiveInQuadro : Bool) : Bool :=
  decide (60 < suspensionDays) && inactiveInQuadro

/-- A conviction counted by art. 568. -/
structure Conviction where
  date : Date
  isSuspension : Bool
  days : Nat

/-- Sum of the two largest values, if there are at least two. -/
def topTwoSum (l : List Nat) : Option Nat :=
  let r := l.foldl (fun (a : Nat × Nat) x => if x > a.1 then (x, a.1) else if x > a.2 then (a.1, x) else a) (0, 0)
  if l.length ≥ 2 then some (r.1 + r.2) else none

/-- Source: DL 31095/1940 [anexo2] art. 568 (vigor 1900-01-01). Within five years from `anchor` there are three fines, or two suspensions whose days sum to more than 120. -/
def reachedAt (convs : List Conviction) (anchor : Date) : Bool :=
  let win := convs.filter (fun c => decide (anchor ≤ c.date) && decide (c.date ≤ addYears anchor 5))
  decide (3 ≤ (win.filter (fun c => !c.isSuspension)).length) ||
  (match topTwoSum ((win.filter (·.isSuspension)).map (·.days)) with | some s => decide (120 < s) | none => false)

/-- Source: DL 31095/1940 [anexo2] art. 568 (vigor 1900-01-01). Reading A: the five years run from the first conviction of all, `first`. The official goes to the last place of the seniority scale when this holds. -/
def reachedDemotionA (convs : List Conviction) (first : Date) : Bool := reachedAt convs first

/-- Source: DL 31095/1940 [anexo2] art. 568 (vigor 1900-01-01). Reading B: the five years run from the first of the convictions counted, so any conviction may be the anchor. -/
def reachedDemotionB (convs : List Conviction) : Bool := convs.any (fun c => reachedAt convs c.date)

/-- B is wider than A. -/
theorem demotionA_implies_B (convs : List Conviction) (first : Date) (h : first ∈ convs.map (·.date))
    (hA : reachedDemotionA convs first = true) : reachedDemotionB convs = true := by
  simp only [reachedDemotionB, List.any_eq_true]
  obtain ⟨c, hc, rfl⟩ := List.mem_map.mp h
  exact ⟨c, hc, hA⟩

/-- The readings differ: a fine in 2000 then suspensions of 70 and 60 days in 2010 and 2011. -/
theorem demotion_readings_differ :
    let cs : List Conviction := [⟨⟨2000,1,1⟩, false, 0⟩, ⟨⟨2010,1,1⟩, true, 70⟩, ⟨⟨2011,1,1⟩, true, 60⟩]
    reachedDemotionA cs ⟨2000,1,1⟩ = false ∧ reachedDemotionB cs = true := by decide

/-! ## Arts. 582, 583: attenuating and aggravating circumstances -/

structure Attenuating where
  yearsOfService : Nat
  exemplary : Bool
  spontaneousConfession : Bool
  relevantServicesToPatria : Bool
  provocationBySuperior : Bool
  obeyedUndueOrder : Bool

/-- Source: DL 31095/1940 [anexo2] art. 582 (vigor 1900-01-01). Some special attenuating circumstance exists: more than ten years of exemplary service, confession, relevant services, provocation, obeying an order that was not due. -/
def hasSpecialAttenuating (a : Attenuating) : Bool :=
  (decide (10 < a.yearsOfService) && a.exemplary) || a.spontaneousConfession || a.relevantServicesToPatria ||
  a.provocationBySuperior || a.obeyedUndueOrder

structure Aggravating where
  designHoursBefore : Option Nat
  combinedWithOthers : Bool
  duringDisciplinaryPenalty : Bool
  sameOccasionOtherInfraction : Bool
  priorInfractionUnpunished : Bool
  priorPenaltyEnd : Option Date
  infractionDate : Date
  determinedWillToHarm : Bool
  harmOccurredAndForeseeable : Bool

/-- Source: DL 31095/1940 [anexo2] art. 583 § 1 (vigor 1900-01-01). Premeditation: the design formed at least 24 hours before. -/
def premeditated (a : Aggravating) : Bool := match a.designHoursBefore with | some h => decide (24 ≤ h) | none => false

/-- Source: DL 31095/1940 [anexo2] art. 583 § 2 (vigor 1900-01-01). Accumulation: infractions on the same occasion, or one before the earlier was punished. -/
def accumulation (a : Aggravating) : Bool := a.sameOccasionOtherInfraction || a.priorInfractionUnpunished

/-- Source: DL 31095/1940 [anexo2] art. 583 § 3 (vigor 1900-01-01). Reincidence: committed before a year has passed from the day the penalty for an earlier infraction ended. -/
def reincidence (a : Aggravating) : Bool :=
  match a.priorPenaltyEnd with
  | some e => decide (e ≤ a.infractionDate) && decide (a.infractionDate < addYears e 1)
  | none => false

/-- Source: DL 31095/1940 [anexo2] art. 583 (vigor 1900-01-01). Some special aggravating circumstance (n.os 1 to 7). -/
def hasSpecialAggravating (a : Aggravating) : Bool :=
  premeditated a || a.combinedWithOthers || a.duringDisciplinaryPenalty || accumulation a || reincidence a ||
  a.determinedWillToHarm || a.harmOccurredAndForeseeable

/-- Source: DL 31095/1940 [anexo2] art. 583 § 4 (vigor 1900-01-01). With an aggravating circumstance the maximum of the penalty for the gravest infraction must be applied. -/
def mustApplyMaximum (a : Aggravating) : Bool := hasSpecialAggravating a

/-- The penalty immediately below, in the list of art. 564 (the lowest stays). -/
def PenaltyKind.below : PenaltyKind → PenaltyKind
  | .advertencia => .advertencia | .repreensao => .advertencia | .multa => .repreensao
  | .suspensao => .multa | .suspensaoLonga => .suspensao
  | .aposentacaoCompulsiva => .suspensaoLonga | .demissao => .aposentacaoCompulsiva

/-- Source: DL 31095/1940 [anexo2] art. 582 § único (vigor 1900-01-01). With a special attenuating circumstance (and, by art. 583 § 4, no aggravating one) the penalty immediately below the one deserved is applied. -/
def penaltyAfterAttenuation (base : PenaltyKind) (att : Attenuating) (agg : Aggravating) : PenaltyKind :=
  if hasSpecialAttenuating att && !hasSpecialAggravating agg then base.below else base

/-- Source: DL 31095/1940 [anexo2] art. 582 § único (vigor 1900-01-01). Alternative to the lower penalty: reduce the duration of the punishment to half (rounded down). -/
def halvedDuration (days : Nat) : Nat := days / 2

/-- Any special aggravating circumstance cancels every attenuating one. -/
theorem aggravating_blocks_attenuation (b : PenaltyKind) (att : Attenuating) (agg : Aggravating)
    (h : hasSpecialAggravating agg = true) : penaltyAfterAttenuation b att agg = b := by
  simp [penaltyAfterAttenuation, h]

/-- The lowest penalty cannot be lowered, so an attenuating circumstance does nothing for a mere warning. -/
theorem below_advertencia : PenaltyKind.below .advertencia = .advertencia := rfl

/-- Halving can bring a suspension of the minimum 10 days to 5, which is outside the 10-day minimum frame of art. 564. -/
theorem halving_leaves_frame : suspensionKind 10 ≠ none ∧ suspensionKind (halvedDuration 10) = none := by decide

/-! ## Arts. 594, 598, 601, 604: procedure -/

/-- Source: DL 31095/1940 [anexo2] art. 594 (vigor 1900-01-01). Preventive suspension (without pay, or with category pay only) lasts until the decision, never more than 90 days. -/
def preventiveSuspensionLawful (days : Nat) : Bool := days ≤ 90

/-- Who orders it: the minister for officials of the 1.ª category of the quadro geral; else the authority or corpo under whose immediate orders the official serves. -/
inductive PreventiveOrderer where
  | ministro | immediateAuthority
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 594 § 1 (vigor 1900-01-01). Competent authority for the preventive suspension. -/
def preventiveOrderer (firstCategoryQuadroGeral : Bool) : PreventiveOrderer :=
  if firstCategoryQuadroGeral then .ministro else .immediateAuthority

/-- Source: DL 31095/1940 [anexo2] art. 594 § 2 (vigor 1900-01-01). Pay lost in preventive suspension is repaid when the official is cleared; otherwise confirmed, and the days served count toward a suspension penalty (days still to serve, never negative). -/
def preventiveSettlement (cleared : Bool) (preventiveDays penaltySuspensionDays : Nat) : Bool × Nat :=
  if cleared then (true, 0) else (false, penaltySuspensionDays - preventiveDays)

/-- Source: DL 31095/1940 [anexo2] art. 598 (vigor 1900-01-01). The time given to answer the accusation in writing is at least five and at most twenty days. -/
def answerTermValid (days : Nat) : Bool := 5 ≤ days && days ≤ 20

/-- Source: DL 31095/1940 [anexo2] art. 598 § 1, § 2 (vigor 1900-01-01). Service of the accusation: registered mail with return receipt; for an absent official in unknown place, a notice in the Diário do Govêrno. -/
inductive Service where
  | registeredMailWithReceipt | noticeInDiarioDoGoverno | handDelivered
  deriving DecidableEq, Repr

def serviceValid (viaMail : Bool) (unknownPlace : Bool) (s : Service) : Bool :=
  if unknownPlace then decide (s = .noticeInDiarioDoGoverno)
  else if viaMail then decide (s = .registeredMailWithReceipt) else decide (s = .handDelivered ∨ s = .registeredMailWithReceipt)

/-- Source: DL 31095/1940 [anexo2] art. 601 (vigor 1900-01-01). The instructor must report and propose a penalty unless he is himself the deciding authority. -/
def instructorMustReport (isDecidingAuthority : Bool) : Bool := !isDecidingAuthority

/-- Source: DL 31095/1940 [anexo2] art. 601 § 1, § 2 (vigor 1900-01-01). A process started by an inspector must be sent on within thirty days of its opening; if the accused belongs to the quadro geral it always goes to the Minister. -/
def inspectorProcessSentInTime (daysFromOpening : Nat) : Bool := daysFromOpening ≤ 30

def inspectorProcessGoesToMinister (startedByInspector quadroGeral : Bool) : Bool := startedByInspector && quadroGeral

/-- The points of the director-geral's opinion. -/
inductive OpinionPoint where
  | formalRegularity | materialExistence | qualificationAsInfraction | circumstances | gravityAndPenalty
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 604 (vigor 1900-01-01). When the Minister has competence, the director-geral gives an opinion within five days on all five points. -/
def opinionValid (days : Nat) (covered : List OpinionPoint) : Bool :=
  decide (days ≤ 5) &&
  [OpinionPoint.formalRegularity, .materialExistence, .qualificationAsInfraction, .circumstances, .gravityAndPenalty].all
    (fun p => covered.contains p)

end Law.Acts.DL_31095_1940.P003
