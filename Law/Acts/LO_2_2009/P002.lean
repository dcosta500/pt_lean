import Law.Common
import Law.Prazos.Counting

/-!
# Lei Orgânica 2/2009 (Regulamento de Disciplina Militar), batch 002

## Articles formalized
* art. 103 (instrutor's diligences: 15 days, extension, refusal grounds, witnesses, further diligences).
* art. 104 (instrutor's report: 10 days, archiving proposal, submission, forwarding to the competent entity).
* art. 106 (final decision: 15 days, grounds, mandatory content of punitive and archiving decisions).
* art. 110 (processo de averiguações: start in 48 hours, 15 days + extension of at most 30 days).
* art. 111 (short report within 5 days of the trigger).
* art. 118 (final report of inquérito/sindicância: 10 days, extendable to 30).
* art. 119 (48 hours to remit; inquiry absorbed into the disciplinary instruction).
* art. 124 (hierárquico appeal: form, addressee, 10 days, 3 days for intermediate echelons).
* art. 125 (appeal decision: 30 days; no appeal from chiefs-of-staff decisions).
* art. 128 (revision request: 30 days, previous hearing, different instrutor).
* art. 129 (revision: any time, but 6 months from knowledge of the ground).
* art. 130 (revision runs as appendix; 10 days to answer).

## Modelling choices and readings
* Periods in days: the period «suspende-se nos sábados, domingos e feriados» (anexo art. 82 b))
  and an end on a closed day moves to the next working day (c)). Last days are computed from day
  numbers (`fimPrazo`). Where a definition takes the elapsed days or hours, they come already
  counted from the caller, the days by the same rule.
* Art. 129 n.º 2: the six months run by the calendar, without leaving out Saturdays, Sundays and
  holidays inside them (art. 82 b) is read as a rule for periods in days). An end on a closed day
  moves (art. 82 c)).
* Art. 103 n.º 1, 110 n.º 2, 118: an extension is effective only if it satisfies the conditions of the text (reasoned
  despacho; proposal of the instrutor; length cap). An extension that exceeds the cap is read as ineffective (the
  deadline stays the basic one), not truncated.
* Art. 106 n.º 1: when diligences of art. 105 took place, the 15 days run from their end, otherwise from receipt.
* Art. 111: "o prazo referido no número anterior" has no previous número; it is read as the 15 days (plus
  extension) of art. 110 n.º 2. "Decorrido o prazo ou logo que confirmados os indícios ... e identificado o eventual
  responsável": the trigger is the earlier of the end of that deadline and the day on which both conditions hold.
* Art. 124 n.º 2: "conforme o caso" is read as: a person belonging to a branch appeals to the chief of staff of the
  branch, otherwise to the CEMGFA.
* Art. 129 n.º 2: six months are counted by calendar month, clamped to the last day of the month.
* Open-textured facts (meramente dilatórias, indispensáveis, infundada) are `Bool` inputs.

## Findings
None.

## Left out
Art. 103 n.º 3 only decides who may hear the witnesses; the designation of an officer is not modelled. The content of
the notification and of the hierarchical chain beyond the 3-day window (art. 124 n.º 4) is not modelled.
-/

namespace Law.Acts.LO_2_2009.P002

open Law
open Law.Prazos (addC_mono_k addC_mono_s cpaEnd pt roll roll_mono)

/-! ## Art. 82 -/

/-- Last day of a period of `n` days that starts with an event on `inicio`: Saturdays, Sundays and
holidays are not counted, and an end on a day the service is closed moves to the next working day.

Source: LO 2/2009 [anexo] art. 82 a), b) e c) (vigor 1900-01-01). -/
def fimPrazo (inicio n : Nat) : Nat := cpaEnd pt false inicio n

/-- A later start or a longer period does not end earlier. -/
theorem fimPrazo_mono {a b n k : Nat} (h : a ≤ b) (hn : n ≤ k) : fimPrazo a n ≤ fimPrazo b k := by
  simp only [fimPrazo, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  exact roll_mono pt.opn (Nat.le_trans (addC_mono_s pt.biz h n) (addC_mono_k pt.biz b hn))

/-! ## Art. 103 -/

/-- An extension of a deadline: its length and the facts the text requires for it to be effective. -/
structure Extension where
  days : Nat
  /-- granted by the entity that ordered the process, by reasoned despacho -/
  reasonedByEntity : Bool

/-- Source: LO 2/2009 [anexo] art. 103 n.º 1 (vigor 1900-01-01). Deadline (days) for the instrutor to carry out the diligences requested by the arguido: 15, extendable by reasoned despacho of the entity that ordered the process. -/
def diligenceDeadline (ext : Option Extension) : Nat :=
  match ext with
  | some e => if e.reasonedByEntity then 15 + e.days else 15
  | none => 15

/-- Source: LO 2/2009 [anexo] art. 103 n.º 1 (vigor 1900-01-01). The diligences are done in time if the elapsed days do not exceed the deadline. -/
def diligencesInTime (elapsed : Nat) (ext : Option Extension) : Bool :=
  elapsed ≤ diligenceDeadline ext

/-- Source: LO 2/2009 [anexo] art. 103 n.º 2 (vigor 1900-01-01). The instrutor may refuse requested diligences by reasoned despacho when he finds them merely dilatory, impertinent or unnecessary, or finds the alleged facts sufficiently proved. -/
def mayRefuseDiligence (reasoned dilatory impertinent unnecessary factsSufficientlyProved : Bool) : Bool :=
  reasoned && (dilatory || impertinent || unnecessary || factsSufficientlyProved)

/-- Source: LO 2/2009 [anexo] art. 103 n.º 3 (vigor 1900-01-01). Witnesses who do not live where the process runs, if the arguido does not undertake to present them, are heard by the instrutor or by any military entity. -/
def witnessHeardByInstrutorOrMilitaryEntity (livesElsewhere arguidoPresents : Bool) : Bool :=
  livesElsewhere && !arguidoPresents

/-- Source: LO 2/2009 [anexo] art. 103 n.º 4 (vigor 1900-01-01). After the arguido's evidence ends, the instrutor may order by reasoned despacho the further diligences he considers indispensable. -/
def mayOrderFurtherDiligence (arguidoEvidenceFinished reasoned indispensable : Bool) : Bool :=
  arguidoEvidenceFinished && reasoned && indispensable

/-- An unjustified extension never lengthens the deadline; a justified one always does or keeps it. -/
theorem diligenceDeadline_ge (ext : Option Extension) : 15 ≤ diligenceDeadline ext := by
  unfold diligenceDeadline
  split
  · split <;> omega
  · omega

theorem diligenceDeadline_unreasoned (n : Nat) :
    diligenceDeadline (some ⟨n, false⟩) = 15 := by simp [diligenceDeadline]

/-- Refusal without a reasoned despacho is never allowed, whatever the grounds. -/
theorem refuse_needs_reasoning (a b c d : Bool) : mayRefuseDiligence false a b c d = false := by
  simp [mayRefuseDiligence]

/-! ## Art. 104 -/

/-- Source: LO 2/2009 [anexo] art. 104 n.º 1 (vigor 1900-01-01). The instrutor's report is due within 10 days of the end of the defence phase. -/
def reportInTime (daysSinceDefenceEnded : Nat) : Bool := daysSinceDefenceEnded ≤ 10

/-- Source: LO 2/2009 [anexo] art. 104 n.º 1 (vigor 1900-01-01). The report must state facts proved and not proved, their qualification as disciplinary infraction and the arguido's degree of guilt. -/
def reportContentComplete (provedAndNotProved qualification guilt : Bool) : Bool :=
  provedAndNotProved && qualification && guilt

/-- Source: LO 2/2009 [anexo] art. 104 n.º 2 (vigor 1900-01-01). If the instrutor finds the accusation unfounded he must propose archiving. -/
def mustProposeArchiving (accusationUnfounded : Bool) : Bool := accusationUnfounded

/-- Source: LO 2/2009 [anexo] art. 104 n.º 3 (vigor 1900-01-01). Once the report is joined, the instrutor presents it immediately to the entity that ordered the process. -/
def mustPresentImmediately (reportJoined : Bool) : Bool := reportJoined

/-- Source: LO 2/2009 [anexo] art. 104 n.º 4 (vigor 1900-01-01). If that entity finds it lacks competence to decide, it sends the process immediately to the competent entity. -/
def mustForwardToCompetentEntity (hasCompetence : Bool) : Bool := !hasCompetence

/-! ## Art. 106 -/

/-- Last day for the decision: 15 days from receipt, or from the end of the art. 105 diligences
when there were some.

Source: LO 2/2009 [anexo] art. 106 n.º 1 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c)
(vigor 1900-01-01). -/
def decisionLastDay (receiptDay : Nat) (diligencesEndDay : Option Nat) : Nat :=
  fimPrazo (diligencesEndDay.getD receiptDay) 15

/-- Source: LO 2/2009 [anexo] art. 106 n.º 2 (vigor 1900-01-01). The decision is reasoned; the reasoning may consist in agreeing with the instrutor's report. -/
def decisionReasoned (hasOwnReasons agreesWithReport : Bool) : Bool := hasOwnReasons || agreesWithReport

/-- Mandatory mentions of a punitive decision. -/
structure PunitiveContent where
  arguidoIdentified : Bool
  provedFacts : Bool
  qualificationWithLegalProvisions : Bool
  guiltCircumstances : Bool
  penalty : Bool

/-- Source: LO 2/2009 [anexo] art. 106 n.º 3 a) b) c) d) e) (vigor 1900-01-01). A punitive decision must contain at least all five mentions ("nomeadamente" allows more). -/
def punitiveDecisionComplete (c : PunitiveContent) : Bool :=
  c.arguidoIdentified && c.provedFacts && c.qualificationWithLegalProvisions && c.guiltCircumstances && c.penalty

/-- The four grounds for archiving listed in art. 106 n.º 4. -/
inductive ArchiveGround
  | lackOfProofOfGuilt
  | innocence
  | extinctionOfProceedings
  | notADisciplinaryOffence

/-- Source: LO 2/2009 [anexo] art. 106 n.º 4 (vigor 1900-01-01). An archiving decision contains the identification of the arguido, the proved facts, and its reasoning naming one of the four grounds. -/
def archivingDecisionComplete (arguidoIdentified provedFacts : Bool) (ground : Option ArchiveGround) : Bool :=
  arguidoIdentified && provedFacts && ground.isSome

/-- A punitive decision lacking any one mention is incomplete (here: the penalty). -/
theorem punitive_needs_penalty (c : PunitiveContent) (h : c.penalty = false) :
    punitiveDecisionComplete c = false := by
  simp [punitiveDecisionComplete, h]

/-- Receipt-based and diligence-based deadlines coincide in length: only the starting point moves. -/
theorem decisionLastDay_after_diligences (r e : Nat) :
    decisionLastDay r (some e) = fimPrazo e 15 := rfl

/-- Process received on 2 March 2026: the decision is due by 23 March (17 March in continuous
days). -/
theorem decisionLastDay_example :
    decisionLastDay (Date.toDays ⟨2026, 3, 2⟩) none = Date.toDays ⟨2026, 3, 23⟩ := by
  decide +kernel

/-! ## Art. 110 and 111 -/

/-- Source: LO 2/2009 [anexo] art. 110 n.º 1 (vigor 1900-01-01). The averiguações process must start within 48 hours of the instrutor being told of the despacho ordering it. -/
def averiguacoesStartInTime (hoursSinceCommunication : Nat) : Bool := hoursSinceCommunication ≤ 48

/-- Source: LO 2/2009 [anexo] art. 110 n.º 2 (vigor 1900-01-01). Duration (days) of the process from its start: 15, extendable by at most 30 days by the entity that ordered it on the instrutor's proposal. -/
def averiguacoesDuration (ext : Option Extension) (proposedByInstrutor : Bool) : Nat :=
  match ext with
  | some e => if e.reasonedByEntity && proposedByInstrutor && e.days ≤ 30 then 15 + e.days else 15
  | none => 15

/-- Source: LO 2/2009 [anexo] art. 110 n.º 2 (vigor 1900-01-01). The process may last at most 45 days. -/
theorem averiguacoesDuration_le (ext : Option Extension) (p : Bool) : averiguacoesDuration ext p ≤ 45 := by
  unfold averiguacoesDuration
  split
  · split <;> simp_all <;> omega
  · omega

/-- Day on which the 5-day period to write the short report starts: the earlier of the end of the
art. 110 n.º 2 deadline and the day on which the indícios are confirmed and the responsible person
identified.

Source: LO 2/2009 [anexo] art. 111 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c) (vigor
1900-01-01). -/
def reportTriggerDay (startDay : Nat) (duration : Nat)
    (indiciosConfirmedAndIdentifiedDay : Option Nat) : Nat :=
  match indiciosConfirmedAndIdentifiedDay with
  | some d => min d (fimPrazo startDay duration)
  | none => fimPrazo startDay duration

/-- Last day for the instrutor's short report: 5 days after the trigger.

Source: LO 2/2009 [anexo] art. 111 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c) (vigor
1900-01-01). -/
def shortReportLastDay (startDay duration : Nat) (confirmedDay : Option Nat) : Nat :=
  fimPrazo (reportTriggerDay startDay duration confirmedDay) 5

/-- Early confirmation never delays the report: it is due at the latest five days after the end of
the longest process (45 days). -/
theorem shortReport_not_after_longest (s : Nat) (ext : Option Extension) (p : Bool)
    (c : Option Nat) :
    shortReportLastDay s (averiguacoesDuration ext p) c ≤ fimPrazo (fimPrazo s 45) 5 := by
  have h := fimPrazo_mono (Nat.le_refl s) (averiguacoesDuration_le ext p)
  unfold shortReportLastDay reportTriggerDay
  refine fimPrazo_mono ?_ (Nat.le_refl 5)
  split
  · exact Nat.le_trans (Nat.min_le_right _ _) h
  · exact h

/-- Process started on 2 March 2026, without extension or early confirmation: the 15 days end on 23
March and the report is due by 30 March (22 March in continuous days). -/
theorem shortReportLastDay_example :
    shortReportLastDay (Date.toDays ⟨2026, 3, 2⟩) 15 none = Date.toDays ⟨2026, 3, 30⟩ := by
  decide +kernel

theorem shortReport_early_confirmation (s dur d : Nat) (h : d ≤ fimPrazo s dur) :
    shortReportLastDay s dur (some d) = fimPrazo d 5 := by
  simp only [shortReportLastDay, reportTriggerDay, Nat.min_eq_left h]

/-! ## Art. 118 and 119 -/

/-- Source: LO 2/2009 [anexo] art. 118 (vigor 1900-01-01). Duration (days) for the final report: 10, extendable up to a total of 30 (`requestedTotal` is the total length chosen); a total outside 10..30 is ineffective. -/
def finalReportDuration (requestedTotal : Option Nat) : Nat :=
  match requestedTotal with
  | some t => if 10 ≤ t ∧ t ≤ 30 then t else 10
  | none => 10

/-- Source: LO 2/2009 [anexo] art. 118 (vigor 1900-01-01). The final report states the diligences made, a synthesis of the facts found and the proposed measures. -/
def finalReportContentComplete (diligences factsSynthesis proposedMeasures : Bool) : Bool :=
  diligences && factsSynthesis && proposedMeasures

theorem finalReportDuration_bounds (t : Option Nat) : 10 ≤ finalReportDuration t ∧ finalReportDuration t ≤ 30 := by
  unfold finalReportDuration
  split
  · split <;> omega
  · omega

/-- Source: LO 2/2009 [anexo] art. 119 n.º 1 (vigor 1900-01-01). Within 48 hours the instrutor remits the process, including the report, to the entity that ordered it, for decision. -/
def remitInTime (hoursSinceReport : Nat) : Bool := hoursSinceReport ≤ 48

/-- Source: LO 2/2009 [anexo] art. 119 n.º 2 (vigor 1900-01-01). If after an inquérito or sindicância a disciplinary process is ordered, the former becomes the instruction phase of the latter (the arguido's rights of hearing and defence being preserved). -/
def inquiryIsInstructionPhase (isInqueritoOrSindicancia disciplinaryOrdered : Bool) : Bool :=
  isInqueritoOrSindicancia && disciplinaryOrdered

/-! ## Art. 124 and 125 -/

/-- Source: LO 2/2009 [anexo] art. 124 n.º 1 (vigor 1900-01-01). A hierarchical appeal is a written request stating its grounds. -/
def appealFormValid (written withGrounds : Bool) : Bool := written && withGrounds

/-- Addressees of the appeal (art. 124 n.º 2). -/
inductive Chief
  | cemgfa
  | branchChief (branch : Nat)

/-- Source: LO 2/2009 [anexo] art. 124 n.º 2 (vigor 1900-01-01). The appeal is addressed to the CEMGFA or to the chief of staff of the branch, as the case may be (here: by whether the appellant belongs to a branch). -/
def appealAddressee (branch : Option Nat) : Chief :=
  match branch with
  | some b => .branchChief b
  | none => .cemgfa

/-- Source: LO 2/2009 [anexo] art. 124 n.º 3 (vigor 1900-01-01). The appeal is lodged with the respondent entity within 10 days of notification of the decision. -/
def appealLodgedInTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 10

/-- Source: LO 2/2009 [anexo] art. 124 n.º 4 (vigor 1900-01-01). Each intermediate echelon may comment on the merits within 3 days of receiving the appeal. -/
def intermediateCommentInTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 3

/-- Source: LO 2/2009 [anexo] art. 125 n.º 1 (vigor 1900-01-01). The chief of staff decides within 30 days of receiving the process, and may order further inquiries if needed. -/
def appealDecisionInTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 30

/-- Source: LO 2/2009 [anexo] art. 125 n.º 1 (vigor 1900-01-01). New inquiries may be ordered only if the chief judges them necessary to find the truth. -/
def mayOrderNewInquiries (judgedNecessary : Bool) : Bool := judgedNecessary

/-- Source: LO 2/2009 [anexo] art. 125 n.º 2 (vigor 1900-01-01). No hierarchical appeal lies from a decision of a chief of staff. -/
def hierarchicalAppealAdmissible (deciderIsChiefOfStaff : Bool) : Bool := !deciderIsChiefOfStaff

/-- The decision of a hierarchical appeal (art. 125 n.º 1) is itself taken by a chief of staff, so it cannot be appealed hierarchically. -/
theorem appeal_decision_final : hierarchicalAppealAdmissible true = false := rfl

/-! ## Art. 128 to 130 -/

/-- Source: LO 2/2009 [anexo] art. 128 n.º 1 (vigor 1900-01-01). The entity decides within 30 days of receiving the revision request whether to admit it. -/
def revisionAdmissionInTime (daysSinceRequest : Nat) : Bool := daysSinceRequest ≤ 30

/-- Source: LO 2/2009 [anexo] art. 128 n.º 1 (vigor 1900-01-01). If admitted, the process is opened with an instrutor different from the first one (instrutors identified by number). -/
def newInstrutorValid (firstInstrutor newInstrutor : Nat) : Bool := firstInstrutor != newInstrutor

/-- Source: LO 2/2009 [anexo] art. 128 n.º 2 (vigor 1900-01-01). Admission must be preceded by hearing the conselho superior de disciplina of the punished soldier's branch. -/
def admissionDecisionValid (heardConselhoSuperior : Bool) : Bool := heardConselhoSuperior

/-- Calendar date `k` months after `t`, day clamped to the month's last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: LO 2/2009 [anexo] art. 129 n.º 1 (vigor 1900-01-01). Revision of the disciplinary process is admitted at any time, subject to the six-month period of n.º 2 (modelled by `revisionRequestInTime`). -/
def revisionAdmittedAnyTime : Bool := true

/-- The revision appeal is lodged within six months of the day the interested party learned of the
facts, circumstances or evidence invoked.

Source: LO 2/2009 [anexo] art. 129 n.º 2 (vigor 1900-01-01); LO 2/2009 [anexo] art. 82 b) e c)
(vigor 1900-01-01). -/
def revisionRequestInTime (knowledge request : Date) : Bool :=
  decide (request.toDays ≤ roll pt.opn (addMonths knowledge 6).toDays)

/-- Source: LO 2/2009 [anexo] art. 130 n.º 1 (vigor 1900-01-01). The revision runs as an appendix to the disciplinary process. -/
def revisionIsAppendix (runsAsAppendix : Bool) : Bool := runsAsAppendix

/-- Source: LO 2/2009 [anexo] art. 130 n.º 2 (vigor 1900-01-01). The instrutor notifies the appellant to answer in writing the accusation articles of the process under review within 10 days. -/
def revisionAnswerInTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 10

/-- Knowledge on 31 August 2025: the six months end on Saturday 28 February 2026, so the last day is
Monday 2 March. -/
theorem revision_month_end_clamp :
    revisionRequestInTime ⟨2025, 8, 31⟩ ⟨2026, 3, 2⟩ = true ∧
      revisionRequestInTime ⟨2025, 8, 31⟩ ⟨2026, 3, 3⟩ = false := by
  decide +kernel

end Law.Acts.LO_2_2009.P002
