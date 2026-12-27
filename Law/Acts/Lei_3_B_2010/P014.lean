import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 3-B/2010 (Orçamento do Estado para 2010), batch 014: arts. 73 to 167

## Articles formalized
art. 73 (ceiling on the net proceeds of borrowing: limits of arts. 71 and 79 plus amortizations, minus FRDP
amortizations paid with privatization revenue, plus other debt reductions; 50-year maximum term), 74 (currency exposure
at most 10 % of the direct debt), 75 (floating debt at most 25 000 000 000 €), 77 (budget netting of derivatives and
interest, n.º 4; the FRDP increase of n.º 5 offset against the art. 79 limit), 79 (extra 9 146 200 000 € on top of
art. 71), 81 (BPP clients: recovery of the shortfall capped at 250 000 € per account holder; tax acquisition value),
88 (IRS of disabled taxpayers in 2010: 90 % of gross income, exclusion capped at 2 500 € per category; new deadlines of
CIRS arts. 60 and 77 from 2011-01-01), 90 (50 % autonomous taxation of 2010 bonuses), 102 (ISP additional: 0,005 €/l and
0,0025 €/l, fund revenue capped at 30 000 000 €), 112 (bounds of the authorization for youth public-debt instruments),
113 (bounds of the SME listing authorization), 116 (RFAI 2009 until 2010-12-31), 124 (arbitration authorization: six-month
deadline with one reasoned extension, appeal to the Constitutional Court only in the two listed cases), 128 (90-day
authorization), 130 (180-day authorization; old circulation regime until 2010-12-31), 131 (RERT II: scope, 5 % rate,
valuation, effects, deadlines, 50 % surcharge), 135 (bounds of the IVA/ISV authorization; neutrality), 149 (Turismo de
Portugal: 14 000 000 € and 17 500 000 €), 152 (SNS growth caps: inflation + 1 / + 2 points; n.º 4 until end 2010),
158 (30-day transfer after notice), 159 (five-year prescription of judicial deposits), 161 (notaries' licence of up to
three years), 167 (electric-vehicle incentives: 5 000 € for the first 5 000 cars until end 2012, 1 500 € scrappage,
fleet majoração up to 50 % in 2010).

Triaged: art. 136 (superseded: one report due by the end of June 2010).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages of money are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent); the statute never says how to round. Art. 102 per-litre amounts are in units of
  10⁻² cent (0,005 € = 50, 0,0025 € = 25).
* Judgments ("condições dos mercados", "devidamente fundamentada", eligibility under the FGD/SII rules, GAFI listing) are
  `Bool` inputs. Values from other acts (the EBF art. 21 n.º 2 ceiling, the previous maximum licence of DL 26/2004, the
  forecast inflation) are parameters.
* The two limits of art. 71 n.º 1 (17 414 000 000 €, read from the DB) and art. 79 are defined locally.
* Art. 77 n.º 5: an increase `x ≤ 1 500 000 000 €` for the FRDP operations reduces the art. 79 limit by `x`; the
  combined art. 71 + 79 ceiling is then unchanged (`n5_teto_global_invariante`).
* Art. 81 n.º 2: recovery = min(250 000 €, max(0, nominal value at 2008-11-24 − total received)).
* Art. 90: "parcela superior a 25 % da remuneração anual": the annual remuneration is an input (the text does not say
  whether it includes the bonus); both thresholds are strict.
* Art. 128 n.º 4 / 130 n.º 4: the act enters into force the day after publication (art. 176; published 2010-04-28 per the
  DB header), i.e. 2010-04-29. The 90 / 180 days are counted excluding that first day, so the last day is entry + 90 /
  + 180 days. Art. 130 does not say from when its 180 days run; read from entry into force.
* Art. 131 (RERT II art. 2 n.º 2 c)): the clause "quando se trate de elementos ... fora da União Europeia ou fora do
  espaço económico europeu" is read as limiting the duty to repatriate (`repatriacaoExigida`); `repatriacaoExigidaAlt`
  reads it as qualifying only the branch alternative, so repatriation is always required. `rert_c_leituras_diferem`
  gives the case. Working days are those of `calendario`.
* Art. 131 (RERT II art. 4): the effects need the repatriation only where art. 2 n.º 2 c) requires
  it (`efeitosRERT`). The other reading, by the letter of art. 4 n.º 1, «A declaração e o pagamento
  referidos no n.º 2 do artigo 2.º produzem», never needs it (`efeitosRERTLiteral`).
  `efeitos_rert_leituras_diferem` gives the case.
* Art. 158 n.º 2: the 30 days are consecutive, by the Código Civil, art. 279, and pass a Sunday or
  holiday, because the transfer is the duty of a depositary, not a step of an administrative
  procedure. The other reading: working days, by the Código do Procedimento Administrativo, art. 87.
* Art. 159: the five years end on the corresponding day (`Law.Prazos.addMonths`), passed from a
  Sunday or holiday (Código Civil arts. 279 e) and 296). The other readings: a prescription is a
  duration, and its end does not pass; or, as the refund is asked for in court proceedings, the
  judicial holidays move it too.
* Art. 161: "no ano em curso e nos dois anos subsequentes" = licences exercised in 2010, 2011, 2012.
  The retroactivity to 2010-02-15 is read either as not restricting that set (`duracaoMaxima161`) or
  as excluding licences exercised from 1 January to 14 February 2010 (`duracaoMaxima161Retro`);
  `n161_leituras_diferem`. Later Budgets allowed one more extension of two years, which the module
  does not apply: Lei 66-B/2012, art. 55, Lei 83-C/2013, art. 53, Lei 82-B/2014, art. 52, and Lei
  7-A/2016, art. 24.

## Notes (not findings)
* Art. 73 n.º 1 a) cites "artigos 71.º e 79.º": their sum is 26 560 200 000 € (`limite_global_71_79`).
* Art. 77 n.º 4 a): the derivatives balance is "sempre inscrito em rubrica da despesa", so a net gain appears as a
  negative expense (`n4a_negativo_sse_ganho`).
* Art. 88: the 2 500 € cap binds exactly from 25 000 € of gross income per category (`n88_teto_vincula_sse`).
* Art. 90 has a cliff at 27 500 €: one cent more of bonus triggers 50 % on the whole bonus (`n90_degrau`). Design, not
  an error.
* Art. 131 (RERT II art. 5): payment may lawfully fall after the 2010-12-16 declaration deadline, within 10 working days
  of receipt (`rert_pagamento_apos_prazo`).
* Art. 135: the 20 % ISV increase compensates the exclusion of ISV from the IVA base exactly when the IVA rate is 20 %
  (`n135_neutro_sse_taxa_20`); the IVA rate in force is not stated in this article.
* Art. 149 n.º 1: 14 000 000 € is called the remainder of 30 000 000 €, implying 16 000 000 € used in 2009.
* Art. 167 n.º 1 b): the 1 500 € scrappage incentive has neither a cap on the number of cars nor a deadline nor the
  "particulares" restriction of a); a) costs at most 25 000 000 € (5 000 × 5 000 €); one purchase gets at most 6 500 € (`n167_maximo_por_compra`).

## Findings
None.

## Left out
Art. 73 n.º 1 (operations listed as examples); art. 77 n.os 1 to 3 (authorizations without a decidable condition),
n.º 4 d); art. 81 n.º 1 "nos termos ... por despacho"; art. 102 n.º 2 (the additional is part of, not on top of, the
art. 101 rates); art. 112 c) and 113 n.º 3 (definitions by reference); art. 124 n.os 1 to 3, n.º 4 a) to f), i) to q);
art. 128 n.os 1 to 3; art. 130 n.os 1 to 3 a) to f); RERT II arts. 4 n.º 1 b), c), 5 n.os 1, 4, 5; art. 135 n.os 3, 4;
art. 152 n.º 2.
-/

namespace Law.Acts.Lei_3_B_2010.P014

open Law
open Law.Prazos (calendario ccEnd cpaEnd passaFim)

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Units of 10⁻⁵ cent from cents (for comparing with `Law.scaled`). -/
def x5 (c : Cents) : Int := c * 100000

/-- The `n`-th working day after `d`. -/
def addDiasUteis (d : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false d.toDays n)

/-! ## Arts. 71, 79, 73, 77: borrowing ceilings -/

/-- Source: Lei 3-B/2010 [decreto] art. 71 n.º 1 (vigor 1900-01-01). Maximum increase of the direct global net debt:
17 414 000 000 €. -/
def limite71 : Cents := 17414000000 * 100

/-- Source: Lei 3-B/2010 [decreto] art. 79 (vigor 1900-01-01). Exceptional extra increase of the direct global net
debt, 9 146 200 000 €, added to the art. 71 maximum. -/
def limite79 : Cents := 9146200000 * 100

/-- Source: Lei 3-B/2010 [decreto] art. 79 (vigor 1900-01-01). Combined ceiling: the art. 79 amount "acresce ao
montante máximo referido no artigo 71.º". -/
def limiteGlobal : Cents := limite71 + limite79

theorem limite_global_71_79 : limiteGlobal = 26560200000 * 100 := by decide

/-- An amortization of public debt made during the year. -/
structure Amortizacao where
  /-- `true`: at maturity; `false`: early, for debt-management convenience. -/
  noVencimento : Bool
  valorContratual : Cents
  custoAquisicaoMercado : Cents
  /-- Made by the FRDP as application of privatization revenue (n.º 2). -/
  frdpPrivatizacoes : Bool

/-- Source: Lei 3-B/2010 [decreto] art. 73 n.º 1 b) (vigor 1900-01-01). Value counted: contractual at maturity, market
acquisition cost when early. -/
def valorAmortizacao (a : Amortizacao) : Cents :=
  if a.noVencimento then a.valorContratual else a.custoAquisicaoMercado

/-- Source: Lei 3-B/2010 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Amortizations counted under n.º 1 b): FRDP
amortizations financed by privatization revenue are excluded. -/
def amortizacoesRelevantes : List Amortizacao → Cents
  | [] => 0
  | a :: as => (if a.frdpPrivatizacoes then 0 else valorAmortizacao a) + amortizacoesRelevantes as

/-- Source: Lei 3-B/2010 [decreto] art. 73 n.º 1 (vigor 1900-01-01). Ceiling on the net issue proceeds: limits of
arts. 71 and 79 (a), relevant amortizations (b), other debt-reducing operations at market cost (c). `lim79` is the art.
79 limit as possibly reduced under art. 77 n.º 5. -/
def tetoEmissao73 (lim79 : Cents) (amort : List Amortizacao) (outrasReducoes : Cents) : Cents :=
  limite71 + lim79 + amortizacoesRelevantes amort + outrasReducoes

/-- Source: Lei 3-B/2010 [decreto] art. 73 n.º 3 (vigor 1900-01-01). Loans and operations under n.º 1: term at most
50 years. -/
def prazoMaxAnos73 : Nat := 50

/-- Source: Lei 3-B/2010 [decreto] art. 73 n.º 1 (vigor 1900-01-01). An overall issue programme is authorized when the
net proceeds (net of gains and losses) do not exceed the ceiling and every term is at most 50 years (n.º 3). -/
def emissaoAutorizada73 (lim79 : Cents) (amort : List Amortizacao) (outras produtoLiquido : Cents)
    (prazosAnos : List Nat) : Bool :=
  decide (produtoLiquido ≤ tetoEmissao73 lim79 amort outras) && prazosAnos.all (· ≤ prazoMaxAnos73)

/-- An FRDP privatization amortization never raises the ceiling. -/
theorem n2_frdp_nao_conta (a : Amortizacao) (as : List Amortizacao) (h : a.frdpPrivatizacoes = true) :
    amortizacoesRelevantes (a :: as) = amortizacoesRelevantes as := by
  simp [amortizacoesRelevantes, h]

/-- Source: Lei 3-B/2010 [decreto] art. 77 n.º 5 (vigor 1900-01-01). Cap on the net-debt increase needed for the FRDP
operations of n.º 3 that is offset against art. 79: 1 500 000 000 €. -/
def tetoFRDP77 : Cents := 1500000000 * 100

/-- Source: Lei 3-B/2010 [decreto] art. 77 n.º 5 (vigor 1900-01-01). The art. 79 limit after an FRDP increase `x`
(reduced "na mesma medida"); `none` when `x` exceeds 1 500 000 000 € (not covered by n.º 5). -/
def limite79Reduzido (x : Cents) : Option Cents :=
  if 0 ≤ x ∧ x ≤ tetoFRDP77 then some (limite79 - x) else none

/-- Art. 77 n.º 5: within the cap, art. 71 limit + reduced art. 79 limit + the FRDP increase equals the original
combined ceiling. -/
theorem n5_teto_global_invariante (x : Cents) (h0 : 0 ≤ x) (h : x ≤ tetoFRDP77) :
    ∃ l, limite79Reduzido x = some l ∧ limite71 + l + x = limiteGlobal := by
  refine ⟨limite79 - x, ?_, ?_⟩
  · simp [limite79Reduzido, h0, h]
  · simp only [limiteGlobal]; unfold Cents at *; omega

/-- Source: Lei 3-B/2010 [decreto] art. 77 n.º 4 a) (vigor 1900-01-01). Derivatives: expenses net of receipts, the
balance always booked as an expense item (negative when receipts exceed expenses). -/
def rubricaDespesaDerivados (despesas receitas : Cents) : Cents := despesas - receitas

/-- Source: Lei 3-B/2010 [decreto] art. 77 n.º 4 b) (vigor 1900-01-01). Interest expense of the direct debt booked net
of interest receipts from issue and management (b) and from investing treasury surpluses and treasury advances (c, n.º
4 c)). -/
def despesaJurosLiquida (despesaJuros receitasEmissaoGestao receitasExcedentesAdiantamentos : Cents) : Cents :=
  despesaJuros - receitasEmissaoGestao - receitasExcedentesAdiantamentos

theorem n4a_negativo_sse_ganho (d r : Cents) : rubricaDespesaDerivados d r < 0 ↔ d < r := by
  simp only [rubricaDespesaDerivados]; unfold Cents at *; omega

/-! ## Arts. 74, 75 -/

/-- Source: Lei 3-B/2010 [decreto] art. 74 n.º 1 (vigor 1900-01-01). Unhedged currency exposure (n.º 2: liabilities,
including loan-linked derivatives, whose FX risk is not hedged) at most 10 % of the direct public debt, at every
moment. -/
def exposicaoCambialPermitida (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (x5 exposicaoNaoCoberta ≤ scaled dividaDireta 10000)

/-- Source: Lei 3-B/2010 [decreto] art. 75 (vigor 1900-01-01). Outstanding floating debt at every moment at most
25 000 000 000 €. -/
def dividaFlutuantePermitida (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ 25000000000 * 100)

/-! ## Art. 81: BPP clients -/

/-- Source: Lei 3-B/2010 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Ceiling per account holder: 250 000 €. -/
def tetoRecuperacao81 : Cents := 250000 * 100

/-- Source: Lei 3-B/2010 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Recovery for a holder of "retorno absoluto"
accounts who participates in the special fund and meets the FGD/SII eligibility criteria (n.º 1): the shortfall
between the nominal value at 2008-11-24 and everything received, capped at 250 000 €. -/
def recuperacao81 (titularRetornoAbsoluto participanteFEI elegivelFGDSII : Bool)
    (valorNominal20081124 totalRecebido : Cents) : Cents :=
  if titularRetornoAbsoluto && participanteFEI && elegivelFGDSII then
    min tetoRecuperacao81 (max 0 (valorNominal20081124 - totalRecebido))
  else 0

/-- Source: Lei 3-B/2010 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Tax acquisition value of the fund units on sale or
redemption: the amount of the applications converted into units. -/
def valorAquisicaoFiscal81 (aplicacoesConvertidas : Cents) : Cents := aplicacoesConvertidas

/-- Art. 81: never over-compensates, and never above 250 000 €. -/
theorem n81_sem_sobrecompensacao (a b c : Bool) (v r : Cents) (hv : r ≤ v) :
    r + recuperacao81 a b c v r ≤ v ∧ recuperacao81 a b c v r ≤ tetoRecuperacao81 := by
  unfold recuperacao81 tetoRecuperacao81
  unfold Cents at *; split <;> constructor <;> omega

/-! ## Art. 88: IRS of disabled taxpayers in 2010 -/

/-- Source: Lei 3-B/2010 [decreto] art. 88 n.º 2 (vigor 1900-01-01). Excluded part of gross income of category A, B or
H (10 %, n.º 1), capped at 2 500 € per category in 2010; units 10⁻⁵ cent. -/
def parteExcluida88 (bruto : Cents) : Int := min (scaled bruto 10000) (x5 (2500 * 100))

/-- Source: Lei 3-B/2010 [decreto] art. 88 n.º 1 (vigor 1900-01-01). Gross income of a category A, B or H counted for
IRS (units 10⁻⁵ cent): 90 % for a disabled taxpayer in 2010, within the n.º 2 cap; otherwise the whole. -/
def rendimentoConsiderado88 (deficiente : Bool) (ano : Nat) (bruto : Cents) : Int :=
  if deficiente && ano == 2010 then x5 bruto - parteExcluida88 bruto else x5 bruto

/-- Source: Lei 3-B/2010 [decreto] art. 88 n.º 3 (vigor 1900-01-01). The deadlines of CIRS arts. 60 and 77 as amended
by this law apply from 2011-01-01. -/
def novosPrazosCIRSAplicaveis (d : Date) : Bool := decide (⟨2011, 1, 1⟩ ≤ d)

theorem n88_teto_vincula_sse (b : Cents) :
    parteExcluida88 b = x5 250000 ↔ 2500000 ≤ b := by
  unfold parteExcluida88 scaled x5; unfold Cents at *; omega

theorem n88_monotono (b b' : Cents) (h : b ≤ b') (def_ : Bool) (ano : Nat) :
    rendimentoConsiderado88 def_ ano b ≤ rendimentoConsiderado88 def_ ano b' := by
  unfold rendimentoConsiderado88 parteExcluida88 scaled x5
  unfold Cents at *; split <;> omega

/-! ## Art. 90: autonomous taxation of bonuses -/

/-- Source: Lei 3-B/2010 [decreto] art. 90 (vigor 1900-01-01). Autonomous IRC charge (units 10⁻⁵ cent) at 50 % on
bonuses and variable pay paid or computed in 2010 by credit institutions and financial companies to directors or
managers, when they exceed 25 % of the annual remuneration and 27 500 €. -/
def tributacaoAutonoma90 (instFinanceira administradorGerente : Bool) (ano : Nat)
    (bonus remuneracaoAnual : Cents) : Int :=
  if instFinanceira && administradorGerente && ano == 2010 &&
      decide (bonus * 100 > remuneracaoAnual * 25) && decide (bonus > 27500 * 100)
  then scaled bonus 50000 else 0

/-- With a yearly remuneration below 110 000,04 €, one cent above 27 500 € of bonus taxes the whole
bonus. -/
theorem n90_degrau (remuneracaoAnual : Cents) (h : remuneracaoAnual < 11000004) :
    tributacaoAutonoma90 true true 2010 2750000 remuneracaoAnual = 0 ∧
    tributacaoAutonoma90 true true 2010 2750001 remuneracaoAnual = scaled 2750001 50000 := by
  unfold tributacaoAutonoma90
  unfold Cents at *
  constructor
  · simp
  · have : (2750001 : Int) * 100 > remuneracaoAnual * 25 := by omega
    simp only [this]
    simp

/-! ## Art. 102: ISP additional -/

/-- Source: Lei 3-B/2010 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Additional per litre in 2010, in 10⁻² cent:
0,005 € for petrol, 0,0025 € for road diesel and coloured/marked diesel. -/
def adicionalPorLitro (gasolina : Bool) : Int := if gasolina then 50 else 25

/-- Source: Lei 3-B/2010 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Annual revenue of the DL 63/2004 fund (10⁻²
cent): the additional collected, up to 30 000 000 € a year. -/
def receitaFundo102 (litrosGasolina litrosGasoleo : Nat) : Int :=
  min (litrosGasolina * adicionalPorLitro true + litrosGasoleo * adicionalPorLitro false) (30000000 * 10000)

theorem n102_receita_limitada (g d : Nat) : receitaFundo102 g d ≤ 30000000 * 10000 := by
  unfold receitaFundo102; omega

/-! ## Art. 112: youth public-debt instruments (authorization) -/

/-- Source: Lei 3-B/2010 [decreto] art. 112 a) (vigor 1900-01-01). IRS deduction authorized: 20 % of amounts applied in
the year by a family member, within the EBF art. 21 n.º 2 ceiling (parameter); units 10⁻⁵ cent. -/
def deducao112 (aplicado limiteEBF21n2 : Cents) : Int := min (scaled aplicado 20000) (x5 limiteEBF21n2)

/-- Source: Lei 3-B/2010 [decreto] art. 112 b) (vigor 1900-01-01). A redemption regime is within the authorization when
the taxable base is at most two fifths of the income and the autonomous rate at most 20 % (exemption allowed). -/
def regimeResgateAutorizado (rendimento materiaColetavel : Cents) (taxa : Rate) : Bool :=
  decide (materiaColetavel * 5 ≤ rendimento * 2) && decide (taxa ≤ 20000)

/-! ## Art. 113: SMEs with dispersed capital (authorization) -/

/-- Source: Lei 3-B/2010 [decreto] art. 113 n.º 2 a) (vigor 1900-01-01). An IRC majoração of listing costs is within
the authorization: at most 200 %, for costs incurred in the admission period, the previous or the next one, claimed
from the admission period on. -/
def majoracaoListagemAutorizada (majoracao : Rate) (periodoAdmissao periodoGasto periodoDeducao : Nat) : Bool :=
  decide (majoracao ≤ 200000) && decide (periodoGasto + 1 ≥ periodoAdmissao) &&
    decide (periodoGasto ≤ periodoAdmissao + 1) && decide (periodoAdmissao ≤ periodoDeducao)

/-- Source: Lei 3-B/2010 [decreto] art. 113 n.º 2 b) (vigor 1900-01-01). Conditions: an SME dispersing at least 25 % of
its capital, not in a period of indirect assessment, and the cumulated benefits (with Lei 67-A/2007 art. 81 and the
interior benefits) at most 200 000 € over three years. -/
def incentivoPMEAplicavel (pme metodosIndiretos : Bool) (capitalDisperso : Rate)
    (beneficiosTresAnos : Cents) : Bool :=
  pme && !metodosIndiretos && decide (capitalDisperso ≥ 25000) && decide (beneficiosTresAnos ≤ 200000 * 100)

/-- Source: Lei 3-B/2010 [decreto] art. 113 n.º 2 c) (vigor 1900-01-01). IRS deduction authorized (10⁻⁵ cent): up to
25 % of amounts applied in listed SME shares or national securities funds, at most 500 €, for at most five years. -/
def deducao113 (anoVigencia : Nat) (aplicado : Cents) : Int :=
  if 1 ≤ anoVigencia ∧ anoVigencia ≤ 5 then min (scaled aplicado 25000) (x5 (500 * 100)) else 0

/-! ## Art. 116 -/

/-- Source: Lei 3-B/2010 [decreto] art. 116 (vigor 1900-01-01). RFAI 2009 (Lei 10/2009 art. 13) stays in force until
2010-12-31. -/
def rfai2009EmVigor (d : Date) : Bool := decide (d ≤ ⟨2010, 12, 31⟩)

/-! ## Art. 124: tax arbitration (authorization) -/

/-- Source: Lei 3-B/2010 [decreto] art. 124 n.º 4 g) (vigor 1900-01-01). Months for the award and its notification from
the start of the arbitral process: six, extendable once by an identical period when duly reasoned. -/
def prazoSentencaMeses (prorrogacao fundamentada : Bool) : Nat :=
  if prorrogacao && fundamentada then 12 else 6

/-- Source: Lei 3-B/2010 [decreto] art. 124 n.º 4 h) (vigor 1900-01-01). The award is as a rule unappealable; appeal to
the Constitutional Court only where it refuses a norm as unconstitutional or applies a norm whose unconstitutionality
was raised. -/
def sentencaRecorrivelTC (recusaNormaInconstitucional aplicaNormaArguida : Bool) : Bool :=
  recusaNormaInconstitucional || aplicaNormaArguida

/-- Source: Lei 3-B/2010 [decreto] art. 124 n.º 4 e) (vigor 1900-01-01). Default tribunal: three arbitrators, one
designated by each party and the president by those two. -/
def arbitrosRegra : Nat := 3

/-! ## Arts. 128, 130: duration of authorizations -/

/-- Source: Lei 3-B/2010 [decreto] art. 176 (vigor 1900-01-01). Entry into force: day after publication (2010-04-28,
DB header). -/
def entradaEmVigor : Date := Date.addDays ⟨2010, 4, 28⟩ 1

/-- Source: Lei 3-B/2010 [decreto] art. 128 n.º 4 (vigor 1900-01-01). The CPTA authorization lasts 90 days counted from
entry into force. -/
def autorizacao128Vigente (d : Date) : Bool :=
  decide (entradaEmVigor ≤ d) && decide (d ≤ entradaEmVigor.addDays 90)

/-- Source: Lei 3-B/2010 [decreto] art. 130 n.º 4 (vigor 1900-01-01). The CIEC authorization lasts 180 days (read from
entry into force). -/
def autorizacao130Vigente (d : Date) : Bool :=
  decide (entradaEmVigor ≤ d) && decide (d ≤ entradaEmVigor.addDays 180)

/-- Source: Lei 3-B/2010 [decreto] art. 130 n.º 3 g) (vigor 1900-01-01). Duty-suspended movements may follow Directive
92/12/CEE and DL 566/99 until 2010-12-31. -/
def circulacaoRegimeAntigoPermitida (d : Date) : Bool := decide (d ≤ ⟨2010, 12, 31⟩)

theorem n128_ultimo_dia : entradaEmVigor.addDays 90 = ⟨2010, 7, 28⟩ := by decide +kernel
theorem n130_ultimo_dia : entradaEmVigor.addDays 180 = ⟨2010, 10, 26⟩ := by decide +kernel

/-! ## Art. 131: RERT II -/

/-- Kind of asset (RERT II arts. 1 and 3). -/
inductive Ativo
  | deposito | instrumentoCotado | uPOICNaoCotada | seguroVidaFundo | capitalizacaoVida | outro
  deriving DecidableEq, Repr

/-- An asset abroad at 2009-12-31. -/
structure ElementoRERT where
  tipo : Ativo
  /-- Balance, last quote, redemption value or capitalized value at 2009-12-31, per type. -/
  valorReferencia : Cents
  valorImpostoSelo : Cents
  custoAquisicao : Cents
  paisNaoCooperanteGAFI : Bool
  dentroUEouEEE : Bool

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 1: applies to the listed financial assets
outside Portugal at 2009-12-31, except those in GAFI non-cooperative countries (n.º 2). -/
def abrangidoRERT (e : ElementoRERT) : Bool := !e.paisNaoCooperanteGAFI

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 3: value at 2009-12-31 by type; e) in the
other cases, the larger of the Stamp Duty value and the acquisition cost. -/
def valorRERT (e : ElementoRERT) : Cents :=
  match e.tipo with
  | .outro => max e.valorImpostoSelo e.custoAquisicao
  | _ => e.valorReferencia

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 2 n.º 2 b): amount payable, 5 % of the
declared value (10⁻⁵ cent); not deductible from any other tax (n.º 3). -/
def importanciaRERT (es : List ElementoRERT) : Int :=
  scaled ((es.filter abrangidoRERT).map valorRERT).sum 5000

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 2 n.º 2 c), reading A: repatriation to a
Portuguese account is required for assets outside the EU / EEA. -/
def repatriacaoExigida (e : ElementoRERT) : Bool := !e.dentroUEouEEE

/-- Reading B of RERT II art. 2 n.º 2 c): repatriation always required (the EU/EEA clause qualifies only the branch). -/
def repatriacaoExigidaAlt (_e : ElementoRERT) : Bool := true

theorem rert_c_leituras_diferem :
    ∃ e, repatriacaoExigida e ≠ repatriacaoExigidaAlt e :=
  ⟨⟨.deposito, 0, 0, 0, false, true⟩, by decide⟩

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 5 n.os 2, 3: declaration by 2010-12-16;
payment at delivery or within 10 working days of receipt. -/
def declaracaoPagamentoTempestivos (entrega pagamento : Date) : Bool :=
  decide (entrega ≤ ⟨2010, 12, 16⟩) && decide (entrega ≤ pagamento) &&
    decide (pagamento ≤ addDiasUteis entrega 10)

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 5 n.os 6, 7: a bank other than the Banco de
Portugal forwards the declaration within 10 working days of delivery and the money within 10 working days of payment. -/
def remessaBancoTempestiva (entrega pagamento remessaDecl remessaFundos : Date) : Bool :=
  decide (remessaDecl ≤ addDiasUteis entrega 10) &&
    decide (remessaFundos ≤ addDiasUteis pagamento 10)

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II arts. 1 and 4, by the
letter: declaration and payment extinguish the tax obligations of periods ended by 2009-12-31,
unless a procedure covering such assets had started and was known to the taxpayer at the declaration
date (n.º 2). -/
def efeitosRERTLiteral (e : ElementoRERT) (declarouEPagou procedimentoConhecidoPrevio : Bool)
    (fimPeriodo : Date) : Bool :=
  abrangidoRERT e && declarouEPagou && !procedimentoConhecidoPrevio &&
    decide (fimPeriodo ≤ ⟨2009, 12, 31⟩)

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II arts. 2 n.º 2 c) and 4: the
same effects, with the repatriation where it is required. -/
def efeitosRERT (e : ElementoRERT) (declarouEPagou repatriou procedimentoConhecidoPrevio : Bool)
    (fimPeriodo : Date) : Bool :=
  (!repatriacaoExigida e || repatriou) &&
    efeitosRERTLiteral e declarouEPagou procedimentoConhecidoPrevio fimPeriodo

/-- A deposit in France, declared and paid, that stayed there: the obligations are extinguished. -/
example :
    let deposito : ElementoRERT := ⟨.deposito, 100, 0, 0, false, true⟩
    efeitosRERT deposito true false false ⟨2009, 12, 31⟩ = true := by decide

/-- The readings differ for a deposit outside the EU and the EEA, declared and paid, but not
repatriated. -/
theorem efeitos_rert_leituras_diferem :
    let deposito : ElementoRERT := ⟨.deposito, 100, 0, 0, false, false⟩
    efeitosRERT deposito true false false ⟨2009, 12, 31⟩ = false ∧
      efeitosRERTLiteral deposito true false ⟨2009, 12, 31⟩ = true := by decide

/-- Source: Lei 3-B/2010 [decreto] art. 131 (vigor 1900-01-01). RERT II art. 6: for undeclared, omitted or inaccurate
assets, the tax due on their income is increased by 50 %. -/
def impostoMajorado (impostoDevido : Cents) : Int := x5 impostoDevido + scaled impostoDevido 50000

/-- A declaration delivered on the last day, 16 December 2010, can be paid until the 30th. -/
theorem rert_pagamento_apos_prazo :
    declaracaoPagamentoTempestivos ⟨2010, 12, 16⟩ ⟨2010, 12, 30⟩ = true ∧
      declaracaoPagamentoTempestivos ⟨2010, 12, 16⟩ ⟨2010, 12, 31⟩ = false := by decide +kernel

/-! ## Art. 135: IVA / ISV (authorization) -/

/-- Source: Lei 3-B/2010 [decreto] art. 135 n.º 1 a) (vigor 1900-01-01). Tax on a car before: ISV plus IVA on price
plus ISV (10⁻⁵ cent). -/
def cargaAntes135 (preco isv : Cents) (taxaIVA : Rate) : Int := x5 isv + (preco + isv) * taxaIVA

/-- Source: Lei 3-B/2010 [decreto] art. 135 n.º 1 b) (vigor 1900-01-01). Tax after: ISV raised by 20 %, IVA on the price
only. -/
def cargaDepois135 (preco isv : Cents) (taxaIVA : Rate) : Int := x5 isv + scaled isv 20000 + preco * taxaIVA

/-- Art. 135 n.º 2 (neutrality): for a car with ISV, the change is neutral iff the IVA rate is 20 %. -/
theorem n135_neutro_sse_taxa_20 (p s : Cents) (v : Rate) (hs : s ≠ 0) :
    cargaAntes135 p s v = cargaDepois135 p s v ↔ v = 20000 := by
  unfold cargaAntes135 cargaDepois135 scaled x5
  unfold Cents Rate at *
  rw [Int.add_mul]
  constructor
  · intro h
    have h2 : s * v = s * 20000 := by omega
    exact Int.eq_of_mul_eq_mul_left hs h2
  · intro h; subst h; omega

/-! ## Art. 149 -/

/-- Source: Lei 3-B/2010 [decreto] art. 149 n.º 1 (vigor 1900-01-01). Turismo de Portugal may use its balance up to
14 000 000 € for the Investment and Employment Initiative (n.º 1) and up to 17 500 000 € under DL 15/2003 art. 4 n.º 1
(n.º 2). -/
def usoSaldoAutorizado149 (usoIIE usoDL15 : Cents) : Bool :=
  decide (0 ≤ usoIIE) && decide (usoIIE ≤ 14000000 * 100) && decide (0 ≤ usoDL15) &&
    decide (usoDL15 ≤ 17500000 * 100)

/-! ## Art. 152: SNS -/

/-- Source: Lei 3-B/2010 [decreto] art. 152 n.º 1 (vigor 1900-01-01). Growth of expense within forecast 2010 inflation
plus `pontos` (1 point for MCDT conventions, n.º 1; 2 points for hospital pharmaceuticals and clinical consumables,
n.º 3). -/
def crescimentoDentroLimite (anterior atual : Cents) (inflacao pontos : Rate) : Bool :=
  decide ((atual - anterior) * cem ≤ anterior * (inflacao + pontos))

/-- Source: Lei 3-B/2010 [decreto] art. 152 n.º 1 (vigor 1900-01-01). MCDT conventions: inflation + 1 point. -/
def limiteMCDT (anterior atual : Cents) (inflacao : Rate) : Bool :=
  crescimentoDentroLimite anterior atual inflacao 1000

/-- Source: Lei 3-B/2010 [decreto] art. 152 n.º 3 (vigor 1900-01-01). Hospital pharmaceuticals: inflation + 2 points. -/
def limiteHospitalar (anterior atual : Cents) (inflacao : Rate) : Bool :=
  crescimentoDentroLimite anterior atual inflacao 2000

/-- Source: Lei 3-B/2010 [decreto] art. 152 n.º 4 (vigor 1900-01-01). The DL 1/2005 art. 14 transitional regime does
not apply to health-information-network contracts in execution until the end of 2010. -/
def regimeTransitorioAplicavel (contratoRIS : Bool) (d : Date) : Bool :=
  !(contratoRIS && decide (d ≤ ⟨2010, 12, 31⟩))

theorem n152_hospitalar_mais_largo (a b : Cents) (i : Rate) (ha : 0 ≤ a)
    (h : limiteMCDT a b i = true) : limiteHospitalar a b i = true := by
  simp only [limiteMCDT, limiteHospitalar, crescimentoDentroLimite, decide_eq_true_eq] at *
  unfold Cents Rate at *
  have : a * (i + 1000) ≤ a * (i + 2000) := Int.mul_le_mul_of_nonneg_left (by omega) ha
  omega

/-! ## Arts. 158, 159: judicial deposits -/

/-- Source: Lei 3-B/2010 [decreto] art. 158 n.º 2 (vigor 1900-01-01). Last day for the CGD to transfer later-found
deposits after IGFIJ's notice: 30 days. -/
def prazoTransferencia158 (notificacao : Date) : Date :=
  Date.ofDays (ccEnd calendario notificacao.toDays 30)

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : prazoTransferencia158 ⟨2010, 6, 4⟩ = ⟨2010, 7, 5⟩ := by decide +kernel

/-- Source: Lei 3-B/2010 [decreto] art. 159 n.º 1 (vigor 1900-01-01). The right to the refund of judicial deposits is
prescribed after five years from the holder's notice of the right, the end passed from a Sunday or
holiday, unless a special law provides otherwise; prescribed sums go to IGFIJ (n.º 2). -/
def devolucaoPrescrita (leiEspecialContraria : Bool) (notificacao d : Date) : Bool :=
  !leiEspecialContraria && decide (passaFim (Law.Prazos.addMonths notificacao 60) < d)

/-- The five years end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : devolucaoPrescrita false ⟨2021, 3, 8⟩ ⟨2026, 3, 9⟩ = false ∧
    devolucaoPrescrita false ⟨2021, 3, 8⟩ ⟨2026, 3, 10⟩ = true := by
  decide +kernel

/-! ## Art. 161: notaries' licence -/

/-- Source: Lei 3-B/2010 [decreto] art. 161 (vigor 1900-01-01). Maximum licence in years for notaries and notary
officers exercising the DL 26/2004 right in 2010, 2011 or 2012: three years; otherwise the previous maximum
(parameter). -/
def duracaoMaxima161 (anterior : Nat) (exercicio : Date) : Nat :=
  if 2010 ≤ exercicio.y ∧ exercicio.y ≤ 2012 then 3 else anterior

/-- Source: Lei 3-B/2010 [decreto] art. 161 (vigor 1900-01-01). Reading with the retroactivity date as the start: only
licences exercised from 2010-02-15 to the end of 2012. -/
def duracaoMaxima161Retro (anterior : Nat) (exercicio : Date) : Nat :=
  if (⟨2010, 2, 15⟩ : Date) ≤ exercicio ∧ exercicio.y ≤ 2012 then 3 else anterior

theorem n161_leituras_diferem :
    duracaoMaxima161 2 ⟨2010, 1, 10⟩ ≠ duracaoMaxima161Retro 2 ⟨2010, 1, 10⟩ := by decide

/-! ## Art. 167: electric vehicles -/

/-- Source: Lei 3-B/2010 [decreto] art. 167 n.º 1 (vigor 1900-01-01). Incentive per purchase: 5 000 € to an individual
buying one of the first 5 000 new exclusively electric cars by the end of 2012 (a), plus 1 500 € for scrapping an
end-of-life light car in exchange for a new exclusively electric car, cumulable (b). -/
def incentivo167 (particular exclusivamenteEletrico novo abate : Bool) (ordem : Nat) (data : Date) : Cents :=
  (if particular && exclusivamenteEletrico && novo && decide (1 ≤ ordem) && decide (ordem ≤ 5000) &&
      decide (data ≤ ⟨2012, 12, 31⟩) then 500000 else 0) +
  (if abate && exclusivamenteEletrico && novo then 150000 else 0)

/-- Source: Lei 3-B/2010 [decreto] art. 167 n.º 2 (vigor 1900-01-01). Company purchases of fleets of exclusively electric
vehicles: IRC majoração of costs up to 50 % in 2010 (CIRC art. 34). -/
def majoracaoFrotaAutorizada (ano : Nat) (majoracao : Rate) : Bool := ano == 2010 && decide (majoracao ≤ 50000)

theorem n167_maximo_por_compra (p e n a : Bool) (o : Nat) (d : Date) :
    incentivo167 p e n a o d ≤ 650000 := by
  unfold incentivo167 Cents at *; split <;> split <;> omega

end Law.Acts.Lei_3_B_2010.P014
