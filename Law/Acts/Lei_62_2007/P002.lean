import Law.Common

/-!
# Lei 62/2007 (RJIES) — batch 002: arts. 183, 184, 185 (transitional provisions)

Articles formalized: 183 (adequacy deadline), 184 (entry into force; start of the new governing bodies),
185 (evaluation five years after entry into force).

Modelling choices and readings:
* Publication date of the law: 2007-09-10 (header of the DRE text). "30 dias após a sua publicação" is counted as
  publication date + 30 calendar days (`Date.addDays`).
* Months are added keeping the day of the month, clamped to the last day of the target month (the statute does not
  say how to count "18 meses"). Years likewise.
* Art. 183 n.º 1: "o início do ano lectivo subsequente ao termo do prazo" needs the calendar of school years, which is
  not in the text: it is the parameter `nextSchoolYearStart : Date → Date` (start of the first school year beginning
  after the given date). "até ao início" is read as inclusive: adequacy done on the start date itself is in time.
  The consequence ("sob pena de revogação") is the Boolean `authorisationRevocable`; the text makes it a penalty, not an
  automatic effect, so we say "may be revoked", not "is revoked".
* Art. 183 n.º 2: for polytechnic institutions the 18 months of n.º 1 start on the entry into force of the
  decree-law on the "título de especialista" (input date). Whether an institution is polytechnic is an input.
* Art. 183 n.º 3: private institutions and their founding entities: 18 months from the entry into force of the law,
  with no school-year extension; the n.º 2 shift is not applied (it speaks of "o número anterior", i.e. n.º 1 only).
  The penalty is revocation of the public-interest recognition and of the authorisation of the study cycles.
* Art. 184 n.º 1: the law is in force 30 days after publication, except for what depends on approval of the new
  statutes and the new bodies operating. Those dependent provisions are in force only once both facts hold (Booleans /
  dates as inputs) and the general date has passed.
* Art. 184 n.º 2: the new bodies start (a) when the new reitor/presidente takes office, or (b) within five working
  days of the conclusion of the constitution and taking office of the conselho geral, but (b) only if there is no
  declaration of resignation by the reitor/presidente when he is covered by art. 174 n.º 3. Working days come from a
  parameter calendar `isWorkingDay`. "no prazo de" is a window starting at the conclusion date and ending on the fifth
  working day after it.
* Art. 185: evaluation date = entry into force (general, 30 days after publication) plus five years.

Findings: none.
Left out: the content of arts. 47, 49, 174 (other batches); the evaluation procedure itself.
-/

namespace Law.Acts.Lei_62_2007.P002

open Law

/-- Add `k` months to a date keeping the day, clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years to a date (29 February clamps to 28 February in non-leap years). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Publication date of Lei 62/2007 (Diário da República n.º 174/2007, Série I). -/
def publication : Date := ⟨2007, 9, 10⟩

/-- Source: Lei 62/2007 [corpo] art. 184 n.º 1 (vigor 1900-01-01). General entry into force: 30 days after publication. -/
def entryIntoForce (pub : Date) : Date := Date.addDays pub 30

/-- Source: Lei 62/2007 [corpo] art. 184 n.º 1 (vigor 1900-01-01). A provision is in force on `today`: the general
provisions after 30 days from publication; those depending on the new statutes and new bodies only once both have
happened as well. -/
def inForce (pub today : Date) (dependsOnNewStatutes statutesApproved bodiesOperating : Bool) : Prop :=
  entryIntoForce pub ≤ today ∧ (dependsOnNewStatutes = true → statutesApproved = true ∧ bodiesOperating = true)

instance (p t : Date) (a b c : Bool) : Decidable (inForce p t a b c) := by unfold inForce; infer_instance

/-- Next working day strictly after `d` (bounded search; falls back to the next calendar day). -/
def nextWorkingDay (isWorkingDay : Date → Bool) (d : Date) : Nat → Date
  | 0 => Date.addDays d 1
  | f + 1 =>
    let n := Date.addDays d 1
    if isWorkingDay n then n else nextWorkingDay isWorkingDay n f

/-- The date `n` working days after `d`. -/
def addWorkingDays (isWorkingDay : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addWorkingDays isWorkingDay (nextWorkingDay isWorkingDay d 400) n

/-- Source: Lei 62/2007 [corpo] art. 184 n.º 2 b) (vigor 1900-01-01). Option (b) is open only if the reitor/presidente
is not (covered by art. 174 n.º 3 and having declared resignation). -/
def optionBAvailable (coveredBy174n3 resigned : Bool) : Prop :=
  coveredBy174n3 = true → resigned = false

instance (a b : Bool) : Decidable (optionBAvailable a b) := by unfold optionBAvailable; infer_instance

/-- Source: Lei 62/2007 [corpo] art. 184 n.º 2 (vigor 1900-01-01). The new system of bodies starts operating on `start`
iff (a) `start` is the date the new reitor/presidente takes office, or (b) option (b) is available and `start` lies
between the conclusion of the conselho geral's constitution and the fifth working day after it. -/
def bodiesStartValid (isWorkingDay : Date → Bool) (start : Date) (reitorTakesOffice : Option Date)
    (conselhoGeralDone : Date) (coveredBy174n3 resigned : Bool) : Prop :=
  reitorTakesOffice = some start ∨
  (optionBAvailable coveredBy174n3 resigned ∧ conselhoGeralDone ≤ start ∧
    start ≤ addWorkingDays isWorkingDay conselhoGeralDone 5)

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 1 (vigor 1900-01-01). Start of the 18-month clock: entry into force of the
law, or, for polytechnic institutions (n.º 2), entry into force of the decree-law on the "título de especialista". -/
def clockStart (isPolytechnic : Bool) (lawInForce especialistaDecreeInForce : Date) : Date :=
  if isPolytechnic then especialistaDecreeInForce else lawInForce

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 1 e n.º 2 (vigor 1900-01-01). Deadline for adequacy to arts. 47 and 49: the
start of the school year after the end of the 18 months. -/
def deadlineN1 (nextSchoolYearStart : Date → Date) (isPolytechnic : Bool)
    (lawInForce especialistaDecreeInForce : Date) : Date :=
  nextSchoolYearStart (addMonths (clockStart isPolytechnic lawInForce especialistaDecreeInForce) 18)

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 1 (vigor 1900-01-01). Adequacy to arts. 47 and 49 done on `done` (none = never)
is in time; if not, the authorisation of the study cycles may be revoked. -/
def adequacyInTimeN1 (nextSchoolYearStart : Date → Date) (isPolytechnic : Bool)
    (lawInForce especialistaDecreeInForce : Date) (done : Option Date) : Prop :=
  ∃ d, done = some d ∧ d ≤ deadlineN1 nextSchoolYearStart isPolytechnic lawInForce especialistaDecreeInForce

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 1 (vigor 1900-01-01). Revocation of the authorisation of the study cycles
is available exactly when adequacy was not in time. -/
def authorisationRevocable (nextSchoolYearStart : Date → Date) (isPolytechnic : Bool)
    (lawInForce especialistaDecreeInForce : Date) (done : Option Date) : Prop :=
  ¬ adequacyInTimeN1 nextSchoolYearStart isPolytechnic lawInForce especialistaDecreeInForce done

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 3 (vigor 1900-01-01). Deadline for private institutions and their founding
entities to adapt to the law: 18 months from entry into force. -/
def deadlineN3 (lawInForce : Date) : Date := addMonths lawInForce 18

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 3 (vigor 1900-01-01). Private-institution adaptation (done on `done`) in time. -/
def adaptationInTimeN3 (lawInForce : Date) (done : Option Date) : Prop :=
  ∃ d, done = some d ∧ d ≤ deadlineN3 lawInForce

/-- Source: Lei 62/2007 [corpo] art. 183 n.º 3 (vigor 1900-01-01). If a private institution or its founding entity is late,
the public-interest recognition and the authorisation of the study cycles may be revoked. -/
def recognitionAndAuthorisationRevocable (lawInForce : Date) (done : Option Date) : Prop :=
  ¬ adaptationInTimeN3 lawInForce done

/-- Source: Lei 62/2007 [corpo] art. 185 (vigor 1900-01-01). Date of the evaluation of the law's application: five years
after entry into force. -/
def evaluationDate (pub : Date) : Date := addYears (entryIntoForce pub) 5

-- Concrete dates.
example : entryIntoForce publication = ⟨2007, 10, 10⟩ := by decide +kernel
example : deadlineN3 (entryIntoForce publication) = ⟨2009, 4, 10⟩ := by decide
example : evaluationDate publication = ⟨2012, 10, 10⟩ := by decide

instance (n : Date → Date) (p : Bool) (a b : Date) (d : Option Date) :
    Decidable (adequacyInTimeN1 n p a b d) := by
  unfold adequacyInTimeN1; cases d <;> simp <;> infer_instance

/-- A private institution's n.º 3 deadline (18 months from entry into force) always falls before its n.º 1 deadline
(school-year start after the same 18 months), provided "subsequente" means strictly later. So a private,
non-polytechnic institution that meets n.º 1 only at the last moment is already late under n.º 3. -/
theorem n3_before_n1 (s : Date → Date) (hs : ∀ d, d < s d) (a b : Date) :
    deadlineN3 a < deadlineN1 s false a b := by
  simp [deadlineN3, deadlineN1, clockStart, hs]

/-- The evaluation date is five years after the entry into force, never before it (checked for the actual publication). -/
theorem evaluation_after_entry : entryIntoForce publication < evaluationDate publication := by decide +kernel

/-- A start date after the fifth working day and different from the reitor's taking of office is not a valid start of the bodies (option (b) closes at the fifth working day). -/
theorem bodies_after_window_invalid (w : Date → Bool) (start r : Date) (cg : Date) (c x : Bool)
    (h : addWorkingDays w cg 5 < start) (hr : r ≠ start) :
    ¬ bodiesStartValid w start (some r) cg c x := by
  intro h'
  rcases h' with h1 | ⟨_, _, h3⟩
  · exact hr (Option.some.inj h1)
  · exact absurd h3 (Nat.not_le.mpr h)

end Law.Acts.Lei_62_2007.P002
