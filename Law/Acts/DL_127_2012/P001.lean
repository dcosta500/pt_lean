import Law.Common

/-!
# DL 127/2012 (execução da LCPA): pagamentos em atraso, fundos disponíveis, compromissos

## Articles formalized
4 (pagamentos em atraso), 5 (fundos disponíveis), 7 (assunção de compromissos, n.ºs 1 to 3), 9 (despesas urgentes),
17 (declarações agregadas), 18 (plano de liquidação), 22 (multa mensal progressiva), 23 (norma transitória).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent (1 % = 1000, 0,5 % = 500). Fines are kept exact in units of 10⁻⁵ cent
  (`amount * rate`), the statute giving no rounding rule.
* Art. 4: the 30/60-day terms are those fixed by art. 5 n.os 1 to 3 of DL 62/2013, which is not in this batch; the
  applicable term is therefore an input (`term`). "Para além" is read as strictly more than `term` days.
* Art. 5: every component is an input already net of what has been committed or spent ("desde que não tenham sido
  comprometidos ou gastos"). The limit communicated by the Entidade Orçamental (n.º 4) is an optional cap on each of
  alíneas a), b), d) of n.º 1. The year-irrelevance of n.º 5 changes nothing in the sum and is only recorded.
* Art. 5 n.º 2: the condition on QREN transfers is read as: the payment requests were submitted on the platforms and
  the six-month correction rate was below 10 %. "Últimos seis meses" is an input fact (`correctionRate6m`).
* Art. 7: "5.º dia útil" is an input (business-day index within the month). n.º 3 nullity is the negation of the
  three cumulative conditions. n.os 4 to 6 (registers, verifying bodies, communication) are organisational and are not encoded.
* Art. 9: business days (n.º 1) and days (n.º 2) elapsed since the expense are inputs; when both n.os apply the
  statute does not say which governs, so two predicates are given and not combined.
* Art. 22 n.º 4: "perfaçam um montante igual ou superior a 500 €" is read as the monthly fine itself (the amount
  computed under n.º 3) reaching 500 €, not an accumulation over months.
* Art. 23: the start of the 45 days is not stated; it is read as the entry into force (input).

## Findings
None.

## Left out
Art. 3 (definitions of the persons concerned) is in the triage file. Art. 5 n.º 4 (who communicates), art. 7 n.os 4 to 6,
art. 17 n.º 3 (individual internal registers are kept regardless; not a decidable condition), art. 22 n.os 5 and 6 (competence and destination of fines) and art. 23 n.os 2, 5 are organisational.
-/

namespace Law.Acts.DL_127_2012.P001

open Law

/-- `omega` after unfolding the `Cents`/`Rate` abbreviations, which it does not see through. -/
local macro "omega'" : tactic => `(tactic| (first | omega | (simp only [Cents, Rate] at *; omega) | (simp only [Cents, Rate] at *)))

/-! ### Art. 4: pagamentos em atraso -/

/-- Facts about an account payable. -/
structure Payable where
  /-- Days elapsed since the due date count started (invoice term count). -/
  daysOutstanding : Nat
  /-- The 30- or 60-day term fixed under art. 5 n.os 1 to 3 of DL 62/2013. -/
  term : Nat
  /-- Subject of a judicial challenge with no final enforceable decision yet. -/
  underJudicialChallenge : Bool
  /-- Non-compliance is impossible because of an act attributable to the creditor. -/
  impossibleByCreditor : Bool
  /-- Covered by a payment agreement. -/
  underAgreement : Bool
  /-- Days elapsed within the agreed term (only relevant if `underAgreement`); `true` if payment is still within it. -/
  paidWithinAgreedTerm : Bool

/-- Source: DL 127/2012 [corpo] art. 4 n.º 1 (vigor 2026-09-10). An account payable outstanding for more than its 30/60-day term. -/
def beyondTerm (p : Payable) : Prop := p.term < p.daysOutstanding

instance (p : Payable) : Decidable (beyondTerm p) := by unfold beyondTerm; infer_instance

/-- Source: DL 127/2012 [corpo] art. 4 n.º 2 (vigor 2026-09-10). Excluded: judicially challenged amounts, impossibility due to the creditor, and agreed amounts paid within the agreed terms. -/
def excluded (p : Payable) : Prop :=
  p.underJudicialChallenge = true ∨ p.impossibleByCreditor = true ∨
  (p.underAgreement = true ∧ p.paidWithinAgreedTerm = true)

instance (p : Payable) : Decidable (excluded p) := by unfold excluded; infer_instance

/-- Source: DL 127/2012 [corpo] art. 4 n.os 1 and 2 (vigor 2026-09-10). Pagamento em atraso: beyond term and not excluded. -/
def isOverdue (p : Payable) : Prop := beyondTerm p ∧ ¬ excluded p

instance (p : Payable) : Decidable (isOverdue p) := by unfold isOverdue; infer_instance

/-- A payable with an agreement not honoured in time is not shielded by the agreement. -/
theorem agreement_only_shields_if_honoured (p : Payable) (h : beyondTerm p)
    (hj : p.underJudicialChallenge = false) (hc : p.impossibleByCreditor = false)
    (hp : p.paidWithinAgreedTerm = false) : isOverdue p := by
  unfold isOverdue excluded
  refine ⟨h, ?_⟩
  simp [hj, hc, hp]

/-! ### Art. 5: fundos disponíveis -/

/-- Components of the fundos disponíveis, each already net of amounts committed or spent. -/
structure Funds where
  /-- n.º 1 a): dotação corrigida líquida de cativos, next three months. -/
  dotacao : Cents
  /-- n.º 1 b): transfers/subsidies from the State Budget, next three months. -/
  transfersOE : Cents
  /-- n.º 1 c): own effective revenue collected or received as advance. -/
  ownRevenueCollected : Cents
  /-- n.º 1 d): forecast own revenue for the next three months, already corrected for the negative deviation. -/
  ownRevenueForecast : Cents
  /-- n.º 1 e): loan proceeds contracted under the law. -/
  loans : Cents
  /-- n.º 1 f): pending QREN / structural-programme transfers whose invoices are settled and certified or validated. -/
  qrenTransfers : Cents
  /-- n.º 1 f) with n.º 2: the requests were submitted on the programme platforms. -/
  qrenRequestsSubmitted : Bool
  /-- n.º 2: correction rate of the submitted requests in the last six months, milli-percent. -/
  correctionRate6m : Rate
  /-- n.º 1 g): other amounts authorised under art. 4 LCPA. -/
  otherAuthorised : Cents
  /-- n.º 3 a): carried-over balances whose use was authorised. -/
  carriedOverAuthorised : Cents
  /-- n.º 3 b): overdue receipts between LCPA art. 2 entities, if in the debtor's settlement plan for the payment month. -/
  overdueReceiptsInPlan : Cents
  /-- n.º 3 c): revenue from financial assets and other financial liabilities. -/
  financialAssetsRevenue : Cents
  /-- n.º 4: ceiling communicated by the Entidade Orçamental for a), b) and d), if any. -/
  ceiling : Option Cents

/-- Source: DL 127/2012 [corpo] art. 5 n.º 2 (vigor 2026-09-10). QREN transfers count only for requests submitted on the platforms when the beneficiary's six-month correction rate is not 10 % or more. -/
def qrenCounts (f : Funds) : Prop :=
  f.qrenRequestsSubmitted = true ∧ f.correctionRate6m < 10000

instance (f : Funds) : Decidable (qrenCounts f) := by unfold qrenCounts; infer_instance

/-- Source: DL 127/2012 [corpo] art. 5 n.º 4 (vigor 2026-09-10). Apply the communicated ceiling to an item of alíneas a), b), d) of n.º 1. -/
def capped (f : Funds) (x : Cents) : Cents :=
  match f.ceiling with
  | none => x
  | some c => if x ≤ c then x else c

/-- Source: DL 127/2012 [corpo] art. 5 n.os 1 and 3 (vigor 2026-09-10). Total fundos disponíveis: n.º 1 a) to g) plus n.º 3 a) to c), with the n.º 2 condition on f) and the n.º 4 ceiling on a), b), d) (each item capped). -/
def fundosDisponiveis (f : Funds) : Cents :=
  capped f f.dotacao + capped f f.transfersOE + f.ownRevenueCollected + capped f f.ownRevenueForecast
  + f.loans + (if qrenCounts f then f.qrenTransfers else 0) + f.otherAuthorised
  + f.carriedOverAuthorised + f.overdueReceiptsInPlan + f.financialAssetsRevenue

/-- The QREN item adds nothing when the six-month correction rate is 10 % or more. -/
theorem qren_excluded_at_ten_percent (f : Funds) (h : 10000 ≤ f.correctionRate6m) :
    fundosDisponiveis f = capped f f.dotacao + capped f f.transfersOE + f.ownRevenueCollected
      + capped f f.ownRevenueForecast + f.loans + f.otherAuthorised
      + f.carriedOverAuthorised + f.overdueReceiptsInPlan + f.financialAssetsRevenue := by
  have hn : ¬ qrenCounts f := by
    unfold qrenCounts
    intro h2
    have h3 : (f.correctionRate6m : Int) < 10000 := h2.2
    have h4 : (10000 : Int) ≤ f.correctionRate6m := h
    omega'
  unfold fundosDisponiveis
  rw [if_neg hn]
  omega'

/-- A communicated ceiling never raises an item of alíneas a), b), d). -/
theorem capped_le (f : Funds) (x : Cents) : capped f x ≤ x := by
  unfold capped
  cases f.ceiling with
  | none => exact Int.le_refl x
  | some c => dsimp only; split <;> omega'

/-! ### Art. 7: assunção de compromissos -/

/-- Source: DL 127/2012 [corpo] art. 7 n.º 1 (vigor 2026-09-10). The coordinating entity fixes the funds by the 5th business day of the month (`bd` = business-day index of the fixing). -/
def fundsFixedInTime (bd : Nat) : Prop := bd ≤ 5

instance (bd : Nat) : Decidable (fundsFixedInTime bd) := by unfold fundsFixedInTime; infer_instance

/-- Source: DL 127/2012 [corpo] art. 7 n.º 2 (vigor 2026-09-10). Commitments assumed cannot exceed the fundos disponíveis. -/
def withinFunds (commitments funds : Cents) : Prop := commitments ≤ funds

instance (c f : Cents) : Decidable (withinFunds c f) := by unfold withinFunds; infer_instance

/-- Preconditions of a commitment. -/
structure CommitmentChecks where
  /-- a): legal conformity and financial regularity verified. -/
  conformityVerified : Bool
  /-- b): registered in the budget-execution IT system. -/
  registered : Bool
  /-- c): valid sequential commitment number issued and reflected on the purchase order or equivalent. -/
  validSequentialNumber : Bool

/-- Source: DL 127/2012 [corpo] art. 7 n.º 3 (vigor 2026-09-10). A commitment may be assumed only if all three conditions a), b), c) have been met. -/
def mayAssume (k : CommitmentChecks) : Prop :=
  k.conformityVerified = true ∧ k.registered = true ∧ k.validSequentialNumber = true

instance (k : CommitmentChecks) : Decidable (mayAssume k) := by unfold mayAssume; infer_instance

/-- Source: DL 127/2012 [corpo] art. 7 n.º 3 (vigor 2026-09-10). A commitment assumed without all conditions is null ("sob pena da respetiva nulidade"). -/
def commitmentNull (assumed : Bool) (k : CommitmentChecks) : Prop := assumed = true ∧ ¬ mayAssume k

instance (a : Bool) (k : CommitmentChecks) : Decidable (commitmentNull a k) := by
  unfold commitmentNull; infer_instance

/-- Source: DL 127/2012 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Plan amounts for the period add to the commitments when testing against the funds. -/
def commitmentsWithPlan (commitments planAmount : Cents) : Cents := commitments + planAmount

/-- An entity compliant once the settlement plan is counted is compliant without it (plan amounts nonnegative). -/
theorem plan_only_tightens (commitments plan funds : Cents) (h : 0 ≤ plan)
    (hw : withinFunds (commitmentsWithPlan commitments plan) funds) : withinFunds commitments funds := by
  unfold withinFunds commitmentsWithPlan at *; omega'

/-! ### Art. 9: despesas urgentes e inadiáveis -/

/-- Source: DL 127/2012 [corpo] art. 9 n.º 1 (vigor 2015-06-03). Urgent, duly justified expenses of the same type whose monthly total (alone or jointly) is at most 10 000 €: commitment by the 5th business day after the expense. -/
def urgentSmallOk (justified : Bool) (monthlyTotal : Cents) (businessDaysAfterExpense : Nat) : Prop :=
  justified = true ∧ monthlyTotal ≤ 1000000 ∧ businessDaysAfterExpense ≤ 5

instance (j : Bool) (t : Cents) (d : Nat) : Decidable (urgentSmallOk j t d) := by
  unfold urgentSmallOk; infer_instance

/-- Source: DL 127/2012 [corpo] art. 9 n.º 2 (vigor 2015-06-03). Exceptional public interest or preservation of human life: commitment within 10 days after the expense. -/
def urgentExceptionalOk (exceptionalCase : Bool) (daysAfterExpense : Nat) : Prop :=
  exceptionalCase = true ∧ daysAfterExpense ≤ 10

instance (e : Bool) (d : Nat) : Decidable (urgentExceptionalOk e d) := by
  unfold urgentExceptionalOk; infer_instance

/-- The 10 000 € ceiling is inclusive: exactly 10 000 € qualifies, one cent more does not. -/
theorem urgent_ceiling_boundary :
    urgentSmallOk true 1000000 5 ∧ ¬ urgentSmallOk true 1000001 5 := by decide

/-! ### Art. 17: declarações agregadas -/

/-- A payment or receipt in arrears at 31 December of the previous year. -/
structure Arrear where
  /-- Value of the item, cents. -/
  value : Cents
  /-- The aggregated group is of one nature (same nature as the others aggregated). -/
  sameNature : Bool
  /-- The debtor or creditor is a natural person. -/
  counterpartyIsNaturalPerson : Bool
  /-- Between two entities of art. 2 LCPA. -/
  betweenArt2Entities : Bool

/-- Source: DL 127/2012 [corpo] art. 17 n.os 1 and 2 (vigor 1900-01-01). May be declared in aggregate if (same nature and individually below 5 000 €) or counterparty is a natural person; never for items between art. 2 LCPA entities. -/
def mayAggregate (a : Arrear) : Prop :=
  ¬ (a.betweenArt2Entities = true) ∧
  ((a.sameNature = true ∧ a.value < 500000) ∨ a.counterpartyIsNaturalPerson = true)

instance (a : Arrear) : Decidable (mayAggregate a) := by unfold mayAggregate; infer_instance

/-- Source: DL 127/2012 [corpo] art. 17 n.º 4 (vigor 1900-01-01). The AT informs local authorities within 30 days after entry into force. -/
def atInformedInTime (entryInForce informed : Date) : Prop :=
  entryInForce ≤ informed ∧ informed ≤ entryInForce.addDays 30

/-- Aggregation of an item between art. 2 entities is excluded even for a natural-person counterparty or small value. -/
theorem no_aggregate_between_entities (a : Arrear) (h : a.betweenArt2Entities = true) :
    ¬ mayAggregate a := by
  unfold mayAggregate; simp [h]

/-! ### Art. 18: plano de liquidação -/

/-- Source: DL 127/2012 [corpo] art. 18 n.os 2 and 3 (vigor 1900-01-01). Plan term in years: at most 5; up to 10 if 50 % of the debt is paid within 5 years and the entity has demonstrated that 5 years leads to breach of the LCPA. `paidWithin5` and `debt` in cents. -/
def planTermOk (years : Nat) (debt paidWithin5 : Cents) (demonstrated : Bool) : Prop :=
  years ≤ 5 ∨ (years ≤ 10 ∧ 2 * paidWithin5 ≥ debt ∧ demonstrated = true)

instance (y : Nat) (d p : Cents) (b : Bool) : Decidable (planTermOk y d p b) := by
  unfold planTermOk; infer_instance

/-- A term over 5 years is only allowed with the demonstration and half the debt paid within 5 years. -/
theorem long_plan_needs_conditions (y : Nat) (d p : Cents) (b : Bool) (hy : 5 < y)
    (h : planTermOk y d p b) : y ≤ 10 ∧ 2 * p ≥ d ∧ b = true := by
  unfold planTermOk at h
  rcases h with h | h
  · omega'
  · exact h

/-! ### Art. 22: multa mensal progressiva -/

/-- Source: DL 127/2012 [corpo] art. 22 n.º 3 (vigor 2015-06-03). Fine rate (milli-percent) for the `n`-th month (n ≥ 1) in which the increase persists: 1 % in the 1st month, plus 0,5 % each following month, capped at 3 %. -/
def fineRate (n : Nat) : Rate := if 1000 + 500 * ((n : Int) - 1) ≤ 3000 then 1000 + 500 * ((n : Int) - 1) else 3000

/-- Source: DL 127/2012 [corpo] art. 22 n.os 2 to 4 (vigor 2015-06-03). Monthly fine (units of 10⁻⁵ cent): rate applied to the increase over the lowest value since joining the programme; zero when below the 500 € minimum, which is read as applying to the monthly fine. -/
def monthlyFine (n : Nat) (increase : Cents) : Int :=
  if 0 < increase ∧ 50000 * 100000 ≤ increase * fineRate n then increase * fineRate n else 0

/-- The rate never exceeds 3 % and is 1 % in the first month. -/
theorem fineRate_bounds (n : Nat) (h : 1 ≤ n) : 1000 ≤ fineRate n ∧ fineRate n ≤ 3000 := by
  unfold fineRate; split <;> omega'

/-- The 3 % cap is reached exactly from the 5th month on: month 4 is 2,5 %, month 5 and later 3 %. -/
theorem fineRate_cap_from_fifth (n : Nat) (h : 5 ≤ n) : fineRate n = 3000 := by
  unfold fineRate; split <;> omega'

theorem fineRate_fourth : fineRate 4 = 2500 := by decide

/-- The rate is non-decreasing in the number of months. -/
theorem fineRate_mono (m n : Nat) (h : m ≤ n) : fineRate m ≤ fineRate n := by
  unfold fineRate; split <;> omega'

/-- Under the monthly-fine reading, an increase of 49 999 € in month 1 (1 %) yields a fine below 500 € and none is applied, while the same increase in month 5 (3 %) is fined. -/
theorem minimum_threshold_depends_on_month :
    monthlyFine 1 4000000 = 0 ∧ monthlyFine 5 4000000 ≠ 0 := by decide

/-! ### Art. 23: norma transitória -/

/-- Source: DL 127/2012 [corpo] art. 23 n.º 1 (vigor 2015-06-03). Entities have 45 consecutive days (from the entry into force, an input) to adapt or acquire IT systems. -/
def inTransitionalPeriod (entryInForce today : Date) : Prop :=
  entryInForce ≤ today ∧ today ≤ entryInForce.addDays 45

/-- Source: DL 127/2012 [corpo] art. 23 n.os 3 and 4 (vigor 2015-06-03). Culpa is presumed excluded for art. 11 LCPA purposes for commitments assumed up to the entry into force in disconformity with the procedural rules; also for entities in an assistance programme (PAEL or SNS debt programme) contracted by 30 September 2012. -/
def culpaPresumedExcluded (commitmentDate entryInForce : Date) (inProgramme : Bool) (contracted : Date) : Prop :=
  commitmentDate ≤ entryInForce ∨ (inProgramme = true ∧ contracted ≤ ⟨2012, 9, 30⟩)

/-- Source: DL 127/2012 [corpo] art. 23 n.º 6 (vigor 2015-06-03). For art. 16 LCPA, arrears dated 1 January to 21 February 2012 are added. -/
def addedArrearDate (d : Date) : Prop := (⟨2012, 1, 1⟩ : Date) ≤ d ∧ d ≤ ⟨2012, 2, 21⟩

instance (d : Date) : Decidable (addedArrearDate d) := by unfold addedArrearDate; infer_instance

/-- Source: DL 127/2012 [corpo] art. 23 n.º 7 (vigor 2015-06-03). For entities in the SNS debt programme, art. 16 LCPA is mandatory only after the programme ends. -/
def art16Mandatory (inSnsProgramme : Bool) (programmeEnded : Bool) : Prop :=
  inSnsProgramme = false ∨ programmeEnded = true

end Law.Acts.DL_127_2012.P001
