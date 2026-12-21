import Law.Common

/-!
# Decreto-Lei n.º 25/2017 (execution of the 2017 State Budget), batch 019

Published in DR n.º 45/2017, Série I, of 2017-03-03; art. 136 (read): "entra em vigor no dia seguinte ao da sua
publicação" (`entradaEmVigor` = 2017-03-04).

## Articles formalized
* 5: cativações (n.º 1 a) excess over 102 % of the 2016 execution, b) any increase of variable allowances; n.º 2
  exceptions; n.º 3 40 % on printing expenses except contracts in force; n.º 4 20 % release for dematerialisation;
  n.º 5 finance despacho).
* 13: OPP / OPJP (which ministers sign, content of the despacho, transition of balances up to one year after the
  repartição, January authorization for balances).
* 15: delivery of general-revenue balances to the Treasury within 15 working days of publication, exceptions a)-f).
* 16: transition of 2016 balances (n.º 1, n.º 2 abatement, n.º 3/4 social-security origin, n.º 8 / n.º 9 dates,
  n.º 10 equilibrium tested on the whole institution).
* 17: who authorizes spending transferred balances (finance by default; sector minister in a)-e) with conditions).
* 21: year-end dates (18 / 26 Dec requests, 29 Dec payment means, 5 Jan 2018 value date and lapse, 20 Jan 2018
  revenue collection).
* 23: average payment period > 60 days triggers quarterly publication of debts overdue > 30 days.
* 24: fundos de maneio (≤ 1/12 of the rubric net of cativos; liquidation by 9 / 30 Jan 2018).
* 31: ADSE discounts during absence (monthly installments ≤ 3,5 % of base pay).
* 34: minimum reposição 20 €, devolução 10 €, social-security retention until 10 €, non-notification below 25 €.
* 37: vehicles (prior authorization and exceptions; 2-for-1 / 1-for-1 / none scrapping within 30 days; used
  vehicles; SEE parecer and its dispensation with 5 % reduction; ESPAP report; 35 court vehicles).
* 40: transfers to foundations (IGF parecer in 20 days, municipalities report in 30 days, registration check).
* 41: urgent public tender for co-financed works, 15-day minimum, dispensation of the portaria (≤ 3 years,
  ≤ 300 000 € / 150 000 € per year), port works.
* 42: special procedures n.º 1 a)-p) (up to EU thresholds, ≥ 3 consulted), tacit approval after 60 days,
  10 000 € exception, dispensations.
* 43: deemed impossibility after 10 / 5 / 30 days.
* 44: local subsector and higher education (10 000 € exception without the art. 51 carve-out, tarefa/avença).
* 45: extraordinary price update for RMMG-indexed multi-year contracts; portaria within 60 days.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages are kept exact (units of 10⁻⁵ cent) unless the
  statute rounds. Judgment facts, despachos, authorizations and list memberships are `Bool` inputs. Values set by
  other acts (CCP art. 19 thresholds, EU thresholds, OE law limits) are parameters.
* Working days: Monday-Friday minus a holiday predicate supplied by the caller (`feriado`); holidays are outside
  the text. `prazo15_sem_feriados`: with no holiday in the period, 15 working days after 2017-03-03 is 2017-03-24.
* 5 n.º 1: inputs are the agrupamento amounts already net of the n.º 2 exceptions. "Excedam em 2 %" = the part of
  the 2017 budget above 102 % of the 2016 execution; b) "aumento" = any part above the 2016 execution.
* 5 n.º 4: "descativação de 20 % das despesas previstas no número anterior" read two ways: 20 % of the expenses
  (cativo falls from 40 % to 20 %: `cativo5n3`) or 20 % of the cativo (to 32 %: `cativo5n3Alt`);
  `descativacao5_leituras_diferem`. Not a finding: ordinary ambiguity.
* 16 n.º 2: "são abatidos do valor das descativações ... e reforços" = the non-consigned balance is reduced by, and
  the Treasury receives, the smaller of the balance and the released/reinforced amount.
* 23: "até ao fim do mês seguinte ao final de cada trimestre" = last day of the month after the quarter.
* 37 n.º 2: the minimum count of scrapped vehicles per new PVE vehicle: none for c), one for b), e), f), two
  otherwise. N.º 6 releases n.os 2 and 5 by despacho; n.º 5 is permissive (harmless). N.º 9 a) asks SEE companies to
  prove the PVE rule of n.º 2: note.
* 41: the DB text carries the epigraph of art. 45 ("Atualização extraordinária ...") and starts the body with the
  real heading ("Disposições específicas para a celebração de contratos de empreitada ..."): DB artefact, note.
* 43: a global request (n.º 5, 30 days) that concerns legal representation (n.º 3, 5 days) is not resolved by the
  text; `prazo43` gives n.º 5 priority, `prazo43Alt` n.º 3; `prazo43_leituras_diferem`. Note.
* 16 n.º 9 date 2017-04-16 is a Sunday (`devolucao16_domingo`): note only, no extension rule in the text.
* 42 n.º 7 vs 44 n.º 6: the local 10 000 € exception lacks the "salvo ... artigo 51.º" carve-out
  (`excecao10000_local_mais_ampla`). A deliberate difference, not a finding.

## Findings
* 37 n.º 11: depends on the reading. The purchases for the first-instance courts «estão isentas do
  cumprimento da regra de abate estabelecida no n.º 2 do artigo 9.º do Decreto-Lei n.º 170/2008»,
  «até ao limite de 35 viaturas».
  - Art. 37 n.º 2 («são abatidos no mínimo dois veículos em fim de vida ou de contrato») is a rule
    of its own, as n.º 4 suggests, which refers to DL 170/2008 art. 9 n.º 2 for the electric
    vehicles: the exemption removes only the one-for-one rule of that act, two for one still
    applies, and nothing changes (`isencao37n11_literal_inocua`).
  - Art. 37 n.º 2 is the 2017 version of the rule of DL 170/2008 art. 9 n.º 2: the exemption removes
    the scrapping altogether. No defect (`abateTribunal37Alt`, `isencao37n11_leituras_diferem`).
  The DB has only the 2024 version of DL 170/2008 art. 9 n.º 2 («pelo menos, um veículo em final de
  vida»).

## Left out
13 n.º 1 a)/b) budget-alteration mechanics; 16 n.os 5-7, 11 (integration of named balances, no condition);
17 n.º 1 detail of the long b) list beyond its conditions; 23 n.os 1, 6, 7 (reporting/contract clauses); 34 n.º 1, 4;
37 n.os 4, 5, 9 content; 40 n.º 5; 41 n.º 2, 6; 42 n.os 2, 3, 4, 6, 8; 44 n.os 1, 2, 4; 45 n.º 2-3 (criteria).
-/

namespace Law.Acts.DL_25_2017.P019

open Law

/-! ## Dates and working days -/

/-- Source: DL 25/2017 [decreto] art. 136 (vigor 1900-01-01). Publication date (DR n.º 45/2017 of 2017-03-03);
the decree enters into force the following day. -/
def publicacao : Date := ⟨2017, 3, 3⟩

/-- Source: DL 25/2017 [decreto] art. 136 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := publicacao.addDays 1

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2017, 3, 4⟩ := by decide +kernel

/-- A working day: Monday to Friday and not a holiday (holidays are an input). -/
def diaUtil (feriado : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !feriado t

/-- The first working day strictly after `t` (searching at most 31 days ahead). -/
def proxUtil (feriado : Date → Bool) (t : Date) : Date :=
  go 31 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | k + 1, d => if diaUtil feriado d then d else go k (d.addDays 1)

/-- The `n`-th working day after `t`. -/
def addDiasUteis (feriado : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => proxUtil feriado (addDiasUteis feriado t n)

/-- Source: DL 25/2017 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Deadline: 15 working days after publication. -/
def prazo15 (feriado : Date → Bool) : Date := addDiasUteis feriado publicacao 15

/-- With no holiday in March 2017 the deadline of art. 15 n.º 1 and art. 16 n.os 2 and 3 is 2017-03-24. -/
theorem prazo15_sem_feriados : prazo15 (fun _ => false) = ⟨2017, 3, 24⟩ := by decide +kernel

/-! ## Article 5: cativações -/

/-- Source: DL 25/2017 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Cativo on an agrupamento (personnel excluding
variable allowances; other current expenses; transfers outside general government): the part of the budget above
102 % of the 2016 execution, exact in 10⁻⁵ cent. Inputs net of the n.º 2 exceptions. -/
def cativo5a (orc2017 exec2016 : Cents) : Int := max 0 (orc2017 * 100000 - exec2016 * 102000)

/-- Source: DL 25/2017 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Cativo on variable and occasional allowances:
any increase over the 2016 execution, in cents. -/
def cativo5b (orc2017 exec2016 : Cents) : Cents := max 0 (orc2017 - exec2016)

/-- Exceptions of art. 5 n.º 2. -/
inductive Excecao5
  | forcasDestacadasEnsinoSuperior   -- a)
  | mapa16FundosEuropeusImpostos     -- b)
  | cgaComplementosEmprego           -- c)
  | emfar147n3                       -- d) (with circumstantiated information to DGO)
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 5 n.º 2 (vigor 1900-01-01). An expense is outside n.º 1 if it falls under
a)-c), or under d) when the circumstantiated information was given to DGO. -/
def excluida5 (e : Option Excecao5) (informacaoDGO : Bool) : Bool :=
  match e with
  | some .emfar147n3 => informacaoDGO
  | some _ => true
  | none => false

/-- Source: DL 25/2017 [decreto] art. 5 n.os 3-4 (vigor 1900-01-01). Cativo on printing expenses (paper,
consumables, printers, copiers, scanners, printing contracts), excluding contracts in force: 40 %, falling to 20 %
when the expenses belong to a dematerialisation programme (reading: 20 % of the expenses released). 10⁻⁵ cent. -/
def cativo5n3 (despesa contratosEmVigor : Cents) (desmaterializacao : Bool) : Int :=
  (despesa - contratosEmVigor) * (if desmaterializacao then 20000 else 40000)

/-- Source: DL 25/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Alternative reading: 20 % of the cativo is
released (cativo 32 % of the expenses). -/
def cativo5n3Alt (despesa contratosEmVigor : Cents) (desmaterializacao : Bool) : Int :=
  (despesa - contratosEmVigor) * (if desmaterializacao then 32000 else 40000)

theorem descativacao5_leituras_diferem (d c : Cents) (h : c < d) :
    cativo5n3 d c true < cativo5n3Alt d c true := by
  simp only [cativo5n3, cativo5n3Alt, if_true]; unfold Cents at *
  have : 0 < d - c := by omega
  have := Int.mul_lt_mul_of_pos_left (show (20000 : Int) < 32000 by decide) this
  omega

/-- Source: DL 25/2017 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Any release or use of the n.º 1 and n.º 3 cativos
(including the n.º 4 release) needs a despacho of the finance minister. -/
def usoCativo5 (despachoFinancas : Bool) : Bool := despachoFinancas

/-- No cativo under a) while the budget stays within 102 % of the 2016 execution. -/
theorem cativo5a_zero (o e : Cents) (h : o * 100 ≤ e * 102) : cativo5a o e = 0 := by
  unfold cativo5a; unfold Cents at *; omega

/-! ## Article 13: participatory budgets -/

inductive Programa13 | opp | opjp
  deriving DecidableEq, Repr

inductive Membro | financas | presidenciaModernizacao | juventude | tutela
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Ministers signing the allocation despacho:
finance with presidency and administrative modernisation (OPP), finance with youth (OPJP). -/
def signatarios13 : Programa13 → List Membro
  | .opp => [.financas, .presidenciaModernizacao]
  | .opjp => [.financas, .juventude]

/-- Source: DL 25/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The despacho must identify programme, ministry,
project, managing and winning entity, and describe each project with its global value and multi-year split. -/
def despacho13Completo (identificacao descricao valorGlobal reparticao : Bool) : Bool :=
  identificacao && descricao && valorGlobal && reparticao

/-- Source: DL 25/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Transition of balances into year `ano` is deemed
authorized within the repartição period and up to one more economic year. -/
def transicaoAutorizada13 (inicio fim ano : Nat) : Bool := decide (inicio < ano ∧ ano ≤ fim + 1)

/-- Source: DL 25/2017 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Balances transit; their spending needs a finance
authorization given during January. -/
def autorizacaoSaldos13 (dataAutorizacao : Date) (autorizado : Bool) : Bool :=
  autorizado && dataAutorizacao.m == 1

/-! ## Article 15: delivery of balances -/

/-- Exceptions of art. 15 n.º 2. -/
inductive Excecao15
  | contrapartidaNacional | ensinoSuperior | art137n2n3 | defesaAutorizada | camoesRedeExterna | consignadas
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 15 n.os 1-2 (vigor 1900-01-01). General-revenue balances of integrated services
and autonomous funds go to the Treasury unless covered by an exception (d) only when transition is legally provided
and previously authorized by finance). -/
def entrega15 (origemReceitasGerais : Bool) (e : Option Excecao15) (defesaPrevistaAutorizada : Bool) : Bool :=
  origemReceitasGerais &&
    match e with
    | none => true
    | some .defesaAutorizada => !defesaPrevistaAutorizada
    | some _ => false

/-- Source: DL 25/2017 [decreto] art. 15 n.º 1 (vigor 1900-01-01). A delivery is timely iff made by the 15th working
day after publication. -/
def entrega15Tempestiva (feriado : Date → Bool) (d : Date) : Bool := decide (d ≤ prazo15 feriado)

/-! ## Article 16: transition of balances -/

inductive Fonte16 | receitasProprias | geraisConsignadas | creditoExterno | fundosEuropeus | outra
  deriving DecidableEq, Repr

inductive Destino16 | transita2017 | tesourariaEstado | igfss | naoAbrangido
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 16 n.os 1, 3 e 4 (vigor 1900-01-01). Destination of a 2016 balance: the listed
sources transit to 2017, except social-security-funded balances not originating in general revenue, which go to
IGFSS (SCML excepted). -/
def destino16 (f : Fonte16) (origemSegSocialNaoRG scml : Bool) : Destino16 :=
  match f with
  | .outra => .naoAbrangido
  | _ => if origemSegSocialNaoRG && !scml then .igfss else .transita2017

/-- Source: DL 25/2017 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Amount of a non-consigned balance delivered to the
Treasury: it is reduced by the general-revenue releases and provisional reinforcements of the previous year, when
these were justified by non-collection of own revenue. -/
def abate16 (saldo descativacoesReforcos : Cents) (consignado fundadoNaoCobranca : Bool) : Cents :=
  if !consignado && fundadoNaoCobranca then max 0 (min saldo descativacoesReforcos) else 0

/-- What transits after the n.º 2 abatement. -/
def transita16 (saldo dr : Cents) (consignado fundado : Bool) : Cents :=
  saldo - abate16 saldo dr consignado fundado

theorem transita16_nonneg (s dr : Cents) (c f : Bool) (h : 0 ≤ s) : 0 ≤ transita16 s dr c f := by
  unfold transita16 abate16; unfold Cents at *; split <;> omega

/-- Source: DL 25/2017 [decreto] art. 16 n.º 8 (vigor 1900-01-01). Balances of art. 15 n.º 2 and art. 16 n.º 1
must be integrated in the State Budget by 31 May 2017. -/
def integracao16 : Date := ⟨2017, 5, 31⟩

/-- Source: DL 25/2017 [decreto] art. 16 n.º 9 (vigor 1900-01-01). Unused released credits are returned to the
Entidade Contabilística Estado by 16 April 2017. -/
def devolucao16 : Date := ⟨2017, 4, 16⟩

theorem devolucao16_domingo : devolucao16.weekday = 6 := by decide

/-- One organic unit of a higher-education institution: revenue and expenditure. -/
structure Unidade16 where
  receita : Cents
  despesa : Cents
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 16 n.º 10 (vigor 1900-01-01). Budget equilibrium is tested on the institution
as a whole (all autonomous units, social services included). -/
def equilibrio16 (us : List Unidade16) : Bool :=
  decide ((us.map (·.despesa)).foldr (· + ·) 0 ≤ (us.map (·.receita)).foldr (· + ·) 0)

/-- Source: DL 25/2017 [decreto] art. 16 n.º 10 (vigor 1900-01-01). If the institution fails, responsibility lies
with the units that do not themselves comply. -/
def responsaveis16 (us : List Unidade16) : List Unidade16 :=
  if equilibrio16 us then [] else us.filter (fun u => decide (u.receita < u.despesa))

/-- A unit in deficit bears no responsibility when the institution as a whole balances. -/
theorem unidade_deficitaria_sem_responsabilidade :
    responsaveis16 [⟨100, 150⟩, ⟨200, 100⟩] = [] := by decide

/-! ## Article 17: application of balances -/

/-- Origin of a transferred balance under art. 17 n.º 2 (with the conditions attached to each). -/
inductive Origem17
  | fundosEuropeus (mesmasAtividades : Bool)                       -- a)
  | programacaoMilitarAdse                                          -- b) LPM, ADSE/SAD/ADM, MAI programming law
  | infraestruturasMilitares (contrapartidaAlienacao saldoInicial : Bool)  -- b) last limb
  | consular (repatriacaoImpossivel cativacaoAdicional : Bool)     -- c)
  | bancoEuropeu (despesaNaoEfetiva : Bool)                          -- d)
  | act (despesasPessoal : Bool)                                    -- e)
  | outra

/-- Source: DL 25/2017 [decreto] art. 17 n.os 1-2 (vigor 1900-01-01). Who authorizes spending a transferred
balance: the sector minister in a)-e) when the conditions hold, otherwise the finance minister. -/
def competencia17 : Origem17 → Membro
  | .fundosEuropeus m => if m then .tutela else .financas
  | .programacaoMilitarAdse => .tutela
  | .infraestruturasMilitares c s => if c && s then .tutela else .financas
  | .consular r c => if r && c then .tutela else .financas
  | .bancoEuropeu d => if d then .tutela else .financas
  | .act p => if p then .tutela else .financas
  | .outra => .financas

/-- Source: DL 25/2017 [decreto] art. 17 n.º 2 d) (vigor 1900-01-01). EIB / CEB loan balances also need prior
finance authorization (OE art. 105 limit), on top of the sector minister's. -/
def autorizacoes17d (despesaNaoEfetiva : Bool) : List Membro :=
  if despesaNaoEfetiva then [.tutela, .financas] else [.financas]

/-! ## Article 21: year-end deadlines -/

/-- Source: DL 25/2017 [decreto] art. 21 n.os 1-2 (vigor 1900-01-01). Last day for credit-release and fund-transfer
requests at DGO: 18 Dec 2017, or 26 Dec 2017 for CESE revenue. -/
def limitePedidos21 (cese : Bool) : Date := if cese then ⟨2017, 12, 26⟩ else ⟨2017, 12, 18⟩

/-- Source: DL 25/2017 [decreto] art. 21 n.os 1-2 (vigor 1900-01-01). A request is admissible if within the limit,
or an exceptional case justified by the sector minister and authorized by finance. -/
def pedidoAdmissivel21 (d : Date) (cese justificadoSetor autorizadoFinancas : Bool) : Bool :=
  decide (d ≤ limitePedidos21 cese) || (justificadoSetor && autorizadoFinancas)

/-- Source: DL 25/2017 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Last day for issuing means of payment. -/
def limiteEmissao21 : Date := ⟨2017, 12, 29⟩

/-- Source: DL 25/2017 [decreto] art. 21 n.os 4-5 (vigor 1900-01-01). A payment authorization lapses unless paid
with effective value date by 5 Jan 2018. -/
def autorizacaoCaducada21 (pago : Bool) (dataValor : Date) : Bool := !(pago && decide (dataValor ≤ ⟨2018, 1, 5⟩))

/-- Source: DL 25/2017 [decreto] art. 21 n.º 6 (vigor 1900-01-01). Revenue originated or authorized by 31 Dec 2017
and collected by 20 Jan 2018 counts for the 2017 execution, with finance authorization. -/
def receitaRelevante2017 (origem cobranca : Date) (autorizado : Bool) : Bool :=
  decide (origem ≤ ⟨2017, 12, 31⟩) && decide (cobranca ≤ ⟨2018, 1, 20⟩) && autorizado

/-! ## Article 23: average payment periods -/

/-- Source: DL 25/2017 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Entities with an average payment period above
60 days must publish their debts. -/
def obrigadoDivulgar23 (pmp : Nat) : Bool := decide (60 < pmp)

/-- Source: DL 25/2017 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Debts to be listed: certain, liquid and due for
more than 30 days. -/
def dividaListada23 (vencidaHaDias : Nat) : Bool := decide (30 < vencidaHaDias)

/-- Source: DL 25/2017 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Publication deadline for quarter `q` (1-4) of
year `y`: last day of the month after the quarter. -/
def prazoDivulgacao23 (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 31⟩ else ⟨y, 3 * q + 1, Date.daysInMonth y (3 * q + 1)⟩

theorem prazoDivulgacao23_2017 :
    (List.range 4).map (fun i => prazoDivulgacao23 2017 (i + 1)) =
      [⟨2017, 4, 30⟩, ⟨2017, 7, 31⟩, ⟨2017, 10, 31⟩, ⟨2018, 1, 31⟩] := by decide

/-- Source: DL 25/2017 [decreto] art. 23 n.os 3-5 (vigor 1900-01-01). DGO, DGAL and UTAM list quarterly the
entities whose average payment period exceeds 60 days. -/
def listadoTrimestral23 (pmp : Nat) : Bool := decide (60 < pmp)

/-! ## Article 24: petty-cash funds -/

/-- Source: DL 25/2017 [decreto] art. 24 n.os 1-2 (vigor 1900-01-01). A fundo de maneio may be set by the managing
bodies up to one twelfth of the rubric net of cativos; above that it needs the sector minister's authorization. -/
def fundoManeioPermitido (fundo dotacao cativos : Cents) (autorizacaoSetor : Bool) : Bool :=
  decide (12 * fundo ≤ dotacao - cativos) || autorizacaoSetor

/-- Source: DL 25/2017 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Liquidation deadline: 9 Jan 2018, or 30 Jan 2018
for funds supporting the Armed Forces abroad. -/
def liquidacao24 (forcasArmadasExterior : Bool) : Date :=
  if forcasArmadasExterior then ⟨2018, 1, 30⟩ else ⟨2018, 1, 9⟩

/-! ## Article 31: health-subsystem discounts -/

/-- Source: DL 25/2017 [decreto] art. 31 n.os 1 a), 2 e 3 (vigor 1900-01-01). When the employer recovers the
discounts after the worker returns, the monthly installment is at most 3,5 % of base pay (exact test). -/
def prestacaoValida31 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * 100000 ≤ remuneracaoBase * 3500)

/-- Minimum number of monthly installments to recover `divida` (ceiling of debt over 3,5 % of base pay). -/
def prestacoesMinimas31 (divida rb : Nat) : Nat :=
  if rb = 0 then 0 else (divida * 1000 + rb * 35 - 1) / (rb * 35)

theorem prestacoesMinimas31_exemplo : prestacoesMinimas31 70000 100000 = 20 := by decide

/-! ## Article 34: reposições and devoluções -/

/-- Source: DL 25/2017 [decreto] art. 34 n.º 2 (vigor 1900-01-01). In 2017 a reposição to the State is due only
from 20 €, a devolução by the State only from 10 € (current-account accumulated amounts). -/
def reposicaoDevida34 (acumulado : Cents) : Bool := decide (2000 ≤ acumulado)

/-- Source: DL 25/2017 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Devolução threshold 10 €. -/
def devolucaoDevida34 (acumulado : Cents) : Bool := decide (1000 ≤ acumulado)

/-- Source: DL 25/2017 [decreto] art. 34 n.os 3-4 (vigor 1900-01-01). Social-security entities that opt to retain
benefit differentials pay once the amount per beneficiary and benefit reaches 10 €; retentions are not arrears. -/
def pagarDiferencial34 (optaReter : Bool) (acumulado : Cents) : Bool := !optaReter || decide (1000 ≤ acumulado)

/-- Source: DL 25/2017 [decreto] art. 34 n.º 5 (vigor 1900-01-01). Undue benefits below 25 € may go unnotified,
accumulating for three years; notification happens after the third year. -/
def notificar34 (optaNaoNotificar : Bool) (valor : Cents) (anosAcumulados : Nat) : Bool :=
  !optaNaoNotificar || decide (2500 ≤ valor) || decide (3 ≤ anosAcumulados)

/-! ## Article 37: vehicles -/

inductive Operacao37 | aquisicao | permuta | aluguer (dias : Nat) | locacaoOperacional
  deriving DecidableEq, Repr

/-- Exceptions of art. 37 n.º 1 a)-g). -/
inductive Excecao37
  | espapPVE | soberania | lpm | ancpc | icnf | emergenciaMedica | cooperacao
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Acquisition, exchange, rental above 60 days or
operating lease of motor vehicles by State services needs prior finance authorization, except procedures a)-g). -/
def autorizacaoPrevia37 (op : Operacao37) (e : Option Excecao37) : Bool :=
  let abrangida := match op with
    | .aluguer d => decide (60 < d)
    | _ => true
  abrangida && e.isNone

/-- Source: DL 25/2017 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Minimum vehicles scrapped per new vehicle bought
for the PVE in 2017: none for n.º 1 c), one for b), e), f), two otherwise. -/
def abateMinimo37 (e : Option Excecao37) : Nat :=
  match e with
  | some .lpm => 0
  | some .soberania | some .icnf | some .emergenciaMedica => 1
  | _ => 2

/-- Source: DL 25/2017 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Scrapping deadline: 30 days from delivery. -/
def prazoAbate37 (entrega : Date) : Date := entrega.addDays 30

/-- Source: DL 25/2017 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Scrapping actually required: the n.º 2 minimum,
unless a finance despacho in an exceptional, reasoned case releases it. -/
def abateExigido37 (e : Option Excecao37) (despachoExcecional : Bool) : Nat :=
  if despachoExcecional then 0 else abateMinimo37 e

/-- Source: DL 25/2017 [decreto] art. 37 n.º 3 (vigor 1900-01-01). A vehicle older than 10 years, with high
maintenance costs or inoperative and not worth repairing, may be replaced by a used vehicle under 4 years old, with
under 60 000 km, in good condition and with commercial warranty. -/
def substituicaoUsado37 (idadeVelho : Nat) (custosElevados inoperacionalInviavel : Bool)
    (idadeNovo km : Nat) (bomEstado garantia : Bool) : Bool :=
  decide (10 < idadeVelho) && (custosElevados || inoperacionalInviavel) &&
    decide (idadeNovo < 4) && decide (km < 60000) && bomEstado && garantia

/-- Source: DL 170/2008 [corpo] art. 9 n.º 2 (vigor 2024-01-30). "por cada aquisição de veículo para o PVE ... deve
ser abatido, pelo menos, um veículo em final de vida" (as read in the DB; only this version is stored). -/
def abate170art9n2 : Nat := 1

/-- Source: DL 25/2017 [decreto] art. 37 n.º 11 (vigor 1900-01-01). First reading: in 2017
court-fleet purchases, up to 35 vehicles, are exempt from the DL 170/2008 art. 9 n.º 2 rule; the
art. 37 n.º 2 rule, one of its own, still applies. Required scrapping is the stricter of the
applicable rules. -/
def abateTribunal37 (ordem : Nat) : Nat :=
  let regra9 := if ordem ≤ 35 then 0 else abate170art9n2
  max (abateMinimo37 none) regra9

/-- Source: DL 25/2017 [decreto] art. 37 n.º 11 (vigor 1900-01-01). Second reading: art. 37 n.º 2 is
the 2017 version of that rule, so up to 35 court vehicles are exempt from scrapping altogether. -/
def abateTribunal37Alt (ordem : Nat) : Nat :=
  if ordem ≤ 35 then 0 else max (abateMinimo37 none) abate170art9n2

/-- Finding that depends on the reading: if art. 37 n.º 2 is a rule of its own, the exemption
changes nothing and courts still scrap two per new vehicle. If it is the 2017 version of the
exempted rule, there is no defect (`abateTribunal37Alt`). -/
theorem isencao37n11_literal_inocua (ordem : Nat) :
    abateTribunal37 ordem = max (abateMinimo37 none) abate170art9n2 := by
  unfold abateTribunal37; split <;> decide

/-- The two readings differ within the 35 vehicles. -/
theorem isencao37n11_leituras_diferem : abateTribunal37 1 = 2 ∧ abateTribunal37Alt 1 = 0 := by decide

/-- Source: DL 25/2017 [decreto] art. 37 n.º 7 (vigor 1900-01-01). SEE companies need a prior ESPAP opinion to buy or
lease vehicles, except operational-fleet vehicles indispensable to the activity. -/
def parecerESPAP37 (frotaOperacionalImprescindivel : Bool) : Bool := !frotaOperacionalImprescindivel

/-- Source: DL 25/2017 [decreto] art. 37 n.º 8 (vigor 1900-01-01). The sector minister may dispense the opinion when
there is relevant public interest and, cumulatively: a) indispensability, b) annualised 2017 charges at least 5 %
below 2016 (companies being split excepted), c) charges included in the approved budget. -/
def dispensaParecer37 (interessePublico imprescindivel : Bool) (enc2017 enc2016 : Cents) (cisao orcamentado : Bool) :
    Bool :=
  interessePublico && imprescindivel && (cisao || decide (enc2017 * 100 ≤ enc2016 * 95)) && orcamentado

/-- Source: DL 25/2017 [decreto] art. 37 n.º 10 (vigor 1900-01-01). ESPAP's annual report to UTAM is due by
31 January. -/
def relatorioESPAP37 (ano : Nat) : Date := ⟨ano, 1, 31⟩

/-! ## Article 40: transfers to foundations -/

inductive Entidade40 | regiaoAutonoma | autarquia | outra
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 40 n.os 1 e 4 (vigor 1900-01-01). A transfer to a foundation needs the prior
IGF opinion (except regions and municipalities) and, always, verification of the foundation's registration. -/
def transferencia40Admissivel (e : Entidade40) (parecerIGF registada : Bool) : Bool :=
  registada && match e with
    | .outra => parecerIGF
    | _ => true

/-- Source: DL 25/2017 [decreto] art. 40 n.os 1-2 (vigor 1900-01-01). The IGF opinion is due within 20 days of the
request (the counting rule `soma` is a parameter); once lapsed, the CPA art. 92 n.º 5 effects apply. -/
def parecer40EmFalta (soma : Date → Nat → Date) (pedido hoje : Date) (emitido : Bool) : Bool :=
  !emitido && decide (soma pedido 20 < hoje)

/-- Source: DL 25/2017 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Municipal transfers are reported to IGF within
30 days (counting rule a parameter). -/
def comunicacao40Tempestiva (soma : Date → Nat → Date) (transferencia comunicacao : Date) : Bool :=
  decide (comunicacao ≤ soma transferencia 30)

/-! ## Article 41: works contracts -/

/-- Source: DL 25/2017 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Urgent public tender is allowed for works
contracts that are EU-co-financed, below the CCP art. 19 b) value (parameter), and awarded on lowest price. -/
def concursoUrgente41 (limiteCCP19b valor : Cents) (cofinanciado maisBaixoPreco : Bool) : Bool :=
  cofinanciado && decide (valor < limiteCCP19b) && maisBaixoPreco

/-- Source: DL 25/2017 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Minimum period for tenders: 15 days. -/
def prazoPropostas41Valido (dias : Nat) : Bool := decide (15 ≤ dias)

/-- Source: DL 25/2017 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Opening the procedure needs no extension portaria
if execution takes at most three years and the charges in each following economic year are at most 300 000 €
(150 000 € for commitments involving own revenue). -/
def dispensaPortaria41 (anosExecucao : Nat) (encargosAnosSeguintes : List Cents) (receitasProprias : Bool) : Bool :=
  let teto : Cents := if receitasProprias then 15000000 else 30000000
  decide (anosExecucao ≤ 3) && encargosAnosSeguintes.all (fun e => decide (e ≤ teto))

theorem dispensaPortaria41_proprias_mais_estrita (n : Nat) (es : List Cents) :
    dispensaPortaria41 n es true = true → dispensaPortaria41 n es false = true := by
  simp only [dispensaPortaria41, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, if_true]
  intro ⟨h1, h2⟩; refine ⟨h1, fun e he => ?_⟩
  have := h2 e he; simp only [Bool.false_eq_true, if_false]; unfold Cents at *; omega

/-- Source: DL 25/2017 [decreto] art. 41 n.os 5 e 7 (vigor 1900-01-01). In 2017, urgent port-protection and dredging
works by DGRM and port administrations above the CCP art. 19 a) / 20 n.º 1 a) limits may use negotiation or direct
award, consulting at least three entities, up to the EU thresholds (parameters). -/
def portuario41 (limiteCCP limiarUE valor : Cents) (urgente : Bool) (consultadas : Nat) : Bool :=
  urgente && decide (limiteCCP < valor) && decide (valor ≤ limiarUE) && decide (3 ≤ consultadas)

/-! ## Article 42: goods and services contracts -/

/-- Source: DL 25/2017 [decreto] art. 42 n.º 1 (vigor 2017-06-06). Expenses of a)-p) may use negotiation or direct
award in 2017, consulting at least three entities, up to the EU thresholds (parameter). -/
def procedimentoEspecial42 (abrangida : Bool) (limiarUE valor : Cents) (consultadas : Nat) : Bool :=
  abrangida && decide (valor ≤ limiarUE) && decide (3 ≤ consultadas)

/-- Source: DL 25/2017 [decreto] art. 42 n.º 5 (vigor 2017-06-06). Authorizations and binding opinions of OE
art. 49 n.os 3 and 5 and art. 51 n.º 1 are deemed granted after 60 days without a pronouncement. -/
def deferimentoTacito42 (pedido hoje : Date) (pronuncia : Bool) : Bool :=
  !pronuncia && decide (pedido.addDays 60 < hoje)

/-- Source: DL 25/2017 [decreto] art. 42 n.º 7 (vigor 2017-06-06). Service contracts up to 10 000 € a year are
exempt from the OE art. 49 n.º 5 prior authorization, except art. 51 service contracts. -/
def excecao10000_42 (montanteAnual : Cents) (contratoArt51 : Bool) : Bool :=
  decide (montanteAnual ≤ 1000000) && !contratoArt51

/-- Source: DL 25/2017 [decreto] art. 42 n.os 9-10 (vigor 2017-06-06). Dispensations from OE art. 49 (whole
article: n.º 9 a)/b); n.º 5 only: new co-financed contracts). -/
def dispensaArt49n5_42 (n9 novoCofinanciado : Bool) : Bool := n9 || novoCofinanciado

/-! ## Article 43: prior procedure for studies and consultancy -/

/-- Source: DL 25/2017 [decreto] art. 43 n.os 2, 3 e 5 (vigor 1900-01-01). Days without pronouncement after which
impossibility is deemed shown: 30 for a global plan request, 5 for legal representation or an entity of the
governing action, 10 otherwise (reading: n.º 5 prevails). -/
def prazo43 (global representacaoOuGoverno : Bool) : Nat :=
  if global then 30 else if representacaoOuGoverno then 5 else 10

/-- Source: DL 25/2017 [decreto] art. 43 n.os 2, 3 e 5 (vigor 1900-01-01). Alternative: n.º 3 prevails. -/
def prazo43Alt (global representacaoOuGoverno : Bool) : Nat :=
  if representacaoOuGoverno then 5 else if global then 30 else 10

theorem prazo43_leituras_diferem : prazo43 true true = 30 ∧ prazo43Alt true true = 5 := by decide

/-- Source: DL 25/2017 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Impossibility is deemed shown once the calendar
days have elapsed without pronouncement. -/
def impossibilidadeDemonstrada43 (pedido hoje : Date) (global repGov pronuncia : Bool) : Bool :=
  !pronuncia && decide (pedido.addDays (prazo43 global repGov) ≤ hoje)

/-- Source: DL 25/2017 [decreto] art. 43 n.os 4 e 6 (vigor 1900-01-01). The request is needed unless the work concerns
information systems directly tied to the entity's mission; SEE companies (except those under MC) address Parpública. -/
def pedidoNecessario43 (sistemasInformacaoMissao : Bool) : Bool := !sistemasInformacaoMissao

/-! ## Article 44: local subsector and higher education -/

/-- Source: DL 25/2017 [decreto] art. 44 n.º 6 (vigor 2017-03-04). In municipalities and local public companies,
service contracts up to 10 000 € a year are exempt from the OE art. 49 n.º 5 prior authorization. -/
def excecao10000_44 (montanteAnual : Cents) : Bool := decide (montanteAnual ≤ 1000000)

theorem excecao10000_local_mais_ampla (m : Cents) (c : Bool) :
    excecao10000_42 m c = true → excecao10000_44 m = true := by
  simp only [excecao10000_42, excecao10000_44, Bool.and_eq_true, decide_eq_true_eq]; exact fun h => h.1

theorem excecao10000_difere_art51 : excecao10000_42 500000 true = false ∧ excecao10000_44 500000 = true := by
  decide

/-- Source: DL 25/2017 [decreto] art. 44 n.os 3 e 5 (vigor 2017-03-04). OE art. 51 n.º 2 b) does not apply to
tarefa/avença contracts of municipalities, local public companies and higher-education institutions; co-financed
local contracts are outside OE art. 49 n.os 2 and 5. -/
def aplicaArt51n2b_44 (localOuEnsinoSuperior tarefaAvenca : Bool) : Bool := !(localOuEnsinoSuperior && tarefaAvenca)

/-! ## Article 45: extraordinary price update -/

/-- Source: DL 25/2017 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Eligibility: multi-year service contract signed
before 1 Jan 2017 whose RMMG-indexed labour component was decisive in the price and was substantially hit by
DL 86-B/2016. -/
def elegivel45 (plurianual : Bool) (celebracao : Date) (rmmgDeterminante impactoSubstancial : Bool) : Bool :=
  plurianual && decide (celebracao < ⟨2017, 1, 1⟩) && rmmgDeterminante && impactoSubstancial

/-- Source: DL 25/2017 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The update is admissible only as far as strictly
necessary to restore the value of the contracted services. -/
def atualizacao45Admissivel (eleg : Bool) (atualizacao necessario : Cents) : Bool :=
  eleg && decide (atualizacao ≤ necessario)

/-- Source: DL 25/2017 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The portaria is due within 60 days of entry into
force. -/
def prazoPortaria45 : Date := entradaEmVigor.addDays 60

theorem prazoPortaria45_eq : prazoPortaria45 = ⟨2017, 5, 3⟩ := by decide +kernel

end Law.Acts.DL_25_2017.P019
