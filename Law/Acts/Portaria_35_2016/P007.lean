import Law.Common

/-!
# Portaria 35/2016, batch 007: State co-payment of diabetes self-monitoring devices

## Articles formalized
* art. 5 (maximum retail prices, PVP): the general table (n.º 1), the SNS-user table (n.º 2, with the
  interstitial-glucose sensor), the 10 % reduction for packs of more than 50 blood-glucose strips (n.º 3), and
  prices below the maximum being free (n.º 4).
* art. 6 n.ºs 1–2 (co-payment): 85 % for test strips and sensors, 100 % for needles, syringes and lancets, of the
  n.º 2 maximum or of the lower price charged; only for SNS beneficiaries with a prescription.
* art. 8 (aperfeiçoamento, indeferimento liminar): 20 working days for INFARMED, 10 working days for the
  applicant from notification, the three grounds of liminary rejection.
* art. 9 (complementary instruction): the period fixed by INFARMED is at most 180 days; non-compliance is a
  ground for extinction.
* art. 10 n.º 2 (CATS opinions): 10 working days for objections from notification.
* art. 13 (decision period): 75 days, suspended while the applicant is notified under arts. 9, 10 and 11.
* art. 17 n.ºs 2 and 4 (publication): the PVP maximum applies immediately after the decision; list
  inclusion/exclusion until day 15 of the month, effective from the 1st of the next month.
* art. 19 (price revision): annual, extraordinary, or exceptional (public interest, manufacturer's initiative);
  changes on the 1st of a month, communicated to INFARMED at least 20 days before.
* art. 20 (regulation): 30 days from publication (2016-03-01) for the technical norms and SPMS specifications;
  60 days from the publication of the specifications for the adaptation of the systems.

## Modelling choices and readings
* Prices are in micro-euros (`MicroEur`, 10⁻⁶ €): the statute quotes four decimals (0,5002 EUR) and the n.º 3
  reduction adds a fifth, so both are exact. Co-payments are kept exact as `price × rate` (rate in milli-percent,
  as `Law.scaled`), i.e. in units of 10⁻¹¹ €; the statute does not say how to round.
* art. 5 n.º 1 has no sensor line: the general maximum is `none` for the sensor.
* art. 5 n.º 3 reduces only "o preço unitário referido no número anterior" (n.º 2, SNS table) and only for
  blood-glucose strips; the n.º 1 general price and ketone strips are not reduced.
* art. 6 n.º 2: the percentage applies to `min charged maximum`. A charged price above the maximum is unlawful
  (art. 5); the `min` keeps the State's share capped at the maximum in that case.
* art. 6 condition "pessoas com diabetes" and "beneficiários do SNS que apresentem prescrição médica" are Bool inputs.
* Periods are counted as day indices in the unit the statute names (working days for arts. 8 and 10, plain "dias"
  for arts. 9, 13 and 20); the counting rules of the general administrative law are not modelled.
* art. 17 n.º 4 "ocorre até ao dia 15 de cada mês, produzindo efeitos a partir do primeiro dia do mês seguinte":
  read as monthly cycles; a change ready by day 15 takes effect on the 1st of the next month, one ready later
  waits for the next cycle (1st of the month after).
* art. 9 "constitui fundamento para extinção" and art. 19 n.º 2 "motivos de interesse público" are judgment
  inputs: the model returns whether the ground exists, not whether INFARMED uses it.

## Findings
None.

## Notes (not findings)
* art. 5 n.º 3 creates a cliff: the maximum for a 51-strip pack (51 × 0,32922 € = 16,79022 €) is below that of a
  50-strip pack (50 × 0,3658 € = 18,29 €) (`bigPack_cliff`). It is a deliberate volume discount; not reported.
* Every SNS maximum is strictly below the general maximum (`sns_below_general`).
* With needles/syringes/lancets at or below the maximum the patient pays nothing (`full_share_zero_copay`).
* art. 13 n.º 2 suspends the period for notifications under arts. 9, 10 and 11, but not under art. 8 (aperfeiçoamento):
  the 20 + 10 working days of art. 8 run inside the 75 days (`art8_not_suspended`). Art. 11 deals with the
  audiência prévia, not with "elementos e esclarecimentos". Drafting points, not reported.
* art. 17 n.º 2 (immediate effect of the PVP maximum) vs. art. 19 n.º 3 (price changes on the 1st of a month): n.º 2
  concerns the price resulting from the procedure, art. 19 later revisions; no conflict is claimed.
* Left out: art. 6 n.º 3 (billing through the ARS "nos mesmos termos" as medicines), art. 10 n.º 1, art. 17 n.ºs 1,
  3 (reference to Portaria 195-C/2015 art. 21 n.º 2, not read here), 5–9: organisational or referential.
-/

namespace Law.Acts.Portaria_35_2016.P007

open Law

/-- Money in micro-euros (10⁻⁶ €). -/
abbrev MicroEur := Int

/-- The devices priced by art. 5. -/
inductive Device
  | glucoseStrip      -- a) determinação de glicose no sangue
  | ketonemiaStrip    -- b) determinação de cetonemia
  | urineKetoneStrip  -- c) corpos cetónicos na urina
  | needleSyringe     -- d) agulhas e seringas
  | lancet            -- e) lancetas
  | glucoseSensor     -- n.º 2 f) sensor para determinação de glicose intersticial
  deriving DecidableEq, Repr

/-! ## art. 5 — maximum retail prices -/

/-- Source: Portaria 35/2016 [decreto] art. 5 n.º 1 (vigor 2018-01-12). General unit PVP maximum (no sensor line). -/
def maxPvpGeneral : Device → Option MicroEur
  | .glucoseStrip => some 500200
  | .ketonemiaStrip => some 1458800
  | .urineKetoneStrip => some 104900
  | .needleSyringe => some 98300
  | .lancet => some 78600
  | .glucoseSensor => none

/-- Source: Portaria 35/2016 [decreto] art. 5 n.º 2 (vigor 2018-01-12). Unit PVP maximum for identified SNS users with
a medical prescription. -/
def maxPvpSnsTable : Device → MicroEur
  | .glucoseStrip => 365800
  | .ketonemiaStrip => 1312900
  | .urineKetoneStrip => 76700
  | .needleSyringe => 71900
  | .lancet => 57500
  | .glucoseSensor => 53000000

/-- Source: Portaria 35/2016 [decreto] art. 5 n.º 3 (vigor 2018-01-12). Packs of more than 50 blood-glucose strips:
10 % off the n.º 2 unit price, which becomes the PVP maximum. -/
def maxPvpSns (d : Device) (packSize : Nat) : MicroEur :=
  if d = .glucoseStrip ∧ 50 < packSize then maxPvpSnsTable d * 9 / 10 else maxPvpSnsTable d

/-- Source: Portaria 35/2016 [decreto] art. 5 n.º 4 (vigor 2018-01-12). A unit price is lawful iff it does not exceed
the applicable maximum ("podem ser livremente praticados preços inferiores"); `none` = no maximum fixed. -/
def priceLawful (snsUser : Bool) (d : Device) (packSize : Nat) (p : MicroEur) : Bool :=
  if snsUser then decide (p ≤ maxPvpSns d packSize)
  else match maxPvpGeneral d with
    | some m => decide (p ≤ m)
    | none => true

/-- The n.º 3 reduction is exact in micro-euros (no rounding hidden by `/ 10`). -/
theorem reduction_exact : maxPvpSnsTable .glucoseStrip * 9 % 10 = 0 := by decide

theorem sns_below_general :
    ∀ d m, maxPvpGeneral d = some m → maxPvpSns d 1 < m := by
  intro d m h; cases d <;> simp [maxPvpGeneral] at h <;> subst h <;> decide

/-- The pack-size cliff of n.º 3: 51 strips may cost at most less than 50 strips. -/
theorem bigPack_cliff :
    51 * maxPvpSns .glucoseStrip 51 < 50 * maxPvpSns .glucoseStrip 50 := by decide

/-! ## art. 6 — State co-payment -/

/-- Source: Portaria 35/2016 [decreto] art. 6 n.º 1 a) b) (vigor 2018-01-12). Co-payment rate (milli-percent): 85 % for
test strips and sensors, 100 % for needles, syringes and lancets. -/
def shareRate : Device → Rate
  | .glucoseStrip | .ketonemiaStrip | .urineKetoneStrip | .glucoseSensor => 85000
  | .needleSyringe | .lancet => 100000

/-- Source: Portaria 35/2016 [decreto] art. 6 n.º 1, n.º 2 (vigor 2018-01-12). Maximum State share of one unit, exact in
10⁻¹¹ € (micro-euro × milli-percent): the rate applies to the charged price when below the n.º 2 maximum, otherwise to
the maximum; nothing outside SNS beneficiaries with diabetes and a prescription. -/
def stateShare (snsWithPrescription diabetic : Bool) (d : Device) (packSize : Nat) (charged : MicroEur) : Int :=
  if snsWithPrescription && diabetic then
    scaled (min charged (maxPvpSns d packSize)) (shareRate d)
  else 0

/-- Patient's part of one unit, same units. -/
def patientPart (sns diabetic : Bool) (d : Device) (n : Nat) (charged : MicroEur) : Int :=
  charged * 100000 - stateShare sns diabetic d n charged

theorem share_le_price (s b : Bool) (d : Device) (n : Nat) (p : MicroEur) (hp : 0 ≤ p) :
    0 ≤ patientPart s b d n p := by
  unfold patientPart stateShare scaled MicroEur at *
  have h1 := Int.min_le_left p (maxPvpSns d n)
  generalize min p (maxPvpSns d n) = q at *
  split <;> cases d <;> (try simp only [shareRate]) <;> omega

theorem full_share_zero_copay (d : Device) (n : Nat) (p : MicroEur)
    (hd : d = .needleSyringe ∨ d = .lancet) (hp : p ≤ maxPvpSns d n) :
    patientPart true true d n p = 0 := by
  unfold patientPart stateShare scaled
  have hm : min p (maxPvpSns d n) = p := Int.min_eq_left hp
  rcases hd with rfl | rfl <;> simp [hm, shareRate]

theorem share_capped (s b : Bool) (d : Device) (n : Nat) (p : MicroEur) :
    stateShare s b d n p ≤ scaled (max 0 (maxPvpSns d n)) (shareRate d) := by
  unfold stateShare scaled
  have hr0 : 0 ≤ shareRate d := by cases d <;> decide
  split
  · apply Int.mul_le_mul_of_nonneg_right _ hr0
    exact Int.le_trans (Int.min_le_right _ _) (Int.le_max_right _ _)
  · exact Int.mul_nonneg (Int.le_max_left _ _) hr0

/-! ## art. 8 — aperfeiçoamento and liminary rejection (working days) -/

/-- Source: Portaria 35/2016 [decreto] art. 8 n.º 1 (vigor 1900-01-01). INFARMED's period to appraise regularity. -/
def regularityCheckWorkDays : Nat := 20

/-- Source: Portaria 35/2016 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Applicant's period, from notification. -/
def elementsWorkDays : Nat := 10

/-- Source: Portaria 35/2016 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Last working day for the regularity appraisal. -/
def regularityDeadline (filed : Nat) : Nat := filed + regularityCheckWorkDays

/-- Source: Portaria 35/2016 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Liminary rejection: a) additional elements requested
(notified on working day `notified`) not delivered within 10 working days; b) request not corrected after notification;
c) INFARMED's document models not used. -/
structure Art8Facts where
  elementsRequestedOn : Option Nat   -- working day of notification under n.º 2
  elementsDeliveredOn : Option Nat
  correctionRequested : Bool
  corrected : Bool
  modelsUsed : Bool

/-- Source: Portaria 35/2016 [decreto] art. 8 n.º 2, n.º 3 (vigor 1900-01-01). Whether the request is liminarily rejected. -/
def liminaryRejection (f : Art8Facts) : Bool :=
  let late := match f.elementsRequestedOn with
    | none => false
    | some n => match f.elementsDeliveredOn with
      | none => true
      | some k => decide (n + elementsWorkDays < k)
  late || (f.correctionRequested && !f.corrected) || !f.modelsUsed

theorem on_time_not_rejected_a (n k : Nat) (h : k ≤ n + 10) :
    liminaryRejection ⟨some n, some k, false, false, true⟩ = false := by
  simp [liminaryRejection, elementsWorkDays]; omega

/-! ## art. 9 — complementary instruction -/

/-- Source: Portaria 35/2016 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Ceiling of the period INFARMED may fix. -/
def studyMaxDays : Nat := 180

/-- Source: Portaria 35/2016 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A fixed period is valid iff ≤ 180 days. -/
def studyPeriodValid (fixed : Nat) : Bool := decide (fixed ≤ studyMaxDays)

/-- Source: Portaria 35/2016 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Ground for extinction: the requested elements were
not delivered within the period fixed (counted from notification day `notified`). -/
def extinctionGround (notified fixed : Nat) (delivered : Option Nat) : Bool :=
  match delivered with
  | none => true
  | some k => decide (notified + fixed < k)

/-! ## art. 10 — CATS opinion -/

/-- Source: Portaria 35/2016 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last working day for clarifications or
objections on a CATS opinion notified on working day `notified`. -/
def catsObjectionDeadline (notified : Nat) : Nat := notified + 10

/-! ## art. 13 — decision period -/

/-- Source: Portaria 35/2016 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Decision period in days. -/
def decisionDays : Nat := 75

/-- Why the applicant was notified during the procedure. -/
inductive NoticeKind | art8 | art9 | art10 | art11
  deriving DecidableEq, Repr

/-- Source: Portaria 35/2016 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Notifications that suspend the period. -/
def suspends : NoticeKind → Bool
  | .art9 | .art10 | .art11 => true
  | .art8 => false

/-- Source: Portaria 35/2016 [decreto] art. 13 n.º 1, n.º 2 (vigor 1900-01-01). Decision deadline: start + 75 days +
the days of each suspending notification period (`(kind, days)` pairs). -/
def decisionDeadline (start : Nat) (pauses : List (NoticeKind × Nat)) : Nat :=
  start + decisionDays + (pauses.filter (fun p => suspends p.1)).foldr (fun p acc => p.2 + acc) 0

/-- art. 8 periods do not move the deadline. -/
theorem art8_not_suspended (start k : Nat) (ps : List (NoticeKind × Nat)) :
    decisionDeadline start ((.art8, k) :: ps) = decisionDeadline start ps := by
  simp [decisionDeadline, List.filter, suspends]

theorem deadline_ge (start : Nat) (ps : List (NoticeKind × Nat)) :
    start + decisionDays ≤ decisionDeadline start ps := by
  unfold decisionDeadline; omega

/-! ## art. 17 — list inclusion and effect -/

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Portaria 35/2016 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Date from which a list inclusion/exclusion
ready on `t` takes effect: by day 15 → 1st of next month; later → next monthly cycle. -/
def listingEffect (t : Date) : Date :=
  if t.d ≤ 15 then firstOfNextMonth t else firstOfNextMonth (firstOfNextMonth t)

/-- Source: Portaria 35/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The PVP maximum resulting from the procedure
applies from the decision date itself. -/
def pvpEffect (decision : Date) : Date := decision

theorem listing_on_first (t : Date) : (listingEffect t).d = 1 := by
  unfold listingEffect firstOfNextMonth; split <;> split <;> (try split) <;> rfl

theorem listing_cliff :
    listingEffect ⟨2026, 3, 15⟩ = ⟨2026, 4, 1⟩ ∧ listingEffect ⟨2026, 3, 16⟩ = ⟨2026, 5, 1⟩ := by decide

/-! ## art. 19 — price revision -/

/-- Grounds of revision of the PVP maximum. -/
inductive RevisionKind | annual | extraordinary | exceptionalPublicInterest
  deriving DecidableEq, Repr

/-- Source: Portaria 35/2016 [decreto] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). A revision is admissible: annual or
extraordinary; exceptional only for public interest and on the manufacturer's (or empowered representative's) initiative. -/
def revisionAdmissible (k : RevisionKind) (publicInterest manufacturerInitiative : Bool) : Bool :=
  match k with
  | .annual | .extraordinary => true
  | .exceptionalPublicInterest => publicInterest && manufacturerInitiative

/-- Source: Portaria 35/2016 [decreto] art. 19 n.º 3, n.º 4 (vigor 1900-01-01). A price change is valid iff it takes
effect on the 1st of a month and was communicated to INFARMED at least 20 days before. -/
def priceChangeValid (communicated effective : Date) : Bool :=
  effective.d == 1 && decide (communicated.toDays + 20 ≤ effective.toDays)

theorem priceChange_example :
    priceChangeValid ⟨2026, 2, 9⟩ ⟨2026, 3, 1⟩ = true ∧
    priceChangeValid ⟨2026, 2, 10⟩ ⟨2026, 3, 1⟩ = false := by decide

/-! ## art. 20 — regulation deadlines -/

/-- Source: Portaria 35/2016 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Publication date of the Portaria
(Diário da República n.º 42/2016, Série I de 2016-03-01), start of the 30-day period. -/
def publication : Date := ⟨2016, 3, 1⟩

/-- Source: Portaria 35/2016 [decreto] art. 20 n.º 1 a) b) (vigor 1900-01-01). Deadline for the INFARMED/ACSS technical
norms and the SPMS technical specifications: 30 days from publication. -/
def normsDeadline : Date := publication.addDays 30

/-- Source: Portaria 35/2016 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Deadline for SPMS to adapt the prescription,
dispensing and checking systems: 60 days from publication of the specifications. -/
def systemsDeadline (specsPublished : Date) : Date := specsPublished.addDays 60

theorem normsDeadline_val : normsDeadline = ⟨2016, 3, 31⟩ := by decide +kernel

/-- If SPMS used its whole 30 days, the systems had to be adapted by 2016-05-30. -/
theorem latest_systems : systemsDeadline normsDeadline = ⟨2016, 5, 30⟩ := by decide +kernel

end Law.Acts.Portaria_35_2016.P007
