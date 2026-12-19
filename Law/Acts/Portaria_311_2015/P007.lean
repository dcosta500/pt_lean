import Law.Common

/-!
# Portaria 311/2015: Regulamento da assistência a banhistas (lifeguard regime), selected articles

## Articles formalized
* [decreto] 3 c), d): scope of "espaços destinados a banhistas" and "piscina de uso público" (exclusions, 100 m2).
* 13: licence of lifeguard associations, three-year validity, automatic renewal for equal periods.
* 14: licensing procedure: required elements, 60-day decision, tacit approval, 15-day appeal.
* 16: revocation grounds, 15-day appeal, three-year bar on a new licence (ground c) only).
* 18: written form of the lifeguard contract, copy to the authority within 15 days (which authority).
* 22: staffing of bathing beaches (two per beach front, one per 50 m from 100 m, lunch period one per 100 m,
  coordinator from six lifeguards, override by Planos Integrados).
* 23: staffing of public-use pools (at least two, one permanently per 400 bathers or fraction, sum over tanks,
  two per tank when tanks cannot be watched together, coordinator accumulation up to ten, telescopic chairs from
  500 m2, ISN increase above 1500 m2).
* 27 d): rescue reports registered within 24 hours.
* 29: eligibility for incentives from 1000 registered hours.
* 30: periodic aptitude exams (3 years; 5 years for formadores and operadores de meios complementares), suspension
  on failure.
* 34: transitional rules (pre-existing certified equipment, 1 June 2016 deadlines).
* [anexo] 2: beach post corridor (free, at least 4 m wide, to the water line).

## Modelling choices and readings
* Periods in days are counted by the caller (the statute remits procedure to the Código do Procedimento
  Administrativo; the counting method is not encoded here): inputs are elapsed days.
* 22 n.º 1-3 and 23 n.º 3: "por cada 100/50 metros" is silent on fractions of a stretch; `Rounding` carries the
  floor and ceiling readings. 23 n.º 3 b) says "ou fração", so pools round up.
* 22: n.º 1 (two per beach front) is read as a floor that n.º 2 raises for fronts of 100 m or more:
  required = max 2 (per-50 m count). `lunch_floor_reading_zero` shows that on the floor reading a beach front under
  100 m needs no lifeguard during the lunch period; on the ceiling reading it needs one (`lunch_ceil_reading_pos`).
  `lunch_le_regular` shows the lunch count never exceeds the regular one under either reading.
* 22 n.º 3 lunch period "entre as 11:30 e as 13:30" is read as the closed interval in minutes [690, 810].
* 23 n.º 1 vs n.º 3: n.º 1 (at least two lifeguards providing the service) and n.º 3 (number permanently on watch)
  are read as different measures; the device is max 2 (permanent count). `permanent_le_two_iff` shows the n.º 3
  count only exceeds two above 800 bathers. `complex_sum_le_per_tank` shows summing the tanks (n.º 4) never needs
  more lifeguards than counting each tank separately.
* 23 n.º 8: the higher number fixed by ISN despacho is an input (`Option Nat`).
* 13 n.º 2: "podendo ser renovável automaticamente" is a `Bool`; validity runs three calendar years per period
  (a 29 February issue date is not normalised).
* 14 n.º 4: tacit approval follows from the absence of a decision within 60 days; whether an incomplete
  application (n.º 5, "falta suprível") still triggers tacit approval is not said, so the procedure state is input.
* 30 n.º 2 says "qualquer que seja a sua categoria" (3 years) but excepts formadores, and n.º 3 gives operadores de
  meios complementares 5 years; n.º 3 is read as a special rule prevailing over n.º 2.

## Notes (not findings)
* 23 n.º 2 makes lifeguards optional in pools of tourist establishments used only by guests, but art. 3 d) already
  excludes those pools from "piscina de uso público", so for them the clause only restates the exclusion; it still
  matters for training/competition pools that are not "exclusivamente" so used (art. 3 d) exclusion does not reach
  them). `tourist_guest_pool_out_of_scope`.
* 16: n.º 1 speaks of "revogada", n.º 2-4 of "cancelamento"; read as the same act.
* 34 n.º 2-3 deadline (2016-06-01) precedes the vigor date the DB shows for the current wording of art. 23 and 3
  (2016-06-17): `pool_deadline_before_amended_vigor`. The amending act was not read; noted only.
* 27: the other duties (a-c, e-m) are open-textured conduct duties; only the 24-hour deadline in d) is encoded.

## Findings
None.

## Left out
Definitions in art. 3 a), b), e)-i) (descriptive), the content of the licence (13 n.º 2 "tipo de atividade"),
communications (14 n.º 7, 16 n.º 5), the incentives themselves (29, "a regulamentar"), exam contents (30 n.º 4),
the post location criteria of anexo art. 2 n.º 1-2 (edital, judgment).
-/

namespace Law.Acts.Portaria_311_2015.P007

open Law

/-! ## Article 3: scope -/

/-- Facts about a pool relevant to art. 3 d). -/
structure Pool where
  publicAccess : Bool            -- "acesso público, condicionado ou não, a título gratuito ou oneroso"
  touristGuestsOnly : Bool       -- pool of an empreendimento turístico used exclusively by its guests
  exclusivelySpecialUse : Bool   -- exclusively high performance, training/competition or health/beauty treatments
  waterAreaM2 : Nat              -- "plano de água"
  deriving Repr

/-- Source: Portaria 311/2015 [decreto] art. 3 d) (vigor 2016-06-17). "Piscina de uso público": publicly accessible,
not a tourist pool used only by guests, not exclusively for special uses, water surface of at least 100 m2. -/
def isPublicUsePool (p : Pool) : Bool :=
  p.publicAccess && !p.touristGuestsOnly && !p.exclusivelySpecialUse && 100 ≤ p.waterAreaM2

/-- Kinds of bathing space. -/
inductive Space
  | beach (qualifiedByLaw : Bool)   -- maritime, river or lake beach
  | pool (p : Pool)

/-- Source: Portaria 311/2015 [decreto] art. 3 c) (vigor 2016-06-17). "Espaços destinados a banhistas": beaches
qualified as such by law and public-use pools. -/
def isBathingSpace : Space → Bool
  | .beach q => q
  | .pool p => isPublicUsePool p

theorem small_pool_out_of_scope (p : Pool) (h : p.waterAreaM2 < 100) : isPublicUsePool p = false := by
  unfold isPublicUsePool
  have : (decide (100 ≤ p.waterAreaM2)) = false := by simp; omega
  simp [this]

/-! ## Article 13: licence validity -/

/-- Source: Portaria 311/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). End (exclusive) of the licence after
`periods` three-year periods. -/
def licenceEnd (issue : Date) (periods : Nat) : Date := { issue with y := issue.y + 3 * periods }

/-- Source: Portaria 311/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The licence is valid three years; with
automatic renewal it runs for further equal periods (`renewals` already accrued). -/
def licenceValid (issue d : Date) (autoRenewal : Bool) (renewals : Nat) : Bool :=
  let periods := if autoRenewal then renewals + 1 else 1
  decide (issue ≤ d) && decide (d < licenceEnd issue periods)

/-! ## Article 14: licensing procedure -/

/-- Elements of the application (art. 14 n.º 2 a)-d)). -/
structure Application where
  nifAndSeat : Bool
  objectAndStatute : Bool
  meansDeclared : Bool
  taxAndSocialSecurityClear : Bool

/-- Source: Portaria 311/2015 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The application carries all four elements. -/
def applicationComplete (a : Application) : Bool :=
  a.nifAndSeat && a.objectAndStatute && a.meansDeclared && a.taxAndSocialSecurityClear

inductive Decision | granted | refused
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2015 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Decision period: 60 days. -/
def decisionPeriodDays : Nat := 60

/-- Source: Portaria 311/2015 [decreto] art. 14 n.º 3 e 4 (vigor 1900-01-01). Outcome: an express decision taken
within 60 days (day counted by the caller) stands; with no decision within 60 days the application is tacitly
granted. -/
def licensingOutcome (express : Option (Nat × Decision)) : Decision :=
  match express with
  | some (day, dec) => if day ≤ decisionPeriodDays then dec else .granted
  | none => .granted

/-- Source: Portaria 311/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Appeal against refusal to the
Diretor-geral de Autoridade Marítima within 15 days. -/
def refusalAppealTimely (elapsedDays : Nat) : Bool := elapsedDays ≤ 15

/-- A refusal can only result from an express decision taken by day 60. -/
theorem refusal_needs_timely_decision (e : Option (Nat × Decision)) (h : licensingOutcome e = .refused) :
    ∃ day, day ≤ 60 ∧ e = some (day, .refused) := by
  unfold licensingOutcome decisionPeriodDays at h
  match e, h with
  | some (day, dec), h =>
    by_cases hd : day ≤ 60
    · simp [hd] at h; exact ⟨day, hd, by simp [h]⟩
    · simp [hd] at h

/-! ## Article 16: revocation -/

/-- Grounds of art. 16 n.º 1 a)-d). -/
inductive RevocationGround
  | irregularElements     -- a)
  | ceasedActivity        -- b)
  | actsContraryToRescue  -- c)
  | incompatibleObject    -- d)
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2015 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The licence may be revoked if at least
one ground holds (revocation is discretionary: "pode"). -/
def mayRevoke (grounds : List RevocationGround) : Bool := !grounds.isEmpty

/-- Source: Portaria 311/2015 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Appeal against the final decision within
15 days. -/
def revocationAppealTimely (elapsedDays : Nat) : Bool := elapsedDays ≤ 15

/-- Source: Portaria 311/2015 [decreto] art. 16 n.º 4 (vigor 1900-01-01). After cancellation on ground c), the
entity may not obtain a new licence for three years. -/
def newLicenceBarred (grounds : List RevocationGround) (cancelled d : Date) : Bool :=
  grounds.contains .actsContraryToRescue && decide (cancelled ≤ d) &&
    decide (d < { cancelled with y := cancelled.y + 3 })

theorem bar_only_for_ground_c (gs : List RevocationGround) (c d : Date)
    (h : newLicenceBarred gs c d = true) : RevocationGround.actsContraryToRescue ∈ gs := by
  unfold newLicenceBarred at h
  simp at h
  exact h.1.1

/-! ## Article 18: contract -/

/-- Recipient of the contract copy. -/
inductive Recipient | localMaritimeAuthority | isn
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The copy goes to the ISN for public-use
pools and bathing spaces outside maritime jurisdiction, otherwise to the local organ of the Autoridade Marítima
Nacional. -/
def contractRecipient (isPool outsideMaritimeJurisdiction : Bool) : Recipient :=
  if isPool || outsideMaritimeJurisdiction then .isn else .localMaritimeAuthority

/-- Source: Portaria 311/2015 [decreto] art. 18 n.º 2 e 3 (vigor 1900-01-01). The contract is compliant when the
terms are in writing and the copy was sent within 15 days of conclusion. -/
def contractCompliant (written : Bool) (daysToSendCopy : Nat) : Bool :=
  written && daysToSendCopy ≤ 15

/-! ## Article 22: beaches -/

/-- Reading of "por cada N metros" for a fraction of a stretch. -/
inductive Rounding | floor | ceil
  deriving DecidableEq, Repr

def perStretch (r : Rounding) (len stretch : Nat) : Nat :=
  match r with
  | .floor => len / stretch
  | .ceil => (len + stretch - 1) / stretch

/-- Source: Portaria 311/2015 [decreto] art. 22 n.º 1 (vigor 1900-01-01). One beach post per 100 m of front. -/
def beachPosts (r : Rounding) (frontM : Nat) : Nat := perStretch r frontM 100

/-- Source: Portaria 311/2015 [decreto] art. 22 n.º 1, 2 e 5 (vigor 1900-01-01). Lifeguards during beach hours: two
per front, and from 100 m one per 50 m; a Plano Integrado may set another number. -/
def beachLifeguards (r : Rounding) (frontM : Nat) (planoIntegrado : Option Nat := none) : Nat :=
  match planoIntegrado with
  | some n => n
  | none => if 100 ≤ frontM then max 2 (perStretch r frontM 50) else 2

/-- Source: Portaria 311/2015 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Lunch period 11:30-13:30, in minutes. -/
def inLunchPeriod (minute : Nat) : Bool := 690 ≤ minute && minute ≤ 810

/-- Source: Portaria 311/2015 [decreto] art. 22 n.º 3 e 5 (vigor 1900-01-01). Lifeguards required at a given
minute: one per 100 m during lunch, otherwise the regular count. -/
def beachLifeguardsAt (r : Rounding) (frontM minute : Nat) (planoIntegrado : Option Nat := none) : Nat :=
  match planoIntegrado with
  | some n => n
  | none => if inLunchPeriod minute then perStretch r frontM 100 else beachLifeguards r frontM

/-- Source: Portaria 311/2015 [decreto] art. 22 n.º 4 (vigor 1900-01-01). A coordinator is required in zones with
an ISN-approved device of six or more lifeguards. -/
def beachCoordinatorRequired (isnApproved : Bool) (deviceSize : Nat) : Bool :=
  isnApproved && 6 ≤ deviceSize

theorem lunch_floor_reading_zero (f : Nat) (h : f < 100) : beachLifeguardsAt .floor f 720 = 0 := by
  simp [beachLifeguardsAt, inLunchPeriod, perStretch]; omega

theorem lunch_ceil_reading_pos (f : Nat) (h : 0 < f) : 0 < beachLifeguardsAt .ceil f 720 := by
  simp [beachLifeguardsAt, inLunchPeriod, perStretch]; omega

theorem lunch_le_regular (r : Rounding) (f : Nat) :
    perStretch r f 100 ≤ beachLifeguards r f := by
  cases r <;> simp [perStretch, beachLifeguards] <;> split <;> omega

/-- Without a Plano Integrado, on the floor reading an ISN-approved beach needs a coordinator exactly from 300 m. -/
theorem coordinator_from_300 (f : Nat) :
    beachCoordinatorRequired true (beachLifeguards .floor f) = true ↔ 300 ≤ f := by
  simp [beachCoordinatorRequired, beachLifeguards, perStretch]
  split <;> omega

/-! ## Article 23: public-use pools -/

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 3 (vigor 2016-06-17). Lifeguards permanently on watch: one up to
400 bathers of maximum instantaneous capacity, one more per additional 400 or fraction. -/
def poolPermanent (capacity : Nat) : Nat :=
  if capacity ≤ 400 then 1 else 1 + (capacity - 400 + 399) / 400

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 4 (vigor 2016-06-17). In a complex, the capacities of all tanks
are summed. -/
def complexCapacity (tanks : List Nat) : Nat := tanks.foldl (· + ·) 0

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 2 (vigor 2016-06-17). Presence of lifeguards is optional in
tourist pools used only by guests and in high-performance/training/competition pools while those activities run,
provided adequate surveillance is ensured and the ISN equipment is available. -/
def lifeguardsOptional (touristGuestsOnly specialActivityOngoing adequateSurveillance equipment : Bool) : Bool :=
  (touristGuestsOnly || specialActivityOngoing) && adequateSurveillance && equipment

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 1, 3, 4, 6 e 8 (vigor 2016-06-17). Pool device: at least two
lifeguards, at least the permanent count for the summed capacity, at least two per tank when the tanks cannot be
watched together, and at least the number fixed by ISN despacho where one was issued. -/
def poolDevice (tanks : List Nat) (separateWatchNeeded : Bool) (isnDespacho : Option Nat := none) : Nat :=
  let base := max 2 (poolPermanent (complexCapacity tanks))
  let base := if separateWatchNeeded then max base (2 * tanks.length) else base
  match isnDespacho with
  | some n => max base n
  | none => base

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 8 (vigor 2016-06-17). The ISN must fix a higher number when a
tank exceeds 1500 m2 or specific circumstances concur. -/
def isnIncreaseDue (maxTankAreaM2 : Nat) (specificCircumstances : Bool) : Bool :=
  1500 < maxTankAreaM2 || specificCircumstances

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 5 (vigor 2016-06-17). A coordinator may accumulate the technical
coordination of pools whose devices together do not exceed ten lifeguards. -/
def coordinatorMayAccumulate (devices : List Nat) : Bool := devices.foldl (· + ·) 0 ≤ 10

/-- Source: Portaria 311/2015 [decreto] art. 23 n.º 7 (vigor 2016-06-17). Pools of 500 m2 or more need ISN-certified
telescopic chairs. -/
def telescopicChairsRequired (waterAreaM2 : Nat) : Bool := 500 ≤ waterAreaM2

theorem permanent_le_two_iff (c : Nat) : poolPermanent c ≤ 2 ↔ c ≤ 800 := by
  unfold poolPermanent; split <;> omega

theorem complex_sum_le_per_tank (a b : Nat) : poolPermanent (a + b) ≤ poolPermanent a + poolPermanent b := by
  unfold poolPermanent; split <;> split <;> split <;> omega

theorem device_at_least_two (ts : List Nat) (s : Bool) (o : Option Nat) : 2 ≤ poolDevice ts s o := by
  unfold poolDevice
  cases s <;> cases o <;> simp <;> omega

/-- Pools that 23 n.º 2 exempts as tourist pools used only by guests are already outside art. 3 d). -/
theorem tourist_guest_pool_out_of_scope (p : Pool) (h : p.touristGuestsOnly = true) :
    isPublicUsePool p = false := by
  simp [isPublicUsePool, h]

/-! ## Article 27 d) -/

/-- Source: Portaria 311/2015 [decreto] art. 27 d) (vigor 1900-01-01). Rescue reports registered on Capitania
on-line within 24 hours. -/
def rescueReportTimely (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 24

/-! ## Article 29 -/

/-- Source: Portaria 311/2015 [decreto] art. 29 (vigor 1900-01-01). Eligibility for the incentives (to be
regulated): at least 1000 hours of activity registered on Capitania on-line. -/
def incentiveEligible (registeredHours : Nat) : Bool := 1000 ≤ registeredHours

/-! ## Article 30 -/

/-- Lifeguard categories relevant to art. 30. -/
inductive Category | ordinary | coordinator | trainer | complementaryMeansOperator
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2015 [decreto] art. 30 n.º 2 e 3 (vigor 1900-01-01). Exam interval in years: 3, except
formador and operador de meios complementares, 5. -/
def examIntervalYears : Category → Nat
  | .trainer => 5
  | .complementaryMeansOperator => 5
  | _ => 3

/-- Source: Portaria 311/2015 [decreto] art. 30 n.º 2 e 5 (vigor 1900-01-01). Next exam due year, and whether the
lifeguard may exercise: failing the exam suspends the activity immediately. -/
def nextExamYear (c : Category) (lastExamYear : Nat) : Nat := lastExamYear + examIntervalYears c

/-- Source: Portaria 311/2015 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Failing the exam suspends the activity. -/
def mayExercise (failedLastExam : Bool) : Bool := !failedLastExam

theorem interval_bounds (c : Category) : 3 ≤ examIntervalYears c ∧ examIntervalYears c ≤ 5 := by
  cases c <;> decide

/-! ## Article 34 -/

/-- Source: Portaria 311/2015 [decreto] art. 34 n.º 2 e 3 (vigor 1900-01-01). Deadline for pool devices and for
associations certified under the former regime: 1 June 2016. -/
def transitionDeadline : Date := ⟨2016, 6, 1⟩

/-- Source: Portaria 311/2015 [decreto] art. 34 n.º 2 e 3 (vigor 1900-01-01). Compliance required on date `d`. -/
def transitionComplianceRequired (d : Date) : Bool := decide (transitionDeadline ≤ d)

/-- Source: Portaria 311/2015 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Equipment acquired before entry into force
stays valid if ISN-certified. -/
def legacyEquipmentValid (acquiredBeforeEntry isnCertified : Bool) : Bool := acquiredBeforeEntry && isnCertified

/-- Vigor date the DB shows for the current wording of art. 23 (and 3). -/
def art23VigorDate : Date := ⟨2016, 6, 17⟩

theorem pool_deadline_before_amended_vigor : transitionDeadline < art23VigorDate := by decide

/-! ## Anexo article 2 -/

/-- Source: Portaria 311/2015 [anexo] art. 2 n.º 3 e 4 (vigor 2015-09-29). Corridor in front of the post: free of
bathers and objects, at least 4 m wide (width in cm), reaching the water line. -/
def corridorCompliant (widthCm : Nat) (free reachesWater : Bool) : Bool :=
  free && reachesWater && 400 ≤ widthCm

end Law.Acts.Portaria_311_2015.P007
