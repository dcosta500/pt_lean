import Law.Common

/-!
# DL 53/2022 (execution of the 2022 State Budget), batch 021: arts. 115 to 166

## Articles formalized
art. 115 (domestic-violence budget information: 60 days after entry into force for the appropriations,
2023-02-28 for execution), 117 (onerosity of State real-estate operations with DGTF valuation, bonus up to 90 %
for rent / cession under three cumulative conditions, further bonus by mandatory works, exceptions of n.º 4 and their
effects in n.º 5, homologation dispensations of n.º 7), 118 (short-term use: prior payment, € 1000 per semester
dispensation, only above 50 % of the useful area), 119 (real-estate revenue: 2023-02-15 to DGTF, 2023-03-15 to DGO),
121 (onerosity for Armed-Forces operational property, 2022 charge capped at € 180 000 000), 125 (market consultation:
DGTF publication, ≥ 10 working days, no art. 36 dispensation in 2022, dispensation cases of n.º 4 with the six-month
non-renewable limit, n.º 5 carve-out), 127 (rental of public service desks: prior favourable AMA opinion within 20
days, prior communication to DGTF, nullity), 136 (other pay increases: management-option repositioning ≤ 5 % of
workers and ≤ one position, performance bonus ≤ one monthly base pay, no replacement after upward
inter-career mobility), 138 (recruitment control: cumulative requirements, one-year re-authorisation, researcher /
Camões / IEFP exceptions, local subsector excluded, nullity), 141 (recruitment in public legal persons and SPE
companies: plan authorisation, requirements of n.º 3, exceptional authorisation of n.º 4, SNS global authorisation,
six-month contracts, nullity), 142 (replacement of workers in SEE companies), 143 (retired workers for rolling
stock: one-year effect, 10-day communications), 144 (SEE operating costs: ratio not above the 2019 / 2021 reference,
2021 caps on personnel and travel / fleet / consultancy costs, proportional-turnover exception), 145 (new
investments with material expression: € 10 000 000 or 10 % of the annual budget), 148 (extraordinary FAM loan:
eligibility, 10-year maturity, cap at the reduction of current transfers, € 10 000 000 global ceiling), 159
(centralised procurement thresholds per entity; fiscal único pay ≤ 20 % of the rector's base pay, + 7 % per
extra organic unit, never above the rector's pay), 162 (Azores interisland PSO: € 2 513 111,25 per quarter,
six-month settlement).

Triaged: art. 166 (reference-only).

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`, 1 % = 1000). Percentage limits are compared exactly by
  cross-multiplication (no rounding: the statute gives none).
* Art. 115 a): the DL enters into force the day after publication (art. 168, read in this session); publication date
  2022-08-12 is the DB header of the act. "No prazo de 60 dias após" is counted as 60 calendar days from that day
  (`n115_prazoVerbas` = 2022-10-12). The CPA working-day rules are not applied (they are outside the batch).
* Art. 117 n.º 3: the works bonus is subtracted after the n.º 2 bonus and the cash contrapartida is floored at 0.
* Art. 136 n.º 5 a): "limite de 5 % do total de trabalhadores" is read as `100 × repositioned ≤ 5 × total` (no
  rounding up).
* Art. 144 n.º 1: the reference year is the one of 2019 / 2021 with higher turnover. On a tie the text does not say;
  we take 2021 and show the readings differ (`n144_empate_leituras_diferem`).
* Art. 159 n.º 5: the 7 % per extra unit is added to the 20 % of n.º 4 ("excecionadas da limitação ... aumentar"),
  and the result is capped at 100 % of the rector's pay. "Unidades orgânicas além dos Serviços Centrais e dos Serviços
  de Ação Social" is an input count; eligibility needs ≥ 3 units with administrative and financial autonomy.
* Art. 162 n.º 2: "seis meses a contar da homologação" uses a month-addition helper that clamps to the last day.
* Facts left to judgment (relevant public interest, particular social relevance, exceptional situations, etc.)
  are `Bool` inputs.

## Comparison with the 2023 text
DL 10/2023 art. 133 n.º 1 (read in this session) moves the reference pair from 2019 / 2021 to 2019 / 2022
(`refYear2023`): the two years pick different bases exactly when the 2021 or 2022 turnover is the one that beats
2019 (`n144_2022_vs_2023_differ`). DL 10/2023 art. 78 n.º 1 keeps the same quarterly Azores transfer
(`n162_same_in_2023`). DL 10/2023 art. 134 keeps the "ver documento original" formula and drops the € 10 000 000 /
10 % definition of new investment.

## Notes (not findings)
* Art. 141 n.º 3 e) cites "Lei n.º 104/2019, de 6 de novembro"; art. 138 n.º 1 d) cites the same law "de 6 de
  setembro", and the DB title of Lei 104/2019 gives publication 2019-09-06. A wrong date in the citation; the law
  meant is unambiguous.
* Art. 145 n.º 4: the debt-growth formula is "(ver documento original)"; only the n.º 2 classification is encoded.
* Art. 142 n.º 3 allows replacing one worker by "um número igual ou superior", while n.º 4 forbids "um aumento da
  dotação global de trabalhadores". If the n.º 4 comparison is with the headcount just before the departure, the
  "superior" branch is always blocked (`n142_superior_bloqueado_mesmo_momento`); if it is "face ao ano anterior",
  other departures in the year can make room (`n142_superior_possivel_ano_anterior`). Not a finding: the second
  reading follows the text.
* Art. 117 n.º 3 can bring the cash contrapartida to zero (`n117_contrapartida_pode_ser_zero`), against the "sempre
  onerosas" of n.º 1; the works themselves are the consideration, so this is a note.
* Art. 127: nothing says what happens if AMA does not issue the opinion within 20 days; the opinion must be
  "favorável", so silence is not treated as approval.
* Art. 148 n.os 5 and 7 both require the joint despacho of the finance and local-authority members (repetition).

## Findings
None.

## Left out
Art. 117 n.os 6 and 8 (registration of forfeited goods, one named cession), art. 118 n.os 4 and 5 (pricing unit
and liability), art. 119 n.os 3 and 4, art. 125 n.º 1 alternative publications, art. 136 n.os 1 to 4 and 7
(competence chains), art. 138 n.º 3 (content of the opinion), art. 141 n.os 2, 6, 10, 12, art. 144 n.os 2, 7 to 9,
art. 145 n.os 3 to 5, art. 148 n.os 3, 4, 9, 10, art. 159 n.os 2 and 3 (competences), all competence / reporting
rules with nothing to decide.
-/

namespace Law.Acts.DL_53_2022.P021

open Law

/-! ## Date helper -/

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 115 -/

/-- Source: DL 53/2022 [decreto] art. 168 (vigor 1900-01-01). Entry into force the day after publication
(publication 2022-08-12, DB header of the act). -/
def entradaEmVigor : Date := Date.addDays ⟨2022, 8, 12⟩ 1

/-- Source: DL 53/2022 [decreto] art. 115 a) (vigor 1900-01-01). Deadline for the appropriations information:
60 days after the entry into force. -/
def n115_prazoVerbas : Date := Date.addDays entradaEmVigor 60

/-- Source: DL 53/2022 [decreto] art. 115 b) (vigor 1900-01-01). Deadline for the execution information and the
estimate of exemptions granted to victims. -/
def n115_prazoExecucao : Date := ⟨2023, 2, 28⟩

/-- Information kinds of art. 115. -/
inductive Info115 | verbas | execucao
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 115 (vigor 1900-01-01). Each coordinating entity sends the information to
CIG and DGO on time iff the sending date is not after the deadline for its kind. -/
def n115_atempado (k : Info115) (envio : Date) : Bool :=
  match k with
  | .verbas => decide (envio ≤ n115_prazoVerbas)
  | .execucao => decide (envio ≤ n115_prazoExecucao)

theorem n115_prazoVerbas_eq : n115_prazoVerbas = ⟨2022, 10, 12⟩ := by decide +kernel

/-! ## Art. 117 -/

/-- Exceptions of art. 117 n.º 4 a) to j). -/
inductive Excecao117
  | igfss | fefss_alienacao | ihru | anexoIII_DL240_2015 | urbNSConceicao | iasfa_habitacional
  | ssap | iapmei_pice | iss_ipss | legislacaoEspecial
  deriving DecidableEq, Repr

/-- Owner of the property, as relevant for n.º 1. -/
inductive Titular117
  | estado
  | organismoPublico (empresarialFundacaoAssociacao : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Sale, encumbrance, rent and (for State
property) cession of use are always onerous, with the DGTF valuation as reference, for State property and public
bodies that are not companies, foundations or public associations, unless an exception of n.º 4 applies. -/
def n117_onerosa (t : Titular117) (excecao : Option Excecao117) : Bool :=
  excecao.isNone &&
  match t with
  | .estado => true
  | .organismoPublico ef => !ef
  | .outro => false

/-- Source: DL 53/2022 [decreto] art. 117 n.º 5 (vigor 1900-01-01). In the n.º 4 cases arts. 133 to 135, DL 280/2007
and the Budget-law allocation of proceeds also do not apply. -/
def n117_regimeGeralAplicavel (excecao : Option Excecao117) : Bool := excecao.isNone

/-- Source: DL 53/2022 [decreto] art. 117 n.º 2 (vigor 1900-01-01). The 90 % bonus is available only for rent and
cession of use, by despacho of the finance member on proposal of the sectoral member, when the beneficiary has
public-utility status, has no commercial attributions and the activity has particular social relevance. -/
def n117_bonificacaoPermitida (arrendamentoOuCedencia despacho utilidadePublica naoMercantil relevanciaSocial : Bool) :
    Bool :=
  arrendamentoOuCedencia && despacho && utilidadePublica && naoMercantil && relevanciaSocial

/-- Maximum bonus of n.º 2: 90 %. -/
def n117_bonusMax : Rate := 90000

/-- Source: DL 53/2022 [decreto] art. 117 n.º 2 e n.º 3 (vigor 1900-01-01). Cash contrapartida after a bonus of
`bonus` milli-percent (capped at 90 %, only when permitted) and the further bonus for the value of mandatory works
(n.º 3, same cases), floored at zero; in units of 10⁻⁵ cent. -/
def n117_contrapartida (avaliacao : Cents) (permitida : Bool) (bonus : Rate) (obras : Cents) : Int :=
  if permitida then
    max 0 (scaled avaliacao (100000 - max 0 (min bonus n117_bonusMax)) - obras * 100000)
  else scaled avaliacao 100000

/-- Without the works bonus, the contrapartida is at least 10 % of the valuation. -/
theorem n117_minimo_10pct (av : Cents) (p : Bool) (b : Rate) (hav : 0 ≤ av) :
    scaled av 10000 ≤ n117_contrapartida av p b 0 := by
  unfold Cents Rate at *
  unfold n117_contrapartida scaled n117_bonusMax
  have h1 : av * (100000 - max 0 (min b 90000)) ≥ av * 10000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) hav
  cases p <;> simp <;> omega

/-- With the works bonus (n.º 3) the cash contrapartida can reach zero (note on "sempre onerosas"). -/
theorem n117_contrapartida_pode_ser_zero :
    n117_contrapartida 100000 true 90000 10000 = 0 := by decide

/-- Source: DL 53/2022 [decreto] art. 117 n.º 7 (vigor 1900-01-01). DGTF homologation is dispensed for three-expert
valuations (Budget law art. 5 n.º 9) and for transfers to IAPMEI for new projects in Sines. -/
def n117_homologacaoDispensada (tresPeritos transferenciaIapmeiSines : Bool) : Bool :=
  tresPeritos || transferenciaIapmeiSines

/-! ## Art. 118 -/

/-- Source: DL 53/2022 [decreto] art. 118 n.º 2 e n.º 3 (vigor 1900-01-01). Budget law art. 5 n.os 7 and 10 apply
to a short-term use only when it involves more than 50 % of the useful area and the semester's total
contrapartidas for the allocations of n.º 7 b) to e) exceed € 1000. -/
def n118_aplicaN7N10 (areaUsada areaUtil : Nat) (totalSemestre : Cents) : Bool :=
  decide (2 * areaUsada > areaUtil) && decide (totalSemestre > 100000)

/-- Source: DL 53/2022 [decreto] art. 118 n.º 1 e n.º 3 (vigor 1900-01-01). Prior payment (before the use starts)
is required only for uses of more than 50 % of the useful area. -/
def n118_pagamentoConforme (areaUsada areaUtil : Nat) (pagamento inicio : Date) : Bool :=
  !(decide (2 * areaUsada > areaUtil)) || decide (pagamento ≤ inicio)

/-- Exactly half of the area is outside the regime ("mais de 50 %"). -/
theorem n118_metade_fora (a : Nat) (t : Cents) : n118_aplicaN7N10 a (2 * a) t = false := by
  simp [n118_aplicaN7N10]

/-! ## Art. 119 -/

/-- Source: DL 53/2022 [decreto] art. 119 n.º 1 (vigor 1900-01-01). Deadline for services and public bodies to send
the real-estate operations information to DGTF. -/
def n119_prazoDGTF : Date := ⟨2023, 2, 15⟩

/-- Source: DL 53/2022 [decreto] art. 119 n.º 2 (vigor 1900-01-01). Deadline for DGTF to give DGO access. -/
def n119_prazoDGO : Date := ⟨2023, 3, 15⟩

/-- DGTF has 28 days between the two deadlines. -/
theorem n119_intervalo : n119_prazoDGO.toDays - n119_prazoDGTF.toDays = 28 := by decide

/-! ## Art. 121 -/

/-- Source: DL 53/2022 [decreto] art. 121 n.º 2 (vigor 1900-01-01). Ceiling of the 2022 charge resulting from
onerosity on Armed-Forces operational property: € 180 000 000. -/
def n121_teto2022 : Cents := 18000000000

/-- Source: DL 53/2022 [decreto] art. 121 n.º 1 e n.º 2 (vigor 1900-01-01). The 2022 charge complies iff it does
not exceed the ceiling. -/
def n121_conforme (encargo2022 : Cents) : Bool := decide (encargo2022 ≤ n121_teto2022)

/-! ## Art. 125 -/

/-- Dispensation grounds of art. 125 n.º 4. -/
inductive Dispensa125
  | consultaDeserta12m   -- no proposals in a consultation in the last 12 months
  | imovelPublico        -- a)
  | contiguo             -- b)
  | instalacaoProvisoria -- c)
  | alojamentoEmergencia -- d)
  | caracteristicasUnicas -- e)
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 125 n.º 2 (vigor 1900-01-01). The proposal period is at least 10 working
days. -/
def n125_prazoValido (diasUteis : Nat) : Bool := decide (10 ≤ diasUteis)

/-- Source: DL 53/2022 [decreto] art. 125 n.º 3 (vigor 1900-01-01). During 2022 the art. 36 DL 280/2007
dispensation mechanism does not apply. -/
def n125_art36Aplicavel (ano : Nat) : Bool := ano != 2022

/-- Source: DL 53/2022 [decreto] art. 125 n.º 4 c) e d) (vigor 1900-01-01). Under grounds c) and d) the lease may not
exceed six months and may not be renewed; other grounds put no limit. -/
def n125_contratoConforme (g : Dispensa125) (meses : Nat) (renovado : Bool) : Bool :=
  match g with
  | .instalacaoProvisoria | .alojamentoEmergencia => decide (meses ≤ 6) && !renovado
  | _ => true

/-- Source: DL 53/2022 [decreto] art. 125 n.º 4 e n.º 5 (vigor 1900-01-01). The consultation of art. 34 DL 280/2007
is dispensed when a ground applies and the contract conditions are met; requests already dispensed under art. 32
n.os 1 or 2 before DL 33/2018 are outside the article. -/
def n125_dispensada (ground : Option Dispensa125) (meses : Nat) (renovado dispensaAnteriorDL33 : Bool) : Bool :=
  dispensaAnteriorDL33 ||
  match ground with
  | none => false
  | some g => n125_contratoConforme g meses renovado

/-- A seven-month provisional lease is never dispensed (outside the n.º 5 carve-out). -/
theorem n125_provisoria_7meses (r : Bool) :
    n125_dispensada (some .instalacaoProvisoria) 7 r false = false := by
  simp [n125_dispensada, n125_contratoConforme]

/-! ## Art. 127 -/

/-- Source: DL 53/2022 [decreto] art. 127 n.º 1 (vigor 1900-01-01). AMA issues its opinion within 20 days. -/
def n127_prazoParecer (pedido : Date) : Date := Date.addDays pedido 20

/-- Source: DL 53/2022 [decreto] art. 127 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). Celebration, renewal or
termination of a service-desk lease is valid only with prior communication to DGTF and a prior favourable AMA
opinion; otherwise it is null (with civil, financial and disciplinary liability). -/
def n127_valido (comunicacaoDGTF parecerFavoravelPrevio : Bool) : Bool :=
  comunicacaoDGTF && parecerFavoravelPrevio

/-! ## Art. 136 -/

/-- Source: DL 53/2022 [decreto] art. 136 n.º 5 a) (vigor 1900-01-01). Management-option repositioning: at most
5 % of all workers, each by at most one pay position, within the initial appropriation. -/
def n136_opcaoGestionaria (reposicionados total maxPosicoes : Nat) (dentroDotacao : Bool) : Bool :=
  dentroDotacao && decide (100 * reposicionados ≤ 5 * total) && decide (maxPosicoes ≤ 1)

/-- Source: DL 53/2022 [decreto] art. 136 n.º 5 b) (vigor 1900-01-01). Performance bonus: at most the legal amount
and at most one monthly base pay. -/
def n136_premioConforme (premio montanteLegal remuneracaoBase : Cents) (dentroDotacao : Bool) : Bool :=
  dentroDotacao && decide (premio ≤ montanteLegal) && decide (premio ≤ remuneracaoBase)

/-- Source: DL 53/2022 [decreto] art. 136 n.º 6 (vigor 1900-01-01). After inter-career / inter-category mobility to
a career of higher complexity the worker cannot be replaced in the origin career, unless the mobility happened
without the origin service's agreement. -/
def n136_substituicaoPermitida (complexidadeSuperior semAcordoOrigem : Bool) : Bool :=
  !complexidadeSuperior || semAcordoOrigem

/-- With fewer than 20 workers no one can be repositioned by management option. -/
theorem n136_menos_de_20 (r t m : Nat) (d : Bool) (ht : t < 20) (hr : 0 < r) :
    n136_opcaoGestionaria r t m d = false := by
  simp [n136_opcaoGestionaria]; intro _ _; omega

/-! ## Art. 138 -/

/-- Cumulative requirements of art. 138 n.º 1 a) to e). -/
structure Req138 where
  interessePublico : Bool
  semTrabalhadoresComVinculo : Bool
  cabimento : Bool
  deveresInformacao : Bool
  parecerTutela : Bool

def Req138.todos (r : Req138) : Bool :=
  r.interessePublico && r.semTrabalhadoresComVinculo && r.cabimento && r.deveresInformacao && r.parecerTutela

/-- Who opens the procedure (for the exceptions of n.os 5, 8, 9, 10). -/
inductive Entidade138
  | adminCentral
  | investigacao (encargosSoReceitasElegiveis necessario : Bool)  -- n.º 5
  | camoes (aTermo necessario : Bool)                           -- n.º 8
  | iefp (aTermo formadorReconhecido necessario : Bool)         -- n.º 9
  | local                                                        -- n.º 10
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 138 n.º 1, n.º 2, n.º 5, n.º 8, n.º 9 e n.º 10 (vigor 1900-01-01). A
recruitment procedure for candidates without an indefinite public link (or with a pay increase) can be opened when:
the local subsector is outside the article; researchers (fixed-term, funded only by FCT / own / EU revenue) need no
authorisation; Camões and IEFP need no authorisation but must meet a) to e); otherwise the finance and public
administration members must authorise an exceptional, reasoned case and a) to e) must hold. -/
def n138_podeAbrir (e : Entidade138) (r : Req138) (autorizacaoExcecional : Bool) : Bool :=
  match e with
  | .local => true
  | .investigacao rec nec => rec && nec
  | .camoes t nec => t && nec && r.todos
  | .iefp t f nec => t && f && nec && r.todos
  | .adminCentral => autorizacaoExcecional && r.todos

/-- Source: DL 53/2022 [decreto] art. 138 n.º 4 e n.º 7 (vigor 1900-01-01). One year after the authorisation without
a homologated final list, a new authorisation is needed to proceed after the selection methods (also for procedures
pending at the entry into force). -/
def n138_precisaNovaAutorizacao (autorizacao hoje : Date) (listaHomologada : Bool) : Bool :=
  !listaHomologada && decide (addMonths autorizacao 12 ≤ hoje)

/-- Source: DL 53/2022 [decreto] art. 138 n.º 6 (vigor 1900-01-01). Hires following a procedure opened in breach of
the article are null. -/
def n138_contratacaoValida (e : Entidade138) (r : Req138) (aut : Bool) : Bool := n138_podeAbrir e r aut

/-- Camões is bound by a) to e) like the central administration (only the authorisation is dispensed). -/
theorem n138_camoes_requer_todos (r : Req138) (h : r.todos = false) (a : Bool) :
    n138_podeAbrir (.camoes true true) r a = false := by
  simp [n138_podeAbrir, h]

/-! ## Art. 141 -/

/-- Requirements of art. 141 n.º 3 a) to f). -/
structure Req141 where
  orcamentoComEncargos : Bool  -- a)
  dotacao : Bool               -- b)
  imprescindivel : Bool        -- c)
  semValorizacaoProf : Bool    -- d)
  deveresInformacao : Bool     -- e)
  demaisRequisitos : Bool      -- f)

/-- Source: DL 53/2022 [decreto] art. 141 n.º 3 (vigor 1900-01-01). All requirements hold at the time of
recruitment; d) does not apply to companies of the State business sector. -/
def Req141.cumpre (r : Req141) (empresaSEE : Bool) : Bool :=
  r.orcamentoComEncargos && r.dotacao && r.imprescindivel && (empresaSEE || r.semValorizacaoProf) &&
  r.deveresInformacao && r.demaisRequisitos

/-- Route under which a recruitment is made. -/
inductive Via141
  | planoAprovado (autorizadoNoPlano : Bool)                              -- n.º 1 and 3
  | excecional (despachoSetorial autorizacaoFinancas planoOuProposta : Bool) -- n.º 4
  | snsGlobal (despachoFinancasSaude previstoOrcamento : Bool)            -- n.º 7
  | curtaDuracao (meses : Nat) (prorrogacaoExcecional autorizacaoOrgao : Bool) -- n.º 9
  deriving DecidableEq, Repr

/-- Source: DL 53/2022 [decreto] art. 141 n.º 1, n.º 3, n.º 4, n.º 7, n.º 9 e n.º 11 (vigor 1900-01-01). A
recruitment is valid (otherwise null): under the plan route when expressly authorised in the plan and n.º 3 holds;
exceptionally by the finance member after the sectoral despacho, with n.º 3 and the plan approved or submitted with
a favourable opinion of the audit body; SNS global authorisation with charges in the approved budget; contracts up to
six months (incl. renewals) authorised by the board, extendable by six more months exceptionally, with n.º 3 a), b),
c), e), f). -/
def n141_valido (v : Via141) (r : Req141) (empresaSEE : Bool) : Bool :=
  match v with
  | .planoAprovado a => a && r.cumpre empresaSEE
  | .excecional d f p => d && f && p && r.cumpre empresaSEE
  | .snsGlobal d o => d && o
  | .curtaDuracao m prorrog aut =>
      aut && r.orcamentoComEncargos && r.dotacao && r.imprescindivel && r.deveresInformacao &&
      r.demaisRequisitos && (decide (m ≤ 6) || (prorrog && decide (m ≤ 12)))

/-- Requirement d) is never needed for short contracts of n.º 9. -/
theorem n141_curta_sem_d (m : Nat) (p a : Bool) (r : Req141) (s : Bool) :
    n141_valido (.curtaDuracao m p a) { r with semValorizacaoProf := false } s =
    n141_valido (.curtaDuracao m p a) r s := by
  simp [n141_valido]

/-- Thirteen months is never reachable under n.º 9. -/
theorem n141_curta_13 (p a : Bool) (r : Req141) (s : Bool) :
    n141_valido (.curtaDuracao 13 p a) r s = false := by
  simp [n141_valido]

/-! ## Art. 142 -/

/-- Source: DL 53/2022 [decreto] art. 142 n.º 1 a n.º 3 e n.º 6 (vigor 1900-01-01). An SEE company (not an SNS EPE)
may hire without term to replace workers leaving for reasons not attributable to it, in permanent needs, when the
new pay is the career base (or the lowest base pay in use) or the annualised cost does not exceed the replaced
one; replacing by more workers (n.º 3) requires exceptional grounds and total annualised cost not above the replaced
cost. -/
def n142_substituicaoPermitida (sns causaNaoImputavel necessidadePermanente : Bool) (nSaem nEntram : Nat)
    (basePaga : Bool) (custoNovos custoSubstituidos : Cents) (excecional : Bool) : Bool :=
  !sns && causaNaoImputavel && necessidadePermanente &&
  (if nEntram ≤ nSaem then
     (nEntram = nSaem && nSaem = 1 && (basePaga || decide (custoNovos ≤ custoSubstituidos))) ||
     decide (custoNovos ≤ custoSubstituidos)
   else excecional && decide (custoNovos ≤ custoSubstituidos))

/-- Source: DL 53/2022 [decreto] art. 142 n.º 4 (vigor 1900-01-01). The replacement may not increase the global
headcount nor personnel costs compared with the previous year. -/
def n142_semAumento (efetivosApos efetivosRef : Nat) (gastosApos gastosAnoAnterior : Cents) : Bool :=
  decide (efetivosApos ≤ efetivosRef) && decide (gastosApos ≤ gastosAnoAnterior)

/-- Source: DL 53/2022 [decreto] art. 142 n.º 5 (vigor 1900-01-01). Communication to DGTF through SIRIEF within 10
working days of the contract's effects (`diasUteisDecorridos` counted by the caller). -/
def n142_comunicacaoAtempada (diasUteisDecorridos : Nat) : Bool := decide (diasUteisDecorridos ≤ 10)

/-- If headcount is compared with the moment just before the departure, replacing `s` leavers by more than `s`
entrants always breaks n.º 4. -/
theorem n142_superior_bloqueado_mesmo_momento (n s e : Nat) (g g' : Cents) (hs : s ≤ n) (he : s < e) :
    n142_semAumento (n - s + e) n g g' = false := by
  simp [n142_semAumento]; omega

/-- Compared with the previous year, other departures can leave room for the "superior" branch. -/
theorem n142_superior_possivel_ano_anterior :
    n142_semAumento (100 - 3 + 2) 100 0 0 = true := by decide

/-! ## Art. 143 -/

/-- Source: DL 53/2022 [decreto] art. 143 n.º 2 (vigor 1900-01-01). The authorisation to hire a retired worker for
rolling-stock maintenance lasts one year unless it sets another period. -/
def n143_fimAutorizacao (inicio : Date) (prazoMeses : Option Nat) : Date :=
  addMonths inicio (prazoMeses.getD 12)

/-- Source: DL 53/2022 [decreto] art. 143 n.º 4 (vigor 1900-01-01). Start and end of functions are communicated to
CGA or social security within 10 days of each. -/
def n143_prazoComunicacao (evento : Date) : Date := Date.addDays evento 10

/-! ## Art. 144 -/

/-- Annual data for the ratio. -/
structure Ano144 where
  gastos : Cents
  volume : Cents

/-- Source: DL 53/2022 [decreto] art. 144 n.º 1 (vigor 1900-01-01). Reference year: 2019 or 2021, whichever has the
higher turnover (tie: 2021, a modelling choice). -/
def refYear (v2019 v2021 : Cents) : Nat := if v2019 > v2021 then 2019 else 2021

/-- Source: DL 53/2022 [decreto] art. 144 n.º 1 e n.º 4 (vigor 1900-01-01). The 2022 ratio of operating costs to
turnover (net of legal impositions and of authorised exceptional impacts) does not exceed the reference ratio;
compared by cross-multiplication, turnovers assumed positive. -/
def n144_racioConforme (a2019 a2021 : Ano144) (gastos2022 volume2022 deducaoExcecional : Cents) : Bool :=
  let r := if refYear a2019.volume a2021.volume = 2019 then a2019 else a2021
  decide ((gastos2022 - deducaoExcecional) * r.volume ≤ r.gastos * volume2022)

/-- Source: DL 53/2022 [decreto] art. 144 n.º 5 e n.º 6 (vigor 1900-01-01). Personnel costs (corrected) and the
travel / fleet / consultancy aggregate must not exceed 2021; an increase is allowed with the finance member's
authorisation if exceptional and supported by cost-benefit analysis, or if turnover grows at least in the same
proportion. -/
def n144_gastoConforme (g2021 g2022 v2021 v2022 : Cents) (autorizacao excecionalCustoBeneficio : Bool) : Bool :=
  decide (g2022 ≤ g2021) ||
  (autorizacao && (excecionalCustoBeneficio || decide (g2022 * v2021 ≤ g2021 * v2022)))

/-- Source: DL 10/2023 [decreto] art. 133 n.º 1 (vigor 1900-01-01). For 2023 the reference pair is 2019 / 2022. -/
def refYear2023 (v2019 v2022 : Cents) : Nat := if v2019 > v2022 then 2019 else 2022

/-- On a turnover tie the two possible tie-breaks pick different years. -/
theorem n144_empate_leituras_diferem (v : Cents) :
    refYear v v = 2021 ∧ (if v ≥ v then 2019 else 2021) = 2019 := by
  simp [refYear]

/-- 2022 and 2023 rules pick 2019 at the same time only if 2019 beats both later years. -/
theorem n144_2022_vs_2023_differ (v19 v21 v22 : Cents) :
    (refYear v19 v21 = 2019 ∧ refYear2023 v19 v22 = 2019) ↔ (v19 > v21 ∧ v19 > v22) := by
  unfold refYear refYear2023
  by_cases h1 : v19 > v21 <;> by_cases h2 : v19 > v22 <;> simp [h1, h2]

/-! ## Art. 145 -/

/-- Source: DL 53/2022 [decreto] art. 145 n.º 2 (vigor 1900-01-01). Threshold for a new investment with material
expression: € 10 000 000. -/
def n145_limiar : Cents := 1000000000

/-- Source: DL 53/2022 [decreto] art. 145 n.º 1 e n.º 2 (vigor 1900-01-01). A new investment with material
expression (excluded from debt growth) is one not in the previous year's plan whose planned spending in some year is
≥ € 10 000 000 or ≥ 10 % of the company's annual budget. -/
def n145_expressaoMaterial (noPlanoAnterior : Bool) (despesaAnual : List Cents) (orcamentoAnual : Cents) : Bool :=
  !noPlanoAnterior && despesaAnual.any (fun d => decide (n145_limiar ≤ d) || decide (orcamentoAnual ≤ 10 * d))

/-- For a company with an annual budget above € 100 000 000, the € 10 000 000 limb is the decisive one. -/
theorem n145_grande_empresa (d o : Cents) (ho : o > 10000000000) :
    (decide (n145_limiar ≤ d) || decide (o ≤ 10 * d)) = decide (n145_limiar ≤ d) := by
  unfold Cents at *
  unfold n145_limiar
  by_cases h : (1000000000 : Int) ≤ d <;> simp [h] <;> omega

/-! ## Art. 148 -/

/-- Source: DL 53/2022 [decreto] art. 148 n.º 2 (vigor 1900-01-01). A municipality may request the loan if on
2021-12-31 it met the debt limit of art. 52 n.º 1 Lei 73/2013 and its current transfers (art. 25 Lei 73/2013, budget
map 12) fall below the 2021 figure. -/
def n148_elegivel (limiteCumprido2021 : Bool) (transf2021 transf2022 : Cents) : Bool :=
  limiteCumprido2021 && decide (transf2022 < transf2021)

/-- Source: DL 53/2022 [decreto] art. 148 n.º 6 (vigor 1900-01-01). Maximum loan per municipality: the reduction of
current transfers between 2021 and 2022. -/
def n148_maximo (transf2021 transf2022 : Cents) : Cents := max 0 (transf2021 - transf2022)

/-- Source: DL 53/2022 [decreto] art. 148 n.º 8 (vigor 1900-01-01). Global ceiling of the FAM appropriation:
€ 10 000 000. -/
def n148_tetoGlobal : Cents := 1000000000

/-- Source: DL 53/2022 [decreto] art. 148 n.º 2, n.º 5, n.º 6, n.º 7 e n.º 8 (vigor 1900-01-01). A loan is allowed
iff the municipality is eligible, the joint despacho exists, maturity ≤ 10 years, amount ≤ its maximum, and the
loans granted so far plus this one stay within the global ceiling. -/
def n148_emprestimoPermitido (lim : Bool) (t21 t22 montante jaConcedido : Cents) (anos : Nat) (despacho : Bool) :
    Bool :=
  n148_elegivel lim t21 t22 && despacho && decide (anos ≤ 10) && decide (0 < montante) &&
  decide (montante ≤ n148_maximo t21 t22) && decide (jaConcedido + montante ≤ n148_tetoGlobal)

/-- Eligibility (given the debt limit) coincides with a positive maximum: n.º 2 b) and n.º 6 fit. -/
theorem n148_elegivel_iff_maximo_pos (t21 t22 : Cents) :
    n148_elegivel true t21 t22 = decide (0 < n148_maximo t21 t22) := by
  unfold Cents at *
  unfold n148_elegivel n148_maximo
  by_cases h : t22 < t21 <;> simp [h] <;> omega

/-! ## Art. 159 -/

/-- Source: DL 53/2022 [decreto] art. 159 n.º 1 (vigor 1900-01-01). In centralised procurement the thresholds of
arts. 17 and 22 DL 197/99 are applied to each participating entity's own spending: the threshold is exceeded iff some
entity's share exceeds it. -/
def n159_excedeLimite (limite : Cents) (quotas : List Cents) : Bool :=
  quotas.any (fun q => decide (q > limite))

/-- Source: DL 53/2022 [decreto] art. 159 n.º 4 e n.º 5 (vigor 1900-01-01). Maximum monthly pay of the fiscal
único, in milli-percent of the rector's / president's monthly base pay: 20 %, or for institutions with ≥ 3 organic
units with administrative and financial autonomy, 20 % + 7 % per unit beyond the central and social-action services,
never above 100 %. -/
def n159_tetoFiscalUnico (unidadesAutonomas unidadesAlem : Nat) : Rate :=
  if 3 ≤ unidadesAutonomas then min 100000 (20000 + 7000 * unidadesAlem) else 20000

/-- Source: DL 53/2022 [decreto] art. 159 n.º 4 e n.º 5 (vigor 1900-01-01). The fixed pay complies iff it does not
exceed the ceiling share of the rector's base pay. -/
def n159_remuneracaoConforme (rem vencReitor : Cents) (ua ul : Nat) : Bool :=
  decide (rem * 100000 ≤ scaled vencReitor (n159_tetoFiscalUnico ua ul))

/-- The 100 % cap binds only from 12 extra units. -/
theorem n159_cap_from_12 (ua ul : Nat) (h : 3 ≤ ua) :
    n159_tetoFiscalUnico ua ul = 100000 ↔ 12 ≤ ul := by
  unfold Rate
  simp only [n159_tetoFiscalUnico, h, if_true]; omega

/-- The exception never lowers the ceiling. -/
theorem n159_excecao_nunca_baixa (ua ul : Nat) : 20000 ≤ n159_tetoFiscalUnico ua ul := by
  have := Int.natCast_nonneg ul
  unfold Rate n159_tetoFiscalUnico; split <;> omega

/-! ## Art. 162 -/

/-- Source: DL 53/2022 [decreto] art. 162 n.º 1 (vigor 1900-01-01). Quarterly transfer by DGTF for the Azores
interisland PSO: € 2 513 111,25 at the end of each quarter. -/
def n162_trimestral : Cents := 251311125

/-- Source: DL 53/2022 [decreto] art. 162 n.º 1 (vigor 1900-01-01). Amount transferred after `q` quarters. -/
def n162_acumulado (q : Nat) : Cents := n162_trimestral * (min q 4 : Nat)

/-- Source: DL 10/2023 [decreto] art. 78 n.º 1 (vigor 1900-01-01). The 2023 quarterly transfer. -/
def n162_trimestral2023 : Cents := 251311125

/-- Source: DL 53/2022 [decreto] art. 162 n.º 2 (vigor 1900-01-01). Settlements within six months of the
homologation of the IGF report. -/
def n162_prazoAcertos (homologacao : Date) : Date := addMonths homologacao 6

theorem n162_anual : n162_acumulado 4 = 1005244500 := by decide

theorem n162_same_in_2023 : n162_trimestral = n162_trimestral2023 := rfl

example : n162_prazoAcertos ⟨2023, 8, 31⟩ = ⟨2024, 2, 29⟩ := by decide

end Law.Acts.DL_53_2022.P021
