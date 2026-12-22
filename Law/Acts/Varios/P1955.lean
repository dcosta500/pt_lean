import Law.Common

/-!
# Varios batch 1955: Portaria 36/2021, 324/2021, 237/2022, 29-B/2022, 54-Q/2023, 318-A/2023

## Articles formalized
* Portaria 36/2021 art. 3 (technical specifications of the 2021 collector coins: metal, fineness, mass with
  tolerance, diameter, edge, with the 'Arte da Laca' plain-edge exception) and art. 4 (issue limits and the number of
  proof coins per coin), checked against the face values of art. 2 n.º 2-4 (local defs with their own source).
* Portaria 324/2021 (Comunidade de Inserção, CI): art. 9 (capacity 100 / 30 / 10, up to 12 if justified), art. 10
  (24h every day with accommodation), art. 11 (stay up to 12 months, extensions of 6 to 12 months if justified),
  art. 16 (minimum teams of n.º 2-4, volunteers not counted, n.º 6 kitchen/laundry staff), art. 17 n.º 3 (at least one
  accessible room and one accessible sanitary installation), art. 22 (24 months to adapt from the entry into force of
  art. 24, local def).
* Portaria 237/2022 (swordfish): art. 2 (by-catch limit 5 % or one specimen; forfeiture after three consecutive years),
  art. 3 (81,2 / 18,8 % split, licensing priority, by-catch rule, forfeiture), art. 4 (joint management: deadlines,
  group quota as sum, no individual limit), art. 6 (equal redistribution, 70 % thresholds, opening by despacho,
  deduction of excess), art. 8 (closure of up to two months), art. 9 (prohibitions, 20 December closure, imputation
  to next year's quota).
* Portaria 29-B/2022 art. 12 (cessation grounds; triennial verification with 360 days of contributions) and art. 17
  n.º 2 (2022 enrolment kept for 36 months, otherwise restitution).
* Portaria 54-Q/2023 art. 2 k) (socalco), art. 3 (landscape elements and their size thresholds, 50 % cap of n.º 4),
  art. 4 n.º 2 (10 % shrub rule), art. 6 n.º 5-7 (conditionality exemptions, organic farms deemed compliant).
* Portaria 318-A/2023 art. 4 (cumulative conditions, five-day payment window, refusal), art. 6 (publication after
  payment, JOUE order, sending date = payment date), art. 7 (rectification grounds and deadline, one-year
  preservation, annulment never of the first notice sent), art. 12 (entry into force three months after publication).

## Modelling choices and readings
* Masses in mg, lengths in cm, areas in m², fineness and mass tolerances in per mille. Mass tolerances are relative
  ("14 g ... com uma tolerância de mais ou menos 3 %"); fineness tolerances ("teor de 92,5 % com uma tolerância de
  mais ou menos 1 %") are read as absolute percentage points.
* Months use `addMonths` (same day number, clamped). Working days use a calendar parameter `wd : Date → Bool`.
* Judgment-laden facts ("devidamente justificado", "fundamentada", "motivo devidamente justificado", "prejudiquem
  significativamente", the despacho decisions) are `Bool` inputs.
* Swordfish quotas, catches and percentages are kg (`Nat`); x % thresholds are compared by cross-multiplication.
* Portaria 237/2022 entered into force 2022-09-15 (art. 11: day after publication, DR of 2022-09-14). Portaria
  324/2021 was published 2021-12-29 and enters into force on the first working day after (art. 24). Portaria
  318-A/2023 was published 2023-10-25. Publication dates are from the DB headers.
* Portaria 324/2021 art. 16 n.º 4 "por cada 10 utentes" is modelled in both readings (ceiling / floor).
* Portaria 54-Q/2023 art. 3 n.º 3: the 25 m length thresholds are read on the metres summed at holding level.

## Findings
* Portaria 237/2022 art. 9 n.º 2 and n.º 4 apply "sempre que a pesca de espadarte tenha sido aberta
  ao abrigo do disposto no n.º 4 do artigo 6.º", but the opening is in art. 6 n.º 3; art. 6 n.º 4 is
  the deduction of excess. The defect is only the wrong reference: the 20 December closure and the
  imputation apply to the openings of n.º 3 (`closure_intended_applies`).
  `closedFrom20Dec_cited4_eq_false` and `imputedNextYear_cited4_eq_zero` show only where the number
  4 would lead if taken to the letter.
* Portaria 237/2022 art. 3 n.º 4 takes from vessels "licenciadas ao abrigo das alíneas b) e c) do
  n.º 2" "a quota total inicial que lhes foi atribuída" and the authorisation for directed fishing;
  but by n.º 3 those vessels hold no quota and may only take by-catch. The defect is the reference
  to vessels without a quota (`forfeitsSouthLiteral_eq_false`).
* Portaria 318-A/2023 art. 6 n.º 3: the fallback "na ausência de tal confirmação, antes de decorrido
  o prazo de 48 horas após a confirmação da receção" counts the 48 hours from the very confirmation
  whose absence makes them run. The defect is only the start of the period, which the text states
  wrongly; the DR publication is not barred for ever.
  `drMayPublishLiteral_eq_false_without_confirmation` shows only that the period, as written, has no
  start.

## Notes
* Portaria 36/2021 art. 4: for 'Escudo de São Tomé' and 'Vhils' the proof-coin ceiling exhausts the issue limit
  exactly (`escudo_vhils_limit_exhausted`), consistent with art. 2 n.º 5 (only b)-e) have normal finish). Letters d)
  and e) omit "dentro deste limite": read as within the limit anyway.
* Portaria 324/2021 art. 11 sets no overall cap on stay: justified successive extensions are unbounded
  (`no_overall_stay_cap`). Art. 16 n.º 4 readings differ at 11-12 users (`team_readings_differ_at_11`).
* Portaria 237/2022 has no forfeiture for the Anexo II quota holders in the South, unlike art. 2 n.º
  3 for those of Anexo I in the North (`north_south_forfeiture_asymmetry`). This is not a finding:
  the difference may be a choice.
* Portaria 237/2022 art. 6 n.º 2 b) requires "mais de 70 %" and n.º 3 "inferior a 70 %": exactly 70 % is on neither
  side (not a rule conflict, they are different measures). Art. 9 n.º 1 a) lets a general stock closure stop only
  vessels outside joint management; other letters do not mention it (EU closures apply anyway: not modelled).
* Portaria 54-Q/2023 art. 3 n.º 4 f)-g): unlined ditches outside rice fields qualify only when strictly between 2 m
  and 8 m wide, so ditches of exactly 2 m or 8 m fall under no letter (`unlined_ditch_boundary_gap`); boundary slip.
* Portaria 29-B/2022 art. 17 n.º 2: any loss of enrolment within 36 months triggers restitution, the text makes no
  exception for death (art. 12 n.º 1 b)); the first triennial check falls exactly at 36 months.

## Left out
Portaria 324/2021 art. 16 n.º 5 (duties of the team), art. 17 n.º 1-2, 4-6 (references to other diplomas and annexes);
Portaria 237/2022 art. 6 n.º 1, 5, 6 and art. 4 n.º 2 procedure (BMar, signatures); Portaria 54-Q/2023 art. 2
definitions other than k), art. 4 n.º 1 and art. 6 n.º 1-4 (annexes, technical guidance); Portaria 318-A/2023 art. 4
n.º 4, art. 6 n.º 2, 5 and art. 7 n.º 2 (system features).
-/

namespace Law.Acts.Varios.P1955

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- First working day strictly after `t` (search bounded to 31 days). -/
def nextWorkingDay (wd : Date → Bool) (t : Date) : Date :=
  go 31 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | n + 1, d => if wd d then d else go n (d.addDays 1)

/-- The `k`-th working day after `t`. -/
def addWorkingDays (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay wd (addWorkingDays wd t k)

/-- A simple calendar: Monday to Friday (holidays ignored), for examples only. -/
def weekdaysOnly (d : Date) : Bool := d.weekday < 5

/-! ## Portaria 36/2021: collector coins -/

inductive Metal | gold | silver | cupronickel
  deriving DecidableEq, Repr

inductive Finish | normal | proof
  deriving DecidableEq, Repr

inductive Edge | smoothIrregular | reeded | smooth
  deriving DecidableEq, Repr

/-- The six coins of art. 1 a)-f). -/
inductive Coin | escudoSaoTome | cavaloMarinho | aristides | dinheirosaurus | arteDaLaca | vhils
  deriving DecidableEq, Repr

/-- Source: Portaria 36/2021 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Face values (cents) of art. 2 n.º 2-4:
a) 2,50 €; b)-e) 5 €; f) 10 €. -/
def faceValue : Coin → Nat
  | .escudoSaoTome => 250
  | .vhils => 1000
  | _ => 500

/-- A technical specification: metal, nominal fineness and tolerance (per mille, absolute), nominal mass (mg) and
relative tolerance (per mille), diameter (mm), edge. `minOnly` marks "teor mínimo" (no upper bound). -/
structure Spec where
  metal : Metal
  fineness : Nat
  finenessTol : Nat
  minOnly : Bool
  massMg : Nat
  massTol : Nat
  diameterMm : Nat
  edge : Edge
  deriving DecidableEq, Repr

/-- Source: Portaria 36/2021 [corpo] art. 3 (vigor 2021-10-21). Specification for a face value, finish and metal:
n.º 1 2,50 € gold proof; n.º 2 a) 5 € cupronickel normal (plain edge for 'Arte da Laca'), b) 5 € silver proof,
c) 5 € gold proof; n.º 3 10 € silver proof. `none` when the portaria gives no such coin. -/
def spec (c : Coin) (f : Finish) (m : Metal) : Option Spec :=
  match faceValue c, f, m with
  | 250, .proof, .gold => some ⟨.gold, 999, 0, true, 15550, 20, 28, .smoothIrregular⟩
  | 500, .normal, .cupronickel =>
      some ⟨.cupronickel, 250, 15, false, 14000, 30, 30, if c = .arteDaLaca then .smooth else .reeded⟩
  | 500, .proof, .silver => some ⟨.silver, 925, 10, false, 14000, 15, 30, .reeded⟩
  | 500, .proof, .gold => some ⟨.gold, 999, 0, true, 15550, 20, 30, .reeded⟩
  | 1000, .proof, .silver => some ⟨.silver, 925, 10, false, 27000, 15, 40, .reeded⟩
  | _, _, _ => none

/-- Source: Portaria 36/2021 [corpo] art. 3 (vigor 2021-10-21). A struck coin (fineness per mille, mass mg)
conforms to the specification: fineness within tolerance (or at least the minimum), mass within the relative
tolerance, diameter and edge as specified. -/
def conforms (s : Spec) (fineness massMg diameterMm : Nat) (edge : Edge) : Bool :=
  (if s.minOnly then decide (s.fineness ≤ fineness)
   else decide (s.fineness ≤ fineness + s.finenessTol ∧ fineness ≤ s.fineness + s.finenessTol)) &&
  decide (s.massMg * (1000 - s.massTol) ≤ massMg * 1000 ∧ massMg * 1000 ≤ s.massMg * (1000 + s.massTol)) &&
  decide (diameterMm = s.diameterMm) && decide (edge = s.edge)

/-- Source: Portaria 36/2021 [corpo] art. 4 (vigor 1900-01-01). Issue limit (cents) per coin, a)-f). -/
def issueLimit : Coin → Nat
  | .escudoSaoTome => 625000
  | .cavaloMarinho => 13500000
  | .aristides => 14500000
  | .dinheirosaurus => 13500000
  | .arteDaLaca => 14750000
  | .vhils => 4000000

/-- Source: Portaria 36/2021 [corpo] art. 4 (vigor 1900-01-01). Maximum number of proof coins: (silver, gold). -/
def proofCeiling : Coin → Nat × Nat
  | .escudoSaoTome => (0, 2500)
  | .cavaloMarinho => (2000, 0)
  | .aristides => (2500, 1500)
  | .dinheirosaurus => (2000, 0)
  | .arteDaLaca => (2500, 2000)
  | .vhils => (4000, 0)

/-- Source: Portaria 36/2021 [corpo] art. 4 (vigor 1900-01-01). An issue plan (normal coins, silver proof, gold
proof) is authorised iff proof counts respect the ceilings and the total face value stays within the limit. -/
def issueAuthorised (c : Coin) (normal silverProof goldProof : Nat) : Bool :=
  decide (silverProof ≤ (proofCeiling c).1 ∧ goldProof ≤ (proofCeiling c).2 ∧
    (normal + silverProof + goldProof) * faceValue c ≤ issueLimit c)

def allCoins : List Coin := [.escudoSaoTome, .cavaloMarinho, .aristides, .dinheirosaurus, .arteDaLaca, .vhils]

/-- Minting every authorised proof coin never breaks the issue limit. -/
theorem proof_ceilings_within_limit :
    allCoins.all (fun c => issueAuthorised c 0 (proofCeiling c).1 (proofCeiling c).2) = true := by decide

/-- For 'Escudo de São Tomé' and 'Vhils' the proof ceiling uses the whole limit: no normal coin fits. -/
theorem escudo_vhils_limit_exhausted :
    ∀ c ∈ [Coin.escudoSaoTome, Coin.vhils],
      issueAuthorised c 1 (proofCeiling c).1 (proofCeiling c).2 = false ∧
      ((proofCeiling c).1 + (proofCeiling c).2) * faceValue c = issueLimit c := by decide

/-- The €5 silver proof mass band (±1,5 %) lies strictly inside the normal-finish band (±3 %). -/
theorem silver_proof_band_inside_normal (m : Nat) (c : Coin) (h : faceValue c = 500) :
    ∃ sp sn, spec c .proof .silver = some sp ∧ spec c .normal .cupronickel = some sn ∧
      (sp.massMg * (1000 - sp.massTol) ≤ m * 1000 ∧ m * 1000 ≤ sp.massMg * (1000 + sp.massTol) →
        sn.massMg * (1000 - sn.massTol) ≤ m * 1000 ∧ m * 1000 ≤ sn.massMg * (1000 + sn.massTol)) := by
  unfold spec; rw [h]
  refine ⟨_, _, rfl, rfl, ?_⟩
  intro hm; simp only at hm ⊢; omega

/-! ## Portaria 324/2021: Comunidade de Inserção -/

inductive CIModality | noAccommodation | accommodation | autonomousUnits
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2021 [decreto] art. 9 (vigor 2022-08-01). Maximum capacity: a) 100 without accommodation,
b) 30 with accommodation, c) 10 in autonomous functional units, or up to 12 when duly justified. -/
def maxCapacity (m : CIModality) (justified : Bool) : Nat :=
  match m with
  | .noAccommodation => 100
  | .accommodation => 30
  | .autonomousUnits => if justified then 12 else 10

def capacityOk (m : CIModality) (justified : Bool) (users : Nat) : Bool := decide (users ≤ maxCapacity m justified)

/-- Source: Portaria 324/2021 [decreto] art. 10 (vigor 1900-01-01). With accommodation the CI runs 24h every day
of the year; without it, daytime hours suited to the users (`daytimeAdequate`, a judgment). -/
def hoursOk (withAccommodation : Bool) (hoursPerDay daysPerYear daysInYear : Nat) (daytimeAdequate : Bool) : Bool :=
  if withAccommodation then decide (hoursPerDay = 24 ∧ daysPerYear = daysInYear) else daytimeAdequate

/-- Source: Portaria 324/2021 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Stay (months): initial period up to 12;
successive extensions each of 6 to 12 months and only in duly justified cases. -/
def stayOk (initial : Nat) (extensions : List (Nat × Bool)) : Bool :=
  decide (initial ≤ 12) && extensions.all (fun e => decide (6 ≤ e.1 ∧ e.1 ≤ 12) && e.2)

def totalStay (initial : Nat) (extensions : List (Nat × Bool)) : Nat :=
  initial + (extensions.map Prod.fst).foldr (· + ·) 0

/-- There is no overall cap: justified extensions can make the stay as long as wished. -/
theorem no_overall_stay_cap (n : Nat) :
    ∃ exts, stayOk 12 exts = true ∧ n ≤ totalStay 12 exts := by
  refine ⟨List.replicate n (12, true), ?_, ?_⟩
  · simp [stayOk]
  · unfold totalStay
    induction n with
    | zero => simp
    | succ k ih => simp [List.replicate_succ] at ih ⊢; omega

/-- A CI team. Allocations in percent. Volunteers are recorded but never counted (n.º 7). -/
structure Team where
  director : Bool
  technicians : List Nat        -- allocation (%) of each higher-education technician
  directCareAides : Nat         -- ajudantes de ação direta (or equivalent)
  auxFull : Nat                 -- auxiliares de serviços gerais full time
  auxPart : Nat                 -- auxiliares at least 50 %
  volunteers : Nat
  kitchenLaundryStaff : Bool

def countAtLeast (l : List Nat) (p : Nat) : Nat := (l.filter (fun a => decide (p ≤ a))).length

/-- Source: Portaria 324/2021 [decreto] art. 16 n.º 2 (vigor 1900-01-01). With accommodation (reference 30 users):
director, at least two technicians at 50 %, four direct-care aides, two auxiliaries (one full time, one at 50 %).
Source: Portaria 324/2021 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Volunteers do not count (not an input here). -/
def teamOkAccommodation (t : Team) : Bool :=
  t.director && decide (2 ≤ countAtLeast t.technicians 50 ∧ 4 ≤ t.directCareAides ∧ 1 ≤ t.auxFull ∧
    2 ≤ t.auxFull + t.auxPart)

/-- Source: Portaria 324/2021 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Without accommodation (reference 100
users): the technical team of n.º 2 and one auxiliary full time; direct-care aides optional. -/
def teamOkNoAccommodation (t : Team) : Bool :=
  t.director && decide (2 ≤ countAtLeast t.technicians 100 ∧ 1 ≤ t.auxFull)

/-- Source: Portaria 324/2021 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Autonomous units: at least one senior
technician and one direct-care aide per 10 users; `ceilReading` rounds "por cada 10 utentes" up, else down
(with a minimum of one, "pelo menos 1"). -/
def unitsRequired (ceilReading : Bool) (users : Nat) : Nat :=
  if ceilReading then max 1 ((users + 9) / 10) else max 1 (users / 10)

def teamOkUnits (ceilReading : Bool) (users : Nat) (t : Team) : Bool :=
  decide (unitsRequired ceilReading users ≤ countAtLeast t.technicians 1 ∧
    unitsRequired ceilReading users ≤ t.directCareAides)

/-- Source: Portaria 324/2021 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Own kitchen/laundry staff needed unless
those services are contracted out. -/
def serviceStaffOk (outsourced : Bool) (t : Team) : Bool := outsourced || t.kitchenLaundryStaff

/-- At 11 or 12 users (reachable under art. 9 c) when justified) the two readings of n.º 4 differ. -/
theorem team_readings_differ_at_11 :
    capacityOk .autonomousUnits true 11 = true ∧ unitsRequired true 11 = 2 ∧ unitsRequired false 11 = 1 := by
  decide

/-- Source: Portaria 324/2021 [decreto] art. 17 n.º 3 (vigor 1900-01-01). At least one room and one sanitary
installation usable by users with reduced mobility. -/
def accessibilityOk (accessibleRooms accessibleWCs : Nat) : Bool := decide (1 ≤ accessibleRooms ∧ 1 ≤ accessibleWCs)

/-- Publication date of Portaria 324/2021 (DB header: DR n.º 251/2021, 2021-12-29). -/
def pub324_2021 : Date := ⟨2021, 12, 29⟩

/-- Source: Portaria 324/2021 [decreto] art. 24 (vigor 1900-01-01). Entry into force: first working day after
publication. -/
def vigor324_2021 (wd : Date → Bool) : Date := nextWorkingDay wd pub324_2021

/-- Source: Portaria 324/2021 [decreto] art. 22 (vigor 1900-01-01). CI already operating must comply within 24
months of the entry into force. -/
def adaptationDeadline (wd : Date → Bool) : Date := addMonths (vigor324_2021 wd) 24

def adaptedInTime (wd : Date → Bool) (complied : Date) : Bool := decide (complied ≤ adaptationDeadline wd)

example : adaptationDeadline weekdaysOnly = ⟨2023, 12, 30⟩ := by decide +kernel

/-! ## Portaria 237/2022: swordfish -/

/-- Entry into force of Portaria 237/2022 (art. 11: day after publication on 2022-09-14). -/
def vigor237_2022 : Date := ⟨2022, 9, 15⟩

/-- Source: Portaria 237/2022 [decreto] art. 2 n.º 2 (vigor 1900-01-01). By-catch on board: swordfish weight at
most 5 % of retained catch, or a single specimen if its weight exceeds that. Also used for art. 3 n.º 3. -/
def bycatchOnBoardOk (swordKg retainedKg specimens : Nat) : Bool :=
  decide (swordKg * 100 ≤ 5 * retainedKg ∨ specimens ≤ 1)

/-- Source: Portaria 237/2022 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Same by-catch limit for vessels licensed
under n.º 2 in the South. -/
def bycatchSouthOk (swordKg retainedKg specimens : Nat) : Bool := bycatchOnBoardOk swordKg retainedKg specimens

/-- One year's record for forfeiture: did the vessel catch its full initial quota; was the failure justified. -/
structure YearRecord where
  year : Nat
  caughtFull : Bool
  justified : Bool

def unjustifiedMiss (r : YearRecord) : Bool := !r.caughtFull && !r.justified

/-- Three consecutive unjustified misses ending in year `y`, counting only years after the entry into force. -/
def threeMisses (recs : Nat → YearRecord) (y : Nat) : Bool :=
  decide (vigor237_2022.y + 1 + 2 ≤ y) &&
    unjustifiedMiss (recs (y - 2)) && unjustifiedMiss (recs (y - 1)) && unjustifiedMiss (recs y)

/-- Source: Portaria 237/2022 [decreto] art. 2 n.º 3 (vigor 1900-01-01). From the year after entry into force,
an Anexo I vessel that, for three consecutive years, does not catch its full initial quota without justification
loses the quota and the North directed-fishing authorisation (also inside joint management). -/
def forfeitsNorth (inAnexoI : Bool) (recs : Nat → YearRecord) (y : Nat) : Bool :=
  inAnexoI && threeMisses recs y

theorem forfeiture_not_before_2025 (recs : Nat → YearRecord) (y : Nat) (h : y < 2025) :
    forfeitsNorth true recs y = false := by
  simp [forfeitsNorth, threeMisses, vigor237_2022]; omega

/-- Source: Portaria 237/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). South quota split (per mille): 812 to
directed-fishing vessels (Anexo II key), 188 to by-catch. -/
def southDirectedShare : Nat := 812
def southBycatchShare : Nat := 188

theorem south_split_complete : southDirectedShare + southBycatchShare = 1000 := rfl

/-- Licensing status in the South: Anexo II directed quota, or one of the priorities of art. 3 n.º 2. -/
inductive SouthCat | anexoII | n2a | n2b | n2c
  deriving DecidableEq, Repr

/-- Source: Portaria 237/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Priority category of an applicant with
the required characteristics: a) partnership-agreement licence, b) North surface-longline licence, c) other
surface-longline licence; the first that applies. -/
def southPriority (partnership northLongline longline : Bool) : Option SouthCat :=
  if partnership then some .n2a else if northLongline then some .n2b else if longline then some .n2c else none

/-- Source: Portaria 237/2022 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Only Anexo II vessels hold an initial
quota and a directed-fishing authorisation; n.º 2 vessels fish swordfish only as by-catch. -/
def holdsSouthQuota : SouthCat → Bool
  | .anexoII => true
  | _ => false

/-- Source: Portaria 237/2022 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Literal text: vessels licensed under
n.º 2 b) and c) that miss "a quota total inicial que lhes foi atribuída" three years in a row lose quota and
directed-fishing authorisation. Losing a quota presupposes holding one. -/
def forfeitsSouthLiteral (c : SouthCat) (recs : Nat → YearRecord) (y : Nat) : Bool :=
  (c == .n2b || c == .n2c) && holdsSouthQuota c && threeMisses recs y

/-- Finding (wrong reference): the vessels that n.º 4 names hold no quota to lose, by n.º 3. -/
theorem forfeitsSouthLiteral_eq_false (c : SouthCat) (recs : Nat → YearRecord) (y : Nat) :
    forfeitsSouthLiteral c recs y = false := by
  cases c <;> simp [forfeitsSouthLiteral, holdsSouthQuota]

/-- An Anexo II (South) quota holder never forfeits, while an Anexo I (North) holder with the same
record does. Not a finding: the difference may be a choice. -/
theorem north_south_forfeiture_asymmetry :
    let recs : Nat → YearRecord := fun y => ⟨y, false, false⟩
    forfeitsNorth true recs 2025 = true ∧ forfeitsSouthLiteral .anexoII recs 2025 = false := by decide

/-- Source: Portaria 237/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Prior communication of joint management:
a) by 20 December of each year for vessels already in a producer organisation; b) within 20 working days of the
communication of the integration. -/
def jointCommTimely (wd : Date → Bool) (newIntegration : Option Date) (year : Nat) (comm : Date) : Bool :=
  match newIntegration with
  | none => decide (comm ≤ ⟨year, 12, 20⟩)
  | some integ => decide (comm ≤ addWorkingDays wd integ 20)

/-- Source: Portaria 237/2022 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The group quota is the sum of the
members' individual quotas. -/
def groupQuota (members : List Nat) : Nat := members.foldr (· + ·) 0

/-- Source: Portaria 237/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Members under joint management are not
bound by their individual quota. -/
def individualLimitApplies (joint : Bool) : Bool := !joint

/-- Source: Portaria 237/2022 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Equal redistribution: a) freed quotas
among all licensed annex vessels; b) quota reinforcements only among vessels that caught more than 70 % of their
initial quota in the previous year. Returns each eligible vessel's share (kg, rounded down). -/
def reinforcementEligible (prevCaught prevInitial : Nat) : Bool := decide (prevCaught * 100 > 70 * prevInitial)

def equalShare (pool eligible : Nat) : Nat := pool / eligible

/-- Source: Portaria 237/2022 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The despacho may open fishing when the
utilisation rate of the North quota on 30 September, or of the South quota on 31 August, is below 70 %; open only
to surface-longline vessels licensed for the area and, for mainland vessels, only those with annex quota. -/
def mayOpen (north : Bool) (year : Nat) (asOf : Date) (caught quota : Nat) : Bool :=
  decide (asOf = (if north then (⟨year, 9, 30⟩ : Date) else ⟨year, 8, 31⟩)) && decide (caught * 100 < 70 * quota)

def openedEligible (longlineArea mainland annexQuota : Bool) : Bool := longlineArea && (!mainland || annexQuota)

/-- Source: Portaria 237/2022 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Excess over a managed quota is deducted
from the next year's quota; what does not fit carries to later years. Returns (next quota, excess still owed). -/
def deductExcess (nextQuota excess : Nat) : Nat × Nat := (nextQuota - excess, excess - nextQuota)

theorem deduction_conserves (q e : Nat) :
    (q - (deductExcess q e).1) + (deductExcess q e).2 = e := by
  simp [deductExcess]; omega

/-- Source: Portaria 237/2022 [decreto] art. 8 (vigor 1900-01-01). An annual closure may last at most two months. -/
def closureOk (start finish : Date) : Bool := decide (start ≤ finish ∧ finish ≤ addMonths start 2)

/-- Situation of a vessel for art. 9 n.º 1. -/
inductive Regime
  | individual (caught quota : Nat)                -- a) quota not under joint management
  | southBycatch (pooledCaught southQuota : Nat)    -- b) art. 3 n.º 3 vessels
  | joint (groupCaught groupQuota : Nat)            -- c)
  | northBycatch (pooledCaught northQuota : Nat)    -- d) art. 2 n.º 2 vessels

/-- Source: Portaria 237/2022 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Swordfish fishing is prohibited:
a) individual quota fully caught, or the stock closed; b) 18,8 % of the South quota reached; c) group quota reached;
d) 8,5 % of the mainland North quota reached. -/
def prohibited (stockClosed : Bool) : Regime → Bool
  | .individual c q => decide (q ≤ c) || stockClosed
  | .southBycatch c q => decide (188 * q ≤ c * 1000)
  | .joint c q => decide (q ≤ c)
  | .northBycatch c q => decide (85 * q ≤ c * 1000)

/-- Joint management (art. 4 n.º 4 with art. 9 n.º 1 c)): with the same catch past its individual quota, a vessel
outside joint management must stop, while a member keeps fishing as long as the group quota is not reached. -/
theorem joint_member_beyond_individual (ownCaught ownQuota gc gq : Nat) (hq : ownQuota ≤ ownCaught) (h : gc < gq) :
    prohibited false (.individual ownCaught ownQuota) = true ∧ individualLimitApplies true = false ∧
      prohibited false (.joint gc gq) = false := by
  simp [individualLimitApplies, prohibited]; omega

/-- The paragraph of art. 6 that opens the fishery is n.º 3 (art. 6 n.º 4 deducts excess). -/
def art6ParagraphOpens (n : Nat) : Bool := n == 3

/-- Source: Portaria 237/2022 [decreto] art. 9 n.º 2 (vigor 1900-01-01). When fishing was "aberta ao abrigo do
disposto no n.º [cited] do artigo 6.º", it is prohibited from 00:00 of 20 December unless the whole quota was
reached earlier. `openedUnder` is the paragraph actually used to open (only n.º 3 can); `cited` is 4 literally. -/
def closedFrom20Dec (cited : Nat) (openedUnder : Option Nat) (year : Nat) (today : Date) : Bool :=
  match openedUnder with
  | some p => art6ParagraphOpens p && p == cited && decide ((⟨year, 12, 20⟩ : Date) ≤ today)
  | none => false

/-- Source: Portaria 237/2022 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Catches not landed by 31 December after
such an opening are charged to next year's quota, except when the quota is not in joint management or, being so,
the year's catches stay within the individual quota or the group quota. Returns the kg charged. -/
def imputedNextYear (cited : Nat) (openedUnder : Option Nat) (joint : Bool)
    (caught indivQuota groupCaught gQuota undischarged : Nat) : Nat :=
  match openedUnder with
  | some p =>
      if art6ParagraphOpens p && p == cited && joint && decide (indivQuota < caught) &&
        decide (gQuota < groupCaught) then undischarged else 0
  | none => 0

/-- Finding (wrong reference): with the number 4 taken to the letter (cited = 4), no opening would
lead to the 20 December closure. An illustration: the closure applies to the openings of art. 6 n.º
3. -/
theorem closedFrom20Dec_cited4_eq_false (o : Option Nat) (y : Nat) (d : Date) :
    closedFrom20Dec 4 o y d = false := by
  cases o with
  | none => rfl
  | some p =>
    simp only [closedFrom20Dec, art6ParagraphOpens]
    by_cases h : p = 3 <;> simp [h]

/-- The same wrong reference in art. 9 n.º 4: with cited = 4 nothing would be charged to the next
year. An illustration: the imputation applies to the openings of art. 6 n.º 3. -/
theorem imputedNextYear_cited4_eq_zero (o : Option Nat) (j : Bool) (a b c d e : Nat) :
    imputedNextYear 4 o j a b c d e = 0 := by
  cases o with
  | none => rfl
  | some p =>
    simp only [imputedNextYear, art6ParagraphOpens]
    by_cases h : p = 3 <;> simp [h]

/-- With the reference corrected to n.º 3, the closure applies from 20 December. -/
theorem closure_intended_applies : closedFrom20Dec 3 (some 3) 2024 ⟨2024, 12, 20⟩ = true := by decide

/-- Source: Portaria 237/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Swordfish caught after the limit or date
may not be kept on board, landed or sold, and must be returned to the sea. -/
def mustReturnToSea (stockClosed : Bool) (r : Regime) (closedByDate : Bool) : Bool :=
  prohibited stockClosed r || closedByDate

/-! ## Portaria 29-B/2022: RPAC -/

/-- Source: Portaria 29-B/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Grounds for cessation of the RPAC
registration: a) request, b) death, c) non-conformity of the record, d) abuse or fraud. -/
inductive CessationGround | request | death | nonConformity | abuseOrFraud
  deriving DecidableEq, Repr

/-- Source: Portaria 29-B/2022 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Verification dates: every three years
from the registration date. -/
def verificationDate (registered : Date) (k : Nat) : Date := addMonths registered (36 * k)

/-- Source: Portaria 29-B/2022 [decreto] art. 12 n.º 2 (vigor 1900-01-01). At a triennial verification the
registration survives iff arts. 7 and 9 are met, there are at least 360 days (consecutive or not) of contributions
in cultural activity since the last verification, and (n.º 3) a self-employed professional kept a cultural activity
open since then; otherwise it lapses. -/
def survivesVerification (meetsArts7and9 : Bool) (contributionDays : Nat) (selfEmployed activityOpen : Bool) :
    Bool :=
  meetsArts7and9 && decide (360 ≤ contributionDays) && (!selfEmployed || activityOpen)

/-- Source: Portaria 29-B/2022 [decreto] art. 17 n.º 2 (vigor 1900-01-01). A registration made in 2022 must be
kept for 36 months, failing which the subsidy received for suspension of cultural activity is to be returned. -/
def restitutionDue (registered : Date) (ended : Option Date) : Bool :=
  match ended with
  | some e => decide (registered.y = 2022) && decide (e < addMonths registered 36)
  | none => false

/-- The first triennial check (n.º 2 of art. 12) is exactly when the 36-month duty of art. 17 ends. -/
theorem first_check_ends_duty (r : Date) : verificationDate r 1 = addMonths r 36 := rfl

/-! ## Portaria 54-Q/2023: agricultural area and conditionality -/

/-- Source: Portaria 54-Q/2023 [decreto] art. 2 k) (vigor 2024-03-05). A terrace: platform up to 40 m deep with at
least 1 m of height difference between platforms, supported by a dry-stone wall or slope (cm). -/
def isTerrace (depthCm stepCm : Nat) (supported : Bool) : Bool :=
  decide (depthCm ≤ 4000 ∧ 100 ≤ stepCm) && supported

/-- Elements of art. 3 n.º 1. -/
inductive Element1
  | publicInterestTrees | treesInLine | grove | riceRoad | maracha | riceDrain | riceIrrigation
  | riparian | pond | terraceWall | heritage | slope
  deriving DecidableEq, Repr

/-- Measures of an element: width and holding-level length (cm), area (m²), plus flags. -/
structure Measure where
  widthCm : Nat
  lengthCm : Nat
  areaM2 : Nat
  classified : Bool         -- a) classified under Lei 53/2012 / h) in Endovélico
  permanentCrop : Bool      -- b) exclusion (vinhas em enforcado count, n.º 5)
  enforcadoVine : Bool
  watercourseHidden : Bool  -- n.º 2

/-- Source: Portaria 54-Q/2023 [decreto] art. 3 n.º 1 (vigor 2026-01-01). Size conditions of each element; widths
2-8 m and lengths of at least 25 m as stated; groves and ponds 0,01-0,5 ha. Source: Portaria 54-Q/2023 [decreto]
art. 3 n.º 2 (vigor 2026-01-01). Riparian gallery up to 24 m wide when the watercourse is hidden by canopy. Source:
Portaria 54-Q/2023 [decreto] art. 3 n.º 5 (vigor 2026-01-01). Vines in enforcado count as trees in line. -/
def qualifies1 (e : Element1) (m : Measure) : Bool :=
  match e with
  | .publicInterestTrees | .heritage => m.classified
  | .treesInLine => (!m.permanentCrop || m.enforcadoVine) && decide (2500 ≤ m.lengthCm)
  | .grove | .pond => decide (100 ≤ m.areaM2 ∧ m.areaM2 ≤ 5000)
  | .riceRoad => decide (200 < m.widthCm)
  | .maracha => decide (200 ≤ m.widthCm ∧ m.widthCm ≤ 800)
  | .riceDrain | .riceIrrigation => decide (200 ≤ m.widthCm ∧ m.widthCm ≤ 800 ∧ 2500 ≤ m.lengthCm)
  | .riparian =>
      decide (200 ≤ m.widthCm ∧ m.widthCm ≤ (if m.watercourseHidden then 2400 else 1200) ∧ 2500 ≤ m.lengthCm)
  | .terraceWall | .slope => true

/-- Elements of art. 3 n.º 4. -/
inductive Element4 | isolatedTree | farmPath | waterLine | hedge | otherWall | unlinedDrain | unlinedIrrigation
  deriving DecidableEq, Repr

/-- Source: Portaria 54-Q/2023 [decreto] art. 3 n.º 4 (vigor 2026-01-01). Width conditions (cm); wider limits in
Rede Natura 2000 for c)-e); isolated tree: arable land, crown over 8 m, at least 30 m from other trees. -/
def qualifies4 (e : Element4) (widthCm : Nat) (natura : Bool) (arable : Bool) (crownCm distCm : Nat) : Bool :=
  match e with
  | .isolatedTree => arable && decide (800 < crownCm ∧ 3000 ≤ distCm)
  | .farmPath => decide (widthCm ≤ 200)
  | .waterLine => decide (widthCm ≤ 200) || (natura && decide (widthCm < 800))
  | .hedge => decide (widthCm ≤ 200) || (natura && decide (widthCm < 1200))
  | .otherWall => decide (widthCm ≤ 200) || (natura && decide (widthCm < 600))
  | .unlinedDrain | .unlinedIrrigation => decide (200 < widthCm ∧ widthCm < 800)

/-- Source: Portaria 54-Q/2023 [decreto] art. 3 n.º 4 (vigor 2026-01-01). The n.º 4 elements count in the useful
area only if they occupy at most 50 % of it and do not significantly hinder farming. -/
def n4ElementsCount (elementsM2 usefulM2 : Nat) (significantHarm : Bool) : Bool :=
  decide (elementsM2 * 2 ≤ usefulM2) && !significantHarm

/-- An unlined ditch of exactly 2 m or 8 m outside rice fields qualifies under no letter of n.º 4. -/
theorem unlined_ditch_boundary_gap (n a : Bool) (c d : Nat) :
    qualifies4 .unlinedDrain 200 n a c d = false ∧ qualifies4 .unlinedDrain 800 n a c d = false := by
  simp [qualifies4]

/-- Source: Portaria 54-Q/2023 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Arable sub-plots with spontaneous
temporary grassland or fallow are fully eligible when spontaneous shrubs over 50 cm cover at most 10 % of the area. -/
def fullyEligibleArable (shrubM2 areaM2 : Nat) : Bool := decide (shrubM2 * 10 ≤ areaM2)

/-- Source: Portaria 54-Q/2023 [decreto] art. 6 n.º 5 (vigor 2026-03-13). Exempt from conditionality control and
sanctions: a) holdings up to 10 ha of eligible area. Source: Portaria 54-Q/2023 [decreto] art. 6 n.º 6 (vigor
2026-03-13). Small-farmer beneficiaries are exempt from the whole system. Areas in m². -/
def conditionalityExempt (eligibleM2 : Nat) (smallFarmer : Bool) : Bool :=
  smallFarmer || decide (eligibleM2 ≤ 100000)

/-- Source: Portaria 54-Q/2023 [decreto] art. 6 n.º 5 (vigor 2026-03-13). b) For BCAA 7, holdings up to 30 ha of
declared agricultural area are exempt (on top of the general exemption). -/
def bcaa7Exempt (eligibleM2 agriculturalM2 : Nat) (smallFarmer : Bool) : Bool :=
  conditionalityExempt eligibleM2 smallFarmer || decide (agriculturalM2 ≤ 300000)

/-- Source: Portaria 54-Q/2023 [decreto] art. 6 n.º 7 (vigor 2026-03-13). Certified organic areas comply with
BCAA 1, 3, 4, 5, 6 and 7. -/
def organicDeemedCompliant (bcaa : Nat) : Bool := bcaa ∈ [1, 3, 4, 5, 6, 7]

/-! ## Portaria 318-A/2023: publication of public-procurement notices -/

/-- Source: Portaria 318-A/2023 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Only notices duly filled in, validated
and paid are published. -/
def publishable (filled validated paid : Bool) : Bool := filled && validated && paid

/-- Source: Portaria 318-A/2023 [decreto] art. 4 n.º 2 (vigor 1900-01-01). After submission the notice waits for
payment for at most five consecutive days. Source: Portaria 318-A/2023 [decreto] art. 4 n.º 3 (vigor 1900-01-01).
It is refused if payment has not been made when that period ends. -/
def paymentDeadline (submitted : Date) : Date := submitted.addDays 5

def refused (submitted : Date) (paidOn : Option Date) (today : Date) : Bool :=
  decide (paymentDeadline submitted < today) &&
    match paidOn with
    | some p => decide (paymentDeadline submitted < p)
    | none => true

/-- Source: Portaria 318-A/2023 [decreto] art. 6 n.º 4 (vigor 1900-01-01). For counting periods, the sending date
is the payment date. Source: Portaria 318-A/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Publication only after
validation of payment. -/
def sendingDate (paidOn : Date) : Date := paidOn

/-- Source: Portaria 318-A/2023 [decreto] art. 6 n.º 3 (vigor 1900-01-01). When the notice also goes
to the JOUE, DR publication (time in hours) waits for the confirmation of receipt or, without it,
for 48 hours after "a confirmação da receção". To the letter, that period has no start, which the
model writes as `false`. -/
def drMayPublishLiteral (joue : Bool) (confirmation : Option Nat) (t : Nat) : Bool :=
  if !joue then true else
  match confirmation with
  | some c => decide (c ≤ t)
  | none => false   -- 48 h after a confirmation that does not exist

/-- Alternative reading: without confirmation, 48 hours counted from an anchor `anchor` (e.g. the sending time). -/
def drMayPublishAnchored (joue : Bool) (confirmation : Option Nat) (anchor t : Nat) : Bool :=
  if !joue then true else
  match confirmation with
  | some c => decide (c ≤ t)
  | none => decide (anchor + 48 ≤ t)

/-- Finding (start of the period): without confirmation, the 48 hours as written have no start. It
does not mean that the DR publication can never occur. -/
theorem drMayPublishLiteral_eq_false_without_confirmation (t : Nat) :
    drMayPublishLiteral true none t = false := rfl

theorem joue_readings_differ : drMayPublishLiteral true none 100 = false ∧
    drMayPublishAnchored true none 0 100 = true := by decide

/-- Grounds for a rectification. -/
inductive RectGround | grammatical | spelling | calculation | analogous | textDivergence | substantive
  deriving DecidableEq, Repr

/-- Source: Portaria 318-A/2023 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Rectification only for grammatical,
spelling, calculation or analogous slips, or divergence between original and published text. Source: Portaria
318-A/2023 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Rectifications, alterations and annulments only up to the
deadline for applications or tenders. -/
def rectificationAllowed (g : RectGround) (deadline today : Date) : Bool :=
  g != .substantive && decide (today ≤ deadline)

def changeInTime (deadline today : Date) : Bool := decide (today ≤ deadline)

/-- Source: Portaria 318-A/2023 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The filled form is preserved for at most
one year after publication. -/
def formPreservedUntil (published : Date) : Date := addMonths published 12

/-- Source: Portaria 318-A/2023 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Annulment of notice number `i` (0 = sent
first) among `n` notices of the same procedure: only when two or more were published, never the first sent, and not
in a rectification or alteration case. -/
def annulmentAllowed (n i : Nat) (isRectOrAlt : Bool) : Bool :=
  !isRectOrAlt && decide (2 ≤ n ∧ 0 < i ∧ i < n)

theorem first_notice_never_annulled (n : Nat) (b : Bool) : annulmentAllowed n 0 b = false := by
  simp [annulmentAllowed]

/-- Publication date of Portaria 318-A/2023 (DB header: DR n.º 207/2023, 1.º Suplemento, 2023-10-25). -/
def pub318A_2023 : Date := ⟨2023, 10, 25⟩

/-- Source: Portaria 318-A/2023 [decreto] art. 12 (vigor 1900-01-01). Entry into force three months after
publication. -/
def vigor318A_2023 : Date := addMonths pub318A_2023 3

example : vigor318A_2023 = ⟨2024, 1, 25⟩ := by decide

end Law.Acts.Varios.P1955
