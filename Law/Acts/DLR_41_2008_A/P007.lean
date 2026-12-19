import Law.Common

/-!
# DLR 41/2008/A (SIADAPRA, Azores public-administration performance appraisal), batch 007

## Articles formalized
* art. 4 j): who counts as a «trabalhador» (bond of at least six months, not in a management post).
* art. 9 n.º 3: the length of the appraisal cycle of each subsystem (SIADAPRA 1, 2, 3).
* art. 23 n.º 3: the 30-day deadline for the opinion on the hetero-appraisal reports.
* art. 28: when middle managers are appraised (end of commission), the six-month condition of the interim
  monitoring (n.º 3) and the annual SIADAPRA 3 track of n.º 6.
* art. 30 n.º 1 and art. 35-A: the 15 April deadline for the activity and synthetic reports.
* art. 35: middle-manager scoring (scales 5/3/1, at least three objectives and five competences, weights
  «Resultados» ≥ 75 % / «Competências» ≤ 25 %, weighted mean).
* art. 37 n.ºs 1 to 3: who appraises a middle manager of the 1st and 2nd grade.
* art. 42: the eligibility decision for a worker's appraisal (joint appraisal, regular appraisal, last relevant
  appraisal, curricular weighting).
* art. 42-A: the 10-day contracting deadline and the regular-rating rule of n.º 2.
* art. 43 n.ºs 2, 6, 7: request deadline (31 December), who appraises, the first fortnight of December notice.
* art. 49: competence scale, arithmetic mean and the one-level raise capped at 5.
* art. 50: worker weights («Resultados» ≥ 60 %, «Competências» ≤ 40 %) and the four menções.
* art. 52 n.ºs 4 and 5: extra holidays after four consecutive Excelente / Muito bom cycles.
* art. 59: composition of the comissão paritária, mandates, polling-station size, 48-hour designation, repetition.
* art. 65-A: 10 working days to fix missing parameters, then the evaluator's superior (or the CCA) does it.
* art. 70: request for the comissão paritária (10 working days, cannot be refused, 30-minute hearing, 10 working days).
* art. 71: homologation by 30 April (as a rule) and notice within 5 working days.
* art. 72: reclamação (10 working days to file, 10 working days to decide).
* art. 81: 30 November proposal of objectives, 15 December approval.
* art. 87: performances up to 31 December 2008 stay under DRR 11/84/A.

## Modelling choices and readings
* Scores are kept in thousandths (`milli`): 1 = 1000, 5 = 5000, as art. 35 n.º 12 / art. 50 n.º 7 express them
  «até às centésimas e, quando possível, milésimas». Means are truncated to the thousandth (the text gives no rounding
  rule).
* Weights are whole percentages and must add to 100 (a weighted mean). The despacho derogations (art. 35 n.º 13,
  art. 50 n.º 5) are a `Bool` input that lifts the default limits.
* Working-day periods (arts. 65-A, 70, 71, 72) take an already counted number of working days as input: no holiday
  calendar is modelled. Calendar-day periods (art. 23 n.º 3) use `Date.addDays`.
* Months of bond / service are whole months (art. 4 j), 28 n.º 3, 42, 42-A). Art. 42 n.º 2 «pelo menos seis meses»
  is `≥ 6`; art. 42-A n.º 2 «mais de seis meses» is `> 6`, so exactly six months of service does not trigger
  art. 42-A n.º 2 (`art42A_exactly_six_months_not_covered`); art. 42 n.º 2 then still applies, so no gap results.
* Art. 49 «majorada em um nível»: one step on the 1/3/5 scale (1→3, 3→5, 5 stays 5).
* Art. 52 n.ºs 4/5: Excelente is a recognition granted on top of a Muito bom rating (art. 51 n.º 1), so a worker with
  four Excelente cycles also has four Muito bom cycles. The text does not say whether the 5 and 3 days add up. Two
  readings are modelled: `extraHolidaysExclusive` (5) and `extraHolidaysCumulative` (8); they differ exactly when
  four consecutive Excelente cycles are reached (`art52_readings_differ`). Treated as a reading note, not a finding.
* Art. 42 n.º 3 «Sem prejuízo do disposto no artigo 42.º-B» (not in this batch) is left out: the CCA decision is the
  input `ccaFavourable`.

## Notes (not findings)
* Art. 37 n.º 5 says the appraisal «obedece ao disposto nos n.os 5 e 6 do artigo 30.º», and art. 26 a) points to
  «a resolução a que se refere o n.º 5 do artigo 36.º». In the DB, art. 30 n.ºs 5 and 6 and art. 36 n.º 5 are
  «[Revogado]». Both references are left dangling; the revoked content is not in the DB, so no change of rule can be
  shown. Art. 26 also still says «SIADAP 2 / SIADAP 3» (national names) instead of SIADAPRA.
* Art. 71 is shown with vigor 1900-01-01 but uses post-2009 spelling («efetuada»); the vigor date is a DB artefact.
* Art. 29 (carta de missão) and art. 26 (effects of the distinction of merit) are triaged.
-/

namespace Law.Acts.DLR_41_2008_A.P007

open Law

/-! ## Art. 4 j) — «Trabalhadores» -/

/-- Source: DLR 41/2008/A [corpo] art. 4 j) (vigor 2015-12-24). A person is a «trabalhador» for SIADAPRA when
bound for at least six months (or without term) and not in a management post; career staff in management
functions inherent to their career are still workers. -/
def isWorker (bondMonths : Nat) (openEnded holdsManagementPost inherentCareerManagement : Bool) : Bool :=
  (openEnded || bondMonths ≥ 6) && (!holdsManagementPost || inherentCareerManagement)

/-! ## Art. 9 n.º 3 — cycles -/

inductive Subsystem | s1 | s2 | s3
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 9 n.º 3 (vigor 2025-04-23). Cycle length in years: SIADAPRA 1 and 3
annual, SIADAPRA 2 three years (the length of the commission). -/
def cycleYears : Subsystem → Nat
  | .s1 => 1
  | .s2 => 3
  | .s3 => 1

/-! ## Art. 23 n.º 3 — opinion on hetero-appraisal -/

/-- Source: DLR 41/2008/A [corpo] art. 23 n.º 3 (vigor 2025-04-23). The finance and public-administration
members issue their opinion no later than 30 days after the appraised service's pronouncement. -/
def opinionDeadline (pronouncement : Date) : Date := pronouncement.addDays 30

def opinionOnTime (pronouncement opinion : Date) : Bool := decide (opinion ≤ opinionDeadline pronouncement)

/-! ## Art. 28 — middle managers -/

/-- Source: DLR 41/2008/A [corpo] art. 28 n.º 3 (vigor 2025-04-23). Interim monitoring covers the civil year and
presupposes at least six months (consecutive or not) as manager in it. -/
def interimMonitoringApplies (monthsAsManagerInYear : Nat) : Bool := monthsAsManagerInYear ≥ 6

inductive ManagerTrack
  | globalAtEndOfCommission  -- n.º 1, no effect on the career of origin (n.º 4)
  | annualSiadapra3          -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 28 n.º 1, n.º 4 e n.º 6 (vigor 2025-04-23). A middle manager in a
commission is appraised globally at its end; career staff exercising inherent management functions without a
commission are appraised yearly under SIADAPRA 3 (n.ºs 4 and 5 do not apply). -/
def managerTrack (inCommission : Bool) : ManagerTrack :=
  if inCommission then .globalAtEndOfCommission else .annualSiadapra3

/-- Source: DLR 41/2008/A [corpo] art. 28 n.º 4 (vigor 2025-04-23). Whether the appraisal has effects on the
career of origin (only the n.º 6 track does; the n.º 5 career appraisal is separate and annual). -/
def effectOnCareerOfOrigin : ManagerTrack → Bool
  | .globalAtEndOfCommission => false
  | .annualSiadapra3 => true

/-! ## Arts. 30 n.º 1, 35-A — 15 April reports -/

/-- Source: DLR 41/2008/A [corpo] art. 30 n.º 1 (vigor 2015-12-24). The top manager prepares the activity report
and the synthetic carta-de-missão report by 15 April of each year. -/
def topManagerReportsDue (year : Nat) : Date := ⟨year, 4, 15⟩

/-- Source: DLR 41/2008/A [corpo] art. 35-A (vigor 2015-12-24). Middle managers present the interim synthetic
report to their superior manager by 15 April of each year. -/
def middleManagerReportDue (year : Nat) : Date := ⟨year, 4, 15⟩

/-! ## Scores -/

/-- A score on the three-level scale (arts. 35 n.ºs 3/8, 49 n.º 1). -/
inductive Level | low | mid | high
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 35 n.º 3 e n.º 8 (vigor 2015-12-24). Objective superado / competência a
nível elevado = 5, atingido / demonstrada = 3, não atingido / não demonstrada = 1. -/
def Level.points : Level → Nat
  | .low => 1
  | .mid => 3
  | .high => 5

/-- Arithmetic mean in thousandths, truncated; 0 on an empty list. -/
def meanMilli (xs : List Level) : Nat :=
  if xs.length = 0 then 0 else (xs.map Level.points).sum * 1000 / xs.length

theorem points_bounds (l : Level) : 1 ≤ l.points ∧ l.points ≤ 5 := by cases l <;> decide

theorem sum_points_bounds (xs : List Level) :
    xs.length ≤ (xs.map Level.points).sum ∧ (xs.map Level.points).sum ≤ 5 * xs.length := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have := points_bounds x
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

/-- A non-empty mean always lies in [1, 5]. -/
theorem meanMilli_bounds (xs : List Level) (h : xs ≠ []) :
    1000 ≤ meanMilli xs ∧ meanMilli xs ≤ 5000 := by
  have hl : xs.length ≠ 0 := by simpa [List.length_eq_zero_iff] using h
  have hs := sum_points_bounds xs
  unfold meanMilli
  simp only [hl, if_false]
  refine ⟨?_, ?_⟩
  · apply (Nat.le_div_iff_mul_le (Nat.pos_of_ne_zero hl)).2
    have := Nat.mul_le_mul_right 1000 hs.1
    calc 1000 * xs.length = xs.length * 1000 := Nat.mul_comm _ _
      _ ≤ _ := this
  · apply (Nat.div_le_iff_le_mul_add_pred (Nat.pos_of_ne_zero hl)).2
    have := Nat.mul_le_mul_right 1000 hs.2
    have h2 : 5 * xs.length * 1000 = 5000 * xs.length := by rw [Nat.mul_comm 5, Nat.mul_assoc, Nat.mul_comm]
    omega

/-- Weighted final score in thousandths from the two parameter scores (whole-percent weights). -/
def weighted (wR wC r c : Nat) : Nat := (wR * r + wC * c) / 100

theorem weighted_bounds (wR wC r c : Nat) (hw : wR + wC = 100)
    (hr : 1000 ≤ r ∧ r ≤ 5000) (hc : 1000 ≤ c ∧ c ≤ 5000) :
    1000 ≤ weighted wR wC r c ∧ weighted wR wC r c ≤ 5000 := by
  have a1 := Nat.mul_le_mul_left wR hr.1
  have a2 := Nat.mul_le_mul_left wR hr.2
  have b1 := Nat.mul_le_mul_left wC hc.1
  have b2 := Nat.mul_le_mul_left wC hc.2
  have e1 : wR * 1000 + wC * 1000 = 100000 := by rw [← Nat.add_mul, hw]
  have e2 : wR * 5000 + wC * 5000 = 500000 := by rw [← Nat.add_mul, hw]
  unfold weighted
  omega

/-! ## Art. 35 — middle managers -/

/-- Source: DLR 41/2008/A [corpo] art. 35 n.º 2, n.º 5, n.º 10 e n.º 13 (vigor 2015-12-24). The appraisal is
well-formed when there are at least three objectives and five competences, and «Resultados» weighs at least 75 %
and «Competências» at most 25 % unless a reasoned despacho (n.º 13) fixes other weights. -/
def art35Admissible (nObjectives nCompetences wR wC : Nat) (despacho13 : Bool) : Bool :=
  nObjectives ≥ 3 && nCompetences ≥ 5 && wR + wC == 100 && (despacho13 || (wR ≥ 75 && wC ≤ 25))

/-- Source: DLR 41/2008/A [corpo] art. 35 n.º 4, n.º 9 e n.º 11 (vigor 2015-12-24). Final classification: the
weighted mean of the arithmetic means of the objectives and of the competences. -/
def art35Final (objectives competences : List Level) (wR wC : Nat) : Nat :=
  weighted wR wC (meanMilli objectives) (meanMilli competences)

theorem art35Final_bounds (os cs : List Level) (wR wC : Nat) (d : Bool)
    (h : art35Admissible os.length cs.length wR wC d = true) :
    1000 ≤ art35Final os cs wR wC ∧ art35Final os cs wR wC ≤ 5000 := by
  simp [art35Admissible] at h
  have ho : os ≠ [] := by intro e; subst e; simp at h
  have hc : cs ≠ [] := by intro e; subst e; simp at h
  exact weighted_bounds _ _ _ _ (by omega) (meanMilli_bounds os ho) (meanMilli_bounds cs hc)

/-! ## Art. 37 — evaluators of middle managers -/

inductive Grade | first | second
  deriving DecidableEq, Repr

inductive EvaluatorKind | superiorManager | middleFirstGrade | designatedDelegate
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 37 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Who may appraise a middle
manager: 1st grade only by the superior manager they directly depend on, 2nd grade by that superior or the 1st-grade
middle manager; a designated delegate (of higher category) when the superior delegated because of the number of
homogeneous units. -/
def evaluatorAllowed (g : Grade) (e : EvaluatorKind) (delegated delegateHigherRank : Bool) : Bool :=
  match e with
  | .superiorManager => true
  | .middleFirstGrade => g == .second
  | .designatedDelegate => delegated && delegateHigherRank

/-! ## Art. 42 — eligibility of a worker's appraisal -/

inductive Eligibility
  | jointWithNextCycle     -- n.º 1
  | appraised              -- n.ºs 2, 3
  | lastAppraisalCounts    -- n.ºs 5, 6
  | curricularWeighting    -- n.º 7 (on request)
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 42 n.º 1, n.º 2, n.º 3, n.º 5, n.º 6 e n.º 7 (vigor 2025-04-23). Outcome for
the previous civil year: under six months of bond → joint appraisal with the next cycle; six months of bond and of
effective service, in functional contact or with a favourable CCA decision → appraisal; otherwise the last relevant
appraisal counts, unless there is none or the worker wants it changed → curricular weighting. -/
def eligibility (bondMonths serviceMonths : Nat) (functionalContact ccaFavourable hasRelevantAppraisal
    wantsChange : Bool) : Eligibility :=
  if bondMonths < 6 then .jointWithNextCycle
  else if serviceMonths ≥ 6 && (functionalContact || ccaFavourable) then .appraised
  else if hasRelevantAppraisal && !wantsChange then .lastAppraisalCounts
  else .curricularWeighting

/-- Six months of bond and service with functional contact always yields an appraisal. -/
theorem eligibility_regular (b s : Nat) (cca h w : Bool) (hb : b ≥ 6) (hs : s ≥ 6) :
    eligibility b s true cca h w = .appraised := by
  unfold eligibility
  have : ¬ b < 6 := by omega
  simp [this, hs]

/-! ## Art. 42-A — year of entry -/

/-- Source: DLR 41/2008/A [corpo] art. 42-A n.º 1 (vigor 2025-04-23). Parameters are contracted at most 10 days
after the successful end of the probation period. -/
def contractingDeadline (probationEnd : Date) : Date := probationEnd.addDays 10

/-- Source: DLR 41/2008/A [corpo] art. 42-A n.º 2 (vigor 2025-04-23). Regular rating is assigned when less than
six months run from the end of probation to the end of the cycle and the worker has more than six months of
effective service. -/
def regularRatingAssigned (monthsProbationEndToCycleEnd serviceMonths : Nat) : Bool :=
  monthsProbationEndToCycleEnd < 6 && serviceMonths > 6

theorem art42A_exactly_six_months_not_covered (m : Nat) :
    regularRatingAssigned m 6 = false := by simp [regularRatingAssigned]

/-! ## Art. 43 — curricular weighting -/

/-- Source: DLR 41/2008/A [corpo] art. 43 n.º 2 (vigor 2025-04-23). The request is filed by 31 December of the
civil year preceding the appraisal. -/
def curricularRequestDeadline (appraisalYear : Nat) : Date := ⟨appraisalYear - 1, 12, 31⟩

/-- Source: DLR 41/2008/A [corpo] art. 43 n.º 7 (vigor 2025-04-23). Services inform the workers concerned in the
first fortnight of December of the year preceding the appraisal. -/
def curricularNoticeOnTime (appraisalYear : Nat) (notice : Date) : Bool :=
  notice.y == appraisalYear - 1 && notice.m == 12 && 1 ≤ notice.d && notice.d ≤ 15

inductive CurricularEvaluator | immediateSuperior | designatedByTopManager
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 43 n.º 6 (vigor 2025-04-23). The immediate superior, or, when absent or
impeded, an evaluator designated by the top manager. -/
def curricularEvaluator (superiorAvailable : Bool) : CurricularEvaluator :=
  if superiorAvailable then .immediateSuperior else .designatedByTopManager

/-- A timely notice always leaves at least 16 days before the request deadline. -/
theorem notice_leaves_16_days (y : Nat) (n : Date) (h : curricularNoticeOnTime y n = true) :
    (curricularRequestDeadline y).d - n.d ≥ 16 ∧ n.m = (curricularRequestDeadline y).m := by
  simp [curricularNoticeOnTime, curricularRequestDeadline] at h ⊢
  omega

/-! ## Art. 49 — competences of workers -/

/-- Source: DLR 41/2008/A [corpo] art. 49 n.º 3 e n.º 4 (vigor 2026-01-04). Raise by one level, up to the maximum
5 (training passed for the art. 48 n.º 5 competence; the selected competence of complexity-grade-1 workers). -/
def Level.raise : Level → Level
  | .low => .mid
  | .mid => .high
  | .high => .high

/-- Source: DLR 41/2008/A [corpo] art. 49 n.º 1 e n.º 2 (vigor 2026-01-04). «Competências» score: simple arithmetic
mean of the competence levels after any raise. -/
def art49Competences (levels : List Level) (raised : List Bool) : Nat :=
  meanMilli ((levels.zip raised).map fun (l, r) => if r then l.raise else l)

theorem raise_capped (l : Level) : l.raise.points ≤ 5 ∧ l.points ≤ l.raise.points := by cases l <;> decide

/-! ## Art. 50 — workers' final appraisal -/

/-- Source: DLR 41/2008/A [corpo] art. 50 n.º 2, n.º 3, n.º 4 e n.º 5 (vigor 2025-04-23). Weights fixed by the top
manager: «Resultados» at least 60 %, «Competências» at most 40 %, unless a despacho (n.º 5) sets other limits. -/
def art50Admissible (wR wC : Nat) (despacho5 : Bool) : Bool :=
  wR + wC == 100 && (despacho5 || (wR ≥ 60 && wC ≤ 40))

/-- Source: DLR 41/2008/A [corpo] art. 50 n.º 1 (vigor 2025-04-23). Final appraisal: weighted mean of the two
parameter scores (thousandths). -/
def art50Final (resultsMilli competencesMilli wR wC : Nat) : Nat :=
  weighted wR wC resultsMilli competencesMilli

inductive Mencao | muitoBom | bom | regular | inadequado
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 50 n.º 6 (vigor 2025-04-23). Menções: Muito bom 4–5, Bom 3,500–3,999,
Regular 2–3,499, Inadequado 1–1,999 (score in thousandths). -/
def mencao (v : Nat) : Option Mencao :=
  if 4000 ≤ v ∧ v ≤ 5000 then some .muitoBom
  else if 3500 ≤ v ∧ v ≤ 3999 then some .bom
  else if 2000 ≤ v ∧ v ≤ 3499 then some .regular
  else if 1000 ≤ v ∧ v ≤ 1999 then some .inadequado
  else none

/-- The four bands cover [1, 5] at thousandth precision without gaps. -/
theorem mencao_total (v : Nat) (h1 : 1000 ≤ v) (h2 : v ≤ 5000) : (mencao v).isSome := by
  unfold mencao
  repeat' split
  all_goals first | rfl | omega

/-- Middle-manager weights (art. 35) are always admissible worker weights (art. 50): the manager track is stricter. -/
theorem art35_weights_within_art50 (o c wR wC : Nat) :
    art35Admissible o c wR wC false = true → art50Admissible wR wC false = true := by
  simp [art35Admissible, art50Admissible]; omega

/-! ## Art. 52 — extra holidays -/

/-- Source: DLR 41/2008/A [corpo] art. 52 n.º 4 e n.º 5 (vigor 2025-04-23). Extra holidays in the following year:
5 days after four consecutive Excelente cycles, 3 days after four consecutive Muito bom cycles (reading where
only the larger applies). -/
def extraHolidaysExclusive (excelenteRun muitoBomRun : Nat) : Nat :=
  if excelenteRun ≥ 4 then 5 else if muitoBomRun ≥ 4 then 3 else 0

/-- Source: DLR 41/2008/A [corpo] art. 52 n.º 4 e n.º 5 (vigor 2025-04-23). Same, reading where both rights add up. -/
def extraHolidaysCumulative (excelenteRun muitoBomRun : Nat) : Nat :=
  (if excelenteRun ≥ 4 then 5 else 0) + (if muitoBomRun ≥ 4 then 3 else 0)

/-- Excelente presupposes Muito bom (art. 51 n.º 1), so `excelenteRun ≤ muitoBomRun`; the readings differ exactly when
four consecutive Excelente cycles are reached (5 vs 8 days). -/
theorem art52_readings_differ (e m : Nat) (h : e ≤ m) :
    extraHolidaysExclusive e m ≠ extraHolidaysCumulative e m ↔ e ≥ 4 := by
  unfold extraHolidaysExclusive extraHolidaysCumulative
  by_cases he : e ≥ 4
  · have hm : m ≥ 4 := by omega
    simp [he, hm]
  · by_cases hm : m ≥ 4 <;> simp [he, hm]

/-! ## Art. 59 — comissão paritária -/

/-- Source: DLR 41/2008/A [corpo] art. 59 n.º 2, n.º 4 e n.º 5 (vigor 2015-12-24). Composition: four sitting
members (two for the administration, one of them from the CCA, two elected by workers); administration designates
2 effective + 2 substitutes, workers elect 2 effective + 4 substitutes, all for four years. -/
structure Composition where
  adminEffective : Nat := 2
  adminSubstitutes : Nat := 2
  workerEffective : Nat := 2
  workerSubstitutes : Nat := 4
  mandateYears : Nat := 4

def defaultComposition : Composition := {}

def sittingMembers (c : Composition) : Nat := c.adminEffective + c.workerEffective

theorem paritaria_parity : defaultComposition.adminEffective = defaultComposition.workerEffective ∧
    sittingMembers defaultComposition = 4 := by decide

/-- Source: DLR 41/2008/A [corpo] art. 59 n.º 6 b) (vigor 2015-12-24). A polling station has at most five members,
substitutes included. -/
def pollingStationOk (members : Nat) : Bool := members ≤ 5

/-- Source: DLR 41/2008/A [corpo] art. 59 n.º 6 a) (vigor 2015-12-24). Absent workers' indication, the member of
the Government designates the polling-station members up to 48 hours before the vote. -/
def designationOnTime (hoursBeforeVote : Nat) : Bool := hoursBeforeVote ≥ 48

/-- Source: DLR 41/2008/A [corpo] art. 59 n.º 7 (vigor 2015-12-24). If workers do not take part in the election
the commission is not constituted and appraisal goes on; requests to it are irrelevant. -/
def commissionConstituted (workersVoted : Bool) : Bool := workersVoted

/-- Source: DLR 41/2008/A [corpo] art. 59 n.º 9 (vigor 2015-12-24). The designation / election may be repeated once,
within five days, when at least half of one side's effective and substitute members have left. -/
def mayRepeat (sideTotal interrupted timesRepeated daysTaken : Nat) : Bool :=
  2 * interrupted ≥ sideTotal && timesRepeated == 0 && daysTaken ≤ 5

/-! ## Art. 65-A — missing parameters -/

inductive ParamSetter | evaluator | evaluatorsSuperior | cca
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 65-A n.º 1 e n.º 2 (vigor 2025-04-23). After the CCA flags a missing
contract, parameters must be fixed within 10 working days; afterwards the evaluator's immediate superior (or, if
absent, the CCA) fixes them. -/
def paramSetter (workingDaysSinceFlag : Nat) (contracted superiorPresent : Bool) : ParamSetter :=
  if contracted || workingDaysSinceFlag ≤ 10 then .evaluator
  else if superiorPresent then .evaluatorsSuperior else .cca

/-! ## Arts. 70, 71, 72 — paritária hearing, homologation, reclamação -/

/-- Source: DLR 41/2008/A [corpo] art. 70 n.º 1 e n.º 3 (vigor 1900-01-01). A request to the paritária filed within
10 working days of learning the proposal, with grounds and documents, must be granted (it can never be refused). -/
def paritariaHearingGranted (workingDaysSinceKnowledge : Nat) (withGroundsAndDocs : Bool) : Bool :=
  workingDaysSinceKnowledge ≤ 10 && withGroundsAndDocs

/-- Source: DLR 41/2008/A [corpo] art. 70 n.º 4 e n.º 5 (vigor 1900-01-01). The hearing (once, at most 30 minutes)
and the report (within 10 working days of the request) are within limits. -/
def paritariaWithinLimits (hearings hearingMinutes reportWorkingDays : Nat) : Bool :=
  hearings ≤ 1 && hearingMinutes ≤ 30 && reportWorkingDays ≤ 10

/-- Source: DLR 41/2008/A [corpo] art. 71 (vigor 1900-01-01). Homologation by 30 April as a rule, and notice to the
appraised within five working days. -/
def homologationDue (year : Nat) : Date := ⟨year, 4, 30⟩

def homologationNoticeOnTime (workingDaysAfterHomologation : Nat) : Bool := workingDaysAfterHomologation ≤ 5

/-- Source: DLR 41/2008/A [corpo] art. 72 n.º 1 (vigor 2025-04-23). Reclamação within 10 working days of knowledge
of the homologation; decision within at most 10 working days. -/
def reclamacaoOnTime (workingDaysSinceKnowledge : Nat) : Bool := workingDaysSinceKnowledge ≤ 10

def reclamacaoDecisionOnTime (workingDaysSinceFiling : Nat) : Bool := workingDaysSinceFiling ≤ 10

/-- The 15 April reports (arts. 30, 35-A) fall before the 30 April homologation target (art. 71). -/
theorem reports_before_homologation (y : Nat) :
    topManagerReportsDue y < homologationDue y ∧ middleManagerReportDue y < homologationDue y := by
  refine ⟨?_, ?_⟩ <;> show Date.key _ < Date.key _ <;> simp only [topManagerReportsDue,
    middleManagerReportDue, homologationDue, Date.key] <;> omega

/-! ## Art. 81 — objectives -/

/-- Source: DLR 41/2008/A [corpo] art. 81 n.º 1 e n.º 3 (vigor 1900-01-01). By 30 November services propose next
year's objectives and indicators; by 15 December the members of the Government approve them. -/
def objectivesProposalDue (year : Nat) : Date := ⟨year, 11, 30⟩

def objectivesApprovalDue (year : Nat) : Date := ⟨year, 12, 15⟩

/-! ## Art. 87 — transition -/

inductive Regime | drr11_84A | siadapra
  deriving DecidableEq, Repr

/-- Source: DLR 41/2008/A [corpo] art. 87 n.º 1 e n.º 2 (vigor 1900-01-01). DRR 11/84/A is revoked but still governs
appraisal of performance rendered up to 31 December 2008. -/
def regimeFor (performanceDate : Date) : Regime :=
  if performanceDate ≤ ⟨2008, 12, 31⟩ then .drr11_84A else .siadapra

end Law.Acts.DLR_41_2008_A.P007
