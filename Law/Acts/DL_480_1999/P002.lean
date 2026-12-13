import Law.Common

/-!
# CPT (DL 480/1999, anexo): suspensão de despedimento subsequente a auto de inspeção (art. 186.º-S)

## Articles formalized
186.º-S (n.ºs 1 to 5): when the Ministério Público must bring the procedimento cautelar, and the deadlines of n.º 4.

## Modelling choices and readings
* Dates are `Law.Date`. "Entre a data de notificação ... e o trânsito em julgado" is read as a closed interval: a
  dismissal on the day of notification or on the day of the trânsito em julgado is inside it. If the decision has not
  yet transited (`transito = none`) the interval is open-ended.
* n.º 1 ("intenta") and n.º 2 ("interpõe oficiosamente") are both duties of the MP; they are encoded as one
  predicate `mpMustFile`. n.º 2 only adds that knowledge "por qualquer meio" is enough.
* n.º 3 extends n.º 2 to the case where the person receiving the activity alleges that the contract ended during the
  period of n.º 1; it is an alternative trigger (`allegedEnd`), the alleged end being a fact stated by that person.
* n.º 4: the two days run from the MP's knowledge of the dismissal, the five days of the ACT from the request;
  both are nominal (last day = trigger + n), general counting rules are not applied.
* n.º 5 (subsidiary regime of arts. 33.º-A to 40.º-A "com as necessárias adaptações") is only recorded as the range
  of applicable articles; adaptations are not decidable.
* The auto itself (art. 15.º-A of Lei 107/2009) and the action of recognition are outside this batch.

## Findings
None.

## Left out
Art. 201 (remission to Lei 107/2009) is in the triage file. The content of the procedimento cautelar (arts. 33.º-A ff.).
-/

namespace Law.Acts.DL_480_1999.P002

open Law

/-- Facts of a dismissal following an inspection report presuming an employment contract. -/
structure Case where
  /-- Date the employer was notified of the auto de inspeção (art. 15.º-A n.º 1 Lei 107/2009). -/
  notificationOfAuto : Date
  /-- Date the judgment in the action recognising the contract became final, if it has. -/
  transito : Option Date
  /-- Date of the dismissal. -/
  dismissal : Date

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 1 (vigor 2019-10-09). The dismissal lies between the notification of the auto and the trânsito em julgado (closed interval, open-ended if not yet final). -/
def dismissalInWindow (c : Case) : Prop :=
  c.notificationOfAuto ≤ c.dismissal ∧
  match c.transito with
  | none => True
  | some t => c.dismissal ≤ t

instance (c : Case) : Decidable (dismissalInWindow c) := by
  unfold dismissalInWindow
  cases h : c.transito <;> simp <;> infer_instance

/-- Source: DL 480/1999 [anexo] art. 186-S n.os 1, 2 and 3 (vigor 2019-10-09). The MP must bring the procedimento cautelar de suspensão de despedimento (art. 5.º-A c)): when the dismissal is in the window (n.º 1, n.º 2 if it learns of it by any means), or when the beneficiary of the activity alleges that the contract ended during the window (n.º 3). -/
def mpMustFile (c : Case) (allegedEndInWindow : Bool) : Prop :=
  dismissalInWindow c ∨ allegedEndInWindow = true

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 4 (vigor 2019-10-09). The dismissal occurred before the ACT's participação (art. 15.º-A n.º 3 Lei 107/2009) was received. -/
def dismissalBeforeParticipacao (dismissal participacaoReceived : Date) : Prop :=
  dismissal < participacaoReceived

instance (a b : Date) : Decidable (dismissalBeforeParticipacao a b) := by
  unfold dismissalBeforeParticipacao; infer_instance

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 4 (vigor 2019-10-09). Last day for the MP to ask the ACT to send the participação: two days after learning of the dismissal. -/
def requestDeadline (knowledgeOfDismissal : Date) : Date := knowledgeOfDismissal.addDays 2

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 4 (vigor 2019-10-09). Last day for the ACT to send the participação with all evidence: five days after the request. -/
def actDeadline (request : Date) : Date := request.addDays 5

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 4 (vigor 2019-10-09). The MP request to the ACT is on time if made no later than two days after knowledge of the dismissal. -/
def requestOnTime (knowledge request : Date) : Prop := request ≤ requestDeadline knowledge

instance (a b : Date) : Decidable (requestOnTime a b) := by
  unfold requestOnTime; infer_instance

/-- Source: DL 480/1999 [anexo] art. 186-S n.º 5 (vigor 2019-10-09). Articles of the CPT whose regime applies subsidiarily (33.º-A to 40.º-A, with adaptations). -/
def subsidiaryRegime (artNum : Nat) : Prop := 33 ≤ artNum ∧ artNum ≤ 40

instance (n : Nat) : Decidable (subsidiaryRegime n) := by
  unfold subsidiaryRegime; infer_instance

/-- A dismissal on the notification day itself triggers the duty. -/
theorem same_day_triggers (d : Date) :
    dismissalInWindow ⟨d, none, d⟩ := by
  simp [dismissalInWindow]
  exact Nat.le_refl _

/-- A dismissal after the trânsito em julgado is outside the window, so n.º 1 does not apply to it. -/
theorem after_transito_not_in_window (n t d : Date) (h : t < d) :
    ¬ dismissalInWindow ⟨n, some t, d⟩ := by
  simp only [dismissalInWindow]
  intro ⟨_, h2⟩
  have h1 : t.key < d.key := h
  have h3 : d.key ≤ t.key := h2
  omega

/-- A dismissal before the notification is outside the window. -/
theorem before_notification_not_in_window (n d : Date) (t : Option Date) (h : d < n) :
    ¬ dismissalInWindow ⟨n, t, d⟩ := by
  simp only [dismissalInWindow]
  intro ⟨h1, _⟩
  have h2 : d.key < n.key := h
  have h3 : n.key ≤ d.key := h1
  omega

/-- n.º 3 makes the duty independent of the window: an alleged end suffices. -/
theorem alleged_end_triggers (c : Case) : mpMustFile c true := Or.inr rfl

end Law.Acts.DL_480_1999.P002
