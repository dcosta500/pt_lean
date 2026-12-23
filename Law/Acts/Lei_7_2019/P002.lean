import Law.Common
import Law.Prazos.Counting

/-!
# Distribuição de seguros (Lei 7/2019): suspension and cancellation of registration, host-State communications,
# repeat offences, prescription, fines and accessory sanctions

## Articles formalized (all of the annex)
65 (suspension of the registration), 66 (cancellation), 67 (effects on the portfolio), 83, 90, 92, 95, 96, 97
(deadlines of the ASF and of the intermediary in the cross-border procedures), 107 (reincidência), 108 (omitted duty),
110 (prescription), 112 to 114 (frames of the coimas and the classification of the infractions), 116 (accessory sanctions).

## Modelling choices and readings
* Dates are `Law.Date`. A period "de um mês" is `Law.Prazos.addMonths` (Código Civil artigo 279.º c): the period ends on the
  corresponding day, or on the last day of the month). Periods of days are nominal (start excluded). The last day on which an
  act is in time is the end of that day. The transfer of an end falling on a closed day is not applied.
* Money is in cents. Facts left to judgment (incompatible functions, "razões", the suitable publicity) are `Bool` inputs.
* Annex 65 n.º 1 a): the two years are cumulative ("contínuo ou interpolado"); they are `addMonths inicio 24` counted from
  the start of the first interruption in the count (the text does not say from when), which is 730 or 731 days.
* Annex 65 n.º 1 b): "nos 30 dias anteriores à ocorrência" is read as the 30 days before the day of the fact, the day of the fact
  excluded. The suspension of b) itself does not depend on the request having been made; the request is a duty.
* Annex 66 n.ºs 2 and 4 speak of "decisão de revogação" in an article on cancellation; read as the cancellation decision.
* Annex 67 n.º 1: the ten days run from the day on which the suspension or cancellation takes effect (the text names no start).
* Annex 96 n.º 2 counts the month from "a data da comunicação à ASF" (artigo 94.º n.º 1) while annex 95 n.º 1 counts it from
  "a data da receção" of the same communication: `prazos95_96_distintos` shows the two limits differ if the communication is
  received after the day it was made.
* Annex 97 n.º 2: silence of the host authority lets the intermediary start on the day after the end of the month.
* Annex 107 n.º 1: the five years are counted from the previous practice of the infraction (not from the conviction) to the new
  practice, and "completed" five years end at the end of the anniversary day. A conviction must have become definitive
  before the new practice. N.º 2: the limits are raised "em um terço", exactly, so they are given in thirds of a cent
  (350 € and 1000 € are not multiples of three cents).
* Annex 108: failing the order is a new infraction punished as muito grave; whether the "sanção" includes the accessory sanctions
  of annex 116 is not decided (the frame of the coima is).
* Annex 110: the start under "artigo 119.º do Código Penal" is an input (that code is not in this batch). Other causes of
  suspension or interruption are not modelled. The suspension of n.º 3 lasts until the final decision is notified, but at most
  30 months (simple), five years (grave or muito grave), doubled if there was an appeal to the Tribunal Constitucional.
* Annex 112 to 114: an infraction is identified by the article and the letter of the alínea. The alíneas of annex 113 are
  `a` to `z`, `aa` to `zz`, `aaa` to `sss`. Annex 114 n.º 2 (investment-based insurance products) raises to muito grave the
  alínea g) of annex 112 and the 26 alíneas of annex 113 it lists (`alineas114n2`).
* Annex 116: durations are in months. The inhibition of b) is "até 3 anos" (more than zero, at most 36 months) for annex 112 and
  113 and "de 1 a 10 anos" for annex 114. Alínea c) is available only against a holder of a participation in a broker or
  reinsurance intermediary. Accessory sanctions are applied "conjuntamente" with a coima.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None. The cross-references between annex 114 n.º 2 and annex 113 are consistent (`alineas114n2_existem`).

## Remarks that are not findings
* `quadros_sobrepoem`: the frames of the three classes overlap, so the class is set by the conduct, not by the amount.
* `muito_grave_eleva_minimo`: the IBIP rule of annex 114 n.º 2 raises the minimum as well as the maximum for every person.
* `ordem_incumprida_multiplica_teto`: ignoring the order of annex 108 n.º 2 moves a simple infraction to a ceiling more than
  33 times higher.
* `reincidencia_nao_muda_de_classe`: the raised frame of one class never reaches the ceiling of the next.
* `prazos95_96_distintos`: see above.
* Annex 65 gives no consequence for the end of the two years of the suspension requested under a).

## Left out
Annex 65 n.º 2 to 5 and annex 66 n.º 4 and 5 (duties of other authorities, publicity, communication to other States, the
immediate closing of establishments), annex 83 n.º 1 ("de imediato"), annex 95 n.º 2 ("logo que"), annex 97 n.º 1 apart from
the right it gives, annex 116 n.º 2 (place of publication).
-/

namespace Law.Acts.Lei_7_2019.P002

open Law.Prazos (addMonths mesesAntes)

/-! ## Common types -/

/-- The three classes of infraction of annex 112 to 114. -/
inductive Gravidade
  | simples | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Whether the infractor is a natural or a legal person. -/
inductive Pessoa
  | singular | coletiva
  deriving DecidableEq, Repr

/-- A frame of coima, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Means by which the intermediary may address the ASF (annex 65 n.º 1 a), annex 66 n.º 1 a)). -/
inductive Meio
  | cartaRegistada | correioEletronico | plataformaRestrita | outro
  deriving DecidableEq, Repr

/-! ## Annex 65: suspension of the registration -/

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 1 a) (vigor 1900-01-01). The channels admitted for the request: registered letter,
e-mail or restricted platform. -/
def meioAdmitido : Meio → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 1 a) (vigor 1900-01-01). Two years of cumulative interruption, counted from the start
of the first interruption in the count. -/
def doisAnos (inicioPrimeira : Date) : Nat :=
  (addMonths inicioPrimeira 24).toDays - inicioPrimeira.toDays

/-- A request to interrupt the activity temporarily. `diasAnteriores` are the days already suspended by earlier requests. -/
structure PedidoInterrupcao where
  meio : Meio
  inicioPrimeira : Date
  diasAnteriores : Nat
  diasPedidos : Nat

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 1 a) (vigor 1900-01-01). A request is valid if made through an admitted channel and if
the interruption, continuous or not, does not exceed two years in total. -/
def PedidoInterrupcao.valido (p : PedidoInterrupcao) : Bool :=
  meioAdmitido p.meio && decide (0 < p.diasPedidos) &&
    decide (p.diasAnteriores + p.diasPedidos ≤ doisAnos p.inicioPrimeira)

/-- The facts that suspend the registration. -/
structure FactosSuspensao where
  pedido : Option PedidoInterrupcao
  funcoesIncompativeis : Bool
  sancaoAcessoria : Bool
  decisaoJudicial : Bool
  insolvencia : Bool

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 1 a), b), c), d) (vigor 1900-01-01). The registration is suspended on a valid request,
when incompatible functions are taken up, as an accessory sanction or by court decision, or on a declaration of insolvency. -/
def suspensa (f : FactosSuspensao) : Bool :=
  f.pedido.any PedidoInterrupcao.valido || f.funcoesIncompativeis || f.sancaoAcessoria || f.decisaoJudicial || f.insolvencia

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 1 b) (vigor 1900-01-01). The request to suspend because of incompatible functions is
in time if made in the 30 days before the day of the fact. -/
def requerimentoBemTempo (facto pedido : Date) : Bool :=
  decide (pedido.toDays < facto.toDays) && decide (facto.toDays ≤ pedido.toDays + 30)

/-- Source: Lei 7/2019 [anexo] art. 65 n.º 6 (vigor 1900-01-01). The end of the fact that caused the suspension is communicated
to the ASF at most 30 days after it occurs. -/
def cessacaoComunicadaEmTempo (cessacao comunicacao : Date) : Bool :=
  decide (cessacao.toDays ≤ comunicacao.toDays) && decide (comunicacao.toDays ≤ cessacao.toDays + 30)

/-- On the last day before the fact the request is in time; on the day of the fact it is not; 30 days before it is; 31 is not. -/
theorem janela_pedido_b :
    requerimentoBemTempo ⟨2025, 6, 30⟩ ⟨2025, 6, 29⟩ = true ∧ requerimentoBemTempo ⟨2025, 6, 30⟩ ⟨2025, 6, 30⟩ = false ∧
    requerimentoBemTempo ⟨2025, 6, 30⟩ ⟨2025, 5, 31⟩ = true ∧ requerimentoBemTempo ⟨2025, 6, 30⟩ ⟨2025, 5, 30⟩ = false := by
  decide +kernel

/-- The two years of the interruption are 730 days from 1 January 2025 and 731 from 1 January 2027 (the second year includes
29 February 2028). -/
theorem dois_anos_exemplos : doisAnos ⟨2025, 1, 1⟩ = 730 ∧ doisAnos ⟨2027, 1, 1⟩ = 731 := by
  decide +kernel

/-- A request that would take the total past two years is never valid, whatever the channel. -/
theorem pedido_excessivo_invalido (p : PedidoInterrupcao) (h : doisAnos p.inicioPrimeira < p.diasAnteriores + p.diasPedidos) :
    p.valido = false := by
  unfold PedidoInterrupcao.valido
  have : ¬ (p.diasAnteriores + p.diasPedidos ≤ doisAnos p.inicioPrimeira) := by omega
  simp [this]

/-! ## Annex 66: cancellation of the registration -/

/-- The grounds of cancellation. -/
structure FundamentosCancelamento where
  pedido : Option Meio
  morteOuDissolucao : Bool
  declaracoesFalsas : Bool
  faltaSuperveniente : Bool
  diasSemContacto : Nat
  sancaoAcessoria : Bool
  corretor : Bool
  incumpriuDispersao : Bool

/-- Source: Lei 7/2019 [anexo] art. 66 n.º 1 (vigor 1900-01-01). The registration is cancelled on any of: a request through an
admitted channel; death, liquidation or dissolution; false or inexact declarations; later lack of a condition of access or
exercise; impossibility for more than 90 days of contacting the intermediary; accessory sanction; a broker failing the
portfolio dispersion duty. -/
def cancelado (f : FundamentosCancelamento) : Bool :=
  f.pedido.any meioAdmitido || f.morteOuDissolucao || f.declaracoesFalsas || f.faltaSuperveniente ||
    decide (90 < f.diasSemContacto) || f.sancaoAcessoria || (f.corretor && f.incumpriuDispersao)

/-- How the decision is notified. -/
inductive FormaNotificacao
  | aoMediador | editalNoSitioDaASF
  deriving DecidableEq, Repr

/-- Source: Lei 7/2019 [anexo] art. 66 n.º 2 and 3 (vigor 1900-01-01). The decision is notified to the intermediary, or by notice on
the ASF website if whereabouts are unknown. -/
def formaNotificacao (paradeiroConhecido : Bool) : FormaNotificacao :=
  if paradeiroConhecido then .aoMediador else .editalNoSitioDaASF

/-- Ninety days without contact are not enough, ninety-one are. -/
theorem contacto_90_dias (f : FundamentosCancelamento)
    (h0 : f.pedido = none) (h1 : f.morteOuDissolucao = false) (h2 : f.declaracoesFalsas = false)
    (h3 : f.faltaSuperveniente = false) (h4 : f.sancaoAcessoria = false) (h5 : f.incumpriuDispersao = false) :
    (cancelado { f with diasSemContacto := 90 } = false) ∧ (cancelado { f with diasSemContacto := 91 } = true) := by
  simp [cancelado, h0, h1, h2, h3, h4, h5]

/-! ## Annex 67: effects on the portfolio -/

/-- Source: Lei 7/2019 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Last day for the insurer to tell the policyholders of the transfer
of the contracts to it and of their right to appoint an intermediary: 10 days from the day the suspension or cancellation takes
effect. -/
def limiteComunicacaoTomadores (efeito : Date) : Date := efeito.addDays 10

/-- What the policyholder's contract is attached to. -/
inductive Titular
  | empresaDeSeguros | mediadorOriginal | outroMediador
  deriving DecidableEq, Repr

/-- Source: Lei 7/2019 [anexo] art. 67 n.º 1 and 2 (vigor 1900-01-01). On suspension or cancellation the contracts pass to the insurer.
When the ASF lifts a suspension, the original intermediary takes them back, unless the policyholder has meanwhile chosen another. -/
def titularDoContrato (cancelamento suspensaoLevantada tomadorEscolheuOutro : Bool) : Titular :=
  if tomadorEscolheuOutro then .outroMediador
  else if !cancelamento && suspensaoLevantada then .mediadorOriginal
  else .empresaDeSeguros

/-- After a cancellation the original intermediary never recovers the contracts. -/
theorem cancelamento_nunca_devolve (levantada escolheu : Bool) :
    titularDoContrato true levantada escolheu ≠ .mediadorOriginal := by
  cases levantada <;> cases escolheu <;> simp [titularDoContrato]

/-- A suspension still running leaves the contracts with the insurer, unless the policyholder named another. -/
theorem suspensao_em_curso (escolheu : Bool) :
    titularDoContrato false false escolheu = if escolheu then .outroMediador else .empresaDeSeguros := by
  cases escolheu <;> simp [titularDoContrato]

/-! ## Annex 83, 90, 92, 95, 96, 97: communications with the authorities of other Member States -/

/-- Source: Lei 7/2019 [anexo] art. 83 n.º 2 (vigor 1900-01-01). Last day for the ASF to tell the home authority that the conditions
of general interest are published, one month from receiving the communication about a branch. -/
def limiteInformacaoSucursal (rececao : Date) : Date := addMonths rececao 1

/-- Source: Lei 7/2019 [anexo] art. 90 (vigor 1900-01-01). Last day for the ASF to pass on the information to the host authorities
in free provision of services: one month from receiving the communication. -/
def limiteTransmissaoServicos (rececao : Date) : Date := addMonths rececao 1

/-- Source: Lei 7/2019 [anexo] art. 92 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. A change is communicated in time if the communication is made at
least one month before the change takes effect. -/
def alteracaoComunicadaEmTempo (comunicacao efeito : Date) : Bool :=
  decide (comunicacao ≤ mesesAntes efeito 1)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : alteracaoComunicadaEmTempo ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 7/2019 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Last day for the ASF to tell the host authority of a change:
one month after it learned of it. -/
def limiteInformacaoAlteracao (conhecimento : Date) : Date := addMonths conhecimento 1

/-- Source: Lei 7/2019 [anexo] art. 95 n.º 1 (vigor 1900-01-01). Last day for the ASF to pass on the information to the host
authorities in freedom of establishment: one month from receiving the communication. -/
def limiteTransmissaoEstabelecimento (rececao : Date) : Date := addMonths rececao 1

/-- What the ASF does with the communication of an intermediary who wants to set up a branch. -/
inductive DecisaoASF
  | transmite | recusa
  deriving DecidableEq, Repr

/-- Source: Lei 7/2019 [anexo] art. 96 n.º 1 (vigor 1900-01-01). With reason to doubt the organisation or the financial situation
the ASF does not pass the communication on. -/
def decisaoSobreComunicacao (motivosParaDuvidar : Bool) : DecisaoASF :=
  if motivosParaDuvidar then .recusa else .transmite

/-- Source: Lei 7/2019 [anexo] art. 96 n.º 2 (vigor 1900-01-01). Last day for the ASF to give the intermediary its reasons for
refusing: one month from the date of the communication to the ASF. -/
def limiteRazoesRecusa (comunicacao : Date) : Date := addMonths comunicacao 1

/-- The limit of annex 95 n.º 1 runs from receipt and that of annex 96 n.º 2 from the date of the communication: a communication
made on 31 January and received on 1 March gives the ASF until 28 February to explain a refusal and until 1 April to pass it on. -/
theorem prazos95_96_distintos :
    limiteRazoesRecusa ⟨2026, 1, 31⟩ = ⟨2026, 2, 28⟩ ∧ limiteTransmissaoEstabelecimento ⟨2026, 3, 1⟩ = ⟨2026, 4, 1⟩ := by
  decide +kernel

/-- Source: Lei 7/2019 [anexo] art. 97 n.º 1 and 2 (vigor 1900-01-01). The intermediary may set up the branch and start once the ASF has
told it of the conditions of the host State, or, if the host authority did not communicate within one month of receiving the
communication, from the day after that month. `recebidaPeloHospede` is the day the host authority received it (none if it was
never passed on), `respostaDoHospede` the day it answered, `comunicacaoDaASF` the day the ASF told the intermediary. -/
def podeIniciar (comunicacaoDaASF recebidaPeloHospede respostaDoHospede : Option Date) (hoje : Date) : Bool :=
  comunicacaoDaASF.any (fun d => decide (d ≤ hoje)) ||
    recebidaPeloHospede.any (fun r => !respostaDoHospede.any (fun a => decide (a ≤ addMonths r 1)) && decide (addMonths r 1 < hoje))

/-- A branch refused (and so never received by the host authority) can never start by silence. -/
theorem sem_transmissao_sem_silencio (c resp : Option Date) (hoje : Date) :
    podeIniciar c none resp hoje = c.any (fun d => decide (d ≤ hoje)) := by
  simp [podeIniciar]

/-- Silence ends the wait on the day after the month, and not before, even without word from the ASF. -/
theorem silencio_um_mes :
    podeIniciar none (some ⟨2026, 1, 15⟩) none ⟨2026, 2, 15⟩ = false ∧
    podeIniciar none (some ⟨2026, 1, 15⟩) none ⟨2026, 2, 16⟩ = true := by
  decide +kernel

/-! ## Annex 112 to 114: classes and frames of the coimas -/

/-- Source: Lei 7/2019 [anexo] art. 112 (vigor 1900-01-01). Simple infraction: 350 € to 30 000 € for a natural person, 1000 € to
150 000 € for a legal person. -/
def quadroSimples : Pessoa → Coima
  | .singular => ⟨35000, 3000000⟩
  | .coletiva => ⟨100000, 15000000⟩

/-- Source: Lei 7/2019 [anexo] art. 113 (vigor 1900-01-01). Grave infraction: 1000 € to 500 000 € for a natural person, 3000 € to
2 500 000 € for a legal person. -/
def quadroGrave : Pessoa → Coima
  | .singular => ⟨100000, 50000000⟩
  | .coletiva => ⟨300000, 250000000⟩

/-- Source: Lei 7/2019 [anexo] art. 114 n.º 1 (vigor 1900-01-01). Very grave infraction: 3000 € to 1 000 000 € for a natural person,
6000 € to 5 000 000 € for a legal person. -/
def quadroMuitoGrave : Pessoa → Coima
  | .singular => ⟨300000, 100000000⟩
  | .coletiva => ⟨600000, 500000000⟩

/-- The frame of a class. -/
def quadro : Gravidade → Pessoa → Coima
  | .simples => quadroSimples
  | .grave => quadroGrave
  | .muitoGrave => quadroMuitoGrave

/-- The letter `c` repeated `k` times. -/
def rep (c : Char) (k : Nat) : String := String.mk (List.replicate k c)

/-- The alíneas of annex 112: `a` to `r`. -/
def alineas112 : List String :=
  (List.range 18).map fun i => rep (Char.ofNat ('a'.toNat + i)) 1

/-- The alíneas of annex 113: `a` to `z`, `aa` to `zz`, `aaa` to `sss`. -/
def alineas113 : List String :=
  ((List.range 26).map fun i => rep (Char.ofNat ('a'.toNat + i)) 1) ++
  ((List.range 26).map fun i => rep (Char.ofNat ('a'.toNat + i)) 2) ++
  ((List.range 19).map fun i => rep (Char.ofNat ('a'.toNat + i)) 3)

/-- Source: Lei 7/2019 [anexo] art. 114 n.º 2 (vigor 1900-01-01). The alíneas of annex 113 that become muito grave when the
products are insurance-based investment products. Alínea g) of annex 112 is added separately in `gravidadeEfetiva`. -/
def alineas114n2 : List String :=
  ["d", "i", "j", "l", "m", "n", "r", "s", "t", "u", "w", "x", "y", "z", "aa", "bb", "cc", "dd", "ff", "gg", "hh", "ii", "jj",
   "oo", "uu", "vv"]

/-- Source: Lei 7/2019 [anexo] art. 114 n.º 2 (vigor 1900-01-01). The class of an infraction defined in annex 112 (simples) or
113 (grave) at the given alínea: muito grave if the product is an insurance-based investment product and the alínea is
112 g) or one of those listed for 113. -/
def gravidadeEfetiva (artigo : Gravidade) (alinea : String) (produtoDeInvestimento : Bool) : Gravidade :=
  if produtoDeInvestimento &&
      ((artigo == .simples && alinea == "g") || (artigo == .grave && alineas114n2.contains alinea)) then .muitoGrave
  else artigo

/-- Every alínea cited by annex 114 n.º 2 exists in annex 113, and alínea g) exists in annex 112. -/
theorem alineas114n2_existem : (∀ a ∈ alineas114n2, a ∈ alineas113) ∧ "g" ∈ alineas112 := by
  decide +kernel

/-- Annex 113 has 71 alíneas. -/
theorem alineas113_71 : alineas113.length = 71 := by decide +kernel

/-- The frames grow from one class to the next, for either kind of person, both minimum and maximum. -/
theorem quadros_crescem (p : Pessoa) :
    (quadroSimples p).min < (quadroGrave p).min ∧ (quadroGrave p).min < (quadroMuitoGrave p).min ∧
    (quadroSimples p).max < (quadroGrave p).max ∧ (quadroGrave p).max < (quadroMuitoGrave p).max := by
  cases p <;> decide

/-- The frames of the classes overlap: the minimum of the next class is below the maximum of the previous one. The class is
therefore fixed by the conduct and not by the amount. -/
theorem quadros_sobrepoem (p : Pessoa) :
    (quadroGrave p).min < (quadroSimples p).max ∧ (quadroMuitoGrave p).min < (quadroGrave p).max := by
  cases p <;> decide

/-- A legal person's frame is above that of a natural person in the same class. -/
theorem coletiva_acima_singular (g : Gravidade) :
    (quadro g .singular).min < (quadro g .coletiva).min ∧ (quadro g .singular).max < (quadro g .coletiva).max := by
  cases g <;> decide

/-- Annex 114 n.º 2 raises the minimum and the maximum of the coima for every person, for the infractions it lists. -/
theorem muito_grave_eleva_minimo (p : Pessoa) :
    (quadroSimples p).min < (quadroMuitoGrave p).min ∧ (quadroGrave p).min < (quadroMuitoGrave p).min ∧
    (quadroSimples p).max < (quadroMuitoGrave p).max ∧ (quadroGrave p).max < (quadroMuitoGrave p).max := by
  cases p <;> decide

/-- The effective class is never lower than the class of the article. -/
theorem gravidadeEfetiva_nao_reduz (artigo : Gravidade) (a : String) (ibip : Bool) :
    (quadro artigo .singular).max ≤ (quadro (gravidadeEfetiva artigo a ibip) .singular).max ∧
    (quadro artigo .coletiva).max ≤ (quadro (gravidadeEfetiva artigo a ibip) .coletiva).max := by
  unfold gravidadeEfetiva
  split <;> cases artigo <;> decide

/-- Without insurance-based investment products the class is that of the article. -/
theorem sem_ibip (artigo : Gravidade) (a : String) : gravidadeEfetiva artigo a false = artigo := by
  simp [gravidadeEfetiva]

/-- Outside annex 112 g) and the listed alíneas of annex 113 (e.g. 113 a)), the product does not matter. -/
theorem ibip_nao_afeta_outras : gravidadeEfetiva .grave "a" true = .grave ∧ gravidadeEfetiva .simples "a" true = .simples ∧
    gravidadeEfetiva .simples "g" true = .muitoGrave ∧ gravidadeEfetiva .grave "d" true = .muitoGrave := by
  decide +kernel

/-! ## Annex 107: repeat offences -/

/-- Source: Lei 7/2019 [anexo] art. 107 n.º 1 (vigor 1900-01-01). A repeat offender: a new infraction of this regime, after a
conviction that became definitive for a previous infraction of the same regime, with five years from that previous practice not
completed (the anniversary day still counts). -/
def reincidente (anterior : Date) (definitivaEm : Option Date) (mesmoRegime : Bool) (nova : Date) : Bool :=
  mesmoRegime && definitivaEm.any (fun d => decide (d < nova)) && decide (nova ≤ addMonths anterior 60)

/-- Source: Lei 7/2019 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Both limits of the coima are raised by one third. The result is
in thirds of a cent: `4/3` of the limit in cents is `4 × limit` thirds. -/
def quadroReincidenteEmTercos (c : Coima) : Int × Int := (c.min * 4, c.max * 4)

/-- The raised frame of a class stays below the minimum and the maximum of the next class (in thirds of a cent). -/
theorem reincidencia_nao_muda_de_classe (p : Pessoa) :
    (quadroReincidenteEmTercos (quadroSimples p)).2 < (quadroGrave p).max * 3 ∧
    (quadroReincidenteEmTercos (quadroGrave p)).2 < (quadroMuitoGrave p).max * 3 ∧
    (quadroReincidenteEmTercos (quadroSimples p)).1 < (quadroGrave p).min * 3 ∧
    (quadroReincidenteEmTercos (quadroGrave p)).1 < (quadroMuitoGrave p).min * 3 := by
  cases p <;> decide

/-- The limits raised by a third are never below the ordinary ones (times three, as they are in thirds). -/
theorem reincidencia_eleva (c : Coima) (h : 0 ≤ c.min) (h' : 0 ≤ c.max) :
    c.min * 3 ≤ (quadroReincidenteEmTercos c).1 ∧ c.max * 3 ≤ (quadroReincidenteEmTercos c).2 := by
  unfold quadroReincidenteEmTercos
  have key : ∀ x : Int, 0 ≤ x → x * 3 ≤ x * 4 := by intro x hx; omega
  exact ⟨key _ h, key _ h'⟩

/-- The last day of the five years: a practice on the anniversary day is still a repeat, the day after is not. -/
theorem reincidencia_marco_cinco_anos :
    reincidente ⟨2020, 3, 10⟩ (some ⟨2021, 1, 1⟩) true ⟨2025, 3, 10⟩ = true ∧
    reincidente ⟨2020, 3, 10⟩ (some ⟨2021, 1, 1⟩) true ⟨2025, 3, 11⟩ = false := by
  decide +kernel

/-- A conviction that is not yet definitive, or that is definitive only after the new practice, is no basis. -/
theorem reincidencia_exige_decisao_definitiva (a n : Date) (reg : Bool) :
    reincidente a none reg n = false := by
  simp [reincidente]

/-! ## Annex 108: omitted duty -/

/-- Source: Lei 7/2019 [anexo] art. 108 n.º 1 and 2 (vigor 1900-01-01). When the infraction consists in omitting a duty and the
duty can still be performed, the sanctions and the payment of the coima do not release the infractor, and the ASF or the court
may order it to perform within a time it fixes. -/
def deveSubsiste (resultaDeOmissao cumprimentoAindaPossivel : Bool) : Bool :=
  resultaDeOmissao && cumprimentoAindaPossivel

/-- Source: Lei 7/2019 [anexo] art. 108 n.º 3 (vigor 1900-01-01). Failing to take the measures within the time fixed is an
infraction punished as muito grave. `cumpriuEm` is the day the measures were taken. -/
def incumprimentoDaOrdem (resultaDeOmissao cumprimentoAindaPossivel ordenado : Bool) (prazoFixado : Date)
    (cumpriuEm : Option Date) : Option Gravidade :=
  if deveSubsiste resultaDeOmissao cumprimentoAindaPossivel && ordenado &&
      !(cumpriuEm.any (fun d => decide (d ≤ prazoFixado))) then some .muitoGrave else none

/-- Ignoring the order moves a simple infraction to a ceiling more than 33 times higher, for either kind of person. -/
theorem ordem_incumprida_multiplica_teto (p : Pessoa) :
    33 * (quadroSimples p).max < (quadroMuitoGrave p).max := by
  cases p <;> decide

/-- Performing within the time fixed, or no order, or a duty that can no longer be performed, gives no new infraction. -/
theorem ordem_cumprida_ou_impossivel (r : Bool) (prazo : Date) (c : Option Date) (o : Bool) :
    incumprimentoDaOrdem r false o prazo c = none ∧ incumprimentoDaOrdem r true false prazo c = none ∧
    (r = true → incumprimentoDaOrdem r true true prazo (some prazo) = none) := by
  refine ⟨?_, ?_, ?_⟩
  · simp [incumprimentoDaOrdem, deveSubsiste]
  · simp [incumprimentoDaOrdem, deveSubsiste]
  · intro h
    have : decide (prazo ≤ prazo) = true := decide_eq_true (Nat.le_refl prazo.key)
    simp [incumprimentoDaOrdem, deveSubsiste, h, this]

/-! ## Annex 110: prescription -/

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 1 and 2 (vigor 1900-01-01). Start of the prescription of the procedure: the day fixed by
the Código Penal (an input), or, if the facts were concealed, the day the ASF learned of them. -/
def inicioPrescricao (inicioPenal : Date) (ocultacao : Bool) (conhecimentoDaASF : Date) : Date :=
  if ocultacao then conhecimentoDaASF else inicioPenal

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 4, 5 and 6 (vigor 1900-01-01). Maximum length in months of the suspension for an appeal: 30
for a simple infraction, 60 (five years) for a grave or very grave one, doubled if there was an appeal to the Tribunal
Constitucional. -/
def maximoSuspensaoMeses (g : Gravidade) (recursoAoTC : Bool) : Nat :=
  (match g with | .simples => 30 | _ => 60) * (if recursoAoTC then 2 else 1)

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 3 (vigor 1900-01-01). Days of suspension: from the notification of the preliminary
examination of the appeal until the notification of the final decision (`fim`; the day of assessment if not yet notified),
with the maximum of n.º 4 to 6. -/
def diasSuspensos (exame fim : Date) (g : Gravidade) (recursoAoTC : Bool) : Nat :=
  min (fim.toDays - exame.toDays) ((addMonths exame (maximoSuspensaoMeses g recursoAoTC)).toDays - exame.toDays)

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 1, 2, 3 (vigor 1900-01-01). Last day (as a day number) on which the procedure for the
infraction can still be pursued: five years from the start, plus the days of suspension of the appeal, if any. Other causes of
suspension or interruption are not included. -/
def ultimoDiaDoProcedimento (inicio : Date) (g : Gravidade) (recursoAoTC : Bool) (suspensao : Option (Date × Date)) : Nat :=
  (addMonths inicio 60).toDays + (suspensao.map fun s => diasSuspensos s.1 s.2 g recursoAoTC).getD 0

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 1 (vigor 1900-01-01). The procedure has prescribed on `hoje` if the last day has passed. -/
def procedimentoPrescrito (inicio : Date) (g : Gravidade) (recursoAoTC : Bool) (suspensao : Option (Date × Date))
    (hoje : Date) : Bool :=
  decide (ultimoDiaDoProcedimento inicio g recursoAoTC suspensao < hoje.toDays)

/-- Source: Lei 7/2019 [anexo] art. 110 n.º 7 (vigor 1900-01-01). Last day on which the coima or accessory sanction can still be
enforced: five years from the day the administrative decision became definitive or the judicial decision became final. -/
def ultimoDiaDaExecucao (definitiva : Date) : Date := addMonths definitiva 60

/-- The days of suspension never exceed the maximum fixed by n.º 4 to 6. -/
theorem suspensao_limitada (exame fim : Date) (g : Gravidade) (tc : Bool) :
    diasSuspensos exame fim g tc ≤ (addMonths exame (maximoSuspensaoMeses g tc)).toDays - exame.toDays :=
  Nat.min_le_right _ _

/-- A suspension never brings the prescription forward. -/
theorem suspensao_nao_encurta (inicio : Date) (g : Gravidade) (tc : Bool) (s : Date × Date) :
    ultimoDiaDoProcedimento inicio g tc none ≤ ultimoDiaDoProcedimento inicio g tc (some s) := by
  simp [ultimoDiaDoProcedimento]

/-- The maximum suspension of a simple infraction is half that of a grave one, and the doubling by the appeal to the Tribunal
Constitucional applies to both: 30, 60, 60, 120 months. -/
theorem maximos_suspensao :
    maximoSuspensaoMeses .simples false = 30 ∧ maximoSuspensaoMeses .simples true = 60 ∧
    maximoSuspensaoMeses .grave false = 60 ∧ maximoSuspensaoMeses .muitoGrave true = 120 := by
  decide +kernel

/-- Concealment postpones the start to the day the ASF learned of the facts. -/
theorem ocultacao_adia (a b : Date) : inicioPrescricao a true b = b ∧ inicioPrescricao a false b = a := by
  simp [inicioPrescricao]

/-! ## Annex 116: accessory sanctions -/

/-- The accessory sanctions of annex 116 n.º 1, with durations in months where the text gives one. -/
inductive Sancao
  | apreensaoEPerda
  | inibicaoDeFuncoes (meses : Nat)
  | suspensaoDoDireitoDeVoto (meses : Nat)
  | suspensaoDaAtividade (meses : Nat)
  | inibicaoDeRegisto (meses : Nat)
  | cancelamentoEInibicao (meses : Nat)
  | publicacaoDaDecisao
  deriving DecidableEq, Repr

/-- Source: Lei 7/2019 [anexo] art. 116 n.º 1 (vigor 1900-01-01). Whether an accessory sanction may be applied: only together with a
coima; the inhibition of functions only to a natural person, for up to 3 years (36 months) in annex 112 and 113 and from 1 to
10 years (12 to 120 months) in annex 114; the suspension of the vote from 6 months to 3 years against a holder of a
participation in a broker or reinsurance intermediary; suspension of the activity up to 2 years; inhibition of registration,
and cancellation with inhibition, up to 10 years. -/
def sancaoAdmissivel (comCoima : Bool) (g : Gravidade) (p : Pessoa) (detentorDeParticipacao : Bool) : Sancao → Bool
  | .apreensaoEPerda => comCoima
  | .inibicaoDeFuncoes m =>
      comCoima && p == .singular &&
        (match g with
         | .muitoGrave => decide (12 ≤ m ∧ m ≤ 120)
         | _ => decide (0 < m ∧ m ≤ 36))
  | .suspensaoDoDireitoDeVoto m => comCoima && detentorDeParticipacao && decide (6 ≤ m ∧ m ≤ 36)
  | .suspensaoDaAtividade m => comCoima && decide (0 < m ∧ m ≤ 24)
  | .inibicaoDeRegisto m => comCoima && decide (0 < m ∧ m ≤ 120)
  | .cancelamentoEInibicao m => comCoima && decide (0 < m ∧ m ≤ 120)
  | .publicacaoDaDecisao => comCoima

/-- A legal person can never be inhibited from functions. -/
theorem coletiva_sem_inibicao (c : Bool) (g : Gravidade) (d : Bool) (m : Nat) :
    sancaoAdmissivel c g .coletiva d (.inibicaoDeFuncoes m) = false := by
  simp [sancaoAdmissivel]

/-- No accessory sanction without a coima. -/
theorem sem_coima_sem_sancao (g : Gravidade) (p : Pessoa) (d : Bool) (s : Sancao) :
    sancaoAdmissivel false g p d s = false := by
  cases s <;> simp [sancaoAdmissivel]

/-- The ranges of the inhibition of functions: 24 months is allowed in every class, 37 only in a very grave one, and under 12
months only outside the very grave class. -/
theorem inibicao_por_classe :
    (∀ g, sancaoAdmissivel true g .singular false (.inibicaoDeFuncoes 24) = true) ∧
    sancaoAdmissivel true .grave .singular false (.inibicaoDeFuncoes 37) = false ∧
    sancaoAdmissivel true .muitoGrave .singular false (.inibicaoDeFuncoes 37) = true ∧
    sancaoAdmissivel true .simples .singular false (.inibicaoDeFuncoes 11) = true ∧
    sancaoAdmissivel true .muitoGrave .singular false (.inibicaoDeFuncoes 11) = false := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro g; cases g <;> decide
  all_goals decide

end Law.Acts.Lei_7_2019.P002
