import Law.Common

/-!
# Portaria 1078/2000 (support for building new fishing vessels, MARE), part 7

## Articles formalized
[decreto] arts. 5 (special access conditions: 10-year-old counterpart vessel, 180-day project start window, 75 sea
days / 80 % of authorised days for vessels of 12 m or more, normal activity below 12 m, exemptions), 6 (projects not
eligible: investment under 15 000 €, CFP, fishmeal/oil, 400 GT or more), 7 (eligible expenses: investment costs plus
general expenses up to 12 %, cap of twice the annex II amount), 8 (non-eligible expenses, 15 % gear limit), 9 (insurance
indemnity deducted after total loss), 10 (final score AF, 50-point thresholds, regional groups, small-project formula),
11 (40 % grant with 15 % State / 35 % IFOP shares, PME reimbursable uplift, 0 % loan terms and their exceptional
extension), 12 (15-day reply deadline, withdrawal), 13 n.º 4 (90-day decision deadline, interrupted by requests),
14 (30-day contract deadline, 15-day excuse window, payment conditions), 15 (financial corrections), 16 (promoter
obligations with deadlines). Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`). Percentages of money are floored to the cent (the text
  does not say how to round). Day deadlines are calendar days on day numbers (`Nat`), the trigger day excluded; the
  text does not say working days. Year periods of art. 15 are counted in whole months (120 / 60).
* Lengths in centimetres, gross tonnage in hundredths of GT, scores of art. 10 as natural numbers (points); AF is kept
  multiplied by 10 to stay exact.
* 5 n.º 1 c): the 80 % alternative ("se for caso disso") is read per 12-month period, like the 75-day test, and only
  where a regime of authorised sea days applies (`authorisedDaysRegime`).
* 5 n.º 1 d) with n.º 2-3: activity is "normal" when the lota value reaches the average level of identical vessels of
  the same port, or when the DGPA accepted the justification for its absence or shortfall.
* 5 n.º 4 ("operacionalidade ... afectada por motivos graves de segurança", official report) waives c) and d) only;
  5 n.º 1 a)'s own safety exception (justified replacement) waives only the 10-year age rule.
* 8 b): «artes cujo custo exceda 15 %» is read literally as making the whole gear acquisition ineligible once it
  exceeds 15 % (`gearEligibleLiteral`); the alternative "only the excess" reading is `gearEligibleExcess`;
  `gear_readings_differ` and `gear_cliff` show the difference.
* 11 n.º 2: any split of the 40 % grant with State ≤ 15 % and IFOP ≤ 35 % is admissible (`validSplit`).
* 13 n.º 4: «interrompido» is read as a true interruption (the 90 days restart after the reply); the suspension
  reading is also given and compared (`interruption_ge_suspension`).
* 15 n.º 1: «diminuídos, na proporção do tempo decorrido» is read as deducting the not-yet-elapsed share of the earlier
  aid (10 years for construction aid, 5 years for modernisation aid), measured at deregistration.
* Art. 9 and 15 n.º 4: «apoiadas» in art. 9 is read as having received construction or modernisation
  aid, measured at the same date as 15 n.º 1. The only total loss modelled is the one by force
  majeure (`totalLossFM`).
* Judgement calls (CFP conformity, "equipamentos dispensáveis", force majeure, "motivos graves de segurança", the
  gestor's authorisations, DGPA acceptance) are `Bool` inputs.

## Notes (not findings)
* 10 n.º 3 a) is implied by 10 n.º 3 b): AF is a convex combination of the valences, so if each assessed valence
  reaches 50 the AF does too (`af_threshold_implied`). A redundancy, harmless.
* 10 n.º 5 waives AE for investments «inferior a» 50 000 €, while 11 n.º 4 gives the short loan to investments «igual
  ou inferior a» 50 000 €. Exactly 50 000 € needs AE but gets the short loan; different purposes, no conflict.
* 8 b) caps gear at 15 % of «custos previstos na alínea a) do n.º 1 do artigo 7.º», but 7 n.º 1 a) costs are net of
  the art. 8 exclusions, gear excess included: the base is circular. The base is taken as an input (`costBase`).
* 7 n.º 2 cites the amounts of «quadros n.os 1 e 2 do anexo II»; those amounts are a parameter (`annexIIAmount`).
* 15 n.º 4 applies the n.º 1 correction only to vessels that suffered total loss «e não caibam na
  previsão do artigo 9.º». This leaves the correction with cases of its own: art. 9 covers only the
  total loss «por motivo de força maior», so the correction applies to the other total losses.
  `correction15n1_always_zero` says only that the correction is zero when the loss is by force
  majeure or there is no total loss. That a vessel replaced voluntarily suffers no deduction
  (`voluntary_replacement_no_correction`) is an express choice of n.º 4.
* Art. 13 n.os 1-3 and 5 and art. 12 n.os 1-2 (competences, filing in triplicate) are organisational and are not
  encoded beyond the art. 12 n.º 3-4 and 13 n.º 4 deadlines; DGPA, IFADAP and IFAP names are kept as in the text.

## Findings
None.

## Left out
Annex II amounts, annex III scoring grids, annex IV PME definition (inputs); the n.º 6 of art. 10 quarterly budget
(an input); the IFAP revision criteria of art. 11 n.º 6; art. 16's non-quantified duties b), d), e), f), h), n) are
`Bool` inputs. The amount of the 15 n.º 1 correction after a total loss that is not by force
majeure: `correction15n1` has no input for that loss.
-/

namespace Law.Acts.Portaria_1078_2000.P007

open Law

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pctOf (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 5 — special access conditions -/

structure Art5Input where
  /-- age (in whole years) of the vessel offered as counterpart -/
  counterpartAgeYears : Nat
  /-- 5.1 a): replacement justified by serious safety reasons -/
  safetyJustifiedReplacement : Bool
  /-- total loss by force majeure of the counterpart vessel -/
  totalLossForceMajeure : Bool
  /-- 5.1 b) -/
  projectCompleted : Bool
  /-- day the project execution started, if it did -/
  startDay : Option Nat
  applicationDay : Nat
  /-- length overall of the vessel (comprimento fora a fora), centimetres -/
  lengthOverallCm : Nat
  /-- sea days in fishing activity in each of the two 12-month periods before the application -/
  seaDays1 : Nat
  seaDays2 : Nat
  /-- a regime of authorised sea days applies ("se for caso disso") -/
  authorisedDaysRegime : Bool
  authorisedDays1 : Nat
  authorisedDays2 : Nat
  /-- 5.1 c) i): new vessel for external grounds with proven fishing opportunities -/
  externalGroundsOpportunities : Bool
  /-- 5.2-3: lota value of the last 12 months, and average level of identical vessels of the same port -/
  lotaValue : Cents
  averagePortLevel : Cents
  /-- 5.3: DGPA accepted the justification for absence of/low lota transactions -/
  justificationAccepted : Bool
  /-- 5.4: operationality affected by serious safety reasons, proven by an official report -/
  safetyOfficialReport : Bool

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 1 a) (vigor 2003-06-27). Counterpart at least 10 years old, unless
safety-justified replacement or total loss by force majeure. -/
def condA (i : Art5Input) : Bool :=
  decide (10 ≤ i.counterpartAgeYears) || i.safetyJustifiedReplacement || i.totalLossForceMajeure

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 1 b) (vigor 2003-06-27). Project not completed and not started more
than 180 days before the application date. -/
def condB (i : Art5Input) : Bool :=
  !i.projectCompleted &&
  match i.startDay with
  | none => true
  | some s => decide (i.applicationDay ≤ s + 180)

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 1 c) (vigor 2003-06-27). Vessels of 12 m or more: 75 sea days in each
of the two prior 12-month periods, or 80 % of authorised days; except external grounds or total loss. -/
def condC (i : Art5Input) : Bool :=
  decide (i.lengthOverallCm < 1200) ||
  (decide (75 ≤ i.seaDays1) && decide (75 ≤ i.seaDays2)) ||
  (i.authorisedDaysRegime && decide (80 * i.authorisedDays1 ≤ 100 * i.seaDays1)
     && decide (80 * i.authorisedDays2 ≤ 100 * i.seaDays2)) ||
  i.externalGroundsOpportunities || i.totalLossForceMajeure

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 2 (vigor 2003-06-27). Normal activity is shown by the lota value;
n.º 3: absence or shortfall must be justified and accepted by the DGPA. -/
def normalActivity (i : Art5Input) : Bool :=
  decide (i.averagePortLevel ≤ i.lotaValue) || i.justificationAccepted

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 1 d) (vigor 2003-06-27). Vessels under 12 m: normal activity in the
prior 12 months, unless total loss by force majeure. -/
def condD (i : Art5Input) : Bool :=
  decide (1200 ≤ i.lengthOverallCm) || normalActivity i || i.totalLossForceMajeure

/-- Source: Portaria 1078/2000 [decreto] art. 5 n.º 4 (vigor 2003-06-27). c) and d) do not apply where operationality is
affected by serious safety reasons proven by an official report. -/
def accessConditions (i : Art5Input) : Bool :=
  condA i && condB i && (i.safetyOfficialReport || (condC i && condD i))

/-- Total loss by force majeure waives every condition except the project-timing rule b). -/
theorem totalLoss_only_timing (i : Art5Input) (h : i.totalLossForceMajeure = true) :
    accessConditions i = condB i := by
  simp [accessConditions, condA, condC, condD, h]

/-! ## Art. 6 — projects not eligible -/

structure Art6Input where
  globalInvestment : Cents
  cfpConform : Bool
  exclusivelyFishmealOil : Bool
  /-- gross tonnage of the vessel to be built, hundredths of GT -/
  grossTonnageCentiGT : Nat

/-- Source: Portaria 1078/2000 [decreto] art. 6 (vigor 2003-06-27). Not eligible: investment under 15 000 €, not in line
with the CFP, exclusively for fishmeal and oil, or 400 GT or more. -/
def notEligibleProject (p : Art6Input) : Bool :=
  decide (p.globalInvestment < 1500000) || !p.cfpConform || p.exclusivelyFishmealOil ||
  decide (40000 ≤ p.grossTonnageCentiGT)

/-! ## Art. 7 — eligible expenses -/

/-- Source: Portaria 1078/2000 [decreto] art. 7 n.º 1 a) (vigor 2003-06-27). Investment costs net of the art. 8
non-eligible expenses. -/
def investmentCosts (gross nonEligible : Cents) : Cents := max 0 (gross - nonEligible)

/-- Source: Portaria 1078/2000 [decreto] art. 7 n.º 1 b) (vigor 2003-06-27). General expenses admitted up to 12 % of
the a) costs. -/
def generalExpenses (aCosts claimed : Cents) : Cents := max 0 (min claimed (pctOf aCosts 12000))

/-- Source: Portaria 1078/2000 [decreto] art. 7 n.º 2 (vigor 2003-06-27). Eligible expenses capped at twice the annex II
amount (parameter). -/
def eligibleExpenses (gross nonEligible generalClaimed annexIIAmount : Cents) : Cents :=
  let a := investmentCosts gross nonEligible
  min (a + generalExpenses a generalClaimed) (2 * annexIIAmount)

theorem eligible_le_cap (g n c q : Cents) : eligibleExpenses g n c q ≤ 2 * q := by
  unfold eligibleExpenses; exact Int.min_le_right _ _

/-! ## Art. 8 — non-eligible expenses -/

structure ExpenseItem where
  cost : Cents
  secondHand : Bool
  /-- reinstallation in the new unit of equipment recovered from the replaced vessel -/
  reinstalledFromReplaced : Bool
  supplementaryGearSameType : Bool
  dispensable : Bool
  /-- fiscal amortisation period allowed, in months -/
  amortisationMonths : Nat
  financingOrWorkingCapital : Bool
  recoverableVAT : Bool
  documented : Bool
  leasedOrLongRental : Bool
  /-- purchase option stipulated, exercised and paid by the date of the balance payment claim -/
  purchaseOptionPaid : Bool

/-- Source: Portaria 1078/2000 [decreto] art. 8 (vigor 2003-06-27). Item eligible unless excluded by a), b) (supplementary
gear of the same type), c), d), e), f), g) or h). The 15 % gear limit of b) is `gearEligibleLiteral`. -/
def itemEligible (e : ExpenseItem) : Bool :=
  (!e.secondHand || e.reinstalledFromReplaced) &&
  !e.supplementaryGearSameType && !e.dispensable && decide (12 < e.amortisationMonths) &&
  !e.financingOrWorkingCapital && !e.recoverableVAT && e.documented &&
  (!e.leasedOrLongRental || e.purchaseOptionPaid)

/-- Source: Portaria 1078/2000 [decreto] art. 8 b) (vigor 2003-06-27). Literal reading: gear whose cost exceeds 15 % of
the art. 7 n.º 1 a) costs is not eligible at all. -/
def gearEligibleLiteral (gearCost costBase : Cents) : Cents :=
  if gearCost * 100 > costBase * 15 then 0 else gearCost

/-- Alternative reading of 8 b): only the part above 15 % is excluded. -/
def gearEligibleExcess (gearCost costBase : Cents) : Cents :=
  min gearCost (pctOf costBase 15000)

theorem gear_readings_differ :
    gearEligibleLiteral 1600000 10000000 = 0 ∧ gearEligibleExcess 1600000 10000000 = 1500000 := by
  decide

/-- Cliff under the literal reading: one cent above 15 % loses the whole gear amount. -/
theorem gear_cliff : gearEligibleLiteral 1500000 10000000 = 1500000 ∧
    gearEligibleLiteral 1500001 10000000 = 0 := by decide

/-! ## Art. 9 — total loss -/

/-- Source: Portaria 1078/2000 [decreto] art. 9 (vigor 1900-01-01). Counterpart vessel supported less than 10 years ago
and lost by force majeure: the insurance indemnity is deducted from the eligible investment. -/
def eligibleAfterInsurance (supportedLess10y totalLossFM : Bool) (eligible indemnity : Cents) : Cents :=
  if supportedLess10y && totalLossFM then max 0 (eligible - indemnity) else eligible

/-! ## Art. 10 — selection -/

/-- Source: Portaria 1078/2000 [decreto] art. 10 n.º 1 (vigor 2003-06-27). AF × 10 = 3 AE + 3 AT + 4 AS; n.º 5: for
investments under 50 000 € AE is not required and AF × 10 = 4 AT + 6 AS. -/
def af10 (investment : Cents) (ae atS as_ : Nat) : Nat :=
  if investment < 5000000 then 4 * atS + 6 * as_ else 3 * ae + 3 * atS + 4 * as_

/-- Source: Portaria 1078/2000 [decreto] art. 10 n.º 3 (vigor 2003-06-27). Excluded below 50 points in AF or in any
(required) valence. -/
def excluded (investment : Cents) (ae atS as_ : Nat) : Bool :=
  decide (af10 investment ae atS as_ < 500) || decide (atS < 50) || decide (as_ < 50) ||
  (decide (5000000 ≤ investment) && decide (ae < 50))

inductive Region | lisboaValeTejo | outrasContinente
  deriving DecidableEq, Repr

/-- Source: Portaria 1078/2000 [decreto] art. 10 n.º 4 (vigor 2003-06-27). Selected candidates are ranked by AF within
two regional groups; n.º 6: the final decision is subject to the quarterly budget (input). -/
def ranksAbove (r₁ r₂ : Region) (af₁ af₂ : Nat) : Bool := r₁ == r₂ && decide (af₂ < af₁)

/-- 10 n.º 3 a) adds nothing to b): passing every required valence implies AF ≥ 50. -/
theorem af_threshold_implied (inv : Cents) (ae atS as_ : Nat)
    (hat : 50 ≤ atS) (has : 50 ≤ as_) (hae : 5000000 ≤ inv → 50 ≤ ae) : 500 ≤ af10 inv ae atS as_ := by
  unfold af10; unfold Cents at *
  split
  · omega
  · have := hae (by omega); omega

/-! ## Art. 11 — nature and amount -/

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 2 (vigor 2013-08-03). Non-repayable grant of 40 % of the eligible
expenses. -/
def grant (eligible : Cents) : Cents := pctOf eligible 40000

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 2 (vigor 2013-08-03). The grant is split into a State share up to
15 % and an IFOP share up to 35 % of eligible expenses. -/
def validSplit (eligible state ifop : Cents) : Prop :=
  0 ≤ state ∧ 0 ≤ ifop ∧ state + ifop = grant eligible ∧
  state * 100 ≤ eligible * 15 ∧ ifop * 100 ≤ eligible * 35

/-- The State must carry at least 5 % of the eligible expenses (40 % − 35 %), up to rounding. -/
theorem state_share_at_least_five (e s f : Cents) (h : validSplit e s f) :
    e * 5 ≤ s * 100 + 100 := by
  obtain ⟨_, _, hsum, _, hf⟩ := h
  unfold Cents at *
  unfold grant pctOf at hsum
  have h1 := Int.ediv_add_emod (e * 40000) 100000
  have h2 := Int.emod_lt_of_pos (e * 40000) (show (0:Int) < 100000 by decide)
  have h3 := Int.emod_nonneg (e * 40000) (show (100000:Int) ≠ 0 by decide)
  omega

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 3 (vigor 2013-08-03). PME: the IFOP share may be increased by 10 %
of eligible investment as a reimbursable subsidy (`granted` is the discretionary decision). -/
def reimbursable (isPME granted : Bool) (eligible : Cents) : Cents :=
  if isPME && granted then pctOf eligible 10000 else 0

/-- Loan terms in years: grace, repayment. -/
structure LoanTerms where
  grace : Nat
  repayment : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 4 (vigor 2013-08-03). 0 % loan: 3+3 years above 50 000 €, 2+2 years
at or below 50 000 €. -/
def loanTerms (investment : Cents) : LoanTerms :=
  if 5000000 < investment then ⟨3, 3⟩ else ⟨2, 2⟩

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 5 (vigor 2013-08-03). On a reasoned request to IFAP, the maximum
amortisation term becomes 8 years (above 50 000 €) or 6 years (at or below). -/
def maxTermYears (investment : Cents) (exceptionalRequestApproved : Bool) : Nat :=
  if exceptionalRequestApproved then (if 5000000 < investment then 8 else 6)
  else (loanTerms investment).grace + (loanTerms investment).repayment

/-- Source: Portaria 1078/2000 [decreto] art. 11 n.º 7 (vigor 2013-08-03). The term is counted from the payment date of
the subsidy. -/
def loanEnd (payment : Date) (investment : Cents) (exc : Bool) : Date :=
  { payment with y := payment.y + maxTermYears investment exc }

theorem exceptional_adds_two (inv : Cents) : maxTermYears inv true = maxTermYears inv false + 2 := by
  unfold maxTermYears loanTerms; by_cases h : 5000000 < inv <;> simp [h]

/-! ## Art. 12 — clarifications -/

inductive ReplyOutcome | proceeds | withdrawn
  deriving DecidableEq, Repr

/-- Source: Portaria 1078/2000 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Reply due within 15 days (or another period
fixed); n.º 4: no reply counts as withdrawal unless the promoter shows within that period it is not imputable. -/
def replyOutcome (requestDay : Nat) (fixedPeriod : Option Nat) (replyDay excuseDay : Option Nat) : ReplyOutcome :=
  let deadline := requestDay + fixedPeriod.getD 15
  match replyDay, excuseDay with
  | some r, _ => if r ≤ deadline then .proceeds else
      match excuseDay with
      | some x => if x ≤ deadline then .proceeds else .withdrawn
      | none => .withdrawn
  | none, some x => if x ≤ deadline then .proceeds else .withdrawn
  | none, none => .withdrawn

/-! ## Art. 13 — decision deadline -/

/-- Source: Portaria 1078/2000 [decreto] art. 13 n.º 4 (vigor 2003-06-27). Decision within 90 days of the (complete)
application; interruption reading: the period restarts on the reply to the last request. -/
def decisionDeadlineInterruption (presentation : Nat) (lastRequestReply : Option Nat) : Nat :=
  (lastRequestReply.getD presentation) + 90

/-- Suspension reading of 13 n.º 4: the days between request and reply are added. -/
def decisionDeadlineSuspension (presentation : Nat) (pauses : List (Nat × Nat)) : Nat :=
  presentation + 90 + (pauses.map (fun p => p.2 - p.1)).foldl (· + ·) 0

theorem interruption_ge_suspension (p req rep : Nat) (h1 : p ≤ req) (h2 : req ≤ rep) :
    decisionDeadlineSuspension p [(req, rep)] ≤ decisionDeadlineInterruption p (some rep) := by
  simp [decisionDeadlineSuspension, decisionDeadlineInterruption]; omega

/-! ## Art. 14 — award and payment -/

/-- Source: Portaria 1078/2000 [decreto] art. 14 n.º 1 (vigor 2003-06-27). Contract within 30 days of receiving the
award notice; n.º 2: otherwise the right is lost unless non-imputability is proven within the next 15 days. -/
def keepsRight (noticeDay : Nat) (contractDay excuseDay : Option Nat) : Bool :=
  (match contractDay with | some c => decide (c ≤ noticeDay + 30) | none => false) ||
  (match excuseDay with | some x => decide (x ≤ noticeDay + 30 + 15) | none => false)

/-- Source: Portaria 1078/2000 [decreto] art. 14 n.º 3 (vigor 2003-06-27). Payment requires regularised tax and social
security; n.º 5: first instalment only after 25 % of total investment; n.º 6: proportional to execution, the last
instalment at least 10 % of the support (cumulative payments before completion capped at 90 %). -/
def cumulativePayable (regularised : Bool) (support totalInv executed : Cents) : Cents :=
  if !regularised || totalInv ≤ 0 || executed * 100 < totalInv * 25 then 0
  else if executed < totalInv then min (support * executed / totalInv) (support - pctOf support 10000)
  else support

/-- Source: Portaria 1078/2000 [decreto] art. 14 n.º 7 (vigor 2003-06-27). The reimbursable subsidy is released only
after the non-repayable grant is paid. -/
def reimbursableReleasable (grantFullyPaid : Bool) : Bool := grantFullyPaid

theorem nothing_before_quarter (s t x : Cents) (h : x * 100 < t * 25) :
    cumulativePayable true s t x = 0 := by
  unfold cumulativePayable; simp [h]

/-! ## Art. 15 — financial corrections -/

/-- Earlier aid on the counterpart vessel: amount and months between grant and deregistration. -/
structure PriorAid where
  amount : Cents
  monthsAgo : Nat

/-- Source: Portaria 1078/2000 [decreto] art. 9 (vigor 1900-01-01). Art. 9 case: counterpart supported less than 10 years
ago (construction or modernisation aid) and lost by force majeure. -/
def art9Case (constr modern : Option PriorAid) (totalLossFM : Bool) : Bool :=
  totalLossFM &&
  ((match constr with | some a => decide (a.monthsAgo < 120) | none => false) ||
   (match modern with | some a => decide (a.monthsAgo < 120) | none => false))

/-- Unelapsed share of an aid over a period of `period` months. -/
def unelapsed (a : PriorAid) (period : Nat) : Cents :=
  if a.monthsAgo < period then a.amount * ((period - a.monthsAgo : Nat) : Int) / (period : Int) else 0

/-- Source: Portaria 1078/2000 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Support reduced pro rata
by earlier construction (10 years) and modernisation (5 years) aid; n.º 4: only for total-loss
counterparts outside art. 9. The input is only the loss by force majeure: a total loss with another
cause, to which the correction applies, is not modelled. -/
def correction15n1 (constr modern : Option PriorAid) (totalLossFM : Bool) : Cents :=
  if totalLossFM && !art9Case constr modern totalLossFM then
    (match constr with | some a => unelapsed a 120 | none => 0) +
    (match modern with | some a => unelapsed a 60 | none => 0)
  else 0

/-- With a total loss by force majeure, or with none, the n.º 1 correction is zero. Not a finding:
it applies to the total losses with another cause, which art. 9 does not cover and this model leaves
out. -/
theorem correction15n1_always_zero (c m : Option PriorAid) (t : Bool) : correction15n1 c m t = 0 := by
  unfold correction15n1 art9Case
  cases t with
  | false => simp
  | true =>
    cases c with
    | none => cases m with
      | none => simp
      | some b =>
        by_cases hb : b.monthsAgo < 120
        · simp [hb]
        · simp [hb, unelapsed]; intro h; omega
    | some a =>
      by_cases ha : a.monthsAgo < 120
      · simp [ha]
      · cases m with
        | none => simp [ha, unelapsed]
        | some b =>
          by_cases hb : b.monthsAgo < 120
          · simp [hb]
          · simp [ha, hb, unelapsed]; intro h; omega

/-- A vessel replaced voluntarily one year after receiving modernisation aid suffers no deduction.
Not a finding: n.º 4 limits the correction to total losses in express terms. -/
theorem voluntary_replacement_no_correction :
    correction15n1 none (some ⟨10000000, 12⟩) false = 0 ∧ unelapsed ⟨10000000, 12⟩ 60 = 8000000 := by
  decide

/-- Source: Portaria 1078/2000 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Construction support refunded pro rata if the
vessel is removed from the Community fleet register within 10 years of first registration. -/
def refund15n2 (support : Cents) (monthsSinceFirstRegistration : Nat) : Cents :=
  unelapsed ⟨support, monthsSinceFirstRegistration⟩ 120

/-- Source: Portaria 1078/2000 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Reinstalled equipment supported in the last
five years: the maximum eligible amount is reduced by its unamortised share at the application date. -/
def maxEligible15n3 (maxEligible : Cents) (reinstalled : Bool) (supportMonthsAgo : Nat) (unamortised : Cents) : Cents :=
  if reinstalled && decide (supportMonthsAgo < 60) then max 0 (maxEligible - unamortised) else maxEligible

/-! ## Art. 16 — promoter obligations -/

structure Art16Facts where
  contractDay : Nat
  startDay : Nat
  /-- completed within the period fixed in the contract -/
  completedInContractPeriod : Bool
  materialCompletionDay : Nat
  /-- hull insurance in force from (by) material completion, months kept valid -/
  insuranceFromDay : Nat
  insuranceMonths : Nat
  /-- day of alienation without authorisation, if any (worksCompletionDay is the reference) -/
  worksCompletionDay : Nat
  unauthorisedAlienationDay : Option Nat
  reportDay : Option Nat
  /-- counterpart registration cancelled on, new vessel registered on -/
  counterpartCancelledDay : Nat
  newVesselRegisteredDay : Nat
  /-- duties without a computable condition: b), c), d), e), f), h), n) -/
  otherDutiesMet : Bool

/-- Source: Portaria 1078/2000 [decreto] art. 16 (vigor 2003-06-27). a) start within 180 days of the contract; g) hull
insurance from material completion for 10 years; i) no alienation for 10 years from completion of works without
authorisation; j) report within one year of material completion; m) counterpart deregistered by the new vessel's
registration. Years are 365 days, a reading. -/
def obligationsMet (f : Art16Facts) : Bool :=
  decide (f.startDay ≤ f.contractDay + 180) && f.completedInContractPeriod &&
  decide (f.insuranceFromDay ≤ f.materialCompletionDay) && decide (120 ≤ f.insuranceMonths) &&
  (match f.unauthorisedAlienationDay with
   | some d => decide (f.worksCompletionDay + 3650 ≤ d) | none => true) &&
  (match f.reportDay with | some r => decide (r ≤ f.materialCompletionDay + 365) | none => false) &&
  decide (f.counterpartCancelledDay ≤ f.newVesselRegisteredDay) && f.otherDutiesMet

/-- Source: Portaria 1078/2000 [decreto] art. 16 l) (vigor 2003-06-27). While reimbursable aid is outstanding, the tax
returns of year `y` are due to IFADAP by 30 June of year `y + 1`. -/
def fiscalCopyDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

def fiscalCopyOnTime (outstanding : Bool) (y : Nat) (sent : Option Date) : Bool :=
  !outstanding || (match sent with | some d => decide (d ≤ fiscalCopyDeadline y) | none => false)

end Law.Acts.Portaria_1078_2000.P007
