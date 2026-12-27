import Law.Common
import Law.LGT.Deadlines
import Law.SegSocial.Rates
import Law.SegSocial.Independentes
import Law.Trabalho.Contraordenacoes
import Law.Prazos.Auxiliares

/-!
# Código Contributivo (Lei 110/2009, anexo): debts, fines, voluntary contributions, refunds

## Articles formalized
* 183: choice of a voluntary-scheme bracket regardless of age.
* 187, 215, 219, 272: five-year prescription of debts and of refunds, annulment of undue interest,
  three calendar months to regularize and recover suspended benefits.
* 198, 209: certificate and retention on payments and credits; liability of the transferee.
* 220: recovery of the debt out of invalidity and old-age pensions.
* 233, 235, 237, 238, 241, 243, 245, 246: fines, concurrence, repeat offence, ancillary sanctions,
  mitigating situations, prescription.
* 251, 252, 257, 259, 260: voluntary and retroactive contributions (base, rate, proof).
* 262, 265, 266: refund of the beneficiary's own contributions (who, when, rate).

## Modelling choices and readings
* Years and months end on the corresponding day, or on the last day of a shorter month (CC 279.º c));
  the last day still counts. Interruptions and suspensions enter as a chronological list of events
  that do not overlap; which facts interrupt or suspend is an input (187 n.º 2, 272 n.º 2, RGCO).
* 272: the end of the prescription of the refund passes from a Sunday or holiday (Código Civil arts.
  279 e) and 296), after the interruptions and suspensions: the payer enforces the right by a
  request, and one filed on the passed day still interrupts. The debts of 187 and the fines do not
  pass: what prescribes there is the power to demand contributions or to punish. The other reading:
  a prescription is a duration, and its end does not pass.
* 187: the LGT applies as subsidiary law (artigo 3.º a) of the Code). Whether its rule that
  prescription is interrupted only once (LGT 49.º n.º 3) reaches these debts is a parameter (`umaSoVez`).
* 198 n.º 1: "conceder algum subsídio ou proceder a pagamentos superiores a 3000 (euro)": the threshold
  is applied to payments only ("algum subsídio"). It is net of IVA; the 25 % is taken on the value of the
  payment to be made, a separate input. In n.º 4 the 50 000 € threshold is applied to the credit.
* 215: the five years run from the payment, so unpaid interest has no time limit; "o seu quantitativo" is
  the undue excess.
* 219 n.º 1: a regularization made before the three months start (in the month of suspension) is
  treated as in time.
* 220: n.º 3 (arrears, "pela sua totalidade") is applied without the monthly guarantee of n.º 4;
  n.º 5 is read as allowing, with authorization, the deduction that n.º 4 would otherwise bar.
* Amounts are in cents (`Int`, or `Cents`) unless the docstring says otherwise. Fines are in twelfths of a cent, so that the increases by 1/2 and 1/3 and the cuts by 1/2 and to 7/4 are
  exact (`divisoes_exactas`). Increases are applied one after the other (233 n.º 4, then 237 n.º 2).
* 237: the new offence must be committed from the day of the conviction up to two years later.
* 243 n.º 2: whether the earlier offence must also be one of those of artigos 29.º and 40.º is a parameter.
  The maximum of 24 months of 238 n.º 2 is applied to the sanction of 243 n.º 1, which sets none.
* 251 n.º 2: "devidamente actualizadas" is done by the caller; averages are kept in twelfths of a cent.
* 259 n.º 1 a): the consolidated text (and Lei 83-C/2013, which amended it) prints only "[Anterior alínea a)
  do corpo do artigo.]"; the base of that case is therefore an input.
* 262: "prazo de garantia" uses DL 187/2007: 3 calendar years for total incapacity (16.º n.º 2), 15 for old
  age (19.º). `dispensado` covers 16.º n.º 3.

## Findings
* `concurso_incompativel_iff`, `concurso_incompativel_exemplo`: art. 235 n.º 2 caps the single fine at twice
  the highest maximum, while Lei 107/2009 art. 25 n.º 2 (since 2023-05-01) orders that fines in concurrence
  are "sempre" added up. Both cover social-security offences; they conflict exactly when the sum exceeds
  the cap, which needs three or more offences (`concurso_dois_compativel`). Depends on reading "cúmulo material" as
  plain addition and on Lei 107/2009 art. 25 n.º 2 reaching the fine of art. 235. The later rule may be held to
  prevail, but art. 235 was neither repealed nor amended.
* `invalido_espera_pelos_70`, `alinea_a_sem_efeito`: art. 262 a) gives a refund to the totally disabled, but
  art. 265 lets those "nas situações estabelecidas no artigo 262.º" apply only from age 70. Read literally,
  everyone who can then apply under a) also qualifies under b), so a) has no effect of its own. Depends on art. 265
  applying to both alíneas, as its wording says; read as limited to b) the problem disappears.
* `reembolso_positivo_iff`, `regimes_sem_reembolso`, `deficiente_paga_11_sem_reembolso`: the subtraction of
  art. 266 n.º 2 gives a rate of zero or less whenever the global rate is 26,25 % or lower. That includes the
  self-employed, and disabled workers, who pay the full 11 % themselves (only the employer's part is reduced).
  Depends on reading "essa diferença" literally, on the global rates now in force, and on the refund being
  available in those regimes.

## Observations (not claimed as errors)
* 251 n.º 1 gives no base (`bases251n1` is empty) to someone who, on becoming a pensioner, was neither working
  nor receiving a benefit with equivalence.
* Contributors of 249 a) hold an early old-age pension, so under 250 n.º 2 they pay 22,7 %, never 26,9 %
  (`ambitoVoluntario true`).
* `autorizacao_inverte`: with consent a pension below the social pension can be reduced, while one at or just
  above the guaranteed amount cannot; `garantia_esvazia_n5` is the stricter reading, where n.º 5 is idle.
* `teto_sobre_base_vazio`: the 75 % cap of 241 n.º 1 must be measured on the minimum as raised by 233 n.º 4;
  on the unraised one, the frame of an entity with 50 or more workers would be empty.
* `sem_escalao_acima_do_topo`: 183 n.º 2 offers no bracket when the base exceeds the highest one; n.º 1 covers
  that case, but only for the general regime of employees.

## Left out
* Payments excluded from 198 by art. 78.º of DR 1-A/2011 (insurance, health refunds, financial products).
* Bracket table of artigo 180.º (missing in the DB), interest rates (211.º, 212.º), revaluation and the amount of
  the refund (263.º), means of proof other than the limits of 257, suspension causes of the general law.
-/

namespace Law.Acts.Lei_110_2009.P003
open Law Law.Date
open Law.Prazos (passaFim)
open Law.LGT.Deadlines (addYears addMonths)
open Law.SegSocial.Rates (inForce r53 r109)

/-! ## Five-year periods -/

/-- An event in the life of a prescription period. -/
inductive Evento
  | interrompe (dia : Date)
  | suspende (desde : Date) (dias : Nat)
  deriving DecidableEq, Repr

/-- Effect of one event on the current last day. Events after the end have no effect. -/
def passo (termo : Date) : Evento → Date
  | .interrompe d => if d ≤ termo then addYears d 5 else termo
  | .suspende d n => if d ≤ termo then termo.addDays n else termo

/-- Last day of a five-year period started on `inicio`, after the events. -/
def termo5 (inicio : Date) (evs : List Evento) : Date := evs.foldl passo (addYears inicio 5)

/-- Keeps the first interruption only (LGT 49.º n.º 3). -/
def soPrimeira : List Evento → List Evento
  | [] => []
  | .suspende d n :: r => .suspende d n :: soPrimeira r
  | .interrompe d :: r => .interrompe d :: r.filter (fun | .interrompe _ => false | _ => true)

/-- Source: Lei 110/2009 [anexo] art. 187 n.ºs 1–3 (vigor 1900-01-01). Last day on which a debt (contributions,
interest, other amounts) that should have been paid on `vencimento` can be demanded: five years, restarted by each
administrative act towards assessment or collection made known to the debtor and by a request for out-of-court
conciliation, extended by suspensions. -/
def termoDivida (umaSoVez : Bool) (vencimento : Date) (evs : List Evento) : Date :=
  termo5 vencimento (if umaSoVez then soPrimeira evs else evs)

/-- The facts of art. 187 n.º 2. -/
inductive Facto187
  | diligenciaAdministrativa (conhecidaPeloResponsavel conducenteALiquidacaoOuCobranca : Bool)
  | requerimentoConciliacao
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 187 n.º 2 (vigor 1900-01-01). Which facts interrupt the prescription. -/
def interrompe187 : Facto187 → Bool
  | .diligenciaAdministrativa conhecida conducente => conhecida && conducente
  | .requerimentoConciliacao => true
  | .outro => false

/-- Source: Lei 110/2009 [anexo] art. 187 n.º 1 (vigor 1900-01-01). The debt is prescribed after the last day. -/
def dividaPrescrita (umaSoVez : Bool) (vencimento : Date) (evs : List Evento) (hoje : Date) : Bool :=
  decide (termoDivida umaSoVez vencimento evs < hoje)

/-- Without the rule of LGT 49.º n.º 3, every further interruption made in time gives five new years, whatever
came before: there is no overall limit. -/
theorem interrupcao_reinicia (v d : Date) (evs : List Evento) (h : d ≤ termoDivida false v evs) :
    termoDivida false v (evs ++ [.interrompe d]) = addYears d 5 := by
  simp only [termoDivida, termo5, Bool.false_eq_true, ↓reduceIte] at h ⊢
  rw [List.foldl_append]
  simp only [List.foldl_cons, List.foldl_nil, passo]
  rw [if_pos h]

/-- The two readings on one case: debt of 2015, acts notified in 2018 and 2022. -/
theorem interrupcao_leituras :
    termoDivida false ⟨2015, 1, 20⟩ [.interrompe ⟨2018, 1, 20⟩, .interrompe ⟨2022, 1, 20⟩] = ⟨2027, 1, 20⟩ ∧
    termoDivida true ⟨2015, 1, 20⟩ [.interrompe ⟨2018, 1, 20⟩, .interrompe ⟨2022, 1, 20⟩] = ⟨2023, 1, 20⟩ := by
  decide

/-- Source: Lei 110/2009 [anexo] art. 272 n.ºs 2–3 (vigor 1900-01-01). Effect of one event on the
refund period: an event up to the passed last day still has effect. -/
def passoRestituicao (termo : Date) : Evento → Date
  | .interrompe d => if d ≤ passaFim termo then addYears d 5 else termo
  | .suspende d n => if d ≤ passaFim termo then termo.addDays n else termo

/-- Source: Lei 110/2009 [anexo] art. 272 n.ºs 1–3 (vigor 1900-01-01). Last day of the right to have
undue contributions returned: five years from the payment, restarted by a refund request filed with
the social-security services, suspended under the general law; the end passes from a Sunday or
holiday. -/
def termoRestituicao (pagamento : Date) (evs : List Evento) : Date :=
  passaFim (evs.foldl passoRestituicao (addYears pagamento 5))

/-- Source: Lei 110/2009 [anexo] art. 272 n.º 1 (vigor 1900-01-01). The right to the refund is prescribed. -/
def restituicaoPrescrita (pagamento : Date) (evs : List Evento) (hoje : Date) : Bool :=
  decide (termoRestituicao pagamento evs < hoje)

/-- The five years end on Sunday, 8 March 2026: a request of Monday the 9th is in time, and
interrupts. The same day is too late to demand a debt. -/
example : restituicaoPrescrita ⟨2021, 3, 8⟩ [] ⟨2026, 3, 9⟩ = false ∧
    restituicaoPrescrita ⟨2021, 3, 8⟩ [] ⟨2026, 3, 10⟩ = true ∧
    termoRestituicao ⟨2021, 3, 8⟩ [.interrompe ⟨2026, 3, 9⟩] = ⟨2031, 3, 10⟩ ∧
    dividaPrescrita false ⟨2021, 3, 8⟩ [] ⟨2026, 3, 9⟩ = true := by
  decide +kernel

/-- Interest assessed above what was due. -/
structure JurosLiquidados where
  imputavelAosServicos : Bool
  liquidado : Cents
  devido : Cents
  /-- `none`: assessed but not paid. -/
  pagoEm : Option Date

/-- Source: Lei 110/2009 [anexo] art. 215 n.º 1 (vigor 1900-01-01). The excess is annulled ex officio if the services
caused it, five years have not passed since the payment, and it is at least 5 €. -/
def anulaJuros (j : JurosLiquidados) (hoje : Date) : Bool :=
  j.imputavelAosServicos && decide (j.devido < j.liquidado) && decide (500 ≤ j.liquidado - j.devido) &&
  match j.pagoEm with
  | none => true
  | some p => decide (hoje ≤ addYears p 5)

/-- Source: Lei 110/2009 [anexo] art. 215 n.º 2 (vigor 1900-01-01). Amount returned when the annulled interest had
been paid. -/
def restituiJuros (j : JurosLiquidados) (hoje : Date) : Cents :=
  if anulaJuros j hoje && j.pagoEm.isSome then j.liquidado - j.devido else 0

/-! ## Suspended benefits (219) -/

/-- Last day of the third calendar month after the month of `t`. -/
def fimTerceiroMes (t : Date) : Date :=
  let k := t.m - 1 + 3
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, daysInMonth y m⟩

/-- What the beneficiary gets. -/
inductive Efeito219
  /-- n.º 1: the suspended benefits are paid. -/
  | recuperaSuspensas
  /-- n.ºs 2–3: they are lost; benefits are due again from the given day, if there was a regularization. -/
  | perdeSuspensas (retomaDesde : Option Date)
  /-- Not regularized and the period is still running. -/
  | pendente
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 219 n.ºs 1–3 (vigor 1900-01-01). Self-employed and voluntary scheme: benefits
suspended in the month of `suspensao` are recovered if the debt is regularized by the end of the third calendar month
after it; otherwise they are lost and benefits resume only the day after the regularization. -/
def efeito219 (suspensao : Date) (regularizacao : Option Date) (hoje : Date) : Efeito219 :=
  match regularizacao with
  | some r => if r ≤ fimTerceiroMes suspensao then .recuperaSuspensas else .perdeSuspensas (some (r.addDays 1))
  | none => if hoje ≤ fimTerceiroMes suspensao then .pendente else .perdeSuspensas none

/-- One day of delay: for a suspension in November 2025, paying on 28 February or on 1 March. -/
theorem efeito219_um_dia :
    efeito219 ⟨2025, 11, 10⟩ (some ⟨2026, 2, 28⟩) ⟨2026, 4, 1⟩ = .recuperaSuspensas ∧
    efeito219 ⟨2025, 11, 10⟩ (some ⟨2026, 3, 1⟩) ⟨2026, 4, 1⟩ = .perdeSuspensas (some ⟨2026, 3, 2⟩) := by decide

/-! ## Retention and transfers (198, 209) -/

/-- Operations that may require the certificate. -/
inductive Operacao
  /-- Subsidy granted by the State, another public-law body or an entity with mostly public capital. -/
  | subsidioPublico
  /-- Payment by one of those entities; amount net of IVA. -/
  | pagamentoPublico (liquidoIVA : Int)
  /-- Medium- or long-term financing by a public, private or cooperative institution able to grant credit. -/
  | financiamento (montante : Int) (habitacaoPropriaPermanente : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 198 n.ºs 1 e 4 (vigor 2020-04-01). Operations that a contributor can only obtain
by showing its contributory situation: any public subsidy, public payments above 3000 € net of IVA, and medium- or
long-term credit above 50 000 € except for the purchase of the borrower's own permanent home. -/
def exigeSituacao : Operacao → Bool
  | .subsidioPublico => true
  | .pagamentoPublico v => decide (300000 < v)
  | .financiamento v habitacao => decide (5000000 < v) && !habitacao

/-- Source: Lei 110/2009 [anexo] art. 198 n.ºs 1–2 (vigor 2020-04-01). The operation may go ahead: no certificate is
needed, or it was presented, or the contributor consented to the online consultation by the paying entity. -/
def podePagar (o : Operacao) (declaracao consentimento : Bool) : Bool :=
  !exigeSituacao o || declaracao || consentimento

/-- Source: Lei 110/2009 [anexo] art. 198 n.ºs 3–5 (vigor 2020-04-01). Amount withheld, in quarters of a cent: the whole
debt shown by the certificate or consultation, up to 25 % of the payment. The contributor is released from the debt in
that amount. -/
def retencao4 (o : Operacao) (valorAPagar divida : Int) : Int :=
  if exigeSituacao o then min (4 * divida) valorAPagar else 0

/-- Source: Lei 110/2009 [anexo] art. 198 n.º 5 (vigor 2020-04-01). Debt left after the withholding (quarters of a cent). -/
def dividaApos4 (o : Operacao) (valorAPagar divida : Int) : Int := 4 * divida - retencao4 o valorAPagar divida

/-- Source: Lei 110/2009 [anexo] art. 198 n.º 6 (vigor 2020-04-01). What a lender that did not comply with n.º 4 owes
the IGFSS (quarters of a cent): the amount not withheld plus legal interest. Only non-public entities; their
directors and managers are jointly liable for the same amount. -/
def devidoPeloFinanciador4 (entidadePublica : Bool) (montante : Int) (habitacao : Bool)
    (divida : Int) (retido4 jurosLegais4 : Int) : Int :=
  let devia := retencao4 (.financiamento montante habitacao) montante divida
  if !entidadePublica && decide (retido4 < devia) then devia - retido4 + jurosLegais4 else 0

/-- One retention clears the debt exactly when the payment is at least four times the debt. -/
theorem divida_extinta_iff (o : Operacao) (v d : Int) (h : exigeSituacao o = true) :
    dividaApos4 o v d = 0 ↔ 4 * d ≤ v := by
  simp only [dividaApos4, retencao4, h, ↓reduceIte]; omega

/-- Source: Lei 110/2009 [anexo] art. 209 n.º 1 (vigor 1900-01-01). The registration of a transfer of quotas needs the
company's contributory certificate when it passes most of the share capital to new partners. -/
def registoExigeDeclaracao (capitalAlienadoANovosSocios capitalSocial : Int) : Bool :=
  decide (capitalSocial < 2 * capitalAlienadoANovosSocios)

/-- Transactions on a business. -/
inductive Negocio
  | trespasse | cessaoExploracao | cessaoPosicaoContratual | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 209 n.º 2 (vigor 1900-01-01). Debts (date on which they arose, amount) for which the
transferee answers jointly with the transferor: all those existing on the date of the contract. -/
def responsabilidadeCessionario (n : Negocio) (dividas : List (Date × Cents)) (celebracao : Date) : Int :=
  match n with
  | .outro => 0
  | _ => ((dividas.filter (fun p => decide (p.1 ≤ celebracao))).map (·.2)).sum

/-- Source: Lei 110/2009 [anexo] art. 209 n.º 2 (vigor 1900-01-01). A clause of those contracts that excludes this
liability is void. -/
def clausulaNula (n : Negocio) (afastaResponsabilidade : Bool) : Bool :=
  afastaResponsabilidade && decide (n ≠ .outro)

/-! ## Recovery of the debt from the pension (220) -/

/-- Source: Lei 110/2009 [anexo] art. 220 n.º 1 (vigor 2017-01-01). The debt is recovered from the benefit in invalidity and
old age, if the beneficiary did not regularize it directly and the other conditions of the benefit are met. -/
def haCompensacao (invalidezOuVelhice regularizouDirectamente restantesCondicoes : Bool) : Bool :=
  invalidezOuVelhice && !regularizouDirectamente && restantesCondicoes

/-- Source: Lei 110/2009 [anexo] art. 220 n.º 4 (vigor 2017-01-01). Monthly amount always paid: the social pension, or the
IAS if the beneficiary proves to have no other assets or income. -/
def garantia220 (pensaoSocial ias : Int) (provaSemOutrosRendimentos : Bool) : Int :=
  if provaSemOutrosRendimentos then ias else pensaoSocial

/-- Source: Lei 110/2009 [anexo] art. 220 n.ºs 2, 4 e 5 (vigor 2017-01-01). Most that can be deducted from a future monthly
pension, in thirds of a cent. `autorizado` is the monthly deduction expressly authorized, if any. A pension below the
social pension is touched only with authorization; otherwise a third, or more if authorized, without going below the
guaranteed amount. -/
def maxDeducao3 (pensao pensaoSocial ias : Int) (semOutros : Bool) (autorizado : Option Int) : Int :=
  if pensao < pensaoSocial then
    match autorizado with
    | none => 0
    | some a => 3 * min a pensao
  else
    let pedido := match autorizado with
      | none => pensao
      | some a => max pensao (3 * a)
    max 0 (min pedido (3 * (pensao - garantia220 pensaoSocial ias semOutros)))

/-- Source: Lei 110/2009 [anexo] art. 220 n.º 2 (vigor 2017-01-01). Deduction of one month, limited by what is still owed
(thirds of a cent). -/
def deducao3 (pensao pensaoSocial ias : Int) (semOutros : Bool) (autorizado : Option Int)
    (dividaRestante : Int) : Int :=
  min (3 * dividaRestante) (maxDeducao3 pensao pensaoSocial ias semOutros autorizado)

/-- Source: Lei 110/2009 [anexo] art. 220 n.ºs 3 e 5 (vigor 2017-01-01). Arrears of the pension are used in full, up to the
debt, except that a monthly pension below the social pension needs the beneficiary's authorization. -/
def compensacaoVencidas (vencidas divida pensao pensaoSocial : Int) (autoriza : Bool) : Int :=
  if decide (pensao < pensaoSocial) && !autoriza then 0 else min vencidas divida

/-- Without authorization, the guaranteed amount is always left when the pension reaches it. -/
theorem garantia_respeitada (p ps ias : Int) (s : Bool) (h : garantia220 ps ias s ≤ p) :
    3 * garantia220 ps ias s ≤ 3 * p - maxDeducao3 p ps ias s none := by
  unfold maxDeducao3; simp only; split <;> omega

/-- The full third can be deducted exactly when the pension is at least 1,5 times the guaranteed amount. -/
theorem terco_inteiro_iff (p ps ias : Int) (s : Bool) (hps : ps ≤ p) (hp : 0 < p) :
    maxDeducao3 p ps ias s none = p ↔ 3 * garantia220 ps ias s ≤ 2 * p := by
  unfold maxDeducao3; simp only; rw [if_neg (by omega)]; omega

/-- With consent, a pension one cent below the social pension can be reduced, but a pension between the social
pension and the IAS of someone without other income cannot, whatever is authorized. -/
theorem autorizacao_inverte (p ps ias a : Int) (h1 : ps ≤ p) (h2 : p ≤ ias) (ha : 0 < a) (hps : 1 < ps) :
    maxDeducao3 p ps ias true (some a) = 0 ∧ 0 < maxDeducao3 (ps - 1) ps ias true (some a) := by
  unfold maxDeducao3 garantia220
  refine ⟨?_, ?_⟩
  · simp only [↓reduceIte]; rw [if_neg (by omega)]; omega
  · simp only; rw [if_pos (by omega)]; omega

/-- If instead the guarantee of n.º 4 also applied to pensions below the social pension, n.º 5 could never lead to a
monthly deduction (given that the IAS is not below the social pension). -/
theorem garantia_esvazia_n5 (p ps ias : Int) (s : Bool) (h : p < ps) (hi : ps ≤ ias) :
    p - garantia220 ps ias s < 0 := by
  unfold garantia220; split <;> omega

/-! ## Fines (233, 235, 237, 241) -/

inductive Classe | leve | grave | muitoGrave
  deriving DecidableEq, Repr
inductive Culpa | negligencia | dolo
  deriving DecidableEq, Repr

/-- Who is fined. -/
inductive Agente
  | singular
  /-- "Pessoa colectiva, sociedade, ainda que irregularmente constituída, ou outra entidade equiparada". -/
  | colectiva (trabalhadores : Nat)
  deriving DecidableEq, Repr

/-- Minimum and maximum of a fine, in twelfths of a cent. -/
structure Moldura where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Frame written in euros. -/
def Moldura.euros (a b : Nat) : Moldura := ⟨1200 * a, 1200 * b⟩

/-- Both limits multiplied by `n/d`. -/
def Moldura.vezes (f : Moldura) (n d : Nat) : Moldura := ⟨f.lo * n / d, f.hi * n / d⟩

/-- Source: Lei 110/2009 [anexo] art. 233 n.ºs 1–3 (vigor 1900-01-01). Frames for a natural person, by class and fault. -/
def moldura233 : Classe → Culpa → Moldura
  | .leve, .negligencia => .euros 50 250
  | .leve, .dolo => .euros 100 500
  | .grave, .negligencia => .euros 300 1200
  | .grave, .dolo => .euros 600 2400
  | .muitoGrave, .negligencia => .euros 1250 6250
  | .muitoGrave, .dolo => .euros 2500 12500

/-- Multiplier for the offender, in halves. -/
def meiosAgente : Agente → Nat
  | .singular => 2
  | .colectiva n => if n < 50 then 3 else 4

/-- Source: Lei 110/2009 [anexo] art. 233 n.º 4 a)–b) (vigor 1900-01-01). Both limits rise by 50 % for a legal person or
equivalent entity with fewer than 50 workers and by 100 % with 50 or more. -/
def molduraAgente (c : Classe) (k : Culpa) (a : Agente) : Moldura := (moldura233 c k).vezes (meiosAgente a) 2

/-- An offence already punished: class, fault and date of the conviction. -/
structure Condenacao where
  classe : Classe
  culpa : Culpa
  em : Date

/-- Offences that count for repetition: serious with intent, or very serious. -/
def relevaReincidencia (c : Classe) (k : Culpa) : Bool :=
  match c, k with
  | .muitoGrave, _ => true
  | .grave, .dolo => true
  | _, _ => false

/-- Source: Lei 110/2009 [anexo] art. 237 n.º 1 (vigor 1900-01-01). Repeat offender: commits a serious offence with intent
or a very serious one within two years after being convicted of another such offence. -/
def reincidente (c : Classe) (k : Culpa) (praticada : Date) (anteriores : List Condenacao) : Bool :=
  relevaReincidencia c k && anteriores.any (fun p =>
    relevaReincidencia p.classe p.culpa && decide (p.em ≤ praticada) && decide (praticada ≤ addYears p.em 2))

/-- Source: Lei 110/2009 [anexo] art. 237 n.º 2 (vigor 1900-01-01). Repetition raises both limits by one third. -/
def agravaReincidencia (f : Moldura) (reinc : Bool) : Moldura := if reinc then f.vezes 4 3 else f

/-- Source: Lei 110/2009 [anexo] art. 241 n.º 2 (vigor 1900-01-01). Both limits are halved for offences by domestic workers
or their employers. -/
def atenuaDomestico (f : Moldura) (domestico : Bool) : Moldura := if domestico then f.vezes 1 2 else f

/-- The duties listed in art. 241 n.º 1. -/
inductive Dever241
  | art29n1 | art29n2 | art32n1 | art36n1 | art36n2 | art40n1 | art149n1 | art153n1 | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 241 n.º 1 (vigor 1900-01-01). The duty was fulfilled on one of the first 30 days after
the last day of its period (`dias` = days after that last day; `none` = still not fulfilled). -/
def cumpridoEm30Dias (d : Dever241) (dias : Option Nat) : Bool :=
  decide (d ≠ .outro) && match dias with
  | some n => decide (1 ≤ n) && decide (n ≤ 30)
  | none => false

/-- Source: Lei 110/2009 [anexo] art. 241 n.º 1 (vigor 1900-01-01). Late but within those 30 days: the maximum cannot exceed
the minimum by more than 75 %. -/
def tetoTardio (f : Moldura) (tardio : Bool) : Moldura := if tardio then ⟨f.lo, min f.hi (f.lo * 7 / 4)⟩ else f

/-- The frame applicable to one offence. Combines art. 233 with the changes of 237 n.º 2 and 241. -/
def molduraFinal (c : Classe) (k : Culpa) (a : Agente) (reinc domestico tardio : Bool) : Moldura :=
  tetoTardio (atenuaDomestico (agravaReincidencia (molduraAgente c k a) reinc) domestico) tardio

theorem meiosAgente_cases (a : Agente) : meiosAgente a = 2 ∨ meiosAgente a = 3 ∨ meiosAgente a = 4 := by
  cases a with
  | singular => simp [meiosAgente]
  | colectiva n => simp only [meiosAgente]; split <;> simp

/-- No division above rounds: the limits are exact in twelfths of a cent. -/
theorem divisoes_exactas (c : Classe) (k : Culpa) (a : Agente) (reinc domestico : Bool) :
    let f := molduraAgente c k a
    let g := agravaReincidencia f reinc
    let h := atenuaDomestico g domestico
    2 * f.lo = (moldura233 c k).lo * meiosAgente a ∧ 2 * f.hi = (moldura233 c k).hi * meiosAgente a ∧
    3 * g.lo = f.lo * (if reinc then 4 else 3) ∧ 3 * g.hi = f.hi * (if reinc then 4 else 3) ∧
    2 * h.lo = g.lo * (if domestico then 1 else 2) ∧ 2 * h.hi = g.hi * (if domestico then 1 else 2) ∧
    h.lo % 4 = 0 := by
  unfold molduraAgente
  rcases meiosAgente_cases a with h | h | h <;> rw [h] <;> revert c k reinc domestico <;> intro c k r d <;>
    cases c <;> cases k <;> cases r <;> cases d <;> decide

/-- Negligence by an entity with 50 or more workers is punished with the frame of an individual's intent. -/
theorem negligencia_da_grande_como_dolo (c : Classe) (n : Nat) (h : 50 ≤ n) :
    molduraAgente c .negligencia (.colectiva n) = molduraAgente c .dolo .singular := by
  have : meiosAgente (.colectiva n) = 4 := by simp only [meiosAgente]; rw [if_neg (by omega)]
  unfold molduraAgente; rw [this]; cases c <;> decide

/-- The cap of 241 n.º 1 always lowers the maximum, for every class, fault, offender and circumstance. -/
theorem teto_sempre_reduz (c : Classe) (k : Culpa) (a : Agente) (r d : Bool) :
    (molduraFinal c k a r d true).hi < (molduraFinal c k a r d false).hi ∧
    4 * (molduraFinal c k a r d true).hi = 7 * (molduraFinal c k a r d true).lo := by
  unfold molduraFinal molduraAgente
  rcases meiosAgente_cases a with h | h | h <;> rw [h] <;>
    cases c <;> cases k <;> cases r <;> cases d <;> decide

/-- If the 75 % were measured on the minimum of 233 n.ºs 1–3 before the increase of n.º 4, the maximum would fall below
the minimum for every entity with 50 or more workers. -/
theorem teto_sobre_base_vazio (c : Classe) (k : Culpa) (n : Nat) (h : 50 ≤ n) :
    (moldura233 c k).lo * 7 / 4 < (molduraAgente c k (.colectiva n)).lo := by
  have : meiosAgente (.colectiva n) = 4 := by simp only [meiosAgente]; rw [if_neg (by omega)]
  unfold molduraAgente; rw [this]; cases c <;> cases k <;> decide

/-! ### Concurrence -/

/-- One of the offences in concurrence: fine set for it, and the legal maximum of its frame. -/
structure Infracao where
  coima : Nat
  maximo : Nat

def somaCoimas (l : List Infracao) : Nat := (l.map (·.coima)).foldr (· + ·) 0
def maiorCoima (l : List Infracao) : Nat := (l.map (·.coima)).foldr max 0
def maiorMaximo (l : List Infracao) : Nat := (l.map (·.maximo)).foldr max 0

/-- Source: Lei 110/2009 [anexo] art. 235 n.ºs 1–3 (vigor 1900-01-01). Limits of the single fine for several offences: at
least the highest fine set for one of them; at most their sum, and never more than twice the highest legal maximum. -/
def moldura235 (l : List Infracao) : Moldura := ⟨maiorCoima l, min (somaCoimas l) (2 * maiorMaximo l)⟩

/-- The fine `x` respects the limits of art. 235. -/
def admissivel235 (l : List Infracao) (x : Nat) : Prop := (moldura235 l).lo ≤ x ∧ x ≤ (moldura235 l).hi

/-- Each fine is within the legal maximum of its offence. -/
def legais (l : List Infracao) : Prop := ∀ i ∈ l, i.coima ≤ i.maximo

theorem maior_le_soma (l : List Infracao) : maiorCoima l ≤ somaCoimas l := by
  induction l with
  | nil => simp [maiorCoima, somaCoimas]
  | cons a r ih => simp only [maiorCoima, somaCoimas, List.map_cons, List.foldr_cons] at *; omega

theorem maior_le_maximo (l : List Infracao) (h : legais l) : maiorCoima l ≤ maiorMaximo l := by
  induction l with
  | nil => simp [maiorCoima, maiorMaximo]
  | cons a r ih =>
    have h1 := h a (by simp)
    have h2 := ih (fun i hi => h i (by simp [hi]))
    simp only [maiorCoima, maiorMaximo, List.map_cons, List.foldr_cons] at *; omega

/-- The limits of art. 235 never contradict each other. -/
theorem moldura235_nao_vazia (l : List Infracao) (h : legais l) : (moldura235 l).lo ≤ (moldura235 l).hi := by
  have := maior_le_soma l; have := maior_le_maximo l h
  simp only [moldura235]; omega

/-- The total required by Lei 107/2009 for offences in concurrence ("cúmulo material"). -/
def cumulo107 (l : List Infracao) : Nat := Law.Trabalho.Contraordenacoes.cumuloMaterial (l.map (·.coima))

/-- **Finding.** The sum ordered by Lei 107/2009 breaks art. 235 exactly when it exceeds twice the highest maximum. -/
theorem concurso_incompativel_iff (l : List Infracao) :
    ¬ admissivel235 l (cumulo107 l) ↔ 2 * maiorMaximo l < cumulo107 l := by
  have h1 := maior_le_soma l
  have h2 : cumulo107 l = somaCoimas l := rfl
  simp only [admissivel235, moldura235]; omega

/-- With two offences both rules can always be met. -/
theorem concurso_dois_compativel (a b : Infracao) (h : legais [a, b]) :
    admissivel235 [a, b] (cumulo107 [a, b]) := by
  apply Classical.byContradiction
  rw [concurso_incompativel_iff]
  have ha := h a (by simp); have hb := h b (by simp)
  have h2 : cumulo107 [a, b] = somaCoimas [a, b] := rfl
  rw [h2]
  simp only [maiorMaximo, somaCoimas, List.map_cons, List.map_nil, List.foldr_cons, List.foldr_nil]
  omega

/-- **Finding.** Three very serious negligent offences of an individual, 5000 € each: Lei 107/2009 requires 15 000 €,
art. 235 allows at most 12 500 €. -/
theorem concurso_incompativel_exemplo :
    let i : Infracao := ⟨1200 * 5000, (molduraAgente .muitoGrave .negligencia .singular).hi⟩
    legais [i, i, i] ∧ cumulo107 [i, i, i] = 1200 * 15000 ∧ (moldura235 [i, i, i]).hi = 1200 * 12500 := by
  refine ⟨?_, by decide, by decide⟩
  intro i hi; simp at hi; subst hi; decide

/-! ## Ancillary sanctions (238, 243) -/

inductive Sancao
  /-- Loss of access to measures for job creation and for the return to work of people out of the labour market. -/
  | privacaoEstimulosEmprego
  /-- Loss of any support, subsidy or benefit from a public body, including tax, contributory or from European funds. -/
  | privacaoApoiosPublicos
  /-- Exclusion from public auctions and tenders. -/
  | privacaoConcursosPublicos
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 238 n.ºs 1–2 (vigor 1900-01-01). The authority may ("podem") apply the loss of access to
employment measures to a repeat offender in serious or very serious offences, for at most 24 months. -/
def facultativa238 (c : Classe) (reinc : Bool) (s : Sancao) (meses : Nat) : Bool :=
  reinc && decide (c ≠ .leve) && decide (s = .privacaoEstimulosEmprego) && decide (meses ≤ 24)

/-- Offences relevant to art. 243. -/
inductive Infracao243
  /-- Admission not communicated (artigo 29.º). -/
  | faltaComunicacaoAdmissao (muitoGrave trabalhadorComDesempregoOuDoenca : Bool)
  /-- Worker left out of the declaration of earnings (artigo 40.º). -/
  | naoInclusaoNaDeclaracao (muitoGrave trabalhadorComDesempregoOuDoenca : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 243 n.º 1 a)–b) (vigor 2023-05-01). The worker was receiving unemployment or sickness
benefits: the sanction is applied together with the fine. -/
def necessariaN1 : Infracao243 → Bool
  | .faltaComunicacaoAdmissao _ b => b
  | .naoInclusaoNaDeclaracao _ b => b
  | .outra => false

/-- Very serious offence provided for in artigos 29.º or 40.º. -/
def muitoGrave2940 : Infracao243 → Bool
  | .faltaComunicacaoAdmissao g _ => g
  | .naoInclusaoNaDeclaracao g _ => g
  | .outra => false

/-- Source: Lei 110/2009 [anexo] art. 243 n.º 2 (vigor 2023-05-01). Repetition in the very serious offences of those two
articles. With `mesmoTipo` the earlier offence must be one of them too. -/
def necessariaN2 (mesmoTipo : Bool) (i : Infracao243) (reinc anteriorDe29ou40 : Bool) : Bool :=
  muitoGrave2940 i && reinc && (!mesmoTipo || anteriorDe29ou40)

/-- Source: Lei 110/2009 [anexo] art. 243 n.ºs 1–2 (vigor 2023-05-01). Sanctions that must be applied, each with its maximum
length in months ("até dois anos" in n.º 2; the general limit of 238 n.º 2 for n.º 1). -/
def necessarias243 (mesmoTipo : Bool) (i : Infracao243) (reinc anteriorDe29ou40 : Bool) : List (Sancao × Nat) :=
  (if necessariaN1 i then [(.privacaoEstimulosEmprego, 24)] else []) ++
  (if necessariaN2 mesmoTipo i reinc anteriorDe29ou40 then
    [(.privacaoApoiosPublicos, 24), (.privacaoConcursosPublicos, 24)] else [])

/-! ## Prescription of the offence and of the fine (245, 246) -/

/-- Total days of suspension. -/
def diasSuspensos : List Evento → Nat
  | [] => 0
  | .suspende _ n :: r => n + diasSuspensos r
  | .interrompe _ :: r => diasSuspensos r

/-- Absolute limit of the general regime of contra-ordenações (and of Lei 107/2009, 54.º n.º 3 and 57.º n.º 2): the period
plus half, seven years and a half, leaving out the time of suspension. -/
def limiteAbsoluto (inicio : Date) (evs : List Evento) : Date := (addMonths inicio 90).addDays (diasSuspensos evs)

/-- Last day of a five-year period with that absolute limit. -/
def termoCO (inicio : Date) (evs : List Evento) : Date :=
  if termo5 inicio evs ≤ limiteAbsoluto inicio evs then termo5 inicio evs else limiteAbsoluto inicio evs

/-- Source: Lei 110/2009 [anexo] art. 245 (vigor 1900-01-01). The proceedings are extinguished once five years have passed
since the offence, subject to the suspensions and interruptions of the general regime (events and absolute limit). -/
def procedimentoPrescrito (pratica : Date) (evs : List Evento) (hoje : Date) : Bool :=
  decide (termoCO pratica evs < hoje)

/-- Source: Lei 110/2009 [anexo] art. 246 (vigor 1900-01-01). The fine is prescribed five years after the decision became
definitive or res judicata, subject to the same general rules. -/
def coimaPrescrita (decisaoDefinitiva : Date) (evs : List Evento) (hoje : Date) : Bool :=
  decide (termoCO decisaoDefinitiva evs < hoje)

/-- However many interruptions there are, proceedings never outlive the absolute limit, unlike debts
(`interrupcao_reinicia`). -/
theorem procedimento_limite (p : Date) (evs : List Evento) (hoje : Date) (h : limiteAbsoluto p evs < hoje) :
    procedimentoPrescrito p evs hoje = true := by
  simp only [procedimentoPrescrito, termoCO, decide_eq_true_eq]
  split
  · rename_i h'
    exact Nat.lt_of_le_of_lt h' h
  · exact h

/-! ## Voluntary scheme: choice of bracket (183) -/

/-- Source: Lei 110/2009 [anexo] art. 183 n.º 1 (vigor 1900-01-01). After more than 12 months of contributions in the general
regime of employees on amounts above the highest bracket of the voluntary scheme, the beneficiary may choose that
highest bracket at any age. `escaloes` is in increasing order (table of artigo 180.º, not in the DB). -/
def opcao183n1 (escaloes : List Cents) (mesesRegimeGeralAcimaDoTopo : Nat) : Option Cents :=
  if 12 < mesesRegimeGeralAcimaDoTopo then escaloes.getLast? else none

/-- Source: Lei 110/2009 [anexo] art. 183 n.º 2 (vigor 1900-01-01). After leaving the voluntary scheme and contributing more
than 12 months to a compulsory regime on a base above the former voluntary one, the beneficiary who returns may
choose the bracket equal to or immediately above that base, at any age. -/
def opcao183n2 (escaloes : List Cents) (retoma : Bool) (mesesRegimeObrigatorio : Nat)
    (baseAnteriorSSV baseObrigatoria : Cents) : Option Cents :=
  if retoma && decide (12 < mesesRegimeObrigatorio) && decide (baseAnteriorSSV < baseObrigatoria) then
    escaloes.find? (fun e => decide (baseObrigatoria ≤ e))
  else none

/-- n.º 2 names no bracket when the compulsory base is above all of them. -/
theorem sem_escalao_acima_do_topo (es : List Cents) (n : Nat) (b0 b : Cents) (h : ∀ e ∈ es, e < b) :
    opcao183n2 es true n b0 b = none := by
  unfold opcao183n2
  split
  · rw [List.find?_eq_none]
    intro e he; have := h e he; simp; omega
  · rfl

/-! ## Voluntary contributions without an employer (251, 252) -/

/-- Situation, on becoming an old-age pensioner, of a contributor of artigo 249.º a). -/
structure Passagem where
  /-- Last real or conventional earnings registered, if the person was working. -/
  emActividade : Option Cents
  /-- Reference earnings of a benefit giving equivalence to contributions, if one was being received. -/
  prestacaoEquivalencia : Option Cents

/-- Source: Lei 110/2009 [anexo] art. 251 n.º 1 a)–b) (vigor 1900-01-01). Monthly base for holders of an early pension: last
registered earnings if working, or the reference earnings of the benefit. Returns every base the text assigns. -/
def bases251n1 (p : Passagem) : List Cents := p.emActividade.toList ++ p.prestacaoEquivalencia.toList

/-- Source: Lei 110/2009 [anexo] art. 251 n.º 2 (vigor 1900-01-01). Monthly base for the purchase of bonus periods, in twelfths
of a cent: average of the last 12 months with registered earnings, updated, before the month of the request.
`registos` lists those updated earnings, latest first. -/
def base251n2Doze (registos : List Cents) : Option Int :=
  if 12 ≤ registos.length then some (registos.take 12).sum else none

/-- Protection bought with the contributions. -/
inductive Ambito
  | invalidezVelhiceMorte
  | velhiceMorte
  deriving DecidableEq, Repr

/-- Protection by artigos 250.º and 258.º (same text): no invalidity cover for someone who already holds an old-age
pension when applying. -/
def ambitoVoluntario (titularPensaoVelhice : Bool) : Ambito :=
  if titularPensaoVelhice then .velhiceMorte else .invalidezVelhiceMorte

/-- Source: Lei 110/2009 [anexo] art. 252 n.ºs 1–2 (vigor 1900-01-01). Rate without an employer: 26,9 % with invalidity cover,
22,7 % for old age and death only. -/
def taxa252 : Ambito → Rate
  | .invalidezVelhiceMorte => 26900
  | .velhiceMorte => 22700

/-- Source: Lei 110/2009 [anexo] art. 260 n.ºs 1–2 (vigor 1900-01-01). Rate on the payment of prescribed contributions: 26,9 %
or 22,7 %, by the same distinction. -/
def taxa260 : Ambito → Rate
  | .invalidezVelhiceMorte => 26900
  | .velhiceMorte => 22700

/-! ## Retroactive contributions (257, 259) -/

/-- Means of proof of n.º 1 of artigo 256.º. -/
inductive Prova
  /-- a) tax declarations. -/ | declaracoesFiscais
  /-- b) staff lists filed in time. -/ | mapasPessoal
  /-- c) judgment on dismissal, termination or wage claims. -/ | sentencaLaboral
  /-- d) judgment against employer and social security recognising the work. -/ | sentencaReconhecimento
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 257 (vigor 1900-01-01). Domestic worker without the declaration of artigo 255.º: work done
before the 12 months that precede the month of payment counts only if proved by one of the two kinds of judgment.
Months are numbered consecutively. Later work, or work that was declared, follows the general list. -/
def provaAceiteDomestico (fezDeclaracao : Bool) (mesActividade mesPagamento : Nat) (p : Prova) : Bool :=
  if !fezDeclaracao && decide (mesActividade + 12 < mesPagamento) then
    decide (p = .sentencaLaboral) || decide (p = .sentencaReconhecimento)
  else true

/-- Protection system of the worker when applying. -/
inductive Sistema
  /-- Social security; `alineaA` is the base of n.º 1 a) when that case applies (its text is not in the DB). -/
  | segurancaSocial (alineaA : Option Cents)
  /-- Another system; `provadas` are the earnings of the 12 months before the request, if its managing body declares them. -/
  | outro (provadas : Option (List Cents))

/-- Source: Lei 110/2009 [anexo] art. 259 n.ºs 1–2 (vigor 2014-01-01). Monthly base for prescribed contributions, in twelfths of a
cent: three times the IAS, except in the case of n.º 1 a), and except for a worker of another system who proves the
earnings of the last 12 months, whose average is then used. -/
def base259Doze (ias : Cents) : Sistema → Int
  | .segurancaSocial (some v) => 12 * v
  | .segurancaSocial none => 12 * (3 * ias)
  | .outro none => 12 * (3 * ias)
  | .outro (some l) => l.sum

/-! ## Refund of the beneficiary's contributions (262, 265, 266) -/

/-- Facts about the beneficiary. -/
structure Beneficiario where
  idade : Nat
  /-- "Incapacidade total permanente para o trabalho". -/
  incapacidadeTotal : Bool
  /-- Calendar years with registered earnings. -/
  anosCivis : Nat
  /-- Exempt from the qualifying period for invalidity (DL 187/2007, 16.º n.º 3). -/
  dispensado : Bool

/-- Qualifying period for the invalidity pension met (3 years, total incapacity). -/
def garantiaInvalidez (b : Beneficiario) : Bool := decide (3 ≤ b.anosCivis) || b.dispensado
/-- Qualifying period for the old-age pension met (15 years). -/
def garantiaVelhice (b : Beneficiario) : Bool := decide (15 ≤ b.anosCivis)

/-- Source: Lei 110/2009 [anexo] art. 262 a) (vigor 1900-01-01). Total permanent incapacity without the qualifying period for the
pension. -/
def reembolsoA (b : Beneficiario) : Bool := b.incapacidadeTotal && !garantiaInvalidez b
/-- Source: Lei 110/2009 [anexo] art. 262 b) (vigor 1900-01-01). Aged 70 without the qualifying period for the old-age pension. -/
def reembolsoB (b : Beneficiario) : Bool := decide (70 ≤ b.idade) && !garantiaVelhice b

/-- Source: Lei 110/2009 [anexo] art. 265 (vigor 2014-01-01). Those in the situations of 262 can apply from the day they turn 70. -/
def podeRequerer (b : Beneficiario) : Bool := (reembolsoA b || reembolsoB b) && decide (70 ≤ b.idade)

/-- **Finding.** A disabled beneficiary entitled under a) cannot apply before the age of 70. -/
theorem invalido_espera_pelos_70 (b : Beneficiario) (h : b.idade < 70) : podeRequerer b = false := by
  simp [podeRequerer]; omega

/-- **Finding.** With art. 265 applied literally, the right can be exercised exactly by those of b): a) adds nobody. -/
theorem alinea_a_sem_efeito (b : Beneficiario) : podeRequerer b = reembolsoB b := by
  rw [Bool.eq_iff_iff]
  simp only [podeRequerer, reembolsoA, reembolsoB, garantiaInvalidez, garantiaVelhice, Bool.and_eq_true,
    Bool.or_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- Source: Lei 110/2009 [anexo] art. 266 n.ºs 1–2 (vigor 1900-01-01). Refund rate: 8,5 %, less the difference between the global
rate of the general regime (34,75 %) and a lower global rate at which the contributions were calculated. The
text sets no floor at zero. -/
def taxaReembolso (taxaGlobal : Int) : Int :=
  if taxaGlobal < r53.global then 8500 - (r53.global - taxaGlobal) else 8500

/-- **Finding.** There is something to refund only if the global rate was above 26,25 %. -/
theorem reembolso_positivo_iff (g : Int) : 0 < taxaReembolso g ↔ 26250 < g := by
  unfold taxaReembolso
  have : r53.global = 34750 := rfl
  rw [this]; split <;> omega

/-- **Finding.** The rates in force for employees and assimilated workers that leave nothing to refund, and the rates of the
self-employed, which also do. -/
theorem regimes_sem_reembolso :
    (inForce.filter (fun r => decide (taxaReembolso r.global ≤ 0))).map (·.art) =
      ["83.1", "83-D.1", "91.2", "91.4", "107.1", "109.1", "127.1"] ∧
    taxaReembolso Law.SegSocial.Indep.tiRate = -4850 ∧ taxaReembolso Law.SegSocial.Indep.eniRate = -1050 := by decide

/-- **Finding.** A disabled worker pays the same 11 % as any employee (only the employer's part is reduced), yet the
formula gives −3,35 % instead of 8,5 %. -/
theorem deficiente_paga_11_sem_reembolso :
    r109.worker = r53.worker ∧ taxaReembolso r109.global = -3350 ∧ taxaReembolso r53.global = 8500 := by decide

end Law.Acts.Lei_110_2009.P003
