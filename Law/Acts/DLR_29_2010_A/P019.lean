import Law.Common
import Law.Prazos.Counting

/-!
# DLR 29/2010/A (Azores): regime of fishing in the Region, articles 20-97 (batch 019)

## Articles formalized
* 20: prohibited fishing methods (trawl, gillnet deeper than 30 m, drift gillnet, multi-panel gillnet) and
  practices; further prohibitions by portaria are an input.
* 25: sanitary bans; the immediate ban by the maritime authority lapses unless confirmed within 30 days.
* 27, 28, 30: marking of drifting and horizontally anchored gear (buoy spacing 2 miles / 1 mile, lights at most
  2 miles apart, supplementary buoy 70-100 m from the end buoy, end-buoy marking by compass direction, colours,
  mast height, flag size, light range).
* 33: conduct of regional vessels (one-third-mile clearance from fixed gear, forbidden acts and their exceptions,
  liability for gear lost by interference unless that gear was unidentified).
* 42: which activities need an annual licence; validity of prior authorisations and licences (12 months unless
  another period is fixed); conditions for exceptional licences.
* 44, 45, 46: licensing calendar (31 August, 30-day grace, late requests rejected unless justified by 15 December
  and accepted; tacit renewal unless refused by 30 November; 90 days for n.º 4/7 requests; emission within 15 days,
  renewed licences by 30 November, collection by 31 December, annulment if not collected by 31 January).
* 48: inspection at least once every two years, "na medida do possível" (a `Bool`).
* 53, 54, 57, 58, 59: classification requirements and operating areas of local, coastal and offshore vessels.
* 65, 70: 30-day deadlines in the safe-manning procedure.
* 75, 80, 88, 91, 95, 97: maritime registration (age, parental authorisation), suspension and its lifting, validity
  of cédulas (10 years) and fitness certificates (2 years, 1 year under 18 or over 50, extension to the end of the
  voyage), exercise of a previously held category, categories and the three-year limit for marinheiro praticante.

## Modelling choices and readings
* Art. 48 («uma vez em cada dois anos») and art. 97 n.º 3 (a stay «limitada a um período de três
  anos») are read from date to date (DL 47344/1966 [anexo] art. 279 c)): broken from the day after
  the one on which the years end. Neither last day moves from a Sunday or holiday.
* Distances in metres; a "milha" is read as the nautical mile, 1 852 m (a unit convention, not a statute number).
* Dates use `Law.Date`. For the licensing calendar the year-independent facts are proved on a day offset counted
  from 31 August (September 30 + October 31 + November 30 days, so 30 November is offset 91), and checked on
  concrete dates with `Law.Date.addDays`.
* 45 n.º 2: the start of the 90 days is not stated; read as the filing of the request. Days are calendar days; any
  counting that skips days (e.g. business days) only moves the deadline later, which strengthens `art45_conflict`.
* 75 n.º 2: "maiores de 16 anos" read as having completed 16 (age in completed years ≥ 16), consistent with n.º 3 c)
  ("maior de 16 anos e menor de 18"). 91 n.º 2: "com mais de 50 anos" read as completed age > 50; the other reading
  (any day after the 50th birthday) is not modelled.
* 57, 58: engine power is in watts; 1 cv (metric horsepower) = 735.49875 W. The limits "100 cv ou 75 kW" and
  "60 cv ou 45 kW" are not equal quantities; the readings (cv limit, kW limit) are both modelled.
* 80 n.º 1: "não exerça a actividade ... pelo menos um ano, durante os últimos cinco anos" read as fewer than 12
  months of activity in the last 60 months.
* Judgment facts ("na medida do possível", "força maior", "não seja possível desprendê-las de outro modo",
  "susceptíveis de prejudicar o meio marinho") are `Bool` inputs.

## Findings
* 45 n.º 1 vs n.º 2 (`art45_conflict`, `art45_ontime_consistent`; depends on the reading): n.º 1
  makes renewal tacit unless refused by 30 November; n.º 2 gives the department 90 days to notify
  for requests under 44 n.º 4 and 7, which are the renewal requests themselves. For any request
  filed in the n.º 7 grace window after 1 September the 90 days end after 30 November. If both
  periods apply to it, the department may refuse after the date on which n.º 1 deems the licence
  renewed. If n.º 2 is the special rule for those requests, it displaces 30 November and there is no
  conflict between the two; what is left is the 30 November emission date of 46 n.º 2 b).
* 57 b) / 58 n.º 1 b) (`local_power_readings_differ`, `coastal_power_readings_differ`; depends on
  the reading): the two numbers in "100 cv ou 75 kW" and in "60 cv ou 45 kW" are not the same power
  (100 cv ≈ 73.55 kW, 60 cv ≈ 44.13 kW). If they state one limit in two units, the outcome depends
  on the unit, and nothing says which one prevails: an engine of 74 kW is within the local
  closed-deck limit in kW but not in cv, and one of 44.5 kW meets the coastal minimum in cv but not
  in kW. If «ou» lets either measure suffice, both engines qualify and the defect disappears. No
  definition encodes this second reading.

## Notes (not findings)
* 57/58/59 classes overlap (a 30 m vessel of GT 150 meets both coastal and offshore requirements:
  `coastal_offshore_overlap`) and leave gaps (a ≤ 9 m closed-deck vessel above 100 cv / 75 kW, or a vessel over
  33 m with GT ≤ 100, meets none: `unclassifiable_small_powerful`). Art. 52 classifies by authorised area, so the
  overlap is resolved by assignment; the gaps simply mean such vessels do not qualify.
* 58 n.º 2 lets an open-deck vessel of 9-14 m that fails coastal safety rules be local with up to 30 miles, while
  an open-deck local vessel of ≤ 9 m has 6 miles (53 n.º 1 a)): `reclassified_open_deck_farther` (explicit choice).
* 28 a): the end-buoy rule splits the eight directions into W, NW, N, SW (double marking) and E, SE, S, NE (single);
  the two ends of any gear always get different markings (`ends_differ`).

## Left out
Organisational parts: authorities competent (44 n.º 1-3, 46 n.º 1 and 3, 80 n.º 4), portaria powers (20 n.º 3, 44
n.º 9, 53 n.º 4, 54 n.º 4-8, 97 n.º 4), document lists of 65 n.º 2 and 75 n.º 3 (modelled only as completeness
flags), the reference to false declarations (44 n.º 10) and the shared-management agreements (42 n.º 3-4).
-/

namespace Law.Acts.DLR_29_2010_A.P019

open Law

/-- A nautical mile in metres (unit convention). -/
def mile : Nat := 1852

/-! ## Article 20 -/

/-- Fishing method or practice used, as far as art. 20 is concerned. -/
structure Method where
  trawl : Bool
  gillnet : Bool
  gillnetDepthM : Nat
  gillnetDrift : Bool
  gillnetPanels : Nat
  diversHerdingFish : Bool
  firearmsExplosivesPoisonElectric : Bool
  /-- "objectos ou substâncias susceptíveis de prejudicar o meio marinho" thrown to sea. -/
  harmfulDumping : Bool
  /-- Further prohibition by portaria under n.º 3. -/
  bannedByPortaria : Bool

/-- Source: DLR 29/2010/A [decreto] art. 20 n.º 1 (vigor 1900-01-01). Prohibited methods in the Mar dos Açores:
trawl, gillnet deeper than 30 m, drift gillnet, gillnet of more than one panel. -/
def prohibitedMethod (m : Method) : Bool :=
  m.trawl || (m.gillnet && (m.gillnetDepthM > 30 || m.gillnetDrift || m.gillnetPanels > 1))

/-- Source: DLR 29/2010/A [decreto] art. 20 n.º 2 e 3 (vigor 1900-01-01). Prohibited practices, plus anything
banned by portaria. -/
def prohibited (m : Method) : Bool :=
  prohibitedMethod m || m.diversHerdingFish || m.firearmsExplosivesPoisonElectric || m.harmfulDumping
    || m.bannedByPortaria

/-- A single-panel set gillnet at exactly 30 m is allowed; at 31 m it is not. -/
theorem gillnet_30m_cliff (m : Method) (h1 : m.gillnet = true) (h2 : m.gillnetDrift = false)
    (h3 : m.gillnetPanels ≤ 1) (h4 : m.trawl = false) :
    prohibitedMethod m = decide (m.gillnetDepthM > 30) := by
  unfold prohibitedMethod
  simp [h1, h2, h4, Nat.not_lt.mpr h3]

/-! ## Article 25 -/

/-- Source: DLR 29/2010/A [decreto] art. 25 n.º 2 e 3 (vigor 1900-01-01). An immediate ban by the maritime
authority made on day `start` is temporary: it is in force on day `t ≥ start` if `t` is within the 30 days that
follow, or if the member of Government confirmed it within those 30 days. Days are day numbers. -/
def immediateBanInForce (start t : Nat) (confirmedOn : Option Nat) : Bool :=
  decide (start ≤ t) &&
    (decide (t ≤ start + 30) ||
      match confirmedOn with
      | some c => decide (start ≤ c ∧ c ≤ start + 30)
      | none => false)

/-- Without confirmation within 30 days the ban lapses. -/
theorem immediateBan_lapses (start t : Nat) (h : t > start + 30) :
    immediateBanInForce start t none = false := by
  simp [immediateBanInForce]; omega

/-- A late confirmation (after the 30 days) does not keep the ban alive. -/
theorem immediateBan_late_confirmation (start t c : Nat) (h : t > start + 30) (hc : c > start + 30) :
    immediateBanInForce start t (some c) = false := by
  simp [immediateBanInForce]; omega

/-! ## Articles 27, 28, 30 -/

/-- Consecutive gaps of a sorted list of positions are all at most `lim`. -/
def gapsOk (lim : Nat) : List Nat → Bool
  | a :: b :: rest => decide (b - a ≤ lim) && decide (a ≤ b) && gapsOk lim (b :: rest)
  | _ => true

/-- Buoy layout along a gear of length `len` (metres): positions sorted from one end. An end tied to the vessel
need not be marked. -/
def layoutOk (lim len : Nat) (buoys : List Nat) (startTied endTied : Bool) : Bool :=
  let pts := (if startTied then [0] else []) ++ buoys ++ (if endTied then [len] else [])
  (startTied || buoys.head? == some 0) && (endTied || buoys.getLast? == some len) &&
    gapsOk lim pts && pts.all (· ≤ len)

/-- Source: DLR 29/2010/A [decreto] art. 27 n.º 1 e 2 (vigor 1900-01-01). Drifting long-lines: buoys at each
end (unless tied to the vessel) and at intervals not over 2 miles. -/
def driftingMarkingOk (len : Nat) (buoys : List Nat) (startTied endTied : Bool) : Bool :=
  layoutOk (2 * mile) len buoys startTied endTied

/-- Source: DLR 29/2010/A [decreto] art. 28 n.º 1, 2 e 3 (vigor 1900-01-01). Horizontally anchored gear: buoys at
each end (unless tied) and at intervals not over 1 mile; lights (both ends and the lit intermediate buoys) such
that consecutive lights are never more than 2 miles apart. -/
def anchoredMarkingOk (len : Nat) (buoys lights : List Nat) (startTied endTied : Bool) : Bool :=
  layoutOk mile len buoys startTied endTied && layoutOk (2 * mile) len lights startTied endTied &&
    lights.all (buoys.contains ·)

/-- Source: DLR 29/2010/A [decreto] art. 28 n.º 4 (vigor 1900-01-01). A supplementary buoy is placed 70 m to
100 m from an end buoy. -/
def supplementaryBuoyOk (distM : Nat) : Bool := decide (70 ≤ distM ∧ distM ≤ 100)

/-- A 2-mile anchored gear with buoys at 0, 1 and 2 miles may light only its two ends. -/
example : anchoredMarkingOk 3704 [0, 1852, 3704] [0, 3704] false false = true := by decide
/-- The same layout is too sparse at 3 miles without an intermediate light. -/
example : anchoredMarkingOk 5556 [0, 1852, 3704, 5556] [0, 5556] false false = false := by decide

/-- Compass direction of a gear end. -/
inductive Dir | n | ne | e | se | s | sw | w | nw
  deriving DecidableEq, Repr

def Dir.opposite : Dir → Dir
  | .n => .s | .ne => .sw | .e => .w | .se => .nw | .s => .n | .sw => .ne | .w => .e | .nw => .se


/-- Day/night marking of a buoy: number of flag-or-reflector items by day, lights by night. -/
structure Marking where
  dayItems : Nat
  nightLights : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 28 n.º 1 a) (vigor 1900-01-01). End buoys: W, N, SW, NW ends carry two
flags (or flag and radar reflector) by day and two lights by night; E, S, SE, NE ends one and one. -/
def endBuoyMarking : Dir → Marking
  | .w | .n | .sw | .nw => ⟨2, 2⟩
  | .e | .s | .se | .ne => ⟨1, 1⟩

/-- The two ends of any gear are always marked differently. -/
theorem ends_differ : ∀ d : Dir, endBuoyMarking d ≠ endBuoyMarking d.opposite := by
  intro d; cases d <;> decide

/-- Kind of buoy, for the flag colour of art. 30 d). -/
inductive BuoyKind | anchoredHorizontalEnd | anchoredVertical | driftEnd | intermediate
  deriving DecidableEq, Repr

inductive Colour | orange | redYellowVertical | yellow | white
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 30 d) (vigor 1900-01-01). Flag colours. -/
def flagColour : BuoyKind → Colour
  | .anchoredHorizontalEnd => .orange
  | .anchoredVertical => .redYellowVertical
  | .driftEnd => .yellow
  | .intermediate => .white

/-- Physical characteristics checked by art. 30. -/
structure Signal where
  endBuoyRedAndMarked : Bool
  mastHeightCm : Nat
  flagSquare : Bool
  flagSideCm : Nat
  reflectorApprovedOmni : Bool
  lightWhite : Bool
  lightRangeM : Nat

/-- Source: DLR 29/2010/A [decreto] art. 30 a), b), c), d) e e) (vigor 1900-01-01). End and single buoys red and
marked with the vessel's identification; masts at least 2 m above the buoy; square flags of at least 50 cm; radar
reflectors of approved material reflecting from every azimuth; white lights visible at least 2 miles. -/
def signalOk (s : Signal) : Bool :=
  s.endBuoyRedAndMarked && decide (s.mastHeightCm ≥ 200) && s.flagSquare && decide (s.flagSideCm ≥ 50) &&
    s.reflectorApprovedOmni && s.lightWhite && decide (s.lightRangeM ≥ 2 * mile)

/-! ## Article 33 -/

/-- Source: DLR 29/2010/A [decreto] art. 33 n.º 1 c) (vigor 1900-01-01). Vessels using moving gear keep a
clearance of not less than one third of a mile from fixed gear. -/
def clearanceOk (distM : Nat) : Bool := decide (3 * distM ≥ mile)

/-- Acts relevant to art. 33 n.º 2. -/
structure Conduct where
  anchorOrHoverOnGrounds : Bool
  interferesWithFishing : Bool
  ownFishingNeed : Bool
  forceMajeure : Bool
  dumpsHarmful : Bool
  explosivesForFishing : Bool
  cutsOthersNet : Bool
  cutsOthersLine : Bool
  entangledInOwn : Bool
  consent : Bool
  noOtherWay : Bool
  touchesOthersGear : Bool
  rescue : Bool

/-- Source: DLR 29/2010/A [decreto] art. 33 n.º 2 a) a f) (vigor 1900-01-01). Forbidden acts with their exceptions:
anchoring or hovering that interferes (unless own fishing need or force majeure); harmful dumping (unless force
majeure); explosives for fishing (no exception); cutting entangled nets or lines of others (unless consent or no
other way); cutting, hooking, lifting or tying to gear of others (unless the d)/e) cases or rescue). -/
def forbidden (c : Conduct) : Bool :=
  (c.anchorOrHoverOnGrounds && c.interferesWithFishing && !c.ownFishingNeed && !c.forceMajeure) ||
  (c.dumpsHarmful && !c.forceMajeure) ||
  c.explosivesForFishing ||
  ((c.cutsOthersNet || c.cutsOthersLine) && c.entangledInOwn && !c.consent && !c.noOtherWay) ||
  (c.touchesOthersGear && !(c.entangledInOwn && (c.consent || c.noOtherWay)) && !c.rescue)

/-- Force majeure never excuses carrying explosives for fishing. -/
theorem explosives_no_exception (c : Conduct) (h : c.explosivesForFishing = true) : forbidden c = true := by
  simp [forbidden, h]

/-- Source: DLR 29/2010/A [decreto] art. 33 n.º 3 e) (vigor 1900-01-01). A vessel that caused the loss of
another's gear is liable for all damage, except where that gear was not identified as the regulation requires. -/
def liableForLostGear (causedLoss gearIdentified : Bool) : Bool := causedLoss && gearIdentified

/-- Source: DLR 29/2010/A [decreto] art. 33 n.º 3 d) (vigor 1900-01-01). Gear lost and not recovered must be
reported to the maritime authority of the first port entered. -/
def mustReportLoss (lost recovered : Bool) : Bool := lost && !recovered

/-! ## Article 42 -/

/-- Situation of a fishing activity. -/
inductive Activity
  | inFishingTerritory          -- n.º 1
  | regionalVesselMarAcores     -- n.º 2
  | regionalVesselOutside       -- n.º 3
  | nationalNonRegionalBetween  -- n.º 4
  | noVesselMarAcores           -- n.º 5
  deriving DecidableEq, Repr

/-- How an activity is licensed. -/
inductive Licensing | annual | annualOrAgreement | agreement
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 42 n.º 1 a 5 (vigor 2020-04-14). Annual licence from the regional member
of Government, except outside the Mar dos Açores (annual licence or a shared-management agreement) and for national
vessels not registered in the Region between the territory and the Mar limits (agreement only). -/
def licensing : Activity → Licensing
  | .inFishingTerritory | .regionalVesselMarAcores | .noVesselMarAcores => .annual
  | .regionalVesselOutside => .annualOrAgreement
  | .nationalNonRegionalBetween => .agreement

/-- Source: DLR 29/2010/A [decreto] art. 42 n.º 6 e 7 (vigor 2020-04-14). Validity in months of a prior
authorisation or of a licence: 12, unless another period is fixed for certain gear (for prior authorisations only a
shorter one). -/
def validityMonths (priorAuthorisation : Bool) (fixed : Option Nat) : Nat :=
  match fixed with
  | none => 12
  | some p => if priorAuthorisation then min p 12 else p

/-- Source: DLR 29/2010/A [decreto] art. 42 n.º 8 (vigor 2020-04-14). Exceptional licence (any validity, revocable):
a qualifying purpose (scientific collection, experimentation, restocking, aquaculture or aquariums, or a similar
one, "nomeadamente"), controlled by the department and supervised by a recognised scientific entity. -/
def exceptionalLicenceOk (qualifyingPurpose controlled supervised : Bool) : Bool :=
  qualifyingPurpose && controlled && supervised

/-! ## Articles 44, 45, 46 -/

/-- Kind of licence request. -/
inductive Request | first | anyTime | renewal
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 44 n.º 3, 4, 6, 7 e 8 (vigor 1900-01-01). Whether a request filed on
`filed` (in the licensing year `y`) is admissible: first licensing and the 42 n.º 5 / n.º 8 licences at any time;
other requests by 31 August or in the 30 following days (to 30 September); a later one is rejected unless a
justification is presented by 15 December and accepted. -/
def admissible (k : Request) (y : Nat) (filed : Date) (justifiedOn : Option Date) (accepted : Bool) : Bool :=
  match k with
  | .first | .anyTime => true
  | .renewal =>
    decide (filed ≤ ⟨y, 9, 30⟩) ||
      match justifiedOn with
      | some j => decide (j ≤ ⟨y, 12, 15⟩) && accepted
      | none => false

/-- The 30-day grace period after 31 August ends on 30 September. -/
example : Date.addDays ⟨2026, 8, 31⟩ 30 = ⟨2026, 9, 30⟩ := by decide

/-- Source: DLR 29/2010/A [decreto] art. 45 n.º 1 (vigor 1900-01-01). Renewal is granted unless an express refusal
is communicated by 30 November of the year. -/
def renewalGranted (y : Nat) (refusalOn : Option Date) : Bool :=
  match refusalOn with
  | some r => !decide (r ≤ ⟨y, 11, 30⟩)
  | none => true

/-- Source: DLR 29/2010/A [decreto] art. 45 n.º 2 (vigor 1900-01-01). For requests under 44 n.º 4 and 7 the
department has 90 days to notify, counted (reading) from the filing. Day offsets counted from 31 August: September 1
is 1, 30 September is 30, 30 November is 91. -/
def notifyDeadline90 (filedOffset : Int) : Int := filedOffset + 90

/-- Source: DLR 29/2010/A [decreto] art. 45 n.º 1 (vigor 1900-01-01). 30 November as an offset from 31 August
(30 + 31 + 30 days, the same every year). -/
def nov30Offset : Int := 91

example : Date.addDays ⟨2026, 8, 31⟩ 91 = ⟨2026, 11, 30⟩ := by decide
example : Date.addDays ⟨2028, 8, 31⟩ 91 = ⟨2028, 11, 30⟩ := by decide

/-- Finding (depends on the reading): every request filed in the n.º 7 grace window from 2 September
on gets a 90-day deadline after 30 November, the date n.º 1 fixes for refusing renewal. With n.º 2
as the special rule for those requests there is no conflict. -/
theorem art45_conflict (k : Int) (h1 : 2 ≤ k) (h2 : k ≤ 30) : notifyDeadline90 k > nov30Offset := by
  unfold notifyDeadline90 nov30Offset; omega

/-- For requests on time under 44 n.º 4 (by 31 August) the 90 days end by 29 November: no conflict. -/
theorem art45_ontime_consistent (k : Int) (h : k ≤ 0) : notifyDeadline90 k < nov30Offset := by
  unfold notifyDeadline90 nov30Offset; omega

/-- Concretely: a request filed on 30 September 2026 has a 90-day deadline of 29 December 2026. -/
example : Date.addDays ⟨2026, 9, 30⟩ 90 = ⟨2026, 12, 29⟩ := by decide

/-- Source: DLR 29/2010/A [decreto] art. 46 n.º 2 a) (vigor 1900-01-01). A licence granted on `granted` must be
sent within 15 days. -/
def sendDeadline (granted : Date) : Date := granted.addDays 15

/-- Source: DLR 29/2010/A [decreto] art. 46 n.º 2 b), 4 e 5 (vigor 1900-01-01). Calendar of a licence renewed in year
`y` (for year `y+1`): sent by 30 November, collected by 31 December (then returned to the department), may be annulled
if not collected by 31 January of the year it relates to. -/
structure RenewalCalendar where
  sentBy : Date
  collectBy : Date
  annulAfter : Date

def renewalCalendar (y : Nat) : RenewalCalendar := ⟨⟨y, 11, 30⟩, ⟨y, 12, 31⟩, ⟨y + 1, 1, 31⟩⟩

/-- Source: DLR 29/2010/A [decreto] art. 46 n.º 5 (vigor 1900-01-01). Annulment is possible only for a licence still
not collected after 31 January of the year it relates to. -/
def mayAnnul (y : Nat) (collectedOn : Option Date) (today : Date) : Bool :=
  decide ((renewalCalendar y).annulAfter < today) &&
    match collectedOn with
    | some c => decide ((renewalCalendar y).annulAfter < c)
    | none => true

/-! ## Article 48 -/

/-- Source: DLR 29/2010/A [decreto] art. 48 (vigor 1900-01-01). Gear and conservation conditions are inspected at
least once every two years, as far as possible: a gap of more than two years is a breach unless it
was not possible. -/
def inspectionBreach (lastInspection today : Date) (possible : Bool) : Bool :=
  decide (Law.Prazos.addMonths lastInspection 24 < today) && possible

/-- Inspected on 10 January 2024: the gap is a breach from 11 January 2026 on. -/
example : [10, 11].map (fun d => inspectionBreach ⟨2024, 1, 10⟩ ⟨2026, 1, d⟩ true) =
    [false, true] := by
  decide

/-! ## Articles 53, 54, 57, 58, 59 -/

inductive Deck | open_ | openCabin | closed
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 53 n.º 1 e 2 (vigor 1900-01-01). Operating limit (miles from the coast of
the island of registration) of a local vessel: 6 open deck, 12 open with bow cabin, 30 closed deck; the department
may fix a narrower one. -/
def localRangeMiles (d : Deck) (restricted : Option Nat) : Nat :=
  let base := match d with | .open_ => 6 | .openCabin => 12 | .closed => 30
  match restricted with
  | some r => min r base
  | none => base

/-- Source: DLR 29/2010/A [decreto] art. 58 n.º 2 e 3 (vigor 1900-01-01). An open-deck vessel over 9 m and under
14 m failing coastal safety rules but meeting local ones may be local with up to 30 miles (or less if restricted).
Lengths in centimetres. -/
def reclassifiedLocalRange (lengthCm : Nat) (d : Deck) (meetsLocalSafety : Bool) (restricted : Option Nat) :
    Option Nat :=
  if d = .open_ ∧ 900 < lengthCm ∧ lengthCm < 1400 ∧ meetsLocalSafety then
    some (match restricted with | some r => min r 30 | none => 30)
  else none

theorem reclassified_open_deck_farther :
    reclassifiedLocalRange 1000 .open_ true none = some 30 ∧ localRangeMiles .open_ none = 6 := by decide

/-- Source: DLR 29/2010/A [decreto] art. 54 n.º 2 e 3 (vigor 1900-01-01). A coastal vessel of length ≥ 24 m may not
operate within 12 miles of the coast, unless it fishes (exclusively or mainly) tuna with live bait. -/
def coastalMayOperateAt (lengthCm : Nat) (distMiles : Nat) (tunaLiveBait : Bool) : Bool :=
  !(decide (lengthCm ≥ 2400) && decide (distMiles < 12) && !tunaLiveBait)

/-- Watts per metric horsepower, times 100 000 (735.49875 W). -/
def cvW100k : Nat := 73549875

/-- `p` watts ≤ `n` cv. -/
def leCv (p n : Nat) : Bool := decide (p * 100000 ≤ n * cvW100k)
/-- `p` watts ≥ `n` cv. -/
def geCv (p n : Nat) : Bool := decide (p * 100000 ≥ n * cvW100k)

/-- Reading of a "X cv ou Y kW" limit. -/
inductive PowerReading | cv | kW
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 57 (vigor 1900-01-01). Local-vessel requirements: length up to 9 m; engine
not above 100 cv / 75 kW with closed or partly closed deck, not above 60 cv / 45 kW with open deck. -/
def localReqs (r : PowerReading) (lengthCm : Nat) (d : Deck) (powerW : Nat) : Bool :=
  let (cvLim, wLim) := match d with | .open_ => (60, 45000) | _ => (100, 75000)
  decide (lengthCm ≤ 900) &&
    match r with
    | .cv => leCv powerW cvLim
    | .kW => decide (powerW ≤ wLim)

/-- Source: DLR 29/2010/A [decreto] art. 58 n.º 1 (vigor 1900-01-01). Coastal-vessel requirements: length over 9 m
and at most 33 m; engine not below 60 cv / 45 kW; autonomy fitting the operating area (a `Bool`). -/
def coastalReqs (r : PowerReading) (lengthCm powerW : Nat) (autonomyOk : Bool) : Bool :=
  decide (900 < lengthCm ∧ lengthCm ≤ 3300) && autonomyOk &&
    match r with
    | .cv => geCv powerW 60
    | .kW => decide (powerW ≥ 45000)

/-- Source: DLR 29/2010/A [decreto] art. 59 (vigor 1900-01-01). Offshore-vessel requirements: GT over 100 and
autonomy of at least 15 days. -/
def offshoreReqs (gt autonomyDays : Nat) : Bool := decide (gt > 100 ∧ autonomyDays ≥ 15)

/-- Finding (depends on the reading): a 74 kW closed-deck 8 m vessel meets the local limit in kW but
not in cv. If «ou» lets either measure suffice, it qualifies and there is no conflict. -/
theorem local_power_readings_differ :
    localReqs .kW 800 .closed 74000 = true ∧ localReqs .cv 800 .closed 74000 = false := by decide

/-- Finding (depends on the reading): a 44.5 kW engine meets the coastal minimum in cv but not in
kW. If «ou» lets either measure suffice, it qualifies and there is no conflict. -/
theorem coastal_power_readings_differ :
    coastalReqs .cv 1200 44500 true = true ∧ coastalReqs .kW 1200 44500 true = false := by decide

/-- Note: classes overlap (30 m, 300 kW, GT 150, 20 days autonomy). -/
theorem coastal_offshore_overlap :
    coastalReqs .kW 3000 300000 true = true ∧ offshoreReqs 150 20 = true := by decide

/-- Note: a closed-deck 8 m vessel with an 80 kW engine meets no class under either reading. -/
theorem unclassifiable_small_powerful (r : PowerReading) (gt days : Nat) (hgt : gt ≤ 100) (aut : Bool) :
    localReqs r 800 .closed 80000 = false ∧ coastalReqs r 800 80000 aut = false ∧
      offshoreReqs gt days = false := by
  refine ⟨?_, ?_, ?_⟩
  · cases r <;> decide
  · cases r <;> simp [coastalReqs]
  · simp [offshoreReqs]; omega

/-! ## Articles 65, 70 -/

/-- Source: DLR 29/2010/A [decreto] art. 65 n.º 5 (vigor 1900-01-01). If the department disagrees with the proposed
manning, the owner has 30 days from receipt of the notification to submit a new proposal. -/
def newManningProposalDeadline (notificationReceived : Date) : Date := notificationReceived.addDays 30

/-- Source: DLR 29/2010/A [decreto] art. 70 n.º 1 e 2 (vigor 1900-01-01). Binding prior opinion on manning of a
vessel under construction or being acquired: due 30 days from receipt of a request carrying the art. 65 elements;
`none` while the request is incomplete. -/
def priorOpinionDeadline (received : Date) (complete : Bool) : Option Date :=
  if complete then some (received.addDays 30) else none

/-! ## Article 75 -/

/-- Source: DLR 29/2010/A [decreto] art. 75 n.º 2 e 3 (vigor 1900-01-01). Maritime registration: the applicant
must be over 16 (read: completed 16), and between 16 and 18 needs the authorisation of a parent or guardian; the
other documents of n.º 3 are summarised by `docsComplete`. -/
def registrationOk (age : Nat) (parentalAuth docsComplete : Bool) : Bool :=
  decide (age ≥ 16) && (decide (age ≥ 18) || parentalAuth) && docsComplete

/-! ## Articles 80, 95 -/

/-- Source: DLR 29/2010/A [decreto] art. 80 n.º 1 (vigor 1900-01-01). Registration is suspended if the seafarer has
fewer than 12 months of activity in the last 60 months. -/
def suspended (monthsActiveLast60 : Nat) : Bool := decide (monthsActiveLast60 < 12)

/-- Source: DLR 29/2010/A [decreto] art. 80 n.º 2 e 3 (vigor 1900-01-01). Lifting the suspension: refresher course or
exam passed, or at least 3 months in a lower category or embarked extra-crew; for fishing mestrança/marinhagem whose
category is not part of the safe manning, also fitness proven plus at least 1 month embarked extra-crew. -/
def suspensionLifted (course exam : Bool) (monthsLowerOrExtra : Nat)
    (fishingNotInSafeManning fitnessProven : Bool) (monthsExtraCrew : Nat) : Bool :=
  course || exam || decide (monthsLowerOrExtra ≥ 3) ||
    (fishingNotInSafeManning && fitnessProven && decide (monthsExtraCrew ≥ 1))

/-- Source: DLR 29/2010/A [decreto] art. 95 (vigor 1900-01-01). A seafarer may exercise the functions of a category
held before if it is entered in the cédula, the registration is not suspended (80 n.º 1), and the seafarer has at
least 12 months in that category in the last 60 or meets a condition of 80 n.º 2. -/
def mayExercisePrevious (inCedula : Bool) (monthsActiveLast60 monthsInCategoryLast60 : Nat)
    (meets80n2 : Bool) : Bool :=
  inCedula && !suspended monthsActiveLast60 && (decide (monthsInCategoryLast60 ≥ 12) || meets80n2)

/-- Months in the category count as maritime activity, so the second limb of b) implies the first limb of a). -/
theorem art95_b_implies_not_suspended (a c : Nat) (hc : c ≤ a) (h : c ≥ 12) : suspended a = false := by
  simp [suspended]; omega

/-! ## Articles 88, 91 -/

/-- Source: DLR 29/2010/A [decreto] art. 88 (vigor 1900-01-01). Cédulas are valid for 10 years. -/
def cedulaExpiry (issued : Date) : Date := ⟨issued.y + 10, issued.m, issued.d⟩

/-- Source: DLR 29/2010/A [decreto] art. 91 n.º 1 e 2 (vigor 1900-01-01). Validity in years of a fitness certificate:
2, or 1 for seafarers under 18 or over 50 (completed years). -/
def fitnessValidityYears (age : Nat) : Nat := if age < 18 ∨ age > 50 then 1 else 2

/-- Source: DLR 29/2010/A [decreto] art. 91 n.º 3 (vigor 1900-01-01). A certificate expiring during a voyage stays
valid until the end of that voyage. -/
def fitnessValid (expiry today : Date) (voyageEnd : Option Date) : Bool :=
  decide (today ≤ expiry) ||
    match voyageEnd with
    | some e => decide (today ≤ e)
    | none => false

theorem fitness_two_year_band (a : Nat) : fitnessValidityYears a = 2 ↔ 18 ≤ a ∧ a ≤ 50 := by
  unfold fitnessValidityYears; split <;> omega

/-! ## Article 97 -/

inductive Category
  | mestreAltoMar | mestreCosteiro | mestreLocal | maquinista1 | maquinista2 | maquinista3 | eletrotecnico
  | cozinheiro
  | marinheiro | marinheiroMaquinista | marinheiroPraticante | tecnicoHotelaria | tecnicoEspecializado
  deriving DecidableEq, Repr

inductive Escalao | mestranca | marinhagem
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 97 n.º 1 e 2 (vigor 2020-04-14). Categories of each grade (n.º 1 i) is
revoked). -/
def escalao : Category → Escalao
  | .mestreAltoMar | .mestreCosteiro | .mestreLocal | .maquinista1 | .maquinista2 | .maquinista3
  | .eletrotecnico | .cozinheiro => .mestranca
  | .marinheiro | .marinheiroMaquinista | .marinheiroPraticante | .tecnicoHotelaria
  | .tecnicoEspecializado => .marinhagem

/-- Source: DLR 29/2010/A [decreto] art. 97 n.º 3 (vigor 2020-04-14). Stay as marinheiro praticante is limited to
three years (36 months). -/
def praticanteOverstay (c : Category) (inCategorySince today : Date) : Bool :=
  c == .marinheiroPraticante && decide (Law.Prazos.addMonths inCategorySince 36 < today)

/-- Praticante since 10 January 2023: the stay is exceeded from 11 January 2026 on. -/
example : [10, 11].map (fun d =>
    praticanteOverstay .marinheiroPraticante ⟨2023, 1, 10⟩ ⟨2026, 1, d⟩) = [false, true] := by
  decide

end Law.Acts.DLR_29_2010_A.P019
