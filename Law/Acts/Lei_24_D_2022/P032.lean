import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 24-D/2022 (Orçamento do Estado para 2023), batch 032: arts. 42 to 95

## Articles formalized
art. 42 (extraordinary price update of multi-year service contracts: eligibility, portaria deadline, local competence),
44 (suspension of passage to reserve / pre-retirement / availability: the four admitted circumstances), 45 (transfers to
the autonomous regions, with OE 2022 / OE 2024 comparison), 47 (regional borrowing: ban, excepted debt under the 50 % GDP
ceiling, 75 000 000 € consolidation debt), 49 (Azores inter-island public service, up to 10 052 445 €), 55 (FEF, FSM, IRS
5 %, IVA 7,5 %, parish grant; DGAL 15-day deadline), 56 (variable IRS participation paid in twelfths by day 15), 57
(exceptional moratorium until 31 December 2023), 61 (refinancing loans for decentralisation debt: 20 years, conditions a),
b), n.º 2 exception), 62 (available funds: 85 % ceiling; exclusion from Lei 8/2012), 63 (10 % arrears reduction and
retention), 64 (exceptional overshoot of the debt limit: purposes, conditions, 35 years), 66 (FFD ceilings; regulation in 30
days), 72 (Polis companies: extinction by end of Q3 2023, successors, 6 000 000 €), 74 (2024 budgets: property-sale revenue
capped at the 36-month average), 75 (housing loans excluded from total debt; 30 days to the Tribunal de Contas), 78 (20 % cap
on deductions), 79 (regularisation agreements: 25 years, minimum early amortisation, 30 % interest reduction in 180 days),
80 (debt margin 100 % for co-financed projects), 84 (social unemployment benefit: referencial + 25 % at 52+), 86 (single-parent
child benefit: +50 % / +42,5 %, effects 1 April with retroactivity to 1 January 2023), 90 (annulment of social-security
credits), 92 (FEFSS: FNRE investment up to 50 000 000 €), 95 n.os 2, 3 (data-exchange deadlines).
Nothing triaged.

## Modelling choices and readings
* Money is `Cents`; percentages are compared exactly by cross-multiplication. Entry into force 1 January 2023 (art. 284,
  read from the DB). "No prazo de N dias a contar da entrada em vigor" is `Date.addDays entradaEmVigor N`.
* Judgment and administrative facts ("comprovadamente", "estritamente necessário", "situações excecionais e devidamente
  fundamentadas", ministerial opinions and authorisations) are `Bool` inputs, never decided.
* Art. 42 n.º 3: the value thresholds of DL 197/99 art. 18 are not in the DB; the split between executive body and
  president is an input threshold.
* Art. 55 c) / art. 56 a): read with Lei 73/2013 art. 26 (DB, vigor 2019-01-01: a variable participation "até 5 %",
  the municipality may deliberate less), the 650 136 688 € of the 5 % column is the maximum and the 524 540 075 € actually
  transferred is below it (`irsVariavel_abaixo_do_maximo`).
* Art. 56 n.º 2: "em duodécimos" is exact division by 12; 524 540 075 € is not divisible into twelve whole cents
  (`duodecimo_nao_inteiro`), so the rounding is left to execution (note, not a finding).
* Art. 62 n.º 2: one-off revenue is deducted year by year before averaging (equal to deducting its average).
  n.os 5 to 7: n.º 5 keeps an entity excluded on the debt limits alone, n.º 6 also needs the reporting obligations
  (`excluido62_sem_reporte`); n.º 7 removes both when arrears >90 days rose between September 2021 and 31 December 2022.
* Art. 63 n.º 3: "o diferencial entre o objetivo estabelecido e o montante de pagamentos em atraso registados, acrescido do
  aumento verificado" has two readings: the shortfall alone, or the shortfall plus the increase over the September 2022
  base. They coincide when arrears did not rise and differ by exactly the increase otherwise (`retencao63_leituras`). The
  retention is capped at 20 % of the transfers (art. 78 / Lei 73/2013 art. 39).
* Art. 61 n.º 2: the exception to b) can only operate when the debt-service variation is negative
  (`excecao61_exige_reducao_servico`): b) fails means the present value did not fall.
* Art. 74 n.º 1: the budgeted revenue is annual, so the average is the sum of the 36 months
  divided by three. The other reading: the average is monthly, the sum divided by 36.
* Art. 80: the base increase is 20 % of the available margin (Lei 73/2013 art. 52 n.º 3 b); the DB holds only the text
  in vigor 2024-01-01, which is cited). OE 2023 raises it to 100 % only for co-financed non-eligible investment; OE 2024
  (Lei 82/2023 art. 76, read from the DB) adds a general 40 % (`margem_2023_vs_2024`).
* Art. 84: the referencial is a parameter. The only DB text of DL 220/2006 art. 24 n.º 2 (vigor 2026-08-14, marked
  revoked) reads 80 % of the IAS; with it the raised threshold is exactly 100 % IAS (`referencial84_80IAS`).
* Art. 86: income brackets 1 to 4 are given; brackets 5+ get no increase. Rights accrue from January 2023, payment from
  April 2023 with arrears.
* Art. 95 n.º 3: the initial sending is due 60 days after the IRS filing deadline (an input date); after an alteration,
  by the last day of the second month following the month of the alteration.
* Year-on-year (block 1): regional transfers OE 2022 (Lei 12/2022 art. 65) → OE 2023 → OE 2024 (Lei 82/2023 art. 46), all
  read from the DB (`transferencias_regioes_crescem`, `madeira49_2024_mais_do_dobro`); arrears reduction (Lei 12/2022 art.
  86, Lei 82/2023 art. 59) keeps 10 % with the base month moved one year (`reducao63_mesma_taxa`); deduction cap (Lei
  82/2023 art. 74) and property-sale cap (Lei 82/2023 art. 70) unchanged apart from the budget year; annulment of credits
  (Lei 82/2023 art. 82) has the same conditions; regional borrowing (Lei 82/2023 art. 47) keeps 50 % and 75 000 000 €.
* The transfer of art. 56 n.º 2 is an act, and the sendings of art. 95 n.os 2 and 3 are duties to
  report: the end passes from a Sunday or holiday
  to the next working day (Código Civil, art. 279 e), `passaFim`).
* So does the end of the 30 days of art. 75 n.º 3 (sending to the Tribunal de Contas). The other
  reading: the judicial holidays also count as holidays, because the file goes to a court. The ends
  counted from entry into force (arts. 42, 55, 66, 72 and 79) fall on working days or on a Saturday.
  The 25 April 2024 of art. 47, a holiday, does not pass: it is read as the limit of the investment.

## Notes (not findings)
* Art. 62 n.º 7 compares 31 December 2022 with September 2021 while art. 63 uses September 2022 as base: the window looks
  carried over from the previous year but is a coherent rule as written.
* Art. 61 n.º 3 points to "a parte final da alínea b) do n.º 1", which is about the residual value of leased assets; read as
  the present-value condition of b). n.º 4 cites "n.º 2" for the present value defined in n.º 1 b).
* Art. 64 n.º 6 applies Lei 73/2013 art. 51 n.º 3; in the DB text (vigor 2024-01-01) that number sets refinancing
  conditions, not a maturity; the 35-year extension is explicit, so the maximum ordinary maturity is a parameter.
* Art. 78 includes the IVA participation in the 20 % base, which Lei 73/2013 art. 39 (DB, vigor 1900-01-01) does not
  mention (`base78_inclui_iva`).
* Art. 66 n.º 1: the four domain ceilings add up exactly to the 1 204 852 860 € total (`ffd66_soma_exata`).
* Art. 74 caps the 2024 budgets in the 2023 budget law.

## Findings
None.

## Left out
Art. 42 n.º 2 (procedure by portaria, only its deadline); art. 44 n.os 2, 3 (contingent by despacho); art. 45 n.os 3, 4;
art. 49 n.º 2; art. 55 n.os 3, 4, 6; art. 62 n.os 1, 3, 4, 8; art. 63 n.º 4; art. 64 n.os 4, 7, 8; art. 66 n.os 2 to 10
except the deadline of n.º 4 (annex II not in the text); art. 72 n.os 2, 3, 6 to 8; art. 75 n.º 1; art. 79 n.os 2 to 5,
8 to 12; art. 84 n.os 2, 3; art. 92 n.os 1, 3 to 5; art. 95 n.os 1, 4 to 7 (information duties without a decidable term).
-/

namespace Law.Acts.Lei_24_D_2022.P032

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Source: Lei 24-D/2022 [decreto] art. 284 (vigor 1900-01-01). Entry into force on 1 January 2023. -/
def entradaEmVigor : Date := ⟨2023, 1, 1⟩

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Last day of the `k`-th month after the month of `t`. -/
def fimDoMesSeguinte (t : Date) (k : Nat) : Date :=
  let n := (t.m - 1) + k
  fimDoMes (t.y + n / 12) (n % 12 + 1)

/-! ## Art. 42 -/

/-- Service types covered by art. 42 n.º 1. -/
inductive Servico42 where
  | limpeza | segurancaVigilancia | manutencao | refeitorios | outro
  deriving DecidableEq, Repr

/-- Facts of a service contract relevant to art. 42 n.º 1. -/
structure Contrato42 where
  servico : Servico42
  plurianual : Bool
  celebracao : Date
  apresentacaoProposta : Date
  /-- labour indexed to the RMMG was, as proven, the determining factor of the price -/
  maoDeObraRMMGDeterminante : Bool
  /-- impact of DL 109-B/2021 -/
  impactoDL109B : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Eligibility for the extraordinary price update:
cleaning, security, maintenance or canteen services, multi-year, signed before 1 January 2023 (or, if later, on a
proposal submitted before that date), RMMG labour as determining factor, impacted by DL 109-B/2021. -/
def elegivel42 (c : Contrato42) : Bool :=
  c.servico != .outro && c.plurianual &&
    (decide (c.celebracao < ⟨2023, 1, 1⟩) || decide (c.apresentacaoProposta < ⟨2023, 1, 1⟩)) &&
    c.maoDeObraRMMGDeterminante && c.impactoDL109B

/-- Source: Lei 24-D/2022 [decreto] art. 42 n.º 1 (vigor 1900-01-01). The update is admitted only to the extent
strictly necessary to restore the value of the contracted services: never above the loss of value. -/
def atualizacaoLicita42 (c : Contrato42) (atualizacao perdaValor : Cents) : Bool :=
  elegivel42 c && decide (0 ≤ atualizacao) && decide (atualizacao ≤ perdaValor)

/-- Source: Lei 24-D/2022 [decreto] art. 42 n.º 2 (vigor 1900-01-01). Deadline for the portaria: 10 days after entry
into force. -/
def prazoPortaria42 : Date := Date.addDays entradaEmVigor 10

/-- Authorities for the art. 42 n.º 3 authorisation. -/
inductive Competente42 where
  | membrosGoverno | orgaoExecutivo | presidente
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 42 n.º 2, n.º 3 (vigor 1900-01-01). Who authorises: for contracts with Lei
73/2013 art. 2 entities, the president up to the DL 197/99 art. 18 threshold (a parameter), the executive body above;
otherwise the Government members (finance and sector). -/
def competente42 (entidadeLocal : Bool) (valor limitePresidente : Cents) : Competente42 :=
  if entidadeLocal then (if valor ≤ limitePresidente then .presidente else .orgaoExecutivo) else .membrosGoverno

/-- A contract signed in 2023 on a proposal also submitted in 2023 is never eligible. -/
theorem elegivel42_proposta_2023 (c : Contrato42) (h1 : ⟨2023, 1, 1⟩ ≤ c.celebracao)
    (h2 : ⟨2023, 1, 1⟩ ≤ c.apresentacaoProposta) : elegivel42 c = false := by
  have a : ¬ c.celebracao < ⟨2023, 1, 1⟩ := fun h => by
    change c.celebracao.key < Date.key ⟨2023, 1, 1⟩ at h
    change Date.key ⟨2023, 1, 1⟩ ≤ c.celebracao.key at h1
    omega
  have b : ¬ c.apresentacaoProposta < ⟨2023, 1, 1⟩ := fun h => by
    change c.apresentacaoProposta.key < Date.key ⟨2023, 1, 1⟩ at h
    change Date.key ⟨2023, 1, 1⟩ ≤ c.apresentacaoProposta.key at h2
    omega
  simp [elegivel42, a, b]

/-! ## Art. 44 -/

/-- Facts of a security-force member for art. 44 n.º 1. -/
structure Agente44 where
  saudeAtestada : Bool
  limiteIdadeOuPermanencia : Bool
  condicoesEstatutarias : Bool
  anosServico : Nat
  idade : Nat
  exclusaoPromocao : Bool
  condicoesReunidasEm2023 : Bool

/-- Source: Lei 24-D/2022 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Passage to reserve, pre-retirement or availability
only in the circumstances a) health, b) age/permanence limits or statutory conditions after 36 years of service and 55 of
age, c) exclusion from promotion, d) conditions already met at entry into force. -/
def passagemPermitida44 (a : Agente44) : Bool :=
  a.saudeAtestada ||
    (a.limiteIdadeOuPermanencia || (a.condicoesEstatutarias && decide (36 ≤ a.anosServico) && decide (55 ≤ a.idade))) ||
    a.exclusaoPromocao || a.condicoesReunidasEm2023

/-- With 40 years of service but age 54, and no other circumstance, the statutory conditions do not suffice. -/
theorem passagem44_idade_54 :
    passagemPermitida44 ⟨false, false, true, 40, 54, false, false⟩ = false ∧
    passagemPermitida44 ⟨false, false, true, 36, 55, false, false⟩ = true := by decide

/-! ## Art. 45 -/

/-- Autonomous regions. -/
inductive Regiao where
  | acores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Transfers under LFRA art. 48 for 2023. -/
def transfer48_2023 : Regiao → Cents
  | .acores => 186367543 * euro
  | .madeira => 181235924 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Transfers under LFRA art. 49 for 2023. -/
def transfer49_2023 : Regiao → Cents
  | .acores => 102502149 * euro
  | .madeira => 45308981 * euro

/-- Source: Lei 12/2022 [corpo] art. 65 n.º 1, n.º 2 (vigor 1900-01-01). OE 2022 transfers (art. 48, art. 49). -/
def transfer2022 : Regiao → Cents × Cents
  | .acores => (181399300 * euro, 99769615 * euro)
  | .madeira => (173768704 * euro, 43442176 * euro)

/-- Source: Lei 82/2023 [decreto] art. 46 n.º 1, n.º 2 (vigor 1900-01-01). OE 2024 transfers (art. 48, art. 49). -/
def transfer2024 : Regiao → Cents × Cents
  | .acores => (203305246 * euro, 111817885 * euro)
  | .madeira => (196712213 * euro, 108191717 * euro)

/-- Every transfer line strictly increases from 2022 to 2023 and from 2023 to 2024. -/
theorem transferencias_regioes_crescem (r : Regiao) :
    (transfer2022 r).1 < transfer48_2023 r ∧ transfer48_2023 r < (transfer2024 r).1 ∧
    (transfer2022 r).2 < transfer49_2023 r ∧ transfer49_2023 r < (transfer2024 r).2 := by
  cases r <;> decide

/-- Madeira's art. 49 transfer more than doubles from OE 2023 to OE 2024. -/
theorem madeira49_2024_mais_do_dobro : 2 * transfer49_2023 .madeira < (transfer2024 .madeira).2 := by decide

/-! ## Art. 47 -/

/-- Source: Lei 24-D/2022 [decreto] art. 47 n.º 2 (vigor 1900-01-01). The exceptions of a) to c) apply only while total
regional debt, excluding the 2020/2021 COVID borrowing, does not exceed 50 % of the regional GDP of the last year
published by INE. -/
def excecaoAtiva47 (dividaTotal dividaCovid pib : Cents) : Bool :=
  decide (100 * (dividaTotal - dividaCovid) ≤ 50 * pib)

/-- Kinds of new regional debt for art. 47. -/
inductive Divida47 where
  | fundosEuropeus | subvencoesReembolsaveis
  | habitacao (realizacao : Date)
  | consolidacao
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 47 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). New regional borrowing is banned,
except a) to c) under the 50 % ceiling (housing investment to be made by 25 April 2024), and consolidation debt up to
75 000 000 € per region with the finance minister's authorisation. -/
def endividamentoLicito47 (d : Divida47) (montante dividaTotal dividaCovid pib : Cents) (autorizacaoFinancas : Bool) :
    Bool :=
  match d with
  | .fundosEuropeus | .subvencoesReembolsaveis => excecaoAtiva47 dividaTotal dividaCovid pib
  | .habitacao t => excecaoAtiva47 dividaTotal dividaCovid pib && decide (t ≤ ⟨2024, 4, 25⟩)
  | .consolidacao => autorizacaoFinancas && decide (montante ≤ 75000000 * euro)
  | .outra => false

/-- Housing investment realised after 25 April 2024 is not excepted, whatever the debt ratio. -/
theorem habitacao47_prazo (m d c p : Int) (a : Bool) :
    endividamentoLicito47 (.habitacao ⟨2024, 4, 26⟩) m d c p a = false := by
  have : decide ((⟨2024, 4, 26⟩ : Date) ≤ ⟨2024, 4, 25⟩) = false := by decide
  simp only [endividamentoLicito47, this, Bool.and_false]

/-! ## Art. 49 -/

/-- Source: Lei 24-D/2022 [decreto] art. 49 n.º 1 (vigor 1900-01-01). State contribution to the Azores inter-island
public-service transport: up to 10 052 445 €. -/
def comparticipacaoLicita49 (montante : Cents) : Bool := decide (montante ≤ 10052445 * euro)

/-! ## Arts. 55 and 56 -/

/-- Source: Lei 24-D/2022 [decreto] art. 55 n.º 1 a), b), c), d), n.º 5 (vigor 1900-01-01). 2023 amounts: FEF, FSM,
5 % IRS participation, 7,5 % IVA participation, and the parish general grant. -/
structure Participacoes55 where
  fef : Cents := 2328098713 * euro
  fsm : Cents := 215258056 * euro
  irs5 : Cents := 650136688 * euro
  iva : Cents := 61341426 * euro
  freguesias : Cents := 293206709 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 55 n.º 1 c), d) (vigor 1900-01-01). Participation rates in milli-percent: 5 %
of IRS, 7,5 % of IVA revenue. -/
def taxaIRS55 : Rate := 5000
/-- Source: Lei 24-D/2022 [decreto] art. 55 n.º 1 d) (vigor 1900-01-01). IVA participation rate, 7,5 %. -/
def taxaIVA55 : Rate := 7500

/-- Source: Lei 24-D/2022 [decreto] art. 55 n.º 2 (vigor 1900-01-01). DGAL must communicate the elements to each
municipality within 15 days of entry into force. -/
def prazoDGAL55 : Date := Date.addDays entradaEmVigor 15

/-- Source: Lei 24-D/2022 [decreto] art. 56 n.º 1 a) (vigor 1900-01-01). Variable IRS participation transferred in 2023. -/
def irsVariavel56 : Cents := 524540075 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Monthly transfer: one twelfth, by day 15 of the
month of 2023, with `12 * pago = total` exactly. -/
def pagamentoDuodecimo56Licito (mes : Nat) (dataPagamento : Date) (pago total : Cents) : Bool :=
  decide (dataPagamento ≤ passaFim ⟨2023, mes, 15⟩) && decide (12 * pago = total)

/-- 15 January 2023 is a Sunday. -/
example : [⟨2023, 1, 16⟩, ⟨2023, 1, 17⟩].map (pagamentoDuodecimo56Licito 1 · 1 12) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 73/2013 [corpo] art. 26 n.º 1 (vigor 2019-01-01). Municipalities have a variable participation of up to
5 % of IRS (in milli-percent). -/
def taxaMaxIRS26 : Rate := 5000

/-- The variable IRS actually transferred stays below the 5 % column; the gap is the IRS waived by municipalities. -/
theorem irsVariavel_abaixo_do_maximo :
    irsVariavel56 < ({} : Participacoes55).irs5 ∧
    ({} : Participacoes55).irs5 - irsVariavel56 = 125596613 * euro ∧ taxaIRS55 = taxaMaxIRS26 := by decide

/-- No exact twelfth in whole cents exists for the art. 56 a) amount. -/
theorem duodecimo_nao_inteiro (d : Date) (p : Int) (m : Nat) :
    pagamentoDuodecimo56Licito m d p irsVariavel56 = false := by
  have : ¬ (12 * p = irsVariavel56) := by
    unfold irsVariavel56 euro; simp only [Cents] at *; omega
  simp [pagamentoDuodecimo56Licito, this]

/-! ## Art. 57 -/

/-- Source: Lei 24-D/2022 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Moratorium available to municipalities with a
running FAM assistance loan (Lei 53/2014 arts. 45, 46), on capital due up to 2023, lasting until 31 December 2023. -/
def moratoriaAplicavel57 (emprestimoAssistencia : Bool) (vencimentoPrestacao hoje : Date) : Bool :=
  emprestimoAssistencia && decide (vencimentoPrestacao ≤ ⟨2023, 12, 31⟩) && decide (hoje ≤ ⟨2023, 12, 31⟩)

/-- Source: Lei 24-D/2022 [decreto] art. 57 n.º 2 (vigor 1900-01-01). The moratorium amount is spread over the
remaining capital instalments: the additions must sum to the deferred amount. -/
def redistribuicaoValida57 (moratoria : Cents) (acrescimos : List Cents) : Bool :=
  acrescimos.all (0 ≤ ·) && decide (acrescimos.foldl (· + ·) 0 = moratoria)

/-! ## Art. 61 -/

/-- Source: Lei 24-D/2022 [decreto] art. 61 n.º 1, n.º 2 (vigor 1900-01-01). A new loan to pay decentralisation debt:
at most 20 years, a) no increase in total debt, b) when refinancing, present value of the new charges below that of the
old ones, unless (n.º 2) the reduction of the present value exceeds the variation of the debt service. -/
def emprestimoLicito61 (prazoAnos : Nat) (variacaoDividaTotal : Int) (refinancia : Bool)
    (vaNovo vaAntigo variacaoServicoDivida : Cents) : Bool :=
  decide (prazoAnos ≤ 20) && decide (variacaoDividaTotal ≤ 0) &&
    (!refinancia || decide (vaNovo < vaAntigo) || decide (vaAntigo - vaNovo > variacaoServicoDivida))

/-- If b) fails, the n.º 2 exception can only save the loan when the debt service falls. -/
theorem excecao61_exige_reducao_servico (p : Nat) (v : Int) (n a s : Int) (hb : ¬ n < a)
    (h : emprestimoLicito61 p v true n a s = true) : s < 0 := by
  simp [emprestimoLicito61, Cents] at h
  omega

/-! ## Art. 62 -/

/-- Source: Lei 24-D/2022 [decreto] art. 62 n.º 2 (vigor 1900-01-01). For entities with arrears at 31 December 2022, the
six-month own-revenue forecast is at most 85 % of the average of the homologous revenue of the two last years, net of
one-off revenue. -/
def previsaoLicita62 (comAtrasos : Bool) (previsao r1 e1 r2 e2 : Cents) : Bool :=
  !comAtrasos || decide (2 * 100 * previsao ≤ 85 * ((r1 - e1) + (r2 - e2)))

/-- Source: Lei 24-D/2022 [decreto] art. 62 n.º 5, n.º 6, n.º 7 (vigor 1900-01-01). Exclusion from Lei 8/2012 and DL
127/2012: kept by those excluded in 2022 that meet the debt limits at 31 December 2022 (n.º 5), or granted to those
meeting the reporting obligations and the limits (n.º 6); never if arrears >90 days rose from September 2021 (n.º 7). -/
def excluido62 (excluido2022 cumpreLimites cumpreReporte aumentouAtrasos : Bool) : Bool :=
  !aumentouAtrasos && ((excluido2022 && cumpreLimites) || (cumpreReporte && cumpreLimites))

/-- Only the n.º 5 branch keeps an entity excluded without the reporting obligations. -/
theorem excluido62_sem_reporte :
    excluido62 true true false false = true ∧ excluido62 false true false false = false ∧
    excluido62 true false true false = false := by decide

/-! ## Art. 63 -/

/-- Source: Lei 24-D/2022 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Reduction rate of arrears >90 days, milli-percent. -/
def taxaReducao63 : Rate := 10000

/-- Source: Lei 24-D/2022 [decreto] art. 63 n.º 1, n.º 2 (vigor 1900-01-01). Target arrears at end 2023, ×100 000:
September 2022 base less 10 % and less the PAEL reduction (`none` for municipalities in an adjustment programme). -/
def objetivo63 (programaAjustamento : Bool) (base reducaoPAEL : Cents) : Option Int :=
  if programaAjustamento then none else some (base * (100000 - taxaReducao63) - 100000 * reducaoPAEL)

/-- Source: Lei 24-D/2022 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Missing amount (×100 000), literal reading: the
shortfall against the target plus the increase over the base. -/
def emFalta63Literal (base reducaoPAEL registado : Cents) : Int :=
  let obj := base * (100000 - taxaReducao63) - 100000 * reducaoPAEL
  max 0 (100000 * registado - obj) + 100000 * max 0 (registado - base)

/-- Art. 63 n.º 3, alternative reading: the shortfall alone (the increase is already part of it). -/
def emFalta63Simples (base reducaoPAEL registado : Cents) : Int :=
  let obj := base * (100000 - taxaReducao63) - 100000 * reducaoPAEL
  max 0 (100000 * registado - obj)

/-- Source: Lei 24-D/2022 [decreto] art. 63 n.º 3, art. 78 (vigor 1900-01-01). Retention (×100 000): the missing amount,
capped at 20 % of the transfers. -/
def retencao63 (emFalta transferencias : Int) : Int := min emFalta (20000 * transferencias)

/-- The two readings coincide when arrears did not rise and differ by exactly the increase otherwise. -/
theorem retencao63_leituras (b p r : Int) :
    (r ≤ b → emFalta63Literal b p r = emFalta63Simples b p r) ∧
    (b < r → emFalta63Literal b p r = emFalta63Simples b p r + 100000 * (r - b)) := by
  unfold emFalta63Literal emFalta63Simples
  constructor
  · intro h; have : max 0 (r - b) = 0 := by omega
    simp [this]
  · intro h; have : max 0 (r - b) = r - b := by omega
    simp [this]

/-- Source: Lei 12/2022 [corpo] art. 86 n.º 1 (vigor 1900-01-01). OE 2022: 10 % reduction of arrears (base September 2021). -/
def taxaReducao2022 : Rate := 10000
/-- Source: Lei 82/2023 [decreto] art. 59 n.º 1 (vigor 1900-01-01). OE 2024: 10 % reduction of arrears (base September 2023). -/
def taxaReducao2024 : Rate := 10000

/-- The arrears-reduction rate is the same in OE 2022, 2023 and 2024; only the base month moves. -/
theorem reducao63_mesma_taxa : taxaReducao2022 = taxaReducao63 ∧ taxaReducao63 = taxaReducao2024 := ⟨rfl, rfl⟩

/-! ## Art. 64 -/

/-- Purposes of art. 64 n.º 1 and n.º 8. -/
inductive Finalidade64 where
  | decisaoJudicial | resgateConcessao | participacaoSocial | outra
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 64 n.º 1, n.º 2, n.º 8 (vigor 1900-01-01). The Lei 73/2013 art. 52 n.º 1 limit
may be exceeded for a) final court/arbitral decisions on water/waste concessions, b) concession buy-back compensation
(with the finance minister's opinion), or n.º 8 purchase of a private stake (qualified by that minister as financial
operation); in cases a), b) the present value of the loan may not exceed the payments and the available margin at
contraction may not be below that at the start of 2023. -/
def ultrapassagemLicita64 (f : Finalidade64) (parecerFinancas : Bool) (vaEncargos pagamentos margemAtual margemInicio2023 : Cents) :
    Bool :=
  let cond := decide (vaEncargos ≤ pagamentos) && decide (margemInicio2023 ≤ margemAtual)
  match f with
  | .decisaoJudicial => cond
  | .resgateConcessao => parecerFinancas && cond
  | .participacaoSocial => parecerFinancas
  | .outra => false

/-- Source: Lei 24-D/2022 [decreto] art. 64 n.º 3 (vigor 1900-01-01). At the end of 2023 the available margin, excluding
the loan, may not be below that at the start of 2023. -/
def obrigacaoFinal64 (margemFim2023SemEmprestimo margemInicio2023 : Cents) : Bool :=
  decide (margemInicio2023 ≤ margemFim2023SemEmprestimo)

/-- Source: Lei 24-D/2022 [decreto] art. 64 n.º 5 (vigor 1900-01-01). Settlements also qualify if the legal situation
arose before 31 December 2022 and is in the 2022 accounts. -/
def acordoAbrangido64 (constituicao : Date) (naConta2022 : Bool) : Bool :=
  decide (constituicao < ⟨2022, 12, 31⟩) && naConta2022

/-- Source: Lei 24-D/2022 [decreto] art. 64 n.º 6 (vigor 1900-01-01). Maturity: the ordinary maximum (a parameter), or up
to 35 years in exceptional, reasoned cases. -/
def prazoLicito64 (anos maxOrdinario : Nat) (excecionalFundamentado : Bool) : Bool :=
  decide (anos ≤ maxOrdinario) || (excecionalFundamentado && decide (anos ≤ 35))

/-! ## Art. 66 -/

/-- Source: Lei 24-D/2022 [decreto] art. 66 n.º 1 (vigor 1900-01-01). FFD ceilings per domain: health, education,
culture, social action; total 1 204 852 860 €. -/
def tetoFFD66 : Nat → Cents
  | 0 => 127869661 * euro
  | 1 => 1019646426 * euro
  | 2 => 1222895 * euro
  | 3 => 56113878 * euro
  | _ => 0

/-- Source: Lei 24-D/2022 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Total FFD ceiling. -/
def tetoTotalFFD66 : Cents := 1204852860 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 66 n.º 1 (vigor 1900-01-01). An allocation (per domain 0..3) is within the
article if each domain and the total stay within their ceilings. -/
def dotacaoLicita66 (d : Nat → Cents) : Bool :=
  (List.range 4).all (fun i => decide (d i ≤ tetoFFD66 i)) &&
    decide (d 0 + d 1 + d 2 + d 3 ≤ tetoTotalFFD66)

/-- The domain ceilings add up exactly to the total: the total ceiling never binds on its own. -/
theorem ffd66_soma_exata : tetoFFD66 0 + tetoFFD66 1 + tetoFFD66 2 + tetoFFD66 3 = tetoTotalFFD66 := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 66 n.º 4 (vigor 1900-01-01). Regulatory decree within 30 days of entry into force. -/
def prazoRegulamentacao66 : Date := Date.addDays entradaEmVigor 30

/-! ## Art. 72 -/

/-- Source: Lei 24-D/2022 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Polis companies extinct by the end of the third
quarter of 2023. -/
def prazoExtincao72 : Date := fimDoMes 2023 9

/-- Operations of art. 72 n.º 5. -/
inductive Operacao72 where
  | requalificacaoUrbana | conservacaoNatureza | portosLotas | recursosMarinhos | portuaria
  deriving DecidableEq, Repr

/-- Successors of art. 72 n.os 4 and 5. -/
inductive Sucessor72 where
  | municipio | icnf | docapesca | dgrm | administracaoPortuaria | apa
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 72 n.º 4 b), n.º 5 (vigor 1900-01-01). Successor of an approved operation in the
transfer plan; anything else goes to APA. -/
def sucessor72 : Option Operacao72 → Sucessor72
  | some .requalificacaoUrbana => .municipio
  | some .conservacaoNatureza => .icnf
  | some .portosLotas => .docapesca
  | some .recursosMarinhos => .dgrm
  | some .portuaria => .administracaoPortuaria
  | none => .apa

/-- Source: Lei 24-D/2022 [decreto] art. 72 n.º 9 (vigor 1900-01-01). Allocation of the share-capital balance: with the
finance minister's authorisation, up to 6 000 000 €. -/
def alocacaoLicita72 (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (montante ≤ 6000000 * euro)

/-! ## Art. 74 -/

/-- Source: Lei 24-D/2022 [decreto] art. 74 n.º 1, n.º 2 (vigor 1900-01-01). In the 2024 forecast
documents, budgeted revenue from property sales may not exceed the annual average of the 36
preceding months (given as their total), unless a signed sale contract is demonstrated. -/
def receitaOrcamentadaLicita74 (anoOrcamento : Nat) (orcamentado total36Meses : Cents) (contratoCelebrado : Bool) : Bool :=
  anoOrcamento != 2024 || contratoCelebrado || decide (3 * orcamentado ≤ total36Meses)

/-- With sales of 100 000 € in each of the 36 months, up to 1 200 000 € may be budgeted. -/
example : [1200000 * euro, 1200000 * euro + 1].map
    (receitaOrcamentadaLicita74 2024 · (36 * (100000 * euro)) false) = [true, false] := by
  decide

/-- Source: Lei 24-D/2022 [decreto] art. 74 n.º 3 (vigor 1900-01-01). If the contract fails in the year, budgeted revenue
(and the related expense) is reduced by the unrealised amount. -/
def receitaRevista74 (orcamentado naoRealizado : Cents) : Cents := orcamentado - max 0 naoRealizado

/-- Source: Lei 82/2023 [decreto] art. 70 n.º 1, n.º 2 (vigor 1900-01-01). OE 2024: same cap for the 2025 budgets. -/
def receitaOrcamentadaLicita2024 (anoOrcamento : Nat) (orcamentado total36Meses : Cents) (contratoCelebrado : Bool) : Bool :=
  anoOrcamento != 2025 || contratoCelebrado || decide (3 * orcamentado ≤ total36Meses)

/-- The OE 2024 rule is the OE 2023 rule shifted by one budget year. -/
theorem receita74_ano_seguinte (o t : Int) (c : Bool) :
    receitaOrcamentadaLicita74 2024 o t c = receitaOrcamentadaLicita2024 2025 o t c := rfl

/-! ## Art. 75 -/

/-- Source: Lei 24-D/2022 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Municipal debt relevant for Lei 73/2013 art. 52
n.º 1: rental-programme and DL 37/2018 housing loans and PRR affordable-housing loans are left out. -/
def dividaRelevante75 (dividaTotal emprestimosHabitacao emprestimosPRR : Cents) : Cents :=
  dividaTotal - emprestimosHabitacao - emprestimosPRR

/-- Source: Lei 24-D/2022 [decreto] art. 75 n.º 3 (vigor 1900-01-01). IHRU/PRR loan contracts are exempt from prior audit
and sent to the Tribunal de Contas within 30 days from the start of execution. -/
def prazoRemessaTC75 (inicioExecucao : Date) : Date := passaFim (inicioExecucao.addDays 30)

/-- Execution from 3 March 2023: the 30th day, 2 April, is a Sunday. -/
example : prazoRemessaTC75 ⟨2023, 3, 3⟩ = ⟨2023, 4, 3⟩ := by decide +kernel

/-! ## Art. 78 -/

/-- Source: Lei 24-D/2022 [decreto] art. 78 (vigor 1900-01-01). Deductions under Lei 73/2013 art. 39 fall on the
transfers other than the FSM, up to 20 % of their global amount including the IRS and IVA participations. -/
def deducaoLicita78 (deducao transferenciasSemFSMeIVA iva : Cents) : Bool :=
  decide (100 * deducao ≤ 20 * (transferenciasSemFSMeIVA + iva))

/-- Source: Lei 73/2013 [corpo] art. 39 (vigor 1900-01-01). The base rule: up to 20 % of the transfers including the
variable IRS, excluding the FSM (no mention of IVA). -/
def deducaoLicita39 (deducao transferenciasSemFSMeIVA : Cents) : Bool :=
  decide (100 * deducao ≤ 20 * transferenciasSemFSMeIVA)

/-- Source: Lei 82/2023 [decreto] art. 74 (vigor 1900-01-01). OE 2024: same 20 % cap with IVA in the base. -/
def deducaoLicita2024 (deducao transferenciasSemFSMeIVA iva : Cents) : Bool :=
  decide (100 * deducao ≤ 20 * (transferenciasSemFSMeIVA + iva))

/-- Art. 78 widens the art. 39 base by the IVA participation, so it admits everything art. 39 admits; OE 2024 is identical. -/
theorem base78_inclui_iva (d t v : Int) (hv : 0 ≤ v) (h : deducaoLicita39 d t = true) :
    deducaoLicita78 d t v = true ∧ deducaoLicita78 d t v = deducaoLicita2024 d t v := by
  refine ⟨?_, rfl⟩
  simp only [deducaoLicita39, deducaoLicita78, Cents, decide_eq_true_eq] at *
  omega

/-! ## Art. 79 -/

/-- Source: Lei 24-D/2022 [decreto] art. 79 n.º 1 (vigor 1900-01-01). Payment period of a regularisation agreement: at
most 25 years. -/
def periodoLicito79 (anos : Nat) : Bool := decide (anos ≤ 25)

/-- Source: Lei 24-D/2022 [decreto] art. 79 n.º 6, n.º 7 (vigor 1900-01-01). Early amortisation on an instalment date,
of at least one instalment, never beyond the outstanding amount (whole repayment always admitted). -/
def amortizacaoLicita79 (emDataPrestacao : Bool) (amortizacao prestacao emDivida : Cents) : Bool :=
  emDataPrestacao && decide (amortizacao ≤ emDivida) &&
    (decide (prestacao ≤ amortizacao) || decide (amortizacao = emDivida))

/-- Source: Lei 24-D/2022 [decreto] art. 79 n.º 13 (vigor 1900-01-01). Last day to sign with the interest benefit: 180
days after entry into force. -/
def prazo79_13 : Date := Date.addDays entradaEmVigor 180

/-- Source: Lei 24-D/2022 [decreto] art. 79 n.º 13 (vigor 1900-01-01). Interest due at 31 December 2022 after the 30 %
reduction for agreements signed in time, in hundredths of a cent (exact). -/
def jurosAposReducao79 (celebracao : Date) (jurosVencidos2022 : Cents) : Int :=
  if celebracao ≤ prazo79_13 then 70 * jurosVencidos2022 else 100 * jurosVencidos2022

/-- The 30 % benefit ends on 30 June 2023: signing on 1 July costs the full interest. -/
theorem prazo79_degrau : prazo79_13 = ⟨2023, 6, 30⟩ ∧
    jurosAposReducao79 ⟨2023, 6, 30⟩ 1000 = 70000 ∧ jurosAposReducao79 ⟨2023, 7, 1⟩ 1000 = 100000 := by
  decide +kernel

/-! ## Art. 80 -/

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). A municipality within the limit may increase its debt
each year by 20 % of the available margin at the start of the year (milli-percent). -/
def margemBase52 : Rate := 20000

/-- Source: Lei 24-D/2022 [decreto] art. 80 (vigor 1900-01-01). Share of the available margin usable in 2023: 100 % for
the national financing of co-financed projects (non-eligible investment), else the base 20 %. -/
def margem80 (cofinanciadoNaoElegivel : Bool) : Rate := if cofinanciadoNaoElegivel then 100000 else margemBase52

/-- Source: Lei 82/2023 [decreto] art. 76 n.º 1, n.º 2 (vigor 1900-01-01). OE 2024: 40 % in general, 100 % for co-financed. -/
def margem2024 (cofinanciadoNaoElegivel : Bool) : Rate := if cofinanciadoNaoElegivel then 100000 else 40000

/-- Source: Lei 24-D/2022 [decreto] art. 80 (vigor 1900-01-01). Admissible debt increase in 2023 (exact comparison). -/
def aumentoLicito80 (cofinanciado : Bool) (aumento margemDisponivel : Cents) : Bool :=
  decide (100000 * aumento ≤ margem80 cofinanciado * margemDisponivel)

/-- Co-financed projects: same 100 % both years; otherwise OE 2024 doubles the 2023 margin. -/
theorem margem_2023_vs_2024 :
    margem80 true = margem2024 true ∧ 2 * margem80 false = margem2024 false := by decide

/-! ## Art. 84 -/

/-- Source: Lei 24-D/2022 [decreto] art. 84 n.º 1 (vigor 1900-01-01). Resource-condition threshold for the subsequent
social unemployment benefit: the DL 220/2006 art. 24 n.º 2 referencial plus 25 % for beneficiaries aged 52+ at the
initial unemployment who meet the long-term-unemployment early-pension conditions (DL 220/2006 art. 57). -/
def limiar84 (referencial : Cents) (idadeDesempregoInicial : Nat) (condicoesAntecipacao : Bool) : Int :=
  if 52 ≤ idadeDesempregoInicial && condicoesAntecipacao then referencial * 125 else referencial * 100

/-- Source: Lei 24-D/2022 [decreto] art. 84 n.º 1 (vigor 1900-01-01). Resource condition met (income per person,
×100 for exact comparison). -/
def condicaoRecursos84 (rendimentoPorPessoa referencial : Cents) (idade : Nat) (antecipacao : Bool) : Bool :=
  decide (100 * rendimentoPorPessoa ≤ limiar84 referencial idade antecipacao)

/-- Source: DL 220/2006 [corpo] art. 24 n.º 2 (vigor 2026-08-14). Referencial: 80 % of the IAS (in percent). -/
def referencialPctIAS : Int := 80

/-- With the 80 % IAS referencial, the raised threshold (×100) equals the IAS exactly. -/
theorem referencial84_80IAS (ias r : Int) (h : 100 * r = referencialPctIAS * ias) (k : Nat) (hk : 52 ≤ k) :
    limiar84 r k true = 100 * ias := by
  simp [limiar84, referencialPctIAS] at *
  rw [if_pos hk]; omega

/-- Age 51 at the initial unemployment gets no increase. -/
theorem limiar84_51 (r : Int) (a : Bool) : limiar84 r 51 a = r * 100 := by simp [limiar84]

/-! ## Art. 86 -/

/-- Source: Lei 24-D/2022 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Increase of the child benefit for single-parent
households, milli-percent: 50 % in bracket 1, 42,5 % in brackets 2 to 4, none otherwise. -/
def majoracao86 (monoparental : Bool) (escalao : Nat) : Rate :=
  if !monoparental then 0
  else if escalao = 1 then 50000
  else if 2 ≤ escalao && escalao ≤ 4 then 42500
  else 0

/-- Source: Lei 24-D/2022 [decreto] art. 86 n.º 1, n.º 2 (vigor 1900-01-01). Monthly benefit (×100 000) for a month of
reference: increased from January 2023 (paid from April 2023 with arrears). -/
def abono86 (montanteBase : Cents) (monoparental : Bool) (escalao : Nat) (mesReferencia : Date) : Int :=
  if ⟨2023, 1, 1⟩ ≤ mesReferencia then montanteBase * (100000 + majoracao86 monoparental escalao)
  else montanteBase * 100000

/-- Source: Lei 24-D/2022 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Arrears paid when the increase starts producing
effects (April 2023): the increase for January to March 2023. -/
def retroativos86 (montanteBase : Cents) (monoparental : Bool) (escalao : Nat) : Int :=
  3 * montanteBase * majoracao86 monoparental escalao

/-- The increase is not monotone in income: bracket 5 falls from +42,5 % to 0. -/
theorem majoracao86_degrau :
    majoracao86 true 1 = 50000 ∧ majoracao86 true 4 = 42500 ∧ majoracao86 true 5 = 0 := by decide

/-! ## Art. 90 -/

/-- Facts of a social-security credit for art. 90. -/
structure Credito90 where
  semJustificacao : Bool
  insuficientementeDocumentado : Bool
  semBensPenhoraveis : Bool
  porContribuicoesPrestacoesRendas : Bool
  antiguidadeAnos : Nat
  montante : Cents

/-- Source: Lei 24-D/2022 [decreto] art. 90 (vigor 1900-01-01). Credits may be annulled when unjustified, insufficiently
documented, unrecoverable for lack of seizable assets, or, for contributions, benefits or rents, 20+ years old or below
50 € and 10+ years old. -/
def anulavel90 (c : Credito90) : Bool :=
  c.semJustificacao || c.insuficientementeDocumentado || c.semBensPenhoraveis ||
    (c.porContribuicoesPrestacoesRendas &&
      (decide (20 ≤ c.antiguidadeAnos) || (decide (c.montante < 50 * euro) && decide (10 ≤ c.antiguidadeAnos))))

/-- A 49,99 € contribution debt of 9 years is not annullable on age/amount grounds; at 10 years it is. -/
theorem anulavel90_limiar :
    anulavel90 ⟨false, false, false, true, 9, 4999⟩ = false ∧
    anulavel90 ⟨false, false, false, true, 10, 4999⟩ = true ∧
    anulavel90 ⟨false, false, false, true, 19, 5000⟩ = false := by decide

/-! ## Art. 92 -/

/-- Source: Lei 24-D/2022 [decreto] art. 92 n.º 2 (vigor 1900-01-01). FEFSS participation in the FNRE: global
investment of at most 50 000 000 €. -/
def investimentoFNRELicito92 (investimento : Cents) : Bool := decide (investimento ≤ 50000000 * euro)

/-! ## Art. 95 -/

/-- Source: Lei 24-D/2022 [decreto] art. 95 n.º 2 (vigor 1900-01-01). Social security and CGA send to AT the benefits of
year `ano - 1` by the end of February of year `ano`. -/
def prazoEnvioPrestacoes95 (ano : Nat) : Date := passaFim (fimDoMes ano 2)

/-- Source: Lei 24-D/2022 [decreto] art. 95 n.º 3 (vigor 1900-01-01). AT sends the IRS income data 60 days after the
filing deadline. -/
def prazoEnvioIRS95 (prazoEntregaIRS : Date) : Date := passaFim (Date.addDays prazoEntregaIRS 60)

/-- Source: Lei 24-D/2022 [decreto] art. 95 n.º 3 (vigor 1900-01-01). After an alteration: by the end of the second month
following the alteration. -/
def prazoAlteracao95 (alteracao : Date) : Date := passaFim (fimDoMesSeguinte alteracao 2)

/-- The February deadline moves with leap years; an alteration in November is due by the end of January. -/
theorem prazos95 :
    prazoEnvioPrestacoes95 2024 = ⟨2024, 2, 29⟩ ∧ prazoEnvioPrestacoes95 2023 = ⟨2023, 2, 28⟩ ∧
    prazoAlteracao95 ⟨2023, 11, 15⟩ = ⟨2024, 1, 31⟩ := by
  decide +kernel

/-- 30 April 2023 is a Sunday, and 1 May a holiday. -/
example : prazoAlteracao95 ⟨2023, 2, 15⟩ = ⟨2023, 5, 2⟩ := by decide +kernel

/-- Entry-into-force deadlines of arts. 42, 55, 66 and the 72 extinction date. -/
theorem prazos_entrada_vigor :
    prazoPortaria42 = ⟨2023, 1, 11⟩ ∧ prazoDGAL55 = ⟨2023, 1, 16⟩ ∧ prazoRegulamentacao66 = ⟨2023, 1, 31⟩ ∧
    prazoExtincao72 = ⟨2023, 9, 30⟩ := by decide +kernel

end Law.Acts.Lei_24_D_2022.P032
