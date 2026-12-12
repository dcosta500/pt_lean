import Law.Common

/-!
# Código dos Contratos Públicos (DL 18/2008, anexo): performance of works, concession, rental and supply contracts;
# exclusion penalty, destination of coimas, conciliation

## Articles formalized
CCP 384 (form and content of the subcontract), 385 and 386 (subcontracting during performance, opposition),
388 and 389 (measurement, running account), 394 (inspection and tacit reception), 397 (warranty), 399, 401, 402
(final account and final report), 404 (deviation from the work plan), 405 and 406 (termination), 410 (concession term),
419-A (workers of the concession), 421 (sequestro), 422 (resgate), 436 (rental), 440, 444, 448 (supply), 460 (ban on
participating), 462 (destination of coimas), 464-E (conciliation). Nothing in the batch is triaged.

## Modelling choices and readings
* `Dia` is a day number (`Law.Date.toDays`). Deadlines for acts follow CCP 471 n.º 1: the day of the event is not
  counted (a), days are continuous (b), months and years end on the corresponding day or on the last day of the month (c),
  and a term falling on a closed day passes to the next open day (d). The calendar of closed days is the input `fechado`.
  Periods that measure a duration (warranty, sequestro, archive, delay of three months, ban, notice) are not moved to a
  working day: alínea d) is read as made for terms within which an act must be done.
* A date of signature, notification or reception is a `Dia`; an act not done is `none`.
* Matters of judgment ("grave", "adequado", "fundado receio", "justificadamente") are `Bool` inputs.
* CCP 384: lack of written form is treated as nullity too, like a missing element. In n.º 3 ("com um terceiro") the
  subcontractor takes the place that n.º 2 gives to the contractor.
* CCP 386 n.º 1 joins the two grounds with "e". They are read as alternative grounds, because n.º 2 speaks of an
  opposition founded on the limits of CCP 383 alone, and CCP 320 gives the second its own content.
* CCP 385 n.º 3 sends the authorised cases to n.ºs 2 to 5 of CCP 319-A. The time limit and tacit approval of n.ºs 6 to 8
  of that article are not encoded here.
* CCP 389 n.º 3 requires the reserve "no momento da sua assinatura", although CCP 345 n.º 3, to which it refers, also allows
  10 days. The special rule is followed; from CCP 345 only the 15 days for the decision and the value of silence are used.
* CCP 394 n.º 7 presupposes a request by the contractor (its term starts when the term of n.º 5 ends) and, through
  "no caso previsto no número anterior", a failure without justification imputable to the owner.
* CCP 397 n.º 3: a longer contractual period without the required conditions is treated as not written, so the period of
  n.º 2 applies; the text does not state the consequence. N.º 4 has two readings (`garantiaMeses`, `garantiaMesesLiteral`).
* CCP 401 n.º 1: an unreasoned claim is treated as no claim. The account counts as accepted on the last day of the term.
* CCP 405 n.º 1 h) is read with CCP 397 n.ºs 6 and 7: repetition or replacement of the defective part also removes the ground.
* CCP 405 n.º 1 e): the serious harm to the public interest is required in both cases of suspension.
* CCP 421 n.º 2: whether the two listed situations are grounds by themselves, or only examples of the serious breach of
  n.º 1, is an input (`n2Autonomo`).
* CCP 422 n.º 2: only the date of effect of the resgate, not that of the notice, must respect the minimum time of n.º 1.
  N.º 5: the anticipation benefit is deducted from lost profits only, so it cannot reduce the actual damage.
* CCP 440 and 444 n.º 5, 397: periods fixed in years are compared in months.

## Findings
* CCP 462 n.º 1 (`coima_sem_participante`): the 10 % go to "entidades adjudicantes que tenham participado os factos".
  When no such entity reported them, only 90 % of the coima has a destination. Depends on proceedings being possible
  without such a report (CCP 461 n.º 1 gives their opening to the IMPIC, and does not require one).
* CCP 419-A n.ºs 2 and 3 (`substituicao_em_concessao_curta`): n.º 3 exempts replacement contracts only from n.º 1. In a
  concession of one year or less, n.º 2 still requires a term "não inferior ao prazo da concessão", so a worker absent for
  less than that cannot be replaced by a fixed-term contract that also respects Código do Trabalho 140 n.º 1 ("apenas pelo
  período estritamente necessário"). In longer concessions the same contract is allowed. Depends on n.º 2 covering
  replacement contracts, which its words and the contrast with n.º 4 ("n.ºs 1 e 2") support.
* CCP 394 n.º 7 with CCP 397 n.º 1 (`recepcao_tacita_sem_inicio_da_garantia`): the warranty starts "na data da assinatura do
  auto de recepção provisória", but in a tacit reception for lack of inspection there is no such auto, so the text gives
  no starting date (CCP 399 n.º 2, by contrast, counts from the reception). CCP 395 n.º 8 shows that the warranty duty
  survives another tacit reception, so this is a gap about the start, not an absence of warranty. Depends on the
  literal reading of "assinatura do auto".

## Other results (not findings)
* `tacita_mais_de_60_dias`: no tacit reception within 60 days of the contractor's request.
* `atraso_de_um_dia`: for works of less than 40 days, one day of imputable delay in starting is a ground of termination.
* `resolver_antes_da_posse`: a missing modified plan allows termination (CCP 405 n.º 1 f)) at a stage where the administrative
  possession of CCP 404 n.º 3 is not yet available.
* `relatorio_sem_inicio`: after a timely claim, the 10 days of CCP 402 start only if the contractor signs the account.
* `leitura_literal_encurta`: the literal reading of CCP 397 n.º 4 would let a supplier's guarantee shorten a longer
  contractual one.

## Left out
The general grounds of termination and damages that CCP 405, 406, 436 and 448 reserve; the information to foreign lists and
the sanctions of CCP 405 n.ºs 3 and 4; the right to consult the supporting documents (CCP 401 n.º 2); the content of CCP 317, 320, 325, 354 and 383 (inputs); the model of the report (CCP 402 n.º 3); the consumer sales law to which
CCP 444 n.ºs 1 and 4 refer; enforcement procedure of CCP 462 n.º 2.
-/

namespace Law.Acts.DL_18_2008.P006

/-! ## Counting of time (CCP 471 n.º 1) -/

/-- A day number, as given by `Law.Date.toDays`. -/
abbrev Dia := Nat

/-- The same day `n` months later, or the last day of that month if it has no such day (CCP 471 n.º 1 c)). -/
def maisMeses (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  ⟨k / 12, k % 12 + 1, min t.d (Date.daysInMonth (k / 12) (k % 12 + 1))⟩

/-- `maisMeses` on day numbers. -/
def meses (d : Dia) (n : Nat) : Dia := (maisMeses (Date.ofDays d) n).toDays

/-- First open day from `d` on, looking at most `k` days ahead. -/
def proximoAberto (fechado : Dia → Bool) : Nat → Dia → Dia
  | 0, d => d
  | k + 1, d => if fechado d then proximoAberto fechado k (d + 1) else d

/-- Transfer of a term to the next open day (CCP 471 n.º 1 d)); closures longer than a year are not considered. -/
def transfere (fechado : Dia → Bool) (d : Dia) : Dia := proximoAberto fechado 366 d

/-- Last day of a term of `n` days started by an event on day `d`. -/
def limite (fechado : Dia → Bool) (d : Dia) (n : Nat) : Dia := transfere fechado (d + n)

/-- Last day of a term of `n` months started by an event on day `d`. -/
def limiteMeses (fechado : Dia → Bool) (d : Dia) (n : Nat) : Dia := transfere fechado (meses d n)

theorem proximoAberto_ge (f : Dia → Bool) (k : Nat) : ∀ d, d ≤ proximoAberto f k d := by
  induction k with
  | zero => intro d; exact Nat.le_refl d
  | succ k ih =>
    intro d
    unfold proximoAberto
    split
    · exact Nat.le_trans (Nat.le_succ d) (ih (d + 1))
    · exact Nat.le_refl d

theorem limite_ge (f : Dia → Bool) (d n : Nat) : d + n ≤ limite f d n := proximoAberto_ge f 366 (d + n)

example : Date.ofDays (meses (Date.toDays ⟨2026, 12, 31⟩) 2) = ⟨2027, 2, 28⟩ := by decide +kernel

/-! ## CCP 384 to 386: subcontracting of works -/

/-- What the subcontract contains: its form and the elements of CCP 384 n.º 1 a) to f). -/
structure Subcontrato where
  escrito : Bool
  /-- a) parties, their representatives, the title under which they act and the acts that empower them -/
  partesRepresentantesTitulo : Bool
  /-- b) alvarás or certificates of both parties -/
  alvarasOuCertificados : Bool
  objecto : Bool
  preco : Bool
  formaEPrazoDePagamento : Bool
  prazoDeExecucao : Bool

/-- Source: DL 18/2008 [anexo] art. 384 n.º 1 (vigor 2018-01-01). The subcontract is void unless written and complete. -/
def Subcontrato.nulo (s : Subcontrato) : Bool :=
  !(s.escrito && s.partesRepresentantesTitulo && s.alvarasOuCertificados && s.objecto && s.preco &&
    s.formaEPrazoDePagamento && s.prazoDeExecucao)

/-- Contractor with subcontractor, or subcontractor with a third party (CCP 384 n.º 3). -/
inductive Nivel | empreiteiroSubempreiteiro | subempreiteiroTerceiro
  deriving DecidableEq

inductive Interveniente | empreiteiro | subempreiteiro | terceiro
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 384 n.ºs 2 e 3 (vigor 2018-01-01). Who must ensure that n.º 1 is complied with. -/
def garanteConteudo : Nivel → Interveniente
  | .empreiteiroSubempreiteiro => .empreiteiro
  | .subempreiteiroTerceiro => .subempreiteiro

/-- Source: DL 18/2008 [anexo] art. 384 n.ºs 2 e 3 (vigor 2018-01-01). That party is barred from invoking the nullity. -/
def impedidoDeInvocar (n : Nivel) (p : Interveniente) : Bool := decide (p = garanteConteudo n)

/-- Source: DL 18/2008 [anexo] art. 384 n.º 4 (vigor 2018-01-01). Each party to the contract keeps it on file for five years
counted from the conclusion of the works. -/
def deveTerEmArquivo (parteNoContrato : Bool) (conclusaoObras hoje : Dia) : Bool :=
  parteNoContrato && decide (conclusaoObras ≤ hoje) && decide (hoje ≤ meses conclusaoObras 60)

/-- Source: DL 18/2008 [anexo] art. 385 n.ºs 1 e 2 (vigor 1900-01-01). Subcontracting during performance needs the owner's
authorisation only if the work justifies a special technical qualification, it was required of the contractor when
the contract was formed, and the contract expressly says so. -/
def exigeAutorizacao (particularidadesJustificam exigidaNaFormacao clausulaExpressa : Bool) : Bool :=
  particularidadesJustificam && exigidaNaFormacao && clausulaExpressa

/-- Source: DL 18/2008 [anexo] art. 385 n.º 2 (vigor 1900-01-01). Where authorisation is needed, it depends on the technical capacity of the
subcontractor, verified in terms similar to those required of the contractor; otherwise he may subcontract freely. -/
def podeSubcontratar (autorizacaoExigida capacidadeTecnicaVerificada autorizada : Bool) : Bool :=
  !autorizacaoExigida || (capacidadeTecnicaVerificada && autorizada)

/-- The contractor's communication of a subcontract (CCP 385 n.ºs 3 e 4). -/
structure Comunicacao where
  data : Dia
  escrita : Bool
  copiaDoContrato : Bool
  fundamentaDecisao : Bool
  atestaLimites383 : Bool

/-- Source: DL 18/2008 [anexo] art. 385 n.ºs 3 e 4 (vigor 1900-01-01). Where no authorisation is needed, each subcontract is communicated
in writing, with a copy, reasons and attestation of the limits, within five days of its conclusion. -/
def comunicacaoCumprida (fechado : Dia → Bool) (autorizacaoExigida : Bool) (celebracao : Dia) :
    Option Comunicacao → Bool
  | none => autorizacaoExigida
  | some c => autorizacaoExigida || (c.escrita && c.copiaDoContrato && c.fundamentaDecisao && c.atestaLimites383 &&
      decide (c.data ≤ limite fechado celebracao 5))

inductive Reaccao | oposicao | recusaDeAutorizacao
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 386 n.º 1 (vigor 1900-01-01). The owner may always oppose, and may refuse authorisation where it is
required, if the limits of CCP 383 are not observed or on the grounds of CCP 320 (two alternative grounds). -/
def podeReagir (autorizacaoExigida limites383Violados fundamentos320 : Bool) : Reaccao → Bool
  | .oposicao => limites383Violados || fundamentos320
  | .recusaDeAutorizacao => autorizacaoExigida && (limites383Violados || fundamentos320)

/-- Source: DL 18/2008 [anexo] art. 386 n.º 2 (vigor 1900-01-01). Last day to tell the institute (IMPIC), five days from the
opposition or refusal; due only if founded on the limits of CCP 383. -/
def limiteComunicacaoIMPIC (fechado : Dia → Bool) (fundadaNosLimites383 : Bool) (reaccao : Dia) : Option Dia :=
  if fundadaNosLimites383 then some (limite fechado reaccao 5) else none

/-! ## CCP 388 and 389: measurement and running account -/

/-- The 8th day of the month after month `m` of year `a`. -/
def dia8MesSeguinte (a m : Nat) : Dia := (if m = 12 then (⟨a + 1, 1, 8⟩ : Date) else ⟨a, m + 1, 8⟩).toDays

/-- Source: DL 18/2008 [anexo] art. 388 n.º 1 (vigor 1900-01-01). Without a contractual rule the measurement is monthly, and that of
each month must be finished by the 8th of the next. `estipulado` is the date given by the contract. -/
def limiteMedicao (fechado : Dia → Bool) (estipulado : Option Dia) (ano mes : Nat) : Dia :=
  match estipulado with
  | some d => d
  | none => transfere fechado (dia8MesSeguinte ano mes)

/-- Source: DL 18/2008 [anexo] art. 388 n.ºs 2 e 3 (vigor 1900-01-01). The measurement is made on site, with the contractor's
collaboration, recorded in an auto, with methods and criteria defined in the contract. -/
def medicaoRegular (noLocal colaboracaoEmpreiteiro auto metodosNoContrato : Bool) : Bool :=
  noLocal && colaboracaoEmpreiteiro && auto && metodosNoContrato

/-- What the running account specifies (CCP 389 n.º 1). -/
structure ContaCorrente where
  quantidades : Bool
  precosUnitarios : Bool
  totalCreditado : Bool
  descontos : Bool
  adiantamentos : Bool
  saldo : Bool
  data : Dia

/-- Source: DL 18/2008 [anexo] art. 389 n.º 1 (vigor 1900-01-01). The running account is drawn up within 10 days of the measurement, with
all the listed items. -/
def contaCorrenteRegular (fechado : Dia → Bool) (medicao : Dia) (c : ContaCorrente) : Bool :=
  c.quantidades && c.precosUnitarios && c.totalCreditado && c.descontos && c.adiantamentos && c.saldo &&
    decide (c.data ≤ limite fechado medicao 10)

/-- Source: DL 18/2008 [anexo] art. 389 n.º 2 (vigor 1900-01-01). Verification and signature by the contractor, who keeps a duplicate. -/
def situacaoFormalizada (verificada assinadaPeloEmpreiteiro duplicadoEntregue : Bool) : Bool :=
  verificada && assinadaPeloEmpreiteiro && duplicadoEntregue

/-- Source: DL 18/2008 [anexo] art. 389 n.º 3 (vigor 1900-01-01). A reserve about an error must be made when signing. -/
def reservaAtempada (assinatura : Dia) : Option Dia → Bool
  | none => false
  | some r => decide (r = assinatura)

/-- Source: DL 18/2008 [anexo] art. 389 n.º 3 (vigor 1900-01-01), by reference to CCP 345 n.º 5. A timely reserve is accepted by silence if
the owner's decision is not notified within 15 days of `inicio` (signature, or the later written statement of reasons). -/
def reservaAceitePorSilencio (fechado : Dia → Bool) (assinatura : Dia) (reserva : Option Dia) (inicio : Dia)
    (decisaoNotificada : Option Dia) (hoje : Dia) : Bool :=
  reservaAtempada assinatura reserva && decide (limite fechado inicio 15 < hoje) &&
    match decisaoNotificada with
    | none => true
    | some d => decide (limite fechado inicio 15 < d)

/-! ## CCP 394: inspection for provisional reception -/

/-- Source: DL 18/2008 [anexo] art. 394 n.ºs 1 e 2 (vigor 2009-10-07). Provisional reception depends on an inspection made once the work
is finished, in whole or in part, at the contractor's request or on the owner's initiative. -/
def vistoriaTemLugar (concluidaNoTodoOuEmParte solicitadaPeloEmpreiteiro iniciativaDoDono : Bool) : Bool :=
  concluidaNoTodoOuEmParte && (solicitadaPeloEmpreiteiro || iniciativaDoDono)

/-- Source: DL 18/2008 [anexo] art. 394 n.º 2 (vigor 2009-10-07). Matters the inspection verifies, "designadamente": full
performance of the contractor's duties, and execution of the construction waste plan. -/
def vistoriaFavoravel (obrigacoesCumpridas planoResiduosExecutado : Bool) : Bool :=
  obrigacoesCumpridas && planoResiduosExecutado

/-- Source: DL 18/2008 [anexo] art. 394 n.º 3 (vigor 2009-10-07). Written notice to attend, at least five days ahead. -/
def convocacaoValida (escrita : Bool) (convocacao vistoria : Dia) : Bool :=
  escrita && decide (convocacao + 5 ≤ vistoria)

inductive Andamento
  | comEmpreiteiro
  /-- two witnesses take part and sign, and the auto is at once notified to the contractor (n.ºs 3 e 4) -/
  | comDuasTestemunhasENotificacao
  /-- justified absence: n.º 3 does not allow the inspection without him -/
  | naoSemEmpreiteiro
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 394 n.ºs 3 e 4 (vigor 2009-10-07). How the inspection proceeds after a valid notice. -/
def andamentoVistoria (compareceu justificouFalta : Bool) : Andamento :=
  if compareceu then .comEmpreiteiro
  else if justificouFalta then .naoSemEmpreiteiro
  else .comDuasTestemunhasENotificacao

/-- Source: DL 18/2008 [anexo] art. 394 n.º 5 (vigor 2009-10-07). Inspection within 30 days of receiving the contractor's request. -/
def limiteVistoria (fechado : Dia → Bool) (pedidoRecebido : Dia) : Dia := limite fechado pedidoRecebido 30

/-- Source: DL 18/2008 [anexo] art. 394 n.º 7 (vigor 2009-10-07). A further 30 days from the end of the term of n.º 5. -/
def limiteRecepcaoTacita (fechado : Dia → Bool) (pedidoRecebido : Dia) : Dia :=
  limite fechado (limiteVistoria fechado pedidoRecebido) 30

/-- The inspection was held by day `l`. -/
def feitaAte (l : Dia) : Option Dia → Bool
  | none => false
  | some v => decide (v ≤ l)

/-- Source: DL 18/2008 [anexo] art. 394 n.º 6 (vigor 2009-10-07). Failure to hold the requested inspection in time, without justified
reason and imputable to the owner, has the effects of the creditor's default (mora do credor). -/
def moraDoDono (fechado : Dia → Bool) (pedidoRecebido : Dia) (vistoria : Option Dia)
    (imputavelAoDono motivoJustificado : Bool) (hoje : Dia) : Bool :=
  imputavelAoDono && !motivoJustificado && decide (limiteVistoria fechado pedidoRecebido < hoje) &&
    !feitaAte (limiteVistoria fechado pedidoRecebido) vistoria

/-- Source: DL 18/2008 [anexo] art. 394 n.º 7 (vigor 2009-10-07). Tacit reception: the case of n.º 6, and no inspection either in the
30 days after the term of n.º 5. It does not remove the sanctions for a badly executed waste plan. -/
def recebidaTacitamente (fechado : Dia → Bool) (pedidoRecebido : Dia) (vistoria : Option Dia)
    (imputavelAoDono motivoJustificado : Bool) (hoje : Dia) : Bool :=
  moraDoDono fechado pedidoRecebido vistoria imputavelAoDono motivoJustificado hoje &&
    decide (limiteRecepcaoTacita fechado pedidoRecebido < hoje) &&
    !feitaAte (limiteRecepcaoTacita fechado pedidoRecebido) vistoria

/-- Tacit reception never happens within 60 days of the contractor's request, whatever the calendar. -/
theorem tacita_mais_de_60_dias (f : Dia → Bool) (p : Dia) (v : Option Dia) (i m : Bool) (hoje : Dia)
    (h : recebidaTacitamente f p v i m hoje = true) : p + 60 < hoje := by
  simp only [recebidaTacitamente, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 := limite_ge f p 30
  have h2 := limite_ge f (limite f p 30) 30
  have h3 := h.1.2
  simp only [limiteRecepcaoTacita, limiteVistoria] at h3
  exact Nat.lt_of_le_of_lt (Nat.le_trans (Nat.add_le_add_right h1 30) h2) h3

/-! ## CCP 397: warranty of the works -/

inductive Defeito
  | estrutural
  /-- non-structural construction elements or technical installations -/
  | naoEstruturalOuInstalacao
  /-- equipment assigned to the work but separable from it -/
  | equipamentoAutonomizavel
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 397 n.º 2 (vigor 2022-12-02). Warranty in months: 10, 5 and 3 years. -/
def garantiaLegal : Defeito → Nat
  | .estrutural => 120
  | .naoEstruturalOuInstalacao => 60
  | .equipamentoAutonomizavel => 36

/-- A contractual warranty period, in months, for works or for goods. -/
structure Clausula where
  meses : Nat
  submetidoAConcorrencia : Bool
  propostoPeloCocontratante : Bool

/-- Source: DL 18/2008 [anexo] art. 397 n.º 3 (vigor 2022-12-02). The contract may fix another period, but a longer one only if the matter was
open to competition in the caderno de encargos and the contractor proposed it. -/
def clausulaAdmissivel (d : Defeito) (c : Clausula) : Bool :=
  decide (c.meses ≤ garantiaLegal d) || (c.submetidoAConcorrencia && c.propostoPeloCocontratante)

/-- Source: DL 18/2008 [anexo] art. 397 n.ºs 2 e 3 (vigor 2022-12-02). Period resulting from the law and the contract. -/
def garantiaBase (d : Defeito) : Option Clausula → Nat
  | none => garantiaLegal d
  | some c => if clausulaAdmissivel d c then c.meses else garantiaLegal d

/-- Source: DL 18/2008 [anexo] art. 397 n.ºs 2 a 4 (vigor 2022-12-02). For separable equipment, a longer guarantee that the contractor has
from his suppliers binds him; it is compared with the period that results from n.ºs 2 and 3. -/
def garantiaMeses (d : Defeito) (c : Option Clausula) (fornecedor : Option Nat) : Nat :=
  match d, fornecedor with
  | .equipamentoAutonomizavel, some f => if garantiaBase d c < f then f else garantiaBase d c
  | _, _ => garantiaBase d c

/-- Source: DL 18/2008 [anexo] art. 397 n.ºs 2 a 4 (vigor 2022-12-02). Other reading of n.º 4: the supplier's period is compared only with the
3 years of n.º 2 c), and then replaces any contractual period ("é esse o prazo"). -/
def garantiaMesesLiteral (d : Defeito) (c : Option Clausula) (fornecedor : Option Nat) : Nat :=
  match d, fornecedor with
  | .equipamentoAutonomizavel, some f => if garantiaLegal d < f then f else garantiaBase d c
  | _, _ => garantiaBase d c

/-- The literal reading of n.º 4 gives a shorter warranty than the other in exactly two cases: the supplier's guarantee is
above 3 years but below a validly longer contractual one, or it is at most 3 years but above a shorter contractual one. -/
theorem leitura_literal_encurta (c : Option Clausula) (f : Nat) :
    garantiaMesesLiteral .equipamentoAutonomizavel c (some f) < garantiaMeses .equipamentoAutonomizavel c (some f) ↔
      (36 < f ∧ f < garantiaBase .equipamentoAutonomizavel c) ∨
      (garantiaBase .equipamentoAutonomizavel c < f ∧ f ≤ 36) := by
  simp only [garantiaMesesLiteral, garantiaMeses, garantiaLegal]
  split <;> split <;> omega

/-- How the work was provisionally received. -/
inductive Recepcao
  | porAuto (assinatura : Dia)
  | tacita (data : Dia)

def Recepcao.data : Recepcao → Dia
  | .porAuto d => d
  | .tacita d => d

/-- Source: DL 18/2008 [anexo] art. 397 n.º 1 (vigor 2022-12-02). The warranty starts on the day the auto of provisional reception is
signed; for a tacit reception, without auto, the text gives no date. -/
def inicioGarantia : Recepcao → Option Dia
  | .porAuto d => some d
  | .tacita _ => none

/-- Source: DL 18/2008 [anexo] art. 397 n.ºs 1 e 5 (vigor 2022-12-02). The contractor must correct at his own expense the defects (including any
non-conformity with the contract) identified from the start to the end of the warranty; `none` if n.º 1 gives no start. -/
def deveCorrigir (r : Recepcao) (prazoMeses : Nat) (identificado : Dia) : Option Bool :=
  (inicioGarantia r).map fun i => decide (i ≤ identificado) && decide (identificado ≤ meses i prazoMeses)

/-- What happened to a defect identified in the warranty period. -/
structure Correccao where
  susceptivelDeCorreccao : Bool
  corrigido : Bool
  impossivelOuAbusoDeDireito : Bool
  repetidaOuSubstituido : Bool

/-- Source: DL 18/2008 [anexo] art. 397 n.º 6 (vigor 2022-12-02). If the defect cannot be corrected, the owner may demand, without extra cost, the
repetition of the work or new equipment, unless impossible or an abuse of right. -/
def podeExigirRepeticao (c : Correccao) : Bool := !c.susceptivelDeCorreccao && !c.impossivelOuAbusoDeDireito

/-- Source: DL 18/2008 [anexo] art. 397 n.º 7 (vigor 2022-12-02). If the defect is neither corrected nor dealt with under n.º 6, even because
that was impossible or abusive, the owner may demand a lower price and damages, besides the option to terminate. -/
def podeReduzirPreco (c : Correccao) : Bool := !c.corrigido && !c.repetidaOuSubstituido

/-! ## CCP 399 to 402: final account and final report -/

/-- Source: DL 18/2008 [anexo] art. 399 n.ºs 1 e 2 (vigor 1900-01-01). Without a contractual rule, the final account is due two months after the first
ordinary price revision that follows the provisional reception, or after the reception if there is none. -/
def limiteContaFinal (fechado : Dia → Bool) (estipulado : Option Dia) (recepcao : Dia)
    (primeiraRevisaoPosterior : Option Dia) : Dia :=
  match estipulado, primeiraRevisaoPosterior with
  | some d, _ => d
  | none, some r => limiteMeses fechado r 2
  | none, none => limiteMeses fechado recepcao 2

/-- Source: DL 18/2008 [anexo] art. 399 n.º 3 (vigor 1900-01-01). Works and values under a pending claim are settled only when that claim is
finally decided. -/
def podeLiquidar (reclamacaoPendente decididaDefinitivamente : Bool) : Bool :=
  !reclamacaoPendente || decididaDefinitivamente

/-- A tacit reception leaves the warranty of CCP 397 n.º 1 without a starting date, although the final account has one. -/
theorem recepcao_tacita_sem_inicio_da_garantia (f : Dia → Bool) (d : Dia) (prazo identificado : Nat) :
    inicioGarantia (.tacita d) = none ∧ deveCorrigir (.tacita d) prazo identificado = none ∧
      limiteContaFinal f none (Recepcao.tacita d).data none = limiteMeses f d 2 := ⟨rfl, rfl, rfl⟩

/-- Source: DL 18/2008 [anexo] art. 401 n.º 1 (vigor 1900-01-01). The final account is sent to the contractor within 15 days of being drawn up. -/
def limiteEnvioConta (fechado : Dia → Bool) (elaboracao : Dia) : Dia := limite fechado elaboracao 15

/-- Source: DL 18/2008 [anexo] art. 401 n.º 1 (vigor 1900-01-01). The contractor has the same 15 days to sign or to claim. -/
def limiteResposta (fechado : Dia → Bool) (recebida : Dia) : Dia := limite fechado recebida 15

/-- The contractor's reaction to the final account. -/
structure Resposta where
  assinatura : Option Dia
  reclamacao : Option Dia
  fundamentada : Bool

/-- Source: DL 18/2008 [anexo] art. 401 n.º 1 (vigor 1900-01-01). A reasoned claim made in time. -/
def reclamou (fechado : Dia → Bool) (recebida : Dia) (r : Resposta) : Bool :=
  r.fundamentada && feitaAte (limiteResposta fechado recebida) r.reclamacao

/-- Source: DL 18/2008 [anexo] art. 401 n.º 4 (vigor 1900-01-01). Signed or not, the account is accepted when the term ends without a claim;
claims already pending are not affected. -/
def contaAceite (fechado : Dia → Bool) (recebida : Dia) (r : Resposta) (hoje : Dia) : Bool :=
  decide (limiteResposta fechado recebida < hoje) && !reclamou fechado recebida r

/-- Source: DL 18/2008 [anexo] art. 401 n.º 3 (vigor 1900-01-01). The owner decides within 30 days of receiving the claim; the article attaches no
effect to silence. -/
def limiteDecisaoReclamacao (fechado : Dia → Bool) (reclamacaoRecebida : Dia) : Dia :=
  limite fechado reclamacaoRecebida 30

/-- Source: DL 18/2008 [anexo] art. 402 n.º 1 (vigor 1900-01-01). Start of the term for the final report: the signature of the account, or the day it
counts as accepted, whichever exists (the earlier of the two). -/
def inicioPrazoRelatorio (fechado : Dia → Bool) (recebida : Dia) (r : Resposta) : Option Dia :=
  if reclamou fechado recebida r then r.assinatura
  else match r.assinatura with
    | some s => some (min s (limiteResposta fechado recebida))
    | none => some (limiteResposta fechado recebida)

/-- Source: DL 18/2008 [anexo] art. 402 n.º 1 (vigor 1900-01-01). The final report goes to the institute (IMPIC) within 10 days. -/
def limiteRelatorio (fechado : Dia → Bool) (recebida : Dia) (r : Resposta) : Option Dia :=
  (inicioPrazoRelatorio fechado recebida r).map fun i => limite fechado i 10

inductive Remetente | donoDaObra | concessionario
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 402 n.ºs 1 e 2 (vigor 1900-01-01). In works that are part of a concession, the concessionaire prepares and
sends the report. -/
def remetenteRelatorio (integradaEmConcessao : Bool) : Remetente :=
  if integradaEmConcessao then .concessionario else .donoDaObra

/-- After a timely claim, the term of the final report has a start exactly when the contractor signs the account. -/
theorem relatorio_sem_inicio (f : Dia → Bool) (rec : Dia) (r : Resposta) (h : reclamou f rec r = true) :
    limiteRelatorio f rec r = none ↔ r.assinatura = none := by
  simp [limiteRelatorio, inicioPrazoRelatorio, h]

/-! ## CCP 404 and 405: deviation from the plan, termination by the owner -/

/-- Facts about a deviation from the work plan. -/
structure Desvio where
  injustificado : Bool
  poeEmRiscoPrazo : Bool
  /-- day the contractor was notified to present a modified plan, if he was -/
  notificacao : Option Dia
  /-- day the modified plan was presented, and whether the owner found it adequate -/
  planoModificado : Option (Dia × Bool)
  /-- the owner drew up a new plan, with a memorandum on its viability, and notified it -/
  planoDoDonoNotificado : Bool
  novosDesvios : Bool

/-- Source: DL 18/2008 [anexo] art. 404 n.º 1 (vigor 1900-01-01). The owner may demand a modified plan when the deviation, without justification,
endangers the overall or partial time limits. -/
def Desvio.podeNotificar (d : Desvio) : Bool := d.injustificado && d.poeEmRiscoPrazo

/-- Source: DL 18/2008 [anexo] art. 404 n.º 1 (vigor 1900-01-01). The contractor presented an adequate plan within 10 days. -/
def Desvio.planoAdequado (fechado : Dia → Bool) (d : Desvio) : Bool :=
  match d.notificacao, d.planoModificado with
  | some n, some (p, adequado) => adequado && decide (p ≤ limite fechado n 10)
  | _, _ => false

/-- Source: DL 18/2008 [anexo] art. 404 n.º 2 (vigor 1900-01-01). After that notice, no adequate plan was presented: either the 10 days are over, or
the plan presented was not adequate. The owner may then draw up a plan. -/
def Desvio.semPlanoAdequado (fechado : Dia → Bool) (d : Desvio) (hoje : Dia) : Bool :=
  d.podeNotificar && !d.planoAdequado fechado &&
    match d.notificacao, d.planoModificado with
    | some n, none => decide (limite fechado n 10 < hoje)
    | some _, some (p, _) => decide (p ≤ hoje)
    | none, _ => false

/-- Source: DL 18/2008 [anexo] art. 404 n.º 3 (vigor 1900-01-01). On new deviations from the contractor's modified plan or from the owner's plan, the
owner may take administrative possession and execute the work, himself or through a third party. -/
def Desvio.podeTomarPosse (fechado : Dia → Bool) (d : Desvio) (hoje : Dia) : Bool :=
  d.novosDesvios && (d.planoAdequado fechado || (d.semPlanoAdequado fechado hoje && d.planoDoDonoNotificado))

/-- Source: DL 18/2008 [anexo] art. 404 n.º 4 (vigor 1900-01-01). In any case the contractor answers to the owner and to third parties for the harm
caused by an unjustified deviation. -/
def Desvio.responsavelPorDanos (d : Desvio) (danos : Bool) : Bool := d.injustificado && danos

/-- Facts for each ground of termination by the owner (CCP 405 n.º 1). -/
inductive FundamentoDono
  /-- a) breach of the law on safety, hygiene and health at work -/
  | segurancaNoTrabalho (grave reiterado : Bool)
  /-- b) absence from the consignação and, after a second notice, again; with or without an accepted justification -/
  | faltaConsignacao (primeiraFalta primeiraJustificada segundaNotificacao segundaFalta segundaJustificada : Bool)
  /-- c) delay in starting the works, and time for the execution of the work, in days -/
  | atrasoInicio (imputavel : Bool) (atraso prazoExecucao : Nat)
  /-- d) complementary works not started after the decision that rejects the claim and repeats the order -/
  | trabalhosComplementares (reclamacaoIndeferidaEOrdemReiterada : Bool) (notificacao : Dia) (iniciados : Bool)
  /-- e) suspension by the owner for a fact imputable to the contractor, or by the contractor without grounds -/
  | suspensao (peloDonoPorFactoDoEmpreiteiro peloEmpreiteiro comFundamento noCaso366n1 gravesPrejuizos : Bool)
  /-- f) and g) deviations from the work plan -/
  | desvioDoPlano (d : Desvio)
  /-- h) defects detected in the warranty period -/
  | defeitosNaGarantia (c : Correccao)

/-- Source: DL 18/2008 [anexo] art. 405 n.º 1 (vigor 1900-01-01). Whether the owner may terminate on the given ground, on day `hoje`. -/
def podeResolverDono (fechado : Dia → Bool) (hoje : Dia) : FundamentoDono → Bool
  | .segurancaNoTrabalho g r => g || r
  | .faltaConsignacao f1 j1 n2 f2 j2 => f1 && !j1 && n2 && f2 && !j2
  | .atrasoInicio imp a p => imp && decide (p < 40 * a)
  | .trabalhosComplementares ind n ini => ind && !ini && decide (limite fechado n 15 < hoje)
  | .suspensao dono emp fund c366 prej => (dono || (emp && !fund && !c366)) && prej
  | .desvioDoPlano d => d.semPlanoAdequado fechado hoje || d.podeTomarPosse fechado hoje
  | .defeitosNaGarantia c => !c.corrigido && !c.repetidaOuSubstituido

inductive Destinatario | impic | act
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 405 n.º 2 (vigor 1900-01-01). Who must be told of the termination: the IMPIC, for the portal, and in the case of
alínea a) also the Autoridade para as Condições de Trabalho. -/
def destinatariosResolucao : FundamentoDono → List Destinatario
  | .segurancaNoTrabalho _ _ => [.impic, .act]
  | _ => [.impic]

/-- Source: DL 18/2008 [anexo] art. 405 n.º 2 (vigor 1900-01-01). Within 10 days of the termination becoming unchallengeable. -/
def limiteInformarResolucao (fechado : Dia → Bool) (inimpugnavelEm : Dia) : Dia := limite fechado inimpugnavelEm 10

/-- Source: DL 18/2008 [anexo] arts. 404 n.º 3, 405 n.º 5 (vigor 1900-01-01). Administrative possession: after termination always, and without it
only in the case of CCP 404 n.º 3. -/
def posseAdministrativa (fechado : Dia → Bool) (contratoResolvido : Bool) (d : Desvio) (hoje : Dia) : Bool :=
  contratoResolvido || d.podeTomarPosse fechado hoje

/-- One day of imputable delay in starting is enough to terminate exactly when the work has less than 40 days. -/
theorem atraso_de_um_dia (f : Dia → Bool) (hoje : Dia) (prazo : Nat) :
    podeResolverDono f hoje (.atrasoInicio true 1 prazo) = true ↔ prazo < 40 := by
  simp [podeResolverDono]

/-- Without an adequate modified plan and before any new deviation, the owner may terminate (and so take possession by
CCP 405 n.º 5) but may not take possession under CCP 404 n.º 3 while keeping the contract. -/
theorem resolver_antes_da_posse (f : Dia → Bool) (hoje : Dia) (d : Desvio) (h : d.semPlanoAdequado f hoje = true)
    (hn : d.novosDesvios = false) :
    podeResolverDono f hoje (.desvioDoPlano d) = true ∧ posseAdministrativa f false d hoje = false ∧
      posseAdministrativa f true d hoje = true := by
  simp [podeResolverDono, posseAdministrativa, Desvio.podeTomarPosse, h, hn]

/-! ## CCP 406: termination by the contractor -/

/-- Facts for each ground of termination by the contractor (CCP 406). -/
inductive FundamentoEmpreiteiro
  /-- a) no consignação -/
  | semConsignacao (celebracao : Dia) (feita imputavelAoEmpreiteiro : Bool)
  /-- b) days of each interruption caused by the delay of later partial consignações -/
  | consignacaoParcialTardia (haConsignacaoParcial : Bool) (interrupcoes : List Nat)
  /-- c) complementary and omitted works resulting from facts not imputable to the contractor, and contract price -/
  | reducaoDoPreco (complementares menos preco : Cents)
  /-- d) i) suspension by force majeure, in days, and time for execution -/
  | suspensaoForcaMaior (dias prazoExecucao : Nat)
  /-- d) ii) suspension for a fact imputable to the owner -/
  | suspensaoImputavelAoDono (dias prazoExecucao : Nat)
  /-- e) damage in the conditions of CCP 354, and contract price -/
  | danos (pressupostos354 : Bool) (danos preco : Cents)

/-- Source: DL 18/2008 [anexo] art. 406 (vigor 2018-01-01). Whether the contractor may terminate: no consignação in six months; more than 120 days of
interruption, consecutive or not; net reduction above 20 % of the price; suspension above 1/5 (force majeure) or
1/10 (owner) of the execution time; damage above 20 % of the price. -/
def podeResolverEmpreiteiro (fechado : Dia → Bool) (hoje : Dia) : FundamentoEmpreiteiro → Bool
  | .semConsignacao c feita imp => !feita && !imp && decide (limiteMeses fechado c 6 < hoje)
  | .consignacaoParcialTardia ha is => ha && decide (120 < is.sum)
  | .reducaoDoPreco compl menos preco => decide (20 * preco < 100 * (menos - compl))
  | .suspensaoForcaMaior dias prazo => decide (prazo < 5 * dias)
  | .suspensaoImputavelAoDono dias prazo => decide (prazo < 10 * dias)
  | .danos pressupostos danos preco => pressupostos && decide (20 * preco < 100 * danos)

/-! ## CCP 410, 419-A, 421, 422: concessions -/

/-- Source: DL 18/2008 [anexo] art. 410 n.º 2 (vigor 2018-01-01). Total term when the contract is silent, in months: 30 years, or the default of a special law,
and never above the maximum of a special law. It includes the extensions that the contract provides for. -/
def prazoSupletivo (supletivoEspecial maximoEspecial : Option Nat) : Nat :=
  let s := supletivoEspecial.getD 360
  match maximoEspecial with
  | none => s
  | some m => min s m

/-- Source: DL 18/2008 [anexo] art. 410 n.ºs 1 e 2 (vigor 2018-01-01). Term of the concession in months, extensions included: that of the contract, otherwise
the default one. -/
def prazoConcessao (estipulado supletivoEspecial maximoEspecial : Option Nat) : Nat :=
  estipulado.getD (prazoSupletivo supletivoEspecial maximoEspecial)

/-- Source: DL 18/2008 [anexo] art. 410 n.º 2 (vigor 2018-01-01). What is left of the default term for the initial period, when the contract provides for
extensions of `prorrogacoes` months but fixes no term. -/
def periodoInicialSupletivo (supletivoEspecial maximoEspecial : Option Nat) (prorrogacoes : Nat) : Nat :=
  prazoSupletivo supletivoEspecial maximoEspecial - prorrogacoes

/-- Source: DL 18/2008 [anexo] art. 410 n.ºs 1 e 2 (vigor 2018-01-01). A contractual term must correspond to the time needed to amortise and remunerate the
capital in normal conditions (a judgment), and respect the maximum of a special law. -/
def prazoEstipuladoConforme (necessarioParaAmortizacao : Bool) (maximoEspecial : Option Nat) (prazo : Nat) : Bool :=
  necessarioParaAmortizacao && match maximoEspecial with
    | none => true
    | some m => decide (prazo ≤ m)

/-- Source: DL 18/2008 [anexo] art. 410 n.º 3 (vigor 2018-01-01). The initial term may be extended when that is needed to ensure amortisation and remuneration of
the capital, under the conditions for restoring the financial balance of CCP 282. -/
def podeProrrogarConcessao (necessariaParaAmortizacao pressupostos282 : Bool) : Bool :=
  necessariaParaAmortizacao && pressupostos282

/-- A period from its first reference day to its last. -/
structure Periodo where
  inicio : Dia
  fim : Dia

def Periodo.dias (p : Periodo) : Nat := p.fim - p.inicio
def Periodo.superiorAUmAno (p : Periodo) : Bool := decide (meses p.inicio 12 < p.fim)

inductive Motivo
  /-- replacement, Código do Trabalho 140 n.º 2 a) to d) (CCP 419-A n.º 3) -/
  | substituicao
  /-- occasional tasks, specific and non-lasting services, or services usual for liberal professions (n.º 4) -/
  | ocasionalOuLiberal
  | outro
  deriving DecidableEq

inductive Regime
  | soSemTermo
  /-- fixed-term contract allowed, for at least this number of days -/
  | termoComMinimo (dias : Nat)
  /-- CCP 419-A does not apply; the general labour law does -/
  | leiGeral
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 419-A (vigor 2026-10-01). Regime of the workers assigned to a concession lasting `dias` days:
no fixed term if it exceeds one year, except for replacement; otherwise fixed term not shorter than the concession.
Workers of n.º 4 are outside both rules. -/
def regimeTrabalhador (superiorAUmAno : Bool) (dias : Nat) : Motivo → Regime
  | .ocasionalOuLiberal => .leiGeral
  | .substituicao => if superiorAUmAno then .leiGeral else .termoComMinimo dias
  | .outro => if superiorAUmAno then .soSemTermo else .termoComMinimo dias

/-- Whether a regime allows a fixed-term contract of `dias` days. -/
def Regime.admiteTermo : Regime → Nat → Bool
  | .soSemTermo, _ => false
  | .termoComMinimo k, dias => decide (k ≤ dias)
  | .leiGeral, _ => true

/-- Source: DL 18/2008 [anexo] art. 419-A (vigor 2026-10-01). Whether the article allows a fixed-term contract of `dias` days
in the given concession. -/
def admiteTermo (concessao : Periodo) (m : Motivo) (dias : Nat) : Bool :=
  (regimeTrabalhador concessao.superiorAUmAno concessao.dias m).admiteTermo dias

theorem substituicao_aux (b : Bool) (k n : Nat) :
    (b = false → n < k → ¬ ∃ d, d ≤ n ∧ (regimeTrabalhador b k .substituicao).admiteTermo d = true) ∧
    (b = true → ∀ d, (regimeTrabalhador b k .substituicao).admiteTermo d = true) := by
  cases b
  · refine ⟨fun _ hn ⟨d, hd, ha⟩ => ?_, fun h => (nomatch h)⟩
    have := of_decide_eq_true ha
    omega
  · exact ⟨fun h => (nomatch h), fun _ _ => rfl⟩

/-- In a concession of one year or less, a replacement needed for fewer days than the concession lasts admits no fixed-term
contract limited to the need (Código do Trabalho 140 n.º 1); in a longer concession CCP 419-A prevents none. -/
theorem substituicao_em_concessao_curta (c : Periodo) (necessidade : Nat) :
    (c.superiorAUmAno = false → necessidade < c.dias →
      ¬ ∃ d, d ≤ necessidade ∧ admiteTermo c .substituicao d = true) ∧
    (c.superiorAUmAno = true → ∀ d, admiteTermo c .substituicao d = true) :=
  substituicao_aux c.superiorAUmAno c.dias necessidade

/-- Facts for the sequestro of a concession (CCP 421). -/
structure Sequestro where
  /-- serious breach of contractual obligations, occurred or imminent (n.º 1) -/
  incumprimentoGraveOuIminente : Bool
  /-- total or partial cessation or suspension of the activities, occurred or imminent (n.º 2 a)) -/
  cessacaoOuSuspensao : Bool
  /-- serious disturbances or deficiencies that compromise continuity, regularity or safety (n.º 2 b)) -/
  perturbacoesGraves : Bool
  violacaoSanavel : Bool
  /-- the concessionaire was notified, the reasonable term ended, and he did not fully comply and repair -/
  notificadoENaoCumpriuNoPrazo : Bool
  /-- an agreement with the financing entities gives them the right to step in -/
  acordoComFinanciadores : Bool
  financiadoresNotificados : Bool

/-- Source: DL 18/2008 [anexo] art. 421 n.ºs 1 a 4 (vigor 1900-01-01). When the grantor may take over the concession. `n2Autonomo` chooses whether the situations of
n.º 2 are enough without a serious breach. -/
def podeSequestrar (n2Autonomo : Bool) (s : Sequestro) : Bool :=
  (s.incumprimentoGraveOuIminente || (n2Autonomo && (s.cessacaoOuSuspensao || s.perturbacoesGraves))) &&
  (!s.violacaoSanavel || s.notificadoENaoCumpriuNoPrazo) &&
  (!s.acordoComFinanciadores || s.financiadoresNotificados)

/-- Source: DL 18/2008 [anexo] art. 421 n.º 5 (vigor 1900-01-01). During the sequestro the concessionaire bears the cost of the activities and the extraordinary
expenses needed to restore normality. -/
def encargosDoConcessionario (desenvolvimentoDasActividades despesasExtraordinarias : Cents) : Cents :=
  desenvolvimentoDasActividades + despesasExtraordinarias

/-- Source: DL 18/2008 [anexo] art. 421 n.º 6 (vigor 1900-01-01). The sequestro lasts while the grantor finds it necessary, at most one year. -/
def sequestroPodeManterse (julgadoNecessario : Bool) (inicio hoje : Dia) : Bool :=
  julgadoNecessario && decide (hoje ≤ meses inicio 12)

/-- Source: DL 18/2008 [anexo] art. 421 n.º 7 (vigor 1900-01-01). The grantor may terminate if the concessionaire cannot or will not resume, or if the facts
continue after he has resumed. -/
def podeResolverAposSequestro (naoPodeRetomar opoeSe retomou factosContinuam : Bool) : Bool :=
  naoPodeRetomar || opoeSe || (retomou && factosContinuam)

/-- Source: DL 18/2008 [anexo] art. 422 n.ºs 1 e 2 (vigor 1900-01-01). Valid resgate: public interest; after the contractual date `desdeContrato` or, failing that, one
third of the term; and notice of the contractual number of days or, failing that, of at least six months. -/
def resgateValido (interessePublico : Bool) (vigencia : Periodo) (desdeContrato : Option Dia)
    (antecedenciaContrato : Option Nat) (notificacao resgate : Dia) : Bool :=
  interessePublico &&
  (match desdeContrato with
    | some d => decide (d ≤ resgate)
    | none => decide (vigencia.dias ≤ 3 * (resgate - vigencia.inicio))) &&
  (match antecedenciaContrato with
    | some n => decide (notificacao + n ≤ resgate)
    | none => decide (meses notificacao 6 ≤ resgate))

/-- When an obligation of the concessionaire was constituted, in relation to the notice of resgate. -/
inductive Constituicao | emDataAnterior | noProprioDiaAntesDaNotificacao | aposNotificacao
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 422 n.ºs 3 e 4 (vigor 1900-01-01). Whether the grantor is bound: before the date of the notice, if directly related to the activities;
after the notice, only with his prior and express authorisation. `none`: same day but before the notice, covered by neither. -/
def concedenteVinculado (directamenteRelacionada autorizacaoPreviaExpressa : Bool) : Constituicao → Option Bool
  | .emDataAnterior => some directamenteRelacionada
  | .noProprioDiaAntesDaNotificacao => none
  | .aposNotificacao => some autorizacaoPreviaExpressa

/-- Source: DL 18/2008 [anexo] art. 422 n.º 5 (vigor 1900-01-01). Compensation: actual damage plus lost profits less the benefit of receiving them early. -/
def indemnizacaoResgate (danosEmergentes lucrosCessantes beneficioAntecipacao : Cents) : Cents :=
  danosEmergentes + max 0 (lucrosCessantes - beneficioAntecipacao)

/-- Source: DL 18/2008 [anexo] art. 422 n.º 6 (vigor 1900-01-01). The amount is that which results exactly from the contract; failing that, the one the court fixes in
equity under Código Civil 566 n.º 3 for the damages of n.º 5 (`equidade`). -/
def montanteIndemnizacao (exactoNoContrato : Option Cents) (equidade : Cents) : Cents := exactoNoContrato.getD equidade

inductive Bem | doConcedenteAfecto | abrangidoPorClausulaDeTransferencia | outroDoConcessionario
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 422 n.º 7 (vigor 1900-01-01). Assets that go to the grantor: his own ones assigned to the concession, and those covered by a
transfer clause. -/
def passaParaConcedente : Bem → Bool
  | .doConcedenteAfecto | .abrangidoPorClausulaDeTransferencia => true
  | .outroDoConcessionario => false

/-- Source: DL 18/2008 [anexo] art. 422 n.º 8 (vigor 1900-01-01). The caução and guarantees are released one year after the resgate, through a communication of the
grantor to the depositaries or issuers. -/
def garantiasLiberadas (resgate hoje : Dia) (comunicacaoDoConcedente : Bool) : Bool :=
  decide (meses resgate 12 ≤ hoje) && comunicacaoDoConcedente

/-! ## CCP 436, 440, 444, 448: rental and supply of movable goods -/

/-- The obligation due on `vencimento` is late by more than three months on `hoje`, or the debtor has declared in writing
that the delay will exceed that time (test shared by CCP 436 and 448 n.º 1). -/
def atrasoSuperiorATresMeses (vencimento hoje : Dia) (cumprida declarouPorEscrito : Bool) : Bool :=
  (!cumprida && decide (meses vencimento 3 < hoje)) || declarouPorEscrito

/-- Source: DL 18/2008 [anexo] art. 436 (vigor 1900-01-01). The public party may terminate the rental when a repair or maintenance obligation is more than three months
late, or the lessor declares in writing that it will be. -/
def podeResolverLocacao (vencimento hoje : Dia) (cumprida declarouPorEscrito : Bool) : Bool :=
  atrasoSuperiorATresMeses vencimento hoje cumprida declarouPorEscrito

/-- Source: DL 18/2008 [anexo] art. 440 (vigor 1900-01-01). Admissible term of a supply contract, in months: three years with all extensions, express or tacit, unless
more is necessary or convenient given the nature or conditions of the performance. Ancillary obligations clearly
established in favour of the public party (secrecy, conformity, guarantee) are not limited. -/
def prazoFornecimentoAdmissivel (acessoriaAFavorDoContraentePublico necessarioOuConveniente : Bool)
    (inicial : Nat) (prorrogacoes : List Nat) : Bool :=
  acessoriaAFavorDoContraentePublico || necessarioOuConveniente || decide (inicial + prorrogacoes.sum ≤ 36)

/-- Source: DL 18/2008 [anexo] art. 444 n.º 2 (vigor 2022-12-02). In a contract with phased deliveries received on the days `recepcoes`, start of the period to restore
conformity for the goods received on day `d`: their own reception if the deliveries are functionally autonomous,
otherwise the last reception. -/
def inicioConformidade (autonomiaFuncional : Bool) (recepcoes : List Dia) (d : Dia) : Dia :=
  if autonomiaFuncional then d else recepcoes.foldr max 0

/-- Source: DL 18/2008 [anexo] art. 444 n.º 3 (vigor 2022-12-02). The supplier bears the cost of the functional tests that the public party, with justification,
finds necessary. -/
def custoTestesDoFornecedor (justificadamenteNecessarios : Bool) (custo : Cents) : Cents :=
  if justificadamenteNecessarios then custo else 0

/-- Source: DL 18/2008 [anexo] art. 444 n.ºs 4 e 5 (vigor 2022-12-02). A contractual guarantee, in months, may not exceed three years, unless the matter was open to competition in
the caderno de encargos and the supplier proposed more. -/
def garantiaFornecimentoAdmissivel (g : Clausula) : Bool :=
  decide (g.meses ≤ 36) || (g.submetidoAConcorrencia && g.propostoPeloCocontratante)

/-- The lack of functional autonomy never makes the period start earlier for any delivery. -/
theorem sem_autonomia_nunca_antes (rs : List Dia) (d : Dia) (h : d ∈ rs) :
    inicioConformidade true rs d ≤ inicioConformidade false rs d := by
  simp only [inicioConformidade, if_true]
  induction rs with
  | nil => cases h
  | cons a t ih =>
    simp only [Bool.false_eq_true, if_false, List.foldr_cons] at ih ⊢
    cases h with
    | head => exact Nat.le_max_left _ _
    | tail _ h => exact Nat.le_trans (ih h) (Nat.le_max_right _ _)

/-- Source: DL 18/2008 [anexo] art. 448 n.º 1 (vigor 1900-01-01). The public party may terminate the supply for a serious or repeated breach; a delivery more than three months
late, or declared in writing to become so, is one. -/
def podeResolverFornecimento (violacaoGrave violacaoReiterada : Bool) (entregaDevida hoje : Dia)
    (entregue declarouPorEscrito : Bool) : Bool :=
  violacaoGrave || violacaoReiterada || atrasoSuperiorATresMeses entregaDevida hoje entregue declarouPorEscrito

/-- Source: DL 18/2008 [anexo] art. 448 n.º 2 (vigor 1900-01-01). Termination extends to the return of what was already supplied only if the public party so decides. -/
def restituiPrestacoes (resolvidoPeloArt448 determinadoPeloContraente : Bool) : Bool :=
  resolvidoPeloArt448 && determinadoPeloContraente

/-! ## CCP 460, 462: accessory penalty and destination of coimas -/

/-- Source: DL 18/2008 [anexo] art. 460 (vigor 1900-01-01). The ban on taking part in procurement procedures requires that the gravity of the offence and the fault justify
it, and can never exceed two years. -/
def proibicaoValida (gravidadeECulpaJustificam : Bool) (inicio fim : Dia) : Bool :=
  gravidadeECulpaJustificam && decide (fim ≤ meses inicio 24)

inductive Qualidade | candidato | concorrente | membroDeAgrupamento
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 460 n.º 1 (vigor 1900-01-01). While a valid ban lasts, the offender may not take part in any procedure to form public contracts, in any
of the three capacities. -/
def impedidoDeParticipar (justificada : Bool) (inicio fim hoje : Dia) : Qualidade → Bool
  | .candidato | .concorrente | .membroDeAgrupamento =>
    proibicaoValida justificada inicio fim && decide (inicio ≤ hoje) && decide (hoje ≤ fim)

inductive Beneficiario | estado | impic | entidadesParticipantes
  deriving DecidableEq

/-- Source: DL 18/2008 [anexo] art. 462 n.º 1 (vigor 1900-01-01). Share of the coima, as a rate: 60 % State, 30 % IMPIC, 10 % the contracting entities that reported the
facts, if there are any. The division among several such entities is not stated. -/
def quotaCoima (houveParticipacao : Bool) : Beneficiario → Rate
  | .estado => 60000
  | .impic => 30000
  | .entidadesParticipantes => if houveParticipacao then 10000 else 0

/-- Source: DL 18/2008 [anexo] art. 462 n.º 2 (vigor 1900-01-01). Unpaid coimas are collected by enforcement. -/
def cobrancaCoerciva (aplicada paga : Bool) : Bool := aplicada && !paga

/-- Part of a coima that CCP 462 n.º 1 assigns to someone, in units of 10⁻⁵ cent. -/
def produtoAtribuido (houveParticipacao : Bool) (coima : Cents) : Int :=
  scaled coima (quotaCoima houveParticipacao .estado) + scaled coima (quotaCoima houveParticipacao .impic) +
    scaled coima (quotaCoima houveParticipacao .entidadesParticipantes)

/-- The shares exhaust the coima when a contracting entity reported the facts; otherwise exactly 10 % has no destination. -/
theorem coima_sem_participante (coima : Cents) :
    produtoAtribuido true coima = scaled coima 100000 ∧
      scaled coima 100000 - produtoAtribuido false coima = scaled coima 10000 := by
  simp only [produtoAtribuido, quotaCoima, scaled, if_true, Bool.false_eq_true, if_false]
  omega

/-! ## CCP 464-E: conciliation -/

/-- Source: DL 18/2008 [anexo] art. 464-E n.ºs 1 e 6 (vigor 1900-01-01). Without a contractual procedure, the request goes to the other party, by electronic means, with the facts and the
reasons. -/
def requerimentoRegular (enviadoAParteRequerida meiosElectronicos exposicaoDosFactos fundamentacao : Bool) : Bool :=
  enviadoAParteRequerida && meiosElectronicos && exposicaoDosFactos && fundamentacao

/-- Source: DL 18/2008 [anexo] art. 464-E n.º 2 (vigor 1900-01-01). The other party has 10 days to answer and to name a member of the commission. The text does not say from when; they are
counted here from the reception of the request. -/
def limiteRespostaConciliacao (fechado : Dia → Bool) (pedidoRecebido : Dia) : Dia := limite fechado pedidoRecebido 10

/-- Source: DL 18/2008 [anexo] art. 464-E n.º 3 (vigor 1900-01-01). The session, in person or electronic, takes place within 15 days of the end of the term to answer (not of the answer
itself), unless postponed for a justified reason. -/
def sessaoAtempada (fechado : Dia → Bool) (pedidoRecebido sessao : Dia) (adiamentoJustificado : Bool) : Bool :=
  adiamentoJustificado || decide (sessao ≤ limite fechado (limiteRespostaConciliacao fechado pedidoRecebido) 15)

/-- Source: DL 18/2008 [anexo] art. 464-E n.ºs 4 e 6 (vigor 1900-01-01). The members named by the parties are called, by electronic means, within the time the parties agreed. -/
def convocatoriaRegular (meiosElectronicos : Bool) (prazoAcordado convocatoria : Dia) : Bool :=
  meiosElectronicos && decide (convocatoria ≤ prazoAcordado)

end Law.Acts.DL_18_2008.P006
