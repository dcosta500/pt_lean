import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes

/-!
# Lei 7/2009 (approving law, arts. 8, 9, 13) and Código do Trabalho: posting, presumption of employment, personal data, parenthood, minors, disability, working students, carers

## Articles formalized
Approving law ([decreto]): 8 (revision of statutes of existing associations), 9 (associations that did not publish the
identity of their board), 13 (parental and adoption leave for situations in progress).
Code ([anexo]): 7 and 8 (posted workers), 10-A (economically dependent self-employed), 12 and 12-A (presumption of an
employment contract, general and digital platforms), 18 and 21 (biometric data, remote surveillance), 32 (recruitment
records), 35 and 36 (parenthood rights and definitions), 37 and 37-A (clinical risk, birth outside the island), 48
(breastfeeding or feeding procedure), 65 (effects of absences), 72 (health examinations of minors), 87 (disability or
chronic illness), 89, 92, 94 and 95 (working students), 101-B (carer's leave).

## Modelling choices and readings
* Periods in days use day numbers (`Date.toDays`), last day = trigger + n; "com a antecedência de n dias" is
  `informacao + n ≤ inicio`. Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`). The
  general counting rules (transfer of an end falling on a closed day) are in `Law.Prazos.Counting`, not applied here.
* The date of entry into force of Lei 7/2009 is a parameter: these articles do not state it.
* Severity of a contra-ordenação is `Law.Trabalho.Contraordenacoes.Grav`; the amounts are in that module. The argument
  of each `coima…` function is the number of the paragraph infringed; `none` means that the article provides none.
* An act required "antes" or "previamente" must be on an earlier day; one allowed "após" may be on the same day.
* Judgment is input: "situação a que se refere o artigo 6.º", "exigências imperiosas", "efectiva autonomia", "urgência
  comprovada pelo médico", "logo que possível", "necessários, adequados e proporcionais", etc.
* CT 12 and 12-A, "algumas das seguintes características": the plural is read as at least two.
* CT 7 n.º 2 b): "oito dias no período de um ano" is a total of days, given as input.
* CT 32: the text does not say from when the five years run; the starting date is a parameter.
* CT 35 n.º 2: the restriction to "trabalhadores progenitores que não estejam impedidos" is applied only to
  progenitors. Read literally it would also exclude every non-progenitor, e.g. the grandparent of n.º 1 m).
* CT 65 n.º 3: "licença parental em qualquer modalidade" means the modalities of CT 39; the "licença parental
  complementar" is a separate item in n.º 1 f) and in n.º 4.
* CT 89 n.º 1: the six-month minimum is applied to the vocational course and to the youth programme.
* CT 94 n.º 5: it is not clear whether "por período não inferior a um mês" qualifies all the leaves listed or only the
  last one. Both readings are encoded; `justificacao94_leituras` gives the exact cases where they differ.
* CT 95 n.º 4: the Code does not say in which school year the rights "cessaram" when the student fails in year y. If it
  is y itself, the return in "the following school year" leaves no year without the rights (`retoma95_sem_intervalo`);
  if it is y+1, exactly one (`retoma95_um_ano`).
* CT 10 n.º 1 makes the negotiated collective instruments of the sector applicable to dependent self-employed workers;
  CT 10-A n.º 2 c) has the special legislation require more than 60 days, matching functions and a choice.
  `irct_10_vs_10A` gives the cases where the two differ. Read as the special rule prevailing, not as a finding.

## Findings
* `remissao456_desajustada`: art. 9 n.º 3 of the approving law applies "os n.os 1 a 3 e 7 do artigo 456.º" of the Code
  to judicial extinction. In the current text of CT 456 (vigor 2019-10-01) n.º 7 is about the judgment annulling a
  voluntary *deliberação de extinção*, which cannot occur in a judicial extinction, while the paragraphs that do apply
  to it, n.º 4 (cancellation of the registration and notice) and n.º 8 (date of effect), are not cited. Depends on
  reading the reference as made to the current numbering, and as covering the extinctions of art. 9 itself: n.º 3 says
  "nos termos do artigo anterior", which literally is art. 8, where CT 447 n.º 9 already leads to CT 456 n.º 4. CT 456
  may also still apply to these extinctions directly.
* `art95_2_sem_ambito`: CT 89 n.º 2 makes keeping the status depend on "aproveitamento escolar no ano lectivo
  anterior"; CT 95 n.º 2 ends the "restantes direitos" only after two consecutive or three interpolated failures. Taken
  literally, the status is already lost whenever CT 95 n.º 2 is triggered, and after one isolated failure the status is
  lost although the remaining rights have not ceased (`status89_vs_95`). Depends on the literal reading of 89 n.º 2; the
  conflict disappears if CT 95 is taken as the rule that says what follows from the lack of "aproveitamento".

## Left out
The content of provisions only referred to (CT 447, 456, 497, 514, CSC 78, 79, 481 ff.), CT 10-A n.º 2 a) (supervision by
committees and unions under CT 423 and 443), CT 12-A n.º 9 (which rules of the Code are compatible with the activity),
CT 72 n.º 2 (special legislation on prohibited work), and the non-exhaustive lists of examples in CT 7 n.º 3 and 12-A.
-/

namespace Law.Acts.Lei_7_2009.P001

open Law.Prazos (addMonths addC)
open Law.Trabalho.Contraordenacoes (Grav)

/-- Last day on which information can be given `n` days before `inicio`: given on time, or, where the law allows it
for proven urgency, "logo que possível". -/
def avisoOk (n informacao inicio : Nat) (urgenciaComprovada logoQuePossivel : Bool) : Bool :=
  decide (informacao + n ≤ inicio) || (urgenciaComprovada && logoQuePossivel)

/-! ## Approving law, art. 8 — statutes of existing associations -/

/-- Source: Lei 7/2009 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Non-conforming statutes in force when the law enters into
force (unions, employers' associations, workers' committees and coordinating committees) must be revised in 3 years. -/
def fimRevisaoEstatutos (entradaEmVigor : Date) : Date := addMonths entradaEmVigor 36

/-- What follows the appreciation of statutes not revised within the three years. -/
inductive Seguimento8
  /-- No provision contrary to the law: art. 8 gives no further step. -/
  | nenhum
  /-- The 180 days after the notification are running. -/
  | aguardaAlteracao
  /-- n.º 3: the statutes were altered; CT 447 n.ºs 3 to 6, 8 and 9 apply. -/
  | regimeDoArt447
  /-- n.º 4: the appreciation is sent to the Ministério Público for CT 447 n.ºs 8 and 9 (extinction or nullity). -/
  | remessaAoMP
  deriving DecidableEq

/-- Source: Lei 7/2009 [decreto] art. 8 n.ºs 2, 3 and 4 (vigor 1900-01-01). After the three years, the service
appreciates the statutes not revised; if there are contrary provisions it notifies the body to alter them in 180 days.
An alteration within the 180 days, or later but before the file is sent to the Ministério Público, opens the CT 447
procedure; otherwise the file is sent. `alteracao` and `remessa` are events that have already happened by `hoje`. -/
def seguimento8 (disposicoesContrarias : Bool) (notificacao hoje : Nat) (alteracao remessa : Option Nat) :
    Seguimento8 :=
  if !disposicoesContrarias then .nenhum
  else match alteracao, remessa with
    | some a, some r => if a ≤ notificacao + 180 || a < r then .regimeDoArt447 else .remessaAoMP
    | some _, none => .regimeDoArt447
    | none, _ => if hoje ≤ notificacao + 180 then .aguardaAlteracao else .remessaAoMP

/-- Source: Lei 7/2009 [decreto] art. 8 n.º 5 (vigor 1900-01-01). When the appreciation of the *alteration* finds nothing
contrary to the law, the file goes to the Ministério Público under CT 447 n.º 4 b) (`true`); otherwise CT 447 n.º 5
applies through n.º 3 (new notification, `false`). -/
def remessaDaAlteracao (alteracaoContrariaALei : Bool) : Bool := !alteracaoContrariaALei

/-- Source: Lei 7/2009 [decreto] art. 8 n.º 6 (vigor 1900-01-01). In a pending court case for the extinction of the body
or the nullity of statute rules for non-conformity with the law, a body of n.º 1 may ask for a stay of six months and
file the altered statutes within the same period. Gives the last day, `none` if no such case is pending or no request. -/
def fimSuspensaoInstancia (processoDeExtincaoOuNulidade requerida : Bool) (inicioSuspensao : Date) : Option Date :=
  if processoDeExtincaoOuNulidade && requerida then some (addMonths inicioSuspensao 6) else none

/-- An alteration made after the 180 days still avoids the n.º 4 referral exactly when it precedes the referral. -/
theorem alteracao_tardia (n h a r : Nat) (ht : n + 180 < a) :
    seguimento8 true n h (some a) (some r) = .regimeDoArt447 ↔ a < r := by
  have h1 : ¬ a ≤ n + 180 := by omega
  by_cases h2 : a < r <;> simp [seguimento8, h1, h2]

/-! ## Approving law, art. 9 — associations without published board -/

inductive Entidade
  | associacaoSindical | associacaoEmpregadores | comissaoTrabalhadores | comissaoCoordenadora
  deriving DecidableEq

/-- Source: Lei 7/2009 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Unions and employers' associations that did not
request publication of the identity of the board in the last six years are covered. `ultimoPedido` is the last request
before the entry into force (`none`: never). -/
def abrangida9 (e : Entidade) (ultimoPedido : Option Date) (entradaEmVigor : Date) : Bool :=
  (e == .associacaoSindical || e == .associacaoEmpregadores) &&
  match ultimoPedido with
  | none => true
  | some d => decide (addMonths d 72 < entradaEmVigor)

/-- Source: Lei 7/2009 [decreto] art. 9 n.ºs 1 and 2 (vigor 1900-01-01). A covered association has 12 months from the
entry into force to request the publication; after that, without a request, the ministry informs the Ministério Público
so that it seeks the judicial extinction. -/
def comunicaExtincaoAoMP (e : Entidade) (ultimoPedido : Option Date) (entradaEmVigor : Date)
    (novoPedido : Option Date) (hoje : Date) : Bool :=
  let limite := addMonths entradaEmVigor 12
  abrangida9 e ultimoPedido entradaEmVigor && decide (limite < hoje) &&
  match novoPedido with
  | none => true
  | some d => decide (limite < d)

/-- The paragraphs of CT 456. -/
inductive Num456 | n1 | n2 | n3 | n4 | n5 | n6 | n7 | n8
  deriving DecidableEq

/-- Source: Lei 7/2009 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Paragraphs of CT 456 declared applicable to the
judicial extinction: "n.os 1 a 3 e 7". -/
def citado9n3 : Num456 → Bool
  | .n1 | .n2 | .n3 | .n7 => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 456 (vigor 2019-10-01). Paragraphs whose content can operate in a *judicial*
extinction: request by the Ministério Público (1), communication by the court (2) with the list of members (3),
cancellation of the registration and notice (4), date of effect (8). N.ºs 5, 6 and 7 deal with the legality of the
deliberation of the general meeting that decides a voluntary extinction. -/
def operaNaExtincaoJudicial : Num456 → Bool
  | .n5 | .n6 | .n7 => false
  | _ => true

/-- **Finding**: the reference in art. 9 n.º 3 does not fit the current CT 456: the only cited paragraph that cannot
operate in a judicial extinction is n.º 7, and the paragraphs that operate but are not cited are exactly n.ºs 4 and 8. -/
theorem remissao456_desajustada (n : Num456) :
    (citado9n3 n = true ∧ operaNaExtincaoJudicial n = false ↔ n = .n7) ∧
    (citado9n3 n = false ∧ operaNaExtincaoJudicial n = true ↔ n = .n4 ∨ n = .n8) := by
  cases n <;> decide

/-! ## Approving law, art. 13 — leave in progress -/

/-- Leaves of the new Code: CT 39 a) to d) and CT 44. -/
inductive LicencaNova
  | inicial | exclusivaMae | peloPaiPorImpossibilidadeDaMae | exclusivaPai | adocao
  deriving DecidableEq

/-- Source: Lei 7/2009 [decreto] art. 13 n.º 1 (vigor 1900-01-01). New leaves extended to workers already on leave: CT 39
a), b) and c) and CT 44, not the father's exclusive leave of CT 39 d). -/
def extensivelASituacoesEmCurso : LicencaNova → Bool
  | .exclusivaPai => false
  | _ => true

/-- Source: Lei 7/2009 [decreto] art. 13 n.ºs 1 and 2 (vigor 1900-01-01). Days of the new leave still available to a
worker who is on maternity, paternity or adoption leave under the former legislation. Days already taken count. The
worker must inform the employer within 15 days of the entry into force (`vigorProtecaoSocial`) of the legislation on
social protection in parenthood, by the procedures of the articles on each leave; "para efeito do disposto no número
anterior" is read as a condition. `none`: the new leave does not apply. -/
def restanteLicencaEmCurso (l : LicencaNova) (emGozoPeloRegimeAnterior : Bool) (duracaoNova diasGozados : Nat)
    (vigorProtecaoSocial informacao : Nat) : Option Nat :=
  if extensivelASituacoesEmCurso l && emGozoPeloRegimeAnterior && decide (informacao ≤ vigorProtecaoSocial + 15)
  then some (duracaoNova - diasGozados) else none

/-! ## CT 7 and 8 — posted workers -/

/-- The matters of CT 7 n.º 1 a) to l). -/
inductive Condicao7
  | segurancaNoEmprego | duracaoMaxima | descanso | ferias | retribuicaoMinimaESuplementar | cedenciaTempTrabalho
  | cedenciaOcasional | segurancaESaude | parentalidade | menores | igualdade
  deriving DecidableEq

/-- Facts of a posting for assembly or installation, CT 7 n.ºs 2 b) and 3. -/
structure Montagem where
  trabalhadorQualificado : Bool
  /-- Posted by the undertaking that supplies the goods. -/
  porFornecedorDoBem : Bool
  /-- Initial assembly or installation, indispensable for the goods to work. -/
  inicialEIndispensavel : Bool
  integradaNoContratoDeFornecimento : Bool
  /-- Days of the posting within a period of one year. -/
  diasNumAno : Nat
  /-- Construction activities of n.º 3. -/
  actividadeDeConstrucao : Bool

/-- Source: Lei 7/2009 [anexo] art. 7 n.ºs 2 b) and 3 (vigor 1900-01-01). Exempt short assembly posting: at most eight
days in one year, and never in construction activities. -/
def montagemIsenta (m : Montagem) : Bool :=
  m.trabalhadorQualificado && m.porFornecedorDoBem && m.inicialEIndispensavel &&
  m.integradaNoContratoDeFornecimento && decide (m.diasNumAno ≤ 8) && !m.actividadeDeConstrucao

/-- Source: Lei 7/2009 [anexo] art. 7 n.ºs 1 and 2 b) (vigor 1900-01-01). Whether the posted worker is entitled to the
conditions of the law and of generally applicable collective regulation on matter `c`. The exemption removes only
holidays, minimum pay and overtime pay. -/
def temDireito7 (m : Montagem) (c : Condicao7) : Bool :=
  !(montagemIsenta m && (c == .ferias || c == .retribuicaoMinimaESuplementar))

/-- Source: Lei 7/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). "Sem prejuízo de regime mais favorável constante de lei ou
contrato de trabalho": for a quantity where more is better, the higher of the two values is due. -/
def valorDevido7 (minimoAplicavel doContratoOuOutraLei : Int) : Int := max minimoAplicavel doContratoOuOutraLei

/-- Source: Lei 7/2009 [anexo] art. 7 n.º 2 a) (vigor 1900-01-01). Amount compared with the minimum pay: it includes the
allowances paid because of the posting, except those that reimburse expenses made (travel, lodging, meals). -/
def retribuicaoRelevante7 (base abonosDoDestacamento reembolsoDeDespesas : Cents) : Cents :=
  base + (abonosDoDestacamento - reembolsoDeDespesas)

/-- Crossing from eight to nine days in the year restores holidays, minimum pay and overtime pay; every other matter is
due in all cases. -/
theorem isencao7_so_oito_dias (m : Montagem) (c : Condicao7) (h : temDireito7 m c = false) :
    m.diasNumAno ≤ 8 ∧ m.actividadeDeConstrucao = false ∧ (c = .ferias ∨ c = .retribuicaoMinimaESuplementar) := by
  cases c <;> simp [temDireito7, montagemIsenta] at h ⊢ <;> exact ⟨h.1.2, h.2⟩

/-- Source: Lei 7/2009 [anexo] art. 8 n.º 1 (vigor 1900-01-01). A worker hired by an undertaking established in Portugal,
working in another State in a situation of CT 6, is entitled to the conditions of CT 7, without prejudice to a more
favourable applicable law or contract (`valorDevido7`). -/
def temDireito8 (empresaEstabelecidaEmPortugal situacaoDoArt6 : Bool) (m : Montagem) (c : Condicao7) : Bool :=
  empresaEstabelecidaEmPortugal && situacaoDoArt6 && temDireito7 m c

/-- The content of the communication of CT 8 n.º 2. -/
structure Comunicacao8 where
  dia : Nat
  identidadeDosTrabalhadores : Bool
  utilizador : Bool
  localDeTrabalho : Bool
  inicioETermoPrevisiveis : Bool

/-- Source: Lei 7/2009 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The employer informs the labour inspectorate five days
before the posting abroad, with all the listed elements. -/
def comunicacao8Ok (c : Comunicacao8) (inicioDeslocacao : Nat) : Bool :=
  decide (c.dia + 5 ≤ inicioDeslocacao) && c.identidadeDosTrabalhadores && c.utilizador && c.localDeTrabalho &&
  c.inicioETermoPrevisiveis

/-- Source: Lei 7/2009 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Only the breach of n.º 2 is a (serious) contra-ordenação. -/
def coima8 : Nat → Option Grav
  | 2 => some .grave
  | _ => none

/-! ## CT 10-A — economically dependent self-employed workers -/

inductive Direito10A
  | representacao | negociacaoDeIRCTEspecifico | aplicacaoDeIRCTExistente | extensaoOuCondicoesMinimas
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 10-A n.º 1 (vigor 1900-01-01). The four collective rights belong to every person in
economic dependence under CT 10; negotiation is done through unions, so it also needs one. -/
def direito10A (dependenciaEconomica atravesDeAssociacaoSindical : Bool) : Direito10A → Bool
  | .negociacaoDeIRCTEspecifico => dependenciaEconomica && atravesDeAssociacaoSindical
  | _ => dependenciaEconomica

/-- Source: Lei 7/2009 [anexo] art. 10-A n.º 2 b) (vigor 1900-01-01). What the special legislation must ensure for an
agreement negotiated specifically for these workers: respect for CT 476 ff. and prior consultation of the
representative associations of self-employed workers of the sector. -/
def convencaoEspecificaOk (respeitaArts476ss consultaPrevia : Bool) : Bool := respeitaArts476ss && consultaPrevia

/-- Source: Lei 7/2009 [anexo] art. 10-A n.º 2 c) (vigor 1900-01-01). What the special legislation must ensure for the
application of existing collective instruments: functions matching the corporate object of the undertaking, for more
than 60 days, and the worker's choice (CT 497 with adaptations). -/
def irctExistente10A (dependenciaEconomica funcoesDoObjetoSocial : Bool) (dias : Nat) (escolheu : Bool) : Bool :=
  dependenciaEconomica && funcoesDoObjetoSocial && decide (60 < dias) && escolheu

/-- Source: Lei 7/2009 [anexo] art. 10 n.º 1 (vigor 2023-05-01). The negotiated collective instruments in force in the same
activity, professional and geographical sector "são aplicáveis" when there is economic dependence. -/
def irct10 (dependenciaEconomica mesmoAmbito : Bool) : Bool := dependenciaEconomica && mesmoAmbito

/-- An instrument of the same sector applies under CT 10 n.º 1 but not under the conditions of CT 10-A n.º 2 c) exactly
when the functions do not match the corporate object, or at most 60 days have passed, or there was no choice. -/
theorem irct_10_vs_10A (f e : Bool) (d : Nat) :
    (irct10 true true = true ∧ irctExistente10A true f d e = false) ↔ (f = false ∨ d ≤ 60 ∨ e = false) := by
  by_cases h : d ≤ 60 <;> cases f <;> cases e <;> simp [irct10, irctExistente10A, h] <;> omega

/-! ## CT 12 and 12-A — presumption of an employment contract -/

/-- Number of characteristics present. -/
def verificadas (l : List Bool) : Nat := l.count true

/-- The characteristics of CT 12 n.º 1 a) to e). -/
structure Indicios12 where
  localDoBeneficiario : Bool
  equipamentosDoBeneficiario : Bool
  horarioDeterminadoPeloBeneficiario : Bool
  quantiaCertaPeriodica : Bool
  funcoesDeDireccaoOuChefia : Bool

/-- Source: Lei 7/2009 [anexo] art. 12 n.º 1 (vigor 2023-05-01). The contract is presumed when "algumas" of the five
characteristics are present (at least two). -/
def presume12 (i : Indicios12) : Bool :=
  decide (2 ≤ verificadas [i.localDoBeneficiario, i.equipamentosDoBeneficiario, i.horarioDeterminadoPeloBeneficiario,
    i.quantiaCertaPeriodica, i.funcoesDeDireccaoOuChefia])

/-- Source: Lei 7/2009 [anexo] art. 12 n.º 2 (vigor 2023-05-01). Very serious contra-ordenação of the employer: activity
apparently autonomous, in conditions characteristic of an employment contract, that may harm the worker or the State. -/
def coima12 (aparentementeAutonoma condicoesDeContratoDeTrabalho podeCausarPrejuizo : Bool) : Option Grav :=
  if aparentementeAutonoma && condicoesDeContratoDeTrabalho && podeCausarPrejuizo then some .mg else none

/-- Maximum duration, in months, of the two additional sanctions: loss of public support and of access to tenders. -/
structure SancoesAcessorias where
  privacaoDeApoiosAte : Nat
  privacaoDeConcursosAte : Nat
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 12 n.º 3 (vigor 2023-05-01). On recidivism both sanctions "são aplicadas", each for up
to two years. -/
def sancoes12 (reincidencia : Bool) : Option SancoesAcessorias := if reincidencia then some ⟨24, 24⟩ else none

inductive Responsavel12
  | empregador
  /-- Company in a relation of reciprocal holdings, control or group with the employer. -/
  | sociedadeEmRelacao (condicoesDoArt334 : Bool)
  | gerenteAdministradorOuDirector (condicoesDoArt335n2 : Bool)

/-- Source: Lei 7/2009 [anexo] art. 12 n.º 4 (vigor 2023-05-01). Joint and several liability for the coima: the employer
always; related companies and managers "nas condições a que se referem o artigo 334.º e o n.º 2 do artigo 335.º". -/
def responde12 : Responsavel12 → Bool
  | .empregador => true
  | .sociedadeEmRelacao c => c
  | .gerenteAdministradorOuDirector c => c

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 2 (vigor 1900-01-01). Digital platform: a legal person providing services at a
distance by electronic means, at the request of users, that necessarily involve organising work done by individuals for
payment, under the terms of its own business model and brand; whether the work is online or on site is irrelevant. -/
def plataformaDigital (pessoaColectiva aDistanciaPorMeiosEletronicos aPedidoDeUtilizadores
    organizaTrabalhoPagoDeIndividuos modeloEMarcaProprios : Bool) : Bool :=
  pessoaColectiva && aDistanciaPorMeiosEletronicos && aPedidoDeUtilizadores && organizaTrabalhoPagoDeIndividuos &&
  modeloEMarcaProprios

/-- The characteristics of CT 12-A n.º 1 a) to f). -/
structure Indicios12A where
  fixaRetribuicaoOuLimites : Bool
  poderDeDirecaoERegras : Bool
  controlaOuVerificaQualidade : Bool
  restringeAutonomia : Bool
  poderesLaboraisOuDisciplinar : Bool
  equipamentosDaPlataformaOuLocados : Bool

/-- Source: Lei 7/2009 [anexo] art. 12-A n.ºs 1, 3, 6 and 12 (vigor 1900-01-01). The contract is presumed when "algumas" of the
six characteristics are present (at least two), in the relation with a digital platform, or with its intermediary when the
platform invokes n.º 5 or the worker claims to be employed by the intermediary. The name given to the relation is not an
input (n.º 3), and neither is special sector legislation such as the one on ride-hailing (n.º 12). -/
def presume12A (comPlataforma comIntermediario plataformaInvocaIntermediario prestadorAlegaIntermediario : Bool)
    (i : Indicios12A) : Bool :=
  (comPlataforma || (comIntermediario && (plataformaInvocaIntermediario || prestadorAlegaIntermediario))) &&
  decide (2 ≤ verificadas [i.fixaRetribuicaoOuLimites, i.poderDeDirecaoERegras, i.controlaOuVerificaQualidade,
    i.restringeAutonomia, i.poderesLaboraisOuDisciplinar, i.equipamentosDaPlataformaOuLocados])

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 4 (vigor 1900-01-01). The presumption may be rebutted "nos termos gerais", in
particular by proof of effective autonomy, without control, direction or disciplinary power of the hirer. -/
def contratoReconhecido12A (presumido provaEfetivaAutonomia outraProvaEmContrario : Bool) : Bool :=
  presumido && !(provaEfetivaAutonomia || outraProvaEmContrario)

/-- Who the court may hold to be the employer. -/
inductive Empregadora | plataforma | intermediario
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 12-A n.ºs 5 and 6 (vigor 1900-01-01). When an intermediary is invoked by the platform or
by the worker, the court decides which of the two is the employer; otherwise it is the platform. -/
def empregadora12A (intermediarioInvocado : Bool) (decisaoDoTribunal : Empregadora) : Empregadora :=
  if intermediarioInvocado then decisaoDoTribunal else .plataforma

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 7 (vigor 1900-01-01). The platform may not set, for workers with a direct
relation, terms less favourable than, or discriminatory compared with, those for intermediaries. -/
def termosDeAcessoOk (maisDesfavoraveisParaDiretos discriminatorios : Bool) : Bool :=
  !(maisDesfavoraveisParaDiretos || discriminatorios)

inductive Responsavel12A
  | plataforma | intermediario | gerenteAdministradorOuDiretor | sociedadeEmRelacao | terceiro
  deriving DecidableEq

inductive Divida12A
  | creditoDoTrabalhador | encargosSociais | coimaLaboral
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 8 (vigor 1900-01-01). Joint and several liability, for a contract between the
worker and the intermediary, of the platform, the intermediary, their managers and related companies, for the worker's
credits, the corresponding social charges and the labour coimas. "Relativos aos últimos três anos" is applied to all
three kinds of debt: on day `hoje` the debt may not be more than three years old. -/
def responde12A (contratoComIntermediario : Bool) (r : Responsavel12A) (_d : Divida12A) (dataDaDivida hoje : Date) :
    Bool :=
  contratoComIntermediario && r != .terceiro && decide (hoje ≤ addMonths dataDaDivida 36)

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 10 (vigor 1900-01-01). Very serious contra-ordenação of the employer, platform or
intermediary, under the same three conditions as CT 12 n.º 2. -/
def coima12A (_empregador : Empregadora) (aparentementeAutonoma condicoesDeContratoDeTrabalho podeCausarPrejuizo : Bool) :
    Option Grav :=
  if aparentementeAutonoma && condicoesDeContratoDeTrabalho && podeCausarPrejuizo then some .mg else none

/-- Source: Lei 7/2009 [anexo] art. 12-A n.º 11 (vigor 1900-01-01). On recidivism, both additional sanctions, each for up to
two years. -/
def sancoes12A (reincidencia : Bool) : Option SancoesAcessorias := if reincidencia then some ⟨24, 24⟩ else none

/-- The two lists are separate tests: with one characteristic of each, two in all, neither presumption arises. -/
theorem indicios_nao_se_somam : ∃ (i : Indicios12) (j : Indicios12A),
    verificadas [i.localDoBeneficiario, i.equipamentosDoBeneficiario, i.horarioDeterminadoPeloBeneficiario,
      i.quantiaCertaPeriodica, i.funcoesDeDireccaoOuChefia] = 1 ∧
    verificadas [j.fixaRetribuicaoOuLimites, j.poderDeDirecaoERegras, j.controlaOuVerificaQualidade,
      j.restringeAutonomia, j.poderesLaboraisOuDisciplinar, j.equipamentosDaPlataformaOuLocados] = 1 ∧
    presume12 i = false ∧ presume12A true false false false j = false :=
  ⟨⟨true, false, false, false, false⟩, ⟨true, false, false, false, false, false⟩, by decide⟩

/-! ## CT 18 and 21 — biometric data and remote surveillance -/

/-- The opinion of the workers' committee that must accompany a notification or request, as of the day it is filed. -/
structure Parecer where
  diaDaConsulta : Nat
  /-- Day on which the opinion became available, if it did. -/
  disponivel : Option Nat
  parecerJunto : Bool
  comprovativoDoPedidoJunto : Bool

/-- Common rule of CT 18 n.º 4 and 21 n.º 4: the opinion is attached, or, if it was not available 10 days after the
consultation, proof of the request. -/
def instruido (p : Parecer) (diaDoPedido : Nat) : Bool :=
  p.parecerJunto ||
  (p.comprovativoDoPedidoJunto && decide (p.diaDaConsulta + 10 ≤ diaDoPedido) &&
    match p.disponivel with
    | none => true
    | some d => decide (p.diaDaConsulta + 10 < d))

/-- Source: Lei 7/2009 [anexo] art. 18 n.ºs 1, 2 and 4 (vigor 1900-01-01). Biometric data may be processed only after
*notification* to the data protection commission, with the opinion of the workers' committee (or proof of the request),
and only data that are necessary, adequate and proportional to the aims. -/
def tratamentoBiometricoLicito (notificacao : Option Nat) (inicioTratamento : Nat) (p : Parecer)
    (necessariosAdequadosProporcionais : Bool) : Bool :=
  necessariosAdequadosProporcionais &&
  match notificacao with
  | none => false
  | some n => decide (n ≤ inicioTratamento) && instruido p n

/-- Source: Lei 7/2009 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Last day for keeping the data: the end of the period needed
for the purposes, and at the latest the transfer of the worker to another workplace or the end of the contract
(`saida`, the first of the two, if any). -/
def conservacao18Ate (fimDaNecessidade : Nat) (saida : Option Nat) : Nat :=
  match saida with
  | none => fimDaNecessidade
  | some s => min fimDaNecessidade s

/-- Source: Lei 7/2009 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Only the breach of n.º 3 (conservation) is sanctioned. -/
def coima18 : Nat → Option Grav
  | 3 => some .grave
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 21 n.ºs 1, 2 and 4 (vigor 1900-01-01). Remote surveillance needs the *authorisation* of the
data protection commission, requested with the opinion of the workers' committee (or proof of the request), which can be
given only if the means are necessary, adequate and proportional to the aims. -/
def vigilanciaLicita (pedido : Nat) (autorizacao : Option Nat) (inicioUtilizacao : Nat) (p : Parecer)
    (necessariaAdequadaProporcional : Bool) : Bool :=
  necessariaAdequadaProporcional && instruido p pedido &&
  match autorizacao with
  | none => false
  | some a => decide (a ≤ inicioUtilizacao)

/-- Source: Lei 7/2009 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Last day for keeping the data collected by remote
surveillance, same rule as CT 18 n.º 3. -/
def conservacao21Ate (fimDaNecessidade : Nat) (saida : Option Nat) : Nat :=
  match saida with
  | none => fimDaNecessidade
  | some s => min fimDaNecessidade s

/-- Source: Lei 7/2009 [anexo] art. 21 n.º 5 (vigor 1900-01-01). Only the breach of n.º 3 (conservation) is sanctioned; using the
means without the authorisation of n.º 1 is not, in this article. -/
def coima21 : Nat → Option Grav
  | 3 => some .grave
  | _ => none

/-! ## CT 32 — recruitment records -/

/-- The elements of CT 32 n.º 1 a) to g). -/
inductive Elemento32
  | convites | anuncios | candidaturasApreciacaoCurricular | candidatosEntrevistas | candidatosAguardandoIngresso
  | resultadosDeProvas | balancosSociais
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 32 n.º 1 (vigor 1900-01-01). On day `hoje`, an entity (any entity) complies if the record of
a recruitment process is kept, with all seven elements broken down by sex, or five years have passed since `inicio`. -/
def registo32Ok (inicio hoje : Date) (mantido : Bool) (constaPorSexo : Elemento32 → Bool) : Bool :=
  decide (addMonths inicio 60 < hoje) ||
  (mantido && constaPorSexo .convites && constaPorSexo .anuncios && constaPorSexo .candidaturasApreciacaoCurricular &&
    constaPorSexo .candidatosEntrevistas && constaPorSexo .candidatosAguardandoIngresso &&
    constaPorSexo .resultadosDeProvas && constaPorSexo .balancosSociais)

/-- Source: Lei 7/2009 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Any breach of the article is a minor contra-ordenação. -/
def coima32 (cumpre : Bool) : Option Grav := if cumpre then none else some .leve

/-! ## CT 35 and 36 — parenthood: rights and definitions -/

/-- The rights of CT 35 n.º 1, a) to t) in order. -/
inductive Direito35
  | licencaRiscoClinico | licencaDeslocacaoIlha | licencaInterrupcaoGravidez | licencaParental | licencaAdocao
  | dispensaDeslocacoesInterilhas | licencaParentalComplementar | dispensaSegurancaESaude | dispensaConsultaPreNatal
  | dispensaProcessosAdocaoEAcolhimento | dispensaAmamentacaoOuAleitacao | faltasAssistenciaFilho
  | faltasAssistenciaNeto | licencaAssistenciaFilho | licencaAssistenciaFilhoDeficienciaOuDoenca | tempoParcial
  | horarioFlexivel | dispensaAdaptabilidade | dispensaSuplementar | dispensaNocturno
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 35 n.ºs 1 and 2 (vigor 2023-05-01). Whether a person who meets the specific requirements of
right `_d` may exercise it. After the birth, a progenitor who is prevented from or totally inhibited from exercising
parental responsibilities loses all the rights except the 42 consecutive days of the mother's exclusive leave and the
rights relating to protection during breastfeeding. -/
def exerce35 (_d : Direito35) (aposNascimento progenitor impedidoOuInibidoTotalmente : Bool)
    (saoOs42DiasExclusivosDaMae proteccaoDuranteAmamentacao : Bool) : Bool :=
  !(aposNascimento && progenitor && impedidoOuInibidoTotalmente) || saoOs42DiasExclusivosDaMae ||
  proteccaoDuranteAmamentacao

inductive Estado36
  | gravida
  /-- `diasAposParto`: days since the birth. -/
  | puerpera (diasAposParto : Nat)
  | lactante
  deriving DecidableEq

/-- Documents given with the written information. -/
structure Informacao36 where
  porEscrito : Bool
  atestadoMedico : Bool
  certidaoDeNascimento : Bool

/-- Source: Lei 7/2009 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Definition of pregnant, puerperal (the 120 days after the birth)
and breastfeeding worker: written information to the employer with a medical certificate; a birth certificate is enough
for the puerperal worker only. -/
def conceito36 (e : Estado36) (i : Informacao36) : Bool :=
  match e with
  | .gravida => i.porEscrito && i.atestadoMedico
  | .puerpera d => decide (d ≤ 120) && i.porEscrito && (i.atestadoMedico || i.certidaoDeNascimento)
  | .lactante => i.porEscrito && i.atestadoMedico

/-- Source: Lei 7/2009 [anexo] art. 36 n.º 2 (vigor 1900-01-01). The protection also applies when the employer knows of the
situation or relevant fact. The 120 days still delimit the puerperal situation itself. -/
def regimeAplicavel36 (e : Estado36) (i : Informacao36) (empregadorTemConhecimento : Bool) : Bool :=
  conceito36 e i ||
  (empregadorTemConhecimento && match e with | .puerpera d => decide (d ≤ 120) | _ => true)

/-- Because of n.º 2, the formalities of n.º 1 never matter once the employer knows: what remains is the state and, for
the puerperal worker, the 120 days. -/
theorem conhecimento_dispensa_formalidades (e : Estado36) (i j : Informacao36) :
    regimeAplicavel36 e i true = regimeAplicavel36 e j true := by
  cases e with
  | puerpera d => by_cases h : d ≤ 120 <;> simp [regimeAplicavel36, conceito36, h]
  | _ => simp [regimeAplicavel36]

/-! ## CT 37, 37-A and 48 -/

/-- Source: Lei 7/2009 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Days of leave for clinical risk during pregnancy: the time on
medical prescription, when the risk to the mother or the unborn child prevents work and the employer does not offer
activity compatible with her condition and category. The reason for the risk is irrelevant (not an input). It does not
reduce the initial parental leave. -/
def licenca37 (gravida riscoClinicoImpeditivo empregadorDaActividadeCompativel : Bool) (diasPrescritos : Nat) : Nat :=
  if gravida && riscoClinicoImpeditivo && !empregadorDaActividadeCompativel then diasPrescritos else 0

/-- Source: Lei 7/2009 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Information to the employer with a medical certificate giving the
expected duration, 10 days before, or as soon as possible in urgency proven by the doctor. -/
def informacao37Ok (informacao inicio : Nat) (atestadoComDuracaoPrevisivel urgenciaPeloMedico logoQuePossivel : Bool) :
    Bool :=
  atestadoComDuracaoPrevisivel && avisoOk 10 informacao inicio urgenciaPeloMedico logoQuePossivel

/-- Source: Lei 7/2009 [anexo] art. 37 n.º 3 (vigor 1900-01-01). Breach of n.º 1: very serious. -/
def coima37 : Nat → Option Grav
  | 1 => some .mg
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 37-A n.º 1 (vigor 1900-01-01). Days of leave to travel to a hospital outside the island of
residence to give birth, because the island lacks technical and human resources: the time on medical prescription. It
does not reduce the initial parental leave. -/
def licenca37A (gravida deslocacaoParaPartoForaDaIlha indisponibilidadeNaIlha : Bool) (diasPrescritos : Nat) : Nat :=
  if gravida && deslocacaoParaPartoForaDaIlha && indisponibilidadeNaIlha then diasPrescritos else 0

/-- Source: Lei 7/2009 [anexo] art. 37-A n.º 2 (vigor 1900-01-01). Same information rule as CT 37 n.º 2. -/
def informacao37AOk (informacao inicio : Nat) (atestadoComDuracaoPrevisivel urgenciaPeloMedico logoQuePossivel : Bool) :
    Bool :=
  atestadoComDuracaoPrevisivel && avisoOk 10 informacao inicio urgenciaPeloMedico logoQuePossivel

/-- Source: Lei 7/2009 [anexo] art. 37-A n.º 3 (vigor 1900-01-01). Breach of n.º 1: very serious. -/
def coima37A : Nat → Option Grav
  | 1 => some .mg
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Breastfeeding: the worker informs the employer 10 days before the
start that she breastfeeds; a medical certificate is needed only if the dispensa goes beyond the child's first year.
There is no exception for urgency. -/
def procedimentoAmamentacaoOk (comunicacao inicio : Nat) (nascimento fimDispensa : Date) (atestadoMedico : Bool) : Bool :=
  decide (comunicacao + 10 ≤ inicio) && (decide (fimDispensa ≤ addMonths nascimento 12) || atestadoMedico)

/-- Facts about the other progenitor for CT 48 n.º 2 c) and d). -/
structure OutroProgenitor where
  gozaPeriodoDeDispensa : Bool
  provadaActividadeProfissional : Bool
  trabalhadorPorContaDeOutrem : Bool
  provadaInformacaoAoSeuEmpregador : Bool

/-- Source: Lei 7/2009 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Feeding (aleitação), all cumulative: information 10 days before;
document with the joint decision; declaration of the period taken by the other progenitor, if any; proof that the other
works and, if an employee, informed his or her employer. -/
def procedimentoAleitacaoOk (comunicacao inicio : Nat) (documentoDaDecisaoConjunta declaraPeriodoDoOutro : Bool)
    (o : OutroProgenitor) : Bool :=
  decide (comunicacao + 10 ≤ inicio) && documentoDaDecisaoConjunta && (!o.gozaPeriodoDeDispensa || declaraPeriodoDoOutro) &&
  o.provadaActividadeProfissional && (!o.trabalhadorPorContaDeOutrem || o.provadaInformacaoAoSeuEmpregador)

/-! ## CT 65 — effects of leaves, absences and dispensas -/

inductive Ausencia65
  -- n.º 1 a) to l)
  | riscoClinico | deslocacaoIlha | interrupcaoGravidez | parental | adocao | parentalComplementar | faltaFilho
  | faltaNeto | dispensaNocturno | dispensaSegurancaESaude | dispensaProcessosAdocao | dispensaAcompanhanteIlhas
  -- n.º 2
  | lutoGestacional | consultaPMAOuPreNatal | amamentacaoOuAleitacao
  -- n.ºs 4 and 6
  | assistenciaFilho | assistenciaFilhoDeficienciaOuDoenca
  deriving DecidableEq

/-- What CT 65 says about the time of absence. -/
inductive Efeito65
  /-- n.º 1: counts as effective work and no right is lost, except pay. -/
  | trabalhoSalvoRetribuicao
  /-- n.º 2: counts as effective work and no right is lost, pay included. -/
  | trabalhoComRetribuicao
  /-- n.º 6: rights, duties and guarantees that presuppose effective work are suspended, pay included; complementary
  medical benefits are kept. -/
  | suspensao
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 65 n.ºs 1, 2 and 6 (vigor 2023-05-01). Effect of each absence. -/
def efeito65 : Ausencia65 → Efeito65
  | .lutoGestacional | .consultaPMAOuPreNatal | .amamentacaoOuAleitacao => .trabalhoComRetribuicao
  | .assistenciaFilho | .assistenciaFilhoDeficienciaOuDoenca => .suspensao
  | _ => .trabalhoSalvoRetribuicao

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 3 (vigor 2023-05-01). Leaves that suspend holidays, do not prejudice training time
already done and postpone career tests: clinical risk, travel off the island, interruption of pregnancy, adoption and
parental leave. -/
def abrangida65n3 : Ausencia65 → Bool
  | .riscoClinico | .deslocacaoIlha | .interrupcaoGravidez | .adocao | .parental => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 3 a) (vigor 2023-05-01). Holiday days still to be taken after a leave of n.º 3, even in the
following year, when the leave starts with `gozados` of `marcados` days taken; `none`: n.º 3 does not
apply to the absence. -/
def feriasRemanescentes65 (a : Ausencia65) (marcados gozados : Nat) : Option Nat :=
  if abrangida65n3 a then some (marcados - gozados) else none

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 3 b) (vigor 2023-05-01). Training or probationary time still to be done after a leave of
n.º 3: only what was missing. -/
def formacaoEmFalta65 (a : Ausencia65) (total cumprido : Nat) : Option Nat :=
  if abrangida65n3 a then some (total - cumprido) else none

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 3 c) (vigor 2023-05-01). A career test may not be held before the end of a leave of n.º 3
in progress (`fimLicenca` is its last day). -/
def dataProva65Ok (a : Ausencia65) (fimLicenca dataProva : Nat) : Bool :=
  !abrangida65n3 a || decide (fimLicenca < dataProva)

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 4 (vigor 2023-05-01). Leaves covered by n.º 4: parental and complementary parental leave,
adoption, assistance to a child and to a child with disability, chronic or oncological illness. -/
def abrangida65n4 : Ausencia65 → Bool
  | .parental | .parentalComplementar | .adocao | .assistenciaFilho | .assistenciaFilhoDeficienciaOuDoenca => true
  | _ => false

/-- Why someone wants to suspend the leave. -/
inductive MotivoSuspensao
  | doencaDoTrabalhador (informou atestadoMedico : Bool)
  | convenienciaDoEmpregador

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 4 a) and b) (vigor 2023-05-01). Last day of a leave of n.º 4 after an event lasting `dias`
days: illness of the worker, informed and certified, suspends the leave, which goes on right after; the employer's
convenience never does. -/
def fimLicenca65 (a : Ausencia65) (fim dias : Nat) : MotivoSuspensao → Nat
  | .doencaDoTrabalhador i m => if abrangida65n4 a && i && m then fim + dias else fim
  | .convenienciaDoEmpregador => fim

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 4 c) (vigor 2023-05-01). The worker on a leave of n.º 4 keeps access to the periodic
information that the employer issues for all the workers. -/
def acedeInformacaoPeriodica65 (a : Ausencia65) (emitidaParaConjuntoDosTrabalhadores : Bool) : Bool :=
  abrangida65n4 a && emitidaParaConjuntoDosTrabalhadores

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 4 d) (vigor 2023-05-01). When the situation that gave rise to a leave of n.º 4 ends on day
`cessacao`, the leave ends and the worker must tell the employer within five days. -/
def comunicacaoCessacao65Ok (cessacao comunicacao : Nat) : Bool := decide (comunicacao ≤ cessacao + 5)

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 5 (vigor 2023-05-01). Day from which the worker has the right to resume work. Normally the
end of the leave; after the early end of n.º 4 d) (`cessacaoAntecipada`), the first vacancy in the undertaking (`vaga`, not before
the early end) or, without one, the end of the period initially planned. -/
def retoma65 (fimPrevisto : Nat) (cessacaoAntecipada : Bool) (vaga : Option Nat) : Nat :=
  if cessacaoAntecipada then
    match vaga with
    | some v => min v fimPrevisto
    | none => fimPrevisto
  else fimPrevisto

/-- Source: Lei 7/2009 [anexo] art. 65 n.º 7 (vigor 2023-05-01). Any breach of the article is a serious contra-ordenação. -/
def coima65 (cumpre : Bool) : Option Grav := if cumpre then none else some .grave

/-- Every leave of n.º 3 counts as effective work without pay (n.º 1); among the leaves of n.º 4, those that do not count as
effective work are exactly the two assistance leaves. -/
theorem efeitos65_por_numero (a : Ausencia65) :
    (abrangida65n3 a = true → efeito65 a = .trabalhoSalvoRetribuicao) ∧
    (abrangida65n4 a = true ∧ efeito65 a = .suspensao ↔
      a = .assistenciaFilho ∨ a = .assistenciaFilhoDeficienciaOuDoenca) := by
  cases a <;> decide

/-- A worker whose leave ends early waits at most until the end initially planned, and may have to wait until then. -/
theorem retoma65_limite (f : Nat) (c : Bool) (v : Option Nat) : retoma65 f c v ≤ f := by
  unfold retoma65; cases c <;> cases v <;> simp <;> omega

/-! ## CT 72 — health examinations of minors -/

/-- Source: Lei 7/2009 [anexo] art. 72 n.º 1 a) (vigor 1900-01-01). Examination certifying fitness: before the work starts, or within
15 days of the admission if this is urgent and the minor's legal representatives consent. -/
def exameAdmissaoOk (admissao inicioTrabalho exame : Nat) (urgente consentimentoRepresentantes : Bool) : Bool :=
  decide (exame < inicioTrabalho) || (urgente && consentimentoRepresentantes && decide (exame ≤ admissao + 15))

/-- Source: Lei 7/2009 [anexo] art. 72 n.º 1 b) (vigor 1900-01-01). Annual examination: on day `hoje`, not more than one year has
passed since the last one ("anual" read as from examination to examination). -/
def exameAnualOk (ultimoExame hoje : Date) : Bool := decide (hoje ≤ addMonths ultimoExame 12)

/-- Source: Lei 7/2009 [anexo] art. 72 n.º 3 (vigor 1900-01-01). Breach of n.º 1 is a serious contra-ordenação. -/
def coima72 (admissaoOk anualOk : Bool) : Option Grav := if admissaoOk && anualOk then none else some .grave

/-! ## CT 87 — disability or chronic illness -/

inductive RegimeHorario
  | normal | adaptabilidade | bancoDeHoras | horarioConcentrado
  deriving DecidableEq

/-- Work starting at minute `s` of the day (`s < 1440`) for `d > 0` minutes touches the interval from 20:00 to 7:00. -/
def tocaPeriodo20a7 (s d : Nat) : Bool := decide (s < 420) || decide (1200 < s + d)

/-- Source: Lei 7/2009 [anexo] art. 87 n.º 1 (vigor 2019-10-01). A worker with disability or chronic illness (including active
oncological illness under treatment) is released, if the work may harm health or safety at work, from working under
adaptability, hours bank or concentrated hours, and from working between 20:00 and 7:00. -/
def dispensado87 (deficienciaOuDoencaCronica podePrejudicarSaudeOuSeguranca : Bool) (r : RegimeHorario) (s d : Nat) :
    Bool :=
  deficienciaOuDoencaCronica && podePrejudicarSaudeOuSeguranca && (r != .normal || tocaPeriodo20a7 s d)

/-- Source: Lei 7/2009 [anexo] art. 87 n.º 2 (vigor 2019-10-01). The worker must have a health examination before such a schedule
starts to apply. -/
def exame87Ok (exame inicioHorario : Nat) : Bool := decide (exame < inicioHorario)

/-- Source: Lei 7/2009 [anexo] art. 87 n.º 3 (vigor 2019-10-01). Any breach of the article is a serious contra-ordenação. -/
def coima87 (cumpre : Bool) : Option Grav := if cumpre then none else some .grave

/-- `tocaPeriodo20a7` is right: for a start within the day, it holds exactly when some minute worked falls at or after 20:00,
or before 7:00, on either day. -/
theorem tocaPeriodo20a7_correcto (s d : Nat) (hs : s < 1440) (hd : 0 < d) :
    tocaPeriodo20a7 s d = true ↔ ∃ t, s ≤ t ∧ t < s + d ∧ (t < 420 ∨ (1200 ≤ t ∧ t < 1860)) := by
  simp only [tocaPeriodo20a7, Bool.or_eq_true, decide_eq_true_eq]
  constructor
  · intro h
    by_cases h1 : s < 420
    · exact ⟨s, by omega, by omega, Or.inl h1⟩
    · by_cases h2 : s < 1200
      · exact ⟨1200, by omega, by omega, Or.inr (by omega)⟩
      · exact ⟨s, by omega, by omega, Or.inr (by omega)⟩
  · rintro ⟨t, h1, h2, h3⟩; omega

/-! ## CT 89, 92, 94 and 95 — working students -/

inductive Ensino
  /-- Any level of school education. -/
  | escolar
  | posGraduacaoMestradoOuDoutoramento
  | formacaoProfissional (inicio fim : Date)
  | ocupacaoTemporariaDeJovens (inicio fim : Date)

/-- Source: Lei 7/2009 [anexo] art. 89 n.º 1 (vigor 1900-01-01). Working student: a worker attending any level of school education, a
postgraduate, master's or doctoral course in a teaching institution, or a vocational course or youth programme of six
months or more (`fim` is the first day after the course). -/
def trabalhadorEstudante (trabalhador : Bool) : Ensino → Bool
  | .escolar | .posGraduacaoMestradoOuDoutoramento => trabalhador
  | .formacaoProfissional i f | .ocupacaoTemporariaDeJovens i f => trabalhador && decide (addMonths i 6 ≤ f)

/-- Source: Lei 7/2009 [anexo] art. 89 n.º 2 (vigor 1900-01-01). The status is kept only with "aproveitamento" in the previous school
year. `anos` lists the past school years in order, `true` for a year with "aproveitamento". -/
def estatutoMantido89 (anos : List Bool) : Bool := anos.getLast? != some false

/-- Source: Lei 7/2009 [anexo] art. 92 n.º 1 (vigor 1900-01-01). The working student may fix the holiday period according to his or her
school needs, "na medida em que tal seja compatível com as exigências imperiosas do funcionamento da empresa" (read as
qualifying both this right and the interpolated days). -/
def marcaFerias92 (deAcordoComNecessidadesEscolares compativelComExigenciasImperiosas : Bool) : Bool :=
  deAcordoComNecessidadesEscolares && compativelComExigenciasImperiosas

/-- Source: Lei 7/2009 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Days of holidays that the working student may take interpolated: up to
15, under the same condition. -/
def feriasInterpoladas92 (diasPedidos : Nat) (compativelComExigenciasImperiosas : Bool) : Nat :=
  if compativelComExigenciasImperiosas then min diasPedidos 15 else 0

/-- Source: Lei 7/2009 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Working days of unpaid leave still available in the civil year, out of
10, consecutive or not. No condition about the needs of the undertaking. -/
def licencaSemRetribuicaoRestante92 (gozadosNoAnoCivil : Nat) : Nat := 10 - gozadosNoAnoCivil

/-- Source: Lei 7/2009 [anexo] art. 92 n.º 3 (vigor 1900-01-01). Breach of n.º 1 is serious, of n.º 2 minor. -/
def coima92 : Nat → Option Grav
  | 1 => some .grave
  | 2 => some .leve
  | _ => none

/-- Source: Lei 7/2009 [anexo] art. 94 n.ºs 1, 2, 3 and 6 (vigor 1900-01-01). Conditions to benefit from the rights. Before the
employer: proof of being a student and the timetable; before the school: proof of being a worker. The student must choose
the most compatible timetable available, or loses the corresponding rights, and may not cumulate the rights with other
regimes with the same aims. -/
structure Concessao94 where
  provaDeEstudante : Bool
  horarioEscolarApresentado : Bool
  provaDeTrabalhador : Bool
  escolheuHorarioMaisCompativel : Bool
  beneficiaDeRegimeComOsMesmosFins : Bool

/-- Source: Lei 7/2009 [anexo] art. 94 n.ºs 1, 3 and 6 (vigor 1900-01-01). Rights under the Code, before the employer. -/
def beneficiaPeranteEmpregador (c : Concessao94) : Bool :=
  c.provaDeEstudante && c.horarioEscolarApresentado && c.escolheuHorarioMaisCompativel &&
  !c.beneficiaDeRegimeComOsMesmosFins

/-- Source: Lei 7/2009 [anexo] art. 94 n.º 2 (vigor 1900-01-01). The status before the school needs proof, by any lawful means, of being
a worker. -/
def estatutoPeranteEstabelecimento (c : Concessao94) : Bool := c.provaDeTrabalhador

/-- Organisation of the studies in a school year. -/
inductive Percurso
  /-- Courses with transition of year or by disciplines; `aprovadas` counts disciplines passed or with progression. -/
  | porDisciplinas (transitouDeAno : Bool) (matriculadas aprovadas : Nat)
  /-- Modular or equivalent courses that define no such conditions: (modules or units, validated) for each discipline. -/
  | modular (disciplinas : List (Nat × Nat))

/-- Source: Lei 7/2009 [anexo] art. 94 n.º 4 (vigor 1900-01-01). "Aproveitamento escolar": transition of year, or approval or
progression in at least half of the disciplines enrolled in; in modular courses, half of the modules or units of *each*
discipline. -/
def aproveitamento94n4 : Percurso → Bool
  | .porDisciplinas t m a => t || decide (0 < m ∧ m ≤ 2 * a)
  | .modular ds => !ds.isEmpty && ds.all (fun d => decide (d.1 ≤ 2 * d.2))

inductive Licenca94
  | deslocacaoIlha | parentalInicial | adocao | parentalComplementar
  deriving DecidableEq

/-- The causes of CT 94 n.º 5. `fim` is the first day after the leave. -/
inductive Causa94
  | acidenteDeTrabalhoOuDoencaProfissional | doencaProlongada | licencaRiscoClinico
  | licencaGozada (l : Licenca94) (inicio fim : Date)

/-- To which leaves the words "por período não inferior a um mês" apply. -/
inductive Leitura94 | todasAsLicencas | soComplementar
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 94 n.º 5 (vigor 1900-01-01). Causes that excuse the lack of "aproveitamento", under each reading of
the one-month minimum. -/
def causaJustifica94 (l94 : Leitura94) : Causa94 → Bool
  | .licencaGozada l i f =>
    decide (addMonths i 1 ≤ f) || (l94 == .soComplementar && l != .parentalComplementar)
  | _ => true

/-- Source: Lei 7/2009 [anexo] art. 94 n.ºs 4 and 5 (vigor 1900-01-01). A year counts as one with "aproveitamento" if n.º 4 is met or the
failure was due to a cause of n.º 5. -/
def anoComAproveitamento (l94 : Leitura94) (p : Percurso) (causa : Option Causa94) : Bool :=
  aproveitamento94n4 p ||
  match causa with
  | none => false
  | some c => causaJustifica94 l94 c

/-- The two readings of n.º 5 differ exactly for a leave shorter than one month that is not the complementary parental leave
(for instance the travel leave of CT 37-A or a short share of the initial leave). -/
theorem justificacao94_leituras (l : Licenca94) (i f : Date) :
    causaJustifica94 .todasAsLicencas (.licencaGozada l i f) ≠ causaJustifica94 .soComplementar (.licencaGozada l i f) ↔
      ¬ addMonths i 1 ≤ f ∧ l ≠ .parentalComplementar := by
  by_cases h : addMonths i 1 ≤ f <;> cases l <;> simp [causaJustifica94, h]

/-- Two consecutive years without "aproveitamento". -/
def doisConsecutivos : List Bool → Bool
  | false :: false :: _ => true
  | _ :: t => doisConsecutivos t
  | [] => false

/-- Source: Lei 7/2009 [anexo] art. 95 n.º 1 (vigor 1900-01-01). Adjusted timetable or class dispensa, fixing of the holidays and unpaid leave
cease when there is no "aproveitamento" in the year in which the right is used. -/
def cessaDireitoUsado95 (aproveitamentoNoAnoEmQueBeneficiou : Bool) : Bool := !aproveitamentoNoAnoEmQueBeneficiou

/-- Source: Lei 7/2009 [anexo] art. 95 n.º 2 (vigor 1900-01-01). The remaining rights cease after two consecutive or three interpolated
years without "aproveitamento". `anos` lists the years in order since the grant or the last renewal of the rights. -/
def cessamRestantes95 (anos : List Bool) : Bool := doisConsecutivos anos || decide (3 ≤ anos.count false)

/-- Source: Lei 7/2009 [anexo] art. 95 n.º 3 (vigor 1900-01-01). All the rights cease at once for false statements about the facts on which
the status or the rights depend, or when the rights are used for other ends. -/
def cessacaoImediata95 (falsasDeclaracoes usoParaOutrosFins : Bool) : Bool := falsasDeclaracoes || usoParaOutrosFins

inductive DireitoEstudante
  | horarioAjustadoOuDispensaParaAulas | marcacaoDasFerias | licencaSemRetribuicao
  /-- The "restantes direitos" of n.º 2. -/
  | restante
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 95 n.ºs 1, 2 and 3 (vigor 1900-01-01). Whether right `d`, used in the last year of `anos`, ceases. -/
def cessa95 (d : DireitoEstudante) (anos : List Bool) (falsasDeclaracoes usoParaOutrosFins : Bool) : Bool :=
  cessacaoImediata95 falsasDeclaracoes usoParaOutrosFins ||
  match d with
  | .restante => cessamRestantes95 anos
  | _ => cessaDireitoUsado95 (anos.getLast? != some false)

/-- In which school year the rights "cessaram", for a failure in year y. -/
inductive Leitura95 | noProprioAno | noAnoSeguinte
  deriving DecidableEq

def anoDaCessacao (l : Leitura95) (anoSemAproveitamento : Nat) : Nat :=
  match l with
  | .noProprioAno => anoSemAproveitamento
  | .noAnoSeguinte => anoSemAproveitamento + 1

/-- Source: Lei 7/2009 [anexo] art. 95 n.º 4 (vigor 1900-01-01). The rights may be exercised again in the school year after the one in which
they ceased (read as: from that year on), and this may not happen more than twice. `retomasAnteriores` counts the
earlier renewals. -/
def podeRetomar95 (anoCessacao ano retomasAnteriores : Nat) : Bool :=
  decide (anoCessacao + 1 ≤ ano) && decide (retomasAnteriores < 2)

/-- If the rights cease in the failed year itself, they can be used again in the very next year: the cessation leaves no
school year without them. -/
theorem retoma95_sem_intervalo (y a r : Nat) (hr : r < 2) (ha : y < a) :
    podeRetomar95 (anoDaCessacao .noProprioAno y) a r = true := by
  simp [podeRetomar95, anoDaCessacao]; omega

/-- If they cease in the following year, exactly that one year is without them. -/
theorem retoma95_um_ano (y a r : Nat) (hr : r < 2) (ha : y < a) :
    podeRetomar95 (anoDaCessacao .noAnoSeguinte y) a r = false ↔ a = y + 1 := by
  simp [podeRetomar95, anoDaCessacao]; omega

theorem doisConsecutivos_append_true (l : List Bool) : doisConsecutivos (l ++ [true]) = doisConsecutivos l := by
  induction l with
  | nil => rfl
  | cons x t ih =>
    cases x
    · cases t with
      | nil => rfl
      | cons y u => cases y <;> simp_all [doisConsecutivos]
    · simpa [doisConsecutivos] using ih

/-- **Finding**: CT 95 n.º 2 has no scope of its own next to the literal CT 89 n.º 2. Whenever the remaining rights cease at
the end of a year (and had not ceased before), the status has just been lost under CT 89 n.º 2. -/
theorem art95_2_sem_ambito (anos : List Bool) (r : Bool) (antes : cessamRestantes95 anos = false)
    (agora : cessamRestantes95 (anos ++ [r]) = true) : estatutoMantido89 (anos ++ [r]) = false := by
  cases r with
  | false => simp [estatutoMantido89]
  | true =>
    simp [cessamRestantes95, doisConsecutivos_append_true, List.count_append] at antes agora
    simp [antes.1] at agora
    omega

/-- **Finding**: after a year with "aproveitamento" and then one without, the first failure of the student, the status is lost
under CT 89 n.º 2 while the remaining rights have not ceased under CT 95 n.º 2. The same holds after any number of good
years. -/
theorem status89_vs_95 (n : Nat) :
    estatutoMantido89 (List.replicate n true ++ [false]) = false ∧
    cessamRestantes95 (List.replicate n true ++ [false]) = false := by
  refine ⟨by simp [estatutoMantido89], ?_⟩
  have h : doisConsecutivos (List.replicate n true ++ [false]) = false := by
    induction n with
    | zero => rfl
    | succ k ih => simpa [List.replicate_succ, doisConsecutivos] using ih
  simp [cessamRestantes95, h, List.count_append, List.count_replicate]

/-! ## CT 101-B — carer's leave -/

/-- The situation of another member of the household of the worker or of the person cared for, CT 101-B n.º 3. -/
structure MembroAgregado where
  exerceActividadeProfissional : Bool
  gozaMesmaLicencaNoMesmoPeriodo : Bool
  impossibilitadoDePrestarAssistencia : Bool

/-- Source: Lei 7/2009 [anexo] art. 101-B n.º 3 (vigor 1900-01-01). What the carer's declaration must be able to state: every other member who
works does not take the same leave in the same period, or is unable to give assistance. -/
def declaracao101B (membros : List MembroAgregado) : Bool :=
  membros.all fun m =>
    !m.exerceActividadeProfissional || !m.gozaMesmaLicencaNoMesmoPeriodo || m.impossibilitadoDePrestarAssistencia

/-- Source: Lei 7/2009 [anexo] art. 101-B n.ºs 1, 2 and 3 (vigor 1900-01-01). The recognised carer (CT 101-A) is entitled to one leave a year, to
assist the person cared for, on written information naming the days, given 10 working days before the start, with the
declaration of n.º 3. `util` says which days are working days; the 10th working day after the information must not be
later than the start. -/
def direitoLicenca101B (util : Nat → Bool) (trabalhadorCuidador paraAssistencia jaGozadaNoAno : Bool)
    (informacaoEscritaComDias : Bool) (informacao inicio : Nat) (declaracaoJunta : Bool) (membros : List MembroAgregado) :
    Bool :=
  trabalhadorCuidador && paraAssistencia && !jaGozadaNoAno && informacaoEscritaComDias &&
  decide (addC util informacao 10 ≤ inicio) && declaracaoJunta && declaracao101B membros

/-- Source: Lei 7/2009 [anexo] art. 101-B n.ºs 1 and 7 (vigor 1900-01-01). Last day of the leave: five working days taken consecutively,
starting on the working day `inicio`. Illness of the worker, informed and certified, that starts after `gozados` of the
five days and ends on day `fimDoenca` suspends the leave, which goes on right after; the employer's convenience cannot
suspend it. -/
def fimLicenca101B (util : Nat → Bool) (inicio : Nat) (doenca : Option (Nat × Nat))
    (informouComAtestado : Bool) : Nat :=
  match doenca with
  | some (gozados, fimDoenca) =>
    if informouComAtestado && decide (gozados < 5) then addC util fimDoenca (5 - gozados) else addC util inicio 4
  | none => addC util inicio 4

/-- Source: Lei 7/2009 [anexo] art. 101-B n.º 4 (vigor 1900-01-01). During the leave the carer may not do an activity incompatible with its
purpose, in particular subordinate work or continued services outside the usual residence. -/
def actividadeProibida101B (incompativelComAFinalidade : Bool) (trabalhoSubordinadoOuServicosContinuados
    foraDaResidencia : Bool) : Bool :=
  incompativelComAFinalidade || (trabalhoSubordinadoOuServicosContinuados && foraDaResidencia)

/-- Source: Lei 7/2009 [anexo] art. 101-B n.ºs 5 and 6 (vigor 1900-01-01). The leave counts as effective work with no loss of rights except pay,
the effect of CT 65 n.º 1, and at its end the worker resumes the contracted activity. -/
def efeito101B : Efeito65 := .trabalhoSalvoRetribuicao

/-- Source: Lei 7/2009 [anexo] art. 101-B n.º 8 (vigor 1900-01-01). Serious contra-ordenação: breach of n.º 1 and of n.ºs 5 to 7. -/
def coima101B : Nat → Option Grav
  | 1 | 5 | 6 | 7 => some .grave
  | _ => none

end Law.Acts.Lei_7_2009.P001
