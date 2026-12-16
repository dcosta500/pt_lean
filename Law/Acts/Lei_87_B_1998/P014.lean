import Law.Common

/-!
# Lei 87-B/1998 (Orçamento do Estado para 1999), batch 014: arts. 64 to 80

## Articles formalized
art. 64 (regularization of past liabilities: open list of situations, a) bodies extinct or to be extinguished in
1999, b) SNS obligations up to 159 milhões de contos), 65 (carry-over of treasury-operation balances up to 30
milhões de contos, with two exclusions), 69 (1998 chapter 60 balances of four headings in a special account closed
by 30 June 1999), 73 (net direct borrowing ceiling of 431 milhões de contos), 74 (additional ceiling of 250 milhões
de contos for arts. 63 and 64 plus the unused 1998 authorization), 75 (gross borrowing ceiling as a sum of three
items, FRDP privatization amortizations excluded, Treasury bills counted by their net change, 30-year maximum term),
76 (unhedged foreign-currency exposure at most 10 % of direct debt; legacy euro-area currencies count as euro), 77
(adjustment measures limited to loans contracted up to 31 December 1998), 78 (floating debt of 1000 milhões de
contos), 80 (5 milhões de contos per Autonomous Region). None triaged.

## Modelling choices and readings
* All amounts are in **contos** (`Contos := Int`, 1 conto = 1000$00); the law states every figure in contos, so
  `Law.Cents` is not used.
* Art. 64: the list after "designadamente" is open. A listed situation is authorized subject to its own condition
  (a: extinction in 1999, as a year input; b: accumulated amount within 159 milhões de contos); any other situation
  needs a `Bool` judgment that it is a liability "decorrente de situações do passado". Art. 64 does not itself
  refer to the ceiling of art. 74 (art. 63 does); art. 74 is the borrowing that funds both.
* Art. 65: the carried balance counted against the 30 milhões de contos excludes the deposits in the class
  «Disponibilidades e aplicações» and the balances of the complementary revenue period; both are inputs.
* Art. 69: the closing deadline 30 June 1999 is the only decidable condition besides the heading and the 1998
  budget year; the account is the one for chapter 60 of the Ministry of Finance.
* Art. 74: the unused amount of art. 66 of Lei 127-B/97 is an input (that article is not read here).
* Art. 75 n.º 1 a) is the amount actually borrowed under arts. 73 and 74, each bounded by its own ceiling. N.º 3:
  a net increase of Treasury-bill proceeds counts as issue, a net reduction as amortization (added to item b).
* Art. 78: the DB text reads "l000 milhões" (letter l for digit 1), a transcription artefact; read as 1000.
* Year comparison: the 2000 budget (Lei 3-B/2000 arts. 85, 86, 90, 93, read from the DB and defined locally) is used
  to show how the 1999 borrowing family changed.

## Theorems
* `sns_limite_cabe_em_74`, `sns_maximo_deixa_91`: the SNS ceiling of art. 64 b) fits inside the art. 74 borrowing
  ceiling, leaving at least 91 milhões de contos (plus the 1998 carry-over) for everything else.
* `saldo65_exclusoes_nao_contam`: excluded deposits never make a carry-over unlawful.
* `pagamento69_tardio`: after 30 June 1999 the art. 69 account can no longer be used.
* `endividamento_total_max`: arts. 73 + 74 bound the net increase by 681 milhões de contos plus the carry-over.
* `privatizacoes_nao_aumentam_teto`, `bt_aumento_reduz_folga`: effects of art. 75 n.os 2 and 3.
* `comparacao_1999_2000`: the net ceiling rose from 431 to 565,5 milhões de contos while the extra ceiling fell from
  250 to 50; the sum of both fell from 681 to 615,5. Floating debt and regional ceilings are unchanged.

## Findings
None.

## Left out
The judgment of which past situations qualify under art. 64 beyond the list; the redenomination method of art. 77 a).
-/

namespace Law.Acts.Lei_87_B_1998.P014

open Law

/-- Amounts in contos (1 conto = 1000 escudos). -/
abbrev Contos := Int

/-- One million contos. -/
def milhoes : Contos := 1000000

/-! ## Art. 64 — regularization of past liabilities -/

/-- Situations listed in art. 64 a) to f), plus any other past situation. -/
inductive Situacao64 where
  | organismoExtinto (anoExtincao : Nat) -- a) guarantees/obligations of autonomous bodies extinct or to be extinguished
  | sns                                  -- b) obligations of SNS autonomous bodies
  | empresasPublicasExtintas             -- c) SA/EP extinct, assets transferred to the State via DGT
  | descolonizacao                       -- d) decolonization from 1975
  | nacionalizacoes                      -- e) DL 332/91 recalculation, agrarian reform, DL 324/88 arbitration
  | fundoSeguroColheitas                 -- f) ex-Fundo de Compensação do Seguro de Colheitas
  | outra                                -- not listed ("designadamente")
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 64 b) (vigor 1900-01-01). Ceiling of the SNS obligations regularized:
159 milhões de contos. -/
def limiteSNS64 : Contos := 159 * milhoes

/-- Source: Lei 87-B/1998 [decreto] art. 64 (vigor 1900-01-01). A regularization is authorized: a) only for bodies
extinct or to be extinguished in 1999; b) while the accumulated SNS amount is within 159 milhões de contos; c) to f)
as listed; an unlisted situation only if judged a liability arising from the past (`situacaoPassada`). -/
def regularizacao64Autorizada (s : Situacao64) (acumuladoSNS : Contos) (situacaoPassada : Bool) : Bool :=
  match s with
  | .organismoExtinto ano => ano == 1999
  | .sns => decide (acumuladoSNS ≤ limiteSNS64)
  | .outra => situacaoPassada
  | _ => true

/-! ## Art. 65 — treasury-operation balances -/

/-- Source: Lei 87-B/1998 [decreto] art. 65 (vigor 1900-01-01). Ceiling of the balances carried to the next year:
30 milhões de contos. -/
def limiteSaldos65 : Contos := 30 * milhoes

/-- Source: Lei 87-B/1998 [decreto] art. 65 (vigor 1900-01-01). The carried balances of the accounts of DL 332/90
art. 2 b) and c) are within the ceiling once the deposits in «Disponibilidades e aplicações» and the balances of the
complementary revenue period are left out. -/
def transicao65Ok (saldoTransitado disponibilidades periodoComplementar : Contos) : Bool :=
  decide (saldoTransitado - disponibilidades - periodoComplementar ≤ limiteSaldos65)

/-- Raising the excluded amounts never turns a lawful carry-over into an unlawful one. -/
theorem saldo65_exclusoes_nao_contam (s d p x : Contos) (hx : 0 ≤ x)
    (h : transicao65Ok s d p = true) : transicao65Ok s (d + x) p = true := by
  unfold Contos at *
  simp only [transicao65Ok, decide_eq_true_eq] at *
  unfold Contos at *
  omega

/-! ## Art. 69 — balances of chapter 60 -/

/-- Economic-classification headings. -/
inductive Rubrica where
  | transferenciasCorrentes
  | subsidios
  | activosFinanceiros
  | outrasDespesasCorrentes
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 69 (vigor 1900-01-01). The four headings whose balances may be
deposited. -/
def rubricaElegivel69 : Rubrica → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 87-B/1998 [decreto] art. 69 (vigor 1900-01-01). Closing deadline of the special account. -/
def fechoConta69 : Date := ⟨1999, 6, 30⟩

/-- Source: Lei 87-B/1998 [decreto] art. 69 (vigor 1900-01-01). A balance of chapter 60 of the 1998 budget may pay
the corresponding expense from the special account when the heading is eligible and the payment is made by
30 June 1999. -/
def saldo69Utilizavel (anoOrcamento : Nat) (r : Rubrica) (pagamento : Date) : Bool :=
  anoOrcamento == 1998 && rubricaElegivel69 r && decide (pagamento ≤ fechoConta69)

theorem pagamento69_tardio (r : Rubrica) : saldo69Utilizavel 1998 r ⟨1999, 7, 1⟩ = false := by
  have h : ¬ ((⟨1999, 7, 1⟩ : Date) ≤ fechoConta69) := by decide
  simp [saldo69Utilizavel, h]

/-! ## Arts. 73 to 75 — borrowing -/

/-- Source: Lei 87-B/1998 [decreto] art. 73 (vigor 1900-01-01). Ceiling of the increase of net direct global
borrowing: 431 milhões de contos. -/
def limite73 : Contos := 431 * milhoes

/-- Source: Lei 87-B/1998 [decreto] art. 74 (vigor 1900-01-01). Additional ceiling for arts. 63 and 64: 250 milhões
de contos plus the unused amount of art. 66 of Lei 127-B/97 (input `naoUtilizado1998`). -/
def limite74 (naoUtilizado1998 : Contos) : Contos := 250 * milhoes + naoUtilizado1998

/-- Source: Lei 87-B/1998 [decreto] art. 73 (vigor 1900-01-01). Net increase for budget execution authorized. -/
def endividamento73Ok (aumento : Contos) : Bool := decide (aumento ≤ limite73)

/-- Source: Lei 87-B/1998 [decreto] art. 74 (vigor 1900-01-01). Extra net increase for assumed liabilities and
regularizations authorized. -/
def endividamento74Ok (aumento naoUtilizado1998 : Contos) : Bool := decide (aumento ≤ limite74 naoUtilizado1998)

theorem endividamento_total_max (a73 a74 n : Contos)
    (h73 : endividamento73Ok a73 = true) (h74 : endividamento74Ok a74 n = true) :
    a73 + a74 ≤ 681 * milhoes + n := by
  unfold Contos at *
  simp only [endividamento73Ok, endividamento74Ok, limite73, limite74, milhoes, decide_eq_true_eq] at *
  unfold Contos at *
  omega

theorem sns_limite_cabe_em_74 (n : Contos) (hn : 0 ≤ n) : limiteSNS64 ≤ limite74 n := by
  unfold Contos at *
  simp only [limiteSNS64, limite74, milhoes]; omega

/-- Even with the SNS ceiling of art. 64 b) fully borrowed under art. 74, at least 91 milhões de contos (plus the
carry-over) remain for art. 63 and the other situations of art. 64. -/
theorem sns_maximo_deixa_91 (n : Contos) : limite74 n - limiteSNS64 = 91 * milhoes + n := by
  unfold Contos at *
  simp only [limiteSNS64, limite74, milhoes]; omega

/-- Inputs of the gross borrowing ceiling of art. 75. -/
structure Emprestimos75 where
  /-- net increase actually borrowed under arts. 73 and 74 (a) -/
  acrescimo73e74 : Contos
  /-- amortizations made in the year, at maturity or early (b) -/
  amortizacoes : Contos
  /-- part of them made by the FRDP with privatization receipts (n.º 2) -/
  amortizacoesFRDPPrivatizacoes : Contos
  /-- other debt-reducing operations (c) -/
  outrasReducoes : Contos
  /-- change in the proceeds of Treasury bills over the year (n.º 3; negative = reduction) -/
  variacaoBT : Contos

/-- Source: Lei 87-B/1998 [decreto] art. 75 n.os 1, 2 e 3 (vigor 1900-01-01). Ceiling of the loans: a) + b) + c),
with FRDP privatization amortizations out of b) and a net reduction of Treasury bills counted as amortization. -/
def teto75 (e : Emprestimos75) : Contos :=
  e.acrescimo73e74 + (e.amortizacoes - e.amortizacoesFRDPPrivatizacoes + (if e.variacaoBT < 0 then -e.variacaoBT else 0))
    + e.outrasReducoes

/-- Source: Lei 87-B/1998 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Loans counted against the ceiling: other loans
plus a net increase of Treasury bills. -/
def emitido75 (e : Emprestimos75) (outrosEmprestimos : Contos) : Contos :=
  outrosEmprestimos + (if 0 < e.variacaoBT then e.variacaoBT else 0)

/-- Source: Lei 87-B/1998 [decreto] art. 75 n.º 4 (vigor 1900-01-01). Maximum term of the loans: 30 years. -/
def prazoMaximoAnos75 : Nat := 30

/-- Source: Lei 87-B/1998 [decreto] art. 75 n.os 1, 3 e 4 (vigor 1900-01-01). Loans within the ceiling, each with a
term of at most 30 years. -/
def emprestimos75Ok (e : Emprestimos75) (outrosEmprestimos : Contos) (prazoAnos : Nat) : Bool :=
  decide (emitido75 e outrosEmprestimos ≤ teto75 e) && decide (prazoAnos ≤ prazoMaximoAnos75)

theorem privatizacoes_nao_aumentam_teto (e : Emprestimos75) (x : Contos) (hx : 0 ≤ x) :
    teto75 { e with amortizacoesFRDPPrivatizacoes := e.amortizacoesFRDPPrivatizacoes + x } ≤ teto75 e := by
  unfold Contos at *
  obtain ⟨a, b, c, d, v⟩ := e
  unfold Contos at *
  simp only [teto75]
  split <;> omega

/-- A net increase of Treasury bills uses up headroom one for one: it adds to the loans and leaves the ceiling
unchanged. -/
theorem bt_aumento_reduz_folga (e : Emprestimos75) (o : Contos) (h : 0 < e.variacaoBT) :
    teto75 e - emitido75 e o = teto75 { e with variacaoBT := 0 } - emitido75 { e with variacaoBT := 0 } o
      - e.variacaoBT := by
  obtain ⟨a, b, c, d, v⟩ := e
  unfold Contos at *
  simp only at h
  have h1 : ¬ v < 0 := by omega
  simp only [teto75, emitido75, h, h1, if_true, if_false, Int.lt_irrefl]
  omega

/-! ## Art. 76 — foreign-currency exposure -/

/-- Source: Lei 87-B/1998 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Ceiling of the exposure: 10 % of direct
debt. -/
def taxa76 : Rate := 10000

/-- Currency of a liability. -/
inductive Moeda where
  | euro
  | moedaNacionalUEM -- national unit of a third-stage EMU participant
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 76 n.º 3 (vigor 1900-01-01). "Euro" covers the euro unit and the national
units of the third-stage EMU participants. -/
def contaComoEuro : Moeda → Bool
  | .outra => false
  | _ => true

/-- A financial liability tied to a loan (derivatives included). -/
structure Responsabilidade where
  moeda : Moeda
  montante : Contos
  coberta : Bool

/-- Source: Lei 87-B/1998 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Exposure: liabilities in non-euro currencies
whose currency risk is not hedged. -/
def exposicao (rs : List Responsabilidade) : Contos :=
  (rs.filter (fun r => !contaComoEuro r.moeda && !r.coberta)).foldl (fun s r => s + r.montante) 0

/-- Source: Lei 87-B/1998 [decreto] art. 76 n.º 1 (vigor 1900-01-01). At every moment the exposure is at most 10 %
of total direct public debt. -/
def exposicaoOk (rs : List Responsabilidade) (dividaDirecta : Contos) : Bool :=
  decide (exposicao rs * 100000 ≤ dividaDirecta * taxa76)

/-! ## Art. 77 — loans in the third stage of EMU -/

/-- Measures named in art. 77. -/
inductive Medida77 where
  | ajustamentoRedenominacao -- a)
  | amortizacaoParcialContratual -- b)
  | outraNecessaria
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 77 (vigor 1900-01-01). A measure is covered when the loan was contracted
up to 31 December 1998; a measure not listed must be judged necessary (`necessaria`). -/
def medida77Autorizada (contratacao : Date) (m : Medida77) (necessaria : Bool) : Bool :=
  decide (contratacao ≤ ⟨1998, 12, 31⟩) &&
    match m with
    | .outraNecessaria => necessaria
    | _ => true

/-! ## Art. 78 — floating debt -/

/-- Source: Lei 87-B/1998 [decreto] art. 78 (vigor 1900-01-01). Limit of the outstanding floating debt at each
moment: 1000 milhões de contos (DB text "l000"). -/
def limite78 : Contos := 1000 * milhoes

/-- Source: Lei 87-B/1998 [decreto] art. 78 (vigor 1900-01-01). Outstanding issues within the limit. -/
def flutuanteOk (emissoesVivas : Contos) : Bool := decide (emissoesVivas ≤ limite78)

/-! ## Art. 80 — Autonomous Regions -/

inductive Regiao where
  | acores
  | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 87-B/1998 [decreto] art. 80 (vigor 1900-01-01). Ceiling of the net debt increase of each
Autonomous Region, all forms of debt included: 5 milhões de contos each. -/
def limiteRegiao : Regiao → Contos
  | .acores => 5 * milhoes
  | .madeira => 5 * milhoes

/-- Source: Lei 87-B/1998 [decreto] art. 80 (vigor 1900-01-01). Loans of a region allowed when its net debt
increase stays within its ceiling. -/
def regiaoOk (reg : Regiao) (aumentoLiquido : Contos) : Bool := decide (aumentoLiquido ≤ limiteRegiao reg)

/-! ## Comparison with the 2000 budget -/

/-- Source: Lei 3-B/2000 [decreto] art. 85 (vigor 1900-01-01). 2000 net borrowing ceiling: 565,5 milhões de
contos. -/
def limite2000_85 : Contos := 5655 * milhoes / 10

/-- Source: Lei 3-B/2000 [decreto] art. 86 (vigor 1900-01-01). 2000 extra ceiling: 50 milhões de contos plus the
unused amount of art. 74 of Lei 87-B/98. -/
def limite2000_86 (naoUtilizado1999 : Contos) : Contos := 50 * milhoes + naoUtilizado1999

/-- Source: Lei 3-B/2000 [decreto] art. 90 (vigor 1900-01-01). 2000 floating-debt limit: 1000 milhões de contos. -/
def limite2000_90 : Contos := 1000 * milhoes

/-- Source: Lei 3-B/2000 [decreto] art. 93 (vigor 1900-01-01). 2000 regional ceiling: 5 milhões de contos each. -/
def limiteRegiao2000 : Regiao → Contos
  | .acores => 5 * milhoes
  | .madeira => 5 * milhoes

/-- 1999 vs 2000: net ceiling +134,5 milhões de contos, extra ceiling −200, combined −65,5 (carry-overs aside);
floating debt and regional ceilings unchanged. -/
theorem comparacao_1999_2000 (n99 n00 : Contos) :
    limite2000_85 - limite73 = 1345 * milhoes / 10 ∧
    limite74 n99 - limite2000_86 n00 = 200 * milhoes + n99 - n00 ∧
    (limite73 + limite74 n99) - (limite2000_85 + limite2000_86 n00) = 655 * milhoes / 10 + n99 - n00 ∧
    limite78 = limite2000_90 ∧
    (∀ r, limiteRegiao r = limiteRegiao2000 r) := by
  refine ⟨by decide, ?_, ?_, by decide, fun r => by cases r <;> rfl⟩ <;>
  · unfold Contos at *
    simp only [limite74, limite2000_86, limite73, limite2000_85, milhoes]
    omega

end Law.Acts.Lei_87_B_1998.P014
