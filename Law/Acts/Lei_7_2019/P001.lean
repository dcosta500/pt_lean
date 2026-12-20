import Law.Common
import Law.Prazos.Counting

/-!
# Distribuição de seguros (Lei 7/2019): transitional rules, access conditions, registration, portfolio, cessation

## Articles formalized
Decree: 7 (pending applications), 8 (former tied intermediaries), 9 (transitional rule on qualification).
Annex: 2 (exclusions), 12 (legal persons), 13 (qualification), 14 (good repute), 16 to 21 (agent, broker and ancillary
intermediary: access conditions and registration procedure), 25 (training), 34 and 35 (duties to the ASF and of the
broker), 48 and 49 (choice, refusal and withdrawal of the intermediary), 53 to 55 (transfer of portfolios, end of the
contract with the insurer), 60 (communication of changes).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`), money is in cents. A period of n days is nominal: the last day is trigger + n,
  without counting the trigger. "15 dias" are two weeks, by artigo 279.º d) and artigo 296.º of the Código Civil
  (`Law.Prazos.ccEff`). Transfer of an end falling on a closed day, and the counting in business days of the CPA for
  periods in procedures before the ASF, are in `Law.Prazos.Counting` and are not applied here, except in
  `prazo30_findo_antes_da_publicacao`.
* Facts left to judgment or to ASF regulations (good repute, adequate organisation, minimum contents) are `Bool` inputs.
* The minimum amounts of annex 16, 18 and 20 are those printed in the DRE text. They are "revistos periodicamente"
  by EU technical standards or by the ASF, so the tests take the amounts as a parameter.
* Annex 2 n.º 2 b): the two limits, 600 € a year pro rata "ou" 200 € per person when the service lasts up to three
  months, are read as alternatives. The other reading (for short services only the 200 € limit counts) gives the same
  result whenever the insurance itself lasts up to 121 days (`leituras2_coincidem`), and differs otherwise
  (`leituras2_diferem`).
* Annex 12 n.º 2 replaces only alínea a) of n.º 1 (form and constitution); the seat in Portugal of the opening words
  still applies.
* Annex 13 n.ºs 1 c) and 3 c): "no ano precedente ao do pedido" is the calendar year before that of the application, and
  activity at any time in it is enough. N.º 2: the seven years are 84 whole months, and "uma das seguintes atividades"
  is encoded both as one single activity and as any mixture (`experienciaUnica_implica_mista`, `experiencia_leituras`).
* Annex 25 n.º 1 b): "duração mínima anual de 15 horas" is the yearly sum of the valid training; the stricter reading (one
  single action of 15 hours) is `formacaoUnica`.
* Annex 55 n.º 4: the yearly average is total pay / months × 12, over the last 60 months or the whole contract if shorter.
* Annex 17, 19, 21: the text gives no effect to the silence of the ASF after 60 or 90 days. The activity starts only with
  the notification.

## Findings
* `prazo30_findo_antes_da_publicacao`, `prazo120_apos_publicacao`: depends on the reading. Decree 7
  n.º 4 gives 30 days «a partir da data da produção de efeitos da presente lei» to change pending
  applications, and decree 8 n.ºs 3 and 4 give 120 days after the same date. Decree 16 n.º 1 sets it
  at 1 October 2018, and the law was published on 16 January 2019. These transitional rules are
  exhausted.
  - literal starting point: the 30 days had ended before anyone could know of them, even counted in
    business days, and the 120 days end on 29 January 2019, 13 days after publication;
  - the law is binding only «depois de publicada no jornal oficial» (Código Civil, DL 47344/1966
    [anexo] art. 5 n.º 1), so the periods run only after the publication or the entry into force. No
    defect, but the text does not say from which day.
* `conflito_34_60`: depends on the reading. Annex 34 n.º 1 c) gives 30 days to inform the ASF of
  changes to «circunstâncias relevantes para o preenchimento das condições de acesso», and annex 60
  n.º 1 «nunca superior a 15 dias» for changes to the «elementos relevantes para aferição das
  condições de acesso» of sections ii and iii of chapter ii. Alínea b) of 34 yields to a «prazo
  especial distinto»; alínea c) does not.
  - the two expressions mean the same and neither rule yields: from the day after the shorter period
    to the 30th day, a report is in time under one article and late under the other;
  - annex 60 is the special rule for the conditions of those sections and prevails, and 34 n.º 1 c)
    is left for the other changes. No defect.

## Remarks that are not findings
* `presuncao_fechada_em_2019`: decree 9 n.º 3 counts only experience after the entry into force, so in 2019 the presumption
  of annex 13 based on the preceding year could not be used without conformity with the new rules.
* `acessorio_sem_presuncao_geral`: a salesperson of an ancillary intermediary benefits from annex 13 n.º 1 c), because
  the definition in artigo 4.º s) covers them, while the ancillary intermediary does not.
* `minimo55_excede_ganho`: for contracts of less than two years the minimum indemnity of annex 55 n.º 4 exceeds
  everything the intermediary earned.
* Annex 53 sets no minimum time between the notice to policyholders and the effect of the transfer (annex 54 n.º 2 sets 60
  days), so the 30 days they have to refuse may end after it.
* Annex 21, unlike 17 and 19, has no rule for a company not yet constituted.

## Left out
Annex 13 n.ºs 4 and 5 (composition of the technical committee, ASF regulations), the non-exhaustive lists of facts weighed
in annex 14 n.ºs 2 to 4 and 18 n.º 6, the delegations to ASF regulations, the general notion of justa causa (55 n.º 7).
-/

namespace Law.Acts.Lei_7_2019.P001

open Law.Prazos (addMonths ccEff)

/-- A day number, as given by `Date.toDays`. -/
abbrev Dia := Nat

/-! ## Decree 7 to 9: transitional rules -/

/-- Start of effects of the law: 1 October 2018 (artigo 16.º n.º 1 of the decree). -/
def producaoEfeitos : Dia := Date.toDays ⟨2018, 10, 1⟩

/-- Publication of the law in the Diário da República (heading of the act): 16 January 2019. -/
def publicacao : Dia := Date.toDays ⟨2019, 1, 16⟩

/-- Law that governs an application pending when the law took effect. -/
inductive RegimePedido
  | anterior
  | novo
  /-- The candidate had to change the application and did not do so in time; no consequence is stated. -/
  | deviaAlterar
  deriving DecidableEq

/-- Source: Lei 7/2019 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Last day to ask for the change of a pending
application: 30 days from the date on which the law takes effect. -/
def limiteAlteracaoPedido : Dia := producaoEfeitos + 30

/-- Source: Lei 7/2019 [decreto] art. 7 n.ºs 1 to 4 (vigor 1900-01-01). Pending applications stay under the former law,
unless the applicant chooses the new one in time. A candidate to "mediador de seguros ligado" must move to another
category (or to ancillary intermediary) in time. `alteracao` is the day on which the change was requested. -/
def regimePedido (candidatoLigado : Bool) (alteracao : Option Dia) : RegimePedido :=
  if alteracao.any (· ≤ limiteAlteracaoPedido) then .novo
  else if candidatoLigado then .deviaAlterar else .anterior

/-- Finding that depends on the reading: from 1 October 2018, the 30 days of decree 7 n.º 4 ended on
31 October 2018 and, counted in business days under the CPA, still in November 2018: in both cases
before the law was published. No defect if the period runs only after the publication (Código Civil
art. 5 n.º 1). -/
theorem prazo30_findo_antes_da_publicacao :
    limiteAlteracaoPedido = Date.toDays ⟨2018, 10, 31⟩ ∧ limiteAlteracaoPedido < publicacao ∧
    Law.Prazos.cpaEnd Law.Prazos.pt false producaoEfeitos 30 < publicacao := by
  decide +kernel

/-- The two kinds of "mediador de seguros ligado" of artigo 8.º a) of DL 144/2006. -/
inductive Ligado
  | i | ii
  deriving DecidableEq

/-- Categories of registration that matter in this file. -/
inductive Categoria
  | agente | corretor | acessorio
  deriving DecidableEq

/-- Source: Lei 7/2019 [decreto] art. 8 n.ºs 1 and 2 (vigor 1900-01-01). Category in which a tied intermediary registered
on the date of effects is automatically registered: kind i) becomes agent and kind ii) ancillary intermediary, but credit
institutions and investment firms always become agents. -/
def categoriaAutomatica (creditoOuInvestimento : Bool) : Ligado → Categoria
  | .i => .agente
  | .ii => if creditoOuInvestimento then .agente else .acessorio

/-- Source: Lei 7/2019 [decreto] art. 8 n.ºs 3 and 4 (vigor 1900-01-01). Last day for the intermediaries moved by n.ºs 1 and 2
to comply with the organisation and insurance conditions (annex 16 or 20, n.º 1 b) and c)), or to ask for registration in
a different category: 120 days after the date on which the regime takes effect. -/
def limiteLigados : Dia := producaoEfeitos + 120

/-- Source: Lei 7/2019 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Whether a converted intermediary met the conditions
in time; each argument is the day on which the condition was met. -/
def ligadoCumpre (organizacao seguroRC : Option Dia) : Bool :=
  organizacao.any (· ≤ limiteLigados) && seguroRC.any (· ≤ limiteLigados)

/-- In the same literal reading, the 120 days end on 29 January 2019, 13 days after publication. -/
theorem prazo120_apos_publicacao :
    limiteLigados = Date.toDays ⟨2019, 1, 29⟩ ∧ limiteLigados = publicacao + 13 := by
  decide +kernel

/-- Source: Lei 7/2019 [decreto] art. 9 n.ºs 1 and 4 (vigor 1900-01-01). Last day to comply with the qualification
requirements: 23 February 2019, for the intermediaries, board members and persons in activity (n.º 1) and for the
insurers (n.º 4). -/
def limiteQualificacao : Dia := Date.toDays ⟨2019, 2, 23⟩

/-- Persons covered by the transitional period of decree 9 n.º 1. -/
inductive Transitorio
  /-- a) natural person registered as intermediary on the date of effects. -/
  | mediadorSingular (registadoNaProducaoEfeitos : Bool)
  /-- b) board member responsible for mediation, identified in the register on that date. -/
  | administrador (identificadoNoRegisto : Bool)
  /-- c) person directly involved in distribution, active on that date. -/
  | pessoaDireta (emAtividade : Bool)

/-- Source: Lei 7/2019 [decreto] art. 9 n.º 1 a), b), c) (vigor 1900-01-01). Whether the transitional period applies. -/
def temTransitorio : Transitorio → Bool
  | .mediadorSingular b | .administrador b | .pessoaDireta b => b

/-- Source: Lei 7/2019 [decreto] art. 9 n.ºs 1 and 2 (vigor 1900-01-01). For a person covered by n.º 1, failing to be in
conformity after 23 February 2019 is a ground to cancel the registration. `conformeEm` is the day of conformity. -/
def causaCancelamento9 (p : Transitorio) (conformeEm : Option Dia) (hoje : Dia) : Bool :=
  temTransitorio p && limiteQualificacao < hoje && !(conformeEm.any (· ≤ limiteQualificacao))

/-- Source: Lei 7/2019 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Until 23 February 2019, persons of an insurer who were directly
involved in distribution in the year before that of the entry into force are presumed to be qualified. -/
def presuncaoSeguradora (hoje : Dia) (envolvidaNoAnoAnterior : Bool) : Bool :=
  envolvidaNoAnoAnterior && hoje ≤ limiteQualificacao

/-! ## Annex 2: exclusions -/

/-- Activities listed in annex 2 n.º 1. -/
inductive Atividade2
  /-- a) information to a client, in the context of another professional activity. -/
  | informacaoOcasional (ocasional noutraProfissao medidasAdicionais objetivoAssistir : Bool)
  /-- b) first part: claims management for an insurer. -/
  | gestaoSinistros (aTituloProfissional : Bool)
  /-- b) second part: loss adjusting and expert appraisal of claims. -/
  | regularizacaoPeritagem
  /-- c) mere supply of data on potential policyholders. -/
  | dadosDeTomadores (medidasAdicionais : Bool)
  /-- d) mere supply of information on products, intermediaries or insurers. -/
  | informacaoDeProdutos (medidasAdicionais : Bool)
  /-- e) distribution relating to risks and liabilities located outside the European Union. -/
  | riscosForaDaUE
  | outra

/-- Source: Lei 7/2019 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Activities to which the regime does not apply. The "medidas
adicionais" are further steps to assist in concluding a contract (in a), also in performing it). -/
def excluida2n1 : Atividade2 → Bool
  | .informacaoOcasional oc prof med obj => oc && prof && !med && !obj
  | .gestaoSinistros prof => prof
  | .regularizacaoPeritagem => true
  | .dadosDeTomadores med => !med
  | .informacaoDeProdutos med => !med
  | .riscosForaDaUE => true
  | .outra => false

/-- Facts for the exclusion of annex 2 n.º 2. -/
structure SeguroComplementar where
  /-- The person meets the requirements of an ancillary intermediary (artigo 4.º d)). -/
  requisitosAcessorio : Bool
  seguroObrigatorio : Bool
  /-- a) The insurance is complementary to goods or to a service of a supplier. -/
  complementarDeBem : Bool
  complementarDeServico : Bool
  /-- a) i) breakdown, loss or damage of the goods, or non-use of the service. -/
  cobreBemOuNaoUtilizacao : Bool
  /-- a) ii) baggage and other risks of a trip booked with the supplier. -/
  cobreViagem : Bool
  /-- Premium of the product, in cents. -/
  premio : Cents
  /-- Days covered by that premium. -/
  diasSeguro : Nat
  /-- Number of insured persons among whom the premium is divided. -/
  pessoas : Nat
  servicoAte3Meses : Bool

/-- Source: Lei 7/2019 [anexo] art. 2 n.º 2 b) (vigor 1900-01-01). First limit: the premium, on a yearly pro rata basis,
does not exceed 600 €. -/
def limiteAnual (s : SeguroComplementar) : Bool := decide (s.premio * 365 ≤ 60000 * (s.diasSeguro : Int))

/-- Source: Lei 7/2019 [anexo] art. 2 n.º 2 b) (vigor 1900-01-01). Second limit: the premium per person does not exceed
200 €, when the service insured lasts three months or less. -/
def limitePorPessoa (s : SeguroComplementar) : Bool :=
  s.complementarDeServico && s.servicoAte3Meses && decide (s.premio ≤ 20000 * (s.pessoas : Int))

/-- Source: Lei 7/2019 [anexo] art. 2 n.º 2 a) (vigor 1900-01-01). The insurance is complementary and covers one of the
listed risks. -/
def coberturaComplementar (s : SeguroComplementar) : Bool :=
  (s.complementarDeBem || s.complementarDeServico) && (s.cobreBemOuNaoUtilizacao || s.cobreViagem)

/-- Source: Lei 7/2019 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Persons outside the regime: all the conditions hold, and
the premium respects one of the two limits. -/
def excluida2n2 (s : SeguroComplementar) : Bool :=
  s.requisitosAcessorio && !s.seguroObrigatorio && coberturaComplementar s && (limiteAnual s || limitePorPessoa s)

/-- Other reading of b): for a service of up to three months only the limit per person counts. -/
def limiteSubstitutivo (s : SeguroComplementar) : Bool :=
  if s.complementarDeServico && s.servicoAte3Meses then limitePorPessoa s else limiteAnual s

theorem aux_limites (p : Int) (d b : Nat) (hd : d ≤ 121) (hp : 1 ≤ b) (h : p * 365 ≤ 60000 * (d : Int)) :
    p ≤ 20000 * (b : Int) := by omega

/-- When the insurance lasts up to 121 days, the two readings of b) agree: a premium within 600 € a year is then below
200 €. -/
theorem leituras2_coincidem (s : SeguroComplementar) (hd : s.diasSeguro ≤ 121) (hp : 1 ≤ s.pessoas) :
    (limiteAnual s || limitePorPessoa s) = limiteSubstitutivo s := by
  unfold limiteSubstitutivo limitePorPessoa limiteAnual
  cases s.complementarDeServico <;> cases s.servicoAte3Meses <;> simp
  intro h
  exact aux_limites s.premio s.diasSeguro s.pessoas hd hp h

/-- They differ for a one-year policy of 500 € for one person, attached to a short service. -/
theorem leituras2_diferem :
    let s : SeguroComplementar := ⟨true, false, false, true, true, false, 50000, 365, 1, true⟩
    (limiteAnual s || limitePorPessoa s) = true ∧ limiteSubstitutivo s = false := by decide

/-! ## Annex 12: legal persons -/

/-- Legal form of the candidate. -/
inductive Forma
  | quotas | anonima | sociedadeEuropeia | cooperativa | ace
  /-- Another form; `compativel` with activities under prudential supervision of BdP, ASF or CMVM. -/
  | outra (compativel : Bool)

/-- Board member, for annex 12 n.º 1 c) and d). -/
structure Administrador where
  responsavelDistribuicao : Bool
  /-- Conditions of artigo 11.º n.º 1 a) to e): age, capacity, qualification, good repute, no incompatibility. -/
  condicoes11aE : Bool
  idoneo : Bool
  incompativel : Bool

structure PessoaColetiva where
  sedeEmPortugal : Bool
  constituidaLeiPortuguesa : Bool
  forma : Forma
  idoneidade : Bool
  administradores : List Administrador
  /-- Persons directly involved in distribution: whether each meets artigo 11.º n.º 1 a) to e). -/
  pessoasDiretas : List Bool
  declarouRelacoesEstreitas : Bool
  /-- Holders: share of the capital (milli-percent) and whether holder and amount were declared. -/
  socios : List (Rate × Bool)
  /-- e) iii) declared that close links and those holdings do not hinder supervision. -/
  declarouSemEntraves : Bool
  /-- f) supervision is hindered by the law of a third country to which close links are subject. -/
  entravesPaisTerceiro : Bool

/-- Source: Lei 7/2019 [anexo] art. 12 n.º 1 a) and n.º 2 (vigor 1900-01-01). Form: a company "por quotas" or "anónima"
constituted under Portuguese law, or one of the forms of n.º 2. -/
def formaAdmitida (p : PessoaColetiva) : Bool :=
  match p.forma with
  | .quotas | .anonima => p.constituidaLeiPortuguesa
  | .sociedadeEuropeia | .cooperativa | .ace => true
  | .outra c => c

/-- Source: Lei 7/2019 [anexo] art. 12 n.º 1 c) and d) (vigor 1900-01-01). Board members responsible for distribution meet
artigo 11.º n.º 1 a) to e); the others need only good repute and no incompatibility. -/
def administradorCumpre (a : Administrador) : Bool :=
  if a.responsavelDistribuicao then a.condicoes11aE else a.idoneo && !a.incompativel

/-- Source: Lei 7/2019 [anexo] art. 12 n.º 1 e) ii) (vigor 1900-01-01). Every holder of more than 10 % is declared. -/
def sociosDeclarados (l : List (Rate × Bool)) : Bool := l.all fun s => decide (s.1 ≤ 10000) || s.2

/-- Source: Lei 7/2019 [anexo] art. 12 (vigor 1900-01-01). Whether a legal person can be registered as intermediary
(general conditions). -/
def pessoaColetivaInscritivel (p : PessoaColetiva) : Bool :=
  p.sedeEmPortugal && formaAdmitida p && p.idoneidade && p.administradores.all administradorCumpre &&
  p.pessoasDiretas.all id && p.declarouRelacoesEstreitas && sociosDeclarados p.socios && p.declarouSemEntraves &&
  !p.entravesPaisTerceiro

/-! ## Annex 13: qualification -/

/-- Functions exercised in the preceding year. `pessoaDireta` follows artigo 4.º s), which includes persons working for an
ancillary intermediary or an insurer. -/
inductive Funcao
  | mediador | administradorDeMediador | pessoaDireta
  | mediadorAcessorio | administradorDeAcessorio
  deriving DecidableEq

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 1 c) and n.º 3 c) (vigor 1900-01-01). Functions that count for the presumption. Those
of an ancillary intermediary and of its board count only for a candidate to ancillary intermediary (n.º 3). -/
def funcaoConta (paraAcessorio : Bool) : Funcao → Bool
  | .mediador | .administradorDeMediador | .pessoaDireta => true
  | .mediadorAcessorio | .administradorDeAcessorio => paraAcessorio

/-- Past activity: whether the person exercised the function on each day. -/
abbrev Historico := Funcao → Dia → Bool

def funcoes : List Funcao :=
  [.mediador, .administradorDeMediador, .pessoaDireta, .mediadorAcessorio, .administradorDeAcessorio]

/-- First day of calendar year `y`. -/
def inicioAno (y : Nat) : Dia := Date.toDays ⟨y, 1, 1⟩

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 1 c) and n.º 3 c) (vigor 1900-01-01). The person was registered or active in a
relevant function in the calendar year before that of the application (year `y + 1`). -/
def ativoNoAnoPrecedente (paraAcessorio : Bool) (h : Historico) (y : Nat) : Bool :=
  funcoes.any fun f => funcaoConta paraAcessorio f &&
    (List.range (inicioAno (y + 1) - inicioAno y)).any fun k => h f (inicioAno y + k)

/-- Source: Lei 7/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). For that presumption only the experience obtained from the
entry into force counts, unless the person conforms to the new qualification rules. -/
def historicoAtendivel (entradaEmVigor : Dia) (conforme : Bool) (h : Historico) : Historico :=
  fun f d => h f d && (conforme || decide (entradaEmVigor ≤ d))

structure Formacao where
  escolaridadeObrigatoria : Bool
  /-- Course on insurance, adequate, recognised by the ASF and with the minimum contents. -/
  cursoReconhecido : Bool
  /-- Degree or post-secondary diploma whose syllabus includes the minimum contents. -/
  diplomaComConteudos : Bool

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 1 and n.º 3 (vigor 1900-01-01). Adequate qualification, by one of three routes:
compulsory schooling and a recognised course, a diploma with the minimum contents, or activity in the year before the
application (made in year `y + 1`). `h` is the history that counts under decree 9 n.º 3. -/
def qualificado (paraAcessorio : Bool) (f : Formacao) (h : Historico) (y : Nat) : Bool :=
  (f.escolaridadeObrigatoria && f.cursoReconhecido) || f.diplomaComConteudos || ativoNoAnoPrecedente paraAcessorio h y

/-- In an application made in 2019 the third route was closed for anyone not in conformity with the new rules, since the
preceding year, 2018, is all before the entry into force. -/
theorem presuncao_fechada_em_2019 (ac : Bool) (h : Historico) (entrada : Dia) (he : publicacao ≤ entrada) :
    ativoNoAnoPrecedente ac (historicoAtendivel entrada false h) 2018 = false := by
  have h1 : inicioAno (2018 + 1) ≤ publicacao := by decide +kernel
  have h2 : inicioAno 2018 ≤ inicioAno (2018 + 1) := by decide +kernel
  simp only [ativoNoAnoPrecedente, List.any_eq_false, Bool.and_eq_true, not_and, List.mem_range, historicoAtendivel,
    Bool.false_or, decide_eq_true_eq]
  intro f _ _ hk
  obtain ⟨k, hk, hk'⟩ := List.any_eq_true.mp hk
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.mem_range] at hk hk'
  have e1 : @LE.le Nat _ publicacao entrada := he
  have e2 : @LE.le Nat _ (inicioAno (2018 + 1)) publicacao := h1
  have e3 : @LE.le Nat _ (inicioAno 2018) (inicioAno (2018 + 1)) := h2
  have e4 : @LE.le Nat _ entrada (inicioAno 2018 + k) := hk'.2
  have e5 : @LT.lt Nat _ k (inicioAno (2018 + 1) - inicioAno 2018) := hk
  omega

/-- With the same year of activity, the person who sells for an ancillary intermediary is presumed qualified to become an
agent or broker, and the ancillary intermediary is not. -/
theorem acessorio_sem_presuncao_geral (h : Historico) (y : Nat)
    (so : ∀ f d, h f d = true → f = .mediadorAcessorio) :
    ativoNoAnoPrecedente false h y = false ∧
    ((∃ k, k < inicioAno (y + 1) - inicioAno y ∧ h .mediadorAcessorio (inicioAno y + k) = true) →
      ativoNoAnoPrecedente false (fun f d => f = .pessoaDireta && h .mediadorAcessorio d) y = true) := by
  constructor
  · simp only [ativoNoAnoPrecedente, List.any_eq_false, Bool.and_eq_true, not_and]
    intro f _ hf hk
    obtain ⟨k, _, hk'⟩ := List.any_eq_true.mp hk
    rw [so _ _ hk'] at hf
    simp [funcaoConta] at hf
  · rintro ⟨k, hk, hk'⟩
    refine List.any_eq_true.mpr ⟨.pessoaDireta, by simp [funcoes], ?_⟩
    simp only [funcaoConta, Bool.true_and]
    exact List.any_eq_true.mpr ⟨k, List.mem_range.mpr hk, by simp [hk']⟩

/-- Activities that count as experience for brokers and reinsurance intermediaries (annex 13 n.º 2). -/
inductive Experiencia
  /-- a) insurance or reinsurance intermediary. -/
  | mediador
  /-- b) person directly involved in distribution. -/
  | pessoaDireta
  /-- c) board member responsible for distribution, in an intermediary or an insurer. -/
  | administrador

/-- `h a j`: the person exercised activity `a` in the `j`-th month before the registration (0 = the last month). -/
abbrev Meses := Experiencia → Nat → Bool

/-- Months in the last seven years (84 months) in which `p` holds. -/
def mesesEm7Anos (p : Nat → Bool) : Nat := (List.range 84).countP p

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 2 (vigor 1900-01-01). At least five years (60 months), consecutive or not, in the
seven years before the registration, in one and the same of the three activities. -/
def experienciaUnica (h : Meses) : Bool :=
  decide (60 ≤ mesesEm7Anos (h .mediador)) || decide (60 ≤ mesesEm7Anos (h .pessoaDireta)) ||
  decide (60 ≤ mesesEm7Anos (h .administrador))

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Same test, if different activities can be added up. -/
def experienciaMista (h : Meses) : Bool :=
  decide (60 ≤ mesesEm7Anos fun j => h .mediador j || h .pessoaDireta j || h .administrador j)

/-- Source: Lei 7/2019 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Qualification for the categories of broker and of reinsurance
intermediary: that of n.º 1 and the experience. For a legal person it is enough that one of the board members responsible
for distribution has the experience; `exps` lists the natural person, or those members. -/
def qualificadoCorretor (qualificacaoN1 : Bool) (exps : List Meses) : Bool :=
  qualificacaoN1 && exps.any experienciaUnica

theorem experienciaUnica_implica_mista (h : Meses) (u : experienciaUnica h = true) : experienciaMista h = true := by
  simp only [experienciaUnica, experienciaMista, Bool.or_eq_true, decide_eq_true_eq, mesesEm7Anos] at *
  rcases u with (u | u) | u
  all_goals exact Nat.le_trans u (List.countP_mono_left (by intro x _ hx; simp [hx]))

/-- Three years as salesperson and then three as intermediary are enough only if activities can be added up. -/
theorem experiencia_leituras :
    let h : Meses := fun a j => match a with
      | .mediador => decide (j < 36) | .pessoaDireta => decide (36 ≤ j ∧ j < 72) | .administrador => false
    experienciaMista h = true ∧ experienciaUnica h = false := by decide

/-- On either reading, whoever has been out of the activity for the last 25 months cannot qualify, whatever the
experience before. -/
theorem experiencia_interrupcao (h : Meses) (fora : ∀ a j, j < 25 → h a j = false) : experienciaMista h = false := by
  have e : List.range 84 = List.range 25 ++ (List.range 59).map (25 + ·) := by decide
  simp only [experienciaMista, mesesEm7Anos, e, List.countP_append, decide_eq_false_iff_not]
  have h1 : List.countP (fun j => h .mediador j || h .pessoaDireta j || h .administrador j) (List.range 25) = 0 := by
    rw [List.countP_eq_zero]; intro x hx
    have := List.mem_range.mp hx
    simp [fora _ x this]
  have h2 := List.countP_le_length (p := fun j => h .mediador j || h .pessoaDireta j || h .administrador j)
    (l := (List.range 59).map (25 + ·))
  simp only [List.length_map, List.length_range] at h2
  omega

/-! ## Annex 14: good repute -/

/-- Source: Lei 7/2019 [anexo] art. 14 n.ºs 5 and 6 (vigor 1900-01-01). Good repute is taken as verified for a person
registered with the Banco de Portugal or the CMVM, when that registration depends on an assessment of good repute, unless
later facts lead the ASF to decide otherwise. In the other cases it is the judgment of the ASF (n.ºs 1 to 4), and a
conviction does not by itself decide it (n.º 5), so it is not an input here. -/
def idoneo (registoBdPouCMVMcomAvaliacao factosSupervenientesContrarios juizoASF : Bool) : Bool :=
  if registoBdPouCMVMcomAvaliacao then !factosSupervenientesContrarios else juizoASF

/-- Proof of good repute presented by the candidate. -/
inductive ProvaIdoneidade
  /-- n.º 7: criminal record certificate or equivalent document. -/
  | certificado
  /-- n.ºs 8 and 10: sworn statement before an authority or a notary, with the certificate of authenticity. -/
  | declaracaoJurada (autenticada : Bool)
  /-- n.ºs 9 and 10: solemn declaration, with the certificate of authenticity. -/
  | declaracaoSolene (autenticada : Bool)

/-- Source: Lei 7/2019 [anexo] art. 14 n.ºs 7 to 10 (vigor 1900-01-01). The certificate is required; a foreign citizen may
replace it by a sworn statement if the country does not issue it, and the statement by a solemn declaration if the
Member State has no such oath. -/
def provaAdmitida (estrangeiro paisEmiteCertificado estadoPreveJuramento : Bool) : ProvaIdoneidade → Bool
  | .certificado => true
  | .declaracaoJurada a => estrangeiro && !paisEmiteCertificado && a
  | .declaracaoSolene a => estrangeiro && !paisEmiteCertificado && !estadoPreveJuramento && a

/-- Source: Lei 7/2019 [anexo] art. 14 n.º 11 (vigor 1900-01-01). The documents of n.ºs 7 to 10 cannot have been issued more than
three months before they are presented. -/
def documentoAtual (emissao apresentacao : Date) : Bool :=
  decide (emissao.toDays ≤ apresentacao.toDays ∧ apresentacao.toDays ≤ (addMonths emissao 3).toDays)

/-! ## Annex 16, 18 and 20: specific access conditions -/

/-- Minimum insured capital of the professional liability insurance, in cents. -/
structure Minimos where
  porSinistro : Cents
  porAnuidade : Cents
  deriving DecidableEq

/-- Source: Lei 7/2019 [anexo] art. 16 n.º 1 c) (vigor 1900-01-01). Agent: 1 250 000 € per claim and 1 850 000 € per year, as
printed in the DRE text (revised by EU standards, n.º 2). -/
def minimosAgente : Minimos := ⟨125000000, 185000000⟩

/-- Source: Lei 7/2019 [anexo] art. 18 n.º 1 c) (vigor 1900-01-01). Broker: the same amounts (revised under n.º 4). -/
def minimosCorretor : Minimos := ⟨125000000, 185000000⟩

/-- Source: Lei 7/2019 [anexo] art. 20 n.º 1 c) (vigor 1900-01-01). Ancillary intermediary: 600 000 € per claim and 900 000 €
per year (revised by the ASF, n.º 3). -/
def minimosAcessorio : Minimos := ⟨60000000, 90000000⟩

/-- Professional liability insurance, or an equivalent guarantee. -/
structure SeguroRC where
  /-- In force now, or to be in force on the day the activity starts. -/
  vigenteNoInicio : Bool
  todaUniaoEuropeia : Bool
  porSinistro : Cents
  porAnuidade : Cents

/-- Source: Lei 7/2019 [anexo] art. 16 n.º 1 c), art. 18 n.º 1 c), art. 20 n.º 1 c) (vigor 1900-01-01). The insurance covers the whole
European Union and reaches the two minimum amounts. -/
def seguroSuficiente (m : Minimos) (s : SeguroRC) : Bool :=
  s.vigenteNoInicio && s.todaUniaoEuropeia && decide (m.porSinistro ≤ s.porSinistro) && decide (m.porAnuidade ≤ s.porAnuidade)

structure CandidatoRepresentante where
  /-- Conditions of section II (annex 11 to 15). -/
  cumpreSeccaoII : Bool
  /-- For each insurer to be represented, whether there is a written contract of mandate. -/
  contratosEscritos : List Bool
  organizacaoAdequada : Bool
  seguro : SeguroRC
  /-- The cover is included in insurance supplied by the insurers on whose behalf the candidate will act. -/
  cobertoPelaSeguradora : Bool

/-- Source: Lei 7/2019 [anexo] art. 16 n.º 1, art. 20 n.º 1 (vigor 1900-01-01). Access conditions common to agents and ancillary
intermediaries: section II, a written contract with each insurer represented, adequate organisation, and the insurance,
unless the insurer provides the cover. The categories differ only in the minimum amounts `m`. -/
def acessoRepresentante (m : Minimos) (c : CandidatoRepresentante) : Bool :=
  c.cumpreSeccaoII && c.contratosEscritos.all id && c.organizacaoAdequada &&
  (c.cobertoPelaSeguradora || seguroSuficiente m c.seguro)

/-- Source: Lei 7/2019 [anexo] art. 16 n.º 4, art. 20 n.º 4 (vigor 1900-01-01). The contract with the insurer has effect only
once the agent or ancillary intermediary is registered with the ASF. -/
def contratoEficaz (celebradoPorEscrito inscrito : Bool) : Bool := celebradoPorEscrito && inscrito

/-- Source: Lei 7/2019 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Minimum bank guarantee or surety insurance: 18 750 €. -/
def garantiaBase : Cents := 1875000

/-- Source: Lei 7/2019 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Whether a guarantee of `g` cents is enough: at least 18 750 €
and, in the years after the first, at least the percentage `pct` (milli-percent) of the part `fundos` of the funds
handled, both set by the ASF. Exact, without rounding. -/
def garantiaSuficiente (anoSubsequente : Bool) (pct : Rate) (fundos g : Cents) : Bool :=
  decide (garantiaBase ≤ g) && (!anoSubsequente || decide (scaled fundos pct ≤ g * 100000))

structure CandidatoCorretor where
  cumpreSeccaoII : Bool
  organizacaoAdequada : Bool
  seguro : SeguroRC
  /-- The guarantee covers both groups of credits of n.º 1 d) i) and ii) and is available on the day the activity starts. -/
  garantiaCobre : Bool
  garantia : Cents

/-- What depends on whether the broker is a natural or a legal person. -/
inductive TipoCorretor
  /-- n.º 1 a): a profession that may reduce independence. -/
  | singular (profissaoReduzIndependencia : Bool)
  /-- n.º 1 a) and n.º 5: object limited to the financial sector, share capital paid up on constitution, corporate structure
  without risk for independence, suitable holders of qualifying holdings (judged under n.º 6). -/
  | coletiva (objetoSoFinanceiro : Bool) (capital capitalRealizado : Cents) (estruturaSemRisco detentoresAptos : Bool)

/-- Source: Lei 7/2019 [anexo] art. 18 n.º 1 a) and n.º 5 (vigor 1900-01-01). Independence and, for a legal person, share capital of
at least 50 000 € fully paid up on constitution, independent structure and suitable holders. -/
def tipoCorretorCumpre : TipoCorretor → Bool
  | .singular p => !p
  | .coletiva obj cap realizado estr apt => obj && decide (5000000 ≤ cap) && decide (realizado = cap) && estr && apt

/-- Source: Lei 7/2019 [anexo] art. 18 n.ºs 1, 2 and 5 (vigor 1900-01-01). Access conditions of a broker. The insurance is always
the broker's own: there is no exception for cover supplied by an insurer. At registration the guarantee is that of the
first year. -/
def acessoCorretor (m : Minimos) (c : CandidatoCorretor) (t : TipoCorretor) : Bool :=
  c.cumpreSeccaoII && tipoCorretorCumpre t && c.organizacaoAdequada && seguroSuficiente m c.seguro &&
  c.garantiaCobre && garantiaSuficiente false 0 0 c.garantia

/-! ## Annex 17, 19 and 21: registration procedure -/

/-- Source: Lei 7/2019 [anexo] art. 17 n.º 6, art. 19 n.º 6, art. 21 n.º 5 (vigor 1900-01-01). Days the ASF has to notify the
registration or the refusal: 60 for agents and ancillary intermediaries, 90 for brokers. -/
def prazoDecisao : Categoria → Nat
  | .agente | .acessorio => 60
  | .corretor => 90

/-- Source: Lei 7/2019 [anexo] art. 17 n.º 6, art. 19 n.º 6, art. 21 n.º 5 (vigor 1900-01-01). Last day for that notification,
counted from the receipt of the application or, if the ASF asked for clarifications, from the receipt of these. No
effect is given to silence. -/
def limiteDecisao (c : Categoria) (rececaoPedido : Dia) (rececaoEsclarecimentos : Option Dia) : Dia :=
  rececaoEsclarecimentos.getD rececaoPedido + prazoDecisao c

/-- Who sends the file, and later the definitive documents, to the ASF. -/
inductive Instrutor
  | empresaDeSeguros | candidato

/-- Source: Lei 7/2019 [anexo] art. 17 n.º 1, art. 19 n.º 1, art. 21 n.º 1 (vigor 1900-01-01). The insurer checks and sends the
file of agents and ancillary intermediaries; the broker sends their own. -/
def quemRemete : Categoria → Instrutor
  | .agente | .acessorio => .empresaDeSeguros
  | .corretor => .candidato

/-- Legal person at the time of the application. -/
inductive Constituicao
  /-- Natural person, or company already constituted. -/
  | existente
  /-- Company to be constituted: days of its constitution and of the communication of it to the ASF. -/
  | porConstituir (constituida comunicada : Option Dia)

/-- Source: Lei 7/2019 [anexo] art. 17 n.ºs 4 and 5, art. 19 n.ºs 4 and 5, art. 21 n.º 4 (vigor 1900-01-01). First day on which the
activity can start: the notification of the registration to the candidate and, for agents and ancillary intermediaries,
also to the insurer; for a company not yet constituted, not before its constitution and the communication to the ASF.
Annex 21 has no rule for such a company, so there is no start then. -/
def inicioAtividade (c : Categoria) (notifCandidato notifEmpresa : Option Dia) (k : Constituicao) : Option Dia :=
  let notif := match c with
    | .corretor => notifCandidato
    | .agente | .acessorio => notifCandidato.bind fun a => notifEmpresa.map (max a)
  match c, k with
  | _, .existente => notif
  | .acessorio, .porConstituir _ _ => none
  | _, .porConstituir a b => notif.bind fun n => a.bind fun a => b.map fun b => max n (max a b)

/-- Source: Lei 7/2019 [anexo] art. 17 n.º 7, art. 19 n.º 7 (vigor 1900-01-01). Company registered before being constituted: the
registration lapses if the definitive documents (sent by the insurer for an agent, by the broker for themselves) do not
reach the ASF within six months after the communication of the registration. -/
def inscricaoCaducada (comunicacaoInscricao : Date) (envioDocumentos : Option Dia) (hoje : Dia) : Bool :=
  let limite := (addMonths comunicacaoInscricao 6).toDays
  decide (limite < hoje) && !envioDocumentos.any (· ≤ limite)

/-! ## Annex 25: training -/

structure AcaoFormacao where
  adequada : Bool
  comprovativo : Bool
  entidadeReconhecida : Bool
  minutos : Nat

/-- Source: Lei 7/2019 [anexo] art. 25 n.º 1 a) and c), n.º 2 (vigor 1900-01-01). Training that counts: adequate to the
category, products and functions, with proof of completion, given by an entity recognised by the ASF. -/
def formacaoValida (a : AcaoFormacao) : Bool := a.adequada && a.comprovativo && a.entidadeReconhecida

/-- Source: Lei 7/2019 [anexo] art. 25 n.º 1 b) (vigor 1900-01-01). Yearly duty: the valid training of the year adds up to at
least 15 hours. -/
def formacaoCumprida (ano : List AcaoFormacao) : Bool :=
  decide (15 * 60 ≤ ((ano.filter formacaoValida).map (·.minutos)).sum)

/-- Stricter reading: one valid action of at least 15 hours. -/
def formacaoUnica (ano : List AcaoFormacao) : Bool := ano.any fun a => formacaoValida a && decide (15 * 60 ≤ a.minutos)

/-- Two valid courses of 8 hours are enough on the first reading and not on the second. -/
theorem formacao_leituras :
    let a : AcaoFormacao := ⟨true, true, true, 480⟩
    formacaoCumprida [a, a] = true ∧ formacaoUnica [a, a] = false := by decide

/-! ## Annex 34 and 60: duties of information to the ASF -/

/-- When a duty to the ASF must be performed. -/
inductive Quando
  /-- Within the periods fixed by the law or by the ASF. -/
  | prazoFixado
  /-- Within this number of days after the event. -/
  | dias (n : Nat)
  | deImediato
  | anualmente
  /-- No period in the alínea. -/
  | semPrazo
  deriving DecidableEq

/-- Duties listed in annex 34 n.º 1. -/
inductive Dever34
  /-- a) clarifications, information and documents. -/
  | esclarecimentos
  /-- b) changes to information given before; `especial` is a distinct special period, in days, if there is one. -/
  | alteracaoInformacao (especial : Option Nat)
  /-- c) changes relevant to the conditions of access. -/
  | alteracaoCondicoesAcesso
  /-- d) change of the board members responsible for distribution. -/
  | alteracaoAdministradores
  /-- e) list of persons directly involved in distribution. -/
  | listagemPessoas
  /-- f) return of the certificate after change, suspension or cancellation of the registration. -/
  | devolverCertificado
  /-- g) intermediaries and persons used, and remuneration paid. -/
  | identificacaoERemuneracoes

/-- Source: Lei 7/2019 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Time of performance of each duty of the intermediary to the
ASF. -/
def quando34 : Dever34 → Quando
  | .esclarecimentos => .prazoFixado
  | .alteracaoInformacao e => .dias (e.getD 30)
  | .alteracaoCondicoesAcesso => .dias 30
  | .alteracaoAdministradores => .semPrazo
  | .listagemPessoas => .anualmente
  | .devolverCertificado => .deImediato
  | .identificacaoERemuneracoes => .anualmente

/-- Source: Lei 7/2019 [anexo] art. 34 n.º 1 c) (vigor 1900-01-01). Report of a change relevant to the access conditions, in time:
within 30 days of the change. -/
def emTempo34c (alteracao comunicacao : Dia) : Bool := decide (comunicacao ≤ alteracao + 30)

/-- Source: Lei 7/2019 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Report of a change to the elements relevant to the access
conditions, in time: without delay and never more than 15 days after the change. -/
def emTempo60 (semDemora : Bool) (alteracao comunicacao : Dia) : Bool :=
  semDemora && decide (comunicacao ≤ alteracao + ccEff 15)

/-- Source: Lei 7/2019 [anexo] art. 60 n.º 2 (vigor 1900-01-01). What a reported change may lead to, according to its nature. -/
inductive Consequencia60
  | alteracaoDosElementos | averbamento | suspensao | cancelamento

theorem aux_conflito (a c : Nat) :
    ((decide (c ≤ a + 30) = true ∧ ∀ s : Bool, (s && decide (c ≤ a + 14)) = false) ↔ (a + 14 < c ∧ c ≤ a + 30)) ∧
    (∀ s : Bool, (s && decide (c ≤ a + 14)) = true → decide (c ≤ a + 30) = true) := by
  constructor
  · constructor
    · rintro ⟨h1, h2⟩
      have h3 := h2 true
      simp only [Bool.true_and, decide_eq_false_iff_not] at h3
      simp only [decide_eq_true_eq] at h1
      omega
    · rintro ⟨h1, h2⟩
      refine ⟨by simpa using h2, fun s => ?_⟩
      have : decide (c ≤ a + 14) = false := by simpa using (by omega : ¬ c ≤ a + 14)
      simp [this]
  · intro s h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    simpa using (by omega : c ≤ a + 30)

/-- Finding that depends on the reading: between the end of the period of annex 60 and the 30th day,
the report of the same change is in time under annex 34 n.º 1 c) and late under annex 60; whatever
is in time under 60 is in time under 34. No defect if annex 60 prevails as the special rule. -/
theorem conflito_34_60 (a c : Dia) :
    ((emTempo34c a c = true ∧ ∀ s, emTempo60 s a c = false) ↔ (a + 14 < c ∧ c ≤ a + 30)) ∧
    (∀ s, emTempo60 s a c = true → emTempo34c a c = true) := by
  have e : ccEff 15 = 14 := by decide
  unfold emTempo34c emTempo60
  rw [e]
  exact aux_conflito a c

/-! ## Annex 35: duties of the broker -/

structure ContasCorretor where
  revisorDesignado : Bool
  aprovacaoContas : Dia
  /-- Day on which report and accounts, opinion of the supervisory body, legal certification and the other elements set by the
  ASF were all sent. -/
  envioElementos : Option Dia

/-- Source: Lei 7/2019 [anexo] art. 35 e) (vigor 1900-01-01). Broker that is a legal person: it always appoints an auditor, even
where company law does not require it, and sends the yearly documents to the ASF up to 15 days after the approval of the
accounts. -/
def deveresContas (c : ContasCorretor) : Bool :=
  c.revisorDesignado && c.envioElementos.any (· ≤ c.aprovacaoContas + ccEff 15)

structure CondutaCorretor where
  sugereMedidasPrevencao : Bool
  /-- Spread of the portfolio, under the ASF regulation. -/
  dispersaoGarantida : Bool
  analisaNumeroSuficienteDeContratos : Bool
  indicaAconselhamento : Bool
  analiseImparcialEPessoal : Bool
  /-- `none` for a natural person. -/
  contas : Option ContasCorretor

/-- Source: Lei 7/2019 [anexo] art. 35 (vigor 1900-01-01). Specific duties of the broker; the impartial and personal analysis is
required when the client is told that advice is given. -/
def deveresCorretor (c : CondutaCorretor) : Bool :=
  c.sugereMedidasPrevencao && c.dispersaoGarantida && c.analisaNumeroSuficienteDeContratos &&
  (!c.indicaAconselhamento || c.analiseImparcialEPessoal) && c.contas.all deveresContas

/-! ## Annex 48 and 49: choice, refusal and withdrawal of the intermediary -/

/-- Request of the policyholder to the insurer. -/
inductive Pedido48
  | nomear
  | dispensar
  /-- Replacement; `autorizado` says whether the new intermediary is already authorised by the insurer for those products. -/
  | substituir (autorizado : Bool)

/-- Source: Lei 7/2019 [anexo] art. 48 n.ºs 3 and 4 (vigor 1900-01-01). Minimum notice before the anniversary or renewal date: 30
days to appoint or dismiss, 60 days to replace. -/
def antecedencia48 : Pedido48 → Nat
  | .nomear | .dispensar => 30
  | .substituir _ => 60

structure Recusa48 where
  notificacao : Dia
  /-- Registered letter or other means with a written record. -/
  comRegisto : Bool

inductive Resultado48
  /-- The notice was too short for this anniversary or renewal date. -/
  | semEfeitoNestaData
  | dispensado | aceite | recusado
  deriving DecidableEq

/-- Source: Lei 7/2019 [anexo] art. 48 n.ºs 2, 5 and 7 (vigor 1900-01-01). Whether the refusal of the insurer is effective: notified
to the policyholder within 20 days of the receipt of the request, with a written record, and not against an intermediary
already authorised by the insurer, in a replacement. -/
def recusaEficaz (p : Pedido48) (rececao : Dia) (r : Recusa48) : Bool :=
  r.comRegisto && decide (r.notificacao ≤ rececao + 20) &&
  match p with
  | .nomear | .substituir false => true
  | .dispensar | .substituir true => false

/-- Source: Lei 7/2019 [anexo] art. 48 n.ºs 1 to 5 and 7 (vigor 1900-01-01). Effect of the request on the anniversary or renewal
date `data`. Without an effective refusal the intermediary is accepted. -/
def resultado48 (p : Pedido48) (comunicacao rececao data : Dia) (r : Option Recusa48) : Resultado48 :=
  if data < comunicacao + antecedencia48 p then .semEfeitoNestaData
  else match p with
    | .dispensar => .dispensado
    | _ => if r.any (recusaEficaz p rececao) then .recusado else .aceite

/-- Source: Lei 7/2019 [anexo] art. 48 n.º 6 (vigor 1900-01-01). Once the new intermediary is accepted, the insurer tells the
intermediary dismissed or replaced up to the anniversary or renewal date. -/
def informouDispensado (data informacao : Dia) : Bool := decide (informacao ≤ data)

/-- A request received within 10 days of being sent always gets its answer, or its tacit acceptance, by the date of effect; in
an appointment with minimum notice received on the 11th day, a refusal can still come after that date. -/
theorem recusa48_antes_do_efeito (p : Pedido48) (com rec data : Dia) (h : com + antecedencia48 p ≤ data)
    (hr : rec ≤ com + 10) : rec + 20 ≤ data := by
  have key : ∀ (com rec data : Nat), com + 30 ≤ data → rec ≤ com + 10 → rec + 20 ≤ data := by intro com rec data h hr; omega
  have key2 : ∀ (com rec data : Nat), com + 60 ≤ data → rec ≤ com + 10 → rec + 20 ≤ data := by intro com rec data h hr; omega
  cases p
  · exact key com rec data h hr
  · exact key com rec data h hr
  · exact key2 com rec data h hr

theorem recusa48_tardia : recusaEficaz .nomear 11 ⟨31, true⟩ = true ∧ resultado48 .nomear 0 11 30 none = .aceite := by
  decide

/-- Withdrawal of the intermediary from a contract. -/
inductive Cessacao49
  /-- n.º 1: by decision of the intermediary; days of the notices to the policyholder and to the insurer. -/
  | unilateral (aoTomador aSeguradora : Dia)
  /-- n.º 2: with the express written agreement of the policyholder. -/
  | acordo (escritoExpresso : Bool)

/-- Source: Lei 7/2019 [anexo] art. 49 n.ºs 1 and 2 (vigor 1900-01-01). Whether the intermediary may cease on day `data`: on the
anniversary or renewal date, with 60 days' notice to both the policyholder and the insurer, or at any time with the
written agreement of the policyholder. -/
def podeCessar (dataAniversaria data : Dia) : Cessacao49 → Bool
  | .unilateral t s => decide (data = dataAniversaria ∧ t + 60 ≤ data ∧ s + 60 ≤ data)
  | .acordo e => e

/-- Source: Lei 7/2019 [anexo] art. 49 n.º 3 (vigor 1900-01-01). The agreement of n.º 2 is communicated to the insurer at least 30
days before the cessation. -/
def acordoComunicado (comunicacao data : Dia) : Bool := decide (comunicacao + 30 ≤ data)

/-! ## Annex 53 and 54: transfer of portfolios -/

structure Transmissao53 where
  contratoEscrito : Bool
  /-- The transferee is authorised to distribute the contracts transferred. -/
  transmissarioAutorizado : Bool
  /-- Written notice to the insurer, with transferee, intended date of effect and contracts. -/
  comunicacaoCompleta : Bool
  rececaoSeguradora : Dia
  /-- Day on which the insurer communicated a refusal to the transferor. -/
  recusaSeguradora : Option Dia
  recusaFundamentada : Bool

/-- Source: Lei 7/2019 [anexo] art. 53 n.º 3 (vigor 1900-01-01). The insurer refuses the transferee within 20 days of the receipt
of the notice. -/
def seguradoraRecusou (t : Transmissao53) : Bool := t.recusaSeguradora.any (· ≤ t.rececaoSeguradora + 20)

/-- Source: Lei 7/2019 [anexo] art. 53 n.º 4 (vigor 1900-01-01). An insurer that refuses without adequate grounds has the burden of
proposing to the transferor to acquire the portfolio. -/
def onusDeAquisicao (t : Transmissao53) : Bool := seguradoraRecusou t && !t.recusaFundamentada

/-- Source: Lei 7/2019 [anexo] art. 53 n.ºs 1, 2, 3 and 5 (vigor 1900-01-01). Whether the transferor may go on and give the
policyholders the written notice of n.º 5. -/
def transmissaoProssegue (t : Transmissao53) : Bool :=
  t.contratoEscrito && t.transmissarioAutorizado && t.comunicacaoCompleta && !seguradoraRecusou t

/-- Source: Lei 7/2019 [anexo] art. 53 n.º 6 (vigor 1900-01-01). Policyholder: written refusal of the transferee, addressed to the
transferor, within 30 days of the receipt of the notice. -/
def tomadorRecusou (rececaoAviso : Dia) (recusaEscrita : Option Dia) : Bool := recusaEscrita.any (· ≤ rececaoAviso + 30)

/-- Source: Lei 7/2019 [anexo] art. 53 n.ºs 3 and 6 (vigor 1900-01-01). Whether the transferee becomes the intermediary of a given
contract. -/
def transmissarioIntervem (t : Transmissao53) (rececaoAviso : Dia) (recusaEscrita : Option Dia) : Bool :=
  transmissaoProssegue t && !tomadorRecusou rececaoAviso recusaEscrita

/-- Source: Lei 7/2019 [anexo] art. 53 n.º 7 (vigor 1900-01-01). Last day for the transferor to tell the insurer of the notice to the
policyholder and of any refusal: 10 days after the end of the 30-day period. -/
def limiteInformarSeguradora (rececaoAviso : Dia) : Dia := rececaoAviso + 30 + 10

/-- Source: Lei 7/2019 [anexo] art. 53 n.º 8, art. 54 n.º 3 (vigor 1900-01-01). Date of effect of the transfer for each contract: the one
agreed in the transfer contract or, failing that, the anniversary or renewal date of the insurance contract. -/
def efeitosTransmissao (fixada : Option Dia) (dataAniversaria : Dia) : Dia := fixada.getD dataAniversaria

/-- Source: Lei 7/2019 [anexo] art. 54 n.ºs 1 and 2 (vigor 1900-01-01). Transfer to an insurer: written contract, the insurer is a
party to every contract transferred, and written notice from the insurer to the policyholder at least 60 days before
the transfer, saying that there will be no intermediary and that another can be chosen. -/
def transmissaoParaSeguradora (contratoEscrito parteEmTodos avisoEscritoCompleto : Bool) (aviso efeitos : Dia) : Bool :=
  contratoEscrito && parteEmTodos && avisoEscritoCompleto && decide (aviso + 60 ≤ efeitos)

/-! ## Annex 55: end of the contract with the insurer -/

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 1 (vigor 1900-01-01). The insurance contracts become direct, and the insurer tells the
policyholders within five days of knowing of the cessation. -/
def limiteAvisoTomadores (conhecimento : Dia) : Dia := conhecimento + 5

inductive Parte
  | mediador | seguradora
  deriving DecidableEq

/-- How the contract with the insurer ended. -/
inductive Fim55
  | resolucao (por : Parte) (justaCausa : Bool)
  /-- The intermediary assigned the contractual position, with or without the agreement of the insurer. -/
  | cessaoPosicao (acordoSeguradora : Bool)
  | morteDoMediador
  | outro

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 5 (vigor 1900-01-01). Cases in which no client indemnity is due: termination by the
intermediary without just cause or by the insurer with just cause, and assignment agreed by the insurer. -/
def semIndemnizacao : Fim55 → Bool
  | .resolucao .mediador jc => !jc
  | .resolucao .seguradora jc => jc
  | .cessaoPosicao ac => ac
  | .morteDoMediador | .outro => false

/-- Source: Lei 7/2019 [anexo] art. 55 n.ºs 2 and 5 (vigor 1900-01-01). Right to the client indemnity: new clients, or a substantial
increase in business with existing ones, and benefit for the insurer after the end of the contract. -/
def direitoIndemnizacao (novosClientes aumentoSubstancial seguradoraBeneficia : Bool) (f : Fim55) : Bool :=
  (novosClientes || aumentoSubstancial) && seguradoraBeneficia && !semIndemnizacao f

inductive Titular55
  | mediador | herdeirosOuLegatarios

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 3 (vigor 1900-01-01). Who may claim the indemnity. -/
def titularIndemnizacao : Fim55 → Titular55
  | .morteDoMediador => .herdeirosOuLegatarios
  | _ => .mediador

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 6 (vigor 1900-01-01). The party that ends the contract proves the just cause. -/
def onusJustaCausa (quemFazCessar : Parte) : Parte := quemFazCessar

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 4 (vigor 1900-01-01). Months over which the yearly average is taken: the last five years,
or the life of the contract if shorter. -/
def mesesReferencia (duracaoMeses : Nat) : Nat := min 60 duracaoMeses

/-- Source: Lei 7/2019 [anexo] art. 55 n.º 4 (vigor 1900-01-01). The indemnity `ind`, set in equity, is not less than twice the yearly
average pay: `ind ≥ 2 × 12 × total / months`, where `total` is the pay received in the reference months. Exact. -/
def respeitaMinimo55 (duracaoMeses : Nat) (total ind : Cents) : Bool :=
  decide (24 * total ≤ ind * (mesesReferencia duracaoMeses : Int))

theorem aux_minimo55 (m : Nat) (total : Int) (hm : 0 < m) (ht : 0 < total) :
    (m < 24 ↔ ∀ ind : Int, 24 * total ≤ ind * ((min 60 m : Nat) : Int) → total < ind) := by
  constructor
  · intro h ind hi
    have e : ((min 60 m : Nat) : Int) = m := by omega
    rw [e] at hi
    apply Int.lt_of_not_ge
    intro hle
    have h1 : ind * (m : Int) ≤ total * m := Int.mul_le_mul_of_nonneg_right hle (by omega)
    have h2 : total * (m : Int) < total * 24 := Int.mul_lt_mul_of_pos_left (by omega) ht
    omega
  · intro h
    apply Nat.lt_of_not_ge
    intro hge
    have h1 : total * 24 ≤ total * ((min 60 m : Nat) : Int) :=
      Int.mul_le_mul_of_nonneg_left (by omega) (Int.le_of_lt ht)
    have := h total (by omega)
    omega

/-- For a contract of less than two years, every indemnity that respects the minimum exceeds all that the intermediary earned;
from two years on, an indemnity equal to the pay of the reference period is always enough. -/
theorem minimo55_excede_ganho (m : Nat) (total : Cents) (hm : 0 < m) (ht : 0 < total) :
    (m < 24 ↔ ∀ ind, respeitaMinimo55 m total ind = true → total < ind) := by
  have := aux_minimo55 m total hm ht
  unfold respeitaMinimo55 mesesReferencia
  simp only [decide_eq_true_eq]
  exact this

end Law.Acts.Lei_7_2019.P001
