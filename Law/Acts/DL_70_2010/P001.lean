import Law.Prazos.Counting

/-!
# DL 70/2010 (condição de recursos) — batch 001: arts. 2, 4, 6, 8, 9, 12, 15, 22, 25

## Articles formalized
All nine articles; nothing is triaged.
* art. 2 n.º 4-5: the movable-property ceiling of 240 × IAS and what counts as "património mobiliário".
* art. 4: who belongs to the household (kinship, "economia comum", absences, exclusions, isolated children).
* art. 6: dependent-work income and the two exclusions (holiday work; young working students up to 14 × RMMG).
* art. 8 n.º 2: imputed capital income of 5 % of deposits and securities.
* art. 9 n.º 2-3: imputed property income of 5 % of the highest value, with the permanent-home carve-out above 450 × IAS.
* art. 12: the housing-support amount (46,36 €) and its 1/3, 2/3, full phasing.
* art. 15: 24-month inhibition after false declarations.
* art. 22: proof of income (interconnection, fallback) and the n.º 3 deadlines.
* art. 25 n.º 2-5: transitional effects.

## Modelling choices and readings
* Money is `Cents`; the 5 % imputations are kept exact in units of 10⁻⁵ cent (`Law.scaled`), as the statute gives no rounding.
* IAS and RMMG are parameters (they are not in the text).
* Art. 4 n.os 1 a) and 4, "há mais de dois anos": the union counts from the day after its second
  anniversary (`deFacto_threshold`). The other reading counts it already on the anniversary, when
  two full years have passed.
* art. 4 n.º 1 c): for minors the statute states no degree limit; we read that as "any degree" (theorem `minor_relative_any_degree`).
* art. 9 n.º 3: the 450 × IAS test and the excess both refer to the *valor patrimonial*, which we take as one input.
* art. 12 n.º 3: "1.º ano" is the first year counted from the attribution; years are 1-based inputs.
* Art. 12 n.º 2 does not say whether the 46,36 € are a value per month or per year. The other
  incomes of this module are annual. The amount is the one of the housing subsidy of Portaria
  257/2012, art. 28 n.º 1. `housingSupportValue` is the number of the text, with no period.
* Arts. 15 and 25 n.º 4: a period in months or years ends at the end of the corresponding day
  (Código Civil, art. 279 c)), so that day still counts. The other reading ends both periods the day
  before. The bar of art. 15 already covers the day of knowledge, from which the 24 months are
  counted; the other reading of "após o conhecimento do facto" starts it on the next day (art. 279
  b) of the same Código).
* Art. 25 n.º 4: the entry into force is that of art. 26, the 1st day of the 2nd month after the
  publication (16 June 2010): 1 August 2010.
* Arts. 12 and 22 have the wording of DL 166/2026, in force since 14 August 2026 but "com efeitos a
  partir de 2026-12-31". The DB already gives it as the current text.
* Art. 22 n.º 3 still speaks of the subsídio social de desemprego and of the RSI, which are no
  longer in art. 1 n.º 1. Its deadlines are kept as written.

## Findings
None.

## Left out
Arts. 2 n.º 1-3, 22 n.º 1-2 are mere statements of the general framework (the proof-method choice is
encoded, the databases involved are not); art. 25 n.º 1 (extraordinary reassessment is an
administrative act).
-/

namespace Law.Acts.DL_70_2010.P001

open Law
open Law.Prazos (addMonths)

/-! ## Date helpers (not in `Law.Common`) -/

/-- Subtract `k` days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Art. 2 — condição de recursos: património mobiliário -/

/-- Kinds of holding named in art. 2 n.º 5, plus a catch-all for securities "como tal definidos em lei" and for things
that are not movable property. -/
inductive HoldingKind
  | bankDeposit | shares | bonds | savingsCertificate | participationTitle | collectiveInvestmentUnit
  | otherSecurityDefinedByLaw
  | notMovableProperty
  deriving DecidableEq, Repr

structure Holding where
  kind : HoldingKind
  value : Cents

/-- Source: DL 70/2010 [corpo] art. 2 n.º 5 (vigor 2012-07-01). Whether a holding is "património mobiliário". -/
def isMovableProperty (h : Holding) : Bool := h.kind != .notMovableProperty

/-- Total movable property of the applicant and of every household member (art. 2 n.º 4, "do requerente e do seu
agregado familiar"), at the date of the application. -/
def movablePropertyTotal (holdings : List Holding) : Cents :=
  (holdings.filter isMovableProperty).foldl (fun s h => s + h.value) 0

/-- Source: DL 70/2010 [corpo] art. 2 n.º 4 (vigor 2012-07-01). The right depends on the household's movable property at
the date of the application not exceeding 240 × IAS (`ias` is the IAS in cents). -/
def movablePropertyWithinLimit (ias : Cents) (holdings : List Holding) : Bool :=
  decide (movablePropertyTotal holdings ≤ 240 * ias)

/-- The limit is inclusive: exactly 240 IAS passes, one cent more fails. -/
theorem movable_limit_cliff (ias : Cents) :
    movablePropertyWithinLimit ias [⟨.bankDeposit, 240 * ias⟩] = true ∧
    movablePropertyWithinLimit ias [⟨.bankDeposit, 240 * ias + 1⟩] = false := by
  simp [movablePropertyWithinLimit, movablePropertyTotal, isMovableProperty]
  omega

/-- Non-movable items never affect the test. -/
theorem non_movable_ignored (ias : Cents) (hs : List Holding) (v : Cents) :
    movablePropertyWithinLimit ias (⟨.notMovableProperty, v⟩ :: hs) = movablePropertyWithinLimit ias hs := by
  simp [movablePropertyWithinLimit, movablePropertyTotal, isMovableProperty]

/-! ## Art. 4 — agregado familiar -/

/-- Basis of a relationship by blood or affinity. A de facto union is equated to affinity only when it lasts more than
two years (n.º 4); `since` is the day the union began. -/
inductive Basis
  | consanguinity | marriageAffinity | deFactoAffinity (since : Date)
  deriving DecidableEq, Repr

inductive Kinship
  /-- n.º 1 a): spouse. -/
  | spouse
  /-- n.º 1 a): person in de facto union since that day. -/
  | deFacto (since : Date)
  /-- n.º 1 b), c): relative or in-law; `adult` = maior; `degree` = grau (linha recta or colateral). -/
  | relative (adult : Bool) (basis : Basis) (degree : Nat)
  /-- n.º 1 d), e): adopters, guardians, persons entrusted by decision, adoptees, wards, entrusted children. -/
  | guardianship
  /-- anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Source: DL 70/2010 [corpo] art. 4 n.º 1 a) and n.º 4 (vigor 2017-07-29). On the day `d`, the de
facto union that began on `since` has lasted more than two years. -/
def deFactoOverTwoYears (d since : Date) : Bool := decide (addMonths since 24 < d)

/-- Source: DL 70/2010 [corpo] art. 4 n.º 4 (vigor 2017-07-29). Affinity on the day `d`, including
the de facto union of more than two years. -/
def basisHolds (d : Date) : Basis → Bool
  | .consanguinity => true
  | .marriageAffinity => true
  | .deFactoAffinity since => deFactoOverTwoYears d since

/-- Source: DL 70/2010 [corpo] art. 4 n.º 1 (vigor 2017-07-29). The kinship list on the day `d`:
spouse or partner of more than two years; adult relatives and in-laws up to 3rd degree; minor
relatives and in-laws; guardianship relations. -/
def kinQualifies (d : Date) : Kinship → Bool
  | .spouse => true
  | .deFacto since => deFactoOverTwoYears d since
  | .relative adult b degree => basisHolds d b && (!adult || decide (degree ≤ 3))
  | .guardianship => true
  | .other => false

/-- Facts about one candidate member, as at the declaration date. -/
structure Person where
  kin : Kinship
  /-- "comunhão de mesa e habitação" (n.º 2). -/
  sharesTableAndHome : Bool
  /-- "vivência comum de entreajuda e partilha de recursos" (n.º 2). -/
  mutualHelp : Bool
  /-- Was in economia comum before the current absence. -/
  wasInEconomiaComum : Bool
  /-- Days of the current displacement, if the person is away (n.º 3). -/
  absenceDays : Option Nat
  /-- Absence due to health, study, vocational training or work (n.º 3). -/
  absenceJustified : Bool
  /-- n.º 8 a): contractual bond (sublease, lodging) implying shared residence. -/
  contractualBond : Bool
  /-- n.º 8 b): obligation to live together due to work for a household member. -/
  labourCohabitation : Bool
  /-- n.º 8 c): shared living only for transitory purposes. -/
  transitoryPurpose : Bool
  /-- n.º 8 d): physical or psychological coercion, or conduct against self-determination. -/
  coercion : Bool

/-- Source: DL 70/2010 [corpo] art. 4 n.º 2-3 (vigor 2017-07-29). Economia comum: shared table and home with mutual help;
kept during an absence of at most 30 days, or longer if due to health, study, training or work. -/
def economiaComum (p : Person) : Bool :=
  (p.sharesTableAndHome && p.mutualHelp) ||
  (p.wasInEconomiaComum &&
    match p.absenceDays with
    | none => false
    | some d => decide (d ≤ 30) || p.absenceJustified)

/-- Source: DL 70/2010 [corpo] art. 4 n.º 8 (vigor 2017-07-29). Any of the four situations removes the person from the household. -/
def excluded (p : Person) : Bool :=
  p.contractualBond || p.labourCohabitation || p.transitoryPurpose || p.coercion

/-- Source: DL 70/2010 [corpo] art. 4 n.º 1-4, 8 (vigor 2017-07-29). A person other than the holder
is a household member on the day `d` iff the kinship qualifies, they live in economia comum and no
n.º 8 exclusion applies. -/
def isMember (d : Date) (p : Person) : Bool :=
  kinQualifies d p.kin && economiaComum p && !excluded p

/-- Source: DL 70/2010 [corpo] art. 4 n.º 5-6 (vigor 2017-07-29). The household (besides the holder). A child holder in
an institution is an isolated person (no members). Each candidate's situation is evaluated at the declaration date `d`. -/
def householdMembers (holderChildInInstitution : Bool) (candidates : List (Date → Person)) (d : Date) : List Person :=
  if holderChildInInstitution then [] else (candidates.map (fun f => f d)).filter (isMember d)

/-- Source: DL 70/2010 [corpo] art. 4 n.º 7 (vigor 2017-07-29). One person (identified by `Nat`) cannot belong to two
distinct households of the same holder. -/
def noDoubleMembership (households : List (List Nat)) : Prop :=
  households.Pairwise (fun a b => ∀ x, x ∈ a → x ∉ b)

/-- An n.º 8 exclusion prevails over every kinship, spouse included. -/
theorem excluded_never_member (d : Date) (p : Person) (h : excluded p = true) :
    isMember d p = false := by
  simp [isMember, h]

/-- In a union since 1 March 2024, the partner is not a member on the second anniversary, and is one
on the next day and ten days later (given economia comum). -/
theorem deFacto_threshold :
    [1, 2, 11].map (fun d => kinQualifies ⟨2026, 3, d⟩ (.deFacto ⟨2024, 3, 1⟩)) =
      [false, true, true] := by decide

/-- A minor relative qualifies at any degree, an adult only up to the 3rd (reading of n.º 1 b) vs c)). -/
theorem minor_relative_any_degree (d : Date) (b : Basis) (hb : basisHolds d b = true) (n : Nat) :
    kinQualifies d (.relative false b n) = true ∧
    (kinQualifies d (.relative true b n) = true ↔ n ≤ 3) := by
  simp [kinQualifies, hb]

/-- A de facto union of two years or less does not create affinity, so in-laws via that partner do
not qualify. -/
theorem short_deFacto_affines_out (d since : Date) (h : d ≤ addMonths since 24) (adult : Bool)
    (n : Nat) : kinQualifies d (.relative adult (.deFactoAffinity since) n) = false := by
  have h' : ¬ addMonths since 24 < d := Nat.not_lt.mpr h
  simp [kinQualifies, basisHolds, deFactoOverTwoYears, h']

/-- A child holder in an institution has an empty household whatever the candidates. -/
theorem institutionalised_isolated (cs : List (Date → Person)) (d : Date) :
    householdMembers true cs d = [] := by
  simp [householdMembers]

/-! ## Art. 6 — rendimentos de trabalho dependente -/

/-- Benefits for which the student-worker exclusion of art. 6 n.º 2 b) is stated. -/
inductive Benefit
  | abonoDeFamilia | bolsaEnsinoSuperior | pensaoSobrevivencia | other
  deriving DecidableEq, Repr

/-- Source: DL 70/2010 [corpo] art. 6 n.º 2 (vigor 2023-05-01). Whether n.º 1 is disapplied: a) young people's holiday work
(`holidayWork`); b) young working students aged at most 27, with annual amount at most 14 × RMMG, for abono de família,
bolsas de ensino superior and pensões de sobrevivência only. `rmmg` is the monthly minimum wage in cents. -/
def dependentWorkExcluded (rmmg : Cents) (holidayWork : Bool) (workingStudent : Bool) (age : Nat)
    (benefit : Benefit) (annualGross : Cents) : Bool :=
  holidayWork ||
  (workingStudent && decide (age ≤ 27) && benefit != .other && decide (annualGross ≤ 14 * rmmg))

/-- Source: DL 70/2010 [corpo] art. 6 n.º 1-2 (vigor 2023-05-01). Dependent-work income counted: the annual gross amount
(as defined by the IRS Code) unless the n.º 2 exclusion applies. -/
def dependentWorkIncome (rmmg : Cents) (holidayWork workingStudent : Bool) (age : Nat) (benefit : Benefit)
    (annualGross : Cents) : Cents :=
  if dependentWorkExcluded rmmg holidayWork workingStudent age benefit annualGross then 0 else annualGross

/-- Cliff: a qualifying student-worker at 14 × RMMG counts nothing; one cent above counts the whole amount, not only the excess. -/
theorem student_worker_cliff (rmmg : Int) (age : Nat) (ha : age ≤ 27) :
    dependentWorkIncome rmmg false true age .abonoDeFamilia (14 * rmmg) = 0 ∧
    dependentWorkIncome rmmg false true age .abonoDeFamilia (14 * rmmg + 1) = 14 * rmmg + 1 := by
  simp [dependentWorkIncome, dependentWorkExcluded, ha]
  intro h
  have h' : (14 * rmmg + 1 : Int) ≤ 14 * rmmg := h
  omega

/-- The student-worker exclusion does not apply to benefits other than the three named. -/
theorem student_exclusion_only_named (rmmg : Cents) (age : Nat) (g : Cents) :
    dependentWorkIncome rmmg false true age .other g = g := by
  simp [dependentWorkIncome, dependentWorkExcluded]

/-! ## Art. 8 — rendimentos de capitais -/

/-- Source: DL 70/2010 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Household capital income, in units of 10⁻⁵ cent: if the
declared income is below 5 % of the deposits and securities held on 31 December, the 5 % amount is taken instead. -/
def capitalIncomeScaled (declared : Cents) (holdingsAt31Dec : Cents) : Int :=
  if scaled declared 100000 < scaled holdingsAt31Dec 5000 then scaled holdingsAt31Dec 5000
  else scaled declared 100000

/-- The counted income is never below the declared one nor below 5 % of the holdings, and equals one of the two. -/
theorem capitalIncome_bounds (d h : Cents) :
    capitalIncomeScaled d h ≥ scaled d 100000 ∧ capitalIncomeScaled d h ≥ scaled h 5000 ∧
    (capitalIncomeScaled d h = scaled d 100000 ∨ capitalIncomeScaled d h = scaled h 5000) := by
  unfold capitalIncomeScaled scaled
  split <;> omega

/-! ## Art. 9 — rendimentos prediais -/

/-- Highest of the values appearing in the property booklet, the matricial certificate or the acquisition document
(art. 9 n.º 2). -/
def highestValue (values : List Cents) : Cents := values.foldl max 0

/-- Source: DL 70/2010 [corpo] art. 9 n.º 2 (vigor 2012-07-01). Imputed property income (10⁻⁵ cent): 5 % of the highest
recorded value at 31 December. -/
def imputedPropertyIncome (values : List Cents) : Int := scaled (highestValue values) 5000

/-- Source: DL 70/2010 [corpo] art. 9 n.º 3 (vigor 2012-07-01). Imputed income for the permanent home: nothing, unless its
valor patrimonial exceeds 450 × IAS, in which case 5 % of the excess. -/
def imputedPermanentHome (ias : Cents) (valorPatrimonial : Cents) : Int :=
  if 450 * ias < valorPatrimonial then scaled (valorPatrimonial - 450 * ias) 5000 else 0

/-- Source: DL 70/2010 [corpo] art. 9 n.º 2-3 (vigor 2012-07-01). Property income counted for one property (10⁻⁵ cent):
the rents received, or the imputed amount when there are no rents or they are lower. The imputed amount is the n.º 3
amount for the permanent home and the n.º 2 amount otherwise. -/
def propertyIncome (ias : Cents) (permanentHome : Bool) (rents : Cents) (values : List Cents)
    (valorPatrimonial : Cents) : Int :=
  let imputed := if permanentHome then imputedPermanentHome ias valorPatrimonial else imputedPropertyIncome values
  max (scaled rents 100000) imputed

/-- The permanent-home imputation is zero up to and including 450 × IAS. -/
theorem permanent_home_zero_below (ias v : Int) (h : v ≤ 450 * ias) : imputedPermanentHome ias v = 0 := by
  unfold imputedPermanentHome; simp [Int.not_lt.mpr h]

/-- No cliff: just above the ceiling, the imputed income is only 5 % of the excess (here: of one cent). -/
theorem permanent_home_no_cliff (ias : Int) : imputedPermanentHome ias (450 * ias + 1) = 5000 := by
  simp only [imputedPermanentHome, scaled]
  have hc : 450 * ias < 450 * ias + 1 := by omega
  rw [if_pos hc]; omega

/-- For the same valor patrimonial and recorded value equal to it, the permanent home is never imputed more than
another property. -/
theorem permanent_home_le_other (ias v : Int) (hv : 0 ≤ v) (hi : 0 ≤ ias) :
    imputedPermanentHome ias v ≤ imputedPropertyIncome [v] := by
  simp only [imputedPermanentHome, imputedPropertyIncome, highestValue, scaled, List.foldl]
  rw [Int.max_eq_right hv]
  by_cases hc : 450 * ias < v
  · rw [if_pos hc]; omega
  · rw [if_neg hc]; omega

/-! ## Art. 12 — apoios à habitação -/

/-- Source: DL 70/2010 [corpo] art. 12 n.º 2 (vigor 2026-08-14). The value of public housing
support, 46,36 €, in cents; the article does not say for which period. -/
def housingSupportValue : Cents := 4636

/-- Source: DL 70/2010 [corpo] art. 12 n.º 3 (vigor 2026-08-14). Phasing in thirds: 1 in year 1, 2 in year 2, 3 (full) from
year 3. `year` is 1-based. -/
def housingThirds (year : Nat) : Nat := if year ≤ 1 then 1 else if year = 2 then 2 else 3

/-- Source: DL 70/2010 [corpo] art. 12 n.º 4 (vigor 2026-08-14). Year counted for the phasing: the year since the benefit's
attribution, or, if the housing support was granted later, the year since the housing support's attribution. -/
def phasingYear (yearSinceBenefit yearSinceHousing : Nat) (housingGrantedLater : Bool) : Nat :=
  if housingGrantedLater then yearSinceHousing else yearSinceBenefit

/-- Source: DL 70/2010 [corpo] art. 12 n.º 2-4 (vigor 2026-08-14). Housing support counted in household income, in units
of one third of a cent (so that 1/3 and 2/3 are exact): `46,36 € × thirds`. -/
def housingIncomeThirdCents (yearSinceBenefit yearSinceHousing : Nat) (housingGrantedLater : Bool) : Int :=
  housingSupportValue * (housingThirds (phasingYear yearSinceBenefit yearSinceHousing housingGrantedLater))

theorem housingThirds_monotone (a b : Nat) (h : a ≤ b) : housingThirds a ≤ housingThirds b := by
  unfold housingThirds
  by_cases h1 : a ≤ 1 <;> by_cases h2 : a = 2 <;> by_cases h3 : b ≤ 1 <;> by_cases h4 : b = 2 <;> simp [h1, h2, h3, h4] <;> omega

/-- From the third year on the full amount is counted: 3 thirds of 46,36 € = 4636 cents × 3. -/
theorem housing_full_from_year3 (y : Nat) (h : 3 ≤ y) : housingThirds y = 3 := by
  unfold housingThirds
  by_cases h1 : y ≤ 1 <;> by_cases h2 : y = 2 <;> simp [h1, h2] <;> omega

/-! ## Art. 15 — falsas declarações -/

/-- Source: DL 70/2010 [corpo] art. 15 (vigor 1900-01-01). Person is barred from all benefits of the decree-law for 24 months
from the day the fact became known, when a false declaration on the means test led or could lead to an undue grant or payment. -/
def inhibited (falseDeclaration ledOrCouldLeadToUndue : Bool) (knownOn today : Date) : Bool :=
  falseDeclaration && ledOrCouldLeadToUndue && decide (knownOn ≤ today) &&
    decide (today ≤ addMonths knownOn 24)

/-- The bar of a fact known on 15 March 2025 covers 15 March 2027 and ends with that day. -/
theorem inhibition_last_day :
    [15, 16].map (fun d => inhibited true true ⟨2025, 3, 15⟩ ⟨2027, 3, d⟩) = [true, false] := by
  decide

/-- Without a false declaration, or without possible undue benefit, there is no bar. -/
theorem no_inhibition_without_conditions (k t : Date) :
    inhibited false true k t = false ∧ inhibited true false k t = false := by
  simp [inhibited]

/-! ## Art. 22 — prova de rendimentos -/

inductive ProofMethod
  /-- Data interconnection between social security and tax databases (n.º 1) or other services (n.º 4). -/
  | interconnection
  /-- The managing entity requests the proofs it deems indispensable (n.º 2). -/
  | entityRequestsProofs
  /-- Statute is silent on the alternative (n.º 4 "sempre que possível"). -/
  | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 70/2010 [corpo] art. 22 n.º 1-2 (vigor 2026-08-14). Declared income of benefits in art. 1 n.º 1 a): proved by
interconnection; if impossible, the managing entity requests proofs. -/
def incomeProofMethodMain (interconnectionPossible : Bool) : ProofMethod :=
  if interconnectionPossible then .interconnection else .entityRequestsProofs

/-- Source: DL 70/2010 [corpo] art. 22 n.º 4 (vigor 2026-08-14). Remaining proofs: by interconnection whenever possible. -/
def incomeProofMethodOther (interconnectionPossible : Bool) : ProofMethod :=
  if interconnectionPossible then .interconnection else .unspecified

/-- Benefits for the n.º 3 deadlines. -/
inductive OngoingBenefit
  | familyChargesOrSocialUnemployment | rsi
  deriving DecidableEq, Repr

/-- Source: DL 70/2010 [corpo] art. 22 n.º 3 (vigor 2026-08-14). Last day to prove the incomes in art. 3 n.º 1 c) and g) for
ongoing benefits: 31 December 2010 for family-charge benefits and subsídio social de desemprego; 30 days before the annual
renewal for RSI. -/
def ongoingProofDeadline (b : OngoingBenefit) (annualRenewal : Date) : Date :=
  match b with
  | .familyChargesOrSocialUnemployment => ⟨2010, 12, 31⟩
  | .rsi => subDays annualRenewal 30

/-- Proof is in time on or before the deadline. -/
def proofInTime (b : OngoingBenefit) (annualRenewal submitted : Date) : Bool :=
  decide (submitted ≤ ongoingProofDeadline b annualRenewal)

/-- The RSI deadline falls strictly before the renewal date. -/
theorem rsi_deadline_before_renewal :
    ongoingProofDeadline .rsi ⟨2026, 5, 10⟩ = ⟨2026, 4, 10⟩ := by decide

/-! ## Art. 25 — produção de efeitos -/

/-- Source: DL 70/2010 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Changes from the extraordinary reassessment take effect on the
1st day of the month following the reassessment date. -/
def reassessmentEffectDate (reassessed : Date) : Date :=
  if reassessed.m = 12 then ⟨reassessed.y + 1, 1, 1⟩ else ⟨reassessed.y, reassessed.m + 1, 1⟩

theorem reassessment_effect_after (t : Date) (hd : t.d ≤ 31) :
    t.key < (reassessmentEffectDate t).key ∧ (reassessmentEffectDate t).d = 1 := by
  by_cases h : t.m = 12 <;> simp [reassessmentEffectDate, h, Date.key] <;> omega

/-- Source: DL 70/2010 [corpo] art. 25 n.º 3 (vigor 1900-01-01). The maternity support under Lei 13/2003 art. 11 continues to the
end of the attribution period, unless the right to RSI ceases earlier (then it ends on that date). -/
def maternitySupportMaintained (today endOfPeriod : Date) (rsiCeasedOn : Option Date) : Bool :=
  decide (today ≤ endOfPeriod) &&
  match rsiCeasedOn with
  | none => true
  | some c => decide (today < c)

/-- Source: DL 70/2010 [corpo] art. 26 (vigor 1900-01-01). Entry into force: the 1st day of the 2nd
month after the publication, which was on 16 June 2010. -/
def entryIntoForce : Date := ⟨2010, 8, 1⟩

/-- Source: DL 70/2010 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Regular supports under Lei 13/2003
art. 19 continue until the insertion programme is renewed and in no case beyond one year from the
entry into force of the decree-law. -/
def regularSupportsMaintained (today programmeRenewal : Date) : Bool :=
  decide (today < programmeRenewal) && decide (today ≤ addMonths entryIntoForce 12)

/-- Source: DL 70/2010 [corpo] art. 25 n.º 5 (vigor 1900-01-01). Ongoing parental social subsidies continue to the end of their period. -/
def parentalSubsidyMaintained (today endOfPeriod : Date) : Bool := decide (today ≤ endOfPeriod)

/-- The n.º 4 supports never go beyond 1 August 2011, even if the programme is not renewed. -/
theorem regular_supports_capped (t r : Date) (h : regularSupportsMaintained t r = true) :
    t ≤ ⟨2011, 8, 1⟩ := by
  simp [regularSupportsMaintained] at h
  exact h.2

/-- An early cessation of RSI ends the maternity support before the end of the period. -/
theorem maternity_ends_on_rsi_cessation (t e c : Date) (h : ¬ t < c) :
    maternitySupportMaintained t e (some c) = false := by
  simp [maternitySupportMaintained, h]

end Law.Acts.DL_70_2010.P001
