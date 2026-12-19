import Law.Common

/-!
# DL 33/2018 (execution of the 2018 State Budget), batch 019: arts. 3 to 43

## Articles formalized
art. 3 (cumulative sanctions; 1 % retention after three non-compliances, personnel excluded, restitution next month,
90 % if reiterated; no DGO processing), 5 (cativações: excess over 102 % of the 2017 execution, increase of variable
allowances, exceptions, 40 % cativação of printing costs and 20 % descativação, no additional cativação for fixed
personnel pay, delegation up to the previous year's execution), 7 (revenue forecast corrected by the negative
deviation only; DGO monthly communication by day 20; ceiling on withdrawals; 50 % of reimbursement requests in 2018,
then the certified value minus what was already counted), 12 (15-day re-evaluation; corrected ≥ initial appropriation
condition; prior authorization of reductions), 13 (monthly grant: RSI amount or 30 × daily unemployment benefit, up to
the end of the procedure), 14 (contents of the OPP/OPJP despacho; balance transition up to one more year; January
authorization), 16 (delivery of general-revenue balances within 15 working days of publication, exceptions a) to g)),
17 (transition of balances; deduction of n.º 2; social-security balances to IGFSS except SCML; deadlines), 18 (who
authorizes the use of transited balances), 22 (year-end deadlines for requests, payments, re-emissions, lapse,
collection), 24 (PMP > 60 days: publication of debts overdue > 30 days, quarterly deadline), 25 (petty-cash and travel
funds: 1/12 caps, annual EU-threshold cap, authorization, liquidation deadlines), 34 (ADSE instalments capped at
3,5 % of base pay), 37 (minimum reposição 20 €, minimum devolução 10 €, retention until 10 €, no notification under
25 € accumulated three years), 39 (vehicles: prior authorization, > 60 days rental, exceptions; scrapping ratio 2/1/0;
30-day and 15-day deadlines; suspension), 42 (transfers to foundations: IGF parecer in 20 days, registration), 43
(urgent public tender conditions, 15-day minimum, 2018 negotiation / direct award up to EU thresholds).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (1 % = 1000). Percentages of money are kept exact with `Law.scaled`
  (units of 10⁻⁵ cent) or by cross-multiplying; the decree never says how to round.
* Despachos, pareceres, "situações excecionais", "casos excecionais devidamente fundamentados" are `Bool` inputs.
* Values from other acts (the CCP thresholds of arts. 19 c) and 474 n.º 3 a), the EU threshold of Directive 2014/24/UE
  art. 4 b), the effects of CPA art. 92 n.º 5, holidays) are parameters; nothing about those acts is asserted here.
* Publication date 2018-05-15 is taken from the DB header of the act ("Série I de 2018-05-15"). Working days are
  Monday to Friday minus a caller-supplied holiday list.
* Art. 3 n.º 1 c) and n.º 2: the retention base is the general-revenue appropriation net of cativos minus the part
  for personnel expenses (floored at 0). N.º 3: "repostos no mês seguinte, após a prestação da informação" is read as
  the month after the one in which the missing information is supplied.
* Art. 5 n.º 1 a): "excedam em 2 % o valor global ... face à execução orçamental de 2017" is read as the budgeted
  amount above 102 % of the 2017 execution of that grouping (`excesso5a`, hundredths of a cent).
* Art. 5 n.º 4: "descativação de 20 % das despesas previstas no número anterior" — reading A (adopted): 20 % of the
  expense base is released, so 20 % stays captive; reading B: 20 % of the 40 % cativo is released, so 32 % stays.
  `n4_leituras_diferem`.
* Art. 7 n.º 9: the certified value replaces the 50 % of n.º 8; if the certified value is below that 50 %, the
  n.º 9 adjustment is negative (`n9_ajuste_negativo`), i.e. available funds go down.
* Art. 17 n.º 2: "abatidos do valor das descativações ... e reforços" is read as delivering to the Treasury the lesser
  of the non-consigned balance and those amounts (the text does not cap it; a balance cannot go below zero).
* Art. 25 n.º 3: "por montante superior ao referido no número anterior" literally refers to the n.º 2 amount (the
  travel-fund caps) also for the petty-cash fund of n.º 1. `autorizacao25` follows the purposive reading (each fund's
  own cap); `autorizacao25Literal` the literal one; `n3_leituras_diferem` shows a petty-cash fund over its own cap but
  under the travel cap. Not a finding: n.º 1 already makes 1/12 a "limite máximo" and the purposive reading is natural.
* Art. 39 n.º 2: where two exceptions overlap (e.g. a 100 % electric vehicle under alínea g) of n.º 1, b) gives 1,
  c) gives 0), the minimum is taken (`abate39`): every exception is a relief from the rule of 2.
  `n2_sobreposicao_eletrico_lpm` records the overlap. Not a finding: the reliefs all point the same way.
* Art. 42 n.º 3 applies to "todas as transferências", so regions and local authorities, exempt from the parecer of
  n.º 1, still need the registration check (`regiao_isenta_parecer_nao_registo`).

## Notes (not findings)
* Art. 17 n.º 9 sets 2018-02-14 for returning 2017 unused released credits, a date before the decree's publication
  (2018-05-15) (`n9_prazo_anterior_publicacao`): spent at birth, harmless for the 2018 rule of n.º 10.
* Art. 22, art. 25 n.º 4, art. 37 n.os 2, 4, 6, art. 39 n.º 2, art. 43 n.os 4 to 6 are 2018 measures; their dates and
  thresholds are encoded as stated.
* Art. 37 n.º 4: retained balances are always below 10 € (`retido_abaixo_10`), consistent with n.º 5 (not in arrears).

## Findings
None.

## Left out
Art. 5 n.os 5 to 7 (competences, redistribution); art. 7 n.os 1, 2, 6, 7; art. 12 n.os 1, 5; art. 13 n.os 1, 5; art. 14
n.º 1 c); art. 24 n.os 1, 6, 7; art. 37 n.º 1; art. 39 n.os 3 to 7, 9, 13, 14; art. 42 n.º 4; art. 43 n.º 2
(references to other regimes, competences, programmatic duties).
-/

namespace Law.Acts.DL_33_2018.P019

open Law

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Publication date of DL 33/2018 (DB header: Diário da República, Série I de 2018-05-15). -/
def publicacao : Date := ⟨2018, 5, 15⟩

/-- `k` working days after `d` (Monday to Friday, not in `feriados`); `fuel` bounds the search. -/
def addWorkingDays (feriados : List Date) (d : Date) : Nat → (fuel : Nat) → Date
  | 0, _ => d
  | _, 0 => d
  | k + 1, fuel + 1 =>
    let n := d.addDays 1
    if n.weekday < 5 && !(feriados.contains n) then addWorkingDays feriados n k fuel
    else addWorkingDays feriados n (k + 1) fuel

/-! ## Art. 3 — sanctions -/

/-- The consequences of non-compliance (n.º 1 a) to c), n.º 4), all cumulative. -/
structure Sancoes3 where
  apuramentoResponsabilidades : Bool
  semAumentoTemporarioFD : Bool
  retencao : Bool
  naoTramitacaoDGO : Bool
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cumulative consequences: a) and b) on any
non-compliance, c) retention once three non-compliances (consecutive or not) are identified; n.º 4 non-processing
when the breach is of the chapter VI information duties. -/
def sancoes3 (incumprimentos : Nat) (deverInformacaoCapVI : Bool) : Sancoes3 :=
  { apuramentoResponsabilidades := incumprimentos ≥ 1
    semAumentoTemporarioFD := incumprimentos ≥ 1
    retencao := incumprimentos ≥ 3
    naoTramitacaoDGO := incumprimentos ≥ 1 && deverInformacaoCapVI }

/-- Source: DL 33/2018 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). Retention of 1 % of the general-revenue
appropriation net of cativos, after three non-compliances; n.º 2 excludes the personnel-expense part (10⁻⁵ cent). -/
def retencao3 (incumprimentos : Nat) (dotacaoRGLiquida pessoal : Cents) : Int :=
  if incumprimentos ≥ 3 then scaled (max 0 (dotacaoRGLiquida - pessoal)) 1000 else 0

/-- Source: DL 33/2018 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Restitution of the retained amount in the month
after the information is supplied: 100 %, or 90 % if non-compliance is reiterated. Returns (month index, amount in
10⁻⁵ cent); `none` while the information is not supplied. -/
def reposicao3 (retido : Cents) (mesInformacao : Option Nat) (reiterado : Bool) : Option (Nat × Int) :=
  mesInformacao.map fun m => (m + 1, scaled retido (if reiterado then 90000 else cem))

theorem retencao_so_apos_tres (n : Nat) (d p : Cents) (h : n < 3) : retencao3 n d p = 0 := by
  simp [retencao3]; omega

/-- With a non-negative personnel part, the retention never exceeds 1 % of the net appropriation. -/
theorem retencao_ate_1pct (n : Nat) (d p : Int) (hd : 0 ≤ d) (hp : 0 ≤ p) :
    retencao3 n d p ≤ scaled d 1000 := by
  unfold retencao3 scaled; split <;> omega

/-- Reiterated non-compliance forfeits exactly 10 % of the retained amount. -/
theorem reiterado_perde_10pct (r : Cents) (m : Nat) :
    (reposicao3 r (some m) false).map (·.2) = some (scaled r cem) ∧
    (reposicao3 r (some m) true).map (·.2) = some (scaled r cem - scaled r 10000) := by
  simp [reposicao3, scaled, cem]; omega

/-! ## Art. 5 — conditioned use of appropriations -/

/-- Source: DL 33/2018 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Captive amount of a grouping: the budget
above 102 % of the 2017 execution (hundredths of a cent); zero if the expense is excepted under n.º 2. -/
def excesso5a (orcamento exec2017 : Cents) (excecionadoN2 : Bool) : Int :=
  if excecionadoN2 then 0 else max 0 (orcamento * 100 - exec2017 * 102)

/-- Source: DL 33/2018 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Captive amount: the increase in variable and
occasional allowances over 2017, excluding severance compensation; zero if excepted under n.º 2. -/
def aumento5b (variaveis indemn variaveis2017 indemn2017 : Cents) (excecionadoN2 : Bool) : Cents :=
  if excecionadoN2 then 0 else max 0 ((variaveis - indemn) - (variaveis2017 - indemn2017))

/-- The four exceptions of art. 5 n.º 2. -/
inductive Excecao5 | fnd_ensinoSuperior | dotacoesEspecificas_fundosEuropeus_impostos | cga_pensoes_emprego | lpm_art10
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Any of alíneas a) to d) excludes n.º 1. -/
def excecionado5 (e : Option Excecao5) : Bool := e.isSome

/-- Source: DL 33/2018 [decreto] art. 5 n.º 3 (vigor 1900-01-01). 40 % cativação of paper and printing expenses,
except contracts in force and braille school textbooks (10⁻⁵ cent). -/
def cativo5n3 (despesaPapel contratosEmVigor braille : Cents) : Int :=
  scaled (max 0 (despesaPapel - contratosEmVigor - braille)) 40000

/-- Source: DL 33/2018 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Reading A: 20 % of the expenses is released when
tied to dematerialization; captive amount left (10⁻⁵ cent). -/
def cativoApos5n4 (base : Cents) (desmaterializacao : Bool) : Int :=
  if desmaterializacao then scaled base (40000 - 20000) else scaled base 40000

/-- Reading B of art. 5 n.º 4: 20 % of the 40 % cativo is released. -/
def cativoApos5n4B (base : Cents) (desmaterializacao : Bool) : Int :=
  if desmaterializacao then scaled base 32000 else scaled base 40000

theorem n4_leituras_diferem (b : Int) (hb : 0 < b) : cativoApos5n4 b true < cativoApos5n4B b true := by
  simp [cativoApos5n4, cativoApos5n4B, scaled]; omega

/-- Source: DL 33/2018 [decreto] art. 5 n.º 8 (vigor 1900-01-01). The additional cativação required by n.º 7 when
applicable does not apply to fixed and permanent pay and social security. -/
def exigeCativacaoAdicional (aplicavel remuneracoesCertasOuSS : Bool) : Bool :=
  aplicavel && !remuneracoesCertasOuSS

/-- Source: DL 33/2018 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Split of a use of the LOE art. 4 n.º 4 c)
appropriations: the part up to the previous year's execution is delegable to the heads of service, the excess is for
the supervising ministers. Returns (delegable, ministerial). -/
def repartecompetencia5 (montante execAnoAnterior : Cents) : Cents × Cents :=
  (max 0 (min montante execAnoAnterior), max 0 (montante - max 0 execAnoAnterior))

theorem n9_soma (m e : Int) (hm : 0 ≤ m) (he : 0 ≤ e) :
    (repartecompetencia5 m e).1 + (repartecompetencia5 m e).2 = m := by
  unfold repartecompetencia5 Cents; simp only; omega

/-! ## Art. 7 — available funds -/

/-- Source: DL 33/2018 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The own-revenue forecast is corrected by the
negative deviation between earlier forecasts and revenue collected; a surplus does not raise it. -/
def previsaoCorrigida (previsao previsoesAnteriores cobrado : Cents) : Cents :=
  previsao - max 0 (previsoesAnteriores - cobrado)

theorem previsao_nunca_sobe (p a c : Int) : previsaoCorrigida p a c ≤ p := by
  unfold previsaoCorrigida Cents; omega

/-- Source: DL 33/2018 [decreto] art. 7 n.º 4 (vigor 1900-01-01). DGO communicates the monthly ceiling by day 20 of
the month. -/
def comunicacaoTempestiva (ano mes : Nat) (d : Date) : Bool :=
  d.y == ano && d.m == mes && d.d ≤ 20

/-- Source: DL 33/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). The communicated ceiling also caps withdrawals of
general-revenue funds by autonomous services and funds. -/
def levantamentoPermitido (levantado limite : Cents) : Bool := levantado ≤ limite

/-- Source: DL 33/2018 [decreto] art. 7 n.º 8 (vigor 1900-01-01). In 2018, 50 % of the amount requested in
reimbursement requests (MFEEE, Portugal 2020, QREN) may count as available funds, paid or not (10⁻⁵ cent). -/
def fdPedidoReembolso (ano : Nat) (solicitado : Cents) : Int :=
  if ano = 2018 then scaled solicitado 50000 else 0

/-- Source: DL 33/2018 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Once the invoices are certified, the certified
value counts, minus what was already counted under n.º 8 (10⁻⁵ cent). -/
def ajusteCertificacao (ano : Nat) (solicitado certificado : Cents) : Int :=
  scaled certificado cem - fdPedidoReembolso ano solicitado

theorem n9_ajuste_negativo (s c : Int) (h : 2 * c < s) : ajusteCertificacao 2018 s c < 0 := by
  simp [ajusteCertificacao, fdPedidoReembolso, scaled, cem]; omega

/-! ## Art. 12 — centralized appropriations -/

/-- Source: DL 33/2018 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Re-evaluation by the finance minister within 15
days of the request (day count supplied by the caller; the counting rule is not in this article). -/
def reavaliacaoTempestiva (diasDecorridos : Nat) : Bool := diasDecorridos ≤ 15

/-- Source: DL 33/2018 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Access to the LOE art. 10 n.º 9 centralized
appropriation: in every expense item proposed for reinforcement, corrected ≥ initial appropriation. Pairs are
(corrected, initial). -/
def acessoDotacaoCentralizada (rubricas : List (Cents × Cents)) : Bool :=
  rubricas.all fun (corr, ini) => decide (ini ≤ corr)

/-- Source: DL 33/2018 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Prior authorization of the finance minister is
needed for any alteration reducing an appropriation reinforced from that centralized appropriation. -/
def exigeAutorizacao12 (reduz reforcadaPelaCentralizada : Bool) : Bool := reduz && reforcadaPelaCentralizada

/-! ## Art. 13 — PREVPAP -/

/-- The benefit being suspended or ceased (art. 13 n.º 3). -/
inductive Prestacao13
  | rsi (montanteMensal : Cents)
  | desemprego (valorDiario : Cents)

/-- Source: DL 33/2018 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Monthly grant when the unemployment or RSI benefit
is suspended or ceased: the monthly RSI amount, or 30 times the daily unemployment benefit; n.º 2 and n.º 4: paid by the
promoter only until the end of the competition procedure. -/
def bolsa13 (p : Prestacao13) (suspensaOuCessada procedimentoTerminado : Bool) : Cents :=
  if suspensaOuCessada && !procedimentoTerminado then
    match p with
    | .rsi m => m
    | .desemprego d => 30 * d
  else 0

/-! ## Art. 14 — participatory budgets -/

/-- Mandatory contents of the despacho (art. 14 n.º 2). -/
structure Despacho14 where
  programa : Bool
  ministerio : Bool
  projeto : Bool
  entidadeGestora : Bool
  valorGlobal : Bool

/-- Source: DL 33/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The despacho must identify programme, ministry,
project, managing entity and global value. -/
def despachoCompleto (d : Despacho14) : Bool :=
  d.programa && d.ministerio && d.projeto && d.entidadeGestora && d.valorGlobal

/-- Source: DL 33/2018 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Transition of balances is authorized within the
charge-sharing period and up to one more economic year. -/
def transicaoAutorizada14 (anoSaldo anoFimReparticao : Nat) : Bool := anoSaldo ≤ anoFimReparticao + 1

/-- Source: DL 33/2018 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Spending of transited balances needs the finance
minister's authorization, given during January. -/
def aplicacaoSaldos14 (autorizado : Bool) (dataAutorizacao : Date) : Bool := autorizado && dataAutorizacao.m == 1

/-! ## Art. 16 — delivery of balances -/

/-- The exceptions of art. 16 n.º 2 a) to g). -/
inductive Excecao16
  | contrapartidaNacional | ensinoSuperior | loe193 | defesaNacionalAutorizada | camoesRedeExterna
  | fundoAzul | fspt2017
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Deadline for delivering general-revenue balances:
15 working days after publication. -/
def prazoEntrega (feriados : List Date) : Date := addWorkingDays feriados publicacao 15 60

/-- Source: DL 33/2018 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Balances of general-revenue origin must be
delivered to the Treasury, unless one of the exceptions a) to g) applies. -/
def deveEntregar16 (origemRG : Bool) (exc : Option Excecao16) : Bool := origemRG && exc.isNone

example : prazoEntrega [] = ⟨2018, 6, 5⟩ := by decide +kernel

/-! ## Art. 17 — transition of balances -/

/-- Where a 2017 balance of the kinds listed in art. 17 n.º 1 goes. -/
inductive Destino17 | transitaPara2018 | igfss
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Balances from the social-security budget not
originating in State general revenue (directly or through transfers financed by it) go to IGFSS; n.º 4 excepts SCML;
otherwise n.º 1: they transit to 2018. -/
def destino17 (origemSegurancaSocial scml : Bool) : Destino17 :=
  if origemSegurancaSocial && !scml then .igfss else .transitaPara2018

/-- Source: DL 33/2018 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Non-consigned balances are reduced by the
descativações and provisional-appropriation reinforcements of the previous year, when these were grounded on
non-collection of own revenue; that amount goes to the Treasury. -/
def entregaN2 (saldo descativacoes reforcos : Cents) (consignado fundamentoNaoCobranca : Bool) : Cents :=
  if !consignado && fundamentoNaoCobranca then max 0 (min saldo (descativacoes + reforcos)) else 0

/-- Source: DL 33/2018 [decreto] art. 17 n.º 8 (vigor 1900-01-01). Integration in the State Budget by 2018-05-31. -/
def prazoIntegracao17 : Date := ⟨2018, 5, 31⟩

/-- Source: DL 33/2018 [decreto] art. 17 n.º 9 (vigor 1900-01-01). Return of 2017 released credits not used by
2018-02-14; n.º 10: 2018 credits by 2019-02-14. -/
def prazoDevolucaoCreditos (anoCreditos : Nat) : Option Date :=
  if anoCreditos = 2017 then some ⟨2018, 2, 14⟩ else if anoCreditos = 2018 then some ⟨2019, 2, 14⟩ else none

theorem n9_prazo_anterior_publicacao : ∃ d, prazoDevolucaoCreditos 2017 = some d ∧ d < publicacao :=
  ⟨⟨2018, 2, 14⟩, rfl, by decide⟩

theorem n2_entrega_ate_saldo (s a b : Int) (c f : Bool) : entregaN2 s a b c f ≤ max 0 s := by
  unfold entregaN2 Cents; split <;> omega

/-! ## Art. 18 — use of balances -/

/-- Sources of balances listed in art. 18 n.º 2. -/
inductive Fonte18 | fundosEuropeus | lpm_adse_lpi_lim | consular | bei_bdce | act | outra
  deriving DecidableEq, Repr

/-- Who authorizes spending of a transited balance. -/
inductive Autoridade18 | financas | tutela | tutelaComAutorizacaoPreviaFinancas
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The supervising minister authorizes for the
listed sources when the alínea's condition holds (same activities; sale-of-property counterpart; additional MNE
cativação; non-effective expense; personnel expense); d) still needs prior finance authorization for the LOE art. 129
limit; otherwise n.º 1: the finance minister. -/
def autoridade18 (f : Fonte18) (condicaoAlinea : Bool) : Autoridade18 :=
  match f with
  | .outra => .financas
  | .bei_bdce => if condicaoAlinea then .tutelaComAutorizacaoPreviaFinancas else .financas
  | _ => if condicaoAlinea then .tutela else .financas

/-! ## Art. 22 — year-end deadlines -/

/-- Source: DL 33/2018 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Credit-release and transfer requests must reach
DGO by 2018-12-17 (n.º 2: 2018-12-26 for the energy-sector extraordinary contribution), save justified and
authorized exceptional cases. -/
def pedidoTempestivo22 (d : Date) (cese excecionalAutorizado : Bool) : Bool :=
  excecionalAutorizado || decide (d ≤ (if cese then ⟨2018, 12, 26⟩ else ⟨2018, 12, 17⟩))

/-- Source: DL 33/2018 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Payment means issued by 2018-12-28; re-emissions
referred to 2018-12-31 allowed, with n.º 4 effective value date at most 2019-01-07. -/
def pagamentoValido22 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then decide (dataValor ≤ ⟨2019, 1, 7⟩) else decide (emissao ≤ ⟨2018, 12, 28⟩)

/-- Source: DL 33/2018 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Payment authorizations not paid by 2019-01-07
lapse. -/
def autorizacaoCaducada (pagamento : Option Date) : Bool :=
  match pagamento with
  | none => true
  | some p => decide (⟨2019, 1, 7⟩ < p)

/-- Source: DL 33/2018 [decreto] art. 22 n.º 6 (vigor 1900-01-01). Revenue originated or authorized by 2018-12-31
may be collected by 2019-01-21 and count for 2018, with the finance minister's authorization. -/
def cobrancaRelevaPara2018 (origem cobranca : Date) (autorizado : Bool) : Bool :=
  decide (origem ≤ ⟨2018, 12, 31⟩) &&
    (decide (cobranca ≤ ⟨2018, 12, 31⟩) || (autorizado && decide (cobranca ≤ ⟨2019, 1, 21⟩)))

/-! ## Art. 24 — average payment periods -/

/-- Source: DL 33/2018 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Entities with an average payment period above 60
days must publish and update quarterly the list of debts overdue for more than 30 days (n.os 3 to 5: DGO, DGAL and
UTAM list those above 60 days). -/
def obrigadoDivulgar (pmpDias : Nat) : Bool := pmpDias > 60

/-- Source: DL 33/2018 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Debts to list: overdue for more than 30 days. -/
def dividasAListar (diasVencidas : List Nat) : List Nat := diasVencidas.filter (· > 30)

/-- Source: DL 33/2018 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Update due by the end of the month after the end
of quarter `q` (1 to 4) of year `ano`. -/
def prazoTrimestral (ano q : Nat) : Date :=
  if q ≥ 4 then ⟨ano + 1, 1, 31⟩
  else let m := 3 * q + 1; ⟨ano, m, Date.daysInMonth ano m⟩

example : prazoTrimestral 2018 1 = ⟨2018, 4, 30⟩ ∧ prazoTrimestral 2018 4 = ⟨2019, 1, 31⟩ := by decide

/-! ## Art. 25 — petty-cash and travel funds -/

/-- Source: DL 33/2018 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Petty-cash fund up to 1/12 of the item's
appropriation net of cativos. -/
def maneioDentroLimite (valor rubricaLiquida : Cents) : Bool := 12 * valor ≤ rubricaLiquida

/-- Source: DL 33/2018 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Travel and accommodation fund up to 1/12 of the
travel item net of cativos, with an annual maximum equal to the EU threshold in force (parameter). -/
def viagensDentroLimite (valor rubricaDeslocLiquida totalAnual limiarUE : Cents) : Bool :=
  12 * valor ≤ rubricaDeslocLiquida && totalAnual ≤ limiarUE

/-- Source: DL 33/2018 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Purposive reading: a fund above its own cap needs
the sectoral minister's authorization. `viagens` selects the n.º 2 fund. -/
def autorizacao25 (viagens : Bool) (valor rubrica totalAnual limiarUE : Cents) : Bool :=
  if viagens then !viagensDentroLimite valor rubrica totalAnual limiarUE else !maneioDentroLimite valor rubrica

/-- Literal reading of art. 25 n.º 3: authorization needed above the n.º 2 amount, for both funds. -/
def autorizacao25Literal (valor rubricaDesloc totalAnual limiarUE : Cents) : Bool :=
  !viagensDentroLimite valor rubricaDesloc totalAnual limiarUE

theorem n3_leituras_diferem :
    autorizacao25 false 100 1000 0 0 = true ∧ autorizacao25Literal 100 1200 0 0 = false := by decide

/-- Source: DL 33/2018 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Liquidation by 2019-01-09; 2019-01-30 for the
funds of the Armed Forces abroad and the PALOP/Timor-Leste military cooperation fund. -/
def prazoLiquidacao25 (forcasArmadasExterior : Bool) : Date :=
  if forcasArmadasExterior then ⟨2019, 1, 30⟩ else ⟨2019, 1, 9⟩

/-! ## Art. 34 — health-subsystem contributions -/

/-- Source: DL 33/2018 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Contributions due for absences under n.º 1 a) are
paid in monthly instalments of at most 3,5 % of base pay; n.º 3 extends this to the other health subsystems. -/
def prestacaoValida34 (prestacao remuneracaoBase : Cents) : Bool :=
  prestacao * cem ≤ remuneracaoBase * 3500

/-- Smallest number of monthly instalments compatible with the 3,5 % cap (base pay positive). -/
def minPrestacoes34 (divida remuneracaoBase : Cents) : Int :=
  let teto := remuneracaoBase * 3500
  (divida * cem + teto - 1) / teto

/-! ## Art. 37 — repayments and refunds -/

/-- Source: DL 33/2018 [decreto] art. 37 n.º 2 (vigor 1900-01-01). In 2018 a repayment to the State is due only if
the accumulated current-account amount reaches 20 €. -/
def reposicaoExigivel (acumulado : Cents) : Bool := acumulado ≥ 2000

/-- Source: DL 33/2018 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Minimum refund by the State: 10 €. -/
def devolucaoDevida (montante : Cents) : Bool := montante ≥ 1000

/-- Source: DL 33/2018 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Social security may retain benefit differentials
and pay as soon as they total at least 10 € per beneficiary and benefit. Returns (paid, still retained). -/
def pagamentoDiferencial (acumulado : Cents) (optaReter : Bool) : Cents × Cents :=
  if !optaReter || acumulado ≥ 1000 then (acumulado, 0) else (0, acumulado)

theorem retido_abaixo_10 (a : Cents) (o : Bool) : (pagamentoDiferencial a o).2 < 1000 ∨ (pagamentoDiferencial a o).2 = 0 := by
  unfold pagamentoDiferencial; split <;> simp_all

/-- Source: DL 33/2018 [decreto] art. 37 n.º 6 (vigor 1900-01-01). Social security may skip notifying undue
payments below 25 €, accumulating for three years, after which notification is made. -/
def notificacaoDevida (valor : Cents) (anosAcumulados : Nat) (optaNaoNotificar : Bool) : Bool :=
  !optaNaoNotificar || valor ≥ 2500 || anosAcumulados ≥ 3

/-! ## Art. 39 — vehicles -/

/-- Kinds of contract in art. 39 n.º 1. -/
inductive Contrato39 | aquisicao | permuta | aluguer (dias : Nat) | locacaoOperacional

/-- The exceptions of art. 39 n.º 1 a) to h). -/
inductive Excecao39 | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DL 33/2018 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Prior authorization of the finance minister for
State services' acquisition, exchange, rental over 60 days and operational leasing, save exceptions a) to h); n.º 15
dispenses MNE external services, cooperation projects and Camões external network vehicles. -/
def exigeAutorizacao39 (c : Contrato39) (exc : Option Excecao39) (dispensaN15 : Bool) : Bool :=
  let abrangido := match c with
    | .aluguer d => d > 60
    | _ => true
  abrangido && exc.isNone && !dispensaN15

/-- Situations of art. 39 n.º 2 that relieve the scrapping rule. -/
structure Veiculo39 where
  excecaoN1 : Option Excecao39
  eletrico100 : Bool
  rcm11A_49_2018 : Bool
  icnfRcm165 : Bool
  amaEspacoCidadao : Bool

/-- Source: DL 33/2018 [decreto] art. 39 n.º 2 (vigor 1900-01-01). In 2018, minimum vehicles to scrap per new
vehicle bought: 2; 1 for n.º 1 b) to f) and for 100 % electric; 0 for n.º 1 g), the RCM 11-A/2018 and 49/2018
vehicles, ICNF (RCM 165/2017) and AMA Espaço Cidadão Móvel; overlaps take the minimum; n.º 8 exceptional despacho
lifts the rule. -/
def abate39 (v : Veiculo39) (despachoExcecional : Bool) : Nat :=
  if despachoExcecional then 0
  else
    let zero := v.excecaoN1 == some .g || v.rcm11A_49_2018 || v.icnfRcm165 || v.amaEspacoCidadao
    let um := v.eletrico100 || (match v.excecaoN1 with
      | some .b | some .c | some .d | some .e | some .f => true
      | _ => false)
    if zero then 0 else if um then 1 else 2

/-- Source: DL 33/2018 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Scrapping within 30 days of delivery of the new
vehicle. -/
def prazoAbate39 (entrega : Date) : Date := entrega.addDays 30

theorem n2_sobreposicao_eletrico_lpm :
    abate39 ⟨some .g, true, false, false, false⟩ false = 0 ∧
    abate39 ⟨none, true, false, false, false⟩ false = 1 := by decide

theorem abate_ate_dois (v : Veiculo39) (b : Bool) : abate39 v b ≤ 2 := by
  unfold abate39; dsimp only; repeat' split
  all_goals omega

/-- Source: DL 33/2018 [decreto] art. 39 n.º 10 (vigor 1900-01-01). After ESPAP's communication of a SGPVE reporting
breach, the entity has 15 days to comply; n.º 11: acquisitions are suspended until compliance, unless n.º 12 allows
continuation by exceptional despacho. -/
def aquisicaoSuspensa (incumprimentoPendente despachoContinuidade : Bool) : Bool :=
  incumprimentoPendente && !despachoContinuidade

/-- Source: DL 33/2018 [decreto] art. 39 n.º 10 (vigor 1900-01-01). Deadline: 15 days after the communication. -/
def prazoRegularizacao39 (comunicacao : Date) : Date := comunicacao.addDays 15

/-- Source: DL 33/2018 [decreto] art. 39 n.º 5 (vigor 1900-01-01). State-sector companies need the finance minister's
authorization (after ESPAP opinion) for vehicles not foreseen in their plans as indispensable to the operational
fleet (n.º 4). -/
def empresaExigeAutorizacao (imprescindivelEPrevisto : Bool) : Bool := !imprescindivelEPrevisto

/-! ## Art. 42 — transfers to foundations -/

/-- Source: DL 33/2018 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Transfers need a prior IGF parecer within 20 days
(regions and local authorities exempt); n.º 2 silence after the deadline has the CPA art. 92 n.º 5 effects
(`efeitoSilencioPermite`, parameter); n.º 3 every transfer also needs the foundation to be registered. -/
def transferenciaPermitida (regiaoOuAutarquia parecerFavoravel : Bool) (diasSemParecer : Nat)
    (efeitoSilencioPermite registada : Bool) : Bool :=
  (regiaoOuAutarquia || parecerFavoravel || (diasSemParecer > 20 && efeitoSilencioPermite)) && registada

theorem regiao_isenta_parecer_nao_registo :
    transferenciaPermitida true false 0 false true = true ∧
    transferenciaPermitida true true 0 true false = false := by decide

/-! ## Art. 43 — public works contracts -/

/-- Source: DL 33/2018 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Urgent public tender for works contracts allowed
when the project is co-financed by non-reimbursable EU/international funds, the value is below the CCP art. 474 n.º 3
a) amount (parameter) and the award criterion is that of CCP art. 74 n.º 1 b); n.º 7 extends it to local government. -/
def concursoUrgentePermitido (cofinanciado : Bool) (valor limite474 : Cents) (criterio74b : Bool) : Bool :=
  cofinanciado && valor < limite474 && criterio74b

/-- Source: DL 33/2018 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Minimum period for tenders in that procedure: 15
days. -/
def prazoPropostasValido (dias : Nat) : Bool := dias ≥ 15

/-- Source: DL 33/2018 [decreto] art. 43 n.º 4 (vigor 1900-01-01). In 2018, DGRM and port authorities may use
negotiation or prior consultation for urgent port protection and dredging works above the CCP art. 19 c) limit, up to
the EU thresholds (parameters). -/
def negociacaoPortuaria (ano : Nat) (entidadeElegivel obraUrgente : Bool) (valor limite19c limiarUE : Cents) : Bool :=
  ano = 2018 && entidadeElegivel && obraUrgente && limite19c < valor && valor ≤ limiarUE

/-- Source: DL 33/2018 [decreto] art. 43 n.º 5 (vigor 1900-01-01). In 2018, AICEP may use negotiation or prior
consultation up to the EU thresholds for the Expo Dubai 2020 pavilion works. -/
def negociacaoExpoDubai (ano : Nat) (aicepPavilhao : Bool) (valor limiarUE : Cents) : Bool :=
  ano = 2018 && aicepPavilhao && valor ≤ limiarUE

/-- Source: DL 33/2018 [decreto] art. 43 n.º 6 (vigor 1900-01-01). In 2018, planning and infrastructure entities may
use direct award up to the EU thresholds for fuel-management strip clearing. -/
def ajusteDiretoFaixas (ano : Nat) (entidadeElegivel limpezaFaixas : Bool) (valor limiarUE : Cents) : Bool :=
  ano = 2018 && entidadeElegivel && limpezaFaixas && valor ≤ limiarUE

end Law.Acts.DL_33_2018.P019
