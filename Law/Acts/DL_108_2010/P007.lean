import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Decreto-Lei n.º 108/2010 (marine strategy framework, Directive 2008/56/CE), batch 007

## Articles formalized
* Art. 4-A (follow-up meetings): report lifecycle (approval by all participants, ministerial homologation, public
  discussion of at least 30 days, optional new version after discussion).
* Art. 6 n.os 6-7: mandatory consultees of the strategies; duty to adopt a joint action plan when the state of the sea
  is critical in a region shared with other Member States, unless it impedes good status elsewhere.
* Art. 7: the calendar of the action plan (15 July 2012, 15 July 2014, "até 2015", "até 2016").
* Art. 12 n.os 3, 6, 8: admissibility of restrictive new measures, mandatory content of the programme of measures,
  execution within one year of its elaboration.
* Art. 15: six-yearly re-examination of five elements of the strategies.
* Art. 16 n.os 2-4: elements whose summaries must be published (art. 15 elements plus 4-A reports), the 2013 deadline
  for area information, publication on the DGRM website.
* Art. 17: notification periods to the Commission, the EEA, OSPAR and Member States.

## Modelling choices and readings
* Month/year periods are counted with `Law.Civil.GeralObrigacoes.addMonths`/`addYears` (day clamped to the month's
  length). Day periods use `Date.toDays`.
* "Até <ano>" (art. 7 n.º 4, art. 16 n.º 3) is read as "by 31 December of that year" (`endOfYear`).
* Art. 12 n.º 8 "asseguram a execução ... no prazo de um ano a contar da data da sua elaboração" is read as: execution
  is under way within one year of elaboration (same verb family as art. 7 n.º 4 b) "iniciar a execução").
* Judgment facts (state "crítico", "proporcionalidade", "economicamente eficazes", "tecnicamente viáveis") are Bool
  inputs.

## Notes (not findings)
* Art. 7 vs art. 12 n.º 8: when the programme is elaborated during 2015 the art. 12 deadline never falls after the
  art. 7 n.º 4 b) deadline (`art12_deadline_within_art7_if_elaborated_2015`); an earlier elaboration makes art. 12
  strictly earlier (`art12_stricter_if_elaborated_early`). The two rules are compatible: art. 12 is the binding one.
* Art. 15 and art. 16 n.º 2 a)-e) list the same five elements; every reviewed element is also published
  (`reviewed_elements_published`).
* The calendar dates of art. 7 and the 2013 date of art. 16 n.º 3 are spent (snapshot 2026-12-09), but art. 17 n.º 9
  still refers to a revision of the art. 7 calendar; they are kept as rules.
* Art. 1 (object) is triaged.

## Findings
None.
-/

namespace Law.Acts.DL_108_2010.P007
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-- 31 December of year `y` (reading of "até <ano>"). -/
def endOfYear (y : Nat) : Date := ⟨y, 12, 31⟩

/-! ## Art. 4-A — follow-up meeting reports -/

/-- Source: DL 108/2010 [decreto] art. 4-A n.º 5 (vigor 1900-01-01). Public discussion of the report lasts
"por um período não inferior a 30 dias". -/
def minPublicDiscussionDays : Nat := 30

/-- State of a follow-up meeting report. -/
structure Report where
  drafted : Bool               -- n.º 4: DGRM drafted it after the meeting
  approvedByAllParticipants : Bool
  homologated : Bool           -- by the member of Government for the sea
  deriving DecidableEq, Repr

/-- Source: DL 108/2010 [decreto] art. 4-A n.os 4-5 (vigor 1900-01-01). The report may be put to public
discussion only once drafted by DGRM, approved by the participating entities and homologated. -/
def mayOpenPublicDiscussion (r : Report) : Bool :=
  r.drafted && r.approvedByAllParticipants && r.homologated

/-- Source: DL 108/2010 [decreto] art. 4-A n.º 5 (vigor 1900-01-01). The discussion period from `opens` to
`closes` (inclusive of elapsed days) satisfies the 30-day minimum. -/
def publicDiscussionLongEnough (opens closes : Date) : Bool :=
  opens.toDays + minPublicDiscussionDays ≤ closes.toDays

/-- Source: DL 108/2010 [decreto] art. 4-A n.º 6 (vigor 1900-01-01). A new version resulting from the discussion
is valid once the discussion took place, it is approved at a follow-up meeting and homologated. -/
def newVersionValid (discussionHeld approvedAtMeeting homologated : Bool) : Bool :=
  discussionHeld && approvedAtMeeting && homologated

/-- Source: DL 108/2010 [decreto] art. 4-A n.º 2 (vigor 1900-01-01). Participants: the entities of art. 4
n.os 2-3 and any other entity DGRM considers relevant. -/
def mayParticipate (art4n2or3Entity dgrmConsidersRelevant : Bool) : Bool :=
  art4n2or3Entity || dgrmConsidersRelevant

/-- Without homologation no report reaches public discussion. -/
theorem no_discussion_without_homologation (r : Report) (h : r.homologated = false) :
    mayOpenPublicDiscussion r = false := by
  simp [mayOpenPublicDiscussion, h]

/-! ## Art. 6 — consultation and joint action plans -/

/-- Source: DL 108/2010 [decreto] art. 6 n.º 6 (vigor 1900-01-01). The strategies must be preceded by
consultation of Turismo de Portugal, IMT and the port administrations with jurisdiction in the subdivision. -/
def consultationComplete (turismoDePortugal imt portAdministrations : Bool) : Bool :=
  turismoDePortugal && imt && portAdministrations

/-- Source: DL 108/2010 [decreto] art. 6 n.º 7 (vigor 1900-01-01). A joint action plan (anticipated programme
of measures, possibly stricter protection) is due when the state of the sea is critical and requires urgent action
in a region shared with other Member States, provided it does not impede good status in another region. -/
def jointActionPlanRequired (criticalUrgent sharedWithOtherMS impedesGoodStatusElsewhere : Bool) : Bool :=
  criticalUrgent && sharedWithOtherMS && !impedesGoodStatusElsewhere

/-- Source: DL 108/2010 [decreto] art. 17 n.º 9 (vigor 2013-10-12). Whenever the art. 6 n.º 7 situation
occurs, DGRM also informs the Commission of the revision of the art. 7 calendar and invites its support. -/
def mustInformCommissionOfCalendarRevision (criticalUrgent sharedWithOtherMS impedesGoodStatusElsewhere : Bool) :
    Bool :=
  jointActionPlanRequired criticalUrgent sharedWithOtherMS impedesGoodStatusElsewhere

/-- A purely national critical situation never triggers the joint plan. -/
theorem no_joint_plan_unshared (c i : Bool) : jointActionPlanRequired c false i = false := by
  cases c <;> rfl

/-! ## Art. 7 — calendar of the action plan -/

/-- Source: DL 108/2010 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Preparation phase (initial assessment,
good-status definition, environmental targets) completed by 15 July 2012. -/
def preparationDeadline : Date := ⟨2012, 7, 15⟩

/-- Source: DL 108/2010 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Monitoring programme established and
applied by 15 July 2014, "salvo disposição em contrário na legislação aplicável". -/
def monitoringDeadline : Date := ⟨2014, 7, 15⟩

/-- Source: DL 108/2010 [decreto] art. 7 n.º 4 a) (vigor 1900-01-01). Programme of measures elaborated
"até 2015". -/
def programmeDeadline : Date := endOfYear 2015

/-- Source: DL 108/2010 [decreto] art. 7 n.º 4 b) (vigor 1900-01-01). Execution of the programme started
"até 2016". -/
def executionStartDeadline : Date := endOfYear 2016

/-- Dates on which each step of the action plan was completed (`none` = not yet). -/
structure Progress where
  preparationDone : Option Date
  monitoringDone : Option Date
  programmeDone : Option Date
  executionStarted : Option Date
  deriving Repr

def doneBy (x : Option Date) (dl : Date) : Bool :=
  match x with
  | some d => decide (d ≤ dl)
  | none => false

/-- Source: DL 108/2010 [decreto] art. 7 n.os 2-4 (vigor 1900-01-01). Every step met its calendar date;
`otherLawOnMonitoring` is the "salvo disposição em contrário" exception of n.º 3, which displaces the 2014 date. -/
def calendarMet (p : Progress) (otherLawOnMonitoring : Bool) : Bool :=
  doneBy p.preparationDone preparationDeadline &&
  (otherLawOnMonitoring || doneBy p.monitoringDone monitoringDeadline) &&
  doneBy p.programmeDone programmeDeadline &&
  doneBy p.executionStarted executionStartDeadline

/-- The four calendar dates are strictly increasing. -/
theorem calendar_ordered :
    preparationDeadline < monitoringDeadline ∧ monitoringDeadline < programmeDeadline ∧
    programmeDeadline < executionStartDeadline := by decide

/-! ## Art. 12 — programmes of measures -/

/-- Source: DL 108/2010 [decreto] art. 12 n.º 3 (vigor 2012-08-28). A new measure restricting human activity
is admissible only if proportionate, economically effective and technically viable, with impact assessment and
cost-benefit analysis carried out. Non-restrictive measures are not subject to this test. -/
def newMeasureAdmissible (restrictsActivity proportional economicallyEffective technicallyViable
    impactAssessed costBenefitDone : Bool) : Bool :=
  !restrictsActivity ||
    (proportional && economicallyEffective && technicallyViable && impactAssessed && costBenefitDone)

/-- Source: DL 108/2010 [decreto] art. 12 n.º 6 (vigor 2012-08-28). The programme must include spatial
protection measures (Natura 2000 ZEC/ZPE) and protected areas. -/
def programmeContentComplete (spatialProtection protectedAreas : Bool) : Bool :=
  spatialProtection && protectedAreas

/-- Source: DL 108/2010 [decreto] art. 12 n.º 8 (vigor 2012-08-28). Execution of the programme must be ensured
within one year of its elaboration. -/
def executionDeadline (elaborated : Date) : Date := addYears elaborated 1

def executionTimely (elaborated executed : Date) : Bool :=
  decide (executed ≤ executionDeadline elaborated)

/-- If the programme is elaborated during 2015 (as art. 7 n.º 4 a) allows), the art. 12 n.º 8 deadline never
falls after the art. 7 n.º 4 b) date. -/
theorem art12_deadline_within_art7_if_elaborated_2015 (e : Date) (hy : e.y = 2015) (hm1 : 1 ≤ e.m)
    (hm : e.m ≤ 12) : executionDeadline e ≤ executionStartDeadline := by
  have hmin := Nat.min_le_right e.d
    (daysInMonth ((Law.Civil.GeralObrigacoes.monthIndex e + 12 * 1) / 12)
      ((Law.Civil.GeralObrigacoes.monthIndex e + 12 * 1) % 12 + 1))
  have hdim := Law.Civil.GeralObrigacoes.dim_le
      ((Law.Civil.GeralObrigacoes.monthIndex e + 12 * 1) / 12)
      ((Law.Civil.GeralObrigacoes.monthIndex e + 12 * 1) % 12 + 1)
  show Date.key (addMonths e (12 * 1)) ≤ Date.key ⟨2016, 12, 31⟩
  rw [Law.Civil.GeralObrigacoes.addMonths_eq]
  simp only [Date.key, Law.Civil.GeralObrigacoes.monthIndex, hy] at *
  omega

/-- An earlier elaboration makes art. 12 n.º 8 strictly earlier than art. 7 n.º 4 b). -/
theorem art12_stricter_if_elaborated_early :
    executionDeadline ⟨2014, 3, 1⟩ < executionStartDeadline := by decide

/-! ## Art. 15 — six-yearly re-examination; Art. 16 — publication -/

/-- Elements of a marine strategy named in arts. 15 and 16. -/
inductive Element
  | initialAssessment      -- art. 8
  | goodStatusDefinition   -- art. 9
  | environmentalTargets   -- art. 10
  | monitoringProgrammes   -- art. 11
  | programmesOfMeasures   -- art. 12
  | followUpReports        -- art. 4-A
  deriving DecidableEq, Repr

def Element.all : List Element :=
  [.initialAssessment, .goodStatusDefinition, .environmentalTargets, .monitoringProgrammes,
   .programmesOfMeasures, .followUpReports]

/-- Source: DL 108/2010 [decreto] art. 15 (vigor 1900-01-01). Elements re-examined "de seis em seis anos":
a) to e). -/
def reexamined : Element → Bool
  | .followUpReports => false
  | _ => true

/-- Source: DL 108/2010 [decreto] art. 15 (vigor 1900-01-01). Re-examination interval in years. -/
def reviewIntervalYears : Nat := 6

/-- Source: DL 108/2010 [decreto] art. 15 (vigor 1900-01-01). The next re-examination of an element is due
six years after the previous one. -/
def nextReviewDue (previous : Date) : Date := addYears previous reviewIntervalYears

def reviewTimely (previous next : Date) : Bool := decide (next ≤ nextReviewDue previous)

/-- Source: DL 108/2010 [decreto] art. 16 n.º 2 (vigor 2015-08-05). Elements whose summaries (and those of
their updates) are published: a) to e) plus f) the follow-up meeting reports of art. 4-A. -/
def published : Element → Bool
  | _ => true

/-- Source: DL 108/2010 [decreto] art. 16 n.º 3 (vigor 2015-08-05). Information on the art. 12 n.º 6 areas
and on areas affected by EU/international management is made available "até 2013". -/
def areaInformationDeadline : Date := endOfYear 2013

/-- Source: DL 108/2010 [decreto] art. 16 n.os 3-4 (vigor 2015-08-05). Compliance: area information released
by the deadline on the DGRM website. -/
def areaInformationCompliant (releasedOn : Option Date) (onDgrmWebsite : Bool) : Bool :=
  doneBy releasedOn areaInformationDeadline && onDgrmWebsite

/-- Every element re-examined under art. 15 is among those published under art. 16 n.º 2; only the
follow-up reports are published without six-yearly re-examination. -/
theorem reviewed_elements_published :
    (∀ e ∈ Element.all, reexamined e = true → published e = true) ∧
    (Element.all.filter (fun e => published e && !reexamined e)) = [.followUpReports] := by decide

/-! ## Art. 17 — international notification periods -/

/-- Notification duties of DGRM and their trigger. -/
inductive Notification
  | authorityChange          -- n.º 1 b): from the date the change takes effect
  | assessmentAndGES         -- n.º 1 d): from conclusion of the good-status definition
  | targetsAndMonitoring     -- n.º 1 e): from their establishment
  | eeaDataDE                -- n.º 2: to the EEA, from data availability
  | programmesOfMeasures     -- n.º 3: to the Commission and Member States, from elaboration
  | interimReport            -- n.º 4: from publication of each programme or update
  | strategyUpdates          -- n.º 6: to Commission, OSPAR, Member States, from publication
  deriving DecidableEq, Repr

/-- Source: DL 108/2010 [decreto] art. 17 n.os 1 b) d) e), 2, 3, 4, 6 (vigor 2013-10-12). Maximum period in
months, counted from the trigger named on each constructor. -/
def notificationMonths : Notification → Nat
  | .authorityChange => 6
  | .assessmentAndGES => 3
  | .targetsAndMonitoring => 3
  | .eeaDataDE => 6
  | .programmesOfMeasures => 3
  | .interimReport => 36
  | .strategyUpdates => 3

/-- Source: DL 108/2010 [decreto] art. 17 n.os 1-6 (vigor 2013-10-12). Last day for the notification. -/
def notificationDeadline (n : Notification) (trigger : Date) : Date :=
  addMonths trigger (notificationMonths n)

def notificationTimely (n : Notification) (trigger sent : Date) : Bool :=
  decide (sent ≤ notificationDeadline n trigger)

/-- Combining art. 7 n.º 2 and art. 17 n.º 1 d): a good-status definition concluded on the last day allowed
must be notified by 15 October 2012. -/
theorem latest_assessment_notification :
    notificationDeadline .assessmentAndGES preparationDeadline = ⟨2012, 10, 15⟩ := by decide

/-- Combining art. 7 n.º 4 a) and art. 17 n.º 3: a programme elaborated on the last day of 2015 must be
notified by 31 March 2016, before execution must start under art. 7 n.º 4 b). -/
theorem programme_notified_before_execution_deadline :
    notificationDeadline .programmesOfMeasures programmeDeadline = ⟨2016, 3, 31⟩ ∧
    notificationDeadline .programmesOfMeasures programmeDeadline < executionStartDeadline := by decide

/-- The interim report (art. 17 n.º 4, three years) falls within the six-year review cycle (art. 15). -/
theorem interim_report_before_next_review (p : Date) :
    notificationDeadline .interimReport p < nextReviewDue p := by
  have h1 := Nat.min_le_right p.d
    (daysInMonth ((Law.Civil.GeralObrigacoes.monthIndex p + 36) / 12)
      ((Law.Civil.GeralObrigacoes.monthIndex p + 36) % 12 + 1))
  have h2 := Law.Civil.GeralObrigacoes.dim_le
      ((Law.Civil.GeralObrigacoes.monthIndex p + 36) / 12)
      ((Law.Civil.GeralObrigacoes.monthIndex p + 36) % 12 + 1)
  show Date.key (addMonths p 36) < Date.key (addMonths p (12 * 6))
  rw [Law.Civil.GeralObrigacoes.addMonths_eq, Law.Civil.GeralObrigacoes.addMonths_eq]
  simp only [Date.key, Law.Civil.GeralObrigacoes.monthIndex] at *
  omega

end Law.Acts.DL_108_2010.P007
