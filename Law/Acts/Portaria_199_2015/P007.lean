import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# Portaria 199/2015 (PDR 2020, restoration of agricultural potential after catastrophes), batch 007

## Articles formalized
6 (eligibility of operations), 9 (duties of beneficiaries), 10 (form and level of support),
12 (analysis and decision), 13 (acceptance), 14 (execution), 15 (payment requests),
19 (reductions and exclusions).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Rate`, 80 % = 80000). Thresholds stated as shares are
  tested exactly by cross-multiplication; support amounts are rounded down (the act is silent).
* Working-day periods (arts. 12, 13, 15 n.ºs 6–7) follow CPA art. 87.º (`Law.Prazos.cpaEnd`) over a
  calendar parameter `C`; days are day numbers. Month and year periods use `Law.Prazos.addMonths`
  and `Law.LGT.Deadlines.addYears`.
* Art. 13 n.º 2 does not say when the 30 working days start; the start day is an input.
* Art. 14 n.º 1 "só pode ter início após a confirmação": start on or after the confirmation date.
  Art. 14 n.º 3 says "o prazo estabelecido no número anterior" (singular) although n.º 2 sets two
  periods; it is read as covering both. An extension is modelled as a new date granted.
* Art. 9 j) "no prazo definido para o efeito" is read as the 6-month start period of art. 14 n.º 2.
  Its extension power (art. 9 n.º 2) duplicates art. 14 n.º 3 (same gestor); harmless, kept once.
* Art. 15 n.º 7: the 30 working days are read as running from the end of the 45 working days of
  n.º 6; interest runs from the payment of the advance (input date).
* Art. 15 n.º 11 says "90 dias" without "úteis": both continuous counting and CPA counting are kept
  (`cpa` flag).
* Art. 10 n.º 2: alíneas a)–d) overlap (an insured beneficiary with eligible expense ≤ 5 000 € is in
  a) and d)) and no precedence is stated. Two readings are kept, `maisFavoravel` and `ordem`
  (first listed alínea); `leituras_10_divergem` shows they differ. Not claimed as a finding: art. 6
  n.º 2 g) makes the despacho define "o nível do apoio a conceder", which can settle it.
* Art. 19 n.º 5 "redução ... em 25 %, incluindo a perda de majoração" may mean the loss of the
  majoração is inside the 25 % (`incluida`) or comes on top of it (`acresce`); both are kept and
  `leituras_19_5_divergem` shows they differ whenever there is a majoração.
* Facts left to judgment ("devidamente justificados", "motivo justificado", "quando se justifique")
  are `Bool` inputs. Art. 19 n.ºs 3 and 7 ("suscetível de determinar") give a power, not an automatic
  effect.

## Findings
None.

## Observations (not claimed as errors)
* `degrau_5000`: under art. 10 n.º 2 d)/e), a beneficiary outside a)–c) gets 5 000 € on an eligible
  expense of 5 000 € but less for any expense between 5 000,01 € and 9 999,99 €.
* `durabilidade_sem_prorrogacao`: without an extension, the operation must end within 24 months
  (art. 14 n.º 2), so the "se tal termo ultrapassar os cinco anos" branch of art. 9 f)/g) is
  reachable only after an extension under art. 14 n.º 3 (both periods taken from the same
  acceptance date).
* Art. 6 n.º 3 and art. 15 n.º 13 are revoked.

## Left out
Art. 6 n.º 2 is encoded only as a completeness check of the despacho. Art. 9 n.º 1 opening (duties of
art. 24.º of DL 159/2014), art. 10 n.º 1 (modalities of art. 7.º of DL 159/2014), art. 12 n.º 4
(selection criteria), art. 13 n.º 1 and art. 15 n.ºs 1–2 (electronic procedure), art. 19 n.ºs 1, 2
and 6 (EU regulations, anexo II, recovery rules) are references to other texts.
-/

namespace Law.Acts.Portaria_199_2015.P007
open Law Law.Date Law.Prazos
open Law.LGT.Deadlines (addYears)

/-- `omega` after reading `Cents` and `Rate` as `Int`. -/
local macro "omegaC" : tactic => `(tactic| (simp only [Cents, Rate] at *; omega))

/-! ## Art. 6 — eligibility of operations -/

/-- Facts of an operation relevant to art. 6 n.º 1. -/
structure Operacao6 where
  /-- a) holdings or collective infrastructures in a zone hit by a catastrophe recognised by despacho -/
  zonaReconhecida : Bool
  /-- b) damage, in cents -/
  dano : Cents
  /-- b) agricultural potential, in cents -/
  potencial : Cents
  /-- b) damage confirmed by the DRAP through a site visit -/
  confirmadoDRAP : Bool
  /-- c) includes the typologies of intervention and type of capital eligible -/
  incluiTipologias : Bool

/-- Source: Portaria 199/2015 [decreto] art. 6 n.º 1 a)–c) (vigor 2016-03-29). Eligible operation:
recognised zone, damage "superiores a 30 %" of the agricultural potential confirmed by DRAP visit,
eligible typologies. -/
def elegivel6 (o : Operacao6) : Bool :=
  o.zonaReconhecida && decide (o.potencial * 30 < o.dano * 100) && o.confirmadoDRAP
    && o.incluiTipologias

/-- Damage of exactly 30 % of the potential is not enough ("superiores"). -/
theorem trinta_por_cento_exatos_nao (o : Operacao6) (h : o.dano * 100 = o.potencial * 30) :
    elegivel6 o = false := by
  simp only [elegivel6]
  have : ¬ (o.potencial * 30 < o.dano * 100) := by omegaC
  simp [this]

/-- What the despacho of art. 6 n.º 1 a) must define (art. 6 n.º 2 a)–i)). -/
structure Despacho6 where
  tipoCapital : Bool
  tipologias : Bool
  areaGeografica : Bool
  prazosDeclaracoesPrejuizo : Bool
  prazosCandidaturas : Bool
  dotacao : Bool
  formaLimiteNivel : Bool
  maxCandidaturasPorBeneficiario : Bool
  criteriosEspecificos : Bool

/-- Source: Portaria 199/2015 [decreto] art. 6 n.º 2 a)–h) (vigor 2016-03-29). The despacho is complete
when it defines a)–h); i) ("eventuais critérios específicos") is optional. -/
def Despacho6.completo (d : Despacho6) : Bool :=
  d.tipoCapital && d.tipologias && d.areaGeografica && d.prazosDeclaracoesPrejuizo
    && d.prazosCandidaturas && d.dotacao && d.formaLimiteNivel && d.maxCandidaturasPorBeneficiario

/-! ## Art. 14 — execution (needed by art. 9) -/

/-- Source: Portaria 199/2015 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Execution may start only
after (on or after the date of) the DRAP confirmation of art. 6 n.º 1 b); no confirmation, no start. -/
def inicioPermitido (confirmacao : Option Date) (inicio : Date) : Bool :=
  match confirmacao with
  | none => false
  | some c => decide (c ≤ inicio)

/-- Source: Portaria 199/2015 [decreto] art. 14 n.ºs 2–3 (vigor 1900-01-01). Last day to start the
physical execution: 6 months from the authenticated submission of the termo de aceitação, or the
date of an extension granted by the gestor. -/
def prazoInicio (termo : Date) (prorrogacao : Option Date) : Date :=
  prorrogacao.getD (addMonths termo 6)

/-- Source: Portaria 199/2015 [decreto] art. 14 n.ºs 2–3 (vigor 1900-01-01). Last day to conclude the
physical execution: 24 months from the authenticated submission of the termo, or as extended. -/
def prazoConclusao (termo : Date) (prorrogacao : Option Date) : Date :=
  prorrogacao.getD (addMonths termo 24)

/-- Source: Portaria 199/2015 [decreto] art. 14 n.ºs 2–3 (vigor 1900-01-01). Start and conclusion
within their (possibly extended) periods. -/
def execucaoNoPrazo (termo inicio conclusao : Date) (prorInicio prorConclusao : Option Date) : Bool :=
  decide (inicio ≤ prazoInicio termo prorInicio) && decide (conclusao ≤ prazoConclusao termo prorConclusao)

/-! ## Art. 9 — duties of beneficiaries -/

/-- Source: Portaria 199/2015 [decreto] art. 9 n.º 1 f)–g) (vigor 2018-11-27). End of the durability
period: five years from the acceptance of the support, or the conclusion of the operation if later. -/
def fimDurabilidade (aceitacao conclusao : Date) : Date :=
  if addYears aceitacao 5 < conclusao then conclusao else addYears aceitacao 5

/-- Source: Portaria 199/2015 [decreto] art. 9 n.º 1 g) (vigor 2018-11-27). Breach: leasing or selling
cofinanced equipment or facilities within the durability period without prior authorisation. -/
def violaG (aceitacao conclusao : Date) (locacaoOuAlienacao : Option Date) (autorizado : Bool) : Bool :=
  match locacaoOuAlienacao with
  | none => false
  | some d => decide (d ≤ fimDurabilidade aceitacao conclusao) && !autorizado

/-- Source: Portaria 199/2015 [decreto] art. 9 n.º 1 f) (vigor 2018-11-27). Breach: the activity (or
its legal conditions) ceases before the end of the durability period. -/
def violaF (aceitacao conclusao : Date) (cessacao : Option Date) : Bool :=
  match cessacao with
  | none => false
  | some d => decide (d < fimDurabilidade aceitacao conclusao)

/-- Source: Portaria 199/2015 [decreto] art. 9 n.º 1 j) and n.º 2 (vigor 2018-11-27). The start of
physical execution is proved by a payment request other than an advance, within the start period
(read as art. 14 n.º 2, extendable); operations wholly under simplified costs are exempt. -/
def cumpreJ (termo : Date) (prorrogacao : Option Date) (soCustosSimplificados : Bool)
    (pedidoNaoAdiantamento : Option Date) : Bool :=
  soCustosSimplificados ||
    match pedidoNaoAdiantamento with
    | none => false
    | some d => decide (d ≤ prazoInicio termo prorrogacao)

/-- The other duties of art. 9 n.º 1, as facts. -/
structure Deveres9 where
  executaNosTermos : Bool          -- a)
  cumpreLegislacao : Bool          -- b)
  publicita : Bool                 -- c)
  situacaoRegularizada : Bool      -- d), checked at each payment request
  contabilidade : Bool             -- e)
  contaBancariaUnica : Bool        -- h)
  justificacaoContaUnica : Bool    -- h) "exceto em situações devidamente justificadas"
  transparencia : Bool             -- i)

/-- Source: Portaria 199/2015 [decreto] art. 9 n.º 1 a)–j) (vigor 2018-11-27). All duties of the
article are met. -/
def cumpre9 (d : Deveres9) (aceitacao conclusao termo : Date) (locacao : Option Date)
    (autorizado : Bool) (cessacao : Option Date) (prorrogacao : Option Date)
    (soSimplificados : Bool) (pedido : Option Date) : Bool :=
  d.executaNosTermos && d.cumpreLegislacao && d.publicita && d.situacaoRegularizada
    && d.contabilidade && (d.contaBancariaUnica || d.justificacaoContaUnica) && d.transparencia
    && !violaF aceitacao conclusao cessacao && !violaG aceitacao conclusao locacao autorizado
    && cumpreJ termo prorrogacao soSimplificados pedido

theorem daysInMonth_le (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Without an extension the operation ends within 24 months, before the five years of art. 9 f)/g)
end, so the durability period is exactly five years. -/
theorem durabilidade_sem_prorrogacao (t c : Date) (hm1 : 1 ≤ t.m) (hm2 : t.m ≤ 12)
    (hc : c ≤ prazoConclusao t none) : fimDurabilidade t c = addYears t 5 := by
  have h1 := daysInMonth_le (t.y + 5) t.m
  have h2 := daysInMonth_le (t.y + (t.m - 1 + 24) / 12) ((t.m - 1 + 24) % 12 + 1)
  have e1 : (t.m - 1 + 24) / 12 = 2 := by omega
  have e2 : (t.m - 1 + 24) % 12 + 1 = t.m := by omega
  rw [e1, e2] at h2
  have h3 := Nat.min_le_right t.d (daysInMonth (t.y + 2) t.m)
  have hk : ¬ (addYears t 5 < c) := by
    have hc' : c.key ≤ (addMonths t 24).key := hc
    show ¬ ((addYears t 5).key < c.key)
    simp only [addMonths, addYears, key, e1, e2] at hc' ⊢
    omega
  simp [fimDurabilidade, hk]

/-! ## Art. 10 — level of support -/

/-- The beneficiary's situation under art. 10 n.º 2. -/
structure Perfil10 where
  /-- a) holds insurance cover for insurable risks -/
  seguro : Bool
  /-- b) farmers' organisation managing collective infrastructures -/
  organizacaoColetiva : Bool
  /-- c) specific typology defined in the despacho of art. 6 n.º 2 -/
  tipologiaEspecifica : Bool

inductive Leitura10 | maisFavoravel | ordem
  deriving DecidableEq, Repr

/-- 5 000 € in cents. -/
def limite100 : Cents := 500000

/-- Source: Portaria 199/2015 [decreto] art. 10 n.º 2 a)–e) (vigor 2018-08-21). Support rate: 80 % (a, b),
85 % (c), 100 % if the eligible expense is ≤ 5 000 € (d), 50 % otherwise (e); overlaps resolved by
the most favourable rate or by the first listed alínea. -/
def taxa10 (l : Leitura10) (p : Perfil10) (despesa : Cents) : Rate :=
  let d := decide (despesa ≤ limite100)
  match l with
  | .ordem =>
    if p.seguro then 80000 else if p.organizacaoColetiva then 80000
    else if p.tipologiaEspecifica then 85000 else if d then 100000 else 50000
  | .maisFavoravel =>
    if d then 100000 else if p.tipologiaEspecifica then 85000
    else if p.seguro || p.organizacaoColetiva then 80000 else 50000

/-- Source: Portaria 199/2015 [decreto] art. 10 n.º 2 (vigor 2018-08-21). Support amount (rounded down). -/
def apoio10 (l : Leitura10) (p : Perfil10) (despesa : Cents) : Cents :=
  despesa * taxa10 l p despesa / 100000

/-- The two readings differ: an insured beneficiary with 5 000 € of expense gets 4 000 € or 5 000 €. -/
theorem leituras_10_divergem :
    apoio10 .ordem ⟨true, false, false⟩ 500000 = 400000 ∧
    apoio10 .maisFavoravel ⟨true, false, false⟩ 500000 = 500000 := by
  decide

/-- Cliff of d)/e): outside a)–c), any expense between 5 000,01 € and 9 999,99 € gets less than an
expense of exactly 5 000 €, under both readings. -/
theorem degrau_5000 (l : Leitura10) (x : Cents) (h1 : limite100 < x) (h2 : x < 1000000) :
    apoio10 l ⟨false, false, false⟩ x < apoio10 l ⟨false, false, false⟩ limite100 := by
  unfold limite100 at *
  have hx : ¬ (x ≤ 500000) := by omegaC
  cases l <;> simp [apoio10, taxa10, hx, limite100] <;> omegaC

/-! ## Art. 12 — analysis and decision -/

/-- Source: Portaria 199/2015 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Last day for the opinion: 45
working days from the closing date for applications. -/
def prazoParecer (C : Cal) (fimCandidaturas : Nat) : Nat := cpaEnd C false fimCandidaturas 45

/-- Source: Portaria 199/2015 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Last day for the decision:
60 working days from the closing date for applications. -/
def prazoDecisao (C : Cal) (fimCandidaturas : Nat) : Nat := cpaEnd C false fimCandidaturas 60

/-- Source: Portaria 199/2015 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Last day to communicate the
decision: 5 working days from its issue. -/
def prazoComunicacao (C : Cal) (emissao : Nat) : Nat := cpaEnd C false emissao 5

/-- Source: Portaria 199/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Ground for non-approval:
documents or elements requested and not delivered, or no answer. -/
def fundamentoNaoAprovacao12 (solicitados entregues : Bool) : Bool := solicitados && !entregues

/-- Source: Portaria 199/2015 [decreto] art. 12 n.ºs 5–6 (vigor 1900-01-01). The final decision is
regular if the applicant was heard, the management committee was heard, and it is taken in time. -/
def decisaoRegular12 (C : Cal) (fimCandidaturas data : Nat) (audiencia comissao : Bool) : Bool :=
  audiencia && comissao && decide (data ≤ prazoDecisao C fimCandidaturas)

/-- The opinion deadline never falls after the decision deadline, for every calendar. -/
theorem parecer_antes_decisao (C : Cal) (s : Nat) : prazoParecer C s ≤ prazoDecisao C s := by
  unfold prazoParecer prazoDecisao cpaEnd
  simp only [Bool.false_eq_true, if_false]
  exact roll_mono _ (addC_mono_k _ _ (by omega))

/-! ## Art. 13 — acceptance -/

/-- Source: Portaria 199/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The approval lapses if the
termo de aceitação is not submitted within 30 working days, unless a justified reason not imputable
to the beneficiary is accepted by the managing authority. -/
def caducaAprovacao (C : Cal) (inicio : Nat) (submissao : Option Nat)
    (motivoNaoImputavel aceiteAG : Bool) : Bool :=
  let fora := match submissao with
    | none => true
    | some d => decide (cpaEnd C false inicio 30 < d)
  fora && !(motivoNaoImputavel && aceiteAG)

/-! ## Art. 15 — payment requests -/

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 4 (vigor 2025-05-27). Advance against guarantee:
at most 50 % of the approved public expense, guarantee of 100 % of the advance. -/
def adiantamentoValido (despesaPublica adiantamento garantia : Cents) : Bool :=
  decide (0 ≤ adiantamento) && decide (adiantamento * 100 ≤ despesaPublica * 50)
    && decide (adiantamento ≤ garantia)

/-- The advance chosen; n.º 5 is "em alternativa" to n.º 4, so only one may be chosen. -/
inductive Adiantamento
  | nenhum
  | comGarantia (montante garantia : Cents)
  | contraFatura
  deriving Repr

/-- Source: Portaria 199/2015 [decreto] art. 15 n.ºs 4–5 (vigor 2025-05-27). The advance option is
admissible (an invoice advance requires the beneficiary's express option before IFAP). -/
def adiantamentoAdmissivel (despesaPublica : Cents) (opcaoExpressa : Bool) : Adiantamento → Bool
  | .nenhum => true
  | .comGarantia a g => adiantamentoValido despesaPublica a g
  | .contraFatura => opcaoExpressa

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 6 (vigor 2025-05-27). Last day to regularise an
invoice advance: 45 working days after receipt. -/
def prazoRegularizacao (C : Cal) (recebimento : Nat) : Nat := cpaEnd C false recebimento 45

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 7 (vigor 2025-05-27). Without regularisation, the
advance is repaid within 30 working days (read as counted from the end of the n.º 6 period). -/
def prazoReposicao (C : Cal) (recebimento : Nat) : Nat :=
  cpaEnd C false (prazoRegularizacao C recebimento) 30

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 7 (vigor 2025-05-27). Days of late interest due on
an unregularised invoice advance repaid on day `reposicao`: from the payment of the advance. -/
def diasJuros (regularizado : Bool) (pagamento reposicao : Nat) : Nat :=
  if regularizado then 0 else reposicao - pagamento

/-- Means of payment of an expense. -/
inductive Meio | transferencia | debito | cheque | numerario
  deriving DecidableEq, Repr

/-- Source: Portaria 199/2015 [decreto] art. 15 n.ºs 3 and 10 (vigor 2025-05-27). An expense counts
only if paid by transfer, debit or cheque proved by bank statement; not applicable to simplified
costs. -/
def despesaAceite (simplificados : Bool) (m : Meio) (extrato : Bool) : Bool :=
  simplificados || (m != .numerario && extrato)

/-- Source: Portaria 199/2015 [decreto] art. 15 n.ºs 8 and 10 (vigor 2025-05-27). The last instalment
is at least 20 % of the total eligible expense (not for simplified costs). -/
def ultimaPrestacaoOk (simplificados : Bool) (ultima total : Cents) : Bool :=
  simplificados || decide (total * 20 ≤ ultima * 100)

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 9 (vigor 2025-05-27). At most five payment requests
per approved application, the advance not included. -/
def numeroPedidosOk (pedidosNaoAdiantamento : Nat) : Bool := pedidosNaoAdiantamento ≤ 5

/-- Source: Portaria 199/2015 [decreto] art. 15 n.ºs 11–12 (vigor 2025-05-27). Last day for the last
payment request: 90 days from conclusion (continuous, or CPA counting if `cpa`), or as extended by
IFAP; later requests are rejected. -/
def prazoUltimoPedido (C : Cal) (cpa : Bool) (conclusao : Nat) (prorrogacao : Option Nat) : Nat :=
  prorrogacao.getD (if cpa then cpaEnd C false conclusao 90 else conclusao + 90)

/-- Source: Portaria 199/2015 [decreto] art. 15 n.º 11 (vigor 2025-05-27). The last request is rejected
if submitted after its deadline. -/
def ultimoPedidoIndeferido (C : Cal) (cpa : Bool) (conclusao : Nat) (prorrogacao : Option Nat)
    (submissao : Nat) : Bool :=
  decide (prazoUltimoPedido C cpa conclusao prorrogacao < submissao)

/-- The repayment deadline of n.º 7 always falls after the regularisation deadline of n.º 6. -/
theorem reposicao_depois_regularizacao (C : Cal) (r : Nat) :
    prazoRegularizacao C r < prazoReposicao C r := by
  unfold prazoReposicao cpaEnd
  have h1 := addC_ge C.biz (prazoRegularizacao C r) 30
  have h2 := roll_ge C.opn (addC C.biz (prazoRegularizacao C r) 30)
  simp only [Bool.false_eq_true, if_false]
  omega

/-! ## Art. 19 — reductions and exclusions -/

inductive Leitura19 | incluida | acresce
  deriving DecidableEq, Repr

/-- Source: Portaria 199/2015 [decreto] art. 19 n.º 5 (vigor 2018-11-27). Payments after a breach, at
the last payment request, of a mandatory selection criterion: cut by 25 %, the majoração being lost
either within that 25 % (`incluida`: cut of max(25 %, majoração)) or on top of it (`acresce`). -/
def pagamentosApos19_5 (l : Leitura19) (incumpre : Bool) (pagamentos majoracao : Cents) : Cents :=
  if !incumpre then pagamentos else
  match l with
  | .incluida => pagamentos - max (pagamentos * 25 / 100) majoracao
  | .acresce => (pagamentos - majoracao) - (pagamentos - majoracao) * 25 / 100

/-- With a majoração of 100 € on 1 000 € of payments, one reading leaves 750 €, the other 675 €. -/
theorem leituras_19_5_divergem :
    pagamentosApos19_5 .incluida true 100000 10000 = 75000 ∧
    pagamentosApos19_5 .acresce true 100000 10000 = 67500 := by
  constructor <;> decide +kernel

/-- Outcome of art. 19 n.º 4. -/
inductive Efeito19_4 | nenhum | exclusaoCandidatura | anulacaoEDevolucaoTotal
  deriving DecidableEq, Repr

/-- Source: Portaria 199/2015 [decreto] art. 19 n.º 4 (vigor 2018-11-27). Omitted or false information
for the selection criteria excludes the application, or, once approved, annuls the approval with
return of all support received. -/
def efeito19_4 (informacaoFalsaOuOmitida aprovada : Bool) : Efeito19_4 :=
  if !informacaoFalsaOuOmitida then .nenhum
  else if aprovada then .anulacaoEDevolucaoTotal else .exclusaoCandidatura

/-- Source: Portaria 199/2015 [decreto] art. 19 n.ºs 3 and 7 (vigor 2018-11-27). Grounds that may
(not must) lead to returning all support (ineligibility, n.º 3) or revoking it (no proof of start
under art. 9 n.º 1 j) / n.º 2, n.º 7). -/
def podeDevolverTotalidade (incumpreElegibilidade : Bool) : Bool := incumpreElegibilidade
def podeRevogar19_7 (termo : Date) (prorrogacao : Option Date) (soSimplificados : Bool)
    (pedido : Option Date) : Bool :=
  !cumpreJ termo prorrogacao soSimplificados pedido

end Law.Acts.Portaria_199_2015.P007
