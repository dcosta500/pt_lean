import Law.Common
import Law.Prazos.Counting

/-!
# DL 84-D/2022, batch 007: transitional gas price stabilisation regime (2023)

## Articles formalized
* art. 2 (eligibility): legal persons consuming gas (alta, média, baixa pressão) with annual consumption
  "superiores a 10 000 m3", minus the three exclusions of n.º 2 (CCGT plants, cogeneration consumption covered by the
  DL 33/2022 Iberian mechanism, clients of the comercializadores de último recurso).
* art. 3 (discount): n.º 1 `A = P(MIBGAS) − 40` €/MWh, n.º 2 cap 40 €/MWh, n.º 3 the resulting energy price must stay
  above 30 €/MWh, n.ºs 4–5 the quantity cap (80 % of 2021 billed consumption, or of 12 × the monthly mean of the first
  12 recorded months), n.º 6 the budget cap (as an input), n.º 7 ERSE publication with a lag of at most 2 business days.
* art. 4 (procedure): discount in the month after billing, once paid (n.º 1); consumption starting from January 2023,
  up to the cap (n.º 2); amount = simple mean of the ERSE daily values × consumption of the billing period (n.º 3);
  weekly report on the first business day (n.º 4); GTG transfer within 10 days (n.º 5); monthly reports by day 10
  of the next month (n.ºs 6–7); quarterly report 30 days after the quarter (n.º 8).
* art. 5 (control): request to the OLMC by 15 Feb 2023 when 2021 data are missing (n.º 2), OLMC answer within 5
  business days on a change of supplier (n.º 3), OLMC reports by the end of Q1 2023 (n.ºs 4–5), suspension of
  transfers on a difference above 10 % (n.ºs 7–8), admissibility of client complaints (n.º 9).
* art. 8 (audits): reports by 30 June 2024 (n.ºs 1–2), refund of the amounts unduly obtained (n.º 5).
* art. 9 (Q1 2023): provisional allocation from supplier information only, settlement within 3 months of the transfer.
* art. 10: payments start February 2023 and may be settled until 30 June 2024 (consumption billed in 2023).
* art. 11: in force from the day after publication (DR of 2022-12-09, so 2022-12-10) until 31 December 2023.

## Modelling choices and readings
* Prices in cents per MWh (`Int`); consumption in kWh (`Nat`) for the discount and in m³ for the art. 2 threshold.
  A discount amount is `cents/MWh × kWh`, i.e. units of 10⁻³ cent, kept exact (the act states no rounding).
* Art. 3 n.º 1 can be negative (P < 40 €/MWh); a negative "desconto" is read as no discount (floor at 0).
* Art. 3 n.º 3 is strict ("inferior ou igual a 30"): on a cent grid the largest admissible discount leaves
  30,01 €/MWh (`discountPerMWh`); it is proved admissible and maximal.
* Art. 4 n.º 3 averages the daily values published under art. 3 n.º 7, which is "o valor que resulta da expressão
  prevista no n.º 1". Whether the n.º 2 cap and the zero floor apply to each day (reading A) or to the average
  (reading B) is not said; the two readings are incomparable (`readings_incomparable`). We model reading A in
  `invoiceDiscount` and keep B as `sumReadingB`. Note, not a finding (the practice of the published values decides).
* Art. 3 n.º 5 "produto de doze com a média mensal dos primeiros 12 meses" is the sum of those 12 months; with fewer
  than 12 recorded months the base is undefined (`none`). "não haja registo de consumos durante todo o ano de 2021"
  is read as "no record covering all of 2021" (a `Bool` input).
* Art. 2 does not say which year the "consumos anuais" are measured in: the annual figure is an input.
* Art. 4 n.º 2 + art. 11: eligible consumption periods start between 1 Jan 2023 and 31 Dec 2023 (reading).
* Art. 4 n.º 5 "10 dias" and n.º 8 "30 dias" are counted under CC art. 279 (`ccEnd pt`); art. 5 n.º 3 "dias úteis"
  and art. 3 n.º 7 "dias úteis" with `addC (Cal.biz pt)`. Days are `Date.toDays` numbers.
* Art. 5 n.º 7: the 10 % difference is measured against the figure of the network operator (ORD/ORT) (reading).
* Judgment / external facts (regular constitution, DL 33/2022 coverage, client authorisation, impact on the discount,
  amounts due after audit, budget allocation of n.º 6) are inputs.

## Findings
None.

## Notes (not findings)
* `support_zero_iff`, `support_le_cap`, `support_saturates`: support is positive only above 40 €/MWh and saturates
  at 80 €/MWh. `floor_idle`: the n.º 3 floor never binds when the energy price is at least 70,01 €/MWh.
* `readings_incomparable`: capping/flooring daily values vs the average gives 40 vs 20 €/MWh on (120, 40) €/MWh and
  20 vs 0 €/MWh on (20, 60) €/MWh.
* `totalQty_le`: the per-invoice application of art. 4 n.ºs 2–3 never exceeds the art. 3 n.º 4/5 cap.
* Art. 4 n.º 2 cites only "o limite previsto no n.º 4 do artigo anterior", not n.º 5; n.º 5 itself states the cap
  for points without 2021 records, so nothing is lost.
* `december_2023_gap`: December 2023 consumption billed in January 2024 gets its discount applied in February 2024
  (art. 4 n.º 1), after the art. 11 term, and art. 10's payment window covers only consumption "faturados em 2023".
  The act gives no settlement deadline for it, but no rule is removed (effects of facts during vigência survive).
* `q1_settlement_within_art10`: every art. 9 settlement of a Q1 2023 transfer falls before 30 June 2024.
* Art. 2 n.º 1 lists all three gas pressure levels, so the pressure condition does not restrict anything.

## Left out
Art. 5 n.ºs 1, 6, 10 and art. 8 n.ºs 3–4 (competence and responsibility, nothing to compute) are covered only by the
article-level definitions below; the n.º 6 budget allocation is an external amount.
-/

namespace Law.Acts.DL_84_D_2022.P007

open Law Law.Prazos

/-! ## Art. 2 — eligibility -/

inductive Pressure | alta | media | baixa
  deriving DecidableEq, Repr

structure Consumer where
  legalPerson : Bool          -- pessoa coletiva regularmente constituída
  pressure : Option Pressure  -- `none`: not a gas consumer
  annualM3 : Nat              -- annual consumption at the delivery point, m³
  ccgt : Bool                 -- n.º 2 a)
  cogenCoveredByDL33 : Bool   -- n.º 2 b) (consumption covered by the DL 33/2022 mechanism)
  curClient : Bool            -- n.º 2 c)

/-- Source: DL 84-D/2022 [corpo] art. 2 n.º 1 (vigor 2023-04-06). Annual consumption threshold, m³ (strict). -/
def thresholdM3 : Nat := 10000

/-- Source: DL 84-D/2022 [corpo] art. 2 n.ºs 1–2 (vigor 2023-04-06). Eligibility of a delivery point / consumption. -/
def eligible (c : Consumer) : Bool :=
  c.legalPerson && c.pressure.isSome && decide (c.annualM3 > thresholdM3) &&
  !c.ccgt && !c.cogenCoveredByDL33 && !c.curClient

theorem threshold_strict (c : Consumer) (h : c.annualM3 = 10000) : eligible c = false := by
  simp [eligible, thresholdM3, h]

/-! ## Art. 3 — the discount -/

/-- Source: DL 84-D/2022 [corpo] art. 3 n.º 1 (vigor 2023-09-05). `A = P − 40`, cents/MWh (may be negative). -/
def rawSupport (p : Int) : Int := p - 4000

/-- Source: DL 84-D/2022 [corpo] art. 3 n.º 2 (vigor 2023-09-05). Cap of 40 €/MWh, excluding taxes. -/
def capSupport : Int := 4000

/-- Art. 3 n.ºs 1–2 applied to one value, with a negative result read as no discount. -/
def support (p : Int) : Int := max 0 (min (rawSupport p) capSupport)

/-- Source: DL 84-D/2022 [corpo] art. 3 n.º 3 (vigor 2023-09-05). Resulting energy price must exceed 30 €/MWh. -/
def floorOk (energyPrice d : Int) : Prop := energyPrice - d > 3000

/-- Art. 3 n.º 3 on a cent grid: the discount actually applied, given support `a` and the energy price. -/
def discountPerMWh (a energyPrice : Int) : Int := max 0 (min a (energyPrice - 3001))

theorem support_le_cap (p : Int) : 0 ≤ support p ∧ support p ≤ 4000 := by
  simp only [support, rawSupport, capSupport]; omega

theorem support_zero_iff (p : Int) : support p = 0 ↔ p ≤ 4000 := by
  simp only [support, rawSupport, capSupport]; omega

theorem support_saturates (p : Int) (h : 8000 ≤ p) : support p = 4000 := by
  simp only [support, rawSupport, capSupport]; omega

theorem discount_floorOk (a e : Int) (h : 0 < discountPerMWh a e) : floorOk e (discountPerMWh a e) := by
  simp only [discountPerMWh, floorOk] at *; omega

theorem discount_maximal (a e d : Int) (h0 : 0 ≤ d) (ha : d ≤ a) (hf : floorOk e d) :
    d ≤ discountPerMWh a e := by
  simp only [discountPerMWh, floorOk] at *; omega

theorem floor_idle (p e : Int) (h : 7001 ≤ e) : discountPerMWh (support p) e = support p := by
  simp only [discountPerMWh, support, rawSupport, capSupport]; omega

/-- Source: DL 84-D/2022 [corpo] art. 3 n.ºs 4–5 (vigor 2023-09-05). Base of the quantity cap, kWh:
2021 billed consumption, or 12 × the mean of the first 12 recorded months (= their sum); undefined otherwise. -/
def capBase (full2021 : Bool) (c2021 : Nat) (first12 : List Nat) : Option Nat :=
  if full2021 then some c2021 else if first12.length = 12 then some first12.sum else none

/-- Art. 3 n.ºs 4–5: 80 % of the base (floored to whole kWh; the act states no rounding). -/
def capQty (base : Nat) : Nat := base * 80 / 100

/-- Source: DL 84-D/2022 [corpo] art. 3 n.º 6 (vigor 2023-09-05). Total support limited to the budget allocation. -/
def withinBudget (allocation totalPaid : Int) : Prop := totalPaid ≤ allocation

/-- Source: DL 84-D/2022 [corpo] art. 3 n.º 7 (vigor 2023-09-05). The value for day `d` must be published by the
2nd business day after `d`. -/
def publicationDeadline (d : Nat) : Nat := addC (Cal.biz pt) d 2

/-! ## Art. 4 — procedure -/

/-- Month index `y*12 + (m-1)`. -/
def mIdx (y m : Nat) : Nat := y * 12 + (m - 1)

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Discount applied in the month after the billing
month, provided the invoice has been paid. -/
def discountMonth (billingMonth : Nat) (paid : Bool) : Option Nat :=
  if paid then some (billingMonth + 1) else none

structure Invoice where
  periodStart : Date
  consKWh : Nat
  dailyPrices : List Int   -- MIBGAS D+1 prices, cents/MWh, over the billing period

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 2 (vigor 1900-01-01) and art. 11 (vigor 1900-01-01). Consumption periods
starting from January 2023 (and within the act's vigência). -/
def periodEligible (i : Invoice) : Bool := decide (⟨2023, 1, 1⟩ ≤ i.periodStart) && decide (i.periodStart ≤ ⟨2023, 12, 31⟩)

/-- Art. 4 n.º 2: quantity discounted on an invoice given the remaining cap. -/
def invoiceQty (remaining : Nat) (i : Invoice) : Nat := if periodEligible i then min i.consKWh remaining else 0

/-- Art. 4 n.º 2: total quantity discounted over a sequence of invoices, starting from the cap. -/
def totalQty : Nat → List Invoice → Nat
  | _, [] => 0
  | r, i :: is => invoiceQty r i + totalQty (r - invoiceQty r i) is

theorem totalQty_le (r : Nat) (is : List Invoice) : totalQty r is ≤ r := by
  induction is generalizing r with
  | nil => simp [totalQty]
  | cons i is ih =>
    have h1 := ih (r - invoiceQty r i)
    have h2 : invoiceQty r i ≤ r := by unfold invoiceQty; split <;> omega
    simp only [totalQty]; omega

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Discount = simple mean of the daily values ×
quantity; reading A (cap/floor on each day). Exact value × number of days, in 10⁻³ cent × days. -/
def invoiceDiscountTimesDays (remaining : Nat) (i : Invoice) : Int :=
  (i.dailyPrices.map support).sum * (invoiceQty remaining i : Int)

/-- Reading A summed over days (before division by the number of days). -/
def sumReadingA (ps : List Int) : Int := (ps.map support).sum
/-- Reading B: average the raw n.º 1 values, then cap and floor (summed form: cap × number of days). -/
def sumReadingB (ps : List Int) : Int := max 0 (min (ps.map rawSupport).sum (capSupport * ps.length))

theorem readings_incomparable :
    sumReadingA [12000, 4000] = 4000 ∧ sumReadingB [12000, 4000] = 8000 ∧
    sumReadingA [2000, 6000] = 2000 ∧ sumReadingB [2000, 6000] = 0 := by decide

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Weekly report: first business day of the week
starting on Monday `mon`, about the previous week's invoicing. -/
def weeklyReportDay (mon : Nat) : Nat := roll (Cal.biz pt) mon

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 5 (vigor 1900-01-01). GTG transfer within 10 days of the report. -/
def transferDeadline (report : Nat) : Nat := ccEnd pt report 10

/-- Source: DL 84-D/2022 [corpo] art. 4 n.ºs 6–7 (vigor 1900-01-01). Reports on month `m` of year `y` by the 10th day
of the following month (GTG; ORD and ORT). -/
def monthlyReportDeadline (y m : Nat) : Date := addMonths ⟨y, m, 10⟩ 1

/-- Source: DL 84-D/2022 [corpo] art. 4 n.º 8 (vigor 1900-01-01). Quarterly report by 30 days after the quarter's
last day `qEnd`. -/
def quarterlyReportDeadline (qEnd : Nat) : Nat := ccEnd pt qEnd 30

/-! ## Art. 5 — control of consumption and payments -/

/-- Source: DL 84-D/2022 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Request to the OLMC, by 15 Feb 2023, when the
supplier lacks 2021 data, subject to the client's authorisation. -/
def mustRequestOLMC (has2021 authorised : Bool) : Bool := !has2021 && authorised
def olmcRequestDeadline : Date := ⟨2023, 2, 15⟩

/-- Source: DL 84-D/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). OLMC answers a new supplier within 5 business days. -/
def olmcAnswerDeadline (request : Nat) : Nat := addC (Cal.biz pt) request 5

/-- Source: DL 84-D/2022 [corpo] art. 5 n.ºs 4–5 (vigor 1900-01-01). OLMC reports to suppliers, GTG and ERSE by the
end of the first quarter of 2023. -/
def olmcReportDeadline : Date := ⟨2023, 3, 31⟩

/-- Source: DL 84-D/2022 [corpo] art. 5 n.ºs 7–8 (vigor 1900-01-01). Transfers are suspended (and ERSE informed)
when supplier and network-operator consumption figures differ by more than 10 % of the operator's figure. -/
def suspendTransfers (operator supplier : Nat) : Bool :=
  decide (100 * (max operator supplier - min operator supplier) > 10 * operator)

theorem suspend_cliff : suspendTransfers 1000 1100 = false ∧ suspendTransfers 1000 1101 = true := by decide

/-- Source: DL 84-D/2022 [corpo] art. 5 n.º 9 (vigor 1900-01-01). A client complaint to ERSE is admissible when the
application of the regime affects the discount amount. -/
def complaintAdmissible (impactsDiscount : Bool) : Bool := impactsDiscount

/-! ## Art. 8 — audits -/

/-- Source: DL 84-D/2022 [corpo] art. 8 n.ºs 1–2 (vigor 1900-01-01). Audit reports to ERSE by 30 June 2024. -/
def auditDeadline : Date := ⟨2024, 6, 30⟩

/-- Source: DL 84-D/2022 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Refund of amounts unduly obtained. -/
def refund (received due : Cents) : Cents := max 0 (received - due)

/-! ## Art. 9 — first quarter of 2023 -/

/-- Source: DL 84-D/2022 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Transfers in Q1 2023 rely only on supplier data
and are provisional. -/
def provisional (transfer : Date) : Bool := transfer.y == 2023 && decide (transfer.m ≤ 3)

/-- Source: DL 84-D/2022 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Settlement within three months of the transfer. -/
def settlementDeadline (transfer : Date) : Date := addMonths transfer 3

/-! ## Arts. 10–11 — payment window and vigência -/

/-- Source: DL 84-D/2022 [corpo] art. 10 (vigor 2023-04-06). Payments for consumption billed in 2023 start in
February 2023 and may be settled until 30 June 2024. -/
def paymentAllowed (billedYear : Nat) (pay : Date) : Bool :=
  billedYear == 2023 && decide (⟨2023, 2, 1⟩ ≤ pay) && decide (pay ≤ ⟨2024, 6, 30⟩)

/-- Source: DL 84-D/2022 [corpo] art. 11 (vigor 1900-01-01). In force from the day after publication
(2022-12-09) until 31 December 2023. -/
def inForce (d : Date) : Bool := decide (⟨2022, 12, 10⟩ ≤ d) && decide (d ≤ ⟨2023, 12, 31⟩)

theorem q1_settlement_within_art10 (t : Date) (hp : provisional t = true) (hd : t.d ≤ 31) :
    settlementDeadline t ≤ auditDeadline := by
  simp [provisional] at hp
  obtain ⟨hy, hm⟩ := hp
  show (addMonths t 3).key ≤ auditDeadline.key
  simp only [addMonths, Date.key, auditDeadline, hy]
  have : min t.d (Date.daysInMonth (2023 + (t.m - 1 + 3) / 12) ((t.m - 1 + 3) % 12 + 1)) ≤ 31 :=
    Nat.le_trans (Nat.min_le_left _ _) hd
  omega

/-- December 2023 consumption billed in January 2024: discount month February 2024 (after the art. 11 term) and
outside art. 10's "faturados em 2023". -/
theorem december_2023_gap :
    discountMonth (mIdx 2024 1) true = some (mIdx 2024 2) ∧
    inForce ⟨2024, 2, 1⟩ = false ∧ paymentAllowed 2024 ⟨2024, 2, 15⟩ = false ∧
    periodEligible ⟨⟨2023, 12, 1⟩, 1, []⟩ = true := by decide

end Law.Acts.DL_84_D_2022.P007
