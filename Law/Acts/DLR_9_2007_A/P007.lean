import Law.Common
import Law.Coimas.Frames

/-!
# DLR 9/2007/A (Azores recreational sea fishing — pesca lúdica) — batch 007

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 11 — permitted line gear (≤ 9 hooks; 12 mm minimum hook size aboard unless all-nylon line;
  toneira with one or two weights and barbless hooks; camaroeiro opening ≤ 1 m; auxiliary artefacts;
  prohibited lances/harpoons/firearms/electrocution; no other gear).
* art. 13 — daily catch limits of pesca de lazer (shore: 7,5 kg of < 40 cm + 5 specimens ≥ 40 cm per
  angler; boat: the same per person aboard, capped at 20 kg + 15 per boat; excess back to the sea,
  stop fishing once the limits are reached).
* art. 14 — 72-hour reporting deadline after a sport-fishing competition.
* art. 15 — pesca turística cap (20 kg + 15 per boat and day; excess back to the sea; monthly report).
* art. 18 — compulsory tail-fin marking of fish ≥ 25 cm, its moment by mode, the two exceptions.
* art. 28 — which pesca lúdica needs a licence, licence type and duration, minimum monthly/daily fee
  (40 % / 20 % of the annual one), equal split of fees with integrated entities.
* art. 29 — the three coima frames, legal-person maxima, the optional halving without a boat (n.º 5),
  halving for negligence and attempt (n.º 7).
* art. 30 — accessory sanctions; licence suspension/deprivation ≤ 2 years from the final decision.
* art. 39 — 20 % / 80 % split of coima revenue; 100 % to the Region when the entity is regional.
* art. 41 — licences compulsory from 2008-01-01; old submarine regime until 2007-12-31.
* art. 43 — entry into force 60 days after publication (DR of 2007-04-19 ⇒ 2007-06-18).

## Modelling choices
* Weights in grams, lengths in mm, money in cents (`Nat`, as in `Law.Coimas`), deadlines in hours,
  durations in months. Discretionary choices (art. 29 n.º 5 "podem ser reduzidos", art. 30 "em função
  da gravidade") are `Bool` inputs.
* art. 13 n.º 2 "as capturas definidas no número anterior, por pessoa embarcada" is read as n × the
  shore limit, then capped by the boat-wide maximum.
* art. 13 n.º 4 "quando tenham sido atingidos aqueles volumes": two readings (either limit reached /
  both reached), shown to differ (`stop_readings_differ`).
* art. 29 n.ºs 5 and 7 are applied cumulatively (both halve "os montantes"/"montantes mínimos e
  máximos"); n.º 4 raises only the maxima for legal persons, before any halving.

## Theorems of interest
* `boat_kg_cap_binds_iff`, `boat_count_cap_binds_iff`: the 20 kg boat cap bites from 3 persons aboard,
  the 15-specimen cap only from 4; `boat_one_person_eq_shore`.
* `turistica_eq_lazer_from_three`, `turistica_more_generous_small_crew`: the pesca turística cap equals
  the pesca de lazer boat cap for ≥ 3 people aboard and is strictly more generous for 1–2.
* `trolling_no_hook_size`: a trolling line aboard with hooks under 12 mm is permitted where a hand line
  or rod of non-nylon line is not.
* `frames_within_rgco`: all frames lie within RGCO art. 17 defaults (DL 433/1982 art. 17 n.ºs 1–2).
* `lowest_reachable_coima`, `grave_reduced_below_medio`: with n.ºs 5 and 7 a n.º 1 offence can fall to
  62,50 €, and a n.º 1 offence without a boat has a lower maximum (1 750 €) than a n.º 2 offence (2 500 €).
* `fee_minimums`: 3 monthly licences at the minimum already cost ≥ 120 % and 5 daily ≥ 100 % of the
  annual licence.
* `old_new_regime_partition`: the art. 41 regimes do not overlap and leave no valid date uncovered.

## Notes (not findings)
* art. 29 n.º 1 d) ("artes não permitidas", 250–3 500 €) and n.º 2 g) (gear "cujo número, dimensões ou
  características técnicas violem as normas", 125–2 500 €) both read on e.g. a hand line with 10 hooks,
  which is not a permitted art under art. 11 n.º 1 a) (`gear_overlap`); n.º 2 g) reads naturally as the
  special rule, so this is left as a note.
* art. 15 n.º 3 requires a monthly report without fixing a day; art. 28 n.º 11 "partes iguais" does not
  say how an odd cent is split (shares are kept in half-cents).
* art. 41 is spent transitional law (its n.º 2 ended on 2007-12-31); it is formalized since it carries
  dates. art. 11 n.º 4 and art. 28 n.º 1 point to arts. 3, 6, 7, 8 and 9, not read here; their content
  enters only as the activity enum.
* art. 13 n.º 3 (intertidal limits by portaria) and art. 28 n.ºs 4–7, 9–10, 12 (forms, issuing bodies)
  carry no computable rule.
-/

namespace Law.Acts.DLR_9_2007_A.P007

/-! ## art. 11 — permitted gear -/

inductive LineKind | handLine | rod | trolling | toneira
  deriving DecidableEq, Repr

structure LineGear where
  kind : LineKind
  hooks : Nat          -- number of hooks on the line
  minHookMm : Nat      -- size of the smallest hook (mm, measured as in n.º 1 a))
  allNylon : Bool      -- line wholly of nylon monofilament
  aboard : Bool
  weights : Nat        -- lastros (toneira)
  barbless : Bool      -- toneira hook crown without barb
  deriving Repr

/-- Source: DLR 9/2007/A [decreto] art. 11 n.º 1 (vigor 1900-01-01). Line gear permitted in pesca lúdica:
a)/b) ≤ 9 hooks, and aboard hooks ≥ 12 mm unless the line is wholly nylon; c) ≤ 9 hooks, any size;
d) toneira with one or two weights and a barbless hook crown of any size. -/
def lineAllowed (g : LineGear) : Bool :=
  match g.kind with
  | .handLine | .rod => g.hooks ≤ 9 && (!g.aboard || g.allNylon || 12 ≤ g.minHookMm)
  | .trolling => g.hooks ≤ 9
  | .toneira => 1 ≤ g.weights && g.weights ≤ 2 && g.barbless

/-- Source: DLR 9/2007/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). Accessory artefacts on the line are
allowed only if they do not catch marine species by direct action. -/
def accessoryAllowed (catchesByDirectAction : Bool) : Bool := !catchesByDirectAction

/-- Source: DLR 9/2007/A [decreto] art. 11 n.º 3 c) (vigor 1900-01-01). Camaroeiro: net-ring opening
at most 1 m (1000 mm) in diameter. -/
def camaroeiroAllowed (openingMm : Nat) : Bool := openingMm ≤ 1000

inductive Item | lineGear | auxiliary | lance | harpoon | firearm | electrocution | otherGear
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 11 n.ºs 4–6 (vigor 1900-01-01). Whether an item may be held or
used in pesca lúdica: lances, harpoons and firearms are banned "sem prejuízo" of the submarine tools of
n.º 4 (`submarineTool` = the item is a hand/throwing instrument allowed for pesca submarina);
electrocution and any gear not in this article are banned. -/
def itemAllowed (i : Item) (submarineTool : Bool) : Bool :=
  match i with
  | .lineGear | .auxiliary => true
  | .lance | .harpoon => submarineTool
  | .firearm | .electrocution | .otherGear => false

/-- The 12 mm minimum applies only aboard: on shore a non-nylon hand line with 5 mm hooks is permitted. -/
theorem hook_size_only_aboard :
    lineAllowed ⟨.handLine, 3, 5, false, false, 0, false⟩ = true ∧
    lineAllowed ⟨.handLine, 3, 5, false, true, 0, false⟩ = false := by decide

/-- A trolling line has no hook-size limit even aboard, whereas a hand line or rod does. -/
theorem trolling_no_hook_size (h s : Nat) (hh : h ≤ 9) (hs : s < 12) :
    lineAllowed ⟨.trolling, h, s, false, true, 0, false⟩ = true ∧
    lineAllowed ⟨.rod, h, s, false, true, 0, false⟩ = false ∧
    lineAllowed ⟨.handLine, h, s, false, true, 0, false⟩ = false := by
  simp [lineAllowed]; omega

/-! ## art. 13 / art. 15 — daily catch limits -/

/-- A day's catch: total weight (g) of specimens < 40 cm and number of specimens ≥ 40 cm. -/
structure Catch where
  smallGrams : Nat
  bigCount : Nat
  deriving Repr

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 1 (vigor 1900-01-01). Shore pesca de lazer, per angler
and day: ≤ 7,5 kg of specimens < 40 cm plus 5 specimens ≥ 40 cm. -/
def shoreSmallMax : Nat := 7500
/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 1 (vigor 1900-01-01). Five specimens ≥ 40 cm. -/
def shoreBigMax : Nat := 5

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Boat-wide global maxima: 20 kg of
specimens < 40 cm plus 15 specimens ≥ 40 cm per boat and day. -/
def boatSmallCap : Nat := 20000
/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Fifteen specimens ≥ 40 cm per boat. -/
def boatBigCap : Nat := 15

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 1 (vigor 1900-01-01). Shore catch within limits. -/
def shoreOk (c : Catch) : Bool := c.smallGrams ≤ shoreSmallMax && c.bigCount ≤ shoreBigMax

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 2 (vigor 1900-01-01). Boat limit with `n` persons aboard:
n × the shore limit, capped at 20 kg + 15 specimens. -/
def boatSmallMax (n : Nat) : Nat := min (n * shoreSmallMax) boatSmallCap
def boatBigMax (n : Nat) : Nat := min (n * shoreBigMax) boatBigCap
def boatOk (n : Nat) (c : Catch) : Bool := c.smallGrams ≤ boatSmallMax n && c.bigCount ≤ boatBigMax n

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 4 (vigor 1900-01-01). What may be kept: anything above
the limit must be returned to the sea at once. -/
def keptSmall (limit grams : Nat) : Nat := min grams limit

/-- Source: DLR 9/2007/A [decreto] art. 13 n.º 4 (vigor 1900-01-01). Duty to stop fishing once "atingidos
aqueles volumes": reading A, as soon as either limit is reached; reading B, only when both are. -/
def mustStopAny (smallMax bigMax : Nat) (c : Catch) : Bool := smallMax ≤ c.smallGrams || bigMax ≤ c.bigCount
def mustStopBoth (smallMax bigMax : Nat) (c : Catch) : Bool := smallMax ≤ c.smallGrams && bigMax ≤ c.bigCount

/-- Source: DLR 9/2007/A [decreto] art. 15 n.ºs 1–2 (vigor 1900-01-01). Pesca turística, per boat and
day regardless of the number aboard: ≤ 20 kg of specimens < 40 cm plus 15 specimens ≥ 40 cm; excess
returned to the sea. -/
def turisticaSmallMax : Nat := 20000
def turisticaBigMax : Nat := 15
def turisticaOk (c : Catch) : Bool := c.smallGrams ≤ turisticaSmallMax && c.bigCount ≤ turisticaBigMax

theorem boat_one_person_eq_shore (c : Catch) : boatOk 1 c = shoreOk c := by
  simp [boatOk, shoreOk, boatSmallMax, boatBigMax, shoreSmallMax, shoreBigMax, boatSmallCap, boatBigCap]

/-- The 20 kg boat cap is below n × 7,5 kg exactly from 3 persons aboard. -/
theorem boat_kg_cap_binds_iff (n : Nat) : boatSmallMax n < n * shoreSmallMax ↔ 3 ≤ n := by
  simp only [boatSmallMax, shoreSmallMax, boatSmallCap]; omega

/-- The 15-specimen cap only bites from 4 persons aboard. -/
theorem boat_count_cap_binds_iff (n : Nat) : boatBigMax n < n * shoreBigMax ↔ 4 ≤ n := by
  simp only [boatBigMax, shoreBigMax, boatBigCap]; omega

/-- With ≥ 3 people aboard the pesca turística cap and the pesca de lazer boat cap coincide. -/
theorem turistica_eq_lazer_from_three (n : Nat) (h : 3 ≤ n) (c : Catch) : turisticaOk c = boatOk n c := by
  have h1 : boatSmallMax n = 20000 := by simp only [boatSmallMax, shoreSmallMax, boatSmallCap]; omega
  have h2 : boatBigMax n = 15 := by simp only [boatBigMax, shoreBigMax, boatBigCap]; omega
  simp [turisticaOk, boatOk, h1, h2, turisticaSmallMax, turisticaBigMax]

/-- With one or two aboard, pesca turística allows strictly more than pesca de lazer. -/
theorem turistica_more_generous_small_crew (n : Nat) (h : n ≤ 2) :
    boatSmallMax n < turisticaSmallMax ∧ boatBigMax n < turisticaBigMax := by
  simp only [boatSmallMax, boatBigMax, shoreSmallMax, shoreBigMax, boatSmallCap, boatBigCap,
    turisticaSmallMax, turisticaBigMax]; omega

/-- The two readings of "atingidos aqueles volumes" differ: an angler with 5 big fish and 1 kg of small
ones must stop under reading A, may continue under reading B. -/
theorem stop_readings_differ :
    mustStopAny shoreSmallMax shoreBigMax ⟨1000, 5⟩ = true ∧
    mustStopBoth shoreSmallMax shoreBigMax ⟨1000, 5⟩ = false := by decide

/-! ## art. 14 — reporting after a competition -/

/-- Source: DLR 9/2007/A [decreto] art. 14 (vigor 1900-01-01). The organiser reports numbers and weights
per angler (and per boat) to the Direcção Regional das Pescas within 72 hours after the end of the
competition (times in hours). -/
def competitionReportOnTime (endHour reportHour : Nat) : Bool := reportHour ≤ endHour + 72

/-! ## art. 18 — marking -/

inductive Mode | shore | boat | submarine
  deriving DecidableEq, Repr

inductive Context | plain | touristTrophy | sportCompetition
  deriving DecidableEq, Repr

inductive MarkMoment | beforeLeavingSite | beforeLanding | beforePlacingAshore | atLandingQuay
  | afterMeasuringOrganiserLiable
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 18 n.º 1 (vigor 1900-01-01). Fish of 25 cm (250 mm) or more caught
in pesca lúdica must be marked by a cut in the tail fin. -/
def markingRequired (lengthMm : Nat) : Bool := 250 ≤ lengthMm

/-- Source: DLR 9/2007/A [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01). Latest moment of marking: before
leaving the site (shore), before landing (boat), before placing ashore (submarine); tourist-fishing
trophies may be marked at the landing quay, competition fish after measuring/weighing under the
organiser's responsibility. -/
def markMoment (m : Mode) (ctx : Context) : MarkMoment :=
  match ctx, m with
  | .touristTrophy, _ => .atLandingQuay
  | .sportCompetition, _ => .afterMeasuringOrganiserLiable
  | .plain, .shore => .beforeLeavingSite
  | .plain, .boat => .beforeLanding
  | .plain, .submarine => .beforePlacingAshore

/-- Source: DLR 9/2007/A [decreto] art. 18 n.ºs 1 and 3 (vigor 1900-01-01). A correct mark: the cut keeps
the posterior tip intact and does not amputate or remove the whole fin. -/
def markCorrect (tipIntact wholeFinRemoved : Bool) : Bool := tipIntact && !wholeFinRemoved

/-- Source: DLR 9/2007/A [decreto] art. 18 n.º 4 (vigor 1900-01-01). No physical or chemical processing
of the catch aboard a boat engaged in pesca lúdica. -/
def processingAboardAllowed : Bool := false

/-! ## art. 28 — licensing -/

inductive Activity
  | apanha | shoreOrMoored | desportiva | turistica | submarine | boatUnmoored
  deriving DecidableEq, Repr

inductive LicenceType | personal | boatUse
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 28 n.ºs 1–2 (vigor 1900-01-01). Licence needed (and its type):
apanha, fishing from land or moored boat/platform, sport and tourist fishing are exempt (the latter falls
under the maritime-tourism regime); pesca submarina needs a personal licence, fishing aboard a boat a
boat-use licence. -/
def licenceNeeded : Activity → Option LicenceType
  | .submarine => some .personal
  | .boatUnmoored => some .boatUse
  | _ => none

inductive Duration | triennial | annual | monthly | daily
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 28 n.ºs 3 and 8 (vigor 1900-01-01). Licences are triennial,
annual, monthly or daily; the monthly fee is at least 40 % and the daily at least 20 % of the annual
one (fees in cents). -/
def feeFloorOk (annual fee : Nat) : Duration → Bool
  | .monthly => 40 * annual ≤ 100 * fee
  | .daily => 20 * annual ≤ 100 * fee
  | _ => true

/-- Source: DLR 9/2007/A [decreto] art. 28 n.º 11 (vigor 1900-01-01). Fee revenue, in half-cents: split in
equal parts between the Region and an integrated entity (n.º 9), otherwise all to the Region.
Returns (Region, entity). -/
def feeSplitHalfCents (fee : Nat) (entityIntegrated : Bool) : Nat × Nat :=
  if entityIntegrated then (fee, fee) else (2 * fee, 0)

theorem fee_minimums (annual m d : Nat) (hm : feeFloorOk annual m .monthly = true)
    (hd : feeFloorOk annual d .daily = true) : 120 * annual ≤ 100 * (3 * m) ∧ annual ≤ 5 * d := by
  simp [feeFloorOk] at hm hd; omega

/-! ## art. 29 — coimas -/

inductive Tier | n1 | n2 | n3
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 29 n.ºs 1–4 (vigor 2024-12-31). Frames in cents: n.º 1 250–3 500 €,
n.º 2 125–2 500 €, n.º 3 25–250 €; legal-person maxima 15 000, 10 000, 1 000 €. Returns (min, max). -/
def baseFrame (t : Tier) (legalPerson : Bool) : Nat × Nat :=
  match t, legalPerson with
  | .n1, false => (25000, 350000)
  | .n1, true => (25000, 1500000)
  | .n2, false => (12500, 250000)
  | .n2, true => (12500, 1000000)
  | .n3, false => (2500, 25000)
  | .n3, true => (2500, 100000)

/-- Source: DLR 9/2007/A [decreto] art. 29 n.ºs 5 and 7 (vigor 2024-12-31). Effective frame in quarter-cents
(4 × cents, so two halvings are exact): n.º 5 optionally halves n.º 1/n.º 2 amounts when the offence is committed
without a boat (`reduce5`), n.º 7 halves min and max for negligence or attempt. -/
def frameQ (t : Tier) (legal reduce5 neglOrAttempt : Bool) : Nat × Nat :=
  let (lo, hi) := baseFrame t legal
  let k5 := if reduce5 && t != .n3 then 2 else 1
  let k7 := if neglOrAttempt then 2 else 1
  (4 * lo / (k5 * k7), 4 * hi / (k5 * k7))

/-- Coima `c` (cents) admissible in the effective frame. -/
def coimaOk (t : Tier) (legal reduce5 neglOrAttempt : Bool) (c : Nat) : Bool :=
  let (lo, hi) := frameQ t legal reduce5 neglOrAttempt
  lo ≤ 4 * c && 4 * c ≤ hi

/-- Source: DLR 9/2007/A [decreto] art. 29 n.º 2 h) and i) (vigor 2024-12-31). Missing/incorrect marking
(art. 18 n.º 1) and missing/incorrect reporting (arts. 14, 15 n.º 3) fall in the n.º 2 frame. -/
def markingOrReportTier : Tier := .n2

/-- Source: DLR 9/2007/A [decreto] art. 29 n.º 1 d) and n.º 2 g) (vigor 2024-12-31). Gear outside
art. 11 is "artes não permitidas" (n.º 1); gear whose number/dimensions breach the norms is n.º 2. -/
def gearTiers (g : LineGear) : List Tier := if lineAllowed g then [] else [.n1, .n2]

/-- Every effective frame is non-empty. -/
theorem frames_nonempty (t : Tier) (l r n : Bool) : (frameQ t l r n).1 ≤ (frameQ t l r n).2 := by
  cases t <;> cases l <;> cases r <;> cases n <;> decide

/-- All base frames lie within the RGCO art. 17 defaults (3,74–3 740,98 € natural persons,
≤ 44 891,81 € legal persons). -/
theorem frames_within_rgco (t : Tier) :
    Law.Coimas.rgcoMinNat ≤ (baseFrame t false).1 ∧ (baseFrame t false).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (baseFrame t true).2 ≤ Law.Coimas.rgcoMaxLeg := by
  cases t <;> decide

/-- Lowest reachable coimas (cents): 62,50 € for n.º 1, 31,25 € for n.º 2, 12,50 € for n.º 3. -/
theorem lowest_reachable_coima :
    coimaOk .n1 false true true 6250 = true ∧ coimaOk .n1 false true true 6249 = false ∧
    coimaOk .n2 false true true 3125 = true ∧ coimaOk .n2 false true true 3124 = false ∧
    coimaOk .n3 false true true 1250 = true ∧ coimaOk .n3 false true true 1249 = false := by decide

/-- A n.º 1 offence reduced under n.º 5 tops out at 1 750 €, below the 2 500 € maximum of a n.º 2
offence committed with a boat. -/
theorem grave_reduced_below_medio :
    (frameQ .n1 false true false).2 = 4 * 175000 ∧ (frameQ .n2 false false false).2 = 4 * 250000 := by
  decide

/-- A hand line with 10 hooks is caught by both n.º 1 d) and n.º 2 g) (see header note). -/
theorem gear_overlap : gearTiers ⟨.handLine, 10, 12, true, false, 0, false⟩ = [.n1, .n2] := by decide

/-! ## art. 30 — accessory sanctions -/

inductive Accessory | lossOfGear | lossOfCatch | suspension | deprivation
  deriving DecidableEq, Repr

/-- Source: DLR 9/2007/A [decreto] art. 30 n.ºs 1–2 (vigor 1900-01-01). An accessory sanction is imposed
together with the coima, at the authority's discretion (`justified`); suspension or deprivation of a
submarine/boat-use licence lasts at most 2 years (24 months) from the final decision. -/
def accessoryOk (s : Accessory) (withCoima justified : Bool) (months : Nat) : Bool :=
  withCoima && justified &&
    match s with
    | .suspension | .deprivation => months ≤ 24
    | _ => true

/-! ## art. 39 — coima revenue -/

/-- Source: DLR 9/2007/A [decreto] art. 39 n.ºs 1–2 (vigor 1900-01-01). Shares (milli-percent) of
(entity that drew up the auto and instructed the case, Region): 20 % / 80 %; if the entity is a regional
body, its 20 % is also revenue of the Region. -/
def coimaShares (entityRegional : Bool) : Rate × Rate :=
  if entityRegional then (0, 100000) else (20000, 80000)

theorem coima_shares_total (b : Bool) : (coimaShares b).1 + (coimaShares b).2 = 100000 := by
  cases b <;> decide

/-! ## arts. 41, 43 — dates -/

/-- Source: DLR 9/2007/A [decreto] art. 43 (vigor 1900-01-01). Entry into force 60 days after publication
in DR n.º 77/2007 of 2007-04-19. -/
def entryIntoForce : Date := Date.addDays ⟨2007, 4, 19⟩ 60

theorem entryIntoForce_eq : entryIntoForce = ⟨2007, 6, 18⟩ := by decide

/-- Source: DLR 9/2007/A [decreto] art. 41 n.º 1 (vigor 1900-01-01). Submarine and boat-use licences are
compulsory from 2008-01-01. -/
def licencesCompulsory (t : Date) : Bool := decide (Date.mk 2008 1 1 ≤ t)

/-- Source: DLR 9/2007/A [decreto] art. 41 n.º 2 (vigor 1900-01-01). Until 2007-12-31 submarine-fishing
licensing stays under arts. 5 and 6 of DLR 5/85/A. -/
def oldSubmarineRegime (t : Date) : Bool := decide (t ≤ Date.mk 2007 12 31)

/-- The two regimes never overlap and every valid date falls in one of them. -/
theorem old_new_regime_partition (t : Date) :
    ¬ (licencesCompulsory t = true ∧ oldSubmarineRegime t = true) ∧
    (t.valid = true → licencesCompulsory t = true ∨ oldSubmarineRegime t = true) := by
  simp only [licencesCompulsory, oldSubmarineRegime, decide_eq_true_eq]
  show ¬ (_ ≤ t.key ∧ t.key ≤ _) ∧ (t.valid = true → _ ≤ t.key ∨ t.key ≤ _)
  have hdim : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  refine ⟨by simp [Date.key]; omega, fun hv => ?_⟩
  simp [Date.valid] at hv
  have := hdim t.y t.m
  simp [Date.key]; omega

end Law.Acts.DLR_9_2007_A.P007
