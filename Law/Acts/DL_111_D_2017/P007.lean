import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 111-D/2017 (pressure equipment): scope, thresholds, economic operators, notification, safeguard

## Articles formalized (text from `data/dre.sqlite3`)
* art. 2: scope (PS > 0,5 bar) and the 22 exclusions of n.º 2, with r) (beverage containers,
  PS·V ≤ 500 bar·L and PS ≤ 7 bar), v) (gas pressure above the liquid ≤ 0,5 bar) and f) (at most class I
  and covered by one of the listed acts) computed.
* art. 5: the thresholds of n.º 1 a)–f) that put equipment under the essential safety requirements of
  annex I, the assemblies of n.ºs 2 and 3, and the "sound engineering practice" regime (SEP) of
  n.ºs 4–6 (no CE marking).
* art. 7: manufacturer duties by regime (annex I vs SEP) and the 10-year retention period.
* art. 8: validity of a manufacturer's mandate (written, no duties a)–c) of art. 7, minimum content).
* art. 9: when an importer may place equipment on the market (checklist by regime); 10-year retention.
* art. 12: 10-year retention of supplier/customer identification, from each of the two triggers.
* art. 16: European approval of materials: 3-month observation window, prior-use data before
  1999-11-29, mandatory withdrawal.
* art. 20: notified bodies may start only after two weeks without objections; IPQ must act on IPAC reports.
* art. 25: IPQ asks IPAC within five days of the submission; fallback channel.
* art. 29: corrective measures, provisional measures on failure, deemed justified after three months.
* art. 39: distribution of the coimas 60/10/20/10.
* art. 43: transitional placing on the market / putting into service (2002-05-29, 2015-06-01).

## Modelling choices and readings
* Units: PS and vapour pressures in mbar (gauge), volume V in mL, DN dimensionless. Hence
  "PS·V > 25 bar·L" is `ps * v > 25 * 10^6` and "PS·DN > 1000 bar" is `ps * dn > 1000 * 1000`.
* Art. 5 n.º 1 a) i), a) ii), b) i) list the conditions as «cujo volume seja superior a 1 litro, cujo
  produto PS . V seja superior a 25 bar . L, ou cuja pressão PS seja superior a 200 bar». Main reading:
  (V > 1 L and PS·V > limit) or PS > limit (`vesselGasG1`). The literal three-way disjunction is
  `vesselGasG1Disj`; `art5_1ai_readings_differ` gives the exact case (2 L at 1 bar) where they differ.
  The annex II tables that would settle this are "ver documento original" in the DB, so this is a note.
* Equipment "aquecidos por chama ... sujeitos ao risco de sobreaquecimento" (kind `fired`) is read as
  excluded from a)/b) («exceto os referidos na alínea c)») whether or not it meets the c) limits; below
  them it falls under n.º 4 (SEP).
* Judgment facts ("motivos para crer", "adequado", gravity of a failure, "se necessário") are Bool inputs.
* Periods in months/years end per Código Civil art. 279 c), reused from `Law.Civil.GeralObrigacoes`
  (`addMonths`, `addYears`). Art. 25's "cinco dias" and art. 20's "duas semanas" are counted as calendar
  days (the article states no counting rule).
* Art. 39 shares are `Rate` (milli-percent) and rounded down per beneficiary; the residue is < 4 cents.

## Notes (not findings)
* Art. 16 n.º 6 says «Findo o prazo referido no artigo anterior»; art. 15 has no period. The only period
  in the vicinity is the three months of art. 16 n.º 5, which is how `art16_mayIssue` reads it.
* Art. 43 n.º 1 is contained in n.º 2 (`art43_1_within_2`): anything placed on the market by 2002-05-29
  was placed before 2015-06-01, and n.º 2 also allows putting into service.
* Art. 5 n.º 2 b) and n.º 3 may both apply to a manually solid-fuel-fed hot-water assembly marketed as an
  assembly with an n.º 1 component (`art5_2b_3_overlap`); n.º 3 does not say "only", so full annex I
  applies; no conflict.
* Art. 5 n.º 4 covers only a)–e): safety/pressure accessories for equipment not covered by n.º 1 are
  given no regime by this article (`art5Regime` returns `none`).
* `group2_covered_implies_group1`: for every line of art. 5 n.º 1 a), b), d), e) the group-2 thresholds
  are stricter than group 1 (except extinguishers/breathing bottles, named only for group 2).

## Findings
None.

## Left out
The annex I requirements themselves, the class tables of annex II (missing from the DB), the modules of
annex III, and the content of the duties of art. 7 h)–p) beyond whether they apply.
-/

namespace Law.Acts.DL_111_D_2017.P007
open Law

/-! ## Art. 2 — scope -/

/-- Facts for the scope test of art. 2. Pressures in mbar, volume in mL. -/
structure ScopeFacts where
  ps : Nat
  v : Nat
  pipeline : Bool := false            -- a)
  waterNetwork : Bool := false        -- b)
  simplePressureVessel : Bool := false -- c)
  aerosol : Bool := false             -- d)
  vehicleEquipment : Bool := false    -- e)
  riskClass : Nat := 0                -- art. 14 class (1..4); 0 = not classified
  coveredByListedAct : Bool := false  -- f) i)–vi)
  military : Bool := false            -- g)
  nuclear : Bool := false             -- h)
  wellControl : Bool := false         -- i)
  pressureNotSignificant : Bool := false -- j)
  blastFurnace : Bool := false        -- k)
  hvEquipmentHousing : Bool := false  -- l)
  cableEnclosure : Bool := false      -- m)
  shipAircraftRocket : Bool := false  -- n)
  flexibleCasing : Bool := false      -- o)
  silencer : Bool := false            -- p)
  carbonatedDrinkBottle : Bool := false -- q)
  beverageContainer : Bool := false   -- r)
  dangerousGoodsSeaAir : Bool := false -- s)
  dangerousGoodsLand : Bool := false  -- t)
  hotWaterRadiator : Bool := false    -- u)
  liquidContainer : Bool := false     -- v)
  gasAboveLiquid : Nat := 0           -- v) gas pressure above the liquid, mbar

/-- Source: DL 111-D/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The exclusions a)–v); r), v), f) computed. -/
def art2Excluded (f : ScopeFacts) : Bool :=
  f.pipeline || f.waterNetwork || f.simplePressureVessel || f.aerosol || f.vehicleEquipment ||
  (decide (f.riskClass ≤ 1) && f.coveredByListedAct) ||
  f.military || f.nuclear || f.wellControl || f.pressureNotSignificant || f.blastFurnace ||
  f.hvEquipmentHousing || f.cableEnclosure || f.shipAircraftRocket || f.flexibleCasing ||
  f.silencer || f.carbonatedDrinkBottle ||
  (f.beverageContainer && decide (f.ps * f.v ≤ 500 * 1000 * 1000) && decide (f.ps ≤ 7000)) ||
  f.dangerousGoodsSeaAir || f.dangerousGoodsLand || f.hotWaterRadiator ||
  (f.liquidContainer && decide (f.gasAboveLiquid ≤ 500))

/-- Source: DL 111-D/2017 [decreto] art. 2 n.º 1 (vigor 1900-01-01). In scope: PS > 0,5 bar and no exclusion. -/
def art2InScope (f : ScopeFacts) : Bool := decide (f.ps > 500) && !art2Excluded f

/-- Art. 2 f) excludes only up to class I: a class II machine is in scope. -/
theorem art2f_class2_in_scope :
    art2InScope { ps := 20000, v := 10000, riskClass := 2, coveredByListedAct := true } = true := by
  decide

/-! ## Art. 5 — essential requirements vs sound engineering practice -/

inductive FluidGroup | g1 | g2
  deriving DecidableEq, Repr

inductive Kind
  | vessel          -- recipiente
  | fired           -- aquecido por chama ou de outro modo, risco de sobreaquecimento
  | pressureCooker
  | piping
  | accessory       -- acessório de segurança / sob pressão
  deriving DecidableEq, Repr

structure Equipment where
  kind : Kind
  group : FluidGroup
  ps : Nat                          -- mbar
  v : Nat := 0                      -- mL
  dn : Nat := 0
  vapourPressure : Nat := 0         -- at TS, mbar above 1013 mbar
  steamTempC : Nat := 0             -- c): temperature of steam / superheated water
  extinguisherOrBreathing : Bool := false
  forCoveredEquipment : Bool := false  -- f): accessory for equipment under a)–e)

/-- Main reading of a) i): (V > 1 L ∧ PS·V > 25 bar·L) ∨ PS > 200 bar. -/
def vesselGasG1 (ps v : Nat) : Bool :=
  (decide (v > 1000) && decide (ps * v > 25 * 1000 * 1000)) || decide (ps > 200 * 1000)

/-- Literal three-way disjunction of a) i). -/
def vesselGasG1Disj (ps v : Nat) : Bool :=
  decide (v > 1000) || decide (ps * v > 25 * 1000 * 1000) || decide (ps > 200 * 1000)

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Vessels for gases/vapours (vapour pressure > 0,5 bar). -/
def art5_1a (e : Equipment) : Bool :=
  e.kind == .vessel && decide (e.vapourPressure > 500) &&
  match e.group with
  | .g1 => vesselGasG1 e.ps e.v
  | .g2 => (decide (e.v > 1000) && decide (e.ps * e.v > 50 * 1000 * 1000)) ||
           decide (e.ps > 1000 * 1000) || e.extinguisherOrBreathing

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Vessels for liquids (vapour pressure ≤ 0,5 bar). -/
def art5_1b (e : Equipment) : Bool :=
  e.kind == .vessel && decide (e.vapourPressure ≤ 500) &&
  match e.group with
  | .g1 => (decide (e.v > 1000) && decide (e.ps * e.v > 200 * 1000 * 1000)) || decide (e.ps > 500 * 1000)
  | .g2 => (decide (e.ps > 10 * 1000) && decide (e.ps * e.v > 10000 * 1000 * 1000)) ||
           decide (e.ps > 1000 * 1000)

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). Fired steam/superheated water > 110 °C, V > 2 L; all pressure cookers. -/
def art5_1c (e : Equipment) : Bool :=
  (e.kind == .fired && decide (e.steamTempC > 110) && decide (e.v > 2000)) || e.kind == .pressureCooker

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 d) (vigor 1900-01-01). Piping for gases/vapours. -/
def art5_1d (e : Equipment) : Bool :=
  e.kind == .piping && decide (e.vapourPressure > 500) &&
  match e.group with
  | .g1 => decide (e.dn > 25)
  | .g2 => decide (e.dn > 32) && decide (e.ps * e.dn > 1000 * 1000)

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 e) (vigor 1900-01-01). Piping for liquids. -/
def art5_1e (e : Equipment) : Bool :=
  e.kind == .piping && decide (e.vapourPressure ≤ 500) &&
  match e.group with
  | .g1 => decide (e.dn > 25) && decide (e.ps * e.dn > 2000 * 1000)
  | .g2 => decide (e.ps > 10 * 1000) && decide (e.dn > 200) && decide (e.ps * e.dn > 5000 * 1000)

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Equipment subject to annex I (a)–f)). -/
def art5_1 (e : Equipment) : Bool :=
  art5_1a e || art5_1b e || art5_1c e || art5_1d e || art5_1e e ||
  (e.kind == .accessory && e.forCoveredEquipment)

inductive Regime
  | annexI        -- essential safety requirements, conformity assessment, CE marking
  | annexIPartial -- art. 5 n.º 3: only annex I n.ºs 2.10, 2.11, 3.4, 5 a) and d)
  | sep           -- sound engineering practice, no CE marking (n.ºs 4–6)
  deriving DecidableEq, Repr

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Regime of a single equipment;
`none` for accessories not destined to equipment under a)–e) (n.º 4 lists only a)–e)). -/
def art5Regime (e : Equipment) : Option Regime :=
  if art5_1 e then some .annexI
  else if e.kind == .accessory then none
  else some .sep

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 6 (vigor 1900-01-01). CE marking under this act only for annex I. -/
def art5CEMarking (r : Regime) : Bool := r != .sep

structure Assembly where
  hasN1Equipment : Bool       -- at least one equipment under n.º 1
  steamAbove110 : Bool        -- generation of steam / superheated water > 110 °C
  hasFiredComponent : Bool    -- with a fired equipment with risk of overheating
  marketedAsAssembly : Bool   -- n.º 2 b): manufacturer intends it as an assembly
  hotWaterUpTo110 : Bool      -- n.º 3
  manualSolidFuel : Bool      -- n.º 3
  ps : Nat                    -- mbar
  v : Nat                     -- mL

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Assemblies under full annex I. -/
def art5_2 (a : Assembly) : Bool :=
  a.hasN1Equipment &&
  ((a.steamAbove110 && a.hasFiredComponent) || (!(a.steamAbove110 && a.hasFiredComponent) && a.marketedAsAssembly))

/-- Source: DL 111-D/2017 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Hot water ≤ 110 °C, manual solid fuel, PS·V > 50 bar·L. -/
def art5_3 (a : Assembly) : Bool :=
  a.hotWaterUpTo110 && a.manualSolidFuel && decide (a.ps * a.v > 50 * 1000 * 1000)

/-- Source: DL 111-D/2017 [decreto] art. 5 n.ºs 2-4 (vigor 1900-01-01). Regime of an assembly (n.º 2 prevails as superset of n.º 3). -/
def assemblyRegime (a : Assembly) : Regime :=
  if art5_2 a then .annexI else if art5_3 a then .annexIPartial else .sep

/-- The two readings of a) i) differ: a 2 L group-1 gas vessel at 1 bar. -/
theorem art5_1ai_readings_differ :
    vesselGasG1 1000 2000 = false ∧ vesselGasG1Disj 1000 2000 = true := by decide

/-- Under the main reading the conjunctive test implies the literal one. -/
theorem vesselGasG1_imp_disj (ps v : Nat) : vesselGasG1 ps v = true → vesselGasG1Disj ps v = true := by
  simp only [vesselGasG1, vesselGasG1Disj, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  omega

private theorem big_product (ps v : Nat) (h1 : ps ≤ 500 * 1000) (h2 : v ≤ 1000) :
    ps * v ≤ 500 * 1000 * 1000 := by
  have := Nat.mul_le_mul h1 h2; simpa using this

/-- Group-2 thresholds are stricter than group 1 on every line of n.º 1 a), b), d), e)
(extinguishers/breathing bottles aside, which are named only for group 2). -/
theorem group2_covered_implies_group1 (e : Equipment) (hx : e.extinguisherOrBreathing = false)
    (h : art5_1 { e with group := .g2 } = true) : art5_1 { e with group := .g1 } = true := by
  simp only [art5_1, art5_1a, art5_1b, art5_1c, art5_1d, art5_1e, vesselGasG1, hx, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, Bool.or_false] at h ⊢
  rcases h with ((((⟨⟨hk, hv⟩, h⟩ | ⟨⟨hk, hv⟩, h⟩) | h) | ⟨⟨hk, hv⟩, h⟩) | ⟨⟨hk, hv⟩, h⟩) | h
  · left; left; left; left; left; exact ⟨⟨hk, hv⟩, by omega⟩
  · left; left; left; left; right; refine ⟨⟨hk, hv⟩, ?_⟩
    rcases h with ⟨h1, h2⟩ | h
    · by_cases hp : e.ps > 500 * 1000
      · right; exact hp
      · left
        refine ⟨?_, by omega⟩
        by_cases hv' : e.v > 1000
        · exact hv'
        · have := big_product e.ps e.v (by omega) (by omega); omega
    · right; omega
  · left; left; left; right; exact h
  · left; left; right; exact ⟨⟨hk, hv⟩, by omega⟩
  · left; right; exact ⟨⟨hk, hv⟩, by omega⟩
  · right; exact h

/-- Beverage containers excluded by art. 2 r) can lie above the art. 5 n.º 1 a) ii) group-2 threshold
(7 bar, 70 L: PS·V = 490 bar·L > 50 bar·L): the exclusion does real work. -/
theorem art2r_excludes_annexI_vessel :
    art5_1 { kind := .vessel, group := .g2, ps := 7000, v := 70000, vapourPressure := 1000 } = true ∧
    art2InScope { ps := 7000, v := 70000, beverageContainer := true } = false := by decide

/-- Art. 5 n.º 2 b) and n.º 3 can overlap; the full regime then applies. -/
theorem art5_2b_3_overlap :
    art5_2 ⟨true, false, true, true, true, true, 3000, 100000⟩ = true ∧
    art5_3 ⟨true, false, true, true, true, true, 3000, 100000⟩ = true ∧
    assemblyRegime ⟨true, false, true, true, true, true, 3000, 100000⟩ = .annexI := by decide

/-! ## Art. 7 — manufacturer duties -/

inductive MfrDuty
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: DL 111-D/2017 [decreto] art. 7 (vigor 1900-01-01). Duties by regime: a), c), d), e), k) for
equipment of art. 5 n.ºs 1-3; b), l) for n.º 4; the rest for both. d)/e) need an applicable art. 15
procedure, which exists only for classified (n.º 1) equipment. -/
def art7Applies (r : Regime) : MfrDuty → Bool
  | .a | .c | .d | .e | .k => r != .sep
  | .b | .l => r == .sep
  | _ => true

/-- Source: DL 111-D/2017 [decreto] art. 7 f) (vigor 1900-01-01). Documentation kept for 10 years from placing on the market. -/
def art7RetentionEnd (placed : Date) : Date := Law.Civil.GeralObrigacoes.addYears placed 10

/-- SEP equipment never triggers the CE duty of art. 7 e), consistent with art. 5 n.º 6; and exactly one
of a)/b) applies to every regime. -/
theorem art7_consistent_art5 (r : Regime) :
    (art7Applies r .e = art5CEMarking r) ∧ (art7Applies r .a != art7Applies r .b) := by
  cases r <;> decide

/-! ## Art. 8 — mandataries -/

structure Mandate where
  written : Bool
  delegated : List MfrDuty
  keepsDocs10y : Bool      -- n.º 3 a)
  providesInfo : Bool      -- n.º 3 b)
  cooperates : Bool        -- n.º 3 c)

/-- Source: DL 111-D/2017 [decreto] art. 8 (vigor 1900-01-01). Written; duties a)–c) of art. 7 not delegable; minimum content of n.º 3. -/
def art8Valid (m : Mandate) : Bool :=
  m.written && !(m.delegated.any (fun x => x == .a || x == .b || x == .c)) &&
  m.keepsDocs10y && m.providesInfo && m.cooperates

/-- Source: DL 111-D/2017 [decreto] art. 8 n.º 3 a) (vigor 1900-01-01). Mandatary keeps documents 10 years from placing on the market. -/
def art8RetentionEnd (placed : Date) : Date := Law.Civil.GeralObrigacoes.addYears placed 10

theorem art8_no_design_duty (m : Mandate) (h : MfrDuty.a ∈ m.delegated) : art8Valid m = false := by
  have : m.delegated.any (fun x => x == .a || x == .b || x == .c) = true :=
    List.any_eq_true.mpr ⟨.a, h, by decide⟩
  simp [art8Valid, this]

/-! ## Art. 9 — importers -/

structure ImporterCheck where
  conforms : Bool                 -- n.º 1
  reasonToBelieveNonconform : Bool -- n.º 2 c)
  assessmentApplied : Bool        -- a) i)
  techDocDrawn : Bool             -- a) ii), b) i)
  ceMarkAffixed : Bool            -- a) iii)
  instructions : Bool             -- a) iii), b) ii)
  mfrIdentification : Bool        -- a) iv), b) iii): art. 7 i) and j)

/-- Source: DL 111-D/2017 [decreto] art. 9 n.ºs 1 e 2 a)-c) (vigor 1900-01-01). May the importer place it on the market? -/
def art9MayPlace (r : Regime) (c : ImporterCheck) : Bool :=
  c.conforms && !c.reasonToBelieveNonconform &&
  match r with
  | .sep => c.techDocDrawn && c.instructions && c.mfrIdentification
  | _ => c.assessmentApplied && c.techDocDrawn && c.ceMarkAffixed && c.instructions && c.mfrIdentification

/-- Source: DL 111-D/2017 [decreto] art. 9 n.º 2 l) (vigor 1900-01-01). Importer keeps declaration and documentation 10 years. -/
def art9RetentionEnd (placed : Date) : Date := Law.Civil.GeralObrigacoes.addYears placed 10

/-- For SEP equipment the importer does not check CE marking or conformity assessment; for annex I it must. -/
theorem art9_ce_only_annexI (c : ImporterCheck) :
    (art9MayPlace .annexI { c with ceMarkAffixed := false } = false) ∧
    (art9MayPlace .sep { c with ceMarkAffixed := false, assessmentApplied := false } = art9MayPlace .sep c) := by
  cases c; simp [art9MayPlace]

/-! ## Art. 12 — identification of economic operators -/

/-- Source: DL 111-D/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Record kept 10 years from the date
supplied to the operator (a), for its supplier) or the date it supplied (b), for its customer). -/
def art12RetentionEnd (triggerDate : Date) : Date := Law.Civil.GeralObrigacoes.addYears triggerDate 10

/-- Source: DL 111-D/2017 [decreto] art. 12 (vigor 1900-01-01). Must the record still be kept on `today`? -/
def art12MustKeep (triggerDate today : Date) : Bool := decide (today ≤ art12RetentionEnd triggerDate)

/-! ## Art. 16 — European approval of materials -/

/-- Source: DL 111-D/2017 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Existing data must be considered for materials safe before 1999-11-29. -/
def art16MustConsiderExistingData (recognisedSafeSince : Option Date) : Bool :=
  match recognisedSafeSince with
  | some d => decide (d < ⟨1999, 11, 29⟩)
  | none => false

/-- Source: DL 111-D/2017 [decreto] art. 16 n.ºs 4-6 (vigor 1900-01-01). Issue only after communicating
and once the three-month observation period has run (n.º 6 read as referring to n.º 5). -/
def art16MayIssue (communicated : Option Date) (issue : Date) (designatedBody observationsConsidered : Bool) : Bool :=
  designatedBody && observationsConsidered &&
  match communicated with
  | some c => decide (Law.Civil.GeralObrigacoes.addMonths c 3 < issue)
  | none => false

/-- Source: DL 111-D/2017 [decreto] art. 16 n.º 8 (vigor 1900-01-01). Approval must be withdrawn. -/
def art16MustWithdraw (shouldNotHaveIssued coveredByHarmonisedStandard : Bool) : Bool :=
  shouldNotHaveIssued || coveredByHarmonisedStandard

/-- No approval can be issued without the prior communication of n.º 4. -/
theorem art16_needs_communication (i : Date) (b o : Bool) : art16MayIssue none i b o = false := by
  simp [art16MayIssue]

/-! ## Art. 20 — notification -/

/-- Source: DL 111-D/2017 [decreto] art. 20 n.º 5 (vigor 1900-01-01). A body may start after the two weeks
following notification if no objection was raised within them. -/
def art20MayStart (notified today : Date) (objection : Option Date) : Bool :=
  let end_ := Date.addDays notified 14
  decide (end_ < today) &&
  match objection with
  | some o => !(decide (notified ≤ o) && decide (o ≤ end_))
  | none => true

/-- Source: DL 111-D/2017 [decreto] art. 20 n.º 6 (vigor 1900-01-01). IPQ must restrict, suspend or withdraw
when IPAC reports a failure of art. 22 requirements or art. 26 obligations (which measure: by gravity). -/
def art20IPQMustAct (failsArt22 failsArt26 : Bool) : Bool := failsArt22 || failsArt26

/-! ## Art. 25 — application -/

/-- Source: DL 111-D/2017 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Last day for IPQ to ask IPAC (5 days after submission). -/
def art25IPQDeadline (submitted : Date) : Date := Date.addDays submitted 5

/-- Source: DL 111-D/2017 [decreto] art. 25 n.ºs 1-2 (vigor 1900-01-01). Valid channel: Balcão do Empreendedor, or any legal means when it is unavailable. -/
def art25ValidChannel (viaBalcao platformUnavailable otherLegalMeans : Bool) : Bool :=
  viaBalcao || (platformUnavailable && otherLegalMeans)

/-! ## Art. 29 — national safeguard procedure -/

/-- Source: DL 111-D/2017 [decreto] art. 29 n.ºs 1, 3 e 8 (vigor 1900-01-01). Provisional measures are due when,
after an evaluation (sufficient reason to believe risk) found non-compliance, the operator did not take the
corrective measures by the deadline set by the authority. -/
def art29ProvisionalDue (reasonToBelieveRisk nonCompliant : Bool) (deadline : Date) (corrected : Option Date)
    (today : Date) : Bool :=
  reasonToBelieveRisk && nonCompliant && decide (deadline < today) &&
  match corrected with
  | some c => decide (deadline < c)
  | none => true

/-- Source: DL 111-D/2017 [decreto] art. 29 n.º 12 (vigor 1900-01-01). Deemed justified if no objection within three months of receipt. -/
def art29DeemedJustified (received : Date) (objection : Option Date) (today : Date) : Bool :=
  let end_ := Law.Civil.GeralObrigacoes.addMonths received 3
  decide (end_ < today) &&
  match objection with
  | some o => decide (end_ < o)
  | none => true

/-- Correction made in time always prevents provisional measures. -/
theorem art29_timely_correction (r n : Bool) (dl c t : Date) (h : c ≤ dl) :
    art29ProvisionalDue r n dl (some c) t = false := by
  have : ¬ dl < c := fun h' => by
    have h1 : dl.key < c.key := h'
    have h2 : c.key ≤ dl.key := h
    omega
  simp [art29ProvisionalDue, this]

/-! ## Art. 39 — distribution of coimas -/

/-- Source: DL 111-D/2017 [decreto] art. 39 (vigor 1900-01-01). Shares (milli-percent): State 60 %, author of the auto 10 %, ASAE 20 %, IPQ 10 %. -/
def art39Shares : List Rate := [60000, 10000, 20000, 10000]

/-- Source: DL 111-D/2017 [decreto] art. 39 (vigor 1900-01-01). Amount for one beneficiary, rounded down. -/
def art39Share (total : Cents) (r : Rate) : Cents := total * r / 100000

theorem art39_shares_total : art39Shares.foldl (· + ·) 0 = 100000 := by decide

/-- The four rounded shares never exceed the coima and leave less than 4 cents unallocated. -/
theorem art39_rounding (t : Int) :
    art39Share t 60000 + art39Share t 10000 + art39Share t 20000 + art39Share t 10000 ≤ t ∧
    t - (art39Share t 60000 + art39Share t 10000 + art39Share t 20000 + art39Share t 10000) < 4 := by
  show t * 60000 / 100000 + t * 10000 / 100000 + t * 20000 / 100000 + t * 10000 / 100000 ≤ t ∧
    t - (t * 60000 / 100000 + t * 10000 / 100000 + t * 20000 / 100000 + t * 10000 / 100000) < 4
  omega

/-! ## Art. 43 — transitional rule -/

/-- Source: DL 111-D/2017 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Putting into service of equipment conforming to the pre-DL 211/99 rules placed by 2002-05-29. -/
def art43_1 (conformsOldRules : Bool) (placed : Date) : Bool :=
  conformsOldRules && decide (placed ≤ ⟨2002, 5, 29⟩)

/-- Source: DL 111-D/2017 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Making available / putting into service if placed before 2015-06-01. -/
def art43_2 (conformsOldRules : Bool) (placed : Date) : Bool :=
  conformsOldRules && decide (placed < ⟨2015, 6, 1⟩)

/-- Source: DL 111-D/2017 [decreto] art. 43 n.º 3 (vigor 1900-01-01). DL 211/99 certificates and decisions remain valid. -/
def art43_3CertificateValid (issuedUnderDL211_99 : Bool) : Bool := issuedUnderDL211_99

/-- N.º 1 is contained in n.º 2. -/
theorem art43_1_within_2 (c : Bool) (p : Date) : art43_1 c p = true → art43_2 c p = true := by
  simp only [art43_1, art43_2, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨hc, hp⟩
  refine ⟨hc, ?_⟩
  have h1 : p.key ≤ (⟨2002, 5, 29⟩ : Date).key := hp
  show p.key < (⟨2015, 6, 1⟩ : Date).key
  simp only [Date.key] at h1 ⊢; omega

end Law.Acts.DL_111_D_2017.P007
