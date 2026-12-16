import Law.Common

/-!
# DL 39/2001 (programa SOLARH): definitions, access conditions, cost ceilings, loan conditions, use of the
# dwellings, periodic income control, inalienability and its lifting, false declarations

## Articles formalized
* art. 2 d), e): household membership (cohabitation + qualifying relationship, collateral kin up to the 3rd degree)
  and the gross annual income (sum of all incomes except family benefits and study grants).
* art. 4 n.ºs 1-4: access conditions for the three categories of art. 1 n.º 1 (owner-occupiers, social entities,
  private owners of vacant dwellings), including the five-year ownership rule and its succession/donation exceptions.
* art. 9 n.ºs 1-4: cost ceiling (2400 contos per dwelling, times the number of dwellings, +25 % per dwelling when the
  candidate's share of common-part works exceeds half the ceiling) and the 6/12-month start/finish deadlines.
* art. 10 n.ºs 1-3: maximum loan, 30 % advance, reference instalment Pmr = Ve/(8 × 12), the renda-apoiada floor and
  option for owner-occupiers, the 30-year term cap, and the fixed 8-year term for categories b) and c).
* art. 12 n.ºs 1-4, 7: permitted uses, four-month letting deadline for vacant dwellings, ban on letting to close kin,
  refund (outstanding × inflation + 20 %) on misuse.
* art. 13 n.ºs 1-3: biennial income declaration, 30-day term after notice, refund updated by inflation on default.
* art. 14 n.ºs 1-2: inalienability for 5 years (own dwelling) or 8 years (let dwellings); 8-year rent regime.
* art. 15 n.ºs 1, 2, 5: alienation during the inalienability period only against refund
  (loan × inflation + 20 % − instalments paid), 30-day prior request, exception for transfers between co-owners.
* art. 24: false declarations → immediate payment of the outstanding amount × inflation + 20 %.

## Modelling choices and readings
* Money is kept in **escudos** (`Int`), the unit of the statute (1 conto = 1000 escudos); no euro conversion is made.
* Inflation (art. 2 f)) is an input in milli-percent (`Rate`, 1 % = 1000), already cumulated over whatever period the
  article prescribes. "Actualizado … e acrescido de 20 %" is computed exactly as `x × (100000 + i) × 120`, i.e. in
  units of 10⁻⁷ escudo; the statute gives no rounding rule.
* Periods are counted in whole months / years / days elapsed since the trigger the statute names (contract date,
  completion of works, notification); these elapsed counts are inputs.
* Pmr = Ve / 96 is never divided: comparisons use `96 × p` against `Ve`. The number of instalments is
  ⌈Ve / p⌉; the 30-year cap (art. 10 n.º 2 c)) is `Ve ≤ 360 × p`.
* Art. 10 n.º 2 b): the borrower may choose any instalment between the renda-apoiada instalment and Pmr (both ends
  included; Pmr itself is the default the borrower "may" depart from). When Pmr equals the renda-apoiada instalment
  neither a) nor b) applies and the instalment is Pmr.
* Art. 9 n.º 3: "custo das mesmas a cargo do candidato ultrapasse metade do limite" is a strict comparison with the
  ceiling from n.ºs 1-2; the surcharge is 25 % of the n.º 1 value (600 000 escudos) per dwelling financed.
* Art. 15 n.º 1 is read with the deduction applied after the update and the 20 % (the order of the words);
  `refund15_alt` is the other reading (deduction first), and `refund15_readings_differ` gives the exact gap.
* Judgement calls ("casos excepcionais devidamente justificados e aceites pelo INH") are `Bool` inputs.

## Notes (not findings)
* Art. 10 n.º 2 a) refers to "rendimentos referidos na alínea d) do artigo 2.º"; the income definition is in
  alínea e) (alínea d) defines the household). Read either way the renda-apoiada instalment is computed on the
  household's income, which is an input here; no rule changes.
* Art. 10 n.º 2 b) vs c): when the renda-apoiada instalment is below Ve/360, choosing it would breach the 30-year
  cap, so that option is not available (`renda_option_can_breach_30y_cap`); "nunca podendo" settles it.
* Under art. 15 n.º 1 (word-order reading), lawful early alienation costs more than the misuse refund of art. 12
  n.º 7 or the false-declaration payment of art. 24 on the same loan whenever instalments were paid
  (`refund15_exceeds_misuse_refund`). These sanction different conduct and the ónus still blocks the sale, so this
  is a design asymmetry, not a loophole.
* Art. 14 n.º 1: the 5-year inalienability of an own dwelling can end long before the loan (up to 30 years,
  art. 10 n.º 2 c)) is repaid (`onus_shorter_than_loan_possible`); art. 12 n.º 7 still applies to misuse.

## Left out
* Art. 2 a), b), c), f): pure pointers to other acts / technical standards (inputs here).
* Art. 12 n.ºs 5-6, art. 14 n.ºs 3-5, art. 15 n.ºs 3-4: documentary and registration procedure with no decidable
  condition beyond what is encoded.
-/

namespace Law.Acts.DL_39_2001.P007

open Law

/-! ## Art. 1 n.º 1 categories (used throughout) -/

/-- Source: DL 39/2001 [corpo] art. 1 n.º 1 (vigor 1900-01-01). The three beneficiary categories a), b), c). -/
inductive Category
  | ownerOccupier   -- a) habitação própria permanente
  | socialEntity    -- b) municípios, IPSS, PCUPA, cooperativas (devolutas)
  | privateOwner    -- c) pessoas singulares proprietárias de habitações devolutas
  deriving DecidableEq, Repr

/-! ## Art. 2 d), e) -/

/-- Relationship of a person to the household nucleus (art. 2 d)). Degrees are counted as in civil law. -/
inductive Relation
  | spouse
  | defactoPartner          -- condições análogas às dos cônjuges (CC art. 2020.º)
  | kinStraight (deg : Nat) -- parentes na linha recta
  | kinCollateral (deg : Nat)
  | affineStraight (deg : Nat)
  | affineCollateral (deg : Nat)
  | legalDuty               -- obrigação legal de convivência ou de alimentos
  | other
  deriving DecidableEq, Repr

/-- Kin or in-laws in the straight line, or up to the 3rd collateral degree (art. 2 d); also art. 12 n.º 4). -/
def closeKin : Relation → Bool
  | .kinStraight _ | .affineStraight _ => true
  | .kinCollateral d | .affineCollateral d => d ≤ 3
  | _ => false

/-- Source: DL 39/2001 [corpo] art. 2 d) (vigor 1900-01-01). A person belongs to the household iff they live in
"comunhão de mesa e habitação" and are spouse/partner, close kin or in-law, or owed cohabitation/maintenance by law. -/
def householdMember (sharesTableAndHome : Bool) (r : Relation) : Bool :=
  sharesTableAndHome &&
    (match r with
     | .spouse | .defactoPartner | .legalDuty => true
     | .other => false
     | r => closeKin r)

/-- Kinds of income items for art. 2 e). -/
inductive IncomeKind
  | work | pension | other
  | familyBenefit   -- prestações familiares (DL 133-B/97 art. 4 n.º 1)
  | studyGrant      -- bolsas de estudo
  deriving DecidableEq, Repr

/-- Source: DL 39/2001 [corpo] art. 2 e) (vigor 1900-01-01). Gross annual income of the previous calendar year:
sum of all items of all household members, without deductions, except family benefits and study grants. -/
def grossAnnualIncome : List (IncomeKind × Int) → Int
  | [] => 0
  | (k, v) :: rest =>
      (if k = .familyBenefit ∨ k = .studyGrant then 0 else v) + grossAnnualIncome rest

theorem excluded_items_ignored (items : List (IncomeKind × Int)) (v : Int) :
    grossAnnualIncome ((.familyBenefit, v) :: items) = grossAnnualIncome items ∧
    grossAnnualIncome ((.studyGrant, v) :: items) = grossAnnualIncome items := by
  simp [grossAnnualIncome]

theorem collateral_fourth_degree_excluded :
    householdMember true (.kinCollateral 4) = false ∧ householdMember true (.kinCollateral 3) = true := by
  decide

/-! ## Art. 4 — access conditions -/

/-- How the dwelling reached the current owner(s), for art. 4 n.º 2. -/
inductive Transmission
  | ordinary
  /-- succession to members who lived there with the deceased, who had owned it for `deceasedYears` -/
  | succession (cohabitedWithDeceased : Bool) (deceasedYears : Nat)
  /-- donation; donor is in the household at application date and had owned it for `donorYears` -/
  | donation (donorInHousehold : Bool) (donorYears : Nat)
  deriving DecidableEq, Repr

/-- Situation of a category a) household at the date of application. Quotas in milli-percent (100 % = 100000). -/
structure ApplicantA where
  yearsOwnedByHousehold : Nat
  transmission : Transmission
  /-- largest share any member holds in another dwelling (0 if none) -/
  maxOtherDwellingQuota : Rate
  receivesRealEstateIncome : Bool
  hasOngoingWorksLoan : Bool

/-- Source: DL 39/2001 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The five-year ownership period of n.º 1 a) is
waived for succession (heirs who lived there, deceased owner ≥ 5 years) or donation (donor in household, ≥ 5 years). -/
def ownershipPeriodMet (a : ApplicantA) : Bool :=
  a.yearsOwnedByHousehold ≥ 5 ||
    (match a.transmission with
     | .ordinary => false
     | .succession c y => c && y ≥ 5
     | .donation d y => d && y ≥ 5)

/-- Source: DL 39/2001 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Access for category a): a) ownership ≥ 5 years
(subject to n.º 2), b) no member owns another dwelling wholly or in a share above 25 %, nor any real-estate income,
c) no ongoing loan for works on the dwelling. -/
def eligibleA (a : ApplicantA) : Bool :=
  ownershipPeriodMet a && decide (a.maxOtherDwellingQuota ≤ 25000) && !a.receivesRealEstateIncome &&
    !a.hasOngoingWorksLoan

/-- Source: DL 39/2001 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Category b) entities: full ownership or surface
right over the building or dwelling. -/
def eligibleB (fullOwnership surfaceRight : Bool) : Bool := fullOwnership || surfaceRight

/-- Source: DL 39/2001 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Category c) owners: full ownership or surface right
over building AND dwelling, and at least one let dwelling in the building whose rent was (or could be) subject to
extraordinary correction under Lei 46/85. -/
def eligibleC (titleOverBuilding titleOverDwelling extraordinaryCorrectionLease : Bool) : Bool :=
  titleOverBuilding && titleOverDwelling && extraordinaryCorrectionLease

theorem quota_cliff_at_25 (a : ApplicantA) (h1 : ownershipPeriodMet a = true)
    (h2 : a.receivesRealEstateIncome = false) (h3 : a.hasOngoingWorksLoan = false) :
    eligibleA { a with maxOtherDwellingQuota := 25000 } = true ∧
    eligibleA { a with maxOtherDwellingQuota := 25001 } = false := by
  have e : ∀ q, ownershipPeriodMet { a with maxOtherDwellingQuota := q } = true := fun _ => h1
  constructor <;> simp only [eligibleA, e] <;> simp [h2, h3]

/-- A heir who owned the dwelling for 0 years can still qualify under n.º 2 a). -/
theorem succession_waives_period :
    ownershipPeriodMet ⟨0, .succession true 5, 0, false, false⟩ = true ∧
    ownershipPeriodMet ⟨0, .succession false 5, 0, false, false⟩ = false := by decide

/-! ## Art. 9 — cost ceilings and deadlines -/

/-- Source: DL 39/2001 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Ceiling per dwelling: 2400 contos, in escudos. -/
def ceilingPerDwelling : Int := 2400 * 1000

/-- Source: DL 39/2001 [corpo] art. 9 n.ºs 1-3 (vigor 1900-01-01). Maximum cost of works. Categories b), c) with
several dwellings in the same building: n.º 1 value × number of dwellings (n.º 2). If the candidate's share of
common-part works (horizontal property) exceeds half that ceiling, +25 % of the n.º 1 value per dwelling (n.º 3). -/
def costCeiling (cat : Category) (dwellings : Nat) (commonWorks : Bool) (commonShare : Int) : Int :=
  let n : Int := if cat = .ownerOccupier then 1 else max (dwellings : Int) 1
  let base := ceilingPerDwelling * n
  if commonWorks ∧ commonShare * 2 > base then base + n * (ceilingPerDwelling / 4) else base

/-- The n.º 3 increment is a cliff: one escudo more of common-part cost raises the ceiling by 600 000 escudos per
dwelling. -/
theorem ceiling_cliff (cat : Category) (d : Nat) (hd : 1 ≤ d) :
    let n : Int := if cat = .ownerOccupier then 1 else (d : Int)
    costCeiling cat d true (ceilingPerDwelling * n / 2) = ceilingPerDwelling * n ∧
    costCeiling cat d true (ceilingPerDwelling * n / 2 + 1) = ceilingPerDwelling * n + n * 600000 := by
  have hmax : max (d : Int) 1 = d := by omega
  cases cat <;> simp [costCeiling, ceilingPerDwelling, hmax] <;> omega

/-- Source: DL 39/2001 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Works must start within 6 months and be finished
within 12 months of the loan contract, unless an exceptional case is justified and accepted by the INH. -/
def worksTimely (monthsToStart monthsToFinish : Nat) (exceptionAccepted : Bool) : Bool :=
  exceptionAccepted || (monthsToStart ≤ 6 && monthsToFinish ≤ 12)

/-! ## Art. 10 — loan conditions -/

/-- Source: DL 39/2001 [corpo] art. 10 n.º 1 a), b) (vigor 1900-01-01). Loan at most the cost ceiling of art. 9;
an advance at the contract of at most 30 % of the cost of works. -/
def loanTermsOk (loan ceiling advance worksCost : Int) : Bool :=
  decide (loan ≤ ceiling) && decide (0 ≤ advance) && decide (advance * 100 ≤ 30 * worksCost)

/-- Source: DL 39/2001 [corpo] art. 10 n.º 1 c) (vigor 1900-01-01). Reference term Pr = 8 years, i.e. 96 monthly
instalments; Pmr = Ve / 96 (kept undivided). -/
def referenceMonths : Int := 8 * 12

/-- Source: DL 39/2001 [corpo] art. 10 n.º 2 a)-c) (vigor 1900-01-01). Admissible monthly instalment `p` for a
category a) loan `ve` when the renda-apoiada initial instalment is `r`: if Pmr < r then p = r; if Pmr > r the
borrower may pick r or anything up to Pmr; if equal, Pmr. In all cases the term ⌈ve/p⌉ ≤ 360 months (30 years). -/
def admissibleInstalmentA (ve r p : Int) : Prop :=
  0 < p ∧ ve ≤ 360 * p ∧
    (if ve < referenceMonths * r then p = r
     else if ve > referenceMonths * r then r ≤ p ∧ referenceMonths * p ≤ ve
     else referenceMonths * p = ve)

/-- Source: DL 39/2001 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Categories b), c): instalment = Pmr, term 8 years. -/
def admissibleInstalmentBC (ve p : Int) : Prop := referenceMonths * p = ve

/-- When the renda-apoiada floor applies (n.º 2 a)), the loan is repaid in fewer than 96 instalments. -/
theorem floor_shortens_term (ve r p : Int) (h : admissibleInstalmentA ve r p) (hlt : ve < referenceMonths * r) :
    ve < referenceMonths * p := by
  unfold admissibleInstalmentA at h
  simp only [hlt, if_true] at h
  obtain ⟨_, _, rfl⟩ := h
  exact hlt

/-- Every admissible owner-occupier instalment is at least the reference instalment's 30-year equivalent and the
term never exceeds 360 months; with the floor or at Pmr it is at most 96 months. -/
theorem term_bounds (ve r p : Int) (h : admissibleInstalmentA ve r p) (hge : referenceMonths * r ≥ ve) :
    ve ≤ referenceMonths * p := by
  unfold admissibleInstalmentA at h
  obtain ⟨_, _, h⟩ := h
  by_cases hlt : ve < referenceMonths * r
  · simp only [hlt, if_true] at h; subst h; omega
  · have : ¬ ve > referenceMonths * r := by omega
    simp only [hlt, this, if_false] at h; omega

/-- n.º 2 b) vs c): choosing the renda-apoiada instalment can be impossible because of the 30-year cap. -/
theorem renda_option_can_breach_30y_cap :
    ∃ ve r, ve > referenceMonths * r ∧ ¬ admissibleInstalmentA ve r r := by
  refine ⟨361, 1, by decide, ?_⟩
  simp [admissibleInstalmentA, referenceMonths]

/-! ## Art. 12 — use of the financed dwellings -/

/-- Permitted destinations (art. 12 n.º 1). -/
inductive Use
  | ownPermanentHome | supportedRent | conditionedRent | other
  deriving DecidableEq, Repr

/-- Source: DL 39/2001 [corpo] art. 12 n.º 1 (vigor 1900-01-01). a) own permanent home; b) renda apoiada or
condicionada; c) renda condicionada for at least five years. -/
def usePermitted (cat : Category) (u : Use) (leaseYears : Nat) : Bool :=
  match cat, u with
  | .ownerOccupier, .ownPermanentHome => true
  | .socialEntity, .supportedRent | .socialEntity, .conditionedRent => true
  | .privateOwner, .conditionedRent => leaseYears ≥ 5
  | _, _ => false

/-- Source: DL 39/2001 [corpo] art. 12 n.ºs 2-3 (vigor 1900-01-01). A vacant dwelling (categories b, c) must be let
within four months of completion of works, unless justified and accepted by the INH; after that the owner must let
it to the person designated by the INH or the municipality. -/
def mustLetToDesignated (cat : Category) (monthsSinceCompletion : Nat) (let_ justifiedAccepted : Bool) : Bool :=
  cat != .ownerOccupier && !let_ && !justifiedAccepted && monthsSinceCompletion > 4

/-- Source: DL 39/2001 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Category c) owners may never let to kin or in-laws
in the straight line or up to the 3rd collateral degree. -/
def tenantAllowedC (r : Relation) : Bool := !closeKin r

/-- Source: DL 39/2001 [corpo] art. 2 f) (vigor 1900-01-01). Updating by the annual inflation rate `i`
(milli-percent): result in units of 10⁻⁵ escudo. -/
def updated (x : Int) (i : Rate) : Int := x * (100000 + i)

/-- Source: DL 39/2001 [corpo] art. 12 n.º 7 (vigor 1900-01-01). Misuse: refund of the outstanding loan updated by
inflation plus 20 % (units of 10⁻⁷ escudo). -/
def refundMisuse (outstanding : Int) (i : Rate) : Int := updated outstanding i * 120

/-! ## Art. 13 — periodic control -/

/-- Source: DL 39/2001 [corpo] art. 13 n.º 1 (vigor 1900-01-01). A sworn declaration is due every two years from
the loan contract (and on any change). -/
def declarationDue (yearsSinceContract : Nat) (changeOccurred : Bool) : Bool :=
  changeOccurred || (yearsSinceContract > 0 && yearsSinceContract % 2 == 0)

/-- Source: DL 39/2001 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Failure to deliver within 30 days of the INH
notice triggers refund of the outstanding capital updated by inflation (from concession to the due date, `i`
cumulated), unless an exceptional case is accepted; no 20 % surcharge. Units: 10⁻⁵ escudo. -/
def refundLateDeclaration (outstanding : Int) (i : Rate) (daysSinceNotice : Nat) (delivered excused : Bool) :
    Option Int :=
  if !delivered && daysSinceNotice > 30 && !excused then some (updated outstanding i) else none

/-- Source: DL 39/2001 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The INH reformulates the plan when the change
affects the monthly instalment. -/
def reformulatePlan (oldInstalment newInstalment : Int) : Bool := oldInstalment != newInstalment

/-! ## Art. 14 — inalienability -/

/-- Source: DL 39/2001 [corpo] art. 14 n.ºs 1-2 (vigor 1900-01-01). Inalienability from the loan contract: 5 years
for own homes (art. 12 n.º 1 a)), 8 years for let dwellings (b), c)); the latter also stay under the rent regime for
8 years. -/
def inalienabilityYears : Category → Nat
  | .ownerOccupier => 5
  | _ => 8

/-- Source: DL 39/2001 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Years under the renda apoiada/condicionada regime. -/
def rentRegimeYears : Category → Option Nat
  | .ownerOccupier => none
  | _ => some 8

def underInalienability (cat : Category) (yearsSinceContract : Nat) : Bool :=
  yearsSinceContract < inalienabilityYears cat

/-- For categories b), c) the ónus lasts exactly as long as the fixed 8-year loan of art. 10 n.º 3. -/
theorem onus_matches_bc_loan (cat : Category) (h : cat ≠ .ownerOccupier) :
    (inalienabilityYears cat : Int) * 12 = referenceMonths := by
  cases cat <;> simp_all [inalienabilityYears, referenceMonths]

/-- For an owner-occupier the 5-year ónus may end while up to 25 years of instalments remain. -/
theorem onus_shorter_than_loan_possible :
    ∃ ve r p, admissibleInstalmentA ve r p ∧ (inalienabilityYears .ownerOccupier : Int) * 12 * p < ve := by
  refine ⟨360, 1, 1, ?_, by decide⟩
  simp [admissibleInstalmentA, referenceMonths]

/-! ## Art. 15 — lifting the inalienability -/

/-- Source: DL 39/2001 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Amount to refund for alienation during the ónus:
loan granted updated by inflation, plus 20 %, minus instalments paid (deduction last). Units 10⁻⁷ escudo. -/
def refund15 (loan paid : Int) (i : Rate) : Int := updated loan i * 120 - paid * 10000000

/-- Alternative reading: deduct the instalments first, then update and add 20 %. -/
def refund15_alt (loan paid : Int) (i : Rate) : Int := updated (loan - paid) i * 120

theorem refund15_readings_differ (loan paid : Int) (i : Rate) :
    refund15 loan paid i - refund15_alt loan paid i = paid * ((100000 + i) * 120 - 10000000) := by
  simp only [refund15, refund15_alt, updated, Int.sub_mul, Int.mul_sub, Int.mul_assoc]
  generalize (100000 + i) * 120 = k
  generalize loan * k = a
  generalize paid * k = b
  omega

/-- Under the word-order reading, lawful alienation (art. 15 n.º 1) costs strictly more than the misuse refund of
art. 12 n.º 7 on the outstanding balance `loan - paid`, as soon as any instalment was paid and inflation is ≥ 0. -/
theorem refund15_exceeds_misuse_refund (loan paid : Int) (i : Rate) (hp : 0 < paid) (hi : 0 ≤ i) :
    refundMisuse (loan - paid) i < refund15 loan paid i := by
  have h := refund15_readings_differ loan paid i
  have e : refund15_alt loan paid i = refundMisuse (loan - paid) i := rfl
  rw [← e]
  have hk : 0 < (100000 + i) * 120 - 10000000 := by rw [Int.add_mul]; unfold Rate at *; omega
  have := Int.mul_pos hp hk
  omega

/-- Source: DL 39/2001 [corpo] art. 15 n.ºs 1, 2, 5 (vigor 1900-01-01). Alienation or encumbrance during the ónus is
lawful only if the refund was made (or arranged at the deed, n.º 4) and lifting was requested ≥ 30 days before the
deed; transfers of quotas between co-owners where the acquirer keeps living there are exempt (n.º 5). -/
def alienationLawful (cat : Category) (yearsSinceContract : Nat) (refunded : Bool) (daysRequestBeforeDeed : Nat)
    (coOwnerTransferAndResides : Bool) : Bool :=
  !underInalienability cat yearsSinceContract || coOwnerTransferAndResides ||
    (refunded && daysRequestBeforeDeed ≥ 30)

/-! ## Art. 24 — false declarations -/

/-- Source: DL 39/2001 [corpo] art. 24 (vigor 1900-01-01). False declarations: immediate payment of the amounts
owed, updated by inflation plus 20 % (units 10⁻⁷ escudo). -/
def paymentFalseDeclaration (outstanding : Int) (i : Rate) : Int := updated outstanding i * 120

/-- The late-declaration refund (art. 13 n.º 3) never exceeds the false-declaration payment (art. 24) on the same
outstanding amount and inflation (comparing in the same unit). -/
theorem late_declaration_le_false (o : Int) (i : Rate) (ho : 0 ≤ o) (hi : 0 ≤ i) :
    updated o i * 100 ≤ paymentFalseDeclaration o i := by
  unfold paymentFalseDeclaration updated
  have : 0 ≤ o * (100000 + i) := Int.mul_nonneg ho (by unfold Rate at hi; omega)
  generalize o * (100000 + i) = x at *
  omega

end Law.Acts.DL_39_2001.P007
