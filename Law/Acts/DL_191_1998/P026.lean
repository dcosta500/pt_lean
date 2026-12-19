import Law.Common

/-!
# DL 191/98 — Lifesaving appliances regulation (Anexo), batch 026

Equipment scales for local tugs, local auxiliary craft, sea-going and coastal maritime-tourism vessels, deep-sea,
coastal and local fishing vessels (Parte I), and the performance requirements of lifebuoys, lifejackets, immersion
suits, parachute signals and hand flares (Parte II).

## Articles formalized ([anexo])
37, 41, 45, 48, 50, 51 (n.º 2–7), 53, 55 (n.º 2), 58, 61, 64, 66 (n.º 2, 4), 68, 70, 72, 73, 75, 76, 77, 78, 79,
80, 83, 84.

## Units and modelling choices
* Lengths of vessels in cm, heights/diameters of equipment in mm, mass in g, light intensity in millicandela,
  times in seconds (or minutes/months where the text uses them), buoyancy in decinewtons, breaking strength in N,
  temperature drops in tenths of a degree, descent speed in cm/s. All `Nat`.
* Percentage capacities are checked without rounding: `cap * 100 ≥ persons * pct`.
* Capacities passed in are those of craft that already meet the cited technical chapters/articles (chapters 14–16,
  20, 21, 24; arts. 73–75, 80, 82, 115, 152); those requirements are not restated here. Physical or qualitative
  conditions that cannot be measured from the text ("de utilização cómoda", "capacidade de manobra suficiente")
  are named `Bool` inputs.
* "bóia com retenida de 30 m" (arts. 37, 70) read as a line of at least 30 m.
* Art. 41 n.º 2: rigid buoyant apparatus may replace liferafts in whole or in part (capacities add up).
* Art. 48: the n.º 1–4 regime and the n.º 5 alternative are disjunctive; n.º 5 is open when GT < 500 *or*
  lotação < 200. `standard48_total_125` shows the standard regime demands ≥ 125 % total capacity;
  `alt48_lighter` shows the n.º 5 alternative can be met with less.
* Art. 50 n.º 3: the < 24 m dispensation is not restricted by GT; n.º 4/5 counted as qualifying boats.
* Art. 51 / 61 thermal aids: number = persons the lifeboats carry minus the "three suits per lifeboat" actually
  required; when the suits are dispensed (art. 51 n.º 7, art. 61 n.º 10) we read that the aids then cover all
  lifeboat occupants, since no suits are "previstos" for them. Art. 51 n.º 7 ("que operem entre 1 de Junho e 30 de
  Setembro") read as operating only within that window.
* Art. 61 n.º 9 says suits "exigidos no n.os 6 e 7 podem ser tidos em conta para cumprimento do disposto no n.º 6"
  (self-referential; drafting slip). Read as: the n.º 7 suits count towards n.º 6, so the total is the maximum,
  not the sum (`suits61_readings_differ`).
* Art. 61 n.º 4 line length "igual a duas vezes a altura … ou igual a 30 m, se este comprimento for superior àquela
  altura": main reading max(2h, 30 m); the alternative compares 30 m with the height itself. They differ exactly
  for 15 m < h < 30 m (`line61_readings_differ`).
* Art. 64 n.º 3 a) "Jangada ou jangadas SOLAS" carries no capacity; the capacity clause is written only in b).
  Main reading applies the "número total" capacity to both; `small64_readings_differ` gives the literal case.
* Art. 72 g) "Pesar 4 kg" read as at least 4 kg (or enough weight for the MOB quick-release).
* Art. 77 f): service every ≤ 12 months, ≤ 17 with DGPNTM extension on reasoned request (Bool input).

## Notes (not findings)
* Art. 64 n.º 2 is revoked: for coastal fishing vessels with 12 m ≤ L < 24 m the article now states no survival
  craft rule (`coastal64_mid_length_unregulated`). Whether another provision covers them was not checked in the
  DB; recorded as a gap of this article only.
* Art. 72 d) (≥ 2,5 kg) is subsumed by g) under our reading whenever the buoy relies on the 4 kg branch.
* Art. 61 n.º 8 waives only the n.º 7 suits/aids ("referidos no número anterior"), not the n.º 6 suits.

## Findings
None.

## Left out
Lifebuoy tables of arts. 51 n.º 1, 55 n.º 1, 66 n.º 1 ("ver documento original" in the DB); the technical
content of the cited chapters and articles.
-/

namespace Law.Acts.DL_191_1998.P026

/-- Capacity `cap` accommodates at least `pct` % of `persons` (exact, no rounding). -/
def covers (cap persons pct : Nat) : Bool := persons * pct ≤ cap * 100

/-! ## Art. 37 — local tugs -/

/-- Source: DL 191/1998 [anexo] art. 37 n.º 1-2 (vigor 1900-01-01). Local tug: one lifebuoy with light, one lifebuoy
with a line of ≥ 30 m, lifejackets for 100 % of persons on board. -/
def tug37Ok (lightBuoy : Bool) (lineBuoyLineM : Option Nat) (jackets persons : Nat) : Bool :=
  lightBuoy && (match lineBuoyLineM with | some l => 30 ≤ l | none => false) && persons ≤ jackets

/-! ## Art. 41 — local auxiliary craft -/

/-- Source: DL 191/1998 [anexo] art. 41 n.º 3 (vigor 2011-01-23). Exempt: open boats under 9 m, or craft carrying
at most two persons. -/
def aux41Exempt (openBoat : Bool) (lengthCm persons : Nat) : Bool :=
  (openBoat && lengthCm < 900) || persons ≤ 2

/-- Source: DL 191/1998 [anexo] art. 41 n.º 1-3 (vigor 2011-01-23). Liferafts (simplified inflatable or open
reversible) for all persons; inside port bars rigid buoyant apparatus may replace them. -/
def aux41Ok (openBoat : Bool) (lengthCm persons : Nat) (insideBarsOnly : Bool) (raftCap balsaCap : Nat) : Bool :=
  aux41Exempt openBoat lengthCm persons ||
    persons ≤ raftCap + (if insideBarsOnly then balsaCap else 0)

/-- Two persons never need survival craft, whatever the length. -/
theorem aux41_two_persons (o : Bool) (l : Nat) (b : Bool) (r s : Nat) : aux41Ok o l 2 b r s = true := by
  simp [aux41Ok, aux41Exempt]

/-! ## Art. 45 — sea-going maritime-tourism vessels -/

/-- Source: DL 191/1998 [anexo] art. 45 n.º 1-2 (vigor 1900-01-01). SOLAS liferafts for 110 % of persons; except on
sailing vessels, stowed float-free with an art. 115 automatic release (`floatFree`). -/
def alto45Ok (solasCap persons : Nat) (sailing floatFree : Bool) : Bool :=
  covers solasCap persons 110 && (sailing || floatFree)

/-! ## Art. 48 — coastal maritime-tourism vessels: survival craft -/

structure Coastal48 where
  gt : Nat
  lotacao : Nat
  persons : Nat
  isNew : Bool
  under3mi : Bool
  /-- lifeboats (chapters 14–16), and whether evenly distributed on each side -/
  lifeboatCap : Nat
  lifeboatsEven : Bool
  /-- n.º 1 SOLAS rafts (pack A/B) and n.º 3 launching appliances equally distributed -/
  rafts1Cap : Nat
  rafts1LaunchEven : Bool
  /-- n.º 2 additional SOLAS rafts and n.º 4 ≥ one launching appliance each side -/
  rafts2Cap : Nat
  rafts2LaunchEachSide : Bool
  /-- n.º 5 alternative: SOLAS rafts, simplified/open reversible rafts, rigid buoyant apparatus -/
  altSolasCap : Nat
  altSimplifiedCap : Nat
  altBalsaCap : Nat

/-- Source: DL 191/1998 [anexo] art. 48 n.º 1-4 (vigor 2011-01-23). Lifeboats ≥ 30 %, lifeboats + rafts ≥ 100 %,
additional rafts ≥ 25 %, with launching appliances on each side. -/
def standard48 (c : Coastal48) : Bool :=
  c.lifeboatsEven && covers c.lifeboatCap c.persons 30 && c.persons ≤ c.lifeboatCap + c.rafts1Cap &&
  c.rafts1LaunchEven && covers c.rafts2Cap c.persons 25 && c.rafts2LaunchEachSide

/-- Source: DL 191/1998 [anexo] art. 48 n.º 5 a)-b) (vigor 2011-01-23). Alternative for GT < 500 or lotação < 200:
new vessels SOLAS rafts for 110 % (simplified/open reversible allowed under 3 miles); existing vessels rafts for
100 % (under 3 miles also simplified rafts or rigid buoyant apparatus). -/
def alt48 (c : Coastal48) : Bool :=
  (c.gt < 500 || c.lotacao < 200) &&
    (if c.isNew then
      covers (c.altSolasCap + (if c.under3mi then c.altSimplifiedCap else 0)) c.persons 110
    else
      c.persons ≤ c.altSolasCap + (if c.under3mi then c.altSimplifiedCap + c.altBalsaCap else 0))

/-- Source: DL 191/1998 [anexo] art. 48 n.º 1-5 (vigor 2011-01-23). Compliance: standard regime or the n.º 5
alternative. -/
def coastal48Ok (c : Coastal48) : Bool := standard48 c || alt48 c

/-- The standard regime of art. 48 n.º 1-2 requires at least 125 % total survival-craft capacity. -/
theorem standard48_total_125 (c : Coastal48) (h : standard48 c = true) :
    c.persons * 125 ≤ (c.lifeboatCap + c.rafts1Cap + c.rafts2Cap) * 100 := by
  simp [standard48, covers, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- The n.º 5 alternative is lighter: a new 100-person vessel of GT 400 with 110 rafts complies without lifeboats. -/
theorem alt48_lighter :
    let c : Coastal48 := ⟨400, 150, 100, true, false, 0, true, 0, true, 0, true, 110, 0, 0⟩
    coastal48Ok c = true ∧ standard48 c = false := by decide

/-! ## Art. 50 — coastal maritime-tourism vessels: rescue boats -/

/-- Source: DL 191/1998 [anexo] art. 50 n.º 1-3 (vigor 1900-01-01). Number of rescue boats: 2 (one per side) if
GT ≥ 500, else 1; none for vessels under 24 m meeting the three recovery conditions. -/
def rescue50Required (gt lengthCm : Nat) (recoveryEquip observableFromBridge manoeuvrable : Bool) : Nat :=
  if lengthCm < 2400 && recoveryEquip && observableFromBridge && manoeuvrable then 0
  else if 500 ≤ gt then 2 else 1

/-- Source: DL 191/1998 [anexo] art. 50 n.º 4-5 (vigor 1900-01-01). A boat counts as rescue boat if it meets
chapter 24 (a lifeboat meeting those requirements included), or, under 3 miles, if it is motorised, rigid or
permanently inflated, for at least three persons. -/
def rescue50Qualifies (meetsRescueReqs under3mi motorised rigidOrPermInflated : Bool) (capacity : Nat) : Bool :=
  meetsRescueReqs || (under3mi && motorised && rigidOrPermInflated && 3 ≤ capacity)

/-- Source: DL 191/1998 [anexo] art. 50 n.º 1-2 (vigor 1900-01-01). Qualifying boats on each side satisfy the
requirement (one each side when two are required). -/
def rescue50Ok (required port stbd : Nat) : Bool :=
  if required = 2 then 1 ≤ port && 1 ≤ stbd else required ≤ port + stbd

/-- Cliff at GT 500 for vessels of 24 m or more: one extra rescue boat. -/
theorem rescue50_cliff (l : Nat) (hl : 2400 ≤ l) (a b d : Bool) :
    rescue50Required 499 l a b d = 1 ∧ rescue50Required 500 l a b d = 2 := by
  have : ¬ l < 2400 := by omega
  simp [rescue50Required, this]

/-! ## Art. 51 — coastal maritime-tourism vessels: personal appliances -/

/-- Source: DL 191/1998 [anexo] art. 51 n.º 2-3 (vigor 2011-01-23). Adult lifejackets for 100 %, child lifejackets
for 10 % of persons; with lights when the vessel sails at night. -/
def jackets51Ok (adult child persons : Nat) (nightNav jacketsLit : Bool) : Bool :=
  persons ≤ adult && covers child persons 10 && (!nightNav || jacketsLit)

/-- Source: DL 191/1998 [anexo] art. 51 n.º 7 (vigor 2011-01-23). Operation only between 1 June and 30 September
(months as given by the start and end dates of the operating period, same year). -/
def summerOnly51 (start stop : Law.Date) : Bool :=
  start.y == stop.y && (6 ≤ start.m && start.m ≤ 9) && (6 ≤ stop.m && stop.m ≤ 9)

/-- Source: DL 191/1998 [anexo] art. 51 n.º 4-7 (vigor 2011-01-23). Immersion suits required: rescue-boat crew
(n.º 4) plus three per lifeboat (n.º 5), the latter waived by n.º 6 (fully enclosed lifeboats for all on each side)
or n.º 7 (summer-only operation). -/
def suits51 (rescueCrew lifeboats : Nat) (enclosedEachSideForAll summerOnly : Bool) : Nat :=
  rescueCrew + (if enclosedEachSideForAll || summerOnly then 0 else 3 * lifeboats)

/-- Source: DL 191/1998 [anexo] art. 51 n.º 5-7 (vigor 2011-01-23). Thermal protective aids for lifeboat occupants
without a suit (waived by n.º 6; under n.º 7 the suits go but the aids remain). -/
def aids51 (lifeboatCap lifeboats : Nat) (enclosedEachSideForAll summerOnly : Bool) : Nat :=
  if enclosedEachSideForAll then 0
  else lifeboatCap - (if summerOnly then 0 else 3 * lifeboats)

/-! ## Art. 53 / 68 — line-throwing appliance -/

/-- Source: DL 191/1998 [anexo] art. 53 (vigor 1900-01-01). Coastal maritime-tourism vessels of ≥ 24 m operating
beyond 3 miles need an art. 152 line-throwing appliance. -/
def lineThrower53 (lengthCm : Nat) (beyond3mi : Bool) : Bool := 2400 ≤ lengthCm && beyond3mi

/-- Source: DL 191/1998 [anexo] art. 68 (vigor 1900-01-01). Coastal fishing vessels of ≥ 24 m need an art. 152
line-throwing appliance, wherever they operate. -/
def lineThrower68 (lengthCm : Nat) : Bool := 2400 ≤ lengthCm

/-! ## Art. 55 — local maritime-tourism vessels -/

/-- Source: DL 191/1998 [anexo] art. 55 n.º 2 (vigor 2011-01-23). Adult lifejackets for 100 %, child lifejackets for
10 % of persons. -/
def jackets55Ok (adult child persons : Nat) : Bool := persons ≤ adult && covers child persons 10

/-! ## Art. 58 — deep-sea fishing vessels: survival craft -/

/-- Source: DL 191/1998 [anexo] art. 58 n.º 1-2 (vigor 1900-01-01). Survival craft evenly on both sides each for all
persons; or free-fall stern lifeboat(s) for all plus SOLAS rafts on each side for all, with launching appliances on
at least one side. -/
def deepSea58Ok (persons : Nat) (even : Bool) (capPort capStbd : Nat)
    (freeFallCap raftPort raftStbd : Nat) (raftLaunchOneSide : Bool) : Bool :=
  (even && persons ≤ capPort && persons ≤ capStbd) ||
    (persons ≤ freeFallCap && persons ≤ raftPort && persons ≤ raftStbd && raftLaunchOneSide)

/-- Source: DL 191/1998 [anexo] art. 58 n.º 3 (vigor 1900-01-01). Davit launching (fully loaded) needed when the
embarkation deck is more than 4,5 m above the lightship waterline, except for float-free rafts. -/
def davits58Required (freeboardMm : Nat) (floatFreeRaft : Bool) : Bool := 4500 < freeboardMm && !floatFreeRaft

/-! ## Art. 61 — deep-sea fishing vessels: personal appliances -/

/-- Source: DL 191/1998 [anexo] art. 61 n.º 1 (vigor 2011-01-23). Lifebuoys: 8 if L ≥ 75 m, 6 if 45 ≤ L < 75 m,
4 if L < 45 m. -/
def buoys61 (lengthCm : Nat) : Nat :=
  if 7500 ≤ lengthCm then 8 else if 4500 ≤ lengthCm then 6 else 4

theorem buoys61_mono (a b : Nat) (h : a ≤ b) : buoys61 a ≤ buoys61 b := by
  unfold buoys61; repeat' split
  all_goals omega

/-- Source: DL 191/1998 [anexo] art. 61 n.º 4 (vigor 2011-01-23). Line length (cm), main reading: twice the stowage
height above the lightship waterline, or 30 m if longer. -/
def line61 (heightCm : Nat) : Nat := max (2 * heightCm) 3000

/-- Alternative reading of art. 61 n.º 4: 30 m if 30 m exceeds the height itself, else twice the height. -/
def line61Alt (heightCm : Nat) : Nat := if heightCm < 3000 then 3000 else 2 * heightCm

theorem line61_readings_differ (h : Nat) : line61 h ≠ line61Alt h ↔ 1500 < h ∧ h < 3000 := by
  unfold line61 line61Alt
  by_cases h1 : h < 3000 <;> simp [h1, Nat.max_def] <;> omega

/-- Source: DL 191/1998 [anexo] art. 61 n.º 1-5 (vigor 2011-01-23). Lifebuoy fit-out: count per length, ≥ half with
self-igniting lights (art. 73), ≥ 2 lit ones with smoke signals (art. 74) bridge-released if L ≥ 45 m, one with a
buoyant line (art. 75) per side of the required length, lifejackets for 100 %. -/
def personal61Ok (lengthCm heightCm persons : Nat) (buoys lit smokeLit : Nat) (mobFromBridge : Bool)
    (linePortCm lineStbdCm jackets : Nat) : Bool :=
  buoys61 lengthCm ≤ buoys && buoys ≤ 2 * lit && lit ≤ buoys && 2 ≤ smokeLit && smokeLit ≤ lit &&
    (lengthCm < 4500 || mobFromBridge) &&
    line61 heightCm ≤ linePortCm && line61 heightCm ≤ lineStbdCm && persons ≤ jackets

/-- Source: DL 191/1998 [anexo] art. 61 n.º 6 (vigor 2011-01-23). Suits for the rescue-boat crew plus persons not
accommodated in lifeboats, davit-launched rafts or equivalently launched dry-boarding rafts. -/
def suits61n6 (rescueCrew persons dryCap : Nat) : Nat := rescueCrew + (persons - dryCap)

/-- Source: DL 191/1998 [anexo] art. 61 n.º 7-8, 10 (vigor 2011-01-23). Three suits per lifeboat unless waived by
n.º 8 (enclosed lifeboats for all on each side, or free-fall for all) or n.º 10 (tropics). -/
def suits61n7 (lifeboats : Nat) (n8Waiver tropics : Bool) : Nat :=
  if n8Waiver || tropics then 0 else 3 * lifeboats

/-- Source: DL 191/1998 [anexo] art. 61 n.º 6-10 (vigor 2011-01-23). Total suits: n.º 7 suits count towards n.º 6
(n.º 9), so the maximum; none in the tropics (n.º 10). -/
def suits61 (rescueCrew persons dryCap lifeboats : Nat) (n8Waiver tropics : Bool) : Nat :=
  if tropics then 0 else max (suits61n6 rescueCrew persons dryCap) (suits61n7 lifeboats n8Waiver tropics)

/-- Source: DL 191/1998 [anexo] art. 61 n.º 7-8 (vigor 2011-01-23). Thermal aids for lifeboat occupants without a
n.º 7 suit; waived by n.º 8. -/
def aids61 (lifeboatCap lifeboats : Nat) (n8Waiver tropics : Bool) : Nat :=
  if n8Waiver then 0 else lifeboatCap - suits61n7 lifeboats n8Waiver tropics

/-- Sum reading vs. max reading of n.º 9: they differ whenever both n.º 6 and n.º 7 demand suits. -/
theorem suits61_readings_differ (c p d l : Nat) (h6 : 0 < suits61n6 c p d) (hl : 0 < l) :
    suits61 c p d l false false < suits61n6 c p d + suits61n7 l false false := by
  simp only [suits61, suits61n7, Bool.or_false, if_false, Bool.false_eq_true]
  simp only [Nat.max_def]; split <;> omega

/-! ## Art. 64 — coastal fishing vessels: survival craft -/

/-- Source: DL 191/1998 [anexo] art. 64 n.º 1, 3 (vigor 2011-01-23). L ≥ 24 m: SOLAS rafts for 100 % on each side
(existing vessels: 100 % in total if transferable to either side); L < 12 m: SOLAS raft(s) or simplified inflatable
rafts for all (main reading: capacity for all in both branches); 12–24 m: no rule left (n.º 2 revoked). -/
def coastal64Ok (lengthCm persons : Nat) (existing transferable : Bool)
    (solasPort solasStbd simplifiedCap : Nat) : Bool :=
  if 2400 ≤ lengthCm then
    (persons ≤ solasPort && persons ≤ solasStbd) ||
      (existing && transferable && persons ≤ solasPort + solasStbd)
  else if lengthCm < 1200 then
    persons ≤ solasPort + solasStbd || persons ≤ simplifiedCap
  else true

/-- Literal reading of n.º 3 a): any SOLAS raft suffices for L < 12 m. -/
def coastal64SmallLiteral (persons solasCap simplifiedCap : Nat) : Bool :=
  0 < solasCap || persons ≤ simplifiedCap

theorem small64_readings_differ :
    coastal64Ok 1000 8 false false 4 0 0 = false ∧ coastal64SmallLiteral 8 4 0 = true := by decide

theorem coastal64_mid_length_unregulated (l p : Nat) (hl : 1200 ≤ l) (hu : l < 2400) (e t : Bool) :
    coastal64Ok l p e t 0 0 0 = true := by
  have h1 : ¬ 2400 ≤ l := by omega
  have h2 : ¬ l < 1200 := by omega
  simp [coastal64Ok, h1, h2]

/-! ## Art. 66 — coastal fishing vessels: lifejackets -/

/-- Source: DL 191/1998 [anexo] art. 66 n.º 2, 4 (vigor 2011-01-23). Lifejackets for 100 %, stowed accessibly with
location marked by approved signs. -/
def jackets66Ok (jackets persons : Nat) (accessible marked : Bool) : Bool :=
  persons ≤ jackets && accessible && marked

/-! ## Art. 70 — local fishing vessels -/

/-- Source: DL 191/1998 [anexo] art. 70 n.º 1-5 (vigor 2011-01-23). Decked local fishing vessels: lit lifebuoy
(not if no night navigation) and lifebuoy with ≥ 30 m line; all local fishing: lifejackets (or approved personal
flotation aids under portaria) for 100 %, worn by everyone during operation. -/
def local70Ok (decked nightNav lightBuoy : Bool) (lineBuoyLineM : Option Nat)
    (jackets approvedAids persons : Nat) (inOperation allWearing : Bool) : Bool :=
  (!decked || ((!nightNav || lightBuoy) &&
      (match lineBuoyLineM with | some l => 30 ≤ l | none => false))) &&
    persons ≤ jackets + approvedAids && (!inOperation || allWearing)

/-! ## Art. 72–75 — lifebuoys -/

structure Lifebuoy where
  outerMm : Nat
  innerMm : Nat
  inherentBuoyancy : Bool          -- b) no loose granulated material / inflatable chamber
  ironSupportedG : Nat              -- c) iron weight supported 24 h in fresh water
  massG : Nat
  fireOk : Bool                     -- e) 2 s flame test
  dropTestM : Nat                   -- f) drop height passed
  sufficientForMob : Bool           -- g) heavy enough for the MOB quick-release
  grablineGaugeTenthMm : Nat
  grablineDiameterMm : Nat
  grablineFourPoints : Bool
  marked : Bool                     -- i) ship name and port

/-- Source: DL 191/1998 [anexo] art. 72 a)-i) (vigor 1900-01-01). Lifebuoy requirements. -/
def lifebuoy72Ok (b : Lifebuoy) : Bool :=
  b.outerMm ≤ 800 && 400 ≤ b.innerMm && b.inherentBuoyancy && 14500 ≤ b.ironSupportedG &&
    2500 ≤ b.massG && b.fireOk && 30 ≤ b.dropTestM && (4000 ≤ b.massG || b.sufficientForMob) &&
    95 ≤ b.grablineGaugeTenthMm && 4 * b.outerMm ≤ b.grablineDiameterMm && b.grablineFourPoints && b.marked

/-- A compliant lifebuoy's ring is at most 200 mm wide on each side (outer − inner ≤ 400 mm). -/
theorem lifebuoy72_ring_width (b : Lifebuoy) (h : lifebuoy72Ok b = true) : b.outerMm - b.innerMm ≤ 400 := by
  simp [lifebuoy72Ok, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Source: DL 191/1998 [anexo] art. 73 a)-d) (vigor 1900-01-01). Self-igniting light: not extinguished by water,
≥ 2 cd continuous or ≥ 50 flashes/min at corresponding intensity, ≥ 2 h, survives the 30 m drop test. -/
def buoyLight73Ok (waterproof : Bool) (continuousMcd flashesPerMin : Nat) (flashIntensityOk : Bool)
    (durationMin dropTestM : Nat) : Bool :=
  waterproof && (2000 ≤ continuousMcd || (50 ≤ flashesPerMin && flashIntensityOk)) &&
    120 ≤ durationMin && 30 ≤ dropTestM

/-- Source: DL 191/1998 [anexo] art. 75 a)-c) (vigor 1900-01-01). Buoyant lifeline: non-kinking, ≥ 8 mm diameter,
≥ 5 kN breaking strength. -/
def lifeline75Ok (nonKinking : Bool) (diameterMm breakingN : Nat) : Bool :=
  nonKinking && 8 ≤ diameterMm && 5000 ≤ breakingN

/-! ## Art. 76–78 — lifejackets -/

structure Lifejacket where
  forAdult : Bool
  fireOk : Bool                 -- n.º 1
  donSeconds : Nat              -- n.º 2 a), unaided
  reversibleOrFoolproof : Bool  -- n.º 2 b)
  comfortable : Bool            -- n.º 2 c)
  jumpM10 : Nat                 -- n.º 2 d) jump height passed, decimetres
  mouthClearanceMm : Nat        -- n.º 3 a)
  torsoAngleDeg : Nat           -- n.º 3 a)
  turnSeconds : Nat             -- n.º 3 b), strict "< 5 s"
  buoyancyDn : Nat              -- n.º 4, decinewtons
  buoyancyAfter24hDn : Nat
  swimAndBoard : Bool           -- n.º 5
  whistle : Bool                -- n.º 6

/-- Source: DL 191/1998 [anexo] art. 76 n.º 4 (vigor 2011-01-23). Buoyancy ≥ 150 N (adult) or ≥ 66,7 N (child),
losing at most 5 % after 24 h in fresh water. -/
def buoyancy76Ok (forAdult : Bool) (initialDn afterDn : Nat) : Bool :=
  (if forAdult then 1500 else 667) ≤ initialDn && afterDn ≤ initialDn && 20 * (initialDn - afterDn) ≤ initialDn

/-- Source: DL 191/1998 [anexo] art. 76 n.º 1-6 (vigor 2011-01-23). Lifejacket requirements: fire test, donning
in under a minute, reversible, comfortable, 4,5 m jump, mouth ≥ 120 mm clear at 20°–50°, turning in under 5 s,
buoyancy (n.º 4), swim and board, whistle. -/
def lifejacket76Ok (j : Lifejacket) : Bool :=
  j.fireOk && j.donSeconds < 60 && j.reversibleOrFoolproof && j.comfortable && 45 ≤ j.jumpM10 &&
    120 ≤ j.mouthClearanceMm && 20 ≤ j.torsoAngleDeg && j.torsoAngleDeg ≤ 50 && j.turnSeconds < 5 &&
    buoyancy76Ok j.forAdult j.buoyancyDn j.buoyancyAfter24hDn && j.swimAndBoard && j.whistle

/-- A compliant adult lifejacket keeps at least 142,5 N after 24 h immersion. -/
theorem adult76_after_24h (i a : Nat) (h : buoyancy76Ok true i a = true) : 2850 ≤ 2 * a := by
  simp [buoyancy76Ok, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Source: DL 191/1998 [anexo] art. 77 a)-e) (vigor 1900-01-01). Inflatable lifejacket: ≥ 2 chambers, automatic
inflation on submersion after one manual action or oral inflation, art. 76 n.º 2, 3, 5 met with one chamber lost,
n.º 4 met after automatic inflation, n.º 1 met. -/
def inflatable77Ok (chambers : Nat) (autoOrOral oneChamberLostOk : Bool)
    (forAdult : Bool) (autoInflDn afterDn : Nat) (fireOk : Bool) : Bool :=
  2 ≤ chambers && autoOrOral && oneChamberLostOk && buoyancy76Ok forAdult autoInflDn afterDn && fireOk

/-- Source: DL 191/1998 [anexo] art. 77 f) (vigor 1900-01-01). Servicing at manufacturer-approved stations every 12
months, extendable up to 17 months by the DGPNTM on a reasoned request. -/
def service77Ok (monthsSinceService : Nat) (dgpntmExtension : Bool) : Bool :=
  monthsSinceService ≤ 12 || (dgpntmExtension && monthsSinceService ≤ 17)

theorem service77_bounds (m : Nat) (e : Bool) (h : service77Ok m e = true) :
    m ≤ 17 ∧ (12 < m → e = true) := by
  cases e <;> simp [service77Ok] at h ⊢ <;> omega

/-- Source: DL 191/1998 [anexo] art. 78 n.º 1-2 (vigor 1900-01-01). Lifejacket light: ≥ 0,75 cd for ≥ 8 h, visible
over the upper hemisphere; if flashing, also manual switch, lens/reflector and ≥ 50 flashes/min at ≥ 0,75 cd. -/
def jacketLight78Ok (intensityMcd durationMin : Nat) (visible flashing manualSwitch lens : Bool)
    (flashesPerMin flashMcd : Nat) : Bool :=
  750 ≤ intensityMcd && 480 ≤ durationMin && visible &&
    (!flashing || (manualSwitch && lens && 50 ≤ flashesPerMin && 750 ≤ flashMcd))

/-! ## Art. 79–80 — immersion suits -/

/-- Source: DL 191/1998 [anexo] art. 79 n.º 1-5 (vigor 1900-01-01). Immersion suit: unpack and don unaided in under
2 min, 2 s fire test, full cover, leg air minimised, watertight after a ≥ 4,5 m jump; if worn with a lifejacket,
ladder ≥ 5 m, tasks, no injury from a 4,5 m jump, swim/board, worn under the jacket; if self-floating, light (art. 78)
and whistle. -/
def suit79Ok (donSeconds fireSeconds : Nat) (fullCover legAir : Bool) (watertightJumpM10 : Nat)
    (withJacket : Bool) (ladderM10 : Nat) (tasks noInjury swimBoard underJacket : Bool)
    (selfFloating light whistle : Bool) : Bool :=
  donSeconds < 120 && 2 ≤ fireSeconds && fullCover && legAir && 45 ≤ watertightJumpM10 &&
    (!withJacket || (50 ≤ ladderM10 && tasks && noInjury && swimBoard && underJacket)) &&
    (!selfFloating || (light && whistle))

/-- Source: DL 191/1998 [anexo] art. 80 n.º 1-3 (vigor 1900-01-01). Insulated immersion suit: warm-clothing
instructions; body-temperature drop ≤ 2 °C after 1 h in 5 °C calm water (n.º 1) and after 5 h in 0–2 °C water
(n.º 2), each after a ≥ 4,5 m jump; can write with a pencil after 1 h. Drops in tenths of a degree. -/
def thermalSuit80Ok (instructions : Bool) (drop1hAt5C drop5hAt0to2C jumpM10 : Nat) (canWrite : Bool) : Bool :=
  instructions && drop1hAt5C ≤ 20 && drop5hAt0to2C ≤ 20 && 45 ≤ jumpM10 && canWrite

/-! ## Art. 83–84 — pyrotechnic signals -/

/-- Source: DL 191/1998 [anexo] art. 83 n.º 1-2 (vigor 1900-01-01). Parachute signal: watertight case, printed
instructions, integral ignition, safe; altitude ≥ 300 m, red, ≥ 30 000 cd, burns without damaging the parachute,
≥ 40 s, descent ≤ 5 m/s. -/
def parachute83Ok (casing instructions ignition safe red parachuteIntact : Bool)
    (altitudeM intensityCd burnSeconds descentCmS : Nat) : Bool :=
  casing && instructions && ignition && safe && 300 ≤ altitudeM && red && 30000 ≤ intensityCd &&
    parachuteIntact && 40 ≤ burnSeconds && descentCmS ≤ 500

/-- Source: DL 191/1998 [anexo] art. 84 n.º 1-2 (vigor 1900-01-01). Hand flare: watertight case, instructions,
integral ignition, no danger from residues; red, ≥ 15 000 cd, ≥ 1 min, keeps burning 10 s submerged at 100 mm. -/
def handFlare84Ok (casing instructions ignition safe red : Bool)
    (intensityCd burnSeconds submergedSecondsAt100mm : Nat) : Bool :=
  casing && instructions && ignition && safe && red && 15000 ≤ intensityCd && 60 ≤ burnSeconds &&
    10 ≤ submergedSecondsAt100mm

end Law.Acts.DL_191_1998.P026
