import Law.Common

/-!
# Lei n.º 148/2015 (Regime Jurídico da Supervisão de Auditoria) — batch 007

## Formalized
Articles formalized:
* `decreto` arts. 3 (supervisory body of public-interest entities), 8 (evaluation after three years),
  9 (transitional rules), 10 (OROC information deadline), 13 (entry into force).
* `anexo` (RJSA) arts. 3 (list of public-interest entities), 10, 11, 12, 13, 14 (CMVM registration of
  ROC/SROC: deadlines, suspension of the decision period, refusal, cancellation and re-application),
  15 (audit entities of other Member States), 16, 17 (third-country auditors and audit entities),
  37 (external experts), 41 (quality control), 42 (recommendations), 45 (coima frames),
  48 (accessory sanctions), 50 (publication of decisions), 51 (allocation of revenue).
Triaged: none.

## Modelling choices and readings
* Periods in days are calendar days through `Law.Date.toDays`: an act is on time when
  `act.toDays ≤ trigger.toDays + k` (trigger day not counted, last day counted). Where the statute says
  "dias úteis" (anexo arts. 14 n.º 1, 42 n.º 3) the elapsed number of working days is an input
  (holidays are outside the text).
* Periods in years use `addYears` (same day, 29 February clamped to 28 February).
* Publication of the law: 2015-09-09 (DR n.º 176/2015, header shown by the DB). "30 dias após a
  publicação" (decreto art. 13 n.º 2) is read as publication day + 30 = 2015-10-09.
* Decreto art. 3 n.º 2 c): "a maioria dos seus membros ... deve ser considerada independente" is read as
  strictly more than half; the independence test of CSC art. 414 n.º 5 and the judgments of a) and b)
  are Bool inputs.
* Anexo art. 11: the 30-day period is extended by the total number of suspended days (n.º 2 a)–c)),
  an input; the suspension under c) lasts the period granted under art. 12 n.º 2, at most 10 days.
* Anexo art. 13 n.º 5: "por iniciativa do ROC ou SROC" = cancellation on own request (n.º 3);
  "por iniciativa da CMVM" = cancellation under n.º 1.
* Anexo art. 16 n.º 7: amounts are in cents, foreign-currency nominal values are an input already
  converted at the issue date; "antes de" / "depois de" 31 December 2010 read strictly.
* Anexo art. 37 n.º 3: experts "constituir a maioria" is read as strictly more than half, so a team with
  exactly half experts is allowed (`experts_exactly_half_allowed`).
* Anexo art. 45: frames in cents. Art. 45 n.º 6 (CVM contraordenação excludes this regime) is a guard.
* Anexo art. 51: shares kept exact as `Law.scaled` (units of 10⁻⁵ cent); the statute does not round.

## Findings
* `exemption_gap_on_cutoff_day` (anexo art. 16 n.º 7): alínea a) is for debt securities admitted
  «antes de 31 de dezembro de 2010» and b) for those admitted «depois de 31 de dezembro de 2010»,
  so the ones admitted on that very day are in neither, and no alínea of n.º 7 exempts them from
  the registration, whatever their nominal value. In the law as a whole the gap is only left from
  50 000 € to below 100 000 €: from 100 000 € up, for the same registration with the CMVM, Lei
  140/2015 [anexo] art. 174 n.º 1 b) exempts the securities with a unit nominal value «igual ou
  superior a (euro) 100 000», with no limit of date.

## Notes (not findings)
* `periodic_omission_two_frames` (anexo art. 45): a pure omission of a periodic report is literally both
  n.º 3 c) (downgraded to leve by n.º 5) and n.º 3 d) (grave); the frames differ. The article has no
  concurso rule; a specialty reading (n.º 5 prevails) resolves it, so this is recorded as a note.
* Anexo art. 13: a ROC facing cancellation by the CMVM (5-year bar) could request cancellation itself
  (2-year bar, `own_request_bar_shorter`), but n.º 3 is discretionary ("pode"), so the CMVM can refuse.
* Decreto art. 9 n.º 6 entered into force on 2015-10-09 (art. 13 n.º 2) but refers to ROCs "em exercício
  à data de entrada em vigor da presente lei"; read as the general date 2016-01-01 (art. 13 n.º 1).
* Anexo art. 41 n.º 1 g) fixes a six-year cadence only for auditors without EIP statutory audits; the
  cadence for EIP auditors comes from the EU Regulation and is not modelled.

## Left out
Decreto art. 3 n.º 3 (duties of the supervisory body, open-textured, enforced by anexo art. 45 n.º 3 e));
decreto art. 9 n.ºs 1, 2, 4, 5, 7 (transfer of competences, files and references to the CMVM — no
condition); anexo art. 15 n.ºs 4–6, art. 16 n.ºs 4–6 (discretionary CMVM powers, kept as Bool inputs
where they gate a rule), art. 17 n.ºs 4, 6, 7, art. 41 n.ºs 1 a)–f), h), 3, 5 (principles),
art. 42 n.ºs 1, 5, art. 50 n.º 2 (anonymity under CVM art. 422 n.º 3, not read).
-/

namespace Law.Acts.Lei_148_2015.P007

open Law

/-! ## Calendar helpers -/

/-- `act` is within `k` calendar days after `trigger` (trigger day not counted, last day counted). -/
def withinDays (trigger act : Date) (k : Nat) : Prop := act.toDays ≤ trigger.toDays + k

instance (t a : Date) (k : Nat) : Decidable (withinDays t a k) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- Same day `n` years later (29 February becomes 28 February in a common year). -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Publication date of Lei 148/2015 (DR n.º 176/2015, Série I de 2015-09-09, header of every DB row). -/
def publication : Date := ⟨2015, 9, 9⟩

/-! ## Decreto art. 13 — entry into force -/

/-- Source: Lei 148/2015 [decreto] art. 13 n.º 1 (vigor 1900-01-01). General entry into force. -/
def entryIntoForce : Date := ⟨2016, 1, 1⟩

/-- Source: Lei 148/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Art. 9 n.º 6 and art. 10 enter into
force 30 days after publication. -/
def earlyEntryIntoForce : Date := publication.addDays 30

/-- Which provisions of the decreto enter into force early. -/
inductive Provision
  | art9n6
  | art10
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [decreto] art. 13 n.ºs 1–2 (vigor 1900-01-01). Date of entry into force of each
provision. -/
def inForceFrom : Provision → Date
  | .art9n6 | .art10 => earlyEntryIntoForce
  | .other => entryIntoForce

theorem early_entry_date : earlyEntryIntoForce = ⟨2015, 10, 9⟩ := by decide +kernel

/-! ## Decreto art. 10 — OROC sends information by 31 December 2015 -/

/-- Source: Lei 148/2015 [decreto] art. 10 (vigor 1900-01-01). The OROC sends the CMVM all information
relevant for the automatic registration of art. 9 n.º 6 by 31 December 2015. -/
def oroCInfoDeadline : Date := ⟨2015, 12, 31⟩

/-- Source: Lei 148/2015 [decreto] art. 10 (vigor 1900-01-01). Sending is on time iff by the deadline. -/
def oroCInfoOnTime (sent : Date) : Prop := sent ≤ oroCInfoDeadline

instance (d : Date) : Decidable (oroCInfoOnTime d) := inferInstanceAs (Decidable (_ ≤ _))

/-- The art. 10 deadline falls after art. 10 is in force and before the general entry into force:
the early-entry rule of art. 13 n.º 2 is what makes the deadline meaningful (83 days of window). -/
theorem art10_window :
    inForceFrom .art10 < oroCInfoDeadline ∧ oroCInfoDeadline < entryIntoForce ∧
    oroCInfoDeadline.toDays - (inForceFrom .art10).toDays = 83 := by decide

/-! ## Decreto art. 8 — legislative evaluation -/

/-- Source: Lei 148/2015 [decreto] art. 8 (vigor 1900-01-01). The Government's duty to evaluate the law
arises once three years have elapsed from its entry into force (art. 13 n.º 1). -/
def evaluationDueFrom : Date := addYears entryIntoForce 3

/-- Source: Lei 148/2015 [decreto] art. 8 (vigor 1900-01-01). Whether the evaluation duty has arisen. -/
def evaluationDue (today : Date) : Bool := decide (evaluationDueFrom ≤ today)

theorem evaluation_due_2019 : evaluationDueFrom = ⟨2019, 1, 1⟩ := by decide

/-! ## Decreto art. 9 — transitional rules -/

/-- Source: Lei 148/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Staff of CNSA teams in course are
seconded to the CMVM for at most one year from the entry into force. -/
def secondmentEnd : Date := addYears entryIntoForce 1

/-- Source: Lei 148/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). A secondment ending on `e` is lawful
iff it is a secondment of a team in course at entry into force and ends no later than one year after. -/
def secondmentLawful (teamInCourseAtEntry : Bool) (e : Date) : Bool :=
  teamInCourseAtEntry && decide (e ≤ secondmentEnd)

/-- Source: Lei 148/2015 [decreto] art. 9 n.º 6 (vigor 1900-01-01). ROC, SROC and other entities
registered with the OROC and in exercise at entry into force are registered automatically with the CMVM
(n.º 7: the CMVM still checks that the requirements keep being met). -/
def automaticallyRegistered (registeredWithOROC inExerciseAtEntry : Bool) : Bool :=
  registeredWithOROC && inExerciseAtEntry

/-- Source: Lei 148/2015 [decreto] art. 9 n.º 8 (vigor 1900-01-01). The current structure and composition
of the supervisory body of an entity classified as EIP may be kept until its mandate in course is due for
renewal or ends; afterwards the requirements of art. 3 apply. -/
def legacyCompositionProtected (mandateInCourseAtEntry : Bool) (mandateEnd today : Date) : Bool :=
  mandateInCourseAtEntry && decide (today < mandateEnd)

/-! ## Decreto art. 3 — supervisory body of public-interest entities -/

/-- The governance models of CSC art. 278 n.º 1 (letters a)–c)), as referred to by art. 3 n.º 1. -/
inductive GovModel
  | a  -- alínea a)
  | b  -- alínea b)
  | c  -- alínea c)
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [decreto] art. 3 n.º 1 (vigor 2022-01-30). An EIP adopting the model of
CSC art. 278 n.º 1 a) must use the structure of CSC art. 413 n.º 1 b); the other models carry no extra
requirement here. -/
def mustUseArt413n1b : GovModel → Bool
  | .a => true
  | _ => false

/-- Composition of the supervisory body (inputs; the judgments are left to the decision maker). -/
structure SupervisoryBody where
  members : Nat
  independent : Nat           -- members independent under CSC art. 414 n.º 5
  presidentIndependent : Bool
  memberWithAuditOrAccountingSkills : Bool  -- n.º 2 a)
  collectiveSectorExperience : Bool         -- n.º 2 b)
  deriving Repr

/-- Source: Lei 148/2015 [decreto] art. 3 n.º 2 a)–c) (vigor 2022-01-30). Minimum composition
requirements: one qualified member, collective sector experience, and a strict majority of independent
members including the president. -/
def compositionOk (s : SupervisoryBody) : Bool :=
  s.memberWithAuditOrAccountingSkills && s.collectiveSectorExperience &&
  decide (s.members < 2 * s.independent) && decide (s.independent ≤ s.members) &&
  s.presidentIndependent

/-- Source: Lei 148/2015 [decreto] art. 3 n.º 4 (vigor 2022-01-30). For an EIP without legal personality
the requirements apply to its management entity. -/
def bodySubjectToRequirements (eipHasLegalPersonality : Bool) : String :=
  if eipHasLegalPersonality then "own supervisory body" else "management entity"

/-- In a three-member body at least two must be independent; in an even body more than half. -/
theorem three_member_needs_two (s : SupervisoryBody) (h : s.members = 3) (ok : compositionOk s = true) :
    2 ≤ s.independent := by
  simp [compositionOk] at ok; omega

/-! ## Anexo art. 3 — public-interest entities -/

/-- The categories of anexo art. 3 still in force (c)–g) and l) are revoked). -/
inductive EntityKind
  | listedIssuerPT          -- a)
  | creditInstitution       -- b)
  | insuranceOrReinsurance  -- h)
  | creditHoldingMajority   -- i)
  | insuranceHolding        -- j)
  | specialSSPensionFund    -- k)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [anexo] art. 3 (vigor 2022-01-01). Qualification as entidade de interesse
público (a), b), h)–k); the revoked letters qualify nothing). -/
def isEIP : EntityKind → Bool
  | .other => false
  | _ => true

/-! ## Anexo arts. 10–14 — registration of ROC and SROC with the CMVM -/

/-- Source: Lei 148/2015 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The OROC sends the registration file
within five days of the CMVM's request. -/
def oroCFileOnTime (request sent : Date) : Prop := withinDays request sent 5

/-- Source: Lei 148/2015 [anexo] art. 11 n.ºs 1–2 (vigor 2022-01-30). The CMVM decides on time iff the
decision comes within 30 days of receipt of the duly instructed request, plus the days the period is
suspended under n.º 2 a)–c). -/
def decidedOnTime (receipt decision : Date) (suspendedDays : Nat) : Prop :=
  withinDays receipt decision (30 + suspendedDays)

/-- Outcome of a registration request. -/
inductive RegOutcome
  | granted
  | refused
  | pending
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [anexo] art. 11 n.º 3 (vigor 2022-01-30). Without an express decision the
request stays pending: silence never amounts to tacit approval, even after the deadline. -/
def outcome (expressDecision : Option Bool) : RegOutcome :=
  match expressDecision with
  | some true => .granted
  | some false => .refused
  | none => .pending

theorem no_tacit_approval : outcome none ≠ .granted := by decide

/-- Source: Lei 148/2015 [anexo] art. 12 n.º 1 a)–c) (vigor 1900-01-01). Mandatory grounds of refusal. -/
def mustRefuse (incompleteFile falseDeclarations requirementsUnmet : Bool) : Bool :=
  incompleteFile || falseDeclarations || requirementsUnmet

/-- Source: Lei 148/2015 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Before refusing, the CMVM must notify
the applicant with a period of at most 10 days to remedy and respond; refusal is lawful only after such
notification. -/
def refusalProcedureOk (notified : Bool) (periodGranted : Nat) : Bool :=
  notified && decide (periodGranted ≤ 10)

/-- Source: Lei 148/2015 [anexo] art. 11 n.º 2 c) (vigor 2022-01-30) with art. 12 n.º 2. The suspension
caused by the prior notification lasts the period granted, so with a lawful notification a decision that
is on time with that suspension is at most 10 days later than the deadline without it. -/
theorem notification_suspension_le_10 (r d : Date) (p other : Nat)
    (h : refusalProcedureOk true p = true) (ht : decidedOnTime r d (other + p)) :
    withinDays r d (30 + other + 10) := by
  simp [refusalProcedureOk] at h
  unfold decidedOnTime withinDays at *; omega

/-- Who took the initiative of a cancellation. -/
inductive CancelInitiative
  | ownRequest  -- art. 13 n.º 3
  | cmvm        -- art. 13 n.º 1
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [anexo] art. 13 n.º 1 a)–b) (vigor 2022-01-30). Grounds for cancellation by the
CMVM: obstacles to registration not remedied in the period fixed (n.º 4: extendable on request), or
registration obtained by false declarations or other irregular means. -/
def cancellationGround (obstacle : Bool) (remedyDeadline today : Date) (remedied : Bool)
    (obtainedIrregularly : Bool) : Bool :=
  (obstacle && !remedied && decide (remedyDeadline < today)) || obtainedIrregularly

/-- Source: Lei 148/2015 [anexo] art. 13 n.º 2 (vigor 2022-01-30). Suspension instead of cancellation is
available only if the ground does not definitively affect technical qualification, good repute or
independence and can be remedied within a reasonable period. -/
def suspensionAlternativeAvailable (definitivelyAffects remediableInReasonableTime : Bool) : Bool :=
  !definitivelyAffects && remediableInReasonableTime

/-- Source: Lei 148/2015 [anexo] art. 13 n.º 5 (vigor 2022-01-30). Years before a new registration may be
requested: two after cancellation on own initiative, five after cancellation by the CMVM. -/
def reapplicationBarYears : CancelInitiative → Nat
  | .ownRequest => 2
  | .cmvm => 5

/-- Source: Lei 148/2015 [anexo] art. 13 n.º 5 (vigor 2022-01-30). A new registration may be requested
from the anniversary of the date the cancellation took effect. -/
def mayReapply (i : CancelInitiative) (effect today : Date) : Bool :=
  decide (addYears effect (reapplicationBarYears i) ≤ today)

theorem own_request_bar_shorter (effect today : Date) :
    mayReapply .cmvm effect today = true → mayReapply .ownRequest effect today = true := by
  simp only [mayReapply, reapplicationBarYears, addYears, decide_eq_true_eq]
  intro h
  show Date.key _ ≤ Date.key _
  have h' : Date.key _ ≤ Date.key _ := h
  simp only [Date.key] at *
  have : min effect.d (Date.daysInMonth (effect.y + 2) effect.m) ≤ 31 := by
    have : Date.daysInMonth (effect.y + 2) effect.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  omega

/-- Source: Lei 148/2015 [anexo] art. 14 n.ºs 1–2 (vigor 2022-01-30). The OROC communicates changes
within five working days of its decision to record them (elapsed working days are an input); the CMVM
decision period on the changes is suspended only on the grounds of art. 11 n.º 2 a) and b), not c). -/
def changesCommunicatedOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 5)

/-- Suspension grounds of art. 11 n.º 2. -/
inductive SuspensionGround
  | awaitingOROC        -- a)
  | awaitingApplicant   -- b)
  | priorNotification   -- c)
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [anexo] art. 14 n.º 2 (vigor 2022-01-30). Which art. 11 n.º 2 grounds suspend
the decision period on changes to the register. -/
def suspendsChangeDecision : SuspensionGround → Bool
  | .priorNotification => false
  | _ => true

/-! ## Anexo art. 15 — audit entities of other Member States -/

/-- Source: Lei 148/2015 [anexo] art. 15 n.º 1 a)–b) (vigor 1900-01-01). An audit entity approved in a
Member State may perform statutory or voluntary audits in Portugal iff its key partner for the audit is a
ROC and it is registered with the OROC. -/
def euEntityMayAudit (keyPartnerIsROC registeredWithOROC : Bool) : Bool :=
  keyPartnerIsROC && registeredWithOROC

/-- Source: Lei 148/2015 [anexo] art. 15 n.ºs 2–3 (vigor 1900-01-01). The CMVM registers it on request
after confirming OROC registration; the OROC sends its file within five days of the CMVM's request. -/
def euEntityFileOnTime (request sent : Date) : Prop := withinDays request sent 5

/-- Source: Lei 148/2015 [anexo] art. 15 n.º 7 (vigor 1900-01-01). No CMVM registration is needed for an
audit entity of another Member State reporting on a company seated in another Member State whose
securities are admitted in Portugal. -/
def euEntityRegistrationRequired (reportsOnIssuerSeatedInOtherMS : Bool) : Bool :=
  !reportsOnIssuerSeatedInOtherMS

/-! ## Anexo arts. 16–17 — third-country auditors and audit entities -/

/-- Requirements of art. 16 n.º 2 a)–d). -/
structure TCRequirements where
  boardMajorityEquivalent : Bool  -- a)
  auditorEquivalent : Bool        -- b)
  standardsAndIndependence : Bool -- c)
  transparencyReport : Bool       -- d)
  deriving Repr

/-- Source: Lei 148/2015 [anexo] art. 16 n.º 2 (vigor 2022-01-30). A third-country audit entity may be
registered only if it meets all of a)–d). -/
def tcEntityRegistrable (r : TCRequirements) : Bool :=
  r.boardMajorityEquivalent && r.auditorEquivalent && r.standardsAndIndependence && r.transparencyReport

/-- Source: Lei 148/2015 [anexo] art. 16 n.º 3 (vigor 2022-01-30). A third-country auditor may be
registered only if it meets b), c) and d) of n.º 2. -/
def tcAuditorRegistrable (r : TCRequirements) : Bool :=
  r.auditorEquivalent && r.standardsAndIndependence && r.transparencyReport

theorem entity_requirements_stricter (r : TCRequirements) :
    tcEntityRegistrable r = true → tcAuditorRegistrable r = true := by
  cases r; simp [tcEntityRegistrable, tcAuditorRegistrable]; intros; simp_all

/-- Cut-off date of art. 16 n.º 7. -/
def debtCutoff : Date := ⟨2010, 12, 31⟩

/-- Source: Lei 148/2015 [anexo] art. 16 n.º 7 a)–b) (vigor 2022-01-30). Exemption for an entity that
only issues outstanding debt securities: admitted before 31 Dec 2010 with unit nominal value ≥ 50 000 €,
or admitted after 31 Dec 2010 with unit nominal value ≥ 100 000 € (euro equivalent at issue date). -/
def debtExempt (onlyDebtIssuer : Bool) (admission : Date) (nominal : Cents) : Bool :=
  onlyDebtIssuer &&
  ((decide (admission < debtCutoff) && decide (5000000 ≤ nominal)) ||
   (decide (debtCutoff < admission) && decide (10000000 ≤ nominal)))

/-- Source: Lei 148/2015 [anexo] art. 16 n.ºs 1, 6, 7 (vigor 2022-01-30). Registration with the CMVM is
required for a third-country auditor reporting on a non-EU entity with securities admitted in Portugal,
unless exempt under n.º 7 or waived by the CMVM on reciprocity (n.º 6). -/
def tcRegistrationRequired (reportsOnNonEUListed onlyDebtIssuer : Bool) (admission : Date)
    (nominal : Cents) (reciprocityWaiver : Bool) : Bool :=
  reportsOnNonEUListed && !debtExempt onlyDebtIssuer admission nominal && !reciprocityWaiver

/-- Finding: securities admitted on 31 December 2010 itself fall in neither exemption of n.º 7. From
100 000 € up, Lei 140/2015 [anexo] art. 174 n.º 1 b) exempts them all the same. -/
theorem exemption_gap_on_cutoff_day (nominal : Cents) :
    debtExempt true debtCutoff nominal = false := by
  have h : decide (debtCutoff < debtCutoff) = false := by decide
  simp only [debtExempt, h, Bool.false_and, Bool.or_false, Bool.and_false]

/-- Under art. 16 alone, one day decides whether securities of 1 000 000 € need the registration.
Lei 140/2015 [anexo] art. 174 n.º 1 b) exempts them on both days. -/
theorem gap_forces_registration :
    tcRegistrationRequired true true ⟨2010, 12, 31⟩ 100000000 false = true ∧
    tcRegistrationRequired true true ⟨2011, 1, 1⟩ 100000000 false = false := by decide

/-- Source: Lei 148/2015 [anexo] art. 17 n.º 5 (vigor 2022-01-30). Accepted languages of the request. -/
def acceptedLanguage (lang : String) : Bool := lang == "pt" || lang == "en"

/-- Source: Lei 148/2015 [anexo] art. 17 n.º 3 (vigor 2022-01-30). The CMVM may dispense with the
information of n.º 1 g) / n.º 2 i) only if the equivalence has been confirmed by the European Commission
or by a competent authority of another Member State. -/
def mayDispenseStandardsInfo (confirmedByCommission confirmedByOtherMS : Bool) : Bool :=
  confirmedByCommission || confirmedByOtherMS

/-- Source: Lei 148/2015 [anexo] art. 17 n.ºs 1–2 (vigor 2022-01-30). A request is complete iff all the
listed elements are present (7 for an auditor, n.º 1 a)–g); 9 for an entity, n.º 2 a)–i)), the
standards element (n.º 1 g) / n.º 2 i)) being excusable when dispensed under n.º 3. "nomeadamente"
in n.º 1 makes this the minimum for auditors. -/
def tcRequestComplete (isEntity : Bool) (present : Nat) (standardsPresent dispensed : Bool) : Bool :=
  let others := if isEntity then 8 else 6
  decide (others ≤ present) && (standardsPresent || dispensed)

/-! ## Anexo art. 37 — external experts -/

/-- Source: Lei 148/2015 [anexo] art. 37 n.º 2 a)–d) (vigor 2022-01-30). Conditions for hiring an expert. -/
def expertHireable (noConflict training experience qcTraining : Bool) : Bool :=
  noConflict && training && experience && qcTraining

/-- Source: Lei 148/2015 [anexo] art. 37 n.º 3 (vigor 2022-01-30). Experts may not lead a quality-control
or supervision team, form a majority of it, or take part in decisions. -/
def teamOk (members experts : Nat) (expertLeads expertDecides : Bool) : Bool :=
  decide (2 * experts ≤ members) && !expertLeads && !expertDecides

theorem experts_exactly_half_allowed : teamOk 4 2 false false = true ∧ teamOk 3 2 false false = false := by
  decide

/-! ## Anexo art. 41 — quality control -/

/-- Source: Lei 148/2015 [anexo] art. 41 n.º 1 g) (vigor 2022-01-30). A ROC/SROC that performs statutory
audits, but none of EIPs, must be reviewed at least every six years. -/
def qcReviewDue (performsStatutoryAudits auditsEIP : Bool) (lastReview today : Date) : Bool :=
  performsStatutoryAudits && !auditsEIP && decide (addYears lastReview 6 ≤ today)

/-- Source: Lei 148/2015 [anexo] art. 41 n.º 2 a)–c) (vigor 2022-01-30). A person may carry out quality
control of a ROC/SROC only with adequate training and experience, at least three years after ceasing to be
partner, employee or otherwise associated with it, and with no conflict of interest. -/
def reviewerEligible (trainingAndExperience noConflict : Bool) (ceasedAssociation : Option Date)
    (today : Date) : Bool :=
  trainingAndExperience && noConflict &&
  match ceasedAssociation with
  | none => true
  | some c => decide (addYears c 3 ≤ today)

/-- Source: Lei 148/2015 [anexo] art. 41 n.º 6 (vigor 2022-01-30). The CMVM may exempt third-country
auditors from quality control, on reciprocity, if the home system is recognised as equivalent and was
verified during the three preceding years. -/
def tcQCExemptionAvailable (reciprocity equivalent : Bool) (lastVerification today : Date) : Bool :=
  reciprocity && equivalent && decide (today < addYears lastVerification 3)

/-! ## Anexo art. 42 — recommendations -/

/-- Source: Lei 148/2015 [anexo] art. 42 n.º 3 (vigor 2022-01-30). ROC, SROC and OROC report how they
adopted the recommendations within eight working days after the period fixed by the CMVM (n.º 2)
ends (elapsed working days since then are an input). -/
def adoptionReportOnTime (workingDaysAfterPeriod : Nat) : Bool := decide (workingDaysAfterPeriod ≤ 8)

/-- Source: Lei 148/2015 [anexo] art. 42 n.º 4 (vigor 2022-01-30). The CMVM may decide not to sanction
only if the recommendations were duly adopted. -/
def sanctionWaiverAvailable (dulyAdopted : Bool) : Bool := dulyAdopted

/-! ## Anexo art. 45 — contraordenações -/

inductive Severity
  | muitoGrave
  | grave
  | leve
  deriving DecidableEq, Repr

/-- Source: Lei 148/2015 [anexo] art. 45 n.ºs 1–4 (vigor 2022-01-30). Coima frames in cents:
muito grave 25 000 € – 5 000 000 €; grave 10 000 € – 2 500 000 €; leve 2 500 € – 500 000 €. -/
def frame : Severity → Cents × Cents
  | .muitoGrave => (2500000, 500000000)
  | .grave => (1000000, 250000000)
  | .leve => (250000, 50000000)

/-- Source: Lei 148/2015 [anexo] art. 45 n.º 6 (vigor 2022-01-30). A coima under this regime is lawful
iff it is inside the frame and the fact is not a CVM contraordenação. -/
def coimaLawful (s : Severity) (isCVMOffence : Bool) (c : Cents) : Bool :=
  !isCVMOffence && decide ((frame s).1 ≤ c) && decide (c ≤ (frame s).2)

/-- A fact concerning information owed to the CMVM. -/
structure InfoFact where
  omitted : Bool        -- information not given at all
  defective : Bool      -- given but not complete, true, current, clear, objective, lawful
  periodic : Bool       -- periodic reporting duty under law or regulation
  legalDeadline : Bool  -- a deadline fixed by law, regulation or the CMVM was missed
  deriving Repr

/-- Source: Lei 148/2015 [anexo] art. 45 n.º 3 c) and n.º 5 (vigor 2022-01-30). Severity of the n.º 3 c)
type, downgraded to leve for periodic reporting duties. -/
def severityC (f : InfoFact) : Option Severity :=
  if f.omitted || f.defective then some (if f.periodic then .leve else .grave) else none

/-- Source: Lei 148/2015 [anexo] art. 45 n.º 3 d) (vigor 2022-01-30). Omission of information within the
deadline fixed by law, regulation or the CMVM: grave. -/
def severityD (f : InfoFact) : Option Severity :=
  if f.omitted && f.legalDeadline then some .grave else none

/-- Note: an omitted periodic report matches c)+n.º 5 (leve) and d) (grave). -/
theorem periodic_omission_two_frames :
    let f : InfoFact := ⟨true, false, true, true⟩
    severityC f = some .leve ∧ severityD f = some .grave ∧
    (frame .leve).2 < (frame .grave).2 := by decide

/-- Frames overlap: a coima of 100 000 € is lawful under all three severities. -/
theorem frames_overlap :
    coimaLawful .muitoGrave false 10000000 ∧ coimaLawful .grave false 10000000 ∧
    coimaLawful .leve false 10000000 := by decide

/-! ## Anexo art. 48 — accessory sanctions -/

/-- Source: Lei 148/2015 [anexo] art. 48 n.º 2 (vigor 1900-01-01). A temporary ban (n.º 1 b)) may last at
most three years from the final conviction; it ends on `banEnd`. -/
def banLawful (finalDecision banEnd : Date) : Bool := decide (banEnd ≤ addYears finalDecision 3)

/-- Source: Lei 148/2015 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Accessory sanctions apply only
cumulatively with a coima of art. 45. -/
def accessoryAllowed (coimaImposed : Bool) : Bool := coimaImposed

/-! ## Anexo art. 50 — publication of decisions -/

/-- Source: Lei 148/2015 [anexo] art. 50 n.º 1 (vigor 2022-01-30). A conviction is published, even if
judicially challenged, for five years from the date appeals were exhausted or the right of appeal
lapsed; `finality = none` means appeals are still open (publication runs, the five years have not
started). -/
def stillPublished (finality : Option Date) (today : Date) : Bool :=
  match finality with
  | none => true
  | some f => decide (today < addYears f 5)

/-! ## Anexo art. 51 — revenue -/

/-- Source: Lei 148/2015 [anexo] art. 51 n.º 2 (vigor 1900-01-01). 40 % of coimas, forfeitures under
art. 48 n.º 1 a) and costs goes to the CMVM (exact, units of 10⁻⁵ cent). -/
def cmvmShare (x : Cents) : Int := scaled x 40000

/-- Source: Lei 148/2015 [anexo] art. 51 n.º 2 (vigor 1900-01-01). The remainder goes to the State. -/
def stateShare (x : Cents) : Int := x * 100000 - cmvmShare x

theorem state_gets_sixty (x : Cents) : stateShare x = scaled x 60000 := by
  unfold stateShare cmvmShare scaled; unfold Cents at *; omega

end Law.Acts.Lei_148_2015.P007
