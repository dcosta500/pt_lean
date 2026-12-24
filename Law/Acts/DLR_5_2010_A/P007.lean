import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 5/2010/A (Azores): PROENERGIA incentive scheme, articles 3 to 13-A (batch 007)

## Articles formalized
* 3: access conditions of the promoters of art. 2 n.º 2 a) (companies, IPSS, associations, condominiums) and b)
  (natural persons): n.º 1 a)–f), the waiver of the one-year rule for other establishments (n.º 2), the IPSS /
  non-profit exemption from c) and d) (n.º 3), n.º 4 a) and c), the waiver for other dwellings (n.º 5) and the
  condominium approval for common areas (n.º 6).
* 4: project conditions: minimum investment of 500 €, electronic form, licensing, and the licensing check at closing
  for art. 2 n.º 2 a) promoters (g).
* 6: eligible expenses: equipment, adaptation works capped at 10 % of the eligible investment, net of deductible VAT,
  market-cost adjustment, certification requirement.
* 8: incentive rate per type (25 / 35 / 25 %), biomass routing (n.º 4), caps 4 000 € per dwelling or establishment,
  20 000 € for IPSS / non-profit associations, island bonuses (+5, +10, +12 points) and the 50 % off-grid rate (n.º 9).
* 8-A: 85 % for storage complementing PRR photovoltaics, cap 4 000 €, no bonuses; payment against invoice with
  receipts due within 30 days.
* 9: 90 working-day window after completion; filing by the seller under the three cumulative conditions of n.º 4.
* 10: the 30 + 30 + 10 working-day deadlines of the managing body.
* 12: exploitation licence before payment of electricity projects, 60 working days to pay, lapse after 20 working
  days of non-payment imputable to the beneficiary.
* 13: obligations (six-year operation of the equipment, six-year keeping of documents).
* 13-A: refund within 30 working days and three-year ban on new applications after the conclusion of the project.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Incentives are exact in units of 10⁻⁵ cent (`scaled`);
  the statute does not say how to round.
* Judgments ("devidamente justificado", "custos médios do mercado", "licenciamento") are `Bool` inputs or the
  caller supplies the adjusted value.
* Working days: Monday–Friday that are not a holiday (caller-supplied predicate), counted from the day after the
  trigger up to and including the act. "30 dias" in art. 8-A n.º 2 is read as calendar days.
* Art. 6 n.º 1 b): "10 % do investimento elegível" is read as 10 % of the total eligible investment (equipment plus
  admitted adaptation), i.e. adaptation ≤ equipment / 9; the alternative (10 % of the equipment) is also given and
  the two differ (`art6_readings_differ`).
* Art. 8: islands are an enumeration; the "designadamente" list of UNESCO biosphere islands is open, so another
  biosphere territory is a `Bool` input. If several bonuses could apply, the largest is taken (the text does not
  say they accumulate). Off-grid (n.º 9) replaces the percentage ("é de 50 %"), not adds to it.
* Art. 8 caps are per "fogo ou estabelecimento": the caller gives the number of units.
* Art. 13-A ban: read literally as the window [conclusion, conclusion + 3 years).

## Findings
* Art. 13-A n.º 1 (depends on the reading): «fica impedido de apresentar novas candidaturas pelo
  período de três anos após a conclusão do projeto» against art. 13 n.º 1 d) (operation for at least
  six years from conclusion). If the three years run from the conclusion of the project (the literal
  text) and the ban was meant for every breach, a breach in years 4–6 of the maintenance obligation
  (or one discovered then) carries no ban at all, since the ban window has already closed
  (`art13A_late_breach_no_ban`, `art13A_maintenance_breach_without_ban`). If the law chose to limit
  the ban to the first three years, or if «conclusão» covers the end of the obligations, or the
  three years run from the breach, the defect disappears. In every reading the breach still obliges
  the promoter to return the incentive (same n.º 1). `applicationBarred` encodes the window of the
  first reading; no definition encodes another.

## Notes (not findings)
* Art. 8 n.º 9: the 50 % off-grid rate is above every bonus rate (max 35 + 12 = 47 %), so whether it replaces or
  is read alongside the bonuses it never lowers the rate (`art8_offgrid_dominates`).
* Art. 8 n.os 6–9 keep "os limites máximos ... ali fixados" (n.os 1–3, 4 000 €), while n.º 5 raises "os limites
  máximos fixados nos números anteriores" to 20 000 € for IPSS. For an IPSS in Faial, Pico, Santa Maria, a biosphere
  island or off-grid, a literal reading would fall back to 4 000 €; the formalization applies the n.º 5 cap
  (`ipssCapReadings_differ` shows the gap).
* Art. 8-A: an IPSS buying storage for PRR photovoltaics gets 85 % capped at 4 000 €, whereas under art. 8 n.º 1/5
  it would get 25 % capped at 20 000 €; above 16 000 € of eligible expense the "special" regime gives less
  (`art8A_worse_for_ipss_above_16000`). For other promoters 8-A is never worse (`art8A_never_worse_non_ipss`).
* Art. 3 n.º 2 (other establishments) requires justification to waive the one-year rule; n.º 5 (other dwellings)
  does not. The words "desde que devidamente justificado" inside n.º 1 f) / n.º 4 c) have no clear object; they are
  not modelled as a further condition.
* Art. 8 n.º 4 merely restates art. 2 n.º 1 b) iii) / c) for biomass.
* Art. 12 n.º 4 (20 working days) is shorter than n.º 3 (60) but has a different trigger (non-payment imputable to
  the beneficiary), so they do not conflict.

## Left out
* Art. 10 d), e), h), j), k) (publicity, communication, audits) and art. 9 n.os 1–2: organisational, no decidable
  condition beyond what is encoded.
-/

namespace Law.Acts.DLR_5_2010_A.P007

open Law
open Law.Prazos (calendario dentroDeDiasUteis semFeriados)

/-! ## Dates and working days -/

/-- Same calendar day `n` years later. -/
def plusYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 3 — promoters -/

/-- Kind of promoter of art. 2 n.º 2 a): IPSS and non-profit associations are treated apart by art. 3 n.º 3. -/
inductive OrgKind | company | ipss | nonProfitAssociation | condominium | cooperative
  deriving DecidableEq, Repr

def OrgKind.isNonProfit : OrgKind → Bool
  | .ipss | .nonProfitAssociation => true
  | _ => false

/-- Source: DLR 5/2010/A [corpo] art. 3 n.º 1 f) (vigor 2019-06-13). One year must have passed since the conclusion
(date of the receipt of the last expense) of a previous project approved for the same type of equipment. -/
def oneYearRule (previousConclusion : Option Date) (application : Date) : Bool :=
  match previousConclusion with
  | none => true
  | some c => decide (plusYears c 1 ≤ application)

structure OrgPromoter where
  kind : OrgKind
  legallyConstituted : Bool
  licensingCompliant : Bool
  isSME : Bool                   -- Recomendação 2003/361/CE
  organisedAccounts : Bool
  taxAndSocialSecurityClear : Bool
  previousConclusion : Option Date
  otherEstablishment : Bool
  waiverJustified : Bool

/-- Source: DLR 5/2010/A [corpo] art. 3 n.os 1-3 (vigor 2019-06-13). Access conditions of an art. 2 n.º 2 a)
promoter; c) and d) do not apply to IPSS / non-profit associations; f) may be waived, if justified, for another
establishment of the same promoter. -/
def orgPromoterEligible (p : OrgPromoter) (application : Date) : Bool :=
  p.legallyConstituted && p.licensingCompliant &&
  (p.kind.isNonProfit || (p.isSME && p.organisedAccounts)) &&
  p.taxAndSocialSecurityClear &&
  (oneYearRule p.previousConclusion application || (p.otherEstablishment && p.waiverJustified))

structure PersonPromoter where
  taxAndSocialSecurityClear : Bool
  previousConclusion : Option Date
  otherDwelling : Bool
  collectiveBuilding : Bool
  commonAreas : Bool
  condoApproval : Bool

/-- Source: DLR 5/2010/A [corpo] art. 3 n.os 4-6 (vigor 2019-06-13). Access conditions of a natural person
(art. 2 n.º 2 b)): clear tax/social-security situation, one-year rule unless another dwelling (no justification
needed), and condominium approval when installing in common areas of an inhabited collective building. -/
def personPromoterEligible (p : PersonPromoter) (application : Date) : Bool :=
  p.taxAndSocialSecurityClear &&
  (oneYearRule p.previousConclusion application || p.otherDwelling) &&
  (!(p.collectiveBuilding && p.commonAreas) || p.condoApproval)

/-- The n.º 3 exemption is real: a non-SME IPSS without organised accounts can qualify, a company cannot. -/
theorem art3_ipss_exempt_from_sme (p : OrgPromoter) (d : Date) (hk : p.kind = .ipss)
    (h : p.legallyConstituted ∧ p.licensingCompliant ∧ p.taxAndSocialSecurityClear ∧ p.previousConclusion = none) :
    orgPromoterEligible p d = true := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  simp [orgPromoterEligible, hk, OrgKind.isNonProfit, oneYearRule, h1, h2, h3, h4]

theorem art3_company_needs_sme (p : OrgPromoter) (d : Date) (hk : p.kind = .company) (hs : p.isSME = false) :
    orgPromoterEligible p d = false := by
  simp [orgPromoterEligible, hk, OrgKind.isNonProfit, hs]

/-! ## Art. 4 — projects -/

/-- Source: DLR 5/2010/A [corpo] art. 4 a) (vigor 2019-06-13). Minimum investment: 500,00 €. -/
def minInvestment : Cents := 50000

/-- Source: DLR 5/2010/A [corpo] art. 4 a), c), d) (vigor 2019-06-13). A candidate project: at least 500 € of
investment, filed on the electronic form, licensing in order (or project approved) when applicable. -/
def projectEligible (investment : Cents) (electronicForm licensingApplicable licensingInOrder : Bool) : Bool :=
  decide (minInvestment ≤ investment) && electronicForm && (!licensingApplicable || licensingInOrder)

/-- Source: DLR 5/2010/A [corpo] art. 4 g) (vigor 2019-06-13). At closing, a project of an art. 2 n.º 2 a)
promoter requires the unit to be licensed, environmental licences included. -/
def closingAllowed (orgPromoter unitLicensed envLicences : Bool) : Bool :=
  !orgPromoter || (unitLicensed && envLicences)

/-! ## Art. 6 — eligible expenses -/

/-- Source: DLR 5/2010/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). VAT is deducted when the promoter is a taxable
person entitled to deduct it. -/
def netOfVat (gross vat : Cents) (taxable canDeduct : Bool) : Cents :=
  if taxable && canDeduct then gross - vat else gross

/-- Source: DLR 5/2010/A [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Admitted adaptation works, reading "10 % do
investimento elegível" as 10 % of the total (equipment + adaptation): adaptation ≤ equipment / 9 (floor). -/
def admittedAdaptation (equipment adaptation : Cents) : Cents :=
  min adaptation (equipment / 9)

/-- Alternative reading of art. 6 n.º 1 b): 10 % of the equipment expense. -/
def admittedAdaptationAlt (equipment adaptation : Cents) : Cents :=
  min adaptation (equipment / 10)

/-- Source: DLR 5/2010/A [corpo] art. 6 n.os 1, 3, 4 (vigor 1900-01-01). Eligible expense: equipment (as adjusted
to market cost by the managing body) plus admitted adaptation; nothing if a certification system applies and the
equipment is not certified or not installed by a qualified technician. -/
def eligibleExpense (equipment adaptation : Cents) (certSystem certified qualifiedInstaller : Bool) : Cents :=
  if certSystem && !(certified && qualifiedInstaller) then 0
  else equipment + admittedAdaptation equipment adaptation

theorem art6_adaptation_within_10pct (e a : Cents) :
    10 * admittedAdaptation e a ≤ e + admittedAdaptation e a := by
  unfold admittedAdaptation; simp only [Cents] at *; omega

theorem art6_readings_differ :
    admittedAdaptation 900000 200000 = 100000 ∧ admittedAdaptationAlt 900000 200000 = 90000 := by decide

/-! ## Art. 8 — incentive -/

/-- Investment types of art. 2 n.º 1. -/
inductive InvType
  | electricity        -- a) i)
  | storage            -- a) ii)
  | solarThermal       -- b) i)
  | heatPump           -- b) ii)
  | biomassHotWater    -- b) iii)
  | spaceHeating       -- c)
  | biomassSpaceHeating
  deriving DecidableEq, Repr

inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 5/2010/A [corpo] art. 8 n.os 1-4 (vigor 2019-06-13). Base rate: 25 % for art. 2 n.º 1 a),
35 % for b), 25 % for c); biomass for hot water under n.º 2, for space heating under n.º 3. -/
def baseRate : InvType → Rate
  | .electricity | .storage => 25000
  | .solarThermal | .heatPump | .biomassHotWater => 35000
  | .spaceHeating | .biomassSpaceHeating => 25000

/-- Source: DLR 5/2010/A [corpo] art. 8 n.os 6-8 (vigor 2019-06-13). Bonus points: +5 Faial/Pico, +10 Santa Maria,
+12 UNESCO biosphere territories (Corvo, Flores, Graciosa, São Jorge, or another listed territory). -/
def islandBonus (i : Island) (otherBiosphere : Bool) : Rate :=
  let b : Rate := match i with
    | .faial | .pico => 5000
    | .santaMaria => 10000
    | .corvo | .flores | .graciosa | .saoJorge => 12000
    | _ => 0
  if otherBiosphere then max b 12000 else b

/-- Source: DLR 5/2010/A [corpo] art. 8 n.º 9 (vigor 2019-06-13). Off-grid: no direct access to the public grid
or interconnection cost of at least 12 000,00 €. -/
def offGrid (noGridAccess : Bool) (interconnectionCost : Cents) : Bool :=
  noGridAccess || decide (1200000 ≤ interconnectionCost)

/-- Source: DLR 5/2010/A [corpo] art. 8 n.os 1-3, 6-9 (vigor 2019-06-13). Applicable rate: 50 % off-grid,
otherwise base rate plus island bonus. -/
def rate (t : InvType) (i : Island) (otherBiosphere noGridAccess : Bool) (interconnectionCost : Cents) : Rate :=
  if offGrid noGridAccess interconnectionCost then 50000 else baseRate t + islandBonus i otherBiosphere

/-- Source: DLR 5/2010/A [corpo] art. 8 n.os 1-3, 5 (vigor 2019-06-13). Cap per dwelling or establishment:
4 000,00 €, or 20 000,00 € for IPSS and non-profit associations. -/
def capPerUnit (nonProfit : Bool) : Cents := if nonProfit then 2000000 else 400000

/-- Literal reading of n.os 6-9 ("limites ... ali fixados" = n.os 1-3): the IPSS cap falls back to 4 000 €
whenever a bonus or the off-grid rate applies. -/
def capPerUnitLiteral (nonProfit bonusOrOffGrid : Bool) : Cents :=
  if nonProfit && !bonusOrOffGrid then 2000000 else 400000

theorem ipssCapReadings_differ : capPerUnit true - capPerUnitLiteral true true = 1600000 := by decide

/-- Source: DLR 5/2010/A [corpo] art. 8 (vigor 2019-06-13). Non-reimbursable subsidy (10⁻⁵ cent): rate × eligible
expense, capped per unit. -/
def incentive (eligible : Cents) (r : Rate) (nonProfit : Bool) (units : Nat) : Int :=
  min (scaled eligible r) (capPerUnit nonProfit * units * 100000)

theorem art8_bonus_rate_le_47 (t : InvType) (i : Island) (ob : Bool) :
    baseRate t + islandBonus i ob ≤ 47000 := by
  cases t <;> cases i <;> cases ob <;> decide

/-- n.º 9 never lowers the rate: 50 % exceeds every base-plus-bonus rate. -/
theorem art8_offgrid_dominates (t : InvType) (i : Island) (ob ng : Bool) (c : Cents) :
    baseRate t + islandBonus i ob < rate t i ob ng c ∨ ¬ offGrid ng c = true := by
  unfold rate
  by_cases h : offGrid ng c = true
  · left; simp only [h, if_true]; have := art8_bonus_rate_le_47 t i ob; unfold Rate at *; omega
  · right; exact h

theorem art8_incentive_le_cap (e : Cents) (r : Rate) (np : Bool) (u : Nat) :
    incentive e r np u ≤ capPerUnit np * u * 100000 := Int.min_le_right _ _

theorem art8_incentive_mono (e₁ e₂ : Cents) (r : Rate) (np : Bool) (u : Nat) (hr : 0 ≤ r) (h : e₁ ≤ e₂) :
    incentive e₁ r np u ≤ incentive e₂ r np u := by
  unfold incentive scaled
  have : e₁ * r ≤ e₂ * r := Int.mul_le_mul_of_nonneg_right h hr
  simp only [Cents, Rate] at *
  omega

/-! ## Art. 8-A — storage complementing PRR photovoltaics -/

/-- Source: DLR 5/2010/A [corpo] art. 8-A n.º 1 (vigor 2023-04-05). 85 % of eligible expense, cap 4 000,00 € per
dwelling or establishment, no bonuses (10⁻⁵ cent). -/
def incentive8A (eligible : Cents) (units : Nat) : Int :=
  min (scaled eligible 85000) (400000 * units * 100000)

/-- Source: DLR 5/2010/A [corpo] art. 8-A n.º 2 (vigor 2023-04-05). When paid against invoice, receipts are due
within 30 days of receipt of the incentive, otherwise the incentive is returned. -/
def mustReturn8A (received : Date) (receipts : Option Date) : Bool :=
  match receipts with
  | none => true
  | some r => decide (received.addDays 30 < r)

theorem art8A_never_worse_non_ipss (e : Cents) (u : Nat) (he : 0 ≤ e) (i : Island) (ob ng : Bool) (c : Cents) :
    incentive e (rate .storage i ob ng c) false u ≤ incentive8A e u := by
  unfold incentive incentive8A scaled capPerUnit
  have hr : rate .storage i ob ng c ≤ 85000 := by
    unfold rate; split
    · decide
    · have := art8_bonus_rate_le_47 .storage i ob; unfold Rate at *; omega
  have : e * rate .storage i ob ng c ≤ e * 85000 := Int.mul_le_mul_of_nonneg_left hr he
  simp only [Bool.false_eq_true, if_false]
  simp only [Cents, Rate] at *
  omega

theorem art8A_worse_for_ipss_above_16000 :
    incentive8A 2000000 1 < incentive 2000000 (rate .storage .saoMiguel false false 0) true 1 := by decide

/-! ## Art. 9 — applications -/

/-- Source: DLR 5/2010/A [corpo] art. 9 n.º 3 (vigor 1900-01-01). Applications only up to 90 working days after
conclusion (date of the receipt of the last expense). -/
def applicationInTime (holiday : Date → Bool) (conclusion filed : Date) : Bool :=
  decide (conclusion ≤ filed) && dentroDeDiasUteis (semFeriados holiday) conclusion 90 filed

/-- Source: DLR 5/2010/A [corpo] art. 9 n.º 4 (vigor 1900-01-01). The seller may file, cumulatively: authorised in
the form, no surcharge over the cash price, buyer's share fully paid. -/
def sellerMayFile (authorised : Bool) (financedPrice cashPrice : Cents) (buyerSharePaid : Bool) : Bool :=
  authorised && decide (financedPrice ≤ cashPrice) && buyerSharePaid

/-! ## Art. 10 — managing body deadlines (working days) -/

/-- Source: DLR 5/2010/A [corpo] art. 10 a)-c) (vigor 1900-01-01). Verification within 30, decision and
notification within 30 from verification, reappraisal within 10 after the promoter's objections. -/
def managingBodyOnTime (verifyWD decideWD : Nat) (reappraisalWD : Option Nat) : Bool :=
  decide (verifyWD ≤ 30) && decide (decideWD ≤ 30) &&
  (match reappraisalWD with | none => true | some r => decide (r ≤ 10))

theorem art10_max_70 (v d r : Nat) (h : managingBodyOnTime v d (some r) = true) : v + d + r ≤ 70 := by
  simp [managingBodyOnTime] at h; omega

/-! ## Art. 12 — payment -/

/-- Source: DLR 5/2010/A [corpo] art. 12 n.º 2 (vigor 1900-01-01). Electricity projects need the exploitation
licence, when legally required, before payment is processed. -/
def paymentProcessable (electricity licenceRequired licencePresented : Bool) : Bool :=
  !(electricity && licenceRequired) || licencePresented

/-- Source: DLR 5/2010/A [corpo] art. 12 n.º 3 (vigor 1900-01-01). Payment by transfer within 60 working days of
notification of approval. -/
def paidInTime (holiday : Date → Bool) (notified paid : Date) : Bool :=
  dentroDeDiasUteis (semFeriados holiday) notified 60 paid

/-- Source: DLR 5/2010/A [corpo] art. 12 n.º 4 (vigor 1900-01-01). The grant lapses if, for reasons imputable to
the beneficiary, payment has not occurred 20 working days after notification. -/
def grantLapsed (imputableToBeneficiary : Bool) (wdSinceNotification : Nat) (paid : Bool) : Bool :=
  imputableToBeneficiary && !paid && decide (20 < wdSinceNotification)

/-! ## Art. 13 / 13-A — obligations and breach -/

/-- Source: DLR 5/2010/A [corpo] art. 13 n.º 1 d) (vigor 1900-01-01). Equipment must operate for at least six years
from the conclusion of the investment: stopping before then is a breach. -/
def maintenanceBreach (conclusion stopped : Date) : Bool :=
  decide (stopped < plusYears conclusion 6)

/-- Source: DLR 5/2010/A [corpo] art. 13 n.º 2 c) (vigor 1900-01-01). Art. 2 n.º 2 a) promoters keep supporting
documents for six years (counted, in this model, from conclusion). -/
def documentsMustBeKept (conclusion t : Date) : Bool := decide (t < plusYears conclusion 6)

/-- Source: DLR 5/2010/A [corpo] art. 13-A n.º 1 (vigor 1900-01-01). After a breach or false information, new
applications are barred for three years after the conclusion of the project. -/
def applicationBarred (breached : Bool) (conclusion t : Date) : Bool :=
  breached && decide (conclusion ≤ t) && decide (t < plusYears conclusion 3)

/-- Source: DLR 5/2010/A [corpo] art. 13-A n.º 2 (vigor 1900-01-01). Refund within 30 working days of receipt of
the notification. -/
def refundInTime (holiday : Date → Bool) (notified refunded : Date) : Bool :=
  dentroDeDiasUteis (semFeriados holiday) notified 30 refunded

/-- With the national holidays, each of the three periods ends on a Friday, and Saturday is late. -/
example :
    let nacionais := fun t : Date => calendario.hol t.toDays
    [⟨2026, 5, 15⟩, ⟨2026, 5, 16⟩].map (applicationInTime nacionais ⟨2026, 1, 7⟩) = [true, false] ∧
    [⟨2026, 4, 10⟩, ⟨2026, 4, 11⟩].map (paidInTime nacionais ⟨2026, 1, 15⟩) = [true, false] ∧
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (refundInTime nacionais ⟨2026, 1, 9⟩) = [true, false] := by
  decide +kernel

/-- Finding (depends on the reading): if the three years of art. 13-A n.º 1 run from the conclusion
of the project, a breach at or after three years from it triggers no ban at any later date. It is
not a defect if the law chose that limit, or if the period runs from the breach. -/
theorem art13A_late_breach_no_ban (c breach t : Date) (hb : plusYears c 3 ≤ breach) (ht : breach ≤ t) :
    applicationBarred true c t = false := by
  simp only [applicationBarred, Bool.true_and, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  show ¬ t.key < (plusYears c 3).key
  have h1 : (plusYears c 3).key ≤ breach.key := hb
  have h2 : breach.key ≤ t.key := ht
  omega

/-- Finding (depends on the reading, as above): stopping the equipment in year 4–6 is a breach of
art. 13 n.º 1 d) and yet bars nothing. -/
theorem art13A_maintenance_breach_without_ban :
    let c : Date := ⟨2020, 6, 1⟩
    let stop : Date := ⟨2024, 6, 1⟩
    maintenanceBreach c stop = true ∧ ∀ t : Date, stop ≤ t → applicationBarred true c t = false := by
  refine ⟨by decide, fun t ht => art13A_late_breach_no_ban _ _ t (by decide) ht⟩

end Law.Acts.DLR_5_2010_A.P007
