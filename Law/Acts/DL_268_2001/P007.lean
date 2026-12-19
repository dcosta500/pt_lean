import Law.Common

/-!
# DL 268/2001 — Portugal 2004, S. A. (Euro 2004 stadium-programme company), batch 007

## Articles formalized
* [decreto] art. 4 (share capital 500 000 €, State 95 % / FPF 5 %, FPF 30 % paid up, balance in one go by the end
  of the 1st semester of 2004, 5 000 shares of 100 €, one vote per 10 shares).
* [decreto] art. 7 (50 % of the coinage revenue is company revenue; profits split by shareholding).
* [anexo] art. 1 (duration until 31 December 2004).
* [anexo] art. 5 (share capital in the statutes, same figures as [decreto] art. 4 n.º 1-3).
* [anexo] art. 9 i) (compensation to permanent staff from the private sector capped at one year of salary)
  and j) (capital increase only by unanimity).
* [anexo] art. 17 (advisory council: one ordinary meeting per four-month period, ≥ 10 days' notice, plenary,
  majority of votes, one vote per member).
* [anexo] art. 21 (dissolution by lapse of term, liquidation from 1 January 2005, closed by 1 July 2005,
  liquidators = board as constituted on that date unless the general meeting decides otherwise).

## Modelling choices and readings
* Money in cents (`Law.Cents`), dates as `Law.Date`.
* "até ao final do 1.º semestre do ano de 2004" = on or before 30 June 2004.
* "reúne quadrimestralmente" read as: each of the three four-month periods of the calendar year (Jan-Apr,
  May-Aug, Sep-Dec) contains at least one meeting; extra meetings convened by the board chair are allowed.
* "antecedência mínima de 10 dias" read as: meeting date ≥ dispatch date + 10 calendar days.
* "maioria de votos" read as more votes for than against among the members voting.
* Art. 7 n.º 2: "em função das respectivas participações" read as pro-rata to shares held (floor per
  shareholder in cents); the CSC rules it refers to are not modelled.
* "até ao dia 1 de Julho de 2005" (art. 21 n.º 2) read inclusively.
* Judgment calls (the general meeting's decisions) are `Bool` inputs.

## Notes (not findings)
* [anexo] art. 5 n.º 1-3 repeats [decreto] art. 4 n.º 1-3 almost word for word; both are encoded by the same
  definitions. [decreto] art. 4 n.º 4 (shares and votes) has no counterpart in [anexo] art. 5.
* The figures are internally consistent: 95 % / 5 % of 500 000 € = 475 000 € / 25 000 €, 30 % of 25 000 € =
  7 500 €, 7 500 + 17 500 = 25 000, and 5 000 × 100 € = 500 000 € (`capital_consistent`).
* The FPF deadline (30 June 2004) falls before the end of the company's term (31 December 2004)
  (`fpf_deadline_before_term_end`).
* With one vote per 10 shares the State holds 475 of 500 votes; the unanimity rule of [anexo] art. 9 j) is the
  only place where the FPF's 25 votes are decisive (`fpf_veto_on_capital_increase`). Intended design.
* All these rules are spent: the company's term ended on 31 December 2004 and the liquidation was due to close
  by 1 July 2005. They are encoded as historical rules.

## Findings
None.

## Left out
[anexo] art. 4 (list of tasks, triaged organisational); [anexo] art. 9 a)-h), l) (competences without a
decidable condition); [decreto] art. 7 n.º 1 other than the 50 % coinage share; the CSC rules on profit
distribution.
-/

namespace Law.Acts.DL_268_2001.P007

open Law

/-! ## Share capital -/

/-- Source: DL 268/2001 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Share capital, 500 000 € in cents. -/
def capital : Cents := 50000000

/-- Source: DL 268/2001 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Share capital in the statutes, 500 000 €. -/
def capitalStatutes : Cents := 50000000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 1 (vigor 1900-01-01). State subscription, 95 % = 475 000 €. -/
def stateSubscription : Cents := 47500000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 1 (vigor 1900-01-01). FPF subscription, 5 % = 25 000 €. -/
def fpfSubscription : Cents := 2500000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 3 (vigor 1900-01-01). FPF capital paid up: 30 % = 7 500 €. -/
def fpfPaidUp : Cents := 750000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 3 (vigor 1900-01-01). FPF balance still due: 17 500 €. -/
def fpfBalance : Cents := 1750000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Deadline for paying the FPF balance:
end of the 1st semester of 2004. -/
def fpfDeadline : Date := ⟨2004, 6, 30⟩

/-- Source: DL 268/2001 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The State's part is fully paid up. -/
def stateOutstanding : Cents := 0

/-- Source: DL 268/2001 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The FPF is in breach iff, after the
deadline, its total paid capital is below its subscription, or the balance was not paid "de uma só vez"
(`singlePayment = false`). -/
def fpfInBreach (today : Date) (totalPaid : Cents) (singlePayment : Bool) : Bool :=
  decide (fpfDeadline < today) && (decide (totalPaid < fpfSubscription) || !singlePayment)

/-- Source: DL 268/2001 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Same deadline in the statutes. -/
def fpfDeadlineStatutes : Date := ⟨2004, 6, 30⟩

/-- Source: DL 268/2001 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Number of shares and nominal value (cents). -/
def numShares : Nat := 5000
def shareNominal : Cents := 10000

/-- Source: DL 268/2001 [decreto] art. 4 n.º 4 (vigor 1900-01-01). One vote per 10 shares (whole blocks). -/
def votesOf (shares : Nat) : Nat := shares / 10

/-- Shares held by each shareholder, derived from the subscriptions and the nominal value. -/
def stateShares : Nat := 4750
def fpfShares : Nat := 250

theorem capital_consistent :
    stateSubscription + fpfSubscription = capital ∧
    capital = capitalStatutes ∧
    fpfPaidUp + fpfBalance = fpfSubscription ∧
    fpfPaidUp * 100 = fpfSubscription * 30 ∧
    stateSubscription * 100 = capital * 95 ∧
    (numShares : Int) * shareNominal = capital ∧
    (stateShares : Int) * shareNominal = stateSubscription ∧
    (fpfShares : Int) * shareNominal = fpfSubscription ∧
    fpfDeadline = fpfDeadlineStatutes := by
  decide

theorem votes_split : votesOf stateShares = 475 ∧ votesOf fpfShares = 25 ∧ votesOf numShares = 500 := by
  decide

/-- Paying exactly the balance on time clears the FPF. -/
theorem fpf_full_payment_ok (today : Date) :
    fpfInBreach today (fpfPaidUp + fpfBalance) true = false := by
  simp [fpfInBreach, fpfPaidUp, fpfBalance, fpfSubscription]

/-! ## Revenue and profits -/

/-- Source: DL 268/2001 [decreto] art. 7 n.º 1 (vigor 1900-01-01). 50 % of the coinage revenue for the event
belongs to the company (floor in cents). -/
def coinageShare (coinageRevenue : Cents) : Cents := coinageRevenue * 50 / 100

/-- Source: DL 268/2001 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Profit distributed to a shareholder,
pro-rata to shares held (floor in cents). -/
def profitShare (profit : Cents) (shares : Nat) : Cents := profit * shares / numShares

/-- Pro-rata shares never distribute more than the profit. -/
theorem profit_split_le (p : Cents) :
    profitShare p stateShares + profitShare p fpfShares ≤ p := by
  simp only [profitShare, stateShares, fpfShares, numShares, Cents] at *
  omega

/-! ## Duration, dissolution and liquidation -/

/-- Source: DL 268/2001 [anexo] art. 1 n.º 2 (vigor 1900-01-01). Term of the company: until 31 December 2004. -/
def termEnd : Date := ⟨2004, 12, 31⟩

/-- Source: DL 268/2001 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Liquidation starts on 1 January 2005. -/
def liquidationStart : Date := ⟨2005, 1, 1⟩

/-- Source: DL 268/2001 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Liquidation closed and partition approved
by 1 July 2005. -/
def liquidationDeadline : Date := ⟨2005, 7, 1⟩

inductive Phase | active | liquidation
  deriving DecidableEq, Repr

/-- Source: DL 268/2001 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Phase of the company on a date
(other legal dissolution causes, "sem prejuízo do disposto na lei", are an input). -/
def phase (today : Date) (otherDissolution : Bool) : Phase :=
  if otherDissolution || liquidationStart ≤ today then .liquidation else .active

/-- Source: DL 268/2001 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Liquidation late iff not closed and the
deadline has passed. -/
def liquidationLate (today : Date) (closedAndPartitioned : Bool) : Bool :=
  !closedAndPartitioned && decide (liquidationDeadline < today)

inductive Liquidator | boardAsOfLiquidationStart | appointedByGeneralMeeting
  deriving DecidableEq, Repr

/-- Source: DL 268/2001 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Who liquidates. -/
def liquidator (gmDecidedOtherwise : Bool) : Liquidator :=
  if gmDecidedOtherwise then .appointedByGeneralMeeting else .boardAsOfLiquidationStart

/-- Liquidation starts the day after the term ends: no gap, no overlap. -/
theorem liquidation_follows_term : Date.addDays termEnd 1 = liquidationStart := by decide +kernel

theorem phase_term_end_active : phase termEnd false = .active := by decide

theorem fpf_deadline_before_term_end : fpfDeadline < termEnd ∧ termEnd < liquidationDeadline := by decide

/-! ## General meeting -/

/-- Source: DL 268/2001 [anexo] art. 9 i) (vigor 1900-01-01). Compensation to a permanent worker from the
private sector on extinction: allowed only to a worker of that kind and up to one year of salary. -/
def compensationAllowed (fromPrivateSector permanent : Bool) (annualSalary amount : Cents) : Bool :=
  fromPrivateSector && permanent && decide (0 ≤ amount) && decide (amount ≤ annualSalary)

/-- Source: DL 268/2001 [anexo] art. 9 j) (vigor 1900-01-01). Capital increase passes only unanimously
(votes counted per [decreto] art. 4 n.º 4). -/
def capitalIncreasePasses (votesFor totalVotes : Nat) : Bool := totalVotes > 0 && votesFor == totalVotes

/-- The FPF's 25 votes block a capital increase even though the State holds 95 % of the votes. -/
theorem fpf_veto_on_capital_increase :
    capitalIncreasePasses (votesOf stateShares) (votesOf numShares) = false := by decide

/-! ## Advisory council -/

/-- Source: DL 268/2001 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Ordinary meetings: each four-month
period of the year (months 1-4, 5-8, 9-12) has at least one meeting. -/
def quadrimestralOk (meetingMonths : List Nat) : Bool :=
  [0, 1, 2].all fun q => meetingMonths.any fun m => 1 ≤ m && m ≤ 12 && (m - 1) / 4 == q

/-- Source: DL 268/2001 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Notice valid iff dispatched at least
10 days before and it states day, hour, place and agenda. -/
def noticeValid (dispatch meeting : Date) (statesDayHourPlace includesAgenda : Bool) : Bool :=
  decide (dispatch.toDays + 10 ≤ meeting.toDays) && statesDayHourPlace && includesAgenda

/-- Source: DL 268/2001 [anexo] art. 17 n.º 3 (vigor 1900-01-01) and n.º 4. Resolution of the plenary:
one vote per member, majority of votes. -/
def councilResolutionPasses (plenary : Bool) (votesFor votesAgainst : Nat) : Bool :=
  plenary && decide (votesFor > votesAgainst)

/-- Three meetings, one per four-month period, are the minimum. -/
theorem quadrimestral_needs_three (ms : List Nat) (h : quadrimestralOk ms = true) : 3 ≤ ms.length := by
  match ms with
  | [] | [_] | [_, _] =>
    simp [quadrimestralOk, List.all, List.any, Bool.and_eq_true, Bool.or_eq_true] at h
    all_goals omega
  | _ :: _ :: _ :: _ => simp

theorem quadrimestral_example : quadrimestralOk [2, 6, 10] = true ∧ quadrimestralOk [1, 4, 12] = false := by
  decide

end Law.Acts.DL_268_2001.P007
