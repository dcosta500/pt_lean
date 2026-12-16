import Law.Common

/-!
# Lei 49/1986 (State Budget for 1987), batch 013: borrowing, staff, PIDDAC, reporting, tax authorizations

## Articles formalized (ctx `corpo`)
3, 4, 8, 10, 14, 16, 21, 23, 24, 29, 30, 31, 32, 33, 35, 37, 38, 40, 41, 42, 44, 45, 47, 54. Triaged: none.

## Modelling choices
* Large ceilings are kept in **contos** (`Contos := Int`; 422 milhões de contos = 422 000 000 contos). Smaller
  amounts are in centavos (`Law.Cents`; 1$00 = 100, 385000$00 = 38 500 000). Foreign-currency ceilings use plain
  `Int` units of the currency. Rates use `Law.Rate` (milli-percent; 15 % = 15000, 3,3 % = 3300).
* Most tax articles are legislative authorizations ("Fica o Governo autorizado a ..."): what is encoded is the rule the
  authorized decree-law must follow (the rate, threshold, cap or condition), as written.
* Judgment facts ("especialmente reprodutivos", market conditions, "regiões com especial incidência de desemprego",
  "relevância para a correcção estrutural do défice externo") are `Bool` inputs. The Banco de Portugal discount rate,
  the national minimum wage, the amounts of art. 53 a) CIVA, the limits of art. 36 d) CCI, the per-mille rate of the
  letters and the current rates being raised are parameters. The law's entry into force is a parameter `entry`.
* `Escudo` amounts are compared exactly; percentages are kept exact through `Law.scaled` (units of 10^-5 centavo)
  because the text never says how to round.
* "Até <date>" is inclusive.

## Readings chosen
* 3 n.º 2 a): "até perfazerem um montante mínimo de 80 milhões" is read as a floor of 80 milhões de contos.
* 3 n.º 2 b): loan b) is the remainder of the n.º 1 increase after a), the n.º 3 and n.º 4 issues and the savings
  certificates. The n.º 4 issue is read as the net increase in Treasury bills during the year (`bilhetesAcrescimo`),
  not their stock: deducting the full n.º 4 ceiling of 700 milhões would leave nothing for b) whenever the bills
  outstanding exceed 342 milhões (`b_sem_espaco_se_n4_stock`). Note, not a finding: "montantes dos empréstimos emitidos"
  under n.º 4 can be read as net issuance, and n.º 1 itself speaks of an "acréscimo de endividamento".
* 3 n.º 8: "não poderão contrariar empréstimos" is read as "contrair" (DB/drafting slip).
* 8 n.º 3: the borrowing to fund active operations is a separate authorization, not counted against art. 3 n.º 1.
* 10 n.º 4: "a partir do 30.º dia" counted from day 1 of availability; before day 30 the full salary is due.
* 16 n.º 1: "não sejam superiores a 20% do crédito orçamental atribuído" is ≤ 20 %, per programme.
* 30 n.º 5: "até ao limite de três vezes o salário mínimo nacional por posto" is ambiguous: reading A caps the cost
  (2 x salary) at 3 x SMN; reading B caps the salary counted at 3 x SMN before doubling. They differ exactly when the
  salary exceeds 1,5 x SMN (`art30_n5_readings_differ`). Reading A is used in `custoNovosPostos`.
* 30 n.º 6 and 45 a): a discount rate below 4 points gives a negative rate; read as 0 (no negative cost).
* 35 a): the limits 12 (chefe da repartição) and 8 (director distrital) are read as the lowest factor each may fix,
  below the legal factor 15.
* 41 a): the 2500 kg gross-weight limit is read as qualifying the light mixed vehicles only; the cylinder limits are
  paired with the fuel ("respectivamente").
* 44 n.º 1 b): either 300 000 contos of nominal value or one quarter of the capital suffices (the easier of the two).

## Comparison with the 1985 Budget (Lei 2-B/1985, read from the DB, defined locally)
* One-year internal loans outstanding: 20 → 60 milhões de contos (`umAno_triplicou`).
* External net borrowing: 600 → 300 milhões de USD (`externo_reduzido_metade`).
* Regional loans: 5 milhões per region (10 in all) → 15 milhões for both regions together (`regional_mais_folga`).
* Active credit operations: 80 milhões de contos in both years; the 1985 funding loan had to be placed with the Banco de
  Portugal, the 1987 one need not be.
* Retirement with 36 years of service: 1985 required "desde que não haja prejuízo para o serviço"; 1987 drops it
  (`aposentacao_1987_mais_ampla`). The 90 % availability pay from day 30 is unchanged.

## Findings
None.

## Notes (not findings)
* Art. 40: the DB text has items a)-d) without a "1 -" and then a "2 -" (layout artefact). Its n.º 2 "É revogada a
  alínea a) do artigo 15.º" names no code (not modelled).
* Art. 23 gives "até 31 de Março" with no year; in a 1987 budget it is read as 31 March 1987 (the year is a parameter).
* Art. 41 b) (vehicle tax) requires a diesel vehicle; art. 42 b) (imposto de compensação) has no fuel condition. Two
  different taxes; not a conflict.
* Art. 44 n.º 1 c): a company still under DL 172/86 gets the reduction for 1989 only.
* Art. 31 h), 32 n.º 1 c) and 33 d): the new texts / tables are only partly in the DB ("ver documento original" for the
  tables); the tables are left out.

## Left out
3 n.º 5, 6, 9; 4 n.º 4 (purposes listed, open-ended); 8 n.º 2, 4; 10 n.º 1, 2, 5-9; 16 n.º 2; 30 n.º 1 b), 3;
31 a), b), d), e), h); 32 n.º 2 a), b); 33 a), c) beyond the figures; 35 b); 37 b)-f), h), i) (lists of eliminations and
qualitative exemptions); 38 n.º 1 b), d), e), g); 40 d) and n.º 2; 42 a); 44 n.º 2-6; 45 c); 47 a), c); 54 b) beyond the
three cases. All are qualitative authorizations or instructions with nothing to compute.
-/

namespace Law.Acts.Lei_49_1986.P013

open Law

/-- Contos (1 conto = 1000$00). -/
abbrev Contos := Int

/-- Centavos in one escudo. -/
def escudo : Cents := 100

/-- `act` happens on or after `start` and at most `k` days after it. -/
def withinDays (start act : Date) (k : Nat) : Bool :=
  decide (start.toDays ≤ act.toDays ∧ act.toDays ≤ start.toDays + k)

/-- On or before a fixed date (inclusive). -/
def onOrBefore (d limit : Date) : Bool := decide (d ≤ limit)

/-! ## Art. 3 — internal borrowing -/

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Increase in direct internal debt: at most 422 milhões de contos. -/
def acrescimoInternoMax : Contos := 422000000

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 2 a) (vigor 1900-01-01). Public-subscription loans: at least 80 milhões de contos. -/
def minimoA : Contos := 80000000

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 3 (vigor 1900-01-01). One-year loans: nominal value outstanding never above 60 milhões de contos. -/
def umAnoMax : Contos := 60000000

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Treasury bills outstanding: ceiling raised to 700 milhões de contos. -/
def bilhetesMax : Contos := 700000000

/-- Yearly internal borrowing figures. -/
structure Internos where
  /-- n.º 2 a) public subscription loans issued -/
  a : Contos
  /-- n.º 2 b) loan placed with financial institutions / Banco de Portugal -/
  b : Contos
  /-- n.º 3 net one-year issuance in the year -/
  umAnoAcrescimo : Contos
  /-- n.º 3 maximum nominal value of one-year securities outstanding at any moment -/
  umAnoPicoCirculacao : Contos
  /-- n.º 4 net increase of Treasury bills in the year -/
  bilhetesAcrescimo : Contos
  /-- n.º 4 maximum Treasury bills outstanding -/
  bilhetesPicoCirculacao : Contos
  /-- savings certificates (certificados de aforro) issued -/
  certificados : Contos
  deriving Repr

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 2 b) (vigor 1900-01-01). Room for loan b): the n.º 1 increase minus a), the n.º 3 and n.º 4 issues and the savings certificates. -/
def espacoB (x : Internos) : Contos :=
  acrescimoInternoMax - x.a - x.umAnoAcrescimo - x.bilhetesAcrescimo - x.certificados

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 1 a 4 (vigor 1900-01-01). Internal borrowing is within the law: a) at least 80 milhões, b) within its room, one-year securities ≤ 60 milhões and Treasury bills ≤ 700 milhões outstanding at every moment. -/
def internosValidos (x : Internos) : Bool :=
  decide (minimoA ≤ x.a) && decide (0 ≤ x.b) && decide (x.b ≤ espacoB x) &&
  decide (x.umAnoPicoCirculacao ≤ umAnoMax) && decide (x.bilhetesPicoCirculacao ≤ bilhetesMax)

/-- Whatever is valid stays within the n.º 1 increase in total. -/
theorem internos_dentro_n1 (x : Internos) (h : internosValidos x = true) :
    x.a + x.b + x.umAnoAcrescimo + x.bilhetesAcrescimo + x.certificados ≤ acrescimoInternoMax := by
  simp [internosValidos, espacoB] at h
  unfold Contos at *; omega

/-- If the n.º 4 deduction were the stock of bills (not the increase), b) would have no room as soon as the
bills outstanding exceed 422 - 80 = 342 milhões de contos, far below the 700 milhões ceiling. -/
theorem b_sem_espaco_se_n4_stock (stock : Contos) (h : 342000000 < stock) :
    acrescimoInternoMax - minimoA - stock < 0 := by
  simp only [acrescimoInternoMax, minimoA]; unfold Contos at *; omega

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Issue terms may not exceed current market terms (term, interest, other charges). -/
def condicoesEmissaoValidas (prazoAnos prazoMercado : Nat) (taxa taxaMercado encargos encargosMercado : Int) : Bool :=
  decide (prazoAnos ≤ prazoMercado) && decide (taxa ≤ taxaMercado) && decide (encargos ≤ encargosMercado)

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 7 (vigor 1900-01-01). Regional loans: Regional Assembly authorization, within the global public-sector programme, both regions together at most 15 milhões de contos, for plan investment or loans falling due in 1987. -/
def regionaisValidos (autorizacaoAssembleia dentroProgramacao finalidadeAdmitida : Bool) (acores madeira : Contos) :
    Bool :=
  autorizacaoAssembleia && dentroProgramacao && finalidadeAdmitida && decide (0 ≤ acores) && decide (0 ≤ madeira) &&
  decide (acores + madeira ≤ 15000000)

/-- Source: Lei 49/1986 [corpo] art. 3 n.º 8 (vigor 1900-01-01). Autonomous funds/services and Social Security may not borrow beyond the article's limits, except Treasury loans repaid by end-1987 or loans under art. 4 n.º 2 to 5. -/
def emprestimoAutonomoPermitido (excedeLimites : Bool) (tesouroLiquidadoAte : Option Date) (abrangidoArt4 : Bool) :
    Bool :=
  !excedeLimites || abrangidoArt4 ||
    (match tesouroLiquidadoAte with
     | some d => onOrBefore d ⟨1987, 12, 31⟩
     | none => false)

/-! ## Art. 4 — external borrowing -/

/-- Source: Lei 49/1986 [corpo] art. 4 n.º 1 (vigor 1900-01-01). External borrowing: net flows equivalent to at most 300 milhões de USD. -/
def externoMaxUSD : Int := 300000000

/-- Lenders whose loans were already contracted and are covered without the n.º 2 conditions. -/
inductive Mutuante | bei | bird | kfw | frce | outro
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). An external loan is admissible: within the net-flow ceiling and, unless already contracted with BEI/BIRD/KfW/FRCE, applied to Plan or especially reproductive investment and not on terms worse than the international market. -/
def externoValido (fluxoLiquidoUSD : Int) (m : Mutuante) (jaContratado reprodutivo naoMaisDesfavoravel : Bool) :
    Bool :=
  decide (fluxoLiquidoUSD ≤ externoMaxUSD) &&
    ((jaContratado && m != .outro) || (reprodutivo && naoMaisDesfavoravel))

/-- Source: Lei 49/1986 [corpo] art. 4 n.º 3 (vigor 1900-01-01). BEI: at most 150 milhões de ECU; BIRD: at most 150 milhões de USD. -/
def beiBirdValido (beiECU birdUSD : Int) : Bool :=
  decide (beiECU ≤ 150000000) && decide (birdUSD ≤ 150000000)

/-- Source: Lei 49/1986 [corpo] art. 4 n.º 5 (vigor 1900-01-01). FRCE loans: counter-value at most 100 milhões de USD, for the listed social purposes. -/
def frceValido (contravalorUSD : Int) (finalidadeEstatutaria : Bool) : Bool :=
  decide (contravalorUSD ≤ 100000000) && finalidadeEstatutaria

/-! ## Art. 8 — active credit operations -/

/-- Source: Lei 49/1986 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Loans granted and active credit over one year: at most 80 milhões de contos. -/
def operacoesActivasMax : Contos := 80000000

/-- Source: Lei 49/1986 [corpo] art. 8 n.º 1, 3 (vigor 1900-01-01). Active operations over one year within 80 milhões; their funding loans over one year within the same amount (any lender). -/
def art8Valido (activas financiamento : Contos) (prazoFinanciamentoAnos : Nat) : Bool :=
  decide (activas ≤ operacoesActivasMax) && decide (financiamento ≤ operacoesActivasMax) &&
  decide (1 < prazoFinanciamentoAnos)

/-! ## Art. 10 — staff -/

/-- Source: Lei 49/1986 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Retirement with full pension, at any age, without medical board, with 36 years of service. -/
def aposentacaoPensaoCompleta (anosServico : Nat) : Bool := decide (36 ≤ anosServico)

/-- Source: Lei 49/1986 [corpo] art. 10 n.º 4 (vigor 1900-01-01). QEI surplus staff in availability: from the 30th day only 90 % of the salary of their letter (percentage returned). -/
def percentagemVencimentoQEI (diaDisponibilidade : Nat) : Nat :=
  if 30 ≤ diaDisponibilidade then 90 else 100

/-- Source: Lei 2-B/1985 [decreto] art. 10 n.º 4 (vigor 1900-01-01). 1985 rule: 36 years of service and "desde que não haja prejuízo para o serviço". -/
def aposentacaoPensaoCompleta1985 (anosServico : Nat) (semPrejuizoServico : Bool) : Bool :=
  decide (36 ≤ anosServico) && semPrejuizoServico

/-- Source: Lei 2-B/1985 [decreto] art. 11 (vigor 1900-01-01). 1985 rule: 90 % from the thirtieth day. -/
def percentagemVencimentoQEI1985 (diaDisponibilidade : Nat) : Nat :=
  if 30 ≤ diaDisponibilidade then 90 else 100

/-- 1987 widens 1985: every 1985 case qualifies, and a 36-year official whose departure harms the service now
qualifies too. -/
theorem aposentacao_1987_mais_ampla :
    (∀ n s, aposentacaoPensaoCompleta1985 n s = true → aposentacaoPensaoCompleta n = true) ∧
    (aposentacaoPensaoCompleta 36 = true ∧ aposentacaoPensaoCompleta1985 36 false = false) := by
  refine ⟨?_, by decide⟩
  intro n s h; simp [aposentacaoPensaoCompleta1985, aposentacaoPensaoCompleta] at *; exact h.1

/-- The availability pay rule is unchanged from 1985. -/
theorem qei_inalterado : ∀ d, percentagemVencimentoQEI d = percentagemVencimentoQEI1985 d := fun _ => rfl

/-! ## Art. 14 — exclusive dedication -/

/-- Source: Lei 49/1986 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Specific appropriation: 4000 milhares de contos (4 000 000 contos). -/
def dotacaoDedicacaoExclusiva : Contos := 4000000

/-- Source: Lei 49/1986 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The regulating decree-law is due within 90 days of the law's entry into force. -/
def regulamentacaoNoPrazo (entry publicacao : Date) : Bool := withinDays entry publicacao 90

/-! ## Art. 16 — PIDDAC -/

/-- A change to one PIDDAC programme for 1987. -/
structure AlteracaoPrograma where
  creditoAtribuido : Contos
  acrescimoEncargos : Contos
  transitaEntreMinisterios : Bool
  alteraClassificacaoFuncional : Bool
  aumentaDespesaTotalAnual : Bool
  deriving Repr

/-- Source: Lei 49/1986 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The Government may change a programme if the increase is ≤ 20 % of its credit, nothing moves between ministries, the functional classification is kept and total annual expenditure does not grow. -/
def alteracaoPermitida (a : AlteracaoPrograma) : Bool :=
  decide (100 * a.acrescimoEncargos ≤ 20 * a.creditoAtribuido) && !a.transitaEntreMinisterios &&
  !a.alteraClassificacaoFuncional && !a.aumentaDespesaTotalAnual

/-- Source: Lei 49/1986 [corpo] art. 16 n.º 3 (vigor 1900-01-01). PIDDAC 1988 description due at the Assembleia by 15 October 1987. -/
def descricaoPIDDAC1988NoPrazo (entrega : Date) : Bool := onOrBefore entrega ⟨1987, 10, 15⟩

/-- Source: Lei 49/1986 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Payment of 1986 map VII projects due to end in 1986 and left out of the 1987 map: by 31 January 1987, cumulative total ≤ 2 500 000 contos. -/
def pagamentoTransitorioPermitido (noMapaVII1986 finalizacaoPrevista1986 foraMapaVII1987 : Bool) (data : Date)
    (acumulado : Contos) : Bool :=
  noMapaVII1986 && finalizacaoPrevista1986 && foraMapaVII1987 && onOrBefore data ⟨1987, 1, 31⟩ &&
  decide (acumulado ≤ 2500000)

/-! ## Arts. 21, 23, 24 — information to the Assembleia -/

/-- Source: Lei 49/1986 [corpo] art. 21 n.º 1 (vigor 1900-01-01). EEC transfers budget map due by 31 March 1987. -/
def mapaCEENoPrazo (entrega : Date) : Bool := onOrBefore entrega ⟨1987, 3, 31⟩

/-- Last day of quarter `q` (1-4) of year `y`. -/
def fimTrimestre (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩
  | 2 => ⟨y, 6, 30⟩
  | 3 => ⟨y, 9, 30⟩
  | _ => ⟨y, 12, 31⟩

/-- Source: Lei 49/1986 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Quarterly maps of actual EEC transfers: one is due by the end of each quarter. -/
def mapaTrimestralNoPrazo (y q : Nat) (entrega : Date) : Bool := onOrBefore entrega (fimTrimestre y q)

/-- Source: Lei 49/1986 [corpo] art. 23 (vigor 1900-01-01). Investment plans of the State business sector due by 31 March (of the budget year `y`). -/
def planosSEENoPrazo (y : Nat) (entrega : Date) : Bool := onOrBefore entrega ⟨y, 3, 31⟩

/-- Source: Lei 49/1986 [corpo] art. 24 (vigor 1900-01-01). Information on the restructuring of EDP, Siderurgia Nacional, QUIMIGAL and SETENAVE due by 31 March 1987. -/
def saneamentoInfoNoPrazo (entrega : Date) : Bool := onOrBefore entrega ⟨1987, 3, 31⟩

/-! ## Art. 29 — surcharge on succession and gift tax -/

/-- Source: Lei 49/1986 [corpo] art. 29 (vigor 1900-01-01). Surcharge of 15 % on succession/gift tax for transmissions during 1987 (exact, in 10^-5 centavo). -/
def adicionalSucessoes (imposto : Cents) (dataTransmissao : Date) : Int :=
  if dataTransmissao.y = 1987 then scaled imposto 15000 else 0

/-! ## Art. 30 — contribuição industrial -/

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 1 a) (vigor 1900-01-01). Donations above the art. 36 d) limits: accepted cost = sum of the limits + 50 % of the excess. Returned doubled to stay exact. -/
def custoDonativosDobro (somaLimites donativo : Cents) : Int :=
  if donativo ≤ somaLimites then 2 * donativo else 2 * somaLimites + (donativo - somaLimites)

/-- The accepted cost never falls when the donation grows, and each escudo above the limits counts for half. -/
theorem custoDonativos_monotono (l d d' : Cents) (h : d ≤ d') :
    custoDonativosDobro l d ≤ custoDonativosDobro l d' := by
  unfold custoDonativosDobro; unfold Cents at *; split <;> split <;> omega

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Export-oriented or import-substituting investment may get an investment tax credit up to twice the general rates. -/
def creditoFiscalAdmitido (exportadorOuSubstituicao : Bool) (taxaGeral taxa : Rate) : Bool :=
  if exportadorOuSubstituicao then decide (taxa ≤ 2 * taxaGeral) else decide (taxa ≤ taxaGeral)

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 4 (vigor 1900-01-01). Deduction from taxable matter of 20 % of receipts from exports of production-support services (exact). -/
def deducaoExportacoesServicos (recebido : Cents) : Int := scaled recebido 20000

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 5 (vigor 1900-01-01). Cost for permanent new jobs created in 1987-1988 in high-unemployment regions: twice the salaries, capped at 3 x minimum wage per job (reading A, cap on the cost). -/
def custoNovosPostos (regiaoDesemprego permanente : Bool) (anoCriacao : Nat) (salario smn : Cents) : Cents :=
  if regiaoDesemprego && permanente && (anoCriacao == 1987 || anoCriacao == 1988) then
    min (2 * salario) (3 * smn) else 0

/-- Reading B: the salary counted is capped at 3 x minimum wage, then doubled. -/
def custoNovosPostosB (salario smn : Cents) : Cents := 2 * min salario (3 * smn)

/-- The two readings of the 3 x SMN cap differ exactly when the salary exceeds 1,5 x SMN. -/
theorem art30_n5_readings_differ (salario smn : Cents) (hs : 0 < smn) :
    custoNovosPostos true true 1987 salario smn ≠ custoNovosPostosB salario smn ↔ 3 * smn < 2 * salario := by
  simp only [custoNovosPostos, custoNovosPostosB]
  simp only [Bool.and_self, beq_self_eq_true, Bool.true_or, if_true]
  unfold Cents at *
  constructor
  · intro h; apply Classical.byContradiction; intro hc
    apply h; rw [Int.min_def, Int.min_def]; split <;> split <;> omega
  · intro h; rw [Int.min_def, Int.min_def]; split <;> split <;> omega

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 6 (vigor 1900-01-01). Conventional remuneration of capital (1987-1989): 1987 cash capital increases times the BdP discount rate minus 4 points (floored at 0); exact. -/
def remuneracaoConvencional (exercicio : Nat) (aumentosCapital1987Dinheiro : Cents) (taxaDesconto : Rate) : Int :=
  if 1987 ≤ exercicio && exercicio ≤ 1989 then scaled aumentosCapital1987Dinheiro (max 0 (taxaDesconto - 4000))
  else 0

/-- Source: Lei 49/1986 [corpo] art. 30 n.º 7 (vigor 1900-01-01). Used fixed tangible assets benefit from the DL 197-C/86 incentive only if they increase national GFCF and are worth more than 100 milhões de escudos. -/
def activoUsadoElegivel (aumentaFBCF : Bool) (valor : Cents) : Bool :=
  aumentaFBCF && decide (100000000 * escudo < valor)

/-! ## Art. 31 — imposto de capitais -/

/-- Source: Lei 49/1986 [corpo] art. 31 c) (vigor 1900-01-01). Interest on bonds issued in 1987 with a minimum life of 8 years or more is exempt. -/
def obrigacaoIsenta (anoEmissao vidaMinimaAnos : Nat) : Bool := anoEmissao == 1987 && decide (8 ≤ vidaMinimaAnos)

/-- Source: Lei 49/1986 [corpo] art. 31 f) (vigor 1900-01-01). During 1987 the rate on bond interest is 10 %, except public-debt securities (none = rule not applicable). -/
def taxaJurosObrigacoes (ano : Nat) (dividaPublica : Bool) : Option Rate :=
  if ano = 1987 && !dividaPublica then some 10000 else none

/-- Kinds of term deposit for art. 31 g). -/
inductive Conta | poupancaEmigrante | emigranteMoedaEstrangeira | acessivelResidentes | outra
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 31 g) (vigor 1900-01-01). The 3,3 % rate applies only to term deposits of emigrants in the three named accounts; for "Contas acessíveis a residentes" only if fed by documented foreign funds. -/
def taxa33Aplicavel (emigranteOuEquiparado : Bool) (c : Conta) (fluxosExterioresComprovados : Bool) : Option Rate :=
  if !emigranteOuEquiparado then none else
  match c with
  | .poupancaEmigrante | .emigranteMoedaEstrangeira => some 3300
  | .acessivelResidentes => if fluxosExterioresComprovados then some 3300 else none
  | .outra => none

/-! ## Art. 32 — imposto profissional -/

/-- Source: Lei 49/1986 [corpo] art. 32 n.º 1 a) (vigor 1900-01-01). Exemption limit of art. 5 CIP raised from 350000$00 to 385000$00; exempt up to and including the limit. -/
def isentoImpostoProfissional (rendimento : Cents) : Bool := decide (rendimento ≤ 385000 * escudo)

/-- The raise is exactly 10 %. -/
theorem limite_isencao_mais_10pc : 10 * (385000 - 350000) = (350000 : Int) := by decide

/-- Source: Lei 49/1986 [corpo] art. 32 n.º 1 b) (vigor 1900-01-01). Art. 10 n.º 1 expenses count only when documented, for taxpayers within the art. 53 a) CIVA amounts. -/
def despesaConsiderada (dentroArt53CIVA documentada : Bool) : Bool := !dentroArt53CIVA || documentada

/-- Source: Lei 49/1986 [corpo] art. 32 n.º 2 c) (vigor 1900-01-01). Without organized accounts: the fixed deduction rate rises 4 points (urbanistas, rubric 2.2: 6 points); with organized accounts documented values apply (none). -/
def taxaDeducaoFixa (contabilidadeOrganizada urbanista : Bool) (taxaAnterior : Rate) : Option Rate :=
  if contabilidadeOrganizada then none
  else some (taxaAnterior + if urbanista then 6000 else 4000)

/-- Source: Lei 49/1986 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Meal allowance excluded from tax up to 500$00 per working day: taxable part of one day's allowance. -/
def subsidioRefeicaoTributavel (subsidioDia : Cents) : Cents := max 0 (subsidioDia - 500 * escudo)

/-- Source: Lei 49/1986 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Deduction of 20 % of receipts from exports of production-support services (exact). -/
def deducaoExportacoesIP (recebido : Cents) : Int := scaled recebido 20000

/-! ## Art. 33 — imposto complementar -/

/-- Source: Lei 49/1986 [corpo] art. 33 a) (vigor 1900-01-01). Income of art. 6 n.º 5 CIC exempt from imposto complementar A and B in 1987-1989. -/
def isentoComplementar (ano : Nat) (rendimentoArt6n5 : Bool) : Bool :=
  rendimentoArt6n5 && decide (1987 ≤ ano ∧ ano ≤ 1989)

/-- New amounts of art. 33 b)-c), in escudos. -/
structure ValoresComplementar where
  art11a : Int
  art11b : Int
  art29Corpo : Int
  art29a1 : Int
  art29a2 : Int
  art29a3First : Int
  art29a3Second : Int
  art29a45 : Int
  art29par10 : Int
  deriving Repr, DecidableEq

/-- Source: Lei 49/1986 [corpo] art. 33 b), c) (vigor 1900-01-01). New amounts: 295000$00 / 500000$00 (art. 11), 115000$00 (art. 29 corpo, was 105000$00), 200000$00 / 390000$00, 70000$00 / 50000$00, 70000$00 and 350000$00 (§ 10.º). -/
def valoresComplementar1987 : ValoresComplementar :=
  { art11a := 295000, art11b := 500000, art29Corpo := 115000, art29a1 := 200000, art29a2 := 390000,
    art29a3First := 70000, art29a3Second := 50000, art29a45 := 70000, art29par10 := 350000 }

/-- Source: Lei 49/1986 [corpo] art. 33 e) (vigor 1900-01-01). School expenses: 100 % deductible (was 50 %) up to 17500$00 per school month per student, books included. -/
def deducaoEducacao (despesa : Cents) (mesesEscolares estudantes : Nat) : Cents :=
  min despesa (17500 * escudo * mesesEscolares * estudantes)

/-! ## Art. 35 — sisa -/

/-- Who fixes the capitalization factor. -/
inductive Fixador | lei | chefeRepartição | directorDistrital
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 35 a) (vigor 1900-01-01). Factor for urban buildings: 15 by law; the chefe da repartição may fix it down to 12, the director distrital down to 8. -/
def factorValido : Fixador → Nat → Bool
  | .lei, f => f == 15
  | .chefeRepartição, f => decide (12 ≤ f ∧ f ≤ 15)
  | .directorDistrital, f => decide (8 ≤ f ∧ f ≤ 15)

/-- Source: Lei 49/1986 [corpo] art. 35 c) (vigor 1900-01-01). Sisa exemption until 31 Dec 1987: first transmission of an urban unit exclusively for housing, taxable value ≤ 10000000$00. -/
def sisaIsenta (primeiraTransmissao habitacaoExclusiva : Bool) (data : Date) (valor : Cents) : Bool :=
  primeiraTransmissao && habitacaoExclusiva && onOrBefore data ⟨1987, 12, 31⟩ &&
  decide (valor ≤ 10000000 * escudo)

/-- The exemption is a cliff: one centavo over 10 000 contos and the whole value bears sisa. -/
theorem sisa_cliff (d : Date) (h : onOrBefore d ⟨1987, 12, 31⟩ = true) :
    sisaIsenta true true d (10000000 * escudo) = true ∧ sisaIsenta true true d (10000000 * escudo + 1) = false := by
  simp [sisaIsenta, h, escudo]

/-! ## Art. 37 — imposto do selo -/

/-- Source: Lei 49/1986 [corpo] art. 37 a) (vigor 1900-01-01). Each bill of exchange up to 2600000$00 is a flat-stamp form usable for any capital; above that the per-mille rate stays (`permilagem` in milli-percent). Returns the per-mille tax (exact) or none for the flat regime. -/
def seloLetra (capital : Cents) (permilagem : Rate) : Option Int :=
  if capital ≤ 2600000 * escudo then none else some (scaled capital permilagem)

/-- Source: Lei 49/1986 [corpo] art. 37 g) (vigor 1900-01-01). Investment credit of 3 years or more financing investment relevant to correcting the external deficit or unemployment is stamp-duty exempt. -/
def creditoInvestimentoIsento (prazoAnos : Nat) (relevanteCorreccaoEstrutural : Bool) : Bool :=
  decide (3 ≤ prazoAnos) && relevanteCorreccaoEstrutural

/-! ## Art. 38 — IVA -/

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 1 a) (vigor 1900-01-01). Exempt hand-woven tapestries: high/low warp, from artist's models with controlled manufacture, at most 8 copies (2 of the artist included), each woven with number, artist and manufacture. -/
def tapecariaIsenta (maoTearAltoBaixo maquetaArtista controlada marcada : Bool) (exemplares : Nat) : Bool :=
  maoTearAltoBaixo && maquetaArtista && controlada && marcada && decide (exemplares ≤ 8)

/-- Goods for art. 38 n.º 1 c). -/
inductive BemExportado | alimentarNaoBebida | tabaco | arteColeccaoAntiguidade | pedraPreciosaNaoMontada | outro
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 1 c) (vigor 1900-01-01). Export exemption for non-resident buyers excludes food (non-drink), tobacco, art/collection/antiques above 200000$00, unset precious stones and purchases below the Directive 69/169/CEE amounts. -/
def exportacaoNaoResidenteIsenta (b : BemExportado) (valor : Cents) (atingeMontantesDirectiva : Bool) : Bool :=
  atingeMontantesDirectiva &&
  match b with
  | .alimentarNaoBebida | .tabaco | .pedraPreciosaNaoMontada => false
  | .arteColeccaoAntiguidade => decide (valor ≤ 200000 * escudo)
  | .outro => true

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 1 f) (vigor 1900-01-01). Item 2) of list III moves to the general rate of 16 %. -/
def taxaGeralIVA : Rate := 16000

/-- Facts for the emigrant car import exemption. -/
structure ImportacaoEmigrante where
  ligeiro : Bool
  anosActividadeEstrangeiro : Nat
  mesesPropriedade : Nat
  regressoDefinitivo : Bool
  deriving Repr

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 2 (vigor 1900-01-01). CIVA art. 13 n.º 1 q): import of a light car by an emigrant with ≥ 2 years of activity abroad, owner for ≥ 6 months, on definitive return. -/
def importacaoIsenta (i : ImportacaoEmigrante) : Bool :=
  i.ligeiro && decide (2 ≤ i.anosActividadeEstrangeiro) && decide (6 ≤ i.mesesPropriedade) && i.regressoDefinitivo

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 2 (vigor 1900-01-01). The exemption is kept if the car is not sold or encumbered before 4 years from definitive import, unless the emigrant owner died meanwhile (`mesesAteAlienacao` = none: never sold). -/
def isencaoMantida (mesesAteAlienacao : Option Nat) (faleceuAntes : Bool) : Bool :=
  faleceuAntes || match mesesAteAlienacao with
    | none => true
    | some m => decide (48 ≤ m)

/-- Source: Lei 49/1986 [corpo] art. 38 n.º 3 (vigor 1900-01-01). CIVA art. 9 n.º 19 b): prints of limited run up to 200 copies, not mechanical/photomechanical, pulled from hand-made matrices by the artists. -/
def gravuraIsenta (exemplares : Nat) (mecanica matrizManualArtista : Bool) : Bool :=
  decide (exemplares ≤ 200) && !mecanica && matrizManualArtista

/-! ## Art. 40 — tobacco -/

/-- Source: Lei 49/1986 [corpo] art. 40 a)-c) (vigor 1900-01-01). Authorized changes: specific element raised by at most 15 %, ad valorem rate at most 53 %, minimum tax at most 90 % of the total tax in the best-selling price class (exact comparisons). -/
def alteracaoTabacoValida (especificoAntes especificoNovo : Cents) (adValorem : Rate)
    (impostoMinimo incidenciaTotalEscalao : Cents) : Bool :=
  decide (100 * especificoNovo ≤ 115 * especificoAntes) && decide (adValorem ≤ 53000) &&
  decide (10 * impostoMinimo ≤ 9 * incidenciaTotalEscalao)

/-! ## Arts. 41, 42 — vehicle taxes -/

inductive Combustivel | gasolina | gasoleo | outro
  deriving DecidableEq, Repr

inductive TipoVeiculo | ligeiroPassageiros | ligeiroMisto | outro
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 41 a) (vigor 1900-01-01). Incidence of Lei 34/83 art. 1 a): light passenger cars and light mixed cars of ≤ 2500 kg gross weight, over 1750 cm3 (petrol) / 2000 cm3 (diesel), less than 5 years old. -/
def sujeitoImpostoEspecial (t : TipoVeiculo) (pesoBrutoKg cilindrada : Nat) (c : Combustivel) (idadeAnos : Nat) :
    Bool :=
  let tipoOk := match t with
    | .ligeiroPassageiros => true
    | .ligeiroMisto => decide (pesoBrutoKg ≤ 2500)
    | .outro => false
  let cilOk := match c with
    | .gasolina => decide (1750 < cilindrada)
    | .gasoleo => decide (2000 < cilindrada)
    | .outro => false
  tipoOk && cilOk && decide (idadeAnos < 5)

/-- Source: Lei 49/1986 [corpo] art. 41 b) (vigor 1900-01-01). Exemption: disabled person with invalidity ≥ 60 %, one diesel vehicle of ≤ 2500 cm3 registered solely in their name. -/
def isencaoDeficienteEspecial (grauInvalidez : Nat) (c : Combustivel) (cilindrada : Nat) (propriedadeExclusiva
    primeiroVeiculo : Bool) : Bool :=
  decide (60 ≤ grauInvalidez) && c == .gasoleo && decide (cilindrada ≤ 2500) && propriedadeExclusiva &&
  primeiroVeiculo

/-- Source: Lei 49/1986 [corpo] art. 42 b) (vigor 1900-01-01). Imposto de compensação benefit extended to disabled persons with invalidity ≥ 60 % and vehicles of ≤ 2500 cm3 (no fuel condition). -/
def beneficioDeficienteCompensacao (grauInvalidez cilindrada : Nat) : Bool :=
  decide (60 ≤ grauInvalidez) && decide (cilindrada ≤ 2500)

/-- A petrol car qualifies for the art. 42 b) benefit but never for the art. 41 b) exemption. -/
theorem gasolina_so_art42 : beneficioDeficienteCompensacao 60 2000 = true ∧
    isencaoDeficienteEspecial 60 .gasolina 2000 true true = false := by decide

/-! ## Art. 44 — capital market -/

/-- Facts for the art. 44 n.º 1 reduction. -/
structure OfertaPublica where
  dataEmissao : Date
  cotadaOuReconhecida : Bool
  cotacaoMantidaAteFimAno : Bool
  valorNominalOferta : Contos
  capitalResultante : Contos
  beneficiaDL172_86 : Bool
  deriving Repr

/-- Source: Lei 49/1986 [corpo] art. 44 n.º 1 b) (vigor 1900-01-01). The offer is at least 300 000 contos of nominal value or one quarter of the resulting capital. -/
def ofertaDimensaoSuficiente (o : OfertaPublica) : Bool :=
  decide (300000 ≤ o.valorNominalOferta) || decide (4 * o.valorNominalOferta ≥ o.capitalResultante)

/-- Source: Lei 49/1986 [corpo] art. 44 n.º 1 a)-c) (vigor 1900-01-01). 40 % reduction of the contribuição industrial rates (returned in milli-percent) for exercise `k` (1 to 3) closed after an issue up to 31 Dec 1987, under a) and b); under c) only the 1989 exercise. -/
def reducaoTaxa (o : OfertaPublica) (k exercicio : Nat) : Rate :=
  if onOrBefore o.dataEmissao ⟨1987, 12, 31⟩ && o.cotadaOuReconhecida && o.cotacaoMantidaAteFimAno &&
      ofertaDimensaoSuficiente o && decide (1 ≤ k ∧ k ≤ 3) &&
      (!o.beneficiaDL172_86 || exercicio == 1989) then 40000 else 0

/-- Under DL 172/86, only the 1989 exercise can get the reduction. -/
theorem reducao_DL172_so_1989 (o : OfertaPublica) (k ex : Nat) (h : o.beneficiaDL172_86 = true)
    (hex : ex ≠ 1989) : reducaoTaxa o k ex = 0 := by
  have : (ex == 1989) = false := by simp [hex]
  simp [reducaoTaxa, h, this]

/-! ## Art. 45 — venture capital companies -/

/-- Source: Lei 49/1986 [corpo] art. 45 a) (vigor 1900-01-01). Conventional remuneration of own capital: equity times (BdP discount rate - 4 points), floored at 0; exact. -/
def remuneracaoConvencionalSCR (capitaisProprios : Cents) (taxaDesconto : Rate) : Int :=
  scaled capitaisProprios (max 0 (taxaDesconto - 4000))

/-- Source: Lei 49/1986 [corpo] art. 45 b) (vigor 1900-01-01). Deductible gain on sale of shares/quotas of national companies held ≥ 4 years: up to acquisition value x coefficient - acquisition value (coefficient in milli-units, 1000 = 1). Exact in milli-centavos. -/
def ganhoDedutivel (anosPosse : Nat) (ganho valorAquisicao : Cents) (coeficienteMil : Int) : Int :=
  if 4 ≤ anosPosse then
    max 0 (min (1000 * ganho) (valorAquisicao * coeficienteMil - 1000 * valorAquisicao))
  else 0

/-- Source: Lei 49/1986 [corpo] art. 45 d) (vigor 1900-01-01). Income and capital-gains tax exemption in the year of constitution and the seven following years. -/
def scrIsenta (anoConstituicao ano : Nat) : Bool := decide (anoConstituicao ≤ ano ∧ ano ≤ anoConstituicao + 7)

/-- The exemption covers eight tax years. -/
theorem scr_oito_anos (a : Nat) : ((List.range 20).filter (fun i => scrIsenta a (a + i))).length = 8 := by
  simp [scrIsenta]; decide

/-! ## Art. 47 — viability contracts -/

/-- Source: Lei 49/1986 [corpo] art. 47 b) (vigor 1900-01-01). Public enterprises signing a DL 353-C/77 financial restructuring agreement by 31 Dec 1987 get the Lei 36/77 benefits. -/
def empresaPublicaBeneficia (acordoDL353C77 : Bool) (dataAcordo : Date) : Bool :=
  acordoDL353C77 && onOrBefore dataAcordo ⟨1987, 12, 31⟩

/-! ## Art. 54 — mining tax -/

/-- Source: Lei 49/1986 [corpo] art. 54 a) (vigor 1900-01-01). For concessions without production: rate per hectare or fraction at most 10000$00; returns the maximum total for an area in m2. -/
def taxaMineiraMax (areaM2 : Nat) : Cents := 10000 * escudo * ((areaM2 + 9999) / 10000 : Nat)

/-- A fraction of a hectare counts as a full hectare. -/
theorem fraccao_hectare : taxaMineiraMax 10001 = 2 * taxaMineiraMax 10000 := by decide

/-- Concession status for art. 54 b). -/
inductive Concessao | produtiva | reservaAdequada | lavraSuspensa | semActividade
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 54 b) (vigor 1900-01-01). Exempt: producing concessions, non-producing ones classified as reserve of active ones, and those with suspended working (Decreto 27540). -/
def concessaoIsenta : Concessao → Bool
  | .semActividade => false
  | _ => true

/-! ## Comparison with the 1985 Budget -/

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 3 (vigor 1986-02-12). 1985 one-year loans outstanding: at most 20 milhões de contos. -/
def umAnoMax1985 : Contos := 20000000

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 1 (vigor 1986-02-12). 1985 external net debt: 600 milhões de USD. -/
def externoMaxUSD1985 : Int := 600000000

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 5 (vigor 1986-02-12). 1985 regional loans: 5 milhões de contos per region. -/
def regionalPorRegiao1985 : Contos := 5000000

theorem umAno_triplicou : umAnoMax = 3 * umAnoMax1985 := by decide
theorem externo_reduzido_metade : 2 * externoMaxUSD = externoMaxUSD1985 := by decide

/-- 1987 allows 15 milhões for both regions, more than the 1985 total of 10, and lets one region take all of it. -/
theorem regional_mais_folga : 2 * regionalPorRegiao1985 < 15000000 ∧
    regionaisValidos true true true 15000000 0 = true := by decide

end Law.Acts.Lei_49_1986.P013
