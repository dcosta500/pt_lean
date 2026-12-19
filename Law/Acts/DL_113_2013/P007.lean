import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 113/2013 (protection of animals used for scientific purposes) — batch 007

Articles formalized (context `decreto`): 21 (administrative permission of breeders, suppliers and users), 22
(instruction), 23 (decision), 25 (renewal and changes), 26 (suspension and closure), 27 (reopening), 35 (records of
the animal-welfare body), 38 (records on animals), 39 (dogs, cats and non-human primates), 41-A (inspections), 46
(project authorization), 47 (decision on a project), 49 (non-technical summaries), 51 (documentation), 56
(contraordenações), 57 (accessory sanctions), 58 (auto de notícia), 59 (distribution of the coimas), 64
(transitional rule). Nothing triaged (`results/triage/DL_113_2013_007.jsonl` is empty).

## Modelling choices and readings
* Day counts. Where the act says "dias úteis" (art. 26 n.º 5, art. 47) the count runs on a caller-supplied
  business-day predicate with `Law.Prazos.addC` (start day excluded). Other periods in days (arts. 22, 23, 25, 27,
  58) are kept as plain offsets on a day index: the act does not say how they are counted, and the counting regime
  lies outside it. Periods in years and months use `Law.Prazos.addMonths` (corresponding day, or last day of month).
* Art. 21 n.º 1: "válida por sete anos" = valid from the grant date up to and including the same calendar day seven
  years later. N.º 2 and 3: the application is complete when all ten elements and all eleven attachments are
  present; attachment 3 a) mentions the municipal use licence only "sempre que exigível" and 3 i) is required only
  "quando aplicável" (inputs).
* Art. 22: the clarification request may be made "por uma vez"; the documents request (n.º 3) requires "fundadas
  dúvidas" (input). The 30-day control visit runs from the receipt of the application or, if elements were
  requested, of those elements. With art. 23 n.º 1 the decision is due at most 60 days after that start:
  `decision_within_60`.
* Art. 26: when the deficiency can be remedied "num prazo curto" (input) only suspension is allowed (n.º 3);
  otherwise the director may choose suspension or closure. The suspension period is at most 90 days; closure orders a
  stop within a DGAV period of at most five business days.
* Art. 27 n.º 2: the decision deadline is 30 days after the end of the suspension period, "ou" 10 days after the
  control visit if one took place. Reading A: the visit-based deadline replaces the 30-day one; reading B: the earlier
  of the two applies. They coincide whenever the visit respects the 20-day limit of n.º 1
  (`reopening_readings_agree_if_visit_on_time`) and differ only for a late visit (`reopening_readings_differ`). The
  outcome of silence is in any case no tacit approval (`reopeningSilence`).
* Art. 41-A n.º 2: "pelo menos um terço dos utilizadores" is `3 · inspected ≥ users`; every breeder, supplier and user
  of non-human primates is inspected at least once a year. The "percentagem adequada" of unannounced inspections is
  an input.
* Art. 47: decision within 40 business days of receipt of the complete application, extendable once by at most 15
  business days if justified by complexity or multidisciplinarity (input), the extension being notified before the
  40-day term ends. Maximum 55 business days: `project_decision_le_55`.
* Art. 51: documentation is kept for three years from the end of the authorization or from the 40-business-day term
  of art. 47 n.º 1 (the caller picks the applicable base date), and, for projects with retrospective assessment, at
  least until that assessment ends ("sem prejuízo": the later of the two).
* Art. 56: amounts in cents. Negligence halves both limits (n.º 2). Attempt (n.º 3) is "especialmente atenuada":
  encoded with RGCO art. 18 n.º 3 (limits halved, `Law.Coimas.attenAllows`). A doloso attempt and a consummated
  negligent offence therefore have the same frame (`attempt_frame_eq_negligence`). All frames lie within the RGCO
  art. 17 general limits (`frames_within_rgco`).
* Art. 59: shares in milli-percent (10 % = 10000); the act gives no rounding rule, so amounts are exact (`scaled`).
* Art. 64: spent since 2018-01-01, encoded as written; "não ultrapasse 1 de janeiro de 2018" includes a project
  ending on that day.

## Findings
None.

## Notes (not findings)
* Art. 56 lists no coima for breach of the communication duty of art. 25 n.º 2 (15 days), nor of art. 49 n.º 6;
  operating after the seven-year validity without renewal is covered by k) (no authorization).
* Art. 51 n.º 1 counts from the 40-business-day term of art. 47 n.º 1 and ignores the extension of art. 47 n.º 2;
  the retention still lasts about three years, so nothing changes in substance.
* Art. 41-A n.º 2 says "sem prejuízo do disposto no número seguinte" but the primate rule it saves is in the same
  número (n.º 3 is about unannounced inspections and record keeping): a drafting slip with no effect.
* The art. 56 maxima (3740,00 € / 44 890,00 €) are slightly below the RGCO art. 17 defaults (3740,98 € / 44 891,81 €).

## Left out
Art. 21 n.º 4 and art. 25 n.º 2 (preferred electronic channel), art. 25 n.º 4, art. 26 n.º 2, art. 35 n.º 1 (list of
functions), art. 58 n.os 1, 2 and 4 (competences) carry no decidable condition; art. 26 n.º 6 and art. 57 n.º 2 are
kept as `Bool` duties.
-/

namespace Law.Acts.DL_113_2013.P007

open Law Law.Prazos

/-! ## Art. 21 — administrative permission -/

/-- Source: DL 113/2013 [decreto] art. 21 n.º 1 (vigor 2019-01-11). The administrative permission of a breeder,
supplier or user is "válida por sete anos": last day of validity. -/
def permitExpiry (grant : Date) : Date := addMonths grant (7 * 12)

/-- Source: DL 113/2013 [decreto] art. 21 n.º 1 (vigor 2019-01-11). Activity is lawful on `d` only with an
authorization and registration at DGAV, granted on `grant`, still within its seven years. -/
def mayOperate (authorizedAndRegistered : Bool) (grant d : Date) : Bool :=
  authorizedAndRegistered && decide (grant ≤ d) && decide (d ≤ permitExpiry grant)

/-- The ten elements of the application (art. 21 n.º 2 a)–j)). -/
structure ApplicationElements where
  name : Bool
  location : Bool
  taxNumber : Bool
  animals : Bool
  welfareSupervisor : Bool
  speciesInformation : Bool
  staffQualification : Bool
  veterinarian : Bool
  welfareBody : Bool
  complianceOfficer : Bool

/-- The eleven attachments (art. 21 n.º 3 a)–k)). -/
structure ApplicationAttachments where
  declaration : Bool
  useLicenceMentioned : Bool
  useLicenceRequired : Bool          -- "sempre que exigível"
  generalPlan : Bool
  networksPlan : Bool
  ventilationPlan : Bool
  description : Bool
  speciesList : Bool
  sanitaryProgramme : Bool
  nutritionProgramme : Bool
  scientificProject : Bool
  scientificProjectApplicable : Bool -- "quando aplicável"
  welfareAcceptance : Bool
  vetAcceptance : Bool

/-- Source: DL 113/2013 [decreto] art. 21 n.º 2 a)–j) and n.º 3 a)–k) (vigor 2019-01-11). The application for an
administrative permission is complete. -/
def applicationComplete (e : ApplicationElements) (a : ApplicationAttachments) : Bool :=
  e.name && e.location && e.taxNumber && e.animals && e.welfareSupervisor && e.speciesInformation &&
  e.staffQualification && e.veterinarian && e.welfareBody && e.complianceOfficer &&
  a.declaration && (!a.useLicenceRequired || a.useLicenceMentioned) && a.generalPlan && a.networksPlan &&
  a.ventilationPlan && a.description && a.speciesList && a.sanitaryProgramme && a.nutritionProgramme &&
  (!a.scientificProjectApplicable || a.scientificProject) && a.welfareAcceptance && a.vetAcceptance

/-- Seven years from 29 February end on 28 February. -/
example : permitExpiry ⟨2024, 2, 29⟩ = ⟨2031, 2, 28⟩ := by decide

/-! ## Arts. 22 and 23 — instruction and decision (day offsets) -/

/-- Source: DL 113/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). A clarification request is lawful only if it is
the first one and fixes a reply period of at most 10 days. -/
def clarificationRequestValid (previousRequests replyDays : Nat) : Bool :=
  previousRequests == 0 && replyDays ≤ 10

/-- Source: DL 113/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). A request to exhibit supporting documents needs
"fundadas dúvidas" and a reply period of at most 10 days. -/
def documentRequestValid (wellFoundedDoubts : Bool) (replyDays : Nat) : Bool :=
  wellFoundedDoubts && replyDays ≤ 10

/-- Source: DL 113/2013 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Start of the 30-day visit period: receipt of
the application, or of the elements of n.os 2 and 3 when requested. -/
def instructionStart (applicationReceived : Nat) (elementsReceived : Option Nat) : Nat :=
  elementsReceived.getD applicationReceived

/-- Source: DL 113/2013 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Last day for the DGAV control visit. -/
def visitDeadline (start : Nat) : Nat := start + 30

/-- Source: DL 113/2013 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Last day to close the instruction, write the
final report and send the file to the director-general: 15 days after the visit. -/
def reportDeadline (visit : Nat) : Nat := visit + 15

/-- Source: DL 113/2013 [decreto] art. 23 n.º 1 (vigor 2019-01-11). The director-general decides within 15 days of
the remittance of the file. -/
def decisionDeadline (remittance : Nat) : Nat := remittance + 15

/-- If every step meets its deadline, the decision falls at most 60 days after the start of the instruction. -/
theorem decision_within_60 (start visit remit dec : Nat) (hv : visit ≤ visitDeadline start)
    (hr : remit ≤ reportDeadline visit) (hd : dec ≤ decisionDeadline remit) : dec ≤ start + 60 := by
  unfold visitDeadline reportDeadline decisionDeadline at *; omega

/-- The clarification request can only be made once. -/
theorem no_second_clarification (n d : Nat) (h : 0 < n) : clarificationRequestValid n d = false := by
  unfold clarificationRequestValid; cases n <;> simp_all

/-! ## Art. 25 — renewal and changes -/

/-- Source: DL 113/2013 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Renewal is required on a significant change of
structure or function that may adversely affect animal welfare, or at the end of the validity. -/
def renewalRequired (significantChange mayAffectWelfare : Bool) (grant today : Date) : Bool :=
  (significantChange && mayAffectWelfare) || decide (permitExpiry grant < today)

/-- Source: DL 113/2013 [decreto] art. 25 n.os 2 and 3 (vigor 1900-01-01). A change in operation (structural
modification, transfer, cession, cessation, change of the persons of arts. 32 n.º 1 and 33) is communicated to DGAV
within 15 days of its occurrence; structural works must come with the plans. -/
def changeCommunicationOk (occurred communicated : Nat) (structuralWorks plansAttached : Bool) : Bool :=
  decide (occurred ≤ communicated) && decide (communicated ≤ occurred + 15) && (!structuralWorks || plansAttached)

/-! ## Art. 26 — suspension and closure -/

inductive Measure | none | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 113/2013 [decreto] art. 26 n.os 1 and 3 (vigor 1900-01-01). Measures available to the
director-general: none if requirements are met; only suspension when the situation can be remedied in a short
period; otherwise suspension or closure. -/
def measureAllowed (compliant remediableShortly : Bool) : Measure → Bool
  | .none => compliant
  | .suspension => !compliant
  | .closure => !compliant && !remediableShortly

/-- Source: DL 113/2013 [decreto] art. 26 n.º 4 (vigor 1900-01-01). The suspension order fixes a remedy period of
at most 90 days; if the corrective measures are not taken, closure and cancellation follow. -/
def suspensionPeriodValid (days : Nat) : Bool := days ≤ 90

/-- Source: DL 113/2013 [decreto] art. 26 n.º 4 (vigor 1900-01-01). Consequence at the end of the suspension
period. -/
def afterSuspension (correctiveMeasuresTaken : Bool) : Measure :=
  if correctiveMeasuresTaken then .suspension else .closure

/-- Source: DL 113/2013 [decreto] art. 26 n.º 5 (vigor 1900-01-01). After notification of closure, the period fixed
by DGAV for stopping activity must not exceed five business days (counted on `biz`). -/
def closurePeriodValid (biz : Nat → Bool) (notified stopBy : Nat) : Bool :=
  decide (stopBy ≤ addC biz notified 5)

/-- Source: DL 113/2013 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Compulsory closure may be requested if activity
continues after the fixed period. -/
def compulsoryClosure (stopBy activityEnded : Nat) : Bool := decide (stopBy < activityEnded)

/-- Source: DL 113/2013 [decreto] art. 26 n.º 6 (vigor 1900-01-01). During suspension or after cancellation the
holder must keep ensuring animal welfare. -/
def welfareDutyMet (suspendedOrCancelled welfareEnsured : Bool) : Bool :=
  !suspendedOrCancelled || welfareEnsured

/-- A remediable deficiency never permits closure. -/
theorem remediable_no_closure (c : Bool) : measureAllowed c true .closure = false := by
  cases c <;> rfl

/-! ## Art. 27 — reopening -/

/-- Source: DL 113/2013 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Control visit within 20 days after the end of
the suspension period. -/
def reopeningVisitDeadline (suspensionEnd : Nat) : Nat := suspensionEnd + 20

/-- Source: DL 113/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Reading A: the decision deadline is 10 days
after the visit if there was one, otherwise 30 days after the end of the suspension period. -/
def reopeningDeadlineA (suspensionEnd : Nat) (visit : Option Nat) : Nat :=
  match visit with
  | some v => v + 10
  | none => suspensionEnd + 30

/-- Source: DL 113/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Reading B: the earlier of the two periods. -/
def reopeningDeadlineB (suspensionEnd : Nat) (visit : Option Nat) : Nat :=
  match visit with
  | some v => min (v + 10) (suspensionEnd + 30)
  | none => suspensionEnd + 30

inductive SilenceOutcome | tacitApproval | noTacitApproval
  deriving DecidableEq, Repr

/-- Source: DL 113/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Missing the deadline gives no tacit approval
(the interested party may go to the administrative courts). -/
def reopeningSilence : SilenceOutcome := .noTacitApproval

/-- With a visit within the 20 days of n.º 1, both readings give the same deadline. -/
theorem reopening_readings_agree_if_visit_on_time (e v : Nat) (h : v ≤ reopeningVisitDeadline e) :
    reopeningDeadlineA e (some v) = reopeningDeadlineB e (some v) := by
  unfold reopeningVisitDeadline at h; simp [reopeningDeadlineA, reopeningDeadlineB]; omega

/-- They differ exactly when the visit is late (after day 20). -/
theorem reopening_readings_differ (e v : Nat) :
    reopeningDeadlineA e (some v) ≠ reopeningDeadlineB e (some v) ↔ reopeningVisitDeadline e < v := by
  unfold reopeningVisitDeadline; simp [reopeningDeadlineA, reopeningDeadlineB]; omega

/-! ## Arts. 35, 38, 39 — record retention -/

/-- Source: DL 113/2013 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Records of the opinions and decisions of the
animal-welfare body are kept for at least three years. -/
def welfareBodyRetentionUntil (recorded : Date) : Date := addMonths recorded (3 * 12)

/-- Source: DL 113/2013 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Records on animals are kept for at least five
years. -/
def animalRecordsRetentionUntil (recorded : Date) : Date := addMonths recorded (5 * 12)

/-- Source: DL 113/2013 [decreto] art. 38 n.º 1 a)–g) (vigor 1900-01-01). Required items of the records; item g)
(projects in which the animals were used) only for users. -/
def animalRecordsComplete (isUser a b c d e f g : Bool) : Bool :=
  a && b && c && d && e && f && (!isUser || g)

inductive Species | dog | cat | nonHumanPrimate | other
  deriving DecidableEq, Repr

/-- Source: DL 113/2013 [decreto] art. 39 n.os 1–3 (vigor 1900-01-01). Dogs, cats and non-human primates need the
records of n.º 1 (item d) only for primates) and an individual history file. -/
def specialRecordsComplete (s : Species) (identity birth bredForProcedures captiveOffspring history : Bool) : Bool :=
  match s with
  | .other => true
  | .nonHumanPrimate => identity && birth && bredForProcedures && captiveOffspring && history
  | _ => identity && birth && bredForProcedures && history

/-- Source: DL 113/2013 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Kept at least three years after death or
rehoming of the animal. -/
def specialRecordsRetentionUntil (deathOrRehoming : Date) : Date := addMonths deathOrRehoming (3 * 12)

/-! ## Art. 41-A — inspections -/

/-- Source: DL 113/2013 [decreto] art. 41-A n.º 2 (vigor 2019-01-11). The annual plan inspects at least one third of
the users and every breeder, supplier and user of non-human primates. -/
def annualInspectionsOk (users inspectedUsers primateEstablishments inspectedPrimate : Nat) : Bool :=
  decide (users ≤ 3 * inspectedUsers) && decide (primateEstablishments ≤ inspectedPrimate)

/-- Source: DL 113/2013 [decreto] art. 41-A n.º 3 (vigor 2019-01-11). Inspection records are kept for at least five
years; an adequate share of inspections is unannounced (input). -/
def inspectionRecordsUntil (inspection : Date) : Date := addMonths inspection (5 * 12)

/-- At least ⌈users/3⌉ users must be inspected each year. -/
theorem inspections_at_least_ceil_third (u i p q : Nat) (h : annualInspectionsOk u i p q = true) :
    (u + 2) / 3 ≤ i := by
  simp [annualInspectionsOk] at h; omega

/-! ## Arts. 46, 47, 49, 51 — projects -/

/-- Source: DL 113/2013 [decreto] art. 46 n.os 1 and 3 (vigor 1900-01-01). A project can be authorized only after
project evaluation and severity classification, for at most five years. -/
def projectAuthorizable (evaluated severityClassified : Bool) (start finish : Date) : Bool :=
  evaluated && severityClassified && decide (finish ≤ addMonths start (5 * 12))

/-- Source: DL 113/2013 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Multiple generic projects of one user may share
one authorization if they meet regulatory requirements or use animals for production or diagnosis with established
methods. -/
def multipleGenericAllowed (sameUser regulatory productionOrDiagnosis : Bool) : Bool :=
  sameUser && (regulatory || productionOrDiagnosis)

/-- Source: DL 113/2013 [decreto] art. 47 n.º 2 (vigor 2019-01-11). An extension is valid if justified, at most 15
business days, and notified before the 40-business-day term. -/
def extensionValid (biz : Nat → Bool) (received : Nat) (justified : Bool) (extra notified : Nat) : Bool :=
  justified && extra ≤ 15 && decide (notified ≤ addC biz received 40)

/-- Source: DL 113/2013 [decreto] art. 47 n.os 1 and 2 (vigor 2019-01-11). Day by which the decision on a project
application (received complete on `received`) must be communicated: 40 business days, plus a valid extension. -/
def projectDecisionDeadline (biz : Nat → Bool) (received : Nat) (ext : Option (Bool × Nat × Nat)) : Nat :=
  match ext with
  | some (j, extra, notified) =>
      if extensionValid biz received j extra notified then addC biz received (40 + extra)
      else addC biz received 40
  | none => addC biz received 40

/-- The deadline never exceeds 55 business days. -/
theorem project_decision_le_55 (biz : Nat → Bool) (r : Nat) (ext : Option (Bool × Nat × Nat)) :
    projectDecisionDeadline biz r ext ≤ addC biz r 55 := by
  unfold projectDecisionDeadline
  rcases ext with _ | ⟨j, extra, n⟩
  · exact addC_mono_k biz r (by omega)
  · simp only
    split
    · rename_i h
      simp [extensionValid] at h
      exact addC_mono_k biz r (by omega)
    · exact addC_mono_k biz r (by omega)

/-- An extension notified after the 40th business day has no effect. -/
theorem late_extension_void (biz : Nat → Bool) (r extra n : Nat) (h : addC biz r 40 < n) :
    projectDecisionDeadline biz r (some (true, extra, n)) = addC biz r 40 := by
  have : extensionValid biz r true extra n = false := by simp [extensionValid]; omega
  simp [projectDecisionDeadline, this]

/-- Source: DL 113/2013 [decreto] art. 49 n.º 5 (vigor 2026-07-03). The non-technical summary is updated within
six months of the conclusion of the retrospective assessment. -/
def summaryUpdateDeadline (retroConcluded : Date) : Date := addMonths retroConcluded 6

/-- Source: DL 113/2013 [decreto] art. 49 n.os 3 and 6 (vigor 2026-07-03). Users send DGAV the information for the
retrospective assessment by the end of the period DGAV fixed for it. -/
def retroInformationOnTime (dgavDeadline sent : Date) : Bool := decide (sent ≤ dgavDeadline)

/-- Source: DL 113/2013 [decreto] art. 51 n.os 1 and 2 (vigor 1900-01-01). Documentation is kept until three years
after `base` (end of the project authorization, or the 40-business-day term of art. 47 n.º 1) and, for projects with
retrospective assessment, at least until that assessment is concluded. Dates compared by `Date.key`. -/
def documentationRetentionUntil (base : Date) (retroConclusion : Option Date) : Date :=
  let three := addMonths base (3 * 12)
  match retroConclusion with
  | some c => if three < c then c else three
  | none => three

/-! ## Arts. 56–59 — contraordenações -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

inductive Culpa | dolo | negligencia
  deriving DecidableEq, Repr

/-- The offences of art. 56 n.º 1 a)–w), by alínea. -/
inductive Offence | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w
  deriving DecidableEq, Repr

/-- Source: DL 113/2013 [decreto] art. 56 n.os 1 and 2 (vigor 2026-07-03). Coima frame `(min, max)` in cents for
every offence of n.º 1: 500–3740 € (natural persons), 1000–44 890 € (legal persons); negligence halves both. -/
def frame : Person → Culpa → Nat × Nat
  | .singular, .dolo => (50000, 374000)
  | .coletiva, .dolo => (100000, 4489000)
  | .singular, .negligencia => (25000, 187000)
  | .coletiva, .negligencia => (50000, 2244500)

/-- Every offence of art. 56 n.º 1 has the same frame. -/
def coimaFrame (_ : Offence) (p : Person) (k : Culpa) : Nat × Nat := frame p k

/-- Source: DL 113/2013 [decreto] art. 56 n.º 3 (vigor 2026-07-03). Attempt: the coima of the consummated offence,
especially attenuated (RGCO art. 18 n.º 3: both limits halved). -/
def attemptAllows (off : Offence) (p : Person) (k : Culpa) (c : Nat) : Prop :=
  Law.Coimas.attenAllows (coimaFrame off p k).1 (coimaFrame off p k).2 c

/-- Negligent frames are exactly half the dolo frames. -/
theorem negligence_is_half (p : Person) :
    2 * (frame p .negligencia).1 = (frame p .dolo).1 ∧ 2 * (frame p .negligencia).2 = (frame p .dolo).2 := by
  cases p <;> exact ⟨rfl, rfl⟩

/-- A doloso attempt has the same frame as the consummated negligent offence. -/
theorem attempt_frame_eq_negligence (off : Offence) (p : Person) (c : Nat) :
    attemptAllows off p .dolo c ↔
      ((coimaFrame off p .negligencia).1 ≤ c ∧ c ≤ (coimaFrame off p .negligencia).2) := by
  cases p <;> simp [attemptAllows, Law.Coimas.attenAllows, coimaFrame, frame] <;> omega

/-- All frames stay within the RGCO art. 17 defaults (maxima and negligent maxima). -/
theorem frames_within_rgco :
    (frame .singular .dolo).2 ≤ Law.Coimas.rgcoMaxNat ∧
    (frame .coletiva .dolo).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    (frame .singular .negligencia).2 ≤ Law.Coimas.rgcoNegMaxNat ∧
    (frame .coletiva .negligencia).2 ≤ Law.Coimas.rgcoNegMaxLeg ∧
    Law.Coimas.rgcoMinNat ≤ (frame .singular .negligencia).1 := by
  simp only [frame, Law.Coimas.rgcoMaxNat, Law.Coimas.rgcoMaxLeg, Law.Coimas.rgcoNegMaxNat,
    Law.Coimas.rgcoNegMaxLeg, Law.Coimas.rgcoMinNat]; omega

inductive Accessory | forfeiture | interdiction | projectSuspension | closure | authorizationSuspension
  deriving DecidableEq, Repr

/-- Source: DL 113/2013 [decreto] art. 57 n.º 3 (vigor 1900-01-01). Accessory sanctions b) to e) last at most two
years from the final conviction; forfeiture (a) has no duration. -/
def accessoryMaxEnd : Accessory → Date → Option Date
  | .forfeiture, _ => none
  | _, final => some (addMonths final (2 * 12))

/-- Source: DL 113/2013 [decreto] art. 57 n.º 2 (vigor 1900-01-01). After closure or suspension of authorizations,
reopening or reissue only when the legal and regulatory conditions are met. -/
def reopeningAllowedAfterSanction (conditionsMet : Bool) : Bool := conditionsMet

/-- Source: DL 113/2013 [decreto] art. 58 n.º 3 (vigor 1900-01-01). An auto de notícia drawn up by an entity other
than DGAV is sent to DGAV within 10 days. -/
def autoRemittedOnTime (byDGAV : Bool) (drawnUp sent : Nat) : Bool :=
  byDGAV || decide (sent ≤ drawnUp + 10)

/-- Source: DL 113/2013 [decreto] art. 59 a)–c) (vigor 1900-01-01). Shares of the coima proceeds in milli-percent:
authority that drew up the auto, DGAV, State. -/
def shares : Rate × Rate × Rate := (10000, 30000, 60000)

/-- Source: DL 113/2013 [decreto] art. 59 (vigor 1900-01-01). Exact amounts (10⁻⁵ cent) of each share. -/
def distribute (proceeds : Cents) : Int × Int × Int :=
  (scaled proceeds shares.1, scaled proceeds shares.2.1, scaled proceeds shares.2.2)

/-- The three shares exhaust the proceeds. -/
theorem distribute_total (x : Cents) :
    (distribute x).1 + (distribute x).2.1 + (distribute x).2.2 = scaled x 100000 := by
  simp [distribute, shares, scaled]; omega

/-! ## Art. 64 — transitional rule (spent since 2018-01-01) -/

/-- Source: DL 113/2013 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Arts. 42 to 51 do not apply to projects
approved before 2013-01-01 whose duration does not go beyond 2018-01-01. -/
def transitionalExempt (approved finish : Date) : Bool :=
  decide (approved < ⟨2013, 1, 1⟩) && decide (finish ≤ ⟨2018, 1, 1⟩)

/-- Source: DL 113/2013 [decreto] art. 64 n.º 2 (vigor 1900-01-01). Projects approved before 2013-01-01 running
beyond 2018-01-01 need a project authorization by 2018-01-01. -/
def transitionalAuthorizationOk (approved finish : Date) (authorized : Option Date) : Bool :=
  if decide (approved < ⟨2013, 1, 1⟩) && decide (⟨2018, 1, 1⟩ < finish) then
    match authorized with
    | some d => decide (d ≤ ⟨2018, 1, 1⟩)
    | none => false
  else true

/-- A pre-2013 project is either exempt or needs the 2018 authorization, never both. -/
theorem transitional_partition (a f : Date) (ha : a < ⟨2013, 1, 1⟩) :
    transitionalExempt a f = true ↔ transitionalAuthorizationOk a f none = true := by
  have : a.key < 20130101 := ha
  simp only [transitionalExempt, transitionalAuthorizationOk]
  by_cases hf : f ≤ (⟨2018, 1, 1⟩ : Date)
  · have h1 : ¬ ((⟨2018, 1, 1⟩ : Date) < f) := by
      intro h2; exact absurd (Nat.lt_of_lt_of_le h2 hf) (Nat.lt_irrefl _)
    simp [ha, hf, h1]
  · have h1 : (⟨2018, 1, 1⟩ : Date) < f := by
      show (⟨2018, 1, 1⟩ : Date).key < f.key
      have : ¬ f.key ≤ (⟨2018, 1, 1⟩ : Date).key := hf
      omega
    simp [ha, hf, h1]

end Law.Acts.DL_113_2013.P007
