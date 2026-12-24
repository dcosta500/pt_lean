import Law.Common
import Law.Fiscal.CPPT

/-!
# CPPT (DL 433/1999, anexo), batch 003: urgent and residual court remedies, guarantees, insolvency,
# citation, opposition and seizure in tax enforcement (arts. 143-147, 170-194, 208-227)

## Articles formalized
143, 144, 145, 146-B, 146-D, 147, 170, 171, 177, 180, 181, 183-B, 188, 189, 191, 193, 194, 208, 210,
220, 221, 223, 224, 227. None is triaged.

## Modelling choices
* Days are day numbers (`Law.Date.toDays`); hours are used only for art. 188. A day count `k` that
  runs from day `t` ends on day `t + k` (the trigger day is not counted). Every deadline here is the
  *raw* last day: the transfer to the next working day (art. 20 n.º 1) is
  `Law.Fiscal.CPPT.shiftService`
  and the procedural counting of art. 20 n.º 2 is `Law.Fiscal.CPPT.cpcEnd`; neither is applied here,
  except in arts. 143 to 145 and 146-B.
* Arts. 143, 144 and 145 n.º 2: the challenge and the action are acts in court, so the end passes
  from a Saturday, a Sunday, a holiday or the judicial holidays (art. 20 n.º 1, which refers to
  Código Civil, art. 279; `Law.Fiscal.CPPT.shiftCourt`), although the challenges are urgent. The
  other reading: the petition may be filed during the judicial holidays, so they are not equated to
  Sundays (`Law.Fiscal.CPPT.shiftService`).
* Art. 146-B n.º 2: the petition opens a case in court, so its 10 days end like those of arts. 143
  and 144, with the same other reading. N.º 4: the opposition comes in an urgent case already
  running (art. 146-D n.º 1), so its 10 days follow the Código de Processo Civil (arts. 20 n.º 2 and
  138): they run through the judicial holidays and pass from a weekend or public holiday.
* Arts. 143 n.º 1 and 144 n.º 1: the "15 dias" are kept as 15 days, because the text gives a number.
  The other reading: they are the two weeks of Código Civil, art. 279 d).
* Months and years are counted with `Law.Fiscal.CPPT.addMonths` (Código Civil art. 279 c)).
* Money is in cents (`Nat`). The unidade de conta and the salário mínimo nacional are parameters.
  Art. 227 is kept exact by working in quarter-cents.
* Judgments left to the tax body or the court (most adequate remedy, insuperable cause, suitable
  depositary, effectiveness, imputability) are `Bool` inputs.
* `Law.Fiscal.CPPT.Deadline` already lists several of these numbers as bare data; here each is
  attached to its trigger, conditions and consequence.

## Readings that differ (not claimed as defects)
* Art. 145 n.º 2 names two starting events ("a constituição do direito ou o conhecimento da lesão")
  and does not say which governs: `constitution_term_can_expire_before_injury_is_known`.
* Art. 189 n.º 8 with n.º 1: is the 15-day term after the litigation an extra chance, or the only one,
  for asking for instalments? `instalment_readings_differ_iff`.
* Art. 224 n.º 1 c) sends back to b), whose 30 days run "a contar da penhora": `credit_readings_gap`.
* Art. 227 n.º 2 a)-b): whether the quarter of the fee that is not "parte líquida" can be seized:
  `seizure_readings_gap`.
* Art. 227 n.º 2 d): the floor and the cap are worked out by each payer: `two_payers_double_cap`.

## Findings
* `small_wage_costs_more_than_it_brings` (art. 227 n.º 2 h)): on the literal reading, receiving any wage
  or pension in the month, however small, removes the whole protection of professional fees; it depends
  on "não aufiram" covering any amount (the qualifier "que assegurem a sua subsistência" may limit it).
* `deposit_can_fall_due_with_the_reduction_order` (art. 223 n.ºs 8-9): an ambiguity, not a defect: the
  bank's deposit term is "o prazo referido no número anterior", which is the tax body's own term for
  ordering the release or reduction. Read literally both end on the same day; read as borrowing only the
  length of the term, counted from the order, the problem disappears.

## Left out
Art. 221 n.º 1 c): the descriptive contents of the record other than signatures. Art. 223 n.ºs 1-4,
11-14 and 227 n.º 2 i): channels, optional practices and use of databases, with no condition to
compute. Art. 188 n.º 1: form of the order. Art. 208 n.º 1: the contents of the information sent.
-/

namespace Law.Acts.DL_433_1999.P003

open Law Law.Date
open Law.Fiscal.CPPT (addMonths ValidDate months3 months12 oposicaoEndCC shiftService
  shiftService_ge shiftCourt shiftCourt_ge)

/-! ## Arts. 143-144: seizures and precautionary measures -/

/-- A seizure of goods by the tax administration. -/
structure Seizure where
  /-- day the record (auto) was drawn up -/
  recordDay : Nat
  /-- tax law requires the seizure to be notified to the owner or holder -/
  notificationRequired : Bool
  /-- day of that notification, if it has been made -/
  notifiedDay : Option Nat

/-- Source: DL 433/1999 [anexo] art. 143 n.ºs 1 e 5 (vigor 1900-01-01). Last day to challenge the
seizure: 15 days from the record, or from the notification when tax law requires one. `none`: a
required notification has not been made, so the term has not started. -/
def seizureChallengeEnd (s : Seizure) : Option Nat :=
  if s.notificationRequired then s.notifiedDay.map (fun d => shiftCourt (d + 15))
  else some (shiftCourt (s.recordDay + 15))

/-- The 15 days end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : seizureChallengeEnd ⟨toDays ⟨2025, 4, 10⟩, false, none⟩ =
    some (toDays ⟨2025, 4, 28⟩) := by decide +kernel

inductive Claimant | owner | holder | other
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 143 n.ºs 1, 4 e 5 (vigor 1900-01-01). The challenge is admissible
if brought by the owner or holder of the goods and within the term. -/
def seizureChallengeAdmissible (s : Seizure) (c : Claimant) (filed : Nat) : Bool :=
  (c == .owner || c == .holder) &&
    (match seizureChallengeEnd s with | none => true | some e => decide (filed ≤ e))

/-- Source: DL 433/1999 [anexo] art. 143 n.º 3 (vigor 1900-01-01); art. 144 n.º 2 (vigor 1900-01-01).
Area of the competent first-instance tax court: for a seizure, where it was carried out; for another
precautionary measure, the area of the tax service that adopted it. -/
def competentArea {Area : Type} (isSeizure : Bool) (placeOfSeizure areaOfService : Area) : Area :=
  if isSeizure then placeOfSeizure else areaOfService

/-- Source: DL 433/1999 [anexo] art. 143 n.º 2 (vigor 1900-01-01); art. 144 n.º 3 (vigor 1900-01-01).
Judicial acts in both challenges precede any judicial act that is not urgent: `true` when the first act
must go before the second. Between two urgent acts the articles set no order. -/
def mustPrecede (firstIsUrgentChallenge secondIsUrgent : Bool) : Bool :=
  firstIsUrgentChallenge && !secondIsUrgent

inductive GoodsStatus | definitivelyReleased | stillSeized
  deriving DecidableEq

inductive ChallengeOutcome
  | extinct
  | decided (goods : GoodsStatus)
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 143 n.ºs 6 e 7 (vigor 1900-01-01). Regularising the tax situation
while the challenge is pending extinguishes it. Otherwise the judgment is res judicata in pending
contra-ordenação proceedings and a release is definitive whatever is decided on the coima
(`_fineImposed` has no effect). -/
def seizureChallengeOutcome (regularisedWhilePending courtReleases _fineImposed : Bool) :
    ChallengeOutcome :=
  if regularisedWhilePending then .extinct
  else .decided (if courtReleases then .definitivelyReleased else .stillSeized)

/-- Source: DL 433/1999 [anexo] art. 144 n.º 1 (vigor 1900-01-01). Last day to challenge another
precautionary measure: 15 days after it was carried out, or after the interested party's effective
knowledge of it when that is later. -/
def measureChallengeEnd (carriedOut knownOn : Nat) : Nat :=
  shiftCourt (max carriedOut knownOn + 15)

/-- The 15 days end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : measureChallengeEnd (toDays ⟨2025, 4, 1⟩) (toDays ⟨2025, 4, 10⟩) =
    toDays ⟨2025, 4, 28⟩ := by decide +kernel

/-- Source: DL 433/1999 [anexo] art. 144 n.ºs 1, 4 e 5 (vigor 1900-01-01). What a challenge needs
before the court can annul the measure in whole or in part: timely filing, reasons of fact and law,
the hearing of the tax administration, and an illegality of any kind. -/
def measureAnnullable (carriedOut knownOn filed : Nat)
    (reasonsStated administrationHeard anyIllegality : Bool) : Bool :=
  decide (filed ≤ measureChallengeEnd carriedOut knownOn) && reasonsStated && administrationHeard &&
    anyIllegality

/-- Source: DL 433/1999 [anexo] art. 144 n.º 6 (vigor 1900-01-01). Acts open to the tax administration
before the decision: the measure stays in force (no suspensive effect), but acts that may compromise
the useful effects of the proceedings are barred. -/
def administrationMayAct (decided compromisesUsefulEffect : Bool) : Bool :=
  decided || !compromisesUsefulEffect

/-- Where no notification is required, an owner who learns of a seizure after the end of the 15 days
from the record is already out of time under art. 143, although the same late knowledge would leave
the full 15
days under art. 144 n.º 1. Art. 144 applies "sem prejuízo" of art. 143, so it does not help him. -/
theorem seizure_term_ignores_late_knowledge (s : Seizure) (known : Nat)
    (hn : s.notificationRequired = false) (hk : shiftCourt (s.recordDay + 15) < known) :
    seizureChallengeAdmissible s .owner known = false ∧
      known + 15 ≤ measureChallengeEnd s.recordDay known := by
  constructor
  · simp [seizureChallengeAdmissible, seizureChallengeEnd, hn]; omega
  · have := shiftCourt_ge (max s.recordDay known + 15)
    unfold measureChallengeEnd
    omega

/-! ## Art. 145: action to have a right recognised -/

/-- The event from which the four years run. -/
inductive RecognitionTrigger
  | rightConstituted (d : Date)
  | injuryKnown (d : Date)

/-- Source: DL 433/1999 [anexo] art. 145 n.º 2 (vigor 1900-01-01). Last day to bring the action: four
years after the right was constituted or the interested party knew of the injury. The article does not
say which event governs when both exist, so the trigger is an input. -/
def recognitionActionEnd : RecognitionTrigger → Date
  | .rightConstituted d => ofDays (shiftCourt (toDays (addMonths d 48)))
  | .injuryKnown d => ofDays (shiftCourt (toDays (addMonths d 48)))

/-- The four years end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : recognitionActionEnd (.injuryKnown ⟨2021, 4, 25⟩) = ⟨2025, 4, 28⟩ := by decide +kernel

/-- Source: DL 433/1999 [anexo] art. 145 n.ºs 1, 2 e 3 (vigor 1900-01-01). The action may be brought by
whoever claims to hold the right or interest, within the term, and only if it is the most adequate
means for full, effective protection. -/
def recognitionActionAdmissible (claimsTitle mostAdequateMeans : Bool) (t : RecognitionTrigger)
    (filed : Date) : Bool :=
  claimsTitle && mostAdequateMeans && decide (filed ≤ recognitionActionEnd t)

/-- Source: DL 433/1999 [anexo] art. 145 n.º 4 (vigor 1900-01-01). The action follows the impugnação
procedure; the defendant is the entity competent to decide the request. -/
def recognitionDefendant {Entity : Type} (competentToDecide : Entity) : Entity := competentToDecide

/-- The two starting events can give incompatible answers. A right constituted on 10 January 2020 and
injured, to the holder's knowledge, on 1 March 2025: counted from the constitution the action was
already barred before the injury was known; counted from the knowledge it is open until 2029. -/
theorem constitution_term_can_expire_before_injury_is_known :
    recognitionActionEnd (.rightConstituted ⟨2020, 1, 10⟩) = ⟨2024, 1, 10⟩ ∧
    recognitionActionAdmissible true true (.rightConstituted ⟨2020, 1, 10⟩) ⟨2025, 3, 1⟩ = false ∧
    recognitionActionEnd (.injuryKnown ⟨2025, 3, 1⟩) = ⟨2029, 3, 1⟩ := by decide +kernel

/-! ## Arts. 146-B and 146-D: appeal against direct access to bank information -/

inductive AppealedDecision
  /-- decision giving direct access to the taxpayer's own bank information (n.º 1) -/
  | bankAccess
  /-- the appeal provided for in LGT art. 89-A (n.º 5) -/
  | lgt89A
  | other
  deriving DecidableEq

structure BankAccessAppeal where
  decision : AppealedDecision
  /-- day the taxpayer was notified of the decision -/
  notified : Nat
  filed : Nat
  reasonsSummarised : Bool
  /-- the evidence, which must accompany the petition, is attached -/
  evidenceAttached : Bool
  evidenceOnlyDocumentary : Bool
  signedByLawyer : Bool
  /-- the law gives the appeal suspensive (rather than merely devolutive) effect -/
  suspensive : Bool

/-- Source: DL 433/1999 [anexo] art. 146-B n.ºs 1, 2, 3 e 5 (vigor 2001-01-01). The appeal is in order
if filed within 10 days of the notification, with summary reasons and purely documentary evidence
attached. A lawyer's signature is not needed and the effect of the appeal does not change the term, so
`signedByLawyer` and `suspensive` are not used. The same rules serve the appeal of LGT art. 89-A. -/
def bankAccessAppealInOrder (a : BankAccessAppeal) : Bool :=
  a.decision != .other && decide (a.filed ≤ shiftCourt (a.notified + 10)) && a.reasonsSummarised &&
    a.evidenceAttached && a.evidenceOnlyDocumentary

/-- Notified on 10 July 2026, the 10 days end in the judicial holidays: the last day is 1
September. -/
example : [1, 2].map (fun d => bankAccessAppealInOrder
      ⟨.bankAccess, toDays ⟨2026, 7, 10⟩, toDays ⟨2026, 9, d⟩, true, true, true, false, false⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 433/1999 [anexo] art. 146-B n.º 1 (vigor 2001-01-01). The petition goes to the
first-instance tax court of the area of the taxpayer's tax domicile. -/
def bankAccessCourtArea {Area : Type} (taxDomicile : Area) : Area := taxDomicile

/-- Source: DL 433/1999 [anexo] art. 146-B n.º 4 (vigor 2001-01-01). The director-general, once
notified, may oppose within 10 days, with the evidence attached. -/
def bankAccessOppositionInOrder (notified filed : Nat) (evidenceAttached : Bool) : Bool :=
  decide (filed ≤ shiftService (notified + 10)) && evidenceAttached

/-- Notified on 15 April 2025, the 10 days end on Friday, 25 April, a holiday. -/
example : [28, 29].map (fun d => bankAccessOppositionInOrder (toDays ⟨2025, 4, 15⟩)
      (toDays ⟨2025, 4, d⟩) true) = [true, false] := by
  decide +kernel

/-- Source: DL 433/1999 [anexo] art. 146-D n.ºs 1 e 2 (vigor 2019-11-16). The art. 146-B proceedings are
urgent; the court decision is due within three months of the filing of the initial petition. -/
def bankAccessDecisionDue (petitionFiled : Date) : Date := addMonths petitionFiled 3

/-- The three months run from the petition and include the administration's 10 days. If it is notified
`x` days after the petition, the court has between `79 - x` and `82 - x` days left once those 10 days
end. -/
theorem days_left_to_decide (f : Date) (h : ValidDate f) (x : Nat) (hx : x ≤ 79) :
    let oppositionEnds := toDays f + x + 10
    oppositionEnds + (79 - x) ≤ toDays (bankAccessDecisionDue f) ∧
      toDays (bankAccessDecisionDue f) ≤ oppositionEnds + (82 - x) := by
  have := months3 f h
  simp only [bankAccessDecisionDue]
  omega

/-! ## Art. 147: order to perform a duty -/

/-- Source: DL 433/1999 [anexo] art. 147 n.ºs 1, 2 e 3 (vigor 2019-11-16). Conditions for asking the
court to order the administration to act: it omitted a legal duty ("prestação jurídica"), the omission
may injure a right or legitimate interest in tax matters, this is the most adequate means compared with
the Code's other remedies, and the request identifies the omission, the right and the acts sought. -/
def performanceOrderAvailable (dutyOmitted mayInjureRight mostAdequateMeans requestComplete : Bool) :
    Bool :=
  dutyOmitted && mayInjureRight && mostAdequateMeans && requestComplete

/-- Source: DL 433/1999 [anexo] art. 147 n.º 4 (vigor 2019-11-16). Last day for the administration to
answer the request; the judge decides after it. The article does not name the trigger; it is taken to
be the day the administration is notified of the request. -/
def performanceAnswerEnd (notified : Nat) : Nat := notified + 15

/-- Source: DL 433/1999 [anexo] art. 147 n.ºs 4 e 5 (vigor 2019-11-16). An order is lawful in time if it
is given once the 15 days are over, gives a term of no fewer than 30 and no more than 120 days, and
specifies the acts to be done. -/
def performanceOrderLawful (notified orderDay termDays : Nat) (actsSpecified : Bool) : Bool :=
  decide (performanceAnswerEnd notified < orderDay) && decide (30 ≤ termDays) &&
    decide (termDays ≤ 120) && actsSpecified

/-- Under a lawful order the administration can never be made to perform within 45 days of learning of
the request. The article sets no term for the judge, so there is no upper bound. -/
theorem performance_never_due_within_45_days (n o t : Nat) (s : Bool)
    (h : performanceOrderLawful n o t s = true) : n + 45 < o + t := by
  simp [performanceOrderLawful, performanceAnswerEnd] at h; omega

/-! ## Arts. 170, 171, 183-B: guarantees -/

/-- Source: DL 433/1999 [anexo] art. 170 n.ºs 1 e 2 (vigor 2013-01-01). Last day to ask for dispensation
from the guarantee: 15 days from the filing of the art. 169 remedy or, if the ground arose after that
term ended, 30 days after the ground arose. -/
def dispensationRequestEnd (remedyFiled groundArose : Nat) : Nat :=
  if remedyFiled + 15 < groundArose then groundArose + 30 else remedyFiled + 15

/-- Source: DL 433/1999 [anexo] art. 170 n.ºs 1, 2 e 3 (vigor 2013-01-01). The request succeeds in form
if the law allows dispensation, it is timely, it gives reasons of fact and law, and it carries the
necessary documents. -/
def dispensationRequestInOrder (lawAllowsDispensation reasoned documented : Bool)
    (remedyFiled groundArose requested : Nat) : Bool :=
  lawAllowsDispensation && reasoned && documented &&
    decide (requested ≤ dispensationRequestEnd remedyFiled groundArose)

/-- Source: DL 433/1999 [anexo] art. 170 n.º 4 (vigor 2013-01-01). Day by which the enforcement body
must decide the request: 10 days after it was submitted. -/
def dispensationDecisionDue (requested : Nat) : Nat := requested + 10

/-- A ground that arises while the 15 days are running leaves only what remains of them, down to zero on
the last day; one that arises a day later opens a fresh 30 days. -/
theorem dispensation_cliff (f : Nat) :
    (∀ g, f ≤ g → g ≤ f + 15 → dispensationRequestEnd f g - g = 15 - (g - f)) ∧
    (∀ g, f + 15 < g → dispensationRequestEnd f g - g = 30) := by
  constructor
  · intro g h1 h2; unfold dispensationRequestEnd; split <;> omega
  · intro g h; unfold dispensationRequestEnd; split <;> omega

/-- How compensation for an undue guarantee is asked for. -/
inductive CompensationRequest
  /-- in the reclamação, impugnação or recurso itself -/
  | inPleading
  /-- later, in the same case, on the given day -/
  | laterInCase (day : Nat)
  /-- outside the case in which the legality of the debt is disputed -/
  | separateCase
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 171 n.ºs 1 e 2 (vigor 1900-01-01). Compensation for a bank or
equivalent guarantee unduly given is asked for in the case where the legality of the debt is disputed:
in the pleading or, if the ground arose after it (`supervening = some day`), within 30 days. -/
def compensationRequestInOrder (supervening : Option Nat) : CompensationRequest → Bool
  | .inPleading => true
  | .laterInCase d => match supervening with
    | some g => decide (d ≤ g + 30)
    | none => false
  | .separateCase => false

/-- Source: DL 433/1999 [anexo] art. 183-B n.º 1 (vigor 2019-11-16). The guarantee given to suspend
enforcement lapses if the guaranteed party wins entirely at first instance in an impugnação judicial or
an oposição. -/
def guaranteeLapsesOnJudgment (impugnacaoOrOposicao favourableInFull : Bool) : Bool :=
  impugnacaoOrOposicao && favourableInFull

/-- Source: DL 433/1999 [anexo] art. 183-B n.º 2 (vigor 2019-11-16). Day by which the enforcement body
must cancel the lapsed guarantee of its own motion: 30 days after notification of the decision. `none`:
the guarantee has not lapsed under n.º 1. -/
def guaranteeCancellationDue (impugnacaoOrOposicao favourableInFull : Bool) (notified : Nat) :
    Option Nat :=
  if guaranteeLapsesOnJudgment impugnacaoOrOposicao favourableInFull then some (notified + 30) else none

/-! ## Art. 177: duration of the enforcement -/

/-- Source: DL 433/1999 [anexo] art. 177 (vigor 1900-01-01). The enforcement overruns its term when it
is still open more than one year after it was instituted and no insuperable, duly justified cause
explains it. The article attaches no consequence to the overrun. -/
def enforcementOverrun (instituted today : Date) (stillOpen insuperableCauseJustified : Bool) : Bool :=
  stillOpen && !insuperableCauseJustified && decide (toDays (addMonths instituted 12) < toDays today)

/-! ## Arts. 180-181: insolvency and recovery -/

inductive EnforcementStatus | normal | stayed | resumed
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 180 n.ºs 1, 5 e 6 (vigor 2021-02-27). State of a tax enforcement.
`opening` is the day of the insolvency declaration or of the order continuing the recovery action
(`none`: there is none). Debts that fell due after it follow the normal course; the others are stayed,
whether the enforcement is pending or new, and resume if the company, the insolvent or those
subsidiarily liable later acquire assets and the debt is not time-barred. The obligations the Treasury
assumed in the recovery proceedings are also reserved (`recoveryObligationsBar`). -/
def enforcementStatus (opening : Option Nat) (debtDue : Nat)
    (assetsAcquiredLater timeBarred recoveryObligationsBar : Bool) : EnforcementStatus :=
  match opening with
  | none => .normal
  | some o =>
    if o < debtDue then .normal
    else if assetsAcquiredLater && !timeBarred && !recoveryObligationsBar then .resumed
    else .stayed

/-- Source: DL 433/1999 [anexo] art. 180 n.º 2 (vigor 2021-02-27). Once the court has called up the
enforcement files and joined them, the Ministério Público claims the credits unless a special
representative has been appointed. -/
def publicProsecutorClaims (specialRepresentativeAppointed : Bool) : Bool :=
  !specialRepresentativeAppointed

/-- Source: DL 433/1999 [anexo] art. 180 n.º 3 (vigor 2021-02-27). A file may be sent to the court only
after its costs are counted and the default interest due is calculated. -/
def readyToSend (accountMade defaultInterestCalculated : Bool) : Bool :=
  accountMade && defaultInterestCalculated

/-- Source: DL 433/1999 [anexo] art. 180 n.º 4 (vigor 2021-02-27). Last day to return the called-up
files: eight days from the end of the recovery or insolvency proceedings. -/
def filesReturnEnd (proceedingsEnded : Nat) : Nat := proceedingsEnded + 8

/-- The insolvency administrator's starting event. -/
inductive AdministratorTrigger
  | insolvencyJudgmentNotified (day : Nat)
  | citedInTaxEnforcement (day : Nat)

/-- Source: DL 433/1999 [anexo] art. 181 n.º 2 (vigor 2018-01-01). Last day for the administrator to ask
that the files be called up: 10 days from notification of the insolvency judgment or from the citation
made to him in a tax enforcement. -/
def callUpRequestEnd : AdministratorTrigger → Nat
  | .insolvencyJudgmentNotified d => d + 10
  | .citedInTaxEnforcement d => d + 10

/-- Source: DL 433/1999 [anexo] art. 181 n.º 2 (vigor 2018-01-01). Files the request must cover: those in
which the insolvent is debtor or liable party, pending in the enforcement bodies of his domicile or of
a place where he has assets or carries on trade or industry. -/
def mustBeCalledUp (insolventIsDebtorOrLiable pending atDomicile whereHasAssets whereTrades : Bool) :
    Bool :=
  insolventIsDebtorOrLiable && pending && (atDomicile || whereHasAssets || whereTrades)

/-- Source: DL 433/1999 [anexo] art. 181 n.º 2 (vigor 2018-01-01). Subsidiary liability of the
administrator as of `today`: the term has ended and no request was made by its last day. -/
def administratorLiable (t : AdministratorTrigger) (requested : Option Nat) (today : Nat) : Bool :=
  decide (callUpRequestEnd t < today) &&
    (match requested with | none => true | some r => decide (callUpRequestEnd t < r))

/-! ## Arts. 188-189: opening the enforcement, effects of citation -/

/-- Source: DL 433/1999 [anexo] art. 188 n.ºs 1 e 3 (vigor 2007-01-01). Latest hour for the order that
opens the enforcement and leads to the citation: 24 hours after the enforcement titles are received. In
computerised proceedings opening is electronic, with the issue of the title, and citation is immediate,
so there is no interval. -/
def openingOrderLatestHour (computerised : Bool) (receivedOrIssuedHour : Nat) : Nat :=
  if computerised then receivedOrIssuedHour else receivedOrIssuedHour + 24

/-- A debt certificate held by the enforcement body. -/
structure DebtCertificate where
  debtor : Nat
  arrivedOn : Nat
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 188 n.º 2 (vigor 2007-01-01). Certificates put in one file: all those
drawn up against the same debtor that are at the enforcement body on the day of opening. -/
def jointlyFiled (held : List DebtCertificate) (debtor openedOn : Nat) : List DebtCertificate :=
  held.filter fun c => c.debtor == debtor && decide (c.arrivedOn ≤ openedOn)

/-- Source: DL 433/1999 [anexo] art. 189 n.º 8 (vigor 2012-01-01). The request is made within the 15 days
after notification of the decision in the reclamação, impugnação, recurso or oposição that had suspended
the enforcement. `none`: there was no such suspension. -/
def withinPostLitigationTerm (decisionNotified : Option Nat) (requested : Nat) : Bool :=
  match decisionNotified with
  | none => false
  | some n => decide (n ≤ requested) && decide (requested ≤ n + 15)

/-- Source: DL 433/1999 [anexo] art. 189 n.ºs 3 e 8 (vigor 2012-01-01). Payment in kind (dação) may be
requested until the opposition term ends and, after a suspension for litigation, within 15 days of
notification of the decision. -/
def paymentInKindRequestTimely (oppositionEnd : Nat) (decisionNotified : Option Nat) (requested : Nat) :
    Bool :=
  decide (requested ≤ oppositionEnd) || withinPostLitigationTerm decisionNotified requested

/-- Source: DL 433/1999 [anexo] art. 189 n.ºs 1 e 8 (vigor 2012-01-01). Payment by instalments, first
reading: it may be requested until the sale is scheduled (`saleScheduled = none`: not yet), and n.º 8
gives one more chance after a suspension for litigation. -/
def instalmentsTimelyAdditional (saleScheduled decisionNotified : Option Nat) (requested : Nat) : Bool :=
  (match saleScheduled with | none => true | some s => decide (requested ≤ s)) ||
    withinPostLitigationTerm decisionNotified requested

/-- Source: DL 433/1999 [anexo] art. 189 n.ºs 1 e 8 (vigor 2012-01-01). Payment by instalments, second
reading: from the notification of the decision that ends a suspension, the 15 days of n.º 8 replace the
general term of n.º 1. -/
def instalmentsTimelyExclusive (saleScheduled decisionNotified : Option Nat) (requested : Nat) : Bool :=
  match decisionNotified with
  | some n => if n ≤ requested then decide (requested ≤ n + 15)
              else instalmentsTimelyAdditional saleScheduled none requested
  | none => instalmentsTimelyAdditional saleScheduled none requested

/-- The readings part exactly when the debtor asks more than 15 days after the decision was notified but
before a sale is scheduled: the first admits the request, the second rejects it. Under the second, the
debtor who litigated has less time than one who did nothing. -/
theorem instalment_readings_differ_iff (sale notif : Option Nat) (r : Nat) :
    instalmentsTimelyAdditional sale notif r ≠ instalmentsTimelyExclusive sale notif r ↔
      ∃ n, notif = some n ∧ n + 15 < r ∧ (∀ s, sale = some s → r ≤ s) := by
  cases notif with
  | none => simp [instalmentsTimelyExclusive]
  | some n =>
    cases sale with
    | none =>
      simp only [instalmentsTimelyAdditional, instalmentsTimelyExclusive, withinPostLitigationTerm]
      by_cases h : n ≤ r
      · simp [h]
      · simp [h]; omega
    | some s =>
      simp only [instalmentsTimelyAdditional, instalmentsTimelyExclusive, withinPostLitigationTerm]
      by_cases h : n ≤ r <;> by_cases h1 : r ≤ n + 15 <;> by_cases h2 : r ≤ s <;>
        simp [h, h1, h2] <;> omega

inductive InstalmentRequest | notMade | suspendedUntilDacaoDecided | underExamination
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 189 n.º 4 (vigor 2012-01-01). Both requests may be made together;
the instalment request then waits until the payment in kind is decided. -/
def instalmentRequestState (instalmentsRequested dacaoRequested dacaoDecided : Bool) : InstalmentRequest :=
  if !instalmentsRequested then .notMade
  else if dacaoRequested && !dacaoDecided then .suspendedUntilDacaoDecided
  else .underExamination

/-- Source: DL 433/1999 [anexo] art. 189 n.º 5 (vigor 2012-01-01). Debt that may still be paid by
instalments when the goods offered do not cover it: the excess of the debt over their value. -/
def debtLeftForInstalments (debt goodsValue : Nat) : Nat := debt - goodsValue

/-- Source: DL 433/1999 [anexo] art. 189 n.º 6 (vigor 2012-01-01). Enforcement goes on at once if the
instalments fall due under art. 200 n.º 1, or once the refusal of instalments or of payment in kind is
notified. -/
def enforcementGoesOn (instalmentsAccelerated instalmentRefusalNotified dacaoRefusalNotified : Bool) :
    Bool :=
  instalmentsAccelerated || instalmentRefusalNotified || dacaoRefusalNotified

/-! ## Arts. 191, 193, 194: citation -/

inductive CitationMode | simplePost | registeredPost | personal
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 191 n.ºs 1, 2 e 3 (vigor 2019-01-01). How the debtor is cited for a
debt of `debt` cents, `uc` being the unidade de conta: simple post up to 500 UC, but registered post
above 50 UC; personal in every other case (above 500 UC), to enforce joint or subsidiary liability, when
assets have to be sold, or when the enforcement body finds it more effective. -/
def citationMode (uc debt : Nat) (jointOrSubsidiary saleNeeded foundMoreEffective : Bool) :
    CitationMode :=
  if jointOrSubsidiary || saleNeeded || foundMoreEffective then .personal
  else if 500 * uc < debt then .personal
  else if 50 * uc < debt then .registeredPost
  else .simplePost

/-- N.º 1 announces simple post for every debt up to 500 UC, but n.º 2 leaves it only the first tenth of
that range. -/
theorem simple_post_iff (uc d : Nat) (a b c : Bool) :
    citationMode uc d a b c = .simplePost ↔ d ≤ 50 * uc ∧ a = false ∧ b = false ∧ c = false := by
  cases a <;> cases b <;> cases c <;> simp [citationMode]
  split
  · simp; omega
  · split
    · simp; omega
    · simp; omega

/-- Source: DL 433/1999 [anexo] art. 191 n.º 4 (vigor 2019-01-01). Any citation of this article may be made
to the electronic tax domicile or the reserved area of the Portal das Finanças, and then counts as
personal, whatever the mode `citationMode` requires. -/
def countsAsPersonal (mode : CitationMode) (toElectronicDomicileOrReservedArea : Bool) : Bool :=
  toElectronicDomicileOrReservedArea || mode == .personal

/-- Source: DL 433/1999 [anexo] art. 191 n.º 8 (vigor 2019-01-01). A citation by electronic transmission must
always carry the certified advanced electronic signature. The article does not say what follows if it
does not. -/
def signatureRuleMet (byElectronicTransmission certifiedAdvancedSignature : Bool) : Bool :=
  !byElectronicTransmission || certifiedAdvancedSignature

/-- Source: DL 433/1999 [anexo] art. 191 n.º 7 (vigor 2019-01-01). When the cited person can rebut the
presumed date. The text joins two cases with "e nos casos em que": (i) the citation took place after the
presumed date for a reason not imputable to him; (ii) he proves he had communicated the change under
art. 43. They are read here as alternatives. -/
def presumptionRebuttable (laterThanPresumed imputableToCited changeCommunicated : Bool) : Bool :=
  (laterThanPresumed && !imputableToCited) || changeCommunicated

/-- Source: DL 433/1999 [anexo] art. 191 n.ºs 6 e 7 (vigor 2019-01-01). Date of an electronic citation:
the 5th day after availability is registered or, if the presumption is rebutted, the actual day. -/
def electronicCitationDay (registered : Nat) (rebuttedWithActualDay : Option Nat) : Nat :=
  rebuttedWithActualDay.getD (registered + 5)

/-- What happened to a citation made by post or electronically: the cases art. 193 n.º 1 names, plus the
post returned with a new address, which it excludes. It does not name an electronic citation that was
accessed. -/
inductive CitationResult
  | postNotReturned
  | postReturnedNoNewAddress
  | postReturnedWithNewAddress
  | electronicMailboxNotAccessed
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 193 n.º 1 (vigor 2012-01-01). After a citation by post or electronic
transmission under art. 191, seizure follows if the post is not returned, or is returned without the
debtor's new address, or if the electronic mailbox is not accessed. -/
def seizureFollows : CitationResult → Bool
  | .postNotReturned | .postReturnedNoNewAddress | .electronicMailboxNotAccessed => true
  | .postReturnedWithNewAddress => false

/-- Source: DL 433/1999 [anexo] art. 193 n.ºs 2, 3 e 4 (vigor 2012-01-01). A sale may take place on
`saleDay` only after a prior personal citation, or citation by edital if the debtor's address is
unknown, and once 30 full days have passed since the opposition term ended. -/
def saleAllowed (personallyCited addressKnown citedByEdital : Bool) (oppositionEnd saleDay : Nat) : Bool :=
  (personallyCited || (!addressKnown && citedByEdital)) && decide (oppositionEnd + 30 < saleDay)

/-- With the opposition term of art. 203 n.º 1 a) (30 days from the citation, `oposicaoEndCC`), no sale
can take place in the 60 days after the citation. -/
theorem no_sale_within_60_days (p a e : Bool) (cited sale : Nat)
    (h : saleAllowed p a e (oposicaoEndCC cited) sale = true) : cited + 60 < sale := by
  have h1 : cited + 30 ≤ oposicaoEndCC cited := shiftService_ge _
  simp [saleAllowed] at h
  omega

inductive NotFoundOutcome
  /-- art. 194 does not apply -/
  | notApplicable
  /-- certificate drawn up so that the debt is declared "em falhas" -/
  | declaredUncollectable
  /-- immediate seizure, then the steps of art. 193 n.ºs 2 ff. -/
  | seizure
  /-- no known assets but someone else is liable: art. 194 gives no outcome (see art. 153 n.º 2) -/
  | pursueOthersLiable
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 194 n.ºs 1, 2 e 3 (vigor 2015-01-01). Debtor not found in an
enforcement above 500 UC, after inquiry into his current address and seizable assets. The last branch is
not in the article; it records the case that n.º 2 excludes and n.º 3 does not reach. -/
def debtorNotFound (uc debt : Nat) (found seizableAssets othersLiable : Bool) : NotFoundOutcome :=
  if found || decide (debt ≤ 500 * uc) then .notApplicable
  else if seizableAssets then .seizure
  else if othersLiable then .pursueOthersLiable
  else .declaredUncollectable

/-- The thresholds of arts. 191 and 194 fit together: whenever art. 194 applies, art. 191 requires
personal citation. -/
theorem not_found_implies_personal (uc d : Nat) (f s o a b c : Bool)
    (h : debtorNotFound uc d f s o ≠ .notApplicable) : citationMode uc d a b c = .personal := by
  have hd : 500 * uc < d := by
    apply Classical.byContradiction
    intro hn
    exact h (by simp [debtorNotFound, Nat.le_of_not_lt hn])
  simp [citationMode, hd]

/-! ## Arts. 208, 210: opposition -/

/-- Source: DL 433/1999 [anexo] art. 208 n.º 1 (vigor 2019-11-16). Last day for the enforcement body to
send the file electronically to the first-instance court: 20 days after the petition is filed as a
case ("autuada"). -/
def oppositionSendEnd (filedAsCase : Nat) : Nat := filedAsCase + 20

/-- Source: DL 433/1999 [anexo] art. 208 n.º 3 (vigor 2019-11-16). Within the same term the enforcement
body may rule on the merits and revoke the act that gave rise to the opposition, unless the law
expressly gives that power to another entity. -/
def mayRevokeAct (filedAsCase today : Nat) (powerGivenToOther : Bool) : Bool :=
  decide (today ≤ oppositionSendEnd filedAsCase) && !powerGivenToOther

inductive ReversionItem
  | allAgainstWhomReverted | thoseCited | thoseOpposingOnSameGround | stateOfThoseOppositions
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 208 n.º 2 (vigor 2019-11-16). What the enforcement body must also
identify when the opposition argues that the person cited is not liable because he did not act as
administrator or manager of the entity. -/
def reversionItemsDue (arguesNoManagement : Bool) : List ReversionItem :=
  if arguesNoManagement then
    [.allAgainstWhomReverted, .thoseCited, .thoseOpposingOnSameGround, .stateOfThoseOppositions]
  else []

/-- Source: DL 433/1999 [anexo] art. 210 (vigor 1900-01-01). Last day for the representative of the
Fazenda Pública to contest, once the opposition is received and he is notified: 30 days. -/
def treasuryContestEnd (notified : Nat) : Nat := notified + 30

/-! ## Arts. 220-221: common property of spouses, movables -/

/-- Source: DL 433/1999 [anexo] art. 220 (vigor 1900-01-01). Common property may be seized at once in an
enforcement for a tax coima or for a tax debt for which only one spouse is liable; the other spouse must
then be cited to ask for separation of property. -/
def commonPropertySeizable (taxFine exclusiveLiabilityOfOneSpouse : Bool) : Bool :=
  taxFine || exclusiveLiabilityOfOneSpouse

/-- Source: DL 433/1999 [anexo] art. 220 (vigor 1900-01-01). On day `today` the enforcement goes on over
the seized common property if separation was not requested within 30 days of the spouse's citation, or if
the separation case is suspended because the requester failed to move it forward. -/
def goesOnOverCommonProperty (spouseCited today : Nat) (separationRequested : Option Nat)
    (separationStalledByRequester : Bool) : Bool :=
  separationStalledByRequester ||
    (decide (spouseCited + 30 < today) &&
      (match separationRequested with | none => true | some r => decide (spouseCited + 30 < r)))

inductive Custody | removedToPublicStorage | deliveredToDepositary
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 221 n.º 1 a) e b) (vigor 2016-07-02). Seized movables are handed to a
suitable depositary, chosen by the officer and possibly the debtor himself, unless they can be removed
without inconvenience to the services or a public store. -/
def custodyOfMovables (removableWithoutInconvenience : Bool) : Custody :=
  if removableWithoutInconvenience then .removedToPublicStorage else .deliveredToDepositary

/-- Source: DL 433/1999 [anexo] art. 221 n.º 1 c) e d) (vigor 2016-07-02). The seizure record is properly
signed if the depositary or two witnesses sign it and, where the debtor is present and refuses to sign,
the refusal is noted. -/
def recordProperlySigned (depositarySigned : Bool) (witnesses : Nat)
    (debtorPresentAndRefuses refusalNoted : Bool) : Bool :=
  (depositarySigned || decide (2 ≤ witnesses)) && (!debtorPresentAndRefuses || refusalNoted)

/-- Source: DL 433/1999 [anexo] art. 221 n.º 2 (vigor 2016-07-02). Seizure by mere notification is possible
for movables among the assets of a VAT taxable person, even an exempt one, if the notification lists the
goods and names the depositary. -/
def seizableByNotification (ownedByVatTaxablePerson goodsListed depositaryNamed : Bool) : Bool :=
  ownedByVatTaxablePerson && goodsListed && depositaryNamed

/-- Source: DL 433/1999 [anexo] art. 221 n.º 3 (vigor 2016-07-02). Last day for the depositary to report
that the listed goods do not exist, in whole or in part: five days. The article does not name the
trigger; it is taken to be the notification. -/
def missingGoodsReportEnd (notified : Nat) : Nat := notified + 5

/-- Source: DL 433/1999 [anexo] art. 221 n.º 4 (vigor 2016-07-02). After a seizure by notification (n.º 2)
the debtor may freely dispose of the goods if they are fungible and he ensures that they are presented
within five days when notified to do so. `presentation` is the pair (day notified, day presented) if he
has been notified; the second component is `none` while they have not been presented. -/
def mayDispose (seizedByNotification fungible : Bool) (presentation : Option (Nat × Option Nat))
    (today : Nat) : Bool :=
  seizedByNotification && fungible &&
    (match presentation with
     | none => true
     | some (n, some p) => decide (p ≤ n + 5)
     | some (n, none) => decide (today ≤ n + 5))

/-! ## Art. 223: bank deposits -/

/-- Source: DL 433/1999 [anexo] art. 223 n.º 5 (vigor 2025-01-14). A deposit seizure is valid for at most
one year from the seizure or from its last renewal. -/
def depositSeizureValid (madeOrRenewed today : Date) : Bool :=
  decide (toDays today ≤ toDays (addMonths madeOrRenewed 12))

/-- Source: DL 433/1999 [anexo] art. 223 n.ºs 5 e 6 (vigor 2025-01-14). Amount seized after one more entry
in the account. While the seizure is valid and the enforcement body has not said otherwise, the bank must
seize each new entry at once, up to the maximum stated in the notification. `entry` is the part that may
be seized by law. -/
def seizeEntry (limit : Nat) (inForce toldOtherwise : Bool) (seized entry : Nat) : Nat :=
  if inForce && !toldOtherwise then max seized (min limit (seized + entry)) else seized

/-- Over any sequence of entries the bank ends up holding the smaller of the stated limit and the total
received: later entries never take the seizure above the limit. -/
theorem entries_fill_up_to_limit (limit : Nat) (entries : List Nat) (s : Nat) (hs : s ≤ limit) :
    entries.foldl (seizeEntry limit true false) s = min limit (s + entries.sum) := by
  induction entries generalizing s with
  | nil => simp; omega
  | cons e es ih =>
    have h1 : seizeEntry limit true false s e = min limit (s + e) := by
      simp [seizeEntry]; omega
    rw [List.foldl_cons, h1, ih _ (Nat.min_le_left _ _), List.sum_cons]
    omega

/-- Source: DL 433/1999 [anexo] art. 223 n.º 7 (vigor 2025-01-14). Last day for the bank to communicate the
balance seized and the accounts, or that the account or balance does not exist or cannot be seized: five
days from the seizure. -/
def balanceReportEnd (seized : Nat) : Nat := seized + 5

inductive OtherSeizuresOrder
  | release
  /-- the other seizures are cut down to this total -/
  | reduceTo (total : Nat)
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 223 n.º 8 (vigor 2025-01-14). Order the enforcement body must give once
it has received the bank's report: release the other seizures if the balance covers the debt; otherwise
reduce them "nos valores respetivos", taken to mean to the part of the debt the balance does not cover. -/
def orderOnOtherSeizures (debt balance : Nat) : OtherSeizuresOrder :=
  if debt ≤ balance then .release else .reduceTo (debt - balance)

/-- Source: DL 433/1999 [anexo] art. 223 n.º 8 (vigor 2025-01-14). Last day for that order: five days from
receipt of the bank's report. -/
def releaseOrderEnd (reportReceived : Nat) : Nat := reportReceived + 5

/-- Source: DL 433/1999 [anexo] art. 223 n.º 9 (vigor 2025-01-14). Last day for the bank to deposit the
seized sums to the order of the case, read literally: "no prazo referido no número anterior" is the same
five days, from the same event (the enforcement body receiving the report). -/
def bankDepositEndLiteral (reportReceived : Nat) : Nat := releaseOrderEnd reportReceived

/-- Source: DL 433/1999 [anexo] art. 223 n.º 9 (vigor 2025-01-14). Alternative reading: only the length of
the term is borrowed, and it runs from the day the bank is told the order of n.º 8. -/
def bankDepositEndFromOrder (orderCommunicated : Nat) : Nat := orderCommunicated + 5

/-- Source: DL 433/1999 [anexo] art. 223 n.º 10 (vigor 2025-01-14). Amount for which the bank is itself
enforced against in the same case if it does not deliver in time: the value of the deposit plus costs and
added expenses. `deadline` is the one given by the reading of n.º 9 that is adopted. -/
def bankEnforcedFor (deadline today : Nat) (delivered : Option Nat) (depositValue costs : Nat) : Nat :=
  let late := match delivered with
    | none => decide (deadline < today)
    | some d => decide (deadline < d)
  if late then depositValue + costs else 0

/-- **Reading-dependent ambiguity.** N.º 9 gives the bank "o prazo referido no número anterior", but n.º 8
is the tax body's term for ordering that the seizures be released or reduced, counted from its receipt of
the bank's report. On the literal reading a timely order given `k` days after the report leaves the bank
`5 - k` days to deposit (none if the order comes on the last day), and a bank that deposits one day after
the end is enforced against for the whole deposit (n.º 10). Counting the five days from the order
(`bankDepositEndFromOrder`) leaves it the full term. The article does not say which is meant. -/
theorem deposit_can_fall_due_with_the_reduction_order (received : Nat) :
    (∀ k, k ≤ 5 → bankDepositEndLiteral received - (received + k) = 5 - k) ∧
    bankDepositEndLiteral received - (releaseOrderEnd received) = 0 ∧
    (∀ order, bankDepositEndFromOrder order - order = 5) ∧
    (∀ value costs, bankEnforcedFor (bankDepositEndLiteral received) (releaseOrderEnd received + 1)
      (some (releaseOrderEnd received + 1)) value costs = value + costs) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro k hk; unfold bankDepositEndLiteral releaseOrderEnd; omega
  · unfold bankDepositEndLiteral; omega
  · intro o; unfold bankDepositEndFromOrder; omega
  · intro v c; simp [bankEnforcedFor, bankDepositEndLiteral]

/-! ## Art. 224: seizure of credits -/

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 (vigor 2015-01-01). Amount of the debtor's credits placed at
the order of the enforcement body: all of them, up to the debt and its additions. -/
def creditSeized (credits debt additions : Nat) : Nat := min credits (debt + additions)

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 b) e c) (vigor 2015-01-01). Last day for the third-party
debtor who acknowledges the obligation to deposit the credit. With no payment term, 30 days from the
seizure. If he has a payment term ending on `maturity`, it is awaited and b) is applied afterwards; here
the 30 days are then counted from the maturity. -/
def creditDepositEnd (seized : Nat) (maturity : Option Nat) : Nat :=
  match maturity with
  | none => seized + 30
  | some v => max seized v + 30

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 b) e c) (vigor 2015-01-01). Literal alternative: c) returns to
b), whose 30 days run "a contar da penhora", so payment is due at maturity unless those 30 days are still
running. -/
def creditDepositEndLiteral (seized : Nat) (maturity : Option Nat) : Nat :=
  match maturity with
  | none => seized + 30
  | some v => max v (seized + 30)

/-- For a credit that matures after the seizure the literal reading is always the stricter one, by the
smaller of 30 days and the time from the seizure to the maturity. -/
theorem credit_readings_gap (p v : Nat) (h : p ≤ v) :
    creditDepositEnd p (some v) - creditDepositEndLiteral p (some v) = min 30 (v - p) ∧
      creditDepositEndLiteral p (some v) ≤ creditDepositEnd p (some v) := by
  simp only [creditDepositEnd, creditDepositEndLiteral]; omega

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 b) e d) (vigor 2015-01-01). Amount for which the third-party
debtor is enforced against in the same case if he does not deposit in time. Having paid the creditor
directly does not release him (`_paidCreditorDirectly` has no effect). -/
def thirdPartyEnforcedFor (seized today : Nat) (maturity deposited : Option Nat) (amount : Nat)
    (_paidCreditorDirectly : Bool) : Nat :=
  let deadline := creditDepositEnd seized maturity
  let late := match deposited with
    | none => decide (deadline < today)
    | some d => decide (deadline < d)
  if late then amount else 0

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 f) (vigor 2015-01-01). Future credits that may be seized: if
there is no credit or it does not cover the debt and its additions, the part still uncovered; otherwise
nothing. -/
def futureCreditsSeizable (credits debt additions : Nat) : Nat := debt + additions - credits

/-- Source: DL 433/1999 [anexo] art. 224 n.º 1 f) (vigor 2015-01-01). The notification for future credits is
valid for at most one year from its date or last renewal. -/
def futureCreditsNotificationValid (madeOrRenewed today : Date) : Bool :=
  decide (toDays today ≤ toDays (addMonths madeOrRenewed 12))

inductive CreditNotificationForm | electronic | asPersonalCitation
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 224 n.ºs 1 e 2 (vigor 2015-01-01). Form of the notification: preferably
electronic; if that is not possible, with the formalities and regime of personal citation. -/
def creditNotificationForm (electronicPossible : Bool) : CreditNotificationForm :=
  if electronicPossible then .electronic else .asPersonalCitation

/-- Source: DL 433/1999 [anexo] art. 224 n.º 3 (vigor 2015-01-01). When the seized credit is disputed the
Fazenda Pública may bring a declaratory action; the enforcement is suspended meanwhile if the debtor has
no other seizable assets. -/
def suspendedForDisputedCredit (creditDisputed actionBrought otherSeizableAssets : Bool) : Bool :=
  creditDisputed && actionBrought && !otherSeizableAssets

/-! ## Art. 227: wages and professional fees. Amounts suffixed `Q` are in quarter-cents. -/

/-- Source: DL 433/1999 [anexo] art. 227 n.º 1 (vigor 2022-06-28). Deduction the payer of wages must make
and deposit: the credit seized, within the seizable part of what it owes. -/
def wageDeduction (seizablePart creditOutstanding : Nat) : Nat := min seizablePart creditOutstanding

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 b) (vigor 2022-06-28). Net part of the fees in quarter-cents:
0,75 of the total paid or made available, excluding VAT. -/
def netFeesQ (gross : Nat) : Nat := 3 * gross

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 a), b) e c) (vigor 2022-06-28). Monthly exempt amount in
quarter-cents: two thirds of the net part, at most three minimum wages and, if the debtor has no other
income, at least one; never more than the whole amount paid (a floor cannot protect money that is not
there). -/
def exemptFeesQ (smn gross : Nat) (hasOtherIncome : Bool) : Nat :=
  let capped := min (2 * netFeesQ gross / 3) (4 * (3 * smn))
  -- the floor cannot protect more than the debtor is actually paid
  min (4 * gross) (if hasOtherIncome then capped else max capped (4 * smn))

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 d) (vigor 2022-06-28). The limits are worked out once a month
over everything the same payer owes: the exemption is that of the month's total. -/
def exemptMonthQ (smn : Nat) (paymentsInMonth : List Nat) (hasOtherIncome : Bool) : Nat :=
  exemptFeesQ smn paymentsInMonth.sum hasOtherIncome

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 a) e h) (vigor 2022-06-28). Exemption that actually applies:
none if in that month the debtor receives a wage, salary, pension, other social benefit, insurance,
accident compensation, life annuity or any payment that secures his subsistence (`subsistenceIncome`,
in cents). -/
def applicableExemptionQ (smn gross subsistenceIncome : Nat) (hasOtherIncome : Bool) : Nat :=
  if 0 < subsistenceIncome then 0 else exemptFeesQ smn gross hasOtherIncome

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 a) a c) (vigor 2022-06-28). Seizable fees in quarter-cents,
first reading: what is left of the *net part* after the exemption. The quarter taken off by the 0,75
coefficient is not reached. -/
def seizableOfNetQ (smn gross : Nat) (hasOtherIncome : Bool) : Nat :=
  netFeesQ gross - exemptFeesQ smn gross hasOtherIncome

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 a) a c) (vigor 2022-06-28). Seizable fees in quarter-cents,
second reading: whatever the number does not declare exempt, out of the *total* to be paid. -/
def seizableOfTotalQ (smn gross : Nat) (hasOtherIncome : Bool) : Nat :=
  4 * gross - exemptFeesQ smn gross hasOtherIncome

/-- The exemption of two thirds of the net part is exactly half the gross fee. While neither limit binds,
the first reading seizes a quarter of the fee and the second half of it. -/
theorem seizure_readings_gap (smn g : Nat) (o : Bool) (h1 : 2 * smn ≤ g) (h2 : g ≤ 6 * smn) :
    exemptFeesQ smn g o = 2 * g ∧ seizableOfNetQ smn g o = g ∧ seizableOfTotalQ smn g o = 2 * g := by
  have h : exemptFeesQ smn g o = 2 * g := by
    cases o <;> simp [exemptFeesQ, netFeesQ] <;> omega
  refine ⟨h, ?_, ?_⟩
  · unfold seizableOfNetQ netFeesQ; omega
  · unfold seizableOfTotalQ; omega

/-- Why alínea d) matters: limits applied payment by payment would never protect less than the monthly
total does. -/
theorem split_payments_exempt_at_least_as_much (smn a b : Nat) (o : Bool) :
    exemptMonthQ smn [a, b] o ≤ exemptFeesQ smn a o + exemptFeesQ smn b o := by
  cases o <;> simp [exemptMonthQ, exemptFeesQ, netFeesQ] <;> omega

/-- The limits are worked out by "a entidade que os deva pagar". With two payers who each owe at least six
minimum wages, each grants three, so six are protected where a single payer would protect three. -/
theorem two_payers_double_cap (smn a b : Nat) (o : Bool) (ha : 6 * smn ≤ a) (hb : 6 * smn ≤ b) :
    exemptFeesQ smn a o + exemptFeesQ smn b o = 4 * (6 * smn) ∧
      exemptMonthQ smn [a, b] o = 4 * (3 * smn) := by
  cases o <;> simp [exemptMonthQ, exemptFeesQ, netFeesQ] <;> omega

/-- **Finding (reading-dependent).** Read literally, alínea h) removes the whole exemption as soon as the
debtor receives *any* wage, pension or similar income in the month. A wage of `w` cents that is below both
half the fee and three minimum wages is worth less than the exemption it destroys, even if the wage itself
is kept whole. Readings: (i) "não aufiram" covers any amount (modelled here); (ii) the closing words "que
assegurem a sua subsistência" qualify the whole list, so a small wage does not trigger h): then the cliff
moves to the wage that secures subsistence and does not disappear. Fees are not themselves protected by
the general rule of CPC art. 738 n.º 1 (whose n.º 8 f) repeats the same exclusion for fees). -/
theorem small_wage_costs_more_than_it_brings (smn g w : Nat) (o : Bool) (hw : 0 < w) (h1 : 2 * w < g)
    (h2 : w < 3 * smn) :
    applicableExemptionQ smn g w o = 0 ∧
      4 * w + applicableExemptionQ smn g w o < applicableExemptionQ smn g 0 o := by
  cases o <;> simp [applicableExemptionQ, hw, exemptFeesQ, netFeesQ] <;> omega

/-- What the payer reports before paying the debtor. Amounts in quarter-cents. -/
structure PayerReport where
  total : Nat
  exempt : Nat
  toSeize : Nat

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 e) (vigor 2022-06-28). The payer may pay the debtor only after
reporting the total, the exempt amount and the amount to seize. -/
def mayPayDebtor (reportedOn : Option Nat) (payDay : Nat) : Bool :=
  match reportedOn with | none => false | some r => decide (r ≤ payDay)

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 f) (vigor 2022-06-28). The enforcement body's confirmation sent
on day `sent` is in time: no later than the second working day after the report. `workday` marks working
days; the condition is that fewer than two of them lie strictly between the two dates. -/
def confirmationInTime (workday : Nat → Bool) (reported sent : Nat) : Bool :=
  decide ((List.range (sent - reported - 1)).countP (fun i => workday (reported + 1 + i)) < 2)

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 e), f) e g) (vigor 2022-06-28). Amount to seize: the one the
enforcement body confirms or sets or, if it sends nothing, the one the payer calculated. -/
def amountToSeize (r : PayerReport) (confirmed : Option Nat) : Nat := confirmed.getD r.toSeize

/-- Source: DL 433/1999 [anexo] art. 227 n.º 2 f) e g) (vigor 2022-06-28). What the payer then pays the
debtor. -/
def paidToDebtor (r : PayerReport) (confirmed : Option Nat) : Nat := r.total - amountToSeize r confirmed

/-- Source: DL 433/1999 [anexo] art. 227 n.º 3 (vigor 2022-06-28). Amount for which a payer that fails to
comply is enforced against, as unfaithful depositary: what should have been seized and delivered and was
not. -/
def payerEnforcedFor (shouldHaveDelivered delivered : Nat) : Nat := shouldHaveDelivered - delivered

end Law.Acts.DL_433_1999.P003
