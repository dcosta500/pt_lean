import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 28/2004 (protecção social na eventualidade doença), batch 007

## Articles formalized
* [corpo] 9, 10: prazo de garantia of six civil months with registered pay (seguidos ou interpolados), the event month
  counted "se necessário" when it has registered pay, and the restart of the count after six consecutive months
  without registration or after exhaustion of the maximum concession period.
* [corpo] 12, 13: índice de profissionalidade (12 days of effective work in the four months before the month preceding
  the start), exemption of independent and maritime workers, and the equivalence records that count (new incapacity
  within 60 days of the previous one, whatever its cause under n.º 2; military/civic service; maternity).
* [corpo] 14: self-declared incapacity by compromisso de honra, at most three consecutive days and twice a year.
* [corpo] 16, 17: daily rates 55/60/70/75 % by duration, tuberculosis 80/100 %, the +5 % majoração of bands a) and b)
  (non-cumulative), and the n.º 2 floor for reference pay above the 500 € threshold.
* [corpo] 18: reference pay R/180 over months M-8..M-3, R/(30 n) under totalisation, holiday/Christmas pay excluded.
* [corpo] 19: floor of 30 % of the sector's daily minimum wage, the n.º 2 substitution, the cap at net reference pay
  (n.º 3-4) and the difference rule for accumulation with work-accident indemnities (n.º 5).
* [corpo] 20: compensatory benefit = 60 % of what the employer does not pay.
* [corpo] 21: waiting periods 3 / 30 / 10 days, the paid-first-day rule, exemptions, the deduction of self-declared days
  and the late-certificate rule.
* [corpo] 23: maximum periods 1095 / 365 days, chaining of incapacities within 60 days, no limit for tuberculosis.
* [corpo] 24: grounds of cessation and the five-working-day justification deadline.
* [corpo] 28, 29: the home-stay duty with the 11-15 h and 18-21 h authorised windows, and the five-working-day deadline
  for reporting the n.º 2 facts.
* [corpo] 33: no application for the sickness subsidy; application within six months for the compensatory benefit,
  counted from 1 January of the following year or from the termination of the contract.
* [corpo] 34: five working days to send the paper certificate while electronic transmission is not in place, and the
  link to art. 21 n.º 5.
* [corpo] 36: mandatory verification shares (50 % in 2006, 75 % in 2007, all from 2008) of incapacities over 30 days,
  and of all independents' incapacities over 20 days.
* [corpo] 37: optional verification of permanent incapacity at 365 days, conditional on the invalidity prazo de
  garantia (a `Bool` input).
* [corpo] 43: five-year prescription from the date the benefit is put to payment with the creditor's knowledge.

## Modelling choices and readings
* Money in cents; amounts after a percentage in units of 10⁻⁵ cent (`Cents × Rate`). The text never says how to round;
  the only divisions (R/180, R/(30 n), the monthly threshold /30) round down and are flagged.
* Months are absolute month numbers (`year*12 + month`); working-day deadlines (arts. 24, 29, 34) take working-day
  ordinals as input, so the calendar of working days is outside the model.
* 16 n.º 2: the percentage is read per day of incapacity, by the rank of the day (day 31 onwards at 60 %, ...), not as one
  rate for a whole period fixed by its total length.
* 16 n.º 3: «até dois ou mais familiares» read as 80 % for up to two dependants and 100 % for more than two.
* 17 n.º 2 floor applies only when the reference pay exceeds the threshold, in bands a) and b), outside tuberculosis.
* 19 n.º 1 "valor diário da retribuição mínima mensal" is a parameter (`minDaily`); 19 n.º 4 rates (contribution and IRS
  withholding) are parameters. 19 n.º 5: the difference is floored at 0 (the text is silent on a negative result).
* 21 n.º 4 (first day not counted if paid) applies only to the n.º 1 waiting period, as the text says, and not when n.º 6
  removes the waiting period. 21 n.º 7 deducts only from the n.º 1 period.
* 21 n.º 5 «sem prejuízo da aplicação dos períodos de espera» has two readings: the waiting period still runs from the
  start of the incapacity (`firstDueLateA`), or it runs from the date the certificate is sent (`firstDueLateB`);
  `art21_late_certificate_readings_differ`.
* 23: art. 23 n.º 1 sets no maximum for the regime de inscrição facultativa (art. 21 n.º 2); `maxPeriod` returns
  `none` for it rather than inventing one. Parental/maternity days suspend the count (n.º 3): only sickness days are
  passed to the counter.
* 28 n.º 1 b): the hour windows are closed intervals of minutes (11:00-15:00, 18:00-21:00).
* 33 n.º 3: "no prazo de seis meses contados a partir de" read as ending on the same day six months later (included,
  day clamped at month end); whether the first day counts under general rules is not decided here.
* 43: the five years end on the corresponding day (`addMonths`; 29 February gives 28 February),
  passed from a Sunday or holiday (Código Civil arts. 279 e) and 296, `passaFim`), because the
  right is claimed by an act. The other reading: a prescription is a duration, and its end does
  not pass.

## Findings
* `art17_literal_reading_wider`, `art17_threshold_readings_differ`: depends on the reading. Art. 17
  n.º 1 a) gives the majoração when «A remuneração de referência seja igual ou inferior a (euro)
  500», and n.º 2 uses the same amount; art. 18 n.º 1 says that the remuneração de referência «é
  definida por R/180», a daily value. Both are in the wording of DL 133/2012, in force since
  2012-07-01.
  - the 500 € are compared with the daily value: the majoração reaches monthly earnings up to
    15 000 €, and the floor of n.º 2 becomes 60-65 % of 500 € a day;
  - the 500 € are a monthly amount (30 × R/180 ≤ 500 €): the majoração reaches only low earners. No
    defect.

## Notes (not findings)
* 19 n.º 2 (subsidy equal to the reference pay) is always cut back by n.º 3 when the deductions of n.º 4 are positive,
  as its «sem prejuízo do disposto no número seguinte» provides: `art19_n2_capped_by_net`.
* 34 n.º 2 speaks of the certificate not being *received* in the deadline, while n.º 1 and art. 21 n.º 5 speak of it
  being *sent*; and art. 14 n.º 3 (vigor 2024-03-01) makes electronic transmission the rule, so 34 n.º 1, which applies
  only «enquanto não for concretizada a transmissão electrónica», is largely spent.
* 14 n.º 4: whether "duas vezes por ano" means the calendar year or a rolling year is not said; `priorThisYear` is an
  input. A three-day self-declaration fully absorbs the three-day waiting period of 21 n.º 1 through 21 n.º 7:
  `art21_selfdecl_absorbs_wait` (21 n.º 7 refers to art. 254 n.º 5 CT, not read here).
* 36 n.º 3 a)-b) are spent year-specific quotas (2006, 2007); 36 n.º 3 c) and n.º 4 still bind.
* 33 n.º 3: the termination start replaces the 1 January start even when it ends the window earlier:
  `art33_termination_can_shorten`.

## Left out
* Art. 14 n.º 1-3 (who certifies and how), art. 28 n.º 1 a) and n.º 2 (content of the duties, as `Bool` facts),
  art. 33 n.º 4-5 (contents of the application; heirs' deadline is that of another benefit, a parameter), art. 36 n.º 1-2
  (remissions to the verification system). Art. 47 is triaged.
-/

namespace Law.Acts.DL_28_2004.P007

open Law
open Law.Prazos (addMonths passaFim)

/-- Protection regime of the beneficiary. `voluntary` = regime de inscrição facultativa (seguro social voluntário). -/
inductive Regime | employee | independent | voluntary
  deriving DecidableEq, Repr

/-! ## Arts. 9-10: prazo de garantia -/

/-- One civil month of the contributory record. `exhaustion`: the maximum concession period of the subsidy was
exhausted in this month. -/
structure MonthRec where
  registered : Bool
  exhaustion : Bool := false
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 10 (vigor 1900-01-01). One month of the count: six consecutive months without
registration, or exhaustion of the maximum period, restart the count from the next registration. State = (counted
months, current run of months without registration). -/
def garantiaStep (st : Nat × Nat) (r : MonthRec) : Nat × Nat :=
  let st' :=
    if r.registered then (st.1 + 1, 0)
    else
      let g := st.2 + 1
      (if g ≥ 6 then 0 else st.1, g)
  if r.exhaustion then (0, 0) else st'

/-- Source: DL 28/2004 [corpo] art. 10 (vigor 1900-01-01). Months counted towards the prazo de garantia, oldest first. -/
def countedMonths (hist : List MonthRec) : Nat := (hist.foldl garantiaStep (0, 0)).1

/-- Source: DL 28/2004 [corpo] art. 9 n.º 1-2 (vigor 2012-07-01). Six civil months with registered pay, seguidos ou
interpolados, before the start of the incapacity; the event month counts "se necessário" if it has registered pay.
`hist` = months before the event month, oldest first. -/
def garantiaMet (hist : List MonthRec) (eventMonthRegistered : Bool) : Bool :=
  decide (countedMonths hist ≥ 6) ||
    (eventMonthRegistered && decide (countedMonths (hist ++ [⟨true, false⟩]) ≥ 6))

/-- Six consecutive months without registration wipe out any earlier count (art. 10). -/
theorem art10_six_gaps_reset (hist : List MonthRec) :
    countedMonths (hist ++ List.replicate 6 ⟨false, false⟩) = 0 := by
  unfold countedMonths
  rw [List.foldl_append]
  generalize hist.foldl garantiaStep (0, 0) = st
  obtain ⟨c, g⟩ := st
  simp only [List.replicate, List.foldl, garantiaStep]
  simp

/-- Five months without registration do not: six registered months followed by five gaps still meet the
prazo de garantia. -/
theorem art10_five_gaps_keep :
    garantiaMet (List.replicate 6 ⟨true, false⟩ ++ List.replicate 5 ⟨false, false⟩) false = true := by
  decide

/-- Exhaustion of the maximum period restarts the count (art. 10), whatever was counted before. -/
theorem art10_exhaustion_resets (hist : List MonthRec) (r : Bool) :
    countedMonths (hist ++ [⟨r, true⟩]) = 0 := by
  unfold countedMonths
  rw [List.foldl_append]
  simp [garantiaStep]

/-! ## Arts. 12-13: índice de profissionalidade -/

/-- Source: DL 28/2004 [corpo] art. 12 n.º 1 (vigor 2005-09-01). The four months immediately before the month preceding
the start month `M` (absolute month numbers): M-5, M-4, M-3, M-2. -/
def indexWindow (M : Nat) : List Nat := [M - 5, M - 4, M - 3, M - 2]

/-- Cause of an equivalence record in the index window. -/
inductive EquivCause
  | sickness | thirdParty | workAccident | occupationalDisease  -- incapacities (art. 13 n.º 1 a), n.º 2)
  | military | civicService | maternity                         -- art. 13 n.º 1 b), c)
  | other
  deriving DecidableEq, Repr

structure EquivRec where
  cause : EquivCause
  days : Nat
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 13 n.º 1-2 (vigor 1900-01-01). Whether an equivalence record counts as effective
work: incapacity records (sickness, act of a third party, work accident, occupational disease) only when the new
incapacity starts within the 60 days following the cessation of the previous one (`gapSincePrev`, in days; `none` if
there was no previous incapacity); military or civic service and maternity always. -/
def equivCounts (gapSincePrev : Option Nat) (e : EquivRec) : Bool :=
  match e.cause with
  | .military | .civicService | .maternity => true
  | .sickness | .thirdParty | .workAccident | .occupationalDisease =>
      match gapSincePrev with
      | some g => decide (g ≤ 60)
      | none => false
  | .other => false

/-- Source: DL 28/2004 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Days that count towards the index. -/
def indexDays (effectiveDays : Nat) (gapSincePrev : Option Nat) (eqs : List EquivRec) : Nat :=
  effectiveDays + ((eqs.filter (equivCounts gapSincePrev)).map (·.days)).sum

/-- Source: DL 28/2004 [corpo] art. 12 n.º 1-2 (vigor 2005-09-01). Twelve days in the window; independent and maritime
workers are exempt. -/
def indexMet (regime : Regime) (maritime : Bool) (effectiveDays : Nat) (gapSincePrev : Option Nat)
    (eqs : List EquivRec) : Bool :=
  regime == .independent || maritime || decide (indexDays effectiveDays gapSincePrev eqs ≥ 12)

/-- The 60-day window of art. 13 a) has a cliff: the same previous-sickness record counts with a 60-day gap and not
with a 61-day gap. -/
theorem art13_sixty_day_cliff :
    indexMet .employee false 0 (some 60) [⟨.sickness, 12⟩] = true ∧
    indexMet .employee false 0 (some 61) [⟨.sickness, 12⟩] = false := by decide

/-! ## Art. 14 n.º 4: self-declared incapacity -/

/-- Source: DL 28/2004 [corpo] art. 14 n.º 4 (vigor 2024-03-01). Self-declaration by compromisso de honra: at most three
consecutive days, at most twice a year (`priorThisYear` = self-declarations already used in the year). -/
def selfDeclValid (days priorThisYear : Nat) : Bool :=
  decide (1 ≤ days ∧ days ≤ 3 ∧ priorThisYear < 2)

/-! ## Arts. 16-17: daily rate and majoração -/

/-- Source: DL 28/2004 [corpo] art. 16 n.º 2 (vigor 2012-07-01). Percentage for the `day`-th day of incapacity
(milli-percent): 55 % up to 30, 60 % up to 90, 70 % up to 365, 75 % beyond. -/
def baseRate (day : Nat) : Int :=
  if day ≤ 30 then 55000 else if day ≤ 90 then 60000 else if day ≤ 365 then 70000 else 75000

/-- Source: DL 28/2004 [corpo] art. 16 n.º 3 (vigor 2012-07-01). Tuberculosis: 80 % with up to two dependants, 100 %
with more. -/
def tbRate (dependants : Nat) : Int := if dependants ≤ 2 then 80000 else 100000

/-- Household facts of art. 17 n.º 1 b)-c). -/
structure Household where
  /-- descendants up to 16, or up to 24 receiving abono de família -/
  eligibleDescendants : Nat
  /-- some descendant receives the disability bonus of the abono de família -/
  disabilityBonus : Bool
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 17 n.º 1 b)-c) (vigor 2012-07-01). Household grounds for the majoração. -/
def householdQualifies (h : Household) : Bool := decide (h.eligibleDescendants ≥ 3) || h.disabilityBonus

/-- How the 500 € of art. 17 is compared with the reference pay of art. 18 (a daily R/180). -/
inductive Reading | literalDaily | monthly
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 17 n.º 1 a), n.º 4 (vigor 2012-07-01). The threshold (500 €, updated with the IAS:
`thr`) expressed as a daily reference pay: literally as is, or as a monthly amount divided by 30 (rounded down). -/
def thrDaily : Reading → Cents → Cents
  | .literalDaily, t => t
  | .monthly, t => t / 30

/-- Source: DL 28/2004 [corpo] art. 17 n.º 1 a) (vigor 2012-07-01). Pay ground for the majoração. -/
def payQualifies (rd : Reading) (thr rr : Cents) : Bool := decide (rr ≤ thrDaily rd thr)

/-- Source: DL 28/2004 [corpo] art. 17 n.º 1-3 (vigor 2012-07-01). Daily subsidy from arts. 16-17 before the limits of
art. 19, in 10⁻⁵ cent: tuberculosis rate; otherwise the day's rate, +5 % (once) in bands a)-b) when a ground applies, and
for reference pay above the threshold in those bands at least the majorated subsidy on a reference pay equal to the
threshold (n.º 2). `T` = threshold as daily pay (`thrDaily`). -/
def amount1617 (T rr : Cents) (h : Household) (tb : Bool) (dependants day : Nat) : Int :=
  if tb then rr * tbRate dependants
  else if day ≤ 90 then
    if rr ≤ T ∨ householdQualifies h = true then rr * (baseRate day + 5000)
    else max (rr * baseRate day) (T * (baseRate day + 5000))
  else rr * baseRate day

theorem baseRate_nonneg (day : Nat) : 0 ≤ baseRate day := by
  unfold baseRate; repeat' split
  all_goals omega

/-- The n.º 2 floor removes the cliff at the threshold: in bands a)-b) the subsidy never decreases when the reference
pay increases. -/
theorem art17_monotone_in_pay (T rr1 rr2 : Cents) (h : Household) (deps day : Nat)
    (h12 : rr1 ≤ rr2) :
    amount1617 T rr1 h false deps day ≤ amount1617 T rr2 h false deps day := by
  unfold Cents at *
  have hb := baseRate_nonneg day
  have hc : 0 ≤ baseRate day + 5000 := by omega
  unfold amount1617
  simp only [Bool.false_eq_true, if_false]
  by_cases hd : day ≤ 90
  · simp only [hd, if_true]
    have m1 : rr1 * (baseRate day + 5000) ≤ rr2 * (baseRate day + 5000) :=
      Int.mul_le_mul_of_nonneg_right h12 hc
    have m2 : rr1 * baseRate day ≤ rr2 * baseRate day := Int.mul_le_mul_of_nonneg_right h12 hb
    by_cases hq : householdQualifies h = true
    · simp [hq, m1]
    · by_cases h2 : rr2 ≤ T
      · have h1 : rr1 ≤ T := by omega
        simp [hq, h1, h2, m1]
      · by_cases h1 : rr1 ≤ T
        · have m3 : rr1 * (baseRate day + 5000) ≤ T * (baseRate day + 5000) :=
            Int.mul_le_mul_of_nonneg_right h1 hc
          simp only [h1, h2, hq, true_or, if_true]
          omega
        · simp [h1, h2, hq]
          omega
  · simp only [hd, if_false]
    exact Int.mul_le_mul_of_nonneg_right h12 hb

/-- With the majoração fixed, the rate never decreases with the duration (60/65/70/75 % or 55/60/70/75 %). -/
theorem art16_rate_monotone_in_day (d1 d2 : Nat) (maj : Bool) (h : d1 ≤ d2) :
    baseRate d1 + (if d1 ≤ 90 ∧ maj = true then 5000 else 0) ≤
      baseRate d2 + (if d2 ≤ 90 ∧ maj = true then 5000 else 0) := by
  cases maj <;> simp only [Bool.false_eq_true, and_false, and_true, if_false] <;>
    unfold baseRate <;> repeat' split
  all_goals omega

/-- The reading of the 500 € threshold as a daily value is never narrower than the monthly one. -/
theorem art17_literal_reading_wider (thr rr : Cents) (h : 0 ≤ thr) :
    payQualifies .monthly thr rr = true → payQualifies .literalDaily thr rr = true := by
  unfold Cents at *
  intro hm
  simp only [payQualifies, thrDaily, decide_eq_true_eq] at hm ⊢
  exact Int.le_trans hm (Int.ediv_le_self _ h)

/-- Finding that depends on the reading: if the 500 € of art. 17 n.º 1 a) (50 000 cents) are
compared with the daily value of art. 18 n.º 1, a daily reference pay of 500 € (15 000 € a month)
gets the majoração. No defect if they are a monthly amount: it does not get it. -/
theorem art17_threshold_readings_differ :
    payQualifies .literalDaily 50000 50000 = true ∧ payQualifies .monthly 50000 50000 = false := by decide

/-! ## Art. 18: reference pay -/

/-- A registered pay item. `bonus`: subsídio de férias, de Natal or analogous. -/
structure Pay where
  month : Nat
  amount : Cents
  bonus : Bool
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 18 n.º 1 (vigor 2012-07-01). The first six civil months preceding the 2nd month
before the start month `M`: M-8 .. M-3. -/
def rrWindow (M : Nat) : List Nat := [M - 8, M - 7, M - 6, M - 5, M - 4, M - 3]

/-- Source: DL 28/2004 [corpo] art. 18 n.º 5 (vigor 2012-07-01). Total registered pay in the given months, excluding
holiday, Christmas and analogous subsidies. -/
def regTotal (ps : List Pay) (months : List Nat) : Cents :=
  ((ps.filter (fun p => !p.bonus && months.contains p.month)).map (·.amount)).sum

/-- Source: DL 28/2004 [corpo] art. 18 n.º 1-2 (vigor 2012-07-01). Daily reference pay: R/180 over `rrWindow`; under
totalisation of contributory periods, when the window does not have six months with registration, R/(30 n) with `Rtot`
the pay registered from the start of the window to the day before the incapacity and `n` the months it relates to
(rounded down; the text does not say). -/
def refPay (ps : List Pay) (M : Nat) (totalisation : Bool) (monthsRegistered : Nat) (Rtot : Cents) (n : Nat) : Cents :=
  if totalisation ∧ monthsRegistered < 6 then Rtot / (30 * (n : Int))
  else regTotal ps (rrWindow M) / 180

/-- Bonus pay never changes the total of art. 18 (n.º 5). -/
theorem art18_bonus_ignored (p : Pay) (ps : List Pay) (ms : List Nat) (hb : p.bonus = true) :
    regTotal (p :: ps) ms = regTotal ps ms := by
  simp [regTotal, hb]

/-- The totalisation formula with six months coincides with the ordinary one (no jump between n.º 1 and n.º 2). -/
theorem art18_formulas_agree_at_six (R : Cents) : R / (30 * ((6 : Nat) : Int)) = R / 180 := by
  have h : (30 * ((6 : Nat) : Int)) = 180 := by decide
  rw [h]

/-! ## Art. 19: limits -/

/-- Source: DL 28/2004 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Net reference pay, in 10⁻⁵ cent: gross minus the
beneficiary's contribution rate and the IRS withholding rate (both parameters, milli-percent). -/
def netRef (rr : Cents) (contrib irs : Rate) : Int := rr * (100000 - contrib - irs)

/-- Source: DL 28/2004 [corpo] art. 19 n.º 1-3 (vigor 1900-01-01). Applies the floor of 30 % of the daily minimum
wage of the sector (`minDaily`), the substitution by the reference pay itself when that pay is below the floor (n.º 2),
and the cap at the net reference pay (n.º 3). Amounts in 10⁻⁵ cent. -/
def amount19 (computed : Int) (rr minDaily : Cents) (contrib irs : Rate) : Int :=
  let floor := minDaily * 30000
  let s := if rr * 100000 < floor then rr * 100000 else max computed floor
  min s (netRef rr contrib irs)

/-- Source: DL 28/2004 [corpo] art. 19 n.º 5 (vigor 1900-01-01). On accumulation with work-accident or
occupational-disease indemnities (art. 27 n.º 1): the difference, floored at 0. -/
def accumulationAmount (subsidy indemnity : Int) : Int := max (subsidy - indemnity) 0

/-- The cap of n.º 3 always binds. -/
theorem art19_capped (c : Int) (rr m : Cents) (k i : Rate) : amount19 c rr m k i ≤ netRef rr k i := by
  unfold amount19
  exact Int.min_le_right _ _

/-- Note: the n.º 2 substitution (subsidy = reference pay) is always cut back by n.º 3 when there are deductions. -/
theorem art19_n2_capped_by_net (c : Int) (rr m : Cents) (k i : Rate) (hrr : 0 < rr) (hd : 0 < k + i)
    (hlow : rr * 100000 < m * 30000) :
    amount19 c rr m k i < rr * 100000 := by
  unfold Cents Rate at *
  unfold amount19 netRef
  simp only [hlow, if_true]
  have : rr * (100000 - k - i) < rr * 100000 := by
    have : rr * (100000 - k - i) = rr * 100000 - rr * (k + i) := by
      rw [Int.mul_sub, Int.mul_sub, Int.mul_add]; omega
    rw [this]
    have : 0 < rr * (k + i) := Int.mul_pos hrr hd
    omega
  omega

/-! ## Art. 20: compensatory benefit -/

/-- Source: DL 28/2004 [corpo] art. 20 (vigor 1900-01-01). 60 % of what the beneficiary does not receive from the
employer, in 10⁻⁵ cent. -/
def compensatory (unpaid : Cents) : Int := unpaid * 60000

/-! ## Art. 21: waiting periods -/

/-- Source: DL 28/2004 [corpo] art. 21 n.º 1-3 (vigor 2023-07-06). Waiting period by regime. -/
def waitingDays : Regime → Nat
  | .employee => 3
  | .voluntary => 30
  | .independent => 10

/-- Facts of one incapacity for art. 21. Days are numbered from 1 = first day of incapacity. -/
structure WaitCase where
  regime : Regime
  /-- the first day of incapacity was paid by the employer (n.º 4) -/
  firstDayPaid : Bool
  /-- hospitalisation / ambulatory surgery, tuberculosis, or sickness overrunning the parental subsidy (n.º 6) -/
  exempt : Bool
  /-- days of the immediately preceding self-declared sickness (n.º 7) -/
  selfDeclDays : Nat
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 21 n.º 1-4, 6-7 (vigor 2023-07-06). Effective waiting period. -/
def effectiveWait (c : WaitCase) : Nat :=
  if c.exempt then 0
  else match c.regime with
    | .employee => waitingDays .employee - c.selfDeclDays
    | r => waitingDays r

/-- Source: DL 28/2004 [corpo] art. 21 n.º 1-4, 6-7 (vigor 2023-07-06). First day for which the subsidy is due, when
the certificate is sent in time; n.º 4 shifts the n.º 1 period by the paid first day. -/
def firstDue (c : WaitCase) : Nat :=
  let shift := if c.regime = .employee ∧ c.exempt = false ∧ c.firstDayPaid = true then 1 else 0
  shift + effectiveWait c + 1

/-- Source: DL 28/2004 [corpo] art. 21 n.º 5 (vigor 2023-07-06), reading A: due from the day the late certificate is
sent, the waiting period still counted from the start. -/
def firstDueLateA (c : WaitCase) (sentDay : Nat) : Nat := max (firstDue c) sentDay

/-- Source: DL 28/2004 [corpo] art. 21 n.º 5 (vigor 2023-07-06), reading B: the waiting period runs from the day the
late certificate is sent. -/
def firstDueLateB (c : WaitCase) (sentDay : Nat) : Nat := max (firstDue c) (sentDay + effectiveWait c)

theorem art21_late_certificate_readings_differ :
    firstDueLateA ⟨.employee, false, false, 0⟩ 10 = 10 ∧
    firstDueLateB ⟨.employee, false, false, 0⟩ 10 = 13 := by decide

/-- A three-day self-declaration (the maximum of art. 14 n.º 4) absorbs the whole n.º 1 waiting period. -/
theorem art21_selfdecl_absorbs_wait (paid : Bool) (k : Nat) (hk : 3 ≤ k) :
    effectiveWait ⟨.employee, paid, false, k⟩ = 0 := by
  simp [effectiveWait, waitingDays]; omega

/-- The n.º 7 deduction never shortens the independents' or the voluntary regime's waiting period. -/
theorem art21_deduction_only_employees (paid : Bool) (k : Nat) :
    effectiveWait ⟨.independent, paid, false, k⟩ = 10 ∧ effectiveWait ⟨.voluntary, paid, false, k⟩ = 30 := by
  simp [effectiveWait, waitingDays]

/-! ## Art. 23: concession period -/

/-- Source: DL 28/2004 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Maximum period: 1095 days for employees, 365 for
independents; none is stated for the regime de inscrição facultativa. -/
def maxPeriod : Regime → Option Nat
  | .employee => some 1095
  | .independent => some 365
  | .voluntary => none

/-- Source: DL 28/2004 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Days already counted when a new incapacity starts
`gapSincePrev` days after the cessation of the previous one: incapacities within 60 days are chained. -/
def carriedDays (prevCount : Nat) (gapSincePrev : Option Nat) : Nat :=
  match gapSincePrev with
  | some g => if g ≤ 60 then prevCount else 0
  | none => 0

/-- Source: DL 28/2004 [corpo] art. 23 n.º 1, 3-4 (vigor 1900-01-01). Whether a further day is subsidised, given the
sickness days already counted (parental days suspend the count and are not included); no limit for tuberculosis. -/
def withinPeriod (regime : Regime) (tb : Bool) (counted : Nat) : Bool :=
  tb || match maxPeriod regime with
    | some m => decide (counted < m)
    | none => true

/-! ## Art. 24: cessation -/

/-- Facts relevant to art. 24. -/
structure CessationFacts where
  certTermReached : Bool
  declaredNotSubsisting : Bool
  resumedWorkFit : Bool
  exercisedActivity : Bool
  absentWithoutAuth : Bool
  absenceJustAcceptable : Bool
  missedExam : Bool
  examJustAcceptable : Bool
  reassessmentNotSubsisting : Bool
  reassessmentNotRequestedOrNotAdmitted : Bool
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 24 n.º 3 (vigor 2004-04-01). Justification within five working days of receipt
of the suspension notice (absence) or of the exam date (missed exam); working-day ordinals. -/
def justTimely (refWd justWd : Nat) : Bool := decide (justWd ≤ refWd + 5)

/-- Source: DL 28/2004 [corpo] art. 24 n.º 1-3 (vigor 2004-04-01). Whether the right to the subsidy ceases. The
acceptability of a justification is a judgment input; its timeliness is decided by `justTimely`. -/
def ceases (f : CessationFacts) (absRefWd absJustWd examRefWd examJustWd : Nat) : Bool :=
  f.certTermReached || f.declaredNotSubsisting || f.resumedWorkFit || f.exercisedActivity ||
  (f.absentWithoutAuth && !(f.absenceJustAcceptable && justTimely absRefWd absJustWd)) ||
  (f.missedExam && !(f.examJustAcceptable && justTimely examRefWd examJustWd)) ||
  f.reassessmentNotSubsisting || f.reassessmentNotRequestedOrNotAdmitted

/-! ## Arts. 28-29: duties -/

/-- Source: DL 28/2004 [corpo] art. 28 n.º 1 b) (vigor 1900-01-01). Absence from home during the certified period is
allowed for treatment, or with express medical authorisation in the certificate between 11 and 15 h and between 18
and 21 h (`minute` of the day, closed intervals). -/
def absenceAllowed (treatment authorised : Bool) (minute : Nat) : Bool :=
  treatment || (authorised && (decide (660 ≤ minute ∧ minute ≤ 900) || decide (1080 ≤ minute ∧ minute ≤ 1260)))

/-- Medical authorisation never covers the afternoon gap (15:01-17:59) or the night. -/
theorem art28_authorisation_windows (m : Nat) (h : (900 < m ∧ m < 1080) ∨ m < 660 ∨ 1260 < m) :
    absenceAllowed false true m = false := by
  simp [absenceAllowed]; omega

/-- Source: DL 28/2004 [corpo] art. 29 (vigor 1900-01-01). The art. 28 facts must be reported within five working days
of the start of the incapacity, or of the fact if it occurs later (working-day ordinals). -/
def reportOnTime (startWd factWd reportWd : Nat) : Bool := decide (reportWd ≤ max startWd factWd + 5)

/-! ## Art. 33: application -/

inductive Benefit | sicknessSubsidy | compensatory
  deriving DecidableEq, Repr

/-- Source: DL 28/2004 [corpo] art. 33 n.º 1-2 (vigor 2005-09-01). Only the compensatory benefit needs an application. -/
def needsApplication : Benefit → Bool
  | .sicknessSubsidy => false
  | .compensatory => true

/-- Adds `k` months to a date, clamping the day at the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 28/2004 [corpo] art. 33 n.º 3 (vigor 2005-09-01). Start of the six-month window: 1 January of the year
after the subsidies were due, or the termination of the employment contract. -/
def applicationStart (yearDue : Nat) (termination : Option Date) : Date :=
  match termination with
  | some c => c
  | none => ⟨yearDue + 1, 1, 1⟩

/-- Source: DL 28/2004 [corpo] art. 33 n.º 3 (vigor 2005-09-01). Application in time (end day included). -/
def applicationOnTime (yearDue : Nat) (termination : Option Date) (filed : Date) : Bool :=
  let s := applicationStart yearDue termination
  decide (s ≤ filed) && decide (filed ≤ addMonths s 6)

/-- A termination early in the year closes the window long before the ordinary one would (note, not a finding). -/
theorem art33_termination_can_shorten :
    applicationOnTime 2024 none ⟨2025, 3, 1⟩ = true ∧
    applicationOnTime 2024 (some ⟨2024, 3, 10⟩) ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 34: paper certificates -/

/-- Source: DL 28/2004 [corpo] art. 34 n.º 1-2 (vigor 2018-07-01). The art. 21 n.º 5 late rule applies when, without
electronic transmission, the certificate is not received within five working days of its issue and no acceptable,
reasoned justification exists. -/
def lateRuleApplies (electronic : Bool) (issueWd receivedWd : Nat) (justified : Bool) : Bool :=
  !electronic && decide (receivedWd > issueWd + 5) && !justified

/-! ## Art. 36: verification -/

/-- Source: DL 28/2004 [corpo] art. 36 n.º 3 (vigor 2018-07-01). Minimum share (milli-percent) of incapacities over 30
days that must be verified in `year`. -/
def minVerifiedShare (year : Nat) : Rate :=
  if year ≥ 2008 then 100000 else if year = 2007 then 75000 else if year = 2006 then 50000 else 0

/-- Source: DL 28/2004 [corpo] art. 36 n.º 3 c), n.º 4 (vigor 2018-07-01). Whether a given incapacity must be verified:
every independent's over 20 days; every one over 30 days from 2008. -/
def mustVerify (regime : Regime) (duration year : Nat) : Bool :=
  (regime == .independent && decide (duration > 20)) || decide (duration > 30 ∧ year ≥ 2008)

/-- Incapacities of 21-30 days are mandatorily verified only for independents. -/
theorem art36_independents_lower_threshold (d y : Nat) (h : 20 < d ∧ d ≤ 30) :
    mustVerify .independent d y = true ∧ mustVerify .employee d y = false := by
  simp [mustVerify]; omega

/-! ## Art. 37: permanent incapacity -/

/-- Source: DL 28/2004 [corpo] art. 37 (vigor 1900-01-01). The institutions may promote verification of permanent
incapacity once the temporary incapacity reaches 365 days, if the invalidity prazo de garantia (another regime, an
input) is met. -/
def mayVerifyPermanent (duration : Nat) (invalidityGarantia : Bool) : Bool :=
  decide (duration ≥ 365) && invalidityGarantia

/-! ## Art. 43: prescription -/

/-- Source: DL 28/2004 [corpo] art. 43 (vigor 1900-01-01). The right prescribes five years after the benefit is put to
payment with the creditor's knowledge; without that knowledge the period does not start.

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). The period lasts
until 24:00 of the corresponding day, passed from a Sunday or holiday. -/
def prescribed (putToPayment : Date) (creditorKnew : Bool) (today : Date) : Bool :=
  creditorKnew && decide (passaFim (addMonths putToPayment 60) < today)

/-- Put to payment on 10 March 2020: the last day is 10 March 2025. On 9 March 2020, the five
years end on a Sunday and the last day is also Monday, 10 March 2025. -/
example :
    prescribed ⟨2020, 3, 10⟩ true ⟨2025, 3, 10⟩ = false ∧
    prescribed ⟨2020, 3, 10⟩ true ⟨2025, 3, 11⟩ = true ∧
    prescribed ⟨2020, 3, 9⟩ true ⟨2025, 3, 10⟩ = false ∧
    prescribed ⟨2020, 3, 9⟩ true ⟨2025, 3, 11⟩ = true := by
  decide +kernel

end Law.Acts.DL_28_2004.P007
