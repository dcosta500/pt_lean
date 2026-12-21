import Law.Common

/-!
# DR 6/2010 (licensing and technical rules for shooting complexes, ranges and fields), batch 007

## Articles formalized
* `[decreto]` art. 3 (vigor 1900-01-01): transitional regime: 180-day deadline to request licensing (n.º 1), 180-day
  deadline to complete pending files under penalty of refusal, with the art. 4 n.º 4 database exemption (n.º 2),
  provisional operation until the final decision unless the PSP decides otherwise (n.º 3).
* `[anexo]` art. 5 (vigor 1900-01-01): conditional approval (n.ºs 1-2), refusal without approval of the art. 4 n.º 2 g)
  system (n.º 3), five-year renewable alvará (n.ºs 4-5), fee and insurance as condition of effectiveness (n.º 6), one
  alvará per complex (n.º 7).
* `[anexo]` art. 9 (vigor 2021-09-24): generic ranges: firing points of at least 1 m x 1,5 m, side panels (n.º 1),
  table (n.º 2), outdoor canopy (n.ºs 3-4), FB2 glass (n.º 5), transit corridor with manual scoring (n.º 6).
* `[anexo]` art. 10 (vigor 1900-01-01): generic ranges: intermediate baffles with a 50 cm margin, structural
  requirements (prone position).
* `[anexo]` art. 18 (vigor 2021-09-24): outdoor precision sport ranges: firing-point minima for 25 m, 50 m and
  >= 100 m (n.ºs 1-3), 25 m dividers (n.º 4), floor (n.º 5), tables (n.ºs 6-7), corridor (n.º 8), cover (n.º 9).
* `[anexo]` art. 19 (vigor 1900-01-01): outdoor precision sport ranges: intermediate baffles (50 cm margin; 1,4 m
  firing height for 25 m, prone position for >= 50 m).
* `[anexo]` art. 31 (vigor 2021-09-24): outdoor dynamic boxes: U shape, rear line, firing beyond a line at least 2 m
  from it; other shapes allowed with the same regime.
* `[anexo]` art. 32 (vigor 2021-09-24): box berms and side walls: mean height 3 m, never below 2 m (n.º 1),
  absorbing material (n.º 2); n.º 3 (arts. 26 and 30 applicable) encoded as a flag in `boxCompliant`.
* `[anexo]` art. 33 (vigor 2021-09-24): indoor dynamic boxes: as outdoor, except mean height >= 2 m.
* `[anexo]` art. 38 (vigor 1900-01-01): unfenced shooting fields during sessions: fence to 100 m, signs every 50 m
  with red flags, nobody inside (n.º 1); verification by the field's responsible, enforcement by the police (n.º 2).
* `[anexo]` art. 54 (vigor 2021-09-24): hours: outdoor ranges 8-21 h unless PSP authorisation (n.º 1), soundproofed
  indoor ranges 7-24 h (n.º 2), fields 8 h to legal sunset (n.º 3).

## Modelling choices and readings
* Lengths in centimetres (`Nat`), times of day in minutes since midnight. "a espaços de 50 m" (art. 38) and "com o
  espaçamento de 25 m" (art. 26, read from the DB for comparison only) are read as maximum spacings.
* Art. 3: the decree's entry-into-force date is not in the DB text of this batch: parameter. "no prazo de 180 dias" is
  read as calendar days, deadline = entry + 180. Art. 3 n.º 3 grants provisional operation once the request is
  "apresentado", with no timeliness condition: a late request gives the same right
  (`mayOperateProvisionally` takes no timeliness input). Art. 3 n.º 1 attaches no consequence to lateness in this article (unlike
  n.º 2); any sanction for operating unlicensed lies in other acts, not read here. Noted, not a finding.
* Art. 5 n.º 4: alvará valid five years from issue (same day and month, five years later, exclusive); renewal (n.º 5)
  requires the issuing conditions again, so it is modelled with the same predicate. The tax amount (portaria) is
  outside the text.
* Art. 9 n.º 5: the EN 1522 class ordering is outside the DB: "no mínimo, da classe FB2" is a `Bool` input.
* Art. 9 n.º 1 a) has no maximum floor gap for the panels, while art. 18 n.º 4 c) caps it at 0,7 m: a panel 1,7 m high
  can sit with its bottom 3 m above the floor and still satisfy art. 9 (`art9_panel_no_floor_gap_cap`). The panel's
  purpose (to stop ejected cases) makes this a drafting asymmetry; noted.
* Judgement terms ("apropriadas", "aproximadamente 0,5 m x 0,6 m", "material que detenha", "trajectória provável mais
  desfavorável") are `Bool` inputs.
* Art. 32 / 33: wall heights are sampled as a list of heights (cm); "altura média" = arithmetic mean of the samples.
  For indoor boxes the mean floor of 2 m adds nothing to the per-point floor of 2 m (`indoor_mean_redundant`); for
  outdoor boxes the mean of 3 m binds (`outdoor_mean_binding`). Noted.
* Art. 32 n.º 3 applies art. 30, itself a remissão written for indoor precision ranges (arts. 14-16, 22, 24, 25); the
  same list is applied by art. 35 (placed in the indoor dynamic subsection) to "exteriores para tiro dinâmico".
  Indoor dynamic ranges get arts. 15-16 only through art. 33 ("as mesmas caraterísticas das boxes ... exteriores")
  and art. 32 n.º 3. Drafting oddity; noted, not a finding.
* Art. 54 n.º 2 covers only soundproofed indoor ranges; non-soundproofed indoor ranges get `none` (no hours rule).
  Art. 16 (generic) and art. 30 (indoor precision) require soundproofing anyway, so this only affects non-compliant
  ranges. Noted. The exterior PSP authorisation is modelled as lifting the window entirely (`none`).
* Art. 19 n.ºs 2-3 omit art. 10 n.º 2 d) ("construção em material que detenha"), which art. 23 supplies for the
  outdoor precision subsection; noted.

## Findings
* Art. 18 n.ºs 1-3: depends on the reading. They fix firing-point minima only for ranges «de 25 m»,
  «de 50 m» and «com dimensão igual ou superior a 100 m». Art. 9 n.º 1 (Secção II, "Carreiras de
  tiro genéricas") does not apply to sport ranges (Secção III).
  - An outdoor precision sport range can have another length: one of, e.g., 75 m has no minimum at
    all, and the minima are not monotone in range length. 50 m needs 1,25 m x 2,5 m, 75 m needs
    nothing, 100 m needs 1,6 m x 2,5 m (`art18_gap_between_50_and_100`, `art18_not_monotone`). The
    n.º 8 corridor (25 m and 50 m only) has the same gap.
  - 25 m and 50 m are the classes of these ranges below 100 m, so there is no 75 m range; or they
    are steps, and the rule for 50 m holds up to 100 m. No defect. No theorem encodes this reading.

## Left out
* Art. 38 n.º 2 (allocation of verification / enforcement) is recorded in a docstring only (no decidable condition).
-/

namespace Law.Acts.DR_6_2010.P007
open Law

/-! ## Decreto art. 3 — regime transitório -/

/-- Source: DR 6/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Deadline, in days after entry into force, for ranges
already operating to request licensing (n.º 1) and for pending files to deliver missing documents (n.º 2). -/
def transitionalDays : Nat := 180

/-- Source: DR 6/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Last day of the 180-day period counted from the
decree's entry into force (a parameter). -/
def transitionalDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays transitionalDays

/-- Source: DR 6/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The request of a range operating at entry into force
is timely when filed by the end of the 180-day period. -/
def requestTimely (entryIntoForce filed : Date) : Bool :=
  decide (filed.toDays ≤ entryIntoForce.toDays + transitionalDays)

/-- A document required by the Regulamento and not yet delivered in a pending file. -/
structure MissingDoc where
  /-- art. 4 n.º 4: the PSP can obtain it directly from public databases (dispensed). -/
  obtainableFromDatabases : Bool
  /-- day number (`Date.toDays`) of delivery, if delivered -/
  deliveredOn : Option Nat

/-- Source: DR 6/2010 [decreto] art. 3 n.º 2 (vigor 1900-01-01). A pending file (at the PSP, for a range operating at
entry into force) is refused ("sob pena de indeferimento") when some required document, not dispensed under art. 4
n.º 4 of the Regulamento, was not delivered within 180 days. -/
def pendingRefused (entryIntoForce : Date) (docs : List MissingDoc) : Bool :=
  docs.any fun d =>
    !d.obtainableFromDatabases &&
      match d.deliveredOn with
      | none => true
      | some t => decide (entryIntoForce.toDays + transitionalDays < t)

/-- Source: DR 6/2010 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Provisional operation: once the request was filed (or
the missing documents delivered), the range may operate until the final decision, unless the PSP decides otherwise by
a reasoned decision. The text sets no timeliness condition. -/
def mayOperateProvisionally (requestFiledOrDocsDelivered finalDecisionTaken pspReasonedBan : Bool) : Bool :=
  requestFiledOrDocsDelivered && !finalDecisionTaken && !pspReasonedBan

/-- A document obtainable from public databases never causes refusal under n.º 2, even if never delivered. -/
theorem db_docs_never_refuse (e : Date) (n : Nat) :
    pendingRefused e (List.replicate n ⟨true, none⟩) = false := by
  induction n with
  | zero => rfl
  | succ n ih => simp [pendingRefused, List.replicate_succ, List.any_cons] at *

/-! ## Anexo art. 5 — decisão e alvará -/

/-- Source: DR 6/2010 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Approval of the licensing request is barred, among other grounds ("designadamente"), when the
art. 4 n.º 2 g) soil/water protection system is not approved; other grounds are an input. -/
def mayApprove (gSystemApproved otherObstacle : Bool) : Bool :=
  gSystemApproved && !otherObstacle

/-- Source: DR 6/2010 [anexo] art. 5 n.ºs 1, 6 (vigor 1900-01-01). The alvará may be issued (or renewed, n.º 5) when
the request was approved, any conditions attached to approval are met (n.º 1), the fee is paid and the liability
insurance is proven (n.º 6). -/
def alvaraIssuable (approved conditionsMet feePaid insuranceProven : Bool) : Bool :=
  approved && conditionsMet && feePaid && insuranceProven

/-- Source: DR 6/2010 [anexo] art. 5 n.º 4 (vigor 1900-01-01). The alvará is granted for five years, renewable. -/
def alvaraYears : Nat := 5

/-- Source: DR 6/2010 [anexo] art. 5 n.º 4 (vigor 1900-01-01). The alvará issued on `issue` is valid on `t` when
`issue ≤ t` and `t` is before the same day five years later. -/
def alvaraValidOn (issue t : Date) : Bool :=
  decide (issue ≤ t) && decide (t < ⟨issue.y + alvaraYears, issue.m, issue.d⟩)

/-- Source: DR 6/2010 [anexo] art. 5 n.ºs 4-6 (vigor 1900-01-01). The licence is effective on `t` only with an alvará
valid on `t` (issue or renewal being the condition of effectiveness). -/
def licenceEffective (lastIssueOrRenewal : Option Date) (t : Date) : Bool :=
  match lastIssueOrRenewal with
  | some d => alvaraValidOn d t
  | none => false

/-- Source: DR 6/2010 [anexo] art. 5 n.º 7 (vigor 1900-01-01). A single alvará per shooting complex. -/
def alvaraCountOk (alvarasForComplex : Nat) : Bool := alvarasForComplex == 1

/-- Without approval of the g) system no alvará can be issued, whatever else holds. -/
theorem no_alvara_without_g_system (o c f i : Bool) :
    alvaraIssuable (mayApprove false o) c f i = false := by
  simp [alvaraIssuable, mayApprove]

/-! ## Anexo art. 9 — postos de tiro (carreiras genéricas) -/

/-- Side panels between firing points (all in cm). -/
structure Panel where
  height : Nat
  topAboveFloor : Nat
  beyondFiringLine : Nat
  behindRear : Nat
  stopsCases : Bool

/-- Source: DR 6/2010 [anexo] art. 9 n.º 1 a)-b) (vigor 2021-09-24). Panels: height >= 1,7 m, top >= 2 m above the
floor, extending >= 0,75 m beyond the firing line and >= 0,25 m at the rear, in material stopping ejected cases. -/
def art9PanelOk (p : Panel) : Bool :=
  p.stopsCases && decide (170 ≤ p.height) && decide (200 ≤ p.topAboveFloor) &&
    decide (75 ≤ p.beyondFiringLine) && decide (25 ≤ p.behindRear)

/-- Source: DR 6/2010 [anexo] art. 9 n.º 1 (vigor 2021-09-24). Minimum firing-point width x length for generic
ranges, cm. -/
def art9PostMin : Nat × Nat := (100, 150)

/-- Outdoor canopy over the firing line (cm). -/
structure Canopy where
  height : Nat
  forward : Nat
  backward : Nat
  stopsProjectiles : Bool
  antiRicochet : Bool

/-- Source: DR 6/2010 [anexo] art. 9 n.ºs 3-4 (vigor 2021-09-24). Outdoor canopy: height >= 2,2 m at the firing line,
>= 1 m forward and >= 3 m backward, stopping projectiles, anti-ricochet lining. -/
def art9CanopyOk (c : Canopy) : Bool :=
  c.stopsProjectiles && c.antiRicochet && decide (220 ≤ c.height) && decide (100 ≤ c.forward) &&
    decide (300 ≤ c.backward)

/-- A generic range as relevant to art. 9. -/
structure GenericRange where
  outdoor : Bool
  postWidth : Nat
  postLength : Nat
  panels : List Panel
  tablePerShooterAdequate : Bool
  canopy : Option Canopy
  hasGlassInFiringArea : Bool
  glassAtLeastFB2 : Bool
  manualScoringOrTargetChange : Bool
  hasTransitCorridor : Bool

/-- Source: DR 6/2010 [anexo] art. 9 (vigor 2021-09-24). Firing points of a generic range: dimensions and panels
(n.º 1), table (n.º 2), canopy for outdoor ranges (n.ºs 3-4), FB2 glass (n.º 5), corridor if manual (n.º 6). -/
def art9Compliant (r : GenericRange) : Bool :=
  decide (art9PostMin.1 ≤ r.postWidth) && decide (art9PostMin.2 ≤ r.postLength) &&
    r.panels.all art9PanelOk && r.tablePerShooterAdequate &&
    (!r.outdoor || (match r.canopy with | some c => art9CanopyOk c | none => false)) &&
    (!r.hasGlassInFiringArea || r.glassAtLeastFB2) &&
    (!r.manualScoringOrTargetChange || r.hasTransitCorridor)

/-! ## Anexo arts. 10 and 19 — espaldões intermédios -/

/-- Intermediate baffles. `clearance` = clearance (cm) by which the critical tangent trajectory of art. 10 n.º 1 /
art. 19 n.º 1 still hits the next baffle. -/
structure Baffles where
  clearance : Nat
  preventsLateralExit : Bool
  rectangular : Bool
  heightCatchesWorstTrajectory : Bool
  width : Nat
  rangeWidth : Nat
  antiRicochet : Bool
  stopsProjectiles : Bool

/-- Source: DR 6/2010 [anexo] art. 10 (vigor 1900-01-01). Generic ranges: margin >= 50 cm, no lateral exit (n.º 1);
rectangular, height for the worst trajectory from the prone position, full range width, anti-ricochet lining,
projectile-stopping construction (n.º 2 a)-d)). -/
def art10Compliant (b : Baffles) : Bool :=
  decide (50 ≤ b.clearance) && b.preventsLateralExit && b.rectangular && b.heightCatchesWorstTrajectory &&
    decide (b.rangeWidth ≤ b.width) && b.antiRicochet && b.stopsProjectiles

/-- Source: DR 6/2010 [anexo] art. 19 (vigor 1900-01-01). Outdoor precision sport ranges: margin >= 50 cm measured
from the cover front or a baffle, no lateral exit (n.º 1); for 25 m ranges the worst trajectory is taken from a
1,4 m firing height (n.º 2), for ranges >= 50 m from the prone position (n.º 3): `heightCatchesWorstTrajectory`
must be evaluated for that reference; rectangular, full width, anti-ricochet. Other lengths: only n.º 1. -/
def art19Compliant (lengthM : Nat) (b : Baffles) : Bool :=
  decide (50 ≤ b.clearance) && b.preventsLateralExit &&
    (if lengthM = 25 ∨ 50 ≤ lengthM then
      b.rectangular && b.heightCatchesWorstTrajectory && decide (b.rangeWidth ≤ b.width) && b.antiRicochet
    else true)

/-- Source: DR 6/2010 [anexo] art. 19 n.º 2 a) (vigor 1900-01-01). Reference firing height (cm) for 25 m ranges. -/
def art19FiringHeight25 : Nat := 140

/-! ## Anexo art. 18 — postos de tiro (exteriores, tiro de precisão desportivo) -/

/-- Source: DR 6/2010 [anexo] art. 18 n.ºs 1-3 (vigor 2021-09-24). Minimum width x depth (cm) of a firing point by
nominal range length (m): 25 m -> 1 x 1,5; 50 m -> 1,25 x 2,5; >= 100 m -> 1,6 x 2,5; other lengths: none. -/
def art18PostMin (lengthM : Nat) : Option (Nat × Nat) :=
  if lengthM = 25 then some (100, 150)
  else if lengthM = 50 then some (125, 250)
  else if 100 ≤ lengthM then some (160, 250)
  else none

/-- Divider between 25 m firing points (cm). -/
structure Divider where
  panel : Panel
  removableTransparentLight : Bool
  /-- `none` when it rests on the floor -/
  gapToFloor : Option Nat

/-- Source: DR 6/2010 [anexo] art. 18 n.º 4 (vigor 2021-09-24). 25 m dividers: removable, transparent, light frame,
stopping cases; a)-b) as art. 9; c) at most 0,7 m from the floor if not resting on it. -/
def art18DividerOk (d : Divider) : Bool :=
  d.removableTransparentLight && art9PanelOk d.panel &&
    (match d.gapToFloor with | none => true | some g => decide (g ≤ 70))

/-- An outdoor precision sport range as relevant to art. 18. -/
structure PrecisionRange where
  lengthM : Nat
  postWidth : Nat
  postDepth : Nat
  dividers : List Divider
  floorFlatSmoothNoVibration : Bool
  table25ApproxHalfBy06 : Bool
  removableTable : Bool
  manualScoringOrTargetChange : Bool
  hasTransitCorridor : Bool
  cover : Canopy

/-- Source: DR 6/2010 [anexo] art. 18 (vigor 2021-09-24). Firing points: n.ºs 1-3 minima, n.º 4 dividers (25 m),
n.º 5 floor, n.º 6 table (25 m), n.º 7 removable table (>= 50 m), n.º 8 corridor (25 m and 50 m, manual),
n.º 9 cover (>= 2,2 m, 1 m forward, 3 m back, anti-ricochet lining). -/
def art18Compliant (r : PrecisionRange) : Bool :=
  (match art18PostMin r.lengthM with
    | some (w, d) => decide (w ≤ r.postWidth) && decide (d ≤ r.postDepth)
    | none => true) &&
  (r.lengthM != 25 || (r.dividers.all art18DividerOk && r.table25ApproxHalfBy06)) &&
  r.floorFlatSmoothNoVibration &&
  (!(decide (50 ≤ r.lengthM)) || r.removableTable) &&
  (!(r.lengthM == 25 || r.lengthM == 50) || !r.manualScoringOrTargetChange || r.hasTransitCorridor) &&
  r.cover.antiRicochet && decide (220 ≤ r.cover.height) && decide (100 ≤ r.cover.forward) &&
    decide (300 ≤ r.cover.backward)

/-- Where art. 18 fixes a minimum, it is at least the generic art. 9 minimum. -/
theorem art18_ge_generic (n w d : Nat) (h : art18PostMin n = some (w, d)) :
    art9PostMin.1 ≤ w ∧ art9PostMin.2 ≤ d := by
  unfold art18PostMin at h
  split at h
  · cases h; decide
  · split at h
    · cases h; decide
    · split at h
      · cases h; decide
      · cases h

/-- Finding that depends on the reading: if a range can have any length, every length strictly
between 50 m and 100 m has no firing-point minimum. If 25 m and 50 m are closed classes, or steps,
there is no defect. -/
theorem art18_gap_between_50_and_100 (n : Nat) (h1 : 50 < n) (h2 : n < 100) : art18PostMin n = none := by
  unfold art18PostMin
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- The same finding, with the same reading: a 50 m range needs 1,25 m x 2,5 m and a 100 m range
1,6 m x 2,5 m, but a 75 m range has no minimum, so the minima are not monotone in range length. -/
theorem art18_not_monotone :
    art18PostMin 50 = some (125, 250) ∧ art18PostMin 75 = none ∧ art18PostMin 100 = some (160, 250) := by
  decide

/-- Art. 9 n.º 1 a) sets no cap on the panel's floor gap (art. 18 n.º 4 c) caps it at 70 cm): a 1,7 m panel whose
top is 4,7 m above the floor passes art. 9 though its bottom is 3 m up. -/
theorem art9_panel_no_floor_gap_cap :
    art9PanelOk ⟨170, 470, 75, 25, true⟩ = true ∧
      art18DividerOk ⟨⟨170, 470, 75, 25, true⟩, true, some (470 - 170)⟩ = false := by
  decide

/-! ## Anexo arts. 31-33 — boxes de tiro dinâmico -/

/-- Source: DR 6/2010 [anexo] art. 31 n.ºs 2-4 (vigor 2021-09-24). Minimum distance (cm) between the rear line (the
segment joining the ends of the U, or its equivalent in another admitted shape) and the line beyond which shooting
takes place. -/
def art31MinLineDistance : Nat := 200

/-- Source: DR 6/2010 [anexo] art. 31 n.º 3 (vigor 2021-09-24). The shooting line is validly placed (parallel to the
rear line, between it and the frontal berm, at least 2 m from the rear line) and a shot fired at distance `shooter`
from the rear line is allowed only beyond it. -/
def art31ShotAllowed (lineDist frontalBermDist shooter : Nat) : Bool :=
  decide (art31MinLineDistance ≤ lineDist) && decide (lineDist < frontalBermDist) && decide (lineDist < shooter)

/-- Mean height (cm) condition: sum >= mean * number of samples. -/
def meanAtLeast (hs : List Nat) (m : Nat) : Bool := decide (m * hs.length ≤ hs.sum)

/-- Source: DR 6/2010 [anexo] art. 32 n.ºs 1-3 (vigor 2021-09-24). Outdoor box: frontal berm and contiguous side walls
with mean height >= 3 m and no point below 2 m (samples `hs`, cm, from the box bed), absorbing material, and arts. 26
and 30 complied with (`arts26_30Ok`). -/
def outdoorBoxOk (hs : List Nat) (absorbing arts26_30Ok : Bool) : Bool :=
  hs != [] && meanAtLeast hs 300 && hs.all (fun h => decide (200 ≤ h)) && absorbing && arts26_30Ok

/-- Source: DR 6/2010 [anexo] art. 33 (vigor 2021-09-24). Indoor box: as the outdoor box, except mean height >= 2 m
(because of the roof). -/
def indoorBoxOk (hs : List Nat) (absorbing arts26_30Ok : Bool) : Bool :=
  hs != [] && meanAtLeast hs 200 && hs.all (fun h => decide (200 ≤ h)) && absorbing && arts26_30Ok

theorem sum_ge_of_all (hs : List Nat) (m : Nat) (h : hs.all (fun x => decide (m ≤ x)) = true) :
    m * hs.length ≤ hs.sum := by
  induction hs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.length_cons, List.sum_cons, Nat.mul_succ]
    have := ih h.2
    omega

/-- For indoor boxes the 2 m mean adds nothing to the 2 m per-point floor. -/
theorem indoor_mean_redundant (hs : List Nat) (a k : Bool) :
    indoorBoxOk hs a k = (hs != [] && hs.all (fun h => decide (200 ≤ h)) && a && k) := by
  unfold indoorBoxOk meanAtLeast
  cases hall : hs.all (fun h => decide (200 ≤ h))
  · simp
  · simp [sum_ge_of_all hs 200 hall]

/-- For outdoor boxes the 3 m mean binds: walls at 2,5 m everywhere fail. -/
theorem outdoor_mean_binding : outdoorBoxOk [250, 250] true true = false ∧ indoorBoxOk [250, 250] true true = true := by
  decide

/-! ## Anexo art. 38 — vedação dos campos de tiro -/

/-- Source: DR 6/2010 [anexo] art. 38 n.º 1 a) (vigor 1900-01-01). Projected distance (m) up to which the outer limit
of the safety zone is fenced, when there is no permanent fence. -/
def art38FenceDistanceM : Nat := 100

/-- Source: DR 6/2010 [anexo] art. 38 n.º 1 b) (vigor 1900-01-01). Maximum spacing (m) of the signs with red flags
along the perimeter of the safety zone. -/
def art38SignSpacingM : Nat := 50

/-- Source: DR 6/2010 [anexo] art. 26 (vigor 2021-09-24). For comparison: sign spacing (m) for outdoor precision ranges
without permanent fence, on a perimeter 50 m from the range. -/
def art26SignSpacingM : Nat := 25

/-- Source: DR 6/2010 [anexo] art. 38 n.º 1 (vigor 1900-01-01). During a session on a field without a permanent fence:
fence to 100 m projected distance (a), signs with red flags at most every 50 m along the perimeter (b), nobody
inside (c). With a permanent fence n.º 1 imposes nothing. Verification is for the field's responsible and enforcement
for the police authority of the area (n.º 2). -/
def art38SessionOk (permanentFence : Bool) (fencedDistanceM maxSignGapM : Nat) (flagsWithSigns personsInside : Bool) :
    Bool :=
  permanentFence ||
    (decide (art38FenceDistanceM ≤ fencedDistanceM) && decide (maxSignGapM ≤ art38SignSpacingM) &&
      flagsWithSigns && !personsInside)

/-- Minimum number of signs on a closed perimeter of `p` metres with gaps of at most `s` metres (s > 0). -/
def minSigns (p s : Nat) : Nat := (p + s - 1) / s

/-- On the same perimeter a field (art. 38) needs at most about half the signs of a range (art. 26): e.g. 1 km. -/
theorem field_vs_range_signs : minSigns 1000 art38SignSpacingM = 20 ∧ minSigns 1000 art26SignSpacingM = 40 := by
  decide

/-! ## Anexo art. 54 — períodos de funcionamento -/

/-- Kind of installation for the hours rule. -/
inductive Installation
  | outdoorRange (pspAuthorisation : Bool)
  | indoorRange (soundproofed : Bool)
  | field (sunsetMin : Nat)
  deriving DecidableEq

/-- Source: DR 6/2010 [anexo] art. 54 n.ºs 1-3 (vigor 2021-09-24). Allowed window [open, close] in minutes since
midnight: outdoor ranges 8-21 h unless authorised by the PSP National Directorate (no window); soundproofed indoor
ranges 7-24 h; fields 8 h to legal sunset. `none` = art. 54 sets no window. -/
def art54Window : Installation → Option (Nat × Nat)
  | .outdoorRange true => none
  | .outdoorRange false => some (8 * 60, 21 * 60)
  | .indoorRange true => some (7 * 60, 24 * 60)
  | .indoorRange false => none
  | .field sunset => some (8 * 60, sunset)

/-- Source: DR 6/2010 [anexo] art. 54 (vigor 2021-09-24). A session [start, stop] is allowed when it lies within the
window (or no window applies). -/
def art54SessionAllowed (i : Installation) (start stop : Nat) : Bool :=
  match art54Window i with
  | none => true
  | some (o, c) => decide (o ≤ start) && decide (stop ≤ c) && decide (start ≤ stop)

/-- Any session allowed at an unauthorised outdoor range is allowed at a soundproofed indoor range. -/
theorem indoor_window_contains_outdoor (s t : Nat) :
    art54SessionAllowed (.outdoorRange false) s t = true → art54SessionAllowed (.indoorRange true) s t = true := by
  simp [art54SessionAllowed, art54Window]; omega

/-- A field's window lies within the outdoor-range window exactly when sunset is no later than 21 h. -/
theorem field_within_outdoor_iff (sunset : Nat) :
    (∀ s t, art54SessionAllowed (.field sunset) s t = true → art54SessionAllowed (.outdoorRange false) s t = true)
      ↔ sunset ≤ 21 * 60 ∨ sunset < 8 * 60 := by
  constructor
  · intro h
    by_cases hs : 8 * 60 ≤ sunset
    · have := h (8 * 60) sunset (by simp [art54SessionAllowed, art54Window]; omega)
      simp [art54SessionAllowed, art54Window] at this; omega
    · omega
  · intro h s t
    simp [art54SessionAllowed, art54Window]; omega

end Law.Acts.DR_6_2010.P007
