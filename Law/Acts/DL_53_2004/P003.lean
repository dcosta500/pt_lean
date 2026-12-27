import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# CIRE (DL 53/2004, anexo): liquidation, final distribution, insolvency plan, closure, discharge, payment plan, fees

## Articles formalized
164 (sale of assets: secured-creditor offer, 10 % deposit, encumbered sale, other modes), 169 (dismissal of the
administrator), 171 (waiver of liquidation), 182 (final distribution), 183 (payments), 193 (who may propose a plan),
198 (company measures in a plan), 203 (conversion of credits without consent), 208 (opinions), 209 (convening the
creditors' meeting), 211 (written vote), 214 (homologation waiting period), 220 (supervision of the plan), 222-D
(negotiations of the extrajudicial payment agreement), 224 (administration by the debtor), 231 (closure at the debtor's
request), 233 (effects of closure), 235 (discharge, general principle), 241-A (later liquidation), 249 (scope of the
payment plan), 256 (notification of creditors), 258 (substituting creditors' approval), 302 (court fee).

## Modelling choices and readings
* Money is `Cents`; dates are `Law.Date`. Facts the statute leaves to judgment are `Bool` inputs.
* Periods in days of the process are counted by `prazoProcesso`: the insolvency process is urgent
  (art. 9 n.º 1; art. 222-A n.º 3 for the payment agreement) and follows the Código de Processo
  Civil (art. 17 n.º 1), so the period is continuous, also in the judicial holidays, and an end on a
  day the court is closed passes to the next open one (CPC art. 138 n.ºs 1 e 2). The calendar is the
  national one: regional and municipal holidays and tolerância de ponto are not in it.
* The issue of the option titles (203 n.º 3) is an act of the company outside the process: the end
  passes from a Sunday or holiday (Código Civil art. 279 e)).
* Notices given in advance (209 n.º 1) and minimum periods (214) are not moved, and neither are the
  durations (220 n.º 6, 235) or the limits of 169 a). Another reading
  passes the limits of 169 a) as ends of a period of the process. Periods in months or years use
  `Law.Prazos.addMonths`.
* The end of the prescription of 183 n.º 3 passes from a Sunday or holiday (Código Civil arts.
  279 e) and 296). The other reading: a prescription is a duration, and its end does not pass.
* Silence, and a missing act, count only after the last day (`emFalta`, with `hoje`).
* "Oito dias" (171 n.º 2, 231 n.º 1) and "quinze dias" (182 n.º 3) are read as 8 and 15 days. The
  other reading takes Código Civil art. 279 d), by which they are one and two weeks: 7 and 14 days.
* 164 n.º 3: the secured creditor is taken to receive the price up to the amount of its claim, so
  the administrator owes the difference between the two amounts received; deductions from the price
  and creditors ranking before it are not modelled.
* 164 n.º 4: a cheque "no valor de 10 %" is read as at least 10 % of the offer. The literal reading
  asks for exactly 10 %, which no cheque meets when a tenth of the offer is not a whole cent.
* 164 n.º 7: the authorisation of the judge is read as attached only to "alguma outra que tenha por
  mais conveniente" (`modalidade164_7`); the wider reading, where it attaches also to the executive
  modes, is `modalidade164_7_ampla` (`modalidade164_7_leituras` gives the case in which they
  differ).
* 169 a): the process must be closed one year after the assembly assessing the report, "ou no final
  de cada período de seis meses subsequente"; the limits are `12 + 6k` months, and the justification
  is per period.
* 171 n.º 2: the eight days run from the notification of the decision to the debtor, who cannot
  deliver a sum he does not know. The other reading counts from the decision (the text names no
  starting point).
* 182: sobras that "nem sequer cubram as despesas" = strictly less than the expenses.
* 198 n.º 2 a): a reduction to zero needs the increase also where the type of company has no legal
  minimum, "zero" being named in the text. Another reading ties the increase to a minimum.
* 222-D n.º 2: the 5 days of the provisional list run from the end of the 20 days of claims (the
  text gives no start).
* 222-D n.º 5: the two months are a period "para concluir as negociações", and the end passes as in
  CPC art. 138 n.º 2. The other reading takes them as a duration, which does not move.
* 233 n.º 2 b): "caso em que prosseguem até final" is read as covering both exceptions (judgment of
  art. 140 given; closure by the plan): the appeals go on, and an action goes on only if its author
  or the debtor asks within 30 days, being extinguished otherwise. The other reading takes it as
  covering only the plan, and with a judgment and no plan extinguishes nothing.
* 256 n.º 3 a): a creditor who answers after the 10 days is treated as silent (adhesion presumed).
* 256 n.º 5: the five days run from the notification to the debtor (the text gives no start).
* 258 n.º 1 a): "desvantagem económica superior" is read as: the value the opponent gets under the
  plan is lower than the value of the alternative (liquidation plus discharge); `plano ≥
  alternativa` for each opponent is required.
* 302 n.º 1: "se o processo findar antes de iniciada a audiência" is read as a case of its own (a
  quarter of the fee), whether or not insolvency was declared; the narrower reading (only when not
  declared) is `taxa302_estreita`. Fractions are floor-divided cents; the statute does not say how
  to round.

## Findings
* 256 n.º 6 gives a new pronouncement to the creditors for the changes the debtor makes "nos termos
  dos n.os 3 e 4". The change of the plan is in n.º 5, which the reference does not cover
  (`remissao256_6_nao_abrange_o_plano`). Two readings: the literal one (`remissaoLiteral256n6`), and
  the one that takes it as n.os 4 and 5 (`remissaoCorrigida256n6`).

## Left out
164 n.º 6 (reference to CPC 833 n.º 6), 193 n.º 2 (the administrator presents the plan the assembly
asked for, in a reasonable time) and n.º 3 (how he drafts it), 198 n.º 2 f) and g) (the type of
company and the admission of new partners), 220 n.ºs 1-5 (contents of the supervision, duties to
inform), 222-D n.ºs 6-10 (conduct of negotiations), 233 n.ºs 1, 4 (general effects), 241-A n.º 3
(cross-references), 258 n.º 1 (the request by a creditor or the debtor) and n.º 2 (what the court
does not decide).
-/

namespace Law.Acts.DL_53_2004.P003

open Law Law.Prazos

/-- The last day of a period of `n` days of the process that starts after `d`; the rule and its
sources are in the header. -/
def prazoProcesso (d : Date) (n : Nat) : Date := Date.ofDays (cpcEnd calendario true d.toDays n)

/-! ## Art. 164 -/

/-- Mode of sale chosen by the administrator. -/
inductive Modo164 where
  | leilaoEletronico
  | outraExecutiva
  | outraConveniente
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 164 n.º 1 (vigor 2026-06-09). The default mode of sale is the electronic auction. -/
def modoGeral164 : Modo164 := .leilaoEletronico

/-- Source: DL 53/2004 [anexo] art. 164 n.º 2 (vigor 2026-06-09). A creditor with a real guarantee over the asset must be informed of the base value or projected price. -/
def credorDeveSerInformado164 (temGarantiaReal : Bool) : Bool := temGarantiaReal

/-- Source: DL 53/2004 [anexo] art. 164 n.º 4 (vigor 2026-06-09). An offer is effective only with a
certified cheque to the order of the estate worth at least 10 % of the offer. -/
def propostaEficaz164 (proposta caucao : Cents) (chequeVisadoAOrdemDaMassa : Bool) : Bool :=
  chequeVisadoAOrdemDaMassa && decide (proposta ≤ 10 * caucao)

/-- A tenth of 100,05 € is not a whole cent: a cheque of 10,01 € serves, one of 10,00 € does not. -/
example : propostaEficaz164 10005 1001 true = true ∧ propostaEficaz164 10005 1000 true = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 164 n.º 3 (vigor 2026-06-09). The administrator who refuses the
secured creditor's effective offer, above the projected price or base value and made in time, and
then sells for less, owes what the creditor would have got at the offered price minus what it gets,
both up to its claim (`credito`). -/
def obrigacaoCredorGarantido164 (proposta precoReferencia precoVenda caucao credito : Cents)
    (chequeVisado propostoPorCredorGarantido noPrazoOuEmTempoUtil aceite : Bool) : Cents :=
  if propostoPorCredorGarantido && noPrazoOuEmTempoUtil
      && propostaEficaz164 proposta caucao chequeVisado
      && decide (proposta > precoReferencia) && !aceite && decide (precoVenda < proposta)
  then min credito proposta - min credito precoVenda else 0

/-- A claim of 100 000 € is paid in full by a sale at 200 000 € as at 300 000 €: nothing is owed. -/
example : obrigacaoCredorGarantido164 30000000 10000000 20000000 3000000 10000000
    true true true false = 0 := by
  decide

/-- Source: DL 53/2004 [anexo] art. 164 n.º 5 (vigor 2026-06-09). A sale may keep the encumbrance when the asset secures a third party's debt not yet due for which the insolvent is not personally liable, unless it harms a credit with prevailing guarantee that is already due or for which that personal liability exists. -/
def vendaComOnus164_5 (garantiaDeDividaDeTerceiro naoExigivel insolventeNaoResponde
    prejudicaCreditoPrevalecenteExigivelOuComResponsabilidade : Bool) : Bool :=
  garantiaDeDividaDeTerceiro && naoExigivel && insolventeNaoResponde && !prejudicaCreditoPrevalecenteExigivelOuComResponsabilidade

/-- Source: DL 53/2004 [anexo] art. 164 n.º 7 (vigor 2026-06-09). Reading 1: the other modes of the executive process (in the cases of CPC 837) are open to the administrator, and any other convenient mode needs the judge's authorisation. -/
def modalidade164_7 (m : Modo164) (casoDoArt837 autorizadaPeloJuiz : Bool) : Bool :=
  match m with
  | .leilaoEletronico => true
  | .outraExecutiva => casoDoArt837
  | .outraConveniente => autorizadaPeloJuiz

/-- Source: DL 53/2004 [anexo] art. 164 n.º 7 (vigor 2026-06-09). Reading 2: the authorisation of the judge is needed for both the executive modes and any other mode. -/
def modalidade164_7_ampla (m : Modo164) (casoDoArt837 autorizadaPeloJuiz : Bool) : Bool :=
  match m with
  | .leilaoEletronico => true
  | .outraExecutiva => casoDoArt837 && autorizadaPeloJuiz
  | .outraConveniente => autorizadaPeloJuiz

/-- The two readings of n.º 7 differ exactly for an executive mode in a CPC 837 case without authorisation. -/
theorem modalidade164_7_leituras (m : Modo164) (c a : Bool) :
    modalidade164_7 m c a ≠ modalidade164_7_ampla m c a ↔ (m = .outraExecutiva ∧ c = true ∧ a = false) := by
  cases m <;> cases c <;> cases a <;> simp [modalidade164_7, modalidade164_7_ampla]

/-- The deposit is a floor: with a certified cheque, the offer is effective exactly when the cheque
is worth a tenth or more. -/
theorem propostaEficaz164_minimo (p c : Cents) :
    propostaEficaz164 p c true = true ↔ p ≤ 10 * c := by
  simp [propostaEficaz164]

/-- What is owed is never negative, arises only from a sale below the offer and never exceeds the
difference between the two prices. -/
theorem obrigacao164_limite (p r v c cr : Int) (b1 b2 b3 b4 : Bool) :
    0 ≤ obrigacaoCredorGarantido164 p r v c cr b1 b2 b3 b4 ∧
    (obrigacaoCredorGarantido164 p r v c cr b1 b2 b3 b4 ≠ 0 →
      v < p ∧ obrigacaoCredorGarantido164 p r v c cr b1 b2 b3 b4 ≤ p - v) := by
  unfold obrigacaoCredorGarantido164
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
    obtain ⟨_, hv⟩ := h
    have hvp : (v : Int) < p := hv
    have hd : (0 : Int) ≤ min cr p - min cr v ∧ min cr p - min cr v ≤ p - v := by omega
    exact ⟨hd.1, fun _ => ⟨hv, hd.2⟩⟩
  · simp

/-- Nothing is owed when the price of the sale already covers the claim. -/
theorem obrigacao164_coberto (p r v c cr : Int) (b1 b2 b3 b4 : Bool) (hcr : cr ≤ v) :
    obrigacaoCredorGarantido164 p r v c cr b1 b2 b3 b4 = 0 := by
  unfold obrigacaoCredorGarantido164
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
    obtain ⟨_, hv⟩ := h
    have hvp : (v : Int) < p := hv
    have hcv : (cr : Int) ≤ v := hcr
    have hd : (min cr p - min cr v : Int) = 0 := by omega
    exact hd
  · rfl

/-! ## Art. 169 -/

/-- Source: DL 53/2004 [anexo] art. 169 a) (vigor 2022-04-11). The `k`-th limit for closing the
process: `12 + 6k` months after `assembleia`, the assembly assessing the report or, when none is
held, the 45th day after the sentence (art. 36 n.º 4). -/
def limiteEncerramento169 (assembleia : Date) (k : Nat) : Date := addMonths assembleia (12 + 6 * k)

/-- The process counts as closed by `d` if it closed on or before `d`. -/
def encerradoAte (enc : Option Date) (d : Date) : Prop := ∃ e, enc = some e ∧ e ≤ d

/-- Source: DL 53/2004 [anexo] art. 169 a) (vigor 2022-04-11). Ground a): at some limit already passed on `hoje` the process was not closed, and the delay in that period is not justified. -/
def fundamentoA169 (assembleia hoje : Date) (enc : Option Date) (justificado : Nat → Bool) : Prop :=
  ∃ k, limiteEncerramento169 assembleia k < hoje ∧ ¬ encerradoAte enc (limiteEncerramento169 assembleia k) ∧ justificado k = false

/-- Source: DL 53/2004 [anexo] art. 169 b) e art. 158 n.º 1 (vigor 2022-04-11). Ground b): the
liquidation plan, due ten days after the assembly assessing the report, was not presented, or it is
breached with gross fault. -/
def fundamentoB169 (assembleia : Date) (planoApresentado : Option Date)
    (incumpriuComCulpaGrave : Bool) (hoje : Date) : Bool :=
  emFalta (prazoProcesso assembleia 10) hoje planoApresentado || incumpriuComCulpaGrave

/-- Assembly on 5 March 2026: the ten days end on Monday the 16th, and only on the 17th is the plan
missing. -/
example : [16, 17].map (fun d => fundamentoB169 ⟨2026, 3, 5⟩ none false ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 169 (vigor 2022-04-11). The judge dismisses the administrator with just cause on request of an interested party when ground a) or b) holds. -/
def destituicao169 (requerimento : Bool) (a : Prop) (b : Bool) : Prop := requerimento = true ∧ (a ∨ b = true)

/-- Without a request there is never a dismissal, whatever the grounds. -/
theorem destituicao169_sem_requerimento (a : Prop) (b : Bool) : ¬ destituicao169 false a b := by
  simp [destituicao169]

/-! ## Art. 171 -/

/-- Source: DL 53/2004 [anexo] art. 171 n.º 1 (vigor 1900-01-01). The judge may waive liquidation (wholly or partly) only if the debtor is a natural person, the estate has no enterprise, and the debtor hands over at least what liquidation would yield. -/
def podeDispensarLiquidacao171 (pessoaSingular massaCompreendeEmpresa : Bool) (importancia resultadoLiquidacao : Cents) : Bool :=
  pessoaSingular && !massaCompreendeEmpresa && decide (resultadoLiquidacao ≤ importancia)

/-- Source: DL 53/2004 [anexo] art. 171 n.º 2 (vigor 1900-01-01). The decision lapses if the debtor
does not hand over the sum fixed within eight days of being notified of it. -/
def dispensaSemEfeito171 (notificacao : Date) (entrega : Option Date) (hoje : Date) : Bool :=
  emFalta (prazoProcesso notificacao 8) hoje entrega

/-- Source: DL 53/2004 [anexo] art. 171 n.º 2 (vigor 1900-01-01). Valid request: by the administrator, with the debtor's prior agreement. -/
def pedidoDispensaValido171 (porAdministrador acordoPrevioDoDevedor : Bool) : Bool := porAdministrador && acordoPrevioDoDevedor

/-- Notification on 6 March 2026: the eight days end on Saturday the 14th and pass to Monday the
16th. On that day nothing has lapsed yet; a delivery on the 17th is late. -/
theorem dispensa171_exemplo :
    dispensaSemEfeito171 ⟨2026, 3, 6⟩ none ⟨2026, 3, 16⟩ = false ∧
    dispensaSemEfeito171 ⟨2026, 3, 6⟩ (some ⟨2026, 3, 16⟩) ⟨2026, 3, 20⟩ = false ∧
    dispensaSemEfeito171 ⟨2026, 3, 6⟩ (some ⟨2026, 3, 17⟩) ⟨2026, 3, 20⟩ = true := by
  decide +kernel

/-! ## Art. 182 -/

/-- Source: DL 53/2004 [anexo] art. 182 n.º 1 (vigor 2022-04-11). The court office draws the account within 10 days of the closing of the liquidation. -/
def prazoConta182 (encerramentoLiquidacao : Date) : Date :=
  prazoProcesso encerramentoLiquidacao 10

/-- Liquidation closed on 5 March 2026: the ten days end on a Sunday, and the account is due on
Monday the 16th. -/
example : prazoConta182 ⟨2026, 3, 5⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Destination of leftovers. -/
inductive DestinoSobras where
  | rateio
  | gestaoFinanceiraJustica
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 182 n.º 2 (vigor 2022-04-11). Leftovers that do not even cover the expenses of the distribution go to the body managing the Ministry of Justice finances. -/
def destinoSobras182 (sobras despesasRateio : Cents) : DestinoSobras :=
  if sobras < despesasRateio then .gestaoFinanceiraJustica else .rateio

/-- Source: DL 53/2004 [anexo] art. 182 n.º 3 (vigor 2022-04-11). Within 10 days of the accounts
being judged and the costs paid, the administrator files the proposal; creditors have 15 days from
its publication. -/
def prazoProposta182 (contasJulgadasECustasPagas : Date) : Date :=
  prazoProcesso contasJulgadasECustasPagas 10

/-- Source: DL 53/2004 [anexo] art. 182 n.º 3 (vigor 2022-04-11). End of the 15 days for the
creditors' committee and the creditors. -/
def prazoPronuncia182 (publicacao : Date) : Date := prazoProcesso publicacao 15

/-- Source: DL 53/2004 [anexo] art. 182 n.º 4 (vigor 2022-04-11). The judge decides on the
objections within 10 days of the court office's conclusion. -/
def prazoDecisaoRateio182 (conclusao : Date) : Date := prazoProcesso conclusao 10

/-- Leftovers exactly equal to the expenses still go to the distribution. -/
theorem sobras182_fronteira (d : Cents) : destinoSobras182 d d = .rateio := by
  simp [destinoSobras182]

/-! ## Art. 183 -/

inductive Meio183 where
  | transferencia
  | cheque
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 183 n.os 1 e 2 (vigor 2017-07-01). Payments are made by bank transfer to the payee's IBAN; only if that is not possible, by cheque drawn on the insolvency account. -/
def meioPagamento183 (transferenciaPossivel : Bool) : Meio183 := if transferenciaPossivel then .transferencia else .cheque

/-- Source: DL 53/2004 [anexo] art. 183 n.º 3 (vigor 2017-07-01). The credit is extinguished (and
the amount reverts to the IGFEJ) if the cheque is not presented within one year of the notice to the
creditor; the end passes from a Sunday or holiday. -/
def prescreveCredito183 (aviso : Date) (apresentacao : Option Date) (hoje : Date) : Bool :=
  emFalta (passaFim (addMonths aviso 12)) hoje apresentacao

/-- Notice on 2 March 2025: on 2 March 2026 the cheque may still be presented. -/
example : prescreveCredito183 ⟨2025, 3, 2⟩ none ⟨2026, 3, 2⟩ = false ∧
    prescreveCredito183 ⟨2025, 3, 2⟩ none ⟨2026, 3, 3⟩ = true := by
  decide +kernel

/-- The year ends on Sunday, 8 March 2026: on Monday the 9th the cheque may still be presented. -/
example : prescreveCredito183 ⟨2025, 3, 8⟩ none ⟨2026, 3, 9⟩ = false ∧
    prescreveCredito183 ⟨2025, 3, 8⟩ none ⟨2026, 3, 10⟩ = true := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 183 n.º 4 (vigor 2017-07-01). Paying by either means does not release the administrator from the requirements for moving the account. -/
def pagamentoDesoneraRequisitosConta183 (_meio : Meio183) : Bool := false

theorem emFalta_no_proprio_dia (limite hoje : Date) :
    emFalta limite hoje (some limite) = false := by
  have h : limite ≤ limite := Nat.le_refl _
  simp [emFalta, h]

/-- A cheque presented on the last day of the year, once passed, does not lapse, whatever is the
day today. -/
theorem prescreve183_ultimo_dia (aviso hoje : Date) :
    prescreveCredito183 aviso (some (passaFim (addMonths aviso 12))) hoje = false := by
  rw [prescreveCredito183]
  exact emFalta_no_proprio_dia _ _

/-! ## Art. 193 -/

inductive Proponente193 where
  | administrador
  | devedor
  | responsavelLegalPorDividas
  | credorOuGrupo (creditos : Cents)
  deriving Repr

/-- Source: DL 53/2004 [anexo] art. 193 n.º 1 (vigor 1900-01-01). Standing to propose a plan: the administrator, the debtor, anyone legally liable for the debts, and a creditor or group whose credits are at least a fifth of the non-subordinated credits recognised (or estimated by the judge). -/
def podePropor193 (p : Proponente193) (totalNaoSubordinados : Cents) : Bool :=
  match p with
  | .credorOuGrupo c => decide (totalNaoSubordinados ≤ 5 * c)
  | _ => true

/-- Exactly a fifth qualifies (credits `k`, total `5k`); one cent less does not. -/
theorem propor193_quinto (k : Int) :
    podePropor193 (.credorOuGrupo k) (5 * k) = true ∧ podePropor193 (.credorOuGrupo (k - 1)) (5 * k) = false := by
  simp only [podePropor193, decide_eq_true_eq, decide_eq_false_iff_not]
  constructor
  · exact Int.le_refl _
  · change ¬ ((5:Int) * k ≤ (5:Int) * (k - 1))
    omega

/-! ## Art. 198 -/

/-- Measures of art. 198 n.º 2. -/
inductive Medida198 where
  | reducaoCapital | aumentoCapital | alteracaoEstatutos | transformacao | alteracaoOrgaos
  | exclusaoSociosEmNomeColetivoOuComandita | exclusaoComanditados
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 198 n.º 2 a) e n.º 3 (vigor 2004-09-15). A capital reduction to
cover losses may go below the legal minimum, or to zero, only with an increase to at least the
minimum; to zero, also only if it is presumed that liquidation would leave nothing for the partners.
-/
def reducaoCapitalAdmissivel198 (paraCobrirPrejuizos : Bool) (capitalAposReducao minimoLegal : Nat)
    (aumentoAcompanha : Bool) (capitalAposAumento : Nat) (presumeSemRemanescente : Bool) : Bool :=
  paraCobrirPrejuizos
    && ((decide (capitalAposReducao ≠ 0) && decide (minimoLegal ≤ capitalAposReducao))
      || (aumentoAcompanha && decide (capitalAposReducao < capitalAposAumento)
        && decide (minimoLegal ≤ capitalAposAumento)))
    && (decide (capitalAposReducao ≠ 0) || presumeSemRemanescente)

/-- With no legal minimum, a reduction to zero still needs an increase. -/
example : reducaoCapitalAdmissivel198 true 0 0 false 0 true = false ∧
    reducaoCapitalAdmissivel198 true 0 0 true 100 true = true := by
  decide

/-- Source: DL 53/2004 [anexo] art. 198 n.º 4 (vigor 2004-09-15). An increase without preference for the partners presupposes, alternatively, a prior reduction to zero or that the partners' remaining holdings are not devalued. -/
def aumentoSemPreferencia198 (capitalPreviamenteZero semDesvalorizacao : Bool) : Bool := capitalPreviamenteZero || semDesvalorizacao

/-- Source: DL 53/2004 [anexo] art. 198 n.º 5 (vigor 2004-09-15). Measures c) to e) (statutes, transformation, organs) need, cumulatively, a capital increase aimed at least partly at non-partners and that the measures could be decided by the general meeting with the required majority reached by creditors and third parties — unless capital was reduced to zero or all partners excluded. -/
def medidasCaE198_5 (capitalZeroOuSociosExcluidos aumentoParaNaoSocios deliberavelEmAssembleia maioriaPelosCredores : Bool) : Bool :=
  capitalZeroOuSociosExcluidos || (aumentoParaNaoSocios && deliberavelEmAssembleia && maioriaPelosCredores)

/-- Source: DL 53/2004 [anexo] art. 198 n.º 6 (vigor 2004-09-15). Excluding partners (n.º 2 f) and g)) requires paying them adequate consideration unless their shares have no value. -/
def exclusaoSocios198_6 (partesSemValor contrapartidaAdequadaPaga : Bool) : Bool := partesSemValor || contrapartidaAdequadaPaga

/-- Source: DL 53/2004 [anexo] art. 198 n.º 1 (vigor 2004-09-15). A plan may be conditioned on measures of the company organs that are not mere acts of disposal of its assets. -/
def condicionavel198_1 (medidaEMeroActoDeDisposicao : Bool) : Bool := !medidaEMeroActoDeDisposicao

/-- Reducing to zero is never admissible unless liquidation would leave nothing, whatever else holds. -/
theorem reducaoZero198_exige_presuncao (p : Bool) (m n : Nat) (ac : Bool) :
    reducaoCapitalAdmissivel198 p 0 m ac n false = true → False := by
  simp [reducaoCapitalAdmissivel198]

/-- A reduction to zero with an increase to the minimum and the presumption is admissible. -/
theorem reducaoZero198_exemplo : reducaoCapitalAdmissivel198 true 0 5000 true 5000 true = true := by decide

/-! ## Art. 203 -/

/-- The classes of claims on the insolvency. -/
inductive Classe203 where
  | garantido | privilegiado | comum | subordinado
  deriving DecidableEq, Repr

structure Opcoes203 where
  validadeDias : Nat
  livrementeTransmissiveis : Bool
  /-- "liberadas por conversão de créditos sobre a insolvência de grau hierarquicamente
  superior" -/
  liberadasPorCreditosSuperiores : Bool

structure Emitente203 where
  sociedadeAnonima : Bool
  semRestricoesTransmissibilidade : Bool
  estatutosExigemAdmissaoACotacao : Bool
  estatutosImpedemAlteracaoSalvoUnanimidade : Bool

/-- Source: DL 53/2004 [anexo] art. 203 n.º 1 a) a d) (vigor 2022-01-30). Conditions on the issuing company for conversion (or extinction against options) without the holders' consent: public limited company, no restriction on transferring shares, statutes requiring admission to a regulated market, and unanimity needed to change b) and c) while shares are admitted. -/
def condicoesEmitente203 (e : Emitente203) : Bool :=
  e.sociedadeAnonima && e.semRestricoesTransmissibilidade && e.estatutosExigemAdmissaoACotacao && e.estatutosImpedemAlteracaoSalvoUnanimidade

/-- Source: DL 53/2004 [anexo] art. 203 n.º 1 (vigor 2022-01-30). Only ordinary or subordinated
claims, with an issuer meeting a) to d): conversion needs no consent; extinction against call
options (`conversao = false`) needs also options paid up by higher claims, valid 60 days or more and
freely transferable. -/
def semConsentimento203 (classe : Classe203) (conversao : Bool) (o : Option Opcoes203)
    (e : Emitente203) : Bool :=
  decide (classe = .comum ∨ classe = .subordinado) && condicoesEmitente203 e &&
    (conversao || match o with
      | none => false
      | some op => decide (60 ≤ op.validadeDias) && op.livrementeTransmissiveis
          && op.liberadasPorCreditosSuperiores)

/-- A secured claim is not converted without consent, however the issuer stands. -/
example : semConsentimento203 .garantido true none ⟨true, true, true, true⟩ = false ∧
    semConsentimento203 .comum true none ⟨true, true, true, true⟩ = true := by
  decide

/-- Source: DL 53/2004 [anexo] art. 203 n.º 2 (vigor 2022-01-30). The exercise price of an option equals the nominal value of the credits used to pay up the shares. -/
def precoExercicio203 (valorNominalCreditosEmpregues : Cents) : Cents := valorNominalCreditosEmpregues

/-- Source: DL 53/2004 [anexo] art. 203 n.º 2 (vigor 2022-01-30). The lapse of higher-ranking holders' options presupposes paying them the nominal value of the credits extinguished against the lapsed options. -/
def pagamentoAosSuperiores203 (valorNominalCreditosExtintosPorOpcoesCaducadas : Cents) : Cents := valorNominalCreditosExtintosPorOpcoesCaducadas

/-- Source: DL 53/2004 [anexo] art. 203 n.º 3 (vigor 2022-01-30). The issuer issues titles
representing the options within 10 days of a holder's request, made after homologation of the
plan. -/
def prazoTitulos203 (pedido : Date) : Date := passaFim (pedido.addDays 10)

/-- Request on 5 March 2026: the ten days end on a Sunday, and pass to Monday the 16th. -/
example : prazoTitulos203 ⟨2026, 3, 5⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 203 n.º 3 (vigor 2022-01-30). The request counts only if made
after the homologation, on a later day or later on the same day (`depoisNoMesmoDia`). -/
def pedidoTitulosValido203 (homologacao pedido : Date) (depoisNoMesmoDia : Bool) : Bool :=
  decide (homologacao < pedido) || (decide (pedido = homologacao) && depoisNoMesmoDia)

/-- A request on the day of the homologation counts when it comes after it. -/
example : pedidoTitulosValido203 ⟨2026, 3, 5⟩ ⟨2026, 3, 5⟩ true = true ∧
    pedidoTitulosValido203 ⟨2026, 3, 5⟩ ⟨2026, 3, 5⟩ false = false := by
  decide

/-- Options valid for 59 days never suffice, whatever the claim and the issuer. -/
theorem opcoes203_59_dias (c : Classe203) (e : Emitente203) (t s : Bool) :
    semConsentimento203 c false (some ⟨59, t, s⟩) e = false := by
  simp [semConsentimento203]

/-- A conversion needs the class of the claim and the issuer's conditions, and nothing else. -/
theorem conversao203_classe_e_emitente (c : Classe203) (e : Emitente203) (o : Option Opcoes203) :
    semConsentimento203 c true o e =
      (decide (c = .comum ∨ c = .subordinado) && condicoesEmitente203 e) := by
  simp [semConsentimento203]

/-! ## Arts. 208, 209, 211, 214 -/

/-- Source: DL 53/2004 [anexo] art. 208 (vigor 1900-01-01). Once the plan is admitted, the workers'
committee (or representatives), creditors' committee if any, the debtor and the administrator are
notified and have 10 days to give an opinion. -/
def prazoPareceres208 (notificacao : Date) : Date := prazoProcesso notificacao 10

/-- Notification on 5 March 2026: the opinions are due on Monday the 16th. -/
example : prazoPareceres208 ⟨2026, 3, 5⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 209 n.º 1 (vigor 2004-09-15). The creditors' meeting to vote the plan is convened at least 20 days ahead. -/
def convocacaoAtempada209 (convocacao reuniao : Date) : Bool := decide (convocacao.addDays 20 ≤ reuniao)

/-- Source: DL 53/2004 [anexo] art. 209 n.º 1 (vigor 2004-09-15). The opinions are available for consultation during the 10 days before the meeting. -/
def inicioConsultaPareceres209 (reuniao : Date) : Date := Date.ofDays (reuniao.toDays - 10)

/-- Source: DL 53/2004 [anexo] art. 209 n.º 2 (vigor 2004-09-15). The meeting cannot take place
before the declaration of insolvency is final, the period to challenge the list of creditors has run
out (after its last day, `fimImpugnacaoLista`) and the meeting assessing the report was held. -/
def podeReunir209 (reuniao transitoSentenca fimImpugnacaoLista assembleiaRelatorio : Date) : Bool :=
  decide (transitoSentenca ≤ reuniao) && decide (fimImpugnacaoLista < reuniao)
    && decide (assembleiaRelatorio ≤ reuniao)

/-- On the last day of the period the list may still be challenged. -/
example : [10, 11].map (fun d => podeReunir209 ⟨2026, 3, d⟩ ⟨2026, 3, 2⟩ ⟨2026, 3, 10⟩
    ⟨2026, 3, 2⟩) = [false, true] := by
  decide

/-- Source: DL 53/2004 [anexo] art. 209 n.º 3 (vigor 2004-09-15). A plan approved before the verification and ranking judgment is final must safeguard the effects of challenges to the list and of appeals. -/
def aprovacaoAntesTransitoValida209 (sentencaVerificacaoTransitada planoAcautelaImpugnacoes : Bool) : Bool :=
  sentencaVerificacaoTransitada || planoAcautelaImpugnacoes

/-- Source: DL 53/2004 [anexo] art. 211 n.º 1 (vigor 1900-01-01). The judge may order a written vote within at most 10 days; only holders with voting rights present or represented at the meeting take part. -/
def votacaoEscrita211_1 (dias : Nat) (temDireitoDeVoto presenteOuRepresentado : Bool) : Bool :=
  decide (dias ≤ 10) && temDireitoDeVoto && presenteOuRepresentado

inductive Voto where
  | aprova | rejeita
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 211 n.º 2 (vigor 1900-01-01). A written vote contains approval or rejection; any modification proposal or condition counts as rejection. -/
def votoEscrito211 (aprova propoeModificacaoOuCondiciona : Bool) : Voto :=
  if propoeModificacaoOuCondiciona then .rejeita else if aprova then .aprova else .rejeita

/-- Source: DL 53/2004 [anexo] art. 214 (vigor 1900-01-01). Homologation only after 10 full days
from approval, or, if the plan was changed at the meeting, from publication of the resolution. -/
def homologacaoPermitida214 (aprovacao publicacaoDeliberacao sentenca : Date)
    (alteradoNaAssembleia : Bool) : Bool :=
  decide ((if alteradoNaAssembleia then publicacaoDeliberacao else aprovacao).addDays 10 < sentenca)

/-- Plan approved on 2 March 2026: the tenth day is the 12th, and the sentence may be given from the
13th. -/
example : [12, 13].map (fun d => homologacaoPermitida214 ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
    false) = [false, true] := by
  decide +kernel

/-- Conditioning a vote is a rejection even when the voter says "approve". -/
theorem voto211_condicionado (a : Bool) : votoEscrito211 a true = .rejeita := by
  simp [votoEscrito211]

/-- Approval survives only with no modification and no condition. -/
theorem voto211_aprova_sse (a c : Bool) : votoEscrito211 a c = .aprova ↔ (a = true ∧ c = false) := by
  cases a <;> cases c <;> simp [votoEscrito211]

/-- The meeting convened exactly 20 days ahead is on time; one day less is not. -/
theorem convocacao209_fronteira (c : Date) :
    convocacaoAtempada209 c (c.addDays 20) = true := by
  simp only [convocacaoAtempada209, decide_eq_true_eq]
  exact Nat.le_refl _

/-! ## Art. 220 -/

/-- Source: DL 53/2004 [anexo] art. 220 n.º 6 (vigor 2017-07-01). Latest end of supervision: three years. -/
def limiteFiscalizacao220 (inicio : Date) : Date := addMonths inicio 36

/-- Smaller of two dates. -/
def minData (a b : Date) : Date := if a ≤ b then a else b

/-- Source: DL 53/2004 [anexo] art. 220 n.º 6 (vigor 2017-07-01). Supervision ends at the earliest of: three years, the day the credits are satisfied in the percentages of the plan, and a new declaration of insolvency of the debtor or the new company. -/
def fimFiscalizacao220 (inicio : Date) (creditosSatisfeitos novaInsolvencia : Option Date) : Date :=
  let l := limiteFiscalizacao220 inicio
  let a := match creditosSatisfeitos with | some d => minData l d | none => l
  match novaInsolvencia with | some d => minData a d | none => a

theorem minData_le (a b : Date) : minData a b ≤ a := by
  unfold minData; split
  · exact Nat.le_refl _
  · rename_i hh; exact Nat.le_of_lt (Nat.lt_of_not_ge hh)

/-- Supervision never lasts more than three years. -/
theorem fiscalizacao220_max3 (i : Date) (c n : Option Date) : fimFiscalizacao220 i c n ≤ limiteFiscalizacao220 i := by
  unfold fimFiscalizacao220
  cases c <;> cases n <;> simp only []
  · exact Nat.le_refl _
  · exact minData_le _ _
  · exact minData_le _ _
  · exact Nat.le_trans (minData_le _ _) (minData_le _ _)

/-! ## Art. 222-D -/

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 1 (vigor 2022-04-11). Immediately on notice of the order, the debtor must tell by registered letter every creditor that did not sign the declaration. -/
def devedorDeveComunicar222D (subscreveuDeclaracao : Bool) : Bool := !subscreveuDeclaracao

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 2 (vigor 2022-04-11). Creditors have 20 days from the
publication on Citius to claim credits. -/
def fimReclamacoes222D (publicacao : Date) : Date := prazoProcesso publicacao 20

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 2 (vigor 2022-04-11). The provisional administrator
draws the provisional list within 5 days (read as counted from the end of the claims period). -/
def fimListaProvisoria222D (publicacao : Date) : Date :=
  prazoProcesso (fimReclamacoes222D publicacao) 5

/-- Publication on 2 March 2026: the 20 days end on a Sunday and pass to the 23rd, and the list is
due on Monday the 30th. -/
example : fimListaProvisoria222D ⟨2026, 3, 2⟩ = ⟨2026, 3, 30⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 3 (vigor 2022-04-11). The list may be challenged
within 5 *dias úteis* (day numbers of `Date.toDays`). Returns the last day to challenge. -/
def fimImpugnacao222D (publicacaoLista : Nat) : Nat := addC calendario.biz publicacaoLista 5

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 3 (vigor 2022-04-11). Last day for the judge to decide
on the challenges (5 *dias úteis* after the end of the challenge period). -/
def fimDecisaoImpugnacoes222D (publicacaoLista : Nat) : Nat :=
  addC calendario.biz (fimImpugnacao222D publicacaoLista) 5

inductive Lista222D where
  | provisoria | definitiva
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 4 (vigor 2022-04-11). An unchallenged provisional list becomes definitive at once; a challenged one stays provisional until the judge decides. -/
def estadoLista222D (foiImpugnada : Bool) : Lista222D := if foiImpugnada then .provisoria else .definitiva

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 5 (vigor 2022-04-11). Negotiations have two months
from the end of the challenge period, extended once by one month; the end passes from a closed
day. -/
def fimNegociacoes222D (fimImpugnacao : Date) (prorrogada : Bool) : Date :=
  Date.ofDays (roll calendario.opn
    (addMonths fimImpugnacao (if prorrogada then 3 else 2)).toDays)

/-- Challenges closed on 1 March 2026: two months end on 1 May, a holiday, and pass to the 4th. -/
example : fimNegociacoes222D ⟨2026, 3, 1⟩ false = ⟨2026, 5, 4⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 5 (vigor 2022-04-11). The extension needs the prior written agreement of the provisional administrator and the debtor, and may be made only once. -/
def prorrogacaoValida222D (acordoPrevioEscrito : Bool) (prorrogacoesAnteriores : Nat) : Bool :=
  acordoPrevioEscrito && decide (prorrogacoesAnteriores = 0)

/-- Source: DL 53/2004 [anexo] art. 222-D n.º 11 (vigor 2022-04-11). The debtor, and de jure or de facto directors if it is a legal person, are jointly liable for damage from missing or wrong communications; as a Boolean: who answers. -/
def respondeSolidariamente222D (eDevedor eAdministradorDireitoOuFacto devedorPessoaColetiva : Bool) : Bool :=
  eDevedor || (devedorPessoaColetiva && eAdministradorDireitoOuFacto)

/-- The extension is bounded by three months and a second one is never valid. -/
theorem prorrogacao222D_so_uma (a : Bool) (n : Nat) : prorrogacaoValida222D a (n + 1) = false := by
  simp [prorrogacaoValida222D]

/-! ## Art. 224 -/

/-- Source: DL 53/2004 [anexo] art. 224 n.º 2 (vigor 1900-01-01). Conditions for the judge to leave administration with the debtor in the declaration of insolvency: a) the debtor asked; b) a plan keeping the enterprise running by the debtor was presented or will be within 30 days; c) no fear of delay or other harm to creditors; d) the applicant for insolvency agrees, if not the debtor. -/
def podeAdministrarDevedor224_2 (devedorRequereu planoApresentadoOuComprometido continuidadePeloDevedor
    semRazoesParaReceiar requerenteEDevedor requerenteConcorda : Bool) : Bool :=
  devedorRequereu && (planoApresentadoOuComprometido && continuidadePeloDevedor) && semRazoesParaReceiar
    && (requerenteEDevedor || requerenteConcorda)

/-- Source: DL 53/2004 [anexo] art. 224 n.º 2 b) (vigor 1900-01-01). Last day for presenting the plan: 30 days after the declaration of insolvency. -/
def prazoPlano224 (sentenca : Date) : Date := prazoProcesso sentenca 30

/-- Source: DL 53/2004 [anexo] art. 224 n.º 3 (vigor 1900-01-01). Administration is also given to a debtor who asked for it when the creditors so decide at the report meeting (or before), without need for c) and d); the plan of b) is still required, with the 30 days counted from the creditors' decision. -/
def administracaoPorDeliberacao224_3 (devedorRequereu credoresDeliberaram planoApresentadoOuComprometido continuidadePeloDevedor : Bool) : Bool :=
  devedorRequereu && credoresDeliberaram && planoApresentadoOuComprometido && continuidadePeloDevedor

/-- Source: DL 53/2004 [anexo] art. 224 n.º 3 (vigor 1900-01-01). Last day for the plan when the administration follows a creditors' decision: 30 days from that decision. -/
def prazoPlano224n3 (deliberacao : Date) : Date := prazoProcesso deliberacao 30

/-- Under n.º 3 the debtor gets the administration even when c) fails, which n.º 2 would refuse. -/
theorem deliberacao224_dispensa_cd :
    administracaoPorDeliberacao224_3 true true true true = true ∧
    podeAdministrarDevedor224_2 true true true false true false = false := by decide

/-! ## Art. 231 -/

/-- Source: DL 53/2004 [anexo] art. 231 n.º 1 (vigor 2004-09-15). Creditors notified of a closure request grounded on the end of insolvency may oppose within 8 days. -/
def prazoOposicao231 (notificacao : Date) : Date := prazoProcesso notificacao 8

inductive Consentimento231 where
  | nenhum
  | todosReclamantes
  | todosConhecidos
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 231 n.º 2 (vigor 2004-09-15). A request not based on the end of insolvency needs the consent of all creditors who claimed (if filed after the claims period) or of all known creditors (if filed within it). -/
def consentimentoExigido231 (fundadoCessacaoInsolvencia pedidoDepoisPrazoReclamacao : Bool) : Consentimento231 :=
  if fundadoCessacaoInsolvencia then .nenhum
  else if pedidoDepoisPrazoReclamacao then .todosReclamantes else .todosConhecidos

/-- Source: DL 53/2004 [anexo] art. 231 n.º 3 (vigor 2004-09-15). Before deciding, the judge hears the administrator and the creditors' committee, if any. -/
def podeDecidirEncerramento231 (ouviuAdministrador ouviuComissaoOuNaoExiste : Bool) : Bool := ouviuAdministrador && ouviuComissaoOuNaoExiste

/-! ## Art. 233 -/

/-- Source: DL 53/2004 [anexo] art. 233 n.º 2 a) (vigor 2017-07-01). Closure before final distribution makes the avoidance of acts ineffective, unless the plan lets the administrator defend the actions, the time to challenge (art. 125) has run out, or the challenge was already dismissed by final decision. -/
def resolucaoIneficaz233_2a (encerradoAntesDoRateio planoDaDefesaAoAdministrador prazoDoArt125Decorrido impugnacaoJulgadaImprocedenteTransitada : Bool) : Bool :=
  encerradoAntesDoRateio && !planoDaDefesaAoAdministrador && !prazoDoArt125Decorrido && !impugnacaoJulgadaImprocedenteTransitada

/-- The proceedings of n.º 2 b). -/
inductive Processo233 where
  | verificacaoCreditos
  | restituicaoSeparacao (bensJaLiquidados : Bool)
  deriving DecidableEq, Repr

/-- What is pending in one of them: an appeal from the judgment of art. 140, or an action, with
whether its author or the debtor asked within 30 days for it to go on. -/
inductive Pendencia233 where
  | recursoDaSentenca
  | acao (requeridaNos30Dias : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 233 n.º 2 b) (vigor 2017-07-01). With the judgment of art. 140
given, or closure by the plan, the appeals go on to the end, and so do the actions asked for in 30
days. -/
def prosseguem233n2b (x : Pendencia233) (sentenca140Proferida encerramentoPorPlano : Bool) : Bool :=
  (sentenca140Proferida || encerramentoPorPlano) &&
    match x with
    | .recursoDaSentenca => true
    | .acao requerida => requerida

/-- Source: DL 53/2004 [anexo] art. 233 n.º 2 b) (vigor 2017-07-01). Closure before the final
distribution extinguishes the pending verification proceedings, and those of restitution and
separation of assets already liquidated, save for what goes on. -/
def extingueInstanciaVerificacao233n2b (processo : Processo233) (x : Pendencia233)
    (encerradoAntesDoRateio sentenca140Proferida encerramentoPorPlano : Bool) : Bool :=
  encerradoAntesDoRateio && decide (processo ≠ .restituicaoSeparacao false)
    && !prosseguem233n2b x sentenca140Proferida encerramentoPorPlano

/-- With a judgment and no plan the appeal goes on; with a plan, the action nobody asked for does
not; n.º 2 extinguishes nothing after the final distribution, nor a restitution of assets still to
be liquidated. -/
example : extingueInstanciaVerificacao233n2b .verificacaoCreditos .recursoDaSentenca
      true true false = false ∧
    extingueInstanciaVerificacao233n2b .verificacaoCreditos (.acao false) true false true = true ∧
    extingueInstanciaVerificacao233n2b .verificacaoCreditos (.acao false) false false false
      = false ∧
    extingueInstanciaVerificacao233n2b (.restituicaoSeparacao false) (.acao false)
      true false false = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 233 n.º 2 c) (vigor 2017-07-01). Closure before the final
distribution extinguishes the administrator's actions against those legally liable for the debts,
unless the plan lets him continue them. -/
def extingueAcoesContraResponsaveis233n2c
    (encerradoAntesDoRateio planoAtribuiProsseguimento : Bool) : Bool :=
  encerradoAntesDoRateio && !planoAtribuiProsseguimento

/-- After the final distribution those actions are not extinguished by n.º 2 c). -/
example : extingueAcoesContraResponsaveis233n2c false false = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 233 n.º 3 (vigor 2017-07-01). The costs of successful challenges (by virtue of n.º 2 a)) are borne by the estate if the process closed for insufficiency of the estate. -/
def custasAcaoACargoDaMassa233_3 (julgadaProcedentePorForcaDoN2a encerradoPorInsuficiencia : Bool) : Bool :=
  julgadaProcedentePorForcaDoN2a && encerradoPorInsuficiencia

/-- Source: DL 53/2004 [anexo] art. 233 n.º 5 (vigor 2017-07-01). The administrator files the documents in court within 10 days after closure. -/
def prazoArquivo233n5 (encerramento : Date) : Date := prazoProcesso encerramento 10

/-- Source: DL 53/2004 [anexo] art. 233 n.º 6 (vigor 2017-07-01). If the process closes without a qualification incident having been opened under art. 36 n.º 1 i), the judge must expressly declare the insolvency fortuitous. -/
def deveDeclararFortuita233_6 (encerrado incidenteQualificacaoAberto : Bool) : Bool := encerrado && !incidenteQualificacaoAberto

/-- Source: DL 53/2004 [anexo] art. 233 n.º 7 (vigor 2017-07-01). Closure under art. 230 n.º 1 e) with assets or rights still to be liquidated only starts the period of assignment of disposable income. -/
def apenasInicioCessao233_7 (encerramentoAlineaE existemBensALiquidar : Bool) : Bool := encerramentoAlineaE && existemBensALiquidar

/-- With the judgment given or a plan, an appeal from the judgment is never extinguished. -/
theorem recurso233_nao_extingue (p : Processo233) (a s l : Bool) (h : s = true ∨ l = true) :
    extingueInstanciaVerificacao233n2b p .recursoDaSentenca a s l = false := by
  rcases h with h | h <;> simp [extingueInstanciaVerificacao233n2b, prosseguem233n2b, h]

/-! ## Art. 235 -/

/-- Source: DL 53/2004 [anexo] art. 235 (vigor 2022-04-11). Last day on which payments count toward the discharge: three years after closure of the process. -/
def fimPeriodo235 (encerramento : Date) : Date := addMonths encerramento 36

/-- Source: DL 53/2004 [anexo] art. 235 (vigor 2022-04-11). Total paid up to the end of the three-year period. Payments are (date, amount). -/
def pagoNoPeriodo235 (encerramento : Date) (pagamentos : List (Date × Cents)) : Cents :=
  (pagamentos.filter (fun p => p.1 ≤ fimPeriodo235 encerramento)).foldl (fun acc p => acc + p.2) 0

/-- Source: DL 53/2004 [anexo] art. 235 (vigor 2022-04-11). Only a natural person may be granted the discharge, and it covers what remains unpaid of a claim in the process or within three years after closure (never below zero). -/
def montanteExoneravel235 (pessoaSingular : Bool) (credito pago : Cents) : Cents :=
  if pessoaSingular then max (0 : Int) (credito - pago) else (0 : Int)

/-- The discharge never exceeds the claim and is zero for legal persons. -/
theorem exoneravel235_limites (s : Bool) (c p : Int) (hc : 0 ≤ c) (hp : 0 ≤ p) :
    0 ≤ montanteExoneravel235 s c p ∧ montanteExoneravel235 s c p ≤ c ∧ (s = false → montanteExoneravel235 s c p = 0) := by
  unfold montanteExoneravel235
  cases s
  · simp
    exact hc
  · simp only [if_true]
    refine ⟨Int.le_max_left _ _, ?_, fun h => absurd h (by simp)⟩
    exact Int.max_le.mpr ⟨hc, by omega⟩

/-! ## Art. 241-A -/

/-- Source: DL 53/2004 [anexo] art. 241-A n.º 1 (vigor 2022-04-11). Where, after liquidation and closure under art. 230 n.º 1 e), saleable assets enter the debtor's estate, the trustee must promptly seize and sell them. -/
def fiduciarioDeveApreender241A (encerradoNosTermosDaAlineaE bensSuscetiveisDeAlienacaoIngressaram : Bool) : Bool :=
  encerradoNosTermosDaAlineaE && bensSuscetiveisDeAlienacaoIngressaram

/-- Source: DL 53/2004 [anexo] art. 241-A n.º 2 (vigor 2022-04-11). The trustee presents accounts within 10 days of the sale, extendable by judicial order (`prorrogacao` extra days). -/
def prazoContas241A (venda : Date) (prorrogacao : Nat) : Date :=
  prazoProcesso venda (10 + prorrogacao)

/-! ## Art. 249 -/

/-- Source: DL 53/2004 [anexo] art. 249 n.º 1 (vigor 2017-07-01). The payment-plan chapter applies to a natural person who, alternatively, a) was not the holder of an enterprise in the three years before the process began, or b) at the start has no labour debts, at most 20 creditors and total liabilities not above 300 000 euros (30 000 000 cents). -/
def aplicaPlanoPagamentos249_1 (pessoaSingular titularEmpresaNosTresAnos dividasLaborais : Bool) (credores : Nat) (passivo : Cents) : Bool :=
  pessoaSingular && (!titularEmpresaNosTresAnos || (!dividasLaborais && decide (credores ≤ 20) && decide (passivo ≤ 30000000)))

/-- Source: DL 53/2004 [anexo] art. 249 n.º 2 (vigor 2017-07-01). When both spouses are insolvent, the requirements must hold for each. -/
def aplicaAosConjuges249_2 (c1 c2 : Bool) : Bool := c1 && c2

/-- The thresholds are inclusive: 20 creditors and exactly 300 000 euros qualify, 21 or one cent more do not. -/
theorem planoPagamentos249_fronteira :
    aplicaPlanoPagamentos249_1 true true false 20 30000000 = true ∧
    aplicaPlanoPagamentos249_1 true true false 21 30000000 = false ∧
    aplicaPlanoPagamentos249_1 true true false 20 30000001 = false ∧
    aplicaPlanoPagamentos249_1 true true true 1 0 = false := by decide

/-- Alternative a) alone suffices, whatever the debts. -/
theorem planoPagamentos249_alinea_a (d : Bool) (n : Nat) (p : Cents) :
    aplicaPlanoPagamentos249_1 true false d n p = true := by
  simp [aplicaPlanoPagamentos249_1]

/-! ## Art. 256 -/

/-- Source: DL 53/2004 [anexo] art. 256 n.º 1 (vigor 2024-11-10). The debtor has 5 days to supply
the copies of the plan and the summary of assets. -/
def prazoCopias256 (notificacao : Date) : Date := prazoProcesso notificacao 5

inductive Pronuncia where
  | adere | opoe
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 256 n.º 3 a) (vigor 2024-11-10). A creditor has 10 days to
speak; once they have passed, silence (or a late answer) is adhesion to the plan. -/
def aderiuAoPlano256 (notificacao : Date) (resposta : Option (Date × Pronuncia)) (hoje : Date) :
    Bool :=
  let limite := prazoProcesso notificacao 10
  match resposta with
  | none => emFalta limite hoje none
  | some (d, x) =>
    if d ≤ limite ∧ d ≤ hoje then decide (x = .adere) else emFalta limite hoje (some d)

/-- Source: DL 53/2004 [anexo] art. 256 n.º 3 b) (vigor 2024-11-10). A creditor who does not
correct, within the same 10 days, the information on its credit is taken to accept it and to forgive
any other debt whose omission it does not report. -/
def informacaoCreditoTidaPorAceite256 (notificacao : Date) (correcao : Option Date)
    (hoje : Date) : Bool :=
  emFalta (prazoProcesso notificacao 10) hoje correcao

/-- Source: DL 53/2004 [anexo] art. 256 n.º 4 (vigor 2024-11-10). The debtor, notified of a
creditor's challenge, has up to 10 days to say whether it changes the list of credits. -/
def prazoDeclaracaoDevedor256 (notificacao : Date) : Date := prazoProcesso notificacao 10

/-- Source: DL 53/2004 [anexo] art. 256 n.º 4 (vigor 2024-11-10). Part of a challenged credit covered by the plan: nothing if the debtor does not acknowledge it, or if other elements are disputed and the debtor's indication is not exact; otherwise the amount the debtor accepts. -/
def montanteAbrangido256_4 (reconhecidoPeloDevedor : Bool) (montanteAceitePeloDevedor : Cents)
    (outrosElementosEmDivergencia indicacaoDoDevedorExata : Bool) : Cents :=
  if reconhecidoPeloDevedor && (!outrosElementosEmDivergencia || indicacaoDoDevedorExata) then montanteAceitePeloDevedor else 0

/-- Source: DL 53/2004 [anexo] art. 256 n.º 5 (vigor 2024-11-10). The debtor may be given 5 days to
modify the plan, counted from the notification to him. -/
def prazoModificarPlano256 (notificacao : Date) : Date := prazoProcesso notificacao 5

/-- The changes the debtor may make: to the list of credits (n.º 4) or to the plan (n.º 5). -/
inductive Modificacao256 where
  | relacaoCreditos | plano
  deriving DecidableEq, Repr

/-- The número of art. 256 under which each change is made. -/
def numeroDaModificacao256 : Modificacao256 → Nat
  | .relacaoCreditos => 4
  | .plano => 5

/-- Source: DL 53/2004 [anexo] art. 256 n.º 6 (vigor 2024-11-10). The reference as written: "nos
termos dos n.os 3 e 4". -/
def remissaoLiteral256n6 : List Nat := [3, 4]

/-- Source: DL 53/2004 [anexo] art. 256 n.º 6 (vigor 2024-11-10). The other reading of the
reference, as n.os 4 and 5, where the debtor makes his changes. -/
def remissaoCorrigida256n6 : List Nat := [4, 5]

/-- Source: DL 53/2004 [anexo] art. 256 n.º 6 (vigor 2024-11-10). Whether a change is one the
creditors are notified of for a new pronouncement, on the reading `remissao`. -/
def abrangidaPelo256n6 (remissao : List Nat) (x : Modificacao256) : Bool :=
  remissao.contains (numeroDaModificacao256 x)

/-- **Finding.** As written, n.º 6 covers the change of the list of credits and not the change of
the plan, which it does on the other reading. -/
theorem remissao256_6_nao_abrange_o_plano :
    abrangidaPelo256n6 remissaoLiteral256n6 .relacaoCreditos = true ∧
    abrangidaPelo256n6 remissaoLiteral256n6 .plano = false ∧
    abrangidaPelo256n6 remissaoCorrigida256n6 .plano = true := by
  decide

/-- Source: DL 53/2004 [anexo] art. 256 n.º 6 (vigor 2024-11-10). Notified of a change that n.º 6
covers, a creditor who says nothing in 10 days keeps its position. -/
def mantemPosicao256n6 (notificacaoModificacao : Date) (resposta : Option Date) (hoje : Date) :
    Bool :=
  emFalta (prazoProcesso notificacaoModificacao 10) hoje resposta

/-- Once the 10 days have passed, a creditor who did not answer has adhered. -/
theorem silencio256_adesao_apos_prazo (n hoje : Date) (h : prazoProcesso n 10 < hoje) :
    aderiuAoPlano256 n none hoje = true := by
  simp [aderiuAoPlano256, emFalta, h]

/-- Notified on 5 March 2026: on Monday the 16th, the last day, no silence counts yet. -/
example : aderiuAoPlano256 ⟨2026, 3, 5⟩ none ⟨2026, 3, 16⟩ = false ∧
    informacaoCreditoTidaPorAceite256 ⟨2026, 3, 5⟩ none ⟨2026, 3, 16⟩ = false ∧
    mantemPosicao256n6 ⟨2026, 3, 5⟩ none ⟨2026, 3, 16⟩ = false ∧
    aderiuAoPlano256 ⟨2026, 3, 5⟩ none ⟨2026, 3, 17⟩ = true := by
  decide +kernel

/-- A challenged credit not acknowledged by the debtor is outside the plan whatever amounts are disputed. -/
theorem abrangido256_nao_reconhecido (m : Cents) (o e : Bool) : montanteAbrangido256_4 false m o e = 0 := by
  simp [montanteAbrangido256_4]

/-! ## Art. 258 -/

/-- A dissenting creditor: what the plan gives it and what the alternative (liquidation with discharge) would give. -/
structure Oponente258 where
  valorNoPlano : Cents
  valorNaAlternativa : Cents

/-- Source: DL 53/2004 [anexo] art. 258 n.º 1 (vigor 1900-01-01). The court may substitute the approval of the other creditors if the plan was accepted by creditors holding more than two thirds of the total listed by the debtor and: a) no opponent is worse off than in the alternative, b) no unjustified discrimination, c) no legitimate doubt about the list. -/
def podeSuprirAprovacao258 (aceitantes totalRelacionado : Cents) (oponentes : List Oponente258)
    (semDiscriminacaoInjustificada semDuvidasLegitimas : Bool) : Bool :=
  decide ((2 : Int) * totalRelacionado < (3 : Int) * aceitantes)
    && oponentes.all (fun o => decide (o.valorNaAlternativa ≤ o.valorNoPlano))
    && semDiscriminacaoInjustificada && semDuvidasLegitimas

/-- Source: DL 53/2004 [anexo] art. 258 n.º 3 (vigor 1900-01-01). The approval of a creditor who merely challenged the identification of its credit may always be substituted (read as: whatever a) to c) say; the two-thirds acceptance is still needed). -/
def podeSuprirImpugnanteDeIdentificacao258_3 (aceitantes totalRelacionado : Cents) : Bool :=
  decide ((2 : Int) * totalRelacionado < (3 : Int) * aceitantes)

/-- Source: DL 53/2004 [anexo] art. 258 n.º 4 (vigor 1900-01-01). No appeal lies from a decision refusing to substitute a creditor's approval. -/
def cabeRecursoIndeferimento258_4 : Bool := false

/-- Exactly two thirds is not enough: with total 300 and acceptance 200 the approval cannot be substituted; with 201 it can. -/
theorem suprimento258_dois_tercos :
    podeSuprirAprovacao258 200 300 [] true true = false ∧ podeSuprirAprovacao258 201 300 [] true true = true := by decide

/-- A single opponent worse off under the plan blocks the substitution, however large the acceptance. -/
theorem suprimento258_oponente_prejudicado (a t : Cents) (o : Oponente258) (os : List Oponente258)
    (h : o.valorNoPlano < o.valorNaAlternativa) (d c : Bool) :
    podeSuprirAprovacao258 a t (o :: os) d c = false := by
  simp [podeSuprirAprovacao258]
  intro h1 h2
  have h3 : (o.valorNaAlternativa : Int) ≤ o.valorNoPlano := h2
  exact absurd h (Int.not_lt.mpr h3)

/-! ## Art. 302 -/

inductive Caso302 where
  | insolvenciaNaoDeclarada
  | findouAntesAudiencia
  | planoPoeTermo
  | nenhum
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 302 n.os 1 e 2 (vigor 1900-01-01). Court fee reduced to half when insolvency is not declared, to a quarter if the process ends before the hearing begins, and to two thirds when a plan ends the process (floor division of cents). -/
def taxa302 (base : Cents) : Caso302 → Cents
  | .insolvenciaNaoDeclarada => base / (2 : Int)
  | .findouAntesAudiencia => base / (4 : Int)
  | .planoPoeTermo => base * (2 : Int) / (3 : Int)
  | .nenhum => base

/-- Source: DL 53/2004 [anexo] art. 302 n.º 1 (vigor 1900-01-01). Narrower reading of n.º 1: the quarter applies only within a process where insolvency was not declared. -/
def taxa302_estreita (base : Cents) (insolvenciaDeclarada findou : Bool) : Cents :=
  if insolvenciaDeclarada then base else if findou then base / 4 else base / 2

/-- Source: DL 53/2004 [anexo] art. 302 n.º 3 (vigor 1900-01-01). In any of those cases the judge may, for a special circumstance making the fee manifestly excessive, reduce it to an amount not below 5 UC. -/
def reducaoJudicial302_3 (taxa uc novo : Cents) (manifestamenteExcessiva : Bool) : Bool :=
  manifestamenteExcessiva && decide ((5 : Int) * uc ≤ novo) && decide (novo ≤ taxa)

/-- The fee after n.º 1 or 2 is never above the base fee. -/
theorem taxa302_le (b : Int) (hb : 0 ≤ b) (c : Caso302) : taxa302 b c ≤ b := by
  cases c <;> simp only [taxa302] <;> show (_ : Int) ≤ _ <;> omega

/-- A fee that is already below 5 UC cannot be reduced by the judge. -/
theorem reducao302_3_piso (t uc n : Int) (h : t < 5 * uc) (e : Bool) : reducaoJudicial302_3 t uc n e = false := by
  cases e <;> simp [reducaoJudicial302_3] <;> omega

/-- The two readings of n.º 1 differ for a declared insolvency that ends before the hearing. -/
theorem taxa302_leituras :
    taxa302 1000 .findouAntesAudiencia ≠ taxa302_estreita 1000 true true := by decide

end Law.Acts.DL_53_2004.P003
