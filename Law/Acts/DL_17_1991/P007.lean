import Law.Common

/-!
# DL 17/1991 (processo das contravenções e transgressões), articles 4, 5, 7, 9, 10, 11, 12, 13, 15, 16, 18

## Articles formalized
* 4 (pagamento voluntário e remessa a tribunal): voluntary payment by the minimum only for fine-only infractions;
  the auto waits at most 15 days, then, if unpaid, is sent to court within five days (`latest_court_remission`).
* 5 (inquérito prévio): outcome of the inquiry (notify for payment / remit to the MP), and remission to the MP when
  the payment period ends unpaid.
* 7 (decisão sobre o auto de notícia): remission of an auto that "faça fé em juízo" equals accusation; return for
  regularization; the three MP options for an auto of art. 3 n.º 4; CPP provisional suspension iff prison.
* 9 (garantias): no mandatory arguido status, no assistente nor civil claim; when a defensor is mandatory.
* 10 (pagamento voluntário em juízo): payment request before the hearing, liquidated by the minimum fine plus the
  minimum taxa de justiça and other sums; otherwise the judge sets the trial date.
* 11 (designação da data do julgamento): notice of at least 10 days; defensor when the arguido cannot be notified;
  presence not mandatory for fine-only infractions; second absence → judged as present; aggravated costs.
* 12 (testemunhas): at most three prosecution witnesses per infraction, the same cap for the defence of each
  accused; defence witnesses indicated up to seven days before trial or orally before the prosecution witnesses.
* 13 (formalidades da audiência): oral accusation in fine-only cases; pessoa idónea replacing an absent MP in prison
  cases; one closing speech of at most 30 minutes each.
* 15 (detenção em flagrante delito): detention iff prison-punishable and the offender is over 18; under-18 → auto +
  MP; at most three witnesses each side; immediate appearance or release with appearance on the next working day.
* 16 (processo sumário): the conditions for summary trial, with the 48-hour / five-day limits.
* 18 (devolução do processo): remission to the MP for inquiry, non-appealable, on non-exhaustive grounds.

## Modelling choices and readings
* The penalty frame is a record of three flags (fine, prison, security measure); "unicamente pena de multa" is
  "fine and neither prison nor security measure".
* Days are day numbers and hours are hour numbers from an arbitrary origin; the counting regime is not stated.
* Fine minimum, taxa de justiça minimum and "demais quantias" (art. 10 n.º 1) are parameters in cents.
* Judgment facts (auto meets legal requirements, complexity, "casos devidamente justificados", court able to take
  cognizance) are `Bool` inputs. Art. 18's grounds are "nomeadamente": an extra `otherInconvenience` input keeps the
  list open.
* Art. 5 n.º 1 a) "que anteriormente o não tenha feito" is read as "who has not previously paid".
* Art. 15 n.º 1 "tiver mais de 18 anos" vs n.º 2 "não tiver ... completado 18 anos": with age in completed years
  and "mais de 18" read strictly (age ≥ 19), a person aged exactly 18 falls in neither number
  (`age18_gap_strict`); read as "completed 18" the two numbers partition all ages (`age_partition_completed`).
  The completed-18 reading is used by default. Either way art. 3 n.º 1 (auto de notícia) still applies, so no case
  is left without procedure; recorded as a note, not a finding.
* Art. 9 n.º 2 "Salvo os casos previstos no artigo 11.º" is read as adding the defensor appointments of art. 11
  n.ºs 2-4 to the prison / security-measure cases.

## Findings
None.

## Notes
* Art. 16 says "cinco dias após a detenção" (read in hours: 120 h), art. 19 "até ao limite do quinto dia posterior à
  detenção" (a calendar day): `art16_art19_readings_differ` shows a hearing on the fifth day can be more than 120 h
  after detention. Art. 18 c) also speaks of "cinco dias após a detenção".
* Art. 15 n.º 5 releases the detainee to appear "no primeiro dia útil imediato", but art. 16 requires the hearing to
  start within 48 h (save the art. 19 cases): `weekend_release_loses_summary` shows that a Friday-evening release to
  a Monday hearing falls outside processo sumário; the auto then goes to the MP as n.º 5 itself provides.
* Art. 18 c) and art. 19 c) split evidence-gathering by whether it fits in five days after detention: they are
  exclusive and exhaustive (`art18c_art19c_partition`).
* Art. 11 n.º 1 (≥ 10 days' notice) and art. 12 n.º 3 (defence witnesses up to 7 days before) always leave a window
  of at least three days (`witness_window`).
* Art. 12 n.º 4 has the DB typo "independemente".

## Left out
Art. 4 n.º 2 (place of payment, "quando possível"), art. 13 n.ºs 3-4, 6-7 (documentation of the hearing, oral
sentence, subsidiary CPP), art. 12 n.º 4 (notification without order) beyond its condition, and the CPP rules that
art. 7 n.º 4 and art. 13 n.º 7 refer to (not read).
-/

namespace Law.Acts.DL_17_1991.P007

open Law

/-! ## Penalty frame -/

/-- The penalty frame of a contravenção or transgressão. -/
structure Penalty where
  fine : Bool
  prison : Bool
  securityMeasure : Bool
  deriving DecidableEq, Repr

/-- "unicamente pena de multa". -/
def Penalty.fineOnly (p : Penalty) : Bool := p.fine && !p.prison && !p.securityMeasure

/-! ## Article 4 -/

/-- Source: DL 17/1991 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Voluntary payment is admitted only when the
infraction is punishable only with a fine. -/
def voluntaryPaymentAdmitted (p : Penalty) : Bool := p.fineOnly

/-- Source: DL 17/1991 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The voluntary payment is by the minimum of the fine. -/
def voluntaryPaymentAmount (fineMin : Cents) : Cents := fineMin

/-- Source: DL 17/1991 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The auto waits at the payment office for a period not
longer than 15 days. -/
def maxWaitDays : Nat := 15

/-- Source: DL 17/1991 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Days to send the unpaid auto to court after the
waiting period ends. -/
def courtRemissionDays : Nat := 5

/-- Outcome of the waiting period of art. 4 n.º 3. -/
inductive AutoOutcome
  | paid
  | sendToCourtBy (day : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 17/1991 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Given the day the auto is drawn up, the waiting
period chosen (`wait ≤ 15`) and the day of payment (if any): paid within the period, or sent to court within five
days after it ends. `none` when the waiting period exceeds 15 days. -/
def autoOutcome (autuacao wait : Nat) (paidOn : Option Nat) : Option AutoOutcome :=
  if wait ≤ maxWaitDays then
    match paidOn with
    | some d => if d ≤ autuacao + wait then some .paid else some (.sendToCourtBy (autuacao + wait + courtRemissionDays))
    | none => some (.sendToCourtBy (autuacao + wait + courtRemissionDays))
  else none

/-- An unpaid auto always reaches court at most 20 days after it was drawn up. -/
theorem latest_court_remission (a w : Nat) (po : Option Nat) (d : Nat)
    (h : autoOutcome a w po = some (.sendToCourtBy d)) : d ≤ a + 20 := by
  unfold autoOutcome at h
  split at h
  · rename_i hw
    unfold maxWaitDays at hw
    split at h
    · split at h
      · cases h
      · cases h; unfold courtRemissionDays; omega
    · cases h; unfold courtRemissionDays; omega
  · cases h

/-! ## Article 5 -/

/-- Outcome of the inquérito prévio. -/
inductive InquiryOutcome
  | notifyForPayment
  | remitToMP
  | nothingFurther
  deriving DecidableEq, Repr

/-- Source: DL 17/1991 [corpo] art. 5 n.º 1 (vigor 1900-01-01). At the end of the inquiry into an infraction not
witnessed by the authority: fine-only and not yet paid → notify for voluntary payment (a); any other penalty → remit
to the MP (b). A fine-only infraction already paid needs nothing further. -/
def inquiryOutcome (p : Penalty) (alreadyPaid : Bool) : InquiryOutcome :=
  if p.fineOnly then (if alreadyPaid then .nothingFurther else .notifyForPayment) else .remitToMP

/-- Source: DL 17/1991 [corpo] art. 5 n.º 2 (vigor 1900-01-01). When the payment period ends without payment, the
case is remitted to the MP. -/
def remitAfterPaymentPeriod (periodEnded paid : Bool) : Bool := periodEnded && !paid

/-- An infraction that carries prison or a security measure never goes to voluntary payment. -/
theorem inquiry_nonfine_goes_to_mp (p : Penalty) (b : Bool) (h : p.prison = true ∨ p.securityMeasure = true) :
    inquiryOutcome p b = .remitToMP := by
  rcases p with ⟨f, pr, s⟩
  cases f <;> cases pr <;> cases s <;> cases b <;> simp_all <;> rfl

/-! ## Article 7 -/

/-- Kind of auto reaching the court / MP. -/
inductive AutoKind
  | faithful        -- auto de notícia que faça fé em juízo (art. 3 n.ºs 1-3)
  | onReport        -- auto levantado nos termos do art. 3 n.º 4
  deriving DecidableEq, Repr

/-- Options of the MP on an art. 3 n.º 4 auto. -/
inductive MPDecision
  | accuse
  | archive
  | returnForMoreDiligences
  deriving DecidableEq, Repr

/-- Source: DL 17/1991 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Remitting to court an auto that "faça fé em juízo"
equals an accusation; an art. 3 n.º 4 auto does not (it goes to the MP, n.º 3). -/
def remissionIsAccusation : AutoKind → Bool
  | .faithful => true
  | .onReport => false

/-- Source: DL 17/1991 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The judge may (not must) order the return of an auto
that does not meet the legal requirements. -/
def returnForRegularizationAllowed (meetsRequirements : Bool) : Bool := !meetsRequirements

/-- Source: DL 17/1991 [corpo] art. 7 n.º 4 (vigor 1900-01-01). The CPP rules on provisional suspension of the
process apply iff the infraction is punishable with prison. -/
def provisionalSuspensionApplies (p : Penalty) : Bool := p.prison

/-! ## Article 9 -/

/-- Source: DL 17/1991 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Constitution as arguido is not mandatory. -/
def arguidoConstitutionMandatory : Bool := false

/-- Source: DL 17/1991 [corpo] art. 9 n.º 3 (vigor 1900-01-01). No assistente and no civil claim are admitted. -/
def assistenteOrCivilClaimAdmitted : Bool := false

/-- Source: DL 17/1991 [corpo] art. 9 n.º 2 (vigor 1900-01-01). A defensor is mandatory when the infraction carries
prison or a security measure, and in the cases of art. 11 (`art11Case`: n.º 2 arguido not notifiable, n.º 3
fine-only arguido absent without counsel, n.º 4 second absence). -/
def defensorMandatory (p : Penalty) (art11Case : Bool) : Bool := p.prison || p.securityMeasure || art11Case

/-! ## Article 10 -/

/-- Source: DL 17/1991 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The arguido may request voluntary payment at any
time before the hearing starts, only for fine-only infractions. -/
def inCourtPaymentAllowed (p : Penalty) (hearingStarted : Bool) : Bool := p.fineOnly && !hearingStarted

/-- Source: DL 17/1991 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Amount liquidated: minimum fine plus the minimum
taxa de justiça and the other sums. -/
def inCourtPaymentAmount (fineMin taxaMin otherSums : Cents) : Cents := fineMin + taxaMin + otherSums

/-- Source: DL 17/1991 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The judge sets a trial date when there was no
voluntary payment or the infraction carries prison or a security measure. -/
def trialDateSet (p : Penalty) (paid : Bool) : Bool := !paid || p.prison || p.securityMeasure

/-- Paying in court never costs less than paying under art. 4 (non-negative costs). -/
theorem in_court_payment_not_cheaper (fm tm os : Cents) (ht : 0 ≤ tm) (ho : 0 ≤ os) :
    voluntaryPaymentAmount fm ≤ inCourtPaymentAmount fm tm os := by
  unfold voluntaryPaymentAmount inCourtPaymentAmount; unfold Cents at *; omega

/-- Under art. 10, every case that is not fine-only goes to trial, whatever "payment" happened. -/
theorem nonfine_always_tried (p : Penalty) (paid : Bool) (h : p.fineOnly = false) (hf : p.fine = true) :
    trialDateSet p paid = true := by
  rcases p with ⟨f, pr, s⟩
  subst hf
  cases pr <;> cases s <;> cases paid <;> simp_all [Penalty.fineOnly, trialDateSet]

/-! ## Article 11 -/

/-- Source: DL 17/1991 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Minimum days of notice of the trial date. -/
def minNoticeDays : Nat := 10

/-- Source: DL 17/1991 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Notification of the trial date is timely iff made
at least 10 days before the trial. -/
def noticeTimely (notifDay trialDay : Nat) : Bool := notifDay + minNoticeDays ≤ trialDay

/-- Source: DL 17/1991 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The participant's appearance, requested in duly
justified cases, is mandatory. -/
def participantMustAppear (requested justified : Bool) : Bool := requested && justified

/-- Source: DL 17/1991 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The arguido's presence at trial is mandatory unless
the infraction is fine-only. -/
def presenceMandatory (p : Penalty) : Bool := !p.fineOnly

/-- What happens at a hearing. -/
inductive HearingStep
  | proceed
  | adjourn
  | judgedAsPresentWithDefensor
  deriving DecidableEq, Repr

/-- Source: DL 17/1991 [corpo] art. 11 n.ºs 2-5 (vigor 1900-01-01). Hearing step given whether the arguido could be
notified, is present, and whether this is already the adjourned date. Not notifiable → defensor, process continues
without the arguido (n.º 2); fine-only absent → proceeds with counsel / appointed defensor (n.º 3); mandatory presence
and first absence → new date; second absence → judged as present, with defensor (n.ºs 4-5). -/
def hearingStep (p : Penalty) (notifiable present adjourned : Bool) : HearingStep :=
  if !notifiable then .judgedAsPresentWithDefensor
  else if present then .proceed
  else if !presenceMandatory p then .judgedAsPresentWithDefensor
  else if adjourned then .judgedAsPresentWithDefensor
  else .adjourn

/-- Source: DL 17/1991 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Costs are aggravated iff the trial was adjourned for
the arguido's absence. -/
def costsAggravated (adjournedForAbsence : Bool) : Bool := adjournedForAbsence

/-- At most one adjournment for absence: on the adjourned date the hearing never adjourns again. -/
theorem no_second_adjournment (p : Penalty) (n pr : Bool) : hearingStep p n pr true ≠ .adjourn := by
  unfold hearingStep; cases n <;> cases pr <;> simp <;> split <;> simp

/-! ## Article 12 -/

/-- Source: DL 17/1991 [corpo] art. 12 n.º 1 (vigor 1900-01-01). At most three prosecution witnesses per infraction. -/
def maxProsecutionWitnesses (infractions : Nat) : Nat := 3 * infractions

/-- Source: DL 17/1991 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Each accused may produce as many defence witnesses as
the prosecution may produce. -/
def maxDefenceWitnessesPerAccused (infractions : Nat) : Nat := maxProsecutionWitnesses infractions

/-- Source: DL 17/1991 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Total defence cap with several accused. -/
def maxDefenceWitnessesTotal (infractions accused : Nat) : Nat := accused * maxDefenceWitnessesPerAccused infractions

/-- Source: DL 17/1991 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Defence witnesses may be indicated from the
notification up to seven days before trial, or presented orally at trial before the prosecution witnesses are heard. -/
def defenceWitnessTimely (notifDay trialDay day : Nat) (oralAtTrial prosecutionHearingStarted : Bool) : Bool :=
  (notifDay ≤ day && day + 7 ≤ trialDay) || (oralAtTrial && !prosecutionHearingStarted)

/-- Source: DL 17/1991 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Witnesses indicated before trial are notified
without an order unless the arguido undertook to bring them. -/
def witnessesNotifiedByCourt (indicatedBeforeTrial arguidoBrings : Bool) : Bool := indicatedBeforeTrial && !arguidoBrings

/-- Timely notice (art. 11) always leaves the arguido a window to indicate defence witnesses in writing: the
notification day itself is within it, and the window lasts at least three days. -/
theorem witness_window (n t : Nat) (h : noticeTimely n t = true) :
    defenceWitnessTimely n t n false false = true ∧ defenceWitnessTimely n t (n + 3) false false = true := by
  unfold noticeTimely minNoticeDays at h
  unfold defenceWitnessTimely
  simp at h ⊢; omega

/-! ## Article 13 -/

/-- Source: DL 17/1991 [corpo] art. 13 n.º 1 (vigor 1900-01-01). In fine-only cases the MP may accuse orally. -/
def oralAccusationAllowed (p : Penalty) : Bool := p.fineOnly

/-- Source: DL 17/1991 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The court appoints a pessoa idónea when the
infraction carries prison, the MP is absent at the start and neither it nor its substitute can appear at once. -/
def appointSuitablePerson (p : Penalty) (mpPresent substituteAvailable : Bool) : Bool :=
  p.prison && !mpPresent && !substituteAvailable

/-- Source: DL 17/1991 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Maximum minutes of the single, non-extendable closing
speech of the MP and of the defensor. -/
def maxClosingMinutes : Nat := 30

/-- Source: DL 17/1991 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Closing speeches are lawful iff each side speaks at
most once and for at most 30 minutes. -/
def closingLawful (turns minutes : Nat) : Bool := turns ≤ 1 && minutes ≤ maxClosingMinutes

/-! ## Article 15 -/

/-- Source: DL 17/1991 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Detention in flagrante delicto iff the infraction
carries prison and the offender is over 18 (age in completed years, read as "has completed 18"). -/
def detentionDue (p : Penalty) (flagrante : Bool) (age : Nat) : Bool := flagrante && p.prison && 18 ≤ age

/-- Strict reading of "mais de 18 anos": at least 19 completed years. -/
def detentionDueStrict (p : Penalty) (flagrante : Bool) (age : Nat) : Bool := flagrante && p.prison && 18 < age

/-- Source: DL 17/1991 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Under 18 at the time of the fact: auto under art. 3
n.º 1 sent to the MP for inquiry. -/
def autoToMPForMinor (p : Penalty) (flagrante : Bool) (ageAtFact : Nat) : Bool := flagrante && p.prison && ageAtFact < 18

/-- Source: DL 17/1991 [corpo] art. 15 n.º 3 (vigor 1900-01-01). At most three witnesses of the occurrence and three
defence witnesses are notified at the detention. -/
def flagranteWitnessesOk (prosecution defence : Nat) : Bool := prosecution ≤ 3 && defence ≤ 3

/-- Appearance after detention. -/
inductive Appearance
  | immediate
  | releasedToAppearOn (day : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 17/1991 [corpo] art. 15 n.ºs 4-5 (vigor 1900-01-01). If the court is open and can take cognizance at
once, immediate appearance; otherwise release with appearance on the first working day (`nextWorkingDay`, a
calendar parameter) and remission of the auto to the MP. -/
def appearance (courtAvailable : Bool) (nextWorkingDay : Nat) : Appearance :=
  if courtAvailable then .immediate else .releasedToAppearOn nextWorkingDay

/-- Completed-18 reading: every flagrante prison case is either detention or auto-to-MP. -/
theorem age_partition_completed (p : Penalty) (a : Nat) (hp : p.prison = true) :
    detentionDue p true a = true ∨ autoToMPForMinor p true a = true := by
  unfold detentionDue autoToMPForMinor; simp [hp]; omega

/-- Strict reading: an 18-year-old falls under neither n.º 1 nor n.º 2. -/
theorem age18_gap_strict (p : Penalty) :
    detentionDueStrict p true 18 = false ∧ autoToMPForMinor p true 18 = false := by
  unfold detentionDueStrict autoToMPForMinor; simp

/-! ## Article 16 -/

/-- Source: DL 17/1991 [corpo] art. 16 (vigor 1900-01-01). Hour limit for the start of the hearing in processo
sumário: 48 hours, or five days (120 h) in the art. 19 cases. -/
def summaryHourLimit (art19Case : Bool) : Nat := if art19Case then 5 * 24 else 48

/-- Source: DL 17/1991 [corpo] art. 16 (vigor 1900-01-01). Summary trial iff detained in flagrante for a
prison-punishable infraction by a judicial authority or police entity, and the hearing starts within the limit. -/
def summaryTrial (p : Penalty) (flagrante byAuthority art19Case : Bool) (detentionHour hearingHour : Nat) : Bool :=
  flagrante && p.prison && byAuthority && detentionHour ≤ hearingHour &&
    hearingHour ≤ detentionHour + summaryHourLimit art19Case

/-- Art. 19 day reading: hearing on or before the fifth calendar day after the detention day. -/
def withinFifthDay (detentionHour hearingHour : Nat) : Bool := hearingHour / 24 ≤ detentionHour / 24 + 5

/-- Art. 16 ("cinco dias", in hours) and art. 19 ("quinto dia posterior", a calendar day) differ: detention at
08:00 on day 0, hearing at 15:00 on day 5 is within the fifth day but 127 h later. -/
theorem art16_art19_readings_differ (p : Penalty) (hp : p.prison = true) :
    withinFifthDay 8 (5 * 24 + 15) = true ∧ summaryTrial p true true true 8 (5 * 24 + 15) = false := by
  simp [withinFifthDay, summaryTrial, summaryHourLimit, hp]

/-- Art. 15 n.º 5 + art. 16: detention on a Friday at 20:00 (day 4), court closed, appearance on Monday (day 7) at
10:00 — 62 h later — is outside processo sumário unless an art. 19 ground exists. -/
theorem weekend_release_loses_summary (p : Penalty) (hp : p.prison = true) :
    appearance false 7 = .releasedToAppearOn 7 ∧
    summaryTrial p true true false (4 * 24 + 20) (7 * 24 + 10) = false := by
  simp [appearance, summaryTrial, summaryHourLimit, hp]

/-! ## Article 18 -/

/-- Source: DL 17/1991 [corpo] art. 18 (vigor 1900-01-01). The court remits the case to the MP for inquiry when it
deems the summary form inadmissible or inconvenient, namely: (a) legally inadmissible, (b) complex case, (c) evidence
needed that cannot foreseeably be gathered within five days after detention; the list is open. -/
def remitToMPForInquiry (legallyInadmissible complex evidenceFitsFiveDays evidenceNeeded otherInconvenience : Bool) :
    Bool :=
  legallyInadmissible || complex || (evidenceNeeded && !evidenceFitsFiveDays) || otherInconvenience

/-- Source: DL 17/1991 [corpo] art. 18 (vigor 1900-01-01). The remission order is not appealable. -/
def remissionAppealable : Bool := false

/-- Source: DL 17/1991 [corpo] art. 19 c) (vigor 1900-01-01). Adjournment (within the summary form) for essential
evidence that can foreseeably be gathered by the fifth day after detention. -/
def adjournForEvidence (evidenceNeeded evidenceFitsFiveDays : Bool) : Bool := evidenceNeeded && evidenceFitsFiveDays

/-- Art. 18 c) and art. 19 c) partition the cases where essential evidence is needed: exactly one applies. -/
theorem art18c_art19c_partition (fits : Bool) :
    (adjournForEvidence true fits = true) ≠ (remitToMPForInquiry false false fits true false = true) := by
  cases fits <;> decide

end Law.Acts.DL_17_1991.P007
