import Law.Common

/-!
# Portaria n.º 985/2009 (PAECPE — apoio ao empreendedorismo e à criação do próprio emprego) — batch 007

Articles formalized (context `corpo`): 4, 5, 6, 7, 9, 11-A, 11-C, 12, 23. Nothing triaged
(`results/triage/Portaria_985_2009_007.jsonl` is empty).

The measures of art. 1 n.º 2 (read from the DB) are: a) support for creating small companies, b) the Programa
Nacional de Microcrédito, c) support for self-employment by beneficiaries of unemployment benefits. They are the
`Measure` type below.

## Modelling choices and readings
* Money in cents, shares and rates in milli-percent (`Law.Common`). The IAS and the RMMG are parameters.
  Percentage caps are checked exactly by cross-multiplication (no rounding is stated).
* Ages are whole years at the date of the financing application (art. 4 n.º 2); `ageAt` computes them from the
  birth date. Art. 5 n.º 2 also measures the promoter's age "à data do pedido de financiamento".
* Art. 4 n.º 1 d): the "rendimento médio mensal" over the months of activity in the last year is compared with the
  RMMG as `income < rmmg * months` (months > 0), which avoids dividing.
* Art. 4 n.º 1 b): the young first-job seeker is taken by the article's own definition (18–35 inclusive,
  qualification condition, never had a contrato sem termo).
* Art. 5 n.º 3: the promoters that are destinatários *and* create their own full-time job must be at least half of
  all promoters and must jointly hold more than 50 % of the capital *and* of the voting rights.
* Art. 6 n.º 2–3 / art. 12 n.º 7–8: "detida em 25 % ou mais, por cônjuge, unido de facto ou familiar": it is not
  said whether the relatives' shares are added. Both readings are encoded (`aggregate`), and
  `family_readings_differ` shows two 15 % relatives pass individually and fail jointly. The indirect test
  (n.º 3) is applied per holding company.
* Art. 6 n.º 5: one year from the date the credit is made available (same day, clamped to month end), or a later
  date agreed by the bank, the mutual guarantee society and the IEFP (all three required).
* Art. 7 n.º 2: "15 % do investimento elegível" — the eligible investment is an input (whether it includes the
  plan expenses themselves is not said). `plan_ias_cap_binds_iff` shows the 1,5 IAS cap is the tighter one exactly
  when the eligible investment exceeds 10 IAS.
* Art. 9 n.º 3–4: MICROINVEST (credit ≤ 20 000 €, project ≤ 20 000 €) and INVEST+ (credit ≤ 100 000 €, project
  > 20 000 € and ≤ 200 000 €, credit ≤ 95 % of the total investment and ≤ 50 000 € per full-time job created).
* Art. 11-A n.º 4: net job creation means headcount at the end of the art. 6 n.º 5 period > average of the 12 months
  before the application, checked as `12 * end > sum`.
* Art. 12 n.º 9 a): for chapter III projects that use neither measure a) nor b), art. 4, art. 5 n.º 3 and art. 6
  n.º 1 (the provisions of this batch on that list) are switched off in `art12ProjectOk`; the others on the list
  (art. 8 n.º 2 e), 9, 10, 15, 16, 17) are outside this batch.
* Judgements ("viabilidade económico-financeira", relevance "fundamentada", "especiais dificuldades", "perfil de
  empreendedores", "quando justificado e fundamentado") are `Bool` inputs.

## Notes (not findings)
* Art. 7: the DB text repeats the n.º 3 sentence (on working capital) as an unnumbered paragraph after n.º 2. DB
  artefact; encoded once.
* Art. 11-C d) (sum of the two technical supports ≤ 1 IAS) follows from b) and c) (each ≤ 50 % IAS):
  `techSupport_d_redundant`.
* Art. 11-C refers to art. 11 ("nos termos do artigo 11.º", "n.º 5 do artigo 11.º"); in the DB art. 11 is marked
  revoked (vigor 2015-06-02, revoked 1) while art. 11-C is in force. The caps of 11-C b)–d) are self-contained and
  are encoded; the dangling reference to the general technical-support regime is left for review.
* Art. 9: `microinvest_investplus_cliff`: a 20 000 € project can get 20 000 € of MICROINVEST credit, a 20 100 € project
  at most 19 095 € of INVEST+ (95 % cap). Policy design, not claimed as a finding.
* Art. 9 n.º 4: with art. 6 n.º 1 a) (≤ 10 jobs), the 50 000 €/job cap only bites for a single job
  (`perJob_cap_idle_from_two_jobs`).
* Art. 12 n.º 9 a) lifts art. 9 but not art. 6 n.º 5, whose one-year period runs from "disponibilização do
  crédito"; for a project without credit that trigger does not occur. Left as a note.

## Findings
None.

## Left out
Art. 9 n.º 1, 2, 5–8 (protocols, guarantees, management: organisational); art. 11-A n.º 3 (refers to DL 36-A/2011
art. 2 for the micro-entity criteria: an input), n.º 5 (CASES verification procedure), n.º 7 (reference to art. 5);
art. 11-C a) (organisational); art. 12 n.º 10 (applies art. 8 n.º 2, outside this batch).
-/

namespace Law.Acts.Portaria_985_2009.P007

open Law

/-! ## Shared helpers -/

/-- Whole years of age on date `d` for someone born on `birth`. -/
def ageAt (birth d : Date) : Nat :=
  if d.m * 100 + d.d ≥ birth.m * 100 + birth.d then d.y - birth.y else d.y - birth.y - 1

/-- Same day `n` years later, clamped to the end of a shorter month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- The three measures of art. 1 n.º 2 a), b), c). -/
inductive Measure | smallCompany | microcredit | selfEmploymentUnemployed
  deriving DecidableEq, Repr

/-! ## Art. 4 — destinatários of the company-creation measures -/

structure Applicant where
  registeredAtJobCentre : Bool
  ableAndAvailable : Bool
  /-- months registered as unemployed, if unemployed -/
  unemployedMonths : Option Nat
  /-- involuntary unemployment under DL 220/2006 arts. 9–10 (input) -/
  involuntary : Bool
  /-- age at the date of the financing application (art. 4 n.º 2) -/
  age : Nat
  secondaryOrLevel3OrInTraining : Bool
  hadPermanentContract : Bool
  neverWorked : Bool
  selfEmployed : Bool
  activeMonthsLastYear : Nat
  incomeActiveMonths : Cents

/-- Source: Portaria 985/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Destinatário: registered, able and
available, and in one of situations a)–d); `rmmg` is the retribuição mínima mensal garantida. -/
def isDestinatario (rmmg : Cents) (a : Applicant) : Bool :=
  let sitA := match a.unemployedMonths with
    | some m => (m ≤ 9 && a.involuntary) || m > 9
    | none => false
  let sitB := 18 ≤ a.age && a.age ≤ 35 && a.secondaryOrLevel3OrInTraining && !a.hadPermanentContract
  let sitC := a.neverWorked
  let sitD := a.selfEmployed && a.activeMonthsLastYear > 0 &&
    decide (a.incomeActiveMonths < rmmg * a.activeMonthsLastYear)
  a.registeredAtJobCentre && a.ableAndAvailable && (sitA || sitB || sitC || sitD)

/-- Source: Portaria 985/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Age is measured at the date the financing
application is delivered. -/
def applicantAge (birth applicationDate : Date) : Nat := ageAt birth applicationDate

/-- After more than nine months of registration, the reason for unemployment no longer matters (art. 4 n.º 1 a)). -/
theorem long_term_unemployed_any_reason (rmmg : Cents) (a : Applicant) (m : Nat) (hm : m > 9)
    (h1 : a.registeredAtJobCentre = true) (h2 : a.ableAndAvailable = true) (hu : a.unemployedMonths = some m) :
    isDestinatario rmmg a = true := by
  simp [isDestinatario, h1, h2, hu]
  omega

/-! ## Art. 5 — promoters -/

structure Promoter where
  /-- age at the date of the financing application -/
  age : Nat
  isDestinatario : Bool
  createsOwnFullTimeJob : Bool
  /-- share of capital, milli-percent -/
  capital : Rate
  /-- share of voting rights, milli-percent -/
  votes : Rate

/-- Source: Portaria 985/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Every promoter is at least 18 at the date of
the financing application. -/
def promotersOfAge (ps : List Promoter) : Bool := ps.all (fun p => 18 ≤ p.age)

def qualifies (p : Promoter) : Bool := p.isDestinatario && p.createsOwnFullTimeJob

/-- Source: Portaria 985/2009 [corpo] art. 5 n.º 3 (vigor 1900-01-01). At least half of the promoters are
destinatários creating their own full-time job, and together hold more than 50 % of capital and of votes. -/
def promoterMixOk (ps : List Promoter) : Bool :=
  let q := ps.filter qualifies
  decide (ps.length ≤ 2 * q.length) &&
  decide ((q.map (·.capital)).foldr (· + ·) 0 > 50000) &&
  decide ((q.map (·.votes)).foldr (· + ·) 0 > 50000)

/-- A sole promoter must himself qualify. -/
theorem sole_promoter_must_qualify (p : Promoter) (h : promoterMixOk [p] = true) : qualifies p = true := by
  cases hq : qualifies p <;> simp_all [promoterMixOk, List.filter]

/-- Exactly 50 % of the capital in qualifying hands is not enough. -/
theorem half_capital_insufficient (a b : Promoter) (ha : qualifies a = true) (hb : qualifies b = false)
    (hc : a.capital = 50000) : promoterMixOk [a, b] = false := by
  simp [promoterMixOk, List.filter, ha, hb, hc]

/-! ## Art. 6 — project requirements -/

/-- Source: Portaria 985/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). At most 10 jobs and a total investment
(fixed tangible and intangible capital, interest during investment, working capital) of at most 200 000 €. -/
def projectSizeOk (jobs : Nat) (fixedCapital interest workingCapital : Cents) : Bool :=
  jobs ≤ 10 && decide (fixedCapital + interest + workingCapital ≤ 20000000)

/-- Source: Portaria 985/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Where capital or an establishment is
acquired, the target may not be held 25 % or more by spouse, partner or relative up to the 2nd degree. With
`aggregate` the relatives' shares are added; otherwise each is tested alone. -/
def directFamilyOk (aggregate : Bool) (relativeShares : List Rate) : Bool :=
  if aggregate then decide (relativeShares.foldr (· + ·) 0 < 25000)
  else relativeShares.all (fun s => decide (s < 25000))

/-- Source: Portaria 985/2009 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Nor held 25 % or more by a company in which
those persons hold 25 % or more. Each pair is (relatives' share in the holder, holder's share in the target). -/
def indirectFamilyOk (holdings : List (Rate × Rate)) : Bool :=
  holdings.all (fun h => !(decide (h.1 ≥ 25000) && decide (h.2 ≥ 25000)))

/-- Source: Portaria 985/2009 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Economic-financial viability (judgement). -/
def viable (economicallyViable : Bool) : Bool := economicallyViable

/-- Source: Portaria 985/2009 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Investment and job creation completed within
one year of the credit being made available, or by a later date agreed by bank, SGM and IEFP together. -/
def completionDeadline (creditAvailable : Date) (extension : Option Date)
    (bankAgrees sgmAgrees iefpAgrees : Bool) : Date :=
  match extension with
  | some d => if bankAgrees && sgmAgrees && iefpAgrees && decide (addYears creditAvailable 1 < d)
              then d else addYears creditAvailable 1
  | none => addYears creditAvailable 1

def completedInTime (creditAvailable completion : Date) (extension : Option Date)
    (bankAgrees sgmAgrees iefpAgrees : Bool) : Bool :=
  decide (completion ≤ completionDeadline creditAvailable extension bankAgrees sgmAgrees iefpAgrees)

/-- Two relatives with 15 % each pass under the individual reading and fail under the aggregate reading. -/
theorem family_readings_differ :
    directFamilyOk false [15000, 15000] = true ∧ directFamilyOk true [15000, 15000] = false := by decide

/-- Without the agreement of all three entities, the deadline stays at one year. -/
theorem no_extension_without_iefp (c : Date) (e : Option Date) (b s : Bool) :
    completionDeadline c e b s false = addYears c 1 := by
  cases e <;> simp [completionDeadline]

/-! ## Art. 7 — eligibility of expenses -/

/-- Source: Portaria 985/2009 [corpo] art. 7 n.º 1 (vigor 2011-01-29). Not eligible: real estate, expenses whose
relevance is not substantiated, financial restructuring / consolidation / substitution of credit. -/
def expenseEligible (realEstate relevanceSubstantiated financialRestructuring : Bool) : Bool :=
  !realEstate && relevanceSubstantiated && !financialRestructuring

/-- Source: Portaria 985/2009 [corpo] art. 7 n.º 2 (vigor 2011-01-29). Business plan and application expenses
eligible up to 15 % of the eligible investment and never above 1,5 IAS. -/
def planExpensesOk (ias eligibleInvestment planExpenses : Cents) : Bool :=
  decide (planExpenses * 100000 ≤ eligibleInvestment * 15000) && decide (2 * planExpenses ≤ 3 * ias)

/-- Source: Portaria 985/2009 [corpo] art. 7 n.º 3 (vigor 2011-01-29). Credit under measures a)/b) finances working
capital only up to 30 % of the eligible investment. -/
def workingCapitalCreditOk (m : Measure) (eligibleInvestment wcCredit : Cents) : Bool :=
  match m with
  | .smallCompany | .microcredit => decide (wcCredit * 100000 ≤ eligibleInvestment * 30000)
  | .selfEmploymentUnemployed => true

/-- Source: Portaria 985/2009 [corpo] art. 7 n.º 4 (vigor 2011-01-29). Investment at current prices, net of VAT when
the company is a VAT taxable person able to deduct it. -/
def investmentValue (gross vat : Cents) (taxablePerson canDeduct : Bool) : Cents :=
  if taxablePerson && canDeduct then gross - vat else gross

/-- The 1,5 IAS ceiling is tighter than the 15 % ceiling exactly when the eligible investment exceeds 10 IAS. -/
theorem plan_ias_cap_binds_iff (ias e : Int) :
    (2 * e * 15000 > 3 * ias * 100000) ↔ e > 10 * ias := by
  constructor <;> intro h <;> omega

/-! ## Art. 9 — subsidised and guaranteed investment credit -/

inductive CreditLine | microinvest | investPlus
  deriving DecidableEq, Repr

/-- Source: Portaria 985/2009 [corpo] art. 9 n.º 3 (vigor 2011-01-29). Line by project size: MICROINVEST up to
20 000 €, INVEST+ above 20 000 € and up to 200 000 €. -/
def lineFor (project : Cents) : Option CreditLine :=
  if project ≤ 2000000 then some .microinvest
  else if project ≤ 20000000 then some .investPlus
  else none

/-- Source: Portaria 985/2009 [corpo] art. 9 n.º 3 a) e b) e n.º 4 (vigor 2011-01-29). Credit limits: MICROINVEST
≤ 20 000 €; INVEST+ ≤ 100 000 €, ≤ 95 % of the total investment and ≤ 50 000 € per full-time job created. -/
def creditOk (line : CreditLine) (project credit : Cents) (fullTimeJobs : Nat) : Bool :=
  match line with
  | .microinvest => decide (project ≤ 2000000) && decide (credit ≤ 2000000)
  | .investPlus =>
    decide (2000000 < project) && decide (project ≤ 20000000) && decide (credit ≤ 10000000) &&
    decide (credit * 100 ≤ project * 95) && decide (credit ≤ 5000000 * (fullTimeJobs : Int))

/-- Every project within the art. 6 n.º 1 b) ceiling has a line under art. 9 n.º 3, and none above it. -/
theorem lines_cover_art6_ceiling (p : Int) : (lineFor p).isSome = true ↔ p ≤ 20000000 := by
  unfold lineFor
  by_cases h1 : p ≤ 2000000
  · simp [h1]; omega
  · by_cases h2 : p ≤ 20000000 <;> simp [h1, h2]

/-- Cliff at 20 000 €: a 20 000 € project can borrow 20 000 €; a 20 100 € project less than 19 100 €. -/
theorem microinvest_investplus_cliff :
    creditOk .microinvest 2000000 2000000 1 = true ∧
    ∀ c : Int, ∀ j, creditOk .investPlus 2010000 c j = true → c ≤ 1909500 := by
  refine ⟨by decide, ?_⟩
  intro c j h
  simp [creditOk] at h
  simp only [Cents] at h; omega

/-- From two full-time jobs on, the 50 000 €/job cap never binds (the 100 000 € cap is tighter). -/
theorem perJob_cap_idle_from_two_jobs (c : Int) (j : Nat) (hj : 2 ≤ j) (hc : c ≤ 10000000) :
    c ≤ 5000000 * (j : Int) := by
  omega

/-! ## Art. 11-A — destinatários of the Programa Nacional de Microcrédito -/

/-- Source: Portaria 985/2009 [corpo] art. 11-A n.º 1 (vigor 2012-04-05). Persons with special difficulties of
access to the labour market, at risk of social exclusion, with a viable idea, entrepreneurial profile and a viable
job-creating project (all judgements). -/
def microcreditPersonEligible (difficulties exclusionRisk viableIdea profile viableProject : Bool) : Bool :=
  difficulties && exclusionRisk && viableIdea && profile && viableProject

/-- Source: Portaria 985/2009 [corpo] art. 11-A n.º 4 (vigor 2012-04-05). Net job creation: headcount at the end of
the art. 6 n.º 5 period above the average of the 12 months preceding the application. -/
def netJobCreation (endHeadcount : Nat) (prev12 : List Nat) : Bool :=
  prev12.length == 12 && decide (12 * endHeadcount > prev12.foldr (· + ·) 0)

/-- Source: Portaria 985/2009 [corpo] art. 11-A n.º 2 (vigor 2012-04-05). Micro-entities and cooperatives with up
to 10 workers (cooperative worker-members included), with a viable project and net job creation. -/
def microEntityEligible (isMicroEntityOrCoop : Bool) (workers : Nat) (viableProject : Bool)
    (endHeadcount : Nat) (prev12 : List Nat) : Bool :=
  isMicroEntityOrCoop && workers ≤ 10 && viableProject && netJobCreation endHeadcount prev12

/-- Source: Portaria 985/2009 [corpo] art. 11-A n.º 6 (vigor 2012-04-05). Priority: beneficiary or hired person aged
16–34 and registered unemployed for at least four months. -/
def microcreditPriority (age : Nat) (registeredUnemployedMonths : Option Nat) : Bool :=
  16 ≤ age && age ≤ 34 &&
  match registeredUnemployedMonths with
  | some m => 4 ≤ m
  | none => false

/-- Keeping the same headcount is not net job creation. -/
theorem constant_headcount_no_creation (n : Nat) :
    netJobCreation n (List.replicate 12 n) = false := by
  simp [netJobCreation, List.replicate, List.foldr]
  omega

/-! ## Art. 11-C — technical support for microcredit projects -/

/-- Source: Portaria 985/2009 [corpo] art. 11-C b) c) d) (vigor 2012-04-05). Post-approval support ≤ 50 % IAS;
pre-approval support only if justified, ≤ 50 % IAS; the two together ≤ 1 IAS. -/
def techSupportOk (ias postApproval preApproval : Cents) (preJustified : Bool) : Bool :=
  decide (2 * postApproval ≤ ias) &&
  (decide (preApproval = 0) || (preJustified && decide (2 * preApproval ≤ ias))) &&
  decide (postApproval + preApproval ≤ ias)

/-- Art. 11-C d) adds nothing to b) and c). -/
theorem techSupport_d_redundant (ias post pre : Int) (hb : 2 * post ≤ ias) (hc : 2 * pre ≤ ias) :
    post + pre ≤ ias := by
  omega

/-! ## Art. 12 — advance payment of unemployment benefits -/

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 1 (vigor 2011-01-29). Lump sum: global amount of the benefits less
what was already received, for a measure c) project creating at least the promoter's full-time job. -/
def lumpSum (isBeneficiary measureC createsPromoterFullTimeJob : Bool) (globalAmount alreadyReceived : Cents) :
    Option Cents :=
  if isBeneficiary && measureC && createsPromoterFullTimeJob then some (globalAmount - alreadyReceived) else none

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 2 e n.º 3 (vigor 2011-01-29). The amount may buy an establishment
by cessão or capital arising from a capital increase (with the promoter's full-time job), and must be applied in
full to the project. -/
def lumpSumUseOk (amount appliedToProject : Cents) (acquisition : Bool) (viaCessaoOrCapitalIncrease : Bool)
    (createsPromoterFullTimeJob : Bool) : Bool :=
  decide (appliedToProject = amount) &&
  (!acquisition || (viaCessaoOrCapitalIncrease && createsPromoterFullTimeJob))

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 4 (vigor 2011-01-29). Cumulable with measure a) or b). -/
def cumulableWith (m : Measure) : Bool :=
  match m with
  | .smallCompany | .microcredit => true
  | .selfEmploymentUnemployed => false

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 7 e n.º 8 (vigor 2011-01-29). Same family-ownership tests as
art. 6 n.º 2–3 for acquisitions under n.º 2. -/
def art12FamilyOk (aggregate : Bool) (relativeShares : List Rate) (holdings : List (Rate × Rate)) : Bool :=
  directFamilyOk aggregate relativeShares && indirectFamilyOk holdings

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 9 a) (vigor 2011-01-29). Without measures a)/b), art. 4, art. 5
n.º 3 and art. 6 n.º 1 do not apply; art. 5 n.º 2 still does. -/
def art12ProjectOk (usesCreditMeasure : Bool) (rmmg : Cents) (applicants : List Applicant)
    (ps : List Promoter) (jobs : Nat) (fixedCapital interest workingCapital : Cents) : Bool :=
  promotersOfAge ps &&
  (!usesCreditMeasure ||
    (applicants.all (isDestinatario rmmg) && promoterMixOk ps &&
      projectSizeOk jobs fixedCapital interest workingCapital))

/-- Source: Portaria 985/2009 [corpo] art. 12 n.º 9 b) (vigor 2011-01-29). Without measures a)/b), the activity and
the jobs held by benefit recipients must be kept for at least three years. -/
def maintenanceEnd (start : Date) : Date := addYears start 3

def maintenanceOk (usesCreditMeasure : Bool) (start keptUntil : Date) : Bool :=
  usesCreditMeasure || decide (maintenanceEnd start ≤ keptUntil)

/-- Without credit, a project above the art. 6 n.º 1 size limits is still admissible under chapter III. -/
theorem no_credit_no_size_limit (ps : List Promoter) (h : promotersOfAge ps = true) :
    art12ProjectOk false 0 [] ps 50 100000000 0 0 = true := by
  simp [art12ProjectOk, h]

/-! ## Art. 23 — entry into force -/

/-- Source: Portaria 985/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). In force the day after publication
(DR n.º 172/2009, Série I, 2009-09-04). -/
def entryIntoForce : Date := Date.addDays ⟨2009, 9, 4⟩ 1

/-- Source: Portaria 985/2009 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Arts. 19 and 20 in force 90 days after the
portaria's entry into force. -/
def arts19_20EntryIntoForce : Date := Date.addDays entryIntoForce 90

theorem entry_dates : entryIntoForce = ⟨2009, 9, 5⟩ ∧ arts19_20EntryIntoForce = ⟨2009, 12, 4⟩ := by
  decide +kernel

end Law.Acts.Portaria_985_2009.P007
