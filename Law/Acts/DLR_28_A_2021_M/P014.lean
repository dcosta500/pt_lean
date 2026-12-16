import Law.Common

/-!
# DLR 28-A/2021/M (Madeira regional budget for 2022), arts. 91, 97, 100

Articles formalized:
* art. 91 — SNC-AP obligation (n.º 1), certified accounting software in 2022 (n.º 2), duty to submit
  financial statements to the S3CP in 2022 (n.º 3) and the 10 % sanction for failing that duty (n.º 4).
* art. 97 — revenue collected in 2022 and deposited by 2023-01-31 may be booked as of 2022-12-31.
* art. 100 — extension to 2022-12-31 of the exceptional guarantee-release regime of DLR 30/2013/M
  (n.º 1), the release waiting period raised to two years (n.º 2) for requests made from 2022-01-01 (n.º 3).

Modelling choices:
* The "terms and deadlines" of Norma Técnica n.º 1/2017 (UNILEO) are not in the DB: whether the duty of
  art. 91 n.º 3 was breached is a `Bool` input.
* Art. 91 n.º 4: "congelamento de 10 % das dotações orçamentais, ou a retenção de 10 % das transferências
  ... consoante a situação aplicável" — which base applies is an input (`Situation`); the amount is exact
  (milli-percent), no rounding stated. "no mês ou meses seguintes" does not say for how many months; we
  model only the monthly amount and that it falls in months strictly after the breach.
* Art. 100: the original values (cut-off 2016-12-31 in DLR 30/2013/M art. 2 n.º 4; one-year period in
  art. 3 n.ºs 1, 4, 5) are defined locally with their own `Source:` lines, read from the DB.
  "Decorrido o prazo de ... ano(s)" is modelled as: request date ≥ start date with the year advanced by
  the number of years (a 29 February start is compared by key, i.e. it falls on 1 March equivalent).
  For n.º 5 (service contracts), the period is effective service, "seguido ou interpolado"; we count it
  in whole months of effective service (12 per year).
* Art. 100 n.º 3 keys the new period on the request date, not on the contract or reception date:
  theorem `release_cliff_at_new_year` shows that the same reception date gives release on a request of
  2021-12-31 and refusal on a request of 2022-01-01. This is a transitional choice of the legislator, not
  an inconsistency, so it is a note, not a finding.
* Art. 3 n.º 5 also allows release "com a periodicidade anual"; art. 100 n.º 2 changes only "o prazo",
  so the periodicity of later requests is left out.

Notes (not findings):
* Arts. 91 n.ºs 2–4, 97 and 100 are limited by their own text to 2022 (budget year); art. 91 n.º 1 is not.
* The DB shows `vigor 1900-01-01` for these articles; kept as shown.

Findings: none.
-/

namespace Law.Acts.DLR_28_A_2021_M.P014

open Law

/-! ## Art. 91 — SNC-AP and S3CP reporting -/

/-- An entity, described by the facts art. 91 turns on. -/
structure Entity where
  /-- belongs to the regional public administration universe in national accounts -/
  regionalAPInNationalAccounts : Bool
  /-- a public company reclassified into that universe -/
  reclassifiedPublicCompany : Bool
  /-- belongs to the general government universe in national accounts (n.º 2, not only regional) -/
  generalGovernmentInNationalAccounts : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 1 (vigor 1900-01-01). SNC-AP is mandatory for regional public administration services in national accounts, including reclassified public companies. -/
def snc_ap_mandatory (e : Entity) : Bool :=
  e.regionalAPInNationalAccounts || e.reclassifiedPublicCompany

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 2 (vigor 1900-01-01). In 2022, every entity of the general-government universe must use certified accounting software compatible with the S3CP. -/
def must_use_certified_software (e : Entity) (year : Nat) : Bool :=
  year == 2022 && e.generalGovernmentInNationalAccounts

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 3 (vigor 1900-01-01). In 2022, the entities of n.º 1 must submit their financial statements in the S3CP. -/
def must_submit_s3cp (e : Entity) (year : Nat) : Bool :=
  year == 2022 && snc_ap_mandatory e

/-- Which base the sanction of n.º 4 bites on ("consoante a situação aplicável"). -/
inductive Situation where
  | budgetAllocations      -- congelamento das dotações orçamentais
  | regionalTransfers      -- retenção das transferências do Orçamento da RAM
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 4 (vigor 1900-01-01). Sanction rate: 10 % (milli-percent). -/
def sanctionRate : Rate := 10000

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 4 (vigor 1900-01-01). Monthly amount frozen/retained, exact in units of 10⁻⁵ cent, for an entity bound by n.º 3 that breached it; `base` is the monthly allocation or transfer under the applicable situation. -/
def sanction (e : Entity) (year : Nat) (breached : Bool) (_s : Situation) (base : Cents) : Int :=
  if must_submit_s3cp e year && breached then scaled base sanctionRate else 0

/-- Source: DLR 28-A/2021/M [decreto] art. 91 n.º 4 (vigor 1900-01-01). The sanction applies in the month(s) following the breach (strictly later months, counted as `year*12 + month`). -/
def sanctionMonth (breachMonth month : Nat) : Bool := breachMonth < month

/-- The sanction is exactly 10 % of the base and never exceeds it (scaled units: base × 100000 = 100 %). -/
theorem sanction_le_base (e : Entity) (y : Nat) (b : Bool) (s : Situation) (base : Cents)
    (h : 0 ≤ base) : 0 ≤ sanction e y b s base ∧ sanction e y b s base ≤ base * 100000 := by
  unfold sanction scaled sanctionRate
  split <;> (unfold Cents at *; omega)

/-- Outside 2022 there is no sanction under this article (the duty of n.º 3 is limited to 2022). -/
theorem no_sanction_outside_2022 (e : Entity) (y : Nat) (b : Bool) (s : Situation) (base : Cents)
    (hy : y ≠ 2022) : sanction e y b s base = 0 := by
  have : (y == 2022) = false := by simp [hy]
  simp [sanction, must_submit_s3cp, this]

/-- An entity only in the general-government universe (not regional, not a reclassified company) must use
certified software in 2022 but is not bound by n.º 3, hence cannot be sanctioned under n.º 4. -/
theorem software_duty_without_sanction :
    let e : Entity := ⟨false, false, true⟩
    must_use_certified_software e 2022 = true ∧ ∀ s base, sanction e 2022 true s base = 0 := by
  refine ⟨rfl, ?_⟩
  intro s base; rfl

/-! ## Art. 97 — Collections booked as of 31 December 2022 -/

/-- Source: DLR 28-A/2021/M [decreto] art. 97 (vigor 1900-01-01). Last deposit date for the exceptional booking. -/
def depositDeadline : Date := ⟨2023, 1, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 97 (vigor 1900-01-01). Reference date under which the revenue may be booked. -/
def referenceDate : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 97 (vigor 1900-01-01). Revenue collected in 2022 and deposited in the RAM coffers by 2023-01-31 may (faculty, `opt`) be booked as of 2022-12-31; otherwise it is booked at its deposit date. -/
def bookingDate (collection deposit : Date) (opt : Bool) : Date :=
  if collection.y == 2022 && deposit ≤ depositDeadline && opt then referenceDate else deposit

/-- The window after year end is exactly 31 days. -/
theorem window_31_days : depositDeadline.toDays - referenceDate.toDays = 31 := by decide

/-- A 2022 collection deposited on 1 February 2023 cannot be backdated. -/
theorem late_deposit_not_backdated :
    bookingDate ⟨2022, 12, 20⟩ ⟨2023, 2, 1⟩ true = ⟨2023, 2, 1⟩ := by decide

/-! ## Art. 100 — DLR 30/2013/M (release of guarantees) -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original cut-off: the exceptional regime applies to contracts concluded until 2016-12-31. -/
def originalCutoff : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 100 n.º 1 (vigor 1900-01-01). The exceptional regime of DLR 30/2013/M art. 2 n.º 4 is extended until 2022-12-31. -/
def extendedCutoff : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 100 n.º 1 (vigor 1900-01-01). A contract is within the (extended) exceptional regime if concluded by the extended cut-off. -/
def inRegime (contractDate : Date) : Bool := contractDate ≤ extendedCutoff

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1 (vigor 2013-12-10). Original waiting period for release: one year (also in n.ºs 4 and 5). -/
def originalPeriodYears : Nat := 1

/-- Source: DLR 28-A/2021/M [decreto] art. 100 n.º 2 (vigor 1900-01-01). New waiting period in DLR 30/2013/M art. 3 n.ºs 1, 4, 5: two years. -/
def newPeriodYears : Nat := 2

/-- Source: DLR 28-A/2021/M [decreto] art. 100 n.º 3 (vigor 1900-01-01). The two-year period applies only to requests made from 2022-01-01. -/
def newPeriodFrom : Date := ⟨2022, 1, 1⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 100 n.º 3 (vigor 1900-01-01). Waiting period (years) applicable to a release request made on `request`. -/
def periodYears (request : Date) : Nat :=
  if newPeriodFrom ≤ request then newPeriodYears else originalPeriodYears

/-- The start date advanced by `k` years. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1 (vigor 2013-12-10). Source: DLR 28-A/2021/M [decreto] art. 100 n.º 2 (vigor 1900-01-01). Works contracts (art. 3 n.ºs 1 and 4): the period, counted from provisional reception, has elapsed on the request date; the defect-free condition of art. 3 n.º 2 is an input. -/
def worksReleaseAllowed (contract reception request : Date) (noDefects : Bool) : Bool :=
  inRegime contract && noDefects && plusYears reception (periodYears request) ≤ request

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 5 (vigor 2013-12-10). Source: DLR 28-A/2021/M [decreto] art. 100 n.º 2 (vigor 1900-01-01). Technical-advisory service contracts: release after the period of effective service (consecutive or not, in months), subject to compliance with contractual obligations (art. 3 n.º 7). -/
def servicesReleaseAllowed (contract request : Date) (effectiveServiceMonths : Nat) (compliant : Bool) : Bool :=
  inRegime contract && compliant && 12 * periodYears request ≤ effectiveServiceMonths

/-- Cliff: same contract and reception, one day apart in the request date, opposite outcomes. -/
theorem release_cliff_at_new_year :
    worksReleaseAllowed ⟨2015, 3, 1⟩ ⟨2020, 6, 1⟩ ⟨2021, 12, 31⟩ true = true ∧
    worksReleaseAllowed ⟨2015, 3, 1⟩ ⟨2020, 6, 1⟩ ⟨2022, 1, 1⟩ true = false := by decide

/-- From 2022-01-01 a works request succeeds only once two full years from reception have run. -/
theorem two_years_needed (c r q : Date) (nd : Bool) (hq : newPeriodFrom ≤ q)
    (h : worksReleaseAllowed c r q nd = true) : plusYears r 2 ≤ q := by
  have hp : periodYears q = 2 := by simp [periodYears, hq, newPeriodYears]
  simp only [worksReleaseAllowed, hp, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- Contracts concluded after the original cut-off and by 2022-12-31 were outside the original regime
and are inside the extended one. -/
theorem extension_covers_2017_2022 (c : Date) (h1 : originalCutoff < c) (h2 : c ≤ extendedCutoff) :
    ¬ (c ≤ originalCutoff) ∧ inRegime c = true := by
  refine ⟨?_, by simp [inRegime, h2]⟩
  intro h3
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h1 h3)

end Law.Acts.DLR_28_A_2021_M.P014
