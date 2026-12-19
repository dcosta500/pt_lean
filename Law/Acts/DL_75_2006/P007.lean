import Law.Common

/-!
# DL 75/2006, batch 007: safety of road tunnels — scope, reporting, transitional regime, inspections

## Articles formalized
* art. 2 (scope): every tunnel of the trans-European road network (TERN) in national territory, and every tunnel of
  the national road network longer than 500 m, in service, under construction or at design stage.
* art. 9 n.ºs 1–3: occurrence report for important incidents/accidents, transmitted within 22 days; investigation
  report forwarded within 22 days of its receipt.
* art. 14 n.º 2: changes to the notified data of the administrative authority notified to the Commission within 72 days.
* arts. 15–17 (transitional regime): classification of a tunnel by the 20 April 2006 cut-off (design not approved /
  approved but not open / open), the art. 16 and 17 compliance-assessment consequences and Annex III routes, and the
  art. 17 deadlines (assessment by 20 October 2006, report to the Commission by 20 April 2007).
* art. 18: renovation completed by 20 April 2014 (TERN) or 31 December 2020 (national network outside the TERN).
* art. 19 n.ºs 2, 3, 4, 8: maximum interval between consecutive inspections (6 years TERN, 8 years otherwise), the
  notification on non-compliance, and new operating authorisation after substantial modifications.
* art. 21 n.ºs 1–4: derogation for innovative techniques, tacit Commission acceptance after three months, veto by a
  negative decision.
* art. 22: biennial compilation of reports, sent to the Commission by 29 September of the following year.
* art. 23: one-year deadline for the gradual-application plan; biennial progress information until the end of the
  art. 18 period.

## Modelling choices and readings
* Dates use `Law.Date`; a deadline is met when the act's date is `≤` the deadline (key order).
  "N anos"/"N meses" are added on the calendar (`addYears`/`addMonths` keep the day; comparison is by key, so an
  impossible date such as 29 February of a common year still orders correctly).
* Art. 2: the 500 m threshold applies only to the national network ("com extensão superior a 500 m"); TERN tunnels
  are covered whatever their length. Exactly 500 m is outside (`scope_500m_excluded`).
* Art. 9 n.º 2 states no start for the 22 days; the start is an input (`reportStart`), e.g. the date the report is
  prepared. n.º 3 runs from receipt of the investigation report.
* Arts. 15–17: "até 20 de Abril de 2006" is read inclusively. The three articles partition the tunnels by
  (design approved by the cut-off, opened by the cut-off) (`transitional_partition`), given that a tunnel cannot open
  without an approved design (input assumption; otherwise art. 17 governs an open tunnel regardless of approval).
* Art. 19: "período … não pode ser superior a seis/oito anos" = next inspection date ≤ previous + 6/8 years.
* Art. 21: the Commission's response is an input. Tacit acceptance applies when no objection is formulated within
  three months of the prior request (n.º 3); a negative decision blocks the grant (n.º 4).
* Judgment facts (non-compliance found, protection level "igual ou superior", "modificações substanciais",
  "devidamente fundamentado") are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 9: n.º 2 sends the report to the "serviços de segurança", n.º 3 to the "serviços de emergência"; harmless
  wording difference. n.º 2 lacks a dies a quo (see above).
* Art. 21 n.ºs 3/4: a negative Commission decision that arrives after the three months could conflict with the tacit
  acceptance of n.º 3; read literally, n.º 4 has no time limit. The two readings differ exactly in that case
  (`art21_late_negative_readings_differ`). Kept as a note: n.º 4 is naturally read as the decision within the period.
* Art. 23 n.º 2 refers to "o prazo previsto no artigo 18.º"; since art. 18 n.º 2 was added (vigor 2014-05-14) there
  are two periods; read per tunnel network, the reporting continues until 31 December 2020 for national non-TERN
  tunnels (`art23_reporting_end`).
* Art. 17 n.ºs 1 and 5 and art. 18 n.º 1 deadlines are long past (2006, 2007, 2014); formalized as dated rules.
* Left out: art. 14 n.º 1 (one-off notification, no date), art. 17 n.º 6 and art. 21 n.º 5 (Commission powers),
  art. 19 n.ºs 1, 5–7 (duties and cost-benefit content with no decidable condition), the entry-into-force date used
  by art. 23 n.º 1 (an input: it is not stated in these articles).
-/

namespace Law.Acts.DL_75_2006.P007

open Law

/-- Calendar `k` years after `t`, same month and day (compared by key). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Calendar `k` months after `t`, same day (compared by key). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-! ## Art. 2 — scope -/

inductive Phase | inService | underConstruction | design | other
  deriving DecidableEq, Repr

structure Tunnel where
  inTERN : Bool          -- part of the trans-European road network in national territory
  inNationalNet : Bool   -- part of the national road network
  lengthM : Nat          -- length in metres
  phase : Phase
  deriving Repr

/-- Source: DL 75/2006 [decreto] art. 2 (vigor 1900-01-01). Scope: all TERN tunnels, and national-network tunnels
longer than 500 m, in service, under construction or at design stage. -/
def inScope (t : Tunnel) : Bool :=
  t.phase != .other && (t.inTERN || (t.inNationalNet && decide (t.lengthM > 500)))

theorem scope_500m_excluded (p : Phase) :
    inScope ⟨false, true, 500, p⟩ = false := by cases p <;> rfl

theorem scope_TERN_any_length (n : Nat) (p : Phase) (h : p ≠ .other) (nat : Bool) :
    inScope ⟨true, nat, n, p⟩ = true := by cases p <;> simp_all [inScope]

/-- Scope is monotone in length. -/
theorem scope_monotone_length (t : Tunnel) (n : Nat) (h : t.lengthM ≤ n) (hs : inScope t = true) :
    inScope { t with lengthM := n } = true := by
  unfold inScope at *
  cases ht : t.inTERN <;> cases hn : t.inNationalNet <;> simp_all <;> omega

/-! ## Art. 9 — incident / accident reports -/

/-- Source: DL 75/2006 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Maximum period (days) to transmit the
occurrence report to the safety officer, the administrative authority and the safety services. -/
def occurrenceReportDays : Nat := 22

/-- Source: DL 75/2006 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Maximum period (days) after receipt to forward
an investigation report. -/
def investigationReportDays : Nat := 22

/-- Source: DL 75/2006 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Every important incident or accident requires an
occurrence report by the tunnel manager. -/
def reportRequired (important : Bool) : Bool := important

/-- Source: DL 75/2006 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Occurrence report transmitted in time; the start
of the period is not stated in the text and is an input. -/
def occurrenceReportOnTime (reportStart sent : Date) : Bool :=
  decide (sent ≤ reportStart.addDays occurrenceReportDays)

/-- Source: DL 75/2006 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Investigation report forwarded within 22 days of
its receipt by the tunnel manager. -/
def investigationReportOnTime (received sent : Date) : Bool :=
  decide (sent ≤ received.addDays investigationReportDays)

/-! ## Art. 14 — notification of the Commission -/

/-- Source: DL 75/2006 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A change to the notified name/address of the
administrative authority is notified to the Commission within 72 days. -/
def changeNotificationOnTime (changed notified : Date) : Bool :=
  decide (notified ≤ changed.addDays 72)

/-! ## Arts. 15–17 — transitional regime -/

/-- Source: DL 75/2006 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The 20 April 2006 cut-off used by arts. 15–17. -/
def cutoff : Date := ⟨2006, 4, 20⟩

inductive TransitionalClass
  | noApprovedDesign      -- art. 15
  | approvedNotOpen       -- art. 16
  | openToTraffic         -- art. 17
  deriving DecidableEq, Repr

/-- Source: DL 75/2006 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 16 n.º 1
(vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Classification by whether the
design was approved and the tunnel opened to public traffic by 20 April 2006 (`none` = not yet). -/
def classify (approved opened : Option Date) : TransitionalClass :=
  match opened with
  | some o => if o ≤ cutoff then .openToTraffic
      else match approved with
        | some a => if a ≤ cutoff then .approvedNotOpen else .noApprovedDesign
        | none => .noApprovedDesign
  | none => match approved with
      | some a => if a ≤ cutoff then .approvedNotOpen else .noApprovedDesign
      | none => .noApprovedDesign

/-- Opened by the cut-off (art. 17 n.º 1). -/
def openedBy (opened : Option Date) : Bool :=
  match opened with | some o => decide (o ≤ cutoff) | none => false

/-- Design approved by the cut-off (arts. 15 n.º 1, 16 n.º 1). -/
def approvedBy (approved : Option Date) : Bool :=
  match approved with | some a => decide (a ≤ cutoff) | none => false

/-- The three transitional articles are exhaustive and disjoint: art. 15 ⇔ design not approved by the cut-off
(and not open), art. 16 ⇔ approved and not open, art. 17 ⇔ open. -/
theorem transitional_partition (a o : Option Date) :
    (classify a o = .openToTraffic ↔ openedBy o = true) ∧
    (classify a o = .approvedNotOpen ↔ (approvedBy a = true ∧ openedBy o = false)) ∧
    (classify a o = .noApprovedDesign ↔ (approvedBy a = false ∧ openedBy o = false)) := by
  cases a with
  | none => cases o with
    | none => simp [classify, openedBy, approvedBy]
    | some o => by_cases h : o ≤ cutoff <;> simp [classify, openedBy, approvedBy, h]
  | some a => cases o with
    | none => by_cases h : a ≤ cutoff <;> simp [classify, openedBy, approvedBy, h]
    | some o =>
      by_cases h1 : o ≤ cutoff <;> by_cases h2 : a ≤ cutoff <;>
        simp [classify, openedBy, approvedBy, h1, h2]

/-- Source: DL 75/2006 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 16 n.º 4
(vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Whether entry into service
follows the Annex III procedure: always for art. 15 tunnels; for art. 16 tunnels when the authority found
non-compliance (n.º 2); for art. 17 tunnels when the corrective measures include substantial modifications. -/
def annexIIIRequired (c : TransitionalClass) (nonCompliant substantialMods : Bool) : Bool :=
  match c with
  | .noApprovedDesign => true
  | .approvedNotOpen => nonCompliant
  | .openToTraffic => substantialMods

/-- Source: DL 75/2006 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 16 n.º 3
(vigor 1900-01-01). On a finding of non-compliance the authority notifies the tunnel manager and informs the safety
officer: returns (notify manager, inform safety officer). -/
def art16Notifications (nonCompliant : Bool) : Bool × Bool := (nonCompliant, nonCompliant)

/-- Source: DL 75/2006 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Deadline for the compliance assessment of
tunnels open by the cut-off. -/
def art17AssessmentDeadline : Date := ⟨2006, 10, 20⟩

/-- Source: DL 75/2006 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Deadline for the report to the European
Commission. -/
def art17ReportDeadline : Date := ⟨2007, 4, 20⟩

/-- Source: DL 75/2006 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Corrective measures proposed under n.º 2 take
effect only when approved by the administrative authority. -/
def art17MeasuresEffective (proposed approved : Bool) : Bool := proposed && approved

theorem art17_deadlines_ordered :
    cutoff < art17AssessmentDeadline ∧ art17AssessmentDeadline < art17ReportDeadline := by decide

/-! ## Art. 18 — renovation of tunnels in service -/

/-- Source: DL 75/2006 [decreto] art. 18 n.º 1 (vigor 2014-05-14). Source: DL 75/2006 [decreto] art. 18 n.º 2
(vigor 2014-05-14). Renovation completion deadline: 20 April 2014 in general (TERN), 31 December 2020 for national
network tunnels outside the TERN. -/
def renovationDeadline (inTERN : Bool) : Date :=
  if inTERN then ⟨2014, 4, 20⟩ else ⟨2020, 12, 31⟩

/-- Source: DL 75/2006 [decreto] art. 18 n.º 1 (vigor 2014-05-14). Renovation planned to complete in time. -/
def renovationOnTime (inTERN : Bool) (plannedCompletion : Date) : Bool :=
  decide (plannedCompletion ≤ renovationDeadline inTERN)

/-- The non-TERN deadline is later: a TERN-compliant plan is compliant for any tunnel. -/
theorem renovation_TERN_stricter (d : Date) (h : renovationOnTime true d = true) :
    renovationOnTime false d = true := by
  simp [renovationOnTime, renovationDeadline] at *
  show d.key ≤ _
  have : d.key ≤ (Date.key ⟨2014, 4, 20⟩) := h
  simp [Date.key] at *; omega

/-! ## Art. 19 — periodic inspections -/

/-- Source: DL 75/2006 [decreto] art. 19 n.º 2 (vigor 2014-05-14). Source: DL 75/2006 [decreto] art. 19 n.º 3
(vigor 2014-05-14). Maximum years between two consecutive inspections: 6 for TERN tunnels, 8 for the other national
network tunnels. -/
def maxInspectionYears (inTERN : Bool) : Nat := if inTERN then 6 else 8

/-- Source: DL 75/2006 [decreto] art. 19 n.º 2 (vigor 2014-05-14). Two consecutive inspections respect the maximum
interval. -/
def inspectionIntervalOk (inTERN : Bool) (prev next : Date) : Bool :=
  decide (next ≤ addYears prev (maxInspectionYears inTERN))

theorem inspection_TERN_stricter (p n : Date) (h : inspectionIntervalOk true p n = true) :
    inspectionIntervalOk false p n = true := by
  simp only [inspectionIntervalOk, maxInspectionYears, addYears, decide_eq_true_eq] at *
  have h' : n.key ≤ (Date.key ⟨p.y + 6, p.m, p.d⟩) := h
  show n.key ≤ (Date.key ⟨p.y + 8, p.m, p.d⟩)
  simp only [Date.key] at *; omega

/-- A whole sequence of inspection dates respects the art. 19 interval. -/
def inspectionScheduleOk (inTERN : Bool) : List Date → Bool
  | a :: b :: rest => inspectionIntervalOk inTERN a b && inspectionScheduleOk inTERN (b :: rest)
  | _ => true

/-- Source: DL 75/2006 [decreto] art. 19 n.º 4 (vigor 2014-05-14). Source: DL 75/2006 [decreto] art. 19 n.º 8
(vigor 2014-05-14). After an inspection report: notify manager and safety officer when non-compliant; once
corrective measures with substantial modifications are taken, a new operating authorisation (Annex III) is needed.
Returns (notify, new authorisation). -/
def art19Consequences (nonCompliant measuresTaken substantialMods : Bool) : Bool × Bool :=
  (nonCompliant, measuresTaken && substantialMods)

/-! ## Art. 21 — derogation for innovative techniques -/

inductive CommissionResponse
  | silent                 -- no objection, no decision
  | objection (d : Date)
  | negative (d : Date)
  | positive (d : Date)
  deriving DecidableEq, Repr

/-- Source: DL 75/2006 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Three-month period for Commission objections
from the prior request. -/
def objectionDeadline (requested : Date) : Date := addMonths requested 3

/-- Source: DL 75/2006 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 21 n.º 3
(vigor 1900-01-01). Source: DL 75/2006 [decreto] art. 21 n.º 4 (vigor 1900-01-01). The authority may grant the
derogation: well-founded request on innovative equipment/procedures with protection at least equal to current
technology, and the Commission accepted (expressly, or tacitly by not objecting within three months), and no
negative decision. Here a negative decision blocks whenever it is made (literal n.º 4). -/
def mayGrant (wellFounded innovative atLeastEqualProtection : Bool) (requested : Date)
    (r : CommissionResponse) : Bool :=
  wellFounded && innovative && atLeastEqualProtection &&
  match r with
  | .silent => true
  | .positive _ => true
  | .objection d => decide (objectionDeadline requested < d)
  | .negative _ => false

/-- Alternative reading of n.º 4: only a negative decision within the three months blocks; afterwards the tacit
acceptance of n.º 3 stands. -/
def mayGrantTimely (wellFounded innovative atLeastEqualProtection : Bool) (requested : Date)
    (r : CommissionResponse) : Bool :=
  wellFounded && innovative && atLeastEqualProtection &&
  match r with
  | .silent => true
  | .positive _ => true
  | .objection d => decide (objectionDeadline requested < d)
  | .negative d => decide (objectionDeadline requested < d)

/-- The readings differ exactly on a negative decision after the three months. -/
theorem art21_late_negative_readings_differ :
    mayGrant true true true ⟨2024, 1, 10⟩ (.negative ⟨2024, 6, 1⟩) = false ∧
    mayGrantTimely true true true ⟨2024, 1, 10⟩ (.negative ⟨2024, 6, 1⟩) = true := by decide

theorem art21_readings_agree_unless_negative (w i p : Bool) (q : Date) (r : CommissionResponse)
    (h : ∀ d, r ≠ .negative d) : mayGrant w i p q r = mayGrantTimely w i p q r := by
  cases r with
  | negative d => exact absurd rfl (h d)
  | _ => rfl

/-- Without equal-or-better protection no derogation can be granted, whatever the Commission does. -/
theorem art21_needs_protection (w i : Bool) (q : Date) (r : CommissionResponse) :
    mayGrant w i false q r = false := by simp [mayGrant]

/-! ## Art. 22 — biennial reports -/

/-- Source: DL 75/2006 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Reporting periods are two years long. -/
def reportingPeriodYears : Nat := 2

/-- Source: DL 75/2006 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Reports on a period ending in year `endYear` are
sent to the Commission by 29 September of the following year. -/
def art22SendDeadline (endYear : Nat) : Date := ⟨endYear + 1, 9, 29⟩

/-- Source: DL 75/2006 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Reports sent in time. -/
def art22OnTime (endYear : Nat) (sent : Date) : Bool := decide (sent ≤ art22SendDeadline endYear)

/-- Consecutive deadlines are two years apart: the send deadline for one period always precedes the next one. -/
theorem art22_deadlines_increase (y : Nat) :
    art22SendDeadline y < art22SendDeadline (y + reportingPeriodYears) := by
  show Date.key _ < Date.key _
  simp [art22SendDeadline, reportingPeriodYears, Date.key]

/-! ## Art. 23 — gradual application -/

/-- Source: DL 75/2006 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The gradual-application plan is drawn up within
one year (from entry into force, an input). -/
def art23PlanOnTime (entryIntoForce done : Date) : Bool := decide (done ≤ addYears entryIntoForce 1)

/-- Source: DL 75/2006 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Biennial progress information is due in year
`year` (starting from the plan year, every two years) while not past the art. 18 period for the network concerned. -/
def art23InfoDue (inTERN : Bool) (planYear year : Nat) : Bool :=
  decide (planYear < year) && (year - planYear) % 2 == 0 &&
  decide (year ≤ (renovationDeadline inTERN).y)

/-- With the 2014 amendment, reporting continues to 2020 for non-TERN tunnels and stops after 2014 for TERN. -/
theorem art23_reporting_end :
    art23InfoDue true 2006 2014 = true ∧ art23InfoDue true 2006 2016 = false ∧
    art23InfoDue false 2006 2020 = true ∧ art23InfoDue false 2006 2022 = false := by decide

end Law.Acts.DL_75_2006.P007
