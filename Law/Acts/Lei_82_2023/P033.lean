import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 82/2023 (Orçamento do Estado para 2024), batch 033: arts. 68 to 115

## Articles formalized
art. 68 (closure of the Polis companies by end 2024, Ria de Aveiro until end 2030, successors of the operations,
6 000 000 € allocation, loss of the art. 67 regime on failure), 69 (integration of Polis workers in APA), 70 (2025
municipal budgets: sale-of-property revenue capped at the 36-month average unless a contract exists), 71 (municipal
housing loans excluded from total debt; IHRU/PRR contracts sent to the Tribunal de Contas within 30 days), 74 (20 % cap on
deductions to local-authority transfers), 75 (debt-regularisation agreements: 25 years, minimum early amortisation,
30 % interest reduction within 180 days), 76 (debt margin raised to 40 %, 100 % for co-financed projects), 82 (annulment
of social-security credits), 83 (FEFSS: 50 000 000 € FNRE cap, onerosity, low-density bonus), 86 n.os 2, 3 (data-exchange
deadlines), 93 (Pego workers' contributions), 94 (CONVERTE+: contracts up to 14 November 2023), 98 (support to Ukrainian
refugees until end 2024), 103 (leasing, 13 244 000 €), 104 (advances of European funds), 105 (treasury unity: scope and
sanctions), 106 (guarantee ceilings), 108 and 109 (chapter 60 / 70 balances), 111 (net borrowing, 12 000 000 000 €), 112
(IHRU borrowing, 500 000 000 € for 2024-2030), 113 (gross borrowing, 50 years), 114 (15 % currency exposure), 115
(floating debt, 25 000 000 000 €).
Nothing triaged.

## Modelling choices and readings
* Money is `Cents`; percentages are compared exactly by cross-multiplication. Judgment and administrative facts
  (ministerial authorisation, "situações excecionais e devidamente fundamentadas", "relevante interesse público") are
  `Bool` inputs. Entry into force: 1 January 2024 (art. 320, read from the DB).
* Art. 68 n.º 10: the art. 67 regime (read from the DB: dispensation from Lei 73/2013 art. 52 n.º 3 a) for municipalities
  assuming Polis liabilities) stays applicable after a missed deadline only in an exceptional, reasoned and authorised case.
* Art. 70 n.º 1: the budgeted revenue is annual, so the average is the sum of the 36 months
  divided by three. The other reading: the average is monthly, the sum divided by 36. n.º 2 sets
  no upper bound when a contract exists, so a demonstrated contract lifts the cap entirely
  (`contrato70_sem_teto`).
* Art. 75 n.º 13: "180 dias a contar da entrada em vigor" is counted as 180 calendar days after 1 January 2024, giving
  29 June 2024 (`prazo75_13`); the reduction is 30 % of the interest due at 31 December 2022, kept exact.
* Art. 76: the base margin (Lei 73/2013 art. 52 n.º 3 b), read from the DB: 20 % of the available margin) becomes 40 %,
  and 100 % for the national share of co-financed non-eligible investment.
* Art. 82: as in earlier budgets, the age/amount branches apply to debts "por contribuições, prestações ou rendas".
* Art. 86 n.º 3: initial sending within 60 days of the IRS filing deadline (input); after an alteration, by the last day
  of the second month after the month of the alteration.
* Art. 93: n.º 2 covers contributions on compensations paid until end 2023, n.º 1 those of the current year (2024).
* Art. 104 n.º 3: compensation between a) to d) is a joint ceiling equal to their sum; e) is never compensable.
* Art. 106: n.os 2, 3, 8 are "em acréscimo" to n.º 1; n.os 4, 6, 10 are separate ceilings. n.º 9 counts towards a limit
  set under Lei 12/2022 that is not in this batch; it is an input.
* Art. 111/112/113/117: the IHRU loans count inside the 12 000 000 000 € (art. 112 n.º 2); art. 113 n.º 1 a) adds the
  art. 117 n.º 4 extra 1 000 000 000 € (read from the DB, defined locally) and the advance financing of art. 111 n.º 4.
* Year-on-year (block-1 comparison) with Lei 24-D/2022 (OE 2023), read from the DB and defined locally: leasing
  32 624 000 € → 13 244 000 € (`locacao_2024_menor`); net borrowing 16 000 000 000 € → 12 000 000 000 €
  (`endividamento_2024_menor`); floating debt unchanged (`divida_flutuante_igual`); IHRU 85 000 000 € (2023-2026) →
  500 000 000 € (2024-2030); guarantees: State and IGFSS unchanged, export 1 250 000 000 € → 2 600 000 000 €,
  counter-guarantee fund 350 000 000 € → 250 000 000 €, other public persons 1 000 000 000 € → 2 000 000 000 €, regions
  10 % of 2021 debt → 7 % of 2022 debt (`garantias_2023_2024`); debt margin: OE 2023 art. 80 raised it to 100 % for
  co-financed projects only, OE 2024 adds the general 40 % (`margem_2023_2024`); chapter-60 deadline moved from
  15 February to 17 February, 15 February 2025 being a Saturday (`saldos_108_109`).
* The sendings of art. 86 n.os 2 and 3 are duties to report: the end passes from a Sunday or holiday
  to the next working day (Código Civil, art. 279 e), `passaFim`).
* So does the end of the 30 days of art. 71 n.º 3 (sending to the Tribunal de Contas). The other
  reading: the judicial holidays also count as holidays, because the file goes to a court.

## Notes (not findings)
* Art. 112 n.º 3 cites "o n.º 4 do artigo 51.º da Lei n.º 73/2013" for the "prazo máximo de utilização do capital"; in the
  DB text of art. 51 (vigor 2024-01-01) that period (three years) is n.º 10, n.º 4 being about the debt-service condition.
  OE 2023 (Lei 24-D/2022 art. 111 n.º 3) cited n.º 10. The period is named in the text, so the rule (five years) is clear.
* Art. 104 n.º 1 ends with "consoante o que ocorra primeiro" without two alternatives to compare: a drafting remnant.
* Art. 106 n.º 7 now reports only n.º 1 guarantees (OE 2023: "n.os 1 e 4").
* Art. 74 includes the IVA participation in the 20 % base, which Lei 73/2013 art. 39 does not mention.
* Art. 70 caps the 2025 budgets in the 2024 budget law; art. 112 authorises borrowing for 2024-2030.

## Findings
None.

## Left out
Art. 68 n.os 2, 3, 4, 6 to 8, 11 (transfers by despacho/protocol, succession effects); art. 69 n.os 2, 3; art. 71 n.º 1;
art. 75 n.os 2 to 5, 8 to 12 (payment mechanisms, exclusions by reference); art. 83 n.os 1, 3; art. 86 n.os 1, 4 to 7;
art. 93 n.os 3, 4 (financing, portaria); art. 104 n.os 5 to 7; art. 105 n.os 2, 7, 8, 10, 11; art. 106 n.os 5, 7;
art. 111 n.os 2, 3 (definition of the aggregate, an input); art. 114 n.º 2 (definition of exposure, an input).
-/

namespace Law.Acts.Lei_82_2023.P033

open Law
open Law.Prazos (passaFim)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Source: Lei 82/2023 [decreto] art. 320 (vigor 1900-01-01). Entry into force on 1 January 2024. -/
def entradaEmVigor : Date := ⟨2024, 1, 1⟩

/-- Last day of month `m` of year `y`. -/
def fimDoMes (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Add `k` calendar months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := (t.m - 1) + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 68 -/

/-- Source: Lei 82/2023 [decreto] art. 68 n.º 1, n.º 11 (vigor 1900-01-01). Deadline for the closure and extinction of a
Polis company: end of 2024, except Polis Litoral Ria de Aveiro, whose existence runs until the end of 2030. -/
def prazoExtincao68 (riaDeAveiro : Bool) : Date :=
  if riaDeAveiro then ⟨2030, 12, 31⟩ else ⟨2024, 12, 31⟩

/-- Source: Lei 82/2023 [decreto] art. 68 n.º 10 (vigor 1900-01-01). The art. 67 regime stays applicable unless the
company missed the n.º 1 deadline; after a miss only in an exceptional, reasoned case authorised by the finance minister. -/
def art67Aplicavel68 (extincao : Option Date) (hoje : Date) (excecionalFundamentado autorizadoFinancas : Bool) : Bool :=
  let falhou := match extincao with
    | some d => decide (⟨2024, 12, 31⟩ < d)
    | none => decide (⟨2024, 12, 31⟩ < hoje)
  !falhou || (excecionalFundamentado && autorizadoFinancas)

/-- Types of operation of art. 68 n.º 5. -/
inductive Operacao68 where
  | requalificacaoUrbana | conservacaoNatureza | portosLotas | recursosMarinhos | portuaria
  deriving DecidableEq, Repr

/-- Successor entities of art. 68 n.os 4 and 5. -/
inductive Sucessor68 where
  | municipio | icnf | docapesca | dgrm | administracaoPortuaria | apa
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 68 n.º 4 b), n.º 5 (vigor 1900-01-01). Successor of an approved operation in the
transfer plan (`none`: not in the plan, so the rights and obligations go to APA). -/
def sucessor68 : Option Operacao68 → Sucessor68
  | some .requalificacaoUrbana => .municipio
  | some .conservacaoNatureza => .icnf
  | some .portosLotas => .docapesca
  | some .recursosMarinhos => .dgrm
  | some .portuaria => .administracaoPortuaria
  | none => .apa

/-- Source: Lei 82/2023 [decreto] art. 68 n.º 9 (vigor 1900-01-01). Allocation of the balance of the State-paid share
capital: requires the finance minister's authorisation and at most 6 000 000 €. -/
def alocacaoLicita68 (montante : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (montante ≤ 6000000 * euro)

/-- A company extinct on 1 January 2025 loses the art. 67 regime unless an exceptional authorised case. -/
theorem art67_perdido_2025 :
    art67Aplicavel68 (some ⟨2025, 1, 1⟩) ⟨2025, 1, 2⟩ true false = false ∧
    art67Aplicavel68 (some ⟨2024, 12, 31⟩) ⟨2025, 6, 1⟩ false false = true := by decide

/-! ## Art. 69 -/

/-- Source: Lei 82/2023 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Workers of a Polis company whose liquidation is
concluded by the end of 2024 are integrated in APA's 2024 staff with an open-ended public-service contract. -/
def integradoAPA69 (conclusaoLiquidacao : Date) : Bool := decide (conclusaoLiquidacao ≤ ⟨2024, 12, 31⟩)

/-- Source: Lei 82/2023 [decreto] art. 69 n.º 4 (vigor 1900-01-01). A Ria de Aveiro worker may move to APA before the
general meeting approving the statutory change, or, if staying, after the company's extinction. -/
def podeTransitarRiaAveiro69 (antesAssembleia aposExtincao : Bool) : Bool := antesAssembleia || aposExtincao

/-! ## Art. 70 -/

/-- Source: Lei 82/2023 [decreto] art. 70 n.º 1, n.º 2 (vigor 1900-01-01). In the 2025 forecast
documents, budgeted revenue from sale of property may not exceed the annual average of the
receipts of the 36 preceding months (given as their total), unless a sale contract already signed
is demonstrated. -/
def receitaOrcamentadaLicita70 (anoOrcamento : Nat) (orcamentado total36Meses : Cents) (contratoCelebrado : Bool) :
    Bool :=
  anoOrcamento != 2025 || contratoCelebrado || decide (3 * orcamentado ≤ total36Meses)

/-- With sales of 100 000 € in each of the 36 months, up to 1 200 000 € may be budgeted. -/
example : [1200000 * euro, 1200000 * euro + 1].map
    (receitaOrcamentadaLicita70 2025 · (36 * (100000 * euro)) false) = [true, false] := by
  decide

/-- Source: Lei 82/2023 [decreto] art. 70 n.º 3 (vigor 1900-01-01). If the contract is not carried out in the year, the
budgeted revenue (and the expense it funds) is reduced by the unrealised sale amount. -/
def receitaRevista70 (orcamentado naoRealizado : Cents) : Cents := orcamentado - max 0 naoRealizado

/-- With a demonstrated contract, n.º 2 sets no ceiling: any amount is admissible. -/
theorem contrato70_sem_teto (o t : Int) : receitaOrcamentadaLicita70 2025 o t true = true := by
  simp [receitaOrcamentadaLicita70]

/-! ## Art. 71 -/

/-- Source: Lei 82/2023 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Total municipal debt for Lei 73/2013 art. 52 n.º 1,
excluding loans for rental programmes and DL 37/2018 housing, and PRR-funded affordable-housing loans. -/
def dividaRelevante71 (dividaTotal emprestimosArrendamento emprestimosPRR : Cents) : Cents :=
  dividaTotal - emprestimosArrendamento - emprestimosPRR

/-- Source: Lei 82/2023 [decreto] art. 71 n.º 3 (vigor 1900-01-01). IHRU/PRR affordable-housing contracts are exempt from
prior audit and sent to the Tribunal de Contas within 30 days of the start of execution. -/
def prazoRemessaTC71 (inicioExecucao : Date) : Date := passaFim (inicioExecucao.addDays 30)

/-- Execution from 1 March 2024: the 30th day is Easter Sunday, 31 March. -/
example : prazoRemessaTC71 ⟨2024, 3, 1⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-! ## Art. 74 -/

/-- Source: Lei 82/2023 [decreto] art. 74 (vigor 1900-01-01). Deductions under Lei 73/2013 art. 39 fall on the transfers
other than the FSM, up to 20 % of their global amount including the IRS and IVA participations. -/
def deducaoLicita74 (deducao transferenciasSemFSM : Cents) : Bool :=
  decide (100 * deducao ≤ 20 * transferenciasSemFSM)

/-! ## Art. 75 -/

/-- Source: Lei 82/2023 [decreto] art. 75 n.º 1 (vigor 1900-01-01). A regularisation agreement has a payment period of at
most 25 years. -/
def periodoLicito75 (anos : Nat) : Bool := decide (anos ≤ 25)

/-- Source: Lei 82/2023 [decreto] art. 75 n.º 6, n.º 7 (vigor 1900-01-01). Early amortisation, on an instalment date, of at
least one instalment (or the whole outstanding amount). -/
def amortizacaoLicita75 (emDataPrestacao : Bool) (amortizacao prestacao emDivida : Cents) : Bool :=
  emDataPrestacao && decide (amortizacao ≤ emDivida) &&
    (decide (prestacao ≤ amortizacao) || decide (amortizacao = emDivida))

/-- Source: Lei 82/2023 [decreto] art. 75 n.º 13 (vigor 1900-01-01). Last day to sign an agreement with the interest
benefit: 180 days after entry into force. -/
def prazo75_13 : Date := Date.addDays entradaEmVigor 180

/-- Source: Lei 82/2023 [decreto] art. 75 n.º 13 (vigor 1900-01-01). Interest due at 31 December 2022 after the 30 %
reduction, for agreements signed within the deadline; in hundredths of a cent (exact). -/
def jurosAposReducao75 (celebracao : Date) (jurosVencidos2022 : Cents) : Int :=
  if celebracao ≤ prazo75_13 then 70 * jurosVencidos2022 else 100 * jurosVencidos2022

/-- The 180-day window ends on 29 June 2024; a day later the reduction is lost. -/
theorem prazo75_degrau :
    prazo75_13 = ⟨2024, 6, 29⟩ ∧ jurosAposReducao75 ⟨2024, 6, 30⟩ 100 = 10000 ∧
    jurosAposReducao75 ⟨2024, 6, 29⟩ 100 = 7000 := by decide +kernel

/-! ## Art. 76 -/

/-- Source: Lei 73/2013 [corpo] art. 52 n.º 3 b) (vigor 2024-01-01). A compliant municipality may increase its debt each
year by 20 % of the available margin at the start of the year. -/
def margemBase52 : Nat := 20

/-- Source: Lei 82/2023 [decreto] art. 76 n.º 1, n.º 2 (vigor 1900-01-01). The margin is raised to 40 %, and to 100 %
exclusively for the national financing of the non-eligible investment of co-financed projects. -/
def margem76 (cofinanciadoNaoElegivel : Bool) : Nat := if cofinanciadoNaoElegivel then 100 else 40

/-- Source: Lei 82/2023 [decreto] art. 76 n.º 1, n.º 2 (vigor 1900-01-01). The debt increase is within the margin. -/
def aumentoLicito76 (cofinanciadoNaoElegivel : Bool) (aumento margemDisponivel : Cents) : Bool :=
  decide (100 * aumento ≤ (margem76 cofinanciadoNaoElegivel : Int) * margemDisponivel)

/-- Source: Lei 24-D/2022 [decreto] art. 80 (vigor 1900-01-01). OE 2023: 100 % for co-financed non-eligible investment
only, otherwise the base 20 %. -/
def margem2023 (cofinanciadoNaoElegivel : Bool) : Nat := if cofinanciadoNaoElegivel then 100 else margemBase52

/-- 2023 → 2024: the co-financed margin is unchanged, the general margin doubles from 20 % to 40 %. -/
theorem margem_2023_2024 :
    margem76 true = margem2023 true ∧ margem76 false = 2 * margem2023 false := by decide

/-! ## Art. 82 -/

/-- A credit held by a social-security institution. -/
structure Credito82 where
  careceJustificacao : Bool
  insuficientementeDocumentado : Bool
  semBensPenhoraveis : Bool
  contribuicoesPrestacoesRendas : Bool
  montante : Cents
  antiguidadeAnos : Nat

/-- Source: Lei 82/2023 [decreto] art. 82 (vigor 1900-01-01). Annullable if unjustified, insufficiently documented,
unrecoverable for lack of attachable assets, or, for contributions/benefits/rents, 20 or more years old, or under 50 €
and 10 or more years old. -/
def anulavel82 (c : Credito82) : Bool :=
  c.careceJustificacao || c.insuficientementeDocumentado || c.semBensPenhoraveis ||
  (c.contribuicoesPrestacoesRendas &&
    (decide (20 ≤ c.antiguidadeAnos) ||
      (decide (c.montante < 50 * euro) && decide (10 ≤ c.antiguidadeAnos))))

/-- Under 10 years, a contributions debt with no other ground is never annulled, however small. -/
theorem anulavel82_menos10 (c : Credito82) (h : c.antiguidadeAnos < 10)
    (h1 : c.careceJustificacao = false) (h2 : c.insuficientementeDocumentado = false)
    (h3 : c.semBensPenhoraveis = false) : anulavel82 c = false := by
  have a : ¬ (20 ≤ c.antiguidadeAnos) := by omega
  have b : ¬ (10 ≤ c.antiguidadeAnos) := by omega
  simp [anulavel82, h1, h2, h3, a, b]

/-! ## Art. 83 -/

/-- Source: Lei 82/2023 [decreto] art. 83 n.º 2 (vigor 1900-01-01). FEFSS participation in the FNRE: at most 50 000 000 €. -/
def participacaoFNRELicita83 (investimento : Cents) : Bool := decide (investimento ≤ 50000000 * euro)

/-- Source: Lei 82/2023 [decreto] art. 83 n.º 4 (vigor 1900-01-01). The State onerosity rules apply to an IGFSS building
used by another public entity without a lease, until one is signed. -/
def aplicaOnerosidade83 (ocupadoPorEntidadePublica temContratoArrendamento : Bool) : Bool :=
  ocupadoPorEntidadePublica && !temContratoArrendamento

/-- Source: Lei 82/2023 [decreto] art. 83 n.º 5 (vigor 1900-01-01). The budget-execution bonus applies to an IGFSS building
in a low-density territory occupied at entry into force without a lease or without paying the onerosity consideration
(even by a non-profit), if used for relevant public or social interest. -/
def bonificacao83 (baixaDensidade ocupadoSemContratoOuSemPagamento interesseRelevante : Bool) : Bool :=
  baixaDensidade && ocupadoSemContratoOuSemPagamento && interesseRelevante

/-! ## Art. 86 -/

/-- Source: Lei 82/2023 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Social security and CGA send AT the benefits of the
previous year by the end of February of year `ano`. -/
def prazoEnvioPrestacoes86 (ano : Nat) : Date := passaFim (fimDoMes ano 2)

/-- Source: Lei 82/2023 [decreto] art. 86 n.º 3 (vigor 1900-01-01). AT sends the IRS income data within 60 days after the
IRS filing deadline (an input). -/
def prazoEnvioIRS86 (prazoEntregaDeclaracao : Date) : Date :=
  passaFim (Date.addDays prazoEntregaDeclaracao 60)

/-- Source: Lei 82/2023 [decreto] art. 86 n.º 3 (vigor 1900-01-01). After an alteration, AT sends it by the end of the
second month following the alteration. -/
def prazoEnvioAlteracao86 (alteracao : Date) : Date :=
  let t := addMonths ⟨alteracao.y, alteracao.m, 1⟩ 2
  passaFim (fimDoMes t.y t.m)

example : prazoEnvioPrestacoes86 2024 = ⟨2024, 2, 29⟩ := by decide +kernel
example : prazoEnvioAlteracao86 ⟨2024, 11, 30⟩ = ⟨2025, 1, 31⟩ := by decide +kernel

/-- 31 March 2024 is Easter Sunday. -/
example : prazoEnvioAlteracao86 ⟨2024, 1, 15⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-! ## Art. 93 -/

/-- Source: Lei 82/2023 [decreto] art. 93 n.º 1, n.º 2 (vigor 1900-01-01). The Government pays the social-security
contributions of a former Pego worker under the Just Transition mechanism on compensations paid until the end of 2023
(n.º 2) or in the current year 2024 (n.º 1). -/
def contribuicaoPagaPeloEstado93 (abrangidoMecanismo : Bool) (pagamentoCompensacao : Date) : Bool :=
  abrangidoMecanismo && (decide (pagamentoCompensacao ≤ ⟨2023, 12, 31⟩) || pagamentoCompensacao.y == 2024)

/-! ## Art. 94 -/

/-- Source: Lei 82/2023 [decreto] art. 94 n.º 1, n.º 2 (vigor 1900-01-01). CONVERTE+ (reopened in 2024): a fixed-term
contract is eligible for conversion support if signed by 14 November 2023. -/
def elegivelConverte94 (anoCandidatura : Nat) (celebracao : Date) : Bool :=
  anoCandidatura == 2024 && decide (celebracao ≤ ⟨2023, 11, 14⟩)

/-! ## Art. 98 -/

/-- Source: Lei 82/2023 [decreto] art. 98 (vigor 1900-01-01). Monthly social support to Ukrainian refugees arrived after
24 February 2022 under Lei 67/2003, paid until the end of 2024. -/
def apoioRefugiados98 (protecaoTemporaria : Bool) (chegada mes : Date) : Bool :=
  protecaoTemporaria && decide (⟨2022, 2, 24⟩ < chegada) && decide (mes ≤ ⟨2024, 12, 31⟩)

/-! ## Art. 103 -/

/-- Source: Lei 82/2023 [decreto] art. 103 (vigor 1900-01-01). Leasing instalments for public investment: ceiling of
13 244 000 €. -/
def tetoLocacao2024 : Cents := 13244000 * euro

/-- Source: Lei 82/2023 [decreto] art. 103 (vigor 1900-01-01). Charges within the ceiling are authorised. -/
def locacaoLicita103 (encargos : Cents) : Bool := decide (encargos ≤ tetoLocacao2024)

/-- Source: Lei 24-D/2022 [decreto] art. 103 (vigor 1900-01-01). OE 2023 leasing ceiling: 32 624 000 €. -/
def tetoLocacao2023 : Cents := 32624000 * euro

/-- The 2024 leasing ceiling is 19 380 000 € lower than 2023's. -/
theorem locacao_2024_menor : tetoLocacao2023 - tetoLocacao2024 = 19380000 * euro := by decide

/-! ## Art. 104 -/

/-- Outstanding grant advances by group of art. 104 n.º 2 (including those not regularised until 2023, n.º 4). -/
structure Antecipacoes104 where
  feder : Cents
  feader : Cents
  fsiIgfv : Cents
  fami : Cents
  incentivosPT2020 : Cents
  /-- Part of `feder` advancing amounts owed by beneficiaries under recovery (n.º 4). -/
  dividaBeneficiarios : Cents

/-- Source: Lei 82/2023 [decreto] art. 104 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Caps at each moment: 3 000 000 000 €,
1 350 000 000 €, 35 000 000 €, 15 000 000 €, 300 000 000 €; a) to d) may be compensated (joint cap of their sum) with
ministerial authorisation; e) never; inside a), at most 801 000 000 € of beneficiary-debt advances. -/
def antecipacoesLicitas104 (a : Antecipacoes104) (compensacaoAutorizada : Bool) : Bool :=
  let ad := if compensacaoAutorizada then
      decide (a.feder + a.feader + a.fsiIgfv + a.fami ≤ (3000000000 + 1350000000 + 35000000 + 15000000) * euro)
    else
      decide (a.feder ≤ 3000000000 * euro) && decide (a.feader ≤ 1350000000 * euro) &&
        decide (a.fsiIgfv ≤ 35000000 * euro) && decide (a.fami ≤ 15000000 * euro)
  ad && decide (a.incentivosPT2020 ≤ 300000000 * euro) &&
    decide (a.dividaBeneficiarios ≤ a.feder) && decide (a.dividaBeneficiarios ≤ 801000000 * euro)

/-- Source: Lei 82/2023 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Regularisation by the end of the 2025 budget year. -/
def prazoRegularizacao104 : Date := ⟨2025, 12, 31⟩

/-- Source: Lei 82/2023 [decreto] art. 104 n.º 8, n.º 9 (vigor 1900-01-01). IFAP public-storage purchases up to
15 000 000 €; regularised by the end of the economic year if advanced under this law, by end 2025 if on EU funds. -/
def ifap104 (montante : Cents) (porContaFundosEuropeus : Bool) (anoEconomico : Nat) : Bool × Date :=
  (decide (montante ≤ 15000000 * euro),
    if porContaFundosEuropeus then ⟨2025, 12, 31⟩ else ⟨anoEconomico, 12, 31⟩)

/-- Compensation never rescues an excess on e): the Portugal 2020 incentive cap binds in every case. -/
theorem incentivos104_nao_compensaveis (a : Antecipacoes104) (b : Bool)
    (h : 300000000 * euro < a.incentivosPT2020) : antecipacoesLicitas104 a b = false := by
  have : ¬ a.incentivosPT2020 ≤ 300000000 * euro := by
    unfold euro at *; simp only [Cents] at *; omega
  simp [antecipacoesLicitas104, this]

/-! ## Art. 105 -/

/-- Entity types of art. 105. -/
inductive Entidade105 where
  | servicoIntegradoOuSFA | igfss | excecionadoPorLei | ensinoSuperior | empresaPublicaNaoFinanceira | valora | outra
  deriving DecidableEq

/-- Source: Lei 82/2023 [decreto] art. 105 n.º 1, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 1900-01-01). Bound by treasury unity:
integrated services and autonomous funds, higher-education institutions and non-financial public enterprises, except
IGFSS, bodies excepted by law, Valora, and those dispensed by the Government. -/
def sujeitoUnidade105 (e : Entidade105) (dispensado : Bool) : Bool :=
  !dispensado &&
  match e with
  | .servicoIntegradoOuSFA | .ensinoSuperior | .empresaPublicaNaoFinanceira => true
  | _ => false

/-- Source: Lei 82/2023 [decreto] art. 105 n.º 9 a), b) (vigor 1900-01-01). Sanctions: additional cativação of up to 5 % of
the goods-and-services appropriation; retention of up to one twelfth of the appropriation or transfer (staff costs
excluded). -/
def sancoesLicitas105 (cativacao dotacaoBensServicos retencao dotacaoSemPessoal : Cents) : Bool :=
  decide (100 * cativacao ≤ 5 * dotacaoBensServicos) && decide (12 * retencao ≤ dotacaoSemPessoal)

/-- Source: Lei 82/2023 [decreto] art. 105 n.º 9 b) (vigor 1900-01-01). The retention starts in the second month after DGO
verifies the non-compliance (first day of that month). -/
def inicioRetencao105 (verificacao : Date) : Date := addMonths ⟨verificacao.y, verificacao.m, 1⟩ 2

/-! ## Art. 106 -/

/-- Guarantees granted in the year (net annual flows), by paragraph. -/
structure Garantias106 where
  estadoGeral : Cents
  exportacao : Cents
  contragarantia : Cents
  outrasPessoasPublicas : Cents
  igfss : Cents
  sofid : Cents

/-- Source: Lei 82/2023 [decreto] art. 106 n.º 1, n.º 2, n.º 3, n.º 4, n.º 6, n.º 10 (vigor 1900-01-01). Ceilings:
3 500 000 000 € (State), 2 600 000 000 € export, 250 000 000 € counter-guarantee fund, 2 000 000 000 € other public
persons, 48 500 000 € IGFSS, 15 000 000 € SOFID. -/
def garantiasLicitas106 (g : Garantias106) : Bool :=
  decide (g.estadoGeral ≤ 3500000000 * euro) && decide (g.exportacao ≤ 2600000000 * euro) &&
  decide (g.contragarantia ≤ 250000000 * euro) && decide (g.outrasPessoasPublicas ≤ 2000000000 * euro) &&
  decide (g.igfss ≤ 48500000 * euro) && decide (g.sofid ≤ 15000000 * euro)

/-- Source: Lei 82/2023 [decreto] art. 106 n.º 8 (vigor 1900-01-01). Guarantees to each autonomous region's refinancing,
up to 7 % of that region's total 2022 debt, on top of the n.º 1 limit. -/
def garantiaRegiaoLicita106 (garantia dividaTotal2022 : Cents) : Bool :=
  decide (100 * garantia ≤ 7 * dividaTotal2022)

/-- Source: Lei 82/2023 [decreto] art. 106 n.º 9 (vigor 1900-01-01). African Development Bank guarantees count towards
the ceiling set under Lei 12/2022 (an input), together with those already granted. -/
def garantiaBADLicita106 (garantia jaConcedidas limiteLei12_2022 : Cents) : Bool :=
  decide (garantia + jaConcedidas ≤ limiteLei12_2022)

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.º 1, n.º 2, n.º 3, n.º 4, n.º 6, n.º 10 (vigor 1900-01-01). OE 2023
ceilings: State, export, counter-guarantee, other public persons, IGFSS, SOFID. -/
def garantias2023 : Garantias106 :=
  ⟨3500000000 * euro, 1250000000 * euro, 350000000 * euro, 1000000000 * euro, 48500000 * euro, 15000000 * euro⟩

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.º 8 (vigor 1900-01-01). OE 2023 regional guarantee: 10 % of 2021 debt. -/
def garantiaRegiaoLicita2023 (garantia dividaTotal2021 : Cents) : Bool :=
  decide (100 * garantia ≤ 10 * dividaTotal2021)

/-- 2023 → 2024: the OE 2023 ceilings, used in 2024, pass except where the counter-guarantee ceiling fell; export and
other public persons ceilings rose; at equal regional debt, a 2023-lawful 8 % guarantee is unlawful in 2024. -/
theorem garantias_2023_2024 :
    garantiasLicitas106 { garantias2023 with contragarantia := 250000000 * euro } = true ∧
    garantiasLicitas106 garantias2023 = false ∧
    2600000000 * euro - garantias2023.exportacao = 1350000000 * euro ∧
    2000000000 * euro - garantias2023.outrasPessoasPublicas = 1000000000 * euro ∧
    garantiaRegiaoLicita2023 8 100 = true ∧ garantiaRegiaoLicita106 8 100 = false := by decide

/-! ## Arts. 108 and 109 -/

/-- Source: Lei 82/2023 [decreto] art. 108 n.º 1 (vigor 1900-01-01). Chapter 60 balances may pay expenses payable by
17 February 2025 for obligations constituted by 31 December 2024 whose amount was then known or estimable. -/
def utilizavel108 (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ ⟨2025, 2, 17⟩) && decide (constituicao ≤ ⟨2024, 12, 31⟩) && quantiaConhecida

/-- Source: Lei 82/2023 [decreto] art. 108 n.º 2 (vigor 1900-01-01). Closing date of the chapter 60 special account. -/
def encerramento108 : Date := ⟨2025, 2, 24⟩

/-- Source: Lei 82/2023 [decreto] art. 109 n.º 1 (vigor 1900-01-01). Chapter 70 balances (current transfers): same rule with
payment by 14 February 2025. -/
def utilizavel109 (pagamento constituicao : Date) (quantiaConhecida : Bool) : Bool :=
  decide (pagamento ≤ ⟨2025, 2, 14⟩) && decide (constituicao ≤ ⟨2024, 12, 31⟩) && quantiaConhecida

/-- Source: Lei 82/2023 [decreto] art. 109 n.º 2 (vigor 1900-01-01). Closing date of the chapter 70 special account. -/
def encerramento109 : Date := ⟨2025, 2, 21⟩

/-- Source: Lei 24-D/2022 [decreto] art. 107 n.º 1, n.º 2 (vigor 1900-01-01). OE 2023 chapter 60: payment by 15 February
2024, account closed by 22 February 2024. -/
def prazosCap60_2023 : Date × Date := (⟨2024, 2, 15⟩, ⟨2024, 2, 22⟩)

/-- Both 2024 accounts close seven days after the payment deadline; chapter 60 now runs to 17 February (a Monday), the
15 February used in OE 2023 falling on a Saturday in 2025; a 15-17 February payment is covered by chapter 60 only. -/
theorem saldos_108_109 :
    Date.addDays ⟨2025, 2, 17⟩ 7 = encerramento108 ∧ Date.addDays ⟨2025, 2, 14⟩ 7 = encerramento109 ∧
    Date.addDays prazosCap60_2023.1 7 = prazosCap60_2023.2 ∧
    Date.weekday ⟨2025, 2, 15⟩ = 5 ∧ Date.weekday ⟨2025, 2, 17⟩ = 0 ∧
    utilizavel108 ⟨2025, 2, 17⟩ ⟨2024, 12, 31⟩ true = true ∧
    utilizavel109 ⟨2025, 2, 15⟩ ⟨2024, 12, 31⟩ true = false := by decide +kernel

/-! ## Arts. 111, 112, 113 -/

/-- Source: Lei 82/2023 [decreto] art. 111 n.º 1 (vigor 1900-01-01). Net direct borrowing ceiling: 12 000 000 000 €. -/
def limite111 : Cents := 12000000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 117 n.º 4 (vigor 1900-01-01). Extra net borrowing for the n.º 3 debt-management
operations: 1 000 000 000 €, on top of the art. 111 n.º 1 limit. -/
def limite117 : Cents := 1000000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 111 n.º 1, n.º 4 (vigor 1900-01-01); Lei 82/2023 [decreto] art. 112 n.º 1, n.º 2
(vigor 1900-01-01). Lawful net borrowing: IHRU State-guaranteed loans up to 500 000 000 € (2024-2030) counted inside the
111 limit, which may be raised by the advance financing allowed by law. -/
def endividamentoLicito (geral ihruAcumulado2024_2030 ihruAno antecipacao : Cents) : Bool :=
  decide (ihruAcumulado2024_2030 ≤ 500000000 * euro) && decide (geral + ihruAno ≤ limite111 + antecipacao)

/-- Source: Lei 82/2023 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Maximum capital-utilisation period of the IHRU
loans: five years (instead of the three of Lei 73/2013 art. 51). -/
def prazoUtilizacaoIHRU112 : Nat := 5

/-- Source: Lei 82/2023 [decreto] art. 113 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Gross issuance (net of gains and losses)
may not exceed the 111 and 117 limits (plus admitted advance financing), plus the year's amortisations other than FRDP
amortisations from privatisation receipts, plus other debt-reducing operations; maximum term 50 years. -/
def emissaoLicita113 (produto antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) (prazoAnos : Nat) :
    Bool :=
  decide (produto ≤ limite111 + limite117 + antecipacao + (amortizacoes - amortizacoesFRDP) + outrasReducoes) &&
    decide (prazoAnos ≤ 50)

/-- Source: Lei 24-D/2022 [decreto] art. 110 n.º 1 (vigor 1900-01-01). OE 2023 net borrowing ceiling: 16 000 000 000 €. -/
def limite2023_110 : Cents := 16000000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 111 n.º 1 (vigor 1900-01-01). OE 2023 IHRU borrowing: 85 000 000 € for 2023-2026. -/
def ihru2023 : Cents := 85000000 * euro

/-- The 2024 net borrowing ceiling is 4 000 000 000 € below 2023's, while the IHRU envelope inside it grows by
415 000 000 €. -/
theorem endividamento_2024_menor :
    limite2023_110 - limite111 = 4000000000 * euro ∧ 500000000 * euro - ihru2023 = 415000000 * euro := by decide

/-- With no amortisations or reductions, gross issuance is bounded by 13 000 000 000 € plus advance financing. -/
theorem emissao113_sem_amortizacoes (p a : Int) :
    emissaoLicita113 p a 0 0 0 10 = decide (p ≤ 13000000000 * euro + a) := by
  simp [emissaoLicita113, limite111, limite117, euro]

/-! ## Arts. 114 and 115 -/

/-- Source: Lei 82/2023 [decreto] art. 114 n.º 1 (vigor 1900-01-01). Unhedged currency exposure at most 15 % of the direct
public debt at every moment. -/
def exposicaoLicita114 (exposicao dividaDireta : Cents) : Bool := decide (100 * exposicao ≤ 15 * dividaDireta)

/-- Source: Lei 82/2023 [decreto] art. 115 (vigor 1900-01-01). Floating debt outstanding at most 25 000 000 000 €. -/
def tetoDividaFlutuante115 : Cents := 25000000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 115 (vigor 1900-01-01). OE 2023 floating-debt ceiling: 25 000 000 000 €. -/
def tetoDividaFlutuante2023 : Cents := 25000000000 * euro

/-- The floating-debt ceiling is unchanged from 2023. -/
theorem divida_flutuante_igual : tetoDividaFlutuante115 = tetoDividaFlutuante2023 := rfl

end Law.Acts.Lei_82_2023.P033
