import Law.Common

/-!
# Portaria 301/2016 (RAMMFA, regulamento da avaliação do mérito dos militares das Forças Armadas), batch 007

## Articles formalized
* [decreto] 4: effects from 2018-01-01; revision due within three years of that date.
* [anexo] 10: principles of the individual evaluation that are decidable: minimum observation of 120 consecutive days
  (c)), always reasoned and communicated (e)), no promotion act determined by one evaluation alone (g)), CEM inquiry into
  clearly divergent evaluations (h)), information-system rule with its two-condition exception (i)).
* [anexo] 13: periodic / extraordinary; a periodic evaluation covers at most one year; extraordinary = off the periodic
  dates (the dates themselves are an input, see art. 14 n.º 5).
* [anexo] 14 n.º 1-4: who is subject to periodic evaluation (scope of art. 2, read in this session), the n.º 3
  exclusions, accumulation of posts for more than 180 days, minimum 120-day observation period.
* [anexo] 15: the triggers of extraordinary evaluation (n.º 1 unconditional, n.º 2 and 3 after ≥ 180 days since the
  last evaluation) and the n.º 4 exclusions.
* [anexo] 21: the five classification levels and their numeric values.
* [anexo] 32 n.º 2-3: weights of the four bases (table missing, so the weights are parameters constrained to total
  100 %), the ±5 % adjustment by CEM despacho, the additive complementary evaluation.
* [anexo] 35 n.º 2-3: disciplinary score `10 + 0,1 × points`, clamped to [0, 20] (the points table, n.º 4, is
  missing, so the signed points total is an input).
* [anexo] 36: antiquity = 0,005 valores per day, rounded to hundredths; for promoção por escolha, minus the value of the
  smallest minimum time in the post, values above 20 discarded.
* [anexo] 37 n.º 1, 40 n.º 1, 3, 5: complementary value ≤ CEM maximum ≤ 1 valor (escolha only); FAM as the weighted mean
  rounded to hundredths; merit = FAM + complementary value; the 31 July / 31 December cut-off dates.
* [anexo] 42-44: reclamação (15 days, unavailable when the author is out of service), decision (15 days), necessary
  hierarchical appeal (30 days from the three alternative triggers), forwarding (5 days), decision (30 days), opening of
  the contentious challenge.

## Modelling choices and readings
* Scores are in centi-valores (20 valores = `2000`), matching the "arredondado às centésimas" of art. 35, 36 and 40.
* Rounding to hundredths: the text does not say how; half-up is used throughout (36 n.º 2 only ever rounds a .5).
* 35: points are an input in tenths of a point (1 point = 0,1 valor = 10 centi-valores), so "convertidos até às
  centésimas" is exact; the table is missing ("ver documento original"), hence the input.
* 36 n.º 3: "o valor correspondente ao número de anos" is read as the n.º 2 value of `365 × anos` days (whether leap
  days count is not stated). No floor at 0 is stated (contrast 35 n.º 2); `escolha_antiquity_nonneg` shows the value is
  ≥ 0 whenever the militar's days cover the discounted years, which holds when each militar under appreciation has
  completed his own minimum time (a condition that lives in the EMFAR, not read here, so kept as a hypothesis).
* 36: the cap "desprezando-se valores superiores a 20" sits only in n.º 3 (escolha). For other purposes the n.º 2 value
  exceeds 20 valores from day 4 001 on (`antiquity_exceeds_scale_without_cap`); note only, the weights table that
  would say how much that matters is missing.
* 32 n.º 2: "aumentadas ou diminuídas em 5 %" is read as (A) 5 percentage points or (B) 5 % of the weight;
  `adjustment_readings_differ`. The text does not say the other weights compensate; under (A) one adjusted weight breaks
  the n.º 1 total of 100 % (`single_adjustment_breaks_total`). The FAM divides by the actual sum of weights, so it stays a
  mean either way (`fam_le_20`).
* 37 n.º 1 refers to "a classificação obtida de acordo com o n.º 2 do artigo 32.º" while 32 n.º 3 and 40 n.º 5 add
  to the mean of n.º 1; n.º 2 only adjusts the n.º 1 weights, so the reference lands on the same mean (note, not a
  finding).
* 42-44: periods are counted as day indices; whether they run in working or calendar days is not stated in these
  articles and is left to the counting rule applied on top. Art. 43 does not say when its 15 days start; read as from
  the filing of the reclamação.
* 15 n.º 2 b) requires an extraordinary evaluation when the militar "transite para uma das situações previstas no n.º 3
  do artigo anterior", while n.º 4 a)-d) exempts militares "que se encontrem" in the same situations. Read as: n.º 2 b)
  covers the period before the transition and n.º 4 the time spent in the situation (otherwise n.º 2 b) would be dead
  for a)-d)). Kept as a note.
* Judgment facts (oportunidade, divergence, inviabilidade, CEM despachos) are `Bool` inputs.

## Findings
* 15 n.º 4 e) (wrong reference): «com exceção das situações previstas na alínea a) do número
  seguinte», but art. 15 ends at n.º 4 and no other number of it says which situations are excepted.
  The word «exceção» shows that some situation was meant to be excepted; the text does not say
  which, so the exception is an input (`exemptExtra`). `phantom_exception_changes_outcome` shows
  that it matters whether there is one.

## Left out
* 14 n.º 5 (dates table), 32 n.º 1 (weights table) and 35 n.º 4 (points table): "ver documento original"; replaced by
  inputs. 10 b), d), f) and the procedural content of 43 a)-e) (no decidable condition beyond the outcome type).
-/

namespace Law.Acts.Portaria_301_2016.P007

open Law

/-! ## [decreto] art. 4 -/

/-- Source: Portaria 301/2016 [decreto] art. 4 (vigor 1900-01-01). The portaria produces effects from 1 January 2018. -/
def effectsFrom : Date := ⟨2018, 1, 1⟩

/-- Source: Portaria 301/2016 [decreto] art. 4 (vigor 1900-01-01). Revision due within three years of 2018-01-01. -/
def revisionDeadline : Date := ⟨effectsFrom.y + 3, effectsFrom.m, effectsFrom.d⟩

/-- Source: Portaria 301/2016 [decreto] art. 4 (vigor 1900-01-01). Whether the RAMMFA produces effects on day `d`. -/
def inEffect (d : Date) : Bool := decide (effectsFrom ≤ d)

/-! ## [anexo] art. 2 (scope, read in this session) and art. 10 -/

/-- Rank band relevant to the scope exception of art. 2. -/
inductive RankBand
  | almiranteGeneral        -- art. 2 a): almirantes / generais
  | viceAlmTenGeneral       -- art. 2 a): vice-almirantes / tenentes-generais
  | contraAlmMajGeneral     -- contra-almirantes / majores-generais
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 301/2016 [anexo] art. 2 (vigor 1900-01-01). Scope: militares in effective service, except the
ranks of a) and contra-almirantes/majores-generais of quadros where that is the highest rank (b)). -/
def inScope (effectiveService : Bool) (r : RankBand) (highestInQuadro : Bool) : Bool :=
  effectiveService && match r with
    | .almiranteGeneral | .viceAlmTenGeneral => false
    | .contraAlmMajGeneral => !highestInQuadro
    | .other => true

/-- Source: Portaria 301/2016 [anexo] art. 10 c) (vigor 2022-11-15). Minimum observation time: 120 consecutive days. -/
def minObservationDays : Nat := 120

/-- Facts about one individual evaluation relevant to the principles of art. 10. -/
structure IndivEval where
  observedConsecutiveDays : Nat
  reasoned : Bool
  communicated : Bool
  madeInInfoSystem : Bool
  systemInfeasible : Bool
  ramoAdminAgrees : Bool

/-- Source: Portaria 301/2016 [anexo] art. 10 c) e) i) (vigor 2022-11-15). An evaluation respects the principles:
≥ 120 consecutive days of observation, reasoned, communicated, and made in the information system unless that is
infeasible and the ramo's personnel administration body agrees. -/
def IndivEval.respectsPrinciples (e : IndivEval) : Bool :=
  decide (minObservationDays ≤ e.observedConsecutiveDays) && e.reasoned && e.communicated &&
  (e.madeInInfoSystem || (e.systemInfeasible && e.ramoAdminAgrees))

/-- Source: Portaria 301/2016 [anexo] art. 10 g) (vigor 2022-11-15). A promotion act is admissible only if it is not
determined by one individual evaluation alone. -/
def promotionActAdmissible (determinedSolelyByOneEvaluation : Bool) : Bool := !determinedSolelyByOneEvaluation

/-- Source: Portaria 301/2016 [anexo] art. 10 h) (vigor 2022-11-15). Clearly divergent evaluations (EMFAR art. 87,
an input) are inquired into by despacho of the CEM of the ramo. -/
def cemInquiryRequired (clearlyDivergent : Bool) : Bool := clearlyDivergent

/-! ## [anexo] art. 13 -/

inductive EvalKind | periodica | extraordinaria
  deriving DecidableEq, Repr

/-- Source: Portaria 301/2016 [anexo] art. 13 n.º 1 n.º 3 (vigor 1900-01-01). Classification of an evaluation: periodic
when it is made for one of the periodic dates (the dates table of art. 14 n.º 5 is an input), extraordinary otherwise. -/
def kindOf (onPeriodicDate : Bool) : EvalKind := if onPeriodicDate then .periodica else .extraordinaria

/-- Source: Portaria 301/2016 [anexo] art. 13 n.º 2 (vigor 1900-01-01). A periodic evaluation covers at most one year:
the end of the period is no later than the same calendar day one year after its start. -/
def periodicSpanOk (start stop : Date) : Bool :=
  decide (stop ≤ (⟨start.y + 1, start.m, start.d⟩ : Date))

/-! ## [anexo] art. 14 -/

/-- The situations listed in art. 14 n.º 3 (and repeated in art. 15 n.º 4). -/
structure Situations where
  licencaEstudos : Bool
  inatividadeTemporaria : Bool
  cursoPromocao : Bool
  cursoIngressoQPouRC : Bool
  cursoLongoCEM : Bool   -- course or study cycle > 1 year defined by CEM despacho

/-- Whether any of the situations a)-e) holds. -/
def Situations.any (s : Situations) : Bool :=
  s.licencaEstudos || s.inatividadeTemporaria || s.cursoPromocao || s.cursoIngressoQPouRC || s.cursoLongoCEM

/-- Source: Portaria 301/2016 [anexo] art. 14 n.º 1 n.º 3 (vigor 2022-11-15). Subject to periodic evaluation: every
militar in effective service within the scope of art. 2, unless in one of the n.º 3 situations. -/
def subjectToPeriodic (inScope : Bool) (s : Situations) : Bool := inScope && !s.any

/-- Source: Portaria 301/2016 [anexo] art. 14 n.º 4 (vigor 2022-11-15). A periodic evaluation needs at least 120
consecutive days of observation of the evaluated by the evaluator. -/
def periodicObservationOk (observedConsecutiveDays : Nat) : Bool := decide (120 ≤ observedConsecutiveDays)

/-- Source: Portaria 301/2016 [anexo] art. 14 n.º 2 (vigor 2022-11-15). Posts held in accumulation for more than 180
days are evaluated as in the periodic evaluation by the direct superior in that post, with the accumulation stated in
the FAV. -/
def accumulationEvaluated (accumulationDays : Nat) : Bool := decide (180 < accumulationDays)

theorem accumulation_threshold_strict : accumulationEvaluated 180 = false ∧ accumulationEvaluated 181 = true := by
  decide

/-! ## [anexo] art. 15 -/

/-- Triggers of art. 15. -/
structure ExtraFacts where
  -- n.º 1
  orderedByCEMGFAorCEM : Bool
  evaluatorDeemsOpportune : Bool
  endedOutsideFunctionsDays : Nat     -- duration of functions in another unit that just ended (0 if none)
  thoseFunctionsWereCourses : Bool
  cannotBePeriodicNoEvalSinceLastDate : Bool
  plannedParentalLeaveDays : Nat
  -- n.º 2
  daysSinceLastEval : Nat
  transferOrNewFirstEvaluator : Bool
  transitsToSituation14n3 : Bool
  reserveLeavesService : Bool         -- c) evaluated or first evaluator passes to reserve and leaves service
  inReserveLeavesService : Bool       -- d)
  inReserveRequestsContinuation : Bool -- e)
  -- n.º 3
  volunteerOrContract : Bool
  forPromotion : Bool
  forRenewal : Bool
  requestsOtherServiceForm : Bool
  serviceEnds : Bool

/-- Source: Portaria 301/2016 [anexo] art. 15 n.º 1 (vigor 2022-11-15). Unconditional triggers: CEMGFA/CEM order, an
evaluator's judgment, end of functions of ≥ 180 days in another unit (not courses or internships), no periodic
evaluation possible and none since the last periodic date, planned parental leave expected to exceed 180 days. -/
def trigger1 (f : ExtraFacts) : Bool :=
  f.orderedByCEMGFAorCEM || f.evaluatorDeemsOpportune ||
  (decide (180 ≤ f.endedOutsideFunctionsDays) && !f.thoseFunctionsWereCourses) ||
  f.cannotBePeriodicNoEvalSinceLastDate || decide (180 < f.plannedParentalLeaveDays)

/-- Source: Portaria 301/2016 [anexo] art. 15 n.º 2 (vigor 2022-11-15). Triggers that need ≥ 180 days since the last
evaluation: transfer or change of first evaluator, transition to an art. 14 n.º 3 situation, reserve events a)-e). -/
def trigger2 (f : ExtraFacts) : Bool :=
  decide (180 ≤ f.daysSinceLastEval) &&
  (f.transferOrNewFirstEvaluator || f.transitsToSituation14n3 || f.reserveLeavesService ||
   f.inReserveLeavesService || f.inReserveRequestsContinuation)

/-- Source: Portaria 301/2016 [anexo] art. 15 n.º 3 (vigor 2022-11-15). Volunteer and contract regimes, ≥ 180 days since
the last evaluation: promotion, contract renewal, request for another form of service, end of service. -/
def trigger3 (f : ExtraFacts) : Bool :=
  f.volunteerOrContract && decide (180 ≤ f.daysSinceLastEval) &&
  (f.forPromotion || f.forRenewal || f.requestsOtherServiceForm || f.serviceEnds)

/-- Source: Portaria 301/2016 [anexo] art. 15 n.º 4 (vigor 2022-11-15). Exemption from extraordinary evaluation: the
situations a)-e), where e) carries an exception for "as situações previstas na alínea a) do número
seguinte". Art. 15 has no following number, so the exception is an input: `true` if the militar is
in an excepted situation. -/
def exemptExtra (s : Situations) (n5aException : Bool) : Bool :=
  s.licencaEstudos || s.inatividadeTemporaria || s.cursoPromocao || s.cursoIngressoQPouRC ||
  (s.cursoLongoCEM && !n5aException)

/-- Source: Portaria 301/2016 [anexo] art. 15 (vigor 2022-11-15). An extraordinary evaluation is due. -/
def extraordinaryDue (inScope : Bool) (s : Situations) (n5aException : Bool) (f : ExtraFacts) : Bool :=
  inScope && (trigger1 f || trigger2 f || trigger3 f) && !exemptExtra s n5aException

/-- Where no exception applies, the art. 15 n.º 4 exemption coincides with the art. 14 n.º 3
list. -/
theorem literal_exemption_eq_periodic_list (s : Situations) : exemptExtra s false = s.any := by
  cases s; simp [exemptExtra, Situations.any]

/-- Finding: the exception that the wrong reference leaves unidentified decides the outcome. A
militar on a long CEM course whom the evaluator wants to evaluate gets an extraordinary evaluation
only if his situation is an excepted one. -/
theorem phantom_exception_changes_outcome :
    ∃ s f, extraordinaryDue true s false f = false ∧ extraordinaryDue true s true f = true :=
  ⟨⟨false, false, false, false, true⟩,
   ⟨false, true, 0, false, false, 0, 0, false, false, false, false, false, false, false, false, false, false⟩,
   by decide, by decide⟩

/-- Under a "status at evaluation time" reading (the militar is already in the situation he transits to), n.º 4
cancels the n.º 2 b) trigger for situations a)-d): this is why the module reads n.º 2 b) as covering the prior period. -/
theorem transition_trigger_cancelled_under_status_reading (s : Situations) (f : ExtraFacts) (b : Bool)
    (h : s.licencaEstudos || s.inatividadeTemporaria || s.cursoPromocao || s.cursoIngressoQPouRC) :
    extraordinaryDue true s b f = false := by
  simp only [extraordinaryDue, exemptExtra, h, Bool.true_or, Bool.not_true, Bool.and_false]

/-! ## [anexo] art. 21 -/

inductive Level | muitoBom | bom | suficiente | insuficiente | mau
  deriving DecidableEq, Repr

/-- Source: Portaria 301/2016 [anexo] art. 21 (vigor 1900-01-01). Numeric value of each classification level. -/
def Level.value : Level → Nat
  | .muitoBom => 5 | .bom => 4 | .suficiente => 3 | .insuficiente => 2 | .mau => 1

theorem level_value_injective : ∀ a b : Level, a.value = b.value → a = b := by
  intro a b; cases a <;> cases b <;> decide

/-! ## Scores (centi-valores, 20 valores = 2000) -/

/-- Half-up rounding of `n / d` (the statute says "arredondado às centésimas" without the rule). -/
def roundDiv (n d : Nat) : Nat := (2 * n + d) / (2 * d)

/-- Source: Portaria 301/2016 [anexo] art. 35 n.º 2 n.º 3 (vigor 2022-11-15). Disciplinary score in centi-valores:
base 10 valores plus 0,1 valor per point (points signed: louvores +, penas −; input in tenths of a point), values below
0 and above 20 discarded. -/
def disciplinaryScore (pointsTenths : Int) : Int := max 0 (min 2000 (1000 + pointsTenths))

theorem disciplinary_clean_record : disciplinaryScore 0 = 1000 := by decide

theorem disciplinary_in_scale (p : Int) : 0 ≤ disciplinaryScore p ∧ disciplinaryScore p ≤ 2000 := by
  unfold disciplinaryScore; omega

/-- Saturation: from +100 points on (resp. −100), further louvores (resp. penas) change nothing. -/
theorem disciplinary_saturates (p : Int) : (1000 ≤ p → disciplinaryScore p = 2000) ∧
    (p ≤ -1000 → disciplinaryScore p = 0) := by
  unfold disciplinaryScore; omega

/-- Source: Portaria 301/2016 [anexo] art. 36 n.º 1 n.º 2 (vigor 2022-11-15). Antiquity in the post in centi-valores:
0,005 valores per day of effective service (= ½ centi-valor), sum rounded half-up to hundredths. -/
def antiquityScore (days : Nat) : Nat := roundDiv days 2

/-- Source: Portaria 301/2016 [anexo] art. 36 n.º 3 (vigor 2022-11-15). Antiquity for promoção por escolha: the n.º 2
value minus the value of `365 × minYears` days (minYears = the smallest minimum time in the post among those under
appreciation), values above 20 discarded; no floor is stated. -/
def antiquityEscolha (days minYears : Nat) : Int :=
  min 2000 ((antiquityScore days : Int) - (antiquityScore (365 * minYears) : Int))

theorem antiquity_mono (a b : Nat) (h : a ≤ b) : antiquityScore a ≤ antiquityScore b := by
  unfold antiquityScore roundDiv; omega

/-- Without the n.º 3 cap (purposes other than escolha), antiquity exceeds the 0-20 scale from day 4 001 on. -/
theorem antiquity_exceeds_scale_without_cap (d : Nat) : 2000 < antiquityScore d ↔ 4001 ≤ d := by
  unfold antiquityScore roundDiv; omega

theorem escolha_antiquity_nonneg (days minYears : Nat) (h : 365 * minYears ≤ days) :
    0 ≤ antiquityEscolha days minYears := by
  have := antiquity_mono _ _ h
  unfold antiquityEscolha; omega

theorem escolha_antiquity_le_20 (days minYears : Nat) : antiquityEscolha days minYears ≤ 2000 := by
  unfold antiquityEscolha; omega

/-- A militar short of the discounted years gets a negative antiquity value (no floor is stated). -/
theorem escolha_antiquity_can_be_negative : antiquityEscolha 300 1 < 0 := by decide

/-! ## [anexo] art. 32, 37, 40 -/

/-- Weights (in %) of the four bases: individual evaluation, training, disciplinary, antiquity. -/
structure Weights where
  indiv : Nat
  formacao : Nat
  disc : Nat
  antig : Nat

def Weights.total (w : Weights) : Nat := w.indiv + w.formacao + w.disc + w.antig

/-- Source: Portaria 301/2016 [anexo] art. 32 n.º 1 (vigor 1900-01-01). The weights total 100 % (the table itself is
missing from the DB text; the weights are parameters). -/
def Weights.valid (w : Weights) : Bool := w.total == 100

/-- Source: Portaria 301/2016 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Reading (A): a weight may be moved by CEM
despacho by up to 5 percentage points. -/
def adjustOkPoints (w w' : Nat) : Bool := decide (w' + 5 ≥ w ∧ w' ≤ w + 5)

/-- Source: Portaria 301/2016 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Reading (B): a weight may be moved by up to 5 %
of its own value (compared exactly: `20 w' ∈ [19 w, 21 w]`). -/
def adjustOkRelative (w w' : Nat) : Bool := decide (19 * w ≤ 20 * w' ∧ 20 * w' ≤ 21 * w)

theorem adjustment_readings_differ : adjustOkPoints 40 45 = true ∧ adjustOkRelative 40 45 = false := by decide

/-- Under reading (A) a single adjusted weight breaks the n.º 1 total; the text does not say the others compensate. -/
theorem single_adjustment_breaks_total (w : Weights) (h : w.valid = true) :
    (Weights.valid { w with indiv := w.indiv + 5 }) = false := by
  simp [Weights.valid, Weights.total] at *; omega

/-- Component scores (centi-valores). -/
structure Bases where
  indiv : Nat
  formacao : Nat
  disc : Nat
  antig : Nat

def weightedSum (w : Weights) (b : Bases) : Nat :=
  w.indiv * b.indiv + w.formacao * b.formacao + w.disc * b.disc + w.antig * b.antig

/-- Source: Portaria 301/2016 [anexo] art. 40 n.º 1 (vigor 1900-01-01). FAM: weighted mean of the four bases with the
art. 32 weights, on the 0-20 scale, rounded to hundredths (half-up). -/
def fam (w : Weights) (b : Bases) : Nat := roundDiv (weightedSum w b) w.total

/-- The FAM stays within 20 valores whenever every base does, for any non-zero weights (adjusted or not). -/
theorem fam_le_20 (w : Weights) (b : Bases) (hw : 0 < w.total)
    (h1 : b.indiv ≤ 2000) (h2 : b.formacao ≤ 2000) (h3 : b.disc ≤ 2000) (h4 : b.antig ≤ 2000) :
    fam w b ≤ 2000 := by
  have e1 := Nat.mul_le_mul_left w.indiv h1
  have e2 := Nat.mul_le_mul_left w.formacao h2
  have e3 := Nat.mul_le_mul_left w.disc h3
  have e4 := Nat.mul_le_mul_left w.antig h4
  have hs : weightedSum w b ≤ 2000 * w.total := by
    unfold weightedSum Weights.total; rw [Nat.mul_add, Nat.mul_add, Nat.mul_add]
    rw [Nat.mul_comm 2000 w.indiv, Nat.mul_comm 2000 w.formacao, Nat.mul_comm 2000 w.disc,
      Nat.mul_comm 2000 w.antig]; omega
  unfold fam roundDiv
  have : (2 * weightedSum w b + w.total) / (2 * w.total) < 2001 := by
    rw [Nat.div_lt_iff_lt_mul (by omega)]; omega
  omega

/-- Source: Portaria 301/2016 [anexo] art. 37 n.º 1 (vigor 2022-11-15). Complementary value for promoção por escolha:
at most the CEM maximum, itself never above 1 valor (100 centi-valores). -/
def complementaryOk (cemMax value : Nat) : Bool := decide (cemMax ≤ 100 ∧ value ≤ cemMax)

/-- Source: Portaria 301/2016 [anexo] art. 40 n.º 5 (vigor 1900-01-01). Merit: FAM plus the art. 37 value (zero when no
value is awarded or the purpose is not escolha, art. 37 n.º 1 and art. 32 n.º 3). -/
def merit (w : Weights) (b : Bases) (escolha : Bool) (complementary : Nat) : Nat :=
  fam w b + (if escolha then complementary else 0)

theorem merit_le_21 (w : Weights) (b : Bases) (e : Bool) (cemMax c : Nat) (hc : complementaryOk cemMax c = true)
    (hf : fam w b ≤ 2000) : merit w b e c ≤ 2100 := by
  simp [complementaryOk] at hc; unfold merit; cases e <;> simp <;> omega

/-- Source: Portaria 301/2016 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Curriculum elements count for the year-`y`
escolha list only if published by 31 July of `y`. -/
def elementCounts (published : Date) (y : Nat) : Bool := decide (published ≤ (⟨y, 7, 31⟩ : Date))

/-- Source: Portaria 301/2016 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Antiquity is counted up to 31 December of `y`. -/
def antiquityReference (y : Nat) : Date := ⟨y, 12, 31⟩

/-! ## [anexo] art. 42-44 (day indices; counting rule not stated here) -/

/-- Source: Portaria 301/2016 [anexo] art. 42 n.º 1 n.º 2 (vigor 1900-01-01). A reclamação is admissible if filed within
15 days of official knowledge and the author of the act is in effective service when he has to decide (otherwise only
the hierarchical appeal lies). -/
def reclamacaoAdmissible (knowledge filed : Nat) (authorInService : Bool) : Bool :=
  authorInService && decide (knowledge ≤ filed ∧ filed ≤ knowledge + 15)

/-- Source: Portaria 301/2016 [anexo] art. 43 (vigor 2022-11-15). The author decides within 15 days (read as from the
filing of the reclamação). -/
def reclamacaoDecisionDeadline (filed : Nat) : Nat := filed + 15

/-- Outcomes of a reclamação (art. 43 c)). -/
inductive ReclOutcome | improcedente | alteraNivel | novaFundamentacao | revogaENovaAvaliacao
  deriving DecidableEq, Repr

/-- What preceded the hierarchical appeal. -/
inductive Prior
  | none                         -- no reclamação: appeal from official knowledge
  | decided (day : Nat)          -- reclamação decided on `day`
  | silent (filed : Nat)         -- reclamação filed on `filed`, no decision within art. 43

/-- Source: Portaria 301/2016 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Last day for the (necessary) hierarchical
appeal: 30 days from official knowledge, or from the decision on the reclamação, or from the lapse of the art. 43
period without decision. -/
def recursoDeadline (knowledge : Nat) : Prior → Nat
  | .none => knowledge + 30
  | .decided d => d + 30
  | .silent f => reclamacaoDecisionDeadline f + 30

/-- Source: Portaria 301/2016 [anexo] art. 44 n.º 2 n.º 3 (vigor 1900-01-01). Day the competent entity receives the
appeal: the same day if lodged with it, at the latest 5 days later if lodged with the author of the act. -/
def latestReceipt (lodged : Nat) (lodgedWithAuthor : Bool) : Nat := if lodgedWithAuthor then lodged + 5 else lodged

/-- Source: Portaria 301/2016 [anexo] art. 44 n.º 4 n.º 5 (vigor 1900-01-01). The appeal is decided within 30 days of
receipt; the contentious challenge opens on dismissal or once that period lapses without decision. -/
def contenciosoOpen (received today : Nat) (dismissed decidedFavourably : Bool) : Bool :=
  dismissed || (!decidedFavourably && !dismissed && decide (received + 30 < today))

/-- The latest possible appeal deadline, along the reclamação path, is 60 days after official knowledge. -/
theorem recurso_latest (k f : Nat) (hf : reclamacaoAdmissible k f true = true) :
    recursoDeadline k (.silent f) ≤ k + 60 := by
  simp [reclamacaoAdmissible] at hf; simp [recursoDeadline, reclamacaoDecisionDeadline]; omega

/-- Worst case before the contentious route is guaranteed open: 15 + 15 + 30 + 5 + 30 days after knowledge, then the
day after. -/
theorem contencioso_guaranteed (k f lodged : Nat) (hf : reclamacaoAdmissible k f true = true)
    (hl : lodged ≤ recursoDeadline k (.silent f)) :
    contenciosoOpen (latestReceipt lodged true) (k + 96) false false = true := by
  have := recurso_latest k f hf
  simp [contenciosoOpen, latestReceipt]; omega

end Law.Acts.Portaria_301_2016.P007
