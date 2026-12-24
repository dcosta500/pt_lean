import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 24-D/2022 (Orçamento do Estado para 2023), batch 033: arts. 103 to 164

## Articles formalized
art. 103 (lease instalments: 32 624 000 €), 104 (Treasury advances of EU funds: ceilings of n.º 2 a) to d),
compensation among a) to c) of n.º 3, the 801 000 000 € sub-ceiling of n.º 4, regularisation by end 2024 or on EU
reimbursement, whichever first, IFAP 15 000 000 € and its n.º 9 deadline), 105 (treasury unity: who is bound,
exclusions, dispensation, destination of income, sanctions of n.º 8 with the 5 % and one-twelfth ceilings and the
second-month start), 106 (State guarantee ceilings, other public persons, IGFSS 48 500 000 €, regions 10 % of 2021
debt, SOFID 15 000 000 €), 107 and 108 (use of chapter 60 / 70 balances: obligation by 2023-12-31, payment and
account-closing deadlines), 110 (net borrowing 16 000 000 000 € plus advance financing), 111 (IHRU 85 000 000 € for
2023-2026, five-year capital-use period), 113 (gross issuance ceiling, FRDP amortisations excluded, 50-year term),
114 (FX exposure ≤ 15 %), 115 (floating debt 25 000 000 000 €), 117 (n.º 4: + 1 000 000 000 €), 118 (WYD 2023:
direct award below the CCP thresholds, remittance to the Court of Auditors within 10 days as condition of
efficacy, exclusion from the Lei 73/2013 debt limit), 130 (reference budget 31 704 074,67 €, 125 % for groupings),
131 (judicial deposits: immediate transfer, 30-day deadline after notification, forfeiture), 132 (UC update
suspended: 2022 value kept), 134 (citizen shops: 6 000 000 € a year; no DGTF parecer without a space component),
140 (housing supplement: actual rent up to 55 % IAS from 2023-01-01), 149 (Programa Escolhas: up to + 3,7 %),
151 (health contracts-programme: up to a triennium; SPMS advance ≤ 25 % and ≤ 25 %, in three monthly twelfths),
160 n.º 2 (100 % cover for cow-milk-protein allergy, with medical indication), 164 (capitation 31,22 %,
retention capped by the Lei 73/2013 art. 39 limit, arrears carried, n.º 4 exclusion).

Triaged: arts. 139 and 148 (see `results/triage/Lei_24_D_2022_033.jsonl`).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent; percentages of money are kept exact with `Law.scaled` (10⁻⁵ cent).
* Authorizations, "imprescindíveis", "viável", "indicação médica" etc. are `Bool` inputs. CCP thresholds (art.
  118), the IAS (art. 140), the SNS per-capita cost and the Lei 73/2013 art. 39 retention limit (art. 164), the
  Lei 94/2015 formula result (art. 130) are parameters.
* Art. 104 n.º 1 "consoante o que ocorra primeiro" is read as: regularise at the earlier of end-2024 and the EU
  reimbursement / recovery of n.º 5 (`prazoRegularizacao104`).
* Art. 104 n.º 3: with the authorization, a) to c) are checked against their total; d) never compensates.
* Art. 118 n.º 4: efficacy depends on the remittance having been made; the 10 days of n.º 3 are a
  separate duty, so a late remittance still makes the contract effective
  (`remessa_tardia_ainda_eficaz`). The 10 days, and the 30 of art. 131 n.º 2, are consecutive days,
  by the Código Civil, art. 279, and an end on a Sunday or holiday passes to the next working day
  (`fimDoPrazo`). The counting rule is not stated. The other reading: working days, by the Código do
  Procedimento Administrativo, art. 87.
* Art. 164 n.º 3: each retention is the amount due plus arrears, capped by the limit; the rest is carried.
* Art. 140: only for scholarship holders "deslocados" without a residence place; dates before 2023-01-01 give no
  amount under this article.

## Year-on-year comparisons (other budgets read from the DB in this session)
* Lease instalments: 32 638 000 € (Lei 12/2022 art. 134), 32 624 000 € (2023), 13 244 000 € (Lei 82/2023 art. 103)
  (`locacao_por_ano`).
* Chapter 60 / 70 balances: the account closes 7 days after the payment deadline in 2022, 2023 and 2024; chapter 70
  pays one day before chapter 60 in 2022 and 2023, three days before in 2024 (`saldos_por_ano`).
* Regional guarantees: 12 % of 2020 debt (Lei 12/2022 art. 137 n.º 8) vs 10 % of 2021 debt (`regiao_2023_mais_estrita`
  for equal debt).
* IHRU borrowing: 50 000 000 € (Lei 12/2022 art. 142), 85 000 000 € for 2023-2026, 500 000 000 € for 2024-2030
  (Lei 82/2023 art. 112); capital-use period five years vs three in Lei 73/2013 art. 51 n.º 10.
* Firefighters' reference budget: 29 713 284,60 € (2022), 31 704 074,67 € (2023), 33 246 476,23 € (2024), strictly
  increasing (`orcamento_referencia_crescente`).
* Citizen shops: 6 000 000 € a year in 2022, 2023 and 2024.

## Notes (not findings)
* Art. 164 n.º 2 still counts workers "a 1 de janeiro de 2022", the same date as Lei 12/2022 art. 218 n.º 2 for
  2022; carried text, the rule is computable either way.
* Art. 111: an 85 000 000 € ceiling for 2023-2026 "concorre" for art. 110's annual 2023 ceiling; only the drawings
  of 2023 can matter there. Not modelled beyond the IHRU ceiling.
* Art. 130 drops the 2022 floor / 5,43 % band (Lei 12/2022 art. 163 n.º 3) and the "Em 2022" limitation.
* Art. 104 n.º 1 "sem prejuízo do disposto no n.º 4 e no n.º 5": n.º 4 contains no deadline; harmless.

## Findings
None.

## Left out
Art. 104 n.os 6, 7 (quarterly reporting); 105 n.os 2, 7, 9, 10 (competences); 106 n.os 5, 7, 9 (procedure,
reporting; n.º 9 counts under a limit set elsewhere); 111 n.º 2; 117 n.os 1 to 3 (authorizations); 130 n.os 1, 3;
134 n.º 2; 140 n.º 2; 149 n.º 2; 151 n.os 3, 6, 7 beyond the triennium; 160 n.os 1, 3 (tasks for 2023).
-/

namespace Law.Acts.Lei_24_D_2022.P033

open Law
open Law.Prazos (calendario ccEnd)

/-- The last of `dias` consecutive days after `inicio`; an end on a Sunday or holiday passes to the
next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-! ## Art. 103 — lease instalments -/

/-- Source: Lei 24-D/2022 [decreto] art. 103 (vigor 1900-01-01). Lease instalments paid in 2023 ≤ 32 624 000 €. -/
def limiteLocacao : Cents := 32624000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 103 (vigor 1900-01-01). The instalments are within the authorization. -/
def locacaoAdmissivel (encargos : Cents) : Bool := decide (encargos ≤ limiteLocacao)

/-- Source: Lei 12/2022 [corpo] art. 134 (vigor 1900-01-01). 2022 lease-instalment ceiling. -/
def limiteLocacao2022 : Cents := 32638000 * euro

/-- Source: Lei 82/2023 [decreto] art. 103 (vigor 1900-01-01). 2024 lease-instalment ceiling. -/
def limiteLocacao2024 : Cents := 13244000 * euro

theorem locacao_por_ano :
    limiteLocacao2022 - limiteLocacao = 14000 * euro ∧
    limiteLocacao - limiteLocacao2024 = 19380000 * euro := by decide

/-! ## Art. 104 — Treasury advances of EU funds -/

/-- Outstanding non-refundable advances, by line of art. 104 n.º 2 (including those not regularised up to 2022). -/
structure Antecipacoes where
  feder : Cents      -- a) FEDER, FSE, FC, FEAC, NGEU, initiatives
  feader : Cents     -- b) FEADER, FEAGA, FEAMP, FEAMPA
  fami : Cents       -- c) FAMI, FSI
  reembolsos : Cents -- d) PT 2020 incentive systems, refundable component
  dividaBenef : Cents -- n.º 4: part of a) advancing amounts owed by beneficiaries

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.º 2 (vigor 1900-01-01). Ceilings a) to d): 3 000 000 000, 1 350 000 000, 35 000 000, 300 000 000 €. -/
def limitesAntecipacao : Cents × Cents × Cents × Cents :=
  (3000000000 * euro, 1350000000 * euro, 35000000 * euro, 300000000 * euro)

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.º 4 (vigor 1900-01-01). Sub-ceiling within a) for advances of beneficiaries' debts: 801 000 000 €. -/
def limiteDividaBenef : Cents := 801000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.os 2, 3, 4 (vigor 1900-01-01). Advances are within the ceilings: a) to c)
each, or in total when the compensation is authorized; d) only for CIC Deliberation 8/2019 candidacies; the n.º 4
part only if recovery is viable and under way, indispensable, and counts within a). -/
def antecipacoesAdmissiveis (x : Antecipacoes) (compensacaoAutorizada deliberacao8_2019 : Bool)
    (recuperacaoViavelEmCurso imprescindivel : Bool) : Bool :=
  let (la, lb, lc, ld) := limitesAntecipacao
  let abc := if compensacaoAutorizada then decide (x.feder + x.feader + x.fami ≤ la + lb + lc)
             else decide (x.feder ≤ la) && decide (x.feader ≤ lb) && decide (x.fami ≤ lc)
  let d := decide (x.reembolsos ≤ ld) && (deliberacao8_2019 || decide (x.reembolsos = 0))
  let n4 := decide (x.dividaBenef ≤ x.feder) && decide (x.dividaBenef ≤ limiteDividaBenef) &&
            ((recuperacaoViavelEmCurso && imprescindivel) || decide (x.dividaBenef = 0))
  abc && d && n4

/-- Compensation can admit a FEDER line above its own 3 000 000 000 € ceiling when b) and c) are unused. -/
theorem compensacao_admite_excesso :
    antecipacoesAdmissiveis ⟨3385000000 * euro, 0, 0, 0, 0⟩ true false false false = true ∧
    antecipacoesAdmissiveis ⟨3385000000 * euro, 0, 0, 0, 0⟩ false false false false = false := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.º 1 (vigor 1900-01-01). Outer deadline: end of the 2024 budget year. -/
def fimExercicio2024 : Date := ⟨2024, 12, 31⟩

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.os 1, 5 (vigor 1900-01-01). Regularisation deadline: on EU reimbursement
(or recovery from the beneficiary), or end 2024, whichever first. -/
def prazoRegularizacao104 (reembolsoUE : Option Date) : Date :=
  match reembolsoUE with
  | some r => if r ≤ fimExercicio2024 then r else fimExercicio2024
  | none => fimExercicio2024

theorem prazo104_nunca_depois_2024 (r : Option Date) : prazoRegularizacao104 r ≤ fimExercicio2024 := by
  unfold prazoRegularizacao104
  cases r with
  | none => exact Nat.le_refl _
  | some r =>
    by_cases h : r ≤ fimExercicio2024
    · simp [h]
    · simp [h]; exact Nat.le_refl _

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.º 8 (vigor 1900-01-01). IFAP public-storage purchases: up to 15 000 000 €. -/
def ifapAdmissivel (montante : Cents) : Bool := decide (montante ≤ 15000000 * euro)

/-- Source: Lei 24-D/2022 [decreto] art. 104 n.º 9 (vigor 1900-01-01). IFAP operations: by the end of the year they
refer to if advanced under this law, by the end of 2024 if chargeable to EU funds. -/
def prazoIfap (anoEconomico : Nat) (porContaFundosEuropeus : Bool) : Date :=
  if porContaFundosEuropeus then ⟨2024, 12, 31⟩ else ⟨anoEconomico, 12, 31⟩

/-! ## Art. 105 — treasury unity -/

inductive Entidade105 where
  | servicoIntegrado | sfa | igfss | ensinoSuperior | epnf | outra
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 105 n.os 1, 3, 4, 5 (vigor 1900-01-01). Bound by treasury unity: integrated
services and autonomous funds (n.º 1), higher education and non-financial public companies (n.º 4), except IGFSS
(n.º 3 a)), entities excepted by statute (n.º 3 b)) and those dispensed by the Government (n.º 5). -/
def sujeitoUnidade (e : Entidade105) (excecaoLegal dispensado : Bool) : Bool :=
  let abrangida := match e with
    | .servicoIntegrado | .sfa | .ensinoSuperior | .epnf => true
    | .igfss | .outra => false
  abrangida && !excecaoLegal && !dispensado

/-- Source: Lei 24-D/2022 [decreto] art. 105 n.º 6 (vigor 1900-01-01). Income on holdings kept outside the treasury in
breach, or under a dispensation, is general State revenue of the current year. -/
def rendimentoParaEstado (emIncumprimento dispensado : Bool) : Bool := emIncumprimento || dispensado

theorem dispensa_nao_retem_rendimento : rendimentoParaEstado false true = true := rfl

/-- Source: Lei 24-D/2022 [decreto] art. 105 n.º 8 a), b) (vigor 1900-01-01). Sanctions within bounds: extra cativação
≤ 5 % of goods-and-services appropriation; monthly retention ≤ one twelfth of the appropriation net of staff costs. -/
def sancoesDentroLimites (cativacao dotacaoBensServicos retencaoMensal dotacaoSemPessoal : Cents) : Bool :=
  decide (cativacao * cem ≤ dotacaoBensServicos * 5000) && decide (12 * retencaoMensal ≤ dotacaoSemPessoal)

/-- Source: Lei 24-D/2022 [decreto] art. 105 n.º 8 b) (vigor 1900-01-01). Retention starts in the second month after
DGO verifies the breach (year, month). -/
def mesInicioRetencao (y m : Nat) : Nat × Nat := if m + 2 > 12 then (y + 1, m + 2 - 12) else (y, m + 2)

theorem retencao_novembro_passa_ano (y : Nat) : mesInicioRetencao y 11 = (y + 1, 1) := by
  simp [mesInicioRetencao]

/-! ## Art. 106 — guarantees -/

/-- State guarantees and others granted in 2023, by line of art. 106. -/
structure Garantias2023 where
  geral : Cents          -- n.º 1
  exportacao : Cents     -- n.º 2
  contragarantia : Cents -- n.º 3
  outrasPessoas : Cents  -- n.º 4
  igfss : Cents          -- n.º 6
  sofid : Cents          -- n.º 10

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.os 1, 2, 3, 4, 6, 10 (vigor 1900-01-01). Each ceiling: 3 500 000 000,
1 250 000 000, 350 000 000, 1 000 000 000, 48 500 000 and 15 000 000 €; n.os 2, 3 are on top of n.º 1. -/
def garantiasAdmissiveis (g : Garantias2023) : Bool :=
  decide (g.geral ≤ 3500000000 * euro) && decide (g.exportacao ≤ 1250000000 * euro) &&
  decide (g.contragarantia ≤ 350000000 * euro) && decide (g.outrasPessoas ≤ 1000000000 * euro) &&
  decide (g.igfss ≤ 48500000 * euro) && decide (g.sofid ≤ 15000000 * euro)

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.os 1, 2, 3 (vigor 1900-01-01). Combined State ceiling of n.os 1 to 3. -/
def tetoEstadoN1a3 : Cents := 3500000000 * euro + 1250000000 * euro + 350000000 * euro

theorem teto_n1a3 : tetoEstadoN1a3 = 5100000000 * euro := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 106 n.º 8 (vigor 1900-01-01). Guarantee per region ≤ 10 % of its 2021 total debt. -/
def garantiaRegiaoAdmissivel (garantia dividaTotal2021 : Cents) : Bool :=
  decide (garantia * cem ≤ dividaTotal2021 * 10000)

/-- Source: Lei 12/2022 [corpo] art. 137 n.º 8 (vigor 1900-01-01). 2022: guarantee per region ≤ 12 % of 2020 total debt. -/
def garantiaRegiaoAdmissivel2022 (garantia dividaTotal2020 : Cents) : Bool :=
  decide (garantia * cem ≤ dividaTotal2020 * 12000)

/-- For the same debt base, every guarantee allowed in 2023 was allowed in 2022, but not conversely. -/
theorem regiao_2023_mais_estrita (g d : Cents) (hd : 0 ≤ d) :
    garantiaRegiaoAdmissivel g d = true → garantiaRegiaoAdmissivel2022 g d = true := by
  unfold garantiaRegiaoAdmissivel garantiaRegiaoAdmissivel2022 cem Cents Rate at *
  simp only [decide_eq_true_eq]; intro h; omega

theorem regiao_2022_admite_11pct :
    garantiaRegiaoAdmissivel2022 11 100 = true ∧ garantiaRegiaoAdmissivel 11 100 = false := by decide

/-! ## Arts. 107, 108 — chapter 60 and 70 balances -/

/-- Deadlines of a balances article: obligation constituted by, payment by, account closed by. -/
structure PrazosSaldos where
  obrigacao : Date
  pagamento : Date
  encerramento : Date
  deriving DecidableEq, Repr

/-- Source: Lei 24-D/2022 [decreto] art. 107 n.os 1, 2 (vigor 1900-01-01). Chapter 60: 2023-12-31, 2024-02-15, 2024-02-22. -/
def cap60 : PrazosSaldos := ⟨⟨2023, 12, 31⟩, ⟨2024, 2, 15⟩, ⟨2024, 2, 22⟩⟩

/-- Source: Lei 24-D/2022 [decreto] art. 108 n.os 1, 2 (vigor 1900-01-01). Chapter 70: 2023-12-31, 2024-02-14, 2024-02-21. -/
def cap70 : PrazosSaldos := ⟨⟨2023, 12, 31⟩, ⟨2024, 2, 14⟩, ⟨2024, 2, 21⟩⟩

/-- Source: Lei 24-D/2022 [decreto] art. 107 n.º 1 (vigor 1900-01-01); same test in art. 108 n.º 1. A balance may pay an
expense: obligation by the deadline with the amount known or estimable then, and payment by the payment deadline. -/
def saldoUtilizavel (p : PrazosSaldos) (constituicao pagamento : Date) (quantiaConhecidaOuEstimavel : Bool) : Bool :=
  decide (constituicao ≤ p.obrigacao) && quantiaConhecidaOuEstimavel && decide (pagamento ≤ p.pagamento)

/-- Source: Lei 12/2022 [corpo] art. 138 n.os 1, 2 (vigor 1900-01-01). 2022 chapter 60 deadlines. -/
def cap60_2022 : PrazosSaldos := ⟨⟨2022, 12, 31⟩, ⟨2023, 2, 15⟩, ⟨2023, 2, 22⟩⟩

/-- Source: Lei 12/2022 [corpo] art. 139 n.os 1, 2 (vigor 1900-01-01). 2022 chapter 70 deadlines. -/
def cap70_2022 : PrazosSaldos := ⟨⟨2022, 12, 31⟩, ⟨2023, 2, 14⟩, ⟨2023, 2, 21⟩⟩

/-- Source: Lei 82/2023 [decreto] art. 108 n.os 1, 2 (vigor 1900-01-01). 2024 chapter 60 deadlines. -/
def cap60_2024 : PrazosSaldos := ⟨⟨2024, 12, 31⟩, ⟨2025, 2, 17⟩, ⟨2025, 2, 24⟩⟩

/-- Source: Lei 82/2023 [decreto] art. 109 n.os 1, 2 (vigor 1900-01-01). 2024 chapter 70 deadlines. -/
def cap70_2024 : PrazosSaldos := ⟨⟨2024, 12, 31⟩, ⟨2025, 2, 14⟩, ⟨2025, 2, 21⟩⟩

theorem saldos_por_ano :
    -- account closes 7 days after the payment deadline, all years, both chapters
    (∀ p ∈ [cap60_2022, cap70_2022, cap60, cap70, cap60_2024, cap70_2024],
      p.pagamento.addDays 7 = p.encerramento) ∧
    -- chapter 70 pays one day earlier in 2022 and 2023, three days earlier in 2024
    cap70_2022.pagamento.addDays 1 = cap60_2022.pagamento ∧
    cap70.pagamento.addDays 1 = cap60.pagamento ∧
    cap70_2024.pagamento.addDays 3 = cap60_2024.pagamento := by decide +kernel

/-! ## Arts. 110, 111, 113, 114, 115, 117 — borrowing -/

/-- Source: Lei 24-D/2022 [decreto] art. 110 n.os 1, 4 (vigor 1900-01-01). Net direct borrowing cap: 16 000 000 000 €
plus the advance financing allowed by law. -/
def limiteEndividamento (antecipacao : Cents) : Cents := 16000000000 * euro + antecipacao

/-- Source: Lei 24-D/2022 [decreto] art. 117 n.º 4 (vigor 1900-01-01). Extra net borrowing for secondary-market and
derivative operations: 1 000 000 000 €, on top of art. 110 n.º 1. -/
def acrescimoGestao : Cents := 1000000000 * euro

/-- Source: Lei 24-D/2022 [decreto] art. 110 n.º 1 (vigor 1900-01-01); art. 117 n.º 4. Increase of net borrowing is admissible. -/
def endividamentoAdmissivel (aumentoGeral aumentoGestao antecipacao : Cents) : Bool :=
  decide (aumentoGestao ≤ acrescimoGestao) && decide (aumentoGeral ≤ limiteEndividamento antecipacao)

/-- Source: Lei 24-D/2022 [decreto] art. 111 n.º 1 (vigor 1900-01-01). IHRU loans 2023-2026: ≤ 85 000 000 € in all. -/
def ihruAdmissivel (emprestimos2023a2026 : Cents) : Bool := decide (emprestimos2023a2026 ≤ 85000000 * euro)

/-- Source: Lei 73/2013 [corpo] art. 51 n.º 10 (vigor 2024-01-01). General maximum capital-use period: three years. -/
def prazoUtilizacaoGeral : Nat := 3

/-- Source: Lei 24-D/2022 [decreto] art. 111 n.º 3 (vigor 1900-01-01). For the IHRU loans the capital-use period is five years. -/
def prazoUtilizacao (emprestimoIhruN1 : Bool) : Nat := if emprestimoIhruN1 then 5 else prazoUtilizacaoGeral

/-- Source: Lei 12/2022 [corpo] art. 142 n.º 1 (vigor 1900-01-01). 2022 IHRU borrowing ceiling. -/
def ihru2022 : Cents := 50000000 * euro

/-- Source: Lei 82/2023 [decreto] art. 112 n.º 1 (vigor 1900-01-01). IHRU ceiling for 2024-2030. -/
def ihru2024a2030 : Cents := 500000000 * euro

theorem ihru_por_ano : ihru2022 < 85000000 * euro ∧ 85000000 * euro < ihru2024a2030 ∧
    prazoUtilizacao true - prazoUtilizacao false = 2 := by decide

/-- Source: Lei 24-D/2022 [decreto] art. 113 n.os 1, 2 (vigor 1900-01-01). Gross issuance ceiling: arts. 110 and 117
increases + amortisations of the year (FRDP privatisation-funded ones excluded) + other debt-reducing operations. -/
def tetoEmissao (antecipacao amortizacoes amortizacoesFRDP outrasReducoes : Cents) : Cents :=
  limiteEndividamento antecipacao + acrescimoGestao + (amortizacoes - amortizacoesFRDP) + outrasReducoes

/-- Source: Lei 24-D/2022 [decreto] art. 113 n.os 1, 3 (vigor 1900-01-01). Issuance admissible: net proceeds within
the ceiling and term ≤ 50 years. -/
def emissaoAdmissivel (produtoLiquido antecipacao amort amortFRDP outras : Cents) (prazoAnos : Nat) : Bool :=
  decide (produtoLiquido ≤ tetoEmissao antecipacao amort amortFRDP outras) && decide (prazoAnos ≤ 50)

theorem frdp_reduz_teto (a m f o : Cents) (hf : 0 < f) : tetoEmissao a m f o < tetoEmissao a m 0 o := by
  unfold tetoEmissao Cents at *; omega

/-- Source: Lei 24-D/2022 [decreto] art. 114 n.os 1, 2 (vigor 1900-01-01). Unhedged FX exposure ≤ 15 % of direct State debt. -/
def exposicaoCambialAdmissivel (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (exposicaoNaoCoberta * cem ≤ dividaDireta * 15000)

/-- Source: Lei 24-D/2022 [decreto] art. 115 (vigor 1900-01-01). Outstanding floating debt ≤ 25 000 000 000 € at every moment. -/
def flutuanteAdmissivel (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ 25000000000 * euro)

/-! ## Art. 118 — World Youth Day 2023 contracts -/

/-- Source: Lei 24-D/2022 [decreto] art. 118 n.º 1 (vigor 1900-01-01). Direct award allowed for a WYD 2023 contract
below the threshold of art. 474 n.º 3 or 4 CCP applicable to it. -/
def ajusteDiretoJMJ (destinadoJMJ : Bool) (valor limiarCCP : Cents) : Bool :=
  destinadoJMJ && decide (valor < limiarCCP)

/-- Source: Lei 24-D/2022 [decreto] art. 118 n.º 3 (vigor 1900-01-01). Remittance to the Court of Auditors within 10 days of signature. -/
def prazoRemessa (celebracao : Date) : Date := fimDoPrazo celebracao 10

/-- Signed on Thursday, 2 March 2023: the 10th day is a Sunday, and the period ends on Monday. -/
example : prazoRemessa ⟨2023, 3, 2⟩ = ⟨2023, 3, 13⟩ := by decide +kernel

/-- Source: Lei 24-D/2022 [decreto] art. 118 n.º 3 (vigor 1900-01-01). The duty to remit was met on time. -/
def remessaTempestiva (celebracao remessa : Date) : Bool := decide (remessa ≤ prazoRemessa celebracao)

/-- Source: Lei 24-D/2022 [decreto] art. 118 n.º 4 (vigor 1900-01-01). The contract is effective (including for payment)
once remitted, written or not. -/
def contratoEficaz (remessa : Option Date) : Bool := remessa.isSome

theorem remessa_tardia_ainda_eficaz :
    remessaTempestiva ⟨2023, 3, 1⟩ ⟨2023, 3, 20⟩ = false ∧ contratoEficaz (some ⟨2023, 3, 20⟩) = true := by
  decide +kernel

/-- Source: Lei 24-D/2022 [decreto] art. 118 n.os 5, 6 (vigor 1900-01-01). Charges and loans of WYD contracts do not count
towards the municipal debt limit of art. 52 Lei 73/2013. -/
def contaLimiteDivida (encargoContratoJMJ : Bool) : Bool := !encargoContratoJMJ

/-! ## Art. 130 — civil protection and firefighters -/

/-- Source: Lei 24-D/2022 [decreto] art. 130 n.º 2 (vigor 1900-01-01). 2023 reference budget of art. 4 n.º 2 Lei 94/2015. -/
def orcamentoReferencia : Cents := 3170407467

/-- Source: Lei 24-D/2022 [decreto] art. 130 n.º 4 (vigor 1900-01-01). AHB groupings receive 125 % of the formula result (10⁻⁵ cent). -/
def financiamentoAgrupamento (resultadoFormula : Cents) : Int := scaled resultadoFormula 125000

/-- Source: Lei 12/2022 [corpo] art. 163 n.º 2 (vigor 1900-01-01). 2022 reference budget. -/
def orcamentoReferencia2022 : Cents := 2971328460

/-- Source: Lei 82/2023 [decreto] art. 119 n.º 2 (vigor 1900-01-01). 2024 reference budget. -/
def orcamentoReferencia2024 : Cents := 3324647623

theorem orcamento_referencia_crescente :
    orcamentoReferencia2022 < orcamentoReferencia ∧ orcamentoReferencia < orcamentoReferencia2024 ∧
    orcamentoReferencia - orcamentoReferencia2022 = 199079007 := by decide

/-! ## Art. 131 — judicial deposits -/

/-- Source: Lei 24-D/2022 [decreto] art. 131 n.º 1 (vigor 1900-01-01). A CGD deposit existing on 2004-01-01 and not yet
transferred to IGFEJ is transferred at once, without court order. -/
def transferenciaImediata (existiaEm2004_01_01 jaTransferido : Bool) : Bool := existiaEm2004_01_01 && !jaTransferido

/-- Source: Lei 24-D/2022 [decreto] art. 131 n.º 2 (vigor 1900-01-01). After notification, CGD transfers within 30 days. -/
def prazoTransferencia (notificacao : Date) : Date := fimDoPrazo notificacao 30

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : prazoTransferencia ⟨2023, 6, 2⟩ = ⟨2023, 7, 3⟩ := by decide +kernel

/-- Source: Lei 24-D/2022 [decreto] art. 131 n.º 3 (vigor 1900-01-01). Deposits of eliminated case files are forfeited
to IGFEJ when eliminated after the conservation period. -/
def perdidoFavorIGFEJ (processoEliminado aposPrazoConservacao : Bool) : Bool := processoEliminado && aposPrazoConservacao

/-! ## Art. 132 — court costs -/

/-- Source: Lei 24-D/2022 [decreto] art. 132 (vigor 1900-01-01). In 2023 the court-costs value in force in 2022 applies,
whatever the automatic update of art. 5 n.º 2 RCP would give. -/
def ucAplicavel2023 (uc2022 _ucAtualizacaoAutomatica : Cents) : Cents := uc2022

theorem uc_ignora_atualizacao (a b c : Cents) : ucAplicavel2023 a b = ucAplicavel2023 a c := rfl

/-! ## Art. 134 — citizen shops -/

/-- Source: Lei 24-D/2022 [decreto] art. 134 n.º 1 (vigor 1900-01-01). Yearly reimbursements to municipalities ≤ 6 000 000 €. -/
def lojasAdmissivel (reembolsosAno : Cents) : Bool := decide (reembolsosAno ≤ 6000000 * euro)

/-- Source: Lei 24-D/2022 [decreto] art. 134 n.º 3 (vigor 1900-01-01). A protocol needs the DGTF parecer only if the
reimbursed expenses include a space-use price component. -/
def exigeParecerDGTF (componenteEspaco : Bool) : Bool := componenteEspaco

/-! ## Art. 140 — housing supplement for students -/

/-- Source: Lei 24-D/2022 [decreto] art. 140 n.º 1 (vigor 1900-01-01). Monthly supplement (10⁻⁵ cent): rent actually paid
and receipted, up to 55 % of the IAS, from 2023-01-01, for displaced scholarship holders without a residence place. -/
def complementoAlojamento (mes : Date) (bolseiroDeslocado semResidencia : Bool) (pago ias : Cents) : Int :=
  if decide (⟨2023, 1, 1⟩ ≤ mes) && bolseiroDeslocado && semResidencia then
    min (scaled pago cem) (scaled ias 55000)
  else 0

theorem complemento_teto (m : Date) (b s : Bool) (p i : Cents) (hi : 0 ≤ i) :
    complementoAlojamento m b s p i ≤ scaled i 55000 := by
  unfold complementoAlojamento; split
  · exact Int.min_le_right _ _
  · unfold scaled Cents Rate at *; omega

/-! ## Art. 149 — Programa Escolhas -/

/-- Source: Lei 24-D/2022 [decreto] art. 149 n.º 1 (vigor 1900-01-01). 2023 allocation ≤ 103,7 % of the 2022 budget. -/
def escolhasAdmissivel (dotacao2023 orcamento2022 : Cents) : Bool :=
  decide (dotacao2023 * cem ≤ orcamento2022 * 103700)

/-! ## Art. 151 — health contracts-programme -/

/-- Source: Lei 24-D/2022 [decreto] art. 151 n.os 1, 2, 4, 6 (vigor 1900-01-01). Contracts-programme may carry charges
for at most a triennium (three years). -/
def encargosAdmissiveis (anos : Nat) : Bool := decide (anos ≤ 3)

/-- Source: Lei 24-D/2022 [decreto] art. 151 n.º 5 (vigor 1900-01-01). Maximum SPMS advance before approval (10⁻⁵ cent):
25 % of the last approved year and 25 % of the budgeted amount, whichever lower. -/
def adiantamentoMaximo (valorUltimoAno orcamentado : Cents) : Int :=
  min (scaled valorUltimoAno 25000) (scaled orcamentado 25000)

/-- Source: Lei 24-D/2022 [decreto] art. 151 n.º 5 (vigor 1900-01-01). Advance admissible: within the maximum, paid only
in months 1 to 3, each monthly payment at most one twelfth of the budgeted amount. -/
def adiantamentoAdmissivel (pagamentos : List (Nat × Cents)) (valorUltimoAno orcamentado : Cents) : Bool :=
  decide (scaled (pagamentos.map (·.2)).sum cem ≤ adiantamentoMaximo valorUltimoAno orcamentado) &&
  pagamentos.all (fun p => decide (1 ≤ p.1 ∧ p.1 ≤ 3) && decide (12 * p.2 ≤ orcamentado))

/-- Three full twelfths are exactly the 25 % of the budget: the twelfth rule and the 25 % budget cap coincide. -/
theorem tres_duodecimos_25pct (o : Cents) : scaled (3 * o) 100000 = 12 * scaled o 25000 := by
  simp only [scaled]; omega

/-! ## Art. 160 — cow-milk-protein allergy -/

/-- Source: Lei 24-D/2022 [decreto] art. 160 n.º 2 (vigor 1900-01-01). SNS covers 100 % of milks, infant formulas and
the anti-allergy vaccine for a child with CMPA, when justified by medical indication. -/
def comparticipacaoAPLV (criancaComAPLV indicacaoMedica : Bool) : Rate :=
  if criancaComAPLV && indicacaoMedica then cem else 0

/-! ## Art. 164 — local authorities' payment to the SNS -/

/-- Source: Lei 24-D/2022 [decreto] art. 164 n.os 1, 2, 4 (vigor 1900-01-01). Amount due (10⁻⁵ cent): workers registered at
DGAL on 2022-01-01 (excluding those under DL 21/2019, 22/2019, 23/2019 transfers) × 31,22 % of the SNS per-capita cost. -/
def montanteSNS (trabalhadores excluidosN4 : Nat) (custoPerCapita : Cents) : Int :=
  scaled (((trabalhadores - excluidosN4 : Nat) : Int) * custoPerCapita) 31220

/-- Source: Lei 24-D/2022 [decreto] art. 164 n.º 3 (vigor 1900-01-01). Retention of State transfers: due plus arrears,
up to the art. 39 Lei 73/2013 limit; returns (retained, carried over). -/
def retencaoSNS (devido emDivida limite : Int) : Int × Int :=
  let total := devido + emDivida
  let r := max 0 (min total limite)
  (r, total - r)

theorem retencao_conserva (d e l : Int) (hl : 0 ≤ l) :
    (retencaoSNS d e l).1 ≤ l ∧ (retencaoSNS d e l).1 + (retencaoSNS d e l).2 = d + e := by
  simp only [retencaoSNS]; omega

end Law.Acts.Lei_24_D_2022.P033
