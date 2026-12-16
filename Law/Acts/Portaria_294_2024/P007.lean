import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 294/2024 — exceptional support measures (Anexo I and Anexo II), batch 007

## Articles formalized
* Anexo I (support to operations; [anexo]): art. 5 (non-repayable grant in three marginal tiers, 100 % up to
  75 000 €, 85 % from 75 000 € to 150 000 €, 50 % from 150 000 € to 225 000 €; insurance indemnities deducted),
  art. 6 (budget 5 000 000 €, reinforceable by joint despacho), art. 8 (electronic application until
  31-03-2025, one application, no cumulation with supports under DL 59-A/2024 art. 21), art. 9 (analysis within
  30 business days, suspended by a request for elements), art. 10 (payment within 30 days of validation;
  refund if the amounts are not applied in the approved typologies within 12 months).
* Anexo II (support per hectare of hunting zone; [anexo2]): art. 6 (3 €/ha, at most 25 000 € per zona de caça),
  art. 7 (budget 350 000 €, reinforceable), art. 8 (= Anexo I art. 8), art. 9 (= Anexo I art. 9),
  art. 10 (= Anexo I art. 10 but with a six-month application window).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Tiered grants are kept exact in units of 10⁻⁵ cent
  (`Law.scaled`); the statute states no rounding.
* Anexo I art. 5 n.º 1 "repartindo-se os níveis de apoio ... pelos seguintes escalões" is read as *marginal*
  tiers (each rate applies to the slice of expense inside its band), the expense above 225 000 € being
  unsupported. The alternative "band" reading (the rate of the band the total falls in applies to the whole
  expense) is encoded as `tierBand`; `band_reading_cliff` shows it is not monotone (75 000,01 € of expense
  would get less than 75 000 €), so the marginal reading is the coherent one. Maximum grant 176 250 €.
* Anexo I art. 5 n.º 2: the insurance indemnities are deducted from the grant, floored at 0.
* Art. 6 / 7 (both annexes): a reinforcement exists only if the joint despacho is issued (`Bool` input); the
  amount of a reinforcement is a parameter. n.º 2 / art. 6 n.º 2 (funding by the State Budget) carries no
  decidable rule and is not encoded.
* Art. 8: "só podem apresentar uma candidatura" read as: an application is admissible only if the applicant
  has filed no earlier one; non-cumulation is an input flag (whether a support under DL 59-A/2024 art. 21 is
  also granted). The text gives no consequence beyond inadmissibility / non-cumulation.
* Art. 9: business days (`Law.Prazos.Cal.biz`, start day excluded). The suspension in n.º 2 is modelled as:
  `k` business days have run when elements are requested; the remaining `30 − k` run from the day the
  elements are delivered. `analysis_suspension_lengthens` proves it never ends earlier than the unsuspended
  period.
* Art. 10 n.º 1 "até 30 dias" does not say business or calendar days; both readings are encoded (continuous,
  and CPA art. 87 via `Law.Prazos.cpaEnd`). Not a finding: the text simply leaves the counting rule to the
  general regime.
* Art. 10 n.º 3: the refund is the received amount not applied in the approved typologies by the end of the
  window (12 months in Anexo I, six months in Anexo II), counted from the grant with `Law.Prazos.addMonths`.
* Anexo II art. 6: area in ares (1 ha = 100 a), so 3 €/ha = 3 cents per are; the cap binds above
  8 333,33 ha (`hunt_cap_binds`). The cap is per zone, while art. 8 n.º 2 allows one application per
  applicant; how a multi-zone applicant is treated is not stated (noted, not a finding).

## Notes (not findings)
* Anexo I art. 10 n.º 3 (12 months) and Anexo II art. 10 n.º 3 (six months) differ deliberately per measure.
* `budget_ops_max`: without reinforcement, the Anexo I budget covers 28 but not 29 operations at the maximum
  grant; `hunt_budget_exact`: the Anexo II budget is exactly 14 zones at the 25 000 € cap.

## Findings
None.

## Left out
Competence of the CCDR, I. P. and articulation with the Autarquias Locais (art. 9 n.º 1), the inspection power
(art. 10 n.º 2), the electronic form and portal (art. 8 n.º 1) — organisational, no decidable condition.
-/

namespace Law.Acts.Portaria_294_2024.P007

open Law Law.Prazos

/-! ## Anexo I art. 5 — tiered grant -/

/-- Source: Portaria 294/2024 [anexo] art. 5 n.º 1 a)–c) (vigor 1900-01-01). Band limits in cents. -/
def band1 : Cents := 7500000
def band2 : Cents := 15000000
def band3 : Cents := 22500000

/-- Source: Portaria 294/2024 [anexo] art. 5 n.º 1 a)–c) (vigor 1900-01-01). Tier rates (milli-percent). -/
def rate1 : Rate := 100000
def rate2 : Rate := 85000
def rate3 : Rate := 50000

/-- Portion of `e` lying in the band `(lo, hi]`. -/
def slice (e lo hi : Cents) : Cents := max 0 (min e hi - lo)

/-- Source: Portaria 294/2024 [anexo] art. 5 n.º 1 a)–c) (vigor 1900-01-01). Marginal-tier grant on an eligible
expense `e` (cents), in units of 10⁻⁵ cent: 100 % up to 75 000 €, 85 % of 75 000–150 000 €, 50 % of
150 000–225 000 €, nothing above. -/
def tierGrant (e : Cents) : Int :=
  scaled (slice e 0 band1) rate1 + scaled (slice e band1 band2) rate2 + scaled (slice e band2 band3) rate3

/-- Source: Portaria 294/2024 [anexo] art. 5 n.º 1 and n.º 2 (vigor 1900-01-01). Grant after deducting the
insurance indemnities `ins` (cents) received for the damage, floored at 0; units of 10⁻⁵ cent. -/
def grant (e ins : Cents) : Int := max 0 (tierGrant e - ins * 100000)

/-- Alternative (rejected) "band" reading of art. 5 n.º 1: the rate of the band the whole expense falls in. -/
def tierBand (e : Cents) : Int :=
  if e ≤ band1 then scaled e rate1
  else if e ≤ band2 then scaled e rate2
  else if e ≤ band3 then scaled e rate3
  else 0

/-- Maximum grant: 176 250 € (in 10⁻⁵ cent). -/
def maxGrant : Int := 17625000 * 100000

theorem tierGrant_mono (e e' : Cents) (h : e ≤ e') : tierGrant e ≤ tierGrant e' := by
  unfold Cents at *; simp only [tierGrant, slice, scaled, band1, band2, band3, rate1, rate2, rate3]
  omega

theorem tierGrant_le_max (e : Cents) : tierGrant e ≤ maxGrant := by
  unfold Cents at *; simp only [tierGrant, slice, scaled, band1, band2, band3, rate1, rate2, rate3, maxGrant]
  omega

/-- Every expense of 225 000 € or more gets exactly the maximum 176 250 €. -/
theorem tierGrant_flat_above (e : Cents) (h : band3 ≤ e) : tierGrant e = maxGrant := by
  unfold Cents at *; simp only [tierGrant, slice, scaled, band1, band2, band3, rate1, rate2, rate3, maxGrant] at *
  omega

/-- The grant never exceeds the eligible expense, and equals it up to 75 000 €. -/
theorem tierGrant_le_expense (e : Cents) (he : 0 ≤ e) :
    tierGrant e ≤ e * 100000 ∧ (e ≤ band1 → tierGrant e = e * 100000) := by
  unfold Cents at *; simp only [tierGrant, slice, scaled, band1, band2, band3, rate1, rate2, rate3]
  constructor <;> omega

theorem grant_le_tier (e ins : Cents) (hi : 0 ≤ ins) (he : 0 ≤ e) : grant e ins ≤ tierGrant e := by
  have : 0 ≤ tierGrant e := by
    unfold Cents at *; simp only [tierGrant, slice, scaled, band1, band2, band3, rate1, rate2, rate3]; omega
  unfold Cents at *; simp only [grant]; omega

/-- The band reading has a cliff: 75 000,01 € of expense would get less than 75 000 € does. -/
theorem band_reading_cliff : tierBand 7500001 < tierBand 7500000 ∧ tierGrant 7500001 > tierGrant 7500000 := by
  decide

/-! ## Anexo I art. 6 and Anexo II art. 7 — budgets -/

/-- Source: Portaria 294/2024 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Budget 5 000 000 €, plus a reinforcement
`r` only if the joint despacho (finanças, coesão territorial, agricultura) is issued. -/
def budgetI (despacho : Bool) (r : Cents) : Cents := 500000000 + (if despacho then r else 0)

/-- Source: Portaria 294/2024 [anexo2] art. 7 (vigor 1900-01-01). Budget 350 000 €, plus a reinforcement `r`
only if the joint despacho is issued. -/
def budgetII (despacho : Bool) (r : Cents) : Cents := 35000000 + (if despacho then r else 0)

/-- Approvals fit the budget (total granted, in cents, at most the budget). -/
def withinBudget (granted budget : Cents) : Prop := granted ≤ budget

/-- Without reinforcement, Anexo I funds 28 but not 29 operations at the 176 250 € maximum. -/
theorem budget_ops_max :
    28 * maxGrant ≤ budgetI false 0 * 100000 ∧ budgetI false 0 * 100000 < 29 * maxGrant := by
  decide

/-! ## Anexo II art. 6 — per-hectare grant -/

/-- Source: Portaria 294/2024 [anexo2] art. 6 n.º 1 (vigor 1900-01-01). 3 € per hectare (= 3 cents per are of
area `ares`), at most 25 000 € per zona de caça; cents. -/
def huntGrant (ares : Nat) : Cents := min (3 * (ares : Int)) 2500000

/-- The 25 000 € cap binds exactly above 8 333,33 ha (833 333 ares). -/
theorem hunt_cap_binds (a : Nat) : huntGrant a = 2500000 ↔ 833334 ≤ a := by
  unfold Cents; simp only [huntGrant]; omega

/-- The Anexo II budget is exactly 14 zones at the cap. -/
theorem hunt_budget_exact : budgetII false 0 = 14 * huntGrant 833334 := by decide

/-! ## Art. 8 (both annexes) — applications -/

/-- Source: Portaria 294/2024 [anexo] art. 8 n.º 1 (vigor 2025-03-12). Last day to apply. -/
def applyDeadlineI : Date := ⟨2025, 3, 31⟩

/-- Source: Portaria 294/2024 [anexo2] art. 8 n.º 1 (vigor 2025-03-12). Last day to apply. -/
def applyDeadlineII : Date := ⟨2025, 3, 31⟩

/-- Source: Portaria 294/2024 [anexo] art. 8 n.ºs 1–2 (vigor 2025-03-12). Application admissible: filed by
31-03-2025, the applicant has no earlier application, and no support under DL 59-A/2024 art. 21 is cumulated. -/
def admissibleI (filed : Date) (earlierApps : Nat) (otherDL59A : Bool) : Bool :=
  decide (filed ≤ applyDeadlineI) && earlierApps == 0 && !otherDL59A

/-- Source: Portaria 294/2024 [anexo2] art. 8 n.ºs 1–2 (vigor 2025-03-12). Same rule for Anexo II. -/
def admissibleII (filed : Date) (earlierApps : Nat) (otherDL59A : Bool) : Bool :=
  decide (filed ≤ applyDeadlineII) && earlierApps == 0 && !otherDL59A

/-! ## Art. 9 (both annexes) — analysis period -/

/-- Source: Portaria 294/2024 [anexo] art. 9 n.ºs 1–2 (vigor 1900-01-01). Also
Source: Portaria 294/2024 [anexo2] art. 9 n.ºs 1–2 (vigor 1900-01-01).
Last day of the analysis: 30 business days after submission day `s`; if elements were requested after `k`
business days had run and delivered on day `a`, the remaining `30 − k` business days run from `a`. -/
def analysisDays : Nat := 30

def analysisEnd (C : Cal) (s : Nat) : Option (Nat × Nat) → Nat
  | none => addC C.biz s analysisDays
  | some (k, a) => addC C.biz a (analysisDays - k)

/-- The suspension never shortens the analysis period (if elements are delivered no earlier than the request). -/
theorem analysis_suspension_lengthens (C : Cal) (s k a : Nat) (hk : k ≤ analysisDays)
    (ha : addC C.biz s k ≤ a) : analysisEnd C s none ≤ analysisEnd C s (some (k, a)) := by
  simp only [analysisEnd]
  have h1 : addC C.biz s analysisDays = addC C.biz (addC C.biz s k) (analysisDays - k) := by
    rw [← addC_add]; congr 1; omega
  rw [h1]; exact addC_mono_s C.biz ha _

/-! ## Art. 10 (both annexes) — payment and refund -/

/-- Source: Portaria 294/2024 [anexo] art. 10 n.º 1 (vigor 2025-03-12). Also
Source: Portaria 294/2024 [anexo2] art. 10 n.º 1 (vigor 2025-03-12).
Payment due within 30 days of validation day `v`; `cpa = true` counts under CPA art. 87 (business days),
`false` continuously. -/
def payDeadline (C : Cal) (cpa : Bool) (v : Nat) : Nat :=
  if cpa then cpaEnd C false v 30 else v + 30

theorem payDeadline_cpa_later (C : Cal) (v : Nat) : payDeadline C false v ≤ payDeadline C true v := by
  simp only [payDeadline, Bool.false_eq_true, ↓reduceIte]
  exact cpa_ge_cont C v 30

/-- Source: Portaria 294/2024 [anexo] art. 10 n.º 3 (vigor 2025-03-12). Window of 12 months after the grant. -/
def applyWindowI (grantDate : Date) : Date := addMonths grantDate 12

/-- Source: Portaria 294/2024 [anexo2] art. 10 n.º 3 (vigor 2025-03-12). Window of six months after the grant. -/
def applyWindowII (grantDate : Date) : Date := addMonths grantDate 6

/-- Source: Portaria 294/2024 [anexo] art. 10 n.º 3 (vigor 2025-03-12). Also
Source: Portaria 294/2024 [anexo2] art. 10 n.º 3 (vigor 2025-03-12).
Refund (cents) of the amount `received` not applied in the approved typologies (`applied`) by the end of the
window. -/
def refundDue (received applied : Cents) : Cents := max 0 (received - applied)

theorem refund_bounds (received applied : Cents) (hr : 0 ≤ received) (ha : 0 ≤ applied) :
    refundDue received applied ≤ received ∧ (received ≤ applied → refundDue received applied = 0) := by
  unfold Cents at *; simp only [refundDue]; constructor <;> omega

end Law.Acts.Portaria_294_2024.P007
