import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Lei 98/2021 (Lei de Bases do Clima) — batch 007

## Articles formalized ([corpo])
9 (debate sessions on request of ≥ 30 citizens), 10 (portal within one year of entry into force),
14 (municipal and regional climate-action plans within 24 months), 17 (critical zones; biennial security report
by 31 March), 18 (neutrality by 2050, study of 2045 by 2025), 19 (mitigation targets vs. 2005, LULUCF sink
≥ 13 Mt on average 2045-2050), 20 (planning instruments: CAC 20 days, five-year updates, carbon budgets, PNEC
10 years, 90-day vote), 22 (five-year sectoral mitigation plans, first set within 24 months), 23 (ENAAC:
10 years, mid-term update, CAC 20 days, 90-day vote), 24 (five-year sectoral adaptation plans, three areas),
26 (annual reports, CAC 20 days after presentation), 28 c) (fossil-fuel subsidies phased out by 2030),
36 (public patrimony / divestment by 2030, strategic-interest exception), 39 n.º 2 d) (fossil gas eliminated by
2040), 52 n.º 3 d) iii) (deposit-return systems by 2025), 68 (green industrial strategy within 24 months,
seven consulted entities), 73 (AR neutrality by 2025, carbon report in the first year of each legislature),
74 (priority sectoral plans by end of 2023), 75, 76, 77, 79 (one-year deliverables), 78 (one year after
publication / after entry into force).

Triaged: art. 15 (open-textured foreign-policy objectives).

## Modelling choices and readings
* Entry into force: art. 81 (outside the batch, read from the DB) — "primeiro dia do segundo mês seguinte ao da
  sua publicação"; publication 2021-12-31 (DR n.º 253/2021, as printed in the DB header) gives 2022-02-01.
* Periods in months/years use `Law.Civil.GeralObrigacoes.addMonths` / `addYears` (CC art. 279 c)); periods in
  days add `k` days to the trigger day (the day of the trigger excluded, CC art. 279 b)).
* "até <ano>" (arts. 18, 28, 36, 39, 52, 73) is read as "by 31 December of that year"; "até ao final do ano de
  2023" (art. 74) is explicitly 2023-12-31.
* Art. 17 n.º 11 "até 31 de março de cada biénio": the text does not fix which years open a biennium; the
  opening year is an input, the deadline is 31 March of it.
* Art. 19: emissions in kt CO2e (Nat), targets in milli-percent; "redução de, pelo menos, r %" ⇔
  `e * 100000 ≤ e2005 * (100000 - r)`. Art. 19 n.º 3: the averaging window "entre 2045 e 2050" is read as
  inclusive (six years); the sum of six yearly sinks is compared with 6 × 13 Mt.
* Judgment inputs (Bool): taxonomy compliance and "interesse estratégico nacional" (art. 36), whether
  environmental parameters reach or are forecast to reach values endangering health (art. 17 n.º 4).

## Findings
* `target2040_readings_differ`: depends on the reading. Art. 19 n.º 2 b) sets for 2040 «uma redução
  de, pelo menos, 65 a 75 %».
  - «pelo menos» governs the whole range: the minimum is not one number, and the text does not say
    whether a reduction of 70 % meets the target (nor any other from 65 % to below 75 %);
  - «pelo menos» goes with the 65 %, and the 75 % states the ambition: 70 % meets the target
    (`.pisoInferior`). No defect;
  - the 75 % is required: 70 % fails the target (`.pisoSuperior`). No defect.
* `budgets_overlap_2025`, `quinquenio_2025_2030_is_six_years`: depends on the reading. Art. 20 n.º 8
  provides carbon budgets «para o período 2023-2025 e para o quinquénio 2025-2030».
  - both ends of each period count: 2025 is in both budgets, and 2025-2030 has six years, against
    the word «quinquénio» and the «limite total de cinco anos» of n.º 7;
  - 2025 is the final mark of the first period and the initial mark of the second, which runs from
    the end of 2025 to the end of 2030: five years and no overlap, as «quinquénio» and n.º 7 say. No
    defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 78: n.º 1 counts one year from *publication* (2022-12-31), n.º 2 from *entry into force* (2023-02-01)
  (`art78_triggers_differ`). Different addressees; noted only.
* Art. 74 (priority sectors by 2023-12-31) is earlier than art. 22 n.º 3 (first set within 24 months, 2024-02-01)
  (`art74_before_art22`): a stricter subset deadline, not a conflict.
* Art. 20 n.º 7 sets five-year carbon budgets; n.º 8's 2023-2025 budget is three years ("excecionalmente").
* Art. 23 n.º 2 (ENAAC horizon compatible with PNEC) holds by construction: both 10 years.
* Art. 68 n.º 5 adds the Confederação Empresarial de Portugal to the six entities of arts. 20 n.º 4 / 23 n.º 7.
* Art. 73 (AR neutral by 2025) is earlier than the State's 2050 target (art. 18): consistent.

## Left out
Art. 9 n.º 1/3, 10 n.º 1 (content of the portal), 14 n.º 1/4-8, 17 n.º 1-3/5-10/12, 18 n.º 3-5, 19 n.º 4-5,
20 n.º 10, 23 n.º 3-4, 26 n.º 4, 28 (other principles), 36 n.º 4, 39 (other principles), 52 (other measures),
68 n.º 2/6: programmatic duties without a decidable condition.
-/

namespace Law.Acts.Lei_98_2021.P007

open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## Entry into force -/

/-- Publication date of Lei 98/2021 (DR n.º 253/2021, Série I, 2021-12-31, per the DB header). -/
def publicacao : Date := ⟨2021, 12, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 81 (vigor 1900-01-01). "entra em vigor no primeiro dia do segundo mês
seguinte ao da sua publicação": first day of the second month after the publication month. -/
def entradaEmVigor : Date :=
  let n := publicacao.y * 12 + (publicacao.m - 1) + 2
  ⟨n / 12, n % 12 + 1, 1⟩

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2022, 2, 1⟩ := by decide

/-- Deadline `k` months after entry into force (CC art. 279 c)). -/
def monthsAfterEIF (k : Nat) : Date := addMonths entradaEmVigor k

/-! ## Art. 9 — debate sessions -/

/-- Source: Lei 98/2021 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Sessions of clarification and debate must be
organised on the Administration's initiative or at the request of at least 30 citizens. -/
def minRequerentes : Nat := 30

/-- Source: Lei 98/2021 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Whether a debate session is due. -/
def sessaoDevida (iniciativaAdministracao : Bool) (requerentes : Nat) : Bool :=
  iniciativaAdministracao || decide (minRequerentes ≤ requerentes)

theorem sessao_threshold : sessaoDevida false 29 = false ∧ sessaoDevida false 30 = true := by decide

theorem sessao_mono (a : Bool) {n m : Nat} (h : n ≤ m) (hs : sessaoDevida a n = true) :
    sessaoDevida a m = true := by
  unfold sessaoDevida minRequerentes at *
  cases a <;> simp_all <;> omega

/-! ## One-year and 24-month deliverables -/

/-- Source: Lei 98/2021 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Portal and databases approved by portaria and
operational "no prazo de um ano após a entrada em vigor". -/
def prazoPortal : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Municipal climate-action plan approved by the
assembleia municipal within 24 months of entry into force. -/
def prazoPlanoMunicipal : Date := monthsAfterEIF 24

/-- Source: Lei 98/2021 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Regional climate-action plan drawn up by each
CCDR within 24 months of entry into force. -/
def prazoPlanoRegional : Date := monthsAfterEIF 24

/-- Source: Lei 98/2021 [corpo] art. 22 n.º 3 (vigor 1900-01-01). First set of sectoral mitigation plans approved
within 24 months of entry into force. -/
def prazoPrimeirosPlanosMitigacao : Date := monthsAfterEIF 24

/-- Source: Lei 98/2021 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Green industrial strategy presented to the AR
within 24 months of entry into force. -/
def prazoEstrategiaIndustrialVerde : Date := monthsAfterEIF 24

/-- Source: Lei 98/2021 [corpo] art. 75 (vigor 1900-01-01). Report on diplomas diverging from the climate
targets, within one year of entry into force. -/
def prazoRelatorioDivergencia : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 76 (vigor 1900-01-01). Regulation on climate-risk information in financial
assets, within one year of entry into force. -/
def prazoRegulamentacaoAtivos : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 77 (vigor 1900-01-01). Finance minister's report on the patrimony,
investments, holdings and subsidies of art. 36, within one year of entry into force. -/
def prazoRelatorioPatrimonio : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 78 n.º 1 (vigor 1900-01-01). Regulators identify corporate-governance
changes "no prazo de um ano após a publicação" (trigger: publication, not entry into force). -/
def prazoReguladores : Date := addYears publicacao 1

/-- Source: Lei 98/2021 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Government report on revising the Código das
Sociedades Comerciais, within one year of entry into force. -/
def prazoRelatorioCSC : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 79 (vigor 1900-01-01). Revision of the hydrocarbons rules presented to the
AR within one year of entry into force. -/
def prazoRevisaoHidrocarbonetos : Date := monthsAfterEIF 12

/-- Source: Lei 98/2021 [corpo] art. 74 (vigor 1900-01-01). Sectoral mitigation and adaptation plans for the
priority sectors approved "até ao final do ano de 2023". -/
def prazoPlanosPrioritarios : Date := ⟨2023, 12, 31⟩

theorem oneYear_deadlines :
    prazoPortal = ⟨2023, 2, 1⟩ ∧ prazoRelatorioDivergencia = ⟨2023, 2, 1⟩ ∧
    prazoReguladores = ⟨2022, 12, 31⟩ ∧ prazoRelatorioCSC = ⟨2023, 2, 1⟩ := by decide

theorem twentyFourMonth_deadlines :
    prazoPlanoMunicipal = ⟨2024, 2, 1⟩ ∧ prazoEstrategiaIndustrialVerde = ⟨2024, 2, 1⟩ := by decide

/-- Art. 78: the two paragraphs of the same article run from different triggers; n.º 1 ends a month earlier. -/
theorem art78_triggers_differ : prazoReguladores < prazoRelatorioCSC := by decide

/-- Art. 74's priority-sector deadline falls before art. 22 n.º 3's general one. -/
theorem art74_before_art22 : prazoPlanosPrioritarios < prazoPrimeirosPlanosMitigacao := by decide

/-! ## Art. 17 — climate security -/

/-- Source: Lei 98/2021 [corpo] art. 17 n.º 4 (vigor 1900-01-01). A zone must be declared critical (and is then
subject to special civil-protection measures) when environmental-quality parameters reach, or are forecast to
reach, values that may endanger human health or safety. -/
def zonaCritica (atingeValoresPerigosos previsaoDeAtingir : Bool) : Bool :=
  atingeValoresPerigosos || previsaoDeAtingir

/-- Source: Lei 98/2021 [corpo] art. 17 n.º 11 (vigor 1900-01-01). Biennial climate-security report (with CAC
opinion) due "até 31 de março de cada biénio"; `anoInicioBienio` is the year opening the biennium (not fixed by
the text). It covers the two previous years. -/
def prazoRelatorioSeguranca (anoInicioBienio : Nat) : Date := ⟨anoInicioBienio, 3, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 17 n.º 11 (vigor 1900-01-01). Years covered: the preceding biennium. -/
def bienioAnterior (anoInicioBienio : Nat) : Nat × Nat := (anoInicioBienio - 2, anoInicioBienio - 1)

theorem zonaCritica_forecast_suffices : zonaCritica false true = true := rfl

/-! ## Arts. 18 and 73 — neutrality -/

/-- Source: Lei 98/2021 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Climate neutrality by 2050: a neutral balance
between GHG emissions and sequestration by sinks (kt CO2e). -/
def anoNeutralidade : Nat := 2050

/-- Source: Lei 98/2021 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Neutral balance in a year at or after 2050. -/
def neutralidadeCumprida (ano emissoes sequestro : Nat) : Bool :=
  decide (ano < anoNeutralidade) || decide (emissoes ≤ sequestro)

/-- Source: Lei 98/2021 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The Government studies, "até 2025",
bringing neutrality forward to 2045 at the latest. -/
def prazoEstudoAntecipacao : Date := ⟨2025, 12, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Candidate anticipated neutrality year. -/
def anoNeutralidadeAntecipada : Nat := 2045

/-- Source: Lei 98/2021 [corpo] art. 73 n.º 1 (vigor 1900-01-01). The Assembleia da República aims at climate
neutrality by 2025. -/
def anoNeutralidadeAR : Nat := 2025

/-- Source: Lei 98/2021 [corpo] art. 73 n.º 2 (vigor 1900-01-01). Carbon-impact report on the previous
legislature, due within the first year of each legislature (start date input). -/
def prazoRelatorioImpacteAR (inicioLegislatura : Date) : Date := addYears inicioLegislatura 1

theorem neutrality_order : anoNeutralidadeAR < anoNeutralidadeAntecipada ∧
    anoNeutralidadeAntecipada < anoNeutralidade := by decide

/-! ## Art. 19 — mitigation targets -/

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Targets approved by the AR on a five-year
basis with a 30-year horizon. -/
def periodicidadeMetas : Nat := 5

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Horizon of the targets, in years. -/
def horizonteMetas : Nat := 30

/-- Reduction of at least `r` milli-percent of emissions `e` relative to 2005 emissions `e2005`. -/
def reducaoPeloMenos (r : Rate) (e2005 e : Nat) : Bool :=
  decide ((e : Int) * 100000 ≤ (e2005 : Int) * (100000 - r))

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 2 a) (vigor 1900-01-01). By 2030, at least 55 % below 2005
(excluding land use and forests). -/
def meta2030 : Rate := 55000

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 2 b) (vigor 1900-01-01). By 2040, "pelo menos, 65 a 75 %": lower
end of the range. -/
def meta2040Min : Rate := 65000

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 2 b) (vigor 1900-01-01). Upper end of the 2040 range. -/
def meta2040Max : Rate := 75000

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 2 c) (vigor 1900-01-01). By 2050, at least 90 % below 2005. -/
def meta2050 : Rate := 90000

/-- Readings of art. 19 n.º 2 b). -/
inductive Leitura2040 | pisoInferior | pisoSuperior
  deriving DecidableEq, Repr

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Whether emissions `e` in the target year meet
the target (`none` for years without a target); 2040 depends on the reading of "65 a 75 %". -/
def metaCumprida (leitura : Leitura2040) (ano e2005 e : Nat) : Option Bool :=
  if ano = 2030 then some (reducaoPeloMenos meta2030 e2005 e)
  else if ano = 2040 then
    some (reducaoPeloMenos (if leitura = .pisoInferior then meta2040Min else meta2040Max) e2005 e)
  else if ano = 2050 then some (reducaoPeloMenos meta2050 e2005 e)
  else none

/-- Finding that depends on the reading: if the minimum is the whole range, the text does not decide
a 70 % reduction (100 → 30), which meets a floor of 65 % and fails one of 75 %. No defect if the
floor is one of the two. -/
theorem target2040_readings_differ :
    metaCumprida .pisoInferior 2040 100 30 = some true ∧
    metaCumprida .pisoSuperior 2040 100 30 = some false := by decide

/-- The gap is exactly reductions in [65 %, 75 %): for 2005 emissions of 100, the readings agree except for
year-2040 emissions 26..35. -/
theorem target2040_gap : ∀ e : Fin 101,
    (metaCumprida .pisoInferior 2040 100 e.val ≠ metaCumprida .pisoSuperior 2040 100 e.val) ↔
    (26 ≤ e.val ∧ e.val ≤ 35) := by decide

/-- The fixed targets increase over time (including both readings of 2040). -/
theorem targets_increasing : meta2030 < meta2040Min ∧ meta2040Min < meta2040Max ∧ meta2040Max < meta2050 := by
  decide

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 3 (vigor 1900-01-01). LULUCF net sink of at least 13 Mt CO2e on
average between 2045 and 2050 (window read inclusive: six years; values in kt). -/
def metaSumidouroMedio : Nat := 13000

/-- Source: Lei 98/2021 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Average sink over 2045..2050 (kt per year,
indexed by year) is at least 13 Mt: sum ≥ 6 × 13 000 kt. -/
def metaSumidouroCumprida (sumidouro : Nat → Nat) : Bool :=
  decide (6 * metaSumidouroMedio ≤ (List.range 6).foldl (fun acc i => acc + sumidouro (2045 + i)) 0)

/-- A single year below 13 Mt can be offset by others: the target is on the average. -/
theorem sink_average_allows_shortfall :
    metaSumidouroCumprida (fun y => if y = 2045 then 10000 else 13600) = true := by decide

/-! ## Art. 20 — mitigation planning instruments -/

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 1 (vigor 1900-01-01). The three mitigation planning instruments. -/
inductive InstrumentoMitigacao | estrategiaLongoPrazo | orcamentosCarbono | pnec
  deriving DecidableEq, Repr

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 3 (vigor 1900-01-01). The CAC issues its opinion within 20 days of
being consulted. -/
def prazoParecerCAC_instrumento (consulta : Date) : Date := consulta.addDays 20

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Instruments may be updated every five years. -/
def periodoAtualizacaoInstrumentos : Nat := 5

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 6, 7, 9 (vigor 1900-01-01). Time span (years) of each instrument:
long-term strategy 30, carbon budget 5, PNEC 10. -/
def horizonte : InstrumentoMitigacao → Nat
  | .estrategiaLongoPrazo => 30
  | .orcamentosCarbono => 5
  | .pnec => 10

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 7 (vigor 1900-01-01). A carbon budget sets a total five-year limit:
emissions of the period (kt) within the limit. -/
def orcamentoRespeitado (limite : Nat) (emissoesAnuais : List Nat) : Bool :=
  decide (emissoesAnuais.foldl (· + ·) 0 ≤ limite)

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 8 (vigor 1900-01-01). Exceptional budgets "para o período
2023-2025 e para o quinquénio 2025-2030" (inclusive year ranges as printed), defined within one year of entry
into force. -/
def orcamentosExcecionais : List (Nat × Nat) := [(2023, 2025), (2025, 2030)]

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 8 (vigor 1900-01-01). Deadline for defining those budgets. -/
def prazoOrcamentosExcecionais : Date := monthsAfterEIF 12

/-- Year `y` lies in the inclusive range `p`. -/
def emPeriodo (p : Nat × Nat) (y : Nat) : Bool := decide (p.1 ≤ y ∧ y ≤ p.2)

/-- Finding that depends on the reading: if both ends of each period count, 2025 is covered by both
exceptional budgets, and no other year is. No defect if 2025 only marks where one period ends and
the other begins. -/
theorem budgets_overlap_2025 (y : Nat) :
    (emPeriodo (2023, 2025) y && emPeriodo (2025, 2030) y) = true ↔ y = 2025 := by
  simp only [emPeriodo, Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Finding that depends on the reading: if both ends count, 2025-2030 has six years, not a
«quinquénio» (art. 20 n.º 7: five-year budgets). No defect if it runs from the end of 2025. -/
theorem quinquenio_2025_2030_is_six_years :
    2030 - 2025 + 1 = horizonte .orcamentosCarbono + 1 := by decide

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 11 (vigor 1900-01-01). Instruments discussed and voted within
90 days of admission by the AR. -/
def prazoVotacaoInstrumento (admissao : Date) : Date := admissao.addDays 90

/-- Entities that must be heard in the public consultation. -/
inductive EntidadeAuscultada
  | regioesAutonomas | ccdr | anmp | anafre | ces | cnads | cip
  deriving DecidableEq, Repr

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Entities heard on a planning instrument. -/
def auscultadasInstrumento : List EntidadeAuscultada := [.regioesAutonomas, .ccdr, .anmp, .anafre, .ces, .cnads]

/-- Source: Lei 98/2021 [corpo] art. 20 n.º 2, 4 (vigor 1900-01-01). Presentation to the AR is regular only if the
CAC was consulted beforehand, its opinion is published with the presentation, and the public consultation
(with the CAC opinion) heard every listed entity. -/
def apresentacaoRegular (cacConsultado parecerPublicado consultaPublica : Bool)
    (ouvidas : List EntidadeAuscultada) (exigidas : List EntidadeAuscultada) : Bool :=
  cacConsultado && parecerPublicado && consultaPublica && exigidas.all (ouvidas.contains ·)

/-! ## Arts. 22 and 24 — five-year sectoral plans -/

/-- Source: Lei 98/2021 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Sectoral mitigation plans: approved every five
years, in force for five years. Validity window `[approval year, approval year + 5)`. -/
def vigenciaPlanoMitigacao (anoAprovacao : Nat) : Nat × Nat := (anoAprovacao, anoAprovacao + 5)

/-- Source: Lei 98/2021 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Sectoral adaptation plans: approved every five
years, in force for five years. -/
def vigenciaPlanoAdaptacao (anoAprovacao : Nat) : Nat × Nat := (anoAprovacao, anoAprovacao + 5)

/-- Source: Lei 98/2021 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The three areas each adaptation plan covers. -/
inductive AreaAdaptacao | territorio | infraestruturas | atividades
  deriving DecidableEq, Repr

/-- Five-year approval cycle and five-year validity leave neither gap nor overlap between successive plans. -/
theorem plans_tile (a : Nat) :
    (vigenciaPlanoMitigacao a).2 = (vigenciaPlanoMitigacao (a + 5)).1 ∧
    (vigenciaPlanoAdaptacao a).2 = (vigenciaPlanoAdaptacao (a + 5)).1 := by
  simp [vigenciaPlanoMitigacao, vigenciaPlanoAdaptacao]

/-! ## Art. 23 — ENAAC -/

/-- Source: Lei 98/2021 [corpo] art. 23 n.º 1 (vigor 1900-01-01). ENAAC in force for 10 years. -/
def vigenciaENAAC : Nat := 10

/-- Source: Lei 98/2021 [corpo] art. 23 n.º 6 (vigor 1900-01-01). CAC opinion on the ENAAC within at most
20 days of consultation. -/
def prazoParecerCAC_ENAAC (consulta : Date) : Date := consulta.addDays 20

/-- Source: Lei 98/2021 [corpo] art. 23 n.º 8 (vigor 1900-01-01). Mid-term update presented once half of the
ENAAC's validity has elapsed (months from its entry into force). -/
def atualizacaoENAAC (inicio : Date) : Date := addMonths inicio (vigenciaENAAC * 12 / 2)

/-- Source: Lei 98/2021 [corpo] art. 23 n.º 9 (vigor 1900-01-01). ENAAC and updates voted within 90 days of
admission. -/
def prazoVotacaoENAAC (admissao : Date) : Date := admissao.addDays 90

/-- Source: Lei 98/2021 [corpo] art. 23 n.º 7 (vigor 1900-01-01). Entities heard on the ENAAC (same six as
art. 20 n.º 4). -/
def auscultadasENAAC : List EntidadeAuscultada := [.regioesAutonomas, .ccdr, .anmp, .anafre, .ces, .cnads]

/-- Art. 23 n.º 2: the ENAAC period equals the PNEC period (art. 20 n.º 9). -/
theorem enaac_matches_pnec : vigenciaENAAC = horizonte .pnec := rfl

theorem enaac_update_after_five_years : atualizacaoENAAC ⟨2030, 1, 1⟩ = ⟨2035, 1, 1⟩ := by decide

/-! ## Art. 26 — annual reports -/

/-- Source: Lei 98/2021 [corpo] art. 26 n.º 3 (vigor 1900-01-01). CAC opinion on the annual reports (n.º 1, 2)
within 20 days of their presentation to the AR. -/
def prazoParecerCAC_relatorio (apresentacao : Date) : Date := apresentacao.addDays 20

/-! ## Fixed-year targets (arts. 28, 36, 39, 52) -/

/-- Source: Lei 98/2021 [corpo] art. 28 c) (vigor 1900-01-01). National fossil-fuel subsidies (direct or via tax
benefits) eliminated progressively "até 2030". -/
def prazoEliminacaoSubsidiosFosseis : Date := ⟨2030, 12, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 36 n.º 1, 2 (vigor 1900-01-01). Deadline for patrimony to respect the EU
taxonomy and for divestment, "até 2030". -/
def prazoTaxonomiaPatrimonio : Date := ⟨2030, 12, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 36 n.º 1, 2, 3 (vigor 1900-01-01). After the 2030 deadline, a public asset or
holding is in breach iff it does not comply with the taxonomy and is not of national strategic interest. -/
def incumprimentoPatrimonio (data : Date) (cumpreTaxonomia interesseEstrategico : Bool) : Bool :=
  decide (prazoTaxonomiaPatrimonio < data) && !cumpreTaxonomia && !interesseEstrategico

theorem strategic_interest_exempts (d : Date) (c : Bool) : incumprimentoPatrimonio d c true = false := by
  simp [incumprimentoPatrimonio]

/-- Source: Lei 98/2021 [corpo] art. 39 n.º 2 d) (vigor 1900-01-01). Fossil gas eliminated from the national
energy system "até 2040". -/
def prazoEliminacaoGasFossil : Date := ⟨2040, 12, 31⟩

/-- Source: Lei 98/2021 [corpo] art. 52 n.º 3 d) iii) (vigor 1900-01-01). Incentive and returnable-deposit
systems for packaging waste adopted "até 2025". -/
def prazoTaraRetornavel : Date := ⟨2025, 12, 31⟩

/-! ## Art. 68 — green industrial strategy -/

/-- Source: Lei 98/2021 [corpo] art. 68 n.º 4 (vigor 1900-01-01). CAC opinion within 20 days of consultation. -/
def prazoParecerCAC_estrategia (consulta : Date) : Date := consulta.addDays 20

/-- Source: Lei 98/2021 [corpo] art. 68 n.º 5 (vigor 1900-01-01). Seven entities heard, including the
Confederação Empresarial de Portugal. -/
def auscultadasEstrategia : List EntidadeAuscultada :=
  [.regioesAutonomas, .ccdr, .anmp, .anafre, .ces, .cnads, .cip]

theorem art68_adds_cip : auscultadasEstrategia = auscultadasInstrumento ++ [.cip] ∧
    auscultadasENAAC = auscultadasInstrumento := ⟨rfl, rfl⟩

/-- Hearing only the art. 20 entities does not satisfy art. 68 n.º 5. -/
theorem art20_list_insufficient_for_art68 :
    apresentacaoRegular true true true auscultadasInstrumento auscultadasEstrategia = false := by decide

end Law.Acts.Lei_98_2021.P007
