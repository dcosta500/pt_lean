import Law.Common
import Law.Prazos.Counting

/-!
# DL 201/2003 — registo informático de execuções and lista pública de execuções (batch 007)

Source: `DL 201/2003 [corpo]` in `data/dre.sqlite3`.

## Articles formalized
* art. 4 (vigor 2009-03-31): who records the data, 2-working-day deadline of n.º 2.
* art. 8 (vigor 2009-03-31): forms of consultation, certificate content, 3-working-day / 24-hour
  deadlines, fee of ¼ UC doubled on urgency (n.ºs 5, 7).
* art. 9 (vigor 2008-11-21): who has direct access; search log kept for at least one year.
* art. 11 (vigor 2009-03-31): court-authorised consultation: when it applies, mandatory contents
  of the request, refusal by the secretaria, reclamação, 10-day decision, no appeal.
* art. 13 (vigor 2009-03-31): retention up to 10 years after the execution is extinguished.
* art. 16 (vigor 1900-01-01): transitional regime for actions entered before 2003-09-15
  (entry into force taken from art. 17, read from the DB).
* art. 16-B (vigor 2008-11-21): contents of the public list, 2-working-day decision on
  rectification, automatic withdrawal on silence, impugnação, exclusion on payment.
* art. 16-C (vigor 2008-11-21): withdrawal of entries for executions ended more than 5 years ago;
  optional suspension for over-indebted debtors complying with a plan.

## Modelling choices
* Art. 16-C n.º 1 («há mais de cinco anos») and art. 13 («até 10 anos») are read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): the entry leaves the public list from the day after the one
  on which the five years end, and the data are kept up to the day the ten years end.
* Working-day periods are counted as a number of elapsed working days (`Nat`); the holiday
  calendar is outside the text. The 24-hour period of art. 8 n.º 4 is counted in hours.
* Money: the fee is expressed in milli-UC (exact); the UC is a parameter, and `feeCents` rounds
  down to the cent (rounding is not regulated by the text).
* Judgments ("fundamento razoável", "sempre que possível") are `Bool` inputs.

## Findings
* `fee_readings_differ_iff_urgent`: art. 8 n.º 7 doubles «a quantia referida no número anterior»,
  but the previous number, n.º 6, is «(Revogado.)». Only the reference to a revoked number is
  claimed; arts. 10 n.º 4 and 11 n.º 3 have it too («a quantia referida nos n.os 6 e 7 do artigo
  8.º»). That urgency no longer doubles the fee, or that there is no fee to prove under arts. 10 and
  11, is not claimed: the only fee of the article is the ¼ UC of n.º 5, so the urgent one is ½ UC
  (`FeeReading.purposive`).

## Notes (not findings)
* art. 4 n.º 2 is truncated in the DB («após a sua»): the 2-working-day period is encoded, its
  trigger is left as an input (`elapsed working days since the trigger`).
* art. 8: urgent *processing* (n.º 4) requires that a reasonable ground be alleged, whereas the
  doubled fee (n.º 7) depends only on urgency being requested
  (`double_fee_without_priority`). Plausibly intended (the request decides the fee), noted only.
* art. 16-B n.º 5 speaks of «o prazo previsto no n.º 4»; the period is in n.º 3 (n.º 4 itself
  refers back to it). Harmless slip.
* art. 13 (10 years in the register) and art. 16-C n.º 1 (5 years in the public list) are
  consistent: the public-list entry always goes first (`list_removed_before_register`).

## Left out
* The portarias referred to (access terms, notification, list website), and art. 16-B n.º 10's
  cross-application of arts. 14 and 15 (outside the batch).
-/

namespace Law.Acts.DL_201_2003.P007

open Law

/-! ### Art. 4 -/

/-- Who may enter data in the registo informático de execuções. -/
inductive Actor where
  | agenteExecucao
  | secretaria
  | other
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 4 n.º 1 (vigor 2009-03-31). The data are entered and updated by the agente de execução. -/
def mayRecord : Actor → Bool
  | .agenteExecucao => true
  | _ => false

/-- Source: DL 201/2003 [corpo] art. 4 n.º 2 (vigor 2009-03-31). Data of art. 2 n.ºs 1–2 entered within two working days (trigger truncated in the DB text). -/
def recordingOnTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 2

/-! ### Art. 8 -/

/-- Source: DL 201/2003 [corpo] art. 8 n.º 1 (vigor 2009-03-31). The two forms of consultation. -/
inductive AccessForm where
  | certificate   -- a) passed by the court secretaria
  | direct        -- b)
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 8 n.º 2 (vigor 2009-03-31). The certificate must transcribe all data held on the data subject. -/
def certificateComplete (dataHeld transcribed : List String) : Bool :=
  dataHeld.all (fun x => transcribed.contains x)

/-- Deadline for issuing the certificate. -/
inductive Deadline where
  | workingDays (n : Nat)
  | hours (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 8 n.ºs 3-4 (vigor 2009-03-31). 3 working days from the request; 24 hours with priority if urgency is requested on an alleged reasonable ground. -/
def certificateDeadline (urgencyRequested reasonableGround : Bool) : Deadline :=
  if urgencyRequested && reasonableGround then .hours 24 else .workingDays 3

/-- Reading of the cross-reference «número anterior» in art. 8 n.º 7. -/
inductive FeeReading where
  | literal     -- n.º 6, which is revoked: nothing to double
  | purposive   -- n.º 5, the ¼ UC fee
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 8 n.ºs 5, 7 (vigor 2009-03-31). Certificate fee in milli-UC: ¼ UC, doubled when urgency is requested (n.º 7 under the chosen reading of its cross-reference). -/
def feeMilliUC (r : FeeReading) (urgencyRequested : Bool) : Nat :=
  match r, urgencyRequested with
  | .purposive, true => 2 * 250
  | _, _ => 250

/-- Source: DL 201/2003 [corpo] art. 8 n.º 5 (vigor 2009-03-31). Fee in cents for a given UC (rounded down; the whole amount goes to the IGFEJ). -/
def feeCents (uc : Nat) (r : FeeReading) (urgencyRequested : Bool) : Nat :=
  uc * feeMilliUC r urgencyRequested / 1000

/-- Finding (reference to a revoked number only): the reference to the letter and the one to n.º 5
differ exactly on urgent requests. That these pay no double fee is not claimed: the only fee of the
article is that of n.º 5. -/
theorem fee_readings_differ_iff_urgent (u : Bool) :
    feeMilliUC .literal u ≠ feeMilliUC .purposive u ↔ u = true := by
  cases u <;> decide

/-- Note: the fee doubles on a request for urgency even when no reasonable ground is alleged,
in which case the ordinary 3-working-day deadline applies. -/
theorem double_fee_without_priority :
    feeMilliUC .purposive true = 2 * feeMilliUC .purposive false ∧
    certificateDeadline true false = .workingDays 3 := by decide

/-! ### Art. 9 -/

/-- Persons relevant to direct access. -/
inductive Person where
  | magistradoJudicial
  | magistradoMP
  | mandatarioJudicial   -- person able to exercise mandato judicial
  | agenteExecucao
  | titular
  | thirdParty
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 9 n.º 1 (vigor 2008-11-21). Who has direct access to the register (terms by portaria). -/
def hasDirectAccess : Person → Bool
  | .magistradoJudicial | .magistradoMP | .mandatarioJudicial | .agenteExecucao => true
  | _ => false

/-- Source: DL 201/2003 [corpo] art. 9 n.º 2 (vigor 2008-11-21). Searches and search attempts are logged for never less than one year. -/
def searchLogRetentionOk (retentionMonths : Nat) : Bool := 12 ≤ retentionMonths

/-! ### Art. 11 -/

/-- Source: DL 201/2003 [corpo] art. 11 n.º 1 (vigor 2009-03-31). Court authorisation is needed for a consultation under art. 6 n.º 1 e) without the data subject's authorisation. -/
def needsCourtAuthorisation (underArt6_1e titularAuthorised : Bool) : Bool :=
  underArt6_1e && !titularAuthorised

/-- Contents of the request of art. 11. -/
structure Request where
  courtDesignated : Bool
  requesterName : Bool
  requesterResidence : Bool
  requesterOtherIdOrImpossible : Bool  -- filiação, BI, NIF "sempre que possível"
  titularIdentified : Bool
  groundsStated : Bool
  paymentProof : Bool                  -- or stamp of equal value
  deriving Repr

/-- Source: DL 201/2003 [corpo] art. 11 n.ºs 2-4 (vigor 2009-03-31). The secretaria receives the request only if all requirements of n.ºs 2–3 are met; otherwise it refuses in writing. -/
def requestReceivable (q : Request) : Bool :=
  q.courtDesignated && q.requesterName && q.requesterResidence &&
  q.requesterOtherIdOrImpossible && q.titularIdentified && q.groundsStated && q.paymentProof

/-- Decisions in the procedure of art. 11. -/
inductive Decision11 where
  | refusalOfReceipt          -- secretaria, n.º 4
  | confirmationOfRefusal     -- judge on reclamação, n.º 5
  | authoriseOrRefuse         -- judge, n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 11 n.ºs 5, 7 (vigor 2009-03-31). Challenge available against each decision: reclamação to the judge from the refusal of receipt; no appeal from the judge's decisions. -/
def challengeAvailable : Decision11 → Bool
  | .refusalOfReceipt => true
  | .confirmationOfRefusal => false
  | .authoriseOrRefuse => false

/-- Source: DL 201/2003 [corpo] art. 11 n.º 6 (vigor 2009-03-31). The judge rules within 10 days of receipt. -/
def judgeOnTime (daysSinceReceipt : Nat) : Bool := daysSinceReceipt ≤ 10

/-! ### Art. 13 -/

/-- Source: DL 201/2003 [corpo] art. 13 (vigor 2009-03-31). Data kept in the register up to 10 years after extinction of the execution, unless eliminated earlier under art. 5. -/
def keptInRegister (extinguished today : Date) (eliminatedUnderArt5 : Bool) : Bool :=
  !eliminatedUnderArt5 && decide (today ≤ Law.Prazos.addMonths extinguished 120)

/-- Extinguished on 10 January 2016: still kept on 10 January 2026, not the next day. -/
example : [10, 11].map (fun d => keptInRegister ⟨2016, 1, 10⟩ ⟨2026, 1, d⟩ false) =
    [true, false] := by
  decide

/-! ### Art. 16 -/

/-- Source: DL 201/2003 [corpo] art. 17 (vigor 1900-01-01). Entry into force: 15 September 2003. -/
def entryIntoForce : Date := ⟨2003, 9, 15⟩

/-- Source: DL 201/2003 [corpo] art. 16 (vigor 1900-01-01). For actions entered before 15 September 2003: data already computerised are recorded at once; the rest by one year from entry into force. -/
def transitionalDeadline (actionEntry : Date) (alreadyComputerised : Bool) : Option Date :=
  if actionEntry < ⟨2003, 9, 15⟩ then
    if alreadyComputerised then some entryIntoForce
    else some ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩
  else none

theorem transitional_last_day :
    transitionalDeadline ⟨2003, 1, 1⟩ false = some ⟨2004, 9, 15⟩ := by decide

/-! ### Art. 16-B -/

/-- Source: DL 201/2003 [corpo] art. 16-B n.º 1 (vigor 2008-11-21). Data shown for each execution in the public list. -/
structure ListEntry where
  name : String
  idNumber : String          -- NIF or, alternatively, civil id / passport / driving licence
  amountDue : Int
  extinctionFact : String
  deriving Repr

/-- Status of an entry in the public list. -/
inductive ListStatus where
  | shown
  | withdrawnPendingDecision
  | excluded
  deriving DecidableEq, Repr

/-- Source: DL 201/2003 [corpo] art. 16-B n.ºs 3-4, 9 (vigor 2008-11-21). Status of a requester's entry: excluded on payment; withdrawn automatically while a rectification request is undecided after two working days. -/
def listStatus (debtPaid requestPending : Bool) (workingDaysSinceRequest : Nat) : ListStatus :=
  if debtPaid then .excluded
  else if requestPending && 2 < workingDaysSinceRequest then .withdrawnPendingDecision
  else .shown

/-- Source: DL 201/2003 [corpo] art. 16-B n.º 5 (vigor 2008-11-21). Failure to decide in time must be reported to the CSM and the Conselho dos Oficiais de Justiça. -/
def mustReportDelay (requestPending : Bool) (workingDaysSinceRequest : Nat) : Bool :=
  requestPending && 2 < workingDaysSinceRequest

/-- Source: DL 201/2003 [corpo] art. 16-B n.ºs 6, 8 (vigor 2008-11-21). After a rectification, on request, the incorrect data are replaced by an express acknowledgment of the error; secretaria decisions may be challenged before the judge. -/
def replacedByAcknowledgment (rectified requested : Bool) : Bool := rectified && requested

/-- The automatic withdrawal and the reporting duty start at the same moment. -/
theorem withdrawal_iff_report (pend : Bool) (n : Nat) :
    listStatus false pend n = .withdrawnPendingDecision ↔ mustReportDelay pend n = true := by
  unfold listStatus mustReportDelay
  cases pend <;> by_cases h : 2 < n <;> simp [h]

/-! ### Art. 16-C -/

/-- Source: DL 201/2003 [corpo] art. 16-C n.ºs 1-2 (vigor 2008-11-21). An entry stays in the public list unless the execution ended more than five years ago, or it is suspended for a debtor complying with a recognised debt plan (where the portaria allows). -/
def shownInPublicList (ended today : Date) (suspendedForPlan : Bool) : Bool :=
  !decide (Law.Prazos.addMonths ended 60 < today) && !suspendedForPlan

/-- Ended on 10 January 2021: still listed on 10 January 2026, not the next day. -/
example : [10, 11].map (fun d => shownInPublicList ⟨2021, 1, 10⟩ ⟨2026, 1, d⟩ false) =
    [true, false] := by
  decide

/-- Arts. 13 and 16-C: whenever an entry is still in the public list (no suspension), the
underlying data are still within the register's retention period, unless eliminated under art. 5. -/
theorem list_removed_before_register (ended today : Date) :
    shownInPublicList ended today false = true → keptInRegister ended today false = true := by
  intro h
  have h5 : today.key ≤ (Law.Prazos.addMonths ended 60).key := by
    simp [shownInPublicList] at h
    exact Nat.le_of_not_lt h
  have hd : ∀ y m, Date.daysInMonth y m ≤ 31 := fun y m => by
    unfold Date.daysInMonth
    split
    case h_1 => split <;> omega
    all_goals omega
  have h10 : (Law.Prazos.addMonths ended 60).key ≤ (Law.Prazos.addMonths ended 120).key := by
    simp only [Law.Prazos.addMonths, Date.key]
    have := hd (ended.y + (ended.m - 1 + 60) / 12) ((ended.m - 1 + 60) % 12 + 1)
    omega
  simp only [keptInRegister, Bool.not_false, Bool.true_and, decide_eq_true_eq]
  exact Nat.le_trans h5 h10

end Law.Acts.DL_201_2003.P007
