import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 232-A/2018 (secondary specialised artistic courses: Design de Comunicação, Design de Produto,
# Produção Artística, Comunicação Audiovisual), part 7

## Articles formalized
[decreto] 7 (management of the weekly load: 0-25 % redistribution inside the general component, existence of every
discipline, annual total = weekly total × teaching weeks, leftover fractions stay in the component),
14 (own formative path: one substitution, deadline at 10th-year enrolment or up to the 5th working day of the 2nd
period, complement-of-curriculum disciplines, requester), 15 (FCT: forms and 132 hours inside Projeto e
Tecnologias), 29 (provas de equivalência à frequência: internal and self-proposed candidates, phases, exclusion for
absences, improvement windows, best-grade rule, same code, foreign approvals, no prova in FCT), 34 (PAA: 45-minute
cap, no reappraisal), 35 (approval ≥ 10 with terminal-year CAF ≥ 8; transition with at most two disciplines below
10; progression rules a)-g); n.º 4, 6), 36 (special classification situations: fewer than eight weeks of classes,
mean of graded years, PEA formula CAF = (CF + PEA)/2, missing 3rd-period elements, single period, school-caused
gaps), 39 (class council: 48-hour reconvening, composition), 41 (review: 3 working days, liminary rejection,
5 working days to convene, 30 working days to notify, 5 working days for the hierarchical appeal on a form defect),
44 (enrolment: 8/9 grades, 12th-year triennial bar, three-enrolment cap, age-20 rule and exceptions, extra
disciplines after completion and when their grade counts).
Triaged: none.

## Modelling choices and readings
* Grades are `Nat` on the 0-20 scale. Weekly loads are minutes (`Nat`).
* 7 n.º 4: «gerir, num intervalo entre 0 e 25 %, o resultado da soma das cargas horárias» is read as: the sum of the
  general component is preserved and the time moved between its disciplines (sum of the decreases) is at most 25 %
  of that sum. n.º 6 (no discipline may disappear) is read as every new load > 0.
* Working-day periods (14 n.º 3, 41) use an input calendar `isWorkingDay`; the triggering day is
  excluded, and the period ends on its last working day. 41 n.º 7 counts «a partir do dia útil
  seguinte ao da data da receção», which the count from the receipt date reproduces.
* 29 n.º 5 lists self-proposed situations «designadamente», so the list is open: an extra `outraSituacao` input.
  29 n.º 5 d) «maiores de 18 anos» is read as age ≥ 18.
* 35 n.º 3: «não seja inferior a 10 valores a mais que duas disciplinas» = at most two counted disciplines below 10.
  Counted: disciplines below 10, those with exclusion for absences or annulled enrolment (c)), and for 11.º→12.º the
  carried-over non-progressed disciplines (d)); EMR attended with assiduity is not counted (e)).
* 36 n.º 4 / 14 c): «média aritmética simples, arredondada às unidades» is rounded half up. 36 n.º 11 gives no
  rounding: both half-up and floor readings are encoded and `caf_pea_leituras_diferem` shows they split pass/fail.
* 44 n.º 6: «completado 20 anos até à data de início do ano escolar» = birth date + 20 years ≤ start date
  (lexicographic date order; a 29 February birthday reaches the age on 1 March in a non-leap year).
* Judgement inputs (school possibilities, «fundamentado», doença prolongada «devidamente comprovado», vagas) are
  `Bool` parameters.

## Notes (not findings)
* 35 n.º 6 and 44 n.º 3 are word-for-word the same rule (improvement enrolment for retained students); encoded once
  (`melhoriaRetidoConta`).
* 14 n.º 7 sends to art. 43 n.º 6; the conditions read there (read in this session) coincide with 44 n.º 10, encoded
  once (`disciplinaPosConclusaoConta`). 14 n.º 6 (no extra public cost) and 44 n.º 9 (vacancy, at most two annual
  scientific disciplines) are read cumulatively.
* 36 n.º 8 (no 3rd-period elements) overlaps with n.º 9 (single period attended through illness) and with n.º 13
  (school-caused single period); the more specific n.º 9 / n.º 13 are applied first (`regime36`), and
  `n8_n9_sobrepoem` shows the overlap. If only the 1st period was attended, n.º 8's reference to the 2nd period is void.
* 36 n.º 11 with CF = 20 gives CAF 10 even with PEA = 0 (`pea_zero_aprova_com_cf20`): a policy choice, not an error.
* 7 n.º 5 refers to n.º 5 of art. 12 of DL 55/2018, not read here; that safeguard is a `Bool` input.
* 35 n.º 2 adds nothing for annual disciplines whose final grade is the CAF (`n2_redundante_anual`).

## Findings
* 36 n.os 2, 5 and 6 (depends on the reading). n.º 5: «o aluno pode repetir a frequência da
  disciplina ... ou, ainda, requerer prova de equivalência à frequência, nos casos em que a situação
  ocorra no ano terminal»; n.º 6, on the «casos referidos nos números anteriores»: «pode repetir a
  frequência ... exceto quando se tratar de ano terminal».
  - If n.º 6 also covers the cases of n.os 2 and 5 and no number prevails, n.º 5 and n.º 6 give
    opposite answers on repetition in some case, whether the terminal-year clause of n.º 5 qualifies
    only the prova or both options (`art36_n5_n6_diferem_nalgum_caso`); if it qualifies both,
    they disagree on every case (`art36_n5_n6_opostos_leitura_ambas`). n.º 2 (annual disciplines,
    whose only year is terminal) allows the repetition that n.º 6 excludes
    (`art36_n2_n6_diferem_no_ano_terminal`).
  - If n.º 6 is the special rule that gives n.os 2 and 5 their final shape, it has the last word on
    the terminal year and the defect disappears. No definition encodes that second reading.

## Left out
The anexo VI substitution table, anexo VII list of provas and components, anexo VIII PEA procedures (not in the
batch text); the regulamento de provas (29 n.º 17); the content of the PAA regulation (34 n.º 2 a)-d), f), g));
CPA quorum rules (39 n.º 3); disclosure duty (7 n.º 9).
-/

namespace Law.Acts.Portaria_232_A_2018.P007

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Calendar helpers -/

/-- Number of working days `d` with `a ≤ d < b`. -/
def wdBefore (isWorkingDay : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay (Date.ofDays (a.toDays + i)))).length

def sumN : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumN xs

/-! ## Art. 7 — weekly load management -/

/-- Time removed from disciplines when going from reference loads `r` to new loads `n` (sum of decreases). -/
def tempoMovido : List Nat → List Nat → Nat
  | r :: rs, n :: ns => (r - n) + tempoMovido rs ns
  | _, _ => 0

/-- Source: Portaria 232-A/2018 [decreto] art. 7 n.º 4 (vigor 1900-01-01). A redistribution of the general
component is valid iff the sum is kept and at most 25 % of it is moved between disciplines; n.º 6: no discipline
disappears (every new load > 0); n.º 5 safeguard of DL 55/2018 art. 12 n.º 5 as an input. -/
def redistribuicaoValida (ref novo : List Nat) (salvaguardaN5 : Bool) : Bool :=
  ref.length == novo.length && sumN novo == sumN ref
    && 4 * tempoMovido ref novo ≤ sumN ref
    && novo.all (fun x => decide (0 < x)) && salvaguardaN5

/-- Source: Portaria 232-A/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The weekly loads of the scientific and
technical-artistic components are not reference values: any change is invalid. -/
def componenteFixaRespeitada (ref novo : List Nat) : Bool := ref == novo

/-- Source: Portaria 232-A/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Annual time owed per component and school
year = weekly total of the component × teaching weeks of the school calendar. -/
def tempoAnual (cargasSemanais : List Nat) (semanasLetivas : Nat) : Nat := sumN cargasSemanais * semanasLetivas

/-- Source: Portaria 232-A/2018 [decreto] art. 7 n.º 8 (vigor 1900-01-01). When the school's time unit leaves a
fraction smaller than the unit, the leftover stays in that component: units allocated plus leftover. -/
def tempoSobrante (total unidade : Nat) : Nat := total % unidade

/-- n.º 7 + n.º 8: whole units plus the leftover give back the full annual time of the component. -/
theorem n8_sobrante_fecha_total (total u : Nat) : (total / u) * u + tempoSobrante total u = total := by
  unfold tempoSobrante; rw [Nat.mul_comm]; exact Nat.div_add_mod total u

/-- A valid redistribution leaves the annual time of the component (n.º 7) unchanged. -/
theorem redistribuicao_preserva_tempoAnual (ref novo : List Nat) (s : Bool) (w : Nat)
    (h : redistribuicaoValida ref novo s = true) : tempoAnual novo w = tempoAnual ref w := by
  unfold redistribuicaoValida at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  unfold tempoAnual; rw [h.1.1.1.2]

/-- n.º 6 bites inside the 25 % band: moving all 3 h of a discipline of a 12 h component (exactly 25 %) is invalid
only because the discipline would vanish; moving 2 h of it is valid. -/
theorem n6_impede_eliminar_disciplina :
    redistribuicaoValida [180, 270, 270] [0, 360, 360] true = false ∧
    redistribuicaoValida [180, 270, 270] [60, 330, 330] true = true := by decide

/-! ## Art. 14 — own formative path -/

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). At most one scientific-component
discipline may be substituted (by a professional-course or a scientific-humanistic specific discipline). -/
def substituicoesAdmitidas (n : Nat) : Bool := n ≤ 1

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The substitution is made at enrolment
for the 10th year or by the 5th working day of the 2nd period (fewer than 5 working days of the 2nd period before
the request date). -/
def substituicaoTempestiva (isWorkingDay : Date → Bool) (naInscricao10 : Bool) (inicio2P data : Date) : Bool :=
  naInscricao10 || decide (wdBefore isWorkingDay inicio2P data < 5)

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 4 a) (vigor 1900-01-01). A complement-of-curriculum grade
counts for the final course average only by the student's option and if the discipline is in the course matrix. -/
def complementoContaMedia (opcaoAluno integraMatriz : Bool) : Bool := opcaoAluno && integraMatriz

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 4 b) (vigor 1900-01-01). Complement-of-curriculum grades never
count for transition or course completion. -/
def complementoContaTransicao (_grade : Nat) : Bool := false

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 8 (vigor 1900-01-01). Who may request the own path: the
encarregado de educação, or the student when of age (18). -/
def requerenteValido (eEncarregado : Bool) (idadeAluno : Nat) (eAluno : Bool) : Bool :=
  eEncarregado || (eAluno && decide (18 ≤ idadeAluno))

/-- Source: Portaria 232-A/2018 [decreto] art. 14 n.º 6 (vigor 1900-01-01). After completing a course the student
may attend another course or disciplines, per the school's offer, if no extra public cost arises. -/
def frequenciaPosConclusao14 (naOferta semAcrescimoEncargos : Bool) : Bool := naOferta && semAcrescimoEncargos

/-! ## Art. 15 — FCT -/

inductive FormaFCT where
  | postoTrabalhoPontual | estagio | simulacao
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2018 [decreto] art. 15 n.º 4 (vigor 1900-01-01). The FCT sits inside the discipline
Projeto e Tecnologias with 132 hours. -/
def horasFCT : Nat := 132

/-- Source: Portaria 232-A/2018 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Workplace forms are preferred; n.º 3:
simulation is admissible, in conditions similar to real work. -/
def formaFCTAdmissivel : FormaFCT → (condicoesSimilares : Bool) → Bool
  | .simulacao, c => c
  | _, _ => true

/-! ## Art. 29 — provas de equivalência à frequência -/

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Internal students may sit a prova in any
discipline of their matrix if they attend or attended its terminal year; n.º 21: never in the FCT. -/
def provaInterna (frequentaAnoTerminal eFCT : Bool) : Bool := frequentaAnoTerminal && !eFCT

/-- Self-proposed situations of art. 29 n.º 5 a)-f). -/
structure Autoproposto where
  anulouAteFimPenultimaSemana3P : Bool   -- a)
  frequentouTerminalSemAprovacao : Bool  -- b)
  matriculadoAnoTerminalOutra : Bool     -- c) (never enrolled in it, but enrolled in the year where it is terminal)
  idade : Nat                            -- d)
  foraEscolaridadeObrigatoria : Bool     -- d)
  tem3Ciclo : Bool                       -- d)
  semMatriculaOuAnulouTudo : Bool        -- d)
  querMelhorar : Bool                    -- e)
  excluidoFaltasTerminal : Bool          -- f)
  outraSituacao : Bool                   -- «designadamente»: open list

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 5 (vigor 1900-01-01). Self-proposed candidates admitted in
situations a)-f) (open list); f) only in the 2nd phase of the same school year. -/
def autopropostoAdmitido (c : Autoproposto) (fase : Nat) : Bool :=
  c.anulouAteFimPenultimaSemana3P || c.frequentouTerminalSemAprovacao || c.matriculadoAnoTerminalOutra
    || (decide (18 ≤ c.idade) && c.foraEscolaridadeObrigatoria && c.tem3Ciclo && c.semMatriculaOuAnulouTudo)
    || c.querMelhorar || (c.excluidoFaltasTerminal && fase == 2) || c.outraSituacao

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 6 (vigor 1900-01-01). Candidates under n.º 5 d) may sit provas
of the 11th and 12th years. -/
def anoAdmitidoAlineaD (ano : Nat) : Bool := ano == 11 || ano == 12

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 9 (vigor 1900-01-01). A student excluded for absences may sit
the prova only in the same school year, 2nd phase. -/
def excluidoFaltasPodeFase (mesmoAnoLetivo : Bool) (fase : Nat) : Bool := mesmoAnoLetivo && fase == 2

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 12 (vigor 1900-01-01). Improvement provas for approved 11th/12th
terminal disciplines: in the year of completion only in the 2nd phase; in the following school year in both phases;
n.º 14 same prova code; n.º 15 not for approvals obtained in foreign systems. `anosApos` = 0 for the year of
completion. -/
def melhoriaAdmitida (anosApos fase : Nat) (mesmoCodigo aprovacaoEstrangeira : Bool) : Bool :=
  mesmoCodigo && !aprovacaoEstrangeira &&
    ((anosApos == 0 && fase == 2) || (anosApos == 1 && (fase == 1 || fase == 2)))

/-- Source: Portaria 232-A/2018 [decreto] art. 29 n.º 13 (vigor 1900-01-01). Only a higher new grade counts. -/
def notaAposMelhoria (anterior nova : Nat) : Nat := if anterior < nova then nova else anterior

/-- Improvement never lowers a grade, and the window closes two years after completion. -/
theorem melhoria_nunca_desce (a n : Nat) : a ≤ notaAposMelhoria a n := by
  unfold notaAposMelhoria; split <;> omega

theorem melhoria_janela_fecha (k f : Nat) (c e : Bool) (h : 2 ≤ k) : melhoriaAdmitida k f c e = false := by
  unfold melhoriaAdmitida
  have h0 : (k == 0) = false := by simp; omega
  have h1 : (k == 1) = false := by simp; omega
  simp [h0, h1]

/-- n.º 9 and n.º 5 f) agree: an excluded self-proposed candidate is admitted in the 2nd phase and not the 1st
(when no other situation applies). -/
theorem f_coerente_n9 :
    let c : Autoproposto := ⟨false, false, false, 17, false, false, false, false, true, false⟩
    autopropostoAdmitido c 2 = excluidoFaltasPodeFase true 2 ∧
    autopropostoAdmitido c 1 = excluidoFaltasPodeFase true 1 := by decide

/-! ## Art. 34 — PAA -/

/-- Source: Portaria 232-A/2018 [decreto] art. 34 n.º 2 e) (vigor 1900-01-01). The PAA may not exceed 45 minutes. -/
def duracaoPAAValida (minutos : Nat) : Bool := minutos ≤ 45

/-- Source: Portaria 232-A/2018 [decreto] art. 34 n.º 3 (vigor 1900-01-01). The PAA grade cannot be reappraised. -/
def reapreciacaoPAAAdmissivel : Bool := false

/-! ## Art. 35 — approval, transition, progression -/

/-- Source: Portaria 232-A/2018 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Approval in a discipline, the FCT or the
PAA needs a final grade ≥ 10; n.º 2: for disciplines, the terminal-year CAF must be ≥ 8. -/
def aprovado (notaFinal cafTerminal : Nat) : Bool := decide (10 ≤ notaFinal) && decide (8 ≤ cafTerminal)

/-- For an annual discipline (final grade = CAF) n.º 2 adds nothing. -/
theorem n2_redundante_anual (c : Nat) : aprovado c c = decide (10 ≤ c) := by
  unfold aprovado; by_cases h : 10 ≤ c <;> simp [h] <;> omega

/-- A discipline's result in the year. -/
structure Disciplina where
  caf : Nat
  excluidaOuAnulada : Bool
  eEMR : Bool
  emrAssidua : Bool
  trienal : Bool
  abaixo10No10 : Bool   -- CAF < 10 in the 10th year (for triennial disciplines in the 11th year)
  deriving Repr

/-- Whether a discipline counts as «inferior a 10» for transition (35 n.º 3, c) and e)). -/
def contaNegativa (d : Disciplina) : Bool :=
  if d.eEMR && d.emrAssidua then false else d.excluidaOuAnulada || decide (d.caf < 10)

def numNegativas (ds : List Disciplina) : Nat := (ds.filter contaNegativa).length

/-- Source: Portaria 232-A/2018 [decreto] art. 35 n.º 3 (vigor 1900-01-01). Transition iff at most two counted
disciplines are below 10; c) excluded/annulled count; d) for 11th→12th the non-progressed disciplines carried from the
10th→11th transition count too (`naoProgredidasAnteriores`, 0 otherwise); e) assiduous EMR is ignored. -/
def transita (ano : Nat) (ds : List Disciplina) (naoProgredidasAnteriores : Nat) : Bool :=
  decide (numNegativas ds + (if ano == 11 then naoProgredidasAnteriores else 0) ≤ 2)

/-- Source: Portaria 232-A/2018 [decreto] art. 35 n.º 3 a) (vigor 1900-01-01). Progression in a discipline: with
transition, CAF ≥ 10, or CAF ≥ 8 (a)) unless b) a triennial discipline below 10 in both 10th and 11th years;
n.º 4: without transition, only CAF ≥ 10. Excluded/annulled disciplines do not progress. -/
def progride (ano : Nat) (transitou : Bool) (d : Disciplina) : Bool :=
  if d.excluidaOuAnulada then false
  else if 10 ≤ d.caf then true
  else if transitou then
    decide (8 ≤ d.caf) && !(d.trienal && ano == 11 && d.abaixo10No10)
  else false

/-- Source: Portaria 232-A/2018 [decreto] art. 35 n.º 3 g) (vigor 1900-01-01). EMR excluded for absences: special
prova at the end of the year of exclusion (f)), approved with ≥ 10. -/
def aprovadoProvaEspecialEMR (nota : Nat) : Bool := decide (10 ≤ nota)

/-- Source: Portaria 232-A/2018 [decreto] art. 35 n.º 6 (vigor 1900-01-01). Also art. 44 n.º 3 (same text). An
improvement grade of a retained student counts only if higher than the one already obtained. -/
def melhoriaRetidoConta (anterior nova : Nat) : Bool := decide (anterior < nova)

def neg (c : Nat) : Disciplina := ⟨c, false, false, false, false, false⟩

/-- Two disciplines below 10 still transit, three do not; EMR attended with assiduity is ignored. -/
theorem transita_limite :
    transita 10 [neg 9, neg 8, neg 12] 0 = true ∧
    transita 10 [neg 9, neg 8, neg 7] 0 = false ∧
    transita 10 [neg 9, neg 8, ⟨3, false, true, true, false, false⟩] 0 = true := by decide

/-- d): a carried-over non-progressed discipline makes two new negatives block the 11th→12th transition. -/
theorem transita_11_conta_arrasto :
    transita 10 [neg 9, neg 8] 1 = true ∧ transita 11 [neg 9, neg 8] 1 = false := by decide

/-- Progression implies a grade of at least 8; without transition it implies at least 10. -/
theorem progride_min8 (a : Nat) (t : Bool) (d : Disciplina) (h : progride a t d = true) : 8 ≤ d.caf := by
  unfold progride at h
  split at h; · simp at h
  split at h; · omega
  split at h
  · simp only [Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1
  · simp at h

theorem progride_sem_transicao (a : Nat) (d : Disciplina) (h : progride a false d = true) : 10 ≤ d.caf := by
  unfold progride at h
  split at h; · simp at h
  split at h; · omega
  simp at h

/-! ## Art. 36 — special classification situations -/

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Fewer lessons than eight full weeks:
approved (or able to progress, n.º 3) without a grade. -/
def aprovadoSemClassificacao (aulasDadas aulasSemanais : Nat) : Bool := decide (aulasDadas < 8 * aulasSemanais)

/-- Mean rounded half up to units. -/
def mediaArredondada (gs : List Nat) : Nat :=
  if gs.length = 0 then 0 else (2 * sumN gs + gs.length) / (2 * gs.length)

inductive ResultadoFinal where
  | nota (n : Nat)
  | deveFazerPEF
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 4 (vigor 1900-01-01). Also 36 n.º 14 c). Final grade of a
multi-year discipline with ungraded years: the grade obtained or the rounded mean of graded years; below 10 the
student must sit a prova de equivalência à frequência. -/
def notaFinalSituacaoEspecial (notasAtribuidas : List Nat) : ResultadoFinal :=
  let m := mediaArredondada notasAtribuidas
  if m < 10 then .deveFazerPEF else .nota m

/-- Rounding half up turns 9 and 10 into 10, so no prova is needed. -/
theorem media_9_10_aprova : notaFinalSituacaoEspecial [9, 10] = .nota 10 := by decide

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 11 (vigor 1900-01-01). CAF = (CF + PEA)/2, rounded half up
(reading A). -/
def cafPEA (cf pea : Nat) : Nat := (cf + pea + 1) / 2

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 11 (vigor 1900-01-01). CAF = (CF + PEA)/2, truncated
(reading B). -/
def cafPEAtrunc (cf pea : Nat) : Nat := (cf + pea) / 2

/-- n.º 11 is silent on rounding: CF 10 and PEA 9 pass under half-up and fail under truncation. -/
theorem caf_pea_leituras_diferem : cafPEA 10 9 = 10 ∧ cafPEAtrunc 10 9 = 9 := by decide

/-- Exact pass condition under truncation: CF + PEA ≥ 20; a CF of 20 passes with PEA 0. -/
theorem pea_zero_aprova_com_cf20 : 10 ≤ cafPEAtrunc 20 0 := by decide

theorem cafPEAtrunc_aprova_iff (cf pea : Nat) : 10 ≤ cafPEAtrunc cf pea ↔ 20 ≤ cf + pea := by
  unfold cafPEAtrunc; omega

/-- Cause of a lack of evaluation elements. -/
inductive Causa where
  | escola | doencaOuImpedimento | ingressoTardioEstrangeiro | outra
  deriving DecidableEq, Repr

inductive Regime36 where
  | conselhoTurmaRef2P      -- n.º 8
  | pea                     -- n.º 9, 10, 11
  | opcaoAluno              -- n.º 13
  | geral
  deriving DecidableEq, Repr

/-- n.º 8 condition: no 3rd-period summative elements, through the school's sole fault or proved illness/impediment. -/
def condN8 (c : Causa) (sem3P : Bool) : Bool := sem3P && (c == .escola || c == .doencaOuImpedimento)
/-- n.º 9 / n.º 10 condition: a single period attended (illness/impediment) or graded (late foreign entry). -/
def condN9 (c : Causa) (umSoPeriodo : Bool) : Bool :=
  umSoPeriodo && (c == .doencaOuImpedimento || c == .ingressoTardioEstrangeiro)

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 8 (vigor 1900-01-01). With n.º 9, n.º 10 and n.º 13: which
special regime applies. Specific rules first: n.º 9/10 (PEA), n.º 13 (school-caused single period: student's
option), then n.º 8 (class council by reference to the 2nd period). -/
def regime36 (c : Causa) (umSoPeriodo sem3P : Bool) : Regime36 :=
  if condN9 c umSoPeriodo then .pea
  else if umSoPeriodo && c == .escola then .opcaoAluno
  else if condN8 c sem3P then .conselhoTurmaRef2P
  else .geral

/-- n.º 8 and n.º 9 overlap: illness after the 1st period leaves no 3rd-period elements and a single period. -/
theorem n8_n9_sobrepoem : condN8 .doencaOuImpedimento true = true ∧ condN9 .doencaOuImpedimento true = true := by
  decide

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 7 (vigor 1900-01-01). A grade obtained by repeating or by
prova (n.º 2, 5, 6) is taken only if it benefits the student. -/
def notaSeBeneficia (anterior : Option Nat) (nova : Nat) : Option Nat :=
  match anterior with
  | none => some nova
  | some a => some (if a < nova then nova else a)

/-! ### Finding (depends on the reading): repetition permission, 36 n.º 2 / n.º 5 vs n.º 6

The theorems compare the numbers as rules of equal rank. If n.º 6 is the special rule, it decides
the terminal year and there is no conflict. -/

/-- Readings of the terminal-year clause in 36 n.º 5. -/
inductive LeituraN5 where
  | soProva   -- «nos casos em que ... ano terminal» qualifies only the prova
  | ambas     -- it qualifies both options
  deriving DecidableEq, Repr

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 5 (vigor 1900-01-01). May the student repeat the discipline
to obtain a CAF (plurianual disciplines, n.º 3 cases)? -/
def n5PermiteRepetir : LeituraN5 → (anoTerminal : Bool) → Bool
  | .soProva, _ => true
  | .ambas, t => t

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 6 (vigor 1900-01-01). Repetition allowed «exceto quando se
tratar de ano terminal». -/
def n6PermiteRepetir (anoTerminal : Bool) : Bool := !anoTerminal

/-- Source: Portaria 232-A/2018 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Annual disciplines (n.º 1 case): the
student may repeat the discipline or request a prova. -/
def n2PermiteRepetir : Bool := true

theorem art36_n5_n6_diferem_nalgum_caso (l : LeituraN5) :
    ∃ t, n5PermiteRepetir l t ≠ n6PermiteRepetir t := by
  cases l
  · exact ⟨true, by decide⟩
  · exact ⟨true, by decide⟩

theorem art36_n5_n6_opostos_leitura_ambas (t : Bool) : n5PermiteRepetir .ambas t ≠ n6PermiteRepetir t := by
  cases t <;> decide

/-- An annual discipline's only year is its terminal year: n.º 2 permits and n.º 6, if it covers
that case and does not prevail, forbids. -/
theorem art36_n2_n6_diferem_no_ano_terminal :
    n2PermiteRepetir = true ∧ n6PermiteRepetir true = false := by decide

/-! ## Art. 39 — class council -/

/-- Source: Portaria 232-A/2018 [decreto] art. 39 n.º 4 (vigor 1900-01-01). A meeting not held (no quorum or no
evaluation elements) must be reconvened within 48 hours. -/
def novaReuniaoTempestiva (horasAposFalhada : Nat) : Bool := horasAposFalhada ≤ 48

/-- Source: Portaria 232-A/2018 [decreto] art. 39 n.º 7 (vigor 1900-01-01). With n.º 1: only the class's teachers
vote; other teachers, technicians or invited persons take part without vote. -/
def temVoto (professorDaTurma : Bool) : Bool := professorDaTurma

/-! ## Art. 41 — review of decisions -/

/-- Source: Portaria 232-A/2018 [decreto] art. 41 n.º 1 (vigor 1900-01-01). With n.º 2 and n.º 3: a review request
(3rd period only) by the encarregado or the adult student, filed within 3 working days of the posting of the pauta
and grounded; otherwise it is liminarily rejected. -/
def pedidoRevisaoAdmitido (isWorkingDay : Date → Bool) (terceiroPeriodo legitimidade fundamentado : Bool)
    (afixacao entrega : Date) : Bool :=
  terceiroPeriodo && legitimidade && fundamentado &&
    dentroDeDiasUteis (porData isWorkingDay) afixacao 3 entrega

/-- Source: Portaria 232-A/2018 [decreto] art. 41 n.º 4 (vigor 1900-01-01). The extraordinary council is convened
within 5 working days of acceptance. -/
def convocacaoTempestiva (isWorkingDay : Date → Bool) (aceitacao convocacao : Date) : Bool :=
  dentroDeDiasUteis (porData isWorkingDay) aceitacao 5 convocacao

/-- Source: Portaria 232-A/2018 [decreto] art. 41 n.º 6 (vigor 1900-01-01). If the council maintains its decision,
the file goes to the conselho pedagógico for an opinion before the final decision. -/
def exigeParecerPedagogico (conselhoMantem : Bool) : Bool := conselhoMantem

/-- Source: Portaria 232-A/2018 [decreto] art. 41 n.º 7 (vigor 1900-01-01). The decision is notified by registered
letter within 30 working days counted from the working day after receipt of the request. -/
def notificacaoTempestiva (isWorkingDay : Date → Bool) (rececao notificacao : Date) : Bool :=
  dentroDeDiasUteis (porData isWorkingDay) rececao 30 notificacao

/-- Source: Portaria 232-A/2018 [decreto] art. 41 n.º 8 (vigor 1900-01-01). Hierarchical appeal to the
Diretor-Geral dos Estabelecimentos Escolares within 5 working days of receipt of the answer, only on a form defect;
n.º 9: no further administrative challenge. -/
def recursoHierarquicoAdmitido (isWorkingDay : Date → Bool) (vicioForma : Bool) (rececaoResposta recurso : Date) :
    Bool :=
  vicioForma && dentroDeDiasUteis (porData isWorkingDay) rececaoResposta 5 recurso

/-- Each period of art. 41 ends on a Friday, and Saturday is late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 1, 9⟩, ⟨2026, 1, 10⟩].map (pedidoRevisaoAdmitido util true true true ⟨2026, 1, 6⟩) =
      [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (convocacaoTempestiva util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (notificacaoTempestiva util ⟨2026, 1, 9⟩) =
      [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (recursoHierarquicoAdmitido util true ⟨2026, 1, 9⟩) =
      [true, false] := by
  decide +kernel

/-- n.º 3: an unfounded request is rejected however timely. -/
theorem pedido_sem_fundamento_indeferido (w : Date → Bool) (t l : Bool) (a e : Date) :
    pedidoRevisaoAdmitido w t l false a e = false := by
  unfold pedidoRevisaoAdmitido; simp

/-! ## Art. 44 — enrolment -/

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 1 (vigor 1900-01-01). A student who transits with CAF 8 or 9
in one or two disciplines may enrol in all next-year disciplines, including those (subject to n.º 2). -/
def matriculaTodasPermitida (transitou : Bool) (cafs : List Nat) : Bool :=
  let baixas := (cafs.filter (fun c => c == 8 || c == 9)).length
  transitou && decide (1 ≤ baixas) && decide (baixas ≤ 2)

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 2 (vigor 1900-01-01). No 12th-year enrolment in a triennial
discipline with a grade below 10 in two consecutive curricular years. -/
def matricula12Vedada (trienal abaixo10No10 abaixo10No11 : Bool) : Bool := trienal && abaixo10No10 && abaixo10No11

/-- 35 n.º 3 b) and 44 n.º 2 agree: progressing in a triennial discipline at the end of the 11th year never
meets the 12th-year bar. -/
theorem progride_nao_vedado (t : Bool) (d : Disciplina) (h : progride 11 t d = true) :
    matricula12Vedada d.trienal d.abaixo10No10 (decide (d.caf < 10)) = false := by
  unfold progride at h; unfold matricula12Vedada
  split at h; · simp at h
  rename_i hx
  split at h
  · rename_i h10; have : decide (d.caf < 10) = false := by simp; omega
    simp [this]
  · split at h
    · cases ht : d.trienal <;> cases hb : d.abaixo10No10 <;> simp_all
    · simp at h

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 4 (vigor 1900-01-01). A student who transits without
progressing/approval in one or two disciplines may renew enrolment in them, per school availability. -/
def renovacaoPermitida (transitou : Bool) (nDisciplinas : Nat) (disponibilidade : Bool) : Bool :=
  transitou && decide (1 ≤ nDisciplinas) && decide (nDisciplinas ≤ 2) && disponibilidade

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 5 (vigor 1900-01-01). At most three enrolments in the same
school year of the same course; another secondary course is not limited. -/
def podeMatricularMesmoAno (matriculasAnteriores : Nat) (outroCurso : Bool) : Bool :=
  outroCurso || decide (matriculasAnteriores < 3)

/-- Completed `k` years by date `d`. -/
def completouIdade (nascimento d : Date) (k : Nat) : Bool := decide ({ nascimento with y := nascimento.y + k } ≤ d)

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 6 (vigor 1900-01-01). Students aged 20 by the start of the
school year may enrol only in adult offers; n.º 7 exceptions: transited and did not interrupt in the last school
year, or enrol the year right after the 12th in one or two disciplines to complete secondary education. -/
def soOfertaAdultos (nascimento inicioAno : Date) (transitouSemInterromper : Bool)
    (anoSeguinte12 : Bool) (nDisciplinasConclusao : Nat) : Bool :=
  completouIdade nascimento inicioAno 20 && !transitouSemInterromper &&
    !(anoSeguinte12 && decide (1 ≤ nDisciplinasConclusao) && decide (nDisciplinasConclusao ≤ 2))

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 8 (vigor 1900-01-01). Students who did not complete secondary
education for lack of approval in one or two 11th-year disciplines and/or an incomplete 12th year may enrol in
12th-year disciplines for improvement, per school possibilities. -/
def melhoria12Permitida (falta11 : Nat) (falta12 possibilidades : Bool) : Bool :=
  ((decide (1 ≤ falta11) && decide (falta11 ≤ 2)) || falta12) && possibilidades

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 9 (vigor 1900-01-01). After completing a course: other
courses or disciplines if there is a vacancy, and at most two annual scientific-component disciplines. -/
def frequenciaPosConclusao (vaga : Bool) (anuaisCientificas : Nat) : Bool := vaga && decide (anuaisCientificas ≤ 2)

/-- Source: Portaria 232-A/2018 [decreto] art. 44 n.º 10 (vigor 1900-01-01). Also art. 43 n.º 6 (cited by art. 14
n.º 7). The grade of such a discipline counts for the final course grade by option, if attendance began the school
year after completion, the discipline is in the completed course's plan and is completed within its study cycle. -/
def disciplinaPosConclusaoConta (opcao iniciouAnoSeguinte integraPlano concluidaNoCiclo : Bool) : Bool :=
  opcao && iniciouAnoSeguinte && integraPlano && concluidaNoCiclo

/-- 35 n.º 3 a) and 44 n.º 1 agree: transiting with a non-triennial 9 progresses in it, and full enrolment is
allowed. -/
theorem nove_progride_e_matricula :
    progride 10 true (neg 9) = true ∧ matriculaTodasPermitida true [9, 12, 14] = true := by decide

/-- A student turning 20 on the first day of the year is covered by n.º 6 unless an exception applies. -/
theorem vinte_no_inicio :
    soOfertaAdultos ⟨2005, 9, 15⟩ ⟨2025, 9, 15⟩ false false 0 = true ∧
    soOfertaAdultos ⟨2005, 9, 16⟩ ⟨2025, 9, 15⟩ false false 0 = false ∧
    soOfertaAdultos ⟨2005, 9, 15⟩ ⟨2025, 9, 15⟩ false true 2 = false := by decide

end Law.Acts.Portaria_232_A_2018.P007
