import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Decreto-Lei n.º 322/90 (survivor benefits of the general social security scheme), batch 007

## Articles formalized
* Art. 7 + art. 19: who holds the right (spouses, ex-spouses, descendants incl. nascituros and full adoptees, stepchildren
  owed maintenance, ascendants; subsidiarily, for the death grant only, other relatives within the direct line or up to
  the 3.º collateral degree, if dependent ("a cargo") on the deceased).
* Art. 9: one-year-of-marriage condition for a surviving spouse without children of the marriage (accident / later
  illness exceptions); void or annulled marriages (good faith + judicial maintenance or lack of capacity to pay it).
* Art. 12: age and study conditions for descendants (under 18; 18-25 secondary/higher/vocational; up to 27 postgraduate
  or degree internship; disabled without age limit; activity exclusion with holiday-work and student-worker exceptions;
  subsidised course/internship ceiling of 2/3 of the RMMG).
* Art. 16: 36-month guarantee period, plus contribution density (as a Bool input) when one is fixed.
* Art. 24: survivor-pension base (pension before any limitation; R/60 when fewer than 60 months with contributions).
* Art. 25-27: percentage tables for spouses, descendants and ascendants.
* Art. 32 + art. 54: death grant of 3 x IAS; funeral reimbursement capped at 3 x IAS; differential grant to the holders
  when a third party paid the funeral; payment to holders without proof only after the 90-day reimbursement window.
* Art. 33: reference remuneration (1/24 of the best two of the last five years, etc.).
* Art. 36: month from which the pension is due (6-month request window, nascituro, judicial decision).
* Art. 38: 5-year vs unlimited pension of spouses/ex-spouses/unidos de facto, and its extension (n.º 3).
* Art. 39: academic year includes the following holidays; numerus clausus extension of one academic year.
* Art. 48: pension may be requested at any time; death grant within 180 days.
* Art. 50 n.º 2 and n.º 4: archiving after 90 days of stall imputable to the applicant; proof of funeral payment.

## Modelling choices and readings
* Rates are `Rate` in milli-percent (60% = 60000); amounts `Cents`. IAS and RMMG are parameters.
* Art. 12 n.º 2 a) "Dos 18 aos 25 anos" and b) "Até aos 27 anos" are read in completed years, inclusive (age ≤ 25,
  age ≤ 27). n.º 4 "remuneração mínima garantida à generalidade dos trabalhadores" is the same RMMG parameter; "não
  ultrapasse dois terços" is `3 * v ≤ 2 * rmmg`. n.º 4 is applied to vocational training and degree internships.
* Art. 27 "30%, 50% ou 80%, consoante forem um, dois, três ou mais de três": four count words, three rates; read as
  1 → 30%, 2 → 50%, "três ou mais de três" (≥ 3) → 80%.
* Art. 32 n.º 2 "valor diferencial entre as despesas de funeral e o valor do subsídio" is read as subsidy minus the
  funeral expenses, floored at 0 (the holders get what is left of the 3 x IAS after the reimbursement of art. 54).
* Art. 36 n.º 1 "nos seis meses imediatos ao evento": request date ≤ death + 6 months (`addMonths`, day clamped).
  Art. 36 n.º 3 fixes the due date; art. 53 n.º 4 (read) only delays the payment until the judgment is final, so it does
  not change `pensionStart`.
* Art. 38 n.º 2 a) "atingirem esta idade enquanto tiverem direito à pensão": the 35th birthday falls on or before the
  end of the (possibly extended) 5-year period. Extension n.º 3 runs to 31 December of the year the descendants' right
  ceases, and is applied only when that is later than the 5-year term.
* Art. 7 n.º 2: a stepchild not owed maintenance is still an "afim em linha recta" and so falls under n.º 3.
* Judgment facts (good faith, "a cargo", total and permanent incapacity, imputability of the stall) are Bool inputs.

## Notes (not findings)
* Spouses (70%) plus three or more descendants (40%) take 110% of the deceased's pension
  (`spouses_plus_descendants_max`): the survivor pensions together can exceed the pension they derive from. A policy
  choice, not a contradiction. Without a spouse the descendants' rate is exactly double (`descendants_double_without_spouse`).
* Art. 38: because of n.º 2 a), the 5-year limit effectively bites only on spouses under 30 at the death, and the n.º 3
  extension can itself turn a temporary pension into an unlimited one (`extension_makes_unlimited`).
* Art. 32 n.º 2 + art. 54 n.º 2: reimbursement plus differential grant always equal 3 x IAS (`reimbursement_plus_grant`).
* Art. 54 n.º 3/4 vs art. 48 n.º 2: the 90-day reimbursement window ends before the 180-day grant deadline
  (`reimbursement_window_before_grant_deadline`); art. 48 n.º 2 may also count from the disappearance (art. 6), art. 54
  n.º 3 only from the death registration.
* Art. 24 n.º 3: the R/60 base is at most months/60 of the average registered remuneration (`r60_penalises_short_careers`).
* Art. 33 is formally in force, but art. 32 (as amended, vigor 2019-06-15) sets the grant at 3 x IAS without any
  reference remuneration, so art. 33 has no remaining use in this decree's death grant (dead clause).
* Art. 19 lists "adoptados restritamente" but not the "adoptantes" that art. 7 n.º 3 includes; they are treated as
  "equiparados" and subject to the same dependency condition.
* Art. 35 (split of the grant), art. 28 (equal shares), art. 29 (minimum) are outside this batch and not encoded.

## Findings
None.
-/

namespace Law.Acts.DL_322_1990.P007
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## Art. 7 and art. 19 — holders of the right -/

/-- Benefit kind. -/
inductive Benefit | survivorPension | deathGrant
  deriving DecidableEq, Repr

/-- Relationship to the deceased beneficiary. -/
inductive Relative
  | spouse | exSpouse
  | descendant                 -- incl. nascituros and full adoptees
  | stepchild (maintenanceOwed : Bool) -- CC art. 2009.º n.º 1 f) obligation of the deceased
  | ascendant
  | other (directLine : Bool) (collateralDegree : Nat) -- parentes, afins, equiparados, restricted adoptees/adopters
  deriving DecidableEq, Repr

/-- Source: DL 322/1990 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Primary holders; n.º 2: a stepchild counts as
descendant when the deceased owed it maintenance. -/
def isPrimary : Relative → Bool
  | .spouse | .exSpouse | .descendant | .ascendant => true
  | .stepchild owed => owed
  | .other _ _ => false

/-- Source: DL 322/1990 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Subsidiary holders: direct line, or collateral up to
the 3.º degree (a stepchild not owed maintenance is an afim in the direct line). -/
def inSubsidiaryRange : Relative → Bool
  | .other direct deg => direct || deg ≤ 3
  | .stepchild owed => !owed
  | _ => false

/-- Source: DL 322/1990 [corpo] art. 7 (vigor 1900-01-01). Holder of the right: primary holders always; subsidiary
holders only for the death grant and only when no primary holder exists or meets the conditions. -/
def isHolder (b : Benefit) (r : Relative) (noQualifyingPrimary : Bool) : Bool :=
  isPrimary r || (b == .deathGrant && noQualifyingPrimary && inSubsidiaryRange r)

/-- Source: DL 322/1990 [corpo] art. 19 (vigor 1900-01-01). Subsidiary holders get the death grant only if they were
"a cargo" of the beneficiary at the death. -/
def deathGrantEntitled (r : Relative) (noQualifyingPrimary aCargo : Bool) : Bool :=
  isHolder .deathGrant r noQualifyingPrimary && (isPrimary r || aCargo)

/-- Subsidiary relatives never hold a survivor pension. -/
theorem subsidiary_no_pension (r : Relative) (h : isPrimary r = false) (n : Bool) :
    isHolder .survivorPension r n = false := by
  simp [isHolder, h]

/-- A stepchild not owed maintenance can still get the death grant, as an afim in the direct line, when dependent and
no primary holder qualifies. -/
theorem stepchild_without_maintenance_grant :
    deathGrantEntitled (.stepchild false) true true = true ∧
    deathGrantEntitled (.stepchild false) false true = false := by decide

/-! ## Art. 9 — spouses and ex-spouses -/

/-- Facts on the surviving spouse. -/
structure SpouseFacts where
  marriage : Date
  death : Date
  childrenOfMarriage : Bool   -- "ainda que nascituros"
  deathByAccident : Bool
  illnessAfterMarriage : Bool -- disease contracted or manifested after the marriage

/-- Source: DL 322/1990 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Without children of the marriage the spouse must have
married at least one year before the death, unless the death resulted from accident or from a later illness. -/
def spouseQualifies (f : SpouseFacts) : Bool :=
  f.childrenOfMarriage || f.deathByAccident || f.illnessAfterMarriage || decide (addYears f.marriage 1 ≤ f.death)

/-- Source: DL 322/1990 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Void or annulled marriage: good faith and, at the
death, judicial maintenance received or not granted for the deceased's lack of means. -/
def voidMarriageQualifies (goodFaith receivedJudicialMaintenance noMaintenanceForLackOfMeans : Bool) : Bool :=
  goodFaith && (receivedJudicialMaintenance || noMaintenanceForLackOfMeans)

/-- One day short of a year of marriage, with no children and a natural death from a pre-existing illness, excludes. -/
theorem one_year_cliff :
    spouseQualifies ⟨⟨2020, 3, 10⟩, ⟨2021, 3, 9⟩, false, false, false⟩ = false ∧
    spouseQualifies ⟨⟨2020, 3, 10⟩, ⟨2021, 3, 10⟩, false, false, false⟩ = true := by decide

/-! ## Art. 12 — descendants -/

/-- Professional activity of the descendant. -/
inductive Activity
  | none
  | holidayWork                 -- employment contract in school holidays (CRC)
  | studentWorker (annualIncome : Cents) -- trabalhador-estudante, dependent-work income
  | otherCompulsory             -- other activity determining compulsory coverage
  deriving DecidableEq, Repr

/-- Study situation. -/
inductive Study
  | none
  | secondaryOrHigher           -- n.º 2 a)
  | vocationalTraining          -- n.º 3: training not determining coverage
  | postgraduate                -- n.º 2 b): pós-graduação, mestrado, doutoramento
  | degreeInternship            -- n.º 2 b): estágio indispensável ao grau
  deriving DecidableEq, Repr

structure DescendantFacts where
  age : Nat
  activity : Activity
  study : Study
  disabledWithBenefits : Bool         -- n.º 2 c)
  courseSubsidy : Option Cents := none -- n.º 4: subsidy of the course / internship, if any

/-- Source: DL 322/1990 [corpo] art. 12 n.º 2 (vigor 2023-07-06). Activity exclusion with its two exceptions (holiday
work; student worker earning at most 14 x RMMG a year). -/
def activityAllowed (rmmg : Cents) : Activity → Bool
  | .none | .holidayWork => true
  | .studentWorker inc => decide (inc ≤ 14 * rmmg)
  | .otherCompulsory => false

/-- Source: DL 322/1990 [corpo] art. 12 n.º 4 (vigor 2023-07-06). A subsidised course or internship must not exceed
two thirds of the minimum wage. -/
def subsidyAllowed (rmmg : Cents) : Option Cents → Bool
  | none => true
  | some v => decide (3 * v ≤ 2 * rmmg)

/-- Source: DL 322/1990 [corpo] art. 12 n.os 1-4 (vigor 2023-07-06). Eligibility of a descendant by age, activity and
study (or disability). -/
def descendantEligible (rmmg : Cents) (f : DescendantFacts) : Bool :=
  if f.age < 18 then true
  else
    activityAllowed rmmg f.activity &&
    (f.disabledWithBenefits ||
      match f.study with
      | .none => false
      | .secondaryOrHigher => decide (f.age ≤ 25)
      | .vocationalTraining => decide (f.age ≤ 25) && subsidyAllowed rmmg f.courseSubsidy
      | .postgraduate => decide (f.age ≤ 27)
      | .degreeInternship => decide (f.age ≤ 27) && subsidyAllowed rmmg f.courseSubsidy)

/-- Age gap between the two study tiers: at 26 a master's student qualifies, a bachelor's student does not. -/
theorem age_26_tiers (rmmg : Cents) :
    descendantEligible rmmg ⟨26, .none, .postgraduate, false, none⟩ = true ∧
    descendantEligible rmmg ⟨26, .none, .secondaryOrHigher, false, none⟩ = false := by
  simp [descendantEligible, activityAllowed]

/-- Student-worker income cliff at exactly 14 x RMMG. -/
theorem student_worker_cliff (rmmg : Cents) :
    descendantEligible rmmg ⟨20, .studentWorker (14 * rmmg), .secondaryOrHigher, false, none⟩ = true ∧
    descendantEligible rmmg ⟨20, .studentWorker (14 * rmmg + 1), .secondaryOrHigher, false, none⟩ = false := by
  simp [descendantEligible, activityAllowed]
  omega

/-! ## Art. 16 — guarantee period -/

/-- Source: DL 322/1990 [corpo] art. 16 n.os 1-2 (vigor 1900-01-01). 36 months, plus any contribution density fixed
for invalidity/old-age pensions (`densityMet` = true when none is fixed). -/
def guaranteeMet (months : Nat) (densityMet : Bool) : Bool := decide (36 ≤ months) && densityMet

/-! ## Art. 24-27 — amount of the survivor pensions -/

/-- Source: DL 322/1990 [corpo] art. 24 n.os 1-3 (vigor 1990-12-31). Base of the survivor pensions: the deceased's
invalidity/old-age pension before any limitation (n.º 2), or R/60 with fewer than 60 months with contributions. -/
def survivorBase (monthsWithContributions : Nat) (registeredR : Cents) (pensionBeforeLimitation : Cents) : Cents :=
  if monthsWithContributions < 60 then registeredR / 60 else pensionBeforeLimitation

/-- Source: DL 322/1990 [corpo] art. 25 (vigor 1900-01-01). Spouses/ex-spouses: 60% for one, 70% for more. -/
def spouseRate (n : Nat) : Rate := if n = 0 then 0 else if n = 1 then 60000 else 70000

/-- Source: DL 322/1990 [corpo] art. 26 (vigor 1900-01-01). Descendants: 20/30/40% with an entitled spouse,
40/60/80% without, for one, two, more than two. -/
def descendantRate (n : Nat) (spouseEntitled : Bool) : Rate :=
  let base : Rate := if n = 0 then 0 else if n = 1 then 20000 else if n = 2 then 30000 else 40000
  if spouseEntitled then base else 2 * base

/-- Source: DL 322/1990 [corpo] art. 27 (vigor 1900-01-01). Ascendants: 30%, 50%, 80% for one, two, three or more. -/
def ascendantRate (n : Nat) : Rate := if n = 0 then 0 else if n = 1 then 30000 else if n = 2 then 50000 else 80000

/-- Group amount = rate x base (per-holder split is art. 28, outside this batch). -/
def groupAmount (base : Cents) (r : Rate) : Cents := scaled base r / 100000

/-- Spouses and descendants together never exceed 110%, and reach it with ≥ 2 spouses and ≥ 3 descendants. -/
theorem spouses_plus_descendants_max (s d : Nat) :
    spouseRate s + descendantRate d (decide (0 < s)) ≤ 110000 ∧
    spouseRate 2 + descendantRate 3 true = 110000 := by
  refine ⟨?_, by decide⟩
  rcases s with _ | _ | s <;> rcases d with _ | _ | _ | d <;>
    simp [spouseRate, descendantRate] <;> omega

theorem descendants_double_without_spouse (d : Nat) :
    descendantRate d false = 2 * descendantRate d true := by simp [descendantRate]

/-- R/60 penalises careers under 60 months: base x months ≤ R. -/
theorem r60_penalises_short_careers (m : Nat) (R p : Cents) (hm : m < 60) (hR : 0 ≤ R) :
    survivorBase m R p * m ≤ R := by
  simp only [survivorBase, hm, if_true]
  unfold Cents at *
  have h1 : 0 ≤ R / 60 := Int.ediv_nonneg hR (by decide)
  have h2 : R / 60 * (m : Int) ≤ R / 60 * 60 :=
    Int.mul_le_mul_of_nonneg_left (by omega) h1
  have h3 : R / 60 * 60 ≤ R := Int.ediv_mul_le R (by decide)
  omega

/-! ## Art. 32, 33, 54 — death grant and funeral expenses -/

/-- Source: DL 322/1990 [corpo] art. 32 n.º 1 (vigor 2019-06-15). Death grant = 3 x IAS. -/
def deathGrant (ias : Cents) : Cents := 3 * ias

/-- Source: DL 322/1990 [corpo] art. 54 n.os 1-2 (vigor 2019-06-15). Funeral reimbursement to whoever paid,
capped at 3 x IAS. -/
def funeralReimbursement (ias expenses : Cents) : Cents := min expenses (3 * ias)

/-- Source: DL 322/1990 [corpo] art. 32 n.º 2 (vigor 2019-06-15). Grant to the holders: full if they bore the funeral
(or nobody claimed reimbursement); otherwise the difference between the grant and the funeral expenses, floored at 0. -/
def grantToHolders (ias : Cents) (holdersPaidFuneral : Bool) (thirdPartyExpenses : Option Cents) : Cents :=
  if holdersPaidFuneral then deathGrant ias
  else match thirdPartyExpenses with
    | none => deathGrant ias
    | some e => max 0 (deathGrant ias - e)

theorem reimbursement_plus_grant (ias e : Cents) :
    funeralReimbursement ias e + grantToHolders ias false (some e) = deathGrant ias := by
  simp only [funeralReimbursement, grantToHolders, deathGrant]
  unfold Cents at *
  simp only [Bool.false_eq_true, if_false, Int.min_def, Int.max_def]
  split <;> split <;> omega

/-- Source: DL 322/1990 [corpo] art. 54 n.º 3 (vigor 2019-06-15). Reimbursement requested within 90 days of the death
registration. -/
def reimbursementTimely (deathRegistration request : Date) : Bool :=
  decide (request.toDays ≤ deathRegistration.toDays + 90)

/-- Source: DL 322/1990 [corpo] art. 48 n.º 2 (vigor 2019-06-15). Death grant requested within 180 days of the death
registration (or of the disappearance, art. 6 presumption). -/
def grantTimely (referenceDate request : Date) : Bool :=
  decide (request.toDays ≤ referenceDate.toDays + 180)

/-- Source: DL 322/1990 [corpo] art. 54 n.º 4 (vigor 2019-06-15); art. 50 n.º 4 (vigor 2013-07-01). Without proof of
funeral payment the holders are paid only once the 90-day reimbursement window has closed with no request. -/
def grantPayableNow (deathRegistration today : Date) (proofOfPayment reimbursementRequested : Bool) : Bool :=
  proofOfPayment || (decide (deathRegistration.toDays + 90 < today.toDays) && !reimbursementRequested)

theorem reimbursement_window_before_grant_deadline (t : Date) :
    t.toDays + 90 < t.toDays + 180 := by omega

/-- Best two of a list (art. 33 n.º 1). -/
def top2 : List Cents → Cents × Cents
  | [] => (0, 0)
  | x :: xs =>
    let p := top2 xs
    if p.1 ≤ x then (x, p.1) else if p.2 ≤ x then (p.1, x) else p

/-- Source: DL 322/1990 [corpo] art. 33 n.os 1-2 (vigor 1900-01-01). Reference remuneration: 1/24 of the two best
years among the last five calendar years with contributions; 1/24 of all registered pay if under two years. -/
def referenceRemuneration (lastFiveYears : List Cents) (contributionMonths : Nat) : Cents :=
  if contributionMonths < 24 then lastFiveYears.foldl (· + ·) 0 / 24
  else let p := top2 lastFiveYears; (p.1 + p.2) / 24

/-- Source: DL 322/1990 [corpo] art. 33 n.os 3-4 (vigor 1900-01-01). Pensioner: the higher of the post-pension and
pre-pension averages, adjusted by the wage-update factor at the death (milli-percent, 100000 = 1). -/
def pensionerReference (postPension prePension : Cents) (wageFactor : Rate) : Cents :=
  scaled (max postPension prePension) wageFactor / 100000

theorem top2_example : referenceRemuneration [1200, 2400, 1800, 600, 2400] 60 = 200 := by decide

/-! ## Art. 36 and 48 n.º 1 — start of the pension -/

/-- First day of the month after `d`. -/
def firstOfNextMonth (d : Date) : Date := if d.m = 12 then ⟨d.y + 1, 1, 1⟩ else ⟨d.y, d.m + 1, 1⟩

/-- Source: DL 322/1990 [corpo] art. 36 n.os 1-3 (vigor 2012-07-01); art. 48 n.º 1 (vigor 2019-06-15). The pension
(requestable at any time) is due from the month after the death if requested within six months, else from the month
after the request; for a nascituro not before the month after birth; when it depends on a judgment, from the month after
the determining event (payment waits for the final judgment, art. 53 n.º 4). -/
def pensionStart (death request : Date) (nascituroBirth judicialEvent : Option Date) : Date :=
  let general :=
    match judicialEvent with
    | some e => firstOfNextMonth e
    | none => if request ≤ addMonths death 6 then firstOfNextMonth death else firstOfNextMonth request
  match nascituroBirth with
  | none => general
  | some b => if firstOfNextMonth b ≤ general then general else firstOfNextMonth b

/-- A request one day late costs the months between death and request. -/
theorem late_request_example :
    pensionStart ⟨2024, 1, 15⟩ ⟨2024, 7, 15⟩ none none = ⟨2024, 2, 1⟩ ∧
    pensionStart ⟨2024, 1, 15⟩ ⟨2024, 7, 16⟩ none none = ⟨2024, 8, 1⟩ := by decide

/-! ## Art. 38 — duration of the spouses' pension -/

/-- Source: DL 322/1990 [corpo] art. 38 n.os 1-3 (vigor 2019-06-15). End date of the pension of a spouse, ex-spouse or
unido de facto (`none` = unlimited): five years if under 35 at the death, extended to 31 December of the year the
common descendants' right ceases; unlimited if 35 at the death, if 35 is reached while entitled, or if totally and
permanently incapacitated. -/
def spousePensionEnd (birth death : Date) (totalIncapacity : Bool) (descendantsCease : Option Date) : Option Date :=
  let five := addYears death 5
  let endD := match descendantsCease with
    | none => five
    | some c => if five < (⟨c.y, 12, 31⟩ : Date) then ⟨c.y, 12, 31⟩ else five
  let b35 := addYears birth 35
  if totalIncapacity || b35 ≤ endD then none else some endD

/-- Under 35 at death but turning 35 within five years: unlimited. Under 30: five years. -/
theorem five_year_limit_bites_under_30 :
    spousePensionEnd ⟨1990, 6, 1⟩ ⟨2021, 6, 1⟩ false none = none ∧
    spousePensionEnd ⟨1995, 6, 1⟩ ⟨2021, 6, 1⟩ false none = some ⟨2026, 6, 1⟩ := by decide

/-- The n.º 3 extension can push the term past the 35th birthday, making the pension unlimited by n.º 2 a). -/
theorem extension_makes_unlimited :
    spousePensionEnd ⟨1993, 6, 1⟩ ⟨2021, 6, 1⟩ false none = some ⟨2026, 6, 1⟩ ∧
    spousePensionEnd ⟨1993, 6, 1⟩ ⟨2021, 6, 1⟩ false (some ⟨2028, 3, 1⟩) = none := by decide

/-! ## Art. 39 — descendants' pension and the academic year -/

/-- Period within the academic cycle. -/
inductive AcademicPeriod | academicYear | followingHolidays
  deriving DecidableEq, Repr

/-- Source: DL 322/1990 [corpo] art. 39 n.os 1-2 (vigor 2019-06-15). An enrolment-dependent pension covers the academic
year in which requirements were met and the following holidays (even if they lapse meanwhile); it is kept for one
academic year (and holidays) when enrolment failed by numerus clausus. -/
def enrolmentPensionDue (requirementsMetForYear firstYearBlockedByNumerusClausus : Bool) (_p : AcademicPeriod) : Bool :=
  requirementsMetForYear || firstYearBlockedByNumerusClausus

/-! ## Art. 50 — instruction of the request -/

/-- Source: DL 322/1990 [corpo] art. 50 n.º 2 (vigor 2013-07-01). A process stalled for more than 90 days after the
communication to the applicant, for reasons imputable to them, is archived (a new request is needed). -/
def archived (communication today : Date) (imputableToApplicant : Bool) : Bool :=
  imputableToApplicant && decide (communication.toDays + 90 < today.toDays)

end Law.Acts.DL_322_1990.P007
