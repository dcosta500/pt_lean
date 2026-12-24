import Law.Common
import Law.Prazos.Auxiliares
import Law.Armas.Lei5_2006

/-!
# Portaria 43/2018 — Regulation of firearms training entities, courses and aptitude exams, batch 007

## Articles formalized (all [anexo])
4 (application for accreditation; personal requirements; 30-day duty on changes of holders/trainers),
5 (instruction of the application; alvará valid 5 years), 7 (approval of course contents within 30 days),
9 (trainer accreditation: 5 years, via alvará holder, CCP), 10 (suspension grounds, suspension ≤ 1 year, then
cancellation), 11 (candidate starts the course within 90 days), 12 (ficha técnica ≥ 2 working days before;
report ≤ 5 working days after), 13 (≤ 7 h/day, sessions ≤ 2 h, breaks ≥ 10 min), 14 (exam dates by 15 January;
venue rule, < 20 candidates, armeiro at DN/PSP), 15 (declaration valid 5 years, full attendance, registration
30 days before, apt = theory + practice, guia 90 days), 16 (14-hour course, area minima), 18 (B1 practical test
15/15/30/40, 75 %), 19 (C/D 7-hour course, optional 4-hour hunting area), 20 (C/D + hunting theory: two
20-question tests, 75 % each, hunting first), 21 (C/D practical test, 75 %, ICNF payment reference 30 days),
22 (armeiro course minima by alvará type 1–5), 23 (armeiro theory, 75 %), 24 (armeiro practical 40/20/30/10,
80 %), 25 (update course 8 h / 4 h by licence), 26 (weapons: acquisition, no transfer, delivery on suspension,
vault grade 3, safe if ≤ 25 weapons with measures a–d), 27 (provisional alvará 6 months; partnerships only for
the legal and complementary areas).

Outside the batch, read from the DB in this session and defined locally: art. 17 (B1 theory test: 10 safety
questions at 1,5 values, 10 technical at 0,5, apt ≥ 10 values), used only for a comparison theorem.

## Modelling choices and readings
* Licence types reuse `Law.Armas.Lic`. Dates use `Law.Date`; "N anos" are calendar anniversaries
  (`addYears`), "N dias" are calendar days, "válido por N dias" = valid up to and including day issue + N.
* Working days (art. 12) = Monday–Friday minus a holiday predicate (input). "Antecedência mínima
  de dois dias úteis" = at least two working days in [submission, start); "no prazo máximo de
  cinco dias úteis" after the end: the period ends on the fifth working day after it.
* Judgment facts ("adequados", "razões justificadas", "manifesto ou reiterado desrespeito", "razões
  fundamentadas") are Bool inputs. Suspension/cancellation are discretionary ("pode"): the model says when they
  are *permitted*, not that they happen.
* Practical tests (arts. 18, 21, 24): each component is scored in integer percentage points up to its weight;
  the threshold is on the sum. The theorems are linear bounds that also hold for fractional scores.
* Art. 15 n.º 3: the 30-day deadline is applied to the request (`registrationOk`) and, alternatively, to the
  date the registration becomes effective by payment (`registrationOkEffective`); `registration_readings_differ`.
* Art. 13: "carga horária" = sum of session times, breaks excluded; a session longer than 2 h is forbidden and
  consecutive sessions must be separated by ≥ 10 minutes.
* Art. 27 n.º 2 does not say what happens when the 6 months pass without regularisation; we report the
  provisional alvará as lapsed (`ProvStatus.lapsed`).

## Notes (not findings)
* Art. 11 n.º 3 "O candidato autorizado nos termos do artigo anterior": the authorisation is in n.º 2 of the
  same article (art. 10 is about suspension). Drafting slip; we apply the 90 days from the n.º 2 authorisation.
* Art. 22 c) covers alvará type 1, but c) ii) sets minima only for types 2, 4 and 5: type 1 has no minimum for
  "procedimentos de segurança de guarda e porte" (`armeiro_type1_no_custody_minimum`); art. 22 also has no
  overall minimum duration, unlike arts. 16 and 19.
* Area minima add up exactly to the course minimum in arts. 16 (14 h), 19 (7 h) and 25 (8 h / 4 h); in art. 25
  the area hours are fixed ("carga horária de"), so the "duração mínima" total is in fact exact
  (`update_course_total_exact`).
* Weighting: in the B1 / C-D practical test a candidate needs ≥ 15 of the 40 shooting points
  (`b1_shooting_needed`); in the armeiro test shooting can be failed entirely (`armeiro_shooting_dispensable`)
  but recognition needs ≥ 20 of 40 (`armeiro_recognition_needed`). B1 theory (art. 17) passes with 7 of 20
  answers and no technical answer (`b1_theory_passes_without_technical`), while C/D theory needs 15 of 20 in each
  component. Policy choices, not inconsistencies.
* Art. 14 n.º 1 lets dates be published as late as 15 January, but art. 15 n.º 3 closes registration 30 days
  before the exam: an exam before 14 February announced on 15 January cannot be registered for
  (`late_publication_blocks_early_exam`). PSP can publish earlier, so not a finding.
* Art. 10 n.º 2 h) refers to the communications of art. 6 n.º 3 (accidents; trainees showing signs of
  disturbance, drunkenness or drug use) — checked against the DB; consistent.

## Findings
None.

## Left out
Content of the RJAM requirements (art. 14 RJAM), Portaria 933/2006 security rules, art. 77 RJAM insurance,
EN norms (taken as Bool facts), art. 32 Lei 5/2006 interim custody; the Despachos of the Director Nacional.
-/

namespace Law.Acts.Portaria_43_2018.P007

open Law
open Law.Prazos (dentroDeUteis)
open Law.Armas (Lic)

/-! ## Calendar helpers -/

def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `t` lies within `n` calendar days after `start` (inclusive). -/
def withinDays (start t : Date) (n : Nat) : Bool := start.toDays ≤ t.toDays && t.toDays ≤ start.toDays + n

/-- Working day on a day number (`Date.toDays` scale): Monday–Friday and not a holiday. -/
def isWD (hol : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !hol n

/-- Working days in the half-open day interval `[a, b)`. -/
def wdIn (hol : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => isWD hol (a + i))).length

theorem wdIn_le (hol : Nat → Bool) (a b : Nat) : wdIn hol a b ≤ b - a := by
  unfold wdIn
  have := List.length_filter_le (fun i => isWD hol (a + i)) (List.range (b - a))
  simpa using this

/-! ## Art. 4 — accreditation application, personal requirements, changes -/

/-- A person named in the application (requerente, formadores, sócios, gerentes, top-5 shareholders,
administradores, direção). -/
structure Person where
  rjam14_1a : Bool
  rjam14_1c : Bool
  rjam14_2 : Bool
  rjam14_3 : Bool
  inFiscalizadora : Bool
  deriving Repr

/-- Source: Portaria 43/2018 [anexo] art. 4 n.º 3 (vigor 2018-02-07). RJAM art. 14 n.º 1 a), c), n.ºs 2, 3 and
no activity in an entidade fiscalizadora "independentemente do vínculo". -/
def personEligible (p : Person) : Bool :=
  p.rjam14_1a && p.rjam14_1c && p.rjam14_2 && p.rjam14_3 && !p.inFiscalizadora

/-- Source: Portaria 43/2018 [anexo] art. 4 n.º 1-2 (vigor 2018-02-07). Application admissible: own model,
addressed to the Diretor Nacional, identification data complete, pacto social/estatutos attached, and every
named person eligible (n.º 3). -/
def applicationAdmissible (ownModel toDirector dataComplete statutesAttached : Bool)
    (people : List Person) : Bool :=
  ownModel && toDirector && dataComplete && statutesAttached && people.all personEligible

/-- Source: Portaria 43/2018 [anexo] art. 4 n.º 4 (vigor 2018-02-07). After a change of capital holders,
managers or accredited trainers, activity may continue only if the change is communicated within 30 days and the
newcomers show, in the same period, that they meet n.º 3. `none` = never done. -/
def mayContinueAfterChange (change : Date) (communicated demonstrated : Option Date)
    (newcomers : List Person) : Bool :=
  match communicated, demonstrated with
  | some c, some d => withinDays change c 30 && withinDays change d 30 && newcomers.all personEligible
  | _, _ => false

/-! ## Art. 5 — instruction; alvará -/

/-- Source: Portaria 43/2018 [anexo] art. 5 n.º 1 a)-d) (vigor 1900-01-01). Instruction complete: adequate
premises and means, safe custody of arms (Portaria 933/2006), civil-liability insurance (RJAM art. 77 n.ºs 1-2),
coordinator and adequate trainers. -/
def instructionComplete (premises custody insurance coordinatorAndTrainers : Bool) : Bool :=
  premises && custody && insurance && coordinatorAndTrainers

/-- Source: Portaria 43/2018 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The alvará is valid for 5 years. -/
def alvaraValid (issued today : Date) : Bool := issued ≤ today && today < addYears issued 5

/-! ## Art. 7 — course contents -/

/-- Source: Portaria 43/2018 [anexo] art. 7 n.º 1 (vigor 1900-01-01). PSP must approve contents within 30 days of
submission; n.º 2: approved contents are updated and sent for an opinion (no deadline). -/
def approvalInTime (submitted decided : Date) : Bool := withinDays submitted decided 30

/-! ## Art. 9 — trainers -/

/-- Source: Portaria 43/2018 [anexo] art. 9 n.º 3-5 (vigor 1900-01-01). Accreditation is requested through an
alvará holder, rests on the curricular analysis (judgment input) and requires the IEFP pedagogical certificate. -/
def trainerAccreditable (viaAlvaraHolder curricularOk hasCCP : Bool) : Bool :=
  viaAlvaraHolder && curricularOk && hasCCP

/-- Source: Portaria 43/2018 [anexo] art. 9 n.º 1-2 (vigor 1900-01-01). Only accredited trainers teach; the
accreditation lasts five years. -/
def mayTeach (accreditedOn : Option Date) (today : Date) : Bool :=
  match accreditedOn with
  | some a => a ≤ today && today < addYears a 5
  | none => false

/-! ## Art. 10 — suspension and cancellation -/

inductive Ground
  | ineligibleStaff | ineligibleCorporate | trainersMissing | rangeSafety | normsViolated
  | publicOrder | armsLost | missingCommunications
  deriving DecidableEq, Repr

structure EntityFacts where
  staff : List Person          -- natural persons kept in service
  corporate : List Person      -- sócios, gerentes, top-5 shareholders, administradores
  trainersForAllAreas : Bool
  manifestOrRepeatedRangeBreach : Bool
  violatesPortariaOrRJAM : Bool
  publicOrderReasons : Bool
  theftLossOrConductBreach : Bool
  art6n3CommunicationsMissing : Bool

/-- Source: Portaria 43/2018 [anexo] art. 10 n.º 2 a)-h) (vigor 1900-01-01). The non-compliance situations. -/
def grounds (f : EntityFacts) : List Ground :=
  (if f.staff.all personEligible then [] else [.ineligibleStaff]) ++
  (if f.corporate.all personEligible then [] else [.ineligibleCorporate]) ++
  (if f.trainersForAllAreas then [] else [.trainersMissing]) ++
  (if f.manifestOrRepeatedRangeBreach then [.rangeSafety] else []) ++
  (if f.violatesPortariaOrRJAM then [.normsViolated] else []) ++
  (if f.publicOrderReasons then [.publicOrder] else []) ++
  (if f.theftLossOrConductBreach then [.armsLost] else []) ++
  (if f.art6n3CommunicationsMissing then [.missingCommunications] else [])

/-- Source: Portaria 43/2018 [anexo] art. 10 n.º 1, 3 (vigor 1900-01-01). A reasoned suspension is permitted
only on a ground of n.º 2 and for at most one year. -/
def suspensionPermitted (f : EntityFacts) (reasoned : Bool) (start stop : Date) : Bool :=
  !(grounds f).isEmpty && reasoned && start ≤ stop && stop ≤ addYears start 1

/-- Source: Portaria 43/2018 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Cancellation may follow once the
suspension period has ended without the irregularities being remedied. -/
def cancellationPermitted (suspensionEnd today : Date) (remedied : Bool) : Bool :=
  suspensionEnd ≤ today && !remedied

theorem suspension_needs_ground (f : EntityFacts) (r : Bool) (s e : Date)
    (h : suspensionPermitted f r s e = true) : grounds f ≠ [] := by
  unfold suspensionPermitted at h
  intro h'; simp [h'] at h

/-! ## Art. 11 — candidates -/

/-- Source: Portaria 43/2018 [anexo] art. 11 n.º 2-3 (vigor 1900-01-01). The file goes to PSP for authorisation;
the authorised candidate must start the course at an accredited entity within 90 days. -/
def courseStartInTime (authorised start : Date) (entityAccredited : Bool) : Bool :=
  entityAccredited && withinDays authorised start 90

/-! ## Art. 12 — ficha técnica -/

structure Ficha where
  course : Bool
  dates : Bool
  place : Bool
  coordinator : Bool
  trainers : Bool
  trainees : Bool
  schedule : Bool
  firearms : Bool

/-- Source: Portaria 43/2018 [anexo] art. 12 n.º 1 a)-h) (vigor 1900-01-01). Ficha complete and sent at least two
working days before the course starts. -/
def fichaOk (hol : Nat → Bool) (f : Ficha) (sent start : Date) : Bool :=
  f.course && f.dates && f.place && f.coordinator && f.trainers && f.trainees && f.schedule && f.firearms &&
  2 ≤ wdIn hol sent.toDays start.toDays

/-- Source: Portaria 43/2018 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Changes and attendance communicated at
most five working days after the end of the course. -/
def reportInTime (hol : Nat → Bool) (endD sent : Date) : Bool :=
  endD.toDays ≤ sent.toDays && dentroDeUteis (isWD hol) endD.toDays 5 sent.toDays

/-- Course ended on Friday, 9 January 2026: the last day is Friday the 16th, and Saturday is late.
-/
example : [16, 17].map (fun d => reportInTime (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) =
    [true, false] := by decide +kernel

/-- Two working days of notice always mean at least two calendar days. -/
theorem ficha_two_calendar_days (hol : Nat → Bool) (f : Ficha) (s t : Date)
    (h : fichaOk hol f s t = true) : s.toDays + 2 ≤ t.toDays := by
  unfold fichaOk at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have := wdIn_le hol s.toDays t.toDays
  omega

/-- Monday 14 Dec 2026 is in time for a Wednesday start; Tuesday is not. -/
example : wdIn (fun _ => false) (Date.toDays ⟨2026, 12, 14⟩) (Date.toDays ⟨2026, 12, 16⟩) = 2 ∧
    wdIn (fun _ => false) (Date.toDays ⟨2026, 12, 15⟩) (Date.toDays ⟨2026, 12, 16⟩) = 1 := by decide

/-! ## Art. 13 — daily timetable -/

/-- A training day: (session minutes, break minutes after it), in order. -/
abbrev Day := List (Nat × Nat)

/-- Source: Portaria 43/2018 [anexo] art. 13 (vigor 1900-01-01). At most 7 hours a day, no session over two
consecutive hours, at least 10 minutes between sessions. -/
def dayOk (d : Day) : Bool :=
  (d.map Prod.fst).sum ≤ 7 * 60 && d.all (fun s => s.1 ≤ 120) && d.dropLast.all (fun s => 10 ≤ s.2)

theorem sum_le_120 (d : Day) (h : d.all (fun s => s.1 ≤ 120) = true) :
    (d.map Prod.fst).sum ≤ 120 * d.length := by
  induction d with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

/-- A full 7-hour day needs at least four sessions (hence at least three breaks). -/
theorem full_day_four_sessions (d : Day) (h : dayOk d = true) (hf : (d.map Prod.fst).sum = 420) :
    4 ≤ d.length := by
  unfold dayOk at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_le_120 d h.1.2
  omega

/-! ## Art. 14 — exam scheduling and venue -/

/-- Source: Portaria 43/2018 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The year's exam dates are published by
15 January. -/
def datesPublishedInTime (year : Nat) (published : Date) : Bool := published ≤ ⟨year, 1, 15⟩

inductive Venue | dnPSP | districtPreferred | anyAdequate
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2018 [anexo] art. 14 n.º 2-3 (vigor 1900-01-01). Armeiro exams at DN/PSP; otherwise PSP or
other adequate premises, preferably in the candidates' districts unless there are fewer than 20 candidates. -/
def venue (armeiro : Bool) (candidates : Nat) : Venue :=
  if armeiro then .dnPSP else if candidates < 20 then .anyAdequate else .districtPreferred

/-! ## Art. 15 — aptitude exam -/

/-- Source: Portaria 43/2018 [anexo] art. 15 n.º 1-2 (vigor 1900-01-01). The attendance declaration is issued
only for full attendance. -/
def declarationIssuable (attendedHours courseHours : Nat) : Bool := courseHours ≤ attendedHours

/-- Source: Portaria 43/2018 [anexo] art. 15 n.º 1, 3 (vigor 1900-01-01). Registration: declaration valid (5 years),
requested at least 30 days before the exam, fee paid (main reading: deadline on the request). -/
def registrationOk (declIssued request : Date) (paid : Option Date) (exam : Date) : Bool :=
  request < addYears declIssued 5 && request.toDays + 30 ≤ exam.toDays &&
  match paid with
  | some p => p.toDays ≤ exam.toDays
  | none => false

/-- Source: Portaria 43/2018 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Alternative reading: registration "só se
considera efetuada após o pagamento", so the 30-day deadline applies to the payment date. -/
def registrationOkEffective (declIssued request : Date) (paid : Option Date) (exam : Date) : Bool :=
  request < addYears declIssued 5 &&
  match paid with
  | some p => request.toDays ≤ p.toDays && p.toDays + 30 ≤ exam.toDays
  | none => false

theorem registration_readings_differ :
    registrationOk ⟨2026, 1, 1⟩ ⟨2026, 5, 1⟩ (some ⟨2026, 5, 25⟩) ⟨2026, 6, 10⟩ = true ∧
    registrationOkEffective ⟨2026, 1, 1⟩ ⟨2026, 5, 1⟩ (some ⟨2026, 5, 25⟩) ⟨2026, 6, 10⟩ = false := by
  decide

/-- Even if dates are published on the last allowed day, an exam before 14 February cannot be registered for. -/
theorem late_publication_blocks_early_exam :
    datesPublishedInTime 2027 ⟨2027, 1, 15⟩ = true ∧
    ∀ req : Date, Date.toDays ⟨2027, 1, 15⟩ ≤ req.toDays →
      ∀ d p, registrationOk d req p ⟨2027, 2, 10⟩ = false := by
  refine ⟨by decide, ?_⟩
  intro req h d p
  have e1 : Date.toDays ⟨2027, 1, 15⟩ = 740301 := by decide
  have e2 : Date.toDays ⟨2027, 2, 10⟩ = 740327 := by decide
  unfold registrationOk
  rw [e2]; rw [e1] at h
  have : ¬ (req.toDays + 30 ≤ 740327) := by omega
  simp [this]

/-- Source: Portaria 43/2018 [anexo] art. 15 n.º 5, 8 (vigor 1900-01-01). Practical test only after "Apto" in theory;
apt in the exam = apt in both. -/
def examApto (theory : Bool) (practical : Option Bool) : Bool :=
  theory && practical == some true

/-- Source: Portaria 43/2018 [anexo] art. 15 n.º 7 (vigor 1900-01-01). The guia provisória is valid for 90 days. -/
def guiaValid (issued today : Date) : Bool := withinDays issued today 90

/-! ## Arts. 16, 19, 25 — curricula -/

/-- Source: Portaria 43/2018 [anexo] art. 16 (vigor 1900-01-01). Minimum hours: legal 5, shooting theory 2,
handling 3, shooting practice 2 (per trainee), complementary 2; course ≥ 14 hours. -/
def mins16 : List Nat := [5, 2, 3, 2, 2]
def course16Ok (hours : List Nat) : Bool :=
  hours.length = 5 && (List.zip hours mins16).all (fun p => p.2 ≤ p.1) && 14 ≤ hours.sum

/-- Source: Portaria 43/2018 [anexo] art. 19 n.º 1-2 (vigor 1900-01-01). C/D course: legal 2, shooting theory 2,
handling 1, shooting practice 1, complementary 1; ≥ 7 hours; optional hunting area of ≥ 4 hours. -/
def mins19 : List Nat := [2, 2, 1, 1, 1]
def course19Ok (hours : List Nat) (hunting : Option Nat) : Bool :=
  hours.length = 5 && (List.zip hours mins19).all (fun p => p.2 ≤ p.1) && 7 ≤ hours.sum &&
  match hunting with
  | some h => 4 ≤ h
  | none => true

/-- The area minima exactly add up to the stated course minimum, so the total minimum adds nothing. -/
theorem minima_add_up : mins16.sum = 14 ∧ mins19.sum = 7 := by decide

/-- 14 hours at ≤ 7 hours a day (art. 13) take at least two days. -/
theorem course16_two_days (days : Nat) (h : 14 * 60 ≤ days * (7 * 60)) : 2 ≤ days := by omega

/-- Source: Portaria 43/2018 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Update course: (legal, handling/custody,
shooting) hours and stated minimum total, by licence; B, B1, Especial 3/2/3 (≥ 8), C and D 1/1/2 (≥ 4). -/
def updateCourse : Lic → Option ((Nat × Nat × Nat) × Nat)
  | .B | .B1 | .Esp => some ((3, 2, 3), 8)
  | .C | .D => some ((1, 1, 2), 4)
  | _ => none

theorem update_course_total_exact (l : Lic) (a b c t : Nat)
    (h : updateCourse l = some ((a, b, c), t)) : a + b + c = t := by
  cases l <;> simp [updateCourse] at h <;> omega

inductive WeaponSource | own | entityWeaponSameClass
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2018 [anexo] art. 25 n.º 2 (vigor 1900-01-01). The trainee shoots with his own weapon,
unless reasoned grounds prevent it, in which case the entity provides one of the same class and type. -/
def updateWeapon (reasonedImpediment : Bool) : WeaponSource :=
  if reasonedImpediment then .entityWeaponSameClass else .own

/-! ## Arts. 17, 18, 20, 21, 23, 24 — tests -/

/-- Points obtained in the four practical components, in percentage points of the whole test. -/
structure Practical where
  recog : Nat
  handling : Nat
  safety : Nat
  shooting : Nat

structure Weights where
  recog : Nat
  handling : Nat
  safety : Nat
  shooting : Nat

def practicalApto (w : Weights) (threshold : Nat) (s : Practical) : Bool :=
  s.recog ≤ w.recog && s.handling ≤ w.handling && s.safety ≤ w.safety && s.shooting ≤ w.shooting &&
  threshold ≤ s.recog + s.handling + s.safety + s.shooting

/-- Source: Portaria 43/2018 [anexo] art. 18 n.º 2-3 (vigor 1900-01-01). B1 practical: 15/15/30/40 %, apt ≥ 75 %. -/
def b1Practical (s : Practical) : Bool := practicalApto ⟨15, 15, 30, 40⟩ 75 s

/-- Source: Portaria 43/2018 [anexo] art. 21 n.º 2-3 (vigor 1900-01-01). C/D + hunting practical: 15/15/30/40 %,
apt ≥ 75 %. -/
def cdPractical (s : Practical) : Bool := practicalApto ⟨15, 15, 30, 40⟩ 75 s

/-- Source: Portaria 43/2018 [anexo] art. 21 n.º 4 (vigor 1900-01-01). The ICNF payment reference for the carta de
caçador is handed to apt candidates and is valid for 30 days. -/
def icnfReferenceValid (practicalApt : Bool) (handed today : Date) : Bool :=
  practicalApt && withinDays handed today 30

/-- Source: Portaria 43/2018 [anexo] art. 24 n.º 2-3 (vigor 1900-01-01). Armeiro practical: 40/20/30/10 %,
apt ≥ 80 %. -/
def armeiroPractical (s : Practical) : Bool := practicalApto ⟨40, 20, 30, 10⟩ 80 s

theorem weights_sum_100 :
    15 + 15 + 30 + 40 = 100 ∧ 40 + 20 + 30 + 10 = 100 := by decide

theorem b1_shooting_needed (s : Practical) (h : b1Practical s = true) : 15 ≤ s.shooting := by
  simp [b1Practical, practicalApto] at h; omega

theorem armeiro_shooting_dispensable : armeiroPractical ⟨40, 20, 30, 0⟩ = true := by decide

theorem armeiro_recognition_needed (s : Practical) (h : armeiroPractical s = true) : 20 ≤ s.recog := by
  simp [armeiroPractical, practicalApto] at h; omega

/-- Source: Portaria 43/2018 [anexo] art. 17 n.º 2-3 (vigor 1900-01-01). B1 theory (outside the batch, for
comparison): 10 safety questions at 1,5 values and 10 technical at 0,5; apt ≥ 10 of 20 values. Scores in
half-values. -/
def b1TheoryApto (safetyRight techRight : Nat) : Bool :=
  safetyRight ≤ 10 && techRight ≤ 10 && 20 ≤ 3 * safetyRight + techRight

/-- 75 % of a 20-question, 1-value-per-answer test. -/
def pass75of20 (right : Nat) : Bool := right ≤ 20 && 3 * 20 ≤ 4 * right

/-- Source: Portaria 43/2018 [anexo] art. 20 n.º 2-4 (vigor 1900-01-01). C/D + carta de caçador theory: the hunting
test (ICNF) first; the PSP technical-civic test only after passing it; apt with ≥ 75 % in each. `tech = none`
means not taken. -/
def cdTheoryApto (huntRight : Nat) (techRight : Option Nat) : Bool :=
  pass75of20 huntRight &&
  match techRight with
  | some t => pass75of20 t
  | none => false

/-- Source: Portaria 43/2018 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Admission to the technical-civic test. -/
def mayTakeTechTest (huntRight : Nat) : Bool := pass75of20 huntRight

/-- Source: Portaria 43/2018 [anexo] art. 23 n.º 2-3 (vigor 1900-01-01). Armeiro theory: 20 questions, 1 value
each, apt ≥ 75 %. -/
def armeiroTheoryApto (right : Nat) : Bool := pass75of20 right

theorem pass75_iff (r : Nat) : pass75of20 r = true ↔ 15 ≤ r ∧ r ≤ 20 := by
  simp [pass75of20]; omega

theorem b1_theory_passes_without_technical : b1TheoryApto 7 0 = true ∧ cdTheoryApto 15 (some 14) = false := by
  decide

/-! ## Art. 22 — armeiro curriculum -/

inductive AlvaraType | t1 | t2 | t3 | t4 | t5
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2018 [anexo] art. 22 a)-c) (vigor 1900-01-01). Minimum hours per alvará type:
(legal 9 + 4, shooting theory, assembly/cleaning, custody and carriage); `none` = no minimum stated. -/
def armeiroMins : AlvaraType → Nat × Nat × Option Nat × Option Nat
  | .t1 => (13, 3, some 3, none)
  | .t2 => (13, 3, some 3, some 1)
  | .t3 => (13, 1, none, none)
  | .t4 => (13, 1, some 3, some 3)
  | .t5 => (13, 1, some 1, some 1)

/-- Art. 22 c) lists type 1 among the alvarás covered by the handling area, but c) ii) gives it no minimum. -/
theorem armeiro_type1_no_custody_minimum : (armeiroMins .t1).2.2.2 = none := rfl

/-! ## Art. 26 — weapons -/

/-- Source: Portaria 43/2018 [anexo] art. 26 n.º 1-3 (vigor 1900-01-01). Acquisition needs prior authorisation and
exclusive use in the courses; no transfer of ownership or possession; on suspension or cancellation they go to PSP. -/
def acquisitionLawful (priorAuth exclusiveCourseUse : Bool) : Bool := priorAuth && exclusiveCourseUse
def transferAllowed : Bool := false
def mustDeliverToPSP (suspendedOrCancelled : Bool) : Bool := suspendedOrCancelled

structure SafeMeasures where
  doorsClass3 : Bool
  grilles : Bool
  intrusionGrade3 : Bool
  cctv : Bool

/-- Source: Portaria 43/2018 [anexo] art. 26 n.º 4, 5, 7 (vigor 1900-01-01). Weapon storage is lawful in a grade-3
vault (EN 1143-1), under an interim authorisation, or — for at most 25 weapons — in a wall-fixed safe with measures
a)-d). -/
def weaponStorageOk (weapons : Nat) (vaultGrade3 interimAuth wallSafe : Bool) (m : SafeMeasures) : Bool :=
  vaultGrade3 || interimAuth ||
  (weapons ≤ 25 && wallSafe && m.doorsClass3 && m.grilles && m.intrusionGrade3 && m.cctv)

/-- Source: Portaria 43/2018 [anexo] art. 26 n.º 4, 6 (vigor 1900-01-01). Ammunition: vault, or a warehouse for class
D ammunition. -/
def ammoStorageOk (classD vault warehouse : Bool) : Bool := vault || (classD && warehouse)

/-- Source: Portaria 43/2018 [anexo] art. 26 n.º 8-9 (vigor 1900-01-01). Weapons leave storage only for training and
are handed to trainees only during sessions; trainee-owned weapons need livrete and insurance shown. -/
def weaponUseOk (duringSession : Bool) (traineeOwned livrete insuranceIfRequired : Bool) : Bool :=
  duringSession && (!traineeOwned || (livrete && insuranceIfRequired))

theorem safe_option_ends_at_25 (m : SafeMeasures) :
    weaponStorageOk 26 false false true m = false := by
  simp [weaponStorageOk]

/-! ## Art. 27 — provisional alvará; partnerships -/

inductive ProvStatus | provisional | definitive | lapsed
  deriving DecidableEq, Repr

/-- Six calendar months later (same day number). -/
def addMonths6 (t : Date) : Date := if t.m ≤ 6 then ⟨t.y, t.m + 6, t.d⟩ else ⟨t.y + 1, t.m - 6, t.d⟩

/-- Source: Portaria 43/2018 [anexo] art. 27 n.º 1-2 (vigor 1900-01-01). A provisional alvará lasts six months and
becomes definitive once the amendment of the pacto social is regularised (lapse otherwise: our reading). -/
def provStatus (issued : Date) (regularised : Option Date) (today : Date) : ProvStatus :=
  match regularised with
  | some r => if r < addMonths6 issued && r ≤ today then .definitive
              else if today < addMonths6 issued then .provisional else .lapsed
  | none => if today < addMonths6 issued then .provisional else .lapsed

inductive Area | legal | shootingTheory | handling | shooting | complementary | hunting
  deriving DecidableEq, Repr

/-- Source: Portaria 43/2018 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Partnerships only for the legal and the
complementary areas; the alvará is issued to the entity whose object covers the training. -/
def partnershipAllowed (a : Area) : Bool := a == .legal || a == .complementary

end Law.Acts.Portaria_43_2018.P007
