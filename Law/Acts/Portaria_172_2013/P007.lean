import Law.Common

/-!
# Portaria 172/2013: availability verification of power plants and storage systems (arts. 4, 5, 7, 8, 10, 12-A, 13, 14)

## Articles formalized
* 4 (informação a prestar): 10-day form deadline from the later of entry into force / subjection, DGEG request for
  missing elements (5 days, suspending the 30-day appraisal), 15 days for SEN requests, and the n.º 5 delay
  penalty of 0,004 per day on the Cdf or on the monthly coefficients.
* 5 (ensaios): power-instruction caps (net power; thermal a)-plants 0,95 Oct-Mar / 0,85 Apr-Sep), storage consumption
  request (not for thermal storage), annual coverage (>= 30 %), number of tests per year (3, up to 6 after a failed
  test; 6 for storage), 1-hour notice, maximum durations (2 h hydro, 6 h thermal, 1 h storage) counted from the moment
  the instructed power must be reached.
* 7 (incumprimento, secção I): 5 MW tolerance, GI = (1 - Pverif/Pinstr) x 0,1, repeat after a start failure
  (24 h + 24 h, costs on the holder), second start failure GI = max(h x 0,5/8760; 0,1), grid-risk/force majeure -> null.
* 8 (potência média disponível): hourly available power from the declarations, scheduled maintenance = unavailable,
  CCGT without valid gas supply and gas-grid contracts = 0, cap at net installed power, mean over the hours of the two
  previous calendar years; n.º 3 (plants without licence) delegates to Portaria 251/2012 and is a flag.
* 10 (incumprimento, secção II): revision of hourly availability over the 15 days before the test (or since the last
  test), `min(prev, max(tested, running max delivered))`; repeat right for conditioned units or units idle >= 1 month,
  the failed test then null; grid-risk/force majeure -> null.
* 12-A (storage): 5 % tolerance, cumulative penalties 40 %, 60 %, 50 % of the annual remuneration for the 1st, 2nd and
  3rd failure in a calendar year; grid-risk/force majeure exclusion.
* 13 and 14: monthly communication of results, 10-day reply; prior hearing with a 10-day written reply.

## Modelling choices and readings
* Power in kW (`Nat`), 5 MW = 5000 kW. Coefficients and GI in millionths (0,1 = 100000; 0,004 = 4000).
  Divisions floor; the statute states no rounding.
* Day counts are abstract day indices: the act does not say whether the 5/10/15/30-day periods are working or
  calendar days. Hours/minutes likewise.
* "não conseguir atingir um valor ... dentro do intervalo definido pela potência indicada ... com uma tolerância"
  (7 n.º 1, 10 n.º 1, 12-A n.º 1): read as failing to reach `instr - tolerance` (lower-only, the default), or as
  leaving the band `instr ± tolerance` (symmetric). Under the symmetric reading an overshoot gives a negative GI in the
  7 n.º 1 formula (`symmetric_overshoot_negative_gi`), which supports the lower-only reading.
* 7 n.º 2-4: whether a requested repeat replaces the failed first test is not said (art. 10 n.º 3 says so for
  secção II, art. 7 does not). `art7Total` carries a flag; if the first test still counts, requesting a repeat can never
  lower the total GI (`repeat_never_helps_if_first_counts`); "sem prejuízo do disposto nos números 2 e 3" in n.º 1
  supports the replacing reading.
* 7 n.º 4 says "nos termos do número anterior" for the repetition regulated in n.º 2, and 5 n.º 3 says "potência
  ativa líquida constante do despacho" while 4 n.º 3 has the despacho fix the "potência instalada líquida": drafting
  slips with no effect, read as n.º 2 and as the net installed power.
* 10 n.º 1 b) ii): the delivered hourly average applies from the hour it is reached until a higher one is reached,
  i.e. a running maximum over the window.
* 12-A: the penalties sum to 150 % of the annual remuneration after three failures
  (`storage_three_failures_exceed_remuneration`); art. 5 n.º 7 allows up to 6 storage tests a year, but 12-A n.º 1
  prices only the first three failures (`storage_fourth_failure_unpriced`); n.º 3 keeps contractual penalties, so this
  is noted, not a finding.

## Findings
* `cmec_plant_literal_penalty_zero`, `cmec_plant_literal_hearing_not_required`,
  `reserve_plant_literal_target_monthly_coefficients`: art. 4 n.º 5 and art. 14 refer to the CMEC
  plants as those of «alínea b) do n.º 2 do artigo 2.º», but in the current art. 2 n.º 2 (vigor
  2020-06-26) alínea b) is the reserve-security auction (Portaria 41/2017) and the CMEC plants are
  in alínea c). Only the reference is wrong: both articles name the «coeficientes de disponibilidade
  mensais», which art. 14 ties to DL 240/2004, the act of the CMEC, so the penalty and the hearing
  are those of the CMEC plants and not of the reserve-auction ones. The theorems show what the
  letter alone would give. Portaria 158/2020, which gave art. 2 its current wording, is not in the
  DB.

## Left out
Art. 5 n.º 2, 4, 6 (what the instructions must take into account; avoiding simultaneous tests in a balancing area) are
judgment and are `Bool` inputs only where they gate a rule; the art. 9 combination formula ("ver documento original");
the Portaria 251/2012 methodology referred to in 8 n.º 3.
-/

namespace Law.Acts.Portaria_172_2013.P007

/-! ## Scope categories (art. 2) -/

/-- Source: Portaria 172/2013 [decreto] art. 2 n.º 2 (vigor 2020-06-26). Categories of art. 2 n.º 1-2: a) eligibility
request under Portaria 251/2012, b) reserve-security auction (Portaria 41/2017), c) CMEC (DL 240/2004), storage. -/
inductive Category
  | aGuarantee
  | bReserveAuction
  | cCmec
  | storage
  deriving DecidableEq, Repr

/-! ## Article 4 -/

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Form due 10 days after the later of entry into
force of the portaria and the plant's subjection to it. -/
def formDue (entryIntoForce subjection : Nat) : Nat := max entryIntoForce subjection + 10

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Missing/complementary elements requested by
DGEG are due 5 days after the request. -/
def dgegElementsDue (requestDay : Nat) : Nat := requestDay + 5

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 2 e n.º 3 (vigor 1900-01-01). DGEG despacho due 30 days after
receipt of the form, the period being suspended while a request for elements is pending. -/
def despachoDue (receipt suspendedDays : Nat) : Nat := receipt + 30 + suspendedDays

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Elements requested by the SEN technical manager
are due 15 days after the request. -/
def senElementsDue (requestDay : Nat) : Nat := requestDay + 15

/-- Where the art. 4 n.º 5 penalty is applied. -/
inductive PenaltyTarget
  | finalCoefficient    -- Cdf
  | monthlyCoefficients -- final values of the monthly coefficients
  | noTarget
  deriving DecidableEq, Repr

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Mapping by the letter of
the reference: alínea a) -> Cdf, alínea b) -> monthly coefficients. The CMEC plants, which the text
means by b), are now in c). -/
def delayPenaltyTarget : Category → PenaltyTarget
  | .aGuarantee => .finalCoefficient
  | .bReserveAuction => .monthlyCoefficients
  | _ => .noTarget

/-- Source: Portaria 172/2013 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Penalty of 0,004 (4000 millionths) per day of
delay in delivering the form or the elements requested by DGEG or the SEN manager; zero if on time. -/
def delayPenalty (due delivered : Nat) : Nat := 4000 * (delivered - due)

/-- Penalty under the mapping by the letter of the reference. -/
def appliedDelayPenalty (c : Category) (due delivered : Nat) : Nat :=
  if delayPenaltyTarget c = .noTarget then 0 else delayPenalty due delivered

theorem delay_penalty_zero_if_on_time (due d : Nat) (h : d ≤ due) : delayPenalty due d = 0 := by
  unfold delayPenalty; omega

/-- 25 days late costs 0,1: as much as the worst art. 7 n.º 1 test failure (see `gi1_le_tenth`). -/
theorem delay_25_days_equals_max_test_gi (due : Nat) : delayPenalty due (due + 25) = 100000 := by
  unfold delayPenalty; omega

/-- Finding: the reference of art. 4 n.º 5 to alínea b) is out of date, the CMEC plants being now in
c). Its letter would give them no penalty; the text shows that the penalty is theirs. -/
theorem cmec_plant_literal_penalty_zero (due d : Nat) : appliedDelayPenalty .cCmec due d = 0 := by
  simp [appliedDelayPenalty, delayPenaltyTarget]

/-- Finding: same outdated reference. Its letter would point to the reserve-auction plants, now in
alínea b); the monthly coefficients belong to the CMEC regime. -/
theorem reserve_plant_literal_target_monthly_coefficients :
    delayPenaltyTarget .bReserveAuction = .monthlyCoefficients := rfl

/-! ## Article 5 -/

inductive Technology
  | hydro
  | thermal
  | storage
  deriving DecidableEq, Repr

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 3 (vigor 2020-06-26). Fraction (per cent) of net power for thermal
units of alínea a) plants: 95 in October-March, 85 in April-September. -/
def thermalFractionPct (month : Nat) : Nat :=
  if month ≥ 10 ∨ month ≤ 3 then 95 else 85

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 3 (vigor 2020-06-26). Maximum power instruction (kW): the net power
of the DGEG despacho, reduced by the seasonal fraction for thermal units of alínea a) plants. -/
def maxInstruction (cat : Category) (tech : Technology) (netKW month : Nat) : Nat :=
  if cat = .aGuarantee ∧ tech = .thermal then netKW * thermalFractionPct month / 100 else netKW

theorem max_instruction_le_net (c : Category) (t : Technology) (n m : Nat) :
    maxInstruction c t n m ≤ n := by
  unfold maxInstruction thermalFractionPct
  split
  · split <;> omega
  · omega

theorem winter_cap_ge_summer (c : Category) (t : Technology) (n : Nat) :
    maxInstruction c t n 6 ≤ maxInstruction c t n 1 := by
  unfold maxInstruction thermalFractionPct
  split <;> simp <;> omega

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 5 (vigor 2020-06-26). Storage instruction capped at the associated
quantity; consumption may be requested except for thermal energy storage. -/
def storageInstructionOk (capacityKW instructedKW : Nat) (consumption thermalStorage : Bool) : Bool :=
  instructedKW ≤ capacityKW && (!consumption || !thermalStorage)

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 7 (vigor 2020-06-26). Annual tests must cover at least 30 % of the
total net installed power of the covered installations. -/
def annualCoverageMet (testedKW totalKW : Nat) : Bool := 100 * testedKW ≥ 30 * totalKW

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 7 e n.º 8 (vigor 2020-06-26). Maximum tests per year: 3 per
generating unit, raised to at most 6 after a test whose hourly average missed the instructed band (whatever the cause,
grid risk or force majeure included); 6 for storage. -/
def maxTestsPerYear (isStorage priorMiss : Bool) : Nat :=
  if isStorage then 6 else if priorMiss then 6 else 3

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 9 (vigor 2020-06-26). Instructions communicated at least 1 hour
(60 minutes) before the procedures for compliance begin. -/
def noticeOk (noticeMinute procedureStartMinute : Nat) : Bool := noticeMinute + 60 ≤ procedureStartMinute

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 10 (vigor 2020-06-26). Maximum duration of a test, in minutes:
2 h hydro, 6 h thermal, 1 h storage. -/
def maxDurationMin : Technology → Nat
  | .hydro => 120
  | .thermal => 360
  | .storage => 60

/-- Source: Portaria 172/2013 [decreto] art. 5 n.º 11 (vigor 2020-06-26). Duration counted from the moment the
installation must reach the instructed power given its dynamic parameters. -/
def durationOk (t : Technology) (mustReachMinute endMinute : Nat) : Bool :=
  endMinute ≤ mustReachMinute + maxDurationMin t

/-! ## Tolerance band (arts. 7, 10, 12-A) -/

/-- Lower-only (default) or symmetric reading of "dentro do intervalo ... com uma tolerância". -/
def withinBand (symmetric : Bool) (instr verif tol : Nat) : Bool :=
  if symmetric then instr ≤ verif + tol && verif ≤ instr + tol else instr ≤ verif + tol

/-! ## Article 7 -/

/-- Source: Portaria 172/2013 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Failure: hourly average outside the instructed
band with a 5 MW (5000 kW) tolerance. -/
def art7Miss (symmetric : Bool) (instrKW verifKW : Nat) : Bool := !withinBand symmetric instrKW verifKW 5000

/-- Source: Portaria 172/2013 [decreto] art. 7 n.º 1 (vigor 1900-01-01). GI = (1 - Pverif/Pinstr) x 0,1, in millionths
(an overshoot gives 0 by truncation under the lower-only reading). -/
def gi1 (instrKW verifKW : Nat) : Nat :=
  if instrKW = 0 then 0 else (instrKW - verifKW) * 100000 / instrKW

/-- The same formula over integers, as it reads for an overshoot. -/
def gi1Int (instrKW verifKW : Int) : Int := (instrKW - verifKW) * 100000 / instrKW

theorem gi1_le_tenth (i v : Nat) : gi1 i v ≤ 100000 := by
  unfold gi1
  split
  · omega
  · apply Nat.div_le_of_le_mul
    have : (i - v) * 100000 ≤ i * 100000 := Nat.mul_le_mul_right _ (Nat.sub_le i v)
    omega

/-- Under the symmetric reading a 10 MW overshoot is a "failure" whose GI is negative. -/
theorem symmetric_overshoot_negative_gi :
    art7Miss true 100000 110000 = true ∧ gi1Int 100000 110000 < 0 := by decide

/-- Source: Portaria 172/2013 [decreto] art. 7 n.º 4 (vigor 1900-01-01). GI of a repeated test that again fails to start:
max(hours since last outage x 0,5 / 8760; 0,1), in millionths. -/
def gi4 (hoursSinceLastOutage : Nat) : Nat := max (hoursSinceLastOutage * 500000 / 8760) 100000

/-- A second start failure is never cheaper than any n.º 1 failure. -/
theorem gi4_ge_gi1 (h i v : Nat) : gi1 i v ≤ gi4 h := by
  have := gi1_le_tenth i v; unfold gi4; omega

/-- The 0,1 floor binds up to 1752 hours (one fifth of a year); beyond it the time term takes over. -/
theorem gi4_floor_iff (h : Nat) : gi4 h = 100000 ↔ h ≤ 1752 := by
  unfold gi4; omega

/-- Source: Portaria 172/2013 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Repeat requested within 24 h of the start
failure and performed within 24 h of the request (hours). -/
def art7RepeatTimely (failureH requestH performedH : Nat) : Bool :=
  failureH ≤ requestH && requestH ≤ failureH + 24 && performedH ≤ requestH + 24

/-- Outcome of the first test and an optional repeat under art. 7. -/
structure Art7Case where
  gridRiskOrForceMajeure : Bool -- n.º 7: test null
  instrKW : Nat
  firstStarted : Bool
  firstVerifKW : Nat            -- 0 if not started
  repeatRequested : Bool        -- only after a start failure (n.º 2)
  repeatStarted : Bool
  repeatVerifKW : Nat
  hoursSinceLastOutage : Nat

/-- GI of the first test under n.º 1 (a start failure delivers 0 kW). -/
def art7FirstGI (s : Bool) (c : Art7Case) : Nat :=
  if art7Miss s c.instrKW c.firstVerifKW then gi1 c.instrKW c.firstVerifKW else 0

/-- GI of the repeat: n.º 4 if it again fails to start, n.º 5 (-> n.º 1) if it starts but misses. -/
def art7RepeatGI (s : Bool) (c : Art7Case) : Nat :=
  if !c.repeatStarted then gi4 c.hoursSinceLastOutage
  else if art7Miss s c.instrKW c.repeatVerifKW then gi1 c.instrKW c.repeatVerifKW else 0

/-- Source: Portaria 172/2013 [decreto] art. 7 n.º 1 a n.º 8 (vigor 1900-01-01). Total GI of a test and its repeat
(costs of the repeat on the holder, n.º 3). `firstCounts`: whether the failed first test still counts once a repeat
is requested. Grid risk or force majeure makes the test null (n.º 7-8). -/
def art7Total (s firstCounts : Bool) (c : Art7Case) : Nat :=
  if c.gridRiskOrForceMajeure then 0
  else if c.firstStarted = false ∧ c.repeatRequested then
    (if firstCounts then art7FirstGI s c else 0) + art7RepeatGI s c
  else art7FirstGI s c

theorem repeat_never_helps_if_first_counts (s : Bool) (c : Art7Case) :
    art7Total s true { c with repeatRequested := false } ≤ art7Total s true c := by
  have h1 : art7FirstGI s { c with repeatRequested := false } = art7FirstGI s c := rfl
  unfold art7Total
  rw [h1]
  by_cases g : c.gridRiskOrForceMajeure = true
  · simp [g]
  · by_cases r : c.firstStarted = false ∧ c.repeatRequested = true
    · simp only [g, r, Bool.false_eq_true, and_false, and_self, ↓reduceIte]; omega
    · simp only [g, r, Bool.false_eq_true, and_false, ↓reduceIte]; omega

/-- The two readings differ: a start failure followed by a successful repeat costs 0,1 or nothing. -/
theorem first_counts_readings_differ :
    let c : Art7Case := ⟨false, 100000, false, 0, true, true, 100000, 100⟩
    art7Total false true c = 100000 ∧ art7Total false false c = 0 := by decide

/-! ## Article 8 -/

/-- One hourly period of the two previous calendar years. -/
structure HourRecord where
  declaredKW : Nat
  scheduledMaintenance : Bool
  ccgt : Bool
  gasSupplyContract : Bool
  gasGridContract : Bool

/-- Source: Portaria 172/2013 [decreto] art. 8 n.º 2 e n.º 4 (vigor 1900-01-01). Hourly available power: declared value,
0 during scheduled maintenance, 0 for a CCGT without both valid gas contracts, capped at net installed power. -/
def hourlyAvailable (netKW : Nat) (r : HourRecord) : Nat :=
  if r.scheduledMaintenance then 0
  else if r.ccgt ∧ ¬(r.gasSupplyContract ∧ r.gasGridContract) then 0
  else min r.declaredKW netKW

/-- Source: Portaria 172/2013 [decreto] art. 8 n.º 1 e n.º 3 (vigor 1900-01-01). Mean available power over all hourly
periods of the two previous calendar years; for units without licence at entry into force, in their first year and the
two following, the Portaria 251/2012 methodology applies (given as `altValue`). -/
def meanAvailable (netKW : Nat) (hours : List HourRecord) (unlicensedTransition : Bool) (altValue : Nat) : Nat :=
  if unlicensedTransition then altValue
  else if hours.length = 0 then 0
  else (hours.map (hourlyAvailable netKW)).foldl (· + ·) 0 / hours.length

theorem hourly_le_net (n : Nat) (r : HourRecord) : hourlyAvailable n r ≤ n := by
  unfold hourlyAvailable; split
  · omega
  · split
    · omega
    · exact Nat.min_le_right _ _

theorem foldl_sum_le (n : Nat) : ∀ (l : List Nat) (acc : Nat), (∀ x ∈ l, x ≤ n) →
    l.foldl (· + ·) acc ≤ acc + n * l.length
  | [], acc, _ => by simp
  | x :: xs, acc, h => by
    simp only [List.foldl, List.length_cons]
    have hx := h x (by simp)
    have := foldl_sum_le n xs (acc + x) (fun y hy => h y (by simp [hy]))
    rw [Nat.mul_succ]; omega

theorem mean_le_net (n : Nat) (hs : List HourRecord) (a : Nat) :
    meanAvailable n hs false a ≤ n := by
  unfold meanAvailable
  simp only [Bool.false_eq_true, ↓reduceIte]
  split
  · omega
  · apply Nat.div_le_of_le_mul
    have := foldl_sum_le n (hs.map (hourlyAvailable n)) 0
      (fun x hx => by
        rcases List.mem_map.mp hx with ⟨r, _, rfl⟩; exact hourly_le_net n r)
    simp only [List.length_map] at this
    rw [Nat.mul_comm]; omega

/-! ## Article 10 -/

/-- Source: Portaria 172/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Failure: hourly average outside the
instructed band with a 5 MW tolerance. -/
def art10Miss (symmetric : Bool) (instrKW verifKW : Nat) : Bool := !withinBand symmetric instrKW verifKW 5000

/-- Source: Portaria 172/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). First day of the revision window: 15 days
before the test, or the last test if it took place less than 15 days before. -/
def windowStart (testDay : Nat) (lastTest : Option Nat) : Nat :=
  match lastTest with
  | some d => if testDay - d < 15 then d else testDay - 15
  | none => testDay - 15

theorem window_at_most_15 (t : Nat) (l : Option Nat) : t - windowStart t l ≤ 15 := by
  unfold windowStart; split
  · split <;> omega
  · omega

/-- Source: Portaria 172/2013 [decreto] art. 10 n.º 1 a) e b) (vigor 1900-01-01). Revised hourly availability over the
window: `min(previous, max(tested, highest hourly average delivered so far in the window))`. Input: per hour
(previously verified availability, delivered hourly average). -/
def reviseWindow (testedKW : Nat) : Nat → List (Nat × Nat) → List Nat
  | _, [] => []
  | best, (prev, deliv) :: rest =>
    min prev (max testedKW (max best deliv)) :: reviseWindow testedKW (max best deliv) rest

def sumL : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumL xs

/-- The revision never raises availability. -/
theorem revise_le_prev (t : Nat) : ∀ (b : Nat) (l : List (Nat × Nat)),
    sumL (reviseWindow t b l) ≤ sumL (l.map Prod.fst)
  | _, [] => by simp [reviseWindow, sumL]
  | b, (p, d) :: rest => by
    simp only [reviseWindow, sumL, List.map]
    have := revise_le_prev t (max b d) rest
    have : min p (max t (max b d)) ≤ p := Nat.min_le_left _ _
    omega

/-- Source: Portaria 172/2013 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Repeat available after a miss only for a
conditioned unit or one that has not produced for a month or more; request within 24 h of the miss, test within 24 h of
the request. -/
def art10RepeatAllowed (missed conditioned : Bool) (monthsIdle failureH requestH performedH : Nat) : Bool :=
  missed && (conditioned || monthsIdle ≥ 1) &&
    failureH ≤ requestH && requestH ≤ failureH + 24 && performedH ≤ requestH + 24

/-- Source: Portaria 172/2013 [decreto] art. 10 n.º 3 a n.º 5 (vigor 1900-01-01). Whether n.º 1 revision applies:
not on grid risk / force majeure (null test); if a repeat was requested the failed test is null and the repeat decides
(a start failure in the repeat counts as a miss). -/
def art10RevisionApplies (gridRiskOrFM firstMissed repeatRequested repeatStarted repeatMissed : Bool) : Bool :=
  if gridRiskOrFM then false
  else if repeatRequested then !repeatStarted || repeatMissed
  else firstMissed

/-! ## Article 12-A -/

/-- Source: Portaria 172/2013 [decreto] art. 12-A n.º 1 (vigor 2020-06-26). Storage failure: hourly average outside the
instructed band with a 5 % tolerance. -/
def storageMiss (symmetric : Bool) (instrKW verifKW : Nat) : Bool :=
  if symmetric then !(95 * instrKW ≤ 100 * verifKW && 100 * verifKW ≤ 105 * instrKW)
  else !(95 * instrKW ≤ 100 * verifKW)

/-- Source: Portaria 172/2013 [decreto] art. 12-A n.º 1 a) a c) (vigor 2020-06-26). Penalty (per cent of the annual
remuneration of the contract) for the k-th failure in a calendar year: 40, 60, 50; nothing stated beyond the third. -/
def storagePenaltyPct : Nat → Nat
  | 1 => 40
  | 2 => 60
  | 3 => 50
  | _ => 0

/-- Source: Portaria 172/2013 [decreto] art. 12-A n.º 1 e n.º 2 (vigor 2020-06-26). Cumulative penalty in cents after
the failures of a year, excluding those due to grid risk or force majeure (`n` counts the non-excluded failures). -/
def storageCumulativePenalty (annualRemuneration : Nat) (n : Nat) : Nat :=
  ((List.range n).map (fun k => storagePenaltyPct (k + 1))).foldl (· + ·) 0 * annualRemuneration / 100

/-- Three failures cost 150 % of the annual remuneration (any amount of at least 2 cents). -/
theorem storage_three_failures_exceed_remuneration (r : Nat) (h : 2 ≤ r) :
    r < storageCumulativePenalty r 3 := by
  simp [storageCumulativePenalty, List.range, List.range.loop, storagePenaltyPct]
  omega

/-- Art. 5 n.º 7 allows a 4th (up to 6th) storage test in a year; a 4th failure adds nothing. -/
theorem storage_fourth_failure_unpriced (r : Nat) :
    4 ≤ maxTestsPerYear true false ∧ storageCumulativePenalty r 4 = storageCumulativePenalty r 3 := by
  simp [maxTestsPerYear, storageCumulativePenalty, List.range, List.range.loop, storagePenaltyPct]

/-! ## Articles 13 and 14 -/

/-- Source: Portaria 172/2013 [decreto] art. 13 n.º 1 e n.º 2 (vigor 1900-01-01). Monthly communication of results; the
holder may reply within 10 days of the communication. -/
def art13ReplyTimely (communicationDay replyDay : Nat) : Bool :=
  communicationDay ≤ replyDay && replyDay ≤ communicationDay + 10

/-- Source: Portaria 172/2013 [decreto] art. 14 (vigor 1900-01-01). Prior hearing, by the letter of
the reference: before the Portaria 251/2012 report for alínea a), before the DL 240/2004
monthly-coefficient elements for alínea b). The CMEC plants, which the text means by b), are now in
c). -/
def hearingRequired : Category → Bool
  | .aGuarantee => true
  | .bReserveAuction => true
  | _ => false

/-- Source: Portaria 172/2013 [decreto] art. 14 (vigor 1900-01-01). Written reply within 10 days of the hearing. -/
def art14ReplyTimely (hearingDay replyDay : Nat) : Bool :=
  hearingDay ≤ replyDay && replyDay ≤ hearingDay + 10

/-- Finding: the reference of art. 14 to alínea b) is out of date. Its letter would leave the CMEC
plants, now in c), without a hearing; art. 14 names DL 240/2004, so the hearing is theirs. -/
theorem cmec_plant_literal_hearing_not_required : hearingRequired .cCmec = false := rfl

end Law.Acts.Portaria_172_2013.P007
