import Law.Common

/-!
# Varios batch 2073: Portarias 275-A/2011, 162/2011, 302/2011, 163/2011, 196/2013, 77-C/2014, 195-D/2015, 81/2015,
# 330/2016, 245/2016, 360/2017

## Articles formalized
* Portaria 275-A/2011 art. único: ASECE discount of 13,8 % on the net energy/fixed-term value (taxes, other
  discounts and the social-tariff discount excluded), for consumption from 1 October 2011 in the first ASECE period.
* Portaria 162/2011 [anexo] art. 2, 3, 7, 8, 14: conditions for a favourable RAN opinion (1 % of the farm area with a
  750 m² cap and its horticultural/livestock exception; 6 m² irrigation huts; 5 m access roads; 300 m² farmhouse with
  the income tests against the minimum wage; ≥ 50 % own produce in storage/processing; 600 m² and the 10-year bar on a
  new extension; 300 m² impermeabilisation).
* Portaria 302/2011 art. 1 (scope) and art. 3 (maximum volatile acidity of liqueur wines by DO and age).
* Portaria 163/2011 art. 7 and 8: minimum natural / acquired alcoholic strength for IG «Terras da Beira»; rosé
  process; vinification outside the area.
* Portaria 196/2013 art. 5: minimum contract duration of 6 months, waivable in writing by the producer; indefinite
  contracts must state termination conditions.
* Portaria 77-C/2014 art. 2: 30 days from invoice; traffic form back within 2 hours; manager sends to INAC by the 3rd
  working day of the following month; which breaches are the carriers'.
* Portaria 195-D/2015 art. 2: reimbursement bands A-D (90/69/37/15 %).
* Portaria 81/2015 [anexo] art. 1: at most 4 research units per laboratory and 6 flexible units.
* Portaria 330/2016 art. 3: free hospital dispensing, who bears the cost, monthly report by the 10th.
* Portaria 245/2016 art. 3 (15 days' notice; exclusion after two failed CDEP), art. 5 (medical certificate 5 working
  days before the start; DFA/JSS exemption), art. 7 (ECTS-weighted mean, rounded half-up to units and to thousandths).
* Portaria 360/2017 art. 2 (lotic/lentic by 2 m dam height), art. 4 (return/retention duties), art. 14 (one-year
  adaptation period; entry into force read locally from art. 15).

## Modelling choices and readings
* Areas in m², heights in cm, lengths in cm, alcohol in tenths of % vol, grades in thousandths. Money in cents.
* "N dias" = calendar days (`Date.addDays`); "dias úteis" use a working-day calendar parameter `wd`.
* Judgment facts ("devidamente justificada", "dimensão relevante", DRAP opinions, document submission) are `Bool`
  inputs. The minimum wage (SMN, Portaria 162/2011 art. 3) and the "lei em vigor" strengths are parameters.
* Portaria 162/2011 art. 3 c) i): "rendimento empresarial líquido" ≥ SMN; the period of comparison is not stated, so
  the SMN reference amount is a parameter of the same period as the income figures.
* Portaria 77-C/2014 art. 2 n.º 4: "mês seguinte" read as the month after receipt of the traffic form.
* Portaria 245/2016 art. 7: the input is the exact weighted mean Σ gᵢ·ECTSᵢ / Σ ECTSᵢ with grades in thousandths;
  rounding half-up as n.º 1 says ("fração não inferior a 0,5"), and the same convention for thousandths (n.º 2).

## Findings
None.

## Notes
* Portaria 302/2011 art. 3 n.º 2 a): Madeira gets 20 meq/l up to 10 years and 25 meq/l for "superiores a 10 e
  inferiores a 20 anos"; a Madeira of exactly 20 years (or older) falls back to the general 30 meq/l
  (`madeira_20_years_general_limit`), whereas Porto at 20 years is held to 20 meq/l. Possibly deliberate (older wines
  carry more volatile acidity); limits are monotone in age for every category (`maxAcidity_monotone_age`).
* Portaria 163/2011 art. 7 n.º 2: alíneas d) and e) repeat b) and c) word for word (drafting duplication).
* Portaria 245/2016: a mean of 9,4996 gives final grade 9 (n.º 1) but 9,500 for PSP use (n.º 2), so it does not count
  as "inferior a 9,500" for art. 3 n.º 10 (`units_and_thousandths_diverge`). Double rounding, not a finding.
* Portaria 360/2017 art. 4 n.º 5 (international competitions may return all species if ICNF authorises) is a special
  rule over the retention duty of n.º 3; encoded with that priority. Art. 14 n.º 1 deadline (2018-11-23) is spent.
* Portaria 196/2013 art. 5: an indefinite contract only needs termination conditions; the 6-month minimum is not
  applied to it (the text attaches the minimum to the duration, which an indefinite contract does not have).

## Left out
Portaria 162/2011 art. 2 n.º 6 (optional extra opinion); Portaria 163/2011 art. 8 n.º 2-3 (other characteristics,
organoleptic requirements: judgment); Portaria 330/2016 art. 3 n.º 3 (content of the information is set by INFARMED);
Portaria 245/2016 art. 3 n.º 1, 3-5, 7-9 (approval by despacho, content of the notice).
-/

namespace Law.Acts.Varios.P2073

open Law

/-! ## Date helpers -/

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- The day before `t`. -/
def prevDay (t : Date) : Date := Date.ofDays (t.toDays - 1)

/-- First working day on or after `t`, searching at most `fuel` days. -/
def firstWorkingFrom (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 => if wd t then t else firstWorkingFrom wd (t.addDays 1) fuel

/-- The `n`-th working day on or after `t` (`t` counted if working), `n ≥ 1`. -/
def nthWorkingFrom (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | 1 => firstWorkingFrom wd t 31
  | n + 2 => nthWorkingFrom wd ((firstWorkingFrom wd t 31).addDays 1) (n + 1)

/-- The `n`-th working day before `t` (`t` itself not counted), searching at most `fuel` days back. -/
def workingDaysBefore (wd : Date → Bool) (t : Date) (n : Nat) : Nat → Date
  | 0 => t
  | fuel + 1 =>
    if n = 0 then t
    else
      let p := prevDay t
      workingDaysBefore wd p (if wd p then n - 1 else n) fuel

/-- Sample calendar for examples: Monday to Friday (holidays ignored). -/
def weekdaysOnly (t : Date) : Bool := decide (Date.weekday t < 5)

/-! ## Portaria 275-A/2011 art. único — ASECE discount -/

/-- Source: Portaria 275-A/2011 [corpo] art. único n.º 1 (vigor 2014-12-30). Discount rate: 13,8 %. -/
def asecePct : Rate := 13800

/-- Source: Portaria 275-A/2011 [corpo] art. único n.º 1 (vigor 2014-12-30). Consumption from 1 October 2011. -/
def aseceFrom : Date := ⟨2011, 10, 1⟩

/-- Source: Portaria 275-A/2011 [corpo] art. único n.º 2 (vigor 2014-12-30). Items of an electricity / natural gas
invoice relevant to the discount base. Taxes, contributions, fees, VAT and late interest are not part of the base. -/
structure Invoice where
  energy : Cents
  fixedOrPowerTerms : Cents
  otherDiscounts : Cents
  socialTariffDiscount : Cents
  vatAndTaxes : Cents
  lateInterest : Cents

/-- Source: Portaria 275-A/2011 [corpo] art. único n.º 2 (vigor 2014-12-30). Base: energy and fixed/power terms, net
of other discounts and of the social-tariff discount; VAT, taxes, fees and late interest excluded. -/
def discountBase (i : Invoice) : Cents :=
  i.energy + i.fixedOrPowerTerms - i.otherDiscounts - i.socialTariffDiscount

/-- Source: Portaria 275-A/2011 [corpo] art. único n.º 1 (vigor 2014-12-30). Discount (in 10⁻⁵ cent) for an eligible
final customer, on consumption from 1 October 2011 within the first ASECE application period; otherwise 0. -/
def aseceDiscount (eligible firstPeriod : Bool) (consumption : Date) (i : Invoice) : Int :=
  if eligible && firstPeriod && decide (aseceFrom ≤ consumption) then scaled (discountBase i) asecePct else 0

/-- Taxes and late interest never change the discount. -/
theorem discount_ignores_taxes (e f : Bool) (c : Date) (i : Invoice) (t l : Cents) :
    aseceDiscount e f c { i with vatAndTaxes := t, lateInterest := l } = aseceDiscount e f c i := rfl

/-! ## Portaria 162/2011 [anexo] art. 2 — agricultural works in RAN -/

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 2 c) (vigor 1900-01-01). Farm types allowed to exceed the area limit
when justified on technical-economic grounds. -/
inductive FarmType
  | horticulturalFruit | floricultural | livestock | olive | wine | other
  deriving DecidableEq, Repr

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 2 c) (vigor 1900-01-01). Absolute cap of 750 m². -/
def agriBuildCapM2 : Nat := 750

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 2 c) (vigor 1900-01-01). Built + impermeabilised area (m²) is within
1 % of the farm area and at most 750 m², unless the farm is of a listed type and the excess is justified. -/
def agriAreaOk (farmType : FarmType) (justified : Bool) (farmAreaM2 builtM2 : Nat) : Bool :=
  (decide (100 * builtM2 ≤ farmAreaM2) && decide (builtM2 ≤ agriBuildCapM2)) ||
  (farmType != .other && justified)

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 1 e n.º 2 (vigor 1900-01-01). Favourable opinion possible for
agricultural support buildings: no viable alternative outside RAN proven (n.º 1), descriptive report (a), IRS/IRC
proof of farmer status (b), area rule (c), and location next to the existing farmstead unless justified (d). -/
def agriBuildingOk (noAlternative report taxProof : Bool) (farmType : FarmType) (areaJustified : Bool)
    (farmAreaM2 builtM2 : Nat) (nearFarmstead relocationJustified : Bool) : Bool :=
  noAlternative && report && taxProof && agriAreaOk farmType areaJustified farmAreaM2 builtM2 &&
  (nearFarmstead || relocationJustified)

/-- Without the exception, the 750 m² cap binds only for farms of at least 7,5 ha (75 000 m²). -/
theorem cap_binds_from_75000 (a b : Nat) (h : a < 75000) (hb : 100 * b ≤ a) :
    agriAreaOk .other false a b = true := by
  simp [agriAreaOk, agriBuildCapM2]; omega

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Hydraulic works: irrigation structures (huts
for pumps/groundwater capture at most 6 m²) or agro-forestry ponds, justified by the farming activity. -/
inductive HydraulicWork
  | irrigation (hutAreaM2 : Nat)
  | pond
  deriving DecidableEq, Repr

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 3 (vigor 1900-01-01). -/
def hydraulicOk (w : HydraulicWork) (justified : Bool) : Bool :=
  justified && match w with
    | .irrigation a => decide (a ≤ 6)
    | .pond => true

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 4 (vigor 1900-01-01). Access roads: justified, platform (with verges
and drainage) at most 5 m wide, permeable or semi-permeable paving, adapted to topography without relevant fill or
cut, natural drainage respected, no waterlogging or erosion. -/
def accessRoadOk (justified : Bool) (widthCm : Nat)
    (permeable topographyAdapted drainageRespected noWaterloggingErosion : Bool) : Bool :=
  justified && decide (widthCm ≤ 500) && permeable && topographyAdapted && drainageRespected &&
  noWaterloggingErosion

/-- Source: Portaria 162/2011 [anexo] art. 2 n.º 5 (vigor 1900-01-01). Fill and excavation: justified by the
agricultural or forestry activity. -/
def earthworksOk (justified : Bool) : Bool := justified

/-! ## Portaria 162/2011 [anexo] art. 3 — farmer's own dwelling -/

/-- Source: Portaria 162/2011 [anexo] art. 3 c) (vigor 1900-01-01). Economic figures of the farm (cents, same period
as the SMN reference amount `smn`). -/
structure FarmEconomics where
  agriIncome : Cents          -- strict agricultural activities
  complementaryIncome : Cents -- complementary agro-rural activities
  netValueAddedPerUTA : Cents

/-- Source: Portaria 162/2011 [anexo] art. 3 c) i) e ii) (vigor 1900-01-01). Viability: net business income
(agricultural plus complementary, the latter at most 50 % of the total) ≥ SMN, and net value added per UTA
greater than 1,5 × SMN. -/
def farmViable (smn : Cents) (e : FarmEconomics) : Bool :=
  let total := e.agriIncome + e.complementaryIncome
  decide (2 * e.complementaryIncome ≤ total) && decide (smn ≤ total) &&
  decide (2 * e.netValueAddedPerUTA > 3 * smn)

/-- Source: Portaria 162/2011 [anexo] art. 3 (vigor 1900-01-01). Inputs for the dwelling exception. -/
structure DwellingRequest where
  noAlternative : Bool        -- a)
  taxProof : Bool             -- b)
  titleAnd10yCommitment : Bool -- c) title, commitment to keep the farm size for 10 years
  drapValidation : Bool       -- d)
  needJustified : Bool        -- e)
  areaM2 : Nat                -- f)
  ownPermanentResidence : Bool -- g)
  isExtension : Bool
  exceptionUsedBefore : Bool  -- h) by the applicant or spouse
  existingLicensed : Bool     -- i)
  inMunicipalPlan : Bool      -- j)

/-- Source: Portaria 162/2011 [anexo] art. 3 (vigor 1900-01-01). All requirements a) to j), cumulatively; h) applies
to new construction, i) to extensions; area at most 300 m². -/
def dwellingOk (smn : Cents) (e : FarmEconomics) (r : DwellingRequest) : Bool :=
  r.noAlternative && r.taxProof && r.titleAnd10yCommitment && farmViable smn e && r.drapValidation &&
  r.needJustified && decide (r.areaM2 ≤ 300) && r.ownPermanentResidence &&
  (if r.isExtension then r.existingLicensed else !r.exceptionUsedBefore) && r.inMunicipalPlan

/-- Income from complementary activities alone can never make a farm viable. -/
theorem complementary_alone_not_viable (smn : Cents) (hs : 0 < smn) (c v : Cents) :
    farmViable smn ⟨0, c, v⟩ = false := by
  simp only [Cents] at *
  simp only [farmViable, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h : 2 * c ≤ 0 + c
  · left; right; unfold Cents at *; omega
  · left; left; exact h

/-! ## Portaria 162/2011 [anexo] art. 7 — industrial/commercial establishments complementary to farming -/

/-- Source: Portaria 162/2011 [anexo] art. 7 e) (vigor 1900-01-01). Storage, packing, shipping, processing or sale
structures: at least 50 % of the projected capacity for produce of the farm itself. -/
def ownProduceShareOk (ownCapacity totalCapacity : Nat) : Bool := decide (totalCapacity ≤ 2 * ownCapacity)

/-- Source: Portaria 162/2011 [anexo] art. 7 (vigor 1900-01-01). Cumulative requirements a)-f); d) only for
extensions, e) only for storage/processing structures. -/
def complementaryEstablishmentOk (noAlternative complementarityJustified drapAttests : Bool)
    (isExtension extensionGrounds : Bool) (isStorage : Bool) (ownCap totalCap : Nat) (inMunicipalPlan : Bool) : Bool :=
  noAlternative && complementarityJustified && drapAttests && (!isExtension || extensionGrounds) &&
  (!isStorage || ownProduceShareOk ownCap totalCap) && inMunicipalPlan

/-! ## Portaria 162/2011 [anexo] art. 8 — extension (alínea g) of DL 73/2009 art. 22 n.º 1) -/

/-- Source: Portaria 162/2011 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Requirements a)-e): total footprint
(existing included) at most 600 m². -/
def art8Ok (complementarity drapAttests : Bool) (totalFootprintM2 : Nat) (inPlan licensed : Bool) : Bool :=
  complementarity && drapAttests && decide (totalFootprintM2 ≤ 600) && inPlan && licensed

/-- Source: Portaria 162/2011 [anexo] art. 8 n.º 2 (vigor 1900-01-01). After an extension is authorised on `auth`, a
new extension is barred for the following 10 years. -/
def newExtensionBarred (auth request : Date) : Bool :=
  decide (request < (⟨auth.y + 10, auth.m, auth.d⟩ : Date))

/-! ## Portaria 162/2011 [anexo] art. 14 — extension of existing dwellings -/

/-- Source: Portaria 162/2011 [anexo] art. 14 (vigor 1900-01-01). Existing building licensed, need justified, total
impermeabilised area (requested extension and other well-being works, d), included) at most 300 m². -/
def art14Ok (licensed justified : Bool) (existingM2 extensionM2 otherWorksM2 : Nat) : Bool :=
  licensed && justified && decide (existingM2 + extensionM2 + otherWorksM2 ≤ 300)

/-! ## Portaria 302/2011 — volatile acidity -/

/-- Source: Portaria 302/2011 [corpo] art. 1 (vigor 1900-01-01). Wines in scope: liqueur wines, and DO/IG wines aged
at least two years or made by special methods. -/
def inScope (liqueur doOrIg : Bool) (ageYears : Nat) (specialMethod : Bool) : Bool :=
  liqueur || (doOrIg && (decide (2 ≤ ageYears) || specialMethod))

/-- Source: Portaria 302/2011 [corpo] art. 3 (vigor 1900-01-01). Liqueur-wine categories with special limits. -/
inductive LiqueurCat
  | madeira
  | portoOrMoscatelDouro
  | setubalMoscatelOrRoxo   -- DO Setúbal with «Moscatel de Setúbal», «Moscatel Roxo» or «Roxo»
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 302/2011 [corpo] art. 3 (vigor 1900-01-01). Maximum volatile acidity (meq/l) by category and age:
general 30 (n.º 1); Madeira 20 (≤ 10 y) / 25 (> 10 and < 20 y); Porto and Moscatel Douro 20 (≤ 20 y); Setúbal
Moscatel / Roxo 25 (≤ 10 y). -/
def maxAcidity : LiqueurCat → Nat → Nat
  | .madeira, a => if a ≤ 10 then 20 else if a < 20 then 25 else 30
  | .portoOrMoscatelDouro, a => if a ≤ 20 then 20 else 30
  | .setubalMoscatelOrRoxo, a => if a ≤ 10 then 25 else 30
  | .other, _ => 30

/-- No category ever exceeds the general 30 meq/l, and limits never decrease with age. -/
theorem maxAcidity_monotone_age (c : LiqueurCat) (a b : Nat) (h : a ≤ b) :
    maxAcidity c a ≤ maxAcidity c b ∧ maxAcidity c b ≤ 30 := by
  cases c <;> simp only [maxAcidity] <;> (repeat' split) <;> omega

/-- A 20-year Madeira falls back to the general limit (30), while a 20-year Porto is held to 20. -/
theorem madeira_20_years_general_limit :
    maxAcidity .madeira 20 = 30 ∧ maxAcidity .madeira 19 = 25 ∧ maxAcidity .portoOrMoscatelDouro 20 = 20 := by decide

/-! ## Portaria 163/2011 — IG «Terras da Beira» -/

/-- Source: Portaria 163/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Wine types. -/
inductive BeiraType
  | stillWhiteRedRose
  | sparkling
  | semiSparkling
  deriving DecidableEq, Repr

/-- Source: Portaria 163/2011 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Minimum natural alcoholic strength of the
musts (tenths of % vol): 9 % vol for still wines; for sparkling bases and semi-sparkling wines "conforme a lei em
vigor" (parameters). -/
def minNaturalStrength (lawSparkling lawSemi : Nat) : BeiraType → Nat
  | .stillWhiteRedRose => 90
  | .sparkling => lawSparkling
  | .semiSparkling => lawSemi

/-- Source: Portaria 163/2011 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Minimum acquired alcoholic strength (tenths of
% vol): 9 % vol for still wines, the law in force for sparkling and semi-sparkling. -/
def minAcquiredStrength (lawSparkling lawSemi : Nat) : BeiraType → Nat
  | .stillWhiteRedRose => 90
  | .sparkling => lawSparkling
  | .semiSparkling => lawSemi

/-- Source: Portaria 163/2011 [decreto] art. 7 n.º 3 e 4 (vigor 1900-01-01). A wine qualifies on vinification:
natural strength met, traditional methods, rosé by «bica aberta» or light maceration, and grapes vinified outside
the area only with case-by-case authorisation plus a favourable opinion of the other region's certifier. -/
def vinificationOk (lawSp lawSemi : Nat) (t : BeiraType) (naturalStrength : Nat) (traditional : Bool)
    (isRose roseProcessOk : Bool) (vinifiedOutside authorised otherCertifierFavourable : Bool) : Bool :=
  decide (minNaturalStrength lawSp lawSemi t ≤ naturalStrength) && traditional && (!isRose || roseProcessOk) &&
  (!vinifiedOutside || (authorised && otherCertifierFavourable))

/-! ## Portaria 196/2013 art. 5 — contract duration -/

/-- Source: Portaria 196/2013 [decreto] art. 5 (vigor 1900-01-01). Duration of a producer-first buyer contract (or
proposal, n.º 3). -/
inductive Duration
  | months (n : Nat)
  | indefinite
  deriving DecidableEq, Repr

/-- Source: Portaria 196/2013 [decreto] art. 5 n.º 1, 2 e 4 (vigor 1900-01-01). At least 6 months unless the producer
refused that term in writing; an indefinite contract must set termination conditions. -/
def durationOk (d : Duration) (producerRefusedInWriting hasTerminationClause : Bool) : Bool :=
  match d with
  | .months n => decide (6 ≤ n) || producerRefusedInWriting
  | .indefinite => hasTerminationClause

/-! ## Portaria 77-C/2014 art. 2 — security fee -/

/-- Source: Portaria 77-C/2014 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Carriers pay INAC's share within 30 days
of the invoice date. -/
def feePaymentDeadline (invoice : Date) : Date := invoice.addDays 30

/-- Source: Portaria 77-C/2014 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Traffic form returned at most 2 hours (120
minutes) after take-off or landing (times in minutes on a common clock). -/
def formReturnedInTime (movementMin returnMin : Nat) : Bool := decide (returnMin ≤ movementMin + 120)

/-- Source: Portaria 77-C/2014 [decreto] art. 2 n.º 4 (vigor 1900-01-01). The airport manager sends the forms to INAC
by the third working day of the month after receipt. -/
def managerSendDeadline (wd : Date → Bool) (received : Date) : Date :=
  nthWorkingFrom wd (firstOfNextMonth received) 3

/-- Source: Portaria 77-C/2014 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Contraordenação (DL 254/2012 art. 55) for a
carrier/operator that fails its own duties (payment in time, n.º 1; form back in time, n.º 2; authentication, n.º 3).
The manager's duty of n.º 4 is not a carrier breach. -/
def carrierBreach (invoice paid : Date) (movementMin returnMin : Nat) (authenticated : Bool) : Bool :=
  decide (feePaymentDeadline invoice < paid) || !formReturnedInTime movementMin returnMin || !authenticated

example : managerSendDeadline weekdaysOnly ⟨2026, 12, 9⟩ = ⟨2027, 1, 5⟩ := by decide +kernel

/-! ## Portaria 195-D/2015 art. 2 — reimbursement bands -/

/-- Source: Portaria 195-D/2015 [decreto] art. 2 n.º 1 (vigor 1900-01-01). -/
inductive Band | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: Portaria 195-D/2015 [decreto] art. 2 n.º 1 (vigor 1900-01-01). State share of the retail price, by band:
A 90 %, B 69 %, C 37 %, D 15 %. -/
def bandRate : Band → Rate
  | .A => 90000 | .B => 69000 | .C => 37000 | .D => 15000

/-- Source: Portaria 195-D/2015 [decreto] art. 2 n.º 1 (vigor 1900-01-01). State reimbursement (10⁻⁵ cent). -/
def stateShare (b : Band) (pvp : Cents) : Int := scaled pvp (bandRate b)

/-- Source: Portaria 195-D/2015 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Band D may hold new medicines, medicines
with reimbursement adjusted by contract, or those placed in a transitional regime after a reasoned opinion. -/
def mayBeBandD (newMedicine contractAdjusted transitionalOpinion : Bool) : Bool :=
  newMedicine || contractAdjusted || transitionalOpinion

/-- The bands are strictly decreasing A > B > C > D, for any positive price. -/
theorem bands_strictly_decreasing (p : Cents) (hp : 0 < p) :
    stateShare .D p < stateShare .C p ∧ stateShare .C p < stateShare .B p ∧ stateShare .B p < stateShare .A p ∧
    stateShare .A p < scaled p 100000 := by
  simp only [stateShare, scaled, bandRate, Cents] at *; omega

/-! ## Portaria 81/2015 [anexo] art. 1 — LNEG structure -/

/-- Source: Portaria 81/2015 [anexo] art. 1 n.º 1 (vigor 1900-01-01). Four nuclear units. -/
def nuclearUnits : Nat := 4

/-- Source: Portaria 81/2015 [anexo] art. 1 n.º 2 e 3 (vigor 1900-01-01). At any time at most 4 research units in each
of the Energy and the Geology and Mines laboratories, and at most 6 flexible units in the management department. -/
def structureOk (energyUnits geologyUnits flexibleUnits : Nat) : Bool :=
  decide (energyUnits ≤ 4) && decide (geologyUnits ≤ 4) && decide (flexibleUnits ≤ 6)

/-- At most 18 units in total (4 nuclear + 4 + 4 research + 6 flexible). -/
theorem total_units_le_18 (e g f : Nat) (h : structureOk e g f = true) : nuclearUnits + e + g + f ≤ 18 := by
  simp [structureOk] at h; unfold nuclearUnits; omega

/-! ## Portaria 330/2016 art. 3 — hospital dispensing -/

/-- Source: Portaria 330/2016 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Who bears the cost. -/
inductive Payer
  | prescribingHospital
  | thirdParty   -- health subsystem, insurer or other entity legally or contractually liable
  deriving DecidableEq, Repr

/-- Source: Portaria 330/2016 [decreto] art. 3 n.º 1 e 2 (vigor 1900-01-01). Dispensing only through SNS hospital
pharmacies, free for the patient; cost on the prescribing hospital unless a third party is liable. -/
def payer (thirdPartyLiable : Bool) : Payer := if thirdPartyLiable then .thirdParty else .prescribingHospital

/-- Source: Portaria 330/2016 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Patient charge: always zero. -/
def patientCharge (_pvp : Cents) : Cents := 0

/-- Source: Portaria 330/2016 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Dispensing is lawful only via an SNS
hospital pharmacy. -/
def dispensingLawful (viaSnsHospitalPharmacy : Bool) : Bool := viaSnsHospitalPharmacy

/-- Source: Portaria 330/2016 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Monthly report due by the 10th day of the
month after the one it covers (`monthDay` is any day of the covered month). -/
def reportDeadline (monthDay : Date) : Date :=
  let f := firstOfNextMonth monthDay
  ⟨f.y, f.m, 10⟩

/-! ## Portaria 245/2016 — CDEP (PSP) -/

/-- Source: Portaria 245/2016 [decreto] art. 3 n.º 2 e 6 (vigor 1900-01-01). The announcement (n.º 2) and the
despachos of n.º 4-5 (n.º 6) are communicated at least 15 days before the start of the course. -/
def noticeInTime (published start : Date) : Bool := decide (published.addDays 15 ≤ start)

/-- Source: Portaria 245/2016 [decreto] art. 3 n.º 10 (vigor 1900-01-01). Excluded: candidates who, in two CDEP, gave
up or were graded below 9,500 (`priorFailures` counts such courses). -/
def excludedFromCdep (priorFailures : Nat) : Bool := decide (2 ≤ priorFailures)

/-- Source: Portaria 245/2016 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Medical certificate delivered at the latest
five working days before the first day of the course. -/
def certificateDeadline (wd : Date → Bool) (start : Date) : Date := workingDaysBefore wd start 5 40

/-- Source: Portaria 245/2016 [decreto] art. 5 (vigor 1900-01-01). Admission on health grounds: timely certificate
and fitness (n.º 1), or, for DFA-equivalent status or JSS partial permanent incapacity from a service accident, under
the conditions of the national director's despacho (n.º 2). -/
def healthAdmissible (wd : Date → Bool) (start delivered : Date)
    (fit dfaOrJss despachoConditionsMet : Bool) : Bool :=
  decide (delivered ≤ certificateDeadline wd start) && (fit || (dfaOrJss && despachoConditionsMet))

/-- Source: Portaria 245/2016 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Final grade 0-20: ECTS-weighted mean
`num / (1000 * den)` (grades in thousandths, `num = Σ gᵢ·ECTSᵢ`, `den = Σ ECTSᵢ`), rounded half-up to units. -/
def finalGradeUnits (num den : Nat) : Nat := (2 * num + 1000 * den) / (2000 * den)

/-- Source: Portaria 245/2016 [decreto] art. 7 n.º 2 (vigor 1900-01-01). For PSP use, the mean rounded to thousandths
(result in thousandths). -/
def finalGradeThousandths (num den : Nat) : Nat := (2 * num + den) / (2 * den)

/-- Grades never exceed 20 when every unit grade is at most 20. -/
theorem finalGrade_le_20 (num den : Nat) (hd : 0 < den) (h : num ≤ 20000 * den) : finalGradeUnits num den ≤ 20 := by
  unfold finalGradeUnits
  have : (2 * num + 1000 * den) / (2000 * den) < 21 := by
    rw [Nat.div_lt_iff_lt_mul (by omega)]; omega
  omega

/-- A mean of 9,4996 (num 94996, den 10) is final grade 9 but 9,500 for PSP use, so it is not "inferior a 9,500". -/
theorem units_and_thousandths_diverge :
    finalGradeUnits 94996 10 = 9 ∧ finalGradeThousandths 94996 10 = 9500 := by decide

/-! ## Portaria 360/2017 — inland fishing -/

/-- Source: Portaria 360/2017 [decreto] art. 2 a) e b) (vigor 1900-01-01). Water bodies. -/
inductive WaterBody
  | freeRiver
  | dammedRiver (damHeightCm : Nat)
  | reservoirOrPond   -- albufeiras, charcas
  deriving DecidableEq, Repr

/-- Source: Portaria 360/2017 [decreto] art. 2 a) e b) (vigor 1900-01-01). Lotic: free-flowing rivers, or stretches
dammed at most 2 m; lentic: reservoirs, ponds and waters dammed above 2 m. -/
def isLotic : WaterBody → Bool
  | .freeRiver => true
  | .dammedRiver h => decide (h ≤ 200)
  | .reservoirOrPond => false

/-- Source: Portaria 360/2017 [decreto] art. 2 b) (vigor 1900-01-01). -/
def isLentic : WaterBody → Bool
  | .freeRiver => false
  | .dammedRiver h => decide (200 < h)
  | .reservoirOrPond => true

/-- The two definitions partition every water body: no gap, no overlap at 2 m. -/
theorem lotic_xor_lentic (w : WaterBody) : isLentic w = !isLotic w := by
  cases w with
  | dammedRiver h => by_cases h' : h ≤ 200 <;> simp [isLotic, isLentic, h'] <;> omega
  | _ => rfl

/-- Source: Portaria 360/2017 [decreto] art. 4 (vigor 2018-04-21). Status of the species in annex I. -/
inductive SpeciesStatus
  | mandatoryReturn   -- DO
  | returnProhibited  -- DP
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 360/2017 [decreto] art. 4 (vigor 2018-04-21). What must be done with a catch. -/
inductive CatchAction
  | returnNow
  | returnAtEndOfCompetition
  | retainNotAlive
  | mayReturn
  | free
  deriving DecidableEq, Repr

/-- Source: Portaria 360/2017 [decreto] art. 4 (vigor 2018-04-21). Duty for a catch: international competitions with
ICNF authorisation may return everything (n.º 5); carp or barbel above 65 cm caught in night carp fishing in free
waters of listed lentic waters must be returned (n.º 4); DO species are returned immediately, or at the end of a
sport competition (n.º 1); DP species are retained and not kept or carried alive (n.º 3). -/
def catchAction (s : SpeciesStatus) (carpOrBarbel : Bool) (lengthCm : Nat) (nightCarpFishingListedLentic : Bool)
    (competition internationalAuthorised : Bool) : CatchAction :=
  if internationalAuthorised then .mayReturn
  else if carpOrBarbel && decide (65 < lengthCm) && nightCarpFishingListedLentic then .returnNow
  else match s with
    | .mandatoryReturn => if competition then .returnAtEndOfCompetition else .returnNow
    | .returnProhibited => .retainNotAlive
    | .other => .free

/-- Source: Portaria 360/2017 [decreto] art. 15 (vigor 1900-01-01). Entry into force the day after publication
(published 2017-11-22, per the DB header). -/
def p360EntryIntoForce : Date := ⟨2017, 11, 23⟩

/-- Source: Portaria 360/2017 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Fishing-concession managers adapt their
regulation within one year of entry into force (deadline: 2018-11-23). -/
def concessionAdaptationDeadline : Date := ⟨p360EntryIntoForce.y + 1, p360EntryIntoForce.m, p360EntryIntoForce.d⟩

/-- Source: Portaria 360/2017 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Edicts of reserved and professional fishing
zones approved before entry into force stay in force until the end of their validity. -/
def edictStillValid (approved validUntil today : Date) : Bool :=
  decide (approved < p360EntryIntoForce) && decide (today ≤ validUntil)

end Law.Acts.Varios.P2073
