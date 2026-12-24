import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 15/2022 (Sistema Elétrico Nacional), part 4: aggregators, licences, consumer information, social tariff,
# electro-intensive status, CIEG, self-consumption tariffs, ZLT and RNT operator

## Articles formalized
Art. 145 (registration of aggregators: deadlines, tacit approval, exemption of retailers), 148 (aggregator of last
resort), 149 / 153 / 175 (licence procedure and maximum duration of ALR / OLMCA / EEGO licences), 163-E (deadline of the
portaria), 174 n.º 3-4 (guarantees of origin: territory, manual of procedures), 184 (tariff comparison tools),
185-A (payment plans), 186 (vulnerable customers), 193 (obtaining the electro-intensive status), 195 (obligations and
support measures), 198 (social tariff), 199-C, 199-D (reporting and financing of the social tariff), 200, 201
(social tariff: eligibility, processing), 208 n.º 6-9 (CIEG), 212 (tariffs of self-consumption units), 221 (ZLT
installation), 226 (RNT unbundling) and 227 n.º 6, 8 (certification deadlines).
Triaged: 206 (competences of ERSE), 211 (only refers to the Regulamento Tarifário and art. 208).

## Modelling choices and readings
* No article of DL 15/2022 says how to count its periods. The deadlines of a procedure (arts. 145
  n.os 2-3, 174 n.º 4, 193 n.os 2-4, 201 n.º 4, 227 n.os 6 and 8) are counted under the CPA
  (art. 87): days are working days, and a period in months ends on the corresponding day (CC
  art. 279 c)), passed to the next working day. Art. 4 n.º 2 of the decree-law sends its procedures
  to the general principles of the CPA. The other reading, calendar days, is not encoded.
* The other periods and fixed dates for an act (arts. 148 n.º 3, 163-E, 193 n.º 1, 195 n.º 1 b), 198
  n.º 3, 199-C n.º 1, 208 n.º 6, 212 n.º 4) run in calendar days or months and, ending on a Sunday
  or holiday, pass to the next working day (CC art. 279 e)). Licence terms do not move. Art. 193
  n.º 1 read as the first act of a procedure would also move from a Saturday; a fixed date is kept.
* "Até ... de cada ano" (arts. 193 n.º 1, 198 n.º 3, 208 n.º 6, 212 n.º 4) is a yearly cycle: the
  act of a year comes after the last day of the cycle before. The other reading, only acts dated
  in the year itself, is stricter.
* Facts the statute leaves to judgment or to other acts are `Bool` / parameter inputs (e.g. whether a sector is
  "em risco", whether the CIEG amounts are known).
* Art. 145 n.º 3: the 30 days run "do pedido ou da remessa dos elementos adicionais", read as: from the later of the two
  (from the remessa when there was one).
* Art. 193 n.º 3: "elementos previstos no número anterior" is read as the last submission (the additional elements if
  they were requested, else the application of n.º 1).
* Art. 184 n.º 4: the limit "inferior a 100 000 kWh" is read as attaching to both domestic clients and microenterprises
  (`acessoObrigatorio`); the other reading (`acessoObrigatorioB`) exempts domestic clients from the limit; they differ
  exactly on domestic clients with a forecast consumption of at least 100 000 kWh (`n4_readings_differ_iff`). A
  self-consumer is a separate `TipoCliente`.
* Art. 195 n.º 4: "pelo menos 50 % ... e, cumulativamente, pelo menos 10 % ... ou, pelo menos, 5 %" is read as
  `50 % ∧ (10 % ∨ 5 %)`; the alternative `(50 % ∧ 10 %) ∨ 5 %` is `aumentoN4Alt`; they differ exactly when the 5 %
  self-consumption is met without the 50 % renewable share (`n4_195_readings_differ_iff`). "Pode ser aumentada" is read as an
  entitlement when the conditions hold. Art. 195 n.º 2 a): the floor of 0,5 EUR/MWh is read so that the payment is never
  below the floor, nor above the unreduced charge (a charge already under 0,5 EUR/MWh is paid in full).
* Dispatches "até ao dia 15 de setembro" / "20 de setembro" (arts. 198, 208, 212): a dispatch issued
  after the date is treated as absent for the fallback rules of arts. 208 n.º 7 and 212 n.º 5.
* Art. 221 n.º 3: the extension is "por metade do prazo inicial", i.e. half of the period actually
  granted (which may be below six years, n.º 4), in months. Art. 221 n.º 5: automatic rejection only
  when there is no available injection capacity at all (otherwise n.º 4 allows a reduced grant).
  Where it applies depends on the references of n.os 8 and 11 (see the findings).
* Art. 208 n.º 10 is not encoded (see the findings).
* Art. 163-E was added by DL 99/2024, and its "presente decreto-lei" may be DL 15/2022 or that
  act. The date of entry into force is a parameter; the example takes that of DL 15/2022.
* Art. 226 n.º 2 i): "mais de 25 %" is forbidden, so exactly 25 % is allowed; n.º 4 removes the cap for the State and
  State-controlled companies.

## Findings
The republication of DL 99/2024 has the same words at the points of both items.

* `zlt_fora_do_mar_depende_da_leitura`: the references of art. 221 n.os 8 and 11 do not match the
  numbers they are about. N.º 8 confines «o disposto nos n.os 5 e 6» to the oceanic ZLT, but the
  tasks of the DGRM, at sea, are in n.os 6 and 7; n.º 11 confines «o disposto nos n.os 8 e 9» to the
  Mira ZLT, but the tasks of the DGADR are in n.os 9 and 10. So the automatic rejection of n.º 5
  depends on the reading. The main one is n.º 8 as written, taken alone: only in the oceanic ZLT
  (`rejeitadoAutomaticamente`). N.º 8 says so in words that make sense, while n.º 11, applied to
  it, would keep a rule on the ZLT at sea for projects of an irrigation perimeter on land, where
  that ZLT never is; so n.º 11 is set aside as to n.º 8. The other two change the result outside
  the sea. N.º 11 as written also confines n.º 8 to projects of the Mira ZLT, so that nothing
  confines n.º 5 outside it (`rejeitadoPelaLetraDoN11`). References read as n.os 6-7 (in n.º 8) and
  9-10 (in n.º 11): in every ZLT (`rejeitadoRemissoesCorrigidas`); this one corrects the text.
* Wrong number in art. 208 n.º 10: it speaks of the "repercussão em anos seguintes dos CIEG
  referidos no número anterior". N.º 9 is the exemption of art. 195; the spreading over later years
  is in n.º 8.

Noted, not claimed: `n4_readings_differ_iff` and `n4_195_readings_differ_iff` record ambiguities,
not defects, which the other paragraphs of the articles do not settle.

## Left out
Art. 145 n.º 1, 6 (where requests are filed / list published), art. 148 n.º 1 (the activity as such is only encoded through
who is acquired from), art. 149/153/175 n.º 2 (competence of the member of Government is only a `Bool`), art. 163-E (the
content of the portaria), art. 174 n.º 1-2, art. 184 n.º 7-8 (regulation and supervision by ERSE), art. 186 n.º 1, 4-5
(regulation by ERSE), art. 195 n.º 6, art. 198 n.º 2 (the amount of the discount), art. 201 n.º 1, art. 208 n.º 1-5,
10-12, art. 212 n.º 3, 7-8, art. 221 n.º 6-7, 9-10 (DGRM / DGADR tasks),
art. 227 n.º 1-5, 7, 9-12.
Art. 226 n.º 3 (what the rights of n.º 2 a) to d) include, judged inside those `Bool`s) and the end
of n.º 4: the cap and n.º 3 do not affect the domain relations, within the group of the RNT
operator, that existed when DL 112/2012 entered into force.
-/

namespace Law.Acts.DL_15_2022.P004

open Law
open Law.Prazos (addMonths calendario passaFim emFalta cpaEnd Adequate addC addC_add addC_mono_s
  addC_mono_k roll_mono cpa_transfer_idle)

/-! ## Shared helpers (no statute content) -/

/-- Day number of the last of `n` working days after day `s`, for the deadlines of a procedure
(CPA art. 87 b), c) and f)). -/
def fimUteis (s n : Nat) : Nat := cpaEnd calendario false s n

/-- The last of `n` working days after `d`. -/
def limiteUteis (d : Date) (n : Nat) : Date := Date.ofDays (fimUteis d.toDays n)

/-- The end of `n` months of a procedure: the corresponding day, passed to the next working day
(CPA art. 87 f)). -/
def limiteMesesUteis (d : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true (addMonths d n).toDays 0)

/-- `d` is on or before the given day of the given year, passed from a Sunday or holiday to the next
working day (CC art. 279 e)). -/
def ateDia (d : Date) (ano m dia : Nat) : Bool := decide (d ≤ passaFim ⟨ano, m, dia⟩)

/-- `d` belongs to the yearly cycle of `ano`: after the last day of the cycle before and by that of
this one. -/
def noCiclo (d : Date) (ano m dia : Nat) : Bool := !ateDia d (ano - 1) m dia && ateDia d ano m dia

theorem fim_uteis_mono (s : Nat) {n m : Nat} (h : n ≤ m) : fimUteis s n ≤ fimUteis s m := by
  unfold fimUteis cpaEnd
  exact roll_mono _ (addC_mono_k _ _ h)

/-- Two periods in working days in a row end no later than their sum. The hypothesis says that there
is a working day in every stretch of 64 days. -/
theorem fim_uteis_encadeado (hA : Adequate calendario.biz) {s r a : Nat}
    (h : r ≤ fimUteis s (a + 1)) (b : Nat) :
    fimUteis r (b + 1) ≤ fimUteis s (a + 1 + (b + 1)) := by
  have hC : ∀ z, calendario.tol z = false := fun _ => rfl
  unfold fimUteis at *
  rw [cpa_transfer_idle calendario hC hA] at h
  rw [cpa_transfer_idle calendario hC hA, show a + 1 + (b + 1) = (a + b + 1) + 1 by omega,
    cpa_transfer_idle calendario hC hA, show a + b + 1 + 1 = (a + 1) + (b + 1) by omega,
    addC_add calendario.biz s (a + 1) (b + 1)]
  exact addC_mono_s calendario.biz h (b + 1)

/-! ## Art. 145: registration of electricity aggregators -/

/-- Source: DL 15/2022 [decreto] art. 145 n.º 2 (vigor 1900-01-01). DGEG may ask for additional
elements only once and within 10 working days of receiving the request (`pedido` = date of
receipt). -/
def pedidoElementosAdmissivel (pedido pedidoElementos : Date) (jaPediu : Bool) : Bool :=
  !jaPediu && decide (pedido ≤ pedidoElementos) &&
    decide (pedidoElementos ≤ limiteUteis pedido 10)

/-- Source: DL 15/2022 [decreto] art. 145 n.º 2 (vigor 1900-01-01). The applicant is given a period of at most 20 days. -/
def prazoElementosAdmissivel (dias : Nat) : Bool := decide (dias ≤ 20)

/-- Source: DL 15/2022 [decreto] art. 145 n.º 2 (vigor 1900-01-01). Last day to send the elements,
`dias` counted as working days. -/
def limiteElementos (pedidoElementos : Date) (dias : Nat) : Date :=
  limiteUteis pedidoElementos dias

/-- Source: DL 15/2022 [decreto] art. 145 n.º 2 (vigor 1900-01-01). The procedure is archived when the period ended
(`hoje` after `limite`) and the elements were not sent in time (`remessa = none` or after `limite`). -/
def arquivado (limite : Date) (remessa : Option Date) (hoje : Date) : Bool :=
  !(remessa.any fun r => decide (r ≤ limite)) && decide (limite < hoje)

/-- Source: DL 15/2022 [decreto] art. 145 n.º 3 (vigor 1900-01-01). The 30 days run from the request or, if additional
elements were sent, from their remessa (read as the later date). -/
def inicioPrazoDecisao (pedido : Date) (remessa : Option Date) : Date := remessa.getD pedido

/-- Source: DL 15/2022 [decreto] art. 145 n.º 3 (vigor 1900-01-01). Last day for the DGEG to decide:
30 working days. -/
def limiteDecisao (pedido : Date) (remessa : Option Date) : Date :=
  limiteUteis (inicioPrazoDecisao pedido remessa) 30

/-- Source: DL 15/2022 [decreto] art. 145 n.º 4 (vigor 1900-01-01). Tacit approval: the DGEG did not decide by `limite`,
the procedure was not archived, and the period is over. -/
def deferidoTacitamente (limite : Date) (decisao : Option Date) (foiArquivado : Bool) (hoje : Date) : Bool :=
  !foiArquivado && !(decisao.any fun d => decide (d ≤ limite)) && decide (limite < hoje)

/-- Source: DL 15/2022 [decreto] art. 145 n.º 5 (vigor 1900-01-01). A refusal is regular only after the prior hearing
(audiência prévia) under the CPA. -/
def indeferimentoRegular (audienciaPrevia : Bool) : Bool := audienciaPrevia

/-- Source: DL 15/2022 [decreto] art. 145 n.º 7 (vigor 1900-01-01). A retailer registered under art. 135 is automatically
enabled to aggregate once it notified the DGEG (no separate aggregator registration). -/
def habilitadoSemRegisto (registoComercializador notificouDGEG : Bool) : Bool :=
  registoComercializador && notificouDGEG

/-- Art. 145 n.os 2-3 chain, on day numbers: with a request for elements within 10 working days
(`pe`) and a reply within the period given (`dias`, at most 20), the decision period ends at most 60
working days after the application. -/
theorem limite_decisao_max_60_uteis (hA : Adequate calendario.biz) (p pe r dias : Nat)
    (h1 : pe ≤ fimUteis p 10) (h2 : dias ≤ 20) (h3 : r ≤ fimUteis pe dias) :
    fimUteis r 30 ≤ fimUteis p 60 := by
  have h20 := Nat.le_trans h3 (fim_uteis_mono pe h2)
  have h30 := Nat.le_trans h20 (fim_uteis_encadeado hA (a := 9) h1 19)
  exact fim_uteis_encadeado hA (a := 29) h30 29

/-- From 2 March 2026: ten working days end on the 16th and thirty on 14 April. -/
example : pedidoElementosAdmissivel ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ false = true ∧
    pedidoElementosAdmissivel ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ false = false ∧
    limiteElementos ⟨2026, 3, 16⟩ 10 = ⟨2026, 3, 30⟩ ∧
    limiteDecisao ⟨2026, 3, 2⟩ none = ⟨2026, 4, 14⟩ := by
  decide +kernel

/-! ## Art. 148: aggregator of last resort -/

/-- A supplier of electricity as seen by art. 148. `potLigacaoKVA` is the connection power in kVA (10 MVA = 10 000 kVA). -/
structure Fornecedor where
  renovavel : Bool
  hidroeletrico : Bool
  potLigacaoKVA : Nat
  /-- electricity paid at a price freely set in organised markets -/
  precoDeMercadoOrganizado : Bool
  /-- guaranteed remuneration or other bonified support regime -/
  regimeBonificado : Bool
  /-- self-consumer injecting surplus energy in the RESP -/
  autoconsumidorInjetaRESP : Bool
  /-- already has a contract with a registered aggregator for buying its electricity -/
  contratadoAgregadorRegistado : Bool

/-- Source: DL 15/2022 [decreto] art. 148 n.º 1 a) (vigor 2026-08-28). Renewable producers, except hydro with connection
power above 10 MVA, paid at market price. -/
def alineaA (f : Fornecedor) : Bool :=
  f.renovavel && !(f.hidroeletrico && decide (f.potLigacaoKVA > 10000)) && f.precoDeMercadoOrganizado

/-- Source: DL 15/2022 [decreto] art. 148 n.º 1 b) (vigor 2026-08-28). Producers with guaranteed or bonified remuneration. -/
def alineaB (f : Fornecedor) : Bool := f.regimeBonificado

/-- Source: DL 15/2022 [decreto] art. 148 n.º 1 c) (vigor 2026-08-28). Self-consumers injecting surplus in the RESP. -/
def alineaC (f : Fornecedor) : Bool := f.autoconsumidorInjetaRESP

/-- Source: DL 15/2022 [decreto] art. 148 n.º 2 (vigor 2026-08-28). The last-resort aggregator buys from category b), and
from categories a) and c) only when they have no contract with a registered aggregator. -/
def compraUltimoRecurso (f : Fornecedor) : Bool :=
  alineaB f || ((alineaA f || alineaC f) && !f.contratadoAgregadorRegistado)

/-- Source: DL 15/2022 [decreto] art. 148 n.º 3 (vigor 2026-08-28). Renewable producers and self-consumers bought from under
n.º 2 must contract with a registered aggregator. -/
def obrigadoContratualizar (f : Fornecedor) : Bool :=
  (alineaA f || alineaC f) && !f.contratadoAgregadorRegistado

/-- Source: DL 15/2022 [decreto] art. 148 n.º 3 (vigor 2026-08-28). Last day of the 6-month period,
passed from a Sunday or holiday; the statute does not say what starts it, so `inicio` (start of the
last-resort supply) is a parameter. -/
def prazoContratualizar (inicio : Date) : Date := passaFim (addMonths inicio 6)

/-- Six months from 1 November 2025 end on the holiday of 1 May. -/
example : prazoContratualizar ⟨2025, 11, 1⟩ = ⟨2026, 5, 2⟩ := by decide +kernel

/-- A supplier that is under the n.º 3 duty and is not in category b) is bought from only transitorily. -/
theorem contratado_sai_do_ultimo_recurso (f : Fornecedor) (h : f.contratadoAgregadorRegistado = true)
    (hb : alineaB f = false) : compraUltimoRecurso f = false := by
  simp [compraUltimoRecurso, h, hb]

/-! ## Arts. 149, 153, 175: licences by competitive procedure with a maximum duration -/

/-- Regular licence: competitive procedure, opening and documents approved by dispatch, duration within the maximum
fixed by the statute. -/
def licencaRegular (concorrencial despachoGoverno : Bool) (maxAnos duracaoAnos : Nat) : Bool :=
  concorrencial && despachoGoverno && decide (duracaoAnos ≤ maxAnos)

/-- Source: DL 15/2022 [decreto] art. 149 n.º 1-3 (vigor 1900-01-01). Licence of aggregator of last resort: at most 20 years. -/
def licencaALRRegular (concorrencial despachoGoverno : Bool) (duracaoAnos : Nat) : Bool :=
  licencaRegular concorrencial despachoGoverno 20 duracaoAnos

/-- Source: DL 15/2022 [decreto] art. 153 n.º 1-3 (vigor 1900-01-01). Licence of OLMCA: at most 10 years. -/
def licencaOLMCARegular (concorrencial despachoGoverno : Bool) (duracaoAnos : Nat) : Bool :=
  licencaRegular concorrencial despachoGoverno 10 duracaoAnos

/-- Source: DL 15/2022 [decreto] art. 175 n.º 1-3 (vigor 1900-01-01). Licence of EEGO: at most 10 years. -/
def licencaEEGORegular (concorrencial despachoGoverno : Bool) (duracaoAnos : Nat) : Bool :=
  licencaRegular concorrencial despachoGoverno 10 duracaoAnos

/-- Source: DL 15/2022 [decreto] art. 149 n.º 3 (vigor 1900-01-01). The duration counts from the issue of the licence. -/
def fimLicenca (emissao : Date) (duracaoAnos : Nat) : Date := addMonths emissao (12 * duracaoAnos)

/-- A duration allowed for an OLMCA or EEGO licence is allowed for an ALR licence, not conversely (20 vs 10 years). -/
theorem duracao_olmca_implica_alr (c d : Bool) (n : Nat) :
    licencaOLMCARegular c d n = true → licencaALRRegular c d n = true := by
  simp only [licencaOLMCARegular, licencaALRRegular, licencaRegular, Bool.and_eq_true, decide_eq_true_eq]
  intro h; exact ⟨h.1, by omega⟩

theorem alr_longer_than_olmca : licencaALRRegular true true 15 = true ∧ licencaOLMCARegular true true 15 = false := by decide

/-! ## Art. 163-E: portaria of bilateral contracting -/

/-- Source: DL 15/2022 [decreto] art. 163-E (vigor 1900-01-01). Last day to approve the portaria on
registration and bilateral contracting: 120 days after the entry into force of the decree-law,
passed from a Sunday or holiday. -/
def prazoPortariaContratacaoBilateral (entradaEmVigor : Date) : Date :=
  passaFim (Date.addDays entradaEmVigor 120)

/-- With the entry into force of DL 15/2022, 15 January 2022, the 120th day is Sunday, 15 May. -/
example : prazoPortariaContratacaoBilateral ⟨2022, 1, 15⟩ = ⟨2022, 5, 16⟩ := by decide +kernel

/-! ## Art. 174: guarantees of origin -/

inductive Territorio | continental | madeira | acores
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 174 n.º 3 (vigor 2026-08-28). The activity covers the continental territory only. -/
def territorioAbrangido : Territorio → Bool
  | .continental => true
  | _ => false

/-- Source: DL 15/2022 [decreto] art. 174 n.º 4 (vigor 2026-08-28). Last day for ERSE to approve the
manual of procedures of the EEGO: 90 working days after the licence is attributed. -/
def prazoAprovacaoManual (atribuicaoLicenca : Date) : Date := limiteUteis atribuicaoLicenca 90

/-- Source: DL 15/2022 [decreto] art. 174 n.º 4 (vigor 2026-08-28). The manual must comply with CEN-EN 16325 and be approved by
ERSE within the period. -/
def manualRegular (cumpreCENEN16325 : Bool) (aprovacao atribuicaoLicenca : Date) : Bool :=
  cumpreCENEN16325 && decide (aprovacao ≤ prazoAprovacaoManual atribuicaoLicenca)

/-- A licence of 2 March 2026: the 90th working day is 10 July. -/
example : [10, 13].map (fun d => manualRegular true ⟨2026, 7, d⟩ ⟨2026, 3, 2⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 184: tariff comparison tools -/

inductive TipoCliente | domestico | microempresa | autoconsumidor | outro
  deriving DecidableEq

structure Cliente where
  tipo : TipoCliente
  /-- forecast annual consumption, kWh -/
  consumoAnualKWh : Nat
  /-- forecast annual injection of surplus into the RESP, MWh -/
  injecaoAnualMWh : Nat

/-- Source: DL 15/2022 [decreto] art. 184 n.º 4 (vigor 2026-08-28). Customers that the comparison tool must be accessible to
(at least): domestic clients and microenterprises with forecast consumption below 100 000 kWh, and self-consumers with
forecast injection below 725 MWh. Reading A: the limit applies to domestic clients too. -/
def acessoObrigatorio (c : Cliente) : Bool :=
  match c.tipo with
  | .domestico | .microempresa => decide (c.consumoAnualKWh < 100000)
  | .autoconsumidor => decide (c.injecaoAnualMWh < 725)
  | .outro => false

/-- Source: DL 15/2022 [decreto] art. 184 n.º 4 (vigor 2026-08-28). Reading B: "todos os clientes domésticos" without the
consumption limit, which attaches only to microenterprises. -/
def acessoObrigatorioB (c : Cliente) : Bool :=
  match c.tipo with
  | .domestico => true
  | .microempresa => decide (c.consumoAnualKWh < 100000)
  | .autoconsumidor => decide (c.injecaoAnualMWh < 725)
  | .outro => false

theorem n4_readings_differ_iff (c : Cliente) :
    acessoObrigatorio c ≠ acessoObrigatorioB c ↔ c.tipo = .domestico ∧ 100000 ≤ c.consumoAnualKWh := by
  rcases c with ⟨t, a, b⟩
  cases t <;> simp [acessoObrigatorio, acessoObrigatorioB]

/-- Requirements of art. 184 n.º 3 for the ERSE tool (all cumulative). -/
structure RequisitosN3 where
  atualizadaComData : Bool
  criteriosDisponiveis : Bool
  linguagemSimples : Bool
  acessivelDeficiencia : Bool
  exatidaoEMecanismoErros : Bool
  dadosPessoaisMinimos : Bool

/-- Source: DL 15/2022 [decreto] art. 184 n.º 3 (vigor 2026-08-28). All of a) to f). -/
def cumpreN3 (r : RequisitosN3) : Bool :=
  r.atualizadaComData && r.criteriosDisponiveis && r.linguagemSimples && r.acessivelDeficiencia &&
  r.exatidaoEMecanismoErros && r.dadosPessoaisMinimos

/-- Source: DL 15/2022 [decreto] art. 184 n.º 2 (vigor 2026-08-28). ERSE tool: free, covers the whole liberalised mainland
market, includes the last-resort aggregator's offer, and meets n.º 3. -/
def ferramentaERSEConforme (gratuita cobreMercadoContinental incluiALR : Bool) (r : RequisitosN3) : Bool :=
  gratuita && cobreMercadoContinental && incluiALR && cumpreN3 r

/-- Source: DL 15/2022 [decreto] art. 184 n.º 6 (vigor 2026-08-28). Any other price-comparison tool must meet n.º 3 plus:
independence and equal treatment, identification of owners and funding, separation from other services/advertising. -/
def ferramentaExternaConforme (r : RequisitosN3) (independente identificaProprietarios diferenciaOutrosServicos : Bool) : Bool :=
  cumpreN3 r && independente && identificaProprietarios && diferenciaOutrosServicos

/-- Source: DL 15/2022 [decreto] art. 184 n.º 5 (vigor 2026-08-28). The list of aggregators shown on the platform must be the
one published by the DGEG. -/
def listaAgregadoresCoincide {α : Type} [DecidableEq α] (plataforma dgeg : List α) : Bool := decide (plataforma = dgeg)

/-- The extra conditions of n.º 6 only make the external tools stricter than the n.º 3 baseline. -/
theorem externa_implica_n3 (r : RequisitosN3) (a b c : Bool) (h : ferramentaExternaConforme r a b c = true) :
    cumpreN3 r = true := by
  simp [ferramentaExternaConforme] at h; simp [h]

/-! ## Art. 185-A: payment plans -/

/-- Source: DL 15/2022 [decreto] art. 185-A n.º 1 (vigor 2026-08-28). The retailer must offer a payment plan when the arrears
exceed 60 days. -/
def deveApresentarPlano (diasMora : Nat) : Bool := decide (60 < diasMora)

/-- Source: DL 15/2022 [decreto] art. 185-A n.º 2-3 (vigor 2026-08-28). The periods of art. 10 of Lei 23/96 are interrupted
by acceptance (express or tacit) of the plan, and start again if the debtor is more than 30 days in arrears under the plan. -/
def prazosLei23Interrompidos (planoAceite : Bool) (diasMoraNoPlano : Nat) : Bool :=
  planoAceite && !decide (30 < diasMoraNoPlano)

theorem interrupcao_antitona (aceite : Bool) (m n : Nat) (h : m ≤ n)
    (hn : prazosLei23Interrompidos aceite n = true) : prazosLei23Interrompidos aceite m = true := by
  simp only [prazosLei23Interrompidos, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at hn ⊢
  exact ⟨hn.1, by omega⟩

/-! ## Art. 186: economically vulnerable customers -/

/-- Source: DL 15/2022 [decreto] art. 186 n.º 2 (vigor 2026-08-28). Vulnerable for a given benefit: the requirements of the
instrument that grants it, or, if it defines none, those of the social tariff. -/
def economicamenteVulneravel (instrumentoDefineRequisitos cumpreInstrumento cumpreTarifaSocial : Bool) : Bool :=
  if instrumentoDefineRequisitos then cumpreInstrumento else cumpreTarifaSocial

/-- Source: DL 15/2022 [decreto] art. 186 n.º 3 (vigor 2026-08-28). Public-entity ACC / energy communities: the target is that
at least 10 % of the shared energy is accessible to vulnerable customers (`10 * acessivel ≥ total`). -/
def metaPartilhaAtingida (partilhadaTotal partilhadaAcessivel : Nat) : Bool :=
  decide (partilhadaTotal ≤ 10 * partilhadaAcessivel)

/-- Source: DL 15/2022 [decreto] art. 186 n.º 3 (vigor 2026-08-28). The public entity complies if it ensures the possibility of
access and makes efforts towards the 10 %; reaching the 10 % is not itself the duty (`envidouEsforcos` is a judgment). -/
def entidadePublicaCumpre (asseguraAcesso envidouEsforcos : Bool) : Bool := asseguraAcesso && envidouEsforcos

/-! ## Art. 193: obtaining the electro-intensive status -/

/-- Source: DL 15/2022 [decreto] art. 193 n.º 1 (vigor 1900-01-01). The elements are due by 15 June
of each year (`ciclo`), passed from a Sunday or holiday; a delivery of the cycle before does not
count. -/
def pedidoEstatutoEmPrazo (ciclo : Nat) (entrega : Date) : Bool := noCiclo entrega ciclo 6 15

/-- 15 June 2025 is a Sunday. A delivery of 2020 does not serve for 2025. -/
example : [16, 17].map (fun d => pedidoEstatutoEmPrazo 2025 ⟨2025, 6, d⟩) = [true, false] ∧
    pedidoEstatutoEmPrazo 2025 ⟨2020, 6, 1⟩ = false := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 193 n.º 2 (vigor 1900-01-01). DGEG may ask once, within 10
working days, for additional elements; they are presented within 10 working days, otherwise the
request is rejected immediately. -/
def pedidoElementosEstatutoAdmissivel (recebido pedidoElementos : Date) (jaPediu : Bool) : Bool :=
  !jaPediu && decide (recebido ≤ pedidoElementos) &&
    decide (pedidoElementos ≤ limiteUteis recebido 10)

/-- Source: DL 15/2022 [decreto] art. 193 n.º 2 (vigor 1900-01-01). Immediate rejection when the
elements asked for were not presented within 10 working days. -/
def rejeitadoPorFaltaDeElementos (pedidoElementos : Date) (remessa : Option Date)
    (hoje : Date) : Bool :=
  emFalta (limiteUteis pedidoElementos 10) hoje remessa

/-- Source: DL 15/2022 [decreto] art. 193 n.º 3 (vigor 1900-01-01). Last day for DGEG to notify the
outcome: 30 working days after the last submission of elements. -/
def limiteNotificacaoEstatuto (ultimaSubmissao : Date) : Date := limiteUteis ultimaSubmissao 30

/-- Source: DL 15/2022 [decreto] art. 193 n.º 4 (vigor 1900-01-01). After a favourable assessment
the DGEG sends the draft adhesion contract within 5 working days of the notification. -/
def limiteMinuta (notificacao : Date) : Date := limiteUteis notificacao 5

/-- On day numbers: from the submission (`e`), an additional request within 10 working days, the
reply within 10, the notification within 30 and the draft contract within 5 fit in at most 55. -/
theorem cadeia_estatuto_max_55_uteis (hA : Adequate calendario.biz) (e pe r n m : Nat)
    (h1 : pe ≤ fimUteis e 10) (h2 : r ≤ fimUteis pe 10) (h3 : n ≤ fimUteis r 30)
    (h4 : m ≤ fimUteis n 5) : m ≤ fimUteis e 55 := by
  have h20 := Nat.le_trans h2 (fim_uteis_encadeado hA (a := 9) h1 9)
  have h50 := Nat.le_trans h3 (fim_uteis_encadeado hA (a := 19) h20 29)
  exact Nat.le_trans h4 (fim_uteis_encadeado hA (a := 49) h50 4)

/-- From 2 March 2026: five working days end on the 9th and thirty on 14 April. -/
example : limiteMinuta ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    limiteNotificacaoEstatuto ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
    [16, 17].map (fun d => rejeitadoPorFaltaDeElementos ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) =
      [false, true] ∧
    pedidoElementosEstatutoAdmissivel ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ false = true := by
  decide +kernel

/-! ## Art. 195: obligations and support measures -/

/-- Source: DL 15/2022 [decreto] art. 195 n.º 1 a) (vigor 2026-08-28). Breach of the duty to install measuring, recording and
control equipment. -/
def incumprimentoEquipamento (instalou : Bool) : Bool := !instalou

/-- Source: DL 15/2022 [decreto] art. 195 n.º 1 b) (vigor 2026-08-28). Last day (3 years after
adhesion, passed from a Sunday or holiday) to implement an energy management system certified under
EN ISO 50001:2018 by an IPAC-accredited body. -/
def prazoSistemaGestao (adesao : Date) : Date := passaFim (addMonths adesao 36)

/-- Three years from 5 October 2023 end on the holiday of 5 October 2026. -/
example : prazoSistemaGestao ⟨2023, 10, 5⟩ = ⟨2026, 10, 6⟩ := by decide +kernel

/-- Source: DL 15/2022 [decreto] art. 195 n.º 1 b) (vigor 2026-08-28). Breach: the 3 years passed without the certified system. -/
def incumprimentoSistemaGestao (adesao hoje : Date) (certificadoEm : Option Date) : Bool :=
  decide (prazoSistemaGestao adesao < hoje) && !(certificadoEm.any fun d => decide (d ≤ prazoSistemaGestao adesao))

inductive SetorRisco | riscoSignificativo | emRisco | nenhum
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 195 n.º 4 (vigor 2026-08-28). Conditions to raise the intensity to 85 % for "em risco"
sectors: renewable share ≥ 50 % and (term/bilateral contract share ≥ 10 % or renewable self-consumption share ≥ 5 %).
Shares are percentages of the installation's electricity consumption in milli-percent. -/
def aumentoN4 (renovavel contratoPrazo autoconsumo : Rate) : Bool :=
  decide (50000 ≤ renovavel) && (decide (10000 ≤ contratoPrazo) || decide (5000 ≤ autoconsumo))

/-- Source: DL 15/2022 [decreto] art. 195 n.º 4 (vigor 2026-08-28). Alternative reading: `(50 % ∧ 10 %) ∨ 5 %`. -/
def aumentoN4Alt (renovavel contratoPrazo autoconsumo : Rate) : Bool :=
  (decide (50000 ≤ renovavel) && decide (10000 ≤ contratoPrazo)) || decide (5000 ≤ autoconsumo)

theorem n4_195_readings_differ_iff (r t a : Int) :
    (aumentoN4Alt r t a = true ∧ aumentoN4 r t a = false) ↔ 5000 ≤ a ∧ r < 50000 := by
  simp only [aumentoN4Alt, aumentoN4]
  by_cases h1 : 50000 ≤ r <;> by_cases h2 : 10000 ≤ t <;> by_cases h3 : 5000 ≤ a <;> simp [h1, h2, h3] <;> omega

/-- Source: DL 15/2022 [decreto] art. 195 n.º 3-4 (vigor 2026-08-28). Support intensity in milli-percent of the eligible
cost: 85 % for "em risco significativo"; 75 % for "em risco", raised to 85 % under n.º 4; nothing for other sectors. -/
def intensidadeApoio (setor : SetorRisco) (renovavel contratoPrazo autoconsumo : Rate) : Option Rate :=
  match setor with
  | .riscoSignificativo => some 85000
  | .emRisco => some (if aumentoN4 renovavel contratoPrazo autoconsumo then 85000 else 75000)
  | .nenhum => none

theorem intensidade_entre_75_e_85 (s : SetorRisco) (r t a : Int) (v : Int)
    (h : intensidadeApoio s r t a = some v) : 75000 ≤ v ∧ v ≤ 85000 := by
  cases s <;> simp only [intensidadeApoio] at h
  · cases h; omega
  · split at h <;> (cases h; omega)
  · cases h

/-- Source: DL 15/2022 [decreto] art. 195 n.º 2 a) (vigor 2026-08-28). CIEG payable after a reduction of `reducao`
milli-percent (75 000 or 85 000): never below 0,5 EUR/MWh (50 cents/MWh) and never above the unreduced charge.
`ciegCentimosMWh` is the unreduced CIEG in cents per MWh; the result is in 10⁻⁵ cent per MWh. -/
def ciegAposReducao (ciegCentimosMWh : Int) (reducao : Rate) : Int :=
  min (ciegCentimosMWh * 100000) (max (50 * 100000) (ciegCentimosMWh * (100000 - reducao)))

/-- With the 75 % reduction the floor binds exactly up to 2,00 EUR/MWh; with 85 %, up to 3,33 EUR/MWh (333 cents). -/
theorem piso_binds (c : Int) (h : 50 < c) :
    (ciegAposReducao c 75000 = 50 * 100000 ↔ c ≤ 200) ∧ (ciegAposReducao c 85000 = 50 * 100000 ↔ c ≤ 333) := by
  unfold ciegAposReducao; constructor <;> omega

/-- Source: DL 15/2022 [decreto] art. 195 n.º 2 b) (vigor 2026-08-28). Exemption from the proximity criteria of art. 83, except
for energy sharing involving an entity larger than an SME. -/
def isentoProximidade (partilhaEnergia entidadeMaiorQuePME : Bool) : Bool := !(partilhaEnergia && entidadeMaiorQuePME)

/-- Source: DL 15/2022 [decreto] art. 195 n.º 2 b) (vigor 2026-08-28). Read alone: total exemption of the CIEG on energy
self-consumed through a UPAC (the capacity-mechanism carve-out is art. 208 n.º 9, see `ciegAposIsencaoUPAC`). -/
def ciegAutoconsumoUPACIsenta (_ciegTotal : Cents) : Cents := 0

/-- Source: DL 15/2022 [decreto] art. 195 n.º 2 c) (vigor 2026-08-28). Compensation of indirect CO₂ costs, when applicable:
company covered by the CELE and exposed to a high risk of carbon leakage. -/
def compensacaoCO2Aplicavel (abrangidaCELE riscoElevadoFugaCarbono : Bool) : Bool := abrangidaCELE && riscoElevadoFugaCarbono

/-- Source: DL 15/2022 [decreto] art. 195 n.º 5 (vigor 2026-08-28). Renewable supply is proved by cancelling, for the consuming
installation, guarantees of origin (including those of term contracts) covering the renewable consumption claimed (kWh). -/
def comprovacaoRenovavel (garantiasCanceladasKWh consumoRenovavelKWh : Nat) : Bool :=
  decide (consumoRenovavelKWh ≤ garantiasCanceladasKWh)

/-! ## Art. 198: social tariff -/

/-- Source: DL 15/2022 [decreto] art. 198 n.º 1 (vigor 1900-01-01). The social tariff is the BTN network-access tariff less a
discount (amount fixed by dispatch, n.º 2); no discount from this article outside BTN. -/
def tarifaSocialAcesso (btn : Bool) (tarifaAcessoBTN desconto : Cents) : Cents :=
  if btn then tarifaAcessoBTN - desconto else tarifaAcessoBTN

/-- Source: DL 15/2022 [decreto] art. 198 n.º 3 (vigor 1900-01-01). The dispatch fixing the discount
is published by 20 September, passed from a Sunday or holiday, of the year before the tariffs apply
(`ano` = year of publication); the one of the cycle before does not count. -/
def despachoDescontoEmPrazo (ano : Nat) (publicacao : Date) : Bool := noCiclo publicacao ano 9 20

/-- 20 September 2026 is a Sunday. -/
example : [21, 22].map (fun d => despachoDescontoEmPrazo 2026 ⟨2026, 9, d⟩) = [true, false] ∧
    despachoDescontoEmPrazo 2026 ⟨2020, 9, 1⟩ = false := by
  decide +kernel

/-! ## Arts. 199-C, 199-D: reporting and financing of the social tariff -/

/-- Source: DL 15/2022 [decreto] art. 199-C n.º 1 (vigor 2023-11-18). Consolidated annual data, when
ERSE asks for them, are due by 30 April of the year after the one they refer to, passed from a
Sunday or holiday. -/
def reporteAnualEmPrazo (anoRef : Nat) (solicitado : Bool) (envio : Option Date) : Bool :=
  !solicitado || (envio.any fun d => ateDia d (anoRef + 1) 4 30)

/-- 30 April 2028 is a Sunday and 1 May a holiday. -/
example : [2, 3].map (fun d => reporteAnualEmPrazo 2027 true (some ⟨2028, 5, d⟩)) =
    [true, false] := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 199-C n.º 2 (vigor 2023-11-18). ERSE estimates the energy invoiced if the report is
missing, the data are inconsistent, or for forecasting. -/
def eRSEEstima (incumprimento inconsistencia previsional : Bool) : Bool := incumprimento || inconsistencia || previsional

/-- Source: DL 15/2022 [decreto] art. 199-C n.os 1 e 3 (vigor 2023-11-18). Failure to report to the
global manager or to ERSE is a contraordenação (Lei 9/2013 art. 28 n.º 3 j)); the data for ERSE are
due only when asked for (`solicitado`). -/
def reporteConstituiContraordenacao (reportouGestor solicitado reportouERSE : Bool) : Bool :=
  !reportouGestor || (solicitado && !reportouERSE)

/-- Without a request of ERSE, not sending it the data is no offence. -/
example : reporteConstituiContraordenacao true false false = false ∧
    reporteConstituiContraordenacao true true false = true := by
  decide

/-- Source: DL 15/2022 [decreto] art. 199-D n.º 2 (vigor 2023-11-18). The definitive amounts are fixed in the year after the
estimate (`anoEstimativa + 1`). -/
def anoApuramentoDefinitivo (anoEstimativa : Nat) : Nat := anoEstimativa + 1

/-- Source: DL 15/2022 [decreto] art. 199-D n.º 2 (vigor 2023-11-18). The difference between the definitive value and the
earlier estimate enters the next calculation of the financing. -/
def acertoFinanciamento (estimativa definitivo : Cents) : Cents := definitivo - estimativa

/-- Source: DL 15/2022 [decreto] art. 199-D n.º 3 (vigor 2023-11-18). Public consultation of 30 consecutive days: last day. -/
def fimConsultaPublica (inicio : Date) : Date := Date.addDays inicio 30

/-- Source: DL 15/2022 [decreto] art. 199-D n.º 3 (vigor 2023-11-18). The consultation must last exactly 30 consecutive days. -/
def consultaValida (diasCorridos : Nat) : Bool := decide (diasCorridos = 30)

/-! ## Arts. 200, 201: social tariff, eligibility and processing -/

structure Titular where
  vulneravel : Bool
  titularContrato : Bool
  usoDomesticoExclusivo : Bool
  habitacaoPermanente : Bool
  alimentadoBTN : Bool
  /-- contracted power in VA (6,9 kVA = 6 900 VA) -/
  potenciaContratadaVA : Nat

/-- Source: DL 15/2022 [decreto] art. 200 n.º 1 (vigor 1900-01-01). Vulnerable, and cumulatively a) contract holder, b) exclusively
domestic use in a permanent home, c) supplied in BTN with contracted power at most 6,9 kVA. -/
def elegivelTarifaSocial (t : Titular) : Bool :=
  t.vulneravel && t.titularContrato && t.usoDomesticoExclusivo && t.habitacaoPermanente && t.alimentadoBTN &&
  decide (t.potenciaContratadaVA ≤ 6900)

/-- Source: DL 15/2022 [decreto] art. 200 n.º 2 (vigor 1900-01-01). At most one connection point in the low-voltage
distribution grid per customer. -/
def pontosLigacaoAdmissivel (pontosComTarifaSocial : Nat) : Bool := decide (pontosComTarifaSocial ≤ 1)

theorem elegivel_potencia (t : Titular) (h : elegivelTarifaSocial t = true) : t.potenciaContratadaVA ≤ 6900 := by
  simp [elegivelTarifaSocial] at h; exact h.2

theorem limite_6900 : (elegivelTarifaSocial ⟨true, true, true, true, true, 6900⟩ = true) ∧
    (elegivelTarifaSocial ⟨true, true, true, true, true, 6901⟩ = false) := by decide

/-- Source: DL 15/2022 [decreto] art. 201 n.º 3 (vigor 1900-01-01). The processing of personal data requires the prior opinion of
the CNPD. -/
def tratamentoDadosAdmissivel (parecerPrevioCNPD : Bool) : Bool := parecerPrevioCNPD

/-- Source: DL 15/2022 [decreto] art. 201 n.º 4 (vigor 1900-01-01). Individual notification; the
potential beneficiary may object within 30 working days, failing which the tariff is granted
automatically. -/
def atribuicaoAutomatica (notificacao : Date) (oposicao : Option Date) (hoje : Date) : Bool :=
  emFalta (limiteUteis notificacao 30) hoje oposicao

/-- Notified on 2 March 2026: an objection of 14 April is still in time. -/
example : atribuicaoAutomatica ⟨2026, 3, 2⟩ (some ⟨2026, 4, 14⟩) ⟨2026, 4, 15⟩ = false ∧
    [14, 15].map (fun d => atribuicaoAutomatica ⟨2026, 3, 2⟩ none ⟨2026, 4, d⟩) =
      [false, true] := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 201 n.º 5 (vigor 1900-01-01). The tariff is kept only if the DGEG confirms, in September
of each year, that the customer is still economically vulnerable. -/
def tarifaMantida (confirmacao : Option Date) (ano : Nat) (continuaVulneravel : Bool) : Bool :=
  continuaVulneravel && (confirmacao.any fun d => decide (d.y = ano ∧ d.m = 9))

/-! ## Art. 208 n.º 6-9: CIEG -/

inductive RepercussaoCIEG | diferenciada | porNivelTensao
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 208 n.º 6-7 (vigor 2024-12-18). Differentiated allocation
criteria apply only if the dispatch of the year was issued by 15 September, passed from a Sunday or
holiday; without it, the ERSE criteria of n.º 5 apply. -/
def repercussaoCIEG (despacho : Option Date) (ano : Nat) : RepercussaoCIEG :=
  if despacho.any fun d => noCiclo d ano 9 15 then .diferenciada else .porNivelTensao

/-- 15 September 2024 is a Sunday. A dispatch of 2020 is not the one of 2024. -/
example : repercussaoCIEG (some ⟨2024, 9, 16⟩) 2024 = .diferenciada ∧
    repercussaoCIEG (some ⟨2024, 9, 17⟩) 2024 = .porNivelTensao ∧
    repercussaoCIEG (some ⟨2020, 9, 1⟩) 2024 = .porNivelTensao := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 208 n.º 8 (vigor 2024-12-18). ERSE may spread the CIEG over at most five years. -/
def periodoRepercussaoAdmissivel (anos : Nat) : Bool := decide (anos ≤ 5)

/-- Source: DL 15/2022 [decreto] art. 208 n.º 9 (vigor 2024-12-18). The exemption of art. 195 does not cover the amounts of the
capacity mechanisms (art. 100): of the total CIEG, the capacity part remains payable. -/
def ciegAposIsencaoUPAC (ciegTotal ciegCapacidade : Cents) : Cents := min ciegCapacidade ciegTotal

/-- The carve-out of art. 208 n.º 9 is what separates the exempt amount from the "total exemption" of art. 195 n.º 2 b) read
alone: they agree exactly when there is no capacity charge. -/
theorem carveout_diverge (total cap : Int) (h0 : 0 ≤ cap) (ht : 0 ≤ total) :
    ciegAposIsencaoUPAC total cap = ciegAutoconsumoUPACIsenta total ↔ cap = 0 ∨ total = 0 := by
  unfold ciegAposIsencaoUPAC ciegAutoconsumoUPACIsenta
  show min cap total = (0 : Int) ↔ _
  omega

/-! ## Art. 212: tariffs for self-consumption units -/

/-- Source: DL 15/2022 [decreto] art. 212 n.º 1-2 (vigor 1900-01-01). Tariff for conveying energy between UPAC and IU: none if no
RESP is used (n.º 2); otherwise the access tariff at the IU's voltage level less a) upstream-network tariffs when there is
injection from the public grid upstream of the UPAC's connection level and b) the part (set by ERSE) of those tariffs when
the flow is reversed upstream. -/
def tarifaUPAC (usaRESP : Bool) (acessoNivelIU usoRedesMontante parteInversao : Cents)
    (injecaoDeMontante inversaoFluxo : Bool) : Cents :=
  if usaRESP then
    acessoNivelIU - (if injecaoDeMontante then usoRedesMontante else 0) - (if inversaoFluxo then parteInversao else 0)
  else 0

/-- Source: DL 15/2022 [decreto] art. 212 n.º 4 (vigor 1900-01-01). The CIEG deducted from the access tariffs may be total or
partial: between zero and the CIEG on the self-consumed energy conveyed by the RESP. -/
def deducaoCIEGAdmissivel (deducao ciegAutoconsumido : Cents) : Bool :=
  decide (0 ≤ deducao) && decide (deducao ≤ ciegAutoconsumido)

inductive Define | governo | erse
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 212 n.º 4-5 (vigor 1900-01-01). The share of CIEG to deduct is
set by dispatch of the energy minister issued by 15 September of the year, passed from a Sunday or
holiday; without it, ERSE sets it. -/
def quemDefineDeducaoCIEG (despacho : Option Date) (ano : Nat) : Define :=
  if despacho.any fun d => noCiclo d ano 9 15 then .governo else .erse

/-- The same for the deduction: in 2024 the last day is Monday, 16 September. -/
example : quemDefineDeducaoCIEG (some ⟨2024, 9, 16⟩) 2024 = .governo ∧
    quemDefineDeducaoCIEG (some ⟨2024, 9, 17⟩) 2024 = .erse ∧
    quemDefineDeducaoCIEG (some ⟨2020, 9, 1⟩) 2024 = .erse := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 212 n.º 2 (vigor 1900-01-01). Without use of the RESP no tariff is due. -/
theorem sem_resp_sem_tarifa (a b c : Cents) (i f : Bool) : tarifaUPAC false a b c i f = 0 := by
  simp [tarifaUPAC]

/-! ## Art. 221: installation of R&D projects in ZLT -/

inductive Procedimento | comunicacaoPrevia | registoPrevio | nenhum
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 221 n.º 1 (vigor 1900-01-01). Prior communication in the cases of art. 11 n.º 4 b); prior
registration in those of art. 11 n.º 3 d). -/
def procedimentoZLT (casoArt11n4b casoArt11n3d : Bool) : Procedimento :=
  if casoArt11n3d then .registoPrevio else if casoArt11n4b then .comunicacaoPrevia else .nenhum

inductive Exigencia | caucao | taxas | certificadoExploracao | vistoria | consultaGestorGlobal
  deriving DecidableEq

/-- Source: DL 15/2022 [decreto] art. 221 n.º 2 a)-d) (vigor 1900-01-01). The registration procedure of arts. 55 ff. applies
without these requirements. -/
def exigidaNoRegistoZLT : Exigencia → Bool := fun _ => false

/-- Source: DL 15/2022 [decreto] art. 221 n.º 3 (vigor 1900-01-01). The injection capacity lasts at most 6 years from the
availability of the connection (72 months); an extension, authorised by the DGEG, is at most half of the initial period
(`inicial`, which may be shorter). Amounts in months. -/
def capacidadeValida (inicialMeses prorrogacaoMeses : Nat) (autorizada : Bool) : Bool :=
  decide (inicialMeses ≤ 72) && (decide (prorrogacaoMeses = 0) || (autorizada && decide (2 * prorrogacaoMeses ≤ inicialMeses)))

/-- Source: DL 15/2022 [decreto] art. 221 n.º 4 (vigor 1900-01-01). The DGEG may grant less capacity than requested when it was
requested in excess (`excessivo` is a judgment); otherwise it grants what was requested. -/
def atribuicaoAdmissivel (excessivo : Bool) (pedida atribuida : Nat) : Bool :=
  decide (atribuida = pedida) || (excessivo && decide (atribuida < pedida))

/-- Source: DL 15/2022 [decreto] art. 221 n.º 5 (vigor 1900-01-01). Automatic rejection when there
is no injection capacity available; by n.º 8 as written, taken alone, only for the ZLT of renewable
sources of oceanic origin or location. This is the main reading (see the findings). -/
def rejeitadoAutomaticamente (zltOceanica : Bool) (capacidadeDisponivel : Nat) : Bool :=
  zltOceanica && decide (capacidadeDisponivel = 0)

/-- Source: DL 15/2022 [decreto] art. 221 n.os 5, 8, 11 (vigor 1900-01-01). N.º 11 as written too:
n.º 8 applies only to projects of the Mira ZLT (`noMira`), so n.º 5 is confined to the oceanic ZLT
for those alone. -/
def rejeitadoPelaLetraDoN11 (noMira zltOceanica : Bool) (capacidadeDisponivel : Nat) : Bool :=
  decide (capacidadeDisponivel = 0) && (!noMira || zltOceanica)

/-- Source: DL 15/2022 [decreto] art. 221 n.os 5, 8, 11 (vigor 1900-01-01). The references read as
n.os 6 e 7 (n.º 8) and 9 e 10 (n.º 11): n.º 5 applies in every ZLT. -/
def rejeitadoRemissoesCorrigidas (capacidadeDisponivel : Nat) : Bool :=
  decide (capacidadeDisponivel = 0)

/-- **Finding.** A request with no capacity, outside the sea: rejected or not as the references of
n.os 8 and 11 are read; in the Mira ZLT the two literal readings give the same. -/
theorem zlt_fora_do_mar_depende_da_leitura :
    rejeitadoAutomaticamente false 0 = false ∧ rejeitadoPelaLetraDoN11 false false 0 = true ∧
    rejeitadoPelaLetraDoN11 true false 0 = false ∧ rejeitadoRemissoesCorrigidas 0 = true := by
  decide

/-- Even with the authorised extension, a capacity title never exceeds 9 years (108 months). -/
theorem capacidade_max_108 (i p : Nat) (a : Bool) (h : capacidadeValida i p a = true) : i + p ≤ 108 := by
  simp only [capacidadeValida, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  rcases h2 with h2 | ⟨_, h3⟩ <;> omega

/-! ## Art. 226: legal and ownership unbundling of the RNT operator -/

/-- Conditions a) to h) of art. 226 n.º 2, each as a judgment. -/
structure Separacao where
  semControloSobreProducaoComercializacao : Bool
  semControloPorProdutores : Bool
  semDesignacaoDeAdministradoresNaProducao : Bool
  semDesignacaoPorProdutores : Bool
  gestoresSemFuncoesNaProducao : Bool
  interessesProfissionaisSalvaguardados : Bool
  poderDecisorioEfetivo : Bool
  codigoEticoPublicado : Bool

/-- Source: DL 15/2022 [decreto] art. 226 n.º 2 a)-h) (vigor 1900-01-01). All eight minimum criteria
hold. a) to d) are judged with n.º 3, which n.º 4 does not apply to the State or to the companies it
controls. -/
def criteriosAaH (s : Separacao) : Bool :=
  s.semControloSobreProducaoComercializacao && s.semControloPorProdutores && s.semDesignacaoDeAdministradoresNaProducao &&
  s.semDesignacaoPorProdutores && s.gestoresSemFuncoesNaProducao && s.interessesProfissionaisSalvaguardados &&
  s.poderDecisorioEfetivo && s.codigoEticoPublicado

/-- Source: DL 15/2022 [decreto] art. 226 n.º 2 i) and n.º 4 (vigor 1900-01-01). No entity may hold more than 25 % of the RNT
operator's capital or of its controlling companies (milli-percent; exactly 25 % is allowed); the cap does not apply to the
State or State-controlled companies. -/
def capitalAdmissivel (estadoOuControladaPeloEstado : Bool) (participacao : Rate) : Bool :=
  estadoOuControladaPeloEstado || decide (participacao ≤ 25000)

/-- Source: DL 15/2022 [decreto] art. 226 n.º 1-2 (vigor 1900-01-01). The operator is legally and ownership independent when
a) to h) hold and every holder respects the capital cap of i). -/
def operadorIndependente (s : Separacao) (participacoes : List (Bool × Rate)) : Bool :=
  criteriosAaH s && participacoes.all fun p => capitalAdmissivel p.1 p.2

theorem capital_cliff : capitalAdmissivel false 25000 = true ∧ capitalAdmissivel false 25001 = false ∧
    capitalAdmissivel true 100000 = true := by decide

/-! ## Art. 227 n.º 6, 8: certification of the RNT operator -/

/-- Source: DL 15/2022 [decreto] art. 227 n.º 6 (vigor 1900-01-01). ERSE drafts its decision within
four months of the request, the end passing to a working day. -/
def prazoProjetoDecisao (apresentacao : Date) : Date := limiteMesesUteis apresentacao 4

/-- Source: DL 15/2022 [decreto] art. 227 n.º 6 (vigor 1900-01-01). After four months without a draft, a draft decision granting
certification is deemed tacitly issued. -/
def projetoTacitoConcede (apresentacao : Date) (projeto : Option Date) (hoje : Date) : Bool :=
  !(projeto.any fun d => decide (d ≤ prazoProjetoDecisao apresentacao)) && decide (prazoProjetoDecisao apresentacao < hoje)

/-- Source: DL 15/2022 [decreto] art. 227 n.º 8 (vigor 1900-01-01). ERSE adopts the final decision
within two months of receiving the Commission's opinion, the end passing to a working day. -/
def prazoDecisaoDefinitiva (parecerRecebido : Date) : Date := limiteMesesUteis parecerRecebido 2

/-- A request of 25 December 2025: the four months end on Saturday and holiday 25 April, so a draft
of Monday the 27th is in time. -/
example : prazoProjetoDecisao ⟨2025, 12, 25⟩ = ⟨2026, 4, 27⟩ ∧
    projetoTacitoConcede ⟨2025, 12, 25⟩ (some ⟨2026, 4, 27⟩) ⟨2026, 4, 28⟩ = false ∧
    projetoTacitoConcede ⟨2025, 12, 25⟩ none ⟨2026, 4, 28⟩ = true := by
  decide +kernel

/-- An opinion received on 1 March 2026: two months end on the holiday of 1 May, a Friday, and the
period of a procedure also passes over the Saturday, to the 4th. -/
example : prazoDecisaoDefinitiva ⟨2026, 3, 1⟩ = ⟨2026, 5, 4⟩ := by decide +kernel

end Law.Acts.DL_15_2022.P004
