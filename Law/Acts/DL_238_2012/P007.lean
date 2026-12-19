import Law.Common

/-!
# DL 238/2012 — ULS do Litoral Alentejano, E. P. E. (statutes, Anexo II), batch 007

## Articles formalized
* [anexo2] art. 5 (board: president + at most 4 vogais; two doctors and one nurse mandatory, each with at most
  three adjuntos; 3-year term renewable up to three consecutive renewals; holdover until replacement),
* [anexo2] art. 6 n.º 3 (delegation: competences of n.º 1 a) to o) cannot be delegated; p) to v) can, only to board
  members or other management staff),
* [anexo2] art. 14 (fiscal único: CMVM auditor first, ROC only when that is not adequate; 3-year cooling-off before,
  during and after the term; 3-year term renewable once; holdover),
* [anexo2] art. 16 (internal auditor: 5-year term, at most three renewals; at most three technical auditors;
  recruitment requirements and 3-year exclusion of former administrators; pay ≤ 85 % of a vogal's salary;
  plan due 15 December and report due 15 March),
* [anexo2] art. 18 (advisory council: 7 voting members, 8 when volunteers exist; board members and fiscal único
  may sit without vote; 3-year term),
* [anexo2] art. 20 (advisory council: at least one meeting a year; simple majority with casting vote; 5 business
  days' notice; quorum fallback one hour later),
* [anexo2] art. 23 (legal reserve ≥ 20 % of each year's results; may cover losses).

Triaged: [anexo2] art. 22 (list of planning instruments; organisational).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); the 20 % and 85 % tests are exact cross-multiplications.
* Art. 5 n.º 3: the two doctors and the nurse are board members ("dois dos seus membros"); the president may be one
  of them. Hence the board has at least 3 members (`board_at_least_three`), so at least 2 vogais when the president
  is not one of the three professionals.
* Art. 5 n.º 5 / art. 14 n.º 5 / art. 16 n.º 3: maximum continuous tenure = term × (1 + renewals): 12 years for a
  board member, 6 for the fiscal único, 20 for the internal auditor. Art. 16 counts renewals "consecutivas ou
  interpoladas"; art. 5 counts only consecutive ones, so after a break the board count restarts.
* Art. 14 n.º 2: the ROC limb is open only when choosing a CMVM-registered auditor "não se mostrar adequado"
  (a judgment input `cmvmAuditorAdequate`).
* Art. 14 n.º 4 / art. 16 n.º 6: "nos últimos três anos" counted in days on the `Date` calendar as the window
  [start − 3 years, start) by comparing year-shifted dates (same day and month three years earlier).
* Art. 20 n.º 2 "cinco dias úteis": counted as business days strictly between the convocation date and the meeting
  date; weekends excluded via `Date.weekday`, holidays a parameter.
* Art. 20 n.º 1 "maioria simples ... voto de qualidade": more votes for than against, ties decided by the president.
  Art. 20 n.º 3 "maioria dos votos dos membros presentes" (second call) read as more than half of the members
  present; the two rules differ when members abstain (`second_call_stricter_than_simple_majority`). Note, not a finding:
  n.º 3 is a special rule for the quorumless second call.
* Art. 23 n.º 2: the 20 % floor applies to a positive result; a loss allocates nothing.

## Notes (not findings)
* Art. 16 n.º 14 says "pessoal do hospital" in a ULS statute: leftover wording, read as the ULS's staff.
* Art. 18 n.º 1 b) "unidade territorial definidas": agreement slip, no effect.
* Art. 18 n.º 1 c) names the ARS do Alentejo; whether that body still exists is outside this batch.
* Art. 16 n.º 10 caps the auditor's pay by the vogal's salary; by `board_at_least_three` at least one vogal always
  exists, so the reference salary is never undefined.

## Findings
None.

## Left out
Art. 6 n.º 1 and n.º 2 (competence lists, only used to define the delegable set); art. 14 n.º 1, 3, 8; art. 16
n.º 1, 2, 7, 8, 11, 13 (functions, reporting lines); art. 18 n.º 2 and 5; art. 20 n.º 4.
-/

namespace Law.Acts.DL_238_2012.P007

open Law

/-! ## Shared helpers -/

/-- The same calendar date `k` years earlier (day and month kept). -/
def yearsBefore (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩

/-- The same calendar date `k` years later (day and month kept). -/
def yearsAfter (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Maximum continuous tenure, in years, of a term of `term` years renewable `renewals` times. -/
def maxTenure (term renewals : Nat) : Nat := term * (1 + renewals)

/-! ## Art. 5 — board of directors -/

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 1 (vigor 1900-01-01). Maximum number of vogais besides the president. -/
def maxVogais : Nat := 4

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 3 (vigor 1900-01-01). Maximum adjuntos for each clinical/nursing director. -/
def maxAdjuntos : Nat := 3

/-- A board as appointed: number of vogais, number of members who are doctors directing primary and hospital care,
whether a nurse member directs nursing, adjuntos of each director, and whether the members meet the EGP requirements
and have business-management experience (art. 5 n.º 2, judgment inputs). -/
structure Board where
  vogais : Nat
  clinicalDirectorDoctors : Nat
  nursingDirectorNurse : Bool
  adjuntos : List Nat
  egpRequirements : Bool
  managementExperience : Bool

/-- Total board members (president + vogais). -/
def Board.size (b : Board) : Nat := 1 + b.vogais

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 1–3 (vigor 1900-01-01). Lawful composition: president and at most 4
vogais; exactly two doctor members directing primary and hospital care and a nurse member directing nursing, all
among the members; each director has at most three adjuntos; members meet the EGP requirements and have management
experience. -/
def boardValid (b : Board) : Bool :=
  decide (b.vogais ≤ maxVogais) &&
  decide (b.clinicalDirectorDoctors = 2) && b.nursingDirectorNurse &&
  decide (b.clinicalDirectorDoctors + 1 ≤ b.size) &&
  decide (b.adjuntos.length ≤ 3) && b.adjuntos.all (· ≤ maxAdjuntos) &&
  b.egpRequirements && b.managementExperience

/-- A lawful board has between 3 and 5 members: the three mandatory professionals force at least three. -/
theorem board_at_least_three (b : Board) (h : boardValid b = true) : 3 ≤ b.size ∧ b.size ≤ 5 := by
  simp [boardValid, Board.size, maxVogais] at h ⊢
  omega

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Term of office of board members, in years. -/
def boardTermYears : Nat := 3

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Maximum consecutive renewals. -/
def boardMaxRenewals : Nat := 3

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). A further renewal is allowed when the member has
had fewer than three consecutive renewals. -/
def boardMayRenew (consecutiveRenewals : Nat) : Bool := decide (consecutiveRenewals < boardMaxRenewals)

/-- Source: DL 238/2012 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). A member whose term expired stays in office until
the successor is designated, unless they resigned. -/
def boardStillInOffice (termExpired successorDesignated resigned : Bool) : Bool :=
  !resigned && (!termExpired || !successorDesignated)

/-- Continuous board tenure is capped at 12 years (3-year term, three consecutive renewals). -/
theorem board_max_tenure : maxTenure boardTermYears boardMaxRenewals = 12 := by decide

/-! ## Art. 6 n.º 3 — delegation of board competences -/

/-- The 22 lettered competences of art. 6 n.º 1, a) = 0 … v) = 21. -/
abbrev Competence := Fin 22

/-- Who receives a delegation. -/
inductive Delegate | boardMember | managementStaff | other
  deriving DecidableEq, Repr

/-- Source: DL 238/2012 [anexo2] art. 6 n.º 3 (vigor 1900-01-01). A delegation is lawful when the competence is not
among a) to o) of n.º 1, the delegate is a board member or other management staff, and the minutes set its limits
and conditions. Competences of n.º 2 and outside n.º 1 are not covered by this function. -/
def delegationValid (c : Competence) (d : Delegate) (limitsInMinutes : Bool) : Bool :=
  decide (14 < c.val) && decide (d ≠ .other) && limitsInMinutes

/-- Exactly 7 of the 22 competences of n.º 1 (p) to v)) can be delegated. -/
theorem delegable_count :
    ((List.finRange 22).filter (fun c => delegationValid c .boardMember true)).length = 7 := by decide

/-! ## Art. 14 — fiscal único -/

/-- Pool from which the fiscal único is chosen. -/
inductive AuditorPool | cmvmAuditor | roc | none
  deriving DecidableEq, Repr

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 2 (vigor 1900-01-01). A CMVM-registered auditor is always eligible; a
ROC (or ROC firm on the OROC list) only when choosing a CMVM auditor is not adequate. -/
def fiscalPoolEligible (p : AuditorPool) (cmvmAuditorAdequate : Bool) : Bool :=
  match p with
  | .cmvmAuditor => true
  | .roc => !cmvmAuditorAdequate
  | .none => false

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 4 (vigor 1900-01-01). Cooling-off period in years, before and after. -/
def fiscalCoolingYears : Nat := 3

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 4 (vigor 1900-01-01). Paid work for the ULS or its private participated
entities on date `w` is barred when it falls in the three years before the start of functions, during the term, or
in the three years after its end. -/
def fiscalWorkBarred (start finish w : Date) : Bool :=
  decide (yearsBefore start fiscalCoolingYears ≤ w) && decide (w ≤ yearsAfter finish fiscalCoolingYears)

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 5 (vigor 1900-01-01). Term of the fiscal único, in years. -/
def fiscalTermYears : Nat := 3

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 5 (vigor 1900-01-01). Renewable only once. -/
def fiscalMayRenew (renewals : Nat) : Bool := decide (renewals < 1)

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 7 (vigor 1900-01-01). After the term ends the fiscal único stays in
office until a successor is designated or the minister declares the end of functions. -/
def fiscalStillInOffice (termEnded successorDesignated ministerialCessation : Bool) : Bool :=
  !termEnded || (!successorDesignated && !ministerialCessation)

/-- Source: DL 238/2012 [anexo2] art. 14 n.º 2 and n.º 6 (vigor 1900-01-01). The alternate is subject to the same
rules: both incumbent and alternate must come from an eligible pool. -/
def fiscalPairEligible (incumbent alternate : AuditorPool) (cmvmAuditorAdequate : Bool) : Bool :=
  fiscalPoolEligible incumbent cmvmAuditorAdequate && fiscalPoolEligible alternate cmvmAuditorAdequate

/-- The ROC limb is never open when a CMVM auditor is adequate. -/
theorem roc_only_subsidiary : fiscalPoolEligible .roc true = false := rfl

/-- The fiscal único serves at most 6 continuous years, half the board's 12. -/
theorem fiscal_max_tenure :
    maxTenure fiscalTermYears 1 = 6 ∧ 2 * maxTenure fiscalTermYears 1 = maxTenure boardTermYears boardMaxRenewals := by
  decide

/-! ## Art. 16 — internal audit service -/

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). Term of the internal auditor, in years. -/
def auditorTermYears : Nat := 5

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). Renewals allowed, consecutive or not. -/
def auditorMaxRenewals : Nat := 3

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). A renewal is allowed when fewer than three
renewals (consecutive or interpolated) have occurred. -/
def auditorMayRenew (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < auditorMaxRenewals)

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 3 (vigor 1900-01-01). At most three technical auditors support him. -/
def auditTeamValid (technicians : Nat) : Bool := decide (technicians ≤ 3)

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 4–6 (vigor 1900-01-01). Recruitment of the internal auditor:
qualification and experience in audit, registration with the national internal-audit body, no administration
functions in the ULS in the three years before recruitment (`lastAdminEnd`, if any), and no other legal
incompatibility (CSC art. 414.º-A, an input). -/
def auditorRecruitable (qualified registered : Bool) (lastAdminEnd : Option Date) (recruitment : Date)
    (otherIncompatibility : Bool) : Bool :=
  qualified && registered && !otherIncompatibility &&
  match lastAdminEnd with
  | none => true
  | some e => decide (e < yearsBefore recruitment 3)

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 5–6 (vigor 1900-01-01). Recruitment of a technician of the service:
suitable degree, no administration functions in the ULS in the last three years, no other incompatibility. -/
def technicianRecruitable (degree : Bool) (lastAdminEnd : Option Date) (recruitment : Date)
    (otherIncompatibility : Bool) : Bool :=
  degree && !otherIncompatibility &&
  match lastAdminEnd with
  | none => true
  | some e => decide (e < yearsBefore recruitment 3)

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 10 (vigor 1900-01-01). Pay cap: the auditor's gross monthly pay,
supplements included, may not exceed 85 % of the gross monthly salary set for a vogal. -/
def auditorPayValid (vogalSalary auditorPay : Cents) : Bool :=
  decide (auditorPay * 100000 ≤ scaled vogalSalary 85000)

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 9 (vigor 1900-01-01). Non-renewal or early termination requires a
reasoned board decision preceded by communication to the health minister (or delegate). -/
def auditorTerminationValid (reasonedDecision priorCommunication : Bool) : Bool :=
  reasonedDecision && priorCommunication

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 12 (vigor 1900-01-01). Deadline for approving and submitting the annual
audit plan (15 December of year `y`). -/
def auditPlanDeadline (y : Nat) : Date := ⟨y, 12, 15⟩

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 12 (vigor 1900-01-01). Deadline for the annual audit report (15 March
of year `y`). -/
def auditReportDeadline (y : Nat) : Date := ⟨y, 3, 15⟩

/-- Source: DL 238/2012 [anexo2] art. 16 n.º 12 (vigor 1900-01-01). Submission on `d` is timely for year `y`. -/
def auditSubmissionTimely (isPlan : Bool) (y : Nat) (d : Date) : Bool :=
  decide (d ≤ (if isPlan then auditPlanDeadline y else auditReportDeadline y))

/-- The internal auditor may serve up to 20 years, the longest tenure in these statutes. -/
theorem auditor_max_tenure :
    maxTenure auditorTermYears auditorMaxRenewals = 20 ∧
    maxTenure boardTermYears boardMaxRenewals < maxTenure auditorTermYears auditorMaxRenewals := by decide

/-- The pay cap is monotone in the vogal's salary. -/
theorem auditorPay_monotone (s s' p : Cents) (hs : s ≤ s') (h : auditorPayValid s p = true) :
    auditorPayValid s' p = true := by
  simp only [auditorPayValid, scaled, decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- A former administrator whose functions ended exactly three years before recruitment day is still excluded
(the window includes the boundary day). -/
theorem admin_boundary_excluded :
    auditorRecruitable true true (some ⟨2020, 6, 1⟩) ⟨2023, 6, 1⟩ false = false ∧
    auditorRecruitable true true (some ⟨2020, 5, 31⟩) ⟨2023, 6, 1⟩ false = true := by decide

/-! ## Art. 18 — advisory council composition -/

/-- Source: DL 238/2012 [anexo2] art. 18 n.º 1 (vigor 1900-01-01). Voting members: one each for a) to e), one
volunteer representative for f) only when volunteers exist, and two health professionals for g). -/
def councilSize (volunteersExist : Bool) : Nat := 5 + (if volunteersExist then 1 else 0) + 2

/-- Source: DL 238/2012 [anexo2] art. 18 n.º 3 (vigor 1900-01-01). Board members and the fiscal único may sit on the
council but do not vote. -/
def councilMemberVotes (isBoardOrFiscal : Bool) : Bool := !isBoardOrFiscal

/-- Source: DL 238/2012 [anexo2] art. 18 n.º 1 g) (vigor 1900-01-01). The two health professionals must have no
link to the ULS and be designated by the board. -/
def healthProfessionalSeatValid (linkedToULS designatedByBoard : Bool) : Bool :=
  !linkedToULS && designatedByBoard

/-- Source: DL 238/2012 [anexo2] art. 18 n.º 4 (vigor 1900-01-01). Term of advisory-council members, in years
(designating entities may replace them at any time). -/
def councilTermYears : Nat := 3

/-- The council has 7 or 8 voting members; with 8 a tie is possible, so the casting vote of art. 20 n.º 1 matters. -/
theorem councilSize_cases : councilSize false = 7 ∧ councilSize true = 8 := by decide

/-! ## Art. 20 — advisory council functioning -/

/-- Source: DL 238/2012 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). At least one meeting per year. -/
def meetingsSufficient (meetingsInYear : Nat) : Bool := decide (1 ≤ meetingsInYear)

/-- Source: DL 238/2012 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). Simple majority (more for than against); a tie is
decided by the president's casting vote. -/
def simpleMajorityPasses (forV against : Nat) (presidentFor : Bool) : Bool :=
  decide (against < forV) || (decide (forV = against) && presidentFor)

/-- Source: DL 238/2012 [anexo2] art. 20 n.º 3 (vigor 1900-01-01). At the second call (one hour later, no quorum)
the council decides by a majority of the votes of the members present: more than half of those present. -/
def secondCallPasses (forV present : Nat) : Bool := decide (present < 2 * forV)

/-- Source: DL 238/2012 [anexo2] art. 20 n.º 3 (vigor 1900-01-01). A meeting without quorum at the set time takes
place one hour later (minutes after midnight). -/
def secondCallTime (setTimeMinutes : Nat) : Nat := setTimeMinutes + 60

/-- Business day: Monday to Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- Business days strictly between the convocation and the meeting. -/
def businessDaysBetween (holiday : Date → Bool) (conv meeting : Date) : Nat :=
  let s := conv.toDays
  ((List.range (meeting.toDays - s - 1)).filter
    (fun i => isBusinessDay holiday (Date.ofDays (s + 1 + i)))).length

/-- Source: DL 238/2012 [anexo2] art. 20 n.º 2 (vigor 1900-01-01). The convocation must be sent at least five
business days in advance and state date, time, place and agenda. -/
def convocationValid (holiday : Date → Bool) (conv meeting : Date) (statesDateTimePlaceAgenda : Bool) : Bool :=
  decide (5 ≤ businessDaysBetween holiday conv meeting) && statesDateTimePlaceAgenda

/-- A week's notice is not always enough: convening on Monday 2026-12-07 for Monday 2026-12-14 leaves only four
business days in between; the following Tuesday works (no holidays assumed). -/
theorem one_week_notice_insufficient :
    convocationValid (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 14⟩ true = false ∧
    convocationValid (fun _ => false) ⟨2026, 12, 7⟩ ⟨2026, 12, 15⟩ true = true := by decide

/-- With abstentions the second-call rule is stricter: 3 for, 2 against, 2 abstaining out of 7 present passes by
simple majority but not by a majority of those present. -/
theorem second_call_stricter_than_simple_majority :
    simpleMajorityPasses 3 2 false = true ∧ secondCallPasses 3 7 = false := by decide

/-- Whenever the second-call majority is reached (and no one votes twice), simple majority is reached too. -/
theorem second_call_implies_simple (forV against present : Nat) (hp : forV + against ≤ present)
    (h : secondCallPasses forV present = true) (pf : Bool) : simpleMajorityPasses forV against pf = true := by
  simp only [secondCallPasses, simpleMajorityPasses, decide_eq_true_eq] at *
  have : against < forV := by omega
  simp [this]

/-! ## Art. 23 — reserves -/

/-- Source: DL 238/2012 [anexo2] art. 23 n.º 2 (vigor 1900-01-01). Minimum share of the year's results for the
legal reserve, in milli-percent (20 %). -/
def legalReserveRate : Rate := 20000

/-- Source: DL 238/2012 [anexo2] art. 23 n.º 2 (vigor 1900-01-01). The allocation to the legal reserve is lawful
when it is at least 20 % of a positive result; a loss requires no allocation. -/
def legalReserveValid (result allocation : Cents) : Bool :=
  decide (result ≤ 0) || decide (scaled result legalReserveRate ≤ allocation * 100000)

/-- Source: DL 238/2012 [anexo2] art. 23 n.º 3 (vigor 1900-01-01). The legal reserve may be used to cover a loss of
the year, up to the reserve balance. -/
def reserveCoverOfLoss (reserve result : Cents) : Cents :=
  if result < 0 then min reserve (-result) else 0

/-- Allocating the whole result (or more) always satisfies the floor. -/
theorem full_allocation_valid (r a : Cents) (h : r ≤ a) : legalReserveValid r a = true := by
  simp only [legalReserveValid, scaled, legalReserveRate, Bool.or_eq_true, decide_eq_true_eq]
  unfold Cents at *
  omega

end Law.Acts.DL_238_2012.P007
