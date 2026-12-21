import Law.Common

/-!
# Portaria 207/2025 (access to higher education 2025): permuta, closing of the process, disability contingent

## Articles formalized
Portaria 207/2025 [anexo] art. 56 (permuta: five cumulative conditions for each student, 15 days from the later
enrolment, reference grade of n.º 5, no attendance before the authorisation is communicated), art. 62 (which
enrolment closes the 2025 placement process), anexo I art. 3 (proof of disability: multi-use certificate of at
least 60 % or the three documents cumulatively; 2–30 May 2025 window), art. 4 (request to the expert committee
for those without a ≥ 60 % certificate, 2–30 May 2025), art. 7 (convocation: at least two working days' notice,
two working days to prove force majeure / justo impedimento, liminary rejection), art. 8 (decision of the committee,
proof document for favourable decisions, reclamação within 15 working days).

## Modelling choices and readings
* Art. 56 n.º 1 says "15 dias" without saying calendar or working days; the elapsed count since the later of the
  two enrolments (n.º 2) is a caller input, "no prazo de 15 dias" = elapsed ≤ 15.
* Art. 56 n.º 1 conditions are evaluated for each student against the pair the student wants to move to (the other
  student's pair). Pre-requisites "se forem exigidos" are a `Bool` "required" plus "satisfied". The reference grade
  of alínea e) is, by n.º 5, the last placed in the general contingent (single contingent in phase 3) in the phase
  in which the student freeing the seat was placed; the caller supplies that grade.
* Grades are integers on the scale used by the regulation (the scale is not read here); only order matters.
* Art. 7 and art. 8 n.º 7 count working days. Working days are modelled as ordinals (`Nat`, one per working day),
  supplied by the caller; this module does not encode the holiday calendar.
* Art. 7 n.º 2: "comprovados no prazo máximo de dois dias úteis após a receção da convocação" is read literally:
  the two working days run from receipt of the convocation, not from the occurrence of the impediment.
* Dates in 2025 for the windows of art. 3 n.º 3 and art. 4 n.º 1 are compared via `Date.key`.

## Notes (not findings)
* Art. 3 n.º 3 and art. 4 n.º 1 fix the same window (2–30 May 2025) for the same documents
  (`window_art3_eq_art4`): a duplication, consistent.
* Art. 7 n.º 3 sets a minimum notice but gives no effect to a convocation sent late; nothing is encoded for it.
* A certificate of exactly 60 % suffices under art. 3 n.º 1 a) ("igual ou superior"); below 60 % the cumulative
  route b) remains open (`below60_route_b`).
* Art. 56 condition e) is checked on each side separately; nothing makes the swap depend on the two grades being
  comparable to each other.

## Findings
* `late_impediment_never_excusable`: depends on the reading. By anexo I art. 7 n.º 2 the force
  majeure or justo impedimento must be «devidamente comprovados no prazo máximo de dois dias úteis
  após a receção da convocação»; n.º 3 asks for a notice of at least two working days, and by n.º 4
  the breach of n.º 2 «determina o indeferimento liminar do pedido».
  - If that deadline also covers impediments that arise later, one that arises more than two working
    days after the reception can never be proved in time, and the absence leads to rejection even
    with force majeure.
  - If the deadline is only for impediments already known, or if a general rule on justo impedimento
    applies to the later ones, they can still be proved. No defect. No theorem encodes this reading.

## Left out
Art. 3 n.º 2 (submission window fixed by despacho: parameter only), art. 4 n.º 2-3, art. 8 n.º 1-3 and 5
(procedure), art. 56 n.º 3-4, 7 and 9 (forms, communication to DGES, ex officio transfer). Triaged: art. 55
(emoluments fixed by despacho), anexo I art. 6 (competences of the committee).
-/

namespace Law.Acts.Portaria_207_2025.P014

open Law

/-! ## Art. 56 — permuta -/

/-- What one student offers relative to the pair (institution / study cycle) the student wants to move to. -/
structure PermutaSide where
  /-- placed in public higher education through the 2025 national competition -/
  placedNational2025 : Bool
  /-- a) sat the entrance exams required for the target pair -/
  satTargetExams : Bool
  /-- b) has the minimum mark required in those exams -/
  meetsExamMinimum : Bool
  /-- c) has the minimum application grade of the target pair -/
  meetsMinApplicationGrade : Bool
  /-- d) pre-requisites: whether the target pair requires them, and whether they are met -/
  prereqRequired : Bool
  prereqMet : Bool
  /-- e) own application grade -/
  applicationGrade : Int
  /-- e) with n.º 5: grade of the last placed in the general contingent (single contingent in phase 3) of the target
      pair, in the phase in which the student freeing the seat was placed -/
  lastPlacedGrade : Int
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 56 n.º 1 a)-e) (vigor 1900-01-01). The five cumulative conditions for
    one student, measured against the pair the student wants to move to (n.º 5 for the reference grade of e)). -/
def sideEligible (s : PermutaSide) : Bool :=
  s.placedNational2025 && s.satTargetExams && s.meetsExamMinimum && s.meetsMinApplicationGrade &&
  (!s.prereqRequired || s.prereqMet) && decide (s.lastPlacedGrade ≤ s.applicationGrade)

/-- Source: Portaria 207/2025 [anexo] art. 56 n.º 2 (vigor 1900-01-01). The 15-day period starts on the enrolment
    date of the student who enrolled last. -/
def periodStart (enrolA enrolB : Date) : Date :=
  if enrolA ≤ enrolB then enrolB else enrolA

/-- Source: Portaria 207/2025 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Request within 15 days of the later
    enrolment (`elapsed` = days from `periodStart` to the request, counted by the caller). -/
def permutaTimely (elapsed : Nat) : Bool := elapsed ≤ 15

/-- Source: Portaria 207/2025 [anexo] art. 56 n.º 1 e n.º 6 (vigor 1900-01-01). The swap may be authorised only if
    the request is timely and both students satisfy every condition of n.º 1. -/
def permutaAuthorisable (a b : PermutaSide) (elapsed : Nat) : Bool :=
  permutaTimely elapsed && sideEligible a && sideEligible b

/-- Source: Portaria 207/2025 [anexo] art. 56 n.º 8 (vigor 1900-01-01). Classes may be attended in the new pair only
    once the authorisation has been communicated (day ordinals). -/
def mayAttend (authCommunicatedDay : Option Nat) (day : Nat) : Bool :=
  match authCommunicatedDay with
  | none => false
  | some c => decide (c ≤ day)

theorem periodStart_ge_both (a b : Date) : a ≤ periodStart a b ∧ b ≤ periodStart a b := by
  unfold periodStart
  show a.key ≤ (if a ≤ b then b else a).key ∧ b.key ≤ (if a ≤ b then b else a).key
  by_cases h : a ≤ b
  · rw [if_pos h]; exact ⟨h, Nat.le_refl _⟩
  · rw [if_neg h]
    have : ¬ a.key ≤ b.key := h
    exact ⟨Nat.le_refl _, by omega⟩

/-- The swap is symmetric: exchanging the two students does not change the outcome. -/
theorem permuta_symmetric (a b : PermutaSide) (e : Nat) :
    permutaAuthorisable a b e = permutaAuthorisable b a e := by
  unfold permutaAuthorisable
  cases permutaTimely e <;> cases sideEligible a <;> cases sideEligible b <;> rfl

/-- One student below the last-placed grade of the target pair blocks the whole swap. -/
theorem below_lastPlaced_blocks (a b : PermutaSide) (e : Nat) (h : a.applicationGrade < a.lastPlacedGrade) :
    permutaAuthorisable a b e = false := by
  unfold permutaAuthorisable sideEligible
  have : decide (a.lastPlacedGrade ≤ a.applicationGrade) = false := by
    simp only [decide_eq_false_iff_not]; omega
  simp [this]

theorem no_attendance_without_authorisation (d : Nat) : mayAttend none d = false := rfl

/-! ## Art. 62 — closing of the process -/

inductive Phase | first | second | third
  deriving DecidableEq, Repr

/-- Source: Portaria 207/2025 [anexo] art. 62 (vigor 1900-01-01). The 2025 placement process closes with the
    enrolment of those placed in phase 3, or in phase 2 when phase 3 did not take place. -/
def closingPhase (thirdHeld : Bool) : Phase :=
  if thirdHeld then .third else .second

theorem closing_never_first (t : Bool) : closingPhase t ≠ .first := by
  cases t <;> decide

/-! ## Anexo I art. 3 and 4 — proof of disability, request to the expert committee -/

/-- The window 2–30 May 2025. -/
def mayWindowStart : Date := ⟨2025, 5, 2⟩
def mayWindowEnd : Date := ⟨2025, 5, 30⟩

/-- Documents of anexo I art. 3 n.º 1. -/
structure DisabilityProof where
  /-- a) multi-use incapacity certificate, if any: percentage and validity at the application date -/
  certificatePct : Option Nat
  certificateValid : Bool
  /-- b) i) medical declaration, ii) school information, iii) technical-pedagogical report (DL 54/2018 art. 21) -/
  medicalDeclaration : Bool
  schoolInformation : Bool
  technicalReport : Bool
  deriving Repr

/-- Source: Portaria 207/2025 [anexo] art. 3 n.º 1 a) (vigor 1900-01-01). Valid multi-use certificate assessing
    incapacity of at least 60 %. -/
def hasCertificate60 (p : DisabilityProof) : Bool :=
  match p.certificatePct with
  | some pct => p.certificateValid && decide (60 ≤ pct)
  | none => false

/-- Source: Portaria 207/2025 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Disability is proved by route a), or, failing
    it, by the three documents of b) cumulatively. -/
def disabilityProved (p : DisabilityProof) : Bool :=
  hasCertificate60 p || (p.medicalDeclaration && p.schoolInformation && p.technicalReport)

/-- Source: Portaria 207/2025 [anexo] art. 3 n.º 3 (vigor 1900-01-01). The documents of n.º 1 b) go to the expert
    committee from 2 to 30 May 2025. -/
def routeBSubmissionTimely (submitted : Date) : Bool :=
  decide (mayWindowStart ≤ submitted) && decide (submitted ≤ mayWindowEnd)

/-- Source: Portaria 207/2025 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Students without a ≥ 60 % certificate must
    request admission to the priority contingent between 2 and 30 May 2025. -/
def committeeRequestRequired (p : DisabilityProof) : Bool := !hasCertificate60 p

/-- Source: Portaria 207/2025 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Timeliness of that request. -/
def committeeRequestTimely (submitted : Date) : Bool :=
  decide (mayWindowStart ≤ submitted) && decide (submitted ≤ mayWindowEnd)

theorem window_art3_eq_art4 (d : Date) : routeBSubmissionTimely d = committeeRequestTimely d := rfl

/-- A certificate below 60 % does not prove disability by itself, but the cumulative route b) still does. -/
theorem below60_route_b (pct : Nat) (h : pct < 60) :
    disabilityProved ⟨some pct, true, false, false, false⟩ = false ∧
    disabilityProved ⟨some pct, true, true, true, true⟩ = true := by
  have : decide (60 ≤ pct) = false := by simp only [decide_eq_false_iff_not]; omega
  simp [disabilityProved, hasCertificate60, this]

theorem window_bounds :
    routeBSubmissionTimely ⟨2025, 5, 1⟩ = false ∧ routeBSubmissionTimely ⟨2025, 5, 2⟩ = true ∧
    routeBSubmissionTimely ⟨2025, 5, 30⟩ = true ∧ routeBSubmissionTimely ⟨2025, 5, 31⟩ = false := by decide

/-! ## Anexo I art. 7 — convocation by the expert committee (working-day ordinals) -/

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Convocation received at least two working
    days before the interview / functional analysis. -/
def noticeSufficient (receiptDay sessionDay : Nat) : Bool := receiptDay + 2 ≤ sessionDay

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Force majeure or justo impedimento excuses
    non-attendance only if duly proved within two working days of receipt of the convocation. -/
def absenceExcused (forceMajeure : Bool) (receiptDay : Nat) (proofDay : Option Nat) : Bool :=
  forceMajeure &&
  match proofDay with
  | some p => decide (p ≤ receiptDay + 2)
  | none => false

/-- Source: Portaria 207/2025 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Liminary rejection of the request when the
    elements asked for under n.º 1 are missing or the candidate breaches n.º 2 (absent without timely excuse). -/
def liminaryRejection (elementsPresented attended forceMajeure : Bool) (receiptDay : Nat)
    (proofDay : Option Nat) : Bool :=
  !elementsPresented || (!attended && !absenceExcused forceMajeure receiptDay proofDay)

/-- Finding that depends on the reading: if the two working days of art. 7 n.º 2 also cover
    impediments that arise later, one that arises on the session day, with a longer notice than the
    minimum, can never be proved in time. If they cover only impediments already known, there is no
    defect. -/
theorem late_impediment_never_excusable (receipt session proof : Nat)
    (hnotice : receipt + 2 < session) (hafter : session ≤ proof) :
    noticeSufficient receipt session = true ∧
    liminaryRejection true false true receipt (some proof) = true := by
  refine ⟨by unfold noticeSufficient; simp; omega, ?_⟩
  have : decide (proof ≤ receipt + 2) = false := by simp only [decide_eq_false_iff_not]; omega
  simp [liminaryRejection, absenceExcused, this]

/-! ## Anexo I art. 8 — decision and reclamação -/

/-- Source: Portaria 207/2025 [anexo] art. 8 n.º 4 e n.º 6 (vigor 1900-01-01). A favourable decision of the committee
    admits the candidate to the priority contingent; DGES then sends a proof document that the candidate must submit
    on the application platform (admitted, document to submit). -/
def committeeOutcome (favourable : Bool) : Bool × Bool := (favourable, favourable)

/-- Source: Portaria 207/2025 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Reclamação within 15 working days after the
    electronic notification (working-day ordinals). -/
def reclamacaoTimely (notificationDay filingDay : Nat) : Bool :=
  filingDay ≤ notificationDay + 15

end Law.Acts.Portaria_207_2025.P014
