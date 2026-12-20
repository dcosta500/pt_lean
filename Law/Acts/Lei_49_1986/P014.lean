import Law.Common

/-!
# Lei 49/1986 (Orçamento do Estado para 1987), arts. 55, 61, 62, 65, 68, 70, 72, 78, 81-85

## Articles formalized
* 55: the eight taxes and fees abolished by n.º 1 (a closed list); n.º 2 report deadline 31-03-1987.
* 61: authorization ceilings: 150 000$00 deduction limit with the 100 000$00 / 200 000$00 + 50 000$00 per child
  insurance and pension sub-limits (c); fund-contribution fee of at most 0,1 % (g); the 1987-1988 cost uplift by a
  factor of at most two (n.º 2).
* 62: authorized inheritance-tax exemption of «poupança-reformados» deposits for the surviving spouse and children,
  up to 1 500 contos; capital-tax exemption for joint accounts of spouses or first-degree relatives, up to 1 500 contos.
* 65: n.º 3 exclusion from imposto profissional of resident workers posted abroad under cooperation agreements in the
  service of companies with effective seat in Portugal; n.º 2 review within 180 days.
* 68: ISP unit value = retail price minus cost (n.º 1), cost = sum of the n.º 2 components plus IIC, IVA and import
  duties; the n.º 4 variation rules around the n.º 3 band.
* 70: suspension of tax enforcement for workers with wages in arrears, until two months after regularisation.
* 72: social-security contribution exemption of meal allowances up to 500$00 per working day, from 31-03-1987.
* 78: FEF of 89,5 milhões de contos for 1987, split 60 % current / 40 % capital.
* 81: 350 000 contos for the district assemblies; 15 % of governos civis receipts, due on day 10 of the next month.
* 82: ceiling of 300 000 contos for the 1987 State share in junta-de-freguesia seats.
* 83: fire-service tax collected by municipalities; § 5.º percentages transferred by 30 June (1987).
* 84: sisa wholly municipal in 1987, delivered by day 15 of the next month, net of the 1,5 % collection charge.
* 85: 37,5 % of the tourism IVA to the local authorities, the share of the tourism bodies, and the 1986 + 14 % floor.

## Modelling choices and readings
* Money is in escudos (`Escudos := Int`); 1 conto = 1 000$00. Rates use `Law.Rate` (milli-percent); products
  `Escudos × Rate` are exact in units of 10⁻⁵ escudo. The statute states no rounding.
* Authorizations (61, 62, 65 n.º 2) are modelled as the ceilings the Government may not exceed.
* Entry into force: 1-1-1987 (art. 90, defined locally); art. 65 n.º 2's 180 days are counted from it.
* 68 n.º 3's table is missing from the DB ("ver documento original"): the band limits are parameters `lower`/`upper`.
  n.º 4 b) "se a descida ultrapassar num período de quatro meses 15% dos mesmos limites" is read as the shortfall
  below the lower limit, sustained over a four-month window, being more than 15 % of that limit (strict); n.º 4 c) "em
  pelo menos 10%" is the excess over the upper limit being at least 10 % of it (inclusive). The four-month persistence
  is a `Bool` input.
* 70: "até dois meses após a regularização" is calendar months with the day clamped to the month's end, inclusive.
* 84: "valor percentual de encargos de cobrança liquidada de 1,5%" is read as 1,5 % of the amount collected retained
  by the State; the municipality receives 98,5 %.
* 85 n.º 2 points to "a alínea b) do n.º 1 deste artigo", but n.º 1 has no alíneas (see Findings).

## Findings
* 85 n.º 2: «50% das receitas a que se refere a alínea b) do n.º 1 deste artigo serão entregues directamente a esses
  órgãos». N.º 1 of art. 85 has no alíneas, so the reference is to an alínea that does not exist.
  N.º 4, which speaks of the 37,5 % going to municipalities and tourism bodies, shows that the
  receipts meant are those of n.º 1, and the tourism bodies receive half of them.
  `art85_readings_differ` compares this with the reference taken as designating nothing, a reading
  that is set aside. This is a rule of the 1987 budget («Em 1987»), which no longer has effect.

## Notes (not findings)
* 61 c): if the 150 000$00 limit of CIC art. 30 b) is a single limit per return, the couple sub-limit of 200 000$00
  (and any per-child increment) can never bind (`art61c_couple_sublimit_dead_if_single_cap`). CIC art. 30 b) is not
  in the DB, so this depends on an unread text.
* 68 n.º 1 does not floor the ISP at zero: a cost above the retail price gives a negative unit value
  (`art68_negative_if_cost_exceeds_price`); n.º 4 b) is the only corrective. Non-fuel products may exceed the upper
  limit with no corrective at all (`art68_nonfuel_excess_never_corrected`).
* 81 and 82 against the 1985 Budget (Lei 2-B/1985 arts. 61 and 62, read from the DB): the district-assembly amount
  rises from 300 000 to 350 000 contos, the parish-seat ceiling falls from 500 000 to 300 000 contos
  (`budget_1985_vs_1987`). The 15 % share is unchanged.
* 81 n.º 2 / 84: the December obligations fall due in January 1988.

## Left out
Arts. 66 and 77 are triaged as superseded (1987-only). 55 n.º 2, 68 n.º 5, 70 n.º 3 and 83 n.º 1's reference to
Lei 10/79 carry no decidable condition beyond the deadline modelled.
-/

namespace Law.Acts.Lei_49_1986.P014

open Law

/-- Escudos (1 conto = 1000 escudos). -/
abbrev Escudos := Int

def contos (n : Int) : Escudos := n * 1000

/-- Day `d` of the month after `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, d⟩ else ⟨y, m + 1, d⟩

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 49/1986 [corpo] art. 90 (vigor 1900-01-01). The law enters into force on 1 January 1987. -/
def entryIntoForce : Date := ⟨1987, 1, 1⟩

/-! ## Article 55 -/

/-- Source: Lei 49/1986 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Taxes and fees named in n.º 1 a)-h), plus any
other levy. -/
inductive Levy where
  | fishing            -- a) imposto sobre pescas
  | armsTrade          -- b) imposto do comércio de armamento e munições
  | forestDevelopment  -- c) imposto de desenvolvimento florestal
  | oilConcessionPremia -- d) prémios por concessões petrolíferas
  | surcharges1921_1963 -- e) adicionais DL 45458 / Lei 1135
  | importedCoalFees   -- f) taxas sobre carvões importados
  | surcharges1925_1936 -- g) adicionais Lei 1788 / DL 26209
  | tonnageMaritime    -- h) imposto de tonelagem e de comércio marítimo
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 55 n.º 1 (vigor 1900-01-01). A levy is abolished iff it is one of a)-h). -/
def art55Abolished : Levy → Bool
  | .other => false
  | _ => true

/-- Source: Lei 49/1986 [corpo] art. 55 n.º 2 (vigor 1900-01-01). Deadline for the report to the Assembleia on the
fiscal-nature fees of economic coordination bodies. -/
def art55ReportDeadline : Date := ⟨1987, 3, 31⟩

def art55ReportOnTime (d : Date) : Bool := decide (d ≤ art55ReportDeadline)

/-! ## Article 61 -/

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 1 c) (vigor 1900-01-01). New limit of the CIC art. 30 b) deduction. -/
def art61cDeductionLimit : Escudos := 150000

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 1 c) (vigor 1900-01-01). Sub-limit for health-insurance premiums and
pension contributions: 100 000$00 for a single taxpayer, 200 000$00 for a couple, plus 50 000$00 per child. -/
def art61cInsuranceSublimit (couple : Bool) (children : Nat) : Escudos :=
  (if couple then 200000 else 100000) + 50000 * (children : Int)

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 1 c) (vigor 1900-01-01). Reading in which the 150 000$00 is a single cap
on the whole deduction: insurance/pension items count up to their sub-limit, and the total is capped. -/
def art61cDeductionSingleCap (otherItems insuranceItems : Escudos) (couple : Bool) (children : Nat) : Escudos :=
  min art61cDeductionLimit (max 0 otherItems + min (max 0 insuranceItems) (art61cInsuranceSublimit couple children))

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 1 g) (vigor 1900-01-01). The fee on contributions to pension funds, paid
by the managing entities to the Instituto de Seguros de Portugal, may not exceed 0,1 %. -/
def art61gFeeAuthorized (fee : Rate) : Bool := decide (0 ≤ fee ∧ fee ≤ 100)

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 2 (vigor 1900-01-01). In 1987 and 1988 the a) contributions count as a
cost of the exercise multiplied by a factor (milli-percent, 100 % = 100000) not above two. -/
def art61FactorAuthorized (year : Nat) (factor : Rate) : Bool :=
  (year == 1987 || year == 1988) && decide (0 ≤ factor ∧ factor ≤ 200000)

/-- Source: Lei 49/1986 [corpo] art. 61 n.º 2 (vigor 1900-01-01). Cost of the exercise for contributions `x`
(units of 10⁻⁵ escudo); outside 1987-1988 or above the factor two, the plain amount. -/
def art61Cost (year : Nat) (factor : Rate) (x : Escudos) : Int :=
  if art61FactorAuthorized year factor then scaled x factor else scaled x 100000

/-- If the 150 000$00 is one cap per return, a couple's insurance sub-limit (200 000$00 or more) never binds: the
result is the same as with no insurance sub-limit at all. -/
theorem art61c_couple_sublimit_dead_if_single_cap (o i : Escudos) (k : Nat) :
    art61cDeductionSingleCap o i true k = min art61cDeductionLimit (max 0 o + max 0 i) := by
  unfold art61cDeductionSingleCap art61cInsuranceSublimit art61cDeductionLimit Escudos at *
  simp only [if_true]
  omega

theorem art61_cost_le_double (y : Nat) (f : Rate) (x : Escudos) (hx : 0 ≤ x) :
    art61Cost y f x ≤ scaled x 200000 := by
  unfold art61Cost art61FactorAuthorized scaled Escudos Rate at *
  split
  · rename_i h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    exact Int.mul_le_mul_of_nonneg_left h.2.2 hx
  · exact Int.mul_le_mul_of_nonneg_left (by decide) hx

/-! ## Article 62 -/

def art62Cap : Escudos := contos 1500

/-- Source: Lei 49/1986 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Authorized inheritance-tax exemption on a
«poupança-reformados» deposit (DL 136/86) transmitted on death to the surviving spouse or a child, up to 1 500 contos. -/
def art62ExemptOnDeath (spouseOrChild isPoupancaReformados : Bool) (deposit : Escudos) : Escudos :=
  if spouseOrChild && isPoupancaReformados then min art62Cap (max 0 deposit) else 0

/-- Source: Lei 49/1986 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Authorized capital-tax exemption of a joint
«poupança-reformados» account whose holders are spouses or first-degree relatives, up to 1 500 contos. -/
def art62JointAccountExempt (holdersSpousesOrFirstDegree : Bool) (balance : Escudos) : Escudos :=
  if holdersSpousesOrFirstDegree then min art62Cap (max 0 balance) else 0

theorem art62_exempt_le_cap (a b : Bool) (d : Escudos) : art62ExemptOnDeath a b d ≤ art62Cap := by
  unfold art62ExemptOnDeath art62Cap contos Escudos at *; split <;> omega

/-! ## Article 65 -/

/-- Source: Lei 49/1986 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The Government may review the taxation of posted
workers within 180 days (counted from the entry into force). -/
def art65ReviewDeadline : Date := entryIntoForce.addDays 180

/-- Source: Lei 49/1986 [corpo] art. 65 n.º 3 (vigor 1900-01-01). Excluded from imposto profissional under CIP art. 2
§ 4.º: residents posted abroad under cooperation agreements in the service of companies with effective seat in the
mainland or the autonomous regions (the n.º 2 conditions, cumulative). -/
def art65ExcludedFromIP (resident postedAbroad underCooperationAgreement employerSeatInPortugal : Bool) : Bool :=
  resident && postedAbroad && underCooperationAgreement && employerSeatInPortugal

/-- The 180 days run to 30 June 1987. -/
theorem art65_deadline : art65ReviewDeadline = ⟨1987, 6, 30⟩ := by decide +kernel

/-! ## Article 68 -/

/-- Source: Lei 49/1986 [corpo] art. 68 n.º 2 (vigor 1900-01-01). Cost of a product: customs value at refinery exit,
reserve-obligation compensation, financial-exchange cost and Sines port fee, marketing margin, plus imposto interno de
consumo, IVA and import duties. -/
structure Art68Cost where
  customsValue : Escudos
  reserveCompensation : Escudos
  financialAndSines : Escudos
  marketingMargin : Escudos
  iic : Escudos
  iva : Escudos
  importDuties : Escudos

def Art68Cost.total (c : Art68Cost) : Escudos :=
  c.customsValue + c.reserveCompensation + c.financialAndSines + c.marketingMargin + c.iic + c.iva + c.importDuties

/-- Source: Lei 49/1986 [corpo] art. 68 n.º 1 (vigor 1900-01-01). The ISP unit value is the retail price minus the
cost. -/
def art68IspUnit (retailPrice : Escudos) (c : Art68Cost) : Escudos := retailPrice - c.total

/-- Correction the Government must make under n.º 4. -/
inductive Art68Action where
  | none
  | raiseToBand   -- b): adjust retail prices so the ISP returns to the band
  | lowerToBand   -- c): adjust fuel-oil prices so the ISP returns to the band
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 68 n.º 4 (vigor 1900-01-01). Given the n.º 3 band `[lower, upper]` (table
missing from the DB), the ISP rate and whether the deviation lasted a four-month period: below the band by more than
15 % of the lower limit → b) correction (all products); for fuel oils, above the band by at least 10 % of the upper
limit → c) correction; otherwise (a) the rate may lie outside the band. -/
def art68Action (fuelOil : Bool) (lower upper isp : Escudos) (fourMonths : Bool) : Art68Action :=
  if fourMonths && decide (100 * (lower - isp) > 15 * lower) then .raiseToBand
  else if fuelOil && fourMonths && decide (100 * (isp - upper) ≥ 10 * upper) then .lowerToBand
  else .none

theorem art68_negative_if_cost_exceeds_price (p : Escudos) (c : Art68Cost) (h : p < c.total) :
    art68IspUnit p c < 0 := by
  unfold art68IspUnit Escudos at *; omega

/-- A non-fuel product above the band is never corrected, however large the excess (n.º 4 a)). -/
theorem art68_nonfuel_excess_never_corrected (l u isp : Escudos) (m : Bool) (hl : 0 ≤ l) (h : u ≤ isp)
    (hlu : l ≤ u) : art68Action false l u isp m = .none := by
  unfold art68Action
  have : ¬(100 * (l - isp) > 15 * l) := by unfold Escudos at *; omega
  simp [this]

/-- A shortfall of exactly 15 % of the lower limit does not trigger b) ("ultrapassar"), while a fuel-oil excess of
exactly 10 % does trigger c) ("pelo menos"). -/
theorem art68_thresholds :
    art68Action false 1000 2000 850 true = .none ∧ art68Action false 1000 2000 849 true = .raiseToBand ∧
    art68Action true 1000 2000 2200 true = .lowerToBand ∧ art68Action true 1000 2000 2199 true = .none := by
  decide

/-! ## Article 70 -/

/-- Source: Lei 49/1986 [corpo] art. 70 n.º 1 and n.º 2 (vigor 1900-01-01). A tax enforcement against a worker with
wages in arrears who proves it is suspended at date `now` until two months after the regularisation of the wages
(`regularised = none` while the arrears persist); after that it is renewed. -/
def art70Suspended (wagesInArrearsProven : Bool) (regularised : Option Date) (now : Date) : Bool :=
  wagesInArrearsProven &&
    match regularised with
    | none => true
    | some r => decide (now ≤ addMonths r 2)

theorem art70_suspended_while_unpaid (now : Date) : art70Suspended true none now = true := rfl

/-- Regularised on 31 December 1986: still suspended on 28 February 1987, renewed from 1 March 1987. -/
theorem art70_example :
    art70Suspended true (some ⟨1986, 12, 31⟩) ⟨1987, 2, 28⟩ = true ∧
    art70Suspended true (some ⟨1986, 12, 31⟩) ⟨1987, 3, 1⟩ = false := by decide

/-! ## Article 72 -/

/-- Source: Lei 49/1986 [corpo] art. 72 (vigor 1900-01-01). Start date of the exemption. -/
def art72Start : Date := ⟨1987, 3, 31⟩

/-- Source: Lei 49/1986 [corpo] art. 72 (vigor 1900-01-01). Part of a meal allowance (cash or lunch vouchers) exempt
from taxa social única on a working day `d`: up to 500$00, from 31-03-1987. -/
def art72ExemptPerDay (d : Date) (workingDay : Bool) (allowance : Escudos) : Escudos :=
  if workingDay && decide (art72Start ≤ d) then min 500 (max 0 allowance) else 0

theorem art72_le_500 (d : Date) (w : Bool) (a : Escudos) : art72ExemptPerDay d w a ≤ 500 := by
  unfold art72ExemptPerDay Escudos at *; split <;> omega

/-! ## Article 78 -/

/-- Source: Lei 49/1986 [corpo] art. 78 n.º 1 (vigor 1900-01-01). FEF for 1987: 89,5 milhões de contos. -/
def art78Fef : Escudos := contos 89500000

/-- Source: Lei 49/1986 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Current transfers: 60 % of the FEF. -/
def art78Current : Escudos := art78Fef * 60 / 100

/-- Source: Lei 49/1986 [corpo] art. 78 n.º 2 (vigor 1900-01-01). Capital transfers: 40 % of the FEF. -/
def art78Capital : Escudos := art78Fef * 40 / 100

/-- The split is exact: 53,7 and 35,8 milhões de contos, summing to the FEF. -/
theorem art78_split :
    art78Current = contos 53700000 ∧ art78Capital = contos 35800000 ∧ art78Current + art78Capital = art78Fef := by
  decide

/-! ## Article 81 -/

/-- Source: Lei 49/1986 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Amount for the district assemblies. -/
def art81Assemblies : Escudos := contos 350000

/-- Source: Lei 49/1986 [corpo] art. 81 n.º 2 (vigor 1900-01-01). State share of governos civis receipts in 1987:
15 %. -/
def art81Share : Rate := 15000

/-- Source: Lei 49/1986 [corpo] art. 81 n.º 2 (vigor 1900-01-01). The share of month `m` of 1987 is due by day 10 of
the following month. -/
def art81Due (m : Nat) : Date := dayOfNextMonth 1987 m 10

theorem art81_december_due_1988 : art81Due 12 = ⟨1988, 1, 10⟩ := rfl

/-! ## Article 82 -/

/-- Source: Lei 49/1986 [corpo] art. 82 (vigor 1900-01-01). State share in the 1987 building of parish seats: at
most 300 000 contos. -/
def art82Ceiling : Escudos := contos 300000

def art82Within (x : Escudos) : Bool := decide (x ≤ art82Ceiling)

/-! ## Comparison with the 1985 Budget -/

/-- Source: Lei 2-B/1985 [decreto] art. 61 n.º 1 (vigor 1900-01-01). 1985 amount for the district assemblies. -/
def assemblies1985 : Escudos := contos 300000

/-- Source: Lei 2-B/1985 [decreto] art. 62 n.º 1 (vigor 1900-01-01). 1985 ceiling for parish seats. -/
def parishSeats1985 : Escudos := contos 500000

theorem budget_1985_vs_1987 :
    art81Assemblies - assemblies1985 = contos 50000 ∧ parishSeats1985 - art82Ceiling = contos 200000 := by decide

/-! ## Article 83 -/

/-- Source: Lei 49/1986 [corpo] art. 83 n.º 3 (vigor 1900-01-01). Deadline (in 1987) for transferring the CA art.
708 § 5.º percentages to the municipalities entitled to them, by amount collected in each concelho. -/
def art83TransferDeadline : Date := ⟨1987, 6, 30⟩

/-- Source: Lei 49/1986 [corpo] art. 83 n.º 2 (vigor 1900-01-01). The § 1.º tax is assessed and collected by the
municipalities. -/
def art83CollectedByMunicipality : Bool := true

def art83TransferOnTime (d : Date) : Bool := decide (d ≤ art83TransferDeadline)

/-! ## Article 84 -/

/-- Source: Lei 49/1986 [corpo] art. 84 (vigor 1900-01-01). Collection charge: 1,5 %. -/
def art84CollectionCharge : Rate := 1500

/-- Source: Lei 49/1986 [corpo] art. 84 (vigor 1900-01-01). Amount of 1987 sisa delivered to the municipality for a
month's collection `x` (10⁻⁵ escudo): the whole sisa less the 1,5 % collection charge. -/
def art84Delivered (x : Escudos) : Int := scaled x (100000 - art84CollectionCharge)

/-- Source: Lei 49/1986 [corpo] art. 84 (vigor 1900-01-01). Collection of month `m` of 1987 is delivered by day 15
of the following month. -/
def art84Due (m : Nat) : Date := dayOfNextMonth 1987 m 15

theorem art84_delivered_plus_charge (x : Escudos) :
    art84Delivered x + scaled x art84CollectionCharge = scaled x 100000 := by
  unfold art84Delivered scaled art84CollectionCharge Escudos Rate at *
  rw [← Int.mul_add]; rfl

/-! ## Article 85 -/

/-- Source: Lei 49/1986 [corpo] art. 85 n.º 1 (vigor 1900-01-01). Share of the IVA on reconstituted tourism tax base
(services in tourism zones / tourism-region municipalities) that is local revenue in 1987: 37,5 %. -/
def art85LocalShare : Rate := 37500

/-- Reading of n.º 2's reference to the non-existent "alínea b) do n.º 1". -/
inductive Art85Reading where
  | literal    -- the reference designates nothing: no fixed share for tourism bodies
  | toNumber1  -- the reference is to the n.º 1 receipts
  deriving DecidableEq, Repr

/-- Source: Lei 49/1986 [corpo] art. 85 n.º 1 and n.º 2 (vigor 1900-01-01). Split of the n.º 1 receipts for tourism
IVA `iva` (10⁻⁵ escudo): (municipality, tourism body). When a local or regional tourism body exists, 50 % of the
receipts go to it directly (on the reading that the reference is to n.º 1). -/
def art85Split (r : Art85Reading) (tourismBodyExists : Bool) (iva : Escudos) : Int × Int :=
  let total := scaled iva art85LocalShare
  match r, tourismBodyExists with
  | .toNumber1, true => (total / 2, total - total / 2)
  | _, _ => (total, 0)

/-- Source: Lei 49/1986 [corpo] art. 85 n.º 3 (vigor 1900-01-01). Floor: the 1987 receipts of each municipality and
tourism body are at least the 1986 receipts (Lei 9/86 art. 76) plus 14 %; in 10⁻⁵ escudo. -/
def art85Floor (received1986 : Escudos) : Int := scaled received1986 114000

def art85WithFloor (computed : Int) (received1986 : Escudos) : Int := max computed (art85Floor received1986)

/-- Finding: n.º 2 cites an alínea that n.º 1 does not have. Taken as designating nothing, the
reference would give the tourism body 0; taken as n.º 1, the reading adopted, half of the 37,5 %. -/
theorem art85_readings_differ (iva : Escudos) (h : 0 < iva) :
    (art85Split .literal true iva).2 = 0 ∧ 0 < (art85Split .toNumber1 true iva).2 := by
  unfold art85Split scaled art85LocalShare Escudos at *
  simp only
  constructor
  · trivial
  · omega

theorem art85_split_sums (r : Art85Reading) (b : Bool) (iva : Escudos) :
    (art85Split r b iva).1 + (art85Split r b iva).2 = scaled iva art85LocalShare := by
  unfold art85Split
  cases r <;> cases b <;> simp only <;> omega

end Law.Acts.Lei_49_1986.P014
