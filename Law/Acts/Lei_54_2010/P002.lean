import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 54/2010 (Lei da Rádio), batch 002: right of reply (arts. 60 to 63), criminal and contra-ordenação regime
(arts. 65 to 78)

## Articles formalized
* art. 60 (listening to the record of the broadcast: 24/48 h, suspension of the reply period).
* art. 61 (who may exercise reply/rectification, 20 days, force majeure, formalities, 300-word cap, content limits).
* art. 62 (refusal grounds and procedure, invitation to cut, 10-day court recourse, summary court procedure,
  broadcast after a decision).
* art. 63 (how and when the reply is broadcast).
* art. 65 (criminal liability for acts by radio: who answers, one-third reduction for editorial responsibles).
* art. 66 (illegal radio activity), art. 68 (attack on freedom of programming and information).
* art. 69 (coima frames, classes a) to d), local-coverage and negligence reductions).
* art. 70 (accessory sanctions), art. 71 (special attenuation and dispensation), art. 73 (revocation of licences),
  art. 74 (suspension of execution, caution), art. 75 (abbreviated procedure), art. 78 (split of coima revenue).

## Modelling choices and readings
* Instants are whole hours since an arbitrary origin (`Nat`); a day is 24 h. Calendar dates use `Law.Date`.
  Day counts (20, 10 days) are read as consecutive calendar days, the statute not saying otherwise; the 20 days of
  art. 61 n.º 1 start on the day after the broadcast and end with the end of the 20th day.
* Art. 62 n.º 3: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The other reading: the application may be filed
  during the judicial holidays, so they are not equated to Sundays.
* "Dia útil" is a caller-supplied predicate `Date → Bool` (`addWorkingDays`) or a `Bool` input.
* Art. 60 n.º 2: the suspended time runs from the request until 24 h after the record was provided; the remaining
  time is preserved (`listeningSuspensionHours`). The hours added are added to the end of the 20-day period.
* Art. 61 n.º 1: the request is the delivery of the text (art. 61 n.º 3), so one instant `submittedAt` is tested.
  Heirs and legal representatives are treated alike as legitimate (`Claimant.legitimate`), and the same persons
  may demand the listening (art. 60 n.º 1 refers to art. 61 n.º 1).
* Art. 62 n.º 1 and 2: grounds that cannot be cured (untimely, no standing, manifestly unfounded) allow refusal
  at once; when the only defect is a breach of art. 61 n.º 4 or 5, the responsible must first invite the interested
  party to cut within 48 h, and may refuse the whole text only if that was not done. Read so, the refusal that
  follows an invitation can come after the 24 h of n.º 1 (which then bind the notice or the invitation).
  The 24 h of art. 62 n.º 6 (via art. 63 n.º 1) are counted from the receipt of the decision.
* Art. 62 n.º 3: the 10 days run from the refusal, or from the end of the legal period if the responsible was silent
  (the caller supplies that date).
* Art. 63 n.º 1: the 24 h do not apply when art. 62 n.º 1 or 2 is engaged (`art62Engaged`).
* Art. 65: art. 65 only decides who may be held liable (the penal types themselves are in the Código Penal). n.º 4
  and n.º 3 are read as exclusive ("só estas", "responde quem"), so in an unconsented broadcast only the person
  who determined it answers.
* Art. 69: money in cents. Reductions "para um terço" (local services, n.º 2) and "a metade" (negligence, n.º 3)
  are exact fractions of the limits and compose (n.º 3 reduces "os limites previstos nos números anteriores");
  `Frame` stores limits over a denominator so that no rounding rule is invented. Art. 71 n.º 1 a) applies
  RGCO art. 18 n.º 3 (DL 433/1982 [corpo] art. 18 n.º 3: both limits halved); art. 71 n.º 1 b) reduces by one third
  (limits times 2/3). Frames of attenuation compose with n.º 2 and 3 of art. 69.
* Art. 69 n.º 1: each incriminated provision is an `Infraction` (article, number, and for art. 54 n.º 1 and
  art. 60 n.º 1 the "parte"); the `cessão` that does not meet art. 4 n.º 9 and 10 is read as breach of those numbers.
* Art. 70 n.º 5 counts suspension measures applied in the three years before the act, whether or not their
  execution was suspended (art. 74), since the text speaks of "aplicação".
* Art. 73 n.º 1 a): the exceptions ("salvo autorização devidamente fundamentada, caso fortuito ou de força maior")
  are read as covering both the failure to start and the two-month silence. The art. 25 n.º 1 start period is a
  parameter (a date).
* Facts left to judgment (gravity and guilt, reasonable expectation, manifest lack of grounds, "relação directa e
  útil", "desprimorosas") are `Bool` inputs.

## Findings
* `art70_n3_art30_limb_unreachable`: depends on the reading. Art. 70 n.º 3 makes the suspension of
  the right of antena available for the breach of «nos n.os 2 e 3 do artigo 30.º, quando cometida no
  exercício do direito de antena, e no n.º 2 do artigo 54.º, punida nos termos da alínea c) do n.º 1
  do artigo anterior»; but art. 69 n.º 1 d) puts art. 30 n.ºs 2 and 3 in class d), not c).
  - «punida nos termos da alínea c)» qualifies both breaches: the art. 30 limb can never apply, and
    only art. 54 n.º 2 can trigger the sanction;
  - it qualifies only the last one, art. 54 n.º 2, which is in fact in class c): the art. 30 limb
    applies without that condition. Art. 70 n.º 2 says of the same breaches of art. 30 «punida nos
    termos da alínea d)». No defect. Nor is there one if "alínea c)" is a slip for "alínea d)".

## Left out
* Art. 60 n.º 1 payment of the cost of the support (no formula); art. 68 n.º 2 (civil liability is not prejudiced).
* Art. 62 n.º 4 appeal "com efeito meramente devolutivo" is `decisionExecutableDespiteAppeal`; the ERC route of n.º 3
  is only mentioned. Art. 65 n.º 1 and the penal types themselves; art. 77 (triaged).
-/

namespace Law.Acts.Lei_54_2010.P002

open Law
open Law.Prazos (passaFimEmJuizo)

/-! ## Calendar helpers -/

/-- `t` plus `n` calendar months, the day clamped to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` minus `n` calendar years, the day clamped to the length of the target month. -/
def minusYears (t : Date) (n : Nat) : Date :=
  ⟨t.y - n, t.m, min t.d (Date.daysInMonth (t.y - n) t.m)⟩

/-- First working day strictly after `d` (looking at most `fuel` days ahead). -/
def nextWorkingDay (wd : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | fuel + 1 => if wd (d.addDays 1) then d.addDays 1 else nextWorkingDay wd (d.addDays 1) fuel

/-- The date `n` working days after `d`, `wd` telling which dates are working days. -/
def addWorkingDays (wd : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addWorkingDays wd (nextWorkingDay wd d 366) n

/-! ## Right of reply and rectification: arts. 60 to 63 -/

/-- Who asks: the holder, a legal representative, an heir, or somebody else. -/
inductive Claimant
  | holder | legalRepresentative | heir | other
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Only the holder, his legal representative or the heirs may request reply or rectification. -/
def Claimant.legitimate : Claimant → Bool
  | .holder | .legalRepresentative | .heir => true
  | .other => false

/-- Source: Lei 54/2010 [corpo] art. 60 n.º 1 (vigor 1900-01-01). Hours allowed to provide the record of the broadcast and its copy: 24 if the request was made on a working day, otherwise 48. -/
def listeningDeadlineHours (requestOnWorkingDay : Bool) : Nat :=
  if requestOnWorkingDay then 24 else 48

/-- Source: Lei 54/2010 [corpo] art. 60 n.º 1 (vigor 1900-01-01). The record is provided in time when it is provided no later than the request plus the deadline in hours; only a legitimate claimant may demand it. -/
def listeningProvidedInTime (c : Claimant) (requestOnWorkingDay : Bool) (requestAt providedAt : Nat) : Bool :=
  c.legitimate && providedAt ≤ requestAt + listeningDeadlineHours requestOnWorkingDay

/-- Source: Lei 54/2010 [corpo] art. 60 n.º 2 (vigor 1900-01-01). Hours of suspension of the reply period: from the request until 24 h after the record was provided. -/
def listeningSuspensionHours (requestAt providedAt : Nat) : Nat := providedAt + 24 - requestAt

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Exclusive end instant of the period "nos 20 dias seguintes à emissão", counted from the broadcast hour, extended by the hours the period was suspended (art. 60 n.º 2, art. 61 n.º 2). -/
def exerciseDeadline (emissionAt suspendedHours : Nat) : Nat :=
  (emissionAt / 24 + 21) * 24 + suspendedHours

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Hours of the period of art. 61 n.º 1 that stay suspended because of a request to listen (art. 60 n.º 2): only a request made while the period runs suspends it. -/
def suspendedByListening (emissionAt requestAt providedAt : Nat) : Nat :=
  if requestAt < exerciseDeadline emissionAt 0 then listeningSuspensionHours requestAt providedAt else 0

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 2 (vigor 1900-01-01). The period is suspended while force majeure prevents the persons of n.º 1 from acting; `forceMajeureHours` is that duration. -/
def exerciseDeadlineFull (emissionAt requestAt providedAt forceMajeureHours : Nat) : Nat :=
  exerciseDeadline emissionAt (suspendedByListening emissionAt requestAt providedAt + forceMajeureHours)

/-- Text of a reply or rectification, as delivered to the responsible for the broadcast. -/
structure ReplyText where
  claimant : Claimant
  submittedAt : Nat
  signedAndIdentified : Bool
  receiptProved : Bool
  invokesRight : Bool
  words : Nat
  directUsefulRelation : Bool
  disproportionatelyDerogatory : Bool
  criminalOrCivilLiability : Bool

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Timely and legitimate: requested by a legitimate claimant before the end of the 20-day period (plus suspensions). -/
def requestTimely (r : ReplyText) (deadline : Nat) : Bool :=
  r.claimant.legitimate && r.submittedAt < deadline

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 3 (vigor 1900-01-01). Formalities: signed and author identified, delivered by a procedure proving receipt, expressly invoking the right or the provisions. -/
def formalitiesOk (r : ReplyText) : Bool :=
  r.signedAndIdentified && r.receiptProved && r.invokesRight

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 4 (vigor 1900-01-01). Word limit: 300 words, or the number of words of the original item if greater. -/
def wordLimit (originalWords : Nat) : Nat := max 300 originalWords

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 4 (vigor 1900-01-01). Content limited to what has a direct and useful relation with the references and within the word limit. -/
def lengthAndRelationOk (r : ReplyText) (originalWords : Nat) : Bool :=
  r.directUsefulRelation && r.words ≤ wordLimit originalWords

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 5 (vigor 1900-01-01). No disproportionately derogatory expressions nor expressions involving criminal or civil liability. -/
def expressionsOk (r : ReplyText) : Bool :=
  !r.disproportionatelyDerogatory && !r.criminalOrCivilLiability

/-- Source: Lei 54/2010 [corpo] art. 61 n.º 5 (vigor 1900-01-01). Criminal or civil liability for the content of the reply falls only on its author. -/
def answersForReplyContent (isAuthor : Bool) : Bool := isAuthor

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Grounds on which a reply may be refused. -/
structure RefusalGrounds where
  untimely : Bool
  noStanding : Bool
  manifestlyUnfounded : Bool
  breachesArt61n4or5 : Bool

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 1 (vigor 1900-01-01). A ground that cannot be cured: untimely, from a person without standing, or manifestly unfounded. -/
def incurableGround (g : RefusalGrounds) : Bool :=
  g.untimely || g.noStanding || g.manifestlyUnfounded

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Where the text breaches art. 61 n.º 4 or 5, the responsible must invite the interested party to eliminate the passages within 48 h; the whole text may be refused only if that invitation was made and the passages were not eliminated. -/
def mayRefuseWholeText (g : RefusalGrounds) (invited eliminatedWithin48h : Bool) : Bool :=
  incurableGround g || (g.breachesArt61n4or5 && invited && !eliminatedWithin48h)

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 1 (vigor 1900-01-01). The refusal, with its grounds, is informed in writing within 24 h of receipt of the text. -/
def refusalNoticeValid (receivedAt noticeAt : Nat) (inWriting withGrounds : Bool) : Bool :=
  inWriting && withGrounds && noticeAt ≤ receivedAt + 24

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 2 (vigor 1900-01-01). The invitation to cut is made within the 24 h of n.º 1 and gives 48 h; this is the last instant for the cut. -/
def invitationValid (receivedAt invitedAt : Nat) : Bool := invitedAt ≤ receivedAt + 24

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Last instant for the interested party to eliminate the passages after an invitation. -/
def eliminationDeadline (invitedAt : Nat) : Nat := invitedAt + 48

/-- Last day to go to the court of the domicile: 10 days after the refusal, or after the end of the
legal period if the right was not satisfied.
Source: Lei 54/2010 [corpo] art. 62 n.º 3 (vigor 1900-01-01). -/
def courtRecourseDeadline (refusalOrTerm : Date) : Date :=
  passaFimEmJuizo (refusalOrTerm.addDays 10)

/-- The ten days end on 24 July 2025, in the judicial holidays. -/
example : courtRecourseDeadline ⟨2025, 7, 14⟩ = ⟨2025, 9, 1⟩ := by decide +kernel

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 3 (vigor 1900-01-01). Recourse to the court is timely when filed from that date up to the last day. -/
def courtRecourseTimely (refusalOrTerm filed : Date) : Bool :=
  refusalOrTerm ≤ filed && filed ≤ courtRecourseDeadline refusalOrTerm

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 4 (vigor 1900-01-01). The contestation is due within two working days of the notification, and the decision within two working days of the contestation. -/
def contestationTimely (wd : Date → Bool) (notified contested : Date) : Bool :=
  notified ≤ contested && contested ≤ addWorkingDays wd notified 2

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 4 (vigor 1900-01-01). The decision is due within two working days after the contestation. -/
def decisionTimely (wd : Date → Bool) (contested decided : Date) : Bool :=
  contested ≤ decided && decided ≤ addWorkingDays wd contested 2

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 4 (vigor 1900-01-01). An appeal against the decision has merely devolutive effect: it does not stop the decision from being executed. -/
def decisionExecutableDespiteAppeal : Bool := true

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 5 (vigor 1900-01-01). Only documentary evidence, all attached to the initial petition or to the contestation. -/
def evidenceAdmitted (documentary attachedToPetitionOrContestation : Bool) : Bool :=
  documentary && attachedToPetitionOrContestation

/-- Source: Lei 54/2010 [corpo] art. 62 n.º 6 (vigor 1900-01-01). After a successful claim the reply is broadcast within the 24 h of art. 63 n.º 1 (counted from the decision) with the mention that it is made by judicial or ERC decision. -/
def broadcastAfterDecisionOk (decisionAt broadcastAt : Nat) (mentionsDecision : Bool) : Bool :=
  broadcastAt ≤ decisionAt + 24 && mentionsDecision

/-- Whether a reply is a mere comment, or points out an inexactitude or factual error. -/
inductive Comment
  | none | pointsOutError | other
  deriving DecidableEq, Repr

/-- How a reply or rectification is broadcast. -/
structure Transmission where
  startedAt : Nat
  free : Bool
  sameProgramme : Bool
  equivalentSlot : Bool
  times : Nat
  readByAnnouncer : Bool
  easilyPerceived : Bool
  extraAudio : Bool
  commentBeforeOrAfter : Comment

/-- The broadcast item that gave rise to the reply. -/
structure Reference where
  sameProgrammePossible : Bool
  times : Nat
  usedSimilarAudio : Bool

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Broadcast starts within 24 h after receipt of the text, unless art. 62 n.º 1 or 2 applies (`art62Engaged`). -/
def startsInTime (receivedAt : Nat) (art62Engaged : Bool) (t : Transmission) : Bool :=
  art62Engaged || t.startedAt ≤ receivedAt + 24

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 2 (vigor 1900-01-01). Free of charge, in the same programme or, if that is not possible, at an equivalent hour. -/
def placementOk (ref : Reference) (t : Transmission) : Bool :=
  t.free && (t.sameProgramme || (!ref.sameProgrammePossible && t.equivalentSlot))

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 3 (vigor 1900-01-01). Broadcast as many times as the reference. -/
def repetitionsOk (ref : Reference) (t : Transmission) : Bool := t.times == ref.times

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 4 (vigor 1900-01-01). Read by an announcer so as to be easily perceived; other audio only if the reference used a similar technique. -/
def readingOk (ref : Reference) (t : Transmission) : Bool :=
  t.readByAnnouncer && t.easilyPerceived && (!t.extraAudio || ref.usedSimilarAudio)

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 5 (vigor 1900-01-01). No comment before or after, except to point out an inexactitude or factual error. -/
def commentOk (t : Transmission) : Bool :=
  t.commentBeforeOrAfter == .none || t.commentBeforeOrAfter == .pointsOutError

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 5 (vigor 1900-01-01). A comment that points out an error or inexactitude may itself give rise to a new reply (art. 59 n.º 1 and 2). -/
def mayTriggerNewReply (c : Comment) : Bool := c == .pointsOutError

/-- Source: Lei 54/2010 [corpo] art. 63 n.º 1 (vigor 1900-01-01). All of art. 63 n.º 1 to 5 holds. -/
def transmissionCompliant (receivedAt : Nat) (art62Engaged : Bool) (ref : Reference) (t : Transmission) : Bool :=
  startsInTime receivedAt art62Engaged t && placementOk ref t && repetitionsOk ref t && readingOk ref t && commentOk t

/-- The holder always keeps at least the 24 h after the record is provided (art. 60 n.º 2). -/
theorem holder_has_24h_after_record (emissionAt requestAt providedAt : Nat)
    (hreq : requestAt < exerciseDeadline emissionAt 0) (hp : requestAt ≤ providedAt) :
    providedAt + 24 < exerciseDeadline emissionAt (suspendedByListening emissionAt requestAt providedAt) := by
  unfold suspendedByListening
  rw [if_pos hreq]
  simp only [listeningSuspensionHours, exerciseDeadline] at *
  omega

/-- The word limit is never below 300 nor below the original; it is 300 exactly when the original has at most 300. -/
theorem wordLimit_spec (o : Nat) : 300 ≤ wordLimit o ∧ o ≤ wordLimit o ∧ (wordLimit o = 300 ↔ o ≤ 300) := by
  simp only [wordLimit, Nat.max_def]; split <;> omega

/-- The broadcaster gains up to 48 h on a non-working day, so a request made on Friday evening can be answered on
Sunday evening: the 24 h of art. 60 n.º 1 are not "one day" for everybody. -/
theorem listening_window_doubles : listeningDeadlineHours false = 2 * listeningDeadlineHours true := by decide

/-! ## Criminal liability: arts. 65, 66, 68 -/

/-- Persons who may be held liable under art. 65. -/
inductive Role65
  | speaker
  | editorialResponsible (couldOppose opposed : Bool)
  | technician (awarenessDemandable : Bool)
  deriving DecidableEq, Repr

/-- Facts of the broadcast relevant to art. 65. -/
structure Facts65 where
  unconsented : Bool
  reproducedOrOpinion : Bool
  incitement : Bool
  journalisticJustification : Bool

/-- Source: Lei 54/2010 [corpo] art. 65 n.º 3 (vigor 1900-01-01). Only the identified speaker answers for correctly reproduced statements or opinions, unless they incite hatred or a crime and the broadcast has no journalistic justification. -/
def speakerOnly (f : Facts65) : Bool :=
  f.reproducedOrOpinion && !(f.incitement && !f.journalisticJustification)

/-- Source: Lei 54/2010 [corpo] art. 65 n.º 4 (vigor 1900-01-01). In an unconsented broadcast, the one who determined the transmission answers. -/
def unconsentedLiable (determinedTransmission : Bool) : Bool := determinedTransmission

/-- Source: Lei 54/2010 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The editorial responsibles of art. 33 answer only if they did not oppose, being able to; n.º 5: technicians do not answer if awareness of the criminal character could not be required; n.º 3 and 4 restrict the others (read as exclusive). -/
def art65Allows (f : Facts65) : Role65 → Bool
  | .speaker => !f.unconsented
  | .editorialResponsible couldOppose opposed =>
      !f.unconsented && !speakerOnly f && couldOppose && !opposed
  | .technician aw => !f.unconsented && !speakerOnly f && aw

/-- Source: Lei 54/2010 [corpo] art. 65 n.º 2 (vigor 1900-01-01). Penalties of the legal types are reduced by one third in their limits for the editorial responsibles; `lo`, `hi` become `2 lo / 3` and `2 hi / 3` (returned as numerators over 3). -/
def reducedByThird (lo hi : Nat) : Nat × Nat := (2 * lo, 2 * hi)

/-- Source: Lei 54/2010 [corpo] art. 65 n.º 2 (vigor 1900-01-01). The reduction applies to the editorial responsibles that answer under n.º 2. -/
def penaltyReduced (f : Facts65) : Role65 → Bool
  | .editorialResponsible c o => art65Allows f (.editorialResponsible c o)
  | _ => false

/-- A sentence in prison (months) or in fine (days). -/
inductive Sentence
  | prison (months : Nat)
  | fine (days : Nat)
  deriving DecidableEq, Repr

/-- Maximum prison term (months) and fine (days) of an "até ... ou ..." frame. -/
structure PenaltyFrame where
  maxPrisonMonths : Nat
  maxFineDays : Nat
  deriving DecidableEq, Repr

/-- A sentence lies within the frame. -/
def PenaltyFrame.admits (p : PenaltyFrame) : Sentence → Bool
  | .prison m => m ≤ p.maxPrisonMonths
  | .fine d => d ≤ p.maxFineDays

/-- Source: Lei 54/2010 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Prison up to 3 years or fine up to 320 days. -/
def illegalRadioFrame : PenaltyFrame := ⟨36, 320⟩

/-- Source: Lei 54/2010 [corpo] art. 66 n.º 3 (vigor 1900-01-01). Practising radio without habilitation, which includes activity by an entity other than the licensed one and defiance of a revocation decision. -/
def illegalRadio (habilitated otherEntityThanLicensed defiesRevocation : Bool) : Bool :=
  !habilitated || otherEntityThanLicensed || defiesRevocation

/-- Source: Lei 54/2010 [corpo] art. 66 n.º 2 (vigor 1900-01-01). Goods used in the illegal activity are forfeited to the State, saving the rights of third parties in good faith. -/
def forfeitedToState (usedInIllegalActivity thirdPartyRightInGoodFaith : Bool) : Bool :=
  usedInIllegalActivity && !thirdPartyRightInGoodFaith

/-- Source: Lei 54/2010 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Prison up to 2 years or fine up to 240 days. -/
def attackFreedomFrame : PenaltyFrame := ⟨24, 240⟩

/-- Source: Lei 54/2010 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Agent or official of the State or a public entity acting in his functions: prison up to 3 years or fine up to 320 days. -/
def attackFreedomOfficialFrame : PenaltyFrame := ⟨36, 320⟩

/-- Source: Lei 54/2010 [corpo] art. 68 n.º 1 (vigor 1900-01-01). The offence: preventing or disturbing a programme service or seizing or damaging necessary materials, outside the cases allowed by law and intending to attack freedom of programming or information, when no heavier penalty applies under the penal law; the official of n.º 3 gets the higher frame. -/
def art68Frame (disturbsOrSeizes outsideLegalCases intendsToAttackFreedom heavierPenaltyElsewhere isOfficialActing : Bool) :
    Option PenaltyFrame :=
  if disturbsOrSeizes && outsideLegalCases && intendsToAttackFreedom && !heavierPenaltyElsewhere then
    some (if isOfficialActing then attackFreedomOfficialFrame else attackFreedomFrame)
  else none

/-- A technician without demandable awareness is never liable, whatever the facts. -/
theorem technician_not_liable_without_awareness (f : Facts65) : art65Allows f (.technician false) = false := by
  simp [art65Allows]

/-- A broadcast of an opinion by an identified speaker shields the editorial responsible, unless it incites hatred
or crime without journalistic justification: then the responsible answers if he could oppose and did not. -/
theorem responsible_shield_and_exception :
    art65Allows ⟨false, true, false, false⟩ (.editorialResponsible true false) = false ∧
    art65Allows ⟨false, true, true, false⟩ (.editorialResponsible true false) = true ∧
    art65Allows ⟨false, true, true, true⟩ (.editorialResponsible true false) = false := by decide

/-- An official gets a strictly higher frame than a private person (art. 68 n.º 3 against n.º 1), and the same
frame as the illegal exercise of radio (art. 66 n.º 1). -/
theorem official_frame_higher :
    attackFreedomFrame.maxPrisonMonths < attackFreedomOfficialFrame.maxPrisonMonths ∧
    attackFreedomFrame.maxFineDays < attackFreedomOfficialFrame.maxFineDays ∧
    attackFreedomOfficialFrame = illegalRadioFrame := by decide

/-! ## Contra-ordenações: arts. 69 to 71 -/

/-- The four classes of art. 69 n.º 1. -/
inductive CoimaClass
  | a | b | c | d
  deriving DecidableEq, Repr

/-- Limits of a coima in cents divided by `den`: `min / den` to `max / den`. Keeping the denominator avoids any
rounding the statute does not prescribe. -/
structure Frame where
  min : Int
  max : Int
  den : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 a) (vigor 1900-01-01). 1 250 € to 12 500 €. -/
def frameA : Frame := ⟨125000, 1250000, 1⟩
/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 b) (vigor 1900-01-01). 3 000 € to 30 000 €. -/
def frameB : Frame := ⟨300000, 3000000, 1⟩
/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 c) (vigor 1900-01-01). 3 750 € to 25 000 €. -/
def frameC : Frame := ⟨375000, 2500000, 1⟩
/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 d) (vigor 1900-01-01). 10 000 € to 100 000 €. -/
def frameD : Frame := ⟨1000000, 10000000, 1⟩

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 (vigor 1900-01-01). The base frame of each class. -/
def baseFrame : CoimaClass → Frame
  | .a => frameA | .b => frameB | .c => frameC | .d => frameD

/-- Multiply both limits by `num / den'`. -/
def Frame.scale (f : Frame) (num den : Nat) : Frame :=
  ⟨f.min * num, f.max * num, f.den * den⟩

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 2 e n.º 3 (vigor 1900-01-01). Local-coverage programme services: limits reduced to one third; negligence is punishable with limits halved; both reductions apply together. -/
def coimaFrame (cls : CoimaClass) (localCoverage negligent : Bool) : Frame :=
  let f := baseFrame cls
  let f := if localCoverage then f.scale 1 3 else f
  if negligent then f.scale 1 2 else f

/-- Source: Lei 54/2010 [corpo] art. 71 n.º 1 (vigor 1900-01-01). Special attenuation: classes a) to c) apply RGCO art. 18 n.º 3 (both limits halved); class d) has the limits reduced by one third (times 2/3). -/
def attenuatedFrame (cls : CoimaClass) (f : Frame) : Frame :=
  match cls with
  | .d => f.scale 2 3
  | _ => f.scale 1 2

/-- Source: Lei 54/2010 [corpo] art. 71 n.º 1 (vigor 1900-01-01). The frame that applies given local coverage, negligence and special attenuation (`attenuated` when the general law's conditions for special attenuation hold). -/
def applicableFrame (cls : CoimaClass) (localCoverage negligent attenuated : Bool) : Frame :=
  let f := coimaFrame cls localCoverage negligent
  if attenuated then attenuatedFrame cls f else f

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 (vigor 1900-01-01). A coima (in cents) lies within a frame. -/
def Frame.admits (f : Frame) (x : Cents) : Bool :=
  decide (f.min ≤ x * f.den) && decide (x * f.den ≤ f.max)

/-- A provision whose breach is a contra-ordenação: article, number (0 when the article is cited whole) and
"parte" (1 first, 2 second; 0 when not distinguished). -/
inductive Infraction
  | prov (art num part : Nat)
  | art32n2g
  | feesUnpaid
  | thirdPartyOperation
  deriving DecidableEq, Repr

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 a) (vigor 1900-01-01). Class a): art. 9 n.º 4, art. 24 n.º 3, art. 32 n.º 2 g), art. 82 n.º 1, the first part of art. 54 n.º 1, and the deadline and mention of art. 62 n.º 6. -/
def classA : Infraction → Bool
  | .art32n2g => true
  | .prov art num part =>
      (art == 9 && num == 4) || (art == 24 && num == 3) || (art == 82 && num == 1) ||
      (art == 54 && num == 1 && part == 1) || (art == 62 && num == 6)
  | _ => false

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 b) (vigor 1900-01-01). Class b): art. 41 n.º 1, arts. 42 and 43, art. 47 n.º 2. -/
def classB : Infraction → Bool
  | .prov art num _ => (art == 41 && num == 1) || art == 42 || art == 43 || (art == 47 && num == 2)
  | _ => false

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 c) (vigor 1900-01-01). Class c): art. 7 n.os 2 and 3, art. 33 n.os 2 and 4, art. 34, art. 37 n.º 2, arts. 38 and 39, art. 40 n.os 2 to 7, art. 53 n.º 5, art. 55 n.º 1, art. 58 n.os 1 to 3, art. 63, activity before paying the art. 14 n.º 1 fees, the second part of art. 54 n.º 1, art. 54 n.º 2, and the deadline of art. 60 n.º 1. -/
def classC : Infraction → Bool
  | .feesUnpaid => true
  | .prov art num part =>
      (art == 7 && (num == 2 || num == 3)) || (art == 33 && (num == 2 || num == 4)) || art == 34 ||
      (art == 37 && num == 2) || art == 38 || art == 39 || (art == 40 && 2 ≤ num && num ≤ 7) ||
      (art == 53 && num == 5) || (art == 55 && num == 1) || (art == 58 && 1 ≤ num && num ≤ 3) ||
      art == 63 || (art == 54 && num == 1 && part == 2) || (art == 54 && num == 2) ||
      (art == 60 && num == 1 && part == 1)
  | _ => false

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 d) (vigor 1900-01-01). Class d): art. 3, art. 4 n.os 3 to 6 (and the `cessão` failing n.os 9 and 10), arts. 10, 11, 15, 16, 25, art. 26 n.os 1 and 2, art. 30 n.os 2 and 3, art. 31 n.º 1, arts. 35 and 36, art. 37 n.º 1, art. 76 n.º 3, denial of the right of art. 60 n.º 1, and operation of the programme service by third parties. -/
def classD : Infraction → Bool
  | .thirdPartyOperation => true
  | .prov art num part =>
      art == 3 || (art == 4 && ((3 ≤ num && num ≤ 6) || num == 9 || num == 10)) || art == 10 || art == 11 ||
      art == 15 || art == 16 || art == 25 || (art == 26 && (num == 1 || num == 2)) ||
      (art == 30 && (num == 2 || num == 3)) || (art == 31 && num == 1) || art == 35 || art == 36 ||
      (art == 37 && num == 1) || (art == 76 && num == 3) || (art == 60 && num == 1 && part == 2)
  | _ => false

/-- Source: Lei 54/2010 [corpo] art. 69 n.º 1 (vigor 1900-01-01). The class of a contra-ordenação, if the provision is listed. -/
def classOf (i : Infraction) : Option CoimaClass :=
  if classA i then some .a else if classB i then some .b else if classC i then some .c
  else if classD i then some .d else none

/-- Source: Lei 54/2010 [corpo] art. 71 n.º 2 (vigor 1900-01-01). Only class a) contra-ordenações may be dispensed from the coima, when the Código Penal conditions for dispensing the penalty hold (`penalCodeConditions`). -/
def dispensedFromCoima (cls : CoimaClass) (penalCodeConditions : Bool) : Bool :=
  cls == .a && penalCodeConditions

/-- Source: Lei 54/2010 [corpo] art. 71 n.º 1 b) (vigor 1900-01-01). With special attenuation of a class d) contra-ordenação the licence suspension may be left undecreed; for classes a) to c) there is no accessory suspension at all (art. 70 n.º 1). -/
def suspensionMayBeWaived (cls : CoimaClass) (attenuated : Bool) : Bool := cls == .d && attenuated

/-- The four classes a) to d) never share a provision: the listing of art. 69 n.º 1 is a partition. -/
theorem classes_disjoint (i : Infraction) :
    ¬(classA i = true ∧ classB i = true) ∧ ¬(classA i = true ∧ classC i = true) ∧
    ¬(classA i = true ∧ classD i = true) ∧ ¬(classB i = true ∧ classC i = true) ∧
    ¬(classB i = true ∧ classD i = true) ∧ ¬(classC i = true ∧ classD i = true) := by
  cases i with
  | prov art num part =>
    simp only [classA, classB, classC, classD, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
      decide_eq_true_eq]
    omega
  | art32n2g => simp [classA, classB, classC, classD]
  | feesUnpaid => simp [classA, classB, classC, classD]
  | thirdPartyOperation => simp [classA, classB, classC, classD]

/-- Every reduced or attenuated frame is non-empty: its minimum never exceeds its maximum. -/
theorem frame_nonempty (cls : CoimaClass) (l n a : Bool) :
    (applicableFrame cls l n a).min ≤ (applicableFrame cls l n a).max := by
  cases cls <;> cases l <;> cases n <;> cases a <;> decide

/-- The denominators are never zero, so every limit is a genuine amount. -/
theorem frame_den_pos (cls : CoimaClass) (l n a : Bool) : 0 < (applicableFrame cls l n a).den := by
  cases cls <;> cases l <;> cases n <;> cases a <;> decide

/-- Class c) has a higher minimum but a lower maximum than class b): its frame lies inside the frame of class b),
so the letters are not an order of severity. -/
theorem frame_c_inside_b : frameB.min < frameC.min ∧ frameC.max < frameB.max := by decide

/-- Local coverage and negligence together give one sixth of the limits, which for class a) puts the minimum at
208,33… €: no whole number of cents is the minimum, so the lowest coima that can be imposed depends on a rounding
rule the statute does not give (20 833 cents is below the minimum, 20 834 is within). -/
theorem local_negligent_minimum_not_whole_cents :
    (coimaFrame .a true true).admits 20833 = false ∧ (coimaFrame .a true true).admits 20834 = true := by decide

/-- The attenuated class d) minimum (6 666,67 €) is above the maximum of class b) with local coverage and negligence
together (5 000 €): attenuation never brings a d) infraction down to the level of a lightly punished b) one. -/
theorem attenuated_d_above_local_negligent_b :
    (applicableFrame .b true true false).max * (applicableFrame .d false false true).den <
      (applicableFrame .d false false true).min * (applicableFrame .b true true false).den := by decide

/-! ## Accessory sanctions: art. 70 -/

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 1 (vigor 1900-01-01). Suspension of the licence of the programme service where the infraction was committed, for no more than 30 days, for class b) and d) infractions, having regard to gravity and guilt (`gravityAndGuiltJustify`). -/
def licenceSuspensionPermitted (cls : CoimaClass) (gravityAndGuiltJustify : Bool) (days : Nat) : Bool :=
  (cls == .b || cls == .d) && gravityAndGuiltJustify && days ≤ 30

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 2 (vigor 1900-01-01). For breach of art. 30 n.os 2 and 3 punished under alínea d): suspension of the broadcasts where the infraction occurred, up to 30 days, except advertising broadcasts (governed by the Código da Publicidade). -/
def broadcastSuspensionPermitted (i : Infraction) (gravityAndGuiltJustify : Bool) (days : Nat) (advertising : Bool) : Bool :=
  (match i with | .prov 30 2 _ | .prov 30 3 _ => true | _ => false) && classOf i == some .d &&
  gravityAndGuiltJustify && days ≤ 30 && !advertising

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 3 (vigor 1900-01-01). Suspension of the right of antena for 3 to 12 months (at least 6 on recidivism), for breach of art. 30 n.os 2 and 3 committed in the exercise of the right of antena, and of art. 54 n.º 2, in both cases "punida nos termos da alínea c) do n.º 1 do artigo anterior" (read literally: `classOf i = some .c`). -/
def antenaSuspensionPermitted (i : Infraction) (inAntena gravityAndGuiltJustify recidivist : Bool) (months : Nat) : Bool :=
  ((match i with | .prov 30 2 _ | .prov 30 3 _ => inAntena | .prov 54 2 _ => true | _ => false)) &&
  classOf i == some .c && gravityAndGuiltJustify && 3 ≤ months && months ≤ 12 && (!recidivist || 6 ≤ months)

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 4 (vigor 1900-01-01). Publicity of the condemning decision, as set by the competent entity, may be added when a coima is applied for breach of arts. 10, 11, art. 26 n.os 1 and 2, art. 30 n.os 2 and 3, and arts. 35 to 37. -/
def publicationPermitted (i : Infraction) (coimaApplied : Bool) : Bool :=
  coimaApplied &&
  match i with
  | .prov art num _ =>
      art == 10 || art == 11 || (art == 26 && (num == 1 || num == 2)) ||
      (art == 30 && (num == 2 || num == 3)) || (35 ≤ art && art ≤ 37)
  | _ => false

/-- Number of suspension measures (dates of their application) in the three years before `act`. -/
def suspensionsInThreeYears (applied : List Date) (act : Date) : Nat :=
  (applied.filter fun d => minusYears act 3 ≤ d && d < act).length

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 5 (vigor 1900-01-01). A class d) infraction committed through a programme service that had two licence suspensions applied in the three years before the act entails (mandatory) revocation of the licence. -/
def revocationMandatory (cls : CoimaClass) (applied : List Date) (act : Date) : Bool :=
  cls == .d && 2 ≤ suspensionsInThreeYears applied act

/-- Source: Lei 54/2010 [corpo] art. 70 n.º 6 (vigor 1900-01-01). The contentious appeal of an accessory sanction suspends it until the decision becomes final: it is enforceable only if not appealed or already final. -/
def accessorySanctionEnforceable (appealed finalDecision : Bool) : Bool := !appealed || finalDecision

/-- Finding that depends on the reading. If «punida nos termos da alínea c)» qualifies both
breaches, the art. 30 limb of art. 70 n.º 3 is dead letter: art. 30 n.ºs 2 and 3 are punished under
alínea d) of art. 69 n.º 1, never under alínea c), so the suspension of the right of antena cannot
be applied for them; only art. 54 n.º 2 can trigger it. No defect if those words qualify only art.
54 n.º 2. -/
theorem art70_n3_art30_limb_unreachable :
    (∀ part inAntena j r m, antenaSuspensionPermitted (.prov 30 2 part) inAntena j r m = false) ∧
    (∀ part inAntena j r m, antenaSuspensionPermitted (.prov 30 3 part) inAntena j r m = false) ∧
    antenaSuspensionPermitted (.prov 54 2 0) false true false 3 = true := by
  refine ⟨?_, ?_, by decide⟩ <;> intro part inAntena j r m <;>
    simp [antenaSuspensionPermitted, classOf, classA, classB, classC, classD]

/-- Accessory suspensions are limited to 30 days and need class b) or d). -/
theorem licence_suspension_bounds (cls : CoimaClass) (j : Bool) (days : Nat)
    (h : licenceSuspensionPermitted cls j days = true) : days ≤ 30 ∧ (cls = .b ∨ cls = .d) := by
  cases cls <;> simp_all [licenceSuspensionPermitted]

/-- A recidivist's antena suspension is never shorter than 6 months. -/
theorem antena_recidivist_min (i : Infraction) (inA j : Bool) (m : Nat)
    (h : antenaSuspensionPermitted i inA j true m = true) : 6 ≤ m ∧ m ≤ 12 := by
  simp [antenaSuspensionPermitted] at h
  omega

/-! ## Revocation, suspension of execution: arts. 73 and 74 -/

/-- Source: Lei 54/2010 [corpo] art. 73 n.º 1 a) (vigor 1900-01-01). The licensed service did not start by the deadline of art. 25 n.º 1 (`startDeadline`). -/
def notStartedInTime (startDeadline : Date) (actualStart : Option Date) (asOf : Date) : Bool :=
  match actualStart with
  | some s => decide (startDeadline < s)
  | none => decide (startDeadline < asOf)

/-- Source: Lei 54/2010 [corpo] art. 73 n.º 1 a) (vigor 1900-01-01). No broadcasts for more than two months. -/
def silentMoreThanTwoMonths (lastBroadcast resumedOrAsOf : Date) : Bool :=
  decide (addMonths lastBroadcast 2 < resumedOrAsOf)

/-- Source: Lei 54/2010 [corpo] art. 73 n.º 1 (vigor 1900-01-01). The ERC determines revocation when: a) the service did not start in time or was silent for more than two months, unless duly justified authorization, fortuitous event or force majeure; b) another entity runs the service; c) the operator is insolvent. -/
def revocationRequired (notStarted silent authorised fortuitousOrForceMajeure otherEntity insolvent : Bool) : Bool :=
  ((notStarted || silent) && !authorised && !fortuitousOrForceMajeure) || otherEntity || insolvent

/-- Source: Lei 54/2010 [corpo] art. 73 n.º 2 (vigor 1900-01-01). The ERC may revoke on the third conviction for a class d) infraction in the same programme service within a period of at most three years. -/
def revocationOptionalThirdConviction (convictions : List Date) : Bool :=
  convictions.any fun latest =>
    3 ≤ (convictions.filter fun d => minusYears latest 3 ≤ d && d ≤ latest).length

/-- Source: Lei 54/2010 [corpo] art. 74 n.º 1 (vigor 1900-01-01). Execution of a licence suspension may be suspended for 3 months to 1 year when the operator has not been sanctioned for a contra-ordenação for at least one year and the ERC can reasonably expect the purpose to be attained. -/
def executionMaySuspend (lastSanction : Option Date) (decision : Date) (reasonableExpectation : Bool) (months : Nat) : Bool :=
  (match lastSanction with
   | none => true
   | some d => decide (d ≤ minusYears decision 1)) &&
  reasonableExpectation && 3 ≤ months && months ≤ 12

/-- Source: Lei 54/2010 [corpo] art. 74 n.º 2 (vigor 1900-01-01). The good-conduct caution is between 1 000 € and 15 000 € (the amount within the range depends on the duration and the coverage). -/
def cautionWithinRange (cents : Cents) : Bool := decide (100000 ≤ cents) && decide (cents ≤ 1500000)

/-- Source: Lei 54/2010 [corpo] art. 74 n.º 3 (vigor 1900-01-01). The suspension of execution is always revoked if, during its period, a class d) contra-ordenação is committed (`dInfractions` are their dates; the period begins at `start` and lasts `months`). -/
def executionRevoked (start : Date) (months : Nat) (dInfractions : List Date) : Bool :=
  dInfractions.any fun d => decide (start ≤ d) && decide (d ≤ addMonths start months)

/-- Source: Lei 54/2010 [corpo] art. 74 n.º 4 (vigor 1900-01-01). Revocation makes the suspended licence suspension be served. -/
def mustServeSuspension (revoked : Bool) : Bool := revoked

/-- Source: Lei 54/2010 [corpo] art. 74 n.º 4 (vigor 1900-01-01). Revocation forfeits the caution, if one was posted. -/
def cautionForfeited (revoked cautionPosted : Bool) : Bool := revoked && cautionPosted

/-- Art. 70 n.º 5 and art. 73 n.º 2 are independent triggers: three class d) convictions without any suspension
engage only art. 73 n.º 2 (optional); two suspensions followed by a class d) infraction engage only art. 70 n.º 5
(mandatory), even if the earlier suspensions were for class b) infractions; and a service with both histories is
caught by both, where the mandatory rule prevails over the optional one. -/
theorem revocation_triggers_independent :
    revocationOptionalThirdConviction [⟨2024, 1, 10⟩, ⟨2024, 8, 1⟩, ⟨2025, 2, 3⟩] = true ∧
    revocationMandatory .d [] ⟨2025, 2, 3⟩ = false ∧
    revocationMandatory .d [⟨2023, 5, 1⟩, ⟨2024, 6, 1⟩] ⟨2025, 2, 3⟩ = true ∧
    revocationOptionalThirdConviction [⟨2025, 2, 3⟩] = false := by decide

/-- The 3-year window of art. 73 n.º 2 is closed at both ends: convictions exactly three years apart count,
one day further do not. -/
theorem third_conviction_window :
    revocationOptionalThirdConviction [⟨2022, 3, 1⟩, ⟨2023, 3, 1⟩, ⟨2025, 3, 1⟩] = true ∧
    revocationOptionalThirdConviction [⟨2022, 2, 28⟩, ⟨2023, 3, 1⟩, ⟨2025, 3, 1⟩] = false := by decide

/-- A suspended execution cannot be granted to an operator sanctioned within the last year. -/
theorem no_suspension_after_recent_sanction :
    executionMaySuspend (some ⟨2025, 6, 2⟩) ⟨2026, 6, 1⟩ true 6 = false ∧
    executionMaySuspend (some ⟨2025, 6, 1⟩) ⟨2026, 6, 1⟩ true 6 = true := by decide

/-! ## Abbreviated procedure and revenue: arts. 75 and 78 -/

/-- Source: Lei 54/2010 [corpo] art. 75 n.º 1 (vigor 1900-01-01). The abbreviated procedure applies to breaches of art. 40 n.º 3 and to any case where the ERC has a recording or other automated record of the facts. -/
def abbreviatedProcedureApplies (breachOfArt40n3 ercHasRecording : Bool) : Bool :=
  breachOfArt40n3 || ercHasRecording

/-- Source: Lei 54/2010 [corpo] art. 75 n.º 1 (vigor 1900-01-01). The notification must state the facts, the legal norms violated, the applicable sanctions and the period for the defence. -/
def notificationComplete (facts norms sanctions defencePeriod : Bool) : Bool :=
  facts && norms && sanctions && defencePeriod

/-- Source: Lei 54/2010 [corpo] art. 75 n.º 2 (vigor 1900-01-01). Last day for the written defence: 10 days after the notification. -/
def defenceDeadline (notified : Date) : Date := notified.addDays 10

/-- Source: Lei 54/2010 [corpo] art. 75 n.º 2 (vigor 1900-01-01). A defence in writing, filed within 10 days of the notification, indicating the evidence to produce. -/
def defenceTimely (notified filed : Date) (inWriting : Bool) : Bool :=
  inWriting && notified ≤ filed && filed ≤ defenceDeadline notified

/-- Source: Lei 54/2010 [corpo] art. 78 (vigor 1900-01-01). State share (60 %) of the coima revenue, in the units of `Law.scaled` (cents times milli-percent). -/
def stateShare (coima : Cents) : Int := scaled coima 60000

/-- Source: Lei 54/2010 [corpo] art. 78 (vigor 1900-01-01). ERC share (40 %) of the coima revenue, in the units of `Law.scaled`. -/
def ercShare (coima : Cents) : Int := scaled coima 40000

/-- The two shares add up to the whole coima (100 % = 100 000 milli-percent): nothing is left unallocated. -/
theorem shares_exhaust (coima : Cents) : stateShare coima + ercShare coima = scaled coima 100000 := by
  simp only [stateShare, ercShare, scaled]; omega

end Law.Acts.Lei_54_2010.P002
