import Law.Common
import Law.Coimas.Frames

/-!
# DL 68-A/2015 (energy efficiency, cogeneration), batch 007

Ctx `decreto`, text as consolidated in the DRE snapshot. Unqualified "art." is of DL 68-A/2015.

## Articles formalized
* art. 4 (cumulative energy-savings target 2014–2020, eligible actions, the 25 % cap of n.º 3, the phasing of n.º 4,
  the 0,8 % target 2021–2030, the 2020 cut-off, exclusion of EU direct-application savings, no double counting);
* art. 9 (minimum energy class of buildings bought or leased by the central administration, exceptions);
* art. 12 (energy audits of non-SME firms: first deadline, 4-year cycle, "rentável" test, certified-system exemption,
  8-year cycle when not rentável); art. 13 (registration every 4 years, portal by type of consumer);
* art. 15 n.os 1 and 4 (energy-efficiency contracts: qualified ESE, net expense reduction ≥ 10 % of savings);
* art. 16-B (remote reading of meters); art. 17 n.os 1–3, 8 (billing basis, consumption history windows);
* art. 22 (yearly report by 30 April); art. 26 n.os 1, 4–6 (assessment deadlines and the two measure branches);
* art. 31 (coima frames, negligence, 60/40 split); art. 32 (fees, coincidence rule, 100 GWh, 10-day payment);
* art. 37 n.os 2–4, 7, 8, 14 (duration of remuneration regimes of existing cogenerations);
* art. 42 n.º 2 (provisions of DL 319/2009 kept in force until the term of the 9 % target).

## Modelling choices and readings
* Rates in milli-percent (`Rate`), money in cents. Energy quantities are abstract naturals in one unit.
* Art. 4 n.º 3: `fullSavings` are the savings the n.º 1 target would require with CELE sales included and no early
  actions counted; `reducedSavings` those after the exclusion and the n.º 2 a) actions. The part of the reduction
  above 25 % is disregarded, so the effective requirement is `max reduced (3/4 · full)` (kept ×4, exact).
* Art. 4 n.º 4: the phased path (2 %…9 %, cumulative sums of the yearly levels) replaces the 10,5 % path of n.º 1
  (7 years × 1,5 %), i.e. it requires 6/7 of it. We read the phasing as applied to the already reduced target and
  "não implique ultrapassar esse limite" as: total reduction ≤ 25 % of `fullSavings`. Under this reading phasing is
  available iff the n.º 3 reduction is at most 12,5 % (`art4_phasing_allowed_iff`).
* Art. 9: the class date ("a partir de 31 de dezembro de 2015", inclusive) is applied to the date of the acquisition
  or lease. The n.º 2 exceptions are for acquisitions only ("aquisições"); n.º 3 applies to leases too. Cost
  effectiveness etc. of n.º 1 is a `Bool` input. n.º 1 (bought/leased after entry into force) and n.º 4 (procedure
  started from entry into force) are applied cumulatively.
* Art. 12: "a contar da última" — the next audit is due on the anniversary 4 (or 8) years after the last one.
  Arts. 12 n.os 4–7 keep the sectoral audits but always add an anexo IV audit every 4 years; the period function
  reflects that. Entry into force of DL 68-A/2015: the day after publication (art. 43, published 2015-04-30).
* Art. 16-B: n.º 1 makes remote reading a duty *if* viable (`viable`), n.º 2 a duty *unless* non-viability is proved
  (`provenNotViable`). "até 1 de janeiro de 2027" is read inclusive.
* Art. 17 n.º 8: windows expressed in months since the contract started (36 for a), 24 for b)).
* Art. 32 n.º 6: "10 dias" — the article does not say how days are counted; the day predicate is a parameter.
* Art. 37: periods are computed on month indices (`y·12 + m − 1`); the day of month is not tracked. The entry into
  force of DL 23/2010 is not in the DB text read here and is a parameter.
* Art. 26: n.º 4 compares benefits with costs; n.º 5 with costs plus administrative costs of the analysis.

## Findings
* `art32_coincidence_zero_fee`: depends on the reading. Non-SME firms pay a fee to register their
  consumption (art. 32 n.º 1 a)) and one to register the audits, the latter only when the
  installation is not subject to audits under the SGCIE, the SCE or the RGCE Transportes (b)). When
  both registrations coincide, «é devida apenas a taxa relativa ao registo das auditorias» (n.º 2).
  The case is a firm subject to one of those three regimes.
  - n.º 2 removes the consumption fee even when no audit fee is due: the firm pays the fee if it
    registers the consumption alone, and nothing if it registers it with the audits;
  - n.º 2 presupposes that the audit fee is due: when it is not, the consumption fee of n.º 1 a)
    remains. No defect.

## Notes (not findings)
* Art. 42 n.º 2 cites "alínea g) do n.º 4 do artigo 4.º" for the 9 % target, but art. 4 n.º 4 ends at f), which
  states the 9 %; the object is unambiguous. It also says "mantêm-se em vigor ao termo do prazo", read as "até ao
  termo".
* Art. 13 n.º 2 speaks of firms "dispensadas" of audits under art. 12 n.º 8, which in fact lengthens the cycle to 8
  years rather than dispensing; registration stays 4-yearly (`art13_registers_twice_per_unrentable_cycle`).
* Art. 9 n.º 2 c) (acquisitions to preserve classified buildings) is largely covered by n.º 3 h).
* Art. 26: when costs < benefits ≤ costs + administrative costs both n.º 4 and n.º 5 apply
  (`art26_branches_overlap`); both only direct the minister to promote measures, so no conflict.
* Art. 4 n.º 4 a) counts 2014 at 1 % although n.º 1 asks 1,5 % from 2014; this is the phasing itself.
* Art. 31 frames lie within the RGCO art. 17 general maxima (`art31_within_rgco_maxima`).

## Left out
Art. 4 n.º 2 b) beyond its start date (the policy measures are in art. 5), art. 15 n.os 2–3, art. 17 n.os 4–7,
art. 26 n.º 3 (content of the analysis), art. 31 n.os 3, 4, 6, art. 32 n.os 3–5 (amounts are in portarias),
art. 37 n.os 1, 5, 6, 9–13, 15 (maintenance of regimes by reference to DL 23/2010 / Portaria 140/2012),
art. 42 n.º 1 (list of revoked provisions). Arts. 6, 7, 8 are in the triage file.
-/

namespace Law.Acts.DL_68_A_2015.P007

open Law

/-! ## General -/

/-- Source: DL 68-A/2015 [decreto] art. 43 (vigor 1900-01-01). "entra em vigor no dia seguinte ao da sua
publicação"; published in DR n.º 84/2015 of 2015-04-30, so in force from 2015-05-01. -/
def entryIntoForce : Date := ⟨2015, 5, 1⟩

/-- Add `k` years (29 February clamps to 28). -/
def addYears (d : Date) (k : Nat) : Date :=
  let y := d.y + k
  ⟨y, d.m, min d.d (Date.daysInMonth y d.m)⟩

/-- Month index `y·12 + m − 1`. -/
def monthIdx (d : Date) : Nat := d.y * 12 + (d.m - 1)

/-! ## Art. 4 — cumulative energy-savings target -/

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 1 (vigor 2022-10-15). New savings of 1,5 % per year, 2014–2020. -/
def art4AnnualRate : Rate := 1500

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 1 (vigor 2022-10-15). Years of the cumulative target. -/
def art4Years : List Nat := [2014, 2015, 2016, 2017, 2018, 2019, 2020]

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 1 (vigor 2022-10-15). Base years of the average sales. -/
def art4BaseYears : List Nat := [2010, 2011, 2012]

/-- Cumulative n.º 1 path: 7 × 1,5 % = 10,5 % of the average. -/
def art4FullCumulative : Rate := art4Years.length * art4AnnualRate

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 4 a)-f) (vigor 2022-10-15). Yearly new-savings levels of the
phased path (2014: 1 % "percentagem anual do ano anterior"). -/
def art4PhasedAnnual : Nat → Rate
  | 2014 => 1000 | 2015 => 1000 | 2016 => 1250 | 2017 => 1250
  | 2018 => 1500 | 2019 => 1500 | 2020 => 1500 | _ => 0

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 4 a)-f) (vigor 2022-10-15). Cumulative levels stated in the text. -/
def art4PhasedStated : Nat → Option Rate
  | 2015 => some 2000 | 2016 => some 3250 | 2017 => some 4500
  | 2018 => some 6000 | 2019 => some 7500 | 2020 => some 9000 | _ => none

/-- Sum of the phased yearly levels from 2014 to `y`. -/
def art4PhasedCumulative (y : Nat) : Rate :=
  ((List.range (y + 1 - 2014)).map (fun i => art4PhasedAnnual (2014 + i))).foldl (· + ·) 0

/-- The cumulative figures in n.º 4 a)-f) are exactly the running sums of the yearly levels. -/
theorem art4_stated_levels_consistent :
    ∀ y ∈ [2015, 2016, 2017, 2018, 2019, 2020], art4PhasedStated y = some (art4PhasedCumulative y) := by
  decide

/-- The phased path removes exactly 1/7 of the n.º 1 path (1,5 of 10,5 points): less than the 25 % cap. -/
theorem art4_phasing_removes_one_seventh :
    art4FullCumulative = 10500 ∧ 7 * (art4FullCumulative - art4PhasedCumulative 2020) = art4FullCumulative ∧
    4 * (art4FullCumulative - art4PhasedCumulative 2020) < art4FullCumulative := by decide

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 2 a) (vigor 2022-10-15). Early specific actions counted: started
after 2008-12-31 and up to 2013-12-31, projected to still produce effects in 2020. -/
def art4EarlyActionCounts (start : Date) (effectIn2020 : Bool) : Bool :=
  decide (Date.mk 2008 12 31 < start) && decide (start ≤ Date.mk 2013 12 31) && effectIn2020

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 2 b) (vigor 2022-10-15). Policy-measure actions counted when in
implementation since 2014-01-01. -/
def art4PolicyActionCounts (implementedFrom : Date) : Bool := decide (Date.mk 2014 1 1 ≤ implementedFrom)

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 3 (vigor 2022-10-15). Effective requirement ×4: the reduction from
early actions and CELE exclusion beyond 25 % of `full` is disregarded. -/
def art4n3Requirement4 (full reduced : Nat) : Nat := max (4 * reduced) (3 * full)

theorem art4n3_floor (full reduced : Nat) : 3 * full ≤ art4n3Requirement4 full reduced := by
  unfold art4n3Requirement4; omega

theorem art4n3_within_cap (full reduced : Nat) (h : 4 * (full - reduced) ≤ full) (hr : reduced ≤ full) :
    art4n3Requirement4 full reduced = 4 * reduced := by
  unfold art4n3Requirement4; omega

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 4 (vigor 2022-10-15). Phasing is available when the n.º 3
reduction falls short of the cap and the phased requirement (6/7 of the reduced one) keeps the total reduction
within 25 % of `full`: `4·(full − 6/7·reduced) ≤ full`, kept ×7. -/
def art4PhasingAllowed (full reduced : Nat) : Prop :=
  4 * (full - reduced) < full ∧ 28 * full ≤ 7 * full + 24 * reduced

instance (f r : Nat) : Decidable (art4PhasingAllowed f r) := by unfold art4PhasingAllowed; infer_instance

/-- Under this reading phasing is available iff the n.º 3 reduction is at most 1/8 (12,5 %) of the full target. -/
theorem art4_phasing_allowed_iff (full reduced : Nat) (hp : 0 < full) (hr : reduced ≤ full) :
    art4PhasingAllowed full reduced ↔ 8 * (full - reduced) ≤ full := by
  unfold art4PhasingAllowed; omega

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 5 (vigor 2022-10-15). Yearly new savings 2021–2030: 0,8 % of
final energy consumption. -/
def art4n5Rate (year : Nat) : Rate := if 2021 ≤ year ∧ year ≤ 2030 then 800 else 0

/-- Source: DL 68-A/2015 [decreto] art. 4 n.º 5 (vigor 2022-10-15). Base: average of the last three-year period
before 2019-01-01. -/
def art4n5BaseYears : List Nat := [2016, 2017, 2018]

/-- Required new savings in `year` ×3, in units of 10⁻⁵ of the consumption unit. -/
def art4n5Required3 (year c2016 c2017 c2018 : Nat) : Int := (c2016 + c2017 + c2018 : Nat) * art4n5Rate year

/-- A declared saving. -/
structure Saving where
  realised : Date
  fromEUDirectLaw : Bool
  buildingRenovationDL101D : Bool
  overlapsCounted : Bool

/-- Source: DL 68-A/2015 [decreto] art. 4 n.os 6, 7, 8 (vigor 2022-10-15). Whether a saving counts for the
n.os 1 and 4 targets: realised up to 2020-12-31, not from EU direct-application law (save building renovation
under DL 101-D/2020), not double counted. -/
def art4CountsFor2020 (s : Saving) : Bool :=
  decide (s.realised ≤ Date.mk 2020 12 31) && (!s.fromEUDirectLaw || s.buildingRenovationDL101D) &&
    !s.overlapsCounted

/-- Source: DL 68-A/2015 [decreto] art. 4 n.os 7, 8 (vigor 2022-10-15). Whether a saving may be declared for the
2021–2030 target. -/
def art4CountsFor2030 (s : Saving) : Bool :=
  decide (Date.mk 2021 1 1 ≤ s.realised) && decide (s.realised ≤ Date.mk 2030 12 31) &&
    (!s.fromEUDirectLaw || s.buildingRenovationDL101D) && !s.overlapsCounted

/-- No saving counts for both periods. -/
theorem art4_periods_disjoint (s : Saving) : ¬ (art4CountsFor2020 s = true ∧ art4CountsFor2030 s = true) := by
  rcases s with ⟨⟨y, m, d⟩, a, b, c⟩
  simp only [art4CountsFor2020, art4CountsFor2030, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨⟨h1, _⟩, _⟩, ⟨⟨⟨h2, _⟩, _⟩, _⟩⟩
  have h1' : Date.key ⟨y, m, d⟩ ≤ Date.key ⟨2020, 12, 31⟩ := h1
  have h2' : Date.key ⟨2021, 1, 1⟩ ≤ Date.key ⟨y, m, d⟩ := h2
  simp only [Date.key] at h1' h2'
  omega

/-! ## Art. 9 — buildings bought or leased by the central administration -/

inductive EnergyClass | APlus | A | B | BMinus | C | D | E | F
  deriving DecidableEq, Repr

def EnergyClass.rank : EnergyClass → Nat
  | APlus => 7 | A => 6 | B => 5 | BMinus => 4 | C => 3 | D => 2 | E => 1 | F => 0

/-- Source: DL 68-A/2015 [decreto] art. 9 n.º 1 a), b) (vigor 1900-01-01). Minimum class: B- for new buildings;
D for existing ones, C from 2015-12-31. -/
def art9MinClass (newBuilding : Bool) (d : Date) : EnergyClass :=
  if newBuilding then .BMinus else if Date.mk 2015 12 31 ≤ d then .C else .D

/-- Reasons of art. 9 n.os 2 and 3. -/
structure Art9Case where
  isAcquisition : Bool        -- false: lease
  forMajorRenovationOrDemolition : Bool
  forResaleWithoutUse : Bool
  toPreserveClassified : Bool
  industrialAgriLivestock : Bool
  defenceSecurityConflict : Bool
  acquiredByLaw : Bool
  worship : Bool
  storageParkingWorkshop : Bool
  singleFamilyAreaM2 : Option Nat  -- `some a` for a single-family building of interior area a m²
  ruin : Bool
  classifiedOrSpecialValue : Bool

/-- Source: DL 68-A/2015 [decreto] art. 9 n.os 2, 3 (vigor 1900-01-01). Exceptions (n.º 2, acquisitions only)
and exclusions (n.º 3). -/
def art9Exempt (c : Art9Case) : Bool :=
  (c.isAcquisition && (c.forMajorRenovationOrDemolition || c.forResaleWithoutUse || c.toPreserveClassified)) ||
  c.industrialAgriLivestock || c.defenceSecurityConflict || c.acquiredByLaw || c.worship ||
  c.storageParkingWorkshop || (match c.singleFamilyAreaM2 with | some a => decide (a ≤ 50) | none => false) ||
  c.ruin || c.classifiedOrSpecialValue

/-- Source: DL 68-A/2015 [decreto] art. 9 n.os 1, 4 (vigor 1900-01-01). Whether the class requirement binds the
operation and, if so, whether `cls` meets it. `costEffective` stands for the n.º 1 proviso. -/
def art9Compliant (c : Art9Case) (newBuilding costEffective : Bool) (procedureStart contractDate : Date)
    (cls : EnergyClass) : Bool :=
  if art9Exempt c || !costEffective || decide (procedureStart < entryIntoForce) ||
      decide (contractDate < entryIntoForce) then true
  else decide ((art9MinClass newBuilding contractDate).rank ≤ cls.rank)

/-- The requirement for existing buildings only tightens over time, and is never stricter than for new ones. -/
theorem art9_min_class_order (d d' : Date) (h : d ≤ d') :
    (art9MinClass false d).rank ≤ (art9MinClass false d').rank ∧
    (art9MinClass false d').rank ≤ (art9MinClass true d').rank := by
  simp only [art9MinClass]
  by_cases h1 : Date.mk 2015 12 31 ≤ d <;> by_cases h2 : Date.mk 2015 12 31 ≤ d' <;>
    simp [h1, h2, EnergyClass.rank]
  exact absurd (Nat.le_trans h1 h) h2

/-! ## Art. 12 — energy audits -/

/-- Source: DL 68-A/2015 [decreto] art. 12 n.º 1 (vigor 2015-05-01). First audit due by 2015-12-05. -/
def art12FirstDeadline : Date := ⟨2015, 12, 5⟩

/-- Source: DL 68-A/2015 [decreto] art. 12 n.º 2 (vigor 2015-05-01). An audit is "rentável" when the cost of the
measures plus the audit cost is below the value of the savings over four years (constant energy prices, no
financing costs). -/
def art12Rentable (measuresCost auditCost savingsValue4y : Cents) : Bool :=
  decide (measuresCost + auditCost < savingsValue4y)

/-- Sectoral regime of the installation, building or fleet (n.os 4–7). -/
inductive Art12Regime | sgcie | rgceTransportes | sceLargeCommerce | sceOther | none
  deriving DecidableEq, Repr

/-- Source: DL 68-A/2015 [decreto] art. 12 n.os 1, 4-8 (vigor 2015-05-01). Years between anexo IV audits: 4
in every regime (n.º 4 and n.º 6 a) add an audit in the 4th year), 8 when not rentável (n.º 8). -/
def art12PeriodYears (_r : Art12Regime) (rentable : Bool) : Nat := if rentable then 4 else 8

/-- Source: DL 68-A/2015 [decreto] art. 12 n.os 1, 3 (vigor 2015-05-01). Non-SME firms are subject unless they run
a certified energy/environment management system whose audits meet anexo IV. -/
def art12Subject (isSME certifiedSystem systemAuditsMeetAnnexIV : Bool) : Bool :=
  !isSME && !(certifiedSystem && systemAuditsMeetAnnexIV)

/-- Source: DL 68-A/2015 [decreto] art. 12 n.os 1, 8 (vigor 2015-05-01). Next audit due date. -/
def art12NextDue (last : Option Date) (r : Art12Regime) (rentable : Bool) : Date :=
  match last with
  | none => art12FirstDeadline
  | some d => addYears d (art12PeriodYears r rentable)

/-- A certified system without anexo IV-compliant audits does not exempt. -/
theorem art12_certification_alone_insufficient : art12Subject false true false = true := rfl

/-! ## Art. 13 — registration -/

inductive Art13Unit | industrial | building | transport
  deriving DecidableEq, Repr

inductive Portal | sgcie | sce | rgceTransportes
  deriving DecidableEq, Repr

/-- Source: DL 68-A/2015 [decreto] art. 13 n.º 2 a)-c) (vigor 1900-01-01). Portal on which consumption and audits
are registered. -/
def art13Portal : Art13Unit → Portal
  | .industrial => .sgcie | .building => .sce | .transport => .rgceTransportes

/-- Source: DL 68-A/2015 [decreto] art. 13 n.os 1-3 (vigor 1900-01-01). Non-SME firms register, and register their
consumption every 4 years whatever their audit cycle (art. 12 n.º 8) or sectoral regime. -/
def art13RegistrationPeriodYears (isSME : Bool) (_rentable : Bool) (_r : Art12Regime) : Option Nat :=
  if isSME then none else some 4

/-- When audits are not rentável (8-year cycle) a firm registers its consumption twice per audit cycle. -/
theorem art13_registers_twice_per_unrentable_cycle (r : Art12Regime) :
    art13RegistrationPeriodYears false false r = some 4 ∧ art12PeriodYears r false = 2 * 4 := by
  simp [art13RegistrationPeriodYears, art12PeriodYears]

/-! ## Art. 15 — energy-efficiency management contracts -/

/-- Source: DL 68-A/2015 [decreto] art. 15 n.os 1, 4 (vigor 1900-01-01). The contract must be with a qualified
ESE and yield a net expense reduction of at least 10 % of the energy savings (value in cents). -/
def art15Valid (qualifiedESE : Bool) (savingsValue netExpenseReduction : Cents) : Bool :=
  qualifiedESE && decide (savingsValue ≤ 10 * netExpenseReduction)

/-! ## Art. 16-B — remote reading -/

/-- Source: DL 68-A/2015 [decreto] art. 16-B n.º 1 (vigor 2020-09-11). Meters installed after this date. -/
def art16BCutoff : Date := ⟨2020, 10, 25⟩
/-- Source: DL 68-A/2015 [decreto] art. 16-B n.º 2 (vigor 2020-09-11). Retrofit deadline for older meters. -/
def art16BRetrofitDeadline : Date := ⟨2027, 1, 1⟩

structure Meter where
  installed : Date
  remote : Bool
  viable : Bool           -- n.º 1: remote reading is technically and economically viable
  provenNotViable : Bool  -- n.º 2: non-viability has been proved

/-- Source: DL 68-A/2015 [decreto] art. 16-B n.os 1, 2 (vigor 2020-09-11). Whether the meter is compliant on
`today`. -/
def art16BCompliant (m : Meter) (today : Date) : Bool :=
  m.remote ||
    (if art16BCutoff < m.installed then !m.viable
     else m.provenNotViable || decide (today ≤ art16BRetrofitDeadline))

/-- Asymmetric burden: with viability neither shown nor disproved, a new non-remote meter is compliant, an old one
installed one day earlier is not after the retrofit deadline. -/
theorem art16B_burden_asymmetry :
    art16BCompliant ⟨⟨2020, 10, 26⟩, false, false, false⟩ ⟨2027, 1, 2⟩ = true ∧
    art16BCompliant ⟨⟨2020, 10, 25⟩, false, false, false⟩ ⟨2027, 1, 2⟩ = false := by decide

/-! ## Art. 17 — billing information -/

inductive BillingBasis | actual | estimated
  deriving DecidableEq, Repr

/-- Source: DL 68-A/2015 [decreto] art. 17 n.os 1-3 (vigor 1900-01-01). Basis of a billing interval: actual
consumption where feasible; under self-reading, estimated when the customer communicated no reading. -/
def art17Basis (feasible selfReading readingCommunicated : Bool) : BillingBasis :=
  if !feasible then .estimated
  else if selfReading && !readingCommunicated then .estimated else .actual

/-- Source: DL 68-A/2015 [decreto] art. 17 n.º 8 a), b) (vigor 1900-01-01). Months of history owed to smart-meter
customers: cumulative data for 36 months, detailed data for 24, each capped by the contract's age. -/
def art17HistoryMonths (monthsSinceContract : Nat) : Nat × Nat :=
  (min 36 monthsSinceContract, min 24 monthsSinceContract)

theorem art17_detailed_within_cumulative (k : Nat) : (art17HistoryMonths k).2 ≤ (art17HistoryMonths k).1 := by
  simp [art17HistoryMonths] <;> omega

/-! ## Art. 22 — reporting -/

/-- Source: DL 68-A/2015 [decreto] art. 22 (vigor 1900-01-01). DGEG's yearly progress report is due by 30 April. -/
def art22Deadline (year : Nat) : Date := ⟨year, 4, 30⟩

def art22OnTime (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ art22Deadline year)

/-! ## Art. 26 — cogeneration potential -/

/-- Source: DL 68-A/2015 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Assessment to be concluded by 2015-10-31. -/
def art26AssessmentDeadline : Date := ⟨2015, 10, 31⟩
/-- Source: DL 68-A/2015 [decreto] art. 26 n.º 6 (vigor 1900-01-01). Report to the Commission by 2015-12-31. -/
def art26ReportDeadline : Date := ⟨2015, 12, 31⟩

/-- Source: DL 68-A/2015 [decreto] art. 26 n.os 4, 5 (vigor 1900-01-01). Which branches apply: n.º 4 (benefits
exceed costs: promote infrastructure measures), n.º 5 (benefits do not exceed costs including administrative costs:
measures that may exempt from cost-benefit analysis). -/
def art26Branches (benefits costs adminCosts : Nat) : Bool × Bool :=
  (decide (costs < benefits), !decide (costs + adminCosts < benefits))

/-- Every outcome triggers at least one branch; both apply when costs < benefits ≤ costs + admin costs. -/
theorem art26_branches_cover (b c a : Nat) : (art26Branches b c a).1 || (art26Branches b c a).2 := by
  simp [art26Branches] <;> omega

theorem art26_branches_overlap (b c a : Nat) :
    ((art26Branches b c a).1 && (art26Branches b c a).2) = true ↔ c < b ∧ b ≤ c + a := by
  simp [art26Branches] <;> omega

/-! ## Art. 31 — contraordenações -/

/-- Source: DL 68-A/2015 [decreto] art. 31 n.os 1, 2 (vigor 2020-12-08). Coima frame (min, max) in cents: natural
person 250–3 740 €, legal person 2 500–44 000 €; both limits halved for negligence. -/
def art31Frame (legalPerson negligent : Bool) : Nat × Nat :=
  let f : Nat × Nat := if legalPerson then (250000, 4400000) else (25000, 374000)
  if negligent then (f.1 / 2, f.2 / 2) else f

/-- Source: DL 68-A/2015 [decreto] art. 31 n.º 1 a)-c) (vigor 2020-12-08). Provisions whose breach is an offence
(article label, paragraph; paragraph 0 = whole article). For art. 16 n.os 2–5, only individual heating, cooling
and domestic hot water meters. -/
def art31Covered : String → Nat → Bool
  | "12", n => [1, 4, 5, 6, 7, 8].contains n
  | "13", n => [1, 2].contains n
  | "16", n => [2, 3, 4, 5].contains n
  | "16-A", _ => true | "16-B", _ => true | "17-A", _ => true | "18-A", _ => true
  | _, _ => false

/-- Source: DL 68-A/2015 [decreto] art. 31 n.º 5 (vigor 2020-12-08). Split of the proceeds (State, Fundo de
Eficiência Energética), exact, in hundredths of a cent. -/
def art31Split (coima : Cents) : Int × Int := (60 * coima, 40 * coima)

theorem art31_split_total (c : Cents) : (art31Split c).1 + (art31Split c).2 = 100 * c := by
  simp [art31Split] <;> omega

/-- Halving is exact and keeps each frame non-empty. -/
theorem art31_frames_wellformed (lp ng : Bool) : (art31Frame lp ng).1 < (art31Frame lp ng).2 := by
  cases lp <;> cases ng <;> decide

/-- The frames stay within the RGCO art. 17 general maxima (natural, legal, negligence). -/
theorem art31_within_rgco_maxima :
    (art31Frame false false).2 ≤ Law.Coimas.rgcoMaxNat ∧ (art31Frame true false).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    (art31Frame false true).2 ≤ Law.Coimas.rgcoNegMaxNat ∧ (art31Frame true true).2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  decide

/-! ## Art. 32 — fees -/

inductive Fee | consumptionRegistration | auditRegistration
  deriving DecidableEq, Repr

/-- Source: DL 68-A/2015 [decreto] art. 32 n.os 1, 2 (vigor 1900-01-01). Fees due for a registration act:
consumption registration (art. 13 n.º 2); audit registration only when the installation is not under SGCIE, SCE or
RGCE Transportes; when both registrations coincide, only the audit fee. -/
def art32FeesDue (registersConsumption registersAudit underSectoralRegime : Bool) : List Fee :=
  let auditFee := registersAudit && !underSectoralRegime
  if registersConsumption && registersAudit then
    (if auditFee then [.auditRegistration] else [])
  else
    (if registersConsumption then [.consumptionRegistration] else []) ++
      (if auditFee then [.auditRegistration] else [])

/-- **Finding that depends on the reading.** A non-SME firm under a sectoral regime (which still
registers audits, art. 13 n.os 2-3) owes no audit fee (art. 32 n.º 1 b)). If n.º 2 removes the
consumption fee even then, the firm pays it when it registers consumption alone, but nothing when it
registers consumption together with its audits. No defect if n.º 2 presupposes that the audit fee is
due. -/
theorem art32_coincidence_zero_fee :
    art32FeesDue true false true = [.consumptionRegistration] ∧ art32FeesDue true true true = [] := by decide

/-- Source: DL 68-A/2015 [decreto] art. 32 n.º 4 (vigor 1900-01-01). Fees of non-SME firms consuming more than
100 GWh per year are set by a portaria that also involves the minister for industry (consumption in MWh). -/
def art32LargeConsumer (annualMWh : Nat) : Bool := decide (100000 < annualMWh)

/-- Source: DL 68-A/2015 [decreto] art. 32 n.º 6 (vigor 1900-01-01). Payment deadline: 10 days after the
notification for payment, unless self-assessment applies (`none`). `countable` decides which days count. -/
def art32PaymentDeadline (countable : Date → Bool) (selfAssessment : Bool) (notified : Date) : Option Date :=
  if selfAssessment then none
  else
    let rec go : Nat → Nat → Date → Date
      | 0, _, d => d
      | _, 0, d => d
      | k + 1, f + 1, d =>
        let d' := d.addDays 1
        if countable d' then go k (f + 1) d' else go (k + 1) f d'
    some (go 10 60 notified)

/-! ## Art. 37 — existing cogenerations (month indices) -/

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 2 (vigor 1900-01-01). End of the old sale regime: 180 months after
entry into operation or 120 months after DL 23/2010 entered into force, whichever comes first. -/
def art37n2End (entryOperation dl23Entry : Nat) : Nat := min (entryOperation + 180) (dl23Entry + 120)

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Eligibility (establishment licence by DL
23/2010's entry into force, exploitation licence within 36 months, no opt-in, prior communication) and end:
120 months after entry into operation. -/
def art37n3End (estabLicence dl23Entry exploitLicence entryOperation : Nat) (optedIn communicated : Bool) :
    Option Nat :=
  if estabLicence ≤ dl23Entry ∧ exploitLicence ≤ estabLicence + 36 ∧ !optedIn ∧ communicated then
    some (entryOperation + 120)
  else none

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 4 (vigor 1900-01-01). After the n.os 2/3 term, efficient
non-renewable cogenerations: Portaria 140/2012 art. 10 regime for at most 120 months, then the general modality. -/
def art37n4End (termN2N3 : Nat) : Nat := termN2N3 + 120

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 7 (vigor 1900-01-01). Renewable cogenerations not moved to the DL
23/2010 regime keep their tariff and premiums for at most 120 months from the n.os 2/3 term. -/
def art37n7End (termN2N3 : Nat) : Nat := termN2N3 + 120

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 8 (vigor 1900-01-01). Renewable cogenerations already moved: at most
120 months from this decree-law's entry into force. -/
def art37n8End : Nat := monthIdx entryIntoForce + 120

/-- Source: DL 68-A/2015 [decreto] art. 37 n.º 14 (vigor 1900-01-01). Special modality for converted installations:
60 months from this decree-law's entry into force or 120 months from conversion, whichever is later; eligibility
a) licence requested within 12 months of DL 23/2010's entry into force and operation within 24 months of the
licence, or b) conversion before that entry into force and operation within 24 months of the production licence. -/
def art37n14End (dl23Entry conversion licenceRequest licence entryOperation : Nat) : Option Nat :=
  let a := licenceRequest ≤ dl23Entry + 12 ∧ entryOperation ≤ licence + 24
  let b := conversion < dl23Entry ∧ entryOperation ≤ licence + 24
  if a ∨ b then some (max (monthIdx entryIntoForce + 60) (conversion + 120)) else none

/-- The n.º 2 term never runs past 120 months after DL 23/2010, whatever the date of entry into operation. -/
theorem art37n2_capped (e d : Nat) : art37n2End e d ≤ d + 120 := by unfold art37n2End; omega

/-- n.º 8 ends in May 2025 (month index of 2025-05). -/
theorem art37n8_end_may_2025 : art37n8End = monthIdx ⟨2025, 5, 1⟩ := by decide

/-- n.º 14 never ends before May 2020, and later conversions extend it month for month. -/
theorem art37n14_floor (d c r l e x : Nat) (h : art37n14End d c r l e = some x) :
    monthIdx ⟨2020, 5, 1⟩ ≤ x := by
  unfold art37n14End at h
  simp only at h
  split at h
  · cases h; simp only [monthIdx, entryIntoForce]; omega
  · cases h

/-! ## Art. 42 n.º 2 — survival of DL 319/2009 provisions -/

/-- Source: DL 68-A/2015 [decreto] art. 42 n.º 2 (vigor 1900-01-01). DL 319/2009 art. 4 n.os 1, 4, 5 and anexos I,
III, IV remain in force until the term of the 9 % target (end of 2020, art. 4 n.º 4 f)). -/
def art42DL319Survives (d : Date) : Bool := decide (d ≤ Date.mk 2020 12 31)

end Law.Acts.DL_68_A_2015.P007
