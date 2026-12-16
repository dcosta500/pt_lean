import Law.Common

/-!
# DLR 6/2015/A — Azores fire-safety regime for buildings (SCIEA), batch 007

Regional adaptation of the national SCIE regime (DL 220/2008). Text: DB consolidated version (vigor 2025-03-25
unless stated).

## Articles formalized
* [decreto] art. 4 (definitions: height of the utilização-tipo with exclusions i–iv, independent buildings,
  efetivo de público, área útil wall-recess discount);
* art. 8 (the twelve utilizações-tipo, exclusive vs mixed use, absorption of ancillary spaces n.º 3 a–c);
* art. 10 (risk locations A–F, grouping of A into B, the C list n.º 3 a–n, D under-3 age);
* art. 11 (B depth ≤ 6 m and its exceptions, C agravado thresholds, D/E at or above exit level);
* art. 13 (category = lowest one whose limits are all met; +50 % efetivo for UT IV without D/E; mixed use = most
  demanding);
* art. 20 (inspection competence, 6/5/4/3-year periods, exemptions, deadline for the first regular inspection);
* art. 22 (pareceres on self-protection: SRPCBA or municipality; filing ≥ 30 days before opening);
* art. 26 (grave / leve classification of the alíneas, coima frames by agent size, size classes by workers);
* art. 27 (accessory sanctions, ≤ 2 years from the final decision);
* art. 29 (split of coima proceeds; compared with DL 220/2008 art. 28);
* art. 36 (entry into force the day after publication; regulations within 90 days);
* [anexo4] art. 3 and [anexo5] art. 2 (drawing scales and 5 m surroundings).

## Modelling choices and readings
* Lengths in centimetres, areas in m², volumes in m³, power in kW, liquids in litres, energy in MJ (all `Nat`).
* Judgment facts ("riscos agravados", "sempre que possível", "mais favorável", "gravidade da infração") are Bool
  inputs. The anexo III tables (risk-category limits) are not in this batch: art. 13 is encoded over an abstract
  limits function (`Limits`), with factors as a list of naturals.
* Art. 4 a) iii (duplex risk locations: "pode ser considerada") is an option of the designer: a Bool input
  selects it.
* Art. 20 n.º 6 a): read as applying only to buildings subject to regular inspections (n.º 4, as limited by
  n.º 5). The literal text of n.º 6 is not limited by n.º 5 ("Excetuam-se do disposto no número anterior");
  `firstInspectionLiteral` encodes it and `first_inspection_readings_differ` shows the cases where they part
  (exempt buildings without vistoria). Noted, not claimed as a finding: "primeira inspeção regular"
  presupposes regular inspections.
* Art. 22 n.º 3: "até 30 dias antes" read as filing at least 30 days before opening (`toDays`).
* Art. 27 n.º 2: duration counted in months (≤ 24).
* Art. 36: publication date 2015-03-05 (DB header); the 90 days are counted as calendar days from entry into force.
* Coimas: euros as `Cents`. Art. 26 n.º 3 frames transcribed; n.º 4 classes pessoas coletivas by workers.
  Whether an individual employer is a "pessoa singular" or an "empresa" is left to the RJCE (not in the DB).

## Notes (not findings)
* Art. 4 e) and h) cross-refer art. 12 n.º 5 and n.º 4: checked against art. 12, both correct.
* Art. 8 n.º 3 a) i) and ii) partition UT III–XII exactly (`absorptionClass_partition`); UT I and II spaces are
  never absorbed under n.º 3 (`no_absorption_in_I_II`).
* Art. 10 A and B are complementary on the head-count tests once the two qualitative conditions hold
  (`riskA_xor_riskB`).
* Art. 10 n.º 3 vs art. 11 n.º 3: every C agravado threshold is above the matching C threshold
  (`aggravated_thresholds_above_C`).
* Art. 20 n.º 5: in the 1st category only UT IV and V have regular inspections (`cat1_inspected_only_IV_V`);
  first inspection without vistoria (1 year) is never later than with vistoria (`first_inspection_no_vistoria_sooner`).
* Art. 26 n.º 3: frames rise with agent size; leve and grave frames touch (max leve = min grave) for small,
  medium and large firms and are separated for natural persons and micro firms (`leve_grave_touch`).
  A small firm's leve maximum (4 000 €) exceeds a micro firm's grave maximum (3 000 €).
* Art. 29 = DL 220/2008 art. 28 with the Região replacing the Estado; both sums are 100 %
  (`proceeds_sum_100`, `proceeds_same_as_national`).
* Annex IV art. 3 and annex V art. 2 n.º 2 require identical drawings (`annex_drawings_identical`).

## Findings
None.

## Left out
Art. 4 b), d), f), g), i), k), m)–p), r)–t) (pure verbal definitions with nothing to compute beyond the
encoded ones); art. 10 n.º 4–6 enumerations (kept as the D/E/F labels); art. 13 n.º 4 (per-building
assignment, encoded only as a comment); art. 22 n.º 1 (list of measure types); art. 26 n.º 5–9 (RJCE
references); annex V art. 2 n.º 1 (list of written sections).
-/

namespace Law.Acts.DLR_6_2015_A.P007

open Law

/-! ## Art. 4 — definitions -/

/-- Kind of floor relevant to art. 4 a). -/
inductive FloorUse
  | occupied        -- ordinary occupation by the UT
  | technicalOnly   -- i) installations needing people only for maintenance (only relevant if top covered floor)
  | storageEpisodic -- ii) arrecadações with only episodic visits
  deriving DecidableEq, Repr

structure Floor where
  /-- level of the floor above the reference plane, in cm (floors above ground only) -/
  level : Nat
  use : FloorUse
  isTopCovered : Bool
  deriving Repr

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). a) i–ii: does the floor count for the height? -/
def floorCounts (f : Floor) : Bool :=
  match f.use with
  | .occupied => true
  | .technicalOnly => !f.isTopCovered
  | .storageEpisodic => false

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). a) height of the UT in cm: level of the highest
counted floor above the reference plane; iii) duplex option replaces it by the entrance level. -/
def utHeight (floors : List Floor) (duplexOption : Bool) (duplexEntryLevel : Nat) : Nat :=
  if duplexOption then duplexEntryLevel
  else (floors.filter floorCounts).foldl (fun m f => max m f.level) 0

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). a) iv: bodies of different heights; dependent
bodies take the height of the tallest body, independent bodies keep their own. -/
def bodyHeight (own tallest : Nat) (independent : Bool) : Nat :=
  if independent then own else max own tallest

theorem bodyHeight_ge_own (o t : Nat) (i : Bool) : o ≤ bodyHeight o t i := by
  unfold bodyHeight; split <;> omega

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). j) independent buildings / parts. -/
def independentBuildings (ownStructure commonStructure : Bool) (interiorComm viaFireLobbyOnly fireSeparationOK
    partDependsForEvacuation : Bool) : Bool :=
  let commOK := !interiorComm || viaFireLobbyOnly
  (ownStructure && commOK && fireSeparationOK) ||
  (commonStructure && commOK && fireSeparationOK && !partDependsForEvacuation)

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). l) efetivo de público = efetivo minus staff. -/
def efetivoPublico (efetivo staff : Nat) : Nat := efetivo - staff

/-- Source: DLR 6/2015/A [decreto] art. 4 (vigor 2025-03-25). c) wall recesses (encalços) up to 30 cm are
discounted from the área útil. -/
def encalcoDiscounted (depthCm : Nat) : Bool := depthCm ≤ 30

/-! ## Art. 8 — utilizações-tipo -/

inductive UT | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

def allUT : List UT := [.I, .II, .III, .IV, .V, .VI, .VII, .VIII, .IX, .X, .XI, .XII]

/-- Source: DLR 6/2015/A [decreto] art. 8 n.º 2 (vigor 2025-03-25). Exclusive (one UT) vs mixed use. -/
def exclusiveUse (uts : List UT) : Bool := uts.eraseDups.length == 1

/-- Source: DLR 6/2015/A [decreto] art. 8 n.º 3 a) (vigor 2025-03-25). Area cap (percent) for ancillary
administrative/archive/storage spaces; `none` for hosts not covered (UT I, II). -/
def absorptionCapPct : UT → Option Nat
  | .III | .IV | .V | .VI | .VII | .IX | .XI => some 10
  | .VIII | .X | .XII => some 20
  | .I | .II => none

theorem absorptionClass_partition :
    ∀ u ∈ allUT, (u ≠ .I ∧ u ≠ .II) ↔ (absorptionCapPct u = some 10 ∨ absorptionCapPct u = some 20) := by
  decide

theorem no_absorption_in_I_II : absorptionCapPct .I = none ∧ absorptionCapPct .II = none := by decide

inductive AncillaryKind
  | adminArchiveStorage  -- a)
  | meetingTrainingSportRestaurant -- b)
  | shopWorkshopLibraryExhibitionMedical -- c)
  deriving DecidableEq, Repr

structure Ancillary where
  kind : AncillaryKind
  managedByOperator : Bool
  normallyNotPublic : Bool
  grossArea : Nat      -- m²
  hostGrossArea : Nat  -- m², gross area of the host UT
  usefulArea : Nat     -- m²
  efetivo : Nat
  outdoor : Bool

/-- Source: DLR 6/2015/A [decreto] art. 8 n.º 3 (vigor 2025-03-25). The space is governed only by the host UT's
rules (absorbed) — host must be UT III–XII. -/
def absorbed (host : UT) (s : Ancillary) : Bool :=
  match absorptionCapPct host with
  | none => false
  | some pct =>
    s.managedByOperator &&
    match s.kind with
    | .adminArchiveStorage => s.normallyNotPublic && decide (100 * s.grossArea ≤ pct * s.hostGrossArea)
    | .meetingTrainingSportRestaurant => decide (s.efetivo ≤ (if s.outdoor then 1000 else 200))
    | .shopWorkshopLibraryExhibitionMedical => decide (s.usefulArea ≤ 200)

theorem no_absorption_host_I_II (s : Ancillary) : absorbed .I s = false ∧ absorbed .II s = false := by
  simp [absorbed, absorptionCapPct]

/-! ## Art. 10 — risk locations -/

inductive RiskLoc | A | B | C | D | E | F deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [decreto] art. 10 n.º 1 a) (vigor 2025-03-25). Local de risco A. -/
def riskA (efetivo publico : Nat) (over90Unlimited noAggravated : Bool) : Bool :=
  decide (efetivo ≤ 100) && decide (publico ≤ 50) && over90Unlimited && noAggravated

/-- Source: DLR 6/2015/A [decreto] art. 10 n.º 1 b) (vigor 2025-03-25). Local de risco B. -/
def riskB (accessible : Bool) (efetivo publico : Nat) (over90Unlimited noAggravated : Bool) : Bool :=
  accessible && (decide (100 < efetivo) || decide (50 < publico)) && over90Unlimited && noAggravated

theorem riskA_xor_riskB (e p : Nat) :
    riskA e p true true = !riskB true e p true true := by
  unfold riskA riskB
  by_cases h1 : e ≤ 100 <;> by_cases h2 : p ≤ 50 <;> simp [h1, h2] <;> omega

/-- Source: DLR 6/2015/A [decreto] art. 10 n.º 2 (vigor 2025-03-25). A group of A locations in one fire
compartment whose total head-count exceeds the B limits is a B location. -/
def groupIsB (efetivos publicos : List Nat) : Bool :=
  decide (100 < efetivos.foldl (· + ·) 0) || decide (50 < publicos.foldl (· + ·) 0)

/-- Inputs for the C list of art. 10 n.º 3. -/
structure CInputs where
  workshop : Bool
  carpentry : Bool
  openFlameNearFlammables : Bool
  flammableLiquidL : Nat
  kitchenKW : Nat
  insideDwelling : Bool
  solidFuelCooking : Bool
  laundryKW : Nat
  coldKW : Nat
  storageVolumeM3 : Nat
  reprographyM2 : Nat
  wasteCapacityM3 : Nat
  technicalKW : Nat
  flammablePainting : Bool
  incinerator : Bool
  coveredParkingM2 : Nat
  individualParking : Bool
  buildingUT : UT
  modifiedFireLoadMJ : Nat
  easilyFlammable : Bool
  explosionRisk : Bool

/-- Source: DLR 6/2015/A [decreto] art. 10 n.º 3 (vigor 2025-03-25). The enumerated C locations a)–n)
("designadamente": other C locations by the general clause of n.º 1 c) are an extra input). -/
def riskC (c : CInputs) (otherCByGeneralClause : Bool) : Bool :=
  (c.workshop && (c.carpentry || c.openFlameNearFlammables)) ||
  decide (10 < c.flammableLiquidL) ||
  (decide (20 < c.kitchenKW) && !c.insideDwelling) ||
  c.solidFuelCooking ||
  decide (20 < c.laundryKW) ||
  decide (70 < c.coldKW) ||
  decide (100 < c.storageVolumeM3) ||
  decide (50 < c.reprographyM2) ||
  decide (10 < c.wasteCapacityM3) ||
  decide (70 < c.technicalKW) ||
  c.flammablePainting || c.incinerator ||
  (decide (50 ≤ c.coveredParkingM2) && decide (c.coveredParkingM2 ≤ 200) && !c.individualParking &&
    c.buildingUT == .I) ||
  (decide (10000 < c.modifiedFireLoadMJ) && c.easilyFlammable) || c.explosionRisk ||
  otherCByGeneralClause

/-- Source: DLR 6/2015/A [decreto] art. 10 n.º 1 d) (vigor 2025-03-25). Child age threshold for D: ≤ 3 years. -/
def childForD (ageYears : Nat) : Bool := ageYears ≤ 3

/-! ## Art. 11 — restrictions -/

/-- Source: DLR 6/2015/A [decreto] art. 11 n.º 1–2 (vigor 2025-03-25). Depth (cm) of a public B location below the
exits; exceptions: amphitheatre (weighted mean of exits supplied as `depthCm`) and UT VIII boarding platforms. -/
def bDepthOK (depthCm : Nat) (boardingPlatformVIII : Bool) : Bool :=
  boardingPlatformVIII || decide (depthCm ≤ 600)

/-- Source: DLR 6/2015/A [decreto] art. 11 n.º 2 a) (vigor 2025-03-25). Weighted mean exit level (cm) of an
amphitheatre, weights = passage units of each exit. `none` if no units. -/
def amphitheatreExitLevel (exits : List (Nat × Nat)) : Option Nat :=
  let w := (exits.map Prod.snd).foldl (· + ·) 0
  if w = 0 then none else some ((exits.map (fun e => e.1 * e.2)).foldl (· + ·) 0 / w)

structure AggInputs where
  volumeM3 : Nat
  modifiedFireLoadMJ : Nat
  electricKW : Nat
  gasKW : Nat
  flammableLiquidL : Nat

/-- Source: DLR 6/2015/A [decreto] art. 11 n.º 3 (vigor 2025-03-25). A C location is C agravado. -/
def cAggravated (isC : Bool) (a : AggInputs) : Bool :=
  isC && (decide (600 < a.volumeM3) || decide (20000 < a.modifiedFireLoadMJ) || decide (250 < a.electricKW) ||
    decide (70 < a.gasKW) || decide (100 < a.flammableLiquidL))

theorem aggravated_requires_C (a : AggInputs) : cAggravated false a = false := by simp [cAggravated]

/-- The C agravado thresholds (art. 11 n.º 3) dominate the corresponding C thresholds (art. 10 n.º 3 b, g, n). -/
theorem aggravated_thresholds_above_C (v l f : Nat) :
    (600 < v → 100 < v) ∧ (100 < l → 10 < l) ∧ (20000 < f → 10000 < f) := by omega

/-- Source: DLR 6/2015/A [decreto] art. 11 n.º 4 (vigor 2025-03-25). D and E locations at or above the exit
floor (levels in cm, signed). -/
def deLevelOK (locLevel exitLevel : Int) : Bool := decide (exitLevel ≤ locLevel)

/-! ## Art. 13 — risk category -/

/-- `lim c` = list of maximum values of each risk factor for category `c ∈ {1,2,3}`
(4th category has no ceiling). Taken from anexo III (not in this batch). -/
abbrev Limits := Nat → List Nat

def fits (lim : Limits) (c : Nat) (fs : List Nat) : Bool :=
  (List.zip fs (lim c)).all (fun p => decide (p.1 ≤ p.2))

/-- Source: DLR 6/2015/A [decreto] art. 13 n.º 1–2 (vigor 2025-03-25). Category = lowest category whose limits
are all met; exceeding one value pushes to the next. -/
def category (lim : Limits) (fs : List Nat) : Nat :=
  if fits lim 1 fs then 1 else if fits lim 2 fs then 2 else if fits lim 3 fs then 3 else 4

theorem category_range (lim : Limits) (fs : List Nat) : 1 ≤ category lim fs ∧ category lim fs ≤ 4 := by
  unfold category; split <;> (try split) <;> (try split) <;> omega

/-- n.º 2: if the factors exceed a limit of category `c` (do not fit), the category is above `c`. -/
theorem exceed_pushes_up (lim : Limits) (fs : List Nat) (c : Nat) (hc : 1 ≤ c ∧ c ≤ 3)
    (h : fits lim c fs = false) : c ≠ category lim fs := by
  intro he
  unfold category at he
  split at he
  · subst he; simp_all
  · split at he
    · subst he; simp_all
    · split at he
      · subst he; simp_all
      · omega

/-- Source: DLR 6/2015/A [decreto] art. 13 n.º 3 (vigor 2025-03-25). For UT IV without D or E locations, the
maximum efetivo of the 2nd and 3rd categories may rise by 50 %. `effIdx` = position of efetivo in the list. -/
def limitsUTIV (lim : Limits) (effIdx : Nat) (hasDorE : Bool) : Limits := fun c =>
  if !hasDorE && (c == 2 || c == 3) then
    (lim c).modify effIdx (fun x => x + x / 2)
  else lim c

/-- Source: DLR 6/2015/A [decreto] art. 13 n.º 5 (vigor 2025-03-25). Mixed use: common spaces take the most
demanding (highest) category among the UTs. -/
def mixedCommonCategory (cats : List Nat) : Nat := cats.foldl max 0

theorem mixed_ge_each (cats : List Nat) : ∀ c ∈ cats, c ≤ mixedCommonCategory cats := by
  unfold mixedCommonCategory
  suffices h : ∀ (acc : Nat) (l : List Nat), acc ≤ l.foldl max acc ∧ ∀ c ∈ l, c ≤ l.foldl max acc by
    exact (h 0 cats).2
  intro acc l
  induction l generalizing acc with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl_cons, List.mem_cons]
    have := ih (max acc x)
    refine ⟨by omega, ?_⟩
    intro c hc
    rcases hc with rfl | hc
    · omega
    · exact this.2 c hc

/-! ## Art. 20 — inspections -/

inductive Inspector | SRPCBA | municipality deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [decreto] art. 20 n.º 1–2 (vigor 2025-03-25). Competent inspector. -/
def inspector (cat : Nat) : Inspector := if cat = 1 then .municipality else .SRPCBA

/-- Source: DLR 6/2015/A [decreto] art. 20 n.º 4 (vigor 2025-03-25). Maximum period (years) between regular
inspections, by risk category. -/
def inspectionPeriod (cat : Nat) : Nat :=
  match cat with
  | 1 => 6 | 2 => 5 | 3 => 4 | _ => 3

/-- Source: DLR 6/2015/A [decreto] art. 20 n.º 5 (vigor 2025-03-25). Subject to regular inspections? -/
def regularInspectionsApply (u : UT) (cat : Nat) (exclusive : Bool) : Bool :=
  if cat = 1 then u == .IV || u == .V
  else if cat = 2 then !(u == .I && exclusive)
  else true

theorem cat1_inspected_only_IV_V (u : UT) (e : Bool) :
    regularInspectionsApply u 1 e = true ↔ (u = .IV ∨ u = .V) := by
  cases u <;> simp [regularInspectionsApply]

/-- Source: DLR 6/2015/A [decreto] art. 20 n.º 6 (vigor 2025-03-25). Deadline (years from entry into
operation) to request the first regular inspection: 1 year without vistoria (art. 19 n.º 2–3), the n.º 4 period
with one. `none` when no regular inspections apply (reading adopted). -/
def firstInspectionDeadline (u : UT) (cat : Nat) (exclusive vistoria : Bool) : Option Nat :=
  if regularInspectionsApply u cat exclusive then
    some (if vistoria then inspectionPeriod cat else 1)
  else none

/-- Literal reading: n.º 6 a) is not limited by n.º 5. -/
def firstInspectionLiteral (u : UT) (cat : Nat) (exclusive vistoria : Bool) : Option Nat :=
  if vistoria then
    (if regularInspectionsApply u cat exclusive then some (inspectionPeriod cat) else none)
  else some 1

theorem first_inspection_readings_differ (u : UT) (cat : Nat) (e v : Bool) :
    firstInspectionDeadline u cat e v ≠ firstInspectionLiteral u cat e v ↔
      (v = false ∧ regularInspectionsApply u cat e = false) := by
  unfold firstInspectionDeadline firstInspectionLiteral
  cases v <;> cases regularInspectionsApply u cat e <;> simp

theorem first_inspection_no_vistoria_sooner (u : UT) (cat : Nat) (e : Bool) (a b : Nat)
    (ha : firstInspectionDeadline u cat e false = some a)
    (hb : firstInspectionDeadline u cat e true = some b) : a ≤ b := by
  unfold firstInspectionDeadline at ha hb
  split at ha
  · simp at ha hb; subst ha; rw [← hb.2]; unfold inspectionPeriod; split <;> omega
  · simp at ha

/-- Inspection request overdue (grounds art. 26 n.º 1 hh): years since the last inspection (or since entry into
operation for the first) exceed the applicable deadline. -/
def inspectionRequestOverdue (deadline : Option Nat) (yearsElapsed : Nat) : Bool :=
  match deadline with
  | some d => decide (d < yearsElapsed)
  | none => false

/-! ## Art. 22 — self-protection measures -/

/-- Source: DLR 6/2015/A [decreto] art. 22 n.º 2–3 (vigor 2025-03-25). Entity that gives the mandatory parecer
and receives the file. -/
def selfProtectionAuthority (cat : Nat) : Inspector := if cat = 1 then .municipality else .SRPCBA

/-- Source: DLR 6/2015/A [decreto] art. 22 n.º 3 (vigor 2025-03-25). For new works, alteration, enlargement or
change of use, the file is filed at least 30 days before entry into operation. -/
def selfProtectionFiledInTime (worksCase : Bool) (filed opening : Date) : Bool :=
  !worksCase || decide (filed.toDays + 30 ≤ opening.toDays)

/-! ## Art. 26 — coimas -/

inductive Grav | leve | grave deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [decreto] art. 26 n.º 1–2 (vigor 2025-03-25). Gravity of each alínea; revoked
alíneas (n.º 1 m, n, w, dd) and unknown labels give `none`. -/
def offenceGravity (n : Nat) (al : String) : Option Grav :=
  let grave := ["a","b","c","d","e","f","g","h","i","j","k","l","o","p","q","r","s","t","u","v","x","y","z",
    "aa","bb","cc","ee","ff","gg","hh","ii","jj","kk","ll","mm","nn","oo","pp"]
  let leve := ["a","b","c","d","e","f"]
  if n = 1 ∧ al ∈ grave then some .grave
  else if n = 2 ∧ al ∈ leve then some .leve
  else none

theorem revoked_alineas_none :
    offenceGravity 1 "m" = none ∧ offenceGravity 1 "n" = none ∧ offenceGravity 1 "w" = none ∧
    offenceGravity 1 "dd" = none := by decide

inductive Agent | singular | micro | small | medium | large deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [decreto] art. 26 n.º 4 (vigor 2025-03-25). Size class of a pessoa coletiva by workers. -/
def sizeClass (workers : Nat) : Agent :=
  if workers < 10 then .micro
  else if workers ≤ 49 then .small
  else if workers ≤ 249 then .medium
  else .large

/-- Source: DLR 6/2015/A [decreto] art. 26 n.º 3 (vigor 2025-03-25). Coima frame (min, max) in cents. -/
def coimaFrame : Grav → Agent → Cents × Cents
  | .leve, .singular => (15000, 50000)
  | .leve, .micro => (25000, 150000)
  | .leve, .small => (60000, 400000)
  | .leve, .medium => (125000, 800000)
  | .leve, .large => (150000, 1200000)
  | .grave, .singular => (65000, 150000)
  | .grave, .micro => (170000, 300000)
  | .grave, .small => (400000, 800000)
  | .grave, .medium => (800000, 1600000)
  | .grave, .large => (1200000, 2400000)

def Agent.rank : Agent → Nat
  | .singular => 0 | .micro => 1 | .small => 2 | .medium => 3 | .large => 4

def allAgents : List Agent := [.singular, .micro, .small, .medium, .large]

theorem frames_wellformed : ∀ g ∈ [Grav.leve, .grave], ∀ a ∈ allAgents,
    (coimaFrame g a).1 < (coimaFrame g a).2 := by decide

theorem frames_rise_with_size : ∀ g ∈ [Grav.leve, .grave], ∀ a ∈ allAgents, ∀ b ∈ allAgents,
    a.rank < b.rank → (coimaFrame g a).1 < (coimaFrame g b).1 ∧ (coimaFrame g a).2 < (coimaFrame g b).2 := by
  decide

theorem leve_grave_touch :
    (coimaFrame .leve .singular).2 < (coimaFrame .grave .singular).1 ∧
    (coimaFrame .leve .micro).2 < (coimaFrame .grave .micro).1 ∧
    (coimaFrame .leve .small).2 = (coimaFrame .grave .small).1 ∧
    (coimaFrame .leve .medium).2 = (coimaFrame .grave .medium).1 ∧
    (coimaFrame .leve .large).2 = (coimaFrame .grave .large).1 := by decide

theorem small_leve_above_micro_grave :
    (coimaFrame .grave .micro).2 < (coimaFrame .leve .small).2 := by decide

theorem sizeClass_partition (w : Nat) :
    (sizeClass w = .micro ↔ w < 10) ∧ (sizeClass w = .small ↔ 10 ≤ w ∧ w ≤ 49) ∧
    (sizeClass w = .medium ↔ 50 ≤ w ∧ w ≤ 249) ∧ (sizeClass w = .large ↔ 250 ≤ w) := by
  unfold sizeClass
  by_cases h1 : w < 10 <;> by_cases h2 : w ≤ 49 <;> by_cases h3 : w ≤ 249 <;> simp [h1, h2, h3] <;> omega

/-- Coima admissible for an offence (n.º 1–4). -/
def coimaAllowed (n : Nat) (al : String) (a : Agent) (c : Cents) : Bool :=
  match offenceGravity n al with
  | some g => decide ((coimaFrame g a).1 ≤ c ∧ c ≤ (coimaFrame g a).2)
  | none => false

/-- Failing to request a regular inspection (art. 20) is a grave offence (art. 26 n.º 1 hh). -/
theorem late_inspection_is_grave : offenceGravity 1 "hh" = some .grave := by decide

/-- Missing the art. 22 n.º 2–3 filing is a grave offence (art. 26 n.º 1 ll). -/
theorem late_selfprotection_is_grave : offenceGravity 1 "ll" = some .grave := by decide

/-! ## Art. 27 — accessory sanctions -/

/-- Source: DLR 6/2015/A [decreto] art. 27 (vigor 2025-03-25). Accessory sanction admissible: one of the four
kinds a)–d), imposed with a coima, lasting at most two years (24 months) from the final decision. -/
def accessoryAllowed (withCoima : Bool) (months : Nat) : Bool := withCoima && decide (months ≤ 24)

/-! ## Art. 29 — proceeds of coimas -/

/-- Share in milli-percent: (inspecting entity, SRPCBA, municipality, Região). -/
structure Split where
  inspecting : Rate
  srpcba : Rate
  municipality : Rate
  region : Rate
  deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [decreto] art. 29 (vigor 2025-03-25). Split of coima proceeds by risk category. -/
def proceedsSplit (cat : Nat) : Split :=
  if cat = 1 then ⟨10000, 0, 90000, 0⟩ else ⟨10000, 30000, 0, 60000⟩

/-- Source: DL 220/2008 [decreto] art. 28 (vigor 2019-10-23). National split: (inspecting, ANEPC, municipality,
Estado). -/
def nationalSplit (cat : Nat) : Split :=
  if cat = 1 then ⟨10000, 0, 90000, 0⟩ else ⟨10000, 30000, 0, 60000⟩

theorem proceeds_sum_100 (cat : Nat) :
    let s := proceedsSplit cat; s.inspecting + s.srpcba + s.municipality + s.region = 100000 := by
  unfold proceedsSplit; split <;> rfl

theorem proceeds_same_as_national (cat : Nat) : proceedsSplit cat = nationalSplit cat := rfl

/-! ## Art. 36 — entry into force -/

/-- Source: DLR 6/2015/A [decreto] art. 36 n.º 1 (vigor 1900-01-01). Publication 2015-03-05; entry into force the
following day. -/
def entryIntoForce : Date := Date.addDays ⟨2015, 3, 5⟩ 1

/-- Source: DLR 6/2015/A [decreto] art. 36 n.º 2 (vigor 1900-01-01). Regulations due within 90 days of entry into
force. -/
def regulationDeadline : Date := Date.addDays entryIntoForce 90

theorem entry_and_deadline : entryIntoForce = ⟨2015, 3, 6⟩ ∧ regulationDeadline = ⟨2015, 6, 4⟩ := by
  decide +kernel

/-! ## Annexes IV and V — drawings -/

inductive Drawing | location | sections | siting | floorPlans deriving DecidableEq, Repr

/-- Source: DLR 6/2015/A [anexo4] art. 3 (vigor 1900-01-01). Allowed scale denominators of the SCIEA project
drawings; sections show surroundings up to 5 m. -/
def projectScales : Drawing → List Nat
  | .location => [2000, 5000]
  | .sections => [100, 200]
  | .siting => [200, 500]
  | .floorPlans => [100, 200]

/-- Source: DLR 6/2015/A [anexo5] art. 2 n.º 2 (vigor 2025-03-25). Allowed scale denominators of the drawings
annexed to fichas de segurança; sections show surroundings up to 5 m. -/
def fichaScales : Drawing → List Nat
  | .location => [2000, 5000]
  | .sections => [100, 200]
  | .siting => [200, 500]
  | .floorPlans => [100, 200]

/-- Surroundings shown in sections (m): 5 in both annexes. -/
def projectSurroundingsM : Nat := 5
def fichaSurroundingsM : Nat := 5

theorem annex_drawings_identical (d : Drawing) :
    projectScales d = fichaScales d ∧ projectSurroundingsM = fichaSurroundingsM := by
  cases d <;> decide

def scaleAllowed (d : Drawing) (denom : Nat) : Bool := (projectScales d).contains denom

end Law.Acts.DLR_6_2015_A.P007
