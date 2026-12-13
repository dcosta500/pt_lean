import Law.Common

/-!
# Lei 12-A/2008 (decreto), Título VII: transition to the general careers (arts. 95 to 101, 106, 107, 112, 113, 115)

## Articles formalized
* Arts. 95 to 100: who moves to which general career or category, and by which route (`via`, `transicaoEficaz`).
* Art. 101 (revision of special careers) and art. 107 (pay of commissions of service): the 180-day deadline and what the
  revision must achieve (`revisao101Valida`, `revisao107Valida`).
* Art. 106: careers that remain (`subsiste`, `remuneracaoAjustada`, `recrutamentoPermitido`, `fontesConcursais`, ...).
* Art. 112: supplements that are not kept (`residual`, `residualDevido`).
* Art. 113: points given to the evaluations of 2004 to 2007 (`pontosTotal` and the rest of that section).
* Art. 115: transitional education levels (`habilitacaoExigida`, `candidaturaGrau3Admissivel`).

## Modelling choices and readings
* Arts. 95 to 100 have the same shape: n.º 1 lists origins (a, b, ...) and a last paragraph "diferentes das referidas
  nas alíneas anteriores" whose "grau de complexidade funcional e conteúdo funcional" are identical to those of the destination;
  n.º 2 repeats that last paragraph ("designação diferente") and adds workers with no career or category. N.º 3 says the
  careers of n.º 1 "constam de decreto-lei", n.º 4 that the transitions of n.º 2 need homologation before the nominal list of
  art. 109. The text does not say how the two "identical content" paragraphs (n.º 1 last paragraph and n.º 2 a)) differ. They
  are read as the same persons told apart only by whether the career is in the decree-law (`Trabalhador.constaDL`): in it,
  n.º 1 applies and nothing more is needed; outside it, n.º 2 applies and homologation is needed. Workers with no career or
  category (n.º 2 b) are always in n.º 2.
* "Identical" content is a judgment, so it is a `Bool` per destination (`Trabalhador.identico`). So is "actuais trabalhadores".
* The origins are the categories named in the arts., as constructors of `Origem`. "Sem prejuízo do disposto no artigo anterior"
  (art. 97 n.º 1 c), arts. 98/99 and 100 n.º 1) is the carve-out of the coordinator, "encarregado geral" and "encarregado"
  categories: the origins `tecnicoProfissionalRG` and `operarioRG` mean the other categories of those careers.
* Periods of 180 days (arts. 95 to 101, 106 n.º 4, 107, 112 n.º 1): the statute does not say what starts them. The start
  date is an input and the period is read as including the last day (`prazo180`).
* Art. 113 points are kept in half points (`MeioPonto`), because n.º 2 d) gives "um e meio". The "menção negativa" is the
  lowest level of the system. N.º 3 replaces the minus point that n.º 2 gives to that level (see `n2_n3_diferem`).
  The caps of n.º 4 are individual facts (`dentroQuota`) and also checked in aggregate (`quotaTopo`, `quotaSegundoA`, `quotaSegundoB`).
  Art. 113 n.º 4 does not say what the people above the cap receive, so `pontosBase` is `none` for them.
* Art. 112 n.º 5 depends on the date of entry into force of Lei 43/2005, which the article does not give; it is an input.

## Findings
None claimed as an error of the law.

## Observations
* `dois_destinos`: nothing orders the "identical content" paragraphs of different articles, so a worker can qualify for two
  destinations.
* `n2_n3_diferem`: the minus point of n.º 2 for the lowest level is not what n.º 3 gives to a single negative evaluation.
* `dois_niveis_vence_terceiro`, `nao_avaliado_vence_nivel_zero`: a worker evaluated in a two-level system, or not evaluated,
  gets more than one at the middle of a five-level system or at a zero-point level; n.º 9 gives a remedy only on request.
* `quota_leituras_diferem`: "até ao limite de 20 %" in n.º 4 a) can be read for the second group alone or for both groups.

## Left out
* Art. 106 n.º 6 (the decree-law "pode prever" an optional category) and n.º 2 beyond the duty to act (the measures are those
  of art. 51); art. 112 n.º 4 (the regime of the supplement is that then in force); art. 113 n.ºs 8 and 10 (communication and
  ratification with no decidable condition other than what is encoded in `substitutoRatificado`).
-/

namespace Law.Acts.Lei_12_A_2008.P001

open Law

/-- A period of 180 days that starts on `inicio` is kept when the act is done by the 180th day after it. -/
def prazo180 (inicio fim : Date) : Bool := decide (fim ≤ Date.addDays inicio 180)

/-! ## Arts. 95 to 100: transition -/

/-- Where a worker comes from, as named in arts. 95 to 100. -/
inductive Origem
  | tecnicoSuperiorRG | tecnicoRG | chefeSeccao | coordenadorTecnicoProfissional
  | assistenteAdministrativoRG | tesoureiroRG | tecnicoProfissionalRG
  | encarregadoGeral | encarregado | operarioRG | auxiliarRG
  | outra        -- a career or category not named in the articles
  | semCarreira  -- not integrated in any career or category
  deriving DecidableEq, Repr

/-- The destinations of arts. 95 to 100. -/
inductive Destino
  | tecnicoSuperior | coordenadorTecnico | assistenteTecnico
  | encarregadoGeralOperacional | encarregadoOperacional | assistenteOperacional
  deriving DecidableEq, Repr

def Destino.todos : List Destino :=
  [.tecnicoSuperior, .coordenadorTecnico, .assistenteTecnico, .encarregadoGeralOperacional, .encarregadoOperacional,
   .assistenteOperacional]

def Origem.todas : List Origem :=
  [.tecnicoSuperiorRG, .tecnicoRG, .chefeSeccao, .coordenadorTecnicoProfissional, .assistenteAdministrativoRG,
   .tesoureiroRG, .tecnicoProfissionalRG, .encarregadoGeral, .encarregado, .operarioRG, .auxiliarRG, .outra, .semCarreira]

/-- The route of a transition: n.º 1 (automatic) or n.º 2 (needs homologation, n.º 4). -/
inductive Via
  | n1 | n2
  deriving DecidableEq, Repr

/-- A worker as seen by arts. 95 to 100. -/
structure Trabalhador where
  /-- "actuais trabalhadores" -/
  atual : Bool
  origem : Origem
  /-- complexity and functional content identical to those of the destination (judgment) -/
  identico : Destino → Bool
  /-- the career or category is in the decree-law of n.º 3 -/
  constaDL : Destino → Bool

/-- Source: Lei 12-A/2008 [decreto] arts. 95, 96, 97, 98, 99, 100 n.º 1 a) and b) (vigor 1900-01-01). The origins that move by name to each destination. -/
def listadas : Destino → List Origem
  | .tecnicoSuperior => [.tecnicoSuperiorRG, .tecnicoRG]
  | .coordenadorTecnico => [.chefeSeccao, .coordenadorTecnicoProfissional]
  | .assistenteTecnico => [.assistenteAdministrativoRG, .tesoureiroRG, .tecnicoProfissionalRG]
  | .encarregadoGeralOperacional => [.encarregadoGeral]
  | .encarregadoOperacional => [.encarregado]
  | .assistenteOperacional => [.operarioRG, .auxiliarRG]

/-- Source: Lei 12-A/2008 [decreto] arts. 95 to 100 n.º 1 and 2 (vigor 1900-01-01). Route by which a worker moves to a destination, if at all: named origin, or identical content (n.º 1 if in the decree-law, else n.º 2), or no career and identical functions (n.º 2 b). -/
def via (d : Destino) (t : Trabalhador) : Option Via :=
  if !t.atual then none
  else if (listadas d).contains t.origem then some .n1
  else if t.identico d then
    (if t.origem = .semCarreira then some .n2 else if t.constaDL d then some .n1 else some .n2)
  else none

/-- Source: Lei 12-A/2008 [decreto] arts. 95, 96, 97, 98, 99, 100 n.º 4 (vigor 1900-01-01). The transition takes effect: n.º 1 at once; n.º 2 only with homologation before the nominal list of art. 109. -/
def transicaoEficaz (v : Option Via) (homologadoAntesDaLista : Bool) : Bool :=
  match v with
  | none => false
  | some .n1 => true
  | some .n2 => homologadoAntesDaLista

/-- Source: Lei 12-A/2008 [decreto] arts. 95, 96, 97, 98, 99, 100 n.º 3 (vigor 1900-01-01). The decree-law is published within 180 days. -/
def decretoLeiNoPrazo (inicio publicacao : Date) : Bool := prazo180 inicio publicacao

/-- No origin is named for two destinations. -/
theorem listadas_disjuntas :
    ∀ d ∈ Destino.todos, ∀ d' ∈ Destino.todos, d ≠ d' → ∀ o ∈ Origem.todas,
      (listadas d).contains o = true → (listadas d').contains o = false := by
  decide

/-- A worker with no career is never in a named list, so he or she can never move without homologation. -/
theorem sem_carreira_so_com_homologacao (d : Destino) (t : Trabalhador) (h : t.origem = .semCarreira) :
    via d t ≠ some .n1 := by
  have : (listadas d).contains .semCarreira = false := by cases d <;> decide
  unfold via
  rw [h, this]
  cases t.atual <;> cases t.identico d <;> simp

/-- A route by n.º 2 never takes effect without homologation. -/
theorem n2_sem_homologacao : transicaoEficaz (some .n2) false = false := rfl

/-- The statute gives no order between destinations: a head of section whose functions are also identical to those of an
`assistente técnico` qualifies for both art. 96 (named) and art. 97 (identical content, n.º 2 route). -/
theorem dois_destinos :
    ∃ t : Trabalhador, via .coordenadorTecnico t = some .n1 ∧ via .assistenteTecnico t = some .n2 :=
  ⟨⟨true, .chefeSeccao, fun _ => true, fun _ => false⟩, rfl, rfl⟩

/-! ## Arts. 101 and 107: revision within 180 days -/

/-- Source: Lei 12-A/2008 [decreto] art. 101 n.º 1, 2 and 3 (vigor 1900-01-01). The revision of a special career or body is valid if done within 180 days, converts it (respecting the law and art. 49 n.º 2) or has it absorbed by a general career, and the revising act fixes the transition rules. -/
def revisao101Valida (inicio publicacao : Date) (convertida absorvida : Bool) (respeitaLei caracterizaN49 definiuTransicao : Bool) : Bool :=
  prazo180 inicio publicacao && (convertida != absorvida) && (!convertida || (respeitaLei && caracterizaN49)) && definiuTransicao

/-- Source: Lei 12-A/2008 [decreto] art. 107 (vigor 1900-01-01). The base pay of posts held in commission of service is revised within 180 days to conform to the law. -/
def revisao107Valida (inicio revisao : Date) (conforme : Bool) : Bool := prazo180 inicio revisao && conforme

/-! ## Art. 106: careers that remain -/

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 1 (vigor 2010-04-29). A career or category remains when the transition of arts. 95 to 101 is impossible because of its complexity, its content, or the pay repositioning of art. 104. -/
def subsiste (impossivelComplexidade impossivelConteudo impossivelReposicionamento : Bool) : Bool :=
  impossivelComplexidade || impossivelConteudo || impossivelReposicionamento

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 2 (vigor 2010-04-29). While workers remain in such careers the service must adopt the measures to integrate them elsewhere. -/
def deveAdotarProvidencias (trabalhadoresRemanescentes : Nat) : Bool := 0 < trabalhadoresRemanescentes

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 3 (vigor 2010-04-29). Base pay of the remaining careers changes in the same proportion as that resulting from art. 68 n.º 4 (`variacao`, milli-percent). Result in units of 10⁻⁵ cent. -/
def remuneracaoAjustada (antiga : Cents) (variacao : Rate) : Int := scaled antiga (100000 + variacao)

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 4 (vigor 2010-04-29). The decree-law listing the remaining careers is published within 180 days. -/
def decretoSubsistentesNoPrazo (inicio publicacao : Date) : Bool := prazo180 inicio publicacao

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 5 (vigor 2010-04-29). Services may recruit, or use general mobility, for those functions only among workers integrated in (or holders of) the remaining careers or categories. -/
def recrutamentoPermitido (integradoOuTitular : Bool) : Bool := integradoOuTitular

/-- The sources of the rules of the procedures of art. 106 n.º 7. -/
inductive FonteConcursal
  | normasEm31Dez2008
  | art54n1d
  | portaria83A2009art28n11
  deriving DecidableEq, Repr

/-- Source: Lei 12-A/2008 [decreto] art. 106 n.º 7 (vigor 2010-04-29). Recruitment procedures for the remaining careers follow the rules in force on 31 December 2008, art. 54 n.º 1 d) and art. 28 n.º 11 of Portaria 83-A/2009. -/
def fontesConcursais : List FonteConcursal := [.normasEm31Dez2008, .art54n1d, .portaria83A2009art28n11]

/-- The same proportion is applied to every career: the new pays keep the ratios of the old ones. -/
theorem proporcao_mantida (a b : Cents) (v : Rate) :
    remuneracaoAjustada a v * b = remuneracaoAjustada b v * a := by
  unfold remuneracaoAjustada scaled
  simp only [Int.mul_comm, Int.mul_left_comm]

/-! ## Art. 112: supplements that are not kept -/

/-- A supplement created by special law, split by n.º 1 into the part kept as a supplement, the part merged into base pay,
and what remains. -/
structure Suplemento where
  total : Int
  mantido : Int
  integrado : Int

/-- Source: Lei 12-A/2008 [decreto] art. 112 n.º 1 and 2 (vigor 1900-01-01). The exact amount, or the part of it, that is neither kept nor merged into base pay. -/
def residual (s : Suplemento) : Int := s.total - s.mantido - s.integrado

/-- Source: Lei 12-A/2008 [decreto] art. 112 n.º 5 (vigor 1900-01-01). Exception: supplement created or altered by a non-legislative act after Lei 43/2005 entered into force (date `vigorLei43` is an input). -/
def excecaoN5 (atoNaoLegislativo : Bool) (dataAto vigorLei43 : Date) : Bool := atoNaoLegislativo && decide (vigorLei43 < dataAto)

/-- Source: Lei 12-A/2008 [decreto] art. 112 n.º 1, 2, 3 and 5 (vigor 1900-01-01). The residual amount is still paid, unchanged, while the worker stays in the career or category that gave the right to it, unless n.º 5 excludes it or the supplement was not created by special law. It does not depend on time (n.º 3). -/
def residualDevido (s : Suplemento) (criadoPorLeiEspecial excecao5 aindaNaCarreiraOuCategoria : Bool) : Int :=
  if criadoPorLeiEspecial && !excecao5 && aindaNaCarreiraOuCategoria then residual s else 0

/-- What is kept, merged and left over always add up to the supplement, and nothing left over is negative. -/
theorem suplemento_particao (s : Suplemento)
    (h3 : s.mantido + s.integrado ≤ s.total) :
    s.mantido + s.integrado + residual s = s.total ∧ 0 ≤ residual s := by
  unfold residual; omega

/-- What is paid under n.º 2 never exceeds the supplement. -/
theorem residual_devido_limitado (s : Suplemento) (a b c : Bool) (h1 : 0 ≤ s.mantido) (h2 : 0 ≤ s.integrado)
    (h3 : s.mantido + s.integrado ≤ s.total) : residualDevido s a b c ≤ s.total := by
  unfold residualDevido residual
  split <;> omega

/-! ## Art. 113: points of the evaluations of 2004 to 2007 -/

/-- Points in half points: 3 points is `6`, "um e meio" is `3`, a minus point is `-2`. -/
abbrev MeioPonto := Int

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 2 (vigor 1900-01-01). Points of the `pos`-th level (0 is the highest) of a system with `n` levels: 3, 2, 1, 0, -1 for five; 2, 1, 0, -1 for four; 2, 1, -1 for three; 1,5 and -1 for two. -/
def pontosTabela (n pos : Nat) : Option MeioPonto :=
  match n with
  | 5 => [6, 4, 2, 0, -2][pos]?
  | 4 => [4, 2, 0, -2][pos]?
  | 3 => [4, 2, -2][pos]?
  | 2 => [3, -2][pos]?
  | _ => none

/-- A year's evaluation, with the facts art. 113 looks at. -/
structure Avaliacao where
  ano : Nat
  /-- number of levels of the system -/
  n : Nat
  /-- position of the level obtained, 0 is the highest -/
  pos : Nat
  /-- n.º 1 a): refers to the functions exercised while at the present step and index -/
  refereFuncoes : Bool
  /-- n.º 1 b): done under Lei 10/2004 and Lei 15/2006 -/
  nosTermosDasLeis : Bool
  /-- n.º 4: the system set no maximum percentages -/
  semPercentagensMaximas : Bool
  /-- n.º 5: the system allowed the differentiation of n.º 4 -/
  diferenciacaoPossivel : Bool
  /-- the worker is within the percentage caps of n.º 4 -/
  dentroQuota : Bool

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 1 (vigor 1900-01-01). The evaluation counts if it is of 2004 to 2007 inclusive and both conditions hold. -/
def relevante (a : Avaliacao) : Bool :=
  decide (2004 ≤ a.ano) && decide (a.ano ≤ 2007) && a.refereFuncoes && a.nosTermosDasLeis

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 3 (vigor 1900-01-01). The negative level is the lowest one. -/
def negativa (a : Avaliacao) : Bool := a.pos + 1 == a.n

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 4 (vigor 1900-01-01). Levels that carry the capped points: with five levels the two highest (3 and 2 points), with four or three the highest (2 points). -/
def sujeitoAQuota (a : Avaliacao) : Bool :=
  (a.n == 5 && decide (a.pos ≤ 1)) || ((a.n == 4 || a.n == 3) && a.pos == 0)

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 2, 4 and 5 (vigor 1900-01-01). Points of one evaluation before n.º 3: the table of n.º 2; if the system set no maximum percentages, the table only within the caps (`none` above them: the text is silent), or, if it could not differentiate, as for two levels (n.º 5). -/
def pontosBase (a : Avaliacao) : Option MeioPonto :=
  if a.semPercentagensMaximas then
    (if !a.diferenciacaoPossivel then some (if negativa a then -2 else 3)
     else if sujeitoAQuota a && !a.dentroQuota then none
     else pontosTabela a.n a.pos)
  else pontosTabela a.n a.pos

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 3 (vigor 1900-01-01). Negative evaluations: zero points for a single one, a minus point for each further one (half points). -/
def ajusteNegativas (k : Nat) : Int := if k = 0 then 0 else -2 * ((k : Int) - 1)

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 1, 2, 3 and 7 (vigor 1900-01-01). Total points of a worker: relevant evaluations that are not negative at their table or n.º 4/5 value, plus the n.º 3 adjustment for the negative ones, plus one point (two half points) for each year not evaluated. `none` if one of them falls in the gap above a cap. -/
def pontosTotal (avs : List Avaliacao) (naoAvaliados : Nat) : Option MeioPonto :=
  let rel := avs.filter relevante
  let k := (rel.filter negativa).length
  ((rel.filter (fun a => !negativa a)).mapM pontosBase).map
    fun l => l.foldl (· + ·) 0 + ajusteNegativas k + 2 * (naoAvaliados : Int)

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 6 (vigor 1900-01-01). An evaluation for a period longer than a year counts in each year of the period. -/
def expandir (a : Avaliacao) (primeiro ultimo : Nat) : List Avaliacao :=
  (List.range' primeiro (ultimo + 1 - primeiro)).map fun y => { a with ano := y }

/-- How the points were obtained, for the request of n.º 9. -/
inductive BasePontos
  | n2abc | n2d | n5 | n7
  deriving DecidableEq, Repr

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 9 (vigor 1900-01-01). A curricular weighing can replace the points of n.º 2 d), 5, 6 and 7 (not those of n.º 2 a) to c)) if requested within five working days of the communication. -/
def requerimentoAdmissivel (base : BasePontos) (diasUteisDesdeComunicacao : Nat) : Bool :=
  base != .n2abc && decide (diasUteisDesdeComunicacao ≤ 5)

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 10 and 11 (vigor 1900-01-01). The points of the weighing replace the original ones only after ratification by the member of the Government. -/
def substitutoRatificado (original : MeioPonto) (pedidoAdmitido ratificado : Bool) (pontosDaMencao : MeioPonto) : MeioPonto :=
  if pedidoAdmitido && ratificado then pontosDaMencao else original

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 12 (vigor 1900-01-01). Curricular weighing is needed when n.º 1 of art. 47 or 75 requires quantitative classifications and the system gave none. -/
def ponderacaoCurricularNecessaria (exigeQuantitativas sistemaFornece : Bool) : Bool := exigeQuantitativas && !sistemaFornece

/-- Caps of n.º 4: top group at most 5 % (five levels) of all workers. -/
def quotaTopo (total topo : Nat) : Bool := decide (100 * topo ≤ 5 * total)

/-- Source: Lei 12-A/2008 [decreto] art. 113 n.º 4 a) (vigor 1900-01-01). Reading A: the 20 % limit is for the 2-point group alone. -/
def quotaSegundoA (total segundo : Nat) : Bool := decide (100 * segundo ≤ 20 * total)

/-- Reading B: the 20 % limit is for both groups together. -/
def quotaSegundoB (total topo segundo : Nat) : Bool := decide (100 * (topo + segundo) ≤ 20 * total)

/-- With a table, a lower level never gets more points than a higher one. -/
theorem tabela_decrescente :
    ∀ n ∈ [2, 3, 4, 5], ∀ p ∈ List.range n, ∀ q ∈ List.range n, p < q →
      (pontosTabela n q).getD 0 ≤ (pontosTabela n p).getD 0 := by
  decide

/-- One negative evaluation counts as zero in total, although n.º 2 gives its level a minus point: the two numbers differ. -/
theorem n2_n3_diferem :
    pontosTabela 2 1 = some (-2) ∧
      pontosTotal [⟨2005, 2, 1, true, true, false, true, true⟩] 0 = some 0 := by
  decide

/-- Two negative evaluations cost one point (two half points), not two. -/
theorem duas_negativas :
    pontosTotal [⟨2004, 2, 1, true, true, false, true, true⟩, ⟨2005, 2, 1, true, true, false, true, true⟩] 0
      = some (-2) := by
  decide

/-- The positive level of a two-level system (1,5) gets more than the middle level of a five-level one (1). -/
theorem dois_niveis_vence_terceiro : (pontosTabela 5 2).getD 0 < (pontosTabela 2 0).getD 0 := by decide

/-- A year not evaluated (1 point) gets more than a level worth zero. -/
theorem nao_avaliado_vence_nivel_zero :
    pontosTotal [] 1 = some 2 ∧ pontosTabela 5 3 = some 0 := by
  decide

/-- Reading B is stricter than A, and they differ: 100 workers, 5 at the top and 20 in the second group. -/
theorem quota_leituras_diferem :
    (∀ t a b, quotaSegundoB t a b = true → quotaSegundoA t b = true) ∧
      (quotaTopo 100 5 = true ∧ quotaSegundoA 100 20 = true ∧ quotaSegundoB 100 5 20 = false) := by
  refine ⟨?_, by decide⟩
  intro t a b h
  simp only [quotaSegundoA, quotaSegundoB, decide_eq_true_eq] at *
  omega

/-! ## Art. 115: transitional education levels -/

/-- Source: Lei 12-A/2008 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Without a special law to the contrary, a worker who stays in the career resulting from the transition is not required the education level of that career, even in a competition for the same or another category. -/
def habilitacaoExigida (leiEspecialEmContrario aindaNaCarreiraDaTransicao : Bool) : Bool :=
  leiEspecialEmContrario || !aindaNaCarreiraDaTransicao

/-- Source: Lei 12-A/2008 [decreto] art. 115 n.º 2 (vigor 1900-01-01). A special law may let holders of a higher-education course that is not a licenciatura apply, up to 31 December 2012, for posts of careers or categories of complexity grade 3, when the duties of the service require it. -/
def candidaturaGrau3Admissivel (leiEspecialAdmite exigemAsAtribuicoes cursoSemLicenciatura postoGrau3 : Bool) (data : Date) : Bool :=
  leiEspecialAdmite && exigemAsAtribuicoes && cursoSemLicenciatura && postoGrau3 && decide (data ≤ ⟨2012, 12, 31⟩)

/-- The exception of n.º 2 is spent: it admits nothing after 2012. -/
theorem grau3_caduca (a b c d : Bool) (data : Date) (h : (⟨2012, 12, 31⟩ : Date) < data) :
    candidaturaGrau3Admissivel a b c d data = false := by
  have : ¬ data ≤ ⟨2012, 12, 31⟩ := fun h' => by
    simp only [LT.lt, LE.le, Date.key] at h h'
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')
  simp [candidaturaGrau3Admissivel, this]

end Law.Acts.Lei_12_A_2008.P001
