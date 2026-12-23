import Law.Common

/-!
# DL 233/2005 — Statutes of hospitals E.P.E. (Anexo II) and ULS E.P.E. (Anexo III), batch 007

## Validity
DL 18/2017 art. 39 c) revoked DL 233/2005, «com exceção dos n.os 1 e 2 do artigo 1.º», with effect
from 2017-01-01 (art. 40). Anexos II and III are therefore revoked, although the DB still prints
them as in force, and this module formalizes the text before the revocation. The board members and
fiscais únicos in office stayed on under art. 37. DL 52/2022 art. 105 d) later revoked DL 18/2017,
which does not bring DL 233/2005 back (Código Civil art. 7 n.º 4).

## Articles formalized
* Anexo II: arts. 6 (board composition, eligibility, 3-year mandate, ≤ 3 consecutive renewals, holdover),
  7 (non-delegable powers a)–j)), 13 (clinical director's paid medical activity, 50 % cap),
  15 (fiscal único: designation pool, 3-year cooling-off before and after, mandate renewable once, holdover),
  17 (internal auditor: 5-year term, ≤ 3 renewals in total, ≤ 3 technicians, eligibility, 85 % pay cap,
  15 December / 15 March deadlines, non-renewal procedure), 18 (consultative council size, voting members,
  3-year mandate), 20 (council functioning: annual meeting, 5 working days' notice, simple majority with
  casting vote, second call one hour later), 23 (legal reserve ≥ 20 % of the year's results).
* Anexo III: arts. 6, 7 (non-delegable a)–m)), 13, 15, 17, 19, 21, 25 — the ULS counterparts.
* Triaged: Anexo II art. 22 and Anexo III art. 24 (list of forecasting instruments, nothing to decide).

## Modelling choices and readings
* Judgment inputs ("experiência de gestão", "quando tal não se mostrar adequado", "comprovado interesse para o
  serviço", quorum at first call, the Estatuto do Gestor Público requirements) are `Bool` inputs.
* Art. 6 Anexo II: "sendo um dos membros o diretor clínico e outro o enfermeiro-diretor" read as exactly one of
  each, held by two distinct members (any of them, the president included).
* Art. 6 Anexo III n.º 1 "incluindo até dois diretores-clínicos e um enfermeiro-diretor": main reading lets
  "até" govern both (0–2 clinical directors, 0–1 nurse director); `a3_board_no_directors_ok` shows that this
  reading admits a board with neither, which Anexo II forbids. The alternative (exactly one nurse director) is
  `boardValidA3Strict`.
* Art. 13: the weekly-hours reference for "calculada em função do número de horas semanais" is not stated;
  it is a parameter `fullHours`. Pay is `base * hours / fullHours` (integer floor), capped at 50 % of the
  management pay (floor of half).
* Arts. 15 / 17: "três anos" windows counted on calendar anniversaries (`minusYears` / `plusYears`, no
  29 February normalisation). Holding paid activity at any date inside the window bars designation.
* Art. 17 n.º 12: "até 15 de dezembro e 15 de março de cada ano" — filing on or before that day of the
  filing year; which plan/report year is meant is not stated and is not modelled.
* Arts. 20 / 21 n.º 3: "maioria dos votos dos membros presentes" at second call. Main reading: more yes than
  no among those present (as at first call, casting vote kept); alternative: yes > half of those present.
  `second_call_readings_differ` gives a case where they part (abstentions). Working days are an input count.
* Art. 23 / 25: the ≥ 20 % allocation applies to positive results; for a loss nothing is required.

## Notes (not findings)
* Board renewals are capped only when "consecutivas" (art. 6 n.º 4), whereas the auditor's are capped
  "consecutivas ou interpoladas" (art. 17 n.º 3): `board_gap_resets_count` shows a board member may serve again
  after a break. A drafting choice, noted only.
* Art. 7: Anexo II alínea l) (monitoring the hospital's activity) is delegable, while its Anexo III counterpart
  m) is not (`monitoring_delegable_a2_not_a3`). The annexes are different entity types; not a finding.
* Art. 20 n.º 3 sets no minimum attendance at second call: one member present can deliberate
  (`second_call_single_member`). This is the usual second-call design; noted only.
* Art. 15 n.º 6 (suplente follows the same rules) is covered by applying the same definitions to the suplente.
* Art. 13 n.º 2 Anexo II is revoked; Anexo II n.ºs 3–6 correspond to Anexo III n.ºs 2–5.

## Findings
None.

## Left out
Lists of competences of the board (art. 7 n.º 1 / n.º 2) and of the audit service (art. 17 n.ºs 1, 2, 11, 13,
14) beyond the delegation rule; remuneration of the fiscal único (fixed by despacho); art. 23 n.º 4–5.
-/

namespace Law.Acts.DL_233_2005.P007

open Law

/-! ## Calendar helpers -/

/-- Same calendar day `k` years earlier (no 29 February normalisation). -/
def minusYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩
/-- Same calendar day `k` years later (no 29 February normalisation). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 6 — board composition and mandate -/

/-- Shape of a board of directors. -/
structure Board where
  vogais : Nat
  clinicalDirectors : Nat
  nurseDirectors : Nat
  deriving DecidableEq, Repr

/-- Members of the board: president plus vogais. -/
def Board.members (b : Board) : Nat := 1 + b.vogais

/-- Source: DL 233/2005 [anexo2] art. 6 n.º 1 (vigor 2012-12-01). President plus at most four vogais; exactly one clinical director and one nurse director, held by two distinct members. -/
def boardValidA2 (b : Board) : Bool :=
  b.vogais ≤ 4 && b.clinicalDirectors == 1 && b.nurseDirectors == 1 &&
  b.clinicalDirectors + b.nurseDirectors ≤ b.members

/-- Source: DL 233/2005 [anexo3] art. 6 n.º 1 (vigor 2015-01-31). President plus at most four vogais, including up to two clinical directors and up to one nurse director (main reading). -/
def boardValidA3 (b : Board) : Bool :=
  b.vogais ≤ 4 && b.clinicalDirectors ≤ 2 && b.nurseDirectors ≤ 1 &&
  b.clinicalDirectors + b.nurseDirectors ≤ b.members

/-- Source: DL 233/2005 [anexo3] art. 6 n.º 1 (vigor 2015-01-31). Alternative reading: up to two clinical directors and exactly one nurse director. -/
def boardValidA3Strict (b : Board) : Bool :=
  b.vogais ≤ 4 && b.clinicalDirectors ≤ 2 && b.nurseDirectors == 1 &&
  b.clinicalDirectors + b.nurseDirectors ≤ b.members

/-- Role a board candidate is designated to. -/
inductive Role | president | vogal | clinicalDirector | nurseDirector
  deriving DecidableEq, Repr

/-- Facts about a candidate for the board. -/
structure Candidate where
  meetsGestorPublicoReqs : Bool
  hasBusinessMgmtExperience : Bool
  isPhysician : Bool
  isNurse : Bool

/-- Source: DL 233/2005 [anexo2] art. 6 n.º 2 (vigor 2012-12-01). Eligibility: Gestor Público requirements, business-management experience, clinical director a physician, nurse director a nurse. -/
def eligibleA2 (r : Role) (c : Candidate) : Bool :=
  c.meetsGestorPublicoReqs && c.hasBusinessMgmtExperience &&
  (match r with
   | .clinicalDirector => c.isPhysician
   | .nurseDirector => c.isNurse
   | _ => true)

/-- Source: DL 233/2005 [anexo3] art. 6 n.º 2 (vigor 2015-01-31). Same eligibility rule for ULS boards. -/
def eligibleA3 (r : Role) (c : Candidate) : Bool := eligibleA2 r c

/-- Source: DL 233/2005 [anexo2] art. 6 n.º 4 (vigor 2012-12-01). Mandate of three years. -/
def boardTermYears : Nat := 3
/-- Source: DL 233/2005 [anexo2] art. 6 n.º 4 (vigor 2012-12-01). At most three consecutive renewals. -/
def boardMaxConsecutiveRenewals : Nat := 3

/-- Source: DL 233/2005 [anexo2] art. 6 n.º 4 (vigor 2012-12-01). A further renewal is allowed iff fewer than three consecutive renewals have already taken place (a break resets the count). -/
def boardRenewalAllowedA2 (consecutiveRenewalsSoFar : Nat) : Bool :=
  consecutiveRenewalsSoFar < boardMaxConsecutiveRenewals

/-- Source: DL 233/2005 [anexo3] art. 6 n.º 4 (vigor 2015-01-31). Same renewal rule for ULS boards. -/
def boardRenewalAllowedA3 (consecutiveRenewalsSoFar : Nat) : Bool :=
  boardRenewalAllowedA2 consecutiveRenewalsSoFar

/-- Source: DL 233/2005 [anexo2] art. 6 n.º 4 (vigor 2012-12-01). Holdover: a member stays in office after the term until successors are designated, unless they resigned. -/
def boardInOffice (termExpired successorDesignated resigned : Bool) : Bool :=
  !resigned && (!termExpired || !successorDesignated)

/-- Longest unbroken run of consecutive years on the board: the first term plus three renewals. -/
theorem board_max_consecutive_years :
    boardTermYears * (1 + boardMaxConsecutiveRenewals) = 12 ∧
    boardRenewalAllowedA2 2 = true ∧ boardRenewalAllowedA2 3 = false := by decide

/-- After a break (consecutive count back to 0), a fresh run of renewals is allowed again. -/
theorem board_gap_resets_count : ∀ k, k ≥ 3 → boardRenewalAllowedA2 k = false ∧ boardRenewalAllowedA2 0 = true := by
  intro k hk; simp [boardRenewalAllowedA2, boardMaxConsecutiveRenewals]; omega

theorem board_holdover (r : Bool) : boardInOffice true false r = !r := by cases r <;> rfl

/-- Anexo II board sizes: between two and five members. -/
theorem a2_board_size : ∀ b, boardValidA2 b = true → 2 ≤ b.members ∧ b.members ≤ 5 := by
  intro b h
  simp [boardValidA2, Board.members] at h ⊢
  omega

/-- Main reading of Anexo III admits a board with no clinical and no nurse director; Anexo II never does. -/
theorem a3_board_no_directors_ok :
    boardValidA3 ⟨0, 0, 0⟩ = true ∧ boardValidA2 ⟨0, 0, 0⟩ = false ∧
    boardValidA3Strict ⟨0, 0, 0⟩ = false := by decide

/-- Every Anexo II–shaped board is also valid under both Anexo III readings. -/
theorem a2_board_valid_a3 : ∀ b, boardValidA2 b = true → boardValidA3Strict b = true ∧ boardValidA3 b = true := by
  intro b h
  simp [boardValidA2, boardValidA3Strict, boardValidA3, Board.members] at h ⊢
  omega

/-! ## Art. 7 — non-delegable powers -/

/-- Alíneas of art. 7 n.º 1, Anexo II (Portuguese lettering skips k). -/
inductive PowerA2 | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s
  deriving DecidableEq, Repr

def PowerA2.all : List PowerA2 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q, .r, .s]

/-- Source: DL 233/2005 [anexo2] art. 7 n.º 3 (vigor 1900-01-01). Powers in alíneas a) to j) of n.º 1 cannot be delegated; the rest can. -/
def delegableA2 : PowerA2 → Bool
  | .a | .b | .c | .d | .e | .f | .g | .h | .i | .j => false
  | _ => true

/-- Source: DL 233/2005 [anexo2] art. 7 n.º 3 (vigor 1900-01-01). A delegation is valid iff the power is delegable, the delegate is a board member or direction/management staff, and limits and conditions are set in the minutes. -/
def delegationValidA2 (pw : PowerA2) (delegateIsMemberOrManager limitsInMinutes : Bool) : Bool :=
  delegableA2 pw && delegateIsMemberOrManager && limitsInMinutes

/-- Alíneas of art. 7 n.º 1, Anexo III. -/
inductive PowerA3 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t
  deriving DecidableEq, Repr

def PowerA3.all : List PowerA3 :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q, .r, .s, .t]

/-- Source: DL 233/2005 [anexo3] art. 7 n.º 3 (vigor 2015-01-31). Powers in alíneas a) to m) of n.º 1 cannot be delegated; the rest can. -/
def delegableA3 : PowerA3 → Bool
  | .a | .b | .c | .d | .e | .f | .g | .h | .i | .j | .k | .l | .m => false
  | _ => true

/-- Source: DL 233/2005 [anexo3] art. 7 n.º 3 (vigor 2015-01-31). Validity of a delegation in a ULS. -/
def delegationValidA3 (pw : PowerA3) (delegateIsMemberOrManager limitsInMinutes : Bool) : Bool :=
  delegableA3 pw && delegateIsMemberOrManager && limitsInMinutes

/-- 10 of 18 powers are reserved in Anexo II, 13 of 20 in Anexo III. -/
theorem reserved_counts :
    (PowerA2.all.filter (fun pw => !delegableA2 pw)).length = 10 ∧ PowerA2.all.length = 18 ∧
    (PowerA3.all.filter (fun pw => !delegableA3 pw)).length = 13 ∧ PowerA3.all.length = 20 := by decide

/-- Monitoring/evaluating the entity's activity: delegable in Anexo II (l), reserved in Anexo III (m);
complaints from users: delegable in Anexo II (m), delegable in Anexo III (n). -/
theorem monitoring_delegable_a2_not_a3 :
    delegableA2 .l = true ∧ delegableA3 .m = false ∧ delegableA2 .m = true ∧ delegableA3 .n = true := by decide

/-! ## Art. 13 — clinical director's paid medical activity -/

/-- Source: DL 233/2005 [anexo2] art. 13 n.º 3 (vigor 2015-09-01). Paid clinical activity allowed only in the same establishment, with a joint Finance/Health despacho (n.º 6: on request and with proven service interest). -/
def clinicalActivityAllowedA2 (sameEstablishment authorizedByDespacho requested serviceInterestProven : Bool) : Bool :=
  sameEstablishment && authorizedByDespacho && requested && serviceInterestProven

/-- Source: DL 233/2005 [anexo2] art. 13 n.º 4 (vigor 2015-09-01). Base for the clinical pay: the origin category's pay, or (n.º 5) the first position of assistente graduado if not in the medical career. -/
def clinicalPayBase (inMedicalCareer : Bool) (originCategoryPay assistenteGraduadoPos1 : Cents) : Cents :=
  if inMedicalCareer then originCategoryPay else assistenteGraduadoPos1

/-- Source: DL 233/2005 [anexo2] art. 13 n.º 5 (vigor 2015-09-01). Clinical pay: base pro rata the weekly hours actually worked, capped at 50 % of the management pay. -/
def clinicalPayA2 (inMedicalCareer : Bool) (originCategoryPay assistenteGraduadoPos1 mgmtPay : Cents)
    (hoursWorked fullHours : Nat) : Cents :=
  min (clinicalPayBase inMedicalCareer originCategoryPay assistenteGraduadoPos1 * hoursWorked / fullHours)
      (mgmtPay / 2)

/-- Source: DL 233/2005 [anexo3] art. 13 n.º 2 (vigor 2015-09-01). Same authorisation rule for ULS (n.º 5: request and proven interest). -/
def clinicalActivityAllowedA3 (sameEstablishment authorizedByDespacho requested serviceInterestProven : Bool) : Bool :=
  clinicalActivityAllowedA2 sameEstablishment authorizedByDespacho requested serviceInterestProven

/-- Source: DL 233/2005 [anexo3] art. 13 n.º 3 (vigor 2015-09-01). Same pay rule for ULS (n.º 4: assistente graduado base outside the career). -/
def clinicalPayA3 (inMedicalCareer : Bool) (originCategoryPay assistenteGraduadoPos1 mgmtPay : Cents)
    (hoursWorked fullHours : Nat) : Cents :=
  clinicalPayA2 inMedicalCareer originCategoryPay assistenteGraduadoPos1 mgmtPay hoursWorked fullHours

theorem clinical_pay_capped (cc : Bool) (o a m : Cents) (h f : Nat) :
    clinicalPayA2 cc o a m h f ≤ m / 2 := by
  unfold clinicalPayA2; exact Int.min_le_right _ _

theorem clinical_pay_monotone_hours (cc : Bool) (o a m : Cents) (h₁ h₂ f : Nat)
    (hb : 0 ≤ clinicalPayBase cc o a) (hh : h₁ ≤ h₂) :
    clinicalPayA2 cc o a m h₁ f ≤ clinicalPayA2 cc o a m h₂ f := by
  unfold clinicalPayA2
  have : clinicalPayBase cc o a * (h₁ : Int) ≤ clinicalPayBase cc o a * (h₂ : Int) :=
    Int.mul_le_mul_of_nonneg_left (by omega) hb
  by_cases hf : f = 0
  · subst hf; simp
  · have := Int.ediv_le_ediv (show (0 : Int) < (f : Int) by omega) this
    unfold Cents at *
    simp only [Int.min_def]; split <;> split <;> omega

/-! ## Art. 15 — fiscal único -/

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 2 (vigor 2012-12-01). Designation pool: a CMVM-registered auditor, or, where that is not adequate, a ROC/SROC on the Ordem's list. -/
def fiscalDesignableA2 (cmvmAuditor cmvmAdequate rocListed : Bool) : Bool :=
  cmvmAuditor || (!cmvmAdequate && rocListed)

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 4 (vigor 2012-12-01). Cooling-off before: no paid activity in the entity (or its private participated entities) in the three years before taking office. -/
def fiscalCoolingOffOkA2 (paidActivityDates : List Date) (start : Date) : Bool :=
  paidActivityDates.all (fun t => decide (t < minusYears start 3) || decide (start ≤ t))

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 4 (vigor 2012-12-01). Paid activity in the entity is barred from the start of the mandate until three years after it ends. -/
def fiscalPaidActivityBarredA2 (start termEnd t : Date) : Bool :=
  decide (start ≤ t) && decide (t ≤ plusYears termEnd 3)

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 5 (vigor 2012-12-01). Mandate of three years, renewable only once. -/
def fiscalRenewalAllowedA2 (renewalsSoFar : Nat) : Bool := renewalsSoFar < 1

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 7 (vigor 2012-12-01). After the mandate ends the fiscal único stays until a successor is designated or a ministerial declaration ends functions (n.º 6: same rules for the suplente). -/
def fiscalInOfficeA2 (termExpired successorDesignated ministerialCessation : Bool) : Bool :=
  !termExpired || (!successorDesignated && !ministerialCessation)

/-- Source: DL 233/2005 [anexo3] art. 15 n.º 2 (vigor 2015-01-31). Same designation pool for ULS. -/
def fiscalDesignableA3 (cmvmAuditor cmvmAdequate rocListed : Bool) : Bool :=
  fiscalDesignableA2 cmvmAuditor cmvmAdequate rocListed
/-- Source: DL 233/2005 [anexo3] art. 15 n.º 4 (vigor 2015-01-31). Same cooling-off for ULS. -/
def fiscalCoolingOffOkA3 (paidActivityDates : List Date) (start : Date) : Bool :=
  fiscalCoolingOffOkA2 paidActivityDates start
/-- Source: DL 233/2005 [anexo3] art. 15 n.º 5 (vigor 2015-01-31). Three years, renewable only once (n.º 7 holdover as in Anexo II). -/
def fiscalRenewalAllowedA3 (renewalsSoFar : Nat) : Bool := fiscalRenewalAllowedA2 renewalsSoFar

/-- Source: DL 233/2005 [anexo2] art. 15 n.º 5 (vigor 2012-12-01). Mandate length in years. -/
def fiscalTermYears : Nat := 3

/-- The fiscal único serves at most six years by term (3 + one renewal), half the board's twelve. -/
theorem fiscal_max_years :
    fiscalTermYears * 2 = 6 ∧ fiscalRenewalAllowedA2 0 = true ∧ fiscalRenewalAllowedA2 1 = false := by decide

/-- A ROC is only designable when a CMVM auditor is not adequate. -/
theorem roc_only_if_cmvm_inadequate : fiscalDesignableA2 false true true = false ∧
    fiscalDesignableA2 false false true = true := by decide

example : fiscalCoolingOffOkA2 [⟨2021, 6, 1⟩] ⟨2024, 1, 1⟩ = false := by decide
example : fiscalCoolingOffOkA2 [⟨2020, 12, 31⟩] ⟨2024, 1, 1⟩ = true := by decide

/-! ## Art. 17 — internal audit service -/

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 3 (vigor 2012-12-01). Auditor term of five years. -/
def auditorTermYears : Nat := 5

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 3 (vigor 2012-12-01). A renewal is allowed iff fewer than three renewals have occurred in total, consecutive or not. -/
def auditRenewalAllowedA2 (renewalsSoFar : Nat) : Bool := renewalsSoFar < 3

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 3 (vigor 2012-12-01). At most three technical auditors. -/
def auditStaffOk (technicians : Nat) : Bool := technicians ≤ 3

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 6 (vigor 2012-12-01). Recruitment of the auditor (n.º 4: qualification and registration) and of technicians (n.º 5: degree); nobody who held administration functions in the entity in the last three years or has another legal incompatibility. -/
def auditorRecruitableA2 (qualifiedExperienced registered : Bool) (adminDates : List Date)
    (recruitDate : Date) (otherIncompatibility : Bool) : Bool :=
  qualifiedExperienced && registered && !otherIncompatibility &&
  adminDates.all (fun t => decide (t < minusYears recruitDate 3) || decide (recruitDate ≤ t))

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 5 (vigor 2012-12-01). Technicians need a suitable degree and the same three-year bar. -/
def technicianRecruitableA2 (suitableDegree : Bool) (adminDates : List Date) (recruitDate : Date)
    (otherIncompatibility : Bool) : Bool :=
  suitableDegree && !otherIncompatibility &&
  adminDates.all (fun t => decide (t < minusYears recruitDate 3) || decide (recruitDate ≤ t))

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 10 (vigor 2012-12-01). Monthly gross pay with supplements ≤ 85 % of the vogal's monthly gross salary. -/
def auditorPayOkA2 (auditorPay vogalPay : Cents) : Bool := decide (100 * auditorPay ≤ 85 * vogalPay)

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 12 (vigor 2012-12-01). Audit plan due by 15 December, audit report by 15 March, of the filing year. -/
def auditPlanDeadline (y : Nat) : Date := ⟨y, 12, 15⟩
/-- Source: DL 233/2005 [anexo2] art. 17 n.º 12 (vigor 2012-12-01). Report deadline. -/
def auditReportDeadline (y : Nat) : Date := ⟨y, 3, 15⟩
/-- Source: DL 233/2005 [anexo2] art. 17 n.º 12 (vigor 2012-12-01). Filing on time. -/
def filedOnTime (deadline filed : Date) : Bool := decide (filed ≤ deadline)

/-- Source: DL 233/2005 [anexo2] art. 17 n.º 9 (vigor 2012-12-01). Non-renewal or early termination needs a reasoned board deliberation preceded by communication to the Health minister (or delegate). -/
def auditorTerminationValidA2 (reasonedDeliberation priorCommunication : Bool) : Bool :=
  reasonedDeliberation && priorCommunication

/-- Source: DL 233/2005 [anexo3] art. 17 n.º 3 (vigor 2015-01-31). Same term/renewal rule for ULS. -/
def auditRenewalAllowedA3 (renewalsSoFar : Nat) : Bool := auditRenewalAllowedA2 renewalsSoFar
/-- Source: DL 233/2005 [anexo3] art. 17 n.º 6 (vigor 2015-01-31). Same recruitment bar for ULS. -/
def auditorRecruitableA3 (q r : Bool) (adminDates : List Date) (d : Date) (oi : Bool) : Bool :=
  auditorRecruitableA2 q r adminDates d oi
/-- Source: DL 233/2005 [anexo3] art. 17 n.º 10 (vigor 2015-01-31). Same 85 % cap for ULS (n.º 12: same deadlines). -/
def auditorPayOkA3 (auditorPay vogalPay : Cents) : Bool := auditorPayOkA2 auditorPay vogalPay

/-- Total possible service as auditor: 5 × (1 + 3) = 20 years, gaps included. -/
theorem auditor_max_years :
    auditorTermYears * (1 + 3) = 20 ∧ auditRenewalAllowedA2 2 = true ∧ auditRenewalAllowedA2 3 = false := by decide

theorem auditor_pay_cap (a v : Int) : auditorPayOkA2 a v = true ↔ 20 * a ≤ 17 * v := by
  unfold auditorPayOkA2 Cents at *; simp only [decide_eq_true_eq]; omega

/-- The report deadline falls before the plan deadline in the same year. -/
theorem report_before_plan (y : Nat) : auditReportDeadline y < auditPlanDeadline y := by
  show y * 10000 + 3 * 100 + 15 < y * 10000 + 12 * 100 + 15; omega

/-! ## Arts. 18 / 19 — consultative council -/

/-- Source: DL 233/2005 [anexo2] art. 18 n.º 1 (vigor 1900-01-01). Voting members: president, one per municipality (one for a single hospital), ARS, users, workers, volunteers (if any), two outside health professionals. -/
def councilSizeA2 (municipalities : Nat) (hasVolunteers : Bool) : Nat :=
  1 + municipalities + 1 + 1 + 1 + (if hasVolunteers then 1 else 0) + 2

/-- Source: DL 233/2005 [anexo3] art. 19 n.º 1 (vigor 2015-01-31). ULS council: president, municipalities association, intermunicipal communities, ARS, users, schools, CPCJ, volunteers (if any), regional health delegate, two outside health professionals. -/
def councilSizeA3 (hasVolunteers : Bool) : Nat :=
  1 + 1 + 1 + 1 + 1 + 1 + 1 + (if hasVolunteers then 1 else 0) + 1 + 2

/-- Source: DL 233/2005 [anexo2] art. 18 n.º 3 (vigor 1900-01-01). Board members and the fiscal único may sit, without vote; the mandate is three years (n.º 4) and unpaid (n.º 5). -/
def councilMemberVotes (isBoardOrFiscal : Bool) : Bool := !isBoardOrFiscal

/-- Source: DL 233/2005 [anexo3] art. 19 n.º 4 (vigor 2015-01-31). Council mandate of three years, members replaceable at any time by whoever designated them (n.º 3: board/fiscal sit without vote). -/
def councilTermYears : Nat := 3

/-- Source: DL 233/2005 [anexo2] art. 18 n.º 4 (vigor 1900-01-01). A member's seat ends on expiry of the three-year term or replacement by the designating entity. -/
def councilSeatContinues (yearsServed : Nat) (replaced : Bool) : Bool :=
  decide (yearsServed < councilTermYears) && !replaced

theorem council_sizes :
    (∀ m v, m ≥ 1 → 7 ≤ councilSizeA2 m v) ∧ councilSizeA3 false = 10 ∧ councilSizeA3 true = 11 := by
  refine ⟨?_, by decide, by decide⟩
  intro m v hm; unfold councilSizeA2; split <;> omega

/-! ## Arts. 20 / 21 — functioning of the council -/

/-- Source: DL 233/2005 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). At least one meeting a year. -/
def meetingsOk (meetingsInYear : Nat) : Bool := decide (1 ≤ meetingsInYear)

/-- Source: DL 233/2005 [anexo2] art. 20 n.º 2 (vigor 1900-01-01). Notice of at least five working days, stating date, time, place and agenda. -/
def noticeValid (workingDaysNotice : Nat) (statesDateTimePlace statesAgenda : Bool) : Bool :=
  decide (5 ≤ workingDaysNotice) && statesDateTimePlace && statesAgenda

/-- Source: DL 233/2005 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). Simple majority with the president's casting vote on a tie. -/
def motionPasses (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  decide (no < yes) || (yes == no && presidentVotesYes)

/-- Source: DL 233/2005 [anexo2] art. 20 n.º 3 (vigor 1900-01-01). Without quorum at the stated time, the meeting is held one hour later and may deliberate whatever the attendance. -/
def mayDeliberate (quorumPresent : Bool) (minutesAfterStatedTime : Nat) (present : Nat) : Bool :=
  0 < present && (quorumPresent || decide (60 ≤ minutesAfterStatedTime))

/-- Alternative reading of "maioria dos votos dos membros presentes": yes votes above half of those present. -/
def secondCallPassesAlt (yes present : Nat) : Bool := decide (present < 2 * yes)

/-- Source: DL 233/2005 [anexo3] art. 21 n.º 1 (vigor 2015-01-31). Same majority and casting-vote rule for the ULS council (n.ºs 2–3: same notice and second call). -/
def motionPassesA3 (yes no : Nat) (presidentVotesYes : Bool) : Bool := motionPasses yes no presidentVotesYes

/-- Source: DL 233/2005 [anexo3] art. 21 n.º 3 (vigor 2015-01-31). Same second-call rule for the ULS council. -/
def mayDeliberateA3 (q : Bool) (mins present : Nat) : Bool := mayDeliberate q mins present

theorem second_call_single_member : mayDeliberate false 60 1 = true ∧ mayDeliberate false 59 1 = false := by decide

/-- With abstentions the two readings of n.º 3 part: 3 yes, 2 no, 2 abstaining of 7 present. -/
theorem second_call_readings_differ :
    motionPasses 3 2 false = true ∧ secondCallPassesAlt 3 7 = false := by decide

/-- On a tie the president's vote decides. -/
theorem casting_vote (n : Nat) : motionPasses n n true = true ∧ motionPasses n n false = false := by
  simp [motionPasses]

/-! ## Arts. 23 / 25 — reserves -/

/-- Source: DL 233/2005 [anexo2] art. 23 n.º 2 (vigor 1900-01-01). At least 20 % of a positive year's results go to the legal reserve (n.º 3: the reserve may cover losses). -/
def legalReserveAllocationOk (results allocation : Cents) : Bool :=
  if 0 < results then decide (20 * results ≤ 100 * allocation) else decide (0 ≤ allocation)

/-- Source: DL 233/2005 [anexo3] art. 25 n.º 2 (vigor 2015-01-31). Same 20 % floor for ULS. -/
def legalReserveAllocationOkA3 (results allocation : Cents) : Bool := legalReserveAllocationOk results allocation

theorem legal_reserve_fifth (r a : Int) (hr : 0 < r) :
    legalReserveAllocationOk r a = true ↔ r ≤ 5 * a := by
  unfold legalReserveAllocationOk Cents at *; simp only [hr, if_true, decide_eq_true_eq]; omega

end Law.Acts.DL_233_2005.P007
