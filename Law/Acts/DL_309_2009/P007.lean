import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 309/2009 (procedure for classifying immovable cultural property, ZEP, PPS) — batch 007

## Articles formalized
Articles formalized (context `corpo`): 7, 8, 9, 17, 22, 25, 26, 28, 34, 42, 45, 51, 52, 68, 69, 72, 78.

## Modelling choices and readings
* Periods are counted from the date of the trigger that the article names, on `calendario`:
  - the periods in days of the procedure (arts. 7, 8, 17, 22, 26, 28, 34, 45, 52 and 68) are working
    days. The act has no rule of its own, and the Código do Procedimento Administrativo applies: DL
    4/2015 [anexo] art. 87 c), `workingDays`. The 120 days of art. 34 too: only a period of more
    than six months includes the Saturdays, Sundays and holidays (al. d));
  - the duties to report what was already licensed (arts. 51 n.º 3 and 69 n.º 1) follow the Código
    Civil, art. 279: "15 dias" are two weeks (al. d)), and an end on a Sunday or holiday passes to
    the next working day (al. e)), `reportDeadline`;
  - the periods in months and years (arts. 42 and 72 n.º 3) and the fixed date of art. 78 n.º 2 pass
    the end by the same al. e). They are limits set on the calendar and not in working days, and the
    Código Civil is the general rule for the periods and terms fixed by law (art. 296). The other
    reading: DL 4/2015 [anexo] art. 87 d) and f) apply, and an end on a Saturday passes too.
* The dilação of DL 4/2015 [anexo] art. 88, for interested parties who live outside the mainland, is
  not modelled. Whether it delays the start of the periods of arts. 7 n.º 4, 26 and 45 n.º 3 depends
  on the reading: art. 88 n.º 1 speaks of «prazos fixados na lei», and these are fixed by IGESPAR
  within limits of the law; n.º 5 excludes the acts made by electronic means.
* The limits of 10 and 45 days (art. 7 n.º 4) and of 30 days (arts. 26 and 45 n.º 3) are about the
  length of the period that IGESPAR fixes, so they do not depend on the dates. The period fixed is
  then counted in working days.
* Art. 7 n.º 2: a) (request to correct, once only) applies when the defect is curable, b) (liminary rejection) when it
  is not ("insusceptível de suprimento ou correcção"); curability is a `Bool` input.
* Art. 7 n.º 4 / art. 8: the opening decision is suspended from the request until the applicant
  supplies the elements. The working days in between (`suspendedWorkingDays`) are added to the 60 of
  art. 8 n.º 1. Because art. 7 n.º 5 lets the applicant ask for an extension of the correction
  period with no cap stated, the decision deadline has no upper bound in the text (note, not a
  finding).
* Art. 8 n.º 2: the extension "por igual período" (60 more days) needs both the need to define a provisional ZEP and a
  reasoned dispatch (two `Bool` inputs).
* Art. 9 n.º 3 and art. 25 n.º 2 use the same threshold "superior a 10" (owners for deemed notification, interested
  parties for public consultation); `art9_art25_same_threshold` shows the two numeric tests coincide.
* Art. 34 is read together with Lei 107/2001 art. 24 n.º 5 (read from the DB): after the mora is denounced the
  Administration must decide "em idêntico prazo" (60 days), under lapse. N.º 1 lets that period be extended up to
  120 days after the denunciation. Two readings of n.º 3 are encoded (`lapseDayCoordinated`, `lapseDayLiteral`).
* Art. 42: "18 meses" is `addMonths publication 18` (same day, clipped to the month end), and the
  next working day if that one is a Sunday or holiday.
* Art. 51 (version in force 2024-03-04): the binding prior opinion is required when every condition of n.º 1 holds and
  none of the exceptions of n.º 2 applies; each exception's own conditions are separate `Bool` fields.
* Art. 68 n.º 3: an opinion not issued within 60 days is deemed favourable; an opinion issued later does not undo the
  tacit favourable opinion (reading of "findo o qual se considera o parecer como favorável").
* Art. 72 n.º 3 and art. 78 n.º 2: entry into force 2010-01-01 (art. 79, read from the DB) and the
  fixed date 2013-06-30; both rules are spent today. 30 June 2013 is a Sunday, so the decision may
  come on Monday. The other reading: n.º 3 makes the procedure lapse without a decision "até à data
  referida", which would be the Sunday itself.

## Notes (not findings)
* Art. 51 (2024 wording) names "Património Cultural, I. P." while art. 52, which challenges that same opinion, still
  names "IGESPAR, I. P."; art. 52 was not updated. Harmless naming lag.
* Art. 9 n.º 3 "ou o seu o número" is a typo in the text.

## Findings
* `literal_no_extension_differs_from_lei107`, `literal_extension_never_adds_time`,
  `coordinated_extension_can_add_time`: depends on the reading. Art. 34 n.º 3 says that «Após o
  prazo de 120 dias ou após a prorrogação previstos no n.º 1, considera-se que o procedimento
  caducou»; n.º 1 only has the 120 days as the «limite máximo» of an extension. Lei 107/2001 art. 24
  n.º 5 requires a decision within 60 days of the denunciation of the mora, «em idêntico prazo, sob
  pena de caducidade do procedimento», and does not mention an extension.
  - literal: the 120 days also run without an extension, so the procedure lapses at day 120 and not
    at day 60, against the law, and an extension can never add time;
  - coordinated with the law: 60 days without an extension, and up to 120 only with one, which then
    adds time. No defect.

## Left out
Art. 9 n.º 2 and art. 45 n.º 5 (publication in the 2.ª série, encoded only as the publication branch), art. 22 n.º 2,
art. 25 n.º 4, art. 68 n.º 1, 2, 4, art. 52 n.º 1, 2, art. 72 n.º 2, art. 78 n.º 4 — content of documents, competence
or descriptive duties with no decidable condition.
-/

namespace Law.Acts.DL_309_2009.P007

open Law
open Law.Prazos (calendario ccEnd cpaEnd addMonths passaFim)

/-! ## Periods -/

/-- The last of `days` working days after `start`, in the administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def workingDays (start : Date) (days : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false start.toDays days)

/-- The last day to report an act already done.
Source: DL 47344/1966 [anexo] art. 279 b), d) e e) (vigor 1900-01-01). -/
def reportDeadline (act : Date) (days : Nat) : Date :=
  Date.ofDays (ccEnd calendario act.toDays days)

/-- The working days after `start` until `finish`, included. -/
def workingDaysBetween (start finish : Date) : Nat :=
  ((List.range (finish.toDays - start.toDays)).filter
    fun i => calendario.biz (start.toDays + 1 + i)).length

/-! ## Art. 7 — checking the initial application -/

/-- Source: DL 309/2009 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Days, from receipt of the application, for IGESPAR (with the regional culture directorate) to check it is complete; the art. 7 n.º 2 outcome and the n.º 3 conference must also fall within it. -/
def verificationDays : Nat := 20

inductive VerificationOutcome
  | conforming
  | requestCorrection   -- art. 7 n.º 2 a)
  | rejectLiminarly     -- art. 7 n.º 2 b)
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Outcome of the check: a non-conforming application is sent back for correction (a) only if the defect is curable and no request was made before ("por uma única vez"); an incurable defect gives liminary rejection (b). A curable defect after the single request was used leads to rejection ("sob pena de indeferimento"). -/
def verificationOutcome (conforming curable : Bool) (priorRequests : Nat) : VerificationOutcome :=
  if conforming then .conforming
  else if curable && priorRequests == 0 then .requestCorrection
  else .rejectLiminarly

/-- Source: DL 309/2009 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Last day to check the
application received on `receipt`. -/
def verificationDeadline (receipt : Date) : Date := workingDays receipt verificationDays

/-- Source: DL 309/2009 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The optional preparatory conference
must be convened within the art. 7 n.º 1 period. -/
def conferenceTimely (receipt convened : Date) : Bool :=
  decide (convened ≤ verificationDeadline receipt)

/-- Received on 6 January 2025: 20 consecutive days would end on 26 January. -/
example : verificationDeadline ⟨2025, 1, 6⟩ = ⟨2025, 2, 3⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The period IGESPAR fixes for the applicant to correct or complete the application must be between 10 and 45 days. -/
def validCorrectionPeriod (p : Nat) : Bool := 10 ≤ p && p ≤ 45

/-- What the applicant does after a request under art. 7 n.º 2 a). -/
inductive ApplicantResponse
  | supplied (day : Date)       -- elements supplied on that day
  | askedContinuation           -- art. 7 n.º 5: continuation instead of supplying
  | nothing
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 7 n.º 4 e 5 (vigor 1900-01-01). On day `today`, the application
is rejected liminarly when the (possibly extended, n.º 5) period has passed and the applicant
neither supplied the elements in it nor asked for the procedure to continue. -/
def rejectedForNoCorrection (request today : Date) (period extension : Nat)
    (r : ApplicantResponse) : Bool :=
  let last := workingDays request (period + extension)
  decide (last < today) &&
    match r with
    | .supplied d => decide (last < d)
    | .askedContinuation => false
    | .nothing => true

/-- Request of 6 January 2025, with 10 days: the elements are in time on the 20th, and nothing is
missing before that day has passed. -/
example :
    let rejected := fun today => rejectedForNoCorrection ⟨2025, 1, 6⟩ today 10 0
    rejected ⟨2025, 2, 3⟩ (.supplied ⟨2025, 1, 20⟩) = false ∧
      rejected ⟨2025, 1, 20⟩ .nothing = false ∧ rejected ⟨2025, 1, 21⟩ .nothing = true := by
  decide +kernel

/-- Source: DL 309/2009 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Within 10 days of the additional elements being joined, IGESPAR rejects liminarly if a non-conformity that prevents assessment remains. -/
def postCorrectionRejectionDays : Nat := 10

/-- Source: DL 309/2009 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Liminary rejection after the
elements were joined on day `joined`: the defect persists and blocks assessment, and the decision is
in time. -/
def postCorrectionRejectionValid (defectPersistsBlocking : Bool) (joined decision : Date) : Bool :=
  defectPersistsBlocking && decide (decision ≤ workingDays joined postCorrectionRejectionDays)

/-! ## Art. 8 — decision on opening the procedure -/

/-- Source: DL 309/2009 [corpo] art. 8 n.º 1 e 2 (vigor 1900-01-01). Working days, from submission,
for deciding on opening or filing: 60, plus an equal period when a provisional special protection
zone must be defined and the director issues a reasoned dispatch, plus those suspended under art. 7
n.º 4. -/
def openingDecisionDays (zepNeeded reasonedDispatch : Bool) (suspendedDays : Nat) : Nat :=
  60 + (if zepNeeded && reasonedDispatch then 60 else 0) + suspendedDays

/-- Source: DL 309/2009 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The working days of the suspension,
from the request for elements to the day on which they are supplied. -/
def suspendedWorkingDays (suspension : Option (Date × Date)) : Nat :=
  match suspension with
  | some (request, supplied) => workingDaysBetween request supplied
  | none => 0

/-- Source: DL 309/2009 [corpo] art. 8 n.º 1 e 2 (vigor 1900-01-01). The last day to decide. -/
def openingDecisionDeadline (submission : Date) (zepNeeded reasonedDispatch : Bool)
    (suspension : Option (Date × Date)) : Date :=
  workingDays submission
    (openingDecisionDays zepNeeded reasonedDispatch (suspendedWorkingDays suspension))

/-- Submitted on 6 January 2025: 60 consecutive days would end on 7 March. A suspension from 20
January to 3 February adds its 10 working days. -/
example :
    openingDecisionDeadline ⟨2025, 1, 6⟩ false false none = ⟨2025, 3, 31⟩ ∧
      openingDecisionDeadline ⟨2025, 1, 6⟩ true true none = ⟨2025, 6, 30⟩ ∧
      openingDecisionDeadline ⟨2025, 1, 6⟩ false false (some (⟨2025, 1, 20⟩, ⟨2025, 2, 3⟩)) =
        ⟨2025, 4, 14⟩ := by decide +kernel

/-- The completeness check always ends before the opening decision is due, whatever the inputs. -/
theorem verification_within_decision (z r : Bool) (s : Nat) :
    verificationDays < openingDecisionDays z r s := by
  unfold verificationDays openingDecisionDays; split <;> omega

/-- Without suspension, the opening decision is due at most 120 working days after submission; the
extension needs both conditions. -/
theorem opening_deadline_no_suspension (z r : Bool) :
    openingDecisionDays z r 0 ≤ 120 ∧
    (openingDecisionDays z r 0 = 120 ↔ (z = true ∧ r = true)) := by
  cases z <;> cases r <;> decide

/-- The suspension of art. 7 n.º 4 makes the deadline unbounded: for every bound there are suspended days that
    exceed it (art. 7 n.º 5 sets no cap on extensions of the correction period). -/
theorem opening_deadline_unbounded (B : Nat) : ∃ s, B < openingDecisionDays false false s :=
  ⟨B, by unfold openingDecisionDays; simp⟩

/-! ## Art. 9 — notification of the opening decision -/

inductive Recipient
  | rightHolder   -- owner, possessor or holder of another real right
  | municipality
  | applicant
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Right holders are deemed notified by the 2.ª série announcement when they are unknown or more than 10. -/
def deemedNotifiedByPublication (holdersKnown : Bool) (numHolders : Nat) : Bool :=
  !holdersKnown || decide (numHolders > 10)

/-- Source: DL 309/2009 [corpo] art. 9 n.º 1 e 3 (vigor 1900-01-01). Who must be notified individually: the right holders (unless n.º 3 applies), the municipality, and the applicant when different from them. -/
def individualRecipients (holdersKnown : Bool) (numHolders : Nat) (applicantIsHolder : Bool) : List Recipient :=
  (if deemedNotifiedByPublication holdersKnown numHolders then [] else [.rightHolder]) ++
  [.municipality] ++ (if applicantIsHolder then [] else [.applicant])

/-- Source: DL 309/2009 [corpo] art. 9 n.º 4 (vigor 1900-01-01). The notification is complete when it states the decision's content and object, the location/implantation plan with the protection zone, the effects of opening, and the suspension regime of Lei 107/2001 art. 42 for property in the zone. -/
structure NotificationContent where
  contentAndObject : Bool
  locationPlan : Bool
  effects : Bool
  suspensionRegime : Bool

def NotificationContent.complete (n : NotificationContent) : Bool :=
  n.contentAndObject && n.locationPlan && n.effects && n.suspensionRegime

/-- The municipality is always notified individually. -/
theorem municipality_always_notified (k : Bool) (n : Nat) (a : Bool) :
    Recipient.municipality ∈ individualRecipients k n a := by
  unfold individualRecipients; split <;> split <;> simp

/-! ## Art. 17 — lifting the suspension -/

/-- Source: DL 309/2009 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Days for IGESPAR to decide a request to lift the suspension of a licence, authorisation or prior communication. -/
def liftSuspensionDecisionDays : Nat := 40

/-- Source: DL 309/2009 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Last day to decide that
request. -/
def liftSuspensionDeadline (request : Date) : Date := workingDays request liftSuspensionDecisionDays

/-- Asked on 6 January 2025: 40 consecutive days would end on 15 February. -/
example : liftSuspensionDeadline ⟨2025, 1, 6⟩ = ⟨2025, 3, 3⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 17 n.º 3 e 4 (vigor 1900-01-01). The applicant may file an amendment of the suspended licence/communication/authorisation when the decision is unfavourable and indicates the changes needed. -/
def mayRequestAmendment (favourable changesIndicated : Bool) : Bool :=
  !favourable && changesIndicated

/-! ## Art. 22 — opinion of the consultative body -/

/-- Source: DL 309/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Days for the mandatory opinion: 30, extendable once by an equal period in duly reasoned cases. -/
def consultativeOpinionDays (extended reasoned : Bool) : Nat :=
  30 + (if extended && reasoned then 30 else 0)

theorem consultativeOpinion_le_60 (e r : Bool) : consultativeOpinionDays e r ≤ 60 := by
  cases e <;> cases r <;> decide

/-- Source: DL 309/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Last day for the opinion asked for
on day `request`. -/
def consultativeOpinionDeadline (request : Date) (extended reasoned : Bool) : Date :=
  workingDays request (consultativeOpinionDays extended reasoned)

/-- Asked for on 6 January 2025: 30 consecutive days would end on 5 February. -/
example : consultativeOpinionDeadline ⟨2025, 1, 6⟩ false false = ⟨2025, 2, 17⟩ := by
  decide +kernel

/-! ## Art. 25, 26, 28, 45 — prior hearing -/

/-- Source: DL 309/2009 [corpo] art. 25 n.º 2 (vigor 1900-01-01). The prior hearing on a classification project takes the form of a public consultation when there are more than 10 interested parties. -/
def hearingIsPublicConsultation (numInterested : Nat) : Bool := decide (numInterested > 10)

/-- With the right holders known, the art. 9 n.º 3 deemed-notification test and the art. 25 n.º 2 public
    consultation test use the same numeric threshold. -/
theorem art9_art25_same_threshold (n : Nat) :
    deemedNotifiedByPublication true n = hearingIsPublicConsultation n := by
  simp [deemedNotifiedByPublication, hearingIsPublicConsultation]

/-- Source: DL 309/2009 [corpo] art. 26 (vigor 1900-01-01). The period IGESPAR fixes for interested parties to respond in the hearing on a classification (and ZEP) project may not be under 30 days. -/
def validClassificationHearingPeriod (p : Nat) : Bool := 30 ≤ p

/-- Source: DL 309/2009 [corpo] art. 28 (vigor 1900-01-01). Days for the regional culture directorate to comment on the hearing observations and forward them to IGESPAR. -/
def regionalForwardingDays : Nat := 15

/-- Source: DL 309/2009 [corpo] art. 28 (vigor 1900-01-01). Last day to forward the observations;
the article does not say what the period starts from, so `start` is an input. -/
def regionalForwardingDeadline (start : Date) : Date := workingDays start regionalForwardingDays

/-- From 6 January 2025: 15 consecutive days would end on 21 January. -/
example : regionalForwardingDeadline ⟨2025, 1, 6⟩ = ⟨2025, 1, 27⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 45 n.º 3 (vigor 1900-01-01). The ZEP public consultation period fixed by IGESPAR should not be under 30 days. -/
def validZepConsultationPeriod (p : Nat) : Bool := 30 ≤ p

/-- Source: DL 309/2009 [corpo] art. 26 e art. 45 n.º 3 (vigor 1900-01-01). Last day of a hearing or
consultation of `p` days that starts with the notification or publication of day `notice`. -/
def hearingDeadline (notice : Date) (p : Nat) : Date := workingDays notice p

/-- The shortest hearing that may be fixed, with notice of 6 January 2025. -/
example : validClassificationHearingPeriod 30 = true ∧
    hearingDeadline ⟨2025, 1, 6⟩ 30 = ⟨2025, 2, 17⟩ := by decide +kernel

/-- Grounds on which ZEP observations may be based. -/
inductive ZepObjection
  | illegality | uselessness | excessiveExtent | onerousness
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 45 n.º 4 (vigor 1900-01-01). Admissible grounds for observations on the ZEP (as a whole or on its zoning restrictions): illegality, uselessness, excessive extent or onerousness. -/
def admissibleZepGrounds : List ZepObjection :=
  [.illegality, .uselessness, .excessiveExtent, .onerousness]

/-- The joint hearing that art. 45 n.º 2 recommends never faces conflicting minimum periods: a period is valid for
    one hearing exactly when it is valid for the other. -/
theorem joint_hearing_periods_agree (p : Nat) :
    validClassificationHearingPeriod p = validZepConsultationPeriod p := rfl

/-! ## Art. 34 — lapse of the classification procedure -/

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01). After the maximum periods, an interested party may denounce the delay within 60 days, and the Administration must decide expressly "em idêntico prazo" (60 days), under lapse of the procedure. -/
def lei107MoraDays : Nat := 60

/-- Classification grade. -/
inductive Grade
  | nationalInterest | publicInterest | municipalInterest
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 34 n.º 5 (vigor 1900-01-01). Ministerial approval is needed (for the extension of n.º 1 and for reopening under n.º 4) when the classification is of national or public interest. -/
def needsMinisterialApproval : Grade → Bool
  | .nationalInterest | .publicInterest => true
  | .municipalInterest => false

/-- Source: DL 309/2009 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Cap on the extension: at most 120 days after the denunciation of the mora. -/
def extensionCapDays : Nat := 120

/-- Source: DL 309/2009 [corpo] art. 34 n.º 1 e 5 (vigor 1900-01-01). An extension until `endDay` is
valid with a reasoned dispatch of the director, ministerial approval when required, and an end
within the 120 (working) days after the denunciation of the mora. -/
def validExtension (g : Grade) (reasoned ministerApproved : Bool) (denunciation endDay : Date) :
    Bool :=
  reasoned && (!needsMinisterialApproval g || ministerApproved) &&
    decide (denunciation ≤ endDay) && decide (endDay ≤ workingDays denunciation extensionCapDays)

/-- Source: DL 309/2009 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Coordinated reading: the last day
before the lapse is the end of a valid extension, or else that of the 60 days of Lei 107/2001 art.
24 n.º 5. -/
def lapseDayCoordinated (denunciation : Date) (extensionEnd : Option Date) : Date :=
  extensionEnd.getD (workingDays denunciation lei107MoraDays)

/-- Source: DL 309/2009 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Literal reading: «Após o prazo de
120 dias ou após a prorrogação» — lapse after the extension end, or else after 120 days. -/
def lapseDayLiteral (denunciation : Date) (extensionEnd : Option Date) : Date :=
  extensionEnd.getD (workingDays denunciation extensionCapDays)

/-- Source: DL 309/2009 [corpo] art. 34 n.º 4 e 5 (vigor 1900-01-01). After lapse, a new procedure for the same property needs express grounds and, for national or public interest, ministerial approval. -/
def mayReopen (g : Grade) (expressGrounds ministerApproved : Bool) : Bool :=
  expressGrounds && (!needsMinisterialApproval g || ministerApproved)

/-- Finding that depends on the reading. Delay denounced on 6 January 2025, with no extension: on
the literal reading of art. 34 n.º 3 the procedure lapses after 30 June, and not after 31 March, as
the 60 days of Lei 107/2001 art. 24 n.º 5 require. No defect on the coordinated reading, which gives
31 March. -/
theorem literal_no_extension_differs_from_lei107 :
    lapseDayCoordinated ⟨2025, 1, 6⟩ none = ⟨2025, 3, 31⟩ ∧
      lapseDayLiteral ⟨2025, 1, 6⟩ none = ⟨2025, 6, 30⟩ ∧
      lapseDayCoordinated ⟨2025, 1, 6⟩ none < lapseDayLiteral ⟨2025, 1, 6⟩ none := by
  decide +kernel

/-- On the same literal reading, a valid extension never gives more time than having no extension at
all. -/
theorem literal_extension_never_adds_time (g : Grade) (r a : Bool) (d e : Date)
    (h : validExtension g r a d e = true) :
    lapseDayLiteral d (some e) ≤ lapseDayLiteral d none := by
  simp only [validExtension, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- On the coordinated reading, which has no defect, an extension can add time. -/
theorem coordinated_extension_can_add_time :
    validExtension .municipalInterest true false ⟨2025, 1, 6⟩ ⟨2025, 6, 30⟩ = true ∧
      lapseDayCoordinated ⟨2025, 1, 6⟩ none <
        lapseDayCoordinated ⟨2025, 1, 6⟩ (some ⟨2025, 6, 30⟩) := by decide +kernel

/-! ## Art. 42 — deadline for fixing the ZEP -/

/-- Source: DL 309/2009 [corpo] art. 42 n.º 1 (vigor 1900-01-01). The ZEP must be fixed within 18 months of the publication under art. 32 n.º 1 (n.º 2: it may also be fixed together with the final classification decision, which is always on time). -/
def zepDeadline (publication : Date) : Date := passaFim (addMonths publication 18)

def zepOnTime (publication fixedOn : Date) : Bool := decide (fixedOn ≤ zepDeadline publication)

example : zepDeadline ⟨2024, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide +kernel

/-- Published on 9 August 2023: the 18 months end on Sunday, 9 February 2025. -/
example : zepDeadline ⟨2023, 8, 9⟩ = ⟨2025, 2, 10⟩ := by decide +kernel

/-! ## Art. 51 — works in protection zones -/

/-- Protection status of the property whose zone the works lie in. -/
inductive Status
  | inClassification | nationalInterest | publicInterest | municipalOrNone
  deriving DecidableEq, Repr

/-- Facts about an urban operation in a protection zone. -/
structure Works where
  inProtectionZone : Bool
  status : Status
  /-- construction, reconstruction, alteration, extension, conservation or demolition subject to licence (RJUE) -/
  licensedWorks : Bool
  -- n.º 2 a)
  interior : Bool
  subsoilImpact : Bool
  decorativeElementsAltered : Bool   -- azulejos, estuques, cantarias, marcenaria, talhas, serralharia
  -- n.º 2 b)
  exteriorConservation : Bool
  relevantArchitecturalChange : Bool
  colourChanged : Bool
  -- n.º 2 c)
  listedInZepPortaria : Bool
  -- n.º 2 d)
  signageOrStreetFurniture : Bool

/-- Source: DL 309/2009 [corpo] art. 51 n.º 2 (vigor 2024-03-04). The exceptions a) to d) to the binding prior opinion. -/
def Works.exempt (w : Works) : Bool :=
  (w.interior && !w.subsoilImpact && !w.decorativeElementsAltered) ||
  (w.exteriorConservation && !w.relevantArchitecturalChange && !w.colourChanged) ||
  w.listedInZepPortaria ||
  w.signageOrStreetFurniture

/-- Source: DL 309/2009 [corpo] art. 51 n.º 1 (vigor 2024-03-04). Licensed works in the protection zone of property in classification or classified of national or public interest need the binding prior opinion of Património Cultural, I. P., or the CCDR, unless exempt under n.º 2. -/
def Works.requiresBindingOpinion (w : Works) : Bool :=
  w.inProtectionZone &&
  (match w.status with
   | .inClassification | .nationalInterest | .publicInterest => true
   | .municipalOrNone => false) &&
  w.licensedWorks && !w.exempt

/-- Source: DL 309/2009 [corpo] art. 51 n.º 3 (vigor 2024-03-04). The municipality must notify Património Cultural, I. P., and the CCDR, within 15 days, of licences and prior communications admitted under exception c). -/
def zepPortariaNotificationDays : Nat := 15

/-- Source: DL 309/2009 [corpo] art. 51 n.º 3 (vigor 2024-03-04). Last day to notify a licence or
prior communication of day `licence`. -/
def zepPortariaNotificationDeadline (licence : Date) : Date :=
  reportDeadline licence zepPortariaNotificationDays

/-- Licence of 9 February 2025: the two weeks end on Sunday, the 23rd, and pass to Monday. -/
example : zepPortariaNotificationDeadline ⟨2025, 2, 9⟩ = ⟨2025, 2, 24⟩ := by decide +kernel

def Works.municipalityMustNotify (w : Works) : Bool := w.listedInZepPortaria

/-- Interior works lose exception a) as soon as they reach the subsoil; unless another exception applies they then
    need the opinion. -/
theorem interior_with_subsoil_needs_opinion (w : Works)
    (hz : w.inProtectionZone = true) (hs : w.status = .nationalInterest) (hl : w.licensedWorks = true)
    (hsub : w.subsoilImpact = true)
    (hb : w.exteriorConservation = false) (hc : w.listedInZepPortaria = false)
    (hd : w.signageOrStreetFurniture = false) : w.requiresBindingOpinion = true := by
  simp [Works.requiresBindingOpinion, Works.exempt, hz, hs, hl, hsub, hb, hc, hd]

/-! ## Art. 52 — challenge of an unfavourable opinion -/

/-- Source: DL 309/2009 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Days to decide the reclamação or
the recurso tutelar against the unfavourable prior opinion. -/
def challengeDecisionDays : Nat := 30

/-- Source: DL 309/2009 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Last day to decide. The article
does not say what the period starts from, so `start` is an input. In the recurso tutelar it is the
day on which the process is sent to the body that decides (DL 4/2015 [anexo] arts. 198 n.º 1 and 199
n.º 5); in the reclamação it is read as the day on which it is filed. -/
def challengeDecisionDeadline (start : Date) : Date := workingDays start challengeDecisionDays

/-- From 6 January 2025: 30 consecutive days would end on 5 February. -/
example : challengeDecisionDeadline ⟨2025, 1, 6⟩ = ⟨2025, 2, 17⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 52 n.º 3 (vigor 1900-01-01). The complaint or appeal does not suspend the opinion: whether the opinion blocks the works does not depend on a pending challenge. -/
def opinionBlocks (favourable _challengePending : Bool) : Bool := !favourable

theorem challenge_does_not_suspend (f : Bool) : opinionBlocks f true = opinionBlocks f false := rfl

/-! ## Art. 68 — opinion on the safeguard detailed plan (PPS) -/

/-- Source: DL 309/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). The binding opinion is required when the plan area contains or coincides with property classified, or in classification, of national or public interest (and its protection zones). -/
def planOpinionRequired (containsNIorIPProperty : Bool) : Bool := containsNIorIPProperty

/-- Source: DL 309/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Last of the 60 (working) days for
the opinion, from the completion of the proposal. -/
def planOpinionDeadline (completion : Date) : Date := workingDays completion 60

/-- Source: DL 309/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Effective opinion on day `today`:
an opinion issued within the 60 days counts as issued; once they pass without one, it is deemed
favourable; before that it is pending (`none`). -/
def planOpinion (completion : Date) (issued : Option (Date × Bool)) (today : Date) : Option Bool :=
  let silence := if planOpinionDeadline completion < today then some true else none
  match issued with
  | some (d, v) => if d ≤ planOpinionDeadline completion ∧ d ≤ today then some v else silence
  | none => silence

/-- The opinion is unfavourable only if an unfavourable opinion was issued within the 60 days. -/
theorem planOpinion_unfavourable_only_if_timely (c t : Date) (iss : Option (Date × Bool))
    (h : planOpinion c iss t = some false) :
    ∃ d, d ≤ planOpinionDeadline c ∧ iss = some (d, false) := by
  match iss with
  | none => simp [planOpinion] at h
  | some (d, v) =>
    by_cases hd : d ≤ planOpinionDeadline c ∧ d ≤ t
    · simp [planOpinion, hd] at h
      exact ⟨d, hd.1, by simp [h]⟩
    · simp [planOpinion, hd] at h

/-- Proposal completed on 6 January 2025: an unfavourable opinion of 31 March still counts, and one
of 1 April does not. -/
example :
    planOpinion ⟨2025, 1, 6⟩ (some (⟨2025, 3, 31⟩, false)) ⟨2025, 4, 2⟩ = some false ∧
      planOpinion ⟨2025, 1, 6⟩ (some (⟨2025, 4, 1⟩, false)) ⟨2025, 4, 2⟩ = some true := by
  decide +kernel

/-! ## Art. 69 — works under a PPS -/

/-- Source: DL 309/2009 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Days for the municipality to communicate the permits granted under the PPS to IGESPAR and the regional culture directorate. -/
def permitCommunicationDays : Nat := 15

/-- Source: DL 309/2009 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Last day to communicate a permit
of day `permit`. -/
def permitCommunicationDeadline (permit : Date) : Date :=
  reportDeadline permit permitCommunicationDays

/-- Permit of Friday, 7 February 2025: "15 dias" are two weeks. -/
example : permitCommunicationDeadline ⟨2025, 2, 7⟩ = ⟨2025, 2, 21⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 69 n.º 2 e 3 (vigor 1900-01-01). Under a PPS, IGESPAR's opinion is still needed for property individually classified of national or public interest, and for operations the plan itself expressly lists. -/
def opinionRequiredUnderPlan (individuallyClassifiedNIorIP listedInPlan : Bool) : Bool :=
  individuallyClassifiedNIorIP || listedInPlan

/-- Source: DL 309/2009 [corpo] art. 69 n.º 4 (vigor 1900-01-01). Total or partial demolition of property classified or in classification needs IGESPAR's prior express authorisation, in every case. -/
def demolitionAllowed (classifiedOrInClassification authorised : Bool) : Bool :=
  !classifiedOrInClassification || authorised

/-! ## Art. 72 — world heritage -/

/-- Source: DL 309/2009 [corpo] art. 79 (vigor 1900-01-01). Entry into force of the decree-law. -/
def entryIntoForce : Date := ⟨2010, 1, 1⟩

/-- Source: DL 309/2009 [corpo] art. 72 n.º 1 (vigor 1900-01-01). Inclusion in the World Heritage tentative list opens, ex officio, a classification procedure at national interest grade (with ZEP). -/
def worldHeritageOpening (onTentativeList : Bool) : Option Grade :=
  if onTentativeList then some .nationalInterest else none

/-- Source: DL 309/2009 [corpo] art. 72 n.º 3 (vigor 1900-01-01). Plans of property inscribed on the World Heritage list at entry into force must be published within one year. -/
def worldHeritagePlanDeadline : Date := passaFim (addMonths entryIntoForce 12)

/-- 1 January 2011 is a holiday, and the 2nd a Sunday. -/
example : worldHeritagePlanDeadline = ⟨2011, 1, 3⟩ := by decide +kernel

/-! ## Art. 78 — procedures pending at entry into force -/

/-- Source: DL 309/2009 [corpo] art. 78 n.º 2 (vigor 2012-12-29). Extended deadline for pending
national/public interest classifications already in public consultation: 30 June 2013, or the next
working day. -/
def transitionalDeadline : Date := passaFim ⟨2013, 6, 30⟩

/-- 30 June 2013 is a Sunday. -/
example : transitionalDeadline = ⟨2013, 7, 1⟩ := by decide +kernel

/-- Source: DL 309/2009 [corpo] art. 78 n.º 1 (vigor 2012-12-29). The decree-law applies to pending classification procedures where the prior hearing has not yet been held. -/
def appliesToPending (hearingHeld : Bool) : Bool := !hearingHeld

/-- Source: DL 309/2009 [corpo] art. 78 n.º 2 (vigor 2012-12-29). The extension to 2013-06-30 covers pending procedures under the new regime, of national or public interest, whose public consultation is already running. -/
def transitionalExtensionApplies (hearingHeld : Bool) (g : Grade) (consultationRunning : Bool) : Bool :=
  appliesToPending hearingHeld && needsMinisterialApproval g && consultationRunning

/-- Source: DL 309/2009 [corpo] art. 78 n.º 3 (vigor 2012-12-29). Such a procedure lapses if no
final decision is taken by that deadline. -/
def transitionalLapsed (finalDecision : Option Date) (today : Date) : Bool :=
  match finalDecision with
  | some d => decide (transitionalDeadline < d) && decide (transitionalDeadline < today)
  | none => decide (transitionalDeadline < today)

end Law.Acts.DL_309_2009.P007
