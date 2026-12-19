import Law.Common

/-!
# DLR 18/2003/A — Azores road statute: cross-sections, use of the road zone, servitudes, coimas (batch 007)

## Articles formalized ([corpo])
21-A (minimum cross-section of regional roads: vias rápidas, expresso, regulares; junctions; parallel paths),
21-B (municipal roads and caminhos municipais), 21-C (rural/forest and agricultural paths),
39 (traffic census at most every five years), 41 (uses of the road zone subject to authorisation; 6-month notice
for underground works; 5 m clearance for overhead crossings), 42 (private accesses: authorisation, 100 m / 50 m
from intersections, reduction inside localities), 45 (coercive execution of the testada works, instalments
capped at two years, coercive collection), 48-C (exceptions to the regional servitude), 48-E and 48-I (free
cession of a strip up to 4 m for sidewalk and parking; paving by the entity for at most four lots; exemptions),
48-H (works admitted in the municipal servitude; 3 m / 2 m distances, single 6 m extension, 1 m separator for
fuel stations), 48-J (fences along municipal roads: 1,20 m rule and its exceptions; no cutting objects below 4 m;
1 m from the slope), 61 (contra-ordenações; coima EUR 100–2000 for natural persons, up to EUR 4000 for legal
persons; negligence and attempt punishable), 62 (destination of the coima proceeds via art. 57; RGCO subsidiary).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* DLR 18/2003/A art. 57: destination of revenue (Fundo Regional dos Transportes / municipalities / Region) —
  applied to coimas by art. 62 n.º 1.
* DLR 18/2003/A art. 44: the testada duties whose breach triggers art. 45 (kept as an input flag).
* DLR 18/2003/A arts. 48-B n.º 1 a)–d), h) and 48-F a), b): the construction types that trigger the cession
  of arts. 48-E / 48-I (encoded as enumerations); art. 48-B n.º 1 f): 4 m minimum for simple constructions
  along regional roads (used in a comparison theorem).
* DL 433/1982 (RGCO) art. 17: default coima bounds (EUR 3,74–3740,98 natural persons; EUR 44891,81 legal
  persons) and n.º 4 halving of the maximum for negligence when the special law does not distinguish.

## Modelling choices and readings
* Lengths in centimetres (`Nat`). Money in cents. Dates use `Law.Date`; "n anos" is computed by adding n to the
  year (same day/month; 29 February not adjusted).
* Judgment-laden conditions ("sempre que possível", "circunstâncias excepcionais", "visibilidade reduzida",
  "razões de interesse arquitectónico", "inconveniente para a via", "situação económica o justifique") are
  `Bool` inputs.
* Art. 21-A n.º 1 b) iii)/iv): "cada berma ≥ 1 m" and "berma do lado esquerdo ≥ 0,50 m, no caso de ser adoptado
  separador central". Default reading: iv) is a special rule lowering the left shoulder to 0,50 m when there is a
  separator (otherwise iv) would have no effect). The cumulative reading is also encoded; the two differ exactly
  for a left shoulder in [50, 100) cm with a separator (`expresso_readings_differ`).
* Art. 48-C n.º 1 a) "até 1 m do limite da zona da via" is read as "no closer than 1 m to the limit"
  (distance ≥ 100 cm); the opposite reading (within 1 m) is not encoded.
* Art. 61 n.º 2 states no minimum for legal persons; default reading: the EUR 100 minimum is shared
  (`collectiveMinShared := true`); the alternative (no special minimum) is a parameter.
* Art. 61 does not distinguish dolo and negligence in the maximum, so via art. 62 n.º 2 the RGCO art. 17 n.º 4
  halving applies: EUR 1000 / EUR 2000 for negligence.
* Art. 42 n.º 2 is an open list ("nomeadamente"): an `otherSpecialPrecaution` flag covers unlisted places.

## Findings
none.

## Notes (not findings)
* Art. 21-C n.º 1 announces "redes agrícola e rural/florestal" but its items are only rural/forest paths; n.º 2
  then gives the agricultural network values (2,50 m / 0,50 m), identical to caminhos rurais (`agricola_eq_rural`).
* Art. 61 coima frames sit inside the RGCO art. 17 defaults (`coima_within_rgco`); the negligent maximum for a
  legal person equals the doloso maximum for a natural person (`negligent_collective_eq_doloso_singular`).
* Art. 62 n.º 1 sends coimas to art. 57, which speaks of "taxas"; read as a destination rule for coimas.
* Art. 48-H n.º 1 c) admits simple constructions at 3 m from the platform along municipal roads, while art. 48-B
  n.º 1 f) bars them under 4 m along regional roads (`municipal_simple_construction_closer`) — a deliberate
  difference between networks, not a conflict.
* Art. 48-J n.º 2 (no cutting objects below 4 m) means a non-openwork fence within the 1,20 m base rule can
  never carry cutting objects (`base_fence_no_cutting`).
* Arts. 48-E/48-I n.º 4 speak of "construções e loteamentos com um número de lotes ≤ 4"; a single construction
  is counted as one lot.
-/

namespace Law.Acts.DLR_18_2003_A.P007

open Law

/-! ## Arts. 21-A, 21-B, 21-C — minimum cross-sections (centimetres) -/

/-- Classes of regional road (art. 21-A n.º 1). -/
inductive RegionalClass | rapida | expresso | regular
  deriving DecidableEq, Repr

/-- Regular regional roads are ERP (principal) or ERS (secondary). -/
inductive RegularKind | erp | ers
  deriving DecidableEq, Repr

/-- Measured cross-section of a road. Optional elements are `none` when not adopted. -/
structure Profile where
  lane : Nat
  slowLane : Option Nat := none
  leftShoulder : Nat
  rightShoulder : Nat
  separator : Option Nat := none
  deriving Repr

/-- Source: DLR 18/2003/A [corpo] art. 21-A n.º 1 c) i) (vigor 2008-08-13). Minimum lane width of a via regular: 3,50 m (ERP) or 3 m (ERS). -/
def regularLaneMin : RegularKind → Nat
  | .erp => 350
  | .ers => 300

/-- Optional slow lane, when adopted, at least 3,25 m (art. 21-A n.º 1 a)–c) ii)). -/
def slowLaneOk (p : Profile) : Bool :=
  match p.slowLane with
  | none => true
  | some w => decide (325 ≤ w)

/-- Source: DLR 18/2003/A [corpo] art. 21-A n.º 1 a)–c) (vigor 2008-08-13). Minimum cross-section of regional roads; via expresso under the special reading of iv) (left shoulder 0,50 m when a separator is adopted). -/
def regionalProfileOk (c : RegionalClass) (k : RegularKind) (p : Profile) : Bool :=
  match c with
  | .rapida =>
      decide (350 ≤ p.lane) && slowLaneOk p && decide (50 ≤ p.leftShoulder) &&
      decide (200 ≤ p.rightShoulder) &&
      (match p.separator with | some s => decide (60 ≤ s) | none => false)
  | .expresso =>
      decide (350 ≤ p.lane) && slowLaneOk p && decide (100 ≤ p.rightShoulder) &&
      (match p.separator with
       | some s => decide (60 ≤ s) && decide (50 ≤ p.leftShoulder)
       | none => decide (100 ≤ p.leftShoulder))
  | .regular =>
      decide (regularLaneMin k ≤ p.lane) && slowLaneOk p &&
      decide (50 ≤ p.leftShoulder) && decide (50 ≤ p.rightShoulder)

/-- Source: DLR 18/2003/A [corpo] art. 21-A n.º 1 b) iii)–v) (vigor 2008-08-13). Via expresso, cumulative reading: each shoulder ≥ 1 m always, iv) adds nothing. -/
def expressoCumulativeOk (p : Profile) : Bool :=
  decide (350 ≤ p.lane) && slowLaneOk p && decide (100 ≤ p.rightShoulder) &&
  decide (100 ≤ p.leftShoulder) &&
  (match p.separator with | some s => decide (60 ≤ s) && decide (50 ≤ p.leftShoulder) | none => true)

/-- Source: DLR 18/2003/A [corpo] art. 21-A n.º 2 (vigor 2008-08-13). At junctions: lane ≥ 4 m, each shoulder ≥ 1 m. -/
def junctionOk (lane leftShoulder rightShoulder : Nat) : Bool :=
  decide (400 ≤ lane) && decide (100 ≤ leftShoulder) && decide (100 ≤ rightShoulder)

/-- Source: DLR 18/2003/A [corpo] art. 21-A n.º 3 e 4 (vigor 2008-08-13). Parallel paths only along vias rápidas/expresso; must allow vehicles to cross and have a carriageway ≥ 4 m. -/
def parallelPathOk (c : RegionalClass) (allowsCrossing : Bool) (carriageway : Nat) : Bool :=
  (c != .regular) && allowsCrossing && decide (400 ≤ carriageway)

/-- Municipal, rural/forest and agricultural road classes (arts. 21-B, 21-C). -/
inductive LocalClass
  | estradaMunicipal | caminhoMunicipal
  | caminhoRural | florestalPrincipal | florestalSecundario | estradaoFlorestal
  | agricola
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 21-B a) i), b) i) (vigor 2008-08-13); art. 21-C n.º 1 a)–d) i), n.º 2 a) (vigor 2008-08-13). Minimum lane width of local roads. -/
def localLaneMin : LocalClass → Nat
  | .estradaMunicipal => 300
  | .caminhoMunicipal => 250
  | .caminhoRural => 250
  | .florestalPrincipal => 200
  | .florestalSecundario => 200
  | .estradaoFlorestal => 200
  | .agricola => 250

/-- Source: DLR 18/2003/A [corpo] art. 21-B a) ii), b) ii) (vigor 2008-08-13); art. 21-C n.º 1 a)–c) ii), n.º 2 b) (vigor 2008-08-13). Minimum shoulder: 0,50 m; optional on secondary forest paths; none fixed for estradões. `none` = no shoulder required. -/
def localShoulderMin : LocalClass → Option Nat
  | .florestalSecundario => none
  | .estradaoFlorestal => none
  | _ => some 50

/-- Cross-section check for local roads; `shoulder = none` means no shoulder built. On secondary forest
paths a shoulder, if adopted, must be ≥ 0,50 m (art. 21-C n.º 1 c) ii)). -/
def localProfileOk (c : LocalClass) (lane : Nat) (shoulder : Option Nat) : Bool :=
  decide (localLaneMin c ≤ lane) &&
  match c, shoulder with
  | .estradaoFlorestal, _ => true
  | .florestalSecundario, none => true
  | .florestalSecundario, some s => decide (50 ≤ s)
  | _, none => false
  | _, some s => decide (50 ≤ s)

theorem agricola_eq_rural :
    localLaneMin .agricola = localLaneMin .caminhoRural ∧
    localShoulderMin .agricola = localShoulderMin .caminhoRural := by decide

/-- Junction lanes (4 m) are wider than any ordinary minimum lane of any network. -/
theorem junction_lane_widest (k : RegularKind) (c : LocalClass) :
    regularLaneMin k < 400 ∧ localLaneMin c < 400 := by
  cases k <;> cases c <;> decide

/-- The ERS minimum lane equals the municipal-road minimum; the municipal network never exceeds it. -/
theorem municipal_le_ers (c : LocalClass) : localLaneMin c ≤ regularLaneMin .ers := by
  cases c <;> decide

/-- The two readings of art. 21-A n.º 1 b) iii)/iv) differ: a 0,70 m left shoulder next to a separator. -/
theorem expresso_readings_differ :
    regionalProfileOk .expresso .erp
        { lane := 350, leftShoulder := 70, rightShoulder := 100, separator := some 60 } = true ∧
    expressoCumulativeOk
        { lane := 350, leftShoulder := 70, rightShoulder := 100, separator := some 60 } = false := by
  decide

/-- The cumulative reading is never more permissive than the special one. -/
theorem cumulative_implies_special (p : Profile) (k : RegularKind) :
    expressoCumulativeOk p = true → regionalProfileOk .expresso k p = true := by
  intro h
  unfold expressoCumulativeOk at h
  unfold regionalProfileOk
  cases hs : p.separator with
  | none => simp_all
  | some s =>
      simp only [hs, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
      exact ⟨h.1.1, h.2⟩

/-! ## Art. 39 — traffic census -/

/-- `n` years after `t` (same day and month). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: DLR 18/2003/A [corpo] art. 39 (vigor 1900-01-01). The traffic of the most important regional/municipal roads must be counted at intervals not exceeding five years; checks one interval. -/
def censusIntervalOk (mostImportant : Bool) (previous next : Date) : Bool :=
  !mostImportant || decide (next ≤ addYears previous 5)

/-! ## Art. 41 — uses of the road zone subject to authorisation -/

/-- Kinds of use of the road zone (art. 41 n.º 1). -/
inductive ZoneUse
  | worksOrSurface | subsoil | airspace | access
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 41 n.º 1 (vigor 2008-08-13). Any works or use of soil, subsoil or airspace of the road zone, and any access, is lawful only with authorisation of the competent entity and within its conditions. -/
def zoneUseLawful (_u : ZoneUse) (authorised withinConditions : Bool) : Bool :=
  authorised && withinConditions

/-- Source: DLR 18/2003/A [corpo] art. 41 n.º 3 a) (vigor 2008-08-13). Water prospecting in the subsoil may be authorised only in very exceptional cases. -/
def waterProspectingAuthorisable (veryExceptional : Bool) : Bool := veryExceptional

/-- Source: DLR 18/2003/A [corpo] art. 41 n.º 4 (vigor 2008-08-13). Underground networks (n.º 3 b)): prior agreement with the road entity and notice ≥ 6 months, except adverse natural circumstances or water service connections. `noticeMonths` = whole months of notice. -/
def undergroundNoticeOk (adverseNatural waterConnection agreed : Bool) (noticeMonths : Nat) : Bool :=
  adverseNatural || waterConnection || (agreed && decide (6 ≤ noticeMonths))

/-- Source: DLR 18/2003/A [corpo] art. 41 n.º 5 (vigor 2008-08-13). Overhead crossings in the road-zone airspace only at a height ≥ 5 m above road level (cm). -/
def overheadCrossingAuthorisable (heightCm : Nat) : Bool := decide (500 ≤ heightCm)

/-! ## Art. 42 — accesses to the road zone -/

/-- Network to which a road belongs (arts. 42, 57). -/
inductive Network | regional | municipal | agricola | ruralFlorestal
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 42 n.º 2 b) (vigor 2008-08-13). Minimum distance (m) of a private vehicle access from an intersection: 100 m regional, 50 m municipal, agricultural, rural/forest. -/
def accessIntersectionMin : Network → Nat
  | .regional => 100
  | _ => 50

/-- Facts about a proposed private vehicle access (art. 42). -/
structure AccessFacts where
  network : Network
  authorised : Bool
  /-- n.º 1: location and characteristics do not harm or endanger traffic (judgment). -/
  safeCharacteristics : Bool
  /-- n.º 2 a): curve or hump without, or with reduced, visibility. -/
  blindCurveOrHump : Bool
  /-- n.º 2 (open list): another place requiring special precautions. -/
  otherSpecialPrecaution : Bool
  /-- Distance to the nearest intersection, metres. -/
  distanceToIntersection : Nat
  /-- n.º 3: inside a locality. -/
  insideLocality : Bool
  /-- n.º 3: road safety safeguarded (judgment). -/
  safetySafeguarded : Bool
  /-- n.º 5: paved and well kept from the carriageway. -/
  paved : Bool

/-- Source: DLR 18/2003/A [corpo] art. 42 n.º 1, 2, 3 e 5 (vigor 2008-08-13). A private vehicle access is admissible iff authorised, safe, not at a blind curve/hump or other special-precaution place, beyond the intersection distance (which may be shorter inside localities where safety is safeguarded), and paved. -/
def accessAdmissible (a : AccessFacts) : Bool :=
  a.authorised && a.safeCharacteristics && !a.blindCurveOrHump && !a.otherSpecialPrecaution &&
  (decide (accessIntersectionMin a.network ≤ a.distanceToIntersection) ||
    (a.insideLocality && a.safetySafeguarded)) &&
  a.paved

theorem regional_access_distance_double (n : Network) (h : n ≠ .regional) :
    accessIntersectionMin .regional = 2 * accessIntersectionMin n := by
  cases n <;> simp_all [accessIntersectionMin]

/-- Outside localities the intersection distance is absolute. -/
theorem outside_locality_distance_binding (a : AccessFacts) (h : a.insideLocality = false)
    (hd : a.distanceToIntersection < accessIntersectionMin a.network) :
    accessAdmissible a = false := by
  have : decide (accessIntersectionMin a.network ≤ a.distanceToIntersection) = false := by
    simp; omega
  simp [accessAdmissible, h, this]

/-! ## Art. 45 — coercive execution of the testada works -/

/-- Stages of art. 45. -/
inductive TestadaStep
  | none | notify | executeAtExpense | collectCoercively
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 45 n.º 1, 3 e 6 (vigor 1900-01-01). Next step: breach of art. 44 → notification; notified deadline missed → the road entity may execute at the notified person's expense; expenses not paid in time → coercive collection. -/
def testadaNextStep (art44Breach notified deadlineMissed worksDone expensesUnpaid : Bool) : TestadaStep :=
  if worksDone && expensesUnpaid then .collectCoercively
  else if notified && deadlineMissed then .executeAtExpense
  else if art44Breach then .notify
  else .none

/-- Source: DLR 18/2003/A [corpo] art. 45 n.º 5 (vigor 1900-01-01). Instalment payment of the expenses: on reasoned request, where the economic situation justifies it, last instalment no later than two years after the notification for payment (n.º 4). -/
def instalmentPlanAllowed (economicJustification reasonedRequest : Bool)
    (paymentNotification lastInstalment : Date) : Bool :=
  economicJustification && reasonedRequest && decide (lastInstalment ≤ addYears paymentNotification 2)

theorem instalments_capped (e r : Bool) (n l : Date) (h : addYears n 2 < l) :
    instalmentPlanAllowed e r n l = false := by
  simp only [instalmentPlanAllowed, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  intro h'
  exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)

/-! ## Art. 48-C — exceptions to the regional servitude -/

/-- Works considered under art. 48-C n.º 1. -/
inductive ExceptionCase
  /-- a) precarious, easily removable fence. -/
  | precariousFence (distanceToZoneLimitCm : Nat) (easilyRemovable safeMaterial : Bool)
  /-- b) construction inside a settlement subject to a territorial instrument or alignment. -/
  | settlementConstruction (insideSettlement hasInstrumentOrAlignment : Bool)
  /-- c) signs/advertising inside localities or identifying installations. -/
  | signage (insideLocality identifiesInstallation : Bool)

/-- Source: DLR 18/2003/A [corpo] art. 48-C n.º 1 (vigor 2008-08-13). Whether the case is excepted from the regional servitude of art. 48-B (fence read as no closer than 1 m to the road-zone limit). -/
def exceptedFromServitude : ExceptionCase → Bool
  | .precariousFence d r s => decide (100 ≤ d) && r && s
  | .settlementConstruction i h => i && h
  | .signage l idn => l || idn

/-- Source: DLR 18/2003/A [corpo] art. 48-C n.º 2 (vigor 2008-08-13). Compensation owed when the entity orders a precarious fence removed (after notification): none. -/
def precariousFenceRemovalCompensation : Cents := 0

/-! ## Arts. 48-E and 48-I — cession of a strip for sidewalk and parking -/

/-- Constructions listed in art. 48-B n.º 1 (regional servitude). -/
inductive RegionalWork | a | b | c | d | e | f | g | h | other
  deriving DecidableEq, Repr

/-- Constructions listed in art. 48-F (municipal servitude). -/
inductive MunicipalWork | a | b | other
  deriving DecidableEq, Repr

/-- Facts for a cession (arts. 48-E, 48-I). -/
structure CessionFacts where
  isLoteamento : Bool
  lots : Nat
  alreadyServed : Bool
  entityDeemsUnjustified : Bool

/-- Source: DLR 18/2003/A [corpo] art. 48-E n.º 1 e 5 (vigor 2008-08-13). Along regional roads: free cession required for constructions of art. 48-B n.º 1 a)–d), h) and for loteamentos, unless already served or deemed unjustified. -/
def regionalCessionRequired (w : RegionalWork) (f : CessionFacts) : Bool :=
  (f.isLoteamento || w == .a || w == .b || w == .c || w == .d || w == .h) &&
  !f.alreadyServed && !f.entityDeemsUnjustified

/-- Source: DLR 18/2003/A [corpo] art. 48-I n.º 1 e 5 (vigor 2008-08-13). Along municipal roads: free cession required for constructions of art. 48-F a), b) and for loteamentos, unless already served or deemed unjustified. -/
def municipalCessionRequired (w : MunicipalWork) (f : CessionFacts) : Bool :=
  (f.isLoteamento || w == .a || w == .b) && !f.alreadyServed && !f.entityDeemsUnjustified

/-- Source: DLR 18/2003/A [corpo] art. 48-E n.º 2 (vigor 2008-08-13); art. 48-I n.º 2 (vigor 2008-08-13). The strip runs along the lot front with width at most 4 m (cm). -/
def cessionWidthOk (widthCm : Nat) : Bool := decide (widthCm ≤ 400)

/-- Who pays for paving the ceded strip. -/
inductive Payer | roadEntity | developer
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 48-E n.º 4 (vigor 2008-08-13); art. 48-I n.º 4 (vigor 2008-08-13). Paving is the road entity's duty for constructions/loteamentos with at most four lots (a single construction counts as one lot); otherwise the act places it on no one, read as the developer. -/
def pavingPayer (lots : Nat) : Payer := if lots ≤ 4 then .roadEntity else .developer

theorem paving_cliff : pavingPayer 4 = .roadEntity ∧ pavingPayer 5 = .developer := by decide

/-! ## Art. 48-H — works admitted in the municipal servitude -/

/-- Source: DLR 18/2003/A [corpo] art. 48-H n.º 1 a) (vigor 2008-08-13). Reconstruction after ruin or demolition: admitted if it creates no danger for road users. -/
def reconstructionAdmitted (noDanger : Bool) : Bool := noDanger

/-- Source: DLR 18/2003/A [corpo] art. 48-H n.º 1 b) e n.º 2 (vigor 2008-08-13). Extension works: admitted if no foreseeable demolition for traffic improvement, no danger, and no increase of the building front along the road, except one single increase of at most 6 m (cm). -/
def extensionAdmitted (noForeseeableDemolition noDanger : Bool) (frontIncreaseCm : Nat)
    (previousIncreaseAuthorised : Bool) : Bool :=
  noForeseeableDemolition && noDanger &&
  (frontIncreaseCm == 0 || (!previousIncreaseAuthorised && decide (frontIncreaseCm ≤ 600)))

/-- Source: DLR 18/2003/A [corpo] art. 48-H n.º 1 c) (vigor 2008-08-13). Simple (e.g. agricultural) constructions: never under 3 m from the platform, under 2 m from the slope crest/base, or inside visibility zones (cm). -/
def simpleConstructionAdmitted (distPlatformCm distSlopeCm : Nat) (inVisibilityZone : Bool) : Bool :=
  decide (300 ≤ distPlatformCm) && decide (200 ≤ distSlopeCm) && !inVisibilityZone

/-- Source: DLR 18/2003/A [corpo] art. 48-H n.º 3 c) (vigor 2008-08-13). Service areas/fuel stations in non aedificandi zones: fuelling off the platform, in proper bays separated by a separator ≥ 1 m (cm). -/
def fuelStationAuthorisable (fuellingOffPlatform properBays : Bool) (separatorCm : Nat) : Bool :=
  fuellingOffPlatform && properBays && decide (100 ≤ separatorCm)

/-- Source: DLR 18/2003/A [corpo] art. 48-H n.º 3 b) (vigor 2008-08-13). Silos, pigsties, stables, milking parlours in non aedificandi zones: outside settlements, in agricultural areas, without inconvenience for the road. -/
def livestockAuthorisable (outsideSettlement agriculturalArea noInconvenience : Bool) : Bool :=
  outsideSettlement && agriculturalArea && noInconvenience

/-- Source: DLR 18/2003/A [corpo] art. 48-B n.º 1 f) (vigor 2008-08-13). Along regional roads simple constructions are barred under 4 m from the platform (cm). -/
def regionalSimpleConstructionMinCm : Nat := 400

theorem municipal_simple_construction_closer :
    simpleConstructionAdmitted 300 200 false = true ∧ 300 < regionalSimpleConstructionMinCm := by
  decide

theorem extension_cap (a b p : Bool) (x : Nat) (h : 600 < x) :
    extensionAdmitted a b x p = false := by
  have h0 : (x == 0) = false := by simp; omega
  have h1 : decide (x ≤ 600) = false := by simp; omega
  simp [extensionAdmitted, h0, h1]

/-! ## Art. 48-J — fences along municipal roads -/

/-- Exceptions of art. 48-J n.º 1 a)–e). -/
inductive FenceCase
  | ordinary
  /-- a) retaining wall: up to 1 m above the level of the retained terrain (`retainedLevelCm`). -/
  | retainingWall (retainedLevelCm : Nat)
  /-- b) gardens/yards: 2 m "em regra"; `exceptionalCase` lets the rule be exceeded. -/
  | garden (exceptionalCase : Bool)
  /-- c) architectural interest, large industrial/agricultural, hospital, military, prison etc. -/
  | specialInstallation
  /-- d) cemeteries, per their own legislation (`specialLawMaxCm`). -/
  | cemetery (specialLawMaxCm : Nat)
  /-- e) live hedge above 1,20 m advisable without inconvenience for the road. -/
  | hedgeAdvisable (noInconvenience : Bool)

/-- Source: DLR 18/2003/A [corpo] art. 48-J n.º 1 (vigor 2008-08-13). Height admissibility (cm above ground): non-openwork fences ≤ 1,20 m save the exceptions a)–e); openwork fences not capped. -/
def fenceHeightOk (openwork : Bool) (c : FenceCase) (heightCm : Nat) : Bool :=
  openwork ||
  match c with
  | .ordinary => decide (heightCm ≤ 120)
  | .retainingWall lvl => decide (heightCm ≤ lvl + 100)
  | .garden exc => exc || decide (heightCm ≤ 200)
  | .specialInstallation => true
  | .cemetery m => decide (heightCm ≤ m)
  | .hedgeAdvisable ok => ok || decide (heightCm ≤ 120)

/-- Source: DLR 18/2003/A [corpo] art. 48-J n.º 2 (vigor 2008-08-13). Cutting materials or objects are not allowed below 4 m above ground (cm = height at which they are placed). -/
def cuttingObjectsAllowed (placedAtCm : Nat) : Bool := decide (400 ≤ placedAtCm)

/-- Source: DLR 18/2003/A [corpo] art. 48-J n.º 4 (vigor 2008-08-13). Fences/retaining walls: not in visibility zones and never under 1 m from slope crest/base, except precarious easily removable fences. -/
def fencePlacementOk (inVisibilityZone : Bool) (distSlopeCm : Nat) (precariousRemovable : Bool) : Bool :=
  precariousRemovable || (!inVisibilityZone && decide (100 ≤ distSlopeCm))

/-- Source: DLR 18/2003/A [corpo] art. 48-J n.º 6 (vigor 2008-08-13). Live hedges up to 1,20 m need no authorisation (removal may be ordered without compensation). -/
def hedgeNeedsAuthorisation (heightCm : Nat) : Bool := decide (120 < heightCm)

/-- A non-openwork fence within the base 1,20 m rule can never carry cutting objects on top. -/
theorem base_fence_no_cutting (h : Nat) (hok : fenceHeightOk false .ordinary h = true) :
    cuttingObjectsAllowed h = false := by
  simp [fenceHeightOk, cuttingObjectsAllowed] at *
  omega

/-! ## Arts. 61 and 62 — contra-ordenações -/

/-- Offence types of art. 61 n.º 1 a)–e). -/
inductive Offence
  | unauthorisedActInZone | unauthorisedAccess | testadaNotKept | servitudeBreach | worksWithoutLicence
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 61 n.º 1 (vigor 2008-08-13). The listed facts are contra-ordenações; c) (testadas) only after notification of the person responsible where notification is necessary. -/
def isContraOrdenacao (o : Offence) (notificationNeeded notified : Bool) : Bool :=
  match o with
  | .testadaNotKept => !notificationNeeded || notified
  | _ => true

/-- Natural or legal person. -/
inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 e 2 (vigor 2002-01-01). RGCO default bounds (cents): natural persons EUR 3,74–3740,98; legal persons up to EUR 44891,81. -/
def rgcoDefaultMax : Person → Cents
  | .singular => 374098
  | .colectiva => 4489181

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default minimum for natural persons, EUR 3,74. -/
def rgcoDefaultMinSingular : Cents := 374

/-- Source: DLR 18/2003/A [corpo] art. 61 n.º 2 e 4 (vigor 2008-08-13); DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). Coima frame (min, max) in cents: EUR 100–2000 natural persons, up to EUR 4000 legal persons; the maximum is halved for negligence since art. 61 does not distinguish. `collectiveMinShared` selects whether the EUR 100 minimum also binds legal persons. -/
def coimaFrame (p : Person) (negligent collectiveMinShared : Bool) : Cents × Cents :=
  let maxDolo : Cents := match p with | .singular => 200000 | .colectiva => 400000
  let minC : Cents := match p with
    | .singular => 10000
    | .colectiva => if collectiveMinShared then 10000 else 0
  (minC, if negligent then maxDolo / 2 else maxDolo)

/-- Default reading: the EUR 100 minimum is shared by legal persons. -/
def collectiveMinShared : Bool := true

theorem coima_within_rgco (p : Person) (n : Bool) :
    rgcoDefaultMinSingular ≤ (coimaFrame .singular n collectiveMinShared).1 ∧
    (coimaFrame p n collectiveMinShared).2 ≤ rgcoDefaultMax p := by
  cases p <;> cases n <;> decide

theorem negligent_collective_eq_doloso_singular (s : Bool) :
    (coimaFrame .colectiva true s).2 = (coimaFrame .singular false s).2 := by
  cases s <;> decide

theorem frame_nonempty (p : Person) (n s : Bool) :
    (coimaFrame p n s).1 ≤ (coimaFrame p n s).2 := by
  cases p <;> cases n <;> cases s <;> decide

/-- Source: DLR 18/2003/A [corpo] art. 61 n.º 3 (vigor 2008-08-13). Accessory sanction: seizure of objects used belonging to the offender, only where the gravity justifies it. -/
def seizureAvailable (gravityJustifies objectsBelongToOffender : Bool) : Bool :=
  gravityJustifies && objectsBelongToOffender

/-- Recipient of revenue (art. 57). -/
inductive Recipient | fundoRegionalTransportes | municipio | regiao
  deriving DecidableEq, Repr

/-- Source: DLR 18/2003/A [corpo] art. 57 (vigor 1900-01-01). Revenue destination: Fundo Regional dos Transportes for regional roads; municipalities for their network and other roads they maintain/manage; Region otherwise. -/
def art57Recipient (n : Network) (managedByMunicipality : Bool) : Recipient :=
  match n with
  | .regional => .fundoRegionalTransportes
  | .municipal => .municipio
  | _ => if managedByMunicipality then .municipio else .regiao

/-- Source: DLR 18/2003/A [corpo] art. 62 n.º 1 (vigor 1900-01-01). The proceeds of the art. 61 coimas follow art. 57. -/
def coimaRecipient (n : Network) (managedByMunicipality : Bool) : Recipient :=
  art57Recipient n managedByMunicipality

end Law.Acts.DLR_18_2003_A.P007
