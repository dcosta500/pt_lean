import Law.Common

/-!
# DL 75/2000 — immigrant associations: recognition of representativeness and financial support, batch 007

## Articles formalized ([decreto])
3 (application, documents, change notices and 31 January declaration, national/regional/local thresholds
1000/500/100), 4 (Council opinion within 10 working days, AIMA decision within 15 days), 5 (publication within
10 days), 7 (consultation period ≥ 15 days, right of broadcast only through national associations),
12 (annual-plan vs one-off support, ≤ 3 one-off requests per calendar year, cap 70 %), 13 (filing deadlines:
31 October of the previous year / 60 days in advance), 14 (opinion request by 31 January / within 10 working days,
decision within 10 working days, protocol within 15 days), 15 (payment calendars 50/20/30 and 60/40),
16 (report by 15 January / 30 days after the action, two-year ban after irregularities), 17 (publication of the
support report by 30 April of the following year).

## Modelling choices and readings
* Rates in milli-percent (`Law.Common`): 70 % = 70000.
* "dias úteis" = Monday–Friday minus a holiday predicate (input); a period of N working days from `a` ends on the
  N-th working day after `a`. Plain "dias" are calendar days (the text uses "dias úteis" where it means them);
  general rules on counting administrative periods are not modelled.
* Art. 3 n.º 4 "podem ser de âmbito nacional, regional ou local, de acordo com o número mínimo de associados":
  a scope is open to an association whose membership reaches that scope's minimum; the choice among open scopes
  is the association's (input).
* Art. 4 n.º 2: the opinion period runs from the entry of the application, or, if additional elements were asked
  under n.º 1, from the completion of the file (input `instructionCompleted`).
* Art. 13 "até 60 dias de antecedência": read as at least 60 days before the start of the action.
* Art. 15 a): the third tranche (30 %) may be paid only after 30 November and only if the activities report and
  accounts were delivered by 30 November of that year.
* Art. 16 n.º 3 "prazo de dois anos": from the finding of the irregularity (input date), counted to the same
  calendar day two years later (29 February not normalised).

## Notes (not findings)
* Art. 14 n.º 1 a) fixes only the date by which AIMA asks the Council's opinion (31 January); neither the opinion
  nor AIMA's appreciation has a deadline in arts. 13–15, so the 31 March / 30 June tranches of art. 15 a) are not
  guaranteed by the procedure (`annual_chain_bounded_part` gives only the bounded part). Likewise for one-off
  support the bounded steps of art. 14 (10 + 10 working days + 15 days) fit inside the 60-day advance of art. 13
  only if the Council's opinion is quick; no conflict can be shown from the text.
* After the 2023 amendment, art. 14 n.º 2 gives the decision to the member of Government for "migrações", while
  arts. 7, 13 and 16 still name the member for "igualdade". A designation mismatch, not a computable conflict.
* Art. 15 a) (report and accounts by 30 November) and art. 16 n.º 1 c) (annual report by 15 January) are two
  separate reporting duties.
* Art. 7 n.º 3 + art. 3 n.º 4: only associations with ≥ 1000 members can be of national scope, so only they can
  carry the right of broadcast (`broadcast_needs_1000`).

## Findings
None.

## Triaged
Arts. 19 and 20 (transitional rules of 2000, spent).

## Left out
Art. 3 n.º 1 requirements of Lei 115/99 (not read; input `legalRequirementsMet`), the content of the opinions,
art. 16 n.º 1 a)–b) (cooperation duties, judgment), civil/criminal liability in art. 16 n.º 3.
-/

namespace Law.Acts.DL_75_2000.P007

open Law

/-! ## Working days -/

/-- A working day: Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  decide (Date.weekday t < 5) && !holiday t

/-- Working days in the half-open interval (a, b]. -/
def workingDaysAfter (holiday : Date → Bool) (a b : Date) : Nat :=
  (List.range (b.toDays - a.toDays)).countP fun i => isWorkingDay holiday (Date.ofDays (a.toDays + 1 + i))

/-- `b` is within `n` working days of `a` (not before `a`). -/
def withinWorkingDays (holiday : Date → Bool) (n : Nat) (a b : Date) : Bool :=
  decide (a.toDays ≤ b.toDays) && decide (workingDaysAfter holiday a b ≤ n)

/-- `b` is within `n` calendar days of `a` (not before `a`). -/
def withinDays (n : Nat) (a b : Date) : Bool :=
  decide (a.toDays ≤ b.toDays) && decide (b.toDays ≤ a.toDays + n)

example : workingDaysAfter (fun _ => false) ⟨2026, 12, 4⟩ ⟨2026, 12, 18⟩ = 10 := by decide

/-! ## Art. 3 — recognition -/

/-- Scope of an immigrant association. -/
inductive Scope | national | regional | local
  deriving DecidableEq, Repr

/-- Source: DL 75/2000 [decreto] art. 3 n.º 4 (vigor 2023-10-29). Minimum number of members per scope:
national 1000, regional 500, local 100. -/
def minMembers : Scope → Nat
  | .national => 1000
  | .regional => 500
  | .local => 100

/-- Source: DL 75/2000 [decreto] art. 3 n.º 4 (vigor 2023-10-29). A scope is open to an association whose
membership reaches the scope's minimum. -/
def scopeOpen (members : Nat) (s : Scope) : Bool := decide (minMembers s ≤ members)

/-- The documents of art. 3 n.º 2. -/
structure Application where
  statutesAndPublishedExtract : Bool
  electionMinutes : Bool
  legalPersonCard : Bool
  lastYearActivityReport : Bool
  annualActivityPlan : Bool
  startingActivity : Bool
  membersAndScopeDeclaration : Bool
  addressedToAIMA : Bool

/-- Source: DL 75/2000 [decreto] art. 3 n.º 2 (vigor 2023-10-29). The application is addressed to AIMA and
carries documents a)–e); d) is the last year's activity report, or the annual plan for an association starting
activity. -/
def applicationComplete (a : Application) : Bool :=
  a.addressedToAIMA && a.statutesAndPublishedExtract && a.electionMinutes && a.legalPersonCard &&
    (a.lastYearActivityReport || (a.startingActivity && a.annualActivityPlan)) && a.membersAndScopeDeclaration

/-- Source: DL 75/2000 [decreto] art. 3 n.os 1, 2 e 4 (vigor 2023-10-29). Recognition in a given scope: an
application by the association, complete, the legal requirements (Lei 115/99, input) met, and membership reaching
the scope's minimum. -/
def recognisable (requestedByAssociation legalRequirementsMet : Bool) (a : Application) (members : Nat)
    (s : Scope) : Bool :=
  requestedByAssociation && legalRequirementsMet && applicationComplete a && scopeOpen members s

/-- Source: DL 75/2000 [decreto] art. 3 n.º 3 (vigor 2023-10-29). The yearly declaration of members and scope
(n.º 2 e)) is due by 31 January; change documents are owed whenever a change occurs. -/
def annualDeclarationOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 1, 31⟩)

/-- Source: DL 75/2000 [decreto] art. 3 n.º 3 (vigor 2023-10-29). Compliance with the reporting duty for a year:
the declaration by 31 January, and change documents sent if there was a change. -/
def reportingCompliant (year : Nat) (declarationSent : Option Date) (changed changeDocsSent : Bool) : Bool :=
  (match declarationSent with
   | some d => annualDeclarationOnTime year d
   | none => false) && (!changed || changeDocsSent)

theorem scopeOpen_mono {m n : Nat} (s : Scope) (h : m ≤ n) (hm : scopeOpen m s = true) :
    scopeOpen n s = true := by
  cases s <;> simp [scopeOpen, minMembers] at * <;> omega

theorem no_scope_below_100 (m : Nat) (h : m < 100) (s : Scope) : scopeOpen m s = false := by
  cases s <;> simp [scopeOpen, minMembers] <;> omega

/-! ## Art. 4 — instruction and decision -/

/-- Source: DL 75/2000 [decreto] art. 4 n.os 1–2 (vigor 2023-10-29). The Council's opinion is due within 10
working days from the entry of the application, or from the completion of the file when additional elements were
asked. -/
def opinionOnTime (holiday : Date → Bool) (entry : Date) (instructionCompleted : Option Date)
    (opinion : Date) : Bool :=
  withinWorkingDays holiday 10 (instructionCompleted.getD entry) opinion

/-- Source: DL 75/2000 [decreto] art. 4 n.º 3 (vigor 2023-10-29). AIMA decides within 15 days of the Council's
opinion. -/
def decisionOnTime (opinion decision : Date) : Bool := withinDays 15 opinion decision

/-! ## Art. 5 — publicity -/

/-- Source: DL 75/2000 [decreto] art. 5 (vigor 2023-10-29). AIMA promotes publication of the extract of the
decision in the Diário da República within 10 days (of the decision). -/
def publicationOnTime (decision publication : Date) : Bool := withinDays 10 decision publication

/-- Once the Council has given its opinion, decision and publication together take at most 15 + 10 = 25 calendar
days when both periods are met. -/
theorem decision_and_publication_within_25 (opinion decision pub : Date)
    (h2 : decisionOnTime opinion decision = true) (h3 : publicationOnTime decision pub = true) :
    pub.toDays ≤ opinion.toDays + 25 := by
  simp [decisionOnTime, publicationOnTime, withinDays] at h2 h3
  omega

/-! ## Art. 7 — participation -/

/-- Source: DL 75/2000 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The period set for recognised associations to
give their written view may not be less than 15 days. -/
def consultationPeriodValid (days : Nat) : Bool := decide (15 ≤ days)

/-- Source: DL 75/2000 [decreto] art. 7 n.os 1 e 3 (vigor 1900-01-01). The right of broadcast on public radio and
television is exercised by recognised associations through national-scope associations. -/
def broadcastRight (recognised : Bool) (s : Scope) : Bool := recognised && s == .national

theorem broadcast_needs_1000 (members : Nat) (s : Scope) (h : broadcastRight true s = true)
    (hs : scopeOpen members s = true) : 1000 ≤ members := by
  cases s <;> simp_all [broadcastRight, scopeOpen, minMembers]

/-! ## Art. 12 — forms of support -/

/-- Kind of financial support. -/
inductive Support | annualPlan | oneOff
  deriving DecidableEq, Repr

/-- Source: DL 75/2000 [decreto] art. 12 n.os 2–3 (vigor 1900-01-01). A new one-off request is admissible only
for an association that did not opt for annual-plan support in that year and has filed fewer than three one-off
requests in the calendar year. -/
def oneOffAdmissible (optedAnnualPlan : Bool) (oneOffRequestsThisYear : Nat) : Bool :=
  !optedAnnualPlan && decide (oneOffRequestsThisYear < 3)

/-- Source: DL 75/2000 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Support may not exceed 70 % of the total
value of the programme, project or action. -/
def supportWithinCap (total support : Cents) : Bool := decide (support * 100000 ≤ total * 70000)

/-- Source: DL 75/2000 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Largest admissible support, in cents
(rounded down). -/
def maxSupport (total : Cents) : Cents := total * 70000 / 100000

theorem maxSupport_within (total : Cents) : supportWithinCap total (maxSupport total) = true := by
  simp only [supportWithinCap, maxSupport, decide_eq_true_eq]
  have := Int.ediv_mul_le (total * 70000) (show (100000:Int) ≠ 0 by decide)
  omega

theorem fourth_oneOff_refused (b : Bool) (n : Nat) (h : 3 ≤ n) : oneOffAdmissible b n = false := by
  cases b <;> simp [oneOffAdmissible] <;> omega

/-! ## Art. 13 — filing deadlines -/

/-- Source: DL 75/2000 [decreto] art. 13 (vigor 1900-01-01). Annual-plan requests by 31 October of the year
before the support year; one-off requests at least 60 days before the action. -/
def requestOnTime : Support → (supportYear : Nat) → (actionStart filed : Date) → Bool
  | .annualPlan, y, _, filed => decide (filed ≤ ⟨y - 1, 10, 31⟩)
  | .oneOff, _, start, filed => decide (filed.toDays + 60 ≤ start.toDays)

/-! ## Art. 14 — appraisal and decision -/

/-- Source: DL 75/2000 [decreto] art. 14 n.º 1 (vigor 2023-10-29). AIMA asks the Council's opinion by 31 January
of the support year (annual plan) or within 10 working days of the filing (one-off). -/
def opinionRequestOnTime (holiday : Date → Bool) : Support → (supportYear : Nat) → (filed asked : Date) → Bool
  | .annualPlan, y, _, asked => decide (asked ≤ ⟨y, 1, 31⟩)
  | .oneOff, _, filed, asked => withinWorkingDays holiday 10 filed asked

/-- Source: DL 75/2000 [decreto] art. 14 n.º 2 (vigor 2023-10-29). The member of Government decides and
communicates within 10 working days of AIMA's appraisal, and promotes the protocol within 15 days of the
communication. -/
def decisionAndProtocolOnTime (holiday : Date → Bool) (appraisal communicated protocol : Date) : Bool :=
  withinWorkingDays holiday 10 appraisal communicated && withinDays 15 communicated protocol

/-- The bounded part of the annual-plan chain: from AIMA's appraisal to the protocol at most 14 + 15 days with no
holidays; the appraisal itself has no deadline. -/
theorem annual_chain_bounded_part (appraisal comm prot : Date)
    (h : decisionAndProtocolOnTime (fun _ => false) appraisal comm prot = true)
    (hc : comm.toDays ≤ appraisal.toDays + 14) : prot.toDays ≤ appraisal.toDays + 29 := by
  simp [decisionAndProtocolOnTime, withinDays] at h
  omega

/-! ## Art. 15 — payment calendar -/

/-- Source: DL 75/2000 [decreto] art. 15 a)–b) (vigor 1900-01-01). Tranches in milli-percent: annual plan
50/20/30, one-off 60/40. -/
def tranches : Support → List Rate
  | .annualPlan => [50000, 20000, 30000]
  | .oneOff => [60000, 40000]

/-- Source: DL 75/2000 [decreto] art. 15 a) (vigor 1900-01-01). Share of an annual-plan grant (milli-percent)
that may have been paid at date `t` of the support year: 50 % by 31 March, 20 % by 30 June (both payable
earlier), 30 % only after 30 November and only if report and accounts were delivered by 30 November. -/
def annualPayable (y : Nat) (reportDelivered : Option Date) (t : Date) : Rate :=
  let reportOk := match reportDelivered with
    | some r => decide (r ≤ ⟨y, 11, 30⟩)
    | none => false
  50000 + 20000 + (if reportOk && decide (⟨y, 11, 30⟩ < t) then 30000 else 0)

/-- Source: DL 75/2000 [decreto] art. 15 a) (vigor 1900-01-01). Latest dates for the first two tranches. -/
def annualTrancheDeadline (y : Nat) : Fin 2 → Date
  | 0 => ⟨y, 3, 31⟩
  | 1 => ⟨y, 6, 30⟩

/-- Source: DL 75/2000 [decreto] art. 15 b) (vigor 1900-01-01). The second one-off tranche (40 %) is due within
10 working days after delivery of the report and accounts. -/
def oneOffSecondTrancheOnTime (holiday : Date → Bool) (reportDelivered paid : Date) : Bool :=
  withinWorkingDays holiday 10 reportDelivered paid

theorem tranches_sum (s : Support) : (tranches s).foldl (· + ·) 0 = 100000 := by cases s <;> rfl

theorem annual_without_timely_report_caps_at_70 (y : Nat) (r : Option Date) (t : Date)
    (h : ∀ d, r = some d → ⟨y, 11, 30⟩ < d) : annualPayable y r t = 70000 := by
  cases r with
  | none => simp [annualPayable]
  | some d =>
    have hlt := h d rfl
    have : ¬ (d ≤ (⟨y, 11, 30⟩ : Date)) := fun hle => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hlt hle)
    simp [annualPayable, this]

/-! ## Art. 16 — duties -/

/-- Source: DL 75/2000 [decreto] art. 16 n.os 1 c) e 2 (vigor 1900-01-01). Report on activity and use of funds:
annual plan by 15 January (of the year after the supported year); one-off within 30 days after the end of the
action. -/
def reportOnTime : Support → (supportYear : Nat) → (actionEnd delivered : Date) → Bool
  | .annualPlan, y, _, d => decide (d ≤ ⟨y + 1, 1, 15⟩)
  | .oneOff, _, e, d => decide (d.toDays ≤ e.toDays + 30)

/-- Source: DL 75/2000 [decreto] art. 16 n.º 3 (vigor 1900-01-01). After irregular use of funds found at date
`found`, the association may not apply for any support for two years. -/
def barredFromSupport (found : Option Date) (t : Date) : Bool :=
  match found with
  | some f => decide (f ≤ t) && decide (t < ⟨f.y + 2, f.m, f.d⟩)
  | none => false

/-- Eligibility to apply for support at `t`, combining art. 16 n.º 3 with the art. 12 limits for one-off. -/
def mayApplyOneOff (found : Option Date) (optedAnnualPlan : Bool) (n : Nat) (t : Date) : Bool :=
  !barredFromSupport found t && oneOffAdmissible optedAnnualPlan n

theorem bar_lifts_after_two_years (f t : Date) (h : (⟨f.y + 2, f.m, f.d⟩ : Date) ≤ t) :
    barredFromSupport (some f) t = false := by
  have : ¬ (t < (⟨f.y + 2, f.m, f.d⟩ : Date)) := Nat.not_lt.mpr h
  simp [barredFromSupport, this]

/-! ## Art. 17 — monitoring -/

/-- Source: DL 75/2000 [decreto] art. 17 n.º 2 (vigor 2023-10-29). AIMA publishes the report listing supported
associations, support type and amounts by 30 April of the year after the supported year. -/
def supportReportOnTime (supportYear : Nat) (published : Date) : Bool :=
  decide (published ≤ ⟨supportYear + 1, 4, 30⟩)

end Law.Acts.DL_75_2000.P007
