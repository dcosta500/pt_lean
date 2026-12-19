import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 183/2024 (PEPAC — preparatory / running support to the GAL for the EDL), part 7

## Articles formalized
[decreto] 7 (form, level and limit of support: reimbursement of direct staff costs at 100 % plus a flat rate of 40 %
of them, capped by the aviso's per-GAL limit), 11 (deadlines for the opinion, the decision and its communication;
non-response as a ground for non-approval), 12 (30 working-day deadline for the termo de aceitação, lapse unless a
justified reason not attributable to the beneficiary is accepted), 13 (decidable beneficiary obligations: document
retention, no lease/sale for 5 years, no interruption over 90 days, tax/contributory status at each payment request,
proof of start by a non-advance payment request), 14 (six-month start deadline), 16 (payment requests: payment means,
advance ≤ 20 % with a 100 % guarantee, proportional regularisation, ≤ 9 requests a year, last request deadlines),
17 (45 working-day opinion deadline), 20 (reductions: proportional plus additional reduction above a 10 % gap, capped
at full recovery).
Triaged: none.

## Modelling choices and readings
* Money in cents; amounts that the article multiplies by a percentage are kept exact in units of 10⁻⁵ cent
  (`Law.scaled`, rates in milli-percent), since the text never says how to round.
* "dias úteis" are counted with `Law.Prazos.addC` over an input working-day predicate `util : Nat → Bool` on day
  numbers (`Date.toDays`), start day excluded; "dias seguidos" are plain day additions; months use
  `Law.Prazos.addMonths` (corresponding day, or last day of the month).
* Art. 7: the two forms of n.º 2 are read as cumulative components of one support: staff costs reimbursed at the 100 %
  level of n.º 5, plus the flat rate of n.º 4 (40 % of the same staff costs). The total is 140 % of staff costs,
  capped by the per-GAL limit of n.º 6 (a parameter from the aviso). The EU regulation cited in n.º 4 is not in the DB
  and is not relied on.
* Art. 11 n.º 2 and art. 17 n.º 2: missing documents / no reply are a *ground* ("fundamento") for non-approval, i.e.
  they permit, not compel, refusal: `podeNaoAprovar`.
* Art. 13 n.º 1 d): the retention end is the later of 3 years after the closure-related date and the end of any longer
  national / State-aid period (an `Option`). Years are added to the calendar year (anniversary day).
* Art. 14 n.º 3 allows extending "os prazos previstos no número anterior", but n.º 2 states no period (conclusion is
  the delivery of the final report); read literally the extension power of art. 14 is empty, and the six-month start
  deadline of n.º 1 is extendable only through art. 13 n.º 3 (which covers the start-proof deadline of 13 n.º 2 a)).
  Since that route exists, this drafting slip is a note, not a finding. `inicioPrazo` takes the 13 n.º 3 extension.
* Art. 16 n.º 5: "de forma proporcional" read as deducting from each request the share of the advance equal to the
  request's share of the approved public expenditure (`regularizacao`, exact units).
* Art. 16 n.ºs 7 and 10: in the closure year both deadlines apply; the binding one is the earlier
  (`ultimoPedidoLimite`). The n.º 8 extension is read as applying to n.º 7 only, as it says.
* Art. 20 n.º 3: "diferença … superior a 10 %" has no stated base; reading A measures it against the validated amount,
  reading B against the declared amount. `reducao_leituras_diferem` gives the case where they differ (declared 111,
  validated 100). The additional reduction equals the difference itself; n.º 4 caps the total reduction at the full
  support (`apoioFinal`). `reducao_cliff`: one cent past the threshold doubles the reduction — a designed penalty,
  noted, not a finding.

## Findings
None.

## Left out
Art. 7 n.º 3 conditions "a definir em orientação técnica"; the content of annex I (reductions and exclusions) and of
Portaria 54-L/2023; the qualitative obligations of art. 13 (publicity, access, accounting, transparency, public
procurement, reports); the procedures of IFAP and the CPA hearing of art. 11 n.º 5 beyond its ordering (decision only
after hearing).
-/

namespace Law.Acts.Portaria_183_2024.P007

open Law Law.Prazos

/-! ## Art. 7 — form, level and limit -/

/-- Source: Portaria 183/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The two forms of support. -/
inductive Forma where
  | reembolso   -- a) reimbursement of eligible costs actually incurred
  | taxaFixa    -- b) flat rate
  deriving DecidableEq, Repr

/-- Source: Portaria 183/2024 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Flat rate: 40 % of direct staff costs. -/
def taxaFixaRate : Rate := 40000

/-- Source: Portaria 183/2024 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Support level of the n.º 3 costs: 100 %. -/
def nivelApoio : Rate := 100000

/-- Source: Portaria 183/2024 [decreto] art. 7 n.ºs 3–6 (vigor 1900-01-01). Support (units of 10⁻⁵ cent) for direct
staff costs `pessoal`: 100 % reimbursement plus the 40 % flat rate, capped by the per-GAL limit `limiteGAL` of the
aviso (in cents). -/
def apoio (pessoal limiteGAL : Cents) : Int :=
  min (scaled pessoal nivelApoio + scaled pessoal taxaFixaRate) (limiteGAL * 100000)

/-- Source: Portaria 183/2024 [decreto] art. 7 n.ºs 3–4 (vigor 1900-01-01). Component by form. -/
def componente (f : Forma) (pessoal : Cents) : Int :=
  match f with
  | .reembolso => scaled pessoal nivelApoio
  | .taxaFixa => scaled pessoal taxaFixaRate

/-- Uncapped, the support is exactly 140 % of staff costs. -/
theorem apoio_140 (p lim : Cents) (h : p * 140000 ≤ lim * 100000) : apoio p lim = p * 140000 := by
  unfold apoio scaled nivelApoio taxaFixaRate; unfold Cents at *; omega

/-- The aviso cap binds exactly when 140 % of staff costs exceeds it. -/
theorem apoio_cap (p lim : Cents) (h : lim * 100000 < p * 140000) : apoio p lim = lim * 100000 := by
  unfold apoio scaled nivelApoio taxaFixaRate; unfold Cents at *; omega

theorem apoio_mono (p q lim : Cents) (h : p ≤ q) : apoio p lim ≤ apoio q lim := by
  unfold apoio scaled nivelApoio taxaFixaRate; unfold Cents at *; omega

/-! ## Art. 11 — analysis and decision of applications -/

/-- Source: Portaria 183/2024 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Opinion within 45 working days of the
application deadline `limite`. -/
def parecerLimite (util : Nat → Bool) (limite : Nat) : Nat := addC util limite 45

/-- Source: Portaria 183/2024 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the
application deadline. -/
def decisaoLimite (util : Nat → Bool) (limite : Nat) : Nat := addC util limite 60

/-- Source: Portaria 183/2024 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Communication within 5 working days of
the decision date. -/
def comunicacaoLimite (util : Nat → Bool) (decisao : Nat) : Nat := addC util decisao 5

/-- Source: Portaria 183/2024 [decreto] art. 11 n.ºs 5–6 (vigor 1900-01-01). A decision is regular when taken after
the hearing (n.º 5), after hearing the comissão de gestão, and within the 60 working days. -/
def decisaoRegular (util : Nat → Bool) (limite audiencia decisao : Nat) (ouvidaComissao : Bool) : Bool :=
  decide (audiencia < decisao) && ouvidaComissao && decide (decisao ≤ decisaoLimite util limite)

/-- Source: Portaria 183/2024 [decreto] art. 11 n.º 2 (vigor 1900-01-01) and art. 17 n.º 2 (vigor 1900-01-01).
Missing documents or no reply, when they were requested, is a ground (not an obligation) for non-approval. -/
def podeNaoAprovar (solicitado entregue : Bool) : Bool := solicitado && !entregue

/-- The opinion deadline is always strictly before the decision deadline, for every calendar. -/
theorem parecer_antes_decisao (util : Nat → Bool) (l : Nat) : parecerLimite util l < decisaoLimite util l :=
  addC_strict util l (by decide)

/-- A decision on the last day is communicated at the latest 65 working days after the application deadline. -/
theorem comunicacao_65 (util : Nat → Bool) (l : Nat) :
    comunicacaoLimite util (decisaoLimite util l) = addC util l 65 := by
  unfold comunicacaoLimite decisaoLimite; rw [← addC_add]

/-! ## Art. 12 — termo de aceitação -/

/-- Source: Portaria 183/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Deadline: 30 working days from the
notification that the termo is available. -/
def aceitacaoLimite (util : Nat → Bool) (notificacao : Nat) : Nat := addC util notificacao 30

/-- Source: Portaria 183/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The approval lapses if the termo is not
submitted by the deadline (`submissao = none` means never), unless a justified reason, not attributable to the
beneficiary, is accepted by the managing authority. -/
def caduca (util : Nat → Bool) (notificacao : Nat) (submissao : Option Nat)
    (motivoJustificado imputavelBenef aceitePelaAG : Bool) : Bool :=
  let late := match submissao with
    | none => true
    | some s => decide (aceitacaoLimite util notificacao < s)
  late && !(motivoJustificado && !imputavelBenef && aceitePelaAG)

/-! ## Art. 13 — obligations (decidable parts) -/

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Source: Portaria 183/2024 [decreto] art. 13 n.º 1 d) (vigor 1900-01-01). End of document retention: 3 years from
the closure / Commission-acceptance date, or a longer national or State-aid period if any. -/
def retencaoFim (encerramento : Date) (outro : Option Date) : Date :=
  let base := addYears encerramento 3
  match outro with
  | some o => if base < o then o else base
  | none => base

/-- Source: Portaria 183/2024 [decreto] art. 13 n.º 2 h) (vigor 1900-01-01). Leasing or selling co-financed equipment
or premises breaches the obligation if done within 5 years of the last payment without prior authorisation. -/
def violaAlienacao (ultimoPagamento acto : Date) (autorizacaoPrevia : Bool) : Bool :=
  decide (acto < addYears ultimoPagamento 5) && !autorizacaoPrevia

/-- Source: Portaria 183/2024 [decreto] art. 13 n.º 2 i) and n.º 3 (vigor 1900-01-01). Interruption of execution over
90 consecutive days breaches, unless an extension was authorised (then up to `prorrogacao` more days). -/
def violaInterrupcao (diasInterrupcao prorrogacao : Nat) : Bool := decide (90 + prorrogacao < diasInterrupcao)

/-- A payment request (art. 13 n.º 2 a), g); art. 16). -/
structure PedidoPagamento where
  data : Nat
  adiantamento : Bool
  situacaoRegularizada : Bool

/-- Source: Portaria 183/2024 [decreto] art. 13 n.º 2 a) and n.º 3 (vigor 1900-01-01). Start of physical execution is
proved by a payment request that is not the advance, submitted within the (possibly extended) deadline. -/
def inicioComprovado (prazo : Nat) (pedidos : List PedidoPagamento) : Bool :=
  pedidos.any (fun p => !p.adiantamento && decide (p.data ≤ prazo))

/-- Source: Portaria 183/2024 [decreto] art. 13 n.º 2 g) (vigor 1900-01-01). Tax and contributory status must be
regularised, checked at each payment request. -/
def situacaoOK (pedidos : List PedidoPagamento) : Bool := pedidos.all (·.situacaoRegularizada)

/-- An advance request alone never proves the start. -/
theorem adiantamento_nao_comprova (prazo d : Nat) (r : Bool) :
    inicioComprovado prazo [⟨d, true, r⟩] = false := by
  simp [inicioComprovado]

/-! ## Art. 14 — execution -/

/-- Source: Portaria 183/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01) with art. 13 n.º 3 (vigor 1900-01-01).
Physical and financial execution must start within 6 months of the authenticated submission of the termo de
aceitação, plus any extension (in days) authorised by the president under 13 n.º 3. -/
def inicioPrazo (submissaoTermo : Date) (prorrogacaoDias : Nat) : Nat :=
  (addMonths submissaoTermo 6).toDays + prorrogacaoDias

/-! ## Art. 16 — payment requests -/

/-- Means of payment of an expense. -/
inductive Meio where
  | transferencia | debito | cheque | numerario | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 183/2024 [decreto] art. 16 n.ºs 3 and 9 (vigor 1900-01-01). Only expenses paid by transfer,
direct debit or cheque, shown on the operation's bank-account statement, are accepted — except for the flat-rate
form (art. 7 n.º 4), to which n.ºs 2–3 do not apply. -/
def despesaAceite (f : Forma) (m : Meio) (comprovadaExtrato : Bool) : Bool :=
  match f with
  | .taxaFixa => true
  | .reembolso => (m == .transferencia || m == .debito || m == .cheque) && comprovadaExtrato

/-- Source: Portaria 183/2024 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Maximum advance: 20 % of the approved public
expenditure (10⁻⁵ cent). -/
def adiantamentoMax (despesaPublica : Cents) : Int := scaled despesaPublica 20000

/-- Source: Portaria 183/2024 [decreto] art. 16 n.º 4 (vigor 1900-01-01). An advance request is admissible when within
20 % and backed by a guarantee in favour of IFAP of at least 100 % of the advance. -/
def adiantamentoOK (despesaPublica adiantamento garantia : Cents) : Bool :=
  decide (adiantamento * 100000 ≤ adiantamentoMax despesaPublica) && decide (adiantamento ≤ garantia)

/-- Source: Portaria 183/2024 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Proportional regularisation: each request
deducts the share of the advance equal to its share of the approved public expenditure (exact, as a fraction
`adiantamento * pedido / despesaPublica`; returned as numerator, denominator `despesaPublica`). -/
def regularizacao (adiantamento pedido : Cents) : Int := adiantamento * pedido

/-- Requests summing to the approved expenditure regularise the advance in full (numerators add up). -/
theorem regularizacao_total (a p q : Cents) :
    regularizacao a p + regularizacao a q = regularizacao a (p + q) := by
  unfold regularizacao; rw [Int.mul_add]

/-- Source: Portaria 183/2024 [decreto] art. 16 n.º 6 (vigor 1900-01-01). At most nine payment requests a year, the
advance not counted. `pedidosAno` lists the requests of one year. -/
def numeroPedidosOK (pedidosAno : List PedidoPagamento) : Bool :=
  decide ((pedidosAno.filter (fun p => !p.adiantamento)).length ≤ 9)

/-- Same day, `k` months earlier (last day of the month if shorter). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 183/2024 [decreto] art. 16 n.ºs 7, 8 and 10 (vigor 1900-01-01). Deadline (day number) of the
last payment request: 90 consecutive days after conclusion, extendable by IFAP (n.º 8); in the closure year of the
PEPAC, also no later than six months before the closure date (n.º 10, not extendable). -/
def ultimoPedidoLimite (conclusao : Nat) (prorrogacaoIFAP : Nat) (encerramento : Option Date) : Nat :=
  let n7 := conclusao + 90 + prorrogacaoIFAP
  match encerramento with
  | some e => min n7 (subMonths e 6).toDays
  | none => n7

/-- Source: Portaria 183/2024 [decreto] art. 16 n.º 7 (vigor 1900-01-01). A late last request is rejected. -/
def ultimoPedidoIndeferido (conclusao prorrogacaoIFAP : Nat) (encerramento : Option Date) (submissao : Nat) : Bool :=
  decide (ultimoPedidoLimite conclusao prorrogacaoIFAP encerramento < submissao)

/-- The closure-year rule only ever shortens the deadline, and an IFAP extension cannot push past it. -/
theorem encerramento_encurta (c x : Nat) (e : Date) :
    ultimoPedidoLimite c x (some e) ≤ (subMonths e 6).toDays ∧
    ultimoPedidoLimite c x (some e) ≤ ultimoPedidoLimite c x none := by
  simp only [ultimoPedidoLimite]; omega

example : subMonths ⟨2030, 8, 31⟩ 6 = ⟨2030, 2, 28⟩ := by decide

/-! ## Art. 17 — analysis of payment requests -/

/-- Source: Portaria 183/2024 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Opinion within 45 working days of the
submission of the payment request. -/
def parecerPagamentoLimite (util : Nat → Bool) (submissao : Nat) : Nat := addC util submissao 45

/-! ## Art. 20 — reductions -/

/-- Base against which the 10 % gap of art. 20 n.º 3 is measured. -/
inductive Base where
  | validado   -- reading A
  | declarado  -- reading B
  deriving DecidableEq, Repr

/-- Source: Portaria 183/2024 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The gap between declared and validated
amounts exceeds 10 % of the chosen base. -/
def excede10 (b : Base) (declarado validado : Cents) : Bool :=
  let base := match b with | .validado => validado | .declarado => declarado
  decide ((declarado - validado) * 10 > base)

/-- Source: Portaria 183/2024 [decreto] art. 20 n.ºs 3–4 (vigor 1900-01-01). Support paid on the declared amount
`declarado` after validation: reduced in proportion to the validated amount, and, above the 10 % gap, by the
difference again; the total reduction never exceeds the full support (n.º 4), so the result is ≥ 0. -/
def apoioFinal (b : Base) (declarado validado : Cents) : Cents :=
  let dif := declarado - validado
  let reducao := dif + (if excede10 b declarado validado then dif else 0)
  max 0 (declarado - min reducao declarado)

/-- Without the n.º 4 cap. -/
def apoioSemTeto (b : Base) (declarado validado : Cents) : Cents :=
  let dif := declarado - validado
  declarado - dif - (if excede10 b declarado validado then dif else 0)

/-- n.º 4 binds: a validated amount under half the declared one would otherwise yield a negative support. -/
theorem teto_necessario : apoioSemTeto .validado 300 100 = -100 ∧ apoioFinal .validado 300 100 = 0 := by decide

/-- The final support is never negative and never above the validated amount (for `0 ≤ validado ≤ declarado`). -/
theorem apoioFinal_bounds (b : Base) (d v : Cents) (h0 : 0 ≤ v) (h1 : v ≤ d) :
    0 ≤ apoioFinal b d v ∧ apoioFinal b d v ≤ v := by
  unfold apoioFinal; unfold Cents at *
  split <;> simp only [] <;> omega

/-- The two readings of the 10 % base differ: declared 111, validated 100. -/
theorem reducao_leituras_diferem :
    apoioFinal .validado 111 100 = 89 ∧ apoioFinal .declarado 111 100 = 100 := by decide

/-- Cliff: one cent past the threshold doubles the reduction (declared 110 vs 111 on validated 100, reading A). -/
theorem reducao_cliff : apoioFinal .validado 110 100 = 100 ∧ apoioFinal .validado 111 100 = 89 := by decide

/-- Reading B is never harsher than reading A (when `0 ≤ validado ≤ declarado`). -/
theorem leituraB_mais_branda (d v : Cents) (h0 : 0 ≤ v) (h1 : v ≤ d) :
    apoioFinal .validado d v ≤ apoioFinal .declarado d v := by
  unfold apoioFinal excede10; unfold Cents at *
  by_cases ha : (d - v) * 10 > v <;> by_cases hb : (d - v) * 10 > d <;> simp [ha, hb] <;> omega

end Law.Acts.Portaria_183_2024.P007
