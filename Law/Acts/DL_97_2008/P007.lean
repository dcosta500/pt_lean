import Law.Common

/-!
# DL 97/2008 batch 007 — water resources tax (taxa de recursos hídricos, TRH): components A, E, O,
U, determination, liquidation, payment, updating, revenue allocation, port areas, large users

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 7 (component A): base values per use (n.º 2), scarcity coefficients by basin group (n.º 3) and
  sub-basin range 1–1,5 (n.º 4), no coefficient for marine waters (n.º 1), reductions (n.º 5),
  exemptions (n.º 6) — `baseA`, `scarcity`, `componentA`.
* art. 8 (component E): base values per kg (n.º 2), oxidisable matter (CQO + 2 CBO5)/3 (n.º 3),
  energy/cooling restitution is not a discharge (n.º 4), reductions incl. the reuse formula
  (n.º 5) limited to 2020 (n.º 7), exemptions (n.º 6), 20 % aggravation (n.º 8) — `componentE`.
* art. 10 (component O): annual base values per m² and ranges (n.º 2), default = top of range unless
  the ARH fixes another (n.º 4), half rate on the excess over 1 ha (n.º 3), 10 % beach-support
  reduction (n.º 5), linear occupation (n.º 6), exemptions (n.º 7), 2 500 € housing cap (n.º 8),
  pro rata for less than a year with a one-month floor (n.º 9) — `componentO`.
* art. 11 (component U): base values (n.º 2), tidal flows excluded for aquaculture (n.º 3),
  reductions (n.º 4), exemptions (n.º 5) — `componentU`.
* art. 12: measurement-based vs title-maximum vs indirect determination; semester reporting
  deadline — `determinationBasis`, `measurementReportDeadline`.
* arts. 14, 15, 16: liquidation/payment timing, 25 € technical exemption, semester instalments,
  compulsory direct debit, late interest — `liquidationTiming`, `liquidates`, `paymentTiming`, ...
* art. 17: annual CPI update with rounding (n.º 1), APA publication by 1 September (n.º 4).
* art. 18: revenue allocation 50/50, S to the Fundo Ambiental, delegated U revenue (n.os 1, 2, 4).
* art. 19 n.º 3: fund report by 31 March. art. 31 n.º 2: 60/40 split of coimas.
* art. 32: only A, E, U due in port-authority areas (n.º 1); efficiency coefficient 0,70/0,75
  (n.º 2); 10 % A/U reduction for metered agricultural users (n.º 3).
* art. 36: 50 % reduction for large industrial users (A/U on the excess over 2 000 000 m³, E on the
  whole), its conditions, procedure and lapse (n.os 1–5).
* Used from outside the batch (read from the DB): art. 6 n.º 5 (reductions within a component do not
  cumulate; only the most favourable applies, except the EMAS reductions) — `bestRate`, `reduced`.

## Units and modelling choices
* Base values of A, U and O are in micro-euros (`MicroEuro`, 10⁻⁶ €): 0,00002 € = `20`.
  E base values are in cents. Rates are `Law.Rate` milli-percent (100 % = `100000`).
* Amounts are kept exact by not dividing: `componentA`/`componentU` are in 10⁻¹⁹ €
  (µ€ × ‰ coefficient × two rate factors), `componentE` in (1/3 cent) × 10⁻¹⁵ (oxidisable matter is
  divided by 3 and three rate factors are applied). The statute gives no rounding rule.
* Art. 6 n.º 5: the most favourable reduction is the one giving the smallest amount; this matters
  for art. 36 n.º 1, which applies only to the excess volume. The EMAS 5 % reduction is applied
  multiplicatively after the best other reduction (the statute only says it cumulates).
* The reuse reduction of art. 8 n.º 5 e) is `80 % × reused/input`, truncated to a milli-percent.
* The art. 8 n.º 8 aggravation (×1,2) is applied multiplicatively together with the reductions.
* "Utilizadores agrícolas" (art. 32 n.º 3) = records with use `agriculture`. Art. 36 conditions that
  turn on judgment ("redução significativa", the homologated opinion) are `Bool` inputs.
* Art. 10 n.º 4: an ARH value is used only if it lies inside the range of the alínea; otherwise the
  top of the range applies. Art. 10 n.º 9 pro rata is truncated to the µ€.
* Art. 17 n.º 1: "inferior a 0,01" is tested on the value before updating; rounding is half-up.
* Art. 17 n.º 4, 19 n.º 3, 12 n.º 3, 14, 16: deadlines are calendar dates (`Law.Date`).

## Findings
* Art. 12 n.os 2 and 4 (depends on the reading): the taxpayer's option for measurement-based
  determination is only meaningful for titles valid for less than a year, but n.º 4 sends "os casos
  em que o título de utilização possua validade inferior a um ano" to the title maximum (or indirect
  determination). If n.º 4 prevails over the option, as modelled, the option has no effect
  (`art12_option_never_effective`); art. 14 n.º 3, under which the tax on those titles is assessed
  before they are issued, supports that reading. If n.º 4 covers only the short titles without an
  option, n.º 2 keeps its effect and there is no defect.
* Art. 17 n.º 1: read literally, values below 0,01 € are rounded to the third decimal place, which
  wipes out the hydroelectric base values of arts. 7 n.º 2 (0,00002 €) and 11 n.º 2 (0,000004 €)
  at the first update for any CPI change below +2 400 % — `art17_literal_wipes_hydro_A`,
  `art17_literal_wipes_hydro_U`; other values move by large steps (`art17_literal_distortions`).
  Under a reading that keeps the six-decimal precision of the base values, they stay positive
  (`art17_exact_keeps_hydro_positive`).

## Notes (not findings)
* Art. 32 n.º 2 fixes a "coeficiente de eficiência" (0,70 in 2016, 0,75 from 2017) but no formula in
  arts. 6–11 as in the DB uses such a coefficient; kept as `efficiencyCoefficient` only.
* Art. 36 n.º 2 calls the reductions of art. 8 n.º 5 b) and e) "isenção"; the non-cumulation is
  in any case already imposed by art. 6 n.º 5.
* Art. 36 n.º 1 (A/U) reduces only the excess over 2 000 000 m³, n.º 2 (E) the whole component.
* Art. 19 n.º 2 sends the fund's revenue to "as finalidades previstas pelo n.º 2 do artigo
  anterior"; art. 18 n.º 2 now deals with component S, the purposes being in n.º 3. Art. 16 n.º 2
  still names INAG. Neither changes a computable rule.
* Liquidation (art. 14 n.º 2) and payment (art. 16 n.º 1) share the same deadline, end of February
  of the following year (`liquidation_and_payment_same_timing`).
* Art. 10 n.º 2 a) and b) both mention "produção de energia elétrica": a) is read as the special
  case of equipment located at sea.

## Left out
* Art. 8 n.º 9 (aquaculture methodology by despacho), art. 13 (indirect method itself), art. 16 n.º 6,
  art. 17 n.os 2–3, art. 18 n.º 3, art. 19 n.os 1–2, art. 31 n.º 1, art. 32 n.os 4–5: no decidable
  content beyond what is modelled; the legal interest rate (art. 16 n.º 5) and the RMMG (art. 10
  n.º 7 b)) are parameters.
-/

namespace Law.Acts.DL_97_2008.P007

open Law

/-- Money in micro-euros (10⁻⁶ €). -/
abbrev MicroEuro := Int

/-! ## Shared: art. 6 n.º 5 (non-cumulation of reductions) -/

/-- Largest rate of a list (0 for none). -/
def bestRate : List Rate → Rate
  | [] => 0
  | r :: rs => max r (bestRate rs)

/-- Source: DL 97/2008 [corpo] art. 6 n.º 5 (vigor 2026-01-01). Within one component only the most
favourable reduction applies: the best full-volume rate, or an alternative partial reduction amount
(already scaled by `100000`) when smaller. -/
def reduced (gross : Int) (cands : List Rate) (alt : Option Int) : Int :=
  let r := gross * (100000 - bestRate cands)
  match alt with
  | none => r
  | some a => min r a

/-- EMAS factor; art. 6 n.º 5 lets the EMAS reductions cumulate with the others. -/
def emasFactor (emas : Bool) : Rate := if emas then 95000 else 100000

/-! ## Components A and U (arts. 7, 11, 32 n.º 3, 36 n.º 1) -/

inductive WaterUse
  | agriculture | aquaculture | hydro | thermo | publicSupply | other
  deriving DecidableEq, Repr

/-- Source: DL 97/2008 [corpo] art. 7 n.º 2 (vigor 2017-05-04). Base value of component A, in µ€/m³. -/
def baseA : WaterUse → MicroEuro
  | .agriculture => 3200 | .aquaculture => 3200 | .hydro => 20
  | .thermo => 2700 | .publicSupply => 15000 | .other => 14000

/-- Source: DL 97/2008 [corpo] art. 11 n.º 2 (vigor 2017-05-04). Base value of component U, in µ€/m³. -/
def baseU : WaterUse → MicroEuro
  | .agriculture => 645 | .aquaculture => 645 | .hydro => 4
  | .thermo => 530 | .publicSupply => 3100 | .other => 2800

/-- Basin groups of art. 7 n.º 3: a) Minho, Lima, Cávado, Ave, Leça, Douro; b) Vouga, Mondego,
Lis, ribeiras do oeste, Tejo; c) Sado, Mira, Guadiana, ribeiras do Algarve. -/
inductive BasinGroup | north | centre | south
  deriving DecidableEq, Repr

/-- Source: DL 97/2008 [corpo] art. 7 n.º 3 (vigor 2017-05-04). Scarcity coefficient, in thousandths. -/
def scarcity : BasinGroup → Int
  | .north => 1000 | .centre => 1100 | .south => 1200

/-- Source: DL 97/2008 [corpo] art. 7 n.º 4 (vigor 2017-05-04). A sub-basin coefficient fixed by
portaria must lie between 1 and 1,5 (thousandths). -/
def validSubBasinCoefficient (c : Int) : Prop := 1000 ≤ c ∧ c ≤ 1500

/-- One segregated water-use record (art. 6 n.º 3) for components A and U. -/
structure AbstractionCase where
  use : WaterUse
  /-- m³ captured, diverted or used (title maximum or measured, art. 12). -/
  volume : Int
  /-- m³ of that volume due to tidal flows (aquaculture, art. 11 n.º 3). -/
  tidalVolume : Int
  marine : Bool
  /-- thousandths; from `scarcity` or a sub-basin portaria (art. 7 n.º 4). -/
  scarcityCoef : Int
  /-- queda bruta máxima, in cm. -/
  headCm : Int
  /-- this record is water pumped in a hydro plant with reversible groups. -/
  pumpedReversible : Bool
  /-- marine water in cooling circuits / thermal regulation (7 n.º 5 c), 11 n.º 4 c)). -/
  marineCooling : Bool
  /-- thermal regulation of agricultural crops (7 n.º 5 d), 11 n.º 4 d)). -/
  cropThermal : Bool
  /-- aquaculture water pumped by mechanical means (11 n.º 4 f)). -/
  aquaMechanicalPumping : Bool
  /-- EMAS / ISO 14000 / equivalent certification covering water processes. -/
  emas : Bool
  /-- for U: equivalence recognised by APA and continuous improvement shown (11 n.º 4 e)). -/
  emasImprovementShown : Bool
  /-- total power of extraction equipment, tenths of cv. -/
  powerDeciCv : Int
  /-- ARH or plan qualifies the captation as having significant adverse impact. -/
  adverseImpact : Bool
  /-- joint despacho on supply-security / strategic grounds. -/
  strategicDispatch : Bool
  /-- agricultural user with flow-metering systems installed and working (art. 32 n.º 3). -/
  meteredAgricultural : Bool
  /-- art. 36 n.os 1, 3, 4 satisfied (see `art36Eligible`). -/
  art36Eligible : Bool

/-- Source: DL 97/2008 [corpo] art. 7 n.º 6 (vigor 2017-05-04). Exemption from A: equipment up to
5 cv unless qualified as having significant adverse impact, or strategic despacho. -/
def exemptA (c : AbstractionCase) : Bool :=
  (decide (c.powerDeciCv ≤ 50) && !c.adverseImpact) || c.strategicDispatch

/-- Source: DL 97/2008 [corpo] art. 11 n.º 5 (vigor 2017-05-04). Exemption from U: same two grounds. -/
def exemptU (c : AbstractionCase) : Bool :=
  (decide (c.powerDeciCv ≤ 50) && !c.adverseImpact) || c.strategicDispatch

/-- Source: DL 97/2008 [corpo] art. 7 n.º 5 a)-d) (vigor 2017-05-04). Candidate full-volume
reductions of A (milli-percent), plus art. 32 n.º 3. -/
def reductionsA (c : AbstractionCase) : List Rate :=
  (if c.use = .hydro ∧ c.headCm ≤ 1000 then [50000] else []) ++
  (if c.use = .hydro ∧ c.pumpedReversible = true then [80000] else []) ++
  (if c.marine = true ∧ c.marineCooling = true then [90000] else []) ++
  (if c.cropThermal then [90000] else []) ++
  (if c.use = .agriculture ∧ c.meteredAgricultural = true then [10000] else [])

/-- Source: DL 97/2008 [corpo] art. 11 n.º 4 a)-d), f) (vigor 2017-05-04). Candidate full-volume
reductions of U (milli-percent), plus art. 32 n.º 3. -/
def reductionsU (c : AbstractionCase) : List Rate :=
  (if c.use = .hydro ∧ c.headCm ≤ 1000 then [50000] else []) ++
  (if c.use = .hydro ∧ c.pumpedReversible = true then [80000] else []) ++
  (if c.marine = true ∧ c.marineCooling = true then [90000] else []) ++
  (if c.cropThermal then [90000] else []) ++
  (if c.use = .aquaculture ∧ c.aquaMechanicalPumping = true then [90000] else []) ++
  (if c.use = .agriculture ∧ c.meteredAgricultural = true then [10000] else [])

/-- Source: DL 97/2008 [corpo] art. 32 n.º 3 (vigor 2015-01-05). 10 % reduction of A and U for
agricultural users with working flow meters (used in `reductionsA` / `reductionsU`). -/
def meteredAgriculturalReduction : Rate := 10000

/-- Source: DL 97/2008 [corpo] art. 36 n.º 1 (vigor 2017-05-04). Reduced amount (scaled by `100000`)
when only the volume above 2 000 000 m³ gets 50 % off. -/
def art36ExcessAmount (unitPrice volume : Int) : Int :=
  unitPrice * (min volume 2000000 * 100000 + max (volume - 2000000) 0 * 50000)

/-- Coefficient applied in A: none for marine waters (art. 7 n.º 1). -/
def coefA (c : AbstractionCase) : Int := if c.marine then 1000 else c.scarcityCoef

/-- Source: DL 97/2008 [corpo] art. 7 n.os 1, 5 e), 6 (vigor 2017-05-04). Component A, in 10⁻¹⁹ €:
volume × base × scarcity coefficient, best reduction (art. 6 n.º 5, art. 36 n.º 1 alternative),
EMAS cumulative, zero when exempt. -/
def componentA (c : AbstractionCase) : Int :=
  if exemptA c then 0 else
    let unit := baseA c.use * coefA c
    let alt := if c.art36Eligible then some (art36ExcessAmount unit c.volume) else none
    emasFactor c.emas * reduced (c.volume * unit) (reductionsA c) alt

/-- Source: DL 97/2008 [corpo] art. 11 n.º 3 (vigor 2017-05-04). Tidal flows are not counted for
aquaculture. -/
def chargeableVolumeU (c : AbstractionCase) : Int :=
  if c.use = .aquaculture then c.volume - c.tidalVolume else c.volume

/-- Source: DL 97/2008 [corpo] art. 11 n.os 1, 4 e) (vigor 2017-05-04). Component U, in 10⁻¹⁹ €
(the factor 1000 stands for "no coefficient"): best reduction, EMAS only with continuous
improvement shown, zero when exempt. -/
def componentU (c : AbstractionCase) : Int :=
  if exemptU c then 0 else
    let unit := baseU c.use * 1000
    let v := chargeableVolumeU c
    let alt := if c.art36Eligible then some (art36ExcessAmount unit v) else none
    emasFactor (c.emas && c.emasImprovementShown) * reduced (v * unit) (reductionsU c) alt

/-- U is cheaper than A for every use. -/
theorem baseU_lt_baseA : ∀ u, baseU u < baseA u := by
  intro u; cases u <;> decide

/-! ## Component E (art. 8, art. 36 n.º 2) -/

structure Discharge where
  /-- kg of CQO, CBO5, total nitrogen, total phosphorus in the discharge. -/
  cqo : Int
  cbo5 : Int
  nTotal : Int
  pTotal : Int
  /-- restitution of water used for energy or industrial cooling (n.º 4). -/
  energyRestitution : Bool
  /-- isolated dwelling with its own treatment (n.º 6 a)). -/
  isolatedDwelling : Bool
  /-- urban agglomeration, its size in habitantes equivalente, untreated industrial effluent. -/
  agglomeration : Bool
  populationEquivalent : Int
  untreatedIndustrial : Bool
  /-- PCIP installation applying best available techniques (n.º 5 b)). -/
  pcipBat : Bool
  /-- duly treated discharge to sea through a submarine outfall (n.º 5 c)). -/
  submarineTreated : Bool
  /-- urban wastewater sanitation system (n.º 5 d)). -/
  urbanSystem : Bool
  /-- treated wastewater reused / entering treatment (m³), metering in place (n.º 5 e)). -/
  reusedVolume : Int
  inputVolume : Int
  reuseMetered : Bool
  year : Nat
  emas : Bool
  /-- vulnerable or sensitive zone per the river-basin plan (n.º 8). -/
  sensitiveZone : Bool
  /-- art. 36 n.º 2 satisfied. -/
  art36Eligible : Bool

/-- Source: DL 97/2008 [corpo] art. 8 n.os 2-3 (vigor 2017-05-04). Gross E in thirds of a cent:
0,37 €/kg of oxidisable matter (CQO + 2 CBO5)/3, 0,17 €/kg N, 0,21 €/kg P. -/
def grossEThirds (d : Discharge) : Int :=
  37 * (d.cqo + 2 * d.cbo5) + 3 * (17 * d.nTotal + 21 * d.pTotal)

/-- Source: DL 97/2008 [corpo] art. 8 n.os 4, 6 (vigor 2017-05-04). Not a discharge, or exempt. -/
def exemptE (d : Discharge) : Bool :=
  d.energyRestitution || d.isolatedDwelling ||
  (d.agglomeration && decide (d.populationEquivalent ≤ 200) && !d.untreatedIndustrial)

/-- Source: DL 97/2008 [corpo] art. 8 n.os 5 e), 7 (vigor 2017-05-04). Reuse reduction
80 % × reused/input, only with metering and only until 2020. -/
def reuseReduction (d : Discharge) : Rate :=
  if d.year ≤ 2020 ∧ d.reuseMetered = true ∧ 0 < d.inputVolume ∧ 0 ≤ d.reusedVolume then
    80000 * min d.reusedVolume d.inputVolume / d.inputVolume
  else 0

/-- Source: DL 97/2008 [corpo] art. 8 n.º 5 b)-e) (vigor 2017-05-04). Candidate E reductions,
plus art. 36 n.º 2 (50 %, whose non-cumulation with b) and e) follows from `bestRate`). -/
def reductionsE (d : Discharge) : List Rate :=
  (if d.pcipBat then [25000] else []) ++
  (if d.submarineTreated then [25000] else []) ++
  (if d.urbanSystem then [40000] else []) ++
  [reuseReduction d] ++
  (if d.art36Eligible then [50000] else [])

/-- Source: DL 97/2008 [corpo] art. 8 n.º 8 (vigor 2017-05-04). 20 % aggravation in vulnerable or
sensitive zones. -/
def aggravationE (d : Discharge) : Rate := if d.sensitiveZone then 120000 else 100000

/-- Source: DL 97/2008 [corpo] art. 8 n.os 1, 5 f) (vigor 2017-05-04). Component E in
(1/3 cent) × 10⁻¹⁵: gross × best reduction × EMAS × aggravation; zero when exempt. -/
def componentE (d : Discharge) : Int :=
  if exemptE d then 0 else
    aggravationE d * (emasFactor d.emas * reduced (grossEThirds d) (reductionsE d) none)

/-- The reuse benefit has lapsed: after 2020 it is always zero. -/
theorem reuse_benefit_lapsed (d : Discharge) (h : 2020 < d.year) : reuseReduction d = 0 := by
  unfold reuseReduction
  rw [if_neg]; omega

/-! ## Component O (art. 10) -/

/-- Alíneas of art. 10 n.º 2: a) marine electricity / sea fish farming / creation of water planes;
b) agriculture, aquaculture, traditional-fishing support, sanitation, public water supply,
electricity; c) industry; d) housing; e) temporary beach supports and occasional commercial
occupations; f) permanent beach supports and lasting commercial occupations; g) other. -/
inductive OClass | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 97/2008 [corpo] art. 10 n.º 2 (vigor 2017-05-04). Ranges of alíneas c)-f), in µ€/m². -/
def rangeO : OClass → Option (MicroEuro × MicroEuro)
  | .c => some (1500000, 2000000)
  | .d => some (3750000, 5000000)
  | .e => some (5000000, 7500000)
  | .f => some (7500000, 10000000)
  | _ => none

/-- Source: DL 97/2008 [corpo] art. 10 n.os 2, 4 (vigor 2017-05-04). Annual base value in µ€/m²:
fixed for a), b), g); for c)-f) the top of the range unless the ARH fixed (by end of November) a
value inside the range for the year. -/
def baseO (k : OClass) (arhValue : Option MicroEuro) : MicroEuro :=
  match k with
  | .a => 2000
  | .b => 52500
  | .g => 1000000
  | k =>
    match rangeO k, arhValue with
    | some (lo, hi), some v => if lo ≤ v ∧ v ≤ hi then v else hi
    | some (_, hi), none => hi
    | none, _ => 0

structure Occupation where
  cls : OClass
  arhValue : Option MicroEuro
  /-- m². -/
  area : Int
  /-- agricultural, fish, aquaculture, marine or biogenetic farm (n.º 3). -/
  farm : Bool
  /-- licensed beach support bearing lifeguard costs (n.º 5). -/
  beachLifeguard : Bool
  /-- metres of linear equipment on the surface / underground (n.º 6). -/
  linearSurface : Int
  linearSubsoil : Int
  /-- occupation existing at entry into force and still with the same purpose (n.os 7 a), b), 8). -/
  preExisting : Bool
  /-- n.º 7 a), c), d), e), f) grounds. -/
  exemptGround : Bool
  /-- n.º 7 b): own permanent home, household gross IRS income, annual RMMG (parameter). -/
  ownPermanentHome : Bool
  householdIncome : Cents
  annualRMMG : Cents
  /-- months of maximum occupation in the title if under one year (none = a year or more). -/
  monthsIfUnderYear : Option Nat

/-- Source: DL 97/2008 [corpo] art. 10 n.os 3, 5 (vigor 2017-05-04). Area charge in µ€ (annual):
alínea b) halved for farms on the area above 1 ha; e)/f) minus 10 % for beach supports with
lifeguard costs. -/
def areaChargeO (o : Occupation) : MicroEuro :=
  let base := baseO o.cls o.arhValue
  if o.cls = .b ∧ o.farm = true ∧ 10000 < o.area then
    10000 * base + (o.area - 10000) * (base / 2)
  else if (o.cls = .e ∨ o.cls = .f) ∧ o.beachLifeguard = true then
    o.area * (base * 9 / 10)
  else o.area * base

/-- Source: DL 97/2008 [corpo] art. 10 n.º 6 (vigor 2017-05-04). Linear occupation: 1 €/m at the
surface, 0,10 €/m underground (µ€). -/
def linearChargeO (o : Occupation) : MicroEuro :=
  o.linearSurface * 1000000 + o.linearSubsoil * 100000

/-- Source: DL 97/2008 [corpo] art. 10 n.º 7 (vigor 2017-05-04). Exemptions; b) needs income up to
twice the annual minimum wage and a pre-existing own permanent home. -/
def exemptO (o : Occupation) : Bool :=
  o.exemptGround || (o.ownPermanentHome && o.preExisting && decide (o.householdIncome ≤ 2 * o.annualRMMG))

/-- Source: DL 97/2008 [corpo] art. 10 n.º 8 (vigor 2017-05-04). Pre-existing housing: at most
2 500 € (µ€). -/
def housingCapO : MicroEuro := 2500000000

/-- Source: DL 97/2008 [corpo] art. 10 n.º 1 (vigor 2017-05-04). Annual component O in µ€, with the
housing cap of n.º 8. -/
def annualO (o : Occupation) : MicroEuro :=
  if exemptO o then 0 else
    let raw := areaChargeO o + linearChargeO o
    if o.cls = .d ∧ o.preExisting = true then min raw housingCapO else raw

/-- Source: DL 97/2008 [corpo] art. 10 n.º 9 (vigor 2017-05-04). Occupation under a year: pro rata
of the maximum period in the title, at least one month (truncated to the µ€). -/
def componentO (o : Occupation) : MicroEuro :=
  match o.monthsIfUnderYear with
  | none => annualO o
  | some m => annualO o * (max m 1 : Nat) / 12

/-- With the default (top-of-range) housing value of 5 €/m², the 2 500 € cap of n.º 8 binds exactly
from 500 m² of pre-existing housing. -/
theorem housing_cap_binds_from_500m2 (o : Occupation) (hc : o.cls = .d) (ha : o.arhValue = none)
    (hp : o.preExisting = true) (hx : exemptO o = false) (hl : o.linearSurface = 0)
    (hs : o.linearSubsoil = 0) :
    annualO o = (if 500 ≤ o.area then housingCapO else o.area * 5000000) := by
  simp [annualO, hx, hc, hp, areaChargeO, baseO, rangeO, ha, linearChargeO, hl, hs, housingCapO]
  show min (o.area * (5000000 : Int)) (2500000000 : Int) = _
  split <;> omega

/-! ## Art. 12 — determination of the taxable matter -/

structure DeterminationFacts where
  validityAtLeastYear : Bool
  optedForMeasurement : Bool
  equipmentInstalled : Bool
  timelyCommunication : Bool
  /-- APA's information points to higher values than the title maximum. -/
  apaPointsHigher : Bool

inductive Basis | measured | titleMaximum | indirect
  deriving DecidableEq, Repr

/-- Source: DL 97/2008 [corpo] art. 12 n.os 1, 2, 4 (vigor 2017-05-04). Measurement when the title is
valid ≥ 1 year or the taxpayer opts (n.º 2); title maximum (or indirect, art. 13, when APA points
higher) when the equipment is missing, the communication is late, or the title is under a year
(n.º 4); otherwise title maximum (n.º 1). -/
def determinationBasis (f : DeterminationFacts) : Basis :=
  let fallback := if f.apaPointsHigher then Basis.indirect else Basis.titleMaximum
  if f.validityAtLeastYear || f.optedForMeasurement then
    if !f.equipmentInstalled || !f.timelyCommunication || !f.validityAtLeastYear then fallback
    else .measured
  else fallback

/-- Finding (depends on the reading): if n.º 4 prevails over the option of n.º 2 ("ou nos casos em
que o sujeito passivo exerça opção nesse sentido"), the option never yields measurement-based
determination: without it measurement requires a title valid for a year or more, and n.º 4 excludes
titles under a year. -/
theorem art12_option_never_effective (f : DeterminationFacts) :
    determinationBasis f = .measured ↔ determinationBasis { f with optedForMeasurement := false } = .measured := by
  cases f with
  | mk v o e t a => cases v <;> cases o <;> cases e <;> cases t <;> cases a <;> decide

/-- Source: DL 97/2008 [corpo] art. 12 n.º 3 (vigor 2017-05-04). Measurements for a semester
(`firstHalf` = January–June of `y`) are reported by day 15 of the following month, unless the title
sets another date. -/
def measurementReportDeadline (y : Nat) (firstHalf : Bool) (titleDate : Option Date) : Date :=
  match titleDate with
  | some d => d
  | none => if firstHalf then ⟨y, 7, 15⟩ else ⟨y + 1, 1, 15⟩

/-! ## Arts. 14–16 — liquidation and payment -/

inductive Timing | byDate (d : Date) | beforeTitle
  deriving DecidableEq, Repr

def endOfFebruary (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: DL 97/2008 [corpo] art. 14 n.os 2-3 (vigor 2017-05-04). APA liquidates by the end of
February of the following year (title ≥ 1 year), or before issuing the title (title < 1 year). -/
def liquidationTiming (taxYear : Nat) (validityAtLeastYear : Bool) : Timing :=
  if validityAtLeastYear then .byDate (endOfFebruary (taxYear + 1)) else .beforeTitle

/-- Source: DL 97/2008 [corpo] art. 15 (vigor 1900-01-01). No liquidation when the total is under
25 €, unless the liquidation precedes the title. -/
def liquidates (totalCents : Cents) (priorToTitle : Bool) : Bool :=
  priorToTitle || decide (2500 ≤ totalCents)

/-- Source: DL 97/2008 [corpo] art. 16 n.os 1, 3 (vigor 1900-01-01). Payment by the end of February
of the following year (title ≥ 1 year), or before the title is issued. -/
def paymentTiming (taxYear : Nat) (validityAtLeastYear : Bool) : Timing :=
  if validityAtLeastYear then .byDate (endOfFebruary (taxYear + 1)) else .beforeTitle

/-- Source: DL 97/2008 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Authorised early payment: two
semester instalments in June and December of the tax year, settlement in January of the next
(as (year, month) pairs); available only with authorisation. -/
def instalmentMonths (taxYear : Nat) (authorised : Bool) : List (Nat × Nat) :=
  if authorised then [(taxYear, 6), (taxYear, 12), (taxYear + 1, 1)] else []

/-- Source: DL 97/2008 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Direct debit is compulsory for legal
persons with titles valid for a year or more. -/
def directDebitRequired (legalPerson validityAtLeastYear : Bool) : Bool :=
  legalPerson && validityAtLeastYear

/-- Source: DL 97/2008 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Late payment bears default interest
at the legal rate (the rate is a parameter outside this act). -/
def lateInterestDue (deadline paidOn : Date) : Bool := decide (deadline < paidOn)

theorem liquidation_and_payment_same_timing (y : Nat) (v : Bool) :
    liquidationTiming y v = paymentTiming y v := rfl

/-! ## Art. 17 — annual update -/

/-- Round `num/den` (num ≥ 0, den > 0) half-up to a multiple of `step`. -/
def roundHalfUp (num den step : Int) : Int := (2 * num + den * step) / (2 * den * step) * step

/-- Source: DL 97/2008 [corpo] art. 17 n.º 1 (vigor 2017-05-04). Literal rounding step in µ€: two
decimal places (0,01 € = 10000 µ€), or the next decimal place (0,001 € = 1000 µ€) when the base
value is under 0,01 €. -/
def updateStepLiteral (v : MicroEuro) : Int := if v < 10000 then 1000 else 10000

/-- Source: DL 97/2008 [corpo] art. 17 n.º 1 (vigor 2017-05-04). Updated base value (µ€) by the CPI
variation `cpi` (milli-percent), literal rounding. -/
def updatedBaseLiteral (v : MicroEuro) (cpi : Rate) : MicroEuro :=
  roundHalfUp (v * (100000 + cpi)) 100000 (updateStepLiteral v)

/-- Alternative reading: keep the µ€ precision in which the base values are written. -/
def updatedBaseExact (v : MicroEuro) (cpi : Rate) : MicroEuro :=
  roundHalfUp (v * (100000 + cpi)) 100000 1

/-- Finding: literally, the hydroelectric A value 0,00002 € becomes 0 at the first update. -/
theorem art17_literal_wipes_hydro_A (cpi : Rate) (h0 : -100000 ≤ cpi) (h1 : cpi < 2400000) :
    updatedBaseLiteral (baseA .hydro) cpi = 0 := by
  have h : ∀ c : Int, -100000 ≤ c → c < 2400000 →
      roundHalfUp (20 * (100000 + c)) 100000 1000 = 0 := by
    intro c a b; unfold roundHalfUp; omega
  exact h cpi h0 h1

/-- Finding: literally, the hydroelectric U value 0,000004 € becomes 0 at the first update. -/
theorem art17_literal_wipes_hydro_U (cpi : Rate) (h0 : -100000 ≤ cpi) (h1 : cpi < 12400000) :
    updatedBaseLiteral (baseU .hydro) cpi = 0 := by
  have h : ∀ c : Int, -100000 ≤ c → c < 12400000 →
      roundHalfUp (4 * (100000 + c)) 100000 1000 = 0 := by
    intro c a b; unfold roundHalfUp; omega
  exact h cpi h0 h1

/-- With a 0 % CPI change the literal rounding still moves values: U thermoelectric 0,00053 → 0,001,
U agriculture 0,000645 → 0,001, A agriculture 0,0032 → 0,003, A public supply 0,015 → 0,02. -/
theorem art17_literal_distortions :
    updatedBaseLiteral (baseU .thermo) 0 = 1000 ∧ updatedBaseLiteral (baseU .agriculture) 0 = 1000 ∧
    updatedBaseLiteral (baseA .agriculture) 0 = 3000 ∧
    updatedBaseLiteral (baseA .publicSupply) 0 = 20000 := by decide

/-- Under the µ€-precision reading the hydro values survive any non-negative CPI change. -/
theorem art17_exact_keeps_hydro_positive (cpi : Rate) (hc0 : 0 ≤ cpi) :
    0 < updatedBaseExact (baseA .hydro) cpi ∧ 0 < updatedBaseExact (baseU .hydro) cpi := by
  have h : ∀ v c : Int, 0 < v → 0 ≤ c → 0 < roundHalfUp (v * (100000 + c)) 100000 1 := by
    intro v c hv hc
    have : 100000 ≤ v * (100000 + c) := by
      have := Int.mul_le_mul_of_nonneg_left (show (100000 : Int) ≤ 100000 + c by omega) (Int.le_of_lt hv)
      omega
    unfold roundHalfUp; omega
  exact ⟨h 20 cpi (by decide) hc0, h 4 cpi (by decide) hc0⟩

/-- Source: DL 97/2008 [corpo] art. 17 n.º 4 (vigor 2017-05-04). APA publishes the TRH values for
year `y + 1` by 1 September of year `y`. -/
def publicationDeadline (y : Nat) : Date := ⟨y, 9, 1⟩

/-! ## Art. 18 — revenue allocation; art. 19 n.º 3; art. 31 n.º 2 -/

inductive Component | A | E | I | O | U | S
  deriving DecidableEq, Repr

/-- Shares in milli-percent. -/
structure Allocation where
  fundoAmbiental : Rate
  apa : Rate
  delegate : Rate
  deriving DecidableEq, Repr

/-- Source: DL 97/2008 [corpo] art. 18 n.os 1, 2, 4 (vigor 2017-05-04). A, E, I, O, U: 50 % Fundo
Ambiental, 50 % APA; S: Fundo Ambiental; U charged to third parties by a delegated licensing entity
goes to that entity. -/
def allocation : Component → Bool → Allocation
  | .S, _ => ⟨100000, 0, 0⟩
  | .U, true => ⟨0, 0, 100000⟩
  | _, _ => ⟨50000, 50000, 0⟩

/-- Source: DL 97/2008 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The fund director publishes the
report on year `y` by 31 March of `y + 1`. -/
def fundReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 97/2008 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Coima proceeds: 60 % State, 40 % the
ARH or other instructing entity (milli-percent). -/
def coimaSplit : Rate × Rate := (60000, 40000)

/-! ## Art. 32 — port areas, hydro-agricultural schemes; art. 36 — large industrial users -/

/-- Source: DL 97/2008 [corpo] art. 32 n.º 1 (vigor 2015-01-05). In port-authority jurisdiction
areas only components A, E and U are due (until the special regime enters into force). -/
def dueInPortArea (c : Component) : Bool := c = .A || c = .E || c = .U

/-- Source: DL 97/2008 [corpo] art. 32 n.º 2 (vigor 2015-01-05). Efficiency coefficient for
hydro-agricultural schemes, in thousandths: 0,70 in 2016, 0,75 from 2017. -/
def efficiencyCoefficient (y : Nat) : Option Int :=
  if y = 2016 then some 700 else if 2017 ≤ y then some 750 else none

structure LargeUserFacts where
  industrial : Bool
  annualCaptationM3 : Int
  inActivityAtEntryIntoForce : Bool
  /-- significant reduction in the five previous years, or investment plan for the next five
  (water use for n.º 1, effluent rejection for n.º 2). -/
  reductionOrPlan : Bool
  /-- request to the minister with homologated opinion (n.º 3). -/
  requestedWithOpinion : Bool
  /-- plan not carried out within five years, or conviction for a serious contra-ordenação. -/
  planFailedOrSeriousConviction : Bool
  /-- new request after the end of the situation, with proof (n.º 5). -/
  renewedAfterLapse : Bool

/-- Source: DL 97/2008 [corpo] art. 36 n.os 1-5 (vigor 2017-05-04). Eligibility for the 50 % reduction:
industrial user capturing more than 2 000 000 m³/year, active at entry into force, with reduction
or plan, on request; lapses under n.º 4 unless renewed under n.º 5. -/
def art36Eligible (f : LargeUserFacts) : Bool :=
  f.industrial && decide (2000000 < f.annualCaptationM3) && f.inActivityAtEntryIntoForce &&
  f.reductionOrPlan && f.requestedWithOpinion &&
  (!f.planFailedOrSeriousConviction || f.renewedAfterLapse)

/-- Source: DL 97/2008 [corpo] art. 36 n.º 4 (vigor 2017-05-04). On lapse, the TRH for the period is
liquidated (back-charge of the reduction). -/
def art36BackCharge (lapsed : Bool) (reductionEnjoyed : Int) : Int :=
  if lapsed then reductionEnjoyed else 0

end Law.Acts.DL_97_2008.P007
