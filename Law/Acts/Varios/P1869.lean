import Law.Common

/-!
# Varios 1869: Portaria 157/2016 (Rede Rural Nacional support, procedure and payments), Portaria 346-A/2023
(Porta 65 + transitional rules), DL 101/1980 (hospital administration career), DL 384/1987 (contratos-programa),
DL 183/1988 (export credit insurance), DL 134/2002 (fish labelling), DL 105/2003 (animal feed), DL 68/2004
(ficha técnica da habitação)

## Articles formalized
* Portaria 157/2016 art. 15 (opinion within 45 working days and decision within 60 working days of the application
  deadline; ETA RRN opinion within 10 working days; communication within 5 working days; missing documents as a
  ground for non-approval), art. 16 (30 working days to submit the acceptance term, on pain of lapse, save justified
  non-imputable reason accepted), art. 17 (start / end of execution: 6 and 24 months for areas b) and c), the plan
  for area a); manager's extension), art. 18 (accepted payment means; advance up to 50 % against a 100 % guarantee;
  three requests a year; invoice advance regularised in 45 working days, repaid in 30; last request within 90 days of
  plan conclusion, IFAP extension; closure-year cap three months before closure, not for areas a) and b); flat-rate
  exception of n.º 12).
* Portaria 346-A/2023 art. 4 n.º 3-6 (retroactivity to the submission month; duplicate applications; 5 working days
  for clarifications; 60 working days to approve earlier Porta 65 applications).
* DL 101/1980 art. 7 (one-year provisional appointment and its outcomes), art. 8 (access to grades 3, 2, 1),
  art. 9 (evaluation commission: three grade-1 administrators, one-year non-successive terms, first one within
  30 days), art. 13 (provision of table II posts by grade, or the grade immediately below), art. 14 n.º 4 (early end
  of the comissão de serviço).
* DL 384/1987 art. 4 (60-day opinion), art. 6 (admissibility: PDM and 25 % of the FEF transfers; central share caps
  60 / 80 / 90 %; extra works excluded), art. 15 (30-day CCR opinion).
* DL 183/1988 art. 13 (promise of insurance: at most six months, signed, all policy elements; prior promise of the
  State guarantee; change of conditions on aggravated risk).
* DL 134/2002 art. 5-B (entry / exit records, final-consumer exception, 3 / 24-month retention), art. 9 (accessory
  sanctions b)-e) at most two years from the final decision), art. 13 (2002-01-01 grandfathering, packaging until
  2003-12-31, art. 5-B exigible from 2004-01-01).
* DL 105/2003 art. 4 (feed definitions with numeric thresholds: 40 % ash, 14 % sugars, complete vs complementary,
  pet animals), art. 13 (accessory sanctions; interdiction up to two years).
* DL 68/2004 art. 5 (10-year archive; deposit at the câmara, against a fee, before the deed).

## Modelling choices and readings
* Working-day deadlines are working-day indices (`Nat`); calendar-day deadlines use `Date.addDays`; month deadlines
  are counted in whole months elapsed, except the closure-year cap of Portaria 157/2016 art. 18 n.º 11, which uses
  `monthsBefore` (same day, three months earlier, clamped to the month's last day).
* Percentages are `Rate` (milli-percent); comparisons are cross-multiplied so no rounding is introduced.
* Judgment calls («aptidão», «motivo justificado», «casos excecionais», «alteração anormal e substancial») are `Bool`
  inputs. Grades of DL 101/1980 are numbered 1 (top) to 4 (entry); table IV (grade required for each table II post)
  is not in the article text and is a parameter.
* Portaria 157/2016 art. 16: the text does not say what starts the 30 working days; the start is a parameter
  (naturally the notification of the art. 15 n.º 8 decision).
* Portaria 346-A/2023 art. 4 n.º 4: the retained application is the one with most data, and its date is that of the
  first submission among the duplicates. The text gives no tie-break; ties are left as `none`.
* DL 384/1987 art. 6 n.º 3-5 are ceilings («poderá atingir»); when n.º 5 and n.º 3/4 both describe an investment
  (e.g. local competence but central initiative) the highest ceiling is taken.
* DL 134/2002 art. 9 n.º 2: «dois anos» counted as the calendar anniversary of the final decision.

## Notes (not findings)
* Portaria 157/2016 art. 18 n.º 6 says «Em alternativa ao adiantamento previsto no número anterior», but the advance
  is in n.º 4 (n.º 5 is the count of requests). Read as a reference to n.º 4; no rule changes.
* Portaria 157/2016 art. 18 n.º 10 extends only the n.º 9 deadline; the closure-year cap of n.º 11 still binds when
  it is earlier (`extension_does_not_lift_closure_cap`).
* Portaria 157/2016 art. 18 n.º 12 and art. 12 n.º 3 agree on the 3 % flat rate on direct personnel costs.
* DL 101/1980 art. 7: an administrator who is apt (a)) but fails b) for a reason imputable to him is covered by
  none of n.º 3, 5 or 6; the outcome is left `unresolved`.
* DL 101/1980 art. 8 n.º 1 counts years «como administrador do 4.º grau», which includes the provisional year of
  art. 7 n.º 1 on a literal reading.
* DL 384/1987 art. 20 (until 1992-01-01) relaxes art. 6 n.º 1 a) and raises the art. 6 n.º 3 ceiling; it is spent.

## Findings
None.

## Left out (triaged)
* DL 101/1980 art. 3 and art. 10 (organisational), DL 384/1987 art. 20 (spent on 1992-01-01), DL 134/2002 art. 10
  (competence and destination of fines).
-/

namespace Law.Acts.Varios.P1869

open Law

/-! ## Portaria 157/2016 -/

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Last working day for the managing
authority's opinion: 45 working days after the application deadline (working-day index). -/
def opinionDeadline (applicationDeadline : Nat) : Nat := applicationDeadline + 45

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Last working day for the ETA RRN opinion,
when requested for the art. 10 criteria: 10 working days after the request. -/
def etaOpinionDeadline (requestDay : Nat) : Nat := requestDay + 10

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Last working day for the manager's
decision (after hearing the comissão de gestão): 60 working days after the application deadline. -/
def decisionDeadline (applicationDeadline : Nat) : Nat := applicationDeadline + 60

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 8 (vigor 1900-01-01). Last working day to communicate the
decision to the applicants: 5 working days after it is issued. -/
def communicationDeadline (decisionDay : Nat) : Nat := decisionDay + 5

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 2, 6 (vigor 1900-01-01). Ground for non-approval: documents or
elements requested were not delivered, or there was no reply. The decision itself must be preceded by the hearing
of the applicant (n.º 6). -/
def nonApprovalGround (requested delivered replied : Bool) : Bool := requested && (!delivered || !replied)

/-- Source: Portaria 157/2016 [decreto] art. 15 n.º 4, 7, 8 (vigor 1900-01-01). The whole procedure is on time. -/
def procedureOnTime (deadline opinionDay decisionDay commDay : Nat) : Bool :=
  decide (opinionDay ≤ opinionDeadline deadline) && decide (decisionDay ≤ decisionDeadline deadline) &&
  decide (commDay ≤ communicationDeadline decisionDay)

/-- A timely procedure ends with the communication at most 65 working days after the application deadline, and the
opinion deadline leaves at least 15 working days before the decision deadline. -/
theorem procedure_bound (d o x c : Nat) (h : procedureOnTime d o x c = true) :
    c ≤ d + 65 ∧ opinionDeadline d + 15 = decisionDeadline d := by
  simp only [procedureOnTime, opinionDeadline, decisionDeadline, communicationDeadline, Bool.and_eq_true,
    decide_eq_true_eq] at h
  refine ⟨by omega, ?_⟩
  show d + 45 + 15 = d + 60
  omega

/-- Source: Portaria 157/2016 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance
term is submitted within 30 working days, save a justified reason not imputable to the beneficiary and accepted by
the managing authority. -/
def approvalLapses (start submittedDay : Option Nat) (justifiedNotImputable acceptedByAG : Bool) : Bool :=
  match start, submittedDay with
  | some s, some t => decide (t > s + 30) && !(justifiedNotImputable && acceptedByAG)
  | some _, none => !(justifiedNotImputable && acceptedByAG)
  | none, _ => false

/-- Intervention areas of art. 3 n.º 1. -/
inductive Area | a | b | c
  deriving DecidableEq, Repr

/-- Source: Portaria 157/2016 [decreto] art. 17 n.º 1-3 (vigor 1900-01-01). Execution deadlines in months from the
authenticated submission of the acceptance term: (start, end). Area a) follows the approved dissemination plan
(parameters); areas b) and c): 6 and 24 months. An exceptional justified extension authorised by the manager is
added to both. -/
def executionDeadlines (area : Area) (planStart planEnd : Nat) (extension : Nat) (authorised : Bool) : Nat × Nat :=
  let e := if authorised then extension else 0
  match area with
  | .a => (planStart + e, planEnd + e)
  | .b | .c => (6 + e, 24 + e)

/-- Source: Portaria 157/2016 [decreto] art. 17 n.º 1-3 (vigor 1900-01-01). Execution started and concluded within
the deadlines (months elapsed since the acceptance term). -/
def executionOnTime (area : Area) (planStart planEnd extension : Nat) (authorised : Bool)
    (startMonth endMonth : Nat) : Bool :=
  let d := executionDeadlines area planStart planEnd extension authorised
  decide (startMonth ≤ d.1) && decide (endMonth ≤ d.2)

/-- Means of payment of a claimed expense. -/
inductive PayMeans | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 2, 3, 12 (vigor 2025-06-18). An expense is accepted in a payment
request when actually paid by transfer, debit or cheque proved by bank statement; the flat-rate general expenses
(3 % of direct personnel costs, art. 12 n.º 3) are exempt from n.º 2 and 3. -/
def expenseAccepted (flatRateGeneral : Bool) (paid : Bool) (m : PayMeans) (bankStatement : Bool) : Bool :=
  flatRateGeneral ||
    (paid && bankStatement && (m == .transfer || m == .debit || m == .cheque))

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 12 (vigor 2025-06-18). Flat-rate general expenses: 3 % of the
direct personnel costs in the payment request (units 10⁻⁵ cent). -/
def flatRateGeneral (directPersonnel : Cents) : Int := scaled directPersonnel 3000

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 4 (vigor 2025-06-18). Advance request: at most 50 % of the
approved public expenditure, against a guarantee in favour of IFAP of 100 % of the advance. -/
def advanceOk (advance approvedPublic guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ approvedPublic) && decide (guarantee ≥ advance)

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 5 (vigor 2025-06-18). At most three payment requests a year, the
advance request not counted. -/
def requestsInYearOk (requests advanceRequests : Nat) : Bool := decide (requests - advanceRequests ≤ 3)

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 6 (vigor 2025-06-18). Invoice-based advance (billed, unpaid
eligible expenses) allowed as an alternative to the n.º 4 advance, unless the call forbids it, on the beneficiary's
express option before IFAP. -/
def invoiceAdvanceAllowed (callForbids expressOption tookGuaranteedAdvance : Bool) : Bool :=
  !callForbids && expressOption && !tookGuaranteedAdvance

/-- Outcome of an invoice-based advance. -/
inductive InvoiceAdvanceState | regularised | repaid | inDefault
  deriving DecidableEq, Repr

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 7-8 (vigor 2025-06-18). The invoice advance must be regularised
(proof of full payment) within 45 working days of receipt; otherwise it must be repaid within the next 30 working
days, with default interest running from the date the advance was paid. Days are working-day indices. -/
def invoiceAdvanceState (received : Nat) (proofDay repayDay : Option Nat) : InvoiceAdvanceState :=
  match proofDay with
  | some p => if p ≤ received + 45 then .regularised else
      match repayDay with
      | some r => if r ≤ received + 45 + 30 then .repaid else .inDefault
      | none => .inDefault
  | none =>
      match repayDay with
      | some r => if r ≤ received + 45 + 30 then .repaid else .inDefault
      | none => .inDefault

/-- Same day `k` months earlier, clamped to the last day of the target month. -/
def monthsBefore (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 9-11, 13 (vigor 2025-06-18). Deadline for the last payment
request: 90 days after the conclusion of the action plan, plus an exceptional extension authorised by IFAP (n.º 10);
in the closing year of PDR 2020, for area c) operations only (n.º 13), never later than three months before the
closing date (n.º 11). -/
def lastRequestDeadline (area : Area) (conclusion : Date) (extensionDays : Nat) (ifapAuthorised : Bool)
    (closure : Option Date) : Date :=
  let base := conclusion.addDays (90 + (if ifapAuthorised then extensionDays else 0))
  match area, closure with
  | .c, some cl => let cap := monthsBefore cl 3; if cap < base then cap else base
  | _, _ => base

/-- Source: Portaria 157/2016 [decreto] art. 18 n.º 9-11, 13 (vigor 2025-06-18). The last request is on time
(otherwise it is rejected, «sob pena de indeferimento»). -/
def lastRequestOnTime (area : Area) (conclusion : Date) (extensionDays : Nat) (ifapAuthorised : Bool)
    (closure : Option Date) (submitted : Date) : Bool :=
  decide (submitted ≤ lastRequestDeadline area conclusion extensionDays ifapAuthorised closure)

/-- Accepted means of payment: cash is never accepted outside the flat-rate expenses. -/
theorem cash_never_accepted (paid st : Bool) : expenseAccepted false paid .cash st = false := by
  cases paid <;> cases st <;> rfl

/-- The IFAP extension (n.º 10) cannot push an area c) last request past the closure-year cap of n.º 11. -/
theorem extension_does_not_lift_closure_cap (concl cl : Date) (ext : Nat) :
    lastRequestDeadline .c concl ext true (some cl) ≤ monthsBefore cl 3 := by
  have key : ∀ a b : Date, (if b < a then b else a) ≤ b := by
    intro a b
    by_cases h : b < a
    · rw [if_pos h]; exact Nat.le_refl _
    · rw [if_neg h]
      have h' : ¬ b.key < a.key := h
      show a.key ≤ b.key
      omega
  exact key _ _

/-- Areas a) and b) are exempt from the closure-year cap (n.º 13): e.g. a plan concluded on 2025-11-01 with the
programme closing on 2025-12-31 keeps its 90-day deadline in area b) but not in area c). -/
theorem closure_cap_area_c_only :
    lastRequestDeadline .b ⟨2025, 11, 1⟩ 0 false (some ⟨2025, 12, 31⟩) = ⟨2026, 1, 30⟩ ∧
    lastRequestDeadline .c ⟨2025, 11, 1⟩ 0 false (some ⟨2025, 12, 31⟩) = ⟨2025, 9, 30⟩ := by
  decide

/-! ## Portaria 346-A/2023 -/

/-- Source: Portaria 346-A/2023 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Applications submitted on the IHRU form
before interoperability is in place take effect, if eligible, from the month of submission (year, month). -/
def effectMonth (submitted : Date) (eligible : Bool) : Option (Nat × Nat) :=
  if eligible then some (submitted.y, submitted.m) else none

/-- A Porta 65 + application in a set of duplicates (same household members). -/
structure Dup where
  dataCount : Nat
  submitted : Date
  deriving DecidableEq, Repr

/-- Source: Portaria 346-A/2023 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Among applications with the same household
members, IHRU appraises the one with the largest number of data, the others being rejected; the date of the first
submission is taken. Returns the index of the retained application and its date; `none` on a tie for the maximum
(not resolved by the text) or an empty list. -/
def resolveDuplicates (ds : List Dup) : Option (Nat × Date) :=
  match ds with
  | [] => none
  | d :: rest =>
    let best := rest.foldl (fun acc x => max acc x.dataCount) d.dataCount
    let firstDate := rest.foldl (fun acc x => if x.submitted < acc then x.submitted else acc) d.submitted
    match (ds.filter (fun x => x.dataCount == best)).length with
    | 1 => (ds.findIdx? (fun x => x.dataCount == best)).map (fun i => (i, firstDate))
    | _ => none

/-- Source: Portaria 346-A/2023 [decreto] art. 4 n.º 5 (vigor 1900-01-01). A candidate who belongs to several
households in different applications must give clarifications within 5 working days of notification. -/
def clarificationDeadline (notified : Nat) : Nat := notified + 5

/-- Source: Portaria 346-A/2023 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Porta 65 applications filed before the
portaria entered into force are approved by IHRU within 60 working days at most. -/
def porta65ApprovalDeadline (entryIntoForce : Nat) : Nat := entryIntoForce + 60

/-- The retained duplicate keeps the earliest submission date even when it was itself filed later. -/
example : resolveDuplicates [⟨3, ⟨2023, 12, 1⟩⟩, ⟨7, ⟨2024, 1, 15⟩⟩] = some (1, ⟨2023, 12, 1⟩) := by decide

/-! ## DL 101/1980 -/

/-- Result of the provisional year of a 4th-grade administrator. -/
inductive ProvisionalOutcome
  | definitive        -- n.º 2 / n.º 5: appointed definitively
  | technicalFunctions -- n.º 3: technical functions until transition to the higher technical career
  | returnToOrigin    -- n.º 5: civil servant returns to the original post
  | assignedByDRH     -- n.º 6: positive evaluation, b) failed for a non-imputable reason
  | unresolved        -- apt, b) failed for an imputable reason: no rule
  deriving DecidableEq, Repr

/-- Source: DL 101/1980 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Length of the provisional appointment (or of the
comissão de serviço of a civil servant, n.º 4): one year, in months. -/
def provisionalMonths : Nat := 12

/-- Source: DL 101/1980 [decreto] art. 7 n.º 2-6 (vigor 1900-01-01). Outcome of the provisional year: definitive when
a) aptitude (evaluated by the art. 9 commission) and b) possession of a table II post through competition both hold;
an unfit administrator gets technical functions, or a civil servant from a definitive post (n.º 4) returns to it;
apt but failing b) for a non-imputable reason: functions assigned by the DRH. -/
def provisionalOutcome (apt tookTableIIPost civilServant failureImputable : Bool) : ProvisionalOutcome :=
  if apt && tookTableIIPost then .definitive
  else if !apt then (if civilServant then .returnToOrigin else .technicalFunctions)
  else if !failureImputable then .assignedByDRH
  else .unresolved

/-- Source: DL 101/1980 [decreto] art. 8 n.º 1-3 (vigor 1987-04-25). Access to the next grade (target 3, 2 or 1):
three years in the grade below, a positive evaluation (art. 9-10), and, for grades 2 and 1, three years in functions
of administrador de 2.ª / 1.ª classe of table II; grade 1 also needs a work presented and discussed. -/
def accessOk (target : Nat) (yearsInGradeBelow yearsInClassFunctions : Nat) (positive workDiscussed : Bool) : Bool :=
  match target with
  | 3 => decide (yearsInGradeBelow ≥ 3) && positive
  | 2 => decide (yearsInGradeBelow ≥ 3) && decide (yearsInClassFunctions ≥ 3) && positive
  | 1 => decide (yearsInGradeBelow ≥ 3) && decide (yearsInClassFunctions ≥ 3) && positive && workDiscussed
  | _ => false

/-- Reaching grade 1 from grade 4 takes at least nine years in grades 4, 3 and 2. -/
theorem nine_years_to_grade1 (y4 y3 y2 c2 c1 : Nat) (p3 p2 p1 w : Bool)
    (h3 : accessOk 3 y4 0 p3 false = true) (h2 : accessOk 2 y3 c2 p2 false = true)
    (h1 : accessOk 1 y2 c1 p1 w = true) : y4 + y3 + y2 ≥ 9 := by
  simp only [accessOk, Bool.and_eq_true, decide_eq_true_eq] at h3 h2 h1
  omega

/-- Source: DL 101/1980 [decreto] art. 9 n.º 2-4 (vigor 1900-01-01). Valid commission: exactly three members, all
1st-grade hospital administrators. -/
def commissionValid (memberGrades : List Nat) : Bool :=
  memberGrades.length == 3 && memberGrades.all (· == 1)

/-- Source: DL 101/1980 [decreto] art. 9 n.º 4 (vigor 1900-01-01). One-year terms that cannot be renewed in
successive periods: a member may serve term `k` only if he did not serve term `k - 1`. -/
def mayServeTerm (servedTerms : List Nat) (k : Nat) : Bool := !(k > 0 && servedTerms.contains (k - 1))

/-- Source: DL 101/1980 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The first commission is appointed within 30 days of
the entry into force. -/
def firstCommissionDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 101/1980 [decreto] art. 13 n.º 2 (vigor 1900-01-01). A candidate of grade `g` may be appointed to a
table II post requiring grade `req` (table IV): the same grade, or the grade immediately below (number `req + 1`)
when no candidate holds the required grade. -/
def mayBeAppointed (req g : Nat) (qualifiedCandidateExists : Bool) : Bool :=
  g == req || (g == req + 1 && !qualifiedCandidateExists)

/-- Two grades below is never enough. -/
theorem two_below_never (req : Nat) (q : Bool) : mayBeAppointed req (req + 2) q = false := by
  cases q <;> simp [mayBeAppointed]

/-- Source: DL 101/1980 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Early end of the comissão de serviço: a)
appointment to another post once a year of the current comissão has elapsed; b) at the reasoned request of the
holder; c) at any time by ministerial order after a disciplinary penalty above a fine. Months since the start. -/
def earlyEndAllowed (monthsElapsed : Nat) (otherAppointment reasonedRequest penaltyAboveFine : Bool) : Bool :=
  (otherAppointment && decide (monthsElapsed ≥ 12)) || reasonedRequest || penaltyAboveFine

/-! ## DL 384/1987 -/

/-- Source: DL 384/1987 [corpo] art. 4 (vigor 1900-01-01). CCR proposals go to the sector planning departments and
municipalities for an opinion within 60 days. -/
def ccrProposalOpinionDeadline (sent : Date) : Date := sent.addDays 60

/-- Source: DL 384/1987 [corpo] art. 15 n.º 1-2 (vigor 1900-01-01). Proposals from central departments or from
municipalities are presented after the CCR opinion, due within at most 30 days. -/
def ccrOpinionDeadline (requested : Date) : Date := requested.addDays 30

/-- Source: DL 384/1987 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Investment proposals are considered only if a) the
projects lie in areas covered by a fully effective PDM and b) the global cost is at least 25 % of the FEF capital
transfers of the last State Budget to the municipality or municipalities. -/
def proposalAdmissible (inEffectivePDM : Bool) (globalCost fefCapital : Cents) : Bool :=
  inEffectivePDM && decide (100 * globalCost ≥ 25 * fefCapital)

/-- Source: DL 384/1987 [corpo] art. 6 n.º 3-5 (vigor 1900-01-01). Ceiling of the central-administration share:
90 % when the investment is a central-department initiative or not of exclusive municipal competence (n.º 5);
otherwise, for local-competence investments, 80 % when covered by Lei 1/87 art. 14 n.º 2 a), c) or d), else 60 %. -/
def centralShareCap (centralInitiative notExclusiveMunicipal art14Covered : Bool) : Rate :=
  if centralInitiative || notExclusiveMunicipal then 90000 else if art14Covered then 80000 else 60000

/-- Source: DL 384/1987 [corpo] art. 6 n.º 2-5 (vigor 1900-01-01). Maximum central contribution (units 10⁻⁵ cent):
cap applied to the total cost, excluding extra works, errors and omissions unless the central administration is the
dono da obra. -/
def maxCentralContribution (totalCost extraWorks : Cents) (centralIsOwner : Bool)
    (centralInitiative notExclusiveMunicipal art14Covered : Bool) : Int :=
  scaled (if centralIsOwner then totalCost else totalCost - extraWorks)
    (centralShareCap centralInitiative notExclusiveMunicipal art14Covered)

/-- The central-share ceiling always lies between 60 % and 90 %. -/
theorem cap_monotone (a b c : Bool) : 60000 ≤ centralShareCap a b c ∧ centralShareCap a b c ≤ 90000 := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## DL 183/1988 -/

/-- Source: DL 183/1988 [corpo] art. 13 n.º 1-2 (vigor 2007-02-19). A promise of insurance is lawful when made for at
most six months, in a document signed by the parties with all elements of the promised policy; if the insurance must
be guaranteed by the State, it is valid only once the promise of that guarantee has been obtained. -/
def promiseValid (months : Nat) (signed allElements stateGuaranteed guaranteePromised : Bool) : Bool :=
  decide (months ≤ 6) && signed && allElements && (!stateGuaranteed || guaranteePromised)

/-- Source: DL 183/1988 [corpo] art. 13 n.º 3 (vigor 2007-02-19). During the promise, the insurer may change the cover
(including the premium) on an abnormal and substantial change of circumstances with an effective aggravation of
risk. -/
def insurerMayAlter (duringPromise abnormalSubstantialChange riskAggravated : Bool) : Bool :=
  duringPromise && abnormalSubstantialChange && riskAggravated

/-! ## DL 134/2002 -/

/-- Source: DL 134/2002 [decreto] art. 13 n.º 3 (vigor 2003-10-08). The art. 5-B record obligations are exigible
from 2004-01-01. -/
def recordsExigibleFrom : Date := ⟨2004, 1, 1⟩

/-- Source: DL 134/2002 [decreto] art. 5-B n.º 1-2, art. 13 n.º 3 (vigor 2003-10-08). An operator must record a
movement: entries always, exits except sales to the final consumer; only from 2004-01-01. -/
def recordRequired (isExit toFinalConsumer : Bool) (day : Date) : Bool :=
  decide (recordsExigibleFrom ≤ day) && (!isExit || !toFinalConsumer)

/-- Source: DL 134/2002 [decreto] art. 5-B n.º 3 (vigor 2003-10-08). Retention of the records, in months: 3 for live,
fresh and chilled products, 24 for the other products of the annex; to be shown at once to inspectors meanwhile. -/
def retentionMonths (liveFreshChilled : Bool) : Nat := if liveFreshChilled then 3 else 24

/-- Source: DL 134/2002 [decreto] art. 9 n.º 1-2 (vigor 2003-10-08). Accessory sanctions; b)-e) (subsidy, fairs,
closure, suspension) last at most two years from the final conviction, a) (loss of objects) has no duration. -/
inductive Accessory | lossOfObjects | subsidy | fairs | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 134/2002 [decreto] art. 9 n.º 2 (vigor 2003-10-08). Latest end of a temporary accessory sanction:
the second anniversary of the final decision (`none` for loss of objects). -/
def accessoryEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  match s with
  | .lossOfObjects => none
  | _ => some { finalDecision with y := finalDecision.y + 2 }

/-- Source: DL 134/2002 [decreto] art. 13 n.º 1-2 (vigor 2003-10-08). The consumer information requirements apply to
a product unless it is proven to have been placed on the market or labelled before 2002-01-01, or it is in
pre-printed non-conforming packaging sold until 2003-12-31. -/
def infoRequirementsApply (placedOrLabelled : Date) (proven : Bool) (preprintedPackaging : Bool) (sale : Date) : Bool :=
  !(proven && decide (placedOrLabelled < ⟨2002, 1, 1⟩)) && !(preprintedPackaging && decide (sale ≤ ⟨2003, 12, 31⟩))

/-- The pre-printed packaging tolerance ends the day before the record duties start: no gap and no overlap. -/
theorem packaging_then_records : Date.addDays ⟨2003, 12, 31⟩ 1 = recordsExigibleFrom := by decide

/-! ## DL 105/2003 -/

/-- Source: DL 105/2003 [decreto] art. 4 c)-d) (vigor 1900-01-01). A compound feed is complete when its composition
suffices for the daily ration, otherwise complementary. -/
def isComplete (sufficientForDailyRation : Bool) : Bool := sufficientForDailyRation

/-- Source: DL 105/2003 [decreto] art. 4 e) (vigor 1900-01-01). Mineral feed: complementary, mainly minerals, at least
40 % total ash (milli-percent). -/
def isMineralFeed (sufficientForDailyRation mainlyMinerals : Bool) (ash : Rate) : Bool :=
  !isComplete sufficientForDailyRation && mainlyMinerals && decide (ash ≥ 40000)

/-- Source: DL 105/2003 [decreto] art. 4 f) (vigor 1900-01-01). Molassed feed: complementary, prepared with molasses,
at least 14 % total sugars expressed as sucrose (milli-percent). -/
def isMolassedFeed (sufficientForDailyRation withMolasses : Bool) (sugars : Rate) : Bool :=
  !isComplete sufficientForDailyRation && withMolasses && decide (sugars ≥ 14000)

/-- Source: DL 105/2003 [decreto] art. 4 i) (vigor 1900-01-01). Moisture content of reference for the daily ration:
12 % (milli-percent). -/
def dailyRationMoisture : Rate := 12000

/-- Source: DL 105/2003 [decreto] art. 4 j), l) (vigor 1900-01-01). Animals: species normally fed and kept or
consumed by man; pet animals: fed and kept but not consumed, fur-producing animals excepted. -/
def isAnimal (fedAndKept consumed : Bool) : Bool := fedAndKept || consumed

/-- Source: DL 105/2003 [decreto] art. 4 l) (vigor 1900-01-01). Pet animal. -/
def isPet (fedAndKept consumed furProducer : Bool) : Bool := fedAndKept && !consumed && !furProducer

/-- Mineral and molassed feeds are never complete feeds. -/
theorem mineral_not_complete (s m : Bool) (a : Rate) (h : isMineralFeed s m a = true) : isComplete s = false := by
  cases s <;> simp_all [isMineralFeed, isComplete]

/-- Source: DL 105/2003 [decreto] art. 13 (vigor 1900-01-01). Accessory sanctions alongside the fine: a) seizure of
animals; b) interdiction of an activity that depends on a public title or authorisation, for up to two years
(months). -/
def interdictionOk (activityNeedsPublicTitle : Bool) (months : Nat) : Bool :=
  activityNeedsPublicTitle && decide (months ≤ 24)

/-! ## DL 68/2004 -/

/-- Source: DL 68/2004 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The developer keeps an organised archive of the fichas
técnicas it issued for at least 10 years (years kept). -/
def archiveOk (yearsKept : Nat) : Bool := decide (yearsKept ≥ 10)

/-- Source: DL 68/2004 [corpo] art. 5 n.º 2-3 (vigor 1900-01-01). A copy of each ficha is deposited at the câmara of
the licensing procedure, against the fee set by the assembleia municipal, before the deed transferring the dwelling. -/
def depositOk (deposited feePaid : Bool) (depositDay deedDay : Date) : Bool :=
  deposited && feePaid && decide (depositDay < deedDay)

end Law.Acts.Varios.P1869
