import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 201/2015 (PDR 2020, irrigation and land-consolidation infrastructure aid): eligibility of operations,
# obligations, support level, decision procedure, acceptance, execution periods, payment requests, reductions

## Articles formalized
6 (eligibility of operations; studies-only operations; 5 % minimum potential water saving and its exclusions),
9 (obligations: five-year holding period, water meter, proof of start, 50 % effective reduction rule and its
exclusions, extension), 10 (non-repayable grant up to 100 %; caps of 1 800 000 € / 800 000 € for studies-only
operations), 13 (20 / 45 / 60 business-day periods, non-approval for missing documents, homologation above
25 M€), 15 (30 business days to submit the acceptance term, caducidade), 16 (6 / 36 months to start / finish),
18 (advance ≤ 50 % with a 100 % guarantee, advance against invoice: 45 + 30 business days, proportional payment,
5 % last instalment, 90-day last request), 22 (full return, exclusion, 25 % reduction, revocation for no proof
of start).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 5 % = 5000, 100 % = 100000). Water saving and
  reduction are percentages of consumption, as `Rate`.
* Business days ("dias úteis") are counted with `Law.Prazos.addC` on a calendar `Cal`, start day excluded; days
  are `Date.toDays` numbers. Months with `Law.Prazos.addMonths`; "cinco anos" = 60 months.
* Judgement facts (justified case, accepted motive, "quando aplicável", authorisations) are `Bool` inputs.
* 6 n.º 1 d) "sem prejuízo do disposto na alínea l) do n.º 1 do artigo 9.º": a meter included in the investment
  satisfies d) even if it is installed only by the physical completion (9 n.º 1 l)).
* 9 n.º 2: "redução efetiva ... mínima de 50 % relativamente à poupança potencial" = effective reduction
  ≥ ½ × potential saving of 6 n.º 3.
* 9 n.º 1 g)/h) count from "aceitação da concessão do apoio" and 16 n.º 2 from "submissão autenticada do termo
  de aceitação"; by 15 n.º 1 the acceptance is made by that submission, so one date `aceitacao` is used.
* 9 n.º 1 m) "prazo definido para o efeito" is read as the 6-month start period of 16 n.º 2; extensions
  (9 n.º 4, 16 n.º 3, 18 n.º 10) are an optional new date, which never shortens the period.
* 15 n.º 2: the text does not say from when the 30 business days run; the start (`notificacao`) is an input.
* 18 n.º 7: the 30 business days for repayment are read as running from the end of the 45 business days of
  n.º 6; interest runs from the payment date. 18 n.º 9: "90 dias" (not "úteis", unlike n.ºs 6–7) is read as
  calendar days.
* 22 n.º 5 "redução ... em 25 %, incluindo a perda de majoração associada": reading A, the majoração is lost and
  the 25 % applies to the rest; reading B, the loss is part of the 25 % reduction. They differ by 75 % of the
  majoração (`reducao22_leituras`).

## Theorems
* `excl6_sub_excl9`: every investment excluded from 6 n.º 3 is also excluded from 9 n.º 2, so the "poupança
  potencial referida no n.º 3 do artigo 6.º" that 9 n.º 2 refers to always exists. `excl9_extra`: the converse
  fails (9 n.º 3 e), already-issued and used water title): such an investment must show ≥ 5 % potential saving but
  need achieve no reduction.
* `reducao_min_global`: when both apply, the effective reduction is at least 2,5 % of consumption.
* `manutencao_sem_prorrogacao`: without an extension, conclusion is always before the five-year mark, so the
  "ou até à data da conclusão ... se esta ultrapassar os cinco anos" branch of 9 n.º 1 g)/h) needs an extension.
* `decisao13_after_parecer`: the decision deadline is exactly 15 business days after the parecer deadline: that is
  all the time left for selection, hearing of the candidates (n.º 6) and the comissão de gestão.
* `reposicao18_75`: an unregularised advance against invoice must be repaid exactly 75 business days after receipt.
* `apoio10_le`: the grant never exceeds the eligible amount nor, for studies-only operations, the caps.

## Notes (not findings)
* 22 n.º 7 refers to "o prazo previsto na alínea m) do n.º 1 do artigo 9.º ou no n.º 2 do artigo 9.º"; 9 n.º 2
  sets no start period (it is the water-reduction rule); the extension of the m) period is in 9 n.º 4. Read
  literally, the m) period (as extended) still carries the rule, so nothing is lost.
* 6 n.º 4 and 9 n.º 3 repeat the same exclusions (9 adds e)); 6 n.º 4 d) "relacionados" vs 9 n.º 3 d)
  "relacionada": a drafting slip.
* 10 n.º 3 caps only studies-only operations (6 n.º 2); operations with works have no cap other than 100 %.

## Findings
None.

## Left out
Procedural references to DL 159/2014, Reg. (UE) 1305/2013, 1306/2013, 640/2014, 809/2014 and DL 195/2012
(other acts); anexo II reductions (22 n.º 2, not in this batch); 13 n.º 1, 5, 8 and 16 n.º 1 (competence and
applicable legislation); 18 n.ºs 1–3 (electronic form, means of payment) are kept only as a `Bool` in `pedido18Ok`.
-/

namespace Law.Acts.Portaria_201_2015.P007

open Law Law.Prazos

/-! ## Art. 6 — eligibility of operations -/

/-- Source: Portaria 201/2015 [decreto] art. 6 n.º 1 a)–d) (vigor 2017-06-08). Conditions of an operation:
fits the objectives of art. 2, investment plan, legal compliance (water abstraction licensing), notified river
basin management plan for the whole area, water meter within the investment (or to install, 9 n.º 1 l)). -/
structure Operacao6 where
  objetivosArt2 : Bool
  planoInvestimento : Bool
  cumpreLegislacao : Bool
  pgbhNotificado : Bool
  medicaoNoInvestimento : Bool

/-- Source: Portaria 201/2015 [decreto] art. 6 n.º 1 (vigor 2017-06-08). All conditions of n.º 1. -/
def condicoes6n1 (o : Operacao6) : Bool :=
  o.objetivosArt2 && o.planoInvestimento && o.cumpreLegislacao && o.pgbhNotificado && o.medicaoNoInvestimento

/-- Source: Portaria 201/2015 [decreto] art. 6 n.º 2 a)–b) (vigor 2017-06-08). Studies-only operations: the
n.º 1 conditions "quando aplicáveis" (`n1Aplicaveis`) and a favourable prior opinion of the Autoridade Nacional
do Regadio when applicable, or, for a DGADR application, a favourable ministerial despacho. -/
def elegivelEstudos6 (n1Aplicaveis : Bool) (candidatoDGADR parecerANRAplicavel parecerANR despacho : Bool) :
    Bool :=
  n1Aplicaveis && (if candidatoDGADR then despacho else (!parecerANRAplicavel || parecerANR))

/-- Exclusions of 6 n.º 4 a)–d) / 9 n.º 3 a)–e): energy efficiency only, creation of a reservoir, reuse of
treated wastewater not affecting the water body, dam safety not directly related to consumption, and (9 only)
hydro-agricultural scheme with a water-use title already issued and used. -/
structure Exclusoes where
  soEficienciaEnergetica : Bool
  reservatorio : Bool
  reutilizacaoAguasResiduais : Bool
  segurancaBarragens : Bool
  tituloJaEmitidoUtilizado : Bool

/-- Source: Portaria 201/2015 [decreto] art. 6 n.º 4 a)–d) (vigor 2017-06-08). Investments not covered by n.º 3. -/
def excl6 (e : Exclusoes) : Bool :=
  e.soEficienciaEnergetica || e.reservatorio || e.reutilizacaoAguasResiduais || e.segurancaBarragens

/-- Source: Portaria 201/2015 [decreto] art. 6 n.º 3 (vigor 2017-06-08). An investment improving existing
irrigation installations or infrastructure must show an ex ante potential water saving of at least 5 %,
unless excluded by n.º 4. -/
def poupanca6Ok (melhoriaRegaExistente : Bool) (e : Exclusoes) (poupancaPotencial : Rate) : Bool :=
  !melhoriaRegaExistente || excl6 e || decide (5000 ≤ poupancaPotencial)

/-- Source: Portaria 201/2015 [decreto] art. 6 n.ºs 1, 3, 4 (vigor 2017-06-08). Eligibility of an operation
other than studies-only. -/
def elegivel6 (o : Operacao6) (melhoria : Bool) (e : Exclusoes) (poupanca : Rate) : Bool :=
  condicoes6n1 o && poupanca6Ok melhoria e poupanca

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 3 a)–e) (vigor 2018-11-27). Investments not covered by
n.º 2 (adds e) to the list of 6 n.º 4). -/
def excl9 (e : Exclusoes) : Bool := excl6 e || e.tituloJaEmitidoUtilizado

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 2 (vigor 2018-11-27). In the water-use title procedure,
if the water body is below "Bom" for quantity reasons, or there is no indication, an investment improving
existing irrigation must reach by physical completion an effective reduction of at least 50 % of the potential
saving of 6 n.º 3, unless excluded by n.º 3. -/
def aplica9n2 (melhoria inferiorBomQuantidade semIndicacao : Bool) (e : Exclusoes) : Bool :=
  melhoria && (inferiorBomQuantidade || semIndicacao) && !excl9 e

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 2 (vigor 2018-11-27). Effective reduction ≥ ½ of the
potential saving, both in milli-percent of consumption. -/
def reducao9Ok (melhoria inferiorBom semIndicacao : Bool) (e : Exclusoes) (poupanca reducaoEfetiva : Rate) :
    Bool :=
  !aplica9n2 melhoria inferiorBom semIndicacao e || decide (poupanca ≤ 2 * reducaoEfetiva)

theorem excl6_sub_excl9 (e : Exclusoes) (h : excl6 e = true) : excl9 e = true := by
  simp [excl9, h]

theorem excl9_extra :
    ∃ e : Exclusoes, excl9 e = true ∧ excl6 e = false ∧
      poupanca6Ok true e 4999 = false ∧ reducao9Ok true true false e 5000 0 = true :=
  ⟨⟨false, false, false, false, true⟩, by decide⟩

/-- Whenever 9 n.º 2 applies, 6 n.º 3 applied too, and together they force a reduction ≥ 2,5 %. -/
theorem reducao_min_global (m ib si : Bool) (e : Exclusoes) (p r : Rate)
    (h9 : aplica9n2 m ib si e = true) (h6 : poupanca6Ok m e p = true)
    (hr : reducao9Ok m ib si e p r = true) : 2500 ≤ r := by
  simp only [aplica9n2, excl9, Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at h9
  obtain ⟨⟨hm, _⟩, hx6, _⟩ := h9
  simp [poupanca6Ok, hm, hx6] at h6
  simp [reducao9Ok, aplica9n2, excl9, hm, hx6] at hr
  have : p ≤ 2 * r := by
    rcases hr with hr | hr
    · simp_all
    · exact hr
  unfold Rate at *; omega

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 1 g)–h) (vigor 2018-11-27). End of the holding period
(keep the activity; no lease or sale of co-financed assets without authorisation): five years from acceptance,
or the conclusion of the operation if later. -/
def fimManutencao9 (aceitacao conclusao : Date) : Date :=
  let f := addMonths aceitacao 60
  if f < conclusao then conclusao else f

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 1 h) (vigor 2018-11-27). A lease or sale on `d` breaches h)
if it falls within the holding period without prior authorisation of the managing authority. -/
def violacao9h (aceitacao conclusao d : Date) (autorizado : Bool) : Bool :=
  decide (aceitacao ≤ d) && decide (d ≤ fimManutencao9 aceitacao conclusao) && !autorizado

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 1 l) (vigor 2018-11-27). The water meter must be installed
(if not yet) by the physical completion of the operation. -/
def medidor9Ok (instalacao? : Option Date) (conclusaoFisica : Date) : Bool :=
  match instalacao? with
  | none => false
  | some d => decide (d ≤ conclusaoFisica)

/-! ## Art. 16 — execution periods (with 9 n.º 1 m), 9 n.º 4) -/

/-- An authorised extension can only lengthen a period. -/
def estende (base : Date) (ext? : Option Date) : Date :=
  match ext? with
  | none => base
  | some d => if base < d then d else base

/-- Source: Portaria 201/2015 [decreto] art. 16 n.ºs 2–3 (vigor 2018-07-12). Start of physical and financial
execution within 6 months of the authenticated submission of the acceptance term, unless extended. -/
def prazoInicio16 (aceitacao : Date) (ext? : Option Date) : Date := estende (addMonths aceitacao 6) ext?

/-- Source: Portaria 201/2015 [decreto] art. 16 n.ºs 2–3 (vigor 2018-07-12). Conclusion within 36 months of
the same date, unless extended. -/
def prazoConclusao16 (aceitacao : Date) (ext? : Option Date) : Date := estende (addMonths aceitacao 36) ext?

/-- Source: Portaria 201/2015 [decreto] art. 9 n.º 1 m) e n.º 4 (vigor 2018-11-27). The start is proved by
a payment request (not an advance) submitted within the start period, possibly extended by the gestor. -/
def inicioComprovado9 (aceitacao : Date) (ext? : Option Date) (pedidoNaoAdiantamento? : Option Date) : Bool :=
  match pedidoNaoAdiantamento? with
  | none => false
  | some d => decide (d ≤ prazoInicio16 aceitacao ext?)

/-- Source: Portaria 201/2015 [decreto] art. 22 n.º 7 (vigor 2018-11-27). Failure to prove the start within
the 9 n.º 1 m) period is a ground that may lead to revocation of the support. -/
def fundamentoRevogacao22 (aceitacao : Date) (ext? : Option Date) (pedido? : Option Date) : Bool :=
  !inicioComprovado9 aceitacao ext? pedido?

private theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

private theorem addMonths_36_lt_60 (t : Date) : addMonths t 36 < addMonths t 60 := by
  show (addMonths t 36).key < (addMonths t 60).key
  have h1 := dim_le (t.y + (t.m - 1 + 36) / 12) ((t.m - 1 + 36) % 12 + 1)
  simp only [addMonths, Date.key]
  have e1 : (t.m - 1 + 60) / 12 = (t.m - 1 + 36) / 12 + 2 := by omega
  have e2 : (t.m - 1 + 60) % 12 = (t.m - 1 + 36) % 12 := by omega
  rw [e1, e2]
  have : min t.d (Date.daysInMonth (t.y + (t.m - 1 + 36) / 12) ((t.m - 1 + 36) % 12 + 1)) ≤ 31 :=
    Nat.le_trans (Nat.min_le_right _ _) h1
  omega

private theorem date_lt_le {a b c : Date} (h1 : a ≤ b) (h2 : b < c) : a < c :=
  Nat.lt_of_le_of_lt h1 h2

private theorem date_not_lt {a b : Date} (h : a < b) : ¬ b < a := fun h' => Nat.lt_asymm h h'

/-- Without an extension, the conclusion falls before the five-year mark, so the holding period always ends
exactly five years after acceptance. -/
theorem manutencao_sem_prorrogacao (aceitacao conclusao : Date)
    (h : conclusao ≤ prazoConclusao16 aceitacao none) :
    fimManutencao9 aceitacao conclusao = addMonths aceitacao 60 := by
  have hlt : conclusao < addMonths aceitacao 60 := date_lt_le h (addMonths_36_lt_60 aceitacao)
  simp [fimManutencao9, date_not_lt hlt]

/-! ## Art. 10 — form, level and limit of support -/

/-- Source: Portaria 201/2015 [decreto] art. 10 n.ºs 1–3 (vigor 2017-06-08). Non-repayable grant up to 100 % of
the eligible investment; studies-only operations (6 n.º 2) capped at 1 800 000 € (land-consolidation studies
and projects) or 800 000 € (other). In cents. -/
def apoioMax10 (elegivel : Cents) (soEstudos emparcelamento : Bool) : Cents :=
  if soEstudos then min elegivel (if emparcelamento then 180000000 else 80000000) else elegivel

theorem apoio10_le (e : Cents) (s emp : Bool) :
    apoioMax10 e s emp ≤ e ∧ (s = true → apoioMax10 e s emp ≤ 180000000) := by
  unfold apoioMax10 Cents at *
  cases s <;> cases emp
  · exact ⟨Int.le_refl _, fun h => nomatch h⟩
  · exact ⟨Int.le_refl _, fun h => nomatch h⟩
  · exact ⟨Int.min_le_left _ _, fun _ => Int.le_trans (Int.min_le_right _ _) (by decide)⟩
  · exact ⟨Int.min_le_left _ _, fun _ => Int.min_le_right _ _⟩

/-! ## Art. 13 — analysis and decision -/

/-- Source: Portaria 201/2015 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Specialised opinions within 20
business days (from the request). -/
def prazoParecerEspecializado13 (C : Cal) (pedido : Nat) : Nat := addC C.biz pedido 20

/-- Source: Portaria 201/2015 [decreto] art. 13 n.º 4 (vigor 1900-01-01). The analysis opinion within 45
business days from the closing date for applications. -/
def prazoParecer13 (C : Cal) (fecho : Nat) : Nat := addC C.biz fecho 45

/-- Source: Portaria 201/2015 [decreto] art. 13 n.º 7 (vigor 1900-01-01). Decision by the gestor within 60
business days from the closing date for applications. -/
def prazoDecisao13 (C : Cal) (fecho : Nat) : Nat := addC C.biz fecho 60

/-- Source: Portaria 201/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Failure to deliver requested
documents, or no answer, is a ground for non-approval. -/
def fundamentoNaoAprovacao13 (solicitado entregue : Bool) : Bool := solicitado && !entregue

/-- Source: Portaria 201/2015 [decreto] art. 13 n.º 9 (vigor 1900-01-01). Approval drafts for operations with a
total eligible cost above 25 million euros need homologation by the CIC Portugal 2020 (cents). -/
def homologacaoCIC13 (custoTotalElegivel : Cents) : Bool := decide (2500000000 < custoTotalElegivel)

theorem decisao13_after_parecer (C : Cal) (fecho : Nat) :
    prazoDecisao13 C fecho = addC C.biz (prazoParecer13 C fecho) 15 := by
  unfold prazoDecisao13 prazoParecer13
  exact addC_add C.biz fecho 45 15

/-! ## Art. 15 — acceptance term -/

/-- Source: Portaria 201/2015 [decreto] art. 15 n.º 2 (vigor 1900-01-01). 30 business days to submit the
acceptance term (start `notificacao`, not fixed by the text). -/
def prazoTermo15 (C : Cal) (notificacao : Nat) : Nat := addC C.biz notificacao 30

/-- Source: Portaria 201/2015 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The approval lapses if the term is
not submitted in time, unless a justified motive not imputable to the beneficiary is accepted by the managing
authority. -/
def caducidade15 (C : Cal) (notificacao : Nat) (submissao? : Option Nat)
    (motivoNaoImputavel aceiteAG : Bool) : Bool :=
  let late := match submissao? with
    | none => true
    | some s => decide (prazoTermo15 C notificacao < s)
  late && !(motivoNaoImputavel && aceiteAG)

/-! ## Art. 18 — payment requests -/

/-- Source: Portaria 201/2015 [decreto] art. 18 n.ºs 1–3 (vigor 2025-05-27). Only expenses paid by bank
transfer, direct debit or cheque, proved by bank statement, are accepted. -/
def pedido18Ok (meioPagamentoAceite comprovadoExtrato : Bool) : Bool := meioPagamentoAceite && comprovadoExtrato

/-- Source: Portaria 201/2015 [decreto] art. 18 n.º 4 (vigor 2025-05-27). Advance on the investment: at most
50 % of the approved public expenditure, against a guarantee of 100 % of the advance. -/
def adiantamento18Ok (adiantamento despesaPublica garantia : Cents) : Bool :=
  decide (0 ≤ adiantamento) && decide (2 * adiantamento ≤ despesaPublica) && decide (adiantamento ≤ garantia)

/-- Source: Portaria 201/2015 [decreto] art. 18 n.º 6 (vigor 2025-05-27). An advance against invoice must be
regularised within 45 business days of its receipt. -/
def prazoRegularizacao18 (C : Cal) (recebimento : Nat) : Nat := addC C.biz recebimento 45

/-- Source: Portaria 201/2015 [decreto] art. 18 n.º 7 (vigor 2025-05-27). If not regularised, repayment within
30 business days (read: after the end of n.º 6), with default interest from the payment date. Returns
(repayment deadline, first day of interest). -/
def reposicao18 (C : Cal) (recebimento : Nat) : Nat × Nat :=
  (addC C.biz (prazoRegularizacao18 C recebimento) 30, recebimento)

theorem reposicao18_75 (C : Cal) (r : Nat) : (reposicao18 C r).1 = addC C.biz r 75 := by
  unfold reposicao18 prazoRegularizacao18
  rw [← addC_add]

/-- Source: Portaria 201/2015 [decreto] art. 18 n.º 8 (vigor 2025-05-27). Payment proportional to the eligible
investment carried out (`taxa` = support level), in units of 10⁻⁵ cent. -/
def pagamentoProporcional18 (realizado : Cents) (taxa : Rate) : Int := scaled realizado taxa

/-- Source: Portaria 201/2015 [decreto] art. 18 n.º 8 (vigor 2025-05-27). For private beneficiaries the last
instalment is at least 5 % of the total eligible expenditure. -/
def ultimaPrestacao18Ok (privado : Bool) (ultima despesaTotalElegivel : Cents) : Bool :=
  !privado || decide (scaled despesaTotalElegivel 5000 ≤ ultima * 100000)

/-- Source: Portaria 201/2015 [decreto] art. 18 n.ºs 9–10 (vigor 2025-05-27). The last payment request within
90 (calendar) days of the conclusion, or by a later date authorised by IFAP, else rejected. -/
def ultimoPedido18Ok (conclusao submissao : Date) (ext? : Option Date) : Bool :=
  decide (submissao ≤ estende (conclusao.addDays 90) ext?)

/-! ## Art. 22 — reductions and exclusions -/

/-- Source: Portaria 201/2015 [decreto] art. 22 n.ºs 3–4 (vigor 2018-11-27). Consequences: breach of
eligibility may lead to full return (n.º 3); omission or false information on selection criteria excludes the
application or, after approval, annuls it with full return (n.º 4). -/
inductive Consequencia22 | nenhuma | devolucaoTotalPossivel | exclusao | anulacaoDevolucaoTotal
  deriving DecidableEq, Repr

def consequencia22 (incumpreElegibilidade falsasInformacoes aprovada : Bool) : Consequencia22 :=
  if falsasInformacoes then (if aprovada then .anulacaoDevolucaoTotal else .exclusao)
  else if incumpreElegibilidade then .devolucaoTotalPossivel else .nenhuma

/-- Source: Portaria 201/2015 [decreto] art. 22 n.º 5 (vigor 2018-11-27). Breach, at the last payment request,
of a mandatory selection criterion: payments reduced by 25 %, including loss of the associated majoração.
Reading A: majoração lost, 25 % off the rest. In units of 10⁻⁵ cent. -/
def pagamento22A (pagamentos majoracao : Cents) : Int := scaled (pagamentos - majoracao) 75000

/-- Reading B of 22 n.º 5: the majoração loss is part of the 25 % reduction. -/
def pagamento22B (pagamentos _majoracao : Cents) : Int := scaled pagamentos 75000

theorem reducao22_leituras (p m : Cents) :
    pagamento22B p m - pagamento22A p m = scaled m 75000 := by
  unfold pagamento22A pagamento22B scaled; omega

end Law.Acts.Portaria_201_2015.P007
