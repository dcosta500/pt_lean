import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1946: Portaria 300-A/2018 (credit lines), Portaria 63-A/2023 (control and certification bodies for
# ecological schemes), Portaria 322-A/2024 (Circula PT fare discount), Portaria 431/2026 (Douro non-harvest support),
# DLR 21/2009/M (destination of labour coimas, Madeira), DLR 3/2014/A (SOREFIL, Azores)

## Articles formalized
* Portaria 300-A/2018 art. 9 (4-year maximum term from the contract; first instalment at most 2 years after first
  use; quarterly / half-yearly / yearly equal instalments after the first repayment).
* Portaria 63-A/2023 arts. 3 (definitions e) and f): biodiverse permanent pasture = permanent pasture without
  shrub predominance with ≥ 6 species and ≥ 25 % legumes; permanent pasture = ≥ 5 years, outside rotation, dispersed
  shrubs > 50 cm on at most 50 % of the subparcel), 6 (30 April and 31 July reporting deadlines; 10 business days to
  notify changes; 30 business days for the decision on a new control plan; grounds for revocation/suspension;
  mandatory suspension while accreditation is suspended), 9 (certificate valid at most 5 years; change of OC restarts
  the 5-year cycle; withdrawal on breach), 10 (first year controls; then 4 years with ≥ 25 % in-situ sample and every
  farm controlled at least once in the 4 years).
* Portaria 322-A/2024 arts. 2 (reference ticket: intermodal titles exclude monomodal; senior titles for eligible
  seniors; Passe Ferroviário Verde excluded), 3 (escalão A 50 %, escalão B 25 %), 4 (eligibility; the household
  equivalent-income formula of n.os 3-4; validity 12 months / 6 months / 5 years), 7 (documents required; ≥ 60 %
  incapacity only a) and e); declarations at most 4 months old; access barred when income cannot be determined for
  reasons imputable to the applicant), 10 (monthly reporting by the 15th of the following month; 5-year record;
  forecast by 30 June, forwarded within 10 days), 11 (monthly payment chain: last day of the month, 20 days, 30 days,
  5 days; CP paid under its contract), 13 (impact evaluation one year after entry into force).
* Portaria 431/2026 arts. 3 (global allocation 12 000 000 €), 7 (15-day application window), 8 (1125 €/ha × non-harvest
  coefficient; substitution of the reference productivity), 10 (decision within 8 days of the end of the window;
  amount confirmed or reduced after control), 11 (obligation windows; 2-year document retention), 17 (de minimis
  ceiling 50 000 € over three years).
* DLR 21/2009/M art. 10 (half to the Region; remainder to the FAT for SHST coimas, otherwise 35 % CSSM + 15 % Region
  budget; quarterly transfer).
* DLR 3/2014/A arts. 4 (up to 50 % non-repayable), 8 (application deadline set by despacho until 31 January),
  9 (exclusion grounds; 10 business days to answer), 10 (30-day deliberation of the commission).

Triaged: DLR 1/2005/A art. 25 (organisational).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; the last day is X + N calendar days. Months and
  years are added on the calendar with the day clamped (`addMonths`). Business-day periods take the calendar as an
  input `isBD`; an act is in time if fewer than N business days strictly separate it from the event.
* Money in cents, rates in milli-percent (`Law.Common`). Exact values are kept; the texts never say how to round.
* Portaria 322-A/2024 art. 4: n.º 4's formula is encoded cleared of denominators,
  `40 · R ≤ 168 · IAS · (4·p + d)` (equivalent to `R / (14 (p + 0,25 d)) ≤ 1,2 IAS`); an empty household
  (p = d = 0) is not eligible through c). When a person meets both escalões, escalão A is given (more favourable);
  the text does not say so. IAS is a parameter. Entry into force 2024-12-11 (art. 15: day after publication on
  2024-12-10, read from the DB).
* Portaria 63-A/2023 art. 6 n.º 4: «a contar do prazo mencionado no número anterior» is read as counted from the end
  of the 10-business-day period of n.º 3, so the decision is due by the 40th business day after the change.
* Portaria 431/2026 art. 8: the non-harvest coefficient and the reference productivity are defined outside this
  article and are parameters. Area is in m² (1 ha = 10 000 m²); the coefficient in milli-percent.
* DLR 21/2009/M art. 10 n.º 1 b): the 35 % and 15 % are read as shares of the total coima (together they make the
  remaining half). Read as shares of the remainder they would leave 25 % of the coima undistributed
  (`dlr21_remainder_reading_leaves_gap`), so that reading is rejected.
* Judgement facts («devidamente», «adequadas e atempadas», «quando se justifique», «situação regularizada»,
  «adequadamente») are `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

* The fixed dates for an act (Portaria 63-A/2023 art. 6 n.º 2; Portaria 322-A/2024 art. 10 n.os 3 c)
  and 4 and art. 11 n.º 2; DLR 3/2014/A art. 8 n.º 1) pass from a Sunday or holiday to the next
  working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not move
  them. The periods that follow a passed date (art. 10 n.º 3 c), art. 11 n.os 3 and 5) count from
  it, and their ends pass too. The other reading, that the named day is the last one even then and
  the periods count from it, is not followed. Regional and municipal holidays are not in the
  calendar, and the other periods are not moved.

## Findings
None.

## Notes (not findings)
* Portaria 300-A/2018 art. 9 n.º 1 allows the first instalment up to 2 years after first use but speaks of «um ano de
  carência de capital»; the model encodes both limits literally (first instalment ≤ first use + 2 years; any capital
  repayment from first use + 1 year at the latest is not imposed, the grace is a permission). If first use is more
  than 2 years after the contract, the 4-year term is the binding limit (`loan_term_binds_late_use`).
* Portaria 322-A/2024 art. 4 n.º 5 gives 6 months to «casos previstos na alínea b) do n.º 2»; a person who is in
  b) and also in a) or c) is not addressed; the model gives 6 months only when b) is the sole B ground.
* Portaria 431/2026 art. 8 vs art. 17: at a coefficient of 100 %, the support of art. 8 alone reaches the de minimis
  ceiling at 44,44 ha (`deminimis_area_cliff`); larger farms need the coefficient below 100 % or are capped by art. 17.
* DLR 21/2009/M: in the non-SHST case the Region receives 65 % in total (50 % + 15 % budget).
* Portaria 63-A/2023 art. 10 n.º 3: four minimum annual samples (⌈n/4⌉) always suffice to cover every farm, so the
  two requirements of b) are compatible (`oc_min_sample_covers`).

## Left out
Pure definitions without a threshold in Portaria 63-A/2023 art. 3 (a-d, g-i); data-protection and format rules of
Portaria 322-A/2024 arts. 7 n.º 3, 10 n.º 5; the AMT supervision of art. 11 n.os 8-9 (no decidable condition).
-/

namespace Law.Acts.Varios.P1946

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` is no later than the last day of a period of `n` days counted from `event` (day of `event` excluded). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Business days strictly between `event` and `act`. -/
def bdStrictlyBetween (isBD : Date → Bool) (event act : Date) : Nat :=
  ((List.range (act.toDays - event.toDays - 1)).filter
    (fun i => isBD (Date.ofDays (event.toDays + i + 1)))).length

/-- `act` is within `n` business days of `event`: on or before the `n`-th business day after it. -/
def withinBD (isBD : Date → Bool) (event act : Date) (n : Nat) : Bool :=
  decide (act.toDays ≤ event.toDays) || decide (bdStrictlyBetween isBD event act < n)

/-- Last day of the month of `t`. -/
def endOfMonth (t : Date) : Date := ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-- First day of the month following `t`. -/
def nextMonthStart (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## Portaria 300-A/2018 art. 9 — credit lines -/

/-- Repayment periodicity allowed after the first repayment. -/
inductive Periodicity | quarterly | halfYearly | yearly
  deriving DecidableEq, Repr

/-- Months between instalments. -/
def Periodicity.months : Periodicity → Nat
  | .quarterly => 3 | .halfYearly => 6 | .yearly => 12

structure Loan where
  contract : Date
  firstUse : Date
  firstInstalment : Date
  finalMaturity : Date
  /-- instalment amounts after the first repayment, in cents -/
  laterInstalments : List Cents

/-- Source: Portaria 300-A/2018 [decreto] art. 9 n.º 1 (vigor 2019-09-25). Term of at most four years from the contract; first instalment at most two years after the first use of the credit. -/
def loanTimingOk (l : Loan) : Bool :=
  decide (l.finalMaturity ≤ addMonths l.contract 48) &&
  decide (l.firstInstalment ≤ addMonths l.firstUse 24)

/-- Source: Portaria 300-A/2018 [decreto] art. 9 n.º 2 (vigor 2019-09-25). After the first repayment, instalments are quarterly, half-yearly or yearly (the periodicity is any of the three) and of equal amount. -/
def laterInstalmentsOk (_p : Periodicity) (xs : List Cents) : Bool :=
  match xs with
  | [] => true
  | x :: rest => rest.all (· == x)

/-- Full art. 9 check. -/
def loanOk (l : Loan) (p : Periodicity) : Bool := loanTimingOk l && laterInstalmentsOk p l.laterInstalments

/-- If the credit is first used more than two years after the contract, the four-year term, not the two-year
first-instalment rule, is what limits the first instalment (it must also precede maturity). -/
theorem loan_term_binds_late_use :
    let l : Loan := ⟨⟨2020, 1, 1⟩, ⟨2023, 6, 1⟩, ⟨2025, 5, 1⟩, ⟨2025, 5, 1⟩, []⟩
    addMonths l.firstUse 24 = ⟨2025, 6, 1⟩ ∧ loanTimingOk l = false := by decide

/-! ## Portaria 63-A/2023 -/

/-- Source: Portaria 63-A/2023 [decreto] art. 3 f) (vigor 1900-01-01). Permanent pasture without shrub predominance: grass/herbaceous forage for ≥ 5 years, outside the rotation, dispersed woody shrubs over 50 cm covering at most 50 % of the subparcel. -/
def permanentPasture (yearsUnderGrass : Nat) (inRotation : Bool) (tallShrubShare : Rate) : Bool :=
  decide (5 ≤ yearsUnderGrass) && !inRotation && decide (tallShrubShare ≤ 50000)

/-- Source: Portaria 63-A/2023 [decreto] art. 3 e) (vigor 1900-01-01). Biodiverse permanent pasture: a permanent pasture (f) with at least six distinct species or varieties and at least 25 % legumes in the vegetation cover. -/
def biodiversePasture (yearsUnderGrass : Nat) (inRotation : Bool) (tallShrubShare : Rate)
    (species : Nat) (legumeShare : Rate) : Bool :=
  permanentPasture yearsUnderGrass inRotation tallShrubShare && decide (6 ≤ species) &&
  decide (25000 ≤ legumeShare)

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 2 a) (vigor 1900-01-01). Annual activity report on the previous year's controls due by 30 April. -/
def ocReportDeadline (year : Nat) : Date := Law.Prazos.passaFim ⟨year, 4, 30⟩

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 2 b) (vigor 1900-01-01). List of contracted farmers as at 30 June due by 31 July of the same year. -/
def ocContractListDeadline (year : Nat) : Date := Law.Prazos.passaFim ⟨year, 7, 31⟩

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Changes to the recognition conditions must be notified within 10 business days, under penalty of revocation or suspension. -/
def ocChangeNotifiedInTime (isBD : Date → Bool) (change notified : Date) : Bool :=
  withinBD isBD change notified 10

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 4 (vigor 1900-01-01). DGADR decides on a new control plan within 30 business days counted from the end of the 10-business-day period of n.º 3, i.e. by the 40th business day after the change. -/
def planDecisionInTime (isBD : Date → Bool) (change decision : Date) : Bool :=
  withinBD isBD change decision 40

structure OcState where
  /-- a) tasks not duly performed -/
  tasksNotDulyPerformed : Bool
  /-- b) notified deficiencies not corrected adequately and in time -/
  deficienciesNotCorrected : Bool
  /-- c) art. 5 n.º 1 requirements not met -/
  art5n1NotMet : Bool
  /-- d) control plan not submitted, or not approved -/
  planNotSubmittedOrApproved : Bool
  /-- n.º 3 notification missed -/
  changeNotNotified : Bool
  accreditationSuspended : Bool

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 5 (vigor 1900-01-01). DGADR may revoke or suspend recognition (totally or partially) on any of grounds a)-d), and (n.º 3) on a missed change notification. -/
def mayRevokeOrSuspend (s : OcState) : Bool :=
  s.tasksNotDulyPerformed || s.deficienciesNotCorrected || s.art5n1NotMet ||
  s.planNotSubmittedOrApproved || s.changeNotNotified

/-- Source: Portaria 63-A/2023 [decreto] art. 6 n.º 6 (vigor 1900-01-01). While the OC's accreditation is suspended, DGADR must suspend recognition. -/
def mustSuspend (s : OcState) : Bool := s.accreditationSuspended

/-- Source: Portaria 63-A/2023 [decreto] art. 9 n.os 1, 3 and 4 (vigor 1900-01-01). A certificate (or renewal) is valid at most five years and cannot run past the end of the five-year cycle, which restarts when the farm changes OC. -/
def certificateValidityOk (cycleStart lastOcChange : Option Date) (issue expiry : Date) : Bool :=
  let start := match lastOcChange with
    | some c => c
    | none => cycleStart.getD issue
  decide (expiry ≤ addMonths issue 60) && decide (expiry ≤ addMonths start 60)

/-- Source: Portaria 63-A/2023 [decreto] art. 9 n.º 5 (vigor 1900-01-01). A breach of an OTE obligation obliges the OC to withdraw the certificate. -/
def mustWithdrawCertificate (oteBreach : Bool) : Bool := oteBreach

/-- Source: Portaria 63-A/2023 [decreto] art. 10 n.º 3 b) (vigor 1900-01-01). In each of the four years after the first, the in-situ sample is at least 25 % of the participating farms. -/
def annualSampleOk (farms inspected : Nat) : Bool := decide (farms ≤ 4 * inspected)

/-- Source: Portaria 63-A/2023 [decreto] art. 10 n.os 2 and 3 (vigor 1900-01-01). Controls by year of adhesion: year 1 administrative and in-situ checks on the farm (as many as needed); years 2-5 administrative check plus the 25 % sample, every farm inspected at least once in years 2-5. `inspectedYears` lists the years in which this farm was inspected in situ. -/
def farmControlPlanOk (inspectedYears : List Nat) (year1Done : Bool) : Bool :=
  year1Done && inspectedYears.any (fun y => 2 ≤ y && y ≤ 5)

/-- Smallest compliant annual sample. -/
def minSample (farms : Nat) : Nat := (farms + 3) / 4

/-- The minimum sample is compliant, and four minimum samples are enough to inspect every farm in the 4 years. -/
theorem oc_min_sample_covers (n : Nat) : annualSampleOk n (minSample n) = true ∧ n ≤ 4 * minSample n := by
  unfold annualSampleOk minSample; constructor
  · simp only [decide_eq_true_eq]; omega
  · omega

/-! ## Portaria 322-A/2024 — Circula PT -/

/-- Source: Portaria 322-A/2024 [corpo] art. 15 (vigor 1900-01-01). Entry into force the day after publication (2024-12-10). -/
def circulaEntryIntoForce : Date := ⟨2024, 12, 11⟩

/-- Kind of public-transport ticket. -/
structure Ticket where
  monthlyOrThirtyDays : Bool
  unlimitedTrips : Bool
  intermodal : Bool
  passeFerroviarioVerde : Bool
  /-- a senior (65+/third age) reduced ticket exists for this trip -/
  seniorVersion : Bool

/-- Source: Portaria 322-A/2024 [corpo] art. 2 n.os 1, 2 b) and 3 (vigor 1900-01-01). Circula PT applies to monthly or 30-day unlimited tickets; where intermodal tickets exist only those qualify; never to the Passe Ferroviário Verde. -/
def ticketCovered (t : Ticket) (intermodalExists : Bool) : Bool :=
  t.monthlyOrThirtyDays && t.unlimitedTrips && !t.passeFerroviarioVerde &&
  (!intermodalExists || t.intermodal)

/-- Source: Portaria 322-A/2024 [corpo] art. 2 n.º 2 a) and c) (vigor 1900-01-01). Reference price: the current price after existing discounts, or the senior reduced price for beneficiaries meeting its requirements. -/
def referencePrice (currentPrice seniorPrice : Cents) (t : Ticket) (meetsSeniorReqs : Bool) : Cents :=
  if t.seniorVersion && meetsSeniorReqs then seniorPrice else currentPrice

inductive Escalao | A | B
  deriving DecidableEq, Repr

/-- Source: Portaria 322-A/2024 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Escalão A: 50 % discount; escalão B: 25 %. -/
def discountRate : Escalao → Rate
  | .A => 50000
  | .B => 25000

/-- Price paid, exact in 10⁻⁵ cent: reference price × (100 % − discount). -/
def circulaPriceScaled (ref : Cents) (e : Escalao) : Int := scaled ref (100000 - discountRate e)

structure Applicant where
  csi : Bool
  rsi : Bool
  incapacity : Rate
  /-- monthly pensions total (cents); `none` if not a retiree/pensioner -/
  pensions : Option Cents
  /-- monthly unemployment-type benefit (cents); `none` if none -/
  unemploymentBenefit : Option Cents
  longTermUnemployed : Bool
  householdGrossAnnual : Cents
  passiveSubjects : Nat
  dependents : Nat
  amimLifelong : Bool

/-- Source: Portaria 322-A/2024 [corpo] art. 4 n.os 3 and 4 (vigor 1900-01-01). Household test: gross annual income / (14 × (passive subjects + 0,25 × dependents)) ≤ 1,2 × IAS, cleared of denominators. -/
def householdTest (ias : Cents) (income : Cents) (p d : Nat) : Bool :=
  decide (0 < 4 * p + d) && decide (40 * income ≤ 168 * ias * (4 * (p : Int) + d))

/-- Source: Portaria 322-A/2024 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Escalão A: CSI or RSI beneficiaries, or incapacity ≥ 60 % (AMIM). -/
def eligibleA (a : Applicant) : Bool := a.csi || a.rsi || decide (60000 ≤ a.incapacity)

/-- Source: Portaria 322-A/2024 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). Unemployment-benefit ground: benefit ≤ 1,2 IAS, or long-term unemployed. -/
def groundB_b (ias : Cents) (a : Applicant) : Bool :=
  (match a.unemploymentBenefit with
   | some v => decide (10 * v ≤ 12 * ias)
   | none => false) || a.longTermUnemployed

/-- Source: Portaria 322-A/2024 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Escalão B: a) pensions ≤ 1,2 IAS; b) unemployment benefit ≤ 1,2 IAS or long-term unemployed; c) household equivalent income ≤ 1,2 IAS. -/
def eligibleB (ias : Cents) (a : Applicant) : Bool :=
  (match a.pensions with
   | some v => decide (10 * v ≤ 12 * ias)
   | none => false) ||
  groundB_b ias a ||
  householdTest ias a.householdGrossAnnual a.passiveSubjects a.dependents

/-- Escalão granted (A preferred when both apply; not stated in the text). -/
def escalao (ias : Cents) (a : Applicant) : Option Escalao :=
  if eligibleA a then some .A else if eligibleB ias a then some .B else none

/-- Source: Portaria 322-A/2024 [corpo] art. 4 n.os 5 and 6 (vigor 1900-01-01). Validity in months: 60 for lifelong AMIM (incapacity ground), 6 when the sole ground is n.º 2 b), otherwise 12; renewal requires proof of continued eligibility. -/
def validityMonths (ias : Cents) (a : Applicant) : Option Nat :=
  match escalao ias a with
  | none => none
  | some .A =>
    if !a.csi && !a.rsi && a.amimLifelong then some 60 else some 12
  | some .B =>
    let onlyB_b := groundB_b ias a &&
      !(match a.pensions with | some v => decide (10 * v ≤ 12 * ias) | none => false) &&
      !householdTest ias a.householdGrossAnnual a.passiveSubjects a.dependents
    if onlyB_b then some 6 else some 12

/-- Adding a dependent never removes household-test eligibility. -/
theorem householdTest_mono_dependents (ias : Cents) (hias : 0 ≤ ias) (r : Cents) (p d : Nat) :
    householdTest ias r p d = true → householdTest ias r p (d + 1) = true := by
  unfold householdTest
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩
  refine ⟨by omega, ?_⟩
  have e : (4 * (p : Int) + ((d + 1 : Nat) : Int)) = (4 * (p : Int) + (d : Int)) + 1 := by push_cast; omega
  rw [e, Int.mul_add, Int.mul_one]
  unfold Cents at *
  omega

/-- Source: Portaria 322-A/2024 [corpo] art. 7 n.os 1 and 2 (vigor 1900-01-01). Documents required: a) ID always; b)-d) when applicable; e) AMIM when applicable; applicants with incapacity ≥ 60 % only a) and e). Returns the list of required alíneas. -/
def requiredDocs (incapacity : Rate) (needsB needsC needsD needsE : Bool) : List Char :=
  if 60000 ≤ incapacity then ['a', 'e']
  else ['a'] ++ (if needsB then ['b'] else []) ++ (if needsC then ['c'] else []) ++
    (if needsD then ['d'] else []) ++ (if needsE then ['e'] else [])

/-- Source: Portaria 322-A/2024 [corpo] art. 7 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Declarations c) and d) must have been issued within
the four months before the application. -/
def declarationFresh (issued applied : Date) : Bool :=
  decide (mesesAntes applied 4 ≤ issued) && decide (issued ≤ applied)

/-- Application of 30 June: a declaration of 28 February serves, and one of the 27th does not. -/
example :
    declarationFresh ⟨2026, 2, 28⟩ ⟨2026, 6, 30⟩ = true ∧
    declarationFresh ⟨2026, 2, 27⟩ ⟨2026, 6, 30⟩ = false := by decide

/-- Source: Portaria 322-A/2024 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Access is barred when income cannot be determined for reasons imputable to the applicant. -/
def accessBarred (incomeUndeterminable imputableToApplicant : Bool) : Bool :=
  incomeUndeterminable && imputableToApplicant

/-- The day art. 10 n.º 4 names for the data of a month: the 15th of the following month. -/
def emitterReportNamedDay (month : Date) : Date :=
  let n := nextMonthStart month
  ⟨n.y, n.m, 15⟩

/-- Source: Portaria 322-A/2024 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Monthly data for a month
are due to the AM/CIM by the 15th day of the following month. -/
def emitterReportDeadline (month : Date) : Date :=
  Law.Prazos.passaFim (emitterReportNamedDay month)

/-- Source: Portaria 322-A/2024 [corpo] art. 10 n.º 3 a) (vigor 1900-01-01). Computer record of monthly sales kept for five years. -/
def recordRetentionUntil (sale : Date) : Date := addMonths sale 60

/-- Source: Portaria 322-A/2024 [corpo] art. 10 n.º 3 c) (vigor 1900-01-01). Forecast of next year's compensation due by 30 June to the art. 6 n.º 1 entities, which forward it to IMT within at most ten days. -/
def forecastDeadlines (year : Nat) : Date × Date :=
  let due := Law.Prazos.passaFim ⟨year, 6, 30⟩
  (due, Law.Prazos.passaFim (due.addDays 10))

/-- Source: Portaria 322-A/2024 [corpo] art. 11 n.os 2, 3 and 5 (vigor 1900-01-01). Payment chain for a month's sales: AM/CIM send to IMT by the last day of the following month; IMT has 20 days; DGTF transfers within 30 days; AM/CIM pay each emitter within 5 days. Returns the latest payment date to an emitter (CP is paid under its contract, n.º 4). -/
def latestEmitterPayment (month : Date) : Date :=
  let sent := Law.Prazos.passaFim (endOfMonth (nextMonthStart month))
  let aggregated := Law.Prazos.passaFim (sent.addDays 20)
  let transferred := Law.Prazos.passaFim (aggregated.addDays 30)
  Law.Prazos.passaFim (transferred.addDays 5)

/-- 15 November 2026, 30 June 2024, 30 April 2028 and 31 January 2027 are Sundays. For January 2026
sales the last day is 27 April: day 25, a Saturday, is a holiday. -/
example : emitterReportDeadline ⟨2026, 10, 1⟩ = ⟨2026, 11, 16⟩ ∧
    forecastDeadlines 2024 = (⟨2024, 7, 1⟩, ⟨2024, 7, 11⟩) ∧
    ocReportDeadline 2028 = ⟨2028, 5, 2⟩ ∧
    latestEmitterPayment ⟨2026, 1, 1⟩ = ⟨2026, 4, 27⟩ := by
  decide +kernel

/-- For January 2025 sales the emitter is paid at the latest on 2025-04-24. -/
theorem circula_january_chain : latestEmitterPayment ⟨2025, 1, 1⟩ = ⟨2025, 4, 24⟩ := by decide +kernel

/-- The day named for the emitter's report comes before the end of the month named for the
AM/CIM. -/
theorem emitter_named_before_am (t : Date) :
    emitterReportNamedDay t < endOfMonth (nextMonthStart t) := by
  unfold emitterReportNamedDay endOfMonth
  generalize nextMonthStart t = n
  have : 28 ≤ Date.daysInMonth n.y n.m := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  show Date.key _ < Date.key _
  simp only [Date.key]
  omega

/-- Source: Portaria 322-A/2024 [corpo] art. 13 (vigor 1900-01-01). IMT and AMT evaluate the impact one year after entry into force. -/
def impactEvaluationDate : Date := addMonths circulaEntryIntoForce 12

/-! ## Portaria 431/2026 — Douro non-harvest support -/

/-- Source: Portaria 431/2026 [corpo] art. 3 (vigor 1900-01-01). Global budget allocation: 12 000 000,00 €. -/
def douroBudget : Cents := 1200000000

/-- Source: Portaria 431/2026 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Proration (rateio) is needed when the amounts determined under art. 8 exceed the global allocation of art. 3. -/
def rateioNeeded (amounts : List Cents) : Bool := decide (douroBudget < amounts.foldl (· + ·) 0)

/-- Source: Portaria 431/2026 [corpo] art. 7 n.os 1 and 2 (vigor 1900-01-01). An application is in time if submitted (submission date = application date) within 15 days counted from the start date fixed in the aviso. -/
def applicationInTime (start submitted : Date) : Bool :=
  decide (start ≤ submitted) && withinDays start submitted 15

/-- Source: Portaria 431/2026 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Failure to deliver requested documents or to answer is ground for non-approval. -/
def nonApprovalGround (requested answered : Bool) : Bool := requested && !answered

/-- Source: Portaria 431/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Non-repayable grant: 1125,00 € per hectare of vineyard × non-harvest coefficient. Exact value in cents × 10⁻⁹ (area in m², coefficient in milli-percent). -/
def douroSupportExact (areaM2 : Nat) (coef : Rate) : Int := 112500 * (areaM2 : Int) * coef

/-- Amount in cents, truncated (rounding not specified by the text). -/
def douroSupportCents (areaM2 : Nat) (coef : Rate) : Cents := douroSupportExact areaM2 coef / 1000000000

/-- Source: Portaria 431/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Growers who started in 2026, or exceeded the RDD maximum yield per hectare in any of the five previous campaigns, use the RDD average productivity of the last five campaigns instead of their reference productivity. -/
def referenceProductivity (startedIn2026 exceededMaxYieldLast5 : Bool) (own rddAvg5 : Nat) : Nat :=
  if startedIn2026 || exceededMaxYieldLast5 then rddAvg5 else own

/-- Source: Portaria 431/2026 [corpo] art. 10 n.os 1 and 3 (vigor 1900-01-01). IVDP decides within eight days after the end of the application period; the amount decided is confirmed or reduced after the on-site control, never increased. -/
def decisionDeadline (start : Date) : Date := Date.addDays (Date.addDays start 15) 8

def finalAmountOk (decided final : Cents) : Bool := decide (0 ≤ final) && decide (final ≤ decided)

/-- Source: Portaria 431/2026 [corpo] art. 11 (vigor 1900-01-01). Obligations: grapes kept on the vines until the on-site control; no harvest or disposal from application until payment; access granted; documents kept two years after payment. -/
def beneficiaryCompliant (applied control payment : Date) (grapesKeptUntil : Date)
    (disposalDate : Option Date) (accessGranted : Bool) (docsKeptUntil : Date) : Bool :=
  decide (control ≤ grapesKeptUntil) &&
  (match disposalDate with
   | none => true
   | some d => decide (d < applied) || decide (payment < d)) &&
  accessGranted && decide (addMonths payment 24 ≤ docsKeptUntil)

/-- Source: Portaria 431/2026 [corpo] art. 17 n.º 2 (vigor 1900-01-01). De minimis: total aid to a single undertaking over three years may not exceed 50 000,00 €. -/
def deMinimisOk (priorThreeYears newAid : Cents) : Bool := decide (priorThreeYears + newAid ≤ 5000000)

/-- At a 100 % coefficient, 44,44 ha of vineyard stay within the de minimis ceiling but 44,45 ha exceed it
(with no other aid in the three years). -/
theorem deminimis_area_cliff :
    deMinimisOk 0 (douroSupportCents 444400 100000) = true ∧
    deMinimisOk 0 (douroSupportCents 444500 100000) = false := by decide

/-- The support is monotone in the area for a non-negative coefficient. -/
theorem douro_support_mono (a b : Nat) (c : Rate) (hc : 0 ≤ c) (h : a ≤ b) :
    douroSupportExact a c ≤ douroSupportExact b c := by
  unfold douroSupportExact
  apply Int.mul_le_mul_of_nonneg_right _ hc
  apply Int.mul_le_mul_of_nonneg_left _ (by decide)
  omega

/-! ## DLR 21/2009/M art. 10 — destination of coimas -/

/-- Shares of a coima instructed by the Inspecção Regional do Trabalho, in milli-percent. -/
structure CoimaSplit where
  region : Rate
  fat : Rate
  cssm : Rate
  regionBudget : Rate
  deriving DecidableEq, Repr

/-- Source: DLR 21/2009/M [corpo] art. 10 n.º 1 (vigor 1900-01-01). Half to the Região Autónoma da Madeira; remainder to the Fundo de Acidentes de Trabalho for SHST coimas, otherwise 35 % to the Centro de Segurança Social da Madeira and 15 % to the regional budget. -/
def coimaSplit (shst : Bool) : CoimaSplit :=
  if shst then ⟨50000, 50000, 0, 0⟩ else ⟨50000, 0, 35000, 15000⟩

/-- Source: DLR 21/2009/M [corpo] art. 10 n.º 2 (vigor 1900-01-01). Transfers are quarterly: the amounts of a quarter are transferred for that quarter (quarter index 1-4 of the month). -/
def transferQuarter (month : Nat) : Nat := (month + 2) / 3

theorem coimaSplit_total (shst : Bool) :
    (coimaSplit shst).region + (coimaSplit shst).fat + (coimaSplit shst).cssm +
      (coimaSplit shst).regionBudget = 100000 := by
  cases shst <;> decide

/-- Reading the 35 % and 15 % as shares of the remaining half would leave a quarter of the coima undistributed. -/
theorem dlr21_remainder_reading_leaves_gap :
    100000 - (50000 + 35 * 50000 / 100 + 15 * 50000 / 100) = (25000 : Int) := by decide

/-! ## DLR 3/2014/A — SOREFIL -/

/-- Source: DLR 3/2014/A [corpo] art. 4 n.º 1 (vigor 2020-04-02). Non-repayable support of up to 50 % of the eligible charges (including, n.º 2, electricity for societies with own seat and regular activity and the conductor's monthly fees). -/
def sorefilSupportOk (eligible support : Cents) : Bool :=
  decide (0 ≤ support) && decide (2 * support ≤ eligible)

/-- Source: DLR 3/2014/A [corpo] art. 4 n.º 2 (vigor 2020-04-02). Electricity costs count only for societies with own seat and regular cultural activity; the conductor's fees only if he works in the applicant society, which has regular cultural activity. -/
def extraExpensesEligible (ownSeat regularActivity conductorWorksThere : Bool) : Bool × Bool :=
  (ownSeat && regularActivity, conductorWorksThere && regularActivity)

/-- Source: DLR 3/2014/A [corpo] art. 8 n.º 1 (vigor 2020-04-02). The despacho setting the yearly application deadline is issued by 31 January. -/
def despachoInTime (year : Nat) (despacho : Date) : Bool :=
  decide (despacho ≤ Law.Prazos.passaFim ⟨year, 1, 31⟩)

/-- 31 January 2027 is a Sunday. -/
example : [⟨2027, 2, 1⟩, ⟨2027, 2, 2⟩].map (despachoInTime 2027) = [true, false] := by
  decide +kernel

structure SorefilApplication where
  late : Bool
  inactiveOrLiquidating : Bool
  notRegularisedWithDRC : Bool
  falseStatements : Bool
  docsIncompleteInTime : Bool
  /-- date of a request to the applicant and of the answer (if any) -/
  request : Option Date
  answer : Option Date
  answerAdequate : Bool
  accessConditionsMet : Bool
  fullyFundedElsewhere : Bool

/-- Source: DLR 3/2014/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Mandatory exclusion on any of grounds a)-h); f) answer missing, inadequate or later than ten business days. -/
def mustExclude (isBD : Date → Bool) (a : SorefilApplication) : Bool :=
  let fFails := match a.request with
    | none => false
    | some r => match a.answer with
      | none => true
      | some ans => !(withinBD isBD r ans 10) || !a.answerAdequate
  a.late || a.inactiveOrLiquidating || a.notRegularisedWithDRC || a.falseStatements ||
  a.docsIncompleteInTime || fFails || !a.accessConditionsMet || a.fullyFundedElsewhere

/-- Source: DLR 3/2014/A [corpo] art. 10 n.º 2 (vigor 1900-01-01). The appraisal commission deliberates within thirty days of the end of the application period. -/
def commissionDeadline (applicationsClose : Date) : Date := Date.addDays applicationsClose 30

end Law.Acts.Varios.P1946
