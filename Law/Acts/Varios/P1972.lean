import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1972: DL 134/2023, DL 80-A/2026, DL 82/2026, DRR 4/2021/M

## Articles formalized
* DL 134/2023 art. 3: annual salary premium (697 € licenciatura, 1500 € mestrado, integrated master split between the
  two), paid for as many years as the study cycle, consecutive or interpolated, only in years with age at most 35 and
  the requirements met; n.os 4-5: not reduced by IRS, contributions or offset against AT / social-security debts.
* DL 80-A/2026 art. 4 (professional diesel: eligible vehicles, weekly 10-cent trigger against the 2-6 March week,
  consumption 1 April - 30 June 2026, 15 000 l per vehicle cap, no cumulation with EBF art. 70), art. 7 (coloured
  diesel: same trigger, agricultural/forestry consumption extended to 31 December 2026), art. 13 (firefighters / taxis
  lump sums 360 € / 120 €, social sector 600 €), art. 17 (30-day voluntary repayment, legal interest afterwards).
* DL 82/2026 (anexo) art. 4 n.º 2 m)-n) (multiannual plan by 31 July with a 10-working-day consultation; semi-annual
  reports within 15 days), art. 6 (previsional documents by 30 September of the previous year, accounts by 15 April
  of the following year), art. 9 (ministerial authorization above 200 000 € except regular financing; two joint
  signatures), art. 11 n.º 4 (reports of the last five years online), art. 16 (2/3 municipalities - 1/3 CIM split;
  40 % equal parts, 60 % by the FEF key; publication 20 days after the State Budget law), art. 17 (fiscal único:
  five-year mandate renewable once, holdover until replacement), art. 18 (30 working days to repay, then default
  interest and coercive collection).
* DRR 4/2021/M art. 7 (Provedor: licensed for at least 10 years plus qualities), art. 8 (four-year mandate, at most two
  renewals, successor designated in the 30 days before the term, closed list of early-cessation causes), art. 10
  (secrecy for 5 years after the term), art. 26 (30-day answer, reasons required when not followed), art. 27 (annual
  report by 31 March of the following year).

## Modelling choices and readings
* Day periods without "úteis" are calendar days (`Date.addDays`); working days (DL 82/2026 art. 4 m), art. 18) exclude
  Saturdays, Sundays and a holiday predicate given as a parameter.
* DL 134/2023 art. 3 n.º 1 c): in an integrated master the first `licYears` paid instalments are the "licenciatura"
  ones (697 €) and the rest the "mestrado" ones (1500 €); the split and the cycle length are parameters. Years in
  which the requirements fail are skipped, not forfeited (n.º 3 "consecutiva ou interpolada").
* DL 80-A/2026 art. 4 n.º 1 a): the 35 t weight applies both to category-D vehicles and to their EU equivalents
  ("veículos equivalentes"); the equivalence itself is a Bool input. Prices are in tenths of a cent (millieuro) per
  litre; "aumento superior a 10 cêntimos" is strict. The EBF art. 70 non-cumulation is modelled per fuelling.
* DL 80-A/2026 art. 7 sets no per-vehicle litre cap, unlike art. 4 n.º 3; kept literal (`art7_no_cap`).
* DL 80-A/2026 art. 17 n.º 2 and DL 82/2026 art. 18 n.º 4: only the accrual period is computed; the legal / fiscal
  interest rate and day-count are outside the text.
* DL 82/2026 art. 16 shares are exact: the value returned is the share multiplied by `3 * 100 * n * W` (n = number of
  units, W = sum of FEF weights). For CIMs the weight of each CIM is the sum of its municipalities' weights and the
  normalizer is the sum over CIMs (the text does not say what to divide by; this makes the 60 % fully distributed).
* DRR 4/2021/M art. 7: "preferencialmente em Direito" is a preference, not a condition (`provedor_law_degree_irrelevant`).
  Year periods use `addYears` (same day, 29 February clamped).

## Findings
None.

## Notes
* DL 80-A/2026 art. 13 n.º 2: the lump sums match the stated basis exactly, 0,10 € x 1200 l x 3 months = 360 € and
  0,10 € x 400 l x 3 months = 120 € (`art13_amounts_match_basis`). Art. 4 caps the support at 1500 € per vehicle
  (`art4_support_le_1500`).
* DL 80-A/2026 art. 13 n.º 3 grants 600 € to "entidades do setor social", which n.º 1 does not list; harmless.
* DL 82/2026 art. 18: 30 working days are never shorter than 30 calendar days (`art18_calendar30_is_timely`).
* DL 82/2026: the multiannual plan (31 July) always precedes the previsional documents (30 September) of the first
  year it covers (`plan_before_previsional`).
* DL 82/2026 art. 9: exactly 200 000 € needs no ministerial authorization ("superiores").

## Left out
DL 82/2026 art. 4 other competences, art. 6 n.os 1, 3, 5, art. 11 n.os 1-3, art. 17 n.os 4-5, 7, art. 18 n.os 6-9 and
the CIM delegation of art. 16 n.os 6-7 (organisational); DL 80-A/2026 art. 4 n.º 5 (subsidiary CIEC rule). Triaged:
DR 14/2012 art. 3 and 8, DR 31/2012 art. 3 and 10, DRR 4/2011/A art. 33, DRR 17/2026/M art. 11 and 12.
-/

namespace Law.Acts.Varios.P1972

open Law
open Law.Prazos (calendario dentroDeDiasUteis semFeriados)

/-- Same day `k` years later, 29 February clamped to the end of February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- `k` calendar days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- A working day: not Saturday/Sunday and not a holiday (holidays are a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- Working days strictly after `start` up to and including `stop`. -/
def workingDaysAfter (holiday : Date → Bool) (start stop : Date) : Nat :=
  ((List.range (stop.toDays - start.toDays)).filter
    (fun i => isWorkingDay holiday (Date.ofDays (start.toDays + i + 1)))).length

/-! ## DL 134/2023 art. 3 -/

inductive Degree
  | licenciatura
  | mestrado
  /-- Integrated master; `licYears` = years of the cycle corresponding to the licenciatura. -/
  | mestradoIntegrado (licYears : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 134/2023 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Annual amount of the `k`-th paid instalment (from 0):
697 € licenciatura, 1500 € mestrado, integrated master 697 € during the licenciatura period then 1500 €. -/
def premiumAnnualAmount : Degree → Nat → Cents
  | .licenciatura, _ => 69700
  | .mestrado, _ => 150000
  | .mestradoIntegrado l, k => if k < l then 69700 else 150000

structure PremiumYear where
  age : Nat
  requirementsMet : Bool
  deriving DecidableEq, Repr

/-- Source: DL 134/2023 [corpo] art. 3 n.º 2, 3 (vigor 1900-01-01). Payments year by year: paid while fewer than
`cycleYears` instalments have been paid, in a year with the requirements met and age at most 35 (inclusive); years
may be consecutive or interpolated. `paid` counts instalments already paid. -/
def premiumPayments (deg : Degree) (cycleYears : Nat) : Nat → List PremiumYear → List Cents
  | _, [] => []
  | paid, y :: ys =>
    if paid < cycleYears && y.requirementsMet && decide (y.age ≤ 35) then
      premiumAnnualAmount deg paid :: premiumPayments deg cycleYears (paid + 1) ys
    else 0 :: premiumPayments deg cycleYears paid ys

/-- Source: DL 134/2023 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Total premium over a sequence of years. -/
def premiumTotal (deg : Degree) (cycleYears : Nat) (ys : List PremiumYear) : Cents :=
  (premiumPayments deg cycleYears 0 ys).sum

/-- Source: DL 134/2023 [corpo] art. 3 n.º 4, 5 (vigor 1900-01-01). The amount received: no IRS, no social-security
contributions, no offset against debts collected by the AT or social security. -/
def premiumNetReceived (gross : Cents) (_irsRate : Rate) (_debtsATorSS : Cents) : Cents := gross

theorem premiumAnnualAmount_le (d : Degree) (k : Nat) : premiumAnnualAmount d k ≤ 150000 := by
  cases d <;> simp [premiumAnnualAmount] <;> split <;> decide

theorem premiumPayments_sum_le (d : Degree) (c : Nat) :
    ∀ (ys : List PremiumYear) (p : Nat), (premiumPayments d c p ys).sum ≤ 150000 * ((c - p : Nat) : Int)
  | [], p => by
    simp only [premiumPayments, List.sum_nil]
    exact Int.mul_nonneg (by decide) (Int.natCast_nonneg _)
  | y :: ys, p => by
    have hk := premiumAnnualAmount_le d p
    have ih1 := premiumPayments_sum_le d c ys (p + 1)
    have ih0 := premiumPayments_sum_le d c ys p
    simp only [premiumPayments]
    split
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      simp only [List.sum_cons]; unfold Cents at *; omega
    · simp only [List.sum_cons]; unfold Cents at *; omega

/-- The premium never exceeds 1500 € per year of the cycle. -/
theorem premiumTotal_le (d : Degree) (c : Nat) (ys : List PremiumYear) :
    premiumTotal d c ys ≤ 150000 * (c : Int) := by
  have := premiumPayments_sum_le d c ys 0; simpa [premiumTotal] using this

/-- A year with failed requirements interrupts but does not forfeit: a 3-year licenciatura is still paid in full. -/
theorem premium_interpolated_example :
    premiumTotal .licenciatura 3 [⟨25, true⟩, ⟨26, false⟩, ⟨27, true⟩, ⟨28, true⟩] = 3 * 69700 := by decide

/-- Turning 36 stops further instalments even if the cycle is not exhausted. -/
theorem premium_age_cap_example :
    premiumTotal .mestrado 2 [⟨35, true⟩, ⟨36, true⟩] = 150000 := by decide

theorem premium_net_eq_gross (g d : Cents) (r : Rate) : premiumNetReceived g r d = g := rfl

/-! ## DL 80-A/2026 art. 4, 7, 13, 17 -/

/-- Vehicles of DL 80-A/2026 art. 4 n.º 1. -/
inductive ProVehicle
  | goods (grossWeightKg : Nat) (iucCategoryD : Bool) (euEquivalent : Bool)
  | bus (seats : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 80-A/2026 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Goods vehicles of at least 35 t taxed in IUC
category D (or EU equivalents); collective passenger transport with at least 22 seats. -/
def proVehicleEligible : ProVehicle → Bool
  | .goods w d e => decide (35000 ≤ w) && (d || e)
  | .bus s => decide (22 ≤ s)

/-- Reference week price is in millieuro (0,1 cent) per litre. Source: DL 80-A/2026 [corpo] art. 4 n.º 2
(vigor 1900-01-01). A week qualifies when its average price exceeds the 2-6 March average by more than 10 cents. -/
def weekQualifies (refAvg weekAvg : Nat) : Bool := decide (weekAvg > refAvg + 100)

/-- Source: DL 80-A/2026 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Consumption window 1 April - 30 June 2026. -/
def inProWindow (d : Date) : Bool := decide (⟨2026, 4, 1⟩ ≤ d) && decide (d ≤ (⟨2026, 6, 30⟩ : Date))

structure Fuelling where
  date : Date
  litres : Nat
  weekAvg : Nat        -- DGEG average price of that week, millieuro per litre
  underEBF70 : Bool    -- fuelling already benefiting from the EBF art. 70 regime

/-- Source: DL 80-A/2026 [corpo] art. 4 n.º 1, 2, 4 (vigor 1900-01-01). Litres that qualify: eligible vehicle, inside
the window, in a qualifying week, not cumulated with EBF art. 70. -/
def proEligibleLitres (v : ProVehicle) (refAvg : Nat) (fs : List Fuelling) : Nat :=
  if proVehicleEligible v then
    ((fs.filter (fun f => inProWindow f.date && weekQualifies refAvg f.weekAvg && !f.underEBF70)).map
      (·.litres)).sum
  else 0

/-- Source: DL 80-A/2026 [corpo] art. 4 n.º 2, 3 (vigor 1900-01-01). Support in cents: 10 cents per litre, at most
15 000 litres per vehicle in the period. -/
def proSupport (v : ProVehicle) (refAvg : Nat) (fs : List Fuelling) : Cents :=
  10 * (min (proEligibleLitres v refAvg fs) 15000 : Nat)

theorem art4_support_le_1500 (v : ProVehicle) (r : Nat) (fs : List Fuelling) : proSupport v r fs ≤ 150000 := by
  unfold proSupport
  have h : ((min (proEligibleLitres v r fs) 15000 : Nat) : Int) ≤ 15000 :=
    Int.ofNat_le.mpr (Nat.min_le_right _ _)
  unfold Cents; omega

/-- An increase of exactly 10 cents gives nothing; 10,1 cents triggers the support. -/
theorem art4_trigger_strict (r : Nat) : weekQualifies r (r + 100) = false ∧ weekQualifies r (r + 101) = true := by
  simp [weekQualifies]

/-- Source: DL 80-A/2026 [corpo] art. 7 n.º 1, 2 (vigor 2026-04-01). Coloured and marked diesel: consumption window
1 April - 30 June 2026, extended to 1 July - 31 December 2026 for agricultural and forestry activities. -/
def inColouredWindow (agriForestry : Bool) (d : Date) : Bool :=
  inProWindow d || (agriForestry && decide (⟨2026, 7, 1⟩ ≤ d) && decide (d ≤ (⟨2026, 12, 31⟩ : Date)))

/-- Source: DL 80-A/2026 [corpo] art. 7 n.º 1, 2 (vigor 2026-04-01). Support in cents: 10 cents per litre consumed in
the window in a week where the coloured-diesel price rose more than 10 cents over the 2-6 March week; no cap. -/
def colouredSupport (agriForestry : Bool) (refAvg : Nat) (fs : List Fuelling) : Cents :=
  10 * (((fs.filter (fun f => inColouredWindow agriForestry f.date && weekQualifies refAvg f.weekAvg)).map
    (·.litres)).sum : Nat)

theorem art7_no_cap :
    colouredSupport true 1500 [⟨⟨2026, 8, 3⟩, 20000, 1700, false⟩] = 200000 := by decide

theorem art7_extension_only_agri :
    colouredSupport false 1500 [⟨⟨2026, 8, 3⟩, 20000, 1700, false⟩] = 0 := by decide

/-- Beneficiaries of DL 80-A/2026 art. 13. -/
inductive Art13Beneficiary
  /-- Firefighters' humanitarian association vehicle (rescue, firefighting, patient transport). -/
  | bombeiros (classeSuper : Bool)
  | taxi (imtLicence validInspection : Bool)
  | socialSector
  deriving DecidableEq, Repr

/-- Source: DL 80-A/2026 [corpo] art. 13 n.º 1-3 (vigor 1900-01-01). Lump sum per vehicle for April-June 2026: 360 €
for class S (Super) firefighter vehicles, 120 € otherwise; taxis need an IMT licence and valid periodic inspection;
600 € once to social-sector entities. -/
def art13Support : Art13Beneficiary → Cents
  | .bombeiros true => 36000
  | .bombeiros false => 12000
  | .taxi lic insp => if lic && insp then 12000 else 0
  | .socialSector => 60000

/-- Source: DL 80-A/2026 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Basis: 10 cents x litres per month x 3 months. -/
def art13Basis (litresPerMonth : Nat) : Cents := 10 * litresPerMonth * 3

theorem art13_amounts_match_basis :
    art13Basis 1200 = art13Support (.bombeiros true) ∧ art13Basis 400 = art13Support (.bombeiros false) ∧
    art13Basis 400 = art13Support (.taxi true true) := by decide

/-- Source: DL 80-A/2026 [corpo] art. 17 n.º 1 (vigor 1900-01-01). End of the 30-day voluntary repayment period. -/
def art17RepaymentDeadline (notified : Date) : Date := Date.addDays notified 30

/-- Source: DL 80-A/2026 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Coercive recovery (tax enforcement) is open once
the 30 days have passed without full repayment. -/
def art17CoerciveAllowed (notified today : Date) (repaidInFull : Bool) : Bool :=
  !repaidInFull && decide (art17RepaymentDeadline notified < today)

/-- Source: DL 80-A/2026 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Days of legal interest: from the end of the
voluntary period to effective and full repayment. -/
def art17InterestDays (notified repaid : Date) : Nat := repaid.toDays - (notified.toDays + 30)

theorem art17_timely_no_interest (n r : Date) (h : r.toDays ≤ n.toDays + 30) : art17InterestDays n r = 0 := by
  unfold art17InterestDays; omega

/-! ## DL 82/2026 (anexo) art. 4, 6, 9, 11, 16, 17, 18 -/

/-- Source: DL 82/2026 [anexo] art. 4 n.º 2 m) (vigor 2026-12-08). The multiannual plan for years `y+1` and `y+2`
is due by 31 July of year `y`. -/
def plurianualPlanDeadline (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: DL 82/2026 [anexo] art. 4 n.º 2 m) (vigor 2026-12-08). The prior consultation of the beneficiary transport
authorities lasts 10 working days; the plan is regular if submitted by the deadline after a full consultation. -/
def plurianualPlanRegular (holiday : Date → Bool) (y : Nat) (consultStart consultEnd submitted : Date) : Bool :=
  decide (10 ≤ workingDaysAfter holiday consultStart consultEnd) && decide (consultEnd ≤ submitted) &&
  decide (submitted ≤ plurianualPlanDeadline y)

/-- Source: DL 82/2026 [anexo] art. 4 n.º 2 n) (vigor 2026-12-08). Semi-annual management report sent within 15 days
after the end of the semester. -/
def semiannualReportTimely (semesterEnd sent : Date) : Bool := decide (sent ≤ Date.addDays semesterEnd 15)

/-- Source: DL 82/2026 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Previsional documents for year `y` due by 30 September
of year `y - 1`. -/
def previsionalDeadline (y : Nat) : Date := ⟨y - 1, 9, 30⟩

/-- Source: DL 82/2026 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Accounts for year `y` due by 15 April of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 4, 15⟩

theorem plan_before_previsional (y : Nat) :
    plurianualPlanDeadline (y - 1) < previsionalDeadline y := by
  show Date.key _ < Date.key _
  simp [Date.key, plurianualPlanDeadline, previsionalDeadline]

/-- Source: DL 82/2026 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Ministerial authorization for management acts above
200 000 €, except acts applying the regular financing. -/
def ministerialAuthorizationRequired (value : Cents) (regularFinancing : Bool) : Bool :=
  !regularFinancing && decide (value > 20000000)

/-- Source: DL 82/2026 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Acts and account movements need the joint signature
of two members of the IMT board. -/
def jointSignatureValid (boardSignatures : Nat) : Bool := decide (2 ≤ boardSignatures)

theorem art9_threshold_cliff :
    ministerialAuthorizationRequired 20000000 false = false ∧
    ministerialAuthorizationRequired 20000001 false = true ∧
    ∀ v, ministerialAuthorizationRequired v true = false := by
  refine ⟨by decide, by decide, fun v => by simp [ministerialAuthorizationRequired]⟩

/-- Source: DL 82/2026 [anexo] art. 11 n.º 4 (vigor 1900-01-01). The report on year `r` must be online in year
`current` when it is among the last five years. -/
def reportMustBeOnline (current r : Nat) : Bool := decide (r < current) && decide (current ≤ r + 5)

/-- FEF-weighted factor of one unit, before the common normalizer: `40 % W / n` equal part plus `60 % w / W`, scaled by
`100 * n * W`. -/
def unitFactor (n W w : Nat) : Nat := 40 * W + 60 * n * w

/-- Source: DL 82/2026 [anexo] art. 16 n.º 3 a), 4 a) (vigor 1900-01-01). Share of one municipality (FEF weight `w`,
`n` municipalities with total weight `W`) in the available value `V`, multiplied by `3 * 100 * n * W`: two thirds of
`V`, 40 % in equal parts and 60 % by the FEF key. -/
def municipalityShareScaled (V : Cents) (n W w : Nat) : Int := V * 2 * (unitFactor n W w : Int)

/-- Source: DL 82/2026 [anexo] art. 16 n.º 3 b), 4 b) (vigor 1900-01-01). Share of one CIM, multiplied by
`3 * 100 * n * W`: one third of `V`, 40 % in equal parts among the `n` CIMs and 60 % by the sum `w` of the FEF weights of
its municipalities (`W` = sum over the CIMs). -/
def cimShareScaled (V : Cents) (n W w : Nat) : Int := V * 1 * (unitFactor n W w : Int)

/-- Source: DL 82/2026 [anexo] art. 16 n.º 5 (vigor 1900-01-01). Publication by the IMT 20 days after the State Budget
law. -/
def art16PublicationDate (budgetLawPublished : Date) : Date := Date.addDays budgetLawPublished 20

theorem map_affine_sum (a b : Nat) :
    ∀ l : List Nat, (l.map (fun w => a + b * w)).sum = a * l.length + b * l.sum
  | [] => by simp
  | x :: l => by
    have ih := map_affine_sum a b l
    simp only [List.map_cons, List.sum_cons, List.length_cons, ih, Nat.mul_add, Nat.mul_succ]
    omega

/-- The 40 % and 60 % parts exhaust the pool: the factors sum to `100 * n * W`, so the municipal shares add up to two
thirds of `V` (and the CIM shares to one third). -/
theorem art16_factors_exhaust (ws : List Nat) :
    (ws.map (unitFactor ws.length ws.sum)).sum = 100 * ws.length * ws.sum := by
  have h := map_affine_sum (40 * ws.sum) (60 * ws.length) ws
  have e : (unitFactor ws.length ws.sum) = (fun w => 40 * ws.sum + 60 * ws.length * w) := rfl
  rw [e, h, Nat.mul_assoc 40, Nat.mul_assoc 60, Nat.mul_comm ws.sum ws.length, Nat.mul_assoc 100]
  omega

/-- Source: DL 82/2026 [anexo] art. 17 n.º 3 (vigor 1900-01-01). End of the fiscal único's current term after
`renewals` renewals of five years; a second renewal is not allowed. -/
def fiscalTermEnd (start : Date) (renewals : Nat) : Option Date :=
  if renewals ≤ 1 then some (addYears start (5 * (renewals + 1))) else none

/-- Source: DL 82/2026 [anexo] art. 17 n.º 6 (vigor 1900-01-01). The fiscal único stays in office after the term until
effective replacement or ministerial declaration of cessation. -/
def fiscalInOffice (termEnd today : Date) (replacedOrCeasedOn : Option Date) : Bool :=
  match replacedOrCeasedOn with
  | none => true
  | some r => decide (today < r) || decide (today < termEnd)

theorem fiscal_max_ten_years (s e : Date) (r : Nat) (h : fiscalTermEnd s r = some e) : e.y ≤ s.y + 10 := by
  unfold fiscalTermEnd at h; split at h
  · cases h; simp [addYears]; omega
  · cases h

/-- Source: DL 82/2026 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Restitution within 30 working days of the
notification; afterwards default interest accrues. -/
def art18Timely (holiday : Date → Bool) (notified paid : Date) : Bool :=
  dentroDeDiasUteis (semFeriados holiday) notified 30 paid

/-- Source: DL 82/2026 [anexo] art. 18 n.º 4, 5 (vigor 1900-01-01). A debt certificate for coercive collection may be
issued once the 30 working days have run out without restitution. -/
def art18CertificateAllowed (holiday : Date → Bool) (notified today : Date) (restituted : Bool) : Bool :=
  !restituted && !dentroDeDiasUteis (semFeriados holiday) notified 30 today

/-- Notified on Wednesday, 9 December 2026, with the national holidays: the last day is Friday, 22
January 2027, and the certificate may be issued from Saturday. -/
example :
    let feriado := fun t : Date => calendario.hol t.toDays
    [22, 23].map (fun d => art18Timely feriado ⟨2026, 12, 9⟩ ⟨2027, 1, d⟩) = [true, false] ∧
    [22, 23].map (fun d => art18CertificateAllowed feriado ⟨2026, 12, 9⟩ ⟨2027, 1, d⟩ false) =
      [false, true] := by decide +kernel

theorem art18_calendar30_is_timely (h : Date → Bool) (n p : Date) (hp : p.toDays - n.toDays ≤ 30) :
    art18Timely h n p = true := by
  have hc := List.countP_le_length (p := fun i => semFeriados h (n.toDays + 1 + i))
    (l := List.range (p.toDays - 1 - n.toDays))
  rw [List.length_range] at hc
  simp only [art18Timely, dentroDeDiasUteis, Law.Prazos.dentroDeUteis, Law.Prazos.uteisEntre,
    decide_eq_true_eq]
  omega

/-! ## DRR 4/2021/M art. 7, 8, 10, 26, 27 -/

structure ProvedorCandidate where
  degreeDate : Date
  lawDegree : Bool
  technicalCompetence : Bool
  aptitudeAndExperience : Bool
  reputationIntegrityIndependence : Bool

/-- Source: DRR 4/2021/M [corpo] art. 7 n.º 2 (vigor 2024-07-30). Licensed for at least 10 years at designation, with
competence, aptitude, experience and proven reputation, integrity and independence; law degree only preferred. -/
def provedorEligible (c : ProvedorCandidate) (designation : Date) : Bool :=
  decide (addYears c.degreeDate 10 ≤ designation) && c.technicalCompetence && c.aptitudeAndExperience &&
  c.reputationIntegrityIndependence

theorem provedor_law_degree_irrelevant (c : ProvedorCandidate) (d : Date) (b : Bool) :
    provedorEligible { c with lawDegree := b } d = provedorEligible c d := rfl

/-- Source: DRR 4/2021/M [corpo] art. 8 n.º 1 (vigor 1900-01-01). End of the current four-year term after `renewals`
renewals; at most two renewals. -/
def provedorTermEnd (start : Date) (renewals : Nat) : Option Date :=
  if renewals ≤ 2 then some (addYears start (4 * (renewals + 1))) else none

theorem provedor_max_twelve_years (s e : Date) (r : Nat) (h : provedorTermEnd s r = some e) : e.y ≤ s.y + 12 := by
  unfold provedorTermEnd at h; split at h
  · cases h; simp [addYears]; omega
  · cases h

/-- Source: DRR 4/2021/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). The successor is designated in the thirty days before
the end of the term. -/
def successorDesignationTimely (termEnd designated : Date) : Bool :=
  decide (subDays termEnd 30 ≤ designated) && decide (designated < termEnd)

inductive EarlyCessationGround
  | renuncia | morte | incapacidadeFisicaPermanente | incompatibilidadeManifesta | other
  deriving DecidableEq, Repr

/-- Source: DRR 4/2021/M [corpo] art. 8 n.º 3 (vigor 1900-01-01). Early cessation by Government Council deliberation
only on the listed grounds. -/
def earlyCessationAllowed (g : EarlyCessationGround) : Bool := g != .other

/-- Source: DRR 4/2021/M [corpo] art. 10 n.º 1, 2 (vigor 1900-01-01). Secrecy binds, for facts whose nature requires
it, until 5 years after the end of the mandate. -/
def provedorSecrecyBinding (natureRequiresSecrecy : Bool) (mandateEnd today : Date) : Bool :=
  natureRequiresSecrecy && decide (today ≤ addYears mandateEnd 5)

/-- Source: DRR 4/2021/M [corpo] art. 26 n.º 2 (vigor 1900-01-01). The addressee answers within 30 days of receipt,
with reasons if it does not follow the recommendation, opinion or report. -/
def recommendationAnswerCompliant (received answered : Date) (follows reasoned : Bool) : Bool :=
  decide (answered ≤ Date.addDays received 30) && (follows || reasoned)

/-- Source: DRR 4/2021/M [corpo] art. 27 n.º 1, 4 (vigor 1900-01-01). The annual report on year `y` is presented to
the Government Council by 31 March of `y + 1`. -/
def provedorReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

end Law.Acts.Varios.P1972
