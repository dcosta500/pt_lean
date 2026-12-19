import Law.Common

/-!
# Varios batch 2011: DR 8/1990 arts. 9, 10; DR 16/2012 arts. 3, 6, 10; DR 12/2012 arts. 3, 14, 15;
# DRR 13-E/1997/M (anexo) arts. 22, 22-A, 24; DRR 20/2005/A art. 4; DRR 7/2006/M arts. 1, 5;
# DRR 7/2008/A art. 11; DRR 15/2020/M arts. 4, 6; Diretiva 3/2026 arts. 3, 4, 7, 8, 9, 10; Lei 127/1999 art. 13

## Articles formalized
* DR 8/1990 art. 9 n.ºs 2, 3 (30-day reply of the postal operator, silence read as "no space needed",
  receptacles still due); art. 10 n.ºs 3, 4 (ICP competence, 40 % / 60 % split of the coimas).
* DR 16/2012 art. 6 (25-member composition of the CNU advisory council, who designates whom, four-year mandate of
  members c) to l), quorum of two thirds of the members designated).
* DRR 13-E/1997/M anexo art. 22 n.ºs 2, 3 (transition after three years in the functions, with habilitações);
  art. 22-A (chefe de repartição to chefe de departamento: index equal or immediately above, seniority kept when the
  impulse is at most 10 points); art. 24 n.ºs 1, 4, 5, 7, 14 (recruitment rules: years in category and classification).
* DRR 20/2005/A art. 4 (free access for credentialed divers; anchoring ban zones).
* DRR 7/2006/M art. 1 (copy of the working-time map at least eight days before it takes effect); art. 5 n.ºs 2, 3
  (independent worker in the employer's place; Livrete Individual de Controlo usable up to 2020-09-30).
* DRR 7/2008/A art. 11 n.ºs 1, 3 (binding opinion within 60 working days of receipt; evaluation team dispensable
  for detail adjustments only).
* Diretiva 3/2026 art. 3 (schedule by voltage level and BTN targets 64 % / 91 % / 100 %), arts. 4 and 7 (plans due
  60 days after entry into force), art. 8 n.ºs 2, 4 to 6 (30-day notice, default weekly cycle, 60-day window to change
  without the 12-month minimum), art. 9 (monthly then quarterly reporting, 45-day start, 2026-12-31 report),
  art. 10 n.ºs 3, 4 (no unilateral change without express clause; contracts after the 30-day term must state the rules).
* Lei 127/1999 art. 13 (regulation due in 120 days; trigger is a parameter, the article gives none).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de / após" a date does not count that date (last day = date + N).
* Diretiva 3/2026 enters into force the day after publication (art. 12, read in this session); publication date
  2026-08-19 is the DR date in the header shown by `show`, so entry into force is 2026-08-20.
* Diretiva art. 3 n.º 3 targets are cumulative shares of BTN clients with two/three-period tariffs, in `Rate`
  (milli-percent); a target "até" a date is met on that date (inclusive).
* DRR 7/2008/A art. 11: working days exclude Saturday, Sunday and a holiday predicate given as input; days are counted
  as day numbers (`Date.toDays`), starting the day after receipt.
* DRR 20/2005/A art. 4 n.º 2: the depth band «entre as cotas 0 e -10 metros» is read as qualifying the Baía da Prainha
  only; location facts (east of Monte Brasil, between Ponta do Farol and Cais da Figueirinha) are inputs; distances
  are metres and «até ao afastamento de ... 185 metros» is inclusive.
* DRR 13-E/1997/M art. 24: «pelo menos N anos ... classificados de X» is read as N years with every classification at
  least X (inputs: years, and the lowest classification in those years).
* DR 16/2012 art. 6 n.º 7: «pelo menos, dois terços dos seus membros» is read against the 25 seats of n.º 1.

## Findings
none.

## Notes (not findings)
* DRR 13-E/1997/M anexo art. 24 n.º 9 cites «n.º 8 e na alínea c) do n.º 7 do artigo 32.º do presente diploma»; the
  anexo has no art. 32 in the DB (it ends at art. 25). The intended text is plainly art. 24 itself; the rule (the stage
  integrates a training course) stands either way.
* Diretiva 3/2026 art. 7 n.º 4 calls the implementation plan the one «previsto no Artigo 3.º»; it is set up in art. 4
  (art. 3 n.º 4 also mentions it). Art. 7 n.º 5 reads «plano de comunicação provado» (for «aprovado»). Art. 8 n.ºs 4
  and 5 speak of a «ciclo semanal opcional», while art. 2 (read in this session) names «ciclo semanal por épocas».
  Drafting slips that change nothing.
* Diretiva art. 9 n.º 1 (monthly until 2027-12-31) and n.º 3 (quarterly from January 2028) leave no gap
  (`reporting_no_gap`).
* DR 16/2012 art. 6: the quorum is 17 of 25 seats (`quorum_is_17`); the president is ex officio, so 16 others suffice.

## Left out
DR 8/1990 art. 9 n.º 1 (duty to share projects, no decidable condition), art. 10 n.ºs 1, 2 (remission to DL 176/88,
who draws up the auto); DR 16/2012 art. 6 n.º 6 (competences); DRR 13-E/1997/M art. 22 n.º 1, art. 24 n.ºs 2, 3, 6,
8 to 13, 15 (remissions to general law and remuneration tables); DRR 7/2006/M art. 5 n.º 1 (remission to CT art.
202); DRR 7/2008/A art. 11 n.º 2; Diretiva art. 3 n.º 5 (deadline in RRC art. 51 n.º 6, a parameter here), arts. 4 and
7 n.ºs 2, 3 (contents of plans), art. 8 n.ºs 1, 3, art. 10 n.ºs 1, 2. Triaged: DR 16/2012 arts. 3, 10; DR 12/2012
arts. 3, 14, 15; DRR 15/2020/M arts. 4, 6.
-/

namespace Law.Acts.Varios.P2011

open Law

/-! ## DR 8/1990 art. 9 -/

/-- Source: DR 8/1990 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The operator replies within 30 days of learning of
the projects. -/
def replyDays : Nat := 30

/-- Source: DR 8/1990 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Last day of the operator's reply. -/
def replyDeadline (known : Date) : Date := known.addDays replyDays

/-- Outcome of art. 9 for one project. -/
structure Outcome9 where
  /-- The operator is taken to need reserved space (as stated in its reply). -/
  spaceReserved : Bool
  /-- Buildings still need receptacles under art. 3 n.ºs 1 to 5. -/
  receptaclesRequired : Bool
  deriving DecidableEq, Repr

/-- Source: DR 8/1990 [decreto] art. 9 n.ºs 2, 3 (vigor 1900-01-01). `reply = none`: no reply; `some (d, asks)`: reply
on day `d` asking (or not) for space. A missing or late reply means no space is needed, but receptacles remain due. -/
def outcome9 (known : Date) (reply : Option (Date × Bool)) : Outcome9 :=
  match reply with
  | some (d, asks) =>
      if d ≤ replyDeadline known then ⟨asks, true⟩ else ⟨false, true⟩
  | none => ⟨false, true⟩

/-- Silence never removes the duty to fit receptacles. -/
theorem receptacles_always_required (k : Date) (r : Option (Date × Bool)) :
    (outcome9 k r).receptaclesRequired = true := by
  unfold outcome9; split
  · split <;> rfl
  · rfl

/-! ## DR 8/1990 art. 10 -/

/-- Source: DR 8/1990 [decreto] art. 10 n.º 3 (vigor 1900-01-01). ICP processes the offences and applies the coimas. -/
def coimaAuthority : String := "ICP"

/-- Source: DR 8/1990 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Share of the investigating entity (milli-percent). -/
def instructorShare : Rate := 40000

/-- Source: DR 8/1990 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Share of the State (milli-percent). -/
def stateShare : Rate := 60000

/-- The two shares exhaust the proceeds exactly, for every amount. -/
theorem coima_split_exact (x : Cents) :
    scaled x instructorShare + scaled x stateShare = scaled x 100000 := by
  unfold scaled instructorShare stateShare; omega

/-! ## DR 16/2012 art. 6 -/

/-- Source: DR 16/2012 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Seat categories a) to l) of the advisory council. -/
inductive Seat where
  | a_president | b_unescoRep | c_government | d_azores | e_madeira | f_anmp
  | g_higherEd | h_privateSchools | i_institutions | j_ngos | l_schools
  deriving DecidableEq, Repr

/-- Source: DR 16/2012 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Number of members per seat category. -/
def Seat.count : Seat → Nat
  | .a_president => 1 | .b_unescoRep => 1 | .c_government => 6 | .d_azores => 1 | .e_madeira => 1
  | .f_anmp => 1 | .g_higherEd => 3 | .h_privateSchools => 2 | .i_institutions => 3 | .j_ngos => 5
  | .l_schools => 1

def allSeats : List Seat :=
  [.a_president, .b_unescoRep, .c_government, .d_azores, .e_madeira, .f_anmp, .g_higherEd,
   .h_privateSchools, .i_institutions, .j_ngos, .l_schools]

/-- Source: DR 16/2012 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Total seats. -/
def totalSeats : Nat := (allSeats.map Seat.count).foldl (· + ·) 0

/-- How a seat is filled. -/
inductive Filling where
  | exOfficio | ministerialDispatch | regionalGovernment | designatedByBody | electedByPeers
  deriving DecidableEq, Repr

/-- Source: DR 16/2012 [decreto] art. 6 n.ºs 1 to 4 (vigor 1900-01-01). How each seat is filled. -/
def Seat.filling : Seat → Filling
  | .a_president | .b_unescoRep => .exOfficio
  | .c_government => .ministerialDispatch
  | .d_azores | .e_madeira => .regionalGovernment
  | .f_anmp | .g_higherEd | .h_privateSchools => .designatedByBody
  | .i_institutions | .j_ngos | .l_schools => .electedByPeers

/-- Source: DR 16/2012 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Mandate in years of members c) to l) (none for a), b)). -/
def Seat.mandateYears : Seat → Option Nat
  | .a_president | .b_unescoRep => none
  | _ => some 4

/-- Source: DR 16/2012 [decreto] art. 6 n.º 7 (vigor 1900-01-01). Validly constituted once at least two thirds of the
members are designated. -/
def validlyConstituted (designated : Nat) : Bool := decide (3 * designated ≥ 2 * totalSeats)

theorem total_seats : totalSeats = 25 := by decide

theorem quorum_is_17 : validlyConstituted 17 = true ∧ validlyConstituted 16 = false := by decide

/-- Only ex-officio seats lack a fixed mandate. -/
theorem mandate_iff_not_exOfficio (s : Seat) :
    s.mandateYears = none ↔ s.filling = .exOfficio := by
  cases s <;> decide

/-! ## DRR 13-E/1997/M anexo art. 22 -/

/-- Source: DRR 13-E/1997/M [anexo] art. 22 n.º 2 (vigor 1900-01-01). Minimum years in the corresponding functions. -/
def transitionMinYears : Nat := 3

/-- Source: DRR 13-E/1997/M [anexo] art. 22 n.º 2 (vigor 1900-01-01). A listed official transits to the career whose
functions they perform if they did so for at least three years (as declared by the head of service) and hold the
literary habilitations required. -/
def transits22 (listedCategory : Bool) (yearsInFunctions : Nat) (declared habilitations : Bool) : Bool :=
  listedCategory && decide (yearsInFunctions ≥ transitionMinYears) && declared && habilitations

/-- Source: DRR 13-E/1997/M [anexo] art. 22 n.º 3 (vigor 1900-01-01). Seniority in the new career counts from the date of
effective exercise in the declaration. -/
def seniorityStart22 (effectiveExercise : Date) : Date := effectiveExercise

/-! ## DRR 13-E/1997/M anexo art. 22-A -/

/-- Source: DRR 13-E/1997/M [anexo] art. 22-A n.º 2 (vigor 2000-03-22). The new index: the lowest index of the new
category equal to or above the current one (`none` if the scale has none). -/
def transitionIndex : List Nat → Nat → Option Nat
  | [], _ => none
  | i :: rest, c =>
      match transitionIndex rest c with
      | none => if i ≥ c then some i else none
      | some j => if i ≥ c then some (min i j) else some j

/-- Source: DRR 13-E/1997/M [anexo] art. 22-A n.º 3 (vigor 2000-03-22). Time in the original step counts for progression
when the impulse is at most 10 points. -/
def keepsStepTime (current newIndex : Nat) : Bool := decide (newIndex - current ≤ 10)

/-- Source: DRR 13-E/1997/M [anexo] art. 22-A n.ºs 1, 4, 5 (vigor 2000-03-22). Chefes de repartição transit without
formalities, with effect from integration, into posts to be extinguished when vacant. -/
structure Transition22A where
  formalitiesRequired : Bool := false
  postsExtinguishedWhenVacant : Bool := true

theorem keepsStepTime_example : keepsStepTime 400 410 = true ∧ keepsStepTime 400 411 = false := by decide

/-- The new index is never below the current one. -/
theorem transitionIndex_ge : ∀ (scale : List Nat) (c i : Nat), transitionIndex scale c = some i → i ≥ c
  | [], _, _, h => by simp [transitionIndex] at h
  | x :: rest, c, i, h => by
      have ih := transitionIndex_ge rest c
      unfold transitionIndex at h
      split at h
      · split at h
        · cases h; omega
        · cases h
      · rename_i j hj
        have := ih j hj
        split at h
        · cases h; omega
        · cases h; exact this

theorem transitionIndex_example : transitionIndex [380, 395, 410, 430] 400 = some 410 := by decide

/-! ## DRR 13-E/1997/M anexo art. 24 -/

/-- Performance classifications, ordered. -/
inductive Classif where
  | insuficiente | suficiente | bom | muitoBom
  deriving DecidableEq, Repr

def Classif.rank : Classif → Nat
  | .insuficiente => 0 | .suficiente => 1 | .bom => 2 | .muitoBom => 3

def atLeast (c min : Classif) : Bool := decide (c.rank ≥ min.rank)

/-- Source: DRR 13-E/1997/M [anexo] art. 24 n.º 1 (vigor 1900-01-01). Reprography operators and cleaning auxiliaries
are recruited by competition among holders of compulsory schooling. -/
def eligibleReprographyOrCleaning (compulsorySchooling : Bool) : Bool := compulsorySchooling

/-- Source: DRR 13-E/1997/M [anexo] art. 24 n.º 4 a), b) (vigor 1900-01-01). Cook-chef from cooks, and cook from kitchen
assistants: at least five years classified at least Bom. -/
def eligibleCookPromotion (years : Nat) (lowest : Classif) : Bool :=
  decide (years ≥ 5) && atLeast lowest .bom

/-- Source: DRR 13-E/1997/M [anexo] art. 24 n.º 5 a), 7 a) (vigor 1900-01-01). Specialist monitor / specialist
employment technician: at least three years in the principal category classified Muito bom, or five years at least Bom. -/
def eligibleSpecialist (years : Nat) (lowest : Classif) : Bool :=
  (decide (years ≥ 3) && atLeast lowest .muitoBom) || (decide (years ≥ 5) && atLeast lowest .bom)

/-- Source: DRR 13-E/1997/M [anexo] art. 24 n.º 5 b), 7 b), 14 a), b) (vigor 1900-01-01). Promotion to the next category
(and coordinator / specialist coordinator): at least three years classified Bom. -/
def eligibleThreeYearsBom (years : Nat) (lowest : Classif) : Bool :=
  decide (years ≥ 3) && atLeast lowest .bom

/-- Source: DRR 13-E/1997/M [anexo] art. 24 n.º 5 c), 7 c) (vigor 1900-01-01). Entry grade: a technical-vocational course
of at least three years on top of nine years of schooling. (n.º 7 c) also admits the «curso complementar do ensino
liceal» with a training course: `altRoute`.) -/
def eligibleEntryGrade (courseYears schoolingYears : Nat) (altRoute : Bool) : Bool :=
  (decide (courseYears ≥ 3) && decide (schoolingYears ≥ 9)) || altRoute

/-- With Muito bom, three years already suffice for specialist; with only Bom, four years do not. -/
theorem specialist_cliff :
    eligibleSpecialist 3 .muitoBom = true ∧ eligibleSpecialist 4 .bom = false ∧
    eligibleSpecialist 5 .bom = true := by decide

/-! ## DRR 20/2005/A art. 4 -/

/-- Source: DRR 20/2005/A [decreto] art. 4 n.º 1 (vigor 2015-10-28). Access is free to any duly credentialed diver. -/
def mayDive (credentialed : Bool) : Bool := credentialed

/-- Source: DRR 20/2005/A [decreto] art. 4 n.º 2 (vigor 2015-10-28). Distance limit east of Monte Brasil (metres). -/
def monteBrasilBufferM : Nat := 185

/-- Where an anchoring is planned. -/
structure Spot where
  /-- East of Monte Brasil, between Ponta do Farol and Cais da Figueirinha. -/
  eastMonteBrasilStretch : Bool
  /-- Distance from Monte Brasil, in metres. -/
  distanceM : Nat
  /-- In the Baía da Prainha. -/
  prainha : Bool
  /-- Elevation of the seabed in centimetres (negative below datum). -/
  cotaCm : Int

/-- Source: DRR 20/2005/A [decreto] art. 4 n.º 2 (vigor 2015-10-28). Anchoring of vessels, buoys or any structure is
banned within 185 m east of Monte Brasil (Ponta do Farol to Cais da Figueirinha) and in the Baía da Prainha between the
0 and -10 m contours. -/
def anchoringBanned (s : Spot) : Bool :=
  (s.eastMonteBrasilStretch && decide (s.distanceM ≤ monteBrasilBufferM)) ||
  (s.prainha && decide (-1000 ≤ s.cotaCm) && decide (s.cotaCm ≤ 0))

/-! ## DRR 7/2006/M -/

/-- Source: DRR 7/2006/M [corpo] art. 1 (vigor 1900-01-01). Minimum advance of the copy sent to the Direcção Regional do
Trabalho (days). -/
def mapAdvanceDays : Nat := 8

/-- Source: DRR 7/2006/M [corpo] art. 1 (vigor 1900-01-01). The copy is on time if sent at least eight days before the
working-time map takes effect. -/
def mapCopyOnTime (sent takesEffect : Date) : Bool := decide (sent.addDays mapAdvanceDays ≤ takesEffect)

/-- Source: DRR 7/2006/M [corpo] art. 5 n.º 2 (vigor 2020-02-08). For independent workers the references to the
employer are to the worker. -/
def responsibleParty (independent : Bool) : String := if independent then "worker" else "employer"

/-- Source: DRR 7/2006/M [corpo] art. 5 n.º 3 (vigor 2020-02-08). Last day on which records may be kept in the Livrete
Individual de Controlo. -/
def livreteUntil : Date := ⟨2020, 9, 30⟩

/-- Source: DRR 7/2006/M [corpo] art. 5 n.º 3 (vigor 2020-02-08). Records may be kept in the Livrete up to 2020-09-30. -/
def livreteAllowed (recordDate : Date) : Bool := decide (recordDate ≤ livreteUntil)

/-- The Livrete option had lapsed by the DB snapshot. -/
theorem livrete_lapsed : livreteAllowed snapshot = false := by decide +kernel

/-! ## DRR 7/2008/A art. 11 -/

/-- A working day: Monday to Friday and not a holiday (`hol` on day numbers). -/
def isWorkingDay (hol : Nat → Bool) (n : Nat) : Bool := decide ((n + 2) % 7 < 5) && !hol n

/-- First working day at or after `n` (searching at most `fuel` days). -/
def nextWorkingDay (hol : Nat → Bool) : Nat → Nat → Nat
  | n, 0 => n
  | n, fuel + 1 => if isWorkingDay hol n then n else nextWorkingDay hol (n + 1) fuel

/-- The `k`-th working day after day `n` (the day `n` itself not counted). -/
def addWorkingDays (hol : Nat → Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => addWorkingDays hol (nextWorkingDay hol (n + 1) 366) k

/-- Source: DRR 7/2008/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). The Comissão Coordenadora's binding opinion is due
within 60 working days of receipt of the request. -/
def opinionWorkingDays : Nat := 60

/-- Source: DRR 7/2008/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Last day (day number) for the opinion. -/
def opinionDeadline (hol : Nat → Bool) (receipt : Date) : Nat :=
  addWorkingDays hol receipt.toDays opinionWorkingDays

/-- Source: DRR 7/2008/A [corpo] art. 11 n.º 3 (vigor 1900-01-01). Amending a selection table follows the approval regime;
the evaluation team may be dispensed with only for mere detail adjustments not contrary to the table in force. -/
def evaluationTeamDispensable (detailAdjustment contradictsTable : Bool) : Bool :=
  detailAdjustment && !contradictsTable

theorem nextWorkingDay_ge (hol : Nat → Bool) : ∀ f n, nextWorkingDay hol n f ≥ n
  | 0, n => by simp [nextWorkingDay]
  | f + 1, n => by
      unfold nextWorkingDay
      split
      · exact Nat.le_refl n
      · have := nextWorkingDay_ge hol f (n + 1); omega

theorem addWorkingDays_ge (hol : Nat → Bool) : ∀ k n, addWorkingDays hol n k ≥ n + k
  | 0, n => by simp [addWorkingDays]
  | k + 1, n => by
      unfold addWorkingDays
      have h1 := nextWorkingDay_ge hol 366 (n + 1)
      have h2 := addWorkingDays_ge hol k (nextWorkingDay hol (n + 1) 366)
      omega

/-- 60 working days are never shorter than 60 calendar days. -/
theorem opinion_at_least_60_calendar_days (hol : Nat → Bool) (r : Date) :
    opinionDeadline hol r ≥ r.toDays + 60 := addWorkingDays_ge hol 60 r.toDays

/-! ## Diretiva 3/2026 -/

/-- Source: Diretiva 3/2026 [corpo] art. 12 (vigor 1900-01-01). In force the day after publication (2026-08-19). -/
def directiveInForce : Date := (⟨2026, 8, 19⟩ : Date).addDays 1

/-- Supply levels. -/
inductive Supply where
  | mat | at_ | mt | bte
  /-- BTN with two- or three-period tariffs. -/
  | btnMulti
  /-- BTN without time differentiation. -/
  | btnSimple
  deriving DecidableEq, Repr

/-- Source: Diretiva 3/2026 [corpo] art. 3 n.º 1 (vigor 1900-01-01). MAT, AT, MT and BTE: new periods from 2027-04-01. -/
def highVoltageStart : Date := ⟨2027, 4, 1⟩

/-- Source: Diretiva 3/2026 [corpo] art. 3 n.ºs 1, 3, 4 (vigor 1900-01-01). Window (first, last day) in which the new
periods are applied, per supply type (MAT/AT/MT/BTE: a single date). -/
def window : Supply → Date × Date
  | .mat | .at_ | .mt | .bte => (highVoltageStart, highVoltageStart)
  | .btnMulti => (⟨2027, 7, 1⟩, ⟨2027, 12, 31⟩)
  | .btnSimple => (⟨2027, 11, 1⟩, ⟨2030, 3, 31⟩)

/-- Source: Diretiva 3/2026 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Cumulative share (milli-percent) of BTN multi-period
clients that must be converted by date `d`: 64 % by 2027-08-31, 91 % by 2027-09-30, all by 2027-12-31. -/
def requiredShare (d : Date) : Rate :=
  if (⟨2027, 12, 31⟩ : Date).key ≤ d.key then 100000
  else if (⟨2027, 9, 30⟩ : Date).key ≤ d.key then 91000
  else if (⟨2027, 8, 31⟩ : Date).key ≤ d.key then 64000
  else 0

/-- Source: Diretiva 3/2026 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The operator meets the targets at `d`. -/
def meetsTarget (d : Date) (converted total : Nat) : Bool :=
  decide ((converted : Int) * 100000 ≥ requiredShare d * total)

/-- Source: Diretiva 3/2026 [corpo] art. 3 n.º 5 (vigor 1900-01-01). For a simple-tariff BTN client who asks, or moves to
a two/three-period tariff, the meter is parametrised within the RRC art. 51 n.º 6 term (a parameter). -/
def onRequestDeadline (rrcDays : Nat) (request : Date) : Date := request.addDays rrcDays

theorem requiredShare_mono (a b : Date) (h : a.key ≤ b.key) : requiredShare a ≤ requiredShare b := by
  unfold requiredShare
  simp only [Date.key] at *
  repeat' split
  all_goals (show (_ : Int) ≤ _ ; omega)

/-- Source: Diretiva 3/2026 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The implementation plan is due 60 days after entry
into force. -/
def planDeadline : Date := directiveInForce.addDays 60

/-- Source: Diretiva 3/2026 [corpo] art. 7 n.ºs 1, 4 (vigor 1900-01-01). The communication plan is due on the same day,
and may be merged with the implementation plan into one document. -/
def commPlanDeadline : Date := directiveInForce.addDays 60

theorem planDeadline_value : planDeadline = ⟨2026, 10, 19⟩ := by decide +kernel

/-- Source: Diretiva 3/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Retailers notify clients at least 30 days before the
new periods take effect. -/
def noticeOnTime (sent effect : Date) : Bool := decide (sent.addDays 30 ≤ effect)

/-- Metering cycle of MAT/AT/MT clients. -/
inductive Cycle where
  | weekly | weeklyOptional
  deriving DecidableEq, Repr

/-- Source: Diretiva 3/2026 [corpo] art. 8 n.ºs 4, 5 (vigor 1900-01-01). Without a choice by the client by the date the
new periods take effect, access tariffs are billed on the weekly cycle. -/
def billedCycle (choice : Option Cycle) : Cycle := choice.getD .weekly

/-- Source: Diretiva 3/2026 [corpo] art. 8 n.º 6 (vigor 1900-01-01). After automatic application of the weekly cycle,
MAT/AT/MT clients may change cycle within 60 days, without the 12-month minimum stay of RRC art. 54 n.º 5. Returns
whether the change is allowed and whether the minimum stay applies. -/
def cycleChange (autoApplied request : Date) (monthsOnCycle : Nat) : Bool × Bool :=
  if request ≤ autoApplied.addDays 60 then (true, false) else (decide (monthsOnCycle ≥ 12), true)

/-- Reporting frequency. -/
inductive Periodicity where
  | monthly | quarterly | none
  deriving DecidableEq, Repr

/-- Source: Diretiva 3/2026 [corpo] art. 9 n.ºs 1, 3, 4 (vigor 1900-01-01). DSOs report monthly until 2027-12-31, then
quarterly from January 2028 until implementation is complete (same for the communication plan). -/
def reportPeriodicity (d : Date) (implementationComplete : Bool) : Periodicity :=
  if d ≤ (⟨2027, 12, 31⟩ : Date) then .monthly
  else if implementationComplete then .none else .quarterly

/-- Source: Diretiva 3/2026 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Reporting starts within 45 days of ERSE's approval. -/
def reportingStartBy (approval : Date) : Date := approval.addDays 45

/-- Source: Diretiva 3/2026 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Retailers report multi-year contracts by 2026-12-31. -/
def retailerReportDeadline : Date := ⟨2026, 12, 31⟩

/-- No day after the monthly regime and before completion lacks a reporting duty. -/
theorem reporting_no_gap (d : Date) :
    reportPeriodicity d false ≠ .none := by
  unfold reportPeriodicity; split <;> simp

/-- Source: Diretiva 3/2026 [corpo] art. 10 n.º 3 (vigor 1900-01-01). In market offers, the change of periods does not let
the retailer make other unilateral contract changes, unless an express clause allows it. -/
def unilateralChangeAllowed (expressClause : Bool) : Bool := expressClause

/-- Source: Diretiva 3/2026 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Last day of the 30-day term from entry into force. -/
def contractTermEnd : Date := directiveInForce.addDays 30

/-- Source: Diretiva 3/2026 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Contracts concluded or renewed after the term must
state the billing rules under the new periods. -/
def mustStateBillingRules (concluded : Date) : Bool := decide (contractTermEnd < concluded)

theorem contractTermEnd_value : contractTermEnd = ⟨2026, 9, 19⟩ := by decide +kernel

/-! ## Lei 127/1999 art. 13 -/

/-- Source: Lei 127/1999 [corpo] art. 13 (vigor 1900-01-01). The Government regulates the law within 120 days (trigger
not stated in the article: a parameter). -/
def regulationDeadline (trigger : Date) : Date := trigger.addDays 120

end Law.Acts.Varios.P2011
