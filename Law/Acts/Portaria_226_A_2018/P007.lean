import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 226-A/2018 (secondary education, cursos científico-humanísticos): timetable management,
# substitution and swap of subjects, exams, transition, special grading, review, enrolment

## Articles formalized
Portaria 226-A/2018 [decreto] art. 7 (management of the weekly load: 0–25 % redistribution inside a component,
no subject may disappear, annual total = weekly total × school weeks), 15 (substitution of subjects, PLNM, request
deadline, complements of the curriculum and their weight in the final average), 16 (own path by swap of subjects:
conditions, timing, requester, excluded routes), 26 (provas de equivalência à frequência: components, autopropostos,
improvement windows, best grade kept, excluded subjects), 28 (exames finais nacionais: subjects examined, change of
option, internal students, CIF, improvement windows), 30 (approval and transition), 31 (special grading situations:
fewer than eight weeks of classes, PEA formula, missing 3rd-period elements, n.º 18), 34 (48-hour reconvening and
consensus of the conselho de turma), 36 (review of 3rd-period decisions: business-day periods, recurso hierárquico),
39 (enrolment conditions and restrictions).

## Modelling choices and readings
* Grades are natural numbers on the 0–20 scale. "Média aritmética simples, arredondada às unidades" (28 n.º 7,
  31 n.ºs 4, 6, 17) is rounding half up: `roundMean`.
* Business days (15 n.º 4, 16 n.º 2 b), 36) use `Law.Prazos` (`Cal.biz`, `addC`); days are `Date.toDays` numbers.
  "Até ao 5.º dia útil do 2.º período" is the 5th business day counted from the first day of the period inclusive
  (`fifthBizDay`); the start of the 2nd period is a parameter (school calendar, not in this act).
* Judgment facts ("de acordo com as possibilidades da escola", "devidamente fundamentado", "vício de forma",
  equivalence of contents under annexes VI–VII, "maior de idade") are `Bool` inputs.
* Art. 7 n.º 2: "gerir … num intervalo entre 0 % e 25 % o resultado da soma das cargas horárias" is read as: the
  minutes taken away from subjects (sum of the decreases) are at most 25 % of the component's weekly total, the total
  is unchanged ("redistribuição"). N.º 4 adds that every subject keeps a positive load.
* Art. 26 n.º 4: the list of autoproposto situations is introduced by "designadamente", so it is a list of sufficient
  conditions (`autopropostoListed`), not a closed definition. "Maiores de 18 anos" (al. e)) is read as having
  completed 18.
* Art. 30 n.º 3: the student transits when at most two subjects have a CAF/CFD below 10; per al. c)–e) a subject
  counts once, excluded or annulled subjects count, Educação Moral e Religiosa attended with assiduity does not.
* Art. 31 n.º 6 / n.º 17 d): «igual à classificação obtida em exame ou à média aritmética simples,
  arredondada às unidades, das classificações anuais de frequência obtidas no(s) ano(s) em que foi
  atribuída classificação»: read as the mean of the classified years when there is one, else the
  exam grade.
* Art. 39 n.º 6: "completado 20 anos de idade até à data de início do ano escolar": 20th birthday on or before the
  first day of the school year (a 29 February birthday is taken on 29 February of the target year, i.e. `Date` order).

## Findings
* `n18_asymmetry` (depends on the reading): art. 31 n.º 18 discards a classificação interna final
  below 10 when it is «calculada nos termos do n.º 12 e da alínea d) do n.º 17». N.º 12 computes a
  CAF («CAF = (CF + PEA) / 2»), not a CIF; the CIF rule that mirrors n.º 17 d) is n.º 6 (fewer than
  eight weeks of classes in an exam subject).
  - If n.º 18 leaves out the CIF of n.º 6, which it does not name (`cifDiscarded`), the same CIF
    below 10 is discarded from the CFD in the 17 d) case and kept in the n.º 6 case.
  - If «n.º 12» also covers a CIF of n.º 6 that uses a CAF of n.º 12, that CIF is discarded too and
    the defect disappears for it. If «n.º 12» were a slip for «n.º 6», it would disappear in every
    case. No definition encodes these readings.

## Notes (not findings)
* `caf12_rounding_matters`: art. 31 n.º 12 `CAF = (CF + PEA) / 2` states no rounding; with CF = 10, PEA = 9 the
  result is 9,5 — 10 when rounded, 9 when truncated — i.e. the pass mark. The rounding rule may be set elsewhere
  (not read); we keep the exact value in half points.
* Art. 31 n.º 4 / 17 c) give no rule if no year at all received a classification; `cfdShort` then sends the student
  to the PEF.
* Art. 30 n.º 5 and art. 39 n.º 3 are word-for-word identical (redundant).
* Art. 28 n.º 17 speaks of "provas de equivalência à frequência" inside the article on exames finais nacionais
  (copied from art. 26 n.º 17); harmless, both go to the same regulamento.
* Art. 36: the director's acceptance of the request (n.º 4) has no deadline. `review_meeting_fits` shows the 5-day
  meeting deadline falls within the 30-day decision deadline of n.º 7 exactly when acceptance comes no later than the
  25th business day after receipt.
* `n4_not_redundant`: without art. 7 n.º 4, a redistribution within the 25 % margin can remove a subject entirely.
* `terminal8_not_redundant`: in art. 28 n.º 6 the terminal-year CAF ≥ 8 is not implied by CIF ≥ 10.

## Left out
Art. 7 n.ºs 1, 6, 7 (choice of time unit, use of leftover time, duty to inform parents); 15 n.º 2 proviso (annex VI
of DL 55/2018, not read), 15 n.º 5 (school offer); 26 n.ºs 2–3, 16–18 (components, reference frame, annex VIII,
regulamento, calendar); 28 n.ºs 1, 9 (reference frame; same as 26 n.º 5), 12 (annex IX); 31 n.ºs 9, 13 (decision by
the conselho de turma, annex X); 34 n.ºs 1–3, 5, 7 (composition, CPA); 36 n.ºs 5–6, 9 (report, parecer, no further
administrative challenge). The CFD formula combining CIF and exam is not in this batch: it is a parameter.
-/

namespace Law.Acts.Portaria_226_A_2018.P007

open Law Law.Prazos

/-! ## Common: grades and rounding -/

/-- Mean of `s` over `n` items, rounded half up to units (`n > 0`). -/
def roundMean (s n : Nat) : Nat := (2 * s + n) / (2 * n)

/-- Mean of a list of annual grades, rounded to units (0 for the empty list). -/
def meanGrades (l : List Nat) : Nat := roundMean l.sum l.length

/-- The 5th business day of a period starting on day `p` (the first day counts if it is a business day). -/
def fifthBizDay (C : Cal) (p : Nat) : Nat := addC C.biz (p - 1) 5

/-! ## Art. 7 — weekly load inside a component -/

/-- Minutes taken away from subjects when going from `base` to `plan` (sum of the decreases). -/
def moved : List Nat → List Nat → Nat
  | b :: bs, p :: ps => (b - p) + moved bs ps
  | _, _ => 0

/-- Source: Portaria 226-A/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Redistribution within a component: same
subjects, same total, at most 25 % of the total moved; n.º 4: no subject is suppressed. -/
def redistributionOk (base plan : List Nat) : Bool :=
  base.length == plan.length && plan.sum == base.sum && 4 * moved base plan ≤ base.sum
    && plan.all (· > 0)

/-- Source: Portaria 226-A/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Annual time per component: weekly
total × number of school weeks of the calendar (`weeks` is a parameter). -/
def annualTotal (weekly : List Nat) (weeks : Nat) : Nat := weekly.sum * weeks

/-- A lawful redistribution never changes the annual total owed under n.º 5. -/
theorem redistribution_keeps_annual (base plan : List Nat) (weeks : Nat)
    (h : redistributionOk base plan = true) : annualTotal plan weeks = annualTotal base weeks := by
  simp only [redistributionOk, Bool.and_eq_true, beq_iff_eq] at h
  simp [annualTotal, h.1.1.2]

/-- Without n.º 4, the 25 % margin of n.º 2 suffices to suppress a subject (90/90/45 → 135/90/0). -/
theorem n4_not_redundant :
    let base := [90, 90, 45]; let plan := [135, 90, 0]
    base.length = plan.length ∧ plan.sum = base.sum ∧ 4 * moved base plan ≤ base.sum ∧
    redistributionOk base plan = false := by decide

/-! ## Art. 15 — substitution of subjects and complements -/

/-- Source: Portaria 226-A/2018 [decreto] art. 15 n.º 1 a)–c) (vigor 1900-01-01). Substitution at the end of a
year: a) end of 10.º, a bienal of the specific component, within the school's possibilities; b) end of 11.º or 12.º,
a bienal by another bienal of the same component in which the student was approved; c) end of 12.º (concluded or
not), an annual subject of the specific component. -/
def substitutionOk (endOfYear : Nat) (fromBienal fromAnual toBienal toSameComponent toApproved schoolCan : Bool) :
    Bool :=
  toSameComponent &&
  ((endOfYear == 10 && fromBienal && schoolCan) ||
   ((endOfYear == 11 || endOfYear == 12) && fromBienal && toBienal && toApproved) ||
   (endOfYear == 12 && fromAnual))

/-- Levels of Portuguese as a non-native language. -/
inductive PLNMLevel | A1 | A2 | B1 | B2 | C1
  deriving DecidableEq, Repr

/-- Source: Portaria 226-A/2018 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Português may be replaced by PLNM only
at initiation level (A1, A2) or intermediate level (B1). -/
def plnmOk : PLNMLevel → Bool
  | .A1 | .A2 | .B1 => true
  | _ => false

/-- Source: Portaria 226-A/2018 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Mid-year request: until the 5th
business day of the 2nd period (`p2` its first day), for a bienal of the 10.º or 11.º year or an annual subject of
the 12.º. -/
def midYearRequestOk (C : Cal) (p2 day year : Nat) (bienal : Bool) : Bool :=
  decide (day ≤ fifthBizDay C p2) &&
  ((bienal && (year == 10 || year == 11)) || (!bienal && year == 12))

/-- Source: Portaria 226-A/2018 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Complements chosen to count in the
final course average: each must belong to the course plan (a)), at most two annual subjects (b)). Each item is
`(inPlan, annual)`. -/
def complementsForAverageOk (chosen : List (Bool × Bool)) : Bool :=
  chosen.all (·.1) && (chosen.filter (·.2)).length ≤ 2

/-- Source: Portaria 226-A/2018 [decreto] art. 15 n.º 6 c) (vigor 1900-01-01). A complement counts for transition
and completion only when used in substitution of a subject of the plan; n.º 7: Língua Estrangeira I taken as
optional never counts for transition or completion (only for the average, by option). -/
def complementCountsForTransition (usedAsSubstitute optionalLEI : Bool) : Bool :=
  !optionalLEI && usedAsSubstitute

/-! ## Art. 16 — own path by swap of subjects -/

/-- Route used to build an own path. -/
inductive Route | swap | courseChange | exams
  deriving DecidableEq, Repr

/-- Source: Portaria 226-A/2018 [decreto] art. 16 n.º 1 (vigor 2023-09-09). Swap conditions (CCH courses): at most
one bienal and one annual of the specific component swapped, at least one swapped (a)); one bienal and one annual of
the course's own nature kept (b)); no equivalent or overlapping subjects (c), annexes VI–VII, input); n.º 4: only
by swap, not by course change or exams. -/
def swapOk (route : Route) (bienaisSwapped anuaisSwapped : Nat) (keepsOwnBienal keepsOwnAnual overlap : Bool) :
    Bool :=
  route == .swap && bienaisSwapped ≤ 1 && anuaisSwapped ≤ 1 && 1 ≤ bienaisSwapped + anuaisSwapped &&
  keepsOwnBienal && keepsOwnAnual && !overlap

/-- Source: Portaria 226-A/2018 [decreto] art. 16 n.º 2 (vigor 2023-09-09). Timing: the bienal at enrolment in the
10.º year, the annual at renewal for the 12.º, or until the 5th business day of the 2nd period of those years;
n.º 3: requested by the encarregado de educação, or by the student when of age. -/
def swapTimingOk (C : Cal) (bienal atEnrolment : Bool) (year p2 day : Nat) (byGuardian studentOfAge : Bool) : Bool :=
  (if bienal then year == 10 else year == 12) &&
  (atEnrolment || decide (day ≤ fifthBizDay C p2)) &&
  (byGuardian || studentOfAge)

/-! ## Art. 26 — provas de equivalência à frequência -/

/-- The autoproposto situations listed in art. 26 n.º 4 a)–g). -/
structure PEFCandidate where
  individualOrHome : Bool        -- a)
  annulledTerminalInTime : Bool  -- b) annulled until the end of the penultimate week of the 3rd period
  failedTerminal : Bool          -- c)
  neverEnrolledButYearDone : Bool -- d)
  age : Nat                      -- e)
  outOfCompulsory : Bool         -- e)
  has3rdCycle : Bool             -- e)
  notEnrolledOrAllAnnulled : Bool -- e)
  improveNotAsInternal : Bool    -- f)
  excludedByAbsences : Bool      -- g)
  deriving Repr

/-- Situation e) of art. 26 n.º 4 (completed 18, out of compulsory schooling, 3rd cycle, not enrolled). -/
def PEFCandidate.adultE (c : PEFCandidate) : Bool :=
  decide (18 ≤ c.age) && c.outOfCompulsory && c.has3rdCycle && c.notEnrolledOrAllAnnulled

/-- Source: Portaria 226-A/2018 [decreto] art. 26 n.º 4 (vigor 2023-09-09). Listed (sufficient, "designadamente")
grounds to sit a PEF as autoproposto; g) only in the 2nd phase (also n.º 8). -/
def autopropostoListed (c : PEFCandidate) (phase : Nat) : Bool :=
  c.individualOrHome || c.annulledTerminalInTime || c.failedTerminal || c.neverEnrolledButYearDone ||
  c.adultE || c.improveNotAsInternal || (c.excludedByAbsences && phase == 2)

/-- Source: Portaria 226-A/2018 [decreto] art. 26 n.º 8 (vigor 2023-09-09). A student excluded by absences in a
subject may sit its PEF only in the same school year, 2nd phase. -/
def excludedMaySit (sameYear : Bool) (phase : Nat) : Bool := sameYear && phase == 2

/-- Source: Portaria 226-A/2018 [decreto] art. 26 n.º 11 (vigor 2023-09-09). Improvement of a terminal 11.º/12.º
subject by PEF: in the year of completion, 2nd phase; in the following year, both phases; n.º 13: same PEF code;
n.º 14: not when approval came from a foreign system. -/
def pefImprovementOk (yearDone year phase : Nat) (sameCode foreign : Bool) : Bool :=
  ((year == yearDone && phase == 2) || (year == yearDone + 1 && (phase == 1 || phase == 2))) &&
  sameCode && !foreign

/-- Source: Portaria 226-A/2018 [decreto] art. 26 n.º 12 (vigor 2023-09-09). Only a higher new grade is taken
(same rule in art. 28 n.º 14 and art. 30 n.º 5). -/
def improvedGrade (old new : Nat) : Nat := max old new

/-- Improvement never lowers a grade. -/
theorem improvement_monotone (old new : Nat) : old ≤ improvedGrade old new := Nat.le_max_left _ _

/-- Source: Portaria 226-A/2018 [decreto] art. 26 n.º 15 (vigor 2023-09-09). No PEF in bienal Filosofia and Inglês
(general component) and in bienais of the specific component when a national exam is offered (replaced by it); in
other subjects a PEF exists only if listed in annex VIII (input). -/
def pefExists (bienalFilosofiaInglesOrSpecific examOffered inAnnexVIII : Bool) : Bool :=
  !(bienalFilosofiaInglesOrSpecific && examOffered) && inAnnexVIII

/-! ## Art. 28 — exames finais nacionais -/

/-- Specific-component subjects the student may sit (beyond Português, always examined). -/
inductive ExamSubj | bienal1 | bienal2 | trienal | swappedBienal | filosofia
  deriving DecidableEq, Repr

/-- Own-course specific subject. -/
def ExamSubj.ownSpecific : ExamSubj → Bool
  | .bienal1 | .bienal2 | .trienal => true
  | _ => false

/-- Source: Portaria 226-A/2018 [decreto] art. 28 n.º 2 b) (vigor 2023-09-09). The two exams beyond Português
(a)): i) the two bienais; ii) the trienal and one bienal; iii) one own bienal/trienal and the swapped bienal; iv) one
own bienal/trienal and Filosofia. Unordered pair. -/
def examPairOk (x y : ExamSubj) : Bool :=
  let ok (a b : ExamSubj) : Bool :=
    (a == .bienal1 && b == .bienal2) ||
    (a == .trienal && (b == .bienal1 || b == .bienal2)) ||
    (a.ownSpecific && b == .swappedBienal) ||
    (a.ownSpecific && b == .filosofia)
  ok x y || ok y x

/-- Every admissible pair contains a specific subject of the student's own course. -/
theorem examPair_has_own (x y : ExamSubj) (h : examPairOk x y = true) :
    x.ownSpecific = true ∨ y.ownSpecific = true := by
  cases x <;> cases y <;> simp_all [examPairOk, ExamSubj.ownSpecific]

/-- Source: Portaria 226-A/2018 [decreto] art. 28 n.º 4 (vigor 2023-09-09). The registered option may change in the
year of registration with the director's authorization, or in later years if none of the subjects concerned has been
concluded. -/
def optionChangeOk (sameYear directorAuth anyConcluded : Bool) : Bool :=
  (sameYear && directorAuth) || (!sameYear && !anyConcluded)

/-- Source: Portaria 226-A/2018 [decreto] art. 28 n.º 7 (vigor 2023-09-09). CIF: simple mean of the annual grades
of the years the subject was taught, rounded to units. -/
def cif (cafs : List Nat) : Nat := meanGrades cafs

/-- Source: Portaria 226-A/2018 [decreto] art. 28 n.º 6 (vigor 2023-09-09). Internal for the exam: CIF ≥ 10 and
terminal-year CAF ≥ 8; n.º 8: the CIF is valid only in the year it is obtained. -/
def internalForExam (cafs : List Nat) (terminalCaf : Nat) (cifThisYear : Bool) : Bool :=
  decide (10 ≤ cif cafs) && decide (8 ≤ terminalCaf) && cifThisYear

/-- The terminal-year condition is not implied by CIF ≥ 10 (20, 20, 0 gives CIF 13). -/
theorem terminal8_not_redundant : 10 ≤ cif [20, 20, 0] ∧ internalForExam [20, 20, 0] 0 true = false := by decide

/-- With rounding, a CIF of 10 is reached with two of three years below 10 (9, 9, 12 → 10). -/
theorem cif_rounding_lifts : cif [9, 9, 12] = 10 ∧ cif [9, 10] = 10 := by decide

/-- A three-year CIF never falls below the lowest year nor exceeds the highest. -/
theorem cif_between (a b c : Nat) :
    min a (min b c) ≤ cif [a, b, c] ∧ cif [a, b, c] ≤ max a (max b c) := by
  simp only [cif, meanGrades, roundMean, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil]
  constructor
  · apply (Nat.le_div_iff_mul_le (by omega)).2
    simp only [Nat.min_def]; split <;> split <;> (try split) <;> omega
  · apply Nat.le_of_lt_succ
    apply (Nat.div_lt_iff_lt_mul (by omega)).2
    simp only [Nat.max_def]; split <;> split <;> (try split) <;> omega

/-- Source: Portaria 226-A/2018 [decreto] art. 28 n.º 10 (vigor 2023-09-09). Excluded by absences: exam only in the
same school year, 2nd phase, as autoproposto; n.º 13: improvement in the year of completion (2nd phase) or the next
year (both phases), same exam code (n.º 15), not after foreign approval (n.º 16). -/
def examAdmissible (excluded sameYear : Bool) (phase : Nat) (improvement : Bool) (yearDone year : Nat)
    (sameCode foreign : Bool) : Bool :=
  (!excluded || (sameYear && phase == 2)) &&
  (!improvement ||
    (((year == yearDone && phase == 2) || (year == yearDone + 1 && (phase == 1 || phase == 2))) &&
      sameCode && !foreign))

/-! ## Art. 30 — approval and transition -/

/-- Source: Portaria 226-A/2018 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Approval: CFD ≥ 10 and, for
multi-year subjects, terminal-year CAF ≥ 8 (n.º 2). -/
def approved (cfd : Nat) (multiYear : Bool) (terminalCaf : Nat) : Bool :=
  decide (10 ≤ cfd) && (!multiYear || decide (8 ≤ terminalCaf))

/-- One subject for the transition count. -/
structure Subj where
  below10 : Bool             -- some CAF or CFD of the year below 10 (counted once, al. d))
  excludedOrAnnulled : Bool  -- al. c)
  emrAssiduous : Bool        -- al. e): Educação Moral e Religiosa attended with assiduity
  deriving Repr

/-- Source: Portaria 226-A/2018 [decreto] art. 30 n.º 3 c)–e) (vigor 1900-01-01). Whether a subject counts against
transition. -/
def Subj.counts (s : Subj) : Bool := !s.emrAssiduous && (s.below10 || s.excludedOrAnnulled)

/-- Source: Portaria 226-A/2018 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Transition: grade below 10 in at most
two subjects. -/
def transits (ss : List Subj) : Bool := (ss.filter Subj.counts).length ≤ 2

/-- Source: Portaria 226-A/2018 [decreto] art. 30 n.º 3 a) (vigor 1900-01-01). Progress in a subject: CAF ≥ 10, or
the student transits with CAF ≥ 8 in it, except b) a trienal with CAF < 10 in both the 10.º and 11.º years. -/
def progresses (transit : Bool) (caf : Nat) (trienalBothBelow10 : Bool) : Bool :=
  decide (10 ≤ caf) || (transit && decide (8 ≤ caf) && !trienalBothBelow10)

/-- Source: Portaria 226-A/2018 [decreto] art. 30 n.º 3 g) (vigor 1900-01-01). EMR after exclusion by absences:
special school test (f)), approved with 10 or more. -/
def emrSpecialApproved (grade : Nat) : Bool := decide (10 ≤ grade)

/-- Adding an EMR subject attended with assiduity never changes the transition outcome. -/
theorem emr_irrelevant (ss : List Subj) (b x : Bool) :
    transits (⟨b, x, true⟩ :: ss) = transits ss := by
  simp [transits, Subj.counts]

/-- A third subject below 10 always blocks transition. -/
theorem three_below_retains (a b c : Subj) (ss : List Subj)
    (ha : a.counts = true) (hb : b.counts = true) (hc : c.counts = true) : transits (a :: b :: c :: ss) = false := by
  simp [transits, ha, hb, hc]

/-! ## Art. 31 — special grading situations -/

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Annual subject in which fewer classes
were given than foreseen for eight full weeks: approved without a grade. -/
def shortYear (given eightWeeks : Nat) : Bool := decide (given < eightWeeks)

/-- Outcome of the final-grade computation of art. 31 n.º 4. -/
inductive CfdOutcome | grade (g : Nat) | mustSitPEF
  deriving DecidableEq, Repr

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 4 (vigor 1900-01-01). CFD of a multi-year non-exam subject
with unclassified years: the single grade or rounded mean of the classified years; below 10 → PEF (same rule in
n.º 17 c)). -/
def cfdShort (classified : List Nat) : CfdOutcome :=
  if classified = [] then .mustSitPEF
  else if meanGrades classified < 10 then .mustSitPEF else .grade (meanGrades classified)

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 6 (vigor 1900-01-01). Exam subject with fewer than eight weeks
of classes: CIF = mean of the classified years, or the exam grade when no year is classified (n.º 17 d) idem). -/
def cifShort (exam : Nat) (classified : List Nat) : Nat :=
  if classified = [] then exam else meanGrades classified

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 12 (vigor 1900-01-01). CAF after a single attended period:
(CF + PEA) / 2, kept exactly in half points; n.º 10: no PEA where the student sits a national exam that year, and
then n.º 14: CAF = CF. Result in half points. -/
def cafSinglePeriodHalf (cf pea : Nat) (examThisYear : Bool) : Nat :=
  if examThisYear then 2 * cf else cf + pea

/-- Note: the unstated rounding of n.º 12 decides the pass mark (CF 10, PEA 9 → 9,5). -/
theorem caf12_rounding_matters :
    cafSinglePeriodHalf 10 9 false = 19 ∧ (19 + 1) / 2 = 10 ∧ 19 / 2 = 9 := by decide

/-- Where a CIF of art. 31 comes from. -/
inductive CifSource | n6 | n12 | n17d
  deriving DecidableEq, Repr

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 18 (vigor 1900-01-01). A CIF «calculada nos
termos do n.º 12 e da alínea d) do n.º 17» below 10 is not considered for the CFD. Reading used:
the CIF of n.º 6, which n.º 18 does not name, stays out. -/
def cifDiscarded (src : CifSource) (cifv : Nat) : Bool :=
  (src == .n12 || src == .n17d) && decide (cifv < 10)

/-- Finding (depends on the reading): the same inputs give the same CIF under n.º 6 and n.º 17 d),
but a CIF below 10 is discarded from the CFD only in the 17 d) case, if n.º 18 leaves out the CIF of
n.º 6. If its «n.º 12» reaches that CIF, both are discarded. -/
theorem n18_asymmetry (exam : Nat) (classified : List Nat) (h : cifShort exam classified < 10) :
    cifDiscarded .n17d (cifShort exam classified) = true ∧
    cifDiscarded .n6 (cifShort exam classified) = false := by
  simp [cifDiscarded, h]

/-- Source: Portaria 226-A/2018 [decreto] art. 31 n.º 16 (vigor 1900-01-01). Only one period assessed, by the
school's sole fault: the student opts for that period's grade (a)) or no CAF (b)); n.º 8: a later grade obtained
under n.ºs 2, 5, 7 counts only if it benefits the student. -/
def optionalGrade (periodGrade : Nat) (takeIt : Bool) : Option Nat := if takeIt then some periodGrade else none

/-! ## Art. 34 — conselho de turma -/

/-- Source: Portaria 226-A/2018 [decreto] art. 34 n.º 4 (vigor 1900-01-01). When the meeting fails (no quorum or
missing elements) a new one is convened within at most 48 hours (times in hours); n.º 6: deliberations by consensus. -/
def reconveneOk (failedAt newAt : Nat) : Bool := decide (newAt ≤ failedAt + 48)

/-- Source: Portaria 226-A/2018 [decreto] art. 34 n.º 6 (vigor 1900-01-01). A deliberation stands only with the
consensus of all teachers (voting members); n.º 7 others take part without vote. -/
def deliberationOk (votes : List Bool) : Bool := votes.all id

/-! ## Art. 36 — review of 3rd-period decisions -/

/-- Source: Portaria 226-A/2018 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Request deadline: 3 business days
counted from the day after the posting of the grades; n.º 3: late or unreasoned requests are rejected outright;
n.º 1: only 3rd-period decisions, by the guardian or the student of age. -/
def reviewAdmissible (C : Cal) (posted filed : Nat) (thirdPeriod reasoned byGuardianOrAdult : Bool) : Bool :=
  thirdPeriod && byGuardianOrAdult && reasoned && decide (filed ≤ addC C.biz posted 3)

/-- Source: Portaria 226-A/2018 [decreto] art. 36 n.º 4 (vigor 1900-01-01). Last day for the extraordinary meeting:
5 business days after acceptance. -/
def meetingDeadline (C : Cal) (accepted : Nat) : Nat := addC C.biz accepted 5

/-- Source: Portaria 226-A/2018 [decreto] art. 36 n.º 7 (vigor 1900-01-01). Last day for notifying the decision
(registered letter): 30 business days from receipt of the request. -/
def decisionDeadline (C : Cal) (received : Nat) : Nat := addC C.biz received 30

/-- Source: Portaria 226-A/2018 [decreto] art. 36 n.º 8 (vigor 1900-01-01). Recurso hierárquico to the DGEstE:
within 5 business days of receipt of the answer, and only on grounds of vício de forma. -/
def appealOk (C : Cal) (answerReceived filed : Nat) (formDefect : Bool) : Bool :=
  formDefect && decide (filed ≤ addC C.biz answerReceived 5)

/-- The meeting deadline falls within the decision deadline whenever acceptance is no later than the 25th business
day after receipt (every calendar). -/
theorem review_meeting_fits (C : Cal) (received accepted : Nat)
    (h : accepted ≤ addC C.biz received 25) : meetingDeadline C accepted ≤ decisionDeadline C received := by
  unfold meetingDeadline decisionDeadline
  rw [show 30 = 25 + 5 from rfl, addC_add]
  exact addC_mono_s _ h 5

/-! ## Art. 39 — enrolment -/

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Enrolment in the 12.º year in a trienal
is refused after grades below 10 in two consecutive curricular years; n.º 1: a CAF of 9 or 8 otherwise does not
block enrolment in the next year. -/
def enrolTrienal12Ok (twoConsecutiveBelow10 : Bool) : Bool := !twoConsecutiveBelow10

/-- Art. 39 n.º 1–2 agree with art. 30 n.º 3 a)–b): a transiting student with 8 or 9 progresses and may enrol
unless the trienal rule bites, and then neither progresses nor enrols. -/
theorem art39_matches_art30 (caf : Nat) (h8 : 8 ≤ caf) (b : Bool) :
    progresses true caf b = (decide (10 ≤ caf) || enrolTrienal12Ok b) := by
  cases b <;> simp [progresses, enrolTrienal12Ok, h8]

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 5 (vigor 1900-01-01). At most three enrolments for the same
school year of the same course (another secondary course is allowed). -/
def enrolCountOk (previousSameYear : Nat) (sameCourse : Bool) : Bool := !sameCourse || decide (previousSameYear < 3)

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 6 (vigor 1900-01-01). Whoever has completed 20 by the first day
of the school year may enrol only in adult offers, except (n.º 7) who transited and did not interrupt studies in the
last school year, or who enrols right after attending the 12.º in one or two subjects to complete secondary. -/
def regularEnrolOk (birth start : Date) (transitedNoBreak : Bool) (completingAfter12 : Bool) (nSubjects : Nat) :
    Bool :=
  let turned20 : Bool := decide ((⟨birth.y + 20, birth.m, birth.d⟩ : Date) ≤ start)
  !turned20 || transitedNoBreak || (completingAfter12 && 1 ≤ nSubjects && nSubjects ≤ 2)

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 9 (vigor 1900-01-01). After completing a course: other subjects
if there is a vacancy, at most two annual subjects of the specific component; n.º 10: they count for the final
average by option if started the year after completion, in the plan of the completed course and finished in the
normal cycle. -/
def afterCourseOk (vacancy : Bool) (annualSpecific : Nat) : Bool := vacancy && decide (annualSpecific ≤ 2)

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 10 (vigor 1900-01-01). Whether such a grade may count. -/
def afterCourseCounts (startYear completionYear : Nat) (inPlan inCycle optIn : Bool) : Bool :=
  optIn && startYear == completionYear + 1 && inPlan && inCycle

/-- Source: Portaria 226-A/2018 [decreto] art. 39 n.º 4 (vigor 1900-01-01). A transiting student who did not
progress or pass in one or two subjects may renew enrolment in that curricular year (school availability). -/
def renewOk (transit : Bool) (notProgressed : Nat) (available : Bool) : Bool :=
  transit && 1 ≤ notProgressed && notProgressed ≤ 2 && available

end Law.Acts.Portaria_226_A_2018.P007
