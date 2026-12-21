import Law.Common

/-!
# DL 25/2017 (execution of the 2017 State Budget), batch 020: arts. 48 to 103

Published 2017-03-03 (DR n.º 45/2017, Série I); art. 136: in force the day after publication (`entradaEmVigor`).

## Articles formalized
* 48 (MNE revenue: consignment n.os 1-3; consular revenue used locally n.º 4; exchange-loss tests > 50 % n.os 5-6).
* 55 (SNS overtime: from 2017-04-01 art. 73 Lei 82-B/2014 rate plus 50 % of the gap to the DL 62/79 table; from
  2017-12-01 the DL 62/79 table; hours cap vs homologous quarter; ≥ 35 % cut in service purchases; nullity).
* 58 n.os 3-5 (payroll processing by the school where the worker serves; part-time cleaning contracts within the
  chapter 03 amount, also for municipalities).
* 64 (two-year extension of notaries' licences lapsing in 2017, requested in 2017, retroactive).
* 67 (FSM 2016: CCDR data by 2017-03-31; deduction of the unspent difference in 2017).
* 68 (FSM 2017: statements at end of June and December; CCDR report 60 days after receipt).
* 70 (passage-rights fee: company communication by 2017-03-31, update by year end, dispensation; DGAL by 2017-04-30).
* 71 n.º 2 (interest reduction ≥ 50 % of the spread between default rate and marginal cost of debt).
* 73 (encargos payable by 2018-01-05; payment means by 2017-12-31; revenue collection up to 2018-01-05).
* 79 (IGFSS credit lines up to 260 000 000 €, amortized by the end of the budget year).
* 80 (direct award up to the EU thresholds; extra medical acts deemed awarded below 12 500 €).
* 84 (IGCP prior review: > 500 000 € per operation or > 1 250 000 € cumulative in the year).
* 85, 86 (DGTF quarterly / DGO monthly reports by day 10).
* 88 (IFAP Treasury operations up to 15 000 000 €).
* 90 (treasury unity: quarterly register, sanctions ≤ 5 % cativação and ≤ 1/12 retention, 2017 exemptions, revenue
  delivery by end of next month, requests by 2017-04-28, reporting despite exemption).
* 91 («Tesouro Português» card mandatory for electronic / credit-card payments; IGCP one-month deadline).
* 95, 96, 97, 98, 100, 101 (reporting deadlines; art. 97 25 % retention, 100 % or 90 % restitution).
* 103 (disability information: 60 days after entry into force; execution by 2018-02-28).

## Triaged
None.

## Modelling choices and readings
* Money in cents, rates in milli-percent, compared by cross-multiplication (nothing rounded).
* Judgment facts, authorizations and values set elsewhere (art. 73 Lei 82-B/2014 percentages, DL 62/79 table, EU
  thresholds, default interest rate, chapter 03 amounts, OE law entry-into-force date) are inputs.
* "dias" (art. 68 n.º 2, 100 n.os 4-5, 103) counted as calendar days; "no prazo máximo de um mês" (91 n.º 4) as the same
  day of the next month, clamped to the month's last day.
* 48 n.os 5/6: "perda ... superior a 50 %" is strict. N.º 5 measures the loss against revenue collected, n.º 6 against
  revenue that would be collected; with the same loss L and collected revenue R, n.º 6 holds iff L > R while n.º 5 holds
  iff 2L > R (`perda6_iff`, `perda5_mais_facil`). Different situations (non-BdP vs BdP rates), so a note.
* 48 n.º 4 cites "alínea c) do n.º 2 do artigo 16.º", but art. 16 n.º 2 (read) has no alíneas; the consular rule is
  art. 17 n.º 2 c) (read), which in turn cites "n.os 4 e 5 do artigo 47.º" while the consular rules are in art. 48.
  The sectoral approval requirement is stated in 48 n.º 4 itself, so nothing is lost: note.
* 55: art. 55 is in its 2017-06-06 version but n.º 1 applies "A partir de 1 de abril de 2017". Before that date the
  article sets no rate (`none`). The phased rate is kept exact in half milli-percent units (`acrescimo55x2`).
* 64: "por mais dois anos" = same day and month two years later (2017 is not a leap year, so no 29 February issue).
* 68: the year is 2017 (epigraph «Fundo Social Municipal de 2017»).
* 71 n.º 2: the reduced default rate may not exceed `mora − (mora − custo)/2` when mora > custo; when the default rate
  does not exceed the marginal cost there is nothing to reduce. Compared with DL 33/2018 art. 82 n.º 2 (read: 30 % of
  the interest accrued at 2017-06-30): `reducao_2017_vs_2018`.
* 79 n.º 3 "final do exercício orçamental" = 2017-12-31.
* 80 n.º 1 "até aos limiares comunitários" read as value ≤ threshold.
* 84 n.º 2: the operation that makes the year's cumulative borrowing exceed 1 250 000 € (and every later one).
* 100 n.º 7 lets DGO and DGAL request additional information from "entidades constantes do n.º 4", which lists only
  freguesias; the full list is in n.º 3. Possibly intended, so recorded as a note; `podeSolicitar100` follows the
  literal text.

## Findings
* Art. 97 n.º 3: «até ao dia 15 do mês a que se refere o número anterior». Only the wrong reference
  is claimed: n.º 2 (the ACSS circular on content and format) has no month. That ACSS has no
  deadline to send the information to DGO is not claimed: the only month of the article is that of
  n.º 1, «do mês seguinte ao qual a informação se reporta», and art. 95 n.º 3 says it for the
  parallel case, «até ao dia 15 do mês referido no n.º 1» (`prazo97n3`). `prazo97n3_leituras` only
  shows what the reference to the letter would change.

## Left out
48 n.º 2 internal FRI accounting beyond the destination; 55 n.os 5-6 (monitoring and monthly reporting, no condition);
58 n.os 1, 2, 6 (allocation and competence); 70 n.os 4-5 (regulators' evaluation, future legislation); 71 n.º 1
(portaria); 79 n.os 1, 4, 5; 80 n.os 4-5; 86 n.os 2-3 (despachos); 90 n.os 4, 7, 8, 11, 12; 91 n.os 2, 3, 5, 6;
96 n.os 5, 7; 98 n.º 2; 100 n.os 1, 2, 6, 8, 9; content of the reported information in arts. 95-101.
-/

namespace Law.Acts.DL_25_2017.P020

open Law

/-! ## Calendar helpers -/

/-- Month following (y, m). -/
def nextYM (y m : Nat) : Nat × Nat := if m ≥ 12 then (y + 1, 1) else (y, m + 1)

/-- Last day of month (y, m). -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Day `d` of the month after (y, m). -/
def dayOfNextMonth (y m d : Nat) : Date := let p := nextYM y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after (y, m). -/
def endOfNextMonth (y m : Nat) : Date := let p := nextYM y m; lastDay p.1 p.2

/-- Last month of quarter `q` (1..4). -/
def quarterEndMonth (q : Nat) : Nat := 3 * q

/-- Same day one month later, clamped to the end of that month. -/
def addOneMonth (t : Date) : Date :=
  let p := nextYM t.y t.m; ⟨p.1, p.2, min t.d (Date.daysInMonth p.1 p.2)⟩

/-- Source: DL 25/2017 [decreto] art. 136 (vigor 1900-01-01). In force the day after publication (2017-03-03). -/
def entradaEmVigor : Date := Date.addDays ⟨2017, 3, 3⟩ 1

/-! ## Article 48 -/

inductive Receita48
  | subarrendamentoPatrocinio   -- n.º 1
  | devolucaoImpostosFRI        -- n.º 2 (financed by FRI budget)
  | devolucaoImpostosOutra      -- n.º 2 not met
  | cofinanciamentoCooperacao   -- n.º 3
  | outra
  deriving DecidableEq, Repr

inductive Destino48
  | funcionamentoConservacaoImoveis  -- consigned to running costs and upkeep of State property abroad
  | receitaFRI
  | despesasRespetivas
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 48 n.os 1, 2 e 3 (vigor 1900-01-01). Destination of MNE external-service
revenue: sub-letting and sponsorship → running and upkeep costs; tax refunds on purchases financed by FRI → FRI
revenue; co-financing of cooperation → the respective expenditure. -/
def destino48 : Receita48 → Destino48
  | .subarrendamentoPatrocinio => .funcionamentoConservacaoImoveis
  | .devolucaoImpostosFRI => .receitaFRI
  | .cofinanciamentoCooperacao => .despesasRespetivas
  | _ => .semRegra

/-- Source: DL 25/2017 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Consular revenue may fund the posts in the
country of origin when repatriation is confirmed impossible on a regular basis for reasons outside the MNE; using
previous-year balances additionally needs the sectoral minister's approval. -/
def usoLocal4 (repatriacaoImpossivel motivoAlheio usaSaldos aprovacaoSetorial : Bool) : Bool :=
  repatriacaoImpossivel && motivoAlheio && (!usaSaldos || aprovacaoSetorial)

/-- "Perda substancial superior a 50 %" of `base`: strict, `2 · perda > base`. -/
def perdaSuperior50 (perda base : Cents) : Bool := decide (perda * 2 > base)

/-- Source: DL 25/2017 [decreto] art. 48 n.º 5 (vigor 1900-01-01). Exchange rates applied by external entities
outside BdP rules causing, for reasons outside the MNE, a loss above 50 % of the revenue collected: consular revenue
may fund the local posts. -/
def usoLocal5 (taxaExternaNaoBdP motivoAlheio : Bool) (perda arrecadada : Cents) : Bool :=
  taxaExternaNaoBdP && motivoAlheio && perdaSuperior50 perda arrecadada

/-- Source: DL 25/2017 [decreto] art. 48 n.º 6 (vigor 1900-01-01). Exceptionally, when BdP rates cause, for reasons
outside the MNE, a loss above 50 % of the revenue that would be collected, posts may apply the local rate. -/
def taxaLocal6 (taxaBdP motivoAlheio : Bool) (perda receitaHipotetica : Cents) : Bool :=
  taxaBdP && motivoAlheio && perdaSuperior50 perda receitaHipotetica

/-- With collected revenue `R` and loss `L`, the n.º 6 base is `R + L`; its test then means the loss exceeds what
was collected. -/
theorem perda6_iff (R L : Cents) : perdaSuperior50 L (R + L) = true ↔ L > R := by
  simp only [perdaSuperior50, decide_eq_true_eq, Cents]; omega

/-- A loss between half of and all of the collected revenue passes the n.º 5 test but not the n.º 6 test. -/
theorem perda5_mais_facil (R L : Cents) (h1 : L * 2 > R) (h2 : L ≤ R) :
    perdaSuperior50 L R = true ∧ perdaSuperior50 L (R + L) = false := by
  simp only [perdaSuperior50, decide_eq_true_eq, decide_eq_false_iff_not, Cents] at *; omega

/-- Exactly 50 % is not enough. -/
theorem perda_50_exato (R : Cents) : perdaSuperior50 R (2 * R) = false := by
  simp only [perdaSuperior50, decide_eq_false_iff_not, Cents]; omega

/-! ## Article 55 -/

/-- Source: DL 25/2017 [decreto] art. 55 n.os 1 e 2 (vigor 2017-06-06). Overtime supplement for SNS/SRS health
professionals, in half milli-percent units: from 2017-04-01 the art. 73 Lei 82-B/2014 percentage plus 50 % of the gap
to the DL 62/79 table; from 2017-12-01 the DL 62/79 percentage. Before 2017-04-01 the article sets nothing. -/
def acrescimo55x2 (t : Date) (pctA73 pctDL62 : Rate) : Option Int :=
  if t < ⟨2017, 4, 1⟩ then none
  else if t < ⟨2017, 12, 1⟩ then some (2 * pctA73 + (pctDL62 - pctA73))
  else some (2 * pctDL62)

/-- Between April and November the supplement lies between the two percentages. -/
theorem acrescimo55_intermedio (t : Date) (a d : Rate) (h1 : ¬ t < ⟨2017, 4, 1⟩) (h2 : t < ⟨2017, 12, 1⟩)
    (hle : a ≤ d) : ∃ v, acrescimo55x2 t a d = some v ∧ 2 * a ≤ v ∧ v ≤ 2 * d := by
  refine ⟨2 * a + (d - a), ?_, ?_, ?_⟩
  · simp [acrescimo55x2, h1, h2]
  all_goals (simp only [Rate] at *; omega)

/-- Source: DL 25/2017 [decreto] art. 55 n.º 3 (vigor 2017-06-06). Overtime hours plus contracted medical-service
hours may not exceed the homologous quarter, unless authorized by the health minister (finance informed). -/
def horas55Ok (horas homologo : Nat) (autorizado : Bool) : Bool := decide (horas ≤ homologo) || autorizado

/-- Source: DL 25/2017 [decreto] art. 55 n.º 4 (vigor 2017-06-06). SNS quarterly charges for purchased services of
health professionals must fall by at least 35 % against the homologous quarter (no exception). -/
def encargos55Ok (encargos homologo : Cents) : Bool := decide (encargos * 100 ≤ homologo * 65)

/-- Source: DL 25/2017 [decreto] art. 55 n.º 7 (vigor 2017-06-06). Acts in breach of the article are null. -/
def ato55Nulo (horasOk encargosOk : Bool) : Bool := !(horasOk && encargosOk)

/-! ## Article 58 -/

/-- Source: DL 25/2017 [decreto] art. 58 n.º 3 (vigor 1900-01-01). All allowances are processed by the service where
the worker serves when in internal mobility paid by origin (by agreement) or displaced in a public basic/secondary
school, provided the origin service is also such a school. -/
def processadoNoServicoExercicio (mobilidadePagaOrigem deslocadoEscola origemEscolaPublica : Bool) : Bool :=
  (mobilidadePagaOrigem || deslocadoEscola) && origemEscolaPublica

/-- Source: DL 25/2017 [decreto] art. 58 n.os 4 e 5 (vigor 1900-01-01). Part-time fixed-term contracts for
transitory cleaning needs, authorized by DGAE (n.º 4; same faculty for municipalities under execution or
inter-administrative contracts, n.º 5), within the chapter 03 amount for this purpose. -/
def contratoLimpezaPermitido (autorizado necessidadeTransitoria tempoParcialTermo : Bool)
    (encargosTotais montanteCap03 : Cents) : Bool :=
  autorizado && necessidadeTransitoria && tempoParcialTermo && decide (encargosTotais ≤ montanteCap03)

/-! ## Article 64 -/

/-- Source: DL 25/2017 [decreto] art. 64 n.os 1 e 2 (vigor 1900-01-01). Notaries and notary officers whose licence
(Estatuto do Notariado art. 107 n.º 4 / art. 108 n.º 2) lapses in 2017 and who apply in 2017 get two more years;
effects retroact to the OE law's entry into force. Returns the new end date. -/
def licenca64 (caducidade dataPedido : Date) : Option Date :=
  if caducidade.y = 2017 ∧ dataPedido.y = 2017 then some ⟨caducidade.y + 2, caducidade.m, caducidade.d⟩ else none

/-- Source: DL 25/2017 [decreto] art. 64 n.º 2 (vigor 1900-01-01). The regime applies from the OE law's entry into
force (an input). -/
def regime64Aplicavel (inicioOE t : Date) : Bool := decide (inicioOE ≤ t)

/-! ## Articles 67 and 68 -/

/-- Source: DL 25/2017 [decreto] art. 67 n.os 1 e 3 (vigor 1900-01-01). CCDR (DGAL for the autonomous regions) send
validated 2016 eligible-expenditure data to DGAL by 2017-03-31. -/
def prazo67 : Date := ⟨2017, 3, 31⟩

/-- Source: DL 25/2017 [decreto] art. 67 n.º 2 (vigor 1900-01-01). If 2016 eligible expenditure fell below the FSM
transfer, DGAL deducts the difference from the 2017 FSM transfers. -/
def deducaoFSM67 (transferido2016 despesa2016 : Cents) : Cents :=
  if despesa2016 < transferido2016 then transferido2016 - despesa2016 else 0

theorem deducaoFSM67_limitada (t d : Cents) (hd : 0 ≤ d) : 0 ≤ deducaoFSM67 t d ∧ deducaoFSM67 t d ≤ max 0 t := by
  unfold deducaoFSM67; split <;> (simp only [Cents] at *; omega)

/-- Source: DL 25/2017 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Municipalities file FSM statements with the CCDR
at the end of June and of December (2017). -/
def prazos68 : List Date := [lastDay 2017 6, lastDay 2017 12]

/-- Source: DL 25/2017 [decreto] art. 68 n.os 2 e 3 (vigor 1900-01-01). CCDR (DGAL for the regions) report to DGAL
and IGEFE within 60 days of receiving the municipal information. -/
def prazoRelatorio68 (rececao : Date) : Date := Date.addDays rececao 60

/-! ## Article 70 -/

/-- Source: DL 25/2017 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Infrastructure owners communicate to each
municipality by 2017-03-31 and update by year end. -/
def prazos70 : Date × Date := (⟨2017, 3, 31⟩, ⟨2017, 12, 31⟩)

/-- Source: DL 25/2017 [decreto] art. 70 n.º 2 (vigor 1900-01-01). The municipality dispenses the initial
communication, at the company's request, if it holds the network cadastre or has full online access to it; the
year-end update remains due. -/
def dispensaInicial70 (detemCadastro acessoOnline pedidoEmpresa : Bool) : Bool :=
  (detemCadastro || acessoOnline) && pedidoEmpresa

/-- Source: DL 25/2017 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Municipalities inform DGAL by the end of April
2017. -/
def prazoDGAL70 : Date := lastDay 2017 4

/-! ## Article 71 -/

/-- Source: DL 25/2017 [decreto] art. 71 n.º 2 (vigor 1900-01-01). For settlement agreements concluded by
2017-12-31 under OE art. 65 n.º 1, the default rate on debt overdue at signature is reduced by at least 50 % of the
spread between the default rate and the managing entity's marginal cost of debt. Returns twice the maximum rate
allowed (exact), or `none` when the agreement is out of scope. -/
def taxaMaxima71x2 (dataAcordo : Date) (abrigoArt65 : Bool) (mora custo : Rate) : Option Int :=
  if dataAcordo ≤ ⟨2017, 12, 31⟩ && abrigoArt65 then some (2 * mora - max 0 (mora - custo)) else none

/-- The capped rate lies between the marginal cost and the default rate (when mora > custo). -/
theorem taxaMaxima71_entre (d : Date) (m c : Rate) (h : d ≤ ⟨2017, 12, 31⟩) (hmc : c < m) :
    ∃ v, taxaMaxima71x2 d true m c = some v ∧ 2 * c < v ∧ v < 2 * m := by
  refine ⟨2 * m - max 0 (m - c), ?_, ?_, ?_⟩
  · simp [taxaMaxima71x2, decide_eq_true h]
  all_goals (simp only [Rate] at *; omega)

/-- Source: DL 33/2018 [decreto] art. 82 n.º 2 (vigor 1900-01-01). 2018 version: agreements by end of 2018 get a
reduction of 30 % of the interest due at 2017-06-30 (exact, 10⁻⁵ cent). -/
def reducao2018 (jurosVencidos : Cents) : Int := jurosVencidos * 30000

/-- 2017 vs 2018: when the default rate does not exceed the marginal cost, the 2017 rule imposes no reduction (the cap
is the default rate itself), while the 2018 rule always cuts 30 % of the accrued interest. -/
theorem reducao_2017_vs_2018 (d : Date) (m c : Rate) (j : Cents) (h : d ≤ ⟨2017, 12, 31⟩) (hmc : m ≤ c)
    (hj : 0 < j) : taxaMaxima71x2 d true m c = some (2 * m) ∧ reducao2018 j > 0 := by
  constructor
  · simp [taxaMaxima71x2, decide_eq_true h]; simp only [Rate] at *; omega
  · simp only [reducao2018, Cents] at *; omega

/-! ## Article 73 -/

/-- Source: DL 25/2017 [decreto] art. 73 n.º 1 (vigor 1900-01-01). No encargos that cannot be paid by 2018-01-05. -/
def encargoPermitido73 (dataPagamentoPossivel : Date) : Bool := dataPagamentoPossivel ≤ ⟨2018, 1, 5⟩

/-- Source: DL 25/2017 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Payment means issued by 2017-12-31; reissued
payment files dated 2017-12-31 are valid if the effective value date is not after 2018-01-05. -/
def pagamentoValido73 (emissao : Date) (reemissao : Bool) (dataValor : Date) : Bool :=
  if reemissao then dataValor ≤ ⟨2018, 1, 5⟩ else emissao ≤ ⟨2017, 12, 31⟩

/-- Source: DL 25/2017 [decreto] art. 73 n.º 3 (vigor 1900-01-01). Revenue originated or authorized by 2017-12-31
and collected by 2018-01-05 counts for the 2017 budget execution. -/
def receitaRelevante2017 (origem cobranca : Date) : Bool := origem ≤ ⟨2017, 12, 31⟩ && cobranca ≤ ⟨2018, 1, 5⟩

/-! ## Article 79 -/

/-- Source: DL 25/2017 [decreto] art. 79 n.os 2 e 3 (vigor 1900-01-01). IGFSS short-term credit lines for ESF
co-financed training: at most 260 000 000 €, amortized by the end of the budget year (2017-12-31). -/
def linhaCredito79Ok (montante : Cents) (amortizacao : Date) : Bool :=
  decide (montante ≤ 26000000000) && amortizacao ≤ ⟨2017, 12, 31⟩

/-! ## Article 80 -/

/-- Source: DL 25/2017 [decreto] art. 80 n.os 1 e 2 (vigor 1900-01-01). In 2017, social-security disability
verification / occupational-disease services (and ADSE medical boards, INMLCF) may be bought by direct award up to the
EU thresholds (an input). -/
def ajusteDireto80 (ano : Nat) (entidadeAbrangida : Bool) (valor limiarUE : Cents) : Bool :=
  decide (ano = 2017) && entidadeAbrangida && decide (valor ≤ limiarUE)

/-- Source: DL 25/2017 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Extra medical acts by currently contracted experts
are deemed lawfully awarded if the contract value is below 12 500 €. -/
def adjudicadoLegalmente80 (valorContrato : Cents) : Bool := decide (valorContrato < 1250000)

/-! ## Article 84 -/

/-- Source: DL 25/2017 [decreto] art. 84 n.os 1 e 2 (vigor 1900-01-01). IGCP prior review of financing operations of
autonomous services and funds (incl. EPR): any operation above 500 000 €, or any operation that takes the year's
cumulative borrowing above 1 250 000 €. -/
def apreciacaoIGCP84 (montante acumuladoAnterior : Cents) : Bool :=
  decide (montante > 50000000) || decide (acumuladoAnterior + montante > 125000000)

/-- A 400 000 € loan escapes n.º 1 but is caught by n.º 2 after 900 000 € already borrowed. -/
theorem apreciacao84_cumulativa :
    decide ((40000000 : Cents) > 50000000) = false ∧ apreciacaoIGCP84 40000000 90000000 = true := by decide

/-! ## Articles 85 and 86 -/

/-- Source: DL 25/2017 [decreto] art. 85 b) (vigor 1900-01-01). Quarterly report to DGTF on guaranteed operations by
day 10 of the month after the quarter. -/
def prazo85 (ano q : Nat) : Date := dayOfNextMonth ano (quarterEndMonth q) 10

/-- Source: DL 25/2017 [decreto] art. 86 n.º 1 b) (vigor 1900-01-01). Monthly DGO register of loans and active
operations by day 10 of the following month. -/
def prazo86 (ano mes : Nat) : Date := dayOfNextMonth ano mes 10

/-- Source: DL 25/2017 [decreto] art. 86 n.º 3 (vigor 1900-01-01). Reimbursable financing with a performance prize,
and the later award of the prize, need prior despacho of the finance and sector ministers. -/
def premioRealizacao86Ok (despachoFin despachoSetor : Bool) : Bool := despachoFin && despachoSetor

/-! ## Article 88 -/

/-- Source: DL 25/2017 [decreto] art. 88 n.os 1 e 2 (vigor 1900-01-01). IFAP Treasury operations for public storage
purchases up to 15 000 000 €, regularized on sale or EU reimbursement. -/
def operacaoIFAP88Ok (montante : Cents) : Bool := decide (montante ≤ 1500000000)

/-! ## Article 90 -/

/-- Source: DL 25/2017 [decreto] art. 90 n.os 1 e 10 (vigor 1900-01-01). Entities of OE art. 111, except
non-reclassified public entities, must register quarterly balances with DGO; an exemption does not remove the duty. -/
def deveRegistar90 (abrangidaArt111 naoReclassificada _dispensada : Bool) : Bool :=
  abrangidaArt111 && !naoReclassificada

/-- Source: DL 25/2017 [decreto] art. 90 n.º 3 a) e b) (vigor 1900-01-01). Sanction bounds: additional cativação up
to 5 % of the goods-and-services dotação; retention up to one twelfth of the dotação / transfer (excluding personnel). -/
def sancao90Ok (cativacao dotacaoBens retencao dotacaoSemPessoal : Cents) : Bool :=
  decide (cativacao * 100 ≤ dotacaoBens * 5) && decide (retencao * 12 ≤ dotacaoSemPessoal)

/-- Source: DL 25/2017 [decreto] art. 90 n.º 3 b) (vigor 1900-01-01). The retention starts in the second month after
DGO finds the breach. -/
def inicioRetencao90 (ano mes : Nat) : Nat × Nat := let p := nextYM ano mes; nextYM p.1 p.2

inductive Entidade90 | scml | portugalCapitalVentures | mhpFnd | ifd | spgm | outra
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 90 n.º 5 (vigor 1900-01-01). Entities exempt from treasury unity during 2017. -/
def dispensada90 (ano : Nat) (e : Entidade90) : Bool := decide (ano = 2017) && e != .outra

/-- Source: DL 25/2017 [decreto] art. 90 n.º 6 (vigor 1900-01-01). Deposit income obtained in breach of (or under
exemption from) treasury unity goes to the central treasury by the end of the month after it is obtained. -/
def prazoEntrega90 (ano mes : Nat) : Date := endOfNextMonth ano mes

/-- Source: DL 25/2017 [decreto] art. 90 n.º 9 (vigor 1900-01-01). Exemption requests under OE art. 111 n.º 7 go to
DGO by 2017-04-28. -/
def pedidoDispensa90Tempestivo (t : Date) : Bool := t ≤ ⟨2017, 4, 28⟩

theorem retencao90_dezembro : inicioRetencao90 2017 12 = (2018, 2) := by decide

/-! ## Article 91 -/

/-- Source: DL 25/2017 [decreto] art. 91 n.º 1 (vigor 1900-01-01). Electronic or credit-card payments by entities
subject to treasury unity must use the «Tesouro Português» card. -/
def pagamento91Ok (sujeitoUnidade eletronicoOuCartao usaCartaoTP : Bool) : Bool :=
  !(sujeitoUnidade && eletronicoOuCartao) || usaCartaoTP

/-- Source: DL 25/2017 [decreto] art. 91 n.º 4 (vigor 1900-01-01). IGCP provides the card within one month of the
request. -/
def prazoCartao91 (pedido : Date) : Date := addOneMonth pedido

/-! ## Articles 95 to 101 -/

/-- Source: DL 25/2017 [decreto] art. 95 n.º 1 (vigor 1900-01-01). Monthly register of available funds, commitments,
payables and arrears by day 10 of the following month. -/
def prazo95 (ano mes : Nat) : Date := dayOfNextMonth ano mes 10

/-- Source: DL 25/2017 [decreto] art. 95 n.º 3 (vigor 1900-01-01). ACSS, DGAL and IGFSS send the compiled
information to DGO by day 15 of that month. -/
def prazo95DGO (ano mes : Nat) : Date := dayOfNextMonth ano mes 15

/-- Source: DL 25/2017 [decreto] art. 96 n.os 2 e 3 (vigor 1900-01-01). Monthly execution accounts, budget changes
and POCP files by day 8 of the following month. -/
def prazo96Mensal (ano mes : Nat) : Date := dayOfNextMonth ano mes 8

/-- Source: DL 25/2017 [decreto] art. 96 n.º 4 (vigor 1900-01-01). Quarterly execution report by day 30 of the month
after the quarter (except art. 30 entities). -/
def prazo96Relatorio (ano q : Nat) : Date := dayOfNextMonth ano (quarterEndMonth q) 30

/-- Source: DL 25/2017 [decreto] art. 96 n.º 6 (vigor 1900-01-01). Quarterly trial balance by the end of the
following month (except entities complying with n.º 3). -/
def prazo96Balancete (ano q : Nat) (cumpreN3 : Bool) : Option Date :=
  if cumpreN3 then none else some (endOfNextMonth ano (quarterEndMonth q))

/-- The day-30 quarterly deadline is a real date in every quarter (the month after a quarter is never February). -/
theorem prazo96Relatorio_valido : ∀ q ∈ [1, 2, 3, 4], (prazo96Relatorio 2017 q).valid = true := by decide

/-- Source: DL 25/2017 [decreto] art. 97 n.º 1 (vigor 1900-01-01). MS institutions send monthly accounts to ACSS by
day 10 of the following month. -/
def prazo97 (ano mes : Nat) : Date := dayOfNextMonth ano mes 10

/-- Source: DL 25/2017 [decreto] art. 97 n.º 3 (vigor 1900-01-01). ACSS → DGO deadline: day 15 of
the month of n.º 1, the one after the reference month. -/
def prazo97n3 (ano mes : Nat) : Option Date := some (dayOfNextMonth ano mes 15)

/-- Source: DL 25/2017 [decreto] art. 97 n.º 3 (vigor 1900-01-01). The reference to the letter:
n.º 2 has no month, so it gives no date. Not claimed as the law: see `prazo97n3`. -/
def prazo97n3Literal (_ano _mes : Nat) : Option Date := none

/-- Finding (wrong reference only): the reference to n.º 2 gives no date in any month, and the one
to n.º 1 does. That the deadline does not exist is not claimed. -/
theorem prazo97n3_leituras : ∀ m, 1 ≤ m → m ≤ 12 → prazo97n3Literal 2017 m = none ∧ prazo97n3 2017 m ≠ none := by
  intro m _ _; simp [prazo97n3Literal, prazo97n3]

/-- Source: DL 25/2017 [decreto] art. 97 n.º 4 (vigor 1900-01-01). Failure to report retains 25 % of the monthly
transfer / contract-programme advance (exact, 10⁻⁵ cent), in the month after the information was due. -/
def retencao97 (transferenciaMensal : Cents) (incumpriu : Bool) : Int :=
  if incumpriu then transferenciaMensal * 25000 else 0

/-- Source: DL 25/2017 [decreto] art. 97 n.º 5 (vigor 1900-01-01). Retained amounts are restored the month after the
information is provided: all of it, or 90 % in case of repeated failure (exact, 10⁻⁷ cent). -/
def reposicao97 (retido : Int) (reiterado : Bool) : Int :=
  if reiterado then retido * 90 else retido * 100

/-- With a repeated failure, 2,5 % of the monthly transfer is lost for good (25 % × 10 %). -/
theorem perda97_reiterado (t : Cents) :
    retencao97 t true * 100 - reposicao97 (retencao97 t true) true = t * 25000 * 10 := by
  simp only [retencao97, reposicao97, if_true, Cents] at *; omega

/-- Source: DL 25/2017 [decreto] art. 98 n.º 1 b), d) e e) (vigor 1900-01-01). Regions report monthly execution by
day 15 of the following month; reclassified entities by the end of the month after the quarter; balance and debt-limit
information by the end of the following month. -/
def prazos98 (ano mes : Nat) : Date × Date × Date :=
  (dayOfNextMonth ano mes 15, endOfNextMonth ano (3 * ((mes + 2) / 3)), endOfNextMonth ano mes)

/-- Source: DL 25/2017 [decreto] art. 100 n.º 3 (vigor 1900-01-01). Local entities report commitments and arrears
monthly by day 10 of the following month. -/
def prazo100Mensal (ano mes : Nat) : Date := dayOfNextMonth ano mes 10

/-- Source: DL 25/2017 [decreto] art. 100 n.os 4 e 5 (vigor 1900-01-01). Freguesias (cash-flow maps) and
inter-municipal entities (loans and total debt) report quarterly within 10 days after the quarter. -/
def prazo100Trimestral (ano q : Nat) : Date := Date.addDays (lastDay ano (quarterEndMonth q)) 10

inductive Entidade100 | municipio | freguesia | entidadeIntermunicipal | empresaLocal | outra
  deriving DecidableEq, Repr

/-- Source: DL 25/2017 [decreto] art. 100 n.º 7 (vigor 1900-01-01). Literal text: DGO and DGAL may request additional
information from the entities of n.º 4 (freguesias only). -/
def podeSolicitar100 (e : Entidade100) : Bool := e == .freguesia

/-- Source: DL 25/2017 [decreto] art. 101 n.º 1 e n.º 2 b), c), d), f) (vigor 1900-01-01). Social-security bodies
report to IGFSS by day 7; IGFSS registers monthly execution by day 18, quarterly execution by day 18 after the quarter,
the annual forecast and the debt data by the end of the month after the quarter. -/
def prazos101 (ano mes : Nat) : Date × Date := (dayOfNextMonth ano mes 7, dayOfNextMonth ano mes 18)

/-- Source: DL 25/2017 [decreto] art. 101 n.º 2 c), d) e f) (vigor 1900-01-01). Quarterly deadlines: day 18 and end of
the month after the quarter. -/
def prazos101Trimestrais (ano q : Nat) : Date × Date :=
  (dayOfNextMonth ano (quarterEndMonth q) 18, endOfNextMonth ano (quarterEndMonth q))

/-- Source: DL 25/2017 [decreto] art. 101 n.º 2 e) (vigor 1900-01-01). Debt and assets data (Reg. 3605/93) by 31
January and 31 July. -/
def prazos101e (ano : Nat) : List Date := [⟨ano, 1, 31⟩, ⟨ano, 7, 31⟩]

theorem prazo100_q4 : prazo100Trimestral 2017 4 = ⟨2018, 1, 10⟩ := by decide +kernel

/-! ## Article 103 -/

/-- Source: DL 25/2017 [decreto] art. 103 (vigor 1900-01-01). Ministry secretariats send the OE art. 165 information
on budgeted amounts within 60 days of this decree-law's entry into force, and on execution by 2018-02-28. -/
def prazos103 : Date × Date := (Date.addDays entradaEmVigor 60, ⟨2018, 2, 28⟩)

theorem prazos103_valor : prazos103 = (⟨2017, 5, 3⟩, ⟨2018, 2, 28⟩) := by decide +kernel

end Law.Acts.DL_25_2017.P020
