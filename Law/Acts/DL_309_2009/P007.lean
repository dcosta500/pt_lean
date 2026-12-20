import Law.Common

/-!
# Decreto-Lei n.º 309/2009 (procedure for classifying immovable cultural property, ZEP, PPS) — batch 007

## Articles formalized
Articles formalized (context `corpo`): 7, 8, 9, 17, 22, 25, 26, 28, 34, 42, 45, 51, 52, 68, 69, 72, 78.

## Modelling choices and readings
* Periods in days ("no prazo de N dias") are abstract day counts measured from the trigger the article names
  (`elapsed : Nat`); an act is on time when `elapsed ≤ N`. The statute here does not say whether days are calendar or
  business days, so the counting method is not modelled.
* Art. 7 n.º 2: a) (request to correct, once only) applies when the defect is curable, b) (liminary rejection) when it
  is not ("insusceptível de suprimento ou correcção"); curability is a `Bool` input.
* Art. 7 n.º 4 / art. 8: the days during which the opening decision is suspended (from the request until the
  applicant supplies the elements) are an input added to the 60-day period of art. 8 n.º 1. Because art. 7 n.º 5 lets
  the applicant ask for an extension of the correction period with no cap stated, the decision deadline has no upper
  bound in the text (note, not a finding).
* Art. 8 n.º 2: the extension "por igual período" (60 more days) needs both the need to define a provisional ZEP and a
  reasoned dispatch (two `Bool` inputs).
* Art. 9 n.º 3 and art. 25 n.º 2 use the same threshold "superior a 10" (owners for deemed notification, interested
  parties for public consultation); `art9_art25_same_threshold` shows the two numeric tests coincide.
* Art. 34 is read together with Lei 107/2001 art. 24 n.º 5 (read from the DB): after the mora is denounced the
  Administration must decide "em idêntico prazo" (60 days), under lapse. N.º 1 lets that period be extended up to
  120 days after the denunciation. Two readings of n.º 3 are encoded (`lapseDayCoordinated`, `lapseDayLiteral`).
* Art. 42: "18 meses" is `addMonths publication 18` (same day, clipped to the month end).
* Art. 51 (version in force 2024-03-04): the binding prior opinion is required when every condition of n.º 1 holds and
  none of the exceptions of n.º 2 applies; each exception's own conditions are separate `Bool` fields.
* Art. 68 n.º 3: an opinion not issued within 60 days is deemed favourable; an opinion issued later does not undo the
  tacit favourable opinion (reading of "findo o qual se considera o parecer como favorável").
* Art. 72 n.º 3 and art. 78 n.º 2: entry into force 2010-01-01 (art. 79, read from the DB) and the fixed date
  2013-06-30; both rules are spent today but are encoded as written.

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

/-! ## Calendar helpers -/

/-- Same day `n` months later, clipped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := (t.m - 1) + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day `n` years later, clipped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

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

/-- Source: DL 309/2009 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The optional preparatory conference must be convened within the art. 7 n.º 1 period (day counted from receipt). -/
def conferenceTimely (convenedDay : Nat) : Bool := convenedDay ≤ verificationDays

/-- Source: DL 309/2009 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The period IGESPAR fixes for the applicant to correct or complete the application must be between 10 and 45 days. -/
def validCorrectionPeriod (p : Nat) : Bool := 10 ≤ p && p ≤ 45

/-- What the applicant does after a request under art. 7 n.º 2 a). -/
inductive ApplicantResponse
  | supplied (day : Nat)        -- elements supplied on that day (from the request)
  | askedContinuation           -- art. 7 n.º 5: continuation instead of supplying
  | nothing
  deriving DecidableEq, Repr

/-- Source: DL 309/2009 [corpo] art. 7 n.º 4 e 5 (vigor 1900-01-01). The application is rejected liminarly when the applicant neither supplies the elements within the (possibly extended, n.º 5) period nor asks for the procedure to continue. -/
def rejectedForNoCorrection (period : Nat) (extension : Nat) (r : ApplicantResponse) : Bool :=
  match r with
  | .supplied d => decide (d > period + extension)
  | .askedContinuation => false
  | .nothing => true

/-- Source: DL 309/2009 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Within 10 days of the additional elements being joined, IGESPAR rejects liminarly if a non-conformity that prevents assessment remains. -/
def postCorrectionRejectionDays : Nat := 10

/-- Source: DL 309/2009 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Liminary rejection after supplementation: the defect persists and blocks assessment, and the decision is made within 10 days of the elements being joined. -/
def postCorrectionRejectionValid (defectPersistsBlocking : Bool) (decisionDay : Nat) : Bool :=
  defectPersistsBlocking && decide (decisionDay ≤ postCorrectionRejectionDays)

/-! ## Art. 8 — decision on opening the procedure -/

/-- Source: DL 309/2009 [corpo] art. 8 n.º 1 e 2 (vigor 1900-01-01). Deadline (days from submission) for deciding on opening or filing: 60 days, plus an equal period when a provisional special protection zone must be defined and the director issues a reasoned dispatch, plus the days suspended under art. 7 n.º 4. -/
def openingDecisionDeadline (zepNeeded reasonedDispatch : Bool) (suspendedDays : Nat) : Nat :=
  60 + (if zepNeeded && reasonedDispatch then 60 else 0) + suspendedDays

/-- The completeness check always ends before the opening decision is due, whatever the inputs. -/
theorem verification_within_decision (z r : Bool) (s : Nat) :
    verificationDays < openingDecisionDeadline z r s := by
  unfold verificationDays openingDecisionDeadline; split <;> omega

/-- Without suspension, the opening decision is due at most 120 days after submission; the extension needs both
    conditions. -/
theorem opening_deadline_no_suspension (z r : Bool) :
    openingDecisionDeadline z r 0 ≤ 120 ∧
    (openingDecisionDeadline z r 0 = 120 ↔ (z = true ∧ r = true)) := by
  cases z <;> cases r <;> decide

/-- The suspension of art. 7 n.º 4 makes the deadline unbounded: for every bound there are suspended days that
    exceed it (art. 7 n.º 5 sets no cap on extensions of the correction period). -/
theorem opening_deadline_unbounded (B : Nat) : ∃ s, B < openingDecisionDeadline false false s :=
  ⟨B, by unfold openingDecisionDeadline; simp⟩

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

/-- Source: DL 309/2009 [corpo] art. 17 n.º 3 e 4 (vigor 1900-01-01). The applicant may file an amendment of the suspended licence/communication/authorisation when the decision is unfavourable and indicates the changes needed. -/
def mayRequestAmendment (favourable changesIndicated : Bool) : Bool :=
  !favourable && changesIndicated

/-! ## Art. 22 — opinion of the consultative body -/

/-- Source: DL 309/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Days for the mandatory opinion: 30, extendable once by an equal period in duly reasoned cases. -/
def consultativeOpinionDays (extended reasoned : Bool) : Nat :=
  30 + (if extended && reasoned then 30 else 0)

theorem consultativeOpinion_le_60 (e r : Bool) : consultativeOpinionDays e r ≤ 60 := by
  cases e <;> cases r <;> decide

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

/-- Source: DL 309/2009 [corpo] art. 45 n.º 3 (vigor 1900-01-01). The ZEP public consultation period fixed by IGESPAR should not be under 30 days. -/
def validZepConsultationPeriod (p : Nat) : Bool := 30 ≤ p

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

/-- Source: DL 309/2009 [corpo] art. 34 n.º 1 e 5 (vigor 1900-01-01). An extension (to `endDay`, counted from the denunciation of the mora) is valid with a reasoned dispatch of the director, ministerial approval when required, and `endDay ≤ 120`. -/
def validExtension (g : Grade) (reasoned ministerApproved : Bool) (endDay : Nat) : Bool :=
  reasoned && (!needsMinisterialApproval g || ministerApproved) && decide (endDay ≤ extensionCapDays)

/-- Source: DL 309/2009 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Coordinated reading: the procedure lapses after the extension end if a valid extension exists, otherwise after the 60 days of Lei 107/2001 art. 24 n.º 5. Days from the denunciation. -/
def lapseDayCoordinated (extensionEnd : Option Nat) : Nat :=
  match extensionEnd with
  | some e => e
  | none => lei107MoraDays

/-- Source: DL 309/2009 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Literal reading: «Após o prazo de 120 dias ou após a prorrogação» — lapse after the extension end, or else after 120 days. -/
def lapseDayLiteral (extensionEnd : Option Nat) : Nat :=
  match extensionEnd with
  | some e => e
  | none => extensionCapDays

/-- Source: DL 309/2009 [corpo] art. 34 n.º 4 e 5 (vigor 1900-01-01). After lapse, a new procedure for the same property needs express grounds and, for national or public interest, ministerial approval. -/
def mayReopen (g : Grade) (expressGrounds ministerApproved : Bool) : Bool :=
  expressGrounds && (!needsMinisterialApproval g || ministerApproved)

/-- Finding that depends on the reading: on the literal reading of art. 34 n.º 3, with no extension
the procedure lapses at day 120, not at day 60 as Lei 107/2001 art. 24 n.º 5 requires. No defect on
the coordinated reading, which gives 60 days. -/
theorem literal_no_extension_differs_from_lei107 :
    lapseDayLiteral none = 120 ∧ lapseDayCoordinated none = 60 := ⟨rfl, rfl⟩

/-- On the same literal reading, a valid extension never gives more time than having no extension at
all. -/
theorem literal_extension_never_adds_time (g : Grade) (r a : Bool) (e : Nat)
    (h : validExtension g r a e = true) : lapseDayLiteral (some e) ≤ lapseDayLiteral none := by
  simp [validExtension, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [lapseDayLiteral]; omega

/-- On the coordinated reading, which has no defect, an extension can add up to 60 days. -/
theorem coordinated_extension_can_add_time :
    validExtension .municipalInterest true false 120 = true ∧
    lapseDayCoordinated none < lapseDayCoordinated (some 120) := by decide

/-! ## Art. 42 — deadline for fixing the ZEP -/

/-- Source: DL 309/2009 [corpo] art. 42 n.º 1 (vigor 1900-01-01). The ZEP must be fixed within 18 months of the publication under art. 32 n.º 1 (n.º 2: it may also be fixed together with the final classification decision, which is always on time). -/
def zepDeadline (publication : Date) : Date := addMonths publication 18

def zepOnTime (publication fixedOn : Date) : Bool := decide (fixedOn ≤ zepDeadline publication)

example : zepDeadline ⟨2024, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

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

/-- Source: DL 309/2009 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Days to decide the complaint or hierarchical appeal against the unfavourable prior opinion. -/
def challengeDecisionDays : Nat := 30

/-- Source: DL 309/2009 [corpo] art. 52 n.º 3 (vigor 1900-01-01). The complaint or appeal does not suspend the opinion: whether the opinion blocks the works does not depend on a pending challenge. -/
def opinionBlocks (favourable _challengePending : Bool) : Bool := !favourable

theorem challenge_does_not_suspend (f : Bool) : opinionBlocks f true = opinionBlocks f false := rfl

/-! ## Art. 68 — opinion on the safeguard detailed plan (PPS) -/

/-- Source: DL 309/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). The binding opinion is required when the plan area contains or coincides with property classified, or in classification, of national or public interest (and its protection zones). -/
def planOpinionRequired (containsNIorIPProperty : Bool) : Bool := containsNIorIPProperty

/-- Source: DL 309/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). Effective opinion at day `today` (from completion of the proposal): an opinion issued within 60 days counts as issued; once 60 days pass without one, it is deemed favourable; before that it is pending (`none`). -/
def planOpinion (issued : Option (Nat × Bool)) (today : Nat) : Option Bool :=
  match issued with
  | some (d, v) => if d ≤ 60 ∧ d ≤ today then some v
                   else if today > 60 then some true else none
  | none => if today > 60 then some true else none

/-- After day 60 the opinion is unfavourable only if an unfavourable opinion was issued by day 60. -/
theorem planOpinion_unfavourable_only_if_timely (iss : Option (Nat × Bool)) (t : Nat) (ht : 60 < t)
    (h : planOpinion iss t = some false) : ∃ d, d ≤ 60 ∧ iss = some (d, false) := by
  unfold planOpinion at h
  match iss with
  | none => simp [ht] at h
  | some (d, v) =>
    simp only at h
    by_cases hd : d ≤ 60 ∧ d ≤ t
    · simp [hd] at h; exact ⟨d, hd.1, by simp [h]⟩
    · simp [hd, ht] at h

/-! ## Art. 69 — works under a PPS -/

/-- Source: DL 309/2009 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Days for the municipality to communicate the permits granted under the PPS to IGESPAR and the regional culture directorate. -/
def permitCommunicationDays : Nat := 15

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
def worldHeritagePlanDeadline : Date := addYears entryIntoForce 1

example : worldHeritagePlanDeadline = ⟨2011, 1, 1⟩ := by decide

/-! ## Art. 78 — procedures pending at entry into force -/

/-- Source: DL 309/2009 [corpo] art. 78 n.º 2 (vigor 2012-12-29). Extended deadline for pending national/public interest classifications already in public consultation. -/
def transitionalDeadline : Date := ⟨2013, 6, 30⟩

/-- Source: DL 309/2009 [corpo] art. 78 n.º 1 (vigor 2012-12-29). The decree-law applies to pending classification procedures where the prior hearing has not yet been held. -/
def appliesToPending (hearingHeld : Bool) : Bool := !hearingHeld

/-- Source: DL 309/2009 [corpo] art. 78 n.º 2 (vigor 2012-12-29). The extension to 2013-06-30 covers pending procedures under the new regime, of national or public interest, whose public consultation is already running. -/
def transitionalExtensionApplies (hearingHeld : Bool) (g : Grade) (consultationRunning : Bool) : Bool :=
  appliesToPending hearingHeld && needsMinisterialApproval g && consultationRunning

/-- Source: DL 309/2009 [corpo] art. 78 n.º 3 (vigor 2012-12-29). Such a procedure lapses if no final decision is taken by 2013-06-30. -/
def transitionalLapsed (finalDecision : Option Date) (today : Date) : Bool :=
  match finalDecision with
  | some d => decide (transitionalDeadline < d) && decide (transitionalDeadline < today)
  | none => decide (transitionalDeadline < today)

end Law.Acts.DL_309_2009.P007
