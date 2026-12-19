import Law.Common

/-!
# Portaria n.º 43-A/2022 (Regulamento das Agendas Mobilizadoras / Verdes para a Inovação Empresarial, PRR), batch 007

## Articles formalized (all in the [anexo], the Regulamento)
* art. 2: the quantitative tests of «empresa em dificuldade» (g) i)-iv)), «início dos trabalhos» as the earlier of
  construction start and first firm/irreversible commitment, land purchase and preparatory work excluded (h)), the
  PME / não PME split (i), j)) and the TRL 1-9 scale (k)).
* art. 7: the beneficiary eligibility criteria (n.º 1 a)-n)), the consortium contract (n.º 2) and the anexo II
  information for art. 1 n.º 3 projects (n.º 3).
* art. 8: general project criteria (incl. start of works strictly after the aid request / manifestation of interest),
  the typology-specific criteria (50 M€ / 20 M€ indicative minimum investment, consortium composition, the
  2026-12-31 financial completion and 2026-06-30 results deadlines), the consortium criteria of n.º 3 and the
  strategic-equipment categories of n.º 4.
* art. 9: the eligible expense categories, the aid framework for business entities (n.º 2, read with art. 21), real
  costs vs simplified costs (n.º 4) and the n.º 5 conditions (incl. the 5-year / 3-year PME retention of n.º 5 c) vi)).
* art. 10: the non-eligible expenses, including the cash-payment exception (most frequent means and unit amount
  below 250 €).
* art. 11: the support ceiling (EU maximum intensity for companies, up to 100 % for non-business entities outside
  State-aid rules) and the non-cumulation rule.
* art. 14: the 40 / 5 / 20 working-day deadlines and the lapse of the approval decision.
* art. 18: the retention periods (5 years, 3 for PME, or a longer EU period), the 30-day repayment, proportional
  recovery (o)), the 6-month start deadline (p)) and the completion deadlines (q)).
* art. 21: the aid frameworks and the de minimis ceiling (200 000 € / 100 000 € for road freight for hire or reward,
  over three financial years per single undertaking), exceedable only with an approved individual notification.

## Modelling choices and readings
* Money in cents; rates in milli-percent. Judgment facts ("meios necessários", "viabilidade", "fundamentação",
  "motivo justificado", acceptance by IAPMEI) are `Bool` inputs.
* Working-day counts (art. 14) are inputs: the Regulamento does not define the calendar of working days.
* art. 2 g) iv): "nos dois últimos anos" is read as both years; the debt/equity ratio "superior a 7,5" is only tested
  for positive equity, the interest-cover ratio "inferior a 1,0" only for positive interest charges (a ratio with a
  zero or negative denominator is not defined by the text). "EBTIDA" is a typo for EBITDA.
* art. 2 g) i): "dedução das perdas acumuladas das reservas ... montante cumulado negativo que excede metade do
  capital social subscrito" is `2 × (losses − reserves) > capital`; `testI_iff` shows reserves shield the capital.
* art. 7 n.º 1 l): "por si ou pelo seu cônjuge ... ou pelos seus ascendentes e descendentes" is read per holder (A)
  or summed over the family (B); `holding_readings_differ` (B is stricter: `holding_A_imp_B`).
* art. 8 n.º 1 b): "após" is strict: a commitment on the request date itself disqualifies. The request date is the
  manifestation-of-interest date for consortium entities, the application date otherwise (an input).
* art. 8 n.º 2: the investment minimum is "indicativo": modelled as binding unless a departure is accepted (input);
  "preferencialmente, um mínimo de 10 entidades" and "preferencialmente ... utilizador final" (n.º 3 d) iii)) are
  preferences, computed separately and not eligibility conditions.
* art. 8 n.º 2 a) ii) and n.º 3 c) both require an NPME in a pacto, with waivers worded differently ("casos
  excecionais e mediante fundamentação" / "devidamente fundamentados e aceites em sede de avaliação"); both are
  required, so the waiver needs justification and acceptance in evaluation.
* art. 18 o): recovery is `paid × unfulfilled / period` (months), floored to the cent (the text does not round).
* art. 18 p): "seis meses" is added as calendar months, the day clamped to the month's length.
* art. 18 f): "30 dias" carries no "úteis" (unlike art. 14); the count is an input in the same unit.

## Notes (not findings)
* art. 8 n.º 2 a) iii), b) ii) and art. 18 q): results are due by 2026-06-30, six months before the 2026-12-31
  financial completion (`results_due_before_financial_completion`): unusual order, but coherent.
* art. 18 n): "Nos prazos previstos na alínea l)": l) gives a duration but no start; m) counts from project
  conclusion. The model takes the conclusion date for both (input `start`).
* art. 18 l) requires authorisation of the "beneficiário intermediário", n) of the IAPMEI; the IAPMEI is the
  contracting entity in a) and is read as that intermediary.
* art. 9 n.º 5 c) iv) repeats n.º 5 a)-b) (market conditions, unrelated third parties): redundancy.
* art. 2 l) iii)-v): the DB text splits one sentence into three items ("O controlo é adquirido pelas pessoas ...:"
  then iv), v)); a DB/drafting artefact. The definition carries no decidable test and is not modelled.
* art. 14 n.º 4-5: no consequence of an IAPMEI deadline overrun is stated; only the candidate's 20-day term lapses.

## Left out
art. 2 a)-f), l), m) (qualitative definitions); the content of anexos I and II and of EU acts (RGIC, Reg. 1407/2013,
the Temporary Crisis and Transition Framework) beyond the numbers the articles themselves state.

Findings: none.
-/

namespace Law.Acts.Portaria_43_A_2022.P007
open Law

/-! ## Art. 2: definitions -/

/-- Liability regime of the company, for art. 2 g) i)-ii). -/
inductive Liability
  | limited             -- empresa de responsabilidade limitada
  | unlimitedPartners   -- pelo menos alguns sócios com responsabilidade ilimitada
  | other
  deriving DecidableEq, Repr

/-- Accounting figures of one financial year, for art. 2 g) iv). -/
structure YearRatios where
  bookDebt : Cents
  equity : Cents
  ebitda : Cents
  interest : Cents
  deriving Repr

structure DifficultyFacts where
  liability : Liability
  subscribedCapital : Cents
  /-- reserves and all other elements generally counted as own funds -/
  reserves : Cents
  accumulatedLosses : Cents
  /-- capital, as in the accounts, that disappeared through accumulated losses (ii)) -/
  capitalLost : Cents
  /-- iii): subject to collective insolvency proceedings, or meets the criteria to be placed in them -/
  insolvency : Bool
  isPME : Bool
  lastYear : YearRatios
  yearBefore : YearRatios

/-- Source: Portaria 43-A/2022 [anexo] art. 2 g) i) (vigor 2024-03-21). Limited company: losses deducted from
reserves leave a negative amount exceeding half of the subscribed capital. -/
def testI (f : DifficultyFacts) : Bool :=
  f.liability = .limited && decide (2 * (f.accumulatedLosses - f.reserves) > f.subscribedCapital)

/-- Source: Portaria 43-A/2022 [anexo] art. 2 g) ii) (vigor 2024-03-21). Some partners with unlimited liability:
more than half of the capital disappeared through accumulated losses. -/
def testII (f : DifficultyFacts) : Bool :=
  f.liability = .unlimitedPartners && decide (2 * f.capitalLost > f.subscribedCapital)

/-- Source: Portaria 43-A/2022 [anexo] art. 2 g) iv) (vigor 2024-03-21). One year: debt/equity > 7,5 and
EBITDA interest cover < 1,0 (ratios with non-positive denominators are not tested). -/
def badYear (r : YearRatios) : Bool :=
  decide (r.equity > 0 ∧ 10 * r.bookDebt > 75 * r.equity) && decide (r.interest > 0 ∧ r.ebitda < r.interest)

/-- Source: Portaria 43-A/2022 [anexo] art. 2 g) (vigor 2024-03-21). «Empresa em dificuldade»: at least one of
i)-iv); iv) only for non-PME and in both of the last two years. -/
def inDifficulty (f : DifficultyFacts) : Bool :=
  testI f || testII f || f.insolvency || (!f.isPME && badYear f.lastYear && badYear f.yearBefore)

/-- i) is "losses exceed reserves plus half the capital": reserves absorb losses before the capital test bites. -/
theorem testI_iff (f : DifficultyFacts) (h : f.liability = .limited) :
    testI f = true ↔ 2 * f.accumulatedLosses > 2 * f.reserves + f.subscribedCapital := by
  simp only [testI, h, decide_true, Bool.true_and, decide_eq_true_eq]
  unfold Cents at *; omega

/-- iv) never makes a PME an «empresa em dificuldade», whatever its ratios. -/
theorem pme_ratios_irrelevant (f : DifficultyFacts) (hp : f.isPME = true) (r1 r2 : YearRatios) :
    inDifficulty { f with lastYear := r1, yearBefore := r2 } = inDifficulty f := by
  simp [inDifficulty, testI, testII, hp]

structure WorksFacts where
  constructionStart : Option Date
  /-- first firm order of equipment or any other commitment making the investment irreversible -/
  firstFirmCommitment : Option Date
  /-- not counted (art. 2 h), second sentence) -/
  landPurchase : Option Date
  /-- licences, feasibility studies: not counted -/
  preparatoryWorks : Option Date

def earlier : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => some (if a ≤ b then a else b)

/-- Source: Portaria 43-A/2022 [anexo] art. 2 h) (vigor 2024-03-21). «Início dos trabalhos»: the earlier of
construction start and first firm commitment; land purchase and preparatory works are ignored. -/
def startOfWorks (w : WorksFacts) : Option Date :=
  earlier w.constructionStart w.firstFirmCommitment

/-- Source: Portaria 43-A/2022 [anexo] art. 2 i) (vigor 2024-03-21). PME per Recommendation 2003/361/CE, with the
IAPMEI electronic certification; j) everything else is «não PME». -/
def isPME (meetsRecommendation hasIAPMEICertification : Bool) : Bool :=
  meetsRecommendation && hasIAPMEICertification

/-- Source: Portaria 43-A/2022 [anexo] art. 2 k) (vigor 2024-03-21). The TRL scale, levels 1 to 9. -/
def trlLabel : Nat → Option String
  | 1 => some "Princípios básicos observados"
  | 2 => some "Formulação do conceito tecnológico"
  | 3 => some "Prova de conceito experimental"
  | 4 => some "Validação da tecnologia em laboratório"
  | 5 => some "Validação de tecnologia em ambiente relevante (semi-industrial)"
  | 6 => some "Demonstração da tecnologia em ambiente relevante (semi-industrial)"
  | 7 => some "Demonstração do protótipo do sistema em ambiente operacional"
  | 8 => some "Sistema completo e qualificado"
  | 9 => some "Sistema aprovado em ambiente de produção de série"
  | _ => none

/-! ## Art. 7: beneficiary eligibility -/

/-- A company that failed to comply with a notice to return support from European funds, and the highest stakes
ever held in it (milli-percent) by the applicant and by each family member covered by l). -/
structure DefaultingHolding where
  ownStake : Rate
  familyStakes : List Rate

/-- Reading A of art. 7 n.º 1 l): some single holder (applicant or one relative) above 50 %. -/
def holdingBarsA (h : DefaultingHolding) : Bool :=
  decide (h.ownStake > 50000) || h.familyStakes.any (fun s => decide (s > 50000))

/-- Reading B of art. 7 n.º 1 l): the stakes of applicant and relatives summed above 50 %. -/
def holdingBarsB (h : DefaultingHolding) : Bool :=
  decide (h.ownStake + h.familyStakes.foldr (· + ·) 0 > 50000)

structure BeneficiaryFacts where
  legallyConstituted : Bool
  /-- b) verified up to the signature of the termo de aceitação -/
  taxAndSocialSecurityRegularAtSignature : Bool
  repaymentsRegular : Bool
  /-- d) incl. applicable EU and national environmental law -/
  mayLegallyOperate : Bool
  hasMeans : Bool
  organisedAccounts : Bool
  financingCapacity : Bool
  establishmentInNUTSII : Bool
  inDifficulty : Bool
  /-- i) exception: the difficulty resulted from COVID-19, conditions of Reg. (UE) 2020/972 met -/
  difficultyFromCovid : Bool
  pendingRecoveryOrder : Bool
  stateAidCompliant : Bool
  defaultingHoldings : List DefaultingHolding
  /-- m) the same investments in another application still under decision or approved -/
  sameInvestmentsElsewhere : Bool
  withdrewOtherApplication : Bool
  selectedInCallForIdeas : Bool
  /-- n.º 2: consortium contract signed, with leader and joint responsibility -/
  consortiumContract : Bool
  art1n3Project : Bool
  /-- n.º 3: anexo II information of the Temporary Crisis and Transition Framework supplied -/
  annexIIInfo : Bool

/-- Source: Portaria 43-A/2022 [anexo] art. 7 n.º 1 (vigor 2024-03-21). All criteria a)-n), with the COVID
exception to i) and the withdrawal exception to m); l) taken in reading `bars`. -/
def beneficiaryCriteria (bars : DefaultingHolding → Bool) (b : BeneficiaryFacts) : Bool :=
  b.legallyConstituted && b.taxAndSocialSecurityRegularAtSignature && b.repaymentsRegular &&
  b.mayLegallyOperate && b.hasMeans && b.organisedAccounts && b.financingCapacity &&
  b.establishmentInNUTSII && (!b.inDifficulty || b.difficultyFromCovid) && !b.pendingRecoveryOrder &&
  b.stateAidCompliant && !(b.defaultingHoldings.any bars) &&
  (!b.sameInvestmentsElsewhere || b.withdrewOtherApplication) && b.selectedInCallForIdeas

/-- Source: Portaria 43-A/2022 [anexo] art. 7 n.º 2 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo] art. 7
n.º 3 (vigor 2024-03-21). Beneficiary eligible: n.º 1, consortium contract, and anexo II info for art. 1 n.º 3. -/
def beneficiaryEligible (bars : DefaultingHolding → Bool) (b : BeneficiaryFacts) : Bool :=
  beneficiaryCriteria bars b && b.consortiumContract && (!b.art1n3Project || b.annexIIInfo)

theorem foldr_nonneg (l : List Rate) (h : ∀ s ∈ l, 0 ≤ s) : 0 ≤ l.foldr (· + ·) 0 := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.foldr_cons]
    have ha := h a (by simp)
    have := ih (fun s hs => h s (by simp [hs]))
    unfold Rate at *; omega

theorem le_foldr (l : List Rate) (h : ∀ s ∈ l, 0 ≤ s) (s : Rate) (hs : s ∈ l) :
    s ≤ l.foldr (· + ·) 0 := by
  induction l with
  | nil => simp at hs
  | cons a t ih =>
    simp only [List.foldr_cons]
    have hnn := foldr_nonneg t (fun x hx => h x (by simp [hx]))
    rcases List.mem_cons.mp hs with rfl | ht
    · unfold Rate at *; omega
    · have := ih (fun x hx => h x (by simp [hx])) ht
      have ha := h a (by simp)
      unfold Rate at *; omega

/-- With non-negative stakes, reading B bars everyone reading A bars. -/
theorem holding_A_imp_B (h : DefaultingHolding) (hn : 0 ≤ h.ownStake) (hf : ∀ s ∈ h.familyStakes, 0 ≤ s) :
    holdingBarsA h = true → holdingBarsB h = true := by
  simp only [holdingBarsA, holdingBarsB, Bool.or_eq_true, decide_eq_true_eq, List.any_eq_true]
  have hnn := foldr_nonneg h.familyStakes hf
  rintro (h1 | ⟨s, hs, h2⟩)
  · unfold Rate at *; omega
  · have := le_foldr h.familyStakes hf s hs
    unfold Rate at *; omega

/-- 30 % held by the applicant and 30 % by the spouse: barred only on the summed reading. -/
theorem holding_readings_differ :
    holdingBarsA ⟨30000, [30000]⟩ = false ∧ holdingBarsB ⟨30000, [30000]⟩ = true := by decide

/-! ## Art. 8: project eligibility -/

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 a) iii) (vigor 2025-08-09). Financial completion deadline,
also b) ii). -/
def financialCompletionDeadline : Date := ⟨2026, 12, 31⟩

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 a) iii) (vigor 2025-08-09). Results deadline, also b) ii). -/
def resultsDeadline : Date := ⟨2026, 6, 30⟩

theorem results_due_before_financial_completion : resultsDeadline < financialCompletionDeadline := by decide

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 1 b) (vigor 2025-08-09). Start of works (art. 2 h)) strictly
after the aid request date (manifestation of interest for consortium entities); no start yet is fine. -/
def startAfterRequest (w : WorksFacts) (requestDate : Date) : Bool :=
  match startOfWorks w with
  | none => true
  | some s => decide (requestDate < s)

inductive Typology
  | innovationPact        -- pactos de inovação
  | mobilisingProject     -- projetos mobilizadores de agendas de inovação
  deriving DecidableEq, Repr

/-- Art. 8 n.º 4 categories of strategic equipment for art. 1 n.º 3 projects. -/
inductive StrategicCategory
  | netZeroEquipment      -- batteries, solar panels, wind turbines, heat pumps, electrolysers, CCUS
  | essentialComponents   -- components designed and used mainly as direct inputs for a)
  | criticalRawMaterials  -- production or recovery of related critical raw materials for a), b)
  deriving DecidableEq, Repr

structure ProjectFacts where
  typology : Typology
  fitsCallObjectives : Bool
  works : WorksFacts
  requestDate : Date
  economicallyViable : Bool
  /-- d) no activity on the excluded list of anexo II -/
  dnshCompliant : Bool
  completeFile : Bool
  favourableSelection : Bool
  legalCompliance : Bool
  selectedInCallForIdeas : Bool
  totalInvestment : Cents
  /-- departure from the indicative minimum investment accepted -/
  minimumDepartureAccepted : Bool
  numEntities : Nat
  hasCompanies : Bool
  hasENESII : Bool
  hasNPME : Bool
  npmeWaiverJustified : Bool
  npmeWaiverAcceptedInEvaluation : Bool
  financialCompletion : Date
  resultsDate : Date
  leaderIsCompany : Bool
  businessInvestment : Cents
  /-- n.º 3 b): non-majority weight approved by IAPMEI on reprogramming, duly justified -/
  nonMajorityApprovedOnReprogramming : Bool
  hasRDCapacity : Bool
  hasTechnologyTaker : Bool
  hasEndUser : Bool
  art1n3Project : Bool
  strategicCategory : Option StrategicCategory

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 1 (vigor 2025-08-09). General criteria a)-h). -/
def generalCriteria (p : ProjectFacts) : Bool :=
  p.fitsCallObjectives && startAfterRequest p.works p.requestDate && p.economicallyViable && p.dnshCompliant &&
  p.completeFile && p.favourableSelection && p.legalCompliance && p.selectedInCallForIdeas

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 a) i) (vigor 2025-08-09). Source: Portaria 43-A/2022 [anexo]
art. 8 n.º 2 b) i) (vigor 2025-08-09). Indicative minimum investment: 50 M€ (pacto) / 20 M€ (mobilizador). -/
def minimumInvestment : Typology → Cents
  | .innovationPact => 5000000000
  | .mobilisingProject => 2000000000

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 a) ii) (vigor 2025-08-09). Source: Portaria 43-A/2022 [anexo]
art. 8 n.º 3 c) (vigor 2025-08-09). Pacto: companies and ENESII required; an NPME unless the waiver is justified
and accepted in evaluation (both wordings). -/
def pactComposition (p : ProjectFacts) : Bool :=
  p.hasCompanies && p.hasENESII && (p.hasNPME || (p.npmeWaiverJustified && p.npmeWaiverAcceptedInEvaluation))

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 (vigor 2025-08-09). Typology-specific criteria, with the
completion (2026-12-31) and results (2026-06-30) deadlines common to both typologies. -/
def specificCriteria (p : ProjectFacts) : Bool :=
  (decide (p.totalInvestment ≥ minimumInvestment p.typology) || p.minimumDepartureAccepted) &&
  (p.typology != .innovationPact || pactComposition p) &&
  decide (p.financialCompletion ≤ financialCompletionDeadline) && decide (p.resultsDate ≤ resultsDeadline)

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 2 a) ii) (vigor 2025-08-09). Preference only: at least 10
entities in a pacto; n.º 3 d) iii) end user. Not an eligibility condition. -/
def preferredComposition (p : ProjectFacts) : Bool :=
  (p.typology != .innovationPact || decide (p.numEntities ≥ 10)) && p.hasEndUser

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 3 (vigor 2025-08-09). Company leader; business entities hold a
majority (> 50 %) of the investment unless approved otherwise on reprogramming; completeness (R&D capacity,
technology taker). c) is in `pactComposition`. -/
def consortiumCriteria (p : ProjectFacts) : Bool :=
  p.leaderIsCompany && (decide (2 * p.businessInvestment > p.totalInvestment) || p.nonMajorityApprovedOnReprogramming)
  && p.hasRDCapacity && p.hasTechnologyTaker

/-- Source: Portaria 43-A/2022 [anexo] art. 8 n.º 4 (vigor 2025-08-09). Art. 1 n.º 3 projects must fall in one of
the strategic-equipment categories a)-c). -/
def strategicFit (p : ProjectFacts) : Bool :=
  !p.art1n3Project || p.strategicCategory.isSome

def projectEligible (p : ProjectFacts) : Bool :=
  generalCriteria p && specificCriteria p && consortiumCriteria p && strategicFit p

/-- A firm commitment on the aid-request date itself already disqualifies ("após" is strict). -/
theorem commitment_on_request_day_disqualifies (d : Date) (w : WorksFacts)
    (hc : w.constructionStart = none) (hf : w.firstFirmCommitment = some d) :
    startAfterRequest w d = false := by
  simp only [startAfterRequest, startOfWorks, earlier, hc, hf, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-- Exactly half of the investment by business entities is not a majority. -/
theorem half_business_investment_fails (p : ProjectFacts) (h : 2 * p.businessInvestment = p.totalInvestment)
    (hr : p.nonMajorityApprovedOnReprogramming = false) : consortiumCriteria p = false := by
  simp [consortiumCriteria, hr, h]

/-! ## Arts. 9-10: eligible and non-eligible expenses -/

inductive ExpenseCategory
  | tangibleAssets | intangibleAssets | depreciation | technicalStaff | training | externalServices
  | indirectCosts | otherInvestment
  deriving DecidableEq, Repr

structure ExpenseFacts where
  category : Option ExpenseCategory
  directlyRelated : Bool
  /-- h) "desde que relevantes para as agendas" -/
  relevantForAgenda : Bool
  marketConditions : Bool
  capableSupplier : Bool
  fromUnrelatedThirdParty : Bool
  /-- n.º 4: paid invoices or equivalent probative documents -/
  realCostsDocumented : Bool
  simplifiedCostsInCall : Bool
  art1n3Project : Bool
  isPME : Bool
  /-- n.º 5 c) i)-iii), v) for intangibles of art. 1 n.º 3 projects -/
  staysInZone : Bool
  mainlyUsedInPlant : Bool
  amortisable : Bool
  inBeneficiaryAssets : Bool
  retentionYears : Nat
  -- art. 10
  normalOperatingCost : Bool
  fromConcessionOrLegalObligation : Bool
  paidInCash : Bool
  cashMostFrequentMeans : Bool
  unitAmount : Cents
  percentageFeeIntermediary : Bool
  secondHand : Bool
  isVAT : Bool
  transportEquipment : Bool
  financialCharges : Bool
  workingCapital : Bool

/-- Source: Portaria 43-A/2022 [anexo] art. 9 n.º 5 c) vi) (vigor 2024-03-21). Minimum retention of intangibles
in art. 1 n.º 3 projects: 5 years, 3 for PME. -/
def intangibleRetentionYears (pme : Bool) : Nat := if pme then 3 else 5

/-- Source: Portaria 43-A/2022 [anexo] art. 9 n.º 1 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo] art. 9
n.º 4 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo] art. 9 n.º 5 (vigor 2024-03-21). Positive
eligibility: a listed category, directly related, real costs (or simplified costs in the call), market conditions,
unrelated sellers for intangibles, and the cumulative c) conditions for art. 1 n.º 3 intangibles. -/
def art9Eligible (e : ExpenseFacts) : Bool :=
  match e.category with
  | none => false
  | some c =>
    e.directlyRelated && (c != .otherInvestment || e.relevantForAgenda) &&
    (e.realCostsDocumented || e.simplifiedCostsInCall) && e.marketConditions && e.capableSupplier &&
    (c != .intangibleAssets || e.fromUnrelatedThirdParty) &&
    (c != .intangibleAssets || !e.art1n3Project ||
      (e.staysInZone && e.mainlyUsedInPlant && e.amortisable && e.inBeneficiaryAssets &&
       decide (e.retentionYears ≥ intangibleRetentionYears e.isPME)))

/-- Source: Portaria 43-A/2022 [anexo] art. 10 c) (vigor 1900-01-01). Cash payments are excluded unless cash is
the most frequent means for such expenses and the unit amount is below 250 €. -/
def cashExcluded (e : ExpenseFacts) : Bool :=
  e.paidInCash && !(e.cashMostFrequentMeans && decide (e.unitAmount < 25000))

/-- Source: Portaria 43-A/2022 [anexo] art. 10 (vigor 1900-01-01). The non-eligible expenses a)-i). -/
def art10Excluded (e : ExpenseFacts) : Bool :=
  e.normalOperatingCost || e.fromConcessionOrLegalObligation || cashExcluded e || e.percentageFeeIntermediary ||
  e.secondHand || e.isVAT || e.transportEquipment || e.financialCharges || e.workingCapital

def expenseEligible (e : ExpenseFacts) : Bool := art9Eligible e && !art10Excluded e

/-- A cash payment of 250 € or more is never eligible, however usual cash is. -/
theorem cash_250_or_more_ineligible (e : ExpenseFacts) (hc : e.paidInCash = true) (h : e.unitAmount ≥ 25000) :
    expenseEligible e = false := by
  have : decide (e.unitAmount < 25000) = false := by
    simp only [decide_eq_false_iff_not]; unfold Cents at *; omega
  simp [expenseEligible, art10Excluded, cashExcluded, hc, this]

/-- State-aid framework of a cost (arts. 9 n.º 2 and 21). -/
inductive AidFramework
  | rgic            -- Regulamento Geral de Isenção por Categoria
  | crisisFramework -- Quadro temporário de crise e transição (2023/C 101/03)
  | deMinimis       -- Regulamento (UE) n.º 1407/2013
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 43-A/2022 [anexo] art. 9 n.º 2 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo] art. 21
n.º 1 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo] art. 21 n.º 2 (vigor 2024-03-21). Framework for a
business entity's cost: crisis framework for (in)tangible assets of art. 1 n.º 3 projects, else RGIC when a
category fits, else de minimis when relevant to the Agenda. -/
def frameworkFor (art1n3AssetCost fitsRGICCategory relevantForAgenda : Bool) : AidFramework :=
  if art1n3AssetCost then .crisisFramework
  else if fitsRGICCategory then .rgic
  else if relevantForAgenda then .deMinimis
  else .none

/-! ## Art. 11: support ceiling -/

/-- Source: Portaria 43-A/2022 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Source: Portaria 43-A/2022 [anexo]
art. 11 n.º 2 (vigor 1900-01-01). Maximum intensity: the EU State-aid maximum (parameter) for companies and
State-aid-covered entities; up to 100 % for non-business entities outside State-aid rules. -/
def maxIntensity (isCompany coveredByStateAid : Bool) (euMax : Rate) : Rate :=
  if isCompany || coveredByStateAid then euMax else 100000

/-- Source: Portaria 43-A/2022 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Source: Portaria 43-A/2022 [anexo]
art. 11 n.º 3 (vigor 1900-01-01). Support (units of 10⁻⁵ cent) admissible: at most the intensity ceiling, and no
other investment aid on the same expenses (the form, preferably non-repayable, is left to the call). -/
def supportAdmissible (isCompany coveredByStateAid : Bool) (euMax : Rate) (eligible : Cents) (support : Int)
    (otherInvestmentAidSameExpenses : Bool) : Bool :=
  decide (support ≤ scaled eligible (maxIntensity isCompany coveredByStateAid euMax)) &&
  !otherInvestmentAidSameExpenses

/-- If the EU maximum does not exceed 100 %, no admissible support exceeds the eligible expense. -/
theorem support_le_expense (c s : Bool) (euMax : Rate) (heu : euMax ≤ 100000) (e : Cents) (he : 0 ≤ e)
    (sup : Int) (o : Bool) (h : supportAdmissible c s euMax e sup o = true) : sup ≤ scaled e 100000 := by
  simp only [supportAdmissible, Bool.and_eq_true, decide_eq_true_eq] at h
  have h1 := h.1
  unfold maxIntensity scaled at *
  have hm : (if (c || s) = true then euMax else 100000) ≤ 100000 := by
    unfold Rate at *; split <;> omega
  exact Int.le_trans h1 (Int.mul_le_mul_of_nonneg_left hm he)

/-! ## Art. 14: decision deadlines -/

structure DecisionTimeline where
  /-- working days from the submission deadline in the call to the decision -/
  wdToDecision : Nat
  /-- working days from decision to notification -/
  wdToNotification : Nat
  /-- working days from notification to signature of the termo de aceitação; `none` = never signed -/
  wdToSignature : Option Nat
  justifiedNotImputable : Bool

/-- Source: Portaria 43-A/2022 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Source: Portaria 43-A/2022 [anexo]
art. 14 n.º 5 (vigor 1900-01-01). IAPMEI decides within 40 working days of the submission deadline and notifies
within 5 working days of the decision. -/
def iapmeiTimely (t : DecisionTimeline) : Bool :=
  decide (t.wdToDecision ≤ 40) && decide (t.wdToNotification ≤ 5)

/-- Source: Portaria 43-A/2022 [anexo] art. 14 n.º 6 (vigor 1900-01-01). The approval lapses if the termo de
aceitação is not signed within 20 working days of notification, unless a justified reason not imputable to the
candidate. -/
def approvalLapses (t : DecisionTimeline) : Bool :=
  !t.justifiedNotImputable &&
    match t.wdToSignature with
    | none => true
    | some n => decide (n > 20)

/-- On the timely path, signature comes at most 65 working days after the submission deadline. -/
theorem timely_path_bound (t : DecisionTimeline) (n : Nat) (h1 : iapmeiTimely t = true)
    (hs : t.wdToSignature = some n) (hl : approvalLapses t = false) (hj : t.justifiedNotImputable = false) :
    t.wdToDecision + t.wdToNotification + n ≤ 65 := by
  simp [iapmeiTimely] at h1
  simp [approvalLapses, hs, hj] at hl
  omega

/-! ## Art. 18: obligations of the final beneficiaries -/

/-- Source: Portaria 43-A/2022 [anexo] art. 18 l) (vigor 2025-08-09). Source: Portaria 43-A/2022 [anexo] art. 18
m) (vigor 2025-08-09). Retention period in years: 5, or 3 for PME investments, unless EU law or State-aid rules
fix a longer one. -/
def retentionPeriod (pme : Bool) (euPeriod : Option Nat) : Nat :=
  let base := if pme then 3 else 5
  match euPeriod with
  | some p => max base p
  | none => base

/-- Source: Portaria 43-A/2022 [anexo] art. 18 n) (vigor 2025-08-09). Source: Portaria 43-A/2022 [anexo] art. 18
m) (vigor 2025-08-09). Breach: during the retention period from project conclusion `start`, cessation/relocation,
an undue ownership change or a substantial alteration without prior IAPMEI authorisation. -/
def retentionBreach (pme : Bool) (euPeriod : Option Nat) (start event : Date) (prohibitedChange authorised : Bool) :
    Bool :=
  prohibitedChange && !authorised && decide (start ≤ event) &&
    decide (event < { start with y := start.y + retentionPeriod pme euPeriod })

/-- Source: Portaria 43-A/2022 [anexo] art. 18 o) (vigor 2025-08-09). Recovery proportional to the period (in
months) for which the obligations were not met, floored to the cent. -/
def proportionalRecovery (paid : Cents) (unfulfilledMonths periodMonths : Nat) : Cents :=
  if periodMonths = 0 then 0 else paid * (min unfulfilledMonths periodMonths : Nat) / (periodMonths : Nat)

theorem recovery_le_paid (paid : Cents) (hp : 0 ≤ paid) (u p : Nat) : proportionalRecovery paid u p ≤ paid := by
  unfold proportionalRecovery
  split
  · exact hp
  · have hpos : (0 : Int) < (p : Int) := by omega
    have hm : ((min u p : Nat) : Int) ≤ (p : Int) := by omega
    have h1 : paid * ((min u p : Nat) : Int) ≤ paid * (p : Int) := Int.mul_le_mul_of_nonneg_left hm hp
    have h2 := Int.ediv_le_ediv hpos h1
    rw [Int.mul_ediv_cancel _ (by omega)] at h2
    exact h2

/-- Source: Portaria 43-A/2022 [anexo] art. 18 f) (vigor 2025-08-09). Undue amounts and sanctions are repaid within
30 days of the IAPMEI notification. -/
def repaymentTimely (daysAfterNotification : Nat) : Bool := decide (daysAfterNotification ≤ 30)

/-- Calendar-month addition, day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 43-A/2022 [anexo] art. 18 p) (vigor 2025-08-09). The project starts within six months of the
notification of the decision, unless for reasons not imputable to the beneficiary accepted by IAPMEI. -/
def startTimely (notification start : Date) (notImputableAccepted : Bool) : Bool :=
  decide (start ≤ addMonths notification 6) || notImputableAccepted

/-- Source: Portaria 43-A/2022 [anexo] art. 18 q) (vigor 2025-08-09). Financial completion by 2026-12-31 and
results by 2026-06-30 (same deadlines as art. 8 n.º 2). -/
def completionTimely (financialCompletion results : Date) : Bool :=
  decide (financialCompletion ≤ financialCompletionDeadline) && decide (results ≤ resultsDeadline)

example : addMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 21: de minimis -/

/-- Source: Portaria 43-A/2022 [anexo] art. 21 n.º 4 (vigor 2024-03-21). De minimis ceiling per single
undertaking over three financial years: 200 000 €, or 100 000 € for road freight transport for hire or reward. -/
def deMinimisCap (roadFreightForHire : Bool) : Cents :=
  if roadFreightForHire then 10000000 else 20000000

/-- Source: Portaria 43-A/2022 [anexo] art. 21 n.º 4 (vigor 2024-03-21). Source: Portaria 43-A/2022 [anexo]
art. 21 n.º 5 (vigor 2024-03-21). New de minimis aid fits if the three-financial-year total stays within the cap;
the cap may be exceeded only with Commission approval of an individual notification. -/
def deMinimisAdmissible (roadFreightForHire : Bool) (twoPrevYears currentYear newAid : Cents)
    (individualNotificationApproved : Bool) : Bool :=
  decide (twoPrevYears + currentYear + newAid ≤ deMinimisCap roadFreightForHire) || individualNotificationApproved

/-- Aid admissible for a road-freight undertaking is admissible for any other undertaking. -/
theorem deMinimis_road_stricter (a b c : Cents) (n : Bool) :
    deMinimisAdmissible true a b c n = true → deMinimisAdmissible false a b c n = true := by
  simp only [deMinimisAdmissible, deMinimisCap, Bool.or_eq_true, decide_eq_true_eq, ↓reduceIte,
    Bool.false_eq_true]
  rintro (h | h)
  · left; unfold Cents at *; omega
  · right; exact h

end Law.Acts.Portaria_43_A_2022.P007
