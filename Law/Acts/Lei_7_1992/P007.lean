import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 7/1992, batch 007: conscientious objection (civic service, procedure, discipline, penalties)

## Articles formalized
* art. 5 (duration of civic service): 3-month training period plus an effective period equal to compulsory military
  service (SMO); the two training phases.
* art. 9 (refusal / abandonment): abandonment = 5 consecutive or 10 interpolated unjustified absences; refusal or
  unjustified abandonment is punishable; bar on public employment.
* art. 14 (cessation of objector status): the three grounds (qualifying prison sentence over 1 year, proven exercise
  of tasks for which the objector is inapt, other cases) and the two ex officio communications.
* art. 20 (presentation): at any time, at the listed places, 5-day forwarding unless lodged at the Commission.
* art. 21 (formal check): 15-day check, 20-day period to remedy defects, 5-day communication of ineffectiveness.
* art. 22 (effects): suspension of military obligations, postponed to after military service when the declaration is
  lodged later than 30 days before incorporation.
* art. 25 (decision): majority of the members, no abstentions, 3-month decision period.
* art. 26 (notification): 5 days; which bodies are told of a recognition / a definitive refusal.
* art. 27 (appeal): 20 days, suspensive, urgent, free of costs unless the objector is a bad-faith litigant.
* art. 29 (Commission members): 3-year term.
* art. 31 (discipline): the three multa frames in days of half the daily allowance and the transfer above 30 days.
* art. 32 (disciplinary competence): who investigates, 3-day remittance to the Gabinete, delegation by the PM.
* art. 33 (penalties): prison frames of n.º 1–4, no substitution by fine, multa up to 30 days, crediting of time.
* art. 34 (pending cases): Lei 6/85 court cases not yet res judicata go to the Commission; 60-day list.
* art. 35 (regulation): decree-law within 60 days of entry into force.

## Modelling choices and readings
* Day periods are counts on an abstract day index (`Nat`) from their trigger; the entry-into-force date of the law is
  a parameter (the act has no entry-into-force article in the DB). Durations of service and prison are in whole
  months; the SMO duration is a parameter (it is set by other legislation, not read here).
* Art. 27 n.º 1: here the days are the numbers of `Date.toDays`. The appeal is an act in court, so
  the end of the 20 days passes from a Sunday, a holiday or the judicial holidays (Código Civil,
  arts. 279 e) and 296). The other reading: the judicial holidays do not move the end, because the
  process is urgent (n.º 2) or because the application may be filed during them.
* Art. 25 n.º 3 "três meses" is checked with a local `addMonths` (same day number, clamped to the month's last day);
  the general counting rules are not modelled.
* Art. 9 n.º 2 "10 interpolados" is read as 10 unjustified absences in total (consecutive ones included).
* Art. 14 n.º 1 a) "superior a 1 ano" is strict (> 12 months); the crime category and the "intenção contrária"
  test are inputs.
* Art. 22 n.º 2 "até aos 30 dias anteriores à incorporação": lodged on or before day `incorporation − 30`.
* Art. 25 n.º 2 "maioria de votos dos seus membros" is read as an absolute majority of the members; the alternative
  (majority of the votes cast) is also defined: the two coincide when every member votes
  (`readings_agree_when_all_vote`) and differ when some are absent (`readings_differ_with_absences`).
* Art. 33 n.º 2 "igual pena ... mas deve ser levado em conta ... o tempo de serviço já prestado": the n.º 1 floor is
  reduced by the months already served; the 2-year ceiling is kept.

## Findings
None.

## Notes (not findings)
* Art. 5 n.º 2 makes civic service 3 months longer than SMO (`civic_longer_than_military`), though n.º 1 speaks of
  "duração ... equivalente"; n.º 2 itself presents the 3 months as the way to realise the equivalence. Choice of the
  text.
* Art. 33 n.º 1 frame "até dois anos, mas nunca inferior ao tempo de duração do serviço cívico" is non-empty exactly
  when the SMO lasts at most 21 months (`refusal_frame_nonempty_iff`); the SMO duration is outside this act and was
  not read, so no conflict is claimed.
* Art. 33 n.º 7 + n.º 1: the refusal prison is at least the whole civic service and counts as service time, so no
  service is ever left after it (`refusal_leaves_no_residual_service`); n.º 8 can only bite after n.º 2–4 penalties.
* Art. 31 n.º 1: the frames b) 30–90 and c) 90–180 share their endpoints with the previous frame; a multa of exactly
  30 days (top of a), bottom of b)) does not trigger the n.º 2 transfer (`suspension_floor_no_transfer`).
* Art. 31 n.º 1 points to the Estatuto Disciplinar and to art. 4 n.º 3 (labour regime of the host sector); the
  disciplinary procedure itself is not modelled. Art. 29 leaves the members' rights to a special diploma.
* Art. 34 and 35 are transitional / spent obligations; encoded relative to the (parameter) entry-into-force date.

## Left out
The disciplinary procedure to which art. 31 n.º 1 points, and the special diploma of art. 29.
-/

namespace Law.Acts.Lei_7_1992.P007

/-! ## Art. 5 — duration of civic service -/

/-- Source: Lei 7/1992 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Training period of civic service: three months. -/
def trainingMonths : Nat := 3

/-- Source: Lei 7/1992 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Total civic service in months: training plus an
effective period equal to the compulsory military service (`smoMonths`, parameter). -/
def civicServiceMonths (smoMonths : Nat) : Nat := trainingMonths + smoMonths

/-- Source: Lei 7/1992 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Training phases; the specific phase takes into
account the objector's qualifications and the host institution. -/
inductive TrainingPhase | general | specific
  deriving DecidableEq, Repr

theorem civic_longer_than_military (smo : Nat) : civicServiceMonths smo = smo + 3 ∧ smo < civicServiceMonths smo := by
  unfold civicServiceMonths trainingMonths; omega

/-! ## Art. 9 — refusal and abandonment -/

/-- Source: Lei 7/1992 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Abandonment: 5 consecutive or 10 interpolated
unjustified absences (`longestRun` = longest run of consecutive ones, `total` = all of them). -/
def isAbandonment (longestRun total : Nat) : Bool := longestRun ≥ 5 || total ≥ 10

/-- Source: Lei 7/1992 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Refusal by a recognised objector, or abandonment
without adequate justification, is punishable. -/
def punishable (recognisedObjector refused abandoned adequateJustification : Bool) : Bool :=
  recognisedObjector && (refused || (abandoned && !adequateJustification))

/-- Source: Lei 7/1992 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Public employment (State or other public entity)
may be kept or obtained unless the citizen failed to perform civic service when it was compulsory. -/
def mayHoldPublicEmployment (serviceCompulsory failedService : Bool) : Bool :=
  !(serviceCompulsory && failedService)

/-- Five consecutive absences are abandonment though far fewer than ten in total. -/
theorem five_consecutive_suffice : isAbandonment 5 5 = true ∧ isAbandonment 4 9 = false := by decide

/-! ## Art. 14 — cessation of objector status -/

/-- Source: Lei 7/1992 [corpo] art. 14 n.º 1 a) (vigor 1999-09-02). Crime categories that can end the status. -/
inductive CrimeCategory
  | life | physicalIntegrity | personalLiberty | peaceHumanity | publicPeace | state | robbery | commonDanger | other
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 14 n.º 1 a) (vigor 1999-09-02). Whether a crime is of a listed category. -/
def listedCrime : CrimeCategory → Bool
  | .other => false
  | _ => true

/-- Source: Lei 7/1992 [corpo] art. 14 n.º 1 (vigor 1999-09-02). The status ceases on: a) a prison sentence over
1 year for a listed crime whose conduct shows an intention contrary to the declared conviction; b) proven exercise of
functions for which the objector is inapt; c) other cases provided in the law. -/
def statusCeases (prisonMonths : Nat) (crime : CrimeCategory) (contraryIntention provenInaptFunctions
    otherLegalCase : Bool) : Bool :=
  (decide (prisonMonths > 12) && listedCrime crime && contraryIntention) || provenInaptFunctions || otherLegalCase

/-- Source: Lei 7/1992 [corpo] art. 14 n.º 2 (vigor 1999-09-02). Bodies told ex officio, to cancel the registration. -/
inductive Body | commission | gabinete | recruitmentCentre | tribunal
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 14 n.º 2 (vigor 1999-09-02). Recipients of the cessation communication. -/
def cessationRecipients : List Body := [.gabinete, .recruitmentCentre]

/-- A sentence of exactly one year never ends the status under a). -/
theorem one_year_sentence_not_enough (c : CrimeCategory) (i : Bool) :
    statusCeases 12 c i false false = false := by cases c <;> cases i <;> rfl

/-! ## Art. 20–22 — presentation, formal check, effects -/

/-- Source: Lei 7/1992 [corpo] art. 20 n.º 2 (vigor 1999-09-02). Places of presentation. -/
inductive Place | commission | ipjRegional | consulate | autonomousRegionService
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 20 n.º 3 (vigor 1999-09-02). Day by which the declaration must reach the
Commission: same day if lodged there, otherwise 5 days after receipt. (n.º 1: no time limit for lodging.) -/
def forwardingDeadline (place : Place) (receivedDay : Nat) : Nat :=
  if place = .commission then receivedDay else receivedDay + 5

/-- Source: Lei 7/1992 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Formal-regularity check within 15 days of receipt. -/
def formalCheckDeadline (receivedDay : Nat) : Nat := receivedDay + 15

/-- Source: Lei 7/1992 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Remedy period: at most 20 days from notification. -/
def remedyDeadline (notifiedDay : Nat) : Nat := notifiedDay + 20

/-- Source: Lei 7/1992 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Outcome of a defective declaration: summarily
rejected unless remedied within the period. -/
def summarilyRejected (notifiedDay : Nat) (remediedDay : Option Nat) : Bool :=
  match remediedDay with
  | none => true
  | some d => decide (d > remedyDeadline notifiedDay)

/-- Source: Lei 7/1992 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Communication of ineffectiveness to the recruitment
district within 5 days of the end of the remedy period. -/
def ineffectivenessNoticeDeadline (notifiedDay : Nat) : Nat := remedyDeadline notifiedDay + 5

/-- Source: Lei 7/1992 [corpo] art. 22 (vigor 1999-09-02). When the military obligations after enrolment are
suspended: at once if the declaration is lodged up to 30 days before incorporation (n.º 1), otherwise only after the
military service is completed (n.º 2). -/
inductive Suspension | immediate | afterMilitaryService
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 22 n.º 1 e n.º 2 (vigor 1999-09-02). Suspension effect by lodging day. -/
def suspensionEffect (lodgedDay incorporationDay : Nat) : Suspension :=
  if lodgedDay + 30 ≤ incorporationDay then .immediate else .afterMilitaryService

/-- Lodging on day 29 before incorporation already postpones the suspension until after military service. -/
theorem late_lodging_cliff (inc : Nat) (h : 30 ≤ inc) :
    suspensionEffect (inc - 30) inc = .immediate ∧ suspensionEffect (inc - 29) inc = .afterMilitaryService := by
  unfold suspensionEffect; constructor <;> split <;> first | rfl | omega

/-! ## Art. 25–27 — decision, notification, appeal -/

/-- Source: Lei 7/1992 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Recognition: absolute majority of the members,
no abstentions allowed (a vote with abstentions is not valid). -/
def recognised (members yes no abstentions : Nat) : Bool :=
  abstentions == 0 && yes + no ≤ members && decide (2 * yes > members)

/-- Source: Lei 7/1992 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Alternative reading: majority of the votes cast. -/
def recognisedVotesCast (members yes no abstentions : Nat) : Bool :=
  abstentions == 0 && yes + no ≤ members && decide (2 * yes > yes + no)

theorem readings_agree_when_all_vote (m y n : Nat) (h : y + n = m) :
    recognised m y n 0 = recognisedVotesCast m y n 0 := by
  subst h; simp [recognised, recognisedVotesCast]

theorem readings_differ_with_absences : recognised 7 3 1 0 = false ∧ recognisedVotesCast 7 3 1 0 = true := by
  decide

/-- Clamp-to-end-of-month month addition (modelling choice, see header). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 7/1992 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Decision deadline: three months from the lodging
of the declaration. -/
def decisionDeadline (lodged : Date) : Date := addMonths lodged 3

/-- Source: Lei 7/1992 [corpo] art. 25 n.º 3 (vigor 1900-01-01). A decision is timely iff on or before the deadline. -/
def decisionTimely (lodged decided : Date) : Bool := decide (decided ≤ decisionDeadline lodged)

example : decisionDeadline ⟨1999, 11, 30⟩ = ⟨2000, 2, 29⟩ := by decide

/-- Source: Lei 7/1992 [corpo] art. 26 n.º 1 (vigor 1999-09-02). Notification to the declarant (with the minutes)
within 5 days of the deliberation. -/
def notificationDeadline (deliberationDay : Nat) : Nat := deliberationDay + 5

/-- Source: Lei 7/1992 [corpo] art. 26 n.º 2 e n.º 3 (vigor 1999-09-02). Ex officio recipients: recognition goes to
the Gabinete and the recruitment centre; a definitive non-recognition only to the recruitment centre; a non-definitive
refusal to nobody. -/
def decisionRecipients (recognition definitive : Bool) : List Body :=
  if recognition then [.gabinete, .recruitmentCentre]
  else if definitive then [.recruitmentCentre] else []

/-- Source: Lei 7/1992 [corpo] art. 27 n.º 1 (vigor 1999-09-02). Contentious appeal to the tribunal administrativo de
círculo within 20 days; it suspends military obligations. -/
def appealDeadline (notifiedDay : Nat) : Nat := Prazos.ccEndJuizo Prazos.calendario notifiedDay 20

/-- The 20 days end on 27 July 2025, in the judicial holidays: the last day is 1 September. -/
example : appealDeadline (Date.toDays ⟨2025, 7, 7⟩) = Date.toDays ⟨2025, 9, 1⟩ := by decide +kernel

/-- Source: Lei 7/1992 [corpo] art. 27 n.º 1 (vigor 1999-09-02). An appeal lodged in time suspends military
obligations. -/
def appealSuspends (notifiedDay appealDay : Nat) : Bool := decide (appealDay ≤ appealDeadline notifiedDay)

/-- Source: Lei 7/1992 [corpo] art. 27 n.º 2 (vigor 1999-09-02). The appeal is an urgent process in every instance. -/
def appealUrgent : Bool := true

/-- Source: Lei 7/1992 [corpo] art. 27 n.º 3 (vigor 1999-09-02). The objector pays costs only when condemned as a
bad-faith litigant (then costs under the general rules). -/
def objectorPaysCosts (badFaithLitigant : Bool) : Bool := badFaithLitigant

/-! ## Art. 29 — Commission members -/

/-- Source: Lei 7/1992 [corpo] art. 29 (vigor 1900-01-01). Members are appointed for three years. -/
def memberTermYears : Nat := 3

/-- Source: Lei 7/1992 [corpo] art. 29 (vigor 1900-01-01). End year of a term appointed in `startYear`. -/
def termEndYear (startYear : Nat) : Nat := startYear + memberTermYears

/-! ## Art. 31–32 — discipline -/

/-- Source: Lei 7/1992 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Penalties of the Estatuto Disciplinar. -/
inductive EdPenalty | multa | suspensao | inactividade | aposentacaoCompulsiva | demissao
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 31 n.º 1 a) b) c) (vigor 1900-01-01). Frame (min, max) in days of half the daily
allowance replacing each penalty. -/
def multaFrame : EdPenalty → Nat × Nat
  | .multa => (3, 30)
  | .suspensao | .inactividade => (30, 90)
  | .aposentacaoCompulsiva | .demissao => (90, 180)

/-- Source: Lei 7/1992 [corpo] art. 31 n.º 1 (vigor 1900-01-01). A multa of `days` is within the frame. -/
def multaLawful (p : EdPenalty) (days : Nat) : Bool :=
  (multaFrame p).1 ≤ days && days ≤ (multaFrame p).2

/-- Source: Lei 7/1992 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Amount lost: `days` × half the daily allowance
(cents; integer division truncates the odd half-cent, the text gives no rounding rule). -/
def multaAmount (days : Nat) (dailyAllowance : Cents) : Int := (days : Int) * dailyAllowance / 2

/-- Source: Lei 7/1992 [corpo] art. 31 n.º 2 (vigor 1900-01-01). A multa over 30 days entails transfer to another
service. -/
def transferRequired (days : Nat) : Bool := decide (days > 30)

theorem suspension_floor_no_transfer :
    multaLawful .suspensao 30 = true ∧ transferRequired 30 = false := by decide

/-- Every penalty heavier than `multa` can entail transfer, `multa` never does. -/
theorem transfer_by_penalty :
    (∀ d, multaLawful .multa d = true → transferRequired d = false) ∧
    (∀ p, p ≠ .multa → ∃ d, multaLawful p d = true ∧ transferRequired d = true) := by
  refine ⟨fun d h => ?_, fun p hp => ?_⟩
  · simp [multaLawful, multaFrame, transferRequired] at *; omega
  · cases p
    · exact absurd rfl hp
    all_goals exact ⟨90, by decide⟩

/-- Source: Lei 7/1992 [corpo] art. 32 n.º 1 e n.º 2 (vigor 1900-01-01). The host service investigates; the
reported file goes to the Gabinete for decision within 3 days of the report. -/
def remittanceDeadline (reportDay : Nat) : Nat := reportDay + 3

/-- Source: Lei 7/1992 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Holder of disciplinary competence: the PM, or by
delegation the minister overseeing the Gabinete, who may subdelegate. -/
inductive DisciplinaryAuthority | primeMinister | delegateMinister | subdelegate
  deriving DecidableEq, Repr

/-- Source: Lei 7/1992 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Who holds the competence given the delegations. -/
def disciplinaryAuthority (delegated subdelegated : Bool) : DisciplinaryAuthority :=
  if !delegated then .primeMinister else if subdelegated then .subdelegate else .delegateMinister

/-! ## Art. 33 — penalties -/

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Refusal: prison up to 2 years but never below the
duration of civic service; frame (min, max) in months. -/
def refusalFrame (smoMonths : Nat) : Nat × Nat := (civicServiceMonths smoMonths, 24)

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Unjustified abandonment: same penalty, the service
already performed being taken into account (reading: it lowers the floor). -/
def abandonmentFrame (smoMonths servedMonths : Nat) : Nat × Nat :=
  (civicServiceMonths smoMonths - servedMonths, 24)

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 3 e n.º 4 (vigor 1900-01-01). Non-attendance at an extraordinary
call-up: for refresher service up to 6 months; in states of exception 6 months to 3 years (min, max in months). -/
def callUpFrame (stateOfException : Bool) : Nat × Nat :=
  if stateOfException then (6, 36) else (0, 6)

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 5 (vigor 1900-01-01). Prison under n.º 1–4 cannot be replaced by a fine. -/
def prisonReplaceableByFine : Bool := false

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 6 (vigor 1900-01-01). Reporting failures (residence change, enrolment
forms, non-appearance, annual proof for a postponement): fine up to 30 days, from knowledge of the decision. -/
def reportingFineMaxDays (anyFailure knewDecision : Bool) : Nat :=
  if anyFailure && knewDecision then 30 else 0

/-- Source: Lei 7/1992 [corpo] art. 33 n.º 7 e n.º 8 (vigor 1900-01-01). Civic service left after serving a prison
penalty of n.º 1–4 (served time counts as service); a positive remainder is placed per service convenience. -/
def residualServiceMonths (smoMonths alreadyServed prisonServed : Nat) : Nat :=
  civicServiceMonths smoMonths - alreadyServed - prisonServed

theorem refusal_frame_nonempty_iff (smo : Nat) :
    (refusalFrame smo).1 ≤ (refusalFrame smo).2 ↔ smo ≤ 21 := by
  simp [refusalFrame, civicServiceMonths, trainingMonths]; omega

/-- n.º 1 + n.º 7: a lawful refusal sentence always exhausts the civic service, so n.º 8 never applies to it. -/
theorem refusal_leaves_no_residual_service (smo p : Nat) (h : (refusalFrame smo).1 ≤ p) :
    residualServiceMonths smo 0 p = 0 := by
  simp [refusalFrame, residualServiceMonths] at *; omega

/-- The abandonment floor falls as service accumulates and never exceeds the refusal floor. -/
theorem abandonment_floor_le_refusal (smo s : Nat) :
    (abandonmentFrame smo s).1 ≤ (refusalFrame smo).1 := by
  simp [abandonmentFrame, refusalFrame]

/-! ## Art. 34–35 — transitional -/

/-- Source: Lei 7/1992 [corpo] art. 34 n.º 1 (vigor 1900-01-01). A court case brought under Lei 6/85 goes to the
Comissão Nacional iff its decision is not yet res judicata. -/
def pendingCaseToCommission (broughtUnderLei6_85 resJudicata : Bool) : Bool :=
  broughtUnderLei6_85 && !resJudicata

/-- Source: Lei 7/1992 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Courts send the list of pending cases to the
Gabinete within 60 days of entry into force (parameter date). -/
def pendingListDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Source: Lei 7/1992 [corpo] art. 35 (vigor 1900-01-01). Regulation by decree-law within 60 days of entry into
force (parameter date). -/
def regulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

end Law.Acts.Lei_7_1992.P007
