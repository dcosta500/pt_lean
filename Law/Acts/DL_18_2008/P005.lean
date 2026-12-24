import Law.Common
import Law.Fiscal.CPPT
import Law.Prazos.Counting

/-!
# Código dos Contratos Públicos (DL 18/2008, anexo): arts. 283-A to 378, execution of contracts and public works

## Articles formalized
283-A, 290-A, 292, 295, 296, 299-A, 304, 315, 318-A, 319-A, 321-A, 327, 332, 333, 334, 345, 353, 354, 359, 361, 366,
372, 373, 378. Nothing is triaged.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). In the «fase de execução dos contratos públicos que revistam
  a natureza de contrato administrativo», art. 471 n.º 1 counts a period of `n` days from an event
  of day `e` up to day `e + n` (a), b)) and moves an end on a closed day to the next working day
  (d)): `fimPrazo471 C e n`, with `C : Cal` any calendar of holidays and closed days of the service.
  Months and years go from a `Date` to the corresponding day (`Law.Fiscal.CPPT.addMonths`, same rule
  as c)). Art. 471 has no rule like Código Civil art. 279 d), so 15 days are 15 days and not two
  weeks.
* Art. 471 n.º 1 d) is applied to every end of a period in which an act must be done. It is not
  applied to: minimum notices, counted back from another act (arts. 327 n.º 3, 366 n.º 5 and 372
  n.º 3 a)); lengths (arts. 290-A n.º 3, 299-A, 332 n.º 1 c), 366 n.ºs 1 and 3 b)); the keeping of
  the publicity for six months (art. 315 n.º 1), which is a state and not an act; and the day agreed
  for the handover (art. 359 n.º 1), which is an input.
* Art. 283-A is the exception. The ten days of its n.º 1 b) (those of arts. 95 n.º 3 and 104 n.º 1
  a)) and of n.º 2 c) come before the contract is made, so they fall under art. 470 n.º 1: «Os
  prazos referidos no presente Código relativos aos procedimentos de formação de contratos contam-se
  nos termos do disposto no artigo 87.º do Código do Procedimento Administrativo». They are working
  days (`addC C.biz`, with `C : Cal` any calendar of holidays). Their end is not transferred,
  because no act is done before a service on that day.
* Money is in cents (`Nat`). Percentages are compared exactly; where an article gives a share of an amount, the
  definition returns the exact numerator and the docstring gives the divisor, because the Code has no rounding rule.
* Judgments ("motivo atendível", "boa fé", "gravemente prejudicial", "adequado") are `Bool` inputs.
* Silence (arts. 319-A, 345, 361, 373) goes through one function, `comSilencio`: an answer after the
  period has no effect, because acceptance has already happened, and one given before there was
  anything to answer is not an answer. In arts. 319-A, 361 and 373 the period and the possible
  answers start on the same day. In art. 345 n.º 5 the answer may come from the day of the claim,
  also when the period is counted from the later statement of reasons (`inicioReclamacao345`).
* Art. 283-A n.º 1 b): when the contract is not in writing (art. 95 n.º 3) the act compared with the standstill is the
  start of execution, which is what art. 95 n.º 3 forbids. n.º 2 c): "não antes de 10 dias após"
  lets the contract be made on the tenth day, while a standstill that must have "decorrido" lets it
  be made only after that day.
* Art. 295 n.º 5: "primeiro ano" etc. are the years of the period for correcting defects, counted from its start (the
  article does not name the trigger). n.º 2: "progressivamente" is read as proportional to what was delivered.
* Art. 332 n.º 2: "nesse último caso" is read as the case where termination gravely harms the public interest.
* Art. 354 n.º 2: the text gives two triggers (event, knowledge) joined by "ou"; `leituras354` gives
  the exact cases where they differ. In both a claim made before the event does not count.
* Art. 378 n.º 4: the 60 days to claim are «contados da data da consignação», which fixes the last
  day. A claim made before the handover also counts (`quotaPorDetecao`): the text does not exclude
  it, and who points out the errors earlier is not worse off, as in n.º 5. Other reading: «só
  detetáveis nesse momento» asks for a claim made after the handover, and who made only an earlier
  one bears half.
* Art. 361 n.º 4: "para além do que seja estritamente necessário" qualifies only the partial deadlines; price and total
  period cannot change at all.
* Art. 373 n.º 3: in design-and-build contracts the contractor always makes a proposal, whatever the kind of works.
* Art. 366 n.º 3 b), n.º 4: the "event" that the communication must follow is the lapse of one month
  after the due date, so the communication comes after that month; "até ao termo do prazo ali
  referido" (n.º 5) is the end of the 15 days counted from the communication, and for the owner's
  payment it is transferred.
* Art. 345 n.ºs 3 to 5: a claim made in the record itself is always in time, because the statement
  of reasons is a faculty («podendo o empreiteiro»). One delivered after its 15 days does not count,
  and the owner's 15 days run from the signature (`exposicao_tardia_nao_conta`).
* Art. 295 n.ºs 4 and 5: n.º 9 calls them «o prazo previsto nos números anteriores para a liberação
  da caução», so the ends of the years of n.º 5 are transferred too. The defects period itself is
  not. Art. 318-A n.º 7: the six months are transferred, since the release is an act of the public
  party («mediante comunicação»). Art. 321-A n.º 2: so is the period that the contractor proposes,
  which is for a payment; its limit of 30 days is a length.
* Art. 373 n.º 2: the period of 15 days runs only from a request accompanied by the design elements ("o qual deve ser
  acompanhado"); the article states no consequence otherwise, so this is a reading (`prazoProposta373`).
* Art. 378 n.º 2, final part: errors induced by the owner's elements leave n.º 2 but may still fall under n.ºs 3 to 5.

## Findings
* `conflito_299_299A` (depends on the reading): art. 299 n.º 4 says the contractual payment period
  may not exceed 60 days "em qualquer caso"; art. 299-A n.º 1 voids periods over 60 days only "sem
  motivo atendível e justificado". If both govern the same period, a justified one over 60 days for
  a debt of the public party is forbidden by the first and spared by the second; art. 299-A n.º 2,
  which refers to art. 299, points that way. There is no conflict if art. 299-A limits the time
  until the obligation falls due and art. 299 n.ºs 3 and 4 the payment after the invoice, which is
  issued only "após o vencimento"; nor if the two add up (299 forbids, 299-A only says when the
  clause is void) or art. 299 n.º 4 is the special rule for the public party.
* `caucao_sobrevive_garantia` (depends on the reading): with a defects period over three and under
  five years, art. 295 n.º 5 still releases the last instalments at the end of the fourth and fifth
  years, after the defects period has ended; with exactly three years everything is released within
  30 days of the end. That is the letter, with the years of n.º 5 fixed and counted from the start
  of that period. Two readings leave no defect: the calendar of n.º 5 presupposes periods of five
  years; or the security guarantees «o exato e pontual cumprimento das obrigações contratuais» in
  general (n.º 5), not only the correction of defects, and then no security is left without an
  object.
* `fundamento_e_inalcancavel`, `atingir_nao_basta` (depends on the reading): art. 333 n.º 1 e)
  allows termination if the accumulated penalties "exceder" the limit of art. 329 n.º 2, but that
  rule says they "não pode[m] exceder" it, and art. 329 n.º 3 treats termination as available once
  the limit is "atingido". If the "valor acumulado das sanções" is that of the penalties validly
  applied, the ground cannot be met before the limit is raised. If it is that of the penalties
  incurred under the contract, before the cap, the ground can be met, and what is left is the
  difference of words at exactly 20 %: "atingido" in art. 329 n.º 3, "exceder" in art. 333 n.º 1 e).
* `sem_base_de_pagamento` (depends on the reading): art. 373 n.º 7 has the works executed and paid,
  pending agreement, on the owner's counter-proposal, but n.º 5 says "podendo [...] apresentar uma
  contraproposta". If that is a faculty, after a bare refusal no interim price applies (the final
  one comes from the "acordo ou determinação judicial ou arbitral"). If it is a burden on the owner
  who refuses, a refusal needs a counter-proposal and there is no gap.

## Properties (not defects)
* `fundamentos_exclusivos`, `salvaguarda_completa`: the two annulment grounds of art. 283-A n.º 1 never coexist, because the
  standstill only applies when a notice was published in the JOUE; hence the safe harbour of n.º 2, which names only
  ground a), is enough.
* `justificacao_so_adia_30`: under art. 321-A the main contractor's objection delays direct payment
  by 30 days at most, plus the transfer of their end.
* `nulidade_inverte`: an unjustified clause of more than 60 days gives the debtor a shorter period than one of 60.
* `oposicao_tardia_face_a_aviso_curto`: the refusal may start while the public party can still
  oppose it, whenever the notice of art. 327 n.º 3 ends before the 15 days of n.º 4. That is so with
  a contractual notice under 15 days, and also with the legal one if its last day is closed
  (`oposicao_apos_aviso_legal`), because the notice is not transferred.
* `resolver_antes_de_suspender`: for a debt over 25 % of the price, termination by declaration
  (art. 332 n.º 4) can take effect before a suspension for non-payment under art. 366 n.º 3 b) can
  begin, if the service opens in the 13 days from the end of the 30.
* `lacuna_dia_notificacao`: art. 318-A n.ºs 5 and 6 leave out obligations created on the day of the notification, before it.

## Left out
Duties without a testable condition (290-A n.º 1 permanence of the monitoring, 304 n.º 2 content of orders, 361 n.ºs 1 and 2
contents of the plan), the owner's duty to claim against the designers (378 n.º 6 a), cross-references to other regimes (arts. 88, 90, 325 n.ºs 2 to 4, CPA arts. 69 to 76, CPTA), the
contents of the JOUE notice model, the statutory rate of default interest (parameter-free: only the days of delay are
given), and the sameness of conditions after an assignment (318-A n.º 3), which only says that nothing changes.
Art. 333 n.º 4 says "os atos que as aplicaram", wording of art. 329 n.º 5 with no antecedent here; it is read as the act of
termination.
-/

namespace Law.Acts.DL_18_2008.P005

open Law Law.Date
open Law.Fiscal.CPPT (addMonths)
open Law.Prazos (Cal addC roll)

/-! ## Counting (art. 471) -/

/-- Source: DL 18/2008 [anexo] art. 471 n.º 1 a), b), d) (vigor 1900-01-01). Last day of a period of
`dias` days from an event: continuous, and moved to the next working day on which the service is
open. -/
def fimPrazo471 (C : Cal) (evento dias : Nat) : Nat := roll C.opn (evento + dias)

theorem fimPrazo471_ge (C : Cal) (evento dias : Nat) : evento + dias ≤ fimPrazo471 C evento dias :=
  Law.Prazos.roll_ge C.opn _

theorem fimPrazo471_mono (C : Cal) {evento dias outroEvento outrosDias : Nat}
    (h : evento + dias ≤ outroEvento + outrosDias) :
    fimPrazo471 C evento dias ≤ fimPrazo471 C outroEvento outrosDias :=
  Law.Prazos.roll_mono C.opn h

/-- An open day on or after the nominal end is an upper limit. -/
theorem fimPrazo471_le_of_open (C : Cal) (evento dias aberto : Nat) (h : evento + dias ≤ aberto)
    (ho : C.opn aberto = true) : fimPrazo471 C evento dias ≤ aberto := by
  have hm := Law.Prazos.roll_mono C.opn h
  rwa [Law.Prazos.roll_self C.opn aberto ho] at hm

/-- An end on a closed day is moved forward. -/
theorem fimPrazo471_gt_of_closed (C : Cal) (evento dias : Nat) (h : C.opn (evento + dias) = false) :
    evento + dias < fimPrazo471 C evento dias := by
  have hs : fimPrazo471 C evento dias = Law.Prazos.firstFrom C.opn 63 (evento + dias + 1) := by
    simp [fimPrazo471, roll, Law.Prazos.W, Law.Prazos.firstFrom, h]
  have hg := Law.Prazos.firstFrom_ge C.opn 63 (evento + dias + 1)
  omega

/-! ## Silence as acceptance (shared by arts. 319-A, 345, 361, 373) -/

/-- What the public party communicated. `outra`: a communication that neither accepts nor refuses. -/
inductive Comunicacao
  | aceita | recusa | outra
  deriving DecidableEq, Repr

inductive Resultado
  | pendente | aceite | recusado
  deriving DecidableEq, Repr

/-- State on day `d` of a request that is accepted by silence when nothing is communicated up to day
`fim`. An answer counts from day `inicio`, on which the request was made, up to `fim`. -/
def comSilencio (inicio fim : Nat) (resposta : Option (Nat × Comunicacao)) (d : Nat) : Resultado :=
  let silencio : Resultado := if fim < d then .aceite else .pendente
  match resposta with
  | some (dia, c) =>
      if inicio ≤ dia ∧ dia ≤ fim then
        if dia ≤ d then
          match c with
          | .aceita => .aceite
          | .recusa => .recusado
          | .outra => .pendente
        else .pendente
      else silencio
  | none => silencio

/-! ## Art. 283-A — annulment for defects of the award procedure -/

/-- A concluded contract, as far as art. 283-A looks at it. `ato` is the day of the signature or, for a contract not in
writing, of the start of execution. -/
structure Celebracao where
  escrito : Bool
  ajusteDiretoOuConsulta : Bool
  anuncioJOUE : Bool
  anuncioJOUEExigivel : Bool
  /-- framework agreement covering all aspects, or concluded with one entity only -/
  acordoQuadro : Bool
  umaSoProposta : Bool
  /-- day of the notification of the award (to all tenderers, art. 104) -/
  notificacao : Nat
  ato : Nat
  /-- procedure chosen on a material ground of arts. 24 to 27 -/
  criterioMaterial : Bool
  /-- day of publication of the voluntary transparency notice of art. 78-A -/
  anuncioVoluntario : Option Nat
  /-- any other ground ("designadamente") -/
  outroFundamento : Bool

/-- Auxiliary (arts. 95 n.º 4 and 104 n.º 2): does the ten-day standstill apply? -/
def suspensaoAplicavel (c : Celebracao) : Bool :=
  c.anuncioJOUE && !c.acordoQuadro && !c.umaSoProposta && !(c.escrito && c.ajusteDiretoOuConsulta)

/-- Source: DL 18/2008 [anexo] art. 283-A n.º 1 a) (vigor 2026-10-01). Ground a): no notice in the JOUE although one was required. -/
def fundamentoSemAnuncio (c : Celebracao) : Bool := c.anuncioJOUEExigivel && !c.anuncioJOUE

/-- Source: DL 18/2008 [anexo] art. 283-A n.º 1 b) (vigor 2026-10-01), with arts. 104 n.º 1 a) and
470 n.º 1. Ground b): concluded «Antes de decorrido» the applicable ten-day standstill. This is not
a period for doing an act, so only its end is tested: a contract made before the notification can be
annulled too. -/
def fundamentoSuspensao (C : Cal) (c : Celebracao) : Bool :=
  suspensaoAplicavel c && decide (c.ato ≤ addC C.biz c.notificacao 10)

/-- Source: DL 18/2008 [anexo] art. 283-A n.º 2 (vigor 2026-10-01), with art. 470 n.º 1. Safe
harbour against ground a): material ground, voluntary notice, and signature not before ten days
after its publication, cumulatively. -/
def salvaguarda (C : Cal) (c : Celebracao) : Bool :=
  c.criterioMaterial && match c.anuncioVoluntario with
    | some p => decide (addC C.biz p 10 ≤ c.ato)
    | none => false

/-- Source: DL 18/2008 [anexo] art. 283-A n.ºs 1, 2 (vigor 2026-10-01), with art. 470 n.º 1. The
contract can be annulled. -/
def anulavel (C : Cal) (c : Celebracao) : Bool :=
  (fundamentoSemAnuncio c && !salvaguarda C c) || fundamentoSuspensao C c || c.outroFundamento

/-- The two named grounds never coexist. -/
theorem fundamentos_exclusivos (C : Cal) (c : Celebracao) :
    ¬ (fundamentoSemAnuncio c = true ∧ fundamentoSuspensao C c = true) := by
  cases h : c.anuncioJOUE <;> simp [fundamentoSemAnuncio, fundamentoSuspensao, suspensaoAplicavel, h]

/-- So a contract without a JOUE notice that meets n.º 2 is safe from both, although n.º 2 mentions only ground a). -/
theorem salvaguarda_completa (C : Cal) (c : Celebracao) (hs : salvaguarda C c = true)
    (hj : c.anuncioJOUE = false) (ho : c.outroFundamento = false) : anulavel C c = false := by
  simp [anulavel, fundamentoSuspensao, suspensaoAplicavel, hs, hj, ho]

/-- Where the standstill applies, a contract made up to the 12th calendar day after the notification
can be annulled whatever the holidays: ten working days cross at least one weekend. -/
theorem suspensao_12_dias (C : Cal) (c : Celebracao) (hs : suspensaoAplicavel c = true)
    (h : c.ato ≤ c.notificacao + 12) : anulavel C c = true := by
  have h1 := (Law.Prazos.bizW_bounds c.notificacao 10 (by decide)).1
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) c.notificacao 10
  have h3 : c.ato ≤ addC C.biz c.notificacao 10 := by omega
  simp [anulavel, fundamentoSuspensao, hs, h3]

/-- Reason invoked to keep the contract in force. -/
inductive RazaoManutencao
  /-- costs of delay, of a new procedure, of changing the contractor, of legal duties arising from the annulment, or other
  economic interest directly related to the contract -/
  | economicaDireta
  /-- any other; `imperiosa`: the court finds it imperative and requiring that the contract stay in force -/
  | outra (imperiosa : Bool)
  deriving DecidableEq, Repr

/-- What the decision orders instead of annulment. -/
inductive Consequencia
  | reducaoDuracao (nova : Nat)
  | sancaoPecuniaria (montante : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 283-A n.º 4 (vigor 2026-10-01). Economic interest directly related to the contract is no reason of general interest. -/
def razaoAtendivel : RazaoManutencao → Bool
  | .economicaDireta => false
  | .outra i => i

/-- Source: DL 18/2008 [anexo] art. 283-A n.º 3 (vigor 2026-10-01). The decision (of a court or arbitral tribunal) may set the annulment aside: an
admissible reason and one of two consequences, a shorter duration or a penalty of at most the contract price. -/
def afastamentoValido (duracao preco : Nat) (r : RazaoManutencao) : Consequencia → Bool
  | .reducaoDuracao nova => razaoAtendivel r && decide (nova < duracao)
  | .sancaoPecuniaria m => razaoAtendivel r && decide (m ≤ preco)

/-! ## Art. 290-A — contract manager -/

/-- Source: DL 18/2008 [anexo] art. 290-A n.ºs 1, 2 (vigor 2026-10-01). At least one manager; with more than one, their duties must be defined. -/
def designacaoValida (gestores : Nat) (funcoesDefinidas : Bool) : Bool :=
  decide (1 ≤ gestores) && (decide (gestores = 1) || funcoesDefinidas)

/-- Source: DL 18/2008 [anexo] art. 290-A n.º 3 (vigor 2026-10-01). Performance indicators are mandatory for contracts of special technical or financial
complexity or lasting more than three years. -/
def indicadoresObrigatorios (complexidadeEspecial : Bool) (inicio fim : Date) : Bool :=
  complexidadeEspecial || decide (addMonths inicio 36 < fim)

/-- Source: DL 18/2008 [anexo] art. 290-A n.º 4 (vigor 2026-10-01). A manager who detects a deviation, defect or anomaly complies only by informing the
competent body at once and proposing suitable corrective measures in a reasoned report. -/
def deverComunicacaoCumprido (anomaliaDetetada comunicadaDeImediato relatorioComMedidas : Bool) : Bool :=
  !anomaliaDetetada || (comunicadaDeImediato && relatorioComMedidas)

inductive Medida
  | modificacaoContrato | cessacaoContrato | outraCorretiva
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 290-A n.º 5 (vigor 2026-10-01). Powers that may be delegated to the manager: corrective measures, except modification
and termination of the contract. -/
def delegavel : Medida → Bool
  | .outraCorretiva => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 290-A n.ºs 6, 7 (vigor 2026-10-01). Who may manage: nobody with an impediment under CPA arts. 69 to 76 or a conflict of
interests (art. 1-A n.º 4); a third party only in exceptional, duly reasoned cases. -/
def podeSerGestor (terceiro casoExcecional fundamentado impedidoCPA conflitoInteresses : Bool) : Bool :=
  !impedidoCPA && !conflitoInteresses && (!terceiro || (casoExcecional && fundamentado))

/-! ## Art. 292 — advance payments -/

structure Adiantamento where
  /-- total of the advances -/
  valor : Nat
  precoContratual : Nat
  /-- security given for the advances -/
  caucao : Nat
  /-- the expenditure falls in more than one economic year -/
  variosAnosEconomicos : Bool
  /-- value of the performances and preparatory or ancillary acts carried out by the end of the year of the advances -/
  realizadoAteFimDoAno : Nat
  previstoNoContrato : Bool
  /-- introduced later, with a ground for modification justifying it and within the limits of the Code -/
  introduzidoPorModificacaoValida : Bool
  casoExcecional : Bool
  /-- reasoned decision of the body competent to authorise the expenditure -/
  decisaoFundamentada : Bool

/-- Source: DL 18/2008 [anexo] art. 292 n.º 1 a), b) (vigor 1900-01-01). At most 30 % of the price, and security at least equal to the advances. -/
def condicoesGerais292 (a : Adiantamento) : Bool :=
  decide (100 * a.valor ≤ 30 * a.precoContratual) && decide (a.valor ≤ a.caucao)

/-- Source: DL 18/2008 [anexo] art. 292 n.º 2 (vigor 1900-01-01). Over several economic years, work worth at least the advances must be done by the end
of the year in which they are made. -/
def condicaoPlurianual292 (a : Adiantamento) : Bool :=
  !a.variosAnosEconomicos || decide (a.valor ≤ a.realizadoAteFimDoAno)

/-- Source: DL 18/2008 [anexo] art. 292 n.ºs 1, 2, 3, 4 (vigor 1900-01-01). The advance is admissible: always provided for in the contract (or by a valid
modification), and either meeting n.ºs 1 and 2 or exceptional with a reasoned decision. For contracts with a price paid by the public party. -/
def adiantamentoAdmissivel (a : Adiantamento) : Bool :=
  (a.previstoNoContrato || a.introduzidoPorModificacaoValida) &&
    ((condicoesGerais292 a && condicaoPlurianual292 a) || (a.casoExcecional && a.decisaoFundamentada))

/-- Source: DL 18/2008 [anexo] art. 292 n.ºs 5, 6 (vigor 1900-01-01). Default imputation: the advances are deducted from the payments provided for in the
contract; each pair is (payment, deduction). How the deduction is spread must be fixed in the contract, so any spreading qualifies. -/
def imputacaoValida (adiantado : Nat) (l : List (Nat × Nat)) : Prop :=
  (∀ x ∈ l, x.2 ≤ x.1) ∧ (l.map (·.2)).sum = adiantado

/-! ## Art. 295 — release of the security -/

/-- Source: DL 18/2008 [anexo] art. 295 n.º 1 (vigor 2022-12-02). The release rules are those of the contract; they can change during execution only with a
ground for modification that justifies it and within the limits of the Code. -/
def alteracaoRegimeAdmissivel (fundamentoJustifica respeitaLimites : Bool) : Bool :=
  fundamentoJustifica && respeitaLimites

/-- Source: DL 18/2008 [anexo] art. 295 n.º 2 (vigor 2022-12-02). Security for advances: part to be released once goods or services worth `prestado` were
delivered against an advance of `adiantado`; numerator, to be divided by `adiantado`. -/
def liberacaoAdiantamentoNum (caucao adiantado prestado : Nat) : Nat := caucao * min prestado adiantado

/-- One instalment: months after the start of the defects period, extra days, percentage of the security. -/
structure Parcela where
  meses : Nat
  dias : Nat
  pct : Nat
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 295 n.ºs 4, 5 (vigor 2022-12-02). Calendar for a defects period of `p` months: up to three years, everything within 30 days
of its end; beyond, 30, 30, 15, 15 and 10 % at the end of the first five years. -/
def calendario (p : Nat) : List Parcela :=
  if p ≤ 36 then [⟨p, 30, 100⟩]
  else [⟨12, 0, 30⟩, ⟨24, 0, 30⟩, ⟨36, 0, 15⟩, ⟨48, 0, 15⟩, ⟨60, 0, 10⟩]

/-- Source: DL 18/2008 [anexo] art. 295 n.ºs 4, 5, 9 (vigor 2022-12-02), with art. 471 n.º 1 d).
Last day to release an instalment, the defects period starting on `inicio`. -/
def Parcela.ultimoDia (C : Cal) (x : Parcela) (inicio : Date) : Nat :=
  fimPrazo471 C (addMonths inicio x.meses).toDays x.dias

/-- Defects obligations of the contract. -/
inductive Garantia
  /-- none; all the contractor's obligations were performed on day `cumprimento` -/
  | nenhuma (cumprimento : Nat)
  /-- a period of `meses` months starting on `inicio` -/
  | prazo (inicio : Date) (meses : Nat)

/-- Source: DL 18/2008 [anexo] art. 295 n.ºs 3, 4, 5 (vigor 2022-12-02), with art. 471 n.º 1 d).
Percentage of the performance security that must have been released by day `d`; without defects
obligations, all of it within 30 days of the performance of all obligations. -/
def pctDevida (C : Cal) (g : Garantia) (d : Nat) : Nat :=
  match g with
  | .nenhuma cumprimento => if fimPrazo471 C cumprimento 30 ≤ d then 100 else 0
  | .prazo inicio meses =>
    ((calendario meses).map fun x => if x.ultimoDia C inicio ≤ d then x.pct else 0).sum

theorem calendario_total (p : Nat) : ((calendario p).map (·.pct)).sum = 100 := by
  unfold calendario; split <;> rfl

theorem pctDevida_le (C : Cal) (g : Garantia) (d : Nat) : pctDevida C g d ≤ 100 := by
  cases g with
  | nenhuma c =>
    simp only [pctDevida]
    split <;> omega
  | prazo i p =>
    simp only [pctDevida, calendario]
    split <;> simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil] <;>
      (repeat' split) <;> omega

/-- Percentage whose release falls after the end of the defects period itself (n.º 4's 30 days are not counted as later). -/
def pctAposTermo (p : Nat) : Nat := ((calendario p).map fun x => if p < x.meses then x.pct else 0).sum

/-- With the years of n.º 5 taken as fixed, and a defects period between three and five years, 25 %
(under four years) or 10 % (under five) of the security stays with the public party after that
period has ended. For every other period nothing does. -/
theorem caucao_sobrevive_garantia (p : Nat) :
    pctAposTermo p = if 36 < p ∧ p < 48 then 25 else if 48 ≤ p ∧ p < 60 then 10 else 0 := by
  unfold pctAposTermo calendario
  split <;> simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil] <;> (repeat' split) <;> omega

/-- A set of elements of the works with its own guarantee period (structural, non-structural, equipment). -/
structure Conjunto where
  valor : Nat
  inicio : Date
  meses : Nat

/-- Source: DL 18/2008 [anexo] art. 295 n.º 7 (vigor 2022-12-02). Different guarantee periods
(art. 397 n.º 2) and partial acceptances: each set releases the share of the security matching its
value. Amount due by day `d`: `caucao` times this, divided by 100 times the total value of the sets.
-/
def liberacaoPorConjuntos (C : Cal) (l : List Conjunto) (d : Nat) : Nat :=
  (l.map fun c => c.valor * pctDevida C (.prazo c.inicio c.meses) d).sum

/-- The sets together never release more than the whole security. -/
theorem liberacaoPorConjuntos_le (C : Cal) (l : List Conjunto) (d : Nat) :
    liberacaoPorConjuntos C l d ≤ 100 * (l.map (·.valor)).sum := by
  induction l with
  | nil => simp [liberacaoPorConjuntos]
  | cons c t ih =>
    have h := Nat.mul_le_mul_left c.valor (pctDevida_le C (.prazo c.inicio c.meses) d)
    simp only [liberacaoPorConjuntos, List.map_cons, List.sum_cons] at ih ⊢
    omega

/-- Source: DL 18/2008 [anexo] art. 295 n.º 8 (vigor 2022-12-02). The releases of n.ºs 4 to 7 depend on there being no defects, or on those detected so far being
corrected, unless the public party decides otherwise; the release of n.º 3 (`semGarantia`) does not. -/
def liberacaoExigivel (semGarantia defeitosPorCorrigir decisaoEmContrario : Bool) : Bool :=
  semGarantia || !defeitosPorCorrigir || decisaoEmContrario

/-- Source: DL 18/2008 [anexo] art. 295 n.º 9 (vigor 2022-12-02), with art. 471 n.º 1 d). The
contractor may release the security himself on day `d`: the release was due on day `prazo` and did
not happen, he notified the public party afterwards, and 15 days passed without compliance. -/
def autoLiberacao (C : Cal) (exigivel : Bool) (prazo notificacao d : Nat) (liberada : Bool) :
    Bool :=
  exigivel && !liberada && decide (prazo < notificacao) && decide (fimPrazo471 C notificacao 15 < d)

/-- Source: DL 18/2008 [anexo] art. 295 n.º 10 (vigor 2022-12-02). Compensation for late release: the cost of keeping the security for the days beyond the due day, plus
any other damage ("designadamente"). -/
def indemnizacaoMora295 (custoDiario prazo liberacao outrosDanos : Nat) : Nat :=
  custoDiario * (liberacao - prazo) + if prazo < liberacao then outrosDanos else 0

/-! ## Art. 296 — calling the security -/

/-- Source: DL 18/2008 [anexo] art. 296 n.º 1 (vigor 1900-01-01). Amount the public party may call, without a prior court or arbitral decision: what the contractor owes
because of non-performance (penalties, losses, penalty clauses, other sums), within the security. -/
def montanteExecutavel (caucao sancoes prejuizos clausulasPenais outras : Nat) : Nat :=
  min caucao (sancoes + prejuizos + clausulasPenais + outras)

/-- Source: DL 18/2008 [anexo] art. 296 n.º 2 (vigor 1900-01-01), with art. 471 n.º 1 d). After a
total or partial call, the contractor fails to renew the value within 15 days of the notification
made for that purpose (`renovacao`: day of the renewal). Seen on day `d`. -/
def renovacaoEmFalta (C : Cal) (notificacao : Nat) (renovacao : Option Nat) (d : Nat) : Bool :=
  decide (fimPrazo471 C notificacao 15 < d) && match renovacao with
    | some dia => decide (d < dia)
    | none => true

/-- Source: DL 18/2008 [anexo] art. 296 n.º 3 (vigor 1900-01-01). An undue call gives the contractor compensation for the resulting losses. -/
def indemnizacaoExecucaoIndevida (executado executavel prejuizosDaExecucao : Nat) : Nat :=
  if executavel < executado then prejuizosDaExecucao else 0

/-! ## Art. 299-A — clauses on when money debts fall due -/

/-- Source: DL 18/2008 [anexo] art. 299-A n.º 1 (vigor 1900-01-01). A clause giving more than 60 days is void unless an acceptable reason justifies it in the concrete
circumstances. -/
def clausulaNula (dias : Nat) (motivoAtendivel : Bool) : Bool := decide (60 < dias) && !motivoAtendivel

/-- Source: DL 18/2008 [anexo] art. 299-A n.º 2 (vigor 1900-01-01). Days until the debt falls due: a void clause counts as not written and the 30 days of art. 299 n.º 1 apply
(from the receipt of the invoice or the other events listed there). -/
def prazoEfetivo (dias : Nat) (motivoAtendivel : Bool) : Nat :=
  if clausulaNula dias motivoAtendivel then 30 else dias

/-- Asking for more than 60 days without a reason leaves the debtor worse off than asking for 60. -/
theorem nulidade_inverte (dias : Nat) (h : 60 < dias) : prazoEfetivo dias false < prazoEfetivo 60 false := by
  simp [prazoEfetivo, clausulaNula, h]

/-- Auxiliary (art. 299 n.º 4): the contract may set another period, "não devendo este exceder, em qualquer caso, 60 dias". -/
def permitido299n4 (dias : Nat) : Bool := decide (dias ≤ 60)

/-- If both articles govern the same period, they disagree exactly on justified periods of more than
60 days: valid for art. 299-A, forbidden by art. 299 n.º 4. The header gives the readings without a
conflict. -/
theorem conflito_299_299A (dias : Nat) (motivo : Bool) :
    (clausulaNula dias motivo = false ∧ permitido299n4 dias = false) ↔ (60 < dias ∧ motivo = true) := by
  cases motivo <;> simp [clausulaNula, permitido299n4]

/-! ## Art. 304 — direction of performance -/

/-- Source: DL 18/2008 [anexo] art. 304 n.º 1 (vigor 1900-01-01). When the public party may direct: a matter necessary for performance that is unregulated or insufficiently
regulated, to avoid inconvenient or untimely performance, strictly as needed (art. 303 n.º 2) and outside the contractor's reserved autonomy. -/
def poderDirecao (necessaria carenteDeRegulacao evitaInconveniente limitadaAoNecessario reservaDeAutonomia : Bool) : Bool :=
  necessaria && carenteDeRegulacao && evitaInconveniente && limitadaAoNecessario && !reservaDeAutonomia

/-- Source: DL 18/2008 [anexo] art. 304 n.º 3 (vigor 1900-01-01), with art. 471 n.º 1 d). Form of an
order given on day `emissao`: in writing; or oral if the circumstances impose it, then put in
writing and notified (day `reducao`) within the next five days, unless there is a justified
impediment. -/
def formaRegular (C : Cal) (escrita circunstanciasImpoemOral : Bool) (emissao : Nat)
    (reducao : Option Nat) (justoImpedimento : Bool) : Bool :=
  escrita || (circunstanciasImpoemOral && match reducao with
    | some dia => decide (emissao ≤ dia ∧ dia ≤ fimPrazo471 C emissao 5) || justoImpedimento
    | none => justoImpedimento)

/-! ## Art. 315 — publicity of modifications -/

/-- Ground of the modification: the paragraph of art. 312 n.º 1. -/
inductive Alinea312
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 315 n.º 1 (vigor 2026-10-01), with art. 471 n.º 1 d). Last day
to publish a modification, complementary performances included, in the public contracts portal. -/
def prazoPublicitacao (C : Cal) (concretizacao : Nat) : Nat := fimPrazo471 C concretizacao 5

/-- Source: DL 18/2008 [anexo] art. 315 n.º 1 (vigor 2026-10-01). Last day on which the publication
must be kept: six months after the contract ends. Not transferred: «devendo a publicidade ser
mantida» is a state, with no act to do on the last day. -/
def publicitacaoAte (extincao : Date) : Nat := (addMonths extincao 6).toDays

/-- Source: DL 18/2008 [anexo] art. 315 n.º 2 (vigor 2026-10-01). A notice in the JOUE is also needed when the award procedure was advertised there and the modification rests
on c) or d) of art. 312 n.º 1. -/
def exigeJOUE (procedimentoComJOUE : Bool) (f : Alinea312) : Bool :=
  procedimentoComJOUE && (f == .c || f == .d)

/-- Published on or before day `d`. -/
def feitoAte (x : Option Nat) (d : Nat) : Bool :=
  match x with
  | some p => decide (p ≤ d)
  | none => false

/-- Source: DL 18/2008 [anexo] art. 315 n.º 3 (vigor 2026-10-01). The modification has effect for payments on day `d`: published as n.ºs 1 and 2 require or, for works executed on the
owner's counter-proposal (`caso375n2`), by his unilateral declaration. Late publication still counts from its day. -/
def eficazParaPagamentos (procedimentoComJOUE : Bool) (f : Alinea312) (portal joue : Option Nat) (caso375n2 : Bool)
    (declaracaoUnilateral : Option Nat) (d : Nat) : Bool :=
  if caso375n2 then feitoAte declaracaoUnilateral d
  else feitoAte portal d && (!exigeJOUE procedimentoComJOUE f || feitoAte joue d)

/-! ## Art. 318-A — assignment of the contract for breach -/

/-- Source: DL 18/2008 [anexo] art. 318-A n.º 1 (vigor 2026-10-01). Assignment is possible if the contract provides for it and the contractor's breach meets the conditions for termination. -/
def cessaoAdmissivel (previstaNoContrato incumprimento pressupostosResolucao : Bool) : Bool :=
  previstaNoContrato && incumprimento && pressupostosResolucao

/-- A tenderer of the original procedure, and whether it agrees when asked. -/
structure Concorrente where
  id : Nat
  aceita : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 318-A n.ºs 1, 2 (vigor 2026-10-01). The tenderers, listed by final ranking and without the defaulting contractor, are asked one by one; the assignee is
the first who agrees. -/
def cessionario (ordenados : List Concorrente) : Option Concorrente := ordenados.find? (·.aceita)

/-- A moment: day and minute of the day. -/
structure Momento where
  dia : Nat
  minuto : Nat
  deriving DecidableEq, Repr

def Momento.antes (a b : Momento) : Bool := decide (a.dia < b.dia) || (decide (a.dia = b.dia) && decide (a.minuto < b.minuto))

inductive Posicao | direito | obrigacao
  deriving DecidableEq, Repr

inductive Destino
  /-- passes to the assignee on the day the act takes effect, without opposition -/
  | automatica
  /-- binds the assignee only if it says so after the assignment -/
  | seDeclarar
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 318-A n.ºs 5, 6 (vigor 2026-10-01). What happens to a right or obligation of the contractor created at moment `c`, the act being notified at moment `n`:
n.º 5 covers those created "em data anterior à da notificação", n.º 6 the obligations assumed "depois da notificação". -/
def destino (p : Posicao) (c n : Momento) : Destino :=
  if c.dia < n.dia then .automatica
  else if p = .obrigacao ∧ n.antes c = true then .seDeclarar
  else .semRegra

/-- Obligations without a rule: those created on the day of the notification but not after it. -/
theorem lacuna_dia_notificacao (c n : Momento) :
    destino .obrigacao c n = .semRegra ↔ c.dia = n.dia ∧ c.minuto ≤ n.minuto := by
  unfold destino Momento.antes
  by_cases h1 : c.dia < n.dia
  · simp [h1]; omega
  · by_cases h2 : n.dia < c.dia
    · simp [h1, h2]; omega
    · have : n.dia = c.dia := by omega
      by_cases h3 : n.minuto < c.minuto <;> simp [this, h3] <;> omega

/-- Source: DL 18/2008 [anexo] art. 318-A n.º 4 (vigor 2026-10-01). The assignment works by the act of the public party alone, from the day it states. -/
def cessaoEficaz (atoPraticado : Bool) (dataIndicada d : Nat) : Bool := atoPraticado && decide (dataIndicada ≤ d)

/-- Source: DL 18/2008 [anexo] art. 318-A n.º 7 (vigor 2026-10-01). The first contractor's security is reduced in proportion to the value actually performed; numerator of what
remains, to be divided by `valorTotal`. -/
def caucaoReduzidaNum (caucao valorTotal executado : Nat) : Nat := caucao * (valorTotal - executado)

/-- Source: DL 18/2008 [anexo] art. 318-A n.º 7 (vigor 2026-10-01), with art. 471 n.º 1 d). Day of
the release of what remains: six months after the assignment or, with guarantee obligations, after
the end of the last of their periods (`fimGarantias`: their last days). Done by notice of the public
party to the depositaries or issuers. -/
def liberacaoAposCessao (C : Cal) (cessao : Date) (fimGarantias : List Nat) : Nat :=
  match fimGarantias with
  | [] => fimPrazo471 C (addMonths cessao 6).toDays 0
  | l => l.foldl max 0 + 1

/-- Source: DL 18/2008 [anexo] art. 318-A n.º 8 (vigor 2026-10-01). The position in the subcontracts passes automatically, unless the assignee refuses. -/
def subcontratoTransmitido (cessionarioRecusa : Bool) : Bool := !cessionarioRecusa

/-! ## Art. 319-A — subcontracting -/

/-- Source: DL 18/2008 [anexo] art. 319-A n.ºs 2, 3 (vigor 1900-01-01). The contract validly reserves a performance to the contractor: critical, for reasons tied to its object, by a
clause adequate, limited to what is necessary and not restricting competition. -/
def reservaValida (critica razoesDoObjeto adequadaELimitada restringeConcorrencia : Bool) : Bool :=
  critica && razoesDoObjeto && adequadaELimitada && !restringeConcorrencia

structure Subcontratacao where
  habilitacaoApresentada : Bool
  /-- the contract expressly makes subcontracting depend on technical / financial capacity -/
  contratoExigeTecnica : Bool
  contratoExigeFinanceira : Bool
  /-- the contractor relied on subcontractors' capacity to qualify -/
  capacidadeUsadaNaQualificacao : Bool
  temCapacidadeTecnica : Bool
  temCapacidadeFinanceira : Bool
  /-- minimum technical capacity for the performances to be subcontracted -/
  temCapacidadeTecnicaDasPrestacoes : Bool

/-- Source: DL 18/2008 [anexo] art. 319-A n.ºs 4, 5 (vigor 1900-01-01). Requirements of every authorisation, also when the contract itself authorises (checked then at the time of
subcontracting): qualification documents, and the capacities required by the contract or used to qualify. -/
def requisitosSubcontratacao (s : Subcontratacao) : Bool :=
  s.habilitacaoApresentada
    && (!s.contratoExigeTecnica || s.temCapacidadeTecnica)
    && (!s.contratoExigeFinanceira || s.temCapacidadeFinanceira)
    && (!s.capacidadeUsadaNaQualificacao || s.temCapacidadeTecnicaDasPrestacoes)

/-- Source: DL 18/2008 [anexo] art. 319-A n.ºs 6, 7, 8 (vigor 1900-01-01), with art. 471 n.º 1 d).
Proposal made on day `apresentacao` (reasoned, with all documents when `instruida`): the public
party has 30 days; with no communication in that time it is accepted. A badly documented one starts
no period. -/
def propostaSubcontratacao (C : Cal) (apresentacao : Nat) (instruida : Bool)
    (resposta : Option (Nat × Comunicacao)) (d : Nat) : Resultado :=
  if instruida then comSilencio apresentacao (fimPrazo471 C apresentacao 30) resposta d
  else match resposta with
    | some (dia, .aceita) => if apresentacao ≤ dia ∧ dia ≤ d then .aceite else .pendente
    | some (dia, .recusa) => if apresentacao ≤ dia ∧ dia ≤ d then .recusado else .pendente
    | _ => .pendente

/-! ## Art. 321-A — direct payment to the subcontractor -/

inductive TipoContrato
  | concessaoObras | concessaoServicos | parceriaPublicoPrivada | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 321-A n.º 6 (vigor 2026-10-01). Not applicable to concessions of works or services nor to public-private partnerships. -/
def aplicavel321A : TipoContrato → Bool
  | .outro => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 321-A n.º 1 (vigor 2026-10-01). Sum withheld from the contractor when the subcontractor claims `emAtraso`: the same amount, out of what is owed under the main contract. -/
def retencao321A (emAtraso devidoAoCocontratante : Nat) : Nat := min emAtraso devidoAoCocontratante

/-- The contractor's reply to the notification: justified reason, and day of reply plus the days in which he proposes to pay. -/
structure Justificacao where
  motivoJustificado : Bool
  dia : Nat
  prazoProposto : Nat

/-- Source: DL 18/2008 [anexo] art. 321-A n.º 2 (vigor 2026-10-01). A valid justification must propose to pay the debt within at most 30 days. -/
def justificacaoValida (j : Justificacao) : Bool := j.motivoJustificado && decide (j.prazoProposto ≤ 30)

/-- Source: DL 18/2008 [anexo] art. 321-A n.ºs 2, 3 (vigor 2026-10-01), with art. 471 n.º 1 d). On
day `d`, with the contractor notified and the debt unpaid, the public party must pay the
subcontractor: payments to third parties are not forbidden, and no valid justification was given by
then, or its proposed period has passed. The text sets no period for the reply. -/
def devePagarDiretamente (C : Cal) (t : TipoContrato) (proibidoPagarTerceiros : Bool)
    (oposicao : Option Justificacao) (d : Nat) : Bool :=
  aplicavel321A t && !proibidoPagarTerceiros && match oposicao with
    | some j =>
      !(justificacaoValida j && decide (j.dia ≤ d)) ||
        decide (fimPrazo471 C j.dia j.prazoProposto < d)
    | none => true

/-- Source: DL 18/2008 [anexo] art. 321-A n.ºs 4, 5 (vigor 2026-10-01). Amount paid directly, limited to the debts to the contractor due and unpaid plus the future ones it recognised; and what is
still owed to the contractor after set-off. -/
def pagamentoDireto (emDivida vencidosNaoPagos futurosReconhecidos : Nat) : Nat × Nat :=
  let limite := vencidosNaoPagos + futurosReconhecidos
  (min emDivida limite, limite - min emDivida limite)

/-- However good the reason, the contractor's objection cannot hold direct payment beyond the 30
days after his reply, plus the transfer of their end if the 30th day is closed. -/
theorem justificacao_so_adia_30 (C : Cal) (j : Justificacao) (d : Nat)
    (h : fimPrazo471 C j.dia 30 < d) : devePagarDiretamente C .outro false (some j) d = true := by
  simp only [devePagarDiretamente, aplicavel321A, justificacaoValida]
  by_cases hp : j.prazoProposto ≤ 30
  · have hm := fimPrazo471_mono C (Nat.add_le_add_left hp j.dia)
    have : fimPrazo471 C j.dia j.prazoProposto < d := by omega
    simp [this]
  · simp [hp]

/-- A justification still to come changes nothing: until its day, the duty is as without it. -/
theorem justificacao_futura_nao_conta (C : Cal) (t : TipoContrato) (proibido : Bool)
    (j : Justificacao) (d : Nat) (h : d < j.dia) :
    devePagarDiretamente C t proibido (some j) d = devePagarDiretamente C t proibido none d := by
  simp [devePagarDiretamente, Nat.not_le.mpr h]

/-! ## Art. 327 — exceptio non adimpleti contractus of the contractor -/

/-- The reasoned decision of the public party opposing the refusal. -/
structure ResolucaoFundamentada where
  dia : Nat
  /-- declares, with reasons, that the refusal would gravely harm the public interest -/
  declaraGravePrejuizo : Bool
  /-- annulled or suspended by the court (n.º 5) -/
  anuladaOuSuspensa : Bool

/-- Source: DL 18/2008 [anexo] art. 327 n.º 4 (vigor 2026-10-01), with art. 471 n.º 1 d). The
opposition is effective: within 15 days of the contractor's notification, not before it, and with
the required declaration. -/
def oposicaoEficaz (C : Cal) (notificacao : Nat) (r : ResolucaoFundamentada) : Bool :=
  decide (notificacao ≤ r.dia ∧ r.dia ≤ fimPrazo471 C notificacao 15) && r.declaraGravePrejuizo &&
    !r.anuladaOuSuspensa

/-- Source: DL 18/2008 [anexo] art. 327 n.ºs 1, 3, 4 (vigor 2026-10-01). The contractor may refuse
to perform on day `d`: bilateral contract, breach imputable to the public party, notice with reasons
at least 15 days earlier (or the notice set in the contract), and no effective opposition by then.
The notice is a minimum, counted back, and is not transferred. -/
def recusaLicita (C : Cal) (bilateral incumprimentoImputavel notificacaoFundamentada : Bool)
    (notificacao : Nat) (avisoContratual : Option Nat) (oposicao : Option ResolucaoFundamentada)
    (d : Nat) : Bool :=
  bilateral && incumprimentoImputavel && notificacaoFundamentada &&
    decide (notificacao + avisoContratual.getD 15 ≤ d) &&
    match oposicao with
    | some r => !(oposicaoEficaz C notificacao r && decide (r.dia ≤ d))
    | none => true

/-- Source: DL 18/2008 [anexo] art. 327 n.º 5 (vigor 2026-10-01). When the contractor may ask the court to annul the decision and suspend its effects. -/
def podePedirAnulacao (viabilidadeManifestamenteEmCausa excessivamenteOneroso : Bool) : Bool :=
  viabilidadeManifestamenteEmCausa || excessivamenteOneroso

/-- With a notice of `a` days there is a day on which the refusal is lawful and an opposition still
to come in time will stop it, if and only if the notice ends before the 15 days of the opposition.
-/
theorem oposicao_tardia_face_a_aviso_curto (C : Cal) (n a : Nat) :
    (∃ r : ResolucaoFundamentada, oposicaoEficaz C n r = true ∧ ∃ d, d < r.dia ∧
      recusaLicita C true true true n (some a) (some r) d = true ∧
      recusaLicita C true true true n (some a) (some r) (max r.dia d) = false) ↔
      n + a < fimPrazo471 C n 15 := by
  have hge := fimPrazo471_ge C n 15
  constructor
  · rintro ⟨r, ho, d, hd, h, -⟩
    simp [oposicaoEficaz] at ho
    simp [recusaLicita] at h
    omega
  · intro h
    refine ⟨⟨fimPrazo471 C n 15, true, false⟩, ?_, n + a, h, ?_, ?_⟩
    · simp [oposicaoEficaz]
      omega
    · simp [recusaLicita, oposicaoEficaz]
      omega
    · simp [recusaLicita, oposicaoEficaz]
      omega

/-- The legal notice of 15 days (no contractual one) too, when its last day is closed: there is a
day on which the refusal is lawful and an opposition still to come in time will stop it. -/
theorem oposicao_apos_aviso_legal (C : Cal) (n : Nat) (h : C.opn (n + 15) = false) :
    ∃ r : ResolucaoFundamentada, oposicaoEficaz C n r = true ∧ ∃ d, d < r.dia ∧
      recusaLicita C true true true n none (some r) d = true ∧
      recusaLicita C true true true n none (some r) (max r.dia d) = false :=
  (oposicao_tardia_face_a_aviso_curto C n 15).mpr (fimPrazo471_gt_of_closed C n 15 h)

/-! ## Art. 332 — termination by the contractor -/

/-- Source: DL 18/2008 [anexo] art. 332 n.º 1 c) (vigor 1900-01-01). Non-payment by the public party for more than six months after `vencimento`, or arrears over 25 % of the contract price without interest.
`emDivida` is the capital due on day `d`. -/
def incumprimentoPecuniario (vencimento : Date) (emDivida precoContratual d : Nat) : Bool :=
  decide (0 < emDivida) &&
    (decide ((addMonths vencimento 6).toDays < d) ||
      (decide (vencimento.toDays < d) && decide (25 * precoContratual < 100 * emDivida)))

inductive Fundamento332
  /-- a) abnormal and unforeseeable change of circumstances -/
  | alteracaoCircunstancias
  /-- b) definitive breach imputable to the public party -/
  | incumprimentoDefinitivo
  /-- c) see `incumprimentoPecuniario` -/
  | pecuniario
  /-- d) unlawful use of the powers over the contract, making it contrary to good faith to demand its continuation -/
  | exercicioIlicitoDePoderes
  /-- e) breach of court or arbitral decisions on the contract -/
  | incumprimentoDeDecisoes
  /-- other serious breach specially provided for in the contract -/
  | previstoNoContrato
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 332 n.º 2 (vigor 1900-01-01). Extra condition for a): termination does not gravely harm the public interest or, if it does, keeping the contract manifestly endangers
the contractor's viability or is excessively onerous, after weighing the public and private interests. -/
def condicaoAlteracao (gravePrejuizo viabilidadeEmCausa excessivamenteOneroso ponderacaoFavoravel : Bool) : Bool :=
  !gravePrejuizo || ((viabilidadeEmCausa || excessivamenteOneroso) && ponderacaoFavoravel)

/-- Source: DL 18/2008 [anexo] art. 332 n.ºs 1, 2 (vigor 1900-01-01). The contractor may terminate on ground `f`, whose facts are verified; a) also needs the condition of n.º 2. Compensation is independent of this. -/
def direitoResolucao332 (f : Fundamento332) (verificado condicaoN2 : Bool) : Bool :=
  verificado && match f with
    | .alteracaoCircunstancias => condicaoN2
    | _ => true

/-- Source: DL 18/2008 [anexo] art. 332 n.ºs 3, 4 (vigor 1900-01-01). Termination is exercised in court or by arbitration; only for c) is a declaration to the public party enough. -/
def bastaDeclaracao : Fundamento332 → Bool
  | .pecuniario => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 332 n.º 4 (vigor 1900-01-01), with art. 471 n.º 1 d). Day on
which the declaration received on day `recepcao` takes effect: 30 days later, or never (`none`) if
the public party pays the arrears with default interest (day `pagamentoComJuros`) within that time.
-/
def efeitoDeclaracao (C : Cal) (recepcao : Nat) (pagamentoComJuros : Option Nat) : Option Nat :=
  let fim := fimPrazo471 C recepcao 30
  match pagamentoComJuros with
  | some dia => if dia ≤ fim then none else some fim
  | none => some fim

/-! ## Art. 333 — termination as a sanction -/

/-- Facts for art. 333 n.º 1. -/
structure Situacao333 where
  incumprimentoDefinitivo : Bool
  incumprimentoDeOrdens : Bool
  oposicaoReiteradaFiscalizacao : Bool
  cessaoOuSubcontratacaoIrregular : Bool
  /-- it would be against good faith for the contractor to demand that the public party stay bound -/
  contrariaBoaFe : Bool
  /-- accumulated money penalties applied -/
  sancoesAcumuladas : Nat
  /-- contract price; with extensions, only that of the initial period (art. 329 n.º 4) -/
  precoContratual : Nat
  incumprimentoDeDecisoes : Bool
  caucaoNaoRenovada : Bool
  insolvencia : Bool
  /-- other serious breach specially provided for in the contract -/
  previstoNoContrato : Bool

/-- Source: DL 18/2008 [anexo] art. 333 n.º 1 e) (vigor 2026-10-01). Accumulated money penalties
above the limit of art. 329 n.º 2 (20 % of the contract price). If the contract provides for
extensions, `preco` is «o preço do seu período de vigência inicial» (art. 329 n.º 4). -/
def sancoesExcedemLimite (sancoes preco : Nat) : Bool := decide (20 * preco < 100 * sancoes)

/-- Source: DL 18/2008 [anexo] art. 333 n.º 1 (vigor 2026-10-01). The public party may terminate the contract as a sanction. For g) see `renovacaoEmFalta`. -/
def resolucaoSancionatoria (s : Situacao333) : Bool :=
  s.incumprimentoDefinitivo || s.incumprimentoDeOrdens || s.oposicaoReiteradaFiscalizacao
    || (s.cessaoOuSubcontratacaoIrregular && s.contrariaBoaFe)
    || sancoesExcedemLimite s.sancoesAcumuladas s.precoContratual
    || s.incumprimentoDeDecisoes || s.caucaoNaoRenovada || s.insolvencia || s.previstoNoContrato

/-- Source: DL 18/2008 [anexo] art. 333 n.ºs 2, 3 (vigor 2026-10-01). The contractor's liability (which includes the losses from a new award procedure) is deducted from what he is owed: what is still paid to
him, and what is left to collect by calling the guarantees. -/
def acertoResolucao (devidoAoCocontratante responsabilidade : Nat) : Nat × Nat :=
  (devidoAoCocontratante - responsabilidade, responsabilidade - devidoAoCocontratante)

/-- Source: DL 18/2008 [anexo] art. 333 n.º 4 (vigor 2026-10-01), with art. 471 n.º 1 d). Last day
to inform the IMPIC, only for ground a): 10 days after the act can no longer be challenged. -/
def comunicacaoIMPIC (C : Cal) (incumprimentoDefinitivo : Bool) (inimpugnavel : Nat) : Option Nat :=
  if incumprimentoDefinitivo then some (fimPrazo471 C inimpugnavel 10) else none

/-- Auxiliary (art. 329 n.ºs 2, 3): the limit on accumulated penalties in percent, raised once it was reached and the public party
decided not to terminate because that would gravely harm the public interest. -/
def limite329 (decidiuNaoResolver : Bool) : Nat := if decidiuNaoResolver then 30 else 20

/-- As long as the public party has not decided to keep the contract, penalties that respect art. 329 n.º 2 never trigger
ground e): it opens only after the decision not to terminate. -/
theorem fundamento_e_inalcancavel (sancoes preco : Nat) (decidiu : Bool)
    (hcap : 100 * sancoes ≤ limite329 decidiu * preco) (he : sancoesExcedemLimite sancoes preco = true) :
    decidiu = true := by
  cases decidiu
  · simp [limite329] at hcap; simp [sancoesExcedemLimite] at he; omega
  · rfl

/-- At exactly the limit, where art. 329 n.º 3 presupposes a choice to terminate, ground e) is not met. -/
theorem atingir_nao_basta (sancoes preco : Nat) (h : 100 * sancoes = 20 * preco) :
    sancoesExcedemLimite sancoes preco = false := by
  simp [sancoesExcedemLimite]; omega

/-! ## Art. 334 — termination for reasons of public interest -/

/-- Source: DL 18/2008 [anexo] art. 334 n.º 1 (vigor 1900-01-01). Requires duly reasoned public interest and payment of fair compensation. -/
def resolucaoInteressePublico (razoes fundamentada pagaIndemnizacao : Bool) : Bool :=
  razoes && fundamentada && pagaIndemnizacao

/-- Source: DL 18/2008 [anexo] art. 334 n.º 2 (vigor 1900-01-01). Compensation: actual losses plus lost profits, the latter less the benefit of receiving the expected gains early. -/
def indemnizacao334 (danosEmergentes lucrosCessantes beneficioAntecipacao : Nat) : Nat :=
  danosEmergentes + (lucrosCessantes - beneficioAntecipacao)

/-- Source: DL 18/2008 [anexo] art. 334 n.º 3 (vigor 1900-01-01), with art. 471 n.º 1 d). Days of
default interest owed on day `d` on unpaid compensation: they run once 30 days have passed since the
amount was definitively fixed. -/
def diasMora334 (C : Cal) (apuramento d : Nat) : Nat := d - fimPrazo471 C apuramento 30

/-! ## Art. 345 — the contractor's safeguards about records of works -/

/-- How the claim or reservation was made. -/
inductive Reclamacao345
  /-- in the record itself, signed on day `assinatura`, perhaps followed by a written statement of reasons -/
  | noAuto (assinatura : Nat) (exposicao : Option Nat)
  /-- separately: day the record was notified to the contractor, day of delivery -/
  | separada (notificacao entrega : Nat)

/-- Source: DL 18/2008 [anexo] art. 345 n.ºs 1, 3, 4 (vigor 1900-01-01), with art. 471 n.º 1 d). In
time: always, in the record itself («podem ser exaradas no próprio auto»), whatever happens to the
statement of reasons; or within 10 days of the notification of the record. -/
def tempestiva345 (C : Cal) : Reclamacao345 → Bool
  | .noAuto _ _ => true
  | .separada notificacao entrega =>
    decide (notificacao ≤ entrega ∧ entrega ≤ fimPrazo471 C notificacao 10)

/-- Source: DL 18/2008 [anexo] art. 345 n.º 4 (vigor 1900-01-01), with art. 471 n.º 1 d). The
statement of reasons counts if delivered within 15 days, counted from the signature. -/
def exposicaoAtendivel (C : Cal) (assinatura exposicao : Nat) : Bool :=
  decide (assinatura ≤ exposicao ∧ exposicao ≤ fimPrazo471 C assinatura 15)

/-- Source: DL 18/2008 [anexo] art. 345 n.º 5 (vigor 1900-01-01). Day on which the claim was made.
By the reading chosen, the owner can answer it from then on, even if his period is counted from
the later statement of reasons. -/
def inicioReclamacao345 : Reclamacao345 → Nat
  | .noAuto assinatura _ => assinatura
  | .separada _ entrega => entrega

/-- Source: DL 18/2008 [anexo] art. 345 n.º 5 (vigor 1900-01-01), with art. 471 n.º 1 d). Last day
for the owner to decide and notify: 15 days from the signature of the record, or from the delivery
of the claim or of the statement of reasons, if there is one in time. -/
def fimDecisao345 (C : Cal) : Reclamacao345 → Nat
  | .noAuto assinatura none => fimPrazo471 C assinatura 15
  | .noAuto assinatura (some exposicao) =>
    if exposicaoAtendivel C assinatura exposicao then fimPrazo471 C exposicao 15
    else fimPrazo471 C assinatura 15
  | .separada _ entrega => fimPrazo471 C entrega 15

/-- Source: DL 18/2008 [anexo] art. 345 n.º 5 (vigor 1900-01-01). State of a timely claim on day
`d`; silence grants the claim or accepts the reservation. -/
def decisao345 (C : Cal) (r : Reclamacao345) (resposta : Option (Nat × Comunicacao)) (d : Nat) :
    Option Resultado :=
  if tempestiva345 C r then
    some (comSilencio (inicioReclamacao345 r) (fimDecisao345 C r) resposta d)
  else none

/-- A late statement of reasons changes nothing: the claim made in the record goes on as if there
were none. -/
theorem exposicao_tardia_nao_conta (C : Cal) (assinatura exposicao : Nat)
    (h : exposicaoAtendivel C assinatura exposicao = false) (resposta : Option (Nat × Comunicacao))
    (d : Nat) :
    decisao345 C (.noAuto assinatura (some exposicao)) resposta d =
      decisao345 C (.noAuto assinatura none) resposta d := by
  simp [decisao345, tempestiva345, fimDecisao345, inicioReclamacao345, h]

/-- Source: DL 18/2008 [anexo] art. 345 n.ºs 2, 6 (vigor 1900-01-01). Regular record: in writing, signed by the owner's representative, a duplicate given to the contractor, and signed by the contractor or, if he
refuses, with the refusal and its reason noted and two witnesses. -/
def autoRegular (escrito assinadoDono duplicadoEntregue assinadoEmpreiteiro mencaoRecusaERazao : Bool) (testemunhas : Nat) : Bool :=
  escrito && assinadoDono && duplicadoEntregue && (assinadoEmpreiteiro || (mencaoRecusaERazao && decide (2 ≤ testemunhas)))

/-- Source: DL 18/2008 [anexo] art. 345 n.º 7 (vigor 1900-01-01). The missing record of an act that needed one can be held against the contractor unless the omission is unjustified and imputable to the owner. -/
def omissaoOponivel (justificada imputavelAoDono : Bool) : Bool := justificada || !imputavelAoDono

/-! ## Art. 353 — reinforcement of the security -/

/-- Source: DL 18/2008 [anexo] art. 353 n.ºs 1, 2 (vigor 1900-01-01). Deduction from a partial payment, in units of 10⁻⁵ cent (`scaled`): 5 %, or the lower rate set in the contract (a higher one has no effect);
nothing if the contract waives it or it is replaced by State securities, bank guarantee on first demand or surety insurance. -/
def deducaoReforco (pagamento : Cents) (taxaContratual : Option Rate) (dispensada substituida : Bool) : Int :=
  if dispensada || substituida then 0
  else scaled pagamento (match taxaContratual with
    | some t => min t 5000
    | none => 5000)

/-! ## Art. 354 — rebalancing for higher costs caused by the owner -/

/-- Source: DL 18/2008 [anexo] art. 354 n.º 1 (vigor 2018-01-01). Right to financial rebalancing: the owner did or caused something that made the works harder and their costs higher. -/
def direitoReposicao (factoDoDono maiorDificuldade agravamentoEncargos : Bool) : Bool :=
  factoDoDono && maiorDificuldade && agravamentoEncargos

/-- Trigger of the 30 days. -/
inductive Leitura354 | evento | conhecimento
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 354 n.ºs 2, 3 (vigor 2018-01-01), with art. 471 n.º 1 d). The
claim (a written request with grounds and evidence) of day `reclamacao` avoids the lapse of the
right: not before the event, and within 30 days of it or of its knowledge by the contractor. -/
def reclamacaoATempo (C : Cal) (l : Leitura354) (evento conhecimento reclamacao : Nat) : Bool :=
  decide (evento ≤ reclamacao) && match l with
  | .evento => decide (reclamacao ≤ fimPrazo471 C evento 30)
  | .conhecimento => decide (reclamacao ≤ fimPrazo471 C conhecimento 30)

/-- The readings differ exactly for claims made after the 30 days from the event and within the 30
days from its knowledge. -/
theorem leituras354 (C : Cal) (e k r : Nat) (hk : e ≤ k) :
    reclamacaoATempo C .evento e k r ≠ reclamacaoATempo C .conhecimento e k r ↔
      fimPrazo471 C e 30 < r ∧ r ≤ fimPrazo471 C k 30 := by
  have hge := fimPrazo471_ge C e 30
  have hm := fimPrazo471_mono C (Nat.add_le_add_right hk 30)
  by_cases h0 : e ≤ r <;> by_cases h1 : r ≤ fimPrazo471 C e 30 <;>
    by_cases h2 : r ≤ fimPrazo471 C k 30 <;> simp [reclamacaoATempo, h0, h1, h2] <;> omega

/-- Source: DL 18/2008 [anexo] art. 354 n.º 4 (vigor 2018-01-01), with art. 471 n.º 1 d). Last day
for the owner to decide: 90 days, plus the extension he decided if further steps were needed. -/
def fimDecisao354 (C : Cal) (reclamacao : Nat) (diligenciasNecessarias : Bool) (prorrogacao : Nat) :
    Nat :=
  fimPrazo471 C reclamacao (90 + if diligenciasNecessarias then prorrogacao else 0)

/-- Source: DL 18/2008 [anexo] art. 354 n.º 5 (vigor 2018-01-01). Recourse to the administrative courts on day `d`: against the decision, or against its absence once the period is over. Silence does not grant the claim here,
unlike in arts. 345, 361 and 373. -/
def impugnavel354 (decisao : Option Nat) (fim d : Nat) : Bool :=
  match decisao with
  | some x => decide (x ≤ d) || decide (fim < d)
  | none => decide (fim < d)

/-! ## Art. 359 — handing over the site -/

inductive Consignacao
  | total | primeiraParcial | parcialSeguinte
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 359 n.º 1 (vigor 1900-01-01), with art. 471 n.º 1 d). Last day
to complete the handover: the one agreed; otherwise 30 days after the conclusion of the contract for
a total or first partial handover, and for the others as soon as the owner has access to the land
and may hand it to others. -/
def prazoConsignacao (C : Cal) (c : Consignacao) (estipulado : Option Nat)
    (celebracao acessoAosPredios : Nat) : Nat :=
  match estipulado with
  | some d => d
  | none => match c with
    | .parcialSeguinte => acessoAosPredios
    | _ => fimPrazo471 C celebracao 30

/-- Source: DL 18/2008 [anexo] art. 359 n.º 2 (vigor 1900-01-01). Number of records: one for a total handover, one per partial handover. -/
def autosConsignacao (parciais : Option Nat) : Nat := parciais.getD 1

/-- What happened at a call to sign the record. `justificada`: the owner accepted the justification of the absence. -/
inductive Chamada
  | aindaNaoFeita | compareceu
  | faltou (justificada : Bool)
  deriving DecidableEq, Repr

inductive ConsequenciaFalta
  | nenhuma | novaNotificacao | podeResolver
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 359 n.º 3 (vigor 1900-01-01). The contractor does not attend to sign the record: he is notified of another date and time. Under art. 405 n.º 1 b) the owner may
terminate once he misses the second call too, both absences without an accepted justification. -/
def faltaConsignacao (primeira segunda : Chamada) : ConsequenciaFalta :=
  match primeira, segunda with
  | .faltou _, .aindaNaoFeita => .novaNotificacao
  | .faltou false, .faltou false => .podeResolver
  | .faltou _, .faltou _ => .novaNotificacao
  | _, _ => .nenhuma

/-! ## Art. 361 — work plan -/

/-- Source: DL 18/2008 [anexo] art. 361 n.ºs 3, 4 (vigor 2021-06-20). Adjustment of the contract's work plan to the owner's final handover plan: no change of price nor of the total period, and changes of partial deadlines only as strictly
necessary for that adaptation. -/
def ajustamentoAdmissivel (haPlanoFinalConsignacao alteraPreco alteraPrazoExecucao alteraPrazosParciais estritamenteNecessario : Bool) :
    Bool :=
  haPlanoFinalConsignacao && !alteraPreco && !alteraPrazoExecucao && (!alteraPrazosParciais || estritamenteNecessario)

/-- Source: DL 18/2008 [anexo] art. 361 n.ºs 5, 7 (vigor 2021-06-20), with art. 471 n.º 1 d).
Approval by the owner within five days of the contractor's notification; silence is acceptance. The
plan is accepted or refused as a whole, so there is no partial result. -/
def aprovacaoPlano (C : Cal) (notificacao : Nat) (resposta : Option (Nat × Comunicacao)) (d : Nat) :
    Resultado :=
  comSilencio notificacao (fimPrazo471 C notificacao 5) resposta d

/-- Notified on Monday 2027-01-11: the fifth day is a Saturday and the period ends on Monday 18. A
refusal on that day is in time, and one of day 19 comes after the silence has accepted the plan. -/
theorem recusa_do_plano_na_segunda_feira :
    let notificacao := (⟨2027, 1, 11⟩ : Date).toDays
    let segunda := (⟨2027, 1, 18⟩ : Date).toDays
    fimPrazo471 Law.Prazos.pt notificacao 5 = segunda ∧
    aprovacaoPlano Law.Prazos.pt notificacao (some (segunda, .recusa)) segunda = .recusado ∧
    aprovacaoPlano Law.Prazos.pt notificacao (some (segunda + 1, .recusa)) (segunda + 1) =
      .aceite := by
  decide +kernel

/-- An answer given before the plan was notified does not refuse it. -/
theorem resposta_antes_do_plano_nao_conta (C : Cal) (n dia d : Nat) (c : Comunicacao)
    (h : dia < n) : aprovacaoPlano C n (some (dia, c)) d = aprovacaoPlano C n none d := by
  simp [aprovacaoPlano, comSilencio, Nat.not_le.mpr h]

/-- Source: DL 18/2008 [anexo] art. 361 n.º 6 (vigor 2021-06-20). The adjustment is finished in time: before the day on which the total or first partial handover is completed. -/
def ajustamentoATempo (conclusaoAjustamento conclusaoConsignacao : Nat) : Bool :=
  decide (conclusaoAjustamento < conclusaoConsignacao)

/-! ## Art. 366 — suspension by the contractor -/

/-- Source: DL 18/2008 [anexo] art. 366 n.º 1 (vigor 1900-01-01). Free suspension: works of one year or more (`inicio` to `fim`), once in each year, at most 10 days in a row, no express opposition by the owner, and partial and final deadlines not
endangered. -/
def suspensaoAnual (inicio fim : Date) (jaSuspendeuNesseAno : Bool) (dias : Nat) (oposicaoExpressa prazosComprometidos : Bool) : Bool :=
  decide (addMonths inicio 12 ≤ fim) && !jaSuspendeuNesseAno && decide (dias ≤ 10) && !oposicaoExpressa && !prazosComprometidos

inductive MotivoSuspensao
  | anual | faltaDeSeguranca | faltaDePagamento | outroLegalOuContratual
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 366 n.º 2 (vigor 1900-01-01). Extra costs that this article puts on the contractor: those of the yearly suspension of n.º 1. -/
def encargosDoEmpreiteiro (m : MotivoSuspensao) (encargos : Nat) : Nat :=
  match m with
  | .anual => encargos
  | _ => 0

/-- Source: DL 18/2008 [anexo] art. 366 n.ºs 4, 6 (vigor 1900-01-01), with art. 471 n.º 1 d).
Regular communication: at once after the event, with the ground and the facts, in writing; or oral
in an emergency incompatible with prior writing, then put in writing within the next five days. -/
def comunicacaoRegular (C : Cal) (imediata comFundamentoEFactos escrita urgenciaIncompativel : Bool)
    (comunicacao : Nat) (formalizacao : Option Nat) : Bool :=
  imediata && comFundamentoEFactos &&
    (escrita || (urgenciaIncompativel && match formalizacao with
      | some dia => decide (comunicacao ≤ dia ∧ dia ≤ fimPrazo471 C comunicacao 5)
      | none => false))

/-- Source: DL 18/2008 [anexo] art. 366 n.ºs 3 b), 4, 5 (vigor 1900-01-01), with art. 471 n.º 1 d).
Suspension for non-payment: communicated once a month has passed since the due date, at least 15
days before (a minimum, not transferred), with the works kept in normal progress, and unpaid at the
end of those 15 days, transferred for the payment. -/
def suspensaoPorFaltaDePagamento (C : Cal) (vencimento : Date) (comunicacao suspensao : Nat)
    (planoAssegurado : Bool) (pagamento : Option Nat) : Bool :=
  decide ((addMonths vencimento 1).toDays < comunicacao) &&
    decide (comunicacao + 15 ≤ suspensao) && planoAssegurado &&
    match pagamento with
    | some dia => decide (fimPrazo471 C comunicacao 15 < dia)
    | none => true

/-- Source: DL 18/2008 [anexo] art. 366 n.º 3 a) (vigor 1900-01-01). Lack of safety conditions: suspension as soon as it is regularly communicated, with no minimum notice. -/
def suspensaoPorSeguranca (faltaCondicoes comunicada : Bool) : Bool := faltaCondicoes && comunicada

/-- One month is at least 28 days. -/
theorem um_mes_ge_28 (v : Date) (hy0 : 1 ≤ v.y) (hm : 1 ≤ v.m ∧ v.m ≤ 12) (hd : 1 ≤ v.d ∧ v.d ≤ daysInMonth v.y v.m) :
    v.toDays + 28 ≤ (addMonths v 1).toDays := by
  obtain ⟨y, m, d⟩ := v
  simp only at hy0 hm hd
  have hl : isLeap y = true ↔ (y % 4 = 0 ∧ y % 100 ≠ 0) ∨ y % 400 = 0 := by simp [isLeap]
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by omega
  rcases this with h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;>
    by_cases hy : isLeap y = true <;> simp [addMonths, toDays, daysInMonth, hy] at hd ⊢ <;>
    (try rw [hl] at hy) <;> omega

/-- A debt over a quarter of the price: termination declared the day after it falls due takes effect
30 days later, or on the next working day, before any suspension for non-payment under art. 366.
`ha`: the service opens on some of the 13 days from that end. -/
theorem resolver_antes_de_suspender (C : Cal) (v : Date) (hy0 : 1 ≤ v.y) (hm : 1 ≤ v.m ∧ v.m ≤ 12)
    (hd : 1 ≤ v.d ∧ v.d ≤ daysInMonth v.y v.m) (divida preco : Nat)
    (h : 25 * preco < 100 * divida) (c s : Nat) (pl : Bool) (pag : Option Nat)
    (hs : suspensaoPorFaltaDePagamento C v c s pl pag = true) (aberto : Nat)
    (ha : v.toDays + 31 ≤ aberto ∧ aberto < v.toDays + 44 ∧ C.opn aberto = true) :
    incumprimentoPecuniario v divida preco (v.toDays + 1) = true ∧
      ∃ efeito, efeitoDeclaracao C (v.toDays + 1) none = some efeito ∧ efeito < s := by
  have h28 := um_mes_ge_28 v hy0 hm hd
  have hf := fimPrazo471_le_of_open C (v.toDays + 1) 30 aberto (by omega) ha.2.2
  simp only [suspensaoPorFaltaDePagamento, Bool.and_eq_true, decide_eq_true_eq] at hs
  refine ⟨?_, _, rfl, by omega⟩
  have : 0 < divida := by omega
  simp [incumprimentoPecuniario, this, h]

/-! ## Art. 372 — refusal of complementary works -/

/-- Source: DL 18/2008 [anexo] art. 372 n.º 1 (vigor 2026-10-01), with art. 471 n.º 1 d). Admissible
claim against the order: reasoned, within 10 days of its receipt, on a ground of art. 371 n.º 4 (the
contractor is not obliged) or because the conditions of art. 312 n.º 1 c) are not met. -/
def reclamacaoOrdem (C : Cal) (fundamentada naoObrigado371n4 faltam312n1c : Bool)
    (ordem reclamacao : Nat) : Bool :=
  fundamentada && (naoObrigado371n4 || faltam312n1c) &&
    decide (ordem ≤ reclamacao ∧ reclamacao ≤ fimPrazo471 C ordem 10)

/-- Source: DL 18/2008 [anexo] art. 372 n.º 2 (vigor 2026-10-01), with art. 471 n.º 1 d). Last day
for the owner to examine the claim. The article gives silence no effect. -/
def fimApreciacao372 (C : Cal) (recepcaoReclamacao : Nat) : Nat :=
  fimPrazo471 C recepcaoReclamacao 10

/-- What the owner may do. -/
inductive Reacao372
  /-- a) call on the contractor to execute, notified on one day for another -/
  | notificarParaExecutar (notificacao inicio : Nat)
  /-- b) execute directly or through a third party (art. 325 n.ºs 2 to 4) -/
  | executarPorOutrem
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 372 n.º 3 (vigor 2026-10-01). When the owner finds the refusal unjustified: a) with at least five days' notice; b) only if the contractor has stated peremptorily that he will not execute the works. -/
def reacaoAdmissivel (recusaInjustificada intencaoPerentoria : Bool) : Reacao372 → Bool
  | .notificarParaExecutar n i => recusaInjustificada && decide (n + 5 ≤ i)
  | .executarPorOutrem => recusaInjustificada && intencaoPerentoria

/-- Second step, when the contractor called under n.º 3 a) does not start. -/
inductive Reacao372n4
  | sancaoCompulsoria | executarPorOutrem
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 372 n.º 4 (vigor 2026-10-01). Both reactions are open if the contractor, notified under n.º 3 a), does not start; here a peremptory refusal is not needed. Termination stays possible. -/
def segundaReacaoAdmissivel (notificadoN3a iniciou : Bool) : Reacao372n4 → Bool
  | _ => notificadoN3a && !iniciou

/-- Source: DL 18/2008 [anexo] art. 372 n.º 4 a) (vigor 2026-10-01). Compulsory penalty for `dias` days of delay, in thousandths of a cent: 1 ‰ of the contract price a day, or the higher rate (in ‰) set in the contract. -/
def sancaoCompulsoria (precoContratual dias : Nat) (taxaContratual : Option Nat) : Nat :=
  max 1 (taxaContratual.getD 1) * precoContratual * dias

/-- At the statutory rate the 20 % limit of art. 329 n.º 2 is passed after day 200. -/
theorem sancao_dentro_do_limite (p dias : Nat) (hp : 0 < p) :
    100 * sancaoCompulsoria p dias none ≤ 20 * (1000 * p) ↔ dias ≤ 200 := by
  have e1 : 100 * sancaoCompulsoria p dias none = p * (100 * dias) := by
    simp [sancaoCompulsoria, Nat.mul_left_comm]
  have e2 : 20 * (1000 * p) = p * 20000 := by omega
  rw [e1, e2, Nat.mul_le_mul_left_iff hp]; omega

/-! ## Art. 373 — price and period of complementary works -/

inductive RegimePreco
  /-- contract price and partial deadlines of the work plan for that kind of works -/
  | contratual
  /-- proposal by the contractor -/
  | proposta
  /-- as the contract stipulates -/
  | estipulado
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 373 n.ºs 1, 3 (vigor 2026-10-01). How price and period are fixed: by the contract's own stipulation; otherwise at contract terms for works of a kind already provided for and under similar conditions; otherwise by proposal. In
design-and-build contracts always by proposal. -/
def regimePreco (haEstipulacao concecaoConstrucao mesmaEspecie condicoesSemelhantes : Bool) : RegimePreco :=
  if haEstipulacao then .estipulado
  else if concecaoConstrucao then .proposta
  else if mesmaEspecie && condicoesSemelhantes then .contratual
  else .proposta

/-- Source: DL 18/2008 [anexo] art. 373 n.ºs 2, 3 (vigor 2026-10-01), with art. 471 n.º 1 d). Last
day for the contractor's proposal: 15 days from receipt of the request. Outside design-and-build the
request must come with the design elements needed, otherwise the period does not run (`none`). -/
def prazoProposta373 (C : Cal) (concecaoConstrucao elementosDeProjeto : Bool) (pedido : Nat) :
    Option Nat :=
  if concecaoConstrucao || elementosDeProjeto then some (fimPrazo471 C pedido 15) else none

/-- Source: DL 18/2008 [anexo] art. 373 n.ºs 3, 4 (vigor 2026-10-01). Complete design-and-build proposal: price and period of the design elements and, separately, those of the construction works when there are any; the latter may come later, with the design
elements, if giving them now is manifestly unreasonable. -/
def propostaConcecaoCompleta (incluiProjeto haObra incluiObraDiscriminada manifestamenteIrrazoavel : Bool) : Bool :=
  incluiProjeto && (!haObra || incluiObraDiscriminada || manifestamenteIrrazoavel)

/-- Source: DL 18/2008 [anexo] art. 373 n.ºs 5, 6 (vigor 2026-10-01), with art. 471 n.º 1 d). State
of the contractor's proposal: the owner has 15 days, counted from its presentation; with no
communication in that time it is accepted. -/
def propostaTrabalhos (C : Cal) (apresentacao : Nat) (resposta : Option (Nat × Comunicacao))
    (d : Nat) : Resultado :=
  comSilencio apresentacao (fimPrazo471 C apresentacao 15) resposta d

/-- Owner's answer to the proposal of n.º 5. -/
inductive RespostaDono
  | silencio | aceita | recusaSimples | contraproposta (preco : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 373 n.ºs 5, 6, 7 (vigor 2026-10-01). Price at which the works are paid: the one agreed or fixed by a court or arbitral tribunal (`fixado`); before that, the proposal if accepted expressly or by silence, or the owner's
counter-proposal. `none`: the article gives no price. -/
def precoAplicavel (proposta : Nat) (r : RespostaDono) (fixado : Option Nat) : Option Nat :=
  match fixado with
  | some p => some p
  | none => match r with
    | .silencio | .aceita => some proposta
    | .contraproposta c => some c
    | .recusaSimples => none

/-- Source: DL 18/2008 [anexo] art. 373 n.º 7 (vigor 2026-10-01). Correction once the price is agreed or fixed: the difference to what was paid at the counter-proposal, plus default interest. -/
def correcao373 (precoFinal pagoPelaContraproposta juros : Int) : Int := precoFinal - pagoPelaContraproposta + juros

/-- If the counter-proposal is optional, a refusal without one is the only answer that leaves the
works without an interim price while there is no agreement. -/
theorem sem_base_de_pagamento (proposta : Nat) (r : RespostaDono) (fixado : Option Nat) :
    precoAplicavel proposta r fixado = none ↔ r = .recusaSimples ∧ fixado = none := by
  cases fixado <;> cases r <;> simp [precoAplicavel]

/-! ## Art. 378 — who pays for complementary works -/

/-- When the error or omission could be required to be detected. -/
inductive Detecao
  /-- in the award procedure (art. 50); `identificadoNaoAceite`: an interested party pointed it out and the owner did not expressly accept it -/
  | naFormacao (identificadoNaoAceite : Bool)
  /-- only once the site was handed over: day of the total or first partial handover, day of the contractor's claim -/
  | naConsignacao (consignacao : Nat) (reclamacao : Option Nat)
  /-- neither: day from which detection could be required, day of identification by the contractor -/
  | naExecucao (exigivelDesde : Nat) (identificacao : Option Nat)

structure TrabalhoComplementar where
  ordenadoPeloDono : Bool
  /-- meant to make good errors and omissions -/
  supreErrosOmissoes : Bool
  /-- the contractor had to prepare the execution design, and the errors are in it -/
  erroDoProjetoDoEmpreiteiro : Bool
  /-- those errors were induced by elements prepared or supplied by the owner -/
  induzidoPeloDono : Bool
  detecao : Detecao

/-- Done by the given last day. -/
def dentroDoPrazo (x : Option Nat) (fim : Nat) : Bool :=
  match x with
  | some d => decide (d ≤ fim)
  | none => false

/-- Source: DL 18/2008 [anexo] art. 378 n.ºs 3, 4, 5 (vigor 2021-06-20), with art. 471 n.º 1 d).
Percentage borne by the contractor for errors detected late: half if required in the award
procedure (unless pointed out and not accepted), if not claimed by the end of the 60 days from the
handover, or if not identified within 30 days of the day it could be required (in both, earlier is
no worse). -/
def quotaPorDetecao (C : Cal) : Detecao → Nat
  | .naFormacao identificadoNaoAceite => if identificadoNaoAceite then 0 else 50
  | .naConsignacao consignacao reclamacao =>
    if dentroDoPrazo reclamacao (fimPrazo471 C consignacao 60) then 0 else 50
  | .naExecucao exigivelDesde identificacao =>
    if dentroDoPrazo identificacao (fimPrazo471 C exigivelDesde 30) then 0 else 50

/-- A claim made ten days before the handover: the contractor bears nothing. Without a claim,
half. -/
example (C : Cal) :
    quotaPorDetecao C (.naConsignacao 110 (some 100)) = 0 ∧
    quotaPorDetecao C (.naConsignacao 110 none) = 50 := by
  have h : 100 ≤ fimPrazo471 C 110 60 :=
    Nat.le_trans (by decide) (fimPrazo471_ge C 110 60)
  simp [quotaPorDetecao, dentroDoPrazo, h]

/-- Source: DL 18/2008 [anexo] art. 378 n.ºs 2, 3, 4, 5 (vigor 2021-06-20). Percentage borne by the
contractor: all for errors of his own execution design, unless induced by the owner's elements;
otherwise as in `quotaPorDetecao`; nothing for works that do not make good errors or omissions. -/
def quotaEmpreiteiro (C : Cal) (t : TrabalhoComplementar) : Nat :=
  if !t.supreErrosOmissoes then 0
  else if t.erroDoProjetoDoEmpreiteiro && !t.induzidoPeloDono then 100
  else quotaPorDetecao C t.detecao

/-- Source: DL 18/2008 [anexo] art. 378 n.º 1 (vigor 2021-06-20). Percentage paid by the owner for
works he ordered: what the contractor does not bear. -/
def quotaDono (C : Cal) (t : TrabalhoComplementar) : Nat :=
  if t.ordenadoPeloDono then 100 - quotaEmpreiteiro C t else 0

/-- Source: DL 18/2008 [anexo] art. 378 n.º 6 (vigor 2021-06-20). Errors due to breach of design
duties owed to the owner by third parties: the contractor is subrogated up to the amount he bears
under n.ºs 3 to 5 (numerator, to be divided by 100). What he bears under n.º 2 gives no subrogation.
-/
def limiteSubRogacaoNum (C : Cal) (t : TrabalhoComplementar) (valor : Nat) : Nat :=
  if t.supreErrosOmissoes && !(t.erroDoProjetoDoEmpreiteiro && !t.induzidoPeloDono) then
    valor * quotaPorDetecao C t.detecao
  else 0

/-- Source: DL 18/2008 [anexo] art. 378 n.º 7 (vigor 2021-06-20). Liability of those third parties: when it rests on the contract, at most three times their fees, unless there was intent or gross negligence. -/
def responsabilidadeTerceiro (dano honorarios : Nat) (tituloContratual doloOuNegligenciaGrosseira : Bool) : Nat :=
  if tituloContratual && !doloOuNegligenciaGrosseira then min dano (3 * honorarios) else dano

/-- The contractor never bears more than half unless the error is in his own design and was not induced by the owner. -/
theorem quota_acima_de_metade (C : Cal) (t : TrabalhoComplementar) (h : 50 < quotaEmpreiteiro C t) :
    t.erroDoProjetoDoEmpreiteiro = true ∧ t.induzidoPeloDono = false := by
  have hq : quotaPorDetecao C t.detecao ≤ 50 := by
    cases t.detecao <;> simp only [quotaPorDetecao] <;> split <;> omega
  unfold quotaEmpreiteiro at h
  cases h1 : t.supreErrosOmissoes <;> cases h2 : t.erroDoProjetoDoEmpreiteiro <;>
    cases h3 : t.induzidoPeloDono <;> simp [h1, h2, h3] at h ⊢ <;> omega

end Law.Acts.DL_18_2008.P005
