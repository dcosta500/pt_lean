import Law.Common

/-!
# Portaria 57-A/2015 (SI: sistemas de incentivos), batch 003: eligible expenses, extensions, rates, deadlines

## Articles formalized
* Part II, Title II, Section II (qualificação e internacionalização das PME e vales): art. 51 (despesas elegíveis,
  n.ºs 1, 2, 3, 4, 6, 7, 8, 9), art. 54 (manutenção dos postos de trabalho), art. 55 (prazo de decisão dos vales),
  art. 56 (prorrogação), art. 57 (redução).
* Section III (I&D): art. 62 (regime contratual de investimento), art. 66 (critérios de elegibilidade), art. 70
  (forma e limites do incentivo), art. 71 (taxas), art. 72 (despesas elegíveis), art. 75 (obrigações), art. 76 (prazos
  de decisão), art. 77 (prorrogação), art. 78 (redução).
* Part III (FSE): art. 84 (critérios das operações), art. 88 (taxas de financiamento).
* Art. 53 is triaged (indicators; targets are set in the avisos).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Common`). Percentage comparisons are exact (`geqPct`/`leqPct`
  cross-multiply); where an amount is produced from a rate it is kept in units of 10^-5 cent (`Law.scaled`) because the
  text prescribes no rounding.
* Facts left to judgment or to other acts (acts of the management authority, "caso devidamente justificado",
  "condições de mercado", "interesse especial") are `Bool` inputs. Ceilings set "em aviso" are parameters.
* "Dias úteis" are naturals counted by the caller; art. 55 n.º 2 refers to "o período referido no n.º 3 do artigo 10.º",
  but n.º 3 of art. 10 (current text) is about delegation to intermediate bodies; the 10 working days to supply
  clarifications are in n.º 2 (and art. 76 n.º 1 c) cites n.º 2 correctly). The suspension length is therefore an input
  `periodo`, normally 10.
* Art. 51 n.º 4 b) "aquisições em condições de mercado ... a terceiros não relacionados" is applied literally to every
  expense of n.º 1 (the text does not restrict it to purchases).
* Art. 51 n.º 2 e): the aviso ceiling must itself not exceed 7 % of the other eligible costs; the eligible personnel
  cost is bounded by both.
* Art. 56/57 and 77/78: "limite" of the original execution period is passed in (24 or 12 months from art. 45; 66 for
  I&D). Months of the extension are numbered from 1; quarter q covers months 3q-2..3q. The reduction bands are read
  as applying to expenses realised *within* each quarter of the extension period (the literal "até ao final do
  primeiro, segundo ..." would make the bands overlap and would reduce expenses made before the extension).
* Art. 66 n.º 2 e): a demonstration project is limited to 18 months whatever its modality; mobilising programmes to 36.
* Art. 70 n.º 1 a) ii): the part above 1 million euros is split 75/25; the reimbursable 25 % share is merged into the
  grant when it is below 50 000 euros. Cents are floored for the reimbursable share (no rounding is stated).
  n.º 2 d): "primeiro dia do sétimo mês após" is read as the first day of the month 7 months after the month of the date.
  n.º 4: the unit of "15.000" is not stated in the DB text; euros are assumed.
* Art. 71 n.º 1: majoração c) (15 p.p.) is granted once when at least one of c.1, c.2, c.3 holds. n.º 2 and 7: "para as
  Não PME integralmente apoiadas ao abrigo do regime de minimis" is read as: the aid is de minimis aid, the 50 % ceiling
  staying. n.º 3: weights of the weighted average are the eligible expenses of each company (the text gives none).
  n.º 9: the 80 %/60 % limits are applied per activity type to the rate (ESB).
* Art. 72 n.º 5 is applied only to the two items it names (a) ii and iv of n.º 1).

## Findings
None. Observations that are not defects: art. 71 n.º 9 caps industrial research at 80 % while the majorations of
n.º 1 can add to 85 % (`taxa_investigacao_industrial_85`, `n9_limita_sse`): the cap binds exactly for micro and small
companies with a cooperation majoration. Art. 70 n.º 1 a) ii) has a cliff: the non-refundable amount falls when the
incentive crosses 1 200 000 euros (`naoReembolsavel_nao_monotono`). Art. 72 n.º 1 a) xi) caps TOC/ROC costs at
5 000 euros per project, n.º 2 a) viii) (núcleos) has no cap.

## Left out
Art. 51 n.º 1 c) i), ii) (revoked), n.º 5 (revoked); the content of the training diploma "próprio" (a flag);
art. 53 (triaged); art. 62 n.º 2 negotiation process beyond its preconditions; art. 66 n.º 2 b), d), f) only as flags
of the applicant's demonstration; art. 72 n.º 1 a) xii) and n.º 2 a) x) ("em condições a definir"); art. 76 n.ºs 2, 3.
-/

namespace Law.Acts.Portaria_57_A_2015.P003

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def leD (a b : Date) : Bool := decide (a ≤ b)
def ltD (a b : Date) : Bool := decide (a < b)

/-- `a ≥ r % of b`, exact. -/
def geqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≥ b * r)
/-- `a ≤ r % of b`, exact. -/
def leqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≤ b * r)

/-! ## Art. 51 -/

/-- Investment areas of Section II. -/
inductive Area
  | qualificacaoPME | internacionalizacaoPME | valeInternacionalizacao | valeInovacao
  deriving DecidableEq, Repr

/-- The expense items of n.º 1 (items c) i) and c) ii) are revoked and omitted). -/
inductive Cat1
  | a_i | a_ii | a_iii
  | b_i | b_ii | b_iii
  | c_iii | c_iv | c_v | c_vi | c_vii | c_viii
  | d
  | e_i | e_ii | e_iii | e_iv
  | f
  | g_i | g_ii
  deriving DecidableEq, Repr

def Cat1.grupoA : Cat1 → Bool
  | .a_i | .a_ii | .a_iii => true
  | _ => false

def Cat1.consultoria : Cat1 → Bool
  | .c_iii | .c_iv | .c_v | .c_vi | .c_vii | .c_viii => true
  | _ => false

def Cat1.formacao : Cat1 → Bool
  | .e_i | .e_ii | .e_iii | .e_iv => true
  | _ => false

/-- Items b) and e): the ones to which simplified costs may be applied (n.º 9). -/
def Cat1.feirasOuFormacao : Cat1 → Bool
  | .b_i | .b_ii | .b_iii | .e_i | .e_ii | .e_iii | .e_iv => true
  | _ => false

/-- One expense claimed under n.º 1, with the facts the conditions of n.º 1 and n.º 4 turn on. -/
structure Despesa1 where
  area : Area
  cat : Cat1
  diretamenteRelacionada : Bool
  /-- a) i, a) iii: used in the project; e) ii: exclusively used in the training project. -/
  utilizadaNoProjeto : Bool
  /-- c): service rendered by an external consultant. -/
  consultorExterno : Bool
  /-- e): within the nature and limits of the training diploma. -/
  dentroLimitesFormacao : Bool
  /-- a) iii: number of new technical staff hired in the project; level of qualification of the hire. -/
  nQuadros : Nat
  nivelQualificacao : Nat
  /-- f): months of salary claimed; employment contract; base salary within the ceiling of the aviso. -/
  mesesContrato : Nat
  contratoTrabalho : Bool
  salarioDentroLimite : Bool
  /-- n.º 4 a) -/
  exclusivoEstabelecimento : Bool
  /-- n.º 4 b) -/
  condicoesMercado : Bool
  fornecedorComCapacidade : Bool
  terceiroNaoRelacionado : Bool

/-- Conditions particular to the item of n.º 1 (alíneas a) i, a) iii, c), e), f)). -/
def Despesa1.condEspecifica (d : Despesa1) : Bool :=
  (match d.cat with
   | .a_i | .e_ii => d.utilizadaNoProjeto
   | .a_iii => d.utilizadaNoProjeto && decide (d.nQuadros ≤ 2) && decide (6 ≤ d.nivelQualificacao)
   | .f => decide (d.mesesContrato ≤ 36) && d.contratoTrabalho && d.salarioDentroLimite
   | _ => true)
  && (!d.cat.consultoria || d.consultorExterno)
  && (!d.cat.formacao || d.dentroLimitesFormacao)

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 1, n.º 4 (vigor 2021-03-31). An expense is eligible in the
qualification/internationalisation areas if it is one of the listed items, directly related to the project, meets
the item's own condition (at most two new technical staff of level >= 6, at most 36 months of salary with an
employment contract, external consultants ...) and the two conditions of n.º 4 (a: establishment, only for group a);
b: market conditions, capable supplier, unrelated third party). -/
def n1Elegivel (d : Despesa1) : Bool :=
  (d.area == .qualificacaoPME || d.area == .internacionalizacaoPME)
  && d.diretamenteRelacionada && d.condEspecifica
  && (!d.cat.grupoA || d.exclusivoEstabelecimento)
  && d.condicoesMercado && d.fornecedorComCapacidade && d.terceiroNaoRelacionado

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 1 c) iv (vigor 2021-03-31). TOC/ROC costs validating payment
requests are eligible up to 5 000 euros per project: the eligible part of the total claimed. -/
def elegivelTocRoc (totalPedido : Cents) : Cents := min totalPedido 500000

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 6 (vigor 2021-03-31). Hiring of technical staff under n.º 1 a) iii:
the monthly eligible cost is the base salary up to the aviso ceiling plus the compulsory social charges. -/
def custoMensalContratacao (salarioBase limiteAviso encargos : Cents) : Cents :=
  min salarioBase limiteAviso + encargos

/-- Facts of a hiring under n.º 6. -/
structure Contratacao6 where
  mesesCusto : Nat
  duranteExecucao : Bool
  contratoTrabalho : Bool
  dataContratacao : Date
  dataCandidatura : Date
  /-- end of the last employment link with the beneficiary or its partner/associated companies, if any -/
  ultimoVinculo : Option Date
  criacaoLiquidaPostos : Bool
  gerenteAdminSocio : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 6 (vigor 2021-03-31). Conditions a) to f) for the hiring costs:
salary costs during execution for at most 24 months; employment contract; hired after the application date; no link in
the 12 months before the application; net job creation; not a manager/administrator/partner post. -/
def contratacaoN6Ok (c : Contratacao6) : Bool :=
  decide (c.mesesCusto ≤ 24) && c.duranteExecucao
  && c.contratoTrabalho
  && ltD c.dataCandidatura c.dataContratacao
  && (match c.ultimoVinculo with
      | none => true
      | some v => leD (addMonths v 12) c.dataCandidatura)
  && c.criacaoLiquidaPostos && !c.gerenteAdminSocio

/-- Expense items of n.º 2 (joint projects, for the promoters). -/
inductive Cat2 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 2 e) (vigor 2021-03-31). The personnel costs of the promoting
entity are eligible up to the ceiling fixed in the aviso, which may not exceed 7 % of the other eligible costs of
the joint project: `pessoal` respects both. -/
def pessoalPromotor2eOk (pessoal avisoLimite outrosCustos : Cents) : Bool :=
  decide (pessoal ≤ avisoLimite) && leqPct avisoLimite outrosCustos 7000 && leqPct pessoal outrosCustos 7000

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 2, n.º 3 (vigor 2021-03-31). Joint project, promoters: items
a) to d) are eligible; the n.º 2 expenses together may not exceed 20 % of the total eligible costs of the modality,
or a lower maximum fixed in the aviso. -/
def n2NoLimite (despesasN2 totalElegivel : Cents) (avisoMax : Option Rate) : Bool :=
  leqPct despesasN2 totalElegivel (min 20000 (avisoMax.getD 20000))

/-- Expense types of the vales (n.º 7). -/
inductive ConsultVale | prospecaoMercado | inovacao
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 7, n.º 8 (vigor 2021-03-31). Vales: the vale internacionalização covers
market-prospecting consultancy, the vale inovação innovation consultancy; both cumulatively need the three
conditions of n.º 8 (exclusively attributable to the establishment, market conditions with unrelated third parties,
accredited supplier). -/
def valeElegivel (area : Area) (tipo : ConsultVale) (exclusivoEstabelecimento condicoesMercadoNaoRelacionado
    entidadeAcreditada : Bool) : Bool :=
  ((area == .valeInternacionalizacao && tipo == .prospecaoMercado)
    || (area == .valeInovacao && tipo == .inovacao))
  && exclusivoEstabelecimento && condicoesMercadoNaoRelacionado && entidadeAcreditada

/-- Source: Portaria 57-A/2015 [anexo] art. 51 n.º 9 (vigor 2021-03-31). Eligible costs are real costs justified by
paid invoices or equivalent accounting documents; only items b) and e) of n.º 1 may instead use simplified costs. -/
def justificacaoN9Ok (cat : Cat1) (documentoPagoOuEquivalente usaCustosSimplificados : Bool) : Bool :=
  documentoPagoOuEquivalente || (usaCustosSimplificados && cat.feirasOuFormacao)

/-- Simplified costs cannot replace documents for a salary or consultancy item. -/
theorem simplificados_so_feiras_formacao (cat : Cat1) :
    justificacaoN9Ok cat false true = true ↔ cat.feirasOuFormacao = true := by
  simp [justificacaoN9Ok]

/-- A purchase of equipment from a related party is never eligible, whatever the other conditions. -/
theorem relacionado_nunca_elegivel (d : Despesa1) (h : d.terceiroNaoRelacionado = false) :
    n1Elegivel d = false := by
  simp [n1Elegivel, h]

/-- The vales areas never qualify under n.º 1 (they have their own list in n.º 7). -/
theorem vales_fora_do_n1 (d : Despesa1) (h : d.area = .valeInovacao ∨ d.area = .valeInternacionalizacao) :
    n1Elegivel d = false := by
  rcases h with h | h <;> simp [n1Elegivel, h]

/-- n.º 6 d) interacts with n.º 6 c): a hire already linked to the beneficiary 11 months before the application is
excluded. -/
example : contratacaoN6Ok
    { mesesCusto := 24, duranteExecucao := true, contratoTrabalho := true,
      dataContratacao := ⟨2020, 6, 1⟩, dataCandidatura := ⟨2020, 3, 1⟩,
      ultimoVinculo := some ⟨2019, 4, 1⟩, criacaoLiquidaPostos := true, gerenteAdminSocio := false } = false := by
  decide

/-! ## Art. 54 -/

/-- Source: Portaria 57-A/2015 [anexo] art. 54 (vigor 1900-01-01). For qualification and internationalisation projects
the supported jobs must be kept for three years from project completion; a technical hire may be replaced by one with
at least equivalent qualification. `true` when the obligation is met for one supported post at date `hoje`. -/
def postoMantido (conclusao hoje : Date) (nivelOriginal nivelAtual : Nat) (substituido postoOcupado : Bool) : Bool :=
  if leD hoje (addMonths conclusao 36) then
    postoOcupado && (!substituido || decide (nivelOriginal ≤ nivelAtual))
  else true

/-- A replacement with a lower qualification breaches the obligation during the three years, not after. -/
theorem substituicao_inferior_so_antes_de_3_anos :
    postoMantido ⟨2020, 1, 1⟩ ⟨2022, 12, 31⟩ 6 5 true true = false
    ∧ postoMantido ⟨2020, 1, 1⟩ ⟨2023, 1, 2⟩ 6 5 true true = true := by
  decide

/-! ## Art. 55, 76: decision deadlines -/

/-- Working days left to count against a deadline after the suspensions: each clarification request suspends the
deadline for `periodo` working days. -/
def diasEfetivos (decorridos pedidos periodo : Nat) : Nat := decorridos - pedidos * periodo

/-- Source: Portaria 57-A/2015 [anexo] art. 55 n.º 1, n.º 2 (vigor 1900-01-01). For the vales the reasoned decision is due
within 20 working days of the closing date; each request for clarifications suspends the deadline for the period
`periodo` (10 working days in art. 10 n.º 2). -/
def decisaoValesEmPrazo (decorridos pedidos periodo : Nat) : Bool :=
  decide (diasEfetivos decorridos pedidos periodo ≤ 20)

/-- More clarification requests never make a decision late. -/
theorem decisaoVales_monotona (d p q : Nat) (h : decisaoValesEmPrazo d p q = true) :
    decisaoValesEmPrazo d (p + 1) q = true := by
  simp only [decisaoValesEmPrazo, diasEfetivos, decide_eq_true_eq] at *
  rw [Nat.add_mul, Nat.one_mul]; omega

/-- Source: Portaria 57-A/2015 [anexo] art. 76 n.º 1 a), c) (vigor 2017-04-21). Vale I&D: decision within 20 working
days of the closing date, suspended by requests for clarification. -/
def decisaoValeIDEmPrazo (decorridos pedidos periodo : Nat) : Bool :=
  decide (diasEfetivos decorridos pedidos periodo ≤ 20)

/-- Source: Portaria 57-A/2015 [anexo] art. 76 n.º 1 b), c) (vigor 2017-04-21). Regime contratual: decision within 60
working days of the approval of the pre-commitment (pré-vinculação), suspended by requests for clarification. -/
def decisaoRegimeContratualEmPrazo (decorridosDesdePreVinculacao pedidos periodo : Nat) : Bool :=
  decide (diasEfetivos decorridosDesdePreVinculacao pedidos periodo ≤ 60)

/-- Source: Portaria 57-A/2015 [anexo] art. 76 n.º 4 (vigor 2017-04-21). The pre-commitment request is decided within
60 working days of the application; n.º 1 c) suspends only the deadlines of n.º 1 a) and b), so no suspension here. -/
def preVinculacaoEmPrazo (decorridosDesdeCandidatura : Nat) : Bool :=
  decide (decorridosDesdeCandidatura ≤ 60)

/-- A regime-contratual project can take up to 120 working days (without suspensions) from application to decision:
60 for the pre-commitment and 60 more from its approval. -/
theorem regime_contratual_ate_120 (a b : Nat) (h1 : preVinculacaoEmPrazo a = true)
    (h2 : decisaoRegimeContratualEmPrazo b 0 10 = true) : a + b ≤ 120 := by
  simp only [preVinculacaoEmPrazo, decisaoRegimeContratualEmPrazo, diasEfetivos, decide_eq_true_eq] at *
  omega

/-! ## Arts. 56, 57, 77, 78: extension of the execution period and the reduction -/

/-- Outcome of a request to extend the execution period. -/
inductive Prorrogacao | semReducao | comReducao | inadmissivel
  deriving DecidableEq, Repr

/-- Generic rule: with original limit `limite`, `maxExtra` further months at most (12, or 6 for the short cases);
only "em casos devidamente justificados". -/
def classificaProrrogacao (limite maxExtra duracaoTotal : Nat) (justificado : Bool) : Prorrogacao :=
  if !justificado then .inadmissivel
  else if duracaoTotal ≤ limite then .semReducao
  else if duracaoTotal ≤ limite + maxExtra then .comReducao
  else .inadmissivel

/-- Reduction of eligible expenses, in milli-percent, for an expense realised in month `k` (from 1) of the extension
period. `curto`: 2 quarters (vales / demonstrators / vale I&D); otherwise 4 quarters. -/
def reducaoMes (curto : Bool) (k : Nat) : Option Rate :=
  match (k + 2) / 3 with
  | 1 => some 5000
  | 2 => some 10000
  | 3 => if curto then none else some 15000
  | 4 => if curto then none else some 20000
  | _ => none

/-- Months of extension after the original limit that the reduction table covers. -/
def maxExtra (curto : Bool) : Nat := if curto then 6 else 12

/-- Reduced value (units of 10^-5 cent) of an expense realised in month `k` of the extension; `none` when the
extension period does not reach month `k`. -/
def valorAposReducao (despesa : Cents) (curto : Bool) (k : Nat) : Option Int :=
  (reducaoMes curto k).map fun r => despesa * (100000 - r)

/-- Force majeure: the authority may waive the reduction if the occurrence is proven within 30 days of its verification;
`autoridadeDispensa` is the authority's discretionary decision. -/
def reducaoDispensada (forcaMaiorAtrasoIrrecuperavel : Bool) (diasAteComprovar : Nat) (autoridadeDispensa : Bool) : Bool :=
  forcaMaiorAtrasoIrrecuperavel && decide (diasAteComprovar ≤ 30) && autoridadeDispensa

/-- Original execution limit of qualification/internationalisation projects (art. 45 n.º 1 e): 24 months; vales
(art. 45 n.º 4 c): 12 months, as read in the DB text. -/
def limiteBase56 (vale : Bool) : Nat := if vale then 12 else 24

/-- Source: Portaria 57-A/2015 [anexo] art. 56 n.º 1 (vigor 2017-04-21). Extension of the execution period (justified
cases): up to the art. 45 limit without reduction; beyond it up to 12 months (6 for vales) with reduction. -/
def prorrogacao56 (vale : Bool) (duracaoTotal : Nat) (justificado : Bool) : Prorrogacao :=
  classificaProrrogacao (limiteBase56 vale) (if vale then 6 else 12) duracaoTotal justificado

/-- Source: Portaria 57-A/2015 [anexo] art. 56 n.º 2 (vigor 2017-04-21). The authority may not apply the reduction on
force majeure proven within 30 days. -/
def dispensa56 (forcaMaior : Bool) (diasAteComprovar : Nat) (autoridadeDispensa : Bool) : Bool :=
  reducaoDispensada forcaMaior diasAteComprovar autoridadeDispensa

/-- Source: Portaria 57-A/2015 [anexo] art. 57 a), b) (vigor 2017-04-21). Reduction of the eligible expenses realised
in the 1st/2nd/3rd/4th quarter of the extension: 5/10/15/20 % (qualification and internationalisation) and in the 1st/2nd
quarter: 5/10 % (vales). -/
def reducao57 (vale : Bool) (k : Nat) : Option Rate := reducaoMes vale k

/-- Maximum duration of the projects of art. 66 by type and modality; the aviso/justification exceptions are separate. -/
inductive Projeto66
  | idEmpresas | demonstrador | mobilizador | nucleo | propriedadeIndustrial | internacionalizacaoID | valeID
  deriving DecidableEq, Repr

inductive Modalidade | individual | copromocao
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 2 e), n.º 3 e), n.º 5 b), n.º 6 c), n.º 7 d) (vigor 2017-04-21). Maximum
execution duration in months: I&D empresas 24 (individual) / 36 (co-promotion); mobilising programmes 36;
demonstration projects 18; núcleos 24 / 36; industrial property 36; internationalisation I&D 24; vale I&D 12. -/
def duracaoMax66 : Projeto66 → Modalidade → Nat
  | .idEmpresas, .individual => 24
  | .idEmpresas, .copromocao => 36
  | .mobilizador, _ => 36
  | .demonstrador, _ => 18
  | .nucleo, .individual => 24
  | .nucleo, .copromocao => 36
  | .propriedadeIndustrial, _ => 36
  | .internacionalizacaoID, _ => 24
  | .valeID, _ => 12

/-- Whether the maximum duration admits "casos devidamente justificados" (n.º 2 e, 3 e, 6 c; not n.º 5 b, 7 d). -/
def duracaoExcecionavel66 : Projeto66 → Bool
  | .propriedadeIndustrial | .valeID => false
  | _ => true

/-- Source: Portaria 57-A/2015 [anexo] art. 77 n.º 1 (vigor 2017-04-21). Extension of I&D projects: up to the art. 66
limit without reduction; beyond it up to 12 months (6 for demonstration projects and vale I&D) with reduction. -/
def prorrogacao77 (p : Projeto66) (m : Modalidade) (duracaoTotal : Nat) (justificado : Bool) : Prorrogacao :=
  classificaProrrogacao (duracaoMax66 p m) (if p = .demonstrador || p = .valeID then 6 else 12) duracaoTotal justificado

/-- Source: Portaria 57-A/2015 [anexo] art. 77 n.º 2 (vigor 2017-04-21). Force-majeure waiver of the reduction (30 days). -/
def dispensa77 (forcaMaior : Bool) (diasAteComprovar : Nat) (autoridadeDispensa : Bool) : Bool :=
  reducaoDispensada forcaMaior diasAteComprovar autoridadeDispensa

/-- Source: Portaria 57-A/2015 [anexo] art. 78 a), b) (vigor 2017-04-21). Reduction of the expenses realised in the
quarters of the extension: 5/10/15/20 % for I&D projects other than demonstration and vale I&D, 5/10 % for those. -/
def reducao78 (p : Projeto66) (k : Nat) : Option Rate :=
  reducaoMes (p = .demonstrador || p = .valeID) k

/-- Every month of the maximum extension is covered by a reduction band, and the first month after it by none: the
tables of arts. 57 and 78 match the 12/6-month limits of arts. 56 and 77 exactly. -/
theorem reducao_cobre_prorrogacao (curto : Bool) :
    (∀ k, k < 20 → 1 ≤ k → k ≤ maxExtra curto → (reducaoMes curto k).isSome = true)
    ∧ reducaoMes curto (maxExtra curto + 1) = none := by
  cases curto <;> decide

/-- The reduction never decreases within the extension period. -/
theorem reducao_monotona (curto : Bool) :
    ∀ k, k < 20 → 1 ≤ k → k < maxExtra curto →
      (reducaoMes curto k).getD 0 ≤ (reducaoMes curto (k + 1)).getD 0 := by
  cases curto <;> decide

/-- The worst reduction is 20 % (four quarters), 10 % in the short cases. -/
theorem reducao_maxima (curto : Bool) :
    ∀ k, k < 20 → (reducaoMes curto k).getD 0 ≤ (if curto then 10000 else 20000) := by
  cases curto <;> decide

/-- An extension to 6 months past the limit is penalised in the short cases (demonstration, vales) up to 10 %, while the
same lateness in the other cases is only at 10 % after the 6th month (second quarter). -/
theorem sexto_mes_igual : reducaoMes true 6 = reducaoMes false 6 := by decide

/-- The maximum total duration for I&D with extension (limit + 12 or 6), e.g. a mobilising programme: 48 months. -/
theorem duracao_total_maxima_mobilizador :
    prorrogacao77 .mobilizador .individual 48 true = .comReducao
    ∧ prorrogacao77 .mobilizador .individual 49 true = .inadmissivel
    ∧ prorrogacao77 .demonstrador .individual 24 true = .comReducao
    ∧ prorrogacao77 .demonstrador .individual 25 true = .inadmissivel := by
  decide

/-- Without justification no extension is admissible, even inside the limit. -/
theorem sem_justificacao_inadmissivel (l e d : Nat) : classificaProrrogacao l e d false = .inadmissivel := rfl

/-- The vales have half the extension of the other projects and the same first two bands. -/
theorem vales_metade : maxExtra true * 2 = maxExtra false := by decide

/-! ## Art. 62 -/

/-- Facts of a project proposed for the regime contratual de investimento. -/
structure Projeto62 where
  tipologiaID : Bool
  custoTotalElegivel : Cents
  /-- "se revelem de especial interesse para a economia nacional" (judgment) -/
  especialInteresse : Bool
  /-- recognised as strategic by joint dispatch of the ministers for regional development and the economy -/
  despachoConjunto : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 62 n.º 1 a) (vigor 1900-01-01). Special-interest I&D projects: total eligible
cost of at least 10 million euros and of special interest to the national economy. -/
def interesseEspecial62 (p : Projeto62) : Bool :=
  p.tipologiaID && decide (p.custoTotalElegivel ≥ 1000000000) && p.especialInteresse

/-- Source: Portaria 57-A/2015 [anexo] art. 62 n.º 1 b) (vigor 1900-01-01). Strategic-interest I&D projects: recognised
by joint dispatch, whatever their cost. -/
def interesseEstrategico62 (p : Projeto62) : Bool := p.tipologiaID && p.despachoConjunto

/-- Source: Portaria 57-A/2015 [anexo] art. 62 n.º 1, n.º 2 (vigor 1900-01-01). A project follows the regime contratual if it
is of special or strategic interest; it must meet the eligibility and selection criteria and undergo the specific
negotiation preceded by the authority's pre-commitment on the maximum incentive. -/
def segueRegimeContratual (p : Projeto62) (cumpreCriterios temPreVinculacao : Bool) : Bool :=
  (interesseEspecial62 p || interesseEstrategico62 p) && cumpreCriterios && temPreVinculacao

/-- Source: Portaria 57-A/2015 [anexo] art. 62 n.º 3 (vigor 1900-01-01). Different rules from the regulation may apply
when the beneficiary shows a more favourable EU incentive regime in another member state, without prejudice to the
state-aid rules and the eligibility rules of the operational programmes. -/
def regrasDiferentesAdmissiveis (regimeMaisFavoravelOutroEstado respeitaAuxiliosEstado respeitaElegibilidadePO : Bool) : Bool :=
  regimeMaisFavoravelOutroEstado && respeitaAuxiliosEstado && respeitaElegibilidadePO

/-- The strategic-interest limb has no cost threshold; the special-interest limb needs 10 million euros. -/
theorem limiares_62 (p : Projeto62) (h : p.custoTotalElegivel < 1000000000) :
    interesseEspecial62 p = false := by
  simp [interesseEspecial62, Int.not_le.mpr h]

theorem estrategico_sem_limiar (c : Cents) :
    interesseEstrategico62 ⟨true, c, false, true⟩ = true := by
  simp [interesseEstrategico62]

/-! ## Art. 66 -/

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 3 (vigor 2017-04-21). Facts of the
criteria of n.º 3. -/
structure CriteriosNucleo66 where
  -- n.º 3
  contrataDoutoradoOuQuadro : Bool
  integradoEstrategiaEPlano : Bool
  sistemaGestaoIDICertificado : Bool
  temNaoPME : Bool
  naoPMECooperaComPME : Bool
  custosPME : Cents
  custosTotais : Cents
  temIncentivoContratacao : Bool
  postosMantidos3Anos : Bool
  formacaoCoerente : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 7 (vigor 2017-04-21). Facts of the
criteria of n.º 7. -/
structure CriteriosValeID66 where
  -- n.º 7
  dataInicioContratacao : Date
  naoProjetoEmCurso : Bool
  problemaClaro : Bool
  incrementalNaoRecorrente : Bool
  aquisicaoEntidadeAcreditada : Bool
  entidadesAcreditadasNoDominio : Nat
  entidadesConsultadas : Nat

/-- The facts on which the eligibility criteria of art. 66 turn. Judgments are Bool inputs. -/
structure Criterios66 extends CriteriosNucleo66, CriteriosValeID66 where
  -- n.º 1
  dataCandidatura : Date
  dataInicioTrabalhos : Date
  dominiosPrioritarios : Bool
  fontesFinanciamento : Bool
  viabilidade : Bool
  orcamentoDetalhado : Bool
  dataDecisao : Date
  dataInicioExecucao : Date
  efeitoIncentivo : Bool
  -- n.º 2
  incertezasTecnicas : Bool
  desenvolvimentoSignificativoOuInovador : Bool
  recursosHumanosQualificados : Bool
  analiseEstrategiaII : Bool
  duracaoMeses : Nat
  duracaoJustificada : Bool
  demonstracaoEDivulgacao : Bool
  avisoComPreQualificacao : Bool
  selecionadoPreQualificacao : Bool
  -- n.º 4
  lider : Bool
  contratoConsorcio : Bool
  contributoRelevante : Bool
  consorcioCompleto : Bool
  -- n.º 5
  complementoDeID : Bool
  -- n.º 6
  planoInternacional2Anos : Bool
  temHistoricoEuropeu : Bool
  adicionalidade : Bool
  -- n.º 8
  novaAtividade : Bool
  expandeAtividade : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 1 (vigor 2017-04-21). Criteria a) to g) common to all projects other
than vale I&D: application before the start of works, smart-specialisation domains, financing, viability, detailed
budget, execution starts within six months of the decision, incentive effect. -/
def criterios1 (c : Criterios66) : Bool :=
  ltD c.dataCandidatura c.dataInicioTrabalhos && c.dominiosPrioritarios && c.fontesFinanciamento && c.viabilidade
  && c.orcamentoDetalhado && leD c.dataInicioExecucao (addMonths c.dataDecisao 6) && c.efeitoIncentivo

/-- Duration check shared by the maximum-duration criteria. -/
def duracaoOk (p : Projeto66) (m : Modalidade) (c : Criterios66) : Bool :=
  decide (c.duracaoMeses ≤ duracaoMax66 p m) || (duracaoExcecionavel66 p && c.duracaoJustificada)

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 2 (vigor 2017-04-21). Additional criteria of I&D empresas, demonstration
projects and mobilising programmes: technical uncertainty, significant development (innovative for demonstrators),
qualified staff, I&I strategy, maximum duration (24/36/18 months, justified exceptions), real-life demonstration and
dissemination plan (demonstrators), selection in the pre-qualification phase when the aviso has one. -/
def criterios2 (p : Projeto66) (m : Modalidade) (c : Criterios66) : Bool :=
  c.incertezasTecnicas && c.desenvolvimentoSignificativoOuInovador && c.recursosHumanosQualificados
  && c.analiseEstrategiaII && duracaoOk p m c
  && (p != .demonstrador || c.demonstracaoEDivulgacao)
  && (!c.avisoComPreQualificacao || c.selecionadoPreQualificacao)

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 3 (vigor 2017-04-21). Criteria of the núcleos I&D: a doctorate or degree-level
hire with R&D experience, integration in the I&D strategy and plan, an I&D management system certified under NP 4457 by
the completion, 30 % of the total eligible costs borne by the PME when non-PME take part (and cooperate effectively),
duration 24/36 months, three-year job retention when hiring is incentivised, coherent training project. -/
def criterios3 (m : Modalidade) (c : Criterios66) : Bool :=
  c.recursosHumanosQualificados && c.contrataDoutoradoOuQuadro && c.integradoEstrategiaEPlano
  && c.sistemaGestaoIDICertificado
  && (!c.temNaoPME || (c.naoPMECooperaComPME && geqPct c.custosPME c.custosTotais 30000))
  && duracaoOk .nucleo m c
  && (!c.temIncentivoContratacao || c.postosMantidos3Anos)
  && c.formacaoCoerente

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 4 (vigor 2017-04-21). Co-promotion projects additionally need a leader, a
consortium contract, a relevant contribution of each consortium member and a complete consortium. -/
def criterios4 (c : Criterios66) : Bool :=
  c.lider && c.contratoConsorcio && c.contributoRelevante && c.consorcioCompleto

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 5 (vigor 2017-04-21). Industrial-property projects: complement of
financed I&D projects, at most 36 months. -/
def criterios5 (c : Criterios66) : Bool :=
  c.complementoDeID && decide (c.duracaoMeses ≤ 36)

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 6 (vigor 2017-04-21). Internationalisation I&D: two-year plan for
international programmes, additionality when there is a history of European participation, at most 24 months
(justified exceptions). -/
def criterios6 (m : Modalidade) (c : Criterios66) : Bool :=
  c.planoInternacional2Anos && (!c.temHistoricoEuropeu || c.adicionalidade) && duracaoOk .internacionalizacaoID m c

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 7 (vigor 2017-04-21). Vale I&D: smart-specialisation domain; application
before contracting the provider; financing; at most 12 months; not an ongoing project of the accredited entity; clear
problem; incremental, non-recurring activity; purchase from a registered accredited entity after consulting at
least two accredited entities in the domain when there are that many. -/
def criterios7 (c : Criterios66) : Bool :=
  c.dominiosPrioritarios && ltD c.dataCandidatura c.dataInicioContratacao && c.fontesFinanciamento
  && decide (c.duracaoMeses ≤ 12) && c.naoProjetoEmCurso && c.problemaClaro && c.incrementalNaoRecorrente
  && c.aquisicaoEntidadeAcreditada
  && decide (c.entidadesConsultadas ≥ min 2 c.entidadesAcreditadasNoDominio)

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 8 (vigor 2017-04-21). A project in a new economic activity must show
that it expands the company's economic activity. -/
def criterios8 (c : Criterios66) : Bool := !c.novaAtividade || c.expandeAtividade

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 1 to n.º 8 (vigor 2017-04-21). Eligibility of a project: the criteria of n.º 1
(except vale I&D, which has n.º 7), those of its type (n.º 2, 3, 5, 6), those of n.º 4 in co-promotion, and n.º 8. -/
def elegivel66 (p : Projeto66) (m : Modalidade) (c : Criterios66) : Bool :=
  (match p with
   | .valeID => criterios7 c
   | .idEmpresas | .demonstrador | .mobilizador => criterios1 c && criterios2 p m c
   | .nucleo => criterios1 c && criterios3 m c
   | .propriedadeIndustrial => criterios1 c && criterios5 c
   | .internacionalizacaoID => criterios1 c && criterios6 m c)
  && (m != .copromocao || p == .valeID || criterios4 c)
  && criterios8 c

/-- Source: Portaria 57-A/2015 [anexo] art. 66 n.º 9 (vigor 2017-04-21). Partners of a co-promotion project that are not
beneficiaries may take part but receive no incentive. -/
def parceiroNaoBeneficiarioOk (incentivoRecebido : Cents) : Bool := decide (incentivoRecebido = 0)

/-- Duration limits are at most 36 months, and the vale I&D is the shortest. -/
theorem duracao66_limites (p : Projeto66) (m : Modalidade) :
    duracaoMax66 p m ≤ 36 ∧ 12 ≤ duracaoMax66 p m := by
  cases p <;> cases m <;> decide

/-- The two single-duration limits without a justification exception (industrial property, vale I&D) are exactly
those whose execution period cannot be exceeded by justification; the others can. -/
theorem sem_excecao_de_duracao (p : Projeto66) :
    duracaoExcecionavel66 p = false ↔ (p = .propriedadeIndustrial ∨ p = .valeID) := by
  cases p <;> decide

/-! ## Art. 70 -/

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 1 a) i, ii (vigor 1900-01-01). Reimbursable part of the incentive of an
I&D company project: nothing up to 1 million euros; above it 25 % of the excess, unless that share is below 50 000
euros, in which case it is merged into the non-reimbursable incentive. The 25 % is floored to the cent. -/
def reembolsavel (incentivo : Cents) : Cents :=
  let excesso := incentivo - 100000000
  if excesso ≤ 0 then 0
  else if excesso / 4 < 5000000 then 0 else excesso / 4

/-- Non-reimbursable part (n.º 1 a) i, ii; b) for non-business I&I entities the whole incentive). -/
def naoReembolsavel (incentivo : Cents) : Cents := incentivo - reembolsavel incentivo

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 1 b) (vigor 1900-01-01). Non-business entities of the I&I system receive
the whole incentive as non-reimbursable. -/
def naoReembolsavelEntidadeNaoEmpresarial (incentivo : Cents) : Cents := incentivo

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Núcleos I&D, industrial property and
internationalisation I&D projects: the whole incentive is non-reimbursable. -/
def naoReembolsavelNucleosPIInternacional (incentivo : Cents) : Cents := incentivo

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 4 (vigor 1900-01-01). Vale I&D: non-reimbursable incentive limited to
15 000 per project (euros assumed). -/
def incentivoValeID (pedido : Cents) : Cents := min pedido 1500000

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 2 b), c) (vigor 1900-01-01). Repayment plan: seven years in total, a
three-year grace period and four years of repayment, in equal successive half-yearly instalments, hence 8
instalments; the instalment is the floored eighth and the remainder is returned by `restoReembolso`. -/
def prestacaoReembolso (reemb : Cents) : Cents := reemb / 8
def restoReembolso (reemb : Cents) : Cents := reemb % 8
def prazoTotalReembolsoMeses : Nat := 7 * 12
def carenciaMeses : Nat := 3 * 12
def periodoReembolsoMeses : Nat := 4 * 12
def nPrestacoes : Nat := periodoReembolsoMeses / 6

/-- Source: Portaria 57-A/2015 [anexo] art. 70 n.º 2 d) (vigor 1900-01-01). The repayment term starts on the first day of
the month after the first payment of the incentive, or on the first day of the seventh month after the date of the
acceptance term or contract, whichever comes first. -/
def inicioReembolso (primeiroPagamento : Option Date) (termoOuContrato : Date) : Date :=
  let diaSeguinte (d : Date) : Date := addMonths ⟨d.y, d.m, 1⟩ 1
  let alt := addMonths ⟨termoOuContrato.y, termoOuContrato.m, 1⟩ 7
  match primeiroPagamento with
  | none => alt
  | some p => if leD (diaSeguinte p) alt then diaSeguinte p else alt

/-- The reimbursable part is zero up to 1 200 000 euros... -/
theorem reembolsavel_zero_ate_1M200 (i : Cents) (h : i < 120000000) : reembolsavel i = 0 := by
  have key : ∀ x : Int, x < 120000000 → (if x - 100000000 ≤ 0 then 0 else if (x - 100000000) / 4 < 5000000 then 0 else (x - 100000000) / 4) = (0 : Int) := by
    intro x hx
    split
    · rfl
    · split
      · rfl
      · omega
  exact key i h

/-- ... and jumps to 50 000 euros at exactly 1 200 000 euros (not before). -/
theorem reembolsavel_salto : reembolsavel 119999999 = 0 ∧ reembolsavel 120000000 = 5000000 := by decide

/-- Non-monotone: a higher incentive can mean a smaller non-reimbursable grant. -/
theorem naoReembolsavel_nao_monotono :
    ∃ a b : Cents, a < b ∧ naoReembolsavel b < naoReembolsavel a :=
  ⟨119999999, 120000000, by decide, by decide⟩

/-- The two parts always add up to the incentive. -/
theorem partes_somam (i : Cents) : reembolsavel i + naoReembolsavel i = i := by
  unfold naoReembolsavel
  have key : ∀ x y : Int, x + (y - x) = y := by intro x y; omega
  exact key _ _

/-- The grace period and the repayment period fill the seven years; four years of half-yearly instalments are 8. -/
theorem plano_reembolso : carenciaMeses + periodoReembolsoMeses = prazoTotalReembolsoMeses ∧ nPrestacoes = 8 := by decide

/-- The instalments (8 equal ones plus the remainder) add up to the reimbursable amount. -/
theorem prestacoes_somam (r : Cents) : nPrestacoes * prestacaoReembolso r + restoReembolso r = r := by
  simp only [nPrestacoes, periodoReembolsoMeses, prestacaoReembolso, restoReembolso]
  show (8 : Int) * (r / 8) + r % 8 = r
  omega

/-- Of two instalments of the repayment term start rule, the earlier one is taken. -/
theorem inicio_reembolso_exemplo :
    inicioReembolso (some ⟨2020, 3, 15⟩) ⟨2020, 1, 20⟩ = ⟨2020, 4, 1⟩
    ∧ inicioReembolso (some ⟨2020, 10, 15⟩) ⟨2020, 1, 20⟩ = ⟨2020, 8, 1⟩ := by decide

/-! ## Art. 71 -/

/-- Company size; `grande` stands for "Não PME". -/
inductive Porte | micro | pequena | media | grande
  deriving DecidableEq, Repr

def Porte.pme : Porte → Bool
  | .grande => false
  | _ => true

/-- Majoration for the type of company (also used for training, n.º 6 b): 10 p.p. medium, 20 p.p. micro and small. -/
def majTipoEmpresa : Porte → Rate
  | .media => 10000
  | .micro | .pequena => 20000
  | .grande => 0

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 1 c.1 (vigor 2018-12-11). Majoração "Cooperação entre empresas": effective
cooperation between autonomous companies, no company bearing more than 70 % of the eligible expenses, and at least
one PME involved or I&D in at least two member states. -/
def cooperacaoEmpresas (autonomas : Bool) (maiorParteMilliPct : Rate) (comPME idDoisEstados : Bool) : Bool :=
  autonomas && decide (maiorParteMilliPct ≤ 70000) && (comPME || idDoisEstados)

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 1 c.2 (vigor 2018-12-11). Majoração "Cooperação com entidades não empresariais":
their share is at least 10 % of the eligible expenses and they may publish the results of their own I&D. -/
def cooperacaoSIeI (parteSIeI despesasElegiveis : Cents) (direitoPublicar : Bool) : Bool :=
  geqPct parteSIeI despesasElegiveis 10000 && direitoPublicar

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 1 a), b), c) (vigor 2018-12-11). Maximum rate for I&D empresas,
demonstrators and mobilising programmes: base 25 %, +25 p.p. for industrial research, +10/20 p.p. for company type,
+15 p.p. if at least one of c.1, c.2, c.3 (cooperation with companies, with non-business I&I entities, wide
dissemination of results) holds. -/
def taxaMaxima71 (investigacaoIndustrial : Bool) (porte : Porte) (c1 c2 c3 : Bool) : Rate :=
  25000 + (if investigacaoIndustrial then 25000 else 0) + majTipoEmpresa porte
    + (if c1 || c2 || c3 then 15000 else 0)

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 9 (vigor 2018-12-11). The overall incentive of a beneficiary may not
exceed, in ESB, 80 % of eligible expenses for industrial research and 60 % for experimental development. -/
def limiteN9 (investigacaoIndustrial : Bool) : Rate := if investigacaoIndustrial then 80000 else 60000

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 1, n.º 8, n.º 9 (vigor 2018-12-11). The rate that applies to the eligible expenses
of one beneficiary and one activity type: the n.º 1 maximum, capped by n.º 9. -/
def taxaEfetiva71 (investigacaoIndustrial : Bool) (porte : Porte) (c1 c2 c3 : Bool) : Rate :=
  min (taxaMaxima71 investigacaoIndustrial porte c1 c2 c3) (limiteN9 investigacaoIndustrial)

/-- Result of rules that may make the aid de minimis. -/
structure TaxaDM where
  taxaMaxima : Rate
  deMinimis : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 2 (vigor 2018-12-11). Trade fairs and exhibitions (stands): financed at
up to 50 % of eligible expenses; for non-PME the aid is de minimis. -/
def taxaFeiras (porte : Porte) : TaxaDM := ⟨50000, !porte.pme⟩

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 7 (vigor 2018-12-11). Industrial property and internationalisation I&D:
rate up to 50 %; for non-PME de minimis. -/
def taxaPIeInternacional (porte : Porte) : TaxaDM := ⟨50000, !porte.pme⟩

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 5 (vigor 2018-12-11). Núcleos I&D (except training expenses): rate up to 50 %
for PME and 15 % for non-PME. -/
def taxaNucleo (porte : Porte) : Rate := if porte.pme then 50000 else 15000

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 6 (vigor 2018-12-11). Training expenses: base rate 50 %, +10 p.p. for
workers with disabilities or disadvantaged, +10 p.p. medium / +20 p.p. micro and small companies, never above 70 %. -/
def taxaFormacao (deficienteOuDesfavorecido : Bool) (porte : Porte) : Rate :=
  min 70000 (50000 + (if deficienteOuDesfavorecido then 10000 else 0) + majTipoEmpresa porte)

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 10 (vigor 2018-12-11). Vale I&D: maximum rate 75 %. -/
def taxaValeID : Rate := 75000

/-- Weighted average of the company rates (weights: each company's eligible expenses). -/
def mediaPonderada (xs : List (Rate × Cents)) : Rate :=
  let tot := (xs.map (·.2)).sum
  if tot = 0 then 0 else (xs.map (fun p => p.1 * p.2)).sum / tot

/-- Source: Portaria 57-A/2015 [anexo] art. 71 n.º 3, n.º 4 (vigor 2018-12-11). Co-promotion: the rate of the non-business I&I
entities is the weighted average of the companies' rates, or 75 % if the cooperation implies no indirect state aid
(n.º 4), one of the IPR conditions a), b), c) holds and 75 % is higher than that average. -/
def taxaSIeI (companhias : List (Rate × Cents)) (semAuxilioIndireto condA condB condC n4 : Bool) : Rate :=
  let m := mediaPonderada companhias
  if semAuxilioIndireto && (condA || condB || condC) && n4 then max m 75000 else m

/-- Maximum rate for industrial research is 85 % before the n.º 9 cap. -/
theorem taxa_investigacao_industrial_85 (p : Porte) (a b c : Bool) :
    taxaMaxima71 true p a b c ≤ 85000 ∧ taxaMaxima71 true .micro true false false = 85000 := by
  refine ⟨?_, by decide⟩
  cases p <;> cases a <;> cases b <;> cases c <;> decide

/-- The 80 % cap of n.º 9 binds exactly for micro/small companies with a cooperation or dissemination majoration. -/
theorem n9_limita_sse (p : Porte) (a b c : Bool) :
    80000 < taxaMaxima71 true p a b c ↔ ((p = .micro ∨ p = .pequena) ∧ (a || b || c) = true) := by
  cases p <;> cases a <;> cases b <;> cases c <;> decide

/-- The 60 % cap for experimental development never binds. -/
theorem n9_desenvolvimento_nunca_limita (p : Porte) (a b c : Bool) :
    taxaMaxima71 false p a b c ≤ 60000 := by
  cases p <;> cases a <;> cases b <;> cases c <;> decide

/-- The effective rate is never above 80 %. -/
theorem taxa_efetiva_max_80 (i : Bool) (p : Porte) (a b c : Bool) : taxaEfetiva71 i p a b c ≤ 80000 := by
  cases i <;> cases p <;> cases a <;> cases b <;> cases c <;> decide

/-- Training: the 70 % cap binds only for disadvantaged workers in micro/small companies (raw 80 %). -/
theorem formacao_teto_70_sse (d : Bool) (p : Porte) :
    70000 < 50000 + (if d then 10000 else 0) + majTipoEmpresa p ↔ (d = true ∧ (p = .micro ∨ p = .pequena)) := by
  cases d <;> cases p <;> decide

theorem formacao_nunca_70 (d : Bool) (p : Porte) : taxaFormacao d p ≤ 70000 := by
  cases d <;> cases p <;> decide

/-- With the n.º 3/n.º 4 conditions the SI&I rate is at least the average and exactly the maximum of the average
and 75 %. -/
theorem taxaSIeI_com_condicoes (xs : List (Rate × Cents)) :
    taxaSIeI xs true true false false true = max (mediaPonderada xs) 75000 := by
  simp [taxaSIeI]

theorem taxaSIeI_sem_condicoes (xs : List (Rate × Cents)) (a b c : Bool) :
    taxaSIeI xs false a b c true = mediaPonderada xs := by
  simp [taxaSIeI]

/-- Núcleos: PME 50 %, non-PME 15 %; the non-PME rate is lower than the training maximum of the same company. -/
theorem nucleo_menor_que_formacao (p : Porte) : p = .grande → taxaNucleo p < taxaFormacao false p := by
  intro h; subst h; decide

/-! ## Art. 72 -/

/-- Expense items of art. 72. `n1_*` items are in n.º 1 a), `n2_*` in n.º 2 a), `n3_*` in n.º 3; indirect costs are in
n.º 1 b) and n.º 2 b). -/
inductive Cat72
  | n1_i | n1_ii | n1_iii | n1_iv | n1_v | n1_vi | n1_vii | n1_viii | n1_ix | n1_x | n1_xi | n1_indiretos
  | n2_i | n2_ii_1 | n2_ii_2 | n2_iii | n2_iv | n2_v | n2_vi | n2_vii | n2_viii | n2_ix | n2_indiretos
  | n3_a | n3_b | n3_c | n3_d
  | n10 | n11_a | n11_b | n12
  deriving DecidableEq, Repr

/-- Which project types may claim an item: n.º 1 for I&D empresas, demonstrators and mobilising programmes; n.º 2 for
núcleos; n.º 3 for demonstrators only; n.º 10 industrial property; n.º 11 internationalisation I&D; n.º 12 vale I&D. -/
def catPermitida (p : Projeto66) : Cat72 → Bool
  | .n1_i | .n1_ii | .n1_iii | .n1_iv | .n1_v | .n1_vi | .n1_vii | .n1_viii | .n1_ix | .n1_x | .n1_xi | .n1_indiretos =>
      p == .idEmpresas || p == .demonstrador || p == .mobilizador
  | .n2_i | .n2_ii_1 | .n2_ii_2 | .n2_iii | .n2_iv | .n2_v | .n2_vi | .n2_vii | .n2_viii | .n2_ix | .n2_indiretos =>
      p == .nucleo
  | .n3_a | .n3_b | .n3_c | .n3_d => p == .demonstrador
  | .n10 => p == .propriedadeIndustrial
  | .n11_a | .n11_b => p == .internacionalizacaoID
  | .n12 => p == .valeID

/-- Items that are eligible only "na medida em que for utilizado no projeto, e durante a sua execução". -/
def Cat72.usoNoProjeto : Cat72 → Bool
  | .n1_v | .n1_vi | .n2_iv | .n2_v | .n2_vi | .n3_a => true
  | _ => false

/-- Items bound by n.º 5: patents (n.º 1 a) ii) and services (n.º 1 a) iv). -/
def Cat72.n5 : Cat72 → Bool
  | .n1_ii | .n1_iv => true
  | _ => false

/-- An expense claimed under art. 72. -/
structure Despesa72 where
  proj : Projeto66
  cat : Cat72
  usadoNoProjetoEDuranteExecucao : Bool
  condicoesMercado : Bool
  terceiroNaoRelacionado : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 1, n.º 2, n.º 3, n.º 5, n.º 10, n.º 11, n.º 12 (vigor 2018-07-20). An expense is eligible if
its item is open to the project type, equipment/software/adaptation items are used in the project during its
execution, and patents and purchased services (n.º 1 a) ii, iv) are bought on market conditions from third parties not
related to the buyer. -/
def elegivel72 (d : Despesa72) : Bool :=
  catPermitida d.proj d.cat
  && (!d.cat.usoNoProjeto || d.usadoNoProjetoEDuranteExecucao)
  && (!d.cat.n5 || (d.condicoesMercado && d.terceiroNaoRelacionado))

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 1 a) xi (vigor 2018-07-20). TOC/ROC costs for validating payment requests:
up to 5 000 euros per project. -/
def elegivelTocRoc72 (totalPedido : Cents) : Cents := min totalPedido 500000

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 2 a) i (vigor 2018-07-20). Núcleos: in individual projects only up to three
new technical staff of level VI (degree) or higher, dedicated exclusively, for up to 24 months are eligible under
this item. -/
def nucleoContratacaoOk (m : Modalidade) (nNovos nivel meses : Nat) (exclusivo : Bool) : Bool :=
  m != .individual || (decide (nNovos ≤ 3) && decide (6 ≤ nivel) && decide (meses ≤ 24) && exclusivo)

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 2 a) ii (2) (vigor 2018-07-20). Núcleos training: other costs at a flat
rate of up to 40 % of the direct trainer costs. -/
def outrosCustosFormacaoOk (outros diretosFormadores : Cents) : Bool := leqPct outros diretosFormadores 40000

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 3 c) (vigor 2018-07-20). Demonstrators: costs of real application in the
user sector up to 15 % of the project's eligible expenses. -/
def aplicacaoRealOk (despesa despesasElegiveisProjeto : Cents) : Bool := leqPct despesa despesasElegiveisProjeto 15000

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 4 (vigor 2018-07-20). Instruments, equipment and software that may be
used productively or commercially after the project: only the depreciation for the period of use in the project is
eligible; otherwise the full value. -/
def valorElegivelEquipamento (valor amortizacaoNoPeriodo : Cents) (usoPosProjeto : Bool) : Cents :=
  if usoPosProjeto then amortizacaoNoPeriodo else valor

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 6 (vigor 2018-07-20). Real costs justified by paid invoices or equivalent
documents, unless simplified costs are provided for. -/
def justificacao72Ok (documentoPagoOuEquivalente simplificadosPrevistos : Bool) : Bool :=
  documentoPagoOuEquivalente || simplificadosPrevistos

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 7 (vigor 2018-07-20). Indirect costs, when allowed, are a flat 25 % of the direct
eligible costs, excluding subcontracting and resources made available by third parties (units of 10^-5 cent). -/
def custosIndiretosScaled (diretos subcontratacao recursosTerceiros : Cents) : Int :=
  scaled (diretos - subcontratacao - recursosTerceiros) 25000

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 8 a) (vigor 2018-07-20). Simplified personnel cost: hourly rate = latest
documented gross annual cost divided by 1 720 hours (floored cents; no rounding is stated). -/
def taxaHoraria (custoAnualBruto : Cents) : Cents := custoAnualBruto / 1720

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 9 (vigor 2018-07-20). The hours of technical staff approved in the decision are the
maximum eligible threshold and cannot be changed during execution: the eligible hours are the hours worked up to
the approved number. -/
def horasElegiveis (aprovadas realizadas : Nat) : Nat := min aprovadas realizadas

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 8 a), n.º 9 (vigor 2018-07-20). Personnel cost under the hourly-rate method:
eligible hours times the hourly rate. -/
def custoPessoalHoras (aprovadas realizadas : Nat) (custoAnualBruto : Cents) : Cents :=
  (horasElegiveis aprovadas realizadas : Int) * taxaHoraria custoAnualBruto

/-- Source: Portaria 57-A/2015 [anexo] art. 72 n.º 12 (vigor 2018-07-20). Vale I&D services (R&D consultancy, technology
transfer) are eligible if cumulatively exclusively attributable to the establishment, bought on market conditions from
unrelated third parties, and bought from accredited entities. -/
def valeIDServicoElegivel (exclusivoEstabelecimento condicoesMercadoNaoRelacionado entidadeAcreditada : Bool) : Bool :=
  exclusivoEstabelecimento && condicoesMercadoNaoRelacionado && entidadeAcreditada

/-- The n.º 5 market-conditions requirement is only attached to the n.º 1 items: a purchase of services for a núcleo
(n.º 2 a) iii) from a related party passes `elegivel72` as far as this article goes. -/
theorem n5_nao_atinge_nucleos :
    elegivel72 ⟨.nucleo, .n2_iii, false, false, false⟩ = true
    ∧ elegivel72 ⟨.idEmpresas, .n1_iv, false, false, false⟩ = false := by decide

/-- A demonstrator may claim the items of n.º 1 and n.º 3, a núcleo only those of n.º 2. -/
theorem itens_por_projeto :
    catPermitida .demonstrador .n3_c = true ∧ catPermitida .idEmpresas .n3_c = false
    ∧ catPermitida .nucleo .n1_i = false ∧ catPermitida .nucleo .n2_i = true := by decide

/-- Equipment re-used commercially after the project is eligible only up to the depreciation. -/
theorem amortizacao_nao_excede (v a : Cents) (h : a ≤ v) (u : Bool) : valorElegivelEquipamento v a u ≤ v := by
  cases u <;> simp [valorElegivelEquipamento, h]

theorem horas_nao_excedem_aprovadas (a r : Nat) : horasElegiveis a r ≤ a := Nat.min_le_left a r

/-! ## Art. 75 -/

/-- Facts for the additional beneficiary obligations of Section III. -/
structure Obrigacoes75 where
  registoTempo : Bool
  perfisAprovadosMantidos : Bool
  perfisAplicavel : Bool
  amplaDivulgacaoPrevista : Bool
  divulgacaoPlataformaAberta : Bool
  /-- working days of notice before each public dissemination action of the project's results; empty if none -/
  avisosAntecedencia : List Nat
  acessoLivrePublicacoes : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 75 a), b), c), d), e) (vigor 1900-01-01). Beyond art. 12, beneficiaries must keep
an auditable time-recording system for personnel costs, keep the approved technical profiles when applicable, allow
open-platform dissemination when wide dissemination is planned, notify public dissemination actions at least 10
working days in advance, and ensure free access to the peer-reviewed publications. -/
def cumpre75 (o : Obrigacoes75) : Bool :=
  o.registoTempo
  && (!o.perfisAplicavel || o.perfisAprovadosMantidos)
  && (!o.amplaDivulgacaoPrevista || o.divulgacaoPlataformaAberta)
  && o.avisosAntecedencia.all (fun d => decide (10 ≤ d))
  && o.acessoLivrePublicacoes

/-- A notice of nine working days breaches the obligation, ten does not. -/
theorem aviso_10_dias_uteis :
    cumpre75 ⟨true, true, false, false, false, [9], true⟩ = false
    ∧ cumpre75 ⟨true, true, false, false, false, [10], true⟩ = true := by decide

/-! ## Art. 84 -/

/-- Facts of an ESF-type operation. -/
structure Operacao84 where
  caracterizacaoOrcamento : Bool
  sustentabilidade : Bool
  cumpreNormasTecnicas : Bool
  copromocao : Bool
  nBeneficiarios : Nat
  temLider : Bool
  acordoEscrito : Bool
  fse : Bool
  duracaoMeses : Nat
  prorrogadaJustificadaAceite : Bool
  prazoDoAviso : Option Nat

/-- Source: Portaria 57-A/2015 [anexo] art. 84 n.º 3 (vigor 2017-11-24). ESF operations last at most 36 months (or the term set
by the aviso), extendable in justified cases accepted by the management authority. -/
def duracaoFSEOk (o : Operacao84) : Bool :=
  decide (o.duracaoMeses ≤ o.prazoDoAviso.getD 36) || o.prorrogadaJustificadaAceite

/-- Source: Portaria 57-A/2015 [anexo] art. 84 n.º 1, n.º 2, n.º 3 (vigor 2017-11-24). Operations need a detailed technical
characterisation and budget with indicators, a sustainability plan, compliance with the technical norms; co-promotion
needs at least two beneficiaries, a named leader and a written agreement; ESF operations respect the duration of n.º 3. -/
def operacaoElegivel84 (o : Operacao84) : Bool :=
  o.caracterizacaoOrcamento && o.sustentabilidade && o.cumpreNormasTecnicas
  && (!o.copromocao || (decide (2 ≤ o.nBeneficiarios) && o.temLider && o.acordoEscrito))
  && (!o.fse || duracaoFSEOk o)

/-- A single-beneficiary operation cannot be co-promoted. -/
theorem copromocao_exige_dois (o : Operacao84) (h : o.copromocao = true) (h1 : o.nBeneficiarios ≤ 1) :
    operacaoElegivel84 o = false := by
  have : ¬ (2 ≤ o.nBeneficiarios) := by omega
  simp [operacaoElegivel84, h, this]

/-! ## Art. 88 -/

/-- Operational programmes. `outro` stands for any programme not named in n.º 1. -/
inductive Programa | poci | norte | centro | alentejo | algarve | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Maximum financing rate on eligible expenses: 85 %
for POCI and the regional programmes of Norte, Centro and Alentejo; 80 % for the regional programme of Algarve.
No maximum is fixed for other programmes. -/
def taxaMaxima88 : Programa → Option Rate
  | .poci | .norte | .centro | .alentejo => some 85000
  | .algarve => some 80000
  | .outro => none

/-- Source: Portaria 57-A/2015 [anexo] art. 88 n.º 2 (vigor 1900-01-01). The effective rate of each operation is set by the
management authority in the avisos or invitations; it must respect the n.º 1 maximum of the programme. -/
def taxaEfetivaValida (p : Programa) (efetiva : Rate) : Bool :=
  match taxaMaxima88 p with
  | some m => decide (efetiva ≤ m)
  | none => true

/-- Algarve is 5 p.p. below the other named programmes. -/
theorem algarve_menor : taxaMaxima88 .algarve = some 80000 ∧ taxaMaxima88 .norte = some 85000 := by decide

/-- A rate valid for Algarve is valid for every named programme. -/
theorem valida_algarve_valida_todas (r : Rate) (h : taxaEfetivaValida .algarve r = true) (p : Programa)
    (hp : p ≠ .outro) : taxaEfetivaValida p r = true := by
  cases p
  case outro => exact absurd rfl hp
  all_goals (simp [taxaEfetivaValida, taxaMaxima88] at h ⊢; exact Int.le_trans h (by decide))

end Law.Acts.Portaria_57_A_2015.P003
