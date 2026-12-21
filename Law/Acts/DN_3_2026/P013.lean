import Law.Common
import Law.Prazos.Counting

/-!
# DN 3/2026 (regulamento das provas e exames, anexo): basic-education final tests and equivalence tests, secondary
# exams (admission, registration, fees), call lists, reappreciation and complaints

## Articles formalized (all from the anexo)
10 (ModA call lists, 48 h), 17 (fees, basic education), 19 (admission to the final tests of basic education), 21 (call
lists, 48 h / 24 h), 22 (PLNM 85/15 weighting, 0-100 scale), 24 (automatic and requested reappreciation, € 25 deposit,
2 working days), 25 (complaint, 2 + 30 working days, refund), 27 (equivalence tests of the 1st and 2nd cycles), 28
(equivalence tests of the 3rd cycle), 30 (call lists), 33 (reappreciation of equivalence tests, € 25), 35 (request,
2 working days, no deposit for sum errors), 37 (complaint), 43 (ficha A, dyslexia and PEL), 45 (exceptional sitting in
the 2nd phase, 5 working days), 49 (internal students in secondary education, CIF ≥ 10 and CAF ≥ 8), 51 (online
registration, late registration, change of exam option), 52 (fees, secondary education), 55 (admission to national
exams, PLNM exam codes), 58 (call lists), 63 (request for reappreciation of exams), 65 (complaint about exams),
68 (scheduling of secondary equivalence tests), 70 (call lists).
Nothing triaged (the triage file is empty).

## Modelling choices and readings
* Money in cents (`Law.Cents`). Grades of basic education are levels 1-5 (`Nat`); the 1st-cycle "menção Insuficiente"
  is modelled as a failing result (`passed = false`). Secondary grades are valores 0-20. Test scores are 0-100.
* Times for call lists are absolute hours (`Nat`); a list is in time when posted at least 48 h (24 h for tests on the
  first day of the phase calendar) before the start. Art. 10 (ModA) has no 24 h relaxation (`modA_no_first_day_relief`).
* Working-day periods use `Law.Prazos.addC` over day numbers (`Date.toDays`) with a calendar `biz : Nat → Bool`.
  "Nos dois dias úteis seguintes ao da afixação" ends on `addC biz afixacao 2`. The 30 working days "contados a partir
  da data da apresentação" are counted excluding the day of presentation (`addC biz apresentacao 30`). "No próprio dia
  da entrega ou no dia útil seguinte" is `≤ addC biz entrega 1`. The end of the consultation period of art. 34 n.º 3
  and art. 62 n.º 3 (not in this batch) is an input.
* Art. 17 n.º 3: the € 20 "pagamento único" for late registration is read as replacing the € 10 of n.º 2
  (`fee17_replace`); the cumulative reading is `fee17_cumulative`; they differ only for late out-of-schooling
  self-proposed students (`fee17_readings_differ`).
* Art. 52: a fee is `Option Cents`; `none` where the article fixes no amount (see notes). The exemptions of n.ºs 1 and 2
  require registration "dentro dos prazos"; for a late student in an exempt category no propina amount is fixed, so the
  propina is 0 and only the € 25 supplement of n.º 7 is due ("acrescido da propina ... quando aplicável").
* Art. 19 n.º 2 a)-d): "três disciplinas" in b) and "quatro disciplinas" in c) are read as exactly three / four
  subjects below level 3; d) "três ou mais". Two readings of d) "sem prejuízo do referido nas alíneas anteriores":
  literal (d) is an independent ground, `excludedLiteral`) and protective (the exception of c) also carves out of d),
  `excludedProtective`).
* Art. 43: "o mais precocemente possível (até ao final do 2.º ciclo)" is modelled as the school year in which the
  intervention started being ≤ 6; judgment requirements (fundamentação, evidências) are `Bool` inputs.
* Art. 45 n.º 1: "motivos graves, de saúde ou outros que lhes não sejam imputáveis" and the director's case-by-case
  authorization are `Bool` inputs; the 5 working days of n.º 2 are counted from the day after the missed test.
* Art. 68 n.º 1 "até um mês antes": the publication date must be on or before the same calendar day one month before
  the start (day clamped to the length of the month).
* Deposit refunds: art. 24 n.º 6 / 25 n.º 9 (and 33/37, 63/65) combined: refunded iff the reappreciation raised the
  grade, or the complaint did (after an unsuccessful reappreciation). Art. 24 n.º 6 says that otherwise the deposit
  becomes school revenue after the reappreciation; art. 25 n.º 9 keeps it in custody for the complaint, read as the
  special rule.

## Findings
* `art19_b_implies_d`, `art19_c_implies_d`, `art19_c_exception_dead`,
  `art19_protective_not_monotone` (depends on the reading): art. 19 n.º 2 d) («inferior a nível 3 em
  três ou mais disciplinas, sem prejuízo do referido nas alíneas anteriores») covers, by its words,
  every case of b) and c).
  - If d) is an independent ground (`excludedLiteral`), the exception of c) («exceto se duas delas
    forem Português/PLNM/PL2 e Matemática e nelas tiver obtido classificação de nível 2») is dead:
    such a student is still excluded under d).
  - If the exception of c) also carves out of d) (`excludedProtective`), the rule is not monotone: a
    student with Português 2, Matemática 2 and one other subject at 2 is excluded (d), while a
    student with the same grades and a second other subject at 2 (strictly worse) is admitted as
    internal.
  - If b) governs whoever has exactly three such subjects, c) exactly four and d) only the others,
    as the «sem prejuízo» allows, the exception of c) has effect, both students above are admitted,
    and the defect disappears. No definition encodes this third reading.

## Notes (not findings)
* Art. 45 n.º 6 refers to "alínea c) do n.º 6 do artigo 19.º"; art. 19 n.º 6 has no alíneas. The intended students
  are those of art. 19 n.º 5 c) / n.º 6 (internal students who missed a test); the meaning is recoverable, so this is a
  wrong cross-reference that changes nothing.
* Art. 52 n.º 2 exempts internal students outside compulsory schooling only in the 1st phase, but no article fixes a
  fee for their 2nd-phase registration for approval (n.ºs 3-6 cover improvement, self-proposed and excluded students);
  `fee52` returns `none` there. Quadro II (not in the DB text of these articles) may say more.
* Art. 43 n.º 3 (late diagnosis) applies only "no ensino básico".
* Art. 22 n.º 5 conversion of the 0-100 score into the final grade depends on other regulations: left out.

## Left out
Organisation and competence clauses (who classifies, JNE groups, platforms), the contents of quadros I, II and V
(tables A, B, C), art. 55 n.ºs 4-7, 9 and 15 (references to other portarias and DL 357/2007), art. 51 n.º 5.
-/

namespace Law.Acts.DN_3_2026.P013

open Law Law.Prazos

/-! ## Call lists (arts. 10, 21, 30, 58, 70) -/

/-- Generic call-list rule: posted at least 48 h before the start, or 24 h for tests on the first day of the phase. -/
def callListInTime (posted start : Nat) (firstDayOfPhase : Bool) : Bool :=
  posted + (if firstDayOfPhase then 24 else 48) ≤ start

/-- Source: DN 3/2026 [anexo] art. 10 n.º 2 (vigor 1900-01-01). ModA paper call lists: posted at least 48 h before the tests, no first-day relief. -/
def art10_inTime (posted start : Nat) : Bool := posted + 48 ≤ start

/-- Source: DN 3/2026 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Final tests of basic education: 48 h, or 24 h on the first day of each phase. -/
def art21_inTime (posted start : Nat) (firstDay : Bool) : Bool := callListInTime posted start firstDay

/-- Source: DN 3/2026 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Equivalence tests of basic education: 48 h, or 24 h on the first day of each phase. -/
def art30_inTime (posted start : Nat) (firstDay : Bool) : Bool := callListInTime posted start firstDay

/-- Source: DN 3/2026 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Secondary exams: 48 h, or 24 h on the first day of each phase. -/
def art58_inTime (posted start : Nat) (firstDay : Bool) : Bool := callListInTime posted start firstDay

/-- Source: DN 3/2026 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Secondary equivalence tests: 48 h, or 24 h on the first day of each phase. -/
def art70_inTime (posted start : Nat) (firstDay : Bool) : Bool := callListInTime posted start firstDay

/-- A ModA list posted 30 h before a first-day test is late under art. 10, although the same timing satisfies art. 21. -/
theorem modA_no_first_day_relief : art10_inTime 0 30 = false ∧ art21_inTime 0 30 true = true := by decide

/-- The first-day rule is never stricter than the general one. -/
theorem callList_first_day_weaker (p s : Nat) (h : callListInTime p s false = true) :
    callListInTime p s true = true := by
  simp [callListInTime] at *; omega

/-! ## Fees, basic education (art. 17) -/

structure Reg17 where
  internal : Bool
  inCompulsory : Bool          -- abrangido pela escolaridade obrigatória
  rvccOrEfa : Bool             -- n.º 1 c)
  phase : Nat                  -- 1 or 2
  late : Bool                  -- after the deadlines of quadro I

/-- Source: DN 3/2026 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Exemptions: internal; self-proposed in compulsory schooling (both phases); RVCC/EFA in the 1st phase. -/
def exempt17 (r : Reg17) : Bool :=
  r.internal || r.inCompulsory || (r.rvccOrEfa && r.phase == 1)

/-- Source: DN 3/2026 [anexo] art. 17 n.º 2 (vigor 1900-01-01). € 10 per phase for self-proposed students outside compulsory schooling (save n.º 1 c)). -/
def base17 (r : Reg17) : Cents := if exempt17 r then 0 else 1000

/-- Source: DN 3/2026 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Late registration: single payment of € 20, read as replacing the base fee. -/
def fee17_replace (r : Reg17) : Cents := if r.late then 2000 else base17 r

/-- Source: DN 3/2026 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Alternative reading: € 20 on top of the base fee. -/
def fee17_cumulative (r : Reg17) : Cents := base17 r + (if r.late then 2000 else 0)

theorem fee17_readings_differ (r : Reg17) :
    fee17_replace r ≠ fee17_cumulative r ↔ (r.late = true ∧ exempt17 r = false) := by
  cases hl : r.late <;> cases he : exempt17 r <;> simp [fee17_replace, fee17_cumulative, base17, hl, he]

/-! ## Admission to the final tests of basic education (art. 19) -/

/-- Internal-assessment levels (1-5) of Português/PLNM/PL2, Matemática and the other subjects. -/
structure Grades19 where
  pt : Nat
  mat : Nat
  others : List Nat

def b3 (n : Nat) : Nat := if n < 3 then 1 else 0

def nCore (g : Grades19) : Nat := b3 g.pt + b3 g.mat
def nBelow (g : Grades19) : Nat := nCore g + (g.others.filter (· < 3)).length

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 a) (vigor 1900-01-01). Level 1 in both Português and Matemática. -/
def cond19a (g : Grades19) : Bool := g.pt == 1 && g.mat == 1

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 b) (vigor 1900-01-01). Three subjects below 3, none core, or only one core and at level 1. -/
def cond19b (g : Grades19) : Bool :=
  nBelow g == 3 &&
    (nCore g == 0 || (nCore g == 1 && ((g.pt < 3 && g.pt == 1) || (g.mat < 3 && g.mat == 1))))

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 c) (vigor 1900-01-01). Four subjects below 3, except Português and Matemática both at level 2. -/
def cond19c (g : Grades19) : Bool := nBelow g == 4 && !(g.pt == 2 && g.mat == 2)

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 d) (vigor 1900-01-01). Three or more subjects below 3. -/
def cond19d (g : Grades19) : Bool := 3 ≤ nBelow g

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Literal reading: excluded from internal status if any of a)-d) holds. -/
def excludedLiteral (g : Grades19) : Bool := cond19a g || cond19b g || cond19c g || cond19d g

/-- Source: DN 3/2026 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Protective reading: the exception of c) also limits d). -/
def excludedProtective (g : Grades19) : Bool :=
  cond19a g || cond19b g || cond19c g || (cond19d g && !(nBelow g == 4 && g.pt == 2 && g.mat == 2))

/-- Source: DN 3/2026 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Everyone sits the final tests in the 1st phase, except students retained for absences. -/
def mustSitPhase1 (retainedForAbsences : Bool) : Bool := !retainedForAbsences

/-- Source: DN 3/2026 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Self-proposed sitting of Português and Matemática in the 1st phase is compulsory for these students. -/
def selfProposedPtMatPhase1 (year9NotAdmittedInternal individualOrHome outOfCompulsory : Bool) : Bool :=
  year9NotAdmittedInternal || individualOrHome || outOfCompulsory

/-- Source: DN 3/2026 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Who the 2nd phase is for: not approved after phase 1, retained for absences, or missed a test under art. 45 n.º 1. -/
def phase2For19 (notApprovedAfterPhase1 retainedForAbsences missedWithArt45 : Bool) : Bool :=
  notApprovedAfterPhase1 || retainedForAbsences || missedWithArt45

/-- Source: DN 3/2026 [anexo] art. 19 n.º 9 (vigor 1900-01-01). Missing one component: justified, both components in phase 2; in any case no grade in phase 1 and no approval. -/
def componentAbsence19 (justified : Bool) : Bool × Bool := (justified, false)
-- (redo both components in phase 2?, approved at the end of the cycle?)

/-- Source: DN 3/2026 [anexo] art. 19 n.º 10 (vigor 1900-01-01). In phase 2: the subjects whose final grade is below level 3. -/
def phase2Subjects19 (finals : List Nat) : List Nat := finals.filter (· < 3)

/-- By its words, art. 19 n.º 2 d) covers every case of b). -/
theorem art19_b_implies_d (g : Grades19) (h : cond19b g = true) : cond19d g = true := by
  simp [cond19b, cond19d] at *; omega

/-- By its words, art. 19 n.º 2 d) covers every case of c). -/
theorem art19_c_implies_d (g : Grades19) (h : cond19c g = true) : cond19d g = true := by
  simp [cond19c, cond19d] at *; omega

/-- Literally the excluding conditions reduce to a) or d). -/
theorem art19_literal_reduces (g : Grades19) : excludedLiteral g = (cond19a g || cond19d g) := by
  cases ha : cond19a g <;> cases hb : cond19b g <;> cases hc : cond19c g <;> cases hd : cond19d g <;>
    simp [excludedLiteral, ha, hb, hc, hd] <;>
    first
    | (have := art19_b_implies_d g hb; simp_all)
    | (have := art19_c_implies_d g hc; simp_all)

/-- Finding (depends on the reading): if art. 19 n.º 2 d) is an independent ground, the exception of
c) never helps. If d) leaves the cases of exactly three and four subjects to b) and c), it does. -/
theorem art19_c_exception_dead : excludedLiteral ⟨2, 2, [2, 2, 4]⟩ = true := by decide

/-- Finding (depends on the reading): if the exception of c) carves out of d) and d) still covers
three subjects, a pointwise worse student is admitted while a better one is excluded. If b) alone
governs exactly three subjects, both are admitted. -/
theorem art19_protective_not_monotone :
    excludedProtective ⟨2, 2, [2, 4, 4]⟩ = true ∧ excludedProtective ⟨2, 2, [2, 2, 4]⟩ = false := by decide

/-- Art. 19 n.º 1 and art. 28 n.º 5 agree: students retained for absences do not sit the final tests in phase 1. -/
theorem retained_phase_consistent : mustSitPhase1 true = false ∧ phase2For19 false true false = true := by decide

/-! ## PLNM weighting (art. 22) -/

/-- Source: DN 3/2026 [anexo] art. 22 n.º 3 (vigor 1900-01-01). PLNM final tests: 85 % written, 15 % oral; result in hundredths of a percentage point. -/
def plnmScore (written oral : Nat) : Nat := 85 * written + 15 * oral

/-- Source: DN 3/2026 [anexo] art. 22 n.º 5 (vigor 1900-01-01). Component scores are on the 0-100 scale. -/
def validScore (x : Nat) : Bool := x ≤ 100

theorem plnmScore_bounded (w o : Nat) (hw : validScore w = true) (ho : validScore o = true) :
    plnmScore w o ≤ 10000 := by
  simp [validScore, plnmScore] at *; omega

/-! ## Reappreciation and complaints, final tests of basic education (arts. 24, 25) -/

/-- Source: DN 3/2026 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Automatic reappreciation: CFD below CIF, or CIF level 2 and test score 64-69. -/
def automatic24 (cfd cif score : Nat) : Bool :=
  cfd < cif || (cif == 2 && 64 ≤ score && score ≤ 69)

/-- Source: DN 3/2026 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Deposit for a requested reappreciation. -/
def deposit24 : Cents := 2500

/-- Source: DN 3/2026 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Requested reappreciation: not automatic, written record, filed within 2 working days of the posting of results, with deposit. -/
def requested24Admissible (biz : Nat → Bool) (cfd cif score : Nat) (writtenRecord : Bool)
    (afixacao filed : Nat) (deposited : Cents) : Bool :=
  !automatic24 cfd cif score && writtenRecord && afixacao < filed && filed ≤ addC biz afixacao 2 &&
    decide (deposit24 ≤ deposited)

/-- Source: DN 3/2026 [anexo] art. 24 n.º 6 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 25 n.º 9 (vigor 1900-01-01). Refund: reappreciation raised the grade, or the complaint did after an unsuccessful reappreciation. -/
def refund (initial reap : Nat) (complaint : Option Nat) : Bool :=
  initial < reap || (!(initial < reap) && match complaint with | some c => initial < c | none => false)

/-- Source: DN 3/2026 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Complaint filed within 2 working days of the posting of the reappreciation results; forwarded the same or next working day. -/
def complaint25InTime (biz : Nat → Bool) (afixacao filed forwarded : Nat) : Bool :=
  afixacao < filed && filed ≤ addC biz afixacao 2 && filed ≤ forwarded && forwarded ≤ addC biz filed 1

/-- Source: DN 3/2026 [anexo] art. 25 n.º 7 (vigor 1900-01-01). The JNE president decides within 30 working days of presentation at the school. -/
def decision25InTime (biz : Nat → Bool) (presented decided : Nat) : Bool := decided ≤ addC biz presented 30

/-- Source: DN 3/2026 [anexo] art. 25 n.º 4 (vigor 1900-01-01). Experts must not have classified or reappreciated the test. -/
def expert25Eligible (classified reappreciated : Bool) : Bool := !classified && !reappreciated

/-- The refund depends only on whether either review exceeded the initial grade. -/
theorem refund_iff (i r c : Nat) : refund i r (some c) = (decide (i < r) || decide (i < c)) := by
  by_cases h : i < r <;> simp [refund, h]

/-- The complaint can never be late if filed on the first working day after the posting. -/
theorem complaint25_first_day (biz : Nat → Bool) (a : Nat) :
    a < addC biz a 1 ∧ addC biz a 1 ≤ addC biz a 2 :=
  ⟨show addC biz a 0 < addC biz a 1 from addC_strict biz a (by omega), addC_mono_k biz a (by omega)⟩

/-! ## Equivalence tests, 1st and 2nd cycles (art. 27) -/

inductive Cycle | first | second
  deriving DecidableEq, Repr

def ageThreshold : Cycle → Nat | .first => 14 | .second => 16

/-- Completed years at date `d` for a birth date `b`. -/
def ageAt (b d : Date) : Nat :=
  if b.m * 100 + b.d ≤ d.m * 100 + d.d then d.y - b.y else d.y - b.y - 1

structure Cand27 where
  cycle : Cycle
  individualOrHome : Bool
  significantCurricularAdaptations : Bool
  outOfCompulsory : Bool
  birth : Date
  endOfSchoolYear : Date
  approvedInternal : Bool
  retainedForAbsences : Bool

/-- Source: DN 3/2026 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Completes 14 (4.º ano) or 16 (6.º ano) by the end of the school year. -/
def reachesAge27 (c : Cand27) : Bool := ageThreshold c.cycle ≤ ageAt c.birth c.endOfSchoolYear

/-- Source: DN 3/2026 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Must sit the equivalence test of a subject (table A/B) in the 1st phase; `failed` = Insuficiente / level below 3. -/
def mustSitPhase1_27 (c : Cand27) (failed : Bool) : Bool :=
  ((c.individualOrHome && !c.significantCurricularAdaptations) || c.outOfCompulsory) ||
  (reachesAge27 c && !c.approvedInternal && failed) ||
  (reachesAge27 c && c.retainedForAbsences)

/-- Source: DN 3/2026 [anexo] art. 27 n.º 3 (vigor 1900-01-01). May sit in phase 2 the subjects failed in phase 1. -/
def maySitPhase2_27 (failedPhase1 : Bool) : Bool := failedPhase1

/-- Source: DN 3/2026 [anexo] art. 27 n.º 4 (vigor 1900-01-01). Final grade of a subject not retaken in phase 2: phase-1 test, else internal assessment. -/
def finalGradeNoRetake (phase1 : Option Nat) (internal : Option Nat) : Option Nat :=
  match phase1 with | some g => some g | none => internal

/-- Source: DN 3/2026 [anexo] art. 27 n.º 7 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 27 n.º 6 (vigor 1900-01-01). Approval in the cycle requires a final grade in every subject (special cases are an input). -/
def allGraded (cfs : List (Option Nat)) (specialCase : Bool) : Bool :=
  specialCase || cfs.all (·.isSome)

/-- Source: DN 3/2026 [anexo] art. 27 n.º 8 (vigor 1900-01-01). Two-component test: both in the same phase, otherwise no grade. -/
def twoComponentGrade (sat1 sat2 : Bool) (g : Nat) : Option Nat := if sat1 && sat2 then some g else none

/-- Missing one component of a two-component test means no approval in the cycle (n.º 8 with n.º 7). -/
theorem missing_component_blocks (g : Nat) (rest : List (Option Nat)) :
    allGraded (twoComponentGrade true false g :: rest) false = false := by
  simp [allGraded, twoComponentGrade]

/-! ## Equivalence tests, 3rd cycle (art. 28) -/

/-- Source: DN 3/2026 [anexo] art. 28 n.º 2 (vigor 1900-01-01). 9.º ano not admitted as internal: final tests of PT and Mat and equivalence tests in subjects with final grade below 3, in phase 1. -/
def phase1Equivalence28_n2 (finals : List Nat) : List Nat := finals.filter (· < 3)

/-- Source: DN 3/2026 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Must sit all table-C subjects in phase 1: individual/home (no significant adaptations), out of compulsory schooling, or retained for absences. -/
def allTableCPhase1 (individualOrHome sigAdapt outOfCompulsory retainedForAbsences : Bool) : Bool :=
  (individualOrHome && !sigAdapt) || outOfCompulsory || retainedForAbsences

/-- Source: DN 3/2026 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Phase 2: tests in the subjects with final grade below 3 (optional subset). -/
def phase2Subjects28 (finals : List Nat) : List Nat := finals.filter (· < 3)

/-- Source: DN 3/2026 [anexo] art. 28 n.º 6 (vigor 1900-01-01). Not retaken in phase 2: phase-1 test grade, else internal assessment. -/
def finalGrade28 (phase1 internal : Option Nat) : Option Nat := finalGradeNoRetake phase1 internal

/-- Source: DN 3/2026 [anexo] art. 28 n.º 10 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 28 n.º 8 (vigor 1900-01-01). Approval at the end of the 9.º ano requires a final grade in every subject. -/
def approvable28 (cfs : List (Option Nat)) (specialCase : Bool) : Bool := allGraded cfs specialCase

/-! ## Reappreciation and complaints, equivalence tests of basic education (arts. 33, 35, 37) -/

/-- Source: DN 3/2026 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 35 n.º 4 (vigor 1900-01-01). Deposit of € 25, not due when the request concerns only sum errors or selection items. -/
def deposit33 (onlySumOrSelectionErrors : Bool) : Cents := if onlySumOrSelectionErrors then 0 else 2500

/-- Source: DN 3/2026 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Request in time (2 working days after the consultation period) and not summarily rejected (allegation required unless only sum errors; no identifying elements). -/
def request35Admissible (biz : Nat → Bool) (consultEnd filed : Nat) (signed hasAllegation onlySumErrors
    identifyingElements : Bool) : Bool :=
  consultEnd < filed && filed ≤ addC biz consultEnd 2 && signed &&
    (onlySumErrors || (hasAllegation && !identifyingElements))

/-- Source: DN 3/2026 [anexo] art. 35 n.º 5 (vigor 1900-01-01). Sum-error-only rectification is for the school director, otherwise the JNE (art. 33 n.º 2). -/
def competent35 (onlySumErrors : Bool) : String := if onlySumErrors then "diretor" else "JNE"

/-- Source: DN 3/2026 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Complaint within 2 working days of the posting of the reappreciation results, forwarded the same or next working day. -/
def complaint37InTime (biz : Nat → Bool) (afixacao filed forwarded : Nat) : Bool :=
  complaint25InTime biz afixacao filed forwarded

/-- Source: DN 3/2026 [anexo] art. 37 n.º 3 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 37 n.º 4 (vigor 1900-01-01). Admissible grounds: criteria or procedural defect, no identifying elements, only on reappreciated items. -/
def complaint37Grounds (criteriaOrDefect identifying onlyReappreciatedItems : Bool) : Bool :=
  criteriaOrDefect && !identifying && onlyReappreciatedItems

/-- Source: DN 3/2026 [anexo] art. 37 n.º 8 (vigor 1900-01-01). Decision within 30 working days of presentation. -/
def decision37InTime (biz : Nat → Bool) (presented decided : Nat) : Bool := decision25InTime biz presented decided

/-- Source: DN 3/2026 [anexo] art. 33 n.º 3 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 37 n.º 10 (vigor 1900-01-01). Deposit refund rule for equivalence tests (same as arts. 24/25). -/
def refund37 (initial reap : Nat) (complaint : Option Nat) : Bool := refund initial reap complaint

theorem deposit33_only_two_values (b : Bool) : deposit33 b = 0 ∨ deposit33 b = 2500 := by
  cases b <;> simp [deposit33]

/-! ## Ficha A, dyslexia and PEL (art. 43) -/

/-- Source: DN 3/2026 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Ficha A may be applied: early-intervention route (started by the end of the 2nd cycle) or, in basic education, late-diagnosis route on EMAEI request. -/
def fichaA (dyslexiaOrPEL adaptations continuedEvidence : Bool) (interventionStartYear : Option Nat)
    (basicEd emaeiRequest diagnosedAfter impactEvidence supportMeasures : Bool) : Bool :=
  let early := match interventionStartYear with | some y => decide (y ≤ 6) | none => false
  dyslexiaOrPEL &&
    ((adaptations && continuedEvidence && early) ||
     (!(continuedEvidence && early) && basicEd && emaeiRequest && diagnosedAfter && impactEvidence &&
       supportMeasures && adaptations))

/-- Source: DN 3/2026 [anexo] art. 43 n.º 4 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 43 n.º 5 (vigor 1900-01-01). Reading of statements: grounded in an RTP, or exceptionally authorised on the basis of the class-council minutes. -/
def readingAdaptation (rtp exceptionalAuthorised : Bool) : Bool := rtp || exceptionalAuthorised

theorem fichaA_needs_adaptations (d c b e x i m : Bool) (y : Option Nat) :
    fichaA d false c y b e x i m = false := by
  cases d <;> cases c <;> cases b <;> cases e <;> cases x <;> cases i <;> cases m <;> simp [fichaA]

/-! ## Exceptional sitting in the 2nd phase (art. 45) -/

/-- Source: DN 3/2026 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Request within 5 working days counted from the day after the missed test; later requests are summarily rejected. -/
def request45InTime (biz : Nat → Bool) (missedDay filed : Nat) : Bool :=
  missedDay < filed && filed ≤ addC biz missedDay 5

/-- Source: DN 3/2026 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 45 n.º 4 (vigor 1900-01-01). May sit the missed test in phase 2: serious / non-imputable reason, timely request, director's authorisation; clinical cases need a medical declaration; unjustified absence bars. -/
def maySitPhase2_45 (biz : Nat → Bool) (missedDay filed : Nat) (seriousReason clinical medicalDecl
    directorAuthorises : Bool) : Bool :=
  seriousReason && request45InTime biz missedDay filed && (!clinical || medicalDecl) && directorAuthorises

/-- Source: DN 3/2026 [anexo] art. 45 n.º 8 (vigor 1900-01-01). Equivalence tests are sat conditionally when the 3rd-period assessment is under appeal; result validated only on a favourable decision. -/
def resultValid45 (underAppeal favourable : Bool) : Bool := !underAppeal || favourable

theorem late_request_never_admitted (biz : Nat → Bool) (m f : Nat) (s c d a : Bool)
    (h : addC biz m 5 < f) : maySitPhase2_45 biz m f s c d a = false := by
  have : decide (f ≤ addC biz m 5) = false := by simp; omega
  simp [maySitPhase2_45, request45InTime, this]

theorem unjustified_never_admitted (biz : Nat → Bool) (m f : Nat) (c d a : Bool) :
    maySitPhase2_45 biz m f false c d a = false := by simp [maySitPhase2_45]

/-! ## Secondary education: internal students, registration, fees (arts. 49, 51, 52) -/

/-- Source: DN 3/2026 [anexo] art. 49 (vigor 1900-01-01). Internal in a subject: CH course (not recurrent) or own-plan scientific course, quadro II situation, CIF ≥ 10 and terminal-year CAF ≥ 8 (valores). -/
def internal49 (eligibleCourse quadroII : Bool) (cif caf : Nat) : Bool :=
  eligibleCourse && quadroII && 10 ≤ cif && 8 ≤ caf

/-- Source: DN 3/2026 [anexo] art. 51 n.º 2 (vigor 1900-01-01). Late registration authorised by the director, at the latest on the eve of the phase, if conditions are assured and the paper requisition is unchanged. -/
def lateRegistration51 (requested authorised conditionsAssured noRequisitionChange : Bool)
    (day phaseStart : Nat) : Bool :=
  requested && authorised && conditionsAssured && noRequisitionChange && day + 1 ≤ phaseStart

/-- Source: DN 3/2026 [anexo] art. 51 n.º 3 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 51 n.º 4 (vigor 1900-01-01). Option for the compulsory exams: at 1st-phase registration; afterwards changeable with prior authorisation until the last working day of the 3rd period, 11.º and 12.º anos only. -/
def optionChange51 (withinRegistration priorAuth : Bool) (year day lastWorkingDay3P : Nat) : Bool :=
  withinRegistration || (priorAuth && (year == 11 || year == 12) && day ≤ lastWorkingDay3P)

inductive Purpose | approval | improvement
  deriving DecidableEq, Repr

structure Reg52 where
  internal : Bool
  inCompulsory : Bool
  phase : Nat
  purpose : Purpose
  excludedForAbsences : Bool
  late : Bool
  changedOption : Bool
  nSubjects : Nat

/-- Source: DN 3/2026 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 52 n.º 2 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 52 n.º 3 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 52 n.º 4 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 52 n.º 5 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 52 n.º 6 (vigor 1900-01-01). Propina per subject (€ 3), `none` where no amount is fixed. -/
def propina52 (r : Reg52) : Option Cents :=
  if r.excludedForAbsences then some 300
  else match r.purpose with
    | .improvement =>
        if r.internal then (if r.phase == 2 then some 300 else none) else some 300
    | .approval =>
        if r.internal then
          (if r.inCompulsory || r.phase == 1 then some 0 else none)
        else (if r.inCompulsory then some 0 else some 300)

/-- Source: DN 3/2026 [anexo] art. 52 n.º 7 (vigor 1900-01-01). Total: € 25 supplement for late registration or change of option, whatever the number of subjects, plus the propina. -/
def fee52 (r : Reg52) : Option Cents :=
  (propina52 r).map fun p => p * r.nSubjects + (if r.late || r.changedOption then 2500 else 0)

theorem fee52_late_selfproposed (n : Nat) :
    fee52 ⟨false, false, 1, .approval, false, true, false, n⟩ = some (300 * n + 2500) := by
  simp [fee52, propina52]

/-- The supplement does not grow with the number of subjects. -/
theorem fee52_supplement_flat (r : Reg52) (p : Cents) (h : propina52 r = some p) :
    fee52 { r with late := true } = some (p * r.nSubjects + 2500) := by
  have e : propina52 { r with late := true } = some p := h
  simp [fee52, e]

/-- The gap of n.º 2: internal student outside compulsory schooling, phase 2, for approval. -/
theorem fee52_gap : propina52 ⟨true, false, 2, .approval, false, false, false, 1⟩ = none := by decide

/-! ## Admission to national exams (art. 55) -/

/-- Source: DN 3/2026 [anexo] art. 55 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 55 n.º 2 (vigor 1900-01-01). May sit a national exam: internal (art. 49) or self-proposed under quadro II; students of the listed courses only if enrolled now or before in the terminal year of the subject. -/
def maySitNational55 (internal selfProposedQuadroII listedCourse enrolledTerminalYear : Bool) : Bool :=
  (internal || selfProposedQuadroII) && (!listedCourse || enrolledTerminalYear)

/-- Source: DN 3/2026 [anexo] art. 55 n.º 8 (vigor 1900-01-01). School-level foreign-language exams are not admission tests for higher education. -/
def eligibleAsAdmissionTest (schoolLevelForeignLanguage : Bool) : Bool := !schoolLevelForeignLanguage

/-- Source: DN 3/2026 [anexo] art. 55 n.º 10 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 55 n.º 11 (vigor 1900-01-01). Internal in phase 1 without CFD ≥ 10 stays internal (and keeps the CIF) in phase 2 of the same year. -/
def internalInPhase2 (internalPhase1 : Bool) (cfdAfterPhase1 : Nat) : Bool :=
  internalPhase1 && cfdAfterPhase1 < 10

inductive PLNMLevel | a1a2 | b1 | b2 | advanced
  deriving DecidableEq, Repr

/-- Source: DN 3/2026 [anexo] art. 55 n.º 12 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 55 n.º 13 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 55 n.º 14 (vigor 1900-01-01). PLNM students in the 12.º ano: code of the exam for approval (`none` = not covered); `opts839` = B2 student who concluded B1 in the 11.º ano and opts for 839. -/
def plnmApprovalExam (lvl : PLNMLevel) (listedCourse opts839 : Bool) : Option Nat :=
  match lvl with
  | .advanced => some 639
  | .a1a2 | .b1 => if listedCourse then some 839 else none
  | .b2 => if opts839 then some 839 else some 639

/-- Source: DN 3/2026 [anexo] art. 55 n.º 14 (vigor 1900-01-01). B2 student opting for 839 must also sit 639 if the enrolment is annulled, excluded for absences, or for an admission test. -/
def b2Must639 (annulled excluded admissionTest : Bool) : Bool := annulled || excluded || admissionTest

/-! ## Reappreciation and complaints, secondary exams (arts. 63, 65) -/

/-- Source: DN 3/2026 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 63 n.º 5 (vigor 1900-01-01). Deposit € 25, not due for sum / selection-item errors only. -/
def deposit63 (onlySumErrors : Bool) : Cents := if onlySumErrors then 0 else 2500

/-- Source: DN 3/2026 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 63 n.º 3 (vigor 1900-01-01). Request in time (2 working days after the end of the consultation period) with the allegation, without identifying elements. -/
def request63Admissible (biz : Nat → Bool) (consultEnd filed : Nat) (hasAllegation onlySumErrors
    identifying : Bool) (deposited : Cents) : Bool :=
  consultEnd < filed && filed ≤ addC biz consultEnd 2 && decide (deposit63 onlySumErrors ≤ deposited) &&
    (onlySumErrors || (hasAllegation && !identifying))

/-- Source: DN 3/2026 [anexo] art. 63 n.º 6 (vigor 1900-01-01). Rectification of sum errors: JNE for national exams, director for school-level exams and tests. -/
def rectifier63 (nationalExam : Bool) : String := if nationalExam then "JNE" else "diretor"

/-- Source: DN 3/2026 [anexo] art. 63 n.º 2 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 65 n.º 10 (vigor 1900-01-01). Deposit refund for exams (same as arts. 24/25). -/
def refund65 (initial reap : Nat) (complaint : Option Nat) : Bool := refund initial reap complaint

/-- Source: DN 3/2026 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Source: DN 3/2026 [anexo] art. 65 n.º 3 (vigor 1900-01-01). Complaint about an exam: in time (2 working days), forwarded the same or next working day, admissible grounds. -/
def complaint65Admissible (biz : Nat → Bool) (afixacao filed forwarded : Nat)
    (criteriaOrDefect identifying onlyReappreciatedItems : Bool) : Bool :=
  complaint25InTime biz afixacao filed forwarded && criteriaOrDefect && !identifying && onlyReappreciatedItems

/-- Source: DN 3/2026 [anexo] art. 65 n.º 8 (vigor 1900-01-01). Decision within 30 working days of presentation. -/
def decision65InTime (biz : Nat → Bool) (presented decided : Nat) : Bool := decision25InTime biz presented decided

theorem request63_no_deposit_sum_errors (biz : Nat → Bool) (c f : Nat) (a i : Bool) :
    request63Admissible biz c f a true i 0 = (decide (c < f) && decide (f ≤ addC biz c 2)) := by
  simp [request63Admissible, deposit63]

/-! ## Scheduling of secondary equivalence tests (art. 68) -/

/-- Same calendar day one month earlier, clamped to the length of the month. -/
def minusOneMonth (t : Date) : Date :=
  let (y, m) := if t.m = 1 then (t.y - 1, 12) else (t.y, t.m - 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DN 3/2026 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Schedule valid: no clash in phase 1 with the hour of a national exam, published at least one month before the start. -/
def schedule68Ok (clashPhase1 : Bool) (published start : Date) : Bool :=
  !clashPhase1 && decide (published ≤ minusOneMonth start)

theorem schedule68_example : schedule68Ok false ⟨2026, 5, 30⟩ ⟨2026, 6, 30⟩ = true ∧
    schedule68Ok false ⟨2026, 5, 31⟩ ⟨2026, 6, 30⟩ = false := by decide

end Law.Acts.DN_3_2026.P013
