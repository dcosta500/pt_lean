import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 501/2010 (regulamento de apoios do PRRN), part 7

## Articles formalized (anexo)
9 (beneficiary obligations: five-year / end-of-operation lock on co-financed equipment, four-month evaluation report,
suspension of all PRRN payments until regularisation), 10 (non-repayable subsidy of 100 % of eligible expenses),
12 n.º 1 (opening of submission periods announced at least 10 consecutive days in advance), 14 (40 working-day
opinion, ranking with ties broken by order of entry, missing complementary elements as a ground for refusal, decision
competence, 15 working-day notification), 15 (IFAP sends the contract within 10 working days of receiving the
gestor's decision; 20 working days to return it signed, under penalty of lapse), 16 (six months from signature to
start physical execution, extendable by the gestor), 18 (four payment requests per year, five working days for the
proofs, accepted payment means, advances only when the contract provides), 19 (analysing entity by location and by
applicant, 30 working-day analysis report, at least one site visit during execution), 20 (payment within 15 working
days of validation, 110 % guarantee on advances save for public entities, last instalment at least 20 % of total
eligible investment), 21 (control from the contract date, 10 working days to answer the control report).
Triaged: none.

## Modelling choices and readings
* Money is cents (`Cents`). Days are `Date.toDays` numbers. Working-day periods are counted with
  `Law.Prazos.addC C.biz` for an arbitrary holiday calendar `C` (start day excluded); month periods use
  `Law.Prazos.addMonths`. The statute does not say how working-day periods are counted; this is the usual reading.
* 9 n.º 1 g): the lock ends at the later of (contract + 5 years) and the end of the operation; without prior
  authorisation of the managing authority any lease/sale/charge inside the lock is a breach.
* 9 n.º 3: an unregularised breach of any obligation of n.ºs 1–2 suspends *all* PRRN payments to the beneficiary.
* 12 n.º 1: "antecedência não inferior a 10 dias seguidos" read as announcement day + 10 ≤ first submission day.
* 14 n.º 2: ranking is by score (descending), then by order of entry (`entrada`, a sequence number).
* 18 n.º 1: "podem ser apresentados quatro pedidos de pagamento por ano" read as a ceiling per calendar year.
* 20 n.º 2: the guarantee must be at least 110 % of the advance, compared exactly (10·caução ≥ 11·adiantamento).
* Judgement facts ("casos excepcionais e devidamente justificados", "quando se justifique") are `Bool` inputs.

## Notes (not findings)
* 15 n.ºs 2 and 3 both give the beneficiary 20 working days to return the signed contract, with the sanction worded
  differently («caducidade do direito à celebração do contrato» vs «caducidade da decisão de aprovação»); both lead to
  the loss of the support, so this is a redundancy (`devolucaoPrazo` encodes both).
* No deadline is set for the gestor's decision itself (14 n.º 5), only for the opinion before it and the notification
  after it, so the overall time from close of submissions to notification is unbounded.
* 10 n.º 2 and 20 n.º 4 are revoked; 12 n.º 2 (form on the PRRN site) and 15 n.º 1 (written contract with IFAP) carry
  no decidable condition beyond what is encoded.

## Findings
* 15 n.º 2 (depends on the reading): IFAP must send the contract «no prazo de 10 dias úteis a contar
  da data de receção da decisão do gestor». Under 14 n.º 5, when the beneficiary is the managing
  authority of the PRRN, the applications «são objeto de decisão pelo membro do Governo responsável
  pelo PRRN».
  - If «decisão do gestor» names who decides (`envioContratoPrazo`), IFAP's 10-day deadline has no
    starting event in that case and does not apply (`ifap_sem_prazo_se_beneficiario_AG`).
  - If it means the decision on the application, whoever takes it (14 n.º 7 has it communicated to
    IFAP in every case), the deadline always runs and the defect disappears. No definition encodes
    that second reading.

## Left out
The obligations of DL 37-A/2008 (only referred to), the content of the OTE (9 n.º 2), the eligibility and selection
criteria of art. 11 (outside this batch: the score is an input), and the content of the financing contract.
-/

namespace Law.Acts.Portaria_501_2010.P007

open Law Law.Prazos

/-! ## Art. 9 — obligations of beneficiaries -/

/-- Source: Portaria 501/2010 [anexo] art. 9 n.º 1 g) (vigor 2012-07-03). Last day (exclusive) of the lock on
co-financed equipment: five years from the contract, or the end of the operation if that is later. -/
def fimOnus (contrato termoOperacao : Date) : Nat :=
  max (addMonths contrato 60).toDays termoOperacao.toDays

/-- Source: Portaria 501/2010 [anexo] art. 9 n.º 1 g) (vigor 2012-07-03). Leasing, selling or charging co-financed
equipment on day `d` breaches the obligation unless prior authorisation of the PRRN managing authority was given. -/
def violaOnus (contrato termoOperacao : Date) (d : Nat) (autorizacaoPrevia : Bool) : Bool :=
  !autorizacaoPrevia && decide (contrato.toDays ≤ d) && decide (d < fimOnus contrato termoOperacao)

/-- The lock always covers at least five years from the contract, whatever the operation's end. -/
theorem onus_cobre_cinco_anos (c t : Date) (d : Nat) (h1 : c.toDays ≤ d)
    (h2 : d < (addMonths c 60).toDays) : violaOnus c t d false = true := by
  simp [violaOnus, fimOnus]; omega

/-- Source: Portaria 501/2010 [anexo] art. 9 n.º 2 b) (vigor 2012-07-03). The evaluation report is due within four
months after the end of the operation. -/
def relatorioAvaliacaoPrazo (termoOperacao : Date) : Date := addMonths termoOperacao 4

/-- State of compliance with the obligations of art. 9 n.ºs 1 a)–i) and 2 a)–b). -/
structure Obrigacoes where
  execucaoNosPrazos : Bool          -- 1 a)
  contratacaoPublica : Bool         -- 1 b)
  dossier : Bool                    -- 1 c)
  publicitacao : Bool               -- 1 d)
  fiscalSegSocial : Bool            -- 1 e)
  contabilidade : Bool              -- 1 f)
  semOnusIndevido : Bool            -- 1 g), see `violaOnus`
  indicadores : Bool                -- 1 h)
  contaEspecifica : Bool            -- 1 i)
  relatoriosExecucao : Bool         -- 2 a)
  relatorioAvaliacaoEntregue : Bool -- 2 b), see `relatorioAvaliacaoPrazo`

def Obrigacoes.cumpridas (o : Obrigacoes) : Bool :=
  o.execucaoNosPrazos && o.contratacaoPublica && o.dossier && o.publicitacao && o.fiscalSegSocial &&
  o.contabilidade && o.semOnusIndevido && o.indicadores && o.contaEspecifica && o.relatoriosExecucao &&
  o.relatorioAvaliacaoEntregue

/-- Source: Portaria 501/2010 [anexo] art. 9 n.º 3 (vigor 2012-07-03). Any breach of the obligations of n.ºs 1–2,
until regularised, suspends all payments to the beneficiary under the PRRN. -/
def pagamentosSuspensos (o : Obrigacoes) (regularizado : Bool) : Bool :=
  !o.cumpridas && !regularizado

/-! ## Art. 10 — form and amount -/

/-- Source: Portaria 501/2010 [anexo] art. 10 n.º 1 (vigor 2012-07-03). Non-repayable subsidy equal to 100 % of
the eligible expenses. -/
def subsidio (despesaElegivel : Cents) : Cents := despesaElegivel * 100 / 100

/-! ## Art. 12 — submission of applications -/

/-- Submission modalities of art. 12 n.º 1, chosen by the gestor. -/
inductive Modalidade | concurso | periodoDefinido | periodoContinuo
  deriving DecidableEq, Repr

/-- Source: Portaria 501/2010 [anexo] art. 12 n.º 1 (vigor 2012-07-03). Opening periods are announced at least 10
consecutive days before the start of submissions (any modality). -/
def divulgacaoAtempada (_m : Modalidade) (divulgacao inicioSubmissao : Date) : Bool :=
  decide (divulgacao.toDays + 10 ≤ inicioSubmissao.toDays)

/-! ## Art. 14 — analysis and decision -/

/-- Source: Portaria 501/2010 [anexo] art. 14 n.º 4 (vigor 2012-07-03). The technical secretariat's opinion is due
within 40 working days of the end of the submission period. -/
def parecerPrazo (C : Cal) (termoApresentacao : Nat) : Nat := addC C.biz termoApresentacao 40

/-- An application in the ranking: its score and its order of entry. -/
structure Pedido where
  pontuacao : Nat
  entrada : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 501/2010 [anexo] art. 14 n.º 2 (vigor 2012-07-03). `a` ranks ahead of `b`: higher score, or
equal score and earlier entry. -/
def precede (a b : Pedido) : Bool :=
  decide (a.pontuacao > b.pontuacao) || (decide (a.pontuacao = b.pontuacao) && decide (a.entrada < b.entrada))

/-- The tie-break leaves no ties: two applications with distinct entries are always strictly ordered, one way only. -/
theorem precede_total (a b : Pedido) (h : a.entrada ≠ b.entrada) :
    (precede a b = true ∨ precede b a = true) ∧ ¬ (precede a b = true ∧ precede b a = true) := by
  simp [precede]; omega

/-- Source: Portaria 501/2010 [anexo] art. 14 n.º 3 (vigor 2012-07-03). Failure to deliver requested complementary
elements, or no answer, is a ground for not approving the application. -/
def fundamentoNaoAprovacao (solicitados entregues : Bool) : Bool := solicitados && !entregues

/-- Who decides an application. -/
inductive Decisor | gestor | membroGoverno
  deriving DecidableEq, Repr

/-- Source: Portaria 501/2010 [anexo] art. 14 n.º 5 (vigor 2012-07-03). The gestor decides, except when the
beneficiary is the PRRN managing authority, in which case the member of Government responsible decides. -/
def decisor (beneficiarioEAutoridadeGestao : Bool) : Decisor :=
  if beneficiarioEAutoridadeGestao then .membroGoverno else .gestor

/-- Source: Portaria 501/2010 [anexo] art. 14 n.º 6 (vigor 2012-07-03). Notification within 15 working days of
receipt of the decision (whoever took it). -/
def notificacaoPrazo (C : Cal) (rececaoDecisao : Nat) : Nat := addC C.biz rececaoDecisao 15

/-! ## Art. 15 — financing contract -/

/-- Source: Portaria 501/2010 [anexo] art. 15 n.º 2 (vigor 2012-07-03). IFAP sends the contract
within 10 working days of receiving the decision *of the gestor*; on the reading that these words
name who decides, no period is triggered by a decision of another body. -/
def envioContratoPrazo (C : Cal) (d : Decisor) (rececaoDecisao : Nat) : Option Nat :=
  match d with
  | .gestor => some (addC C.biz rececaoDecisao 10)
  | .membroGoverno => none

/-- Finding (depends on the reading): when the beneficiary is the managing authority, IFAP's
deadline to send the contract has no trigger. If «decisão do gestor» means the decision on the
application, whoever takes it, the defect disappears. -/
theorem ifap_sem_prazo_se_beneficiario_AG (C : Cal) (r : Nat) :
    envioContratoPrazo C (decisor true) r = none ∧ notificacaoPrazo C r = addC C.biz r 15 := ⟨rfl, rfl⟩

/-- Source: Portaria 501/2010 [anexo] art. 15 n.º 2 (vigor 2012-07-03). The beneficiary has 20 working days to
return the signed contract, under penalty of lapse of the right to sign it.
Source: Portaria 501/2010 [anexo] art. 15 n.º 3 (vigor 2012-07-03). Same 20 working days, under penalty of lapse of
the approval decision. -/
def devolucaoPrazo (C : Cal) (rececaoContrato : Nat) : Nat := addC C.biz rececaoContrato 20

/-- Source: Portaria 501/2010 [anexo] art. 15 n.ºs 2–3 (vigor 2012-07-03). The approval lapses if the signed contract
is not returned by the deadline. -/
def caduca (C : Cal) (rececaoContrato : Nat) (devolucao : Option Nat) : Bool :=
  match devolucao with
  | some d => decide (devolucaoPrazo C rececaoContrato < d)
  | none => true

/-- When IFAP has its deadline, the whole contract phase ends at most 30 working days after receipt of the decision
(10 + 20, if IFAP sends on its last day and the contract is received the same day). -/
theorem fase_contrato_30_dias (C : Cal) (r : Nat) :
    devolucaoPrazo C (addC C.biz r 10) = addC C.biz r 30 := by
  simp only [devolucaoPrazo]; rw [← addC_add]

/-! ## Art. 16 — execution -/

/-- Source: Portaria 501/2010 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Physical execution must start within six
months of signing the contract.
Source: Portaria 501/2010 [anexo] art. 16 n.º 2 (vigor 1900-01-01). In exceptional, duly justified cases the gestor
may authorise an extension (the extended date is an input). -/
def inicioExecucaoLimite (assinatura : Date) (prorrogacao : Option Date) : Date :=
  match prorrogacao with
  | some d => d
  | none => addMonths assinatura 6

def inicioExecucaoAtempado (assinatura inicio : Date) (prorrogacao : Option Date) : Bool :=
  decide (inicio.toDays ≤ (inicioExecucaoLimite assinatura prorrogacao).toDays)

/-! ## Art. 18 — payment requests -/

/-- Source: Portaria 501/2010 [anexo] art. 18 n.º 1 (vigor 2012-07-03). At most four payment requests per year;
the date of electronic sending is the date of submission. -/
def pedidosNoAnoOK (datasEnvio : List Date) (ano : Nat) : Bool :=
  decide ((datasEnvio.filter (fun t => t.y == ano)).length ≤ 4)

/-- Source: Portaria 501/2010 [anexo] art. 18 n.º 2 (vigor 2012-07-03). Proofs of expenditure are delivered within
five working days of the submission of the request. -/
def comprovativosPrazo (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 5

/-- Payment means of an expense. -/
inductive MeioPagamento | debitoConta | transferencia | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 501/2010 [anexo] art. 18 n.º 3 (vigor 2012-07-03). Only expenses paid by debit, bank transfer
or cheque, proved by bank statement or payment map, are accepted. -/
def despesaAceite (m : MeioPagamento) (comprovadaExtrato : Bool) : Bool :=
  (m == .debitoConta || m == .transferencia || m == .cheque) && comprovadaExtrato

/-- Source: Portaria 501/2010 [anexo] art. 18 n.º 4 (vigor 2012-07-03). Advance payment requests only when the
financing contract provides for them. -/
def adiantamentoAdmissivel (previstoContrato : Bool) : Bool := previstoContrato

/-! ## Art. 19 — analysis of payment requests -/

/-- Location of the operation. -/
inductive Local | continente | madeira | acores
  deriving DecidableEq, Repr

/-- Who submits the payment request. -/
inductive Requerente | outro | entidadeAnalise | autoridadeGestao
  deriving DecidableEq, Repr

/-- Analysing entities. -/
inductive Analisador | drap | entidadeMadeira | entidadeAcores | secretariadoTecnico | ifap
  deriving DecidableEq, Repr

/-- Source: Portaria 501/2010 [anexo] art. 19 n.º 1 (vigor 2012-07-03). Analysis by location: DRAP (mainland),
entity designated by the regional secretariat (Madeira, Azores).
Source: Portaria 501/2010 [anexo] art. 19 n.º 2 (vigor 2012-07-03). Requests by those entities go to the technical
secretariat; requests by the PRRN managing authority go to IFAP. -/
def analisador (r : Requerente) (l : Local) : Analisador :=
  match r, l with
  | .entidadeAnalise, _ => .secretariadoTecnico
  | .autoridadeGestao, _ => .ifap
  | .outro, .continente => .drap
  | .outro, .madeira => .entidadeMadeira
  | .outro, .acores => .entidadeAcores

/-- No entity ever analyses its own payment request. -/
theorem analisador_nunca_proprio (r : Requerente) (l : Local) (h : r = .entidadeAnalise) :
    analisador r l ≠ .drap ∧ analisador r l ≠ .entidadeMadeira ∧ analisador r l ≠ .entidadeAcores := by
  subst h; simp [analisador]

/-- Source: Portaria 501/2010 [anexo] art. 19 n.º 3 (vigor 2012-07-03). The analysis report (validating the
expenditure) is issued within 30 working days of the submission of the request. -/
def relatorioAnalisePrazo (C : Cal) (apresentacao : Nat) : Nat := addC C.biz apresentacao 30

/-- Source: Portaria 501/2010 [anexo] art. 19 n.º 4 (vigor 2012-07-03). Missing complementary elements are a
ground for not approving the payment request. -/
def fundamentoNaoAprovacaoPagamento (solicitados entregues : Bool) : Bool := solicitados && !entregues

/-- Source: Portaria 501/2010 [anexo] art. 19 n.º 5 (vigor 2012-07-03). At least one site visit during the
execution period. -/
def visitasOK (visitasDuranteExecucao : Nat) : Bool := decide (1 ≤ visitasDuranteExecucao)

/-! ## Art. 20 — payments -/

/-- Source: Portaria 501/2010 [anexo] art. 20 n.º 1 (vigor 2012-07-03). IFAP pays by transfer to the specific
account within 15 working days of the validation of the expenditure. -/
def pagamentoPrazo (C : Cal) (validacao : Nat) : Nat := addC C.biz validacao 15

/-- Arts. 19 n.º 3 + 20 n.º 1: when both bodies use their full periods, payment falls exactly 45 working days after
the request, for every holiday calendar. -/
theorem pedido_a_pagamento_45 (C : Cal) (a : Nat) :
    pagamentoPrazo C (relatorioAnalisePrazo C a) = addC C.biz a 45 := by
  simp only [pagamentoPrazo, relatorioAnalisePrazo]; rw [← addC_add]

/-- Source: Portaria 501/2010 [anexo] art. 20 n.º 2 (vigor 2012-07-03). Advances require a guarantee in favour of
IFAP of 110 % of the advance, unless the beneficiary is a public entity. -/
def cauacaoSuficiente (entidadePublica : Bool) (adiantamento caucao : Cents) : Bool :=
  entidadePublica || decide (11 * adiantamento ≤ 10 * caucao)

/-- Source: Portaria 501/2010 [anexo] art. 20 n.º 5 (vigor 2012-07-03). Advances are limited by the PRRN's
available funds. -/
def adiantamentoDentroDisponibilidades (adiantamento disponivel : Cents) : Bool := decide (adiantamento ≤ disponivel)

/-- Source: Portaria 501/2010 [anexo] art. 20 n.º 3 (vigor 2012-07-03). The last instalment must be at least 20 %
of the total eligible investment of the operation. -/
def ultimaPrestacaoOK (ultima investimentoTotalElegivel : Cents) : Bool :=
  decide (20 * investimentoTotalElegivel ≤ 100 * ultima)

/-- With 100 % support (art. 10) and payments proportional to execution summing to the total, the 20 % rule is the
same as capping all earlier instalments at 80 % of the total eligible investment. -/
theorem ultima_20_sse_anteriores_80 (anteriores ultima total : Int) (h : anteriores + ultima = total) :
    ultimaPrestacaoOK ultima total = decide (100 * anteriores ≤ 80 * total) := by
  simp only [ultimaPrestacaoOK, decide_eq_decide]
  unfold Cents at *
  constructor <;> intro hx <;> omega

/-! ## Art. 21 — control -/

/-- Source: Portaria 501/2010 [anexo] art. 21 (vigor 1900-01-01). The operation is subject to control (possibly
without notice) from the contract date; the beneficiary has 10 working days to comment on the control report. -/
def sujeitoControlo (contrato d : Nat) : Bool := decide (contrato ≤ d)

def pronunciaControloPrazo (C : Cal) (notificacao : Nat) : Nat := addC C.biz notificacao 10

end Law.Acts.Portaria_501_2010.P007
