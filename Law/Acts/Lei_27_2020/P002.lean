import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 27/2020 (regime jurídico dos fundos de pensões, anexo), Title V ch. III and Title VI-VII — batch 002

## Formalized
Arts. 113 (n.ºs 6 to 12: presumption of fitness, documents, their age), 114 (n.ºs 1, 4, 5: opposition to plurality of
offices), 115 n.ºs 3 and 4 (majority of independent members), 116 (provisional suspension), 119 (risk self-assessment:
frequency, scope, content), 123 (subcontracting), 124 (remuneration policy), 131, 133, 136 (notifications and deadlines
for the auditor and the responsible actuary), 138 (monitoring committee), 144 (rotation of property valuers), 152
(accounts and deadlines), 155, 156, 159, 160, 161, 162, 163, 169, 171 (information to participants and beneficiaries),
180 and 181 (cross-border activity).

## Modelling choices
* Dates are `Law.Date`. "No prazo de N dias" is `date ≤ addDays start N` (calendar days, start day excluded). "Com a
  antecedência mínima de N dias" is `addDays communication N ≤ event`. "Decurso" / "findo o prazo" is
  `addDays start N < today` (the period has fully run). Months and years use `Law.Prazos.addMonths`.
* Facts the statute leaves to judgment (urgency, risk of grave damage, "entenda que a acumulação é suscetível de
  prejudicar", whether a significant change of risk profile occurred) are `Bool` inputs.
* Lists of circumstances of art. 113 n.ºs 3 to 5 and art. 115 n.º 2 are weighing factors, not rules, and are not encoded.

## Readings
* Art. 113 n.º 7: the presumption is rebuttable only by a pronouncement of the ASF based on later facts.
* Art. 113 n.º 12: a document is valid for presentation if `addMonths emission 3 ≥ presentation`.
* Art. 123 n.º 2: "desde que legalmente autorizadas ..." qualifies the list of credit institutions to life insurers;
  the final "e a sociedades gestoras de fundos de pensões" is taken as not subject to it. A life-insurance undertaking
  must be authorised for the Vida branch.
* Art. 123 n.º 9: for key functions the notification must come strictly before the contract takes effect.
* Art. 138 n.º 1: "que abranjam mais de cem participantes, beneficiários ou ambos" is read as applying to both closed
  funds and collective adhesions to open funds (`exigeComissao`); the narrower reading, where it only qualifies the
  collective adhesions, is `exigeComissaoAlt`, and `exigeComissao_ne_alt` gives the exact cases where they differ.
* Art. 144 n.º 3 b): the four-year window is given as the list of valuations in the window, including the new one.
* Art. 152 n.ºs 3 and 4: both deadlines apply, the earlier one prevails; n.º 4 refers to 15 April of the year after
  the financial year.
* Art. 159: the annual information (by 30 June of the following year) and the on-request information (30 days) are two
  separate duties.
* Art. 162 n.º 2: "pelo menos três meses antes" is counted back from the application
  (`mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Left out
Art. 113 n.ºs 1 to 5 (suitability criteria, weighing), art. 114 n.ºs 2, 3, 6, art. 115 n.ºs 1, 2 (independence criteria),
art. 119 n.ºs 1, 2, 7, 8 (open-textured duties), art. 124 n.ºs 3 a) to e), g), art. 138 n.ºs 3, 6, 7 (election, further
members), art. 152 n.ºs 5 to 8, art. 155 n.º 1, art. 156 content items except those with a condition, art. 161 n.º 4 (no
figure), art. 162 n.ºs 3 and 4, art. 163 n.º 1, n.º 4, art. 180 n.ºs 5 to 7, art. 181 n.ºs 2 and 4.
-/

namespace Law.Acts.Lei_27_2020.P002

open Law Law.Date Law.Prazos

/-- The period of `n` days from `start` has fully run by `today`. -/
def decorrido (start : Date) (n : Nat) (today : Date) : Bool := decide (addDays start n < today)

/-- The act of `date` is within `n` days of `start` (start day excluded). -/
def noPrazo (start : Date) (n : Nat) (date : Date) : Bool := decide (date ≤ addDays start n)

/-- The communication of `date` precedes the event by at least `n` days. -/
def comAntecedencia (date : Date) (n : Nat) (evento : Date) : Bool := decide (addDays date n ≤ evento)

/-- A valuation or document dated `a` is at most 12 months older than the request of `pedido`. -/
def dentroDe12Meses (a pedido : Date) : Bool := decide (a ≤ pedido) && decide (pedido ≤ addMonths a 12)

/-! ## Art. 113 -/

/-- Documents that may prove suitability (art. 113 n.ºs 8 to 10). -/
inductive ProvaIdoneidade | certificadoRegistoCriminal | declaracaoJuramento | declaracaoSolene
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 113 n.º 7 (vigor 1900-01-01). Suitability is presumed for persons registered with the
Banco de Portugal or the CMVM, when that registration is subject to suitability conditions, unless later facts lead the
ASF to rule otherwise. -/
def presumeIdoneidade (registado registoComCondicoesIdoneidade asfContrarioPorFactosSupervenientes : Bool) : Bool :=
  registado && registoComCondicoesIdoneidade && !asfContrarioPorFactosSupervenientes

/-- Source: Lei 27/2020 [anexo] art. 113 n.ºs 8, 9 and 10 (vigor 1900-01-01). Which proof of suitability is admissible: the
criminal-record certificate (or equivalent) of the country of origin or residence; if that country does not issue it, a
sworn declaration; if the State does not provide for the oath, a solemn declaration. -/
def provaAdmissivel (paisEmiteCertificado estadoPrevêJuramento : Bool) : ProvaIdoneidade → Bool
  | .certificadoRegistoCriminal => paisEmiteCertificado
  | .declaracaoJuramento => !paisEmiteCertificado && estadoPrevêJuramento
  | .declaracaoSolene => !paisEmiteCertificado && !estadoPrevêJuramento

/-- Source: Lei 27/2020 [anexo] art. 113 n.º 12 (vigor 1900-01-01). Documents and certificates of n.ºs 8 to 11 must not have
been issued more than three months before their presentation. -/
def documentoTempestivo (emissao apresentacao : Date) : Bool :=
  decide (emissao ≤ apresentacao) && decide (apresentacao ≤ addMonths emissao 3)

/-- Source: Lei 27/2020 [anexo] art. 113 n.ºs 8 to 12 (vigor 1900-01-01). Proof of suitability is acceptable when the
document is admissible for the foreign citizen's country and was issued within the last three months. -/
def provaValida (paisEmite estadoJuramento : Bool) (p : ProvaIdoneidade) (emissao apresentacao : Date) : Bool :=
  provaAdmissivel paisEmite estadoJuramento p && documentoTempestivo emissao apresentacao

/-- For every country situation exactly one kind of document is admissible. -/
theorem prova_unica (a b : Bool) :
    ((provaAdmissivel a b .certificadoRegistoCriminal).toNat + (provaAdmissivel a b .declaracaoJuramento).toNat
      + (provaAdmissivel a b .declaracaoSolene).toNat) = 1 := by
  cases a <;> cases b <;> decide

/-- A sworn declaration is never admissible when the country issues the certificate. -/
theorem juramento_exige_sem_certificado (a b : Bool) (h : provaAdmissivel a b .declaracaoJuramento = true) :
    a = false := by
  cases a <;> simp_all [provaAdmissivel]

/-- The presumption of n.º 7 fails as soon as the ASF rules otherwise. -/
theorem presuncao_afastada (a b : Bool) : presumeIdoneidade a b true = false := by
  simp [presumeIdoneidade]

/-- A document issued on 1 March is still valid on 1 June and not on 2 June. -/
example : documentoTempestivo ⟨2026, 3, 1⟩ ⟨2026, 6, 1⟩ = true ∧ documentoTempestivo ⟨2026, 3, 1⟩ ⟨2026, 6, 2⟩ = false := by
  decide

/-! ## Art. 114 -/

/-- Source: Lei 27/2020 [anexo] art. 114 n.º 1 (vigor 1900-01-01). The ASF may oppose the holding of offices in other
companies when, in its view, the accumulation is liable to harm the functions already held or to be held (grave conflict
of interests or insufficient availability). -/
def podeOporse114 (asfEntendePrejudicial : Bool) : Bool := asfEntendePrejudicial

/-- How the opposition power is exercised (art. 114 n.ºs 4 and 5). -/
inductive Via114 | pedidoDeAutorizacao | comunicacaoPrevia
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 114 n.ºs 4 and 5 (vigor 1900-01-01). For offices in an entity supervised by the ASF the
opposition is exercised within the authorisation request; in other cases through a prior communication. -/
def via114 (entidadeSujeitaASF : Bool) : Via114 :=
  if entidadeSujeitaASF then .pedidoDeAutorizacao else .comunicacaoPrevia

/-- Source: Lei 27/2020 [anexo] art. 114 n.º 5 (vigor 1900-01-01). The communication reaches the ASF at least 30 days before
the planned start of the new functions. -/
def comunicacao114Tempestiva (comunicacao inicio : Date) : Bool := comAntecedencia comunicacao 30 inicio

/-- Source: Lei 27/2020 [anexo] art. 114 n.º 5 (vigor 1900-01-01). The ASF's opposition (decided on `oposicao`) is effective
only if taken within the 30 days; with no decision in that period it is understood not to oppose. -/
def oposicao114Eficaz (comunicacao : Date) (oposicao : Option Date) : Bool :=
  match oposicao with
  | some d => noPrazo comunicacao 30 d
  | none => false

/-- Silence for 30 days means non-opposition. -/
theorem silencio_nao_oposicao (c : Date) : oposicao114Eficaz c none = false := rfl

/-- A timely communication leaves the ASF's 30 days ending no later than the planned start. -/
theorem prazo_asf_termina_antes_do_inicio (c i : Date) (h : comunicacao114Tempestiva c i = true) :
    addDays c 30 ≤ i := by
  simpa [comunicacao114Tempestiva, comAntecedencia] using h

/-! ## Art. 115 -/

/-- Source: Lei 27/2020 [anexo] art. 115 n.ºs 3 and 4 (vigor 1900-01-01). The supervisory body (or, in the dualist model, the
financial-matters committee) must have a majority of independent members. -/
def maioriaIndependentes (independentes total : Nat) : Bool := decide (total < 2 * independentes)

/-- The minimal number of independent members is `total / 2 + 1`. -/
theorem maioria_sse (i t : Nat) : maioriaIndependentes i t = true ↔ t / 2 + 1 ≤ i := by
  simp only [maioriaIndependentes, decide_eq_true_eq]; omega

/-- An empty body, or one with exactly half independents, does not satisfy the requirement. -/
theorem metade_nao_chega (n : Nat) : maioriaIndependentes n (2 * n) = false := by
  simp [maioriaIndependentes]

/-! ## Art. 116 -/

/-- Source: Lei 27/2020 [anexo] art. 116 n.º 1 (vigor 1900-01-01). The ASF may provisionally suspend any member of the
administrative or supervisory bodies in justified urgency to prevent grave damage to sound and prudent management or to the
stability of the financial system. -/
def podeSuspender (urgenciaJustificada riscoGraveGestao riscoEstabilidade : Bool) : Bool :=
  urgenciaJustificada && (riscoGraveGestao || riscoEstabilidade)

/-- Source: Lei 27/2020 [anexo] art. 116 n.º 2 (vigor 1900-01-01). The communication to the company and the office-holder
must state that the suspension is preventive. -/
def comunicacaoSuspensaoValida (mencionaCaraterPreventivo : Bool) : Bool := mencionaCaraterPreventivo

/-- Source: Lei 27/2020 [anexo] art. 116 n.º 3 (vigor 1900-01-01). The provisional suspension ceases: (a) by ASF decision,
(b) on cancellation of the registration, (c) on adoption of a measure of art. 75 n.º 3, (d) when 30 days have run from the
suspension without a procedure (to adopt (b) or (c)) having been started, `procedimento` being its start date. -/
def suspensaoCessou (decisaoASF registoCancelado medidaArt75n3 : Bool) (suspensao : Date) (procedimento : Option Date)
    (hoje : Date) : Bool :=
  decisaoASF || registoCancelado || medidaArt75n3 ||
    (decorrido suspensao 30 hoje && match procedimento with
      | some p => !noPrazo suspensao 30 p
      | none => true)

/-- Without a procedure and without the other causes, the suspension ends once 30 days have run. -/
theorem suspensao_sem_procedimento_cessa (s h : Date) (hd : decorrido s 30 h = true) :
    suspensaoCessou false false false s none h = true := by
  simp [suspensaoCessou, hd]

/-- A procedure started within the 30 days keeps the suspension alive (absent causes a to c), however long it takes. -/
theorem suspensao_com_procedimento_mantem (s p h : Date) (hp : noPrazo s 30 p = true) :
    suspensaoCessou false false false s (some p) h = false := by
  simp [suspensaoCessou, hp]

/-! ## Art. 119 -/

/-- Source: Lei 27/2020 [anexo] art. 119 n.º 3 (vigor 1900-01-01). The risk assessments are made at least every three years
and immediately after any significant change in the risk profile (`alteracao`, its date, if one occurred after the last
assessment on `ultima`). -/
def avaliacaoRiscoEmAtraso (ultima : Date) (alteracao : Option Date) (hoje : Date) : Bool :=
  decide (addMonths ultima 36 < hoje) ||
    match alteracao with
    | some a => decide (ultima < a) && decide (a < hoje)
    | none => false

/-- Scope of the assessment of the funds' risks (art. 119 n.º 4). -/
inductive AmbitoFundos | todosOsPlanos | apenasPlanoAfetado
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 119 n.º 4 (vigor 1900-01-01). When the risk profile of one specific pension plan changes
significantly, the assessment of the managed funds may be limited to that plan. -/
def ambitoAvaliacaoFundos (alteracaoSignificativaApenasNumPlano : Bool) : AmbitoFundos :=
  if alteracaoSignificativaApenasNumPlano then .apenasPlanoAfetado else .todosOsPlanos

/-- Elements of the management company's self-assessment, each `true` if included. -/
structure Autoavaliacao where
  integracaoNaGestao : Bool
  eficaciaSistemaGestaoRiscos : Bool
  prevencaoConflitosSubcontratacao : Bool
  necessidadesFinanciamento : Bool
  riscosOperacionais : Bool

/-- Source: Lei 27/2020 [anexo] art. 119 n.º 5 (vigor 1900-01-01). The self-assessment includes the five elements; the third
(conflicts with the associate) is required when key functions are subcontracted under art. 117 n.º 3. -/
def autoavaliacaoCompleta (subcontrataFuncoesChave : Bool) (a : Autoavaliacao) : Bool :=
  a.integracaoNaGestao && a.eficaciaSistemaGestaoRiscos && (!subcontrataFuncoesChave || a.prevencaoConflitosSubcontratacao)
    && a.necessidadesFinanciamento && a.riscosOperacionais

/-- Elements of the assessment of the managed pension funds. -/
structure AvaliacaoFundos where
  necessidadesFinanciamentoBD : Bool
  riscoParticipantesBeneficiarios : Bool
  protecaoBeneficios : Bool
  riscosNovosEmergentes : Bool

/-- Source: Lei 27/2020 [anexo] art. 119 n.º 6 (vigor 1900-01-01). The fund assessment includes (a) the financing needs for
defined-benefit plans, (b) the risk to participants and beneficiaries, (c) if applicable, the benefit-protection mechanisms
and (d) the new or emerging risks, if environmental, social and governance factors are considered in investment decisions. -/
def avaliacaoFundosCompleta (temPlanosBD haMecanismosProtecao fatoresASGnasDecisoes : Bool) (a : AvaliacaoFundos) : Bool :=
  (!temPlanosBD || a.necessidadesFinanciamentoBD) && a.riscoParticipantesBeneficiarios &&
    (!haMecanismosProtecao || a.protecaoBeneficios) && (!fatoresASGnasDecisoes || a.riscosNovosEmergentes)

/-- Exactly three years after the last assessment, with no change of profile, the assessment is not yet late; the next day it is. -/
example : avaliacaoRiscoEmAtraso ⟨2023, 5, 10⟩ none ⟨2026, 5, 10⟩ = false ∧
    avaliacaoRiscoEmAtraso ⟨2023, 5, 10⟩ none ⟨2026, 5, 11⟩ = true := by decide

/-- A significant change after the last assessment makes it late from the day after the change. -/
example : avaliacaoRiscoEmAtraso ⟨2025, 1, 1⟩ (some ⟨2025, 6, 1⟩) ⟨2025, 6, 2⟩ = true := by decide

/-! ## Art. 123 -/

/-- Entities to which investment management may be mandated (art. 123 n.º 2). -/
inductive Mandatario
  | instituicaoCredito | empresaInvestimento | sociedadeGestoraOIC
  | empresaSeguros (ramoVida : Bool)
  | sociedadeGestoraFundosPensoes
  | outro

/-- Source: Lei 27/2020 [anexo] art. 123 n.º 2 (vigor 1900-01-01). Management of part or all of the investment portfolio may
be mandated to credit institutions, investment firms, collective-investment management companies and life-insurance
undertakings, provided they are legally authorised to manage assets in the EU or OECD, and to pension-fund management
companies. -/
def podeMandatarCarteira (autorizadaUEouOCDE : Bool) : Mandatario → Bool
  | .instituicaoCredito => autorizadaUEouOCDE
  | .empresaInvestimento => autorizadaUEouOCDE
  | .sociedadeGestoraOIC => autorizadaUEouOCDE
  | .empresaSeguros vida => vida && autorizadaUEouOCDE
  | .sociedadeGestoraFundosPensoes => true
  | .outro => false

/-- Source: Lei 27/2020 [anexo] art. 123 n.º 5 (vigor 1900-01-01). Subcontracting is forbidden if it is liable to compromise
governance quality, unduly increase operational risk, compromise the ASF's ability to verify compliance, or harm the
continuity or quality of the service to participants and beneficiaries. -/
def subcontratacaoProibida (comprometeGovernacao aumentaRiscoOperacional comprometeSupervisao prejudicaServico : Bool) : Bool :=
  comprometeGovernacao || aumentaRiscoOperacional || comprometeSupervisao || prejudicaServico

/-- Source: Lei 27/2020 [anexo] art. 123 n.ºs 5, 6 and 8 (vigor 1900-01-01). A subcontracting is lawful only if none of the
prohibiting risks exists, the provider meets arts. 112 to 115 and the rules on pension-fund management, and there is a written
contract defining the parties' rights and obligations. -/
def subcontratacaoLicita (proibida prestadorCumpreArts112a115 prestadorCumpreRegime contratoEscritoClaro : Bool) : Bool :=
  !proibida && prestadorCumpreArts112a115 && prestadorCumpreRegime && contratoEscritoClaro

/-- Source: Lei 27/2020 [anexo] art. 123 n.º 9 (vigor 1900-01-01). The ASF must be notified of a subcontracting within 30 days
after it, except for key functions, where the notification must precede the entry into force of the written contract. -/
def notificacaoSubcontratacaoTempestiva (funcaoChave : Bool) (subcontratacao entradaEmVigor notificacao : Date) : Bool :=
  if funcaoChave then decide (notificacao < entradaEmVigor) else noPrazo subcontratacao 30 notificacao

/-- For key functions a notification on the very day the contract takes effect is late. -/
theorem chave_no_dia_e_tardia (s v : Date) : notificacaoSubcontratacaoTempestiva true s v v = false := by
  simp [notificacaoSubcontratacaoTempestiva]
  exact Nat.lt_irrefl _

/-- Any single prohibiting risk makes the subcontracting unlawful, whatever else holds. -/
theorem proibida_ilicita (a b c d e f : Bool) (h : subcontratacaoProibida a b c d = true) :
    subcontratacaoLicita (subcontratacaoProibida a b c d) e f true = false := by
  simp [subcontratacaoLicita, h]

/-! ## Art. 124 -/

/-- Persons and categories covered by the remuneration policy (art. 124 n.º 1). -/
structure Pessoa124 where
  dirigeEfetivamente : Bool
  fiscaliza : Bool
  responsavelFuncaoChave : Bool
  exerceFuncaoChave : Bool
  impactoMaterialNoPerfilDeRisco : Bool
  trabalhadorDePrestador : Bool

/-- Source: Lei 27/2020 [anexo] art. 124 n.º 1 and n.º 3 e) (vigor 1900-01-01). The policy applies to those who effectively
direct, supervise, are responsible for or perform key functions, other staff whose activity materially affects the risk
profile, and (n.º 3 e) to the employees of the service providers of art. 123 n.º 1. -/
def abrangidoPorPolitica (p : Pessoa124) : Bool :=
  p.dirigeEfetivamente || p.fiscaliza || p.responsavelFuncaoChave || p.exerceFuncaoChave ||
    p.impactoMaterialNoPerfilDeRisco || p.trabalhadorDePrestador

/-- Source: Lei 27/2020 [anexo] art. 124 n.º 3 f) (vigor 1900-01-01). The general principles of the policy must be reviewed
and updated at least every three years. -/
def revisaoPoliticaEmDia (ultimaRevisao hoje : Date) : Bool := decide (hoje ≤ addMonths ultimaRevisao 36)

/-- Source: Lei 27/2020 [anexo] art. 124 n.º 2 (vigor 1900-01-01). The policy must be published on the company's or group's
website, unless Regulation (EU) 2016/679 provides otherwise. -/
def divulgacaoPoliticaExigida (regulamentoRGPDDispoeEmContrario : Bool) : Bool := !regulamentoRGPDDispoeEmContrario

/-! ## Arts. 131, 133 and 136 -/

/-- Source: Lei 27/2020 [anexo] art. 131 n.º 3 (vigor 1900-01-01). The appointment of the auditor (ROC) must be notified to the
ASF by the managing entity within 15 days after it. -/
def notificacaoNomeacaoROCTempestiva (nomeacao notificacao : Date) : Bool := noPrazo nomeacao 15 notificacao

/-- Source: Lei 27/2020 [anexo] art. 131 n.º 4 (vigor 1900-01-01). The replacement of the auditor must be notified within 15
days after it, stating the reasons. -/
def notificacaoSubstituicaoROCValida (substituicao notificacao : Date) (indicaMotivos : Bool) : Bool :=
  noPrazo substituicao 15 notificacao && indicaMotivos

/-- Source: Lei 27/2020 [anexo] art. 133 n.º 1 (vigor 1900-01-01). A responsible actuary must be appointed for each
defined-benefit plan and for each defined-contribution plan whose pensions are paid directly through a pension fund. -/
def exigeAtuarioResponsavel (beneficioDefinido contribuicaoDefinidaPensoesPagasPeloFundo : Bool) : Bool :=
  beneficioDefinido || contribuicaoDefinidaPensoesPagasPeloFundo

/-- Source: Lei 27/2020 [anexo] art. 133 n.º 2 (vigor 1900-01-01). Only persons with knowledge of actuarial mathematics of
pension funds and of financial mathematics, and who show experience of the applicable rules, may be appointed. -/
def podeSerAtuarioResponsavel (matematicaAtuarialFundos matematicaFinanceira experienciaNormas : Bool) : Bool :=
  matematicaAtuarialFundos && matematicaFinanceira && experienciaNormas

/-- Source: Lei 27/2020 [anexo] art. 133 n.º 3 (vigor 1900-01-01). The appointment of the responsible actuary must be notified
to the ASF within 15 days after it. -/
def notificacaoNomeacaoAtuarioTempestiva (nomeacao notificacao : Date) : Bool := noPrazo nomeacao 15 notificacao

/-- Source: Lei 27/2020 [anexo] art. 136 n.º 1 (vigor 1900-01-01). When the actuary is found not to meet a legal or regulatory
requirement, the managing entity (on its own initiative or by ASF order) replaces him within 45 days of that finding. -/
def substituicaoAtuarioTempestiva (verificacao substituicao : Date) : Bool := noPrazo verificacao 45 substituicao

/-- Source: Lei 27/2020 [anexo] art. 136 n.º 2 (vigor 1900-01-01). The cessation of a responsible actuary must be notified to
the ASF within 15 days of that fact, with the reasons. -/
def notificacaoCessacaoAtuarioValida (cessacao notificacao : Date) (indicaMotivos : Bool) : Bool :=
  noPrazo cessacao 15 notificacao && indicaMotivos

/-- Appointing and replacing the actuary leaves 45 days for the replacement, but the notification of the cessation comes
within 15: a replacement made on the 45th day must have been preceded by a notification of the cessation if the replaced
actuary ceased on the day of finding. -/
example : substituicaoAtuarioTempestiva ⟨2026, 1, 1⟩ ⟨2026, 2, 15⟩ = true ∧
    notificacaoCessacaoAtuarioValida ⟨2026, 1, 1⟩ ⟨2026, 1, 16⟩ true = true := by decide

/-! ## Art. 138 -/

/-- Source: Lei 27/2020 [anexo] art. 138 n.º 1 (vigor 1900-01-01). A monitoring committee is required for closed pension funds
and for collective adhesions to open funds covering more than one hundred participants, beneficiaries or both (reading: the
threshold applies to both cases). -/
def exigeComissao (fechado adesaoColetivaAberto : Bool) (pessoas : Nat) : Bool :=
  (fechado || adesaoColetivaAberto) && decide (100 < pessoas)

/-- Alternative reading of art. 138 n.º 1: closed funds always need a committee; the threshold qualifies only the
collective adhesions. -/
def exigeComissaoAlt (fechado adesaoColetivaAberto : Bool) (pessoas : Nat) : Bool :=
  fechado || (adesaoColetivaAberto && decide (100 < pessoas))

/-- The two readings differ exactly for closed funds with at most 100 persons. -/
theorem exigeComissao_ne_alt (f a : Bool) (n : Nat) :
    exigeComissao f a n ≠ exigeComissaoAlt f a n ↔ (f = true ∧ n ≤ 100) := by
  cases f <;> cases a <;> simp [exigeComissao, exigeComissaoAlt] <;> omega

/-- Source: Lei 27/2020 [anexo] art. 138 n.º 2 (vigor 1900-01-01). The representatives of participants and beneficiaries,
jointly, must be at least one third of the members of the committee. -/
def representacaoMinima (repParticipantesBeneficiarios totalMembros : Nat) : Bool :=
  decide (totalMembros ≤ 3 * repParticipantesBeneficiarios)

/-- Who designates the representatives of participants and beneficiaries (art. 138 n.ºs 3 to 5). -/
inductive Designacao138 | eleicaoDireta | comissaoTrabalhadores | sindicato | entidadeGestoraUmRepresentante
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 138 n.ºs 3, 4 and 5 (vigor 1900-01-01). Representatives are elected directly; failing
candidates they are designated by the workers' committee, then (if the plan results from collective bargaining) by the
union(s); if none is designated, the committee works with the associate's representatives and one representative of
participants and beneficiaries designated by the managing entity. -/
def designacaoRepresentantes (haCandidatos comissaoTrabalhadoresDesigna planoDeNegociacaoColetiva sindicatoDesigna : Bool) :
    Designacao138 :=
  if haCandidatos then .eleicaoDireta
  else if comissaoTrabalhadoresDesigna then .comissaoTrabalhadores
  else if planoDeNegociacaoColetiva && sindicatoDesigna then .sindicato
  else .entidadeGestoraUmRepresentante

/-- A committee of 7 needs at least 3 representatives of participants and beneficiaries; of 9, at least 3; of 10, 4. -/
example : representacaoMinima 3 7 = true ∧ representacaoMinima 2 7 = false ∧ representacaoMinima 3 9 = true ∧
    representacaoMinima 3 10 = false := by decide

/-! ## Art. 144 -/

/-- Source: Lei 27/2020 [anexo] art. 144 n.º 2 (vigor 1900-01-01). In each valuation of a property at least one valuer who did
not value it on the previous valuation date must take part. -/
def participaPeritoNovo (anterior atual : List Nat) : Bool := atual.any (fun p => !anterior.contains p)

/-- Source: Lei 27/2020 [anexo] art. 144 n.º 3 a) (vigor 1900-01-01). A property cannot be valued by the same valuer on more
than two successive dates: the valuer `v` of the new valuation must not have valued it on both of the two previous dates. -/
def respeitaMaxDuasDatas (anterior anteriorAoAnterior : List Nat) (v : Nat) : Bool :=
  !(anterior.contains v && anteriorAoAnterior.contains v)

/-- Number of valuations in `janela` (a list of valuer sets) in which `v` took part. -/
def nValorizacoes (v : Nat) (janela : List (List Nat)) : Nat := (janela.filter (fun s => s.contains v)).length

/-- Source: Lei 27/2020 [anexo] art. 144 n.º 3 b) (vigor 1900-01-01). In each four-year period the same valuer cannot take
part in more than 50 % of the valuations (`janela` includes the new valuation). -/
def respeitaMetade (janela : List (List Nat)) (v : Nat) : Bool := decide (2 * nValorizacoes v janela ≤ janela.length)

/-- Source: Lei 27/2020 [anexo] art. 144 n.ºs 2 and 3 (vigor 1900-01-01). The new valuation by the valuers `atual`, given the
two previous valuations and the valuations in the four-year window, complies with n.º 2 and n.º 3 a) and b). -/
def avaliacaoConforme (anterior anteriorAoAnterior atual : List Nat) (janela : List (List Nat)) : Bool :=
  participaPeritoNovo anterior atual &&
    atual.all (fun v => respeitaMaxDuasDatas anterior anteriorAoAnterior v && respeitaMetade janela v)

/-- When each valuation is made by a single valuer, n.º 2 already implies n.º 3 a): the rule of "at most two successive
dates" only has independent bite when valuations are made by several valuers. -/
theorem n2_implica_3a_com_perito_unico (anterior anteriorAoAnterior : List Nat) (v : Nat)
    (h : participaPeritoNovo anterior [v] = true) : respeitaMaxDuasDatas anterior anteriorAoAnterior v = true := by
  simp [participaPeritoNovo, respeitaMaxDuasDatas] at *
  simp [h]

/-- Two valuers strictly alternating satisfy n.º 2, 3 a) and 3 b) (each has exactly 50 %). -/
example : avaliacaoConforme [1] [2] [2] [[1], [2], [1], [2]] = true := by decide

/-- A single valuer in a four-year window of three valuations, or two out of three, exceeds 50 %. -/
example : respeitaMetade [[1], [2], [1]] 1 = false := by decide

/-! ## Art. 152 -/

/-- Source: Lei 27/2020 [anexo] art. 152 n.ºs 3 and 4 (vigor 1900-01-01). The accounting documents of the management company for
the financial year `exercicio` go to the ASF within 15 days after the annual general meeting (`assembleia`, if held) and at the
latest on 15 April of the following year, even if not approved; the earlier date prevails. -/
def prazoPrestacaoContas (exercicio : Nat) (assembleia : Option Date) : Date :=
  let abril : Date := ⟨exercicio + 1, 4, 15⟩
  match assembleia with
  | some a => if addDays a 15 ≤ abril then addDays a 15 else abril
  | none => abril

/-- Source: Lei 27/2020 [anexo] art. 152 n.º 1 (vigor 1900-01-01). The annual report and accounts of each pension fund refer to
31 December of each financial year. -/
def dataReferenciaRelatorio (exercicio : Nat) : Date := ⟨exercicio, 12, 31⟩

/-- Source: Lei 27/2020 [anexo] art. 152 n.ºs 3 and 4 (vigor 1900-01-01). The documents were sent in time. -/
def contasTempestivas (exercicio : Nat) (assembleia : Option Date) (envio : Date) : Bool :=
  decide (envio ≤ prazoPrestacaoContas exercicio assembleia)

/-- The deadline never falls after 15 April, whatever the date of the general meeting. -/
theorem prazo_contas_ate_15_abril (e : Nat) (a : Option Date) : prazoPrestacaoContas e a ≤ ⟨e + 1, 4, 15⟩ := by
  unfold prazoPrestacaoContas
  cases a with
  | none => exact Nat.le_refl _
  | some a =>
    simp only
    split
    · assumption
    · exact Nat.le_refl _

/-- The deadline never falls more than 15 days after the general meeting. -/
theorem prazo_contas_ate_15_dias (e : Nat) (a : Date) : prazoPrestacaoContas e (some a) ≤ addDays a 15 := by
  unfold prazoPrestacaoContas
  simp only
  split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.le_of_lt (Nat.lt_of_not_le h)

/-- A meeting on 31 March 2027 gives exactly 15 April; one on 1 April gives the earlier 15 April; one on 15 April gives 15 April, not 30 April. -/
example : prazoPrestacaoContas 2026 (some ⟨2027, 3, 31⟩) = ⟨2027, 4, 15⟩ ∧
    prazoPrestacaoContas 2026 (some ⟨2027, 3, 1⟩) = ⟨2027, 3, 16⟩ ∧
    prazoPrestacaoContas 2026 (some ⟨2027, 4, 15⟩) = ⟨2027, 4, 15⟩ := by decide

/-! ## Arts. 155 and 156 -/

/-- Months of investment-return history that must be given: five years, or the whole life of the plan if it began less than
five years ago. -/
def mesesRentabilidadeExigidos (mesesDesdeInicio : Nat) : Nat := if 60 ≤ mesesDesdeInicio then 60 else mesesDesdeInicio

/-- Source: Lei 27/2020 [anexo] art. 155 n.º 2 (vigor 1900-01-01). Where participants bear the investment risk or can take
investment decisions, potential participants must receive the historical return of the investments for at least five years
(or since the plan began, if less) and the cost structure. -/
def informacaoPotenciaisCompleta (suportaRiscoOuDecide : Bool) (mesesDesdeInicio mesesFornecidos : Nat) (estruturaCustos : Bool) : Bool :=
  !suportaRiscoOuDecide || (decide (mesesRentabilidadeExigidos mesesDesdeInicio ≤ mesesFornecidos) && estruturaCustos)

/-- Source: Lei 27/2020 [anexo] art. 156 (vigor 1900-01-01). The initial information document must be delivered within 30 days
after the person becomes a participant. -/
def informacaoInicialTempestiva (adquiriuQualidade entrega : Date) : Bool := noPrazo adquiriuQualidade 30 entrega

/-- Context of a participant for the content of the initial document. -/
structure Contexto156 where
  suportaRiscoOuDecideInvestimento : Bool
  atividadeTransfronteiras : Bool
  contribuicaoDefinida : Bool
  planoContributivo : Bool

/-- Items a) to o) of art. 156. -/
inductive Item156 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 156 i), j), k) (vigor 1900-01-01). Whether an item must be in the initial document: item i)
only where participants bear investment risk or decide on investments; j) only for cross-border activity; k) for
defined-contribution plans (costs) and contributory plans (commissions); all others always. -/
def itemExigido (c : Contexto156) : Item156 → Bool
  | .i => c.suportaRiscoOuDecideInvestimento
  | .j => c.atividadeTransfronteiras
  | .k => c.contribuicaoDefinida || c.planoContributivo
  | _ => true

/-- Source: Lei 27/2020 [anexo] art. 156 i) (vigor 1900-01-01). The return history in the initial document covers at least five
years, or since the plan began if that was less than five years ago (same rule as art. 155 n.º 2 a)). -/
def historicoInicialSuficiente (mesesDesdeInicio mesesFornecidos : Nat) : Bool :=
  decide (mesesRentabilidadeExigidos mesesDesdeInicio ≤ mesesFornecidos)

/-- A plan with 18 months needs 18 months of history; one with 90 months needs 60. -/
example : mesesRentabilidadeExigidos 18 = 18 ∧ mesesRentabilidadeExigidos 90 = 60 := by decide

/-- The history required never exceeds five years. -/
theorem historico_ate_5_anos (m : Nat) : mesesRentabilidadeExigidos m ≤ 60 := by
  unfold mesesRentabilidadeExigidos; split <;> omega

/-! ## Arts. 159 to 163, 169, 171 -/

/-- Source: Lei 27/2020 [anexo] art. 159 (vigor 1900-01-01). Participants with vested rights who left the associate receive the
annual information for year `ano` by the end of the first half of the following year (30 June). -/
def prazoInformacaoAnual159 (ano : Nat) : Date := ⟨ano + 1, 6, 30⟩

/-- Source: Lei 27/2020 [anexo] art. 159 (vigor 1900-01-01). On request, the same information must be given within 30 days. -/
def prazoInformacaoPedido159 (pedido : Date) : Date := addDays pedido 30

/-- Source: Lei 27/2020 [anexo] art. 159 a) and art. 163 n.º 2 c) (vigor 1900-01-01). For defined-benefit plans the valuation of
the vested rights must have been made at most 12 months before the date of the request. -/
def avaliacaoRecente (avaliacao pedido : Date) : Bool := dentroDe12Meses avaliacao pedido

/-- Source: Lei 27/2020 [anexo] art. 160 n.º 1 (vigor 1900-01-01). Information on the options for paying retirement benefits
must be given at least 30 days before the old-age retirement age foreseen in the plan, or on request. -/
def informacaoPreReformaTempestiva (entrega dataIdadeReforma : Date) : Bool := comAntecedencia entrega 30 dataIdadeReforma

/-- Source: Lei 27/2020 [anexo] art. 160 n.º 2 (vigor 1900-01-01). When the pension is guaranteed by an insurance contract, the
information must cover the conditions and tariffs of at least three insurers, unless the participant chose the insurer. -/
def informacaoSeguradoresSuficiente (garantidaPorSeguro participanteEscolheuSegurador : Bool) (seguradoresInformados : Nat) : Bool :=
  !garantidaPorSeguro || participanteEscolheuSegurador || decide (3 ≤ seguradoresInformados)

/-- Source: Lei 27/2020 [anexo] art. 160 n.º 3 (vigor 1900-01-01). The managing entity may not charge anything for the
information of n.º 2. -/
def cobrancaInformacaoValida (valor : Cents) : Bool := decide (valor = 0)

/-- Source: Lei 27/2020 [anexo] art. 161 n.º 1 (vigor 1900-01-01). In contributory plans, an increase of commissions or a
substantial change of investment policy must be notified individually to contributors within 45 days of its occurrence. -/
def notificacaoComissoesTempestiva (contributivo aumentoOuAlteracaoSubstancial : Bool) (ocorrencia notificacao : Date) : Bool :=
  !(contributivo && aumentoOuAlteracaoSubstancial) || noPrazo ocorrencia 45 notificacao

/-- Source: Lei 27/2020 [anexo] art. 161 n.º 2 (vigor 1900-01-01). Relevant information on changes to the plan rules or on a
transfer of management must be given to participants and beneficiaries within 45 days. -/
def informacaoAlteracoesTempestiva (ocorrencia informacao : Date) : Bool := noPrazo ocorrencia 45 informacao

/-- Source: Lei 27/2020 [anexo] art. 161 n.º 3 (vigor 1900-01-01). A participant who leaves the associate (in contributory plans
as to own contributions, and in plans with vested rights) is notified of the value due within 30 days of the managing entity
learning of the cessation. -/
def notificacaoCessacaoVinculoTempestiva (contributivoComContribuicoesProprias planoComDireitosAdquiridos : Bool)
    (conhecimento notificacao : Date) : Bool :=
  !(contributivoComContribuicoesProprias || planoComDireitosAdquiridos) || noPrazo conhecimento 30 notificacao

/-- Source: Lei 27/2020 [anexo] art. 162 n.º 1 (vigor 1900-01-01). Beneficiaries receive annual information on the amounts of
pensions and payment options, by the end of the first half of the year following the one concerned (30 June). -/
def prazoInformacaoBeneficiarios (ano : Nat) : Date := ⟨ano + 1, 6, 30⟩

/-- Source: Lei 27/2020 [anexo] art. 162 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. In cross-border activity, beneficiaries are informed without delay
and at least three months before a final decision reducing benefits is applied. -/
def informacaoReducaoTempestiva (informacao aplicacao : Date) : Bool :=
  decide (informacao ≤ mesesAntes aplicacao 3)

/-- Information on 30 November for 28 February: the last day was 28 November. -/
example : informacaoReducaoTempestiva ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 27/2020 [anexo] art. 162 n.º 5 (vigor 1900-01-01). For defined-benefit plans that do not provide for pension
updating, the annual information of n.º 1 may be replaced by a declaration of no change. -/
def informacaoAnualSatisfeita (planoBDSemAtualizacao declaracaoNaoAlteracao informacaoCompleta : Bool) : Bool :=
  informacaoCompleta || (planoBDSemAtualizacao && declaracaoNaoAlteracao)

/-- Source: Lei 27/2020 [anexo] art. 163 n.º 2 (vigor 1900-01-01). On request, information on vested rights and the effects of
leaving the associate must be given within 30 days. -/
def informacaoPedidoTempestiva163 (pedido entrega : Date) : Bool := noPrazo pedido 30 entrega

/-- Source: Lei 27/2020 [anexo] art. 163 n.º 3 (vigor 1900-01-01). If the contract allows a lump sum equal to the vested rights
or own contributions to be paid (art. 32 n.º 1 c)), the information must be accompanied by a written document stating that the
participant should consider seeking advice on investing that capital. -/
def exigeDocumentoAconselhamento (contratoPermiteCapital : Bool) : Bool := contratoPermiteCapital

/-- Source: Lei 27/2020 [anexo] art. 169 (vigor 1900-01-01). Information on the form and frequency of payment of benefits must
be given at least 30 days before the date on which the contingency occurs, or on request. -/
def informacaoVencimentoTempestiva (entrega dataContingencia : Date) : Bool := comAntecedencia entrega 30 dataContingencia

/-- Source: Lei 27/2020 [anexo] art. 171 (vigor 1900-01-01). Information requested by participants and beneficiaries of
individual adhesions to open funds must be given within 30 days of the request. -/
def informacaoPedidoTempestiva171 (pedido entrega : Date) : Bool := noPrazo pedido 30 entrega

/-- The annual deadline (30 June) and the 30-day request deadline are independent: a request on 15 June of the following year
leaves until 15 July for the on-request duty, but the annual duty still ended on 30 June. -/
example : prazoInformacaoPedido159 ⟨2027, 6, 15⟩ = ⟨2027, 7, 15⟩ ∧ prazoInformacaoAnual159 2026 = ⟨2027, 6, 30⟩ := by decide

/-- A document delivered exactly 30 days before the retirement date is on time, 29 days before is not. -/
example : informacaoPreReformaTempestiva ⟨2026, 12, 1⟩ ⟨2026, 12, 31⟩ = true ∧
    informacaoPreReformaTempestiva ⟨2026, 12, 2⟩ ⟨2026, 12, 31⟩ = false := by decide

/-- A valuation of 1 March 2026 is recent for a request on 1 March 2027 and not on 2 March 2027. -/
example : avaliacaoRecente ⟨2026, 3, 1⟩ ⟨2027, 3, 1⟩ = true ∧ avaliacaoRecente ⟨2026, 3, 1⟩ ⟨2027, 3, 2⟩ = false := by decide

/-! ## Arts. 180 and 181 -/

/-- Source: Lei 27/2020 [anexo] art. 180 n.º 2 (vigor 1900-01-01). The notification of intent to start managing a plan of
another Member State must give the host State(s), the name and location of the associate's head office and the main features
of the plan. -/
def notificacaoTransfronteirasCompleta (estadosAcolhimento sedeAssociado caracteristicasPlano : Bool) : Bool :=
  estadosAcolhimento && sedeAssociado && caracteristicasPlano

/-- Possible outcomes of the ASF's handling of a cross-border notification. -/
inductive Resultado180 | comunicadoAoEstadoAcolhimento | decisaoFundamentadaIncompativel | semDecisaoNoPrazo
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 180 n.ºs 3 and 4 (vigor 1900-01-01). Within three months of receiving the notification the
ASF communicates the information to the host State's authority (informing the entity), unless within the same period it has
issued a reasoned decision that the legal structure, financial situation or the suitability of the managers is incompatible
with the planned activity. With neither, the ASF is out of time (and, n.º 4, must give the entity the reasons within the same
three months). -/
def resultado180 (notificacao : Date) (comunicacao decisaoNegativa : Option Date) : Resultado180 :=
  let limite := addMonths notificacao 3
  match comunicacao, decisaoNegativa with
  | some c, _ => if c ≤ limite then .comunicadoAoEstadoAcolhimento else .semDecisaoNoPrazo
  | none, some d => if d ≤ limite then .decisaoFundamentadaIncompativel else .semDecisaoNoPrazo
  | none, none => .semDecisaoNoPrazo

/-- Source: Lei 27/2020 [anexo] art. 180 n.º 4 (vigor 1900-01-01). When the ASF does not give the host authority the
information, it must tell the managing entity the reasons within three months of receiving the notification. -/
def razoesComunicadasTempestivamente (notificacao comunicacaoRazoes : Date) : Bool :=
  decide (comunicacaoRazoes ≤ addMonths notificacao 3)

/-- Source: Lei 27/2020 [anexo] art. 181 n.º 1 (vigor 1900-01-01). The ASF receives the host authority's information on social
and labour law and information requirements within six weeks (42 days) from receipt of the information of art. 180 n.º 2. -/
def informacaoAcolhimentoTempestiva (rececaoInformacoes rececaoDoAcolhimento : Date) : Bool :=
  noPrazo rececaoInformacoes 42 rececaoDoAcolhimento

/-- Source: Lei 27/2020 [anexo] art. 181 n.º 3 (vigor 1900-01-01). The managing entity may start cross-border activity after
receiving the ASF's communication (`comunicacaoASF`, date received) or, failing it, once the six weeks have run. -/
def podeIniciarTransfronteiras (rececaoInformacoes : Date) (comunicacaoASF : Option Date) (hoje : Date) : Bool :=
  match comunicacaoASF with
  | some c => decide (c ≤ hoje)
  | none => decorrido rececaoInformacoes 42 hoje

/-- Without a communication, the entity cannot start on day 42 but can on day 43. -/
example : podeIniciarTransfronteiras ⟨2026, 1, 1⟩ none (addDays ⟨2026, 1, 1⟩ 42) = false ∧
    podeIniciarTransfronteiras ⟨2026, 1, 1⟩ none (addDays ⟨2026, 1, 1⟩ 43) = true := by decide

/-- A decision after the three months does not count as a reasoned incompatibility decision. -/
example : resultado180 ⟨2026, 1, 10⟩ none (some ⟨2026, 4, 11⟩) = .semDecisaoNoPrazo ∧
    resultado180 ⟨2026, 1, 10⟩ none (some ⟨2026, 4, 10⟩) = .decisaoFundamentadaIncompativel := by decide

end Law.Acts.Lei_27_2020.P002
