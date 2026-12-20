import Law.Common

/-!
# DL 84/2019 (execution of the 2019 State Budget), batch 025: arts. 3 to 45

## Articles formalized
art. 3 (sanctions for non-compliance: cumulative financial liability and bar on the temporary increase of available
funds; after three non-compliances, retention of 1 % of the general-revenue appropriation net of cativos, excluding
staff costs; restored the month after the information is given, only 90 % when reiterated; no DGO processing on
breach of chapter VI information duties), 5 (cativos: excess over 102 % of the 2018 execution per grouping, increase
of variable allowances, exceptions; 40 % cativo on paper and printing with exceptions, 20 % release for
dematerialisation; redistribution keeping cativos; revenue-compensated increases; delegation up to the previous
year's execution), 7 (available funds: correction of the negative revenue deviation, DGO limit by day 20, SFA
withdrawals capped, 2019 counting of 50 % of reimbursement requests, replaced by the certified value), 12 (allocation
of centralised appropriations: requirements, 15-day reassessment, corrected ≥ initial appropriation, prior
authorization for reductions), 13 (PREVPAP: no additional cativo; CEI supports until the end of the competition;
monthly grant equal to the RSI amount or 30 × the daily unemployment benefit), 15 (participatory budgets: competent
members, mandatory contents of the despacho, transition of balances up to one more year, January authorization),
18 (delivery of general-revenue balances within 15 working days of publication; exceptions a) to g)), 19 (transition
of 2018 balances; deductions of provisional-appropriation reinforcements and of releases; social-security-origin
balances to IGFSS except SCML; deadlines 2019-06-30 and 2020-01-31), 20 (competence to apply transited balances),
24 (year-end deadlines for credit releases, payment means, re-issues, caducity and revenue collection), 26 (average
payment period > 60 days: quarterly list of debts over 30 days by the end of the following month), 27 (petty cash
and travel funds: three twelfths of the net line, annual cap at the EU threshold, authorization above it,
liquidation deadlines), 35 (ADSE contributions during absences: monthly instalments capped at 3.5 % of base pay),
38 (minimum repayment 20 €, minimum refund 10 €, retention of benefit differentials below 10 €, non-notification
below 25 € for three years), 41 (vehicles: prior finance authorization and its exceptions, minimum write-offs per new
vehicle, 30-day write-off window, 15-day reporting cure, suspension of purchases, dispensations, compulsory
write-off of vehicles over 20 years with under 6 000 km/year), 44 (transfers to foundations: IGF opinion within 20
days, effect of silence, registration check), 45 (urgent public tender for EU-funded works; 15-day minimum for
proposals; 2019 negotiated procedures and direct award up to the EU thresholds).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (1 % = 1000, 100 % = 100 000). Percentages are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent) or by cross-multiplying; the decree never says how to round.
* Judgment facts ("situações excecionais", "devidamente fundamentados", despachos, pareceres) are `Bool` inputs.
  Values from other acts (EU thresholds, CCP art. 474 n.º 3 a) and art. 19 c) limits, RSI and unemployment
  benefit amounts) are parameters; nothing about those acts is asserted here.
* "até" a date or amount is inclusive (≤). Deadlines in days are calendar days unless the text says "úteis".
  Working days skip Saturdays, Sundays and a list of holidays given as a parameter (the DB gives no calendar).
* Art. 3 n.º 1 c): the retention base is the general-revenue appropriation net of cativos, minus the staff-cost
  amounts excluded by n.º 2, floored at 0; it applies from the third identified non-compliance on.
* Art. 5 n.º 1 a): "excedam em 2 %" is the amount above 102 % of the 2018 execution. Art. 5 n.º 4: "descativação de
  20 % das despesas previstas" is read literally as 20 % of the expense (net cativo 20 %); the alternative reading,
  20 % of the cativo (net 32 %), differs whenever the expense is positive (`n4_leituras_diferem`).
* Art. 7 n.os 8 and 9: after certification the increment is certified − 50 % of the request, so the total counted is
  exactly the certified value (`n8_n9_total_certificado`); the increment is negative when less than half the request
  is certified (`n9_incremento_negativo`), i.e. the provisional amount is reversed.
* Art. 19 n.os 2 and 3: the amounts delivered are the non-consigned balance, capped by the sum of provisional
  reinforcements (unless excepted) and of releases grounded on non-collection of own revenue.
* Art. 20 n.º 2 b): the condition "desde que no exercício de 2019 exista contrapartida ..." is read as attached to the
  Lei de Infraestruturas Militares only (it follows that law and names its initial balance).
* Art. 27 n.º 3: "montante superior ao referido no número anterior" is read literally as the annual cap of n.º 2 (the
  EU threshold), for both funds; above the three-twelfths limits there is no authorization route.
* Art. 44 n.º 2 refers to CPA art. 92 n.º 5, read from the DB in its version in force from 2023-02-11 (the
  procedure continues and is decided); that version is what is cited.

## Findings
* `n2_conflito_alinea_c`: depends on the reading. It is about the fire-fighting vehicles of art. 41
  n.º 1 c), in an act that executes the budget of 2019. N.º 2 a) covers «Aos veículos a que se
  referem as alíneas b), c), d) e e) do número anterior», for which «é abatido no mínimo um
  veículo»; n.º 2 e) covers «Aos veículos a que se refere a alínea c) do número anterior e aos
  adquiridos pela ANEPC» for certain ends, to which «não se aplica a regra do abate mínimo».
  - both alíneas apply to all the vehicles of alínea c), and nothing in the article chooses: a
    minimum of one and no minimum for the same vehicle;
  - alínea e) is a special rule for vehicles of alínea c), or for part of them, and sets alínea a)
    aside for these: no minimum applies. No defect.

## Notes (not findings)
* Art. 19 n.º 9 sets 2019-06-30 (a Sunday, two days after publication on 2019-06-28) to integrate the balances that
  arts. 18 n.º 2 and 19 n.º 1 keep, while the delivery deadline of arts. 18 n.º 1 and 19 n.os 2 to 4 falls on
  2019-07-19 with no holidays (`n9_antes_da_entrega`, `n9_domingo`). Tight, not contradictory.
* Art. 24 n.º 5 says "prazo referido no número anterior", which is the value-date limit of n.º 4 (2020-01-13); read
  so. Art. 38 n.os 2 and 3: the State refunds from 10 € but only claims from 20 € (`assimetria_10_20`).
* Art. 13 n.º 2 ("nas artigos"), art. 41 n.º 15 ("e m países", "do n.os 1 e 2"): typos with no effect.
* Arts. 5, 7 n.º 8, 13 n.º 2, 18, 19, 24, 27 n.º 4, 38 n.os 2, 4, 6, 41 n.º 2, 45 n.os 4 to 7 are 2019 measures; dates
  are encoded as stated.

## Left out
Art. 5 n.º 5 (competence to release), art. 7 n.os 1, 2, 6, 7 (fixing by the minister, distribution, portaria),
art. 12 n.º 1 competent members, art. 15 n.º 1 a) to c) modalities, art. 19 n.os 6 to 8, 11, 12 (integration of
specific balances, higher-education equilibrium), art. 26 n.os 1, 6, 7, art. 38 n.os 1, 5, art. 41 n.os 3, 6, 7, 13,
14, art. 44 n.º 4 (registration proxy) (procedure or competence without a decidable condition).
-/

namespace Law.Acts.DL_84_2019.P025

open Law

/-- Publication date of DL 84/2019 (DB header: Diário da República n.º 122/2019, Série I de 2019-06-28). -/
def publicacao : Date := ⟨2019, 6, 28⟩

/-- A working day: Monday to Friday and not in the given holiday list. -/
def diaUtil (feriados : List Date) (t : Date) : Bool := decide (t.weekday < 5) && !(feriados.contains t)

/-- First working day on or after `t` (searching at most `fuel` days). -/
def proximoDiaUtil (feriados : List Date) : Nat → Date → Date
  | 0, t => t
  | f + 1, t => if diaUtil feriados t then t else proximoDiaUtil feriados f (t.addDays 1)

/-- The date `k` working days after `t`. -/
def addDiasUteis (feriados : List Date) : Date → Nat → Date
  | t, 0 => t
  | t, k + 1 => addDiasUteis feriados (proximoDiaUtil feriados 30 (t.addDays 1)) k

/-! ## Art. 3 -/

/-- Consequences of non-compliance with budget-execution rules. -/
structure Sancoes3 where
  responsabilidadeFinanceira : Bool
  semAumentoTemporarioFundos : Bool
  retencao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cumulative sanctions after `n` identified
non-compliances (consecutive or not): a) and b) from the first, c) retention from the third. -/
def sancoes3 (n : Nat) : Sancoes3 :=
  { responsabilidadeFinanceira := decide (1 ≤ n),
    semAumentoTemporarioFundos := decide (1 ≤ n),
    retencao := decide (3 ≤ n) }

/-- Source: DL 84/2019 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 3 n.º 2
(vigor 1900-01-01). Amount retained (units of 10⁻⁵ cent): 1 % of the general-revenue appropriation net of cativos,
excluding amounts for staff costs, from the third non-compliance. -/
def retencao3 (n : Nat) (dotacaoRG cativos pessoal : Cents) : Int :=
  if 3 ≤ n then scaled (max 0 (dotacaoRG - cativos - pessoal)) 1000 else 0

/-- Source: DL 84/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Amount restored (same units) once information
showing the breach has ceased is given: all of it, or 90 % in case of reiterated non-compliance. -/
def reposicao3 (retido : Int) (informacaoPrestada reiterado : Bool) : Int :=
  if !informacaoPrestada then 0 else if reiterado then retido * 9 / 10 else retido

/-- Source: DL 84/2019 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Restoration takes place in the month after the
information is given (months numbered consecutively). -/
def mesReposicao3 (mesInformacao : Nat) : Nat := mesInformacao + 1

/-- Source: DL 84/2019 [decreto] art. 3 n.º 4 (vigor 1900-01-01). The DGO processes no request from an entity in
breach of the chapter VI information duties. -/
def dgoTramita3 (incumprimentoInformacaoCapVI : Bool) : Bool := !incumprimentoInformacaoCapVI

/-- The retention never exceeds 1 % of the net general-revenue appropriation. -/
theorem retencao_ate_1pc (n : Nat) (d c p : Cents) (hp : 0 ≤ p) (hc : 0 ≤ c) :
    retencao3 n d c p ≤ scaled (max 0 d) 1000 := by
  unfold retencao3 scaled; unfold Cents at *; split <;> omega

/-- In reiterated non-compliance one tenth of the retention is lost for good: 0.1 % of the base. -/
theorem perda_reiterado (n : Nat) (h : 3 ≤ n) (d c p : Cents) :
    retencao3 n d c p - reposicao3 (retencao3 n d c p) true true = scaled (max 0 (d - c - p)) 100 := by
  simp only [retencao3, reposicao3, if_pos h, scaled, Bool.not_true, Bool.false_eq_true, if_false, if_true]
  omega

/-! ## Art. 5 -/

/-- Source: DL 84/2019 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Cativo (in hundredths of a cent) on a grouping:
the part of the 2019 budget exceeding 102 % of the 2018 execution. -/
def cativo5a (orcamento2019 execucao2018 : Cents) : Int := max 0 (orcamento2019 * 100 - execucao2018 * 102)

/-- Source: DL 84/2019 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Cativo on the increase of variable and
occasional allowances (both totals exclude severance indemnities). -/
def cativo5b (variaveis2019 variaveis2018 : Cents) : Cents := max 0 (variaveis2019 - variaveis2018)

/-- Exceptions of art. 5 n.º 2. -/
structure Excecao5 where
  fndOuEnsinoSuperior : Bool
  dotacaoEspecificaOuFundosEuropeusOuImpostos : Bool
  cgaComplementosPensaoOuEmprego : Bool
  lpmArt12 : Bool

/-- Source: DL 84/2019 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 5 n.º 2
(vigor 1900-01-01). Whether the n.º 1 cativos apply to an expense of a central-administration entity. -/
def aplicaCativo5n1 (adminCentral : Bool) (e : Excecao5) : Bool :=
  adminCentral && !(e.fndOuEnsinoSuperior || e.dotacaoEspecificaOuFundosEuropeusOuImpostos ||
    e.cgaComplementosPensaoOuEmprego || e.lpmArt12)

/-- Source: DL 84/2019 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 5 n.º 4
(vigor 1900-01-01). Cativo (units of 10⁻⁵ cent) on paper, printing consumables, printers, copiers, scanners and
printing contracts: 40 %, except contracts in force, braille schoolbooks and own-revenue production; reduced by a
release of 20 % of the expense when tied to dematerialisation (literal reading). -/
def cativoPapel5 (despesa : Cents) (contratoEmVigor braille receitaPropria desmaterializacao : Bool) : Int :=
  if contratoEmVigor || braille || receitaPropria then 0
  else scaled despesa 40000 - (if desmaterializacao then scaled despesa 20000 else 0)

/-- Alternative reading of art. 5 n.º 4: the release is 20 % of the cativo. -/
def cativoPapel5B (despesa : Cents) (contratoEmVigor braille receitaPropria desmaterializacao : Bool) : Int :=
  if contratoEmVigor || braille || receitaPropria then 0
  else scaled despesa 40000 - (if desmaterializacao then scaled despesa 40000 * 20 / 100 else 0)

theorem n4_leituras_diferem (d : Cents) :
    cativoPapel5 d false false false true = scaled d 20000 ∧
    cativoPapel5B d false false false true = scaled d 32000 := by
  simp only [cativoPapel5, cativoPapel5B, scaled]; constructor <;> simp <;> omega

/-- Source: DL 84/2019 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Redistribution among rubrics subject to cativos is
allowed if the cativo per funding source and per rubric (listed in the same order) is unchanged. -/
def redistribuicaoValida5 (cativosAntes cativosDepois : List Cents) : Bool := cativosAntes == cativosDepois

/-- Source: DL 84/2019 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 5 n.º 8
(vigor 1900-01-01). A revenue-compensated increase of an expense line may be authorized if the legal cativo is made
where applicable; certain and permanent pay and social security need no additional cativo. -/
def aumentoAutorizavel5 (compensadoReceita cativacaoAplicavel cativacaoRealizada remuneracoesCertasSS : Bool) :
    Bool :=
  compensadoReceita && (!cativacaoAplicavel || cativacaoRealizada || remuneracoesCertasSS)

/-- Who authorizes the use of LOE art. 4 n.º 4 c) appropriations. -/
inductive Autoriza5 where
  | dirigenteMaximo
  | membroGoverno
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 5 n.º 9 (vigor 1900-01-01). With delegation, the head of service authorizes up
to the previous year's execution; the excess is for the members of Government. -/
def competencia5n9 (delegado : Bool) (montante execucaoAnoAnterior : Cents) : Autoriza5 :=
  if delegado && decide (montante ≤ execucaoAnoAnterior) then .dirigenteMaximo else .membroGoverno

/-! ## Art. 7 -/

/-- Source: DL 84/2019 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Forecast of own effective revenue corrected by the
negative deviation between past monthly forecasts and the revenue actually collected. -/
def previsaoCorrigida7 (previsao previsoesAnteriores cobradas : Cents) : Cents :=
  previsao - max 0 (previsoesAnteriores - cobradas)

/-- Source: DL 84/2019 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The DGO communicates the monthly limit by day 20 of
the month. -/
def comunicacaoTempestiva7 (mes : Nat) (comunicacao : Date) : Bool :=
  comunicacao.m == mes && decide (comunicacao.d ≤ 20)

/-- Source: DL 84/2019 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Withdrawals of general-revenue funds by SFA are
capped by the same limit. -/
def levantamentoPermitido7 (levantamento limite : Cents) : Bool := decide (levantamento ≤ limite)

/-- Source: DL 84/2019 [decreto] art. 7 n.º 8 (vigor 1900-01-01). In 2019, 50 % of the amount requested in
reimbursement claims under MFEEE 2014-2021, Portugal 2020 and QREN may count as available funds (units of 10⁻⁵
cent), whether or not paid. -/
def fundosReembolso7 (ano : Nat) (pedido : Cents) : Int := if ano = 2019 then scaled pedido 50000 else 0

/-- Source: DL 84/2019 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Once the invoices are certified, the certified value
counts, minus what was already counted under n.º 8. -/
def incrementoCertificado7 (ano : Nat) (pedido certificado : Cents) : Int :=
  scaled certificado 100000 - fundosReembolso7 ano pedido

theorem n8_n9_total_certificado (ano : Nat) (p c : Cents) :
    fundosReembolso7 ano p + incrementoCertificado7 ano p c = scaled c 100000 := by
  unfold incrementoCertificado7; omega

theorem n9_incremento_negativo (p c : Cents) (h : 2 * c < p) : incrementoCertificado7 2019 p c < 0 := by
  simp only [incrementoCertificado7, fundosReembolso7, if_true, scaled]; unfold Cents at *; omega

/-! ## Art. 12 -/

/-- Source: DL 84/2019 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Allocation of the LOE art. 9 n.º 4 appropriation
requires the DGO opinion (no national counterpart and the other requirements) and the confirmation by the Agência or
IFAP that the Portugal 2020 co-financing is approved. -/
def afetacao12n1 (parecerDGO confirmacaoCofinanciamento : Bool) : Bool := parecerDGO && confirmacaoCofinanciamento

/-- Source: DL 84/2019 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Reassessment of 2018-authorized procedures within
15 days of the submission. -/
def prazoReavaliacao12 (submissao : Date) : Date := submissao.addDays 15

/-- Source: DL 84/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Access to the LOE art. 9 n.º 9 centralised
appropriation: no rubric proposed for reinforcement may have a corrected appropriation below the initial one
(pairs corrected, initial). -/
def acessoDotacaoCentralizada12 (rubricas : List (Cents × Cents)) : Bool :=
  rubricas.all fun r => decide (r.2 ≤ r.1)

/-- Source: DL 84/2019 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Reducing an appropriation reinforced from the
liabilities-regularisation appropriation needs prior finance authorization. -/
def reducaoPermitida12 (reforcadaPelaDotacaoCentralizada autorizacaoPrevia : Bool) : Bool :=
  !reforcadaPelaDotacaoCentralizada || autorizacaoPrevia

/-! ## Art. 13 -/

/-- Source: DL 84/2019 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Budget changes for PREVPAP or DL 57/2016
recruitment reinforcing 01.01 and 01.03 against the previous rubrics are exempt from the additional staff cativo. -/
def dispensaCativoAdicional13 (recrutamentoPrevpapOuDL57 contrapartidaRubricaAnterior : Bool) : Bool :=
  recrutamentoPrevpapOuDL57 && contrapartidaRubricaAnterior

/-- Source: DL 84/2019 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 13 n.º 4
(vigor 1900-01-01). In 2019, CEI/CEI+ supports and the grant are owed by the promoter until the end of the
competition. -/
def apoioDevido13 (ano : Nat) (dia fimProcedimento : Date) : Bool := ano == 2019 && decide (dia ≤ fimProcedimento)

/-- Prestation suspended or ceased for the art. 13 n.º 3 grant. -/
inductive Prestacao13 where
  | rsi (montanteMensal : Cents)
  | desemprego (valorDiario : Cents)

/-- Source: DL 84/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Monthly grant: the monthly RSI amount, or the
daily unemployment benefit times 30. -/
def bolsa13 : Prestacao13 → Cents
  | .rsi m => m
  | .desemprego d => d * 30

/-! ## Art. 15 -/

/-- Participatory budget. -/
inductive OP where
  | opp
  | opjp
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Areas of the members of Government signing the
despacho: presidency and administrative modernisation plus finance for OPP; finance and youth for OPJP. -/
def areasDespacho15 : OP → List String
  | .opp => ["presidência", "modernização administrativa", "finanças"]
  | .opjp => ["finanças", "juventude"]

/-- Source: DL 84/2019 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The despacho must identify programme, ministry,
project, managing entity and global value. -/
def despachoCompleto15 (programa ministerio projeto entidadeGestora valorGlobal : Bool) : Bool :=
  programa && ministerio && projeto && entidadeGestora && valorGlobal

/-- Source: DL 84/2019 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Transition of balances is deemed authorized within
the charge-sharing period and up to one more economic year. -/
def transicaoAutorizada15 (anoInicio anoFim ano : Nat) : Bool := decide (anoInicio ≤ ano) && decide (ano ≤ anoFim + 1)

/-- Source: DL 84/2019 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Spending of transited balances needs finance
authorization given in January. -/
def aplicacaoSaldos15 (autorizacaoFinancas : Option Date) : Bool :=
  match autorizacaoFinancas with
  | some d => d.m == 1
  | none => false

/-! ## Art. 18 -/

/-- Exceptions of art. 18 n.º 2. -/
structure Excecao18 where
  contrapartidaNacionalOuFinanciamentoInternacional : Bool
  ensinoSuperior : Bool
  loeArt222n2n3 : Bool
  defesaAutorizada : Bool
  redeExternaCamoes : Bool
  consignadasOuFundoAzul : Bool
  fsptRG2018 : Bool

/-- Source: DL 84/2019 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 18 n.º 2
(vigor 1900-01-01). General-revenue balances of SI and SFA must be delivered to the Treasury, save the exceptions. -/
def entregaObrigatoria18 (origemRG : Bool) (e : Excecao18) : Bool :=
  origemRG && !(e.contrapartidaNacionalOuFinanciamentoInternacional || e.ensinoSuperior || e.loeArt222n2n3 ||
    e.defesaAutorizada || e.redeExternaCamoes || e.consignadasOuFundoAzul || e.fsptRG2018)

/-- Source: DL 84/2019 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 19 n.º 2
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto]
art. 19 n.º 4 (vigor 1900-01-01). Delivery deadline: 15 working days after publication. -/
def prazoEntrega18 (feriados : List Date) : Date := addDiasUteis feriados publicacao 15

theorem prazoEntrega_sem_feriados : prazoEntrega18 [] = ⟨2019, 7, 19⟩ := by decide +kernel

/-! ## Art. 19 -/

/-- Source: DL 84/2019 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 19 n.º 4
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 19 n.º 5 (vigor 1900-01-01). A 2018 balance of an eligible
kind (own revenue, consigned general revenue, Fundo Azul, external credit, European and international funds, school
social action) transits to 2019, unless it comes from the social-security budget (then delivered to IGFSS),
except for SCML. -/
def transita19 (tipoElegivel origemSegurancaSocial scml : Bool) : Bool :=
  tipoElegivel && (!origemSegurancaSocial || scml)

/-- Source: DL 84/2019 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 19 n.º 3
(vigor 1900-01-01). Amount of a transited balance to deliver to the Treasury: for non-consigned balances, the
provisional-appropriation reinforcements (unless an authorized exception) plus the releases grounded on
non-collection of own revenue, capped by the balance. -/
def entregaTesouro19 (saldo reforcosProvisional descativacoes : Cents)
    (consignado excecaoAutorizada descativacaoPorNaoCobranca : Bool) : Cents :=
  if consignado then 0
  else min (max 0 saldo)
    ((if excecaoAutorizada then 0 else max 0 reforcosProvisional) +
      (if descativacaoPorNaoCobranca then max 0 descativacoes else 0))

/-- Source: DL 84/2019 [decreto] art. 19 n.º 9 (vigor 1900-01-01). Deadline to integrate the balances of art. 18
n.º 2 and art. 19 n.º 1 in the State Budget. -/
def prazoIntegracao19 : Date := ⟨2019, 6, 30⟩

/-- Source: DL 84/2019 [decreto] art. 19 n.º 10 (vigor 1900-01-01). Integrated services return released credits not
used in 2019 payments to the Entidade Contabilística Estado by 2020-01-31. -/
def devolucaoTempestiva19 (devolucao : Date) : Bool := decide (devolucao ≤ ⟨2020, 1, 31⟩)

theorem entrega_ate_saldo (s r d : Cents) (c e n : Bool) : entregaTesouro19 s r d c e n ≤ max 0 s := by
  unfold entregaTesouro19; unfold Cents at *; split
  · omega
  · split <;> split <;> omega

theorem n9_antes_da_entrega : publicacao < prazoIntegracao19 ∧ prazoIntegracao19 < prazoEntrega18 [] := by
  decide +kernel

theorem n9_domingo : prazoIntegracao19.weekday = 6 := by decide

/-! ## Art. 20 -/

/-- Origin of a transited balance (art. 20 n.º 2). -/
inductive Origem20 where
  | fundosEuropeus (mesmasAtividades : Bool)
  | lpm
  | adseSadAdm
  | leiProgramacaoMAI (infraestruturasArmamentoEPI : Bool)
  | leiInfraestruturasMilitares (contrapartidaAlienacao2019 saldoInicialObservado : Bool)
  | consular (repatriacaoImpossivel cativacaoAdicionalMNE : Bool)
  | emprestimosBEIouCEB (despesaNaoEfetiva : Bool)
  | outra

/-- Who authorizes spending a transited balance. -/
inductive Autoridade20 where
  | financas
  | setorial
  | setorialComAutorizacaoPreviaFinancas
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 20 n.º 2
(vigor 1900-01-01). Competence to authorize spending of transited balances: the finance member by default; the
sectoral member for the listed origins when their conditions hold (BEI/CEB loans also need prior finance
authorization for the LOE art. 135 limit). -/
def competencia20 : Origem20 → Autoridade20
  | .fundosEuropeus m => if m then .setorial else .financas
  | .lpm => .setorial
  | .adseSadAdm => .setorial
  | .leiProgramacaoMAI i => if i then .setorial else .financas
  | .leiInfraestruturasMilitares c s => if c && s then .setorial else .financas
  | .consular r c => if r && c then .setorial else .financas
  | .emprestimosBEIouCEB d => if d then .setorialComAutorizacaoPreviaFinancas else .financas
  | .outra => .financas

/-! ## Art. 24 -/

/-- Source: DL 84/2019 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 24 n.º 2
(vigor 1900-01-01). Credit-release and fund-transfer requests must reach the DGO by 2019-12-16 (2019-12-26 for CESE
revenue), save justified and authorized exceptional situations. -/
def pedidoTempestivo24 (entrada : Date) (cese excecaoAutorizada : Bool) : Bool :=
  excecaoAutorizada || decide (entrada ≤ (if cese then (⟨2019, 12, 26⟩ : Date) else ⟨2019, 12, 16⟩))

/-- Source: DL 84/2019 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 24 n.º 4
(vigor 1900-01-01). A payment means is valid if issued by 2019-12-30, or if it is a re-issue reported to 2019-12-31
with an effective value date no later than 2020-01-13. -/
def meioPagamentoValido24 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ ⟨2020, 1, 13⟩) else decide (emissao ≤ ⟨2019, 12, 30⟩)

/-- Source: DL 84/2019 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Payment authorizations not paid by 2020-01-13
lapse. -/
def caducada24 (pagamento : Option Date) : Bool :=
  match pagamento with
  | some d => decide (⟨2020, 1, 13⟩ < d)
  | none => true

/-- Source: DL 84/2019 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Revenue originated or authorized by 2019-12-31 and
collected by 2020-01-18 counts for 2019 execution, with finance authorization. -/
def cobrancaRelevante2019_24 (origem cobranca : Date) (autorizacao : Bool) : Bool :=
  autorizacao && decide (origem ≤ ⟨2019, 12, 31⟩) && decide (cobranca ≤ ⟨2020, 1, 18⟩)

/-! ## Art. 26 -/

/-- Source: DL 84/2019 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 26 n.º 3
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto]
art. 26 n.º 5 (vigor 1900-01-01). An entity with an average payment period over 60 days must publish (and is listed
by the DGO, DGAL or UTAM). -/
def pmpExcessivo26 (pmpDias : Nat) : Bool := decide (60 < pmpDias)

/-- Source: DL 84/2019 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Debts to list: certain, liquid and due for more
than 30 days. -/
def dividaListada26 (certaLiquidaExigivel : Bool) (diasVencida : Nat) : Bool :=
  certaLiquidaExigivel && decide (30 < diasVencida)

/-- Source: DL 84/2019 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Deadline to update the list for quarter `q`
(1 to 4) of year `y`: the last day of the month after the quarter. -/
def prazoDivulgacao26 (y q : Nat) : Date :=
  if q = 4 then ⟨y + 1, 1, 31⟩
  else ⟨y, 3 * q + 1, Date.daysInMonth y (3 * q + 1)⟩

theorem prazos26_2019 :
    prazoDivulgacao26 2019 1 = ⟨2019, 4, 30⟩ ∧ prazoDivulgacao26 2019 2 = ⟨2019, 7, 31⟩ ∧
    prazoDivulgacao26 2019 3 = ⟨2019, 10, 31⟩ ∧ prazoDivulgacao26 2019 4 = ⟨2020, 1, 31⟩ := by decide

/-! ## Art. 27 -/

/-- Source: DL 84/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Petty-cash fund within three twelfths of the
line's appropriation net of cativos. -/
def fundoManeioDentroLimite27 (fundo dotacao cativos : Cents) : Bool := decide (fundo * 12 ≤ 3 * (dotacao - cativos))

/-- Source: DL 84/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Travel and lodging fund within three twelfths of
the travel line net of cativos. -/
def fundoViagensDentroLimite27 (fundo dotacaoDeslocacoes cativos : Cents) : Bool :=
  decide (fundo * 12 ≤ 3 * (dotacaoDeslocacoes - cativos))

/-- Source: DL 84/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 27 n.º 3
(vigor 1900-01-01). Constituting a fund above the annual cap of n.º 2 (the EU threshold in force at the date of
the acquisition) needs authorization of the sectoral member. -/
def constituicaoPermitida27 (dentroTresDuodecimos : Bool) (montante limiarEuropeu : Cents)
    (autorizacaoSetorial : Bool) : Bool :=
  dentroTresDuodecimos && (decide (montante ≤ limiarEuropeu) || autorizacaoSetorial)

/-- Source: DL 84/2019 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Liquidation deadline: 2020-01-09, or 2020-01-30
for Armed Forces abroad petty cash and the PALOP/Timor technical-military cooperation fund. -/
def prazoLiquidacao27 (forcasArmadasExteriorOuCTM : Bool) : Date :=
  if forcasArmadasExteriorOuCTM then ⟨2020, 1, 30⟩ else ⟨2020, 1, 9⟩

/-! ## Art. 35 -/

/-- Source: DL 84/2019 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 35 n.º 3
(vigor 1900-01-01). ADSE (and other public health subsystems) contributions are due even without work, in the
absences of Lei 4/2007 art. 52 and Lei 4/2009 art. 13. -/
def descontoDevido35 (ausenciaLei4_2007art52 ausenciaLei4_2009art13 : Bool) : Bool :=
  ausenciaLei4_2007art52 || ausenciaLei4_2009art13

/-- Source: DL 84/2019 [decreto] art. 35 n.º 2 (vigor 1900-01-01). For n.º 1 a), arrears are paid in monthly
instalments of at most 3.5 % of base pay. -/
def prestacaoConforme35 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (scaled prestacao 100000 ≤ scaled remuneracaoBase 3500)

/-! ## Art. 38 -/

/-- Source: DL 84/2019 [decreto] art. 38 n.º 2 (vigor 1900-01-01). In 2019, repayment to the State is claimed once
the running account accumulates at least 20 €. -/
def reposicaoExigivel38 (acumulado : Cents) : Bool := decide (2000 ≤ acumulado)

/-- Source: DL 84/2019 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Refunds by the State from 10 €. -/
def devolucaoDevida38 (montante : Cents) : Bool := decide (1000 ≤ montante)

/-- Source: DL 84/2019 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Social-security entities that opt to retain
benefit differentials pay once at least 10 € per beneficiary and benefit has accumulated. -/
def pagaDiferencial38 (optaReter : Bool) (acumulado : Cents) : Bool := !optaReter || decide (1000 ≤ acumulado)

/-- Source: DL 84/2019 [decreto] art. 38 n.º 6 (vigor 1900-01-01). With the option, undue benefits below 25 € are not
notified; they accumulate for three years and are then notified. -/
def notificaIndevido38 (optaNaoNotificar : Bool) (montante : Cents) (anosAcumulados : Nat) : Bool :=
  !optaNaoNotificar || decide (2500 ≤ montante) || decide (3 ≤ anosAcumulados)

theorem assimetria_10_20 : devolucaoDevida38 1500 = true ∧ reposicaoExigivel38 1500 = false := by decide

/-! ## Art. 41 -/

/-- Kind of vehicle operation (art. 41 n.º 1). -/
inductive Operacao41 where
  | aquisicao
  | permuta
  | aluguer (dias : Nat)
  | locacaoOperacional

/-- Exempt categories of art. 41 n.º 1 a) to h) (and n.º 15). -/
inductive Categoria41 where
  | geral
  | portariaExtensaoEncargos   -- a)
  | soberania                  -- b)
  | incendios                  -- c)
  | emergenciaMedicaSNS        -- d)
  | cooperacao                 -- e)
  | lpm                        -- f)
  | scml                       -- g)
  | such                       -- h)
  | rcmAutorizada              -- n.º 2 d)
  | anepcFEB                   -- n.º 2 e), second part
  | espacoCidadaoAMA           -- n.º 2 f)
  | mneExterno                 -- n.º 15
  deriving DecidableEq, Repr

/-- Source: DL 84/2019 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 41 n.º 15
(vigor 1900-01-01). Whether the operation needs prior finance authorization (rentals only above 60 days). -/
def precisaAutorizacao41 (op : Operacao41) (c : Categoria41) : Bool :=
  let abrangida := match op with
    | .aluguer d => decide (60 < d)
    | _ => true
  let isenta := match c with
    | .geral | .rcmAutorizada | .anepcFEB | .espacoCidadaoAMA => false
    | _ => true
  abrangida && !isenta

/-- Source: DL 84/2019 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Minimum write-offs per new vehicle, reading A
(alínea a) applied to n.º 1 c) vehicles): two in general; one for n.º 1 b) to e) and for 100 % electric vehicles;
none for LPM, the listed RCMs, ANEPC FEB and AMA mobile units. -/
def abateMinimo41A (c : Categoria41) (eletrico : Bool) : Nat :=
  match c with
  | .lpm | .rcmAutorizada | .anepcFEB | .espacoCidadaoAMA => 0
  | .soberania | .incendios | .emergenciaMedicaSNS | .cooperacao => 1
  | _ => if eletrico then 1 else 2

/-- Source: DL 84/2019 [decreto] art. 41 n.º 2 e) (vigor 1900-01-01). Reading B: alínea e) prevails for the n.º 1 c)
vehicles (no minimum write-off). -/
def abateMinimo41B (c : Categoria41) (eletrico : Bool) : Nat :=
  if c = .incendios then 0 else abateMinimo41A c eletrico

/-- Finding that depends on the reading: if alíneas a) and e) of n.º 2 both apply to all the
fire-fighting vehicles of n.º 1 c), the same vehicle has two different minimums. No defect if e) is
a special rule. -/
theorem n2_conflito_alinea_c (e : Bool) : abateMinimo41A .incendios e = 1 ∧ abateMinimo41B .incendios e = 0 := by
  cases e <;> decide

/-- Source: DL 84/2019 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 41 n.º 8
(vigor 1900-01-01). Write-offs must be done within 30 days of delivery of the new vehicle, unless waived by
exceptional finance despacho. -/
def abateTempestivo41 (entrega abate : Date) (despachoExcecional : Bool) : Bool :=
  despachoExcecional || decide (abate ≤ entrega.addDays 30)

/-- Source: DL 84/2019 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 41 n.º 5
(vigor 1900-01-01). SEE companies may acquire or lease operational-fleet vehicles if indispensable and in the
activity plan, or with authorization of finance and the sector; other vehicles need finance authorization after
the ESPAP opinion. -/
def aquisicaoSEE41 (frotaOperacionalImprescindivel previstoPlano autorizacaoFinancasSetor autorizacaoFinancas
    parecerESPAP : Bool) : Bool :=
  if frotaOperacionalImprescindivel then previstoPlano || autorizacaoFinancasSetor
  else autorizacaoFinancas && parecerESPAP

/-- Source: DL 84/2019 [decreto] art. 41 n.º 10 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 41 n.º 11
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 41 n.º 12 (vigor 1900-01-01). Purchases in the PVE are
suspended while the 2018/2019 reporting obligations are unmet (the entity has 15 days after the ESPAP notice),
unless continuation is authorized by exceptional despacho. -/
def aquisicaoSuspensa41 (incumprimento : Bool) (comunicacao hoje : Date) (cumpriu despachoExcecional : Bool) :
    Bool :=
  incumprimento && !cumpriu && decide (comunicacao.addDays 15 < hoje) && !despachoExcecional

/-- Source: DL 84/2019 [decreto] art. 41 n.º 16 (vigor 1900-01-01). Compulsory write-off of vehicles registered more
than 20 years ago with an average below 6 000 km/year, unless ESPAP confirms operational capacity. -/
def abateObrigatorio41 (anosMatricula kmMedioAno : Nat) (despachoFavoravelESPAP : Bool) : Bool :=
  decide (20 < anosMatricula) && decide (kmMedioAno < 6000) && !despachoFavoravelESPAP

/-! ## Art. 44 -/

/-- Source: DL 84/2019 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 44 n.º 2
(vigor 1900-01-01). Source: DL 4/2015 [anexo] art. 92 n.º 5 (vigor 2023-02-11). The IGF opinion requirement is met
when issued, or when 20 days from the request have passed without it (the procedure then continues); autonomous
regions and local authorities are outside it. -/
def parecerSatisfeito44 (regiaoOuAutarquia : Bool) (pedido hoje : Date) (emitido : Bool) : Bool :=
  regiaoOuAutarquia || emitido || decide (pedido.addDays 20 < hoje)

/-- Source: DL 84/2019 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Transfers to foundations also depend on checking
the foundation's registration. -/
def transferenciaPermitida44 (regiaoOuAutarquia : Bool) (pedido hoje : Date) (emitido registada : Bool) : Bool :=
  parecerSatisfeito44 regiaoOuAutarquia pedido hoje emitido && registada

/-! ## Art. 45 -/

/-- Source: DL 84/2019 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 45 n.º 8
(vigor 1900-01-01). Urgent public tender for works: EU/international non-repayable co-financing, value below the
CCP art. 474 n.º 3 a) amount, and award criterion of CCP art. 74 n.º 1 b). -/
def concursoUrgente45 (cofinanciado : Bool) (valor limite474 : Cents) (criterio74b : Bool) : Bool :=
  cofinanciado && decide (valor < limite474) && criterio74b

/-- Source: DL 84/2019 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Minimum of 15 days for proposals. -/
def prazoPropostasValido45 (dias : Nat) : Bool := decide (15 ≤ dias)

/-- Entities of art. 45 n.os 4 to 6. -/
inductive Entidade45 where
  | dgrmOuPortos (urgenteProtecaoPortuariaOuDragagem : Bool) (valorAcimaLimite19c : Bool)
  | aicepExpoDubai
  | anepcSede
  | outra

/-- Source: DL 84/2019 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 45 n.º 5
(vigor 1900-01-01). Source: DL 84/2019 [decreto] art. 45 n.º 6 (vigor 1900-01-01). In 2019, negotiation or prior
consultation for works up to the EU thresholds by the listed entities. -/
def negociacao45 (ano : Nat) (e : Entidade45) (valor limiarEuropeu : Cents) : Bool :=
  ano == 2019 && decide (valor ≤ limiarEuropeu) &&
    match e with
    | .dgrmOuPortos u a => u && a
    | .aicepExpoDubai => true
    | .anepcSede => true
    | .outra => false

/-- Source: DL 84/2019 [decreto] art. 45 n.º 7 (vigor 1900-01-01). In 2019, direct award up to the EU thresholds for
fuel-management strip clearing by planning and infrastructure entities. -/
def ajusteDireto45 (ano : Nat) (limpezaFaixasPlaneamentoInfra : Bool) (valor limiarEuropeu : Cents) : Bool :=
  ano == 2019 && limpezaFaixasPlaneamentoInfra && decide (valor ≤ limiarEuropeu)

end Law.Acts.DL_84_2019.P025
