import Law.Common
import Law.IRC.Regimes

/-!
# DR 25/2009 (regime das depreciações e amortizações), batch 007

## Articles formalized (`[corpo]`)
* art. 2 (vigor 2015-04-27): valuation basis (n.º 1), acquisition cost (n.º 2), production cost (n.º 3),
  non-deductible VAT (n.º 4), depreciable value net of residual value and without dismantling costs (n.º 5),
  borrowing costs only when the pre-use period exceeds one year (n.º 6), exchange differences excluded (n.º 7).
* art. 3 (vigor 2015-04-27): minimum / maximum useful life from the straight-line rate (n.º 2), the five-year
  maximum for development projects (n.º 3), no deduction beyond the maximum life unless justified and accepted
  by the AT (n.º 5).
* art. 6 (vigor 1900-01-01): declining-balance quota with the 1,5 / 2 / 2,5 coefficients (n.º 1) and the switch to
  the remaining-life quotient (n.ºs 2-3).
* art. 9 (vigor 2015-04-27): shift uplift of up to 25 % / 50 % (n.º 1), declining-balance limits (n.º 2), other causes
  with AT authorisation requested by the end of the first period (n.º 3), the n.º 4 exclusions "em regra".
* art. 10 (vigor 2015-04-27): land excluded (n.ºs 1, 5), 25 % default land value or an accepted estimate (n.º 3),
  CIMI floor (n.º 4).
* art. 19 (vigor 1900-01-01): items up to 1 000 € fully deducted in one period unless part of a set (n.ºs 1-2),
  one-year maximum life (n.º 3).
* art. 22 (vigor 1900-01-01): a) declining balance only for entry into use from 1989-01-01; c) the 25 % of the
  matrix value floor when the CIMI value is not yet determined; e) which rate tables apply by entry date.

## Modelling choices and readings
* Money in cents, rates in milli-percent (100 % = 100000), coefficients in tenths (1,5 = 15). Percentages of
  amounts are floored to the cent (the statute states no rounding).
* Art. 2 n.º 1: revaluation under fiscal legislation (b) prevails over cost (a); market value (c) only when cost is
  unknown, capped by an AT correction when one is made (`Option`). The DB text of art. 2 is garbled: n.º 2 b) runs
  into n.º 3, and a second version of n.º 1 c) ("à data do reconhecimento inicial" instead of "à data da abertura
  de escrita") appears after n.º 3. The market-value date is therefore an input. DB artefact, noted.
* Art. 2 n.º 4: the non-deductible VAT is the amount fixed at entry into use; later regularisations are, by the text,
  not an input. Art. 2 n.º 6 "superior a um ano" is read as: entry into use strictly later than the same calendar
  day one year after the start of the pre-use period (29 February start: compared with the key 29 February of the
  next year, i.e. effectively 1 March).
* Art. 3: life in years = 100 % / rate. The maximum life is tested in months elapsed since the art. 1 n.º 2 event
  (n.º 4). The development-project exception (n.º 3) is more restrictive than the general rule when the rate is below
  40 % and more generous above (`dev_exception_two_sided`); with a rate below 20 % the five-year maximum falls
  below the minimum life (`dev_max_below_min`). The tables are not in the DB ("TABELA I/II" are empty stubs), so
  whether any rate for development projects is below 20 % cannot be checked: noted, not a finding.
* Art. 6 uses the same "de cinco ou seis anos" wording as CIRC art. 31 n.º 4; we use the interval reading and prove
  the coefficient equals `Law.IRC.Regimes.dbCoefI` (`coef_eq_circ`), so the literal gap already shown in
  `Law.IRC.Regimes.db_literal_gap` applies here too (not re-reported). The remaining life of n.º 2 is an input in
  whole years. Art. 22 a) calls the method "quotas degressivas" (art. 6: "quotas decrescentes"): terminology slip.
* Art. 9: the shift uplift and the n.º 3 other-cause uplift are combined by `max`, both capped at 50 %. Under the
  declining-balance method the uplift is unavailable in the first period and may not push the quota above the
  first-period quota; the plain quota itself is never reduced. "em regra" in n.º 4 is a `Bool` exception input.
* Art. 10: the CIMI floor of n.º 4 is read as applying to every land value, including an expressed contract value
  ("nunca pode, porém"); when the CIMI value is not yet determined, art. 22 c) supplies 25 % of the matrix value at
  acquisition. The depreciable value is clamped at 0 if the floor exceeds the global value.
* Art. 19: n.º 1 says "não ultrapassem (euro) 1000" while the map heading of n.º 3 says "custo unitário inferior a
  (euro) 1000"; an item of exactly 1 000 € qualifies (n.º 1 governs); the heading is a label, noted. The rule
  coincides with CIRC art. 33 (`small_item_eq_circ33`).

## Findings
None.

## Left out
* art. 21 (triaged `organisational`); art. 22 b), d), f) only refer to other provisions / prior regimes; art. 10 n.º 2
  (documentation duty); art. 3 n.º 1 (definition).
-/

namespace Law.Acts.DR_25_2009.P007
open Law

/-! ## Art. 2 — valorimetria -/

/-- Source: DR 25/2009 [corpo] art. 2 n.º 1 (vigor 2015-04-27). Asset value for the depreciation quotas:
fiscal revaluation (b), else known acquisition / production cost (a), else market value (c) capped by an AT
correction "quando se considere excedido". `none` = no basis available. -/
def valuationBasis (revalued : Option Cents) (cost : Option Cents) (market : Option Cents)
    (atCorrection : Option Cents) : Option Cents :=
  match revalued with
  | some v => some v
  | none =>
    match cost with
    | some c => some c
    | none =>
      match market with
      | some m => some (match atCorrection with | some k => min m k | none => m)
      | none => none

/-- Source: DR 25/2009 [corpo] art. 2 n.º 6 (vigor 2015-04-27). The pre-use period is "superior a um ano":
entry into use strictly after the same calendar day of the following year. -/
def preUseOverOneYear (start entry : Date) : Bool :=
  decide (entry > (⟨start.y + 1, start.m, start.d⟩ : Date))

/-- Inputs of art. 2 n.ºs 2, 4, 6. -/
structure AcqInputs where
  price : Cents
  accessory : Cents       -- n.º 2 a), up to entry into use
  improvements : Cents    -- n.º 2 b)
  nonDeductibleVAT : Cents -- n.º 4
  borrowingCosts : Cents  -- n.º 6, directly attributable, pre-use share
  preUseStart : Date
  entryIntoUse : Date

/-- Source: DR 25/2009 [corpo] art. 2 n.º 2 (vigor 2015-04-27). Acquisition cost = price + accessory costs +
improvements, plus non-deductible VAT (n.º 4) and borrowing costs only if the pre-use period exceeds one year
(n.º 6); exchange differences are not added (n.º 7). -/
def acquisitionCost (a : AcqInputs) : Cents :=
  a.price + a.accessory + a.improvements + a.nonDeductibleVAT +
    (if preUseOverOneYear a.preUseStart a.entryIntoUse then a.borrowingCosts else 0)

/-- Source: DR 25/2009 [corpo] art. 2 n.º 3 (vigor 2015-04-27). Production cost = raw materials and consumables +
direct labour + other direct costs + the attributable share of indirect costs of the production period; plus
non-deductible VAT (n.º 4) and borrowing costs under n.º 6. -/
def productionCost (materials labour otherDirect indirectShare vat borrowing : Cents)
    (preUseStart entry : Date) : Cents :=
  materials + labour + otherDirect + indirectShare + vat +
    (if preUseOverOneYear preUseStart entry then borrowing else 0)

/-- Source: DR 25/2009 [corpo] art. 2 n.º 5 (vigor 2015-04-27). Depreciable value: the n.º 1 value without
dismantling costs (a), minus the residual value (b). -/
def depreciableValue (value residual : Cents) : Cents := value - residual

/-- Borrowing-cost cliff: a pre-use period of exactly one year (same calendar day) adds nothing, one more day adds
all of it. -/
theorem borrowing_cliff (a : AcqInputs)
    (h1 : a.preUseStart = ⟨2020, 3, 10⟩) :
    acquisitionCost { a with entryIntoUse := ⟨2021, 3, 10⟩ } + a.borrowingCosts =
      acquisitionCost { a with entryIntoUse := ⟨2021, 3, 11⟩ } := by
  have e1 : ¬ ((⟨2021, 3, 10⟩ : Date) > ⟨2021, 3, 10⟩) := by decide
  have e2 : ((⟨2021, 3, 11⟩ : Date) > ⟨2021, 3, 10⟩) := by decide
  simp only [acquisitionCost, preUseOverOneYear, h1, Nat.reduceAdd, e1, e2, decide_false, decide_true,
    Bool.false_eq_true, if_false, if_true]
  simp only [Cents] at *
  omega

/-- Market value is used only when neither a revaluation nor the cost is known, and never above the AT
correction. -/
theorem market_value_capped (m k : Cents) :
    valuationBasis none none (some m) (some k) = some (min m k) ∧
    ∀ c, valuationBasis none (some c) (some m) (some k) = some c := by
  simp [valuationBasis]

/-! ## Art. 3 — período de vida útil -/

/-- Source: DR 25/2009 [corpo] art. 3 n.ºs 2-5 (vigor 2015-04-27). The tax period is "para além do período máximo
de vida útil" once the months elapsed since the art. 1 n.º 2 event reach the maximum life: five years for
development projects (n.º 3), otherwise the life implied by half the straight-line rate `r` (n.º 2 b),
i.e. `months · r ≥ 12 · 200 %`. -/
def beyondMaxLife (r : Rate) (devProject : Bool) (monthsElapsed : Nat) : Bool :=
  if devProject then decide (60 ≤ monthsElapsed)
  else decide (12 * 200000 ≤ (monthsElapsed : Int) * r)

/-- Source: DR 25/2009 [corpo] art. 3 n.º 5 (vigor 2015-04-27). A depreciation is accepted as a tax expense unless
practised beyond the maximum life, save cases "devidamente justificados e aceites" by the AT. -/
def acceptedByLife (r : Rate) (devProject : Bool) (monthsElapsed : Nat) (justifiedAccepted : Bool) : Bool :=
  !beyondMaxLife r devProject monthsElapsed || justifiedAccepted

/-- The development-project exception cuts both ways: with a straight-line rate below 40 % (general maximum
life above five years) it shortens the maximum life; above 40 % it lengthens it. -/
theorem dev_exception_two_sided :
    (beyondMaxLife 25000 true 60 = true ∧ beyondMaxLife 25000 false 60 = false) ∧
    (beyondMaxLife 50000 true 48 = false ∧ beyondMaxLife 50000 false 48 = true) := by
  decide

/-- With a straight-line rate below 20 % (minimum life above five years) a development project reaches its
five-year maximum life before even full straight-line depreciation (5 · r < 100 %) can exhaust its value. -/
theorem dev_max_below_min (r : Rate) (h : r < 20000) :
    beyondMaxLife r true 60 = true ∧ 5 * r < 100000 := by
  simp only [Rate] at *
  exact ⟨by simp [beyondMaxLife], by omega⟩

/-! ## Art. 6 — método das quotas decrescentes -/

/-- Source: DR 25/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Maximum coefficient by useful life (life =
100 % / r): "a) 1,5 … inferior a cinco anos; b) 2 … de cinco ou seis anos; c) 2,5 … superior a seis anos"
(interval reading of b). -/
def coef (r : Rate) : Int :=
  if 5 * r > 100000 then 15 else if 6 * r ≥ 100000 then 20 else 25

/-- The DR coefficient coincides with the CIRC one (`Law.IRC.Regimes.dbCoefI`). -/
theorem coef_eq_circ (r : Rate) : coef r = Law.IRC.Regimes.dbCoefI r := rfl

/-- Source: DR 25/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Declining-balance quota: the undepreciated value
times the straight-line rate times the coefficient (floored to the cent). -/
def dbQuota (undep : Cents) (r : Rate) : Cents := undep * (coef r * r) / 1000000

/-- Source: DR 25/2009 [corpo] art. 6 n.ºs 2-3 (vigor 1900-01-01). If no quota below the straight-line one was
practised in earlier periods (`neverBelowSL`) and the declining quota is below the undepreciated value divided by
the remaining (minimum, n.º 3) life `remYears`, that quotient may be taken instead. -/
def maxDecliningQuota (undep : Cents) (r : Rate) (remYears : Nat) (neverBelowSL : Bool) : Cents :=
  let q := dbQuota undep r
  if neverBelowSL && 0 < remYears && q < undep / (remYears : Int) then undep / (remYears : Int) else q

/-- The n.º 2 switch never lowers the quota, and in the last remaining year it lets the whole undepreciated value
be deducted. -/
theorem switch_props (undep : Cents) (r : Rate) (rem : Nat) (nb : Bool) :
    dbQuota undep r ≤ maxDecliningQuota undep r rem nb ∧
    (nb = true → undep ≤ maxDecliningQuota undep r 1 nb) := by
  unfold maxDecliningQuota
  simp only [Cents] at *
  constructor
  · split
    · rename_i h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
    · omega
  · intro h; subst h
    split
    · rename_i h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
    · rename_i h; simp at h; omega

/-- Without the n.º 2 condition (a quota below straight line was once practised) the switch is lost. -/
theorem switch_needs_condition (undep : Cents) (r : Rate) (rem : Nat) :
    maxDecliningQuota undep r rem false = dbQuota undep r := by
  simp [maxDecliningQuota]

/-! ## Art. 9 — regime intensivo -/

/-- Inputs of art. 9. -/
structure IntensiveCase where
  shifts : Nat
  otherCauseUplift : Option Rate  -- n.º 3: uplift requested for other causes
  authorised : Bool               -- n.º 3: AT authorisation
  requestedInTime : Bool          -- n.º 3: by the end of the first period of application
  building : Bool                 -- n.º 4 a)
  naturallyIntensive : Bool       -- n.º 4 b)
  n4Exception : Bool              -- "em regra"
  declining : Bool
  firstPeriod : Bool
  firstPeriodQuota : Cents

/-- Source: DR 25/2009 [corpo] art. 9 n.ºs 1, 3, 4 (vigor 2015-04-27). Maximum uplift: up to 25 % for two shifts,
50 % for more than two; for other causes, the requested uplift up to the 50 % ceiling if authorised on a timely
request; none for buildings or naturally intensive goods unless the "em regra" exception applies. -/
def upliftCap (c : IntensiveCase) : Rate :=
  if (c.building || c.naturallyIntensive) && !c.n4Exception then 0
  else
    let shiftUp : Rate := if 3 ≤ c.shifts then 50000 else if c.shifts = 2 then 25000 else 0
    let otherUp : Rate := match c.otherCauseUplift with
      | some u => if c.authorised && c.requestedInTime then max 0 (min u 50000) else 0
      | none => 0
    max shiftUp otherUp

/-- Quota `q` increased by `u` milli-percent (floored to the cent). -/
def uplifted (q u : Int) : Int := q * (100000 + u) / 100000

theorem uplifted_bounds (q u : Int) (hq : 0 ≤ q) (h0 : 0 ≤ u) (h5 : u ≤ 50000) :
    q ≤ uplifted q u ∧ uplifted q u ≤ q * 150000 / 100000 := by
  unfold uplifted
  have a1 : q * 100000 ≤ q * (100000 + u) := Int.mul_le_mul_of_nonneg_left (by omega) hq
  have a2 : q * (100000 + u) ≤ q * 150000 := Int.mul_le_mul_of_nonneg_left (by omega) hq
  have b1 : q ≤ q * (100000 + u) / 100000 := by
    have := Int.ediv_le_ediv (by decide : (0:Int) < 100000) a1
    rwa [Int.mul_ediv_cancel _ (by decide)] at this
  exact ⟨b1, Int.ediv_le_ediv (by decide) a2⟩

/-- Source: DR 25/2009 [corpo] art. 9 n.ºs 1-2 (vigor 2015-04-27). Maximum quota under the intensive regime, from
the method's own quota `q`; for declining balance, no uplift in the first period and the uplifted quota may not
exceed the first-period quota. -/
def intensiveQuota (q : Cents) (c : IntensiveCase) : Cents :=
  let up := uplifted q (upliftCap c)
  if c.declining then (if c.firstPeriod then q else max q (min up c.firstPeriodQuota)) else up

theorem upliftCap_bounds (c : IntensiveCase) : 0 ≤ upliftCap c ∧ upliftCap c ≤ 50000 := by
  unfold upliftCap
  simp only [Rate] at *
  repeat' split
  all_goals omega

/-- The regime never reduces the method's quota and never raises it by more than 50 %. -/
theorem intensive_bounds (q : Int) (c : IntensiveCase) (hq : 0 ≤ q) :
    q ≤ intensiveQuota q c ∧ intensiveQuota q c ≤ q * 150000 / 100000 := by
  have ⟨h0, h5⟩ := upliftCap_bounds c
  have ⟨b1, b2⟩ := uplifted_bounds q (upliftCap c) hq h0 h5
  have b3 : q ≤ q * 150000 / 100000 := by omega
  unfold intensiveQuota
  dsimp only
  simp only [Cents] at *
  split
  · split <;> omega
  · omega

/-! ## Art. 10 — imóveis -/

/-- Inputs of art. 10. -/
structure Property where
  global : Cents
  expressedLand : Option Cents  -- n.º 2 a) / n.º 3: land value expressly indicated
  estimate : Option Cents       -- n.º 3: taxpayer's own estimate
  estimateAccepted : Bool       -- n.º 3: "devidamente fundamentados e aceites" by the AT
  cimiLand : Option Cents       -- n.º 4: value determined under the CIMI, if already determined
  matrixValueAtAcq : Cents      -- art. 22 c): valor patrimonial da matriz at acquisition

/-- Source: DR 25/2009 [corpo] art. 22 c) (vigor 1900-01-01). Minimum land value: the CIMI value if determined,
else 25 % of the matrix value at acquisition. -/
def landFloor (p : Property) : Cents :=
  match p.cimiLand with
  | some v => v
  | none => p.matrixValueAtAcq * 25000 / 100000

/-- Source: DR 25/2009 [corpo] art. 10 n.ºs 3-4 (vigor 2015-04-27). Land value: the expressed value; else an
accepted estimate; else 25 % of the global value; never below the CIMI floor. -/
def landValue (p : Property) : Cents :=
  let base := match p.expressedLand with
    | some v => v
    | none => match p.estimate with
      | some e => if p.estimateAccepted then e else p.global * 25000 / 100000
      | none => p.global * 25000 / 100000
  max base (landFloor p)

/-- Source: DR 25/2009 [corpo] art. 10 n.ºs 1, 5 (vigor 2015-04-27). Depreciable value of a building: the
construction value, i.e. global value minus land (clamped at 0). -/
def depreciableBuilding (p : Property) : Cents := max 0 (p.global - landValue p)

/-- Source: DR 25/2009 [corpo] art. 10 n.ºs 1, 5 (vigor 2015-04-27). Exploration land: only the part of its value
subject to deperecimento is depreciable. -/
def depreciableExplorationLand (subjectPart : Cents) : Cents := max 0 subjectPart

/-- Without an expressed value or an accepted estimate, at most 75 % of the global value is depreciable. -/
theorem default_at_most_75 (p : Property) (h1 : p.expressedLand = none)
    (h2 : p.estimateAccepted = false) (hg : 0 ≤ p.global) :
    depreciableBuilding p ≤ p.global - p.global * 25000 / 100000 := by
  unfold depreciableBuilding landValue
  simp only [h1, h2]
  simp only [Cents] at *
  cases p.estimate <;> simp <;> omega

/-- The CIMI floor overrides even an expressly stated contract value (n.º 4 "nunca"). -/
theorem floor_overrides_expressed (p : Property) (v f : Cents) (h1 : p.expressedLand = some v)
    (h2 : p.cimiLand = some f) (h : v < f) : landValue p = f := by
  simp only [landValue, landFloor, h1, h2]
  simp only [Cents] at *
  omega

/-- If the land floor reaches the global value, nothing is depreciable. -/
theorem floor_kills_depreciation (p : Property) (h : p.global ≤ landFloor p) :
    depreciableBuilding p = 0 := by
  unfold depreciableBuilding landValue
  simp only [Cents] at *
  omega

/-! ## Art. 19 — elementos de reduzido valor -/

/-- Source: DR 25/2009 [corpo] art. 19 n.ºs 1-2 (vigor 1900-01-01). Full depreciation in one period when the unit
cost does not exceed 1 000 €, unless the item is part of a set depreciated as a whole, which is always the case when
it cannot be valued and used individually. -/
def smallItemEligible (unitCost : Cents) (partOfSet individuallyUsable : Bool) : Bool :=
  decide (unitCost ≤ 100000) && !(partOfSet || !individuallyUsable)

/-- Source: DR 25/2009 [corpo] art. 19 n.ºs 1, 3 (vigor 1900-01-01). First-period deduction: the whole cost if
eligible (maximum life one year, n.º 3), else the straight-line quota. -/
def smallItemFirstYear (cost r : Int) (partOfSet individuallyUsable : Bool) : Int :=
  if smallItemEligible cost partOfSet individuallyUsable then cost else cost * r / 100000

/-- For a stand-alone, individually usable item the DR rule coincides with CIRC art. 33. -/
theorem small_item_eq_circ33 (cost r : Int) :
    smallItemFirstYear cost r false true = Law.IRC.Regimes.firstYearDeduction cost r := by
  simp [smallItemFirstYear, smallItemEligible, Law.IRC.Regimes.firstYearDeduction]

/-- An item that cannot be used individually never gets the one-period deduction, however cheap. -/
theorem not_individual_never (cost : Cents) (s : Bool) : smallItemEligible cost s false = false := by
  simp [smallItemEligible]

/-! ## Art. 22 — disposição transitória -/

/-- Source: DR 25/2009 [corpo] art. 22 a) (vigor 1900-01-01). The declining-balance method applies only to
elements that entered into use from 1989-01-01. -/
def decliningAllowedByDate (entry : Date) : Bool := decide ((⟨1989, 1, 1⟩ : Date) ≤ entry)

/-- Rate tables. -/
inductive RateTables
  | dr25_2009       -- tables annexed to DR 25/2009
  | portaria737_81  -- Portaria 737/81, amended by Portarias 990/84 and 85/88
  deriving DecidableEq, Repr

/-- Source: DR 25/2009 [corpo] art. 22 e) (vigor 1900-01-01). Tables annexed to this decree for elements entered
into use from 1989-01-01; Portaria 737/81 (as amended) for earlier ones. -/
def rateTables (entry : Date) : RateTables :=
  if (⟨1989, 1, 1⟩ : Date) ≤ entry then .dr25_2009 else .portaria737_81

/-- The a) and e) cut-offs coincide: declining balance is available exactly for elements on the new tables. -/
theorem cutoffs_agree (entry : Date) :
    decliningAllowedByDate entry = true ↔ rateTables entry = .dr25_2009 := by
  unfold decliningAllowedByDate rateTables
  by_cases h : (⟨1989, 1, 1⟩ : Date) ≤ entry <;> simp [h]

end Law.Acts.DR_25_2009.P007
