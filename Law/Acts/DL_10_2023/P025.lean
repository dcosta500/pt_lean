import Law.Common

/-!
# DL 10/2023 (execution of the 2023 State Budget), batch 025: arts. 3 to 41

## Articles formalized
art. 3 (sanctions: cumulative effects, 1 % retention of the tax-revenue appropriation net of cativos after three
breaches, personnel exception, next-month restoration, only 90 % when the breach is repeated, no DGO processing on
information-duty breaches), 5 (cativação of the excess over 104 % of the December 2022 execution, of any increase in
variable allowances, exceptions of n.º 2, 40 % cativação on paper and printing with its exceptions, 20 %
descativação for dematerialisation, redistribution keeping cativos per source and rubric, revenue-compensated
increase, delegation up to the previous year's execution), 7 (available funds: monthly DGO ceiling by day 20, also a
ceiling for tax-revenue withdrawals, distribution by the coordinator, own-revenue forecast corrected by the negative
deviation, 50 % of reimbursement requests, certified value net of what was already counted), 12 (centralized
appropriations: joint despacho conditions, prior authorization for counterpart reductions in Mar 2020 / PDR 2020,
15-day reassessment, corrected ≥ initial appropriation for access to the n.º 10 appropriation, prior authorization
for reducing reinforced lines), 13 (PREVPAP budget changes with dispensation of the additional cativo; monthly grant
equal to the RSI amount or 30 × the daily unemployment benefit, until the end of the procedure), 15 (participatory
budgets: mandatory despacho content, balance carry-over up to one more year, January authorization), 19 (carry-over
of 2022 balances: eligible kinds, deductions of provisional-appropriation reinforcements and descativações for
non-consigned balances, social-security-origin balances to IGFSS except SCML, special integrations, deadlines
2023-06-30 and 2024-01-31), 20 (who authorizes spending of carried-over balances), 24 (year-end deadlines: 15 / 27
December, 2024-01-15, lapse, 18 January collection, last working day for EU-funded payments), 26 (average payment
period above 60 days: quarterly list of debts due for more than 30 days by the end of the following month; DGO /
DGAL / UTAM lists), 27 (petty-cash and travel funds: three twelfths of the net rubric, EU threshold as yearly
ceiling for travel funds, authorization above, settlement by 9 / 30 January), 35 (ADSE instalments up to 3,5 % of
base pay), 38 (minimum amounts 20 €, 10 €, 10 €, 25 € with three-year accumulation), 40 (restitution of amounts
collected in tax enforcement: 30-day and 5-day periods, when AT restitutes from its own revenue, costs, recovery),
41 (vehicles: prior authorization and exceptions, scrapping ratios, 30 days, reporting failures and suspension,
mandatory scrapping of vehicles over 20 years with under 6000 km/year).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`, 1 % = 1000). Products `Cents × Rate` are kept exact in
  units of 10⁻⁵ cent (`Law.scaled`); the statute never says how to round.
* Art. 5 n.º 1 a) "os valores que ... excedam em 4 % o valor global" is read as the part of the budget above
  104 % of the December 2022 execution (`cativo5a`). b) is the whole increase in variable allowances.
* Art. 5 n.º 4 "descativação de 20 % das despesas": reading A (adopted) is 20 % of the expense, leaving 20 %
  cativo; reading B is 20 % of the cativo, leaving 32 % (`n5_4_leituras_diferem`).
* Art. 7 n.º 9 replaces the 50 % of n.º 8 by the certified value: the increment can be negative when less than half
  of the request is certified (`n7_9_incremento_negativo`); the total counted is always the certified value.
* Art. 19 n.os 2 and 3 are applied in that order, each capped at what is left of the balance.
* Art. 20 n.º 2 b): the DGO validation ("até 30 dias após a prestação de contas") is attached to the LPM balances.
* Art. 24 n.º 8 "último dia útil do ano" is a parameter (holidays are outside the DB text).
* Art. 41 n.º 2: the alíneas overlap (see Findings). Adopted reading: n.º 14 first, then the smallest minimum among
  the applicable alíneas (the zero-scrapping alíneas name narrower groups), default two.

## Comparison with the 2022 text
DL 53/2022 art. 5 n.º 1 (read in this session) set the cativação at the excess over 102 % of the 2019 execution.
For the same base the 2023 rule never cativa more, and cativa strictly less whenever the budget exceeds 102 % of a
positive base (`cativo2023_le_2022`, `cativo2023_lt_2022`).

## Notes (not findings)
* Art. 27 n.º 3 "por montante superior ao referido no número anterior": read literally, the authorization threshold
  for petty-cash funds (n.º 1) would be the travel-fund amount of n.º 2. The same words are in DL 53/2022 art. 27
  n.º 3. We adopt "the limit of the respective number" and show where the readings differ (`n27_leituras_diferem`).
* Art. 24 n.os 1 to 3 speak of "ano em curso", while n.os 4 and 8 fix 2024-01-15 and the end of 2023.
* Art. 5 n.º 4 says the descativação "deve ser concedida", n.º 5 still requires a despacho of the finance member.
* Art. 3 n.º 1 c) matches DL 53/2022 art. 3 n.º 1 c) except for the added "nos termos a definir pela DGO".
* Art. 41 n.º 2 puts two other vehicles under two rules, and in both one of them is the special
  rule. Vehicles of n.º 1 e) (cooperation projects) fall under n.º 2 a), but n.º 14 says that those
  of partner countries «ficam dispensadas do disposto nos n.os 1 e 2»
  (`n41_cooperacao_n14_dispensa_afasta_minimo`). A 100 % electric vehicle of the Lei de Programação
  Militar falls under n.º 2 b) and c), and c), written for the vehicles of n.º 1 f), prevails
  (`n41_eletrico_lpm_consta_de_b_e_c`).

## Findings
* `n41_conflito_alinea_c`: depends on the reading. Art. 41 n.º 2 a) covers the vehicles of
  «alíneas b), c), d) e e) do número anterior», for which «é abatido no mínimo um veículo», and
  n.º 2 e) those of «a alínea c) do número anterior e aos adquiridos pela ANEPC» for certain ends,
  for which «não se aplica a regra do abate mínimo». The vehicles of n.º 1 c) (fire-fighting) are
  in both. DL 53/2022 art. 40 n.º 2 has the same two alíneas.
  - both alíneas apply to all the vehicles of alínea c), and nothing in the article chooses: a
    minimum of one and no minimum for the same vehicle;
  - alínea e) is a special rule for vehicles of alínea c), or for part of them, and sets alínea a)
    aside for these: no minimum applies. No defect.

## Left out
Art. 3 n.º 1 a) (referral to Lei 98/97); art. 7 n.os 1, 2, 7 (fixing by the finance member, compatibilization by
portaria); art. 12 n.º 1 (competences beyond the conditions encoded); art. 13 n.os 1, 5 (referrals); art. 15 n.º 1
a) to c) (form of the authorization); art. 26 n.os 1, 6, 7 (reporting, contract clauses, circuits); art. 38 n.os 1, 5;
art. 40 n.os 13, 15 (title, definition); art. 41 n.os 3 to 6, 8, 12, 13, 16, 17 (competences, documents, liability).
-/

namespace Law.Acts.DL_10_2023.P025

open Law

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Positive part. -/
def pos (x : Int) : Int := if x < 0 then 0 else x

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## Art. 3 -/

/-- Source: DL 10/2023 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cumulative effects of a breach of the budget
execution rules: financial liability (a), no temporary increase of available funds (b), 1 % retention after the
third breach, consecutive or not (c). -/
structure Efeitos3 where
  responsabilidadeFinanceira : Bool
  vedadoAumentoTemporarioFundos : Bool
  retencao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Effects triggered after `n` identified breaches
(any breach triggers a) and b); c) needs three, consecutive or interpolated). -/
def efeitos3 (n : Nat) : Efeitos3 :=
  { responsabilidadeFinanceira := decide (1 ≤ n)
    vedadoAumentoTemporarioFundos := decide (1 ≤ n)
    retencao := decide (3 ≤ n) }

/-- Source: DL 10/2023 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 3 n.º 2
(vigor 1900-01-01). Amount retained (10⁻⁵ cent): 1 % of the tax-revenue appropriation approved in the LOE, net of
cativos, excluding the amounts for personnel expenses; zero before the third breach. -/
def retencao3 (n : Nat) (dotacaoImpostos cativos pessoal : Cents) : Int :=
  if 3 ≤ n then scaled (dotacaoImpostos - cativos - pessoal) 1000 else 0

/-- Source: DL 10/2023 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Amount restored in the following month once
the breach is shown to have ceased: everything, or only 90 % when the breach is repeated. -/
def reposicao3 (retido : Int) (incumprimentoCessou reiterado : Bool) : Int :=
  if !incumprimentoCessou then 0
  else if reiterado then retido * 90 / 100 else retido

/-- Source: DL 10/2023 [decreto] art. 3 n.º 4 (vigor 1900-01-01). DGO processes from the entity are processed only
if it complies with the information duties of chapter VI. -/
def tramitaDGO (cumpreDeveresInformacao : Bool) : Bool := cumpreDeveresInformacao

/-- A repeated breach loses for good 0,1 % of the net tax appropriation (one tenth of the retention). -/
theorem perda_reiterada (n : Nat) (d c p : Cents) (h : 3 ≤ n) :
    retencao3 n d c p - reposicao3 (retencao3 n d c p) true true = scaled (d - c - p) 100 := by
  simp only [retencao3, reposicao3, h, if_true, scaled, Bool.not_true, Bool.false_eq_true, if_false]
  omega

/-- Personnel appropriations never enter the retention: raising them lowers it. -/
theorem retencao_decresce_pessoal (n : Nat) (d c p p' : Cents) (h : p ≤ p') :
    retencao3 n d c p' ≤ retencao3 n d c p := by
  unfold retencao3 scaled
  simp only [Cents] at *
  split <;> omega

/-! ## Art. 5 -/

/-- Source: DL 10/2023 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 5 n.º 2
(vigor 1900-01-01). Cativo (10⁻⁵ cent) on a grouping (personnel without variable allowances, other current
expenses, transfers outside general government): the budget above 104 % of the accumulated execution to December
2022; nothing when an exception of n.º 2 applies. -/
def cativo5a (excecaoN2 : Bool) (orcamento execucao2022 : Cents) : Int :=
  if excecaoN2 then 0 else pos (orcamento * cem - execucao2022 * (cem + 4000))

/-- Source: DL 10/2023 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Cativo (cents) on variable or occasional
allowances: the whole increase over the 2022 execution, excluding severance indemnities (pass amounts net of them). -/
def cativo5b (excecaoN2 : Bool) (orcamentoVariaveis execucaoVariaveis2022 : Cents) : Int :=
  if excecaoN2 then 0 else pos (orcamentoVariaveis - execucaoVariaveis2022)

/-- Source: DL 53/2022 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). The 2022 rule, for comparison: the budget
above 102 % of the 2019 execution. -/
def cativo5a2022 (excecaoN2 : Bool) (orcamento execucao2019 : Cents) : Int :=
  if excecaoN2 then 0 else pos (orcamento * cem - execucao2019 * (cem + 2000))

theorem cativo2023_le_2022 (e : Bool) (o b : Cents) (hb : 0 ≤ b) :
    cativo5a e o b ≤ cativo5a2022 e o b := by
  unfold cativo5a cativo5a2022 pos cem
  simp only [Cents, Rate] at *
  cases e <;> simp <;> split <;> split <;> omega

theorem cativo2023_lt_2022 (o b : Cents) (hb : 0 < b) (h : b * 102000 < o * 100000) :
    cativo5a false o b < cativo5a2022 false o b := by
  unfold cativo5a cativo5a2022 pos cem
  simp only [Cents, Rate] at *
  simp
  split <;> split <;> omega

/-- Source: DL 10/2023 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Paper, printing consumables, printers,
photocopiers, scanners and printing contracts: 40 % cativo, except contracts in force, Braille school books and use
for goods and services generating own revenue. -/
def sujeitoCativo5n3 (contratoEmVigor manuaisBraille geraReceitaPropria : Bool) : Bool :=
  !contratoEmVigor && !manuaisBraille && !geraReceitaPropria

/-- Source: DL 10/2023 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 5 n.º 4
(vigor 1900-01-01). Net cativo rate on those expenses, reading A: 40 %, less a descativação of 20 % of the expense
when linked to dematerialisation programmes. -/
def taxaCativo5n3 (sujeito desmaterializacao : Bool) : Rate :=
  if !sujeito then 0 else if desmaterializacao then 40000 - 20000 else 40000

/-- Reading B of art. 5 n.º 4: the descativação is 20 % of the cativo (40 % · 80 % = 32 %). -/
def taxaCativo5n3B (sujeito desmaterializacao : Bool) : Rate :=
  if !sujeito then 0 else if desmaterializacao then 40000 * 80 / 100 else 40000

theorem n5_4_leituras_diferem :
    taxaCativo5n3 true true = 20000 ∧ taxaCativo5n3B true true = 32000 := by decide

/-- Source: DL 10/2023 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Lifting or using the cativos of n.os 1 and 3
needs a despacho of the finance member. -/
def descativacaoValida (despachoFinancas : Bool) : Bool := despachoFinancas

/-- Source: DL 10/2023 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Redistribution among rubrics subject to cativos
is allowed iff the cativo amount is kept for every (funding source, rubric) key. -/
def redistribuicaoPermitida {K : Type} (chaves : List K) (antes depois : K → Cents) : Bool :=
  chaves.all (fun k => decide (antes k = depois k))

/-- Source: DL 10/2023 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Increase of an expense appropriation (also of
rubrics without cativos): sectoral despacho and compensation by revenue collected. -/
def aumentoDotacao5n7 (despachoSetorial : Bool) (aumento receitaCobrada : Cents) : Bool :=
  despachoSetorial && decide (aumento ≤ receitaCobrada)

/-- Who may authorize use of the appropriations of Lei 71/2018 art. 4 n.º 4 c). -/
inductive Autorizador5n8 where
  | dirigenteMaximo
  | membroSetorial
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Delegable to the head of the service up to the
previous year's execution; above it, the sectoral member of Government. -/
def autorizador5n8 (delegado : Bool) (montante execucaoAnoAnterior : Cents) : Autorizador5n8 :=
  if delegado && decide (montante ≤ execucaoAnoAnterior) then .dirigenteMaximo else .membroSetorial

/-! ## Art. 7 -/

/-- Source: DL 10/2023 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Deadline for the monthly DGO communication of
the ceiling per budget programme: day 20 of each month. -/
def prazoComunicacaoDGO (y m : Nat) : Date := ⟨y, m, 20⟩

/-- Source: DL 10/2023 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Own effective revenue forecast corrected by the
negative deviation between earlier monthly forecasts and revenue actually collected. -/
def previsaoCorrigida (previsao previsoesAnteriores cobradas : Cents) : Cents :=
  previsao - pos (previsoesAnteriores - cobradas)

/-- Source: DL 10/2023 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 7 n.º 6
(vigor 1900-01-01). Tax-revenue withdrawals of a financially autonomous entity stay within the communicated
ceiling; the coordinator's monthly distribution among the programme's entities does not exceed it. -/
def dentroLimite7 (limite levantamentos : Cents) (distribuicao : List Cents) : Bool :=
  decide (levantamentos ≤ limite) && decide (distribuicao.foldl (· + ·) 0 ≤ limite)

/-- Source: DL 10/2023 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Amount counted in available funds for
co-financed projects before certification: 50 % of the reimbursement requested, paid or not. -/
def fundosPedidoReembolso (pedido : Cents) : Int := scaled pedido 50000

/-- Source: DL 10/2023 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Once the invoices are certified or validated,
the further amount counted is the certified value less what n.º 8 already counted (10⁻⁵ cent). -/
def incrementoCertificado (pedido certificado : Cents) : Int :=
  certificado * cem - fundosPedidoReembolso pedido

theorem n7_total_certificado (p c : Cents) :
    fundosPedidoReembolso p + incrementoCertificado p c = c * cem := by
  unfold incrementoCertificado; omega

/-- If less than half the request is certified, n.º 9 lowers the available funds. -/
theorem n7_9_incremento_negativo (p c : Cents) (h : 2 * c < p) : incrementoCertificado p c < 0 := by
  unfold incrementoCertificado fundosPedidoReembolso scaled cem
  simp only [Cents, Rate] at *
  omega

/-! ## Art. 12 -/

/-- Source: DL 10/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Allocation of the LOE art. 8 n.º 4
appropriation: joint despacho, DGO opinion confirming no national counterpart in the 2023 budget (or otherwise
guaranteed) and the other requirements, and the managing body's proof of approved co-financing. -/
def afetacao12n1 (despachoConjunto parecerDGO comprovativoCofinanciamento : Bool) : Bool :=
  despachoConjunto && parecerDGO && comprovativoCofinanciamento

/-- Source: DL 10/2023 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Changes under LOE art. 8 n.º 5 reducing the
national counterpart and involving only Mar 2020 or PDR 2020 need prior joint authorization. -/
def precisaAutorizacao12n2 (reduzContrapartida soMar2020ouPDR2020 : Bool) : Bool :=
  reduzContrapartida && soMar2020ouPDR2020

/-- Source: DL 10/2023 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Deadline for the finance member's reassessment
of procedures authorized in 2022: 15 days after submission by the coordinating entity. -/
def prazoReavaliacao12 (submissao : Date) : Date := submissao.addDays 15

/-- Source: DL 10/2023 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Access to the LOE art. 8 n.º 10 centralized
appropriation: in every rubric proposed for reinforcement the corrected appropriation is not below the initial one. -/
def acessoDotacaoCentralizada (rubricas : List (Cents × Cents)) : Bool :=
  rubricas.all (fun r => decide (r.1 ≤ r.2))  -- (inicial, corrigida)

/-- Source: DL 10/2023 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Reducing an appropriation reinforced from a
centralized appropriation of LOE art. 8 needs prior authorization of the finance member. -/
def reducaoPermitida12 (reforcadaPorCentralizada autorizacaoFinancas : Bool) : Bool :=
  !reforcadaPorCentralizada || autorizacaoFinancas

/-! ## Art. 13 -/

/-- Source: DL 10/2023 [decreto] art. 13 n.º 1 (vigor 1900-01-01). PREVPAP budget changes reinforcing 01.01 and
01.03 against the rubrics of the previous tie are made without the additional personnel cativo. -/
def cativoAdicional13 (alteracaoPREVPAP : Bool) (cativoAdicional : Cents) : Cents :=
  if alteracaoPREVPAP then 0 else cativoAdicional

/-- Benefit that was suspended or ceased for a CEI / CEI+ holder. -/
inductive Prestacao13 where
  /-- rendimento social de inserção, monthly amount -/
  | rsi (mensal : Cents)
  /-- unemployment benefit, daily amount -/
  | desemprego (diario : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 13 n.º 4
(vigor 1900-01-01). Monthly grant paid by the promoting entity until the end of the recruitment procedure: the RSI
monthly amount, or the daily unemployment benefit × 30. -/
def bolsaMensal13 (p : Prestacao13) (procedimentoTerminou : Bool) : Cents :=
  if procedimentoTerminou then 0 else
  match p with
  | .rsi m => m
  | .desemprego d => d * 30

/-- Source: DL 10/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). CEI / CEI+ holders keep the Portaria 128/2009
arts. 13 and 14 support, paid in full by the promoting entity, until the end of the procedure. -/
def mantemApoios13 (abrangidoArt16Lei112_2017 procedimentoTerminou : Bool) : Bool :=
  abrangidoArt16Lei112_2017 && !procedimentoTerminou

/-! ## Art. 15 -/

/-- Source: DL 10/2023 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The authorizing despacho must identify the
programme, the government area, the project, the managing entity and the overall value. -/
def despachoCompleto15 (programa area projeto entidadeGestora valorGlobal : Bool) : Bool :=
  programa && area && projeto && entidadeGestora && valorGlobal

/-- Source: DL 10/2023 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Carry-over of balances is deemed authorized
within the charge-spreading period and up to one more economic year. -/
def transicaoAutorizada15 (anoInicio anoFim ano : Nat) : Bool :=
  decide (anoInicio ≤ ano ∧ ano ≤ anoFim + 1)

/-- Source: DL 10/2023 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Spending of carried-over balances needs the
finance member's authorization, given during January. -/
def autorizacaoSaldos15Valida (dataAutorizacao : Date) : Bool := decide (dataAutorizacao.m = 1)

/-! ## Art. 19 -/

/-- Kinds of balance listed in art. 19 n.º 1. -/
inductive TipoSaldo where
  | receitasProprias
  | impostosConsignados
  | fundoAzulReceitasProprias
  | creditoExterno
  | fundosEuropeusInternacionais
  | acaoSocialEscolar
  | outro
  deriving DecidableEq, Repr

/-- A 2022 balance of a central-administration entity. -/
structure Saldo19 where
  tipo : TipoSaldo
  valor : Cents
  consignado : Bool
  /-- from the social security budget, not from tax revenue, or via central-administration transfers so financed -/
  origemSegSocial : Bool
  scml : Bool
  /-- CPL (n.º 6), MFEEE predefined projects (n.º 7) or GEPAC tax revenue (n.º 12) -/
  integracaoEspecial : Bool
  reforcosProvisional : Cents
  excecaoAutorizadaN2 : Bool
  descativacoes : Cents
  descativacoesPorNaoCobranca : Bool
  deriving Repr

/-- Source: DL 10/2023 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 19 n.º 4
(vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Source: DL 10/2023 [decreto]
art. 19 n.º 6 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 19 n.º 7 (vigor 1900-01-01). Source: DL 10/2023
[decreto] art. 19 n.º 12 (vigor 1900-01-01). Whether the balance carries over to 2023: a listed kind or a special
integration, and not of social-security origin (unless SCML). -/
def transita19 (s : Saldo19) : Bool :=
  (s.tipo != .outro || s.integracaoEspecial) && !(s.origemSegSocial && !s.scml)

/-- Source: DL 10/2023 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 19 n.º 3
(vigor 1900-01-01). Amount delivered to the State treasury out of a carried-over non-consigned balance: first the
provisional-appropriation reinforcements of 2022 (unless exceptionally authorized), then the descativações of 2022
when grounded on non-collection of own revenue, each capped at what is left. -/
def entregueTesouro19 (s : Saldo19) : Cents :=
  if !transita19 s || s.consignado then 0 else
  let d2 := if s.excecaoAutorizadaN2 then 0 else min s.valor (max 0 s.reforcosProvisional)
  let d3 := if s.descativacoesPorNaoCobranca then min (s.valor - d2) (max 0 s.descativacoes) else 0
  d2 + d3

/-- Source: DL 10/2023 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Amount delivered to IGFSS: the whole balance of
social-security origin (other than SCML). -/
def entregueIGFSS19 (s : Saldo19) : Cents :=
  if s.origemSegSocial && !s.scml then s.valor else 0

/-- Source: DL 10/2023 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Amount that stays with the entity in 2023. -/
def transitaValor19 (s : Saldo19) : Cents :=
  if transita19 s then s.valor - entregueTesouro19 s else 0

theorem n19_entregue_entre_zero_e_saldo (s : Saldo19) (h : 0 ≤ s.valor) :
    0 ≤ entregueTesouro19 s ∧ entregueTesouro19 s ≤ s.valor := by
  unfold entregueTesouro19
  simp only [Cents] at *
  split
  · omega
  · split <;> split <;> omega

theorem n19_consignado_intacto (s : Saldo19) (ht : transita19 s = true) (hc : s.consignado = true) :
    transitaValor19 s = s.valor := by
  simp [transitaValor19, entregueTesouro19, ht, hc]

/-- A social-security-origin balance outside SCML never stays with the entity, whatever its kind. -/
theorem n19_segsocial_nao_transita (s : Saldo19) (h1 : s.origemSegSocial = true) (h2 : s.scml = false) :
    transitaValor19 s = 0 ∧ entregueIGFSS19 s = s.valor := by
  simp [transitaValor19, transita19, entregueIGFSS19, h1, h2]

/-- Source: DL 10/2023 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Deadline for integrating the balances of n.º 1
(and of art. 18 n.º 2) in the State Budget. -/
def prazoIntegracao19 : Date := ⟨2023, 6, 30⟩

/-- Source: DL 10/2023 [decreto] art. 19 n.º 9 (vigor 1900-01-01). Deadline for entities without financial
autonomy to return released credits not used in 2023 payments to the Entidade Contabilística Estado. -/
def prazoDevolucaoCreditos19 : Date := ⟨2024, 1, 31⟩

/-- Source: DL 10/2023 [decreto] art. 19 n.º 10 (vigor 1900-01-01). Balanced-budget rule of a higher-education
institution with autonomous units: checked on the whole institution; the breach is attributed to the autonomous
units whose own balance is negative. -/
def equilibrioIES (saldosUnidades : List Int) : Bool × List Nat :=
  (decide (0 ≤ saldosUnidades.foldl (· + ·) 0),
   ((List.range saldosUnidades.length).zip saldosUnidades).filterMap
     (fun p => if p.2 < 0 then some p.1 else none))

/-- Source: DL 10/2023 [decreto] art. 19 n.º 11 (vigor 1900-01-01). For SNS support-fund amounts, restitution to
ACSS is valid only after the balance has been integrated. -/
def restituicaoACSSValida (saldoIntegrado : Bool) : Bool := saldoIntegrado

/-! ## Art. 20 -/

/-- Origin of a carried-over balance, with the conditions of art. 20 n.º 2. -/
inductive Origem20 where
  | fundosEuropeus (mesmasAtividades : Bool)
  | lpm (validadoDGO : Bool)
  | adseSadAdm
  | dl54_2022
  | lim (contrapartidaAlienacao2023 saldoInicialObservado : Bool)
  | consular (impossivelRepatriar cativoAdicionalMNE : Bool)
  | emprestimoBEIouCEB (despesaNaoEfetiva : Bool)
  | outra
  deriving DecidableEq, Repr

inductive Autorizador20 where
  | financas
  | setorial
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 20 n.º 2
(vigor 1900-01-01). Who authorizes spending of a carried-over balance: the sectoral member for the n.º 2 origins
whose conditions hold, otherwise the finance member. -/
def autorizador20 : Origem20 → Autorizador20
  | .fundosEuropeus true => .setorial
  | .lpm true => .setorial
  | .adseSadAdm => .setorial
  | .dl54_2022 => .setorial
  | .lim true true => .setorial
  | .consular true true => .setorial
  | .emprestimoBEIouCEB true => .setorial
  | _ => .financas

/-- Source: DL 10/2023 [decreto] art. 20 n.º 2 d) (vigor 1900-01-01). BEI / CEB loan balances also need the finance
member's prior authorization (limit of LOE art. 99), on top of the sectoral one. -/
def precisaAutorizacaoPreviaFinancas20 : Origem20 → Bool
  | .emprestimoBEIouCEB _ => true
  | _ => false

/-- Source: DL 10/2023 [decreto] art. 20 n.º 2 b) (vigor 1900-01-01). Deadline of the DGO validation: 30 days after
the defence entities render accounts. -/
def prazoValidacaoDGO20 (prestacaoContas : Date) : Date := prestacaoContas.addDays 30

/-! ## Art. 24 -/

/-- Source: DL 10/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 24 n.º 2
(vigor 1900-01-01). A credit-release or fund-transfer request reaches DGO in time: by 15 December (27 December for
CESE revenue) of the current year, or later in a justified and authorized exceptional case. -/
def pedidoTempestivo24 (ano : Nat) (cese excecaoAutorizada : Bool) (entrada : Date) : Bool :=
  excecaoAutorizada || decide (entrada ≤ ⟨ano, 12, if cese then 27 else 15⟩)

/-- Source: DL 10/2023 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 24 n.º 8
(vigor 1900-01-01). Last day for issuing means of payment in central administration: 27 December, or the last
working day of 2023 for EU-funded project payments when exceptionally extended. -/
def limiteMeiosPagamento24 (ultimoDiaUtil2023 : Date) (fundosEuropeusAlargado : Bool) : Date :=
  if fundosEuropeusAlargado then ultimoDiaUtil2023 else ⟨2023, 12, 27⟩

/-- Source: DL 10/2023 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 24 n.º 5
(vigor 1900-01-01). A payment authorization lapses if not paid by 2024-01-15 (latest value date of re-issued
payment files). -/
def autorizacaoCaduca24 (pago : Option Date) : Bool :=
  match pago with
  | none => true
  | some d => decide (⟨2024, 1, 15⟩ < d)

/-- Source: DL 10/2023 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 24 n.º 7
(vigor 1900-01-01). Revenue collected counts in year `ano`: received in `ano`, or — for an entity without financial
autonomy, revenue originated or authorized by 31 December, with the finance member's authorization — received by
18 January of the following year. -/
def receitaReleva24 (ano : Nat) (recebimento origem : Date) (semAutonomia autorizacao : Bool) : Bool :=
  decide (recebimento.y = ano) ||
  (semAutonomia && autorizacao && decide (origem ≤ ⟨ano, 12, 31⟩) && decide (recebimento.y = ano + 1) &&
    decide (recebimento ≤ ⟨ano + 1, 1, 18⟩))

/-- The CESE request deadline is the same day as the general deadline for issuing payment means. -/
theorem n24_cese_coincide_pagamentos (u : Date) :
    pedidoTempestivo24 2023 true false ⟨2023, 12, 27⟩ = true ∧
    limiteMeiosPagamento24 u false = ⟨2023, 12, 27⟩ :=
  ⟨by decide, by simp [limiteMeiosPagamento24]⟩

/-! ## Art. 26 -/

/-- Source: DL 10/2023 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Duty to publish the list of debts: average
payment period above 60 days. -/
def obrigadoDivulgar26 (pmpDias : Nat) : Bool := decide (60 < pmpDias)

/-- Source: DL 10/2023 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Debts to list: certain, liquid and due for more
than 30 days. -/
def dividaAListar26 (diasVencida : Nat) : Bool := decide (30 < diasVencida)

/-- Source: DL 10/2023 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Deadline of the quarterly update for quarter
`q` (1 to 4) of year `y`: end of the month after the quarter. -/
def prazoDivulgacao26 (y q : Nat) : Date :=
  if q = 4 then fimDoMes (y + 1) 1 else fimDoMes y (3 * q + 1)

/-- Source: DL 10/2023 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 26 n.º 4
(vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 26 n.º 5 (vigor 1900-01-01). DGO (services, autonomous regions),
DGAL (municipalities) and UTAM (public companies) list quarterly the entities whose average payment period exceeds
60 days. -/
def constaListaPublica26 (pmpDias : Nat) : Bool := decide (60 < pmpDias)

/-! ## Art. 27 -/

/-- Source: DL 10/2023 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Petty-cash fund within three twelfths of the
respective rubric, net of cativos. -/
def dentroLimiteManeio (fundo rubricaLiquida : Cents) : Bool := decide (12 * fundo ≤ 3 * rubricaLiquida)

/-- Source: DL 10/2023 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Travel and accommodation fund within three
twelfths of the travel rubric net of cativos and, per year, within the EU threshold of Directive 2014/24/EU art. 4 b)
(parameter); it is additional to the petty-cash fund. -/
def dentroLimiteViagens (fundo rubricaDeslocacoesLiquida anualAcumulado limiarUE : Cents) : Bool :=
  decide (12 * fundo ≤ 3 * rubricaDeslocacoesLiquida) && decide (anualAcumulado ≤ limiarUE)

/-- Source: DL 10/2023 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Constitution of a fund: within its limit, or
above it with the sectoral member's authorization (adopted reading: the limit of the respective number). -/
def constituicaoPermitida27 (dentroLimite autorizacaoSetorial : Bool) : Bool :=
  dentroLimite || autorizacaoSetorial

/-- Literal reading of art. 27 n.º 3 for a petty-cash fund: authorization needed only above the n.º 2 amount. -/
def maneioPrecisaAutorizacaoLiteral (fundo rubricaDeslocacoesLiquida : Cents) : Bool :=
  decide (3 * rubricaDeslocacoesLiquida < 12 * fundo)

/-- Under the literal reading a petty-cash fund over its own n.º 1 limit but within the travel-fund amount would
not need the authorization that the adopted reading requires. -/
theorem n27_leituras_diferem :
    dentroLimiteManeio 1000 1200 = false ∧ maneioPrecisaAutorizacaoLiteral 1000 4000 = false := by decide

/-- Source: DL 10/2023 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Settlement deadline of funds constituted in year
`ano`: 9 January of the next year; 30 January for Armed Forces abroad petty-cash funds and the PALOP / East Timor
technical-military cooperation fund. -/
def prazoLiquidacao27 (ano : Nat) (forcasArmadasOuCTM : Bool) : Date :=
  ⟨ano + 1, 1, if forcasArmadasOuCTM then 30 else 9⟩

/-! ## Art. 35 -/

/-- Source: DL 10/2023 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 35 n.º 3
(vigor 1900-01-01). Monthly instalment of ADSE (and other public health subsystem) contributions due under n.º 1 a)
is at most 3,5 % of base pay. -/
def prestacaoValida35 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * cem ≤ scaled remuneracaoBase 3500)

/-- Source: DL 10/2023 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Contributions are due even without work, for
the Lei 4/2007 art. 52 contingencies (paid on return to work, or during absence on the worker's initiative) and the
Lei 4/2009 art. 13 contingencies (deducted from pay or subsidy). -/
def descontoDevido35 (eventualidadeLei4_2007 eventualidadeLei4_2009 : Bool) : Bool :=
  eventualidadeLei4_2007 || eventualidadeLei4_2009

/-- Fewest months needed to pay a debt at the 3,5 % cap (base pay positive). -/
def mesesMinimos35 (divida base : Nat) : Nat := (divida * 100000 + base * 3500 - 1) / (base * 3500)

theorem n35_meses_minimos_suficientes (d b : Nat) (hb : 0 < b) :
    d * 100000 ≤ mesesMinimos35 d b * (b * 3500) := by
  unfold mesesMinimos35
  have hp : 0 < b * 3500 := by omega
  generalize hk : b * 3500 = k at *
  have h1 := Nat.div_add_mod (d * 100000 + k - 1) k
  have h2 := Nat.mod_lt (d * 100000 + k - 1) hp
  generalize (d * 100000 + k - 1) / k = q at *
  generalize (d * 100000 + k - 1) % k = r at *
  rw [Nat.mul_comm] at h1
  omega

/-! ## Art. 38 -/

/-- Source: DL 10/2023 [decreto] art. 38 n.º 2 (vigor 1900-01-01). A refund to the State is due once the amount
accumulated in current account for the year reaches 20 €. -/
def reposicaoDevida38 (acumulado : Cents) : Bool := decide (2000 ≤ acumulado)

/-- Source: DL 10/2023 [decreto] art. 38 n.º 3 (vigor 1900-01-01). The State returns amounts of at least 10 €. -/
def devolucaoDevida38 (montante : Cents) : Bool := decide (1000 ≤ montante)

/-- Source: DL 10/2023 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 38 n.º 5
(vigor 1900-01-01). Social security may hold benefit differentials until they total 10 € per beneficiary and
benefit; held amounts are not payments in arrears. -/
def pagaDiferencial38 (optaReter : Bool) (acumulado : Cents) : Bool :=
  !optaReter || decide (1000 ≤ acumulado)

/-- Source: DL 10/2023 [decreto] art. 38 n.º 6 (vigor 1900-01-01). Social security may skip notifying undue
benefits under 25 €; they accumulate for three years, then the balance is notified. -/
def notifica38 (optaNaoNotificar : Bool) (montante : Cents) (anosAcumulados : Nat) : Bool :=
  !optaNaoNotificar || decide (2500 ≤ montante) || decide (3 ≤ anosAcumulados)

/-- Between 10 € and 25 € social security must pay what it owes (once accumulated) but may leave undue amounts it
is owed un-notified. -/
theorem n38_assimetria :
    pagaDiferencial38 true 1500 = true ∧ notifica38 true 1500 0 = false := by decide

/-! ## Art. 40 -/

/-- Source: DL 10/2023 [decreto] art. 40 n.º 5 (vigor 1900-01-01). End of the 30 days the revenue holder has, from
AT's notification of the final judgment, to annul the act and restitute. -/
def prazoEntidade40 (notificacao : Date) : Date := notificacao.addDays 30

/-- Source: DL 10/2023 [decreto] art. 40 n.º 7 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 9
(vigor 1900-01-01). End of the five days to say whether payment occurred (after the enforcement body's or the head of
service's notice). -/
def prazoResposta40 (notificacao : Date) : Date := notificacao.addDays 5

/-- Source: DL 10/2023 [decreto] art. 40 n.º 7 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 8
(vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 9 (vigor 1900-01-01). Source: DL 10/2023 [decreto]
art. 40 n.º 10 (vigor 1900-01-01). AT restitutes from its own revenue when payment was not shown within the 30 days,
the five-day answer was negative or missing, and either the head of service did not repeat the notice or the
repeated notice also got a negative or no answer. -/
def atRestitui40 (pagamentoDemonstrado30 respostaPositiva1 notificacaoRepetida respostaPositiva2 : Bool) : Bool :=
  !pagamentoDemonstrado30 && !respostaPositiva1 && (!notificacaoRepetida || !respostaPositiva2)

/-- Source: DL 10/2023 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 4
(vigor 1900-01-01). AT returns the costs on total annulment or extinction of the enforcement; the revenue holder
must reimburse AT when the cause of annulment is attributable to it. -/
def custas40 (anulacaoTotal extincao causaImputavelEntidade : Bool) : Bool × Bool :=
  (anulacaoTotal || extincao, (anulacaoTotal || extincao) && causaImputavelEntidade)

/-- Who bears the restitution, interest and indemnities. -/
inductive Pagador40 where
  | entidadeTitular
  | at
  deriving DecidableEq, Repr

/-- Source: DL 10/2023 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 2
(vigor 1900-01-01). The revenue holder restitutes and pays interest and indemnities when the revenue is not
administered by AT and was already transferred to it; otherwise the regime does not apply (AT). -/
def pagador40 (receitaAdministradaPelaAT jaTransferida : Bool) : Pagador40 :=
  if !receitaAdministradaPelaAT && jaTransferida then .entidadeTitular else .at

/-- Source: DL 10/2023 [decreto] art. 40 n.º 11 (vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 12
(vigor 1900-01-01). Source: DL 10/2023 [decreto] art. 40 n.º 14 (vigor 1900-01-01). After restituting in full, AT
claims reimbursement; if unpaid it is collected in tax enforcement; recovered amounts are AT own revenue. -/
def cobrancaCoerciva40 (restituicaoIntegral reembolsado : Bool) : Bool :=
  restituicaoIntegral && !reembolsado

/-- An answer that payment occurred, at either stage, stops AT from restituting. -/
theorem n40_resposta_positiva_extingue (a b : Bool) :
    atRestitui40 a true b true = false ∧ atRestitui40 a b true true = false := by
  cases a <;> cases b <;> decide

/-! ## Art. 41 -/

/-- Kind of transaction under art. 41 n.º 1. -/
inductive Operacao41 where
  | aquisicao
  | permuta
  | aluguer (dias : Nat)
  | locacaoOperacional
  deriving DecidableEq, Repr

/-- Characteristics of a State vehicle procedure relevant to art. 41. -/
structure Veiculo41 where
  /-- n.º 1 a): already authorized by portaria de extensão de encargos -/
  portaria : Bool := false
  /-- n.º 1 b) sovereignty / authority functions -/
  n1b : Bool := false
  /-- n.º 1 c) fire prevention and fighting (ANEPC, ICNF, AGIF) -/
  n1c : Bool := false
  /-- n.º 1 d) SNS emergency / home care -/
  n1d : Bool := false
  /-- n.º 1 e) cooperation and development aid, used in partner countries -/
  n1e : Bool := false
  /-- n.º 1 f) national defence financed by the LPM -/
  n1f : Bool := false
  /-- n.º 1 g) SCML -/
  n1g : Bool := false
  /-- n.º 1 h) SUCH -/
  n1h : Bool := false
  eletrico100 : Bool := false
  /-- n.º 2 d): expense authorized by RCM 11-A/2018, 49/2018 or 8/2019 -/
  rcm : Bool := false
  /-- n.º 2 e): ANEPC, Força Especial de Bombeiros / operational structure -/
  anepcFEB : Bool := false
  /-- n.º 2 f): AMA Espaço Cidadão Móvel -/
  amaEspacoCidadao : Bool := false
  /-- n.º 14: MNE external services, cooperation / humanitarian projects in partner countries, Camões network -/
  n14 : Bool := false
  deriving Repr

/-- Source: DL 10/2023 [decreto] art. 41 n.º 1 (vigor 2023-07-15). Source: DL 10/2023 [decreto] art. 41 n.º 14
(vigor 2023-07-15). Prior authorization of the shared-services member is needed for acquisition, exchange,
operating lease, and rental over 60 days, except the procedures of a) to h) and the vehicles of n.º 14. -/
def precisaAutorizacao41 (op : Operacao41) (v : Veiculo41) : Bool :=
  let abrangida := match op with
    | .aluguer dias => decide (60 < dias)
    | _ => true
  abrangida && !(v.portaria || v.n1b || v.n1c || v.n1d || v.n1e || v.n1f || v.n1g || v.n1h || v.n14)

/-- Source: DL 10/2023 [decreto] art. 41 n.º 2 (vigor 2023-07-15). The scrapping minima stated by each alínea of
n.º 2 that applies to the vehicle (literal reading; the default two when none applies). -/
def minimosAbate41 (v : Veiculo41) : List Nat :=
  let l := (if v.n1b || v.n1c || v.n1d || v.n1e then [1] else []) ++
    (if v.eletrico100 then [1] else []) ++
    (if v.n1f then [0] else []) ++
    (if v.rcm then [0] else []) ++
    (if v.n1c || v.anepcFEB then [0] else []) ++
    (if v.amaEspacoCidadao then [0] else [])
  if l.isEmpty then [2] else l

/-- Source: DL 10/2023 [decreto] art. 41 n.º 2 (vigor 2023-07-15). Source: DL 10/2023 [decreto] art. 41 n.º 7
(vigor 2023-07-15). Source: DL 10/2023 [decreto] art. 41 n.º 14 (vigor 2023-07-15). Adopted minimum number of
end-of-life vehicles to scrap per new vehicle bought for the PVE: none under n.º 14 or an exceptional n.º 7
despacho, else the smallest applicable minimum. -/
def abateMinimo41 (v : Veiculo41) (despachoExcecionalN7 : Bool) : Nat :=
  if v.n14 || despachoExcecionalN7 then 0 else (minimosAbate41 v).foldl min 2

/-- Source: DL 10/2023 [decreto] art. 41 n.º 2 (vigor 2023-07-15). Deadline for the scrapping: 30 days from
delivery of the new vehicle. -/
def prazoAbate41 (entrega : Date) : Date := entrega.addDays 30

/-- Finding that depends on the reading: if n.º 2 a) and n.º 2 e) both apply to all the
fire-fighting vehicles of n.º 1 c), the minimum is «no mínimo um» and «não se aplica». No defect if
e) is a special rule. -/
theorem n41_conflito_alinea_c :
    minimosAbate41 { n1c := true } = [1, 0] := by decide

/-- Cooperation vehicles of n.º 1 e) have a minimum of one in n.º 2 a), and n.º 14, the special
rule, dispenses them from n.º 2 altogether. Not a finding. -/
theorem n41_cooperacao_n14_dispensa_afasta_minimo :
    minimosAbate41 { n1e := true, n14 := true } = [1] ∧
    abateMinimo41 { n1e := true, n14 := true } false = 0 := by decide

/-- A 100 % electric vehicle of the Lei de Programação Militar is in n.º 2 b) («é abatido um
veículo») and in n.º 2 c), the special rule, which requires no scrapping. Not a finding. -/
theorem n41_eletrico_lpm_consta_de_b_e_c :
    minimosAbate41 { n1f := true, eletrico100 := true } = [1, 0] := by decide

/-- The adopted minimum never exceeds the default two. -/
theorem n41_abate_le_dois (v : Veiculo41) (d : Bool) : abateMinimo41 v d ≤ 2 := by
  unfold abateMinimo41
  split
  · omega
  · generalize minimosAbate41 v = l
    suffices ∀ (a : Nat), a ≤ 2 → l.foldl min a ≤ 2 from this 2 (Nat.le_refl 2)
    induction l with
    | nil => intro a h; simpa using h
    | cons x xs ih => intro a h; exact ih _ (Nat.le_trans (Nat.min_le_left _ _) h)

/-- Source: DL 10/2023 [decreto] art. 41 n.º 9 (vigor 2023-07-15). Deadline to comply after ESPAP communicates a
reporting failure in SGPVE for the two previous years: 15 days. -/
def prazoCumprimento41 (comunicacao : Date) : Date := comunicacao.addDays 15

/-- Source: DL 10/2023 [decreto] art. 41 n.º 10 (vigor 2023-07-15). Source: DL 10/2023 [decreto] art. 41 n.º 11
(vigor 2023-07-15). Any PVE acquisition is suspended while the obligations for the two previous years are unmet,
unless an exceptional despacho allows it to continue. -/
def aquisicaoSuspensa41 (incumprimentoDoisAnos regularizado despachoExcecional : Bool) : Bool :=
  incumprimentoDoisAnos && !regularizado && !despachoExcecional

/-- Source: DL 10/2023 [decreto] art. 41 n.º 15 (vigor 2023-07-15). Mandatory scrapping: more than 20 years since
first registration and an average under 6000 km per year, unless ESPAP gives a favourable despacho on operational
capacity. Average is total km over whole years since registration. -/
def abateObrigatorio41 (registo hoje : Date) (kmTotal : Nat) (despachoESPAP : Bool) : Bool :=
  let anos := hoje.y - registo.y - (if hoje.m * 100 + hoje.d < registo.m * 100 + registo.d then 1 else 0)
  decide (⟨registo.y + 20, registo.m, registo.d⟩ < hoje) && decide (kmTotal < 6000 * anos) && !despachoESPAP

/-- Source: DL 10/2023 [decreto] art. 41 n.º 4 (vigor 2023-07-15). Source: DL 10/2023 [decreto] art. 41 n.º 5
(vigor 2023-07-15). SEE companies may buy or lease operational-fleet vehicles indispensable to their activity if in
the approved plans or with the joint authorization; others need the shared-services member's authorization after an
ESPAP opinion. -/
def aquisicaoSEEPermitida (imprescindivel previstoPlano autorizacaoConjunta autorizacaoAposParecerESPAP : Bool) :
    Bool :=
  (imprescindivel && (previstoPlano || autorizacaoConjunta)) || autorizacaoAposParecerESPAP

end Law.Acts.DL_10_2023.P025
