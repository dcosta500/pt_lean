import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 133/1988 (restituição de prestações de segurança social indevidamente pagas), batch 007

## Articles formalized
* [corpo] 4-A: 10 working days to report facts that alter, suspend or end a benefit, unless the benefit's own
  regime fixes another period.
* [corpo] 4-B: reversal (estorno) of transfers made after the month of the beneficiary's death, by debit of the
  credited account, only in the three months following the month of official knowledge of the death.
* [corpo] 5: the three steps after an undue concession (suspension, hearing, interpelação), the five-year
  extinction of the debt of a deceased debtor without estate (recognised by the head of the body), and the
  suspension of the interpelação while income < RMMG (n.º 6-7).
* [corpo] 7: 30 days to repay from the interpelação, instalment request within that period, authorisation
  (unequivocal reasons, ≤ 150 months and the despacho's ceiling, whole non-coercive debt), acceleration on one
  missed instalment, no default interest outside coercive collection, suspension of the plan while income < RMMG.
* [corpo] 8: when compensation is allowed (same holder, n.º 4, n.º 6), the 1/3 cap (n.º 2), the guaranteed floor
  (RMMG or IAS, or the benefit if lower, n.º 3), false declarations (n.º 7), the n.º 8-9 full compensation during
  concession, and the n.º 5 imputation of undue payments on the death grant / survivor pension.
* [corpo] 11: coercive collection when compensation jeopardises repayment and the total exceeds 50 €; the
  certificate contents; the n.º 3 bar during concession unless false declarations.
* [corpo] 13: five-year prescription from the interpelação, extended by suspended days (n.º 2 a)/b)), and the
  administrative declaration of prescription of the non-compensated part of the art. 11 n.º 3 debts.
* [corpo] 16: one-year annulment period, its start (emission, judicial decision, knowledge of fraud, change of
  declarative elements) and the first-payment fallback date (n.º 3).

## Modelling choices and readings
* Money in cents (`Cents`); RMMG and IAS are parameters. 8 n.º 2 "até 1/3": integer division (floor); the text does
  not say how to round.
* Periods given as elapsed days / working days are inputs: the act does not say how to count them
  (4-A says "dias úteis"; 7 n.º 1 says only "30 dias"). Years are added on the calendar
  (`addYears`; 29 February not treated) and last until 24:00 of the corresponding day (Código
  Civil, art. 279 c)). In 13, where days of suspension are added to them, five years from 29
  February end on 28 February (`Law.Prazos.addMonths`).
* 13: the end, with the days of suspension added, passes from a Sunday or holiday to the next
  working day (Código Civil, arts. 279 e) and 296, `passaFim`). The other reading: a prescription is
  a duration, and its end does not pass.
* 4-B n.º 2 "nos três meses seguintes ao mês do conhecimento": reading A (months k+1..k+3, literal "seguintes")
  vs reading B (also month k); `estorno_readings_differ` shows they differ exactly in the month of knowledge.
* 5 n.º 4-5: the extinction occurs by law after five years; n.º 5's decision only recognises it, so both are kept
  (`debtExtinct`, `extinctionRecognised`).
* 8 n.º 2 "sem prejuízo do disposto nos números seguintes": the n.º 8-9 full compensation during concession and
  the n.º 7 false-declaration case override the 1/3 cap; the debtor's express authorisation lifts the cap but not the
  n.º 3 floor. 8 n.º 7 "Os limites" is read as the 1/3 cap and the n.º 3 floor (replaced by the IAS), not the n.º 4
  and n.º 6 prohibitions. `third_cap_vs_full_compensation` shows the two regimes differ.
* 16 n.º 1: when there is a judicial decision revealing the illegality, the year runs from it; otherwise from
  emission; n.º 2 a) (fraud) takes precedence over b). `fraud_no_outer_limit`: under n.º 2 a) there is no outer limit
  counted from emission (a design choice, not a finding).
* Notes: 8 n.º 7 floor (IAS) is never lower than the n.º 3 b) floor (`false_decl_floor_other_not_lower`), so for
  non-earnings benefits n.º 7 only removes the 1/3 cap. 4-B covers only payments made after the month of death.

## Findings
* `plan_suspended_prescription_not_suspended_if_not_complied`: depends on the reading. Art. 7
  n.º 7 suspends the instalment plan while the debtor's income is below the RMMG. Art. 13 n.º 2
  suspends the prescription (a) when the instalments were authorised, «enquanto se mantiver o seu
  cumprimento», and (b) while the income is below the amounts of art. 8 n.º 3, which for benefits
  that do not replace earnings are the IAS, or the benefit if lower. Take a debtor on such a
  benefit with IAS ≤ income < RMMG, which needs IAS < RMMG, a fact about the parameters. If a
  suspended plan is not being complied with, the plan stops and the five years keep running,
  unless a general cause of suspension or interruption applies (n.º 2 keeps «causas gerais», not
  modelled). If a debtor who owes no instalment during the suspension still complies, a) keeps the
  prescription suspended and there is no gap; art. 7 n.º 5 supports this, since it only takes «A
  falta de pagamento de uma das prestações mensais» as a breach.

## Left out
* 5 n.º 2-3 (identifying the third parties responsible, rectifications) and 11 n.º 2 beyond the list of contents
  are procedural; 16 does not say what follows annulment.
-/

namespace Law.Acts.DL_133_1988.P007

open Law

/-! ## Art. 4-A -/

/-- Source: DL 133/1988 [corpo] art. 4-A (vigor 2019-06-15). Reporting period in working days: 10, unless the benefit's own regime fixes another. -/
def reportingPeriod (ownRegime : Option Nat) : Nat := ownRegime.getD 10

/-- Source: DL 133/1988 [corpo] art. 4-A (vigor 2019-06-15). A change of circumstances is reported on time if within the reporting period (working days elapsed since the fact). -/
def reportedOnTime (ownRegime : Option Nat) (workingDaysElapsed : Nat) : Bool :=
  decide (workingDaysElapsed ≤ reportingPeriod ownRegime)

/-! ## Art. 4-B -/

/-- Absolute month index of a date. -/
def monthIdx (t : Date) : Nat := t.y * 12 + t.m

/-- Source: DL 133/1988 [corpo] art. 4-B n.º 1-2 (vigor 2020-04-01). Reading A: estorno by debit of the credited account of a transfer made after the month of death, in the three months following the month of official knowledge. -/
def estornoAllowedA (byTransfer debitSameAccount : Bool) (death payment knowledge now : Date) : Bool :=
  byTransfer && debitSameAccount && decide (monthIdx death < monthIdx payment) &&
    decide (monthIdx knowledge < monthIdx now) && decide (monthIdx now ≤ monthIdx knowledge + 3)

/-- Source: DL 133/1988 [corpo] art. 4-B n.º 2 (vigor 2020-04-01). Reading B: the window also includes the month of knowledge itself. -/
def estornoAllowedB (byTransfer debitSameAccount : Bool) (death payment knowledge now : Date) : Bool :=
  byTransfer && debitSameAccount && decide (monthIdx death < monthIdx payment) &&
    decide (monthIdx knowledge ≤ monthIdx now) && decide (monthIdx now ≤ monthIdx knowledge + 3)

/-- The two readings differ exactly when the estorno is attempted in the month of knowledge. -/
theorem estorno_readings_differ (bt ds : Bool) (death payment knowledge now : Date) :
    estornoAllowedA bt ds death payment knowledge now ≠ estornoAllowedB bt ds death payment knowledge now →
    monthIdx now = monthIdx knowledge := by
  unfold estornoAllowedA estornoAllowedB
  intro h
  by_cases h1 : monthIdx knowledge < monthIdx now
  · have h2 : monthIdx knowledge ≤ monthIdx now := Nat.le_of_lt h1
    simp [h1, h2] at h
  · by_cases h3 : monthIdx knowledge ≤ monthIdx now
    · omega
    · have h4 : ¬ monthIdx knowledge < monthIdx now := h1
      simp [h4, h3] at h

/-! ## Art. 5 -/

/-- Source: DL 133/1988 [corpo] art. 5 n.º 1 (vigor 2024-02-01). Once an undue concession is verified, the services must suspend payment, notify for the hearing and interpelar the responsible persons (with amounts and forms of repayment). -/
structure Art5Steps where
  paymentSuspended : Bool
  hearingNotified : Bool
  interpelacaoWithAmountsAndForms : Bool

/-- Source: DL 133/1988 [corpo] art. 5 n.º 1 (vigor 2024-02-01). Compliance with the three mandatory steps; n.º 6 suspends only step c). -/
def art5Compliant (undueVerified interpelacaoSuspended : Bool) (s : Art5Steps) : Bool :=
  !undueVerified || (s.paymentSuspended && s.hearingNotified &&
    (interpelacaoSuspended || s.interpelacaoWithAmountsAndForms))

/-- `k` calendar years after `t` (29 February not adjusted). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 133/1988 [corpo] art. 5 n.º 4 (vigor 2024-02-01). The debt of a deceased
responsible person without estate is extinguished five years after death.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def debtExtinct (debtorDied noEstate : Bool) (death today : Date) : Bool :=
  debtorDied && noEstate && decide (addYears death 5 < today)

/-- Death on 10 March 2020: the debt is extinguished on 11 March 2025. -/
example :
    debtExtinct true true ⟨2020, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    debtExtinct true true ⟨2020, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide

/-- Source: DL 133/1988 [corpo] art. 5 n.º 5 (vigor 2024-02-01). The extinction is recognised by decision of the head of the awarding body. -/
def extinctionRecognised (debtorDied noEstate headDecision : Bool) (death today : Date) : Bool :=
  debtExtinct debtorDied noEstate death today && headDecision

/-- Source: DL 133/1988 [corpo] art. 5 n.º 6-7 (vigor 2024-02-01). The interpelação is suspended while monthly income < RMMG, unless the debtor wants to pay or has assets beyond those known (family home excluded). Also: DL 133/1988 [corpo] art. 7 n.º 7-8 (vigor 2024-02-01), same test for the instalment plan. -/
def lowIncomeSuspension (income rmmg : Cents) (wantsToPay hasUnknownAssets : Bool) : Bool :=
  decide (income < rmmg) && !wantsToPay && !hasUnknownAssets

/-! ## Art. 7 -/

/-- Source: DL 133/1988 [corpo] art. 7 n.º 1-2 (vigor 2024-02-01). Direct repayment and any instalment request are due within 30 days of the interpelação. -/
def withinRepaymentPeriod (daysSinceInterpelacao : Nat) : Bool := decide (daysSinceInterpelacao ≤ 30)

/-- Source: DL 133/1988 [corpo] art. 7 n.º 3 (vigor 2024-02-01). Absolute ceiling on the number of monthly instalments. -/
def maxInstalments : Nat := 150

/-- Source: DL 133/1988 [corpo] art. 7 n.º 2-4 (vigor 2024-02-01). An instalment plan may be authorised when timely and reasoned, the reasons are unequivocally acceptable, the term is within 150 months and the despacho's ceiling for that debt, and it covers the whole debt not sent to coercive collection. -/
def planAuthorisable (daysSinceInterpelacao : Nat) (reasonedRequest unequivocalReasons : Bool)
    (months despachoCeiling : Nat) (planAmount nonCoerciveDebt : Cents) : Bool :=
  withinRepaymentPeriod daysSinceInterpelacao && reasonedRequest && unequivocalReasons &&
    decide (months ≤ maxInstalments) && decide (months ≤ despachoCeiling) &&
    decide (planAmount = nonCoerciveDebt)

/-- Source: DL 133/1988 [corpo] art. 7 n.º 5 (vigor 2024-02-01). Amount immediately due: one missed instalment accelerates all remaining ones. -/
def amountDueNow (missedOne : Bool) (currentInstalment remaining : Cents) : Cents :=
  if missedOne then remaining else currentInstalment

/-- Source: DL 133/1988 [corpo] art. 7 n.º 6 (vigor 2024-02-01). Default interest applies only to debts in coercive collection. -/
def defaultInterestApplies (inCoerciveCollection : Bool) : Bool := inCoerciveCollection

/-- Source: DL 133/1988 [corpo] art. 7 n.º 7-8 (vigor 2024-02-01). The instalment plan is suspended under the low-income test. -/
def planSuspended (income rmmg : Cents) (wantsToPay hasUnknownAssets : Bool) : Bool :=
  lowIncomeSuspension income rmmg wantsToPay hasUnknownAssets

/-- No plan can exceed 150 months, whatever the despacho fixes. -/
theorem plan_term_le_150 (d : Nat) (r u : Bool) (m c : Nat) (a b : Cents) :
    planAuthorisable d r u m c a b = true → m ≤ 150 := by
  simp [planAuthorisable, maxInstalments]
  intros; omega

/-! ## Art. 8 -/

/-- Source: DL 133/1988 [corpo] art. 8 n.º 3 (vigor 2024-02-01). a) benefits compensating loss of earnings; b) the others. -/
inductive BenefitKind | earningsReplacement | other
  deriving DecidableEq, Repr

/-- Source: DL 133/1988 [corpo] art. 8 n.º 1, 4, 6 (vigor 2024-02-01). Compensation needs the same holder of debt and credit; subsistence-minimum benefits only for their own undue payment; never with relatives' benefits arising from the beneficiary's death. -/
def compensable (sameHolder subsistenceMinimum ownUndue survivorFromDeath : Bool) : Bool :=
  sameHolder && (!subsistenceMinimum || ownUndue) && !survivorFromDeath

/-- Source: DL 133/1988 [corpo] art. 8 n.º 3, 7 (vigor 2024-02-01). Monthly amount that must remain: min(RMMG, benefit) for a), min(IAS, benefit) for b); with false declarations, the IAS. -/
def guaranteedFloor (k : BenefitKind) (falseDecl : Bool) (rmmg ias benefit : Cents) : Cents :=
  if falseDecl then ias
  else match k with
    | .earningsReplacement => min rmmg benefit
    | .other => min ias benefit

/-- Source: DL 133/1988 [corpo] art. 8 n.º 2, 3, 7, 8, 9 (vigor 2024-02-01). Monthly deduction: at most 1/3 of the benefit (lifted by express authorisation, false declarations, or n.º 8-9 compensation during concession), never below the guaranteed floor, never above the debt. -/
def monthlyDeduction (compensationAllowed : Bool) (k : BenefitKind)
    (falseDecl duringConcession debtorAuthorisesMore : Bool) (rmmg ias benefit debt : Cents) : Cents :=
  if !compensationAllowed then 0 else
  let room := max 0 (benefit - guaranteedFloor k falseDecl rmmg ias benefit)
  let cap := if falseDecl || duringConcession || debtorAuthorisesMore then room else min room (benefit / 3)
  max 0 (min debt cap)

/-- The deduction never eats into the guaranteed floor. -/
theorem deduction_respects_floor (ok : Bool) (k : BenefitKind) (f c a : Bool) (rmmg ias b d : Cents) :
    monthlyDeduction ok k f c a rmmg ias b d ≤ max 0 (b - guaranteedFloor k f rmmg ias b) := by
  unfold monthlyDeduction
  cases ok <;> simp only [Bool.not_false, Bool.not_true, if_true] <;> simp only [Cents] at *
  · omega
  · split <;> omega

/-- The n.º 2 cap and the n.º 9 full compensation give different deductions (benefit 900 €, IAS 500 €, debt 1 000 €). -/
theorem third_cap_vs_full_compensation :
    monthlyDeduction true .other false false false 82000 50000 90000 100000 = 30000 ∧
    monthlyDeduction true .other false true false 82000 50000 90000 100000 = 40000 := by
  decide

/-- For non-earnings benefits, the n.º 7 IAS floor is never lower than the n.º 3 b) floor. -/
theorem false_decl_floor_other_not_lower (rmmg ias b : Cents) :
    guaranteedFloor .other false rmmg ias b ≤ guaranteedFloor .other true rmmg ias b := by
  show min ias b ≤ ias
  exact Int.min_le_left _ _

/-- Source: DL 133/1988 [corpo] art. 8 n.º 5 (vigor 2024-02-01). Undue payments received by relatives entitled to death grant / survivor pension count as advance payment: (remaining entitlement, remaining debt). -/
def imputeOnSurvivorBenefit (unknownDeath entitled : Bool) (undue entitlement : Cents) : Cents × Cents :=
  if unknownDeath && entitled then (max 0 (entitlement - undue), max 0 (undue - entitlement))
  else (entitlement, undue)

/-! ## Art. 11 -/

/-- Source: DL 133/1988 [corpo] art. 11 n.º 1 (vigor 2024-02-01). Threshold above which coercive collection is due: 50 €. -/
def coerciveThreshold : Cents := 5000

/-- Source: DL 133/1988 [corpo] art. 11 n.º 1, 3 (vigor 2024-02-01). Coercive collection is due when compensation jeopardises repayment and the total exceeds 50 €; family-charge and subsistence-minimum debts are excluded during concession unless granted on false declarations. -/
def coerciveCollection (compensationJeopardises familyOrSubsistence duringConcession falseDecl : Bool)
    (total : Cents) : Bool :=
  compensationJeopardises && decide (coerciveThreshold < total) &&
    (!(familyOrSubsistence && duringConcession) || falseDecl)

/-- Source: DL 133/1988 [corpo] art. 11 n.º 2 (vigor 2024-02-01). The authenticated certificate must identify the debtor fully and state amounts, periods and grounds. -/
def certificateComplete (debtorId amounts periods grounds : Bool) : Bool :=
  debtorId && amounts && periods && grounds

/-- Exactly 50 € never triggers coercive collection. -/
theorem fifty_euros_not_coercible (a b c d : Bool) : coerciveCollection a b c d 5000 = false := by
  simp [coerciveCollection, coerciveThreshold]

/-! ## Art. 13 -/

/-- Source: DL 133/1988 [corpo] art. 13 n.º 2 (vigor 2024-02-01). Special suspension on a given day: authorised plan being complied with, or income below the art. 8 n.º 3 amount for the case. -/
def prescriptionSuspendedOn (planAuthorised planComplied : Bool) (k : BenefitKind)
    (rmmg ias benefit income : Cents) : Bool :=
  (planAuthorised && planComplied) || decide (income < guaranteedFloor k false rmmg ias benefit)

/-- Source: DL 133/1988 [corpo] art. 13 n.º 1-2 (vigor 2024-02-01). Prescribed when five years
from the interpelação, plus the days of suspension, have elapsed, the end passed from a Sunday or
holiday.

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day, or of the next working day. -/
def prescribed (interpelacao today : Date) (suspendedDays : Nat) : Bool :=
  decide (Law.Prazos.passaFim
    (Date.ofDays ((Law.Prazos.addMonths interpelacao 60).toDays + suspendedDays)) < today)

/-- Interpelação on 10 March 2020: the last day is 10 March 2025, or the 20th with ten days of
suspension. -/
example :
    prescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 10⟩ 0 = false ∧
    prescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 11⟩ 0 = true ∧
    prescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 20⟩ 10 = false ∧
    prescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 21⟩ 10 = true := by
  decide +kernel

/-- Sunday, 8 March 2026, is the end of five years from 8 March 2021, and also of five years from
1 March 2021 with seven days of suspension: Monday the 9th is still in time. -/
example :
    [9, 10].map (fun d => prescribed ⟨2021, 3, 8⟩ ⟨2026, 3, d⟩ 0) = [false, true] ∧
    [9, 10].map (fun d => prescribed ⟨2021, 3, 1⟩ ⟨2026, 3, d⟩ 7) = [false, true] := by
  decide +kernel

/-- Source: DL 133/1988 [corpo] art. 13 n.º 3 (vigor 2024-02-01). Art. 11 n.º 3 debts: the non-compensated part is declared prescribed administratively once the period has run. -/
def adminPrescribedPart (isArt11n3Debt : Bool) (interpelacao today : Date) (suspendedDays : Nat)
    (debt compensated : Cents) : Cents :=
  if isArt11n3Debt && prescribed interpelacao today suspendedDays then max 0 (debt - compensated) else 0

/-- **Finding (depends on the reading).** For a debtor on a non-earnings benefit with IAS ≤ income
< RMMG the plan is suspended (art. 7 n.º 7) and, if a suspended plan is not «cumprimento» (the
`false` below), no cause of art. 13 n.º 2 applies. If it is, a) applies. -/
theorem plan_suspended_prescription_not_suspended_if_not_complied (rmmg ias benefit income : Cents)
    (h1 : ias ≤ income) (h2 : income < rmmg) :
    planSuspended income rmmg false false = true ∧
    prescriptionSuspendedOn true false .other rmmg ias benefit income = false := by
  have h3 : ¬ income < min ias benefit := by simp only [Cents] at *; omega
  refine ⟨?_, ?_⟩
  · simp [planSuspended, lowIncomeSuspension, h2]
  · simp [prescriptionSuspendedOn, guaranteedFloor, h3]

/-! ## Art. 16 -/

/-- Source: DL 133/1988 [corpo] art. 16 n.º 3 (vigor 2024-02-01). Date of the act: its stated date, or else the first payment. -/
def actDate (statedDate : Option Date) (firstPayment : Date) : Date := statedDate.getD firstPayment

/-- Source: DL 133/1988 [corpo] art. 16 n.º 1-2 (vigor 2024-02-01). Start of the annulment year: knowledge of fraud (a), date of change of declarative elements (b), judicial decision, or emission. -/
def annulmentStart (emission : Date) (judicial fraudKnowledge declChange : Option Date) : Date :=
  match fraudKnowledge, declChange, judicial with
  | some f, _, _ => f
  | none, some c, _ => c
  | none, none, some j => j
  | none, none, none => emission

/-- Source: DL 133/1988 [corpo] art. 16 n.º 1 (vigor 2024-02-01). An illegal award is annullable within one year of the start date. -/
def annullable (emission : Date) (judicial fraudKnowledge declChange : Option Date) (today : Date) : Bool :=
  decide (today ≤ addYears (annulmentStart emission judicial fraudKnowledge declChange) 1)

/-- Under n.º 2 a) there is no outer limit counted from emission: any later date is reachable. -/
theorem fraud_no_outer_limit (emission today : Date) (j c : Option Date) :
    annullable emission j (some today) c today = true := by
  simp only [annullable, annulmentStart, addYears, decide_eq_true_eq]
  show Date.key today ≤ Date.key ⟨today.y + 1, today.m, today.d⟩
  simp only [Date.key]
  omega

end Law.Acts.DL_133_1988.P007
