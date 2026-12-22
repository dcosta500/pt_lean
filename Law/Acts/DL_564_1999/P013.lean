import Law.Common

/-!
# DL 564/1999 (estatuto da carreira de técnico de diagnóstico e terapêutica) — batch 013

## Articles formalized (all 24 of the batch; nothing is triaged)
* art. 9 (técnico-director: eligibility, three-year renewable commission, 10-working-day call, who screens the
  candidacies, pay index 235/270), art. 10 (automatic cessation without a renewal proposal 60 days ahead; index on
  return), art. 11 (coordinator: eligibility, minimum of four technicians, four-year term, tie-break factors, pay, three-
  year progression modules; the competence lists of n.º 9/10 are kept as data only).
* art. 15 (access ladder: three years in the category + Satisfaz, selection method per category), art. 16 (escalão on
  promotion), art. 17 (progression in three-year modules with Satisfaz).
* arts. 21–24, 27, 28 (performance evaluation: who evaluates, homologation by 30 June, three-yearly cycle, the calendar
  of the critical report and interviews, the comissão técnica, reclamation and appeal deadlines).
* arts. 38, 40, 42–44, 49–53, 59, 60 (concursos: validity, jury composition and functioning, deadlines, exclusion and
  notification modes, approval threshold and tie-break orders).

## Modelling choices and readings
* Periods in "dias úteis" are inputs counting working days elapsed (the DB has no holiday calendar). Calendar dates use
  `Law.Date`; "três anos"/"um ano" are calendar years with 29 February clamped (`addYears`).
* Categories are ranked 0 (2.ª classe) … 4 (especialista de 1.ª classe), following art. 4 n.º 1.
* Anexo I (the salary scales) is "ver tabela no documento original" in the DB. Every scale is therefore a parameter: a
  list of indices by escalão, increasing. "Índice superior mais aproximado" (arts. 10 n.º 2, 11 n.º 6, 16 b)) is read as
  the smallest index of the scale strictly above the one held (`firstAbove`).
* art. 9 n.º 6: «índice inferior ou superior ao 215» says nothing for an origin index of exactly 215
  (`art9_index215_uncovered`). Whether 215 is an index of the scales cannot be checked because Anexo I is missing, so
  this is recorded as a note, not a finding.
* art. 16 b) "escalão seguinte" is read as the escalão after the one given by the closest higher index, applied when
  the index the person would reach by progression in the origin category exceeds that closest higher index.
* art. 21 n.º 4 b) applies when there is no subcoordinator (a) says "sempre que exista").
* art. 24 n.º 7/8: the report is due by 15 February and the interviews by 31 May of the year after the triennium.
* art. 27 n.º 4: the mandate runs from 1 January of the year after the constitution, for three years; the extension
  "se necessário, para conclusão de processos já iniciados" is a Bool input.
* art. 28: the reclamation runs from the notice of the mention (art. 24 n.º 9). The chain of maximum periods
  reclamation (5) + decision (5) + request for the comissão técnica (5) + its report (art. 27 n.º 5: 10) is 25 working
  days when each period starts only after the previous one ends.
* art. 50 n.º 1: «fixa em cada caso … dentro dos prazos seguintes» is read as a maximum per type of concurso.
* art. 52 n.º 2: alínea c) (personal notice when all are in the service) overlaps a)/b); it is read as an alternative
  allowed in that case (`art52_modes_overlap`), not a conflict.
* art. 59 n.º 1: classifications are in hundredths of a valor; approval is `≥ 9,50` (the "por arredondamento" clause).
* art. 59 n.º 6 (further criteria fixed by the jury) is the fallback `none` of the comparison.

## Findings
* `art28_full_chain_exceeds_june_weekdays` / `art28_without_committee_fits_june`: depends on the
  reading. The interviews «terão lugar até 31 de Maio» (art. 24 n.º 8), and the head of service
  decides on a discordant parecer «até 30 de Junho» (art. 28 n.º 4), the date by which art. 22
  n.º 2 also wants the homologation. If the interview is held on 31 May and everyone uses the full
  period, the chain of art. 28 n.os 1 to 3 plus the comissão técnica's 10 working days (art. 27
  n.º 5) needs 25 working days, and June never has more than 22 weekdays; without the committee,
  15 always fit. There is no conflict if 31 May is only a limit and the service holds the
  interviews early enough to meet 30 June, or if the committee's 10 days run, as art. 27 n.º 5
  says, from the «recepção da reclamação do interessado» and that is the one made to the
  evaluators in the first five days. DL 111/2017 art. 22 n.º 1 revoked the act, but n.º 2 keeps it
  for the «avaliação do desempenho» until that matter is regulated; no such regulation was found
  in the DB.

## Notes (not findings)
* art. 52 n.º 3 applies art. 66 (counting of the *appeal* period) to the participation period; art. 52 n.º 5 cites
  "n.º 1 do artigo 66.º", but art. 66 has no numbered paragraphs and the hierarchical appeal is in art. 65 n.º 1. The
  slip affects only what the notice must mention.
* art. 40 n.º 7 ("unicamente por pessoal da carreira e da profissão") is expressly derogated by n.os 8–9, which open
  with "não sendo possível" / "comprovada impossibilidade"; encoded as a fallback order.
* art. 27 n.º 2 writes "designadas" for "designados": drafting slip.

## Left out
Art. 11 n.º 1 (purpose), n.os 9–10 (lists of duties, recorded as `CoordDuty` only), art. 42
n.os 1–2, art. 43 n.os 2–4, art. 44 n.º 1, art. 49 n.os 2–3, art. 53 n.º 1, art. 60 n.º 2 and 7:
statements of duty or procedure with no decidable condition. Cross-references to the CPA
(arts. 73, 100–105) are not expanded.
-/

namespace Law.Acts.DL_564_1999.P013

open Law

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Categories and shared helpers -/

/-- Categories of the career (art. 4 n.º 1), ranked 0..4. -/
inductive Cat | seg | prim | principal | esp | esp1
  deriving DecidableEq, Repr

def Cat.rank : Cat → Nat
  | .seg => 0 | .prim => 1 | .principal => 2 | .esp => 3 | .esp1 => 4

/-- Performance mention (art. 20: Satisfaz / Não satisfaz). -/
inductive Mention | satisfaz | naoSatisfaz
  deriving DecidableEq, Repr

/-- Smallest index of the scale strictly above `cur`, with its 1-based escalão. -/
def firstAbove : List Nat → Nat → Option (Nat × Nat)
  | [], _ => none
  | i :: is, cur =>
    if cur < i then some (1, i) else (firstAbove is cur).map (fun p => (p.1 + 1, p.2))

theorem firstAbove_gt (s : List Nat) (cur e i : Nat) (h : firstAbove s cur = some (e, i)) : cur < i := by
  induction s generalizing e with
  | nil => simp [firstAbove] at h
  | cons j js ih =>
    unfold firstAbove at h
    by_cases hc : cur < j
    · simp [hc] at h; omega
    · simp only [hc, if_false] at h
      cases hf : firstAbove js cur with
      | none => simp [hf] at h
      | some p =>
        simp [hf] at h
        exact ih p.1 (by rw [hf]; obtain ⟨_, h2⟩ := h; subst h2; rfl)

/-- Index of escalão `e` (1-based) of a scale. -/
def indexAt (s : List Nat) (e : Nat) : Option Nat := s[e - 1]?

/-! ## Art. 9 — técnico-director -/

/-- Qualifications listed in art. 9 n.º 1 (and art. 11 n.º 2). -/
structure Qualif where
  /-- CESE or curso complementar em Ensino e Administração, or postgraduate diploma in Gestão/Administração Pública. -/
  managementCourse : Bool
  /-- Licenciatura or legal equivalent. -/
  licenciado : Bool
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Eligible for técnico-director: especialista or
especialista de 1.ª classe, with the management course and a licenciatura. -/
def art9Eligible (c : Cat) (q : Qualif) : Bool :=
  (c == .esp || c == .esp1) && q.managementCourse && q.licenciado

/-- Source: DL 564/1999 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Commission of service of three years, renewable
for equal periods: the end of the commission after `renewals` renewals. -/
def art9CommissionEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-- Source: DL 564/1999 [decreto] art. 9 n.º 3 (vigor 1900-01-01). A candidacy is admissible if lodged within 10
working days of the publication in the Diário da República and accompanied by the professional CV. -/
def art9CandidacyOk (workingDaysSincePublication : Nat) (withCV : Bool) : Bool :=
  decide (workingDaysSincePublication ≤ 10) && withCV

/-- Who analyses the candidacies (art. 9 n.º 4). -/
inductive Screener | conselhoTecnico | commission3
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 9 n.º 4 (vigor 1900-01-01). The conselho técnico of art. 13 screens if it exists
and has at least two technicians of category ≥ especialista; otherwise a commission of three técnicos-directores or
coordenadores of the same profession, category ≥ especialista. -/
def art9Screener (conselhoExists : Bool) (techniciansEspOrAbove : Nat) : Screener :=
  if conselhoExists && decide (2 ≤ techniciansEspOrAbove) then .conselhoTecnico else .commission3

/-- Source: DL 564/1999 [decreto] art. 9 n.º 4 (vigor 1900-01-01). A valid three-member commission: each member is a
técnico-director or coordenador of the same profession with category ≥ especialista. -/
def art9CommissionValid (members : List (Bool × Bool × Cat)) : Bool :=
  members.length == 3 && members.all (fun (dirOrCoord, sameProf, c) => dirOrCoord && sameProf && decide (3 ≤ c.rank))

/-- Source: DL 564/1999 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Pay index of the técnico-director: 235 if the
origin index is below 215, 270 if above; `none` for exactly 215 (the text is silent). -/
def art9PayIndex (originIndex : Nat) : Option Nat :=
  if originIndex < 215 then some 235 else if 215 < originIndex then some 270 else none

/-- The text gives no index for an origin index of exactly 215. -/
theorem art9_index215_uncovered : art9PayIndex 215 = none := rfl

/-- For any origin index below 270, appointment as técnico-director (when the rule applies) raises the index. -/
theorem art9_pay_raises (o i : Nat) (h : art9PayIndex o = some i) (hlo : o < 270) : o < i := by
  unfold art9PayIndex at h
  split at h
  · cases h; omega
  · split at h
    · cases h; omega
    · cases h

/-- Source: DL 564/1999 [decreto] art. 9 n.º 7 (vigor 1900-01-01). Time in the commission counts for progression in
the origin category and promotion: years counted = years in the category + years in commission. -/
def art9CountedYears (yearsInCategory yearsInCommission : Nat) : Nat := yearsInCategory + yearsInCommission

/-! ## Art. 10 — cessation of the commission -/

/-- Source: DL 564/1999 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The commission ceases automatically at the end of
its period unless the head of service presents a renewal proposal at least 60 days before the end. -/
def art10Renews (periodEnd : Date) (proposal : Option Date) : Bool :=
  match proposal with
  | none => false
  | some p => decide (p.toDays + 60 ≤ periodEnd.toDays)

/-- Source: DL 564/1999 [decreto] art. 10 n.º 2 (vigor 1900-01-01). On return to the origin category, placement in the
index immediately above the one held in the scale (`none` when already at the top). -/
def art10ReturnIndex (originScale : List Nat) (heldIndex : Nat) : Option Nat :=
  (firstAbove originScale heldIndex).map Prod.snd

theorem art10_return_raises (s : List Nat) (h i : Nat) (hr : art10ReturnIndex s h = some i) : h < i := by
  unfold art10ReturnIndex at hr
  cases hf : firstAbove s h with
  | none => simp [hf] at hr
  | some p => simp [hf] at hr; subst hr; exact firstAbove_gt s h p.1 p.2 hf

/-! ## Art. 11 — coordination -/

/-- Source: DL 564/1999 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Eligible as coordinator: category ≥ técnico
principal, management course and licenciatura, and holding the highest category in the profession. -/
def art11Eligible (c : Cat) (q : Qualif) (highestCategoryInProfession : Nat) : Bool :=
  decide (2 ≤ c.rank) && q.managementCourse && q.licenciado && decide (c.rank = highestCategoryInProfession)

/-- Source: DL 564/1999 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Coordination exists only with at least four
técnicos de diagnóstico e terapêutica in the profession. -/
def art11CoordinationExists (techniciansInProfession : Nat) : Bool := decide (4 ≤ techniciansInProfession)

/-- Source: DL 564/1999 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The four-year term is extended on confirmation by
the head of service, unless a Não satisfaz mention (art. 29 n.º 4) grounds cessation, and provided no other technician
should exercise the functions under this article. -/
def art11Extended (confirmed naoSatisfazCessation otherTechnicianEntitled : Bool) : Bool :=
  confirmed && !naoSatisfazCessation && !otherTechnicianEntitled

/-- Source: DL 564/1999 [decreto] art. 11 n.º 3 (vigor 1900-01-01). End of the coordinator's term (four years, per
period). -/
def art11TermEnd (start : Date) (periods : Nat) : Date := addYears start (4 * periods)

/-- Tie-break factors of art. 11 n.º 5, in decreasing order. -/
structure CoordFactors where
  classif : Nat
  antCategoria : Nat
  antCarreira : Nat
  antServico : Nat
  deriving DecidableEq, Repr

/-- Lexicographic comparison on a list of keys (higher wins); `none` = still tied. -/
def lexPrefer : List (Nat × Nat) → Option Bool
  | [] => none
  | (x, y) :: r => if x > y then some true else if x < y then some false else lexPrefer r

/-- Swapping both sides of every key flips the outcome. -/
theorem lexPrefer_swap (l : List (Nat × Nat)) :
    lexPrefer (l.map fun p => (p.2, p.1)) = (lexPrefer l).map (!·) := by
  induction l with
  | nil => rfl
  | cons p r ih =>
    obtain ⟨x, y⟩ := p
    simp only [List.map, lexPrefer]
    by_cases h1 : y > x
    · have : ¬ x > y := by omega
      simp [h1, this]
    · by_cases h2 : y < x
      · simp [h1, h2]
      · have h3 : ¬ x < y := by omega
        have h4 : ¬ y < x := by omega
        simp only [gt_iff_lt, h3, h4, if_false]; exact ih

/-- Source: DL 564/1999 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Lexicographic preference: final classification in
the concurso for the category held, then seniority in the category, the career and the service. `some true` = `a`
preferred, `none` = still tied. -/
def art11Keys (a b : CoordFactors) : List (Nat × Nat) :=
  [(a.classif, b.classif), (a.antCategoria, b.antCategoria), (a.antCarreira, b.antCarreira),
   (a.antServico, b.antServico)]

def art11Prefers (a b : CoordFactors) : Option Bool := lexPrefer (art11Keys a b)

/-- The ordering is antisymmetric: swapping the candidates flips the outcome. -/
theorem art11_prefers_swap (a b : CoordFactors) :
    art11Prefers b a = (art11Prefers a b).map (!·) := by
  unfold art11Prefers
  rw [← lexPrefer_swap]
  rfl

/-- Source: DL 564/1999 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Coordinator pay: the escalão whose index is the
closest above the index of the category held (Anexo I is a parameter). -/
def art11PayIndex (scale : List Nat) (heldIndex : Nat) : Option (Nat × Nat) := firstAbove scale heldIndex

/-- Source: DL 564/1999 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Progression on that scale in three-year modules,
not reckoned before the entry into force of the decree: escalão steps gained. -/
def art11Steps (yearsSinceStartNotBeforeEntryIntoForce : Nat) : Nat := yearsSinceStartNotBeforeEntryIntoForce / 3

/-- Source: DL 564/1999 [decreto] art. 11 n.º 8 (vigor 1900-01-01). Time as coordinator counts for all purposes as time
in the origin category. -/
def art11CountedYears (yearsInCategory yearsAsCoordinator : Nat) : Nat := yearsInCategory + yearsAsCoordinator

/-- Source: DL 564/1999 [decreto] art. 11 n.º 9 (vigor 1900-01-01). Duties of the coordinator (human resources a)–s),
material resources n.º 10 a)–d)); kept as data, no decidable condition. -/
inductive CoordDuty | humanResources (alinea : Char) | materialResources (alinea : Char)
  deriving DecidableEq, Repr

/-! ## Arts. 15–17 — access and progression -/

/-- Selection method (art. 15). -/
inductive Method | avaliacaoCurricular | discussaoCurricular | curricularEMonografia
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Promotion target, method and source category: 2.ª →
1.ª classe and 1.ª → principal by avaliação curricular (n.os 1–2), principal → especialista by provas públicas de
discussão curricular (n.º 3), especialista → especialista de 1.ª by avaliação curricular and monografia (n.º 4). -/
def art15Next : Cat → Option (Cat × Method)
  | .seg => some (.prim, .avaliacaoCurricular)
  | .prim => some (.principal, .avaliacaoCurricular)
  | .principal => some (.esp, .discussaoCurricular)
  | .esp => some (.esp1, .curricularEMonografia)
  | .esp1 => none

/-- Source: DL 564/1999 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Admission to the access concurso: at least three
years in the category and a Satisfaz evaluation (same condition in n.os 1–4). -/
def art15MayApply (c : Cat) (yearsInCategory : Nat) (m : Mention) : Bool :=
  (art15Next c).isSome && decide (3 ≤ yearsInCategory) && m == .satisfaz

/-- Every step of the ladder raises the rank by exactly one. -/
theorem art15_next_rank (c d : Cat) (m : Method) (h : art15Next c = some (d, m)) : d.rank = c.rank + 1 := by
  cases c <;> simp [art15Next] at h <;> obtain ⟨rfl, _⟩ := h <;> rfl

/-- Minimum years from técnico de 2.ª classe to especialista de 1.ª classe: four steps of three years. -/
theorem art15_min_years_to_top : 4 * 3 = 12 ∧ (art15Next .esp1).isNone := ⟨rfl, rfl⟩

/-- Source: DL 564/1999 [decreto] art. 16 (vigor 1900-01-01). Escalão on promotion: escalão 1 if the current index is
below it (a)); otherwise the escalão of the closest higher index, or the following one if progression in the origin
category would give a higher index (b)). Returns (escalão, index). -/
def art16Escalao (newScale : List Nat) (currentIndex : Nat) (originProgressionIndex : Option Nat) :
    Option (Nat × Nat) :=
  match newScale with
  | [] => none
  | i1 :: _ =>
    if currentIndex < i1 then some (1, i1)
    else match firstAbove newScale currentIndex with
      | none => none
      | some (e, i) =>
        match originProgressionIndex with
        | some p => if i < p then (match indexAt newScale (e + 1) with
                                   | some j => some (e + 1, j)
                                   | none => some (e, i))
                    else some (e, i)
        | none => some (e, i)

/-- Example with a hypothetical scale: promotion from index 200 to a scale 180/195/210/230 goes to escalão 3 (210),
or escalão 4 (230) if progression in the origin category would have given 215. -/
example : art16Escalao [180, 195, 210, 230] 200 none = some (3, 210) := rfl
example : art16Escalao [180, 195, 210, 230] 200 (some 215) = some (4, 230) := rfl

/-- Source: DL 564/1999 [decreto] art. 17 (vigor 1900-01-01). Progression to the next escalão after a three-year module
in the category with a Satisfaz evaluation. -/
def art17Progresses (yearsInEscalao : Nat) (m : Mention) : Bool := decide (3 ≤ yearsInEscalao) && m == .satisfaz

/-! ## Arts. 21–24 — performance evaluation -/

/-- A potential evaluator. -/
structure Evaluator where
  sameProfessionInCareer : Bool
  rank : Nat
  coordOrChefia : Bool
  yearsContact : Nat
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 21 n.º 1 (vigor 1900-01-01). A career evaluator: same profession, in the
career, and (n.º 2) higher category, or coordination/chefia, or exceptionally the same category. -/
def art21EvaluatorOk (ev : Evaluator) (evaluatedRank : Nat) (exceptional : Bool) : Bool :=
  ev.sameProfessionInCareer &&
    (decide (evaluatedRank < ev.rank) || ev.coordOrChefia || (exceptional && decide (ev.rank = evaluatedRank)))

/-- Source: DL 564/1999 [decreto] art. 21 n.º 3 (vigor 1900-01-01). The técnico-director is not subject to evaluation. -/
def art21SubjectToEvaluation (isTecnicoDirector : Bool) : Bool := !isTecnicoDirector

/-- How the evaluation is made (art. 21 n.os 4–6). -/
inductive Panel
  /-- n.º 4 a): subcoordinator (1st) and coordinator (2nd). -/
  | subcoordCoord
  /-- n.º 4 b): coordinator (1st) and técnico-director (2nd). -/
  | coordDirector
  /-- n.º 5: single evaluator by reasoned order, when two evaluators under n.º 4 do not exist. -/
  | single
  /-- n.º 6: two evaluators from outside the career, hearing the conselho técnico. -/
  | outsideTwo
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Panel to use, in the order of n.os 4–6. -/
def art21Panel (subcoordExists coordExists directorExists oneCareerEvaluatorAvailable : Bool) : Panel :=
  if subcoordExists && coordExists then .subcoordCoord
  else if coordExists && directorExists then .coordDirector
  else if oneCareerEvaluatorAvailable then .single
  else .outsideTwo

/-- Source: DL 564/1999 [decreto] art. 21 n.º 7 (vigor 1900-01-01). In every case at least one evaluator has at least
one year of functional contact with the evaluated. -/
def art21ContactOk (evaluators : List Evaluator) : Bool := evaluators.any (fun e => decide (1 ≤ e.yearsContact))

/-- Source: DL 564/1999 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Homologation must take place by 30 June of each
year (n.º 1: by the head of the establishment). -/
def art22OnTime (homologation : Date) : Bool := decide (homologation ≤ ⟨homologation.y, 6, 30⟩)

/-- Source: DL 564/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Evaluation is mandatory every three years and may
be requested at any time (n.º 2). -/
def art23EvaluationDue (yearsSinceLast : Nat) (requested : Bool) : Bool := decide (3 ≤ yearsSinceLast) || requested

/-- Source: DL 564/1999 [decreto] art. 24 n.º 2 a) (vigor 1900-01-01). At least two periodic appraisal interviews in each
year of exercise. -/
def art24AppraisalInterviewsOk (interviewsThisYear : Nat) : Bool := decide (2 ≤ interviewsThisYear)

/-- Source: DL 564/1999 [decreto] art. 24 n.º 3 (vigor 1900-01-01). The list of evaluators is published internally in
January. -/
def art24ListOnTime (publication : Date) : Bool := publication.m == 1

/-- Source: DL 564/1999 [decreto] art. 24 n.º 7 (vigor 1900-01-01). The critical report is delivered by 15 February of
the year after the triennium. -/
def art24ReportOnTime (trienniumLastYear : Nat) (delivery : Date) : Bool :=
  decide (delivery ≤ ⟨trienniumLastYear + 1, 2, 15⟩)

/-- Source: DL 564/1999 [decreto] art. 24 n.º 8 (vigor 1900-01-01). Interviews for the mention take place by 31 May. -/
def art24InterviewOnTime (trienniumLastYear : Nat) (interview : Date) : Bool :=
  decide (interview ≤ ⟨trienniumLastYear + 1, 5, 31⟩)

/-- Source: DL 564/1999 [decreto] art. 24 n.º 11 (vigor 1900-01-01). The evaluated learns of the homologation within
five working days of the order. -/
def art24NoticeOk (workingDaysAfterOrder : Nat) : Bool := decide (workingDaysAfterOrder ≤ 5)

/-- Source: DL 564/1999 [decreto] art. 24 n.º 13 (vigor 1900-01-01). The first mention is given after three years of
professional exercise or three years after the last classification. -/
def art24FirstMentionDue (yearsSinceStartOrLastClassification : Nat) : Bool :=
  decide (3 ≤ yearsSinceStartOrLastClassification)

/-! ## Art. 27 — comissão técnica -/

/-- Source: DL 564/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Composition: two vogais, both técnicos de
diagnóstico e terapêutica, one for the administration and one for the evaluated; n.os 2–3: each with one alternate; the
technicians' representatives elected in December. -/
def art27Valid (adminVogais techVogais : Nat) (allTDT : Bool) (electionMonth : Nat) : Bool :=
  adminVogais == 2 && techVogais == 2 && allTDT && electionMonth == 12

/-- Source: DL 564/1999 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Mandate of three years from 1 January of the year
after the constitution; may be prolonged to finish pending processes. -/
def art27InOffice (constitutionYear : Nat) (d : Date) (pendingProcesses : Bool) : Bool :=
  decide (⟨constitutionYear + 1, 1, 1⟩ ≤ d) && (decide (d < (⟨constitutionYear + 4, 1, 1⟩ : Date)) || pendingProcesses)

/-- Source: DL 564/1999 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Reports and opinions due within 10 working days of
receipt of the complaint. -/
def art27ReportWd : Nat := 10

/-! ## Art. 28 — reclamation and appeal -/

/-- Source: DL 564/1999 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Working-day periods: reclamation 5 (n.º 1),
evaluators' decision 5 (n.º 2), request for the comissão técnica 5 (n.º 3), hierarchical appeal 10 (n.º 6). -/
structure Art28Periods where
  reclamation : Nat := 5
  decision : Nat := 5
  committeeRequest : Nat := 5
  appeal : Nat := 10

def art28 : Art28Periods := {}

/-- Source: DL 564/1999 [decreto] art. 28 n.º 5 (vigor 1900-01-01). Homologation only after the periods for
reclamation and for the request to the comissão técnica have run (wd since the notice of the mention, wd since the
evaluators' decision; a reclamation not lodged leaves no decision). -/
def art28MayHomologate (wdSinceMention : Nat) (reclaimed : Bool) (wdSinceDecision : Nat) : Bool :=
  decide (art28.reclamation < wdSinceMention) && (!reclaimed || decide (art28.committeeRequest < wdSinceDecision))

/-- Source: DL 564/1999 [decreto] art. 28 n.º 4 (vigor 1900-01-01). When the committee's opinion disagrees with the
mention, the head decides by reasoned order by 30 June; otherwise the evaluators' mention stands. -/
def art28FinalMention (evaluators : Mention) (committeeDisagrees : Bool) (headDecision : Mention) : Mention :=
  if committeeDisagrees then headDecision else evaluators

/-- Source: DL 564/1999 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Appeal to the minister within 10 working days of
knowledge of the homologation; decision due within 90 days of lodging. -/
def art28AppealOk (wdSinceKnowledge : Nat) : Bool := decide (wdSinceKnowledge ≤ art28.appeal)

def art28AppealDecisionDue (lodged : Date) : Date := lodged.addDays 90

/-- Longest chain from the mention to the committee's report (art. 28 n.os 1–3 + art. 27 n.º 5).
It assumes that the periods run one after the other, each used in full, so that the committee's 10
working days start only after the request of art. 28 n.º 3. -/
def art28ChainWd : Nat := art28.reclamation + art28.decision + art28.committeeRequest + art27ReportWd

/-- Number of weekdays (Mon–Fri) among `n` consecutive days starting on weekday `w` (0 = Monday). -/
def weekdaysFrom (w : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => weekdaysFrom w n + (if (w + n) % 7 < 5 then 1 else 0)

/-- Weekdays in June of year `y` (1–30 June); holidays only reduce the working days further. -/
def juneWeekdays (y : Nat) : Nat := weekdaysFrom (Date.weekday ⟨y, 6, 1⟩) 30

theorem weekday_lt (t : Date) : Date.weekday t < 7 := Nat.mod_lt _ (by decide)

/-- The full chain needs 25 working days and June never has more than 22 weekdays. After an
interview on 31 May, with every period used in full and in sequence, the committee's report comes
after 30 June (art. 28 n.º 4, art. 22 n.º 2). An earlier interview avoids it. So does the other
reading of art. 27 n.º 5, in which the 10 days run from the «recepção da reclamação do interessado»
and that is the one made to the evaluators. -/
theorem art28_full_chain_exceeds_june_weekdays (y : Nat) : juneWeekdays y < art28ChainWd := by
  have h := weekday_lt ⟨y, 6, 1⟩
  unfold juneWeekdays
  generalize Date.weekday ⟨y, 6, 1⟩ = w at h
  have : ∀ w < 7, weekdaysFrom w 30 ≤ 22 := by decide
  have := this w h
  simp [art28ChainWd, art28, art27ReportWd]
  omega

/-- Without the committee step, the 15 working days of n.os 1–3 always fit in June (at least 20 weekdays). -/
theorem art28_without_committee_fits_june (y : Nat) :
    art28.reclamation + art28.decision + art28.committeeRequest < juneWeekdays y := by
  have h := weekday_lt ⟨y, 6, 1⟩
  unfold juneWeekdays
  generalize Date.weekday ⟨y, 6, 1⟩ = w at h
  have : ∀ w < 7, 20 ≤ weekdaysFrom w 30 := by decide
  have := this w h
  simp [art28]
  omega

/-! ## Arts. 38–44 — concurso validity and jury -/

/-- Source: DL 564/1999 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The concurso is valid for one year from the
publication of the final classification list (n.º 3); a concurso opened only for existing vacancies lapses when they
are filled (n.º 4). -/
def art38Valid (listPublished d : Date) (onlyExistingVacancies vacanciesFilled : Bool) : Bool :=
  decide (listPublished ≤ d) && decide (d < addYears listPublished 1) && !(onlyExistingVacancies && vacanciesFilled)

/-- A jury member. -/
structure JuryMember where
  rank : Nat
  dirigente : Bool
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 40 n.º 1 (vigor 1900-01-01). President and two effective vogais, with as many
alternates as effective vogais (n.º 2); no member below the category of the concurso and the president above it, unless
holding a dirigente post (n.os 5–6). -/
def art40Valid (concursoRank : Nat) (president : JuryMember) (vogais alternates : List JuryMember) : Bool :=
  vogais.length == 2 && alternates.length == vogais.length &&
    (president.dirigente || decide (concursoRank < president.rank)) &&
    (vogais ++ alternates).all (fun m => m.dirigente || decide (concursoRank ≤ m.rank))

/-- Pools from which the jury may be drawn (art. 40 n.os 1, 8, 9). -/
inductive JuryPool | ownServiceSameProfession | otherServiceSameProfession | relatedCareers
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 40 n.º 8 (vigor 1900-01-01). Fallback order: own service, same profession
(n.º 1, n.º 7); otherwise a TDT of the profession from another service (n.º 8); and on proven impossibility, medical,
técnico superior de saúde or técnica superior careers in a related area (n.º 9). -/
def art40Pool (ownPossible otherPossible : Bool) : JuryPool :=
  if ownPossible then .ownServiceSameProfession
  else if otherPossible then .otherServiceSameProfession
  else .relatedCareers

/-- The president must outrank the concurso category; a vogal may hold the same category (unless dirigente). -/
theorem art40_president_stricter :
    art40Valid 3 ⟨3, false⟩ [⟨3, false⟩, ⟨3, false⟩] [⟨3, false⟩, ⟨3, false⟩] = false ∧
    art40Valid 3 ⟨4, false⟩ [⟨3, false⟩, ⟨3, false⟩] [⟨3, false⟩, ⟨3, false⟩] = true := by decide

/-- Source: DL 564/1999 [decreto] art. 42 n.º 3 (vigor 1900-01-01). The jury may require proof documents, fixing a
period of at most eight working days. -/
def art42PeriodOk (fixedWd : Nat) : Bool := decide (fixedWd ≤ 8)

/-- Source: DL 564/1999 [decreto] art. 43 n.º 1 (vigor 1900-01-01). The jury functions only with all members present;
deliberations by majority, in nominal vote. -/
def art43Deliberation (members present votesFor : Nat) : Bool :=
  decide (present = members) && decide (members < 2 * votesFor)

/-- With the three-member jury of art. 40 n.º 1, two votes carry and one does not. -/
theorem art43_two_of_three : art43Deliberation 3 3 2 = true ∧ art43Deliberation 3 3 1 = false ∧
    art43Deliberation 3 2 2 = false := by decide

/-- Source: DL 564/1999 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Certificates of minutes and documents issued
within two working days of the request. -/
def art44OnTime (wdSinceRequest : Nat) : Bool := decide (wdSinceRequest ≤ 2)

/-! ## Arts. 49–53, 59, 60 — procedure -/

/-- Source: DL 564/1999 [decreto] art. 49 n.º 7 (vigor 1900-01-01). Exclusion for missing proof of admission
requirements, except in limited concursos (n.º 5) or for own-service staff in mixed concursos (n.º 6), where the
personnel service supplies them. -/
def art49Excluded (docsPresented suppliedByService : Bool) : Bool := !docsPresented && !suppliedByService

/-- Source: DL 564/1999 [decreto] art. 49 n.º 4 (vigor 1900-01-01). The service must issue the documentation within the
application period when requested at least three working days in advance. -/
def art49ServiceMustIssue (wdBeforeDeadline : Nat) : Bool := decide (3 ≤ wdBeforeDeadline)

/-- Type of concurso. -/
inductive Concurso | externo | internoGeral | misto | limitado
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Maximum application period in working days:
20 (external), 15 (internal general and mixed), 10 (limited). -/
def art50MaxWd : Concurso → Nat
  | .externo => 20 | .internoGeral => 15 | .misto => 15 | .limitado => 10

/-- Source: DL 564/1999 [decreto] art. 50 n.º 2 (vigor 1900-01-01). The period runs from publication in the DR (or
posting, for limited concursos); for staff absent for justified reasons, from the registration of the letter plus three
days (n.º 3). Returns the number of days added before the count starts. -/
def art50StartDelay (absentStaff : Bool) : Nat := if absentStaff then 3 else 0

def art50PeriodOk (c : Concurso) (fixedWd : Nat) : Bool := decide (fixedWd ≤ art50MaxWd c)

/-- Source: DL 564/1999 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Admission requirements checked within 15 working
days of the end of the application period. -/
def art51OnTime (wd : Nat) : Bool := decide (wd ≤ 15)

/-- Notification modes (arts. 52, 60). -/
inductive Notice | registeredLetter | drAviso | personal | posting
  deriving DecidableEq, Repr

/-- Source: DL 564/1999 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Admissible notification modes of the intended
exclusion: registered letter if fewer than 100 to exclude, DR aviso if 100 or more, personally if all are in the service.
The participation period is 10 working days (n.º 1). -/
def art52Modes (toExclude : Nat) (allInService : Bool) : List Notice :=
  (if toExclude < 100 then [.registeredLetter] else [.drAviso]) ++ (if allInService then [.personal] else [])

def art52ParticipationWd : Nat := 10

/-- Alínea c) overlaps a)/b): with everyone in the service two modes are open. -/
theorem art52_modes_overlap (n : Nat) : (art52Modes n true).length = 2 := by
  unfold art52Modes; split <;> rfl

/-- Source: DL 564/1999 [decreto] art. 52 n.º 4 (vigor 1900-01-01). Documents that could have been lodged within the
application period are not admitted in the hearing. -/
def art52DocAdmitted (couldHaveBeenLodgedEarlier : Bool) : Bool := !couldHaveBeenLodgedEarlier

/-- Source: DL 564/1999 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Selection methods start within 20 working days of the
posting of the admitted list or of the exclusion notice of art. 52 n.º 5. -/
def art53OnTime (wd : Nat) : Bool := decide (wd ≤ 20)

/-- Source: DL 564/1999 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Scale 0–20 in hundredths; approved iff the final
classification is at least 9,50 (below 10 fails, with below 9,5 counting as below 10 by rounding). -/
def art59Approved (hundredths : Nat) : Bool := decide (950 ≤ hundredths)

theorem art59_threshold : art59Approved 950 = true ∧ art59Approved 949 = false := by decide

/-- Source: DL 564/1999 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Final classification: weighted (or simple, with
equal weights) mean of the classifications of all methods, in hundredths, rounded down. -/
def art59Final (scores : List (Nat × Nat)) : Nat :=
  let w := (scores.map Prod.snd).foldl (· + ·) 0
  if w = 0 then 0 else (scores.map (fun (s, k) => s * k)).foldl (· + ·) 0 / w

/-- Tie-break attributes (art. 59 n.os 3–5). -/
structure TieAttrs where
  habilitacao : Nat
  formacao : Nat
  antCategoria : Nat
  antCarreira : Nat
  antFuncaoPublica : Nat
  notaCurso : Nat
  spouseCriterion : Bool
  ownService : Bool
  deriving DecidableEq, Repr

def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Source: DL 564/1999 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Internal concursos: habilitação, formação
complementar, seniority (category, career, public service), course mark, spouse criterion; then (n.º 4, internal
general only) candidate of the service. -/
def art59PreferInternal (general : Bool) (a b : TieAttrs) : Option Bool :=
  lexPrefer ([(a.habilitacao, b.habilitacao), (a.formacao, b.formacao), (a.antCategoria, b.antCategoria),
    (a.antCarreira, b.antCarreira), (a.antFuncaoPublica, b.antFuncaoPublica), (a.notaCurso, b.notaCurso),
    (b2n a.spouseCriterion, b2n b.spouseCriterion)] ++
    (if general then [(b2n a.ownService, b2n b.ownService)] else []))

/-- Source: DL 564/1999 [decreto] art. 59 n.º 5 (vigor 1900-01-01). External concursos: habilitação, course mark,
formação complementar, spouse criterion; further criteria by the jury (n.º 6). -/
def art59PreferExternal (a b : TieAttrs) : Option Bool :=
  lexPrefer [(a.habilitacao, b.habilitacao), (a.notaCurso, b.notaCurso), (a.formacao, b.formacao),
    (b2n a.spouseCriterion, b2n b.spouseCriterion)]

/-- The two orders differ: same habilitação, `a` with better formação and `b` with better course mark — the internal
order prefers `a`, the external `b`. -/
theorem art59_orders_differ :
    let a : TieAttrs := ⟨5, 10, 0, 0, 0, 14, false, false⟩
    let b : TieAttrs := ⟨5, 8, 0, 0, 0, 16, false, false⟩
    art59PreferInternal true a b = some true ∧ art59PreferExternal a b = some false := by decide

/-- Source: DL 564/1999 [decreto] art. 60 n.º 1 (vigor 1900-01-01). Draft decision within 10 working days of the end of
the selection methods; candidates have 10 working days (counted under art. 66) to reply. -/
def art60DraftWd : Nat := 10
def art60ReplyWd : Nat := 10

/-- Source: DL 564/1999 [decreto] art. 60 n.º 3 (vigor 1900-01-01). Notification: registered letter if fewer than 100
candidates (n.º 3); DR aviso announcing the posted list if 100 or more (n.º 4); limited concursos: posting, no DR, plus
letters to justified absentees (n.º 5); mixed concursos by number and origin (n.º 6, here by number). -/
def art60Modes (c : Concurso) (candidates : Nat) (absentees : Bool) : List Notice :=
  if c == .limitado then .posting :: (if absentees then [.registeredLetter] else [])
  else if candidates < 100 then [.registeredLetter] else [.drAviso, .posting]

/-- Limited concursos never use the Diário da República. -/
theorem art60_limited_no_dr (n : Nat) (a : Bool) : Notice.drAviso ∉ art60Modes .limitado n a := by
  cases a <;> simp [art60Modes]

end Law.Acts.DL_564_1999.P013
