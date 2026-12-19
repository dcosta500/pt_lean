import Law.Common

/-!
# DL 135/2014 (segurança em estabelecimentos de restauração ou de bebidas com espaço de dança) — batch 007:
arts. 2, 3, 4, 5-A, 7, 8-A, 10, 11, 12-A

Formalized:
* art. 2: scope (fixed establishments with dance accessible to the public; non-sedentary venues with dance and
  capacity ≥ 100; the n.º 3 exclusion of venues with capacity ≤ 100 that do not open in the late window; the n.º 4
  private-event exclusion; the n.º 5 tourist-resort guests-only rule).
* art. 3: the non-sedentary activity test (mobile/removable units, or fixed installations with fewer than 20 events
  a year and at most 30 cumulative days), the habitual-dance definition and the n.º 2 canteen exclusion.
* art. 4: which of the five measures a) to e) are mandatory by capacity (all: a); ≥ 200: b), c), e); ≥ 400: d)),
  the n.º 3 power to impose b) and c) on 100-199 venues open in the late window, the n.º 7 ministerial dispensation,
  the n.º 8 30-day opinion deadline, the n.º 5 single security manager per group.
* art. 5-A: recording from opening to closing, 30-day retention then destruction within 48 hours, the system
  requirements of n.º 2 and the ban on sound recording without CNPD authorization.
* art. 7: minimum number of segurança-porteiros.
* art. 8-A: the communication duties of private-security firms and their deadlines.
* art. 10: accessory sanctions (with a coima; closure and impediment of at most two years).
* art. 11 n.º 4: the 60/10/15/15 split of the coimas (the rest of art. 11 is competence, kept as a note).
* art. 12-A: police measures (closure / reduced hours) and the 24-hour ratification of a measure taken by the forces.

Modelling choices and readings:
* Capacity ("lotação") is a `Nat` input; how it is measured (art. 2 n.º 6) is outside this act.
* Late window: a restaurant is "late" if open at some time between 2 h and 7 h; a bar ("bebidas") if open at some time
  between 24 h and 7 h. Opening is given as two Bools (`open0to2`, `open2to7`); `bar_late_of_restaurant_late`.
* art. 2 n.º 1 "se acessíveis ao público em geral" is read as qualifying every establishment of n.º 1, not only those
  in tourist resorts. n.º 3 and n.º 4 speak of "estabelecimentos", which art. 3 b) defines as fixed and permanent
  installations, so they are applied only to fixed venues; n.º 2 (non-sedentary) has its own ≥ 100 threshold.
  At capacity exactly 100 a non-sedentary venue is covered (n.º 2 "igual ou superior a 100") while a fixed one that does
  not open late is excluded (n.º 3 "inferior ou igual a 100"); this is a design choice of the text, noted, not a finding.
* Judgments (risk assessment justifies, threatens public order, gravity/culpa justify, "parte significativa do
  horário") are Bool inputs. The n.º 7 dispensation is a per-measure mask granted by despacho.
* Durations in hours (art. 5-A retention/destruction, art. 12-A ratification) use a `Nat` hour clock; "30 dias" in
  art. 5-A is 720 hours from capture. Day periods of arts. 4 n.º 8 and 8-A n.º 2 are calendar days (`Date.addDays`);
  the articles do not say otherwise.
* art. 7 n.º 1 c) "por cada 250 lugares acresce um segurança-porteiro" above 200: either one per complete block of 250
  (`extraGuardsFloor`) or one per started block (`extraGuardsCeil`); `art7_readings_differ` (capacity 201: 0 vs 1).
  The guard minimum applies only where the guard service is required or imposed under art. 4.
* art. 10: periods in months; "não superior a dois anos" = at most 24 months.
* art. 11 n.º 4: shares are exact (`scaled`, 10⁻⁵ cent); `art11_shares_sum` shows they exhaust the coima.

Notes (not findings):
* art. 12-A n.º 1 names only "salas de dança e estabelecimentos de bebidas"; a restaurant without a dance room is
  outside the police measure. Encoded as written.
* art. 11 n.º 4 d) gives the PSP 15 % on top of any share it receives as levying or instructing entity.

Findings: none.

Left out: art. 11 n.os 1-3, 5, 6 (competence and records, no decidable condition); art. 5-A n.º 4 (portaria).
-/

namespace Law.Acts.DL_135_2014.P007

open Law

/-! ## Art. 3 — definitions -/

/-- Source: DL 135/2014 [corpo] art. 3 n.º 1 a) (vigor 2019-08-22). Non-sedentary activity: mobile/removable units,
or fixed installations with fewer than 20 events a year and at most 30 cumulative days a year. -/
def nonSedentary (mobileOrRemovable : Bool) (eventsPerYear cumulativeDays : Nat) : Bool :=
  mobileOrRemovable || (decide (eventsPerYear < 20) && decide (cumulativeDays ≤ 30))

/-- Source: DL 135/2014 [corpo] art. 3 n.º 1 e) (vigor 2019-08-22). Habitual dance: clients dance non-occasionally,
on most opening days ("generalidade dos dias", read as a strict majority) and in a significant part of the opening hours (judgment). -/
def habitualDance (nonOccasional : Bool) (danceDays openDays : Nat) (significantPartOfHours : Bool) : Bool :=
  nonOccasional && decide (openDays < 2 * danceDays) && significantPartOfHours

/-- Source: DL 135/2014 [corpo] art. 3 n.º 2 (vigor 2019-08-22). Canteens, refectories and bars of public
entities, firms or schools serving only their staff/students/companions, and publicising that restriction, are not
restaurants or bars. -/
def isRestaurantOrBar (canteenLike exclusivelyOwnPeople publicisesRestriction : Bool) : Bool :=
  !(canteenLike && exclusivelyOwnPeople && publicisesRestriction)

theorem nonSedentary_20_events_fails :
    nonSedentary false 20 1 = false := by decide

/-! ## Art. 2 — scope -/

inductive Kind | restaurant | bar
  deriving DecidableEq, Repr

structure Venue where
  kind : Kind
  /-- fixed and permanent establishment (art. 3 b)); `false` = non-sedentary place (art. 3 a)) -/
  fixed : Bool
  dance : Bool
  publicAccess : Bool
  inTouristResort : Bool
  /-- access only for guests and guests' companions accompanied by them (n.º 5) -/
  guestsOnly : Bool
  capacity : Nat
  open0to2 : Bool
  open2to7 : Bool
  /-- private event whose costs are paid by a single entity (n.º 4) -/
  privateSinglePayer : Bool
  deriving Repr

/-- Source: DL 135/2014 [corpo] art. 2 n.º 3 (vigor 2019-08-22). Late window: restaurants 2 h-7 h, bars 24 h-7 h. -/
def Venue.late (v : Venue) : Bool :=
  match v.kind with
  | .restaurant => v.open2to7
  | .bar => v.open0to2 || v.open2to7

/-- Source: DL 135/2014 [corpo] art. 2 n.º 5 (vigor 2019-08-22). Accessible to the general public; a tourist-resort
venue open only to guests (and accompanied companions) is not. -/
def Venue.accessible (v : Venue) : Bool :=
  v.publicAccess && !(v.inTouristResort && v.guestsOnly)

/-- Source: DL 135/2014 [corpo] art. 2 n.º 1 (vigor 2019-08-22). Scope of the act: n.º 1 fixed venues with dance
accessible to the public; n.º 2 non-sedentary with dance and capacity ≥ 100; minus n.º 3 (capacity ≤ 100 not open late)
and n.º 4 (private event, single payer). -/
def covered (v : Venue) : Bool :=
  v.dance &&
  (if v.fixed then
     v.accessible && !v.privateSinglePayer && !(decide (v.capacity ≤ 100) && !v.late)
   else decide (100 ≤ v.capacity))

theorem bar_late_of_restaurant_late (v : Venue) (h : v.kind = .restaurant) (hl : v.late = true) :
    ({ v with kind := .bar } : Venue).late = true := by
  simp [Venue.late, h] at hl ⊢; simp [hl]

/-- A fixed venue with capacity ≤ 100 is covered exactly when it opens late (other conditions holding). -/
theorem small_fixed_covered_iff_late (v : Venue) (hf : v.fixed = true) (hd : v.dance = true)
    (ha : v.accessible = true) (hp : v.privateSinglePayer = false) (hc : v.capacity ≤ 100) :
    covered v = v.late := by
  simp [covered, hf, hd, ha, hp, hc]

/-- At capacity exactly 100 the two regimes diverge: non-sedentary covered, fixed (not late) excluded. -/
theorem capacity_100_divergence (v : Venue) (hd : v.dance = true) (hc : v.capacity = 100) (hl : v.late = false) :
    covered { v with fixed := false } = true ∧ covered { v with fixed := true } = false := by
  obtain ⟨k, f, d, p, t, g, c, o1, o2, ps⟩ := v
  simp only at hd hc hl
  subst hd hc
  constructor
  · simp [covered]
  · cases k <;> simp_all [covered, Venue.late]

/-! ## Art. 4 — security measures -/

structure Measures where
  video : Bool
  detection : Bool
  guards : Bool
  manager : Bool
  capacityControl : Bool
  deriving DecidableEq, Repr

/-- Source: DL 135/2014 [corpo] art. 4 n.º 3 (vigor 2019-08-22). b) and c) may be imposed on covered venues with
capacity 100-199 open in the late window when the risk assessment justifies it. -/
def mayImpose (v : Venue) (riskJustifies : Bool) : Bool :=
  covered v && decide (100 ≤ v.capacity) && decide (v.capacity < 200) && v.late && riskJustifies

/-- Source: DL 135/2014 [corpo] art. 4 n.º 1 (vigor 2019-08-22). Mandatory measures: a) always; b), c), e) from 200
(n.º 2) or b), c) when validly imposed (n.º 3, n.º 6); d) from 400 (n.º 4); minus the n.º 7 dispensation mask. -/
def required (v : Venue) (imposed riskJustifies : Bool) (dispensed : Measures) : Measures :=
  let c := covered v
  let imp := imposed && mayImpose v riskJustifies
  { video := c && !dispensed.video
    detection := c && (decide (200 ≤ v.capacity) || imp) && !dispensed.detection
    guards := c && (decide (200 ≤ v.capacity) || imp) && !dispensed.guards
    manager := c && decide (400 ≤ v.capacity) && !dispensed.manager
    capacityControl := c && decide (200 ≤ v.capacity) && !dispensed.capacityControl }

def noDispensation : Measures := ⟨false, false, false, false, false⟩

/-- Source: DL 135/2014 [corpo] art. 4 n.º 8 (vigor 2019-08-22). The security force's opinion on a dispensation
request is due 30 days after the request. -/
def opinionDeadline (request : Date) : Date := request.addDays 30

/-- Source: DL 135/2014 [corpo] art. 4 n.º 5 (vigor 2019-08-22). Number of security managers needed: one per
establishment, or a single one for entities of the same economic group (when they choose to share). -/
def managersNeeded (establishments : Nat) (sameGroupShared : Bool) : Nat :=
  if sameGroupShared && decide (0 < establishments) then 1 else establishments

/-- Without dispensation, a venue needing a security manager also needs detection, guards and capacity control. -/
theorem manager_implies_others (v : Venue) (i r : Bool)
    (h : (required v i r noDispensation).manager = true) :
    (required v i r noDispensation).detection = true ∧ (required v i r noDispensation).guards = true ∧
    (required v i r noDispensation).capacityControl = true := by
  simp only [required, noDispensation, Bool.not_false, Bool.and_true, Bool.and_eq_true,
    decide_eq_true_eq] at h
  have h2 : 200 ≤ v.capacity := by omega
  simp [required, noDispensation, h.1, h2]

/-- Imposition never touches capacity control or the security manager. -/
theorem imposition_only_b_c (v : Venue) (r : Bool) (d : Measures) :
    (required v true r d).manager = (required v false r d).manager ∧
    (required v true r d).capacityControl = (required v false r d).capacityControl ∧
    (required v true r d).video = (required v false r d).video := by
  simp [required]

/-- Below 100 places nothing beyond video surveillance can be required. -/
theorem below_100_only_video (v : Venue) (i r : Bool) (d : Measures) (h : v.capacity < 100) :
    (required v i r d).detection = false ∧ (required v i r d).guards = false ∧
    (required v i r d).manager = false ∧ (required v i r d).capacityControl = false := by
  have h1 : ¬ 200 ≤ v.capacity := by omega
  have h2 : ¬ 400 ≤ v.capacity := by omega
  have h3 : ¬ 100 ≤ v.capacity := by omega
  simp [required, mayImpose, h1, h2, h3]

/-! ## Art. 5-A — video surveillance -/

/-- Source: DL 135/2014 [corpo] art. 5-A n.º 1 (vigor 2019-08-22). Recording must cover the whole opening period. -/
def recordingCovers (openH closeH recStartH recEndH : Nat) : Bool :=
  decide (recStartH ≤ openH) && decide (closeH ≤ recEndH)

/-- Source: DL 135/2014 [corpo] art. 5-A n.º 1 (vigor 2019-08-22). Images are kept 30 days (720 h) from capture and
destroyed at most 48 h after that. -/
def retentionCompliant (captureH destroyedH : Nat) : Bool :=
  decide (captureH + 720 ≤ destroyedH) && decide (destroyedH ≤ captureH + 720 + 48)

/-- Source: DL 135/2014 [corpo] art. 5-A n.º 2 (vigor 2019-08-22). Additional requirements a) alarm link, b) data
protection rules, c) private-security technical requirements, d) connectivity with police command centres. -/
def systemCompliant (alarm dataProtection technicalReqs connectivity : Bool) : Bool :=
  alarm && dataProtection && technicalReqs && connectivity

/-- Source: DL 135/2014 [corpo] art. 5-A n.º 3 (vigor 2019-08-22). Sound recording is forbidden unless authorized
in advance by the CNPD. -/
def soundRecordingAllowed (cnpdPriorAuthorization : Bool) : Bool := cnpdPriorAuthorization

/-- The destruction window is exactly 49 whole hours wide (720 h to 768 h after capture). -/
theorem retention_window (c d : Nat) : retentionCompliant c d = true ↔ c + 720 ≤ d ∧ d ≤ c + 768 := by
  simp [retentionCompliant]

/-! ## Art. 7 — guard service -/

/-- Source: DL 135/2014 [corpo] art. 7 n.º 1 c) (vigor 2019-08-22). Extra guards above 200: one per complete
block of 250 places. -/
def extraGuardsFloor (capacity : Nat) : Nat := if 200 < capacity then (capacity - 200) / 250 else 0

/-- Source: DL 135/2014 [corpo] art. 7 n.º 1 c) (vigor 2019-08-22). Extra guards above 200: one per started block
of 250 places (alternative reading). -/
def extraGuardsCeil (capacity : Nat) : Nat := if 200 < capacity then (capacity - 200 + 249) / 250 else 0

/-- Source: DL 135/2014 [corpo] art. 7 n.º 1 (vigor 2019-08-22). Minimum segurança-porteiros: a) one per public
access control; b) one for permanence control from 200 places; c) the extra guards. `ceil` selects the reading of c). -/
def minGuards (accessControls capacity : Nat) (ceil : Bool) : Nat :=
  accessControls + (if 200 ≤ capacity then 1 else 0)
    + (if ceil then extraGuardsCeil capacity else extraGuardsFloor capacity)

theorem art7_readings_differ : minGuards 1 201 false = 2 ∧ minGuards 1 201 true = 3 := by decide

theorem art7_readings_agree_on_blocks (k : Nat) :
    extraGuardsFloor (200 + 250 * k) = extraGuardsCeil (200 + 250 * k) := by
  unfold extraGuardsFloor extraGuardsCeil
  split <;> simp <;> omega

theorem minGuards_mono (a c c' : Nat) (b : Bool) (h : c ≤ c') : minGuards a c b ≤ minGuards a c' b := by
  unfold minGuards extraGuardsCeil extraGuardsFloor
  have hd : ∀ x y : Nat, x ≤ y → x / 250 ≤ y / 250 := fun x y hxy => Nat.div_le_div_right hxy
  cases b <;> simp only [Bool.false_eq_true, if_true, if_false]
  · have := hd (c - 200) (c' - 200) (by omega)
    split <;> split <;> split <;> split <;> omega
  · have := hd (c - 200 + 249) (c' - 200 + 249) (by omega)
    split <;> split <;> split <;> split <;> omega

/-! ## Art. 8-A — communications by private-security firms -/

/-- Source: DL 135/2014 [corpo] art. 8-A n.º 2 (vigor 2019-08-22). The designation of the establishment and the
guards' names/card numbers (n.º 1 a), b)) must be communicated to the PSP by the start of the first service. -/
def startCommunicationTimely (communicated firstService : Date) : Bool := decide (communicated ≤ firstService)

/-- Source: DL 135/2014 [corpo] art. 8-A n.º 2 (vigor 2019-08-22). Contract cessation must be communicated within
five days. -/
def cessationCommunicationTimely (cessation communicated : Date) : Bool :=
  decide (communicated ≤ cessation.addDays 5)

example : cessationCommunicationTimely ⟨2024, 12, 29⟩ ⟨2025, 1, 3⟩ = true := by decide
example : cessationCommunicationTimely ⟨2024, 12, 29⟩ ⟨2025, 1, 4⟩ = false := by decide

/-! ## Art. 10 — accessory sanctions -/

structure Accessory where
  forfeiture : Bool
  closureMonths : Option Nat
  publicity : Bool
  impedimentMonths : Option Nat
  deriving Repr

/-- Source: DL 135/2014 [corpo] art. 10 (vigor 2019-08-22). Accessory sanctions are lawful only together with a
coima for an art. 9 contraordenação, when gravity and culpa justify them, with closure and impediment of the
security-manager function for at most two years (24 months). -/
def accessoryLawful (s : Accessory) (withCoima gravityJustifies : Bool) : Bool :=
  let any := s.forfeiture || s.closureMonths.isSome || s.publicity || s.impedimentMonths.isSome
  !any || (withCoima && gravityJustifies &&
    (match s.closureMonths with | some m => decide (m ≤ 24) | none => true) &&
    (match s.impedimentMonths with | some m => decide (m ≤ 24) | none => true))

theorem accessory_needs_coima (s : Accessory) (g : Bool) (h : s.publicity = true) :
    accessoryLawful s false g = false := by
  simp [accessoryLawful, h]

/-! ## Art. 11 — distribution of coimas -/

/-- Source: DL 135/2014 [corpo] art. 11 n.º 4 (vigor 2019-08-22). Shares of the coima (milli-percent): State 60 %,
levying entity 10 %, instructing entity 15 %, PSP 15 %. -/
def shareState : Rate := 60000
def shareLevying : Rate := 10000
def shareInstructing : Rate := 15000
def sharePSP : Rate := 15000

theorem art11_shares_sum (x : Cents) :
    scaled x shareState + scaled x shareLevying + scaled x shareInstructing + scaled x sharePSP
      = x * 100000 := by
  simp only [scaled, shareState, shareLevying, shareInstructing, sharePSP]; omega

/-! ## Art. 12-A — police measures -/

inductive PoliceMeasure | closure | reducedHours
  deriving DecidableEq, Repr

/-- Source: DL 135/2014 [corpo] art. 12-A n.º 1 (vigor 2019-08-22). The measure may be applied to dance rooms and
bars whose operation is liable to violate public order, security or tranquillity. -/
def policeMeasureApplicable (danceRoom isBar threatensOrder : Bool) : Bool :=
  (danceRoom || isBar) && threatensOrder

/-- Source: DL 135/2014 [corpo] art. 12-A n.º 2 (vigor 2019-08-22). A closure order must state concrete grounds and
the conditions for reopening. -/
def closureOrderValid (m : PoliceMeasure) (concreteGrounds reopeningConditions : Bool) : Bool :=
  match m with
  | .closure => concreteGrounds && reopeningConditions
  | .reducedHours => true

/-- Source: DL 135/2014 [corpo] art. 12-A n.º 3 (vigor 2019-08-22). A measure applied by the security forces must be
ratified by the minister within 24 hours (`ratifiedH = none`: not ratified). Measures applied by the minister need none. -/
def measureStands (byForces : Bool) (appliedH : Nat) (ratifiedH : Option Nat) : Bool :=
  !byForces || (match ratifiedH with | some r => decide (r ≤ appliedH + 24) | none => false)

theorem forces_measure_lapses_after_24h (a r : Nat) (h : a + 24 < r) :
    measureStands true a (some r) = false := by
  simp [measureStands]; omega

end Law.Acts.DL_135_2014.P007
