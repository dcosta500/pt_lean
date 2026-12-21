import Law.Common

/-!
# Portaria 407/2015 (Fund regulation: financing, payments, deadlines), part 7

## Articles formalized
Corpo: 3 (grant form, non-profit / no other EU funding, 75 % standard rate up to 90 %), 4 (technical assistance:
upon invitation, up to 100 %), 15 (grant agreement returned within 15 calendar days, extension when justified),
18 (ineligible costs: debit interest, unbuilt land, built land above 10 %, recoverable VAT), 19 (pre-financing up
to 50 %, 95 % ceiling, 5 % balance, payment conditions), 21 (reimbursement claims: from project start, first within
90 days of the pre-financing payment, at most 90 days between claims), 22 (balance claim within 45 calendar days of
completion), 25 (keep documentation 5 years from programme closure unless a longer period is indicated),
28 (review of the balance decision within the same window), 29 (grounds for suspension; regularisation period of at
most 30 days, then revocation), 32 (restitution: compensation first, 30-day voluntary period, interest start),
34 (lapse of the approval decision), 36 (default deadline fixed by the Authority, at least 5 working days; counting
rules; 18:00 / registered-post rule).

## Modelling choices and readings
* Money is cents (`Cents`), rates milli-percent (`Rate`, 1 % = 1000). Ratio tests are kept exact by
  cross-multiplication (no rounding).
* Calendar-day periods are `Date.addDays`; following 36 n.º 2 a) the event day is excluded, so a k-day period from
  event `e` ends on `e.addDays k`. Days on which the service is open, and working days, are an input calendar
  (`isOpen : Date → Bool`). The roll-forward of 36 n.º 2 b) looks ahead at most 31 days (`rollFuel`).
* Five-year windows (25, 28) are `⟨y + 5, m, d⟩` from the programme closure date (a 29 February closure gives an
  invalid date; nothing in the text says how to treat it, and the comparison by `key` still works).
* 18 c) "por um montante superior a 10 %" is ambiguous: excess-only exclusion (`builtLandEligible_excess`) or
  all-or-nothing exclusion (`builtLandEligible_allOrNothing`); `art18_readings_differ` shows they diverge.
  When the land is not "necessário à execução do projeto", art. 18 itself excludes nothing (other eligibility rules,
  outside this batch, may).
* 19 n.º 1: the three alíneas are read as cumulative caps on the funded amount F: pre-financing ≤ 50 % F,
  pre-financing + reimbursements ≤ 95 % F, and the remaining amount paid after the balance approval.
  `art19_balance_at_least_5pct` proves the balance tranche is then always ≥ 5 % of F.
* 32 n.º 3: interest runs after the 30-day voluntary period; on revocation it runs from the notification date
  (`art32_revocation_interest_earlier`).
* Judgement calls ("casos devidamente fundamentados", "ações específicas ou prioridades estratégicas", "deficiência
  grave") are `Bool` inputs.

## Findings
* `art34a_lapse_despite_extension` (depends on the reading): 15 n.º 3 allows an extension of the
  15-day return deadline of the grant agreement, but 34 a) makes non-return "no prazo de 15 dias
  corridos" a cause of lapse without mentioning the extension. If 34 a) counts only the initial 15
  days, a beneficiary who returns the agreement within a duly granted extension still triggers the
  lapse. If it counts the period of art. 15 as extended, there is no lapse and the defect
  disappears. `approvalLapses` encodes the first reading.

## Notes (not findings)
* 18 b)/c): b) excludes all unbuilt land, so the 10 % limit applies only to built land, unlike the usual EU rule; this
  is the text as published.
* 29 n.º 1 d)-e) repeat the payment conditions of 19 n.º 2 as suspension grounds; consistent (`art19_29_consistent`).
* 28 uses the same window as 25 (`art28_window_eq_art25`).
* 29 n.º 2 (≤ 30 calendar days) and 36 n.º 1 (≥ 5 working days) both bind a period the Authority fixes; they are
  compatible as long as the calendar has 5 working days within 30 days.
* 34 a) says "exemplar da subvenção de convenção" (inverted words for "convenção de subvenção"); harmless slip.

## Left out
Nothing is triaged. Not encoded: 3 n.º 3 and 15 n.º 1 (nature of the funding and of the agreement),
21 n.º 4 (later review of the expenses), 22 n.º 1 (form of the claim).
-/

namespace Law.Acts.Portaria_407_2015.P007

open Law

/-! ## Art. 3 and 4: financing structure and rates -/

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 2 (vigor 1900-01-01). An action may be financed only if it is
non-profit and has no other EU funding source. -/
def actionEligible (forProfit otherEUFunding : Bool) : Bool := !forProfit && !otherEUFunding

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Standard ("em regra") co-financing rate: 75 %. -/
def standardRate : Rate := 75000

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Maximum rate for specific actions or
strategic priorities: 90 %. -/
def specificMaxRate : Rate := 90000

/-- Source: Portaria 407/2015 [corpo] art. 4 (vigor 1900-01-01). Technical assistance: up to 100 % of the eligible
expenditure. -/
def technicalAssistanceMaxRate : Rate := 100000

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Highest rate allowed for a project:
100 % for technical assistance (art. 4), 90 % for specific actions / strategic priorities, else 75 %. -/
def maxRate (technicalAssistance specificOrPriority : Bool) : Rate :=
  if technicalAssistance then technicalAssistanceMaxRate
  else if specificOrPriority then specificMaxRate else standardRate

/-- Source: Portaria 407/2015 [corpo] art. 4 (vigor 1900-01-01). Technical-assistance applications are admissible
only upon invitation of the Responsible Authority. -/
def taApplicationAdmissible (invited : Bool) : Bool := invited

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). A requested rate `r` is admissible
(0 < r ≤ cap) for an eligible action (n.º 2); the beneficiary bears the rest. -/
def rateAdmissible (forProfit otherEUFunding technicalAssistance specificOrPriority : Bool) (r : Rate) : Bool :=
  actionEligible forProfit otherEUFunding && 0 < r && r ≤ maxRate technicalAssistance specificOrPriority

/-- Source: Portaria 407/2015 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Share borne by the beneficiary (exact,
10⁻⁵ cent): eligible value × (100 % − rate). -/
def beneficiaryShare (eligible : Cents) (r : Rate) : Int := scaled eligible (100000 - r)

theorem maxRate_monotone (ta sp : Bool) :
    standardRate ≤ maxRate ta sp ∧ maxRate ta sp ≤ technicalAssistanceMaxRate := by
  cases ta <;> cases sp <;> decide

/-- The fund never pays more than the eligible value, whatever the case. -/
theorem fund_share_le_eligible (fp oe ta sp : Bool) (r : Rate) (eligible : Cents) (he : 0 ≤ eligible)
    (h : rateAdmissible fp oe ta sp r = true) : 0 ≤ beneficiaryShare eligible r := by
  have hm := (maxRate_monotone ta sp).2
  simp [rateAdmissible, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold beneficiaryShare scaled technicalAssistanceMaxRate at *
  unfold Cents Rate at *
  exact Int.mul_nonneg he (by omega)

/-! ## Art. 15 and 34: grant agreement and lapse -/

/-- Source: Portaria 407/2015 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Return period of the grant agreement:
15 calendar days from notification of the decision. -/
def agreementReturnDays : Nat := 15

/-- Source: Portaria 407/2015 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Deadline for returning the agreement, with
an extension of `ext` days granted only in duly justified cases. -/
def agreementDeadline (notified : Date) (justified : Bool) (ext : Nat) : Date :=
  notified.addDays (agreementReturnDays + if justified then ext else 0)

/-- Source: Portaria 407/2015 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Return is valid if on paper, signed by the
legal representatives (or the competent public official), authenticated, and within the deadline. -/
def agreementReturnedInTime (notified returned : Date) (justified : Bool) (ext : Nat)
    (paperSignedAuthenticated : Bool) : Bool :=
  paperSignedAuthenticated && decide (returned ≤ agreementDeadline notified justified ext)

/-- Source: Portaria 407/2015 [corpo] art. 34 (vigor 1900-01-01). Lapse of the approval decision: a) agreement not
returned within 15 calendar days of notification; b) project start delayed by more than 30 calendar days without
the delay being justified and communicated within that period. `returned = none` means never returned. -/
def approvalLapses (notified : Date) (returned : Option Date) (plannedStart actualStart : Date)
    (delayJustifiedAndCommunicatedInTime : Bool) : Bool :=
  let a := match returned with
    | none => true
    | some r => decide (notified.addDays 15 < r)
  let b := decide (plannedStart.addDays 30 < actualStart) && !delayJustifiedAndCommunicatedInTime
  a || b

/-- Finding (depends on the reading): an agreement returned within a duly granted 10-day extension
(art. 15 n.º 3) still triggers the lapse of art. 34 a) if that rule counts only the initial 15 days.
If it counts the extended period, there is no lapse. -/
theorem art34a_lapse_despite_extension :
    agreementReturnedInTime ⟨2016, 1, 4⟩ ⟨2016, 1, 25⟩ true 10 true = true ∧
    approvalLapses ⟨2016, 1, 4⟩ (some ⟨2016, 1, 25⟩) ⟨2016, 2, 1⟩ ⟨2016, 2, 1⟩ false = true := by
  decide

/-! ## Art. 18: ineligible costs -/

/-- Source: Portaria 407/2015 [corpo] art. 18 a) b) d) (vigor 1900-01-01). Cost categories dealt with by art. 18. -/
inductive CostKind
  | debitInterest
  | unbuiltLand
  | builtLand (neededForProject : Bool)
  | vat (recoverable : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 407/2015 [corpo] art. 18 c) (vigor 1900-01-01). Reading A: only the part of built land above
10 % of the project's total eligible expenditure is ineligible. -/
def builtLandEligible_excess (amount totalEligible : Cents) : Cents :=
  if amount * 10 > totalEligible then totalEligible / 10 else amount

/-- Source: Portaria 407/2015 [corpo] art. 18 c) (vigor 1900-01-01). Reading B: built land costing more than 10 %
of the total eligible expenditure is wholly ineligible. -/
def builtLandEligible_allOrNothing (amount totalEligible : Cents) : Cents :=
  if amount * 10 > totalEligible then 0 else amount

/-- Source: Portaria 407/2015 [corpo] art. 18 (vigor 1900-01-01). Amount of a cost left eligible after art. 18
(excess reading for c)): a) interest and b) unbuilt land are excluded; c) built land needed for the project is
capped at 10 %; d) VAT is excluded unless non-recoverable under national VAT law. -/
def eligibleAfterArt18 (k : CostKind) (amount totalEligible : Cents) : Cents :=
  match k with
  | .debitInterest => 0
  | .unbuiltLand => 0
  | .builtLand true => builtLandEligible_excess amount totalEligible
  | .builtLand false => amount
  | .vat recoverable => if recoverable then 0 else amount
  | .other => amount

/-- The two readings of 18 c) differ: 150 000 € of built land in a 1 000 000 € project is 100 000 € eligible under
reading A and nothing under reading B. -/
theorem art18_readings_differ :
    builtLandEligible_excess 15000000 100000000 = 10000000 ∧
    builtLandEligible_allOrNothing 15000000 100000000 = 0 := by decide

/-- Under reading B, crossing the 10 % threshold by one cent loses the whole amount (cliff). -/
theorem art18_allOrNothing_cliff :
    builtLandEligible_allOrNothing 10000000 100000000 = 10000000 ∧
    builtLandEligible_allOrNothing 10000001 100000000 = 0 := by decide

/-! ## Art. 19, 21, 22: payments and claims -/

/-- Source: Portaria 407/2015 [corpo] art. 19 n.º 1 a) b) (vigor 2016-06-03). Payment plan admissibility for funded
amount `F`: pre-financing ≤ 50 % F, only after the project start date was communicated; pre-financing plus
reimbursements ≤ 95 % F. -/
def paymentsWithinCaps (F prefin reimb : Cents) (startCommunicated : Bool) : Bool :=
  (prefin == 0 || startCommunicated) && decide (0 ≤ prefin) && decide (0 ≤ reimb) &&
  decide (prefin * 100 ≤ F * 50) && decide ((prefin + reimb) * 100 ≤ F * 95)

/-- Source: Portaria 407/2015 [corpo] art. 19 n.º 1 c) (vigor 2016-06-03). Balance paid after approval of the final
balance: the rest of the funded amount. -/
def balanceTranche (F prefin reimb : Cents) : Cents := F - prefin - reimb

/-- Source: Portaria 407/2015 [corpo] art. 19 n.º 2 (vigor 2016-06-03). Any payment requires regularised tax and
social-security situation and no debts to the Fund. -/
def paymentAllowed (taxRegular ssRegular fundDebts : Bool) : Bool := taxRegular && ssRegular && !fundDebts

theorem art19_balance_at_least_5pct (F prefin reimb : Cents) (sc : Bool)
    (h : paymentsWithinCaps F prefin reimb sc = true) :
    F * 5 ≤ balanceTranche F prefin reimb * 100 := by
  simp [paymentsWithinCaps, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold balanceTranche; unfold Cents at *; omega

/-- Source: Portaria 407/2015 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Reimbursement claims: none before the project
start; n.º 2 first claim within 90 days of the pre-financing payment; n.º 3 at most 90 days between claims.
`claims` is the list of submission dates in order. -/
def reimbursementClaimsTimely (projectStart prefinPaid : Date) : List Date → Bool
  | [] => true
  | c :: rest => decide (projectStart ≤ c) && decide (c ≤ prefinPaid.addDays 90) && gapsOk c rest
where
  gapsOk (prev : Date) : List Date → Bool
    | [] => true
    | c :: rest => decide (prev ≤ c) && decide (c ≤ prev.addDays 90) && gapsOk c rest

/-- Source: Portaria 407/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Balance claim within 45 calendar days of
project completion. -/
def balanceClaimTimely (completed submitted : Date) : Bool := decide (submitted ≤ completed.addDays 45)

/-- 19 n.º 2 and 29 n.º 1 d) e) agree: whenever payments are not allowed for tax/SS/debt reasons, a suspension ground
exists, and conversely. -/
theorem art19_29_consistent (tax ss debts : Bool) :
    (!paymentAllowed tax ss debts) = ((!(tax && ss)) || debts) := by
  cases tax <;> cases ss <;> cases debts <;> rfl

/-! ## Art. 25 and 28: documentation and review window -/

/-- Source: Portaria 407/2015 [corpo] art. 25 n.º 1 (vigor 1900-01-01). End of the documentation-keeping period:
five years from programme closure, or a longer period indicated before that term. -/
def conservationEnd (programmeClosure : Date) (indicated : Option Date) : Date :=
  let base : Date := ⟨programmeClosure.y + 5, programmeClosure.m, programmeClosure.d⟩
  match indicated with
  | some d => if base < d then d else base
  | none => base

/-- Source: Portaria 407/2015 [corpo] art. 28 (vigor 1900-01-01). The balance decision may be revised (e.g. after an
audit) within five years of programme closure, or longer if a longer keeping period was indicated. -/
def balanceReviewable (programmeClosure : Date) (indicated : Option Date) (reviewDate : Date) : Bool :=
  let base : Date := ⟨programmeClosure.y + 5, programmeClosure.m, programmeClosure.d⟩
  let limit := match indicated with
    | some d => if base < d then d else base
    | none => base
  decide (reviewDate ≤ limit)

theorem art28_window_eq_art25 (c : Date) (i : Option Date) (r : Date) :
    balanceReviewable c i r = decide (r ≤ conservationEnd c i) := by
  cases i <;> rfl

/-! ## Art. 29: suspension of payments -/

/-- Source: Portaria 407/2015 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Grounds for suspension of payments, a)–h). -/
structure SuspensionFacts where
  seriousAccountingDeficiency : Bool   -- a)
  noSpecificBankAccount : Bool         -- b)
  costOpacityInAuditReport : Bool      -- c)
  taxOrSSIrregular : Bool              -- d)
  fundDebts : Bool                     -- e)
  publicityRulesBreached : Bool        -- f)
  addressOrAccountChangeNotNotified : Bool  -- g) not communicated within 30 calendar days
  requestedElementsLate : Bool         -- h)

/-- Source: Portaria 407/2015 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Payments are suspended if any ground holds. -/
def paymentsSuspended (f : SuspensionFacts) : Bool :=
  f.seriousAccountingDeficiency || f.noSpecificBankAccount || f.costOpacityInAuditReport || f.taxOrSSIrregular ||
  f.fundDebts || f.publicityRulesBreached || f.addressOrAccountChangeNotNotified || f.requestedElementsLate

/-- Source: Portaria 407/2015 [corpo] art. 29 n.º 1 g) (vigor 1900-01-01). Ground g): change of domicile/seat or
bank account not communicated within 30 calendar days of the change. -/
def changeNotNotified (changed : Date) (communicated : Option Date) : Bool :=
  match communicated with
  | none => true
  | some c => decide (changed.addDays 30 < c)

/-- Source: Portaria 407/2015 [corpo] art. 29 n.º 2 (vigor 1900-01-01). The regularisation period granted must not
exceed 30 calendar days; if the situation persists at its end, the approval is revoked. -/
def regularisationPeriodValid (days : Nat) : Bool := days ≤ 30

/-- Source: Portaria 407/2015 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Revocation after the regularisation period. -/
def approvalRevoked (f : SuspensionFacts) (periodEnded stillPersisting : Bool) : Bool :=
  paymentsSuspended f && periodEnded && stillPersisting

/-! ## Art. 32: restitution -/

/-- Source: Portaria 407/2015 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Restitution is due on confirmed withdrawal,
revocation, undue receipt or unjustified support. -/
def restitutionDue (withdrawal revocation undue unjustified : Bool) : Bool :=
  withdrawal || revocation || undue || unjustified

/-- Source: Portaria 407/2015 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Restitution first by set-off against
credits already determined under the Fund; returns (set-off, remainder to be repaid). -/
def restitutionSplit (owed creditsAvailable : Cents) : Cents × Cents :=
  let s := if creditsAvailable < owed then max creditsAvailable 0 else owed
  (s, owed - s)

/-- Source: Portaria 407/2015 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Last day of the 30-calendar-day voluntary
repayment period after notification. -/
def voluntaryRepaymentEnd (notified : Date) : Date := notified.addDays 30

/-- Source: Portaria 407/2015 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Date from which interest (at the rate for
tax debts, a parameter) is counted: after the 30-day period, or from notification of the decision in case of
revocation. -/
def interestStart (notified : Date) (revocation : Bool) : Date :=
  if revocation then notified else (voluntaryRepaymentEnd notified).addDays 1

/-- Source: Portaria 407/2015 [corpo] art. 32 n.º 4 (vigor 1900-01-01). A certificate is sent to the tax office when
restitution is not made within the period. -/
def certificateIssued (notified : Date) (repaid : Option Date) : Bool :=
  match repaid with
  | none => true
  | some r => decide (voluntaryRepaymentEnd notified < r)

theorem art32_revocation_interest_earlier :
    interestStart ⟨2017, 3, 1⟩ true < interestStart ⟨2017, 3, 1⟩ false := by decide

theorem restitutionSplit_sums (owed credits : Cents) :
    (restitutionSplit owed credits).1 + (restitutionSplit owed credits).2 = owed := by
  unfold restitutionSplit; split <;> dsimp only <;> rw [Int.add_comm, Int.sub_add_cancel]

/-! ## Art. 36: deadlines -/

/-- Source: Portaria 407/2015 [corpo] art. 36 n.º 2 b) (vigor 1900-01-01). Look-ahead bound for rolling a deadline
to the next open day. -/
def rollFuel : Nat := 31

/-- Source: Portaria 407/2015 [corpo] art. 36 n.º 2 b) (vigor 1900-01-01). If the last day falls on a day the
service is closed, it moves to the next open day. -/
def rollForward (isOpen : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if isOpen d then d else rollForward isOpen n (d.addDays 1)

/-- Source: Portaria 407/2015 [corpo] art. 36 n.º 2 a) (vigor 1900-01-01). Last day of a `k`-day period from an
event: the event day is not counted, then the n.º 2 b) roll-forward applies. -/
def deadlineEnd (isOpen : Date → Bool) (event : Date) (k : Nat) : Date :=
  rollForward isOpen rollFuel (event.addDays k)

/-- Number of working days among the `n` days following `start`. -/
def workingDaysAfter (isWorking : Date → Bool) (start : Date) : Nat → Nat
  | 0 => 0
  | n + 1 => workingDaysAfter isWorking start n + if isWorking (start.addDays (n + 1)) then 1 else 0

/-- Source: Portaria 407/2015 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Absent a special deadline, the Authority
fixes it, with at least five working days. -/
def authorityDeadlineValid (isWorking : Date → Bool) (start lastDay : Date) : Bool :=
  decide (start < lastDay) &&
  decide (5 ≤ workingDaysAfter isWorking start (lastDay.toDays - start.toDays))

/-- How a non-electronic act is performed (36 n.º 3). -/
inductive Delivery
  | electronic (on : Date)
  | inPerson (on : Date) (minuteOfDay : Nat)
  | registeredPost (postedOn : Date)

/-- Source: Portaria 407/2015 [corpo] art. 36 n.º 3 (vigor 1900-01-01). Acts not submitted electronically must be
done before the Authority by 18:00, or sent by registered post, in both cases by the last day of the period. -/
def actInTime (lastDay : Date) : Delivery → Bool
  | .electronic d => decide (d ≤ lastDay)
  | .inPerson d minute => decide (d ≤ lastDay) && (decide (d < lastDay) || decide (minute ≤ 18 * 60))
  | .registeredPost d => decide (d ≤ lastDay)

/-- On an open last day there is no shift. -/
theorem deadlineEnd_open (isOpen : Date → Bool) (e : Date) (k : Nat) (h : isOpen (e.addDays k) = true) :
    deadlineEnd isOpen e k = e.addDays k := by
  simp [deadlineEnd, rollFuel, rollForward, h]

/-- A 15-day period notified on Thursday 2016-01-07 ends Friday 22nd if every weekday is open; ending on a Saturday
(notified Thursday 2016-01-07, 16 days) it moves to Monday 2016-01-25. -/
example :
    deadlineEnd (fun d => decide (d.weekday < 5)) ⟨2016, 1, 7⟩ 15 = ⟨2016, 1, 22⟩ ∧
    deadlineEnd (fun d => decide (d.weekday < 5)) ⟨2016, 1, 7⟩ 16 = ⟨2016, 1, 25⟩ := by decide +kernel

end Law.Acts.Portaria_407_2015.P007
