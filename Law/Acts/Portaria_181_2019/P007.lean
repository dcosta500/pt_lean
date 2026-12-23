import Law.Common

/-!
# Portaria 181/2019 — innovation plans (gestão superior a 25 % das matrizes curriculares-base)

arts. 2, 4, 6, 9–11, 12-A, 12-B, 12-D

## Formalized
* art. 2 n.º 1 / art. 4 n.º 1, n.º 2, n.º 8 — the share of the base matrix a school manages, its
  denominator (weekly matrices: total hours × number of school weeks; cycle-of-training matrices:
  total for the cycle), and the "> 25 %" threshold that makes the Portaria applicable.
* art. 4 n.º 4 f) — inter-class management within the total weekly load, where applicable.
* art. 6 n.º 3 — total-hours conditions a) b) (exact preservation) and c) (balance, a judgment
  input).
* art. 9 — submission deadline (30 March, late submission only on an unforeseeable event: n.os 1–2),
  elements verified by the opinion (n.º 4), mandatory prior technical appraisal (n.º 5), 45
  business-day opinion deadline (n.º 6), prior hearing before an unfavourable opinion (n.º 7),
  addenda (at most two, scope/duration only, not for art. 7 plans: n.os 10–11).
* art. 10 — decision deadlines: 55 business days (plan, art. 9 n.º 3) and 30 business days
  (addendum, art. 9 n.º 12), counted from the day after receipt.
* art. 11 n.º 2 — start of operation communicated at least 15 business days in advance, after the
  decision deadlines have run.
* art. 12-A n.os 2–3 — when the plan must list curricular components and their disciplines/UC/UFCD.
* art. 12-B n.os 5 and 6 and art. 12-D n.º 4 — a base discipline (or reference UC/UFCD) mobilised in
  more than one plan discipline is admitted only if one of them is autonomous, and only that one is
  graded.
* art. 12-B n.os 8 and 9 — when the plan must identify equivalence-to-attendance exams (PEF).

## Modelling choices
* Percentages are kept exact as a rational comparison: share `m / t > 25 %` iff `4 * m > t` (hours,
  `Nat`).
* Business days are modelled as ordinals on a business-day calendar (`Nat`), so "day after receipt +
  k business days" is `receipt + k`; holidays are left to the caller's calendar.
* "Acontecimentos imprevisíveis", "adequação", "equilíbrio" are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* art. 12-B n.º 2 refers to the aggregating discipline created under «subalínea ii) da alínea b) do
  n.º 4 do artigo 4.º»; in the DB text art. 4 n.º 4 b) has no sub-paragraphs and aggregating
  disciplines are created by c) ii). The words «disciplina agregadora» identify the rule
  unambiguously, so this is a drafting slip.
* art. 9 n.º 2 sets no outer limit on late submissions; art. 9 n.º 9 makes amendment proposals
  follow n.os 1–7, including the 30 March deadline.
* art. 9 n.º 6 (45 days for the opinion) fits inside art. 10's 55 days (theorem
  `opinion_deadline_within_decision`).
* art. 11 n.º 2 ties the communication only to the elapse of the decision deadlines ("Decorridos os
  prazos"), not to an express authorisation; we encode exactly that timing condition and leave
  authorisation as an input.

## Left out
Triaged: arts. 1, 3, 5 (no decidable rule).

Not encoded in the other articles: art. 2 n.º 2 (safeguard of the private-school statute); art. 4
n.os 3, 4 a) to e) and g), and 7 (grounds, open list of options); art. 6 n.os 1, 2, 4 and 5
(curricular orientation, identification of disciplines, participation of pupils and parents); art. 9
n.º 3 (EduQA's opinion), n.º 8 (changes after self-evaluation) and n.º 9 (their procedure, for which
see the notes), except the decision period of these changes, which is that of `.plan`; art. 11 n.os
1, 3 and 4 (notices and publicity); art. 12-A n.os 1 and 4 to 6 (applicable rules, correspondence of
disciplines, base matrix of professional courses, diploma); art. 12-B n.os 1 to 4 and 7
(correspondence of disciplines) and the grading scale of n.º 8; art. 12-D n.os 1 to 3
(correspondence and organisation of disciplines).
-/

namespace Law.Acts.Portaria_181_2019.P007

/-! ## Art. 4 n.º 8 / art. 2 — share of the base matrix managed -/

/-- How the base matrix organises its hours. -/
inductive MatrixOrg
  | weekly (hoursPerWeekTotal : Nat) (schoolWeeks : Nat)
  | trainingCycle (cycleTotalHours : Nat)
  deriving Repr, DecidableEq

/-- Source: Portaria 181/2019 [corpo] art. 4 n.º 8 a) b) (vigor 2021-12-18). Denominator for the
percentage: weekly matrices multiply the total load of the cycle/level by the number of school
weeks; cycle-of-training matrices use the total load of that cycle. -/
def baseLoad : MatrixOrg → Nat
  | .weekly h w => h * w
  | .trainingCycle t => t

/-- Source: Portaria 181/2019 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The Portaria applies when the
plan requires managing more than 25 % of the total load of the base matrix: `managed / total > 1/4`.
Also art. 4 n.º 1–2 (vigor 2021-12-18): the school chooses the percentage it intends to manage. -/
def exceeds25 (managedHours : Nat) (org : MatrixOrg) : Bool :=
  decide (4 * managedHours > baseLoad org)

/-- Source: Portaria 181/2019 [corpo] art. 4 n.º 1 (vigor 2021-12-18). Management above 25 % is
conferred only at the school's own initiative, for a curricular/pedagogical/organisational
innovation plan. -/
def mayManageAbove25 (schoolInitiative : Bool) (managedHours : Nat) (org : MatrixOrg) : Bool :=
  schoolInitiative && exceeds25 managedHours org

/-- Exactly 25 % does not trigger the Portaria ("superior a 25 %"). -/
theorem exactly_quarter_not_covered (h w : Nat) :
    exceeds25 (h * w / 4) (.weekly h w) = false := by
  simp only [exceeds25, baseLoad, decide_eq_false_iff_not]
  omega

/-- Applicability is monotone in the managed hours. -/
theorem exceeds25_mono (a b : Nat) (org : MatrixOrg) (hab : a ≤ b)
    (ha : exceeds25 a org = true) : exceeds25 b org = true := by
  simp only [exceeds25, decide_eq_true_eq] at *
  omega

/-! ## Art. 6 n.º 3 — total-hours conditions -/

/-- Source: Portaria 181/2019 [corpo] art. 6 n.º 3 a) b) c) (vigor 2021-12-18). The plan must keep
exactly the total load of the cycle/level (or of the training cycle) and distribute annual loads in
a balanced way (`balanced`, a judgment). -/
def hoursConditionsMet (baseTotal planTotal : Nat) (balanced : Bool) : Bool :=
  planTotal == baseTotal && balanced

/-- Source: Portaria 181/2019 [corpo] art. 4 n.º 4 f) (vigor 2021-12-18). Inter-class management may
not exceed the total weekly load, where applicable. -/
def interClassWithinWeekly (applicable : Bool) (weeklyTotal used : Nat) : Bool :=
  !applicable || decide (used ≤ weeklyTotal)

/-! ## Art. 9 — procedure -/

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 1 (vigor 2026-03-26). Proposals are submitted to
EduQA by 30 March of each year. -/
def submissionDeadline (year : Nat) : Date := ⟨year, 3, 30⟩

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 1 n.º 2 (vigor 2026-03-26). A proposal approved by
the school's management bodies is admissible if submitted by 30 March of the year, or later when
caused by unforeseeable events a diligent school could not have foreseen (no outer limit stated). -/
def submissionAdmissible (approvedByBodies : Bool) (year : Nat) (submitted : Date)
    (unforeseeableEvent : Bool) : Bool :=
  approvedByBodies && (decide (submitted ≤ submissionDeadline year) || unforeseeableEvent)

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 6 (vigor 2026-03-26). Maximum time for EduQA's
opinion, in business days. -/
def opinionDeadlineBD : Nat := 45

/-- Elements the opinion verifies (art. 9 n.º 4). -/
structure OpinionChecks where
  adequacy : Bool                 -- a) adequação aos objetivos e metas
  -- b) aprovação em Conselho Pedagógico (disciplinas de 4.º n.º 4 c) i))
  newDisciplinesCPApproved : Bool
  arts5and6Observed : Bool        -- c) artigos 5.º, 6.º (e 6.º-A, 7.º quando aplicável)
  monitoringForeseen : Bool       -- d) monitorização e autoavaliação (artigo 8.º)

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 4 (vigor 2026-03-26). The four elements on which
the opinion bears; all must be verified for a favourable opinion. -/
def opinionElementsVerified (c : OpinionChecks) : Bool :=
  c.adequacy && c.newDisciplinesCPApproved && c.arts5and6Observed && c.monitoringForeseen

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 5 n.º 7 (vigor 2026-03-26). Procedural
preconditions of the opinion: a prior technical appraisal when the plan touches matters of other
Ministry bodies (e.g. AGSE), and a prior hearing when an unfavourable opinion is intended. -/
def opinionProcedureValid (touchesOtherBodies technicalAppraisalDone : Bool)
    (intendedFavourable priorHearingHeld : Bool) : Bool :=
  (!touchesOtherBodies || technicalAppraisalDone) && (intendedFavourable || priorHearingHeld)

/-- Source: Portaria 181/2019 [corpo] art. 9 n.º 10 n.º 11 (vigor 2026-03-26). Addenda: at most two,
only on scope (e.g. school years covered) and/or duration, and not for art. 7 plans (alternative
curricular paths). `priorAddenda` counts addenda already presented. -/
def addendumAdmissible (priorAddenda : Nat) (onlyScopeOrDuration isArt7Plan : Bool) : Bool :=
  decide (priorAddenda < 2) && onlyScopeOrDuration && !isArt7Plan

theorem third_addendum_refused (s a : Bool) : addendumAdmissible 2 s a = false := by
  simp [addendumAdmissible]

/-! ## Art. 10 — decision deadlines -/

inductive ProposalKind
  | plan      -- authorisation by the member of Government (art. 9 n.º 3), also amendments (n.º 9)
  | addendum  -- authorisation by EduQA (art. 9 n.º 12)
  deriving Repr, DecidableEq

/-- Source: Portaria 181/2019 [corpo] art. 10 (vigor 2026-03-26). Maximum decision period in
business days: 55 for plans (art. 9 n.º 3), 30 for addenda (art. 9 n.º 12). -/
def decisionDeadlineBD : ProposalKind → Nat
  | .plan => 55
  | .addendum => 30

/-- Source: Portaria 181/2019 [corpo] art. 10 (vigor 2026-03-26). Last business day for the
decision, counting from the day after EduQA receives the proposal (`receipt` is a business-day
ordinal). -/
def decisionLastDay (k : ProposalKind) (receipt : Nat) : Nat := receipt + decisionDeadlineBD k

/-- The 45-day opinion window (art. 9 n.º 6) fits within the 55-day decision window (art. 10),
leaving at least 10 business days for the ministerial decision. -/
theorem opinion_deadline_within_decision :
    opinionDeadlineBD + 10 = decisionDeadlineBD .plan := by decide

/-! ## Art. 11 n.º 2 — communication of start -/

/-- Source: Portaria 181/2019 [corpo] art. 11 n.º 2 (vigor 2026-03-26). Once the decision period has
run, the school communicates the start of the plan or addendum to EduQA at least 15 business days in
advance. All days are business-day ordinals. -/
def startCommunicationTimely (k : ProposalKind) (receipt communicated start : Nat) : Bool :=
  decide (decisionLastDay k receipt ≤ communicated) && decide (communicated + 15 ≤ start)

/-- Earliest start of a plan: 55 + 15 = 70 business days after receipt. -/
theorem plan_earliest_start (receipt c s : Nat)
    (h : startCommunicationTimely .plan receipt c s = true) : receipt + 70 ≤ s := by
  simp [startCommunicationTimely, decisionLastDay, decisionDeadlineBD] at h
  omega

/-! ## Art. 12-A n.os 2–3 — identification of components -/

inductive Offer
  | basicGeneral
  | basicArtistic
  | other
  deriving Repr, DecidableEq

/-- Source: Portaria 181/2019 [corpo] art. 12-A n.º 2 n.º 3 (vigor 1900-01-01). Whether the plan
must indicate the curricular/training components of its matrix and their disciplines/UC/UFCD:
always, except general basic education, and except basic artistic courses outside the specialised
artistic component. -/
def mustListComponents (o : Offer) (isSpecialisedArtisticComponent : Bool) : Bool :=
  match o with
  | .basicGeneral => false
  | .basicArtistic => isSpecialisedArtisticComponent
  | .other => true

/-! ## Art. 12-B n.º 6 / 12-D n.º 4 — mobilisation in more than one discipline -/

/-- One plan discipline in which a base discipline (or reference UC/UFCD) is mobilised. -/
structure PlanDiscipline where
  autonomous : Bool
  deriving Repr, DecidableEq

/-- Source: Portaria 181/2019 [corpo] art. 12-B n.º 6 (vigor 1900-01-01). Mobilising a base
discipline's essential learning in several plan disciplines is admitted only if one of them is an
autonomous discipline. Also art. 12-D n.º 4 (vigor 1900-01-01), same rule for reference UC/UFCD in
professional courses. -/
def mobilisationAdmitted (ds : List PlanDiscipline) : Bool :=
  decide (ds.length ≤ 1) || ds.any (·.autonomous)

/-- Source: Portaria 181/2019 [corpo] art. 12-B n.º 5 n.º 6 (vigor 1900-01-01). The plan discipline
whose grade counts for the base discipline: when several, only the autonomous one (12-B n.º 6 / 12-D
n.º 4); when only one (e.g. an aggregating discipline), its grade is that of the base discipline
(12-B n.º 5). -/
def gradedDiscipline (ds : List PlanDiscipline) : Option PlanDiscipline :=
  match ds with
  | [d] => some d
  | _ => ds.find? (·.autonomous)

/-- If mobilisation is admitted and nonempty, some plan discipline carries the grade. -/
theorem admitted_has_graded (ds : List PlanDiscipline) (hne : ds ≠ [])
    (h : mobilisationAdmitted ds = true) : (gradedDiscipline ds).isSome = true := by
  match ds, hne, h with
  | [d], _, _ => rfl
  | d₁ :: d₂ :: rest, _, h =>
    simp only [mobilisationAdmitted, List.length_cons, Bool.or_eq_true, decide_eq_true_eq] at h
    rcases h with h | h
    · omega
    · obtain ⟨x, hx, hxa⟩ := List.any_eq_true.mp h
      exact List.find?_isSome.mpr ⟨x, hx, hxa⟩

/-- Source: Portaria 181/2019 [corpo] art. 12-B n.º 8 n.º 9 (vigor 1900-01-01). The plan must
identify equivalence-to-attendance exams (PEF) for disciplines created under art. 4 n.º 4 c), except
aggregating disciplines that include a discipline subject to a final exam (prova final). -/
def mustIdentifyPEF (createdUnder4_4c aggregatesFinalExamDiscipline : Bool) : Bool :=
  createdUnder4_4c && !aggregatesFinalExamDiscipline

end Law.Acts.Portaria_181_2019.P007
