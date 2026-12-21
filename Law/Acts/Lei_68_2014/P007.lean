import Law.Common

/-!
# Lei 68/2014 (regime jurídico da atividade de nadador-salvador), selected articles

## Articles formalized
* decreto 6: transitional application of Portarias 1040/2008, 1045/2008 and 1531/2008 until the new portarias
  enter into force; 90-day approval deadline.
* anexo 9: composition of the Comissão Técnica (12 voting members), substitute chair (DGAM), designation by the
  president after 30 days without agreement (alíneas e) to g)), non-voting guests, no remuneration.
* anexo 13: 90-day deadline for the proposal of the internal regulation.
* anexo 16: exclusive competence of EFNSP certified by both ISN and EAM; 30-day communication to ISN.
* anexo 23: the five admission tests and their limits.
* anexo 30: lifeguards per beach front (2; one per 50 m from 100 m), lunch period, PIS (binding ISN opinion,
  30-day / before-next-season deadline).
* anexo 31: public pools (two lifeguards, capacity formula, sum over tanks, two per tank when surveillance is not
  effective, facultative regime, telescopic chairs from 500 m², slides > 3 m, ISN increase > 1500 m²).
* anexo 32: periodic exams (3 years; 5 years for operators of complementary means), suspension on failure, 15 days
  to propose a new exam or repeat the course.
* anexo 36, 37: hour requirements for coordenador and formador.
* anexo 38: contracting by concessionaires, via associations, 15-day copy to the maritime authority.

## Modelling choices and readings
* Every "prazo de N dias" is counted in calendar days with `Date.addDays`, from the trigger the text names; the
  statute does not say how the days are counted. Art. 6 does not name the start of the 90 days: it is an input.
* Art. 30 n.º 2 "um nadador-salvador profissional por cada 50 metros" does not say how a remainder is treated.
  `beachUnits` carries both readings (floor / ceiling); `beach_readings_differ` gives the cases (e.g. 120 m:
  2 vs 3). Neither reading creates a cliff at 100 m (`beach_no_cliff_at_100`).
* Art. 30 n.º 4: PIS may alter "o quantitativo ... mencionado no número anterior", literally n.º 3 (lunch period).
  Whether it also reaches n.ºs 1-2 is a flag (`PisReading`); `pis_readings_differ`. Not reported as a finding: the
  literal reading is coherent (a PIS adjusting only the lunch presence) and removes no rule.
* Art. 30 n.º 3: during lunch the obligation is read as "at least one", replacing n.ºs 1-2 for that period.
* Art. 31 n.º 2 (at least two) and n.º 4 a) (one up to 400 bathers) are combined as a maximum; then n.º 4 a) never
  decides the number (`pool_floor_dominates`): a redundancy, noted, not a finding. Read instead as "simultaneously
  on watch" (n.º 4) vs "services contracted" (n.º 2), both are kept as separate outputs (`poolOnWatch`, `poolStaff`).
* Art. 31 n.º 8 (number from anexo I of DR 5/97) and n.º 9 (ISN despacho) are external numbers: `Option Nat`
  parameters. "situações específicas" in n.º 9 is a `Bool`.
* Art. 32: "operador de meios complementares" is not one of the categories of art. 34 n.º 1 (read from the DB);
  its 5-year exam is read as an extra exam on top of the 3-year one of n.º 2, not as replacing it.
  The 15 days of n.º 5 are counted from the failed exam (the text names no trigger).
* Art. 9: 12 voting members; the article sets no quorum or casting vote (ties are possible: `commission_even`).

## Findings
* `exclusive_competence_conflict`: anexo 16 n.º 1 vs anexo 34 n.º 3 (outside the batch, read from
  the DB). «a atribuição das categorias previstas no presente Regulamento são da competência
  exclusiva das EFNSP» vs «A atribuição das categorias previstas no presente Regulamento é da
  competência exclusiva do ISN». Two bodies are given exclusive competence for the same act, in the
  same words, and neither rule is special in relation to the other. Art. 16 n.º 3 (the schools
  communicate «a atribuição da categoria de nadador-salvador» to ISN) supports the first rule but
  does not displace the second, and arts. 35 to 37 do not say who attributes.

## Left out
* Art. 6 "com as necessárias adaptações": judgment, not modelled beyond the applicable-regime choice.
* Contents of the appendix (functions of each category) and of the portarias.
-/

namespace Law.Acts.Lei_68_2014.P007

open Law

/-! ## decreto art. 6 -/

/-- Which regulatory instrument governs a matter covered by a portaria foreseen in the Regulamento. -/
inductive Instrument where
  | newPortaria
  | oldPortarias1040_1045_1531_2008
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [decreto] art. 6 (vigor 1900-01-01). Until the new portaria enters into force, Portarias
1040/2008, 1045/2008 and 1531/2008 apply (with adaptations). -/
def applicableInstrument (newPortariaInForce : Bool) : Instrument :=
  if newPortariaInForce then .newPortaria else .oldPortarias1040_1045_1531_2008

/-- Source: Lei 68/2014 [decreto] art. 6 (vigor 1900-01-01). Last day to approve the portarias: 90 days from the
start date (not named in the text; an input). -/
def portariaApprovalDeadline (start : Date) : Date := start.addDays 90

/-- Source: Lei 68/2014 [decreto] art. 6 (vigor 1900-01-01). Late approval does not end the transitional regime:
the old portarias keep applying until the new one is in force, whatever the date. -/
theorem old_portarias_survive_deadline (start today : Date) (_h : portariaApprovalDeadline start < today) :
    applicableInstrument false = .oldPortarias1040_1045_1531_2008 := rfl

/-! ## anexo art. 9 -/

/-- Seats of the Comissão Técnica (n.º 1 a) to h)). -/
inductive Seat where
  | diretorISN | mdn | dgam | eam | efnsp | assocNS | assocConcessionarios | coordenadores
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Number of members per seat. -/
def seatCount : Seat → Nat
  | .diretorISN => 1 | .mdn => 2 | .dgam => 1 | .eam => 1 | .efnsp => 1 | .assocNS => 1
  | .assocConcessionarios => 1 | .coordenadores => 4

def allSeats : List Seat :=
  [.diretorISN, .mdn, .dgam, .eam, .efnsp, .assocNS, .assocConcessionarios, .coordenadores]

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 1 e 5 (vigor 1900-01-01). Voting members (n.º 5 guests do not vote). -/
def votingMembers : Nat := (allSeats.map seatCount).foldl (· + ·) 0

/-- Twelve voting members: an even body, and art. 9 gives no casting vote. -/
theorem commission_even : votingMembers = 12 ∧ votingMembers % 2 = 0 := by decide

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Who chairs: the Diretor do ISN, or the DGAM
representative when the Diretor is absent or impeded. -/
def chair (presidentAvailable : Bool) : Seat := if presidentAvailable then .diretorISN else .dgam

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 4 (vigor 1900-01-01). The president may designate the
representatives of alíneas e) to g) once 30 days have passed since the notification without agreement. -/
def presidentMayDesignate (s : Seat) (notified today : Date) (agreementReached : Bool) : Bool :=
  (s == .efnsp || s == .assocNS || s == .assocConcessionarios) &&
  !agreementReached && decide (notified.addDays 30 ≤ today)

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The four coordinators (alínea h)) are invited by
the president among nationals of recognised merit (a judgment input). -/
def coordinatorInviteValid (invitedByPresident nationalOfRecognisedMerit : Bool) : Bool :=
  invitedByPresident && nationalOfRecognisedMerit

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 6 e 7 (vigor 1900-01-01). The secretary is one of the members, and no
participation is remunerated. -/
def secretaryValid (isMember designatedByPresident : Bool) : Bool := isMember && designatedByPresident

/-- Source: Lei 68/2014 [anexo] art. 9 n.º 7 (vigor 1900-01-01). Remuneration for any participation. -/
def remunerationCents (_participations : Nat) : Cents := 0

/-- The DGAM, MDN, EAM and coordinator seats are never subject to the president's designation power. -/
theorem designation_only_e_to_g (n t : Date) (a : Bool) :
    presidentMayDesignate .dgam n t a = false ∧ presidentMayDesignate .mdn n t a = false ∧
    presidentMayDesignate .eam n t a = false ∧ presidentMayDesignate .coordenadores n t a = false := by
  simp [presidentMayDesignate]

/-! ## anexo art. 13 -/

/-- Source: Lei 68/2014 [anexo] art. 13 (vigor 1900-01-01). Last day for the Comissão Técnica to present the
internal-regulation proposal (to the ministers of defence and finance): 90 days from the Regulamento's entry into force. -/
def internalRegulationDeadline (regulamentoInForce : Date) : Date := regulamentoInForce.addDays 90

/-! ## anexo art. 16 -/

/-- Source: Lei 68/2014 [anexo] art. 16 n.º 1 (vigor 1900-01-01). A school may train professional lifeguards and
attribute categories only if certified by both ISN and EAM. -/
def schoolMayTrainAndAttribute (certifiedByISN certifiedByEAM : Bool) : Bool := certifiedByISN && certifiedByEAM

/-- Source: Lei 68/2014 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Last day to communicate the category to ISN:
30 days after the end of the course. -/
def communicationDeadline (courseEnd : Date) : Date := courseEnd.addDays 30

def communicationOnTime (courseEnd sent : Date) : Bool := decide (sent ≤ communicationDeadline courseEnd)

/-- Bodies that the Regulamento names as competent. -/
inductive Body where
  | efnspCertified | isn
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Bodies with exclusive competence for the
attribution of categories according to art. 16. -/
def exclusiveAttributor16 : Body := .efnspCertified

/-- Source: Lei 68/2014 [anexo] art. 34 n.º 3 (vigor 1900-01-01). "A atribuição das categorias previstas no presente
Regulamento é da competência exclusiva do ISN". -/
def exclusiveAttributor34 : Body := .isn

/-- Finding: two provisions each give a different body *exclusive* competence for attributing the categories. -/
theorem exclusive_competence_conflict : exclusiveAttributor16 ≠ exclusiveAttributor34 := by decide

/-! ## anexo art. 23 -/

/-- Results of the admission exam. Times in seconds, depth in centimetres, distances in metres. -/
structure AdmissionExam where
  freestyle100Seconds : Nat
  freestyleNotBackstroke : Bool
  underwaterSeconds : Nat
  backKick25Completed : Bool
  objectsRetrieved : Nat
  objectDepthCm : Nat
  run2400Seconds : Nat
  runFlatTerrain : Bool

/-- Source: Lei 68/2014 [anexo] art. 23 (vigor 1900-01-01). Passing the five admission tests: a) 100 m any style but
backstroke in at most 1 min 50 s; b) at least 20 s underwater; c) 25 m backstroke legs only; d) two objects at least
2 m deep; e) 2400 m on roughly flat ground in at most 14 min. -/
def admissionPassed (e : AdmissionExam) : Bool :=
  decide (e.freestyle100Seconds ≤ 110) && e.freestyleNotBackstroke &&
  decide (20 ≤ e.underwaterSeconds) &&
  e.backKick25Completed &&
  decide (2 ≤ e.objectsRetrieved) && decide (200 ≤ e.objectDepthCm) &&
  decide (e.run2400Seconds ≤ 840) && e.runFlatTerrain

/-- Doing better on any timed test never turns a pass into a fail. -/
theorem admission_monotone (e : AdmissionExam) (t u r : Nat) (ht : t ≤ e.freestyle100Seconds)
    (hu : e.underwaterSeconds ≤ u) (hr : r ≤ e.run2400Seconds) (h : admissionPassed e = true) :
    admissionPassed { e with freestyle100Seconds := t, underwaterSeconds := u, run2400Seconds := r } = true := by
  simp only [admissionPassed, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩ := h
  exact ⟨⟨⟨⟨⟨⟨⟨by omega, h2⟩, by omega⟩, h4⟩, h5⟩, h6⟩, by omega⟩, h8⟩

/-! ## anexo art. 30 -/

/-- How "um ... por cada 50 metros" treats a remainder. -/
inductive Per50Reading where
  | floor   -- only complete 50 m stretches count
  | ceil    -- any started 50 m stretch counts
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 30 n.º 2 (vigor 1900-01-01). One lifeguard per 50 m of beach front. -/
def beachUnits (r : Per50Reading) (lenM : Nat) : Nat :=
  match r with
  | .floor => lenM / 50
  | .ceil => (lenM + 49) / 50

/-- Source: Lei 68/2014 [anexo] art. 30 n.º 1 e 2 (vigor 1900-01-01). Lifeguards required on a concessioned beach
front during the opening hours (outside lunch): two; from 100 m, one per 50 m. -/
def beachBase (r : Per50Reading) (lenM : Nat) : Nat :=
  if 100 ≤ lenM then beachUnits r lenM else 2

/-- How far a PIS (n.º 4) reaches. -/
inductive PisReading where
  | literal   -- "número anterior" = n.º 3 only (lunch period)
  | general   -- n.ºs 1 to 3
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 30 n.º 5 (vigor 1900-01-01). A PIS is effective only with the prior binding
favourable opinion of ISN. -/
def pisEffective (pisExists isnFavourableOpinion : Bool) : Bool := pisExists && isnFavourableOpinion

/-- Source: Lei 68/2014 [anexo] art. 30 n.º 1 a 4 (vigor 1900-01-01). Lifeguards required: n.ºs 1-2 outside lunch,
one during lunch (n.º 3), with a PIS number (n.º 4) replacing the figure(s) it reaches. -/
def beachRequired (r : Per50Reading) (pr : PisReading) (lenM : Nat) (lunch : Bool)
    (pis : Option Nat) : Nat :=
  match pis, lunch, pr with
  | some n, true, _ => n
  | some n, false, .general => n
  | _, true, _ => 1
  | _, false, _ => beachBase r lenM

/-- The two readings of n.º 2 differ exactly when the length is not a multiple of 50 (from 100 m). -/
theorem beach_readings_differ (len : Nat) (h : 100 ≤ len) :
    beachBase .floor len = beachBase .ceil len ↔ len % 50 = 0 := by
  simp only [beachBase, beachUnits, if_pos h]
  omega

example : beachBase .floor 120 = 2 ∧ beachBase .ceil 120 = 3 := by decide

/-- No jump at the 100 m threshold under either reading: 99 m and 100 m both need two. -/
theorem beach_no_cliff_at_100 (r : Per50Reading) : beachBase r 99 = 2 ∧ beachBase r 100 = 2 := by
  cases r <;> decide

/-- Under both readings the number never decreases with the length and is at least two. -/
theorem beach_monotone (r : Per50Reading) (a b : Nat) (h : a ≤ b) :
    2 ≤ beachBase r a ∧ beachBase r a ≤ beachBase r b := by
  cases r <;> simp only [beachBase, beachUnits] <;> split <;> split <;> omega

/-- The PIS readings differ outside lunch: literally, a PIS cannot change the n.ºs 1-2 figure. -/
theorem pis_readings_differ (r : Per50Reading) (len n : Nat) (h : n ≠ beachBase r len) :
    beachRequired r .literal len false (some n) ≠ beachRequired r .general len false (some n) := by
  simp [beachRequired]; exact fun h' => h h'.symm

/-- Without a PIS, the lunch obligation (one) is below the general one on any beach front. -/
theorem lunch_reduces (r : Per50Reading) (pr : PisReading) (len : Nat) :
    beachRequired r pr len true none < beachRequired r pr len false none := by
  have := (beach_monotone r len len (Nat.le_refl _)).1
  simp [beachRequired]; omega

/-- Source: Lei 68/2014 [anexo] art. 30 n.º 7 (vigor 1900-01-01). A PIS requested by a concessionaire must be drawn
up within 30 days of receipt of the request and before the start of the next bathing season. -/
def pisOnTime (received nextSeasonStart done : Date) : Bool :=
  decide (done ≤ received.addDays 30) && decide (done < nextSeasonStart)

/-- When the 30 days run past the start of the season, the season start is the binding limit. -/
theorem pis_season_binds (received season done : Date) (h : season ≤ done) :
    pisOnTime received season done = false := by
  simp only [pisOnTime, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)

/-! ## anexo art. 31 -/

structure Pool where
  isAquaticPark : Bool
  /-- maximum instantaneous bather capacity of each tank -/
  tankCapacities : List Nat
  /-- n.º 6: separation or shape of the tanks prevents effective surveillance -/
  surveillanceIneffective : Bool
  /-- largest water surface of a tank, m² -/
  maxTankAreaM2 : Nat
  /-- total water surface, m² -/
  waterAreaM2 : Nat
  /-- n.º 3 a): tourist resort pool, restricted access, guests only -/
  touristGuestsOnly : Bool
  /-- n.º 3 b): sports training/competition pool, during those activities only -/
  sportsActivityOnly : Bool
  /-- n.º 3: permanent watch by an identified BLS-trained technician and materials as fixed by ISN -/
  technicianAndMaterials : Bool
  /-- n.º 8: number from anexo I of DR 5/97 when there are slides higher than 3 m -/
  slideNumber : Option Nat
  /-- n.º 9: number fixed by ISN despacho -/
  isnDespachoNumber : Option Nat

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 4 e 5 (vigor 2017-08-02). One lifeguard up to 400 bathers, one more per
400 additional or fraction, on the sum of the capacities of all tanks. -/
def byCapacity (capacity : Nat) : Nat := 1 + (capacity - 400 + 399) / 400

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 4 a 6 (vigor 2017-08-02). Lifeguards permanently on watch: capacity
formula on the summed capacity, at least two per tank when surveillance is not effective. -/
def poolOnWatch (p : Pool) : Nat :=
  let cap := byCapacity (p.tankCapacities.foldl (· + ·) 0)
  if p.surveillanceIneffective then max cap (2 * p.tankCapacities.length) else cap

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 3 (vigor 2017-08-02). Lifeguards are facultative under a) or b) with a
technician and materials. -/
def poolFacultative (p : Pool) : Bool :=
  p.technicianAndMaterials && (p.touristGuestsOnly || p.sportsActivityOnly)

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 2, 3, 8 e 9 (vigor 2017-08-02). Minimum lifeguards a public pool must
have (aquatic parks are outside n.º 1 but inside n.º 8): at least two (n.º 2) and the n.º 4-6 figure; the DR 5/97
figure for slides above 3 m; the ISN figure when ISN raises it. `none` means lifeguards are facultative. -/
def poolStaff (p : Pool) : Option Nat :=
  if poolFacultative p then none else
  let base := match p.slideNumber with
    | some n => n
    | none => max 2 (poolOnWatch p)
  some (match p.isnDespachoNumber with
    | some n => max n base
    | none => base)

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 9 (vigor 2017-08-02). ISN raises the number when a tank exceeds
1500 m² or specific situations arise (judgment input). -/
def isnMustRaise (p : Pool) (specificSituation : Bool) : Bool :=
  decide (1500 < p.maxTankAreaM2) || specificSituation

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 7 (vigor 2017-08-02). ISN-certified telescopic chairs from 500 m² of
water surface. -/
def needsTelescopicChairs (p : Pool) : Bool := decide (500 ≤ p.waterAreaM2)

/-- Source: Lei 68/2014 [anexo] art. 31 n.º 1 (vigor 2017-08-02). ISN-certified safety devices are compulsory
for public pools other than aquatic parks. -/
def needsCertifiedDevice (p : Pool) : Bool := !p.isAquaticPark

/-- The n.º 4 b) step: 400 → 1, 401 → 2, 800 → 2, 801 → 3. -/
example : byCapacity 400 = 1 ∧ byCapacity 401 = 2 ∧ byCapacity 800 = 2 ∧ byCapacity 801 = 3 := by decide

/-- Redundancy (note): with the floor of two of n.º 2, the "one up to 400" of n.º 4 a) never decides the number;
up to 800 bathers the answer is two either way. -/
theorem pool_floor_dominates (c : Nat) (h : c ≤ 800) : max 2 (byCapacity c) = 2 := by
  unfold byCapacity; omega

/-- The capacity formula never decreases. -/
theorem byCapacity_mono (a b : Nat) (h : a ≤ b) : byCapacity a ≤ byCapacity b := by
  unfold byCapacity; omega

/-- Splitting the same capacity into tanks that cannot be watched together needs at least two per tank. -/
theorem ineffective_two_per_tank (p : Pool) (h : p.surveillanceIneffective = true) :
    2 * p.tankCapacities.length ≤ poolOnWatch p := by
  simp [poolOnWatch, h]; omega

/-! ## anexo art. 32 -/

/-- Source: Lei 68/2014 [anexo] art. 32 n.º 2 e 3 (vigor 1900-01-01). Exam interval in years: three for every
lifeguard in activity; five for the separate operator-of-complementary-means exam. -/
def examIntervalYears (operatorExam : Bool) : Nat := if operatorExam then 5 else 3

/-- Source: Lei 68/2014 [anexo] art. 32 n.º 2 e 3 (vigor 1900-01-01). Next exam due: same day and month, interval
years later. -/
def nextExamDue (lastExam : Date) (operatorExam : Bool) : Date :=
  { lastExam with y := lastExam.y + examIntervalYears operatorExam }

/-- Status after a periodic exam. -/
inductive ExamOutcome where
  | active | suspended | mustRepeatCourse
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 32 n.º 4 e 5 (vigor 1900-01-01). Failure suspends the activity at once; if
the lifeguard does not apply (at own cost) for a new exam within 15 days, the course must be repeated. -/
def examOutcome (passed : Bool) (failedOn today : Date) (appliedForNewExam : Option Date) : ExamOutcome :=
  if passed then .active
  else match appliedForNewExam with
    | some d => if d ≤ failedOn.addDays 15 then .suspended else .mustRepeatCourse
    | none => if today ≤ failedOn.addDays 15 then .suspended else .mustRepeatCourse

/-- A failed exam never leaves the lifeguard active. -/
theorem failure_never_active (f t : Date) (a : Option Date) : examOutcome false f t a ≠ .active := by
  unfold examOutcome; cases a <;> simp <;> split <;> simp

/-! ## anexo art. 36, 37 -/

inductive Category where
  | nadadorSalvador | coordenador | formador
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Coordinator: course plus 2000 hours as
nadador-salvador, 1000 of them on a sea beach (attested by the employer, verified by ISN). -/
def eligibleCoordenador (current : Category) (course : Bool) (hoursNS beachHoursNS : Nat) (verifiedByISN : Bool) :
    Bool :=
  current == .nadadorSalvador && course && decide (2000 ≤ hoursNS) && decide (1000 ≤ beachHoursNS) &&
  decide (beachHoursNS ≤ hoursNS) && verifiedByISN

/-- Source: Lei 68/2014 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Formador: a coordinator with the course plus
3500 hours as coordinator, 1500 of them on a sea beach (attested and verified). -/
def eligibleFormador (current : Category) (course : Bool) (hoursCoord beachHoursCoord : Nat)
    (verifiedByISN : Bool) : Bool :=
  current == .coordenador && course && decide (3500 ≤ hoursCoord) && decide (1500 ≤ beachHoursCoord) &&
  decide (beachHoursCoord ≤ hoursCoord) && verifiedByISN

/-- Reaching formador takes at least 5500 hours of practice (2000 as NS, then 3500 as coordinator), 2500 of them
on sea beaches. -/
theorem formador_min_hours (h1 h2 b1 b2 : Nat) (c1 c2 v1 v2 : Bool)
    (hc : eligibleCoordenador .nadadorSalvador c1 h1 b1 v1 = true)
    (hf : eligibleFormador .coordenador c2 h2 b2 v2 = true) : 5500 ≤ h1 + h2 ∧ 2500 ≤ b1 + b2 := by
  simp [eligibleCoordenador, eligibleFormador] at hc hf
  omega

/-! ## anexo art. 38 -/

/-- Who may hire the lifeguard. -/
inductive Hirer where
  | concessionaire | lifeguardAssociation | firefighterAssociation | other
  deriving DecidableEq, Repr

/-- Source: Lei 68/2014 [anexo] art. 38 n.º 2 e 3 (vigor 2017-08-02). On concessioned beaches the hiring is the
concessionaire's, possibly through recognised lifeguard associations or firefighter associations. -/
def validHiringOnConcession (contractingParty : Hirer) (onBehalfOfConcessionaire : Bool) : Bool :=
  match contractingParty with
  | .concessionaire => true
  | .lifeguardAssociation | .firefighterAssociation => onBehalfOfConcessionaire
  | .other => false

/-- Source: Lei 68/2014 [anexo] art. 38 n.º 4 (vigor 2017-08-02). In maritime jurisdiction a copy of the contract
goes to the local maritime authority within 15 days of its conclusion. -/
def contractCopyOnTime (maritimeJurisdiction : Bool) (concluded : Date) (sent : Option Date) : Bool :=
  if !maritimeJurisdiction then true
  else match sent with
    | some s => decide (s ≤ concluded.addDays 15)
    | none => false

end Law.Acts.Lei_68_2014.P007
