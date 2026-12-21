import Law.Common

/-!
# Portaria 186/2023 (Regulamento do Programa Mar 2030), batch 019: annex arts. 3 to 42

## Articles formalized
art. 3 (definitions: «pequena pesca costeira», «inovação» and its exclusions, the two innovation typologies), 6
(general eligibility of operations, climate resilience for infrastructure of five or more years of useful life), 9
(beneficiaries' obligations: start within 90 working days, five-year / three-year PME lock-in, final claim within 90
days, two-year annual update of the final report, calendar update before the acceptance term), 10 (payments: accepted
payment means, cash only below 250 € per unit, the date from which the final-claim period runs, submission date), 13
(European contribution at most 70 % of the public support), 13-A (penalty of 0,5 % per p.p. below the tolerance
threshold up to 5 %, total loss for fixed amounts, exclusion of n.º 10), 17 (section I eligibility: capacity
increase only under conditions i) to v), supplementary minimum investment 1 000 € / 5 000 €, 60 days of fishing, engine
replacement conditions and the CO2 tests of n.os 3 and 4), 19 (section I beneficiaries: financial autonomy CP/AL ≥ 15
%, or equity ≥ 20 % of the investment), 20 (eligible expenses: consultancy cap min(5 %, 3 000 €), external entity,
12-month accountant, engine-only expenses for typology f)), 21 (non-eligible expenses, five-year repeat rule), 23
(section I support rates 40/50/60/75/100 % and the "highest rate" rule of n.º 3), 30 (scrapping eligibility: 90 days
per year in each of the two prior years, action plan, licence, minimum age), 32 (scrapping premium: C = CB + CR with CB
= 0,70, age depreciation 1,5 % per year beyond 20 up to 15 %, RV), 34 (instruction of scrapping applications), 36
(scrapping obligations: 180 days, five years without registering a new vessel), 40 (aquaculture operations: 10 000 €
minimum, 20 M€ / 4 M€ Algarve maximum, viability study above 50 000 €, 20 % equity, exclusions), 42 (aquaculture
beneficiaries: CP/AT ≥ 15 %, 20 % for non-PME, or equity ≥ 20 % of the investment).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Rate`, 1 % = 1000). Percentages are compared after cross-multiplying,
  never rounded (the text never says how to round). Lengths are in centimetres, power in watts.
* Judgment calls ("adequado grau de maturidade", "devidamente fundamentado", "situação económica ... equilibrada"
  where defined by a ratio is computed, otherwise not), approvals and certificates are `Bool` inputs.
* "N anos contados de" a date is the same calendar day N years later (`addYears`); 29 February is not adjusted (the
  text says nothing). "N dias" are calendar days (`Date.addDays`). The 90 "dias úteis" of art. 9 n.º 1 a) are given as
  the number of working days elapsed (holidays are outside the text).
* Art. 10 n.º 7 fixes the date from which the art. 9 n.º 1 h) 90 days run: the latest of the physical/financial
  conclusion, the last activity and the last invoice (`dataConclusaoRelevante`).
* Art. 13-A n.º 7 "por cada ponto percentual abaixo": counted in whole points (floor) below the threshold; the
  reduction is a share of the total eligible cost of the final balance, capped at 5 % (reached at 10 p.p.).
* Art. 17 n.º 1 c) and art. 40 n.º 1 c): a limit fixed in the aviso replaces the supplementary values (`Option`).
* Art. 17 n.º 3 and n.º 4 c) "menos 20 %" read as "at least 20 % less", like n.º 2 e) "pelo menos, 20 % inferiores".
* Art. 19 n.º 2 / art. 42 n.º 2: "igual ou superior a 15 %" checked as `CP * 100 ≥ 15 * AL` (AT for art. 42); with a
  non-positive asset figure the ratio is undefined and the test fails (`totalPositivo` required).
* Art. 21 d) "objeto de apoio público no Portugal 2030 ou há menos de cinco anos": two alternatives.
* Art. 23: rates are maxima ("até"). n.º 3 resolves overlaps only among b), c), d). `taxa23LeituraA` lets a) (40 %)
  prevail whenever it applies; `taxa23LeituraB` takes the highest of all applicable rates including a).
* Art. 32: the reference-value table of b) and the CR table of f) are "(ver documento original)": the reference value
  and CR are parameters; the depreciation, the age and CB are formalized. C is kept in thousandths (CB = 700).
* Art. 40 n.º 1 e) "mínimo de 20 % de capitais próprios": equity ≥ 20 % of the total investment.

## Notes (not findings)
* Art. 32 c): the 15 % ceiling is reached exactly at 30 years (10 × 1,5 %), as the text says (`dep32_30anos`).
* Art. 17 n.º 1 a) iv) "pelos menos" is a typo for "pelo menos"; n.º 2 e) repeats the 24 m limit of n.º 2 a).
* Art. 17 n.º 1 a) iii) asks for 10 calendar years of registration for a capacity increase, n.º 2 c) only five for an
  engine replacement; both can apply to one operation, and then the stricter one governs (cumulative conditions).
* Art. 19 uses net assets (AL) and one threshold; art. 42 uses total assets (AT) and 20 % for non-PME; a non-PME with
  17 % autonomy passes art. 19 and fails art. 42 (`autonomia_19_vs_42`). Different sections, not a conflict.
* Art. 20 n.º 3: the 5 % limit binds below 60 000 € of other eligible expenses, the 3 000 € limit above
  (`consultoria_cap_3000`).
* Art. 6 b), c), e), f) and art. 40 n.º 1 a), b), f) are judgment inputs; the article lists are "entre outras" for art.
  20 n.º 1 a) to g), so only the closed rules (h), l), j) vi), n.º 3) are encoded.

## Findings
* `taxa23_leituras_diferem` (depends on the reading): art. 23 n.º 2 a) i) (40 % for engine
  replacement) and d) ii) (100 % for operations "que se relacionem com a pequena pesca costeira")
  both cover an engine replacement on a small-scale coastal vessel, a case art. 17 n.º 2 d)
  expressly provides for, and n.º 3 resolves only overlaps among «mais do que uma das alíneas b), c)
  e d)». If neither rate is special, the text does not say whether the maximum is 40 % or 100 %, and
  the same gap exists between a) and b) (collective beneficiaries, 60 %). If a) is the special rule
  for engines (`taxa23LeituraA`, 40 %), or the rate for small-scale coastal fishing prevails
  (`taxa23LeituraB`, 100 %), the maximum is settled and the defect disappears.

## Left out
Art. 9 n.º 1 c), d), e), g), i), j), k) and n.º 4 (obligations without a decidable condition, or set elsewhere);
art. 10 n.os 1, 3, 5, 6, 8; art. 13 n.os 2 to 4 and art. 13-A n.os 1 to 4, 6, 9 (aviso contents, competences);
art. 34 n.º 1 (reference); art. 40 n.º 2 and art. 42 n.º 5, art. 19 n.º 5 (evidence).
-/

namespace Law.Acts.Portaria_186_2023.P019

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- Same calendar day `n` years later (no 29 February adjustment). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Latest of two dates. -/
def maxDate (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 186/2023 [anexo] art. 3 h) (vigor 1900-01-01). «Pequena pesca costeira»: a vessel under 12 m
overall length not using towed gear, or a fisher on foot (e.g. mariscador). -/
def pequenaPescaCostaira (eNavio : Bool) (comprimentoCm : Nat) (artesRebocadas : Bool) (pescadorApeado : Bool) :
    Bool :=
  (eNavio && comprimentoCm < 1200 && !artesRebocadas) || pescadorApeado

/-- Source: Portaria 186/2023 [anexo] art. 3 d) e k) (vigor 1900-01-01). «Inovação»: a new or improved product or
business process, significantly different, of one of the k) typologies, excluding simple replacement or capacity
increase with existing processes (i) and replacement investment or one following a closure (ii). -/
def inovacao (produtoOuProcessoNovo diferenteSignificativamente tipologiaK : Bool)
    (simplesSubstituicaoOuAumentoCapacidade investimentoSubstituicaoOuEncerramento : Bool) : Bool :=
  produtoOuProcessoNovo && diferenteSignificativamente && tipologiaK &&
    !simplesSubstituicaoOuAumentoCapacidade && !investimentoSubstituicaoOuEncerramento

theorem pequenaPesca_comprimento (n : Bool) (c : Nat) (r : Bool) :
    pequenaPescaCostaira n c r false = true → c < 1200 := by
  cases n <;> cases r <;> simp [pequenaPescaCostaira]

/-! ## Art. 6 — general eligibility of operations -/

/-- Inputs of art. 6. -/
structure Operacao6 where
  concluida : Bool                 -- materially concluded or fully executed at application date
  maturidadeAdequada : Bool
  necessidadeJustificada : Bool
  licenciamentos : Bool
  caracterizacaoTecnica : Bool
  indicadoresResultado : Bool
  relocalizacaoComPerdaEmprego : Bool
  infraestrutura : Bool
  vidaUtilAnos : Nat
  resistenciaClimatica : Bool

/-- Source: Portaria 186/2023 [anexo] art. 6 (vigor 1900-01-01). All requirements a) to h); h) climate resilience
only for infrastructure with expected useful life of at least five years. -/
def elegivel6 (o : Operacao6) : Bool :=
  !o.concluida && o.maturidadeAdequada && o.necessidadeJustificada && o.licenciamentos &&
    o.caracterizacaoTecnica && o.indicadoresResultado && !o.relocalizacaoComPerdaEmprego &&
    (!(o.infraestrutura && decide (5 ≤ o.vidaUtilAnos)) || o.resistenciaClimatica)

/-- Infrastructure lasting under five years needs no climate-resilience proof. -/
theorem elegivel6_vida_curta (o : Operacao6) (h : o.vidaUtilAnos < 5) :
    elegivel6 o = elegivel6 { o with resistenciaClimatica := true } := by
  have : decide (5 ≤ o.vidaUtilAnos) = false := by simp; omega
  simp [elegivel6, this]

/-! ## Art. 9 — obligations of beneficiaries -/

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 1 a) (vigor 2026-06-02). Execution must start within 90 working
days of the start date in the approval decision, unless for a reason duly justified and accepted. -/
def inicioCumprido (diasUteisDesdeInicioPrevisto : Nat) (motivoFundamentadoAceite : Bool) : Bool :=
  decide (diasUteisDesdeInicioPrevisto ≤ 90) || motivoFundamentadoAceite

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 1 f) (vigor 2026-06-02). End of the period in which supported goods
cannot be diverted, sold or encumbered without authorization: five years after the Programme's last payment, three
for a PME. -/
def fimInalienabilidade (ultimoPagamento : Date) (pme : Bool) : Date :=
  addYears ultimoPagamento (if pme then 3 else 5)

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 1 f) (vigor 2026-06-02). An unauthorised disposal at `data` breaches
the obligation iff it occurs before the end of the period. -/
def violaInalienabilidade (ultimoPagamento data : Date) (pme autorizado : Bool) : Bool :=
  !autorizado && decide (data.key < (fimInalienabilidade ultimoPagamento pme).key)

/-- Source: Portaria 186/2023 [anexo] art. 10 n.º 7 (vigor 1900-01-01). The final-claim period runs from the latest of
the physical or financial conclusion, the last activity and the last invoice. -/
def dataConclusaoRelevante (conclusao ultimaAtividade ultimaFatura : Date) : Date :=
  maxDate (maxDate conclusao ultimaAtividade) ultimaFatura

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 1 h) (vigor 2026-06-02). The final-balance claim, with the final
report, is due within 90 days of the conclusion of the operation (date as fixed by art. 10 n.º 7). -/
def prazoSaldoFinal (conclusao ultimaAtividade ultimaFatura : Date) : Date :=
  Date.addDays (dataConclusaoRelevante conclusao ultimaAtividade ultimaFatura) 90

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 2 (vigor 2026-06-02). For productive investments whose results come
later, the final report is updated yearly for up to two years from conclusion, extendable when justified. Returns
whether an update falling at `data` is still within the window (an extension removes the limit). -/
def atualizacaoRelatorioDevida (produtivo resultadosDiferidos prorrogado : Bool) (conclusao data : Date) : Bool :=
  produtivo && resultadosDiferidos && (prorrogado || decide (data.key ≤ (addYears conclusao 2).key))

/-- Source: Portaria 186/2023 [anexo] art. 9 n.º 3 (vigor 2026-06-02). The calendar may be updated before signing the
acceptance term if the approved duration is unchanged and the postponed start respects DL 20-A/2023 art. 27 n.º 2
(input). -/
def calendarioAtualizavel (antesTermoAceitacao : Bool) (duracaoAprovada novaDuracao : Nat)
    (respeitaArt27 : Bool) : Bool :=
  antesTermoAceitacao && decide (duracaoAprovada = novaDuracao) && respeitaArt27

/-- A PME is free of the lock-in earlier than a non-PME. -/
theorem pme_prazo_menor (d : Date) :
    (fimInalienabilidade d true).key < (fimInalienabilidade d false).key := by
  simp [fimInalienabilidade, addYears, Date.key]

/-- The final-claim deadline never runs from before the last invoice. -/
theorem prazo_apos_ultima_fatura (c a f : Date) :
    f.key ≤ (dataConclusaoRelevante c a f).key := by
  unfold dataConclusaoRelevante maxDate
  split <;> split <;> simp_all <;> omega

/-! ## Art. 10 — payments -/

/-- Payment means of art. 10 n.º 4. -/
inductive MeioPagamento | transferencia | debito | cheque | numerario
  deriving DecidableEq, Repr

/-- Source: Portaria 186/2023 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Accepted: bank transfer, debit or cheque
evidenced by a bank statement; cash only where it is the most frequent means for that expense and the unit amount is
below 250 €. -/
def pagamentoAceite (m : MeioPagamento) (extratoBancario numerarioMaisFrequente : Bool)
    (valorUnitario : Cents) : Bool :=
  match m with
  | .numerario => numerarioMaisFrequente && decide (valorUnitario < 250 * euro)
  | _ => extratoBancario

/-- Source: Portaria 186/2023 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The presentation date of a payment claim is
its electronic submission date. -/
def dataApresentacaoPedido (dataSubmissao : Date) : Date := dataSubmissao

/-- Cash of exactly 250 € is never accepted (strict limit). -/
theorem numerario_250_recusado (e f : Bool) :
    pagamentoAceite .numerario e f (250 * euro) = false := by
  simp [pagamentoAceite]

/-! ## Art. 13 — public support -/

/-- Source: Portaria 186/2023 [anexo] art. 13 n.º 1 (vigor 2023-10-31). Public support = European + national
contribution; the European contribution may be up to 70 % of it. -/
def contribuicaoEuropeiaValida (europeia nacional : Int) : Bool :=
  decide (0 ≤ europeia) && decide (0 ≤ nacional) && decide (europeia * 100 ≤ 70 * (europeia + nacional))

/-- Equivalently, the national contribution is at least 30 % of the public support. -/
theorem nacional_min_30 (e n : Int) (h : contribuicaoEuropeiaValida e n = true) :
    30 * (e + n) ≤ n * 100 := by
  simp [contribuicaoEuropeiaValida] at h; omega

/-! ## Art. 13-A — penalties for unmet indicators -/

/-- Source: Portaria 186/2023 [anexo] art. 13-A n.os 5 e 7 (vigor 2023-10-31). Reduction rate (milli-percent of the
total eligible cost of the final balance): 0,5 % per whole p.p. below the tolerance threshold, at most 5 %. Degree and
threshold in milli-percent. -/
def taxaReducao13A (grau limiar : Int) : Int :=
  if grau < limiar then min (500 * ((limiar - grau) / 1000)) 5000 else 0

/-- Source: Portaria 186/2023 [anexo] art. 13-A n.os 7, 8 e 10 (vigor 2023-10-31). Reduction amount (10⁻⁵ cent):
none for section I operations by vessel owners/shipowners or for compensations (n.º 10); for simplified costs whose
only indicator sets the eligible cost, only that methodology applies (n.º 8, here: no extra reduction), and for a
fixed amount an unmet indicator means losing the whole grant. -/
def reducao13A (custoElegivel : Cents) (grau limiar : Rate)
    (excluidoN10 custoSimplificadoIndicadorBase montanteFixo : Bool) : Int :=
  if excluidoN10 then 0
  else if custoSimplificadoIndicadorBase then
    (if montanteFixo && decide (grau < 100000) then scaled custoElegivel 100000 else 0)
  else scaled custoElegivel (taxaReducao13A grau limiar)

theorem taxaReducao13A_max (g l : Int) : taxaReducao13A g l ≤ 5000 := by
  unfold taxaReducao13A; split <;> omega

/-- The 5 % ceiling is already reached 10 p.p. below the threshold. -/
theorem taxaReducao13A_10pp (l : Int) : taxaReducao13A (l - 10000) l = 5000 := by
  unfold taxaReducao13A
  have : (l - (l - 10000)) / 1000 = 10 := by omega
  simp [this]; omega

/-- Less than one whole p.p. below the threshold costs nothing. -/
theorem taxaReducao13A_menos_1pp (g l : Int) (h : l - 1000 < g) : taxaReducao13A g l = 0 := by
  unfold taxaReducao13A; split
  · have : (l - g) / 1000 = 0 := by omega
    rw [this]; omega
  · rfl

/-! ## Art. 17 — section I eligibility of operations -/

/-- Source: Portaria 186/2023 [anexo] art. 17 n.º 1 a) (vigor 1900-01-01). An operation may increase fishing capacity
only to improve safety, working conditions or energy efficiency and if: i) balanced segment; ii) length ≤ 24 m; iii)
registered at least 10 calendar years before the application year; iv) prior withdrawal without public aid of at least
equal capacity from the same or an unbalanced segment; v) the GT increase is needed for one of the listed purposes. -/
def aumentoCapacidadeAdmitido (aumentaCapacidade finalidadeSegurancaTrabalhoEnergia segmentoEquilibrio : Bool)
    (comprimentoCm anosRegisto : Nat) (retiradaPreviaCompensatoria gtNecessaria : Bool) : Bool :=
  !aumentaCapacidade ||
    (finalidadeSegurancaTrabalhoEnergia && segmentoEquilibrio && decide (comprimentoCm ≤ 2400) &&
      decide (10 ≤ anosRegisto) && retiradaPreviaCompensatoria && gtNecessaria)

/-- Source: Portaria 186/2023 [anexo] art. 17 n.º 1 c) (vigor 1900-01-01). Minimum eligible investment: the aviso's
limit, or supplementarily 1 000 € for vessels under 12 m and 5 000 € for the others. -/
def investimentoMinimo17 (limiteAviso : Option Cents) (comprimentoCm : Nat) : Cents :=
  match limiteAviso with
  | some l => l
  | none => if comprimentoCm < 1200 then 1000 * euro else 5000 * euro

/-- Inputs of art. 17 n.º 1. -/
structure Operacao17 where
  aumentaCapacidade : Bool
  finalidadeSegurancaTrabalhoEnergia : Bool
  segmentoEquilibrio : Bool
  comprimentoCm : Nat
  anosRegisto : Nat                -- complete calendar years registered before the application year
  retiradaPreviaCompensatoria : Bool
  gtNecessaria : Bool
  construcaoAquisicaoImportacao : Bool
  medidaJovemPescador : Bool
  limiteAviso : Option Cents
  investimentoElegivel : Cents
  licenciadoOuLicenciavel : Bool
  diasPescaDoisAnos : Nat          -- fishing days in the two calendar years before the application

/-- Source: Portaria 186/2023 [anexo] art. 17 n.º 1 (vigor 1900-01-01). All requirements a) to d): capacity rule, no
construction/acquisition/import (save a young-fisher measure), minimum investment, licensed (or licensable with DGRM
declaration) and at least 60 fishing days in the previous two calendar years. -/
def elegivel17 (o : Operacao17) : Bool :=
  aumentoCapacidadeAdmitido o.aumentaCapacidade o.finalidadeSegurancaTrabalhoEnergia o.segmentoEquilibrio
      o.comprimentoCm o.anosRegisto o.retiradaPreviaCompensatoria o.gtNecessaria &&
    (!o.construcaoAquisicaoImportacao || o.medidaJovemPescador) &&
    decide (investimentoMinimo17 o.limiteAviso o.comprimentoCm ≤ o.investimentoElegivel) &&
    o.licenciadoOuLicenciavel && decide (60 ≤ o.diasPescaDoisAnos)

/-- Manufacturer-certified data and fallback evidence for the CO2 test. -/
structure ProvaCO2 where
  certificadoComparavel : Bool     -- certified data allow comparing CO2 or fuel consumption
  reducaoCO2Certificada : Rate     -- certified reduction of CO2 (milli-percent)
  reducaoCombustivelCertificada : Rate
  tecnologiaEficiente : Bool
  diferencaIdadeAnos : Nat
  combustivelMenosCO2 : Bool
  reducaoMedidaCO2 : Rate          -- measured by the competent authority
  reducaoMedidaCombustivel : Rate

/-- Source: Portaria 186/2023 [anexo] art. 17 n.os 3 e 4 (vigor 1900-01-01). The 20 % CO2 reduction is met by
certified 20 % less CO2 or fuel; if certified data do not allow comparison, by efficient technology and ≥ 7 years age
difference, a lower-CO2 fuel or propulsion, or measured 20 % less CO2 or fuel. -/
def reducaoCO2Cumprida (p : ProvaCO2) : Bool :=
  if p.certificadoComparavel then
    decide (20000 ≤ p.reducaoCO2Certificada) || decide (20000 ≤ p.reducaoCombustivelCertificada)
  else
    (p.tecnologiaEficiente && decide (7 ≤ p.diferencaIdadeAnos)) || p.combustivelMenosCO2 ||
      decide (20000 ≤ p.reducaoMedidaCO2) || decide (20000 ≤ p.reducaoMedidaCombustivel)

/-- Source: Portaria 186/2023 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Extra conditions for replacing or modernising
a main or auxiliary engine: length ≤ 24 m, balanced segment, at least five calendar years registered, new power (kW) not
above the current one, and outside small-scale coastal fishing a CO2 reduction of at least 20 %. -/
def elegivelMotor17 (comprimentoCm : Nat) (segmentoEquilibrio : Bool) (anosRegisto : Nat)
    (potenciaNova potenciaAtual : Nat) (pequenaPesca : Bool) (prova : ProvaCO2) : Bool :=
  decide (comprimentoCm ≤ 2400) && segmentoEquilibrio && decide (5 ≤ anosRegisto) &&
    decide (potenciaNova ≤ potenciaAtual) && (pequenaPesca || reducaoCO2Cumprida prova)

/-- The supplementary minimum jumps from 1 000 € to 5 000 € at exactly 12 m. -/
theorem minimo17_degrau : investimentoMinimo17 none 1199 = 1000 * euro ∧
    investimentoMinimo17 none 1200 = 5000 * euro := by decide

/-- No engine of higher power is ever eligible, whatever the CO2 evidence. -/
theorem motor_potencia_superior (c a pn pa : Nat) (s pp : Bool) (p : ProvaCO2) (h : pa < pn) :
    elegivelMotor17 c s a pn pa pp p = false := by
  have : decide (pn ≤ pa) = false := by simp; omega
  simp [elegivelMotor17, this]

/-! ## Art. 19 — section I beneficiaries -/

/-- Source: Portaria 186/2023 [anexo] art. 19 n.os 2 e 3 (vigor 1900-01-01). Balanced economic and financial
situation: pre-project financial autonomy CP / AL × 100 ≥ 15 % (last closed year, or later certified accounts). -/
def autonomia19 (capitaisProprios ativoLiquido : Cents) : Bool :=
  decide (0 < ativoLiquido) && decide (15 * ativoLiquido ≤ capitaisProprios * 100)

/-- Source: Portaria 186/2023 [anexo] art. 19 n.º 4 (vigor 1900-01-01). For beneficiaries without activity or accounts
yet due, sole traders without organised accounts and collective actions: equity covers at least 20 % of the total
investment cost. -/
def equilibrio19N4 (capitaisPropriosAfetos custoTotal : Cents) : Bool :=
  decide (20 * custoTotal ≤ capitaisPropriosAfetos * 100)

/-- Source: Portaria 186/2023 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Eligible beneficiary: holds the modification or
engine authorization under DL 73/2020 art. 36 and has a balanced situation (n.º 2 test, or n.º 4 test for the listed
cases). -/
def beneficiario19 (autorizacao casoN4 : Bool) (cp ativoLiquido capitaisAfetos custoTotal : Cents) : Bool :=
  autorizacao && (if casoN4 then equilibrio19N4 capitaisAfetos custoTotal else autonomia19 cp ativoLiquido)

/-! ## Art. 20 — eligible expenses -/

/-- Source: Portaria 186/2023 [anexo] art. 20 n.os 1 l) e 3 (vigor 1900-01-01). Eligible consultancy (by an external
entity only): at most 5 % of the other eligible expenses and at most 3 000 €. Result in 10⁻⁵ cent. -/
def consultoriaElegivel (entidadeExterna : Bool) (pedido restantes : Int) : Int :=
  if entidadeExterna then min (scaled pedido 100000) (min (scaled restantes 5000) (scaled (3000 * euro) 100000))
  else 0

/-- Source: Portaria 186/2023 [anexo] art. 20 n.º 1 j) vi) (vigor 1900-01-01). A certified accountant's services are
eligible for at most 12 months. -/
def mesesContabilistaElegiveis (meses : Nat) : Nat := min meses 12

/-- Source: Portaria 186/2023 [anexo] art. 20 n.º 1 h) (vigor 1900-01-01). For typology art. 16 f) only expenses on
replacing or modernising main or auxiliary engines are eligible. -/
def despesaElegivelTipologiaF (despesaMotor : Bool) : Bool := despesaMotor

theorem consultoria_cap_3000 (e : Bool) (p r : Int) :
    consultoriaElegivel e p r ≤ scaled (3000 * euro) 100000 := by
  unfold consultoriaElegivel scaled euro; split <;> omega

/-- Above 60 000 € of other expenses, the 3 000 € limit is the binding one. -/
theorem consultoria_3000_vincula (p r : Int) (hp : 3000 * euro ≤ p) (hr : 60000 * euro ≤ r) :
    consultoriaElegivel true p r = scaled (3000 * euro) 100000 := by
  have hp' : (300000 : Int) ≤ p := hp
  have hr' : (6000000 : Int) ≤ r := hr
  unfold consultoriaElegivel scaled euro; rw [if_pos rfl]; omega

/-! ## Art. 21 — non-eligible expenses -/

/-- Source: Portaria 186/2023 [anexo] art. 21 (vigor 1900-01-01). Non-eligible: fish-detection capacity, capacity
increases (save art. 17 n.º 1 a)), investments needed to meet EU law, and works or equipment of the same nature as
others supported in Portugal 2030 or less than five years before. -/
def despesaNaoElegivel21 (detecaoPeixe aumentoCapacidade admitidoArt17 requisitoUniao apoioPT2030 : Bool)
    (apoioAnterior : Option Date) (data : Date) : Bool :=
  detecaoPeixe || (aumentoCapacidade && !admitidoArt17) || requisitoUniao || apoioPT2030 ||
    (match apoioAnterior with
     | some d => decide (data.key < (addYears d 5).key)
     | none => false)

/-! ## Art. 23 — section I support rates -/

/-- Categories of art. 23 n.º 2. -/
structure Categorias23 where
  motorOuAumentoGT : Bool          -- a)
  coletivo : Bool                  -- b)
  categoriaC : Bool                -- c) i)-iii)
  categoriaD : Bool                -- d) i)-iv)

/-- Highest of the b), c), d) rates that apply (n.º 3), if any. -/
def maxBCD (k : Categorias23) : Option Rate :=
  if k.categoriaD then some 100000
  else if k.categoriaC then some 75000
  else if k.coletivo then some 60000
  else none

/-- Source: Portaria 186/2023 [anexo] art. 23 (vigor 1900-01-01). Maximum public support rate, reading A: a) (40 %)
prevails whenever it applies; otherwise the highest applicable of b), c), d) (n.º 3); otherwise 50 % (n.º 1). -/
def taxa23LeituraA (k : Categorias23) : Rate :=
  if k.motorOuAumentoGT then 40000 else (maxBCD k).getD 50000

/-- Source: Portaria 186/2023 [anexo] art. 23 (vigor 1900-01-01). Maximum public support rate, reading B: the highest
of every applicable rate, a) included. -/
def taxa23LeituraB (k : Categorias23) : Rate :=
  (maxBCD k).getD (if k.motorOuAumentoGT then 40000 else 50000)

/-- Finding (depends on the reading): an engine replacement in small-scale coastal fishing (a) i)
and d) ii)) is capped at 40 % if a) prevails and at 100 % if d) does; n.º 3 does not cover a). The
defect is that the text does not choose, and it disappears if either rate is read as special. -/
theorem taxa23_leituras_diferem :
    let k : Categorias23 := ⟨true, false, false, true⟩
    taxa23LeituraA k = 40000 ∧ taxa23LeituraB k = 100000 := by decide

/-- The two readings agree whenever a) does not apply. -/
theorem taxa23_acordo_sem_a (k : Categorias23) (h : k.motorOuAumentoGT = false) :
    taxa23LeituraA k = taxa23LeituraB k := by
  simp [taxa23LeituraA, taxa23LeituraB, h]

/-- They also agree when a) applies alone. -/
theorem taxa23_acordo_a_so (k : Categorias23) (ha : k.motorOuAumentoGT = true)
    (hb : k.coletivo = false) (hc : k.categoriaC = false) (hd : k.categoriaD = false) :
    taxa23LeituraA k = taxa23LeituraB k := by
  simp [taxa23LeituraA, taxa23LeituraB, maxBCD, ha, hb, hc, hd]

/-! ## Art. 30 — scrapping: eligibility of operations -/

/-- Source: Portaria 186/2023 [anexo] art. 30 (vigor 1900-01-01). Active vessel registered in the fleet that fished at
sea at least 90 days in each of the two calendar years before the application (or expression of interest), is in a
CFP art. 22 n.º 4 action plan providing for scrapping, is licensed (or licensable with DGRM declaration) and has at
least the aviso's minimum age. -/
def elegivel30 (ativoRegistado : Bool) (diasAno1 diasAno2 : Nat) (planoAcaoAbate licenciado : Bool)
    (idade idadeMinimaAviso : Nat) : Bool :=
  ativoRegistado && decide (90 ≤ diasAno1) && decide (90 ≤ diasAno2) && planoAcaoAbate && licenciado &&
    decide (idadeMinimaAviso ≤ idade)

/-- 180 days in one year and 0 in the other does not qualify (the 90 days are per year). -/
theorem elegivel30_por_ano (i m : Nat) : elegivel30 true 180 0 true true i m = false := by
  simp [elegivel30]

/-! ## Art. 32 — scrapping premium -/

/-- Source: Portaria 186/2023 [anexo] art. 32 d) (vigor 1900-01-01). Vessel age: application year minus construction
year. -/
def idadeNavio (anoConstrucao anoCandidatura : Nat) : Nat := anoCandidatura - anoConstrucao

/-- Source: Portaria 186/2023 [anexo] art. 32 c) (vigor 1900-01-01). Depreciation (milli-percent): 1,5 % per year
beyond 20, at most 15 %. -/
def depreciacao32 (idade : Nat) : Int :=
  if idade ≤ 20 then 0 else if 30 ≤ idade then 15000 else 1500 * ((idade : Int) - 20)

/-- Source: Portaria 186/2023 [anexo] art. 32 e) (vigor 1900-01-01). Base coefficient CB = 0,70 (thousandths). -/
def coeficienteBase : Int := 700

/-- Source: Portaria 186/2023 [anexo] art. 32 a) a f) (vigor 1900-01-01). Premium = C × VRA with C = CB + CR (CR in
thousandths, from the missing f) table) and VRA = reference value (missing b) table) minus the age depreciation.
Result in units of 10⁻⁸ cent. -/
def premio32 (valorReferencia : Cents) (cr : Int) (anoConstrucao anoCandidatura : Nat) : Int :=
  (coeficienteBase + cr) * scaled valorReferencia (100000 - depreciacao32 (idadeNavio anoConstrucao anoCandidatura))

/-- Source: Portaria 186/2023 [anexo] art. 32 f) (vigor 1900-01-01). RV = revenue / reference value, revenue being the
annual average of the vessel's sales over the last two calendar years; returned as RV × 1000 (floor). -/
def rv32 (vendasAno1 vendasAno2 valorReferencia : Cents) : Int :=
  ((vendasAno1 + vendasAno2) * 1000 / 2) / valorReferencia

theorem dep32_30anos : depreciacao32 30 = 15000 := by decide

theorem dep32_max (i : Nat) : depreciacao32 i ≤ 15000 ∧ 0 ≤ depreciacao32 i := by
  unfold depreciacao32; repeat' split
  all_goals omega

theorem dep32_mono (i j : Nat) (h : i ≤ j) : depreciacao32 i ≤ depreciacao32 j := by
  unfold depreciacao32; repeat' split
  all_goals omega

theorem dep32_ate20 (i : Nat) (h : i ≤ 20) : depreciacao32 i = 0 := by
  simp [depreciacao32, h]

/-- Older vessels never get a larger premium (non-negative C and reference value). -/
theorem premio32_monotono (vr : Int) (cr : Int) (c a a' : Nat) (hvr : 0 ≤ vr) (hc : 0 ≤ coeficienteBase + cr)
    (h : a ≤ a') : premio32 vr cr c a' ≤ premio32 vr cr c a := by
  unfold premio32 scaled
  have hd : depreciacao32 (idadeNavio c a) ≤ depreciacao32 (idadeNavio c a') := by
    exact dep32_mono _ _ (by unfold idadeNavio; omega)
  have : vr * (100000 - depreciacao32 (idadeNavio c a')) ≤ vr * (100000 - depreciacao32 (idadeNavio c a)) :=
    Int.mul_le_mul_of_nonneg_left (by omega) hvr
  exact Int.mul_le_mul_of_nonneg_left this hc

/-! ## Art. 34 — instruction of scrapping applications -/

/-- Source: Portaria 186/2023 [anexo] art. 34 n.º 2 (vigor 1900-01-01). The application file is complete with
documents a) to f), and g) (accountant's declaration) when there are sales outside the national auction halls. -/
def candidaturaInstruida34 (titulo arqueacao conformidade documentoPesca declaracaoPlano declaracaoVendas : Bool)
    (vendasForaLota declaracaoContabilista : Bool) : Bool :=
  titulo && arqueacao && conformidade && documentoPesca && declaracaoPlano && declaracaoVendas &&
    (!vendasForaLota || declaracaoContabilista)

/-! ## Art. 36 — scrapping obligations -/

/-- Source: Portaria 186/2023 [anexo] art. 36 a) (vigor 1900-01-01). Permanent immobilisation, and delivery of the
deregistration record, within 180 days of the start date in the approval decision. -/
def imobilizacaoCumprida (inicioPrevisto imobilizacao entregaAuto : Date) : Bool :=
  let limite := Date.addDays inicioPrevisto 180
  decide (imobilizacao.key ≤ limite.key) && decide (entregaAuto.key ≤ limite.key)

/-- Source: Portaria 186/2023 [anexo] art. 36 b) (vigor 1900-01-01). Registering a new fishing vessel within five
years of the payment breaches the obligation. -/
def violaNovoRegisto (pagamento registo : Date) : Bool :=
  decide (pagamento.key ≤ registo.key) && decide (registo.key < (addYears pagamento 5).key)

/-! ## Art. 40 — aquaculture operations -/

/-- Inputs of art. 40. -/
structure Operacao40 where
  coerentePlano : Bool
  analiseEstrategica : Bool
  limitesAviso : Option (Cents × Cents)   -- (minimum eligible, maximum total) set by the aviso
  investimentoElegivel : Cents
  investimentoTotal : Cents
  algarve : Bool
  planoEmpresarial : Bool
  estudoViabilidade : Bool
  capitaisProprios : Cents
  entidadePublicaArt41n2 : Bool
  orcamentoOuDeclaracao : Bool
  perspetivasComercializacao : Bool
  cumprimentoUEObrigatorio : Bool
  novasInstalacoes : Bool
  ogm : Bool

/-- Source: Portaria 186/2023 [anexo] art. 40 n.º 1 c) (vigor 1900-01-01). Supplementary investment limits: eligible
investment at least 10 000 €, total investment at most 20 M€ (4 M€ in NUTS II Algarve). -/
def limites40 (o : Operacao40) : Cents × Cents :=
  o.limitesAviso.getD (10000 * euro, if o.algarve then 4000000 * euro else 20000000 * euro)

/-- Source: Portaria 186/2023 [anexo] art. 40 n.º 1 d) (vigor 1900-01-01). Viability study required when the
investment exceeds 50 000 €. -/
def exigeEstudo40 (investimento : Cents) : Bool := decide (50000 * euro < investimento)

/-- Source: Portaria 186/2023 [anexo] art. 40 n.os 1, 3 e 4 (vigor 1900-01-01). Eligible aquaculture operation: a) to f)
(financing assured with at least 20 % equity, or for art. 41 n.º 2 entities by budget or declaration), and none of
the exclusions of n.º 4 (EU-compliance investment once mandatory, except new installations; GMOs). -/
def elegivel40 (o : Operacao40) : Bool :=
  let (mn, mx) := limites40 o
  o.coerentePlano && o.analiseEstrategica &&
    decide (mn ≤ o.investimentoElegivel) && decide (o.investimentoTotal ≤ mx) &&
    o.planoEmpresarial && (!exigeEstudo40 o.investimentoTotal || o.estudoViabilidade) &&
    (if o.entidadePublicaArt41n2 then o.orcamentoOuDeclaracao
     else decide (20 * o.investimentoTotal ≤ o.capitaisProprios * 100)) &&
    o.perspetivasComercializacao &&
    !(o.cumprimentoUEObrigatorio && !o.novasInstalacoes) && !o.ogm

theorem estudo40_degrau : exigeEstudo40 (50000 * euro) = false ∧ exigeEstudo40 (50000 * euro + 1) = true := by
  decide

/-- The Algarve ceiling is five times lower. -/
theorem algarve_teto (o : Operacao40) (h : o.limitesAviso = none) :
    (limites40 o).2 = if o.algarve then 4000000 * euro else 20000000 * euro := by
  simp [limites40, h]

/-! ## Art. 42 — aquaculture beneficiaries -/

/-- Source: Portaria 186/2023 [anexo] art. 42 n.os 2 e 3 (vigor 1900-01-01). Financial autonomy CP / AT × 100 at least
15 %, or 20 % for a non-PME. -/
def autonomia42 (pme : Bool) (capitaisProprios ativoTotal : Cents) : Bool :=
  decide (0 < ativoTotal) && decide ((if pme then 15 else 20) * ativoTotal ≤ capitaisProprios * 100)

/-- Source: Portaria 186/2023 [anexo] art. 42 n.os 1 e 4 (vigor 1900-01-01). Eligible beneficiary: aquaculture title
and veterinary control number when applicable, and a balanced situation (n.º 2, or for those without activity /
accounts yet due / sole traders without organised accounts, equity ≥ 20 % of the total investment). -/
def beneficiario42 (tituloENumeroVeterinario casoN4 pme : Bool) (cp at_ capitaisAfetos custoTotal : Cents) : Bool :=
  tituloENumeroVeterinario &&
    (if casoN4 then decide (20 * custoTotal ≤ capitaisAfetos * 100) else autonomia42 pme cp at_)

/-- A non-PME with 17 % autonomy passes the section I test (art. 19) but not the aquaculture one (art. 42). -/
theorem autonomia_19_vs_42 : autonomia19 17 100 = true ∧ autonomia42 false 17 100 = false := by decide

end Law.Acts.Portaria_186_2023.P019
