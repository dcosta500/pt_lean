import Law.Common

/-!
# Lei 3-B/2000 (Orçamento do Estado para 2000), batch 014: arts. 79 to 94

## Articles formalized
art. 79 (advances on EU structural-fund transfers at the QCA II/III turnover: three ceilings by fund and
budget, regularization by the end of 2003), 82 (use of chapter 60 balances of 1999, and of 2000 by n.º 3, in the
next first semester; special account closed by 30 June), 85 (net direct borrowing ceiling of 565,5 milhões de
contos), 86 (additional ceiling of 50 milhões de contos plus the unused 1999 authorization), 87 (gross borrowing
ceiling as a sum of three items, exclusion of FRDP privatization amortizations, 30-year maximum term), 88 (unhedged
foreign-currency exposure at most 10 % of direct debt; legacy euro-area currencies count as euro), 89 (adjustment
measures limited to loans contracted up to 31 December 1998), 90 (floating debt of 1000 milhões de contos, with the
art. 92 n.º 2 repo floating debt), 93 (5 milhões de contos per Autonomous Region), 94 (leasing payments up to
7,119 milhões de contos). None triaged.

## Modelling choices and readings
* All amounts are in escudos-era **contos** (`Contos := Int`, 1 conto = 1000$00): the law predates the euro
  cash changeover and states every figure in contos, so `Law.Cents` (euro cents) is not used. 565,5 milhões de
  contos = `565500000`.
* The 10 % of art. 88 is a `Rate` (milli-percent), compared exactly by cross-multiplication.
* Art. 79 n.º 2: "até ao final do exercício orçamental de 2003" is read as 31 December 2003 (the Portuguese budget
  year is the calendar year).
* Art. 82 n.º 3 ("com as devidas adaptações") is read as shifting every date of n.os 1 and 2 by one year: balances at
  the end of 2000, obligation constituted by 31 December 2000, payment in the first semester of 2001, account closed by
  30 June 2001. The first semester is 1 January to 30 June.
* Art. 82: whether the needed amount is "conhecida ou estimável" is a `Bool` input. The chapter is fixed at 60 of the
  Ministry of Finance (other chapters are outside the article).
* Art. 86: the unused amount of the authorization in art. 74 of Lei 87-B/98 is an input (not read here).
* Art. 87 n.º 1 a) is the amount actually contracted under arts. 85 and 86, each bounded by its own ceiling.
* Art. 89: the measures after "designadamente" are examples; another necessary measure is a `Bool` input. The only
  decidable condition is the contracting date.
* Art. 90 says "sem prejuízo do n.º 2 do artigo 92.º": the repo floating debt of art. 92 n.º 2 (200 milhões de contos,
  defined here locally with its own source) is read as a separate limit, not counted in the 1000. The other reading
  (one combined limit of 1000) is also modelled; `flutuante_leituras_diferem` gives the exact gap (up to 200 milhões
  de contos). This is an ambiguity of drafting, not reported as a finding.

## Theorems
* `antecipacao79_total`, `antecipacao79_oe_total`: the three advances total 165 milhões de contos, 98 of them through
  the State budget.
* `pagamento82_antes_do_fecho`: every payment allowed by art. 82 n.º 1 falls on or before the closing date of the
  special account of n.º 2, in both years, so the two numbers are consistent.
* `endividamento_total_max`: arts. 85 + 86 bound the net increase by 615,5 milhões de contos plus the 1999 carry-over.
* `privatizacoes_nao_aumentam_teto`: FRDP amortizations funded by privatizations never raise the art. 87 ceiling.
* `regioes_total`: the two regions together may raise net debt by at most 10 milhões de contos.

## Findings
None.

## Left out
The portarias that set the conditions of the art. 79 operations; the cativação of Commission transfers (art. 79 n.º 2,
an authorization without a decidable condition); the redenomination method of art. 89 a).
-/

namespace Law.Acts.Lei_3_B_2000.P014

open Law

/-- Amounts in contos (1 conto = 1000 escudos). -/
abbrev Contos := Int

/-- One million contos. -/
def milhoes : Contos := 1000000

/-! ## Art. 79 — advances on EU transfers -/

/-- The co-financing funds named in art. 79 n.º 1. -/
inductive Fundo79 where
  | fse      -- Fundo Social Europeu (a)
  | feogaIfop -- FEOGA and IFOP (b)
  | feder    -- FEDER (c)
  deriving DecidableEq, Repr

/-- Budget through which the advance is paid. -/
inductive Orcamento where
  | segurancaSocial
  | estado
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 79 n.º 1 (vigor 1900-01-01). Budget that pays the advance for each fund:
social security for FSE (a), the State budget for FEOGA/IFOP (b) and FEDER (c). -/
def orcamento79 : Fundo79 → Orcamento
  | .fse => .segurancaSocial
  | .feogaIfop => .estado
  | .feder => .estado

/-- Source: Lei 3-B/2000 [decreto] art. 79 n.º 1 (vigor 1900-01-01). Ceiling of the advances per fund: 67, 23 and
75 milhões de contos. -/
def limite79 : Fundo79 → Contos
  | .fse => 67 * milhoes
  | .feogaIfop => 23 * milhoes
  | .feder => 75 * milhoes

/-- Source: Lei 3-B/2000 [decreto] art. 79 n.º 2 (vigor 1900-01-01). Regularization deadline: end of the 2003
budget year. -/
def prazoRegularizacao79 : Date := ⟨2003, 12, 31⟩

/-- Source: Lei 3-B/2000 [decreto] art. 79 n.os 1 e 2 (vigor 1900-01-01). An advance is authorized when the
accumulated advances for the fund stay within its ceiling, it is paid through the right budget, and it is
regularized by 31 December 2003 (`regularizacao` is the regularization date). -/
def antecipacaoAutorizada (f : Fundo79) (orc : Orcamento) (acumulado : Contos) (regularizacao : Date) : Bool :=
  orc == orcamento79 f && decide (acumulado ≤ limite79 f) && decide (regularizacao ≤ prazoRegularizacao79)

theorem antecipacao79_total :
    limite79 .fse + limite79 .feogaIfop + limite79 .feder = 165 * milhoes := by decide

theorem antecipacao79_oe_total :
    limite79 .feogaIfop + limite79 .feder = 98 * milhoes := by decide

/-- Regularization after 2003 is never authorized, whatever the amount. -/
theorem antecipacao79_regularizacao_tardia (f : Fundo79) (o : Orcamento) (a : Contos) :
    antecipacaoAutorizada f o a ⟨2004, 1, 1⟩ = false := by
  have h : ¬ ((⟨2004, 1, 1⟩ : Date) ≤ prazoRegularizacao79) := by decide
  simp [antecipacaoAutorizada, h]

/-! ## Art. 82 — balances of chapter 60 -/

/-- Economic-classification headings. -/
inductive Rubrica where
  | transferenciasCorrentes
  | subsidios
  | activosFinanceiros
  | outrasDespesasCorrentes
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 82 n.º 1 (vigor 1900-01-01). The four headings whose balances may be
carried. -/
def rubricaElegivel : Rubrica → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 3-B/2000 [decreto] art. 82 n.os 1 e 3 (vigor 1900-01-01). Budget years whose balances may be used:
1999 (n.º 1) and 2000 (n.º 3). -/
def anoSaldoElegivel (ano : Nat) : Bool := ano == 1999 || ano == 2000

/-- Source: Lei 3-B/2000 [decreto] art. 82 n.º 2 (vigor 1900-01-01). The special account closes by 30 June of the
following year (30 June 2000 for the 1999 balances; 2001 by n.º 3). -/
def fechoConta82 (ano : Nat) : Date := ⟨ano + 1, 6, 30⟩

/-- Source: Lei 3-B/2000 [decreto] art. 82 n.os 1 e 3 (vigor 1900-01-01). A balance of chapter 60 of `ano` may pay
an expense when the heading is eligible, the obligation was constituted by 31 December of `ano` with its amount
known or estimable then, and the payment falls in the first semester of `ano + 1`. -/
def saldoUtilizavel (ano : Nat) (r : Rubrica) (obrigacao pagamento : Date) (quantiaConhecida : Bool) : Bool :=
  anoSaldoElegivel ano && rubricaElegivel r && decide (obrigacao ≤ ⟨ano, 12, 31⟩) && quantiaConhecida &&
    decide ((⟨ano + 1, 1, 1⟩ : Date) ≤ pagamento) && decide (pagamento ≤ fechoConta82 ano)

/-- Every payment allowed by n.º 1 is on or before the closing date of the account in n.º 2. -/
theorem pagamento82_antes_do_fecho (ano : Nat) (r : Rubrica) (o p : Date) (q : Bool)
    (h : saldoUtilizavel ano r o p q = true) : p ≤ fechoConta82 ano := by
  simp only [saldoUtilizavel, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- An obligation constituted in 2000 cannot use the 1999 balances. -/
theorem obrigacao_2000_nao_usa_saldo_1999 (r : Rubrica) (p : Date) (q : Bool) :
    saldoUtilizavel 1999 r ⟨2000, 1, 1⟩ p q = false := by
  have h : ¬ ((⟨2000, 1, 1⟩ : Date) ≤ ⟨1999, 12, 31⟩) := by decide
  simp [saldoUtilizavel, h]

/-! ## Arts. 85 to 87 — borrowing -/

/-- Source: Lei 3-B/2000 [decreto] art. 85 (vigor 1900-01-01). Ceiling of the increase of net direct global
borrowing: 565,5 milhões de contos. -/
def limite85 : Contos := 5655 * milhoes / 10

/-- Source: Lei 3-B/2000 [decreto] art. 86 (vigor 1900-01-01). Additional ceiling for the operations of arts. 77
and 78: 50 milhões de contos plus the unused amount of art. 74 of Lei 87-B/98 (input `naoUtilizado1999`). -/
def limite86 (naoUtilizado1999 : Contos) : Contos := 50 * milhoes + naoUtilizado1999

/-- Source: Lei 3-B/2000 [decreto] art. 85 (vigor 1900-01-01). The net increase for budget execution is
authorized. -/
def endividamento85Ok (aumento : Contos) : Bool := decide (aumento ≤ limite85)

/-- Source: Lei 3-B/2000 [decreto] art. 86 (vigor 1900-01-01). The extra net increase for assumed liabilities and
regularizations is authorized. -/
def endividamento86Ok (aumento naoUtilizado1999 : Contos) : Bool := decide (aumento ≤ limite86 naoUtilizado1999)

theorem endividamento_total_max (a85 a86 n : Contos)
    (h85 : endividamento85Ok a85 = true) (h86 : endividamento86Ok a86 n = true) :
    a85 + a86 ≤ 6155 * milhoes / 10 + n := by
  unfold Contos at *
  simp only [endividamento85Ok, endividamento86Ok, limite85, limite86, milhoes, decide_eq_true_eq, Int.reduceMul, Int.reduceDiv] at *
  unfold Contos at *
  omega

/-- Inputs of the gross borrowing ceiling of art. 87. -/
structure Emprestimos87 where
  /-- amount contracted under arts. 85 and 86 (a) -/
  financiamentos85e86 : Contos
  /-- amortizations at maturity, at contractual value (b) -/
  amortizacoesVencimento : Contos
  /-- early amortizations, at market acquisition cost (b) -/
  amortizacoesAntecipadas : Contos
  /-- part of the amortizations made by the FRDP with privatization receipts (n.º 2) -/
  amortizacoesFRDPPrivatizacoes : Contos
  /-- other debt-reducing operations, at market acquisition cost (c) -/
  outrasReducoes : Contos

/-- Source: Lei 3-B/2000 [decreto] art. 87 n.os 1 e 2 (vigor 1900-01-01). Ceiling of the net issue proceeds: sum of
a), b) and c), with the FRDP amortizations funded by privatizations taken out of b). -/
def teto87 (e : Emprestimos87) : Contos :=
  e.financiamentos85e86 + (e.amortizacoesVencimento + e.amortizacoesAntecipadas - e.amortizacoesFRDPPrivatizacoes)
    + e.outrasReducoes

/-- Source: Lei 3-B/2000 [decreto] art. 87 n.º 3 (vigor 1900-01-01). Maximum term of the loans: 30 years. -/
def prazoMaximoAnos87 : Nat := 30

/-- Source: Lei 3-B/2000 [decreto] art. 87 n.os 1 e 3 (vigor 1900-01-01). Net issue proceeds (after premiums and
discounts) within the ceiling, each loan with a term of at most 30 years. -/
def emprestimos87Ok (e : Emprestimos87) (produtoLiquido : Contos) (prazoAnos : Nat) : Bool :=
  decide (produtoLiquido ≤ teto87 e) && decide (prazoAnos ≤ prazoMaximoAnos87)

theorem privatizacoes_nao_aumentam_teto (e : Emprestimos87) (x : Contos) (hx : 0 ≤ x) :
    teto87 { e with amortizacoesFRDPPrivatizacoes := e.amortizacoesFRDPPrivatizacoes + x } ≤ teto87 e := by
  unfold Contos at *
  simp only [teto87]; omega

/-! ## Art. 88 — foreign-currency exposure -/

/-- Source: Lei 3-B/2000 [decreto] art. 88 n.º 1 (vigor 1900-01-01). Ceiling of the exposure: 10 % of direct
debt. -/
def taxa88 : Rate := 10000

/-- Currency of a liability. -/
inductive Moeda where
  | euro
  | moedaNacionalUEM -- national unit of a third-stage EMU participant
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 88 n.º 3 (vigor 1900-01-01). "Euro" covers the euro unit and the national
units of the third-stage EMU participants. -/
def contaComoEuro : Moeda → Bool
  | .outra => false
  | _ => true

/-- A financial liability (derivatives tied to loans included). -/
structure Responsabilidade where
  moeda : Moeda
  montante : Contos
  coberta : Bool

/-- Source: Lei 3-B/2000 [decreto] art. 88 n.º 2 (vigor 1900-01-01). Exposure: liabilities in non-euro currencies
whose currency risk is not hedged. -/
def exposicao (rs : List Responsabilidade) : Contos :=
  (rs.filter (fun r => !contaComoEuro r.moeda && !r.coberta)).foldl (fun s r => s + r.montante) 0

/-- Source: Lei 3-B/2000 [decreto] art. 88 n.º 1 (vigor 1900-01-01). At every moment the exposure is at most 10 %
of total direct State debt. -/
def exposicaoOk (rs : List Responsabilidade) (dividaDirecta : Contos) : Bool :=
  decide (exposicao rs * 100000 ≤ dividaDirecta * taxa88)

/-! ## Art. 89 — loans in the third stage of EMU -/

/-- Measures named in art. 89. -/
inductive Medida89 where
  | ajustamentoRedenominacao -- a)
  | amortizacaoParcialContratual -- b)
  | outraNecessaria
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 89 (vigor 1900-01-01). A measure is covered when the loan was contracted
up to 31 December 1998; a measure not listed needs to be judged necessary (`necessaria`). -/
def medida89Autorizada (contratacao : Date) (m : Medida89) (necessaria : Bool) : Bool :=
  decide (contratacao ≤ ⟨1998, 12, 31⟩) &&
    match m with
    | .outraNecessaria => necessaria
    | _ => true

/-! ## Art. 90 — floating debt -/

/-- Source: Lei 3-B/2000 [decreto] art. 90 (vigor 1900-01-01). Limit of the outstanding floating debt: 1000 milhões
de contos. -/
def limite90 : Contos := 1000 * milhoes

/-- Source: Lei 3-B/2000 [decreto] art. 92 n.º 2 (vigor 1900-01-01). Limit of the floating debt issued for repo
operations with Treasury bonds: 200 milhões de contos. -/
def limiteReporte92 : Contos := 200 * milhoes

/-- Source: Lei 3-B/2000 [decreto] art. 90 (vigor 1900-01-01). Reading adopted: "sem prejuízo do n.º 2 do artigo
92.º" keeps the repo floating debt under its own limit, outside the 1000. -/
def flutuanteOk (geral reporte : Contos) : Bool :=
  decide (geral ≤ limite90) && decide (reporte ≤ limiteReporte92)

/-- Source: Lei 3-B/2000 [decreto] art. 90 (vigor 1900-01-01). Alternative reading: the repo floating debt also
counts in the single limit of 1000. -/
def flutuanteOkConjunto (geral reporte : Contos) : Bool :=
  decide (geral + reporte ≤ limite90) && decide (reporte ≤ limiteReporte92)

/-- The combined reading is stricter, and the two readings differ exactly when the total is above 1000 milhões de
contos; the gap is at most the 200 of art. 92 n.º 2. -/
theorem flutuante_leituras_diferem (g r : Contos) (hg : 0 ≤ g) (hr : 0 ≤ r) :
    (flutuanteOkConjunto g r = true → flutuanteOk g r = true) ∧
    (flutuanteOk g r = true → g + r ≤ limite90 + limiteReporte92) ∧
    (flutuanteOk g r = true ∧ flutuanteOkConjunto g r = false ↔
      g ≤ limite90 ∧ r ≤ limiteReporte92 ∧ limite90 < g + r) := by
  unfold Contos at *
  simp only [flutuanteOk, flutuanteOkConjunto, limite90, limiteReporte92, milhoes,
    Bool.and_eq_true, decide_eq_true_eq, Bool.and_eq_false_iff, decide_eq_false_iff_not, Int.reduceMul, Int.reduceAdd]
  unfold Contos at *
  refine ⟨fun h => ?_, fun h => ?_, ⟨fun h => ?_, fun h => ?_⟩⟩ <;> omega

/-! ## Arts. 93 and 94 -/

inductive Regiao where
  | acores
  | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 3-B/2000 [decreto] art. 93 (vigor 1900-01-01). Ceiling of the net debt increase of each Autonomous
Region, all forms of debt included: 5 milhões de contos each. -/
def limiteRegiao : Regiao → Contos
  | .acores => 5 * milhoes
  | .madeira => 5 * milhoes

/-- Source: Lei 3-B/2000 [decreto] art. 93 (vigor 1900-01-01). Loans of a region are allowed when its net debt
increase stays within its ceiling. -/
def regiaoOk (reg : Regiao) (aumentoLiquido : Contos) : Bool := decide (aumentoLiquido ≤ limiteRegiao reg)

theorem regioes_total : limiteRegiao .acores + limiteRegiao .madeira = 10 * milhoes := by decide

/-- Source: Lei 3-B/2000 [decreto] art. 94 (vigor 1900-01-01). Ceiling of the payments on public-investment
leasing contracts: 7,119 milhões de contos. -/
def limiteLocacao94 : Contos := 7119 * milhoes / 1000

/-- Source: Lei 3-B/2000 [decreto] art. 94 (vigor 1900-01-01). Lease payments authorized within the ceiling. -/
def locacaoOk (prestacoes : Contos) : Bool := decide (prestacoes ≤ limiteLocacao94)

theorem limiteLocacao94_exato : limiteLocacao94 = 7119000 := by decide

end Law.Acts.Lei_3_B_2000.P014
