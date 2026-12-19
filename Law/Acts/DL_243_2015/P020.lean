import Law.Common
import Law.Prazos.Counting

/-!
# DL 243/2015 (Estatuto profissional do pessoal com funções policiais da PSP), batch 020

## Articles formalized (ctx `decreto`)
* 68 (functions in a higher category: curricular only, pay beyond 60 consecutive days, four-month cap).
* 74 (conditions of promotion, the 40 % rule for staff who left on their own initiative), 75 (weights 10/75/15,
  40/60 for course-based procedures, apto/não apto).
* 78 (graduação: grounds, six months renewable once, pay, cessation, insignia).
* 80, 81, 82, 83, 84, 87, 88, 89, 91, 92 (access conditions per category; 87/91 short-list of vagas + 10 %
  rounded up; 81/83/84 final ordering 40/60 and 100 % for subcomissários without CFOP; 92 promotion by seniority
  within the vacancies).
* 94 (nomeação, one-year experimental period, admission by fixed-term contract or comissão de serviço).
* 100, 101, 102, 103, 104 (placements: invitation, convenience of service, exceptional, UEP, placement unit).
* 106, 107 (service in other bodies; municipal police of Lisbon and Oporto).
* 109, 110 (active service in / out of effective service; adidos).

Triaged: none (empty triage file).

## Modelling choices and readings
* Periods in months/years are counted in months (`Nat`); calendar ends use `Law.Prazos.addMonths`. In art. 68 the
  first day of exercise is day 1, so four months are respected when the last day is before the corresponding day
  four months later.
* Judgment facts (interesse do serviço, razões imperiosas, avaliação da conduta, motivos de saúde, ...) are `Bool` inputs.
* Art. 74 n.º 3 b): when there is no performance evaluation the requirement is treated as met (n.º 4: "não constitui
  fundamento para exclusão"); the regulation of n.º 5 is outside the DB text of this batch.
* Art. 74 n.º 7 is read as: time served elsewhere on the officer's own initiative counts toward the minimum time,
  provided at least 40 % of the minimum time was served in the category and in the PSP.
* Art. 87 n.º 2 does not say "cumulativas" (all other articles do); the conditions are treated as cumulative.
* Arts. 87/91 n.º 3: "número de vagas ... acrescido de 10 %, arredondado por excesso" = ⌈1,1 · vagas⌉.
* Art. 101 n.º 3 "renovável por períodos de um ano, até ao limite máximo de três": reading `renovacoes` (up to three
  renewals, at most six years) and reading `anosTotal` (three years in total). Under `anosTotal` no renewal is ever
  possible (`leitura101_anosTotal_sem_renovacao`), so the clause would be dead; `renovacoes` is the default.
* Art. 104 n.º 7 "no local onde se encontrava anteriormente ou em local diferente, a seu pedido": reading A (the
  request qualifies only the different place) and reading B (it qualifies both); they differ exactly when the officer
  returns to the former place without asking (`leituras104_diferem`). Art. 140 is only referred to; its content is not
  formalized here.
* Art. 109 n.º 6: absences separated by less than 30 days are joined; the days of the gap are not added (only "os
  impedimentos" are counted). The 12-month threshold is a day count argument (`limite12Meses`).

## Notes (not findings)
* Art. 78 n.º 7 c) ends a graduation by exceptional recruitment only "nas hipóteses previstas nas alíneas b) e c)",
  although exceptional recruitment is the ground of al. a); al. d) ("terminem as circunstâncias") covers that case.
* Art. 87 n.º 4 says "apto ou inapto" while n.º 5 speaks of "não aptos"; same meaning.
* `cfop_pode_prejudicar` (art. 84 n.ºs 3-4): a subcomissário who holds the CFOP with a course grade below his
  curricular grade is ranked below a non-holder with the same curricular grade. This follows from the chosen weights
  and is reported as an observation, not as an error.

## Findings
None.

## Other observations
* `remuneracao68_janela`: pay for higher-category functions is due only between day 61 and the four-month cap.
* `curso75_convexa`, `curricular75_entre`: the weighted grades stay between the lowest and highest component.
* `notificados_mais_que_vagas`: at least one candidate more than the vacancies is always called to the training action.
* `graduacao78_max12`: outside al. b) a graduation lasts at most 12 months.
* `anosMinimosOficial`, `anosMinimosAgente`, `anosMinimosChefe`: minimum years from the entry category to the top.
* `missao180_coerente`: missions over 180 days make the officer both adido (110) and placed in the DN (104).
-/

namespace Law.Acts.DL_243_2015.P020
open Law Law.Prazos

/-! ## Art. 68: functions in a higher category -/

/-- Source: DL 243/2015 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Legal basis of higher-category exercise. -/
inductive Base68 | recrutamentoExcecional | graduacao | outro
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 68 n.º 3 (vigor 1900-01-01). Pay is recognized only beyond 60 consecutive days. -/
def diasMinimos68 : Nat := 60

/-- Source: DL 243/2015 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Cap of four months on remunerated exercise. -/
def mesesMaximos68 : Nat := 4

structure Exercicio68 where
  base : Base68
  inicio : Date
  /-- last day of exercise (inclusive) -/
  fim : Date
  despachoFundamentado : Bool

/-- Consecutive days of exercise, the first day counting as day 1. -/
def diasSeguidos (e : Exercicio68) : Nat := e.fim.toDays + 1 - e.inicio.toDays

/-- Source: DL 243/2015 [decreto] art. 68 n.º 4 (vigor 1900-01-01). Last day before the corresponding day four months on. -/
def dentroQuatroMeses (e : Exercicio68) : Bool :=
  decide (e.fim.toDays < (addMonths e.inicio mesesMaximos68).toDays)

inductive Efeito68 | regimeProprio | curricular | curricularERemuneratorio | irregular
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 68 n.ºs 2, 3 e 4 (vigor 1900-01-01). Effect of an exercise: outside the article
for exceptional recruitment and graduation; curricular only up to 60 days; beyond 60 days pay, but only with a reasoned
despacho and within four months (otherwise irregular). -/
def efeito68 (e : Exercicio68) : Efeito68 :=
  match e.base with
  | .recrutamentoExcecional | .graduacao => .regimeProprio
  | .outro =>
    if diasSeguidos e ≤ diasMinimos68 then .curricular
    else if e.despachoFundamentado && dentroQuatroMeses e then .curricularERemuneratorio
    else .irregular

theorem remuneracao68_janela (e : Exercicio68) (h : efeito68 e = .curricularERemuneratorio) :
    61 ≤ diasSeguidos e ∧ e.despachoFundamentado = true ∧ dentroQuatroMeses e = true := by
  unfold efeito68 at h
  cases hb : e.base <;> rw [hb] at h
  · cases h
  · cases h
  · by_cases h1 : diasSeguidos e ≤ diasMinimos68
    · simp [h1] at h
    · by_cases h2 : (e.despachoFundamentado && dentroQuatroMeses e) = true
      · simp [Bool.and_eq_true] at h2
        refine ⟨?_, h2.1, h2.2⟩
        unfold diasMinimos68 at h1; omega
      · simp [h1, h2] at h

/-- The window is not empty even for the shortest four months (February to May of a common year). -/
example : efeito68 ⟨.outro, ⟨2023, 2, 1⟩, ⟨2023, 5, 31⟩, true⟩ = .curricularERemuneratorio := by decide

/-! ## Art. 74: conditions of promotion -/

structure Candidato74 where
  porDistincao : Bool
  postoNoMapa : Bool
  aprovadoConcursoOuCurso : Bool
  experiencia : Bool
  /-- `none` = no performance evaluation exists -/
  desempenho : Option Bool
  competenciaTecnica : Bool
  classeComportamento : Bool
  exercicioFuncoes : Bool
  cursoOuFormacao : Bool

/-- Source: DL 243/2015 [decreto] art. 74 n.ºs 3 e 4 (vigor 1900-01-01). Prerequisites a) to f); a missing evaluation
does not exclude. -/
def preRequisitos74 (c : Candidato74) : Bool :=
  c.experiencia && c.desempenho.getD true && c.competenciaTecnica && c.classeComportamento &&
    c.exercicioFuncoes && c.cursoOuFormacao

/-- Source: DL 243/2015 [decreto] art. 74 n.º 2 (vigor 1900-01-01). Promotion needs a post, approval and the
prerequisites, except promotion por distinção. -/
def podePromover74 (c : Candidato74) : Bool :=
  c.porDistincao || (c.postoNoMapa && c.aprovadoConcursoOuCurso && preRequisitos74 c)

theorem semAvaliacao_nao_exclui (c : Candidato74) (h : c.desempenho = some true) :
    podePromover74 c = podePromover74 { c with desempenho := none } := by
  simp [podePromover74, preRequisitos74, h]

/-- Source: DL 243/2015 [decreto] art. 74 n.º 7 (vigor 1900-01-01). Share (in %) of the minimum time to be served in the
category and in the PSP by officers who left on their own initiative. -/
def percentagemPSP74 : Nat := 40

/-- Source: DL 243/2015 [decreto] art. 74 n.ºs 6 e 7 (vigor 1900-01-01). Minimum time in the category (months): time in
the PSP, the SSI and equated posts counts; time in another body joined on own initiative counts only if 40 % of the
minimum was served in the PSP. -/
def cumpreTempo74 (minimo psp equiparado foraVoluntario : Nat) : Bool :=
  decide (minimo ≤ psp + equiparado + foraVoluntario) &&
    (foraVoluntario == 0 || decide (percentagemPSP74 * minimo ≤ 100 * psp))

theorem tempo74_sem_saida (m p e : Nat) : cumpreTempo74 m p e 0 = decide (m ≤ p + e) := by
  simp [cumpreTempo74]

/-- Five years entirely spent elsewhere do not count; two of the five in the PSP suffice. -/
example : cumpreTempo74 60 0 0 60 = false ∧ cumpreTempo74 60 24 0 36 = true := by decide

/-! ## Art. 75: weights -/

/-- Source: DL 243/2015 [decreto] art. 75 n.º 1 (vigor 1900-01-01). Curricular grade ×100: performance 10 %,
seniority in the career 75 %, disciplinary record 15 %. -/
def curricular75 (desempenho antiguidade disciplinar : Nat) : Nat :=
  10 * desempenho + 75 * antiguidade + 15 * disciplinar

/-- Source: DL 243/2015 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Final grade ×100 where a course is a condition of
access: course 40 %, curricular 60 %. Also arts. 81 n.º 4, 83 n.º 4 and 84 n.º 3 (vigor 1900-01-01). -/
def final75 (curso curricular : Nat) : Nat := 40 * curso + 60 * curricular

theorem curricular75_entre (a b c lo hi : Nat) (ha : lo ≤ a ∧ a ≤ hi) (hb : lo ≤ b ∧ b ≤ hi)
    (hc : lo ≤ c ∧ c ≤ hi) : 100 * lo ≤ curricular75 a b c ∧ curricular75 a b c ≤ 100 * hi := by
  unfold curricular75; omega

theorem curso75_convexa (x y : Nat) : 100 * min x y ≤ final75 x y ∧ final75 x y ≤ 100 * max x y := by
  unfold final75; constructor <;> (simp only [Nat.min_def, Nat.max_def]; split <;> omega)

/-- Source: DL 243/2015 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Training actions give only apto / não apto. -/
inductive Aptidao | apto | naoApto
  deriving DecidableEq, Repr

/-! ## Arts. 80-92: access conditions per category -/

/-- Categories of the three careers (oficial, chefe, agente). -/
inductive Categoria
  | superintendenteChefe | superintendente | intendente | subintendente | comissario | subcomissario
  | chefeCoordenador | chefePrincipal | chefe
  | agenteCoordenador | agentePrincipal | agente
  deriving DecidableEq, Repr

inductive Curso | cdep | ccdp
  deriving DecidableEq, Repr

inductive Modo | concursoCarreira | concursoCategoria | concursoComFormacao | antiguidade
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 80 n.º 2 b) (vigor 1900-01-01). Behaviour class: exemplar or 1.ª required. -/
inductive Classe | exemplar | primeira | outra
  deriving DecidableEq, Repr

def Classe.ok : Classe → Bool
  | .exemplar | .primeira => true
  | .outra => false

structure Requisitos where
  origem : Categoria
  modo : Modo
  anosMin : Nat
  curso : Option Curso
  horasFormacao : Nat
  anosFuncoes : Nat
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 80 n.ºs 1 e 2 (vigor 1900-01-01). Superintendente-chefe: from superintendente, 4 years, 1 year of functions. -/
def req80 : Requisitos := ⟨.superintendente, .concursoCarreira, 4, none, 0, 1⟩
/-- Source: DL 243/2015 [decreto] art. 81 n.ºs 1 e 2 (vigor 1900-01-01). Superintendente: from intendente, 5 years, CDEP, 1 year of functions. -/
def req81 : Requisitos := ⟨.intendente, .concursoCategoria, 5, some .cdep, 0, 1⟩
/-- Source: DL 243/2015 [decreto] art. 82 n.ºs 1 e 2 (vigor 1900-01-01). Intendente: from subintendente, 5 years, 75 h of training, 1 year of functions. -/
def req82 : Requisitos := ⟨.subintendente, .concursoCategoria, 5, none, 75, 1⟩
/-- Source: DL 243/2015 [decreto] art. 83 n.ºs 1 e 2 (vigor 1900-01-01). Subintendente: from comissário, 5 years, CCDP, 1 year of functions. -/
def req83 : Requisitos := ⟨.comissario, .concursoCategoria, 5, some .ccdp, 0, 1⟩
/-- Source: DL 243/2015 [decreto] art. 84 n.ºs 1 e 2 (vigor 1900-01-01). Comissário: from subcomissário, 5 years, 90 h of training, 1 year of functions. -/
def req84 : Requisitos := ⟨.subcomissario, .concursoCategoria, 5, none, 90, 1⟩
/-- Source: DL 243/2015 [decreto] art. 87 n.ºs 1 e 2 (vigor 1900-01-01). Chefe coordenador: from chefe principal, 8 years, 1 year of command, then training action. -/
def req87 : Requisitos := ⟨.chefePrincipal, .concursoComFormacao, 8, none, 0, 1⟩
/-- Source: DL 243/2015 [decreto] art. 88 n.ºs 1 e 2 (vigor 1900-01-01). Chefe principal: from chefe, 8 years, 120 h of training. -/
def req88 : Requisitos := ⟨.chefe, .concursoCategoria, 8, none, 120, 0⟩
/-- Source: DL 243/2015 [decreto] art. 91 n.ºs 1 e 2 (vigor 1900-01-01). Agente coordenador: from agente principal, 14 years, then training action. -/
def req91 : Requisitos := ⟨.agentePrincipal, .concursoComFormacao, 14, none, 0, 0⟩
/-- Source: DL 243/2015 [decreto] art. 92 n.ºs 1 e 2 (vigor 1900-01-01). Agente principal: by seniority, from agente, 6 years, 90 h of training. -/
def req92 : Requisitos := ⟨.agente, .antiguidade, 6, none, 90, 0⟩

/-- Requirements for promotion to a category (chefe, art. 89, and entry categories are handled apart). -/
def requisitos : Categoria → Option Requisitos
  | .superintendenteChefe => some req80
  | .superintendente => some req81
  | .intendente => some req82
  | .subintendente => some req83
  | .comissario => some req84
  | .chefeCoordenador => some req87
  | .chefePrincipal => some req88
  | .agenteCoordenador => some req91
  | .agentePrincipal => some req92
  | _ => none

structure Perfil where
  categoria : Categoria
  anosNaCategoria : Nat
  classe : Classe
  cdep : Bool
  ccdp : Bool
  horasFormacaoNaCategoria : Nat
  anosFuncoes : Nat

def Perfil.temCurso (p : Perfil) : Option Curso → Bool
  | none => true
  | some .cdep => p.cdep
  | some .ccdp => p.ccdp

/-- Source: DL 243/2015 [decreto] art. 80 n.º 2, art. 81 n.º 2, art. 82 n.º 2, art. 83 n.º 2, art. 84 n.º 2
(vigor 1900-01-01). Cumulative access conditions to the procedure (same scheme in arts. 87, 88, 91 and 92 n.º 2). -/
def admitido (alvo : Categoria) (p : Perfil) : Bool :=
  match requisitos alvo with
  | none => false
  | some r => p.categoria == r.origem && decide (r.anosMin ≤ p.anosNaCategoria) && p.classe.ok &&
      p.temCurso r.curso && decide (r.horasFormacao ≤ p.horasFormacaoNaCategoria) &&
      decide (r.anosFuncoes ≤ p.anosFuncoes)

theorem admitido_exige_classe (alvo : Categoria) (p : Perfil) (h : admitido alvo p = true) :
    p.classe.ok = true := by
  unfold admitido at h
  split at h
  · simp at h
  · simp [Bool.and_eq_true] at h; exact h.1.1.1.2

/-- Minimum years from subcomissário to superintendente-chefe. -/
theorem anosMinimosOficial :
    req84.anosMin + req83.anosMin + req82.anosMin + req81.anosMin + req80.anosMin = 24 := by decide
/-- Minimum years from agente to agente coordenador. -/
theorem anosMinimosAgente : req92.anosMin + req91.anosMin = 20 := by decide
/-- Minimum years from chefe to chefe coordenador. -/
theorem anosMinimosChefe : req88.anosMin + req87.anosMin = 16 := by decide

/-- Source: DL 243/2015 [decreto] art. 87 n.º 3 (vigor 1900-01-01). Number called to the training action: vagas + 10 %,
rounded up. Same rule in art. 91 n.º 3 (vigor 1900-01-01). -/
def notificados (vagas : Nat) : Nat := (11 * vagas + 9) / 10

theorem notificados_mais_que_vagas (v : Nat) (h : 1 ≤ v) : v + 1 ≤ notificados v ∧ notificados v ≤ v + v / 10 + 1 := by
  unfold notificados; omega

/-- Source: DL 243/2015 [decreto] art. 87 n.ºs 4 e 5 (vigor 1900-01-01). After the action, não aptos are excluded;
same in art. 91 n.ºs 4 e 5 (vigor 1900-01-01). -/
def mantemNoProcedimento (a : Aptidao) : Bool := a == .apto

/-- Source: DL 243/2015 [decreto] art. 84 n.ºs 3 e 4 (vigor 1900-01-01). Final grade ×100 of a subcomissário:
40/60 with the CFOP (ISCPSI), 100 % curricular without it. -/
def final84 (cfop : Option Nat) (curricular : Nat) : Nat :=
  match cfop with
  | some c => final75 c curricular
  | none => 100 * curricular

theorem cfop_pode_prejudicar (c x : Nat) : final84 (some c) x < final84 none x ↔ c < x := by
  simp [final84, final75]; omega

/-- Source: DL 243/2015 [decreto] art. 89 n.º 1 (vigor 1900-01-01). Chefe: from the agente career, 5 years of effective
service and the CFC passed; then ordered by CFC grade. -/
def admitidoChefe (p : Perfil) (anosServicoEfetivo : Nat) (cfcAproveitamento : Bool) : Bool :=
  (p.categoria == .agente || p.categoria == .agentePrincipal || p.categoria == .agenteCoordenador) &&
    decide (5 ≤ anosServicoEfetivo) && cfcAproveitamento

/-- Source: DL 243/2015 [decreto] art. 92 n.º 1 (vigor 1900-01-01). Promotion to agente principal by seniority: the
eligible candidates (list in order of seniority) up to the number of vacancies. -/
def promovidos92 (candidatos : List Perfil) (vagas : Nat) : List Perfil :=
  (candidatos.filter (admitido .agentePrincipal)).take vagas

theorem promovidos92_limite (cs : List Perfil) (v : Nat) : (promovidos92 cs v).length ≤ v := by
  simp [promovidos92]; omega

/-! ## Art. 78: graduação -/

/-- Source: DL 243/2015 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Grounds a), b), c). -/
inductive Fundamento78 | recrutamentoEmCurso | organismoInternacional | outraSituacao
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Duration (months of each period): at most six months
renewable once; in case b) up to the term of the nomination despacho. -/
def duracaoValida78 (f : Fundamento78) (periodos : List Nat) (termoDespacho : Nat) : Bool :=
  match f with
  | .organismoInternacional => decide (periodos.sum ≤ termoDespacho)
  | _ => decide (periodos.length ≤ 2) && periodos.all (· ≤ 6)

theorem graduacao78_max12 (f : Fundamento78) (hf : f ≠ .organismoInternacional) (ps : List Nat) (t : Nat)
    (h : duracaoValida78 f ps t = true) : ps.sum ≤ 12 := by
  have h' : ps.length ≤ 2 ∧ ∀ x ∈ ps, x ≤ 6 := by
    cases f <;> simp_all [duracaoValida78]
  match ps, h' with
  | [], _ => simp
  | [a], ⟨_, h2⟩ => have := h2 a (by simp); simp; omega
  | [a, b], ⟨_, h2⟩ => have := h2 a (by simp); have := h2 b (by simp); simp; omega
  | _ :: _ :: _ :: _, ⟨h1, _⟩ => simp at h1

/-- Source: DL 243/2015 [decreto] art. 78 n.º 5 (vigor 1900-01-01). Pay of the higher category only without a titular
and with a graduation made under this decree-law. -/
def direitoRemuneracao78 (semTitular conformeDL : Bool) : Bool := semTitular && conformeDL

/-- Source: DL 243/2015 [decreto] art. 78 n.º 4 (vigor 1900-01-01). Seniority in the graduated category does not run. -/
def contaAntiguidadeNaCategoriaGraduada : Bool := false

/-- Source: DL 243/2015 [decreto] art. 78 n.º 7 (vigor 1900-01-01). Cessation: exoneration, promotion to that category,
exceptional recruitment (grounds b and c only), end of the circumstances. -/
def cessa78 (f : Fundamento78) (exonerado promovido recrutadoExcecional circunstanciasTerminaram : Bool) : Bool :=
  exonerado || promovido || (recrutadoExcecional && f != .recrutamentoEmCurso) || circunstanciasTerminaram

/-- Source: DL 243/2015 [decreto] art. 78 n.º 9 (vigor 1900-01-01). Insignia of the graduated category only in case b)
and by despacho of the diretor nacional. -/
def usoDistintivos78 (f : Fundamento78) (despachoDN : Bool) : Bool := f == .organismoInternacional && despachoDN

/-! ## Art. 94: modalities of the legal relationship -/

/-- Source: DL 243/2015 [decreto] art. 94 n.ºs 3 e 4 (vigor 1900-01-01). -/
inductive Vinculo94 | nomeacao | contratoTermoResolutivo | comissaoServico
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 94 n.ºs 3 e 4 (vigor 1900-01-01). Admission for the entry courses: fixed-term
contract, or comissão de serviço for those with a prior indefinite public employment relationship. -/
def vinculoAdmissao94 (vinculoPublicoIndeterminado : Bool) : Vinculo94 :=
  if vinculoPublicoIndeterminado then .comissaoServico else .contratoTermoResolutivo

/-- Source: DL 243/2015 [decreto] art. 94 n.º 2 (vigor 1900-01-01). Experimental period of one year (12 months). -/
def periodoExperimentalMeses94 : Nat := 12

/-- Source: DL 243/2015 [decreto] art. 94 n.º 2 (vigor 1900-01-01). End of the experimental period. -/
def fimPeriodoExperimental94 (inicio : Date) : Date := addMonths inicio periodoExperimentalMeses94

/-- Source: DL 243/2015 [decreto] art. 94 n.º 4 (vigor 1900-01-01). Comissão lasts the full course programme incl.
admitted repetitions (months). -/
def duracaoComissao94 (duracaoCurso repeticoesAdmitidas : Nat) : Nat := duracaoCurso + repeticoesAdmitidas

/-- Source: DL 243/2015 [decreto] art. 94 n.º 7 (vigor 1900-01-01). Time of the experimental period counts for all
purposes (months). -/
def tempoServico94 (mesesExperimental mesesPosteriores : Nat) : Nat := mesesExperimental + mesesPosteriores

/-! ## Arts. 100-104: placements -/

/-- Source: DL 243/2015 [decreto] art. 100 n.ºs 1, 2 e 3 (vigor 1900-01-01). Placement by invitation needs a post in
the DN, a school or the Serviços Sociais (or a territorial command requiring specific training) in the same category,
service interest and the officer's agreement. -/
def conviteValido100 (destinoAdmitido mesmaCategoria interesseServico acordo : Bool) : Bool :=
  destinoAdmitido && mesmaCategoria && interesseServico && acordo

/-- Source: DL 243/2015 [decreto] art. 100 n.º 5 (vigor 1900-01-01). Comissão of three years, extendable by equal
periods without limit (months). -/
def duracaoConvite100 (prorrogacoes : Nat) : Nat := 36 * (1 + prorrogacoes)

/-- Source: DL 243/2015 [decreto] art. 101 n.ºs 1 e 2 (vigor 2018-01-01). Convenience placement: independent of
agreement, for imperative service reasons, only if no other internal mobility instrument can be used. -/
def convenienciaValida101 (razoesImperiosas outrosInstrumentosPossiveis : Bool) : Bool :=
  razoesImperiosas && !outrosInstrumentosPossiveis

inductive Leitura101 | renovacoes | anosTotal
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 101 n.º 3 (vigor 2018-01-01). Three years, renewable by one-year periods "até
ao limite máximo de três", each renewal with the officer's agreement; total in months. -/
def duracaoValida101 (l : Leitura101) (renovacoes : Nat) (concordancia : Bool) : Bool :=
  let total := 36 + 12 * renovacoes
  (renovacoes == 0 || concordancia) &&
    match l with
    | .renovacoes => decide (renovacoes ≤ 3)
    | .anosTotal => decide (total ≤ 36)

theorem leitura101_anosTotal_sem_renovacao (r : Nat) (c : Bool) (h : duracaoValida101 .anosTotal r c = true) :
    r = 0 := by
  simp [duracaoValida101, Bool.and_eq_true] at h; omega

theorem leitura101_renovacoes_max (r : Nat) (c : Bool) (h : duracaoValida101 .renovacoes r c = true) :
    36 + 12 * r ≤ 72 := by
  simp [duracaoValida101, Bool.and_eq_true] at h; omega

/-- Source: DL 243/2015 [decreto] art. 101 n.º 4 (vigor 2018-01-01). Non-teaching police staff placed in the Escola
Prática de Polícia: no loss of income (cents). -/
def semPerdaRendimento101 (antes depois : Cents) : Bool := decide (antes ≤ depois)

/-- Source: DL 243/2015 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Grounds of exceptional placement. -/
inductive Motivo102 | saude | reagrupamentoFamiliar | cautelar
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 102 n.ºs 1 a 4 (vigor 1900-01-01). Exceptional placement: health or family
reunion of two police spouses (or precautionary grounds), no extra cost, granted for 3 to 12 months. -/
def excecionalValida102 (m : Motivo102) (ambosConjugesPolicias semAumentoEncargos : Bool) (meses : Nat) : Bool :=
  (m != .reagrupamentoFamiliar || ambosConjugesPolicias) && semAumentoEncargos &&
    decide (3 ≤ meses) && decide (meses ≤ 12)

/-- Source: DL 243/2015 [decreto] art. 102 n.º 3 (vigor 1900-01-01). The right ends when the grounds cease. -/
def mantemExcecional102 (pressupostosSubsistem dentroDoPeriodo : Bool) : Bool :=
  pressupostosSubsistem && dentroDoPeriodo

/-- Source: DL 243/2015 [decreto] art. 103 n.º 2 (vigor 1900-01-01). UEP comissão: initial two years, renewable by one
year (months). -/
def duracaoUEP103 (renovacoes : Nat) : Nat := 24 + 12 * renovacoes

/-- Source: DL 243/2015 [decreto] art. 103 n.º 3 (vigor 1900-01-01). Operational staff keep / renew the comissão only
with the annual physical and technical certification and a favourable conduct evaluation. -/
def renovaUEP103 (operacional certificacaoAnual condutaFavoravel : Bool) : Bool :=
  !operacional || (certificacaoAnual && condutaFavoravel)

/-- Source: DL 243/2015 [decreto] art. 104 n.º 2 (vigor 1900-01-01). Superintendentes-chefes and superintendentes are
placed in the Direção Nacional. -/
def colocacaoObrigatoriaDN104 (c : Categoria) : Bool :=
  c == .superintendenteChefe || c == .superintendente

/-- Source: DL 243/2015 [decreto] art. 104 n.ºs 4 e 5 (vigor 1900-01-01). Administrative placement in the DN: command
posts in comissão (n.º 4) or international missions over 180 days. Also art. 106 n.º 6 (vigor 1900-01-01). -/
def colocadoAdministrativamenteDN (cargoComandoDirecao nomeadoArt106 : Bool) (diasMissao : Nat) : Bool :=
  cargoComandoDirecao || nomeadoArt106 || decide (180 < diasMissao)

inductive Leitura104 | pedidoSoLocalDiferente | pedidoAmbos
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 104 n.ºs 6 e 7 (vigor 1900-01-01). Whether art. 140 applies on return from an
international mission. -/
def aplica140 (l : Leitura104) (mesmoLocal aPedido : Bool) : Bool :=
  match l with
  | .pedidoSoLocalDiferente => !(mesmoLocal || aPedido)
  | .pedidoAmbos => !aPedido

theorem leituras104_diferem (m p : Bool) :
    aplica140 .pedidoSoLocalDiferente m p ≠ aplica140 .pedidoAmbos m p ↔ (m = true ∧ p = false) := by
  cases m <;> cases p <;> decide

/-! ## Arts. 106-107: service in other bodies -/

/-- Source: DL 243/2015 [decreto] art. 106 n.º 1 (vigor 1900-01-01). Three years, extendable once, up to five years
(months; `none` = no extension). -/
def duracaoValida106 (prorrogacao : Option Nat) : Bool :=
  match prorrogacao with
  | none => true
  | some p => decide (36 + p ≤ 60)

theorem duracao106_max (p : Option Nat) (h : duracaoValida106 p = true) : 36 + p.getD 0 ≤ 60 := by
  cases p <;> simp_all [duracaoValida106]

inductive Pagador | psp | entidadeDestino
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 106 n.ºs 3 e 5 (vigor 1900-01-01). Who pays: the host body (n.º 3, PSP in
exceptional reasoned cases); for comissões under n.º 4 the PSP unless otherwise provided. -/
def pagador106 (comissaoN4 casoExcecional disposicaoContraria : Bool) : Pagador :=
  if comissaoN4 then (if disposicaoContraria then .entidadeDestino else .psp)
  else if casoExcecional then .psp else .entidadeDestino

/-- Source: DL 243/2015 [decreto] art. 107 n.ºs 3 e 4 (vigor 1900-01-01). Municipal police of Lisbon and Oporto:
comissão of three years, renewable up to nine years; not for the managerial posts. -/
def nomeacaoValida107 (cargoDirigente : Bool) (renovacoes : Nat) : Bool :=
  !cargoDirigente && decide (36 * (1 + renovacoes) ≤ 108)

theorem renovacoes107_max (r : Nat) (h : nomeacaoValida107 false r = true) : r ≤ 2 := by
  simp [nomeacaoValida107] at h; omega

/-! ## Arts. 109-110: active service and adidos -/

inductive Situacao | efetividade | foraEfetividade | preAposentacao | aposentacao
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 109 n.º 4 (vigor 1900-01-01). Grounds of active service outside effective service. -/
inductive MotivoFora | funcoesInteresseNacional | doencaProlongada | criminalDisciplinar | licencaSemRemuneracao
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 109 n.º 6 (vigor 1900-01-01). Days of illness counted for n.º 4 b): absences
(start, end inclusive, day numbers, in order) are joined when the gap is under 30 days; a gap of 30 days or more
restarts the count. -/
def diasImpedimento : List (Nat × Nat) → Nat
  | [] => 0
  | [(a, b)] => b + 1 - a
  | (a, b) :: (c, d) :: rest =>
    if c < b + 1 + 30 then (b + 1 - a) + diasImpedimento ((c, d) :: rest)
    else diasImpedimento ((c, d) :: rest)

theorem intervalo30_reinicia (a b c d : Nat) (h : b + 1 + 30 ≤ c) :
    diasImpedimento [(a, b), (c, d)] = d + 1 - c := by
  simp [diasImpedimento]; omega

/-- Source: DL 243/2015 [decreto] art. 109 n.º 4 b) (vigor 1900-01-01). Illness puts the officer outside effective
service when the counted impediment exceeds 12 months and the medical board cannot yet decide. -/
def doencaForaEfetividade (ausencias : List (Nat × Nat)) (limite12Meses : Nat) (juntaSemParecer : Bool) : Bool :=
  decide (limite12Meses < diasImpedimento ausencias) && juntaSemParecer

/-- Source: DL 243/2015 [decreto] art. 109 n.ºs 1, 2 e 4 (vigor 1900-01-01). Classification of an active officer. -/
def situacao109 (preAposentado aposentado : Bool) (motivo : Option MotivoFora) : Situacao :=
  if aposentado then .aposentacao
  else if preAposentado then .preAposentacao
  else match motivo with
    | some _ => .foraEfetividade
    | none => .efetividade

/-- Source: DL 243/2015 [decreto] art. 109 n.º 5 (vigor 1900-01-01). No uniform in al. a) functions without the right to it. -/
def usoUniforme109 (motivo : Option MotivoFora) (direitoUniformeNasFuncoes : Bool) : Bool :=
  motivo != some .funcoesInteresseNacional || direitoUniformeNasFuncoes

/-- Source: DL 243/2015 [decreto] art. 110 n.ºs 1 e 2 (vigor 1900-01-01). Adido: outside effective service,
pre-retirement in effective service, or one of n.º 2 (international missions over 180 days, paid by others, ...). -/
def adido110 (s : Situacao) (preAposentacaoNaEfetividade : Bool) (diasMissaoInternacional : Nat)
    (outroCasoN2 : Bool) : Bool :=
  s == .foraEfetividade || (s == .preAposentacao && preAposentacaoNaEfetividade) ||
    decide (180 < diasMissaoInternacional) || outroCasoN2

/-- Source: DL 243/2015 [decreto] art. 110 n.º 3 (vigor 1900-01-01); art. 109 n.º 7 (vigor 1900-01-01). Counted in the
staff map: officers in effective service who are not adidos. -/
def contaNoMapa (s : Situacao) (adido : Bool) : Bool := s == .efetividade && !adido

theorem foraEfetividade_nao_conta (d : Nat) (pa o : Bool) :
    contaNoMapa .foraEfetividade (adido110 .foraEfetividade pa d o) = false := by
  simp [contaNoMapa]

theorem missao180_coerente (s : Situacao) (pa cargo n106 o : Bool) (d : Nat) (h : 180 < d) :
    adido110 s pa d o = true ∧ colocadoAdministrativamenteDN cargo n106 d = true := by
  simp [adido110, colocadoAdministrativamenteDN, h]

end Law.Acts.DL_243_2015.P020
