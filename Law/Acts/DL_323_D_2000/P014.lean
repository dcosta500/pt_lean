import Law.Common

/-!
# DL 323-D/2000 (Regulamento Geral e Disciplinar dos Centros Educativos), anexo — batch 014

Articles formalized: anexo arts. 118, 120, 121, 122, 123, 128 (al. q)), 130.

Modelling choices:
* Time is counted in whole hours (`Nat`) from a common origin; the 24 h and 48 h periods of arts. 118, 120, 121
  and 123 are inclusive upper bounds ("prazo máximo").
* The 5-business-day period of art. 122 n.º 2 is modelled on a count of business days elapsed since receipt;
  which days are business days is outside the text and left to the caller.
* Disciplinary measures are split only into `repreensao` and `other`: the batch's articles only distinguish the
  reprimand (no notification duty, no communication, no registration, no appeal).
* Art. 120 n.º 2 is read literally: the 48 h appeal period runs for every appellant from the notification to the
  educando, even for the parents/defender whose n.º 1 ground is "o recebimento da comunicação".
* Art. 128 al. q): the 1 milhão de escudos threshold is kept in escudos as written (no conversion).
* Art. 122 n.º 1: when the director is not the author of the decision, the director "pode decidir"; the choice
  between director and superior is a named input.

Notes (not findings):
* `parents_window_at_least_24h`: when the centre meets both 24 h duties of art. 118, parents/defender keep at
  least 24 h of the 48 h appeal window of art. 120 n.º 2; `parents_window_can_be_24h` shows the bound is reached.
  `late_communication_bars_parents` shows that only a breach of art. 118 n.º 2 (communication after the deadline)
  can leave them with no time; the text gives no extension in that case. This is a consequence of a breach, so it
  is recorded as a note.
* Art. 121 n.º 3 counts from presentation "no centro educativo", while art. 120 n.º 2 also allows filing with
  the superior; for a filing outside the centre the start of the suspension period is not fixed by the text
  (modelled as the presentation time given by the caller).

Left out: the remaining items of art. 128 (pure competences of the conselho pedagógico); art. 130 n.º 3 (minutes
extracts, no decidable condition); art. 123 n.º 2 (who is informed, no deadline).
-/

namespace Law.Acts.DL_323_D_2000.P014

/-- Disciplinary measures, distinguished only as far as these articles need. -/
inductive Measure where
  | repreensao
  | other
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Maximum hours to notify the educando of the decision and its grounds. -/
def notifyDeadlineHours : Nat := 24

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 1 (vigor 1900-01-01). The educando must be notified (with grounds) of every measure but the reprimand. -/
def notificationRequired : Measure → Bool
  | .repreensao => false
  | .other => true

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 2 (vigor 1900-01-01). The decision (save reprimand) is communicated to parents/legal representative/de facto guardian and defender. -/
def communicationRequired : Measure → Bool
  | .repreensao => false
  | .other => true

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 3 (vigor 1900-01-01). Registration in the individual dossier is mandatory for every measure but the reprimand. -/
def registrationRequired : Measure → Bool
  | .repreensao => false
  | .other => true

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Compliance of the notification to the educando:
    `decision` and `notified` are hour stamps. -/
def notificationCompliant (m : Measure) (decision notified : Nat) : Bool :=
  !notificationRequired m || (decision ≤ notified && notified ≤ decision + notifyDeadlineHours)

/-- Source: DL 323-D/2000 [anexo] art. 118 n.º 2 (vigor 1900-01-01). Compliance of the communication to parents/defender within 24 h of the decision. -/
def communicationCompliant (m : Measure) (decision communicated : Nat) : Bool :=
  !communicationRequired m || (decision ≤ communicated && communicated ≤ decision + 24)

/-- Who may appeal (art. 120 n.º 1). -/
inductive Appellant where
  | educando
  | parentOrGuardian   -- pais, representante legal, guarda de facto
  | defensor
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 120 n.º 2 (vigor 1900-01-01). Maximum hours to file an appeal, counted from the notification to the educando. -/
def appealDeadlineHours : Nat := 48

/-- Source: DL 323-D/2000 [anexo] art. 120 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). An appeal is admissible when the measure is not a
    reprimand (n.º 4), it is in writing with stated grounds (n.º 2, n.º 3), and it is filed within 48 h of the
    notification to the educando (n.º 2). Every appellant listed in n.º 1 has standing. -/
def appealAdmissible (_who : Appellant) (m : Measure) (inWriting groundsStated : Bool)
    (notifiedEducando filed : Nat) : Bool :=
  m != .repreensao && inWriting && groundsStated &&
    notifiedEducando ≤ filed && filed ≤ notifiedEducando + appealDeadlineHours

/-- Hours left to the parents/defender between receiving the communication (art. 118 n.º 2) and the end of the
    appeal period (art. 120 n.º 2). -/
def parentsWindow (notifiedEducando communicated : Nat) : Nat :=
  notifiedEducando + appealDeadlineHours - communicated

/-- Source: DL 323-D/2000 [anexo] art. 121 n.º 1, n.º 2 (vigor 1900-01-01). Execution may start despite the possibility
    of appeal; once an appeal is filed, the deciding authority may suspend it if the summary analysis finds
    "fundamentos atendíveis" (judgment input). Returns whether execution continues. -/
def executionContinues (appealFiled fundamentosAtendiveis suspensionOrdered : Bool) : Bool :=
  !(appealFiled && fundamentosAtendiveis && suspensionOrdered)

/-- Source: DL 323-D/2000 [anexo] art. 121 n.º 3 (vigor 1900-01-01). The suspension decision must come within 24 h of the appeal's presentation. -/
def suspensionTimely (presented suspensionDecided : Nat) : Bool :=
  presented ≤ suspensionDecided && suspensionDecided ≤ presented + 24

/-- Who decides the appeal. -/
inductive Decider where
  | director
  | superiorOfDirector
  deriving DecidableEq, Repr

/-- Source: DL 323-D/2000 [anexo] art. 122 n.º 1 (vigor 1900-01-01). The superior of the director decides; when the director is not the
    author of the measure, the director may decide (`directorTakesIt`). -/
def competentDecider (directorIsAuthor directorTakesIt : Bool) : Decider :=
  if !directorIsAuthor && directorTakesIt then .director else .superiorOfDirector

/-- Source: DL 323-D/2000 [anexo] art. 122 n.º 2 (vigor 1900-01-01). The appeal is decided within 5 business days of its receipt. -/
def appealDecisionTimely (businessDaysSinceReceipt : Nat) : Bool :=
  businessDaysSinceReceipt ≤ 5

/-- Source: DL 323-D/2000 [anexo] art. 123 n.º 1 (vigor 1900-01-01). The appeal decision is notified to educando, parents/guardian and defender within 24 h. -/
def appealNotificationTimely (decided notified : Nat) : Bool :=
  decided ≤ notified && notified ≤ decided + 24

/-- Source: DL 323-D/2000 [anexo] art. 123 n.º 3 (vigor 1900-01-01). A dismissal (indeferimento) can be taken to the court. -/
def courtAppealAvailable (dismissed : Bool) : Bool := dismissed

/-- Source: DL 323-D/2000 [anexo] art. 128 q) (vigor 1900-01-01). The conselho pedagógico gives an opinion on works or acquisitions of
    value equal to or above 1 milhão de escudos (value in escudos). -/
def pedagogicalOpinionRequired (valueEscudos : Nat) : Bool :=
  1000000 ≤ valueEscudos

/-- Source: DL 323-D/2000 [anexo] art. 130 n.º 1 (vigor 1900-01-01). Ordinary meetings per month. -/
def ordinaryMeetingsPerMonth : Nat := 2

/-- Source: DL 323-D/2000 [anexo] art. 130 n.º 1 (vigor 1900-01-01). An extraordinary meeting is called by the director, on own initiative or on
    the proposal of at least two members. Returns whether the director may convene it on that basis. -/
def extraordinaryMeetingBasis (directorInitiative : Bool) (proposingMembers : Nat) : Bool :=
  directorInitiative || 2 ≤ proposingMembers

/-- Source: DL 323-D/2000 [anexo] art. 130 n.º 2 (vigor 1900-01-01). Written convocation with agenda, at least two days before the meeting
    (`daysBefore` = days between convocation and meeting). -/
def convocationValid (inWriting hasAgenda : Bool) (daysBefore : Nat) : Bool :=
  inWriting && hasAgenda && 2 ≤ daysBefore

/-! ## Theorems -/

/-- The reprimand is the single exception under all of art. 118 and art. 120 n.º 4: no duty attaches to it and
    no appeal lies against it, for any appellant and any timing. -/
theorem repreensao_no_duties_no_appeal (who : Appellant) (w g : Bool) (n f : Nat) :
    notificationRequired .repreensao = false ∧ communicationRequired .repreensao = false ∧
    registrationRequired .repreensao = false ∧ appealAdmissible who .repreensao w g n f = false := by
  simp [notificationRequired, communicationRequired, registrationRequired, appealAdmissible]

/-- If the centre respects both 24 h duties of art. 118, parents/defender keep at least 24 h to appeal. -/
theorem parents_window_at_least_24h (d n c : Nat)
    (hn : notificationCompliant .other d n = true) (hc : communicationCompliant .other d c = true) :
    24 ≤ parentsWindow n c := by
  simp [notificationCompliant, communicationCompliant, notificationRequired, communicationRequired,
    notifyDeadlineHours] at hn hc
  unfold parentsWindow appealDeadlineHours
  omega

/-- The 24 h bound is reached: immediate notification, communication at the last hour. -/
theorem parents_window_can_be_24h :
    notificationCompliant .other 0 0 = true ∧ communicationCompliant .other 0 24 = true ∧
    parentsWindow 0 24 = 24 := by decide

/-- A communication sent 48 h or more after the educando's notification (a breach of art. 118 n.º 2 if the
    notification was itself immediate) leaves the parents no time: any appeal filed after receipt is late. -/
theorem late_communication_bars_parents (n c f : Nat) (hc : n + 48 < c) (hf : c ≤ f) (w g : Bool) :
    appealAdmissible .parentOrGuardian .other w g n f = false := by
  simp [appealAdmissible, appealDeadlineHours]
  intro _ _ _
  omega

/-- The director decides only if he was not the author and takes the appeal; otherwise the superior decides. -/
theorem director_never_decides_own (t : Bool) : competentDecider true t = .superiorOfDirector := by
  cases t <;> rfl

/-- Execution is only stopped by an actual suspension following an appeal with attendable grounds. -/
theorem no_appeal_execution_continues (a s : Bool) : executionContinues false a s = true := by
  cases a <;> cases s <;> rfl

/-- The opinion threshold of art. 128 q) is monotone in the value. -/
theorem opinion_monotone (v w : Nat) (h : v ≤ w) (hv : pedagogicalOpinionRequired v = true) :
    pedagogicalOpinionRequired w = true := by
  simp [pedagogicalOpinionRequired] at *; omega

/-- A single member cannot trigger an extraordinary meeting without the director's own initiative. -/
theorem one_member_not_enough : extraordinaryMeetingBasis false 1 = false := by decide

end Law.Acts.DL_323_D_2000.P014
