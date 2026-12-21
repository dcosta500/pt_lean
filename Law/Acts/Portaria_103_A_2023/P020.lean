import Law.Common

/-!
# Portaria 103-A/2023 (Regulamento Específico da Área Temática Inovação e Transição Digital), part 20

## Articles formalized (all in the [anexo])
* I&D (Subsecção I-II): 43 (beneficiaries' obligations), 49 (funding rates).
* Innovative start-ups / investment (Subsecções III-IV): 58 (eligible expenses), 62 (start-up beneficiaries),
  65 (75 % rate and incentive ceilings).
* Small investment (Secção III): 75 (rates), 76 (eligible expenses), 77 (obligations).
* Decarbonisation and circular economy (Secção IV): 84 (beneficiaries), 85 (operation eligibility), 87 (rates),
  88 (eligible costs), 96 (rate), 97 (eligible costs), 98-D (beneficiaries), 98-G (rates).
* Qualification (Secção V): 103 (training operations), 106 (training rates), 111 (highly qualified hires),
  114 (rates), 116 (job maintenance).
Triaged: 69 and 79 (statements of aims).

## Modelling choices and readings
* Rates are `Rate` in milli-percent (`pct 50 = 50000`); p.p. are in the same unit. Every "até X %" is a ceiling: the
  functions `max*` return the highest rate the article allows and `admissible*` says whether a granted rate respects it.
  The aviso may set lower rates; we do not model that discretion.
* Time is counted in whole months on an absolute month index (`Month := Int`); "5 anos" = 60 months, "dois anos" = 24,
  "três anos" = 36, "18 meses" = 18. Working days (art. 43 n.º 1 d)) are an input: holidays are not modelled.
* Company size: `Size.micro | pequena | media | grande`. Where the text says "micro e pequenas" both get the small-firm
  bonus. Art. 98-G n.º 1 c) ii) 1) names only "pequenas" and "médias": we read "pequenas" as including micro firms
  (in the EU SME definition a micro firm also meets the small-firm thresholds); the flag `microAsSmall` shows the other
  reading (`maj98G_micro_reading`), under which a micro firm would get less than a medium one. Not reported as a
  finding because the EU reading is natural.
* 49 n.º 3 ("não são de aplicação cumulativa"): only the larger of the b) and c) bonuses counts.
* 49 n.º 2 c), 87 a)/b) location bonuses: a location flagged both "Norte/Centro/Alentejo" and "zona c)" gets the larger.
* 75 n.º 1: the three territory classes are taken in the order of the text (PTTJ first) when they overlap.
* 87 n.º 1 c)-e): d) and e) are more specific than c) and prevail; c)-e) only concern buildings (alínea b)).
* 88 n.º 1 b) i): "taxas base ... e as majorações ... reduzidas em 50 %" halves the whole a)-rate (exact, all values even).
* Facts that the text leaves to judgment or to the aviso (e.g. "devidamente fundamentadas", the age limit of the aviso,
  salary ceilings, rates of arts. 24, 34, 98-J, the rate of external European programmes in 49 n.º 9) are inputs.
* Obligations (43, 77, 116) become `cumpre*` predicates over what the beneficiary did.

## Findings
* `rate87_standards_branch_needs_completion_before_grant`: depends on the reading. 85 n.º 1 a) iii)
  makes an «Eficiência Energética e Descarbonização» operation that serves to meet adopted EU norms
  ineligible unless the investment is «realizado e concluído pelo menos 18 meses antes da data de
  entrada em vigor das referidas normas»; 87 n.º 1 d) and e) give reduced rates to building
  investments meeting «normas mínimas de desempenho energético da União» when the aid is granted
  «menos de 18 meses antes da entrada em vigor das referidas normas».
  - If both conditions apply together to the same norms, they hold only when the investment is
    completed before the aid is granted, so in the ordinary case (completion after the grant) the
    87 d)/e) rates are unreachable.
  - If the two articles deal with different situations (85 with the completion of the investment, 87
    with the grant of the aid, as a special rule for buildings or for other norms), the rates of 87
    keep their scope. No defect. No theorem encodes this reading.
* 49 n.ºs 5-7 (`enesii49_gap`): depends on the reading. The 85 % ENESII rate needs one of the
  conditions of n.º 5 *and* the demonstration of n.º 6; the weighted average of n.º 7 applies
  «Quando não for preenchida nenhuma das condições enunciadas nos números 5 e 6».
  - If «nenhuma» requires that not a single one of those conditions is met (`rate49ENESII`), an
    ENESII that meets a condition of n.º 5 but not n.º 6 falls in neither rule, and the text gives
    no rate.
  - If n.º 7 is the rule for whoever does not gather what gives the 85 % (`rate49ENESII'`), that
    ENESII gets the weighted average. No defect.

## Notes (not findings)
* 49: the 80 % cap never binds for experimental development (`rate49_de_cap_never_binds`) and always binds for the full
  bonus stack on industrial research (`rate49_ii_cap_binds`).
* 75 has no overall cap: the bonuses can take the rate to 85 % (`max75_bound`), above the 80 % of 49 and 87 b).
* 106: for micro and small firms at the full base rate the disadvantaged-workers bonus adds nothing
  (`rate106_disadvantaged_bonus_absorbed`).
* 114: no rate is given for an ENESII that cannot make the n.º 2 demonstration (modelled as `none`); unlike 49 n.º 7
  there is no fallback. Left as a note: the aviso or general rules may fill it.
* The DNSH lists of 43 n.º 2 and 77 n.º 3 differ: neither implies the other (`dnsh43_77_incomparable`).

## Left out
Arts. 87 n.ºs 2-3 and 88 n.º 2 (rates and expenses delegated to arts. 24, 34 and 25, outside this batch, kept as
inputs); the content of the norms cited (EN 16516, ISO 16000-3, DL 102-D/2020, DL 151-B/2013) beyond a compliance flag.
-/

namespace Law.Acts.Portaria_103_A_2023.P020
open Law

/-- `n` per cent as a `Rate` in milli-percent. -/
abbrev pct (n : Int) : Rate := n * 1000

/-- Absolute month index (whole months). -/
abbrev Month := Int

/-- Company size class. -/
inductive Size where
  | micro | pequena | media | grande
  deriving DecidableEq, Repr

namespace Size
/-- PME (micro, small or medium). -/
def isPME : Size → Bool
  | grande => false
  | _ => true
/-- The usual size bonus "até 10 p.p. médias, 20 p.p. micro e pequenas". -/
def bonus : Size → Rate
  | micro | pequena => pct 20
  | media => pct 10
  | grande => 0
end Size

/-! ## Art. 43 — obligations in I&D operations -/

/-- DNSH ("Não Prejudicar Significativamente") behaviours, shared by arts. 43 n.º 2 and 77 n.º 3. -/
structure Dnsh where
  melhoresTecnologias : Bool
  residuos102D2020 : Bool
  en16516iso16000 : Bool
  ruidoPoeiras : Bool
  eficienciaEnergetica : Bool
  materiaisReciclados : Bool
  aia151B2013 : Bool      -- complied with, or not applicable
  riscosClimaticos : Bool
  eficienciaAgua : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 43 n.º 2 (vigor 2023-10-31). DNSH duties of I&D beneficiaries with works or equipment (a) and b) i)-v)). -/
def dnsh43 (d : Dnsh) : Bool :=
  d.melhoresTecnologias && d.residuos102D2020 && d.en16516iso16000 && d.ruidoPoeiras &&
  d.eficienciaEnergetica && d.materiaisReciclados

/-- What an I&D beneficiary did, for art. 43. -/
structure Conduta43 where
  registoAuditavelPessoal : Bool
  pessoalTecnicoAplicavel : Bool
  pessoalTecnicoAfeto : Bool
  prevAmplaDivulgacao : Bool
  permiteDivulgacaoPlataforma : Bool
  /-- One entry per public dissemination action: working days of advance notice to the AG, `none` if not notified. -/
  disseminacoes : List (Option Nat)
  acessoLivrePublicacoes : Bool
  obrasOuEquipamentos : Bool
  dnshAplicavel : Bool
  dnsh : Dnsh

/-- Source: Portaria 103-A/2023 [anexo] art. 43 n.º 1 d) (vigor 2023-10-31). A dissemination action is notified at least 10 working days ahead. -/
def comunicacaoAtempada : Option Nat → Bool
  | some d => 10 ≤ d
  | none => false

/-- Source: Portaria 103-A/2023 [anexo] art. 43 (vigor 2023-10-31). Compliance with the additional obligations of n.º 1 a)-e) and, for works/equipment, n.º 2. -/
def cumpre43 (c : Conduta43) : Bool :=
  c.registoAuditavelPessoal &&
  (!c.pessoalTecnicoAplicavel || c.pessoalTecnicoAfeto) &&
  (!c.prevAmplaDivulgacao || c.permiteDivulgacaoPlataforma) &&
  c.disseminacoes.all comunicacaoAtempada &&
  c.acessoLivrePublicacoes &&
  (!(c.obrasOuEquipamentos && c.dnshAplicavel) || dnsh43 c.dnsh)

/-! ## Art. 49 — I&D funding rates -/

inductive Atividade49 where
  | investigacaoIndustrial | desenvolvimentoExperimental
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 1 (vigor 2025-12-05). Base rate ceiling: 50 % industrial research, 25 % experimental development. -/
def base49 : Atividade49 → Rate
  | .investigacaoIndustrial => pct 50
  | .desenvolvimentoExperimental => pct 25

/-- Facts for the "Colaboração Efetiva e/ou Divulgação Ampla" bonus. Shares in milli-percent of eligible costs. -/
structure Colab49 where
  nEmpresas : Nat
  nPME : Nat
  nEstadosMembros : Nat
  maiorQuotaEmpresa : Rate
  comENESII : Bool
  quotaENESII : Rate
  enesiiPodePublicar : Bool
  amplaDivulgacao : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 2 b) (vigor 2025-12-05). At least one of i) firms incl. a PME or ≥ 2 Member States with no firm above 70 %, ii) ENESII bearing ≥ 10 % with right to publish, iii) wide dissemination. -/
def colaboracao49 (c : Colab49) : Bool :=
  (((2 ≤ c.nEmpresas && 1 ≤ c.nPME) || 2 ≤ c.nEstadosMembros) && decide (c.maiorQuotaEmpresa ≤ pct 70)) ||
  (1 ≤ c.nEmpresas && c.comENESII && decide (pct 10 ≤ c.quotaENESII) && c.enesiiPodePublicar) ||
  c.amplaDivulgacao

structure Maj49 where
  size : Size
  colaboracao : Bool
  norteCentroAlentejo : Bool
  zonaC : Bool
  prioridadeSetorial : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 2 c) (vigor 2025-12-05). Location bonus ceiling: 15 p.p. Norte/Centro/Alentejo, else 5 p.p. zonas c). -/
def locBonus (nca zc : Bool) : Rate :=
  if nca then pct 15 else if zc then pct 5 else 0

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.ºs 1-3 (vigor 2025-12-05). Rate before the 80 % cap: base + size + max(b), c)) (non-cumulative) + sectoral priority. -/
def uncapped49 (a : Atividade49) (m : Maj49) : Rate :=
  base49 a + m.size.bonus +
  max (if m.colaboracao then pct 15 else 0) (locBonus m.norteCentroAlentejo m.zonaC) +
  (if m.prioridadeSetorial then pct 5 else 0)

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 2 (vigor 2025-12-05). Maximum rate for the n.º 1 typologies, capped at 80 %. -/
def max49 (a : Atividade49) (m : Maj49) : Rate := min (pct 80) (uncapped49 a m)

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 4 (vigor 2025-12-05). Expenses of art. 50 n.º 1 h): up to 50 %. -/
def max49_alineaH : Rate := pct 50

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 8 (vigor 2025-12-05). Proteção da Propriedade Industrial, the named Internacionalização de I&D operations and Núcleos I&D: up to 50 %. -/
def max49_n8 : Rate := pct 50

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 9 (vigor 2025-12-05). Internacionalização de I&D with a Seal of Excellence etc.: the rate of the European programme (input). -/
def rate49_selo (taxaPrograma : Rate) : Rate := taxaPrograma

structure Enesii49 where
  copromocao : Bool
  semAuxilioIndireto : Bool
  condA : Bool
  condB : Bool
  condC : Bool
  demonstraNaoAuxilio : Bool   -- n.º 6
  mediaPonderadaEmpresas : Rate

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.ºs 5-7 (vigor 2025-12-05). ENESII rate, literal reading: 85 % if co-promotion, no indirect aid, one of a)-c) and the n.º 6 demonstration; weighted average if none of the conditions holds; otherwise no rate (`none`). -/
def rate49ENESII (e : Enesii49) : Option Rate :=
  let n5 := e.copromocao && e.semAuxilioIndireto && (e.condA || e.condB || e.condC)
  if n5 && e.demonstraNaoAuxilio then some (pct 85)
  else if !(e.condA || e.condB || e.condC) && !e.demonstraNaoAuxilio then some e.mediaPonderadaEmpresas
  else none

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 7 (vigor 2025-12-05). Purposive reading: weighted average whenever the 85 % rate is not available. -/
def rate49ENESII' (e : Enesii49) : Rate :=
  if e.copromocao && e.semAuxilioIndireto && (e.condA || e.condB || e.condC) && e.demonstraNaoAuxilio
  then pct 85 else e.mediaPonderadaEmpresas

/-- Source: Portaria 103-A/2023 [anexo] art. 49 n.º 10 (vigor 2025-12-05). Incentive = Σ rate × eligible expenses of each beneficiary (units of 10⁻⁵ cent). -/
def incentivo49 (porBeneficiario : List (Rate × Cents)) : Int :=
  porBeneficiario.foldl (fun acc p => acc + scaled p.2 p.1) 0

/-- Experimental development never reaches the 80 % cap: 25 + 20 + 15 + 5 = 65. -/
theorem rate49_de_cap_never_binds (m : Maj49) :
    uncapped49 .desenvolvimentoExperimental m ≤ pct 65 := by
  cases m with
  | mk s c n z p =>
    cases s <;> cases c <;> cases n <;> cases z <;> cases p <;> decide

/-- With every bonus, industrial research would reach 90 %; the cap cuts it to 80 %. -/
theorem rate49_ii_cap_binds :
    uncapped49 .investigacaoIndustrial ⟨.micro, true, true, false, true⟩ = pct 90 ∧
    max49 .investigacaoIndustrial ⟨.micro, true, true, false, true⟩ = pct 80 := by decide

/-- Non-cumulation: having both the collaboration and the Norte/Centro/Alentejo bonus is worth the same as one. -/
theorem rate49_noncumulative (a : Atividade49) (s : Size) (p : Bool) :
    max49 a ⟨s, true, true, false, p⟩ = max49 a ⟨s, true, false, false, p⟩ := by
  cases a <;> cases s <;> cases p <;> decide

/-- Finding that depends on the reading: an ENESII meeting a condition of n.º 5 but not n.º 6 has no
rate if «nenhuma» in n.º 7 requires that none of the conditions is met. If n.º 7 covers whoever has
no right to the 85 %, it gets the weighted average (`rate49ENESII'`). -/
theorem enesii49_gap :
    rate49ENESII ⟨true, true, true, false, false, false, pct 40⟩ = none := by decide

/-- The two readings agree whenever the literal one gives a rate. -/
theorem enesii49_readings_agree (e : Enesii49) (r : Rate) (h : rate49ENESII e = some r) :
    rate49ENESII' e = r := by
  cases e with
  | mk cp sa a b c d w =>
    cases cp <;> cases sa <;> cases a <;> cases b <;> cases c <;> cases d <;>
      simp [rate49ENESII, rate49ENESII'] at h ⊢ <;> omega

/-! ## Art. 58 — eligible expenses (innovative start-ups / productive investment) -/

/-- Source: Portaria 103-A/2023 [anexo] art. 58 n.º 2 (vigor 2023-10-31). For large firms, the expenses of art. 25 n.º 1 b) may be at most 50 % of total eligible costs. -/
def limite58_alineaB (grande : Bool) (despesasB totalElegivel : Cents) : Bool :=
  !grande || decide (2 * despesasB ≤ totalElegivel)

/-! ## Art. 62 — start-up beneficiaries -/

structure Cand62 where
  size : Size
  mesesDesdeInicioAtividade : Nat
  idadeMaxAvisoMeses : Nat
  cotada : Bool
  adquiriuAtividade : Bool
  distribuiuLucros : Bool
  adquiriuEmpresaOuConcentracao : Bool
  /-- Paid ETI in the staff with qualification level ≥ VI, in hundredths of ETI, evidenced by the DRSS. -/
  etiNivelVI : Nat
  evidenciadoDRSS : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 62 n.ºs 1-2 (vigor 2023-10-31). Micro/small start-up at most the aviso's age and 5 years old, unlisted, no acquisition, no profit distribution, ≥ 1 ETI at level ≥ VI. -/
def elegivel62 (c : Cand62) : Bool :=
  (c.size == .micro || c.size == .pequena) &&
  c.mesesDesdeInicioAtividade ≤ min c.idadeMaxAvisoMeses 60 &&
  !c.cotada && !c.adquiriuAtividade && !c.distribuiuLucros && !c.adquiriuEmpresaOuConcentracao &&
  100 ≤ c.etiNivelVI && c.evidenciadoDRSS

structure Inov62 where
  avaliacaoPeritoExterno : Bool
  /-- (R&D costs, total operating costs) for each of the up to three years preceding the aid. -/
  anosAnteriores : List (Cents × Cents)
  semHistorial : Bool
  idCorrente : Cents
  totalCorrente : Cents
  certificadoAuditor : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 62 n.º 3 (vigor 2023-10-31). Innovative firm: external expert assessment, or R&D ≥ 10 % of operating costs in one of the 3 preceding years (current audited year if no history), certified by an external auditor. -/
def inovadora62 (i : Inov62) : Bool :=
  i.avaliacaoPeritoExterno ||
  (i.certificadoAuditor &&
    ((i.anosAnteriores.take 3).any (fun p => decide (p.2 ≤ 10 * p.1)) ||
     (i.semHistorial && decide (i.totalCorrente ≤ 10 * i.idCorrente))))

/-! ## Art. 65 — start-up rate and ceilings -/

inductive Loc65 where
  | norteCentroAlentejo | algarveLisboaNoMapa | algarveLisboaForaMapa
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 65 (vigor 2025-12-05). Incentive ceiling in cents: 1 M€ / 750 k€ / 500 k€, doubled for innovative firms (n.º 2). -/
def teto65 (l : Loc65) (inovadora : Bool) : Cents :=
  (if inovadora then 2 else 1) *
  (match l with
   | .norteCentroAlentejo => 100000000
   | .algarveLisboaNoMapa => 75000000
   | .algarveLisboaForaMapa => 50000000)

/-- Source: Portaria 103-A/2023 [anexo] art. 65 n.º 1 (vigor 2025-12-05). Maximum incentive (units of 10⁻⁵ cent): 75 % of eligible expenses, up to the ceiling. -/
def maxIncentivo65 (l : Loc65) (inovadora : Bool) (elegivel : Cents) : Int :=
  min (scaled elegivel (pct 75)) (teto65 l inovadora * 100000)

/-- The ceiling binds above 4/3 of it: in Norte/Centro/Alentejo a non-innovative start-up with 1 400 000 € of
eligible expenses gets 1 M€, not 75 %. -/
theorem incentivo65_ceiling_binds :
    maxIncentivo65 .norteCentroAlentejo false 140000000 = 100000000 * 100000 ∧
    scaled 140000000 (pct 75) > 100000000 * 100000 := by decide

/-! ## Art. 75 — small-investment rates -/

inductive Territorio75 where
  | pttj | baixaDensidadeOuCalamidade | restantes
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 75 (vigor 2025-12-05). Maximum rate: base 65/60/50 % + up to 10 p.p. vulnerable sub-regions + up to 10 p.p. regional priorities (no overall cap). -/
def max75 (t : Territorio75) (vulneravel prioridade : Bool) : Rate :=
  (match t with | .pttj => pct 65 | .baixaDensidadeOuCalamidade => pct 60 | .restantes => pct 50) +
  (if vulneravel then pct 10 else 0) + (if prioridade then pct 10 else 0)

theorem max75_bound (t : Territorio75) (v p : Bool) : max75 t v p ≤ pct 85 := by
  cases t <;> cases v <;> cases p <;> decide

/-! ## Art. 76 — small-investment eligible expenses -/

inductive Despesa76 where
  | corporeos | incorporeos | estudos | feiras | consultoria | certificacaoMarcas | indiretos
  deriving DecidableEq, Repr

structure Bem76 where
  tipo : Despesa76
  exclusivoEstabelecimento : Bool
  fornecedorCapaz : Bool
  fornecedorRegimeFiscalPrivilegiado : Bool
  amortizavelNoAtivo : Bool
  diretamenteRelacionada : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 76 n.ºs 1-2 (vigor 2025-12-05). An expense of n.º 1 is eligible if directly related and all of n.º 2 a)-d) hold (d) only for tangible and intangible assets). -/
def elegivel76 (b : Bem76) : Bool :=
  b.diretamenteRelacionada && b.exclusivoEstabelecimento && b.fornecedorCapaz &&
  !b.fornecedorRegimeFiscalPrivilegiado &&
  (!(b.tipo == .corporeos || b.tipo == .incorporeos) || b.amortizavelNoAtivo)

/-- Source: Portaria 103-A/2023 [anexo] art. 76 n.º 3 (vigor 2025-12-05). Construction works: justified by the operation's goal and, if subject to comunicação prévia, filed and not rejected. -/
def construcaoElegivel76 (justificada sujeitaCP apresentouCP rejeitada : Bool) : Bool :=
  justificada && (!sujeitaCP || (apresentouCP && !rejeitada))

structure Contratacao76 where
  temContrato : Bool
  dataContratacao : Date
  vinculo12mAnteriores : Bool
  gerenteAdministradorSocio : Bool
  salarioBaseMensal : Cents
  encargosMensais : Cents
  mesesExecucao : Nat

/-- Source: Portaria 103-A/2023 [anexo] art. 76 n.º 6 (vigor 2025-12-05). Conditions b)-e) on a new technical hire. -/
def contratacaoOk76 (dataCandidatura : Date) (c : Contratacao76) : Bool :=
  c.temContrato && dataCandidatura.key < c.dataContratacao.key &&
  !c.vinculo12mAnteriores && !c.gerenteAdministradorSocio

/-- Source: Portaria 103-A/2023 [anexo] art. 76 n.º 6 a) (vigor 2025-12-05). Eligible cost of one hire: base salary up to the aviso ceiling plus mandatory charges, for at most 24 months. -/
def custoContratacao76 (limiteAviso : Cents) (c : Contratacao76) : Cents :=
  (min c.salarioBaseMensal limiteAviso + c.encargosMensais) * (min c.mesesExecucao 24 : Nat)

/-- Source: Portaria 103-A/2023 [anexo] art. 76 n.ºs 5-7 (vigor 2025-12-05). Only FTJ-funded operations with net job creation; at most two qualifying hires count. -/
def custoContratacoes76 (ftj criacaoLiquida : Bool) (dataCandidatura : Date) (limiteAviso : Cents)
    (cs : List Contratacao76) : Cents :=
  if ftj && criacaoLiquida then
    ((cs.filter (contratacaoOk76 dataCandidatura)).take 2).foldl
      (fun acc c => acc + custoContratacao76 limiteAviso c) 0
  else 0

/-! ## Art. 77 — small-investment obligations -/

/-- Source: Portaria 103-A/2023 [anexo] art. 77 n.ºs 1-2 (vigor 1900-01-01). Existing jobs kept until completion; FTJ-created jobs kept 6 months after completion. -/
def cumpre77Emprego (postosIniciais minPostosAteConclusao : Nat) (ftj : Bool) (mesesFTJMantidos : Nat) : Bool :=
  postosIniciais ≤ minPostosAteConclusao && (!ftj || 6 ≤ mesesFTJMantidos)

/-- Source: Portaria 103-A/2023 [anexo] art. 77 n.º 3 (vigor 1900-01-01). DNSH duties for works or equipment (a)-c) vi)). -/
def dnsh77 (d : Dnsh) : Bool :=
  d.melhoresTecnologias && d.aia151B2013 && d.residuos102D2020 && d.en16516iso16000 &&
  d.ruidoPoeiras && d.eficienciaEnergetica && d.riscosClimaticos && d.eficienciaAgua

/-- The DNSH lists of arts. 43 and 77 are incomparable: 43 requires recycled materials, 77 climate-risk, water and AIA. -/
theorem dnsh43_77_incomparable :
    (∃ d, dnsh43 d = true ∧ dnsh77 d = false) ∧ (∃ d, dnsh77 d = true ∧ dnsh43 d = false) :=
  ⟨⟨⟨true, true, true, true, true, true, false, false, false⟩, by decide⟩,
   ⟨⟨true, true, true, true, true, false, true, true, true⟩, by decide⟩⟩

/-! ## Art. 84 — decarbonisation beneficiaries -/

inductive Tipologia84 where
  | eficienciaDescarbonizacao | investimentoProdutivoVerde | qualificacaoVerdePME
  deriving DecidableEq, Repr

inductive Entidade where
  | empresa (s : Size)
  | associativaSemFinsLucrativosPME
  | enesii
  deriving DecidableEq, Repr

/-- Relocation test (Reg. 651/2014 art. 14 n.º 16 as quoted): no relocation into the establishment in the 24 months before the application and a commitment for 24 months after completion. `mesesDesdeRelocalizacao = none` means no relocation. -/
def semRelocalizacao (mesesDesdeRelocalizacao : Option Nat) (compromisso : Bool) : Bool :=
  (match mesesDesdeRelocalizacao with | none => true | some m => 24 ≤ m) && compromisso

/-- Source: Portaria 103-A/2023 [anexo] art. 84 (vigor 2023-10-31). Beneficiary type per typology (n.ºs 1-2) and the n.º 3 requirements at application. -/
def elegivel84 (t : Tipologia84) (conjunto : Bool) (e : Entidade) (concluiuAnteriores excecaoAviso : Bool)
    (mesesDesdeRelocalizacao : Option Nat) (compromisso : Bool) : Bool :=
  let tipo := match t, e with
    | .qualificacaoVerdePME, .empresa s => !conjunto && s.isPME
    | .qualificacaoVerdePME, .associativaSemFinsLucrativosPME => conjunto
    | .qualificacaoVerdePME, .enesii => conjunto
    | _, .empresa _ => true
    | _, _ => false
  let a := concluiuAnteriores || excecaoAviso || (t == .qualificacaoVerdePME && conjunto)
  let b := t != .investimentoProdutivoVerde || semRelocalizacao mesesDesdeRelocalizacao compromisso
  tipo && a && b

/-! ## Art. 85 — operation eligibility (decarbonisation) -/

structure Op85 where
  tipologia : Tipologia84
  outraCandidaturaFavoravel : Bool
  desistencia : Bool
  /-- The investment serves to comply with adopted EU norms (85 n.º 1 a) iii)). -/
  destinaNormaUE : Bool
  conclusao : Month
  entradaVigorNorma : Month
  cogeracaoOuFossil : Bool
  conformidadeLegal : Bool
  analiseEstrategica : Bool
  requisitosArt21 : Bool
  mesmasAcoesOutraOperacao : Bool
  conjunto : Bool
  planoAcaoConjunto : Bool
  atividadeAnexoIDiretiva2003_87 : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 85 (vigor 2025-12-05). Specific eligibility per typology (n.º 1 a)-c)) and the ETS exclusion (n.º 2). -/
def elegivel85 (o : Op85) : Bool :=
  let semDuplo := !o.outraCandidaturaFavoravel || o.desistencia
  let porTipo := match o.tipologia with
    | .eficienciaDescarbonizacao =>
        semDuplo && (!o.destinaNormaUE || decide (o.conclusao + 18 ≤ o.entradaVigorNorma)) &&
        !o.cogeracaoOuFossil && o.conformidadeLegal
    | .investimentoProdutivoVerde => semDuplo && o.analiseEstrategica && o.requisitosArt21
    | .qualificacaoVerdePME => !o.mesmasAcoesOutraOperacao && (!o.conjunto || o.planoAcaoConjunto)
  porTipo && !o.atividadeAnexoIDiretiva2003_87

/-! ## Art. 87 — decarbonisation rates -/

inductive ProjetoNaoEdificio where
  | eficienciaEnergetica | ambiente | biomassaReducao100 | cacCuc
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 87 n.º 1 a) (vigor 2025-12-05). Base rate ceiling outside buildings: 30 % energy efficiency, 40 % environment, 50 % biomass with 100 % reduction, 30 % CAC/CUC. -/
def base87a : ProjetoNaoEdificio → Rate
  | .eficienciaEnergetica => pct 30
  | .ambiente => pct 40
  | .biomassaReducao100 => pct 50
  | .cacCuc => pct 30

/-- Source: Portaria 103-A/2023 [anexo] art. 87 n.º 1 a) (vigor 2025-12-05). Maximum rate outside buildings: base + size (10/20) + location (15/5); up to 100 % under a competitive procedure (n.º 4). -/
def max87a (p : ProjetoNaoEdificio) (s : Size) (nca zc competitivo : Bool) : Rate :=
  if competitivo then pct 100 else base87a p + s.bonus + locBonus nca zc

structure Edificio87 where
  apenasUmTipoComponente : Bool
  /-- Meant to meet EU minimum energy-performance norms. -/
  cumprirNormasMinimas : Bool
  concessao : Month
  entradaVigorNorma : Month
  /-- Primary-energy improvement over pre-project, milli-percent. -/
  melhoriaEnergiaPrimaria : Rate

/-- Source: Portaria 103-A/2023 [anexo] art. 87 n.º 1 b)-e) (vigor 2025-12-05). Base rate for buildings: 30 %, 25 % single component, 15 %/20 % for single/several components meeting EU norms with aid granted < 18 months before they enter into force. -/
def base87b (e : Edificio87) : Rate :=
  if e.cumprirNormasMinimas && decide (e.entradaVigorNorma < e.concessao + 18) then
    (if e.apenasUmTipoComponente then pct 15 else pct 20)
  else if e.apenasUmTipoComponente then pct 25 else pct 30

/-- Source: Portaria 103-A/2023 [anexo] art. 87 n.º 1 b) (vigor 2025-12-05). Maximum building rate: base + size + location + 15 p.p. for ≥ 40 % primary-energy improvement. -/
def max87b (e : Edificio87) (s : Size) (nca zc : Bool) : Rate :=
  base87b e + s.bonus + locBonus nca zc + (if pct 40 ≤ e.melhoriaEnergiaPrimaria then pct 15 else 0)

theorem max87b_bound (e : Edificio87) (s : Size) (nca zc : Bool) : max87b e s nca zc ≤ pct 80 := by
  have hb : base87b e ≤ pct 30 := by
    unfold base87b
    split
    · split <;> decide
    · split <;> decide
  have hs : s.bonus ≤ pct 20 := by cases s <;> decide
  have hl : locBonus nca zc ≤ pct 15 := by cases nca <;> cases zc <;> decide
  have he : (if pct 40 ≤ e.melhoriaEnergiaPrimaria then pct 15 else 0) ≤ pct 15 := by
    split <;> decide
  unfold max87b
  simp only [Rate, pct] at *
  omega

/-- Finding that depends on the reading: if 85 n.º 1 a) iii) and 87 n.º 1 d)-e) apply together to
the same norm, an eligible operation in the standards branch of 87 (aid granted less than 18 months
before the norm) was completed before the aid was granted. If they deal with different situations,
there is no defect. -/
theorem rate87_standards_branch_needs_completion_before_grant (o : Op85) (e : Edificio87)
    (hT : o.tipologia = .eficienciaDescarbonizacao) (hN : o.destinaNormaUE = true)
    (hSame : o.entradaVigorNorma = e.entradaVigorNorma)
    (hBranch : e.entradaVigorNorma < e.concessao + 18)
    (hElig : elegivel85 o = true) : o.conclusao < e.concessao := by
  simp [elegivel85, hT, hN] at hElig
  simp only [Month] at *
  omega

/-- Source: Portaria 103-A/2023 [anexo] art. 88 n.º 1 b) i) (vigor 2025-12-05). Clearly identifiable investment without counterfactual: total costs eligible but the 87 a) base rates and bonuses halved. -/
def max88_semContrafactual (p : ProjetoNaoEdificio) (s : Size) (nca zc : Bool) : Rate :=
  (base87a p + s.bonus + locBonus nca zc) / 2

theorem max88_semContrafactual_ee :
    max88_semContrafactual .eficienciaEnergetica .micro true false = 32500 := by decide

/-! ## Art. 88 — decarbonisation eligible costs -/

/-- Source: Portaria 103-A/2023 [anexo] art. 88 n.º 1 c) ii) (vigor 2025-12-05). Storage is eligible if it absorbs at least 75 % of its energy yearly from the directly connected renewable installation. -/
def armazenamentoElegivel88 (energiaRenovavel energiaTotal : Nat) : Bool :=
  3 * energiaTotal ≤ 4 * energiaRenovavel

inductive DespesaQV where
  | equipamentos | recursosHumanosQualificados | consultoriaOuCertificacao | formacao | acompanhamentoConjunto
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 88 n.ºs 3-4 (vigor 2025-12-05). «Qualificação Verde das PME» expense: directly related, equipment used exclusively in the establishment, follow-up costs only in joint operations, never production-area costs. -/
def elegivel88QV (d : DespesaQV) (diretamenteRelacionada exclusivoEstabelecimento conjunto areaProdutiva : Bool) : Bool :=
  diretamenteRelacionada && !areaProdutiva &&
  (match d with
   | .equipamentos => exclusivoEstabelecimento
   | .acompanhamentoConjunto => conjunto
   | _ => true)

/-! ## Arts. 96-97 — renewable energy -/

/-- Source: Portaria 103-A/2023 [anexo] art. 96 (vigor 2023-10-31). Rate of up to 100 % of eligible expenses. -/
def admissivel96 (r : Rate) : Bool := decide (0 ≤ r ∧ r ≤ pct 100)

/-- Source: Portaria 103-A/2023 [anexo] art. 97 c) (vigor 2025-12-05). Renovation/construction works: only if justified, and at most 40 % of total eligible expenses. -/
def obrasElegiveis97 (justificadas : Bool) (obras totalElegivel : Cents) : Bool :=
  justificadas && decide (5 * obras ≤ 2 * totalElegivel)

/-! ## Arts. 98-D and 98-G — circular economy -/

/-- Source: Portaria 103-A/2023 [anexo] art. 98-D (vigor 2024-08-09). PME, or ENESII in co-promotion with PME; prior operations concluded (unless excepted) and no relocation in the 2 years before / after. -/
def elegivel98D (e : Entidade) (copromocaoComPME concluiuAnteriores excecaoAviso : Bool)
    (mesesDesdeRelocalizacao : Option Nat) (compromisso : Bool) : Bool :=
  (match e with
   | .empresa s => s.isPME
   | .enesii => copromocaoComPME
   | .associativaSemFinsLucrativosPME => false) &&
  (concluiuAnteriores || excecaoAviso) && semRelocalizacao mesesDesdeRelocalizacao compromisso

/-- Source: Portaria 103-A/2023 [anexo] art. 98-G n.º 1 c) (vigor 2025-12-05). Algarve operations (Reg. 651/2014 art. 47): base up to 30 % + size (20 small, 10 medium) + 5 p.p. aid-map location + 10 p.p. PAEC objectives. `microAsSmall` selects the reading of "pequenas". -/
def max98G_algarve (microAsSmall : Bool) (s : Size) (noMapa paec : Bool) : Rate :=
  pct 30 +
  (match s with
   | .pequena => pct 20
   | .micro => if microAsSmall then pct 20 else 0
   | .media => pct 10
   | .grande => 0) +
  (if noMapa then pct 5 else 0) + (if paec then pct 10 else 0)

inductive Despesa98G where
  | art98H_n1ou3 | art98H_n4
  deriving DecidableEq, Repr

/-- Source: Portaria 103-A/2023 [anexo] art. 98-G (vigor 2025-12-05). Rate by expense class (art. 24 / art. 49 rates as inputs), Algarve rule c) when it applies, never above the art. 98-J ceiling (n.º 2). -/
def rate98G (d : Despesa98G) (taxa24 taxa49 : Rate) (algarve : Bool) (s : Size) (noMapa paec : Bool)
    (teto98J : Rate) : Rate :=
  min teto98J
    (if algarve then max98G_algarve true s noMapa paec
     else match d with | .art98H_n1ou3 => taxa24 | .art98H_n4 => taxa49)

/-- Under the strictly literal reading a micro firm in the Algarve would get less than a medium one. -/
theorem maj98G_micro_reading :
    max98G_algarve false .micro true true < max98G_algarve false .media true true ∧
    max98G_algarve true .micro true true = max98G_algarve true .pequena true true := by decide

/-! ## Arts. 103 and 106 — joint business training -/

/-- Source: Portaria 103-A/2023 [anexo] art. 103 (vigor 2025-12-05). At least 10 firms (unless justified and accepted by the AG), the plans of b)-d), and on-the-job training of formação-ação only intra-firm. -/
def elegivel103 (nEmpresas : Nat) (fundamentadaAceite planos formacaoAcao onJobInterempresas : Bool) : Bool :=
  (10 ≤ nEmpresas || fundamentadaAceite) && planos && !(formacaoAcao && onJobInterempresas)

/-- Source: Portaria 103-A/2023 [anexo] art. 106 n.º 1 (vigor 2025-12-05). Training under art. 108 a): base up to 50 % + 10 p.p. disabled/disadvantaged workers + size (10/20), capped at 70 %. -/
def max106 (s : Size) (desfavorecidos : Bool) : Rate :=
  min (pct 70) (pct 50 + (if desfavorecidos then pct 10 else 0) + s.bonus)

/-- Source: Portaria 103-A/2023 [anexo] art. 106 n.º 2 (vigor 2025-12-05). Formação-ação under art. 101 b) / art. 108 b): up to 90 %. -/
def max106_formacaoAcao : Rate := pct 90

/-- For micro and small firms the disadvantaged-workers bonus is absorbed by the 70 % cap. -/
theorem rate106_disadvantaged_bonus_absorbed :
    max106 .micro true = max106 .micro false ∧ max106 .pequena true = max106 .pequena false ∧
    max106 .media true > max106 .media false := by decide

/-! ## Arts. 111, 114, 116 — highly qualified human resources -/

inductive Grau where
  | licenciado | mestre | doutorado | posDoutorado
  deriving DecidableEq, Repr

structure Contratacao111 where
  grau : Grau
  nivelQualificacao : Nat
  grauReconhecido : Bool
  anosExperienciaDominio : Nat
  programaInsercao : Bool
  contratoSemTermo : Bool
  dataContratacao : Date
  /-- Link with the beneficiary or a firm it controls (> 50 % capital or decisive position) in the prior 12 months. -/
  vinculo12mAnteriores : Bool
  salarioBase : Cents
  gerenteAdministradorSocio : Bool

/-- Source: Portaria 103-A/2023 [anexo] art. 111 (vigor 2025-12-05). Hiring requirements a)-j); salary floors (entry positions of técnico superior) are inputs. -/
def elegivel111 (dataCandidatura : Date) (pisoLicenciado pisoDoutorado : Cents) (criacaoLiquida : Bool)
    (c : Contratacao111) : Bool :=
  let licOuMestre := c.grau == .licenciado || c.grau == .mestre
  6 ≤ c.nivelQualificacao && c.grauReconhecido &&
  (!licOuMestre || 5 ≤ c.anosExperienciaDominio) &&
  c.programaInsercao && c.contratoSemTermo && dataCandidatura.key < c.dataContratacao.key &&
  !c.vinculo12mAnteriores &&
  decide ((if licOuMestre then pisoLicenciado else pisoDoutorado) ≤ c.salarioBase) &&
  !c.gerenteAdministradorSocio && criacaoLiquida

/-- Source: Portaria 103-A/2023 [anexo] art. 114 (vigor 2023-10-31). Base rate ceiling: 50 % for firms (art. 109 a)); 85 % for ENESII and other non-business entities (art. 109 b)-c)) only if they show the aid is not State aid; otherwise no rate is given. -/
def max114 (empresa demonstraNaoAuxilio : Bool) : Option Rate :=
  if empresa then some (pct 50) else if demonstraNaoAuxilio then some (pct 85) else none

/-- Source: Portaria 103-A/2023 [anexo] art. 116 (vigor 2023-10-31). Each supported job kept for 3 years after completion at the project location; replacements must have at least equivalent qualification. -/
def cumpre116 (postos : List (Nat × Bool × Bool)) : Bool :=
  -- (months kept after completion, at project location, every replacement equivalent)
  postos.all (fun p => 36 ≤ p.1 && p.2.1 && p.2.2)

end Law.Acts.Portaria_103_A_2023.P020
