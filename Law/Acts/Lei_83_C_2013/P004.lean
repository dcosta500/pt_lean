import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 83-C/2013 (Orçamento do Estado para 2014), arts. 117 to 196 (selected)

## Articles formalized (Lei 83-C/2013 [decreto])
* art. 117: survivors' pensions of spouses and de facto partners with a monthly global pension of 2000 EUR or more
  (scope, global monthly value, column choice, majoração, recalculation, floor of 2000 EUR, ex-spouses, undistributed
  difference).
* art. 121: ceiling on lease instalments. art. 122: advances of EU funds. art. 125: State guarantee ceilings.
* art. 126: balances of chapter 60. art. 128: ESM capital. art. 129: Greek programme.
* art. 130, 131, 132, 133, 134, 136, 139: financing, debt, floating debt, exchange exposure, debt management.
* art. 140: transfers to the autonomous regions.
* art. 152: data exchange deadlines. art. 154 n.º 2: 60 working days. art. 155: 50 % to the Fundo
  para a Modernização da Justiça. art. 156 n.º 2: 30 days. art. 157: five-year prescription of
  court deposits.
* art. 163 n.º 2 (contents of the legislative authorization: 80 % guarantee, municipalities concerned).
* art. 176: IRS surcharge and its withholding. art. 177: IRS transitional rules (n.º 5, 6, 8, 9).
* art. 196: additional on petroleum product tax.

## Modelling choices and readings
* Money is in `Cents`; "(euro) 96 838 000" is `eur 96838000`. Percentages that the statute does not round are
  computed with integer division rounding down, which the statute does not say (so the cent is a modelling choice).
* Art. 117: the table of rates ("ver documento original") is not in the DB text. The rate of the table, the rate of
  the old regime and the shares among heirs are therefore parameters (`Rate`, milli-percent). "Majoração de 16,66 %"
  is read as multiplying by 1,1666. The global monthly value of n.º 7 is the sum of the payments that are not in the
  exclusion list of n.º 8 (`inN8`). The 2000 EUR threshold is "igual ou superior".
  N.º 15 is read as an additional condition of application (holding at least one n.º 7 benefit other than
  survivors' pensions). N.º 6 reduces the pension in the proportion between the old and the new percentage.
  N.º 11 floor: after the change the global monthly value is not below 2000 EUR, so the survivor's pension is raised
  to `2000 EUR - other payments` when needed. That floor is applied to the pensions of n.º 6 too,
  which take the rates of n.os 1, 2 and 4. To the letter n.º 11 lists only n.os 1, 3, 4 and 10 b),
  and in the other reading those of n.º 6 have no floor.
  Left out: n.º 5 (same rule as n.º 1 for pensions in payment), n.º 9, n.º 12, n.º 14 (accumulation with other cuts).
* Art. 122: the limits are "em cada momento" and include advances made up to 2013 (n.º 4), so the inputs are
  outstanding stocks. N.º 3 compensation is read as: with the authorization, only the sum of the two limits binds.
* Art. 125: amounts are annual net flows; operations of n.º 2 are not counted in the general limit.
* Art. 132: the ceiling is the sum of the increase limits (arts. 130 and 139, as written) and of the amortizations
  and other debt-reducing operations, but not the amortizations paid by the FRDP out of privatization proceeds.
  The extra 1 500 000 000 EUR of art. 136 n.º 4 is "additional to the limit of art. 139"; art. 132 n.º 1 a) refers
  only to arts. 130 and 139, so the model takes the limits as a parameter.
* Art. 152: "até ao final do mês de fevereiro de cada ano" is the last day of February of the year of sending.
* Art. 154 n.º 2: the decision of the câmara is taken in an administrative procedure, so the 60 days
  are working days (CPA of 1991, art. 72 n.º 1 b)). They are counted with `calendario`, without the
  four holidays that Lei 23/2012 art. 10 n.º 1 took out from 2013 to 2015.
* Art. 157 n.º 1: the period runs from notification, five years unless a special rule sets another,
  read as another number of years. It ends on the corresponding day (`Law.Prazos.addMonths`), and
  an end on a Sunday or holiday passes to the next working day (DL 47344/1966 [anexo] arts. 279 e)
  and 296, `passaFim`). The other reading: a prescription is a duration, and its end does not pass.
* Fixed dates and reporting periods (arts. 126, 152 and 156 n.º 2): an end on a Sunday or holiday
  passes to the next working day (DL 47344/1966 [anexo] art. 279 e)). 15 February 2015 (art. 126) is
  a Sunday, so the payments and the closing of the account can be made on the 16th. In the other
  reading, 15 February in n.º 1 is a condition of the expense, not a period for an act, and does not
  move.
* Art. 176: `annualRmmg` and `rmmg` are parameters. The deduction of n.º 2 a) is taken from the coleta of the
  surcharge and cannot make it negative; the surcharge is due when positive, and a negative balance is a refund.
* Art. 196: unit hundredths of a cent per litre (0,005 EUR/l = 50). The 3 % retained by the AT comes off the
  product before the cap of the fund is applied (the statute does not say which comes first).

## Findings
None.

## Left out
Art. 117 n.º 5, 9, 12, 14; art. 122 n.º 5 only reduced to the date rule; art. 125 n.º 6 (quarterly listing, reporting
only); art. 136 n.º 1 to 3 (list of authorized operations); art. 152 (content of the data); art. 154 n.º 1 (planning
procedure); art. 163 n.º 1 (authorization itself); art. 176 n.º 3, 4, 6, 8 (references); art. 177 n.º 1 to 4, 7.
-/

namespace Law.Acts.Lei_83_C_2013.P004

open Law
open Law.Prazos (addMonths calendario ccEnd cpaEnd passaFim)

/-- Whole euros as cents. -/
def eur (n : Int) : Cents := n * 100

/-- The last day of a month. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Percentage of an amount in milli-percent, rounded down. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Article 117 -/

/-- A payment received by the holder from a public entity. -/
structure Payment where
  amount : Cents
  /-- the payment is one of the excluded pensions and benefits listed in n.º 8 -/
  inN8 : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 7 e 8 (vigor 1900-01-01). Global monthly value of pension: the sum of
all payments, except those listed in n.º 8. -/
def globalMonthly (ps : List Payment) : Cents :=
  ps.foldr (fun p acc => (if p.inN8 then 0 else p.amount) + acc) 0

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Threshold: a global monthly value of 2000 EUR. -/
def threshold117 : Cents := eur 2000

/-- Facts that decide whether art. 117 applies to a survivor. -/
structure Survivor117 where
  /-- surviving spouse or surviving de facto partner (as opposed to an ex-spouse) -/
  spouseOrPartner : Bool
  /-- pension attributed from 1 January 2014 or in payment (n.º 1, 5, 6) -/
  attributedOrInPaymentInScope : Bool
  /-- the deceased was a contributor of the convergent regime or a beneficiary of the general regime -/
  deceasedInRegime : Bool
  /-- the pension is one transmitted from a n.º 8 pension (n.º 9 excludes these) -/
  transmittedFromN8 : Bool
  /-- the holder has at least one n.º 7 benefit other than survivors' pensions (n.º 15) -/
  holdsOtherBenefit : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 1, 9 e 15 (vigor 1900-01-01). The regime applies to the survivor when
the conditions hold and the global monthly value is at least 2000 EUR. -/
def applies117 (s : Survivor117) (ps : List Payment) : Prop :=
  s.spouseOrPartner = true ∧ s.attributedOrInPaymentInScope = true ∧ s.deceasedInRegime = true ∧
  s.transmittedFromN8 = false ∧ s.holdsOtherBenefit = true ∧ threshold117 ≤ globalMonthly ps

instance (s : Survivor117) (ps : List Payment) : Decidable (applies117 s ps) := by
  unfold applies117; infer_instance

/-- The three situations of n.º 2. -/
inductive Case117 where
  /-- a) deceased retired under the law in force until 31 December 2005 (or subscriber inscribed until 31 August 1993) -/
  | oldRegime
  /-- b) beneficiary of the general regime or contributor inscribed after 31 August 1993, not retired by 2005 -/
  | generalRegime
  /-- c) retired under the law in force from 1 January 2006 (two parcels) -/
  | newRegime

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 2 (vigor 1900-01-01). The pension of the table: column A on the whole
(case a), column B on the whole (case b), column A on the 1.ª parcela plus column B on the 2.ª parcela (case c).
`base` is the pension base of a) and b); `p1`, `p2` are the two parcels of c). -/
def tablePension (c : Case117) (rateA rateB : Rate) (base p1 p2 : Cents) : Cents :=
  match c with
  | .oldRegime => pct base rateA
  | .generalRegime => pct base rateB
  | .newRegime => pct p1 rateA + pct p2 rateB

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 3 (vigor 1900-01-01). When the survivor shares the pension with other
heirs, his pension is the part of the amount proportional to the share (milli-percent) that would be his. -/
def sharedWithHeirs (amount : Cents) (share : Rate) : Cents := pct amount share

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 4 (vigor 1900-01-01). With ex-spouses (general regime): the survivor's
part of the pension computed with column B increased by 16,66 % (`share` is the individualization of art. 28 DL 322/90). -/
def withExSpouses (baseB : Cents) (rateB share : Rate) : Cents :=
  pct (baseB * (10000 + 1666) / 10000 * rateB / 100000) share

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 6 (vigor 1900-01-01). Gross survivor's pension in payment on
31 December 2013: reduced in the proportion between the new percentage and the one of art. 25 DL 322/90. -/
def reducedInPayment (gross : Cents) (oldRate newRate : Rate) : Cents :=
  if oldRate ≤ 0 then gross else gross * newRate / oldRate

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 11 (vigor 1900-01-01). The change cannot bring the global monthly gross
value below 2000 EUR: the survivor's pension is raised to `2000 EUR - other payments` if the new value is lower. -/
def withFloor (newPension otherPayments : Cents) : Cents :=
  max newPension (threshold117 - otherPayments)

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 10 (vigor 1900-01-01). Ex-spouse (or annulled marriage): a) pension
under DL 133/2012: not more than the maintenance paid at death; b) other regimes: recalculated as a spouse's pension. -/
def exSpousePension (underDL133 : Bool) (asSpouse maintenanceAtDeath : Cents) : Cents :=
  if underDL133 then min asSpouse maintenanceAtDeath else asSpouse

/-- Source: Lei 83-C/2013 [decreto] art. 117 n.º 13 (vigor 1900-01-01). The difference between the pension under the old
survivors' rates and the pension under the table is not distributed among the other heirs. -/
def undistributedDifference (underOldRates underTable : Cents) : Cents :=
  max 0 (underOldRates - underTable)

/-- New global monthly value of a survivor whose pension is changed to `newPension` (before the
floor) with the `others` payments. For n.º 6 the floor is a reading (see the header).

Source: Lei 83-C/2013 [decreto] art. 117 n.º 1, 6 e 11 (vigor 1900-01-01). -/
def newGlobal (newPension others : Cents) : Cents := withFloor newPension others + others

/-- The floor of n.º 11: whenever the other payments are non-negative, the new global monthly value is at least 2000 EUR. -/
theorem newGlobal_ge_threshold (newPension others : Int) :
    threshold117 ≤ newGlobal newPension others := by
  unfold newGlobal withFloor threshold117 eur
  change (2000 * 100 : Int) ≤ max newPension (2000 * 100 - others) + others
  have := Int.le_max_right newPension (2000 * 100 - others)
  omega

/-- The floor never lowers the survivor's pension below the computed one. -/
theorem withFloor_ge (newPension others : Int) : newPension ≤ withFloor newPension others := by
  unfold withFloor threshold117 eur; omega

/-- Excluded payments (n.º 8) never make the holder cross the 2000 EUR threshold. -/
theorem excluded_payment_irrelevant (a : Int) (ps : List Payment) :
    globalMonthly ({ amount := a, inN8 := true } :: ps) = globalMonthly ps := by
  simp [globalMonthly]

/-- A pension of 1999,99 EUR alone is outside the regime, 2000 EUR is inside: the cliff of the threshold. -/
theorem threshold_cliff :
    ¬ threshold117 ≤ globalMonthly [⟨eur 1999 + 99, false⟩] ∧ threshold117 ≤ globalMonthly [⟨eur 2000, false⟩] := by
  simp [threshold117, globalMonthly, eur]

/-! ## Articles 121 to 129 -/

/-- Source: Lei 83-C/2013 [decreto] art. 121 (vigor 1900-01-01). Government may take on lease instalments of public
investment contracts up to 96 838 000 EUR. -/
def leaseCommitmentAllowed (total : Int) : Prop := total ≤ eur 96838000

/-- Source: Lei 83-C/2013 [decreto] art. 122 n.º 1 e 7 (vigor 1900-01-01). Treasury operations for QCA III and QREN, and
the advances for FSE programmes, must be settled by the end of the 2014 budget year. -/
def settledInTime (settlement : Date) : Prop := settlement ≤ ⟨2014, 12, 31⟩

/-- Source: Lei 83-C/2013 [decreto] art. 122 n.º 2 e 3 (vigor 1900-01-01). Outstanding advances (including those made
until 2013, n.º 4): FEDER, community initiatives and Cohesion Fund at most 1 500 000 000 EUR; FEOGA, FEADER, IFOP, FEAMP
and FEP at most 430 000 000 EUR; with an authorization, one limit may be compensated with the other. -/
def advancesAllowed (structural agricultural : Int) (compensationAuthorized : Bool) : Prop :=
  (structural ≤ eur 1500000000 ∧ agricultural ≤ eur 430000000) ∨
  (compensationAuthorized = true ∧ structural + agricultural ≤ eur 1500000000 + eur 430000000)

/-- Source: Lei 83-C/2013 [decreto] art. 122 n.º 5 (vigor 1900-01-01). FEAGA support advances are settled when the
European Union reimburses. -/
def feagaSettlementDate (reimbursement : Date) : Date := reimbursement

/-- Source: Lei 83-C/2013 [decreto] art. 122 n.º 6 (vigor 1900-01-01). Advances of EU transfers for FSE programmes, from
2007 on, cannot exceed 100 000 000 EUR at any moment. -/
def fseAdvancesAllowed (outstandingSince2007 : Int) : Prop := outstandingSince2007 ≤ eur 100000000

/-- Advances within the two separate limits are always within the combined limit. -/
theorem separate_limits_imply_combined (s a : Int) :
    (s ≤ eur 1500000000 ∧ a ≤ eur 430000000) → s + a ≤ eur 1500000000 + eur 430000000 := by
  unfold eur; omega

/-- The compensation of n.º 3 really widens what is allowed: 1 600 000 000 EUR of structural advances is allowed
with compensation if the agricultural advances are 300 000 000 EUR, and not without it. -/
theorem compensation_widens :
    advancesAllowed (eur 1600000000) (eur 300000000) true ∧ ¬ advancesAllowed (eur 1600000000) (eur 300000000) false := by
  unfold advancesAllowed eur; decide

/-- Net annual flows of State guarantees in 2014, by kind. Operations of n.º 2 are not included. -/
structure Guarantees where
  /-- general guarantees (n.º 1) -/
  general : Int
  /-- credit insurance, financial credit, bail insurance and investment insurance (n.º 3) -/
  insurance : Int
  /-- guarantees for the Fundo de Contragarantia Mútuo (n.º 4) -/
  contragarantia : Int

/-- Source: Lei 83-C/2013 [decreto] art. 125 n.º 1 a 4 (vigor 1900-01-01). State guarantees in 2014: general up to
5 000 000 000 EUR, plus insurance guarantees up to 1 000 000 000 EUR, plus Fundo de Contragarantia Mútuo up to
130 000 000 EUR (the last two are added to the first). -/
def stateGuaranteesAllowed (g : Guarantees) : Prop :=
  g.general ≤ eur 5000000000 ∧ g.insurance ≤ eur 1000000000 ∧ g.contragarantia ≤ eur 130000000

/-- Source: Lei 83-C/2013 [decreto] art. 125 n.º 2 (vigor 1900-01-01). An operation counts for the limit unless it
results from a decision within the European Union or is made under art. 81 of Lei 3-B/2010. -/
def countsForGeneralLimit (euDecisionOrArt81 : Bool) : Bool := !euDecisionOrArt81

/-- Source: Lei 83-C/2013 [decreto] art. 125 n.º 5 (vigor 1900-01-01). Other public legal persons: net annual flows of
guarantees in 2014 at most 10 000 000 EUR. -/
def otherPublicGuaranteesAllowed (flows : Int) : Prop := flows ≤ eur 10000000

/-- The three State limits together never allow more than 6 130 000 000 EUR of net flows in 2014. -/
theorem guarantees_total_bound (g : Guarantees) (h : stateGuaranteesAllowed g) :
    g.general + g.insurance + g.contragarantia ≤ eur 6130000000 := by
  unfold stateGuaranteesAllowed eur at *; omega

/-- Source: Lei 83-C/2013 [decreto] art. 126 n.º 1 (vigor 1900-01-01). A balance of the listed
rubrics of chapter 60 of the Ministry of Finance may pay an expense when it is payable by 15
February 2015 (a Sunday, so the 16th), the obligation was constituted by 31 December 2014 and the
amount is known or estimable on that date. -/
def balanceUsable (rubricListed : Bool) (obligationConstituted payable : Date) (amountKnownOrEstimable : Bool) : Prop :=
  rubricListed = true ∧ obligationConstituted ≤ ⟨2014, 12, 31⟩ ∧
    payable ≤ passaFim ⟨2015, 2, 15⟩ ∧ amountKnownOrEstimable = true

/-- Source: Lei 83-C/2013 [decreto] art. 126 n.º 2 (vigor 1900-01-01). The special account must be closed by
15 February 2015, or by the next working day. -/
def specialAccountClosedInTime (closing : Date) : Prop := closing ≤ passaFim ⟨2015, 2, 15⟩

/-- 15 February 2015 is a Sunday: the account can be closed on Monday, the 16th. -/
example :
    specialAccountClosedInTime ⟨2015, 2, 16⟩ ∧ ¬ specialAccountClosedInTime ⟨2015, 2, 17⟩ := by
  unfold specialAccountClosedInTime
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 128 (vigor 1900-01-01). Government may pay up to 401 500 000 EUR of capital of
the European Stability Mechanism. -/
def esmCapitalAllowed (amount : Int) : Prop := amount ≤ eur 401500000

/-- Source: Lei 83-C/2013 [decreto] art. 129 (vigor 1900-01-01). Government may pay up to 69 100 000 EUR as its share of the
financial assistance programme to Greece. -/
def greeceShareAllowed (amount : Int) : Prop := amount ≤ eur 69100000

/-! ## Articles 130 to 139 -/

/-- Source: Lei 83-C/2013 [decreto] art. 130 n.º 1 (vigor 1900-01-01). Limit of the increase of direct global net debt:
11 700 000 000 EUR. -/
def limit130 : Int := eur 11700000000

/-- Source: Lei 83-C/2013 [decreto] art. 139 (vigor 1900-01-01). Extra increase of net debt: 6 400 000 000 EUR, added to
the limit of art. 130. -/
def limit139 : Int := eur 6400000000

/-- Source: Lei 83-C/2013 [decreto] art. 136 n.º 4 (vigor 1900-01-01). Extra increase to run the liquidity and derivative
operations of the IGCP and of the FRDP: 1 500 000 000 EUR, added to the limit of art. 139. -/
def limit136 : Int := eur 1500000000

/-- Source: Lei 83-C/2013 [decreto] art. 130 n.º 1 e 2 (vigor 1900-01-01). The increase of net debt is allowed up to
the limit of art. 130, which can be exceeded by the anticipation of financing admitted by law (`anticipation`). -/
def netDebtIncreaseAllowed (increase anticipation : Int) : Prop := increase ≤ limit130 + anticipation

/-- Source: Lei 83-C/2013 [decreto] art. 131 n.º 1 a) (vigor 1900-01-01). IHRU may borrow up to 10 000 000 EUR to finance
its operations. -/
def ihruLoansAllowed (borrowed : Int) : Prop := borrowed ≤ eur 10000000

/-- Source: Lei 83-C/2013 [decreto] art. 131 n.º 2 (vigor 1900-01-01). The IHRU loans of n.º 1 a) count for the global
limit of art. 130: what remains of art. 130 for the rest of the State after them. -/
def remainingAfterIhru (ihruBorrowed : Int) : Int := limit130 - ihruBorrowed

/-- Source: Lei 83-C/2013 [decreto] art. 131 n.º 3 (vigor 1900-01-01). For urban rehabilitation financing, the maximum
maturity of the loans of art. 51 n.º 4 of Lei 73/2013 is 30 years. -/
def rehabilitationLoanTermAllowed (years : Nat) : Prop := years ≤ 30

/-- An amortization of public debt, for the ceiling of art. 132 n.º 1 b). -/
structure Amortization where
  /-- contractual value at maturity, or foreseeable market cost if anticipated -/
  amount : Int
  /-- paid by the FRDP out of privatization proceeds (excluded by n.º 2) -/
  frdpFromPrivatizations : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 132 n.º 1 b) e n.º 2 (vigor 1900-01-01). Amortizations of the year that count,
excluding those paid by the FRDP out of privatization proceeds. -/
def countedAmortizations (as : List Amortization) : Int :=
  as.foldr (fun a acc => (if a.frdpFromPrivatizations then 0 else a.amount) + acc) 0

/-- Source: Lei 83-C/2013 [decreto] art. 132 n.º 1 (vigor 1900-01-01). Ceiling on the net proceeds of loans and other
debt operations: the increase limits of arts. 130 and 139 (`increaseLimits`), plus the counted amortizations, plus the
market cost of other debt-reducing operations. -/
def issuanceCeiling (increaseLimits : Int) (as : List Amortization) (otherReductions : Int) : Int :=
  increaseLimits + countedAmortizations as + otherReductions

/-- Source: Lei 83-C/2013 [decreto] art. 132 n.º 1 e 3 (vigor 1900-01-01). New borrowing is allowed when its net proceeds
are within the ceiling and its term is at most 50 years. -/
def borrowingAllowed (netProceeds ceiling : Int) (termYears : Nat) : Prop :=
  netProceeds ≤ ceiling ∧ termYears ≤ 50

/-- Source: Lei 83-C/2013 [decreto] art. 133 n.º 1 e 2 (vigor 1900-01-01). Exchange exposure (liabilities in currencies
other than the euro, derivatives included, whose exchange risk is not covered) at most 15 % of direct public debt. -/
def exchangeExposureAllowed (uncoveredLiabilities totalDirectDebt : Int) : Prop :=
  100 * uncoveredLiabilities ≤ 15 * totalDirectDebt

/-- Source: Lei 83-C/2013 [decreto] art. 134 (vigor 1900-01-01). Floating debt: outstanding issues at any moment at most
40 000 000 000 EUR. -/
def floatingDebtAllowed (outstanding : Int) : Prop := outstanding ≤ eur 40000000000

/-- Source: Lei 83-C/2013 [decreto] art. 139 (vigor 1900-01-01). Total net debt increase allowed by arts. 130 and 139:
11 700 000 000 EUR + 6 400 000 000 EUR. -/
def totalIncreaseLimit : Int := limit130 + limit139

/-- Source: Lei 83-C/2013 [decreto] art. 136 n.º 4 (vigor 1900-01-01). Increase allowed for the operations of n.º 3 and
the resulting total with the other two limits. -/
def totalIncreaseWith136 : Int := limit130 + limit139 + limit136

/-- The three limits add up to 19 600 000 000 EUR. -/
theorem totalIncreaseWith136_eq : totalIncreaseWith136 = eur 19600000000 := by
  unfold totalIncreaseWith136 limit130 limit139 limit136 eur; decide

/-- The FRDP amortizations out of privatization proceeds do not raise the ceiling (given non-negative amounts): counting
an amortization as FRDP-privatization never gives a higher ceiling than counting it as ordinary. -/
theorem frdp_flag_does_not_raise (amount : Int) (_h : 0 ≤ amount) (rest : List Amortization) :
    countedAmortizations (⟨amount, true⟩ :: rest) ≤ countedAmortizations (⟨amount, false⟩ :: rest) := by
  simp only [countedAmortizations, List.foldr]; simp; omega

/-- With no loan at all the IHRU loan limit leaves the whole of art. 130 for the State. -/
theorem ihru_leaves_all : remainingAfterIhru 0 = limit130 := by
  simp [remainingAfterIhru]

/-! ## Article 140 -/

/-- The autonomous regions. -/
inductive Region where
  | acores
  | madeira
  deriving DecidableEq

/-- Source: Lei 83-C/2013 [decreto] art. 140 n.º 1 (vigor 1900-01-01). Transfers under art. 48 of Lei Orgânica 2/2013:
179 599 427 EUR to the Azores, 172 900 573 EUR to Madeira. -/
def transferArt48 : Region → Int
  | .acores => eur 179599427
  | .madeira => eur 172900573

/-- Source: Lei 83-C/2013 [decreto] art. 140 n.º 2 (vigor 1900-01-01). Transfers under art. 49 of Lei Orgânica 2/2013:
71 839 771 EUR to the Azores, nothing to Madeira. -/
def transferArt49 : Region → Int
  | .acores => eur 71839771
  | .madeira => 0

/-- Source: Lei 83-C/2013 [decreto] art. 140 n.º 3 (vigor 1900-01-01). The transfers of n.º 1 and 2 already include every
amount due until the end of 2014 for adjustments under arts. 48 and 49 of the Lei Orgânica, so nothing further is due:
the total of the year for a region. -/
def totalTransfer (r : Region) : Int := transferArt48 r + transferArt49 r

/-- The Azores receive 251 439 198 EUR, Madeira 172 900 573 EUR, together 424 339 771 EUR. -/
theorem transfers_totals :
    totalTransfer .acores = eur 251439198 ∧ totalTransfer .madeira = eur 172900573 ∧
    totalTransfer .acores + totalTransfer .madeira = eur 424339771 := by
  decide

/-! ## Articles 152 to 157 and 163 -/

/-- Source: Lei 83-C/2013 [decreto] art. 152 n.º 1 (vigor 1900-01-01). Social security and CGA send the benefits paid in
the previous year to the AT until the end of February of each year, or the next working day. -/
def benefitsDataDeadline (year : Nat) : Date := passaFim (lastDay year 2)

/-- Source: Lei 83-C/2013 [decreto] art. 152 n.º 2 (vigor 1900-01-01). The AT sends the income declared in annexes A, B,
C, D and J of the IRS return 60 days after the deadline for filing the return. -/
def incomeDataDeadline (irsFilingDeadline : Date) : Date :=
  Date.ofDays (ccEnd calendario irsFilingDeadline.toDays 60)

/-- Source: Lei 83-C/2013 [decreto] art. 152 n.º 2 (vigor 1900-01-01). When the income changes, the AT sends the new data
until the end of the second month following the change. -/
def incomeChangeDeadline (change : Date) : Date :=
  let t := change.y * 12 + (change.m - 1) + 2
  passaFim (lastDay (t / 12) (t % 12 + 1))

/-- 31 August 2014 is a Sunday: a change of June is sent by 1 September. -/
example : incomeChangeDeadline ⟨2014, 6, 10⟩ = ⟨2014, 9, 1⟩ := by decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 154 n.º 2 (vigor 1900-01-01); DL 442/1991 [anexo] art. 72
n.º 1 b) (vigor 2015-04-07). The câmara decides on the new land use within 60 working days of the
date the release from the public domain or public purposes is found. -/
def deliberationDeadline (release : Date) : Date :=
  Date.ofDays (cpaEnd calendario false release.toDays 60)

/-- Found on 3 March 2014: Good Friday, 25 April and 1 May do not count; 10 June is later. -/
example : deliberationDeadline ⟨2014, 3, 3⟩ = ⟨2014, 5, 29⟩ := by decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 155 (vigor 1900-01-01). 50 % of the proceeds of the sale of goods forfeited to
the State go to the Fundo para a Modernização da Justiça; the remainder is the State's. -/
def fmjShare (proceeds : Int) : Int := proceeds * 50 / 100

/-- The Fund's share is half the proceeds, rounded down: `2 * fund ≤ proceeds < 2 * fund + 2`. -/
theorem fmjShare_half (p : Int) (_h : 0 ≤ p) : 2 * fmjShare p ≤ p ∧ p < 2 * fmjShare p + 2 := by
  unfold fmjShare; omega

/-- Source: Lei 83-C/2013 [decreto] art. 156 n.º 1 (vigor 1900-01-01). Mandatory deposits in the CGD existing on
1 January 2004 and not yet transferred are transferred immediately to the IGFEJ account. -/
def mustTransferImmediately (existedOn2004_01_01 alreadyTransferred : Bool) : Bool :=
  existedOn2004_01_01 && !alreadyTransferred

/-- Source: Lei 83-C/2013 [decreto] art. 156 n.º 2 (vigor 1900-01-01). Deposits found later: the IGFEJ may notify the CGD
to transfer them within 30 days (last day of the period, or the next working day). -/
def laterTransferDeadline (notified : Date) : Date :=
  Date.ofDays (ccEnd calendario notified.toDays 30)

/-- Notified on 21 March 2014, the 30th day is Easter Sunday, 20 April. -/
example : laterTransferDeadline ⟨2014, 3, 21⟩ = ⟨2014, 4, 21⟩ := by decide +kernel

/-- Prescription period in years: five, unless a special rule sets another.

Source: Lei 83-C/2013 [decreto] art. 157 n.º 1 (vigor 1900-01-01). -/
def prescriptionYears (specialLawYears : Option Nat) : Nat := specialLawYears.getD 5

/-- Whether the right to the return of a court deposit can still be exercised on the day `pedido`,
the period running from the notification of the right to apply for it (`notificacao`, `none` if the
holder was never notified). The end is passed from a Sunday or holiday.

Source: Lei 83-C/2013 [decreto] art. 157 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def depositRecoverable (specialLawYears : Option Nat) (notificacao : Option Date)
    (pedido : Date) : Bool :=
  notificacao.all (fun n =>
    decide (pedido ≤ passaFim (addMonths n (12 * prescriptionYears specialLawYears))))

/-- Source: Lei 83-C/2013 [decreto] art. 157 n.º 2 (vigor 1900-01-01). Prescribed sums are lost to the IGFEJ. -/
def prescribedSumsBelongToIgfej : Bool := true

/-- Without notification, no deposit prescribes. -/
theorem no_prescription_without_notification (s : Option Nat) (t : Date) :
    depositRecoverable s none t = true := by
  simp [depositRecoverable]

/-- Notified on 3 March 2014: the five years end on Sunday, 3 March 2019, and the right can still be
exercised on Monday. -/
example : depositRecoverable none (some ⟨2014, 3, 3⟩) ⟨2019, 3, 4⟩ = true ∧
    depositRecoverable none (some ⟨2014, 3, 3⟩) ⟨2019, 3, 5⟩ = false := by
  decide +kernel

/-- A special period of three years also ends: nothing is left to ask for in 2040. -/
example : depositRecoverable (some 3) (some ⟨2014, 3, 3⟩) ⟨2017, 3, 3⟩ = true ∧
    depositRecoverable (some 3) (some ⟨2014, 3, 3⟩) ⟨2017, 3, 4⟩ = false ∧
    depositRecoverable (some 3) (some ⟨2014, 3, 3⟩) ⟨2040, 1, 1⟩ = false := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 163 n.º 2 d) e f) (vigor 1900-01-01). Content of the authorized decree: the
guarantee mechanism applies only to municipalities with overdue debts to multimunicipal systems, after prior validation
by the DGAL, and only to municipalities bound to such systems. -/
def guaranteeMechanismApplies (boundToSystem hasOverdueDebt dgalValidated : Bool) : Prop :=
  boundToSystem = true ∧ hasOverdueDebt = true ∧ dgalValidated = true

/-- Source: Lei 83-C/2013 [decreto] art. 163 n.º 2 f) (vigor 1900-01-01). The guarantee covers only 80 % of the amounts
deposited or recorded; the rest may be used freely by the municipality. -/
def guaranteedAmount (deposited : Int) : Int := pct deposited 80000

/-- Source: Lei 83-C/2013 [decreto] art. 163 n.º 2 f) (vigor 1900-01-01). The part of the amounts that the municipality
can use freely. -/
def freeAmount (deposited : Int) : Int := deposited - guaranteedAmount deposited

/-- The guaranteed and the free parts add up to the deposited amount and the guaranteed part is at most 80 %. -/
theorem guarantee_split (d : Int) (_h : 0 ≤ d) :
    guaranteedAmount d + freeAmount d = d ∧ 100 * guaranteedAmount d ≤ 80 * d := by
  unfold freeAmount guaranteedAmount pct; omega

/-! ## Articles 176 and 177 -/

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 1 (vigor 1900-01-01). IRS surcharge: 3,5 % of the part of the taxable
income (englobamento plus the special-rate incomes) of residents that exceeds the annual value of the RMMG. -/
def surchargeBase (taxableIncome annualRmmg : Int) : Int := max 0 (taxableIncome - annualRmmg)

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 1 (vigor 1900-01-01). The surcharge before deductions. -/
def surcharge (taxableIncome annualRmmg : Int) : Int := pct (surchargeBase taxableIncome annualRmmg) 3500

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 2 a) (vigor 1900-01-01). Deduction of 2,5 % of the monthly RMMG for each
dependent or civil godchild who is not an IRS taxpayer. -/
def dependentsDeduction (rmmg : Int) (dependents : Nat) : Int := pct rmmg 2500 * dependents

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 2 (vigor 1900-01-01). Surcharge due: only the dependents deduction is
taken off, and what is due is not negative. -/
def surchargeDue (taxableIncome annualRmmg rmmg : Int) (dependents : Nat) : Int :=
  max 0 (surcharge taxableIncome annualRmmg - dependentsDeduction rmmg dependents)

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 2 b) (vigor 1900-01-01). Balance: surcharge due less the amounts withheld;
when the withholdings exceed the surcharge, the difference is refunded (negative balance). -/
def surchargeBalance (due withheld : Int) : Int := due - withheld

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 5 (vigor 1900-01-01). Withholding of 3,5 % of the part of the income
(after IRS withholding of art. 99 CIRS and compulsory social protection and health contributions) that exceeds the
monthly RMMG. -/
def surchargeWithholding (income irsWithheld contributions rmmg : Int) : Int :=
  pct (max 0 (income - irsWithheld - contributions - rmmg)) 3500

/-- Source: Lei 83-C/2013 [decreto] art. 176 n.º 7 (vigor 1900-01-01). Withholding is made when the income becomes due
or, if earlier, when it is paid or made available. -/
def withholdingMoment (due paid : Date) : Date := if paid < due then paid else due

/-- No surcharge when taxable income does not exceed the annual RMMG. -/
theorem no_surcharge_below (t a : Int) (h : t ≤ a) : surcharge t a = 0 := by
  unfold surcharge surchargeBase pct
  have : max 0 (t - a) = 0 := by omega
  rw [this]; simp

/-- The surcharge is monotone in the income. -/
theorem surcharge_mono (t₁ t₂ a : Int) (h : t₁ ≤ t₂) : surcharge t₁ a ≤ surcharge t₂ a := by
  unfold surcharge surchargeBase pct
  have : max 0 (t₁ - a) ≤ max 0 (t₂ - a) := by omega
  omega

/-- A withholding larger than the surcharge due gives a refund, one smaller gives an amount to pay. -/
theorem refund_iff (due withheld : Int) : surchargeBalance due withheld < 0 ↔ due < withheld := by
  unfold surchargeBalance; omega

/-- Source: Lei 83-C/2013 [decreto] art. 177 n.º 5 e 6 (vigor 1900-01-01). In 2014, gross income of categories A, B and
H of a taxpayer with disability counts for 90 %, but the part excluded cannot exceed 2500 EUR per category. -/
def disabilityTaxedIncome (gross : Int) : Int := max (pct gross 90000) (gross - eur 2500)

/-- The excluded part of the income is never above 2500 EUR (n.º 6) and the taxed part is never above the gross. -/
theorem disability_excluded_bound (g : Int) (_h : 0 ≤ g) :
    g - disabilityTaxedIncome g ≤ eur 2500 ∧ disabilityTaxedIncome g ≤ g := by
  unfold disabilityTaxedIncome pct eur; omega

/-- The excluded part is 10 % until the gross reaches about 25 000 EUR, and then stays at 2500 EUR. -/
theorem disability_cap_bites :
    eur 20000 - disabilityTaxedIncome (eur 20000) = eur 2000 ∧
    eur 40000 - disabilityTaxedIncome (eur 40000) = eur 2500 := by
  unfold disabilityTaxedIncome pct eur; decide

/-- Source: Lei 83-C/2013 [decreto] art. 177 n.º 8 (vigor 1900-01-01). Art. 55 n.º 3 a) CIRS applies to tax losses of
taxation periods starting on or after 1 January 2014. -/
def art55n3aApplies (periodStart : Date) : Prop := (⟨2014, 1, 1⟩ : Date) ≤ periodStart

/-- Source: Lei 83-C/2013 [decreto] art. 177 n.º 9 (vigor 1900-01-01). Until 31 January 2014, taxpayers under the simplified
regime of category B may freely opt for organized accounting. -/
def mayOptForOrganizedAccounting (simplifiedCategoryB : Bool) (optionDate : Date) : Prop :=
  simplifiedCategoryB = true ∧ optionDate ≤ ⟨2014, 1, 31⟩

/-! ## Article 196 -/

/-- Source: Lei 83-C/2013 [decreto] art. 196 n.º 1 (vigor 1900-01-01). Additional in 2014, in hundredths of a cent per
litre: petrol 0,005 EUR/l (50), road diesel and coloured and marked diesel 0,0025 EUR/l (25). -/
def additionalRate (petrol : Bool) : Nat := if petrol then 50 else 25

/-- Source: Lei 83-C/2013 [decreto] art. 196 n.º 1 (vigor 1900-01-01). Product of the additional, in hundredths of a cent,
for litres of petrol and of diesel. -/
def additionalProduct (petrolLitres dieselLitres : Nat) : Nat :=
  petrolLitres * additionalRate true + dieselLitres * additionalRate false

/-- Source: Lei 83-C/2013 [decreto] art. 196 n.º 3 (vigor 1900-01-01). The AT keeps 3 % of the product to cover collection
costs. -/
def atRetained (product : Nat) : Nat := product * 3 / 100

/-- Source: Lei 83-C/2013 [decreto] art. 196 n.º 1 e 3 (vigor 1900-01-01). Revenue of the permanent financial fund of
DL 63/2004: the product net of the AT's 3 %, up to 30 000 000 EUR a year (30 000 000 EUR × 100 cents × 100 hundredths of a cent). -/
def fundRevenue (product : Nat) : Nat := min (30000000 * 10000) (product - atRetained product)

/-- The fund and the AT together never receive more than the product. -/
theorem fund_plus_at_le_product (p : Nat) : fundRevenue p + atRetained p ≤ p := by
  unfold fundRevenue atRetained; omega

/-- The fund's revenue never exceeds 30 000 000 EUR a year. -/
theorem fund_cap (p : Nat) : fundRevenue p ≤ 30000000 * 10000 := by
  unfold fundRevenue; omega

end Law.Acts.Lei_83_C_2013.P004
