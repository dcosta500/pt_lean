import Law.Common

/-!
# DLR 25/2023/M batch 007 — Madeira "habitação económica" programme: concepts, support to
promoters and to purchasers, applications, contracts, encumbrances and pre-emption
(arts. 4, 7, 11, 17, 18, 23, 24, 25)

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 4: household composition (spouse, or de facto partner for more than two years; kin to
  the 3.º grau; adopted/tutored children), young household (all ≤ 35, one member ≤ 37 when
  there is a spouse/partner), disability ≥ 60 %, dependants, low-density parish (≤ 250 inh./km²),
  the effort rates TER/TEA/TEE as ratios over the corrected monthly income (= RABC / 12), the
  loan principal behind the reference instalment, the RAB income components.
* art. 7 with art. 11 n.º 3: promoter may sell up to 30 % of the units outside the regime
  (exceptional, justified, admitted by the managing entity), price cap HE price + markup;
  managing entity guarantees to buy up to 20 % of the HE units if eligible families are lacking.
* art. 17: grant up to 7,5 % of the purchase value towards the 15 % deposit, base capped at the
  adequate typology, interest-free loan of up to half the remainder, conditional on TEE ≤ 40 %.
* art. 18: date of application, exclusion grounds (n.os 7–8).
* art. 23 n.º 6: copy of the deed to IHM within 5 working days.
* art. 24: 7-year bar on inter vivos transfer and permanent-residence duty, with the
  extinguishing events of n.º 3.
* art. 25: 20-year pre-emption right; price paid = sale price minus the grant corrected by CPI.

## Modelling choices and readings
* Rates in milli-percent (`Rate`), money in cents. Ratios are compared exactly by
  cross-multiplication; the corrected monthly income RABC/12 is never rounded.
* The RABC correction indices, the income bands, the RAB limits, the markup of art. 7 n.º 3, the
  majorations for low-density parishes, the reference instalment (Euribor + spread, maximum term)
  and the public holidays are parameters: they are left to the regulating portaria.
* "há mais de dois anos", "durante o prazo de sete anos", "durante os primeiros 20 anos": counted
  by calendar anniversary (`Date` with the year shifted), window `[start, start + n years)`.
* Judgment facts (exceptional and justified situation, adequate typology, able to take a mortgage,
  holds a property fit for permanent residence) are `Bool` inputs.
* Art. 4 e): "que não aufiram rendimentos do trabalho" is read as applying to all three classes of
  dependants (it follows a comma after the last one); the narrower reading would apply it only to
  the disabled.

## Notes (not findings)
* Art. 18 n.º 8 b): "inferior a 15 % e superior a 40 %" read literally ("and") excludes nobody
  (`art18_literal_and_vacuous`); read as "outside [15 %, 40 %]" like alínea a) ("inferiores ou
  superiores"). The ordinary reading is used in `excluded`; the slip is obvious and does not change
  the evident rule.
* Art. 17: whatever the grant, the family itself always puts up at least 3,75 % of the purchase
  value, a quarter of the deposit (`family_pays_at_least_quarter_of_deposit`), and the public
  money in the deposit is at most 11,25 % of the value.
* Art. 25 n.º 2 sets no floor: with a large CPI rise and a low sale price the amount payable by the
  pre-empting IHM can be zero or negative (`preemption_no_floor`). Harmless in practice.
* Art. 7 n.º 1 d) and art. 11 n.º 3 cross-refer to each other consistently (both 30 %).
* The 7-year window of art. 24 lies inside the 20-year window of art. 25 (`bar_inside_preemption`).

## Findings
None.

## Left out
Art. 7 n.º 1 a)–c) (kinds of support, no condition), n.º 2 (pointer to arts. 8–9); art. 11 n.os 1–2
(procedure, approval on judgment); art. 18 n.os 1–4, 6, 9 (procedure); art. 23 n.os 1–5 (form of the
contracts; deadlines fixed by portaria); art. 24 n.º 4 nullity is kept as an outcome only.
-/

namespace Law.Acts.DLR_25_2023_M.P007

open Law

/-! ## Art. 4 — concepts -/

/-- Shift a date by whole years (calendar anniversary). -/
def Date.plusYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Kinds of relation to the applicant that may make up a household. -/
inductive Relation
  | spouse
  | deFactoPartner (since : Date)
  /-- kin or in-law, in direct or collateral line, with its degree -/
  | kin (degree : Nat)
  /-- adopted, tutored, or child/young person entrusted by competent decision -/
  | entrusted
  deriving Repr

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 a) (vigor 2025-07-03). Who may belong to the household,
besides the applicant, on date `ref`: spouse; de facto partner for more than two years; kin up to the
3.º grau; adopted/tutored/entrusted. Shared housing and common economy (`commonEconomy`) is required. -/
def householdMember (ref : Date) (commonEconomy : Bool) : Relation → Bool
  | .spouse => commonEconomy
  | .deFactoPartner s => commonEconomy && decide (Date.plusYears s 2 < ref)
  | .kin g => commonEconomy && decide (1 ≤ g ∧ g ≤ 3)
  | .entrusted => commonEconomy

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 b) (vigor 2025-07-03). Young household: every member
(applicant included) aged up to 35; when the household includes a spouse/partner (subalínea i)), one
member may be up to 37. Ages in completed years. -/
def youngHousehold (hasPartner : Bool) (ages : List Nat) : Bool :=
  if hasPartner then
    ages.all (· ≤ 37) && (ages.filter (· > 35)).length ≤ 1
  else ages.all (· ≤ 35)

/-- Cliff of art. 4 b): a 36-year-old single parent with a child does not qualify, the same person
with a partner of 30 does. -/
theorem young_partner_extension :
    youngHousehold false [36, 5] = false ∧ youngHousehold true [36, 30, 5] = true ∧
    youngHousehold true [36, 37] = false := by decide

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 d) (vigor 2025-07-03). Person with disability: degree
of incapacity ≥ 60 % (milli-percent). -/
def disabled (degree : Rate) : Bool := decide (60000 ≤ degree)

/-- Classes of dependant candidates. -/
inductive DepKind
  | minorNonEmancipated
  | adultStudent (age : Nat) (officialSchool : Bool)
  | disabledPerson (degree : Rate)

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 e) (vigor 2025-07-03). Dependant: unemancipated minor
in the applicant's charge, adult up to 25 studying in an official school, or person with incapacity
≥ 60 %; in every case without work income (reading: the final clause qualifies all three). -/
def dependant (inCharge workIncome : Bool) : DepKind → Bool
  | .minorNonEmancipated => inCharge && !workIncome
  | .adultStudent age school => decide (18 ≤ age ∧ age ≤ 25) && school && !workIncome
  | .disabledPerson d => disabled d && !workIncome

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 w) (vigor 2025-07-03). Low-density parish: density
≤ 250 inhabitants per km²; area given in hectares (1 km² = 100 ha). -/
def lowDensity (population areaHa : Nat) : Bool := decide (population * 100 ≤ 250 * areaHa)

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 s) (vigor 2025-07-03). Gross annual household income
(RAB): pay of every kind (allowances, overtime, bonuses included) except meal allowance, family
allowance and study grants, plus pensions of every kind. -/
structure IncomeItems where
  pay : Cents
  mealAllowance : Cents
  familyAllowance : Cents
  studyGrants : Cents
  pensions : Cents

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 s) (vigor 2025-07-03). RAB, with the three excluded items
removed from pay. `pay` is the gross pay including the excluded items. -/
def rab (i : IncomeItems) : Cents := i.pay - i.mealAllowance - i.familyAllowance - i.studyGrants + i.pensions

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 2 (vigor 2025-07-03). RABC from RAB and the number of
dependants, through the correction indices of the portaria (a parameter). -/
def rabc (correction : Cents → Nat → Cents) (rabV : Cents) (dependants : Nat) : Cents :=
  correction rabV dependants

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 j) k) l) u) (vigor 2025-07-03). An effort rate
`monthly / (RABC / 12)` is at most `r` (milli-percent), compared exactly:
`monthly * 12 * 100000 ≤ r * RABC`. TER uses the reference instalment, TEA the rent, TEE the rent plus
the IHM loan instalment. -/
def effortAtMost (monthly rabcV : Cents) (r : Rate) : Bool :=
  decide (monthly * 12 * 100000 ≤ r * rabcV)

/-- Exact "at least" companion of `effortAtMost`. -/
def effortAtLeast (monthly rabcV : Cents) (r : Rate) : Bool :=
  decide (r * rabcV ≤ monthly * 12 * 100000)

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 m) (vigor 2025-07-03). Principal of the reference loan:
purchase price minus own capital and the IHM grant. The constant first-year instalment at the
reference rate (Euribor 6m + spread, n), o)) over the maximum term (r)) is a parameter `annuity`. -/
def referencePrincipal (price ownCapital grant : Cents) : Cents := price - ownCapital - grant

/-- Source: DLR 25/2023/M [corpo] art. 4 n.º 1 m) (vigor 2025-07-03). Reference monthly instalment. -/
def referenceInstalment (annuity : Cents → Cents) (price ownCapital grant : Cents) : Cents :=
  annuity (referencePrincipal price ownCapital grant)

/-! ## Art. 7 and art. 11 n.º 3 — support to promoters -/

/-- Source: DLR 25/2023/M [corpo] art. 7 n.º 1 d) (vigor 1900-01-01). Sale outside the regime of up to
30 % of the units, on the terms of art. 11 n.º 3. -/
def outsideShareOk (outside total : Nat) : Bool := decide (outside * 100 ≤ 30 * total)

/-- Source: DLR 25/2023/M [corpo] art. 11 n.º 3 (vigor 1900-01-01). The managing entity may admit the
outside sale only in exceptional, duly justified situations, and within 30 %. -/
def outsideSaleAdmissible (exceptionalJustified admitted : Bool) (outside total : Nat) : Bool :=
  exceptionalJustified && admitted && outsideShareOk outside total

/-- Source: DLR 25/2023/M [corpo] art. 7 n.º 3 (vigor 1900-01-01). Unit price of a unit sold outside
the regime: at most the HE price plus the markup of the portaria (parameter). -/
def outsidePriceOk (hePrice markup price : Cents) : Bool := decide (price ≤ hePrice + markup)

/-- Source: DLR 25/2023/M [corpo] art. 7 n.º 1 e) (vigor 1900-01-01). Purchase guarantee: the managing
entity buys up to 20 % of the HE units only if eligible families are insufficient at the deed date. -/
def guaranteedPurchaseOk (insufficientFamilies : Bool) (bought heUnits : Nat) : Bool :=
  insufficientFamilies && decide (bought * 100 ≤ 20 * heUnits)

/-! ## Art. 17 — support to purchasers -/

/-- Source: DLR 25/2023/M [corpo] art. 17 n.º 4 (vigor 1900-01-01). Base of the support: the purchase
value, but the maximum value of the adequate typology when a larger typology is bought. -/
def supportBase (largerThanAdequate : Bool) (value maxAdequate : Cents) : Cents :=
  if largerThanAdequate then maxAdequate else value

/-- Source: DLR 25/2023/M [corpo] art. 17 n.º 3 (vigor 1900-01-01). Deposit: 15 % of the purchase value,
in units of 10⁻⁵ cent. -/
def deposit (value : Cents) : Int := scaled value 15000

/-- Source: DLR 25/2023/M [corpo] art. 17 n.º 1 b) n.º 2 (vigor 1900-01-01). The grant (band rate of the
portaria, `bandRate`) is capped at 7,5 % of the base; units of 10⁻⁵ cent. -/
def grant (bandRate : Rate) (base : Cents) : Int := scaled base (min (max bandRate 0) 7500)

/-- Source: DLR 25/2023/M [corpo] art. 17 n.º 5 n.º 6 (vigor 1900-01-01). Interest-free IHM loan: at most
half of the remainder of the deposit the family lacks, approved only if TEE ≤ 40 %. -/
def loanOk (teeOk : Bool) (remainder loan : Int) : Bool :=
  teeOk && decide (0 ≤ loan ∧ 2 * loan ≤ remainder)

/-- Source: DLR 25/2023/M [corpo] art. 17 n.º 6 (vigor 1900-01-01). TEE condition: (rent + IHM loan
instalment) / corrected monthly income ≤ 40 %. -/
def teeOk (rent loanInstalment rabcV : Cents) : Bool := effortAtMost (rent + loanInstalment) rabcV 40000

/-- Art. 17: with the base equal to the value, the family always pays at least 3,75 % of the value
from its own money (a quarter of the deposit), whatever the band and the loan. -/
theorem family_pays_at_least_quarter_of_deposit (value : Cents) (r : Rate) (loan : Int) (t : Bool)
    (hv : 0 ≤ value)
    (hl : loanOk t (deposit value - grant r value) loan = true) :
    scaled value 3750 ≤ deposit value - grant r value - loan := by
  simp only [loanOk, Bool.and_eq_true, decide_eq_true_eq] at hl
  obtain ⟨_, _, h2⟩ := hl
  unfold deposit grant scaled at *
  have hm : min (max r 0) 7500 ≤ 7500 := Int.min_le_right _ _
  have := Int.mul_le_mul_of_nonneg_left hm hv
  omega

/-! ## Art. 18 — applications -/

/-- Source: DLR 25/2023/M [corpo] art. 18 n.º 5 (vigor 1900-01-01). The application is deemed submitted
on the date the last required document reaches IHM (`none` while documents are missing). -/
def applicationDate (allDocs : Bool) (lastDocDate : Date) : Option Date :=
  if allDocs then some lastDocDate else none

/-- Inputs to the exclusion test of art. 18. -/
structure Application where
  meetsRequirements : Bool   -- n.º 7 (incl. adequate typology, n.º 3)
  rabV : Cents
  rabcV : Cents
  terInstalment : Cents      -- reference instalment of art. 4 m)
  canTakeMortgage : Bool
  holdsSuitableHome : Bool

/-- Source: DLR 25/2023/M [corpo] art. 18 n.º 7 n.º 8 (vigor 1900-01-01). Exclusion: requirements not met;
RAB below/above the portaria limits; TER outside [15 %, 40 %] (b) read as "or"); unable to take a
mortgage; a member holds rights on a home fit for permanent residence. -/
def excluded (rabMin rabMax : Cents) (a : Application) : Bool :=
  !a.meetsRequirements
  || decide (a.rabV < rabMin) || decide (rabMax < a.rabV)
  || !effortAtLeast a.terInstalment a.rabcV 15000
  || !effortAtMost a.terInstalment a.rabcV 40000
  || !a.canTakeMortgage
  || a.holdsSuitableHome

/-- Art. 18 n.º 8 b) literally: TER "inferior a 15 % e superior a 40 %" never holds. -/
theorem art18_literal_and_vacuous (m c : Int) (hc : 0 ≤ c) :
    ¬ (effortAtLeast m c 15000 = false ∧ effortAtMost m c 40000 = false) := by
  simp only [effortAtLeast, effortAtMost, decide_eq_false_iff_not]
  intro ⟨h1, h2⟩
  unfold Cents Rate at *
  omega

/-! ## Art. 23 — contracts -/

/-- A working day: Monday–Friday and not a holiday (`hol`, a parameter). -/
def isWorking (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- First working day on or after `t` (searching at most `fuel` days). -/
def firstWorkingFrom (hol : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, f + 1 => if isWorking hol t then t else firstWorkingFrom hol (t.addDays 1) f

/-- `k` working days after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addWorkingDays hol (firstWorkingFrom hol (t.addDays 1) 30) k

/-- Source: DLR 25/2023/M [corpo] art. 23 n.º 6 (vigor 1900-01-01). The promising seller must deliver
to IHM a copy of the deed within 5 working days after it is executed. -/
def copyInTime (hol : Date → Bool) (deed delivered : Date) : Bool :=
  decide (delivered ≤ addWorkingDays hol deed 5)

example : addWorkingDays (fun _ => false) ⟨2023, 7, 14⟩ 5 = ⟨2023, 7, 21⟩ := by decide +kernel

/-! ## Art. 24 — non-transfer and residence -/

/-- Events that end the encumbrances (art. 24 n.º 3). -/
structure Events where
  deathOrInvalidity : Bool
  judicialSaleForPurchaseDebt : Bool
  judicialSaleForTaxDebt : Bool

/-- Source: DLR 25/2023/M [corpo] art. 24 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). The bar on inter vivos
transfer and the permanent-residence duty apply on `t` during the seven years from the sale, unless
ended by death or invalidity of the purchaser or a judicial sale for the purchase debt or tax debts. -/
def encumbered (sale t : Date) (e : Events) : Bool :=
  decide (sale ≤ t ∧ t < Date.plusYears sale 7)
  && !(e.deathOrInvalidity || e.judicialSaleForPurchaseDebt || e.judicialSaleForTaxDebt)

/-- Source: DLR 25/2023/M [corpo] art. 24 n.º 4 (vigor 1900-01-01). A sale in breach of the encumbrances
is null. -/
def saleNull (sale t : Date) (e : Events) (interVivosTransfer : Bool) : Bool :=
  encumbered sale t e && interVivosTransfer

/-! ## Art. 25 — pre-emption -/

/-- Source: DLR 25/2023/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). IHM's pre-emption right on onerous
alienation, voluntary or forced, during the first 20 years from the sale. -/
def preemptionApplies (sale t : Date) (onerous : Bool) : Bool :=
  onerous && decide (sale ≤ t ∧ t < Date.plusYears sale 20)

/-- Source: DLR 25/2023/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Amount payable by IHM when it pre-empts,
times the CPI at acquisition: `price·cpiAcq − grant·cpiSale` (grant corrected by CPI, kept exact). -/
def preemptionPriceTimesCpi (price grantV : Cents) (cpiAcq cpiSale : Nat) : Int :=
  price * cpiAcq - grantV * cpiSale

/-- Art. 24/25: the 7-year bar always lies inside the 20-year pre-emption window. -/
theorem bar_inside_preemption (sale t : Date) (e : Events) (h : encumbered sale t e = true) :
    preemptionApplies sale t true = true := by
  simp only [encumbered, preemptionApplies, Bool.and_eq_true, decide_eq_true_eq, Bool.true_and] at *
  obtain ⟨⟨h1, h2⟩, _⟩ := h
  refine ⟨h1, ?_⟩
  change t.key < (Date.plusYears sale 7).key at h2
  change t.key < (Date.plusYears sale 20).key
  simp only [Date.key, Date.plusYears] at h2 ⊢
  omega

/-- Art. 25 n.º 2: when prices rose, IHM deducts at least the nominal grant. -/
theorem preemption_deducts_at_least_grant (price g : Int) (a s : Nat) (hg : 0 ≤ g) (hs : a ≤ s) :
    preemptionPriceTimesCpi price g a s ≤ (price - g) * a := by
  unfold preemptionPriceTimesCpi
  have : g * (a : Int) ≤ g * (s : Int) := Int.mul_le_mul_of_nonneg_left (by omega) hg
  rw [Int.sub_mul]
  simp only [Int.mul_comm (g) (a : Int)] at *
  omega

/-- Art. 25 n.º 2 has no floor: grant 30 000 €, CPI doubled, sale at 50 000 € gives a negative amount. -/
theorem preemption_no_floor : preemptionPriceTimesCpi 5000000 3000000 100 200 < 0 := by decide

end Law.Acts.DLR_25_2023_M.P007
