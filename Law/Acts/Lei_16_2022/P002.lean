import Law.Common
import Law.Comunicacoes.Lei16_2022

/-!
# Lei 16/2022 (anexo), batch 002: barring, debtor databases, set-top boxes, illicit devices, financial contribution,
# TMDP, mapping of networks

## Articles formalized
* art. 124 (barramento seletivo): n.ºs 1 to 4 and 7, as decision functions on the kind of service and the request.
* art. 126 (mecanismos de prevenção de contratação): n.º 3 d), e), h), i), n.º 4 a), n.ºs 5 and 6.
* art. 161 n.ºs 5 and 6 (notice of the transfer of local-access assets, 90 working days).
* art. 163 (obrigações de transporte): n.ºs 1, 3, 4 (five-yearly review).
* art. 164 (digital TV equipment): n.ºs 1, 2, 4, 5.
* art. 166 (dispositivos ilícitos): n.ºs 1 to 5.
* art. 167 (contribuição financeira): n.ºs 4 to 8 and 12; the brackets and the budget-balance theorems are in
  `Law.Comunicacoes.Lei16_2022` and are imported, not redefined.
* art. 169 (TMDP): n.ºs 3, 4, 5.
* art. 174 n.ºs 1, 3, 4 (areas without very-high-capacity networks).
* art. 177 n.º 2 b) (three-year retention of complaint records).

## Modelling choices and readings
* Facts the text leaves to judgment ("considerar adequado", "parte substancial", "necessário", "sempre que seja
  adequado") are `Bool` inputs. Rules that only attribute competence, list matters to be considered, or require an
  administrative act to be "eficiente, objetivo, ..." (161 n.ºs 1 to 4 and 7, 163 n.º 2, 5 and 6, 164 n.º 3 and 6, 167
  n.ºs 1 to 3, 9, 10, 11, 169 n.ºs 1, 2 and 6, 173, 174 n.ºs 2, 5 to 7, 177 n.º 1 and 2 a), 124 n.ºs 5 and 6, 126 n.ºs 1
  and 2 and 3 a) to c), f), g), j)) are left out of the definitions.
* Hours, days and working days are plain naturals as the text counts them. No calendar of closed days is applied; a
  count of "dias úteis" is an input. The caller follows art. 187 n.º 1: «à contagem dos prazos
  administrativos previstos na presente lei aplicam-se as regras constantes do artigo 87.º do Código
  do Procedimento Administrativo», which leaves out Saturdays, Sundays and holidays.
* Periods of years (art. 163 n.º 4, art. 177 n.º 2 b)): same month and day n years later. The text does not say what
  happens when that day does not exist (29 February); this module takes the last day of the month (`addYears`).
* Art. 126 n.º 6: read literally, the n.º 5 power does not apply at all to universal-service providers ("não é
  aplicável"), so `podeRecusarContrato` is false for them; the second half of n.º 6 (no refusal within the universal
  service) is then a fortiori. The right to demand guarantees is not modelled.
* Art. 126 n.º 4 a): "20 % da remuneração mínima mensal garantida" with the RMMG as a parameter (cents). The condition
  restricts the minimum that the rules of the database may fix.
* Art. 126 n.º 3 d): notified "para, em prazo não inferior a cinco dias úteis, sanar o incumprimento". Inclusion is
  lawful only after the period granted (at least 5 working days) has run.
* Art. 126 n.º 3 i): all the listed situations are alternatives that bar inclusion.
* Art. 167 n.º 8: ceased entities pay the percentage that corresponds to the previous year's relevant income, read as
  the full contribution of that bracket, with no pro-rating (the text gives none).
* Art. 169 n.º 3: the rate is in milli-percent, 0,25 % = 250; the amount stays in units of 10^-5 cent (`Law.scaled`).
* Art. 166: the crime of n.º 3 is the conduct of n.º 1 a) only. The conducts b), c) and d) are prohibited here; their
  penalty is in art. 178 (contraordenação, alíneas bbb) and uu) of the respective numbers), which is not formalized in
  this batch.
* Art. 169 n.º 4: the TMDP is owed only in municipalities where its collection was approved (input `cobrancaAprovada`).
* Art. 177 n.º 2 b): the three years are counted from the date of the record (the text does not say from when).
* Art. 164 n.º 2: "diagonal visível superior a 30 cm", modelled in millimetres, strictly greater than 300.

## Findings
None. Cross-reference oddities that are not defects of substance: art. 126 n.º 3 g) forbids use "para fins diversos dos
previstos no número anterior", but the purpose is stated in n.º 1; art. 164 n.º 5 speaks of "o requisito de
interoperabilidade previsto no número anterior", but the requirement is in n.º 3 and the right in n.º 4.

## Left out
Art. 149 and art. 173 (triage file). In the others, the matters listed under "Modelling choices".
-/

namespace Law.Acts.Lei_16_2022.P002

open Law

/-! ## Time helper -/

/-- Same month and day `n` years later; if that day does not exist it is the last day of the month (modelling
choice, the statute is silent). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

theorem daysInMonth_bounds (y m : Nat) : 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem addYears_valid (t : Date) (n : Nat) (h : t.valid = true) : (addYears t n).valid = true := by
  have hb := daysInMonth_bounds (t.y + n) t.m
  unfold Date.valid at h ⊢
  unfold addYears
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  omega

theorem addYears_lt (t : Date) (n : Nat) (h : t.valid = true) (hn : 1 ≤ n) : t < addYears t n := by
  have hb := daysInMonth_bounds t.y t.m
  unfold Date.valid Date.daysInMonth at h
  have h31 : t.d ≤ 31 := by
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    have := daysInMonth_bounds t.y t.m
    unfold Date.daysInMonth at this
    omega
  show t.key < (addYears t n).key
  unfold Date.key addYears
  simp only
  omega

/-! ## Art. 124 -/

/-- The services of art. 124: audiotext (n.º 1) and message-based value-added services (n.º 2). -/
inductive Servico124 where
  | audiotexto
  | vasMensagem (maisDeUmaMensagemOuPeriodica : Bool) (eroticoOuSexual : Bool)

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 1, n.º 2 a), b) (vigor 1900-01-01). Access to the service must be barred
(free of charge) by default: all audiotext, and message services that send more than one message or periodic or
continued messages, or have erotic or sexual content. -/
def barradoPorOmissao : Servico124 → Bool
  | .audiotexto => true
  | .vasMensagem p e => p || e

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 1, n.º 3 (vigor 1900-01-01). Activation (general or selective) of a
service that has to be barred is lawful only after a request of the end user in writing or on another durable medium. -/
def ativacaoLicita (s : Servico124) (pedidoDoUtilizador suporteEscritoOuDuradouro : Bool) : Bool :=
  !barradoPorOmissao s || (pedidoDoUtilizador && suporteEscritoOuDuradouro)

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 4 (vigor 1900-01-01). On the end user's request the company must bar
message-based value-added services within 24 hours of the request. -/
def prazoBarramentoHoras : Nat := 24

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 4 (vigor 1900-01-01). Barring done `horaBarramento` hours after the
request is in time iff within 24 hours. -/
def barramentoAtempado (horaPedido horaBarramento : Nat) : Bool :=
  horaBarramento ≤ horaPedido + prazoBarramentoHoras

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 4 (vigor 1900-01-01). The cost of a use of a service whose barring was
requested may be passed on to the user only if the use happened within the 24 hours; no cost "após esse prazo". -/
def custoImputavel (horaPedido horaUso : Nat) : Bool :=
  horaUso ≤ horaPedido + prazoBarramentoHoras

/-- Source: Lei 16/2022 [anexo] art. 124 n.º 7 (vigor 1900-01-01). When the competent authorities so determine, on
grounds of fraud or abusive use, the company must block access, case by case, and retain the interconnection revenue. -/
def deveBloquearEReter (determinadoPelasAutoridades fundamentoFraudeOuAbuso : Bool) : Bool :=
  determinadoPelasAutoridades && fundamentoFraudeOuAbuso

/-- A barred service cannot be switched on without a request, whatever the medium. -/
theorem ativacao_sem_pedido (s : Servico124) (h : barradoPorOmissao s = true) (suporte : Bool) :
    ativacaoLicita s false suporte = false := by
  simp [ativacaoLicita, h]

/-! ## Art. 126 -/

/-- Situation of an end user with respect to the shared database of art. 126. -/
structure Devedor where
  divida : Int
  /-- Period (working days) granted in the notification before inclusion; `none` if never notified. -/
  prazoConcedidoDiasUteis : Option Nat
  diasUteisDecorridos : Nat
  pagou : Bool
  divida_naoExigivel : Bool
  comprovouInexistenciaOuInexigibilidade : Bool
  contestacaoEmAnalise : Bool
  cumpreAcordoDePagamento : Bool
  invocouExcecaoNaoCumprimento : Bool
  reclamouOuImpugnouFaturacao : Bool

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 4 a) (vigor 1900-01-01). The minimum debt fixed by the database rules is
admissible only if it is not less than 20 % of the RMMG (all in cents): `minimo ≥ 20 % · rmmg`. -/
def minimoAdmissivel (rmmg minimo : Int) : Bool := 20 * rmmg ≤ 100 * minimo

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 3 d) (vigor 1900-01-01). Before inclusion the user must have been
notified with a period of at least five working days to settle, and that period must have run. -/
def notificacaoPrevia (d : Devedor) : Bool :=
  match d.prazoConcedidoDiasUteis with
  | none => false
  | some p => 5 ≤ p && p ≤ d.diasUteisDecorridos

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 3 i) (vigor 1900-01-01). No inclusion of users who showed that the debt
does not exist or is not enforceable, while the company analyses the contest, while a payment agreement is being
complied with, or who invoked the exception of non-performance or complained about or challenged the invoice. -/
def inclusaoVedada (d : Devedor) : Bool :=
  d.comprovouInexistenciaOuInexigibilidade || d.contestacaoEmAnalise || d.cumpreAcordoDePagamento ||
    d.invocouExcecaoNaoCumprimento || d.reclamouOuImpugnouFaturacao

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 3 h) (vigor 1900-01-01). All data must be deleted at once after payment,
after the debt is shown not to be enforceable (e.g. prescription), or when the amount is below the minimum of n.º 4 a). -/
def deveEliminar (minimo : Int) (d : Devedor) : Bool :=
  d.pagou || d.divida_naoExigivel || decide (d.divida < minimo)

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 3 d), h), i), n.º 4 a) (vigor 1900-01-01). A user may be included iff the
debt reaches the minimum, the prior notification period has run, no situation of i) applies and the data would not have to
be deleted under h). -/
def podeIncluir (minimo : Int) (d : Devedor) : Bool :=
  decide (minimo ≤ d.divida) && notificacaoPrevia d && !inclusaoVedada d && !deveEliminar minimo d

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 3 e) (vigor 1900-01-01). The user must be told of the inclusion within
five days. -/
def informacaoAtempada (diasDesdeInclusao : Nat) : Bool := diasDesdeInclusao ≤ 5

/-- Source: Lei 16/2022 [anexo] art. 126 n.º 5, n.º 6 (vigor 1900-01-01). A company may refuse a contract with a user who
owes sums from earlier contracts (with it or another company), unless the user proves the exception of non-performance
or complained or challenged the invoice. Services excluded from the article (interpersonal services independent of
numbers, machine-to-machine transmission) are outside the power; a universal-service provider cannot refuse within the
universal service (it may demand guarantees). -/
def podeRecusarContrato (servicoExcluido : Bool) (dividaAnterior : Int)
    (comprovouExcecao reclamouOuImpugnou : Bool) (prestadorUniversal noAmbitoUniversal : Bool) : Bool :=
  !servicoExcluido && decide (0 < dividaAnterior) && !(comprovouExcecao || reclamouOuImpugnou) &&
    !(prestadorUniversal && noAmbitoUniversal)

/-- Inclusion needs the debt to reach the minimum, and the minimum is itself bounded below by 20 % of the RMMG: so an
included debt is at least 20 % of the RMMG. -/
theorem incluir_implica_20pc_rmmg (rmmg minimo : Int) (d : Devedor)
    (hm : minimoAdmissivel rmmg minimo = true) (h : podeIncluir minimo d = true) :
    20 * rmmg ≤ 100 * d.divida := by
  simp only [minimoAdmissivel, decide_eq_true_eq] at hm
  simp only [podeIncluir, Bool.and_eq_true, decide_eq_true_eq] at h
  trace_state
  omega

/-- Inclusion always follows a notification period of at least five working days that has already run. -/
theorem incluir_implica_prazo (minimo : Int) (d : Devedor) (h : podeIncluir minimo d = true) :
    ∃ p, d.prazoConcedidoDiasUteis = some p ∧ 5 ≤ p ∧ p ≤ d.diasUteisDecorridos := by
  simp only [podeIncluir, Bool.and_eq_true] at h
  have h2 := h.1.1.2
  simp only [notificacaoPrevia] at h2
  split at h2
  · simp at h2
  · rename_i p hp
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
    exact ⟨p, hp, h2.1, h2.2⟩

/-- A user who must have the data deleted cannot be included. -/
theorem eliminar_exclui_inclusao (minimo : Int) (d : Devedor) (h : deveEliminar minimo d = true) :
    podeIncluir minimo d = false := by
  simp [podeIncluir, h]

/-- The refusal of n.º 5 has no minimum amount: any positive debt suffices. For any RMMG above 5 cents and any admissible
minimum, a debt of one cent can justify refusing the contract but never an inclusion in the database. -/
theorem recusa_sem_limiar (rmmg minimo : Int) (hr : 5 < rmmg) (hm : minimoAdmissivel rmmg minimo = true)
    (d : Devedor) (hd : d.divida = 1) :
    podeRecusarContrato false 1 false false false false = true ∧ podeIncluir minimo d = false := by
  refine ⟨by decide, ?_⟩
  simp only [minimoAdmissivel, decide_eq_true_eq] at hm
  have : minimo ≤ d.divida ↔ minimo ≤ 1 := by rw [hd]
  have h2 : ¬ minimo ≤ 1 := by omega
  simp [podeIncluir, this, h2]

/-- A universal-service provider can never refuse a contract within the universal service. -/
theorem prestador_universal_nao_recusa (ex : Bool) (div : Int) (c r : Bool) :
    podeRecusarContrato ex div c r true true = false := by
  simp [podeRecusarContrato]

/-! ## Art. 161 -/

/-- Source: Lei 16/2022 [anexo] art. 161 n.º 5 (vigor 1900-01-01). The transfer of all or a substantial part of the local
access network assets to a distinct legal entity with a different owner must be notified to the ARN. -/
def cedenciaComunicavel (totalOuParteSubstancial entidadeDistinta proprietarioDiferente : Bool) : Bool :=
  totalOuParteSubstancial && entidadeDistinta && proprietarioDiferente

/-- Source: Lei 16/2022 [anexo] art. 161 n.º 5 (vigor 1900-01-01). Minimum notice: 90 working days before the planned date. -/
def antecedenciaMinimaDiasUteis : Nat := 90

/-- Source: Lei 16/2022 [anexo] art. 161 n.º 5 (vigor 1900-01-01). The notice given `dias` working days before the
planned date is in time iff at least 90. -/
def comunicacaoCedenciaAtempada (dias : Nat) : Bool := antecedenciaMinimaDiasUteis ≤ dias

/-- Source: Lei 16/2022 [anexo] art. 161 n.º 6 (vigor 1900-01-01). The notification must carry the identity of the
beneficiaries, the contractual terms and conditions, and how universal-service obligations will be met. -/
def comunicacaoCedenciaCompleta (beneficiarios termos formaDeCumprimento : Bool) : Bool :=
  beneficiarios && termos && formaDeCumprimento

/-! ## Art. 163 -/

/-- Source: Lei 16/2022 [anexo] art. 163 n.º 1, n.º 3 (vigor 1900-01-01). The ARN may impose must-carry only when a
significant number of end users use the network as their main means of reception and the obligation is necessary for
clearly defined general-interest objectives, proportional and transparent. -/
def podeImporTransporte (numeroSignificativoDeUtilizadores necessarioParaInteresseGeral proporcional transparente : Bool) :
    Bool :=
  numeroSignificativoDeUtilizadores && necessarioParaInteresseGeral && proporcional && transparente

/-- Source: Lei 16/2022 [anexo] art. 163 n.º 4 (vigor 1900-01-01). The obligations are reviewed every five years from the
last review: date of the next review. -/
def proximaRevisaoTransporte (ultimaRevisao : Date) : Date := addYears ultimaRevisao 5

/-- The next review is a valid date, later than the last one. -/
theorem proxima_revisao_posterior (t : Date) (h : t.valid = true) :
    (proximaRevisaoTransporte t).valid = true ∧ t < proximaRevisaoTransporte t :=
  ⟨addYears_valid t 5 h, addYears_lt t 5 h (by omega)⟩

/-! ## Art. 164 -/

/-- Source: Lei 16/2022 [anexo] art. 164 n.º 1 a), b) (vigor 1900-01-01). Consumer digital-TV equipment placed on the market
must decode with the common European scrambling algorithm and reproduce signals sent in clear, the latter provided, if
the equipment is rented, that the lessee complies with the contract. -/
def equipamentoConforme (descodificaAlgoritmoComum reproduzSinaisEmClaro alugado locatarioCumpre : Bool) : Bool :=
  descodificaAlgoritmoComum && (reproduzSinaisEmClaro || (alugado && !locatarioCumpre))

/-- Source: Lei 16/2022 [anexo] art. 164 n.º 2 (vigor 1900-01-01). A digital TV set with visible diagonal over 30 cm
(300 mm), sold or rented, must have at least one open standardised interface socket. -/
def exigeTomadaAberta (diagonalMm : Nat) (vendaOuAluguer : Bool) : Bool :=
  vendaOuAluguer && decide (300 < diagonalMm)

/-- Source: Lei 16/2022 [anexo] art. 164 n.º 4 (vigor 1900-01-01). After the end of the contract the end user may return
the equipment to the provider through a simple and free procedure, unless the provider demonstrates that the equipment is
fully interoperable with other providers' services. -/
def podeDevolverGratis (contratoCessou prestadorDemonstraInteroperabilidadeTotal : Bool) : Bool :=
  contratoCessou && !prestadorDemonstraInteroperabilidadeTotal

/-- Source: Lei 16/2022 [anexo] art. 164 n.º 5 (vigor 1900-01-01). Equipment in conformity with harmonised standards (or
parts of them) is deemed to meet the interoperability requirement covered by those standards or parts. -/
def interoperabilidadePresumida (conformeNormasHarmonizadas : Bool) : Bool := conformeNormasHarmonizadas

/-- A screen of exactly 30 cm is not covered by n.º 2; one millimetre more is. -/
theorem tomada_limiar : exigeTomadaAberta 300 true = false ∧ exigeTomadaAberta 301 true = true := by decide

/-- A lessee in breach of the rental contract releases the lessor from the reproduction of clear signals (n.º 1 b)), but
never from the decoding of n.º 1 a). -/
theorem locatario_incumpridor (alg claro : Bool) :
    equipamentoConforme alg claro true false = alg := by
  cases alg <;> simp [equipamentoConforme]

/-! ## Art. 166 -/

/-- The four prohibited activities of art. 166 n.º 1 a) to d). -/
inductive Conduta166 where
  | fabricoOuComercioDeDispositivos
  | instalacaoComercial
  | comunicacaoComercial
  | usoPrivado
  deriving DecidableEq

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 2 c) (vigor 1900-01-01). Protected service: a TV, radio or information
society service provided for remuneration and based on conditional access, or the provision of conditional access as a
service in itself. -/
def servicoProtegido (tipoAbrangido remunerado baseadoEmAcessoCondicional acessoCondicionalComoServico : Bool) : Bool :=
  (tipoAbrangido && remunerado && baseadoEmAcessoCondicional) || acessoCondicionalComoServico

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 2 a) (vigor 1900-01-01). Illicit device: equipment or software designed or
adapted to give intelligible access to a protected service without the provider's authorisation. -/
def dispositivoIlicito (concebidoOuAdaptadoParaAcesso semAutorizacao servicoProt : Bool) : Bool :=
  concebidoOuAdaptadoParaAcesso && semAutorizacao && servicoProt

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 1 a) to d) (vigor 1900-01-01). Each of the four activities is prohibited
when it concerns an illicit device. -/
def atividadeProibida (_ : Conduta166) (ilicito : Bool) : Bool := ilicito

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 3 (vigor 1900-01-01). Only the acts of alínea a) are a crime, and only if
no more serious penalty applies to the case. -/
def constituiCrime (c : Conduta166) (ilicito penaMaisGraveAplicavel : Bool) : Bool :=
  decide (c = .fabricoOuComercioDeDispositivos) && atividadeProibida c ilicito && !penaMaisGraveAplicavel

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 3 (vigor 1900-01-01). Maximum prison term: 3 years (36 months); a fine is
the alternative. -/
def penaMaximaPrisaoMeses : Nat := 36

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 4 (vigor 1900-01-01). Attempt is punishable. -/
def tentativaPunivel : Bool := true

/-- Source: Lei 16/2022 [anexo] art. 166 n.º 5 (vigor 1900-01-01). Criminal proceedings require a complaint. -/
def podeHaverProcedimento (c : Conduta166) (ilicito penaMaisGrave queixa : Bool) : Bool :=
  constituiCrime c ilicito penaMaisGrave && queixa

/-- Of the four prohibited activities only the first can be a crime under this article. -/
theorem so_a_alinea_a_e_crime (c : Conduta166) (i p : Bool) (h : constituiCrime c i p = true) :
    c = .fabricoOuComercioDeDispositivos := by
  simp [constituiCrime] at h
  exact h.1.1

/-- Without a complaint there is no proceeding, whatever the conduct. -/
theorem sem_queixa_sem_procedimento (c : Conduta166) (i p : Bool) :
    podeHaverProcedimento c i p false = false := by
  simp [podeHaverProcedimento]

/-! ## Art. 167 -/

open Law.Comunicacoes.Lei16_2022 (escalao T1 contribScaled)

/-- A revenue item of a company, for the computation of the relevant income of art. 167 n.º 6. -/
structure Receita where
  /-- Amount before VAT, cents. -/
  valorSemIva : Int
  vendaDeTerminais : Bool
  outraAtividadeQueNaoComunicacoes : Bool
  transacaoIntragrupo : Bool

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 6 (vigor 2026-01-15). Relevant income: computed before VAT, without the
sale of terminal equipment, revenue from activities other than electronic communications, or intra-group transactions. -/
def contaComoRelevante (r : Receita) : Bool :=
  !r.vendaDeTerminais && !r.outraAtividadeQueNaoComunicacoes && !r.transacaoIntragrupo

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 4, n.º 6 (vigor 2026-01-15). Total relevant income (cents) of a company. -/
def rendimentosRelevantes (rs : List Receita) : Int :=
  ((rs.filter contaComoRelevante).map (·.valorSemIva)).sum

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 4, n.º 5 (vigor 2026-01-15). Contribution of a company, scaled by ∑R2: bracket
by relevant income (annex IV), flat T1 for bracket 1, t2 · R2 for bracket 2 where t2 = (C − T1·n1)/∑R2 (annex V); `C` total
administrative costs, `n1` number of bracket-1 entities, `S` = ∑R2. -/
def contribuicaoDevida (C n1 S : Int) (rs : List Receita) : Int :=
  contribScaled C n1 S (rendimentosRelevantes rs)

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 5 (vigor 2026-01-15). The value of t2 is settled in November of the year
after the one the costs and income refer to: (year, month) of settlement for year n. -/
def liquidacaoT2 (anoDosCustos : Nat) : Nat × Nat := (anoDosCustos + 1, 11)

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 7 (vigor 2026-01-15). The declaration of relevant income earned in civil year
n is due to the ARN by 30 June of the following year. -/
def prazoDeclaracao (anoDosRendimentos : Nat) : Date := ⟨anoDosRendimentos + 1, 6, 30⟩

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 7 (vigor 2026-01-15). The declaration, signed by a person with power to bind
the company, is in time iff delivered by the deadline. -/
def declaracaoAtempada (anoDosRendimentos : Nat) (entrega : Date) (assinadaPorQuemVincula : Bool) : Bool :=
  decide (entrega ≤ prazoDeclaracao anoDosRendimentos) && assinadaPorQuemVincula

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 8 (vigor 2026-01-15). An entity that ceases the activity pays the
contribution corresponding to the relevant income of the previous year (here: the same bracket rule applied to that income). -/
def contribuicaoCessacao (C n1 S : Int) (rendimentosAnoAnterior : Int) : Int :=
  contribScaled C n1 S rendimentosAnoAnterior

/-- Source: Lei 16/2022 [anexo] art. 167 n.º 12 (vigor 2026-01-15). A ministerial order may set a ceiling on the
contributive percentage (milli-percent): the applied rate is the lower of the rate and the ceiling, if one exists. -/
def percentagemAplicada (t2 : Int) (limite : Option Int) : Int :=
  match limite with
  | none => t2
  | some l => min t2 l

/-- Items excluded by n.º 6 do not change the relevant income. -/
theorem rendimentos_excluida (rs : List Receita) (r : Receita) (h : contaComoRelevante r = false) :
    rendimentosRelevantes (r :: rs) = rendimentosRelevantes rs := by
  simp [rendimentosRelevantes, h]

/-- With non-negative revenue, relevant income never exceeds total revenue before VAT. -/
theorem relevantes_le_total (rs : List Receita) (h : ∀ r ∈ rs, 0 ≤ r.valorSemIva) :
    rendimentosRelevantes rs ≤ (rs.map (·.valorSemIva)).sum := by
  induction rs with
  | nil => simp [rendimentosRelevantes]
  | cons r rs ih =>
    have h0 := h r (List.mem_cons_self ..)
    have ih' := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    by_cases hc : contaComoRelevante r = true
    · simp only [rendimentosRelevantes, List.filter_cons, hc, if_true, List.map_cons, List.sum_cons] at ih' ⊢
      omega
    · have hc' : contaComoRelevante r = false := by simpa using hc
      simp [rendimentosRelevantes, hc'] at ih' ⊢
      omega

/-- The declaration deadline (30 June) for year n always falls before the settlement of t2 (November of the same later
year), so the ARN has the declarations before it settles. -/
theorem declaracao_antes_da_liquidacao (n : Nat) :
    prazoDeclaracao n < ⟨(liquidacaoT2 n).1, (liquidacaoT2 n).2, 1⟩ := by
  show (prazoDeclaracao n).key < _
  simp only [prazoDeclaracao, liquidacaoT2, Date.key]
  omega

/-- Applying a ceiling never raises the percentage. -/
theorem limite_nao_aumenta (t2 : Int) (l : Option Int) : percentagemAplicada t2 l ≤ t2 := by
  cases l <;> simp [percentagemAplicada] <;> omega

/-! ## Art. 169 -/

/-- Source: Lei 16/2022 [anexo] art. 169 n.º 3 b) (vigor 1900-01-01). Ceiling of the TMDP percentage: 0,25 % (250 milli-percent). -/
def tmdpMaximo : Int := 250

/-- Source: Lei 16/2022 [anexo] art. 169 n.º 3 b) (vigor 1900-01-01). The percentage approved by a municipality must not
exceed 0,25 %. -/
def tmdpPercentagemValida (p : Int) : Bool := decide (0 ≤ p) && decide (p ≤ tmdpMaximo)

/-- Source: Lei 16/2022 [anexo] art. 169 n.º 3 b) (vigor 1900-01-01). The percentage must be approved by the end of
December of the year before the one it applies to. -/
def tmdpAprovacaoAtempada (aprovacao : Date) (anoDeVigencia : Nat) : Bool :=
  decide (aprovacao ≤ ⟨anoDeVigencia - 1, 12, 31⟩)

/-- Source: Lei 16/2022 [anexo] art. 169 n.º 3 a), n.º 4 (vigor 1900-01-01). TMDP due by a company for a month: the
percentage applied to the total monthly invoicing, to all end customers of the municipality, for fixed-location
services (units of 10^-5 cent); the company is responsible for payment. -/
def tmdpMensal (faturacaoMensalNoMunicipio : Int) (p : Int) : Int := scaled faturacaoMensalNoMunicipio p

/-- Source: Lei 16/2022 [anexo] art. 169 n.º 5 (vigor 1900-01-01). The State and the autonomous regions do not charge
fees for the implantation, passage or crossing of their public and private domains. -/
def estadoOuRegiaoPodeCobrar : Bool := false

/-- With an admissible percentage the TMDP is at most 0,25 % of the invoicing (in the unit of 10^-5 cent, at most
250 · invoicing), and zero invoicing gives zero. -/
theorem tmdp_limitada (f : Int) (p : Int) (hf : 0 ≤ f) (hp : tmdpPercentagemValida p = true) :
    0 ≤ tmdpMensal f p ∧ tmdpMensal f p ≤ 250 * f := by
  simp only [tmdpPercentagemValida, tmdpMaximo, Bool.and_eq_true, decide_eq_true_eq] at hp
  simp only [tmdpMensal, scaled]
  constructor
  · exact Int.mul_nonneg hf hp.1
  · calc f * p ≤ f * 250 := Int.mul_le_mul_of_nonneg_left hp.2 hf
      _ = 250 * f := Int.mul_comm _ _

/-- The TMDP is non-decreasing in the invoicing for a fixed non-negative percentage. -/
theorem tmdp_mono (f g : Int) (p : Int) (hp : 0 ≤ p) (h : f ≤ g) : tmdpMensal f p ≤ tmdpMensal g p :=
  Int.mul_le_mul_of_nonneg_right h hp

/-! ## Art. 174 -/

/-- Plan of a company for an area: deploys or intends to deploy a very-high-capacity network, or intends to upgrade an
existing network to at least 100 Mbps download. -/
structure PlanoEmpresa where
  implantouOuPretendeImplantarRCME : Bool
  atualizacaoPlaneadaMbps : Option Nat

/-- Source: Lei 16/2022 [anexo] art. 174 n.º 1 (vigor 1900-01-01). A company counts against the designation if it has
deployed or intends to deploy a very-high-capacity network, or intends to upgrade to at least 100 Mbps. -/
def contraDesignacao (p : PlanoEmpresa) : Bool :=
  p.implantouOuPretendeImplantarRCME ||
    (match p.atualizacaoPlaneadaMbps with | none => false | some v => decide (100 ≤ v))

/-- Source: Lei 16/2022 [anexo] art. 174 n.º 1 (vigor 1900-01-01). The ARN may designate a delimited area only if no
company has deployed or plans to deploy a very-high-capacity network or to upgrade to at least 100 Mbps. -/
def areaDesignavel (ps : List PlanoEmpresa) : Bool := ps.all fun p => !contraDesignacao p

/-- Source: Lei 16/2022 [anexo] art. 174 n.º 3, n.º 4 (vigor 1900-01-01). The ARN may invite companies to express
interest in a designated area; a second consultation of other companies is possible only after an expression of interest
resulted from the first. -/
def podeNovaAuscultacao (areaDesignada : Bool) (manifestacoesDeInteresse : Nat) : Bool :=
  areaDesignada && decide (0 < manifestacoesDeInteresse)

/-- A single company with a plan to upgrade to 100 Mbps or more prevents the designation. -/
theorem plano_100_impede (ps : List PlanoEmpresa) (v : Nat) (hv : 100 ≤ v) :
    areaDesignavel ({ implantouOuPretendeImplantarRCME := false, atualizacaoPlaneadaMbps := some v } :: ps) = false := by
  simp [areaDesignavel, contraDesignacao, hv]

/-- An upgrade to 99 Mbps does not count against the designation. -/
theorem plano_99_nao_conta : contraDesignacao { implantouOuPretendeImplantarRCME := false, atualizacaoPlaneadaMbps := some 99 } = false := by
  decide

/-- Removing companies from the list keeps an area designable: designability is anti-monotone in the set of plans. -/
theorem designavel_sublista (ps qs : List PlanoEmpresa) (h : areaDesignavel (ps ++ qs) = true) :
    areaDesignavel ps = true := by
  simp only [areaDesignavel, List.all_append, Bool.and_eq_true] at h ⊢
  exact h.1

/-! ## Art. 177 -/

/-- Source: Lei 16/2022 [anexo] art. 177 n.º 2 b) (vigor 1900-01-01). Records of complaints of consumers and other end
users must be kept for three years and made available to the ARN on request: the company must still hold a record dated
`registo` on `hoje` iff `hoje` is not later than three years after it. -/
def deveConservarRegisto (registo hoje : Date) : Bool := decide (hoje ≤ addYears registo 3)

/-- Records are kept for the whole period: every date from the record to its third anniversary is covered. -/
theorem conserva_ate_terceiro_aniversario (registo hoje : Date) (h : hoje ≤ addYears registo 3) :
    deveConservarRegisto registo hoje = true := by
  simp [deveConservarRegisto, h]

end Law.Acts.Lei_16_2022.P002
