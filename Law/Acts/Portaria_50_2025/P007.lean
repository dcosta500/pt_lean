import Law.Common

/-!
# Portaria 50/2025 (Regulamento do programa «Crescer com o Turismo»), batch 007

## Articles formalized (all in [anexo])
* art. 2: global allocation 30 000 000 € (15 000 000 € non-reimbursable + 15 000 000 € reimbursable), own funds of
  Turismo de Portugal only; increase by despacho, again only from own funds.
* art. 3: beneficiary entities (n.º 1 public / publicly-dominated / private non-profit; n.º 2 a) national IPSS or
  equivalent operating for more than three years; b) SMEs only inside art. 4 n.º 1 c) projects or art. 13 n.º 2 b)
  collective-efficiency strategies).
* art. 5: entity eligibility (n.º 1 a)–f), with the at-most-one-open-project rule; n.º 2 for companies).
* art. 6: project eligibility (n.º 1 a)–i): pre-application advances ≤ 50 %, studies < 6 months, duration ≤ 24 months
  unless accepted, start within 9 months of contracting under pain of lapse; n.º 2 single extension ≤ 6 months).
* art. 8 / 9: eligible and non-eligible expenses, with the 10 % cap on studies and the 250 € cash-payment cliff.
* art. 11: continuous applications, 30 business-day analysis (from submission or end of the call period),
  10 business-day clarification period whose silence means withdrawal.
* art. 12: 20 business days to accept the Termo de Aceitação, lapse if not accepted for reasons imputable to the
  beneficiary.
* art. 13: 60 % base rate + 20 / 10 points majorations; non-reimbursable cap 400 000 € (200 000 € for companies);
  excess on request as reimbursable aid up to 1 000 000 €, 7 years including 2 of grace.
* art. 14: beneficiary obligations, with the 30-day final-report deadline.
* art. 15: revocation grounds (10-year desafetação window) and repayment with legal default interest in 60
  business days.

Triaged: none.

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. The aid `e × rate` is floored to cents (the text does not say how to
  round).
* Art. 13 n.º 2 majorations are read as percentage points added to the 60 % base (max 90 %, `aidRate_le_90`), not as
  multipliers of the base.
* Art. 13 n.º 3 "por entidade" in joint applications: the functions take the share of one entity (or of the whole
  project for an individual application).
* Art. 13 n.º 4 "até ao limite de € 1 000 000": reading A (adopted) caps the reimbursable part; reading B caps the
  whole aid. They agree up to 1 000 000 € of gross aid (`readings_agree_small`) and differ above it
  (`readings_differ`, B is never larger: `splitB_le_splitA`).
* Art. 8 a) "até ao limite de 10 % do valor total das despesas elegíveis": the total includes the studies
  themselves, so the cap is the fixed point studies ≤ others / 9 (`studiesEligible_within_10pct`). The naive
  reading "10 % of the declared total" can leave studies above 10 % of the resulting eligible total
  (`naive_studies_cap_overshoots`).
* Art. 8 vs art. 9: art. 9 exclusions prevail over art. 8 categories (e.g. 8 c) acquisitions vs 9 a) real estate,
  8 j) marketing vs 9 i) current advertising).
* Art. 6 months and art. 5 n.º 2 d) "últimos 12 meses" are counted in whole months; art. 11 / 12 / 15 business
  days are positions on a business-day axis (holidays are outside the DB text).
* Art. 14 j) "30 dias" carries no «úteis» and is read as calendar days (`Date.addDays`).
* Art. 15 n.º 1 a) "primeiros 10 anos": same day and month ten years later (a 29 February start is kept as is).
* Judgment calls ("devidamente justificadas", "adequado", "viáveis") are `Bool` inputs.

## Findings
* Art. 3 n.º 1 vs n.º 2 a) (depends on the reading): n.º 2 a) requires IPSS and equivalent
  non-profit entities to be operating «há mais de três anos», while n.º 1 admits «entidades privadas
  sem fins lucrativos, nomeadamente aquelas que tenham por missão o desenvolvimento dos territórios
  e das comunidades locais». If n.º 1 covers every private non-profit entity (`eligibleN1`), an IPSS
  younger than three years is eligible anyway and the three-year condition never excludes anyone
  (`young_ipss_eligible`, `n2a_never_needed`). If n.º 2 a) is the special rule for the institutions
  it names and displaces n.º 1, the younger IPSS is out, the condition has effect and the defect
  disappears; no definition encodes that reading.

## Notes (not findings)
* Art. 9 c) "observando-se o disposto no número seguinte": art. 9 has no numbered paragraphs; the exclusion of
  own works stands on its own.
* Art. 2 / 13: the reimbursable budget of 15 000 000 € equals 15 projects at the 1 000 000 € reimbursable cap.
* Art. 6 n.º 1 opens with "condições de elegibilidades" (typo).

## Left out
* Art. 12 n.os 1, 2, 4 (competence, form, information to regional bodies) and art. 11 n.º 2 call content are
  organisational and only recorded as inputs where they bear on a deadline.
-/

namespace Law.Acts.Portaria_50_2025.P007

open Law

/-! ## Art. 2 — allocation -/

/-- Source: Portaria 50/2025 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Non-reimbursable allocation, 15 000 000 €. -/
def allocNonReimb : Cents := 1500000000
/-- Source: Portaria 50/2025 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Reimbursable allocation, 15 000 000 €. -/
def allocReimb : Cents := 1500000000

/-- Source: Portaria 50/2025 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Global allocation 30 000 000 €. -/
def allocGlobal : Cents := 3000000000

/-- Source: Portaria 50/2025 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Allocation after a despacho increase; the
increase is admitted only when funded exclusively from Turismo de Portugal own funds (else it is ignored). -/
def allocAfterIncrease (increase : Cents) (ownFundsOnly despacho : Bool) : Cents :=
  if despacho && ownFundsOnly && increase > 0 then allocGlobal + increase else allocGlobal

theorem alloc_split : allocNonReimb + allocReimb = allocGlobal := by decide

theorem alloc_never_decreases (i : Cents) (o d : Bool) : allocGlobal ≤ allocAfterIncrease i o d := by
  unfold allocAfterIncrease allocGlobal; unfold Cents at *; split <;> (try simp at *) <;> omega

/-! ## Art. 3 — beneficiaries -/

/-- Attributes of an applicant relevant to art. 3. -/
structure Applicant where
  isPublic : Bool              -- public entity
  publicDominated : Bool       -- State / regional / local administration has a dominant position
  privateNonProfit : Bool
  ipssOrEquivalent : Bool      -- IPSS or equivalent non-profit entity of the social economy
  national : Bool
  yearsOperating : Nat
  isSME : Bool
  inArt4cProject : Bool        -- integrated in a social-innovation project (art. 4 n.º 1 c))
  inCollectiveStrategy : Bool  -- integrated in a collective-efficiency strategy (art. 13 n.º 2 b))
  proposesProject : Bool       -- proposes to develop a project under the Regulamento

/-- Source: Portaria 50/2025 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Public, publicly-dominated or private
non-profit entities proposing a project. -/
def eligibleN1 (a : Applicant) : Bool :=
  a.proposesProject && (a.isPublic || a.publicDominated || a.privateNonProfit)

/-- Source: Portaria 50/2025 [anexo] art. 3 n.º 2 a) (vigor 1900-01-01). National IPSS or equivalent operating for
more than three years. -/
def eligibleN2a (a : Applicant) : Bool :=
  a.national && a.ipssOrEquivalent && decide (a.yearsOperating > 3)

/-- Source: Portaria 50/2025 [anexo] art. 3 n.º 2 b) (vigor 1900-01-01). SMEs only inside art. 4 n.º 1 c) projects or
art. 13 n.º 2 b) collective-efficiency strategies. -/
def eligibleN2b (a : Applicant) : Bool :=
  a.isSME && (a.inArt4cProject || a.inCollectiveStrategy)

/-- Source: Portaria 50/2025 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Beneficiary under any branch of art. 3. -/
def isBeneficiary (a : Applicant) : Bool := eligibleN1 a || eligibleN2a a || eligibleN2b a

/-- Finding (depends on the reading): if n.º 1 covers every private non-profit entity, an IPSS
proposing a project is a beneficiary whatever its age, and the three-year requirement of n.º 2 a)
does not bite. If n.º 2 a) is a special rule that displaces n.º 1, it does. -/
theorem young_ipss_eligible (a : Applicant) (h : a.privateNonProfit = true) (hp : a.proposesProject = true) :
    isBeneficiary a = true := by
  simp [isBeneficiary, eligibleN1, h, hp]

/-- Finding (depends on the reading, as above): whenever n.º 2 a) applies to a project proponent,
n.º 1 already applies (IPSS are private non-profit). -/
theorem n2a_never_needed (a : Applicant) (h : a.ipssOrEquivalent = true → a.privateNonProfit = true)
    (hp : a.proposesProject = true) (h2 : eligibleN2a a = true) : eligibleN1 a = true := by
  simp [eligibleN2a] at h2
  simp [eligibleN1, hp, h h2.1.2]

/-! ## Art. 5 — entity eligibility -/

structure EntityConditions where
  regularised : Bool          -- a) tax, social security, Turismo de Portugal, PT 2020 / PT 2030 (by the Termo)
  organisedAccounts : Bool    -- b)
  resources : Bool            -- c)
  impactAssessment : Bool     -- d)
  legallyConstituted : Bool   -- e)
  openProjects : Nat          -- f) approved and not concluded (Valorizar, Transformar Turismo, + Interior, this)
  exceptionalJustified : Bool -- f) "situações excecionais devidamente justificadas"
  isCompany : Bool
  legalActivityConditions : Bool    -- n.º 2 a)
  netPositivePrevYear : Bool        -- n.º 2 b)
  netPositiveNowCertified : Bool    -- n.º 2 b) certified by a contabilista certificado
  smeCertified : Bool               -- n.º 2 c)
  monthsSinceInsolvencyOrAid : Option Nat  -- n.º 2 d): none = never

/-- Source: Portaria 50/2025 [anexo] art. 5 n.º 1 f) (vigor 1900-01-01). At most one approved, not concluded project,
save justified exceptions. -/
def openProjectsOk (c : EntityConditions) : Bool := decide (c.openProjects ≤ 1) || c.exceptionalJustified

/-- Source: Portaria 50/2025 [anexo] art. 5 n.º 2 d) (vigor 1900-01-01). No insolvency or rescue / restructuring aid in
the last 12 months. -/
def noRecentInsolvency (c : EntityConditions) : Bool :=
  match c.monthsSinceInsolvencyOrAid with
  | none => true
  | some m => decide (m ≥ 12)

/-- Source: Portaria 50/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). General entity conditions a)–f). -/
def generalOk (c : EntityConditions) : Bool :=
  c.regularised && c.organisedAccounts && c.resources && c.impactAssessment && c.legallyConstituted &&
  openProjectsOk c

/-- Source: Portaria 50/2025 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Additional conditions for companies. -/
def companyOk (c : EntityConditions) : Bool :=
  !c.isCompany ||
  (c.legalActivityConditions && (c.netPositivePrevYear || c.netPositiveNowCertified) && c.smeCertified &&
   noRecentInsolvency c)

/-- Source: Portaria 50/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Entity eligibility. -/
def entityEligible (c : EntityConditions) : Bool := generalOk c && companyOk c

theorem two_open_projects_need_exception (c : EntityConditions) (h : c.openProjects ≥ 2)
    (he : c.exceptionalJustified = false) : entityEligible c = false := by
  simp [entityEligible, generalOk, openProjectsOk, he]
  intros; omega

/-! ## Art. 6 — project eligibility -/

structure Project where
  aligned : Bool
  startedBeforeApplication : Bool       -- works started other than the allowed advances and studies
  preAppAdvance : Cents
  preAppAdvanceItemCost : Cents
  preAppStudiesAgeMonths : Option Nat   -- age, at the application date, of pre-application studies
  durationMonths : Nat
  longerDurationAccepted : Bool
  priorControl : Bool
  priorControlCleared : Bool            -- architecture approved / comunicação prévia not rejected, with pareceres
  managementModel : Bool
  byCompany : Bool
  viable : Bool
  faithRoute : Bool
  faithRouteRecognised : Bool           -- Santiago certified or being certified; Fátima recognised by CNC
  cyclePedestrian : Bool
  ecopista : Bool
  regionalDeclaration : Bool

/-- Source: Portaria 50/2025 [anexo] art. 6 n.º 1 b) (vigor 2026-04-16). Not started before the application, save
advances up to 50 % of the item cost and studies made less than six months before. -/
def notStartedOk (p : Project) : Bool :=
  !p.startedBeforeApplication && decide (2 * p.preAppAdvance ≤ p.preAppAdvanceItemCost) &&
  (match p.preAppStudiesAgeMonths with | none => true | some m => decide (m < 6))

/-- Source: Portaria 50/2025 [anexo] art. 6 n.º 1 c) (vigor 2026-04-16). Duration at most 24 months unless accepted. -/
def durationOk (p : Project) : Bool := decide (p.durationMonths ≤ 24) || p.longerDurationAccepted

/-- Source: Portaria 50/2025 [anexo] art. 6 n.º 1 (vigor 2026-04-16). Project eligibility a)–i) (the start deadline
is checked separately by `lapsed`). -/
def projectEligible (p : Project) : Bool :=
  p.aligned && notStartedOk p && durationOk p && (!p.priorControl || p.priorControlCleared) &&
  p.managementModel && (!p.byCompany || p.viable) && (!p.faithRoute || p.faithRouteRecognised) &&
  (!p.cyclePedestrian || p.ecopista) && p.regionalDeclaration

/-- Source: Portaria 50/2025 [anexo] art. 6 n.º 2 (vigor 2026-04-16). Start deadline in months after contracting:
9, extended once by at most 6 months on accepted grounds; an invalid extension counts as none. -/
def startDeadlineMonths (extension : Nat) (accepted : Bool) : Nat :=
  if accepted && decide (extension ≤ 6) then 9 + extension else 9

/-- Source: Portaria 50/2025 [anexo] art. 6 n.º 1 c) (vigor 2026-04-16). The right to the aid lapses when the project
does not start within the (possibly extended) deadline. -/
def lapsed (monthsToStart extension : Nat) (accepted : Bool) : Bool :=
  decide (monthsToStart > startDeadlineMonths extension accepted)

theorem start_deadline_le_15 (e : Nat) (a : Bool) : startDeadlineMonths e a ≤ 15 := by
  unfold startDeadlineMonths; split <;> simp_all <;> omega

theorem lapsed_after_15 (m e : Nat) (a : Bool) (h : m > 15) : lapsed m e a = true := by
  have := start_deadline_le_15 e a
  simp [lapsed]; omega

/-! ## Art. 8 / 9 — expenses -/

inductive Art8Cat
  | studies | works | goods | infoSystems | openData | infra | accessibility | infoSupports
  | training | marketing | certification | services | formation | auditors
  deriving DecidableEq, Repr

structure Expense where
  cat : Option Art8Cat
  directlyRelated : Bool
  /-- supramunicipal scale (d, e), accessibility for sensory limitations (h), not promotable by TdP schools (i),
  strictly necessary period (l); `true` where the category has no extra condition -/
  catCondition : Bool
  realEstate : Bool
  transferRights : Bool
  ownWorks : Bool
  cashUnit : Option Cents
  percentageFee : Bool
  recoverableVAT : Bool
  financialCharges : Bool
  workingCapital : Bool
  currentAdvertising : Bool

/-- Source: Portaria 50/2025 [anexo] art. 9 (vigor 1900-01-01). Non-eligible expenses a)–i); cash payments above
250 € per unit are excluded. -/
def art9Excluded (x : Expense) : Bool :=
  x.realEstate || x.transferRights || x.ownWorks ||
  (match x.cashUnit with | some v => decide (v > 25000) | none => false) ||
  x.percentageFee || x.recoverableVAT || x.financialCharges || x.workingCapital || x.currentAdvertising

/-- Source: Portaria 50/2025 [anexo] art. 8 (vigor 1900-01-01). Eligible expense: an art. 8 category, directly
related to the project, with its category condition, and not excluded by art. 9. -/
def expenseEligible (x : Expense) : Bool :=
  x.cat.isSome && x.directlyRelated && x.catCondition && !art9Excluded x

/-- Source: Portaria 50/2025 [anexo] art. 8 a) (vigor 1900-01-01). Eligible studies given the other eligible
expenses: largest s ≤ declared with s ≤ 10 % of (s + others), i.e. s ≤ others / 9. -/
def studiesEligible (declared others : Cents) : Cents := min declared (others / 9)

/-- Alternative (rejected) reading: 10 % of the declared total. -/
def studiesNaive (declared others : Cents) : Cents := min declared ((declared + others) / 10)

theorem studiesEligible_within_10pct (d o : Cents) :
    10 * studiesEligible d o ≤ studiesEligible d o + o := by
  unfold studiesEligible; unfold Cents at *; omega

theorem naive_studies_cap_overshoots :
    10 * studiesNaive 10000 0 > studiesNaive 10000 0 + 0 := by decide

/-- A clean expense in a category, paid in cash for `v` cents. -/
def cashExpense (v : Cents) : Expense :=
  { cat := some .goods, directlyRelated := true, catCondition := true, realEstate := false,
    transferRights := false, ownWorks := false, cashUnit := some v, percentageFee := false,
    recoverableVAT := false, financialCharges := false, workingCapital := false, currentAdvertising := false }

theorem cash_cliff_250 : expenseEligible (cashExpense 25000) = true ∧ expenseEligible (cashExpense 25001) = false := by
  decide

/-! ## Art. 11 / 12 — procedure deadlines (business-day axis) -/

/-- Source: Portaria 50/2025 [anexo] art. 11 n.º 4 (vigor 1900-01-01). Analysis deadline: 30 business days from
submission, or from the end of the call period for applications under a specific call (n.º 2). -/
def analysisDeadline (submission : Nat) (callEnd : Option Nat) : Nat :=
  match callEnd with
  | none => submission + 30
  | some e => e + 30

/-- Source: Portaria 50/2025 [anexo] art. 11 n.º 5 (vigor 1900-01-01). No answer within 10 business days of the
request for clarifications means withdrawal of the application. -/
def withdrawnForSilence (requestDay : Nat) (answerDay : Option Nat) : Bool :=
  match answerDay with
  | none => true
  | some a => decide (a > requestDay + 10)

/-- Source: Portaria 50/2025 [anexo] art. 12 n.º 3 (vigor 1900-01-01). The right to the aid lapses when the Termo de
Aceitação is not accepted within 20 business days of notification for reasons imputable to the beneficiary. -/
def acceptanceLapsed (notificationDay : Nat) (acceptanceDay : Option Nat) (imputable : Bool) : Bool :=
  imputable &&
  (match acceptanceDay with
   | none => true
   | some a => decide (a > notificationDay + 20))

theorem no_lapse_if_not_imputable (n : Nat) (a : Option Nat) : acceptanceLapsed n a false = false := by
  simp [acceptanceLapsed]

/-! ## Art. 13 — aid intensity and caps -/

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Base rate 60 % plus majorations of n.º 2:
20 points in low-density territories (majority of the investment), 10 points in PT 2030 collective-efficiency
strategies. -/
def aidRate (lowDensity collective : Bool) : Rate :=
  60000 + (if lowDensity then 20000 else 0) + (if collective then 10000 else 0)

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Gross aid on eligible expenses (floored). -/
def grossAid (eligible : Cents) (lowDensity collective : Bool) : Cents :=
  eligible * aidRate lowDensity collective / 100000

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Non-reimbursable cap per project (or per
entity in a joint application): 400 000 €, 200 000 € for companies. -/
def nonReimbCap (company : Bool) : Cents := if company then 20000000 else 40000000

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Reimbursable cap 1 000 000 €. -/
def reimbCap : Cents := 100000000

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Repayment term 7 years including 2 of grace. -/
def repaymentYears : Nat := 7
/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Grace period of 2 years. -/
def graceYears : Nat := 2

structure Split where
  nonReimb : Cents
  reimb : Cents
  deriving DecidableEq, Repr

/-- Source: Portaria 50/2025 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Reading A (adopted): the excess over the
non-reimbursable cap, on request, is reimbursable up to 1 000 000 €. -/
def splitA (gross : Cents) (company requested : Bool) : Split :=
  let nr := min gross (nonReimbCap company)
  { nonReimb := nr, reimb := if requested then min (gross - nr) reimbCap else 0 }

/-- Reading B: the 1 000 000 € caps the whole aid. -/
def splitB (gross : Cents) (company requested : Bool) : Split :=
  let nr := min gross (nonReimbCap company)
  { nonReimb := nr, reimb := if requested then min (gross - nr) (reimbCap - nr) else 0 }

theorem aidRate_le_90 (l c : Bool) : aidRate l c ≤ 90000 := by
  cases l <;> cases c <;> decide

theorem splitA_nonReimb_le_cap (g : Cents) (c r : Bool) : (splitA g c r).nonReimb ≤ nonReimbCap c := by
  simp only [splitA]; unfold Cents at *; omega

theorem splitA_total_le_gross (g : Cents) (c r : Bool) :
    (splitA g c r).nonReimb + (splitA g c r).reimb ≤ g := by
  unfold Cents at *; simp only [splitA, nonReimbCap, reimbCap]; cases c <;> cases r <;> simp <;> omega

theorem splitB_le_splitA (g : Cents) (c r : Bool) : (splitB g c r).reimb ≤ (splitA g c r).reimb := by
  unfold Cents at *; simp only [splitA, splitB, nonReimbCap, reimbCap]; cases c <;> cases r <;> simp <;> omega

theorem readings_agree_small (g : Cents) (c r : Bool) (h : g ≤ reimbCap) : splitA g c r = splitB g c r := by
  cases r
  · rfl
  · simp only [splitA, splitB, reimbCap, nonReimbCap, if_true, Split.mk.injEq, true_and] at *
    cases c <;> simp only [Bool.false_eq_true, if_true, if_false] <;> unfold Cents at * <;> omega

/-- A company with 2 500 000 € of gross aid: reading A grants 200 000 € + 1 000 000 €, reading B 200 000 € +
800 000 €. -/
theorem readings_differ :
    splitA 250000000 true true = ⟨20000000, 100000000⟩ ∧ splitB 250000000 true true = ⟨20000000, 80000000⟩ := by
  decide

/-- Without a request the excess over the cap is simply not granted. -/
theorem no_request_no_reimb (g : Cents) (c : Bool) : (splitA g c false).reimb = 0 := rfl

/-! ## Art. 14 — obligations -/

structure Obligations where
  executesPerTermo : Bool       -- a)
  legalObligations : Bool       -- b)
  deliversElements : Bool       -- c)
  publicisesAid : Bool          -- d)
  reportsChanges : Bool         -- e)
  keepsActivityConditions : Bool -- f) (true when not applicable)
  organisedAccounts : Bool      -- g)
  organisedFile : Bool          -- h)
  specificBankAccount : Bool    -- i)

/-- Source: Portaria 50/2025 [anexo] art. 14 j) (vigor 1900-01-01). Final execution report due 30 days after the
conclusion of the investment. -/
def finalReportDeadline (conclusion : Date) : Date := conclusion.addDays 30

/-- Source: Portaria 50/2025 [anexo] art. 14 (vigor 1900-01-01). All obligations a)–j) met. -/
def obligationsMet (o : Obligations) (conclusion reportDate : Date) : Bool :=
  o.executesPerTermo && o.legalObligations && o.deliversElements && o.publicisesAid && o.reportsChanges &&
  o.keepsActivityConditions && o.organisedAccounts && o.organisedFile && o.specificBankAccount &&
  decide (reportDate ≤ finalReportDeadline conclusion)

/-! ## Art. 15 — revocation -/

/-- Source: Portaria 50/2025 [anexo] art. 15 n.º 1 a) (vigor 1900-01-01). End of the 10-year window after
communication of the final decision. -/
def desafetacaoWindowEnd (communication : Date) : Date := { communication with y := communication.y + 10 }

/-- Source: Portaria 50/2025 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Revocation grounds, all imputable to the
beneficiary: unauthorised desafetação within 10 years, non-compliance, false information. -/
def revocable (imputable : Bool) (communication : Date) (desafetacao : Option Date) (authorised : Bool)
    (nonCompliance falseInfo : Bool) : Bool :=
  imputable &&
  ((match desafetacao with
    | some d => !authorised && decide (d < desafetacaoWindowEnd communication)
    | none => false) || nonCompliance || falseInfo)

/-- Source: Portaria 50/2025 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Amount to return: aid received plus interest
at the legal default rate (`legalRate`, milli-percent per year, a parameter) over `days`, floored. -/
def repaymentDue (received : Cents) (legalRate : Rate) (days : Nat) : Cents :=
  received + received * legalRate * days / (100000 * 365)

/-- Source: Portaria 50/2025 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Repayment deadline: 60 business days after
notification (business-day axis). -/
def repaymentDeadline (notificationDay : Nat) : Nat := notificationDay + 60

theorem desafetacao_after_window_not_ground :
    revocable true ⟨2025, 3, 1⟩ (some ⟨2035, 3, 1⟩) false false false = false ∧
    revocable true ⟨2025, 3, 1⟩ (some ⟨2035, 2, 28⟩) false false false = true := by
  decide

end Law.Acts.Portaria_50_2025.P007
