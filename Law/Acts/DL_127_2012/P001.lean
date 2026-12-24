import Law.Common
import Law.Prazos.Counting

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
  comprometidos ou gastos"). The year-irrelevance of n.º 5 changes nothing in the sum and is only
  recorded.
* Art. 5 n.º 4: "o limite máximo a considerar", in the singular, is read as one optional cap on the
  sum of alíneas a), b) and d) of n.º 1. In the other reading each alínea has its own limit, which
  would take three values.
* Art. 5 n.º 2: the condition on QREN transfers is read as: the payment requests were submitted on the platforms and
  the six-month correction rate was below 10 %. "Últimos seis meses" is an input fact (`correctionRate6m`).
* Art. 7: "5.º dia útil" is an input (business-day index within the month). n.º 3 nullity is the negation of the
  three cumulative conditions. It is stated "sem prejuízo [...] do disposto nos artigos 9.º e 10.º"
  (urgent expenses and petty cash), and a court may heal the nullity of a missing commitment number
  (LCPA art. 5 n.º 4: "pode ser sanada por decisão judicial"); `commitmentNull` covers neither. n.os
  4 to 6 (registers, verifying bodies, communication) are organisational and are not encoded.
* Art. 9: the business days (n.º 1) elapsed since the expense are an input; when both n.os apply the
  statute does not say which governs, so two predicates are given and not combined.
* Art. 9 n.º 2: "10 dias" says neither "úteis", as n.º 1 does, nor "seguidos", as art. 23 n.º 1
  does. Both readings are given (`Contagem`): consecutive days, with an end on a Sunday or holiday
  moved to the next open day (Código Civil art. 279 b) and e)), or business days (CPA art. 87 c)). A
  commitment assumed before the expense is in time.
* Art. 17 n.º 4: the 30 days run from the entry into force and not in a procedure, so they are
  counted by the Código Civil (art. 279). The text sets only an end: earlier information is in time.
* Art. 18 n.os 2 and 3: the plan runs between two dates, and the five and ten years end on the
  corresponding day (Código Civil art. 279 c)). They are lengths of a plan, so their end does not
  move to an open day.
* Art. 22 n.º 4: "perfaçam um montante igual ou superior a 500 €" is read as the monthly fine itself (the amount
  computed under n.º 3) reaching 500 €, not an accumulation over months.
* Art. 23: the start of the 45 days is not stated; it is read as the entry into force (input). They
  are the length of the transitional period, so their end does not move to an open day.
* Art. 23 n.º 4: "até ao início dos pagamentos previstos" is read as the last date of the
  commitments covered, as "até à data da entrada em vigor" is in n.º 3.
* Art. 23 n.º 5: only the authorisation «conferida mediante portaria de extensão de encargos»
  dispenses with the prior opinion. The act of exception, which is an authorisation of art. 11 n.º 1
  too, does not (`so_a_portaria_dispensa_parecer`).

## Findings
None.

## Left out
Art. 3 (definitions of the persons concerned) is in the triage file. Art. 5 n.º 4 (who
communicates), art. 7 n.os 4 to 6, art. 17 n.º 3 (individual internal registers are kept regardless;
not a decidable condition), art. 18 n.º 1 (who draws up the plan and what it lists), art. 22 n.os 5
and 6 (competence and destination of fines) and art. 23 n.º 2 are organisational. Art. 5 n.º 5
(the financial year is irrelevant) has no effect on the sum.
-/

namespace Law.Acts.DL_127_2012.P001

open Law
open Law.Prazos (Cal pt ccEnd cpaEnd addMonths)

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
  /-- n.º 4: limit communicated by the Entidade Orçamental for a), b) and d) together, if any. -/
  ceiling : Option Cents

/-- Source: DL 127/2012 [corpo] art. 5 n.º 2 (vigor 2026-09-10). QREN transfers count only for requests submitted on the platforms when the beneficiary's six-month correction rate is not 10 % or more. -/
def qrenCounts (f : Funds) : Prop :=
  f.qrenRequestsSubmitted = true ∧ f.correctionRate6m < 10000

instance (f : Funds) : Decidable (qrenCounts f) := by unfold qrenCounts; infer_instance

/-- Source: DL 127/2012 [corpo] art. 5 n.º 4 (vigor 2026-09-10). The amounts of alíneas a), b) and
d) of n.º 1 together, up to the limit communicated by the Entidade Orçamental, if any. -/
def fundosLimitados (f : Funds) : Cents :=
  let total := f.dotacao + f.transfersOE + f.ownRevenueForecast
  match f.ceiling with
  | none => total
  | some c => if total ≤ c then total else c

/-- Source: DL 127/2012 [corpo] art. 5 n.os 1 and 3 (vigor 2026-09-10). Total fundos disponíveis:
n.º 1 a) to g) plus n.º 3 a) to c), with the n.º 2 condition on f) and the n.º 4 limit on a), b) and
d). -/
def fundosDisponiveis (f : Funds) : Cents :=
  fundosLimitados f + f.ownRevenueCollected
  + f.loans + (if qrenCounts f then f.qrenTransfers else 0) + f.otherAuthorised
  + f.carriedOverAuthorised + f.overdueReceiptsInPlan + f.financialAssetsRevenue

/-- The QREN item adds nothing when the six-month correction rate is 10 % or more. -/
theorem qren_excluded_at_ten_percent (f : Funds) (h : 10000 ≤ f.correctionRate6m) :
    fundosDisponiveis f = fundosLimitados f + f.ownRevenueCollected
      + f.loans + f.otherAuthorised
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

/-- A communicated limit never raises the total of alíneas a), b) and d). -/
theorem fundosLimitados_le (f : Funds) :
    fundosLimitados f ≤ f.dotacao + f.transfersOE + f.ownRevenueForecast := by
  unfold fundosLimitados
  cases f.ceiling with
  | none => exact Int.le_refl _
  | some c => dsimp only; split <;> omega'

/-- The three alíneas together never pass the limit communicated. -/
theorem fundosLimitados_le_ceiling (f : Funds) (c : Cents) (h : f.ceiling = some c) :
    fundosLimitados f ≤ c := by
  unfold fundosLimitados
  rw [h]
  dsimp only
  split <;> omega'

/-- With a limit of 100 € and 100 € in each of the three alíneas, they count 100 €, not 300 €. -/
example (f : Funds) (ha : f.dotacao = 10000) (hb : f.transfersOE = 10000)
    (hd : f.ownRevenueForecast = 10000) (hc : f.ceiling = some 10000) :
    fundosLimitados f = 10000 := by
  simp [fundosLimitados, ha, hb, hd, hc]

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

/-- Source: DL 127/2012 [corpo] art. 7 n.º 3 (vigor 2026-09-10). A commitment assumed without all
conditions is null ("sob pena da respetiva nulidade"), outside arts. 9 and 10 and before any court
decision that heals it. -/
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

/-- The two ways to count days when the article does not say which. -/
inductive Contagem where
  /-- consecutive days (Código Civil art. 279) -/
  | civil
  /-- business days (CPA art. 87) -/
  | administrativa

/-- Source: DL 127/2012 [corpo] art. 9 n.º 2 (vigor 2015-06-03); DL 47344/1966 [anexo] art. 279 b)
and e) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c) and f) (vigor 1900-01-01). Last day to
assume the commitment: 10 days after the expense, in each count. -/
def urgentExceptionalEnd (C : Cal) : Contagem → Date → Nat
  | .civil, expense => ccEnd C expense.toDays 10
  | .administrativa, expense => cpaEnd C false expense.toDays 10

/-- Source: DL 127/2012 [corpo] art. 9 n.º 2 (vigor 2015-06-03). Exceptional public interest or
preservation of human life: commitment up to 10 days after the expense. -/
def urgentExceptionalOk (C : Cal) (r : Contagem) (exceptionalCase : Bool)
    (expense commitment : Date) : Prop :=
  exceptionalCase = true ∧ commitment.toDays ≤ urgentExceptionalEnd C r expense

instance (C : Cal) (r : Contagem) (e : Bool) (x c : Date) :
    Decidable (urgentExceptionalOk C r e x c) := by
  unfold urgentExceptionalOk; infer_instance

/-- Expense on Thursday 2026-03-05: the 10th day is Sunday 15, so Monday 16 is in time in both
counts. Tuesday 17 is in time only in business days, which end on Thursday 19. -/
theorem urgent_exceptional_readings :
    urgentExceptionalOk pt .civil true ⟨2026, 3, 5⟩ ⟨2026, 3, 16⟩ ∧
    ¬ urgentExceptionalOk pt .civil true ⟨2026, 3, 5⟩ ⟨2026, 3, 17⟩ ∧
    urgentExceptionalOk pt .administrativa true ⟨2026, 3, 5⟩ ⟨2026, 3, 19⟩ ∧
    ¬ urgentExceptionalOk pt .administrativa true ⟨2026, 3, 5⟩ ⟨2026, 3, 20⟩ := by
  decide +kernel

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

/-- Source: DL 127/2012 [corpo] art. 17 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
and e) (vigor 1900-01-01). The AT informs local authorities up to 30 days after the entry into
force. -/
def atInformedInTime (C : Cal) (entryInForce informed : Date) : Prop :=
  informed.toDays ≤ ccEnd C entryInForce.toDays 30

instance (C : Cal) (e i : Date) : Decidable (atInformedInTime C e i) := by
  unfold atInformedInTime; infer_instance

/-- In force since 2012-06-22 (art. 24): the 30th day is Sunday 2012-07-22, so the information is in
time up to Monday 23, and also when given on the day of publication. -/
theorem at_information_boundary :
    atInformedInTime pt ⟨2012, 6, 22⟩ ⟨2012, 6, 21⟩ ∧
    atInformedInTime pt ⟨2012, 6, 22⟩ ⟨2012, 7, 23⟩ ∧
    ¬ atInformedInTime pt ⟨2012, 6, 22⟩ ⟨2012, 7, 24⟩ := by
  decide +kernel

/-- Aggregation of an item between art. 2 entities is excluded even for a natural-person counterparty or small value. -/
theorem no_aggregate_between_entities (a : Arrear) (h : a.betweenArt2Entities = true) :
    ¬ mayAggregate a := by
  unfold mayAggregate; simp [h]

/-! ### Art. 18: plano de liquidação -/

/-- Source: DL 127/2012 [corpo] art. 18 n.os 2 and 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01). The plan runs at most 5 years; up to 10 if 50 % of the debt is paid
within 5 years and the entity has demonstrated that 5 years leads to breach of the LCPA. -/
def planTermOk (planStart planEnd : Date) (debt paidWithin5 : Cents) (demonstrated : Bool) : Prop :=
  planEnd ≤ addMonths planStart 60 ∨
    (planEnd ≤ addMonths planStart 120 ∧ 2 * paidWithin5 ≥ debt ∧ demonstrated = true)

instance (s e : Date) (d p : Cents) (b : Bool) : Decidable (planTermOk s e d p b) := by
  unfold planTermOk; infer_instance

/-- A term over 5 years is only allowed with the demonstration and half the debt paid within 5 years. -/
theorem long_plan_needs_conditions (s e : Date) (d p : Cents) (b : Bool)
    (he : addMonths s 60 < e) (h : planTermOk s e d p b) :
    e ≤ addMonths s 120 ∧ 2 * p ≥ d ∧ b = true := by
  unfold planTermOk at h
  rcases h with h | h
  · exact absurd h (Nat.not_le.mpr he)
  · exact h

/-- A plan of five years and six months needs the conditions of n.º 3. -/
example :
    planTermOk ⟨2013, 1, 1⟩ ⟨2018, 1, 1⟩ 100 0 false ∧
    ¬ planTermOk ⟨2013, 1, 1⟩ ⟨2018, 7, 1⟩ 100 0 false ∧
    planTermOk ⟨2013, 1, 1⟩ ⟨2018, 7, 1⟩ 100 50 true := by
  decide

/-! ### Art. 22: multa mensal progressiva -/

/-- Source: DL 127/2012 [corpo] art. 22 n.º 1 (vigor 2015-06-03). Joining an assistance programme
suspends art. 8 of the LCPA for the entity until the financing meant to reduce the arrears is all
used. -/
def art8Suspended (inProgramme financingFullyUsed : Bool) : Prop :=
  inProgramme = true ∧ financingFullyUsed = false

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

/-- Under the monthly-fine reading, an increase of 40 000 € in month 1 (1 %) yields a fine of 400 €,
below 500 €, and none is applied, while the same increase in month 5 (3 %) is fined. -/
theorem minimum_threshold_depends_on_month :
    monthlyFine 1 4000000 = 0 ∧ monthlyFine 5 4000000 ≠ 0 := by decide

/-! ### Art. 23: norma transitória -/

/-- Source: DL 127/2012 [corpo] art. 23 n.º 1 (vigor 2015-06-03). Consecutive days to adapt or
acquire IT systems: 45, or those of the despacho that extends them (`extendedTo`), which only the
external peripheral services of the Ministério dos Negócios Estrangeiros may have. -/
def diasTransitorios (externalServiceMNE : Bool) (extendedTo : Option Nat) : Nat :=
  if externalServiceMNE then max 45 (extendedTo.getD 45) else 45

/-- Source: DL 127/2012 [corpo] art. 23 n.º 1 (vigor 2015-06-03). `today` is in the transitional
period, counted from the entry into force (an input). -/
def inTransitionalPeriod (entryInForce today : Date) (externalServiceMNE : Bool)
    (extendedTo : Option Nat) : Prop :=
  entryInForce ≤ today ∧
    today ≤ entryInForce.addDays (diasTransitorios externalServiceMNE extendedTo)

instance (e t : Date) (m : Bool) (x : Option Nat) : Decidable (inTransitionalPeriod e t m x) := by
  unfold inTransitionalPeriod; infer_instance

/-- With a despacho for 90 days, the 60th day (2012-08-21) is in the period for a service of the MNE
abroad, and not for another entity. -/
theorem extension_only_for_mne :
    inTransitionalPeriod ⟨2012, 6, 22⟩ ⟨2012, 8, 21⟩ true (some 90) ∧
    ¬ inTransitionalPeriod ⟨2012, 6, 22⟩ ⟨2012, 8, 21⟩ true none ∧
    ¬ inTransitionalPeriod ⟨2012, 6, 22⟩ ⟨2012, 8, 21⟩ false (some 90) := by
  decide

/-- An assistance programme of art. 23 n.º 4: the PAEL or the extraordinary programme for the debts
to the SNS. -/
structure ProgramaAssistencia where
  /-- date of the contract by which the entity joined -/
  contracted : Date
  /-- start of the payments of the programme; `none` if they have not started -/
  paymentsStart : Option Date

/-- Source: DL 127/2012 [corpo] art. 23 n.º 4 (vigor 2015-06-03). The programme was contracted by 30
September 2012 and the commitment was assumed up to the start of its payments. -/
def abrangidoPeloPrograma (commitmentDate : Date) (p : ProgramaAssistencia) : Prop :=
  p.contracted ≤ ⟨2012, 9, 30⟩ ∧ ∀ s, p.paymentsStart = some s → commitmentDate ≤ s

/-- Source: DL 127/2012 [corpo] art. 23 n.os 3 and 4 (vigor 2015-06-03). Culpa is presumed excluded,
for art. 11 LCPA, for commitments assumed up to the entry into force, or covered by a programme. The
commitment is assumed to be "em desconformidade com as regras procedimentais", as n.º 3 requires. -/
def culpaPresumedExcluded (commitmentDate entryInForce : Date)
    (programme : Option ProgramaAssistencia) : Prop :=
  commitmentDate ≤ entryInForce ∨ ∃ p, programme = some p ∧ abrangidoPeloPrograma commitmentDate p

/-- Once the payments of the programme have started, a later commitment has no presumption. -/
theorem no_presumption_after_payments (c e s : Date) (p : ProgramaAssistencia)
    (hs : p.paymentsStart = some s) (he : e < c) (hc : s < c) :
    ¬ culpaPresumedExcluded c e (some p) := by
  rintro (h | ⟨q, hq, -, h⟩)
  · exact absurd h (Nat.not_le.mpr he)
  · cases hq
    exact absurd (h s hs) (Nat.not_le.mpr hc)

/-- Joined on 2012-09-01, payments from 2012-11-15: a commitment of 2012-10-01 is covered, one of
2020-01-01 is not. -/
example :
    culpaPresumedExcluded ⟨2012, 10, 1⟩ ⟨2012, 6, 22⟩
      (some ⟨⟨2012, 9, 1⟩, some ⟨2012, 11, 15⟩⟩) ∧
    ¬ culpaPresumedExcluded ⟨2020, 1, 1⟩ ⟨2012, 6, 22⟩
      (some ⟨⟨2012, 9, 1⟩, some ⟨2012, 11, 15⟩⟩) := by
  refine ⟨Or.inr ⟨_, rfl, by decide, ?_⟩, ?_⟩
  · intro s hs
    cases hs
    decide
  · exact no_presumption_after_payments _ _ _ _ rfl (by decide) (by decide)

/-- How the authorisation of art. 11 n.º 1 for multiannual commitments is given: by the portaria de
extensão de encargos, or by the act of exception of art. 22 n.º 7 of DL 197/99. -/
inductive FormaAutorizacao
  | portariaExtensao
  | atoExcecionamento
  deriving DecidableEq

/-- Source: DL 127/2012 [corpo] art. 23 n.º 5 (vigor 2015-06-03). The binding prior opinion that the
law asks for (`exigidoPorLei`) is not needed when the authorisation was given by portaria. `none`:
there is no authorisation of art. 11 n.º 1. -/
def parecerPrevioNecessario (exigidoPorLei : Bool) (autorizacao : Option FormaAutorizacao) :
    Bool :=
  exigidoPorLei && autorizacao != some .portariaExtensao

/-- The act of exception is an authorisation of art. 11 n.º 1 too, but does not dispense with the
opinion: n.º 5 names only the portaria. -/
theorem so_a_portaria_dispensa_parecer (a : Option FormaAutorizacao) :
    parecerPrevioNecessario true a = false ↔ a = some .portariaExtensao := by
  simp [parecerPrevioNecessario]

/-- Source: DL 127/2012 [corpo] art. 23 n.º 6 (vigor 2015-06-03). For art. 16 LCPA, arrears dated 1 January to 21 February 2012 are added. -/
def addedArrearDate (d : Date) : Prop := (⟨2012, 1, 1⟩ : Date) ≤ d ∧ d ≤ ⟨2012, 2, 21⟩

instance (d : Date) : Decidable (addedArrearDate d) := by unfold addedArrearDate; infer_instance

/-- Source: DL 127/2012 [corpo] art. 23 n.º 7 (vigor 2015-06-03). For entities in the SNS debt programme, art. 16 LCPA is mandatory only after the programme ends. -/
def art16Mandatory (inSnsProgramme : Bool) (programmeEnded : Bool) : Prop :=
  inSnsProgramme = false ∨ programmeEnded = true

end Law.Acts.DL_127_2012.P001
