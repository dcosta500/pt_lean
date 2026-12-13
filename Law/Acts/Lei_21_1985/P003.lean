import Law.Common
import Law.Justica.Magistrados

/-!
# Lei n.º 21/85 (Estatuto dos Magistrados Judiciais), batch 003

## Formalized (ctx `decreto`)
arts. 162-B, 168, 171, 188-A.

## Modelling choices and readings
* Dates are day numbers (`Nat`, e.g. `Law.Date.toDays`); periods are counts of days. The counting rules of art. 138.º
  CPC (art. 171 n.º 1: first day excluded, holidays, judicial vacations) and the conversion of "dias úteis" (art. 168)
  into calendar dates are not modelled: art. 168 periods are counts of dias úteis and art. 171 periods counts of days
  from the start day, so the last day is `start + prazo`.
* Art. 162-B: "preferencialmente" is a preference (`preferredSecretary`), not an eligibility condition. "mais de 15
  anos de serviço" is read as strictly more than 180 months. The pay of n.º 4 is that of "secretário de tribunal
  superior", which is an input (`Cents`); otherwise the statute is silent (`none`).
* Art. 168 n.º 3-4: urgency requires both that the means protects direitos, liberdades e garantias and that they could
  not otherwise be secured in time (two Bool inputs). "Reduzidos a metade" is floor division (all values here are even
  or the result is a count of dias úteis, so the statute's numbers 30, 90 and 30 give 15, 45 and 15 exactly). The
  extension of n.º 2 is only possible in exceptional circumstances (Bool input) and is capped at 30 dias úteis (halved
  when urgent). n.º 5 is given as the silence test (elapsed dias úteis exceed the period); n.º 6 as the duty of the CSM
  to decide when the tutela means were not used or not admitted (`some true`); when they were used and admitted the
  statute says nothing about the duty (`none`).
* Art. 171 n.º 2-4: the start of the period is `Option Nat`; `none` means the statute fixes no start (no notification
  yet, or an act that had to be published, which n.º 4 does not cover). n.º 4 is read as "the first of the facts that
  occurs" among those that did occur. n.º 3 (impugnation allowed when execution begins without notification) is given as
  a predicate. n.º 5: the suspension begins when the administrative means is used and the time already run is kept; the
  period resumes at the first of the notification of the decision and the end of the legal period for deciding (an
  input). If the administrative means is used after the period has expired the statute does not revive it (`none`):
  this is a reading. n.º 6 is the permission to sue and ask for providências cautelares while suspended.
* Art. 188-A: the ordinary cap of art. 3.º Lei 102/88 and the monthly pay plus representation allowance of the
  President of the Republic are inputs. The 90 % limit is compared exactly, without rounding (`Law.scaled`, milli-percent).

## Findings
None.

## Left out
Art. 162-B n.º 1 as an organisational duty is only the predicate `hasSecretary`; art. 168 n.º 5 and 6 do not
specify which means of tutela exist; art. 171 n.º 1 counting under art. 138.º CPC.
-/

namespace Law.Acts.Lei_21_1985.P003

open Law.Justica.Magistrados (Classif)

/-! ## Art. 162.º-B — Secretários de inspeção -/

/-- Source: Lei 21/1985 [decreto] art. 162-B n.º 1 (vigor 1900-01-01). Each inspetor judicial is assisted by one secretário
de inspeção (`n` = number of secretaries assisting the inspector). -/
def hasSecretary (n : Nat) : Bool := n == 1

/-- Duration of the commission of service of a secretário de inspeção, in months. -/
def commissionMonths : Nat := 36

/-- Source: Lei 21/1985 [decreto] art. 162-B n.º 2 (vigor 1900-01-01). The nomination is valid only if made by the CSM on the
proposal of the inspetor; the commission lasts three years, so it ends `start + 36` months. -/
def validNomination (byCSM proposedByInspector : Bool) : Bool := byCSM && proposedByInspector

/-- Source: Lei 21/1985 [decreto] art. 162-B n.º 2 (vigor 1900-01-01). End of the commission of service (in months) of a
secretário de inspeção who starts at month `start`. -/
def commissionEnd (start : Nat) : Nat := start + commissionMonths

/-- Source: Lei 21/1985 [decreto] art. 162-B n.º 3 (vigor 1900-01-01). The secretary should preferably be an oficial de
justiça with more than 15 years of service (180 months) and notação Muito Bom. -/
def preferredSecretary (oficialDeJustica : Bool) (serviceMonths : Nat) (rating : Classif) : Bool :=
  oficialDeJustica && decide (180 < serviceMonths) && decide (rating = Classif.muitoBom)

/-- Source: Lei 21/1985 [decreto] art. 162-B n.º 4 (vigor 1900-01-01). A secretário de inspeção who is a secretário judicial
rated Muito bom earns the pay of a secretário de tribunal superior (`superiorPay`); otherwise the article sets no pay. -/
def secretaryPay (secretarioJudicial : Bool) (rating : Classif) (superiorPay : Cents) : Option Cents :=
  if secretarioJudicial && decide (rating = Classif.muitoBom) then some superiorPay else none

/-- Total days of a commission never differ from 36 months. -/
theorem commission_is_three_years (s : Nat) : commissionEnd s - s = 36 := by
  unfold commissionEnd commissionMonths; omega

/-- A secretary with only 15 years (180 months) of service is not preferred: "mais de 15 anos" is strict. -/
theorem fifteen_years_not_enough (j : Bool) : preferredSecretary j 180 .muitoBom = false := by
  simp [preferredSecretary]

/-- Pay of n.º 4 requires Muito bom: any other rating gives no pay. -/
theorem pay_requires_muito_bom (j : Bool) (r : Classif) (p : Cents) (h : r ≠ .muitoBom) :
    secretaryPay j r p = none := by
  simp [secretaryPay, h]

/-! ## Art. 168.º — Prazo (meios impugnatórios administrativos) -/

/-- Reduction to one half when the means is urgent (art. 168 n.º 4). -/
def urgentHalf (urgent : Bool) (n : Nat) : Nat := if urgent then n / 2 else n

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 3 (vigor 2020-01-01). A means of administrative impugnation is urgent when it
protects direitos, liberdades e garantias that could not otherwise be secured in time. -/
def isUrgent (protectsDLG otherwiseInTime : Bool) : Bool := protectsDLG && !otherwiseInTime

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 1 e 4 (vigor 2020-01-01). Period (dias úteis) to bring a facultative or
necessary administrative means, also against an unlawful omission: 30, halved when urgent. -/
def impugnationPeriod (urgent : Bool) : Nat := urgentHalf urgent 30

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 2 e 4 (vigor 2020-01-01). Period (dias úteis) for the decision: 90, extendable
in exceptional circumstances by `ext` dias úteis up to 30; all halved when urgent. -/
def decisionPeriod (urgent exceptional : Bool) (ext : Nat) : Nat :=
  urgentHalf urgent (90 + if exceptional then min ext 30 else 0)

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 4 (vigor 2020-01-01). For urgent means the secretaria must act on the very day
(`some 0` days of delay) and ahead of anything else; otherwise the article fixes no such duty. -/
def secretariaMaxDelay (urgent : Bool) : Option Nat := if urgent then some 0 else none

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 5 (vigor 2020-01-01). Silence: no final decision within the legal period
(`elapsed` dias úteis since the claim, `period` the decision period) gives the interested party access to administrative and
judicial tutela. -/
def silenceGivesTutela (decided : Bool) (elapsed period : Nat) : Bool := !decided && decide (period < elapsed)

/-- Source: Lei 21/1985 [decreto] art. 168 n.º 6 (vigor 2020-01-01). If the tutela means were not used or not admitted, the
CSM is not relieved of deciding (`some true`; the decision may be challenged in court); if they were used and admitted the
article says nothing (`none`). -/
def csmMustStillDecide (tutelaUsed tutelaAdmitted : Bool) : Option Bool :=
  if tutelaUsed && tutelaAdmitted then none else some true

/-- An urgent means halves each period: impugnation 15, decision at most 60 dias úteis. -/
theorem urgent_periods :
    impugnationPeriod true = 15 ∧ impugnationPeriod false = 30 ∧
    decisionPeriod true true 30 = 60 ∧ decisionPeriod false true 30 = 120 := by decide

/-- The decision period never exceeds 120 dias úteis (90 + 30), whatever extension is asked. -/
theorem decision_period_max (u e : Bool) (x : Nat) : decisionPeriod u e x ≤ 120 := by
  unfold decisionPeriod urgentHalf
  cases u <;> cases e <;> simp <;> omega

/-- Without exceptional circumstances the extension is ignored. -/
theorem no_extension_without_exception (u : Bool) (x : Nat) :
    decisionPeriod u false x = urgentHalf u 90 := by
  simp [decisionPeriod]

/-- Urgent periods are never longer than the ordinary ones. -/
theorem urgent_not_longer (e : Bool) (x : Nat) :
    decisionPeriod true e x ≤ decisionPeriod false e x := by
  unfold decisionPeriod urgentHalf
  cases e <;> simp <;> omega

/-! ## Art. 171.º — Prazo de propositura da ação -/

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 1 (vigor 2020-01-01). Period (days) to bring the administrative action: 30
if the party serves on the mainland or the autonomous regions, 45 if abroad. -/
def actionPeriod (servesAbroad : Bool) : Nat := if servesAbroad then 45 else 30

/-- Who is challenging: the addressee who must be notified, or any other interested party (n.º 4), whose act may or may not
have been subject to compulsory publication. -/
inductive Challenger
  | addressee
  | otherInterested (actHadToBePublished : Bool)
  deriving DecidableEq, Repr

/-- First of two optional day numbers that occurred. -/
def firstOf : Option Nat → Option Nat → Option Nat
  | none, b => b
  | a, none => a
  | some a, some b => some (min a b)

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 2 e 4 (vigor 2020-01-01). Day on which the period to impugn starts. The
addressee: only from the notification, even if the act was published (n.º 2). Other interested parties, for acts that did not
have to be published: the first of notification, publication and knowledge of the act or of its execution (n.º 4). For other
interested parties and acts that had to be published the article gives no start (`none`). -/
def periodStart (c : Challenger) (notification publication knowledge : Option Nat) : Option Nat :=
  match c with
  | .addressee => notification
  | .otherInterested false => firstOf (firstOf notification publication) knowledge
  | .otherInterested true => none

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 1 (vigor 2020-01-01). Last day to bring the action, `start + period` (counting
rules of art. 138.º CPC not modelled). -/
def lastDay (start : Nat) (servesAbroad : Bool) : Nat := start + actionPeriod servesAbroad

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 3 (vigor 2020-01-01). An addressee may impugn even though not notified if the
execution of the act has been set in motion (the period of n.º 2 not having started). -/
def mayImpugnWithoutNotification (c : Challenger) (notified executionStarted : Bool) : Bool :=
  decide (c = .addressee) && !notified && executionStarted

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 5 (vigor 2020-01-01). Day on which the suspended period resumes: the first of the
notification of the decision and the end of the legal period for deciding (`legalExpiry`). -/
def resumeDay (decisionNotified : Option Nat) (legalExpiry : Nat) : Nat :=
  match decisionNotified with | some n => min n legalExpiry | none => legalExpiry

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 5 (vigor 2020-01-01). Last day to sue when an administrative means is used on
day `filed`: the time already run is kept and the period resumes on the first of the notification of the decision
(`decisionNotified`) and the end of the legal period for deciding (`legalExpiry`). `none` if the period had already ended on
`filed`, since the statute does not revive an expired period. -/
def lastDayWithSuspension (start : Nat) (servesAbroad : Bool) (filed : Nat)
    (decisionNotified : Option Nat) (legalExpiry : Nat) : Option Nat :=
  if filed ≤ lastDay start servesAbroad then
    some (resumeDay decisionNotified legalExpiry + (lastDay start servesAbroad - filed))
  else none

/-- Source: Lei 21/1985 [decreto] art. 171 n.º 6 (vigor 2020-01-01). While the administrative means is pending the party may
still sue and ask for providências cautelares. -/
def maySueWhilePending (administrativeMeansPending : Bool) : Bool := true || administrativeMeansPending

/-- Serving abroad gives 15 more days than serving in Portugal. -/
theorem abroad_fifteen_more (s : Nat) : lastDay s true = lastDay s false + 15 := by
  simp [lastDay, actionPeriod]

/-- For other interested parties (acts not obligatorily published) the period starts no later than any of the three facts. -/
theorem start_is_earliest (n p k : Option Nat) :
    (∀ d, n = some d → ∃ s, periodStart (.otherInterested false) n p k = some s ∧ s ≤ d) ∧
    (∀ d, p = some d → ∃ s, periodStart (.otherInterested false) n p k = some s ∧ s ≤ d) ∧
    (∀ d, k = some d → ∃ s, periodStart (.otherInterested false) n p k = some s ∧ s ≤ d) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro d h <;> subst h <;>
    first
    | (cases p <;> cases k <;> simp [periodStart, firstOf] <;> omega)
    | (cases n <;> cases k <;> simp [periodStart, firstOf] <;> omega)
    | (cases n <;> cases p <;> simp [periodStart, firstOf] <;> omega)

/-- The addressee's period does not start from publication or knowledge: without notification there is no start. -/
theorem addressee_needs_notification (p k : Option Nat) :
    periodStart .addressee none p k = none := rfl

/-- Suspension moves the last day by exactly the length of the suspension: the time left on `filed` is kept. -/
theorem suspension_keeps_remaining (start : Nat) (ab : Bool) (filed : Nat) (nt : Option Nat) (exp : Nat)
    (h : filed ≤ lastDay start ab) :
    lastDayWithSuspension start ab filed nt exp = some (resumeDay nt exp + (lastDay start ab - filed)) := by
  simp [lastDayWithSuspension, h]

/-- A suspended period always ends on or after the day it resumes. -/
theorem suspended_after_resume (start : Nat) (ab : Bool) (filed : Nat) (nt : Option Nat) (exp : Nat) (d : Nat)
    (h : lastDayWithSuspension start ab filed nt exp = some d) :
    resumeDay nt exp ≤ d := by
  unfold lastDayWithSuspension at h
  split at h
  · cases h; omega
  · cases h

/-- The period never resumes later than the end of the legal period for deciding. -/
theorem resume_not_after_expiry (nt : Option Nat) (exp : Nat) : resumeDay nt exp ≤ exp := by
  unfold resumeDay; cases nt <;> simp <;> omega

/-! ## Art. 188.º-A — Limite remuneratório -/

/-- Source: Lei 21/1985 [decreto] art. 188-A (vigor 1900-01-01). Gross pay allowed under the Estatuto: up to the ordinary
limit of art. 3.º Lei 102/88 (`ordinaryLimit`), or above it provided it does not exceed 90 % of the sum of the monthly pay and
the representation allowance of the President of the Republic (`presidentTotal`). Exact comparison, no rounding. -/
def remunerationAllowed (ordinaryLimit presidentTotal gross : Cents) : Bool :=
  decide (gross ≤ ordinaryLimit) || decide (gross * 100000 ≤ Law.scaled presidentTotal 90000)

/-- Allowed pay never exceeds the total of the President of the Republic when that total is not negative. -/
theorem allowed_below_president (L P g : Int) (hP : 0 ≤ P) (hL : L ≤ P)
    (h : remunerationAllowed L P g = true) : g ≤ P := by
  unfold remunerationAllowed Law.scaled at h
  simp at h
  rcases h with h | h
  · exact Int.le_trans h hL
  · have h2 : g * 100000 ≤ P * 90000 := h
    omega

/-- When the ordinary limit already reaches 90 % of the President's total, the article adds nothing. -/
theorem vacuous_if_limit_high (L P g : Int) (hL : P * 90000 ≤ L * 100000) :
    remunerationAllowed L P g = decide (g ≤ L) := by
  unfold remunerationAllowed Law.scaled
  by_cases h : g ≤ L
  · simp [h]
  · simp only [h, decide_false, Bool.false_or]
    have : ¬ g * 100000 ≤ P * 90000 := by omega
    simp [this]

end Law.Acts.Lei_21_1985.P003
