import Law.Common

/-!
# RAR 49/2015 (Regulamento da Gestão do Desempenho na Assembleia da República, GEDAR), batch 007

## Articles formalized (all in [decreto])
* art. 8: annual cycle; criteria by 15 January; ordinary evaluation of the previous civil year with the calendar
  30 March (reports) / 15 April (CCA) / 30 April (homologation) + 10 business days to notify; n.º 3 same deadlines for
  the extraordinary evaluation.
* art. 10: who evaluates (6-month contact rule, n.º 3 all superiors, n.º 4 two evaluators, n.º 5 tie-break,
  n.os 6–7 CCA designation, n.º 8 dirigentes by the Secretário-Geral).
* art. 12: n.º 2 b) CCA takes note of scores ≥ 9 or ≤ 4,5 and of Inadequado for dirigentes; n.º 3 secret ballot.
* art. 12-A: Comissão Paritária composition (2 + 2, chaired by a Secretário-Geral designee), appointed by 15 April.
* art. 14: components of the ordinary evaluation; detailed reasoning for scores ≥ 9 or ≤ 4,5; signature or notification.
* art. 15: grounds for extraordinary evaluation, its basis, and its calendar (end of February / 15 March / 30 March).
* art. 16: score 1–10 in hundredths, qualitative mentions (n.º 1) and expected performance (n.os 6–9).
* art. 16-A: follow-up measures (≤ 4,5), recognition in the fourth consecutive Bom year, excepcional merit
  proposals (≥ 9), 2 extra holiday days per 6 accumulated points.
* art. 17: effects of the menção de mérito excecional (5 extra holiday days, convertible).
* art. 18: dirigentes: evaluation by 90 days before the end of the commission, redefinition / interim evaluation after
  one year, effect on the career of origin only under n.os 7–8 (commission < 3 years, on request).
* art. 19: dirigentes evaluated by the Secretário-Geral only with more than one year of contact, else a 3-member
  commission designated by the CCA.
* art. 20: dirigente procedure (report −90 days, discussion −60, 10 business days hearing, CCA opinion −30), the three
  mentions, and the 6-year bar after Inadequado.
* art. 21 / 22: reclamação (10 business days; decision 20 business days from receipt) and recurso hierárquico to the
  Presidente da AR (10 business days; decision 20 business days from filing).
* art. 25-A: ordinary revision after four years from the publication of the last revision, or at any time for a
  supervening exceptional circumstance.

Triaged: none.

## Modelling choices and readings
* Scores are in hundredths of a valor (art. 16 n.º 2 "expresso até às centésimas"): 4,5 = `450`, 8,9 = `890`.
* Calendar dates use `Law.Date`; for a procedure run in year `Y` the evaluated period is the civil year `Y − 1`.
* Business-day periods (art. 8 n.º 2 c), 20 n.º 4, 21, 22) are positions on a business-day axis (`Nat`); holidays
  are outside the DB text. "X dias antes do termo" (art. 18, 20) are calendar days on the `Date.toDays` axis.
* Months of functional contact (art. 10) are whole months; "mais de um ano" (art. 19 n.º 4), "decorrido um ano"
  (art. 18 n.º 2), "seis anos" (art. 20 n.º 5) and "quatro anos" (art. 25-A) are same day and month years later.
* Judgment facts ("especificidade das funções", "comportamentos ou qualidades pessoais", budget limits, the
  dirigente's director being heard "quando for o caso") are `Bool` inputs.
* Art. 16-A n.º 2 "No quarto ano consecutivo": reading A (adopted) = exactly the fourth consecutive Bom year; reading B
  = the fourth or any later consecutive year. They differ from the fifth year on (`recognition_readings_differ`).
* Art. 16-A n.º 5 depends on "n.º 4 do artigo 29.º do EFP", not read here: the applicability of that case and the
  accumulated points are inputs.
* Art. 20 n.º 5: if the CCA opinion is not favourable, Inadequado cannot be attributed; the text does not say which
  mention then applies, so `finalDirMention` returns `none` there.

## Findings
* `mencao_gaps_exact`, `mencao_gap_895`, `gap_score_no_measure`: depends on the reading. Art. 16 n.º
  1 defines the bands to the tenth («De 6 a 8,9 valores, Bom», «De 4,6 a 5,9 valores, Suficiente»,
  «De 1 a 4,5 valores, Insuficiente.»), but by n.º 2 the result is «expresso até às centésimas».
  - If the upper ends are taken to the letter, the scores 4,51–4,59, 5,91–5,99 and 8,91–8,99 get no
    menção, and n.os 6–9 and art. 16-A n.os 1–3, which repeat the same limits, attach nothing to
    them.
  - If each menção requires its minimum (4,6, 6 or 9), the hundredths in between stay in the lower
    menção. No defect. No theorem encodes this reading.
* Art. 15 n.º 1 b) has a wrong reference: it opens the extraordinary evaluation «nos casos previstos
  no n.º 5 do artigo 10.º», where n.º 6 is meant. Art. 10 n.º 5 is the tie-break that settles a
  disagreement between evaluators («prevalece a decisão do avaliador»); n.º 6 is the «falta,
  ausência ou impedimento do avaliador», and n.º 7 joins the same two cases as art. 15 n.º 1 b),
  with the right number: «Quando não estejam reunidas as condições previstas nos n.os 2 a 4 e nos
  casos previstos no n.º 6, a designação do avaliador compete ao CCA». The finding is only the wrong
  number: `art10n5_vs_art15n1b` illustrates what the reference would give to the letter.
* Art. 18 n.º 1 (depends on the reading) says that the evaluation of the dirigentes must «ter lugar
  até 90 dias antes do termo da respetiva comissão de serviço».
  - If «ter lugar» means to be completed, the deadline does not fit art. 20: n.º 1 lets the
    dirigente send the report up to that same day, and the discussion (n.º 2, up to 60 days before
    the term) and the hearing of 10 business days (n.º 4) come after it. With a report sent on the
    last day, the evaluation cannot end by the art. 18 deadline
    (`art18_deadline_before_hearing_end`).
  - If «ter lugar» means to begin, with the sending of the report, the two articles agree and
    art. 20 sets the deadlines of the steps that follow. No definition encodes this reading.

## Notes (not findings)
* Art. 10 n.º 5 n.º 3 limb: two superiors with equal contact time leave no prevailing evaluator
  (`art10n5_tie_undecided`); the n.º 4 limb fails likewise if neither or both set next year's objectives.
* Art. 10 n.os 2–4: with successive superiors over a 12-month period, at most two can each reach six months
  (`at_most_two_qualify`), so n.º 4 covers every case with more than one qualifying superior.
* Art. 12 n.º 2 b) / art. 14 n.º 2 use the same thresholds; they coincide exactly with Muito Bom ∪ Insuficiente
  (`extreme_iff_mb_or_insuf`).
* Art. 8 / 15 / 12-A calendars are consistent: criteria (15 Jan) < extraordinary notice (end Feb) < elements (15 Mar)
  < reports (30 Mar) < CCA and Comissão Paritária (15 Apr) < homologation (30 Apr) (`calendar_chain`).
* Art. 12-A: the Comissão Paritária has 2 + 2 members and no casting vote is stated; it only gives opinions.
* Art. 8 n.º 2 a) begins "a) a)" in the DB text (artefact). Art. 20 n.º 1 cites "n.º 2 do artigo 7.º" (model report),
  not read here.

## Left out
* Art. 12 n.º 1 composition and n.º 2 a), c)–e) competences, art. 18 n.os 4–6 and art. 21 n.º 4 are organisational.
-/

namespace Law.Acts.RAR_49_2015.P007

open Law

/-- Same day and month `k` years later (29 February kept as is). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 16 — score and qualitative mention -/

/-- Source: RAR 49/2015 [decreto] art. 16 n.º 1 (vigor 2019-04-06). Admissible global result, 1 to 10 valores, in
hundredths (n.º 2). -/
def validScore (s : Nat) : Prop := 100 ≤ s ∧ s ≤ 1000

inductive Mencao | muitoBom | bom | suficiente | insuficiente
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 16 n.º 1 (vigor 2019-04-06). Mention for a score in hundredths: 9–10 Muito Bom,
6–8,9 Bom, 4,6–5,9 Suficiente, 1–4,5 Insuficiente; `none` when no band applies. -/
def mencao (s : Nat) : Option Mencao :=
  if 900 ≤ s ∧ s ≤ 1000 then some .muitoBom
  else if 600 ≤ s ∧ s ≤ 890 then some .bom
  else if 460 ≤ s ∧ s ≤ 590 then some .suficiente
  else if 100 ≤ s ∧ s ≤ 450 then some .insuficiente
  else none

inductive ExpectedPerformance | integralRelevant | majorityDiligent | someAdequate | notMajorityInadequate
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 16 n.º 6 (vigor 2019-04-06). Expected performance per score (n.os 6–9: ≥ 9,
6–8,9, 4,6–5,9, ≤ 4,5). -/
def expectedPerformance (s : Nat) : Option ExpectedPerformance :=
  if 900 ≤ s then some .integralRelevant
  else if 600 ≤ s ∧ s ≤ 890 then some .majorityDiligent
  else if 460 ≤ s ∧ s ≤ 590 then some .someAdequate
  else if s ≤ 450 then some .notMajorityInadequate
  else none

/-- Finding that depends on the reading: if the upper ends of art. 16 n.º 1 are taken to the letter,
exactly the scores 4,51–4,59, 5,91–5,99 and 8,91–8,99 get no menção. If each menção only requires
its minimum, those scores stay in the lower one and there is no defect. -/
theorem mencao_gaps_exact (s : Nat) (h : validScore s) :
    mencao s = none ↔ (451 ≤ s ∧ s ≤ 459) ∨ (591 ≤ s ∧ s ≤ 599) ∨ (891 ≤ s ∧ s ≤ 899) := by
  unfold validScore at h
  unfold mencao
  repeat' split
  all_goals simp
  all_goals omega

theorem mencao_gap_895 : validScore 895 ∧ mencao 895 = none ∧ expectedPerformance 895 = none := by
  unfold validScore; decide

/-! ## Art. 12 n.º 2 b), art. 14 n.º 2 — extreme scores -/

/-- Source: RAR 49/2015 [decreto] art. 14 n.º 2 (vigor 2019-04-06). Score ≥ 9 or ≤ 4,5: the evaluator must give
detailed reasons. -/
def requiresDetailedReasons (s : Nat) : Bool := 900 ≤ s || s ≤ 450

/-- Source: RAR 49/2015 [decreto] art. 12 n.º 2 b) (vigor 2026-01-01). The CCA takes note of scores ≥ 9 or ≤ 4,5 and of
Inadequado mentions given to dirigentes. -/
def ccaTakesNote (s : Option Nat) (dirigenteInadequado : Bool) : Bool :=
  dirigenteInadequado || match s with
    | some s => 900 ≤ s || s ≤ 450
    | none => false

/-- Source: RAR 49/2015 [decreto] art. 12 n.º 3 (vigor 2026-01-01). CCA deliberations under n.º 2 that assess behaviour
or personal qualities are by secret ballot, reasons (when required) drafted by the Secretário-Geral. -/
def secretBallot (underN2 involvesPersonalQualities : Bool) : Bool := underN2 && involvesPersonalQualities

theorem extreme_iff_mb_or_insuf (s : Nat) (h : validScore s) :
    requiresDetailedReasons s = true ↔ (mencao s = some .muitoBom ∨ mencao s = some .insuficiente) := by
  unfold validScore at h
  unfold requiresDetailedReasons mencao
  repeat' split
  all_goals simp
  all_goals omega

/-! ## Art. 16-A / 17 — measures -/

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 1 (vigor 2026-01-01). Score ≤ 4,5 must carry concrete follow-up
measures (training plan, possibly internal mobility). -/
def followUpRequired (s : Nat) : Bool := s ≤ 450

/-- Bom band used by art. 16-A n.º 2: 6 ≤ s ≤ 8,9. -/
def bomBand (s : Nat) : Bool := 600 ≤ s && s ≤ 890

/-- Number of consecutive Bom-band years ending with the most recent (history most recent first). -/
def bomRun : List Nat → Nat
  | [] => 0
  | s :: rest => if bomBand s then bomRun rest + 1 else 0

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 2 (vigor 2026-01-01). Reading A: in the fourth consecutive year with
6 ≤ score ≤ 8,9 the evaluator may propose recognition measures. -/
def recognitionMayBeProposedA (hist : List Nat) : Bool := bomRun hist == 4

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 2 (vigor 2026-01-01). Reading B: fourth or later consecutive year. -/
def recognitionMayBeProposedB (hist : List Nat) : Bool := 4 ≤ bomRun hist

theorem recognition_readings_differ :
    recognitionMayBeProposedA [700, 700, 700, 700, 700] = false ∧
    recognitionMayBeProposedB [700, 700, 700, 700, 700] = true := by decide

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 3 (vigor 2026-01-01). Score ≥ 9: the evaluator or the CCA may propose a
menção de mérito excecional. -/
def meritMayBeProposed (s : Nat) : Bool := 900 ≤ s

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 4 (vigor 2026-01-01). Measures of n.os 1–2 must fit the annual training
plan and budget limits. -/
def measureAdmissible (inTrainingPlan withinBudget : Bool) : Bool := inTrainingPlan && withinBudget

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 5 (vigor 2026-01-01). In the case of EFP art. 29 n.º 4 (input): two
extra holiday days per 6 accumulated points. -/
def extraHolidayDaysPoints (efpCase : Bool) (points : Nat) : Nat := if efpCase then 2 * (points / 6) else 0

/-- Source: RAR 49/2015 [decreto] art. 16-A n.º 5 (vigor 2026-01-01). Conversion into pay on written option, subject to
budget limits. -/
def pointsDaysConvertible (optedInWriting withinBudget : Bool) : Bool := optedInWriting && withinBudget

/-- The same finding, on the same reading to the letter: a score in a gap triggers none of the
measures of art. 16-A n.os 1–3. -/
theorem gap_score_no_measure :
    followUpRequired 895 = false ∧ bomBand 895 = false ∧ meritMayBeProposed 895 = false := by decide

/-- Source: RAR 49/2015 [decreto] art. 17 n.º 3 (vigor 2019-04-06). Mérito excecional: five extra holiday days that
year. -/
def meritExtraHolidayDays (meritAwarded : Bool) : Nat := if meritAwarded then 5 else 0

/-- Source: RAR 49/2015 [decreto] art. 17 n.º 3 (vigor 2019-04-06). The five days are convertible into pay at the
employee's option, subject to budget limits. -/
def meritDaysConvertible (meritAwarded opted withinBudget : Bool) : Bool := meritAwarded && opted && withinBudget

/-- Source: RAR 49/2015 [decreto] art. 17 n.º 5 (vigor 2019-04-06). Training or work visit proposed under n.º 4 needs the
Secretário-Geral's authorisation within budget limits. -/
def meritVisitAuthorised (proposedByEvaluator sgAuthorises withinBudget : Bool) : Bool :=
  proposedByEvaluator && sgAuthorises && withinBudget

/-! ## Art. 8 / 15 / 12-A — annual calendar (procedure run in year `Y`) -/

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 2 (vigor 2019-04-06). The ordinary evaluation run in year `Y` covers civil
year `Y − 1`. -/
def periodEvaluated (Y : Nat) : Nat := Y - 1

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 1 (vigor 2019-04-06). CCA criteria fixed by 15 January. -/
def criteriaDeadline (Y : Nat) : Date := ⟨Y, 1, 15⟩

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 2 a) (vigor 2019-04-06). Completed reports to the Secretário-Geral by
30 March (also extraordinary evaluation, n.º 3). -/
def reportsDeadline (Y : Nat) : Date := ⟨Y, 3, 30⟩

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 2 b) (vigor 2019-04-06). CCA meeting for art. 12 n.º 2 b), d), e) by
15 April. -/
def ccaMeetingDeadline (Y : Nat) : Date := ⟨Y, 4, 15⟩

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 2 c) (vigor 2019-04-06). Homologation by 30 April. -/
def homologationDeadline (Y : Nat) : Date := ⟨Y, 4, 30⟩

/-- Source: RAR 49/2015 [decreto] art. 8 n.º 2 c) (vigor 2019-04-06). Notification of the interested parties within
10 business days of homologation (business-day axis). -/
def notifiedInTime (homologationBD notificationBD : Nat) : Prop :=
  homologationBD ≤ notificationBD ∧ notificationBD ≤ homologationBD + 10

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 5 (vigor 2019-04-06). HR notifies those liable to extraordinary
evaluation by the end of February. -/
def extraNoticeDeadline (Y : Nat) : Date := ⟨Y, 2, Date.daysInMonth Y 2⟩

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 5 (vigor 2019-04-06). Elements due by 15 March. -/
def extraElementsDeadline (Y : Nat) : Date := ⟨Y, 3, 15⟩

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 8 (vigor 2019-04-06). Extraordinary proposals to the Secretário-Geral by
30 March (same date as art. 8 n.º 2 a), as n.º 3 of art. 8 requires). -/
def extraProposalsDeadline (Y : Nat) : Date := ⟨Y, 3, 30⟩

/-- Source: RAR 49/2015 [decreto] art. 12-A n.º 4 (vigor 2019-04-06). Comissão Paritária appointed by 15 April. -/
def paritariaDeadline (Y : Nat) : Date := ⟨Y, 4, 15⟩

/-- Source: RAR 49/2015 [decreto] art. 12-A n.º 2 (vigor 2019-04-06). Valid composition: two designated by the
Secretário-Geral, two worker representatives (the representative at the Conselho de Administração and one named by the
union), chaired by a Secretário-Geral designee (n.º 3). -/
structure Paritaria where
  sgDesignees : Nat
  caRepresentative : Bool
  unionNominee : Bool
  chairIsSgDesignee : Bool

/-- Source: RAR 49/2015 [decreto] art. 12-A n.º 2 (vigor 2019-04-06). Composition check (n.os 2–3). -/
def Paritaria.valid (p : Paritaria) : Bool :=
  p.sgDesignees == 2 && p.caRepresentative && p.unionNominee && p.chairIsSgDesignee

theorem febEnd_le (Y : Nat) : Date.daysInMonth Y 2 ≤ 29 := by
  simp only [Date.daysInMonth]; split <;> omega

/-- The calendars of art. 8, 15 and 12-A are ordered consistently in every year. -/
theorem calendar_chain (Y : Nat) :
    criteriaDeadline Y < extraNoticeDeadline Y ∧ extraNoticeDeadline Y < extraElementsDeadline Y ∧
    extraElementsDeadline Y < reportsDeadline Y ∧ extraProposalsDeadline Y = reportsDeadline Y ∧
    reportsDeadline Y < ccaMeetingDeadline Y ∧ paritariaDeadline Y = ccaMeetingDeadline Y ∧
    ccaMeetingDeadline Y < homologationDeadline Y := by
  have := febEnd_le Y
  refine ⟨?_, ?_, ?_, rfl, ?_, rfl, ?_⟩ <;>
  · show Date.key _ < Date.key _
    simp only [criteriaDeadline, extraNoticeDeadline, extraElementsDeadline, reportsDeadline,
      ccaMeetingDeadline, homologationDeadline, Date.key]
    omega

/-! ## Art. 10 / 15 — who evaluates, extraordinary evaluation -/

structure Superior where
  contactMonths : Nat
  setNextYearObjectives : Bool
  deriving DecidableEq, Repr

structure EvalCase where
  monthsWorked : Nat
  superiors : List Superior
  /-- art. 10 n.º 6 / art. 15 n.º 1 a): falta, ausência ou impedimento do avaliador. -/
  evaluatorAbsent : Bool
  deriving Repr

inductive Evaluators
  | single (a : Superior)          -- n.º 2
  | two (a b : Superior)           -- n.º 4
  | allSuperiors (l : List Superior) -- n.º 3
  | ccaDesignates                  -- n.º 7
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 10 n.º 2 (vigor 2026-01-01). Superiors with at least six months of contact. -/
def qualifying (c : EvalCase) : List Superior := c.superiors.filter (fun s => 6 ≤ s.contactMonths)

/-- Source: RAR 49/2015 [decreto] art. 10 n.º 7 (vigor 2026-01-01). Who evaluates: n.º 2 single superior with ≥ 6
months; n.º 4 both of two such superiors; n.º 3 all superiors when none qualifies and more than six months were worked;
otherwise (and on absence, n.º 6) the CCA designates. -/
def evaluators (c : EvalCase) : Evaluators :=
  if c.evaluatorAbsent then .ccaDesignates
  else match qualifying c with
    | [a] => .single a
    | [a, b] => .two a b
    | [] => if 6 < c.monthsWorked ∧ c.superiors ≠ [] then .allSuperiors c.superiors else .ccaDesignates
    | _ => .ccaDesignates

/-- Unique element maximising `contactMonths`, if any. -/
def uniqueMax (l : List Superior) : Option Superior :=
  let m := l.foldl (fun acc s => max acc s.contactMonths) 0
  match l.filter (fun s => s.contactMonths == m) with
  | [a] => some a
  | _ => none

/-- Source: RAR 49/2015 [decreto] art. 10 n.º 5 (vigor 2026-01-01). On disagreement: under n.º 3 the evaluator with
the longest contact prevails; under n.º 4 the one who set next year's objectives. `none` = no rule applies. -/
def prevailing (c : EvalCase) : Option Superior :=
  match evaluators c with
  | .allSuperiors l => uniqueMax l
  | .two a b =>
      match a.setNextYearObjectives, b.setNextYearObjectives with
      | true, false => some a
      | false, true => some b
      | _, _ => none
  | _ => none

/-- Source: RAR 49/2015 [decreto] art. 10 n.º 8 (vigor 2026-01-01). Dirigentes are evaluated by the Secretário-Geral. -/
def dirigenteEvaluatedBySG : Bool := true

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 1 (vigor 2019-04-06). Grounds for extraordinary
evaluation, with the reference of b) to «n.º 5 do artigo 10.º» (disagreement under n.os 3/4) taken
to the letter. It is a wrong reference to n.º 6, whose cases a) already covers. -/
def extraordinaryDue (c : EvalCase) (disagreement functionsPreventKnowledge outsideARNotEvaluable : Bool) : Bool :=
  let multi := match evaluators c with
    | .allSuperiors _ | .two _ _ => true
    | _ => false
  c.evaluatorAbsent                                  -- a)
  || evaluators c == .ccaDesignates                  -- b) n.os 2–4 not met
  || (multi && disagreement)                         -- b) n.º 5 cases
  || functionsPreventKnowledge                       -- c)
  || outsideARNotEvaluable                           -- e)

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 3 (vigor 2019-04-06). Extraordinary evaluation basis: self-assessment and
curricular weighting, by evaluators designated by the CCA (n.º 2). -/
structure ExtraordinaryBasis where
  selfAssessment : Bool
  curricularWeighting : Bool
  evaluatorsDesignatedByCCA : Bool

/-- Source: RAR 49/2015 [decreto] art. 15 n.º 3 (vigor 2019-04-06). Completeness of the extraordinary basis. -/
def ExtraordinaryBasis.complete (b : ExtraordinaryBasis) : Bool :=
  b.selfAssessment && b.curricularWeighting && b.evaluatorsDesignatedByCCA

/-- Art. 10 n.º 7 CCA designation is always also a ground of art. 15 n.º 1 a)/b). -/
theorem cca_designation_is_extraordinary (c : EvalCase) (d f e : Bool) (h : evaluators c = .ccaDesignates) :
    extraordinaryDue c d f e = true := by
  simp [extraordinaryDue, h]

/-- Illustration of the wrong reference in art. 15 n.º 1 b) (n.º 5 of art. 10 instead of n.º 6):
taken to the letter, it would add an extraordinary evaluation to a disagreement in an n.º 4 case,
which art. 10 n.º 5 already settles. The finding is the wrong number, not this outcome. -/
theorem art10n5_vs_art15n1b :
    let a : Superior := ⟨6, true⟩
    let b : Superior := ⟨6, false⟩
    let c : EvalCase := ⟨12, [a, b], false⟩
    prevailing c = some a ∧ extraordinaryDue c true false false = true := by decide

/-- Note: n.º 3 case with two superiors of equal contact (4 + 4 months, 8 worked) has no prevailing evaluator. -/
theorem art10n5_tie_undecided :
    let c : EvalCase := ⟨8, [⟨4, false⟩, ⟨4, true⟩], false⟩
    evaluators c = .allSuperiors c.superiors ∧ prevailing c = none := by decide

/-- With successive superiors (contact sums to at most 12 months), at most two reach six months. -/
theorem at_most_two_qualify (a b c : Nat) (h : a + b + c ≤ 12) : ¬ (6 ≤ a ∧ 6 ≤ b ∧ 6 ≤ c ∧ 0 < c) := by
  omega

/-! ## Art. 14 — ordinary evaluation -/

/-- Source: RAR 49/2015 [decreto] art. 14 n.º 1 (vigor 2019-04-06). Mandatory components (d) revoked). -/
structure OrdinaryComponents where
  selfAssessment : Bool
  assessmentOfObjectivesCompetencesIntegrity : Bool
  interview : Bool

/-- Source: RAR 49/2015 [decreto] art. 14 n.º 1 (vigor 2019-04-06). All components present. -/
def OrdinaryComponents.complete (o : OrdinaryComponents) : Bool :=
  o.selfAssessment && o.assessmentOfObjectivesCompetencesIntegrity && o.interview

inductive Acknowledgement | signature | emailOrCPANotification
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 14 n.º 4 (vigor 2019-04-06). After the interview (n.º 3) the evaluated person
signs; if unwilling or unable, notification by e-mail or a CPA form. -/
def acknowledgement (willingAndAbleToSign : Bool) : Acknowledgement :=
  if willingAndAbleToSign then .signature else .emailOrCPANotification

/-! ## Art. 18 / 19 / 20 — dirigentes (days on the `Date.toDays` axis) -/

/-- Source: RAR 49/2015 [decreto] art. 18 n.º 1 (vigor 2019-04-06). Evaluation must take place by 90 days before the end
of the commission. -/
def art18Deadline (term : Date) : Nat := term.toDays - 90

/-- Source: RAR 49/2015 [decreto] art. 18 n.º 2 (vigor 2019-04-06). Redefinition of objectives or interim evaluation may
be requested once one year of the commission has elapsed. -/
def mayRequestRedefinition (start now : Date) : Bool := decide (plusYears start 1 ≤ now)

/-- Source: RAR 49/2015 [decreto] art. 18 n.º 7 (vigor 2019-04-06). A former dirigente with less than three years in
commission may request evaluation (extraordinary regime). -/
def mayRequestCareerEvaluation (formerDirigente : Bool) (monthsInCommission : Nat) : Bool :=
  formerDirigente && monthsInCommission < 36

/-- Source: RAR 49/2015 [decreto] art. 18 n.º 3 (vigor 2019-04-06). The dirigente evaluation affects the career of
origin only when obtained under n.º 7 (n.º 8). -/
def affectsCareerOfOrigin (requestedUnderN7 : Bool) : Bool := requestedUnderN7

inductive DirEvaluator | secretarioGeral | commissionOfThree
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 19 n.º 4 (vigor 2026-01-01). The Secretário-Geral evaluates only with more than
one year of contact; otherwise the CCA designates a 3-member commission (n.º 5). -/
def dirEvaluator (contactStart evalDate : Date) : DirEvaluator :=
  if plusYears contactStart 1 < evalDate then .secretarioGeral else .commissionOfThree

/-- Source: RAR 49/2015 [decreto] art. 19 n.º 1 (vigor 2026-01-01). Dirigentes subject to this section: directors of
services and heads of division appointed under the LOFAR; heads of division are evaluated after hearing their director
when applicable (n.º 3). -/
inductive DirPost | diretorServicos | chefeDivisao
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 19 n.º 3 (vigor 2026-01-01). Whether the director of services must be heard. -/
def hearDirector (p : DirPost) (applicable : Bool) : Bool := p == .chefeDivisao && applicable

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Report due by 90 days before cessation. -/
def reportDeadline (term : Date) : Nat := term.toDays - 90

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Discussion (and notification of the intended
mention, n.º 4) by 60 days before the term. -/
def discussionDeadline (term : Date) : Nat := term.toDays - 60

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Hearing period of 10 business days after
notification. -/
def hearingBusinessDays : Nat := 10

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 5 (vigor 1900-01-01). CCA opinion on Inadequado by 30 days before the
term. -/
def ccaOpinionDeadline (term : Date) : Nat := term.toDays - 30

inductive DirMencao | relevante | adequado | inadequado
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Inadequado needs a favourable CCA opinion;
otherwise the proposal stands. `none`: Inadequado blocked, fallback not stated. -/
def finalDirMention (proposed : DirMencao) (ccaFavourable : Bool) : Option DirMencao :=
  if proposed = .inadequado ∧ ¬ ccaFavourable then none else some proposed

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Inadequado bars appointment to any dirigente post
for six years from the cessation of the commission. -/
def barredFromDirigentePost (m : DirMencao) (cessation now : Date) : Bool :=
  m == .inadequado && decide (cessation ≤ now ∧ now < plusYears cessation 6)

/-- Timeline of a dirigente evaluation: report day, notification day, end of hearing (calendar days). -/
structure DirTimeline where
  report : Nat
  notification : Nat
  hearingEnd : Nat

/-- Source: RAR 49/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Compliant timeline: report on time, notification
after the report and by −60, hearing of 10 business days (≥ 10 calendar days) after notification. -/
def DirTimeline.compliant (term : Date) (t : DirTimeline) : Prop :=
  t.report ≤ reportDeadline term ∧ t.report ≤ t.notification ∧ t.notification ≤ discussionDeadline term ∧
  t.notification + hearingBusinessDays ≤ t.hearingEnd

/-- Finding that depends on the reading: if «ter lugar» (art. 18 n.º 1) means to be completed and
the report is sent on the last day allowed by art. 20 n.º 1, the procedure cannot end by the art. 18
deadline. If it means to begin, with the report, the two articles agree. -/
theorem art18_deadline_before_hearing_end (term : Date) (t : DirTimeline)
    (hc : t.compliant term) (hlast : t.report = reportDeadline term) :
    art18Deadline term < t.hearingEnd := by
  unfold DirTimeline.compliant reportDeadline discussionDeadline hearingBusinessDays at hc
  unfold reportDeadline at hlast
  unfold art18Deadline
  omega

/-! ## Art. 21 / 22 — reclamação and recurso (business-day axis) -/

/-- Source: RAR 49/2015 [decreto] art. 21 n.º 1 (vigor 2019-04-06). Written complaint to the Secretário-Geral within 10
business days of notification of the homologation. -/
def reclamacaoTimely (notifiedBD filedBD : Nat) : Prop := notifiedBD ≤ filedBD ∧ filedBD ≤ notifiedBD + 10

inductive PriorOpinion | comissaoParitaria | ccaFavourable
  deriving DecidableEq, Repr

/-- Source: RAR 49/2015 [decreto] art. 21 n.º 2 (vigor 2019-04-06). Opinion required before deciding: Comissão
Paritária for ordinary/extraordinary evaluations; favourable CCA opinion for Inadequado to a dirigente (n.º 3). -/
def priorOpinion (dirigenteInadequado : Bool) : PriorOpinion :=
  if dirigenteInadequado then .ccaFavourable else .comissaoParitaria

/-- Source: RAR 49/2015 [decreto] art. 21 n.º 5 (vigor 2019-04-06). Decision within 20 business days of receipt. -/
def reclamacaoDecisionDeadline (receivedBD : Nat) : Nat := receivedBD + 20

/-- Source: RAR 49/2015 [decreto] art. 22 n.º 1 (vigor 2019-04-06). Recurso hierárquico to the Presidente da AR within
10 business days of notification of the complaint decision. -/
def recursoTimely (notifiedBD filedBD : Nat) : Prop := notifiedBD ≤ filedBD ∧ filedBD ≤ notifiedBD + 10

/-- Source: RAR 49/2015 [decreto] art. 22 n.º 2 (vigor 2019-04-06). Decision within 20 business days of filing. -/
def recursoDecisionDeadline (filedBD : Nat) : Nat := filedBD + 20

/-- Worst case on time: from notification of the homologation to the appeal decision is 60 business days plus the
(unregulated) time to notify the complaint decision. -/
theorem max_chain (n0 rec recDec notif2 app : Nat) (h1 : reclamacaoTimely n0 rec)
    (h2 : recDec ≤ reclamacaoDecisionDeadline rec) (h3 : recursoTimely notif2 app) :
    recursoDecisionDeadline app ≤ n0 + 60 + (notif2 - recDec) := by
  unfold reclamacaoTimely at h1; unfold recursoTimely at h3
  unfold reclamacaoDecisionDeadline at h2; unfold recursoDecisionDeadline
  omega

/-! ## Art. 25-A — revision -/

/-- Source: RAR 49/2015 [decreto] art. 25-A n.º 1 (vigor 2019-04-06). Ordinary revision once four years have elapsed
since publication of the last revision; any time for a supervening exceptional circumstance (n.º 2). -/
def revisionAllowed (lastRevisionPublished now : Date) (exceptional : Bool) : Bool :=
  exceptional || decide (plusYears lastRevisionPublished 4 ≤ now)

end Law.Acts.RAR_49_2015.P007
