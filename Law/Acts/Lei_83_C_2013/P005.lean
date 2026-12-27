import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 83-C/2013 (Orçamento do Estado para 2014) — batch 005

Context `decreto`, arts. 207, 225, 228, 230, 234, 236, 238, 239, 241, 244, 251, 253, 256, 257.

## Formalized
* art. 207: the extension of the EBF art. 36 benefit only takes effect after approval by the European Commission.
* art. 225: IVA refund of the IPSS and the Santa Casa in 2014 (50 %, or 100 % for the operations of art. 130 n.º 2 of
  Lei 55-A/2010).
* art. 228: the whole "regime" of the contribuição extraordinária sobre o setor energético (CESE), which the article
  approves as an embedded text with its own arts. 1.º to 13.º and annexes I and II. In the Lean model: subjects
  (regime 2.º), base of incidence (3.º, including the exclusions of n.º 14 to 17 and the regulated-asset comparison of
  n.º 4), exemptions (4.º), non-pass-through (5.º), rates (6.º), declaration deadlines (7.º), payment dates and late
  interest (8.º), the 3 % retention and earmarking (11.º n.º 4 and 7), non-deductibility (12.º) and the tariff-adjustment
  condition (13.º). Regime 1.º, 9.º and 10.º (object, infractions, subsidiary law) state no decidable rule.
* art. 230: IRS/IRC exemption of Schuldscheindarlehen interest and the deadline for the IGCP to check non-residence.
* art. 234 and 236: FIIAH/SIIAH deadline and the start of the three-year period.
* art. 238, 239, 241, 244: the limits that the legislative authorizations impose on the Government (penalty frames,
  maximum tax rates, ranges, duration).
* art. 251 n.º 2, 253, 256, 257: deadline of the report, ceiling of municipal budgeting of property sales, extension of
  temporary measures to the end of 2014, extension of Lei 11/2013.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). A contribution is `scaled base rate`, i.e. in units of 10⁻⁵
  cent; the statute does not say how to round, so no rounding is done.
* Everything the statute leaves to other acts or to documents missing from the DB text is an input: the formula of
  annex I (valor económico equivalente, "ver documento original"), the IOR formula of annex II ("ver documento
  original"), the ERSE regulated-asset value, the APA qualification, the licences of DL 172/2006, etc.
* Regime 3.º n.º 1: "respeitem, cumulativamente, a: a), b), c)" is read as the sum of the three kinds of asset
  (tangible, intangible other than industrial property, financial assets tied to concessions or licensed activities),
  not as their intersection.
* Regime 3.º n.º 14 to 17: the excluded amount is the qualifying investment expenditure (new, built or enlarged
  tangible fixed assets, in tax periods starting in 2024 or 2025 for n.º 14, and on or after 2026-01-01 for n.º 16).
  An expenditure that qualifies under both is excluded once. The exclusions are applied to the n.º 1 base; the
  regulated-asset value of n.º 4 is an input that the caller already nets of the exclusions of
  n.º 14 ("Para efeitos dos números anteriores") and n.º 16 ("dos n.os 1 a 13").
* Regime 3.º n.º 5: the reference date is 2014-01-01, or the first day of the economic year if later.
* Regime 6.º n.º 3: the number of equivalent hours of 1 January to 15 December 2014 is scaled by 365/349; the
  thresholds are tested by cross-multiplication, so no rounding of the quotient is needed.
* Regime 7.º n.os 5 and 6 and art. 230 n.º 2: "dias" are calendar days, the statute does not say
  otherwise, and an end on a Sunday or holiday passes to the next working day (DL 47344/1966
  [anexo] arts. 279 e) and 296; `Law.Prazos.fimDoPrazo`). Regional and municipal holidays are not
  in the calendar. The dates fixed by regime 7.º and 8.º are kept as printed.
* Art. 241 n.º 2 a) iii): "e ou" lets the fixed percentage be left out when the IRC on 1 % of the
  net result is used (`oicDentroDaAutorizacao`).
* Regime 11.º n.º 7: the 3 % is retained on each part of the product (the gas part of n.º 4 and the rest).
* Regime 12.º: the contribution, if booked as an expense, is added back to the accounting result.
* Art. 207: "após a aprovação" is read as from the date of approval on.
* Art. 236 n.º 2: for buildings bought before 2014-01-01 the three years start on 2014-01-01; otherwise on the
  acquisition date (art. 8 n.º 14 of the FIIAH regime is not in this batch, so only the start is modelled).
* Art. 253: "média aritmética simples das receitas arrecadadas ... nos últimos 36 meses" is read
  as the mean of the three years, the sum of the 36 months divided by three (`limiteAnual`),
  because it is compared with the budget of a year. The other reading, the mean of the 36 monthly
  receipts (`limiteMensal`), is also defined (`leituras_253_divergem`). `Lei_82_B_2014/P004` (art.
  253) and `Lei_7_A_2016/P026` (art. 64) follow the same reading.

## Findings
None.

## Observations (not findings)
* The dates of regime 3.º, 7.º and 8.º are those of the text. The note of the database on art. 228
  says that Lei n.º 73-A/2025 art. 92 keeps the contribution in 2026 and that "Todas as referências
  ao ano de 2015 consideram-se feitas ao ano de 2026, com exceção das que constam do n.º 1 do anexo
  i" and "A referência ao ano de 2017 constante do n.º 4 do artigo 7.º do regime considera-se feita
  ao ano de 2026". `prazoDeclaracao`, `datasPagamento` and `dataReferenciaAtivosRegulados` do not
  apply it. 30 May and 31 October 2026 are Saturdays and would not pass either.
* Regime 3.º n.os 9 and 10 speak of the "obrigação prevista" in n.º 8 and n.º 7 of art. 7.º and of
  "informação ali mencionada", but those numbers are about the assessment and its correction by the
  Autoridade Tributária; the duty to give information is in 7.º n.º 10. To the letter the payment
  on account of `acertoPagamentoPorConta` never arises. Likewise 3.º n.º 13 and 7.º n.º 5 cite
  n.º 3 of art. 3.º in rules on the regulated assets of n.º 4, with no effect on the result. Not a
  finding: the DB text mixes wordings.
* Annex II n.º 6 says "um barril de petróleo corresponde a 7,55 t". The relation is inverted: it is
  a tonne that has about 7,55 barrels. The conversion is not modelled.
* `refinaria_declaracao_antes_do_periodo`, `cicloCombinado_declaracao_depois_do_periodo`: not a
  finding, because the DB text mixes two wordings. Regime 7.º n.º 2 is printed with the date of 2014
  («até 20 de dezembro de 2014») and 6.º n.º 5 already with the period of 2015 («entre 1 de janeiro
  e 15 de dezembro de 2015»). Lei 82-B/2014 art. 238 changed both articles, and its 7.º n.º 2 says
  «até 20 de dezembro de 2015», after the period. Lei 33/2015, which also changed the regime, is not
  in the DB.
* `alinea_p_subsumida`, `n2_nao_altera_isencao`: not a finding, because alínea a) of regime 4.º n.º
  1 is printed in an old wording. Lei 71/2018 art. 313 n.º 2 excepts from a) the electricity «que se
  encontre abrangida por regimes de remuneração garantida», and Lei 2/2020 art. 376, which added p)
  and n.º 2, kept that alínea a) («Anterior alínea a) do corpo do artigo»). With it, p) exempts
  plants that a) does not, and the 60 MW limit of n.º 2 has effect. The theorems are about the
  printed wording.

## Left out
Annex I and II formulas (missing from the DB text); the barrel/tonne conversion of annex II n.º 6 and the monthly
publication of the IOR (annex II n.º 8, a working-day deadline); regime 7.º n.º 7, 9.º, 10.º and 3.º n.º 6, 8 (powers
and duties of the authorities, portarias); regime 11.º n.º 1 to 3, 5, 6 (purposes of the fund).
-/

namespace Law.Acts.Lei_83_C_2013.P005

open Law
open Law.Prazos (fimDoPrazo)

/-! ## Art. 207 -/

/-- The extension of the EBF art. 36 benefit only produces effects once the European Commission has
approved it (`aprovacao` is the date of approval, `none` if not yet approved). The 30 June 2014 ends
the extended benefit, and is not a limit on the approval: whether `d` is within the benefit is for
the caller.

Source: Lei 83-C/2013 [decreto] art. 207 (vigor 1900-01-01). -/
def prorrogacaoEBF36ProduzEfeitos (aprovacao : Option Date) (d : Date) : Bool :=
  match aprovacao with
  | some a => decide (a ≤ d)
  | none => false

/-! ## Art. 225 -/

/-- Source: Lei 83-C/2013 [decreto] art. 225 n.º 1 (vigor 1900-01-01). The rules of art. 65 n.º 2 of Lei 16/2001 and
art. 2 n.º 1 a) and b) of DL 20/90 are repristinated during 2014. -/
def repristinado (d : Date) : Bool := d.y == 2014

/-- Source: Lei 83-C/2013 [decreto] art. 225 n.º 2 (vigor 1900-01-01). Share of the IVA suportado that is refunded:
50 %, except for the operations of art. 130 n.º 2 of Lei 55-A/2010, which keep the right to the whole IVA (100 %). -/
def taxaRestituicaoIVA (operacaoArt130n2 : Bool) : Rate :=
  if operacaoArt130n2 then 100000 else 50000

/-- Source: Lei 83-C/2013 [decreto] art. 225 n.º 1 e n.º 2 (vigor 1900-01-01). Refund (units of 10⁻⁵ cent) for an
operation on date `d`: the operations of art. 130 n.º 2 keep their full refund whatever the date; the others get 50 %
only while the repristinated rules are in force (2014); `none` means this article gives no refund. -/
def restituicaoIVA (d : Date) (ivaSuportado : Cents) (operacaoArt130n2 : Bool) : Option Int :=
  if operacaoArt130n2 then some (scaled ivaSuportado (taxaRestituicaoIVA true))
  else if repristinado d then some (scaled ivaSuportado (taxaRestituicaoIVA false))
  else none

/-! ## Art. 228: CESE -/

/-! ### Regime 2.º: subjects -/

/-- Situations (on 2014-01-01) listed in regime 2.º. Alínea d) is revoked. -/
structure Sujeito where
  /-- domicílio fiscal, sede, direção efetiva ou estabelecimento estável em Portugal -/
  presencaEmPortugal : Bool
  /-- a) licença de exploração de centro eletroprodutor, fora dos Açores e da Madeira -/
  licencaExploracaoContinente : Bool
  /-- b) licença de produção (DL 172/2006) com vistoria nos termos do art. 21 n.º 5, fora dos Açores e da Madeira -/
  licencaProducaoComVistoriaContinente : Bool
  /-- c) concessionária de transporte ou distribuição de eletricidade -/
  concessionariaTransporteOuDistribuicaoEletricidade : Bool
  /-- e) licença de distribuição local de gás natural -/
  licencaDistribuicaoLocalGas : Bool
  /-- f) operador de refinação -/
  operadorRefinacao : Bool
  /-- g) operador de armazenamento de petróleo -/
  operadorArmazenamentoPetroleo : Bool
  /-- h) operador de transporte de petróleo que integra grupo de operadores de refinação ou armazenamento -/
  operadorTransportePetroleoDeGrupo : Bool
  /-- i) operador de distribuição de produtos de petróleo -/
  operadorDistribuicaoPetroleo : Bool
  /-- j) comercializador grossista de gás natural -/
  grossistaGas : Bool
  /-- k) comercializador grossista de petróleo -/
  grossistaPetroleo : Bool
  /-- l) comercializador grossista de eletricidade -/
  grossistaEletricidade : Bool
  /-- m) comercializador do SNGN (art. 39.º-A do DL 140/2006) -/
  comercializadorSNGN : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 2.º, alíneas a) a m)) (vigor 2026-01-01). A person is a sujeito
passivo if it has presence in Portugal and on 2014-01-01 was in at least one of the listed situations. -/
def Sujeito.passivo (s : Sujeito) : Bool :=
  s.presencaEmPortugal &&
  (s.licencaExploracaoContinente || s.licencaProducaoComVistoriaContinente ||
   s.concessionariaTransporteOuDistribuicaoEletricidade || s.licencaDistribuicaoLocalGas ||
   s.operadorRefinacao || s.operadorArmazenamentoPetroleo || s.operadorTransportePetroleoDeGrupo ||
   s.operadorDistribuicaoPetroleo || s.grossistaGas || s.grossistaPetroleo || s.grossistaEletricidade ||
   s.comercializadorSNGN)

/-! ### Regime 3.º: base of incidence -/

/-- An investment expenditure on an asset, with the facts that regime 3.º n.º 14 to 17 test. -/
structure Investimento where
  /-- first day of the tax period in which the expenditure is made -/
  inicioPeriodo : Date
  valor : Cents
  /-- ativo fixo tangível adquirido em estado de novo, construído ou na parte em que seja ampliado -/
  tangivelNovoOuAmpliado : Bool
  /-- n.º 14: qualified by the APA as a substantial contribution to one of the environmental objectives a) to f) -/
  qualificadoAPA : Bool
  /-- n.º 16: asset used in the electricity transport or distribution network -/
  afetoRedeEletrica : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 14 e 15) (vigor 2026-01-01). Excluded from the base: assets
qualified by the APA, counting only new/built/enlarged tangible assets, in tax periods starting in 2024 or 2025. -/
def Investimento.excluidoN14 (i : Investimento) : Bool :=
  i.qualificadoAPA && i.tangivelNovoOuAmpliado && (i.inicioPeriodo.y == 2024 || i.inicioPeriodo.y == 2025)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 16 e 17) (vigor 2026-01-01). Excluded from the base: assets of
the electricity transport and distribution network, counting only new/built/enlarged tangible assets, in tax periods
starting on or after 2026-01-01. -/
def Investimento.excluidoN16 (i : Investimento) : Bool :=
  i.afetoRedeEletrica && i.tangivelNovoOuAmpliado && decide ((⟨2026, 1, 1⟩ : Date) ≤ i.inicioPeriodo)

/-- Value of an investment that is left out of the base (once, even if it qualifies under n.º 14 and n.º 16). -/
def Investimento.valorExcluido (i : Investimento) : Cents :=
  if i.excluidoN14 || i.excluidoN16 then i.valor else 0

/-- Net asset values recognised in the accounts of the sujeito passivo. -/
structure Ativos where
  /-- a) ativos fixos tangíveis -/
  tangiveis : Cents
  /-- b) ativos intangíveis, except industrial property -/
  intangiveisSemPropriedadeIndustrial : Cents
  /-- c) ativos financeiros afetos a concessões ou a atividades licenciadas -/
  financeirosAfetos : Cents
  investimentosExcluiveis : List Investimento

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 5) (vigor 2026-01-01). Reference date of the asset value:
2014-01-01, or the first day of the economic year if that is later. -/
def dataReferenciaAtivos (inicioExercicio : Date) : Date :=
  if decide ((⟨2014, 1, 1⟩ : Date) < inicioExercicio) then inicioExercicio else ⟨2014, 1, 1⟩

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 12 e 13) (vigor 2026-01-01). Reference date of the regulated
asset value recognised by the ERSE. -/
def dataReferenciaAtivosRegulados : Date := ⟨2015, 1, 1⟩

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 1, 14 a 17) (vigor 2026-01-01). Base of n.º 1: the sum of the
three kinds of asset, less the exclusions of n.º 14 to 17 (never below zero). -/
def baseN1 (a : Ativos) : Cents :=
  max 0 (a.tangiveis + a.intangiveisSemPropriedadeIndustrial + a.financeirosAfetos
         - (a.investimentosExcluiveis.map Investimento.valorExcluido).sum)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 4) (vigor 2026-01-01). For regulated activities the base is
the regulated-asset value accepted by the ERSE when it exceeds the n.º 1 base, and the n.º 1 base otherwise. -/
def baseAtivosAtividadeRegulada (baseN1 valorAtivosRegulados : Cents) : Cents :=
  if baseN1 < valorAtivosRegulados then valorAtivosRegulados else baseN1

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 3 e 7) (vigor 2026-01-01). Excess of the take-or-pay
contracts' equivalent economic value: the positive difference between the value computed with the real information and
the value initially computed (annex I, not in the DB text, so both values are inputs). -/
def excedenteContratos (valorComInformacaoReal valorInicial : Cents) : Cents :=
  max 0 (valorComInformacaoReal - valorInicial)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 1 a 4) (vigor 2026-01-01). The three bases of the
contribution of a sujeito passivo: assets (n.º 1, or n.º 4 if regulated), contracts of alínea m) (n.º 2, only for a
comercializador do SNGN) and the excess of n.º 3 (only where n.º 3 applies). -/
structure Bases where
  ativos : Cents
  contratosTakeOrPay : Cents
  excedente : Cents

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 1 a 4) (vigor 2026-01-01). Builds the bases: n.º 2 applies
only to the SNGN seller; n.º 3 only if the excess is being applied. -/
def bases (s : Sujeito) (a : Ativos) (regulada : Bool) (valorAtivosRegulados valorEconomicoEquivalente : Cents)
    (excedenteApurado : Option Cents) : Bases :=
  { ativos := if regulada then baseAtivosAtividadeRegulada (baseN1 a) valorAtivosRegulados else baseN1 a
    contratosTakeOrPay := if s.comercializadorSNGN then valorEconomicoEquivalente else 0
    excedente := if s.comercializadorSNGN then excedenteApurado.getD 0 else 0 }

/-! ### Regime 4.º: exemptions -/

/-- A generation plant or activity with the facts that regime 4.º n.º 1 tests. -/
structure Atividade where
  producaoEletricidade : Bool
  /-- uses renewable sources (DL 172/2006 art. 2) -/
  renovavel : Bool
  hidroeletrico : Bool
  cogeracao : Bool
  /-- installed power in kW (20 MW = 20 000) -/
  potenciaKW : Nat
  /-- c) under the remuneration regime of art. 4 of DL 23/2010 -/
  regimeRemuneratorioDL23_2010 : Bool
  /-- d) licence or contractual rights granted after a public tender -/
  licencaPorConcurso : Bool
  /-- d) producer in breach of the obligations of the tender award -/
  incumprimentoConcurso : Bool
  /-- e) miniprodução (DL 34/2011) -/
  miniproducao : Bool
  /-- f) microprodução (DL 363/2007) -/
  microproducao : Bool
  /-- g) production without injection of power into the grid -/
  semInjecaoNaRede : Bool
  /-- h) use of renewable sources to produce energy other than electricity -/
  renovavelOutraEnergia : Bool
  /-- i) low-voltage-only distribution by small tied distributors -/
  distribuicaoBTPequenoDistribuidorVinculado : Bool
  /-- j) land of the public water domain under the concession contracts cited -/
  terrenosDominioPublicoHidrico : Bool
  /-- k) biofuels and bioliquids -/
  biocombustiveis : Bool
  /-- l) electricity retail -/
  retalhoEletricidade : Bool
  /-- m) natural gas retail -/
  retalhoGas : Bool
  /-- n) petroleum products retail -/
  retalhoPetroleo : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 a)) (vigor 2026-01-01). Renewable electricity generation,
except hydro with installed capacity of 20 MW or more and except renewable-source cogeneration. -/
def Atividade.isencaoA (x : Atividade) : Bool :=
  x.producaoEletricidade && x.renovavel &&
  !(x.hidroeletrico && decide (20000 ≤ x.potenciaKW)) && !(x.cogeracao && x.renovavel)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 b)) (vigor 2026-01-01). Cogeneration plants below 20 MW. -/
def Atividade.isencaoB (x : Atividade) : Bool :=
  x.producaoEletricidade && x.cogeracao && decide (x.potenciaKW < 20000)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 c)) (vigor 2026-01-01). Cogeneration under the new
remuneration regime of art. 4 of DL 23/2010, unless the installed power exceeds 100 MW. -/
def Atividade.isencaoC (x : Atividade) : Bool :=
  x.producaoEletricidade && x.cogeracao && x.regimeRemuneratorioDL23_2010 && !decide (100000 < x.potenciaKW)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 d)) (vigor 2026-01-01). Plants with licences or rights
granted after a public tender, if the producer is not in breach of the award obligations. -/
def Atividade.isencaoD (x : Atividade) : Bool :=
  x.producaoEletricidade && x.licencaPorConcurso && !x.incumprimentoConcurso

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 p)) (vigor 2026-01-01). Renewable electricity plants below
20 MW (before the n.º 2 condition, which concerns the subject, not the plant). -/
def Atividade.isencaoPBruta (x : Atividade) : Bool :=
  x.producaoEletricidade && x.renovavel && decide (x.potenciaKW < 20000)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 a) a n), p); n.º 2) (vigor 2026-01-01). Whether an activity is
exempt. `potenciaRenovavelRemuneracaoGarantidaKW` is the total installed power, in kW, of the renewable plants held by
the subject that are under guaranteed remuneration; n.º 2 denies alínea p) when it exceeds 60 MW. -/
def Atividade.isenta (x : Atividade) (potenciaRenovavelRemuneracaoGarantidaKW : Nat) : Bool :=
  x.isencaoA || x.isencaoB || x.isencaoC || x.isencaoD || x.miniproducao || x.microproducao ||
  x.semInjecaoNaRede || x.renovavelOutraEnergia || x.distribuicaoBTPequenoDistribuidorVinculado ||
  x.terrenosDominioPublicoHidrico || x.biocombustiveis || x.retalhoEletricidade || x.retalhoGas ||
  x.retalhoPetroleo ||
  (x.isencaoPBruta && !decide (60000 < potenciaRenovavelRemuneracaoGarantidaKW))

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 4.º n.º 1 o)) (vigor 2026-01-01). A sujeito passivo whose balance
sheet total at 2013-12-31 is below EUR 1 500 000 (150 000 000 cents) is exempt. -/
def isentoPorBalanco (totalBalanco2013 : Cents) : Bool := decide (totalBalanco2013 < 150000000)

/-! ### Regime 5.º: non-pass-through -/

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 5.º n.º 1 e 2) (vigor 2026-01-01). The contribution is not
passed through to the network tariffs (nor to the average cost of natural gas under the take-or-pay contracts): the
cost that may be recognised for tariff purposes is the cost without the contribution. -/
def custoAdmitidoParaTarifas (custoComContribuicao contribuicaoSuportada : Cents) : Cents :=
  custoComContribuicao - contribuicaoSuportada

/-! ### Regime 6.º: rates -/

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 1) (vigor 2026-01-01). General rate, 0,85 %. -/
def taxaGeral : Rate := 850

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 2 e 3) (vigor 2026-01-01). Rate for combined-cycle natural-gas
power plants by equivalent annual use. `horasApuradas` are the equivalent hours measured between 1 January and
15 December 2014, scaled by 365/349 (tested by cross-multiplication): below 1500 h, 0,285 %; from 1500 h to below
3000 h, 0,565 %; from 3000 h, 0,85 %. -/
def taxaCicloCombinado (horasApuradas : Nat) : Rate :=
  if horasApuradas * 365 < 1500 * 349 then 285
  else if horasApuradas * 365 < 3000 * 349 then 565
  else 850

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 4 e 5) (vigor 2026-01-01). Rate for crude-oil refining by the
operability index (IOR, annex II, whose formula is not in the DB text) in thousandths: below 0, 0,285 %; from 0 to
below 1,5, 0,565 %; from 1,5, 0,85 %. -/
def taxaRefinaria (iorMilesimas : Int) : Rate :=
  if iorMilesimas < 0 then 285 else if iorMilesimas < 1500 then 565 else 850

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 6) (vigor 2026-01-01). Rate on the base of art. 3 n.º 2
(take-or-pay contracts), 1,45 %. -/
def taxaContratos : Rate := 1450

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 7) (vigor 2026-01-01). Rate on the excess of art. 3 n.º 3,
1,77 %. -/
def taxaExcedente : Rate := 1770

/-- Which rate applies to the asset base of a sujeito passivo (regime 6.º n.º 1, 2, 4). -/
inductive TipoAtivos where
  | geral
  | cicloCombinado (horasApuradas : Nat)
  | refinaria (iorMilesimas : Int)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 1, 2 e 4) (vigor 2026-01-01). Rate on the asset base. -/
def taxaAtivos : TipoAtivos → Rate
  | .geral => taxaGeral
  | .cicloCombinado h => taxaCicloCombinado h
  | .refinaria i => taxaRefinaria i

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 6.º n.º 1 a 7) (vigor 2026-01-01). Contribution due (units of 10⁻⁵
cent): each base at its own rate. -/
def contribuicao (b : Bases) (t : TipoAtivos) : Int :=
  scaled b.ativos (taxaAtivos t) + scaled b.contratosTakeOrPay taxaContratos + scaled b.excedente taxaExcedente

/-! ### Regime 7.º and 8.º: declaration and payment -/

/-- The situations that have their own declaration deadline in regime 7.º. -/
inductive Caso where
  | geral
  | cicloCombinado
  | refinaria
  /-- base of art. 3 n.º 2 (rate of 6.º n.º 6) -/
  | contratos
  /-- base of art. 3 n.º 3 (rate of 6.º n.º 7) -/
  | excedente
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 7.º n.º 1 a 4) (vigor 2026-01-01). Last day to send the declaration:
2015-10-31 in general; 2014-12-20 for combined-cycle plants and refineries (n.º 2); 2015-05-30 for the n.º 2 contracts
(n.º 3); 2017-05-30 for the excess (n.º 4). -/
def prazoDeclaracao : Caso → Date
  | .geral => ⟨2015, 10, 31⟩
  | .cicloCombinado => ⟨2014, 12, 20⟩
  | .refinaria => ⟨2014, 12, 20⟩
  | .contratos => ⟨2015, 5, 30⟩
  | .excedente => ⟨2017, 5, 30⟩

/-- Last day for the replacement declaration: 30 days after the ERSE publishes the documents with
the asset value used in the final adjustments, or the next working day.

Source: Lei 83-C/2013 [decreto] art. 228 (regime 7.º n.º 5 e 6) (vigor 2026-01-01). -/
def prazoDeclaracaoSubstituicao (publicacaoERSE : Date) : Date := fimDoPrazo publicacaoERSE 30

/-- Published on 1 May 2015, the 30th day is Sunday, 31 May. -/
example : prazoDeclaracaoSubstituicao ⟨2015, 5, 1⟩ = ⟨2015, 6, 1⟩ := by decide +kernel

/-- Who assesses (liquida) the contribution. -/
inductive Liquidador where
  | sujeitoPassivo
  | autoridadeTributaria
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 7.º n.º 1 e 8) (vigor 2026-01-01). The sujeito passivo assesses by
declaration; if there is no assessment the Autoridade Tributária assesses with the data it has. -/
def liquidador (liquidouSujeito : Bool) : Liquidador :=
  if liquidouSujeito then .sujeitoPassivo else .autoridadeTributaria

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 8.º n.º 1 e 2) (vigor 2026-01-01). Payment dates: the last day of
the declaration deadline, except for the n.º 2 contracts, paid in three instalments due 2015-05-30, 2016-05-30 and
2017-05-30 (the statute does not fix the size of each). -/
def datasPagamento : Caso → List Date
  | .contratos => [⟨2015, 5, 30⟩, ⟨2016, 5, 30⟩, ⟨2017, 5, 30⟩]
  | c => [prazoDeclaracao c]

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 8.º n.º 3) (vigor 2026-01-01). Default interest runs immediately
once the payment is not made by the end of its deadline. -/
def emMora (vencimento pagoEm : Date) : Bool := decide (vencimento < pagoEm)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 3.º n.º 9 e 10) (vigor 2026-01-01). When the information that
the portaria needs is not delivered on time, the payment is on account: the difference to the final amount is
collected (positive) or refunded (negative). -/
def acertoPagamentoPorConta (devidoFinal pago : Int) : Int := devidoFinal - pago

/-! ### Regime 11.º, 12.º, 13.º -/

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 11.º n.º 7) (vigor 2026-01-01). The Autoridade Tributária retains
3 % of the product of the contribution (units of 10⁻⁵ cent). -/
def retencaoAT (produto : Cents) : Int := scaled produto 3000

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 11.º n.º 1, 4 e 7) (vigor 2026-01-01). Allocation of the product,
after the 3 % retention on each part: the part from the n.º 2 and n.º 3 bases goes entirely to minimising the SNGN
charges; the rest goes to the Fundo Ambiental. Returns (retained by AT, to SNGN, to Fundo Ambiental), in units of
10⁻⁵ cent. -/
def afetacaoReceita (produtoContratosEExcedente produtoRestante : Cents) : Int × Int × Int :=
  (retencaoAT produtoContratosEExcedente + retencaoAT produtoRestante,
   scaled produtoContratosEExcedente 100000 - retencaoAT produtoContratosEExcedente,
   scaled produtoRestante 100000 - retencaoAT produtoRestante)

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 12.º) (vigor 2026-01-01). The contribution is not a deductible
expense for IRC: the contribution booked as an expense is added back to the accounting result. -/
def resultadoParaIRC (resultadoContabilistico contribuicaoContabilizadaComoGasto : Cents) : Cents :=
  resultadoContabilistico + contribuicaoContabilizadaComoGasto

/-- Source: Lei 83-C/2013 [decreto] art. 228 (regime 13.º) (vigor 2026-01-01). The right to receive, through the gas
tariffs, the past tariff adjustments owed to the last-resort wholesale supplier is conditional on full payment of the
contribution in the n.º 2 and n.º 3 cases of art. 3. -/
def direitoAjustamentosTarifarios (casoN2OuN3 contribuicaoPagaIntegralmente : Bool) : Bool :=
  !casoN2OuN3 || contribuicaoPagaIntegralmente

/-! ## Art. 230 -/

/-- Interest of a Schuldscheindarlehen loan that the IGCP concluded in the name and on behalf of
the Republic (`contratoDoIgcp`) is exempt from IRS/IRC if the creditor is a non-resident with no
permanent establishment in Portugal to which the loan is attributed.

Source: Lei 83-C/2013 [decreto] art. 230 n.º 1 (vigor 1900-01-01). -/
def isencaoJurosSchuldschein
    (contratoDoIgcp credorNaoResidente imputadoAEstabelecimentoEmPortugal : Bool) : Bool :=
  contratoDoIgcp && credorNaoResidente && !imputadoAEstabelecimentoEmPortugal

/-- Deadline for the IGCP to check non-residence and absence of a permanent establishment: the
payment date, or, if the beneficial owner was not known to it on that date, 60 days after it learns
who it is, or the next working day.

Source: Lei 83-C/2013 [decreto] art. 230 n.º 2 (vigor 1900-01-01). -/
def prazoVerificacaoIGCP (pagamento : Date) (beneficiarioConhecidoNaData : Bool)
    (conhecimento : Date) : Date :=
  if beneficiarioConhecidoNaData then pagamento else fimDoPrazo conhecimento 60

/-- Owner learnt of on 2 April 2014: the 60th day is Sunday, 1 June. With a known owner the end is
the day of payment. -/
example : prazoVerificacaoIGCP ⟨2014, 3, 3⟩ false ⟨2014, 4, 2⟩ = ⟨2014, 6, 2⟩ ∧
    prazoVerificacaoIGCP ⟨2014, 6, 1⟩ true ⟨2014, 4, 2⟩ = ⟨2014, 6, 1⟩ := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 230 n.º 1 e 2 (vigor 1900-01-01). The exemption holds if the n.º 1 conditions
hold and the IGCP made the check within the n.º 2 deadline. -/
def isencaoSchuldscheinEfetiva (contratoDoIgcp credorNaoResidente imputado : Bool)
    (verificacaoFeitaEm prazo : Date) : Bool :=
  isencaoJurosSchuldschein contratoDoIgcp credorNaoResidente imputado &&
    decide (verificacaoFeitaEm ≤ prazo)

/-! ## Art. 234 and 236 -/

/-- Source: Lei 83-C/2013 [decreto] art. 234 (vigor 1900-01-01). The deadline to constitute FIIAH/SIIAH, and to acquire
buildings (art. 103 of Lei 64-A/2008), is extended to 2015-12-31. -/
def dentroDoPrazoFIIAH (d : Date) : Bool := decide (d ≤ (⟨2015, 12, 31⟩ : Date))

/-- Source: Lei 83-C/2013 [decreto] art. 236 n.º 1 e 2 (vigor 1900-01-01). Art. 8 n.º 14 to 16 of the FIIAH/SIIAH regime
apply to every building acquired by a FIIAH, before or after 2014-01-01; for those acquired before, the three years of
n.º 14 count from 2014-01-01 (otherwise from the acquisition, as read here). -/
def inicioPrazoTresAnosFIIAH (aquisicao : Date) : Date :=
  if decide (aquisicao < (⟨2014, 1, 1⟩ : Date)) then ⟨2014, 1, 1⟩ else aquisicao

/-! ## Art. 238 -/

/-- The crimes of art. 238 n.º 2 c) i) to v). -/
inductive CrimeDuplaUtilizacao where
  | declaracaoAduaneiraFalsa
  | exportacaoSemLicenca
  | detencaoEmCirculacaoSemLicenca
  | corretagemOuAssistenciaTecnicaSemLicenca
  | transferenciaSemLicenca
  deriving DecidableEq, Repr

open CrimeDuplaUtilizacao in
/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 c) (vigor 1900-01-01). Maximum prison in years (0 where only a fine is
authorised): 3, 5, none, 2, 2. -/
def maxPrisaoAnos : CrimeDuplaUtilizacao → Nat
  | declaracaoAduaneiraFalsa => 3
  | exportacaoSemLicenca => 5
  | detencaoEmCirculacaoSemLicenca => 0
  | corretagemOuAssistenciaTecnicaSemLicenca => 2
  | transferenciaSemLicenca => 2

open CrimeDuplaUtilizacao in
/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 c) (vigor 1900-01-01). Maximum fine in days (alternative to prison
where both exist): 600, 1200, 1200, 600, 600. -/
def maxMultaDias : CrimeDuplaUtilizacao → Nat
  | declaracaoAduaneiraFalsa => 600
  | exportacaoSemLicenca => 1200
  | detencaoEmCirculacaoSemLicenca => 1200
  | corretagemOuAssistenciaTecnicaSemLicenca => 600
  | transferenciaSemLicenca => 600

/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 d) (vigor 1900-01-01). Negligence may be punished only for the
crimes of subalíneas ii) to v), with a fine of up to 360 days. -/
def maxMultaNegligenciaDias (c : CrimeDuplaUtilizacao) : Option Nat :=
  if c = .declaracaoAduaneiraFalsa then none else some 360

/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 c) e d) (vigor 1900-01-01). Whether a penalty (prison in years, fine
in days; prison is an alternative to the fine) is within what the authorisation allows the Government to enact. -/
def penaDentroDaAutorizacao (c : CrimeDuplaUtilizacao) (negligente : Bool) (prisaoAnos multaDias : Nat) : Bool :=
  if negligente then
    match maxMultaNegligenciaDias c with
    | none => false
    | some m => prisaoAnos == 0 && decide (multaDias ≤ m)
  else
    decide (prisaoAnos ≤ maxPrisaoAnos c) && decide (multaDias ≤ maxMultaDias c)

/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 e) i), i) e j) (vigor 1900-01-01). Accessory sanctions: the
ban from applying for licences lasts at least 2 years (compulsory); the non-grant of a new global licence lasts 2 years
(compulsory); suspension of authorisations lasts up to 2 years (optional). Returns (min ban years, global licence
years, max suspension years). -/
def sancoesAcessoriasAnos : Nat × Nat × Nat := (2, 2, 2)

/-- Source: Lei 83-C/2013 [decreto] art. 238 n.º 2 g) e h) (vigor 1900-01-01). Frame of the coima, in cents, as
(minimum, maximum): EUR 100 to EUR 15 000, doubled for legal persons, and both limits halved for negligent conduct. -/
def quadroCoima (pessoaColetiva negligente : Bool) : Cents × Cents :=
  let f : Cents → Cents := fun x => (if pessoaColetiva then x * 2 else x) / (if negligente then 2 else 1)
  (f 10000, f 1500000)

/-! ## Art. 239 and 241 -/

/-- Source: Lei 83-C/2013 [decreto] art. 239 n.º 2 f) (vigor 1900-01-01). Maximum rates of the authorised tax on financial
transactions, in milli-percent: 0,3 % in general (i), 0,1 % for high-frequency operations (ii), 0,3 % for derivatives
(iii). Returns (general, high frequency, derivatives). -/
def taxasMaximasTransacoesFinanceiras : Rate × Rate × Rate := (300, 100, 300)

/-- Source: Lei 83-C/2013 [decreto] art. 239 n.º 2 f) (vigor 1900-01-01). Whether a rate is within the authorisation, for
the kind of operation: `0` general, `1` high frequency, `2` derivatives (any other value is not an authorised kind). -/
def taxaTransacaoAutorizada (tipo : Nat) (taxa : Rate) : Bool :=
  let (g, h, d) := taxasMaximasTransacoesFinanceiras
  match tipo with
  | 0 => decide (0 ≤ taxa ∧ taxa ≤ g)
  | 1 => decide (0 ≤ taxa ∧ taxa ≤ h)
  | 2 => decide (0 ≤ taxa ∧ taxa ≤ d)
  | _ => false

/-- Limits of the authorised regime for collective investment undertakings: minimum annual
distribution up to 90 % of the results; a fixed percentage of the net asset value (stamp-duty item
or IRC autonomous taxation) between 0,01 % and 0,2 %, and or IRC on 1 % of the net result
(`irc1PorCento`). Without a percentage (`none`) the latter must be used.

Source: Lei 83-C/2013 [decreto] art. 241 n.º 2 a) ii) e iii) (vigor 1900-01-01). -/
def oicDentroDaAutorizacao (distribuicaoMinima : Rate) (percentagemSobreAtivoLiquido : Option Rate)
    (irc1PorCento : Bool) : Bool :=
  decide (0 ≤ distribuicaoMinima ∧ distribuicaoMinima ≤ 90000) &&
    match percentagemSobreAtivoLiquido with
    | some p => decide (10 ≤ p ∧ p ≤ 200)
    | none => irc1PorCento

/-- IRC on the net result alone is within the authorisation; neither taxation is not. -/
example : oicDentroDaAutorizacao 0 none true = true ∧
    oicDentroDaAutorizacao 0 none false = false := by
  decide

/-- Source: Lei 83-C/2013 [decreto] art. 241 n.º 2 a) iii) (vigor 1900-01-01). The alternative IRC taxation at the legal rate
applies to 1 % of the net result of the undertaking (units of 10⁻⁵ cent, given the IRC rate in milli-percent). -/
def baseIRCOIC (resultadoLiquido : Cents) : Int := scaled resultadoLiquido 1000

/-! ## Art. 244 -/

/-- The authorisation lasts 180 days from the day in which it starts to run (`inicio`, not fixed in
the article), and does not exist before it.

Source: Lei 83-C/2013 [decreto] art. 244 n.º 4 (vigor 1900-01-01). -/
def autorizacaoSegurancaSocialVigente (inicio d : Date) : Bool :=
  decide (inicio ≤ d) && decide (d ≤ inicio.addDays 180)

/-- Not in force on the eve of its start. -/
example : autorizacaoSegurancaSocialVigente ⟨2014, 1, 1⟩ ⟨2013, 12, 31⟩ = false ∧
    autorizacaoSegurancaSocialVigente ⟨2014, 1, 1⟩ ⟨2014, 1, 1⟩ = true := by
  decide +kernel

/-! ## Art. 251 -/

/-- Source: Lei 83-C/2013 [decreto] art. 251 n.º 2 (vigor 1900-01-01). The Government presents the report on the current
situation of the bottled-gas price by the end of the 1st quarter of 2014. -/
def relatorioGasGarrafaEmPrazo (entrega : Date) : Bool := decide (entrega ≤ (⟨2014, 3, 31⟩ : Date))

/-! ## Art. 253 -/

/-- Source: Lei 83-C/2013 [decreto] art. 253 (vigor 1900-01-01). Mean of the receipts from property
sales in the 36 months before the month of preparation, per year: their sum over three. -/
def limiteAnual (receitasUltimos36Meses : List Cents) : Cents := receitasUltimos36Meses.sum / 3

/-- Source: Lei 83-C/2013 [decreto] art. 253 (vigor 1900-01-01). The other reading: the mean of the
36 monthly receipts. -/
def limiteMensal (receitasUltimos36Meses : List Cents) : Cents := receitasUltimos36Meses.sum / 36

/-- Source: Lei 83-C/2013 [decreto] art. 253 (vigor 1900-01-01). The municipality may not budget
(for 2015) receipts from property sales above the mean of the last 36 months, per year. -/
def orcamentacaoPermitida (orcamentado : Cents) (receitasUltimos36Meses : List Cents) : Bool :=
  receitasUltimos36Meses.length == 36 && decide (orcamentado ≤ limiteAnual receitasUltimos36Meses)

/-! ## Art. 256 and 257 -/

/-- Source: Lei 83-C/2013 [decreto] art. 256 n.º 1 e 2 (vigor 1900-01-01). Temporary measures and effects that depend
directly on the PAEF, or are directly related to the Programa de Estabilidade e Crescimento 2010-2013, are kept until
2014-12-31. -/
def medidaTemporariaMantida (dependeDoPAEFOuPEC : Bool) (d : Date) : Bool :=
  dependeDoPAEFOuPEC && decide (d ≤ (⟨2014, 12, 31⟩ : Date))

/-- Source: Lei 83-C/2013 [decreto] art. 257 n.º 1 (vigor 1900-01-01). Lei 11/2013, of 28 January,
is in force until 2014-12-31, and not before its own date. That law is not in the database: its
entry into force may be later. -/
def lei11Vigente (d : Date) : Bool :=
  decide ((⟨2013, 1, 28⟩ : Date) ≤ d) && decide (d ≤ (⟨2014, 12, 31⟩ : Date))

example : lei11Vigente ⟨2012, 12, 31⟩ = false ∧ lei11Vigente ⟨2014, 12, 31⟩ = true := by decide

/-- Source: Lei 83-C/2013 [decreto] art. 257 n.º 2 (vigor 1900-01-01). In 2014, references to 2013 in the other deadlines
of Lei 11/2013 are read as 2014. -/
def anoReferenciaLei11_2013 (anoNoTexto : Nat) : Nat := if anoNoTexto = 2013 then 2014 else anoNoTexto

/-! ## Theorems -/

/-- The rate scale for combined-cycle plants is monotone in the hours of use. -/
theorem taxaCicloCombinado_mono {h₁ h₂ : Nat} (h : h₁ ≤ h₂) :
    taxaCicloCombinado h₁ ≤ taxaCicloCombinado h₂ := by
  unfold taxaCicloCombinado
  (repeat' split) <;> first | decide | omega

/-- The refinery scale is monotone in the index. -/
theorem taxaRefinaria_mono {i₁ i₂ : Int} (h : i₁ ≤ i₂) : taxaRefinaria i₁ ≤ taxaRefinaria i₂ := by
  unfold taxaRefinaria
  (repeat' split) <;> first | decide | omega

/-- No asset-base rate exceeds the general rate; the reduced rates only ever lower the burden. -/
theorem taxaAtivos_le_geral (t : TipoAtivos) : taxaAtivos t ≤ taxaGeral := by
  cases t with
  | geral => exact Int.le_refl _
  | cicloCombinado h =>
    simp only [taxaAtivos, taxaCicloCombinado, taxaGeral]
    (repeat' split) <;> decide
  | refinaria i =>
    simp only [taxaAtivos, taxaRefinaria, taxaGeral]
    (repeat' split) <;> decide

/-- The period of 1 January to 15 December 2014 (art. 6 n.º 3) has exactly 349 days, so the factor 365/349 is the
annualisation of that period. -/
theorem periodo2014_tem_349_dias :
    Date.toDays ⟨2014, 12, 15⟩ + 1 - Date.toDays ⟨2014, 1, 1⟩ = 349 := by decide

/-- The 3 % retention and the two destinations add up to the whole product, with no cent unaccounted for. -/
theorem afetacaoReceita_soma (a b : Cents) :
    let r := afetacaoReceita a b
    r.1 + r.2.1 + r.2.2 = scaled a 100000 + scaled b 100000 := by
  have h' : ∀ x y : Int, x * 3000 + y * 3000 + (x * 100000 - x * 3000) + (y * 100000 - y * 3000)
      = x * 100000 + y * 100000 := by intro x y; omega
  exact h' a b

/-- The exclusions never increase the base: `baseN1` is at most the sum of the three kinds of asset when these
are non-negative. -/
theorem baseN1_le (a : Ativos) (h1 : 0 ≤ a.tangiveis) (h2 : 0 ≤ a.intangiveisSemPropriedadeIndustrial)
    (h3 : 0 ≤ a.financeirosAfetos) (hx : ∀ i ∈ a.investimentosExcluiveis, 0 ≤ i.valor) :
    baseN1 a ≤ a.tangiveis + a.intangiveisSemPropriedadeIndustrial + a.financeirosAfetos := by
  have key : ∀ l : List Investimento, (∀ i ∈ l, 0 ≤ i.valor) → 0 ≤ (l.map Investimento.valorExcluido).sum := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons x xs ih =>
      intro h
      have hx0 : 0 ≤ x.valorExcluido := by
        unfold Investimento.valorExcluido
        split
        · exact h x (by simp)
        · exact Int.le_refl _
      have := ih (fun i hi => h i (by simp [hi]))
      simp only [List.map_cons, List.sum_cons]
      exact Int.add_nonneg hx0 this
  have hk := key _ hx
  have fin : ∀ a b c d : Int, 0 ≤ a → 0 ≤ b → 0 ≤ c → 0 ≤ d → max 0 (a + b + c - d) ≤ a + b + c := by
    intro a b c d h1 h2 h3 h4; omega
  exact fin _ _ _ _ h1 h2 h3 hk

/-- A regulated base is never lower than the n.º 1 base. -/
theorem baseAtivosAtividadeRegulada_ge (b r : Cents) : b ≤ baseAtivosAtividadeRegulada b r := by
  unfold baseAtivosAtividadeRegulada
  have w : ∀ b r : Int, b ≤ (if b < r then r else b) := by
    intro b r; by_cases c : b < r <;> simp [c] <;> omega
  exact w b r

/-- The negligent frame of a legal person equals the frame of the ordinary conduct of a natural person
(doubling and halving cancel), and the minimum never exceeds the maximum. -/
theorem quadroCoima_pessoaColetiva_negligente : quadroCoima true true = quadroCoima false false := by decide

theorem quadroCoima_min_le_max (c n : Bool) : (quadroCoima c n).1 ≤ (quadroCoima c n).2 := by
  cases c <;> cases n <;> decide

/-- The instalments of art. 8 n.º 2 are strictly in order and the last one coincides with the deadline of the
declaration on the excess (art. 7 n.º 4). -/
theorem pagamentos_contratos_ordenados :
    datasPagamento .contratos = [⟨2015, 5, 30⟩, ⟨2016, 5, 30⟩, ⟨2017, 5, 30⟩] ∧
    (⟨2015, 5, 30⟩ : Date) < ⟨2016, 5, 30⟩ ∧ (⟨2016, 5, 30⟩ : Date) < ⟨2017, 5, 30⟩ ∧
    (⟨2017, 5, 30⟩ : Date) = prazoDeclaracao .excedente := by decide

/-- For combined-cycle plants, with the dates as printed, the declaration deadline (2014-12-20)
falls after the end of the measurement period (2014-12-15), so the rate is known when the
declaration is due. -/
theorem cicloCombinado_declaracao_depois_do_periodo :
    (⟨2014, 12, 15⟩ : Date) < prazoDeclaracao .cicloCombinado := by decide

/-- Not a finding: the dates are of two wordings. As printed, the refineries' declaration is due on
2014-12-20 (regime 7.º n.º 2) and the operability index (6.º n.ºs 4 and 5) is measured until
2015-12-15. In the wording of Lei 82-B/2014 art. 238 the declaration is due on 2015-12-20, after
that period. -/
theorem refinaria_declaracao_antes_do_periodo :
    prazoDeclaracao .refinaria < (⟨2015, 12, 15⟩ : Date) := by decide

/-- With alínea a) as printed, p) is already covered by a) or b): any plant that p) exempts
(ignoring the n.º 2 condition) is exempt under a) (all renewable electricity except large hydro and
renewable cogeneration) or b) (cogeneration below 20 MW). Not so with the a) of Lei 71/2018 art.
313. -/
theorem alinea_p_subsumida (x : Atividade) (h : x.isencaoPBruta = true) :
    x.isencaoA = true ∨ x.isencaoB = true := by
  unfold Atividade.isencaoPBruta at h
  unfold Atividade.isencaoA Atividade.isencaoB
  by_cases hc : x.cogeracao = true
  · right
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    exact ⟨⟨h.1.1, hc⟩, h.2⟩
  · left
    have hc' : x.cogeracao = false := by simpa using hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    simp [hc']
    exact ⟨h.1, Or.inr h.2⟩

/-- Not a finding: it holds only for the printed wording of alínea a). There the 60 MW limit of
regime 4.º n.º 2 never changes whether an activity is exempt, whatever the subject's
guaranteed-remuneration renewable power. With the a) of Lei 71/2018 art. 313, which leaves those
plants out, it does. -/
theorem n2_nao_altera_isencao (x : Atividade) (p q : Nat) : x.isenta p = x.isenta q := by
  have key : ∀ p : Nat, x.isenta p = (x.isenta 0) := by
    intro p
    by_cases h : x.isencaoPBruta = true
    · have hs := alinea_p_subsumida x h
      unfold Atividade.isenta
      rcases hs with hs | hs <;> simp [hs]
    · have h' : x.isencaoPBruta = false := by simpa using h
      unfold Atividade.isenta
      simp [h']
  rw [key p, key q]

/-- The two readings of art. 253 are not equivalent: with sales of 1 200 € a year (100 € a month), a
budget of 1 200 € is allowed by the yearly mean and not by the monthly one. -/
theorem leituras_253_divergem :
    orcamentacaoPermitida 120000 (List.replicate 36 10000) = true ∧
    ¬ 120000 ≤ limiteMensal (List.replicate 36 10000) := by decide

end Law.Acts.Lei_83_C_2013.P005
