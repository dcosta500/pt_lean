import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): sociedades por quotas (231 to 270-C), constitution of the SA

## Articles formalized
Sociedades por quotas: 231 (refusal of consent to a transfer), 234 to 236 (amortization), 242 (judicial exclusion),
242-E (duties on registration), 243 (suprimentos), 247 (forms of resolution), 248 (general meetings), 253 (substitution of
managers), 254 (non-competition), 257 (dismissal), 258 (resignation), 261 (several managers), 262 (audit), 262-A (duty of
prevention), 268 (contributions in a capital increase), 270 (dissolution), 270-C (single-member companies).
Sociedades anónimas: 273 (number of shareholders), 279 to 281 (constitution with public subscription), 285 (contributions).

## Modelling choices and readings
* Money is in cents, percentages in milli-percent. Dates are compared by their day number
  (`Date.toDays`). A period of `n` days after `d` has day `d + n` as its last day, but "quinze dias"
  is two weeks (Código Civil 279 d) and 296, `Law.Prazos.ccEff`); periods in months or years end on
  the corresponding day (`addMonths`).
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e); `fimParaActo`, `passaFim`), because the Code has no rule of its own. It does
  not pass in the durations of 231 n.º 3, 242-E n.º 3, 243, 254 n.º 4, 257 n.º 7, 279, 280 n.º 1
  and 285 n.º 1, nor in the second month of 285 n.º 4.
* Both ends of the limitation of 254 n.º 6, the 90 days and the five years, pass from a Sunday or
  holiday too (`termo254`; Código Civil arts. 279 e) and 296), because the right is claimed by an
  act. The other reading: a prescription is a duration, and its end does not pass.
* A minimum notice of `n` days (248, 268 n.º 5) is met from day `d + n`; for 15 days this is also
  the first day after two full weeks. In the same way the "oito dias depois" of 258 is day `d +
  8`, the first day after one full week.
* An act dated after `hoje` does not exist yet: it is left out before the period is checked. A
  failure exists only after the last day of the period.
* 231 n.º 2 b): the condition is cumulative ("e"); "não respeitarem a forma escrita" is met if one of the two is not written.
  If the failure is not imputable to the company, the text says only that the transfer does not become free.
  n.º 2 d): an offer above the value of the deal is accepted as containing the equal value. n.º 3: the text does not
  say at which day the three years are measured; it is an input.
* 234 n.º 2: the text does not state the effect of a late resolution, so timeliness is kept apart from effectiveness.
* 235 n.º 1: an agreement of the parties is applied before the contract; n.º 2 looks only at the contract.
* 236 n.º 3: the test uses the payment that falls due. n.º 4: the minimum quota is the 1 € of CSC 219 n.º 3.
* 236 n.º 4: a choice of partial amortization that leaves an illegal quota has no effect, so another
  choice may still be made while the 30 days run.
* 242-E n.º 3: the later duty is the five years of CSC 157 n.º 4, counted here from the end of the liquidation.
* 242-E n.º 4: access given after the five days does not undo the breach.
* 243 n.º 2: a term stipulated later runs from the stipulation; for a deferral it runs from the constitution of the credit.
* 247 n.º 3: an answer that arrives after the period counts as no answer, that is, as assent.
* 253 n.º 3 is applied after the definitive lack of a manager whose intervention the contract requires.
* 254 n.º 3: the holding must be in a company whose activity competes. n.º 4 is a presumption, so there is an input for its
  rebuttal.
* 257 n.º 3: the special right is read as excluding dismissal by mere resolution without the consent of its holder.
  n.º 7: the limit is the rest of the term of office, or four years if there is no term; `leituras257` gives the cases
  in which taking the shorter of the two differs.
* 257 n.ºs 3 to 5: the company's own request for dismissal is allowed only for a manager with a special right and not in a
  company of two members (read from n.º 3 second sentence and n.º 5).
* 262 n.ºs 2 and 3: the two limits exceeded need not be the same in both years. The limits are a parameter (n.º 7).
* 268 n.ºs 3 and 4: a declaration made before the last new member accepted does not count.
  n.º 5: the date set by the company passes too, as the end of the time to accept. In the other
  reading it is a day chosen by the company and not the end of a period, so it does not pass.
* 270-C n.º 4: the dissolution is "por via administrativa", so the days are working days (CPA, art.
  87, `cpaEnd`). In the other reading the period runs in a registry service, whose periods are
  continuous (Código do Registo Predial, art. 155 n.º 2).
* 270-C n.º 4: the days are counted from the notification that grants them (DL 76-A/2006, anexo III,
  arts. 8 n.º 3 and 9 n.º 1 b)). "Prorrogado até 90 dias" is a total of 90 days
  from it, not 90 more.
* 279 n.º 2: the minimum capital is that of 276 n.º 5 (see Findings), in euros (the DB text of 276 omits the unit; DL 49/2010
  art. 2 has "50 000 euros").
* 281: votes are votes cast, as in CSC 386 n.º 1. The text does not give the majority for a second date at which half of the
  subscribers are present; the rule of n.º 5 is applied, because n.º 6 is limited to the other case.
* 285 n.ºs 2 and 3: who has paid is not in default, even if the payment came after the period.
* 285 n.º 4: "durante o segundo dos referidos meses" follows a period now given as "90 dias"; it is read as the second
  month after the notice, and `leituras285` shows that days 31 to 60 would differ.

## Findings
* `remissao279`: CSC 279 n.º 2 requires the founders to subscribe "o capital mínimo prescrito no n.º 3 do artigo 276.º".
  Since DL 49/2010 the minimum capital is in 276 n.º 5, and n.º 3 is the minimum value of one share (1 cent). Read to
  the letter, one cent is enough. The DB text of DL 76-A/2006 (art. 279 n.º 2 and art. 533 n.º 6) shows that n.º 3 of 276 then
  held the minimum capital; DL 49/2010 art. 2 rewrote both 276 and 279 and left the old number.
* `prescrito_antes_de_nascer`: CSC 254 n.º 6 limits the rights of the company "em qualquer caso, no prazo de cinco anos
  contados do início dessa actividade". If a manager was already competing when appointed, hid it,
  and the five years, passed from a Sunday or holiday, had ended, the breach starts on the
  appointment and the rights are already time-barred. It depends on reading "dessa
  actividade" as the activity itself ("actividade exercida pelo gerente"), not its exercise while in office; the general rule
  of Código Civil 306 n.º 1 (no limitation before the right can be exercised) points to the second reading, but n.º 6 fixes its
  own starting point, so which prevails is open.
* `lacuna_prazo_de_um_ano`: CSC 243 n.º 2 covers a term "superior a um ano" and n.º 3 the absence of a term or "prazo
  inferior". A loan for exactly one year, left unclaimed for any length of time, gives neither sign of permanence. It depends
  on reading "inferior" as below one year. Creditors may still prove permanence (n.º 4).

## Left out
The valuation of quotas (CSC 105 n.º 2, Código Civil 1021); appointment of the auditor in default (CSC 416 to 418);
incompatibilities and reports (262 n.ºs 5, 6); the SA rules applied by reference (248 n.º 1, 262-A n.º 4, 281 n.º 2).
-/

namespace Law.Acts.DL_262_1986.P005

open Law Law.Prazos

/-! ## Helpers -/

/-- `omega` after unfolding the abbreviations of `Law.Common`, which it does not see through. -/
local macro "omegaC" : tactic => `(tactic| first | omega | (simp only [Law.Cents, Law.Rate] at *; omega))

/-- Day number of the last day of a period of `n` days after `d` (Código Civil 279 b), d)). -/
def fimDias (d : Date) (n : Nat) : Nat := d.toDays + ccEff n

/-- Day number of the last day of a period of `n` months after `d` (Código Civil 279 c)). -/
def fimMeses (d : Date) (n : Nat) : Nat := (addMonths d n).toDays

/-- Day number of the end of a period of `n` days after `d` for an act: `fimDias`, passed from a
Sunday or holiday to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), d), e) (vigor 1900-01-01). -/
def fimParaActo (d : Date) (n : Nat) : Nat := ccEnd calendario d.toDays n

/-- The act of day `x` is no later than the end of the `n` days after `d`. -/
def emPrazo (d : Date) (n : Nat) (x : Date) : Bool := decide (x.toDays ≤ fimParaActo d n)

/-- On day `hoje` the `n` days after `d` to do an act are over. -/
def actoFindo (d : Date) (n : Nat) (hoje : Date) : Bool := decide (fimParaActo d n < hoje.toDays)

/-- The act of day `x` exists on day `hoje` and is in time. -/
def feitoEmPrazo (d : Date) (n : Nat) (hoje x : Date) : Bool :=
  decide (x.toDays ≤ hoje.toDays) && emPrazo d n x

/-- Passing never brings the end of a period forward. -/
theorem fimDias_le_fimParaActo (d : Date) (n : Nat) : fimDias d n ≤ fimParaActo d n := roll_ge _ _

/-- For 16 days or more, the end is at least `n` days after `d`. -/
theorem fimParaActo_ge (d : Date) (n : Nat) (h : 16 ≤ n) : d.toDays + n ≤ fimParaActo d n := by
  have h1 := fimDias_le_fimParaActo d n
  have h2 : ccEff n = n := by
    unfold ccEff
    rw [if_neg (by omega), if_neg (by omega)]
  rw [fimDias, h2] at h1
  exact h1

/-- On day `hoje` the `n` days after `d` are over, for a duration that is not a period for an act.
-/
def findo (d : Date) (n : Nat) (hoje : Date) : Bool := decide (fimDias d n < hoje.toDays)

/-! ## CSC 231 — refusal of consent to the transfer of a quota -/

/-- Proposal of amortization or acquisition sent with the refusal. -/
structure Proposta231 where
  /-- Consideration offered in cash. -/
  oferta : Cents
  /-- It covers all the quotas for which the member asked for consent at the same time. -/
  abrangeTodasAsQuotas : Bool
  diferePagamento : Bool
  garantiaAdequadaNoMesmoActo : Bool

/-- The transfer for which consent was asked. -/
structure Cessao231 where
  gratuita : Bool
  /-- Value resulting from the deal envisaged by the transferor. -/
  valorDoNegocio : Cents
  simulacaoProvadaPelaSociedade : Bool
  /-- Real value (Código Civil 1021) at the time of the resolution. -/
  valorReal : Cents

/-- Source: DL 262/1986 [anexo] art. 231 n.º 2 d) (vigor 2006-06-30). Consideration the company must offer: the value of the
deal, or the real value if the transfer is gratuitous or the company proves that the value was simulated. -/
def contrapartidaDevida231 (c : Cessao231) : Cents :=
  if c.gratuita || c.simulacaoProvadaPelaSociedade then c.valorReal else c.valorDoNegocio

/-- Source: DL 262/1986 [anexo] art. 231 n.º 2 c), d), e) (vigor 2006-06-30). The proposal has none of the defects that make the
transfer free. -/
def propostaConforme231 (c : Cessao231) (p : Proposta231) : Bool :=
  p.abrangeTodasAsQuotas && decide (contrapartidaDevida231 c ≤ p.oferta) &&
    (!p.diferePagamento || p.garantiaAdequadaNoMesmoActo)

/-- Source: DL 262/1986 [anexo] art. 231 n.º 3 (vigor 2006-06-30). N.ºs 1 and 2 apply only if on day `ref` the quota has belonged for
more than three years (since `desde`) to the transferor, the spouse, or a person whom either succeeded on death. -/
def aplicavel231 (desde ref : Date) : Bool := decide (fimMeses desde 36 < ref.toDays)

/-- What followed the proposal. -/
structure Seguimento231 where
  comunicacao : Date
  aceitacao : Option Date
  /-- Proposal and acceptance are both in writing. -/
  ambasEscritas : Bool
  /-- Day on which the deal was concluded in writing. -/
  contratoEscrito : Option Date
  faltaImputavelASociedade : Bool

inductive Desfecho231
  | recusaMantida | cessaoLivre | aguardaAceitacao | aguardaContrato
  /-- The amortization or acquisition goes ahead in place of the transfer. -/
  | negocioComASociedade
  /-- No written deal in 60 days, for a cause not imputable to the company: the transfer does not become free. -/
  | cessaoNaoLivre
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 231 n.ºs 1, 2, 3 (vigor 2006-06-30). Situation on day `hoje` after the company refused consent. -/
def desfecho231 (aplicavel : Bool) (c : Cessao231) (proposta : Option Proposta231) (s : Seguimento231) (hoje : Date) :
    Desfecho231 :=
  if !aplicavel then .recusaMantida
  else match proposta with
  | none => .cessaoLivre
  | some p =>
    if !propostaConforme231 c p then .cessaoLivre
    else match s.aceitacao.filter (fun a => decide (a.toDays ≤ hoje.toDays)) with
    | none => if actoFindo s.comunicacao 15 hoje then .recusaMantida else .aguardaAceitacao
    | some a =>
      if !emPrazo s.comunicacao 15 a then .recusaMantida
      else if s.ambasEscritas || s.contratoEscrito.any (feitoEmPrazo a 60 hoje) then
        .negocioComASociedade
      else if !actoFindo a 60 hoje then .aguardaContrato
      else if s.faltaImputavelASociedade then .cessaoLivre
      else .cessaoNaoLivre

inductive Adquirente231 | sociosDeclarantes | sociedade
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 231 n.º 4 (vigor 2006-06-30). Once the company resolves to acquire, the right belongs to the
members who declare at that moment that they want the quota; if none does, to the company. -/
def direitoDeAdquirir231 (quotasDosDeclarantes : List Cents) : Adquirente231 :=
  if quotasDosDeclarantes.isEmpty then .sociedade else .sociosDeclarantes

/-- Source: DL 262/1986 [anexo] art. 231 n.º 4 (vigor 2006-06-30). Share `parte` of the acquired quota `valor` for the declaring member
who holds `quota`: exactly proportional among the declaring members. -/
def parteDoSocio231 (quotasDosDeclarantes : List Cents) (valor quota parte : Cents) : Prop :=
  quota ∈ quotasDosDeclarantes ∧ parte * quotasDosDeclarantes.sum = valor * quota

/-- Refusal communicated on 6 September 2026: the two weeks end on Sunday the 20th, so an
acceptance of the Monday is in time. On the 10th that acceptance does not exist yet. -/
example :
    let cessao : Cessao231 := ⟨false, 100000, false, 100000⟩
    let seguimento : Seguimento231 := ⟨⟨2026, 9, 6⟩, some ⟨2026, 9, 21⟩, true, none, false⟩
    let proposta := some (Proposta231.mk 100000 true false false)
    desfecho231 true cessao proposta seguimento ⟨2026, 9, 21⟩ = .negocioComASociedade ∧
    desfecho231 true cessao proposta seguimento ⟨2026, 9, 10⟩ = .aguardaAceitacao := by
  decide +kernel

/-- For a quota held three years or less, the company may refuse without any proposal and the transfer never becomes free. -/
theorem quota_recente_sem_saida (desde ref hoje : Date) (c : Cessao231) (p : Option Proposta231) (s : Seguimento231)
    (h : ref.toDays ≤ fimMeses desde 36) : desfecho231 (aplicavel231 desde ref) c p s hoje = .recusaMantida := by
  have : aplicavel231 desde ref = false := by simp [aplicavel231]; omegaC
  simp [desfecho231, this]

/-! ## CSC 234 and 235 — amortization: resolution, effect, consideration -/

/-- Source: DL 262/1986 [anexo] art. 234 n.º 1 (vigor 1900-01-01). The amortization needs a resolution of the members based on the
legal and contractual conditions, and has effect from its communication to the member affected. -/
def eficaz234 (deliberada pressupostosVerificados : Bool) (comunicacao : Option Date) (hoje : Date) : Bool :=
  deliberada && pressupostosVerificados && comunicacao.any fun d => decide (d.toDays ≤ hoje.toDays)

/-- Source: DL 262/1986 [anexo] art. 234 n.º 2 (vigor 1900-01-01). The resolution must be taken within 90 days of the day on which some
manager learned of the fact that allows the amortization; without such knowledge the period does not run. -/
def tempestiva234 (conhecimentoDeGerente : Option Date) (deliberacao : Date) : Bool :=
  conhecimentoDeGerente.all fun k => emPrazo k 90 deliberacao

/-- Source: DL 262/1986 [anexo] art. 235 n.ºs 1 a), 2 (vigor 1900-01-01). Consideration. By default the liquidation value at the time
of the resolution (`liquidacao`), which the contract or the parties may change. If the quota is listed, attached, seized or in
an insolvent estate (`onerada`), the value in the contract counts only if it is less favourable to the company, that is, higher. -/
def contrapartida235 (onerada : Bool) (liquidacao : Cents) (contrato acordo : Option Cents) : Cents :=
  if onerada then
    match contrato with
    | some c => if liquidacao < c then c else liquidacao
    | none => liquidacao
  else (acordo <|> contrato).getD liquidacao

/-- Source: DL 262/1986 [anexo] art. 235 n.º 1 b) (vigor 1900-01-01). Last days for the two instalments: six months and one year after
the consideration is definitively fixed, each passed from a Sunday or holiday. -/
def prestacoes235 (fixacao : Date) : List Date :=
  [passaFim (addMonths fixacao 6), passaFim (addMonths fixacao 12)]

/-- Source: DL 262/1986 [anexo] art. 235 n.ºs 1 b), 2 (vigor 1900-01-01). Payment dates, with the same power to derogate as for the
value; `contratoMenosFavoravel`: the dates in the contract are less favourable to the company than the legal ones. -/
def vencimentos235 (onerada : Bool) (fixacao : Date) (contrato acordo : Option (List Date)) (contratoMenosFavoravel : Bool) :
    List Date :=
  if onerada then (if contratoMenosFavoravel then contrato.getD (prestacoes235 fixacao) else prestacoes235 fixacao)
  else (acordo <|> contrato).getD (prestacoes235 fixacao)

inductive Escolha235
  | efectivarCredito
  /-- First part of CSC 236 n.º 4: amortization of a part of the quota, in proportion to what was received. -/
  | amortizacaoParcial
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 235 n.º 3 (vigor 1900-01-01). Choices of the creditor if the consideration is not paid in time,
outside the case of CSC 236 n.º 1 (net worth too low). -/
def escolhas235 (faltaDePagamentoTempestivo hipoteseDo236 : Bool) : List Escolha235 :=
  if faltaDePagamentoTempestivo && !hipoteseDo236 then [.efectivarCredito, .amortizacaoParcial] else []

/-- No clause or agreement can bring the price of a seized quota below its liquidation value. -/
theorem onerada_nunca_abaixo (l : Cents) (c a : Option Cents) : l ≤ contrapartida235 true l c a := by
  unfold contrapartida235
  cases c with
  | none => simp
  | some c => simp only [↓reduceIte]; split <;> omegaC

/-! ## CSC 236 — protection of the capital -/

/-- Source: DL 262/1986 [anexo] art. 236 n.ºs 1, 3 (vigor 1900-01-01). After the payment the net worth is not below the sum of the
share capital and the legal reserve. -/
def ressalva236 (situacaoLiquida pagamento capital reservaLegal : Cents) : Bool :=
  decide (capital + reservaLegal ≤ situacaoLiquida - pagamento)

/-- Source: DL 262/1986 [anexo] art. 236 n.ºs 1, 2 (vigor 1900-01-01). The company may amortize only if that test is met at the date of the
resolution, or if it reduces its capital at the same time; the resolution must in either case state expressly that the requirement is met (n.º 2 makes no exception). -/
def deliberacaoRegular236 (situacaoLiquida contrapartida capital reservaLegal : Cents) (reduzCapital mencionaRequisito : Bool) :
    Bool :=
  (reduzCapital || ressalva236 situacaoLiquida contrapartida capital reservaLegal) && mencionaRequisito

inductive Opcao236 | amortizacaoParcial | espera
  deriving DecidableEq

structure Declaracao236 where
  opcao : Opcao236
  data : Date
  escrita : Bool

/-- Source: DL 262/1986 [anexo] art. 236 n.º 4 (vigor 1900-01-01). Nominal value extinguished by the partial amortization: the same
proportion of the quota as the sum received is of the consideration. -/
def parteAmortizada236 (nominal contrapartida recebido amortizado : Cents) : Prop :=
  amortizado * contrapartida = nominal * recebido

/-- Source: DL 262/1986 [anexo] art. 236 n.º 4 (vigor 1900-01-01). "Sem prejuízo do montante legal mínimo da quota": what is left of
the quota after the partial amortization is at least 1 € (CSC 219 n.º 3). -/
def restoLegal236 (nominal contrapartida recebido : Cents) : Bool :=
  decide (Societario.CSC.minQuota * contrapartida ≤ nominal * (contrapartida - recebido))

inductive Estado236
  | pagamentoDevido
  /-- The 30 days to choose are running. -/
  | aguardaOpcao
  /-- The amortization has no effect and the sums received go back to the company. -/
  | semEfeito (aRestituir : Cents)
  | amortizacaoParcial
  /-- The amortization stands and payment waits until the test is met. -/
  | pagamentoEmEspera
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 236 n.ºs 3, 4, 5 (vigor 1900-01-01). Situation on day `hoje`, when a payment is due. `ressalva`: the
test of n.º 3 for that payment. If it fails, the amortization falls unless the person concerned, in writing and within 30 days
of being told that payment is impossible, chooses partial amortization (if the rest of the quota is legal) or to wait. -/
def estado236 (ressalva restoLegal : Bool) (recebido : Cents) (comunicacaoDaImpossibilidade : Date)
    (d : Option Declaracao236) (hoje : Date) : Estado236 :=
  if ressalva then .pagamentoDevido
  else match d.filter (fun d =>
      d.escrita && feitoEmPrazo comunicacaoDaImpossibilidade 30 hoje d.data) with
  | some ⟨.espera, _, _⟩ => .pagamentoEmEspera
  | some ⟨.amortizacaoParcial, _, _⟩ =>
    if restoLegal then .amortizacaoParcial
    else if actoFindo comunicacaoDaImpossibilidade 30 hoje then .semEfeito recebido
    else .aguardaOpcao
  | none =>
    if actoFindo comunicacaoDaImpossibilidade 30 hoje then .semEfeito recebido else .aguardaOpcao

/-- If half of the consideration was received, partial amortization needs a quota of at least 2 €. -/
theorem parcial_a_meio (nominal r : Cents) (h : 0 < r) : restoLegal236 nominal (2 * r) r = true ↔ 200 ≤ nominal := by
  have e : nominal * (2 * r - r) = nominal * r := by congr 1; omegaC
  have e2 : (100 : Int) * (2 * r) = 200 * r := by omegaC
  simp only [restoLegal236, Societario.CSC.minQuota, e, e2, decide_eq_true_eq]
  exact ⟨fun h' => Int.le_of_mul_le_mul_right h' h, fun h' => Int.mul_le_mul_of_nonneg_right h' (Int.le_of_lt h)⟩

/-- The holder of a quota of 1 € who received anything can never use partial amortization: the only choice is to wait. -/
theorem quota_minima_sem_parcial (contra r : Cents) (h : 0 < r) : restoLegal236 100 contra r = false := by
  simp [restoLegal236, Societario.CSC.minQuota]; omegaC

/-! ## CSC 242 — judicial exclusion of a member -/

/-- Source: DL 262/1986 [anexo] art. 242 n.ºs 1, 2 (vigor 1900-01-01). Conditions: disloyal or seriously disturbing conduct that caused or
may cause relevant losses to the company, and an action approved by resolution of the members. -/
def exclusaoProcedente242 (desleal gravementePerturbador prejuizosRelevantesCausadosOuPossiveis accaoDeliberada : Bool) : Bool :=
  (desleal || gravementePerturbador) && prejuizosRelevantesCausadosOuPossiveis && accaoDeliberada

inductive Medida242 | amortizacao | aquisicaoPelaSociedade | aquisicaoPorOutrem
  deriving DecidableEq

inductive Estado242
  | aguardaMedida | excluido (m : Medida242) | exclusaoSemEfeito
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 242 n.º 3 (vigor 1900-01-01). Within 30 days after the judgment becomes final the company must
amortize the quota, acquire it or have it acquired; otherwise the exclusion has no effect. -/
def estado242 (transito : Date) (medida : Option (Date × Medida242)) (hoje : Date) : Estado242 :=
  match medida.filter (fun x => feitoEmPrazo transito 30 hoje x.1) with
  | some x => .excluido x.2
  | none => if actoFindo transito 30 hoje then .exclusaoSemEfeito else .aguardaMedida

/-- Source: DL 262/1986 [anexo] art. 242 n.º 4 (vigor 1900-01-01). The excluded member receives the value of the quota at the date on which
the action was brought, unless the contract provides otherwise. -/
def valor242 (clausula : Option Cents) (valorEm : Date → Cents) (proposicaoDaAccao : Date) : Cents :=
  clausula.getD (valorEm proposicaoDaAccao)

/-- Source: DL 262/1986 [anexo] art. 242 n.º 4 (vigor 1900-01-01). It is paid on the terms of the amortization of quotas (CSC 235). -/
def vencimentos242 (clausula : Option (List Date)) (fixacao : Date) : List Date := clausula.getD (prestacoes235 fixacao)

inductive Pagamento242 | pago | aindaEmPrazo | faltaTempestiva (preferiuIneficacia : Bool)

inductive Alienacao242 | eficaz | suspensa | ineficaz
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 242 n.º 5 (vigor 1900-01-01). If the quota is acquired, by reference to CSC 225 n.º 4 and first part of
n.º 5: the sale is suspended until the price is paid and, if it is not paid in time, the excluded member chooses between his credit
and the ineffectiveness of the sale. -/
def aquisicao242 : Pagamento242 → Alienacao242
  | .pago => .eficaz
  | .aindaEmPrazo => .suspensa
  | .faltaTempestiva preferiuIneficacia => if preferiuIneficacia then .ineficaz else .suspensa

/-- Source: DL 262/1986 [anexo] art. 242 n.º 5 (vigor 1900-01-01). By reference to CSC 225 n.º 3, the acquisition by a member or third party is
signed by the representative of the company and the buyer; the excluded member does not sign. -/
def contratoOutorgado242 (representanteDaSociedade adquirente : Bool) : Bool := representanteDaSociedade && adquirente

/-! ## CSC 242-E — duties of the company on registration -/

/-- A request for registration of a fact about quotas. -/
structure Pedido242E where
  legitimidadeDosInteressados : Bool
  regularidadeFormalDosTitulos : Bool
  validadeDosActos : Bool
  /-- Viable in view of the other legal provisions, the documents and the earlier registrations. -/
  viavelNoMais : Bool
  sujeitoAEncargosFiscais : Bool
  encargosPagos : Bool

/-- Source: DL 262/1986 [anexo] art. 242-E n.ºs 1, 2 (vigor 2006-06-30). Whether the company may have the fact registered. For taxes it checks
only that they are paid, not that the tax administration assessed them correctly. -/
def podePromoverRegisto242E (p : Pedido242E) : Bool :=
  p.legitimidadeDosInteressados && p.regularidadeFormalDosTitulos && p.validadeDosActos && p.viavelNoMais &&
    (!p.sujeitoAEncargosFiscais || p.encargosPagos)

inductive Arquivo242E | sedeDaSociedade | depositario | semDever
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 242-E n.º 3 (vigor 2006-06-30). Where the documents must be on day `hoje`: at the seat until the
liquidation ends, then under the rule for company records (five years with the depositary, CSC 157 n.º 4). -/
def arquivo242E (encerramentoDaLiquidacao : Option Date) (hoje : Date) : Arquivo242E :=
  match encerramentoDaLiquidacao with
  | none => .sedeDaSociedade
  | some e =>
    if hoje.toDays ≤ e.toDays then .sedeDaSociedade
    else if hoje.toDays ≤ fimMeses e 60 then .depositario else .semDever

/-- Source: DL 262/1986 [anexo] art. 242-E n.º 4 (vigor 2006-06-30). On day `hoje` the company has
breached the duty to give access, within five days of the request, to a person who shows a
legitimate interest: the period is over and access was not given in it. -/
def incumpreAcesso242E (interesseAtendivelDemonstrado : Bool) (solicitacao : Date)
    (acesso : Option Date) (hoje : Date) : Bool :=
  interesseAtendivelDemonstrado && actoFindo solicitacao 5 hoje &&
    !(acesso.any (emPrazo solicitacao 5))

/-- Source: DL 262/1986 [anexo] art. 242-E n.º 4 (vigor 2006-06-30). Charge for a copy: none is required, and one that is out of proportion
to the cost of the copy is not allowed. -/
def precoDaCopiaLicito242E (preco : Cents) (desproporcionadoFaceAoCusto : Bool) : Bool :=
  decide (preco = 0) || !desproporcionadoFaceAoCusto

/-! ## CSC 243 — suprimentos -/

/-- How the credit of the member arose. -/
inductive Origem243
  /-- Loan of money or (`coisaFungivel`) another thing. -/
  | emprestimo (dinheiro coisaFungivel : Bool)
  /-- Agreement that defers the maturity of a credit. -/
  | diferimento
  /-- Profits distributed and not collected, with the date of the resolution that approved the distribution. -/
  | lucrosNaoLevantados (deliberacao : Date)

/-- A term for repayment and the day on which it was agreed. -/
structure Prazo243 where
  estipulacao : Date
  reembolso : Date

structure Credito243 where
  origem : Origem243
  constituicao : Date
  prazo : Option Prazo243
  /-- First day on which repayment was demanded, or made. -/
  exigencia : Option Date

/-- Source: DL 262/1986 [anexo] art. 243 n.º 2 (vigor 1900-01-01). Day from which the length of the term is measured: its stipulation
(at the constitution or later); for a deferral the time since the constitution of the credit also counts. -/
def inicioDoPrazo243 (c : Credito243) (p : Prazo243) : Date :=
  match c.origem with
  | .diferimento => c.constituicao
  | _ => p.estipulacao

/-- Source: DL 262/1986 [anexo] art. 243 n.º 2 (vigor 1900-01-01). First sign of permanence: a term for repayment of more than one year. -/
def indicioPrazo243 (c : Credito243) : Bool :=
  c.prazo.any fun p => decide (fimMeses (inicioDoPrazo243 c p) 12 < p.reembolso.toDays)

/-- Source: DL 262/1986 [anexo] art. 243 n.º 3 (vigor 1900-01-01). Start of the year without a demand. -/
def inicioDaInercia243 (c : Credito243) : Date :=
  match c.origem with
  | .lucrosNaoLevantados deliberacao => deliberacao
  | _ => c.constituicao

/-- Source: DL 262/1986 [anexo] art. 243 n.º 3 (vigor 1900-01-01). Second sign: repayment not demanded for one year, where there is no term or
a shorter one ("prazo inferior"). `amplo = false` is the literal reading, below one year; `amplo = true` takes every term not
covered by n.º 2. -/
def indicioInercia243 (amplo : Bool) (c : Credito243) (hoje : Date) : Bool :=
  let fim := fimMeses (inicioDaInercia243 c) 12
  decide (fim < hoje.toDays) && c.exigencia.all (fun e => decide (fim < e.toDays)) &&
    c.prazo.all fun p =>
      let ano := fimMeses (inicioDoPrazo243 c p) 12
      decide (p.reembolso.toDays < ano) || (amplo && decide (p.reembolso.toDays = ano))

/-- The credit as it stood on `dia`: a term stipulated later does not count yet. -/
def comPrazoAte243 (c : Credito243) (dia : Date) : Credito243 :=
  { c with prazo := c.prazo.filter fun p => decide (p.estipulacao.toDays ≤ dia.toDays) }

/-- One of the signs of n.ºs 2 and 3 exists on `dia`.
Source: DL 262/1986 [anexo] art. 243 n.ºs 2 e 3 (vigor 1900-01-01). -/
def indicio243 (c : Credito243) (dia : Date) : Bool :=
  indicioPrazo243 (comPrazoAte243 c dia) || indicioInercia243 false (comPrazoAte243 c dia) dia

/-- Source: DL 262/1986 [anexo] art. 243 n.º 4 (vigor 1900-01-01). Permanence: proved by creditors of the company (even if repayment came before
the year ended), or presumed from a sign that the members do not rebut by showing that the deferral comes from business
unrelated to their status as members. -/
def permanencia243 (c : Credito243) (hoje : Date) (provaDosCredores presuncaoIlidida : Bool) : Bool :=
  provaDosCredores || (indicio243 c hoje && !presuncaoIlidida)

/-- Source: DL 262/1986 [anexo] art. 243 n.º 1 (vigor 1900-01-01). Contract of suprimento: a member lends money or another fungible thing, or
agrees to defer a credit, and the credit becomes permanent. Uncollected profits count as a deferral. -/
def suprimento243 (credorSocio : Bool) (o : Origem243) (permanencia : Bool) : Bool :=
  credorSocio && permanencia &&
    match o with
    | .emprestimo dinheiro coisaFungivel => dinheiro || coisaFungivel
    | .diferimento | .lucrosNaoLevantados _ => true

/-- Source: DL 262/1986 [anexo] art. 243 n.º 5 (vigor 1900-01-01). A third party's credit acquired
by a member inter vivos falls under the regime if one of the signs of n.ºs 2 and 3 exists at the
time of the acquisition. -/
def creditoAdquirido243 (creditoDeTerceiro adquirenteSocio entreVivos : Bool) (c : Credito243)
    (aquisicao : Date) : Bool :=
  creditoDeTerceiro && adquirenteSocio && entreVivos && indicio243 c aquisicao

/-- A credit without a term, acquired on 1 June 2026: a term until 2028 stipulated on 1 September is
no sign at the acquisition, but is one from that day on. -/
example :
    let credito : Credito243 :=
      ⟨.emprestimo true false, ⟨2026, 1, 5⟩, some ⟨⟨2026, 9, 1⟩, ⟨2028, 9, 1⟩⟩, none⟩
    creditoAdquirido243 true true true credito ⟨2026, 6, 1⟩ = false ∧
    indicio243 credito ⟨2026, 9, 1⟩ = true := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 243 n.º 6 (vigor 1900-01-01). Formal validity does not depend on the form used. -/
def formalmenteValido243 (_escrito : Bool) : Bool := true

/-- FINDING. A loan for exactly one year shows neither sign of permanence, however long it is left unclaimed. -/
theorem lacuna_prazo_de_um_ano (c : Credito243) (p : Prazo243) (hoje : Date) (hp : c.prazo = some p)
    (h : p.reembolso = addMonths (inicioDoPrazo243 c p) 12) :
    indicioPrazo243 c = false ∧ indicioInercia243 false c hoje = false := by
  simp [indicioPrazo243, indicioInercia243, hp, h, fimMeses]

/-- With the wider reading there is no gap: every credit left unclaimed for more than a year shows one of the two signs. -/
theorem leitura_ampla_sem_lacuna (c : Credito243) (hoje : Date) (he : c.exigencia = none)
    (h : fimMeses (inicioDaInercia243 c) 12 < hoje.toDays) :
    indicioPrazo243 c = true ∨ indicioInercia243 true c hoje = true := by
  cases hp : c.prazo with
  | none => right; simp [indicioInercia243, he, hp, h]
  | some p =>
    simp [indicioPrazo243, indicioInercia243, he, hp, h]
    omegaC

/-! ## CSC 247 — resolutions by written vote -/

/-- Source: DL 262/1986 [anexo] art. 247 n.º 1 (vigor 1987-07-13). Forms of resolution open to the members. -/
inductive Forma247
  /-- Unanimous resolution in writing (CSC 54). -/
  | unanimePorEscrito
  /-- General meeting without formalities, all present and agreed (CSC 54). -/
  | assembleiaUniversal
  | votoEscrito | assembleiaGeral
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 247 n.º 3 (vigor 1987-07-13). Assent of one member to dispense with the meeting. `resposta`: day of the
answer and whether it agrees. Without an answer in the fifteen days after the letter was sent, assent is presumed. -/
def assentimento247 (expedicao hoje : Date) (resposta : Option (Date × Bool)) : Bool :=
  match resposta.filter (fun r => feitoEmPrazo expedicao 15 hoje r.1) with
  | some r => r.2
  | none => actoFindo expedicao 15 hoje

/-- Source: DL 262/1986 [anexo] art. 247 n.ºs 2, 3, 8 (vigor 1987-07-13). The resolution may go to a written vote: no law or clause forbids it, no
member is barred from voting, the registered letter states the object and the effect of silence, and all members assent. -/
def podeVotarPorEscrito247 (leiOuContratoProibe algumSocioImpedido cartaRegistadaComObjectoEAviso : Bool)
    (expedicao hoje : Date) (respostas : List (Option (Date × Bool))) : Bool :=
  !leiOuContratoProibe && !algumSocioImpedido && cartaRegistadaComObjectoEAviso &&
    respostas.all (assentimento247 expedicao hoje)

/-- Source: DL 262/1986 [anexo] art. 247 n.º 4 (vigor 1987-07-13). The concrete proposal goes to all members with the elements that explain
it and a period of at least ten days to vote. -/
def propostaRegular247 (enviadaATodos comElementosNecessarios : Bool) (diasParaVotar : Nat) : Bool :=
  enviadaATodos && comElementosNecessarios && decide (10 ≤ diasParaVotar)

inductive Voto247 | aprova | rejeita | propoeModificacao | aprovaCondicionalmente
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 247 n.º 5 (vigor 1987-07-13). Only a vote that identifies the proposal and approves it without change or
condition counts as approval; the others reject it. `none`: not a valid vote, the proposal is not identified. -/
def sentido247 (identificaProposta : Bool) (v : Voto247) : Option Bool :=
  if identificaProposta then some (decide (v = .aprova)) else none

/-- Source: DL 262/1986 [anexo] art. 247 n.º 6 (vigor 1987-07-13). Content and delivery of the minutes drawn up by the manager. -/
structure Acta247 where
  verificacaoDasCircunstancias : Bool
  transcreveProposta : Bool
  transcreveVotoDeCadaSocio : Bool
  declaraDeliberacao : Bool
  copiaATodosOsSocios : Bool

/-- Source: DL 262/1986 [anexo] art. 247 n.º 6 (vigor 1987-07-13). The minutes are complete. -/
def actaRegular247 (a : Acta247) : Bool :=
  a.verificacaoDasCircunstancias && a.transcreveProposta && a.transcreveVotoDeCadaSocio && a.declaraDeliberacao &&
    a.copiaATodosOsSocios

/-- Source: DL 262/1986 [anexo] art. 247 n.º 7 (vigor 1987-07-13). Day number on which the
resolution is taken: receipt of the last answer or, if some member did not answer in time, the end
of the period `fim`, already passed from a Sunday or holiday. One entry per member, at least one.
-/
def dataDaDeliberacao247 (fim : Nat) (recepcoes : List (Option Nat)) : Nat :=
  if recepcoes.all (fun r => r.any fun d => decide (d ≤ fim)) then (recepcoes.map (·.getD 0)).foldr max 0 else fim

/-- A single refusal in time blocks the written vote, whatever the capital of that member. -/
theorem uma_recusa_basta (p i c : Bool) (exp hoje d : Date) (rs : List (Option (Date × Bool)))
    (hd : feitoEmPrazo exp 15 hoje d = true) (h : some (d, false) ∈ rs) :
    podeVotarPorEscrito247 p i c exp hoje rs = false := by
  have : rs.all (assentimento247 exp hoje) = false := by
    rw [List.all_eq_false]
    exact ⟨_, h, by simp [assentimento247, Option.filter, hd]⟩
  simp [podeVotarPorEscrito247, this]

/-- A refusal that arrives after the fifteen days has the effect of assent. -/
theorem recusa_tardia_e_assentimento (exp d hoje : Date) (h : fimParaActo exp 15 < d.toDays)
    (h2 : d.toDays ≤ hoje.toDays) :
    assentimento247 exp hoje (some (d, false)) = true := by
  have h3 : feitoEmPrazo exp 15 hoje d = false := by
    simp [feitoEmPrazo, emPrazo]
    omegaC
  simp [assentimento247, Option.filter, h3, actoFindo]
  omegaC

/-- The resolution is never dated after the end of the voting period. -/
theorem data_ate_ao_fim (fim : Nat) (rs : List (Option Nat)) : dataDaDeliberacao247 fim rs ≤ fim := by
  unfold dataDaDeliberacao247
  split
  · rename_i h
    induction rs with
    | nil => simp
    | cons r rs ih =>
      simp only [List.all_cons, Bool.and_eq_true] at h
      have h2 := ih h.2
      cases r with
      | none => simp at h
      | some d =>
        have h1 : d ≤ fim := by simpa using h.1
        simp only [List.map_cons, List.foldr_cons, Option.getD_some]
        omegaC
  · exact Nat.le_refl _

/-! ## CSC 248 — general meetings -/

/-- Source: DL 262/1986 [anexo] art. 248 n.º 1 (vigor 1987-07-13). The rule on general meetings of sociedades anónimas applies only where there
is no specific rule for sociedades por quotas. -/
def regraAplicavel248 {α : Type} (especialDasQuotas : Option α) (dasAnonimas : α) : α := especialDasQuotas.getD dasAnonimas

/-- Source: DL 262/1986 [anexo] art. 248 n.º 2 (vigor 1987-07-13). The minority rights to have a meeting called or a matter put on the agenda belong
to any member, whatever the share of the capital. -/
def direitoDeMinoria248 (socio : Bool) (_percentagemDoCapital : Rate) : Bool := socio

/-- Source: DL 262/1986 [anexo] art. 248 n.º 3 (vigor 1987-07-13). Regular call: by any manager, by registered letter (or with the other
formalities that law or contract require, `outras`: whether they were met), sent at least fifteen days before the meeting, or
more if law or contract set a longer period `prazoMaior`. -/
def convocacaoRegular248 (porGerente cartaRegistada : Bool) (outras : Option Bool) (prazoMaior : Nat)
    (expedicao reuniao : Date) : Bool :=
  porGerente && outras.getD cartaRegistada && decide (expedicao.toDays + max 15 prazoMaior ≤ reuniao.toDays)

/-- A member present, with the capital owned or represented. -/
structure Presente248 where
  capital : Cents
  nascimento : Date

/-- Source: DL 262/1986 [anexo] art. 248 n.º 4 (vigor 1987-07-13). `a` goes before `b`: more capital or, if equal, not younger. -/
def precede248 (a b : Presente248) : Bool :=
  decide (b.capital < a.capital) || (decide (a.capital = b.capital) && decide (a.nascimento.key ≤ b.nascimento.key))

def primeiro248 : List Presente248 → Option Presente248
  | [] => none
  | p :: ps => match primeiro248 ps with
    | none => some p
    | some q => if precede248 q p then some q else some p

/-- Source: DL 262/1986 [anexo] art. 248 n.º 4 (vigor 1987-07-13). Chair of the meeting: the contract decides (`clausula`); by default, the member
present who owns or represents most capital and, if equal, the oldest. -/
def presidente248 (clausula : Option Presente248) (presentes : List Presente248) : Option Presente248 :=
  clausula <|> primeiro248 presentes

/-- Source: DL 262/1986 [anexo] art. 248 n.º 5 (vigor 1987-07-13). A member may always take part in the meeting, even against a clause of the
contract or when barred from voting. -/
def podeParticipar248 (socio _clausulaExclui _impedidoDeVotar : Bool) : Bool := socio

/-- Source: DL 262/1986 [anexo] art. 248 n.º 6 (vigor 1987-07-13). The minutes must be signed by all the members who took part (one entry
each). -/
def actaAssinada248 (assinaturasDosParticipantes : List Bool) : Bool := assinaturasDosParticipantes.all id

/-- A clause with a shorter notice has no effect. -/
theorem prazo_menor_irrelevante (g c : Bool) (o : Option Bool) (n : Nat) (e r : Date) (h : n ≤ 15) :
    convocacaoRegular248 g c o n e r = convocacaoRegular248 g c o 0 e r := by
  have : max 15 n = 15 := by omegaC
  simp [convocacaoRegular248, this]

/-- Nobody present has more capital than the chair chosen by the default rule. -/
theorem presidente_maior_capital (l : List Presente248) (q : Presente248) (h : primeiro248 l = some q) :
    ∀ x ∈ l, x.capital ≤ q.capital := by
  induction l generalizing q with
  | nil => simp
  | cons p ps ih =>
    intro x hx
    simp only [primeiro248] at h
    cases hq : primeiro248 ps with
    | none =>
      have : ps = [] := by
        cases ps with
        | nil => rfl
        | cons a b => simp only [primeiro248] at hq; split at hq <;> (try split at hq) <;> simp at hq
      subst this
      simp [hq] at h hx
      subst h; subst hx; exact Int.le_refl _
    | some w =>
      simp only [hq] at h
      have hw := ih w hq
      split at h
      · rename_i hp
        simp [precede248] at hp
        simp only [Option.some.injEq] at h; subst h
        rcases List.mem_cons.1 hx with rfl | hx
        · omegaC
        · exact hw x hx
      · rename_i hp
        simp [precede248] at hp
        simp only [Option.some.injEq] at h; subst h
        rcases List.mem_cons.1 hx with rfl | hx
        · omegaC
        · have := hw x hx; omegaC

/-! ## CSC 253 — substitution of managers -/

inductive Gerencia253 | gerentes | todosOsSocios | ninguem
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 253 n.ºs 1, 2 (vigor 1900-01-01). Who has the powers of management. If all managers are missing, all the members
have them by law until managers are appointed; if the lack is only temporary, just for acts that cannot wait. -/
def gerencia253 (gerentesEmFuncoes : Nat) (faltaDefinitiva actoNaoPodeEsperar : Bool) : Gerencia253 :=
  if 0 < gerentesEmFuncoes then .gerentes
  else if faltaDefinitiva || actoNaoPodeEsperar then .todosOsSocios
  else .ninguem

inductive Vaga253
  /-- The clause that requires that manager lapses. -/
  | clausulaCaduca
  | aguardaPreenchimento | preenchida
  /-- Any member or manager may ask the court to appoint a manager until the situation is regular. -/
  | podeRequererNomeacaoJudicial
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 253 n.º 3 (vigor 1900-01-01). Situation on day `hoje` after the definitive lack, on day `falta`, of a manager whose
intervention the contract requires to represent the company. `nominal`: the contract requires that person by name. -/
def vaga253 (nominal : Bool) (falta : Date) (preenchimento : Option Date) (hoje : Date) : Vaga253 :=
  if nominal then .clausulaCaduca
  else if preenchimento.any (fun d => decide (d.toDays ≤ hoje.toDays)) then .preenchida
  else if actoFindo falta 30 hoje then .podeRequererNomeacaoJudicial
  else .aguardaPreenchimento

/-- Source: DL 262/1986 [anexo] art. 253 n.º 4 (vigor 1900-01-01). Sum due to a manager appointed by the court: reasonable expenses and
remuneration, as agreed with the company or, failing agreement, as fixed by the court. -/
def direitosDoNomeado253 (acordoDespesas acordoRemuneracao : Option Cents) (tribunalDespesas tribunalRemuneracao : Cents) : Cents :=
  acordoDespesas.getD tribunalDespesas + acordoRemuneracao.getD tribunalRemuneracao

/-! ## CSC 254 — managers may not compete -/

/-- Source: DL 262/1986 [anexo] art. 254 n.º 2 (vigor 1900-01-01). An activity competes if it is in the object of the company and the company carries it
on or its members have resolved to do so. -/
def concorrente254 (noObjecto exercidaPelaSociedade deliberadaPelosSocios : Bool) : Bool :=
  noObjecto && (exercidaPelaSociedade || deliberadaPelosSocios)

/-- Source: DL 262/1986 [anexo] art. 254 n.ºs 1, 3 (vigor 1900-01-01). How the manager carries on the activity. The holdings count whether direct or
through an intermediary. -/
inductive Exercicio254
  | contaPropria | contaAlheia
  | participacaoIlimitada
  | participacaoLimitada (capital lucros : Rate)

/-- Source: DL 262/1986 [anexo] art. 254 n.ºs 1, 3 (vigor 1900-01-01). Forms covered by the prohibition: own or another's account, a holding with
unlimited liability, or at least 20 % of the capital or of the profits with limited liability. -/
def abrangido254 : Exercicio254 → Bool
  | .participacaoLimitada capital lucros => decide (20000 ≤ capital) || decide (20000 ≤ lucros)
  | _ => true

/-- Facts that matter for the presumption of consent. -/
structure Conhecimento254 where
  exercicioAnteriorANomeacao : Bool
  /-- Capital of the members who know of the activity, and share capital. -/
  capitalDosQueConhecem : Cents
  capitalSocial : Cents
  /-- Day on which the members resolved on a new activity that competes with the one the manager already had. -/
  novaActividadeDeliberada : Option Date
  continuaEmFuncoes : Bool

/-- Source: DL 262/1986 [anexo] art. 254 n.º 4 (vigor 1900-01-01). Presumed consent: members with a majority of the capital know of the activity and
either it is older than the appointment, or the manager is still in office more than 90 days after the members resolved on the new
activity with which it competes. -/
def consentimentoPresumido254 (c : Conhecimento254) (hoje : Date) : Bool :=
  decide (c.capitalSocial < 2 * c.capitalDosQueConhecem) &&
    (c.exercicioAnteriorANomeacao ||
      (c.continuaEmFuncoes && c.novaActividadeDeliberada.any fun d => findo d 90 hoje))

/-- Source: DL 262/1986 [anexo] art. 254 n.ºs 1 a 4 (vigor 1900-01-01). Breach: a competing activity in a covered form without consent, express or
presumed. -/
def viola254 (concorrente : Bool) (e : Exercicio254) (consentimentoDosSocios presumido presuncaoIlidida : Bool) : Bool :=
  concorrente && abrangido254 e && !consentimentoDosSocios && !(presumido && !presuncaoIlidida)

/-- Source: DL 262/1986 [anexo] art. 254 n.º 5 (vigor 1900-01-01). Effects of a breach: just cause for dismissal, and compensation for the losses. -/
def consequencias254 (violou : Bool) (prejuizos : Cents) : Bool × Cents := (violou, if violou then prejuizos else 0)

/-- Source: DL 262/1986 [anexo] art. 254 n.º 6 (vigor 1900-01-01). Last day (day number) to use those rights: 90 days from the moment when all members
know of the activity, and in any case five years from its start. The end is passed from a Sunday or
holiday. -/
def termo254 (conhecimentoDeTodos : Option Date) (inicioDaActividade : Date) : Nat :=
  roll (ccOpen calendario) (match conhecimentoDeTodos with
    | some k => min (fimDias k 90) (fimMeses inicioDaActividade 60)
    | none => fimMeses inicioDaActividade 60)

/-- Source: DL 262/1986 [anexo] art. 254 n.º 6 (vigor 1900-01-01). The rights of the company are time-barred on day `hoje`. -/
def prescrito254 (conhecimentoDeTodos : Option Date) (inicioDaActividade hoje : Date) : Bool :=
  decide (termo254 conhecimentoDeTodos inicioDaActividade < hoje.toDays)

/-- The five years from 9 March 2020 end on Sunday, 9 March 2025, and so do the 90 days from 9
December 2024: the last day is Monday, the 10th. -/
example : [none, some ⟨2024, 12, 9⟩].map (fun k =>
      (prescrito254 k ⟨2020, 3, 9⟩ ⟨2025, 3, 10⟩, prescrito254 k ⟨2020, 3, 9⟩ ⟨2025, 3, 11⟩)) =
    [(false, true), (false, true)] := by
  decide +kernel

/-- FINDING. A manager who competed unknown to the members, and whose five years, passed from a
Sunday or holiday, had ended before the appointment, is in breach from the first day in office,
and the rights of the company are time-barred on that day and on every later one. -/
theorem prescrito_antes_de_nascer (inicio nomeacao hoje : Date) (k : Option Date) (C : Cents) (hC : 0 ≤ C)
    (h : roll (ccOpen calendario) (fimMeses inicio 60) < nomeacao.toDays)
    (hh : nomeacao.toDays ≤ hoje.toDays) :
    viola254 true .contaPropria false (consentimentoPresumido254 ⟨true, 0, C, none, true⟩ hoje) false = true ∧
    prescrito254 k inicio hoje = true := by
  have hC' : ¬ C < 0 := by omegaC
  constructor
  · simp [viola254, abrangido254, consentimentoPresumido254, hC']
  · have ht : termo254 k inicio ≤ roll (ccOpen calendario) (fimMeses inicio 60) := by
      cases k
      · exact Nat.le_refl _
      · exact roll_mono _ (Nat.min_le_right _ _)
    simp only [prescrito254, decide_eq_true_eq]
    omega

/-! ## CSC 257 — dismissal of managers -/

/-- Source: DL 262/1986 [anexo] art. 257 n.º 6 (vigor 1987-07-13). Just cause: serious breach of duties or incapacity for the normal exercise of the
functions, among others ("designadamente"). -/
def justaCausa257 (violacaoGrave incapacidade outraEquiparavel : Bool) : Bool := violacaoGrave || incapacidade || outraEquiparavel

/-- Source: DL 262/1986 [anexo] art. 257 n.ºs 1, 2, 3, 5 (vigor 1987-07-13). The members dismiss the manager by resolution. Simple majority of the votes
cast; the contract may ask for more (`requisitosDoContrato`: they are met, or there are none), except where there is just cause. In a
company with two members just cause can be decided only by the court. A special right to be manager cannot be removed without the
consent of its holder. -/
def destituidoPorDeliberacao257 (socios : Nat) (fundadaEmJustaCausa : Bool) (votosFavor votosContra : Nat)
    (requisitosDoContrato direitoEspecial consentimentoDoTitular : Bool) : Bool :=
  (!direitoEspecial || consentimentoDoTitular) && decide (votosContra < votosFavor) &&
    (if fundadaEmJustaCausa then decide (socios ≠ 2) else requisitosDoContrato)

inductive Requerente257
  /-- Any member; `eOGerenteVisado`: the one whose dismissal is asked. -/
  | socio (eOGerenteVisado : Bool)
  /-- The company, after a resolution of the members, through a special representative if they appoint one. -/
  | sociedade (deliberacao : Bool)

/-- Source: DL 262/1986 [anexo] art. 257 n.ºs 3, 4, 5 (vigor 1987-07-13). Who may ask the court for the dismissal, always with just cause: any member,
against the company; the company itself, if the manager has a special right; if there are only two members, just the other one. -/
def podeRequererDestituicao257 (socios : Nat) (justaCausa direitoEspecial : Bool) : Requerente257 → Bool
  | .socio visado => justaCausa && !(decide (socios = 2) && visado)
  | .sociedade deliberacao => justaCausa && direitoEspecial && deliberacao && decide (socios ≠ 2)

/-- Source: DL 262/1986 [anexo] art. 257 n.º 7 (vigor 1987-07-13). Last day (day number) for which losses count: the end of the term of office or, without
a term, four years after the dismissal. -/
def horizonte257 (destituicao : Date) (fimDoMandato : Option Date) : Nat :=
  match fimDoMandato with
  | some f => f.toDays
  | none => fimMeses destituicao 48

/-- Source: DL 262/1986 [anexo] art. 257 n.º 7 (vigor 1987-07-13). Other reading: never more than four years, also with a longer term. -/
def horizonteMenor257 (destituicao : Date) (fimDoMandato : Option Date) : Nat :=
  min (horizonte257 destituicao fimDoMandato) (fimMeses destituicao 48)

/-- Source: DL 262/1986 [anexo] art. 257 n.º 7 (vigor 1987-07-13). Compensation of the manager dismissed without just cause: the sum in the contract or the
losses suffered up to the horizon (`prejuizosAte`). -/
def indemnizacao257 (justaCausa : Bool) (contratual : Option Cents) (prejuizosAte : Nat → Cents) (destituicao : Date)
    (fimDoMandato : Option Date) : Cents :=
  if justaCausa then 0 else contratual.getD (prejuizosAte (horizonte257 destituicao fimDoMandato))

/-- With two members, the votes that dismiss a manager without cause (and with compensation) cannot dismiss for just cause. -/
theorem dois_socios257 (f c : Nat) (h : c < f) :
    destituidoPorDeliberacao257 2 false f c true false false = true ∧
    destituidoPorDeliberacao257 2 true f c true false false = false := by
  simp [destituidoPorDeliberacao257, h]

/-- The two readings of n.º 7 differ exactly when more than four years of the term were left. -/
theorem leituras257 (d : Date) (f : Option Date) :
    horizonte257 d f ≠ horizonteMenor257 d f ↔ ∃ x, f = some x ∧ fimMeses d 48 < x.toDays := by
  cases f with
  | none => simp [horizonte257, horizonteMenor257]
  | some x => simp only [horizonte257, horizonteMenor257, Option.some.injEq, exists_eq_left']; omegaC

/-! ## CSC 258 — resignation of managers -/

/-- Source: DL 262/1986 [anexo] art. 258 n.º 1 (vigor 1900-01-01). The resignation must be communicated in writing and takes effect eight days after the
company receives it. -/
def renunciaEfectiva258 (porEscrito : Bool) (recepcao hoje : Date) : Bool :=
  porEscrito && decide (recepcao.toDays + 8 ≤ hoje.toDays)

/-- Source: DL 262/1986 [anexo] art. 258 n.º 2 (vigor 1900-01-01). Compensation due to the company: the losses caused by a resignation without just cause,
unless the company was told with suitable notice. -/
def indemnizacao258 (justaCausa antecedenciaConveniente : Bool) (prejuizos : Cents) : Cents :=
  if justaCausa || antecedenciaConveniente then 0 else prejuizos

/-! ## CSC 261 — several managers -/

/-- Source: DL 262/1986 [anexo] art. 261 n.º 1 (vigor 1900-01-01). Majority of the managers. -/
def maioria261 (gerentes k : Nat) : Bool := decide (gerentes < 2 * k)

/-- Source: DL 262/1986 [anexo] art. 261 n.º 1 (vigor 1900-01-01). A resolution of the managers is valid with the votes of the majority, unless the
contract has another rule (`clausula`: whether that rule is met). -/
def deliberacaoValida261 (clausula : Option Bool) (gerentes votosFavor : Nat) : Bool :=
  clausula.getD (maioria261 gerentes votosFavor)

/-- Source: DL 262/1986 [anexo] art. 261 n.º 1 (vigor 1900-01-01). Joint powers: the company is bound by a deal concluded, or ratified, by the majority
of the managers, unless the contract has another rule. -/
def vinculada261 (clausula : Option Bool) (gerentes concluiram ratificaram : Nat) : Bool :=
  clausula.getD (maioria261 gerentes concluiram || maioria261 gerentes ratificaram)

/-- Source: DL 262/1986 [anexo] art. 261 n.º 2 (vigor 1900-01-01). A delegate manager binds the company only in the deals delegated and if the delegation
gives that power expressly. -/
def delegadoVincula261 (negocioDelegado poderExpressoDeVincular : Bool) : Bool := negocioDelegado && poderExpressoDeVincular

/-- Source: DL 262/1986 [anexo] art. 261 n.º 3 (vigor 1900-01-01). A notice of a third party sent to any one manager reaches the company; a clause to the
contrary is void. -/
def notificacaoEficaz261 (dirigidaAUmGerente _clausulaContraria : Bool) : Bool := dirigidaAUmGerente

/-- The majority needs `⌊n/2⌋ + 1` managers: with two, both must act. -/
theorem maioria261_iff (n k : Nat) : maioria261 n k = true ↔ n / 2 + 1 ≤ k := by simp [maioria261]; omegaC

/-! ## CSC 262 — audit -/

/-- The three limits of n.º 2, which a ministerial order may change (n.º 7). -/
structure Limites262 where
  balanco : Cents
  vendasLiquidasEOutrosProveitos : Cents
  /-- in hundredths of a worker -/
  trabalhadores : Nat

/-- Source: DL 262/1986 [anexo] art. 262 n.ºs 2, 7 (vigor 1998-11-11). Limits in the Code: 1 500 000 €, 3 000 000 € and 50 workers on average. -/
def limites262 : Limites262 := ⟨150000000, 300000000, 5000⟩

/-- Figures of one financial year. -/
structure Exercicio262 where
  balanco : Cents
  vendasLiquidasEOutrosProveitos : Cents
  /-- average of the year, in hundredths of a worker -/
  trabalhadoresEmMedia : Nat

def excedidos262 (l : Limites262) (e : Exercicio262) : List Bool :=
  [decide (l.balanco < e.balanco), decide (l.vendasLiquidasEOutrosProveitos < e.vendasLiquidasEOutrosProveitos),
    decide (l.trabalhadores < e.trabalhadoresEmMedia)]

/-- Source: DL 262/1986 [anexo] art. 262 n.º 2 (vigor 1998-11-11). Two of the three limits are exceeded in the year. -/
def ultrapassa262 (l : Limites262) (e : Exercicio262) : Bool := decide (2 ≤ (excedidos262 l e).count true)

/-- Source: DL 262/1986 [anexo] art. 262 n.º 3 (vigor 1998-11-11). Two of the three requirements are not met in the year. -/
def naoVerifica262 (l : Limites262) (e : Exercicio262) : Bool := decide (2 ≤ (excedidos262 l e).count false)

/-- State after a year: is an auditor required, and did the last year exceed the limits. -/
abbrev Estado262 := Bool × Option Bool

/-- Source: DL 262/1986 [anexo] art. 262 n.ºs 2, 3 (vigor 1998-11-11). The state changes only after two consecutive years of the same kind: two above to
start the duty, two not above to end it. -/
def passo262 (s : Estado262) (ultrapassa : Bool) : Estado262 :=
  (if s.2 = some ultrapassa then ultrapassa else s.1, some ultrapassa)

/-- Source: DL 262/1986 [anexo] art. 262 n.ºs 1, 2, 3 (vigor 1998-11-11). Whether the company must appoint an auditor after the years `anos` (oldest first,
from its start). A company with a conselho fiscal, which the contract may create, need not. -/
def deveDesignarRoc262 (l : Limites262) (conselhoFiscal : Bool) (anos : List Exercicio262) : Bool :=
  !conselhoFiscal && ((anos.map (ultrapassa262 l)).foldl passo262 (false, none)).1

/-- Source: DL 262/1986 [anexo] art. 262 n.º 4 (vigor 1998-11-11). Who appoints: the members by resolution; if they do not, CSC 416 to 418 apply. -/
inductive Designacao262 | deliberacaoDosSocios | regimeDos416a418
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 262 n.º 4 (vigor 1998-11-11). Route for the appointment. -/
def designacao262 (sociosDesignaram : Bool) : Designacao262 :=
  if sociosDesignaram then .deliberacaoDosSocios else .regimeDos416a418

/-- The tests of n.ºs 2 and 3 are exact opposites: no year satisfies both or neither. -/
theorem testes262_opostos (l : Limites262) (e : Exercicio262) : naoVerifica262 l e = !ultrapassa262 l e := by
  have h : ∀ a b c : Bool, decide (2 ≤ [a, b, c].count false) = !decide (2 ≤ [a, b, c].count true) := by decide
  exact h _ _ _

/-- A company that is above the limits every second year keeps its state for ever: it never becomes subject to audit if it was not, and
is never released if it was. -/
theorem alternancia262 (s : Bool) (n : Nat) :
    ((List.replicate n [true, false]).flatten.foldl passo262 (s, some false)).1 = s := by
  have : (List.replicate n [true, false]).flatten.foldl passo262 (s, some false) = (s, some false) := by
    induction n with
    | zero => rfl
    | succ n ih => simp [List.replicate_succ, passo262] at ih ⊢; exact ih
  rw [this]

/-! ## CSC 262-A — duty of prevention -/

/-- Source: DL 262/1986 [anexo] art. 262-A n.º 1 (vigor 1997-01-05). Who must report at once, by registered letter, facts that he considers to reveal serious
difficulties in pursuing the object of the company. -/
def deveComunicar262A (rocOuMembroDoConselhoFiscal factosReveladoresDeGravesDificuldades : Bool) : Bool :=
  rocOuMembroDoConselhoFiscal && factosReveladoresDeGravesDificuldades

/-- Answer of the managers. -/
structure Resposta262A where
  data : Date
  cartaRegistada : Bool
  satisfatoria : Bool

/-- Source: DL 262/1986 [anexo] art. 262-A n.ºs 2, 3 (vigor 1997-01-05). The managers must answer by registered letter within 30 days of receiving the
letter. Without such an answer, or if it is not satisfactory, the auditor must ask for a general meeting to be called. -/
def deveRequererAssembleia262A (recepcao : Date) (r : Option Resposta262A) (hoje : Date) : Bool :=
  match r.filter (fun r => r.cartaRegistada && feitoEmPrazo recepcao 30 hoje r.data) with
  | some r => !r.satisfatoria
  | none => actoFindo recepcao 30 hoje

/-! ## CSC 268 — contributions in a capital increase -/

/-- Source: DL 262/1986 [anexo] art. 268 n.º 1 (vigor 2006-06-30). A member who approved an increase to be paid by the members owes a contribution in
proportion to his initial right of preference, if he has one: `entrada / aumento = quota / capital`. -/
def entradaDevida268 (aprovou temPreferencia : Bool) (quota capital aumento entrada : Cents) : Prop :=
  aprovou = true → temPreferencia = true → entrada * capital = aumento * quota

/-- Source: DL 262/1986 [anexo] art. 268 n.ºs 2, 3 (vigor 2006-06-30). The declaration of CSC 88
n.º 2 may be made on `dia` only if all the new members have declared by then that they accept to
join on the terms of the contract and of the resolution (one entry each). -/
def declaracaoPermitida268 (aceitacoes : List (Option Date)) (dia : Date) : Bool :=
  aceitacoes.all fun a => a.any fun d => decide (d.toDays ≤ dia.toDays)

/-- Notice by a person who has made his contribution, asking the company to make the declaration. -/
structure Notificacao268 where
  entradaEfectuada : Bool
  cartaRegistada : Bool
  data : Date
  prazoEmDias : Nat

/-- Source: DL 262/1986 [anexo] art. 268 n.º 4 (vigor 2006-06-30). The period set in the notice, at
least 30 days, has ended and the company made in it no declaration that it was allowed to make: the
person may claim back the contribution and the compensation due. -/
def podeExigirRestituicao268 (n : Notificacao268) (aceitacoes : List (Option Date))
    (declaracao : Option Date) (hoje : Date) : Bool :=
  n.entradaEfectuada && n.cartaRegistada && decide (30 ≤ n.prazoEmDias) &&
    actoFindo n.data n.prazoEmDias hoje &&
    !(declaracao.any fun d => declaracaoPermitida268 aceitacoes d && emPrazo n.data n.prazoEmDias d)

/-- Date set by the company for a new member to make the declaration of n.º 2. -/
structure Marcacao268 where
  cartaRegistada : Bool
  envio : Date
  dataMarcada : Date
  aceitacao : Option Date

/-- Source: DL 262/1986 [anexo] art. 268 n.º 5 (vigor 2006-06-30). The new member did not accept on the date set by registered letter with at least 20 days'
notice. -/
def faltouAceitacao268 (m : Marcacao268) (hoje : Date) : Bool :=
  m.cartaRegistada && decide (m.envio.toDays + 20 ≤ m.dataMarcada.toDays) &&
    decide ((passaFim m.dataMarcada).toDays < hoje.toDays) &&
    !(m.aceitacao.any fun d => decide (d.toDays ≤ (passaFim m.dataMarcada).toDays))

/-- Source: DL 262/1986 [anexo] art. 268 n.º 5 (vigor 2006-06-30). The resolution to increase the capital lapses in either case. -/
def caduca268 (notificacoes : List Notificacao268) (marcacoes : List Marcacao268)
    (aceitacoes : List (Option Date))
    (declaracao : Option Date) (hoje : Date) : Bool :=
  notificacoes.any (podeExigirRestituicao268 · aceitacoes declaracao hoje) ||
    marcacoes.any (faltouAceitacao268 · hoje)

/-- One new member who does not accept blocks the declaration, so the notice of another who has paid
makes the whole increase lapse, even if the company declares. -/
theorem um_novo_socio_bloqueia (n : Notificacao268) (aceitacoes : List (Option Date))
    (decl : Option Date) (hoje : Date) (h1 : n.entradaEfectuada = true)
    (h2 : n.cartaRegistada = true) (h3 : 30 ≤ n.prazoEmDias)
    (h4 : fimParaActo n.data n.prazoEmDias < hoje.toDays) (h : none ∈ aceitacoes) :
    caduca268 [n] [] aceitacoes decl hoje = true := by
  have h5 : ∀ dia, declaracaoPermitida268 aceitacoes dia = false := by
    intro dia
    unfold declaracaoPermitida268
    rw [List.all_eq_false]
    exact ⟨none, h, by simp⟩
  simp [caduca268, podeExigirRestituicao268, actoFindo, h1, h2, h3, h4, h5]

/-! ## CSC 270 and 270-C — dissolution; single-member companies -/

/-- What the contract adds to the legal majority: a fraction `num/den` of the votes of the capital, and other requirements (met or not). -/
structure Exigencia270 where
  num : Nat
  den : Nat
  outrosRequisitosCumpridos : Bool

/-- Source: DL 262/1986 [anexo] art. 270 n.º 1 (vigor 1900-01-01). Dissolution needs three quarters of the votes of the whole share capital (not of those
cast), or the higher majority or other requirements of the contract. -/
def dissolucao270 (votosDoCapital votosFavor : Nat) (contrato : Option Exigencia270) : Bool :=
  decide (3 * votosDoCapital ≤ 4 * votosFavor) &&
    contrato.all fun e => decide (e.num * votosDoCapital ≤ e.den * votosFavor) && e.outrosRequisitosCumpridos

/-- Source: DL 262/1986 [anexo] art. 270 n.º 2 (vigor 1900-01-01). A clause that makes the mere will of one or more members, outside that resolution, a cause of
dissolution is not valid. -/
def causaContratualValida270 (simplesVontadeDeSocios : Bool) : Bool := !simplesVontadeDeSocios

/-- A clause with a simple majority does not lower the legal one. -/
theorem maioria_contratual_inferior (T f : Nat) : dissolucao270 T f (some ⟨1, 2, true⟩) = dissolucao270 T f none := by
  by_cases h : 3 * T ≤ 4 * f
  · have : T ≤ 2 * f := by omegaC
    simp [dissolucao270, h, this]
  · simp [dissolucao270, h]

/-- The sole member of a sociedade por quotas. -/
inductive SocioUnico270C
  /-- `unipessoais`: number of sociedades unipessoais por quotas of which this natural person is the member. -/
  | pessoaSingular (unipessoais : Nat)
  | sociedadeUnipessoalPorQuotas
  | outraPessoaColectiva

/-- Source: DL 262/1986 [anexo] art. 270-C n.ºs 1, 2 (vigor 2006-06-30). Breach: a natural person with more than one such company, or a sociedade unipessoal por
quotas as sole member of a sociedade por quotas. -/
def viola270C : SocioUnico270C → Bool
  | .pessoaSingular n => decide (1 < n)
  | .sociedadeUnipessoalPorQuotas => true
  | .outraPessoaColectiva => false

/-- Source: DL 262/1986 [anexo] art. 270-C n.º 4 (vigor 2006-06-30). Working days to regularize,
counted from the notification: 30, or up to 90 in all if the persons concerned ask for an extension
(`prorrogadoPara`: total granted). -/
def diasParaRegularizar270C (prorrogadoPara : Option Nat) : Nat :=
  match prorrogadoPara with
  | some n => max 30 (min n 90)
  | none => 30

/-- Source: DL 262/1986 [anexo] art. 270-C n.ºs 3, 4 (vigor 2006-06-30). An administrative
dissolution asked for by any interested person may go ahead on day `hoje`: there is a breach, the
period that starts with the `notificacao` is over and the situation was not regularized in it. -/
def dissolucaoPodeProsseguir270C (s : SocioUnico270C) (requeridaPorInteressado : Bool)
    (notificacao : Date)
    (prorrogadoPara : Option Nat) (regularizacao : Option Date) (hoje : Date) : Bool :=
  let fim := cpaEnd calendario false notificacao.toDays (diasParaRegularizar270C prorrogadoPara)
  viola270C s && requeridaPorInteressado && decide (fim < hoje.toDays) && !(regularizacao.any fun d => decide (d.toDays ≤ fim))

/-- Period notified on 1 September 2026: the 30 working days end on 14 October. -/
example :
    dissolucaoPodeProsseguir270C (.pessoaSingular 2) true ⟨2026, 9, 1⟩ none none ⟨2026, 10, 14⟩
      = false ∧
    dissolucaoPodeProsseguir270C (.pessoaSingular 2) true ⟨2026, 9, 1⟩ none none ⟨2026, 10, 15⟩
      = true := by
  decide +kernel

/-! ## CSC 273 — number of shareholders -/

/-- Source: DL 262/1986 [anexo] art. 273 n.ºs 1, 2 (vigor 1900-01-01). Minimum number of founders of a sociedade anónima: five, or the number allowed by another law
(`dispensa`, e.g. one company under CSC 488), or two if the State, directly or through public or equivalent entities, will hold the
majority of the capital. -/
def minimoDeSocios273 (dispensa : Option Nat) (capital capitalDoEstado : Cents) : Nat :=
  dispensa.getD (if capital < 2 * capitalDoEstado then 2 else 5)

/-- Source: DL 262/1986 [anexo] art. 273 n.ºs 1, 2 (vigor 1900-01-01). The number of founders is enough. -/
def constituicaoPermitida273 (dispensa : Option Nat) (capital capitalDoEstado : Cents) (socios : Nat) : Bool :=
  decide (minimoDeSocios273 dispensa capital capitalDoEstado ≤ socios)

/-! ## CSC 279 — constitution with public subscription -/

/-- Source: DL 262/1986 [anexo] art. 279 n.ºs 1, 2 (vigor 2010-05-24). There is at least one founder, and the founders subscribe and fully pay shares whose nominal
(or issue) values add up to at least `minimo`. -/
def subscricaoDosPromotores279 (minimo : Cents) (promotores : Nat) (subscrito realizado : Cents) : Bool :=
  decide (1 ≤ promotores) && decide (minimo ≤ subscrito) && decide (realizado = subscrito)

/-- Source: DL 262/1986 [anexo] art. 279 n.º 2 (vigor 2010-05-24). "Capital mínimo" that is meant: 50 000 €, now in CSC 276 n.º 5. -/
def capitalMinimo279 : Cents := Societario.CSC.saMinCapitalE

/-- Source: DL 262/1986 [anexo] art. 279 n.º 2 (vigor 2010-05-24). Amount in the provision that the text cites, CSC 276 n.º 3: the minimum value of one share. -/
def valorDaRemissao279 : Cents := Societario.CSC.saMinNominal

/-- Source: DL 262/1986 [anexo] art. 279 n.º 2 (vigor 2010-05-24). The founders' shares may be transferred only after two years from the definitive registration. -/
def accoesAlienaveis279 (registoDefinitivo : Option Date) (hoje : Date) : Bool :=
  registoDefinitivo.any fun r => decide (fimMeses r 24 < hoje.toDays)

/-- Source: DL 262/1986 [anexo] art. 279 n.º 2 (vigor 2010-05-24). A contract on the transfer or charge of those shares made in that time is void. -/
def negocioNulo279 (registoDefinitivo negocio : Date) : Bool :=
  decide (registoDefinitivo.toDays ≤ negocio.toDays) && !accoesAlienaveis279 (some registoDefinitivo) negocio

/-- Source: DL 262/1986 [anexo] art. 279 n.ºs 3, 4, 5 (vigor 2010-05-24). The draft by the founders. -/
structure Projecto279 where
  contratoCompleto : Bool
  registoProvisorioRequerido : Bool
  numeroDeAccoesParaSubscricaoParticularEPublica : Bool
  objectoPerfeitamenteEspecificado : Bool

/-- Source: DL 262/1986 [anexo] art. 279 n.ºs 3, 4, 5 (vigor 2010-05-24). The draft meets the requirements. -/
def projectoRegular279 (p : Projecto279) : Bool :=
  p.contratoCompleto && p.registoProvisorioRequerido && p.numeroDeAccoesParaSubscricaoParticularEPublica &&
    p.objectoPerfeitamenteEspecificado

/-- Source: DL 262/1986 [anexo] art. 279 n.º 6 (vigor 2010-05-24). Public offer: what it must contain, a) to h), in order. -/
structure Oferta279 where
  assinadaPorTodosOsPromotores : Bool
  projectoRegistado : Bool
  vantagensDosPromotores : Bool
  prazoLugarEFormalidadesDaSubscricao : Bool
  prazoDaAssembleiaConstitutiva : Bool
  relatorioTecnicoEconomicoEFinanceiro : Bool
  regrasDeRateio : Bool
  dependenciaDaSubscricaoTotalOuCondicoes : Bool
  entradaInicialEPrazoEModoDeRestituicao : Bool

/-- Source: DL 262/1986 [anexo] art. 279 n.º 6 (vigor 2010-05-24). The offer is complete and was drawn up after the provisional registration. -/
def ofertaRegular279 (registoProvisorioEfectuado : Bool) (o : Oferta279) : Bool :=
  registoProvisorioEfectuado && o.assinadaPorTodosOsPromotores && o.projectoRegistado && o.vantagensDosPromotores &&
    o.prazoLugarEFormalidadesDaSubscricao && o.prazoDaAssembleiaConstitutiva && o.relatorioTecnicoEconomicoEFinanceiro &&
    o.regrasDeRateio && o.dependenciaDaSubscricaoTotalOuCondicoes && o.entradaInicialEPrazoEModoDeRestituicao

/-- Source: DL 262/1986 [anexo] art. 279 n.º 7 (vigor 2010-05-24). Cash contributions are deposited by the subscribers themselves in the account of CSC 277 n.º 3. -/
def depositoRegular279 (directamentePeloSubscritor naContaDo277 : Bool) : Bool := directamentePeloSubscritor && naContaDo277

/-- Source: DL 262/1986 [anexo] art. 279 n.º 8 (vigor 2010-05-24). Advantages of the founders: none but a share of at most 10 % of the net profits, for at most a third of
the duration of the company (if it has one, in months) and never more than five years. -/
def vantagemLicita279 (outraVantagem : Bool) (percentagemDosLucros : Rate) (meses : Nat) (duracaoDaSociedade : Option Nat) : Bool :=
  !outraVantagem && decide (percentagemDosLucros ≤ 10000) && decide (meses ≤ 60) &&
    duracaoDaSociedade.all fun d => decide (3 * meses ≤ d)

/-- Source: DL 262/1986 [anexo] art. 279 n.º 8 (vigor 2010-05-24). It can be paid only once the annual accounts are approved. -/
def vantagemPagavel279 (licita contasAnuaisAprovadas : Bool) : Bool := licita && contasAnuaisAprovadas

/-- FINDING. With the amount of the provision cited, a single founder with any positive subscription complies; with the amount meant, nothing below
50 000 € does. -/
theorem remissao279 (s : Cents) (h : 1 ≤ s) (h2 : s < 5000000) :
    subscricaoDosPromotores279 valorDaRemissao279 1 s s = true ∧ subscricaoDosPromotores279 capitalMinimo279 1 s s = false := by
  have h3 : ¬ (5000000 : Int) ≤ s := by omegaC
  simp [subscricaoDosPromotores279, valorDaRemissao279, capitalMinimo279, Societario.CSC.saMinNominal,
    Societario.CSC.saMinCapitalE, h, h3]

/-- The limit of a third of the duration adds something only for companies set up for less than 15 years. -/
theorem terco_da_duracao (d : Nat) :
    (∃ m, vantagemLicita279 false 10000 m none = true ∧ vantagemLicita279 false 10000 m (some d) = false) ↔ d < 180 := by
  simp only [vantagemLicita279]
  constructor
  · rintro ⟨m, h1, h2⟩
    simp at h1 h2
    have := h2 h1; omegaC
  · intro h
    exact ⟨60, by simp, by simp; omegaC⟩

/-! ## CSC 280 — incomplete subscription -/

inductive Desfecho280
  | subscricaoCompleta
  /-- The constitutive meeting may resolve to set up the company. -/
  | assembleiaPodeDeliberar
  /-- The founders must have the provisional registration cancelled and publish a notice to the subscribers. -/
  | cancelarEAnunciar
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 280 n.ºs 1, 3 (vigor 1986-11-29). Result of the public subscription. The company can still be set up if the programme of the offer
allows it and at least three quarters of the shares offered to the public were subscribed. -/
def desfecho280 (oferecidasAoPublico subscritas : Nat) (programaPermite : Bool) : Desfecho280 :=
  if oferecidasAoPublico ≤ subscritas then .subscricaoCompleta
  else if programaPermite && decide (3 * oferecidasAoPublico ≤ 4 * subscritas) then .assembleiaPodeDeliberar
  else .cancelarEAnunciar

/-- Source: DL 262/1986 [anexo] art. 280 n.º 1 (vigor 1986-11-29). A second notice is due one month after the first if not all contributions were withdrawn. -/
def segundoAnuncio280 (primeiroAnuncio : Date) (todasLevantadas : Bool) (hoje : Date) : Bool :=
  !todasLevantadas && decide (fimMeses primeiroAnuncio 1 < hoje.toDays)

/-- Source: DL 262/1986 [anexo] art. 280 n.º 2 (vigor 1986-11-29). The bank gives the money back only against the document of subscription and deposit, and after the
provisional registration was cancelled or lapsed. -/
def bancoRestitui280 (apresentaDocumento registoCancelado registoCaducado : Bool) : Bool :=
  apresentaDocumento && (registoCancelado || registoCaducado)

/-- Source: DL 262/1986 [anexo] art. 280 n.º 4 (vigor 1986-11-29). Expenses borne by the founders if the company is not set up. -/
def despesasDosPromotores280 (constituida : Bool) (despesas : Cents) : Option Cents :=
  if constituida then none else some despesas

/-! ## CSC 281 — constitutive meeting -/

/-- One sitting. Each founder and each subscriber has one vote, whatever the shares subscribed (n.º 4); `favor` and `contra` include the
votes of the founders. -/
structure Assembleia281 where
  segundaData : Bool
  /-- All the subscribers, and those present or represented, founders not included. -/
  subscritores : Nat
  subscritoresPresentes : Nat
  favor : Nat
  contra : Nat

/-- Source: DL 262/1986 [anexo] art. 281 n.ºs 5, 6 (vigor 2006-06-30). Half of the subscribers, founders not included, are present or represented. -/
def metadePresente281 (a : Assembleia281) : Bool := decide (a.subscritores ≤ 2 * a.subscritoresPresentes)

/-- Source: DL 262/1986 [anexo] art. 281 n.ºs 4, 5, 6 (vigor 2006-06-30). Resolution approved. On the first date the meeting needs half of the subscribers and decides by a
majority of votes; on the second, without that half, by two thirds of the votes. -/
def aprovada281 (a : Assembleia281) : Bool :=
  if metadePresente281 a then decide (a.contra < a.favor)
  else a.segundaData && decide (0 < a.favor) && decide (2 * (a.favor + a.contra) ≤ 3 * a.favor)

/-- Source: DL 262/1986 [anexo] art. 281 n.ºs 1, 2, 3 (vigor 2006-06-30). The founders call the meeting of all subscribers once the subscription is over and the company can
be set up, in the form of the general meetings of sociedades anónimas; one of them chairs; the documents are open to the subscribers from
the publication of the call, which says so and where. -/
def convocacaoRegular281 (subscricaoTerminada podeConstituirSe todosOsSubscritores formaDasAnonimas presidePromotor
    documentosPatentes convocatoriaIndicaLocal : Bool) : Bool :=
  subscricaoTerminada && podeConstituirSe && todosOsSubscritores && formaDasAnonimas && presidePromotor && documentosPatentes &&
    convocatoriaIndicaLocal

/-- Source: DL 262/1986 [anexo] art. 281 n.ºs 7, 8 (vigor 2006-06-30). Matters for the meeting: the constitution in the exact terms of the registered draft, the appointments
to the bodies, and changes to the draft. -/
inductive Materia281 | constituicaoNosTermosDoProjecto | designacaoDosOrgaos | alteracaoDoProjecto
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 281 n.ºs 5 a 8 (vigor 2006-06-30). Approval by matter: changes to the draft need the votes of all the founders and all the
subscribers, present or not. -/
def aprovadaMateria281 (m : Materia281) (a : Assembleia281) (promotores : Nat) : Bool :=
  match m with
  | .alteracaoDoProjecto => decide (a.favor = promotores + a.subscritores)
  | _ => aprovada281 a

/-- Source: DL 262/1986 [anexo] art. 281 n.º 9 (vigor 2006-06-30). With private subscription in kind, the resolution to set up the company has effect only when those
contributions are made. -/
def constituicaoEficaz281 (aprovada haEntradasEmEspecie entradasEfectivadas : Bool) : Bool :=
  aprovada && (!haEntradasEmEspecie || entradasEfectivadas)

/-- Source: DL 262/1986 [anexo] art. 281 n.º 10 (vigor 2006-06-30). In the case of CSC 280 n.º 3 the resolution fixes the number of shares and the capital in line with the
subscriptions made (`valorPorAccao`: part of the capital of each share). -/
def fixacao281 (accoesSubscritas : Nat) (valorPorAccao : Cents) : Nat × Cents :=
  (accoesSubscritas, accoesSubscritas * valorPorAccao)

/-- Source: DL 262/1986 [anexo] art. 281 n.º 11 (vigor 2006-06-30). The minutes are signed by the founders and by all the subscribers who approved the constitution. -/
def actaRegular281 (assinaturasDosPromotores assinaturasDosQueAprovaram : List Bool) : Bool :=
  assinaturasDosPromotores.all id && assinaturasDosQueAprovaram.all id

/-- On the second date, with no subscriber present, the founders alone set up the company if they agree. -/
theorem so_promotores (subs p : Nat) (h : 0 < p) (hs : 0 < subs) : aprovada281 ⟨true, subs, 0, p, 0⟩ = true := by
  have : ¬ subs = 0 := by omegaC
  simp [aprovada281, metadePresente281, this, h]; omegaC

/-- On the second date a subscriber who comes to vote against can make the proposal pass: with 3 founders and 20 subscribers, 7 against 5
fails with 9 subscribers present, and 7 against 6 passes with 10. -/
theorem voto_contra_ajuda : aprovada281 ⟨true, 20, 9, 7, 5⟩ = false ∧ aprovada281 ⟨true, 20, 10, 7, 6⟩ = true := by decide

/-- It can happen only when the new votes against bring the attendance up to half of the subscribers. -/
theorem voto_contra_so_na_fronteira (subs pres f c k : Nat) (h1 : aprovada281 ⟨true, subs, pres, f, c⟩ = false)
    (h2 : aprovada281 ⟨true, subs, pres + k, f, c + k⟩ = true) : 2 * pres < subs ∧ subs ≤ 2 * (pres + k) := by
  simp only [aprovada281, metadePresente281, decide_eq_true_eq, Bool.true_and] at h1 h2
  split at h1 <;> split at h2 <;> simp at h1 h2 <;> omegaC

/-! ## CSC 285 — payment of the contributions -/

/-- Source: DL 262/1986 [anexo] art. 285 n.º 1 (vigor 2006-06-30). The contract may defer cash contributions for at most five years. -/
def diferimentoLicito285 (contrato realizacao : Date) : Bool := decide (realizacao.toDays ≤ fimMeses contrato 60)

/-- Demand for payment, by notice or otherwise, with the period it sets. -/
structure Interpelacao285 where
  data : Date
  prazoEmDias : Nat

/-- Source: DL 262/1986 [anexo] art. 285 n.ºs 2, 3 (vigor 2006-06-30). The shareholder is in
default on day `hoje` only after a demand that sets between 30 and 60 days, when that period is
over and he has not paid; the dates in the contract are not enough. -/
def emMora285 (i : Option Interpelacao285) (pagamento : Option Date) (hoje : Date) : Bool :=
  !(pagamento.any fun p => decide (p.toDays ≤ hoje.toDays)) &&
    i.any fun i => decide (30 ≤ i.prazoEmDias) && decide (i.prazoEmDias ≤ 60) &&
      actoFindo i.data i.prazoEmDias hoje

/-- Registered letter to a shareholder in default. -/
structure Aviso285 where
  data : Date
  cartaRegistada : Bool
  adverteDaPerda : Bool
  novoPrazoEmDias : Nat
  repeticao : Option Date

/-- Source: DL 262/1986 [anexo] art. 285 n.º 4 (vigor 2006-06-30). The letter is repeated in the second month after it. -/
def repetidoNoSegundoMes285 (aviso : Date) (r : Date) : Bool :=
  decide (fimMeses aviso 1 < r.toDays) && decide (r.toDays ≤ fimMeses aviso 2)

/-- Source: DL 262/1986 [anexo] art. 285 n.º 4 (vigor 2006-06-30). Other reading of "segundo dos referidos meses": days 31 to 60 of the 90. -/
def repetidoNosDias31a60_285 (aviso : Date) (r : Date) : Bool :=
  decide (aviso.toDays + 30 < r.toDays) && decide (r.toDays ≤ aviso.toDays + 60)

/-- Source: DL 262/1986 [anexo] art. 285 n.º 4 (vigor 2006-06-30). On day `hoje` the shares in default and the payments made on them are lost to the company: the shareholder was in
default, was warned by registered letter, repeated in the second month, with at least 90 days to pay the debt and interest, and did not pay in
that time. -/
def perdaDasAccoes285 (i : Option Interpelacao285) (a : Aviso285) (pagamento : Option Date) (hoje : Date) : Bool :=
  emMora285 i pagamento a.data && a.cartaRegistada && a.adverteDaPerda &&
    decide (90 ≤ a.novoPrazoEmDias) &&
    a.repeticao.any (repetidoNoSegundoMes285 a.data) &&
    actoFindo a.data a.novoPrazoEmDias hoje &&
    !(pagamento.any (emPrazo a.data a.novoPrazoEmDias))

/-- Source: DL 262/1986 [anexo] art. 285 n.º 5 (vigor 2006-06-30). Publicity of the loss: registered letter to the persons concerned, and a notice with the numbers of the shares and
the date of the loss, without naming the holders. -/
def perdaPublicitada285 (cartaAosInteressados anuncioComNumerosEData anuncioRefereTitulares : Bool) : Bool :=
  cartaAosInteressados && anuncioComNumerosEData && !anuncioRefereTitulares

/-- However long the default, shares are never lost before day 122 after a demand: 30 days, a letter on the next day, 90 more days. -/
theorem perda_minimo_122_dias (i : Interpelacao285) (a : Aviso285) (p : Option Date) (hoje : Date)
    (h : perdaDasAccoes285 (some i) a p hoje = true) : i.data.toDays + 122 ≤ hoje.toDays := by
  simp only [perdaDasAccoes285, emMora285, actoFindo, Option.any_some, Bool.and_eq_true,
    decide_eq_true_eq] at h
  have h1 := fimParaActo_ge i.data i.prazoEmDias (by omega)
  have h2 := fimParaActo_ge a.data a.novoPrazoEmDias (by omega)
  omega

/-- The readings of the second month differ: after a letter of 31 January 2026, a repetition on 1 March is in the second month but is only day
29, and one on 1 April is day 60 but already in the third month. -/
theorem leituras285 :
    (repetidoNoSegundoMes285 ⟨2026, 1, 31⟩ ⟨2026, 3, 1⟩ = true ∧ repetidoNosDias31a60_285 ⟨2026, 1, 31⟩ ⟨2026, 3, 1⟩ = false) ∧
    (repetidoNoSegundoMes285 ⟨2026, 1, 31⟩ ⟨2026, 4, 1⟩ = false ∧ repetidoNosDias31a60_285 ⟨2026, 1, 31⟩ ⟨2026, 4, 1⟩ = true) := by
  decide +kernel

end Law.Acts.DL_262_1986.P005
