import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 35/2018 — transitional rules, structured deposits (annex I), PRIIPs (annex II) and central securities
# depositaries (annex III) — batch 001

Contexts: `decreto` (the act itself), `anexo` (annex I), `anexo2` (annex II), `anexo3` (annex III).

## Formalized
* decreto: 26 (evaluation after two years), 27 (C6 energy derivatives until 3 July 2021; existing managers).
* anexo: 17 (investment research paid by third parties), 18 (knowledge of staff), 20 (alternative dispute resolution),
  21 (contraordenações).
* anexo2: 4 (advertising), 5 (prior notification of the key information document), 10 (coimas), 11 (accessory
  sanctions), 13 (publication of decisions).
* anexo3: 3 (share capital), 6 (holdings left out of the count), 7 (communication of holdings), 10 (disclosure of
  holdings), 13 (communication of board members), 16 (code of conduct).

## Modelling choices
* Periods in days and working days use day numbers (`Date.toDays`) and an arbitrary calendar `C : Law.Prazos.Cal`;
  periods in months and years use `Date` and `Law.Prazos.addMonths` (CC 279 c)).
* Counting: neither the decreto nor annexes I to III have a rule. The art. 12-A of the [anexo5],
  «Salvo norma especial em contrário, os prazos estabelecidos no presente diploma são contínuos», is
  of the Regime Geral (DL 298/92), which that annex republishes, and does not reach the texts of
  this module.
* Periods to communicate something to an authority are read by CC 279 (`ccEnd`), which applies to
  periods fixed by law through CC 296: the day of the event is excluded, "15 dias" are two weeks, an
  end on a Sunday or holiday moves on. The alternative, for annex I 20.º and annex III 7.º, 13.º n.º
  1 and 16.º, is the CPA (DL 4/2015 [anexo] art. 87): 15 working days, with an end that also moves
  from a Saturday.
* The periods in months and years are not periods for an act before a service, so their end does not
  move: the two years of decreto 26, the 36 months of annex I 17.º n.º 14 c), the four years and the
  yearly evaluation of 18.º, the limits of the bans and of the publication (annex II 11.º and 13.º)
  and the 12 months of annex III 6.º n.º 2 a).
* Judgments left to the authorities or courts ("adequada supervisão", "manifestamente desproporcionados") are `Bool`
  inputs. The alçada of the first-instance courts is a parameter.
* Amounts in cents; `Rate` in milli-percent. Percentages of money are kept exact, in units of 10⁻⁵ cent.

## Readings
* Anexo art. 17: the exemption needs n.º 1 a), or n.º 1 b) with its four conditions as detailed by n.ºs 4, 10, 11 and
  12, or n.º 14. The duties of n.ºs 2, 3, 5 to 9 and 13 bind whoever uses a research account, but the text does not make
  the exemption depend on them, so they are kept apart (`deveresConta17`).
* Anexo art. 17 n.º 15: the three alíneas are listed without "e" or "ou". `eEstudo15` reads them as alternatives;
  `eEstudo15Cumulativo` asks for c) together with a) or b).
* Anexo art. 17 n.º 14 c): the years that count are those whose year-end falls in the 36 months before the recommendation.
* Anexo art. 18 n.º 3 does not say when the four years start. They are counted from the day the employee starts to give
  information without the required knowledge.
* Anexo2 art. 4 does not say whether the advertisement may run before the period to oppose has ended, so nothing is
  stated about it.
* Anexo2 art. 5 n.º 1: "dois dias úteis de antecedência" is counted back from the intended date: at least two working days
  from the day of notification (included) to the intended date (excluded). The text gives the regulation a maximum of five
  days and no minimum, so a regulation can ask for less than two.
* Anexo2 art. 5 n.º 4 fixes a moment of its own for the CMVM products it lists, in place of the number of days.
* Anexo3 art. 7 n.º 1 does not name the starting event of the 15 days; they are counted from the act.
  What is communicated is the act «mediante os quais seja concretizada a aquisição», so a notice of
  a mere intention, given before it, does not meet the duty.
* Anexo3 art. 13 n.º 3: the 30 days of the CMVM can be counted by CC 279 or, as a period of an administrative authority,
  in working days by CPA 87. Both are given (`Contagem`).

## Findings
* `alinea_d_remete_para_permissao`: depends on the reading. Anexo art. 21 n.º 2 d) punishes the
  breach of the «deveres que decorrem da nomeação de agentes vinculados constantes do n.º 2 do
  artigo 13.º», but that paragraph only says that some entities «podem nomear agentes vinculados».
  - «constantes do n.º 2» qualifies the duties: n.º 2 has none, so d) points to nothing (at most it
    implies that other entities may not appoint), and no alínea lists the prohibition of n.º 4
    (agents may not market structured deposits nor hold client funds). N.º 3 is already in alínea
    a); n.º 5 refers to the articles of the regime, whose breach has its own alíneas, and n.º 6 to
    the CVM. The general clause of art. 210 m) of the RGICSF may still reach the breach of n.º 4,
    with a lower coima;
  - «constantes do n.º 2» qualifies the agents, those appointed under n.º 2: the duties that come
    from the appointment are then those of n.ºs 3 to 6. No defect.

## Observations
* Anexo3 art. 6 n.º 2 c) leaves out of the count the holdings of a market maker "que atinjam ou ultrapassem 5 %". Read
  literally (as encoded in `excluida6`), a smaller holding is counted whole, so going from just under 5 % to 5 % lowers
  the counted total (`criador_mercado_nao_monotono`). This is not claimed as a finding: art. 6 n.º 3 applies CVM 16-A
  to alínea c), and CVM 16-A n.º 1 d) speaks of holdings that "atinjam, ultrapassem ou se tornem inferiores" to the 5 %
  threshold, which supports leaving out the smaller holdings too. The theorem only shows what the literal wording does.
* `publicacao_cinco_anos_com_interdicao`: the bans of anexo2 art. 11 b) and c) last at most three years, so they never
  extend the five years of publication of art. 13 n.º 5. Only a sanction with another limit, or with none, can.
* `maximo_igual_acima_do_limiar`: once 3 % of turnover reaches 5 000 000 €, grave and very grave offences of a legal
  person under anexo2 art. 10 have the same maximum, as n.º 3 does not halve.

## Left out
The sanction rules of other acts that arts. 21 (anexo) and 11 (anexo2) refer to, except the coima frame of RGICSF 210;
the effect of attempt and negligence on the coima; the attribution of voting rights by CVM 20, 20-A and 21 (the share
attributed is an input); regulations that the authorities may issue. Triaged: anexo art. 22. Anexo3 art. 8 n.º 2 (voting rights blocked) is not part of this batch.
-/

namespace Law.Acts.Lei_35_2018.P001

open Law Law.Prazos

/-! ## The act itself -/

/-- Who must evaluate, by the kind of employer whose staff is concerned. -/
inductive Autoridade | cmvm | bancoPortugal
  deriving DecidableEq, Repr

/-- Employer of the staff whose knowledge and competences are evaluated. -/
inductive Empregador | intermediarioFinanceiro | instituicaoCredito
  deriving DecidableEq, Repr

/-- Entry into force of the act: first day of the month after its publication on 2018-07-20 (art. 31 n.º 1). -/
def entradaEmVigor : Date := ⟨2018, 8, 1⟩

/-- Source: Lei 35/2018 [decreto] art. 26 (vigor 1900-01-01). The CMVM evaluates the results of the act for staff of financial intermediaries, the Banco de Portugal for staff of credit institutions. -/
def avaliador26 : Empregador → Autoridade
  | .intermediarioFinanceiro => .cmvm
  | .instituicaoCredito => .bancoPortugal

/-- Source: Lei 35/2018 [decreto] art. 26 (vigor 1900-01-01). The evaluation is compulsory once two years have passed since the entry into force (the period of CC 279 b) and c) ends at the end of the corresponding day, so the duty runs from the day after); before that it is possible but not imposed. -/
def avaliacaoObrigatoria26 (hoje : Date) : Bool := decide (addMonths entradaEmVigor 24 < hoje)

/-- An energy derivative contract, as far as art. 27 n.º 4 looks at it. -/
structure Derivado where
  /-- option, future, swap or other derivative of art. 2 n.º 1 e) of the CVM -/
  alineaE : Bool
  carvaoOuPetroleo : Bool
  /-- traded on an organised trading facility -/
  emSistemaOrganizado : Bool
  liquidacaoFisica : Bool

/-- Source: Lei 35/2018 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Definition of C6 energy derivative contract. -/
def Derivado.eC6 (k : Derivado) : Bool :=
  k.alineaE && k.carvaoOuPetroleo && k.emSistemaOrganizado && k.liquidacaoFisica

/-- The non-financial counterparty that entered into the contract. -/
structure Contraparte where
  naoFinanceira : Bool
  /-- meets the conditions of art. 10 n.º 1 of Regulation (EU) 648/2012 -/
  cumpre10n1 : Bool
  /-- date of its authorisation as an investment firm, if any -/
  autorizadaEmpresaInvestimento : Option Date

/-- Source: Lei 35/2018 [decreto] art. 27 n.º 1 a) (vigor 1900-01-01). Counterparties that qualify: non-financial, and either within art. 10 n.º 1 of the Regulation or authorised as an investment firm from 3 January 2017 on. -/
def Contraparte.elegivel (p : Contraparte) : Bool :=
  p.naoFinanceira && (p.cumpre10n1 ||
    match p.autorizadaEmpresaInvestimento with
    | some d => decide ((⟨2017, 1, 3⟩ : Date) ≤ d)
    | none => false)

/-- Source: Lei 35/2018 [decreto] art. 27 n.ºs 1 and 3 (vigor 1900-01-01). The transitional exemption: C6 contract, qualifying counterparty, exemption granted by the CMVM, until 3 July 2021. -/
def isento27 (k : Derivado) (p : Contraparte) (concedidaCMVM : Bool) (hoje : Date) : Bool :=
  k.eC6 && p.elegivel && concedidaCMVM && decide (hoje ≤ (⟨2021, 7, 3⟩ : Date))

/-- Requirements of Regulation (EU) 648/2012. -/
inductive RequisitoEMIR
  /-- clearing obligation, art. 4 -/
  | compensacao
  /-- risk-mitigation techniques, art. 11 n.º 3 -/
  | mitigacao11n3
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [decreto] art. 27 n.ºs 1 a) and 2 (vigor 1900-01-01). Requirements set aside for an exempt contract: clearing and the mitigation techniques of art. 11 n.º 3; every other requirement still applies. -/
def afastado27 (isento : Bool) : RequisitoEMIR → Bool
  | .compensacao | .mitigacao11n3 => isento
  | .outro => false

/-- Source: Lei 35/2018 [decreto] art. 27 n.º 1 b) (vigor 1900-01-01). Whether a contract counts as an OTC derivative for the clearing threshold of art. 10 of the Regulation: an exempt C6 contract does not. `otc`: it would be one by the definition of the Regulation. -/
def contaParaLimiar27 (isento otc : Bool) : Bool := otc && !isento

/-- Source: Lei 35/2018 [decreto] art. 27 n.º 3 (vigor 1900-01-01). The CMVM notifies ESMA of every C6 contract for which it granted the exemption, and ESMA publishes the list. -/
def listaESMA27 {α : Type} (contratos : List α) (isencaoConcedida : α → Bool) : List α :=
  contratos.filter isencaoConcedida

/-- Source: Lei 35/2018 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Managers of multilateral trading facilities registered with the CMVM before the entry into force are taken as authorised; the others need an authorisation. -/
def gestoraAutorizada27 (registadaEm : Option Date) (autorizacao : Bool) : Bool :=
  autorizacao || match registadaEm with
    | some d => decide (d < entradaEmVigor)
    | none => false

/-! ## Annex I — structured deposits -/

/-- The separate payment account for research, art. 17 n.º 1 b), with the details of n.ºs 4, 10, 11 and 12. -/
structure ContaEstudos where
  /-- controlled by the institution or adviser -/
  controladaPelaEntidade : Bool
  /-- i): funded by a specific research fee charged to the client -/
  comissaoEspecifica : Bool
  /-- n.º 4 a): the fee is based only on a research budget set to establish the need for third-party research -/
  comissaoSoDoOrcamento : Bool
  /-- n.º 4 b): the fee is linked to the volume or value of the deposits marketed or services provided -/
  comissaoLigadaAoVolume : Bool
  /-- ii): the budget is set and regularly assessed as an internal administrative measure -/
  orcamentoDefinidoEAvaliado : Bool
  /-- n.º 10 a): managed only by the entity -/
  orcamentoGeridoSoPelaEntidade : Bool
  /-- n.º 10 a): based on a reasonable assessment of the need for third-party research -/
  orcamentoAvaliacaoRazoavel : Bool
  /-- n.º 10 b): subject to adequate controls and to supervision by the management, in the clients' best interest -/
  controlosESupervisao : Bool
  /-- n.º 10 c): complete audit trail of payments and of how they were set by the quality criteria -/
  registoAuditoria : Bool
  /-- iii): the entity is responsible for the account -/
  entidadeResponsavel : Bool
  /-- n.º 11: management of the account delegated to a third party -/
  gestaoDelegada : Bool
  /-- n.º 11: the delegation makes the purchase and payments easier, without undue delay, by the entity's instructions -/
  delegacaoRegular : Bool
  /-- iv): regular assessment of the quality of the research by robust criteria and of its contribution to decisions -/
  qualidadeAvaliada : Bool
  /-- n.º 12 a): all the elements set out in writing and given to clients -/
  elementosEscritosEntregues : Bool
  /-- n.º 12 b): explains how the research may benefit the client -/
  explicaBeneficio : Bool

/-- Source: Lei 35/2018 [anexo] art. 17 n.ºs 1 b), 4, 10, 11 and 12 (vigor 2022-02-28). The four conditions of the research account: i) fee, ii) budget, iii) responsibility (with or without delegation), iv) quality. -/
def ContaEstudos.valida (k : ContaEstudos) : Bool :=
  k.controladaPelaEntidade &&
  (k.comissaoEspecifica && k.comissaoSoDoOrcamento && !k.comissaoLigadaAoVolume) &&
  (k.orcamentoDefinidoEAvaliado && k.orcamentoGeridoSoPelaEntidade && k.orcamentoAvaliacaoRazoavel &&
    k.controlosESupervisao && k.registoAuditoria) &&
  (k.entidadeResponsavel && (!k.gestaoDelegada || k.delegacaoRegular)) &&
  (k.qualidadeAvaliada && k.elementosEscritosEntregues && k.explicaBeneficio)

/-- What the research was received in return for. -/
inductive Contrapartida
  /-- direct payment from the entity's own resources -/
  | recursosProprios
  | contaSegregada (k : ContaEstudos)
  | outra

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 1 (vigor 2022-02-28). Research by third parties is not a prohibited benefit if paid directly from own resources, or from a research account that meets the conditions. -/
def viaPagamento17 : Contrapartida → Bool
  | .recursosProprios => true
  | .contaSegregada k => k.valida
  | .outra => false

/-- One financial year of the issuer. -/
structure Exercicio where
  fim : Date
  cotado : Bool
  /-- market capitalisation at the year-end price -/
  capitalizacao : Cents
  capitaisProprios : Cents

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 14 c) (vigor 2022-02-28). Figure used for a year: year-end market capitalisation if the issuer was listed, own funds if not. -/
def Exercicio.valor (e : Exercicio) : Cents := if e.cotado then e.capitalizacao else e.capitaisProprios

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 14 c) (vigor 2022-02-28). The year-end falls in the 36 months before the recommendation. -/
def Exercicio.releva (e : Exercicio) (recomendacao : Date) : Bool :=
  decide (e.fim < recomendacao) && decide (recomendacao ≤ addMonths e.fim 36)

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 14 c) (vigor 2022-02-28). The issuer did not exceed 1 000 million euros in any relevant year. `anos` must hold every financial year of the issuer. -/
def pequenaCapitalizacao17 (anos : List Exercicio) (recomendacao : Date) : Bool :=
  anos.all fun e => !e.releva recomendacao || decide (e.valor ≤ 100000000000)

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 14 (vigor 2022-02-28). Second way out of the prohibition: prior agreement that identifies the part of joint payments due to research, clients told of the joint payments, and only issuers of small capitalisation. -/
def viaPequenosEmitentes17 (acordoPrevioIdentificaParte clientesInformados : Bool) (anos : List Exercicio)
    (recomendacao : Date) : Bool :=
  acordoPrevioIdentificaParte && clientesInformados && pequenaCapitalizacao17 anos recomendacao

/-- Source: Lei 35/2018 [anexo] art. 17 n.ºs 1 and 14 (vigor 2022-02-28). Research by a third party escapes the prohibition of benefits of arts. 11 and 16 by either way. `estudo`: it is research in the sense of n.º 15. -/
def naoProibido17 (estudo : Bool) (c : Contrapartida) (acordoPrevio clientesInformados : Bool)
    (anos : List Exercicio) (recomendacao : Date) : Bool :=
  estudo && (viaPagamento17 c || viaPequenosEmitentes17 acordoPrevio clientesInformados anos recomendacao)

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 15 (vigor 2022-02-28). Research, with the alíneas as alternatives: a) about deposits, depositaries, advice or its providers; b) closely related to a sector or market so as to inform views on them; c) gives reasoned recommendations or original analysis that can add value to the clients' decisions. -/
def eEstudo15 (a b c : Bool) : Bool := a || b || c

/-- Source: Lei 35/2018 [anexo] art. 17 n.º 15 (vigor 2022-02-28). The stricter reading: the subject of a) or b) and the content of c). -/
def eEstudo15Cumulativo (a b c : Bool) : Bool := (a || b) && c

/-- What an entity that uses a research account does in a period. -/
structure UsoConta where
  orcamento : Cents
  /-- total research fees received -/
  comissoes : Cents
  /-- left in the account at the end of the period -/
  excedente : Cents
  /-- n.º 2 a): before the deposit or the advice, tells clients the budget and the estimated fee of each -/
  informacaoPrevia : Bool
  /-- n.º 2 b): yearly information on the total cost borne by each client -/
  informacaoAnual : Bool
  /-- n.º 5: research fee charged together with another fee -/
  comissaoConjunta : Bool
  comissaoIdentificadaEmSeparado : Bool
  /-- n.º 7: budgeted fee and frequency of charging agreed in the contract -/
  acordadaNoContrato : Bool
  /-- n.º 8 -/
  orcamentoAumentado : Bool
  clientesInformadosAntesDoAumento : Bool
  /-- n.º 9: process to refund the clients -/
  processoReembolso : Bool
  /-- n.º 9: process to offset against the budget and fee of the next period -/
  processoCompensacao : Bool
  /-- n.º 13: budget or account used for internal research -/
  financiaEstudosInternos : Bool
  /-- n.º 3: a client or the Banco de Portugal asked for the statement -/
  mapaPedido : Bool
  /-- n.º 3 a) to d): providers paid, totals received, benefits received, spending compared with the budget -/
  mapaApresentado : Bool

/-- Source: Lei 35/2018 [anexo] art. 17 n.ºs 2, 3, 5, 6, 7, 8, 9 and 13 (vigor 2022-02-28). Duties of an entity that uses a research account: information, statement on request, separate fee, fees within the budget, agreement with the client, notice of increases, return of surpluses, no internal research. -/
def deveresConta17 (k : ContaEstudos) (u : UsoConta) : Bool :=
  u.informacaoPrevia && u.informacaoAnual &&
  (!u.mapaPedido || u.mapaApresentado) &&
  (!u.comissaoConjunta || (u.comissaoIdentificadaEmSeparado && k.valida)) &&
  decide (u.comissoes ≤ u.orcamento) &&
  u.acordadaNoContrato &&
  (!u.orcamentoAumentado || u.clientesInformadosAntesDoAumento) &&
  (decide (u.excedente ≤ 0) || u.processoReembolso || u.processoCompensacao) &&
  !u.financiaEstudosInternos

/-- For an issuer whose years end on 31 December, the years that count are exactly the three calendar years before the
year of the recommendation, whatever its day. -/
theorem tres_anos_civis (e : Exercicio) (y : Nat) (r : Date) (hr : r.valid = true) (he : e.fim = ⟨y, 12, 31⟩) :
    e.releva r = true ↔ y + 1 ≤ r.y ∧ r.y ≤ y + 3 := by
  obtain ⟨ry, rm, rd⟩ := r
  have hd : rd ≤ 31 := by
    have h1 : Date.daysInMonth ry rm ≤ 31 := by unfold Date.daysInMonth; split <;> (try split) <;> omega
    simp [Date.valid] at hr; omega
  have hb : 1 ≤ rm ∧ rm ≤ 12 ∧ 1 ≤ rd := by simp [Date.valid] at hr; omega
  have ha : addMonths ⟨y, 12, 31⟩ 36 = ⟨y + 3, 12, 31⟩ := by
    simp [addMonths, Date.daysInMonth]
  simp only [Exercicio.releva, he, ha, Bool.and_eq_true, decide_eq_true_eq]
  show (y * 10000 + 12 * 100 + 31 < ry * 10000 + rm * 100 + rd ∧
    ry * 10000 + rm * 100 + rd ≤ (y + 3) * 10000 + 12 * 100 + 31) ↔ _
  omega

/-- The stricter reading of n.º 15 accepts nothing that the other refuses; they differ when only the content of c), or
only the subject of a) or b), is present. -/
theorem leituras_estudo_diferem (a b c : Bool) :
    eEstudo15 a b c ≠ eEstudo15Cumulativo a b c ↔ (c = true ↔ (a || b) = false) := by
  cases a <;> cases b <;> cases c <;> decide

/-- Source: Lei 35/2018 [anexo] art. 18 n.ºs 1, 3 and 4 (vigor 1900-01-01). Whether a person may give information on structured deposits (credit institutions) or take part in advice on them (advisers, n.º 4): with the required knowledge, or for at most four years from `inicio` under adequate supervision by a colleague who has it. -/
def podePrestar18 (cumpreRequisitos : Bool) (inicio hoje : Date) (supervisaoAdequada supervisorCumpre : Bool) :
    Bool :=
  cumpreRequisitos ||
    (decide (hoje ≤ addMonths inicio 48) && supervisaoAdequada && supervisorCumpre)

/-- What the employer does about its staff, art. 18 n.º 2. -/
structure GestaoPessoal where
  responsabilidadesDefinidas : Bool
  experienciaAdequada : Bool
  /-- documents asked for by the Banco de Portugal -/
  documentosPedidos : Bool
  documentosApresentados : Bool
  ultimaAvaliacao : Date
  /-- needs identified in the assessment were met with the necessary measures -/
  medidasAdotadas : Bool
  /-- check of the assessment criteria, included in the compliance reports -/
  criteriosNoRelatorioCumprimento : Bool

/-- Source: Lei 35/2018 [anexo] art. 18 n.ºs 2 and 4 (vigor 1900-01-01). Duties of credit institutions, and of advisers for their own staff: responsibilities, experience, documents on request, an assessment at least once a year with measures, and the check in the compliance reports. -/
def deveres18 (g : GestaoPessoal) (hoje : Date) : Bool :=
  g.responsabilidadesDefinidas && g.experienciaAdequada &&
  (!g.documentosPedidos || g.documentosApresentados) &&
  decide (hoje ≤ addMonths g.ultimaAvaliacao 12) && g.medidasAdotadas &&
  g.criteriosNoRelatorioCumprimento

/-- A dispute resolution entity. -/
structure EntidadeRAL where
  id : Nat
  /-- allows alternative dispute resolution under Lei 144/2015 -/
  lei144 : Bool
  /-- signatory of the protocol of the FIN-NET network -/
  finNet : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Disputes for which access to alternative means must be offered: with a consumer, on rights and duties about structured deposits, and of a value up to the alçada of the first-instance courts. Access to the courts is not affected. -/
def litigioAbrangido20 (consumidor sobreDepositosEstruturados : Bool) (valor alcada1a : Cents) : Bool :=
  consumidor && sobreDepositosEstruturados && decide (valor ≤ alcada1a)

/-- Source: Lei 35/2018 [anexo] art. 20 n.ºs 2 and 3 (vigor 1900-01-01). The offer is made by joining at least two different entities of Lei 144/2015; cross-border disputes must be sent to a FIN-NET signatory, which may be one of them. -/
def ofertaCumprida20 (adesoes : List EntidadeRAL) (transfronteiros : Option EntidadeRAL) : Bool :=
  decide (2 ≤ (adesoes.filter (·.lei144)).eraseDups.length) &&
  match transfronteiros with
  | some e => e.finNet
  | none => false

/-- Source: Lei 35/2018 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Last day to tell the Banco de Portugal which entity was joined: 15 days after joining. -/
def prazoComunicarAdesao20 (C : Cal) (adesao : Nat) : Nat := ccEnd C adesao 15

/-- Kind of person fined. -/
inductive Pessoa | singular | coletiva
  deriving DecidableEq, Repr

/-- Class of the offences of anexo art. 21. -/
inductive Classe21
  /-- punished by the frame of RGICSF 210 m) (n.º 1) -/
  | grave210m
  /-- n.º 2 -/
  | especialmenteGrave
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo] art. 21 n.ºs 1 and 2 (vigor 1900-01-01). Class of the breach of paragraph `par` of article `art` of annex I, as listed; `none`: not listed. Art. 2-A is not listed either. -/
def infracao21 (art par : Nat) : Option Classe21 :=
  if art = 20 ∧ (par = 1 ∨ par = 2 ∨ par = 3) then some .grave210m
  else if art ∈ [3, 4, 6, 9, 10, 11, 12] ∨ (art = 13 ∧ par = 3)  -- a)
    ∨ art = 5                                                    -- b)
    ∨ art = 7                                                    -- c)
    ∨ (art = 13 ∧ par = 2)                                       -- d)
    ∨ art = 14 ∨ art = 15                                        -- e)
    ∨ art = 16 ∨ art = 17                                        -- f)
    ∨ art = 18                                                   -- g)
  then some .especialmenteGrave
  else none

/-- Source: Lei 35/2018 [anexo] art. 21 n.ºs 1 and 2 (vigor 1900-01-01). Minimum and maximum of the coima: 4 000 € to 5 000 000 € or 10 000 € to 5 000 000 € for n.º 2. The frame of n.º 1 is that of RGICSF (DL 298/1992) 210, text in force since 2022-12-10: 1 000 € to 500 000 € or 3 000 € to 1 500 000 €. -/
def moldura21 : Classe21 → Pessoa → Cents × Cents
  | .grave210m, .singular => (100000, 50000000)
  | .grave210m, .coletiva => (300000, 150000000)
  | .especialmenteGrave, .singular => (400000, 500000000)
  | .especialmenteGrave, .coletiva => (1000000, 500000000)

/-- Accessory sanctions open under art. 21. -/
inductive Acessoria21
  /-- those of RGICSF 212 -/
  | doRegimeGeral212
  /-- ban on marketing a structured deposit -/
  | proibicaoComercializacao
  deriving DecidableEq, Repr

/-- Forms in which the offence may be committed. -/
inductive Forma | dolosa | negligente | tentada
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo] art. 21 n.ºs 1 to 4 (vigor 1900-01-01). Consequences of a breach: the coima frame and the accessory sanctions that may be added; negligence and attempt are also punished (by title XI of the RGICSF), so the form does not remove liability. `none`: the breach is not listed. -/
def consequencia21 (art par : Nat) (p : Pessoa) (_f : Forma) : Option ((Cents × Cents) × List Acessoria21) :=
  (infracao21 art par).map fun c => (moldura21 c p, [.doRegimeGeral212, .proibicaoComercializacao])

/-- What each paragraph of anexo art. 13 (tied agents) does. -/
inductive Conteudo13
  /-- "podem nomear agentes vinculados" -/
  | permissaoDeNomear
  | deverDeQuemNomeia
  | deverDoAgente
  | informacaoEntreAutoridades
  deriving DecidableEq, Repr

/-- Content of anexo art. 13 (text in force since 2022-02-01), by paragraph. -/
def conteudo13 : Nat → Option Conteudo13
  | 1 | 2 => some .permissaoDeNomear
  | 3 => some .deverDeQuemNomeia
  | 4 | 5 | 6 => some .deverDoAgente
  | 7 => some .informacaoEntreAutoridades
  | _ => none

/-- Finding that depends on the reading. Art. 21 n.º 2 d) points to n.º 2 of art. 13, which is a
permission; no paragraph with duties of the agents is listed. The only paragraph of art. 13 that is
listed and contains duties is n.º 3, already in alínea a). No defect if «constantes do n.º 2»
qualifies the agents and not the duties. -/
theorem alinea_d_remete_para_permissao :
    conteudo13 2 = some .permissaoDeNomear ∧ infracao21 13 2 = some .especialmenteGrave ∧
    (∀ p, conteudo13 p = some .deverDoAgente → infracao21 13 p = none) ∧
    (∀ p, infracao21 13 p ≠ none → conteudo13 p ≠ some .permissaoDeNomear → p = 3) := by
  refine ⟨rfl, by decide, ?_, ?_⟩
  · intro p h
    unfold conteudo13 at h
    split at h <;> first | (exact absurd h (by decide)) | decide
  · intro p h hp
    by_cases h2 : p = 2
    · subst h2; exact absurd rfl hp
    · by_cases h3 : p = 3
      · exact h3
      · exact absurd (by simp [infracao21, h2, h3]) h

/-! ## Annex II — PRIIPs -/

/-- Source: Lei 35/2018 [anexo2] art. 4 n.º 1 (vigor 2026-07-14). Qualities that the information in advertising must have, all of them. -/
structure InformacaoPublicitaria where
  verdadeira : Bool
  atual : Bool
  clara : Bool
  objetiva : Bool
  licita : Bool
  adequada : Bool

/-- Source: Lei 35/2018 [anexo2] art. 4 n.º 1 (vigor 2026-07-14). The information meets the article; other legal requirements still apply. -/
def InformacaoPublicitaria.conforme (i : InformacaoPublicitaria) : Bool :=
  i.verdadeira && i.atual && i.clara && i.objetiva && i.licita && i.adequada

/-- Source: Lei 35/2018 [anexo2] art. 4 n.º 4 (vigor 2026-07-14). Elements that go with the prior communication: the message, the material of the media to be used, and the key information document. -/
structure ComunicacaoPublicidade where
  mensagem : Bool
  suportes : Bool
  documentoInformacaoFundamental : Bool

/-- Source: Lei 35/2018 [anexo2] art. 4 n.º 4 (vigor 2026-07-14). The communication has its three elements. -/
def ComunicacaoPublicidade.completa (c : ComunicacaoPublicidade) : Bool :=
  c.mensagem && c.suportes && c.documentoInformacaoFundamental

/-- Source: Lei 35/2018 [anexo2] art. 4 n.ºs 2 and 9 (vigor 2026-07-14). Advertising of PRIIPs needs prior communication to the supervisor, except for collective investment undertakings that are non-complex financial instruments. -/
def sujeitaComunicacao4 (oicNaoComplexo : Bool) : Bool := !oicNaoComplexo

/-- Source: Lei 35/2018 [anexo2] art. 4 n.ºs 2, 4 and 9 (vigor 2026-07-14). Last day on which the authority may oppose: 10 working days after it receives the communication with its elements. `none`: no period runs (exempt product, or elements missing). -/
def prazoOposicao4 (C : Cal) (oicNaoComplexo : Bool) (c : ComunicacaoPublicidade) (recepcao : Nat) : Option Nat :=
  if sujeitaComunicacao4 oicNaoComplexo && c.completa then some (addC C.biz recepcao 10) else none

/-- Source: Lei 35/2018 [anexo2] art. 4 n.ºs 5 and 9 (vigor 2026-07-14). After not opposing, the authority may still act when later facts, or earlier facts not considered, show circumstances that can affect the legality of the advertising. -/
def circunstancia4n5 (factoSuperveniente factoAnteriorNaoConsiderado afetaConformidade : Bool) : Bool :=
  (factoSuperveniente || factoAnteriorNaoConsiderado) && afetaConformidade

/-- Source: Lei 35/2018 [anexo2] art. 4 n.ºs 7 and 9 (vigor 2026-07-14). The advertiser must stop the message at once if a non-conformity is found or a circumstance of n.º 5 occurs, even without opposition. -/
def deveCessar4 (oicNaoComplexo desconformidade circunstanciaN5 : Bool) : Bool :=
  !oicNaoComplexo && (desconformidade || circunstanciaN5)

/-- The authority always has at least 12 calendar days to oppose, whatever the holidays. -/
theorem oposicao_minimo_doze_dias (C : Cal) (o : Bool) (c : ComunicacaoPublicidade) (s f : Nat)
    (h : prazoOposicao4 C o c s = some f) : s + 12 ≤ f := by
  unfold prazoOposicao4 at h
  split at h
  · injection h with h
    have h1 := (bizW_bounds s 10 (by omega)).1
    have h2 := addC_sub C.biz bizW (biz_sub_bizW C) s 10
    omega
  · cases h

/-- Number of working days from day `n` (included) to day `d` (excluded). -/
def diasUteisAte (C : Cal) (n d : Nat) : Nat :=
  ((List.range (d - n)).filter fun i => C.biz (n + i)).length

/-- A regulation of the competent authority on the advance notice. -/
structure Regulamento5 where
  diasUteis : Nat
  /-- "a qual não pode ser superior a cinco dias úteis" -/
  limite : diasUteis ≤ 5

/-- Source: Lei 35/2018 [anexo2] art. 5 n.ºs 1 and 3 (vigor 2026-07-14). Advance notice in working days: two, or what the authority's regulation sets, at most five. -/
def antecedencia5 : Option Regulamento5 → Nat
  | none => 2
  | some r => r.diasUteis

/-- Who has notified the document. -/
structure Notificacoes5 where
  produtor : Bool
  /-- the distributor concerned -/
  proprioComercializador : Bool
  /-- common representative appointed by the producer, where there are several distributors -/
  representanteComum : Bool
  /-- the first distributor, where there are several -/
  primeiroComercializador : Bool

/-- Source: Lei 35/2018 [anexo2] art. 5 n.ºs 1 a), 1 b) and 2 (vigor 2026-07-14). Whether the notification duty is met for a given distributor: only the producer can do it if it has its seat or an establishment in Portugal; otherwise the producer or the distributor, and with several distributors a common representative or the first one, to the benefit of the rest. -/
def notificacaoCumprida5 (produtorEmPortugal variosComercializadores : Bool) (n : Notificacoes5) : Bool :=
  if produtorEmPortugal then n.produtor
  else n.produtor || n.proprioComercializador ||
    (variosComercializadores && (n.representanteComum || n.primeiroComercializador))

/-- Source: Lei 35/2018 [anexo2] art. 5 n.ºs 1, 2 and 3 (vigor 2026-07-14). A PRIIP, or a new version of its key information document, may be made available in Portugal on day `d` if the document was duly notified on day `n` with the advance notice. -/
def podeDisponibilizar5 (C : Cal) (reg : Option Regulamento5) (cumprida : Bool) (n d : Nat) : Bool :=
  cumprida && decide (n ≤ d) && decide (antecedencia5 reg ≤ diasUteisAte C n d)

/-- Products of the CMVM with a moment of their own for the notification. -/
inductive ProdutoCMVM
  /-- collective investment undertakings of DL 27/2023; `comunicacaoPrevia`: set up by prior communication -/
  | oic (comunicacaoPrevia : Bool)
  | fundoTitularizacao
  | obrigacoesTitularizadas
  /-- securities sold by public offer with a prospectus approved by the CMVM -/
  | valoresComProspeto
  deriving DecidableEq, Repr

/-- Procedure with which the document is notified. -/
inductive Momento5
  | pedidoAutorizacaoConstituicao | comunicacaoPreviaConstituicao | pedidoCodigoAlfanumerico | pedidoAprovacaoProspeto
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo2] art. 5 n.º 4 (vigor 2026-07-14). When the key information document is notified to the CMVM, by product. -/
def momento5n4 : ProdutoCMVM → Momento5
  | .oic false => .pedidoAutorizacaoConstituicao
  | .oic true => .comunicacaoPreviaConstituicao
  | .fundoTitularizacao => .pedidoAutorizacaoConstituicao
  | .obrigacoesTitularizadas => .pedidoCodigoAlfanumerico
  | .valoresComProspeto => .pedidoAprovacaoProspeto

/-- Adding a holiday, or any other day off, never shortens the notice: what is allowed with more days off is allowed
with fewer. -/
theorem disponibilizar_com_menos_feriados (C C' : Cal) (h : ∀ z, C.biz z = true → C'.biz z = true)
    (reg : Option Regulamento5) (b : Bool) (n d : Nat) (hp : podeDisponibilizar5 C reg b n d = true) :
    podeDisponibilizar5 C' reg b n d = true := by
  have hl : diasUteisAte C n d ≤ diasUteisAte C' n d := by
    unfold diasUteisAte
    rw [← List.countP_eq_length_filter, ← List.countP_eq_length_filter]
    exact List.countP_mono_left fun x _ hx => h _ hx
  simp only [podeDisponibilizar5, Bool.and_eq_true, decide_eq_true_eq] at hp ⊢
  exact ⟨hp.1, Nat.le_trans hp.2 hl⟩

/-- Duties listed in anexo2 art. 10 n.º 1, one per alínea, and the remaining ones. -/
inductive Dever10
  /-- a) prior communication of advertising -/
  | comunicacaoPublicidade
  /-- b) immediate end of the advertising -/
  | cessacaoPublicidade
  /-- c) information in advertising -/
  | informacaoPublicidade
  /-- d) key information document drawn up before the product is made available to retail investors -/
  | elaboracaoDIF
  /-- e) prior notification of the document -/
  | notificacaoDIF
  /-- f) document published on the website before the product is made available -/
  | publicacaoDIF
  /-- g) elements of promotion, subscription and purchase -/
  | promocaoESubscricao
  /-- h) regular review and revision of the document -/
  | reexameDIF
  /-- i) supply of the document to retail investors, and its medium -/
  | fornecimentoDIF
  /-- j) procedures for complaints and redress -/
  | queixasERecurso
  /-- k) no combined sale of deposits with products that do not always guarantee the capital, outside art. 8 n.º 3 -/
  | vendaCombinadaDepositos
  /-- l) information on PRIIPs to retail investors, the market or the authorities -/
  | prestacaoInformacao
  /-- m) keeping information and documents -/
  | conservacaoDocumentos
  /-- n) obeying legitimate orders of the authorities -/
  | cumprimentoOrdens
  /-- n.º 2: any other duty of the Regulation, of this regime, its regulations or other rules on the same matters -/
  | outro
  deriving DecidableEq, Repr

/-- Class of the offences of anexo2 art. 10. -/
inductive Classe10 | muitoGrave | grave
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo2] art. 10 n.ºs 1 and 2 (vigor 2026-07-14). The listed duties are very grave offences, every other duty a grave one. Negligence and attempt are punished too (n.º 4). -/
def classe10 : Dever10 → Classe10
  | .outro => .grave
  | _ => .muitoGrave

/-- Source: Lei 35/2018 [anexo2] art. 10 n.ºs 1 and 2 (vigor 2026-07-14). Coima: 4 000 € to 1 000 000 € (natural) or 10 000 € to 5 000 000 € (legal person); half of those values if grave. -/
def moldura10 (c : Classe10) (p : Pessoa) : Cents × Cents :=
  let mg : Cents × Cents := match p with
    | .singular => (400000, 100000000)
    | .coletiva => (1000000, 500000000)
  match c with
  | .muitoGrave => mg
  | .grave => (mg.1 / 2, mg.2 / 2)

/-- Source: Lei 35/2018 [anexo2] art. 10 n.º 3 (vigor 2026-07-14). Maximum after the increase, in units of 10⁻⁵ cent: the larger of the ordinary maximum, twice the economic benefit, and, for a legal person, 3 % of yearly turnover in the last approved accounts (consolidated if it must draw them up). -/
def maximo10 (c : Classe10) (p : Pessoa) (beneficio volumeNegocios : Cents) : Int :=
  let base := (moldura10 c p).2 * 100000
  let dobro := 2 * beneficio * 100000
  match p with
  | .singular => max base dobro
  | .coletiva => max base (max dobro (scaled volumeNegocios 3000))

/-- Without an economic benefit, turnover raises the maximum of a legal person only above 166 666 666,66 € (very grave)
or 83 333 333,33 € (grave). -/
theorem limiar_volume_negocios (v : Int) :
    (500000000 * 100000 < maximo10 .muitoGrave .coletiva 0 v ↔ 16666666666 < v) ∧
    (250000000 * 100000 < maximo10 .grave .coletiva 0 v ↔ 8333333333 < v) := by
  simp only [maximo10, moldura10, scaled]
  show ((500000000 * 100000 : Int) < max (500000000 * 100000 : Int) (max (2 * 0 * 100000 : Int) ((v : Int) * 3000)) ↔
      16666666666 < (v : Int)) ∧
    ((250000000 * 100000 : Int) < max (500000000 / 2 * 100000 : Int) (max (2 * 0 * 100000 : Int) ((v : Int) * 3000)) ↔
      8333333333 < (v : Int))
  constructor <;> omega

/-- Once 3 % of turnover reaches 5 000 000 €, both classes have the same maximum: the increase is not halved. -/
theorem maximo_igual_acima_do_limiar (b v : Int) (h : 16666666667 ≤ v) :
    maximo10 .grave .coletiva b v = maximo10 .muitoGrave .coletiva b v := by
  simp only [maximo10, moldura10, scaled]
  show max (500000000 / 2 * 100000 : Int) (max (2 * (b : Int) * 100000) ((v : Int) * 3000)) =
    max (500000000 * 100000 : Int) (max (2 * (b : Int) * 100000) ((v : Int) * 3000))
  omega

/-- A structured deposit can fall under both annexes. For a natural person the ordinary maximum of annex I is five times
that of annex II, with the same minimum; for a legal person the frames are equal. -/
theorem molduras_anexos_I_e_II :
    (moldura21 .especialmenteGrave .singular).1 = (moldura10 .muitoGrave .singular).1 ∧
    (moldura21 .especialmenteGrave .singular).2 = 5 * (moldura10 .muitoGrave .singular).2 ∧
    moldura21 .especialmenteGrave .coletiva = moldura10 .muitoGrave .coletiva := by decide

/-- Accessory sanctions of anexo2 art. 11, with the last day of those that have a limit in time. -/
inductive Sancao11
  /-- a) seizure and loss to the State of the object and of the benefit -/
  | perda
  /-- b) ban from the profession or activity concerned -/
  | interdicao (fim : Date)
  /-- c) ban from corporate offices and management in entities that produce, sell or advise on PRIIPs -/
  | inibicao (fim : Date)
  /-- d) withdrawal of the authorisation or registration -/
  | revogacaoAutorizacao
  /-- e) publication at the offender's expense -/
  | publicacao
  /-- f) ban on marketing a PRIIP -/
  | proibicaoComercializacao
  /-- g) ban on supplying a key information document, with a new version if appropriate -/
  | proibicaoDIF

/-- Offender's position, for art. 11 c). -/
structure Posicao where
  membroOrgaosSociais : Bool
  /-- administration, management, direction or leadership -/
  exerceCargos : Bool
  /-- acts as legal or voluntary representative of the legal person -/
  representante : Bool

/-- Source: Lei 35/2018 [anexo2] art. 11 (vigor 1900-01-01). Accessory sanctions that may be added to a coima of art. 10 (besides those of the RGCO). The bans of b) and c) last up to three years from the final conviction; c) needs the offender to hold or exercise one of the listed positions. -/
def aplicavel11 (comCoima : Bool) (p : Posicao) (decisaoDefinitiva : Date) : Sancao11 → Bool
  | .interdicao fim => comCoima && decide (fim ≤ addMonths decisaoDefinitiva 36)
  | .inibicao fim => comCoima && decide (fim ≤ addMonths decisaoDefinitiva 36) &&
      (p.membroOrgaosSociais || p.exerceCargos || p.representante)
  | _ => comCoima

/-- Source: Lei 35/2018 [anexo2] art. 13 n.ºs 1 and 2 (vigor 1900-01-01). What is published on the authority's website. -/
inductive Divulgacao13
  | nada
  /-- in full or as an extract; `mencaoImpugnacao`: it must say that the decision was challenged in court -/
  | decisaoCondenatoria (mencaoImpugnacao : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). The conviction is published once the period to challenge it has ended, even if it was challenged, and then with a mention of that. -/
def divulgacao13 (condena prazoImpugnacaoDecorrido impugnada : Bool) : Divulgacao13 :=
  if condena && prazoImpugnacaoDecorrido then .decisaoCondenatoria impugnada else .nada

/-- Decisions of a court about the case. -/
inductive DecisaoJudicial
  | confirma | altera | revoga
  deriving DecidableEq, Repr

/-- What the court decided on. -/
inductive Objeto13 | decisaoCondenatoria | medidaCautelar | decisaoPrimeiraInstancia
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo2] art. 13 n.º 2 (vigor 1900-01-01). A court decision that confirms, changes or revokes the conviction, a precautionary measure or the first-instance decision is sent at once to the authority and must be published, also when it favours the defendant. -/
def divulgaDecisaoJudicial13 : DecisaoJudicial → Objeto13 → Bool
  | .confirma, _ | .altera, _ | .revoga, _ => true

/-- Grounds not to publish in the ordinary way, art. 13 n.º 4. -/
structure Circunstancias13 where
  processoSumarissimo : Bool
  sancaoSuspensa : Bool
  ilicitudeECulpaDiminutas : Bool
  /-- b) could harm an ongoing investigation -/
  prejudicaInvestigacao : Bool
  /-- c) contrary to investors' interests, serious effect on the markets, or damage out of proportion to the facts -/
  contrariaInteressesOuDesproporcionada : Bool

/-- How the authority deals with the publication. -/
inductive Modo13 | integralOuExtrato | naoDivulgar | diferir | anonimato
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo2] art. 13 n.º 4 (vigor 1900-01-01). The authority may withhold, defer or anonymise the publication only on the listed grounds. -/
def modoPermitido13 (k : Circunstancias13) : Modo13 → Bool
  | .integralOuExtrato => true
  | _ => (k.processoSumarissimo && k.sancaoSuspensa) || k.ilicitudeECulpaDiminutas ||
      k.prejudicaInvestigacao || k.contrariaInteressesOuDesproporcionada

/-- Source: Lei 35/2018 [anexo2] art. 13 n.ºs 3 and 4 (vigor 1900-01-01). Minimum content of what is published: type and nature of the offence, and the identity of those responsible unless it is published anonymously. -/
def conteudoSuficiente13 (m : Modo13) (tipoENatureza identidade : Bool) : Bool :=
  tipoENatureza && (identidade || m == .anonimato)

/-- Source: Lei 35/2018 [anexo2] art. 13 n.º 5 (vigor 1900-01-01). First date until which the information must stay available: five years from the day the conviction becomes final, or the end of an accessory sanction that lasts longer. `fimSancao`: end of the accessory sanction, if any. -/
def disponivelAte13 (definitiva : Date) (fimSancao : Option Date) : Date :=
  let cinco := addMonths definitiva 60
  match fimSancao with
  | some f => if cinco < f then f else cinco
  | none => cinco

/-- The bans of art. 11 b) and c) never extend the five years of publication. -/
theorem publicacao_cinco_anos_com_interdicao (b : Bool) (p : Posicao) (t f : Date)
    (h : aplicavel11 b p t (.interdicao f) = true ∨ aplicavel11 b p t (.inibicao f) = true) :
    disponivelAte13 t (some f) = addMonths t 60 := by
  have hf : f ≤ addMonths t 36 := by
    rcases h with h | h <;> simp only [aplicavel11, Bool.and_eq_true, decide_eq_true_eq] at h
    · exact h.2
    · exact h.1.2
  have hk : (addMonths t 36).key ≤ (addMonths t 60).key := by
    simp only [addMonths, Date.key]
    have e1 : (t.m - 1 + 36) / 12 = (t.m - 1) / 12 + 3 := by omega
    have e2 : (t.m - 1 + 60) / 12 = (t.m - 1) / 12 + 5 := by omega
    have e3 : (t.m - 1 + 36) % 12 = (t.m - 1 + 60) % 12 := by omega
    have h31 : ∀ y m, Date.daysInMonth y m ≤ 31 := by
      intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
    have := h31 (t.y + (t.m - 1 + 36) / 12) ((t.m - 1 + 36) % 12 + 1)
    omega
  have hn : ¬ addMonths t 60 < f := by
    show ¬ (addMonths t 60).key < f.key
    have : f.key ≤ (addMonths t 36).key := hf
    omega
  simp [disponivelAte13, hn]

/-! ## Annex III — central securities depositaries (CSD) -/

/-- Source: Lei 35/2018 [anexo3] art. 3 n.º 1 (vigor 2022-02-01). Minimum share capital of a CSD: 750 000 €. -/
def capitalMinimoCSD : Cents := 75000000

/-- Source: Lei 35/2018 [anexo3] art. 3 (vigor 2022-02-01). Capital at the incorporation: not below the minimum, and the minimum fully subscribed and paid up on that date; anything above it may be paid later under the general rules. -/
def constituicaoRegular3 (capital subscrito realizado : Cents) : Bool :=
  decide (capitalMinimoCSD ≤ capital) && decide (capitalMinimoCSD ≤ subscrito) &&
    decide (capitalMinimoCSD ≤ realizado)

/-- A holding in a CSD, by the reason it is held. -/
inductive Participacao6
  /-- a) firm underwriting or placement with a guarantee -/
  | tomadaFirme (votosExercidosOuUsados : Bool) (aquisicao : Date) (cedidaEm : Option Date)
  /-- b) only for clearing and settlement; `diasNegociacao`: length of the cycle -/
  | compensacaoLiquidacao (exclusivamente : Bool) (diasNegociacao : Nat)
  /-- c) financial intermediary as a market maker; `comunicouCMVM`: it told the CMVM in time that it acts as such -/
  | criadorMercado (intervemNaGestao influenciaAquisicaoOuPreco comunicouCMVM : Bool)
  /-- d) custodian acting as such; `provouSoInstrucoes`: proved to the CMVM that it only votes on written or electronic
  instructions -/
  | custodia (provouSoInstrucoes : Bool)
  | outra

/-- Source: Lei 35/2018 [anexo3] art. 6 n.ºs 2 and 3 (vigor 2024-09-30). Holdings left out of the count of qualifying and controlling holdings. `votos`: share of the voting rights in milli-percent. By n.º 3, b) and c) follow CVM 16-A: a settlement cycle of at most three trading days, and communication to the CMVM by the market maker. -/
def excluida6 (hoje : Date) (p : Participacao6) (votos : Rate) : Bool :=
  match p with
  | .tomadaFirme usados aquisicao cedidaEm =>
    !usados && match cedidaEm with
      | some c => decide (c ≤ addMonths aquisicao 12)
      | none => decide (hoje ≤ addMonths aquisicao 12)
  | .compensacaoLiquidacao exclusivamente dias => exclusivamente && decide (dias ≤ 3)
  | .criadorMercado intervem influencia comunicou =>
    decide (5000 ≤ votos) && !intervem && !influencia && comunicou
  | .custodia provou => provou
  | .outra => false

/-- Source: Lei 35/2018 [anexo3] art. 6 n.ºs 1 and 2 (vigor 2024-09-30). Voting rights counted for a shareholder: the sum of the holdings attributed to it by CVM 20, 20-A and 21 that are not left out. -/
def votosContados6 (hoje : Date) : List (Participacao6 × Rate) → Rate
  | [] => 0
  | (p, v) :: ps => (if excluida6 hoje p v then 0 else v) + votosContados6 hoje ps

/-- Supervisor of the proposed buyer. -/
inductive SupervisorAdquirente | bancoPortugal | asf | nenhumDestes
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo3] art. 6 n.º 5 (vigor 2024-09-30). To assess the buyer and the soundness of the project, the CMVM must ask for the opinion of the Banco de Portugal or of the ASF if the buyer is under its supervision. -/
def pareceresObrigatorios6 (supervisores : List SupervisorAdquirente) : List SupervisorAdquirente :=
  supervisores.filter (· != .nenhumDestes)

/-- Literal reading of art. 6 n.º 2 c) (see the observations in the header): for a passive market maker that told the
CMVM, below 5 % the holding is counted whole, from 5 % on it is not counted. With any other holding `x`, growing from `q` to `q'` lowers the total whenever `0 < q < 5 % ≤ q'`. -/
theorem criador_mercado_nao_monotono (hoje : Date) (x q q' : Int) (h0 : 0 < q) (h1 : q < 5000) (h2 : 5000 ≤ q') :
    votosContados6 hoje [(.outra, x), (.criadorMercado false false true, q)] = x + q ∧
    votosContados6 hoje [(.outra, x), (.criadorMercado false false true, q')] = x ∧
    x < x + q := by
  have h3 : ¬ (5000 : Int) ≤ q := by omega
  refine ⟨?_, ?_, by omega⟩ <;> simp [votosContados6, excluida6, h2, h3]

/-- Changes in a qualifying or controlling holding that must be communicated. -/
inductive Ato7 | aquisicao | aumento | alienacao | diminuicao
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo3] art. 7 n.º 1 (vigor 2024-09-30). Last day for the holder to communicate the act (of any of the four kinds) to the CMVM and to the CSD: 15 days. -/
def prazoComunicar7 (C : Cal) (_a : Ato7) (dia : Nat) : Nat := ccEnd C dia 15

/-- Source: Lei 35/2018 [anexo3] art. 7 n.º 1 (vigor 2024-09-30). The duty is met only when both the
CMVM and the CSD were told of the act, from the day it was done to the end of the period. -/
def comunicacaoCumprida7 (C : Cal) (a : Ato7) (dia : Nat) (aCMVM aCSD : Option Nat) : Bool :=
  match aCMVM, aCSD with
  | some m, some s =>
    decide (dia ≤ m) && decide (m ≤ prazoComunicar7 C a dia) &&
      decide (dia ≤ s) && decide (s ≤ prazoComunicar7 C a dia)
  | _, _ => false

/-- Source: Lei 35/2018 [anexo3] art. 10 a) (vigor 1900-01-01). What the board of the CSD publishes on the website about qualifying and controlling holdings: every purchase, increase, reduction and end, with the holder's identity, for voting capital and for total capital. -/
structure InformacaoParticipacoes10 where
  aquisicoes : Bool
  aumentos : Bool
  diminuicoes : Bool
  cessacoes : Bool
  identidadeTitulares : Bool
  sobreCapitalComVoto : Bool
  sobreCapitalTotal : Bool

/-- Source: Lei 35/2018 [anexo3] art. 10 a) (vigor 1900-01-01). The published information is complete. -/
def InformacaoParticipacoes10.completa (i : InformacaoParticipacoes10) : Bool :=
  i.aquisicoes && i.aumentos && i.diminuicoes && i.cessacoes && i.identidadeTitulares &&
    i.sobreCapitalComVoto && i.sobreCapitalTotal

/-- Source: Lei 35/2018 [anexo3] art. 10 b) (vigor 1900-01-01). A shareholder goes on the list if its shares are more than 2 % of the capital with voting rights or more than 2 % of the total capital. -/
def naLista10 (comVoto totalComVoto todas totalCapital : Nat) : Bool :=
  decide (2 * totalComVoto < 100 * comVoto) || decide (2 * totalCapital < 100 * todas)

/-- Source: Lei 35/2018 [anexo3] art. 10 b) (vigor 1900-01-01). The list is published in time if it is online by the fifth day before the general meeting. -/
def listaTempestiva10 (publicacao assembleia : Nat) : Bool := decide (publicacao + 5 ≤ assembleia)

/-- How the 30 days of the CMVM are counted. -/
inductive Contagem
  /-- continuous days, CC 279 -/
  | civil
  /-- working days, CPA 87 -/
  | cpa
  deriving DecidableEq, Repr

/-- Who communicates the intention to appoint, art. 13 n.º 2. -/
inductive Comunicante13 | csd | outroInteressado | terceiroSemInteresse
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo3] art. 13 n.º 1 (vigor 1900-01-01). Last day for the CSD to tell the CMVM of an appointment to the management or supervisory body: 15 days after it. -/
def prazoComunicarDesignacao13 (C : Cal) (designacao : Nat) : Nat := ccEnd C designacao 15

/-- Source: Lei 35/2018 [anexo3] art. 13 n.ºs 1 and 2 (vigor 1900-01-01). Who may make the communication: the CSD must communicate an appointment; an intention to appoint may also be communicated by anyone interested. -/
def podeComunicar13 (soIntencao : Bool) : Comunicante13 → Bool
  | .csd => true
  | .outroInteressado => soIntencao
  | .terceiroSemInteresse => false

/-- Source: Lei 35/2018 [anexo3] art. 13 n.º 3 (vigor 1900-01-01). Last day for the CMVM to oppose the appointment or the intention: 30 days after it received the communication. -/
def prazoOposicao13 (C : Cal) : Contagem → Nat → Nat
  | .civil, recepcao => ccEnd C recepcao 30
  | .cpa, recepcao => cpaEnd C false recepcao 30

/-- Source: Lei 35/2018 [anexo3] art. 13 n.ºs 3 and 4 (vigor 1900-01-01). A valid opposition: for
lack of good repute or of professional qualification, from the receipt of the communication to the
end of the period, and communicated to the persons concerned and to the CSD. -/
def oposicaoValida13 (C : Cal) (r : Contagem) (recepcao dia : Nat)
    (faltaIdoneidade faltaQualificacao comunicadaInteressados comunicadaCSD : Bool) : Bool :=
  (faltaIdoneidade || faltaQualificacao) && decide (recepcao ≤ dia) &&
    decide (dia ≤ prazoOposicao13 C r recepcao) && comunicadaInteressados && comunicadaCSD

/-- Source: Lei 35/2018 [anexo3] art. 13 n.ºs 3 and 5 (vigor 1900-01-01). A member may start on day `dia` only after the appointment, after the period to oppose has ended and without opposition; with no communication (`none`) the period never ends. -/
def podeIniciar13 (C : Cal) (r : Contagem) (designacao : Nat) (recepcao : Option Nat) (oposicao : Bool) (dia : Nat) :
    Bool :=
  match recepcao with
  | some x => decide (designacao ≤ dia) && decide (prazoOposicao13 C r x < dia) && !oposicao
  | none => false

/-- Source: Lei 35/2018 [anexo3] art. 13 n.º 6 (vigor 1900-01-01). Whether acts done in office are invalid because of these rules: not for lack of communication nor for an early start; `outraCausa` is any other cause of invalidity. -/
def atoInvalido13 (_faltaComunicacao _inicioAntecipado outraCausa : Bool) : Bool := outraCausa

/-- Source: Lei 35/2018 [anexo3] art. 13 n.º 7 (vigor 1900-01-01). The CMVM orders the CSD to end the duties and replace the person, within the period it sets, if the requirements of good repute and qualification are no longer met because of a fact that is new or that it did not know when it did not oppose. -/
def deveNotificarSubstituicao13 (requisitosVerificados factoSuperveniente factoDesconhecido : Bool) : Bool :=
  !requisitosVerificados && (factoSuperveniente || factoDesconhecido)

/-- Counting in working days never ends earlier than counting by the Código Civil. -/
theorem civil_antes_de_cpa (C : Cal) (s : Nat) : prazoOposicao13 C .civil s ≤ prazoOposicao13 C .cpa s := by
  have h1 : s + 30 ≤ addC C.biz s 30 := addC_ge _ _ _
  have h2 : ∀ z, C.opn z = true → ccOpen C z = true := by
    intro z hz
    have hb := opn_sub_biz C z hz
    simp [Cal.biz] at hb
    simp [ccOpen, isSun, hb.2]; omega
  have e : ccEff 30 = 30 := by decide
  unfold prazoOposicao13 ccEnd cpaEnd
  simp only [Bool.false_eq_true, ↓reduceIte, e]
  exact Nat.le_trans (roll_sub C.opn (ccOpen C) h2 _) (roll_mono _ h1)

/-- With either count, nobody starts before the 31st day after the CMVM receives the communication. An early
communication of the intention (n.º 2) is the only way to start on the day of the appointment. -/
theorem inicio_apos_trinta_dias (C : Cal) (r : Contagem) (des x dia : Nat) (o : Bool)
    (h : podeIniciar13 C r des (some x) o dia = true) : x + 31 ≤ dia := by
  simp only [podeIniciar13, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 := h.1.2
  have h2 : x + 30 ≤ prazoOposicao13 C .civil x := ccEnd_ge C x 30
  have h3 := civil_antes_de_cpa C x
  cases r <;> omega

/-- Persons in relation to a CSD. -/
inductive Sujeito16
  | titularOrgaoSocial | trabalhador | participanteSistema
  /-- takes part in the systems, or has access to their premises -/
  | intervenienteOuComAcesso
  | alheio
  deriving DecidableEq, Repr

/-- Extent to which the code binds. -/
inductive Alcance16 | todo | soDeveresDaIntervencaoOuAcesso | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 35/2018 [anexo3] art. 16 n.º 1 (vigor 1900-01-01). Who is bound by the code of conduct of the CSD; entities that only take part in the systems or have access to them are bound only for the duties tied to that. -/
def alcance16 : Sujeito16 → Alcance16
  | .titularOrgaoSocial | .trabalhador | .participanteSistema => .todo
  | .intervenienteOuComAcesso => .soDeveresDaIntervencaoOuAcesso
  | .alheio => .nenhum

/-- Content of a code of conduct, art. 16 n.ºs 2 and 3. -/
structure Codigo16 where
  /-- duties and holdings of board members in other entities, to prevent conflicts of interest -/
  funcoesEParticipacoes : Bool
  padroesDiligencia : Bool
  sancoesAdequadas : Bool
  /-- high standards for members of corporate bodies, workers and participants -/
  exigenciaElevada : Bool

/-- Source: Lei 35/2018 [anexo3] art. 16 n.ºs 2 and 3 (vigor 1900-01-01). Minimum content of the code (the list is not closed, "designadamente"). -/
def Codigo16.completo (k : Codigo16) : Bool :=
  k.funcoesEParticipacoes && k.padroesDiligencia && k.sancoesAdequadas && k.exigenciaElevada

/-- Source: Lei 35/2018 [anexo3] art. 16 n.º 4 (vigor 1900-01-01). Last day to send the code, or a change to it, to the CMVM: 15 days after its approval. -/
def prazoComunicarCodigo16 (C : Cal) (aprovacao : Nat) : Nat := ccEnd C aprovacao 15

end Law.Acts.Lei_35_2018.P001
