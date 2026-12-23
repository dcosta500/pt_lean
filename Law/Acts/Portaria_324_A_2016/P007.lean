import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 324-A/2016 (PDR2020 operations 2.2.1, 2.2.2 and 2.2.3: farm and forestry advisory services):
# eligibility of operations, obligations, support levels and limits, decision, acceptance, execution,
# payment requests, reductions and exclusions

## Articles formalized
7 (eligibility of operations: general conditions, thematic areas of the first and second advisory service, limit of
two services per five years, 2023/2024 derogation, 36-month plans with 40 % in the first year), 9 (obligations:
document retention, five-year bar on leasing/selling equipment, six months to conclude a service, proof of the start of
physical execution by a payment request), 10 (support rates 100 / 60 / 75 %, yearly investment profile of 2.2.2,
no carry-over, ceilings 200 000 / 40 000 / 150 000 €, de minimis 200 000 €), 21 (opinion in 45 business days, decision
in 60 business days, communication in 5 business days), 27 (30 business days to submit the termo de aceitação, under
pain of lapse), 28 (six months to start execution, extendable), 29 (advance up to 50 % against a 100 % guarantee, four
payment requests a year, last one within 90 days of the end of the plan, six months before the closure of PDR2020),
33 (full return for false information, discretionary return for ineligibility, 25 % reduction for unmet mandatory
selection criteria, discretionary revocation when the start of execution is not proved).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 60 % = 60000); products `Cents × Rate` are kept exact
  (units of 10⁻⁵ cent), so nothing is rounded. Months and years use `Law.Prazos.addMonths` (CC 279 c)).
* "dias úteis" (art. 21, 27) are counted with `Law.Prazos.addC` on a calendar `Cal` (start day excluded), over
  `Date.toDays` numbers. The "90 dias" of art. 29 n.º 4 are not qualified; they are read as calendar days.
* Thematic areas: Anexo I has 17 areas a)–q), Anexo II 7 areas a)–g) (read from the DB), indexed 0 = a). The
  mandatory first-service areas are a), c), d), n) (agricultural) and a), b), d), e) (forestry), 7 n.º 2 a) ii)–iii).
* 7 n.º 2 a) v): the five-year window runs from the contract of the first service; a mixed service has weight 2.
  vi): one extra service, contracted in 2023 or 2024, on the new PEPAC areas (a `Bool` input). The derogation is spent
  after 2024; kept as a note, since the article carries live rules.
* 7 n.º 1 c): "início após a data de apresentação" is strictly after.
* 9 k): "cinco anos ..., ou até ao termo da perenidade da operação, definida no termo de aceitação" is read as: the
  perenidade term, when the termo de aceitação defines one, replaces the five years (`fimRestricaoEquip`).
* 9 m) / 28 n.º 1: the "prazo definido para o efeito" of 9 m) is read as the six months of 28 n.º 1 (or the date to
  which the gestor extended it, 9 n.º 2 / 28 n.º 2).
* 10 n.º 3 is headed "limites mínimos de investimento" but b) and c) are ceilings ("inferior ao executado"); read
  literally: year 2 strictly below the amount executed in year 1, year 3 strictly below year 2. Drafting note, not a
  finding: no reading of "inferior" yields a minimum. Consequence (`teto_total_por_ano1`): the whole plan is capped
  by 3 × (year-1 execution) − 3 cents, so a year-1 execution at or below a third of the plan makes it unreachable.
* 10 n.º 5 (per triennium) and n.º 7 (three consecutive financial years) count different periods; both are checked as
  inputs over the period the caller supplies.
* 29 n.º 4 asks the last payment request of 2.2.2 to "corresponder ao montante estabelecido na alínea c) do n.º 3 do
  artigo 10.º", but that alínea sets no amount, only a ceiling relative to year 2; read as "the year-3 instalment".
  Note, not a finding (it removes no rule).
* 33 n.º 6: "redução ... em 25 %, incluindo a perda de majoração" is read as a single 25 % reduction of all payments
  (made or to be made) in which the loss of the bonus is included, not added on top.
* 33 n.ºs 3 and 7 ("suscetível de determinar") are discretionary: the authority's choice is a `Bool` input.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Left out
Art. 7 n.º 2 b) i)–vi) and c) i)–iv) (contents of the plans: documentary, kept as one `Bool`); 9 n.º 1 a)–h), j)
(qualitative obligations, `Bool` inputs) and the obligations of DL 159/2014 art. 24 (another act); the unit-cost table
of Anexo IV (10 n.º 2, "ver documento original": a parameter); the reductions of Anexo V (33 n.º 2) and the EU rules of
33 n.ºs 1 and 4 (other acts); the selection criteria of art. 8.º-A (21 n.º 1) and the CPA hearing (21 n.º 5).
-/

namespace Law.Acts.Portaria_324_A_2016.P007

open Law Law.Prazos

/-! ## Art. 7 — eligibility of operations -/

inductive Operacao | aconselhamento221 | criacao222 | formacao223
  deriving DecidableEq, Repr

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 1 a)–c) (vigor 2023-12-08). General conditions: fits the
objectives of art. 2, technical and financial coherence, assured financing, start strictly after the application. -/
def elegivelGeral7 (objetivosArt2 coerente financiamentoAssegurado : Bool) (candidatura inicio : Date) : Bool :=
  objetivosArt2 && coerente && financiamentoAssegurado && decide (candidatura < inicio)

/-- Number of areas in Anexo I (agricultural, a)–q)) and Anexo II (forestry, a)–g)). -/
def nAreasAgricolas : Nat := 17
def nAreasFlorestais : Nat := 7

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 a) ii) (vigor 2023-12-08). Mandatory areas of the first
agricultural service: Anexo I a), c), d), n). -/
def obrigatoriasAgricolas : List Nat := [0, 2, 3, 13]

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 a) iii) (vigor 2023-12-08). Mandatory areas of the first
forestry service: Anexo II a), b), d), e). -/
def obrigatoriasFlorestais : List Nat := [0, 1, 3, 4]

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 a) i)–iv) (vigor 2023-12-08). Content of a service with
`n` areas in its annex: a methodology with at least one farm visit, areas within the annex, the mandatory areas in
the first service, and in a second service every area left out of the first (unless duly justified). -/
def conteudoServico7 (n : Nat) (obrig : List Nat) (metodologia : Bool) (visitas : Nat)
    (primeiro : Option (List Nat)) (justificado : Bool) (areas : List Nat) : Bool :=
  metodologia && decide (1 ≤ visitas) && areas.all (· < n) &&
  match primeiro with
  | none => obrig.all (areas.contains ·)
  | some p => justificado || (List.range n).all (fun a => p.contains a || areas.contains a)

/-- Without justification, the first and second agricultural services together cover all 17 areas of Anexo I. -/
theorem dois_servicos_cobrem_anexo (m : Bool) (v : Nat) (p areas : List Nat)
    (h : conteudoServico7 nAreasAgricolas obrigatoriasAgricolas m v (some p) false areas = true) :
    ∀ a, a < nAreasAgricolas → p.contains a = true ∨ areas.contains a = true := by
  intro a ha
  simp only [conteudoServico7, Bool.and_eq_true, Bool.false_or, List.all_eq_true] at h
  have := h.2 a (List.mem_range.mpr ha)
  simpa [Bool.or_eq_true] using this

inductive TipoServico | agricola | florestal | misto
  deriving DecidableEq, Repr

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 a) v) (vigor 2023-12-08). Weight of a service for the limit:
a service on both agricultural and forestry areas counts as two. -/
def peso : TipoServico → Nat
  | .agricola => 1
  | .florestal => 1
  | .misto => 2

structure Servico where
  tipo : TipoServico
  contrato : Date
  novasAreasPEPAC : Bool   -- on the new thematic areas of the PEPAC (Reg. (UE) 2021/2115)

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 a) v)–vi) (vigor 2023-12-08). Whether a new service may be
supported, given the services to the same recipient (`anteriores`) and the first contract date: at most two (weighted)
within five years of the first contract; plus one extra service contracted in 2023 or 2024 on the new PEPAC areas. -/
def servicoPermitido (primeiroContrato : Date) (anteriores : List Servico) (s : Servico) : Bool :=
  let fim := addMonths primeiroContrato 60
  let usados := ((anteriores.filter (fun x => decide (x.contrato < fim))).map (fun x => peso x.tipo)).sum
  let extra := s.novasAreasPEPAC && (s.contrato.y == 2023 || s.contrato.y == 2024)
  decide (fim ≤ s.contrato) || decide (usados + peso s.tipo ≤ 2) || (extra && decide (usados + peso s.tipo ≤ 3))

/-- A mixed first service exhausts the limit: inside the five years, only the 2023/2024 derogation lets a further
service be supported. -/
theorem misto_esgota (f : Date) (c : Date) (s : Servico) (hc : c < addMonths f 60)
    (hs : s.contrato < addMonths f 60) (hx : s.novasAreasPEPAC = false) :
    servicoPermitido f [⟨.misto, c, false⟩] s = false := by
  unfold servicoPermitido
  have h1 : ¬ (addMonths f 60 ≤ s.contrato) := fun h => by
    unfold LE.le Date.instLE at h; unfold LT.lt Date.instLT at hs; simp at h hs; omega
  cases ht : s.tipo <;> simp [hc, h1, hx, peso]

/-- Source: Portaria 324-A/2016 [decreto] art. 7 n.º 2 b)–c) (vigor 2023-12-08). Plans of 2.2.2 and 2.2.3: at most
36 months with the required contents; for 2.2.2, first-year investment at least 40 % of the total. -/
def planoValido7 (op : Operacao) (meses : Nat) (conteudo : Bool) (invAno1 invTotal : Cents) : Bool :=
  match op with
  | .aconselhamento221 => true
  | .criacao222 => decide (meses ≤ 36) && conteudo && decide (invAno1 * 100000 ≥ invTotal * 40000)
  | .formacao223 => decide (meses ≤ 36) && conteudo

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 324-A/2016 [decreto] art. 9 n.º 1 i) (vigor 2023-04-01). End of the retention of documents:
three years from the closure (or the Commission's acceptance of the closure declaration), or a longer national /
State-aid period. -/
def fimConservacao (encerramento : Date) (prazoNacional : Option Date) : Date :=
  let base := addMonths encerramento 36
  match prazoNacional with
  | some p => if base < p then p else base
  | none => base

/-- Source: Portaria 324-A/2016 [decreto] art. 9 n.º 1 k) (vigor 2023-04-01). End of the bar on leasing or selling
co-financed equipment without prior authorisation: five years from the acceptance, or the perenidade term set in the
termo de aceitação. -/
def fimRestricaoEquip (aceitacao : Date) (perenidade : Option Date) : Date :=
  perenidade.getD (addMonths aceitacao 60)

/-- Source: Portaria 324-A/2016 [decreto] art. 9 n.º 1 k) (vigor 2023-04-01). Leasing or selling on day `d` is a
breach unless authorised or after the end of the bar. -/
def violaEquip (aceitacao : Date) (perenidade : Option Date) (d : Date) (autorizado : Bool) : Bool :=
  !autorizado && decide (d < fimRestricaoEquip aceitacao perenidade)

/-- Source: Portaria 324-A/2016 [decreto] art. 9 n.º 1 l) (vigor 2023-04-01). Each advisory service must be concluded
within six months of its contract. -/
def servicoConcluidoATempo (contrato conclusao : Date) : Bool := decide (conclusao ≤ addMonths contrato 6)

/-- Source: Portaria 324-A/2016 [decreto] art. 28 n.ºs 1–2 (vigor 2018-04-03). Deadline to start physical execution
(plans and services): six months from the authenticated submission of the termo de aceitação, or the date to which
the gestor extended it in an exceptional, justified case. -/
def prazoInicio (submissaoTermo : Date) (prorrogacao : Option Date) : Date :=
  match prorrogacao with
  | some p => if addMonths submissaoTermo 6 < p then p else addMonths submissaoTermo 6
  | none => addMonths submissaoTermo 6

/-- Source: Portaria 324-A/2016 [decreto] art. 9 n.º 1 m) e n.º 2 (vigor 2023-04-01). The start of physical execution
is proved by a payment request (not the advance) submitted within the deadline (possibly extended by the gestor). -/
def inicioComprovado (submissaoTermo : Date) (prorrogacao : Option Date) (pedidos : List (Date × Bool)) : Bool :=
  pedidos.any (fun (d, adiantamento) => !adiantamento && decide (d ≤ prazoInicio submissaoTermo prorrogacao))

/-- An advance request alone never proves the start of execution. -/
theorem adiantamento_nao_comprova (t : Date) (p : Option Date) (ds : List Date) :
    inicioComprovado t p (ds.map (fun d => (d, true))) = false := by
  simp [inicioComprovado]

/-- Source: Portaria 324-A/2016 [decreto] art. 33 n.º 7 (vigor 2018-11-27). Revocation of the support when the start
of execution is not proved in time (discretionary: `decideRevogar`). -/
def revogado33 (submissaoTermo : Date) (prorrogacao : Option Date) (pedidos : List (Date × Bool))
    (decideRevogar : Bool) : Bool :=
  !inicioComprovado submissaoTermo prorrogacao pedidos && decideRevogar

/-! ## Art. 10 — form, level and limits of support -/

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.ºs 1–2 (vigor 2019-04-12). 2.2.1: non-repayable grant of 100 %
of the eligible expenses, which are the standard unit costs of Anexo IV (a parameter, table not in the DB). -/
def apoio221 (custosUnitarios : List Cents) : Cents := custosUnitarios.sum

/-- 200 000 €, 40 000 €, 150 000 € in cents. -/
def tetoEntidade222 : Cents := 20000000
def tetoParceiro222 : Cents := 4000000
def teto223 : Cents := 15000000
def tetoDeMinimis : Cents := 20000000

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.ºs 3 e 5 (vigor 2019-04-12). 2.2.2 support in 10⁻⁵ cent: 60 % of
the eligible expenses, capped per triennium at 200 000 € for an entity recognised under Portaria 151/2016 art. 8 n.º 1
a), or at 40 000 € for each other partner of a partnership application. -/
def apoio222 (reconhecida : Bool) (elegivel : Cents) : Int :=
  min (scaled elegivel 60000) ((if reconhecida then tetoEntidade222 else tetoParceiro222) * 100000)

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.º 6 (vigor 2019-04-12). 2.2.3 support in 10⁻⁵ cent: 75 % of the
total eligible expense, at most 150 000 € per beneficiary over up to three years. -/
def apoio223 (elegivel : Cents) : Int := min (scaled elegivel 75000) (teto223 * 100000)

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.º 7 (vigor 2019-04-12). 2.2.2 support is cumulable with other de
minimis aid (Reg. (UE) 1407/2013) only if the total over three consecutive financial years stays within 200 000 €. -/
def deMinimisOk (apoio outros : Cents) : Bool := decide (apoio + outros ≤ tetoDeMinimis)

/-- A recognised entity at the full n.º 5 a) ceiling satisfies n.º 7 only if it received no other de minimis aid:
any other de minimis aid makes n.º 7 strictly tighter than n.º 5 a). -/
theorem deMinimis_vs_teto (outros : Cents) (ho : 0 < outros) :
    deMinimisOk tetoEntidade222 0 = true ∧ deMinimisOk tetoEntidade222 outros = false := by
  unfold Cents at *; simp [deMinimisOk, tetoDeMinimis, tetoEntidade222]; omega

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.º 3 a)–c) (vigor 2019-04-12). Yearly investment profile of 2.2.2:
year 1 at least 40 % of the total; year 2 strictly below the amount executed in year 1; year 3 strictly below that
executed in year 2. -/
def perfilAnual10 (total exec1 inv2 exec2 inv3 : Cents) : Bool :=
  decide (exec1 * 100000 ≥ total * 40000) && decide (inv2 < exec1) && decide (inv3 < exec2)

/-- The descending profile caps the whole three-year investment by the year-1 execution: at most 3·y1 − 3 cents.
A plan whose total exceeds that is unreachable once year 1 is executed. -/
theorem teto_total_por_ano1 (t y1 y2 y3 : Cents) (h : perfilAnual10 t y1 y2 y2 y3 = true) :
    y1 + y2 + y3 ≤ 3 * y1 - 3 := by
  simp only [perfilAnual10, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *; omega

/-- Source: Portaria 324-A/2016 [decreto] art. 10 n.º 4 (vigor 2019-04-12). Support paid in each year (10⁻⁵ cent):
60 % of what was executed, never above that year's approved support; unexecuted support does not carry over. -/
def apoioAnual222 (aprovado executado : List Int) : Int :=
  (List.zipWith (fun a e => min a (scaled e 60000)) aprovado executado).sum

/-- No carry-over: under-executing year 1 and over-executing year 2 by the same amount loses support. -/
theorem sem_transicao :
    apoioAnual222 [600000000000, 600000000000] [5000000, 15000000] <
      apoioAnual222 [600000000000, 600000000000] [10000000, 10000000] := by
  decide

/-! ## Art. 21 — analysis and decision -/

/-- Source: Portaria 324-A/2016 [decreto] art. 21 n.º 3 (vigor 2018-04-03). The opinion is due within 45 business
days of the closing date for applications (`fecho`, a `Date.toDays` number). -/
def prazoParecer (C : Cal) (fecho : Nat) : Nat := addC C.biz fecho 45

/-- Source: Portaria 324-A/2016 [decreto] art. 21 n.º 6 (vigor 2018-04-03). The gestor decides within 60 business
days of the closing date, after hearing the comissão de gestão. -/
def prazoDecisao (C : Cal) (fecho : Nat) : Nat := addC C.biz fecho 60

/-- Source: Portaria 324-A/2016 [decreto] art. 21 n.º 6 (vigor 2018-04-03). The decision is communicated within five
business days of its issue. -/
def prazoComunicacao (C : Cal) (emissao : Nat) : Nat := addC C.biz emissao 5

/-- Source: Portaria 324-A/2016 [decreto] art. 21 n.º 2 (vigor 2018-04-03). Failure to deliver requested documents,
or no reply, is a ground for not approving the application. -/
def fundamentoNaoAprovacao (pedidoDocs entregue : Bool) : Bool := pedidoDocs && !entregue

/-- For every calendar the opinion deadline falls strictly before the decision deadline, and a decision on its last
day is communicated at most 65 business days after the closing date. -/
theorem prazos21 (C : Cal) (fecho : Nat) :
    prazoParecer C fecho < prazoDecisao C fecho ∧
    prazoComunicacao C (prazoDecisao C fecho) = addC C.biz fecho 65 := by
  refine ⟨addC_strict _ _ (by decide), ?_⟩
  simp only [prazoComunicacao, prazoDecisao]
  rw [← addC_add]

/-! ## Art. 27 — termo de aceitação -/

/-- Source: Portaria 324-A/2016 [decreto] art. 27 n.º 2 (vigor 2018-04-03). The approval lapses if the termo de
aceitação is not submitted within 30 business days (from the notification of the decision, `notif`), unless for a
justified reason not attributable to the beneficiary and accepted by the managing authority. -/
def caduca27 (C : Cal) (notif : Nat) (submissao : Option Nat) (motivoJustificado naoImputavel aceite : Bool) : Bool :=
  let atempo := match submissao with
    | some s => decide (s ≤ addC C.biz notif 30)
    | none => false
  !atempo && !(motivoJustificado && naoImputavel && aceite)

/-! ## Art. 29 — payment requests -/

/-- Source: Portaria 324-A/2016 [decreto] art. 29 n.º 2 (vigor 2018-11-27). An advance is allowed up to 50 % of the
approved public expenditure, against a guarantee to IFAP of 100 % of the advance. -/
def adiantamentoOk (adiantamento despesaPublica garantia : Cents) : Bool :=
  decide (adiantamento * 100000 ≤ despesaPublica * 50000) && decide (adiantamento ≤ garantia)

/-- Source: Portaria 324-A/2016 [decreto] art. 29 n.º 3 (vigor 2018-11-27). At most four payment requests per year,
the advance request not counted (`true` marks an advance). -/
def pedidosAnoOk (pedidos : List Bool) : Bool := decide ((pedidos.filter (! ·)).length ≤ 4)

/-- Source: Portaria 324-A/2016 [decreto] art. 29 n.ºs 4–6 (vigor 2018-11-27); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. The last payment request is on time if submitted
within 90 days of the conclusion of the plan (or the date IFAP extended it to) and, in the year of
the closure of PDR2020, at least six months before the closure date. -/
def ultimoPedidoATempo (conclusao submissao : Date) (prorrogacaoIFAP : Option Date) (encerramento : Option Date) : Bool :=
  let fim := Date.ofDays (conclusao.toDays + 90)
  let fim' := match prorrogacaoIFAP with
    | some p => if fim < p then p else fim
    | none => fim
  decide (submissao ≤ fim') &&
  match encerramento with
  | some e => if e.y == submissao.y then decide (submissao ≤ mesesAntes e 6) else true
  | none => true

/-- Last request on 31 March for a closure on 30 September: the last day was 30 March. -/
example :
    ultimoPedidoATempo ⟨2025, 1, 15⟩ ⟨2025, 3, 31⟩ none (some ⟨2025, 9, 30⟩) = false := by decide

/-- In the closure year, a plan concluded less than six months before the closure cannot have its last request
on time (example: plan concluded 2025-09-01, closure 2025-12-31; any request on or after the conclusion fails). -/
theorem conclusao_tardia :
    (List.range 91).all (fun k =>
      ultimoPedidoATempo ⟨2025, 9, 1⟩ (Date.ofDays (Date.toDays ⟨2025, 9, 1⟩ + k)) none (some ⟨2025, 12, 31⟩) == false)
    = true := by
  decide

/-! ## Art. 33 — reductions, suspensions and exclusions -/

/-- Source: Portaria 324-A/2016 [decreto] art. 33 n.ºs 3 e 5 (vigor 2018-11-27). Amount to be returned: everything
received after false or omitted information on the selection criteria (mandatory), or after a breach of eligibility
when the authority so decides (discretionary). -/
def devolucao33 (recebido : Cents) (falsasInformacoes incumpreElegibilidade decideDevolver : Bool) : Cents :=
  if falsasInformacoes || (incumpreElegibilidade && decideDevolver) then recebido else 0

/-- Source: Portaria 324-A/2016 [decreto] art. 33 n.º 6 (vigor 2018-11-27). Payments made or to be made after the
25 % reduction (10⁻⁵ cent) when a mandatory selection criterion is unmet at the last payment request; the loss of
any bonus is included in the 25 %. -/
def pagamentosReduzidos33 (pagamentos : Cents) (incumpreCriterio : Bool) : Int :=
  if incumpreCriterio then scaled pagamentos 75000 else scaled pagamentos 100000

/-- False information always triggers the full return, whatever the authority decides on eligibility. -/
theorem falsas_info_total (r : Cents) (i d : Bool) : devolucao33 r true i d = r := by
  simp [devolucao33]

end Law.Acts.Portaria_324_A_2016.P007
