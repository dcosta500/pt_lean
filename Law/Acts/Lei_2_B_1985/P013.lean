import Law.Common

/-!
# Lei 2-B/1985 (State Budget for 1985): borrowing, active credit, public-sector pay, tax authorizations

Articles formalized (ctx `decreto`): 3, 5, 6, 10, 11, 12, 21, 22, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35,
38, 40. Triaged `superseded`: 16 (bodies to be abolished by end of 1985), 18 (carry-over of 1984 PIDDAC balances
into the 1985 Budget, deadline 31 March), 42 (last extension of DL 408/80 to 31 December 1985).

## Modelling choices
* Amounts in whole **escudos** (`Escudos := Int`, 1 conto = 1 000 escudos); the borrowing ceilings of art. 3,
  5 and 6 are kept in **contos** (338,51 milhões de contos = 338 510 000 contos). External debt in US dollars
  is a separate unit. Rates use `Law.Rate` (milli-percent; 3 por mil = 300).
* Most tax articles are legislative authorizations ("Fica o Governo autorizado a …"): what is encoded is the
  rule the authorized decree-law must follow (the new rate, threshold, cap or condition), as written.
* Judgment facts ("desde que não haja prejuízo para o serviço", ministerial authorization, "especialmente
  reprodutivos", market conditions) are `Bool` inputs. The Banco de Portugal basic discount rate, the portaria
  meal-allowance limit, the imposto profissional table (missing, see below) and current rates/duties being
  reduced are parameters.

## Readings chosen
* 3 n.º 2: a) and c) are ceilings, b) a floor; all three are inside the 338,51 milhões de contos of n.º 1.
  The ceilings plus the floor (280,059 milhões) fit, leaving at most 82,451 milhões for b)
  (`emprestimos_n2_compativeis_n1`, `folga_maxima_b`). Art. 5 n.º 3 borrowing from the Banco de Portugal is a
  separate authorization, not counted against art. 3.
* 3 n.º 2 c) / n.º 5: "10 anuidades, a partir de 1991" read as annuities 1991 … 2000.
* 10 n.º 4-5: 36 years of service, any age, no medical board, if the service is not harmed; n.º 5 extends
  it to requests pending at the CGA at entry into force.
* 10 n.º 7: the "segunda data referida" is 30 June 1985 (the dates in order: end of 1985, 30 June).
* 11: "a partir do trigésimo dia" read as days counted from 1; before day 30 the full salary is due.
* 21 b): "igual ou superior a 15000000$00" — the surcharge is all-or-nothing (a cliff,
  `adicional_sisa_cliff`).
* 26 i) 2): "não podendo … exceder em mais de 75% o limite" = at most 175 % of the cash limit.
* 27 l): the halved deduction is the one of art. 29 a) n.º 1 CIC, which art. 27 f) 2) sets at 150000$00,
  giving 75000$00 (`deducao_separado_de_facto`).
* 27 d): age counted including the registration year (registration year = year 1).
* 29 d): exemption for first transmissions of urban housing up to and including 1500000$00.
* 30 i): "Reduzir … em 50% sobre o valor CIF" read as halving the duty computed on the CIF value.

## Findings
None.

## Notes (not findings)
* 26 e) and 27 j): the new imposto profissional and imposto complementar tables are "(ver documento original)";
  the bracket function is a parameter of 26 f).
* 27: the DB text has two alíneas labelled b): the first is the substituted text of § 2.º b) of art. 15.º-A
  CIC quoted inside a), the second is the next authorization. Drafting/layout artefact.
* 29 b): "3600000$00 - 30000$00 e 4300000$00 - 33000$00" — the pairing of the numbers with the limits of
  DL 472/74 is not readable from the text alone; not modelled. 29 c) (10 % normal rate up to 1500000$00) is
  encoded only as the raised amount.
* 21 b) (15000000$00) and 29 d) (1500000$00) differ by a factor 10; an exempt first housing transmission can
  never bear the surcharge (`isento_29d_sem_adicional`). Not a conflict.
* 34 c): "Prorrogação por 6 anos" does not say from which date; the start is a parameter.
* 40: "no prazo de 60 dias" names no trigger; read from the law's entry into force (a parameter).
* Quarterly reporting to the AR (3 n.º 6, 5 n.º 4) and ministerial approval of conditions (5 n.º 2) carry no
  decidable condition.

## Left out
* 10 n.º 1, 3, 6; 12 n.º 1, 3; 22 a)-c), f), g), i); 25 a), d); 26 a)-d), g), h); 27 a), c), i), m) beyond the
  proportional deduction; 28 b), d), e); 30 a)-h); 31 a), b), d); 32 n.º 1; 33 n.º 2 c); 34 b), d)-g) and n.º 2:
  qualitative authorizations or open-textured instructions with nothing to compute.
-/

namespace Law.Acts.Lei_2_B_1985.P013

open Law

/-- Whole escudos (1 conto = 1 000 escudos). -/
abbrev Escudos := Int
/-- Contos. -/
abbrev Contos := Int

/-! ## Art. 3 — borrowing for the 1985 deficit -/

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 1 (vigor 1986-02-12). Ceiling on internal loans over 1 year:
338,51 milhões de contos. -/
def tectoInternoN1 : Contos := 338510000

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 1 (vigor 1986-02-12). Ceiling on additional net external debt:
600 milhões de dólares americanos. -/
def tectoExternoUSD : Int := 600000000

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 2 a) (vigor 1986-02-12). Loan a): at most 30 milhões de contos. -/
def tectoA : Contos := 30000000
/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 2 b) (vigor 1986-02-12). Loans b): at least 24 milhões de contos. -/
def minimoB : Contos := 24000000
/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 2 c) (vigor 1986-02-12). Loan c): at most 226,059 milhões de contos. -/
def tectoC : Contos := 226059000

/-- Terms of a single loan issue. Rates in milli-percent. -/
structure Emprestimo where
  montante : Contos
  prazoAnos : Nat
  taxaJuro : Rate
  condicoesMercado : Bool       -- not worse than current market conditions
  primeiraAnuidade : Nat
  numAnuidades : Nat
  deriving Repr

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 2 a) (vigor 1986-02-12). Loan a): ≤ 30 milhões de contos,
repaid in 3 years, rate not above the Banco de Portugal basic discount rate. -/
def validoA (taxaDesconto : Rate) (e : Emprestimo) : Bool :=
  e.montante ≤ tectoA && e.prazoAnos = 3 && e.taxaJuro ≤ taxaDesconto

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 2 c) (vigor 1986-02-12). Loan c): ≤ 226,059 milhões de contos,
rate not above the basic discount rate, amortized in 10 annuities from 1991. -/
def validoC (taxaDesconto : Rate) (e : Emprestimo) : Bool :=
  e.montante ≤ tectoC && e.taxaJuro ≤ taxaDesconto && e.primeiraAnuidade = 1991 && e.numAnuidades = 10

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 1-2 (vigor 1986-02-12). The three internal loans over 1 year
together: a) and c) within their ceilings, b) at least its floor and within market conditions, total within
the ceiling of n.º 1. -/
def internosValidos (taxaDesconto : Rate) (a b c : Emprestimo) : Bool :=
  validoA taxaDesconto a && (minimoB ≤ b.montante && b.condicoesMercado) && validoC taxaDesconto c &&
  a.montante + b.montante + c.montante ≤ tectoInternoN1

/-- The ceilings of a) and c) together with the floor of b) fit inside the n.º 1 ceiling. -/
theorem emprestimos_n2_compativeis_n1 : tectoA + minimoB + tectoC ≤ tectoInternoN1 := by decide

/-- If a) and c) are used in full, b) can go at most up to 82,451 milhões de contos. -/
theorem folga_maxima_b : tectoInternoN1 - tectoA - tectoC = 82451000 := by decide

/-- Last annuity of loan c): 2000. -/
theorem ultima_anuidade_c (t : Rate) (e : Emprestimo) (h : validoC t e = true) :
    e.primeiraAnuidade + e.numAnuidades - 1 = 2000 := by
  simp [validoC] at h; omega

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 3 (vigor 1986-02-12). One-year internal loans: the nominal value
of securities outstanding may at no moment exceed 20 milhões de contos. -/
def circulacaoUmAnoValida (emCirculacao : Contos) : Bool := emCirculacao ≤ 20000000

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 1, n.º 4 (vigor 1986-02-12). External operations: additional
net debt within 600 million USD, applied to Plan investment or especially reproductive undertakings, and not
on terms worse than the international capital market. -/
def externoValido (endividamentoLiquidoUSD : Int) (investimentoPlanoOuReprodutivo naoMaisDesfavoravel : Bool) :
    Bool :=
  endividamentoLiquidoUSD ≤ tectoExternoUSD && investimentoPlanoOuReprodutivo && naoMaisDesfavoravel

/-- Source: Lei 2-B/1985 [decreto] art. 3 n.º 5 (vigor 1986-02-12). Regional loans (Azores, Madeira): authorized
by the Regional Assembly, ≤ 5 milhões de contos per region, on the conditions of n.º 2 c) (rate cap, 10
annuities from 1991), for regional plan investment or amortizing loans falling due in 1985. -/
def emprestimoRegionalValido (taxaDesconto : Rate) (autorizacaoAssembleiaRegional finalidadeAdmitida : Bool)
    (e : Emprestimo) : Bool :=
  autorizacaoAssembleiaRegional && finalidadeAdmitida && e.montante ≤ 5000000 &&
  e.taxaJuro ≤ taxaDesconto && e.primeiraAnuidade = 1991 && e.numAnuidades = 10

/-! ## Art. 5 and 6 — active credit operations and interest-subsidy loan -/

/-- Source: Lei 2-B/1985 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Loans granted and active credit
operations over 1 year: at most 80 milhões de contos. -/
def operacoesActivasValidas (montante : Contos) : Bool := montante ≤ 80000000

/-- Source: Lei 2-B/1985 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Funding borrowing for those operations:
internal, over 1 year, placed with the Banco de Portugal, up to the n.º 1 amount. -/
def financiamentoArt5Valido (montante : Contos) (prazoAnos : Nat) (junteDoBancoPortugal : Bool) : Bool :=
  montante ≤ 80000000 && prazoAnos > 1 && junteDoBancoPortugal

/-- Source: Lei 2-B/1985 [decreto] art. 6 (vigor 1900-01-01). Internal loan to pay State interest subsidies:
at most 100 milhões de contos. -/
def emprestimoBonificacoesValido (montante : Contos) : Bool := montante ≤ 100000000

/-! ## Art. 10, 11, 12 — public-sector pay and staffing -/

/-- Source: Lei 2-B/1985 [decreto] art. 10 n.º 2 (vigor 1900-01-01). From entry into force, no new pay item
rewarding attendance (assiduidade) may be created in the administrative or business public sector, whatever
its name. -/
def novaRemuneracaoPermitida (premeiaAssiduidade sectorPublico criadaAposVigencia : Bool) : Bool :=
  !(premeiaAssiduidade && sectorPublico && criadaAposVigencia)

/-- Source: Lei 2-B/1985 [decreto] art. 10 n.º 4-5 (vigor 1900-01-01). Retirement with full pension, at any
age and without medical board, with 36 years of service if the service is not harmed; also for requests
pending at the CGA at entry into force (n.º 5), which the predicate does not distinguish. -/
def aposentacaoPensaoCompleta (anosServico : Nat) (semPrejuizoServico : Bool) : Bool :=
  decide (36 ≤ anosServico) && semPrejuizoServico

/-- Age plays no role: the condition depends only on service and the service-impact judgment. -/
theorem aposentacao_independe_idade (anos : Nat) (s : Bool) (h : 36 ≤ anos) :
    aposentacaoPensaoCompleta anos s = s := by
  simp [aposentacaoPensaoCompleta, h]

/-- Source: Lei 2-B/1985 [decreto] art. 10 n.º 7 (vigor 1900-01-01). A service still under installation on
30 June 1985 whose committee has not filed its proposal by 30 June 1985: mandates cease at once, with no
further extension. -/
def mandatosCessam (emInstalacao30Jun : Bool) (dataProposta : Option Date) : Bool :=
  emInstalacao30Jun && match dataProposta with
    | none => true
    | some d => decide (Date.key ⟨1985, 6, 30⟩ < d.key)

/-- Source: Lei 2-B/1985 [decreto] art. 11 (vigor 1900-01-01). Surplus staff in availability: from the 30th
day only 90 % of the salary of their letter (full salary before). Returns the percentage. -/
def percentagemVencimentoExcedente (diaDisponibilidade : Nat) : Nat :=
  if 30 ≤ diaDisponibilidade then 90 else 100

theorem excedente_corte_dia30 :
    percentagemVencimentoExcedente 29 = 100 ∧ percentagemVencimentoExcedente 30 = 90 := by decide

/-- Source: Lei 2-B/1985 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Admissions policy for 1985: globally at
most 30 % of vacancies arising from retirement may be filled. -/
def preenchimentoVagasValido (vagasAposentacao preenchidas : Nat) : Bool :=
  100 * preenchidas ≤ 30 * vagasAposentacao

/-! ## Art. 21 — surcharges -/

/-- Source: Lei 2-B/1985 [decreto] art. 21 (vigor 1900-01-01). All three surcharges are 15 %. -/
def taxaAdicional : Rate := 15000

/-- Source: Lei 2-B/1985 [decreto] art. 21 b) (vigor 1900-01-01). Sisa surcharge on a 1985 transmission after
the day following publication of the creating diploma, only if the taxable value is ≥ 15000000$00. Returns
the surcharge ×100000 (milli-percent of the sisa). -/
def adicionalSisa (dataPublicacaoDiploma dataTransmissao : Date) (valor sisa : Escudos) : Int :=
  if dataTransmissao.y = 1985 && decide (dataPublicacaoDiploma.key < dataTransmissao.key) &&
      decide (15000000 ≤ valor) then sisa * taxaAdicional else 0

/-- The sisa surcharge is all-or-nothing at 15000000$00. -/
theorem adicional_sisa_cliff (p t : Date) (s : Escudos) (hy : t.y = 1985) (hp : p.key < t.key) :
    adicionalSisa p t 14999999 s = 0 ∧ adicionalSisa p t 15000000 s = s * 15000 := by
  simp [adicionalSisa, hy, hp, taxaAdicional]

/-- Source: Lei 2-B/1985 [decreto] art. 21 a), c) (vigor 1900-01-01). Surcharge of 15 % on imposto de capitais
(section A on 1984 income, section B on 1985 deliveries) and on succession and gift tax for 1985
transmissions after the creating diploma. ×100000. -/
def adicionalCapitaisSucessoes (aplicavel : Bool) (imposto : Escudos) : Int :=
  if aplicavel then imposto * taxaAdicional else 0

/-! ## Art. 22 — contribuição industrial -/

/-- Source: Lei 2-B/1985 [decreto] art. 22 n.º 1 d) (vigor 1900-01-01). Limits of art. 36 a) and b) CCI: 2 and
1 per mil of the year's turnover (results ×1000). -/
def limitesArt36CCI (volumeNegocios : Escudos) : Int × Int := (2 * volumeNegocios, 1 * volumeNegocios)

/-- Source: Lei 2-B/1985 [decreto] art. 22 n.º 1 e) (vigor 1900-01-01). Depreciation base of vehicles capped
at 1500000$00. -/
def baseReintegracaoViatura (custo : Escudos) : Escudos := min custo 1500000

/-- Source: Lei 2-B/1985 [decreto] art. 22 n.º 1 h) (vigor 1900-01-01). Interest rate of art. 93 CCI: 24 % a
year. -/
def taxaJuroArt93CCI : Rate := 24000

/-- Source: Lei 2-B/1985 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Alíneas e) and i) apply to the
contribuição industrial of 1984 onwards, except for taxpayers who ceased all activity and were already
assessed when the authorized diploma came into force. -/
def aplicaAlineasEI (anoContribuicao : Nat) (cessouTotalmente jaLiquidada : Bool) : Bool :=
  decide (1984 ≤ anoContribuicao) && !(cessouTotalmente && jaLiquidada)

/-! ## Art. 25 — imposto de capitais -/

/-- Source: Lei 2-B/1985 [decreto] art. 25 b) (vigor 1900-01-01). Income under art. 3 CIC from capital not above
10000$00 per holder is exempt. -/
def isentoCapitalReduzido (capitalPorTitular : Escudos) : Bool := capitalPorTitular ≤ 10000

/-- Source: Lei 2-B/1985 [decreto] art. 25 c) (vigor 1900-01-01). Rate of art. 21 CIC on items of art. 6 n.os
1, 2 and 9 reduced from 15 % to 12 %. -/
def taxaArt21CIC : Rate := 12000

/-- Source: Lei 2-B/1985 [decreto] art. 25 e) (vigor 1900-01-01). Interest on emigrant deposits loses the
exemption of art. 4 Lei 21-B/77 and is taxed at the reduced rate of 10 %. -/
def taxaDepositosEmigrantes : Rate := 10000

/-! ## Art. 26 — imposto profissional -/

/-- Source: Lei 2-B/1985 [decreto] art. 26 f) (vigor 1900-01-01). After a pay rise during the year, the rate is
that of the bracket of income received since January plus income still to be received until December (with
the rise), applied to the whole income. The bracket table (26 e), missing in the DB) is a parameter. -/
def taxaAposAumento (tabela : Escudos → Rate) (recebidoDesdeInicio aReceberAteFim : Escudos) : Rate :=
  tabela (recebidoDesdeInicio + aReceberAteFim)

/-- Source: Lei 2-B/1985 [decreto] art. 26 i) (vigor 1900-01-01). Meal allowances excluded from imposto
profissional: cash up to the portaria limit; in kind as per the collective agreement but not above 175 % of
that limit. -/
def subsidioRefeicaoExcluido (emDinheiro : Bool) (limitePortaria limiteContrato quantitativo : Escudos) : Bool :=
  if emDinheiro then quantitativo ≤ limitePortaria
  else quantitativo ≤ limiteContrato && 100 * quantitativo ≤ 175 * limitePortaria

/-- In kind, the ceiling is 75 % above the cash ceiling whatever the agreement says. -/
theorem refeicao_especie_tecto (lp lc q : Escudos) (h : subsidioRefeicaoExcluido false lp lc q = true) :
    100 * q ≤ 175 * lp := by
  simp [subsidioRefeicaoExcluido] at h; exact h.2

/-! ## Art. 27 — imposto complementar -/

/-- Source: Lei 2-B/1985 [decreto] art. 27 a)-b) (vigor 1900-01-01). Quota companies covered by § 2.º b) of
art. 15.º-A CIC: taxpayer holds more than 75 %, or taxpayer with spouse and unemancipated minor descendants
holds more than 75 % jointly (milli-percent of capital). -/
def sociedadeAbrangida (participacaoPropria participacaoConjunta : Rate) : Bool :=
  decide (75000 < participacaoPropria) || decide (75000 < participacaoConjunta)

/-- Source: Lei 2-B/1985 [decreto] art. 27 b) (vigor 1900-01-01). Goods acquired mortis causa count for art.
15.º-A only after 3 years from acquisition (whole years elapsed). -/
def bemSucessaoConsiderado (anosDesdeAquisicao : Nat) : Bool := decide (3 ≤ anosDesdeAquisicao)

/-- Source: Lei 2-B/1985 [decreto] art. 27 d) (vigor 1900-01-01). Age of light cars and motorcycles reported to
1 January of the tax year, counting the registration year. -/
def antiguidadeVeiculo (anoImposto anoMatricula : Nat) : Nat := anoImposto - anoMatricula + 1

/-- Source: Lei 2-B/1985 [decreto] art. 27 e) (vigor 1900-01-01). Motorcycle limit in the art. 15.º-A table:
500 contos. -/
def limiteMotociclos : Escudos := 500 * 1000

/-- Source: Lei 2-B/1985 [decreto] art. 27 f) (vigor 1900-01-01). New values of art. 29 CIC: body cap 65000$00
(was 50000$00); a) n.º 1 150000$00, n.º 2 300000$00; a) n.º 3 50000$00 and 30000$00; a) n.os 4-5 50000$00;
§ 10.º minimum 250000$00. -/
structure ValoresArt29CIC where
  limiteCorpo : Escudos := 65000
  alineaA_n1 : Escudos := 150000
  alineaA_n2 : Escudos := 300000
  alineaA_n3 : Escudos × Escudos := (50000, 30000)
  alineaA_n4_5 : Escudos := 50000
  minimoPar10 : Escudos := 250000
  deriving Repr

def valores29 : ValoresArt29CIC := {}

/-- Source: Lei 2-B/1985 [decreto] art. 27 g)-i) (vigor 1900-01-01). Deductions of art. 30 CIC: 50 % of
tuition fees (student-worker or household members, in recognised schools), unless already deducted as a cost
under art. 15; alínea a) deductions capped at 20000$00 and insurance premiums of b) at 70000$00. Values ×100
for the 50 % part. -/
def deducaoPropinas (propinas : Escudos) (estabelecimentoAdmitido jaCusto : Bool) : Int :=
  if estabelecimentoAdmitido && !jaCusto then 50 * propinas else 0

def deducaoAlineaA (montante : Escudos) : Escudos := min montante 20000
def deducaoSeguros (premios : Escudos) : Escudos := min premios 70000

/-- Source: Lei 2-B/1985 [decreto] art. 27 l) (vigor 1900-01-01). Married taxpayer separated de facto filing
alone: half of the deduction of art. 29 a) n.º 1, with the rates for unmarried taxpayers. -/
def deducaoSeparadoDeFacto (v : ValoresArt29CIC) : Escudos := v.alineaA_n1 / 2

theorem deducao_separado_de_facto : deducaoSeparadoDeFacto valores29 = 75000 := by decide

/-- Source: Lei 2-B/1985 [decreto] art. 27 m) (vigor 1900-01-01). § 2.º of art. 3 DL 45399: the civil-service
income is reduced by its proportional share of the art. 29 deductions. Returns the excess times total income
(exact, no rounding). -/
def excessoFuncaoPublicaX (rendFP rendTotal deducoes : Escudos) : Int :=
  rendFP * rendTotal - deducoes * rendFP

/-! ## Art. 28, 29, 30 — mais-valias, sisa, customs -/

/-- Source: Lei 2-B/1985 [decreto] art. 28 a) (vigor 1900-01-01). Percentages of art. 26 and 45 of the Código
do Imposto de Mais-Valias raised to 24 %. -/
def percentagemMaisValias : Rate := 24000

/-- Source: Lei 2-B/1985 [decreto] art. 29 a), d) (vigor 1900-01-01). Sisa exemptions: acquisitions by credit
institutions in enforcement or dação em cumprimento, with prior ministerial authorization; first transmissions
of urban housing up to 1500000$00. -/
def isentoSisa (aquisicaoInstituicaoCreditoExecucao autorizacaoMinistro primeiraTransmissaoHabitacao : Bool)
    (valor : Escudos) : Bool :=
  (aquisicaoInstituicaoCreditoExecucao && autorizacaoMinistro) ||
  (primeiraTransmissaoHabitacao && decide (valor ≤ 1500000))

/-- A first housing transmission exempt under 29 d) never reaches the 21 b) surcharge threshold. -/
theorem isento_29d_sem_adicional (p t : Date) (v s : Escudos) (h : isentoSisa false false true v = true) :
    adicionalSisa p t v s = 0 := by
  simp only [isentoSisa, Bool.false_and, Bool.true_and, Bool.false_or, decide_eq_true_eq] at h
  have : ¬ (15000000 ≤ v) := by unfold Escudos at *; omega
  simp [adicionalSisa, this]

/-- Source: Lei 2-B/1985 [decreto] art. 30 i) (vigor 1900-01-01). Musical instruments (chapter 92): import
duty halved (computed on the CIF value) and the import surcharge abolished. Returns (duty ×100, surcharge). -/
def direitosInstrumentosMusicais (direitoActualSobreCIF : Escudos) : Int × Escudos :=
  (50 * direitoActualSobreCIF, 0)

/-! ## Art. 31 — stamp duty -/

/-- Source: Lei 2-B/1985 [decreto] art. 31 c) (vigor 1900-01-01). Rate of art. 1 of the Tabela Geral: 3 per
mil. -/
def taxaSeloArt1 : Rate := 300

/-- Source: Lei 2-B/1985 [decreto] art. 31 e) (vigor 1900-01-01). Rates of art. 145 and 155 of the Tabela
Geral reduced to 1 %. -/
def taxaSeloArt145_155 : Rate := 1000

/-- Source: Lei 2-B/1985 [decreto] art. 31 f) (vigor 1900-01-01). New fixed stamp-duty amounts (escudos) for
art. 4 of the Tabela Geral, by verba (list of first, second … taxa). -/
def seloArt4 : List (String × List Nat) :=
  [("II", [180]), ("III", [75]), ("VII", [125]), ("VIII", [125]), ("IX", [50]), ("X", [75]), ("XI", [125]),
   ("XIII", [50]), ("XIV", [40]), ("XVI", [180]), ("XVII", [75]), ("XVIII", [180]), ("XIX", [250]),
   ("XXI", [75]), ("XXII", [250]), ("XXIII", [75]), ("XXIV", [50]), ("XXV", [75]), ("XXVI", [40]),
   ("XXVII", [75]), ("XXVIII", [250, 40]), ("XXIX", [50]), ("XXX", [40]), ("XXXI", [250, 750]),
   ("XXXII", [75]), ("XXXIII", [75]), ("XXXIV", [750]), ("XXXVI", [75]), ("XLI", [40]), ("XLII", [125])]

/-- Which taxa of an article is replaced. -/
inductive Posicao | unica | ordem (k : Nat) | ultima
  deriving Repr

/-- Source: Lei 2-B/1985 [decreto] art. 31 f) (vigor 1900-01-01). New fixed amounts (escudos) for the other
articles of the Tabela Geral: (article, [(which taxa, amount)]). Art. 27.º-A is handled by `seloArt27A`. -/
def seloOutros : List (String × List (Posicao × Nat)) :=
  [("7", [(.ordem 1, 9000), (.ordem 2, 4500)]),
   ("8", [(.ordem 1, 4500), (.ordem 2, 1500), (.ordem 3, 2250), (.ordem 4, 750)]),
   ("14", [(.unica, 2500)]), ("37", [(.unica, 1250)]),
   ("61", [(.ordem 2, 500), (.ordem 3, 100)]), ("61-A", [(.ultima, 1500)]),
   ("64", [(.ordem 1, 3750), (.ordem 3, 375), (.ordem 4, 3750)]),
   ("69", [(.unica, 600)]), ("73", [(.unica, 15000)]),
   ("74", [(.ordem 1, 5000), (.ordem 2, 2500), (.ordem 3, 1400), (.ordem 4, 2500), (.ordem 5, 1200),
           (.ordem 6, 800)]),
   ("75", [(.ordem 1, 5000), (.ordem 2, 2500), (.ordem 3, 1250)]),
   ("76", [(.unica, 1000)]), ("77", [(.unica, 5000)]), ("78", [(.unica, 1000)]), ("84", [(.unica, 4000)]),
   ("91", [(.ultima, 3000)]), ("95", [(.ordem 1, 375), (.ordem 2, 1125)]), ("97", [(.unica, 50)]),
   ("100", [(.ordem 2, 400)]), ("107", [(.unica, 100)]),
   ("125", [(.ordem 1, 250), (.ordem 2, 500), (.ordem 3, 250), (.ordem 4, 150), (.ordem 5, 75)]),
   ("126", [(.unica, 150)]), ("127", [(.unica, 150)]), ("128", [(.unica, 150)]),
   ("132", [(.ordem 1, 1250), (.ordem 2, 1000), (.ordem 3, 600), (.ordem 4, 600)]),
   ("140", [(.ordem 1, 3750), (.ordem 2, 750)]), ("144", [(.ordem 1, 1200), (.ordem 2, 600)]),
   ("150", [(.unica, 100)]), ("152", [(.unica, 100)])]

/-- Source: Lei 2-B/1985 [decreto] art. 31 f) (vigor 1900-01-01). Art. 27.º-A: every taxa raised by 100 %;
art. 168.º: 2$00 (in centavos, 200). -/
def seloArt27A (taxaAnterior : Int) : Int := 2 * taxaAnterior
def seloArt168Centavos : Nat := 200

/-! ## Art. 32-35, 38 — IVA, excise, tobacco, cinema, technical assistance -/

/-- Source: Lei 2-B/1985 [decreto] art. 32 n.º 2-3 (vigor 1900-01-01). IVA rates in the Azores and Madeira:
reduced relative to the mainland rate, but not below 70 % of it. -/
def taxaIVARegionalValida (continente regional : Rate) : Bool :=
  decide (regional < continente) && decide (70 * continente ≤ 100 * regional)

/-- For any mainland rate of at least 0,004 % a valid regional rate exists (one milli-percent below). -/
theorem iva_regional_existe (c : Rate) (h : 4 ≤ c) : taxaIVARegionalValida c (c - 1) = true := by
  simp only [taxaIVARegionalValida, Rate] at *
  simp only [Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Spirit categories of art. 33 n.º 1 c). -/
inductive CategoriaBebida | aguardenteAquavitGenebra | gimVodkaUisque
  deriving DecidableEq, Repr

/-- Source: Lei 2-B/1985 [decreto] art. 33 n.º 1 c) (vigor 1900-01-01). Maximum specific rate per litre of
pure alcohol: 1000$00 for aguardentes, aquavit, genebra; 1600$00 for gin, vodka, whisky. -/
def taxaMaximaLitroAlcool : CategoriaBebida → Escudos
  | .aguardenteAquavitGenebra => 1000
  | .gimVodkaUisque => 1600

/-- Source: Lei 2-B/1985 [decreto] art. 33 n.º 1 a)-c), n.º 2 a)-b) (vigor 1900-01-01). Spirits/beer excise
is due from the manufacturer, producer or importer; exports are exempt; the spirits charge cannot exceed the
maximum rate times the pure alcohol (in millilitres; result in thousandths of an escudo). -/
def impostoBebidaMaximo (cat : CategoriaBebida) (mlAlcoolPuro : Nat) (exportacao : Bool) : Int :=
  if exportacao then 0 else taxaMaximaLitroAlcool cat * mlAlcoolPuro

/-- Source: Lei 2-B/1985 [decreto] art. 34 n.º 1 a) (vigor 1900-01-01). Specific part of the tobacco excise
may be raised by up to 20 %. -/
def aumentoEspecificoTabacoValido (anterior novo : Escudos) : Bool :=
  decide (anterior ≤ novo) && decide (100 * novo ≤ 120 * anterior)

/-- Source: Lei 2-B/1985 [decreto] art. 34 n.º 1 c) (vigor 1900-01-01). The exceptional regime for "cigarros
populares" is extended by 6 years from its current end (a parameter). -/
def fimRegimeExcepcional (anoFimActual : Nat) : Nat := anoFimActual + 6

/-- Source: Lei 2-B/1985 [decreto] art. 35 (vigor 1900-01-01). Surcharge on cinema tickets reduced to 5 %;
surcharge on theatre tickets abolished. -/
def adicionalBilhete (cinema : Bool) : Rate := if cinema then 5000 else 0

/-- Source: Lei 2-B/1985 [decreto] art. 38 (vigor 1900-01-01). Technical-assistance income produced in
Portugal and earned by persons domiciled abroad without permanent establishment: rate not above 15 %. -/
def taxaAssistenciaTecnicaValida (domicilioEstrangeiro semRepresentacaoPermanente : Bool) (taxa : Rate) : Bool :=
  !(domicilioEstrangeiro && semRepresentacaoPermanente) || decide (taxa ≤ 15000)

/-! ## Art. 40 — fire brigades -/

/-- Source: Lei 2-B/1985 [decreto] art. 40 (vigor 1900-01-01). Tax exemptions of voluntary fire associations to
be reviewed and extended to other fire brigades within 60 days (from the start date, a parameter). -/
def prazoRevisaoBombeiros (inicio : Date) : Date := inicio.addDays 60

end Law.Acts.Lei_2_B_1985.P013
