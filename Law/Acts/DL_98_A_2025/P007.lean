import Law.Common

/-!
# DL 98-A/2025 (support for victims of large rural fires), batch 007

## Articles formalized
All `[corpo]`: 4, 6, 10, 11, 15-A, 16, 17, 19, 20, 22, 26, 26-B, 28, 29-A, 32, 37, 38, 39, 43.
Triaged: 29-B (organisational).

## Modelling choices
* Money in cents (`Cents`); percentages as `Rate` milli-percent; a percentage of an amount is kept exact in units
  of 10⁻⁵ cent (`amount * rate`), so 100 % of `x` is `x * 100000`.
* "o período temporal fixado na resolução do Conselho de Ministros a que se refere o n.º 2 do artigo 1.º" (art. 1 n.º 2:
  the RCM fixes the temporal and geographic scope) is a parameter: its start date / end date / publication date.
* Periods in months ("seis meses contados desde ...") are counted by `addMonths`: same day number k months later,
  clamped to the last day of the target month (modelling choice; the act does not say). A window of k months from
  `s` is `[s, addMonths s k)`.
* Periods in days are consecutive calendar days via `Date.addDays`; the act does not say how days are counted.
* Lei 1/2026 (amending act): published 2026-01-06 (its own title in the DB) and in force "no dia seguinte à sua
  publicação" (Lei 1/2026 art. 5), i.e. 2026-01-07. Used for art. 20 n.º 2 and art. 26-B n.º 1.
* DL 98-A/2025 was published 2025-08-24 (DR 161-A/2025, title in the DB); used for art. 43.
* Judgment calls ("mediante avaliação", "diretamente afetada", "casos devidamente justificados") are `Bool` inputs.
* Art. 10 n.º 2: the food and transport supports are read as added on top of the capped wage support
  ("não podendo ultrapassar ... duas vezes a RMMG, acrescido de apoio à alimentação e de apoio ao transporte");
  which social-security contribution is deducted (worker's) is left as an input. RMMG is a parameter.
* Art. 17 n.º 7 c) (rent): the rent to be co-financed is capped by the municipal median, and the support is the
  difference between that capped rent and the rent paid in the month before the fires (never negative).

## Findings
* Art. 17 n.º 16 caps at five years "A comparticipação mensal referida na alínea c) do n.º 8", but
  n.º 8 c) is the final 10 % payment tranche, which is not monthly; the monthly rent co-financing is
  in n.º 7 c). The reference is wrong, and the words "comparticipação mensal" show that the cap is
  the one of n.º 7 c) (`rentMaxMonths`, `rent_cap_only_under_corrected_reading`).
* Art. 17 n.º 14 gives for relocation an amount "igual aos referidos nas alíneas a) e b) do n.º 8".
  It depends on the reading: taken to the letter, these are the 50 % and 40 % tranches, 90 % of the
  co-financing (`relocation_literal_lt_intended`); taken as n.º 7 a) and b), where the amounts of
  the co-financing are, the support is the whole of it and no difference arises.

## Notes (not findings)
* Art. 17 n.º 3 sends non-legalizable dwellings to "n.º 15" (demolition); the support itself is in n.º 14, which
  expressly covers that case anyway, so nothing changes. Art. 17 n.º 12 also cites "alíneas a) e c) do n.º 8"
  (likely n.º 7 a) and c)); modelled as an equipment amount added to the co-financing (`housingWithEquipment`).
* Art. 17 n.º 18: "pelo menos 50 %, até um máximo de € 100 000" — read conjunctively the two bounds are
  incompatible for a cost above € 200 000 (`secondHome_conjunctive_empty`); the natural reading (the ceiling
  prevails) is modelled in `secondHomeMinSupport`, and both coincide up to € 200 000.
* Art. 19: an insured victim never ends up with less (indemnity + support) than an uninsured one, and nobody is
  over-compensated (`insured_never_worse`, `art19_no_overcompensation`); the n.º 3 switch is continuous.
* Art. 37 n.º 2 says "nos números anteriores" with only one preceding number: harmless.
* Art. 6, 11, 15-A, 16, 19, 26-B, 29-A, 32, 37-39, 43 carry vigor 1900-01-01 in the DB (DB artefact).

## Left out
Purely programmatic parts (art. 4 n.os 1-3, art. 17 n.os 1, 4-5, 10-11, 17, art. 26 n.os 1-3, 5-6,
9-10, art. 39 n.º 1 a) beyond the competence rule).
-/

namespace Law.Acts.DL_98_A_2025.P007

open Law

/-! ## Date helpers -/

/-- `k` months after `t`, same day number clamped to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

theorem addMonths_key_mono (t : Date) {k k' : Nat} (h : k ≤ k') :
    (addMonths t k).key ≤ (addMonths t k').key := by
  unfold addMonths Date.key
  simp only
  have h1 := daysInMonth_le ((t.y * 12 + (t.m - 1) + k) / 12) ((t.y * 12 + (t.m - 1) + k) % 12 + 1)
  have h2 := daysInMonth_le ((t.y * 12 + (t.m - 1) + k') / 12) ((t.y * 12 + (t.m - 1) + k') % 12 + 1)
  rcases Nat.lt_or_eq_of_le h with h | h
  · omega
  · subst h; omega

/-- Membership of `d` in the window of `k` months starting at `s`: `s ≤ d < addMonths s k`. -/
def inMonthWindow (s : Date) (k : Nat) (d : Date) : Bool :=
  s.key ≤ d.key && d.key < (addMonths s k).key

theorem inMonthWindow_mono (s d : Date) {k k' : Nat} (h : k ≤ k') :
    inMonthWindow s k d = true → inMonthWindow s k' d = true := by
  have := addMonths_key_mono s h
  unfold inMonthWindow
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Date of publication of Lei 1/2026 (title of the act in the DB: "Série I de 2026-01-06"). -/
def lei1_2026_published : Date := ⟨2026, 1, 6⟩

/-- Source: Lei 1/2026 [decreto] art. 5 (vigor 1900-01-01). Lei 1/2026 enters into force the day after publication. -/
def lei1_2026_inForce : Date := lei1_2026_published.addDays 1

example : lei1_2026_inForce = ⟨2026, 1, 7⟩ := by decide +kernel

/-- Date of publication of DL 98-A/2025 (title in the DB: "Série I de 2025-08-24"). -/
def dl98A_published : Date := ⟨2025, 8, 24⟩

/-! ## Art. 4 — family support -/

/-- Kinds of family support listed in art. 4 n.º 2 (non-exhaustive: "designadamente"). -/
inductive FamilySupport
  | immediateOneOff      -- a) families that lost their income sources
  | monthlyPensionTopUp  -- b) pensioners who lost complementary income
  | otherExceptional     -- c) proven economic need
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 4 n.º 2 (vigor 2026-01-07). Who each listed support is targeted at. -/
def familySupportTarget (lostIncomeSources isPensioner lostComplementaryIncome provenNeed : Bool) :
    FamilySupport → Bool
  | .immediateOneOff => lostIncomeSources
  | .monthlyPensionTopUp => isPensioner && lostComplementaryIncome
  | .otherExceptional => provenNeed

/-- Source: DL 98-A/2025 [corpo] art. 4 n.º 4 (vigor 2026-01-07). Duration in months: at least one year, extended
by the period found necessary after evaluation of the beneficiary's situation. -/
def familySupportMonths (evaluatedNeed : Bool) (extraMonthsNeeded : Nat) : Nat :=
  12 + (if evaluatedNeed then extraMonthsNeeded else 0)

/-! ## Art. 6 — social-security contribution exemption -/

/-- Source: DL 98-A/2025 [corpo] art. 6 a) (vigor 1900-01-01). Total exemption: up to 6 months, extendable after
evaluation up to an equal period, for firms, cooperatives and self-employed directly affected; not cumulable
with other extraordinary measures with the same purpose. Returns the maximum months of exemption. -/
def totalExemptionMaxMonths (directlyAffected otherSameMeasure extensionEvaluated : Bool) : Nat :=
  if !directlyAffected || otherSameMeasure then 0
  else 6 + (if extensionEvaluated then 6 else 0)

theorem totalExemption_le_12 (a o e : Bool) : totalExemptionMaxMonths a o e ≤ 12 := by
  cases a <;> cases o <;> cases e <;> decide

/-- Source: DL 98-A/2025 [corpo] art. 6 b) (vigor 1900-01-01). Employer contributions due (10⁻⁵ cent) when a firm or
cooperative hires a worker unemployed directly because of the fires: 50 % exemption for one year (months 0..11
of the contract), unless another measure with the same purpose is already applied. -/
def employerContributionDue (contribution : Cents) (hiredFireUnemployed otherSameMeasure : Bool)
    (monthOfContract : Nat) : Int :=
  if hiredFireUnemployed && !otherSameMeasure && monthOfContract < 12 then contribution * 50000
  else contribution * 100000

/-! ## Art. 10 and 11 — extraordinary financial incentives -/

/-- Source: DL 98-A/2025 [corpo] art. 10 n.º 2 (vigor 2026-01-07). Monthly ceiling per worker: normal gross pay
minus the social-security contribution, capped at twice the RMMG, plus food and transport support. -/
def jobKeepingCap (grossPay ssContribution rmmg food transport : Cents) : Cents :=
  min (grossPay - ssContribution) (2 * rmmg) + food + transport

/-- Source: DL 98-A/2025 [corpo] art. 10 n.º 1 (vigor 2026-01-07). Incentive granted for three months, extendable
after IEFP evaluation, to firms/cooperatives that show the need to keep jobs threatened by the fires.
Source: DL 98-A/2025 [corpo] art. 10 n.º 4 (vigor 2026-01-07). Failure to pay all wages on time suspends it at once. -/
def jobKeepingActive (needShown iefpExtension wagesPaidOnTime : Bool) (month extensionMonths : Nat) : Bool :=
  needShown && wagesPaidOnTime && decide (month < 3 + (if iefpExtension then extensionMonths else 0))

/-- Source: DL 98-A/2025 [corpo] art. 10 n.º 3 (vigor 2026-01-07). The incentive does not suspend the employment
contract, except in a business crisis as defined in art. 14. -/
def contractSuspended (businessCrisis : Bool) : Bool := businessCrisis

/-- Source: DL 98-A/2025 [corpo] art. 11 (vigor 1900-01-01). Incentive for self-employed whose income was directly
affected: up to three months, extendable after IEFP evaluation. -/
def selfEmployedIncentiveActive (incomeDirectlyAffected iefpExtension : Bool) (month extensionMonths : Nat) : Bool :=
  incomeDirectlyAffected && decide (month < 3 + (if iefpExtension then extensionMonths else 0))

/-! ## Art. 15-A, 29-A, 32 — windows counted from the start of the RCM period -/

/-- Source: DL 98-A/2025 [corpo] art. 15-A n.º 1 (vigor 1900-01-01). VAT exemption of free transfers of animal feed
to agricultural producers resident or domiciled in the covered zones, within six months of the start of the RCM
period. Source: DL 98-A/2025 [corpo] art. 15-A n.º 2 (vigor 1900-01-01). The deduction right under CIVA art. 20 is
kept (returned as the second component). -/
def vatExempt (rcmStart supplyDate : Date) (freeOfCharge animalFeed recipientFarmer residentInZone : Bool) :
    Bool × Bool :=
  (freeOfCharge && animalFeed && recipientFarmer && residentInZone && inMonthWindow rcmStart 6 supplyDate, true)

/-- Source: DL 98-A/2025 [corpo] art. 29-A n.º 1 (vigor 1900-01-01). Aid and contracts between municipalities and CCDR
for these supports are exempt from the authorisation of Lei 73/2013 art. 22 n.º 5.
Source: DL 98-A/2025 [corpo] art. 29-A n.º 2 (vigor 1900-01-01). Only during three months from the start of the RCM
period. -/
def authorisationWaived (rcmStart actDate : Date) (municipalityCcdrForTheseSupports : Bool) : Bool :=
  municipalityCcdrForTheseSupports && inMonthWindow rcmStart 3 actDate

/-- Source: DL 98-A/2025 [corpo] art. 32 (vigor 1900-01-01). Applications for any support of the act may be filed
during eight months from the start of the RCM period. -/
def applicationOpen (rcmStart filingDate : Date) : Bool := inMonthWindow rcmStart 8 filingDate

/-- The three windows are nested: the municipal-authorisation waiver (3 m) lies inside the VAT window (6 m), which
lies inside the application window (8 m). -/
theorem windows_nested (s d : Date) :
    (authorisationWaived s d true = true → (vatExempt s d true true true true).1 = true) ∧
    ((vatExempt s d true true true true).1 = true → applicationOpen s d = true) := by
  unfold authorisationWaived vatExempt applicationOpen
  simp only [Bool.true_and]
  exact ⟨inMonthWindow_mono s d (by decide), inMonthWindow_mono s d (by decide)⟩

/-! ## Art. 16 — overtime in the fire context -/

/-- Source: DL 98-A/2025 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Overtime of public-administration workers, and of
private workers in DECIR, in the context of the fires, counts as force majeure and is not subject to the legal
overtime limits. Source: DL 98-A/2025 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Only during the RCM period and the
15 days that follow. -/
def overtimeLimitsLifted (publicAdmin privateInDecir fireContext : Bool) (rcmStart rcmEnd workDate : Date) : Bool :=
  (publicAdmin || privateInDecir) && fireContext &&
    decide (rcmStart.key ≤ workDate.key) && decide (workDate.key ≤ (rcmEnd.addDays 15).key)

/-! ## Art. 17 — housing -/

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 7 a) (vigor 2026-01-07). 100 % co-financing up to € 250 000. -/
def fullRateCeiling : Cents := 25000000

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 7 b) (vigor 2026-01-07). Co-financing (10⁻⁵ cent) of the assessed
cost: 100 % up to € 250 000 (n.º 7 a)) and 85 % of the excess (n.º 7 b)). -/
def housingCofinancing (cost : Cents) : Int :=
  if cost ≤ fullRateCeiling then cost * 100000
  else fullRateCeiling * 100000 + (cost - fullRateCeiling) * 85000

theorem housingCofinancing_mono (c c' : Cents) (h : c ≤ c') :
    housingCofinancing c ≤ housingCofinancing c' := by
  unfold housingCofinancing fullRateCeiling; unfold Cents at *; split <;> split <;> omega

/-- Between 85 % and 100 % of the cost, for any non-negative cost. -/
theorem housingCofinancing_bounds (c : Cents) (h : 0 ≤ c) :
    c * 85000 ≤ housingCofinancing c ∧ housingCofinancing c ≤ c * 100000 := by
  unfold housingCofinancing fullRateCeiling; unfold Cents at *; split <;> omega

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 7 c) (vigor 2026-01-07). Monthly rent support (cents): 100 % of the
difference between the rent to co-finance, capped at the municipal median of the previous quarter, and the rent
paid in the month before the fires. -/
def rentSupport (rentBefore newRent municipalMedian : Cents) : Cents :=
  max 0 (min newRent municipalMedian - rentBefore)

/-- Payment tranches of n.º 8. -/
inductive Tranche | onContract | onReceipts | onCompletion
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 8 (vigor 2026-01-07). Share of the n.º 7 a)/b) amount paid in each
tranche: 50 % on contract, 40 % on receipts above the first tranche, 10 % on completion. -/
def trancheRate : Tranche → Rate
  | .onContract => 50000
  | .onReceipts => 40000
  | .onCompletion => 10000

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 8 b) (vigor 2026-01-07). The second tranche needs receipts for
expenses exceeding the first tranche. Source: DL 98-A/2025 [corpo] art. 17 n.º 8 c) (vigor 2026-01-07). The last
needs the joint CCDR/municipality report and proof of registration of the property to the beneficiary.
Source: DL 98-A/2025 [corpo] art. 17 n.º 13 (vigor 2026-01-07). The last also needs a valid fire-insurance policy. -/
def trancheReleasable (amount receiptsTotal : Int) (jointReport registered fireInsurance : Bool) : Tranche → Bool
  | .onContract => true
  | .onReceipts => decide (receiptsTotal * 100000 > amount * trancheRate .onContract)
  | .onCompletion => jointReport && registered && fireInsurance

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 12 (vigor 2026-01-07). The assessed equipment value (furniture,
appliances, utensils; n.º 11) is added to the co-financing. -/
def housingWithEquipment (cost equipment : Cents) : Int := housingCofinancing cost + equipment * 100000

/-- Routes for the main dwelling (n.os 2, 3, 14). -/
inductive HousingRoute | rebuildInPlace | relocation | none
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 2 (vigor 2026-01-07). Supports cover dwellings that are legalised or
can be legalised. Source: DL 98-A/2025 [corpo] art. 17 n.º 3 (vigor 2026-01-07). Non-legalisable dwellings get the
relocation support. Source: DL 98-A/2025 [corpo] art. 17 n.º 14 (vigor 2026-01-07). So does any dwelling whose
rebuilding in place is not viable. -/
def housingRoute (mainDwelling legalisable rebuildViable : Bool) : HousingRoute :=
  if !mainDwelling then .none
  else if legalisable && rebuildViable then .rebuildInPlace
  else .relocation

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 15 (vigor 2026-01-07). In the relocation case, damaged dwellings that
breach planning rules and cannot be legalised are demolished by the municipality at the programme's cost. -/
def mustDemolish (route : HousingRoute) (breachesPlanning legalisable : Bool) : Bool :=
  route == .relocation && breachesPlanning && !legalisable

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 14 (vigor 2026-01-07). Relocation support "de montante igual aos referidos
nas alíneas a) e b) do n.º 8", read literally: tranches a) + b) of the co-financing amount (10⁻¹⁰ cent units). -/
def relocationLiteral (cofinancing : Int) : Int :=
  cofinancing * trancheRate .onContract + cofinancing * trancheRate .onReceipts

/-- The same support under the other reading of n.º 14 (n.º 7 a) and b)): the whole co-financing,
same units. -/
def relocationIntended (cofinancing : Int) : Int := cofinancing * 100000

/-- Finding, if n.º 14 is taken to the letter: it then gives only 90 % of the co-financing of the
rebuilding route. Under n.º 7 a) and b) it gives all of it. -/
theorem relocation_literal_lt_intended (c : Int) (h : 0 < c) :
    relocationLiteral c < relocationIntended c ∧ relocationLiteral c = c * 90000 := by
  simp only [relocationLiteral, relocationIntended, trancheRate]; constructor <;> omega

/-- Readings of the n.º 16 cross-reference: `.literal` follows the citation as printed and is kept
only for comparison; `.corrected` is the cap that «comparticipação mensal» identifies. -/
inductive Reading | literal | corrected
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 16 (vigor 2026-01-07). Maximum duration (months) of the monthly rent
co-financing of n.º 7 c). The five-year cap cites "alínea c) do n.º 8" (the final 10 % tranche,
`none` here); "comparticipação mensal" identifies n.º 7 c), and the cap is 60 months. -/
def rentMaxMonths : Reading → Option Nat
  | .literal => none
  | .corrected => some 60

/-- The five-year cap exists only under `.corrected`; `.literal` is there only for comparison. -/
theorem rent_cap_only_under_corrected_reading :
    rentMaxMonths .literal = none ∧ rentMaxMonths .corrected = some 60 := ⟨rfl, rfl⟩

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 6 (vigor 2026-01-07). Works/acquisition/lease must be done within two years
of notification of the CCDR approval, unless the delay is not attributable to the beneficiary. -/
def worksOnTime (approvalNotified done : Date) (notAttributable : Bool) : Bool :=
  notAttributable || decide (done.key ≤ (addMonths approvalNotified 24).key)

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 9 (vigor 2026-01-07). Enlargement of up to 10 % of the floor area and of
the façade height, when the project shows it is needed for safety, health, thermal efficiency or accessibility. -/
def enlargementAllowed (needShown : Bool) (oldArea newArea oldHeight newHeight : Nat) : Bool :=
  needShown && decide (100 * newArea ≤ 110 * oldArea) && decide (100 * newHeight ≤ 110 * oldHeight)

/-- Source: DL 98-A/2025 [corpo] art. 17 n.º 18 (vigor 2026-01-07). Second homes (victims with effective ties to the
place): support of at least 50 % of the cost, up to € 100 000, the rest by a state-guaranteed credit line at at most
3 % interest. Natural reading: minimum support = min(50 % of cost, € 100 000). -/
def secondHomeMinSupport (cost : Cents) : Cents := min ((cost + 1) / 2) 10000000

/-- Maximum interest on the credit line for the rest (n.º 18): 3 %. -/
def secondHomeMaxInterest : Rate := 3000

/-- Conjunctive reading of n.º 18 (support ≥ 50 % of cost and ≤ € 100 000). -/
def secondHomeValidConj (effectiveTie : Bool) (cost support : Cents) : Bool :=
  effectiveTie && decide (cost ≤ 2 * support) && decide (support ≤ 10000000)

/-- Read conjunctively, no support amount satisfies both bounds above € 200 000 (note: the ceiling prevails). -/
theorem secondHome_conjunctive_empty (cost s : Cents) (h : 20000000 < cost) :
    secondHomeValidConj true cost s = false := by
  unfold secondHomeValidConj; unfold Cents at *
  by_cases h1 : cost ≤ 2 * s
  · have : ¬ s ≤ 10000000 := by omega
    simp [h1, this]
  · simp [h1]

/-! ## Art. 19 — maximum non-repayable support -/

/-- Insurance situation of the victim. -/
inductive Insurance
  | none (legallyRequired : Bool)
  | insured (indemnity : Cents)

/-- Source: DL 98-A/2025 [corpo] art. 19 n.º 1 (vigor 1900-01-01). No insurance (not legally required): 25 % of loss.
Source: DL 98-A/2025 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Insured: 50 % of (loss − indemnity), not above the
indemnity. Source: DL 98-A/2025 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Indemnity below 25 % of the loss: n.º 1
applies. Source: DL 98-A/2025 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Legally required insurance not taken out: no
support. Result in 10⁻⁵ cent. -/
def maxSupport (loss : Cents) : Insurance → Int
  | .none true => 0
  | .none false => loss * 25000
  | .insured i =>
      if i * 100000 < loss * 25000 then loss * 25000
      else min ((loss - i) * 50000) (i * 100000)

/-- Indemnity plus maximum support never exceeds the loss. -/
theorem art19_no_overcompensation (loss i : Cents) (h1 : i ≤ loss) :
    i * 100000 + maxSupport loss (.insured i) ≤ loss * 100000 := by
  simp only [maxSupport]; unfold Cents at *; split <;> omega

/-- An insured victim never ends up with less than an uninsured one (thanks to n.º 3). -/
theorem insured_never_worse (loss i : Cents) (h0 : 0 ≤ i) (h1 : i ≤ loss) :
    maxSupport loss (.none false) ≤ i * 100000 + maxSupport loss (.insured i) := by
  simp only [maxSupport]; unfold Cents at *; split <;> omega

/-- The n.º 3 switch has no cliff: at an indemnity of exactly 25 % of the loss both formulas give 25 %. -/
theorem art19_switch_continuous (q : Cents) (h : 0 ≤ q) :
    maxSupport (4 * q) (.insured q) = (4 * q) * 25000 := by
  simp only [maxSupport]; unfold Cents at *
  have : ¬ q * 100000 < 4 * q * 25000 := by omega
  rw [if_neg this]; omega

/-! ## Art. 20 — restoring agricultural production -/

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 2 (vigor 2026-01-07). Applications open within 15 days of publication of
Lei 1/2026 (2026-01-06). -/
def agriCallDeadline : Date := lei1_2026_published.addDays 15

example : agriCallDeadline = ⟨2026, 1, 21⟩ := by decide +kernel

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 2 (vigor 2026-01-07). Applications are analysed within 15 days of
submission. -/
def agriAnalysisDeadline (submitted : Date) : Date := submitted.addDays 15

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 3 (vigor 2026-01-07). Final contracts are made available within three
days of the beneficiary accepting the decision. -/
def agriContractDeadline (accepted : Date) : Date := accepted.addDays 3

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 4 (vigor 2026-01-07). 30 % of the support is paid by bank transfer
within 15 days of signature. -/
def agriAdvanceDeadline (signed : Date) : Date := signed.addDays 15

/-- Supporting document required for the next payment. -/
inductive PaymentDoc | invoice | receipt
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 4 (vigor 2026-01-07). After the 30 % advance, payments follow invoices
until 85 % of the total; from then on the remaining expenses are paid against receipts. -/
def agriAdvance (total : Cents) : Int := total * 30000

/-- Source: DL 98-A/2025 [corpo] art. 20 n.º 4 (vigor 2026-01-07). Document required given the amount already paid. -/
def agriNextDoc (total paidSoFar : Cents) : PaymentDoc :=
  if paidSoFar * 100000 < total * 85000 then .invoice else .receipt

/-! ## Art. 22 — exceptional support to farmers -/

/-- Eligible damage categories (n.º 2). -/
inductive FarmDamage | animals | annualCrops | perennialPlantings | machinery | equipment | supportSpaces | other
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 22 n.º 2 (vigor 2026-01-07). Animals, annual crops, perennial plantings,
machines, equipment and support spaces for farming. -/
def farmDamageEligible : FarmDamage → Bool
  | .other => false
  | _ => true

/-- Source: DL 98-A/2025 [corpo] art. 22 n.º 1 (vigor 2026-01-07). One-off support for losses, even undocumented, up to
€ 15 000, after joint inspection by municipal and CCDR technicians. Source: DL 98-A/2025 [corpo] art. 22 n.º 4 (vigor
2026-01-07). Minimum eligible expense € 100. -/
def farmerSupport (jointInspection : Bool) (kind : FarmDamage) (eligibleLoss : Cents) : Cents :=
  if jointInspection && farmDamageEligible kind && decide (10000 ≤ eligibleLoss) then min eligibleLoss 1500000 else 0

/-- Cliff at the € 100 minimum: € 99,99 of losses gives nothing, € 100 gives € 100. -/
theorem farmerSupport_cliff (k : FarmDamage) (hk : farmDamageEligible k = true) :
    (∀ l, l < 10000 → farmerSupport true k l = 0) ∧ farmerSupport true k 10000 = 10000 := by
  unfold farmerSupport
  refine ⟨fun l hl => ?_, ?_⟩
  · have : ¬ (10000 ≤ l) := by unfold Cents at *; omega
    simp [hk, this]
  · simp [hk]; decide

/-! ## Art. 26 — ecosystems and forest -/

/-- Source: DL 98-A/2025 [corpo] art. 26 n.º 4 (vigor 2026-01-07). Hunting-zone managers whose territory was hit are
exempt from the annual fees of the fire year and of the following year. -/
def huntingFeeExempt (territoryAffected : Bool) (fireYear feeYear : Nat) : Bool :=
  territoryAffected && (feeYear == fireYear || feeYear == fireYear + 1)

/-- Source: DL 98-A/2025 [corpo] art. 26 n.º 7 (vigor 2026-01-07). Baldios may improve on the art. 2 n.º 2 estimate and
get the corresponding support up to 200 % of it. -/
def baldioSupportCap (estimate improvedCost : Cents) : Cents := min improvedCost (2 * estimate)

/-- Source: DL 98-A/2025 [corpo] art. 26 n.º 8 (vigor 2026-01-07). Specific reforestation calls are opened in 2026. -/
def reforestationCallYear : Nat := 2026

/-! ## Art. 26-B — forest sapper teams -/

/-- Source: DL 98-A/2025 [corpo] art. 26-B n.º 1 (vigor 1900-01-01). The Government presents to Parliament the needs
assessment and the sapper-team plan within 30 days of the entry into force of Lei 1/2026. -/
def sapperPlanDeadline : Date := lei1_2026_inForce.addDays 30

example : sapperPlanDeadline = ⟨2026, 2, 6⟩ := by decide +kernel

/-- Source: DL 98-A/2025 [corpo] art. 26-B n.º 1 (vigor 1900-01-01). The plan must cover the shortfalls within one
year (counted here from the presentation of the plan, a reading). -/
def sapperShortfallDeadline (planPresented : Date) : Date := addMonths planPresented 12

/-! ## Art. 28 — municipal infrastructure -/

/-- Source: DL 98-A/2025 [corpo] art. 28 n.º 1 (vigor 2026-01-07). The Fundo de Emergência Municipal call opens within
five days of publication of the RCM. -/
def femCallDeadline (rcmPublished : Date) : Date := rcmPublished.addDays 5

/-- Source: DL 98-A/2025 [corpo] art. 28 n.º 2 (vigor 2026-01-07). Central-administration share may reach 100 % of the
total costs (the DL 384/87 art. 6 n.º 3 limit does not apply). -/
def femShareValid (share : Rate) : Bool := decide (0 ≤ share) && decide (share ≤ 100000)

/-! ## Art. 37 — invited entities -/

/-- Source: DL 98-A/2025 [corpo] art. 37 n.º 1 (vigor 1900-01-01). CCP art. 113 n.os 2-5 limits do not apply.
Source: DL 98-A/2025 [corpo] art. 37 n.º 2 (vigor 1900-01-01). For public-works direct awards: at most 5 direct
awards per contractor per contracting entity, each covering at most 20 dwellings. -/
def directAwardsAllowed (isPublicWorks : Bool) (dwellingsPerAward : List Nat) : Bool :=
  !isPublicWorks || (decide (dwellingsPerAward.length ≤ 5) && dwellingsPerAward.all (· ≤ 20))

theorem sum_le_20_mul (l : List Nat) (h : ∀ x ∈ l, x ≤ 20) : l.sum ≤ 20 * l.length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    have ha : a ≤ 20 := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons, List.length_cons]; omega

/-- One contracting entity can award at most 100 dwellings by direct award to the same contractor. -/
theorem directAwards_max_100 (l : List Nat) (h : directAwardsAllowed true l = true) : l.sum ≤ 100 := by
  unfold directAwardsAllowed at h
  simp only [Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  have := sum_le_20_mul l (fun x hx => by simpa using h.2 x hx)
  omega

/-! ## Art. 38, 39 — exceptional expense and administrative authorisation -/

/-- Tacit approval: `days` days after `presented`, unless refused within that period. -/
def tacitApproval (days : Nat) (presented today : Date) (refusedOn : Option Date) : Bool :=
  let limit := presented.addDays days
  decide (limit.key ≤ today.key) &&
    match refusedOn with
    | some r => decide (limit.key < r.key)
    | none => true

/-- Source: DL 98-A/2025 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Multi-year expenses are tacitly approved once the
charge-extension portaria is presented to the Finance Ministry and no refusal is issued within 10 days. -/
def multiYearApproved (presented today : Date) (refusedOn : Option Date) : Bool :=
  tacitApproval 10 presented today refusedOn

/-- Budget groupings relevant to art. 38 n.os 2-3. -/
inductive Grouping | g01Personnel | g02 | otherEffective
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Reinforcements of grouping 02 against other
effective expense are authorised by the sectoral minister. Source: DL 98-A/2025 [corpo] art. 38 n.º 3 (vigor
1900-01-01). Not when the counterpart is grouping 01 (personnel). -/
def sectoralCanAuthorise (reinforced counterpart : Grouping) : Bool :=
  reinforced == .g02 && counterpart != .g01Personnel && counterpart != .g02

/-- Source: DL 98-A/2025 [corpo] art. 38 n.º 4 (vigor 1900-01-01). In duly justified cases, release of cativated funds
is tacitly approved 10 days after the request. -/
def releaseApproved (justified : Bool) (requested today : Date) : Bool :=
  justified && decide ((requested.addDays 10).key ≤ today.key)

/-- Source: DL 98-A/2025 [corpo] art. 38 n.º 5 (vigor 1900-01-01). Amounts under the exceptional expense regime are at
most € 5 000 000 per ministry. -/
def expenseRegimeWithinCap (totalForMinistry : Cents) : Bool := decide (totalForMinistry ≤ 500000000)

/-- Source: DL 98-A/2025 [corpo] art. 39 n.º 1 a) (vigor 1900-01-01). The decision to contract studies, opinions,
projects, consultancy or specialised work belongs to the sectoral minister (`true` = sectoral minister competent). -/
def sectoralDecidesContract (isStudyOrConsultancy : Bool) : Bool := isStudyOrConsultancy

/-- Source: DL 98-A/2025 [corpo] art. 39 n.º 1 b) (vigor 1900-01-01). Opinions needed for the decision to contract are
tacitly given 10 days after receipt, absent opposition. -/
def opinionTacit (received today : Date) (opposedOn : Option Date) : Bool :=
  tacitApproval 10 received today opposedOn

/-- Source: DL 98-A/2025 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Amounts under the exceptional administrative
authorisation regime are at most € 5 000 000 per ministry. -/
def adminRegimeWithinCap (totalForMinistry : Cents) : Bool := decide (totalForMinistry ≤ 500000000)

/-! ## Art. 43 — regulations -/

/-- Government areas responsible for regulating each support. -/
inductive Area | health | labourSS | labourSSWithFinance | economy | agriculture | environment | localAdmin
  deriving DecidableEq, Repr

/-- Source: DL 98-A/2025 [corpo] art. 43 (vigor 1900-01-01). Regulations are due within 5 days of publication of the
DL (2025-08-24). -/
def regulationDeadline : Date := dl98A_published.addDays 5

example : regulationDeadline = ⟨2025, 8, 29⟩ := by decide +kernel

/-- Source: DL 98-A/2025 [corpo] art. 43 a)-f) (vigor 1900-01-01). Area(s) regulating the support of each article
(art. 3 is n.º 5, art. 10 is n.º 2; art. 26 is shared within each area's competence). -/
def regulatingAreas : Nat → List Area
  | 3 => [.health]
  | 4 | 6 | 7 | 9 | 10 => [.labourSS]
  | 11 => [.labourSSWithFinance]
  | 18 => [.economy]
  | 5 | 21 => [.agriculture]
  | 26 => [.agriculture, .environment]
  | 28 => [.localAdmin]
  | _ => []

end Law.Acts.DL_98_A_2025.P007
