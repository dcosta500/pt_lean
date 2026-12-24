import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 24-D/2022 (Orçamento do Estado para 2023), batch 034: arts. 165 to 233

## Articles formalized
art. 165 (capitation paid by the regional local authorities to the regional health services: workers on 2023-01-01
× 31,22 % of the SNS per-capita cost, collected by retention up to a ceiling, arrears carried forward), 166 (transitory
acquisition of shareholdings: conditions, technical studies a) to d), debt limit not an obstacle, art. 52 n.º 3 a)
obligation on excess, dissolution within six months, prior TdC control, loans), 168 (AML: 31 225 005 €, sequential
deduction FEF → IRS → IVA → derrama → IMI, monthly twelfths by the 15th), 169 (PART 138 600 000 €, + up to
50 000 000 € and + up to 60 000 000 €, 20 000 000 € densification programme), 174 (asbestos removal: eligibility,
30-day decision, non-refundable share up to 100 / 80 / 70 % by priority, remainder refundable), 177 (transfer of the
heating/road diesel harmonisation revenue up to 32 000 000 €), 179 (60-day deadline for the deposit-system portaria),
184 (carbon tax on flights in aircraft up to 19 seats from July 2023: TC × 10 × L × (D + 1), scope, exemptions, 90-day
regulation), 188 (ISP: 10 000 000 € cap to IFAP, 30 000 000 € to the Fundo Ambiental, 3 % AT retention), 189 (0,06 €/l
increase of the coloured-diesel subsidy up to 2 000 l), 191 (petrol / LPG subsidy to small fishing, small aquaculture,
sea-salt extraction), 199 (TdC certification and opinion by 30 June of the next year), 202 (large fires: ≥ 4 500 ha or
≥ 10 % of the municipality; exemptions and exclusions from prior control; 30-day remittance), 207 (simplified residence
permits in 2023: concession and renewal checks, fee exemption for minors), 214 n.º 2 (cession of public property to
housing cooperatives for at least 75 years), 216 (municipal pre-emption in tax-enforcement sales), 224 (mínimo de
existência for 2022 income: 9 870 €, slope 3, 11 620 € × sujeitos passivos exclusion, never more tax than old art. 70),
225 (mínimo de existência for 2023 income: slopes 2,3 and 1,3 around L), 231 (20 % uplift of excess electricity/gas
costs, periods starting in 2022), 232 (40 % uplift of agricultural inputs, periods starting in 2022 and 2023), 233
(FEFSS: 2 p.p. of the IRC rates; 2023 transfer).

Triaged: art. 181 (superseded, 2023), 209 (superseded, 2023), 211 (superseded, 2023 study / 2024 implementation).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are exact (`Law.scaled`,
  units of 10⁻⁵ cent); the statute never says how to round.
* Entry into force: 1 January 2023 (art. 284, read from the DB). Deadlines "no prazo de N dias após a entrada em vigor"
  are counted in calendar days from that date (arts. 179, 184 n.º 7, 191 n.º 4).
* Values outside the batch are parameters: the SNS per-capita cost (INE), the retention ceiling of Lei 73/2013 art. 39,
  the TC of Lei 75-B/2020 art. 390, the IEC reduced-rate gap, the per-municipality split of art. 168 n.º 5, the
  art. 70 CIRS values (valor de referência, 1st-bracket limit and rate, general-expenses limit) for 2023.
* Art. 165 n.º 3: retention per period is min(due + arrears, ceiling); what is not retained is carried to the next
  retention (`retencao165_conserva`).
* Art. 166 n.º 6: "seis meses a contar da concretização formal" counted in calendar months, clamped to month end.
* Art. 168 n.º 3: the deduction waterfall takes each source in order until the amount is reached
  (`deducoes_total`: total deducted = min(amount, sum of sources)).
* Art. 174 n.º 5: "até X %" is read as a share of the comparticipação itself, since n.º 6 makes the rest of that
  comparticipação refundable.
* Art. 184 n.º 2 d): D = distance in thousands of km "arredondado à primeira casa decimal", read half-up; working in
  tenths, TC × 10 × L × (D + 1) = TC × L × (D₁₀ + 10), an integer multiple of TC. "a partir de julho de 2023" is read
  as flights on or after 2023-07-01.
* Art. 191 n.º 2 extends the LPG discount only to small fishing ("O subsídio à pequena pesca artesanal e costeira"),
  n.º 3 extends n.os 1 and 2 to sea-salt extraction; so small aquaculture gets petrol only (`aquicultura_sem_gpl`).
* Art. 202 n.º 2: the two alternatives collapse to "area ≥ min(4 500 ha, 10 % of the municipality)"
  (`grande_incendio_min`). Areas are in ares to keep the 10 % exact.
* Art. 207 n.º 2 a) iii) bars a conviction for a crime punishable (abstract maximum) with more than one year; n.º 4 a)
  bars renewal only when the imposed sentences exceed one year in total, suspended ones counting only for the listed
  crimes (`n207_concessao_vs_renovacao`, `n207_cumulo`).
* Art. 216 n.º 3: an answer after 30 working days counts as non-acceptance; working days counted by the caller.
* Arts. 224 n.º 1 a), b) and 225 a): the DB text breaks a fraction "Despesas gerais / Taxa 1.º escalão" over two lines
  (the stray line "Taxa 1.º escalão"). It is read as DE + DG/Taxa, the quotient `q` being supplied by the caller in
  cents (n.º 3 d) says "em percentagem", which would make the quotient 100 times smaller; that ambiguity is not
  resolved here). Art. 224 n.º 4 makes the tax the smaller of the new and the old art. 70 tax (`imposto224_nunca_pior`).
* Art. 225 L = ref − (LDG/Taxa × 3,3) + Lim1/3,3 is read as ref − q/3,3 + Lim1/3,3 (the only reading under which zones
  a) and b) meet at L, `n225_continuo_em_L`). Below the valor de referência art. 70 applies unchanged; that zone and the
  caps are not altered and are not modelled. Values are scaled by 330 to stay exact.
* "período de tributação que se inicie em ou após 1 de janeiro de 2022" (arts. 231 n.º 3, 232 n.º 2) is read as the
  period starting in 2022 for art. 231; for art. 232 n.º 1 limits it to periods starting in 2022 and 2023.
* Art. 233 n.º 2 a) gives no floor: if the 2022 settlement is below the 2022 transfer, a) is negative and reduces b).
* Art. 168 n.º 7: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
  The other fixed dates of the module are still nominal.
* Art. 174 n.º 3: the 30 days belong to an administrative procedure: working days (Código
  do Procedimento Administrativo, art. 87, `cpaEnd`). The other reading: consecutive days.

## Year comparison (Lei 82/2023, OE 2024, read from the DB, defined locally)
* AML (art. 176): 31 225 005 € → 43 131 581 €; the 2024 table sums to its total (`aml2024_tabela_soma`); the 2023
  amount splits into exact twelfths in cents, the 2024 one does not (remainder 8 cents) (`aml_duodecimos`).
* ISP consignment (art. 180): 10 000 000 € and 30 000 000 € and the 3 % retention unchanged (`isp_2023_2024`).
* Asbestos (art. 177): same 100 / 80 / 70 % ceilings and 30-day decision (`amianto_2023_2024`).
* Large fires (art. 211): same 4 500 ha / 10 % threshold (`incendio_2023_2024`).

## Notes (not findings)
* Art. 189: the 0,06 €/l increase is all-or-nothing at 2 000 l (`n189_cliff`): 120 € at 2 000 l, 0 at 2 001 l.
* Art. 224 n.º 2: for one sujeito passivo, the abatement at 11 620 € is positive iff DE + q < 4 620 € (and g > DE), in
  which case it drops to 0 one cent later (`n224_cliff`). Whether this bites depends on parameters not in the batch.
* Art. 231 n.º 4 speaks of activity started in the period beginning on or after 1 January 2021, i.e. the comparison
  period of n.º 2; consistent.
* Art. 179 and 184 n.º 7: the regulation deadlines (2023-03-02 and 2023-04-01) fall before the July 2023 start of the
  carbon tax (`n184_regulamento_antes`).
* Art. 214: only the 75-year minimum of n.º 2 is decidable; the other numbers are programmatic.

## Findings
None.

## Left out
Art. 166 n.º 3 contents (judgments, `Bool`); 168 n.os 1, 4, 6; 169 n.º 3 quarterly despacho; 174 n.os 7 to 9; 177 n.º 1;
184 n.os 4, 5; 199 n.º 2 applicable rules; 202 n.º 1 urgency judgment; 207 n.os 5 to 7; 214 n.os 1, 3 to 5; 216 n.º 2
(contents of the letter); 233 n.º 3.
-/

namespace Law.Acts.Lei_24_D_2022.P034

open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 24-D/2022 [decreto] art. 284 (vigor 1900-01-01). Entry into force on 1 January 2023. -/
def entradaEmVigor : Date := ⟨2023, 1, 1⟩

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The taxation period "com início em ou após 1 de janeiro de `y`": the period whose start falls in year `y`. -/
def periodoIniciadoEm (inicio : Date) (y : Nat) : Bool :=
  decide ((⟨y, 1, 1⟩ : Date) ≤ inicio) && decide (inicio < (⟨y + 1, 1, 1⟩ : Date))

/-! ## Art. 165 -/

/-- Paying entities of art. 165 n.º 1. -/
inductive Entidade165 where
  | autarquia | servicoMunicipalizado | empresaLocal
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 165 n.º 1 (vigor 1900-01-01). The entity pays the regional health service
only if it belongs to the Autonomous Regions of Madeira or the Azores (any of the three entity kinds). -/
def pagaSRS (_e : Entidade165) (regiaoAutonoma : Bool) : Bool := regiaoAutonoma

/-- Source: Lei 24-D/2022 [decreto] art. 165 n.º 2 (vigor 1900-01-01). Capitation rate: 31,22 % of the SNS per-capita cost. -/
def taxaCapitacao : Rate := 31220

/-- Source: Lei 24-D/2022 [decreto] art. 165 n.º 2 (vigor 1900-01-01). Amount due (10⁻⁵ cent): workers registered at
DGAL on 2023-01-01 × 31,22 % × SNS per-capita cost (INE, parameter). -/
def montante165 (trabalhadores : Nat) (custoPerCapita : Cents) : Int :=
  scaled ((trabalhadores : Int) * custoPerCapita) taxaCapitacao

/-- Source: Lei 24-D/2022 [decreto] art. 165 n.º 2 (vigor 1900-01-01). Date of the worker count. -/
def dataContagem165 : Date := ⟨2023, 1, 1⟩

/-- Source: Lei 24-D/2022 [decreto] art. 165 n.º 3 (vigor 1900-01-01). One retention by DGAL: the amount retained
(up to the Lei 73/2013 art. 39 ceiling, parameter) and the arrears carried to the next retention. -/
def retencao165 (devido atraso limite : Int) : Int × Int :=
  let total := devido + atraso
  let r := max 0 (min total limite)
  (r, total - r)

theorem retencao165_conserva (d a l : Int) :
    (retencao165 d a l).1 + (retencao165 d a l).2 = d + a ∧ (retencao165 d a l).1 ≤ max 0 l := by
  unfold retencao165; simp only; omega

theorem montante165_mono (n₁ n₂ : Nat) (c : Cents) (hc : 0 ≤ c) (h : n₁ ≤ n₂) :
    montante165 n₁ c ≤ montante165 n₂ c := by
  unfold montante165 scaled taxaCapitacao; simp only [Cents] at *
  have : (n₁ : Int) ≤ n₂ := by exact_mod_cast h
  have := Int.mul_le_mul_of_nonneg_right this hc
  omega

/-! ## Art. 166 -/

/-- Facts of a transitory acquisition under art. 166. -/
structure Aquisicao166 where
  /-- participation held directly or indirectly through local companies of which the municipality is participant -/
  participacaoViaEmpresaLocal : Bool
  /-- all the shareholdings are acquired -/
  totalidade : Bool
  /-- exclusive purpose: subsequent internalisation of the activities -/
  finalidadeInternalizacao : Bool
  /-- prior technical studies proving the economic-financial and social benefit -/
  estudosPrevios : Bool
  /-- the studies cover criteria a) to d) of n.º 3 -/
  criterioA : Bool
  criterioB : Bool
  criterioC : Bool
  criterioD : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 166 n.os 1, 2, 3 (vigor 1900-01-01). The acquisition may take place (the
art. 32.º Lei 50/2012 requirements do not apply). The municipality's debt position is not a condition (n.º 4). -/
def aquisicaoPermitida (a : Aquisicao166) : Bool :=
  a.participacaoViaEmpresaLocal && a.totalidade && a.finalidadeInternalizacao && a.estudosPrevios &&
  a.criterioA && a.criterioB && a.criterioC && a.criterioD

/-- Source: Lei 24-D/2022 [decreto] art. 166 n.os 5, 8 (vigor 1900-01-01). After internalisation (or a loan for the
acquisition), the municipality must comply with Lei 73/2013 art. 52 n.º 3 a) iff total debt exceeds the n.º 1 limit. -/
def obrigadoArt52n3a (dividaTotal limite : Cents) : Bool := decide (dividaTotal > limite)

/-- Source: Lei 24-D/2022 [decreto] art. 166 n.º 6 (vigor 1900-01-01). Deadline for the dissolution resolution:
six months from the formal completion of the acquisition. -/
def prazoDissolucao (concretizacao : Date) : Date := addMonths concretizacao 6

/-- Source: Lei 24-D/2022 [decreto] art. 166 n.º 7 (vigor 1900-01-01). The acquisition may produce effects only after
the TdC prior control (visto) and the n.º 2 art. 54.º Lei 50/2012 communication. -/
def aquisicaoEficaz (a : Aquisicao166) (visto comunicada : Bool) : Bool :=
  aquisicaoPermitida a && visto && comunicada

/-- Month-end clamp: completion on 31 August 2023 gives 29 February 2024. -/
theorem n166_prazo_fim_mes : prazoDissolucao ⟨2023, 8, 31⟩ = ⟨2024, 2, 29⟩ := by decide

/-! ## Art. 168 -/

/-- Source: Lei 24-D/2022 [decreto] art. 168 n.º 2 (vigor 1900-01-01). Global transfer to the AML: 31 225 005 €. -/
def montanteAML2023 : Cents := 31225005 * euro

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 2 (vigor 1900-01-01). OE 2024 global transfer to the AML: 43 131 581 €. -/
def montanteAML2024 : Cents := 43131581 * euro

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 5 (vigor 1900-01-01). OE 2024 split by municipality (euros), Alcochete
to Vila Franca de Xira. -/
def tabelaAML2024 : List Int :=
  [510613, 2991356, 2234987, 494660, 1542960, 4868957, 3917040, 2051957, 939229, 1344700, 1948342, 2868770,
   1656577, 2702328, 1244303, 2728761, 6241263, 2844778]

/-- Source: Lei 24-D/2022 [decreto] art. 168 n.º 3 (vigor 1900-01-01). Sequential deduction: from each source in order
(FEF, variable IRS share, IVA share, derrama, IMI) until the amount needed is exhausted. -/
def deducoes (necessario : Cents) : List Cents → List Cents
  | [] => []
  | s :: ss =>
    let d := max 0 (min necessario s)
    d :: deducoes (necessario - d) ss

/-- Sum of a list of amounts. -/
def soma : List Int → Int
  | [] => 0
  | x :: xs => x + soma xs

/-- Sources are nonnegative. -/
def NaoNeg : List Int → Prop
  | [] => True
  | x :: xs => 0 ≤ x ∧ NaoNeg xs

theorem deducoes_total : ∀ (ss : List Int) (n : Int), 0 ≤ n → NaoNeg ss →
    soma (deducoes n ss) = min n (soma ss)
  | [], n, hn, _ => by simp [deducoes, soma]; omega
  | s :: ss, n, hn, ⟨hs, hss⟩ => by
    simp only [deducoes, soma]
    have ih := deducoes_total ss (n - max 0 (min n s)) (by omega) hss
    have h0 : 0 ≤ soma ss := by
      clear ih
      induction ss with
      | nil => simp [soma]
      | cons x xs ihx => simp only [soma]; simp only [NaoNeg] at hss; have := ihx hss.2; omega
    omega

/-- Source: Lei 24-D/2022 [decreto] art. 168 n.º 7 (vigor 1900-01-01). Monthly twelfth, paid by the 15th of each month. -/
def diaLimiteTransferencia : Nat := 15

/-- Source: Lei 24-D/2022 [decreto] art. 168 n.º 7 (vigor 1900-01-01). The transfer of month `m` of 2023 is on time. -/
def transferenciaAtempada (m : Nat) (data : Date) : Bool :=
  decide (data ≤ passaFim ⟨2023, m, diaLimiteTransferencia⟩)

/-- 15 January 2023 is a Sunday. -/
example : [⟨2023, 1, 16⟩, ⟨2023, 1, 17⟩].map (transferenciaAtempada 1) = [true, false] := by
  decide +kernel

/-- The 2024 table sums to its total; the 2023 amount splits into exact twelfths in cents, the 2024 one leaves 8 cents. -/
theorem aml2024_tabela_soma : soma tabelaAML2024 * euro = montanteAML2024 := by decide

theorem aml_duodecimos :
    montanteAML2023 % 12 = 0 ∧ montanteAML2023 / 12 = 260208375 ∧ montanteAML2024 % 12 = 8 ∧
    montanteAML2024 - montanteAML2023 = 1190657600 := by decide

/-! ## Art. 169 -/

/-- Source: Lei 24-D/2022 [decreto] art. 169 n.º 1 (vigor 1900-01-01). PART financing: 138 600 000 €. -/
def financiamentoPART : Cents := 138600000 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 169 n.º 2 (vigor 1900-01-01). Extra, to keep 2022 pass prices: up to 50 000 000 €. -/
def tetoManutencaoPrecos : Cents := 50000000 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 169 n.º 3 (vigor 1900-01-01). Extra, to keep service levels: up to 60 000 000 €. -/
def tetoNiveisOferta : Cents := 60000000 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 169 n.º 4 (vigor 1900-01-01). Densification programme: 20 000 000 €. -/
def verbaDensificacao : Cents := 20000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 169 n.os 1, 2, 3 (vigor 1900-01-01). Fundo Ambiental transfers to transport
authorities are within the authorisation: n.º 2 and the quarterly n.º 3 amounts within their ceilings. -/
def transferenciasAutorizadas (n2 : Cents) (n3Trimestres : List Cents) : Bool :=
  decide (0 ≤ n2 ∧ n2 ≤ tetoManutencaoPrecos) &&
  decide (n3Trimestres.all (0 ≤ ·) = true) && decide (soma n3Trimestres ≤ tetoNiveisOferta)

theorem part_maximo_fundo_ambiental (n2 : Cents) (q : List Cents) (h : transferenciasAutorizadas n2 q = true) :
    financiamentoPART + n2 + soma q ≤ 248600000 * euro := by
  unfold transferenciasAutorizadas at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold financiamentoPART tetoManutencaoPrecos tetoNiveisOferta euro at *
  simp only [Cents] at *; omega

/-! ## Art. 174 -/

/-- Asbestos priority classes (RCM 97/2017). -/
inductive Prioridade where
  | p1 | p2 | p3
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 174 n.º 2 (vigor 1900-01-01). Eligible beneficiary: public entity managing a
listed property, currently occupied, for removal (or sealing / confinement if so indicated). -/
def elegivel174 (gestoraPublica ocupado remocaoOuSelagem : Bool) : Bool :=
  gestoraPublica && ocupado && remocaoOuSelagem

/-- Source: Lei 24-D/2022 [decreto] art. 174 n.º 3 (vigor 1900-01-01). Deadline for notifying the decision: 30 days
after submission. -/
def prazoDecisao174 (apresentacao : Date) : Date :=
  Date.ofDays (cpaEnd calendario false apresentacao.toDays 30)

/-- Submitted on 1 June 2023, a Thursday: the 30th working day is 14 July. -/
example : prazoDecisao174 ⟨2023, 6, 1⟩ = ⟨2023, 7, 14⟩ := by decide +kernel

/-- Source: Lei 24-D/2022 [decreto] art. 174 n.º 5 (vigor 1900-01-01). Ceiling of the non-refundable share. -/
def tetoFundoPerdido : Prioridade → Rate
  | .p1 => 100000
  | .p2 => 80000
  | .p3 => 70000

/-- Source: Lei 24-D/2022 [decreto] art. 174 n.os 4, 5 (vigor 1900-01-01). The non-refundable part is lawful: a
financing contract exists and it is at most the ceiling share of the comparticipação. -/
def fundoPerdidoValido (p : Prioridade) (contrato : Bool) (comparticipacao fundoPerdido : Cents) : Bool :=
  contrato && decide (0 ≤ fundoPerdido) && decide (fundoPerdido * cem ≤ tetoFundoPerdido p * comparticipacao)

/-- Source: Lei 24-D/2022 [decreto] art. 174 n.º 6 (vigor 1900-01-01). Refundable remainder. -/
def reembolsavel174 (comparticipacao fundoPerdido : Cents) : Cents := comparticipacao - fundoPerdido

/-- Priority 1 may be wholly non-refundable; priority 3 always leaves at least 30 % refundable. -/
theorem n174_reembolso (c f : Cents) (hc : 0 ≤ c) :
    fundoPerdidoValido .p1 true c c = true ∧
    (fundoPerdidoValido .p3 true c f = true → 30 * c ≤ 100 * reembolsavel174 c f) := by
  unfold fundoPerdidoValido reembolsavel174 tetoFundoPerdido cem; simp only [Cents] at *
  constructor
  · simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]; omega
  · simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Source: Lei 82/2023 [decreto] art. 177 n.os 3, 5 (vigor 1900-01-01). OE 2024 ceilings (same three classes) and
decision deadline in days. -/
def tetoFundoPerdido2024 : Prioridade → Rate
  | .p1 => 100000
  | .p2 => 80000
  | .p3 => 70000

/-- Source: Lei 82/2023 [decreto] art. 177 n.º 3 (vigor 1900-01-01). OE 2024 decision deadline: 30 days. -/
def prazoDecisaoDias2024 : Nat := 30

theorem amianto_2023_2024 (p : Prioridade) (d : Date) :
    tetoFundoPerdido p = tetoFundoPerdido2024 p ∧
    prazoDecisao174 d =
      Date.ofDays (cpaEnd calendario false d.toDays prazoDecisaoDias2024) := by
  cases p <;> exact ⟨rfl, rfl⟩

/-! ## Art. 177 -/

/-- Source: Lei 24-D/2022 [decreto] art. 177 n.º 2 (vigor 1900-01-01). Ceiling of the transfer to the Fundo Ambiental. -/
def tetoHarmonizacaoGasoleo : Cents := 32000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 177 n.º 2 (vigor 1900-01-01). Amount transferred: the heating/road diesel
harmonisation collections, up to 32 000 000 €. -/
def transferencia177 (cobrancas : Cents) : Cents := max 0 (min cobrancas tetoHarmonizacaoGasoleo)

/-! ## Art. 179 -/

/-- Source: Lei 24-D/2022 [decreto] art. 179 (vigor 1900-01-01). Deadline for the deposit-system portaria: 60 days
after entry into force. -/
def prazoPortariaDeposito : Date := entradaEmVigor.addDays 60

/-! ## Art. 184 -/

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.º 2 b) (vigor 1900-01-01). Aggravated per-capita pollution coefficient. -/
def coefPoluicao : Int := 10

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.os 1, 3 (vigor 1900-01-01). Maximum seat capacity covered. -/
def lugaresMax : Nat := 19

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.º 1 (vigor 1900-01-01). Start of the tax: July 2023. -/
def inicioTaxaCarbono : Date := ⟨2023, 7, 1⟩

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.º 2 d) (vigor 1900-01-01). D in tenths: distance in thousands of km
rounded (half-up) to the first decimal. -/
def dDecimas (km : Nat) : Nat := (km + 50) / 100

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.os 1, 2 (vigor 1900-01-01). Final value TC × CP × L × (D + 1); with D
in tenths this is TC × L × (10 × (D₁₀ + 10)) / 10. -/
def valorTaxaCarbono (tc : Cents) (lugares km : Nat) : Int :=
  tc * coefPoluicao * (lugares : Int) * ((dDecimas km : Int) + 10) / 10

/-- Exemptions of art. 184 n.º 6. -/
inductive Isencao184 where
  | eletrica | servicoPublico | vooEstado | instrucao | emergenciaMedica | buscaSalvamento | aterragemTecnica
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.os 1, 3, 6 (vigor 1900-01-01). The tax applies: flight on or after
July 2023, departing from a Portuguese airport or aerodrome, aircraft of at most 19 seats, no exemption. -/
def sujeitoTaxaCarbono (data : Date) (partidaPT : Bool) (lugares : Nat) (isencoes : List Isencao184) : Bool :=
  decide (inicioTaxaCarbono ≤ data) && partidaPT && decide (lugares ≤ lugaresMax) && isencoes.isEmpty

/-- Source: Lei 24-D/2022 [decreto] art. 184 n.º 7 (vigor 1900-01-01). Regulation deadline: 90 days after entry into force. -/
def prazoRegulamento184 : Date := entradaEmVigor.addDays 90

/-- The CP factor cancels the division: the value is exactly TC × L × (D₁₀ + 10). -/
theorem valorTaxaCarbono_exato (tc : Cents) (l km : Nat) :
    valorTaxaCarbono tc l km = tc * l * ((dDecimas km : Int) + 10) := by
  unfold valorTaxaCarbono coefPoluicao
  have : tc * 10 * l * ((dDecimas km : Int) + 10) = (tc * l * ((dDecimas km : Int) + 10)) * 10 := by
    simp only [Int.mul_comm, Int.mul_left_comm, Int.mul_assoc]
  rw [this, Int.mul_ediv_cancel _ (by decide)]

theorem dDecimas_mono {a b : Nat} (h : a ≤ b) : dDecimas a ≤ dDecimas b := by
  unfold dDecimas; exact Nat.div_le_div_right (by omega)

theorem valorTaxaCarbono_mono_km (tc : Cents) (htc : 0 ≤ tc) (l : Nat) {a b : Nat} (h : a ≤ b) :
    valorTaxaCarbono tc l a ≤ valorTaxaCarbono tc l b := by
  rw [valorTaxaCarbono_exato, valorTaxaCarbono_exato]
  have hd : (dDecimas a : Int) ≤ dDecimas b := by exact_mod_cast dDecimas_mono h
  have hl : 0 ≤ tc * (l : Int) := Int.mul_nonneg htc (by omega)
  exact Int.mul_le_mul_of_nonneg_left (by omega) hl

/-- 20 seats is outside the tax whatever the flight; both regulation deadlines precede the July 2023 start. -/
theorem n184_regulamento_antes (d : Date) (p : Bool) (i : List Isencao184) :
    sujeitoTaxaCarbono d p 20 i = false ∧
    prazoPortariaDeposito = ⟨2023, 3, 2⟩ ∧ prazoRegulamento184 = ⟨2023, 4, 1⟩ ∧
    prazoRegulamento184 < inicioTaxaCarbono := by
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  simp [sujeitoTaxaCarbono, lugaresMax]

/-! ## Art. 188 -/

/-- Source: Lei 24-D/2022 [decreto] art. 188 n.º 1 (vigor 1900-01-01). Cap of the coloured-diesel ISP consigned to IFAP. -/
def tetoIFAP : Cents := 10000000 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 188 n.º 2 (vigor 1900-01-01). Annual ISP amount consigned to the Fundo Ambiental. -/
def consignacaoFA : Cents := 30000000 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 188 n.º 3 (vigor 1900-01-01). AT retention: 3 % of the n.º 2 amount. -/
def taxaRetencaoAT : Rate := 3000

/-- Source: Lei 24-D/2022 [decreto] art. 188 n.º 1 (vigor 1900-01-01). Amount to IFAP: the coloured-diesel ISP, capped. -/
def transferenciaIFAP (receitaColorido : Cents) : Cents := max 0 (min receitaColorido tetoIFAP)

/-- Source: Lei 24-D/2022 [decreto] art. 188 n.os 2, 3 (vigor 1900-01-01). AT retention and net amount to the Fundo
Ambiental (cents). -/
def retencaoAT : Cents := scaled consignacaoFA taxaRetencaoAT / cem
def liquidoFA : Cents := consignacaoFA - retencaoAT

/-- Source: Lei 82/2023 [decreto] art. 180 n.os 1, 2, 3 (vigor 1900-01-01). OE 2024: IFAP cap, Fundo Ambiental
amount, AT retention rate. -/
def isp2024 : Cents × Cents × Rate := (10000000 * euro, 30000000 * euro, 3000)

theorem isp_2023_2024 :
    retencaoAT = 900000 * euro ∧ liquidoFA = 29100000 * euro ∧ isp2024 = (tetoIFAP, consignacaoFA, taxaRetencaoAT) := by
  decide

/-! ## Art. 189 -/

/-- Source: Lei 24-D/2022 [decreto] art. 189 (vigor 1900-01-01). Annual consumption ceiling: 2 000 l. -/
def consumoMax189 : Nat := 2000
/-- Source: Lei 24-D/2022 [decreto] art. 189 (vigor 1900-01-01). Increase: 0,06 € per litre. -/
def majoracaoPorLitro : Cents := 6

/-- Source: Lei 24-D/2022 [decreto] art. 189 (vigor 1900-01-01). Subsidy increase for small farmers, family-farming
status holders, small aquaculture, small artisanal and coastal fishing using coloured diesel up to 2 000 l a year. -/
def majoracao189 (beneficiarioElegivel : Bool) (litros : Nat) : Cents :=
  if beneficiarioElegivel && decide (litros ≤ consumoMax189) then majoracaoPorLitro * litros else 0

theorem n189_cliff : majoracao189 true 2000 = 120 * euro ∧ majoracao189 true 2001 = 0 := by decide

/-! ## Art. 191 -/

/-- Beneficiaries of art. 191. -/
inductive Beneficiario191 where
  | pequenaPesca | pequenaAquicultura | salMarinho
  deriving DecidableEq

/-- Fuels of art. 191. -/
inductive Combustivel191 where
  | gasolina | gpl
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 191 n.os 1, 2, 3 (vigor 1900-01-01). Fuel covered: petrol for fishing and
aquaculture (n.º 1), LPG for fishing (n.º 2), both for sea-salt extraction (n.º 3). -/
def coberto191 : Beneficiario191 → Combustivel191 → Bool
  | .pequenaPesca, _ => true
  | .pequenaAquicultura, .gasolina => true
  | .pequenaAquicultura, .gpl => false
  | .salMarinho, _ => true

/-- Source: Lei 24-D/2022 [decreto] art. 191 n.os 1, 2 (vigor 1900-01-01). Discount: litres × the reduction of the
fishing diesel rate (IEC art. 93.º n.º 3 b), parameter), until the regime of Lei 114/2017 art. 220.º n.º 3 is approved. -/
def subsidio191 (regimeAprovado : Bool) (b : Beneficiario191) (c : Combustivel191) (reducaoPorLitro : Cents)
    (litros : Nat) : Cents :=
  if !regimeAprovado && coberto191 b c then reducaoPorLitro * litros else 0

/-- Source: Lei 24-D/2022 [decreto] art. 191 n.º 4 (vigor 1900-01-01). Regulation deadline: 30 days. -/
def prazoPortaria191 : Date := entradaEmVigor.addDays 30

theorem aquicultura_sem_gpl (r : Cents) (l : Nat) : subsidio191 false .pequenaAquicultura .gpl r l = 0 := by
  simp [subsidio191, coberto191]

/-! ## Art. 199 -/

/-- Source: Lei 24-D/2022 [decreto] art. 199 n.os 1, 2 (vigor 1900-01-01). Deadline for the TdC certification and
opinion on the accounts of year `ano` of the elected sovereign bodies: 30 June of the next year. -/
def prazoCertificacaoTC (ano : Nat) : Date := ⟨ano + 1, 6, 30⟩

/-! ## Art. 202 -/

/-- Source: Lei 24-D/2022 [decreto] art. 202 n.º 2 (vigor 1900-01-01). Large fire: burnt area ≥ 4 500 ha or ≥ 10 % of
the municipality's area (areas in ares). -/
def grandeIncendio (ardidaAres concelhoAres : Nat) : Bool :=
  decide (ardidaAres ≥ 4500 * 100) || decide (10 * ardidaAres ≥ concelhoAres)

theorem grande_incendio_min (a c : Nat) :
    grandeIncendio a c = decide (10 * a ≥ min (45000 * 100) c) := by
  unfold grandeIncendio
  by_cases h1 : a ≥ 4500 * 100 <;> by_cases h2 : 10 * a ≥ c <;> simp [h1, h2] <;> omega

/-- Source: Lei 82/2023 [decreto] art. 211 n.º 2 (vigor 1900-01-01). OE 2024 large-fire test (same thresholds). -/
def grandeIncendio2024 (ardidaAres concelhoAres : Nat) : Bool :=
  decide (ardidaAres ≥ 4500 * 100) || decide (10 * ardidaAres ≥ concelhoAres)

theorem incendio_2023_2024 (a c : Nat) : grandeIncendio a c = grandeIncendio2024 a c := rfl

/-- Kinds of procedure or act for art. 202 n.os 3, 4. -/
inductive Ato202 where
  | combateIncendios | planoFogosRurais | sustentacaoForcasDestacadas | digitalizacaoEscolas
  | descentralizacao | contratoProgramaAutarquico | delegacaoMunicipios | outro
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 202 n.os 3, 4 (vigor 1900-01-01). Not subject to TdC prior control (exempt
under n.º 3 or excluded under n.º 4); successive and concomitant control remain. -/
def semFiscalizacaoPrevia : Ato202 → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 24-D/2022 [decreto] art. 202 n.º 5 (vigor 1900-01-01). Contracts under n.os 1 and 2 are sent to the
TdC within 30 days of signature. -/
def prazoRemessa202 (celebracao : Date) : Date := celebracao.addDays 30

/-! ## Art. 207 -/

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 1 (vigor 1900-01-01). The simplified procedure applies in 2023 while
APMA and IRN have not taken over the competences. -/
def simplificadoAplicavel (d : Date) (competenciasTransferidas : Bool) : Bool :=
  decide (d.y = 2023) && !competenciasTransferidas

/-- Facts checked for a concession with visa waiver (n.º 2). -/
structure Concessao207 where
  emPeriodoInterdicao : Bool
  indicadoNaoAdmissao : Bool
  /-- abstract maximum penalty, in months, of each crime of conviction -/
  penasAbstratasMeses : List Nat
  validadeDocumentos : List Date
  dataApresentacao : Date
  inscritoAT : Bool
  segSocialAplicavel : Bool
  segSocialRegular : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 2 a), b), c) (vigor 1900-01-01). All checks of the simplified
concession procedure pass (documents prove their facts if valid on the submission date). -/
def concessaoInstruida (c : Concessao207) : Bool :=
  !c.emPeriodoInterdicao && !c.indicadoNaoAdmissao && c.penasAbstratasMeses.all (· ≤ 12) &&
  c.validadeDocumentos.all (fun v => decide (c.dataApresentacao ≤ v)) &&
  c.inscritoAT && (!c.segSocialAplicavel || c.segSocialRegular)

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 3 (vigor 1900-01-01). Pending requests for another motive (not
art. 90.º-A Lei 23/2007) need proof of the purpose of residence. -/
def exigeComprovativoFinalidade (dispensaVisto art90A : Bool) : Bool := !dispensaVisto && !art90A

/-- A conviction, for the renewal check of n.º 4 a). -/
structure Condenacao where
  meses : Nat
  suspensa : Bool
  /-- intentional crime under Lei 23/2007 or connected, terrorism, violent or organised crime -/
  crimeQualificado : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 4 a) (vigor 1900-01-01). Months of prison counted, alone or
cumulatively: suspended sentences count only for the listed crimes. -/
def mesesContados : List Condenacao → Nat
  | [] => 0
  | c :: cs => (if !c.suspensa || c.crimeQualificado then c.meses else 0) + mesesContados cs

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 4 a), b) (vigor 1900-01-01). Renewal checks pass. -/
def renovacaoInstruida (cs : List Condenacao) (fiscalOk segSocialOk : Bool) : Bool :=
  decide (mesesContados cs ≤ 12) && fiscalOk && segSocialOk

/-- Source: Lei 24-D/2022 [decreto] art. 207 n.º 8 (vigor 1900-01-01). Fee exemption for minors, except family
regrouping of ARI holders. -/
def isentoTaxa207 (noAmbito menor reagrupamentoARI : Bool) : Bool := noAmbito && menor && !reagrupamentoARI

theorem n207_concessao_vs_renovacao :
    concessaoInstruida ⟨false, false, [36], [], ⟨2023, 3, 1⟩, true, false, false⟩ = false ∧
    renovacaoInstruida [⟨6, true, false⟩] true true = true := by decide

theorem n207_cumulo : renovacaoInstruida [⟨8, false, false⟩, ⟨8, false, false⟩] true true = false := by decide

/-! ## Art. 214 -/

/-- Source: Lei 24-D/2022 [decreto] art. 214 n.º 2 (vigor 1900-01-01). Minimum term of a cession of public property
to housing cooperatives: 75 years. -/
def cedenciaValida (anos : Nat) : Bool := decide (anos ≥ 75)

/-! ## Art. 216 -/

/-- Source: Lei 24-D/2022 [decreto] art. 216 n.º 1 (vigor 1900-01-01). The municipality ranks immediately above the
soil owner (CC art. 1535.º): `some 0` = a higher-ranked holder, `some 1` = municipality, `some 2` = soil owner. -/
def preferenteVencedor (superiorExerce municipioExerce soloExerce : Bool) : Option Nat :=
  if superiorExerce then some 0 else if municipioExerce then some 1 else if soloExerce then some 2 else none

/-- Source: Lei 24-D/2022 [decreto] art. 216 n.º 3 (vigor 1900-01-01). Acceptance within 30 working days; silence
(`none`) is non-acceptance. -/
def municipioAceitou (resposta : Option (Nat × Bool)) : Bool :=
  match resposta with
  | some (diasUteis, aceita) => aceita && decide (diasUteis ≤ 30)
  | none => false

/-- Source: Lei 24-D/2022 [decreto] art. 216 n.º 4 (vigor 1900-01-01). A sale or dação below 85 % of the base value
requires a new registered notification for the definitive exercise. -/
def exigeRenotificacao (valorVenda valorBase : Cents) : Bool := decide (valorVenda * cem < 85000 * valorBase)

theorem n216_limiar (k : Cents) :
    exigeRenotificacao (85 * k) (100 * k) = false ∧ exigeRenotificacao (85 * k - 1) (100 * k) = true := by
  unfold exigeRenotificacao cem; simp only [Cents] at *
  constructor
  · simp only [decide_eq_false_iff_not]; omega
  · simp only [decide_eq_true_eq]; omega

/-! ## Art. 224 -/

/-- Source: Lei 24-D/2022 [decreto] art. 224 n.º 1 a), b) (vigor 1900-01-01). Reference amount: 9 870 €. -/
def ref224 : Cents := 9870 * euro
/-- Source: Lei 24-D/2022 [decreto] art. 224 n.º 2 (vigor 1900-01-01). Household exclusion: 11 620 € per sujeito passivo. -/
def exclusao224 : Cents := 11620 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 224 n.º 1 a), b) (vigor 1900-01-01). Raw abatement for gross income `g`,
specific deductions `de`, and `q` = Despesas gerais / Taxa 1.º escalão (cents). -/
def raw224 (g de q : Cents) : Cents :=
  if g ≤ ref224 then ref224 - (de + q) else ref224 - 3 * (g - ref224) - (de + q)

/-- Source: Lei 24-D/2022 [decreto] art. 224 n.º 1 c), n.º 2 (vigor 1900-01-01). Abatement: floored at 0, capped at
`g − de`, and nil when the household gross income exceeds 11 620 € × number of sujeitos passivos. -/
def abat224 (g de q somaAgregado : Cents) (nSP : Nat) : Cents :=
  if somaAgregado > exclusao224 * nSP then 0 else max 0 (min (g - de) (raw224 g de q))

/-- Source: Lei 24-D/2022 [decreto] art. 224 n.º 4 (vigor 1900-01-01). Tax for 2022 income: the regime applies unless
it gives more tax than the old art. 70 CIRS (parameter), in which case the latter applies. -/
def imposto224 (impostoNovo impostoAntigo : Cents) : Cents :=
  if impostoNovo > impostoAntigo then impostoAntigo else impostoNovo

theorem imposto224_nunca_pior (n a : Int) : imposto224 n a ≤ a ∧ imposto224 n a ≤ n := by
  unfold imposto224
  by_cases h : n > a
  · rw [if_pos h]; exact ⟨Int.le_refl _, Int.le_of_lt h⟩
  · rw [if_neg h]; exact ⟨Int.not_lt.mp h, Int.le_refl _⟩

theorem raw224_continuo (de q : Cents) : raw224 ref224 de q = raw224 (ref224 + 1) de q + 3 := by
  unfold raw224 ref224 euro; simp only [Cents] at *; split <;> split <;> omega

/-- One sujeito passivo at exactly 11 620 €: the abatement is `min(g − de, 4 620 € − de − q)` (floored at 0); one cent
more and it is 0. -/
theorem n224_cliff (de q : Cents) :
    abat224 exclusao224 de q exclusao224 1 = max 0 (min (exclusao224 - de) (4620 * euro - (de + q))) ∧
    abat224 (exclusao224 + 1) de q (exclusao224 + 1) 1 = 0 := by
  unfold abat224 raw224 exclusao224 ref224 euro; simp only [Cents] at *
  constructor
  · rw [if_neg (by omega), if_neg (by omega)]; congr 2
  · rw [if_pos (by omega)]

/-! ## Art. 225 -/

/-- Parameters of art. 70 CIRS for 2023 (cents): valor de referência, 1st-bracket limit, `q` = LDG / Taxa. -/
structure P225 where
  ref : Cents
  lim1 : Cents
  q : Cents
  de : Cents

/-- Source: Lei 24-D/2022 [decreto] art. 225 c) (vigor 1900-01-01). 33 × L, with L = ref − q/3,3 + Lim1/3,3. -/
def l33 (p : P225) : Int := 33 * p.ref - 10 * p.q + 10 * p.lim1

/-- Source: Lei 24-D/2022 [decreto] art. 225 a) (vigor 1900-01-01). 330 × abatement for ref < g ≤ L:
ref − 2,3 × (g − ref) − (de + q). -/
def zonaA330 (p : P225) (g : Cents) : Int := 330 * (p.ref - p.de - p.q) - 759 * (g - p.ref)

/-- Source: Lei 24-D/2022 [decreto] art. 225 b) (vigor 1900-01-01). 330 × abatement for g > L:
L − Lim1 − 1,3 × (g − L) − de. -/
def zonaB330 (p : P225) (g : Cents) : Int := 10 * l33 p - 330 * (p.lim1 + p.de) - 13 * (33 * g - l33 p)

/-- Source: Lei 24-D/2022 [decreto] art. 225 a), b), c) (vigor 1900-01-01). 330 × raw abatement above the valor de
referência (`none` at or below it: art. 70 applies unaltered). -/
def raw225 (p : P225) (g : Cents) : Option Int :=
  if g ≤ p.ref then none else if 33 * g ≤ l33 p then some (zonaA330 p g) else some (zonaB330 p g)

/-- The zones differ by exactly L − g: they meet at L, a) lies above b) before L. -/
theorem n225_continuo_em_L (p : P225) (g : Cents) :
    zonaA330 p g - zonaB330 p g = 10 * (l33 p - 33 * g) := by
  unfold zonaA330 zonaB330 l33; simp only [Cents] at *; omega

/-- At L the taxable income g − de − abatement is exactly the 1st-bracket limit. -/
theorem n225_tributavel_em_L (p : P225) (g : Cents) (h : 33 * g = l33 p) :
    330 * (g - p.de) - zonaB330 p g = 330 * p.lim1 := by
  unfold zonaB330 at *; simp only [Cents] at *; omega

/-! ## Art. 231 -/

/-- Source: Lei 24-D/2022 [decreto] art. 231 n.º 1 (vigor 1900-01-01). Uplift: 20 %. -/
def majoracao231Taxa : Rate := 20000

/-- Source: Lei 24-D/2022 [decreto] art. 231 n.º 5 (vigor 1900-01-01). Excluded: energy activities a) or b) generating
at least 50 % of turnover. -/
def excluido231 (volumeEnergia volumeTotal : Cents) : Bool := decide (2 * volumeEnergia ≥ volumeTotal)

/-- Source: Lei 24-D/2022 [decreto] art. 231 n.os 1, 2, 3, 5, 6 (vigor 1900-01-01). Uplift (10⁻⁵ cent) of the
electricity and natural-gas costs exceeding those of the previous period (already proportional under n.º 4), net of DL
30-B/2022 support, for an eligible taxpayer in the period starting in 2022, without cumulation. -/
def majoracao231 (sujeitoElegivel : Bool) (inicioPeriodo : Date) (gastos gastosAnterior apoios : Cents)
    (volumeEnergia volumeTotal : Cents) (cumulaApoio : Bool) : Int :=
  if sujeitoElegivel && periodoIniciadoEm inicioPeriodo 2022 && !excluido231 volumeEnergia volumeTotal && !cumulaApoio
  then scaled (max 0 (gastos - gastosAnterior - apoios)) majoracao231Taxa else 0

/-! ## Art. 232 -/

/-- Inputs covered by art. 232 n.º 1 a) to d). -/
inductive Bem232 where
  | adubos | alimentacaoAnimal | aguaRega | garrafasVidro | outro
  deriving DecidableEq

/-- Source: Lei 24-D/2022 [decreto] art. 232 n.º 1 (vigor 1900-01-01). Uplift: 40 %. -/
def majoracao232Taxa : Rate := 40000

/-- Source: Lei 24-D/2022 [decreto] art. 232 n.os 1, 2, 3 (vigor 1900-01-01). Uplift (10⁻⁵ cent) of the cost of the
listed goods used in agricultural production, periods starting in 2022 or 2023, within de minimis. -/
def majoracao232 (sujeitoElegivel : Bool) (inicioPeriodo : Date) (b : Bem232) (usoAgricola deMinimisOk : Bool)
    (gasto : Cents) : Int :=
  if sujeitoElegivel && (periodoIniciadoEm inicioPeriodo 2022 || periodoIniciadoEm inicioPeriodo 2023) &&
     decide (b ≠ .outro) && usoAgricola && deMinimisOk
  then scaled gasto majoracao232Taxa else 0

/-- A period starting in 2024 gets nothing, although n.º 2 alone says "em ou após 1 de janeiro de 2022". -/
theorem n232_2024_excluido (b : Bem232) (g : Cents) : majoracao232 true ⟨2024, 1, 1⟩ b true true g = 0 := by
  have h1 : periodoIniciadoEm ⟨2024, 1, 1⟩ 2022 = false := by decide
  have h2 : periodoIniciadoEm ⟨2024, 1, 1⟩ 2023 = false := by decide
  simp [majoracao232, h1, h2]

/-! ## Art. 233 -/

/-- Source: Lei 24-D/2022 [decreto] art. 233 n.º 1 (vigor 1900-01-01). FEFSS share: two percentage points of the IRC rates. -/
def pontosFEFSS : Rate := 2000

/-- Source: Lei 24-D/2022 [decreto] art. 233 n.º 1 (vigor 1900-01-01). FEFSS revenue on a taxable amount (10⁻⁵ cent). -/
def receitaFEFSS (materiaColetavel : Cents) : Int := scaled materiaColetavel pontosFEFSS

/-- Source: Lei 24-D/2022 [decreto] art. 233 n.º 2 a), b) (vigor 1900-01-01). 2023 transfer (10⁻⁵ cent): 2022
settlement value minus the 2022 transfer, plus 50 % of the consigned revenue estimated from mapa 5. -/
def transferenciaFEFSS2023 (liquidacao2022 transferido2022 consignadoMapa5 : Cents) : Int :=
  (liquidacao2022 - transferido2022) * cem + scaled consignadoMapa5 50000

end Law.Acts.Lei_24_D_2022.P034
