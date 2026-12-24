import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 229-A/2018 (secondary artistic courses: Dança, Música, Canto, Canto Gregoriano), batch 007

## Articles formalized
art. 7 (weekly load: reference value in the general component, 0 % to 25 % redistribution, fixed loads in the
scientific / technical-artistic components and FCT, no discipline suppressed, annual time = weekly load × school
weeks, leftover fractions reused in the component), 14 (own training path: substitution of one scientific
discipline, deadline at 10.º-ano enrolment or 5.º working day of the 2.º período; complement disciplines count for the
final average only by option and if in the matrix, never for transition; further courses after completion without
extra public cost; request by the parent or the adult student), 30 (provas globais: weight ≤ 50 %, information posted
by the end of December), 31 (provas de equivalência à frequência: self-proposed candidates, exclusion by absences only
in the 2.ª fase of the same year, improvement phases, only a higher grade counts, same code, no improvement of
foreign approvals, no PEF in FCT), 35 (PAA: at most 45 minutes, no reappraisal), 36 (approval ≥ 10, terminal CF ≥ 8
in the general component, transition with at most two negative general disciplines, progression with 8 or 9, no
progression after two consecutive years below 10, EMR rules, improvement by the higher grade), 37 (special
classification: fewer classes than 8 full weeks, rounded mean of the graded years and PEF if below 10, PEA and
CAF = (CF + PEA)/2, option of n.º 13, beneficial-only rule of n.º 7), 40 (class council: teachers vote, new meeting
within 48 hours, consensus), 42 (review requests: 3 working days, liminar rejection, 5-day meeting, 30-day reply,
5-day appeal only for vício de forma, no further administrative challenge), 46 (eliminatory access test, criteria
posted ≥ 30 days before, 9.º-ano global tests as alternative), 48 (admission to Música / Canto / Canto Gregoriano:
entry routes, age ≤ 18 / ≤ 23 on 31 August, lag ≤ 2 years, n.º 4 exception without public funding), 50 (enrolment
restrictions and the bars on renewal with the force-majeure waiver), 53 (class formation: mixed plans, Formação
Musical split above 15 students, Canto/Instrumento individually or in pairs, minimum students per discipline,
exceptional authorisation).

Triaged: none.

## Modelling choices and readings
* Grades are `Nat` on the 0..20 scale. Percent weights are whole percent.
* Working days are counted with an input calendar `isWorkingDay` (holidays are outside the DB text): the starting day
  is excluded and the period ends on its last working day, so "a contar do dia
  útil seguinte" is built in.
* 7 n.º 4: a redistribution is valid when it keeps the disciplines and the total, the minutes moved (sum of the
  increases) are at most 25 % of the component total, and (n.º 6) every discipline keeps a positive load. N.º 3:
  scientific, technical-artistic and FCT loads must equal the matrix.
* 14 n.º 3: "até ao 5.º dia útil do 2.º período" counts the first day of the 2.º período as day 1 if it is a working
  day. "Maior de idade" (n.º 8, 42 n.º 1) is a `Bool` input.
* 30 n.º 1: the classification is kept exact as `100 × CF` (no rounding is stated here).
* 31 n.º 5 lists the self-proposed situations "designadamente", i.e. non-exhaustively: the listed cases are
  sufficient and other admitted situations are an input; the n.º 9 restriction (excluded by absences → 2.ª fase of the
  same year only) is applied on top.
* 31 n.º 5 d) "maiores de 18 anos" is a `Bool` input (whether 18 itself qualifies is not decided here).
* 36 n.º 5-7: a general discipline counts as negative if graded < 10, excluded by absences, annulled, or (11.º→12.º)
  not progressed from the 10.º→11.º transition; EMR attended with assiduity (n.º 11) and complement disciplines
  (art. 14 n.º 4 b)) never count.
* 37 n.º 4 / 14 c): "média aritmética simples, arredondada às unidades" is rounded half up; n.º 11 CAF states no
  rounding and is kept as `2 × CAF`.
* 48 n.º 2 b) / 3 b): "31 de agosto do ano letivo anterior àquele em que se matriculam" is read as 31 August of the
  calendar year in which the enrolment school year starts (the end of the previous school year). Age in whole years.
* 50 n.º 4 c) "por um período de cinco anos letivos" bars renewal once five school years have been attended.
* Judgement calls (pedagogical adequacy, force majeure, "possibilidades da escola", director decisions,
  authorisations) are `Bool` inputs.

## Findings
* Art. 37 n.os 2, 5 and 6 (depends on the reading): n.º 2 lets the student of an annual discipline
  with too few classes «repetir a frequência da disciplina» and n.º 5 lets a plurianual student do
  so in any year; n.º 6, on the «casos referidos nos números anteriores», allows it «exceto quando
  se tratar de ano terminal da mesma». The year of an annual discipline is its terminal year (n.º 1
  gives "aprovado", the terminal outcome of n.º 3).
  - If n.º 6 also covers the cases of n.os 2 and 5, its "exceto" prohibits, and no number prevails,
    then in the terminal year n.os 2 and 5 grant the repetition and n.º 6 denies it
    (`n37_repeticao_difere_iff_ano_terminal`, `n37_repeticao_difere_na_anual`).
  - If n.º 6 is the special rule that limits n.os 2 and 5, the repetition is denied in the terminal
    year; if it only governs the «classificação anual de frequência» of the other years and takes
    nothing from n.os 2 and 5, it is granted. Either way there is one answer and the defect
    disappears. No definition encodes these readings.

## Notes (not findings)
* 7 n.º 4 says "num intervalo entre 0 e 25 %"; the binding effect of n.º 6 inside that interval is shown by
  `n7_n6_vinculante` (moving 25 % can wipe out a small discipline).
* 36 n.º 8 ("não sejam inferiores a 8" with < 10) and 50 n.º 1 ("igual a 9 ou 8 valores") describe the same grades on
  the integer scale (`n36_n8_art50_n1`); 36 n.º 9 and 50 n.º 2 state the same bar.
* 30 n.º 1 with 36 n.º 1: under the 50 % ceiling an internal grade of 20 alone already gives CF ≥ 10, and the global
  test alone can lift a student with internal grade 0 at most to 10 (`n30_interna20_basta`, `n30_prova_sozinha`).
* 48 n.º 4 also cites "n.º 8 do artigo seguinte" (art. 49, outside the batch, not modelled).
* 37 n.º 8 (no 3.º-period elements: use the 2.º period) and n.º 9 (single period attended: PEA) can both describe a
  student who only attended the 1.º period; we model n.º 9 as the specific rule.
* 14 n.º 7 refers to art. 44 n.º 8 for the average; that computation is outside the batch.

## Left out
Annex tables (curricular matrices, annex vii substitution table, annex viii list, annex ix PEA procedure), the
content of the PAA regulation and the exams regulation, CPA quorum rules, Estatuto do Aluno art. 21.
-/

namespace Law.Acts.Portaria_229_A_2018.P007

open Law
open Law.Prazos (dentroDeDiasUteis dentroDeUteis porData)

/-! ## Helpers -/

/-- Age in whole years at date `d` of someone born on `nasc`. -/
def idadeEm (nasc d : Date) : Nat :=
  d.y - nasc.y - (if d.m < nasc.m || (d.m == nasc.m && d.d < nasc.d) then 1 else 0)

/-- Training components of the secondary artistic courses. -/
inductive Componente where
  | geral | cientifica | tecnicaArtistica | fct
  deriving DecidableEq, Repr

/-! ## Art. 7 — management of the weekly load -/

/-- Minutes moved by a redistribution: the sum of the increases over the base load. -/
def ganhos : List Nat → List Nat → Nat
  | b :: bs, n :: ns => (n - b) + ganhos bs ns
  | _, _ => 0

/-- Source: Portaria 229-A/2018 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Redistribution in the general component: same disciplines and same total, at most 25 % of the component total moved; n.º 6 no discipline suppressed. -/
def redistribuicaoValida (base novo : List Nat) : Bool :=
  base.length == novo.length && novo.sum == base.sum &&
  decide (ganhos base novo * 100 ≤ 25 * base.sum) && novo.all (· > 0)

/-- Source: Portaria 229-A/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Only the general component is a reference value; scientific, technical-artistic and FCT loads must equal the matrix (n.º 2-4). -/
def cargaConforme (c : Componente) (base novo : List Nat) : Bool :=
  if c = .geral then redistribuicaoValida base novo else novo == base

/-- Source: Portaria 229-A/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Annual time per component = total weekly load of the component × number of school weeks. -/
def tempoAnual (cargaSemanal semanasLetivas : Nat) : Nat := cargaSemanal * semanasLetivas

/-- Source: Portaria 229-A/2018 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Time left over when the annual time is organised in units of `u` minutes (n.º 1): it is used in the same component. -/
def sobra (tempo u : Nat) : Nat := tempo % u

/-- Source: Portaria 229-A/2018 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Compliance: scheduled units plus the leftover used in the component cover the annual time. -/
def cumpreTempoAnual (cargaSemanal semanas u unidades sobraUsada : Nat) : Bool :=
  decide (tempoAnual cargaSemanal semanas ≤ unidades * u + sobraUsada)

/-- Scientific / technical-artistic / FCT loads cannot be changed at all. -/
theorem n7_n3_rigido (c : Componente) (hc : c ≠ .geral) (base novo : List Nat) :
    cargaConforme c base novo = true ↔ novo = base := by
  simp [cargaConforme, hc]

/-- Moving exactly 25 % of a 200-minute component can wipe out a 50-minute discipline: n.º 6 binds. -/
theorem n7_n6_vinculante :
    ganhos [100, 50, 50] [150, 0, 50] * 100 ≤ 25 * [100, 50, 50].sum ∧
    [150, 0, 50].sum = [100, 50, 50].sum ∧
    redistribuicaoValida [100, 50, 50] [150, 0, 50] = false := by decide

/-- Whole units plus the n.º 8 leftover always meet the n.º 7 annual time exactly. -/
theorem n7_unidades_mais_sobra (w s u : Nat) :
    cumpreTempoAnual w s u (tempoAnual w s / u) (sobra (tempoAnual w s) u) = true := by
  simp only [cumpreTempoAnual, sobra, decide_eq_true_eq]
  have := Nat.div_add_mod (tempoAnual w s) u
  rw [Nat.mul_comm] at this
  omega

/-! ## Art. 14 — own training path and complement disciplines -/

/-- Replacement discipline kinds of art. 14 n.º 2. -/
inductive Substituto where
  | profissional            -- a) corresponding discipline of the professional courses
  | cientificoHumanistico   -- b) specific-training discipline of the científico-humanísticos courses
  deriving DecidableEq, Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Timeliness: at enrolment in the 10.º ano, or up to the 5.º working day of the 2.º período (the first day counts if it is a working day). -/
def substituicaoAtempada (isWD : Date → Bool) (naInscricao10 : Bool) (inicio2Periodo pedido : Date) : Bool :=
  naInscricao10 ||
  dentroDeUteis (porData isWD) (inicio2Periodo.toDays - 1) 5 pedido.toDays

/-- A second term that starts on Monday, 5 January 2026: the fifth working day is Friday the 9th,
and Saturday is late. -/
example : [9, 10].map (fun d => substituicaoAtempada (fun t => decide (t.weekday < 5)) false
    ⟨2026, 1, 5⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: Portaria 229-A/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Substitution: at most one discipline, from the scientific component, by a discipline of kind a) or b); n.º 3 deadline; n.º 8 request by the parent or by the adult student. -/
def substituicaoValida (isWD : Date → Bool) (nSubstituidas : Nat) (origem : Componente) (_s : Substituto)
    (naInscricao10 : Bool) (inicio2Periodo pedido : Date)
    (requeridoPeloEE requeridoPeloAluno alunoMaior : Bool) : Bool :=
  decide (nSubstituidas ≤ 1) && origem == .cientifica &&
  substituicaoAtempada isWD naInscricao10 inicio2Periodo pedido &&
  (requeridoPeloEE || (requeridoPeloAluno && alunoMaior))

/-- Source: Portaria 229-A/2018 [decreto] art. 14 n.º 4 a) (vigor 1900-01-01). A complement-discipline grade counts for the final average only by the student's option and if it belongs to the course matrix (n.º 7: post-completion disciplines count by option). -/
def complementoContaMedia (opcaoAluno integraMatriz : Bool) : Bool := opcaoAluno && integraMatriz

/-- Source: Portaria 229-A/2018 [decreto] art. 14 n.º 6 (vigor 1900-01-01). After completing a course the student may attend other courses or disciplines, if offered and without extra public cost. -/
def frequenciaAposConclusao (concluiu oferta acrescimoEncargos : Bool) : Bool :=
  concluiu && oferta && !acrescimoEncargos

/-- Source: Portaria 229-A/2018 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Attendance at another school is possible when the school does not offer the discipline and conditions (e.g. a protocol) are in place. -/
def frequenciaOutraEscola (escolaOferece condicoesEstabelecidas : Bool) : Bool :=
  !escolaOferece && condicoesEstabelecidas

/-! ## Art. 30 — provas globais -/

/-- Source: Portaria 229-A/2018 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Only terminal scientific / technical-artistic disciplines may have a global test, weighted at most 50 %. -/
def provaGlobalValida (c : Componente) (terminal : Bool) (pesoPct : Nat) : Bool :=
  (c == .cientifica || c == .tecnicaArtistica) && terminal && decide (pesoPct ≤ 50)

/-- Source: Portaria 229-A/2018 [decreto] art. 30 n.º 1 (vigor 1900-01-01). 100 × CF with the global test weighted `pesoPct` %, exact. -/
def cfVezes100 (pesoPct interna prova : Nat) : Nat := (100 - pesoPct) * interna + pesoPct * prova

/-- Source: Portaria 229-A/2018 [decreto] art. 30 n.º 4 (vigor 1900-01-01). The approved information is posted by the end of December of the school year starting in `anoInicio`. -/
def informacaoAtempada (anoInicio : Nat) (afixacao : Date) : Bool :=
  decide (afixacao ≤ ⟨anoInicio, 12, 31⟩)

/-- With the 50 % ceiling, a 20 internal grade alone gives CF ≥ 10 whatever the test. -/
theorem n30_interna20_basta (w p : Nat) (hw : w ≤ 50) : 1000 ≤ cfVezes100 w 20 p := by
  unfold cfVezes100
  have : 0 ≤ w * p := Nat.zero_le _
  omega

/-- The test alone (internal 0) gives CF at most 10, reached only with weight 50 % and test 20. -/
theorem n30_prova_sozinha (w p : Nat) (hw : w ≤ 50) (hp : p ≤ 20) : cfVezes100 w 0 p ≤ 1000 := by
  unfold cfVezes100
  have : w * p ≤ 50 * 20 := Nat.mul_le_mul hw hp
  omega

/-! ## Art. 31 — provas de equivalência à frequência -/

inductive Fase where
  | primeira | segunda
  deriving DecidableEq, Repr

/-- Situation of a self-proposed candidate (art. 31 n.º 5). -/
structure Autoproposto where
  anulouAtePenultimaSemana : Bool     -- a)
  terminalSemAprovacao : Bool         -- b)
  matriculadoAnoTerminal : Bool       -- c)
  maior18ForaEscolaridade3Ciclo : Bool  -- d) incl. not enrolled / annulled all
  pretendeMelhoria : Bool             -- e)
  excluidoFaltas : Bool               -- f) / n.º 9
  mesmoAnoEscolar : Bool              -- f) / n.º 9: the exam is in the same school year as the exclusion
  outraSituacaoAdmitida : Bool        -- "designadamente": unlisted situations
  deriving Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 31 n.º 9 (vigor 2018-08-15). Students excluded by absences may sit the PEF only in the same school year, 2.ª fase. -/
def restricaoExcluido (excluido mesmoAno : Bool) (f : Fase) : Bool :=
  !excluido || (mesmoAno && f == .segunda)

/-- Source: Portaria 229-A/2018 [decreto] art. 31 n.º 5 (vigor 2018-08-15). Self-proposed admission: a listed (non-exhaustive) situation or another admitted one, subject to n.º 9. -/
def autopropostoAdmitido (c : Autoproposto) (f : Fase) : Bool :=
  (c.anulouAtePenultimaSemana || c.terminalSemAprovacao || c.matriculadoAnoTerminal ||
    c.maior18ForaEscolaridade3Ciclo || c.pretendeMelhoria || c.excluidoFaltas ||
    c.outraSituacaoAdmitida) &&
  restricaoExcluido c.excluidoFaltas c.mesmoAnoEscolar f

/-- Source: Portaria 229-A/2018 [decreto] art. 31 n.º 2 (vigor 2018-08-15). Students of the artistic courses may sit a PEF in any matrix discipline whose terminal year they attend or attended; n.º 21 none in FCT. -/
def alunoCursoAdmitido (c : Componente) (frequentaOuFrequentouTerminal : Bool) : Bool :=
  c != .fct && frequentaOuFrequentouTerminal

/-- Source: Portaria 229-A/2018 [decreto] art. 31 n.º 12 (vigor 2018-08-15). Improvement PEF: approved in a terminal 11.º/12.º discipline; in the completion year 2.ª fase, in the following year both phases; n.º 14 same code; n.º 15 not for foreign approvals. -/
def melhoriaPermitida (aprovadoTerminal11ou12 mesmoCodigo aprovacaoEstrangeira : Bool)
    (anosAposConclusao : Nat) (f : Fase) : Bool :=
  aprovadoTerminal11ou12 && mesmoCodigo && !aprovacaoEstrangeira &&
  (match anosAposConclusao, f with
   | 0, .segunda => true
   | 1, _ => true
   | _, _ => false)

/-- Source: Portaria 229-A/2018 [decreto] art. 31 n.º 13 (vigor 2018-08-15). After an improvement PEF only a higher grade replaces the earlier one. -/
def notaAposMelhoria (anterior nova : Nat) : Nat := max anterior nova

/-- A student excluded by absences can never sit the 1.ª fase, whatever else applies. -/
theorem n31_excluido_nunca_1fase (c : Autoproposto) (h : c.excluidoFaltas = true) :
    autopropostoAdmitido c .primeira = false := by
  simp [autopropostoAdmitido, restricaoExcluido, h]

/-- Improvement never lowers a grade (n.º 13). -/
theorem n31_melhoria_nao_baixa (a n : Nat) : a ≤ notaAposMelhoria a n := Nat.le_max_left a n

/-- Improvement is closed from the second year after completion on. -/
theorem n31_melhoria_janela (a b c : Bool) (k : Nat) (f : Fase) (hk : 2 ≤ k) :
    melhoriaPermitida a b c k f = false := by
  unfold melhoriaPermitida
  match k, f, hk with
  | _ + 2, .primeira, _ => simp
  | _ + 2, .segunda, _ => simp

/-! ## Art. 35 — prova de aptidão artística -/

/-- Source: Portaria 229-A/2018 [decreto] art. 35 n.º 2 e) (vigor 1900-01-01). The PAA lasts at most 45 minutes. -/
def duracaoPAAValida (minutos : Nat) : Bool := decide (minutos ≤ 45)

/-- Source: Portaria 229-A/2018 [decreto] art. 35 n.º 3 (vigor 1900-01-01). The PAA classification admits no reappraisal request. -/
def reapreciacaoPAAAdmissivel : Bool := false

/-! ## Art. 36 — transition and approval -/

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Approval in a discipline, the FCT or the PAA: final grade ≥ 10. -/
def aprovado (notaFinal : Nat) : Bool := decide (10 ≤ notaFinal)

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 4 (vigor 1900-01-01). General-component approval also needs a terminal-year CF ≥ 8. -/
def aprovadoGeral (notaFinal cfTerminal : Nat) : Bool := aprovado notaFinal && decide (8 ≤ cfTerminal)

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Scientific / technical-artistic discipline: < 10 blocks progression in that discipline only (n.º 2: independent of the general component). -/
def progrideCT (nota : Nat) : Bool := decide (10 ≤ nota)

/-- Result of a general-component discipline in the year. -/
structure ResGeral where
  nota : Nat
  excluidoFaltas : Bool := false
  anulou : Bool := false
  emr : Bool := false                    -- Educação Moral e Religiosa
  assiduo : Bool := true
  complemento : Bool := false            -- art. 14 n.º 4 complement discipline
  naoProgrediu10para11 : Bool := false   -- n.º 7
  abaixo10AnoAnterior : Bool := false    -- n.º 9 (previous curricular year also < 10)
  deriving Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 6 (vigor 1900-01-01). Negative general discipline for transition: < 10, excluded, annulled, or (n.º 7, 11.º→12.º) not progressed in 10.º→11.º; n.º 11 EMR with assiduity and art. 14 n.º 4 b) complement disciplines never count. -/
def contaNegativa (para12 : Bool) (r : ResGeral) : Bool :=
  !r.complemento && !(r.emr && r.assiduo) &&
  (decide (r.nota < 10) || r.excluidoFaltas || r.anulou || (para12 && r.naoProgrediu10para11))

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Transition in the general component: at most two negative disciplines. -/
def transita (para12 : Bool) (rs : List ResGeral) : Bool :=
  decide ((rs.filter (contaNegativa para12)).length ≤ 2)

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 8 (vigor 1900-01-01). Progression in a general discipline: ≥ 10; or transition with 8 or 9 unless (n.º 9) below 10 two consecutive years; n.º 10 no progression below 10 without transition. -/
def progrideGeral (transitou : Bool) (r : ResGeral) : Bool :=
  !r.excluidoFaltas && !r.anulou &&
  (decide (10 ≤ r.nota) || (transitou && decide (8 ≤ r.nota) && !r.abaixo10AnoAnterior))

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 13 (vigor 1900-01-01). EMR student excluded by absences: approval with ≥ 10 in the school-level special test (n.º 12). -/
def aprovadoEMRProvaEspecial (prova : Nat) : Bool := decide (10 ≤ prova)

/-- Source: Portaria 229-A/2018 [decreto] art. 36 n.º 15 (vigor 1900-01-01). Retained students' improvement enrolment: only a higher grade counts; needs school availability and no extra public cost. -/
def notaMelhoriaRetido (disponivel acrescimoEncargos : Bool) (anterior nova : Nat) : Nat :=
  if disponivel && !acrescimoEncargos then max anterior nova else anterior

/-- Adding a complement discipline (art. 14 n.º 4 b)) never changes the transition outcome. -/
theorem n36_complemento_irrelevante (p : Bool) (r : ResGeral) (rs : List ResGeral)
    (h : r.complemento = true) : transita p (r :: rs) = transita p rs := by
  simp [transita, contaNegativa, h]

/-- EMR attended with assiduity (n.º 11) never changes the transition outcome. -/
theorem n36_emr_irrelevante (p : Bool) (r : ResGeral) (rs : List ResGeral)
    (he : r.emr = true) (ha : r.assiduo = true) : transita p (r :: rs) = transita p rs := by
  simp [transita, contaNegativa, he, ha]

/-- Three negatives block transition; two do not (the n.º 5 cliff). -/
theorem n36_cliff :
    transita false [{ nota := 9 }, { nota := 9 }, { nota := 15 }] = true ∧
    transita false [{ nota := 9 }, { nota := 9 }, { nota := 9 }] = false := by decide

/-- A student can transition yet not progress in a discipline graded 7 (n.º 8 floor of 8). -/
theorem n36_transita_sem_progredir :
    transita false [{ nota := 7 }] = true ∧ progrideGeral true { nota := 7 } = false := by decide

/-- 36 n.º 8 and 50 n.º 1 describe the same grades on the integer scale. -/
theorem n36_n8_art50_n1 (n : Nat) (h : n < 10) : 8 ≤ n ↔ (n = 8 ∨ n = 9) := by omega

/-! ## Art. 37 — special classification situations -/

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 1 (vigor 2018-08-15). Too few classes: fewer than the number planned for eight full weeks; the student is approved (annual) or approved/progresses (n.º 3, plurianual) without a grade. -/
def aulasInsuficientes (aulasDadas aulasSemanais : Nat) : Bool := decide (aulasDadas < 8 * aulasSemanais)

/-- Simple mean of a non-empty list, rounded half up to units (0 for the empty list). -/
def mediaArredondada (l : List Nat) : Nat :=
  if l.length = 0 then 0 else (2 * l.sum + l.length) / (2 * l.length)

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 4 (vigor 2018-08-15). Final grade = the grade obtained or the rounded mean of the graded years; a PEF is required if below 10 (n.º 14 c) same rule). Returns (grade, PEF required). -/
def classificacaoFinal (notasAnosClassificados : List Nat) : Nat × Bool :=
  let m := mediaArredondada notasAnosClassificados
  (m, decide (m < 10))

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 7 (vigor 2018-08-15). In the cases of n.os 2, 5 and 6 the new grade counts only if it benefits the student. -/
def notaSeBeneficiar (anterior nova : Nat) : Nat := max anterior nova

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 9 (vigor 2018-08-15). A PEA is required when attendance covered a single period because of prolonged illness or legal impediment, or (n.º 10) late entry with foreign qualifications. -/
def exigePEA (umUnicoPeriodo doencaOuImpedimento ingressoTardioEstrangeiro : Bool) : Bool :=
  umUnicoPeriodo && (doencaOuImpedimento || ingressoTardioEstrangeiro)

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 11 (vigor 2018-08-15). 2 × CAF = CF + PEA (no rounding stated). -/
def cafVezes2 (cf pea : Nat) : Nat := cf + pea

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 13 (vigor 2018-08-15). Only one period assessed by the school's fault: the student chooses a) that period's grade as CAF or b) no CAF (`none`). -/
def cafOpcaoN13 (escolhaA : Bool) (notaPeriodo : Nat) : Option Nat :=
  if escolhaA then some notaPeriodo else none

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 2 (vigor 2018-08-15). Repetition for an annual discipline with too few classes: allowed (subject to the school's possibilities); n.º 5 likewise for plurianual disciplines in any year. -/
def podeRepetirN2N5 (_anoTerminal : Bool) : Bool := true

/-- Source: Portaria 229-A/2018 [decreto] art. 37 n.º 6 (vigor 2018-08-15). Repetition in the cases of the previous numbers, except in the terminal year of the discipline. -/
def podeRepetirN6 (anoTerminal : Bool) : Bool := !anoTerminal

/-- CAF lies between CF and PEA. -/
theorem n37_caf_entre (cf pea : Nat) :
    2 * min cf pea ≤ cafVezes2 cf pea ∧ cafVezes2 cf pea ≤ 2 * max cf pea := by
  unfold cafVezes2; omega

/-- Finding (depends on the reading): if n.º 6 covers n.os 2 and 5 and none of them prevails, they
give opposite answers exactly for the terminal year. If n.º 6 limits them, or leaves them untouched,
there is one answer. -/
theorem n37_repeticao_difere_iff_ano_terminal (t : Bool) :
    podeRepetirN2N5 t ≠ podeRepetirN6 t ↔ t = true := by
  cases t <;> decide

/-- Finding, annual case (depends on the same reading): the single year of an annual discipline is
terminal, so n.º 2 grants and n.º 6 denies. -/
theorem n37_repeticao_difere_na_anual :
    podeRepetirN2N5 true = true ∧ podeRepetirN6 true = false := by decide

/-- The rounded mean of one year is that year's grade. -/
theorem n37_um_ano (n : Nat) : mediaArredondada [n] = n := by
  simp [mediaArredondada]; omega

/-! ## Art. 40 — class council -/

inductive Membro40 where
  | professorDaTurma | outroProfessorOuTecnico | outroConvidado
  deriving DecidableEq, Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 40 n.º 8 (vigor 1900-01-01). Only the class teachers (n.º 1) vote; other teachers, technicians and invitees take part without vote. -/
def temVoto : Membro40 → Bool
  | .professorDaTurma => true
  | _ => false

/-- Source: Portaria 229-A/2018 [decreto] art. 40 n.º 5 (vigor 1900-01-01). A meeting that could not take place is reconvened within at most 48 hours. -/
def novaReuniaoAtempada (horasDepois : Nat) : Bool := decide (horasDepois ≤ 48)

/-- Source: Portaria 229-A/2018 [decreto] art. 40 n.º 7 (vigor 1900-01-01). Deliberations result from the consensus of the teachers (all voting members agree). -/
def consenso (votos : List (Membro40 × Bool)) : Bool :=
  (votos.filter (fun v => temVoto v.1)).all (·.2)

/-! ## Art. 42 — review of decisions -/

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 2 (vigor 1900-01-01). Review request on 3.º-period decisions: signed by the parent or the adult student (n.º 1), grounded, within 3 working days of posting; otherwise (n.º 3) liminar rejection. -/
def pedidoRevisaoAdmissivel (isWD : Date → Bool) (afixacao entrega : Date)
    (porEE porAluno alunoMaior fundamentado : Bool) : Bool :=
  (porEE || (porAluno && alunoMaior)) && fundamentado &&
  decide (afixacao.toDays ≤ entrega.toDays) &&
    dentroDeDiasUteis (porData isWD) afixacao 3 entrega

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 4 (vigor 1900-01-01). The director convenes the extraordinary class council within 5 working days of accepting the request. -/
def reuniaoAtempada (isWD : Date → Bool) (aceitacao reuniao : Date) : Bool :=
  dentroDeDiasUteis (porData isWD) aceitacao 5 reuniao

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 6 (vigor 1900-01-01). If the council maintains its deliberation, the pedagogical council's prior opinion is required. -/
def exigeParecerCP (conselhoMantem : Bool) : Bool := conselhoMantem

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 7 (vigor 1900-01-01). The decision is notified by registered letter within 30 working days counted from the working day after receipt. -/
def notificacaoAtempada (isWD : Date → Bool) (rececao notificacao : Date) : Bool :=
  dentroDeDiasUteis (porData isWD) rececao 30 notificacao

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 8 (vigor 1900-01-01). Hierarchical appeal to the DGEstE within 5 working days of receiving the reply, only on vício de forma; n.º 9 no further administrative challenge. -/
def recursoAdmissivel (isWD : Date → Bool) (rececaoResposta entrega : Date) (vicioForma : Bool) : Bool :=
  vicioForma && dentroDeDiasUteis (porData isWD) rececaoResposta 5 entrega

/-- Each period of art. 42 ends on a Friday, and Saturday is late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 1, 9⟩, ⟨2026, 1, 10⟩].map (pedidoRevisaoAdmissivel util ⟨2026, 1, 6⟩ · true false
      false true) = [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (reuniaoAtempada util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (notificacaoAtempada util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (recursoAdmissivel util ⟨2026, 1, 9⟩ · true) =
      [true, false] := by
  decide +kernel

/-- Source: Portaria 229-A/2018 [decreto] art. 42 n.º 9 (vigor 1900-01-01). No other administrative challenge against the appeal decision. -/
def impugnacaoAposRecurso : Bool := false

/-! ## Art. 46 — admission, common rules -/

/-- Source: Portaria 229-A/2018 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The test model and criteria are posted at least 30 days before the tests start. -/
def criteriosAtempados (afixacao inicioProvas : Date) : Bool :=
  decide (afixacao.toDays + 30 ≤ inicioProvas.toDays)

/-- Source: Portaria 229-A/2018 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Eliminatory access test; n.º 4 alternatively 9.º-ano global test results, by decision of the school's direction, if taken at the school applied to. -/
def acessoSatisfeito (aprovadoProva decisaoDirecao globaisMesmaEscola globaisSuficientes : Bool) : Bool :=
  aprovadoProva || (decisaoDirecao && globaisMesmaEscola && globaisSuficientes)

/-! ## Art. 48 — admission to Música, Canto, Canto Gregoriano -/

inductive Curso48 where
  | musica | canto | cantoGregoriano
  deriving DecidableEq, Repr

inductive Regime where
  | integrado | articulado | supletivo
  deriving DecidableEq, Repr

structure Candidato48 where
  curso : Curso48
  regime : Regime
  acesso46 : Bool                -- passed the art. 46 n.º 1 test or under n.º 4
  basicoMusica : Bool            -- n.º 1 a)
  faeSupletivoCompleto : Bool    -- n.º 1 b)
  nonoAno : Bool                 -- n.º 1 c)
  anoGrauCorrespondente : Bool   -- n.º 2 a) / 3 a): every scientific / technical-artistic discipline at the matching year or above
  nascimento : Date
  anoInicioMatricula : Nat       -- calendar year in which the enrolment school year starts
  desfasamento : Nat             -- years behind in the scientific / technical-artistic disciplines
  financiamentoPublico : Bool
  deriving Repr

/-- Reference date of n.º 2 b) / 3 b): 31 August ending the previous school year. -/
def dataReferencia48 (c : Candidato48) : Date := ⟨c.anoInicioMatricula, 8, 31⟩

/-- Source: Portaria 229-A/2018 [decreto] art. 48 n.º 2 b) (vigor 1900-01-01). Supletivo conditions: Música age ≤ 18 and lag ≤ 2 years; (n.º 3 b)) Canto / Canto Gregoriano age ≤ 23, any school year. -/
def condicoesSupletivo (c : Candidato48) : Bool :=
  let idade := idadeEm c.nascimento (dataReferencia48 c)
  match c.curso with
  | .musica => decide (idade ≤ 18) && decide (c.desfasamento ≤ 2)
  | _ => decide (idade ≤ 23)

/-- Source: Portaria 229-A/2018 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Admission: access test (or art. 46 n.º 4), one of the entry routes a)-c), and the regime conditions of n.º 2 / 3; n.º 4 supletivo outside those conditions only without public funding. -/
def admitido48 (c : Candidato48) : Bool :=
  c.acesso46 && (c.basicoMusica || c.faeSupletivoCompleto || c.nonoAno) &&
  (match c.regime with
   | .supletivo => condicoesSupletivo c || !c.financiamentoPublico
   | _ => c.anoGrauCorrespondente)

/-- A publicly funded supletivo admission always meets the age / lag conditions. -/
theorem n48_financiado_cumpre (c : Candidato48) (hr : c.regime = .supletivo)
    (hf : c.financiamentoPublico = true) (h : admitido48 c = true) : condicoesSupletivo c = true := by
  simp [admitido48, hr, hf] at h
  exact h.2

/-- Canto / Canto Gregoriano: the lag is irrelevant. -/
theorem n48_canto_sem_desfasamento (c : Candidato48) (k : Nat) (h : c.curso ≠ .musica) :
    condicoesSupletivo { c with desfasamento := k } = condicoesSupletivo c := by
  unfold condicoesSupletivo
  cases hc : c.curso <;> simp_all [dataReferencia48]

/-- Age cliff for Música supletivo: born 2006-08-31 is 19 on 2025-08-31 and excluded (if funded); born 2006-09-01 is 18 and admitted. -/
theorem n48_idade_cliff :
    idadeEm ⟨2006, 8, 31⟩ ⟨2025, 8, 31⟩ = 19 ∧ idadeEm ⟨2006, 9, 1⟩ ⟨2025, 8, 31⟩ = 18 := by decide

/-! ## Art. 50 — enrolment restrictions -/

/-- Source: Portaria 229-A/2018 [decreto] art. 50 n.º 1 (vigor 1900-01-01). A student transitioning with 8 or 9 in one or two general disciplines may enrol in all general disciplines of the next year; n.º 2 not in a discipline below 10 for two consecutive years. -/
def matriculaGeralPermitida (transitou : Bool) (notasBaixas : List Nat) (abaixo10DoisAnos : Bool) : Bool :=
  transitou && decide (1 ≤ notasBaixas.length ∧ notasBaixas.length ≤ 2) &&
  notasBaixas.all (fun n => n == 8 || n == 9) && !abaixo10DoisAnos

/-- Grounds barring renewal of enrolment (art. 50 n.º 4). -/
structure Renovacao where
  anosSemAproveitamentoPorDisciplinaCT : List Nat  -- a) per scientific / technical-artistic discipline, consecutive or not
  disciplinasCTSemAproveitamentoNoAno : Nat        -- b)
  anosFrequencia : Nat                             -- c)
  incumprimentoAssiduidade : Bool                  -- d)
  deriving Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 50 n.º 4 (vigor 1900-01-01). Renewal barred by a) two years without aproveitamento in a CT discipline, b) three CT disciplines in one year, c) five school years attended, d) persistent non-attendance. -/
def impedidoAC (r : Renovacao) : Bool :=
  r.anosSemAproveitamentoPorDisciplinaCT.any (fun k => decide (2 ≤ k)) ||
  decide (3 ≤ r.disciplinasCTSemAproveitamentoNoAno) || decide (5 ≤ r.anosFrequencia)

/-- Source: Portaria 229-A/2018 [decreto] art. 50 n.º 5 (vigor 1900-01-01). Renewal: no bar, or force majeure for a)-c) with pedagogical council approval and, for c), no extra public cost; d) is never waived. -/
def renovacaoPermitida (r : Renovacao) (forcaMaior aprovadoCP acrescimoEncargos : Bool) : Bool :=
  !r.incumprimentoAssiduidade &&
  (!impedidoAC r ||
    (forcaMaior && aprovadoCP && (decide (r.anosFrequencia < 5) || !acrescimoEncargos)))

/-- Ground d) cannot be waived. -/
theorem n50_assiduidade_insanavel (r : Renovacao) (h : r.incumprimentoAssiduidade = true) (a b c : Bool) :
    renovacaoPermitida r a b c = false := by simp [renovacaoPermitida, h]

/-- After five years, renewal with extra public cost is impossible even for force majeure. -/
theorem n50_cinco_anos_encargos (r : Renovacao) (h5 : 5 ≤ r.anosFrequencia) (fm cp : Bool) :
    renovacaoPermitida r fm cp true = false := by
  have : impedidoAC r = true := by simp [impedidoAC, h5]
  simp [renovacaoPermitida, this]; omega

/-! ## Art. 53 — class formation -/

/-- Source: Portaria 229-A/2018 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Mixed classes across the plans of annexes ii-iv: common disciplines, same load, same year or grade. -/
def turmaMistaPermitida (disciplinasComuns mesmaCarga mesmoAnoGrau : Bool) : Bool :=
  disciplinasComuns && mesmaCarga && mesmoAnoGrau

/-- Source: Portaria 229-A/2018 [decreto] art. 53 n.º 3 a) (vigor 1900-01-01). Formação Musical may be split in two groups, except with 15 students or fewer. -/
def desdobramentoFM (alunos : Nat) : Bool := decide (15 < alunos)

/-- Source: Portaria 229-A/2018 [decreto] art. 53 n.º 3 b) (vigor 1900-01-01). Canto and Instrumento: one student per lesson in integrated / articulated regime, two in supletivo (load may be split equally). -/
def alunosPorAulaCantoInstrumento : Regime → Nat
  | .supletivo => 2
  | _ => 1

inductive Disciplina53 where
  | educacaoVocalTecnicaVocal | arteRepresentar | acompanhamentoImprovisacao | correpeticao
  | instrumentoTecla | baixoContinuo | composicao | analiseTecnicasComposicao
  deriving DecidableEq, Repr

/-- Source: Portaria 229-A/2018 [decreto] art. 53 n.º 3 c) (vigor 1900-01-01). Minimum students per discipline: 2, 3 (Composição), 6 (Análise e Técnicas de Composição). -/
def minimoAlunos : Disciplina53 → Nat
  | .composicao => 3
  | .analiseTecnicasComposicao => 6
  | _ => 2

/-- Source: Portaria 229-A/2018 [decreto] art. 53 n.º 4 (vigor 1900-01-01). A discipline runs with at least the minimum, or otherwise under an exceptional authorisation requested by the director. -/
def funcionamentoPermitido (d : Disciplina53) (alunos : Nat) (autorizacaoExcecional : Bool) : Bool :=
  decide (minimoAlunos d ≤ alunos) || autorizacaoExcecional

end Law.Acts.Portaria_229_A_2018.P007
