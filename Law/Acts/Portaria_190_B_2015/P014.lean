import Law.Common

/-!
# Portaria 190-B/2015 (POAPMC / FEAC regulation) — batch 014

## Articles formalized ([anexo])
91 (transitional period): n.º 1 optional application of the PCACC rules to operations started before entry into
force; n.º 2 eligibility of measure-1 expenses incurred before approval of the application, from 1 December 2013,
without the time window of art. 58 n.º 3 / art. 72 n.º 7; n.º 3 limit to applications submitted up to
31 December 2015.

## Modelling choices and readings
* Art. 91 n.º 1: whether the PCACC rule contradicts EU FEAC rules or the Commission decision is a judgment, so it
  is a `Bool` input; the rule is a permission ("podem"), so the result is "PCACC rules may be applied".
* The ordinary window of art. 58 n.º 3 and art. 72 n.º 7 (both read from the DB, same wording: 60 working days
  before submission to 45 working days after conclusion) is defined locally. Working-day counts depend on the
  holiday calendar, so they are inputs (`wdBeforeSubmission`, `wdAfterConclusion`, 0 when on the other side).
  Extensions under art. 58 n.º 4-5 / art. 72 n.º 8-9 are a `Bool` input.
* Art. 91 n.º 2 is a permission added to the ordinary rule ("podem ser consideradas elegíveis"): an expense is
  eligible if the ordinary window admits it, or if the transitional conditions hold.
* "a partir de 1 de dezembro de 2013" read inclusively.

## Notes (not findings)
* Art. 91 n.º 2 disapplies art. 58 n.º 3 / art. 72 n.º 7 as a whole, including the 45-working-day end bound.
  This opens nothing: n.º 2 only covers expenses made before approval of the application, and approval precedes
  conclusion of the operation, so the end bound could not bite on those expenses (`transitional_before_conclusion`).
* The transitional rule has spent effect (applications up to 2015-12-31) but is still a rule; formalized.

## Left out
Which operations are "medida 1" (a `Bool` input), and the content of the PCACC rules.
-/

namespace Law.Acts.Portaria_190_B_2015.P014

open Law

/-- Source: Portaria 190-B/2015 [anexo] art. 91 n.º 1 (vigor 1900-01-01). PCACC rules may apply to an operation
started before entry into force, within a POAPMC application, insofar as they do not contradict EU FEAC rules
or the Commission decision approving the POAPMC. -/
def pcaccRulesMayApply (startedBeforeEntryIntoForce inPOAPMCApplication
    contradictsFEACRulesOrDecision : Bool) : Bool :=
  startedBeforeEntryIntoForce && inPOAPMCApplication && !contradictsFEACRulesOrDecision

/-- Source: Portaria 190-B/2015 [anexo] art. 58 n.º 3 (vigor 2019-07-11). Ordinary eligibility window: from 60
working days before submission to 45 working days after conclusion of the operation (art. 72 n.º 7 identical). -/
def ordinaryWindowOk (wdBeforeSubmission wdAfterConclusion : Nat) (extensionAuthorised : Bool) : Bool :=
  extensionAuthorised || (wdBeforeSubmission ≤ 60 && wdAfterConclusion ≤ 45)

/-- Source: Portaria 190-B/2015 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Earliest date of a transitionally
eligible expense: 1 December 2013. -/
def transitionalStart : Date := ⟨2013, 12, 1⟩

/-- Source: Portaria 190-B/2015 [anexo] art. 91 n.º 3 (vigor 1900-01-01). Last submission date of applications
to which n.º 2 applies: 31 December 2015. -/
def transitionalSubmissionDeadline : Date := ⟨2015, 12, 31⟩

/-- Facts of one expense. -/
structure Expense where
  measure1 : Bool
  date : Date
  approval : Date
  submission : Date
  wdBeforeSubmission : Nat
  wdAfterConclusion : Nat
  extensionAuthorised : Bool

/-- Source: Portaria 190-B/2015 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Source: Portaria 190-B/2015 [anexo]
art. 91 n.º 3 (vigor 1900-01-01). Transitional eligibility: measure 1, incurred before approval, on or after
2013-12-01, application submitted by 2015-12-31; the art. 58 n.º 3 / 72 n.º 7 window is not applied. -/
def transitionallyEligible (e : Expense) : Bool :=
  e.measure1 && decide (e.date < e.approval) && decide (transitionalStart ≤ e.date)
    && decide (e.submission ≤ transitionalSubmissionDeadline)

/-- Source: Portaria 190-B/2015 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Time eligibility of an expense:
ordinary window, or the transitional permission. -/
def timeEligible (e : Expense) : Bool :=
  ordinaryWindowOk e.wdBeforeSubmission e.wdAfterConclusion e.extensionAuthorised || transitionallyEligible e

/-- The transitional rule removes the 60-working-day look-back: an expense any number of working days before
submission is eligible if the other n.º 2/3 conditions hold. -/
theorem transitional_no_lookback_limit (e : Expense) (h1 : e.measure1 = true) (h2 : e.date < e.approval)
    (h3 : transitionalStart ≤ e.date) (h4 : e.submission ≤ transitionalSubmissionDeadline) :
    timeEligible e = true := by
  simp [timeEligible, transitionallyEligible, h1, h2, h3, h4]

/-- Applications submitted after 2015-12-31 fall back to the ordinary window only (n.º 3). -/
theorem late_submission_ordinary_only (e : Expense)
    (h : transitionalSubmissionDeadline < e.submission) :
    timeEligible e = ordinaryWindowOk e.wdBeforeSubmission e.wdAfterConclusion e.extensionAuthorised := by
  have : ¬ (e.submission ≤ transitionalSubmissionDeadline) := Nat.not_le.mpr h
  simp [timeEligible, transitionallyEligible, this]

/-- Expenses before 2013-12-01 never benefit from the transitional rule. -/
theorem before_start_not_transitional (e : Expense) (h : e.date < transitionalStart) :
    transitionallyEligible e = false := by
  have : ¬ (transitionalStart ≤ e.date) := Nat.not_le.mpr h
  simp [transitionallyEligible, this]

/-- Disapplying the whole art. 58 n.º 3 (end bound included) opens no gap after conclusion: a transitionally
eligible expense precedes approval, hence precedes conclusion whenever approval does. -/
theorem transitional_before_conclusion (e : Expense) (conclusion : Date)
    (hac : e.approval ≤ conclusion) (h : transitionallyEligible e = true) : e.date < conclusion := by
  simp [transitionallyEligible] at h
  obtain ⟨⟨⟨_, h2⟩, _⟩, _⟩ := h
  exact Nat.lt_of_lt_of_le h2 hac

end Law.Acts.Portaria_190_B_2015.P014
