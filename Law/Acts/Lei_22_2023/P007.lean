import Law.Common

/-!
# Lei 22/2023 — medically assisted death: clinical procedure, objection, CVA, entry into force (batch 007)

## Articles formalized ([corpo])
4 (request: form, inadmissibility / suspension while a *maior acompanhado* case is pending, two-month floor,
psychology consultation within 10 working days unless expressly rejected), 5 (orientador opinion within
20 working days; unfavourable ⇒ cancelled), 6 (specialist opinion within 15 working days; unfavourable ⇒
cancelled), 7 (psychiatric opinion mandatory on doubt a) / b); confirmation ⇒ cancelled; 15 working days),
8 (CVA opinion within 5 working days; unfavourable ⇒ cancelled), 17 (final report within 15 working days of
death; also due on closure without death; required contents), 21 (conscientious objection: no duty to act,
refusal communicated within 24 h, valid in all workplaces, any time), 25 (CVA composition, exclusion of
objecting health professionals, 5-year mandate renewable once, designation within 20 working days),
26 (CVA evaluation within 5 working days; nonconformity ⇒ referral to MP and professional orders),
31 (regulation within 90 days of publication), 34 (entry into force 30 days after the regulation is published).

## Modelling choices and readings
* The art. 3 requirements and the designee of art. 11 n.º 2 are outside this batch: they are Bool inputs
  (`meetsArt3`, `signedByPatientOrDesignee`). Every medical opinion, doubt and reiteration is a Bool input.
* Working days: Monday–Friday minus a holiday predicate (input); counting starts the day after the trigger.
  The search for the next working day uses a fuel of 31 days (no real holiday run is that long).
* Art. 6 n.º 2 and 7 n.º 3 do not state the trigger of their 15-day periods; the consultation date is an input.
  In `stageChainEnd` each stage is assumed to start on the day the previous one ends (fastest handover).
* Art. 4 n.º 5 "dois meses a contar da data do pedido": the period ends on the same day number two months later,
  clamped to the month's last day (`addMonths`); execution is allowed from that day on. This is our counting
  choice, not a statement about any other act.
* Non-reiteration of the will after an opinion is modelled as a stop (`notReiterated`); its consequences
  (revocation) are regulated outside this batch.
* Art. 17 n.º 3: elements a)–c) always; d)–e) only when the death occurred; f) only on closure without death
  (reading, since d)/e) cannot exist and f) has no object otherwise).
* Art. 31 / 34: "90 dias após a publicação", "30 dias após a publicação" counted with `Date.addDays`.
  Publication date of the law 2023-05-25 (DR n.º 101/2023 header shown by `show`).

## Theorems
* `ready_requires_all` / `ready_with_doubt_needs_psychiatry`: the cascade cannot end in execution unless every
  opinion was favourable, and under a doubt a)/b) only after a psychiatric opinion that did not confirm it.
* `pending_case_blocks`: a pending *maior acompanhado* case blocks the procedure in any phase.
* `floor_binds_without_psychiatry` / `floor_not_binding_with_psychiatry`: with stages run to their maxima
  (40 working days without psychiatry, 55 with), the two-month floor of art. 4 n.º 5 is the binding constraint
  only in the former case (concrete calendar example without holidays).
* `max_tenure_ten_years`, `objector_doctor_excluded`, `entry_if_regulation_on_time`.

## Notes (not findings)
* Art. 17 n.º 2 extends the report *obligation* to closures without death but the 15-working-day period of
  n.º 1 is triggered only by death; read literally no period applies to those closures (`report_deadline_none`).
  The obligation "mantém-se" plausibly carries the period mutatis mutandis, so this is left as a note.
* Art. 21 n.º 2 (refusal must "especificar a natureza das razões") vs n.º 5 (objection "não carece de
  fundamentação"): n.º 2 is expressly "sem prejuízo do disposto nos números seguintes"; stating the nature
  (clinical / ethical / other) without justification satisfies both.
* Art. 34 makes entry into force depend on the Government's regulation; it has no upper bound if the
  regulation is late. The DB vigor 1900-01-01 is a placeholder of the DB.
* Art. 25 n.º 7: attendance fees are set by despacho of the PAR — not modelled (amount outside the text).
* Left out: art. 4 n.º 6–7 (rights to palliative care / psychology follow-up, no condition), art. 8 n.º 2
  (CVA may summon doctors — discretionary), art. 25 n.º 5–6 (internal rules, seat).
-/

namespace Law.Acts.Lei_22_2023.P007

open Law

/-! ## Working days and months -/

/-- Working day: Monday–Friday and not a holiday (holiday predicate is an input). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !hol d

/-- The next working day strictly after `d` (fuel bounds the search). -/
def nextWorkingDay (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | f + 1 =>
    let n := d.addDays 1
    if isWorkingDay hol n then n else nextWorkingDay hol n f

/-- The `k`-th working day after `d` (end of a period of `k` "dias úteis"). -/
def addWorkingDays (hol : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | k + 1 => addWorkingDays hol (nextWorkingDay hol d 31) k

/-- Same day number `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def noHolidays : Date → Bool := fun _ => false

/-! ## Periods (in working days unless stated) -/

/-- Source: Lei 22/2023 [corpo] art. 4 n.º 8 (vigor 1900-01-01). Psychology consultation within 10 working days of the start. -/
def psychConsultDays : Nat := 10
/-- Source: Lei 22/2023 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Orientador's opinion within 20 working days of opening. -/
def orientadorDays : Nat := 20
/-- Source: Lei 22/2023 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Specialist's opinion within 15 working days. -/
def specialistDays : Nat := 15
/-- Source: Lei 22/2023 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Psychiatrist's opinion within 15 working days. -/
def psychiatristDays : Nat := 15
/-- Source: Lei 22/2023 [corpo] art. 8 n.º 1 (vigor 1900-01-01). CVA opinion within 5 working days of receiving the RCE. -/
def cvaOpinionDays : Nat := 5
/-- Source: Lei 22/2023 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Minimum two months between request and execution. -/
def minimumMonths : Nat := 2

/-! ## Art. 4 — request, admissibility, suspension, floor, psychology -/

/-- Source: Lei 22/2023 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The request is admissible only if made by a person meeting
art. 3, in a written, dated document signed by the patient (or art. 11 n.º 2 designee), addressed to the
chosen orientador (n.º 2); n.º 4: not while a *maior acompanhado* case is pending. -/
def requestAdmissible (meetsArt3 writtenDated signedByPatientOrDesignee addressedToOrientador
    maiorAcompanhadoPending : Bool) : Bool :=
  meetsArt3 && writtenDated && signedByPatientOrDesignee && addressedToOrientador && !maiorAcompanhadoPending

/-- Source: Lei 22/2023 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Earliest date on which the death may take place. -/
def earliestExecution (requestDate : Date) : Date := addMonths requestDate minimumMonths

/-- Source: Lei 22/2023 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The floor is met on `d` iff the two months have run. -/
def floorMet (requestDate d : Date) : Bool := decide (earliestExecution requestDate ≤ d)

/-- Source: Lei 22/2023 [corpo] art. 4 n.º 8 (vigor 1900-01-01). n.º 8–9: the consultation, scheduled by the orientador, must take
place within 10 working days of the start, unless the patient expressly rejected the follow-up. -/
def psychConsultCompliant (hol : Date → Bool) (start : Date) (expresslyRejected : Bool)
    (consult : Option Date) : Bool :=
  expresslyRejected ||
    match consult with
    | some c => decide (c ≤ addWorkingDays hol start psychConsultDays)
    | none => false

/-! ## Arts. 4–8 — the opinion cascade -/

structure Case where
  admissible : Bool                 -- art. 4 n.º 1–2, 4 (`requestAdmissible`)
  pendingMaiorAcompanhado : Bool    -- art. 4 n.º 4, case instituted after the request and still pending
  orientadorFavourable : Bool       -- art. 5 n.º 1
  reiterAfterOrientador : Bool
  specialistFavourable : Bool       -- art. 6 n.º 1
  reiterAfterSpecialist : Bool
  doubtCapacity : Bool              -- art. 7 n.º 1 a)
  admitsDisorder : Bool             -- art. 7 n.º 1 b)
  psychiatristOpinion : Option Bool -- `some true` = confirms a situation of n.º 1; `none` = not obtained
  reiterAfterPsychiatrist : Bool
  cvaFavourable : Bool              -- art. 8 n.º 1, 3
  reiterAfterCva : Bool             -- art. 8 n.º 4

inductive Outcome
  | inadmissible | suspended | cancelledOrientador | cancelledSpecialist
  | psychiatryMissing | cancelledPsychiatry | cancelledCva | notReiterated | ready
  deriving DecidableEq, Repr

/-- Source: Lei 22/2023 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Psychiatric opinion is mandatory on doubt a) or admitted disorder b). -/
def psychiatryRequired (c : Case) : Bool := c.doubtCapacity || c.admitsDisorder

/-- Source: Lei 22/2023 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Unfavourable orientador opinion cancels; the cascade of arts. 6 n.º 3,
7 n.º 2, 8 n.º 3 likewise, and art. 4 n.º 4 suspends in any phase while a *maior acompanhado* case runs. -/
def outcome (c : Case) : Outcome :=
  if !c.admissible then .inadmissible
  else if c.pendingMaiorAcompanhado then .suspended
  else if !c.orientadorFavourable then .cancelledOrientador
  else if !c.reiterAfterOrientador then .notReiterated
  else if !c.specialistFavourable then .cancelledSpecialist
  else if !c.reiterAfterSpecialist then .notReiterated
  else
    let psych : Option Outcome :=
      if psychiatryRequired c then
        match c.psychiatristOpinion with
        | none => some .psychiatryMissing
        | some true => some .cancelledPsychiatry
        | some false => if c.reiterAfterPsychiatrist then none else some .notReiterated
      else none
    match psych with
    | some o => o
    | none =>
      if !c.cvaFavourable then .cancelledCva
      else if !c.reiterAfterCva then .notReiterated
      else .ready

/-- Source: Lei 22/2023 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Specialist consulted only after a favourable orientador opinion. -/
def specialistConsulted (c : Case) : Bool :=
  c.admissible && !c.pendingMaiorAcompanhado && c.orientadorFavourable && c.reiterAfterOrientador

/-- Source: Lei 22/2023 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Execution allowed on `d`: cascade ready and the art. 4 n.º 5 floor met. -/
def executionAllowed (c : Case) (requestDate d : Date) : Bool :=
  outcome c == .ready && floorMet requestDate d

theorem ready_requires_all (c : Case) (h : outcome c = .ready) :
    c.admissible ∧ c.pendingMaiorAcompanhado = false ∧ c.orientadorFavourable ∧ c.specialistFavourable ∧
      c.cvaFavourable ∧ c.reiterAfterCva := by
  cases c with
  | mk a p o r1 s r2 d1 d2 po r3 cv r4 =>
    unfold outcome psychiatryRequired at h
    cases a <;> cases p <;> cases o <;> cases r1 <;> cases s <;> cases r2 <;> cases cv <;> cases r4 <;>
      cases d1 <;> cases d2 <;> simp_all <;>
      (cases po with
       | none => simp_all
       | some b => cases b <;> cases r3 <;> simp_all)

theorem ready_with_doubt_needs_psychiatry (c : Case) (h : outcome c = .ready)
    (hd : psychiatryRequired c = true) : c.psychiatristOpinion = some false := by
  cases c with
  | mk a p o r1 s r2 d1 d2 po r3 cv r4 =>
    unfold outcome at h
    simp only [hd] at h
    cases a <;> cases p <;> cases o <;> cases r1 <;> cases s <;> cases r2 <;> simp_all <;>
      (cases po with
       | none => simp_all
       | some b => cases b <;> cases r3 <;> simp_all)

theorem pending_case_blocks (c : Case) (ha : c.admissible = true) (hp : c.pendingMaiorAcompanhado = true)
    (r d : Date) : executionAllowed c r d = false := by
  simp [executionAllowed, outcome, ha, hp]

/-- End of the stage chain with each opinion delivered on its last day (art. 5, 6, [7], 8). -/
def stageChainEnd (hol : Date → Bool) (opening : Date) (withPsychiatry : Bool) : Date :=
  let afterOrientador := addWorkingDays hol opening orientadorDays
  let afterSpecialist := addWorkingDays hol afterOrientador specialistDays
  let afterPsych := if withPsychiatry then addWorkingDays hol afterSpecialist psychiatristDays
                    else afterSpecialist
  addWorkingDays hol afterPsych cvaOpinionDays

/-- Request on Monday 2024-01-01, no holidays, all stages at their maxima (40 working days): the CVA opinion
is due 2024-02-26, before the floor 2024-03-01 — the two-month floor is what binds. -/
theorem floor_binds_without_psychiatry :
    stageChainEnd noHolidays ⟨2024, 1, 1⟩ false = ⟨2024, 2, 26⟩ ∧
      earliestExecution ⟨2024, 1, 1⟩ = ⟨2024, 3, 1⟩ ∧
      stageChainEnd noHolidays ⟨2024, 1, 1⟩ false < earliestExecution ⟨2024, 1, 1⟩ := by
  decide +kernel

/-- Same with a psychiatric opinion (55 working days): the chain ends 2024-03-18, after the floor. -/
theorem floor_not_binding_with_psychiatry :
    stageChainEnd noHolidays ⟨2024, 1, 1⟩ true = ⟨2024, 3, 18⟩ ∧
      earliestExecution ⟨2024, 1, 1⟩ < stageChainEnd noHolidays ⟨2024, 1, 1⟩ true := by
  decide +kernel

/-! ## Art. 17 — final report -/

/-- Source: Lei 22/2023 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Report to CVA and IGAS within 15 working days after the death;
n.º 2 keeps the obligation on closure without death but states no period (`none`). -/
def reportDeadline (hol : Date → Bool) (deathDate : Option Date) : Option Date :=
  deathDate.map (fun d => addWorkingDays hol d 15)

theorem report_deadline_none (hol : Date → Bool) : reportDeadline hol none = none := rfl

structure ReportElements where
  identification : Bool   -- a)
  requirements : Bool     -- b)
  clinicalState : Bool    -- c)
  methodDrugs : Bool      -- d)
  dateTimePlace : Bool    -- e)
  closureGrounds : Bool   -- f)

/-- Source: Lei 22/2023 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Mandatory contents: a)–c) always, d)–e) if the death occurred,
f) if the procedure closed without it (n.º 2). -/
def reportComplete (deathOccurred : Bool) (r : ReportElements) : Bool :=
  r.identification && r.requirements && r.clinicalState &&
    (if deathOccurred then r.methodDrugs && r.dateTimePlace else r.closureGrounds)

/-! ## Art. 21 — conscientious objection -/

/-- Source: Lei 22/2023 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Refusal communicated to the patient within 24 hours. -/
def refusalOnTime (hoursAfterRequest : Nat) : Bool := hoursAfterRequest ≤ 24

/-- Source: Lei 22/2023 [corpo] art. 21 n.º 1 (vigor 1900-01-01). A professional may be required to act only if not refusing;
n.º 4–5: an objection, once made in a signed document (n.º 3), binds in every workplace, at any time, without grounds. -/
def mayBeRequiredToAct (refuses objectionSigned : Bool) : Bool := !(refuses || objectionSigned)

/-! ## Art. 25 — CVA -/

inductive CvaSeat
  | juristCSM | juristCSMP | doctorOM | nurseOE | bioethicistCNECV
  deriving DecidableEq, Repr

/-- Source: Lei 22/2023 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Five seats; c) and d) are the health-professional seats. -/
def healthSeat : CvaSeat → Bool
  | .doctorOM | .nurseOE => true
  | _ => false

/-- Source: Lei 22/2023 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Health professionals of c)/d) who objected under art. 21 are excluded;
n.º 3: a member may serve at most two mandates. -/
def memberEligible (seat : CvaSeat) (hasObjected : Bool) (mandatesServed : Nat) : Bool :=
  !(healthSeat seat && hasObjected) && mandatesServed < 2

/-- Source: Lei 22/2023 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Mandate of five years. -/
def mandateYears : Nat := 5

/-- Source: Lei 22/2023 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Members designated within 20 working days of entry into force. -/
def designationDeadline (hol : Date → Bool) (entryIntoForce : Date) : Date :=
  addWorkingDays hol entryIntoForce 20

theorem max_tenure_ten_years (n : Nat) (h : ∀ k, k < n → memberEligible .doctorOM false k = true) :
    n * mandateYears ≤ 10 := by
  by_cases hn : n ≤ 2
  · simp [mandateYears]; omega
  · have := h 2 (by omega); simp [memberEligible] at this

theorem objector_doctor_excluded (k : Nat) : memberEligible .doctorOM true k = false := rfl

/-! ## Art. 26 — evaluation -/

/-- Source: Lei 22/2023 [corpo] art. 26 n.º 2 (vigor 1900-01-01). CVA evaluates within 5 working days of receiving the final report. -/
def cvaEvaluationDeadline (hol : Date → Bool) (received : Date) : Date := addWorkingDays hol received 5

/-- Source: Lei 22/2023 [corpo] art. 26 n.º 3 (vigor 1900-01-01). Nonconformity ⇒ report sent to the MP and to the professional orders. -/
def referToMpAndOrders (conform : Bool) : Bool := !conform

/-! ## Arts. 31 and 34 — regulation and entry into force -/

/-- Publication of Lei 22/2023 (DR n.º 101/2023, Série I, 2023-05-25). -/
def publication : Date := ⟨2023, 5, 25⟩

/-- Source: Lei 22/2023 [corpo] art. 31 (vigor 1900-01-01). Government regulation due 90 days after publication. -/
def regulationDue : Date := publication.addDays 90

/-- Source: Lei 22/2023 [corpo] art. 34 (vigor 1900-01-01). Entry into force 30 days after the regulation is published. -/
def entryIntoForce (regulationPublished : Date) : Date := regulationPublished.addDays 30

theorem entry_if_regulation_on_time :
    regulationDue = ⟨2023, 8, 23⟩ ∧ entryIntoForce regulationDue = ⟨2023, 9, 22⟩ := by decide +kernel

end Law.Acts.Lei_22_2023.P007
