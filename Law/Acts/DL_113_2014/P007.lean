import Law.Common

/-!
# DL 113/2014 (special contests for access to higher education): types, conditions, weights, vacancies, validity

## Articles formalized
DL 113/2014 [corpo] art. 3 (the five special contests and who they serve), 4 (scope of the contest of 3 n.º 2 a):
approval in the "maiores de 23" exams), 8 (specific conditions for diploma-of-technological-specialisation holders:
polytechnic = institutional conditions; university licenciatura / mestrado integrado = national exams for the
required entrance tests, each at or above the institutional minimum), 13-C (dual-certification and specialised
artistic courses: weights ≥ 50 % / ≥ 20 % / ≤ 30 %, and 95 points out of 200 in each element), 16 (a contest is valid
only for the academic year it refers to), 25 (≥ 5 % of the institution's admission limit for the "maiores de 23"
contest; special vacancies only for pairs also open in the general regime; minimum by despacho), 28 (entry into force
the day after publication; application from 2014-2015; art. 8 only after 2015-2016).

## Modelling choices and readings
* An academic year is identified by its starting calendar year (2014 = 2014-2015).
* Art. 28 n.º 2: "realizados após o ano letivo de 2015-2016" is read as contests for academic years after 2015-2016,
  i.e. from 2016-2017 (`art8Applies`).
* Art. 8 n.º 2: the required entrance tests and the institutional minimum (fixed under art. 25 of DL 296-A/98, not
  read here) are parameters; a candidate's exam results are `Option Nat` on the 0-200 scale (none = not taken).
  Art. 8 n.º 1 conditions are a `Bool` input fixed by the institution.
* Art. 13-C n.º 1: weights are whole percentages; reading: the three weights sum to 100 (the article only bounds
  each one). Alínea c) has a maximum and no minimum, so its weight may be 0; then no c) test exists and n.º 2 applies
  only to the elements actually used (`elementsOk`).
* Art. 25 n.º 2: "não pode ser inferior a 5 %" encoded exactly as `100 * vagas ≥ 5 * limite`.
* Judgment-free organisational parts (who fixes the despacho, communication to DGES) are left as text.

## Theorems
* `art13C_weight_ranges`: under the reading that weights sum to 100, a) lies in [50, 80], b) in [20, 50].
* `art13C_score_at_least_95`: n.º 2 implies the weighted application grade is at least 95 points; the converse fails
  (`art13C_average_not_enough`): a 94 in one element excludes even with a high weighted average.
* `art25_needs_general_regime_pair`: n.º 2 with n.º 4 forces, whenever the admission limit is positive, at least one
  pair of the institution to be open in the general regime.
* `art8_polytechnic_no_exams`: for a polytechnic licenciatura art. 8 requires no national exam at all.
* `art8_not_before_2016`: the exam conditions of art. 8 n.º 2 do not bind contests up to 2015-2016.

## Notes (not findings)
* Art. 25 n.º 1 lets a despacho fix the *maximum* number of special-contest vacancies while n.º 2 imposes a 5 %
  *minimum* for the "maiores de 23" contest; a despacho is subordinate to the decree-law, so the minimum prevails.
* Art. 8 n.º 3-6, art. 22 n.º 2, art. 25 n.º 5, 7, 8 are revoked in the DB text.
* Art. 13-C n.º 1 says "licenciatura ou integrado de mestrado" (word-order slip for "mestrado integrado").

## Findings
None.

## Left out
Art. 5 and 22 (triaged), art. 8 n.º 7 and 13-C n.º 3-5 (documents, homologation by CNAES, communication and
publication by DGES), art. 25 n.º 6 (reversion of unfilled vacancies on the terms of the contest regulations).
-/

namespace Law.Acts.DL_113_2014.P007

open Law

/-- Source: DL 113/2014 [corpo] art. 3 n.º 2 (vigor 2020-04-07). The five special contests (alíneas a)-e)). -/
inductive SpecialContest
  | maiores23            -- a) approved in the "maiores de 23" exams
  | especTecnologica     -- b) diploma de especialização tecnológica
  | tecnicoSupProf       -- c) diploma de técnico superior profissional
  | outrosCursosSup      -- d) other higher-education courses
  | duplaCertificacao    -- e) dual-certification secondary and specialised artistic courses
  deriving DecidableEq, Repr

/-- A candidate's qualification situation (art. 3 n.º 1: "situações habilitacionais específicas"). -/
structure Qualifications where
  approvedM23Exams : Bool   -- provas DL 64/2006
  hasDET : Bool
  hasTeSP : Bool
  hasOtherHigherCourse : Bool
  hasDualCertOrArtistic : Bool
  deriving Repr

/-- Source: DL 113/2014 [corpo] art. 3 n.º 1 (vigor 2020-04-07). Each special contest is open to the candidates
    with the matching qualification of n.º 2.
    Source: DL 113/2014 [corpo] art. 4 (vigor 1900-01-01). The contest of 3 n.º 2 a) covers exactly the students
    approved in the "maiores de 23" exams created by DL 64/2006. -/
def eligible (q : Qualifications) : SpecialContest → Bool
  | .maiores23 => q.approvedM23Exams
  | .especTecnologica => q.hasDET
  | .tecnicoSupProf => q.hasTeSP
  | .outrosCursosSup => q.hasOtherHigherCourse
  | .duplaCertificacao => q.hasDualCertOrArtistic

/-- No candidate without any specific qualification is eligible for any special contest (art. 3 n.º 1). -/
theorem no_qualification_no_contest (c : SpecialContest) :
    eligible ⟨false, false, false, false, false⟩ c = false := by
  cases c <;> rfl

/-! ## Art. 28: entry into force and temporal application -/

/-- Publication date in the Diário da República (header of the act shown by the DB). -/
def publication : Date := ⟨2014, 7, 16⟩

/-- Source: DL 113/2014 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Entry into force the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2014, 7, 17⟩ := by decide +kernel

/-- Source: DL 113/2014 [corpo] art. 28 n.º 2 (vigor 1900-01-01). The act applies to special contests for the
    academic year 2014-2015 and later (year = starting calendar year). -/
def actApplies (academicYear : Nat) : Bool := academicYear ≥ 2014

/-- Source: DL 113/2014 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Exception: art. 8 applies only to contests after
    the academic year 2015-2016 (read: from 2016-2017). -/
def art8Applies (academicYear : Nat) : Bool := academicYear > 2015

/-! ## Art. 8: specific conditions (holders of a diploma de especialização tecnológica) -/

inductive InstitutionKind | politecnico | universitario
  deriving DecidableEq, Repr

inductive Cycle | licenciatura | mestradoIntegrado
  deriving DecidableEq, Repr

/-- Data for an art. 8 application. -/
structure Art8Application where
  kind : InstitutionKind          -- polytechnic includes polytechnic units within universities and associations
  cycle : Cycle
  academicYear : Nat
  institutionalConditionsMet : Bool  -- n.º 1: conditions fixed by the competent body
  requiredTests : List Nat           -- entrance tests of the general regime (DL 296-A/98), by id
  examGrade : Nat → Option Nat       -- national secondary exam grade (0-200), none = not taken
  institutionalMinimum : Nat         -- art. 25 DL 296-A/98, fixed by the institution

/-- n.º 2 a)-b): every required entrance test was taken as a national exam with a grade not below the minimum. -/
def examsOk (a : Art8Application) : Bool :=
  a.requiredTests.all fun t => match a.examGrade t with
    | some g => decide (g ≥ a.institutionalMinimum)
    | none => false

/-- Source: DL 113/2014 [corpo] art. 8 n.º 1 (vigor 2023-08-01). Polytechnic licenciatura: subject to the
    conditions fixed by the institution.
    Source: DL 113/2014 [corpo] art. 8 n.º 2 (vigor 2023-08-01). University licenciatura or mestrado integrado:
    conditional on the national exams for the required tests, each at or above the institutional minimum.
    Art. 28 n.º 2: none of this binds contests up to 2015-2016 (`none` = art. 8 not applicable). -/
def art8Condition (a : Art8Application) : Option Bool :=
  if !art8Applies a.academicYear then none
  else match a.kind, a.cycle with
    | .politecnico, .licenciatura => some a.institutionalConditionsMet
    | .universitario, _ => some (examsOk a)
    | .politecnico, .mestradoIntegrado => none   -- not covered by art. 8

/-- For a polytechnic licenciatura, exam results are irrelevant to art. 8. -/
theorem art8_polytechnic_no_exams (a : Art8Application) (g : Nat → Option Nat)
    (h : a.kind = .politecnico) (hc : a.cycle = .licenciatura) :
    art8Condition { a with examGrade := g } = art8Condition a := by
  simp [art8Condition, h, hc]

theorem art8_not_before_2016 (a : Art8Application) (h : a.academicYear ≤ 2015) :
    art8Condition a = none := by
  have : art8Applies a.academicYear = false := by simp [art8Applies]; omega
  simp [art8Condition, this]

/-- A university candidate missing any required exam fails n.º 2. -/
theorem art8_missing_exam_fails (a : Art8Application) (t : Nat) (ht : t ∈ a.requiredTests)
    (hg : a.examGrade t = none) (hk : a.kind = .universitario) (hy : a.academicYear > 2015) :
    art8Condition a = some false := by
  have hy' : art8Applies a.academicYear = true := by simp [art8Applies]; omega
  have : examsOk a = false := by
    simp only [examsOk, List.all_eq_false]
    exact ⟨t, ht, by simp [hg]⟩
  simp [art8Condition, hy', hk, this]

/-! ## Art. 13-C: dual-certification and specialised artistic courses -/

/-- Weights fixed by the institution, in whole percentages. -/
structure Weights where
  wFinal : Nat    -- a) final course grade
  wProva : Nat    -- b) PAP / PAF / PAA etc.
  wTests : Nat    -- c) theoretical or practical tests
  deriving Repr

/-- Source: DL 113/2014 [corpo] art. 13-C n.º 1 (vigor 1900-01-01). a) ≥ 50 %, b) ≥ 20 %, c) ≤ 30 %; reading:
    the three weights sum to 100 %. -/
def Weights.valid (w : Weights) : Prop :=
  w.wFinal ≥ 50 ∧ w.wProva ≥ 20 ∧ w.wTests ≤ 30 ∧ w.wFinal + w.wProva + w.wTests = 100

theorem art13C_weight_ranges (w : Weights) (h : w.valid) :
    50 ≤ w.wFinal ∧ w.wFinal ≤ 80 ∧ 20 ≤ w.wProva ∧ w.wProva ≤ 50 := by
  unfold Weights.valid at h; omega

/-- Grades of the three elements on the 0-200 scale. -/
structure Grades where
  final : Nat
  prova : Nat
  tests : Nat
  deriving Repr

/-- Weighted application grade times 100 (exact, no rounding: the article leaves the formula to the institution). -/
def score100 (w : Weights) (g : Grades) : Nat :=
  w.wFinal * g.final + w.wProva * g.prova + w.wTests * g.tests

/-- Source: DL 113/2014 [corpo] art. 13-C n.º 2 (vigor 1900-01-01). At least 95 points out of 200 in each
    evaluation element used (c) only when it carries weight). -/
def elementsOk (w : Weights) (g : Grades) : Bool :=
  decide (g.final ≥ 95) && decide (g.prova ≥ 95) && (w.wTests == 0 || decide (g.tests ≥ 95))

theorem art13C_score_at_least_95 (w : Weights) (g : Grades) (hw : w.valid)
    (h : elementsOk w g = true) : score100 w g ≥ 95 * 100 := by
  unfold Weights.valid at hw
  simp only [elementsOk, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  have h1 := h.1.1
  have h2 := h.1.2
  have h3 := h.2
  unfold score100
  have a : w.wFinal * g.final ≥ w.wFinal * 95 := Nat.mul_le_mul_left _ h1
  have b : w.wProva * g.prova ≥ w.wProva * 95 := Nat.mul_le_mul_left _ h2
  have c : w.wTests * g.tests ≥ w.wTests * 95 := by
    by_cases hz : w.wTests = 0
    · rw [hz]; simp
    · exact Nat.mul_le_mul_left _ (h3.resolve_left hz)
  omega

/-- The weighted average does not compensate: 94 in the final grade excludes despite a weighted grade of 147 points (14 700 / 100). -/
theorem art13C_average_not_enough :
    elementsOk ⟨50, 20, 30⟩ ⟨94, 200, 200⟩ = false ∧ score100 ⟨50, 20, 30⟩ ⟨94, 200, 200⟩ = 14700 := by
  decide

/-! ## Art. 16: validity -/

/-- Source: DL 113/2014 [corpo] art. 16 (vigor 1900-01-01). A special contest held for one academic year is valid
    for enrolment only in that academic year. -/
def contestValidFor (contestYear enrolmentYear : Nat) : Bool := contestYear == enrolmentYear

/-! ## Art. 25: vacancies -/

/-- One pair institution/cycle of studies. -/
structure Pair where
  generalVacancies : Nat
  specialVacancies : Nat   -- special contests and change of pair (n.º 1 modalities)
  m23Vacancies : Nat       -- of which, contest 3 n.º 2 a)
  deriving Repr

/-- Source: DL 113/2014 [corpo] art. 25 n.º 4 (vigor 2023-08-01). Special-modality vacancies may be opened for a
    pair only if vacancies are also opened for it in the general regime. -/
def pairOk (p : Pair) : Bool :=
  decide (p.m23Vacancies ≤ p.specialVacancies) && (p.specialVacancies == 0 || p.generalVacancies > 0)

def totalM23 (ps : List Pair) : Nat := (ps.map (·.m23Vacancies)).sum

/-- Source: DL 113/2014 [corpo] art. 25 n.º 2 (vigor 2023-08-01). Total "maiores de 23" vacancies of the
    institution not below 5 % of its admission limit for all its cycles.
    Source: DL 113/2014 [corpo] art. 25 n.º 3 (vigor 2023-08-01). An optional minimum fixed by despacho for the
    modality (globally here). -/
def institutionOk (ps : List Pair) (admissionLimit : Nat) (despachoMinM23 : Option Nat) : Bool :=
  ps.all pairOk && decide (100 * totalM23 ps ≥ 5 * admissionLimit) &&
    (match despachoMinM23 with | some m => decide (totalM23 ps ≥ m) | none => true)

/-- Helper: a list of valid pairs with some "maiores de 23" vacancy contains a pair open in the general regime. -/
theorem exists_general_of_m23 (ps : List Pair) (hall : ∀ p ∈ ps, pairOk p = true)
    (hpos : totalM23 ps > 0) : ∃ p ∈ ps, p.generalVacancies > 0 := by
  induction ps with
  | nil => simp [totalM23] at hpos
  | cons p rest ih =>
    by_cases hp : p.m23Vacancies > 0
    · refine ⟨p, by simp, ?_⟩
      have := hall p (by simp)
      simp [pairOk] at this
      omega
    · have hr : totalM23 rest > 0 := by simp [totalM23] at hpos ⊢; omega
      obtain ⟨q, hq, hg⟩ := ih (fun x hx => hall x (List.mem_cons_of_mem _ hx)) hr
      exact ⟨q, List.mem_cons_of_mem _ hq, hg⟩

theorem art25_needs_general_regime_pair (ps : List Pair) (lim : Nat) (dm : Option Nat)
    (h : institutionOk ps lim dm = true) (hl : lim > 0) : ∃ p ∈ ps, p.generalVacancies > 0 := by
  simp only [institutionOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨hall, h5⟩, _⟩ := h
  exact exists_general_of_m23 ps hall (by omega)

end Law.Acts.DL_113_2014.P007
