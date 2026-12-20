import Law.Common
import Law.Coimas.Frames

/-!
# DL 152/97 — urban waste water treatment (transposition of Directive 91/271/CEE), batch 007

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 2 n.ºs 5) and 6): the population equivalent (60 g CBO5/day, measured on the maximum weekly
  average load of the year, exceptional weeks excluded) and primary treatment (≥ 20 % CBO5, ≥ 50 % SST).
* art. 3 n.ºs 2–3: four-yearly review of sensitive / less sensitive zones; 7-year adaptation period.
* art. 4 n.ºs 1 and 3: deadlines for drainage systems; individual systems instead of drainage.
* art. 5 n.ºs 1–3, art. 6 n.ºs 1–5, art. 7 n.ºs 1 and 3, art. 8 n.ºs 1–2: the treatment level a
  discharge needs to be licensed (`requiredTreatment`) and the transition deadlines for discharges
  existing or planned when the decree entered into force.
* art. 7-A n.º 2: both parameters of quadro n.º 2 of anexo I in eutrophic sensitive zones.
* art. 14 n.ºs 1, 2, 4: coima frames, list of sanctioned provisions, 60/40 split.
* art. 15 n.º 2: two-yearly update of the programme and transmission by the following 30 June.

## Modelling choices
* Loads are integers in **grams of O₂ (CBO5) per day**. "e. p. superior a N" is `60 * N < load`,
  "inferior a N" is `load < 60 * N`; no rounding of the e.p. figure is assumed (art. 2 5) gives none).
* The receiving water is `fresh | estuary | coastal`; the zone is `sensitive | lessSensitive | normal`.
  Everything the statute leaves to the licensing entity (technical study accepted, treatment
  "adequado", authorisation granted) is a `Bool` input.
* Art. 2 6) is ambiguous: does the 20 % / 50 % reduction qualify only the "outro processo" or also
  the decantation process? Both readings are encoded (`primaryWide`, `primaryStrict`) and
  `primary_readings_differ` gives the exact difference.
* Art. 3 n.º 3: "prazo de adaptação de sete anos" is counted as the same calendar day seven years
  later (29 February is not adjusted; no such case is decided here).
* Art. 14 n.º 2 ("A negligência é punível") gives no separate maximum; the RGCO art. 17 n.º 4 halving
  is applied through `Law.Coimas.n4Allows` (imported, not restated).

## Findings
* `transition_gap_iff`, `transition_gap_fresh_2000`, `transition_gap_coastal_10000`,
  `gap_points_need_secondary`: depends on the reading. Art. 5 n.º 2 c) sets a deadline for loads
  «superior a 2000 e inferior a 10000, inclusive» in fresh water and estuaries, b) for «superior a
  10000 e inferior a 15000, inclusive», and art. 8 n.ºs 1 and 2 for «inferior a 2000» there and
  «inferior a 10000» in coastal water.
  - «inclusive» covers only the upper limit: an existing discharge of exactly 2000 e.p. into fresh
    water or an estuary, or of exactly 10000 e.p. into coastal water, has no deadline, though art. 5
    n.º 1 requires secondary treatment for its licence;
  - «inclusive» covers both limits, as in art. 4 n.º 1 b), «situado entre 2000 e 15000, inclusive»:
    the two points fall under art. 5 n.º 2 c) and b). No defect.

## Notes (not findings)
* The same strict/strict pattern leaves exactly 10000 e.p. in a sensitive zone outside both art. 6
  n.º 1 (">10000", mandatory) and n.º 5 ("<10000", optional): such a discharge just needs the art. 5
  secondary treatment (`art6_boundary_10000`). Exactly 150000 e.p. in less-sensitive coastal water is
  outside art. 7 n.º 1 ("inferior a 150000") and n.º 3 ("superior a 150000"): it simply needs
  secondary treatment. Both only make the rule stricter or leave it at the default; noted only.
* `art4_deadline_none_below_2000`: art. 4 n.º 1 sets no drainage deadline below 2000 e.p.
  `art4_sensitive_earliest`: in a sensitive zone above 10000 e.p. c) (1998) always prevails.
* `art6_deadline_before_art5`: where art. 6 n.º 3 applies, its 1998 deadline for the more rigorous
  treatment is never later than the art. 5 n.º 2 deadline for secondary treatment.
* Art. 14 n.º 1 does not list art. 7-A n.º 2 (added in 2021, after the 2004 wording of art. 14) nor
  art. 5 n.º 3; the frames lie within RGCO art. 17 maxima (`art14_within_rgco`). The euro figures
  are rounded escudo conversions (e.g. 3740 € vs the RGCO's 3740,98 €).
* Art. 2 1)–4), 7)–12) are pure definitions used as inputs here (secondary / appropriate treatment
  are levels of `Treatment`; their quality values are in anexo I, not in this batch).

## Left out
* Art. 3 n.ºs 1, 4; art. 7 n.º 2; art. 7-A n.º 1; art. 14 n.º 3; art. 15 n.ºs 1, 3, 4: competence and
  procedure only, covered in the definitions' scope notes rather than encoded.
* Anexo I (quality values, control procedures) and anexo II (zone criteria) are not in this batch.
-/

namespace Law.Acts.DL_152_1997.P007

open Law

/-! ## Art. 2 — population equivalent and primary treatment -/

/-- Source: DL 152/1997 [decreto] art. 2 n.º 5 (vigor 1900-01-01). One e.p. is a CBO5 load of 60 g O₂/day. -/
def gramsPerPE : Nat := 60

/-- A week of the year: average daily CBO5 load (g/day) and whether it is an exceptional
situation ("tais como as causadas por chuvas intensas"), a judgment input. -/
structure Week where
  avgLoad : Nat
  exceptional : Bool

/-- Source: DL 152/1997 [decreto] art. 2 n.º 5 (vigor 1900-01-01). The load of an agglomeration is the
maximum weekly average load received during a year, excluding exceptional weeks (g O₂/day). -/
def designLoad (weeks : List Week) : Nat :=
  Law.Coimas.maxL ((weeks.filter (fun w => !w.exceptional)).map Week.avgLoad)

/-- "e. p. superior a N". -/
def peAbove (load N : Nat) : Prop := gramsPerPE * N < load
/-- "e. p. inferior a N". -/
def peBelow (load N : Nat) : Prop := load < gramsPerPE * N

instance (l N : Nat) : Decidable (peAbove l N) := by unfold peAbove; infer_instance
instance (l N : Nat) : Decidable (peBelow l N) := by unfold peBelow; infer_instance

/-- An exceptional week never raises the design load. -/
theorem designLoad_ignores_exceptional (w : Week) (ws : List Week) (h : w.exceptional = true) :
    designLoad (w :: ws) = designLoad ws := by
  simp [designLoad, List.filter, h]

/-- Removal achieved by a treatment, in milli-percent (`Rate`). -/
structure Removal where
  decantation : Bool   -- physical/chemical process involving settling of suspended solids
  bod5 : Rate          -- CBO5 reduction
  tss : Rate           -- total suspended solids reduction

/-- Source: DL 152/1997 [decreto] art. 2 n.º 6 (vigor 1900-01-01). The reduction thresholds:
CBO5 by at least 20 % and SST by at least 50 %. -/
def meetsPrimaryReductions (r : Removal) : Prop := 20000 ≤ r.bod5 ∧ 50000 ≤ r.tss

/-- Source: DL 152/1997 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Wide reading: any decantation
process, or another process meeting the 20 % / 50 % reductions. -/
def primaryWide (r : Removal) : Prop := r.decantation = true ∨ meetsPrimaryReductions r

/-- Source: DL 152/1997 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Strict reading: the 20 % / 50 %
reductions qualify both alternatives. -/
def primaryStrict (r : Removal) : Prop := meetsPrimaryReductions r

/-- The two readings of art. 2 6) differ exactly on decantation processes that miss a reduction
threshold. -/
theorem primary_readings_differ (r : Removal) :
    (primaryWide r ∧ ¬ primaryStrict r) ↔
      (r.decantation = true ∧ (r.bod5 < 20000 ∨ r.tss < 50000)) := by
  unfold primaryWide primaryStrict meetsPrimaryReductions
  constructor
  · rintro ⟨h1 | h1, h2⟩
    · exact ⟨h1, by unfold Rate at *; omega⟩
    · exact absurd h1 h2
  · rintro ⟨h1, h2⟩
    exact ⟨Or.inl h1, by unfold Rate at *; omega⟩

/-! ## Art. 3 — review of zones -/

/-- Source: DL 152/1997 [decreto] art. 3 n.º 2 (vigor 2021-08-28). The identification of zones must be
revised at least every four years: a review on `next` respects the interval after `last`. -/
def reviewInTime (last next : Date) : Prop :=
  next ≤ ⟨last.y + 4, last.m, last.d⟩

/-- Source: DL 152/1997 [decreto] art. 3 n.º 3 (vigor 2021-08-28). When a review creates new
requirements, a seven-year adaptation period runs from the review. -/
def adaptationEnd (review : Date) (newRequirements : Bool) : Option Date :=
  if newRequirements then some ⟨review.y + 7, review.m, review.d⟩ else none

/-- The adaptation period (7 years) outlasts the review interval (4 years): a new review is due
before the previous adaptation period ends. -/
theorem adaptation_outlasts_review (r : Date) :
    (⟨r.y + 4, r.m, r.d⟩ : Date) < ⟨r.y + 7, r.m, r.d⟩ := by
  show (r.y + 4) * 10000 + r.m * 100 + r.d < (r.y + 7) * 10000 + r.m * 100 + r.d
  omega

/-! ## Common vocabulary -/

inductive Water | fresh | estuary | coastal
  deriving DecidableEq, Repr

inductive Zone | sensitive | lessSensitive | normal
  deriving DecidableEq, Repr

/-- Treatment levels used by arts. 5–8. `otherAdequate` is the art. 5 n.º 3 high-altitude case. -/
inductive Treatment | appropriate | primary | otherAdequate | secondary | moreStringent
  deriving DecidableEq, Repr

def d1998 : Date := ⟨1998, 12, 31⟩
def d2000 : Date := ⟨2000, 12, 31⟩
def d2005 : Date := ⟨2005, 12, 31⟩

/-- Earliest of two optional deadlines. -/
def earliest : Option Date → Option Date → Option Date
  | none, b => b
  | a, none => a
  | some a, some b => if a ≤ b then some a else some b

/-! ## Art. 4 — drainage systems -/

/-- Source: DL 152/1997 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Deadline for fully operational
drainage systems: a) 31-12-2000 above 15000 e.p.; b) 31-12-2005 between 2000 and 15000 e.p.
inclusive; c) 31-12-1998 above 10000 e.p. discharging into a sensitive zone. The earliest applies. -/
def drainageDeadline (load : Nat) (z : Zone) : Option Date :=
  let a := if peAbove load 15000 then some d2000 else none
  let b := if gramsPerPE * 2000 ≤ load ∧ load ≤ gramsPerPE * 15000 then some d2005 else none
  let c := if peAbove load 10000 ∧ z = .sensitive then some d1998 else none
  earliest c (earliest a b)

/-- Source: DL 152/1997 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Individual or other systems may be
authorised instead of drainage when drainage brings no environmental advantage or is excessively
costly, the alternative gives the same protection, and the licensing entity authorises. -/
def individualSystemsAllowed (noAdvantage excessiveCost sameProtection authorised : Bool) : Bool :=
  (noAdvantage || excessiveCost) && sameProtection && authorised

theorem art4_deadline_none_below_2000 (load : Nat) (z : Zone) (h : peBelow load 2000) :
    drainageDeadline load z = none := by
  unfold peBelow gramsPerPE at h
  have h1 : ¬ peAbove load 15000 := by unfold peAbove gramsPerPE; omega
  have h2 : ¬ (gramsPerPE * 2000 ≤ load ∧ load ≤ gramsPerPE * 15000) := by
    unfold gramsPerPE; omega
  have h3 : ¬ (peAbove load 10000 ∧ z = .sensitive) := by unfold peAbove gramsPerPE; omega
  simp only [drainageDeadline, if_neg h1, if_neg h2, if_neg h3, earliest]

theorem earliest_cases {x y : Option Date} {b : Date} (h : earliest x y = some b) :
    x = some b ∨ y = some b := by
  cases x <;> cases y <;> simp [earliest] at h ⊢
  · exact h
  · exact h
  · split at h <;> simp_all

theorem ite_some {c : Prop} [Decidable c] {d b : Date}
    (h : (if c then some d else none) = some b) : b = d := by
  split at h <;> simp_all

theorem earliest_d1998 (x : Option Date) (hx : ∀ b, x = some b → d1998 ≤ b) :
    earliest (some d1998) x = some d1998 := by
  cases x with
  | none => rfl
  | some b => simp [earliest, hx b rfl]

theorem art4_sensitive_earliest (load : Nat) (h : peAbove load 10000) :
    drainageDeadline load .sensitive = some d1998 := by
  have hc : peAbove load 10000 ∧ Zone.sensitive = .sensitive := ⟨h, rfl⟩
  unfold drainageDeadline
  dsimp only
  rw [if_pos hc]
  apply earliest_d1998
  intro b hb
  rcases earliest_cases hb with hb | hb <;> have := ite_some hb <;> subst this <;> decide

/-! ## Arts. 5–8 — treatment required for licensing -/

/-- A discharge of urban waste water. Judgment inputs are `Bool`s. -/
structure Discharge where
  load : Nat                       -- g CBO5/day (art. 2 5))
  water : Water
  zone : Zone
  /-- art. 6 n.º 4: outside a sensitive zone but contributing to its pollution -/
  contributesToSensitive : Bool := false
  /-- art. 6 n.º 2: zone-wide reduction of total P, in milli-percent -/
  zoneReductionP : Rate := 0
  /-- art. 6 n.º 2: zone-wide reduction of total N, in milli-percent -/
  zoneReductionN : Rate := 0
  /-- art. 6 n.º 5: the stricter requirements are imposed on a small discharge -/
  art6n5Imposed : Bool := false
  /-- art. 7 n.º 1 b): technical study shows the discharge does not deteriorate the environment -/
  noDeteriorationShown : Bool := false
  /-- art. 7 n.ºs 1 and 3: the licensing entity permits the derogation (n.º 3: after the procedure
  of art. 8 n.º 5 of the Directive) -/
  derogationGranted : Bool := false
  /-- art. 5 n.º 3: watercourse above 1500 m altitude -/
  above1500m : Bool := false

/-- Source: DL 152/1997 [decreto] art. 6 n.º 1 (vigor 2004-06-07). Above 10000 e.p., discharges into a
sensitive zone (or, n.º 4, contributing to its pollution) need more rigorous treatment; n.º 5
allows imposing the same on smaller ones. -/
def art6Applies (d : Discharge) : Prop :=
  (d.zone = .sensitive ∨ d.contributesToSensitive = true) ∧
    (peAbove d.load 10000 ∨ (peBelow d.load 10000 ∧ d.art6n5Imposed = true))

/-- Source: DL 152/1997 [decreto] art. 6 n.º 2 (vigor 2004-06-07). Dispensation: the zone's treatment
plants reduce total P and total N by at least 75 % each. -/
def art6Dispensed (d : Discharge) : Prop := 75000 ≤ d.zoneReductionP ∧ 75000 ≤ d.zoneReductionN

/-- Source: DL 152/1997 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Primary treatment may replace
secondary for discharges into less sensitive zones: coastal 10000 < e.p. < 150000 or estuary
2000 < e.p. < 10000 (n.º 1), or coastal above 150000 via the Directive's art. 8 n.º 5 procedure (n.º 3),
with the technical study and the entity's permission. -/
def art7Applies (d : Discharge) : Prop :=
  d.zone = .lessSensitive ∧ d.noDeteriorationShown = true ∧ d.derogationGranted = true ∧
    ((d.water = .coastal ∧ peAbove d.load 10000 ∧ peBelow d.load 150000) ∨
     (d.water = .estuary ∧ peAbove d.load 2000 ∧ peBelow d.load 10000) ∨
     (d.water = .coastal ∧ peAbove d.load 150000))

/-- Source: DL 152/1997 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Appropriate treatment for
fresh water and estuaries below 2000 e.p. and coastal water below 10000 e.p. -/
def art8Applies (d : Discharge) : Prop :=
  ((d.water = .fresh ∨ d.water = .estuary) ∧ peBelow d.load 2000) ∨
    (d.water = .coastal ∧ peBelow d.load 10000)

instance (d : Discharge) : Decidable (art6Applies d) := by unfold art6Applies; infer_instance
instance (d : Discharge) : Decidable (art6Dispensed d) := by unfold art6Dispensed; infer_instance
instance (d : Discharge) : Decidable (art7Applies d) := by unfold art7Applies; infer_instance
instance (d : Discharge) : Decidable (art8Applies d) := by unfold art8Applies; infer_instance

/-- Source: DL 152/1997 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Treatment a discharge must receive to
be licensed: secondary as a rule, save arts. 6, 7, 8; n.º 3: above 1500 m another adequate treatment.
Art. 6 (n.º 2 dispensation leading back to art. 5) comes first, as its n.º 5 overrides the size
classes. -/
def requiredTreatment (d : Discharge) : Treatment :=
  if art6Applies d ∧ ¬ art6Dispensed d then .moreStringent
  else if art8Applies d then .appropriate
  else if art7Applies d then .primary
  else if d.above1500m then .otherAdequate
  else .secondary

/-- Source: DL 152/1997 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Deadline for secondary treatment of
existing or planned discharges: a) 31-12-2000 above 15000 e.p.; b) 31-12-2005 above 10000 and up to
15000; c) 31-12-2005 above 2000 and up to 10000 into fresh water or estuaries. -/
def secondaryDeadline (load : Nat) (w : Water) : Option Date :=
  if peAbove load 15000 then some d2000
  else if peAbove load 10000 then some d2005
  else if peAbove load 2000 ∧ (w = .fresh ∨ w = .estuary) then some d2005
  else none

/-- Source: DL 152/1997 [decreto] art. 6 n.º 3 (vigor 2004-06-07). Deadline 31-12-1998 for the more
rigorous treatment of existing or planned discharges above 10000 e.p. -/
def stringentDeadline (d : Discharge) : Option Date :=
  if (d.zone = .sensitive ∨ d.contributesToSensitive = true) ∧ peAbove d.load 10000 then some d1998
  else none

/-- Source: DL 152/1997 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Existing or planned discharges
covered by n.º 1 must have appropriate treatment by 31-12-2005. -/
def appropriateDeadline (load : Nat) (w : Water) : Option Date :=
  if ((w = .fresh ∨ w = .estuary) ∧ peBelow load 2000) ∨ (w = .coastal ∧ peBelow load 10000)
  then some d2005 else none

/-- Some transition deadline (art. 5 n.º 2 or art. 8 n.º 2) exists for this load and water. -/
def hasTransitionDeadline (load : Nat) (w : Water) : Bool :=
  (secondaryDeadline load w).isSome || (appropriateDeadline load w).isSome

/-- Finding that depends on the reading: if «inclusive» in art. 5 n.º 2 covers only the upper limit,
the deadlines of arts. 5 n.º 2 and 8 n.º 2 cover every load except exactly 2000 e.p. (fresh water,
estuaries) and exactly 10000 e.p. (coastal water). No defect if it covers both limits. -/
theorem transition_gap_iff (load : Nat) (w : Water) :
    hasTransitionDeadline load w = false ↔
      ((w = .fresh ∨ w = .estuary) ∧ load = 60 * 2000) ∨ (w = .coastal ∧ load = 60 * 10000) := by
  cases w <;>
  simp only [hasTransitionDeadline, secondaryDeadline, appropriateDeadline, peAbove, peBelow,
    gramsPerPE] <;>
  (repeat' split) <;> (try simp_all) <;> omega

theorem transition_gap_fresh_2000 : hasTransitionDeadline 120000 .fresh = false := by decide
theorem transition_gap_coastal_10000 : hasTransitionDeadline 600000 .coastal = false := by decide

/-- At those two points art. 5 n.º 1 requires secondary treatment for the licence (outside sensitive
zones, no derogation, below 1500 m). If «inclusive» covers only the upper limit, no deadline goes
with it. -/
theorem gap_points_need_secondary :
    requiredTreatment { load := 120000, water := .fresh, zone := .normal } = .secondary ∧
    requiredTreatment { load := 600000, water := .coastal, zone := .normal } = .secondary := by
  decide

/-- Exactly 10000 e.p. in a sensitive zone escapes both art. 6 n.º 1 and n.º 5 (note). -/
theorem art6_boundary_10000 (imposed : Bool) :
    requiredTreatment
      ({ load := 600000, water := .fresh, zone := .sensitive, art6n5Imposed := imposed } :
        Discharge) = .secondary := by
  cases imposed <;> decide

/-- Where art. 6 n.º 3 sets a deadline, it is never later than the art. 5 n.º 2 one. -/
theorem art6_deadline_before_art5 (d : Discharge) (a b : Date)
    (h6 : stringentDeadline d = some a) (h5 : secondaryDeadline d.load d.water = some b) :
    a ≤ b := by
  unfold stringentDeadline at h6
  unfold secondaryDeadline at h5
  split at h6 <;> simp at h6
  subst h6
  repeat' (split at h5)
  all_goals (first | (simp at h5; done) | (simp at h5; subst h5; decide))

/-- A discharge is never subject to both art. 7 and art. 8 (disjoint size/water classes). -/
theorem art7_art8_disjoint (d : Discharge) : ¬ (art7Applies d ∧ art8Applies d) := by
  unfold art7Applies art8Applies peAbove peBelow gramsPerPE
  rintro ⟨⟨_, _, _, h7⟩, h8⟩
  rcases h7 with ⟨hw, h1, _⟩ | ⟨hw, h1, _⟩ | ⟨hw, h1⟩ <;>
  rcases h8 with ⟨hw', h2⟩ | ⟨hw', h2⟩ <;>
  simp_all <;> omega

/-! ## Art. 7-A n.º 2 -/

/-- Source: DL 152/1997 [decreto] art. 7-A n.º 2 (vigor 2021-08-28). Above 10 000 e.p., discharges in
sensitive zones subject to eutrophication (or their area of influence) must meet both quadro n.º 2
parameters (total P and total N) simultaneously. -/
def bothQuadro2Parameters (load : Nat) (eutrophicSensitiveOrInfluence : Bool) : Bool :=
  decide (peAbove load 10000) && eutrophicSensitiveOrInfluence

/-! ## Art. 14 — coimas -/

/-- Provisions whose violation is a contra-ordenação under art. 14 n.º 1. -/
inductive Provision
  | a4n1 | a4n2 | a5n1 | a5n2 | a5n4 | a6 | a8 | a10 | a12n1
  deriving DecidableEq, Repr

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 152/1997 [decreto] art. 14 n.º 1 (vigor 2004-06-07). Coima frame in cents: 1250–3740 €
(natural person), 2500–44890 € (legal person), for any provision of `Provision`. -/
def coimaFrame : Person → Nat × Nat
  | .singular => (125000, 374000)
  | .colectiva => (250000, 4489000)

/-- Source: DL 152/1997 [decreto] art. 14 n.º 2 (vigor 2004-06-07). Negligence is punishable; with
no separate maximum, RGCO art. 17 n.º 4 halves the maximum (via `Law.Coimas.n4Allows`). -/
def negligentCoimaAllowed (p : Person) (c : Nat) : Prop :=
  (coimaFrame p).1 ≤ c ∧ Law.Coimas.n4Allows (coimaFrame p).2 c

/-- Source: DL 152/1997 [decreto] art. 14 n.º 4 (vigor 2004-06-07). The coima goes 60 % to the State and
40 % to the licensing entity (exact, in units of 10⁻⁵ cent). -/
def coimaSplit (c : Cents) : Int × Int := (scaled c 60000, scaled c 40000)

instance (p : Person) (c : Nat) : Decidable (negligentCoimaAllowed p c) := by
  unfold negligentCoimaAllowed Law.Coimas.n4Allows; infer_instance

theorem art14_within_rgco :
    (coimaFrame .singular).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (coimaFrame .colectiva).2 ≤ Law.Coimas.rgcoMaxLeg := by decide

/-- Negligent natural persons: the halved maximum (1870 €) stays above the 1250 € minimum, so the
negligence frame is non-empty for both persons. -/
theorem negligent_frame_nonempty (p : Person) : ∃ c, negligentCoimaAllowed p c := by
  cases p
  · exact ⟨125000, by decide⟩
  · exact ⟨250000, by decide⟩

/-! ## Art. 15 n.º 2 -/

/-- Source: DL 152/1997 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The programme is updated every two
years and its information sent to the Commission by the following 30 June (taken as the first
30 June strictly after the update). -/
def transmissionDeadline (update : Date) : Date :=
  if update < ⟨update.y, 6, 30⟩ then ⟨update.y, 6, 30⟩ else ⟨update.y + 1, 6, 30⟩

/-- Source: DL 152/1997 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Next update due two years later. -/
def nextUpdateDue (update : Date) : Date := ⟨update.y + 2, update.m, update.d⟩

end Law.Acts.DL_152_1997.P007
