import Law.Common

/-!
# Portaria 125/2024 (Regulamento Específico do Domínio da Ação Climática e Sustentabilidade), batch 013

## Articles formalized (annex)
art. 3 v) («renovação de grau médio»: 30 % to 60 % primary-energy saving), 8 (general eligibility of operations;
climate resilience for infrastructure with five or more years of useful life; seismic study for extension works),
9 (eligible expenses: land capped at 10 % / 15 % / uncapped exceptional environmental case, seven-year no-subsidy rule,
second-hand equipment, contributions in kind, non-eligible expenses incl. the ten-year reconversion rule,
depreciation), 11 (100 % / 40 % climate-target coefficients by domain), 13 (maximum co-financing rates 85 / 85 / 40 /
60 %, the 100 % increase of n.º 2 and the +10 p.p. of n.º 3), 14 (start within 90 working days, final claim within 90
working days of conclusion, conclusion date), 15 (extra requirements from 50 M€), 16 (net-revenue reduction from 1 M€,
flat rates 25 % / 20 %), 17 (penalty 0,5 p.p. of the rate or 0,5 % of the cost per p.p. below threshold, capped at
5; n.º 8 forced cost route; n.º 9 total loss for fixed amounts), 21 (section I eligibility: audit, certificate,
medium renovation or 30 % GHG reduction, awareness actions exempt from b) to f)), 40 (PRR / regional programme /
Cohesion Fund split by date and by the 5 M€ threshold), 52 (section VI eligibility, the ten-year modernisation and
agricultural-irrigation exclusions), 54 (six months of tests, 25 % cap for restoring accesses, house connections),
55 and 62 (Cohesion Fund vs FEDER by typology, region and submission date), 61 (six months of tests, clean vehicles).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Rate`, 1 % = 1000); shares are compared by cross-multiplying, never
  rounded. Energy in Wh (0,5 kWh = 500), the infrastructure loss index in tenths (1,5 = 15).
* Judgment calls ("adequado grau de maturidade", "devidamente fundamentado", opinions of the APA, decisions of the
  managing authority) are `Bool` inputs. "Quando aplicável" requirements are inputs meaning "met or not applicable".
* Art. 3 v) is a closed interval; art. 11 n.os 2/3 and art. 21 e) say "pelo menos uma renovação de grau médio", read as
  a saving of at least 30 % (`peloMenosGrauMedio`), so deeper renovations also qualify.
* Art. 9 n.º 4: "pode ser superior a 10 %" sets no upper bound; the exceptional regime is modelled with no cap but
  requires the n.º 2 conditions ("ainda") plus n.º 4 a) to c) and the managing authority's decision.
* Art. 11 returns `Option`: the article only says when support counts 100 % or 40 %; otherwise it fixes nothing.
* Art. 13 n.º 2 "aumento até 100 % da taxa máxima" read as allowing a rate of up to 100 %; n.º 3 adds 10 p.p. to the
  n.º 1 reference rates. FEDER programmes other than the five regional ones get no rate from n.º 1 (`none`).
* Art. 14 and 17: working days are given as counts (holidays are outside the text); "por cada ponto percentual" is
  counted in whole points (floor). Art. 17 rules apply only "supletivamente": an aviso value overrides (`Option`).
* Art. 40, 55, 62: the trigger date is the submission date of the application ("submetidas"). "Após 1 de janeiro de
  2026" is strict, "até 31 de dezembro de 2025" / "até 30 de junho de 2025" inclusive, "a partir de" inclusive.
* Art. 55 / 62: the typologies of art. 50 a), art. 57 a) and c), and "em alta" are `Bool` inputs (those articles are
  not in this batch). In art. 62 the closing location qualifier ("localizadas nas regiões ... Norte, Centro, Alentejo e
  Algarve") is read as limiting all FEDER "restantes operações", as in art. 55.

## Findings
* Art. 11 n.º 4 (water for human consumption; `coef11_n4_obra_nova_nunca`,
  `coef11_n4_leituras_diferem`, `coef11_n5_obra_nova`; depends on the reading) joins its two tests
  with «e se»: the built system must show ≤ 0,5 kWh or a loss index ≤ 1,5, «e se a atividade de
  renovação reduzir o consumo médio de energia em mais de 20 % ou diminuir as perdas em mais de
  20 %». The parallel n.º 5 (waste water) uses «ou se a renovação», so a new net-zero plant counts
  there.
  - If every work must pass both tests (`agua11Literal`, used in `coeficiente11`), a newly built
    system (no renovation, so no reduction) can never count at 40 %.
  - If the second test is only for renovation works, a new system has to pass only the first and the
    defect disappears. For a new system `agua11Alternativa` gives that result; it joins the two
    tests with «ou», as n.º 5 does.

## Notes (not findings)
* Art. 13: n.º 3 never takes a rate above 95 % (`taxa13_n3_max95`) and n.º 2 dominates it.
* Art. 17 n.º 7: the 5 p.p. / 5 % ceiling is reached at 10 p.p. below the threshold (`reducao17_10pp`); less than one
  whole point costs nothing.
* Art. 9 n.º 6 d) caps land contributed in kind by n.os 2 and 3 only, so in the exceptional environmental case of n.º 4
  bought land may exceed 15 % but land in kind may not (`terreno_especie_vs_compra`).
* Art. 54 b) caps restored accesses at 25 % of the water works; art. 61 n.º 1 b) (section VII) has no cap
  (`acessibilidades_54_vs_61`). Different sections; not a conflict.
* Art. 40 n.º 1 b): the ICNF sapadores are funded by the regional programmes "a partir de 31 de dezembro de 2025" and by
  the PRR "até àquela data"; both read inclusively they overlap on that one day (`sapadores_sobreposicao`).
  Art. 40 n.º 4 says nothing about non-exclusive monitoring applications submitted from 1 July 2025 (general rules).
* Art. 55 / 62: an application submitted on 1 January 2026 itself is neither "após 1 de janeiro de 2026" nor "até 31 de
  dezembro de 2025"; it falls under "as restantes operações" (FEDER) (`fonte55_1jan2026`). Lisbon operations get no
  fund under art. 55 except post-2026 type a) "em alta" ones (`fonte55_lisboa_antes_2026`); a RAM art. 57 a) operation
  submitted before 2026 gets none under art. 62 on the reading above (`fonte62_ram_2025`).
* Art. 11 n.º 4 "0,5 kWh" omits the unit of reference (presumably per m³); modelled as given.

## Left out
Art. 3 definitions other than v) (descriptive, used nowhere computable here); art. 9 n.º 1 (open list of expense
kinds, kept only through the closed rules of n.os 2 to 8); art. 11 n.º 1, art. 16 n.os 2 and 4 and art. 17 n.os 1 to
4, 6, 10, 11 (aviso / orientação de gestão contents); art. 15 n.os 2 and 3 (method); art. 40 n.º 1 a), c), d) (lists of
complementary instruments); art. 52 n.º 1 a) to k) beyond their conjunction.
-/

namespace Law.Acts.Portaria_125_2024.P013

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Latest of two dates. -/
def maxDate (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ## Art. 3 v) — medium-grade renovation -/

/-- Source: Portaria 125/2024 [anexo] art. 3 v) (vigor 2026-06-27). «Renovação de grau médio»: a renovation saving
between 30 % and 60 % of primary energy relative to the ex-ante situation (saving in milli-percent). -/
def renovacaoGrauMedio (poupanca : Rate) : Bool := decide (30000 ≤ poupanca) && decide (poupanca ≤ 60000)

/-- Source: Portaria 125/2024 [anexo] art. 3 v) (vigor 2026-06-27). "Pelo menos uma renovação de grau médio": at least
the lower bound of a medium-grade renovation (30 %). -/
def peloMenosGrauMedio (poupanca : Rate) : Bool := decide (30000 ≤ poupanca)

theorem grauMedio_implica_peloMenos (p : Int) (h : renovacaoGrauMedio p = true) : peloMenosGrauMedio p = true := by
  simp only [renovacaoGrauMedio, peloMenosGrauMedio, Bool.and_eq_true, decide_eq_true_eq] at *; exact h.1

/-! ## Art. 8 — general eligibility of operations -/

/-- Inputs of art. 8 (each "quando aplicável" item means "met or not applicable"). -/
structure Operacao8 where
  maturidade : Bool
  licenciamentos : Bool
  caracterizacaoTecnica : Bool
  sustentabilidade : Bool
  iniciadaAntesCandidatura : Bool
  direitoCumprido : Bool
  planoComunicacao : Bool
  normasTecnicas : Bool
  legislacaoAmbiental : Bool
  auxiliosEstado : Bool
  infraestrutura : Bool
  vidaUtilAnos : Nat
  resistenciaClimatica : Bool
  obraAmpliacaoAlteracaoReconstrucao : Bool
  vulnerabilidadeSismica : Bool

/-- Source: Portaria 125/2024 [anexo] art. 8 n.os 1 a 3 (vigor 1900-01-01). Requirements a) to i); climate-resilience
proof for infrastructure with a planned useful life of at least five years; seismic-vulnerability standards for
extension, alteration or reconstruction works. -/
def elegivel8 (o : Operacao8) : Bool :=
  o.maturidade && o.licenciamentos && o.caracterizacaoTecnica && o.sustentabilidade &&
  (!o.iniciadaAntesCandidatura || o.direitoCumprido) && o.planoComunicacao && o.normasTecnicas &&
  o.legislacaoAmbiental && o.auxiliosEstado &&
  (!(o.infraestrutura && decide (5 ≤ o.vidaUtilAnos)) || o.resistenciaClimatica) &&
  (!o.obraAmpliacaoAlteracaoReconstrucao || o.vulnerabilidadeSismica)

/-- Infrastructure with under five years of useful life needs no climate-resilience proof. -/
theorem elegivel8_vida_curta (o : Operacao8) (h : o.vidaUtilAnos < 5) :
    elegivel8 o = elegivel8 { o with resistenciaClimatica := false } := by
  have : decide (5 ≤ o.vidaUtilAnos) = false := by simp; omega
  simp [elegivel8, this]

/-! ## Art. 9 — eligible expenses -/

/-- Which land regime of art. 9 applies. -/
inductive RegimeTerreno
  | geral                -- n.º 2
  | zonaDegradada        -- n.º 3: degraded / former industrial zones including buildings
  | ambienteExcecional   -- n.º 4: environmental operations, exceptional case
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 9 n.os 2 a 4 (vigor 2026-06-27). Cap on land purchase as a share of the
operation's eligible cost (milli-percent): 10 %, 15 % in degraded zones, no cap in the exceptional environmental case. -/
def limiteTerrenos : RegimeTerreno → Option Rate
  | .geral => some 10000
  | .zonaDegradada => some 15000
  | .ambienteExcecional => none

/-- Inputs for land purchase (art. 9 n.os 2 and 4). -/
structure Terreno9 where
  regime : RegimeTerreno
  custoElegivelOperacao : Cents
  custoTerreno : Cents
  previsto : Bool
  relacaoDireta : Bool            -- n.º 2 a)
  declaracaoAvaliador : Bool      -- n.º 2 b)
  semSubvencao7Anos : Bool        -- n.º 2 c)
  decisaoAG : Bool                -- n.º 4: exceptional, justified
  afetacaoDestino : Bool          -- n.º 4 a)
  naoAgricolaOuAprovado : Bool    -- n.º 4 b)
  compraPublica : Bool            -- n.º 4 c)

/-- Source: Portaria 125/2024 [anexo] art. 9 n.os 2 a 4 (vigor 2026-06-27). Land purchase is eligible if foreseen, the
cumulative rules a) to c) hold, and the cost is within the regime's cap; the uncapped regime also needs the managing
authority's decision and n.º 4 a) to c). -/
def terrenoElegivel (t : Terreno9) : Bool :=
  t.previsto && t.relacaoDireta && t.declaracaoAvaliador && t.semSubvencao7Anos &&
  match limiteTerrenos t.regime with
  | some cap => decide (t.custoTerreno * 100000 ≤ t.custoElegivelOperacao * cap)
  | none => t.decisaoAG && t.afetacaoDestino && t.naoAgricolaOuAprovado && t.compraPublica

/-- Source: Portaria 125/2024 [anexo] art. 9 n.º 5 (vigor 2026-06-27). Second-hand equipment is eligible only if not
subsidised, priced at most at market value and below a similar new item, and technically adequate. -/
def segundaMaoElegivel (semSubvencao : Bool) (preco valorMercado precoNovo : Cents) (adequado : Bool) : Bool :=
  semSubvencao && decide (preco ≤ valorMercado) && decide (preco < precoNovo) && adequado

/-- Inputs for contributions in kind (art. 9 n.º 6). -/
structure Especie9 where
  previstoAviso : Bool
  apoioPublico : Cents
  custoElegivel : Cents          -- of the operation, including the contributions in kind
  valorEspecie : Cents
  custoMercado : Cents
  verificavel : Bool
  terrenoOuImovel : Bool
  avaliadoPerito : Bool
  zonaDegradada : Bool
  trabalhoNaoRemunerado : Bool
  horas : Nat
  taxaHoraria : Cents

/-- Source: Portaria 125/2024 [anexo] art. 9 n.º 6 (vigor 2026-06-27). Contributions in kind: foreseen in the aviso;
public support ≤ eligible cost minus the in-kind value; value ≤ market cost; verifiable; land/buildings valued by an
expert and within the n.os 2/3 caps; unpaid work valued as time × equivalent rate. -/
def especieElegivel (e : Especie9) : Bool :=
  e.previstoAviso && decide (e.apoioPublico ≤ e.custoElegivel - e.valorEspecie) &&
  decide (e.valorEspecie ≤ e.custoMercado) && e.verificavel &&
  (!e.terrenoOuImovel || (e.avaliadoPerito &&
    decide (e.valorEspecie * 100000 ≤ e.custoElegivel * (if e.zonaDegradada then 15000 else 10000)))) &&
  (!e.trabalhoNaoRemunerado || decide (e.valorEspecie = (e.horas : Int) * e.taxaHoraria))

/-- Kinds of expense excluded by art. 9 n.º 7. -/
inductive DespesaExcluida
  | numerario
  | financeira (instrumentosFinanceiros : Bool)
  | funcionamentoManutencao
  | reconversao (alteraUso : Bool) (anosDesdeCofinanciamento : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 9 n.º 7 (vigor 2026-06-27). Non-eligible: cash payments; financial charges
(except in financial-instrument actions); running/maintenance costs; reconversion changing the use of infrastructure
co-financed less than 10 years ago. -/
def naoElegivel7 : DespesaExcluida → Bool
  | .numerario => true
  | .financeira fi => !fi
  | .funcionamentoManutencao => true
  | .reconversao alteraUso anos => alteraUso && decide (anos < 10)

/-- Source: Portaria 125/2024 [anexo] art. 9 n.º 8 (vigor 2026-06-27). Depreciation of directly linked property or
equipment is eligible if the purchase was not subsidised, it follows accounting rules and covers only the
co-financing period. -/
def amortizacaoElegivel (ligacaoDireta semSubvencao contabilidade soPeriodo : Bool) : Bool :=
  ligacaoDireta && semSubvencao && contabilidade && soPeriodo

/-- Bought land in the exceptional environmental regime may exceed 15 %; contributed in kind it may not
(n.º 6 d) refers only to the caps of n.os 2 and 3). -/
theorem terreno_especie_vs_compra :
    terrenoElegivel ⟨.ambienteExcecional, 100, 20, true, true, true, true, true, true, true, true⟩ = true ∧
    especieElegivel ⟨true, 0, 100, 20, 20, true, true, true, true, false, 0, 0⟩ = false := by
  decide

/-! ## Art. 11 — climate-target coefficients -/

/-- Intervention domains of art. 11 n.os 2 to 7. -/
inductive Dominio11
  | eficienciaInfraPublicas | habitacaoSocial | aguaConsumoHumano | aguasResiduais | residuosUrbanos
  | terrenosContaminados
  deriving DecidableEq, Repr

/-- Measured results relevant to art. 11. -/
structure Medida11 where
  poupancaEnergiaPrimaria : Rate
  reducaoGEE : Rate
  consumoMedioWh : Nat           -- average energy consumption of the built water system
  indicePerdasDecimos : Nat      -- infrastructure loss index ×10
  reducaoConsumo : Rate          -- by the renovation
  reducaoPerdas : Rate           -- by the renovation
  consumoLiquidoNulo : Bool      -- waste-water system built
  reducaoConsumoETAR : Rate      -- waste-water renovation
  soEficienciaEnergetica : Bool  -- reduction only by efficiency measures
  valorizacaoPeso : Rate         -- share of separately collected non-hazardous waste turned into secondary raw material
  sumidouroCarbono : Bool

/-- Art. 11 n.º 4 test, cumulative reading: (built system ≤ 0,5 kWh or loss index ≤ 1,5) AND
(renovation reduces energy or losses by more than 20 %). -/
def agua11Literal (m : Medida11) : Bool :=
  (decide (m.consumoMedioWh ≤ 500) || decide (m.indicePerdasDecimos ≤ 15)) &&
  (decide (m.reducaoConsumo > 20000) || decide (m.reducaoPerdas > 20000))

/-- Art. 11 n.º 4 test, alternative reading parallel to n.º 5: built-system test OR renovation test.
For a new system it is the same as asking only for the first test. -/
def agua11Alternativa (m : Medida11) : Bool :=
  (decide (m.consumoMedioWh ≤ 500) || decide (m.indicePerdasDecimos ≤ 15)) ||
  (decide (m.reducaoConsumo > 20000) || decide (m.reducaoPerdas > 20000))

/-- Source: Portaria 125/2024 [anexo] art. 11 n.os 2 a 7 (vigor 2025-05-09). Share of the support
counted towards the climate targets (milli-percent), when the article fixes one.

100 % for public-infrastructure efficiency (medium renovation or ≥ 30 % GHG cut) and social housing
(medium renovation); 40 % for drinking water (n.º 4, the two tests read as cumulative) and waste
water (net-zero build or ≥ 10 % cut by efficiency only); 100 % for urban waste (≥ 50 % by weight
recycled); 40 % for contaminated land turned into a carbon sink. -/
def coeficiente11 : Dominio11 → Medida11 → Option Rate
  | .eficienciaInfraPublicas, m =>
      if peloMenosGrauMedio m.poupancaEnergiaPrimaria || decide (30000 ≤ m.reducaoGEE) then some 100000 else none
  | .habitacaoSocial, m => if peloMenosGrauMedio m.poupancaEnergiaPrimaria then some 100000 else none
  | .aguaConsumoHumano, m => if agua11Literal m then some 40000 else none
  | .aguasResiduais, m =>
      if m.consumoLiquidoNulo || (decide (10000 ≤ m.reducaoConsumoETAR) && m.soEficienciaEnergetica)
      then some 40000 else none
  | .residuosUrbanos, m => if decide (50000 ≤ m.valorizacaoPeso) then some 100000 else none
  | .terrenosContaminados, m => if m.sumidouroCarbono then some 40000 else none

/-- Finding (depends on the reading): if both tests of n.º 4 are cumulative for every work, a water
system without any renovation reduction never counts at 40 %, however efficient. If the second test
is only for renovation works, a new system can count. -/
theorem coef11_n4_obra_nova_nunca (m : Medida11) (h1 : m.reducaoConsumo = 0) (h2 : m.reducaoPerdas = 0) :
    coeficiente11 .aguaConsumoHumano m = none := by
  simp [coeficiente11, agua11Literal, h1, h2]

/-- A new water system at 0,4 kWh and loss index 1,0, with no renovation: excluded if the two tests
are cumulative, counted under the alternative reading. -/
theorem coef11_n4_leituras_diferem :
    let m : Medida11 := ⟨0, 0, 400, 10, 0, 0, false, 0, false, 0, false⟩
    agua11Literal m = false ∧ agua11Alternativa m = true := by
  decide

/-- Under n.º 5 a new net-zero waste-water plant counts at 40 % with no renovation at all. -/
theorem coef11_n5_obra_nova :
    coeficiente11 .aguasResiduais ⟨0, 0, 0, 0, 0, 0, true, 0, false, 0, false⟩ = some 40000 := by
  decide

/-! ## Art. 13 — maximum co-financing rates -/

/-- Regional programmes named in art. 13 n.º 1 b). -/
inductive ProgramaRegional | norte | centro | alentejo | lisboa | algarve
  deriving DecidableEq, Repr

/-- Fund (and programme) of an approved operation. -/
inductive Fundo13
  | coesao
  | federRegional (p : ProgramaRegional)
  | federOutro
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 13 n.º 1 (vigor 2026-06-27). Reference maximum rates (milli-percent): 85 %
Cohesion Fund; FEDER 85 % Norte/Centro/Alentejo, 40 % Lisboa, 60 % Algarve. -/
def taxaReferencia13 : Fundo13 → Option Rate
  | .coesao => some 85000
  | .federRegional .norte | .federRegional .centro | .federRegional .alentejo => some 85000
  | .federRegional .lisboa => some 40000
  | .federRegional .algarve => some 60000
  | .federOutro => none

/-- Source: Portaria 125/2024 [anexo] art. 13 n.os 2 e 3 (vigor 2026-06-27). Applicable maximum: up to 100 % when the
managing authority shows the priority rate is respected (n.º 2); +10 p.p. for the mid-term-review priorities of
Regulation (UE) 2025/1914 (n.º 3); otherwise the n.º 1 rate. Section-specific rules of chapter III are outside. -/
def taxaMax13 (f : Fundo13) (n2Demonstrado prioridadeRevisao : Bool) : Option Rate :=
  (taxaReferencia13 f).map fun r =>
    if n2Demonstrado then 100000 else if prioridadeRevisao then r + 10000 else r

theorem taxa13_n3_max95 (f : Fundo13) (r : Int) (h : taxaMax13 f false true = some r) : r ≤ 95000 := by
  cases f with
  | coesao => simp [taxaMax13, taxaReferencia13] at h; subst h; decide
  | federRegional p => cases p <;> simp [taxaMax13, taxaReferencia13] at h <;> subst h <;> decide
  | federOutro => simp [taxaMax13, taxaReferencia13] at h

/-! ## Art. 14 — obligations of beneficiaries -/

/-- Source: Portaria 125/2024 [anexo] art. 14 n.º 1 b) (vigor 1900-01-01). Execution must start within 90 working days
of the start date foreseen in the approval decision, unless a justified reason is accepted by the managing authority. -/
def inicioCumprido (diasUteisDesdeInicioPrevisto : Nat) (motivoAceite : Bool) : Bool :=
  decide (diasUteisDesdeInicioPrevisto ≤ 90) || motivoAceite

/-- Source: Portaria 125/2024 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The operation is concluded when all works are
finished and delivered and all expenditure is fully paid: the later of the two dates. -/
def dataConclusao (entregaTrabalhos pagamentoIntegral : Date) : Date := maxDate entregaTrabalhos pagamentoIntegral

/-- Source: Portaria 125/2024 [anexo] art. 14 n.º 1 j) (vigor 1900-01-01). Within 90 working days of conclusion
(unless an exceptional case of DL 20-A/2023 art. 28 n.º 12 b) applies): final-balance claim, final report, provisional
acceptance and final account (when applicable) and accounting statements. -/
def saldoFinalCumprido (diasUteisDesdeConclusao : Nat) (excecao : Bool)
    (pedido relatorio autoRececao extratos : Bool) : Bool :=
  (decide (diasUteisDesdeConclusao ≤ 90) || excecao) && pedido && relatorio && autoRececao && extratos

theorem conclusao_apos_pagamento (e p : Date) : p.key ≤ (dataConclusao e p).key := by
  unfold dataConclusao maxDate; split <;> omega

/-! ## Art. 15 — operations of 50 M€ or more -/

/-- Source: Portaria 125/2024 [anexo] art. 15 n.º 1 (vigor 1900-01-01). From a total eligible cost of 50 M€, the
operation must also present feasibility studies, a cost-benefit analysis and an environmental-impact analysis. -/
def elegivel15 (custoTotalElegivel : Cents) (estudosViabilidade analiseCustoBeneficio analiseAmbiental : Bool) : Bool :=
  decide (custoTotalElegivel < 50000000 * euro) ||
    (estudosViabilidade && analiseCustoBeneficio && analiseAmbiental)

/-! ## Art. 16 — net revenue -/

/-- Source: Portaria 125/2024 [anexo] art. 16 n.º 1 (vigor 2026-06-27). Eligible expense is reduced in advance for net
revenue in operations of at least 1 M€ of total eligible cost that are not State aid and whose support is not set by
lump sums or unit-cost scales. -/
def reducaoReceitaAplicavel (custoTotalElegivel : Cents) (auxilioEstado custosSimplificados : Bool) : Bool :=
  decide (1000000 * euro ≤ custoTotalElegivel) && !auxilioEstado && !custosSimplificados

/-- Sections of the regulation with a flat net-revenue rate. -/
inductive Seccao16 | vi | vii | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 16 n.º 3 (vigor 2026-06-27). Flat net-revenue percentage that may replace
the calculation: 25 % in section VI, 20 % in section VII (milli-percent). -/
def taxaForfetaria16 : Seccao16 → Option Rate
  | .vi => some 25000
  | .vii => some 20000
  | .outra => none

/-! ## Art. 17 — output and result indicators -/

/-- Source: Portaria 125/2024 [anexo] art. 17 n.os 5 e 7 (vigor 1900-01-01). Reduction (milli-percent, i.e. p.p. of
the rate or % of the final eligible cost): 0,5 per whole p.p. below the tolerance threshold, at most 5. -/
def reducao17 (grau limiar : Int) : Int :=
  if grau < limiar then min (500 * ((limiar - grau) / 1000)) 5000 else 0

/-- The two routes of art. 17 n.º 7. -/
inductive Via17 | taxaCofinanciamento | custoTotal
  deriving DecidableEq, Repr

/-- Source: Portaria 125/2024 [anexo] art. 17 n.º 8 (vigor 1900-01-01). When the national counterpart comes from public
funds other than the beneficiary's budget, the reduction applies to the total eligible cost. -/
def viaAdmissivel17 (contrapartidaOutrosFundos : Bool) : Via17 → Bool
  | .taxaCofinanciamento => !contrapartidaOutrosFundos
  | .custoTotal => true

/-- Source: Portaria 125/2024 [anexo] art. 17 n.os 3, 7 e 9 (vigor 1900-01-01). Applicable reduction (milli-percent):
the aviso's own rule when it sets one (n.º 3); for simplified costs whose only indicator sets the eligible cost, only
that methodology applies (no extra reduction here) and under a fixed amount any shortfall loses the whole grant
(100 %); otherwise the supplementary rule of n.º 7. -/
def reducaoAplicavel17 (regraAviso : Option Rate) (custoSimplificadoIndicadorBase montanteFixo : Bool)
    (grau limiar : Rate) : Rate :=
  match regraAviso with
  | some r => r
  | none =>
    if custoSimplificadoIndicadorBase then
      (if montanteFixo && decide (grau < 100000) then 100000 else 0)
    else reducao17 grau limiar

theorem reducao17_max (g l : Int) : reducao17 g l ≤ 5000 := by
  unfold reducao17; split <;> omega

/-- The 5 ceiling is reached 10 p.p. below the threshold. -/
theorem reducao17_10pp (l : Int) : reducao17 (l - 10000) l = 5000 := by
  unfold reducao17
  have : (l - (l - 10000)) / 1000 = 10 := by omega
  simp [this]; omega

/-- Less than one whole p.p. below the threshold costs nothing. -/
theorem reducao17_menos_1pp (g l : Int) (h : l - 1000 < g) : reducao17 g l = 0 := by
  unfold reducao17; split
  · have : (l - g) / 1000 = 0 := by omega
    rw [this]; omega
  · rfl

/-! ## Art. 21 — section I eligibility -/

/-- Inputs of art. 21. -/
structure Operacao21 where
  otimizacaoInteressePublico : Bool   -- n.º 1 a)
  auditoriaExAnte : Bool              -- b)
  certificadoValido : Bool            -- c)
  posseCompativel : Bool              -- d)
  poupancaEnergiaPrimaria : Rate      -- e)
  reducaoGEE : Rate                   -- e)
  tipologia19aD : Bool                -- e): operations of art. 19 a) to d)
  prioridadeEficiencia : Bool         -- f)
  operacao19 : Bool                   -- n.º 2: operations identified in art. 19
  alinhamentoEstrategico : Bool       -- n.º 2
  sensibilizacao : Bool               -- n.º 2: awareness, information, planning actions
  hidricaOuRenovavel : Bool           -- n.º 3
  renovacaoIntegrada : Bool           -- n.º 3

/-- Source: Portaria 125/2024 [anexo] art. 21 n.º 1 e) (vigor 2026-06-27). At least a medium-grade renovation, or, for
art. 19 a) to d) operations, a GHG reduction of at least 30 %. -/
def criterio21e (o : Operacao21) : Bool :=
  peloMenosGrauMedio o.poupancaEnergiaPrimaria || (o.tipologia19aD && decide (30000 ≤ o.reducaoGEE))

/-- Source: Portaria 125/2024 [anexo] art. 21 n.os 1 a 3 (vigor 2026-06-27). Criteria a) to f), with b) to f) waived for
awareness/information/planning actions; strategic alignment for art. 19 operations; water/material efficiency and
renewable self-consumption only inside integrated renovations. -/
def elegivel21 (o : Operacao21) : Bool :=
  o.otimizacaoInteressePublico &&
  (o.sensibilizacao ||
    (o.auditoriaExAnte && o.certificadoValido && o.posseCompativel && criterio21e o && o.prioridadeEficiencia)) &&
  (!o.operacao19 || o.alinhamentoEstrategico) &&
  (!o.hidricaOuRenovavel || o.renovacaoIntegrada)

/-- Every eligible non-awareness section I operation of art. 19 a) to d) meets the 100 % climate test of art. 11 n.º 2. -/
theorem elegivel21_conta_100 (o : Operacao21) (h : elegivel21 o = true) (hs : o.sensibilizacao = false)
    (ht : o.tipologia19aD = true) (m : Medida11) (hp : m.poupancaEnergiaPrimaria = o.poupancaEnergiaPrimaria)
    (hg : m.reducaoGEE = o.reducaoGEE) :
    coeficiente11 .eficienciaInfraPublicas m = some 100000 := by
  have he : criterio21e o = true := by
    unfold elegivel21 at h; rw [hs] at h
    simp only [Bool.false_or, Bool.and_eq_true] at h
    exact h.1.1.2.1.2
  unfold criterio21e at he; rw [ht] at he
  dsimp only [coeficiente11]; rw [hp, hg]
  cases hpm : peloMenosGrauMedio o.poupancaEnergiaPrimaria
  · rw [hpm] at he; simp at he; simp [he]
  · rfl

/-! ## Art. 40 — complementarity between funding sources -/

/-- Funding sources. -/
inductive Fonte | fundoCoesao | feder | programaRegional | prr
  deriving DecidableEq, Repr

def d2025_06_30 : Date := ⟨2025, 6, 30⟩
def d2025_07_01 : Date := ⟨2025, 7, 1⟩
def d2025_12_31 : Date := ⟨2025, 12, 31⟩
def d2026_01_01 : Date := ⟨2026, 1, 1⟩

/-- Source: Portaria 125/2024 [anexo] art. 40 n.º 1 b) (vigor 2026-06-27). Sources of the ICNF forest-sapper programme
on a date: regional programmes from 31 Dec 2025, PRR up to that date (both inclusive). -/
def fontesSapadores (d : Date) : List Fonte :=
  (if d2025_12_31 ≤ d then [Fonte.programaRegional] else []) ++ (if d ≤ d2025_12_31 then [Fonte.prr] else [])

theorem sapadores_sobreposicao : fontesSapadores d2025_12_31 = [.programaRegional, .prr] := by decide

/-- Source: Portaria 125/2024 [anexo] art. 40 n.º 2 (vigor 2026-06-27). Until 31 Dec 2025, vehicles and PPE for the
AHBV are eligible for the regional programmes only if the PRR support does not ensure the DECIR minimum. -/
def ahbvElegivelRegional (d : Date) (prrGaranteMinimo : Bool) : Bool :=
  !(d ≤ d2025_12_31) || !prrGaranteMinimo

/-- Source: Portaria 125/2024 [anexo] art. 40 n.º 3 (vigor 2026-06-27). Urban flood-risk actions: Cohesion Fund if
submitted from 1 July 2025 and costing more than 5 M€; FEDER (regional programmes) otherwise. -/
def fonteCheias (submissao : Date) (custoTotal : Cents) : Fonte :=
  if d2025_07_01 ≤ submissao && decide (custoTotal > 5000000 * euro) then .fundoCoesao else .feder

/-- Source: Portaria 125/2024 [anexo] art. 40 n.º 4 (vigor 2026-06-27). Monitoring / decision-support applications on
urban floods: Cohesion Fund from 1 July 2025 when exclusively of that nature; FEDER for the others submitted up to 30
June 2025; nothing said otherwise. -/
def fonteMonitorizacao (submissao : Date) (exclusivamenteMonitorizacao : Bool) : Option Fonte :=
  if d2025_07_01 ≤ submissao && exclusivamenteMonitorizacao then some .fundoCoesao
  else if submissao ≤ d2025_06_30 then some .feder
  else none

/-- At exactly 5 M€ the action stays with FEDER; one cent more moves it to the Cohesion Fund. -/
theorem cheias_limiar :
    fonteCheias d2025_07_01 (5000000 * euro) = .feder ∧
    fonteCheias d2025_07_01 (5000000 * euro + 1) = .fundoCoesao := by decide

/-! ## Art. 52 — section VI eligibility -/

/-- Inputs of art. 52. -/
structure Operacao52 where
  criteriosN1 : Bool                     -- n.º 1 a) to k), each met or not applicable
  modernizacao : Bool
  anosDesdeCofinanciamentoUE : Option Nat
  aumentoCapacidadeOuFaseAdicional : Bool
  reutilizacaoRegaAgricola : Bool
  energiaOuEficiencia : Bool
  projetoIntegrado : Bool
  avisoExigeAnexoI : Bool               -- n.º 4
  cumpreAnexoI : Bool

/-- Source: Portaria 125/2024 [anexo] art. 52 n.os 1 a 4 (vigor 2026-06-27). Criteria of n.º 1; exclusion of
modernisation co-financed by EU funds less than 10 years ago (unless it increases treatment capacity or adds treatment
phases) and of water reuse for agricultural irrigation; renewables/efficiency only in integrated projects; Annex I
requirements when the aviso makes them a condition. -/
def elegivel52 (o : Operacao52) : Bool :=
  o.criteriosN1 &&
  !(o.modernizacao && !o.aumentoCapacidadeOuFaseAdicional &&
    (match o.anosDesdeCofinanciamentoUE with | some a => decide (a < 10) | none => false)) &&
  !o.reutilizacaoRegaAgricola &&
  (!o.energiaOuEficiencia || o.projetoIntegrado) &&
  (!o.avisoExigeAnexoI || o.cumpreAnexoI)

/-! ## Art. 54 and 61 — additional eligible expenses (sections VI and VII) -/

/-- Source: Portaria 125/2024 [anexo] art. 54 a), b) e d) (vigor 1900-01-01). Section VI: start-up and testing costs
while the service is not charged, for at most six months; restoring accesses up to 25 % of the total eligible value of
the water/sanitation works; house connections that are not a charge on users. -/
def testes54 (meses : Nat) (servicoCobrado : Bool) : Bool := decide (meses ≤ 6) && !servicoCobrado

/-- Source: Portaria 125/2024 [anexo] art. 54 b) (vigor 1900-01-01). Restored accesses within 25 % of the works. -/
def acessibilidades54 (custo valorEmpreitadas : Cents) : Bool := decide (custo * 100 ≤ valorEmpreitadas * 25)

/-- Source: Portaria 125/2024 [anexo] art. 54 d) (vigor 1900-01-01). House connections not charged to users. -/
def ramais54 (encargoUtentes : Bool) : Bool := !encargoUtentes

/-- Source: Portaria 125/2024 [anexo] art. 61 n.º 1 c) (vigor 2025-05-09). Section VII: tests and trials for at most
six months and only if their costs are not charged to users. -/
def testes61 (meses : Nat) (custosCobrados : Bool) : Bool := decide (meses ≤ 6) && !custosCobrados

/-- Source: Portaria 125/2024 [anexo] art. 61 n.º 1 b) e n.º 2 (vigor 2025-05-09). Section VII: restoring accesses is
eligible with no cap; under art. 9 n.º 1 d) the purchase of clean vehicles (Directive 2009/33/CE) is eligible. -/
def acessibilidades61 (_custo _valorEmpreitadas : Cents) : Bool := true

/-- Source: Portaria 125/2024 [anexo] art. 61 n.º 2 (vigor 2025-05-09). Vehicles are eligible equipment when clean. -/
def veiculoElegivel61 (naoPoluente : Bool) : Bool := naoPoluente

theorem acessibilidades_54_vs_61 :
    acessibilidades54 (30 * euro) (100 * euro) = false ∧ acessibilidades61 (30 * euro) (100 * euro) = true := by
  decide

/-! ## Art. 55 and 62 — fund by region and submission date -/

/-- NUTS II regions. -/
inductive Regiao | norte | centro | lisboa | alentejo | algarve | ram | raa
  deriving DecidableEq, Repr

def continente : Regiao → Bool
  | .norte | .centro | .lisboa | .alentejo | .algarve => true
  | _ => false

/-- Mainland regions other than Lisbon, named for FEDER in arts. 55 and 62. -/
def regioesFeder : Regiao → Bool
  | .norte | .centro | .alentejo | .algarve => true
  | _ => false

/-- Source: Portaria 125/2024 [anexo] art. 55 (vigor 2026-06-27). Section VI: Cohesion Fund for art. 50 a) "em alta"
operations on the mainland submitted after 1 Jan 2026; FEDER (regional programmes) for the remaining operations in
Norte, Centro, Alentejo and Algarve; none otherwise. -/
def fonte55 (tipologia50a emAlta : Bool) (r : Regiao) (submissao : Date) : Option Fonte :=
  if tipologia50a && emAlta && continente r && decide (d2026_01_01 < submissao) then some .fundoCoesao
  else if regioesFeder r then some .feder
  else none

/-- Source: Portaria 125/2024 [anexo] art. 62 (vigor 2026-06-27). Section VII: Cohesion Fund for art. 57 c) operations
on the mainland and art. 57 a) operations on the mainland or RAM submitted after 1 Jan 2026; FEDER for the rest in
Norte, Centro, Alentejo and Algarve; none otherwise. -/
def fonte62 (tipologia57c tipologia57a : Bool) (r : Regiao) (submissao : Date) : Option Fonte :=
  if tipologia57c && continente r then some .fundoCoesao
  else if tipologia57a && (continente r || r == .ram) && decide (d2026_01_01 < submissao) then some .fundoCoesao
  else if regioesFeder r then some .feder
  else none

theorem fonte55_1jan2026 : fonte55 true true .norte d2026_01_01 = some .feder := by decide

theorem fonte55_lisboa_antes_2026 (a b : Bool) : fonte55 a b .lisboa d2025_12_31 = none := by
  cases a <;> cases b <;> decide

theorem fonte62_ram_2025 : fonte62 false true .ram d2025_12_31 = none := by decide

end Law.Acts.Portaria_125_2024.P013
