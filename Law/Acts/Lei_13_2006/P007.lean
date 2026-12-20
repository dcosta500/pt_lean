import Law.Common

/-!
# Lei n.º 13/2006 (transporte colectivo de crianças) — batch 007

## Articles formalized
Context `corpo`: 1, 3, 4, 5, 5-A, 6, 7, 8, 10, 12, 20, 22, 24, 25, 28, 29. Nothing triaged.

## Modelling choices and readings
* Art. 1 "crianças e jovens até aos 16 anos": two readings are encoded, inclusive (age ≤ 16) and exclusive
  (age < 16); they differ exactly at age 16 (`scope_readings_differ_only_at_16`). The destination/purpose list is a
  Bool input (`educationalPurpose`).
* Art. 3: only the exercise "a título principal" requires an alvará; accessory transport (art. 2 n.º 2) does not.
  The alvará runs 5 years from issue and each renewal adds 5 years. N.º 3 (heavy vehicles: DL 3/2001) only refers.
* Art. 4, 7, 8 n.º 6-7 (idoneidade): the listed convictions are "indiciador" of lack of idoneidade, not conclusive.
  Encoded as: idoneous unless an indicator holds, the person was not rehabilitated and the authority (IMT in art. 4,
  DGTT in art. 7, the organising entity in art. 8) did not justifiably find idoneidade anyway (Bool inputs).
  Art. 7 n.º 1 d) "nos últimos cinco anos" = the offence date is within 5 years (by date key) before the evaluation.
  Art. 7 n.º 3: cassação of the certificate whenever an indicator of n.º 1 holds.
* Art. 5: antiguidade in whole years since first registration (input). N.º 1: licence of 2 years if < 16, else 1 year.
  N.º 3: automatic suspension on failed periodic inspection, antiguidade > 20, or no insurance.
* Art. 5-A: valid only for the school year 2025-2026 (1 Sept 2025 – 31 Aug 2026, per its n.º 2); applies to vehicles
  with lotação > 9, antiguidade ≤ 18, previously licensed for this transport and with technical/safety conditions
  ensured (Bool). The window has passed by the DB snapshot (2026-12-09).
* Art. 8: required number of vigilantes = 0 for a light passenger car (n.º 3), else 2 if > 30 children or two
  floors (n.º 2), else 1 (n.º 1). N.º 3 "só é dispensada se" is read as: dispensable in, and only in, a light car.
* Art. 10: one seat per child, lotação not exceeded; in cars with > 9 seats a child under 12 may not take a seat next
  to the driver or in the first row unless an approved protective separator exists.
* Art. 12: window opening as a fraction `opened/total`; "travados a um terço" = 3·opened ≤ total.
* Art. 20: coima frames in cents; art. 19 n.º 4-6 classification (outside the batch, defined locally with its own
  source line) is used to attach the frame to each alínea of art. 19 n.º 3.
* Art. 22: accessory sanctions only for muito grave and grave offences; b) and c) at most 3 years counted from the
  final decision.
* Art. 24: competence per alínea of art. 19 n.º 3. Art. 19 n.º 3 has no alínea k) (Portuguese lettering), so the
  omission of k) in art. 24 is no gap (`competence_total`).
* Art. 25: 20 % / 20 % / 60 % split, exact in milli-percent units.
* Art. 28: "no prazo de 120 dias" has no stated trigger: the start date is an input; deadline = start + 120 days.
* Art. 29: entry into force = publication (2006-04-17) + 30 days. N.º 2 extensions are added to that date by entity
  type; month periods end on the same day of the month (all dates here exist). The phrase "Sem prejuízo do disposto
  no artigo 8.º ... e nos artigos 10.º, 14.º, 15.º, 16.º e 17.º" is ambiguous about which provisions the extension
  covers; it is a Bool input (`extended`). Lines c) and d) overlap (cultural/recreational/sports non-profits are also
  non-profits): d) is applied as lex specialis.

## Notes (not findings)
* Art. 5-A vs art. 5 n.º 3 b) (as amended by Lei 11-A/2026, effects from 2026-01-01): art. 5 suspends only above
  20 years, so the 18-year "exceptional" allowance of art. 5-A adds nothing on age for the rest of the school year
  (`art5A_age_allowance_redundant`). Harmless redundancy.
* Art. 5: a licence issued or renewed at antiguidade 20 runs one year but is automatically suspended once the vehicle
  passes 20 (`licence_at_20_outlives_vehicle`). Harmless.
* Art. 4 n.º 4 names the IMT; art. 3, 6, 7 and 24 still name the DGTT/DGV/IGT (bodies since restructured). Kept as
  written.
* Art. 8: a light car (≤ 9 seats) cannot carry > 30 children under art. 10 n.º 1, so n.º 2 and n.º 3 never clash
  (`light_car_no_vigilante_conflict`).
* Art. 7 n.º 3 ("É aplicável a cassação ... sempre que se verificar qualquer das situações previstas no n.º 1") is
  triggered even where n.º 2 keeps the driver idoneous (rehabilitation or DGTT acceptance)
  (`revocable_yet_idoneous`). "É aplicável" is read as permitting, not mandating, cassação, so no conflict.

## Findings
* `leve_max_eq_muitoGrave_min`, `leve_fine_exceeds_grave_fine`, `dístico_vs_alvara_same_fine`:
  depends on the reading. By art. 20 n.º 4 the light infractions have a coima «entre (euro) 150 e
  (euro) 1000», by n.º 3 the serious ones «entre (euro) 500 e (euro) 1500» and by n.º 2 the very
  serious ones «entre (euro) 1000 e (euro) 3000».
  - the three frames should be graduated with no overlap: failing to show the dístico (art. 19 n.º 3
    d), leve) can cost as much as running the business without an alvará (a), muito grave), and more
    than a serious infraction;
  - frames may overlap, and within each one the coima is set by the gravity of the case: this is an
    ordinary overlap. No defect.

## Left out
Art. 6 n.º 2 (training duty of the Government), art. 6 n.º 1 portaria conditions, art. 5 n.º 4-6 (models of
dístico/plate), art. 12 n.º 1 "fora do alcance das crianças" (Bool).
-/

namespace Law.Acts.Lei_13_2006.P007

open Law

/-! ## Art. 1 — scope -/

/-- Source: Lei 13/2006 [corpo] art. 1 (vigor 1900-01-01). "até aos 16 anos", inclusive reading (age ≤ 16). -/
def inScopeInclusive (age : Nat) (educationalPurpose : Bool) : Bool := age ≤ 16 && educationalPurpose

/-- Source: Lei 13/2006 [corpo] art. 1 (vigor 1900-01-01). "até aos 16 anos", exclusive reading (age < 16). -/
def inScopeExclusive (age : Nat) (educationalPurpose : Bool) : Bool := age < 16 && educationalPurpose

theorem scope_readings_differ_only_at_16 (age : Nat) :
    (inScopeInclusive age true ≠ inScopeExclusive age true) ↔ age = 16 := by
  unfold inScopeInclusive inScopeExclusive
  by_cases h : age = 16
  · subst h; decide
  · constructor
    · intro h'; exfalso; apply h'
      by_cases h2 : age < 16
      · simp [h2, Nat.le_of_lt h2]
      · have : ¬ age ≤ 16 := by omega
        simp [h2, this]
    · intro h'; exact absurd h' h

/-! ## Art. 3 — alvará -/

/-- Source: Lei 13/2006 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Principal activity needs a valid alvará. -/
def mayOperate (principal : Bool) (hasValidAlvara : Bool) : Bool := !principal || hasValidAlvara

/-- Source: Lei 13/2006 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Alvará valid 5 years, renewable for equal periods. -/
def alvaraExpiryYear (issueYear renewals : Nat) : Nat := issueYear + 5 * (renewals + 1)

/-! ## Idoneidade (art. 4, 7, 8) -/

/-- Convictions listed as indicators in art. 4 n.º 3, art. 7 n.º 1 a)-b), art. 8 n.º 6. -/
structure CoreRecord where
  habitualOffender : Bool      -- "declaração judicial de delinquente por tendência"
  prisonLifeIntegrity : Bool   -- a) prisão efectiva, crime against life, physical integrity or personal freedom
  sexualCrime : Bool           -- b) crime against sexual freedom and self-determination
  deriving DecidableEq, Repr

def CoreRecord.indicator (r : CoreRecord) : Bool :=
  r.habitualOffender || r.prisonLifeIntegrity || r.sexualCrime

/-- Source: Lei 13/2006 [corpo] art. 4 n.º 1-4 (vigor 2013-01-27). Operator idoneidade (managers or the individual
entrepreneur): failed only if an indicator holds, no rehabilitation, and the IMT does not justifiably accept. -/
def operatorIdoneous (r : CoreRecord) (rehabilitated imtAccepts : Bool) : Bool :=
  !r.indicator || rehabilitated || imtAccepts

/-- Driver record: art. 7 n.º 1 adds c) crimes of CP art. 291 / 292 and d) a very serious Código da Estrada
offence or the serious drink-driving offence, in the last five years. -/
structure DriverRecord where
  core : CoreRecord
  dangerousOrDrunkDrivingCrime : Bool
  lastRoadOffence : Option Date   -- date of the latest relevant contra-ordenação, if any
  deriving DecidableEq, Repr

/-- Source: Lei 13/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Indicator of lack of idoneidade of a driver;
d) counts offences within the last 5 years before `now`. -/
def DriverRecord.indicator (r : DriverRecord) (now : Date) : Bool :=
  r.core.indicator || r.dangerousOrDrunkDrivingCrime ||
    match r.lastRoadOffence with
    | none => false
    | some t => decide (⟨now.y - 5, now.m, now.d⟩ ≤ t) && decide (t ≤ now)

/-- Source: Lei 13/2006 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Driver idoneous unless an indicator holds with
no rehabilitation and no justified acceptance by the DGTT. -/
def driverIdoneous (r : DriverRecord) (now : Date) (rehabilitated dgttAccepts : Bool) : Bool :=
  !r.indicator now || rehabilitated || dgttAccepts

/-- Source: Lei 13/2006 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Cassação of the certificate whenever an n.º 1
situation occurs. -/
def certificateRevocable (r : DriverRecord) (now : Date) : Bool := r.indicator now

/-- Source: Lei 13/2006 [corpo] art. 8 n.º 6-7 (vigor 1900-01-01). Vigilante idoneidade, accepted by the
organising entity. -/
def vigilanteIdoneous (r : CoreRecord) (rehabilitated organiserAccepts : Bool) : Bool :=
  !r.indicator || rehabilitated || organiserAccepts

/-- A road offence exactly five years old still counts; one a day older does not. -/
example : DriverRecord.indicator ⟨⟨false, false, false⟩, false, some ⟨2021, 6, 1⟩⟩ ⟨2026, 6, 1⟩ = true := by decide
example : DriverRecord.indicator ⟨⟨false, false, false⟩, false, some ⟨2021, 5, 31⟩⟩ ⟨2026, 6, 1⟩ = false := by
  decide

/-- Cassação (n.º 3) can hit a driver the DGTT has accepted as idoneous under n.º 2: the two numbers are
independent triggers. -/
theorem revocable_yet_idoneous :
    ∃ r now, certificateRevocable r now = true ∧ driverIdoneous r now true false = true :=
  ⟨⟨⟨true, false, false⟩, false, none⟩, ⟨2026, 1, 1⟩, by decide, by decide⟩

/-! ## Art. 5 and 5-A — vehicle licences -/

/-- Source: Lei 13/2006 [corpo] art. 5 n.º 1 (vigor 2026-03-25). Licence term in years by antiguidade. -/
def licenceYears (age : Nat) : Nat := if age < 16 then 2 else 1

/-- Source: Lei 13/2006 [corpo] art. 5 n.º 3 (vigor 2026-03-25). Automatic suspension. -/
def licenceSuspended (failedInspection : Bool) (age : Nat) (insured : Bool) : Bool :=
  failedInspection || decide (age > 20) || !insured

theorem licence_at_20_outlives_vehicle :
    licenceYears 20 = 1 ∧ licenceSuspended false 20 true = false ∧ licenceSuspended false 21 true = true := by
  decide

/-- Source: Lei 13/2006 [corpo] art. 5-A n.º 1-2 (vigor 1900-01-01). Exceptional allowance for 2025-2026. -/
def art5AAllows (d : Date) (seats age : Nat) (previouslyLicensed technicalOk : Bool) : Bool :=
  decide ((⟨2025, 9, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨2026, 8, 31⟩ : Date)) &&
    decide (seats > 9) && decide (age ≤ 18) && previouslyLicensed && technicalOk

/-- Every vehicle art. 5-A lets through is, on age alone, not suspended under art. 5 n.º 3 b). -/
theorem art5A_age_allowance_redundant (d : Date) (seats age : Nat) (p t : Bool)
    (h : art5AAllows d seats age p t = true) : licenceSuspended false age true = false := by
  unfold art5AAllows at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold licenceSuspended
  have : ¬ age > 20 := by omega
  simp [this]

/-! ## Art. 6 — driver certificate -/

/-- Source: Lei 13/2006 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Requirements a)-e); experience ≥ 2 years. -/
def certificateEligible (licensedForCategory : Bool) (yearsDriving : Nat) (medicalOk idoneous trained : Bool) :
    Bool :=
  licensedForCategory && decide (yearsDriving ≥ 2) && medicalOk && idoneous && trained

/-- Source: Lei 13/2006 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Certificate valid five years. -/
def certificateValidYears : Nat := 5

/-! ## Art. 8 — vigilantes -/

/-- Source: Lei 13/2006 [corpo] art. 8 n.º 1-3 (vigor 1900-01-01). Minimum number of vigilantes. -/
def requiredVigilantes (lightCar : Bool) (children : Nat) (twoFloors : Bool) : Nat :=
  if lightCar then 0 else if children > 30 || twoFloors then 2 else 1

/-! ## Art. 10 — seating -/

/-- Source: Lei 13/2006 [corpo] art. 10 n.º 1 (vigor 1900-01-01). One seat per child, capacity not exceeded. -/
def seatingOk (children seats : Nat) : Bool := children ≤ seats

/-- Source: Lei 13/2006 [corpo] art. 10 n.º 2-3 (vigor 1900-01-01). May this child take a front/next-to-driver
seat? -/
def frontSeatAllowed (seats childAge : Nat) (separator : Bool) : Bool :=
  !(seats > 9 && childAge < 12) || separator

theorem light_car_no_vigilante_conflict (children seats : Nat)
    (hl : seats ≤ 9) (hs : seatingOk children seats = true) : ¬ children > 30 := by
  unfold seatingOk at hs; simp at hs; omega

/-! ## Art. 12 — doors and windows -/

/-- Source: Lei 13/2006 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Doors open only from outside or by a driver
control out of children's reach. -/
def doorsOk (onlyOutside driverControlOutOfReach : Bool) : Bool := onlyOutside || driverControlOutOfReach

/-- Source: Lei 13/2006 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Non-driver window: fixed, or locked at ≤ 1/3. -/
def windowOk (isDriverWindow fixed : Bool) (opened total : Nat) : Bool :=
  isDriverWindow || fixed || decide (3 * opened ≤ total)

/-! ## Art. 19 (classification, outside batch), 20, 22 — offences and fines -/

/-- Alíneas of art. 19 n.º 3 (there is no k)). -/
inductive Alinea | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q
  deriving DecidableEq, Repr

def Alinea.all : List Alinea := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q]

theorem Alinea.mem_all (x : Alinea) : x ∈ Alinea.all := by cases x <;> decide

inductive Gravity | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Source: Lei 13/2006 [corpo] art. 19 n.º 4-6 (vigor 2013-01-27). Gravity of each alínea of n.º 3. -/
def gravity : Alinea → Gravity
  | .a | .b | .c | .e | .h => .muitoGrave
  | .f | .g | .i | .j | .l | .m | .p | .q => .grave
  | .d | .n | .o => .leve

/-- Source: Lei 13/2006 [corpo] art. 20 n.º 2-4 (vigor 1900-01-01). Coima frame (min, max) in cents. -/
def frame : Gravity → Cents × Cents
  | .muitoGrave => (100000, 300000)
  | .grave => (50000, 150000)
  | .leve => (15000, 100000)

/-- Source: Lei 13/2006 [corpo] art. 20 n.º 1-4 (vigor 1900-01-01). A fine is lawful iff within the frame. -/
def fineLawful (g : Gravity) (fine : Cents) : Prop := (frame g).1 ≤ fine ∧ fine ≤ (frame g).2

instance (g : Gravity) (x : Cents) : Decidable (fineLawful g x) := by unfold fineLawful; infer_instance

/-- Finding that depends on the reading: the maximum for a light infraction is the minimum for a
very serious one. It is a defect only if the frames of art. 20 should not overlap. -/
theorem leve_max_eq_muitoGrave_min : (frame .leve).2 = (frame .muitoGrave).1 := by decide

/-- Under that same reading: a light offence can lawfully be fined more than a serious one. -/
theorem leve_fine_exceeds_grave_fine :
    ∃ x y : Cents, fineLawful .leve x ∧ fineLawful .grave y ∧ x > y :=
  ⟨100000, 50000, by decide, by decide, by decide⟩

/-- Under that same reading: not showing the dístico (d), leve) and operating without alvará (a),
muito grave) share the fine 1000 €. -/
theorem dístico_vs_alvara_same_fine :
    gravity .d = .leve ∧ gravity .a = .muitoGrave ∧
      fineLawful (gravity .d) 100000 ∧ fineLawful (gravity .a) 100000 := by decide

/-- The muito grave and grave frames are graduated (min and max both ordered). -/
theorem upper_tiers_graduated :
    (frame .grave).1 < (frame .muitoGrave).1 ∧ (frame .grave).2 < (frame .muitoGrave).2 := by decide

inductive Accessory | seizure | interdiction | revocation
  deriving DecidableEq, Repr

/-- Source: Lei 13/2006 [corpo] art. 22 n.º 1-2 (vigor 1900-01-01). Accessory sanction allowed for this offence and
duration (months, counted from the final decision); b) and c) capped at 3 years. -/
def accessoryAllowed (g : Gravity) (s : Accessory) (months : Nat) : Bool :=
  g != .leve && (s == .seizure || decide (months ≤ 36))

theorem no_accessory_for_leve (s : Accessory) (k : Nat) : accessoryAllowed .leve s k = false := by
  cases s <;> rfl

/-! ## Art. 24 and 25 — competence and proceeds -/

inductive Authority | dgtt | dgv | igt
  deriving DecidableEq, Repr

/-- Source: Lei 13/2006 [corpo] art. 24 n.º 1-3 (vigor 1900-01-01). Body processing each alínea of art. 19 n.º 3. -/
def competent : Alinea → Authority
  | .a | .b | .c | .d | .e | .f | .g | .h => .dgtt
  | .i | .j | .l | .n | .o | .p | .q => .dgv
  | .m => .igt

/-- Every alínea of art. 19 n.º 3 has a processing authority (no alínea k) exists to be missed). -/
theorem competence_total : Alinea.all.length = 16 ∧ ∀ x : Alinea, ∃ au, competent x = au :=
  ⟨rfl, fun _ => ⟨_, rfl⟩⟩

/-- Source: Lei 13/2006 [corpo] art. 25 n.º 1-3 (vigor 1900-01-01). Shares (milli-percent) to the processing
body, the inspecting entity and the State — identical for DGTT, DGV and IGT. -/
def proceedsShares (_ : Authority) : Rate × Rate × Rate := (20000, 20000, 60000)

theorem proceeds_exhaust (au : Authority) (x : Cents) :
    scaled x (proceedsShares au).1 + scaled x (proceedsShares au).2.1 + scaled x (proceedsShares au).2.2 =
      scaled x 100000 := by
  cases au <;> simp only [proceedsShares, scaled] <;> omega

/-! ## Art. 28 and 29 — regulations and entry into force -/

/-- Source: Lei 13/2006 [corpo] art. 28 (vigor 1900-01-01). Deadline for the regulations: 120 days from the
(unstated) start date. -/
def regulationDeadline (start : Date) : Date := start.addDays 120

/-- Publication date, Diário da República n.º 75/2006 (from the act header in the DB). -/
def publication : Date := ⟨2006, 4, 17⟩

/-- Source: Lei 13/2006 [corpo] art. 29 n.º 1 (vigor 2007-07-14). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

inductive Entity | generalCarrier | municipality | parishOrIpssOrNonProfit | culturalSportsNonProfit
  deriving DecidableEq, Repr

/-- Source: Lei 13/2006 [corpo] art. 29 n.º 2 (vigor 2007-07-14). Extra months added to the n.º 1 date. -/
def extensionMonths : Entity → Nat
  | .generalCarrier => 6
  | .municipality => 16
  | .parishOrIpssOrNonProfit => 24
  | .culturalSportsNonProfit => 36

/-- Source: Lei 13/2006 [corpo] art. 29 n.º 1-2 (vigor 2007-07-14). Date from which the covered provisions bind
the entity (`extended` = the provision is one the n.º 2 extension covers). -/
def bindingDate (e : Entity) (extended : Bool) : Date :=
  if extended then addMonths entryIntoForce (extensionMonths e) else entryIntoForce

theorem entryIntoForce_eq : entryIntoForce = ⟨2006, 5, 17⟩ := by decide +kernel

theorem bindingDates :
    bindingDate .generalCarrier true = ⟨2006, 11, 17⟩ ∧ bindingDate .municipality true = ⟨2007, 9, 17⟩ ∧
    bindingDate .parishOrIpssOrNonProfit true = ⟨2008, 5, 17⟩ ∧
    bindingDate .culturalSportsNonProfit true = ⟨2009, 5, 17⟩ := by decide +kernel

end Law.Acts.Lei_13_2006.P007
