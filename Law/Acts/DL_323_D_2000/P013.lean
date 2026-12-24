import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# DL 323-D/2000 (Regulamento Geral e Disciplinar dos Centros Educativos), selected articles

## Articles formalized
* 16 (centros ou unidades especiais): court authorization or provisional crisis transfer with ratification asked
  within 48 hours; duration capped by the measure; no restrictions beyond the measure's regime.
* 24 (dossier individual): one dossier per educando, separate (apensado) dossiers when a penal measure runs at the
  same time, destruction five years after the 21st birthday.
* 26 (actividades formativas obrigatórias): night rest of at least 8 consecutive hours; at least two recreation
  periods of 30 to 60 minutes.
* 27, 29 (formação escolar / vocacional): substitution for internamentos of at most six months; 15 or 30 weekly
  hours; the dispensations of 29 n.º 6; at least two programmes or outside programmes (29 n.º 3).
* 28: at least two regular weekly activities, at least five hours in total.
* 35 (afectação e apresentação): presentation on working days in daytime unless the 145 b)-e) LTE purpose and the
  circumstances prevent it (then prior communication); place reservation of 30 days from the admission date.
* 37 (cessação, vigor 2026-03-17): the dates the exit may take place on (n.º 4-6) and transport costs (n.º 7).
* 39 (visitas): weekly minimum, 2 hours per week, per-visit cap of 1 hour (2 exceptionally), at most 3 visitors,
  24-hour notice, special visit at least every two months, one educando per visitor and its exceptions.
* 40: holiday leave of at most 15 consecutive days unless exceptional and with prior court authorization.
* 42, 49 n.º 3, 53 n.º 11, 55: the 24/48-hour deadlines after return, after entry.
* 48 (ausência não autorizada): definition, extension of the measure by the absence, loss of pocket money and
  bolsa, communication to the court (immediate / 24 hours) and to the parents (24 hours).
* 50 (articulação com o tribunal): the list of events reported within 48 hours, immediate isolation report,
  absence report through art. 48, the 30-day trigger of n.º 2 b).
* 58: individual room or dormitory of at most three.
* 65: return of belongings; registered letter when the educando is absent; court informed after six months.
* 67, 70, 72: reserve fund (at least one third, measures over six months), bolsa (over one month), social benefits
  (over six months).
* 88: seized objects suggesting a crime sent within 10 days to the court or the Ministério Público.
* 114: choice of instructor, 48-hour communication of the procedimento comum, conclusion within 10 working days.

## Modelling choices and readings
* Times are natural numbers: hours (or minutes where stated) counted from the trigger the article names; days are
  `Date.toDays` day numbers. Facts left to judgment ("fundamentada", "sempre que possível", "excepcionais",
  "grave perturbação") are `Bool` inputs. Months of a measure are whole months.
* Holidays are not fixed here: art. 37 and 114 take any calendar `Law.Prazos.Cal`.
* 24 n.º 5: "decorridos cinco anos sobre a data em que ... completarem 21 anos" = the 26th birthday. A 29 February
  birth has no 26th birthday in the calendar (`leapday_birth_no_26th_birthday`); we take 1 March then (assumption).
* 29 n.º 6 c): "idade superior a 16 anos" read as completed age > 16, so a 16-year-old authorized to work outside
  is not dispensed (`sixteen_year_old_worker_not_dispensed`).
* 65 n.º 5: the start of the six months is not said; it is a parameter.
* 114 n.º 5: the start of the 10 working days is not said; we count from the instauração (parameter).

## Notes (not findings)
* "Seis meses" splits cleanly: a six-month internamento is short for 27 n.º 3 / 29 n.º 7 and outside 67 and 72
  (`six_month_partition`).
* 37 n.º 5 lets the court authorize exit on 23 December even when that is a Sunday (25 December on a Tuesday, as
  in 2029: `natal_exit_on_sunday_2029`), and n.º 6 two days early may land on a Saturday; both are authorizations,
  so harmless.
* 35 n.º 5 counts the 30 days from the admission date indicated to the court, 50 n.º 2 b) from the communication
  designating the centre: when they differ, the director may report non-presentation while the place is still
  reserved (`nonpresentation_report_before_lapse`). The articles have different purposes; noted only.
* 50 n.º 2 f) and 114 n.º 4 both give 48 hours for the procedimento comum: consistent.

## Findings
* 39 n.ºs 3 and 9: depends on the reading. The two hours a week of n.º 3 may be used «numa só visita
  ou em mais de uma»; by n.º 9, «A duração de cada período de visita não deverá exceder uma hora,
  podendo, em casos excepcionais, prolongar-se até ao limite máximo de duas horas».
  - «período de visita» is each visit: with one visit a week, the two hours are possible only as an
    exceptional case (`single_weekly_visit_needs_exception`).
  - «período de visita» is a part of a visit, so one visit can have two periods of one hour, or the
    single visit of n.º 3 is itself one of the cases in which the period is longer. No defect. No
    theorem encodes this reading.

## Left out
Art. 54 (triaged). Purely descriptive or organisational paragraphs (16 n.º 1, 24 n.º 1 and 4, 26 n.º 1-2,
27 n.º 1-2 and 4, 28 n.º 1 and 3, 29 n.º 1-2, 4 and 8, 37 n.º 1-3, 39 n.º 2, 5, 7-8, 12-17, 40 n.º 1-7, 9-10,
48 n.º 4, 7 and 9, 49 n.º 1-2 and 4, 53 n.º 1-10, 58 n.º 2-5, 65 n.º 1-3, 70 n.º 2).
-/

namespace Law.Acts.DL_323_D_2000.P013

open Law Law.Prazos

/-- An act done at hour `act` meets a deadline of `limit` hours counted from `trigger`. -/
def withinHours (trigger act limit : Nat) : Prop := trigger ≤ act ∧ act ≤ trigger + limit

instance (t a l : Nat) : Decidable (withinHours t a l) := by unfold withinHours; infer_instance

/-! ## Article 16 -/

/-- Source: DL 323-D/2000 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Ratification of a crisis transfer is asked
within 48 hours. -/
def crisisRatificationHours : Nat := 48

/-- Source: DL 323-D/2000 [anexo] art. 16 n.º 2-4 (vigor 1900-01-01). Lawfulness of a stay in a special unit:
court authorization on a reasoned proposal with plan, or a provisional crisis transfer whose ratification was asked
within 48 hours; duration within the measure and no restriction beyond its regime. -/
def specialUnitLawful (courtAuthorized proposalWithPlan crisis : Bool) (transferHour requestHour : Nat)
    (stayMonths measureMonths : Nat) (restrictionsBeyondRegime : Bool) : Prop :=
  ((courtAuthorized ∧ proposalWithPlan) ∨
    (crisis ∧ withinHours transferHour requestHour crisisRatificationHours)) ∧
  stayMonths ≤ measureMonths ∧ restrictionsBeyondRegime = false

/-! ## Article 24 -/

/-- Source: DL 323-D/2000 [anexo] art. 24 n.º 2-3 (vigor 1900-01-01). Number of dossiers of an educando: one, or
two (apensados) while a penal measure runs at the same time as the tutelary one. -/
def dossierCount (simultaneousPenalMeasure : Bool) : Nat := if simultaneousPenalMeasure then 2 else 1

/-- Source: DL 323-D/2000 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Destruction date of the tutelary dossier: five
years after the 21st birthday, i.e. the 26th birthday (1 March when that date does not exist). -/
def destructionDate (birth : Date) : Date :=
  let t : Date := ⟨birth.y + 26, birth.m, birth.d⟩
  if t.valid then t else ⟨birth.y + 26, 3, 1⟩

/-- Source: DL 323-D/2000 [anexo] art. 24 n.º 5 (vigor 1900-01-01). The dossier must be destroyed on `today`. -/
def mustBeDestroyed (birth today : Date) : Bool := decide (destructionDate birth ≤ today)

/-- Someone born on 29 February has no 26th birthday: 21 + 5 is never a multiple of 4. -/
theorem leapday_birth_no_26th_birthday (y : Nat) (h : y % 4 = 0) :
    (⟨y + 26, 2, 29⟩ : Date).valid = false := by
  have h1 : (y + 26) % 4 = 2 := by omega
  have h2 : (y + 26) % 400 ≠ 0 := by omega
  simp [Date.valid, Date.daysInMonth, Date.isLeap, h1, h2]

/-! ## Article 26 -/

/-- Source: DL 323-D/2000 [anexo] art. 26 n.º 3-4 (vigor 1900-01-01). Daily schedule check: night rest of at least
8 consecutive hours (480 minutes) and at least two recreation periods, each 30 to 60 minutes. -/
def dailyScheduleOk (nightRestMinutes : Nat) (recreation : List Nat) : Prop :=
  480 ≤ nightRestMinutes ∧ 2 ≤ recreation.length ∧ ∀ r ∈ recreation, 30 ≤ r ∧ r ≤ 60

/-- Recreation can never take more than one hour per period, but two periods give at least one hour a day. -/
theorem recreation_at_least_one_hour (n : Nat) (a b : Nat) (rest : List Nat)
    (h : dailyScheduleOk n (a :: b :: rest)) : 60 ≤ a + b := by
  obtain ⟨_, _, h3⟩ := h
  have ha := h3 a (by simp); have hb := h3 b (by simp); omega

/-! ## Articles 27 and 29 -/

/-- Source: DL 323-D/2000 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Internamentos of at most six months may replace
the normal school programme by supervised study. Also art. 29 n.º 7 (same threshold for vocational training). -/
def shortInternamento (months : Nat) : Bool := decide (months ≤ 6)

/-- Source: DL 323-D/2000 [anexo] art. 29 n.º 6 (vigor 1900-01-01). Grounds of dispensation from vocational
activities: under 14, health, over 16 and authorized to work outside. -/
def dispensable (age : Nat) (healthPrevents authorizedOutsideWork : Bool) : Bool :=
  decide (age < 14) || healthPrevents || (decide (16 < age) && authorizedOutsideWork)

/-- Source: DL 323-D/2000 [anexo] art. 29 n.º 5 (vigor 1900-01-01). Minimum weekly hours of vocational activities:
15 with the school programme, 30 without. -/
def vocationalMinHours (attendsSchool : Bool) : Nat := if attendsSchool then 15 else 30

/-- Source: DL 323-D/2000 [anexo] art. 29 n.º 5-7 (vigor 1900-01-01). Compliance of the weekly vocational load:
dispensed educandos (n.º 6, a power: `dispensed` must be granted on a ground) and short internamentos with
substitute activities (n.º 7) are exempt; otherwise the n.º 5 minimum. -/
def vocationalOk (age : Nat) (health outsideWork dispensed attendsSchool : Bool)
    (months : Nat) (substituted : Bool) (hours : Nat) : Prop :=
  (dispensed ∧ dispensable age health outsideWork) ∨ (shortInternamento months ∧ substituted) ∨
  vocationalMinHours attendsSchool ≤ hours

/-- Source: DL 323-D/2000 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Choice of training: at least two programmes in
the centre, or outside programmes. -/
def trainingChoiceOk (programmesInCentre : Nat) (outsideAvailable : Bool) : Bool :=
  decide (2 ≤ programmesInCentre) || outsideAvailable

theorem sixteen_year_old_worker_not_dispensed :
    dispensable 16 false true = false := by decide

/-- Between 14 and 16 only health dispenses. -/
theorem fourteen_to_sixteen_only_health (age : Nat) (h1 : 14 ≤ age) (h2 : age ≤ 16) (w : Bool) :
    dispensable age false w = false := by
  simp [dispensable]; omega

/-! ## Article 28 -/

/-- Source: DL 323-D/2000 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Socio-cultural and sports programmes: at least two
regular weekly activities totalling at least five hours (minutes per activity). -/
def sportsWeekOk (activities : List Nat) : Prop := 2 ≤ activities.length ∧ 300 ≤ activities.sum

/-! ## Article 35 -/

/-- Source: DL 323-D/2000 [anexo] art. 35 n.º 3-4 (vigor 1900-01-01). Presentation at the centre: on a working day
in daytime, unless the internamento is for the purposes of art. 145 b)-e) LTE and the circumstances do not permit,
in which case it must be preceded by communication to the centre. -/
def presentationOk (workingDayDaytime purpose145bToE circumstancesPrevent priorCommunication : Bool) : Bool :=
  workingDayDaytime || (purpose145bToE && circumstancesPrevent && priorCommunication)

/-- Source: DL 323-D/2000 [anexo] art. 35 n.º 5-6 (vigor 1900-01-01). The place stays reserved for 30 days from the
admission date indicated to the court (day numbers); after that the court must confirm. -/
def placeReserved (admissionDay today : Nat) : Bool := decide (today ≤ admissionDay + 30)

/-- Source: DL 323-D/2000 [anexo] art. 50 n.º 2 b) (vigor 1900-01-01). Non-presentation is reported once 30 days
have elapsed after the communication designating the centre, within 48 hours (2 days) of that. -/
def nonPresentationReportFrom (communicationDay : Nat) : Nat := communicationDay + 30

/-- When the admission date is later than the communication, the 50 n.º 2 b) report falls while 35 n.º 5 still
keeps the place reserved. -/
theorem nonpresentation_report_before_lapse (c a : Nat) (h : c < a) :
    placeReserved a (nonPresentationReportFrom c) = true := by
  simp [placeReserved, nonPresentationReportFrom]; omega

/-! ## Article 37 -/

/-- Last business day strictly before day `n`, searched up to `k` days back. -/
def prevBizFrom (C : Cal) : Nat → Nat → Nat
  | 0, n => n - 1
  | k + 1, n => if C.biz (n - 1) then n - 1 else prevBizFrom C k (n - 1)

/-- Source: DL 323-D/2000 [anexo] art. 37 n.º 4-6 (vigor 2026-03-17). Days on which the exit may take place when the
measure ends on day `e`: `e` itself; the previous working day if `e` is a Saturday, Sunday or holiday and the court
authorizes (n.º 4); 23 December if `e` is 25 December and the court authorizes (n.º 5); two days early for pressing
reinsertion reasons with authorization (n.º 6). -/
def allowedExitDays (C : Cal) (e : Nat) (auth4 auth5 pressing auth6 : Bool) : List Nat :=
  let t := Date.ofDays e
  [e] ++ (if !C.biz e && auth4 then [prevBizFrom C 14 e] else []) ++
    (if t.m == 12 && t.d == 25 && auth5 then [Date.toDays ⟨t.y, 12, 23⟩] else []) ++
    (if pressing && auth6 then [e - 2] else [])

/-- Source: DL 323-D/2000 [anexo] art. 37 n.º 7 (vigor 2026-03-17). The DGRSP pays the return trip when the centre is
outside the island of residence. -/
def dgrspPaysReturnTrip (centreIsland residenceIsland : Nat) : Bool := centreIsland != residenceIsland

/-- 25 December 2029 is a Tuesday; the court may authorize exit on 23 December, a Sunday. -/
theorem natal_exit_on_sunday_2029 (C : Cal) :
    Date.toDays ⟨2029, 12, 23⟩ ∈ allowedExitDays C (Date.toDays ⟨2029, 12, 25⟩) false true false false ∧
    Date.weekday ⟨2029, 12, 25⟩ = 1 ∧ Date.weekday ⟨2029, 12, 23⟩ = 6 := by
  refine ⟨?_, by decide, by decide⟩
  simp only [allowedExitDays]
  have : Date.ofDays (Date.toDays ⟨2029, 12, 25⟩) = ⟨2029, 12, 25⟩ := by decide
  rw [this]; simp

/-! ## Article 39 -/

/-- Source: DL 323-D/2000 [anexo] art. 39 n.º 3, 9 (vigor 1900-01-01). A week of visits (minutes
each): at least one visit, at least two hours in total, each visit at most one hour, or two hours in
exceptional cases («período de visita» read as each visit, see Findings). -/
def weeklyVisitsOk (visits : List Nat) (exceptional : Bool) : Prop :=
  1 ≤ visits.length ∧ 120 ≤ visits.sum ∧ ∀ v ∈ visits, v ≤ (if exceptional then 120 else 60)

/-- Source: DL 323-D/2000 [anexo] art. 39 n.º 4 (vigor 1900-01-01). Special visits at least every two months. -/
def specialVisitIntervalOk (months : Nat) : Bool := decide (1 ≤ months ∧ months ≤ 2)

/-- Source: DL 323-D/2000 [anexo] art. 39 n.º 6 (vigor 1900-01-01). Visits requested at least 24 hours ahead, save
justified exceptional circumstances. -/
def visitRequestOk (requestHour visitHour : Nat) (exceptional : Bool) : Bool :=
  exceptional || decide (requestHour + 24 ≤ visitHour)

/-- Source: DL 323-D/2000 [anexo] art. 39 n.º 10-11 (vigor 1900-01-01). At most three simultaneous visitors (more on a
special visit or authorized exception); one educando per visitor unless siblings and kin to the 2nd degree, or an
authorized special circumstance. -/
def visitCompositionOk (visitors educandosVisited : Nat) (specialOrAuthorized siblingsKin2nd otherAuthorized : Bool) :
    Bool :=
  (decide (visitors ≤ 3) || specialOrAuthorized) &&
  (decide (educandosVisited ≤ 1) || siblingsKin2nd || otherAuthorized)

/-- Source: DL 323-D/2000 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Visits are authorized unless forbidden by the
court or opposed by the educando on an atendível ground. -/
def visitAuthorized (courtForbids opposesWithGround : Bool) : Bool := !courtForbids && !opposesWithGround

/-- Finding that depends on the reading: if «período de visita» is each visit, one weekly visit
meets the two-hour minimum only as an exceptional case. If it is a part of a visit, there is no
defect. -/
theorem single_weekly_visit_needs_exception (v : Nat) : ¬ weeklyVisitsOk [v] false := by
  simp [weeklyVisitsOk]; omega

theorem single_weekly_visit_ok_exceptionally : weeklyVisitsOk [120] true := by
  simp [weeklyVisitsOk]

/-! ## Article 40 -/

/-- Source: DL 323-D/2000 [anexo] art. 40 n.º 8 (vigor 1900-01-01). Holiday leave: at most 15 consecutive days, save
exceptional reasoned cases with prior court authorization. -/
def holidayLeaveOk (days : Nat) (exceptional priorCourtAuth : Bool) : Bool :=
  decide (days ≤ 15) || (exceptional && priorCourtAuth)

/-! ## Articles 42, 49, 53, 55 -/

/-- Source: DL 323-D/2000 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Evaluation of an authorized exit within 24 hours
of return, whenever possible. -/
def exitEvaluationOk (possible : Bool) (returnHour evalHour : Nat) : Prop :=
  possible = false ∨ withinHours returnHour evalHour 24

/-- Source: DL 323-D/2000 [anexo] art. 49 n.º 3 (vigor 1900-01-01). Hearing within 24 hours of return from an
unauthorized absence. -/
def absenceHearingOk (returnHour hearingHour : Nat) : Prop := withinHours returnHour hearingHour 24

/-- Source: DL 323-D/2000 [anexo] art. 53 n.º 11 (vigor 1900-01-01). Health examination within 48 hours of entry. -/
def healthExamOk (entryHour examHour : Nat) : Prop := withinHours entryHour examHour 48

/-- Source: DL 323-D/2000 [anexo] art. 55 n.º 1 (vigor 1900-01-01). Ficha de acolhimento within 48 hours, except for
internamento to serve a detention. -/
def admissionFormOk (forDetention : Bool) (entryHour formHour : Option Nat) : Prop :=
  forDetention = true ∨ ∃ e f, entryHour = some e ∧ formHour = some f ∧ withinHours e f 48

/-! ## Article 48 -/

/-- Source: DL 323-D/2000 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Unauthorized absence: leaving without the
director's written authorization, or not returning at the fixed time from an authorized exit. -/
def unauthorizedAbsence (left writtenAuth : Bool) (dueBackHour : Option Nat) (now : Nat) (back : Bool) : Bool :=
  (left && !writtenAuth) || (match dueBackHour with | some h => decide (h < now) && !back | none => false)

/-- Source: DL 323-D/2000 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Execution is interrupted during the absence: the
end of the measure moves by the absence time (hours). -/
def adjustedEndHour (plannedEnd absenceHours : Nat) : Nat := plannedEnd + absenceHours

/-- Source: DL 323-D/2000 [anexo] art. 48 n.º 3 (vigor 1900-01-01). Pocket money and training bolsa are not paid for
the absence time (amount per hour of the period). -/
def allowanceDue (perHour : Cents) (periodHours absenceHours : Nat) : Cents :=
  perHour * ((periodHours - absenceHours : Nat) : Int)

inductive Regime | fechado | semiaberto | aberto | especial
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 48 n.º 5-6 (vigor 1900-01-01). Hours from knowledge within which the court must
be told: immediately (0) for a closed centre or when grave disturbance is foreseeable, otherwise 24, even if the
educando is back. Also art. 50 n.º 4 (absence reported in these periods). -/
def courtNoticeHours : Regime → Bool → Nat
  | .fechado, _ => 0
  | _, graveDisturbance => if graveDisturbance then 0 else 24

/-- Source: DL 323-D/2000 [anexo] art. 48 n.º 8 (vigor 1900-01-01). Parents and reinsertion services are told within
the 24 hours of n.º 6, whatever the regime. -/
def parentsNoticeHours : Nat := 24

/-- The absence time never shortens the measure. -/
theorem absence_extends (e a : Nat) : e ≤ adjustedEndHour e a := by simp [adjustedEndHour]

/-! ## Article 50 -/

inductive Event50
  | presentation | nonPresentation | transfer | returnAfterAbsence | visitRefusal | commonProcedure
  | disciplinaryReport | appealDecision | crimeIndications | isolationDecision | seriousIllness | accident
  | hospital | treatmentRefusal | suicideAttempt | hungerStrike | marriage | pregnancy | birth | death
  | cessation | isolationEffective | absence (r : Regime) (grave : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 50 n.º 2-5 (vigor 1900-01-01). Maximum hours for the director's report to the
court: 48 for the events of n.º 2 a)-v), immediately for effective isolation (n.º 3), art. 48 periods for absences
(n.º 4). The same 48 hours apply to copies to the reinsertion services (n.º 5). -/
def reportHours : Event50 → Nat
  | .isolationEffective => 0
  | .absence r g => courtNoticeHours r g
  | _ => 48

/-- Source: DL 323-D/2000 [anexo] art. 50 n.º 2 l) (vigor 1900-01-01). Illness is reported when serious, or when the
foreseeable interruption of activities exceeds one month (days > 30 read as over a month). -/
def illnessReportable (serious : Bool) (foreseeableInterruptionDays : Nat) : Bool :=
  serious || decide (30 < foreseeableInterruptionDays)

/-! ## Article 58 -/

/-- Source: DL 323-D/2000 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Accommodation: individual room, or (if not
possible) a space in a dormitory for at most three educandos. -/
def accommodationOk (individualRoomPossible : Bool) (occupants : Nat) : Bool :=
  if individualRoomPossible then occupants == 1 else decide (1 ≤ occupants ∧ occupants ≤ 3)

/-! ## Article 65 -/

/-- Source: DL 323-D/2000 [anexo] art. 65 n.º 4 (vigor 1900-01-01). When the educando is absent at cessation, the
handover needs prior notice by registered letter with receipt. -/
def handoverNoticeRequired (educandoPresent : Bool) : Bool := !educandoPresent

/-- Source: DL 323-D/2000 [anexo] art. 65 n.º 5 (vigor 1900-01-01). Unclaimed belongings: the court is informed once
six months have run (start of the period is a parameter). -/
def informCourtUnclaimed (claimed : Bool) (startMonth nowMonth : Nat) : Bool :=
  !claimed && decide (startMonth + 6 ≤ nowMonth)

/-! ## Articles 67, 70, 72 -/

/-- Source: DL 323-D/2000 [anexo] art. 67 n.º 1-2 (vigor 1900-01-01). Reserve fund: for measures over six months, at
least one third of all amounts received, except donations whose donors set another destination. -/
def reserveFundOk (measureMonths : Nat) (received earmarkedDonations fund : Cents) : Prop :=
  measureMonths ≤ 6 ∨ received - earmarkedDonations ≤ 3 * fund

/-- Source: DL 323-D/2000 [anexo] art. 70 n.º 1 (vigor 1900-01-01). School or training attendance over one month may
give a bolsa (days > 30 read as over a month). -/
def bolsaEligible (attendanceDays : Nat) : Bool := decide (30 < attendanceDays)

/-- Source: DL 323-D/2000 [anexo] art. 72 (vigor 1900-01-01). For internamentos over six months the centre requests
payment of the social benefits to the educando's account. -/
def requestSocialBenefits (months : Nat) : Bool := decide (6 < months)

/-- The six-month thresholds of 27/29, 67 and 72 partition the durations with no gap or overlap. -/
theorem six_month_partition (m : Nat) :
    (shortInternamento m = true ↔ requestSocialBenefits m = false) ∧
    (shortInternamento m = true ↔ ∀ r e f, reserveFundOk m r e f) := by
  constructor
  · simp [shortInternamento, requestSocialBenefits]
  · constructor
    · intro h r e f; left; simpa [shortInternamento] using h
    · intro h
      have := h 1 0 0
      simp [reserveFundOk] at this
      simpa [shortInternamento] using this

/-! ## Article 88 -/

inductive Recipient88 | court | ministerioPublico | none
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 88 n.º 2 (vigor 1900-01-01). Seized items whose possession suggests a crime go
to the court that ordered the internamento of the educando found with them, otherwise to the Ministério Público. -/
def seizedRecipient (suggestsCrime foundWithEducando : Bool) : Recipient88 :=
  if !suggestsCrime then .none else if foundWithEducando then .court else .ministerioPublico

/-- Source: DL 323-D/2000 [anexo] art. 88 n.º 2-3 (vigor 1900-01-01). Sending (and the copy to the reinsertion
services) within 10 days of the seizure. -/
def seizedSentOk (seizureDay sentDay : Nat) : Bool := decide (seizureDay ≤ sentDay ∧ sentDay ≤ seizureDay + 10)

/-! ## Article 114 -/

/-- Source: DL 323-D/2000 [anexo] art. 114 n.º 3 (vigor 1900-01-01). The instructor may not be the technician in charge
of the educando nor anyone involved in the occurrence. -/
def instructorEligible (isResponsibleTechnician involved : Bool) : Bool := !isResponsibleTechnician && !involved

/-- Source: DL 323-D/2000 [anexo] art. 114 n.º 4-5 (vigor 1900-01-01). A disciplinary procedure is timely when the
procedimento comum was communicated to the court within 48 hours (hours from instauração) and it was concluded
within 10 working days (days from instauração). -/
def procedureTimely (C : Cal) (common : Bool) (communicationHours : Nat) (startDay endDay : Nat) : Prop :=
  (common = false ∨ communicationHours ≤ 48) ∧ startDay ≤ endDay ∧
    dentroDeUteis C.biz startDay 10 endDay = true

/-- From Friday, 9 January 2026, the ten working days end on Friday the 23rd: Saturday is late. -/
example :
    procedureTimely pt false 0 (Date.toDays ⟨2026, 1, 9⟩) (Date.toDays ⟨2026, 1, 23⟩) ∧
    ¬ procedureTimely pt false 0 (Date.toDays ⟨2026, 1, 9⟩) (Date.toDays ⟨2026, 1, 24⟩) := by
  unfold procedureTimely
  decide +kernel

theorem common_procedure_consistent : reportHours .commonProcedure = 48 := rfl

end Law.Acts.DL_323_D_2000.P013
