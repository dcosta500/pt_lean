import Law.Common

/-!
# DLR 29/2011/A (Azores waste regime): SIRERCA fee, packaging, fees and tariffs, trading platforms

## Articles formalized
178 (SIRERCA fee), 179 (bans on abandoning and burying carcasses), 185 (packaging management entity: authorisation or
licence, maritime-transport cost formulas, 10 % band), 187 (packaging contract), 193 (annual update of fees),
194 (payment of fees), 201 (waste management fee), 202 (fee on non-reusable packaging), 203 (regulation fees),
206 (landfill tariffs), 219 (platform records), 221 (access to the regional market), 222 (validity and renewal),
223 (transfer), 226 (administrative incentive), 227 (n.º 5 only: the 10-day duty to report).

## Modelling choices and readings
* Dates are `Law.Date`; day counts are calendar days unless the text says "dias úteis", in which case the number of
  working days elapsed is an input (`Nat`), since the working-day calendar is not part of the statute.
* Amounts of fees fixed by portaria or by tables outside the text are parameters. Exact integer arithmetic, no rounding
  unless the article rounds.
* Art. 178 n.º 1: the fee cap "não devendo ultrapassar os custos" is `fee ≤ cost` per species.
* Art. 185 n.º 8 and 10: `CTM = (PC x 0,9)/CR`; `CR` is given in kilograms and `CTM` in cents per tonne, so
  `CTM * CR(kg) * 10 = PC * 9 * 1000` (`ctmExact`); `ctmFloor` is the floor value. In n.º 10 the DB text
  "ST = TT + (CC x 0,9 + TTM)CR" has lost its operator; it is read as division by `CR`, as in n.º 8 and as the unit
  ("por tonelada") demands, with `TT` already expressed per tonne.
* Art. 185 n.º 7 f): "não ultrapasse os 10 %" is read as deviation ≤ 10 % of the reference load (non-strict).
* Art. 193: "arredondamento para a casa decimal imediatamente superior" is read as rounding up to a multiple of
  a rounding step (a parameter, e.g. 1 cent). The index is a parameter in milli-percent.
* Art. 201 n.º 3: surcharge of 50 % on the recyclable fraction; the amount is `rate * (q + 0,5 * qRec)` in units of
  10⁻⁵ (cents per tonne x kg).
* Art. 201 n.º 6 vs n.º 7: for indirect assessment the specific 30-day deadline is applied; `payment_deadlines_differ`
  shows the two rules give different dates (neither dominates), so which one prevails matters.
* Art. 222 n.º 2: "no prazo de 120 dias antes do termo" is ambiguous between a window (between 0 and 120 days before
  expiry) and a minimum notice (at least 120 days before). The window reading is the main definition
  `renewalRequestInWindow`; the other is `renewalRequestAtLeastNotice`; `renewal_readings_differ` shows the cases.
* Art. 221 n.º 2 and 3: the 60-day decision period is suspended while the applicant is asked for complements; the
  number of suspended days is an input.
* Art. 223 n.º 4: silence is approval when no decision was taken within 15 days (more than 15 days elapsed).
* Art. 227: n.º 1-4 are allocations of competence and are not formalized; only the 10-day reporting duty of n.º 5 is.
* Facts left to judgment ("adequação do modelo proposto", "substancialmente diferente") are `Bool` inputs.

## Findings
None.

## Left out
Art. 185 n.º 1-6 detailed content of the despacho, n.º 9; art. 187 n.º 1 beyond the contents list; art. 194 n.º 4, 7 a)-f)
(content of the certidão is listed only as a Bool); art. 221 n.º 2 a)-k) as individual items (only a count of missing
elements); art. 227 n.º 1-4.
-/

namespace Law.Acts.DLR_29_2011_A.P029

open Law

/-! ### Date helpers -/

/-- Last day of the month `m` of year `y`. -/
def lastDayOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Last day of the month following the month of `t`. -/
def endOfNextMonth (t : Date) : Date :=
  if t.m = 12 then lastDayOfMonth (t.y + 1) 1 else lastDayOfMonth t.y (t.m + 1)

/-- The date one month before `t` (day clamped to the length of that month). -/
def oneMonthBefore (t : Date) : Date :=
  let y := if t.m = 1 then t.y - 1 else t.y
  let m := if t.m = 1 then 12 else t.m - 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ### Art. 178 -/

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 1 a) (vigor 1900-01-01). The per-species SIRERCA fee must not exceed the cost of the service. -/
def feeWithinCostCap (fee cost : Cents) : Bool := fee ≤ cost

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 1 e 3 (vigor 1900-01-01). The slaughterhouse pays the fee for animals of the species in art. 177 n.º 2 presented for slaughter, unless they come from holdings meeting art. 177 n.º 4. -/
def sirercaFeeChargeable (speciesCovered holdingMeetsArt177n4 : Bool) : Bool :=
  speciesCovered && !holdingMeetsArt177n4

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 2 (vigor 1900-01-01). The fee is paid within 60 days counted from the last day of the month of slaughter; this is the last day for payment. -/
def sirercaFeeDueDate (slaughter : Date) : Date :=
  (lastDayOfMonth slaughter.y slaughter.m).addDays 60

/-- Source: DLR 29/2011/A [decreto] art. 178 n.º 2 (vigor 1900-01-01). Payment on `paid` is on time iff not after the due date. -/
def sirercaFeePaidOnTime (slaughter paid : Date) : Bool := decide (paid ≤ sirercaFeeDueDate slaughter)

theorem sirerca_due_date_same_for_whole_month (y m d₁ d₂ : Nat) :
    sirercaFeeDueDate ⟨y, m, d₁⟩ = sirercaFeeDueDate ⟨y, m, d₂⟩ := rfl

theorem sirerca_exempt_never_chargeable (s : Bool) : sirercaFeeChargeable s true = false := by
  simp [sirercaFeeChargeable]

example : sirercaFeeDueDate ⟨2024, 2, 10⟩ = ⟨2024, 4, 29⟩ := by decide +kernel

/-! ### Art. 179 -/

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 1 (vigor 1900-01-01). Forbidden: putting in urban waste a carcass or part of a companion or farm animal weighing more than 10 kg (weight in grams). -/
def bannedInUrbanWaste (weightGrams : Nat) : Bool := decide (10000 < weightGrams)

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 2 (vigor 1900-01-01). Forbidden: burying any animal inside a defined protection zone of a spring or borehole or, if no zone is defined, less than 100 m (distance in centimetres) from it. -/
def buryingBanned (zoneDefined insideZone : Bool) (distanceCm : Nat) : Bool :=
  if zoneDefined then insideZone else decide (distanceCm < 10000)

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 3 (vigor 1900-01-01). Forbidden: leaving a farm-animal carcass on the holding, or keeping carcasses, parts or by-products uncovered for more than twelve hours. -/
def carcassLeftBanned (farmAnimalLeftOnHolding : Bool) (uncoveredHours : Nat) : Bool :=
  farmAnimalLeftOnHolding || decide (12 < uncoveredHours)

/-- Source: DLR 29/2011/A [decreto] art. 179 n.º 4 (vigor 1900-01-01). Forbidden: abandoning carcasses, parts or by-products on public roads, watercourses, the coast line or sea waters. -/
def abandonmentInPublicPlacesBanned (onRoad inWatercourse onCoast atSea : Bool) : Bool :=
  onRoad || inWatercourse || onCoast || atSea

theorem burying_exactly_100m_without_zone_allowed : buryingBanned false false 10000 = false := by decide
theorem burying_just_under_100m_without_zone_banned : buryingBanned false false 9999 = true := by decide
theorem exactly_12_hours_allowed : carcassLeftBanned false 12 = false := by decide

/-! ### Art. 185 -/

/-- What the entity managing the integrated packaging-waste system needs. -/
inductive Title | authorisation | licence
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 1 (vigor 2016-10-07). Authorisation if the entity already holds a licence from a national authority for an integrated system; licence otherwise. -/
def packagingEntityTitle (holdsNationalLicence : Bool) : Title :=
  if holdsNationalLicence then .authorisation else .licence

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 2 e 3 (vigor 2016-10-07). The request goes to the environmental authority, with the national licence (authorisation) or the caderno de encargos (licence) attached. -/
def packagingRequestComplete (t : Title) (nationalLicenceAttached cadernoAttached : Bool) : Bool :=
  match t with
  | .authorisation => nationalLicenceAttached
  | .licence => cadernoAttached

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 7 f) (vigor 2016-10-07). No efficiency gain or loss is accounted when the retaken quantity deviates from the reference load by at most 10 % either way. -/
def efficiencyNotAccounted (retaken reference : Nat) : Bool :=
  decide ((retaken : Int) * 100 ≤ reference * 110 ∧ (reference : Int) * 90 ≤ retaken * 100)

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 8 (vigor 2016-10-07). Maritime transport cost per tonne, floor of `PC x 0,9 / CR` (PC cents per reference container, CR in kg), in cents per tonne. -/
def ctmFloor (pc : Cents) (crKg : Nat) : Int := (pc * 9 * 1000) / (10 * (crKg : Int))

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 8 (vigor 2016-10-07). Exact form of `CTM = PC x 0,9 / CR`: `ctm` cents per tonne satisfies it iff `ctm * CR(kg) * 10 = PC * 9 * 1000`. -/
def ctmExact (ctm pc : Cents) (crKg : Nat) : Bool := decide (ctm * crKg * 10 = pc * 9 * 1000)

/-- Source: DLR 29/2011/A [decreto] art. 185 n.º 10 (vigor 2016-10-07). Transport subsidy per tonne, floor of `TT + (CC x 0,9 + TTM)/CR` (TT per tonne in cents; CC, TTM in cents per container; CR in kg; result in cents per tonne). -/
def stFloor (tt cc ttm : Cents) (crKg : Nat) : Int :=
  tt + ((cc * 9 + ttm * 10) * 1000) / (10 * (crKg : Int))

theorem st_without_land_and_surcharges_is_ctm (cc : Cents) (crKg : Nat) :
    stFloor 0 cc 0 crKg = ctmFloor cc crKg := by
  simp [stFloor, ctmFloor]

example : efficiencyNotAccounted 110 100 = true := by decide
example : efficiencyNotAccounted 111 100 = false := by decide
example : efficiencyNotAccounted 90 100 = true := by decide
example : efficiencyNotAccounted 89 100 = false := by decide

/-! ### Art. 187 -/

/-- Source: DLR 29/2011/A [decreto] art. 187 n.º 1 (vigor 1900-01-01). The written contract transferring responsibility must contain all four items a)-d). -/
def packagingContractComplete (identification expectedQuantity controlTerms financialTerms : Bool) : Bool :=
  identification && expectedQuantity && controlTerms && financialTerms

/-- Source: DLR 29/2011/A [decreto] art. 187 n.º 2 (vigor 1900-01-01). A copy is deposited with the environmental authority at the latest 10 days before the contract takes effect. -/
def contractCopyDepositedInTime (deposit start : Date) : Bool := decide (deposit.toDays + 10 ≤ start.toDays)

example : contractCopyDepositedInTime ⟨2024, 3, 1⟩ ⟨2024, 3, 11⟩ = true := by decide
example : contractCopyDepositedInTime ⟨2024, 3, 2⟩ ⟨2024, 3, 11⟩ = false := by decide

/-! ### Art. 193 -/

/-- `x` rounded up to a multiple of `step` (`step > 0`). -/
def ceilTo (x : Int) (step : Nat) : Int := ((x + step - 1) / (step : Int)) * step

/-- Source: DLR 29/2011/A [decreto] art. 193 (vigor 1900-01-01). Each fee is updated by the previous year's consumer price index for the Azores excluding housing (milli-percent) and rounded up to a multiple of `step`. -/
def updatedFee (fee : Int) (indexMilliPercent : Int) (step : Nat) : Int :=
  ceilTo (-((-(fee * (100000 + indexMilliPercent))) / 100000)) step

/-- Source: DLR 29/2011/A [decreto] art. 193 (vigor 1900-01-01). The update takes effect on 1 March of each year. -/
def feeUpdateDate (year : Nat) : Date := ⟨year, 3, 1⟩

theorem ceilTo_ge (x : Int) (s : Nat) (h : 0 < s) : x ≤ ceilTo x s := by
  unfold ceilTo
  have h1 := Int.ediv_add_emod (x + s - 1) (s : Int)
  have h2 := Int.emod_lt_of_pos (x + s - 1) (show (0 : Int) < s by omega)
  generalize (x + s - 1) / (s : Int) = q at *
  generalize (x + s - 1) % (s : Int) = r at *
  have hc : q * (s : Int) = (s : Int) * q := Int.mul_comm _ _
  omega

theorem ceilTo_lt (x : Int) (s : Nat) (h : 0 < s) : ceilTo x s < x + s := by
  unfold ceilTo
  have h1 := Int.ediv_add_emod (x + s - 1) (s : Int)
  have h3 := Int.emod_nonneg (x + s - 1) (show (s : Int) ≠ 0 by omega)
  generalize (x + s - 1) / (s : Int) = q at *
  generalize (x + s - 1) % (s : Int) = r at *
  have hc : q * (s : Int) = (s : Int) * q := Int.mul_comm _ _
  omega

/-- With a non-negative index a fee is never lowered by the update. -/
theorem update_never_lowers_fee (fee idx : Int) (step : Nat) (hs : 0 < step)
    (hf : 0 ≤ fee) (hi : 0 ≤ idx) : fee ≤ updatedFee fee idx step := by
  unfold updatedFee
  refine Int.le_trans ?_ (ceilTo_ge _ step hs)
  have h0 : fee * 100000 ≤ fee * (100000 + idx) := by
    have := Int.mul_le_mul_of_nonneg_left (show (100000 : Int) ≤ 100000 + idx by omega) hf
    exact this
  omega

/-- The rounded amount is less than one `step` above the exact (rounded-up) updated amount. -/
theorem update_rounding_below_one_step (fee idx : Int) (step : Nat) (hs : 0 < step) :
    updatedFee fee idx step < (-((-(fee * (100000 + idx))) / 100000)) + step :=
  ceilTo_lt _ step hs

/-! ### Art. 194 -/

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 1 e 2 (vigor 1900-01-01). A licensing request is rejected outright without proof of payment, except for vistoria requests, where proof is due within 10 days after the payment guide is issued. -/
def licensingRequestAdmissible (isVistoria proofAttached : Bool) (daysSinceGuide : Nat) (proofLater : Bool) : Bool :=
  if isVistoria then proofAttached || (proofLater && decide (daysSinceGuide ≤ 10)) else proofAttached

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 3 (vigor 1900-01-01). Licensing/authorisation fees have no exemptions; on transfer, renewal or extension the full fee is due and no endorsement fee is charged. Returns (fee due, endorsement fee). -/
def feeOnTransferRenewalExtension (fullFee : Cents) : Cents × Cents := (fullFee, 0)

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 5 (vigor 1900-01-01). A fee is not refundable when the service was not provided at the scheduled time for reasons attributable to the applicant. -/
def feeRefundable (serviceNotProvidedAtScheduledTime attributableToApplicant : Bool) : Bool :=
  !(serviceNotProvidedAtScheduledTime && attributableToApplicant)

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 6 e 7 (vigor 1900-01-01). After notice of a debt by registered letter, payment is due within 8 working days (default interest at the legal rate); if the full amount is not paid in that time a debt certificate (título executivo) is drawn up and sent to the tax office. -/
def debtCertificateToBeIssued (workingDaysSinceNotice : Nat) (paidInFull : Bool) : Bool :=
  decide (8 < workingDaysSinceNotice) && !paidInFull

/-- Source: DLR 29/2011/A [decreto] art. 194 n.º 8 (vigor 1900-01-01). Objections or appeals against the assessment do not suspend the duty to pay on time: the payment deadline is the same with or without an appeal. -/
def paymentDeadlineWorkingDays (_appealFiled : Bool) : Nat := 8

theorem full_payment_stops_certificate (d : Nat) : debtCertificateToBeIssued d true = false := by
  simp [debtCertificateToBeIssued]

theorem vistoria_proof_exactly_10_days_ok : licensingRequestAdmissible true false 10 true = true := by decide
theorem vistoria_proof_11_days_late : licensingRequestAdmissible true false 11 true = false := by decide

/-! ### Art. 201 -/

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 1 (vigor 1900-01-01). Operators of incineration, co-incineration, landfill or mechanical-biological treatment pay the fee from the date the title (or its extension to the Azores) is issued, provided the operation is working. -/
def wasteFeeDue (inScope : Bool) (titleDate today : Date) (operating : Bool) : Bool :=
  inScope && decide (titleDate ≤ today) && operating

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 3 (vigor 1900-01-01). Amount = rate x quantity, with the recyclable fraction charged at +50 %; `rate` in cents per tonne, quantities in kg, result in units of 10⁻⁵ (cents per tonne x kg). -/
def wasteFeeScaled (rate : Cents) (qOtherKg qRecyclableKg : Nat) : Int :=
  rate * qOtherKg * 100000 + rate * qRecyclableKg * (100000 + 50000)

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 5 (vigor 1900-01-01). The authority assesses and notifies electronically by the end of May of the year following the activity year. -/
def wasteFeeAssessmentDeadline (activityYear : Nat) : Date := ⟨activityYear + 1, 5, 31⟩

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 6 (vigor 1900-01-01). Indirect assessment applies when the quantity cannot be determined because of breach of the registration or information duties in the SRIR; payment then falls 30 days after notification. -/
def indirectAssessmentApplies (quantityNotDeterminable causedByBreachOfDuties : Bool) : Bool :=
  quantityNotDeterminable && causedByBreachOfDuties

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 6 (vigor 1900-01-01). Last payment day for an indirectly assessed fee: 30 days after notification. -/
def indirectPaymentDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: DLR 29/2011/A [decreto] art. 201 n.º 7 (vigor 1900-01-01). Last payment day for a fee assessed on account or finally: end of the month following the assessment. -/
def generalPaymentDeadline (assessed : Date) : Date := endOfNextMonth assessed

theorem recyclable_surcharge_is_fifty_percent (rate : Int) (q : Nat) :
    wasteFeeScaled rate 0 q = rate * q * 150000 := by
  simp [wasteFeeScaled]

/-- Neither the 30-day (n.º 6) nor the end-of-next-month (n.º 7) deadline is always the later one. -/
theorem payment_deadlines_differ :
    indirectPaymentDeadline ⟨2025, 1, 1⟩ < generalPaymentDeadline ⟨2025, 1, 1⟩ ∧
    generalPaymentDeadline ⟨2025, 1, 31⟩ < indirectPaymentDeadline ⟨2025, 1, 31⟩ := by decide

/-! ### Art. 202 -/

/-- Document used to declare the introduction of packaging into consumption (art. 202 n.º 2). -/
inductive DeclarationDocument | iaba | iva
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 1 e 2 (vigor 1900-01-01). Introducing non-reusable packaging into consumption owes the fee; it is declared in the IABA document where applicable, otherwise in the IVA document. -/
def packagingFeeDeclaration (nonReusable iabaApplies : Bool) : Option DeclarationDocument :=
  if nonReusable then some (if iabaApplies then .iaba else .iva) else none

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 6 (vigor 1900-01-01). The collecting entity keeps 1 % of the revenue to cover costs. -/
def collectionRetention (revenue : Cents) : Cents := revenue * 1000 / 100000

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 5 e 6 (vigor 1900-01-01). Amount transferred to the Region: revenue less the retention. -/
def amountTransferredToRegion (revenue : Cents) : Cents := revenue - collectionRetention revenue

/-- Source: DLR 29/2011/A [decreto] art. 202 n.º 5 (vigor 1900-01-01). Transfer within 30 working days of receipt. -/
def transferInTime (workingDaysSinceReceipt : Nat) : Bool := decide (workingDaysSinceReceipt ≤ 30)

theorem retention_plus_transfer (r : Int) : collectionRetention r + amountTransferredToRegion r = r := by
  unfold amountTransferredToRegion collectionRetention; show r * 1000 / 100000 + (r - r * 1000 / 100000) = r; omega

theorem retention_at_most_revenue (r : Int) (h : 0 ≤ r) : collectionRetention r ≤ r := by
  unfold collectionRetention; show r * 1000 / 100000 ≤ r; omega

example : collectionRetention 10000 = 100 := by decide

/-! ### Art. 203 -/

/-- Basis of the regulation fee (art. 203 n.º 2). -/
inductive RegulationBasis | inhabitants | quantity
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 2 (vigor 1900-01-01). Basis: residents in the licensed area for municipal solid waste, quantity managed for specific waste flows. -/
def regulationBasis (municipalSolidWaste : Bool) : RegulationBasis :=
  if municipalSolidWaste then .inhabitants else .quantity

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 1 e 3 (vigor 1900-01-01). Regulation fees are due from the issue of the title (or extension to the Azores) whether or not the operation is working. -/
def regulationFeeDue (titleDate today : Date) : Bool := decide (titleDate ≤ today)

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 5 e 6 (vigor 1900-01-01). The inhabitants-based fee is paid in two equal half-yearly instalments (January and July) or, at the payer's request, once in January. -/
def regulationInstalments (total : Cents) (singleOnRequest : Bool) : List Cents :=
  if singleOnRequest then [total] else [total / 2, total - total / 2]

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 5 (vigor 1900-01-01). Each instalment is paid within 30 days after notification. -/
def instalmentPaidInTime (daysSinceNotification : Nat) : Bool := decide (daysSinceNotification ≤ 30)

/-- Source: DLR 29/2011/A [decreto] art. 203 n.º 9 (vigor 1900-01-01). A small manager (up to 50 t a year, i.e. 50 000 kg) that asks ERSARA gets a 50 % reduction. -/
def regulationFeeAfterBonus (fee : Cents) (tonnesKg : Nat) (requested : Bool) : Cents :=
  if requested && decide (tonnesKg ≤ 50000) then fee / 2 else fee

theorem instalments_sum (t : Int) (b : Bool) : (regulationInstalments t b).foldl (· + ·) 0 = t := by
  unfold regulationInstalments; split <;> simp <;> omega

theorem instalments_equal_iff_even (t : Int) : (t / 2 = t - t / 2) ↔ t % 2 = 0 := by omega

/-- Cliff at 50 t: just over the threshold the fee is not reduced at all. -/
theorem bonus_cliff_at_50t (fee : Int) (h : 2 ≤ fee) :
    regulationFeeAfterBonus fee 50000 true < regulationFeeAfterBonus fee 50001 true := by
  unfold regulationFeeAfterBonus
  simp
  have : fee / 2 < fee := by omega
  exact this

/-- The title-based start (203) is earlier than the operation-based start (201): a title issued but not yet in operation owes regulation fee but not waste management fee. -/
theorem regulation_fee_before_operation (t today : Date) (h : t ≤ today) :
    regulationFeeDue t today = true ∧ wasteFeeDue true t today false = false := by
  simp [regulationFeeDue, wasteFeeDue, h]

/-! ### Art. 206 -/

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 2 (vigor 1900-01-01). Minimum years of post-closure maintenance and control costs that tariffs must cover: 30, or 5 for inert-waste landfills. -/
def minPostClosureYears (inertLandfill : Bool) : Nat := if inertLandfill then 5 else 30

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 2 (vigor 1900-01-01). Tariffs cover installation and operating costs, the financial guarantee, closure expenses and post-closure costs for at least the minimum period. -/
def tariffCoversCosts (tariffRevenue installationAndOperation guarantee closure : Cents)
    (postClosureCostPerYear : Cents) (yearsCovered : Nat) (inertLandfill : Bool) : Bool :=
  decide (minPostClosureYears inertLandfill ≤ yearsCovered) &&
  decide (installationAndOperation + guarantee + closure + postClosureCostPerYear * yearsCovered ≤ tariffRevenue)

/-- Source: DLR 29/2011/A [decreto] art. 206 n.º 3 (vigor 1900-01-01). The tariff and its justification are communicated to ERSARA at least one month before it applies. -/
def tariffCommunicatedInTime (communicated applies : Date) : Bool := decide (communicated ≤ oneMonthBefore applies)

theorem inert_period_shorter : minPostClosureYears true < minPostClosureYears false := by decide
example : tariffCommunicatedInTime ⟨2024, 2, 1⟩ ⟨2024, 3, 1⟩ = true := by decide
example : tariffCommunicatedInTime ⟨2024, 2, 2⟩ ⟨2024, 3, 1⟩ = false := by decide
example : tariffCommunicatedInTime ⟨2025, 1, 15⟩ ⟨2025, 2, 15⟩ = true := by decide

/-! ### Art. 219 -/

/-- Source: DLR 29/2011/A [decreto] art. 219 n.º 1 (vigor 1900-01-01). Platform managers keep, in electronic format for five years, the transaction register, the complaints register and the access/submission/anomaly register. -/
def platformRecordsRetained (recordDate keptUntil : Date) (transactions complaints accesses : Bool) : Bool :=
  transactions && complaints && accesses && decide (addYears recordDate 5 ≤ keptUntil)

/-- Source: DLR 29/2011/A [decreto] art. 219 n.º 2 (vigor 1900-01-01). On ERSARA's request the records are supplied electronically within five days. -/
def recordsSuppliedInTime (daysSinceRequest : Nat) (electronic : Bool) : Bool :=
  electronic && decide (daysSinceRequest ≤ 5)

example : platformRecordsRetained ⟨2024, 6, 1⟩ ⟨2029, 5, 31⟩ true true true = false := by decide
example : platformRecordsRetained ⟨2024, 6, 1⟩ ⟨2029, 6, 1⟩ true true true = true := by decide

/-! ### Art. 221 -/

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 2 e 3 (vigor 1900-01-01). The ERSARA decision on access is due within 60 days of the request, not counting the days of suspension while complements are requested (a single request). -/
def accessDecisionInTime (submitted decided : Date) (suspendedDays : Nat) : Bool :=
  decide (decided.toDays ≤ submitted.toDays + 60 + suspendedDays)

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 4 (vigor 1900-01-01). The request is rejected outright if the applicant does not supply the requested items within 60 days of the notification, or supplies them deficiently or insufficiently. -/
def accessRequestRejectedOutright (daysSinceRequestForElements : Nat) (supplied sufficient : Bool) : Bool :=
  (decide (60 < daysSinceRequestForElements) && !supplied) || (supplied && !sufficient)

/-- Source: DLR 29/2011/A [decreto] art. 221 n.º 5 (vigor 1900-01-01). Authorisation depends on both compliance with the diploma's obligations and the adequacy of the model for the waste-plan objectives. -/
def accessAuthorisationMayBeGranted (obligationsMet modelAdequate : Bool) : Bool := obligationsMet && modelAdequate

theorem suspension_never_hurts (s d : Date) (k k' : Nat) (h : k ≤ k') :
    accessDecisionInTime s d k = true → accessDecisionInTime s d k' = true := by
  simp only [accessDecisionInTime, decide_eq_true_eq]; omega

theorem timely_without_suspension_means_within_60 (s d : Date) :
    accessDecisionInTime s d 0 = true ↔ d.toDays ≤ s.toDays + 60 := by
  simp [accessDecisionInTime]

/-! ### Art. 222 -/

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 2 (vigor 1900-01-01). Reading A: the renewal request is made within the 120 days preceding the end of validity (0 to 120 days before expiry). -/
def renewalRequestInWindow (request expiry : Date) : Bool :=
  decide (request.toDays ≤ expiry.toDays ∧ expiry.toDays ≤ request.toDays + 120)

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 2 (vigor 1900-01-01). Reading B: the request is made at least 120 days before the end of validity. -/
def renewalRequestAtLeastNotice (request expiry : Date) : Bool :=
  decide (request.toDays + 120 ≤ expiry.toDays)

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 3 e 4 (vigor 1900-01-01). A change to the platform needs a renewal request; ERSARA may require a new authorisation request if the platform would become substantially different. -/
def newAuthorisationRequestMayBeRequired (platformChanged substantiallyDifferent : Bool) : Bool :=
  platformChanged && substantiallyDifferent

/-- Source: DLR 29/2011/A [decreto] art. 222 n.º 5 (vigor 1900-01-01). The authorisation may be revoked at any time on breach of its terms or when a requirement ceases to hold. -/
def authorisationRevocable (breachedTerms requirementLapsed : Bool) : Bool := breachedTerms || requirementLapsed

/-- The two readings of art. 222 n.º 2 differ: a request 30 days before expiry satisfies only the window reading,
and a request 200 days before only the minimum-notice reading; they agree only at exactly 120 days. -/
theorem renewal_readings_differ :
    renewalRequestInWindow ⟨2025, 12, 1⟩ ⟨2025, 12, 31⟩ = true ∧
    renewalRequestAtLeastNotice ⟨2025, 12, 1⟩ ⟨2025, 12, 31⟩ = false ∧
    renewalRequestInWindow ⟨2025, 1, 1⟩ ⟨2025, 12, 31⟩ = false ∧
    renewalRequestAtLeastNotice ⟨2025, 1, 1⟩ ⟨2025, 12, 31⟩ = true := by decide

theorem renewal_readings_agree_only_at_120 (r e : Date) (h : r.toDays ≤ e.toDays) :
    (renewalRequestInWindow r e = renewalRequestAtLeastNotice r e) ↔
      (e.toDays ≤ r.toDays + 120 ↔ r.toDays + 120 ≤ e.toDays) := by
  simp only [renewalRequestInWindow, renewalRequestAtLeastNotice, h, true_and]
  constructor
  · intro h'
    have := congrArg (fun b : Bool => b = true) h'
    simpa using this
  · intro h'
    simp [h']

/-! ### Art. 223 -/

/-- Source: DLR 29/2011/A [decreto] art. 223 n.º 1 e 2 (vigor 1900-01-01). Transfer is allowed if the platform keeps working as authorised; the joint request needs the transferee's declaration and full identification. -/
def transferAllowed (platformContinuesAsAuthorised declarationAttached identificationAttached : Bool) : Bool :=
  platformContinuesAsAuthorised && declarationAttached && identificationAttached

/-- Source: DLR 29/2011/A [decreto] art. 223 n.º 3 e 4 (vigor 1900-01-01). ERSARA decides within 15 days of the joint request; absence of a decision in that period is approval. -/
def transferDeemedApproved (decisionTaken : Bool) (daysSinceRequest : Nat) : Bool :=
  !decisionTaken && decide (15 < daysSinceRequest)

theorem no_tacit_approval_on_day_15 : transferDeemedApproved false 15 = false := by decide
theorem tacit_approval_on_day_16 : transferDeemedApproved false 16 = true := by decide

/-! ### Art. 226 -/

/-- Source: DLR 29/2011/A [decreto] art. 226 n.º 1 e 3 (vigor 1900-01-01). Users of an ERSARA-authorised platform may be dispensed from licensing of non-hazardous waste recovery when the platform manager certifies items a)-d) and the art. 78 n.º 3 procedure is followed. -/
def licensingDispensedViaPlatform (usesAuthorisedPlatform nonHazardous certifiedAllFour followsArt78Procedure : Bool) : Bool :=
  usesAuthorisedPlatform && nonHazardous && certifiedAllFour && followsArt78Procedure

/-- Source: DLR 29/2011/A [decreto] art. 226 n.º 2 (vigor 1900-01-01). ERSARA tells the environmental authority within at most five days. -/
def ersaraCommunicationInTime (daysTaken : Nat) : Bool := decide (daysTaken ≤ 5)

/-! ### Art. 227 -/

/-- Source: DLR 29/2011/A [decreto] art. 227 n.º 5 (vigor 1900-01-01). Authorities learning of facts indicating an offence must report, within 10 days, to the competent inspectorate with the documents. -/
def offenceReportedInTime (daysSinceKnowledge : Nat) (documentsSent : Bool) : Bool :=
  decide (daysSinceKnowledge ≤ 10) && documentsSent

end Law.Acts.DLR_29_2011_A.P029
