import Law.Common
import Law.Prazos.Counting

/-!
# RGICSF (DL 298/1992), batch 003: additional own funds, recovery plans, intragroup support, joint decisions, buffers

## Articles formalized
116.º-D (additional own funds requirement: triggers, level, quality, no double use), 116.º-I (review of the recovery
plan), 116.º-J (simplified obligations and their exclusions), 116.º-K (assessment of the plan), 116.º-O (group plan:
joint and individual decisions), 116.º-R (authorisation of intragroup support agreements), 116.º-X (opposition to the
support), 116.º-AE (review of internal methods), 116.º-AH (publication), 120.º (information duties), 132.º-D
(intermediate EU parent undertaking), 135.º-C (joint decisions on capital and liquidity), 138.º-D (conservation
buffer), 138.º-G and 138.º-H (countercyclical buffer rate and when it applies).

## Modelling choices and readings
* Money is in cents and rates in milli-percent, the units of `Law.Common`, written `Int`.
  Judgments of the Banco de Portugal (BdP) are named `Bool` inputs. Periods in months end on the corresponding day (`Law.Prazos.addMonths`); periods in days are continuous
  (12.º-A n.º 1) unless the text says "dias úteis", counted with `Law.Prazos.addC` for any
  business-day calendar.
* The end of a period for an act (116.º-K n.ºs 1, 5 and 7; 116.º-O n.ºs 3, 5, 6 and 8; 116.º-R
  n.ºs 3 and 8; 116.º-X n.º 6; 135.º-C n.º 2) moves from a Sunday or holiday to the next open day
  (`fimPrazo`, Código Civil 279 e)), for any calendar `C`; suspended days are added first. The
  period that the BdP fixes under 116.º-K n.º 6 enters as its last day.
* The intervals between reviews, evaluations, updates and publications (116.º-I, 116.º-AE, 116.º-AH,
  135.º-C n.º 11, 138.º-G), the five years of 120.º n.º 6 and the 12 months after which a rate
  applies (138.º-H) are not periods for an act, and do not move.
* 116.º-D n.º 3 compares "os montantes, os tipos e a distribuição de capital" with the Union requirements. Amounts are
  compared as numbers; a higher demand as to types or distribution is a `Bool`. Either is enough.
* 116.º-D n.º 10 b): "dos fundos próprios de nível 1 a que se refere a alínea anterior" is read in two ways
  (`LeituraT1`): the tier 1 actually used for the requirement, or only the three quarters that a) makes compulsory.
* 116.º-I n.º 1 a): the yearly review gives way to the longer interval that the BdP sets when it
  reduces the frequency of review under 116.º-J n.º 1 b). The events of b) and c) still require a
  review.
* 116.º-K n.º 8: days on which information is pending or a determination is unmet are skipped, each counted once. From
  which day a determination counts as unmet is left to the input.
* 116.º-O n.º 8 and 116.º-R n.º 8 ("no prazo de um mês") do not say what starts the month; we count it from the
  submission to the European Banking Authority (EBA). A decision of the EBA after that month does not bind.
* 116.º-O n.º 5: the individual decision is due "no prazo de quatro meses a contar da data de apresentação do plano",
  the same period n.º 3 gives for the joint decision. Whether the joint decision can be held to be missing before the
  period ends is an input (`falhaConstatada`). If the BdP is still waiting for the EBA when the
  four months end (n.ºs 7 and 8), the text sets no last day for its decision.
* 116.º-R n.ºs 6 and 9: only as consolidating supervisor does the BdP decide alone. As supervisor
  of a subsidiary it takes part in the joint decision and may submit the dispute to the EBA.
* 116.º-X n.º 7: a decision taken after the five business days does not undo the right to provide the support.
* 120.º n.º 6: the text gives no start for the five years; the start date is an input. 120.º n.º 3 speaks of "os aspetos
  mencionados no número anterior", but they are listed in n.º 1; it is read as a reference to n.º 1.
* 138.º-G n.º 3 does not repeat the 0,25 % grid of n.º 2; above 2,5 % we apply none.
* 138.º-H says nothing on when a reduction takes effect; the model returns `none`.

## Findings
* `conjunta_orientacoes_sem_forma`: 135.º-C n.º 2 e) requires written form, grounds and transmission to the parent "para
  efeitos das alíneas a), b) e c) do número anterior", leaving out d) (guidance on additional own funds), although
  n.º 2 c) gives d) its own deadline and n.º 7 requires a reasoned document when the same matter is decided without
  agreement. Depends on reading the list in e) as closed.
* `art135C_espera_sem_termo`, against `fallback_um_mes`: 135.º-C n.º 6 makes the consolidating supervisor wait for the
  EBA ("deve aguardar pela decisão adotada") with no end, while 116.º-O n.º 8 and 116.º-R n.º 8 free the BdP after one
  month. Depends on n.º 6 being read alone; a time limit in Regulation (EU) 1093/2010 is outside this text.
* `individual_consolidada_fora_de_prazo`: in 116.º-O n.º 5, if a joint decision is missing only when its four months
  have run, the individual decision, due in the same four months, is always late. It disappears if the lack of a
  joint decision can be established earlier.
* `troca_T2_por_AT1`: in 116.º-D n.º 10, if b) is measured on the tier 1 actually used, replacing tier 2 by
  additional tier 1 (better capital) can turn compliance into breach. It disappears under the other reading.

## Other results
`leituras_T1`: the two readings of 116.º-D n.º 10 b) differ exactly when additional tier 1 exceeds one third of CET1.
`exclusao_c_autonoma`: the 20 % of GDP test of 116.º-J n.º 2 c) adds to the 30 000 M€ test only if GDP is below
150 000 M€. `dispensa_apesar_de_excluida`: 116.º-J n.º 2 limits n.º 1 only, so size does not bar the waiver of n.º 4.
`pedido_redundante`: 116.º-I n.º 1 d) adds no case to b) and c). `prazo_fixado_superior_a_um_mes`: a period of more than
one month fixed under 116.º-K n.º 6 does not help the institution, because of n.º 7.

## Left out
116.º-D n.º 4 as a method of evaluation; 116.º-K n.ºs 2, 3, 9, 116.º-O n.ºs 1, 2, 4, 116.º-R n.ºs 4, 5, 10, 116.º-X n.º 5
and 116.º-AE n.ºs 2, 4, 8, 9, 10 (consultation, cooperation, criteria and encouragement without a decidable result);
powers to issue avisos (116.º-I n.º 2, 116.º-J n.º 5, 120.º n.ºs 2 and 11); 120.º n.ºs 4, 7 and 10 (optional powers);
135.º-C n.ºs 8 and 10 (regard for the EBA opinion, binding force); the qualitative elements of 138.º-G n.º 1.
-/

namespace Law.Acts.DL_298_1992.P003

open Law Law.Prazos

/-- End of a period for an act whose last day is `ultimo` (a day number): that day or, if it is a
Sunday or holiday, the next open day.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazo (C : Cal) (ultimo : Nat) : Nat := roll (ccOpen C) ultimo

/-- The same for a period whose last day is the date `ultimo`.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazoData (C : Cal) (ultimo : Date) : Date := Date.ofDays (fimPrazo C ultimo.toDays)

/-! ## 116.º-D — additional own funds requirement -/

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 4, 5, 6 (vigor 2022-12-10). A risk, or element of risk, of one institution,
as evaluated by the BdP. -/
structure Risco where
  /-- n.º 6: identified as significant. -/
  significativo : Bool
  /-- n.º 4 a): expressly excluded from, or not expressly covered by, the Union requirements. -/
  excluidoOuNaoAbrangido : Bool
  /-- n.º 4 b): likely to be underestimated although those requirements are met. -/
  suscetivelDeSubestimacao : Bool
  /-- n.º 5: subject to transitional or grandfathering provisions. -/
  regimeTransitorio : Bool
  /-- n.º 6: not covered, or insufficiently covered, by those requirements. -/
  coberturaInsuficiente : Bool

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 4, 5 (vigor 2022-12-10). Risks that the evaluation includes expressly: a), or b)
unless transitional provisions apply to the risk. -/
def Risco.avaliado (r : Risco) : Bool :=
  r.excluidoOuNaoAbrangido || (r.suscetivelDeSubestimacao && !r.regimeTransitorio)

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 6 (vigor 2022-12-10). Capital is adequate only if it covers every risk found
significant in the evaluation that the Union requirements do not cover sufficiently. `cobre` says which risks it covers. -/
def capitalAdequadoCobre (riscos : List Risco) (cobre : Risco → Bool) : Bool :=
  riscos.all fun r => !(r.significativo && r.avaliado && r.coberturaInsuficiente) || cobre r

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 7 (vigor 2022-12-10). Interest rate risk outside the trading book may be found
significant at least in the cases of 116.º-B n.º 11 (`casoN11`), or in another case the BdP identifies, unless its management is
adequate and the institution is not excessively exposed. -/
def riscoTaxaJuroPodeSerSignificativo (casoN11 outroCaso gestaoAdequada expostaEmExcesso : Bool) : Bool :=
  (casoN11 || outroCaso) && !(gestaoAdequada && !expostaEmExcesso)

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 3 (vigor 2022-12-10). Risks are not (sufficiently) covered when the capital the
BdP considers adequate is above the Union requirements, in amount or in types and distribution. -/
def riscosInsuficientementeCobertos (adequado exigidoUE : Int) (tiposOuDistribuicaoSuperiores : Bool) : Bool :=
  decide (exigidoUE < adequado) || tiposOuDistribuicaoSuperiores

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 1 a) to f) (vigor 2022-12-10). What the BdP determined. -/
structure Determinacoes where
  /-- a), through n.º 3: adequate capital, Union requirements, and higher demand as to types or distribution. -/
  adequado : Int
  exigidoUE : Int
  tiposOuDistribuicaoSuperiores : Bool
  /-- b): breach of the control, internal capital or large exposures requirements … -/
  incumpreControloOuGrandesRiscos : Bool
  /-- … and other supervisory measures are unlikely to secure compliance in an adequate period. -/
  outrasMedidasProvavelmenteInsuficientes : Bool
  /-- c): prudent valuation adjustments of the trading book considered insufficient. -/
  ajustamentosInsuficientes : Bool
  /-- d): breach of internal method requirements likely to lead to inadequate own funds requirements. -/
  metodosInternosInadequados : Bool
  /-- e): repeated breach of the guidance on additional own funds. -/
  incumprimentoReiteradoOrientacoes : Bool
  /-- f): other specific situations raising significant supervisory concerns. -/
  outrasPreocupacoesSignificativas : Bool

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 1, 2 (vigor 2022-12-10). The BdP imposes the requirement if one of a) to f) is
determined; it may do so only to cover risks the institution runs individually because of its activity (`riscosIndividuais`). -/
def impoeRequisito (d : Determinacoes) (riscosIndividuais : Bool) : Bool :=
  riscosIndividuais &&
    (riscosInsuficientementeCobertos d.adequado d.exigidoUE d.tiposOuDistribuicaoSuperiores ||
     (d.incumpreControloOuGrandesRiscos && d.outrasMedidasProvavelmenteInsuficientes) ||
     d.ajustamentosInsuficientes || d.metodosInternosInadequados || d.incumprimentoReiteradoOrientacoes ||
     d.outrasPreocupacoesSignificativas)

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 8, 9 (vigor 2022-12-10). The two kinds of risk an additional requirement covers. -/
inductive RiscoCoberto
  /-- n.º 8: risks other than excessive leverage. -/
  | outros
  /-- n.º 9: excessive leverage not sufficiently covered by the leverage ratio requirement. -/
  | alavancagem

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 8, 9 (vigor 2022-12-10). Level of the requirement: adequate capital minus the
requirements of CRR parts III and IV and chapter 2 of Regulation (EU) 2017/2402 (n.º 8), or of CRR parts III and VII (n.º 9). -/
def nivelRequisito (k : RiscoCoberto) (adequado partesIIIeIVeTitularizacao partesIIIeVII : Int) : Int :=
  match k with
  | .outros => adequado - partesIIIeIVeTitularizacao
  | .alavancagem => adequado - partesIIIeVII

/-- Own funds by quality, in cents: common equity tier 1, additional tier 1, tier 2. -/
structure Fundos where
  cet1 : Int
  at1 : Int
  t2 : Int
  deriving DecidableEq

def Fundos.t1 (f : Fundos) : Int := f.cet1 + f.at1
def Fundos.total (f : Fundos) : Int := f.cet1 + f.at1 + f.t2
def Fundos.soma (f g : Fundos) : Fundos := ⟨f.cet1 + g.cet1, f.at1 + g.at1, f.t2 + g.t2⟩

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 10 b) (vigor 2022-12-10). Base of the three quarters of common equity tier 1. -/
inductive LeituraT1
  /-- All the tier 1 used to meet the requirement. -/
  | t1Utilizado
  /-- Only the three quarters of the requirement that a) reserves to tier 1. -/
  | t1Minimo

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 10 (vigor 2022-12-10). Quality of the funds `f` that meet a requirement `req` for
risks other than leverage: at least 3/4 of `req` in tier 1, and at least 3/4 of that tier 1 in common equity tier 1. -/
def qualidadeOutros (l : LeituraT1) (req : Int) (f : Fundos) : Prop :=
  req ≤ f.total ∧ 3 * req ≤ 4 * f.t1 ∧
  match l with
  | .t1Utilizado => 3 * f.t1 ≤ 4 * f.cet1
  | .t1Minimo => 9 * req ≤ 16 * f.cet1

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 11 (vigor 2022-12-10). The requirement for excessive leverage is met with tier 1. -/
def qualidadeAlavancagem (req : Int) (f : Fundos) : Prop := req ≤ f.t1

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 12 (vigor 2022-12-10). When necessary in the specific circumstances of the
institution, the BdP may demand larger amounts of tier 1 or common equity tier 1. `none` when it has not. -/
def parcelaSuperior (exigencia : Option (Int × Int)) (f : Fundos) : Prop :=
  match exigencia with
  | none => True
  | some (minT1, minCET1) => minT1 ≤ f.t1 ∧ minCET1 ≤ f.cet1

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 13, 14 (vigor 2022-12-10). Own funds already used for the elements that exclude reuse. -/
structure Utilizacoes where
  /-- n.º 13 a): CRR 92.º n.º 1 a), b), c). -/
  racios92abc : Fundos
  /-- n.º 13 b): combined buffer requirement. -/
  reservas : Fundos
  /-- n.º 13 c): guidance on risks other than excessive leverage. -/
  orientacoesOutros : Fundos
  /-- n.º 14 a): leverage ratio requirement, CRR 92.º n.º 1 d). -/
  racioAlavancagem : Fundos
  /-- n.º 14 b): leverage ratio buffer, CRR 92.º n.º 1-A. -/
  reservaAlavancagem : Fundos
  /-- n.º 14 c): guidance on excessive leverage. -/
  orientacoesAlavancagem : Fundos

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 13, 14 (vigor 2022-12-10). Funds that may not also serve the requirement. -/
def excluidos (k : RiscoCoberto) (u : Utilizacoes) : Fundos :=
  match k with
  | .outros => (u.racios92abc.soma u.reservas).soma u.orientacoesOutros
  | .alavancagem => (u.racioAlavancagem.soma u.reservaAlavancagem).soma u.orientacoesAlavancagem

/-- `f` can be taken, category by category, from the funds held once `usados` are set aside. -/
def disponivel (detidos usados f : Fundos) : Prop :=
  0 ≤ f.cet1 ∧ 0 ≤ f.at1 ∧ 0 ≤ f.t2 ∧
  usados.cet1 + f.cet1 ≤ detidos.cet1 ∧ usados.at1 + f.at1 ≤ detidos.at1 ∧ usados.t2 + f.t2 ≤ detidos.t2

/-- Source: DL 298/1992 [corpo] art. 116-D n.ºs 10 to 14 (vigor 2022-12-10). The funds `f` meet the additional requirement `req`:
right quality, any larger share demanded, and no use of funds already serving the listed elements. -/
def cumpreRequisitoAdicional (l : LeituraT1) (k : RiscoCoberto) (req : Int) (exigencia : Option (Int × Int))
    (detidos : Fundos) (u : Utilizacoes) (f : Fundos) : Prop :=
  (match k with
   | .outros => qualidadeOutros l req f
   | .alavancagem => qualidadeAlavancagem req f) ∧
  parcelaSuperior exigencia f ∧ disponivel detidos (excluidos k u) f

/-- Source: DL 298/1992 [corpo] art. 116-D n.º 15 (vigor 2022-12-10). Formal validity of the decision: written, with a clear global
evaluation, and, when based on n.º 1 e), a specific explanation of why guidance stopped being enough. -/
def decisaoFundamentada (escrita avaliacaoGlobalClara baseadaNaAlineaE explicaInsuficienciaOrientacoes : Bool) : Bool :=
  escrita && avaliacaoGlobalClara && (!baseadaNaAlineaE || explicaInsuficienciaOrientacoes)

/-- The reading on the tier 1 actually used is the other one plus a cap: additional tier 1 of at most one third of CET1. -/
theorem leituras_T1 (req : Int) (f : Fundos) :
    qualidadeOutros .t1Utilizado req f ↔ qualidadeOutros .t1Minimo req f ∧ 3 * f.at1 ≤ f.cet1 := by
  simp only [qualidadeOutros, Fundos.t1, Fundos.total]; omega

/-- Reading on the tier 1 actually used: for every requirement `16 k`, funds of 9/3/4 comply, but replacing the tier 2 by
additional tier 1 (9/7/0) breaks compliance. On the compulsory tier 1 only, both comply. -/
theorem troca_T2_por_AT1 (k : Int) (hk : 0 < k) :
    qualidadeOutros .t1Utilizado (16 * k) ⟨9 * k, 3 * k, 4 * k⟩ ∧
    ¬ qualidadeOutros .t1Utilizado (16 * k) ⟨9 * k, 7 * k, 0⟩ ∧
    qualidadeOutros .t1Minimo (16 * k) ⟨9 * k, 7 * k, 0⟩ := by
  simp only [qualidadeOutros, Fundos.t1, Fundos.total]; omega

/-- The lists of n.ºs 13 and 14 do not name each other's requirement: the same common equity tier 1 can meet an additional
requirement for leverage and one of the same amount for other risks. -/
theorem mesmo_cet1_nos_dois_requisitos (l : LeituraT1) (req : Int) (h : 0 ≤ req) (u : Utilizacoes)
    (h13 : excluidos .outros u = ⟨0, 0, 0⟩) (h14 : excluidos .alavancagem u = ⟨0, 0, 0⟩) :
    cumpreRequisitoAdicional l .outros req none ⟨req, 0, 0⟩ u ⟨req, 0, 0⟩ ∧
    cumpreRequisitoAdicional l .alavancagem req none ⟨req, 0, 0⟩ u ⟨req, 0, 0⟩ := by
  cases l <;>
    simp [cumpreRequisitoAdicional, qualidadeOutros, qualidadeAlavancagem, parcelaSuperior, disponivel,
      Fundos.t1, Fundos.total, h13, h14] <;> omega

/-! ## 116.º-I — review of the individual recovery plan -/

/-- Source: DL 298/1992 [corpo] art. 116-I n.º 1 (vigor 2022-12-10). Facts since the last review. -/
structure FactosRevisao where
  /-- b): event in the legal, operational, business or financial situation with a relevant impact on the plan. -/
  eventoRelevante : Bool
  /-- c): change in the assumptions of the plan with a relevant impact on it. -/
  alteracaoPressupostos : Bool
  /-- d): request of the BdP. -/
  pedidoBdP : Bool

/-- Source: DL 298/1992 [corpo] art. 116-I n.º 1 a), art. 116-J n.º 1 b) (vigor 2022-12-10).
Longest interval between reviews, in months: one year, or the longer one that the BdP set when it
reduced the frequency of review (`reducao`; `none` when it did not). -/
def intervaloMaximoRevisao (reducao : Option Nat) : Nat := max 12 (reducao.getD 12)

/-- Source: DL 298/1992 [corpo] art. 116-I n.º 1 a) to d) (vigor 2022-12-10). The institution must
review the plan: when the interval of a) ends, or after a fact of b) or c), or on a request of the
BdP founded on b) or c). -/
def revisaoDevida (reducao : Option Nat) (ultima hoje : Date) (f : FactosRevisao) : Bool :=
  decide (addMonths ultima (intervaloMaximoRevisao reducao) ≤ hoje) ||
    f.eventoRelevante || f.alteracaoPressupostos ||
    (f.pedidoBdP && (f.eventoRelevante || f.alteracaoPressupostos))

/-- Source: DL 298/1992 [corpo] art. 116-I n.º 1 (vigor 2022-12-10). A review leads to an update only if necessary. -/
def atualizacaoDevida (reducao : Option Nat) (ultima hoje : Date) (f : FactosRevisao)
    (necessaria : Bool) : Bool :=
  revisaoDevida reducao ultima hoje f && necessaria

/-- A request "com fundamento nas alíneas b) ou c)" never creates a duty to review that b) or c) did not already create. -/
theorem pedido_redundante (reducao : Option Nat) (ultima hoje : Date) (f : FactosRevisao) :
    revisaoDevida reducao ultima hoje f =
      revisaoDevida reducao ultima hoje { f with pedidoBdP := false } := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> simp [revisaoDevida]

/-- A frequency reduced to two years postpones the yearly review, not the one due to an event. -/
theorem reducao_adia_so_a_revisao_periodica :
    revisaoDevida none ⟨2023, 1, 10⟩ ⟨2024, 1, 10⟩ ⟨false, false, false⟩ = true ∧
    revisaoDevida (some 24) ⟨2023, 1, 10⟩ ⟨2024, 1, 10⟩ ⟨false, false, false⟩ = false ∧
    revisaoDevida (some 24) ⟨2023, 1, 10⟩ ⟨2024, 1, 10⟩ ⟨true, false, false⟩ = true := by
  decide

/-! ## 116.º-J — simplified obligations -/

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 1 a), b), c) (vigor 2022-12-10). Simplifications the BdP may grant. -/
inductive Simplificacao
  | planoSimplificado | menorFrequenciaRevisao | elementosEConteudo

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 2 b) (vigor 2022-12-10). Total assets above 30 000 000 000 €. -/
def excluidaB (ativo : Int) : Prop := 3000000000000 < ativo

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 2 c) (vigor 2022-12-10). Total assets above 20 % of GDP (`pib`), unless they are
below 5 000 000 000 €. -/
def excluidaC (ativo pib : Int) : Prop := pib < 5 * ativo ∧ ¬ ativo < 500000000000

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 2 (vigor 2022-12-10). Institutions that cannot have simplified obligations:
significant under Regulation (EU) 1024/2013, 6.º n.º 4, or b), or c). -/
def excluidaSimplificacao (significativa : Bool) (ativo pib : Int) : Prop :=
  significativa = true ∨ excluidaB ativo ∨ excluidaC ativo pib

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 3 a) to h) (vigor 2022-12-10). Criteria the BdP takes into account. -/
inductive Criterio
  | naturezaJuridica | estruturaAcionista | servicosInvestimento | sistemaProtecaoInstitucional
  | dimensaoImportanciaSistemica | perfilRiscoModeloNegocio | ambitoSubstituibilidadeComplexidade | interligacao

/-- Source: DL 298/1992 [corpo] art. 116-J n.ºs 1, 2, 3 (vigor 2022-12-10). The BdP may grant any of the simplifications of n.º 1 to
an institution outside n.º 2, after weighing every criterion of n.º 3 and the potential impact of its insolvency. -/
def podeSimplificar (significativa : Bool) (ativo pib : Int) (ponderado : Criterio → Bool)
    (impactoInsolvenciaPonderado : Bool) : Prop :=
  ¬ excluidaSimplificacao significativa ativo pib ∧ (∀ c, ponderado c = true) ∧ impactoInsolvenciaPonderado = true

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 4 (vigor 2022-12-10). Institutions permanently affiliated to a central body may be
exempted, by regulation, from presenting a plan; the central body presents it. -/
def podeDispensarPlano (associadaOrganismoCentral porRegulamento organismoCentralApresenta : Bool) : Bool :=
  associadaOrganismoCentral && porRegulamento && organismoCentralApresenta

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 6 (vigor 2022-12-10). The BdP may revoke, on any day, a decision in force that applies
simplified obligations (n.º 1) or the waiver (n.º 4); no period or condition limits it. -/
def podeRevogar (decisaoN1EmVigor dispensaN4EmVigor : Bool) (_hoje : Date) : Bool := decisaoN1EmVigor || dispensaN4EmVigor

/-- Source: DL 298/1992 [corpo] art. 116-J n.º 7 (vigor 2022-12-10). The BdP informs the EBA of decisions taken under n.ºs 1 or 4. -/
def deveInformarABE (decisaoN1 decisaoN4 : Bool) : Bool := decisaoN1 || decisaoN4

/-- The GDP test of c) excludes an institution that b) does not exclude only if GDP is below 150 000 000 000 €. -/
theorem exclusao_c_autonoma (pib : Int) :
    (∃ ativo, excluidaC ativo pib ∧ ¬ excluidaB ativo) ↔ pib < 15000000000000 := by
  constructor
  · rintro ⟨a, h1, h2⟩; simp only [excluidaC, excluidaB] at h1 h2; omega
  · intro h; refine ⟨3000000000000, ?_⟩; simp only [excluidaC, excluidaB]; omega

/-- "O disposto no número anterior" in n.º 2 reaches only n.º 1: an institution barred from simplified obligations, whatever its
size, can still be exempted from presenting a plan if it is affiliated to a central body that presents one. -/
theorem dispensa_apesar_de_excluida (ativo pib : Int) (p : Criterio → Bool) (i : Bool) :
    ¬ podeSimplificar true ativo pib p i ∧ podeDispensarPlano true true true = true := by
  simp [podeSimplificar, excluidaSimplificacao, podeDispensarPlano]

/-! ## 116.º-K — assessment of the recovery plan -/

/-- Number of suspended days among the days after `ini` up to and including `fim`. -/
def diasSuspensos (suspenso : Nat → Bool) (ini fim : Nat) : Nat :=
  ((List.range (fim - ini)).filter fun i => suspenso (ini + 1 + i)).length

/-- The six months to assess the plan, from its presentation, have run out on `hoje`. Days (as
`Date.toDays`) on which complementary information asked under n.º 4 is missing, or a determination
under n.ºs 5 or 6 is not complied with, do not count.

Source: DL 298/1992 [corpo] art. 116-K n.ºs 1, 4, 5, 6, 8 (vigor 2022-12-10); DL 47344/1966 [anexo]
art. 279 c), e) (vigor 1900-01-01). -/
def prazoAvaliacaoEsgotado (C : Cal) (apresentacao hoje : Date)
    (informacaoEmFalta determinacaoPorCumprir : Nat → Bool) : Prop :=
  let suspensos := diasSuspensos (fun d => informacaoEmFalta d || determinacaoPorCumprir d)
    apresentacao.toDays hoje.toDays
  fimPrazo C ((addMonths apresentacao 6).toDays + suspensos) < hoje.toDays

/-- Source: DL 298/1992 [corpo] art. 116-K n.º 1 (vigor 2022-12-10). The plan passes: it is lawful and can be expected a) to keep or
restore the viability of the institution or group and b) to be executed quickly and effectively without significant adverse effects. -/
def planoAprovado (legal mantemOuRestabeleceViabilidade execucaoRapidaEficaz : Bool) : Bool :=
  legal && mantemOuRestabeleceViabilidade && execucaoRapidaEficaz

/-- If the plan has significant deficiencies or impediments, the BdP, having notified and heard the
institution, requires a revised plan. Last day to present it: two months from the determination,
plus one if the BdP approves the extension. `none` if no revised plan can be required.

Source: DL 298/1992 [corpo] art. 116-K n.º 5 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def prazoPlanoRevisto (C : Cal)
    (deficienciasSignificativas notificadaEOuvida prorrogacaoAprovada : Bool)
    (determinacao : Date) : Option Date :=
  if deficienciasSignificativas && notificadaEOuvida then
    some (fimPrazoData C (addMonths determinacao (if prorrogacaoAprovada then 3 else 2)))
  else none

/-- Source: DL 298/1992 [corpo] art. 116-K n.º 6 (vigor 2022-12-10). The BdP may require specific changes when the revised plan still has
significant deficiencies or impediments and the changes are necessary for the aim of the plan. -/
def podeDeterminarAlteracoes (planoRevistoApresentado mantemDeficiencias alteracoesNecessarias : Bool) : Bool :=
  planoRevistoApresentado && mantemDeficiencias && alteracoesNecessarias

/-- The changed plan, containing the specific changes, is in time: within the reasonable period the
BdP fixed (`termoFixado`, n.º 6) and within one month of the determination (n.º 7).

Source: DL 298/1992 [corpo] art. 116-K n.ºs 6, 7 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279
c), e) (vigor 1900-01-01). -/
def planoAlteradoConforme (C : Cal) (determinacao termoFixado apresentado : Date)
    (contemplaAlteracoes : Bool) : Prop :=
  contemplaAlteracoes = true ∧ apresentado ≤ termoFixado ∧
    apresentado ≤ fimPrazoData C (addMonths determinacao 1)

/-- A period fixed under n.º 6 that is longer than one month gives nothing: compliance is the same as with exactly one month. -/
theorem prazo_fixado_superior_a_um_mes (C : Cal) (det termo apr : Date) (c : Bool)
    (h : fimPrazoData C (addMonths det 1) ≤ termo) :
    planoAlteradoConforme C det termo apr c ↔
      planoAlteradoConforme C det (fimPrazoData C (addMonths det 1)) apr c := by
  unfold planoAlteradoConforme
  constructor
  · rintro ⟨a, _, b⟩; exact ⟨a, b, b⟩
  · rintro ⟨a, b, _⟩; exact ⟨a, Nat.le_trans b h, b⟩

/-- Information that never arrives stops the six months for good: n.º 8, unlike 12.º-A n.º 3, has no maximum. -/
theorem avaliacao_sem_limite (C : Cal) (apresentacao hoje : Date) (det : Nat → Bool)
    (h : apresentacao.toDays ≤ (addMonths apresentacao 6).toDays) :
    ¬ prazoAvaliacaoEsgotado C apresentacao hoje (fun _ => true) det := by
  have : diasSuspensos (fun _ => true) apresentacao.toDays hoje.toDays = hoje.toDays - apresentacao.toDays := by
    unfold diasSuspensos
    rw [List.filter_eq_self.mpr (by simp), List.length_range]
  simp only [prazoAvaliacaoEsgotado, Bool.true_or, this]
  have := roll_ge (ccOpen C)
    ((addMonths apresentacao 6).toDays + (hoje.toDays - apresentacao.toDays))
  unfold fimPrazo
  omega

/-! ## Joint decisions and the EBA: engine shared by 116.º-O, 116.º-R and 135.º-C -/

/-- A question submitted to the European Banking Authority, and the date of its decision if there is one so far. -/
structure Submissao where
  data : Date
  decisaoABE : Option Date

/-- Where the procedure stands. -/
inductive Passo
  /-- The period for a joint decision is running. -/
  | prazoConjunto
  /-- A joint decision was adopted. -/
  | decisaoConjunta
  /-- The authority must wait for the EBA. -/
  | aguardarABE
  /-- The authority decides in accordance with the decision of the EBA. -/
  | conformeABE
  /-- The authority takes its own decision. -/
  | individual
  deriving DecidableEq

/-- Last day for the EBA to decide a question submitted on `submissao`, after which the BdP decides:
one month.

Source: DL 298/1992 [corpo] art. 116-O n.º 8, art. 116-R n.º 8 (vigor 2022-12-10); DL 47344/1966
[anexo] art. 279 c), e) (vigor 1900-01-01). -/
def limiteABE (C : Cal) (submissao : Date) : Date := fimPrazoData C (addMonths submissao 1)

/-- State on `hoje`, with the facts known on that day. `termo` is the last day for the joint decision. A submission counts only if
made by then. `ummes` says whether the authority is freed one month after the submission if the EBA has not decided. -/
def passo (C : Cal) (ummes : Bool) (termo hoje : Date) (conjuntaAdotada : Bool)
    (s : Option Submissao) : Passo :=
  if conjuntaAdotada then .decisaoConjunta
  else
    let semABE : Passo := if termo < hoje then .individual else .prazoConjunto
    match s with
    | none => semABE
    | some q =>
      if q.data ≤ termo then
        match q.decisaoABE with
        | some d => if ummes && decide (limiteABE C q.data < d) then .individual else .conformeABE
        | none => if ummes && decide (limiteABE C q.data < hoje) then .individual else .aguardarABE
      else semABE

/-! ## 116.º-O — assessment of the group recovery plan -/

/-- Source: DL 298/1992 [corpo] art. 116-O n.ºs 3, 5, 6 (vigor 2022-12-10). Capacity in which the BdP acts. -/
inductive Papel
  /-- Consolidating supervisor. -/
  | consolidada
  /-- Supervisor of a subsidiary. -/
  | filial
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 116-O n.º 3 a), b), c) (vigor 2022-12-10). Matters of the joint decision. -/
inductive MateriaPlano
  /-- a) analysis and evaluation of the group plan. -/
  | avaliacao
  /-- b) need for individual plans of subsidiaries. -/
  | planosIndividuais
  /-- c) measures against deficiencies, impediments or inadequacy of the plan. -/
  | medidas

/-- Source: DL 298/1992 [corpo] art. 116-O n.ºs 5, 6 (vigor 2022-12-10). Matters on which the BdP decides alone: all of n.º 3 as
consolidating supervisor; as supervisor of subsidiaries only b) (for the institutions it supervises) and c) (at their level). -/
def decideSozinho : Papel → MateriaPlano → Bool
  | .consolidada, _ => true
  | .filial, .avaliacao => false
  | .filial, _ => true

/-- Last day for the joint decision, and also for the individual decision of n.º 5: four months from
the delivery of the plan.

Source: DL 298/1992 [corpo] art. 116-O n.ºs 3, 5, 6 (vigor 2022-12-10); DL 47344/1966 [anexo] art.
279 c), e) (vigor 1900-01-01). -/
def termo116O (C : Cal) (entrega : Date) : Date := fimPrazoData C (addMonths entrega 4)

/-- Source: DL 298/1992 [corpo] art. 116-O n.ºs 3, 5, 6, 7, 8 (vigor 2022-12-10). Course of the procedure. A question on the matters
of 116.º-L n.º 2 a) to c) submitted to the EBA before the four months end makes the BdP wait and follow its decision; after one
month without one, the BdP decides. With no question, the BdP decides alone after the four months; as consolidating supervisor also
earlier, if the lack of a joint decision is already established (`falhaConstatada`). -/
def passo116O (C : Cal) (p : Papel) (entrega hoje : Date) (falhaConstatada conjuntaAdotada : Bool)
    (materia116L2aC : Bool) (s : Option Submissao) : Passo :=
  let q := if materia116L2aC then s else none
  if !conjuntaAdotada && falhaConstatada && decide (p = .consolidada) && q.isNone then .individual
  else passo C true (termo116O C entrega) hoje conjuntaAdotada q

/-- Source: DL 298/1992 [corpo] art. 116-O n.ºs 5, 7, 8 (vigor 2022-12-10). The individual decision
of the consolidating supervisor is regular: in time, with regard to the opinions and reservations of
the other authorities, and notified to the parent and to them. `esperavaABE`: when the four months
ended it still had to wait for the EBA, and then no last day is set. -/
def decisaoIndividual116O5 (C : Cal) (entrega decisao : Date)
    (esperavaABE atendeuPareceresEReservas notificadaMaeEAutoridades : Bool) : Prop :=
  (decisao ≤ termo116O C entrega ∨ esperavaABE = true) ∧
    atendeuPareceresEReservas = true ∧ notificadaMaeEAutoridades = true

/-- Source: DL 298/1992 [corpo] art. 116-O n.º 9 (vigor 2022-12-10). On the matters of n.º 6, the BdP may adopt a joint decision with those
of the other authorities that do not disagree: the result keeps only them. -/
def participantesDecisaoParcial {A : Type} (autoridades : List A) (discorda : A → Bool) : List A :=
  autoridades.filter fun a => !discorda a

/-- Source: DL 298/1992 [corpo] art. 116-O n.º 10 (vigor 2022-12-10). The BdP recognises as final the joint decisions (n.ºs 3 and 9) and the
individual decisions taken in their absence (n.ºs 5 to 8). -/
def reconhecidaDefinitiva : Passo → Bool
  | .decisaoConjunta | .conformeABE | .individual => true
  | .prazoConjunto | .aguardarABE => false

/-- If the joint decision is missing only once its period has run, and nothing was submitted to the EBA, the consolidating supervisor
reaches its individual decision only on days when the period of n.º 5 has already ended. -/
theorem individual_consolidada_fora_de_prazo (C : Cal) (entrega hoje : Date) (m a n : Bool)
    (h : passo116O C .consolidada entrega hoje false false m none = .individual) :
    ¬ decisaoIndividual116O5 C entrega hoje false a n := by
  have h' : termo116O C entrega < hoje := by
    cases m <;> simp [passo116O, passo] at h <;> exact h
  intro ⟨h1, _⟩
  exact h1.elim (Nat.not_le_of_lt h') Bool.false_ne_true

/-- A question is submitted in the last month and the EBA stays silent: on the last day of the four
months the BdP still has to wait, so its later individual decision is regular. -/
theorem individual_apos_silencio_da_ABE (C : Cal) (entrega hoje d : Date) (f : Bool)
    (h : d ≤ termo116O C entrega) (h1 : limiteABE C d < hoje)
    (h2 : ¬ limiteABE C d < termo116O C entrega) :
    passo116O C .consolidada entrega hoje f false true (some ⟨d, none⟩) = .individual ∧
    decisaoIndividual116O5 C entrega hoje
      (decide (passo116O C .consolidada entrega (termo116O C entrega) f false true
        (some ⟨d, none⟩) = .aguardarABE)) true true := by
  simp [passo116O, passo, decisaoIndividual116O5, h, h1, h2]

/-! ## 116.º-R — authorisation of an intragroup financial support agreement -/

/-- Source: DL 298/1992 [corpo] art. 116-R n.ºs 1, 2 (vigor 2022-12-10). The application is properly made: by a parent credit institution
or parent investment firm in the Union or in Portugal, to the BdP as consolidating supervisor, with the draft and the parties. -/
def pedidoRegular (instituicaoCreditoMae empresaInvestimentoMae bdpSupervisorConsolidado minuta identificacaoPartes : Bool) :
    Bool :=
  (instituicaoCreditoMae || empresaInvestimentoMae) && bdpSupervisorConsolidado && minuta && identificacaoPartes

/-- Last day for the joint decision: four months from the reception of the application.

Source: DL 298/1992 [corpo] art. 116-R n.º 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def termo116R (C : Cal) (rececao : Date) : Date := fimPrazoData C (addMonths rececao 4)

/-- Source: DL 298/1992 [corpo] art. 116-R n.ºs 6, 9 (vigor 2022-12-10). Whether the BdP decides the
application alone when there is no joint decision: not as supervisor of a subsidiary, which only
takes part in the joint decision and may submit the dispute to the EBA. -/
def decideSozinho116R : Papel → Bool
  | .consolidada => true
  | .filial => false

/-- Source: DL 298/1992 [corpo] art. 116-R n.ºs 3, 6, 7, 8 (vigor 2022-12-10). Course of the
procedure for the BdP as consolidating supervisor (`decideSozinho116R`): joint decision in four
months; failing it, its own; if an authority took the dispute to the EBA before the period ended, it
waits and follows the EBA; after one month without a decision, it decides. -/
def passo116R (C : Cal) (rececao hoje : Date) (conjuntaAdotada : Bool)
    (s : Option Submissao) : Passo :=
  passo C true (termo116R C rececao) hoje conjuntaAdotada s

/-! ## 116.º-X — opposition to the intragroup support -/

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 3 (vigor 2022-12-10). Possible decisions of the BdP on the support. -/
inductive Sentido
  | aprova | recusa | limita
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 3 (vigor 2022-12-10). Last day to decide: the fifth business day after the reception of the
complete notification. `diaUtil` is the business-day calendar; days are `Date.toDays` numbers. -/
def termo116X (diaUtil : Nat → Bool) (rececao : Nat) : Nat := addC diaUtil rececao 5

/-- Source: DL 298/1992 [corpo] art. 116-X n.ºs 3, 7 (vigor 2022-12-10). On day `hoje`, the support may be given in the terms notified:
the BdP approved it, or did not decide within n.º 3. `decisao` is the day and sense of its decision, if any. -/
def podePrestarNasCondicoesNotificadas (termo hoje : Nat) (decisao : Option (Nat × Sentido)) : Bool :=
  match decisao with
  | some (dia, s) => if dia ≤ termo then decide (s = .aprova) && decide (dia ≤ hoje) else decide (termo < hoje)
  | none => decide (termo < hoje)

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 4 (vigor 2022-12-10). The decision is notified at once to the consolidating supervisor, the
supervisor of the beneficiary and the EBA (116.º-W n.º 1 b) to d)). -/
inductive Notificado
  | supervisorConsolidado | supervisorBeneficiaria | autoridadeBancariaEuropeia

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 6 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279
b), e) (vigor 1900-01-01). The BdP, as consolidating supervisor or supervisor of the beneficiary,
may take to the EBA a decision of the supervisor of the provider with which it disagrees, within two
days of its notification. -/
def podeSubmeterABE (C : Cal) (supervisorConsolidado supervisorBeneficiaria discorda : Bool)
    (notificacao hoje : Nat) : Bool :=
  (supervisorConsolidado || supervisorBeneficiaria) && discorda &&
    decide (hoje ≤ fimPrazo C (notificacao + 2))

/-- Notified on Friday 2 January 2026: the second day is a Sunday, so the last day is Monday the
5th. -/
example :
    let submetida := fun dia : Date =>
      podeSubmeterABE Law.Prazos.pt true false true (Date.toDays ⟨2026, 1, 2⟩) dia.toDays
    submetida ⟨2026, 1, 5⟩ = true ∧ submetida ⟨2026, 1, 6⟩ = false := by decide +kernel

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 10 (vigor 2022-12-10). What the BdP may ask as supervisor of the beneficiary. -/
inductive PedidoPlano
  /-- That the consolidating supervisor reassess the group plan. -/
  | reavaliarPlanoGrupo
  /-- That the beneficiary present a revised plan. -/
  | planoRevistoDaBeneficiaria
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 116-X n.º 10 (vigor 2022-12-10). Available when the supervisor of the provider limits or prohibits
the support and the group plan provides for it; the second request when the plan is drawn up at individual level. -/
def pedidoPlano (sentido : Sentido) (planoGrupoPreveApoio planoElaboradoANivelIndividual : Bool) : Option PedidoPlano :=
  if sentido ≠ .aprova ∧ planoGrupoPreveApoio then
    some (if planoElaboradoANivelIndividual then .planoRevistoDaBeneficiaria else .reavaliarPlanoGrupo)
  else none

/-- Only a decision within the period stops the support: a late refusal or limitation has the same effect as silence. -/
theorem oposicao_tardia_ineficaz (termo hoje dia : Nat) (s : Sentido) (h : termo < dia) :
    podePrestarNasCondicoesNotificadas termo hoje (some (dia, s)) = podePrestarNasCondicoesNotificadas termo hoje none := by
  simp [podePrestarNasCondicoesNotificadas, Nat.not_le_of_lt h]

/-! ## 116.º-AE — internal methods -/

/-- Source: DL 298/1992 [corpo] art. 116-AE n.º 1 (vigor 2015-03-31). Last day for the next review by the BdP: at least every three years. -/
def proximaRevisaoMetodos (ultima : Date) : Date := addMonths ultima 36

/-- Source: DL 298/1992 [corpo] art. 116-AE n.ºs 3, 5 (vigor 2015-03-31). Reactions of the BdP to defects of the method. -/
inductive ReacaoModelo
  /-- n.º 3: have the deficiencies corrected or mitigate them (multiplication factors, higher requirements, other measures). -/
  | corrigirOuMitigar
  /-- n.º 5: revoke the authorisation, or impose measures for a rapid improvement of the market risk model. -/
  | revogarOuAperfeicoar

/-- Source: DL 298/1992 [corpo] art. 116-AE n.ºs 3, 5 (vigor 2015-03-31). Reactions due: n.º 3 for significant deficiencies in capturing
risk; n.º 5 for a market risk model whose many overshootings show that it is not accurate enough. -/
def reacoesDevidas (deficienciasSignificativas modeloRiscoMercado excessosIndicamInexatidao : Bool) : List ReacaoModelo :=
  (if deficienciasSignificativas then [.corrigirOuMitigar] else []) ++
  (if modeloRiscoMercado && excessosIndicamInexatidao then [.revogarOuAperfeicoar] else [])

/-- Source: DL 298/1992 [corpo] art. 116-AE n.ºs 6, 7 (vigor 2015-03-31). Outcome for an institution with an authorised method. -/
inductive ResultadoMetodo
  /-- Still meets the requirements. -/
  | mantem
  /-- n.º 6: it showed that the non-compliance has an irrelevant effect. -/
  | efeitoIrrelevante
  /-- n.º 6: it must show that, or present a plan with a period for its execution. -/
  | exigirDemonstracaoOuPlano
  /-- n.º 6: the plan is unlikely to give full compliance, or its period is not adequate; improvements must be required. -/
  | exigirMelhoriasPlano
  /-- n.º 6: plan accepted and being executed. -/
  | executarPlano
  /-- n.º 7: authorisation revoked or limited to compliant areas, or areas that can comply in an adequate period. -/
  | revogarOuLimitar
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 116-AE n.ºs 6, 7 (vigor 2015-03-31). Consequence of ceasing to meet the requirements of the method.
`recuperavel`: compliance can probably be restored in an adequate period. -/
def resultadoMetodo (cumpre efeitoIrrelevanteDemonstrado recuperavel planoApresentado planoProvavelmenteEficaz
    prazoPlanoAdequado : Bool) : ResultadoMetodo :=
  if cumpre then .mantem
  else if efeitoIrrelevanteDemonstrado then .efeitoIrrelevante
  else if !recuperavel then .revogarOuLimitar
  else if !planoApresentado then .exigirDemonstracaoOuPlano
  else if planoProvavelmenteEficaz && prazoPlanoAdequado then .executarPlano
  else .exigirMelhoriasPlano

/-! ## 116.º-AH — publication -/

/-- Source: DL 298/1992 [corpo] art. 116-AH n.º 1 (vigor 2015-03-31). What a regulation of the BdP may impose on credit institutions. -/
inductive ImposicaoPublicacao
  /-- a) publication of the information of CRR 431.º to 455.º every `meses` months, with or without fixed deadlines. -/
  | intervalo (meses : Nat) (fixaPrazos : Bool)
  /-- b) specific media and places, for the financial statements or for other publications. -/
  | meioELocal (demonstracoesFinanceiras : Bool)

/-- Source: DL 298/1992 [corpo] art. 116-AH n.º 1 (vigor 2015-03-31). Within the power: a) intervals shorter than one year, fixing the
deadlines; b) media and places other than the financial statements. -/
def imposicaoAdmissivel : ImposicaoPublicacao → Bool
  | .intervalo meses fixaPrazos => decide (0 < meses ∧ meses < 12) && fixaPrazos
  | .meioELocal demonstracoesFinanceiras => !demonstracoesFinanceiras

/-- Source: DL 298/1992 [corpo] art. 116-AH n.º 2 (vigor 2015-03-31). A parent on which the BdP imposed it has published in time: a
description of the legal, governance and organisational structure of the group every year, in full or by reference to equivalent
information. -/
def publicacaoEstruturaEmDia (exigida integralOuPorRemissaoEquivalente : Bool) (ultima hoje : Date) : Prop :=
  exigida = true → integralOuPorRemissaoEquivalente = true ∧ hoje ≤ addMonths ultima 12

/-! ## 120.º — information duties -/

/-- Source: DL 298/1992 [corpo] art. 120 n.ºs 1, 5, 8 (vigor 2022-12-10). Who may have to inform the BdP. -/
inductive Obrigado
  | instituicaoCredito
  /-- n.º 5: holder of a qualifying holding in a credit institution that is not itself covered by n.ºs 1 to 4. -/
  | titularParticipacaoQualificada
  | qualquerPessoa

/-- Source: DL 298/1992 [corpo] art. 120 n.ºs 1, 5, 8 (vigor 2022-12-10). The information is due. Credit institutions present what is
needed to assess compliance with the RGICSF and the CRR; qualifying holders what the BdP finds relevant to the supervision of the
institution; anyone else what the BdP asks and needs for its functions. -/
def informacaoDevida (o : Obrigado) (necessariaAvaliacaoCumprimento relevanteSupervisao solicitada necessariaFuncoesBdP : Bool) :
    Bool :=
  match o with
  | .instituicaoCredito => necessariaAvaliacaoCumprimento || (solicitada && necessariaFuncoesBdP)
  | .titularParticipacaoQualificada => relevanteSupervisao || (solicitada && necessariaFuncoesBdP)
  | .qualquerPessoa => solicitada && necessariaFuncoesBdP

/-- Source: DL 298/1992 [corpo] art. 120 n.º 3 (vigor 2022-12-10). Credit institutions open to the BdP their premises, their books on site
and whatever else it finds relevant to verify the matters of n.º 1. -/
inductive ObjetoInspecao
  | estabelecimentos | escritaNoLocal
  | outroElemento (relevanteSegundoBdP : Bool)

/-- Source: DL 298/1992 [corpo] art. 120 n.º 3 (vigor 2022-12-10). -/
def deveFacultar : ObjetoInspecao → Bool
  | .estabelecimentos | .escritaNoLocal => true
  | .outroElemento relevante => relevante

/-- Source: DL 298/1992 [corpo] art. 120 n.º 6 (vigor 2022-12-10). On `hoje` the institution must still keep at the disposal of the BdP the
relevant data on a transaction in investment services and activities: for five years from `inicio` (the text fixes no start). -/
def deveConservarDados (servicoInvestimento dadosRelevantes : Bool) (inicio hoje : Date) : Bool :=
  servicoInvestimento && dadosRelevantes && decide (inicio ≤ hoje) && decide (hoje ≤ addMonths inicio 60)

/-- Source: DL 298/1992 [corpo] art. 120 n.º 9 (vigor 2022-12-10). Records are in order: all operations and processes are registered, in a
way that lets the BdP verify compliance at any time. -/
def registosConformes (todasAsOperacoesEProcessos verificavelATodoOTempo : Bool) : Bool :=
  todasAsOperacoesEProcessos && verificavelATodoOTempo

/-! ## 132.º-D — intermediate EU parent undertaking -/

/-- Source: DL 298/1992 [corpo] art. 132-D (vigor 2022-02-01). A third-country group in the Union. -/
structure GrupoPaisTerceiro where
  /-- Number of institutions of the group situated in the Union (n.º 1). -/
  instituicoesUE : Nat
  /-- Total value of the assets of the group in the Union (n.º 4). -/
  ativosUE : Int
  /-- At least one of those institutions is a credit institution (n.º 3). -/
  temInstituicaoCredito : Bool
  /-- n.º 2 a): a single parent would be incompatible with a mandatory separation of activities in the third country. -/
  incompativelComSeparacao : Bool
  /-- n.º 2 b): a single parent would make resolution less effective, as assessed by the resolution authority. -/
  resolubilidadeMenosEficaz : Bool
  /-- The BdP gave the permission of n.º 2. -/
  permissaoBdP : Bool

/-- Source: DL 298/1992 [corpo] art. 132-D n.ºs 1, 4 (vigor 2022-02-01). The duty applies: two or more institutions in the Union and total
assets in the Union not below 40 000 000 000 €. -/
def obrigadoEmpresaMaeIntermedia (g : GrupoPaisTerceiro) : Bool :=
  decide (2 ≤ g.instituicoesUE) && !decide (g.ativosUE < 4000000000000)

/-- Source: DL 298/1992 [corpo] art. 132-D n.º 2 (vigor 2022-02-01). The BdP may permit two intermediate parents. -/
def podePermitirDuas (g : GrupoPaisTerceiro) : Bool := g.incompativelComSeparacao || g.resolubilidadeMenosEficaz

/-- Source: DL 298/1992 [corpo] art. 132-D n.ºs 1, 2, 4 (vigor 2022-02-01). `n` intermediate parents comply: no rule outside the duty;
under it exactly one, or two with a permission founded on n.º 2. -/
def numeroConforme (g : GrupoPaisTerceiro) (n : Nat) : Prop :=
  obrigadoEmpresaMaeIntermedia g = true → n = 1 ∨ (n = 2 ∧ g.permissaoBdP = true ∧ podePermitirDuas g = true)

/-- Source: DL 298/1992 [corpo] art. 132-D n.º 3 (vigor 2022-02-01). The intermediate parent may be an investment firm: either of them if
no institution of the group is a credit institution; the second also when it must be set up for investment activities to comply with the
mandatory separation of n.º 2 a). -/
def podeSerEmpresaInvestimento (g : GrupoPaisTerceiro) (segunda atividadesInvestimentoPorSeparacao : Bool) : Bool :=
  !g.temInstituicaoCredito || (segunda && g.incompativelComSeparacao && atividadesInvestimentoPorSeparacao)

/-- With a credit institution in the group, a second parent allowed only for reasons of resolution cannot be an investment firm. -/
theorem segunda_por_resolubilidade (g : GrupoPaisTerceiro) (s a : Bool) (h1 : g.temInstituicaoCredito = true)
    (h2 : g.incompativelComSeparacao = false) : podeSerEmpresaInvestimento g s a = false := by
  simp [podeSerEmpresaInvestimento, h1, h2]

/-! ## 135.º-C — joint decisions on capital and liquidity -/

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 1 a) to d) (vigor 2022-12-10). Matters of the joint decision. -/
inductive Materia
  /-- a) self-assessment, review and evaluation: adequacy of the consolidated own funds. -/
  | adequacaoCapital
  /-- b) own funds needed to apply 116.º-D to each entity of the group. -/
  | fundosAdicionais
  /-- c) liquidity supervision. -/
  | liquidez
  /-- d) guidance on additional own funds. -/
  | orientacoes
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 2 a), b), c) (vigor 2022-12-10). Reports whose presentation starts the period. -/
inductive Relatorio
  /-- Risk assessment of the group under 116.º-D. -/
  | risco116D
  /-- Liquidity risk profile of the group under 115.º-U and 116.º-AG. -/
  | liquidez
  /-- Risk assessment of the group under 116.º-E. -/
  | risco116E

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 2 a), b), c) (vigor 2022-12-10). The report relevant for each matter. -/
def relatorioDe : Materia → Relatorio
  | .adequacaoCapital | .fundosAdicionais => .risco116D
  | .liquidez => .liquidez
  | .orientacoes => .risco116E

/-- Last day for the joint decision: four months from the day the consolidating supervisor presented
the relevant report to the other authorities.

Source: DL 298/1992 [corpo] art. 135-C n.º 2 a), b), c) (vigor 2022-12-10); DL 47344/1966 [anexo]
art. 279 c), e) (vigor 1900-01-01). -/
def termo135C (C : Cal) (apresentado : Relatorio → Date) (m : Materia) : Date :=
  fimPrazoData C (addMonths (apresentado (relatorioDe m)) 4)

/-- Source: DL 298/1992 [corpo] art. 135-C n.ºs 2 e), 7 (vigor 2022-12-10). The text requires a written, reasoned decision: for a joint
decision only on the matters a), b) and c) (with transmission to the parent credit institution); for a decision under n.ºs 4 and 5 on
any matter. -/
def exigeEscritaFundamentada (conjunta : Bool) (m : Materia) : Bool := !conjunta || decide (m ≠ .orientacoes)

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 2 d) (vigor 2022-12-10). Joint decisions include the risk assessments of every subsidiary made
by the competent authorities. -/
def incluiAvaliacoes {F : Type} (filiais : List F) (incluida : F → Bool) : Bool := filiais.all incluida

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 3 (vigor 2022-12-10). On disagreement the consolidating supervisor consults the EBA at the
request of another authority concerned or on its own initiative. First: must consult; second: may consult. -/
def consultaABE (desacordo pedidoOutraAutoridade : Bool) : Bool × Bool := (desacordo && pedidoOutraAutoridade, desacordo)

/-- Source: DL 298/1992 [corpo] art. 135-C n.ºs 4, 5 (vigor 2022-12-10). Basis of application of a decision. -/
inductive Base
  | consolidada | individualOuSubconsolidada

/-- Source: DL 298/1992 [corpo] art. 135-C n.ºs 4, 5 (vigor 2022-12-10). Who decides without a joint decision. -/
inductive Decisor
  | supervisorConsolidado | supervisorDaFilial

/-- Source: DL 298/1992 [corpo] art. 135-C n.ºs 4, 5, 7, 9 (vigor 2022-12-10). Competence without a joint decision: on a consolidated basis
the consolidating supervisor, after examining the risk assessments of the subsidiaries; on an individual or subconsolidated basis the
supervisor of the subsidiary, after examining the opinion and reservations of the consolidating supervisor. -/
def decisor135C : Base → Decisor
  | .consolidada => .supervisorConsolidado
  | .individualOuSubconsolidada => .supervisorDaFilial

/-- Source: DL 298/1992 [corpo] art. 135-C n.ºs 2, 4, 6 (vigor 2022-12-10). Course of the procedure for the consolidating supervisor: joint
decision in four months; failing it, its own decision; if an authority took the matter to the EBA before the period ended or a joint
decision was adopted, it waits and follows the EBA. No period frees it from waiting. -/
def passo135C (C : Cal) (apresentado : Relatorio → Date) (m : Materia) (hoje : Date)
    (conjuntaAdotada : Bool) (s : Option Submissao) : Passo :=
  passo C false (termo135C C apresentado m) hoje conjuntaAdotada s

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 11 b) (vigor 2022-12-10). Request to update a decision in exceptional circumstances. -/
structure PedidoAtualizacao where
  circunstanciasExcecionais : Bool
  porSupervisorDeFilial : Bool
  escrito : Bool
  fundamentado : Bool
  /-- On 116.º-D measures, guidance on additional own funds, or specific liquidity requirements of 116.º-AG. -/
  sobreMateriaPrevista : Bool

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 11 b) (vigor 2022-12-10). The request opens an update. -/
def PedidoAtualizacao.procede (p : PedidoAtualizacao) : Bool :=
  p.circunstanciasExcecionais && p.porSupervisorDeFilial && p.escrito && p.fundamentado && p.sobreMateriaPrevista

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 11 (vigor 2022-12-10). An update is due: every year, or on a request of b). -/
def atualizacaoDevida135C (ultima hoje : Date) (p : Option PedidoAtualizacao) : Bool :=
  decide (addMonths ultima 12 ≤ hoje) || (p.map PedidoAtualizacao.procede).getD false

/-- Source: DL 298/1992 [corpo] art. 135-C n.º 12 (vigor 2022-12-10). The update may be made by the consolidating supervisor and the requesting
authority alone: only in the case of n.º 11 b). -/
def atualizacaoBilateralPossivel (p : Option PedidoAtualizacao) : Bool := (p.map PedidoAtualizacao.procede).getD false

/-- Guidance on additional own funds is the only matter whose joint decision needs no written, reasoned form, although the same matter needs
it when decided without agreement. -/
theorem conjunta_orientacoes_sem_forma (m : Materia) :
    (exigeEscritaFundamentada true m = false ↔ m = .orientacoes) ∧ exigeEscritaFundamentada false m = true := by
  cases m <;> decide

/-- 135.º-C: once a matter was taken to the EBA in time, the consolidating supervisor waits on every later day until the EBA decides. -/
theorem art135C_espera_sem_termo (C : Cal) (ap : Relatorio → Date) (m : Materia) (hoje d : Date)
    (h : d ≤ termo135C C ap m) :
    passo135C C ap m hoje false (some ⟨d, none⟩) = .aguardarABE := by
  simp [passo135C, passo, h]

/-- 116.º-O and 116.º-R: in the same situation the BdP decides alone as soon as the one month since
the submission is over. -/
theorem fallback_um_mes (C : Cal) (p : Papel) (inicio hoje d : Date) (f : Bool)
    (h : d ≤ fimPrazoData C (addMonths inicio 4)) (h1 : limiteABE C d < hoje) :
    passo116O C p inicio hoje f false true (some ⟨d, none⟩) = .individual ∧
    passo116R C inicio hoje false (some ⟨d, none⟩) = .individual := by
  simp [passo116O, passo116R, termo116O, termo116R, passo, h, h1]

/-- Plan delivered on 1 January 2026: the four months end on 1 May, a holiday, and move to Saturday
2 May. A question submitted to the EBA on that day is in time; its month ends on 2 June. -/
example :
    termo116O pt ⟨2026, 1, 1⟩ = ⟨2026, 5, 2⟩ ∧ limiteABE pt ⟨2026, 5, 2⟩ = ⟨2026, 6, 2⟩ ∧
      passo116O pt .consolidada ⟨2026, 1, 1⟩ ⟨2026, 6, 2⟩ false false true
        (some ⟨⟨2026, 5, 2⟩, none⟩) = .aguardarABE ∧
      passo116O pt .consolidada ⟨2026, 1, 1⟩ ⟨2026, 6, 3⟩ false false true
        (some ⟨⟨2026, 5, 2⟩, none⟩) = .individual := by
  decide +kernel

/-! ## 138.º-D — conservation buffer -/

/-- Source: DL 298/1992 [corpo] art. 138-D n.º 1 (vigor 2022-12-10). Position on one basis (individual or consolidated): whether the basis
applies, total risk exposure, and common equity tier 1 held for this buffer and not used elsewhere. -/
structure PosicaoReserva where
  aplicavel : Bool
  posicoesEmRisco : Int
  cet1Afeto : Int

/-- Source: DL 298/1992 [corpo] art. 138-D n.º 1 (vigor 2022-12-10). Conservation buffer: 2,5 % of the total risk exposure (10⁻⁵ cent). -/
def reservaConservacao (posicoesEmRisco : Int) : Int := scaled posicoesEmRisco 2500

/-- Source: DL 298/1992 [corpo] art. 138-D n.º 1 (vigor 2022-12-10). The buffer is met, with common equity tier 1, on each applicable basis. -/
def cumpreReservaConservacao (individual consolidada : PosicaoReserva) : Prop :=
  ∀ p ∈ [individual, consolidada], p.aplicavel = true → reservaConservacao p.posicoesEmRisco ≤ p.cet1Afeto * 100000

/-- Source: DL 298/1992 [corpo] art. 138-D n.º 3 (vigor 2022-12-10). A breach brings the restrictions on distributions of 138.º-AA n.ºs 2 to 4. -/
def sujeitaRestricoesDistribuicao (individual consolidada : PosicaoReserva) : Prop :=
  ¬ cumpreReservaConservacao individual consolidada

/-! ## 138.º-G and 138.º-H — countercyclical buffer rate -/

/-- Source: DL 298/1992 [corpo] art. 138-G n.º 1 (vigor 2022-12-10). Last day for the next evaluation of the rate: it is made quarterly. -/
def proximaAvaliacaoContraciclica (ultima : Date) : Date := addMonths ultima 3

/-- Source: DL 298/1992 [corpo] art. 138-G n.ºs 2, 3 (vigor 2022-12-10). Rates the BdP may set: from 0 % to 2,5 % in steps of 0,25 % or
multiples of it; above 2,5 % only if justified by the elements of n.º 1. -/
def percentagemFixavel (r : Int) (justificadaPelosElementos : Bool) : Prop :=
  (0 ≤ r ∧ r ≤ 2500 ∧ r % 250 = 0) ∨ (2500 < r ∧ justificadaPelosElementos = true)

/-- Source: DL 298/1992 [corpo] art. 138-H n.º 1 (vigor 1900-01-01). Day from which a new rate applies to the institution-specific buffer. An
increase (the first rate above zero included) applies 12 months after the disclosure of 138.º-I, or from the earlier day the BdP sets for
duly grounded exceptional circumstances (`antecipada`). `none` when there is no increase: the text sets no date. -/
def dataAplicacaoPercentagem (anterior nova : Int) (divulgacao : Date) (circunstanciasExcecionaisFundamentadas : Bool)
    (antecipada : Option Date) : Option Date :=
  if anterior < nova then
    let regra := addMonths divulgacao 12
    match antecipada with
    | some d => some (if circunstanciasExcecionaisFundamentadas && decide (d < regra) then d else regra)
    | none => some regra
  else none

/-- Source: DL 298/1992 [corpo] art. 138-H n.º 2 (vigor 1900-01-01). On a reduction the BdP must also state the indicative period in which no
increase is expected. -/
def deveIndicarPeriodoSemAumento (anterior nova : Int) : Bool := decide (nova < anterior)

/-- The grid stops at 2,5 %: no rate strictly between 2,25 % and 2,5 % can ever be set, any rate above 2,5 % can, if justified. Depends on
reading n.º 3 as free of the steps of n.º 2. -/
theorem grelha_termina_em_2500 (r : Int) :
    (2250 < r → r < 2500 → ∀ j, ¬ percentagemFixavel r j) ∧ (2500 < r → percentagemFixavel r true) := by
  constructor
  · intro h1 h2 j h; simp only [percentagemFixavel] at h; omega
  · intro h; exact Or.inr ⟨h, rfl⟩

/-- An early date can only bring an increase forward, and only with exceptional circumstances. -/
theorem aumento_nunca_depois_de_12_meses (a n : Int) (div d : Date) (e : Bool) (x : Option Date)
    (h : dataAplicacaoPercentagem a n div e x = some d) :
    d ≤ addMonths div 12 ∧ (e = false → d = addMonths div 12) := by
  unfold dataAplicacaoPercentagem at h
  split at h
  · cases x with
    | none => simp at h; subst h; exact ⟨Nat.le_refl _, fun _ => rfl⟩
    | some y =>
      simp only [Option.some.injEq] at h
      split at h
      · rename_i hc; subst h
        simp at hc
        exact ⟨Nat.le_of_lt hc.2, fun he => by simp [he] at hc⟩
      · subst h; exact ⟨Nat.le_refl _, fun _ => rfl⟩
  · cases h

end Law.Acts.DL_298_1992.P003
