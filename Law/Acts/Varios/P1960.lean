import Law.Common

/-!
# Varios batch 1960: Wage Guarantee Fund (ceilings, decision), territorial sports betting, stamp-duty transition,
# Fundo de Inovação (endowment, auditor), DRE transition, pharmaceutical career, biocide emergency information,
# post-fire business support (eligibility, investment periods)

## Articles formalized
* DL 59/2015 [anexo] art. 3 (monthly ceiling 3 × RMMG, global ceiling six months of pay, priority to base pay and
  diuturnidades), art. 6 (request to the FGCT manager, 15-day reply), art. 7 (refusal on abuse, reduction on mismatch
  with the 12-month average of declared pay), art. 8 (30-day decision, content of the notice), art. 22 (bimonthly
  ordinary meetings, extraordinary on the chair's initiative or at the request of one third, vote delegation within a
  representation), art. 24 (ROC / SROC auditor, three-year mandates renewable without limit).
* DL 67/2015 [decreto] art. 6 (entry into force 60 days after publication on 2015-04-29); [anexo] art. 11 (prizes
  between 55 % and 85 % of the annual bets), art. 12 (revenue and its deductions: 2 %, 3,5 %, 1 % up to a 5 M€ fund,
  0,2 % up to a permanent 2 M€ fund), art. 15 (illegal operation: prison up to 5 years or fine up to 500 days),
  art. 19 (accessory penalties: interdiction up to 5 years, publication).
* DL 41/2016 art. 13 (2016 flat-rate compensation request deadlines; retroactive application of the new stamp-duty
  rule only when it yields less tax, for unliquidated facts from 2016-01-01).
* DL 86-C/2016 art. 5 (initial endowment 15 M€ = 5 M€ IAPMEI + 10 M€ FPC; 10 % of the SCE registration fee; carryover
  of EU-fund balances), art. 10 (ROC / SROC auditor, three-year mandate renewable once).
* DL 108/2017 art. 11 (admission to the categories), art. 15 (training leave: 15 working days, more by the minister),
  art. 17 (who may direct or coordinate; three-year service commission), art. 18 n.º 2 and 4 (180-day deadline;
  workers without the specialist title keep their functions and transition once qualified).
* DL 140/2017 art. 10 (CIAV information at the date of placing on the market; proof to the AC within 30 days).
* DL 135-B/2017 art. 6 (beneficiary eligibility, incl. 85 % of pre-fire employment within six months), art. 7
  (18-month investment period, extensions, six months to start, COVID extension to 2021-12-31).

## Modelling choices and readings
* Money in cents; rates in milli-percent; rate × amount products are kept exact (units of 10⁻⁵ cent).
* Day deadlines are day numbers (trigger day excluded); month / year periods are month / year counts.
* DL 59/2015 art. 3 n.º 1: the monthly ceiling is applied to each month's credits, then the global ceiling (six times
  the worker's monthly pay) to the sum. RMMG and pay are parameters. n.º 2: priority imputation is modelled as
  filling base pay + diuturnidades first, then other credits, within the amount available.
* DL 59/2015 art. 7: "desconformidade" is read as the requested monthly amount differing from the 12-month average
  (compared exactly as `12 × requested ≠ sum`); the reduced amount is not fixed by the text (left to the Fund).
  "situação de abuso" is a judgment input.
* DL 67/2015 art. 6: "60 dias a contar da data da sua publicação" is counted from the day after publication
  (2015-04-29 + 60 days = 2015-06-28).
* DL 67/2015 art. 12 n.º 2 d)/e): "até perfazer" is read as a cap on the fund's balance: the contribution is the
  percentage, limited to what is missing to reach the cap. The stamp-duty amount is a parameter.
* DL 135-B/2017 art. 7: n.º 2 ("prazo adicional de seis meses" when the a) period is insufficient) can be the same
  extension as a) ("prorrogável por mais 6 meses") or an extra one. Both readings are encoded (maximum 24 vs 30
  months) and differ (`investment_period_readings_differ`).

## Findings
None.

## Notes (not findings)
* DL 59/2015 art. 3: for credits of at most six months, the global ceiling can bind only when the worker's monthly
  pay is below 3 × RMMG (`fgs_global_cap_idle_for_high_pay`); with six months or less, the Fund pays at most
  18 × RMMG (`fgs_six_months_at_most_18_rmmg`).
* DL 59/2015 art. 24 allows unlimited three-year renewals of the auditor; DL 86-C/2016 art. 10 n.º 2 only one
  (`fgs_auditor_can_exceed_fundo_inovacao_limit`). Different funds; no conflict.
* DL 67/2015 art. 11 + art. 12: the largest prize share (85 %) plus all percentage deductions (6,7 %) leaves 8,3 % of
  the bets for stamp duty and operation (`prizes_plus_deductions_le`).
* DL 86-C/2016 art. 5 n.º 1 and 3 add up (`fundo_inovacao_endowment_adds_up`); the DB writes the n.º 3 figure as
  "10 000000,00" (spacing artefact).
* DL 108/2017 art. 18 n.º 2 refers to "o diploma a que se refere a parte final do artigo 3.º"; art. 3 in force
  (read from the DB, vigor 2024-01-06) now names DL 6/2020 (Residência Farmacêutica), so the deadline is spent.
* DL 108/2017: from the specialist title, the shortest route to assessor sénior is 10 years (`senior_after_ten_years`).

## Left out
Competence and procedure (DL 59/2015 art. 6 n.º 2, art. 24 n.º 1 designation; DL 67/2015 art. 12 n.º 3 (start-up
costs borne by the DL 84/85 fund); DL 86-C/2016 art. 5 n.º 2 a), c)-g), n.º 4, art. 10 n.º 3-4; DL 108/2017 art. 15
n.º 1-2, art. 17 n.º 3, art. 18 n.º 1; DL 140/2017 art. 10 n.º 2).
-/

namespace Law.Acts.Varios.P1960

open Law

/-! ## DL 59/2015 [anexo] — Fundo de Garantia Salarial -/

/-- Source: DL 59/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Monthly ceiling: three times the RMMG. -/
def fgsMonthlyCap (rmmg : Cents) : Cents := 3 * rmmg

/-- Source: DL 59/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Global ceiling: six months of the worker's pay. -/
def fgsGlobalCap (monthlyPay : Cents) : Cents := 6 * monthlyPay

/-- Sum of month-by-month credits, each capped at `cap`. -/
def cappedSum (cap : Cents) : List Cents → Cents
  | [] => 0
  | c :: cs => min c cap + cappedSum cap cs

/-- Source: DL 59/2015 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Amount the Fund pays for the credits of each month
(`monthly`): each month capped at 3 × RMMG, the total capped at six months of pay. -/
def fgsPayable (rmmg monthlyPay : Cents) (monthly : List Cents) : Cents :=
  min (fgsGlobalCap monthlyPay) (cappedSum (fgsMonthlyCap rmmg) monthly)

/-- Source: DL 59/2015 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Imputation of the available amount: first to base pay
and diuturnidades, then to the other credits. Returns (paid on base pay, paid on other credits). -/
def fgsImpute (available basePay other : Cents) : Cents × Cents :=
  let b := min basePay available
  (b, min other (available - b))

theorem cappedSum_le (cap : Int) : ∀ l : List Int, cappedSum cap l ≤ (l.length : Int) * cap
  | [] => by simp [cappedSum]
  | c :: cs => by
    have ih := cappedSum_le cap cs
    have hm : min c cap ≤ cap := Int.min_le_right _ _
    simp only [cappedSum, List.length_cons]
    rw [Int.natCast_add, Int.add_mul]
    unfold Cents at *
    omega

theorem fgs_payable_le_global (rmmg pay : Int) (l : List Int) :
    fgsPayable rmmg pay l ≤ 6 * pay := Int.min_le_left _ _

/-- With credits of at most six months, the Fund pays at most 18 × RMMG. -/
theorem fgs_six_months_at_most_18_rmmg (rmmg pay : Int) (l : List Int) (hr : 0 ≤ rmmg)
    (hl : l.length ≤ 6) : fgsPayable rmmg pay l ≤ 18 * rmmg := by
  have h1 := cappedSum_le (fgsMonthlyCap rmmg) l
  have h2 : (l.length : Int) * fgsMonthlyCap rmmg ≤ 6 * fgsMonthlyCap rmmg :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by unfold fgsMonthlyCap; omega)
  have h3 : fgsPayable rmmg pay l ≤ cappedSum (fgsMonthlyCap rmmg) l := Int.min_le_right _ _
  unfold fgsMonthlyCap at h1 h2 h3
  unfold Cents at *
  omega

/-- For at most six months of credits, the global ceiling never binds when pay is at least 3 × RMMG. -/
theorem fgs_global_cap_idle_for_high_pay (rmmg pay : Int) (l : List Int) (hr : 0 ≤ rmmg)
    (hp : 3 * rmmg ≤ pay) (hl : l.length ≤ 6) :
    fgsPayable rmmg pay l = cappedSum (fgsMonthlyCap rmmg) l := by
  have h1 := cappedSum_le (fgsMonthlyCap rmmg) l
  have h2 : (l.length : Int) * fgsMonthlyCap rmmg ≤ 6 * fgsMonthlyCap rmmg :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by unfold fgsMonthlyCap; omega)
  unfold fgsPayable fgsGlobalCap
  unfold fgsMonthlyCap at h1 h2 ⊢
  unfold Cents at *
  omega

/-- Other credits receive something only once base pay is fully covered. -/
theorem fgs_other_only_after_base (a b o : Int) (h : 0 < (fgsImpute a b o).2) :
    (fgsImpute a b o).1 = b := by
  simp only [fgsImpute] at *
  unfold Cents at *
  omega

/-- Source: DL 59/2015 [anexo] art. 6 n.º 1 (vigor 1900-01-01). The Fund must ask the FGCT manager for information iff
the application lists compensation credits for termination of the contract. -/
def fgsMustAskFgct (listsCompensationCredits : Bool) : Bool := listsCompensationCredits

/-- Source: DL 59/2015 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The FGCT manager replies within 15
days of the request (day numbers), and not before it: the reply gives «as informações
solicitadas». -/
def fgctReplyTimely (requestDay replyDay : Nat) : Bool :=
  decide (requestDay ≤ replyDay) && decide (replyDay ≤ requestDay + 15)

/-- Requested on day 10: a reply on that day is in time, one on day 9 is not. -/
example : fgctReplyTimely 10 10 = true ∧ fgctReplyTimely 10 9 = false := by decide

/-- Source: DL 59/2015 [anexo] art. 7 (vigor 1900-01-01). The Fund may refuse payment where it finds abuse (collusion,
simulation, …: a judgment input). -/
def fgsMayRefuse (abuseFound : Bool) : Bool := abuseFound

/-- Source: DL 59/2015 [anexo] art. 7 (vigor 1900-01-01). The Fund may reduce the amounts when the requested monthly
amount differs from the average of the pay declarations of the 12 months before the request, provided those
declarations refer to pay actually received. -/
def fgsMayReduce (requestedMonthly : Cents) (declared12 : List Cents) (declarationsReflectActualPay : Bool) : Bool :=
  declarationsReflectActualPay && declared12.length == 12 && 12 * requestedMonthly != declared12.foldr (· + ·) 0

/-- Source: DL 59/2015 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Decision within 30 days of the day the application is
duly instructed (day numbers). -/
def fgsDecisionTimely (instructedDay decisionDay : Nat) : Bool := decisionDay ≤ instructedDay + 30

/-- Source: DL 59/2015 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The notified decision is reasoned and, when the
application is granted in whole or in part, states the amount, the payment method and the amounts deducted. -/
def fgsNoticeComplete (granted reasoned statesAmount statesMethod statesDeductions : Bool) : Bool :=
  reasoned && (!granted || (statesAmount && statesMethod && statesDeductions))

/-- Source: DL 59/2015 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Ordinary meetings every two months (month indices). -/
def fgsOrdinaryMeetingDue (lastMeetingMonth currentMonth : Nat) : Bool := lastMeetingMonth + 2 ≤ currentMonth

/-- Source: DL 59/2015 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Extraordinary meeting: on the chair's initiative or at
the request of at least one third of the members. -/
def fgsExtraordinaryMeeting (chairInitiative : Bool) (requesters members : Nat) : Bool :=
  chairInitiative || (members > 0 && 3 * requesters ≥ members)

/-- Source: DL 59/2015 [anexo] art. 22 n.º 2 (vigor 1900-01-01). A member may delegate the vote only within the same
representation. -/
def fgsMayDelegate (fromRepresentation toRepresentation : Nat) : Bool := fromRepresentation == toRepresentation

/-- Source: DL 59/2015 [anexo] art. 24 n.º 1 (vigor 1900-01-01). The (effective and alternate) auditor must be a ROC
or a SROC. -/
def fgsAuditorEligible (isRoc isSroc : Bool) : Bool := isRoc || isSroc

/-- Source: DL 59/2015 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Three-year mandates, renewable for equal periods
without limit: end year after `renewals` renewals. -/
def fgsAuditorMandateEnd (startYear renewals : Nat) : Nat := startYear + 3 * (renewals + 1)

/-! ## DL 67/2015 — apostas desportivas à cota de base territorial -/

/-- Source: DL 67/2015 [decreto] art. 6 (vigor 1900-01-01). Entry into force 60 days after publication
(DR of 2015-04-29). -/
def dl67EntryIntoForce : Date := Date.addDays ⟨2015, 4, 29⟩ 60

example : dl67EntryIntoForce = ⟨2015, 6, 28⟩ := by decide

/-- Source: DL 67/2015 [anexo] art. 11 (vigor 1900-01-01). The annual prize amount must be between 55 % and 85 % of
the total annual bets admitted and not cancelled. -/
def prizeShareLawful (prizes totalBets : Cents) : Bool :=
  55 * totalBets ≤ 100 * prizes && 100 * prizes ≤ 85 * totalBets

/-- Source: DL 67/2015 [anexo] art. 12 n.º 2 b) e c) (vigor 2017-09-02). Fixed-rate deductions: 2 % to SCML and
3,5 % to clubs / athletes and the federation (milli-percent). -/
def scmlRate : Rate := 2000
def sportRate : Rate := 3500

/-- Source: DL 67/2015 [anexo] art. 12 n.º 2 d) e e) (vigor 2017-09-02). 1 % to the prize-guarantee fund up to
5 000 000 €, 0,2 % to the equipment fund up to a permanent 2 000 000 €. -/
def guaranteeFundRate : Rate := 1000
def guaranteeFundCap : Cents := 500000000
def equipmentFundRate : Rate := 200
def equipmentFundCap : Cents := 200000000

/-- Contribution of `rate` on `revenue` to a fund whose balance may not exceed `cap` (exact, 10⁻⁵ cent). -/
def cappedContribution (revenue : Cents) (rate : Rate) (cap balance : Cents) : Int :=
  max 0 (min (scaled revenue rate) ((cap - balance) * 100000))

/-- Source: DL 67/2015 [anexo] art. 12 n.º 1 e 2 (vigor 2017-09-02). Net revenue (10⁻⁵ cent) = total bets admitted and
not cancelled minus stamp duty, the 2 % and 3,5 % shares and the capped fund contributions. -/
def netRevenue (bets stampDuty guaranteeBalance equipmentBalance : Cents) : Int :=
  bets * 100000 - stampDuty * 100000 - scaled bets scmlRate - scaled bets sportRate
    - cappedContribution bets guaranteeFundRate guaranteeFundCap guaranteeBalance
    - cappedContribution bets equipmentFundRate equipmentFundCap equipmentBalance

/-- Once both funds are full, nothing more goes to them. -/
theorem full_funds_take_nothing (bets g e : Int) (hg : guaranteeFundCap ≤ g) (he : equipmentFundCap ≤ e) :
    cappedContribution bets guaranteeFundRate guaranteeFundCap g = 0 ∧
    cappedContribution bets equipmentFundRate equipmentFundCap e = 0 := by
  unfold cappedContribution guaranteeFundCap equipmentFundCap scaled at *
  unfold Cents Rate at *
  constructor <;> omega

/-- Maximum prize share plus all percentage deductions is at most 91,7 % of the bets. -/
theorem prizes_plus_deductions_le (bets prizes g e : Int)
    (hp : prizeShareLawful prizes bets = true) :
    prizes * 100000 + scaled bets scmlRate + scaled bets sportRate
      + cappedContribution bets guaranteeFundRate guaranteeFundCap g
      + cappedContribution bets equipmentFundRate equipmentFundCap e ≤ 91700 * bets := by
  simp [prizeShareLawful] at hp
  unfold cappedContribution scaled scmlRate sportRate guaranteeFundRate equipmentFundRate at *
  unfold Cents Rate at *
  omega

/-- Source: DL 67/2015 [anexo] art. 15 (vigor 1900-01-01). Crime of unauthorised operation, promotion, organisation
or consent to operation of territorial sports betting. -/
def illegalBettingCrime (authorised operatesPromotesOrganisesOrConsents : Bool) : Bool :=
  !authorised && operatesPromotesOrganisesOrConsents

inductive MainPenalty
  | prison (months : Nat)
  | fine (days : Nat)

/-- Source: DL 67/2015 [anexo] art. 15 (vigor 1900-01-01). Penalty frame: prison up to five years or a fine up to
500 days. -/
def mainPenaltyWithinFrame : MainPenalty → Bool
  | .prison m => m ≤ 60
  | .fine d => d ≤ 500

/-- Source: DL 67/2015 [anexo] art. 19 a) e b) (vigor 1900-01-01). Accessory penalties go with a main penalty: an
interdiction of the related activity for at most five years (inhibition from management of gaming entities only with
flagrant abuse or grave breach of the office's duties), and publication of the judgment at the defendant's expense. -/
def accessoryInterdictionLawful (mainPenaltyImposed : Bool) (years : Nat) (includesGamingManagementInhibition
    flagrantAbuseOrGraveBreach : Bool) : Bool :=
  mainPenaltyImposed && years ≤ 5 && (!includesGamingManagementInhibition || flagrantAbuseOrGraveBreach)

def publicationPenaltyLawful (mainPenaltyImposed atDefendantsExpense : Bool) : Bool :=
  mainPenaltyImposed && atDefendantsExpense

/-! ## DL 41/2016 -/

/-- Source: DL 41/2016 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Deadline for the flat-rate compensation requests for
the 1st (2016-08-31) and 2nd (2017-02-28) semesters of 2016. -/
def compensationRequestDeadline2016 : Fin 2 → Date
  | 0 => ⟨2016, 8, 31⟩
  | 1 => ⟨2017, 2, 28⟩

/-- Source: DL 41/2016 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The amended CIS art. 15 n.º 3 applies to facts from
2016-01-01 not yet liquidated, only when the tax it yields is lower. -/
def newStampDutyRuleApplies (factDate : Date) (liquidated : Bool) (newTax oldTax : Cents) : Bool :=
  decide ((⟨2016, 1, 1⟩ : Date) ≤ factDate) && !liquidated && decide (newTax < oldTax)

/-- The transitional rule can only lower the tax. -/
theorem stamp_duty_transition_only_lowers (t : Date) (l : Bool) (n o : Int)
    (h : newStampDutyRuleApplies t l n o = true) : n < o := by
  simp [newStampDutyRuleApplies] at h
  unfold Cents at *
  omega

/-! ## DL 86-C/2016 — Fundo -/

/-- Source: DL 86-C/2016 [corpo] art. 5 n.º 1 e 3 (vigor 2018-06-21). Initial endowment 15 000 000 €: 5 000 000 €
from the IAPMEI budget and 10 000 000 € from the Fundo Português de Carbono. -/
def initialEndowment : Cents := 1500000000
def endowmentIapmei : Cents := 500000000
def endowmentFpc : Cents := 1000000000

theorem fundo_inovacao_endowment_adds_up : endowmentIapmei + endowmentFpc = initialEndowment := by decide

/-- Source: DL 86-C/2016 [corpo] art. 5 n.º 2 b) (vigor 2018-06-21). 10 % of the SCE registration fee for
pre-certificates and certificates goes to the Fund (exact, 10⁻⁵ cent). -/
def sceFeeShare (fee : Cents) : Int := scaled fee 10000

/-- Source: DL 86-C/2016 [corpo] art. 5 n.º 5 (vigor 2018-06-21). Year-end balances of EU-fund revenue carry over
automatically; other balances follow the general rules (not stated here). -/
def balanceCarriesOverAutomatically (isEuFundRevenue : Bool) : Bool := isEuFundRevenue

/-- Source: DL 86-C/2016 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The auditor must be a ROC or SROC registered with
the OROC. -/
def fundoAuditorEligible (isRoc isSroc registeredOroc : Bool) : Bool := (isRoc || isSroc) && registeredOroc

/-- Source: DL 86-C/2016 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Three-year mandate, renewable only once. -/
def fundoAuditorRenewalsLawful (renewals : Nat) : Bool := renewals ≤ 1
def fundoAuditorMandateEnd (startYear renewals : Nat) : Nat := startYear + 3 * (renewals + 1)

theorem fundo_auditor_max_six_years (s r : Nat) (h : fundoAuditorRenewalsLawful r = true) :
    fundoAuditorMandateEnd s r ≤ s + 6 := by
  simp [fundoAuditorRenewalsLawful, fundoAuditorMandateEnd] at *; omega

theorem fgs_auditor_can_exceed_fundo_inovacao_limit (s : Nat) :
    fgsAuditorMandateEnd s 2 > s + 6 := by simp [fgsAuditorMandateEnd]

/-! ## DL 108/2017 — carreira farmacêutica -/

inductive PharmCategory
  | assistente
  | assessor
  | assessorSenior
  deriving DecidableEq, Repr

/-- Source: DL 108/2017 [corpo] art. 11 n.º 1 a 3 (vigor 1900-01-01). Admission: assistente needs the specialist
grade; assessor six years as assistente; assessor sénior four years as assessor. -/
def admissible (c : PharmCategory) (specialist : Bool) (yearsAssistente yearsAssessor : Nat) : Bool :=
  match c with
  | .assistente => specialist
  | .assessor => yearsAssistente ≥ 6
  | .assessorSenior => yearsAssessor ≥ 4

theorem senior_after_ten_years (ya yb : Nat) (ha : admissible .assessor true ya 0 = true)
    (hb : admissible .assessorSenior true 0 yb = true) : ya + yb ≥ 10 := by
  simp [admissible] at *; omega

/-- Source: DL 108/2017 [corpo] art. 15 n.º 3 e 4 (vigor 1900-01-01). Paid training leave: up to 15 working days a
year (or as an IRCT provides); longer only if granted by the health minister on a reasoned proposal for training of
interest to the services. -/
def trainingLeaveLawful (workingDays : Nat) (irctAllows ministerGrants reasonedProposal serviceInterest : Bool) :
    Bool :=
  workingDays ≤ 15 || irctAllows || (ministerGrants && reasonedProposal && serviceInterest)

/-- Source: DL 108/2017 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Eligibility to direct or coordinate: assessor
sénior; exceptionally (reasoned) assessor, or assistente with at least five years of effective work in the area. -/
def mayDirect (c : PharmCategory) (exceptionalReasoned : Bool) (yearsInArea : Nat) : Bool :=
  match c with
  | .assessorSenior => true
  | .assessor => exceptionalReasoned
  | .assistente => exceptionalReasoned && yearsInArea ≥ 5

/-- Source: DL 108/2017 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Direction is a three-year service commission
renewable for equal periods: end year after `renewals` renewals. -/
def directionCommissionEnd (startYear renewals : Nat) : Nat := startYear + 3 * (renewals + 1)

/-- Source: DL 108/2017 [corpo] art. 18 n.º 2 (vigor 2024-01-06). The diploma of art. 3 is due within 180 days of
publication (2017-08-30). -/
def art3DiplomaDeadline : Date := Date.addDays ⟨2017, 8, 30⟩ 180

example : art3DiplomaDeadline = ⟨2018, 2, 26⟩ := by decide

/-- Source: DL 108/2017 [corpo] art. 18 n.º 4 (vigor 2024-01-06). Current workers without the specialist title keep
their functions; they transition to the career once they obtain the qualifications. Returns (keeps functions,
transitions). -/
def currentWorkerStatus (hasSpecialistTitle : Bool) : Bool × Bool := (true, hasSpecialistTitle)

/-! ## DL 140/2017 -/

/-- Source: DL 140/2017 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Emergency-response information is sent to the CIAV
on the date of placing on the market (day numbers). -/
def ciavTransmissionTimely (placingDay transmissionDay : Nat) : Bool := transmissionDay ≤ placingDay

/-- Source: DL 140/2017 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Biocide placers send the AC proof of transmission
and receipt within 30 days of the transmission; the duty applies to biocidal products only. -/
def proofToAcTimely (isBiocide : Bool) (transmissionDay proofDay : Nat) : Bool :=
  !isBiocide || proofDay ≤ transmissionDay + 30

/-! ## DL 135-B/2017 — apoio às empresas afetadas pelos incêndios -/

structure Beneficiary where
  legallyConstituted : Bool
  mayCarryOutActivity : Bool
  hasMeans : Bool
  taxSsRegular : Bool
  arrearsCausedByFire : Bool
  pmeCertified : Bool
  insuranceTriggered : Bool
  employmentBefore : Nat
  employmentAfter : Nat      -- six months after project completion
  underRecoveryOrder : Bool
  salaryArrearsAtFire : Bool

/-- Source: DL 135-B/2017 [decreto] art. 6 (vigor 2018-05-08). Beneficiary eligibility: all alíneas a) to j) (h)
revoked); d) is excused where the irregularity results directly from fire damage; g) requires at least 85 % of the
pre-fire employment within six months after the project ends. -/
def beneficiaryEligible (b : Beneficiary) : Bool :=
  b.legallyConstituted && b.mayCarryOutActivity && b.hasMeans
  && (b.taxSsRegular || b.arrearsCausedByFire) && b.pmeCertified && b.insuranceTriggered
  && decide (85 * b.employmentBefore ≤ 100 * b.employmentAfter)
  && !b.underRecoveryOrder && !b.salaryArrearsAtFire

/-- Source: DL 135-B/2017 [decreto] art. 7 n.º 1 a) e n.º 2 (vigor 2020-10-17). Investment period of at most 18
months from the first expense; +6 months when justified (a)); n.º 2 CCDR extension of six months. Reading A: n.º 2 is
the same extension as a) (max 24). Reading B: cumulative (max 30). -/
def investmentPeriodLawfulA (months : Nat) (justifiedExt ccdrExt : Bool) : Bool :=
  months ≤ 18 + (if justifiedExt || ccdrExt then 6 else 0)

def investmentPeriodLawfulB (months : Nat) (justifiedExt ccdrExt : Bool) : Bool :=
  months ≤ 18 + (if justifiedExt then 6 else 0) + (if ccdrExt then 6 else 0)

theorem investment_period_readings_differ :
    investmentPeriodLawfulB 30 true true = true ∧ investmentPeriodLawfulA 30 true true = false := by decide

theorem investment_period_readings_agree_single_ext (m : Nat) (j c : Bool) (h : !(j && c) = true) :
    investmentPeriodLawfulA m j c = investmentPeriodLawfulB m j c := by
  cases j <;> cases c <;> simp_all [investmentPeriodLawfulA, investmentPeriodLawfulB]

/-- Source: DL 135-B/2017 [decreto] art. 7 n.º 1 b) e c) (vigor 2020-10-17). Execution starts within six months of
the financing decision's notice (month indices), and funding sources are assured. -/
def operationStartLawful (noticeMonth startMonth : Nat) (fundingAssured : Bool) : Bool :=
  startMonth ≤ noticeMonth + 6 && fundingAssured

/-- Source: DL 135-B/2017 [decreto] art. 7 n.º 3 (vigor 2020-10-17). Exceptional COVID-19 extension, authorised by
the CCDR on a reasoned request, up to 2021-12-31 at most. -/
def executionEndLawful (normalEnd endDate : Date) (covidAffected reasonedRequest ccdrAuthorised : Bool) : Bool :=
  decide (endDate ≤ normalEnd)
  || (covidAffected && reasonedRequest && ccdrAuthorised && decide (endDate ≤ (⟨2021, 12, 31⟩ : Date)))

end Law.Acts.Varios.P1960
