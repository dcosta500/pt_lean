import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 103-A/2023 (Regulamento Específico da Área Temática Inovação e Transição Digital), part 19

## Articles formalized
Anexo: 3 (definitions with a decidable test: new-CAE condition, Small Mid Cap, incentive effect, financial
conclusion date, start of works, TRL bands, qualified / highly qualified staff, medium renovation, large investment
project), 8-A (climate-target coefficients), 11 (beneficiary obligations: 90 working-day start deadline, encumbrance,
climate resilience), 14-A (penalty of 0,5 p.p. per p.p. of shortfall, capped at 5 p.p.; lump-sum total loss;
self-assessment), 19 (Inovação Produtiva: initial-investment types, same activity, single investment project, large
firms in Algarve / AML), 21 (specific eligibility: 25 % own financing, diversification, FTJ / STEP depreciation test,
timing of c)), 22 (beneficiaries, prior operations completed, relocation), 24 (financing rate of Investimento
Empresarial Produtivo and of training), 25 (eligible expenses), 26 and 36 (job maintenance), 34 (financing rate of
Qualificação e Internacionalização das PME).
Triaged: 15 and 39 (objectives and fund framing only).

## Modelling choices and readings
* Rates are milli-percent (`Rate`, 1 % = 1000; 1 p.p. = 1000). Money is cents.
* "até X p.p." is a ceiling: the chosen value is an input, clamped to `[0, X]`. `maxTaxa*` gives the highest rate the
  article allows. 24 n.º 2 (ESB ceiling under Reg. 651/2014 and the regional aid map) is a parameter `esbCap`;
  24 n.º 3 (rates of art. 28 for Algarve / AML outside the map) is not encoded: `taxaIEP` returns `none` there.
* 24 n.º 1 a) i) and ii) are both "acrescidos" to the base, so they stack when both apply (e.g. a STEP operation in
  Beiras e Serra da Estrela also in the NUTS II Centro). The NUTS membership of a sub-region is an input, not a fact
  stated here.
* 11 n.º 1 e): "dias úteis" are counted with an input calendar `isWorkingDay`; the reference date is the earlier of the
  planned start and the approval date. A start on or before the reference date is compliant.
* 14-A n.º 7: "por cada ponto percentual abaixo" read primarily as each *completed* p.p. (`reducaoPP`); the
  proportional reading is `reducaoPPProporcional`; `reducao_leituras_diferem` gives the case where they differ.
* 21 n.º 2: "exceder em, pelo menos, 200 % o valor contabilístico" has two readings: costs at least 3 × the book value
  (literal "exceed by 200 %", `diversificacaoOKLiteral`) or at least 2 × (200 % of it, `diversificacaoOK200`).
  `diversificacao_leituras_diferem`. The wording mirrors the EU regulation it cites, so this is a note, not a finding.
* 22 n.º 3 b): the commitment "não o fazer por um período de dois anos após a conclusão" read literally covers only the
  two years after conclusion, so a relocation between application and conclusion is caught by neither limb
  (`relocacao_intervalo_execucao`). Read as "from now until two years after conclusion" (`relocacaoOKAmpla`) the gap
  closes. Left as a reading note: the paragraph defers to n.º 16 of art. 14 of Reg. 651/2014, which is not in the DB.
* Year periods (19 n.º 4, 22 n.º 3 b), 26, 36) add years to the calendar year; the anniversary day is included.
* 8-A n.º 3 "pelo menos uma renovação de grau médio" read as primary-energy savings ≥ 30 % (deeper renovations count),
  although the definition in 3 cc) is the band 30 %–60 %.
* 3 r) and y): the TRL bands are stated "em regra", so they are typical bands, not eligibility conditions.
* Judgement calls ("devidamente fundamentado", "capacidade para o efeito", viability, alignment with tourism strategy)
  are `Bool` inputs.

## Findings
None.

## Left out
Purely descriptive definitions in art. 3 (b, e, g, j, n–p, s–x, z, dd–hh); the content of the avisos; the ESB map
values; the art. 28 frameworks; art. 35 costs referred to by 34 n.º 3; the obligations of art. 26 b) (environmental
best practices, which are qualitative).
-/

namespace Law.Acts.Portaria_103_A_2023.P019

open Law
open Law.Prazos (calendario dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b
/-- Later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a
/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }
/-- Same day and month, `k` years earlier. -/
def subYears (t : Date) (k : Nat) : Date := { t with y := t.y - k }
/-- Clamp `x` into `[0, cap]`. -/
def clampTo (cap x : Rate) : Rate := max 0 (min cap x)

/-- Company size class (Recomendação 2003/361/CE, as used by the Regulamento). -/
inductive Size where
  | micro | pequena | media | grande
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 3 k) (vigor 2025-12-05). PME = micro, small or medium. -/
def Size.isPME : Size → Bool
  | .grande => false
  | _ => true

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 103-A/2023 [anexo] art. 3 a) (vigor 2025-12-05). The operation's CAE is valid: main or secondary
CAE of the firm, or a new CAE provided turnover in it is shown at conclusion. -/
def caeOperacaoOK (isMainOrSecondary isNewCAE turnoverInNewCAEAtConclusion : Bool) : Bool :=
  isMainOrSecondary || (isNewCAE && turnoverInNewCAEAtConclusion)

/-- Source: Portaria 103-A/2023 [anexo] art. 3 f) (vigor 2025-12-05). Small Mid Cap: not a PME, at most 499 workers,
and turnover ≤ 100 M€ or balance sheet ≤ 86 M€. -/
def isSmallMidCap (isPME : Bool) (workers : Nat) (turnover balance : Cents) : Bool :=
  !isPME && workers ≤ 499 && (decide (turnover ≤ 10000000000) || decide (balance ≤ 8600000000))

/-- Source: Portaria 103-A/2023 [anexo] art. 3 i) (vigor 2025-12-05). Start of works: earliest of start of construction,
first firm order of equipment or other irreversible commitment; for acquisitions, the acquisition of the assets. Land
purchase and preparatory works (licences, feasibility studies) are not inputs, so they never count. -/
def inicioTrabalhos (isAcquisition : Bool) (acquisition : Option Date)
    (construction firstFirmOrder otherIrreversible : Option Date) : Option Date :=
  if isAcquisition then acquisition
  else
    [construction, firstFirmOrder, otherIrreversible].filterMap id |>.foldl
      (fun acc d => some (match acc with | none => d | some a => dmin a d)) none

/-- Source: Portaria 103-A/2023 [anexo] art. 3 d) (vigor 2025-12-05). Incentive effect: application filed before the
start of works, except operations of art. 44 n.º 1 g) ii) and iv) (input flag). -/
def efeitoIncentivo (exceptedArt44 : Bool) (application : Date) (startOfWorks : Option Date) : Bool :=
  exceptedArt44 || match startOfWorks with
    | none => true
    | some s => decide (application < s)

/-- An invoice: issue date and whether it is the accountant's / ROC's invoice for validating payment claims. -/
structure Fatura where
  date : Date
  isCCorROCValidation : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 3 c) (vigor 2025-12-05). Financial conclusion date: last invoice charged to
the operation, ignoring the CC / ROC validation invoices. -/
def dataConclusaoFinanceira (fs : List Fatura) : Option Date :=
  (fs.filter (fun f => !f.isCCorROCValidation)).foldl
    (fun acc f => some (match acc with | none => f.date | some a => dmax a f.date)) none

/-- Source: Portaria 103-A/2023 [anexo] art. 3 y) (vigor 2025-12-05). Industrial research corresponds as a rule to
TRL 2 to 4. -/
def trlInvestigacaoIndustrial (trl : Nat) : Bool := 2 ≤ trl && trl ≤ 4

/-- Source: Portaria 103-A/2023 [anexo] art. 3 r) (vigor 2025-12-05). Experimental development corresponds as a rule to
TRL 5 to 8. -/
def trlDesenvolvimentoExperimental (trl : Nat) : Bool := 5 ≤ trl && trl ≤ 8

/-- Source: Portaria 103-A/2023 [anexo] art. 3 aa) (vigor 2025-12-05). TRL scale: levels 1 to 9. -/
def trlValido (trl : Nat) : Bool := 1 ≤ trl && trl ≤ 9

/-- The two typical bands are disjoint, and TRL 1 and 9 fall in neither. -/
theorem trl_bandas_disjuntas :
    ∀ t, t < 20 → ¬ (trlInvestigacaoIndustrial t = true ∧ trlDesenvolvimentoExperimental t = true) := by decide

theorem trl_extremos_fora :
    trlInvestigacaoIndustrial 1 = false ∧ trlDesenvolvimentoExperimental 1 = false ∧
    trlInvestigacaoIndustrial 9 = false ∧ trlDesenvolvimentoExperimental 9 = false := by decide

/-- Source: Portaria 103-A/2023 [anexo] art. 3 l) (vigor 2025-12-05). Qualified human resources: qualification level
VI or higher (Portaria 782/2009 scale, as an input level). -/
def rhQualificado (nivel : Nat) : Bool := 6 ≤ nivel

/-- Source: Portaria 103-A/2023 [anexo] art. 3 bb) (vigor 2025-12-05). Highly qualified: university or polytechnic
degree and at least five years of professional experience in the field (doctoral training may be counted in the
input `yearsExperience`). -/
def rhAltamenteQualificado (hasDegree : Bool) (yearsExperience : Nat) : Bool := hasDegree && 5 ≤ yearsExperience

/-- Source: Portaria 103-A/2023 [anexo] art. 3 cc) (vigor 2025-12-05). Medium renovation: primary-energy savings between
30 % and 60 % versus ex ante. -/
def renovacaoGrauMedio (poupanca : Rate) : Bool := 30000 ≤ poupanca && poupanca ≤ 60000

/-- Source: Portaria 103-A/2023 [anexo] art. 3 ii) (vigor 2025-12-05). Large investment project: initial investment
with eligible costs above 50 M€. -/
def grandeProjeto (custoElegivel : Cents) : Bool := 5000000000 < custoElegivel

/-! ## Art. 8-A — climate coefficients -/

/-- Kinds of support given a coefficient by 8-A n.os 2 to 4. -/
inductive ApoioClima where
  | digitalizacaoPME | eficienciaEnergetica | economiaCircular
  deriving DecidableEq, Repr

/-- Facts that decide the 8-A coefficients. -/
structure FactosClima where
  dadosReduzemGEE : Bool          -- n.º 2, data processing enabling proven substantial GHG reductions
  exigeCodigoCentrosDados : Bool  -- n.º 2, measure requires the EU data-centre code of conduct
  poupancaEnergiaPrimaria : Rate  -- n.º 3, average primary-energy savings
  reducaoEmissoes : Rate          -- n.º 3, direct and indirect GHG reduction vs ex ante
  conversaoMateriasSecundarias : Rate -- n.º 4, share by weight of collected non-hazardous waste converted

/-- Source: Portaria 103-A/2023 [anexo] art. 8-A n.os 2 a 4 (vigor 2024-08-09). Climate coefficient: 40 % for SME
digitalisation, 100 % for energy efficiency, 100 % for circular economy, when the condition is met; otherwise `none`
(left by n.º 1 to the avisos and Reg. 2021/1060 annex I). -/
def coeficienteClima (k : ApoioClima) (f : FactosClima) : Option Rate :=
  match k with
  | .digitalizacaoPME =>
      if f.dadosReduzemGEE || f.exigeCodigoCentrosDados then some 40000 else none
  | .eficienciaEnergetica =>
      if 30000 ≤ f.poupancaEnergiaPrimaria || 30000 ≤ f.reducaoEmissoes then some 100000 else none
  | .economiaCircular =>
      if 50000 ≤ f.conversaoMateriasSecundarias then some 100000 else none

/-- Under the "pelo menos" reading, a deep renovation (70 % savings) counts at 100 % although it is not a
"renovação de grau médio" in the sense of 3 cc). -/
theorem renovacao_profunda_conta :
    renovacaoGrauMedio 70000 = false ∧
    coeficienteClima .eficienciaEnergetica ⟨false, false, 70000, 0, 0⟩ = some 100000 := by decide

/-! ## Art. 11 — beneficiary obligations -/

/-- Source: Portaria 103-A/2023 [anexo] art. 11 n.º 1 e) (vigor 2025-12-05). Execution must start within 90 working days
of the earlier of the planned start in the approval decision and the approval date, unless a justified reason is
accepted by the managing authority. -/
def inicioExecucaoOK (isWorkingDay : Date → Bool) (inicioPrevisto aprovacao inicioReal : Date)
    (motivoAceite : Bool) : Bool :=
  motivoAceite ||
    dentroDeDiasUteis (porData isWorkingDay) (dmin inicioPrevisto aprovacao) 90 inicioReal

/-- With the national holidays, the 90 working days from 7 January 2026 end on Friday, 15 May, and a
start on Saturday is late. -/
example : [15, 16].map (fun d => inicioExecucaoOK (fun t => calendario.biz t.toDays)
    ⟨2026, 1, 7⟩ ⟨2026, 1, 7⟩ ⟨2026, 5, d⟩ false) = [true, false] := by decide +kernel

/-- Source: Portaria 103-A/2023 [anexo] art. 11 n.º 1 c) e n.º 2 (vigor 2025-12-05). Encumbering, leasing, selling or
diverting supported assets during the period set at contracting needs prior authorisation; an encumbrance to secure
bank financing is only authorised when shared with the public funders. -/
def oneracaoPermitida (dentroDoPeriodo autorizada garantiaBancaria partilhadaComFinanciadores : Bool) : Bool :=
  !dentroDoPeriodo || (autorizada && (!garantiaBancaria || partilhadaComFinanciadores))

/-- Source: Portaria 103-A/2023 [anexo] art. 11 n.º 1 g) (vigor 2025-12-05). Climate resilience must be shown for
infrastructure with expected useful life of at least five years. -/
def exigeResistenciaClimatica (isInfraestrutura : Bool) (vidaUtilAnos : Nat) : Bool :=
  isInfraestrutura && 5 ≤ vidaUtilAnos

/-- Authorisation does not cure a bank encumbrance not shared with the public funders. -/
theorem oneracao_bancaria_nao_partilhada :
    oneracaoPermitida true true true false = false := by decide

/-! ## Art. 14-A — bonus / penalty mechanism -/

/-- Shortfall below the tolerance threshold, in milli-p.p. -/
def defice (limiar realizado : Rate) : Rate := max 0 (limiar - realizado)

/-- Source: Portaria 103-A/2023 [anexo] art. 14-A n.º 7 (vigor 2024-08-09). Reduction of the co-financing rate:
0,5 p.p. per (completed) p.p. below the threshold, at most 5 p.p. -/
def reducaoPP (deficeMilli : Int) : Int := min 5000 ((deficeMilli / 1000) * 500)

/-- Source: Portaria 103-A/2023 [anexo] art. 14-A n.º 7 (vigor 2024-08-09). Alternative proportional reading. -/
def reducaoPPProporcional (deficeMilli : Rate) : Rate := min 5000 (deficeMilli / 2)

/-- Source: Portaria 103-A/2023 [anexo] art. 14-A n.os 3 a 5 e 7 (vigor 2024-08-09). Corrected co-financing rate,
unless the aviso excludes penalties in an exceptional case approved beforehand by the CIC Portugal 2030. -/
def taxaCorrigida (taxa limiar realizado : Rate) (exclusaoAviso aprovadaCIC : Bool) : Rate :=
  if exclusaoAviso && aprovadaCIC then taxa else taxa - reducaoPP (defice limiar realizado)

/-- Source: Portaria 103-A/2023 [anexo] art. 14-A n.º 8 (vigor 2024-08-09). Lump-sum modality: missing the indicator that
determines the eligible cost loses the whole grant. -/
def subvencaoMontanteFixo (indicadorCumprido : Bool) (subvencao : Cents) : Cents :=
  if indicadorCumprido then subvencao else 0

/-- Source: Portaria 103-A/2023 [anexo] art. 14-A n.º 10 (vigor 2024-08-09). A qualitative self-assessment in the final
payment claim is required when neither bonus nor penalty mechanisms are set. -/
def exigeAutoavaliacao (temBonificacao temPenalizacao : Bool) : Bool := !temBonificacao && !temPenalizacao

theorem reducao_max_5pp : ∀ d : Int, reducaoPP d ≤ 5000 := by
  intro d; simp only [reducaoPP]; omega

/-- The cap is reached at 10 p.p. of shortfall, not before. -/
theorem reducao_teto_em_10pp :
    (∀ d : Int, 10000 ≤ d → reducaoPP d = 5000) ∧ reducaoPP 9999 = 4500 := by
  refine ⟨?_, by decide⟩
  intro d h; simp only [reducaoPP]; omega

theorem reducao_monotona : ∀ a b : Int, a ≤ b → reducaoPP a ≤ reducaoPP b := by
  intro a b h; simp only [reducaoPP]; omega

/-- The completed-p.p. and proportional readings differ, e.g. at 1,5 p.p. shortfall (0,5 vs 0,75 p.p.). -/
theorem reducao_leituras_diferem : reducaoPP 1500 = 500 ∧ reducaoPPProporcional 1500 = 750 := by decide

/-! ## Art. 19 — Investimento Empresarial Produtivo -/

/-- Initial-investment elements of 19 n.º 2. -/
inductive TipoInvestimento where
  | a_novoEstabelecimento | a_aumentoCapacidade | a_diversificacaoProducao | a_alteracaoFundamental
  | b_novoEstabelecimento | b_diversificacaoAtividade
  deriving DecidableEq, Repr

/-- Whether the element is under alínea a) (initial investment) rather than b) (new economic activity). -/
def TipoInvestimento.isAlineaA : TipoInvestimento → Bool
  | .a_novoEstabelecimento | .a_aumentoCapacidade | .a_diversificacaoProducao | .a_alteracaoFundamental => true
  | _ => false

/-- Source: Portaria 103-A/2023 [anexo] art. 19 n.º 3 (vigor 2025-12-05). Same or similar activity: same four-digit
NACE Rev. 2 class. -/
def mesmaAtividade (classeA classeB : Nat) : Bool := classeA == classeB

/-- Source: Portaria 103-A/2023 [anexo] art. 19 n.º 2 b) ii) (vigor 2025-12-05). Diversification into a new activity
qualifies only if it is not the same or a similar activity as any activity previously carried out there. -/
def diversificacaoAtividadeOK (nova : Nat) (anteriores : List Nat) : Bool :=
  anteriores.all (fun c => !mesmaAtividade nova c)

/-- Source: Portaria 103-A/2023 [anexo] art. 19 n.º 4 (vigor 2025-12-05). Single investment project: same or similar
activity started by the same beneficiary (group level) in the same NUTS III within three years of the start of works
of another aided investment. -/
def projetoInvestimentoUnico (mesmoGrupo mesmaNUTS3 : Bool) (classeOutro classeEste : Nat)
    (inicioOutro inicioEste : Date) : Bool :=
  mesmoGrupo && mesmaNUTS3 && mesmaAtividade classeOutro classeEste &&
    decide (inicioOutro ≤ inicioEste) && decide (inicioEste ≤ addYears inicioOutro 3)

/-- Source: Portaria 103-A/2023 [anexo] art. 19 n.º 5 (vigor 2025-12-05). Large firms with an alínea a) investment in
the Algarve / AML regional-map territories can only be supported under Reg. (UE) 2023/2831. -/
def apenasReg2023_2831 (size : Size) (t : TipoInvestimento) (algarveAMLNoMapa : Bool) : Bool :=
  size == .grande && t.isAlineaA && algarveAMLNoMapa

/-! ## Art. 21 — specific eligibility of operations -/

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 1 b) (vigor 2025-12-05). At least 25 % of eligible costs financed
by own or borrowed resources free of any State funding. -/
def financiamentoProprioOK (custoElegivel financiamentoSemEstado : Cents) : Bool :=
  decide (custoElegivel * 25 ≤ financiamentoSemEstado * 100)

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 2 (vigor 2025-12-05). Diversification of an existing establishment,
literal reading: eligible costs exceed the book value of reused assets by at least 200 % (≥ 3 ×). -/
def diversificacaoOKLiteral (custoElegivel valorContabilistico : Cents) : Bool :=
  decide (3 * valorContabilistico ≤ custoElegivel)

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 2 (vigor 2025-12-05). Alternative reading: eligible costs at least
200 % of the book value (≥ 2 ×). -/
def diversificacaoOK200 (custoElegivel valorContabilistico : Cents) : Bool :=
  decide (2 * valorContabilistico ≤ custoElegivel)

theorem diversificacao_leituras_diferem :
    diversificacaoOK200 250 100 = true ∧ diversificacaoOKLiteral 250 100 = false := by decide

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 4 a) e n.º 5 (vigor 2025-12-05). FTJ or STEP operations of large
firms for a fundamental change of the production process: eligible costs must exceed the depreciation and amortisation
of the assets of the activity over the three preceding fiscal years. -/
def alteracaoFundamentalOK (ftjOuStep : Bool) (size : Size) (alteracaoFundamental : Bool)
    (custoElegivel : Cents) (amortizacoes3Anos : List Cents) : Bool :=
  if ftjOuStep && size == .grande && alteracaoFundamental then
    decide ((amortizacoes3Anos.take 3).foldl (· + ·) 0 < custoElegivel)
  else true

/-- Facts for the eligibility test of 21 n.º 1. -/
structure OperacaoIP where
  viavelEFontesAsseguradas : Bool          -- a)
  custoElegivel : Cents
  financiamentoSemEstado : Cents           -- b)
  temDespesasConstrucaoComControloPrevio : Bool -- c) trigger
  projetoAprovadoOuPIPDeferido : Bool      -- c)
  turismo : Bool
  alinhadaEstrategiaTurismo : Bool         -- d)

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 1 a) b) d) (vigor 2025-12-05). Requirements checked at the
application date. -/
def requisitosCandidatura (o : OperacaoIP) : Bool :=
  o.viavelEFontesAsseguradas && financiamentoProprioOK o.custoElegivel o.financiamentoSemEstado &&
    (!o.turismo || o.alinhadaEstrategiaTurismo)

/-- Source: Portaria 103-A/2023 [anexo] art. 21 n.º 1 c) e n.º 6 (vigor 2025-12-05). Requirement c) (approved
architecture project or favourable PIP when there are construction expenses under prior control); it may be proved up
to the signature of the acceptance / investment contract, or the first payment claim in the contractual regime with
other funding, approval being conditional on it. -/
def requisitoCComprovado (o : OperacaoIP) (comprovadoAteAoPrazo : Bool) : Bool :=
  !o.temDespesasConstrucaoComControloPrevio || (o.projetoAprovadoOuPIPDeferido && comprovadoAteAoPrazo)

/-- The 25 % threshold is inclusive and exact. -/
theorem financiamento_25_limite :
    financiamentoProprioOK 10000 2500 = true ∧ financiamentoProprioOK 10000 2499 = false := by decide

/-! ## Art. 22 — beneficiaries -/

/-- Source: Portaria 103-A/2023 [anexo] art. 22 n.os 1 e 2 (vigor 2025-12-05). Beneficiaries: PME; large firms only in
STEP operations, or in FTJ operations under the approved territorial just transition plans. -/
def beneficiarioElegivel (size : Size) (step ftj previstoNoPTTJ : Bool) : Bool :=
  size.isPME || step || (ftj && previstoNoPTTJ)

/-- Source: Portaria 103-A/2023 [anexo] art. 22 n.º 3 a) (vigor 2025-12-05). Earlier operations under this subsection for
the same establishment must be concluded, unless excepted by the aviso. -/
def operacoesAnterioresOK (todasConcluidas excecaoAviso : Bool) : Bool := todasConcluidas || excecaoAviso

/-- Source: Portaria 103-A/2023 [anexo] art. 22 n.º 3 b) (vigor 2025-12-05). Literal reading: no relocation in the two
years before the application, and none in the two years after conclusion. -/
def relocacaoOKLiteral (relocacoes : List Date) (candidatura conclusao : Date) : Bool :=
  relocacoes.all fun r =>
    !(decide (subYears candidatura 2 < r) && decide (r ≤ candidatura)) &&
    !(decide (conclusao < r) && decide (r ≤ addYears conclusao 2))

/-- Source: Portaria 103-A/2023 [anexo] art. 22 n.º 3 b) (vigor 2025-12-05). Wide reading: no relocation from two years
before the application until two years after conclusion. -/
def relocacaoOKAmpla (relocacoes : List Date) (candidatura conclusao : Date) : Bool :=
  relocacoes.all fun r => !(decide (subYears candidatura 2 < r) && decide (r ≤ addYears conclusao 2))

/-- Under the literal reading a relocation during execution (between application and conclusion) is not caught. -/
theorem relocacao_intervalo_execucao :
    relocacaoOKLiteral [⟨2025, 1, 1⟩] ⟨2024, 6, 1⟩ ⟨2026, 6, 1⟩ = true ∧
    relocacaoOKAmpla [⟨2025, 1, 1⟩] ⟨2024, 6, 1⟩ ⟨2026, 6, 1⟩ = false := by decide

/-! ## Art. 24 — financing rate, Inovação Produtiva -/

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.º 1 a) (vigor 2025-12-05). Base-rate ceiling: 30 p.p. large, 40 p.p.
medium, 50 p.p. micro and small. -/
def taxaBaseMax : Size → Rate
  | .grande => 30000
  | .media => 40000
  | _ => 50000

/-- Location facts for 24 n.º 1 a). -/
structure Localizacao where
  altoAlentejoOuBSE : Bool     -- sub-regions Alto Alentejo, Beiras e Serra da Estrela
  territorioFTJ : Bool
  nuts2NorteCentroAlentejo : Bool
  algarveAMLNoMapa : Bool      -- Algarve / AML territories in the 2022-2027 regional aid map

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.º 1 a) i) e ii) (vigor 2025-12-05). Regional increase of the base
ceiling: +10 p.p. Alto Alentejo / BSE / FTJ; for STEP operations +10 p.p. in Norte, Centro, Alentejo or +5 p.p. in the
Algarve / AML map territories. -/
def acrescimoRegional (l : Localizacao) (step : Bool) : Rate :=
  (if l.altoAlentejoOuBSE || l.territorioFTJ then 10000 else 0) +
  (if step then (if l.nuts2NorteCentroAlentejo then 10000 else if l.algarveAMLNoMapa then 5000 else 0) else 0)

/-- Chosen majorations (p.p. in milli-percent), each clamped to its ceiling. -/
structure Majoracoes where
  prioridades : Rate
  emprego : Rate
  capitalizacao : Rate
  gestao : Rate

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.º 1 b) (vigor 2025-12-05). Majorations: up to 20 p.p. sectoral /
territorial priorities, 5 p.p. qualified jobs, 5 p.p. SME capitalisation, 5 p.p. management qualification. -/
def totalMajoracoes (m : Majoracoes) : Rate :=
  clampTo 20000 m.prioridades + clampTo 5000 m.emprego + clampTo 5000 m.capitalizacao + clampTo 5000 m.gestao

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.os 1 a 3 (vigor 2025-12-05). Rate of the eligible expenses (other than
training): base (clamped to the raised ceiling) + majorations, at most 75 % and at most the ESB ceiling; `none` for
Algarve / AML territories outside the map (rates of art. 28). -/
def taxaIEP (size : Size) (l : Localizacao) (step foraDoMapaAlgarveAML : Bool)
    (base : Rate) (m : Majoracoes) (esbCap : Rate) : Option Rate :=
  if foraDoMapaAlgarveAML then none
  else some (min esbCap (min 75000 (clampTo (taxaBaseMax size + acrescimoRegional l step) base + totalMajoracoes m)))

/-- Highest rate allowed by 24 n.º 1 before the ESB ceiling. -/
def maxTaxaIEP (size : Size) (l : Localizacao) (step : Bool) : Rate :=
  min 75000 (taxaBaseMax size + acrescimoRegional l step + 35000)

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.º 5 (vigor 2025-12-05). For a large or single investment project with
eligible cost above 50 M€, SMEs get the large-firm maximum intensities. -/
def sizeParaIntensidade (size : Size) (custoElegivel : Cents) : Size :=
  if grandeProjeto custoElegivel then .grande else size

/-- Source: Portaria 103-A/2023 [anexo] art. 24 n.º 4 (vigor 2025-12-05). Training costs: base up to 50 %, +10 p.p.
disabled or disadvantaged workers, +10 p.p. medium, +20 p.p. micro / small, at most 70 %. -/
def maxTaxaFormacaoIEP (size : Size) (desfavorecidos : Bool) : Rate :=
  min 70000 (50000 + (if desfavorecidos then 10000 else 0) +
    (match size with | .media => 10000 | .micro | .pequena => 20000 | .grande => 0))

/-- For micro and small firms the 75 % ceiling always binds: 50 + 35 p.p. already exceeds it. -/
theorem teto75_vincula_micro_pequenas :
    ∀ (s : Size) (l : Localizacao) (step : Bool), (s = .micro ∨ s = .pequena) →
      maxTaxaIEP s l step = 75000 ∧ 75000 < taxaBaseMax s + acrescimoRegional l step + 35000 := by
  intro s l step hs
  rcases l with ⟨a, b, c, d⟩
  rcases hs with rfl | rfl <;> cases a <;> cases b <;> cases c <;> cases d <;> cases step <;> decide

/-- For a large firm with no regional increase the 75 % ceiling is never reached (at most 65 %). -/
theorem grande_sem_acrescimo_max65 :
    maxTaxaIEP .grande ⟨false, false, false, false⟩ false = 65000 := by decide

/-- The training ceiling of 70 % binds only for micro and small firms training disadvantaged workers (80 → 70). -/
theorem formacao_teto_so_micro_pequenas_desfavorecidos :
    ∀ (s : Size) (d : Bool),
      (50000 + (if d then 10000 else 0) +
        (match s with | .media => 10000 | .micro | .pequena => 20000 | .grande => 0) > 70000) ↔
      ((s = .micro ∨ s = .pequena) ∧ d = true) := by
  intro s d; cases s <;> cases d <;> decide

/-- Above 50 M€ an SME is held to the large-firm base ceiling (30 p.p.). -/
theorem grande_projeto_pme_como_grande :
    taxaBaseMax (sizeParaIntensidade .micro 5000000001) = 30000 ∧
    taxaBaseMax (sizeParaIntensidade .micro 5000000000) = 50000 := by decide

/-! ## Art. 25 — eligible expenses -/

/-- Expense categories of art. 25. -/
inductive Despesa where
  | corporeo | incorporeo | outrasInvestimento | formacao
  | construcao | materialCirculanteTurismo | custosSalariaisEmprego
  deriving DecidableEq, Repr

/-- Facts deciding the eligibility of an expense. -/
structure FactosDespesa where
  diretamenteRelacionada : Bool
  usoExclusivoEstabelecimento : Bool      -- n.º 2 a)
  fornecedorComCapacidade : Bool          -- n.º 2 b)
  fornecedorRegimePrivilegiado : Bool     -- n.º 2 c)
  amortizavelNoAtivo : Bool               -- n.º 2 d)
  avisoPreve : Bool                       -- n.º 1 d), n.º 4, n.º 5
  casoJustificado : Bool                  -- n.os 3 e 4
  sujeitaComunicacaoPrevia : Bool         -- n.º 3
  comunicacaoApresentadaNaoRejeitada : Bool -- n.º 3
  operacaoTurismo : Bool                  -- n.º 4
  combustivelFossil : Bool                -- n.º 4
  territorioNoMapa : Bool                 -- n.º 5
  habitacaoPeriodica : Bool               -- n.º 7

/-- Source: Portaria 103-A/2023 [anexo] art. 25 n.os 1 a 5 e 7 (vigor 2025-12-05). Whether an expense is eligible:
n.º 1 categories with the cumulative conditions of n.º 2 (c) "outras despesas" only for PME, d) training only if the
aviso provides), construction when justified and, if under prior communication, not rejected; tourism rolling stock if
the aviso provides and not fossil-fuelled; salary costs of net job creation in map territories if the aviso provides;
never timeshare tourism. -/
def despesaElegivel (size : Size) (k : Despesa) (f : FactosDespesa) : Bool :=
  let n2 := f.fornecedorComCapacidade && !f.fornecedorRegimePrivilegiado
  let base := f.diretamenteRelacionada && !f.habitacaoPeriodica
  base && match k with
    | .corporeo => n2 && f.amortizavelNoAtivo
    | .incorporeo => n2 && f.usoExclusivoEstabelecimento && f.amortizavelNoAtivo
    | .outrasInvestimento => n2 && size.isPME
    | .formacao => n2 && f.avisoPreve
    | .construcao => f.casoJustificado && (!f.sujeitaComunicacaoPrevia || f.comunicacaoApresentadaNaoRejeitada)
    | .materialCirculanteTurismo => f.avisoPreve && f.operacaoTurismo && f.casoJustificado && !f.combustivelFossil
    | .custosSalariaisEmprego => f.avisoPreve && f.territorioNoMapa

/-- Source: Portaria 103-A/2023 [anexo] art. 25 n.º 2 e) (vigor 2025-12-05). For large firms intangible assets are
limited to 50 % of total eligible costs. -/
def incorporeosDentroLimite (size : Size) (incorporeos total : Cents) : Bool :=
  size != .grande || decide (incorporeos * 2 ≤ total)

/-- Source: Portaria 103-A/2023 [anexo] art. 25 n.º 5 (vigor 2025-12-05). Salary costs of net job creation are an
alternative to alíneas a) and b) of n.º 1 (not cumulative) and are computed over two years. -/
def custosSalariaisAlternativaOK (usaCustosSalariais temCorporeosOuIncorporeos : Bool) : Bool :=
  !(usaCustosSalariais && temCorporeosOuIncorporeos)

/-- Source: Portaria 103-A/2023 [anexo] art. 25 n.º 5 (vigor 2025-12-05). Period over which the salary costs are
estimated, in years. -/
def anosCustosSalariais : Nat := 2

/-! ## Art. 26 and 36 — job maintenance -/

/-- Source: Portaria 103-A/2023 [anexo] art. 26 a) (vigor 2023-10-31). Jobs created under 25 n.º 5 are kept at the
operation's location for three years (five for large firms) from hiring. -/
def fimManutencaoIP (size : Size) (contratacao : Date) : Date :=
  addYears contratacao (if size == .grande then 5 else 3)

/-- Source: Portaria 103-A/2023 [anexo] art. 26 a) (vigor 2023-10-31). Compliance: each created job kept until its end
date, and total headcount never reduced during execution. -/
def manutencaoIPOK (size : Size) (postos : List (Date × Option Date)) (inicial : Nat)
    (efetivosDuranteExecucao : List Nat) : Bool :=
  postos.all (fun (c, saida) => match saida with
      | none => true
      | some s => decide (fimManutencaoIP size c ≤ s)) &&
    efetivosDuranteExecucao.all (fun n => inicial ≤ n)

/-- Source: Portaria 103-A/2023 [anexo] art. 36 (vigor 1900-01-01). Qualificação e Internacionalização: supported jobs kept
for three years from conclusion of the operation; a technician may be replaced by one of at least equivalent
qualification. -/
def manutencaoQIOK (conclusao : Date) (saida : Option Date) (substitutoNivel nivelOriginal : Option Nat) : Bool :=
  match saida with
  | none => true
  | some s =>
      decide (addYears conclusao 3 ≤ s) ||
      (match substitutoNivel, nivelOriginal with
        | some n, some o => decide (o ≤ n)
        | _, _ => false)

/-! ## Art. 34 — financing rate, Qualificação e Internacionalização das PME -/

/-- Source: Portaria 103-A/2023 [anexo] art. 34 n.º 1 (vigor 2025-12-05). General rate ceiling: 50 %. -/
def taxaMaxQI : Rate := 50000

/-- Source: Portaria 103-A/2023 [anexo] art. 34 n.º 2 (vigor 2025-12-05). Training costs: base up to 50 %, +10 p.p.
disabled or disadvantaged workers, +10 p.p. medium, +20 p.p. micro / small, at most 70 %. -/
def maxTaxaFormacaoQI (size : Size) (desfavorecidos : Bool) : Rate :=
  min 70000 (50000 + (if desfavorecidos then 10000 else 0) +
    (match size with | .media => 10000 | .micro | .pequena => 20000 | .grande => 0))

/-- Source: Portaria 103-A/2023 [anexo] art. 34 n.º 3 (vigor 2025-12-05). Joint or partnership applications under the
de minimis aid of art. 38: the costs of art. 35 n.º 1 h) may be financed up to 85 %. -/
def taxaMaxQIConjunta (conjuntaDeMinimis custosAlineaH : Bool) : Rate :=
  if conjuntaDeMinimis && custosAlineaH then 85000 else taxaMaxQI

/-- The training-rate rules of 24 n.º 4 and 34 n.º 2 coincide for every size. -/
theorem formacao_igual_24_34 : ∀ s d, maxTaxaFormacaoIEP s d = maxTaxaFormacaoQI s d := by
  intro s d; rfl

/-- The QI general ceiling (50 %) is below the lowest IEP non-training maximum (65 %, large firm, no bonus). -/
theorem qi_abaixo_iep : taxaMaxQI < maxTaxaIEP .grande ⟨false, false, false, false⟩ false := by decide

end Law.Acts.Portaria_103_A_2023.P019
