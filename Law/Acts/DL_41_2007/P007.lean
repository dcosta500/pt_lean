import Law.Common

/-!
# DL 41/2007 — Parque Escolar / Construção Pública, E. P. E., batch 007

## Articles formalized
* [decreto] art. 7 (18-month revaluation window after each property transfer; reference date and balance year),
* [decreto] art. 10 (tutelary authorisation thresholds: investments > 10 % and loans > 30 % of statutory capital),
* [anexo] art. 7 (board: president + 2 to 4 members; 3-year renewable term; holdover until replacement),
* [anexo] art. 10 (monthly meetings, who may convene, quorum of a majority in office, no proxy, casting vote),
* [anexo] art. 15 (fiscal council 3 + 1 alternate; ROC outside the council and CMVM-registered; 3-year terms),
* [anexo] art. 16 (prior opinion of the fiscal council on obligations > 5 % of net assets unless in the plan;
  opinion on real-estate operations),
* [anexo] art. 18 (legal reserve ≥ 20 % of the year's results; use to cover losses),
* [anexo] art. 22 (borrowing up to 30 % of statutory capital; above that, joint prior authorisation).

Triaged: [anexo] art. 17 (list of planning instruments; organisational).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentage comparisons are done exactly by
  cross-multiplication (`Law.scaled`), never by rounding.
* [decreto] art. 7 n.º 1 "no prazo de 18 meses": counted as calendar months from the transfer date (`addMonths`,
  day kept; an end-of-month overflow such as 31 → 31 June is not normalised, it only shifts the comparison by
  ≤ 3 days and the text gives no rule).
* [decreto] art. 10 d) vii) "de valor, individual ou acumulado, superior a 30 %": authorisation is needed when either
  the new loan alone, or the stock including it, exceeds 30 %; since the stock includes the new loan the test reduces
  to the stock (`loan_individual_implied`).
* [anexo] art. 22 n.º 1 "até ao limite de 30 %" does not say whether the limit is per operation or a stock. Both
  readings are encoded; `split_loans_readings_differ` shows they part, and `art10_catches_split_loans` shows the
  per-operation gap is closed anyway by [decreto] art. 10 d) vii), so it is not a finding.
* [anexo] art. 10 n.º 1 "por solicitação dos dois vogais": written for a two-member board; [anexo] art. 7 n.º 1
  now allows up to four. We read it as "at least two vogais" (`convenedByTwoVogais`); the literal "both" reading is
  only meaningful with exactly two vogais. Note, not a finding.
* [anexo] art. 10 n.º 4: casting vote read as deciding ties only; plain majority of votes cast otherwise (the
  majority rule itself is not in the text and is an assumption, flagged here).
* [anexo] art. 18 n.º 2: the 20 % floor applies only to a positive result (a loss has nothing to allocate).

## Notes (not findings)
* The consolidated text mixes the names "Parque Escolar, E. P. E." and "Construção Pública, E. P. E." across
  articles (renaming left partial); treated as the same entity.
* [decreto] art. 10 d) vi) requires an opinion of the "fiscal único", while [anexo] art. 15 provides a conselho
  fiscal and a ROC; leftover terminology, encoded as a Bool "opinion obtained".
* [anexo] art. 16 n.º 2 i) (5 % of net assets, fiscal-council opinion) and [decreto] art. 10 d) vi) (10 % of
  statutory capital, tutelary authorisation) use different bases; they are independent controls.

## Findings
None.

## Left out
Pure competence lists with no decidable condition: [decreto] art. 10 a)–c), d) i)–v), ix)–xiii); [anexo] art. 16
n.º 2 other paragraphs and n.º 3–5; [anexo] art. 10 n.º 2 and n.º 5 (internal rules, minutes).
-/

namespace Law.Acts.DL_41_2007.P007

open Law

/-! ## Calendar helper -/

/-- Add `k` calendar months, keeping the day (no end-of-month normalisation). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-! ## [decreto] art. 7 — revaluation after transfers -/

/-- Source: DL 41/2007 [decreto] art. 7 n.º 1 (vigor 2023-06-06). Months allowed for the revaluation after each transfer. -/
def revaluationMonths : Nat := 18

/-- Source: DL 41/2007 [decreto] art. 7 n.º 1 (vigor 2023-06-06). Last day of the window: transfer date + 18 months. -/
def revaluationDeadline (transfer : Date) : Date := addMonths transfer revaluationMonths

/-- Source: DL 41/2007 [decreto] art. 7 n.º 1 (vigor 2023-06-06). A revaluation is timely when made after the
transfer, within 18 months, and based on an independent valuation by an entity selected under the joint despacho. -/
def revaluationValid (transfer reval : Date) (independentValuation selectedPerDespacho : Bool) : Bool :=
  decide (transfer ≤ reval) && decide (reval ≤ revaluationDeadline transfer) &&
  independentValuation && selectedPerDespacho

/-- Source: DL 41/2007 [decreto] art. 7 n.º 2 (vigor 2023-06-06). Reference date of the revaluation and the year of
the balance sheet where it must appear: both follow the date it is carried out. -/
def revaluationRecord (reval : Date) : Date × Nat := (reval, reval.y)

/-- Each transfer opens its own window: the deadline depends only on that transfer's date. -/
theorem deadline_monotone_in_year (t : Date) (h : 1 ≤ t.m ∧ t.m ≤ 12) :
    (revaluationDeadline t).y = t.y + 1 + (t.m + 5) / 12 := by
  obtain ⟨h1, h2⟩ := h
  show t.y + (t.m - 1 + 18) / 12 = t.y + 1 + (t.m + 5) / 12
  omega

/-! ## [decreto] art. 10 — tutelary authorisation -/

/-- Source: DL 41/2007 [decreto] art. 10 d) vi) (vigor 2023-06-06). An investment or works contract needs tutelary
authorisation when it is not in the approved budgets and exceeds 10 % of the statutory capital. -/
def investmentNeedsAuth (capital amount : Cents) (inApprovedBudget : Bool) : Bool :=
  !inApprovedBudget && decide (scaled capital 10000 < amount * 100000)

/-- Source: DL 41/2007 [decreto] art. 10 d) vi) (vigor 2023-06-06). The authorisation is given "mediante parecer do
fiscal único": an authorisation is regular only with that opinion. -/
def investmentAuthRegular (capital amount : Cents) (inApprovedBudget authorised opinion : Bool) : Bool :=
  !investmentNeedsAuth capital amount inApprovedBudget || (authorised && opinion)

/-- Source: DL 41/2007 [decreto] art. 10 d) vii) (vigor 2023-06-06). A loan needs tutelary authorisation when its
value, individual or accumulated (stock `prior` + new `loan`), exceeds 30 % of the statutory capital. -/
def loanNeedsAuth (capital prior loan : Cents) : Bool :=
  decide (scaled capital 30000 < loan * 100000) || decide (scaled capital 30000 < (prior + loan) * 100000)

/-- Source: DL 41/2007 [decreto] art. 10 d) viii) (vigor 2023-06-06). Acquisition, encumbrance or sale of real estate
needs authorisation when not foreseen in the approved budgets. -/
def realEstateNeedsAuth (inApprovedBudget : Bool) : Bool := !inApprovedBudget

/-- With non-negative prior stock, the "individual" limb adds nothing to the "accumulated" limb. -/
theorem loan_individual_implied (capital prior loan : Cents) (hp : 0 ≤ prior) :
    loanNeedsAuth capital prior loan = decide (scaled capital 30000 < (prior + loan) * 100000) := by
  unfold loanNeedsAuth scaled
  unfold Cents at *
  by_cases h : capital * 30000 < (prior + loan) * 100000
  · simp [h]
  · have : ¬ capital * 30000 < loan * 100000 := by
      intro h'; apply h
      omega
    simp [h, this]

/-- Budgeted investments never need tutelary authorisation under d) vi), whatever their size. -/
theorem budgeted_investment_free (capital amount : Cents) :
    investmentNeedsAuth capital amount true = false := by
  simp [investmentNeedsAuth]

/-! ## [anexo] art. 22 — borrowing limit -/

/-- Source: DL 41/2007 [anexo] art. 22 n.º 1 (vigor 2023-06-06). Per-operation reading: a financing operation
(loan, bonds, commercial paper) is within the autonomous limit when it does not exceed 30 % of capital. -/
def withinLimitPerOperation (capital op : Cents) : Bool :=
  decide (op * 100000 ≤ scaled capital 30000)

/-- Source: DL 41/2007 [anexo] art. 22 n.º 1 (vigor 2023-06-06). Stock reading: the outstanding total including
the new operation does not exceed 30 % of capital. -/
def withinLimitStock (capital prior op : Cents) : Bool :=
  decide ((prior + op) * 100000 ≤ scaled capital 30000)

/-- Source: DL 41/2007 [anexo] art. 22 n.º 2 (vigor 2023-06-06). Joint prior authorisation of the three ministers
is required above the limit (stock reading). -/
def financingNeedsJointAuth (capital prior op : Cents) : Bool := !withinLimitStock capital prior op

/-- The two readings of art. 22 n.º 1 differ: two loans of 20 % each are each within the per-operation limit, but
the second takes the stock to 40 %. -/
theorem split_loans_readings_differ :
    withinLimitPerOperation 1000 200 = true ∧ withinLimitStock 1000 200 200 = false := by decide

/-- Under the stock reading art. 22 n.º 2 and [decreto] art. 10 d) vii) coincide for loans (non-negative stock). -/
theorem art22_stock_eq_art10 (capital prior loan : Cents) (hp : 0 ≤ prior) :
    financingNeedsJointAuth capital prior loan = loanNeedsAuth capital prior loan := by
  rw [loan_individual_implied capital prior loan hp]
  unfold financingNeedsJointAuth withinLimitStock
  simp only [scaled]
  unfold Cents at *
  by_cases h : (prior + loan) * 100000 ≤ capital * 30000
  · have : ¬ capital * 30000 < (prior + loan) * 100000 := by omega
    simp [h, this]
  · have : capital * 30000 < (prior + loan) * 100000 := by omega
    simp [h, this]

/-- Even on the per-operation reading of art. 22, splitting a loan cannot escape authorisation: [decreto]
art. 10 d) vii) counts the accumulated value. -/
theorem art10_catches_split_loans (capital prior loan : Cents) (hp : 0 ≤ prior)
    (_hsplit : withinLimitPerOperation capital loan = true)
    (hstock : withinLimitStock capital prior loan = false) :
    loanNeedsAuth capital prior loan = true := by
  rw [← art22_stock_eq_art10 capital prior loan hp]
  simp [financingNeedsJointAuth, hstock]

/-! ## [anexo] art. 7 — board composition and term -/

/-- Source: DL 41/2007 [anexo] art. 7 n.º 1 (vigor 2023-06-06). The board has a president and two to four vogais. -/
def boardCompositionValid (hasPresident : Bool) (vogais : Nat) : Bool :=
  hasPresident && decide (2 ≤ vogais) && decide (vogais ≤ 4)

/-- Source: DL 41/2007 [anexo] art. 7 n.º 3 (vigor 2023-06-06). Term of office in years (renewable for equal periods). -/
def boardTermYears : Nat := 3

/-- Source: DL 41/2007 [anexo] art. 7 n.º 3 (vigor 2023-06-06). Whether a member is in office in a given year of
service: within the (possibly renewed) term, or after it until effective replacement. -/
def boardMemberInOffice (yearsServed renewals : Nat) (replaced : Bool) : Bool :=
  decide (yearsServed < boardTermYears * (renewals + 1)) || !replaced

/-- The board always has 3 to 5 members. -/
theorem board_size_bounds (v : Nat) (h : boardCompositionValid true v = true) :
    3 ≤ v + 1 ∧ v + 1 ≤ 5 := by
  simp [boardCompositionValid] at h; omega

/-- No vacancy by expiry: an unreplaced member remains in office whatever the time served. -/
theorem board_holdover (y r : Nat) : boardMemberInOffice y r false = true := by
  simp [boardMemberInOffice]

/-! ## [anexo] art. 10 — board meetings and voting -/

/-- Source: DL 41/2007 [anexo] art. 10 n.º 1 (vigor 2020-09-26). Who may convene: the president, the vogais
(read as at least two of them), or the conselho fiscal. -/
def convenedByTwoVogais (byPresident : Bool) (vogaisRequesting : Nat) (byFiscalCouncil : Bool) : Bool :=
  byPresident || decide (2 ≤ vogaisRequesting) || byFiscalCouncil

/-- Source: DL 41/2007 [anexo] art. 10 n.º 1 (vigor 2020-09-26). Ordinary meetings at least monthly: no calendar
month of the year (1..12) without a meeting. -/
def monthlyMeetingsKept (meetingMonths : List Nat) : Bool :=
  (List.range 12).all (fun i => meetingMonths.contains (i + 1))

/-- Source: DL 41/2007 [anexo] art. 10 n.º 3 (vigor 2020-09-26). Quorum: a majority of the members in office is
present; votes by correspondence or proxy do not count. -/
def quorum (inOffice present : Nat) : Bool := decide (inOffice < 2 * present)

/-- Source: DL 41/2007 [anexo] art. 10 n.º 3 e n.º 4 (vigor 2020-09-26). Outcome of a vote among those present
(proxy/correspondence votes excluded by construction): valid only with quorum; ties decided by the
president's casting vote. -/
def resolutionPasses (inOffice present forV againstV : Nat) (presidentFor : Bool)
    (proxyOrPostalUsed : Bool) : Bool :=
  !proxyOrPostalUsed && quorum inOffice present && decide (forV + againstV ≤ present) &&
  (decide (againstV < forV) || (decide (forV = againstV) && presidentFor))

/-- With a full five-member board, three present form a quorum but two do not. -/
theorem five_member_quorum : quorum 5 3 = true ∧ quorum 5 2 = false := by decide

/-- With an even number in office, exactly half present is not a quorum. -/
theorem half_not_quorum (n : Nat) : quorum (2 * n) n = false := by
  simp [quorum]

/-- The casting vote makes every tied valid vote decidable: the outcome follows the president. -/
theorem tie_follows_president (n p k : Nat) (b : Bool) (hq : quorum n p = true) (hk : k + k ≤ p) :
    resolutionPasses n p k k b false = b := by
  simp [resolutionPasses, hq, hk]

/-! ## [anexo] art. 15 — conselho fiscal and ROC -/

/-- Source: DL 41/2007 [anexo] art. 15 n.º 2 (vigor 2023-06-06). Three effective members (one presiding) and one
alternate. -/
def fiscalCouncilValid (effective alternates : Nat) (hasPresident : Bool) : Bool :=
  decide (effective = 3) && decide (alternates = 1) && hasPresident

/-- Source: DL 41/2007 [anexo] art. 15 n.º 1 (vigor 2023-06-06). The ROC (or SROC) must not be a member of the
council and must be chosen from auditors registered with the CMVM. -/
def rocEligible (memberOfCouncil registeredCMVM : Bool) : Bool := !memberOfCouncil && registeredCMVM

/-- Source: DL 41/2007 [anexo] art. 15 n.º 3, n.º 4 e n.º 5 (vigor 2023-06-06). Three-year terms (renewable) for the
council and ROC, with holdover until successors are designated. -/
def fiscalTermYears : Nat := 3

/-- Source: DL 41/2007 [anexo] art. 15 n.º 5 (vigor 2023-06-06). In office after expiry until the successor is designated. -/
def fiscalInOffice (yearsServed renewals : Nat) (successorDesignated : Bool) : Bool :=
  decide (yearsServed < fiscalTermYears * (renewals + 1)) || !successorDesignated

/-! ## [anexo] art. 16 — opinions of the conselho fiscal -/

/-- Source: DL 41/2007 [anexo] art. 16 n.º 2 i) (vigor 2023-06-06). Prior opinion required for financing or acts
creating obligations above 5 % of net assets, unless approved in the plan of activities and budget. -/
def priorOpinionRequired (netAssets obligations : Cents) (approvedInPlan : Bool) : Bool :=
  !approvedInPlan && decide (scaled netAssets 5000 < obligations * 100000)

/-- Source: DL 41/2007 [anexo] art. 16 n.º 2 g) (vigor 2023-06-06). Acquisition, lease, sale or encumbrance of real
estate always needs the council's opinion (no threshold, no plan exception). -/
def realEstateOpinionRequired (_value : Cents) (_approvedInPlan : Bool) : Bool := true

/-- The plan exception of i) does not reach real estate: g) still requires an opinion. -/
theorem realestate_opinion_despite_plan (na v : Cents) :
    priorOpinionRequired na v true = false ∧ realEstateOpinionRequired v true = true := by
  simp [priorOpinionRequired, realEstateOpinionRequired]

/-! ## [anexo] art. 18 — reserves -/

/-- Source: DL 41/2007 [anexo] art. 18 n.º 2 (vigor 2023-06-06). Minimum allocation to the legal reserve, exact in
units of 10⁻⁵ cent: 20 % of a positive result, nothing for a loss. -/
def minLegalReserveScaled (result : Cents) : Int :=
  if 0 < result then scaled result 20000 else 0

/-- Source: DL 41/2007 [anexo] art. 18 n.º 2 e n.º 5 (vigor 2023-06-06). An allocation to the legal reserve is
compliant when at least the floor; the rest goes as decided by joint despacho. -/
def legalReserveCompliant (result allocated : Cents) : Bool :=
  decide (minLegalReserveScaled result ≤ allocated * 100000)

/-- Source: DL 41/2007 [anexo] art. 18 n.º 3 (vigor 2023-06-06). Use of the legal reserve to cover a loss: allowed
when the year's result is a loss (the amount drawn cannot exceed the reserve or the loss). -/
def legalReserveUseAllowed (result reserve drawn : Cents) : Bool :=
  decide (result < 0) && decide (0 ≤ drawn) && decide (drawn ≤ reserve) && decide (drawn ≤ -result)

/-- The floor is monotone in the result. -/
theorem reserve_floor_monotone (a b : Cents) (h : a ≤ b) :
    minLegalReserveScaled a ≤ minLegalReserveScaled b := by
  unfold minLegalReserveScaled scaled
  unfold Cents at *
  split <;> split <;> omega

/-- Allocating the whole result always satisfies the floor. -/
theorem full_allocation_compliant (r : Cents) (h : 0 ≤ r) : legalReserveCompliant r r = true := by
  unfold legalReserveCompliant minLegalReserveScaled scaled
  unfold Cents at *
  split <;> simp <;> omega

end Law.Acts.DL_41_2007.P007
