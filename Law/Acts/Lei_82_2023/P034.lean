import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 82/2023 (Orçamento do Estado para 2024), batch 034: arts. 117 to 215

## Articles formalized
art. 117 (extra 1 000 000 000 € of net direct borrowing for the n.º 3 operations, on top of the art. 111 n.º 1
ceiling), 119 (reference budget of 33 246 476,23 € for the AHB; groupings of AHB funded at 125 % of the formula),
120 (deposits at CGD on 2004-01-01 transferred at once; 30-day deadline after notification; deposits of eliminated
processes lost to the IGFEJ), 121 (court costs frozen at the 2023 value until the new Regulamento), 123 (Lojas de
cidadão: 6 000 000 € annual ceiling; no ESTAMO parecer without a space component), 131 (40 € per month of
complemento de alojamento, at most 400 € a year), 137 (20 000 000 € annual line, at most one third of the charges of
each contract), 147 (health contratos-programa: triennium, efficacy on signature, the 25 % advance in duodécimos,
prior review otherwise), 167 (transitory acquisition of local holdings: prior studies, debt-limit waiver, six-month
dissolution deadline), 176 (AML: 43 131 581 € split over 18 municipalities, sequential deduction waterfall, monthly
duodécimos by the 15th), 177 (asbestos removal: 100/80/70 % grant ceilings, 30-day decision, reimbursable rest),
178 (32 000 000 € ceiling to the Fundo Ambiental), 180 (ISP consignations: 10 000 000 € ceiling, 30 000 000 € a year,
3 % retention by the AT), 193 (0,06 €/l subsidy up to 2000 l a year, plus 0,04 €/l for small family farmers), 196
(reinforced beekeeping support: eligibility), 205 (366 000 000 € = 66 000 000 € + 300 000 000 € by voltage class), 206
(certification and parecer by 30 June of the next year), 211 (large fires: 4500 ha or 10 % of the concelho; 30-day
remission).

Triaged (`results/triage/Lei_82_2023_034.jsonl`): arts. 128, 143, 163, 164, 171, 215 (superseded: the text limits each
to 2024 or the school year 2023-2024).

## Modelling choices and readings
* Money is `Cents`; percentages are cross-multiplied, never rounded (the statute never says how).
* Approvals, studies, "condições dos mercados", the formula of Lei 94/2015 art. 4 n.º 2 and the IEC rate reductions
  of art. 193 n.º 3 are inputs: their content is outside this batch.
* Art. 117 n.º 4: the 1 000 000 000 € is read as a separate ceiling reserved for the n.º 3 operations; the general
  ceiling of art. 111 n.º 1 (12 000 000 000 €, read from the DB) is defined locally. Art. 111 n.º 4 (anticipated
  financing) is an input added to the general ceiling.
* Art. 177 n.º 3: the 30 days to notify the decision run in an administrative procedure: working
  days (Código do Procedimento Administrativo, art. 87, `cpaEnd`). The other reading: consecutive
  days.
* Arts. 120 n.º 2, 167 n.º 6 (six months), 176 n.º 7 (the 15th), 206 (30 June) and 211 n.º 5: an end
  on a Sunday or a holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`).
  The other readings: working days for art. 120 n.º 2 (Código do Procedimento Administrativo,
  art. 87); for art. 211 n.º 5 the judicial holidays also count as holidays, because the file goes
  to a court.
* Art. 131 n.º 1: the annual amount is `min(40 € × months, 400 €)`; the cap binds from the 11th month on.
* Art. 147 n.º 5: the advance is capped by both 25 % ceilings; "num valor mensal correspondente aos duodécimos" is
  read as 1/12 of the annual base per month over three months, which is exactly 25 % (`tres_duodecimos_sao_25`).
* Art. 167 n.º 6: "seis meses a contar da concretização formal" ends on the same day number six months later,
  clamped to the month's last day (Código Civil, art. 279 c); the act states no counting rule).
* Art. 176 n.º 3: the deduction takes from FEF, IRS, IVA, derrama, IMI in that order until the municipality's share
  is covered (`deducao176`); any shortfall is reported as left uncovered.
* Art. 193: "consumo anual até 2000 l" is an eligibility threshold; above it no subsidy (`subsidio193_cliff`).
* Art. 211 n.º 2: areas in hectares; "10 % da área do concelho" is `10 × ardida ≥ concelho`.

## Notes (not findings)
* Art. 176 n.º 5: the 18 municipal amounts add up exactly to the 43 131 581 € of n.º 2 (`tabela176_soma`). The
  monthly duodécimo of n.º 7 is not a whole number of cents (`duodecimo176_nao_inteiro`); rounding is not stated.
* Art. 180 n.º 3: the 3 % retention leaves 29 100 000 € net to the Fundo Ambiental (`fundo180_liquido`).
* Art. 205: the two parts add up to the total (`sen205_soma`).
* Art. 147 n.º 1 says "envolvendo encargos para um triénio", n.º 2 and n.º 6 "até um triénio"; read as the same
  ceiling of three years.
* Art. 211 n.º 5 sends to the Tribunal de Contas the contracts "celebrados ao abrigo dos n.os 1 e 2"; n.º 2 is only a
  definition and the exempt contracts of n.os 3 and 4 are not named, though they too stay under "fiscalização
  sucessiva e concomitante". Likely a cross-reference slip; read literally it removes no rule, so it is modelled as
  written (contracts under the n.º 1 urgency regime).
* Art. 211 n.º 2: in a concelho of at least 45 000 ha the 10 % criterion implies the 4500 ha one
  (`fogo211_concelho_grande`), so only the absolute criterion matters there.

## Findings
None.

## Left out
Art. 117 n.os 1 to 3 (authorizations without a decidable condition); art. 119 n.os 1, 3; art. 123 n.º 2; art. 131
n.º 2 (2024 only); art. 167 n.º 3 (contents of the studies, kept as one input each); art. 176 n.os 1, 4, 6; art. 177
n.os 1, 2, 7 to 9; art. 178 n.º 1; art. 193 n.os 3, 4 (amounts set by reference to the IEC and a portaria); art. 196
n.º 2; art. 206 n.º 2 (rules other than the deadline); art. 211 n.os 1, 3, 4 (classification of cases, kept as
inputs).
-/

namespace Law.Acts.Lei_82_2023.P034

open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-! ## Art. 117 -/

/-- Source: Lei 82/2023 [decreto] art. 111 n.º 1 (vigor 1900-01-01). General ceiling on the increase of net direct
global borrowing: 12 000 000 000 €. -/
def limite111 : Cents := 12000000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 117 n.º 4 (vigor 1900-01-01). Extra ceiling for the borrowing needed by the
n.º 3 operations (IGCP issues, FRDP subscriptions): 1 000 000 000 €, on top of art. 111 n.º 1. -/
def limite117 : Cents := 1000000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 117 n.º 4 (vigor 1900-01-01). Borrowing is within the authorization when the
n.º 3 operations stay within their 1 000 000 000 € and the rest within the art. 111 ceiling (plus the anticipated
financing `antecipacao` admitted by art. 111 n.º 4). -/
def endividamentoAutorizado (geral operacoesN3 antecipacao : Cents) : Bool :=
  decide (operacoesN3 ≤ limite117) && decide (geral ≤ limite111 + antecipacao)

/-- With no anticipated financing, the authorized total is at most 13 000 000 000 €. -/
theorem endividamento_total_max (g n : Cents) (h : endividamentoAutorizado g n 0 = true) :
    g + n ≤ 13000000000 * euro := by
  unfold endividamentoAutorizado limite111 limite117 euro at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-! ## Art. 119 -/

/-- Source: Lei 82/2023 [decreto] art. 119 n.º 2 (vigor 1900-01-01). Reference budget of Lei 94/2015 art. 4 n.º 2
for 2024: 33 246 476,23 €. -/
def orcamentoReferencia119 : Cents := 3324647623

/-- Source: Lei 82/2023 [decreto] art. 119 n.º 4 (vigor 1900-01-01). Funding of groupings of AHB: 125 % of the result
of the Lei 94/2015 formula (`formula`, an input), kept exact in quarter-cents ×4: returns 4 × funding. -/
def financiamentoAgrupamentoX4 (formula : Cents) : Int := 5 * formula

/-! ## Art. 120 -/

/-- Source: Lei 82/2023 [decreto] art. 120 n.º 1 (vigor 1900-01-01). A mandatory deposit is transferred to the IGFEJ
at once, without any formality, when it existed at CGD on 2004-01-01 and was not yet transferred. -/
def transferenciaImediata (existiaEm2004_01_01 jaTransferido : Bool) : Bool :=
  existiaEm2004_01_01 && !jaTransferido

/-- Source: Lei 82/2023 [decreto] art. 120 n.º 2 (vigor 1900-01-01). CGD must transfer later-found deposits within 30
days of the notification by the IGFEJ or the courts. -/
def prazoTransferencia120 (notificacao : Date) : Date := passaFim (notificacao.addDays 30)

/-- Notified on 1 March 2024: the 30th day is Easter Sunday, 31 March. -/
example : prazoTransferencia120 ⟨2024, 3, 1⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 120 n.º 3 (vigor 1900-01-01). Amounts deposited at the order of judicial
processes eliminated after the legal administrative-retention periods are lost to the IGFEJ. -/
def perdidoFavorIGFEJ (processoEliminado prazosConservacaoDecorridos : Bool) : Bool :=
  processoEliminado && prazosConservacaoDecorridos

/-! ## Art. 121 -/

/-- Source: Lei 82/2023 [decreto] art. 121 (vigor 1900-01-01). The court-cost value in force on date `d`: the 2023
value while the new Regulamento das Custas Judiciais (`entradaNovoRegulamento`) is not in force; afterwards this
article no longer applies (`none`). -/
def valorCustas121 (valor2023 : Cents) (entradaNovoRegulamento : Option Date) (d : Date) : Option Cents :=
  match entradaNovoRegulamento with
  | none => some valor2023
  | some e => if d < e then some valor2023 else none

/-! ## Art. 123 -/

/-- Source: Lei 82/2023 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Annual ceiling of the reimbursements to
municipalities managing Lojas de cidadão: 6 000 000 €. -/
def tetoLojas123 : Cents := 6000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Reimbursement actually transferred: the
expenses claimed, within the annual ceiling. -/
def reembolsoLojas (despesas : Cents) : Cents := max 0 (min despesas tetoLojas123)

/-- Source: Lei 82/2023 [decreto] art. 123 n.º 3 (vigor 1900-01-01). A protocol is outside the ESTAMO parecer when the
expenses to reimburse include no price component for the use of space. -/
def dispensaParecerEstamo (incluiComponenteEspaco : Bool) : Bool := !incluiComponenteEspaco

/-! ## Art. 131 -/

/-- Source: Lei 82/2023 [decreto] art. 131 n.º 1 (vigor 1900-01-01). Travel support for displaced grant holders with
complemento de alojamento: 40 € per month of that complement, at most 400 € a year. -/
def apoioDeslocacao (temComplementoAlojamento : Bool) (meses : Nat) : Cents :=
  if temComplementoAlojamento then min (40 * euro * meses) (400 * euro) else 0

/-- The 400 € cap binds from the 11th month: a full year of 12 months gives 400 €, not 480 €. -/
theorem apoio_teto_a_partir_11 (m : Nat) (h : 10 ≤ m) : apoioDeslocacao true m = 400 * euro := by
  unfold apoioDeslocacao euro
  simp only [if_true]
  unfold Cents at *
  omega

/-! ## Art. 137 -/

/-- Source: Lei 82/2023 [decreto] art. 137 n.º 1 (vigor 1900-01-01). Annual global appropriation of the line for
permanent hiring of PhD researchers: 20 000 000 €. -/
def dotacao137 : Cents := 20000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 137 n.º 1 n.º 2 (vigor 1900-01-01). Funding granted to a contract is admissible
when it covers at most one third of its charges and the year's total stays within the appropriation. -/
def financiamento137Valido (financiamento encargos totalAnual : Cents) : Bool :=
  decide (0 ≤ financiamento) && decide (3 * financiamento ≤ encargos) && decide (totalAnual ≤ dotacao137)

/-! ## Art. 147 -/

/-- Kinds of health contratos-programa in art. 147. -/
inductive ContratoSaude
  | snsContinente      -- n.º 1
  | regional           -- n.º 2
  | acssSpms           -- n.º 4
  | redesCuidados      -- n.º 6
  | outro              -- n.º 7
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 147 n.º 1 n.º 2 n.º 4 n.º 6 (vigor 1900-01-01). Maximum duration of charges in
years: a triennium for every contract of n.os 1, 2, 4 and 6; no ceiling set here for others. -/
def duracaoMaxima147 : ContratoSaude → Option Nat
  | .outro => none
  | _ => some 3

/-- Source: Lei 82/2023 [decreto] art. 147 n.º 3 n.º 4 n.º 6 (vigor 1900-01-01). Contracts of n.os 1, 2, 4 and 6
become effective on signature. -/
def eficazComAssinatura : ContratoSaude → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 82/2023 [decreto] art. 147 n.º 7 (vigor 1900-01-01). Outside n.os 1 to 6, contracts of SNS health
units are subject to prior review by the Tribunal de Contas. -/
def fiscalizacaoPrevia147 (k : ContratoSaude) (unidadeSNS : Bool) : Bool :=
  unidadeSNS && k == .outro

/-- Source: Lei 82/2023 [decreto] art. 147 n.º 5 (vigor 1900-01-01). The advance to SPMS before approval is admissible
when it is at most 25 % of the last approved year and at most 25 % of the budgeted amount. -/
def adiantamento147Valido (adiant ultimoAnoAprovado orcamentado : Cents) : Bool :=
  decide (0 ≤ adiant) && decide (4 * adiant ≤ ultimoAnoAprovado) && decide (4 * adiant ≤ orcamentado)

/-- Source: Lei 82/2023 [decreto] art. 147 n.º 5 (vigor 1900-01-01). Months over which the advance is spread (the
first three months of the year), each a duodécimo. -/
def mesesAdiantamento147 : Nat := 3

/-- Three monthly duodécimos of a base are exactly 25 % of it, so the duodécimo rule never exceeds the 25 % ceiling
taken on the same base (exact, ×12). -/
theorem tres_duodecimos_sao_25 (base : Cents) :
    (mesesAdiantamento147 : Int) * base * 4 = 12 * base := by
  simp [mesesAdiantamento147]; omega

/-! ## Art. 167 -/

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 82/2023 [decreto] art. 167 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). A municipality may acquire all the
holdings of a company held through local companies only for subsequent internalization, and only after technical
studies proving the benefit and covering the four criteria of n.º 3. -/
def aquisicao167Permitida (finalidadeInternalizacao estudosPrevios beneficioComprovado
    critA critB critC critD : Bool) : Bool :=
  finalidadeInternalizacao && estudosPrevios && beneficioComprovado && critA && critB && critC && critD

/-- Source: Lei 82/2023 [decreto] art. 167 n.º 4 n.º 5 n.º 8 (vigor 1900-01-01). The debt limit of Lei 73/2013 art. 52
n.º 1 does not block the acquisition or the assumption of debt; if it is exceeded, the municipality becomes bound by
art. 52 n.º 3 a) of that law. Returns (blocked, bound by n.º 3 a)). -/
def limiteDivida167 (dividaApos limite : Cents) : Bool × Bool :=
  (false, decide (dividaApos > limite))

/-- Source: Lei 82/2023 [decreto] art. 167 n.º 6 (vigor 1900-01-01). Deadline for the deliberation dissolving the
company: six months from the formal acquisition. -/
def prazoDissolucao167 (aquisicao : Date) : Date := passaFim (addMonths aquisicao 6)

/-- The six months from 30 September 2024 end on Sunday, 30 March 2025. -/
example : prazoDissolucao167 ⟨2024, 9, 30⟩ = ⟨2025, 3, 31⟩ := by decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 167 n.º 7 (vigor 1900-01-01). Every acquisition under this article is subject to
prior review by the Tribunal de Contas. -/
def fiscalizacaoPrevia167 : Bool := true

example : prazoDissolucao167 ⟨2024, 8, 31⟩ = ⟨2025, 2, 28⟩ := by decide +kernel

/-! ## Art. 176 -/

/-- Municipalities of the AML in art. 176 n.º 5. -/
inductive MunicipioAML
  | alcochete | almada | amadora | barreiro | cascais | lisboa | loures | mafra | moita | montijo
  | odivelas | oeiras | palmela | seixal | sesimbra | setubal | sintra | vilaFrancaXira
  deriving DecidableEq, Repr

open MunicipioAML in
/-- All 18 municipalities. -/
def municipiosAML : List MunicipioAML :=
  [alcochete, almada, amadora, barreiro, cascais, lisboa, loures, mafra, moita, montijo, odivelas, oeiras,
   palmela, seixal, sesimbra, setubal, sintra, vilaFrancaXira]

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 2 (vigor 1900-01-01). Global transfer to the AML: 43 131 581 €. -/
def montanteAML : Cents := 43131581 * euro

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 5 (vigor 1900-01-01). Share of each municipality, in euros. -/
def reparticao176 : MunicipioAML → Int
  | .alcochete => 510613
  | .almada => 2991356
  | .amadora => 2234987
  | .barreiro => 494660
  | .cascais => 1542960
  | .lisboa => 4868957
  | .loures => 3917040
  | .mafra => 2051957
  | .moita => 939229
  | .montijo => 1344700
  | .odivelas => 1948342
  | .oeiras => 2868770
  | .palmela => 1656577
  | .seixal => 2702328
  | .sesimbra => 1244303
  | .setubal => 2728761
  | .sintra => 6241263
  | .vilaFrancaXira => 2844778

/-- The table of n.º 5 adds up exactly to the amount of n.º 2. -/
theorem tabela176_soma : (municipiosAML.map reparticao176).foldl (· + ·) 0 * euro = montanteAML := by decide

/-- The monthly duodécimo of n.º 7 is not a whole number of cents. -/
theorem duodecimo176_nao_inteiro : montanteAML % 12 ≠ 0 := by decide

/-- Revenue sources of a municipality, in the order of art. 176 n.º 3. -/
structure FontesMunicipio where
  fef : Cents
  irs : Cents
  iva : Cents
  derrama : Cents
  imi : Cents

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 3 (vigor 1900-01-01). Sequential deduction: FEF, IRS, IVA, derrama, IMI,
each up to what is still needed. Returns the five deductions and the uncovered remainder. -/
def deducao176 (devido : Cents) (f : FontesMunicipio) : List Cents × Cents :=
  let step (rest : Cents) (fonte : Cents) : Cents × Cents :=
    let d := max 0 (min rest fonte)
    (d, rest - d)
  let (d1, r1) := step devido f.fef
  let (d2, r2) := step r1 f.irs
  let (d3, r3) := step r2 f.iva
  let (d4, r4) := step r3 f.derrama
  let (d5, r5) := step r4 f.imi
  ([d1, d2, d3, d4, d5], r5)

/-- Source: Lei 82/2023 [decreto] art. 176 n.º 7 (vigor 1900-01-01). Monthly duodécimo transferred by day 15: the
annual amount × 1/12, kept exact as (amount, 12); the payment date of month `m` of `ano`. -/
def dataPagamento176 (ano m : Nat) : Date := passaFim ⟨ano, m, 15⟩

/-- 15 September 2024 is a Sunday. -/
example : dataPagamento176 2024 9 = ⟨2024, 9, 16⟩ := by decide +kernel

/-- When the FEF alone covers the share, nothing is taken from the other sources. -/
theorem deducao176_fef_basta (devido : Cents) (f : FontesMunicipio) (h0 : 0 ≤ devido) (h : devido ≤ f.fef) :
    deducao176 devido f = ([devido, 0, 0, 0, 0], 0) := by
  have h1 : min devido f.fef = devido := Int.min_eq_left h
  have e : max (0:Int) devido = devido := Int.max_eq_right h0
  have hz : ∀ x : Int, max 0 (min 0 x) = 0 := by intro x; omega
  simp only [deducao176, h1, e, Int.sub_self, hz]

/-! ## Art. 177 -/

/-- Priority classes of asbestos removal. -/
inductive Prioridade | p1 | p2 | p3
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 177 n.º 5 (vigor 1900-01-01). Maximum grant share (fundo perdido), in
milli-percent: 100 % priority 1, 80 % priority 2, 70 % priority 3. -/
def tetoFundoPerdido : Prioridade → Rate
  | .p1 => 100000
  | .p2 => 80000
  | .p3 => 70000

/-- Source: Lei 82/2023 [decreto] art. 177 n.º 5 n.º 6 (vigor 1900-01-01). A split of a financial contribution into
grant and reimbursable part is admissible when the grant is within the ceiling and the rest is reimbursable. -/
def comparticipacaoValida (p : Prioridade) (total fundoPerdido reembolsavel : Cents) : Bool :=
  decide (0 ≤ fundoPerdido) && decide (fundoPerdido * 100000 ≤ total * tetoFundoPerdido p) &&
  decide (fundoPerdido + reembolsavel = total)

/-- Source: Lei 82/2023 [decreto] art. 177 n.º 3 (vigor 1900-01-01). The directive committee notifies the decision and
amount within 30 days of the application. -/
def prazoDecisao177 (candidatura : Date) : Date :=
  Date.ofDays (cpaEnd calendario false candidatura.toDays 30)

/-- Application of 1 March 2024: the 30th working day is 15 April. -/
example : prazoDecisao177 ⟨2024, 3, 1⟩ = ⟨2024, 4, 15⟩ := by decide +kernel

/-- Priority 1 interventions can be fully grant-funded; priority 2 and 3 always leave a reimbursable part. -/
theorem p1_integral (t : Cents) (h : 0 ≤ t) : comparticipacaoValida .p1 t t 0 = true := by
  simp [comparticipacaoValida, tetoFundoPerdido]; omega

theorem p2_reembolsavel (t f r : Cents) (h : comparticipacaoValida .p2 t f r = true) :
    5 * r ≥ t := by
  unfold comparticipacaoValida tetoFundoPerdido at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-! ## Art. 178 -/

/-- Source: Lei 82/2023 [decreto] art. 178 n.º 2 (vigor 1900-01-01). Transfer to the Fundo Ambiental of the proceeds of
the heating/road diesel tax harmonization, up to 32 000 000 €. -/
def transferenciaFA178 (cobrancas : Cents) : Cents := max 0 (min cobrancas (32000000 * euro))

/-! ## Art. 180 -/

/-- Source: Lei 82/2023 [decreto] art. 180 n.º 1 (vigor 1900-01-01). ISP on coloured and marked diesel consigned to the
national counterpart of the PDR 2020, PEPAC 23.27, Mar 2020 and MAR 2030, up to 10 000 000 €. -/
def consignacaoIFAP180 (receitaGasoleoColorido : Cents) : Cents :=
  max 0 (min receitaGasoleoColorido (10000000 * euro))

/-- Source: Lei 82/2023 [decreto] art. 180 n.º 2 (vigor 1900-01-01). Annual ISP consignation to the Fundo Ambiental:
30 000 000 €. -/
def consignacaoFA180 : Cents := 30000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 180 n.º 3 (vigor 1900-01-01). AT retention of 3 % of the n.º 2 amount, as own
revenue (exact: 3 % of a whole euro amount is whole). -/
def retencaoAT180 : Cents := consignacaoFA180 * 3 / 100

/-- Net to the Fundo Ambiental after the retention: 29 100 000 €. -/
theorem fundo180_liquido : consignacaoFA180 - retencaoAT180 = 29100000 * euro := by decide

/-! ## Art. 193 -/

/-- Source: Lei 82/2023 [decreto] art. 193 n.º 1 n.º 2 (vigor 1900-01-01). Subsidy on coloured and marked diesel for
eligible small producers with annual consumption up to 2000 l: 0,06 € per litre used in the activity, plus 0,04 €
per litre for small farmers holding the family-farming status. -/
def subsidio193 (beneficiarioN1 pequenoAgricultorFamiliar : Bool) (consumoAnual litrosAtividade : Nat) : Cents :=
  if beneficiarioN1 && decide (consumoAnual ≤ 2000) then
    (if pequenoAgricultorFamiliar then 10 else 6) * (min litrosAtividade consumoAnual : Nat)
  else 0

/-- Cliff at 2000 l: a family farmer using all 2000 l gets 200 €, at 2001 l nothing. -/
theorem subsidio193_cliff :
    subsidio193 true true 2000 2000 = 200 * euro ∧ subsidio193 true true 2001 2001 = 0 := by decide

/-! ## Art. 196 -/

/-- Source: Lei 82/2023 [decreto] art. 196 n.º 1 (vigor 1900-01-01). Eligibility for the reinforced beekeeping support:
registered beekeeper, five-year maintenance commitment, colonies exclusively apis mellifera iberiensis, activity in
low-density territories, at least 10 hives. -/
def apicultorElegivel (registado : Bool) (anosCompromisso : Nat) (soIberiensis baixaDensidade : Bool)
    (colmeias : Nat) : Bool :=
  registado && decide (5 ≤ anosCompromisso) && soIberiensis && baixaDensidade && decide (10 ≤ colmeias)

/-! ## Art. 205 -/

/-- Source: Lei 82/2023 [decreto] art. 205 (vigor 1900-01-01). Extraordinary transfer to the SEN by client class: 66
000 000 € for normal low voltage ≤ 20,7 kVA, 300 000 000 € for every other class. `kvaX10` is contracted power ×10. -/
def transferenciaSEN (baixaTensaoNormal : Bool) (kvaX10 : Nat) : Cents :=
  if baixaTensaoNormal && decide (kvaX10 ≤ 207) then 66000000 * euro else 300000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 205 (vigor 1900-01-01). Total extraordinary transfer: 366 000 000 €. -/
def totalSEN : Cents := 366000000 * euro

theorem sen205_soma : transferenciaSEN true 207 + transferenciaSEN true 208 = totalSEN := by decide

/-! ## Art. 206 -/

/-- Source: Lei 82/2023 [decreto] art. 206 n.º 1 n.º 2 (vigor 1900-01-01). The Tribunal de Contas certifies (and,
until the LEO is fully in force, gives its parecer on) the accounts of year `ano` by 30 June of the next year. -/
def prazoCertificacao206 (ano : Nat) : Date := passaFim ⟨ano + 1, 6, 30⟩

/-- 30 June 2024 is a Sunday. -/
example : prazoCertificacao206 2023 = ⟨2024, 7, 1⟩ := by decide +kernel

/-! ## Art. 211 -/

/-- Source: Lei 82/2023 [decreto] art. 211 n.º 2 (vigor 1900-01-01). A rural fire is of large dimension when the burnt
area is at least 4500 ha or at least 10 % of the area of the concelho hit (areas in hectares). -/
def incendioGrandesDimensoes (ardidaHa concelhoHa : Nat) : Bool :=
  decide (4500 ≤ ardidaHa) || decide (concelhoHa ≤ 10 * ardidaHa)

/-- In a concelho of at least 45 000 ha only the 4500 ha criterion matters. -/
theorem fogo211_concelho_grande (a c : Nat) (hc : 45000 ≤ c) :
    incendioGrandesDimensoes a c = decide (4500 ≤ a) := by
  simp only [incendioGrandesDimensoes]
  by_cases h : 4500 ≤ a
  · simp [h]
  · have : ¬ c ≤ 10 * a := by omega
    simp [h, this]

/-- Source: Lei 82/2023 [decreto] art. 211 n.º 5 (vigor 1900-01-01). Contracts concluded under the urgency regime are
sent to the Tribunal de Contas within 30 days of their conclusion. -/
def prazoRemessa211 (celebracao : Date) : Date := passaFim (celebracao.addDays 30)

/-- Concluded on 1 March 2024: the 30th day is Easter Sunday, 31 March. -/
example : prazoRemessa211 ⟨2024, 3, 1⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

end Law.Acts.Lei_82_2023.P034
