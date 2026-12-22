import Law.Common

/-!
# DL 53/2022 (execution of the 2022 State Budget), batch 019: arts. 3 to 46

## Articles formalized
art. 3 (sanctions: cumulative effects, 1 % retention of the tax-revenue appropriation net of cativos after three
breaches, personnel exception, next-month restoration, only 90 % when the breach is repeated, no DGO processing on
information-duty breaches), 5 (cativação of the excess over 102 % of the 2019 execution and of any increase in
variable allowances, exceptions of n.º 2, 40 % cativação on paper and printing with its exceptions, 20 %
descativação for dematerialisation, finance despacho, redistribution keeping cativos per source and rubric,
revenue-compensated increase without additional cativo on fixed pay, delegation up to the previous year's execution),
7 (available funds: monthly DGO ceiling by day 20, also a ceiling for tax-revenue withdrawals, distribution by the
coordinator, own-revenue forecast corrected by the negative deviation, 50 % of reimbursement requests, certified value
net of what was already counted), 12 (centralized appropriations: despacho / opinion conditions, 15-day reassessment,
corrected ≥ initial appropriation for access to the n.º 10 appropriation, prior authorization for reducing reinforced
lines), 13 (PREVPAP budget changes without additional cativo; monthly grant equal to the RSI amount or 30 × the daily
unemployment benefit, until the end of the procedure), 15 (participatory budgets: mandatory despacho content, balance
carry-over up to one more year, January authorization), 19 (carry-over of 2021 balances to 2022: eligible kinds,
deductions of provisional-appropriation reinforcements and descativações for non-consigned balances,
social-security-origin balances to IGFSS except SCML, special integrations, deadlines 2022-06-30 and 2023-01-31,
higher-education balance rule, SNS restitution order), 20 (who authorizes spending of carried-over balances), 24
(year-end deadlines 16 / 27 December 2022, re-issues reported to 28 December, value date by 2023-01-13, lapse,
collection until 2023-01-18), 26 (average payment period above 60 days: quarterly list of debts due for more than 30
days by the end of the following month; DGO / DGAL / UTAM lists), 27 (petty-cash and travel funds: three twelfths of
the net rubric, EU threshold as yearly ceiling, authorization above, settlement by 9 / 30 January 2023), 35 (ADSE
instalments up to 3,5 % of base pay), 38 (minimum amounts 20 €, 10 €, 10 €, 25 € with three-year accumulation), 40
(vehicles: prior authorization and exceptions, scrapping ratios, 30 days, reporting failures, 15 days and suspension,
mandatory scrapping of vehicles over 20 years with under 6000 km/year, finance despacho when charges rise), 45
(multi-year commitments: 4 economic years for contracts up to 36 months, 400 000 € for contracts identical to a 2019
contract under the cumulative price / criterion / procedure requirements, 2022 competences, 30-day decision up to
10 000 000 €, reprogramming by the sectoral member, 15 November 2022 deadline), 46 (EU-funded multi-year commitments:
1 000 000 € per year with national counterpart ≤ 200 000 €, or no value limit with counterpart ≤ 20 %, publication
above 1 000 000 € in a year).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`, 1 % = 1000). Products `Cents × Rate` are kept exact in
  units of 10⁻⁵ cent (`Law.scaled`); the statute never says how to round.
* Art. 5 n.º 1 a) "os valores que ... excedam em 2 % o valor global" is read as the part of the budget above 102 % of
  the 2019 execution (`cativo5a`). b) is the whole increase in variable allowances.
* Art. 5 n.º 4 "descativação de 20 % das despesas": reading A (adopted) is 20 % of the expense, leaving 20 % cativo;
  reading B is 20 % of the cativo, leaving 32 % (`n5_4_leituras_diferem`).
* Art. 7 n.º 9 replaces the 50 % of n.º 8 by the certified value: the increment is negative when less than half of the
  request is certified (`n7_9_incremento_negativo`); the total counted is always the certified value.
* Art. 19 n.os 2 and 3 are applied in that order, each capped at what is left of the balance.
* Art. 20 n.º 2 b): the condition "desde que no exercício de 2022 exista contrapartida em receita proveniente da
  alienação de património ... e que se observe o saldo orçamental inicial" is attached to the LIM balances only.
* Art. 45 n.º 1 "é alargado para 4 anos económicos": the time limit is the larger of the base limit (parameter) and 4.
  The base value limit of DL 197/99 art. 22 n.º 1 b) is a parameter in arts. 45 and 46 (not read in this session).
* Art. 40 n.º 2: the alíneas overlap (see Findings). Adopted reading: n.º 14 first, then the smallest minimum among
  the applicable alíneas, default two.

## Notes (not findings)
* Art. 46 n.º 1 opens "Sem prejuízo do disposto no artigo 46.º", i.e. refers to itself; art. 45 is presumably meant.
  Either way it only preserves another rule, so nothing changes.
* Art. 27 n.º 3 "por montante superior ao referido no número anterior": read literally, the authorization threshold
  for petty-cash funds (n.º 1) would be the travel-fund amount of n.º 2. Adopted: the limit of the respective number;
  `n27_leituras_diferem` shows where the readings differ.
* Art. 45 n.º 2 a) gives price caps only for contracts of up to 36 months; a contract longer than 36 months cannot meet
  a), so the 400 000 € limit is unavailable to it (`n45_2_mais36_excluido`), consistent with n.º 1's 36-month frame.
* Art. 40 n.º 2: a 100 % electric LPM vehicle gets "é abatido um" (b)) and no scrapping rule (c)); c) is the more
  specific rule, so this is a drafting overlap (`n40_sobreposicao_eletrico_lpm`).
* Art. 40 n.º 2 a) and n.º 14: there is no conflict for the cooperation vehicles of n.º 1 e) to be
  used in partner countries (`n40_cooperacao_n14_dispensa_afasta_minimo`). N.º 2 a) names them, but
  n.º 14 says that «as viaturas a afetar a projetos de cooperação para o desenvolvimento e ajuda
  humanitária em países parceiros […] ficam dispensadas do disposto nos n.os 1 e 2». This was a
  finding and was withdrawn.
* Arts. 19, 24 and 45 n.os 3 to 5 and 12 are tied to the 2022 execution; the whole of each article
  is not, so none is triaged as superseded.
* Art. 5 n.º 4 says the descativação "deve ser concedida", n.º 5 still requires a despacho of the finance member.

## Findings
* `n40_conflito_alinea_c`: depends on the reading. It is about the fire-fighting vehicles of art. 40
  n.º 1 c), in an act that executes the budget of 2022. N.º 2 a) covers «Aos veículos a que se
  referem as alíneas b), c), d) e e) do número anterior», for which «é abatido no mínimo um
  veículo»; n.º 2 e) covers «Aos veículos a que se refere a alínea c) do número anterior e aos
  adquiridos pela ANEPC» for certain ends, to which «não se aplica a regra do abate mínimo».
  - both alíneas apply to all the vehicles of alínea c), and nothing in the article chooses: a
    minimum of one and no minimum for the same vehicle;
  - alínea e) is a special rule for vehicles of alínea c), or for part of them, and sets alínea a)
    aside for these: no minimum applies. No defect.

## Left out
Art. 3 n.º 1 a) (referral to Lei 98/97); art. 7 n.os 1, 2, 7 (fixing by the finance member, compatibilization by
portaria); art. 13 n.º 5 (referral); art. 15 n.º 1 a) to c) (form of the authorization); art. 26 n.os 1, 6, 7
(reporting, contract clauses, circuits); art. 38 n.º 1; art. 40 n.os 3, 6, 8, 12, 13 (pool, documents, liability);
art. 45 n.os 7, 9 to 11 (single process, registration, scope, referral).
-/

namespace Law.Acts.DL_53_2022.P019

open Law

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Positive part. -/
def pos (x : Int) : Int := if x < 0 then 0 else x

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## Art. 3 -/

/-- Source: DL 53/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Cumulative effects of a breach of the budget
execution rules: financial liability (a), no temporary increase of available funds (b), 1 % retention after the
third breach, consecutive or interpolated (c). -/
structure Efeitos3 where
  responsabilidadeFinanceira : Bool
  vedadoAumentoTemporarioFundos : Bool
  retencao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Effects triggered after `n` identified breaches. -/
def efeitos3 (n : Nat) : Efeitos3 :=
  { responsabilidadeFinanceira := decide (1 ≤ n)
    vedadoAumentoTemporarioFundos := decide (1 ≤ n)
    retencao := decide (3 ≤ n) }

/-- Source: DL 53/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Amount retained (10⁻⁵ cent) under n.º 1 c): 1 %
of the LOE tax-revenue appropriation net of cativos, excluding personnel expenses; zero before the third breach. -/
def retencao3 (n : Nat) (dotacaoImpostos cativos pessoal : Cents) : Int :=
  if 3 ≤ n then scaled (dotacaoImpostos - cativos - pessoal) 1000 else 0

/-- Source: DL 53/2022 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Amount restored in the following month once the
breach is shown to have ceased: everything, or only 90 % when the breach is repeated. -/
def reposicao3 (retido : Int) (incumprimentoCessou reiterado : Bool) : Int :=
  if !incumprimentoCessou then 0
  else if reiterado then retido * 90 / 100 else retido

/-- Source: DL 53/2022 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Processes sent to DGO by the entity are processed
only if it complies with the information duties of chapter VI. -/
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

/-- Source: DL 53/2022 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Exceptions to the n.º 1 cativação: a) Forças
Nacionais Destacadas and higher education; b) external binding expenses of map 6, non-reimbursable EU / international
co-financing, the DL 14/2011 fund, MFEEE grants, taxes and fees; c) CGA transfers, pension complements, active
employment policies; d) LPM art. 12. -/
def excecaoN2_5 (fndOuEnsinoSuperior vinculacoesOuCofinanciamento cgaOuEmprego lpmArt12 : Bool) : Bool :=
  fndOuEnsinoSuperior || vinculacoesOuCofinanciamento || cgaOuEmprego || lpmArt12

/-- Source: DL 53/2022 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Cativo (10⁻⁵ cent) on a grouping (personnel
without variable allowances, other current expenses, transfers outside general government): the budget above 102 % of
the 2019 execution; nothing when an exception of n.º 2 applies. -/
def cativo5a (excecaoN2 : Bool) (orcamento execucao2019 : Cents) : Int :=
  if excecaoN2 then 0 else pos (orcamento * cem - execucao2019 * (cem + 2000))

/-- Source: DL 53/2022 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Cativo (cents) on variable or occasional
allowances: the whole increase over the 2019 execution, excluding severance indemnities (pass amounts net of them). -/
def cativo5b (excecaoN2 : Bool) (orcamentoVariaveis execucaoVariaveis2019 : Cents) : Int :=
  if excecaoN2 then 0 else pos (orcamentoVariaveis - execucaoVariaveis2019)

/-- The 2 % margin of n.º 1 a) is a margin, not a cliff: one cent more of budget raises the cativo by at most one
cent. -/
theorem cativo5a_lipschitz (e : Bool) (o b : Cents) :
    cativo5a e (o + 1) b - cativo5a e o b ≤ cem := by
  unfold cativo5a pos cem
  simp only [Cents, Rate] at *
  cases e <;> simp <;> split <;> split <;> omega

/-- Source: DL 53/2022 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Paper, printing consumables, printers,
photocopiers, scanners and printing contracts: 40 % cativo, except contracts in force, Braille school books and use
for goods and services generating own revenue. -/
def sujeitoCativo5n3 (contratoEmVigor manuaisBraille geraReceitaPropria : Bool) : Bool :=
  !contratoEmVigor && !manuaisBraille && !geraReceitaPropria

/-- Source: DL 53/2022 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Net cativo rate on the n.º 3 expenses, reading A:
40 %, less a descativação of 20 % of the expense when linked to dematerialisation programmes. -/
def taxaCativo5n3 (sujeito desmaterializacao : Bool) : Rate :=
  if !sujeito then 0 else if desmaterializacao then 40000 - 20000 else 40000

/-- Reading B of art. 5 n.º 4: the descativação is 20 % of the cativo (40 % · 80 % = 32 %). -/
def taxaCativo5n3B (sujeito desmaterializacao : Bool) : Rate :=
  if !sujeito then 0 else if desmaterializacao then 40000 * 80 / 100 else 40000

theorem n5_4_leituras_diferem :
    taxaCativo5n3 true true = 20000 ∧ taxaCativo5n3B true true = 32000 := by decide

/-- Source: DL 53/2022 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Lifting or using the cativos of n.os 1 and 3 needs
a despacho of the finance member. -/
def descativacaoValida (despachoFinancas : Bool) : Bool := despachoFinancas

/-- Source: DL 53/2022 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Redistribution among rubrics subject to cativos is
allowed iff the cativo amount is kept for every (funding source, rubric) key. -/
def redistribuicaoPermitida {K : Type} (chaves : List K) (antes depois : K → Cents) : Bool :=
  chaves.all (fun k => decide (antes k = depois k))

/-- Source: DL 53/2022 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 5 n.º 8 (vigor
1900-01-01). Increase of an expense appropriation (also of rubrics without cativos): sectoral authorization,
compensation by revenue collected, and the legal cativação made, except for personnel expenses with fixed and
permanent pay and social security, which need no additional cativo. -/
def aumentoDotacao5n7 (autorizacaoSetorial cativacaoFeita pessoalCertoPermanente : Bool)
    (aumento receitaCobrada : Cents) : Bool :=
  autorizacaoSetorial && decide (aumento ≤ receitaCobrada) && (cativacaoFeita || pessoalCertoPermanente)

/-- Who may authorize use of the appropriations of Lei 71/2018 art. 4 n.º 4 c). -/
inductive Autorizador5n9 where
  | dirigenteMaximo
  | membroGoverno
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Delegable to the heads of the services up to the
previous year's execution; above it, the members of Government responsible for the entities. -/
def autorizador5n9 (delegado : Bool) (montante execucaoAnoAnterior : Cents) : Autorizador5n9 :=
  if delegado && decide (montante ≤ execucaoAnoAnterior) then .dirigenteMaximo else .membroGoverno

/-! ## Art. 7 -/

/-- Source: DL 53/2022 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Deadline for the monthly DGO communication of the
ceiling per budget programme: day 20 of each month. -/
def prazoComunicacaoDGO (y m : Nat) : Date := ⟨y, m, 20⟩

/-- Source: DL 53/2022 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Own effective revenue forecast corrected by the
negative deviation between earlier monthly forecasts and revenue actually collected. -/
def previsaoCorrigida (previsao previsoesAnteriores cobradas : Cents) : Cents :=
  previsao - pos (previsoesAnteriores - cobradas)

/-- Source: DL 53/2022 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 7 n.º 6 (vigor
1900-01-01). Tax-revenue withdrawals of a financially autonomous entity stay within the communicated ceiling; the
coordinator's monthly distribution among the programme's entities does not exceed it. -/
def dentroLimite7 (limite levantamentos : Cents) (distribuicao : List Cents) : Bool :=
  decide (levantamentos ≤ limite) && decide (distribuicao.foldl (· + ·) 0 ≤ limite)

/-- Source: DL 53/2022 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Amount counted in available funds for co-financed
projects before certification: 50 % of the reimbursement requested, paid or not (10⁻⁵ cent). -/
def fundosPedidoReembolso (pedido : Cents) : Int := scaled pedido 50000

/-- Source: DL 53/2022 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Once the invoices are certified or validated, the
further amount counted is the certified value less what n.º 8 already counted (10⁻⁵ cent). -/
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

/-- Source: DL 53/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Allocation of the LOE art. 8 n.º 4
appropriation: despacho of the competent members, DGO opinion confirming no national counterpart in the 2022 budget
(or otherwise guaranteed) and the other requirements, and the managing body's proof of approved co-financing. -/
def afetacao12n1 (despacho parecerDGO comprovativoCofinanciamento : Bool) : Bool :=
  despacho && parecerDGO && comprovativoCofinanciamento

/-- Source: DL 53/2022 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Deadline for the finance member's reassessment of
procedures authorized in 2021: 15 days after submission by the coordinating entity. -/
def prazoReavaliacao12 (submissao : Date) : Date := submissao.addDays 15

/-- Source: DL 53/2022 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Access to the LOE art. 8 n.º 10 centralized
appropriation: in every rubric proposed for reinforcement the corrected appropriation is not below the initial one.
Pairs are (initial, corrected). -/
def acessoDotacaoCentralizada (rubricas : List (Cents × Cents)) : Bool :=
  rubricas.all (fun r => decide (r.1 ≤ r.2))

/-- Source: DL 53/2022 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Reducing an appropriation reinforced from a
centralized appropriation of LOE art. 8 needs prior authorization of the finance member. -/
def reducaoPermitida12 (reforcadaPorCentralizada autorizacaoFinancas : Bool) : Bool :=
  !reforcadaPorCentralizada || autorizacaoFinancas

/-! ## Art. 13 -/

/-- Source: DL 53/2022 [decreto] art. 13 n.º 1 (vigor 1900-01-01). PREVPAP (or DL 57/2016) budget changes
reinforcing 01.01 and 01.03 against the rubrics of the previous tie are made without the additional personnel cativo. -/
def cativoAdicional13 (alteracaoPREVPAP : Bool) (cativoAdicional : Cents) : Cents :=
  if alteracaoPREVPAP then 0 else cativoAdicional

/-- Benefit that was suspended or ceased for a CEI / CEI+ holder. -/
inductive Prestacao13 where
  /-- rendimento social de inserção, monthly amount -/
  | rsi (mensal : Cents)
  /-- unemployment benefit, daily amount -/
  | desemprego (diario : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 13 n.º 4
(vigor 1900-01-01). Monthly grant paid by the promoting entity until the end of the recruitment procedure: the RSI
monthly amount, or the daily unemployment benefit × 30. -/
def bolsaMensal13 (p : Prestacao13) (procedimentoTerminou : Bool) : Cents :=
  if procedimentoTerminou then 0 else
  match p with
  | .rsi m => m
  | .desemprego d => d * 30

/-- Source: DL 53/2022 [decreto] art. 13 n.º 2 (vigor 1900-01-01). CEI / CEI+ holders keep the Portaria 128/2009
arts. 13 and 14 support, paid in full by the promoting entity, until the end of the procedure. -/
def mantemApoios13 (abrangidoArt16Lei112_2017 procedimentoTerminou : Bool) : Bool :=
  abrangidoArt16Lei112_2017 && !procedimentoTerminou

/-! ## Art. 15 -/

/-- Source: DL 53/2022 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The authorizing despacho must identify the
programme, the ministry, the project, the managing entity and the overall value. -/
def despachoCompleto15 (programa ministerio projeto entidadeGestora valorGlobal : Bool) : Bool :=
  programa && ministerio && projeto && entidadeGestora && valorGlobal

/-- Source: DL 53/2022 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Carry-over of balances is deemed authorized
within the charge-spreading period and up to one more economic year. -/
def transicaoAutorizada15 (anoInicio anoFim ano : Nat) : Bool :=
  decide (anoInicio ≤ ano ∧ ano ≤ anoFim + 1)

/-- Source: DL 53/2022 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Spending of carried-over balances needs the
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

/-- A 2021 balance of a central-administration entity. -/
structure Saldo19 where
  tipo : TipoSaldo
  valor : Cents
  consignado : Bool
  /-- from the social security budget, not from State tax revenue, or via central-administration transfers so
  financed -/
  origemSegSocial : Bool
  scml : Bool
  /-- CPL (n.º 6) or MFEEE predefined projects (n.º 7) -/
  integracaoEspecial : Bool
  reforcosProvisional : Cents
  excecaoAutorizadaN2 : Bool
  descativacoes : Cents
  descativacoesPorNaoCobranca : Bool
  deriving Repr

/-- Source: DL 53/2022 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 19 n.º 4
(vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Source: DL 53/2022 [decreto]
art. 19 n.º 6 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 19 n.º 7 (vigor 1900-01-01). Whether the 2021
balance carries over to 2022: a listed kind or a special integration, and not of social-security origin (unless
SCML). -/
def transita19 (s : Saldo19) : Bool :=
  (s.tipo != .outro || s.integracaoEspecial) && !(s.origemSegSocial && !s.scml)

/-- Source: DL 53/2022 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 19 n.º 3
(vigor 1900-01-01). Amount delivered to the State treasury out of a carried-over non-consigned balance: first the
provisional-appropriation reinforcements of 2021 (unless exceptionally authorized), then the descativações of 2021
when grounded on non-collection of own revenue, each capped at what is left. -/
def entregueTesouro19 (s : Saldo19) : Cents :=
  if !transita19 s || s.consignado then 0 else
  let d2 := if s.excecaoAutorizadaN2 then 0 else min s.valor (max 0 s.reforcosProvisional)
  let d3 := if s.descativacoesPorNaoCobranca then min (s.valor - d2) (max 0 s.descativacoes) else 0
  d2 + d3

/-- Source: DL 53/2022 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Amount delivered to IGFSS: the whole balance of
social-security origin (other than SCML). -/
def entregueIGFSS19 (s : Saldo19) : Cents :=
  if s.origemSegSocial && !s.scml then s.valor else 0

/-- Source: DL 53/2022 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Amount that stays with the entity in 2022. -/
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

/-- Source: DL 53/2022 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Deadline for integrating the balances of n.º 1
(and of art. 18 n.º 2) in the State Budget. -/
def prazoIntegracao19 : Date := ⟨2022, 6, 30⟩

/-- Source: DL 53/2022 [decreto] art. 19 n.º 9 (vigor 1900-01-01). Deadline for services without financial autonomy
to return released credits not used in 2022 payments to the Entidade Contabilística Estado. -/
def prazoDevolucaoCreditos19 : Date := ⟨2023, 1, 31⟩

/-- Source: DL 53/2022 [decreto] art. 19 n.º 10 (vigor 1900-01-01). Balanced-budget rule of a higher-education
institution with autonomous units: checked on the whole institution; the breach is attributed to the autonomous
units whose own balance is negative. -/
def equilibrioIES (saldosUnidades : List Int) : Bool × List Nat :=
  (decide (0 ≤ saldosUnidades.foldl (· + ·) 0),
   ((List.range saldosUnidades.length).zip saldosUnidades).filterMap
     (fun p => if p.2 < 0 then some p.1 else none))

/-- Source: DL 53/2022 [decreto] art. 19 n.º 11 (vigor 1900-01-01). For SNS support-fund amounts, restitution to
ACSS is valid only after the balance has been integrated. -/
def restituicaoACSSValida (saldoIntegrado : Bool) : Bool := saldoIntegrado

/-! ## Art. 20 -/

/-- Origin of a carried-over balance, with the conditions of art. 20 n.º 2. -/
inductive Origem20 where
  | fundosEuropeus (mesmasAtividades : Bool)
  | lpm
  | adseSadAdm
  | dl118_83Art46n2
  | leiMAI (infraestruturasArmamentoEPI : Bool)
  | lim (contrapartidaAlienacao2022 saldoInicialObservado : Bool)
  | consular (impossivelRepatriar cativoAdicionalMNE : Bool)
  | emprestimoBEIouCEB (despesaNaoEfetiva : Bool)
  | outra
  deriving DecidableEq, Repr

inductive Autorizador20 where
  | financas
  | setorial
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 20 n.º 2 (vigor
1900-01-01). Who authorizes spending of a carried-over balance: the sectoral member for the n.º 2 origins whose
conditions hold, otherwise the finance member. -/
def autorizador20 : Origem20 → Autorizador20
  | .fundosEuropeus true => .setorial
  | .lpm => .setorial
  | .adseSadAdm => .setorial
  | .dl118_83Art46n2 => .setorial
  | .leiMAI true => .setorial
  | .lim true true => .setorial
  | .consular true true => .setorial
  | .emprestimoBEIouCEB true => .setorial
  | _ => .financas

/-- Source: DL 53/2022 [decreto] art. 20 n.º 2 d) (vigor 1900-01-01). BEI / CEB loan balances also need the finance
member's prior authorization (limit of LOE art. 130), on top of the sectoral one. -/
def precisaAutorizacaoPreviaFinancas20 : Origem20 → Bool
  | .emprestimoBEIouCEB _ => true
  | _ => false

/-! ## Art. 24 -/

/-- Source: DL 53/2022 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 24 n.º 2 (vigor
1900-01-01). A credit-release or fund-transfer request reaches DGO in time: by 2022-12-16 (2022-12-27 for CESE
revenue), or later in a justified and authorized exceptional case. -/
def pedidoTempestivo24 (cese excecaoAutorizada : Bool) (entrada : Date) : Bool :=
  excecaoAutorizada || decide (entrada ≤ ⟨2022, 12, if cese then 27 else 16⟩)

/-- Source: DL 53/2022 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Last day for issuing means of payment in central
administration (2022-12-27); re-issues of payment files may be reported to 2022-12-28. -/
def meioPagamentoTempestivo24 (reemissao : Bool) (emissao : Date) : Bool :=
  decide (emissao ≤ ⟨2022, 12, if reemissao then 28 else 27⟩)

/-- Source: DL 53/2022 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 24 n.º 5
(vigor 1900-01-01). A payment authorization lapses if not paid by 2023-01-13 (latest value date of re-issued payment
files). -/
def autorizacaoCaduca24 (pago : Option Date) : Bool :=
  match pago with
  | none => true
  | some d => decide (⟨2023, 1, 13⟩ < d)

/-- Source: DL 53/2022 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Revenue counts in the 2022 execution: received in
2022, or — for a service without financial autonomy, revenue originated or authorized by 2022-12-31, with the finance
member's authorization — received by 2023-01-18. -/
def receitaReleva24 (recebimento origem : Date) (semAutonomia autorizacao : Bool) : Bool :=
  decide (recebimento.y = 2022) ||
  (semAutonomia && autorizacao && decide (origem ≤ ⟨2022, 12, 31⟩) && decide (recebimento.y = 2023) &&
    decide (recebimento ≤ ⟨2023, 1, 18⟩))

/-- The CESE request deadline is the same day as the deadline for issuing payment means, and falls after the
general request deadline. -/
theorem n24_cese_coincide_pagamentos :
    pedidoTempestivo24 true false ⟨2022, 12, 27⟩ = true ∧
    meioPagamentoTempestivo24 false ⟨2022, 12, 27⟩ = true ∧
    pedidoTempestivo24 false false ⟨2022, 12, 27⟩ = false := by decide

/-! ## Art. 26 -/

/-- Source: DL 53/2022 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Duty to publish the list of debts: average payment
period above 60 days. -/
def obrigadoDivulgar26 (pmpDias : Nat) : Bool := decide (60 < pmpDias)

/-- Source: DL 53/2022 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Debts to list: certain, liquid and due for more
than 30 days. -/
def dividaAListar26 (diasVencida : Nat) : Bool := decide (30 < diasVencida)

/-- Source: DL 53/2022 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Deadline of the quarterly update for quarter `q`
(1 to 4) of year `y`: end of the month after the quarter. -/
def prazoDivulgacao26 (y q : Nat) : Date :=
  if q = 4 then fimDoMes (y + 1) 1 else fimDoMes y (3 * q + 1)

/-- Source: DL 53/2022 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 26 n.º 4 (vigor
1900-01-01). Source: DL 53/2022 [decreto] art. 26 n.º 5 (vigor 1900-01-01). DGO (services, autonomous regions), DGAL
(municipalities) and UTAM (public companies) list quarterly the entities whose average payment period exceeds 60
days. -/
def constaListaPublica26 (pmpDias : Nat) : Bool := decide (60 < pmpDias)

/-! ## Art. 27 -/

/-- Source: DL 53/2022 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Petty-cash fund within three twelfths of the
respective rubric, net of cativos. -/
def dentroLimiteManeio (fundo rubricaLiquida : Cents) : Bool := decide (12 * fundo ≤ 3 * rubricaLiquida)

/-- Source: DL 53/2022 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Travel and accommodation fund within three
twelfths of the travel rubric net of cativos and, per year, within the EU threshold of Directive 2014/24/EU art. 4 b)
(parameter); it is additional to the petty-cash fund. -/
def dentroLimiteViagens (fundo rubricaDeslocacoesLiquida anualAcumulado limiarUE : Cents) : Bool :=
  decide (12 * fundo ≤ 3 * rubricaDeslocacoesLiquida) && decide (anualAcumulado ≤ limiarUE)

/-- Source: DL 53/2022 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Constitution of a fund: within its limit, or above
it with the sectoral member's authorization (adopted reading: the limit of the respective number). -/
def constituicaoPermitida27 (dentroLimite autorizacaoSetorial : Bool) : Bool :=
  dentroLimite || autorizacaoSetorial

/-- Literal reading of art. 27 n.º 3 for a petty-cash fund: authorization needed only above the n.º 2 amount. -/
def maneioPrecisaAutorizacaoLiteral (fundo rubricaDeslocacoesLiquida : Cents) : Bool :=
  decide (3 * rubricaDeslocacoesLiquida < 12 * fundo)

/-- Under the literal reading a petty-cash fund over its own n.º 1 limit but within the travel-fund amount would not
need the authorization that the adopted reading requires. -/
theorem n27_leituras_diferem :
    dentroLimiteManeio 1000 1200 = false ∧ maneioPrecisaAutorizacaoLiteral 1000 4000 = false := by decide

/-- Source: DL 53/2022 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Settlement deadline of the funds: 2023-01-09;
2023-01-30 for Armed Forces abroad petty-cash funds and the PALOP / East Timor technical-military cooperation fund. -/
def prazoLiquidacao27 (forcasArmadasOuCTM : Bool) : Date :=
  ⟨2023, 1, if forcasArmadasOuCTM then 30 else 9⟩

/-! ## Art. 35 -/

/-- Source: DL 53/2022 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 35 n.º 3 (vigor
1900-01-01). Monthly instalment of ADSE (and other public health subsystem) contributions due under n.º 1 a) is at
most 3,5 % of base pay. -/
def prestacaoValida35 (prestacao remuneracaoBase : Cents) : Bool :=
  decide (prestacao * cem ≤ scaled remuneracaoBase 3500)

/-- Source: DL 53/2022 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Contributions are due even without work, for the
Lei 4/2007 art. 52 contingencies (paid on return to work, or during absence on the worker's initiative) and the Lei
4/2009 art. 13 contingencies (deducted from pay or subsidy). -/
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

/-- Source: DL 53/2022 [decreto] art. 38 n.º 2 (vigor 1900-01-01). A refund to the State is due once the amount
accumulated in current account for 2022 reaches 20 €. -/
def reposicaoDevida38 (acumulado : Cents) : Bool := decide (2000 ≤ acumulado)

/-- Source: DL 53/2022 [decreto] art. 38 n.º 3 (vigor 1900-01-01). The State returns amounts of at least 10 €. -/
def devolucaoDevida38 (montante : Cents) : Bool := decide (1000 ≤ montante)

/-- Source: DL 53/2022 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 38 n.º 5 (vigor
1900-01-01). Social security may hold benefit differentials until they total 10 € per beneficiary and benefit; held
amounts are not payments in arrears. -/
def pagaDiferencial38 (optaReter : Bool) (acumulado : Cents) : Bool :=
  !optaReter || decide (1000 ≤ acumulado)

/-- Source: DL 53/2022 [decreto] art. 38 n.º 6 (vigor 1900-01-01). Social security may skip notifying undue benefits
under 25 €; they accumulate for three years, then the balance is notified. -/
def notifica38 (optaNaoNotificar : Bool) (montante : Cents) (anosAcumulados : Nat) : Bool :=
  !optaNaoNotificar || decide (2500 ≤ montante) || decide (3 ≤ anosAcumulados)

/-- Between 10 € and 25 € social security must pay what it owes (once accumulated) but may leave undue amounts it is
owed un-notified. -/
theorem n38_assimetria :
    pagaDiferencial38 true 1500 = true ∧ notifica38 true 1500 0 = false := by decide

/-! ## Art. 40 -/

/-- Kind of transaction under art. 40 n.º 1. -/
inductive Operacao40 where
  | aquisicao
  | permuta
  | aluguer (dias : Nat)
  | locacaoOperacional
  deriving DecidableEq, Repr

/-- Characteristics of a State vehicle procedure relevant to art. 40. -/
structure Veiculo40 where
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

/-- Source: DL 53/2022 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 40 n.º 14
(vigor 1900-01-01). Prior authorization of the shared-services member is needed for acquisition, exchange, operating
lease, and rental over 60 days, except the procedures of a) to h) and the vehicles of n.º 14. -/
def precisaAutorizacao40 (op : Operacao40) (v : Veiculo40) : Bool :=
  let abrangida := match op with
    | .aluguer dias => decide (60 < dias)
    | _ => true
  abrangida && !(v.portaria || v.n1b || v.n1c || v.n1d || v.n1e || v.n1f || v.n1g || v.n1h || v.n14)

/-- Source: DL 53/2022 [decreto] art. 40 n.º 2 (vigor 1900-01-01). The scrapping minima stated by each alínea of n.º 2
that applies to the vehicle (literal reading; the default two when none applies). -/
def minimosAbate40 (v : Veiculo40) : List Nat :=
  let l := (if v.n1b || v.n1c || v.n1d || v.n1e then [1] else []) ++
    (if v.eletrico100 then [1] else []) ++
    (if v.n1f then [0] else []) ++
    (if v.rcm then [0] else []) ++
    (if v.n1c || v.anepcFEB then [0] else []) ++
    (if v.amaEspacoCidadao then [0] else [])
  if l.isEmpty then [2] else l

/-- Source: DL 53/2022 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 40 n.º 7 (vigor
1900-01-01). Source: DL 53/2022 [decreto] art. 40 n.º 14 (vigor 1900-01-01). Adopted minimum number of end-of-life
vehicles to scrap per new vehicle bought for the PVE: none under n.º 14 or an exceptional n.º 7 despacho, else the
smallest applicable minimum. -/
def abateMinimo40 (v : Veiculo40) (despachoExcecionalN7 : Bool) : Nat :=
  if v.n14 || despachoExcecionalN7 then 0 else (minimosAbate40 v).foldl min 2

/-- Source: DL 53/2022 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Deadline for the scrapping: 30 days from delivery
of the new vehicle. -/
def prazoAbate40 (entrega : Date) : Date := entrega.addDays 30

/-- Finding that depends on the reading: if n.º 2 a) and n.º 2 e) both apply to all the
fire-fighting vehicles of n.º 1 c), the minimum is «no mínimo um» and «não se aplica». No defect if
e) is a special rule. -/
theorem n40_conflito_alinea_c :
    minimosAbate40 { n1c := true } = [1, 0] := by decide

/-- Not a finding: cooperation vehicles of n.º 1 e) also covered by n.º 14 are named in n.º 2 a),
with a minimum of one, but n.º 14 dispenses them from n.os 1 and 2, so there is no conflict and no
minimum applies. -/
theorem n40_cooperacao_n14_dispensa_afasta_minimo :
    minimosAbate40 { n1e := true, n14 := true } = [1] ∧
    abateMinimo40 { n1e := true, n14 := true } false = 0 := by decide

/-- Note: a 100 % electric LPM vehicle gets "é abatido um" (n.º 2 b)) and no scrapping rule (n.º 2 c)). -/
theorem n40_sobreposicao_eletrico_lpm :
    minimosAbate40 { n1f := true, eletrico100 := true } = [1, 0] := by decide

/-- The adopted minimum never exceeds the default two. -/
theorem n40_abate_le_dois (v : Veiculo40) (d : Bool) : abateMinimo40 v d ≤ 2 := by
  unfold abateMinimo40
  split
  · omega
  · generalize minimosAbate40 v = l
    suffices ∀ (a : Nat), a ≤ 2 → l.foldl min a ≤ 2 from this 2 (Nat.le_refl 2)
    induction l with
    | nil => intro a h; simpa using h
    | cons x xs ih => intro a h; exact ih _ (Nat.le_trans (Nat.min_le_left _ _) h)

/-- Source: DL 53/2022 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 40 n.º 5 (vigor
1900-01-01). SEE companies may buy or lease operational-fleet vehicles indispensable to their activity if in the
approved plans or with the joint authorization; others need the shared-services member's authorization after an ESPAP
opinion. -/
def aquisicaoSEEPermitida (imprescindivel previstoPlano autorizacaoConjunta autorizacaoAposParecerESPAP : Bool) :
    Bool :=
  (imprescindivel && (previstoPlano || autorizacaoConjunta)) || autorizacaoAposParecerESPAP

/-- Source: DL 53/2022 [decreto] art. 40 n.º 9 (vigor 1900-01-01). Deadline to comply after ESPAP communicates a
reporting failure in SGPVE for the two previous years: 15 days. -/
def prazoCumprimento40 (comunicacao : Date) : Date := comunicacao.addDays 15

/-- Source: DL 53/2022 [decreto] art. 40 n.º 10 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 40 n.º 11
(vigor 1900-01-01). Any PVE acquisition is suspended while the obligations for the two previous years are unmet,
unless an exceptional despacho allows it to continue. -/
def aquisicaoSuspensa40 (incumprimentoDoisAnos regularizado despachoExcecional : Bool) : Bool :=
  incumprimentoDoisAnos && !regularizado && !despachoExcecional

/-- Source: DL 53/2022 [decreto] art. 40 n.º 15 (vigor 1900-01-01). Mandatory scrapping: more than 20 years since
first registration and an average under 6000 km per year, unless ESPAP gives a favourable despacho on operational
capacity. Average is total km over whole years since registration. -/
def abateObrigatorio40 (registo hoje : Date) (kmTotal : Nat) (despachoESPAP : Bool) : Bool :=
  let anos := hoje.y - registo.y - (if hoje.m * 100 + hoje.d < registo.m * 100 + registo.d then 1 else 0)
  decide (⟨registo.y + 20, registo.m, registo.d⟩ < hoje) && decide (kmTotal < 6000 * anos) && !despachoESPAP

/-- Source: DL 53/2022 [decreto] art. 40 n.º 16 (vigor 1900-01-01). The authorizations of n.os 1, 4, 5, 7, 8 and 11
also need a finance despacho when the operation raises the financial charges of the service or company. -/
def precisaDespachoFinancas40 (autorizacaoN1_4_5_7_8_11 aumentoEncargos : Bool) : Bool :=
  autorizacaoN1_4_5_7_8_11 && aumentoEncargos

/-! ## Art. 45 -/

/-- Source: DL 53/2022 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Time limit (economic years) for multi-year
commitments without a portaria: extended to 4 for contracts executed within 36 months; otherwise the base limit of
DL 197/99 art. 22 n.º 1 b) (parameter). -/
def limiteTemporal45 (baseAnos prazoExecucaoMeses : Nat) : Nat :=
  if prazoExecucaoMeses ≤ 36 then max baseAnos 4 else baseAnos

/-- Source: DL 53/2022 [decreto] art. 45 n.º 2 a) (vigor 1900-01-01). Maximum excess (milli-percent) of the
annualized base price over the annualized 2019 contract price: 6 % at 36 months, 4 % from 24 to under 36, 3 % under
24; no cap stated above 36 months. -/
def margemPreco45 (prazoMeses : Nat) : Option Rate :=
  if prazoMeses = 36 then some 6000
  else if 24 ≤ prazoMeses ∧ prazoMeses < 36 then some 4000
  else if prazoMeses < 24 then some 3000
  else none

/-- Source: DL 53/2022 [decreto] art. 45 n.º 2 (vigor 1900-01-01). The value limit of DL 197/99 art. 22 n.º 1 b)
rises to 400 000 € for a contract with the same object as one in force in 2019 when, cumulatively: a) the price cap
holds, b) the award criterion is the CCP art. 74 n.º 1 b) one (or the framework agreement's), c) the procedure is an
open / prequalified public tender or a centralized framework purchase. -/
def limiteValor45 (limiteBase : Cents) (objetoIdentico2019 criterioOk procedimentoOk : Bool)
    (prazoMeses : Nat) (precoBaseAnual preco2019Anual : Cents) : Cents :=
  let precoOk := match margemPreco45 prazoMeses with
    | some m => decide (precoBaseAnual * cem ≤ preco2019Anual * (cem + m))
    | none => false
  if objetoIdentico2019 && precoOk && criterioOk && procedimentoOk then max limiteBase 40000000 else limiteBase

/-- Note: a contract longer than 36 months never gets the 400 000 € limit. -/
theorem n45_2_mais36_excluido (lb : Cents) (o c p : Bool) (m : Nat) (pb p19 : Cents) (h : 36 < m) :
    limiteValor45 lb o c p m pb p19 = lb := by
  have : margemPreco45 m = none := by
    unfold margemPreco45
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  simp [limiteValor45, this]

/-- The price caps fall with the duration: a contract just under 24 months gets the smallest margin. -/
theorem n45_margens :
    margemPreco45 36 = some 6000 ∧ margemPreco45 35 = some 4000 ∧ margemPreco45 24 = some 4000 ∧
    margemPreco45 23 = some 3000 ∧ margemPreco45 37 = none := by decide

/-- Who authorizes multi-year charges under DL 127/2012 art. 11 n.º 2 in 2022. -/
inductive Autorizador45 where
  | membroSetorial
  | regraGeral
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 45 n.º 4 (vigor
1900-01-01). Source: DL 53/2022 [decreto] art. 45 n.º 5 (vigor 1900-01-01). In 2022 the sectoral member (delegable)
authorizes: services without arrears whose charges are at least 50 % financed by non-reimbursable EU / international
funds (milli-percent share); SEE companies under Lei 8/2012; SNS entities and GEPAC. -/
def autorizador45 (semPagamentosAtraso : Bool) (quotaFundosEuropeus : Rate)
    (empresaSEELei8_2012 snsOuGEPAC : Bool) : Autorizador45 :=
  if (semPagamentosAtraso && decide (50000 ≤ quotaFundosEuropeus)) || empresaSEELei8_2012 || snsOuGEPAC
  then .membroSetorial else .regraGeral

/-- Source: DL 53/2022 [decreto] art. 45 n.º 6 (vigor 1900-01-01). Deadline for the finance member's authorization
of multi-year charges up to 10 000 000 €, mostly EU-financed or recurring services identical to a contract of the
previous year, with a complete file: 30 days from entry at DGO; `none` when n.º 6 does not apply. -/
def prazoAutorizacao45 (montante : Cents) (maioritariamenteUE servicoRecorrente processoCompleto : Bool)
    (entradaDGO : Date) : Option Date :=
  if decide (montante ≤ 1000000000) && (maioritariamenteUE || servicoRecorrente) && processoCompleto
  then some (entradaDGO.addDays 30) else none

/-- Source: DL 53/2022 [decreto] art. 45 n.º 8 (vigor 1900-01-01). Reprogramming of authorized multi-year charges
needs only the sectoral member when it only spreads the expense in time, keeps the total authorized and the execution
period, and adds at most one economic year. -/
def reprogramacaoSoSetorial45 (totalNovo totalAutorizado : Cents) (mantemPrazoExecucao : Bool)
    (anoFimAntigo anoFimNovo : Nat) : Bool :=
  decide (totalNovo ≤ totalAutorizado) && mantemPrazoExecucao && decide (anoFimNovo ≤ anoFimAntigo + 1)

/-- Source: DL 53/2022 [decreto] art. 45 n.º 12 (vigor 1900-01-01). Source: DL 53/2022 [decreto] art. 45 n.º 13
(vigor 1900-01-01). A file needing the finance member's authorization for 2022 expense must reach MF by 2022-11-15;
it may be stopped if the DGO central database is not up to date. -/
def processoProssegue45 (remessa : Date) (baseDadosAtualizada : Bool) : Bool :=
  decide (remessa ≤ ⟨2022, 11, 15⟩) && baseDadosAtualizada

/-! ## Art. 46 -/

/-- Value limit applying under art. 46 n.º 1: a ceiling per year, or none. -/
inductive Limite46 where
  | porAno (teto : Cents)
  | semLimite
  | base
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 46 n.º 1 (vigor 1900-01-01). For commitments on contracts mostly financed by
non-reimbursable EU / international funds with approved application: no value limit if the national counterpart is
at most 20 % of the total (b); else 1 000 000 € per following year if the counterpart is at most 200 000 € in each
following year (a); else the base limit. -/
def limite46 (maioritariamenteUE candidaturaAprovada : Bool) (total contrapartidaTotal : Cents)
    (contrapartidaPorAno : List Cents) : Limite46 :=
  if !(maioritariamenteUE && candidaturaAprovada) then .base
  else if contrapartidaTotal * 100 ≤ total * 20 then .semLimite
  else if contrapartidaPorAno.all (· ≤ 20000000) then .porAno 100000000
  else .base

/-- Source: DL 53/2022 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Publication in the Diário da República is needed
when the commitment exceeds 1 000 000 € in some year after the opening of the procedure. -/
def publicacaoDR46 (encargosPorAno : List Cents) : Bool :=
  encargosPorAno.any (· > 100000000)

/-- Under alínea a) every yearly charge is within 1 000 000 €, so the publication duty of n.º 2 can only arise under
alínea b) (or outside art. 46). -/
theorem n46_publicacao_so_em_b (encargos : List Cents) (h : encargos.all (· ≤ 100000000) = true) :
    publicacaoDR46 encargos = false := by
  rw [publicacaoDR46, List.any_eq_false]
  intro x hx
  have := List.all_eq_true.mp h x hx
  simp only [decide_eq_true_eq] at this
  simp only [gt_iff_lt, decide_eq_true_eq, Int.not_lt]
  exact this

end Law.Acts.DL_53_2022.P019
