import Law.Common

/-!
# DL 69/2005 (general product safety): communication duties, RAPEX notification, imports, entry into force

## Articles formalized
* 8: producer/distributor duty to inform the Instituto do Consumidor at once (n.º 1), the four mandatory items of the
  communication (n.º 2), the duty to cooperate on request (n.º 3) and the five-day information deadline, shorter in
  urgent cases (n.º 4).
* 19: notification to the Commission: serious risk via RAPEX within 10 days of the measure, 3 days when urgent action
  is required (n.º 1, 5); non-serious risk with a restrictive measure within 15 days (n.º 2); n.º 6 statement of reasons.
* 21: Instituto do Consumidor reply to the Commission within 45 days, 20 days when the notification requires urgent
  action (n.º 3-4); prior communication of measures "sempre que possível" save special legislation (n.º 2).
* 22: products made in Portugal: information to the Commission within 15 days.
* 23: suspension of release by customs (n.º 1, 3) and the three-day opinion of the market-control body (n.º 2).
* 24: lifting of the suspension (n.º 1 a-b) and the duty to report release into free circulation (n.º 2).
* 33: entry into force 30 days after publication (publication date 2005-03-17 from the DB header).

## Modelling choices and readings
* Days are day numbers (`Nat`); a deadline of `k` days from trigger `t` is met by an act on day `≤ t + k`. The statute
  does not say whether the days are calendar or business days; the counting rule is left to the caller by using
  abstract day numbers. For art. 33 calendar days are used and the 30th day after publication is the first day in force.
* Judgment facts ("deva ter conhecimento", "risco grave", "acção urgente", "sempre que possível", "suspeitas") are
  `Bool` inputs.
* 8 n.º 1 "de imediato" has no number: it is a deadline of 0 extra days from the moment of knowledge.
* 8 n.º 4: the urgent shorter deadline is "pode ser fixado"; it is an optional input, capped at 5 days.
* 21 n.º 3 and 22 do not state what starts the period (receipt of the notification is the natural reading);
  the trigger day is an input.
* 23 n.º 3 is read as a second, independent trigger of the n.º 1 suspension (similarity to a product already notified
  in RAPEX or subject to a Commission decision), not requiring the absence of a notification.
* 24 n.º 1 b): silence of the market-control body lifts the suspension only when it is "por não dispor de toda a
  informação". Silence for any other reason is not covered by art. 24 (the suspension then stays, under our model);
  `silence_other_reason_keeps` makes this explicit. This is a gap in the text, recorded as a note, not a finding.
* 24 n.º 1 b) means that, when the body lacks information, the suspension falls after 3 days even though the product
  was suspect (`lack_of_info_releases`): a deliberate policy choice, not an inconsistency.

## Findings
None.

## Left out
The cooperation content of 8 n.º 3 beyond the deadline, 19 n.º 3-4 and 21 n.º 1 a-b (form and responsibilities),
21 n.º 1 c) (choice of measures). Art. 28 (competence of ASAE) is triaged.
-/

namespace Law.Acts.DL_69_2005.P007

open Law

/-! ## Article 8 -/

/-- Source: DL 69/2005 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Duty to notify the Instituto do Consumidor: the
producer or distributor knows or should know, as a professional, that a product it placed on the market carries
risks incompatible with the general safety obligation. -/
def mustNotify (placedOnMarket knowsOrShouldKnow riskIncompatible : Bool) : Bool :=
  placedOnMarket && knowsOrShouldKnow && riskIncompatible

/-- Source: DL 69/2005 [corpo] art. 8 n.º 1 (vigor 1900-01-01). "de imediato": notification on the day of knowledge. -/
def notifiedInTime (knowledgeDay notifyDay : Nat) : Bool := notifyDay ≤ knowledgeDay

/-- Contents of the art. 8 communication. -/
structure Communication where
  productIdentified : Bool
  riskDescribed : Bool
  traceabilityInfo : Bool
  measuresDescribed : Bool

/-- Source: DL 69/2005 [corpo] art. 8 n.º 2 a)-d) (vigor 1900-01-01). The communication must contain all four items. -/
def Communication.complete (c : Communication) : Bool :=
  c.productIdentified && c.riskDescribed && c.traceabilityInfo && c.measuresDescribed

/-- Source: DL 69/2005 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Deadline (days) to supply the information requested by
the competent body: at most five days; in urgent cases a shorter deadline may be fixed. -/
def infoDeadline (urgent : Bool) (fixed : Option Nat) : Nat :=
  match urgent, fixed with
  | true, some k => min k 5
  | _, _ => 5

/-- Source: DL 69/2005 [corpo] art. 8 n.º 3-4 (vigor 1900-01-01). Cooperation duty met for a request: information,
including professional secrets, supplied within the deadline. -/
def cooperationMet (requestDay supplyDay : Nat) (urgent : Bool) (fixed : Option Nat) : Bool :=
  supplyDay ≤ requestDay + infoDeadline urgent fixed

theorem infoDeadline_le_five (u : Bool) (f : Option Nat) : infoDeadline u f ≤ 5 := by
  cases u <;> cases f <;> simp [infoDeadline, Nat.min_le_right]

/-- A fixed deadline only matters in urgent cases: outside urgency the five days always apply. -/
theorem infoDeadline_nonurgent (f : Option Nat) : infoDeadline false f = 5 := by
  cases f <;> rfl

/-! ## Article 19 -/

/-- Outcome of the risk assessment under art. 18. -/
inductive RiskClass | serious | notSerious
  deriving DecidableEq, Repr

/-- Source: DL 69/2005 [corpo] art. 19 n.º 1, 2, 5 (vigor 1900-01-01). Deadline (days from the adoption of the measure)
for notifying the Commission, or `none` when no notification is due: serious risk via RAPEX, 10 days, or 3 when the
Instituto do Consumidor concludes urgent action is required; non-serious risk only when a measure restricting
marketing or imposing withdrawal/recall is taken or kept, 15 days. -/
def notificationDeadline (r : RiskClass) (urgentRapex restrictiveMeasure : Bool) : Option Nat :=
  match r with
  | .serious => some (if urgentRapex then 3 else 10)
  | .notSerious => if restrictiveMeasure then some 15 else none

/-- Source: DL 69/2005 [corpo] art. 19 n.º 1, 2, 5 (vigor 1900-01-01). Notification sent on `day` is timely. -/
def notificationTimely (r : RiskClass) (urgentRapex restrictiveMeasure : Bool) (measureDay day : Nat) : Bool :=
  match notificationDeadline r urgentRapex restrictiveMeasure with
  | some k => day ≤ measureDay + k
  | none => true

/-- Source: DL 69/2005 [corpo] art. 19 n.º 6 (vigor 1900-01-01). A non-serious-risk notification must state the reasons
clearly and completely. -/
def notificationContentOk (r : RiskClass) (reasonsStated : Bool) : Bool :=
  match r with
  | .serious => true
  | .notSerious => reasonsStated

/-- Graded deadlines: urgent serious < serious < non-serious; the graver the risk, the shorter the time. -/
theorem notification_graded :
    notificationDeadline .serious true false = some 3 ∧
    notificationDeadline .serious false false = some 10 ∧
    notificationDeadline .notSerious false true = some 15 := ⟨rfl, rfl, rfl⟩

/-- Serious risk is always notified, whatever measure is taken; non-serious risk only with a restrictive measure. -/
theorem serious_always_notified (u m : Bool) : (notificationDeadline .serious u m).isSome = true := rfl

theorem notSerious_needs_measure (u : Bool) : notificationDeadline .notSerious u false = none := rfl

/-! ## Article 21 -/

/-- Source: DL 69/2005 [corpo] art. 21 n.º 3-4 (vigor 1900-01-01). Deadline for the Instituto do Consumidor to reply to
the Commission on measures taken: 45 days, 20 when the notification received requires urgent action. -/
def replyDeadline (urgent : Bool) : Nat := if urgent then 20 else 45

/-- Source: DL 69/2005 [corpo] art. 21 n.º 3-4 (vigor 1900-01-01). Reply sent on `day` is timely. -/
def replyTimely (urgent : Bool) (triggerDay day : Nat) : Bool := day ≤ triggerDay + replyDeadline urgent

/-- Source: DL 69/2005 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Prior communication of the measures to the Instituto do
Consumidor is due when possible, except for products whose safety requirements are in special legislation. -/
def priorCommunicationDue (possible specialLegislation : Bool) : Bool := possible && !specialLegislation

theorem urgent_reply_shorter : replyDeadline true < replyDeadline false := by decide

/-! ## Article 22 -/

/-- Source: DL 69/2005 [corpo] art. 22 (vigor 1900-01-01). For a notified product made in Portugal, the Instituto do
Consumidor informs the Commission (producer, distributors, measures) within 15 days. -/
def portugueseProductInfoTimely (madeInPortugal : Bool) (triggerDay day : Nat) : Bool :=
  !madeInPortugal || day ≤ triggerDay + 15

/-! ## Articles 23-24 -/

/-- Source: DL 69/2005 [corpo] art. 23 n.º 1, 3 (vigor 1900-01-01). Customs suspends release: suspect characteristics
with no Commission notification or decision (n.º 1), or characteristics similar to products already notified in RAPEX
or subject to a Commission decision (n.º 3). -/
def suspendEntry (suspect noNotificationOrDecision similarToNotified : Bool) : Bool :=
  (suspect && noNotificationOrDecision) || similarToNotified

/-- Source: DL 69/2005 [corpo] art. 23 n.º 2 (vigor 1900-01-01). The market-control body's opinion is due within three
days of the suspension. -/
def opinionTimely (suspensionDay day : Nat) : Bool := day ≤ suspensionDay + 3

/-- What the market-control body did within three days of the suspension. -/
inductive BodyResponse
  | noSeriousRisk          -- communicated that the product has no serious risk
  | seriousRisk            -- communicated a serious risk / measures
  | silentLackOfInfo       -- no communication because it lacks the information
  | silentOther            -- no communication for another reason
  deriving DecidableEq, Repr

/-- Source: DL 69/2005 [corpo] art. 24 n.º 1 a)-b) (vigor 1900-01-01). The suspension is lifted when, within three days,
the body states there is no serious risk, or makes no statement because it lacks the information to confirm
non-compliance. -/
def suspensionLifted : BodyResponse → Bool
  | .noSeriousRisk => true
  | .silentLackOfInfo => true
  | _ => false

/-- Source: DL 69/2005 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Release into free circulation must be reported to the
market-control body and to the Commission. -/
def mustReportRelease (releasedIntoFreeCirculation : Bool) : Bool := releasedIntoFreeCirculation

/-- A suspect product is released after three days whenever the body lacks the information. -/
theorem lack_of_info_releases : suspensionLifted .silentLackOfInfo = true := rfl

/-- Silence for any other reason is not a ground for lifting under art. 24 (gap in the text). -/
theorem silence_other_reason_keeps : suspensionLifted .silentOther = false := rfl

/-- Only a communicated serious risk or unexplained silence keeps the suspension. -/
theorem kept_iff (r : BodyResponse) :
    suspensionLifted r = false ↔ (r = .seriousRisk ∨ r = .silentOther) := by
  cases r <;> simp [suspensionLifted]

/-- The n.º 3 trigger reaches products not shown to be suspect. -/
theorem similarity_alone_suspends : suspendEntry false false true = true := rfl

/-! ## Article 33 -/

/-- Source: DL 69/2005 [corpo] art. 33 (vigor 1900-01-01). Publication date of the act (DR n.º 54/2005, Série I-A). -/
def publication : Date := ⟨2005, 3, 17⟩

/-- Source: DL 69/2005 [corpo] art. 33 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2005, 4, 16⟩ := by decide +kernel

end Law.Acts.DL_69_2005.P007
