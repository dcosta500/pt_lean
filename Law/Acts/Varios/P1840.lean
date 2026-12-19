import Law.Common

/-!
# Varios — batch 1840

Articles formalized:
* Decreto 55/1975 [corpo] (Regulamento do Registo de Automóveis) arts. 8, 42, 42-A, 43, 46-C, 55, 67
  (elimination of archived documents, 60-day registration deadline and its triggers, supply of
  deficiencies within 5 days, 5-day drafting deadline and order, dependent registration of the user,
  3 months of free online certificate, entry into force).
* DLR 6/2005/M [corpo] arts. 12, 16 (regional financing ceilings of contratos-programa; 70 % interest
  subsidy).
* DL 42/2001 [corpo] arts. 13, 13-B, 14, 19 (social-security enforcement: instalment plans, waiver of
  guarantee, guarantee amount, entry into force).
* DL 167/2005 [corpo] arts. 5-A, 5-B, 6, 7, 13, 18 (ADM: extraordinary and associate beneficiaries,
  newborns, beneficiaries' deadlines, compulsory contributions, transitional enrolment).
* DL 62/2008 [decreto] arts. 4, 7, 14 (plastics in contact with food: global and specific migration
  limits, provisional list of additives).
* DL 2/2008 [corpo] art. 15 (monitoring committees: 4-month deadline of al. a)).

Triaged: DL 167/2005 art. 16 (`superseded`: spent extinction / two-month data transfer of 2005).

## Modelling choices and readings
* Day periods use `Date.addDays` from the trigger (calendar days); month periods use a local `addMonths`
  (same day k months later, clamped to the month's last day). Time limits are "last day" dates.
* Entry-into-force dates computed from publication dates read from the DB headers:
  Decreto 55/1975 published 1975-02-12, "trinta dias após a data da sua publicação" → 1975-03-14;
  DL 42/2001 published 2001-02-09, "180 dias depois do dia seguinte ao da sua publicação" → 180 days
  after 2001-02-10, i.e. 2001-08-09.
* Money in cents, rates in milli-percent (`Law.Common`). UC and RMMG are parameters.
* Judgment facts ("pela sua situação económica, não pode solver a dívida de uma só vez", "sempre que
  possível", whether a register still in force rests on a document) are `Bool` inputs.
* Decreto 55/1975 art. 46-C: "locação ou de aluguer por prazo superior a um ano" — two readings
  (the term qualifies both, or only "aluguer"); both are given (`utilizadorRegistavel`) and
  `leitura46C_difere` shows they differ for a short locação.
* DL 167/2005 art. 13 n.º 7 "o montante ao qual são aplicadas as percentagens previstas no número
  anterior" is read literally as the gross remuneration/pension (before the 79 % / 80 %); the other
  reading (the resulting base) is `baseAssociadoLeituraB`, and `leitura13_7_difere` gives a case where
  they differ. Contributions are exact integers scaled by 10⁹ (cents × percentages, no rounding).
* DL 62/2008: capacities in millilitres; limits in mg/kg or mg/dm² tagged by a unit type.
* DLR 6/2005/M art. 12: n.º 1 ceilings refer to "custos totais", n.º 4 a)/b) to "custos elegíveis";
  bases are kept as separate inputs.

## Theorems
* `pensao_isencao_n3_inalcancavel` (DL 167/2005 art. 13 n.º 3 can never apply to a pension already
  taxed under n.º 2); `pensao_liquida_nao_monotona` (cliff at 1,5 RMMG).
* `associado_degrau` (n.º 7 floor and the jump at 1,5 RMMG); `leitura13_7_difere`.
* `migracao_global_coerente` (DL 62/2008 art. 4: 10 mg/dm² is exactly 60 mg/kg ÷ 6, the art. 14
  conversion factor); `lactentes_sempre_mgkg`.
* `n4_nao_vincula_prestacoes_iguais` (DL 42/2001 art. 13 n.º 4 never binds for equal instalments
  within the 60-instalment cap); `dispensa_implica_garantia_baixa` (art. 13-B vs art. 14).
* `tecto_n4_dentro_n1` (DLR 6/2005/M art. 12: the n.º 4 ceilings never exceed n.º 1's).
* `reinscricao_so_por_causa` (DL 167/2005 art. 5-A n.º 2).
* Entry-into-force dates: `dec55_vigor_eq`, `dl42_vigor_eq`.

## Findings
None.

## Notes (not findings)
* DL 167/2005 art. 13 n.º 3 (pension exempt if the 3,5 % discount would leave it below the RMMG) is
  dead: n.º 2 only taxes pensions ≥ 1,5 RMMG, so the net is always ≥ 1,4475 RMMG
  (`pensao_isencao_n3_inalcancavel`). The usual threshold cliff remains: a pension of exactly 1,5 RMMG
  nets less than one just below (`pensao_liquida_nao_monotona`). Harmless redundancy plus a design cliff.
* DL 167/2005 art. 13: the DB text ends with a second "5 - O suplemento de condição militar integra..."
  repeating n.º 9 — DB/consolidation artefact.
* DL 167/2005 art. 13 n.º 9 includes the military-condition supplement in the base of n.º 1, while
  n.º 6 a) expressly excludes it for associates: different bases by design, not a conflict.
* DL 62/2008 art. 4 n.º 3 cites DL 220/99 "com a redacção dada pelo DL 138/2004", art. 14 n.º 4 cites
  DL 220/99 without it; the scope is the same.
* DL 42/2001 art. 14 n.º 3 (guarantee value "que consta da citação" if presented within 30 days of the
  citação) is modelled with the citação value as input.
* Left out: DL 2/2008 art. 15 b)–g) (competences without decidable condition); DL 167/2005 art. 5-A
  n.º 5, 5-B n.º 3 (portarias); Decreto 55/1975 art. 43 n.ºs 3–5 and art. 55 n.ºs 1–2 (procedure).
-/

namespace Law.Acts.Varios.P1840
open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Decreto 55/1975 (Regulamento do Registo de Automóveis) -/

/-- Source: Decreto 55/1975 [corpo] art. 8 n.º 1 (vigor 2005-10-31). On cancellation of the plate, the vehicle's documents are eliminated from the electronic archive unless they ground a register still in force. -/
def eliminaPorCancelamento (matriculaCancelada baseDeRegistoEmVigor : Bool) : Bool :=
  matriculaCancelada && !baseDeRegistoEmVigor

/-- Source: Decreto 55/1975 [corpo] art. 8 n.º 2 (vigor 2005-10-31). Independently of n.º 1, the director-general may authorise elimination of documents archived for more than 20 years. -/
def eliminacaoAutorizavel (arquivado hoje : Date) : Bool :=
  addMonths arquivado (20 * 12) < hoje

/-- Source: Decreto 55/1975 [corpo] art. 8 n.ºs 1-2 (vigor 2005-10-31). A document may be eliminated: by n.º 1, or by n.º 2 with the director-general's authorisation. -/
def podeEliminar (matriculaCancelada baseDeRegistoEmVigor autorizacaoDG : Bool) (arquivado hoje : Date) : Bool :=
  eliminaPorCancelamento matriculaCancelada baseDeRegistoEmVigor ||
    (autorizacaoDG && eliminacaoAutorizavel arquivado hoje)

/-- Kind of compulsory registration, for the start of the period. -/
inductive FactoRegisto
  /-- Any other compulsory register: from the date of the fact. -/
  | geral (dataFacto : Date)
  /-- Initial property register: from the date the plate was assigned. -/
  | propriedadeInicial (dataMatricula : Date)
  /-- Property acquired by inheritance: from the partition or, failing that, the end of the tax
      period for declaring the transfer. -/
  | sucessao (dataPartilha : Option Date) (termoPrazoFiscal : Date)
  deriving Repr

/-- Source: Decreto 55/1975 [corpo] art. 42 n.ºs 1-3 (vigor 1900-01-01). Date from which the 60-day period runs. -/
def inicioPrazoRegisto : FactoRegisto → Date
  | .geral d => d
  | .propriedadeInicial d => d
  | .sucessao (some p) _ => p
  | .sucessao none t => t

/-- Source: Decreto 55/1975 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Compulsory registration must be requested within 60 days. -/
def prazoRegistoDias : Nat := 60

/-- Source: Decreto 55/1975 [corpo] art. 42 n.ºs 1-3 (vigor 1900-01-01). Last day to request compulsory registration. -/
def limiteRegisto (f : FactoRegisto) : Date := Date.addDays (inicioPrazoRegisto f) prazoRegistoDias

/-- Source: Decreto 55/1975 [corpo] art. 42 n.ºs 1-3 (vigor 1900-01-01). Whether a request on `pedido` is timely. -/
def registoTempestivo (f : FactoRegisto) (pedido : Date) : Bool := pedido ≤ limiteRegisto f

/-- Outcome of the deficiency procedure. -/
inductive ResultadoSuprimento | suprido | naoRecusado | recusado
  deriving DecidableEq, Repr

/-- Source: Decreto 55/1975 [corpo] art. 42-A n.º 2 (vigor 2015-11-01). The interested party has 5 days from the communication to supply the deficiency. -/
def prazoSuprimentoDias : Nat := 5

/-- Source: Decreto 55/1975 [corpo] art. 42-A n.ºs 1-3, 6 (vigor 2015-11-01). Deficiencies are supplied officiously if possible; otherwise the party has 5 days, or the register is refused, unless the missing documents are to be issued by public services (and cannot be obtained electronically) and the party asked the registry, within those 5 days, to obtain them; supply under n.ºs 2-3 requires payment of the sums due. -/
def suprimento (supridoOficiosamente : Bool) (comunicacao : Date)
    (supridoPeloInteressado : Option Date)
    (docsDaAdministracaoNaoObtiveis : Bool) (pedidoDiligencia : Option Date)
    (quantiasPagas : Bool) : ResultadoSuprimento :=
  let limite := Date.addDays comunicacao prazoSuprimentoDias
  if supridoOficiosamente then .suprido
  else if !quantiasPagas then .recusado
  else match supridoPeloInteressado with
    | some d => if d ≤ limite then .suprido else
        match pedidoDiligencia with
        | some p => if docsDaAdministracaoNaoObtiveis && p ≤ limite then .naoRecusado else .recusado
        | none => .recusado
    | none =>
        match pedidoDiligencia with
        | some p => if docsDaAdministracaoNaoObtiveis && p ≤ limite then .naoRecusado else .recusado
        | none => .recusado

/-- Source: Decreto 55/1975 [corpo] art. 42-A n.º 5 (vigor 2015-11-01). No hierarchical appeal or judicial challenge against decisions on the supply of deficiencies. -/
def suprimentoRecorrivel : Bool := false

/-- Source: Decreto 55/1975 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Registers are drawn up within 5 days. -/
def limiteLavrar (apresentacao : Date) : Date := Date.addDays apresentacao 5

/-- A pending registration request. -/
structure Apresentacao where
  numero : Nat
  data : Date
  deriving Repr

/-- Source: Decreto 55/1975 [corpo] art. 43 n.ºs 1-2 (vigor 1900-01-01). Registers are drawn up in the order of presentation, and carry the order number and date of the presentation. -/
def ordemLavrar (a b : Apresentacao) : Bool := a.numero ≤ b.numero

/-- Source: Decreto 55/1975 [corpo] art. 43 n.º 2 (vigor 1900-01-01). The register's order number and date are those of the presentation. -/
def numeroDataRegisto (a : Apresentacao) : Nat × Date := (a.numero, a.data)

/-- Register on which the user's register may depend. -/
inductive RegistoBase
  | propriedade | usufruto
  | locacao (inicio fim : Date)
  | aluguer (inicio fim : Date)
  deriving Repr

/-- "Prazo superior a um ano". -/
def maisDeUmAno (inicio fim : Date) : Bool := addMonths inicio 12 < fim

/-- Source: Decreto 55/1975 [corpo] art. 46-C (vigor 1900-01-01). The user's register depends on a property, usufruct, or lease/hire register for more than one year; `termoTambemLocacao` selects whether "por prazo superior a um ano" also qualifies the locação. -/
def utilizadorRegistavel (termoTambemLocacao : Bool) : RegistoBase → Bool
  | .propriedade => true
  | .usufruto => true
  | .locacao i f => if termoTambemLocacao then maisDeUmAno i f else true
  | .aluguer i f => maisDeUmAno i f

/-- The two readings of art. 46-C differ for a six-month locação. -/
theorem leitura46C_difere :
    utilizadorRegistavel true (.locacao ⟨2024, 1, 1⟩ ⟨2024, 7, 1⟩) = false ∧
    utilizadorRegistavel false (.locacao ⟨2024, 1, 1⟩ ⟨2024, 7, 1⟩) = true := by decide

/-- Source: Decreto 55/1975 [corpo] art. 55 n.º 4 (vigor 1900-01-01). The online certificate service is free for three months per registration process. -/
def certidaoOnlineGratuita (inicioProcesso hoje : Date) : Bool :=
  inicioProcesso ≤ hoje && hoje < addMonths inicioProcesso 3

/-- Source: Decreto 55/1975 [corpo] art. 67 (vigor 1900-01-01). Entry into force 30 days after publication (Diário do Governo of 1975-02-12). -/
def dec55_vigor : Date := Date.addDays ⟨1975, 2, 12⟩ 30

theorem dec55_vigor_eq : dec55_vigor = ⟨1975, 3, 14⟩ := by decide +kernel

/-! ## DLR 6/2005/M arts. 12 and 16 -/

/-- Whose competences the investment falls within. -/
inductive AmbitoInvestimento | entidadesBeneficiarias | administracaoRegional
  deriving DecidableEq, Repr

/-- Source: DLR 6/2005/M [corpo] art. 12 n.º 1 (vigor 2016-07-20). Ceiling of the Government's participation (milli-percent of total costs): 95 % or 100 %. -/
def tectoN1 : AmbitoInvestimento → Rate
  | .entidadesBeneficiarias => 95000
  | .administracaoRegional => 100000

/-- Initiative of the project for n.º 4. -/
inductive Iniciativa | entidadeBeneficiaria | conjunta | administracaoRegional
  deriving DecidableEq, Repr

/-- Source: DLR 6/2005/M [corpo] art. 12 n.º 4 a)-c) (vigor 2016-07-20). Ceiling (milli-percent) fixed by Council resolution: own initiative 70 % / 50 % of eligible costs (in/out of the Plan or Government Programme); joint initiative 95 % / 75 %; regional-administration initiative outside the beneficiaries' competences 100 % of total costs. -/
def tectoN4 (i : Iniciativa) (enquadradoNoPlano : Bool) : Rate :=
  match i with
  | .entidadeBeneficiaria => if enquadradoNoPlano then 70000 else 50000
  | .conjunta => if enquadradoNoPlano then 95000 else 75000
  | .administracaoRegional => 100000

/-- Source: DLR 6/2005/M [corpo] art. 12 n.ºs 2-3 (vigor 2016-07-20). For investments within the beneficiaries' competences, price revisions, extra works, errors/omissions, design, expropriation and supervision costs are not covered (`custoBase` excludes them); extra works offset by reduced works count up to the offset. -/
def custoComparticipavelAmbitoEntidades (custoBase trabalhosAMais trabalhosAMenos : Cents) : Cents :=
  custoBase + max 0 (min trabalhosAMais trabalhosAMenos)

/-- Source: DLR 6/2005/M [corpo] art. 12 n.ºs 1, 4 (vigor 2016-07-20). Whether a participation (milli-percent) respects both n.º 1 and n.º 4. -/
def participacaoValida (a : AmbitoInvestimento) (i : Iniciativa) (plano : Bool) (p : Rate) : Bool :=
  0 ≤ p && p ≤ tectoN1 a && p ≤ tectoN4 i plano

/-- Projects of beneficiary or joint initiative fall within the beneficiaries' competences: their n.º 4 ceilings never exceed n.º 1's 95 %. -/
theorem tecto_n4_dentro_n1 (i : Iniciativa) (plano : Bool) (h : i ≠ .administracaoRegional) :
    tectoN4 i plano ≤ tectoN1 .entidadesBeneficiarias := by
  cases i <;> cases plano <;> simp_all (config := { decide := true })

/-- Source: DLR 6/2005/M [corpo] art. 16 (vigor 1900-01-01). Interest subsidy: at most 70 % of the interest (exact, ×10⁵). -/
def bonificacaoMaxima (juros : Cents) : Int := juros * 70000

/-- Source: DLR 6/2005/M [corpo] art. 16 (vigor 1900-01-01). Whether a subsidy (cents) is within the ceiling. -/
def bonificacaoValida (juros bonif : Cents) : Bool := 0 ≤ bonif && bonif * 100000 ≤ bonificacaoMaxima juros

/-! ## DL 42/2001 arts. 13, 13-B, 14, 19 -/

/-- Kind of debtor. -/
inductive Executado | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 42/2001 [corpo] art. 13 n.ºs 2, 5 (vigor 2026-03-01). Maximum number of instalments: 60 (legal person), 80 (natural person); 24 monthly instalments for debts from quotizações. -/
def maxPrestacoes (e : Executado) (quotizacoes : Bool) : Nat :=
  if quotizacoes then 24 else
  match e with
  | .coletiva => 60
  | .singular => 80

/-- Source: DL 42/2001 [corpo] art. 13 n.ºs 3-4 (vigor 2026-03-01). Minimum instalment (cents): 1/4 UC (legal person) or 1/8 UC (natural person); 3 UC for a legal person whose debt exceeds 300 UC at authorisation. Given ×8 to stay exact. -/
def minPrestacaoX8 (e : Executado) (uc divida : Cents) : Int :=
  match e with
  | .singular => uc
  | .coletiva => if divida > 300 * uc then 8 * (3 * uc) else 2 * uc

/-- Source: DL 42/2001 [corpo] art. 13 n.ºs 2-5 (vigor 2026-03-01). An instalment plan (number, amount of each instalment) may be authorised if the debtor cannot pay at once and the caps and floors hold. -/
def planoAutorizavel (e : Executado) (quotizacoes naoPodeSolverDeUmaVez : Bool)
    (uc divida : Cents) (n : Nat) (prestacao : Cents) : Bool :=
  naoPodeSolverDeUmaVez && 1 ≤ n && n ≤ maxPrestacoes e quotizacoes &&
    decide (8 * prestacao ≥ minPrestacaoX8 e uc divida)

/-- Source: DL 42/2001 [corpo] art. 13 n.º 6 (vigor 2026-03-01). Enforcement proceedings with an authorised instalment plan cannot be joined. -/
def apensacaoPermitida (planoAutorizado : Bool) : Bool := !planoAutorizado

/-- With equal instalments and at most 60 of them, a legal person owing more than 300 UC always pays more than 5 UC per instalment, so the 3 UC floor of n.º 4 never binds. -/
theorem n4_nao_vincula_prestacoes_iguais (uc divida : Int) (n : Nat) (h60 : n ≤ 60)
    (huc : 0 ≤ uc) (hd : divida > 300 * uc) : divida > (n : Int) * (3 * uc) := by
  have : (n : Int) ≤ 60 := by exact_mod_cast h60
  have : (n : Int) * uc ≤ 60 * uc := Int.mul_le_mul_of_nonneg_right this huc
  rw [Int.mul_left_comm]
  omega

/-- Source: DL 42/2001 [corpo] art. 13-B (vigor 1900-01-01). Guarantee waived when the debt at the request is below € 5 000 (natural person) or € 10 000 (legal person). -/
def dispensaGarantia (e : Executado) (divida : Cents) : Bool :=
  match e with
  | .singular => divida < 500000
  | .coletiva => divida < 1000000

/-- Source: DL 42/2001 [corpo] art. 14 n.ºs 2-3 (vigor 1900-01-01). Guarantee amount: debt + default interest at the request + costs, plus 25 %; if presented within 30 days of the citação, the amount stated in the citação. Given ×4 to stay exact. -/
def valorGarantiaX4 (divida juros custas : Cents) (citacao apresentacao : Date) (valorCitacao : Cents) : Int :=
  if apresentacao ≤ Date.addDays citacao 30 then 4 * valorCitacao
  else 5 * (divida + juros + custas)

/-- Source: DL 42/2001 [corpo] arts. 13-B, 14 n.º 1 (vigor 1900-01-01). A guarantee is required unless waived or already constituted. -/
def garantiaExigida (e : Executado) (divida : Cents) (jaConstituida : Bool) : Bool :=
  !jaConstituida && !dispensaGarantia e divida

/-- Whenever a guarantee is required (no waiver, n.º 2 formula), its amount is at least € 6 250 (natural) / € 12 500 (legal person). -/
theorem dispensa_implica_garantia_baixa (e : Executado) (divida juros custas : Int)
    (hj : 0 ≤ juros) (hc : 0 ≤ custas) (h : dispensaGarantia e divida = false) :
    5 * (divida + juros + custas) ≥ 4 * (match e with | .singular => 625000 | .coletiva => 1250000) := by
  cases e <;> simp [dispensaGarantia] at h <;> simp <;> omega

/-- Source: DL 42/2001 [corpo] art. 19 (vigor 1900-01-01). Entry into force 180 days after the day following publication (DR of 2001-02-09). -/
def dl42_vigor : Date := Date.addDays (Date.addDays ⟨2001, 2, 9⟩ 1) 180

theorem dl42_vigor_eq : dl42_vigor = ⟨2001, 8, 9⟩ := by decide +kernel

/-! ## DL 167/2005 (ADM) -/

/-- Grounds for re-enrolment in ADSE. -/
inductive CausaReinscricao | divorcio | separacao | dissolucaoUniao | perdaQualidadeConjuge
  deriving DecidableEq, Repr

/-- Source: DL 167/2005 [corpo] art. 5-A n.º 1 (vigor 2007-01-01). ADSE holders married to / living with an ADM holder may opt to be extraordinary ADM beneficiaries. -/
def podeOptarExtraordinario (titularADSE conjugeOuUniaoComTitularADM : Bool) : Bool :=
  titularADSE && conjugeOuUniaoComTitularADM

/-- Re-enrolment status. -/
inductive Reinscricao | vedada | obrigatoria | facultativa
  deriving DecidableEq, Repr

/-- Source: DL 167/2005 [corpo] art. 5-A n.ºs 2-4 (vigor 2007-01-01). After opting, re-enrolment in ADSE is barred unless one of the grounds a)-d) occurs; then it is compulsory for those enrolled (in ADSE) up to 2005-12-31 and optional for the others. Family members follow the holder (n.º 4). -/
def reinscricaoADSE (causa : Option CausaReinscricao) (inscritoADSE : Date) : Reinscricao :=
  match causa with
  | none => .vedada
  | some _ => if inscritoADSE ≤ (⟨2005, 12, 31⟩ : Date) then .obrigatoria else .facultativa

theorem reinscricao_so_por_causa (d : Date) : reinscricaoADSE none d = .vedada ∧
    ∀ c, reinscricaoADSE (some c) d ≠ .vedada := by
  refine ⟨rfl, fun c => ?_⟩
  simp only [reinscricaoADSE]; split <;> simp

/-- Source: DL 167/2005 [corpo] art. 5-B n.ºs 1-2 (vigor 2015-05-16). Spouses (not separated), surviving spouses and (surviving) de facto partners of ADM holders may enrol as associates if they have no public employment, are not holders/family of a public health subsystem, never renounced holder status in another one, and enrol within three months of the constitutive facts. -/
def podeInscreverAssociado (relacaoQualificante vinculoEmpregoPublico beneficiarioOutroSubsistema
    renunciouOutroSubsistema : Bool) (factos pedido : Date) : Bool :=
  relacaoQualificante && !vinculoEmpregoPublico && !beneficiarioOutroSubsistema &&
    !renunciouOutroSubsistema && factos ≤ pedido && pedido ≤ addMonths factos 3

/-- Source: DL 167/2005 [corpo] art. 6 n.ºs 2-3 (vigor 1900-01-01). Benefits require showing the beneficiary card; a newborn up to 60 days of life may use a parent's card if its enrolment was requested. -/
def podeExercerDireito (cartaoProprio : Bool) (nascimento : Option Date) (hoje : Date)
    (cartaoProgenitor inscricaoRequerida : Bool) : Bool :=
  cartaoProprio ||
    match nascimento with
    | some n => cartaoProgenitor && inscricaoRequerida && hoje ≤ Date.addDays n 60
    | none => false

/-- Source: DL 167/2005 [corpo] art. 7 n.º 1 b), n.º 2 b) (vigor 1900-01-01). Facts leading to suspension/cessation must be reported (to ADM, or by holders to their branch) within 30 days. -/
def limiteComunicacao (facto : Date) : Date := Date.addDays facto 30

/-- Source: DL 167/2005 [corpo] art. 7 n.º 1 d) (vigor 1900-01-01). The card must be returned within 10 days of the fact causing loss of beneficiary status. -/
def limiteDevolucaoCartao (facto : Date) : Date := Date.addDays facto 10

/-- Source: DL 167/2005 [corpo] art. 13 n.º 1 (vigor 2014-05-16). Discount on the base remuneration of holders (active, reserve, pre-retirement) and extraordinary beneficiaries: 3,50 % (exact, ×10⁵); n.º 9 includes the military-condition supplement. -/
def descontoRemuneracao (remuneracaoBase suplementoCondicaoMilitar : Cents) : Int :=
  (remuneracaoBase + suplementoCondicaoMilitar) * 3500

/-- Source: DL 167/2005 [corpo] art. 13 n.ºs 2-3 (vigor 2014-05-16). Pensions ≥ 1,5 RMMG bear 3,50 % (exact, ×10⁵); exempt if the discount would leave the pension below the RMMG. -/
def descontoPensao (pensao rmmg : Cents) : Int :=
  if 2 * pensao ≥ 3 * rmmg then
    (if pensao * 100000 - pensao * 3500 < rmmg * 100000 then 0 else pensao * 3500)
  else 0

/-- Net pension ×10⁵. -/
def pensaoLiquida (pensao rmmg : Cents) : Int := pensao * 100000 - descontoPensao pensao rmmg

/-- n.º 3 never applies: every pension taxed under n.º 2 keeps at least the RMMG. -/
theorem pensao_isencao_n3_inalcancavel (pensao rmmg : Int) (hr : 0 ≤ rmmg)
    (h : 2 * pensao ≥ 3 * rmmg) : ¬ (pensao * 100000 - pensao * 3500 < rmmg * 100000) := by
  omega

/-- Cliff at 1,5 RMMG: a pension one cent below the threshold nets more than one at the threshold. -/
theorem pensao_liquida_nao_monotona (k : Int) (hk : 20 ≤ k) :
    pensaoLiquida (3 * k - 1) (2 * k) > pensaoLiquida (3 * k) (2 * k) := by
  simp only [pensaoLiquida, descontoPensao]
  repeat' split
  all_goals (unfold Cents at *; omega)

/-- What the associate's contribution is levied on. -/
inductive FonteAssociado
  /-- Base remuneration of the holder, excluding the military-condition supplement (n.º 6 a)). -/
  | remuneracao (montante : Cents)
  /-- Holder's retirement pension, or the associate's survivor pension (n.º 6 b)). -/
  | pensao (montante : Cents)
  deriving Repr

/-- Base ×10⁴ (cents × percentages): 79 % of the remuneration, or 79 % of 80 % of the pension. -/
def baseCalculadaX4 : FonteAssociado → Int
  | .remuneracao m => m * 79 * 100
  | .pensao m => m * 79 * 80

def montanteBruto : FonteAssociado → Cents
  | .remuneracao m => m
  | .pensao m => m

/-- Source: DL 167/2005 [corpo] art. 13 n.ºs 4-7 (vigor 2014-05-16). Associate contribution 3,5 % (exact, ×10⁹) on the n.º 6 base; if the amount to which the n.º 6 percentages are applied (read: the gross amount) is below 1,5 RMMG, on 1 RMMG instead. -/
def contribAssociado (f : FonteAssociado) (rmmg : Cents) : Int :=
  if 2 * montanteBruto f < 3 * rmmg then rmmg * 10000 * 3500
  else baseCalculadaX4 f * 3500

/-- Source: DL 167/2005 [corpo] art. 13 n.ºs 6-7 (vigor 2014-05-16). Alternative reading of n.º 7: the threshold applies to the base resulting from n.º 6 (×10⁴). -/
def baseAssociadoLeituraB (f : FonteAssociado) (rmmg : Cents) : Int :=
  if 2 * baseCalculadaX4 f < 3 * (rmmg * 10000) then rmmg * 10000 else baseCalculadaX4 f

/-- n.º 7 (literal reading): below 1,5 RMMG of gross remuneration the base is 1 RMMG; at 1,5 RMMG it jumps to 1,185 RMMG. -/
theorem associado_degrau (k : Int) :
    contribAssociado (.remuneracao (3 * k - 1)) (2 * k) = 2 * k * 10000 * 3500 ∧
    contribAssociado (.remuneracao (3 * k)) (2 * k) = 3 * k * 7900 * 3500 := by
  simp only [contribAssociado, montanteBruto, baseCalculadaX4]
  constructor <;> (repeat' split) <;> (unfold Cents at *; omega)

/-- The two readings of n.º 7 differ: for a remuneration of 1,6 RMMG the gross reading gives a base of 79 % × 1,6 = 1,264 RMMG, the other reading floors it at 1 RMMG. -/
theorem leitura13_7_difere :
    contribAssociado (.remuneracao 160000) 100000 = baseCalculadaX4 (.remuneracao 160000) * 3500 ∧
    baseAssociadoLeituraB (.remuneracao 160000) 100000 = 100000 * 10000 := by decide

/-- Conditions for transitional enrolment as family member. -/
structure CondicaoTransitoria where
  idade : Nat
  doencaCronicaIsenta : Bool
  incapacidadePermanente : Bool

/-- Source: DL 167/2005 [corpo] art. 18 n.º 3 (vigor 2007-01-01). Family members of ADME/ADMA/ADMFA have a right to enrol in ADM if, at entry into force, they are over 65, have a chronic disease exempting from user charges, or are permanently incapacitated. -/
def direitoInscricaoFamiliar (inscritoSubsistemaExtinto : Bool) (c : CondicaoTransitoria) : Bool :=
  inscritoSubsistemaExtinto && (c.idade > 65 || c.doencaCronicaIsenta || c.incapacidadePermanente)

/-- Source: DL 167/2005 [corpo] art. 18 n.ºs 1-2 (vigor 2007-01-01). Holders of the extinct subsystems are enrolled automatically; family members must apply. -/
def inscricaoAutomatica (titular : Bool) : Bool := titular

/-- Source: DL 167/2005 [corpo] art. 18 n.º 4 (vigor 2007-01-01). Existing agreements lapse unless confirmed or renegotiated within one year of the entry into force of the art. 11 n.º 2 portaria. -/
def acordoCaduca (vigorPortaria hoje : Date) (confirmadoOuRenegociado : Bool) : Bool :=
  !confirmadoOuRenegociado && addMonths vigorPortaria 12 < hoje

/-! ## DL 62/2008 arts. 4, 7, 14 -/

/-- Unit of a migration limit. -/
inductive Unidade | mgPorKg | mgPorDm2
  deriving DecidableEq, Repr

/-- Object description relevant to the unit. -/
structure Objeto where
  /-- Fillable container (or comparable), with capacity in ml. -/
  capacidadeMl : Option Nat
  /-- Cannot be filled, or the surface/food ratio cannot be estimated. -/
  naoEnchivelOuRelacaoImpraticavel : Bool
  /-- Intended for / in contact with food for infants and young children. -/
  lactentes : Bool

/-- Source: DL 62/2008 [decreto] art. 4 n.ºs 2-3, art. 14 n.ºs 2, 4 (vigor 1900-01-01). Limits are expressed per dm² for containers under 500 ml or over 10 l and for unfillable objects, never for infant food materials. -/
def unidadeLimite (o : Objeto) : Unidade :=
  if o.lactentes then .mgPorKg
  else if o.naoEnchivelOuRelacaoImpraticavel then .mgPorDm2
  else match o.capacidadeMl with
    | some c => if c < 500 || c > 10000 then .mgPorDm2 else .mgPorKg
    | none => .mgPorKg

/-- Source: DL 62/2008 [decreto] art. 4 n.ºs 1-3 (vigor 1900-01-01). Global migration limit: 60 mg/kg, or 10 mg/dm² in the n.º 2 cases; always 60 mg/kg for infant food. -/
def limiteMigracaoGlobal (o : Objeto) : Nat × Unidade :=
  match unidadeLimite o with
  | .mgPorKg => (60, .mgPorKg)
  | .mgPorDm2 => (10, .mgPorDm2)

/-- Source: DL 62/2008 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Conventional conversion factor mg/kg → mg/dm². -/
def fatorConversao : Nat := 6

/-- Source: DL 62/2008 [decreto] art. 14 n.ºs 1-4 (vigor 1900-01-01). Specific migration limit for an annex value in mg/kg, as a rational (numerator, denominator) in the applicable unit. -/
def limiteMigracaoEspecifica (o : Objeto) (lmeMgKg : Nat) : (Nat × Nat) × Unidade :=
  match unidadeLimite o with
  | .mgPorKg => ((lmeMgKg, 1), .mgPorKg)
  | .mgPorDm2 => ((lmeMgKg, fatorConversao), .mgPorDm2)

/-- Art. 4's 10 mg/dm² is exactly art. 14's conversion of 60 mg/kg. -/
theorem migracao_global_coerente (o : Objeto) :
    (limiteMigracaoGlobal o).1 * (limiteMigracaoEspecifica o 60).1.2 = 60 ∧
    (limiteMigracaoGlobal o).2 = (limiteMigracaoEspecifica o 60).2 := by
  unfold limiteMigracaoGlobal limiteMigracaoEspecifica
  cases unidadeLimite o <;> decide

theorem lactentes_sempre_mgkg (o : Objeto) (h : o.lactentes = true) :
    limiteMigracaoGlobal o = (60, .mgPorKg) := by
  simp [limiteMigracaoGlobal, unidadeLimite, h]

/-- Source: DL 62/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Additive eligible for the provisional list: authorised in a member state by 2006-12-31 and evaluation requirements submitted by that date. -/
def elegivelListaProvisoria (autorizacao submissao : Date) : Bool :=
  autorizacao ≤ (⟨2006, 12, 31⟩ : Date) && submissao ≤ (⟨2006, 12, 31⟩ : Date)

/-- Source: DL 62/2008 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Removal from the provisional list: included in the Community list, refused inclusion, or requested information not supplied within the Authority's deadline. -/
def retiradoListaProvisoria (incluidoListaComunitaria decisaoNaoInclusao : Bool)
    (pedidoInfo : Option (Date × Option Date)) : Bool :=
  incluidoListaComunitaria || decisaoNaoInclusao ||
    match pedidoInfo with
    | some (prazo, some entrega) => prazo < entrega
    | some (_, none) => true
    | none => false

/-- Source: DL 62/2008 [decreto] art. 7 n.ºs 2-3 (vigor 1900-01-01). An additive may be used if on the art. 6 n.º 1 list (including later additions after EFSA evaluation) or on the provisional list and not removed. -/
def aditivoUtilizavel (naListaArt6 naListaProvisoria retirado : Bool) : Bool :=
  naListaArt6 || (naListaProvisoria && !retirado)

/-! ## DL 2/2008 art. 15 -/

/-- Source: DL 2/2008 [corpo] art. 15 a) (vigor 1900-01-01). The monitoring committee gives its opinion on selection criteria within four months of the PDR approval decision. -/
def limiteParecerCriterios (aprovacaoPDR : Date) : Date := addMonths aprovacaoPDR 4

end Law.Acts.Varios.P1840
