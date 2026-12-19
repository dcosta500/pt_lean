import Law.Common

/-!
# DLR 21/2009/A (Azores): sport support regime, articles 85 and 88-A (batch 014)

## Articles formalized
* 85: comparticipação in the purchase of boats for nautical activities: cumulative conditions of n.º 2 a)–c) and
  the ceilings of n.º 3 (40 % of total cost for support boats, 80 % for training/competition boats).
* 88-A: exceptional COVID-19 measures: n.º 1 and n.º 3 (organism may deem the conditions for the comparticipações
  fulfilled when activities are made impossible) and n.º 2 (stay support for delegations put in quarantine away
  from the home island, extra days or 50 % day parcels, capped at the justified quarantine expenses).

## Modelling choices and readings
* 85: "especificamente adequadas" (n.º 1) and "tenha as características exigidas" (n.º 2 b)) are `Bool` inputs.
  The ceiling is exact (`Cents × Rate`, units of 10⁻⁵ cent); the statute gives no rounding. Granting is
  discretionary ("pode comparticipar"): we encode the maximum, not an entitlement.
* 88-A: the article is temporary. n.º 1 applies to the year 2021, n.º 2 to the season 2020/21 and until the end
  of 2021, n.º 3 to the season 2020/2021 only. It is spent (expired at the latest on 2021-12-31) but is still in
  the consolidated text; it is formalized with its time window as a condition. Whether a date lies in the
  "época desportiva 2020/21" is a `Bool` input (the season dates are not given in this article).
* 88-A n.º 1 covers the activities of arts. 20, 45, 70 and 73; n.º 3 those of art. 29 (article numbers kept as
  inputs, not read). The "despacho devidamente fundamentado" is a `Bool` input. The two windows differ: an art. 29
  activity interrupted in 2021 after the 2020/21 season is not covered (`art88A_n3_narrower`); note, not a finding,
  since the legislator chose distinct windows explicitly.
* 88-A n.º 2: the extra support is counted in half-day units; the amount is capped at the justified quarantine
  expenses (`art88A_n2_capped`).

## Findings
None.
-/

namespace Law.Acts.DLR_21_2009_A.P014
open Law

/-! ## Art. 85 -/

/-- Boat category for art. 85. -/
inductive BoatKind
  | apoio            -- support boat
  | treinoCompeticao -- training or competition boat
  deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 85 n.º 1 (vigor 1900-01-01). Facts on a boat purchase application. -/
structure BoatApplication where
  kind : BoatKind
  totalCost : Cents
  /-- n.º 1: boat "especificamente adequada". -/
  specificallySuitable : Bool
  /-- n.º 2 a): entity keeps athletes in the formation levels in regular activity. -/
  formationAthletesActive : Bool
  /-- n.º 2 b): boat has the characteristics required for initiation, competition or support. -/
  requiredCharacteristics : Bool
  /-- n.º 2 c): boat is for the entity's private service. -/
  privateService : Bool
  deriving Repr

/-- Source: DLR 21/2009/A [decreto] art. 85 n.º 2 (vigor 1900-01-01). Cumulative conditions (with n.º 1 suitability). -/
def art85_eligible (a : BoatApplication) : Bool :=
  a.specificallySuitable && a.formationAthletesActive && a.requiredCharacteristics && a.privateService

/-- Source: DLR 21/2009/A [decreto] art. 85 n.º 3 (vigor 1900-01-01). Ceiling rate: 40 % support, 80 % training/competition. -/
def art85_ceilingRate : BoatKind → Rate
  | .apoio => 40000
  | .treinoCompeticao => 80000

/-- Source: DLR 21/2009/A [decreto] art. 85 n.º 3 (vigor 1900-01-01). Maximum comparticipação, exact, in 10⁻⁵ cent; 0 if ineligible. -/
def art85_maxComparticipation (a : BoatApplication) : Int :=
  if art85_eligible a then scaled a.totalCost (art85_ceilingRate a.kind) else 0

/-- The maximum never exceeds the total cost (both in 10⁻⁵ cent), for non-negative cost. -/
theorem art85_le_cost (a : BoatApplication) (h : 0 ≤ a.totalCost) :
    art85_maxComparticipation a ≤ a.totalCost * 100000 := by
  unfold art85_maxComparticipation scaled
  cases a with
  | mk k c s f r p =>
    simp only at h ⊢
    unfold Cents at *
    split
    · cases k <;> simp only [art85_ceilingRate] <;> omega
    · omega

/-- For the same cost, the training/competition ceiling is exactly twice the support ceiling. -/
theorem art85_training_double (c : Cents) :
    scaled c (art85_ceilingRate .treinoCompeticao) = 2 * scaled c (art85_ceilingRate .apoio) := by
  simp only [scaled, art85_ceilingRate]
  omega

/-- Failing any one of the cumulative conditions gives no comparticipação. -/
theorem art85_private_required (a : BoatApplication) (h : a.privateService = false) :
    art85_maxComparticipation a = 0 := by
  simp [art85_maxComparticipation, art85_eligible, h]

/-! ## Art. 88-A -/

/-- Cause of impossibility listed in art. 88-A n.º 1 and n.º 3. -/
inductive Cause
  | governoRegional     -- decision of the Regional Government
  | autoridadeSaude     -- guidance of the Regional Health Authority
  | interrupcaoFederativa -- federative or associative interruption
  | outra               -- any other cause (not covered)
  deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 1 (vigor 2021-08-19). Causes that trigger n.º 1 / n.º 3. -/
def coveredCause : Cause → Bool
  | .outra => false
  | _ => true

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 1 (vigor 2021-08-19). Articles whose activities are covered by n.º 1. -/
def art88A_n1_articles : List Nat := [20, 45, 70, 73]

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 1 (vigor 2021-08-19). Conditions may be deemed fulfilled: year 2021, activity of arts. 20/45/70/73 made impossible by a covered cause, and a reasoned despacho. -/
def art88A_n1_deemedFulfilled (when : Date) (article : Nat) (activityImpossible : Bool) (cause : Cause)
    (reasonedDespacho : Bool) : Bool :=
  when.y == 2021 && art88A_n1_articles.contains article && activityImpossible && coveredCause cause
    && reasonedDespacho

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 3 (vigor 2021-08-19). Same as n.º 1 for art. 29 activities, but only in the season 2020/2021. -/
def art88A_n3_deemedFulfilled (inSeason2020_21 : Bool) (article : Nat) (activityImpossible : Bool) (cause : Cause)
    (reasonedDespacho : Bool) : Bool :=
  inSeason2020_21 && article == 29 && activityImpossible && coveredCause cause && reasonedDespacho

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 2 (vigor 2021-08-19). Facts on a quarantine of a delegation. -/
structure Quarantine where
  when : Date
  inSeason2020_21 : Bool
  /-- quarantine decreed to the whole delegation or to some members. -/
  quarantineDecreed : Bool
  /-- delegation was outside the island where the beneficiary entity is based. -/
  outsideHomeIsland : Bool
  /-- daily value of the complementary support. -/
  dailySupport : Cents
  /-- extra support requested, in half-day units (1 = 50 % of a day). -/
  extraHalfDays : Nat
  /-- duly justified expenses inherent to the quarantine. -/
  justifiedExpenses : Cents
  deriving Repr

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 2 (vigor 2021-08-19). Window: season 2020/21 and until the end of 2021. -/
def art88A_n2_inWindow (q : Quarantine) : Bool :=
  q.inSeason2020_21 && decide (q.when ≤ ⟨2021, 12, 31⟩)

/-- Source: DLR 21/2009/A [decreto] art. 88-A n.º 2 (vigor 2021-08-19). Extra stay support: extra days or 50 % parcels, capped at the justified quarantine expenses; 0 outside the conditions. -/
def art88A_n2_extraSupport (q : Quarantine) : Cents :=
  if art88A_n2_inWindow q && q.quarantineDecreed && q.outsideHomeIsland then
    min (q.dailySupport * q.extraHalfDays / 2) q.justifiedExpenses
  else 0

/-- The extra support never exceeds the justified quarantine expenses (when those are non-negative). -/
theorem art88A_n2_capped (q : Quarantine) (h : 0 ≤ q.justifiedExpenses) :
    art88A_n2_extraSupport q ≤ q.justifiedExpenses := by
  unfold art88A_n2_extraSupport
  split
  · exact Int.min_le_right _ _
  · exact h

/-- No extra support for a quarantine dated after 2021. -/
theorem art88A_n2_expired (q : Quarantine) (h : (⟨2021, 12, 31⟩ : Date) < q.when) :
    art88A_n2_extraSupport q = 0 := by
  have : decide (q.when ≤ ⟨2021, 12, 31⟩) = false := by
    simp only [decide_eq_false_iff_not]
    show ¬ (q.when.key ≤ Date.key ⟨2021, 12, 31⟩)
    have h' : Date.key ⟨2021, 12, 31⟩ < q.when.key := h
    omega
  simp [art88A_n2_extraSupport, art88A_n2_inWindow, this]

/-- n.º 3 is narrower than n.º 1 in time: an art. 29 activity interrupted in 2021 outside the 2020/21 season is not
covered by n.º 3, while an art. 20 activity in the same situation is covered by n.º 1. -/
theorem art88A_n3_narrower :
    art88A_n3_deemedFulfilled false 29 true .governoRegional true = false ∧
    art88A_n1_deemedFulfilled ⟨2021, 11, 1⟩ 20 true .governoRegional true = true := by
  decide

/-- Art. 29 activities are never covered by n.º 1. -/
theorem art88A_n1_excludes_29 (d : Date) (b : Bool) (c : Cause) (r : Bool) :
    art88A_n1_deemedFulfilled d 29 b c r = false := by
  simp [art88A_n1_deemedFulfilled, art88A_n1_articles]

end Law.Acts.DLR_21_2009_A.P014
