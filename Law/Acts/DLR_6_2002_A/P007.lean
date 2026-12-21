import Law.Common

/-!
# DLR 6/2002/A batch 007 — Azores support for the rehabilitation of degraded owner-occupied housing
(decreto arts. 3, 5, 7, 8, 12, 16, 17, 18; art. 21 triaged)

## Articles formalized (text read from `data/dre.sqlite3`)
* `art. 3`: household membership (b), person with disability (≥ 60 %, c), monthly gross income
  `Rmb` = previous-year income / 12 (d), the income categories of f) (two readings, see Notes).
* `art. 5`: eligibility by title: owners (n.º 1); co-owners, usufructuaries, users and holders of a
  right of habitation (n.º 2) with income class I of anexo II (n.º 4) and the consent document
  (n.º 5); co-owners whose consorts are all in the household count as owners (n.º 6).
* `art. 7`: exceptions to the "no prior housing support" bar of art. 6 n.º 1 a) (defined locally,
  read from the DB), including the "> 10 anos" since full completion of the earlier support.
* `art. 8`: presumption of one regional minimum wage per adult (n.º 1), its rebuttal (n.º 2, at
  most one "doméstica" per household), the "rendimentos superiores" proviso.
* `art. 12` (with art. 18 n.º 1 g) ii)): 5-year inalienability from completion of the works,
  extended by the days during which the insurance was cancelled.
* `art. 16` (with art. 13 n.º 2, read from the DB): sale after the term restores 30 % of the
  updated support; sale before it (art. 13) restores the full updated support.
* `art. 17`: 6-month start deadline from notification, 12-month completion deadline from start,
  both excused by a non-imputable impediment; insurance at least for the inalienability period
  (n.º 2); omission of the j) communication is a false declaration (n.º 3).
* `art. 18`: sanctions for each breach (n.º 1, voided by justo impedimento / força maior), false
  declarations by phase (n.º 2), the 5-year ban (n.º 3) and the unlimited ban (n.º 4).

## Modelling choices and readings
* Money in cents; percentages through `Law.scaled` (units of 10⁻⁵ cent), since the act never
  says how to round. `Rmb` uses integer (floor) division by 12, also unspecified.
* Year/month periods use `addMonths`, keeping the day and clamping it to the month's length
  (29 Feb + 1 year = 28 Feb). The act gives no counting rule.
* Inalienability "pelo prazo de cinco anos, a contar da data de conclusão" is read as running
  while the date is strictly before completion + 5 years; on that anniversary art. 16 applies.
* Art. 18 n.º 1 g) ii) gives the start of the suspension (the cancellation) but not its end; the
  number of suspended days is an input.
* Anexo II (income classes) is "ver quadro no documento original" in the DB: membership of class I
  (art. 5 n.º 4) is a `Bool` input. The SMN of the Region (art. 8) and I100 (art. 3 e)) are
  parameters.
* Art. 8 n.º 2 rebuts the presumption only for "a ausência de rendimentos": encoded literally, so it
  applies to an adult declaring zero income, not to one declaring unproven income below the SMN
  (`low_income_student_cannot_rebut`).
* Judgment facts (impediments, technically proven reasons, culpa, consent documents) are inputs.
* The household's affines (art. 3 b)) carry no degree limit in the text; encoded literally.

## Findings
None.

## Notes (not findings)
* Art. 3 f): «… com excepção do subsídio familiar, aplicações financeiras e respectivos dividendos».
  Read as a list of exceptions, income from financial investments and their dividends is excluded
  from `Rmb`; read as a further included item after the single exception of the family allowance,
  it is included. The readings give different `Rmb` and hence different eligibility under art. 6
  n.º 1 d) and art. 5 n.º 4 (`art3f_readings_differ`). Under the exclusion reading, dividends on
  company shares are at once "rendimentos provenientes de participações em sociedades comerciais"
  (included) and "dividendos" (excepted) (`art3f_share_dividend_conflict`).
  This is not a finding: DLR 11/2019/A art. 30 n.º 1 a) revokes this act, and n.º 2 keeps, for the
  contracts concluded under it, only «as normas referentes ao ónus da inalienabilidade, às
  obrigações e sanções», which do not include art. 3 f). Under its art. 31, DLR 11/2019/A
  «produz efeitos a partir da data da entrada em vigor do diploma regulamentar previsto no artigo
  29.º»; that regulation is not in the DB, so the date of the revocation is not known here.
* Art. 5 n.º 2 a) asks for residence "há mais de cinco anos" (strict) while b) asks for a title
  "há, pelo menos, cinco anos": on the 5th anniversary a usufructuary qualifies and a co-owner
  does not (`five_year_asymmetry`). A drafting difference, harmless in practice.
* Art. 18 n.º 1 a)–h) cites "alínea x) do artigo 17.º", meaning n.º 1 of art. 17.
* Art. 18 n.º 3 excludes the j) breach from the 5-year ban, but art. 17 n.º 3 equates it to false
  declarations, which art. 18 n.º 4 sanctions with a ban without time limit and without the
  "culposa" qualifier of n.º 2 (`omission_j_ban_unlimited`). The carve-out avoids a double
  sanction; read together the j) omission is the more heavily banned breach.
* Art. 8 n.º 1 speaks of "rendimento anual bruto" while art. 3 d) defines the monthly `Rmb`; the
  presumed monthly amount is used inside `Rmb` (×12 / 12).

## Left out
* Art. 21 (regulation within 60 days, no trigger and no consequence): triaged `organisational`.
* Art. 3 a), e), g)–p) are pure definitions with nothing to compute.
-/

namespace Law.Acts.DLR_6_2002_A.P007

open Law

/-! ## Date helpers -/

/-- Add `k` months, keeping the day and clamping it to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 3 — concepts -/

/-- Relation of a person to the applicant (art. 3 b)). -/
inductive Kin where
  | spouseOrPartner                 -- cônjuge / união de facto (art. 2020.º CC)
  | ascendant (degree : Nat)
  | descendant (degree : Nat)
  | adoptedRestricted
  | minorForAdoption
  | minorUnderGuardianship
  | collateral (degree : Nat)
  | affine (degree : Nat)
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 6/2002/A [decreto] art. 3 b) (vigor 2009-12-21). Household membership: relatives
within the listed degrees, living in "comunhão de mesa e habitação" with the applicant. -/
def inHousehold (k : Kin) (sharesTableAndHousing : Bool) : Bool :=
  sharesTableAndHousing &&
  match k with
  | .spouseOrPartner => true
  | .ascendant g => 1 ≤ g && g ≤ 2
  | .descendant g => 1 ≤ g && g ≤ 2
  | .adoptedRestricted => true
  | .minorForAdoption => true
  | .minorUnderGuardianship => true
  | .collateral g => 2 ≤ g && g ≤ 3
  | .affine _ => true
  | .other => false

/-- Source: DLR 6/2002/A [decreto] art. 3 c) (vigor 2009-12-21). Person with disability: proven
permanent incapacity of at least 60 % (degree in whole percent). -/
def personWithDisability (incapacityPct : Nat) (proven : Bool) : Bool :=
  proven && 60 ≤ incapacityPct

/-- Source: DLR 6/2002/A [decreto] art. 3 d) (vigor 2009-12-21). Monthly gross income: previous
calendar year's gross income of all household members, without deductions, divided by 12
(floor; rounding not stated). -/
def rmb (memberAnnualIncomes : List Cents) : Cents :=
  memberAnnualIncomes.foldr (· + ·) 0 / 12

/-- Income categories relevant to art. 3 f). -/
inductive IncomeKind where
  | employment | selfEmployment | companyParticipation | rent | pension
  | minimumIncome | unemploymentBenefit | businessActivity | activitySubsidy
  | familyAllowance | financialInvestment | dividend
  deriving DecidableEq, Repr

/-- Source: DLR 6/2002/A [decreto] art. 3 f) (vigor 2009-12-21). Reading A: "com excepção do
subsídio familiar, aplicações financeiras e respectivos dividendos" lists three exceptions. -/
def countsReadingA : IncomeKind → Bool
  | .familyAllowance | .financialInvestment | .dividend => false
  | _ => true

/-- Source: DLR 6/2002/A [decreto] art. 3 f) (vigor 2009-12-21). Reading B: only the family
allowance is excepted; financial investments and dividends are a further included item. -/
def countsReadingB : IncomeKind → Bool
  | .familyAllowance => false
  | _ => true

/-- The two readings of art. 3 f) differ exactly on financial investments and dividends. -/
theorem art3f_readings_differ (k : IncomeKind) :
    countsReadingA k ≠ countsReadingB k ↔ (k = .financialInvestment ∨ k = .dividend) := by
  cases k <;> decide

/-- A dividend on company shares falls under both an included category of art. 3 f) and, under
reading A, an excepted one. -/
theorem art3f_share_dividend_conflict :
    countsReadingA .companyParticipation = true ∧ countsReadingA .dividend = false := by decide

/-- Affines of any degree are household members, collaterals only up to the 3rd degree. -/
theorem affine_unbounded_collateral_bounded :
    inHousehold (.affine 5) true = true ∧ inHousehold (.collateral 4) true = false := by decide

/-! ## Art. 5 — positive access conditions -/

inductive Title where
  | owner | coOwner | usufructuary | user | habitationRight
  deriving DecidableEq, Repr

structure Art5Input where
  title : Title
  /-- the dwelling is meant for the household's permanent own housing (n.º 1) -/
  forPermanentOwnHousing : Bool
  /-- the applicant resides permanently in the degraded dwelling (n.º 2) -/
  residesPermanently : Bool
  /-- since when some household member has lived there permanently (n.º 2 a)) -/
  householdResidenceSince : Date
  /-- date of constitution of the usufruct/use/habitation title (n.º 2 b)) -/
  titleConstituted : Date
  titleLifelong : Bool
  titleProven : Bool
  /-- household income in class I of anexo II (n.º 4; table missing from the DB) -/
  incomeClassI : Bool
  /-- consent of the other consorts / of the owner, documented (n.º 5) -/
  consentDocument : Bool
  /-- all consorts belong to the household (n.º 6) -/
  allConsortsInHousehold : Bool
  application : Date

/-- Source: DLR 6/2002/A [decreto] art. 5 n.º 2 a) (vigor 2009-12-21). Residence "há mais de cinco
anos" (strict). -/
def residenceOverFiveYears (since application : Date) : Bool :=
  decide (addYears since 5 < application)

/-- Source: DLR 6/2002/A [decreto] art. 5 n.º 2 b) (vigor 2009-12-21). Title constituted "há, pelo
menos, cinco anos" (inclusive). -/
def titleAtLeastFiveYears (constituted application : Date) : Bool :=
  decide (addYears constituted 5 ≤ application)

/-- Source: DLR 6/2002/A [decreto] art. 5 n.os 1, 2, 4, 5, 6 (vigor 2009-12-21). Eligibility by title:
owners (and co-owners whose consorts are all in the household, n.º 6) need only permanent own
housing; the others must reside permanently, meet the 5-year condition, be in income class I and
join the consent document. -/
def art5Eligible (i : Art5Input) : Bool :=
  let ownerLike := i.title == .owner || (i.title == .coOwner && i.allConsortsInHousehold)
  if ownerLike then i.forPermanentOwnHousing
  else
    let specific :=
      match i.title with
      | .coOwner => residenceOverFiveYears i.householdResidenceSince i.application
      | _ => i.titleProven && i.titleLifelong &&
               titleAtLeastFiveYears i.titleConstituted i.application
    i.residesPermanently && specific && i.incomeClassI && i.consentDocument

/-- n.º 6: a co-owner whose consorts are all in the household needs neither income class I, nor
the consent document, nor the 5-year residence. -/
theorem coOwner_all_consorts_as_owner (i : Art5Input) (h : i.title = .coOwner)
    (hc : i.allConsortsInHousehold = true) (hp : i.forPermanentOwnHousing = true) :
    art5Eligible i = true := by
  simp [art5Eligible, h, hc, hp]

/-- On the 5th anniversary the usufructuary's condition holds and the co-owner's does not. -/
theorem five_year_asymmetry (d : Date) :
    titleAtLeastFiveYears d (addYears d 5) = true ∧
    residenceOverFiveYears d (addYears d 5) = false := by
  refine ⟨decide_eq_true (Nat.le_refl _), decide_eq_false (Nat.lt_irrefl _)⟩

/-! ## Arts. 6 n.º 1 a) and 7 — prior support and re-applications -/

structure Art7Exceptions where
  acquisitionFromLocalAdmin : Bool          -- a)
  newHousehold : Bool                       -- b)
  naturalDisasterSupport : Bool             -- c)
  problemNotSolved : Bool                   -- d) (judgment)
  previousFullyCompleted : Option Date      -- e) completion of the earlier support
  reapplication : Date

/-- Source: DLR 6/2002/A [decreto] art. 7 n.º 1 (vigor 2009-12-21). Re-application allowed despite
earlier support in cases a)–d) or when more than 10 years separate the full completion of the
earlier support and the re-application (e)). -/
def art7Exception (e : Art7Exceptions) : Bool :=
  e.acquisitionFromLocalAdmin || e.newHousehold || e.naturalDisasterSupport || e.problemNotSolved ||
  match e.previousFullyCompleted with
  | some c => decide (addYears c 10 < e.reapplication)
  | none => false

/-- Source: DLR 6/2002/A [decreto] art. 6 n.º 1 a) (vigor 2009-12-21). The prior-support bar: met
when nobody in the household has received regional housing support, or the support falls under a
cumulable exceptional regime, or under art. 7. -/
def art6aMet (priorSupport cumulableExceptionalRegime : Bool) (e : Art7Exceptions) : Bool :=
  !priorSupport || cumulableExceptionalRegime || art7Exception e

/-- Exactly 10 years after full completion is not enough under art. 7 n.º 1 e). -/
theorem tenth_anniversary_not_enough (c : Date) :
    art6aMet true false ⟨false, false, false, false, some c, addYears c 10⟩ = false := by
  have : decide (addYears c 10 < addYears c 10) = false := decide_eq_false (Nat.lt_irrefl _)
  simp [art6aMet, art7Exception, this]

/-! ## Art. 8 — presumed income -/

inductive Rebuttal where
  | student (age : Nat)      -- a)
  | militaryOrCivicService   -- b)
  | domestic                 -- c)
  | unemployed               -- d)
  deriving DecidableEq, Repr

structure Adult where
  /-- declared monthly employment/self-employment income (0 = none presented) -/
  declared : Cents
  provesDeclared : Bool
  provesIncapacity : Bool
  provesRetiredOldAgeOrInvalidity : Bool
  /-- higher income proven by the administration or the applicant -/
  provenHigher : Option Cents
  rebuttal : Option Rebuttal

/-- Source: DLR 6/2002/A [decreto] art. 8 n.º 1 (vigor 1900-01-01). The presumption applies to an
adult who presents no work income, or declares less than the SMN, and proves neither that income
nor incapacity nor old-age/invalidity retirement. -/
def presumptionApplies (smn : Cents) (a : Adult) : Bool :=
  (a.declared ≤ 0 || a.declared < smn) && !a.provesDeclared && !a.provesIncapacity &&
    !a.provesRetiredOldAgeOrInvalidity

/-- Source: DLR 6/2002/A [decreto] art. 8 n.º 2 (vigor 1900-01-01). The presumption is rebutted by
proving that the *absence* of income is due to study (age ≤ 25), military or civic service,
domestic work (only if no other member is already counted as domestic) or unemployment. -/
def rebutted (a : Adult) (domesticSlotFree : Bool) : Bool :=
  decide (a.declared ≤ 0) &&
  match a.rebuttal with
  | some (.student age) => decide (age ≤ 25)
  | some .militaryOrCivicService => true
  | some .domestic => domesticSlotFree
  | some .unemployed => true
  | none => false

/-- Source: DLR 6/2002/A [decreto] art. 8 n.os 1–2 (vigor 1900-01-01). Monthly income counted for an
adult: one regional SMN when the presumption applies and is not rebutted, unless a higher income
is proven; otherwise the declared income. -/
def countedMonthly (smn : Cents) (a : Adult) (domesticSlotFree : Bool) : Cents :=
  if presumptionApplies smn a && !rebutted a domesticSlotFree then
    match a.provenHigher with
    | some h => if h > smn then h else smn
    | none => smn
  else a.declared

/-- Source: DLR 6/2002/A [decreto] art. 8 n.º 2 c) (vigor 1900-01-01). Household computation: at
most one member is accepted as domestic (the first one listed). -/
def householdMonthly (smn : Cents) : List Adult → (domesticSlotFree : Bool) → Cents
  | [], _ => 0
  | a :: as, free =>
    let usesSlot := free && rebutted a free && a.rebuttal == some .domestic
    countedMonthly smn a free + householdMonthly smn as (free && !usesSlot)

/-- When the presumption operates, at least one SMN is counted. -/
theorem presumed_at_least_smn (smn : Cents) (a : Adult) (free : Bool)
    (h : presumptionApplies smn a = true) (hr : rebutted a free = false) :
    smn ≤ countedMonthly smn a free := by
  simp only [countedMonthly, h, hr, Bool.not_false, Bool.and_self, if_true]
  cases a.provenHigher with
  | none => exact Int.le_refl _
  | some x =>
    by_cases hx : x > smn
    · simp only [hx, if_true]; exact Int.le_of_lt hx
    · simp only [hx, if_false]; exact Int.le_refl _

/-- A 20-year-old student declaring unproven income below the SMN is presumed to earn the SMN,
while a student declaring nothing rebuts the presumption (art. 8 n.º 2 speaks of "ausência"). -/
theorem low_income_student_cannot_rebut (smn x : Cents) (hx : 0 < x) (hs : x < smn) :
    countedMonthly smn ⟨x, false, false, false, none, some (.student 20)⟩ true = smn ∧
    countedMonthly smn ⟨0, false, false, false, none, some (.student 20)⟩ true = 0 := by
  unfold Cents at *
  have h1 : ¬ x ≤ 0 := by omega
  have h2 : (0 : Int) < smn := by omega
  simp [countedMonthly, presumptionApplies, rebutted, h1, hs, h2]

/-- Two domestic members: only the first rebuts; the second is presumed at one SMN. -/
example : householdMonthly 82000 [⟨0, false, false, false, none, some .domestic⟩,
    ⟨0, false, false, false, none, some .domestic⟩] true = 82000 := by decide

/-! ## Arts. 12, 13, 16, 18 n.º 1 g) ii) — inalienability and restitution -/

/-- Source: DLR 6/2002/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). End of the 5-year
inalienability counted from completion of the works; Source: DLR 6/2002/A [decreto] art. 18 n.º 1 g)
(vigor 2009-12-21): extended by the days of suspension after the insurance was cancelled. -/
def inalienabilityEnd (completion : Date) (suspendedDays : Nat) : Date :=
  Date.addDays (addYears completion 5) suspendedDays

def inalienable (completion : Date) (suspendedDays : Nat) (d : Date) : Bool :=
  decide (d < inalienabilityEnd completion suspendedDays)

/-- Source: DLR 6/2002/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Lifting the encumbrance to sell
before the term: reimbursement of the full (updated) support, in units of 10⁻⁵ cent. -/
def restitutionBeforeTerm (updatedSupport : Cents) : Int := scaled updatedSupport 100000

/-- Source: DLR 6/2002/A [decreto] art. 16 (vigor 1900-01-01). Sale after the inalienability term:
restitution of 30 % of the (annually updated) support, in units of 10⁻⁵ cent. -/
def restitutionAfterTerm (updatedSupport : Cents) : Int := scaled updatedSupport 30000

/-- Source: DLR 6/2002/A [decreto] art. 16 (vigor 1900-01-01). Restitution due on a sale at date `d`
(art. 13 before the term, art. 16 after it). -/
def restitutionOnSale (completion : Date) (suspendedDays : Nat) (d : Date) (support : Cents) : Int :=
  if inalienable completion suspendedDays d then restitutionBeforeTerm support
  else restitutionAfterTerm support

/-- The cliff at the end of the term: a sale one day earlier costs 100 % instead of 30 %, i.e.
70 % of the support more. -/
theorem restitution_cliff (support : Cents) :
    restitutionBeforeTerm support - restitutionAfterTerm support = scaled support 70000 := by
  simp only [restitutionBeforeTerm, restitutionAfterTerm, scaled]; rw [← Int.mul_sub]; rfl

/-! ## Art. 17 — beneficiary's deadlines and insurance -/

/-- Source: DLR 6/2002/A [decreto] art. 17 n.º 1 b) (vigor 1900-01-01). Works must start within 6
months of notification of approval, unless a non-imputable impediment. -/
def startInTime (notification start : Date) (nonImputableImpediment : Bool) : Bool :=
  nonImputableImpediment || decide (start ≤ addMonths notification 6)

/-- Source: DLR 6/2002/A [decreto] art. 17 n.º 1 c) (vigor 1900-01-01). Works must be concluded
within 12 months of their start, unless a non-imputable impediment. -/
def concludedInTime (start completion : Date) (nonImputableImpediment : Bool) : Bool :=
  nonImputableImpediment || decide (completion ≤ addMonths start 12)

/-- Source: DLR 6/2002/A [decreto] art. 17 n.º 2 (vigor 1900-01-01). The insurance must cover at
least the inalienability period. -/
def insuranceSufficient (completion : Date) (suspendedDays : Nat) (insuranceEnd : Date) : Bool :=
  decide (inalienabilityEnd completion suspendedDays ≤ insuranceEnd)

/-! ## Art. 18 — sanctions -/

/-- Breaches of art. 17 n.º 1 a)–j), and false declarations. -/
inductive Breach where
  | a | b | c | d | e | f | g | h | i | j | falseDeclaration
  deriving DecidableEq, Repr

/-- Source: DLR 6/2002/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). The omission of the j)
communication counts as a false declaration for all purposes. -/
def asSanctioned : Breach → Breach
  | .j => .falseDeclaration
  | br => br

inductive Ban where
  | none | fiveYears | unlimited
  deriving DecidableEq, Repr

/-- Source: DLR 6/2002/A [decreto] art. 18 n.os 3–4 (vigor 2009-12-21). Ban on applying to other
housing programmes: 5 years for breaches of art. 17 (except j)); without time limit for false
declarations. -/
def ban (br : Breach) : Ban :=
  match asSanctioned br with
  | .falseDeclaration => .unlimited
  | .j => .none
  | _ => .fiveYears

/-- The j) omission, excluded from the 5-year ban, ends up with the unlimited one. -/
theorem omission_j_ban_unlimited : ban .j = .unlimited ∧ ban .c = .fiveYears := by decide

/-- Phase of the procedure for false declarations (art. 18 n.º 2). -/
inductive Phase where
  | instruction | decisionToPayment | afterPayment
  deriving DecidableEq, Repr

/-- Effects of a sanction; money amounts in units of 10⁻⁵ cent. -/
structure Effect where
  suspend : Bool := false
  loseRight : Bool := false
  reimburse : Int := 0
  deriving Repr

structure Amounts where
  attributed : Cents        -- support already attributed / concretized
  unexecutedWorks : Cents   -- value of planned works not executed (d))
  advancedInBreach : Cents  -- advances, in the measure of the breach (f) ii))

/-- Source: DLR 6/2002/A [decreto] art. 18 n.º 1 (vigor 2009-12-21). Consequences of breaching art. 17
n.º 1 a)–i), none in case of justo impedimento or força maior. `technicalReasons` is the d) proviso;
`insuranceNeverTaken` distinguishes g) i) (reimbursement) from g) ii) (suspension of the term,
see `inalienabilityEnd`). Constructors name the breached alínea of art. 17 n.º 1. -/
def art18n1 (br : Breach) (justImpediment technicalReasons insuranceNeverTaken : Bool)
    (m : Amounts) : Effect :=
  if justImpediment then {} else
  match br with
  | .a => { suspend := true }
  | .b => { loseRight := true }
  | .c => { loseRight := true, reimburse := scaled m.attributed 100000 }
  | .d => if technicalReasons then {} else
          { loseRight := true, reimburse := scaled m.unexecutedWorks 100000 }
  | .e => { loseRight := true, reimburse := scaled m.attributed 100000 }
  | .f | .g => { suspend := true, reimburse := scaled m.advancedInBreach 110000 }
  | .h => if insuranceNeverTaken then { reimburse := scaled m.attributed 100000 } else {}
  | .i => { reimburse := scaled m.attributed 110000 }
  | .j | .falseDeclaration => {}

/-- Source: DLR 6/2002/A [decreto] art. 18 n.º 2 (vigor 2009-12-21). Culpable false declarations:
exclusion in the instruction phase, loss of the right between decision and payment, reimbursement
plus 10 % after payment. -/
def art18n2 (culpable : Bool) (p : Phase) (attributed : Cents) : Effect :=
  if !culpable then {} else
  match p with
  | .instruction => { loseRight := true }
  | .decisionToPayment => { loseRight := true }
  | .afterPayment => { reimburse := scaled attributed 110000 }

/-- Justo impedimento voids every art. 18 n.º 1 consequence, but not the ban of n.º 4. -/
theorem just_impediment_voids_n1_not_ban (br : Breach) (t g : Bool) (m : Amounts) :
    (art18n1 br true t g m).reimburse = 0 ∧ ban .falseDeclaration = .unlimited := by
  simp [art18n1, ban, asSanctioned]

/-- Misuse of the dwelling (art. 17 i)) costs 10 % more than failing to complete the works (c)). -/
theorem misuse_dearer_than_late_completion (m : Amounts) (h : 0 < m.attributed) :
    (art18n1 .c false false false m).reimburse < (art18n1 .i false false false m).reimburse := by
  unfold Cents at *; simp [art18n1, scaled]; omega

end Law.Acts.DLR_6_2002_A.P007
