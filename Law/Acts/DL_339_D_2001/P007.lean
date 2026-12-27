import Law.Common
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 339-D/2001 (reservas estratégicas de produtos de petróleo; estatutos da ENMC/ENSE), batch 007

## Articles formalized (all in anexo II, the statutes of the entity)
* [anexo2] 5: allocation of the shareholder powers among the energy member alone (n.º 2), the finance and energy
  members jointly (n.º 4) and the finance member alone (n.º 5); the n.º 5 b) trigger (beyond the annual budget or
  outside the approved investment plan) and the n.º 5 c) 1 % of ativo líquido threshold for the express approval of
  the finance-appointed vogal.
* [anexo2] 15 n.º 2 f): prior opinion of the conselho fiscal for obligations above 5 % of ativo líquido, unless approved
  in the plano de atividades e orçamento.
* [anexo2] 20 n.º 4-6: the fundo estatutário (at least 25 % of the acquisition cost of the reserves held, once the
  planned deadline is reached), the conditions for mobilizing it, and the exclusion from the CCP.
* [anexo2] 23 n.º 2, 4: plan/budget due 30 November of the previous year; report and accounts due 31 March of the
  following year.
* [anexo2] 26: monthly cycle (data by day 15, invoice by day 20, payment by the last business day of that month), late
  interest rate (legal rate, else EURIBOR 1M + 3 p.p.), suspension proposal after > 45 days of non-payment, the caução
  on resumption and its return (one year of regular compliance) or forfeiture (relapse > 45 days).

## Triaged (see results/triage/DL_339_D_2001_007.jsonl)
* All articles of [anexo] (Anexo I: EGREP) and [anexo3] (Anexo III: republication of DL 10/2001) in this batch are
  `superseded`: DL 165/2013 [decreto] art. 28 (read in this session) revokes, in b), DL 10/2001 as amended by
  DL 339-D/2001, and, in d), "o anexo I do Decreto-Lei n.º 339-D/2001". The DB does not flag these fragments revoked.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Thresholds are compared exactly (`x * 100 > 5 * base`).
* 5 n.º 5 c) ("impacto financeiro ... superior a 1% do ativo líquido") and 15 n.º 2 f) ("obrigações ... superiores a
  5% do ativo líquido") use different measures; `fiscal_opinion_implies_vogal_approval` assumes the same amount
  measures both.
* 20 n.º 4: compliance with the 25 % floor is only required once the deadline set in the strategic planning has passed
  (a `Bool` input). Mobilization requires express instructions of both members and a sale below average cost to face a
  crisis or serious disruption.
* 26 n.º 2: the last business day excludes Saturdays, Sundays and a holiday predicate supplied by the caller.
* The fixed dates for an act (23 n.ºs 2 and 4, 26 n.ºs 1 and 2) pass from a Sunday or holiday to the
  next working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not
  move them. The other reading, that the named day is the last one even then, is not followed.
  Municipal holidays are not in the calendar.
* 26 n.º 3: the interest amount is kept as the exact numerator `principal × rate × days` over `365 × 100000`
  (actual/365 is our choice: the text gives only an annual rate).
* 26 n.º 6: "por um período de um ano" is read as 365 days held without any late payment ("satisfizer regularmente");
  a relapse of 45 days or less blocks the return but does not forfeit (`short_relapse_keeps_caucao`). The text does
  not say whether the year restarts after such a relapse; the model keeps the caução held.

## Notes (not findings)
* Anexo II mixes the names ENMC, E.P.E. (2013 wording: arts. 5 n.º 1, 15, 23, 26) and ENSE, E. P. E. (2018 wording:
  arts. 1, 20); the DB shows art. 1 renamed by DL 69/2018. Same entity, a consolidation artefact.
* 5 n.º 2 f) lets the energy member alone order the mobilization of reserves, while 20 n.º 4 makes the fundo
  estatutário mobilizable only on instructions of both members: different objects, no conflict
  (`reserves_by_energy_alone_fund_needs_both`).
* 26 n.º 4 and n.º 6 both use a strict "superior a 45 dias": 45 days overdue triggers neither
  (`exactly_45_days_triggers_nothing`).
* The revoked anexo I art. 10 n.º 6 said the caução "podendo ser perdida"; anexo II art. 26 n.º 6 says "sendo
  perdida" (automatic). Not modelled, the old text being revoked.

## Findings
None.

## Left out
* Pure competence lists of 15 (other than n.º 2 f)), 20 n.º 1-3, 23 n.º 1 and 3 (equilibrium objective, judgment).
-/

namespace Law.Acts.DL_339_D_2001.P007

open Law

/-! ## Art. 5: shareholder function -/

/-- Who exercises a shareholder power. -/
inductive Authority
  | energyAlone
  | financeAndEnergyJointly
  | financeAlone
  deriving DecidableEq, Repr

/-- The shareholder powers enumerated in art. 5 n.º 2, 4 and 5 (revoked items omitted). -/
inductive ShareholderPower
  -- n.º 2
  | sectoralPolicy | specificGuidelines | operationalObjectives | proposeBoardToFinance
  | designateArt16Members | mobilizeReserves | authorizeReserveManagementContracts
  | openDelegations | acceptDonations | approveAnnualPrestacoes | otherEnergyActs
  -- n.º 4
  | approvePlanAndBudget | approveReportAndAccounts | approveExtraordinaryPrestacoes
  | sellSurplusBelowAvgCost | insuranceCriteria | realEstate | mediumLongTermCredit
  | statutoryCapital | otherJointActs
  -- n.º 5
  | guaranteesForOthers | commitmentsBeyondBudget | proposeFinanceVogal
  | proposeOtherVogais | designateArt7Members
  deriving DecidableEq, Repr

open ShareholderPower in
/-- Source: DL 339-D/2001 [anexo2] art. 5 n.º 2 a)-k), n.º 4 a)-j), n.º 5 a)-e) (vigor 2018-09-01). Competent member(s) for each shareholder power. -/
def competent : ShareholderPower → Authority
  | sectoralPolicy | specificGuidelines | operationalObjectives | proposeBoardToFinance
  | designateArt16Members | mobilizeReserves | authorizeReserveManagementContracts
  | openDelegations | acceptDonations | approveAnnualPrestacoes | otherEnergyActs => .energyAlone
  | approvePlanAndBudget | approveReportAndAccounts | approveExtraordinaryPrestacoes
  | sellSurplusBelowAvgCost | insuranceCriteria | realEstate | mediumLongTermCredit
  | statutoryCapital | otherJointActs => .financeAndEnergyJointly
  | guaranteesForOthers | commitmentsBeyondBudget | proposeFinanceVogal
  | proposeOtherVogais | designateArt7Members => .financeAlone

/-- Source: DL 339-D/2001 [anexo2] art. 5 n.º 5 b) (vigor 2018-09-01). An act needs the finance member's authorization
when its effective or contingent financial liabilities exceed the annual budget or do not arise from the approved
investment plan. -/
def needsFinanceAuthorization (exceedsAnnualBudget fromApprovedInvestmentPlan : Bool) : Bool :=
  exceedsAnnualBudget || !fromApprovedInvestmentPlan

/-- Source: DL 339-D/2001 [anexo2] art. 5 n.º 5 c) (vigor 2018-09-01). A matter needs the express approval of the
finance-proposed vogal when its financial impact exceeds 1 % of the ativo líquido. -/
def needsFinanceVogalApproval (impact ativoLiquido : Cents) : Bool :=
  decide (impact * 100 > ativoLiquido)

/-! ## Art. 15 n.º 2 f): prior opinion of the conselho fiscal -/

/-- Source: DL 339-D/2001 [anexo2] art. 15 n.º 2 f) (vigor 2013-12-17). Prior opinion of the conselho fiscal is
required for financing operations or acts creating obligations above 5 % of ativo líquido, unless they were approved
in the plano de atividades e orçamento. -/
def needsFiscalOpinion (obligations ativoLiquido : Cents) (approvedInPlan : Bool) : Bool :=
  decide (obligations * 100 > 5 * ativoLiquido) && !approvedInPlan

/-- Any matter that needs the conselho fiscal's opinion also needs the finance vogal's approval (same amount, non-negative
ativo). -/
theorem fiscal_opinion_implies_vogal_approval (x a : Cents) (p : Bool) (ha : 0 ≤ a)
    (h : needsFiscalOpinion x a p = true) : needsFinanceVogalApproval x a = true := by
  unfold needsFiscalOpinion at h
  unfold needsFinanceVogalApproval
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [decide_eq_true_eq]
  unfold Cents at *
  omega

/-- The plan exception of 15 n.º 2 f) does not reach 5 n.º 5 c): a matter above 5 % approved in the plan needs no
fiscal opinion but still needs the vogal's express approval. -/
theorem plan_exempts_fiscal_not_vogal :
    needsFiscalOpinion 600 10000 true = false ∧ needsFinanceVogalApproval 600 10000 = true := by
  decide

/-- Between 1 % and 5 % only the vogal's approval is needed. -/
theorem band_between_one_and_five_percent :
    needsFiscalOpinion 300 10000 false = false ∧ needsFinanceVogalApproval 300 10000 = true := by
  decide

/-! ## Art. 20: fundo estatutário and acquisitions -/

/-- Source: DL 339-D/2001 [anexo2] art. 20 n.º 4 (vigor 2018-09-01). The fundo estatutário must reach at least 25 % of
the acquisition cost of the reserves held, by the deadline set in the strategic planning. -/
def fundCompliant (fund acquisitionCost : Cents) (planningDeadlinePassed : Bool) : Bool :=
  !planningDeadlinePassed || decide (fund * 100 ≥ 25 * acquisitionCost)

/-- Source: DL 339-D/2001 [anexo2] art. 20 n.º 4 (vigor 2018-09-01). The fund may be mobilized only on express
instructions of both the finance and energy members, for sales below average cost facing an energy crisis or a serious
supply disruption. -/
def fundMobilizable (financeInstruction energyInstruction saleBelowAverageCost
    energyCrisis seriousDisruption : Bool) : Bool :=
  financeInstruction && energyInstruction && saleBelowAverageCost && (energyCrisis || seriousDisruption)

/-- Source: DL 339-D/2001 [anexo2] art. 20 n.º 6 (vigor 2018-09-01). Purchases of oil and oil products on the
international market for strategic reserves, and the contracts of DL 165/2013 art. 14 n.º 2 (an input here), are outside
the CCP, subject to the principles of a)-d) (all four must be observed). -/
def outsideCCP (internationalOilPurchaseForReserves art14n2Contract : Bool) : Bool :=
  internationalOilPurchaseForReserves || art14n2Contract

/-- Source: DL 339-D/2001 [anexo2] art. 20 n.º 6 a)-d) (vigor 2018-09-01). A CCP-exempt procedure is regular only
if competition/non-discrimination, auditability, award by lowest cost or most advantageous tender and safeguarding of
performance are all observed. -/
def exemptProcedureRegular (competition documented lowestCostOrBestValue performanceSafeguarded : Bool) : Bool :=
  competition && documented && lowestCostOrBestValue && performanceSafeguarded

/-- Raising the fund never breaks compliance. -/
theorem fundCompliant_mono (f f' c : Cents) (d : Bool) (hle : f ≤ f')
    (h : fundCompliant f c d = true) : fundCompliant f' c d = true := by
  unfold fundCompliant at *
  cases d <;> simp_all only [Bool.not_false, Bool.true_or, Bool.not_true, Bool.false_or,
    decide_eq_true_eq]
  unfold Cents at *
  omega

/-- The energy member alone can order the mobilization of reserves (art. 5 n.º 2 f)), but no single member can
mobilize the fundo estatutário (art. 20 n.º 4). -/
theorem reserves_by_energy_alone_fund_needs_both :
    competent .mobilizeReserves = .energyAlone ∧
    ∀ s c d : Bool, fundMobilizable true false s c d = false ∧ fundMobilizable false true s c d = false := by
  refine ⟨rfl, ?_⟩
  intro s c d
  cases s <;> cases c <;> cases d <;> decide

/-! ## Art. 23: plan and accounts deadlines -/

/-- The day art. 23 n.º 2 names for the plan of year `y`. -/
def planNamedDay (y : Nat) : Date := ⟨y - 1, 11, 30⟩

/-- The day art. 23 n.º 4 names for the accounts of year `y`. -/
def accountsNamedDay (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 339-D/2001 [anexo2] art. 23 n.º 2 (vigor 2013-12-17). The plan and budget for year `y` are submitted to
the finance and energy members by 30 November of `y - 1`. -/
def planDeadline (y : Nat) : Date := Law.Prazos.passaFim (planNamedDay y)

/-- Source: DL 339-D/2001 [anexo2] art. 23 n.º 4 (vigor 2013-12-17). The report and accounts as of 31 December of `y`,
with the conselho fiscal's opinions, are submitted by 31 March of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := Law.Prazos.passaFim (accountsNamedDay y)

/-- The day named for the plan for `y + 1` is after the one named for the accounts of `y - 1` but
before that of `y`: each plan is prepared with the accounts of two years earlier as the latest
closed ones. -/
theorem plan_between_accounts_named (y : Nat) (hy : 1 ≤ y) :
    accountsNamedDay (y - 1) < planNamedDay (y + 1) ∧
      planNamedDay (y + 1) < accountsNamedDay y := by
  unfold accountsNamedDay planNamedDay
  constructor <;> show Date.key _ < Date.key _ <;> simp only [Date.key] <;> omega

/-- 30 November 2025 is a Sunday before a holiday, and 31 March 2024 is Easter Sunday. -/
example : planDeadline 2026 = ⟨2025, 12, 2⟩ ∧ accountsDeadline 2023 = ⟨2024, 4, 1⟩ := by
  decide +kernel

/-! ## Art. 26: liquidation of the prestações -/

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 1 (vigor 2013-12-17). Obliged operators report, by day 15 of each
month, the quantities introduced in the national market in the previous month. -/
def dataDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 15⟩

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 2 (vigor 2013-12-17). The URP issues the invoice by day 20 of that
month. -/
def invoiceDeadline (y m : Nat) : Date := Law.Prazos.passaFim ⟨y, m, 20⟩

/-- 15 November 2026 and 20 September 2026 are Sundays. -/
example : dataDeadline 2026 11 = ⟨2026, 11, 16⟩ ∧ invoiceDeadline 2026 9 = ⟨2026, 9, 21⟩ := by
  decide +kernel

/-- Search backwards from day `d` for a business day (Monday-Friday, not a holiday). -/
def lastBusinessDayFrom (isHoliday : Date → Bool) (y m : Nat) : Nat → Option Nat
  | 0 => none
  | d + 1 =>
    if Date.weekday ⟨y, m, d + 1⟩ < 5 && !isHoliday ⟨y, m, d + 1⟩ then some (d + 1)
    else lastBusinessDayFrom isHoliday y m d

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 2 (vigor 2013-12-17). The invoice is paid by the last business day of
the same month. -/
def paymentDeadlineDay (isHoliday : Date → Bool) (y m : Nat) : Option Nat :=
  lastBusinessDayFrom isHoliday y m (Date.daysInMonth y m)

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 3 (vigor 2013-12-17). Annual late-payment rate: the legally set rate,
or failing it EURIBOR 1M plus three percentage points. -/
def lateRate (legalRate : Option Rate) (euribor1m : Rate) : Rate :=
  legalRate.getD (euribor1m + 3000)

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 3 (vigor 2013-12-17). Interest over the days in mora, as an exact
numerator over `365 × 100000` (actual/365 is a modelling choice). -/
def lateInterestNumerator (principal : Cents) (legalRate : Option Rate) (euribor1m : Rate) (daysLate : Nat) : Int :=
  principal * lateRate legalRate euribor1m * daysLate

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 4 (vigor 2013-12-17). The entity may propose the suspension of the
operator's introductions into the market when non-payment exceeds 45 days. -/
def suspensionMayBeProposed (daysOverdue : Nat) : Bool := decide (daysOverdue > 45)

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 5 (vigor 2013-12-17). On resuming activity interrupted by a penalty for
imputable non-compliance, the entity may require a prior caução. -/
def caucaoMayBeRequired (resumingAfterPenalty imputableNonCompliance : Bool) : Bool :=
  resumingAfterPenalty && imputableNonCompliance

/-- Status of a caução. -/
inductive CaucaoStatus | held | returned | forfeited
  deriving DecidableEq, Repr

/-- Source: DL 339-D/2001 [anexo2] art. 26 n.º 6 (vigor 2013-12-17). The caução is returned after one year (365 days)
of regular compliance and forfeited on a relapse of non-payment over 45 days. `relapse` is the longest delay of a
relapse, if any occurred while the caução was held. -/
def caucaoStatus (daysHeld : Nat) (relapse : Option Nat) : CaucaoStatus :=
  match relapse with
  | some d => if d > 45 then .forfeited else .held
  | none => if daysHeld ≥ 365 then .returned else .held

/-- A delay of exactly 45 days triggers neither the suspension proposal nor forfeiture. -/
theorem exactly_45_days_triggers_nothing (n : Nat) :
    suspensionMayBeProposed 45 = false ∧ caucaoStatus n (some 45) = .held := by
  simp [suspensionMayBeProposed, caucaoStatus]

/-- Under our reading, a relapse of at most 45 days keeps the caução held however long it has been held. -/
theorem short_relapse_keeps_caucao (n d : Nat) (hd : d ≤ 45) : caucaoStatus n (some d) = .held := by
  simp [caucaoStatus]
  omega

/-- The legal rate, when it exists, displaces the EURIBOR fallback entirely. -/
theorem legal_rate_displaces_fallback (r e : Rate) : lateRate (some r) e = r := rfl

/-- Three consecutive days always contain a weekday. -/
private theorem weekday_in_three (n : Nat) : (n + 2) % 7 < 5 ∨ (n + 1 + 2) % 7 < 5 ∨ (n + 2 + 2) % 7 < 5 := by
  omega

private theorem toDays_succ (y m d : Nat) (hd : 1 ≤ d) :
    Date.toDays ⟨y, m, d + 1⟩ = Date.toDays ⟨y, m, d⟩ + 1 := by
  unfold Date.toDays
  simp only
  omega

private theorem daysInMonth_ge (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  · omega
  · omega
  · omega
  · omega
  · omega

private theorem lastBusinessDayFrom_weekday (y m d : Nat)
    (h : Date.weekday ⟨y, m, d + 1⟩ < 5) :
    lastBusinessDayFrom (fun _ => false) y m (d + 1) = some (d + 1) := by
  simp [lastBusinessDayFrom, h]

private theorem lastBusinessDayFrom_weekend (y m d : Nat)
    (h : ¬ Date.weekday ⟨y, m, d + 1⟩ < 5) :
    lastBusinessDayFrom (fun _ => false) y m (d + 1) =
      lastBusinessDayFrom (fun _ => false) y m d := by
  simp [lastBusinessDayFrom, h]

/-- With no holidays (weekends only), the payment deadline of 26 n.º 2 always exists and falls on day 26 or later,
so at least six days after the invoice deadline of day 20. -/
theorem payment_deadline_no_holidays (y m : Nat) :
    ∃ d, paymentDeadlineDay (fun _ => false) y m = some d ∧ 26 ≤ d := by
  unfold paymentDeadlineDay
  have hm := daysInMonth_ge y m
  obtain ⟨k, hk⟩ : ∃ k, Date.daysInMonth y m = k + 3 := ⟨Date.daysInMonth y m - 3, by omega⟩
  rw [hk]
  have e1 := toDays_succ y m (k + 1) (by omega)
  have e2 := toDays_succ y m (k + 2) (by omega)
  have w := weekday_in_three (Date.toDays ⟨y, m, k + 1⟩)
  by_cases h3 : Date.weekday ⟨y, m, k + 3⟩ < 5
  · exact ⟨k + 3, lastBusinessDayFrom_weekday y m (k + 2) h3, by omega⟩
  · have from3 := lastBusinessDayFrom_weekend y m (k + 2) h3
    by_cases h2 : Date.weekday ⟨y, m, k + 2⟩ < 5
    · exact ⟨k + 2, from3.trans (lastBusinessDayFrom_weekday y m (k + 1) h2), by omega⟩
    · have from2 := lastBusinessDayFrom_weekend y m (k + 1) h2
      have h1 : Date.weekday ⟨y, m, k + 1⟩ < 5 := by
        unfold Date.weekday at *
        rw [e2, e1] at h3
        rw [e1] at h2
        omega
      exact ⟨k + 1, from3.trans (from2.trans (lastBusinessDayFrom_weekday y m k h1)), by omega⟩

end Law.Acts.DL_339_D_2001.P007
