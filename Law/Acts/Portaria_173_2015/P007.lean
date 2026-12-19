import Law.Common

/-!
# Portaria 173/2015 (Regulamento das apostas desportivas à cota de base territorial), batch 007

## Articles formalized (all of the Anexo)
* 2.º (definições): validity of a «cota» (≥ 1,00, two decimals), a «combinação» (one to eight prognósticos),
  «montante total» = montante base × number of combinations.
* 11.º: the yearly prize amount must lie between 55 % and 85 % of the yearly total of valid, non-annulled bets.
* 17.º: montante total = base × combinations (n.º 1), capped at 1 000 € per bet (n.º 2), cumulated with the
  1 €–100 € base of art. 16.º n.º 2 (read from the DB, defined locally).
* 18.º: refusal outside the acceptance period; mandatory cancellation (n.º 3, 9, 11); discretionary grounds
  (n.º 2 with the 48-hour test, 6, 7, 8, 10, 12, 13); anticipated start (n.º 5, 6); cancellation = odds 1,00 (n.º 14).
* 19.º: refusal / suspension powers, in particular n.º 4 (total odds above 10 000 or possible gain ≥ 100 000 €)
  and n.º 8 (prizes to pay above the total staked on the bet type).
* 21.º: two-hour window for modifying a homologated result (n.º 2-3); prize per combination (n.º 7-8) with the
  half-up rounding of the combined odds and of the prize.
* 22.º: payment procedure by prize tier (≤150 / 150–2 000 / 2 000–5 000 / ≥5 000 €), place of payment
  (n.º 2-3), NIF and identification conditions, start of the claim period (n.º 4 h)), caducity (n.º 6).
* 24.º n.º 2: control by sampling below 2 500 €, directly by the júri from 2 500 €.
* 25.º: who may complain, form requirements for postal / e-mail complaints, 60-day caducity period.
* 28.º: retention of records (3 years; payments ≥ 2 000 €: 10 years).

## Modelling choices and readings
* Money is `Cents` (Int); odds are `Nat` in hundredths (1,00 = `100`); time is `Nat` minutes on a common
  clock, a day is `t / 1440`; "N dias a contar de" a moment ends on day `day t + N`.
* Art. 21 n.º 7: «arredondado ao centésimo de euro mais próximo ou ao centésimo de euro superior se ... a terceira
  casa decimal for igual ou superior a 5» is the digit rule `roundCentDigit`; `roundCentDigit_eq_halfUp` shows it
  coincides with ordinary half-up rounding, so the formulation is unambiguous.
* Art. 21 n.º 8: the exact product of the odds is rounded once (not leg by leg), half-up, to two decimals
  (`combinedOdds`). `combinedOdds_cancelled_leg` shows a leg cancelled under art. 18 n.º 14 (odds 1,00) is
  exactly neutral; `fully_cancelled_refunds_base` shows a fully cancelled combination returns the base;
  `payout_ge_base` shows a winning combination never pays less than its base.
* Art. 22 n.º 4 h) ii / n.º 6 b): «no prazo de 2 horas após a última atualização» is read as the end of the
  2 hours after the last update (`claimStart`); the update itself is admissible only within 2 hours of the
  homologation (art. 21 n.º 2), so `claimStart_le` bounds the claim start at 4 hours after homologation.
* The prize value deciding the tier is an input (gross vs net of any tax is not settled by these articles).
* "Erro manifesto", the n.º 8 cases of art. 18 («designadamente», non-exhaustive), the art. 19 n.º 3 ban, the
  DJ's discretionary decisions, fraud suspicion (19 n.º 9) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 16 n.º 2 is «sem prejuízo do disposto no artigo seguinte» and art. 17 n.º 2 «sem prejuízo do disposto no
  n.º 2 do artigo anterior»: mutually deferring, but both limits simply apply together (`bet_amount_ok`);
  `max_combinations` shows at most 1 000 combinations at 1 € and at most 10 at 100 €.
* Art. 19 n.º 4: below a 10 € base the 100 000 € gain test never fires without the odds test
  (`gain_test_inert_below_ten_euro`). Since n.º 6 lets the DJ refuse any bet «a qualquer momento», n.º 4 is not
  a closed list of refusal grounds.
* Art. 22 has a cliff at 150 €: the caducity of a 150,01 € prize runs from 2 hours after homologation, so it
  can end one day later than that of a 150,00 € prize (`caducity_cliff_at_150`).
* Art. 21 n.º 2 only provides for upward corrections (new prizes, differences); recovery of a prize paid on a
  result later modified downwards is not regulated here.
* The thresholds 2 000 € (arts. 22, 28), 2 500 € (art. 24) and 5 000 € (art. 22) differ; that is a policy
  choice, not an inconsistency.
* Table 2 of Anexo II (number of combinations per modality) is not used; the count is an input.
-/

namespace Law.Acts.Portaria_173_2015.P007

open Law

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 173/2015 [anexo] art. 2 e) (vigor 2025-12-27). A «cota» is ≥ 1,00 with at most two decimals;
in hundredths, any natural number ≥ 100. -/
def validOdds (o : Nat) : Bool := 100 ≤ o

/-- Source: Portaria 173/2015 [anexo] art. 2 c) (vigor 2025-12-27). A «combinação» has one to eight prognósticos,
each with a valid cota. -/
def validCombination (legs : List Nat) : Bool :=
  1 ≤ legs.length && legs.length ≤ 8 && legs.all validOdds

/-- Source: Portaria 173/2015 [anexo] art. 2 j) (vigor 2025-12-27). «Montante total» = montante base × number of
combinations selected (same rule as art. 17 n.º 1). -/
def totalAmount (base : Cents) (combinations : Nat) : Cents := base * combinations

/-! ## Art. 11 — prize share -/

/-- Source: Portaria 173/2015 [anexo] art. 11 (vigor 1900-01-01). The yearly prize amount must be between 55 % and
85 % (milli-percent `Rate`) of the yearly total of registered, validated, non-annulled bets. -/
def prizeShareOk (yearlyPrizes yearlyStakes : Cents) : Bool :=
  decide (yearlyStakes * 55000 ≤ yearlyPrizes * 100000) &&
  decide (yearlyPrizes * 100000 ≤ yearlyStakes * 85000)

/-! ## Arts. 16-17 — base and total amount -/

/-- Source: Portaria 173/2015 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Base amount between 1,00 € and 100,00 €
(read from the DB; used as the limit art. 17 n.º 2 cumulates with). -/
def baseOk (base : Cents) : Bool := decide (100 ≤ base) && decide (base ≤ 10000)

/-- Source: Portaria 173/2015 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Total amount of a single bet at most
1 000,00 €. -/
def totalCap : Cents := 100000

/-- Source: Portaria 173/2015 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Total to pay = base × number of combinations
in play; n.º 2: within the 1 000 € cap, without prejudice to the base range of art. 16 n.º 2. -/
def betAmountOk (base : Cents) (combinations : Nat) : Bool :=
  baseOk base && 1 ≤ combinations && decide (totalAmount base combinations ≤ totalCap)

/-- Both limits together: at least 1 € per combination means at most 1 000 combinations. -/
theorem max_combinations (base : Cents) (k : Nat) (h : betAmountOk base k = true) : k ≤ 1000 := by
  simp [betAmountOk, baseOk, totalAmount, totalCap] at h
  obtain ⟨⟨⟨h1, _⟩, _⟩, h3⟩ := h
  have : (100 : Int) * k ≤ base * k := Int.mul_le_mul_of_nonneg_right h1 (by omega)
  unfold Cents at *
  omega

/-- At the maximal base of 100 € at most 10 combinations fit under the cap. -/
theorem max_combinations_at_top_base (k : Nat) (h : betAmountOk 10000 k = true) : k ≤ 10 := by
  simp [betAmountOk, baseOk, totalAmount, totalCap] at h
  unfold Cents at *
  omega

/-- The two mutually "sem prejuízo" clauses are cumulative, not alternative. -/
theorem bet_amount_ok (base : Cents) (k : Nat) :
    betAmountOk base k = true ↔ (100 ≤ base ∧ base ≤ 10000) ∧ 1 ≤ k ∧ base * k ≤ 100000 := by
  simp [betAmountOk, baseOk, totalAmount, totalCap, and_assoc]

/-! ## Art. 18 — refusal and cancellation -/

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 1 (vigor 2023-09-23). Bets registered outside the acceptance
period set by the Departamento de Jogos are refused (accepted iff inside the period). -/
def acceptedInPeriod (openAt closeAt registeredAt : Nat) : Bool :=
  decide (openAt ≤ registeredAt) && decide (registeredAt ≤ closeAt)

/-- 48 hours in minutes. -/
def fortyEightHours : Nat := 48 * 60

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 2 (vigor 2023-09-23). An event postponed (reference = scheduled
start) or interrupted before the end of regulation time (reference = interruption) may have its prognósticos
cancelled only if it does not take place / restart within the following 48 hours (`none` = never). -/
def n2CancelPermitted (postponedOrInterrupted : Bool) (reference : Nat) (heldAt : Option Nat) : Bool :=
  postponedOrInterrupted &&
    match heldAt with
    | none => true
    | some t => decide (reference + fortyEightHours < t)

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 5 (vigor 2023-09-23). Anticipated start: odds of pre-event bets
are kept and the end of the acceptance period moves with the new time (pre-event bets close at the start). -/
def anticipatedCloseAt (newStart : Nat) : Nat := newStart

/-- Status of a pre-event bet under art. 18 n.º 6. -/
inductive N6Status | valid | mayCancel
  deriving DecidableEq, Repr

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 6 (vigor 2023-09-23). Event already begun when the new time is
known: bets made before the actual start are valid; prognósticos of bets registered after it may be cancelled. -/
def n6Status (actualStart registeredAt : Nat) : N6Status :=
  if registeredAt < actualStart then .valid else .mayCancel

/-- Facts about one prognóstico relevant to art. 18. -/
structure CancelFacts where
  /-- n.º 3/4: the period of play the bet is on reached its end (or was not interrupted). -/
  periodCompleted : Bool
  /-- n.º 9: no possible sporting result, or result already known. -/
  noOutcomeOrKnown : Bool
  /-- n.º 11: the event was cancelled. -/
  eventCancelled : Bool
  /-- n.º 2: `n2CancelPermitted`. -/
  n2 : Bool
  /-- n.º 6: registered after the start of an event whose start was anticipated. -/
  n6AfterStart : Bool
  /-- n.º 7: periods of play differ from those of the discipline. -/
  periodsDiffer : Bool
  /-- n.º 8: withdrawal / abandonment / disqualification case for that bet type (non-exhaustive). -/
  n8Case : Bool
  /-- n.º 10: «Frente a Frente» with a homologated draw. -/
  headToHeadDraw : Bool
  /-- n.º 12: manifest error in the offer. -/
  manifestError : Bool
  /-- n.º 13: swap / omission in identifying a team or competitor. -/
  identificationError : Bool

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 3 (vigor 2023-09-23). Mandatory cancellation: the period did not
reach its end (n.º 3), no possible / already known result (n.º 9), event cancelled (n.º 11). -/
def mandatoryCancel (c : CancelFacts) : Bool :=
  !c.periodCompleted || c.noOutcomeOrKnown || c.eventCancelled

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 2, 6, 7, 8, 10, 12, 13 (vigor 2023-09-23). Grounds on which the
Departamento de Jogos «pode cancelar». -/
def discretionaryGround (c : CancelFacts) : Bool :=
  c.n2 || c.n6AfterStart || c.periodsDiffer || c.n8Case || c.headToHeadDraw || c.manifestError ||
    c.identificationError

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 4 (vigor 2023-09-23). A prognóstico is cancelled when cancellation
is mandatory, or when there is a discretionary ground and the DJ decides to cancel; a non-interrupted period of an
unfinished event may be homologated (n.º 3 then does not apply to it). -/
def cancelled (c : CancelFacts) (djCancels : Bool) : Bool :=
  mandatoryCancel c || (discretionaryGround c && djCancels)

/-- Without a mandatory case or a listed ground the DJ's choice has no effect. -/
theorem no_ground_no_cancel (c : CancelFacts) (d : Bool)
    (hm : mandatoryCancel c = false) (hg : discretionaryGround c = false) : cancelled c d = false := by
  simp [cancelled, hm, hg]

/-- An unfinished period is cancelled whatever the DJ decides (n.º 3 prevails over the n.º 2 discretion). -/
theorem unfinished_period_always_cancelled (c : CancelFacts) (d : Bool) (h : c.periodCompleted = false) :
    cancelled c d = true := by
  simp [cancelled, mandatoryCancel, h]

/-- The 48-hour test of n.º 2: restarting exactly at 48 hours still bars cancellation under n.º 2. -/
theorem n2_boundary (r : Nat) :
    n2CancelPermitted true r (some (r + fortyEightHours)) = false ∧
    n2CancelPermitted true r (some (r + fortyEightHours + 1)) = true := by
  simp [n2CancelPermitted]

/-- Source: Portaria 173/2015 [anexo] art. 18 n.º 14 (vigor 2023-09-23). Cancelling sets the odds of the prognóstico
to 1,00. -/
def cancelLeg (cancel : Bool) (o : Nat) : Nat := if cancel then 100 else o

/-! ## Art. 21 — results and prize amounts -/

/-- Two hours in minutes. -/
def twoHours : Nat := 120

/-- Source: Portaria 173/2015 [anexo] art. 21 n.º 2 (vigor 2023-09-23). A modification of a homologated result
(art. 20 n.º 10) is taken into account only within two hours after homologation; n.º 3: otherwise the homologated
result stands. -/
def modificationEffective (homologatedAt modifiedAt : Nat) : Bool :=
  decide (homologatedAt ≤ modifiedAt) && decide (modifiedAt ≤ homologatedAt + twoHours)

/-- The result that counts (n.º 3): the modified one if the modification is in time, else the homologated one. -/
def validResult {α : Type} (homologated : α) (homologatedAt : Nat) (modification : Option (α × Nat)) : α :=
  match modification with
  | some (r, t) => if modificationEffective homologatedAt t then r else homologated
  | none => homologated

/-- Source: Portaria 173/2015 [anexo] art. 21 n.º 7 (vigor 2023-09-23). Literal digit rule: `x` is an amount in
units of 10⁻⁴ €; round up to the cent if the third decimal digit is ≥ 5, otherwise to the nearest cent. -/
def roundCentDigit (x : Int) : Int :=
  if 5 ≤ (x / 10) % 10 then x / 100 + (if x % 100 = 0 then 0 else 1)
  else if 50 ≤ x % 100 then x / 100 + 1 else x / 100

/-- Half-up rounding of an amount in 10⁻⁴ € to cents. -/
def halfUpCent (x : Int) : Int := (x + 50) / 100

/-- The art. 21 n.º 7 digit wording is exactly half-up rounding. -/
theorem roundCentDigit_eq_halfUp (x : Int) : roundCentDigit x = halfUpCent x := by
  unfold roundCentDigit halfUpCent
  split <;> (try split) <;> (try split) <;> omega

/-- Product of the odds of the legs (exact; scale 100^n). -/
def prodOdds : List Nat → Nat
  | [] => 1
  | o :: t => o * prodOdds t

/-- Source: Portaria 173/2015 [anexo] art. 21 n.º 8 (vigor 2023-09-23). Combined odds of a combination: the exact
product of the odds rounded half-up to two decimals (hundredths). For one leg it is the leg's odds (n.º 7). -/
def combinedOdds (legs : List Nat) : Nat :=
  let d := 100 ^ (legs.length - 1)
  (prodOdds legs + d / 2) / d

/-- Source: Portaria 173/2015 [anexo] art. 21 n.º 7 (vigor 2023-09-23). Prize of a winning combination: combined
odds × base, rounded half-up to the cent (n.º 5: determined per combination). -/
def payout (legs : List Nat) (base : Cents) : Cents := halfUpCent ((combinedOdds legs : Int) * base)

theorem combinedOdds_single (o : Nat) : combinedOdds [o] = o := by
  simp [combinedOdds, prodOdds]

/-- A leg cancelled under art. 18 n.º 14 (odds 1,00) leaves the combined odds unchanged. -/
theorem combinedOdds_cancelled_leg (l : List Nat) (hl : l ≠ []) :
    combinedOdds (100 :: l) = combinedOdds l := by
  unfold combinedOdds
  simp only [prodOdds, List.length_cons, Nat.add_sub_cancel]
  generalize prodOdds l = p
  cases h : l.length with
  | zero => exact absurd (List.length_eq_zero_iff.mp h) hl
  | succ k =>
    simp only [Nat.add_sub_cancel]
    cases k with
    | zero => simp; omega
    | succ j =>
      have h1 : 100 ^ (j + 1 + 1) = 100 ^ j * 10000 := by
        rw [Nat.pow_succ, Nat.pow_succ, Nat.mul_assoc]
      have h2 : 100 ^ (j + 1) = 100 ^ j * 100 := Nat.pow_succ _ _
      rw [h1, h2]
      generalize 100 ^ j = m
      have e1 : 100 * p + m * 10000 / 2 = 100 * (p + m * 100 / 2) := by omega
      have e2 : m * 10000 = 100 * (m * 100) := by omega
      rw [e1, e2, Nat.mul_div_mul_left _ _ (by decide : 0 < 100)]

theorem combinedOdds_all_cancelled (n : Nat) : combinedOdds (List.replicate (n + 1) 100) = 100 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [List.replicate_succ, combinedOdds_cancelled_leg _ (by simp)]
    exact ih

/-- A fully cancelled combination (all odds 1,00) returns exactly the base. -/
theorem fully_cancelled_refunds_base (n : Nat) (b : Cents) :
    payout (List.replicate (n + 1) 100) b = b := by
  unfold payout halfUpCent
  rw [combinedOdds_all_cancelled]
  unfold Cents at *
  omega

theorem prodOdds_ge (l : List Nat) (h : ∀ o ∈ l, 100 ≤ o) : 100 ^ l.length ≤ prodOdds l := by
  induction l with
  | nil => simp [prodOdds]
  | cons a t ih =>
    simp only [List.length_cons, prodOdds, Nat.pow_succ]
    rw [Nat.mul_comm (100 ^ t.length)]
    exact Nat.mul_le_mul (h a (by simp)) (ih (fun o ho => h o (by simp [ho])))

theorem combinedOdds_ge (l : List Nat) (hne : l ≠ []) (h : ∀ o ∈ l, 100 ≤ o) : 100 ≤ combinedOdds l := by
  unfold combinedOdds
  have hp := prodOdds_ge l h
  cases hl : l.length with
  | zero => exact absurd (List.length_eq_zero_iff.mp hl) hne
  | succ k =>
    rw [hl, Nat.pow_succ] at hp
    simp only [Nat.add_sub_cancel]
    have hd : 0 < 100 ^ k := Nat.pow_pos (by decide)
    rw [Nat.le_div_iff_mul_le hd]
    omega

/-- A winning combination of valid odds never pays less than its base. -/
theorem payout_ge_base (l : List Nat) (b : Cents) (hb : 0 ≤ b) (hv : validCombination l = true) :
    b ≤ payout l b := by
  simp [validCombination, validOdds] at hv
  have hne : l ≠ [] := by intro h; simp [h] at hv
  have ho := combinedOdds_ge l hne (fun o ho => hv.2 o ho)
  unfold payout halfUpCent
  have : (100 : Int) * b ≤ (combinedOdds l : Int) * b :=
    Int.mul_le_mul_of_nonneg_right (by omega) hb
  unfold Cents at *
  omega

/-! ## Art. 19 — restrictions -/

/-- Source: Portaria 173/2015 [anexo] art. 19 n.º 4 (vigor 1900-01-01). A bet may be refused when the total odds of
one of its combinations exceed 10 000 or its maximum possible gain is ≥ 100 000,00 €. -/
def n4RefusalAllowed (combos : List (List Nat)) (base : Cents) : Bool :=
  combos.any fun c => decide (1000000 < combinedOdds c) || decide (10000000 ≤ payout c base)

/-- Source: Portaria 173/2015 [anexo] art. 19 n.º 8 (vigor 1900-01-01). Acceptance on one prognóstico may be
suspended when the prizes to pay exceed the total staked on all prognósticos of that bet type. -/
def n8SuspensionAllowed (prizesToPay totalStakedOnType : Cents) : Bool := decide (totalStakedOnType < prizesToPay)

/-- Source: Portaria 173/2015 [anexo] art. 19 n.º 3 (vigor 1900-01-01). The DJ may refuse a bet when: the bettor is
banned (DL 67/2015 art. 4 n.º 1, input), the n.º 4 thresholds are met, or under the general powers of n.º 1, 2,
5, 6, 7 and 9 (fraud suspicion, other limits, discretionary refusal), given as one `Bool`. -/
def mayRefuse (bannedBettor n4 otherPowers : Bool) : Bool := bannedBettor || n4 || otherPowers

/-- Below a 10 € base the gain test of n.º 4 cannot fire unless the odds test does. -/
theorem gain_test_inert_below_ten_euro (c : List Nat) (b : Cents) (hb0 : 0 ≤ b) (hb : b < 1000)
    (ho : combinedOdds c ≤ 1000000) : payout c b < 10000000 := by
  unfold payout halfUpCent
  have : (combinedOdds c : Int) * b ≤ 1000000 * b :=
    Int.mul_le_mul_of_nonneg_right (by omega) hb0
  unfold Cents at *
  omega

/-! ## Art. 22 — payment of prizes -/

/-- Payment procedure tiers of art. 22 n.º 4 b)-e). -/
inductive PayTier
  | upTo150        -- b): «PAGO» printed, paid by mediator or DJ
  | transferNif    -- c): bank transfer, NIF must match
  | transferIdNif  -- d): at mediator or DJ, transfer, identification + NIF
  | djOnly         -- e): at the DJ, transfer, identification + NIF
  deriving DecidableEq, Repr

/-- Source: Portaria 173/2015 [anexo] art. 22 n.º 4 b) (vigor 2023-09-23). Tier by prize value: ≤ 150 €; > 150 € and
< 2 000 €; ≥ 2 000 € and < 5 000 €; ≥ 5 000 €. -/
def payTier (v : Cents) : PayTier :=
  if v ≤ 15000 then .upTo150
  else if v < 200000 then .transferNif
  else if v < 500000 then .transferIdNif
  else .djOnly

/-- Source: Portaria 173/2015 [anexo] art. 22 n.º 2 (vigor 2023-09-23). Prizes below 5 000 € are paid at a mediator
or at the DJ (n.º 3: from 5 000 € only at the DJ); `true` = mediator allowed. -/
def mediatorMayPay (v : Cents) : Bool := decide (v < 500000)

/-- n.º 2-3 and n.º 4 agree on where large prizes are paid. -/
theorem place_consistent (v : Cents) : mediatorMayPay v = false ↔ payTier v = .djOnly := by
  unfold mediatorMayPay payTier
  unfold Cents at *
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;>
    simp [h1, h2, h3] <;> omega

/-- Source: Portaria 173/2015 [anexo] art. 22 n.º 4 c) (vigor 2023-09-23). Payment is completed when: ≤ 150 € the
winner confirms (b)); otherwise the NIF of the holder equals the one on the receipt (c)-e)) and, from 2 000 €, the
identification was collected and verified (d)-e)). -/
def paymentCompletes (v : Cents) (confirmed nifMatches idVerified : Bool) : Bool :=
  match payTier v with
  | .upTo150 => confirmed
  | .transferNif => nifMatches
  | .transferIdNif => nifMatches && idVerified
  | .djOnly => nifMatches && idVerified

/-- Source: Portaria 173/2015 [anexo] art. 22 n.º 4 h) (vigor 2023-09-23). Start of the claim period: ≤ 150 €
immediately at homologation; > 150 € two hours after homologation or two hours after the last result update
(art. 21 n.º 2), whichever is later. -/
def claimStart (v : Cents) (homologatedAt : Nat) (lastUpdate : Option Nat) : Nat :=
  if v ≤ 15000 then homologatedAt
  else
    match lastUpdate with
    | none => homologatedAt + twoHours
    | some u => max (homologatedAt + twoHours) (u + twoHours)

/-- Source: Portaria 173/2015 [anexo] art. 22 n.º 6 (vigor 2023-09-23). Last day of the right to the prize: 90 days
from the day of homologation (≤ 150 €), or from the end of the later 2-hour period (> 150 €). -/
def caducityDay (v : Cents) (homologatedAt : Nat) (lastUpdate : Option Nat) : Nat :=
  claimStart v homologatedAt lastUpdate / 1440 + 90

/-- With an update admissible under art. 21 n.º 2, the claim period opens at most 4 hours after homologation. -/
theorem claimStart_le (v : Cents) (h u : Nat) (hu : modificationEffective h u = true) :
    claimStart v h (some u) ≤ h + 240 := by
  simp [modificationEffective, twoHours] at hu
  unfold claimStart twoHours
  split <;> simp <;> omega

/-- Cliff at 150 €: homologation at 23:00 of day 0; a 150,00 € prize expires on day 90, a 150,01 € one on day 91. -/
theorem caducity_cliff_at_150 :
    caducityDay 15000 1380 none = 90 ∧ caducityDay 15001 1380 none = 91 := by
  decide

/-! ## Art. 24 — júri -/

/-- How winning bets are controlled. -/
inductive ControlMode | sampling | direct
  deriving DecidableEq, Repr

/-- Source: Portaria 173/2015 [anexo] art. 24 n.º 2 (vigor 2023-09-23). Control of winning bets: by sampling below
2 500 €, directly by the júri dos concursos from 2 500 € (n.º 1 competences and n.º 3 minutes are organisational). -/
def controlMode (v : Cents) : ControlMode := if v < 250000 then .sampling else .direct

/-! ## Art. 25 — complaints -/

/-- Why payment was refused at the mediator (n.º 1). -/
inductive RefusalReason | noPrize | alreadyPaid | otherImpediment
  deriving DecidableEq, Repr

/-- Channel of the complaint. -/
inductive Channel | formAtDJ | postal | email
  deriving DecidableEq, Repr

/-- Elements required in a postal / e-mail complaint, n.º 3 a)-e). -/
structure ComplaintElements where
  nameNifAddress : Bool
  eventDate : Bool
  terminalNumber : Bool
  receiptNumbers : Bool
  reason : Bool

/-- Source: Portaria 173/2015 [anexo] art. 25 n.º 4 (vigor 2023-09-23). A complaint is admissible when the holder of
a receipt presented it at a mediator and was refused for one of the n.º 1 reasons, it uses the form at the DJ or,
by post / e-mail, carries all n.º 3 elements, and it reaches the DJ within 60 days of the homologation of the final
results (n.º 5: caducity, late complaints not considered). -/
def complaintAdmissible (presentedAtMediator : Bool) (refused : Option RefusalReason) (ch : Channel)
    (e : ComplaintElements) (homologationDay receivedDay : Nat) : Bool :=
  presentedAtMediator && refused.isSome &&
  (match ch with
   | .formAtDJ => true
   | .postal | .email => e.nameNifAddress && e.eventDate && e.terminalNumber && e.receiptNumbers && e.reason) &&
  decide (receivedDay ≤ homologationDay + 60)

/-- The complaint period (60 days) closes before the prize caducity (90 days) for the same homologation. -/
theorem claimStart_ge (v : Cents) (h : Nat) (u : Option Nat) : h ≤ claimStart v h u := by
  unfold claimStart
  split
  · omega
  · cases u <;> simp <;> omega

theorem complaint_closes_before_caducity (v : Cents) (h : Nat) (u : Option Nat) :
    h / 1440 + 60 < caducityDay v h u := by
  unfold caducityDay
  have : h / 1440 ≤ claimStart v h u / 1440 := Nat.div_le_div_right (claimStart_ge v h u)
  omega

/-! ## Art. 28 — retention -/

/-- Kind of record. -/
inductive RecordKind | betting | payment (prize : Cents)

/-- Source: Portaria 173/2015 [anexo] art. 28 n.º 3 (vigor 2023-09-23). Years records are kept: betting records 3
(n.º 1); payment records and their bets 3 below 2 000 € (n.º 2), 10 from 2 000 € (n.º 3). -/
def retentionYears : RecordKind → Nat
  | .betting => 3
  | .payment v => if v < 200000 then 3 else 10

/-- Payment records of prizes in the d)-e) tiers of art. 22 are exactly those kept for 10 years. -/
theorem retention_matches_id_tiers (v : Cents) :
    retentionYears (.payment v) = 10 ↔ (payTier v = .transferIdNif ∨ payTier v = .djOnly) := by
  unfold retentionYears payTier
  unfold Cents at *
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;>
    simp [h1, h2, h3] <;> omega

end Law.Acts.Portaria_173_2015.P007
