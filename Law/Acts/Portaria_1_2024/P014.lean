import Law.Common
import Law.Prazos.Suspensos

/-!
# Portaria 1/2024 — driving-school director exam, EU recognition, transitional rules (arts. 31, 32, 34, 35)

## Articles formalized
* art. 31 — director exam: 30-business-day window to request admission after the course, exam format
  (100 one-point questions, 0–100 scale, 2 hours), pass mark 80, appeal rules borrowed from art. 13 n.º 5–6,
  20-business-day limit for IMT's decision on the review.
* art. 32 — recognition of directors from other EU/EEA States: request completeness (elements and documents of
  "n.os 2 e 3 do artigo 30.º" plus authenticated translation) and admissible compensation measures (a) and/or b)).
* art. 34 — 60-day adaptation period for already-authorised training entities, 180-day deadline for the UC/UFCD,
  and the transitional content rule (annexes I–IV until the UC/UFCD are in the CNQ).
* art. 35 — entry into force 30 days after publication (published 2024-01-02, per the DB header).

## Modelling choices
* Business-day ("dias úteis") periods are taken over an input `businessDaysElapsed : Nat` counted by
  the caller. Calendar periods in arts. 34/35 use `Date.addDays`, which excludes the start day. The
  last day of the two periods of art. 34 passes from a Sunday or holiday to the next working day
  (Código Civil art. 279 e), `Law.Prazos.passaFim`); neither of them falls on one. The entry into
  force does not pass.
* Art. 13 n.º 5 (viewing the wrong answers "no prazo de dois dias úteis") gives no trigger; we read it as counted
  from the failure, the same trigger as n.º 6.
* "medidas de compensação ... a) ... e/ou b)" (art. 32 n.º 2): IMT may impose none, one or both; measure a) only
  makes sense for subjects actually missing, which is a judgment input `hasTrainingGap`.

## Findings
* Art. 32 n.º 1 requires the request to «conter os elementos e ser instruído com os documentos
  referidos nos n.os 2 e 3 do artigo 30.º». The cross-reference is wrong: art. 30 n.º 2 (course
  length and contents) and n.º 3 (substitution of a requirement of Lei 14/2014) list no elements or
  documents (`art30_reference_lists_no_item`). The lists are in art. 29, on instructors: n.º 2 «O
  pedido de reconhecimento deve conter os seguintes elementos» and n.º 3 «O requerimento é
  instruído com os seguintes documentos». The elements and documents are still required, and art.
  29 identifies them. The literal reading in the code only shows the error; it is not the rule
  (`readings_differ`).

## Notes (not findings)
* Art. 31 n.º 5 speaks of "pedido de revisão", while the borrowed art. 13 n.º 6 calls it a "reclamação"
  ("pode reclamar, fundamentadamente"); same procedure, different word.
* Art. 31 n.º 2 d): since every question is worth 1 and there are 100, the 0–100 scale is exactly the number of
  right answers; the pass mark 80 means at most 20 wrong answers (`pass_iff_at_most_20_wrong`).
* Art. 34 n.º 3 keeps the annexes applicable after the 180-day deadline of n.º 2 if the UC/UFCD are late; the
  deadline carries no sanction.

## Left out
The exam medium (multimedia, random generation, one right answer, 2–4 options) beyond the counts.
-/

namespace Law.Acts.Portaria_1_2024.P014

open Law
open Law.Prazos (passaFim)

/-! ## Art. 31 — director exam -/

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Business days to request admission to the exam, counted from the end of the training course. -/
def admissionRequestWindow : Nat := 30

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 1 (vigor 1900-01-01). A candidate who passed the course requests admission in time iff at most 30 business days have elapsed since the course ended. -/
def admissionRequestTimely (passedCourse : Bool) (businessDaysSinceCourseEnd : Nat) : Bool :=
  passedCourse && businessDaysSinceCourseEnd ≤ admissionRequestWindow

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 2 a), d) (vigor 1900-01-01). Number of questions, each worth 1 point. -/
def numQuestions : Nat := 100

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 2 c) (vigor 1900-01-01). Uninterrupted duration of the exam in minutes (two hours). -/
def examDurationMinutes : Nat := 120

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 2 b), d) (vigor 1900-01-01). Score: 1 point per right answer (only one right answer per question), capped by the 100 questions. -/
def score (rightAnswers : Nat) : Nat := min rightAnswers numQuestions

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Minimum score to pass. -/
def passMark : Nat := 80

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 3 (vigor 1900-01-01). The director candidate passes iff the score reaches 80 points. -/
def passes (rightAnswers : Nat) : Bool := passMark ≤ score rightAnswers

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Business days a failed candidate has to view the questions answered wrongly (applied to directors by art. 31 n.º 4). -/
def viewWrongAnswersWindow : Nat := 2

/-- Source: Portaria 1/2024 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Business days to file a reasoned complaint, counted from the failure (applied to directors by art. 31 n.º 4). -/
def complaintWindow : Nat := 10

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 4 (vigor 1900-01-01). A failed director candidate may view the wrong answers within 2 business days of the failure (art. 13 n.º 5, adapted). -/
def mayViewWrongAnswers (rightAnswers businessDaysSinceFailure : Nat) : Bool :=
  !passes rightAnswers && businessDaysSinceFailure ≤ viewWrongAnswersWindow

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 4 (vigor 1900-01-01). A failed director candidate may file a reasoned complaint with IMT within 10 business days of the failure (art. 13 n.º 6, adapted). -/
def mayComplain (rightAnswers businessDaysSinceFailure : Nat) (reasoned : Bool) : Bool :=
  !passes rightAnswers && reasoned && businessDaysSinceFailure ≤ complaintWindow

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Maximum business days for IMT to decide the review and notify the applicant and the training entity, counted from receipt. -/
def reviewDecisionLimit : Nat := 20

/-- Source: Portaria 1/2024 [decreto] art. 31 n.º 5 (vigor 1900-01-01). IMT's decision on the review is on time iff notified within 20 business days of receipt, to both the applicant and the training entity. -/
def reviewDecisionTimely (businessDaysSinceReceipt : Nat) (notifiedApplicant notifiedTrainingEntity : Bool) : Bool :=
  businessDaysSinceReceipt ≤ reviewDecisionLimit && notifiedApplicant && notifiedTrainingEntity

/-- The score never exceeds the 0–100 scale. -/
theorem score_le_100 (r : Nat) : score r ≤ 100 := by
  unfold score numQuestions; omega

/-- Pass mark restated in wrong answers: out of 100 questions, a candidate passes iff at most 20 are wrong. -/
theorem pass_iff_at_most_20_wrong (r : Nat) (h : r ≤ numQuestions) :
    passes r = true ↔ numQuestions - r ≤ 20 := by
  unfold passes score passMark numQuestions at *
  simp only [decide_eq_true_eq]; omega

/-- Passing is monotone in right answers. -/
theorem passes_mono (r s : Nat) (h : r ≤ s) (hr : passes r = true) : passes s = true := by
  unfold passes score passMark numQuestions at *
  simp only [decide_eq_true_eq] at *; omega

/-- Appeal rights exist only after a failure: a passing candidate can neither view nor complain. -/
theorem no_appeal_after_pass (r d : Nat) (b : Bool) (h : passes r = true) :
    mayViewWrongAnswers r d = false ∧ mayComplain r d b = false := by
  simp [mayViewWrongAnswers, mayComplain, h]

/-! ## Art. 32 — recognition of directors from other EU/EEA States -/

/-- Items a request may carry. The first seven are the elements (art. 29 n.º 2) and documents (art. 29 n.º 3)
listed for instructors; `translation` is the authenticated translation of art. 32 n.º 1. -/
inductive Item where
  | identification | categories | diplomas | experiencePeriod
  | copyOfDiplomas | programmeDocument | activityDeclaration
  | translation
  deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Art. 30 n.º 2 (125-hour minimum, contents in the CNQ) and n.º 3 (substitution of a Lei 14/2014 requirement) list no elements or documents of a request: under the literal reading the referenced list is empty. -/
def art30ListedItems : List Item := []

/-- Source: Portaria 1/2024 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Elements a), b), c), d) and documents (n.º 3 a), b), c)) of the recognition request for instructors — the lists art. 32 n.º 1 presumably meant. -/
def art29ListedItems : List Item :=
  [.identification, .categories, .diplomas, .experiencePeriod,
   .copyOfDiplomas, .programmeDocument, .activityDeclaration]

/-- How to read the cross-reference "n.os 2 e 3 do artigo 30.º" in art. 32 n.º 1. -/
inductive CrossRefReading where
  | literal     -- art. 30 n.º 2 and 3, as written
  | art29       -- art. 29 n.º 2 and 3, the provisions that actually list elements and documents
  deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Items required in the recognition request: the elements and documents of the referenced paragraphs, plus authenticated translation. -/
def requiredItems : CrossRefReading → List Item
  | .literal => art30ListedItems ++ [.translation]
  | .art29 => art29ListedItems ++ [.translation]

/-- Source: Portaria 1/2024 [decreto] art. 32 n.º 1 (vigor 1900-01-01). A recognition request is complete iff it carries every required item. -/
def requestComplete (reading : CrossRefReading) (submitted : List Item) : Bool :=
  (requiredItems reading).all (fun i => submitted.contains i)

/-- Compensation measures of art. 32 n.º 2. -/
structure Measures where
  missingSubjects : Bool  -- a) attendance of missing training subjects
  accessExam : Bool       -- b) the access exam
  deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 32 n.º 2 (vigor 1900-01-01). IMT may impose a) and/or b); a) only for subjects found missing against the course contents in the CNQ (`hasTrainingGap`, a judgment input). -/
def measuresAdmissible (hasTrainingGap : Bool) (m : Measures) : Bool :=
  !m.missingSubjects || hasTrainingGap

/-- Finding: the printed cross-reference leads to no element or document, so that reading would ask
only for the translation. It shows the error in the reference, not the rule. -/
theorem art30_reference_lists_no_item :
    requestComplete .literal [.translation] = true := by decide

/-- With the reference corrected to art. 29, the same request is incomplete. -/
theorem readings_differ :
    requestComplete .literal [.translation] ≠ requestComplete .art29 [.translation] := by decide

/-- Under either reading the translation is indispensable. -/
theorem translation_always_required (c : CrossRefReading) (s : List Item)
    (h : requestComplete c s = true) : s.contains .translation = true := by
  cases c <;> simp_all [requestComplete, requiredItems, art30ListedItems, art29ListedItems]

/-- Both measures together are allowed ("e/ou") whenever there is a training gap. -/
theorem cumulative_measures_allowed : measuresAdmissible true ⟨true, true⟩ = true := rfl

/-! ## Arts. 34 and 35 — entry into force and transitional rules -/

/-- Source: Portaria 1/2024 [decreto] art. 35 (vigor 1900-01-01). Publication date (DR n.º 1/2024, Série I de 2024-01-02, per the DB header). -/
def publicationDate : Date := ⟨2024, 1, 2⟩

/-- Source: Portaria 1/2024 [decreto] art. 35 (vigor 1900-01-01). Entry into force 30 days after the publication date. -/
def entryIntoForce : Date := publicationDate.addDays 30

/-- Source: Portaria 1/2024 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Last day for training
entities authorised at entry into force to adapt: 60 days from entry into force. -/
def adaptationDeadline : Date := passaFim (entryIntoForce.addDays 60)

/-- Source: Portaria 1/2024 [decreto] art. 34 n.º 1 (vigor 1900-01-01). An entity already authorised at entry into force complies iff it adapted by the 60-day deadline; entities authorised later are subject to the regime from the start. -/
def adaptationCompliant (authorisedBefore : Bool) (adaptedOn : Option Date) (today : Date) : Bool :=
  if !authorisedBefore then true
  else match adaptedOn with
    | some d => decide (d ≤ adaptationDeadline)
    | none => decide (today ≤ adaptationDeadline)

/-- Source: Portaria 1/2024 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Last day for designing the
UC/UFCD and integrating them in the CNQ: 180 days from entry into force. -/
def ucDeadline : Date := passaFim (entryIntoForce.addDays 180)

/-- Training content source. -/
inductive ContentSource where
  | cnq       -- UC/UFCD in the CNQ
  | annexes   -- annexes I to IV of the portaria
  deriving DecidableEq, Repr

/-- Source: Portaria 1/2024 [decreto] art. 34 n.º 3 (vigor 1900-01-01). While the UC/UFCD are not available in the CNQ, the contents of annexes I–IV apply. -/
def applicableContents (ucAvailableInCnq : Bool) : ContentSource :=
  if ucAvailableInCnq then .cnq else .annexes

theorem entryIntoForce_eq : entryIntoForce = ⟨2024, 2, 1⟩ := by decide +kernel
theorem adaptationDeadline_eq : adaptationDeadline = ⟨2024, 4, 1⟩ := by decide +kernel
theorem ucDeadline_eq : ucDeadline = ⟨2024, 7, 30⟩ := by decide +kernel

/-- The UC/UFCD deadline falls after the adaptation deadline: entities must adapt while the transitional
annex contents of art. 34 n.º 3 may still be the applicable ones. -/
theorem adaptation_before_uc_deadline : adaptationDeadline < ucDeadline := by decide +kernel

/-- Art. 34 n.º 3 has no time limit: missing the 180-day deadline does not stop the annexes from applying. -/
theorem annexes_apply_after_deadline (today : Date) (_h : ucDeadline < today) :
    applicableContents false = .annexes := rfl

end Law.Acts.Portaria_1_2024.P014
