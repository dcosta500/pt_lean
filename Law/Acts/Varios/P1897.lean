import Law.Common

/-!
# Miscellaneous acts, batch 1897

Articles from DL 134/2009 (telephone customer-service lines), DL 206/2009 (título de especialista: admission,
jury and tests), DL 216/2012 (policing of sports events), DL 134/2012 annex (statute of the Comissão de
Normalização Contabilística, CNC), DL 257/2012 (textile labelling) and DL 23/2012 (IGAMAOT).

## Articles formalized
* DL 134/2009 art. 6: 60 s waiting cap (counted from the choice of the contact option when there is a menu),
  call-back fallback answered within 2 working days, menu of at most 5 initial options with the contact option,
  cancellation option for continued services, 3-working-day cancellation confirmation, 90-day reversal of the
  burden of proof.
* DL 134/2009 art. 7: outgoing calls only between 9h and 22h (consumer's time zone) unless prior agreement;
  identification and hang-up duties.
* DL 134/2009 art. 8 n.os 4-6: answer immediately or within 3 working days of the first contact (unless justified),
  transfer within 60 s, no hanging up before the end.
* DL 134/2009 art. 12: entry into force 180 days after publication (2009-06-02).
* DL 206/2009 art. 7: admission conditions (degree, 10 years of experience of which 5 effective in the last 10,
  counting only post-degree experience outside higher-education teaching; curriculum quality as input).
* DL 206/2009 arts. 11, 13, 14: procedural deadlines (30 / 5 / 15 / 5 / 30 working days) and test durations.
* DL 206/2009 art. 12: no abstentions, 2/3-of-vogais quorum, eligibility to vote on the final result, and when the
  president votes (relevant professor with casting vote, or tie).
* DL 216/2012 art. 7: calendar to be given at least 30 days before the season, on pain of losing State
  co-financing; art. 10: the transitional 2012-11-30 deadline for 2013 street events; art. 12: entry into force
  30 days after publication (2012-10-09).
* DL 216/2012 art. 8: guideline police numbers per category and risk, who decides a reinforcement (central vs
  territorial command) and its 48 h / 4-working-day lead times.
* DL 134/2012 anexo art. 8: 4-year term renewable once, removal only for "falta grave", grounds of cessation.
* DL 134/2012 anexo arts. 11, 12: 15 / 30 / 30-day designation deadlines; loss of mandate and 30-day replacement.
* DL 134/2012 anexo art. 14: meetings, quorum (2/3 of designated members, simple majority after half an hour) and
  majorities (2/3 of present with a simple majority in office present; majority in office for al. c)).
* DL 134/2012 anexo art. 16: composition of the two committees (9 members each) and the 2/3 co-option majority;
  art. 19: weekly meetings, 2/3 quorum, replacement after 4 consecutive unjustified absences.
* DL 257/2012 art. 4 n.º 3: testing costs borne by the trader when the composition is non-conforming;
  art. 9: products placed before 2012-05-08 may be made available until 2014-11-09.

## Modelling choices and readings
* Working days: Monday-Friday minus a holiday predicate supplied as a parameter (`addWorkingDays`). Calendar-day
  deadlines use `Date.addDays`; the nominal date is computed, without CPA/CPC counting rules.
* "x days after publication" is `publication + x` days.
* Judgment facts ("motivo devidamente justificado", "currículo de qualidade", "falta grave", "fatores
  excecionais") are `Bool` inputs.
* DL 134/2009 art. 6 n.º 5: "com excepção dos horários em que o atendimento se processe exclusivamente através de
  sistema de atendimento automático" can attach only to the contact-option duty (nearest clause, our reading) or
  to the whole sentence including the 5-option cap. The readings differ exactly for menus of more than 5 options
  in automatic-only hours (`menu_readings_differ`). Note, not a finding.
* DL 134/2009 art. 7 n.º 1: "salvo acordo prévio" is read as lifting the whole time restriction.
* DL 216/2012 art. 8 n.º 1 a): ratios "na ordem de" 1/200 (high risk) and 1/500 or 1/600 (normal risk) are
  orientation criteria; we compute ceil(spectators/ratio) with the 3-agent floor, and for normal risk the band
  [ceil(s/600), ceil(s/500)]. The junior band (3-5) and juvenile band (2-3) overlap at 3 (`junior_juvenile_overlap`).
* DL 206/2009 art. 14: the overall maximum length of the test day is 6 h (`test_day_max_minutes`), reading the
  candidate's speaking time (n.º 5) as inside the maximum durations.
* DL 206/2009 art. 12 n.º 4: the president votes only in case a) (with casting vote) or b) (tie). When he is
  not a relevant professor, his vote can never overturn a non-tied vogais majority (`president_only_breaks_ties`).
* DL 134/2012 anexo art. 14: n.º 3 counts members "designados", n.º 5 members "em efetividade de funções"; both
  are inputs. "Maioria de dois terços" is read as `3·yes ≥ 2·base`.

## Findings
None.

## Left out
DL 134/2009 art. 8 n.os 1-3 (principles, language); DL 216/2012 art. 8 n.os 4, 6, 7 (list of criteria, document
flows); DL 134/2012 anexo art. 8 n.os 1-2, art. 16 n.os 2, 4, 5 (appointment, rotation, plenary convening);
DL 257/2012 art. 4 n.os 1-2 (competence). Triaged: DL 134/2009 art. 11 (competence), DL 23/2012 art. 3
(organs), art. 10 (refers to the annexed map).
-/

namespace Law.Acts.Varios.P1897

open Law

/-! ## Working days -/

/-- Monday-Friday and not a holiday (holidays supplied by the caller). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !hol d

/-- Next working day strictly after `d` (searching at most `fuel` days). -/
def nextWorking (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | fuel + 1 =>
    let d' := d.addDays 1
    if isWorkingDay hol d' then d' else nextWorking hol d' fuel

/-- `k` working days after `d`. -/
def addWorkingDays (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | k + 1 => nextWorking hol (addWorkingDays hol d k) 400

def noHolidays : Date → Bool := fun _ => false

/-! ## DL 134/2009 — customer-service lines -/

/-- Source: DL 134/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Maximum waiting time once the call is answered (s). -/
def maxWaitSeconds : Nat := 60

/-- Source: DL 134/2009 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Maximum number of initial menu options. -/
def maxMenuOptions : Nat := 5

structure Menu where
  options : Nat
  hasContactOption : Bool
  hasCancelOption : Bool
  deriving Repr, DecidableEq

/-- Source: DL 134/2009 [corpo] art. 6 n.os 5-6 (vigor 1900-01-01). Menu compliance; the automatic-only exception
lifts only the contact-option duty (our reading); continued/periodic services need a cancellation option. -/
def menuCompliant (m : Menu) (automaticOnlyHours continuedService : Bool) : Bool :=
  decide (m.options ≤ maxMenuOptions) && (automaticOnlyHours || m.hasContactOption) &&
    (!continuedService || m.hasCancelOption)

/-- Source: DL 134/2009 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Alternative reading: the exception lifts the
whole sentence (cap and contact option). -/
def menuCompliantWide (m : Menu) (automaticOnlyHours continuedService : Bool) : Bool :=
  (automaticOnlyHours || (decide (m.options ≤ maxMenuOptions) && m.hasContactOption)) &&
    (!continuedService || m.hasCancelOption)

/-- Source: DL 134/2009 [corpo] art. 6 n.os 2-3 (vigor 1900-01-01). Waiting time, counted from answering or, with a
menu, from the choice of the contact option. -/
def waitingTime (answeredAt contactChosenAt : Nat) (hasMenu : Bool) (connectedAt : Nat) : Nat :=
  connectedAt - (if hasMenu then contactChosenAt else answeredAt)

/-- Source: DL 134/2009 [corpo] art. 6 n.os 2, 4 (vigor 1900-01-01). Within 60 s, or else a call-back option was
offered and the professional answered within 2 working days of the request. -/
def waitingRuleMet (hol : Date → Bool) (wait : Nat) (callbackOffered : Bool)
    (requestDate : Date) (responseDate : Option Date) : Bool :=
  decide (wait ≤ maxWaitSeconds) ||
    (callbackOffered && match responseDate with
      | some r => decide (r ≤ addWorkingDays hol requestDate 2)
      | none => false)

/-- Source: DL 134/2009 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Deadline for the durable-medium confirmation of a
cancellation: 3 working days. -/
def cancellationConfirmationDeadline (hol : Date → Bool) (request : Date) : Date :=
  addWorkingDays hol request 3

/-- Source: DL 134/2009 [corpo] art. 6 n.º 8 (vigor 1900-01-01). In the first 90 days counted from the provision
of the service the burden of proof lies on the professional. -/
def burdenOnProfessional (serviceStart d : Date) : Bool :=
  serviceStart.toDays ≤ d.toDays && d.toDays < serviceStart.toDays + 90

/-- Source: DL 134/2009 [corpo] art. 7 (vigor 1900-01-01). Outgoing call lawful: within rest periods and 9h-22h
in the consumer's time zone unless prior agreement; operator identifies itself; hangs up if asked. -/
def outgoingCallLawful (minuteOfDay : Nat) (respectsRestPeriods priorAgreement identified
    hungUpWhenAsked : Bool) : Bool :=
  (priorAgreement || (respectsRestPeriods && decide (9 * 60 ≤ minuteOfDay) && decide (minuteOfDay ≤ 22 * 60)))
    && identified && hungUpWhenAsked

/-- Source: DL 134/2009 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Answer immediately or within 3 working days of
the initial contact, unless a duly justified reason. -/
def answerInTime (hol : Date → Bool) (contact : Date) (answer : Option Date) (justified : Bool) : Bool :=
  justified || match answer with
    | some a => decide (a ≤ addWorkingDays hol contact 3)
    | none => false

/-- Source: DL 134/2009 [corpo] art. 8 n.os 5-6 (vigor 1900-01-01). Transfer within 60 s from the moment the
operator finds it necessary and tells the consumer; no hang-up before the end. -/
def transferCompliant (secondsToTransfer : Nat) (hungUpBeforeEnd : Bool) : Bool :=
  decide (secondsToTransfer ≤ 60) && !hungUpBeforeEnd

/-- Source: DL 134/2009 [corpo] art. 12 (vigor 1900-01-01). Entry into force 180 days after publication (DR of
2009-06-02). -/
def dl134_2009_inForce : Date := Date.addDays ⟨2009, 6, 2⟩ 180

theorem dl134_2009_inForce_date : dl134_2009_inForce = ⟨2009, 11, 29⟩ := by decide

/-- The two readings of art. 6 n.º 5 differ exactly on menus with more than 5 options in automatic-only hours. -/
theorem menu_readings_differ (m : Menu) (a c : Bool) :
    menuCompliant m a c ≠ menuCompliantWide m a c ↔
      (a = true ∧ maxMenuOptions < m.options ∧ (c = false ∨ m.hasCancelOption = true)) := by
  cases a <;> cases c <;> cases h1 : m.hasContactOption <;> cases h2 : m.hasCancelOption <;>
    simp [menuCompliant, menuCompliantWide, h1, h2, maxMenuOptions] <;> omega

/-- A compliant menu for a continued service in normal hours carries both the contact and the cancellation
option, so leaves at most 3 other initial options. -/
theorem continued_menu_has_both (m : Menu) (h : menuCompliant m false true = true) :
    m.hasContactOption = true ∧ m.hasCancelOption = true ∧ m.options ≤ 5 := by
  simp [menuCompliant, maxMenuOptions] at h
  exact ⟨h.1.2, h.2, h.1.1⟩

/-- The 9h-22h window is closed at both ends: 22:00 is allowed, 22:01 is not (absent agreement). -/
theorem call_window_edges :
    outgoingCallLawful (22 * 60) true false true true = true ∧
    outgoingCallLawful (22 * 60 + 1) true false true true = false ∧
    outgoingCallLawful (9 * 60 - 1) true false true true = false := by decide

/-! ## DL 206/2009 — título de especialista -/

/-- A spell of professional experience in the area. -/
structure Spell where
  years : Nat
  /-- years of this spell falling within the last 10 years -/
  yearsInLast10 : Nat
  afterDegree : Bool
  higherEdTeaching : Bool
  deriving Repr

/-- Source: DL 206/2009 [corpo] art. 7 n.º 2 (vigor 2021-04-17). Only post-degree experience outside
higher-education teaching counts. -/
def counts (s : Spell) : Bool := s.afterDegree && !s.higherEdTeaching

def countedYears (l : List Spell) : Nat := (l.filter counts).foldr (fun s a => s.years + a) 0
def countedLast10 (l : List Spell) : Nat := (l.filter counts).foldr (fun s a => min s.yearsInLast10 10 + a) 0

/-- Source: DL 206/2009 [corpo] art. 7 n.º 1 (vigor 2021-04-17). Admission: a degree, at least 10 years of counted
experience with at least 5 effective in the last 10, and a curriculum of proven quality (input). -/
def admissible (hasDegree : Bool) (l : List Spell) (qualityCurriculum : Bool) : Bool :=
  hasDegree && decide (10 ≤ countedYears l) && decide (5 ≤ countedLast10 l) && qualityCurriculum

/-- Teaching in higher education never helps: adding such a spell does not change admissibility. -/
theorem teaching_spell_irrelevant (d q : Bool) (l : List Spell) (s : Spell) (h : s.higherEdTeaching = true) :
    admissible d (s :: l) q = admissible d l q := by
  simp [admissible, countedYears, countedLast10, List.filter, counts, h]

/-- Source: DL 206/2009 [corpo] art. 11 (vigor 1900-01-01). Jury appointed within 30 working days of receipt of
the application; appointment notified within 5 working days. -/
def juryAppointmentDeadline (hol : Date → Bool) (received : Date) : Date := addWorkingDays hol received 30
def juryNotificationDeadline (hol : Date → Bool) (appointed : Date) : Date := addWorkingDays hol appointed 5

/-- Source: DL 206/2009 [corpo] art. 13 n.os 1-2, 4 (vigor 1900-01-01). Preliminary (eliminatory) appraisal within
15 working days of the appointment; final deliberation notified within 5 working days. -/
def preliminaryDeadline (hol : Date → Bool) (appointed : Date) : Date := addWorkingDays hol appointed 15
def admissionNoticeDeadline (hol : Date → Bool) (decided : Date) : Date := addWorkingDays hol decided 5
/-- Source: DL 206/2009 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Admission requires both the conditions and that
the work fits the area; non-admission triggers a prior hearing (n.º 3). -/
def preliminaryAdmits (conditionsMet workInArea : Bool) : Bool := conditionsMet && workInArea

/-- Source: DL 206/2009 [corpo] art. 14 (vigor 1900-01-01). Tests within 30 working days of admission; all on one
day with a 2 h interval; curriculum ≤ 120 min; presentation ≤ 60 min followed by discussion ≤ 60 min. -/
def testsDeadline (hol : Date → Bool) (admitted : Date) : Date := addWorkingDays hol admitted 30
def curriculumMaxMin : Nat := 120
def intervalMin : Nat := 120
def presentationMaxMin : Nat := 60
def workDiscussionMaxMin : Nat := 60

/-- Maximum span of the test day: 6 hours. -/
theorem test_day_max_minutes : curriculumMaxMin + intervalMin + presentationMaxMin + workDiscussionMaxMin = 360 := rfl

/-- Worst case in working days from receipt of the application to the tests (appointment 30, appraisal 15,
tests 30), when the admission decision is the appraisal itself: 75. -/
theorem max_working_days_to_tests (a p t : Nat) (ha : a ≤ 30) (hp : p ≤ 15) (ht : t ≤ 30) : a + p + t ≤ 75 := by
  omega

/-- Source: DL 206/2009 [corpo] art. 12 n.os 1-2 (vigor 2021-04-17). Quorum: at least 2/3 of the vogais present and
able to vote. -/
def juryQuorum (vogais presentVoting : Nat) : Bool := decide (2 * vogais ≤ 3 * presentVoting)

/-- Source: DL 206/2009 [corpo] art. 12 n.º 3 (vigor 2021-04-17). Only members present at all tests vote on the
final result. -/
def votesOnFinal (presentAtAllTests : Bool) : Bool := presentAtAllTests

/-- Source: DL 206/2009 [corpo] art. 12 n.os 1, 4 (vigor 2021-04-17). Outcome of a vogais vote (no abstentions:
each vogal votes yes or no). The president votes only if a relevant professor (with casting vote) or on a tie. -/
def juryApproves (yes no : Nat) (presidentRelevantProfessor presidentYes : Bool) : Bool :=
  if presidentRelevantProfessor then
    let y := yes + (if presidentYes then 1 else 0)
    let n := no + (if presidentYes then 0 else 1)
    if y = n then presidentYes else decide (n < y)
  else if yes = no then presidentYes else decide (no < yes)

/-- When the president is not a relevant professor he only breaks ties. -/
theorem president_only_breaks_ties (yes no : Nat) (h : yes ≠ no) (p q : Bool) :
    juryApproves yes no false p = juryApproves yes no false q := by
  simp [juryApproves, h]

/-- A relevant-professor president can tip a one-vote vogais majority into a tie that he then decides. -/
theorem relevant_president_tips : juryApproves 3 2 true false = false ∧ juryApproves 3 2 false false = true := by
  decide

/-! ## DL 216/2012 — policing of sports events -/

/-- Source: DL 216/2012 [corpo] art. 7 (vigor 1900-01-01). The federation keeps access to State co-financing
(art. 5) only if the calendar is given at least 30 days before the start of the season. -/
def keepsCofinancing (seasonStart submitted : Date) : Bool := submitted.toDays + 30 ≤ seasonStart.toDays

/-- Source: DL 216/2012 [corpo] art. 10 (vigor 1900-01-01). Transitional: for co-financing of street events from
2013-01-01, the calendar up to the end of the season had to be given by 2012-11-30. -/
def transitionalCalendarOk (submitted : Date) : Bool := decide (submitted ≤ ⟨2012, 11, 30⟩)

/-- Source: DL 216/2012 [corpo] art. 12 (vigor 1900-01-01). Entry into force 30 days after publication (DR of
2012-10-09). -/
def dl216_2012_inForce : Date := Date.addDays ⟨2012, 10, 9⟩ 30

theorem dl216_2012_inForce_date : dl216_2012_inForce = ⟨2012, 11, 8⟩ := by decide

/-- The transitional deadline falls 22 days after the act entered into force. -/
theorem transitional_after_inForce : dl216_2012_inForce.addDays 22 = ⟨2012, 11, 30⟩ := by decide +kernel

inductive Category | senior | junior | juvenileOrBelow
  deriving DecidableEq, Repr
inductive Risk | high | normal
  deriving DecidableEq, Repr

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DL 216/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Orientation band (min, max) of agents: senior
high risk ≈ 1/200, normal risk ≈ 1/500-1/600, never fewer than 3; junior 3-5; juvenile or below 2-3. -/
def guidelineBand : Category → Risk → Nat → Nat × Nat
  | .senior, .high, s => let k := max 3 (ceilDiv s 200); (k, k)
  | .senior, .normal, s => (max 3 (ceilDiv s 600), max 3 (ceilDiv s 500))
  | .junior, _, _ => (3, 5)
  | .juvenileOrBelow, _, _ => (2, 3)

theorem senior_floor (r : Risk) (s : Nat) : 3 ≤ (guidelineBand .senior r s).1 := by
  cases r <;> simp [guidelineBand] <;> omega

theorem junior_juvenile_overlap :
    (guidelineBand .junior .normal 0).1 = (guidelineBand .juvenileOrBelow .normal 0).2 := rfl

/-- A 30 000-spectator senior match: high risk 150 agents, normal risk 50-60. -/
theorem senior_30000 :
    guidelineBand .senior .high 30000 = (150, 150) ∧ guidelineBand .senior .normal 30000 = (50, 60) := by
  decide +kernel

inductive Decider | centralCommand | territorialCommand
  deriving DecidableEq, Repr

/-- Source: DL 216/2012 [corpo] art. 8 n.os 2-3 (vigor 1900-01-01). Who decides a reinforcement above n.º 1: the
territorial command if the requisition came less than 8 working days before the event or the promoter agrees;
otherwise the GNR Comando-Geral / PSP Direção Nacional on the territorial command's proposal. -/
def reinforcementDecider (workingDaysRequisitionBefore : Nat) (promoterAgrees : Bool) : Decider :=
  if workingDaysRequisitionBefore < 8 || promoterAgrees then .territorialCommand else .centralCommand

/-- Source: DL 216/2012 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Central decision on a working day at least 48 h
before the start; proposal sent at least 4 working days before. -/
def centralTimingOk (decisionOnWorkingDay : Bool) (hoursBeforeStart : Nat) (proposalWorkingDaysBefore : Nat) : Bool :=
  decisionOnWorkingDay && decide (48 ≤ hoursBeforeStart) && decide (4 ≤ proposalWorkingDaysBefore)

/-- Whenever the central command decides, the requisition came at least 8 working days early, leaving room for
the 4-working-day proposal lead time. -/
theorem central_has_lead_time (w : Nat) (p : Bool) (h : reinforcementDecider w p = .centralCommand) : 8 ≤ w := by
  unfold reinforcementDecider at h
  split at h
  · cases h
  · rename_i hc; simp at hc; omega

/-! ## DL 134/2012 anexo — CNC statute -/

/-- Source: DL 134/2012 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Term of 4 years, renewable once. -/
def presidentTermYears : Nat := 4
def maxPresidentTerms : Nat := 2

/-- Source: DL 134/2012 [anexo] art. 8 n.os 3, 1 (vigor 1900-01-01). A (re)appointment is possible only for a first or
second term. -/
def canBeAppointed (termsServed : Nat) : Bool := decide (termsServed < maxPresidentTerms)

theorem president_max_years : presidentTermYears * maxPresidentTerms = 8 := rfl

/-- Source: DL 134/2012 [anexo] art. 8 n.os 4-6 (vigor 1900-01-01). Removal before the end of the term only by RCM
on grounds of serious fault: serious/repeated breach of the statutes (a) or substantial unjustified breach of
the activity plan or budget (b). -/
def canBeRemoved (byRCM breachStatutes breachPlan : Bool) : Bool := byRCM && (breachStatutes || breachPlan)

inductive Cessation | extinctionOrMerger | permanentIncapacity | resignation | incompatibility | criminalConviction
  | removal | termEnd
  deriving DecidableEq, Repr

/-- Source: DL 134/2012 [anexo] art. 8 n.os 7-8 (vigor 1900-01-01). After removal the president stays until the new
holder takes office, unless the RCM says otherwise. -/
def staysUntilSuccessor (c : Cessation) (rcmProvidesOtherwise : Bool) : Bool :=
  c == .removal && !rcmProvidesOtherwise

/-- Source: DL 134/2012 [anexo] art. 11 (vigor 1900-01-01). Within 15 days of designation the president starts the
process; entities indicate members within at most 30 days; schools' application window at most 30 days. -/
def startDesignationBy (designated : Date) : Date := designated.addDays 15
def indicationWindowOk (days : Nat) : Bool := decide (days ≤ 30)
def schoolsWindowOk (days : Nat) : Bool := decide (days ≤ 30)

/-- Source: DL 134/2012 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Loss of mandate: no longer recognised by the
represented entity (a) or not meeting the participation requirements of the rules of procedure (b). -/
def losesMandate (notRecognised failsParticipation : Bool) : Bool := notRecognised || failsParticipation

/-- Source: DL 134/2012 [anexo] art. 12 n.os 2-3 (vigor 1900-01-01). Replacement asked within 30 days; if the entity
does not comply, the president informs the finance minister with a view to replacing the entity. -/
def escalateToMinister (requested : Date) (replacedOn : Option Date) (today : Date) : Bool :=
  match replacedOn with
  | some r => decide (requested.addDays 30 < r)
  | none => decide (requested.addDays 30 < today)

/-- Source: DL 134/2012 [anexo] art. 14 n.os 3-4 (vigor 1900-01-01). Quorum of the general council: 2/3 of the
designated members; after half an hour, a simple majority. -/
def councilQuorum (designated present : Nat) (halfHourPassed : Bool) : Bool :=
  decide (2 * designated ≤ 3 * present) || (halfHourPassed && decide (designated < 2 * present))

/-- Source: DL 134/2012 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Deliberations: 2/3 of present, provided a simple
majority of members in office is present. -/
def councilPasses (inOffice present yes : Nat) : Bool :=
  decide (2 * present ≤ 3 * yes) && decide (inOffice < 2 * present)

/-- Source: DL 134/2012 [anexo] art. 14 n.º 6 (vigor 1900-01-01). For the art. 13 al. c) deliberation: majority of
members in office, by secret ballot. -/
def councilPassesC (inOffice yes : Nat) : Bool := decide (inOffice < 2 * yes)

/-- Source: DL 134/2012 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Extraordinary meeting on the president's initiative
or at the request of at least 2/3 of the members; ordinary meetings in April and October. -/
def extraordinaryMeeting (members requesting : Nat) (presidentInitiative : Bool) : Bool :=
  presidentInitiative || decide (2 * members ≤ 3 * requesting)
def ordinaryMonths : List Nat := [4, 10]

/-- With members designated = in office, a quorate meeting (even the half-hour one) always meets the presence
proviso of n.º 5. -/
theorem quorum_implies_proviso (n p : Nat) (h0 : 0 < n) (h : councilQuorum n p true = true) : n < 2 * p := by
  simp [councilQuorum] at h; omega

/-- Source: DL 134/2012 [anexo] art. 16 n.º 1 (vigor 2019-06-29). Committee sizes: CNCE 9 members (i-ix), CNCP 9
members (8 items i-viii, item ii being the two DGO representatives). -/
def cnceSize : Nat := 9
def cncpSize : Nat := 1 + 2 + 1 + 1 + 1 + 1 + 1 + 1

/-- Source: DL 134/2012 [anexo] art. 16 n.º 3 (vigor 2019-06-29). Co-opting outside personalities: 2/3 of the
committee's members, then approval by the president. -/
def coopts (size yes : Nat) (presidentApproves : Bool) : Bool := decide (2 * size ≤ 3 * yes) && presidentApproves

/-- Source: DL 134/2012 [anexo] art. 19 n.os 1-3 (vigor 1900-01-01). Committees meet weekly; quorum 2/3 of members;
replaced after 4 consecutive unjustified absences. -/
def committeeQuorum (size present : Nat) : Bool := decide (2 * size ≤ 3 * present)
def mustBeReplaced (consecutiveUnjustifiedAbsences : Nat) : Bool := decide (4 ≤ consecutiveUnjustifiedAbsences)

/-- Both committees have 9 members (CNCP lists 8 items but item ii is two persons), so both need 6 for quorum. -/
theorem six_for_both :
    cncpSize = 9 ∧
    (∀ p, committeeQuorum cnceSize p = decide (6 ≤ p)) ∧ (∀ p, committeeQuorum cncpSize p = decide (6 ≤ p)) := by
  refine ⟨by decide, fun p => ?_, fun p => ?_⟩ <;>
    simp [committeeQuorum, cnceSize, cncpSize] <;> omega

/-! ## DL 257/2012 — textile products -/

/-- Source: DL 257/2012 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Testing and sample costs fall on the trader when
the declared composition is not within the Regulation's indications and tolerances (on top of the fine). -/
def traderBearsTestCosts (compositionConforms : Bool) : Bool := !compositionConforms

/-- Source: DL 257/2012 [corpo] art. 9 (vigor 1900-01-01). Products placed on the market before 2012-05-08 may
still be made available up to 2014-11-09. -/
def transitionalAvailability (placedOn d : Date) : Bool :=
  decide (placedOn < ⟨2012, 5, 8⟩) && decide (d ≤ ⟨2014, 11, 9⟩)

/-- The transitional period has lapsed at the DB snapshot. -/
theorem textile_transition_spent (p : Date) : transitionalAvailability p snapshot = false := by
  have : ¬ (snapshot ≤ (⟨2014, 11, 9⟩ : Date)) := by decide
  simp [transitionalAvailability, this]

/-- Sanity check of working-day arithmetic: 3 working days after Friday 2026-12-11 is Wednesday 2026-12-16. -/
example : addWorkingDays noHolidays ⟨2026, 12, 11⟩ 3 = ⟨2026, 12, 16⟩ := by decide +kernel

end Law.Acts.Varios.P1897
