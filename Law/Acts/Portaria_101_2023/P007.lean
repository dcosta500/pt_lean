import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 101/2023 (Regulamento do sistema de incentivos Portugal Events), part 7

## Articles formalized
Anexo: 7 (eligibility of beneficiaries, with the timing rule of n.º 2), 8 (eligibility of operations: 30-day
application lead, works start, € 500 000 minimum investment, minimum relevance grade, minimum overnight stays,
integration in an annual plan), 10 (ineligible expenses: running costs, cash payments of € 250 or more), 11 (amount of
the support: rates by relevance grade with € 300 000 cap and 25 % low-density uplift; overnight-stay matrix with
€ 50 000 cap and 25 % + 25 % uplifts; ministerial exception; € 500 000 cap per regional plan), 14 (30-day analysis,
10 working-day clarification deadline with lapse, decision competence), 15 (20 working-day acceptance deadlines),
16 (revocation, 60 working-day refund with default interest), 17 (payment tranches, 80 % pass-through test,
30 April report, net-revenue reduction, revision by registered overnight stays, 60 working-day refund).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`), rates milli-percent (`Rate`, 1 % = 1000). Percentages of money are floored to the cent
  (the statute does not say how to round).
* Event types are those of art. 6 n.º 1 a), b), c) (`EventType`). The relevance grade is derived from the global
  score of art. 12 n.º 2 (defined locally, `grauRelevancia`, with its own Source line); 4 criteria scored 1-5 give
  4..20, so scores 4..10 have no grade and fail art. 8 n.º 2 c).
* Working-day deadlines (14 n.º 2, 15 n.º 2-3, 16 n.º 2, 17 n.º 6) are counted with an input calendar
  `isWorkingDay`; the notification day is excluded, the last day included.
* 8 n.º 1 b): for type c) events the works must start after the request for inclusion in the annual plan; the
  30-day lead and the "after the application" start are read as replaced by that test for type c).
* 11 n.º 3: the 25 % uplift is added "mesmo que no limite máximo", so it is applied after the € 300 000 cap.
* 11 n.º 7: the two 25 % uplifts are read additively on the matrix amount (each "acresce"), and after the € 50 000
  cap (they are "a suportar pelo Turismo de Portugal" on top). `majoracaoB_leituras_diferem` shows the compound
  reading gives more; `capDepoisMajoracao_anula_topo` shows that capping after the uplifts would deny any uplift to the
  top bracket.
* 11 n.º 9: type c) events get the art. 11 n.º 2 rate only (no € 300 000 per-event cap, no n.º 3 uplift is cited);
  the plan total is capped at € 500 000 per managing entity.
* 17 n.º 3: the reduction is 10 % of net revenue, capped at 50 % of the amount awarded.
* Judgement calls (resources, regularised situation, best practices, sustainability, "motivo devidamente
  fundamentado") are `Bool` inputs.

## Notes (not findings)
* DB text of art. 11 lacks the "2 -" label before "O apoio financeiro a conceder aos eventos a que se refere a
  alínea a)"; it is read as n.º 2 (11 n.º 9 cites "n.º 2 do presente artigo" for the rate table).
* 8 n.º 2 c) says the relevance grade is "apurado de acordo com o artigo 11.º", but grades are defined in art. 12 n.º 2
  (and 11 n.º 2 itself cites art. 12 n.º 2). The intended target is clear, so this is a note.
* 17 n.º 5 b) i): registered stays between 90 % and 100 % of the estimate cause no adjustment (a tolerance band).

## Findings
* `reducao_literal_nula_se_lucro`, `reducao_literal_positiva_se_prejuizo`,
  `reducao_leituras_opostas`: depends on the reading. By 17 n.º 3 the support is reduced by «10 % da
  receita líquida positiva gerada», and by n.º 4 «entende-se por receita líquida positiva a
  diferença entre o custo total do evento e a soma das receitas obtidas».
  - If the difference is taken in the order of the words (cost − revenue, `receitaLiquidaLiteral`),
    the reduction hits only loss-making events and never a profitable one.
  - If «diferença entre» does not fix the order of the subtraction, «receita líquida positiva»
    indicates that the cost is taken from the revenue (`receitaLiquidaEconomica`), and the reduction
    applies to profitable events. No defect.
* `revisao_lacuna_no_minimo` (17 n.º 5 b)): i) covers registered stays «superior ao limite mínimo de
  dormidas» and ii) «Inferior ao limite mínimo de dormidas», so neither includes the exact minimum
  (50). Only the two sub-items leave the value out: the body of n.º 5 orders that «será revisto o
  valor do apoio financeiro», and the matrix of 11 n.º 4 («De 50 a 299») gives a value for 50 stays.
  The result `.mantido` for 50 stays is the output of the model, not an effect of the text.
* 11 n.º 7: «Ao apoio financeiro apurado nos termos do número anterior acrescem as seguintes
  majorações», but n.ºs 5 and 6 are revoked, so the reference points to no text. Only the reference
  is wrong: the uplifts apply to the amount of the n.º 4 matrix, the natural target.
  `majoracaoN7_literal_nula` shows what the letter alone would give. The wording before Portaria
  458/2026/1 is not in the DB.

## Left out
The content of the Termo de Aceitação model, the RGIC "empresa em dificuldade" test (an input), art. 19 verification
procedures, art. 20 aid ceilings that bound the n.º 8 exception (a parameter), the interest computation of 16 n.º 2
(the legal rate and period are inputs).
-/

namespace Law.Acts.Portaria_101_2023.P007

open Law
open Law.Prazos (calendario dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- Event types of art. 6 n.º 1: a) strategic, b) associative/corporate, c) local/regional in an annual plan. -/
inductive EventType where
  | estrategico | associativo | regional
  deriving DecidableEq, Repr

/-- `k` years later, same day and month. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- `t` lies in the `k` years before `ref` (inclusive of `ref`). -/
def withinYearsBefore (k : Nat) (t ref : Date) : Bool := decide (t ≤ ref) && decide (ref < addYears t k)

/-- `pct` percent of `x`, floored to the cent. -/
def pctOf (x : Cents) (pct : Int) : Cents := x * pct / 100

/-- Source: Portaria 101/2023 [anexo] art. 12 n.º 2 (vigor 2026-01-06). Relevance grade from the global score
(4 criteria scored 1-5): 11-12 → 1, 13-14 → 2, 15-16 → 3, 17-18 → 4, 19-20 → 5; otherwise no grade. -/
def grauRelevancia (score : Nat) : Option Nat :=
  if score < 11 ∨ score > 20 then none else some ((score - 11) / 2 + 1)

/-! ## Art. 7 — eligibility of beneficiaries -/

/-- Inputs for art. 7 n.º 1 (judgement facts are `Bool`). -/
structure Beneficiario where
  legalmenteConstituida : Bool
  recursosNecessarios : Bool
  situacaoRegularizada : Bool          -- c): tax, social security, Turismo de Portugal, PT2020/PT2030 funds
  regularizadaAteTermo : Bool          -- c) verified by the signing of the Termo de Aceitação (n.º 2)
  contabilidadeOrganizada : Bool
  eEmpresa : Bool
  situacaoLiquidaAnoAnterior : Cents
  situacaoLiquidaIntercalar : Option Cents  -- certified interim balance at the application date
  empresaEmDificuldade : Bool          -- RGIC art. 2 n.º 18
  ultimaSancaoTrabalhoNaoDeclarado : Option Date
  ultimaCondenacaoDespedimentoGravidas : Option Date
  impedidaApoios : Bool
  eOrganizadora : Bool
  declaracaoRepresentacao : Bool
  compromissoAvaliacaoImpacto : Bool

/-- Source: Portaria 101/2023 [anexo] art. 7 n.º 1 e) (vigor 2026-10-17). A company needs positive equity in the
previous year or, failing that, positive equity at the application date shown by a certified interim balance. -/
def situacaoLiquidaOK (b : Beneficiario) : Bool :=
  !b.eEmpresa || decide (b.situacaoLiquidaAnoAnterior > 0) ||
    (match b.situacaoLiquidaIntercalar with | some v => decide (v > 0) | none => false)

/-- Source: Portaria 101/2023 [anexo] art. 7 n.º 1 (vigor 2026-10-17). All conditions a)-k); g) and h) look back
two years from the application; j) applies only to type b) events when the beneficiary is not the organiser.
Source: Portaria 101/2023 [anexo] art. 7 n.º 2 (vigor 2026-10-17). c) may be met up to the Termo signing; the rest
are assessed at the application date. -/
def beneficiarioElegivel (t : EventType) (cand : Date) (b : Beneficiario) : Bool :=
  b.legalmenteConstituida && b.recursosNecessarios &&
  (b.situacaoRegularizada || b.regularizadaAteTermo) &&
  b.contabilidadeOrganizada && situacaoLiquidaOK b && !b.empresaEmDificuldade &&
  (match b.ultimaSancaoTrabalhoNaoDeclarado with | some s => !withinYearsBefore 2 s cand | none => true) &&
  (match b.ultimaCondenacaoDespedimentoGravidas with | some s => !withinYearsBefore 2 s cand | none => true) &&
  !b.impedidaApoios &&
  (t != .associativo || b.eOrganizadora || b.declaracaoRepresentacao) &&
  b.compromissoAvaliacaoImpacto

/-! ## Art. 8 — eligibility of operations -/

/-- Inputs for art. 8. -/
structure Operacao where
  tipo : EventType
  conformidadeLegal : Bool
  candidatura : Date
  inicioTrabalhos : Date
  inicioEvento : Date
  motivoFundamentado : Bool         -- excuses the 30-day lead
  pedidoEnquadramento : Date        -- type c): request for inclusion in the annual plan
  sustentabilidade : Bool
  acessibilidade : Bool
  experienciaFluida : Bool
  -- type a)
  alinhamentoEstrategico : Bool
  investimentoTotalCandidatura : Cents
  investimentoTotalRealizado : Cents  -- confirmed after the event (art. 19 n.º 1 a))
  pontuacao : Nat                     -- art. 12 n.º 2 global score
  financeiramenteSustentavel : Bool
  edicoes : Nat
  apoiadoAnteriormente : Bool
  inovacaoExplicitada : Bool
  planoComunicacao : Bool
  -- type b)
  dormidasPrevistas : Nat
  -- type c)
  integradoPlanoAnual : Bool

/-- Source: Portaria 101/2023 [anexo] art. 8 n.º 2 b) (vigor 2026-01-06). Minimum total investment € 500 000. -/
def investimentoMinimoA : Cents := 50000000

/-- Source: Portaria 101/2023 [anexo] art. 8 n.º 1 b) (vigor 2026-01-06). Works start after the application, filed at
least 30 consecutive days before the event unless duly justified; for type c) events, works start after the request
for inclusion in the annual plan. -/
def calendarioOK (o : Operacao) : Bool :=
  match o.tipo with
  | .regional => decide (o.pedidoEnquadramento < o.inicioTrabalhos)
  | _ => decide (o.candidatura < o.inicioTrabalhos) &&
         (o.motivoFundamentado || decide (o.candidatura.toDays + 30 ≤ o.inicioEvento.toDays))

/-- Source: Portaria 101/2023 [anexo] art. 8 n.º 3 (vigor 2026-01-06). Type b) must show at least the matrix minimum
of overnight stays (art. 11 n.º 4: 50). -/
def dormidasMinimas : Nat := 50

/-- Source: Portaria 101/2023 [anexo] art. 8 n.º 1 (vigor 2026-01-06). General conditions a)-e).
Source: Portaria 101/2023 [anexo] art. 8 n.º 2 (vigor 2026-01-06). Type a): alignment, € 500 000 minimum at the
application and after the event, grade ≥ 1, financial sustainability, innovation statement if more than three
editions or previously supported, communication plan.
Source: Portaria 101/2023 [anexo] art. 8 n.º 4 (vigor 2026-01-06). Type c): integration in an annual plan. -/
def operacaoElegivel (o : Operacao) : Bool :=
  o.conformidadeLegal && calendarioOK o && o.sustentabilidade && o.acessibilidade && o.experienciaFluida &&
  match o.tipo with
  | .estrategico =>
      o.alinhamentoEstrategico &&
      decide (o.investimentoTotalCandidatura ≥ investimentoMinimoA) &&
      decide (o.investimentoTotalRealizado ≥ investimentoMinimoA) &&
      (grauRelevancia o.pontuacao).isSome &&
      o.financeiramenteSustentavel &&
      (!(decide (o.edicoes > 3) || o.apoiadoAnteriormente) || o.inovacaoExplicitada) &&
      o.planoComunicacao
  | .associativo => decide (o.dormidasPrevistas ≥ dormidasMinimas)
  | .regional => o.integradoPlanoAnual

/-- A type a) score below 11 never yields an eligible operation. -/
theorem pontuacao_baixa_inelegivel (o : Operacao) (h : o.tipo = .estrategico) (hs : o.pontuacao < 11) :
    operacaoElegivel o = false := by
  have : grauRelevancia o.pontuacao = none := by simp [grauRelevancia]; omega
  simp [operacaoElegivel, h, this]

/-! ## Art. 10 — ineligible expenses -/

/-- Source: Portaria 101/2023 [anexo] art. 10 (vigor 1900-01-01). Ineligible: a) normal running costs not in the
contracted investment, maintenance/replacement, periodic or continuous activities; b) cash payments, unless cash is
the most frequent means for that kind of expense and the unit amount is below € 250. -/
def despesaNaoElegivel (custoFuncionamentoNaoPrevisto manutencaoSubstituicao periodica : Bool)
    (numerario numerarioMaisFrequente : Bool) (valorUnitario : Cents) : Bool :=
  custoFuncionamentoNaoPrevisto || manutencaoSubstituicao || periodica ||
  (numerario && !(numerarioMaisFrequente && decide (valorUnitario < 25000)))

/-! ## Art. 11 — amount of the support -/

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 2 (vigor 2026-10-17). Rate by relevance grade: 10 % × grade
(grades 1-5), applied to the eligible investment. -/
def taxaA (grau : Nat) : Rate := if 1 ≤ grau ∧ grau ≤ 5 then (grau : Int) * 10000 else 0

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 2 (vigor 2026-10-17). Ceiling € 300 000 for type a). -/
def capA : Cents := 30000000

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 2 (vigor 2026-10-17). Base support for type a): rate × eligible
investment, capped at € 300 000. -/
def apoioBaseA (investElegivel : Cents) (grau : Nat) : Cents :=
  min capA (investElegivel * taxaA grau / 100000)

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 3 (vigor 2026-10-17). 25 % uplift, even at the ceiling, when 75 %
of the investment is made in a low-density territory. -/
def apoioA (investElegivel investTotal investBaixaDensidade : Cents) (grau : Nat) : Cents :=
  let base := apoioBaseA investElegivel grau
  if investBaixaDensidade * 100 ≥ 75 * investTotal then base + pctOf base 25 else base

/-- Without the n.º 8 exception, a type a) support never exceeds € 375 000. -/
theorem apoioA_max (ie it ib : Cents) (g : Nat) (hi : 0 ≤ ie) : apoioA ie it ib g ≤ 37500000 := by
  have h1 : apoioBaseA ie g ≤ capA := Int.min_le_left _ _
  have h0 : 0 ≤ apoioBaseA ie g := by
    unfold apoioBaseA taxaA capA
    apply Int.le_min.mpr ⟨by decide, ?_⟩
    apply Int.ediv_nonneg _ (by decide)
    apply Int.mul_nonneg hi; split <;> omega
  unfold apoioA pctOf; unfold capA at h1; simp only [Cents] at *
  generalize apoioBaseA ie g = x at *
  split <;> omega

/-- Any eligible type a) event (investment ≥ € 500 000, grade ≥ 1) gets at least € 50 000 base support,
the type b) ceiling. -/
theorem apoioA_minimo (ie : Cents) (g : Nat) (hi : ie ≥ investimentoMinimoA) (hg1 : 1 ≤ g) (hg5 : g ≤ 5) :
    apoioBaseA ie g ≥ 5000000 := by
  unfold apoioBaseA taxaA capA
  unfold investimentoMinimoA at hi
  simp only [Cents] at *
  rw [if_pos ⟨hg1, hg5⟩]
  have hm : (50000000 : Int) * 10000 ≤ ie * ((g : Int) * 10000) :=
    Int.mul_le_mul hi (by omega) (by decide) (by omega)
  generalize ie * ((g : Int) * 10000) = X at *
  omega

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 4 (vigor 2026-10-17). Overnight-stay matrix (type b)); below 50
stays there is no bracket. -/
def matrizDormidas (n : Nat) : Cents :=
  if n < 50 then 0
  else if n < 300 then 500000
  else if n < 600 then 650000
  else if n < 1200 then 1000000
  else if n < 1800 then 1500000
  else if n < 2700 then 1750000
  else if n < 3600 then 2250000
  else if n < 5400 then 2750000
  else if n < 7200 then 3250000
  else 5000000

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 4 (vigor 2026-10-17). Ceiling € 50 000 for type b). -/
def capB : Cents := 5000000

/-- The matrix brackets increase strictly from one to the next (sampled at each bracket's lower bound), and the
matrix never exceeds the ceiling. -/
theorem matriz_escaloes_crescentes :
    ([49, 50, 300, 600, 1200, 1800, 2700, 3600, 5400, 7200].map matrizDormidas).Pairwise (· < ·) := by decide

theorem matriz_le_cap (n : Nat) : matrizDormidas n ≤ capB := by
  unfold matrizDormidas capB
  split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> decide

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 7 (vigor 2026-10-17). Type b) support: matrix amount (capped at
€ 50 000) plus 25 % if held in the IATA winter season and 25 % if in a low-density territory (additive reading). -/
def apoioB (dormidas : Nat) (invernoIATA baixaDensidade : Bool) : Cents :=
  let base := min capB (matrizDormidas dormidas)
  base + (if invernoIATA then pctOf base 25 else 0) + (if baixaDensidade then pctOf base 25 else 0)

/-- Compound reading of the two uplifts. -/
def apoioBComposto (dormidas : Nat) (invernoIATA baixaDensidade : Bool) : Cents :=
  let base := min capB (matrizDormidas dormidas)
  let b1 := if invernoIATA then base + pctOf base 25 else base
  if baixaDensidade then b1 + pctOf b1 25 else b1

/-- Reading where the € 50 000 ceiling applies after the uplifts. -/
def apoioBCapDepois (dormidas : Nat) (invernoIATA baixaDensidade : Bool) : Cents :=
  min capB (matrizDormidas dormidas + (if invernoIATA then pctOf (matrizDormidas dormidas) 25 else 0)
    + (if baixaDensidade then pctOf (matrizDormidas dormidas) 25 else 0))

/-- Additive: at most € 75 000; compound: € 78 125 at the top bracket. -/
theorem majoracaoB_leituras_diferem :
    apoioB 7200 true true = 7500000 ∧ apoioBComposto 7200 true true = 7812500 := by decide

/-- If the ceiling were applied after the uplifts, the top bracket would get no uplift while the bracket below
would still get one. -/
theorem capDepoisMajoracao_anula_topo :
    apoioBCapDepois 7200 true true = apoioBCapDepois 7200 false false ∧
    apoioBCapDepois 5400 true false > apoioBCapDepois 5400 false false := by decide

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 7 (vigor 2026-10-17). Literal reading: the uplifts attach to the
support "apurado nos termos do número anterior", i.e. n.º 6, which is revoked and yields no amount. -/
def apoioN6Revogado : Option Cents := none

def majoracaoN7Literal (invernoIATA baixaDensidade : Bool) : Cents :=
  match apoioN6Revogado with
  | some base => (if invernoIATA then pctOf base 25 else 0) + (if baixaDensidade then pctOf base 25 else 0)
  | none => 0

theorem majoracaoN7_literal_nula (w l : Bool) :
    majoracaoN7Literal w l = 0 ∧ (apoioB 7200 true true - apoioB 7200 false false = 2500000) := by
  cases w <;> cases l <;> decide

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 8 (vigor 2026-10-17). Rates and ceilings may be exceeded only
exceptionally, on a reasoned proposal of Turismo de Portugal, for grade 5, by authorisation of the tourism minister,
within the art. 20 aid ceilings (`dentroLimitesArt20`). -/
def podeExcederLimites (grau : Nat) (propostaFundamentada autorizacaoMinistro dentroLimitesArt20 : Bool) : Bool :=
  decide (grau = 5) && propostaFundamentada && autorizacaoMinistro && dentroLimitesArt20

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 1 (vigor 2026-10-17). Non-repayable; not cumulative with other
Turismo de Portugal support; one event only, not for later editions. -/
def apoioAdmissivel (outroApoioTP paraEdicaoPosterior : Bool) : Bool := !outroApoioTP && !paraEdicaoPosterior

/-- Source: Portaria 101/2023 [anexo] art. 11 n.º 9 (vigor 2026-10-17). Type c) plan: each event gets the n.º 2 rate
on its eligible investment (by its grade); the plan total is capped at € 500 000 per managing entity. -/
def apoioPlanoRegional (eventos : List (Cents × Nat)) : Cents :=
  min 50000000 ((eventos.map (fun e => e.1 * taxaA e.2 / 100000)).foldl (· + ·) 0)

/-! ## Art. 14 — analysis -/

/-- Source: Portaria 101/2023 [anexo] art. 14 n.º 1 (vigor 2026-10-17). Analysis within 30 consecutive days of the
application. -/
def prazoAnalise (cand : Date) : Date := cand.addDays 30

/-- Source: Portaria 101/2023 [anexo] art. 14 n.º 2 (vigor 2026-10-17). Clarifications are due within 10 working days
of notification; no answer by then makes the application lapse. -/
def candidaturaCaduca (isWorkingDay : Date → Bool) (notificacao hoje : Date) (respondeu : Bool) : Bool :=
  !respondeu && !dentroDeDiasUteis (porData isWorkingDay) notificacao 10 hoje

/-- Source: Portaria 101/2023 [anexo] art. 14 n.º 6 (vigor 2026-10-17). Final decision by Turismo de Portugal,
except in the art. 11 n.º 8 cases (tourism minister). -/
inductive Decisor where | turismoDePortugal | membroGoverno deriving DecidableEq, Repr

def decisor (casoExcecionalArt11n8 : Bool) : Decisor :=
  if casoExcecionalArt11n8 then .membroGoverno else .turismoDePortugal

/-! ## Art. 15 — acceptance -/

/-- Source: Portaria 101/2023 [anexo] art. 15 n.º 2 (vigor 2026-10-17). The right lapses if the Termo de Aceitação
is not accepted, for reasons imputable to the beneficiary, within 20 working days of notification of the award. -/
def direitoCaducaTermo (isWorkingDay : Date → Bool) (notificacao hoje : Date) (aceite imputavel : Bool) : Bool :=
  !aceite && imputavel && !dentroDeDiasUteis (porData isWorkingDay) notificacao 20 hoje

/-- Source: Portaria 101/2023 [anexo] art. 15 n.º 3 (vigor 2026-10-17). Type c): managing entities must contract with
final beneficiaries within 20 working days of formalisation with Turismo de Portugal, or the right lapses. -/
def direitoCaducaPlano (isWorkingDay : Date → Bool) (formalizacao hoje : Date) (contratualizado : Bool) : Bool :=
  !contratualizado && !dentroDeDiasUteis (porData isWorkingDay) formalizacao 20 hoje

/-! ## Art. 16 — revocation -/

/-- Source: Portaria 101/2023 [anexo] art. 16 n.º 1 (vigor 2026-10-17). Revocation possible on a breach of any
obligation or award premise, imputable to the beneficiary. -/
def podeRevogar (incumprimento imputavel : Bool) : Bool := incumprimento && imputavel

/-- Source: Portaria 101/2023 [anexo] art. 16 n.º 2 (vigor 2026-10-17). Refund of the support received plus default
interest at the legal rate (computed amount is an input). -/
def montanteDevolver (recebido jurosMora : Cents) : Cents := recebido + jurosMora

/-- Source: Portaria 101/2023 [anexo] art. 16 n.º 2 (vigor 2026-10-17). The refund is made by the
last of the 60 working days after the notification. -/
def devolucaoEmPrazo (isWorkingDay : Date → Bool) (notificacao pagamento : Date) : Bool :=
  dentroDeDiasUteis (porData isWorkingDay) notificacao 60 pagamento

/-- Source: Portaria 101/2023 [anexo] art. 16 n.º 3 (vigor 2026-10-17). Managing entities pass to Turismo de Portugal
what they recover from final beneficiaries. -/
def transferirParaTP (recuperado : Cents) : Cents := recuperado

/-! ## Art. 17 — payments -/

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 1 (vigor 2026-10-17). Tranches: 1.1 (type a)) and 1.3.2 (final
beneficiaries of type c)): 50 % at signature/contract, 25 % more on request with expenses justified, remainder on
completion; 1.2 (type b)): 50 % then remainder. Returns (first, second, final). -/
def tranches (t : EventType) (total : Cents) (pedeAdicional : Bool) : Cents × Cents × Cents :=
  let p1 := pctOf total 50
  let p2 := if t != .associativo && pedeAdicional then pctOf total 25 else 0
  (p1, p2, total - p1 - p2)

theorem tranches_somam (t : EventType) (total : Cents) (b : Bool) :
    let r := tranches t total b; r.1 + r.2.1 + r.2.2 = total := by
  simp only [tranches, Cents] at *; split <;> omega

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 1 (vigor 2026-10-17). 1.3.1 b): further transfers to a managing
entity need proof that at least 80 % of the amount previously transferred reached final beneficiaries; at most two
further tranches. -/
def libertacaoAdicionalPlano (transferidoAnterior libertadoBeneficiarios : Cents) (parcelasJa : Nat) : Bool :=
  decide (libertadoBeneficiarios * 100 ≥ 80 * transferidoAnterior) && decide (parcelasJa < 2)

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 1 (vigor 2026-10-17). 1.3.1 c): final report on the year-`ano` plan
due by 30 April of the following year. -/
def prazoRelatorioPlano (ano : Nat) : Date := ⟨ano + 1, 4, 30⟩

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 4 (vigor 2026-10-17). "Receita líquida positiva"
in the order of the words: total cost minus the sum of revenues (ticketing, broadcasting rights,
sponsorship, other financial support). -/
def receitaLiquidaLiteral (custoTotal receitas : Cents) : Cents := custoTotal - receitas

/-- The other reading of art. 17 n.º 4, revenue minus cost: «receita líquida positiva» suggests it.
-/
def receitaLiquidaEconomica (custoTotal receitas : Cents) : Cents := receitas - custoTotal

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 3 (vigor 2026-10-17). Types a) and c): at closure, reduce by 10 % of
positive net revenue, at most 50 % of the amount awarded. Parametrised by the net-revenue reading. -/
def reducao (liq : Cents) (atribuido : Cents) : Cents :=
  if liq > 0 then min (pctOf liq 10) (pctOf atribuido 50) else 0

/-- Finding that depends on the reading: if art. 17 n.º 4 is cost − revenue, a profitable event
(revenue ≥ cost) is never reduced. If it is revenue − cost, there is no defect. -/
theorem reducao_literal_nula_se_lucro (c r a : Int) (h : r ≥ c) :
    reducao (receitaLiquidaLiteral c r) a = 0 := by
  unfold reducao receitaLiquidaLiteral; simp only [Cents] at *; rw [if_neg (by omega)]

/-- …while, on the same cost − revenue reading, a loss-making event is reduced. -/
theorem reducao_literal_positiva_se_prejuizo (c r a : Int) (h : c ≥ r + 10) (ha : a ≥ 2) :
    reducao (receitaLiquidaLiteral c r) a > 0 := by
  unfold reducao receitaLiquidaLiteral pctOf
  simp only [Cents] at *
  rw [if_pos (by omega)]
  have h1 : (c - r) * 10 / 100 ≥ 1 := by omega
  have h2 : a * 50 / 100 ≥ 1 := by omega
  omega

/-- The two readings never both reduce the same event. -/
theorem reducao_leituras_opostas (c r a : Int) :
    reducao (receitaLiquidaLiteral c r) a = 0 ∨ reducao (receitaLiquidaEconomica c r) a = 0 := by
  unfold reducao receitaLiquidaLiteral receitaLiquidaEconomica
  simp only [Cents] at *
  by_cases h : c - r > 0
  · right; rw [if_neg (by omega)]
  · left; rw [if_neg h]

/-- Outcome of the art. 17 n.º 5 revision for type b). -/
inductive Revisao where
  | novoApoio (v : Cents)   -- support recomputed
  | mantido                 -- no change
  | resolucao               -- resolution of the Termo (art. 16)
  deriving DecidableEq, Repr

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 5 (vigor 2026-10-17). a) more stays than estimated
→ matrix on registered stays (subject to budget); b) i) below 90 % of the estimate and above the
minimum → matrix on registered stays; ii) below the minimum → resolution. Every other case, the
exact minimum included, gives `.mantido`: that is the default of the model. -/
def revisaoDormidas (estimadas registadas : Nat) (disponibilidadeOrcamental : Bool) : Revisao :=
  if registadas > estimadas then
    (if disponibilidadeOrcamental then .novoApoio (matrizDormidas registadas) else .mantido)
  else if registadas * 10 < 9 * estimadas ∧ registadas > dormidasMinimas then .novoApoio (matrizDormidas registadas)
  else if registadas < dormidasMinimas then .resolucao
  else .mantido

/-- Finding: neither b) i) nor b) ii) of art. 17 n.º 5 includes exactly the minimum of 50 registered
stays; 51 fall in i) and 49 in ii). The support does not stay intact at 50: the body of n.º 5 orders
the revision and the matrix has a value for 50; `.mantido` is only the default of the model. -/
theorem revisao_lacuna_no_minimo :
    revisaoDormidas 7200 50 true = .mantido ∧ matrizDormidas 7200 = 5000000 ∧
    revisaoDormidas 7200 51 true = .novoApoio 500000 ∧
    revisaoDormidas 7200 49 true = .resolucao := by decide

/-- Source: Portaria 101/2023 [anexo] art. 17 n.º 6 (vigor 2026-10-17). Refunds due to the n.º 5 b) revision within
60 working days of notification. -/
def devolucaoRevisaoEmPrazo (isWorkingDay : Date → Bool) (notificacao pagamento : Date) : Bool :=
  dentroDeDiasUteis (porData isWorkingDay) notificacao 60 pagamento

/-- With the national holidays, each period ends on a Friday. On Saturday the application or the
right has lapsed, and the refund is late. -/
example :
    let util := fun t : Date => calendario.biz t.toDays
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (candidaturaCaduca util ⟨2026, 1, 9⟩ · false) =
      [false, true] ∧
    [⟨2026, 2, 6⟩, ⟨2026, 2, 7⟩].map (direitoCaducaTermo util ⟨2026, 1, 9⟩ · false true) =
      [false, true] ∧
    [⟨2026, 2, 6⟩, ⟨2026, 2, 7⟩].map (direitoCaducaPlano util ⟨2026, 1, 9⟩ · false) =
      [false, true] ∧
    [⟨2026, 4, 10⟩, ⟨2026, 4, 11⟩].map (devolucaoEmPrazo util ⟨2026, 1, 15⟩) = [true, false] ∧
    [⟨2026, 4, 10⟩, ⟨2026, 4, 11⟩].map (devolucaoRevisaoEmPrazo util ⟨2026, 1, 15⟩) =
      [true, false] := by
  decide +kernel

end Law.Acts.Portaria_101_2023.P007
