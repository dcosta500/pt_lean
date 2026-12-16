import Law.Common

/-!
# Lei 39/2012 (acesso e exercício de atividades de DT e técnico de exercício físico) — batch 007

## Articles formalized (context `corpo`)
* 13: application requirements (n.º 1), 20-day decision period with tacit approval and the certificate plus
  proof of fee payment standing as the title (n.º 2), EU/EEA recognition titles issued with the recognition
  decision (n.º 3).
* 14: revocation on falsity (n.º 1), caducity without successful continuing training in five years (n.º 2),
  automatic revalidation once the requirement is met (n.º 3).
* 15: certification of training entities (IPDJ competent, n.º 1 a)), 10-day electronic communication (n.º 2),
  effect only after payment of the fees (n.º 3), completeness of the prior communication of each action (n.º 4).
* 22: 48-hour deadline to send autos de notícia to the ASAE (n.º 2).
* 25: accessory sanctions (list, two-year cap from the conviction, publicity by one of two means, 30-day posting).
* 28: split of the coima proceeds 60/30/10.
* 34: transitional titles of DT registered under DL 271/2009 (n.º 1), one-year free request period (n.º 2).
* 36: entry into force 90 days after publication.

## Modelling choices and readings
* Day periods are counted in calendar days with `Date.addDays` and the deadline day itself counts. The statute
  does not say how; if the general administrative counting rules (business days) apply, the deadline date must be
  computed by the caller — the tacit-approval rule also exists in a form taking the deadline date (`outcomeBy`).
* Art. 13 n.º 2: "candidaturas regularmente recebidas" and the existence of an express decision are inputs. The
  tacit approval yields a title only together with proof of fee payment ("acompanhados do comprovativo de
  pagamento da taxa devida").
* Art. 14 n.º 2: the five-year window, the number of credits required and their certification are fixed by portaria
  (not in the DB text here): `minCredits` is a parameter, and "com aproveitamento … entidade certificada" is the
  number of credits counted.
* Art. 22 n.º 2: "no prazo máximo de 48 horas" is in hours from the verification of the infraction (`Nat` hours).
* Art. 25 n.º 2: the end of an accessory sanction is at most two years after the condemnatory decision, encoded as
  same month and day two years later (last day of the month if missing).
* Art. 28: shares in milli-percent; amounts exact via `Law.scaled`.
* Art. 34 n.º 1 vs art. 14 n.º 2: art. 34 gives transitional DT titles "validade indeterminada", while art. 14 n.º 2
  says "O título profissional caduca sempre que" training is missing. Read as lex specialis (no caducity for those
  titles) or as a general rule that still applies; `titleValid` carries the flag `transitionalExempt` and
  `transitional_readings_differ` shows the two readings differ exactly for a transitional title without training.
  This is a note on interpretation, not a finding: "validade indeterminada" can mean "without expiry date".
* Art. 34 n.º 2: "no prazo máximo de um ano" from the entry into force, same month and day one year later.
* Art. 36: publication date 2012-08-28 (from the DB header of the act); entry into force on day `+90`, i.e.
  2012-11-26 (`entryIntoForce_eq`). "90 dias após" read as the 90th day after publication.

## Findings
None.

## Left out
Art. 13 n.º 4 (models of the title by despacho), art. 15 n.º 1 b) (further requirements by portaria) and the
Portaria 851/2010 procedure, art. 22 n.º 1 (competence of the ASAE), art. 25 n.º 3 b) choice of newspaper
(judgment). Who decides the accessory sanctions and whether to apply them ("podem") is discretionary.
-/

namespace Law.Acts.Lei_39_2012.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Article 13 -/

/-- Kind of professional title. -/
inductive Title | dt | tecnicoExercicio
  deriving DecidableEq, Repr

/-- An application for a title. -/
structure Application where
  title : Title
  hasIdentification : Bool
  hasCertificateOrDiploma : Bool
  received : Date
  deriving Repr

/-- Source: Lei 39/2012 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Application to the IPDJ is instructed with
identification and certificate of qualifications or diploma. -/
def applicationComplete (a : Application) : Bool :=
  a.hasIdentification && a.hasCertificateOrDiploma

/-- Source: Lei 39/2012 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The IPDJ issues the title within 20 days of
receipt of a regularly received application (calendar-day reading). -/
def issueDeadline (a : Application) : Date := a.received.addDays 20

/-- Outcome of an application. -/
inductive Outcome | expressDecision | pending | tacitTitle | tacitNoFeeProof
  deriving DecidableEq, Repr

/-- Source: Lei 39/2012 [corpo] art. 13 n.º 2 (vigor 1900-01-01). With a deadline date given: after the deadline
without express decision the request is tacitly approved, and the certificate stands as the title only with proof
of fee payment. `regular` = "candidatura regularmente recebida". -/
def outcomeBy (deadline : Date) (regular expressDecided feePaid : Bool) (today : Date) : Option Outcome :=
  if !regular then none
  else if expressDecided then some .expressDecision
  else if today ≤ deadline then some .pending
  else if feePaid then some .tacitTitle
  else some .tacitNoFeeProof

/-- Source: Lei 39/2012 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Outcome with the 20-calendar-day deadline. -/
def outcome (a : Application) (expressDecided feePaid : Bool) (today : Date) : Option Outcome :=
  outcomeBy (issueDeadline a) (applicationComplete a) expressDecided feePaid today

/-- An incomplete application (n.º 1) never reaches tacit approval. -/
theorem incomplete_no_tacit (a : Application) (e f : Bool) (t : Date)
    (h : applicationComplete a = false) : outcome a e f t = none := by
  simp [outcome, outcomeBy, h]

/-- Tacit approval yields a title only with proof of fee payment. -/
theorem tacit_needs_fee (d : Date) (r e : Bool) (t : Date) :
    outcomeBy d r e false t ≠ some .tacitTitle := by
  unfold outcomeBy; split <;> (try split) <;> (try split) <;> simp_all

/-- Source: Lei 39/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). A title by recognition of EU/EEA qualifications
is issued on the date of the recognition decision. -/
def recognitionIssueDate (recognitionDecision : Date) : Date := recognitionDecision

/-! ## Article 14 -/

/-- State of a title. -/
structure TitleState where
  /-- falsity of a supporting element established (n.º 1) -/
  falsityFound : Bool
  /-- credits of continuing training obtained with success at a certified entity in the current five-year window -/
  creditsInWindow : Nat
  /-- the window (five years since issue or last revalidation) has ended -/
  windowEnded : Bool
  /-- transitional DT title under art. 34 n.º 1 -/
  transitional : Bool
  deriving Repr

/-- Source: Lei 39/2012 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The IPDJ must promote revocation when falsity
of any supporting element is concluded. -/
def mustRevoke (s : TitleState) : Bool := s.falsityFound

/-- Source: Lei 39/2012 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The training requirement: at least the
portaria's minimum of credits within the five-year period. -/
def trainingMet (minCredits : Nat) (s : TitleState) : Bool := decide (minCredits ≤ s.creditsInWindow)

/-- Source: Lei 39/2012 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Caducity: the five-year window ended without
the training requirement. With `transitionalExempt`, titles of art. 34 n.º 1 never lapse (reading). -/
def lapsed (transitionalExempt : Bool) (minCredits : Nat) (s : TitleState) : Bool :=
  !(transitionalExempt && s.transitional) && s.windowEnded && !trainingMet minCredits s

/-- Source: Lei 39/2012 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Revalidation is automatic as soon as the
training requirement is met. -/
def revalidated (minCredits : Nat) (s : TitleState) : Bool := trainingMet minCredits s

/-- Source: Lei 39/2012 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Transitional DT title: indefinite validity;
validity of any title combines art. 14 n.º 1 and 2. -/
def titleValid (transitionalExempt : Bool) (minCredits : Nat) (s : TitleState) : Bool :=
  !mustRevoke s && !lapsed transitionalExempt minCredits s

/-- Meeting the requirement before the window ends always prevents caducity and revalidates. -/
theorem training_prevents_lapse (x : Bool) (m : Nat) (s : TitleState) (h : trainingMet m s = true) :
    lapsed x m s = false ∧ revalidated m s = true := by
  simp [lapsed, revalidated, h]

/-- The two readings of art. 34 n.º 1 vs art. 14 n.º 2 differ exactly for a transitional title whose
window ended without training (and without falsity). -/
theorem transitional_readings_differ (m : Nat) (s : TitleState) :
    titleValid true m s ≠ titleValid false m s ↔
      (s.transitional = true ∧ s.windowEnded = true ∧ trainingMet m s = false ∧ s.falsityFound = false) := by
  cases h1 : s.transitional <;> cases h2 : s.windowEnded <;> cases h3 : trainingMet m s <;>
    cases h4 : s.falsityFound <;> simp [titleValid, lapsed, mustRevoke, h1, h2, h3, h4]

/-- Falsity defeats even a transitional title under either reading. -/
theorem falsity_defeats (x : Bool) (m : Nat) (s : TitleState) (h : s.falsityFound = true) :
    titleValid x m s = false := by simp [titleValid, mustRevoke, h]

/-! ## Article 15 -/

/-- Source: Lei 39/2012 [corpo] art. 15 n.º 1 a) (vigor 1900-01-01). The IPDJ is the competent entity for the
certification of training entities. -/
inductive Certifier | ipdj | other
  deriving DecidableEq, Repr

/-- Source: Lei 39/2012 [corpo] art. 15 n.º 1 a) (vigor 1900-01-01). Only a certification by the IPDJ counts. -/
def competentCertifier (c : Certifier) : Bool := c == .ipdj

/-- Source: Lei 39/2012 [corpo] art. 15 n.º 2 (vigor 1900-01-01). A certification (express or tacit) is
communicated electronically to the central service within 10 days. -/
def communicationOnTime (certification communicated : Date) : Bool :=
  decide (communicated ≤ certification.addDays 10)

/-- Source: Lei 39/2012 [corpo] art. 15 n.º 3 (vigor 1900-01-01). The certification produces effects only once
the fees due on application have been paid. -/
def certificationEffective (c : Certifier) (certified feesPaid : Bool) : Bool :=
  competentCertifier c && certified && feesPaid

/-- Prior communication of a training action. -/
structure ActionNotice where
  identification : Bool   -- start date, duration, schedule, place
  contents : Bool         -- copy / electronic access / indication
  contentsPreviouslyProvided : Bool
  contentsIndicated : Bool
  trainersIdentified : Bool
  trainersCV : Bool
  cvPreviouslyProvided : Bool
  deriving Repr

/-- Source: Lei 39/2012 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Completeness of the mera comunicação prévia:
a) identification; b) contents, or simple indication if previously made available; c) trainers with CV, unless
previously made available. -/
def noticeComplete (n : ActionNotice) : Bool :=
  n.identification &&
  (n.contents || (n.contentsPreviouslyProvided && n.contentsIndicated)) &&
  n.trainersIdentified && (n.trainersCV || n.cvPreviouslyProvided)

/-- Trainers must always be identified, even when CVs were provided earlier. -/
theorem trainers_always_identified (n : ActionNotice) (h : noticeComplete n = true) :
    n.trainersIdentified = true := by
  simp [noticeComplete] at h; exact h.1.2

/-! ## Article 22 -/

/-- Source: Lei 39/2012 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Autos de notícia are sent to the ASAE within
at most 48 hours (hours since the verification of the infraction). -/
def autoOnTime (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 48)

/-! ## Article 25 -/

/-- Source: Lei 39/2012 [corpo] art. 25 n.º 1 (vigor 1900-01-01). The accessory sanctions, a) to e). -/
inductive Accessory
  | interdicaoDT | interdicaoTecnico | interdicaoEntidadeFormadora | interdicaoAtividadesInstalacao
  | encerramentoInstalacao
  deriving DecidableEq, Repr

/-- Source: Lei 39/2012 [corpo] art. 25 n.º 1 c) (vigor 1900-01-01). Interdiction of a training entity entails the
coercive closure of its ongoing actions. -/
def closesOngoingActions (a : Accessory) : Bool := a == .interdicaoEntidadeFormadora

/-- Source: Lei 39/2012 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Latest end of an accessory sanction: two years
from the condemnatory decision. -/
def accessoryMaxEnd (decision : Date) : Date := addYears decision 2

/-- Source: Lei 39/2012 [corpo] art. 25 n.º 2 (vigor 1900-01-01). A sanction ending on `e` respects the cap. -/
def accessoryWithinCap (decision e : Date) : Bool := decide (e ≤ accessoryMaxEnd decision)

/-- Publicity means. -/
inductive Publicity | afixacao (days : Nat) | jornal
  deriving DecidableEq, Repr

/-- Source: Lei 39/2012 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Publicity by one of the two means; posting is
for 30 days, in the sports facility itself, visibly. -/
def publicityValid (atFacilityVisibly : Bool) : Publicity → Bool
  | .afixacao d => d == 30 && atFacilityVisibly
  | .jornal => true

/-- The cap is never earlier than the decision. -/
theorem accessory_cap_after (t : Date) (hd : t.d ≤ 31) : t < accessoryMaxEnd t := by
  show t.key < (accessoryMaxEnd t).key
  simp only [Date.key, accessoryMaxEnd, addYears]
  omega

/-! ## Article 28 -/

/-- Source: Lei 39/2012 [corpo] art. 28 a) (vigor 1900-01-01). State share, 60 % (milli-percent). -/
def shareEstado : Rate := 60000
/-- Source: Lei 39/2012 [corpo] art. 28 b) (vigor 1900-01-01). ASAE share, 30 %. -/
def shareASAE : Rate := 30000
/-- Source: Lei 39/2012 [corpo] art. 28 c) (vigor 1900-01-01). IPDJ share, 10 %. -/
def shareIPDJ : Rate := 10000

/-- Source: Lei 39/2012 [corpo] art. 28 (vigor 1900-01-01). Split of the coima proceeds (exact, 10⁻⁵ cent). -/
def split (total : Cents) : Int × Int × Int :=
  (scaled total shareEstado, scaled total shareASAE, scaled total shareIPDJ)

/-- The split distributes exactly the whole proceeds. -/
theorem split_exhaustive (total : Cents) :
    (split total).1 + (split total).2.1 + (split total).2.2 = scaled total 100000 := by
  simp only [split, scaled, shareEstado, shareASAE, shareIPDJ]; omega

/-! ## Article 36 and 34 -/

/-- Source: Lei 39/2012 [corpo] art. 36 (vigor 1900-01-01). Publication date of the law (DR n.º 166/2012,
2012-08-28). -/
def publication : Date := ⟨2012, 8, 28⟩

/-- Source: Lei 39/2012 [corpo] art. 36 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_eq : entryIntoForce = ⟨2012, 11, 26⟩ := by decide +kernel

/-- Source: Lei 39/2012 [corpo] art. 34 n.º 1 (vigor 1900-01-01). A DT registered with the IPDJ under
DL 271/2009 at the entry into force automatically holds the DT title, without formalities. -/
def automaticDTTitle (registeredAtEntryIntoForce : Bool) : Bool := registeredAtEntryIntoForce

/-- Source: Lei 39/2012 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Deadline of the free request of already
qualified professionals: one year from the entry into force. -/
def transitionalRequestDeadline : Date := addYears entryIntoForce 1

/-- Source: Lei 39/2012 [corpo] art. 34 n.º 2 (vigor 1900-01-01). A request on `d` by a professional qualified at
the entry into force is within the free transitional regime. -/
def transitionalRequestOk (qualifiedAtEntry : Bool) (d : Date) : Bool :=
  qualifiedAtEntry && decide (entryIntoForce ≤ d) && decide (d ≤ transitionalRequestDeadline)

/-- Source: Lei 39/2012 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The request is free of charge. -/
def transitionalRequestFee : Cents := 0

theorem transitionalRequestDeadline_eq : transitionalRequestDeadline = ⟨2013, 11, 26⟩ := by decide +kernel

end Law.Acts.Lei_39_2012.P007
