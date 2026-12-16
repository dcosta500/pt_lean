import Law.Common

/-!
# DL 158/2006: RABC and rent subsidy (subsídio de renda) for pre-RAU housing leases (batch 007)

## Articles formalized
* 1: scope. n.º 2-3: the cumulative conditions under which a pre-RAU contract stays in the original Lei 6/2006
  regime (and so in the subsidy regime of this DL); n.º 4 a): the social-response group (65+ or disability ≥ 60 %
  and RABC < 5 RMNA); n.º 5 b): which criteria of Lei 6/2006 art. 35 n.º 2 fix the rent of a 65+/disabled tenant
  without agreement, during and after the five-year period.
* 2: who is a dependent (n.º 2) and who belongs to the household (n.º 1, n.º 3).
* 3: RMNA = 14 × RMMG; renda base = Tx × RABC / 12.
* 5: the RABC correction (n.º 1-4: add cohabitants' income, deduct 0,5 RMNA per dependent and per disabled person,
  cumulative) and the 3/5/15 RMNA declaration of n.º 7.
* 6: eligibility for the subsidy (RABC < 3 RMNA, or 65+ and RABC < 5 RMNA).
* 7: 45-day decision deadline, rejeição liminar (n.º 3-5).
* 7-A: deferral of the next rent increase and the tenant's 15-day communication duty.
* 8: grounds of refusal (n.º 1) and exclusion (n.º 2: art. 45 update; subsidy < 5 % RMMG).
* 10: Tx = 10 × RABC / RMNA (in %), rounded to tenths, clamped to [15 %, 30 %].
* 13: subsidy due from the month after the application, 12-month periods, automatic renewal.
* 14: 15-day duty to report changes (5 % income change), 45-day decision effective the month after the
  application, lapse on death without the transmissário's communication.
* 15: 15 working days to produce evidence, biennial re-evaluation, cessation and restitution on fraud.
* 17: 15-day deadline for social security to forward the file to the INH.
* 18: quarterly transfers in the first month of the quarter; accounts by 31 January of the following year.
* 19-A: the 2012/2013 transitional regime: 60-day deadline for the RABC proof, date from which the updated rent is
  due and from which the increase is recovered, monthly recovery cap of half the rent, tenant liability and its
  six-month floor, non-imputability exception.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`). RMMG is a parameter (`rmmg`); RMNA = 14 × RMMG.
* Art. 10 "arredondado às décimas": round half up to 0,1 % (= 100 milli-percent). RABC may be negative after the
  art. 5 deductions; the clamp of n.º 2 then gives 15 %.
* Renda base (art. 3 f)) is kept exact: `rendaBaseScaled = RABC × Tx`, i.e. 12 × 100 000 times the monthly amount in
  cents (the statute gives no rounding). The art. 11 amount (read from the DB, outside the batch, defined locally)
  is kept in the same scaled unit.
* Judgments and facts outside the computation ("imputável", "idóneas", property location, etc.) are `Bool` inputs.
  Dates are `Law.Date`; "mês seguinte" is computed on a year-month pair.
* Art. 15 n.º 2 counts working days: the caller supplies the number of working days elapsed.
* Art. 1 n.º 2 a): the entry-into-force date of Lei 31/2012 is a parameter (not in the batch text).

## Notes (not findings)
* Art. 5 n.º 7 and art. 17 n.º 3 test whether the RABC "é ou não superior a 3, 5 ou 15 RMNA", while art. 6 uses
  "inferior a três/cinco RMNA": at RABC exactly 3 RMNA (or 5), a "não superior" declaration does not settle
  eligibility (`declaration_does_not_decide_art6_at_boundary`). A cent-exact edge case, noted only.
* Art. 8 n.º 1 a) (renda base ≥ renda actualizada) is exactly the case in which the art. 11 n.º 1 amount is not
  positive (`refusal_a_iff_nonpositive_amount`): the ground restates the formula.
* Art. 10: for every RABC ≥ 3 RMNA the Tx is 30 %, so in the 65+ branch of art. 6 b) (3 to 5 RMNA) the rate is flat.
* Art. 2 n.º 2: b) and c) use "não ... superiores à RMMG" (≤), d) uses "inferior à RMMG" (<); a harmless asymmetry.
* Art. 6 b) protects only age 65+, whereas art. 1 n.º 4-5 (new regime) also protect disability ≥ 60 %; art. 6
  concerns the old-regime contracts of art. 1 n.º 2, so this is not treated as an inconsistency.
* Art. 19-A n.º 5 b): a tenant who wrongly invoked RABC < 5 RMNA is liable only above 6 RMNA (20 % margin);
  between 5 and 6 RMNA the landlord only recovers the increase under n.º 3-4 (`art19A_tolerance_band`).
* Art. 7 n.º 3 / art. 14 n.º 3 / art. 17 still name the INH and the "serviços de segurança social" while art. 7
  n.º 4 names the IHRU, I.P.; a renaming artefact, no rule changes.
* Art. 19-A is spent in practice (2012/2013 and years with the subsidy suspension, n.º 10) but is formalized because
  its rules are computable.

## Left out
Art. 5 n.º 5-6, 8-9 and art. 7 n.º 1-2 (competence, models, confidentiality), art. 17 n.º 1, 3-4 (competence and
data exchange), art. 18 n.º 3 (budget allocation) beyond the dates, art. 1 n.º 4 b) (no content).
-/

namespace Law.Acts.DL_158_2006.P007

open Law

/-- `omega` after exposing `Cents`/`Rate` as `Int`. -/
macro "lomega" : tactic => `(tactic| ((try simp only [Law.Cents, Law.Rate] at *) <;> omega))

/-! ## Calendar helpers -/

/-- A calendar month (year, month 1..12). -/
structure YM where
  y : Nat
  m : Nat
  deriving DecidableEq, Repr

/-- Month `k` months after `t`. -/
def YM.add (t : YM) (k : Nat) : YM :=
  let n := t.y * 12 + (t.m - 1) + k
  ⟨n / 12, n % 12 + 1⟩

def ymOf (d : Date) : YM := ⟨d.y, d.m⟩

/-! ## Art. 3 — definitions -/

/-- Source: DL 158/2006 [corpo] art. 3 a) (vigor 2013-01-01). RMNA = RMMG × 14. -/
def rmna (rmmg : Cents) : Cents := 14 * rmmg

/-! ## Art. 2 — household and dependents -/

/-- Kinds of potential dependents in art. 2 n.º 2. -/
inductive DepKind
  /-- a) child, adopted or stepchild, or under guardianship (n.º 2 a)-c)). -/
  | child
  /-- d) ascendant. -/
  | ascendant
  deriving DecidableEq, Repr

structure Person where
  kind : DepKind
  age : Nat
  emancipated : Bool
  /-- annual income, cents. -/
  annualIncome : Cents
  /-- monthly income, cents (for d)). -/
  monthlyIncome : Cents
  /-- attends 11.º/12.º year, médio or superior education. -/
  inEducation : Bool
  /-- unfit for work and to earn a living. -/
  unfitForWork : Bool

/-- Source: DL 158/2006 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Dependents: a) minors not emancipated;
b) adults up to 25 in 11.º/12.º year or higher education with annual income ≤ RMMG; c) adults unfit for work with
income ≤ RMMG; d) ascendants with monthly income < RMMG. -/
def isDependent (rmmg : Cents) (p : Person) : Bool :=
  match p.kind with
  | .child =>
      (p.age < 18 && !p.emancipated)
      || (18 ≤ p.age && p.age ≤ 25 && decide (p.annualIncome ≤ rmmg) && p.inEducation)
      || (18 ≤ p.age && p.unfitForWork && decide (p.annualIncome ≤ rmmg))
  | .ascendant => decide (p.monthlyIncome < rmmg)

/-- Relation of a person to the tenant (art. 2 n.º 1). -/
inductive Relation
  | dependentOfTenant
  | spouseNotSeparated
  | separatedOrFormerSpouse
  | unionDeFacto (years : Nat) (residesInLocado : Bool)
  | ascendant
  | dependentOfMember
  | other
  deriving DecidableEq, Repr

/-- Source: DL 158/2006 [corpo] art. 2 n.º 1 e n.º 3 (vigor 1900-01-01). Membership of the household: dependents of
the tenant always; the others listed in a)-d) only if living with the tenant in comunhão de habitação; a union de
facto counts only after more than two years with residence in the locado. When the tenant lives away for illness or
institutionalisation (n.º 3), the household is formed by those listed who live in the locado. -/
def inHousehold (r : Relation) (livesWithTenant livesInLocado tenantAwayForCare : Bool) : Bool :=
  let together := if tenantAwayForCare then livesInLocado else livesWithTenant
  match r with
  | .dependentOfTenant => if tenantAwayForCare then livesInLocado else true
  | .spouseNotSeparated | .separatedOrFormerSpouse | .ascendant | .dependentOfMember => together
  | .unionDeFacto y res => together && decide (y > 2) && res
  | .other => false

/-! ## Art. 5 — RABC -/

/-- Source: DL 158/2006 [corpo] art. 5 n.º 1-4 (vigor 2013-01-01). RABC = RAB of the household + income of persons
cohabiting for more than one year − 0,5 RMNA per dependent − 0,5 RMNA per person with disability ≥ 60 %
(deductions cumulative). `dependents` counts those of the household and of the cohabitants (n.º 1 b)). -/
def rabc (rmmg rab cohabitantsIncome : Cents) (dependents disabled : Nat) : Cents :=
  rab + cohabitantsIncome - (dependents : Int) * (rmna rmmg / 2) - (disabled : Int) * (rmna rmmg / 2)

/-- Each dependent or disabled person lowers the RABC by exactly 7 RMMG. -/
theorem rabc_deduction_seven_rmmg (rmmg rab c : Cents) (d k : Nat) :
    rabc rmmg rab c d k = rab + c - 7 * rmmg * ((d : Int) + k) := by
  unfold rabc rmna
  have : 14 * rmmg / 2 = 7 * rmmg := by lomega
  rw [this, Int.mul_add, Int.mul_comm (d : Int), Int.mul_comm (k : Int)]; lomega

/-- Source: DL 158/2006 [corpo] art. 5 n.º 7 (vigor 2013-01-01). The tax office's declaration for art. 1 n.º 2
contracts: whether the RABC is or is not above 3, 5 or 15 RMNA (`k` ∈ {3, 5, 15}). -/
def aboveMultiple (rmmg r : Cents) (k : Nat) : Bool := decide (r > (k : Int) * rmna rmmg)

/-! ## Art. 6 — eligibility -/

/-- Source: DL 158/2006 [corpo] art. 6 (vigor 2013-01-01). Tenants of art. 1 n.º 2 contracts are entitled if the
RABC is below 3 RMNA, or if aged 65 or more and the RABC is below 5 RMNA. -/
def eligible (rmmg r : Cents) (age : Nat) (art1n2Contract : Bool) : Bool :=
  art1n2Contract && (decide (r < 3 * rmna rmmg) || (decide (65 ≤ age) && decide (r < 5 * rmna rmmg)))

/-- For a 65+ tenant the threshold is simply 5 RMNA (branch a) is absorbed). -/
theorem eligible_senior (rmmg r : Cents) (age : Nat) (h : 65 ≤ age) (hm : 0 ≤ rmmg) :
    eligible rmmg r age true = decide (r < 5 * rmna rmmg) := by
  unfold eligible rmna
  by_cases h1 : r < 5 * (14 * rmmg) <;> by_cases h2 : r < 3 * (14 * rmmg) <;> simp_all <;> lomega

/-- Note: at RABC = 3 RMNA the declaration says "not above 3 RMNA" but art. 6 a) ("inferior") is not met. -/
theorem declaration_does_not_decide_art6_at_boundary (rmmg : Cents) :
    aboveMultiple rmmg (3 * rmna rmmg) 3 = false ∧ eligible rmmg (3 * rmna rmmg) 30 true = false := by
  unfold aboveMultiple eligible rmna; simp <;> lomega

/-! ## Art. 10 — taxa de esforço -/

/-- Source: DL 158/2006 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Tx (in tenths of a percent) =
10 × RABC / RMNA %, rounded half up to the tenth. -/
def txTenthsRaw (rmmg r : Cents) : Int := (200 * r + rmna rmmg) / (2 * rmna rmmg)

/-- Source: DL 158/2006 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Tx clamped to [15 %, 30 %], in milli-percent. -/
def tx (rmmg r : Cents) : Rate := 100 * max 150 (min 300 (txTenthsRaw rmmg r))

theorem tx_bounds (rmmg r : Cents) : 15000 ≤ tx rmmg r ∧ tx rmmg r ≤ 30000 := by
  unfold tx; lomega

/-- From 3 RMNA upward the rate is flat at 30 %. -/
theorem tx_flat_above_three (rmmg r : Cents) (hm : 0 < rmmg) (h : 3 * rmna rmmg ≤ r) : tx rmmg r = 30000 := by
  unfold tx txTenthsRaw
  have hp : 0 < 2 * rmna rmmg := by unfold rmna; lomega
  have : 300 ≤ (200 * r + rmna rmmg) / (2 * rmna rmmg) := by
    apply (Int.le_ediv_iff_mul_le hp).2
    unfold rmna at *; lomega
  lomega

/-- Up to 1,5 RMNA (below 1,45 RMNA, before rounding) the rate is the 15 % floor. -/
theorem tx_floor_low (rmmg r : Cents) (hm : 0 < rmmg) (h : 100 * r < 145 * rmna rmmg) : tx rmmg r = 15000 := by
  unfold tx txTenthsRaw
  have hp : 0 < 2 * rmna rmmg := by unfold rmna; lomega
  have : (200 * r + rmna rmmg) / (2 * rmna rmmg) < 150 := by
    apply (Int.ediv_lt_iff_lt_mul hp).2
    unfold rmna at *; lomega
  lomega

/-- Tx is monotone in the RABC. -/
theorem tx_mono (rmmg r s : Cents) (hm : 0 < rmmg) (h : r ≤ s) : tx rmmg r ≤ tx rmmg s := by
  unfold tx txTenthsRaw
  have hp : 0 < 2 * rmna rmmg := by unfold rmna; lomega
  have : (200 * r + rmna rmmg) / (2 * rmna rmmg) ≤ (200 * s + rmna rmmg) / (2 * rmna rmmg) :=
    Int.ediv_le_ediv hp (by lomega)
  lomega

/-! ## Art. 3 f), art. 11 — renda base and subsidy amount -/

/-- Scale of the exact renda base: 12 months × 100 000 (milli-percent of a cent). -/
def scale : Int := 1200000

/-- Source: DL 158/2006 [corpo] art. 3 f) (vigor 2013-01-01). Renda base = Tx × RABC / 12, kept exact as
`scale` × monthly cents. -/
def rendaBaseScaled (rmmg r : Cents) : Int := r * tx rmmg r

/-- Source: DL 158/2006 [corpo] art. 11 n.º 1-3 (vigor 1900-01-01). Monthly subsidy (scaled): renda nova − renda base,
or renda nova − renda cessante if the cessante is ≥ the base; never above one RMMG. Outside the batch; defined
locally because art. 8 n.º 2 b) depends on it. -/
def subsidyScaled (rmmg r : Cents) (rendaNova rendaCessante : Cents) : Int :=
  let base := rendaBaseScaled rmmg r
  let raw := if rendaCessante * scale ≥ base then rendaNova * scale - rendaCessante * scale
             else rendaNova * scale - base
  min raw (rmmg * scale)

theorem subsidy_le_rmmg (rmmg r n c : Cents) : subsidyScaled rmmg r n c ≤ rmmg * scale := by
  unfold subsidyScaled; lomega

/-! ## Art. 8 — refusal and exclusion -/

/-- Facts for art. 8 n.º 1 b) and c). -/
structure RefusalFacts where
  /-- tenant, spouse or união de facto partner (> 2 years) resides in Lisboa/Porto or limítrofes. -/
  residesLisbonPorto : Bool
  /-- owns a dwelling in those concelhos or limítrofes. -/
  ownsInLisbonPortoArea : Bool
  /-- owns a dwelling in the concelho of residence (rest of the country). -/
  ownsInOwnConcelho : Bool
  /-- that dwelling is unoccupied. -/
  unoccupied : Bool
  /-- acquired after the start of the lease. -/
  acquiredAfterLease : Bool
  /-- acquired by succession mortis causa. -/
  bySuccession : Bool
  /-- provides hospedagem or sublets part or all of the dwelling. -/
  hospedagemOrSublet : Bool

/-- Source: DL 158/2006 [corpo] art. 8 n.º 1 (vigor 2013-01-01). Refusal grounds: a) renda base ≥ renda actualizada;
b) unoccupied dwelling owned in the relevant area, acquired after the lease, not by succession; c) hospedagem or
subletting. -/
def refused (rmmg r rendaActualizada : Cents) (f : RefusalFacts) : Bool :=
  decide (rendaBaseScaled rmmg r ≥ rendaActualizada * scale)
  || ((if f.residesLisbonPorto then f.ownsInLisbonPortoArea else f.ownsInOwnConcelho)
      && f.unoccupied && f.acquiredAfterLease && !f.bySuccession)
  || f.hospedagemOrSublet

/-- Source: DL 158/2006 [corpo] art. 8 n.º 2 (vigor 2013-01-01). No subsidy when the rent is updated under art. 45 of
the original Lei 6/2006, or when the monthly amount is below 5 % of the RMMG. -/
def excluded (art45Update : Bool) (rmmg amountScaled : Int) : Bool :=
  art45Update || decide (amountScaled * 100000 < rmmg * scale * 5000)

/-- Note: ground a) is exactly "the art. 11 n.º 1 difference is not positive". -/
theorem refusal_a_iff_nonpositive_amount (rmmg r n : Cents) :
    decide (rendaBaseScaled rmmg r ≥ n * scale) = decide (n * scale - rendaBaseScaled rmmg r ≤ 0) := by
  by_cases h : rendaBaseScaled rmmg r ≥ n * scale <;> simp [h] <;> lomega

/-! ## Art. 1 — scope and rent criteria -/

/-- Inputs of art. 1 n.º 2-3. -/
structure Art1Facts where
  /-- contract for housing concluded before the RAU. -/
  preRAU : Bool
  /-- n.º 3: date of the landlord's communication under art. 34 n.º 2 of the original Lei 6/2006, if any. -/
  updateStart : Option Date
  /-- b) i): phased update over 2, 5 or 10 years running at the entry into force of Lei 31/2012. -/
  phasingRunning : Bool
  /-- b) ii): conditions of art. 35 of the original Lei 6/2006 met at that date. -/
  art35Conditions : Bool
  /-- c) i): landlord communicated to the IHRU the option for the original regime. -/
  optedOriginal : Bool
  /-- c) ii): rent continues / starts to be updated under the original regime. -/
  updatedUnderOriginal : Bool

/-- Source: DL 158/2006 [corpo] art. 1 n.º 2 e n.º 3 (vigor 2015-01-18). The pre-RAU contract falls under the RABC and
subsidy regime of this DL when, cumulatively: a) the landlord started the update (date of the art. 34 n.º 2
communication) by the entry into force of Lei 31/2012 (`lei31InForce`, parameter); b) phasing running or art. 35
conditions met; c) option communicated to the IHRU or rent updated under the original regime. -/
def art1n2Applies (lei31InForce : Date) (f : Art1Facts) : Bool :=
  f.preRAU
  && (match f.updateStart with | some d => decide (d ≤ lei31InForce) | none => false)
  && (f.phasingRunning || f.art35Conditions)
  && (f.optedOriginal || f.updatedUnderOriginal)

/-- Source: DL 158/2006 [corpo] art. 1 n.º 4 a) (vigor 2015-01-18). Target group of the social response after the
five-year period: tenant aged 65+ or with disability ≥ 60 % (`disabilityPct` in %) and household RABC < 5 RMNA. -/
def socialResponseGroupA (rmmg r : Cents) (age disabilityPct : Nat) : Bool :=
  (decide (65 ≤ age) || decide (60 ≤ disabilityPct)) && decide (r < 5 * rmna rmmg)

/-- Which criteria of art. 35 n.º 2 of Lei 6/2006 (as amended by Lei 31/2012) fix the rent. -/
inductive RentCriteria
  /-- alíneas a), b) e c). -/
  | abc
  /-- alíneas a) e b). -/
  | ab
  /-- agreement between the parties. -/
  | agreed
  deriving DecidableEq, Repr

/-- Source: DL 158/2006 [corpo] art. 1 n.º 5 b) (vigor 2015-01-18). For a 65+/disabled tenant without agreement:
during the five years, a)-c) if RABC < 5 RMNA, else a)-b); afterwards a)-b). -/
def rentCriteriaProtected (rmmg r : Cents) (agreement withinFiveYears : Bool) : RentCriteria :=
  if agreement then .agreed
  else if withinFiveYears then (if r < 5 * rmna rmmg then .abc else .ab)
  else .ab

/-! ## Art. 7, 7-A — application -/

/-- Source: DL 158/2006 [corpo] art. 7 n.º 3 (vigor 2013-01-01). Decision deadline: 45 days from the complete
application. -/
def decisionDeadline (completeApplication : Date) : Date := completeApplication.addDays 45

/-- Outcome of the admissibility check. -/
inductive Admission | rejectedLiminarly | admitted
  deriving DecidableEq, Repr

/-- Source: DL 158/2006 [corpo] art. 7 n.º 4 e n.º 5 (vigor 2013-01-01). Missing authorisation of access to tax and
pension data (by applicant, household members or cohabitants) or a missing mandatory element: rejeição liminar. -/
def admission (allAuthorisations allMandatoryElements : Bool) : Admission :=
  if allAuthorisations && allMandatoryElements then .admitted else .rejectedLiminarly

/-- Source: DL 158/2006 [corpo] art. 7-A n.º 1 (vigor 2013-01-01). If the application was communicated to the
landlord, the next increase applies only from the month after the tenant communicates the grant (arrears recovered);
otherwise from its normal month. -/
def increaseStartMonth (applicationCommunicated : Bool) (normalStart : YM) (grantCommunicated : Date) : YM :=
  if applicationCommunicated then (ymOf grantCommunicated).add 1 else normalStart

/-- Source: DL 158/2006 [corpo] art. 7-A n.º 2 (vigor 2013-01-01). The tenant must communicate the decision within 15
days of learning of it, on pain of indemnifying the damage. -/
def tenantLiableForSilence (knowledge communication : Option Date) (today : Date) : Bool :=
  match knowledge with
  | none => false
  | some k =>
    match communication with
    | some c => decide (c > k.addDays 15)
    | none => decide (today > k.addDays 15)

/-! ## Art. 13, 14 — duration and changes -/

/-- Source: DL 158/2006 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The subsidy is due from the month after the initial
application, for 12 months; `period` renewals (automatic, n.º 2) shift the window by 12 months each. Returns the first
and last month of the `period`-th period (0 = initial). -/
def subsidyPeriod (application : Date) (period : Nat) : YM × YM :=
  let start := (ymOf application).add (1 + 12 * period)
  (start, start.add 11)

/-- Source: DL 158/2006 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Automatic renewal unless a change of circumstances
under art. 14 occurs; the RABC is uplifted by inflation (`inflation` in milli-percent). -/
def renewalRabcScaled (r : Cents) (inflation : Rate) : Int := r * (100000 + inflation)

/-- Source: DL 158/2006 [corpo] art. 14 n.º 1 (vigor 1900-01-01). A change of income of 5 % or more (either way), of
household composition or of the correction factors must be reported. -/
def mustReport (oldIncome newIncome : Cents) (compositionChanged factorsChanged : Bool) : Bool :=
  decide (20 * (newIncome - oldIncome) ≥ oldIncome ∨ 20 * (oldIncome - newIncome) ≥ oldIncome)
  || compositionChanged || factorsChanged

/-- Source: DL 158/2006 [corpo] art. 14 n.º 2 e n.º 4 (vigor 1900-01-01). Reporting deadline: 15 days from the facts
(also for the transmissário after the holder's death). -/
def reportDeadline (facts : Date) : Date := facts.addDays 15

/-- Source: DL 158/2006 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Decision within 45 days of the complete change
request; it takes effect from the month after the request. -/
def changeDecision (request : Date) : Date × YM := (request.addDays 45, (ymOf request).add 1)

/-- Source: DL 158/2006 [corpo] art. 14 n.º 4 (vigor 1900-01-01). On the holder's death the subsidy survives only if
the lease passes to someone who meets the conditions and who communicates it within the deadline. -/
def survivesDeath (transmissaryQualifies : Bool) (death : Date) (communication : Option Date) : Bool :=
  transmissaryQualifies &&
    (match communication with | some c => decide (c ≤ reportDeadline death) | none => false)

/-- The change decision may be issued after the month in which it takes effect (retroactive effect). -/
theorem change_decision_retroactive : (changeDecision ⟨2024, 1, 20⟩).2 = ⟨2024, 2⟩ ∧
    (changeDecision ⟨2024, 1, 20⟩).1 = ⟨2024, 3, 5⟩ := by decide

/-! ## Art. 15 — inspection -/

/-- Source: DL 158/2006 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Evidence must be produced within 15 working days of
receipt of the notification (`workingDaysElapsed` counted by the caller). -/
def evidenceOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 15)

/-- Source: DL 158/2006 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Re-evaluation of the maintenance conditions every
two years: the years of the re-evaluations after a grant in year `y0`. -/
def reevaluationYear (y0 k : Nat) : Nat := y0 + 2 * (k + 1)

/-- Source: DL 158/2006 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Fraud (false statements, omissions) leading to the
unlawful subsidy: immediate cessation and restitution of all amounts unduly paid. Returns (payment continues,
amount to restitute). -/
def fraudOutcome (fraud : Bool) (undulyPaid : Cents) : Bool × Cents :=
  if fraud then (false, undulyPaid) else (true, 0)

/-! ## Art. 17 — instruction -/

/-- Source: DL 158/2006 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Social security forwards the file to the INH within
15 days of the complete application. -/
def forwardingDeadline (completeApplication : Date) : Date := completeApplication.addDays 15

/-! ## Art. 18 — funding -/

/-- Source: DL 158/2006 [corpo] art. 18 n.º 1 e n.º 3 (vigor 1900-01-01). Transfers for a quarter are made in the
first month of that quarter: the month of transfer for a payment month `m`. -/
def transferMonth (t : YM) : YM := ⟨t.y, 3 * ((t.m - 1) / 3) + 1⟩

/-- Source: DL 158/2006 [corpo] art. 18 n.º 2 e n.º 4 (vigor 1900-01-01). The CGD (subsidies) and the IGFSS
(administration costs) render the accounts of year `y` by 31 January of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

theorem transferMonth_in_quarter (t : YM) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    (transferMonth t).m ≤ t.m ∧ t.m < (transferMonth t).m + 3 ∧ (transferMonth t).m % 3 = 1 := by
  unfold transferMonth; simp only; lomega

/-! ## Art. 19-A — transitional regime (2012/2013) -/

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 2 (vigor 2013-01-01). The RABC proof must reach the landlord within 60
days of the notification of the 2012 IRS assessment. -/
def proofDeadline (irsNotification : Date) : Date := irsNotification.addDays 60

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 2 e n.º 7 (vigor 2013-01-01). The tenant loses the < 5 RMNA regime if
the proof is late or missing, unless that is not imputable to the tenant. -/
def keepsBelowFiveRegime (irsNotification : Date) (proofSent : Option Date) (imputable : Bool) : Bool :=
  match proofSent with
  | some s => decide (s ≤ proofDeadline irsNotification) || !imputable
  | none => !imputable

/-- First day of the second month after `d`. -/
def firstOfSecondMonthAfter (d : Date) : Date :=
  let t := (ymOf d).add 2
  ⟨t.y, t.m, 1⟩

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 3 (vigor 2013-01-01). The updated rent is due from the 1st day of the
2nd month after the tenant receives the landlord's figure; the increase is recovered back to the 1st day of the 2nd
month after the landlord received the tenant's n.º 1 communication. Returns (due from, recovered from). -/
def art19ADates (tenantReceivesValue landlordReceivesN1 : Date) : Date × Date :=
  (firstOfSecondMonthAfter tenantReceivesValue, firstOfSecondMonthAfter landlordReceivesN1)

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 3 a) e b) (vigor 2013-01-01). Criteria for the recovered value:
a)-c) of art. 35 n.º 2 if RABC < 5 RMNA, else a)-b). -/
def art19ACriteria (rmmg r : Cents) : RentCriteria := if r < 5 * rmna rmmg then .abc else .ab

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 4 (vigor 2013-01-01). Monthly recovery instalment: at most half the
updated monthly rent, unless agreed otherwise; on termination of the contract everything is due at once. -/
def recoveryInstalment (outstanding updatedRent : Cents) (agreedInstalment : Option Cents) (terminated : Bool) :
    Cents :=
  if terminated then outstanding
  else match agreedInstalment with
    | some a => min a outstanding
    | none => min outstanding (updatedRent / 2)

theorem recovery_capped (o u : Cents) : recoveryInstalment o u none false ≤ u / 2 := by
  unfold recoveryInstalment; simp only [Bool.false_eq_true, ↓reduceIte]; lomega

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 5 e n.º 7 (vigor 2013-01-01). The tenant is liable for culpable damage
if a) the 2012 RABC proof was not sent within the deadline (unless not imputable), or b) the 2012 RABC exceeds
5 RMNA by more than 20 %. -/
def tenantLiable (rmmg r : Cents) (proofLate imputable culpa : Bool) : Bool :=
  culpa && ((proofLate && imputable) || decide (5 * r > 6 * (5 * rmna rmmg)))

/-- Source: DL 158/2006 [corpo] art. 19-A n.º 6 (vigor 2013-01-01). The indemnity is at least six months of rent
computed under art. 35 n.º 2 a)-b) (`rentAB`). -/
def indemnity (damage rentAB : Cents) : Cents := max damage (6 * rentAB)

/-- Note: up to 6 RMNA (so also between 5 and 6 RMNA, where the < 5 RMNA claim was wrong) a timely tenant is not
liable under n.º 5. -/
theorem art19A_tolerance_band (rmmg r : Cents) (h2 : r ≤ 6 * rmna rmmg) :
    tenantLiable rmmg r false true true = false := by
  unfold tenantLiable; simp; lomega

theorem indemnity_floor (d a : Cents) : 6 * a ≤ indemnity d a := by unfold indemnity; lomega

end Law.Acts.DL_158_2006.P007
