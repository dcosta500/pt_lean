import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# CIRE (`DL 53/2004 [anexo]`), batch 002: duties of the debtor, effects on contracts, verification of claims, liquidation

## Formalized
* **83** duties of the insolvent debtor, of its organs and employees; custody; refusal weighed for culpability.
* **89** no executions for estate debts in the first three months; which actions run as an annex.
* **98** general privilege of the requesting creditor (a quarter, at most 500 UC) and who holds it.
* **104** sale with retention of title and leasing; **107** forward transactions; **108** lease where the insolvent is
  the lessee; **115** assignment and pledge of future credits.
* **128** to **131**, **135** to **138**, **140**, **141**, **144**, **146**: claims, the list of recognised claims,
  challenges and answers, saneamento, evidence, hearing, sentence, separation of assets, late claims.
* **152** publicity of the estate; **155** report; **156** assembly after the report; **158** start of sales;
  **161** acts needing consent.

All 24 articles of the batch are formalized; none is triaged.

## Units and inputs
Money is an `Int` number of cents, days as day numbers (`Date.toDays`, plain `Nat`), months through `Date`. A fact that the statute leaves to judgment
(legitimate impediment, reasonable period, special relevance of an act, "prejudice") is a `Bool` input. The unit of
account (UC) and present values (the discounting of art. 91 n.º 2, which is not in this batch) are parameters.

## Readings
* Court periods: the insolvency process is urgent (art. 9 n.º 1), so periods run in judicial holidays (CPC 138 n.º 1:
  `cpcEnd` with `cont = true`); an end on a closed day moves to the next open one. "Oito" and "quinze dias" are one and
  two weeks (Código Civil 279.º d)): `procEnd C s 15 = procEnd C s 14` (`fifteen_days_are_fourteen`). Backward
  periods ("pelo menos oito dias antes", "15 dias" before a sale) are counted the same way and are not moved.
* 89 n.º 1: the day of the declaration is not in the bar, the corresponding day three months later is.
* 98 n.º 1: the quarter is rounded down to the cent; subordinated credits are left out of the base.
* 107 n.º 1: the party "consoante o caso" entitled to the difference is the buyer when the market price is above the
  agreed price and the seller when it is below.
* 108 n.º 3: when both a fixed term and a date of earlier denunciation by the insolvent exist, the claim runs to the earlier.
* 115: the credit is attached to the month in which it accrues; the cut-off is the last day of that month.
* 129: the DB text has two versions of n.º 4 (a long one that includes the cross-border notice, and a short one followed by
  an n.º 5 with the cross-border notice). The short version and n.º 5 are encoded; the long one says the same.
* 130 n.º 1: the 10 days run from the end of the 15-day period of 129 n.º 1, whenever the administrator really filed.
* 131 n.º 3: the time to answer runs from the notification when the answering holder was notified (134 n.º 4), and from
  the end of the 130 period otherwise.
* 141: the DB text has an item "a)" in n.º 1 that repeats n.º 2 a) (with "n.os 1 e 5" instead of "n.os 1 e 4" of art. 134).
  It is read as a duplication; n.º 2 a) is encoded.
* 144 n.º 2: the 5 days to contest run from the end of the 10-day edict, which is a dilation: the
  two are counted as one period of 15 days (CPC art. 142), not as the "quinze dias" of Código Civil
  279.º d). Another reading runs the 5 days of the debtor and of the administrator from their own
  citation.
* 146 n.º 1: citation is deemed made on the fifth day after publication.
* 146 n.º 4: "durante 30 dias" is 30 days of inaction.
* 155 n.º 3, 161 n.º 4: periods stated in days before an event are counted like forward periods.
* 155 n.º 3: "oito dias" is one week by Código Civil 279.º d), which 296.º applies to periods fixed
  by law. Counted as eight calendar days, filing would be a day earlier (`report_week_vs_eight`);
  this is a rule of counting, not a defect.
* 158 n.º 3: «dois dias úteis antes» counts back from the sale: there are two business days from the
  day of the notice, which counts, to the eve of the sale.

## Findings
None. Noted, not claimed:
* `notified_window_can_end_before_general`: read literally, 130 n.º 2 starts the 10 days of a creditor notified by registered
  letter at the third business day after dispatch, which can be earlier than the general end of the 15-day list period of
  129 n.º 1 plus 10 days; the creditor then has less time than strangers to the claim. The text may mean that a notice cannot
  shorten the general period; the module encodes the literal text.

## Left out
* 83 n.º 3 beyond the Bool; 128 n.º 4 beyond the allowed forms; the contents of 129 n.º 2 and 155 n.º 1 are checklists.
* 140 n.º 2 (graduation) is a classification only; no waterfall.
* 146 n.º 3 (the court clerk's record of the protest).
* 136 n.ºs 3, 6 and 8 (the form of the saneamento order) and 156 n.º 2 (what the assembly decides about establishments).
-/

namespace Law.Acts.DL_53_2004.P002
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears monthIndex)
open Law.Prazos (Cal cpcEnd addC ccEff)


/-- End of a court period of `n` days from `s` in the urgent insolvency process: continuous (art. 9 n.º 1 and CPC 138
n.º 1), "oito" and "quinze dias" as one and two weeks, an end on a closed day moved to the next open one. -/
def procEnd (C : Cal) (s : Nat) (n : Nat) : Nat := cpcEnd C true s (ccEff n)

/-- A calendar without any holiday, used in worked examples. -/
def plain : Cal := ⟨fun _ => false, fun _ => false, fun _ => false⟩

theorem fifteen_days_are_fourteen (C : Cal) (s : Nat) : procEnd C s 15 = procEnd C s 14 := by
  simp [procEnd, ccEff]

theorem procEnd_mono (C : Cal) (s : Nat) {n n' : Nat} (h : n ≤ n') : procEnd C s n ≤ procEnd C s n' := by
  unfold procEnd cpcEnd
  have := Law.Prazos.ccEff_mono h
  exact Law.Prazos.roll_mono _ (by simp; omega)

theorem procEnd_ge (C : Cal) (s : Nat) (n : Nat) : s + ccEff n ≤ procEnd C s n := by
  unfold procEnd cpcEnd
  exact Nat.le_trans (by simp) (Law.Prazos.roll_ge _ _)

/-- Number of days in a month never exceeds 31 and is at least 28. -/
theorem dim_bounds (y m : Nat) : 28 ≤ daysInMonth y m ∧ daysInMonth y m ≤ 31 := by
  unfold daysInMonth
  split <;> (try split) <;> omega

/-- Last day of the month `k` months after the month of `t`. -/
def monthEnd (t : Date) (k : Nat) : Date :=
  let n := monthIndex t + k
  ⟨n / 12, n % 12 + 1, daysInMonth (n / 12) (n % 12 + 1)⟩

/-! ## 83 — duties of the debtor and of related persons -/

/-- Who is bound: the debtor, a (current or former) director or member of the supervisory body, or an employee or
service provider (current or former). -/
inductive Role | debtor | organMember | employee
  deriving DecidableEq, Repr

/-- What the insolvent must do (alíneas a), b), c) of n.º 1). -/
inductive Duty | inform | appear | collaborate
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 83 n.º 1, 4 e 5 (vigor 1900-01-01). The debtor and the members of its organs owe all
three duties; employees and service providers owe only information and appearance, not the collaboration duty. -/
def Role.owes : Role → Duty → Bool
  | .debtor, _ => true
  | .organMember, _ => true
  | .employee, .inform => true
  | .employee, .appear => true
  | .employee, .collaborate => false

/-- A person, with the date on which the position ended (`none`: still held). -/
structure Bearer where
  role : Role
  ceased : Option Date

/-- Source: DL 53/2004 [anexo] art. 83 n.º 4 e 5 (vigor 1900-01-01). A former organ member or employee is bound if the
position was held "dentro dos dois anos anteriores ao início do processo": the two years after leaving reach the start. -/
def heldWithinTwoYears (start : Date) (ceased : Option Date) : Bool :=
  match ceased with
  | none => true
  | some c => decide (start ≤ addYears c 2)

/-- Source: DL 53/2004 [anexo] art. 83 n.º 1, 4 e 5 (vigor 1900-01-01). Is the person bound by the duty? The debtor must
be insolvent; the other persons must have held their position within two years before the start of the process. -/
def bound (insolvent : Bool) (start : Date) (b : Bearer) (d : Duty) : Bool :=
  insolvent && (match b.role with | .debtor => true | _ => heldWithinTwoYears start b.ceased) && b.role.owes d

/-- Source: DL 53/2004 [anexo] art. 83 n.º 1 b) (vigor 1900-01-01). Must the person appear in court now: the judge or the
administrator ordered it, and there is neither a legitimate impediment nor an express permission to send an attorney. -/
def mustAppearNow (ordered legitimateImpediment representationPermitted : Bool) : Bool :=
  ordered && !legitimateImpediment && !representationPermitted

/-- Source: DL 53/2004 [anexo] art. 83 n.º 2, 4 e 5 (vigor 1900-01-01). The judge orders that a bound person who was ordered
to appear and was absent without justification be brought in custody (the fine is additional). -/
def custodyMustBeOrdered (boundToAppear ordered absent justified : Bool) : Bool :=
  boundToAppear && ordered && absent && !justified

/-- Source: DL 53/2004 [anexo] art. 83 n.º 3 (vigor 1900-01-01). A refusal to inform or collaborate may count towards
qualifying the insolvency as culpable only if the judge, assessing it freely, so finds. -/
def refusalCountsForCulpability (refused judgeFindsRelevant : Bool) : Bool := refused && judgeFindsRelevant

/-- The collaboration duty (alínea c)) is owed by the debtor and by organ members but never by employees. -/
theorem employee_has_no_collaboration_duty (insolvent : Bool) (start : Date) (c : Option Date) :
    bound insolvent start ⟨.employee, c⟩ .collaborate = false := by
  simp [bound, Role.owes]

/-- Everything an employee owes the debtor owes too. -/
theorem employee_duties_within_debtor (d : Duty) (h : Role.employee.owes d = true) : Role.debtor.owes d = true := by
  cases d <;> simp [Role.owes] at *

/-- Custody needs an order to appear and an unjustified absence: an excused absence never leads to custody. -/
theorem no_custody_if_justified (b o a : Bool) : custodyMustBeOrdered b o a true = false := by
  simp [custodyMustBeOrdered]

/-- Persons who left their position more than two years before the start of the process are free of the duties. -/
theorem former_member_after_two_years_free (start c : Date) (h : addYears c 2 < start) :
    heldWithinTwoYears start (some c) = false := by
  have : ¬ start ≤ addYears c 2 := Nat.not_le.mpr h
  simp [heldWithinTwoYears, this]

/-! ## 89 — actions on estate debts -/

/-- An action about a debt of the insolvent estate. -/
inductive ActionKind
  | declarative
  | executive (tax : Bool)

/-- Source: DL 53/2004 [anexo] art. 89 n.º 1 (vigor 1900-01-01). May an execution for an estate debt be filed on `proposed`?
Not during the three months following the declaration (the declaration day is outside, the corresponding day three
months later is inside). -/
def executionBarred (declared proposed : Date) : Bool :=
  decide (declared < proposed) && decide (proposed ≤ addMonths declared 3)

/-- Source: DL 53/2004 [anexo] art. 89 n.º 2 (vigor 1900-01-01). Actions about estate debts, executive ones included, run
as an annex to the insolvency process, except executions for tax debts. -/
def runsAsAnnex : ActionKind → Bool
  | .declarative => true
  | .executive tax => !tax

theorem tax_execution_not_annexed : runsAsAnnex (.executive true) = false ∧ runsAsAnnex (.executive false) = true ∧
    runsAsAnnex .declarative = true := by decide

/-- The bar of n.º 1 is not a bar on the declaration day and is over once the three months have passed. -/
theorem execution_free_on_declaration_day (d : Date) : executionBarred d d = false := by
  have : ¬ d < d := fun h => Nat.lt_irrefl _ h
  simp [executionBarred, this]

/-! ## 98 — privilege of the requesting creditor -/

/-- A claim of the creditor, with its subordination. -/
structure ClaimAmt where
  amount : Int
  subordinated : Bool

/-- Total of the non-subordinated claims. -/
def nonSubordinated (cs : List ClaimAmt) : Int :=
  (cs.filter (fun c => !c.subordinated)).foldl (fun a c => a + c.amount) 0

/-- Source: DL 53/2004 [anexo] art. 98 n.º 1 (vigor 1900-01-01). Amount of the claim of the requesting creditor that is
covered by the general privilege on movables: a quarter of the non-subordinated credits, at most 500 UC (`uc` is
the cent value of the UC). -/
def privilegedAmount (nonSubTotal uc : Int) : Int := min (nonSubTotal / 4) (500 * uc)

/-- The privilege is a quarter of the claim at most, and never above 500 UC. -/
theorem privileged_bounds (t uc : Int) :
    4 * privilegedAmount t uc ≤ t ∧ privilegedAmount t uc ≤ 500 * uc := by
  unfold privilegedAmount; omega

/-- The 500 UC cap binds exactly from a claim of 2000 UC. -/
theorem cap_binds_iff (t uc : Int) : 500 * uc ≤ t / 4 ↔ 2000 * uc ≤ t := by omega

theorem privileged_mono (t t' uc : Int) (h : t ≤ t') : privilegedAmount t uc ≤ privilegedAmount t' uc := by
  unfold privilegedAmount; omega

/-- Subordinated claims add nothing to the base. -/
theorem subordinated_adds_nothing (c : ClaimAmt) (cs : List ClaimAmt) (h : c.subordinated = true) :
    nonSubordinated (c :: cs) = nonSubordinated cs := by
  simp [nonSubordinated, List.filter, h]

/-- A process brought by a creditor. -/
structure Proc where
  applicant : Nat
  filed : Nat
  prejudiced : Bool

/-- The earlier of two processes (the first on a tie). -/
def older (a b : Proc) : Proc := if b.filed < a.filed then b else a

/-- Source: DL 53/2004 [anexo] art. 98 n.º 2 (vigor 1900-01-01). Holder of the privilege: the creditor in whose process
the declaration was made, unless the continuation of an older process of another creditor was prejudiced by it; then the
oldest of those. -/
def privilegeHolder (declared : Proc) (others : List Proc) : Proc :=
  (others.filter (fun p => p.prejudiced && decide (p.filed < declared.filed))).foldl older declared

/-- Source: DL 53/2004 [anexo] art. 98 n.º 2 (vigor 1900-01-01). Spouses' case: the privilege on the own movables of the
presenting spouse and on his or her share of the common movables goes to the requester in the process begun first,
although it is suspended. -/
def spouseAssetsHolder (declared : Proc) (others : List Proc) : Proc :=
  others.foldl older declared

theorem foldl_older_le (l : List Proc) : ∀ init : Proc, (l.foldl older init).filed ≤ init.filed := by
  induction l with
  | nil => intro init; simp
  | cons p l ih =>
    intro init
    simp only [List.foldl_cons]
    have h1 := ih (older init p)
    have h2 : (older init p).filed ≤ init.filed := by unfold older; split <;> omega
    omega

/-- The holder's process is never later than the one in which the declaration was made. -/
theorem holder_not_later (declared : Proc) (others : List Proc) :
    (privilegeHolder declared others).filed ≤ declared.filed := foldl_older_le _ _

theorem spouse_holder_not_later (declared : Proc) (others : List Proc) :
    (spouseAssetsHolder declared others).filed ≤ declared.filed := foldl_older_le _ _

/-! ## 104 — sale with retention of title, leasing -/

/-- Source: DL 53/2004 [anexo] art. 104 n.º 1 e 2 (vigor 1900-01-01). When the insolvent is the seller (or the lessor in a
financial lease or a lease with a purchase clause), the other party may demand performance if the thing had been delivered
to it at the declaration. -/
def counterpartyMayDemandPerformance (insolventIsSellerOrLessor deliveredAtDeclaration : Bool) : Bool :=
  insolventIsSellerOrLessor && deliveredAtDeclaration

/-- Source: DL 53/2004 [anexo] art. 104 n.º 3 (vigor 1900-01-01). Earliest end of the period fixed to the administrator to
choose between performance and refusal, when the insolvent is the buyer or lessee and holds the thing: not before
five days after the assembly on the report, unless the thing may lose considerable value in that time and the other
party warned the administrator expressly. -/
def earliestOptionEnd (C : Cal) (fixedEnd assembly : Nat) (insolventIsBuyerOrLessee inPossession considerableLoss expressWarning : Bool) : Nat :=
  if insolventIsBuyerOrLessee && inPossession && !(considerableLoss && expressWarning)
  then max fixedEnd (procEnd C assembly 5) else fixedEnd

/-- Source: DL 53/2004 [anexo] art. 104 n.º 4 (vigor 1900-01-01). A retention-of-title clause in a sale of a specific thing
to the insolvent buyer binds the estate only if it was agreed in writing, at the latest when the thing was delivered. -/
def retentionOpposable (writtenOn : Option Nat) (delivery : Nat) : Bool :=
  match writtenOn with
  | some d => decide (d ≤ delivery)
  | none => false

/-- Source: DL 53/2004 [anexo] art. 104 n.º 5 (vigor 1900-01-01). Credit on the insolvency after the administrator refuses
performance: the seller or lessor receives the positive difference between the (discounted) instalments or rents to the end
of the contract and the value of the thing at refusal; the buyer or lessee receives the positive difference the other
way round. `pv` is the discounted sum. -/
def refusalClaim (otherIsSellerOrLessor : Bool) (pv value : Int) : Int :=
  if otherIsSellerOrLessor then max 0 (pv - value) else max 0 (value - pv)

/-- The seller-side and buyer-side claims are never both positive, and their difference is `pv - value`. -/
theorem refusal_claims_exclusive (pv value : Int) :
    (refusalClaim true pv value = 0 ∨ refusalClaim false pv value = 0) ∧
    (refusalClaim true pv value : Int) - refusalClaim false pv value = pv - value := by
  unfold refusalClaim; simp only [if_true, Bool.false_eq_true, if_false]; omega

/-- Without a written clause on or before delivery, the retention is lost against the estate. -/
theorem retention_needs_writing (delivery : Nat) : retentionOpposable none delivery = false := rfl

theorem option_end_never_earlier (C : Cal) (fixedEnd assembly : Nat) (a b c d : Bool) :
    fixedEnd ≤ earliestOptionEnd C fixedEnd assembly a b c d := by
  unfold earliestOptionEnd; split <;> omega

/-! ## 107 — forward transactions -/

/-- Source: DL 53/2004 [anexo] art. 107 n.º 1 (vigor 2004-09-15). Nat on which the market price is taken: the second day
after the declaration. -/
def marketPriceDay (declared : Date) : Date := declared.addDays 2

/-- Source: DL 53/2004 [anexo] art. 107 n.º 1 (vigor 2004-09-15). Does the rule apply: goods or financial performances
with a market price, to be delivered on a date or within a period that ends after the declaration. Then neither party
can demand performance. -/
def forwardRuleApplies (hasMarketPrice : Bool) (declared dueEnd : Date) : Bool :=
  hasMarketPrice && decide (declared < dueEnd)

/-- Source: DL 53/2004 [anexo] art. 107 n.º 1 (vigor 2004-09-15). Right of the buyer: the market price above the agreed
price. -/
def buyerForwardClaim (agreed market : Int) : Int := max 0 (market - agreed)

/-- Source: DL 53/2004 [anexo] art. 107 n.º 1 (vigor 2004-09-15). Right of the seller: the agreed price above the market
price. -/
def sellerForwardClaim (agreed market : Int) : Int := max 0 (agreed - market)

/-- Source: DL 53/2004 [anexo] art. 107 n.º 1 (vigor 2004-09-15). The difference is a credit on the insolvency when it is
owed by the insolvent (the buyer's claim when the seller is insolvent, the seller's when the buyer is). Otherwise it
is owed to the estate. -/
def forwardClaimIsInsolvencyCredit (claimHolderIsBuyer insolventIsSeller : Bool) : Bool :=
  if claimHolderIsBuyer then insolventIsSeller else !insolventIsSeller

/-- Source: DL 53/2004 [anexo] art. 107 n.º 2 (vigor 2004-09-15). The seller returns what was paid, and may set it off
against its own forward claim up to the lesser amount. Result: (refund still to pay, seller claim left). -/
def refundAfterSetOff (alreadyPaid sellerClaim : Int) : Int × Int :=
  (alreadyPaid - min alreadyPaid sellerClaim, sellerClaim - min alreadyPaid sellerClaim)

/-- Source: DL 53/2004 [anexo] art. 107 n.º 2 (vigor 2004-09-15). If the seller is the insolvent, the buyer's right to the
refund is a credit on the insolvency. -/
def refundIsInsolvencyCredit (insolventIsSeller : Bool) : Bool := insolventIsSeller

/-- Kinds of financial performance. -/
inductive Performance
  | securities (isShares : Bool) (stakeNum stakeDen : Nat) (merelyFinancialSettlement : Bool)
  | preciousMetals
  | indexedPayment (byExchangeRate byLegalInterest byUnitOfAccount byPriceOfOtherGoods : Bool)
  | option (overSecuritiesMetalsOrIndexedPayments : Bool)
  | other

/-- Source: DL 53/2004 [anexo] art. 107 n.º 3 (vigor 2004-09-15). The listed financial performances (the list is
"designadamente", so `other` is left to judgment through the extra input `judgedFinancial`): delivery of securities, except
shares of at least 10 % of the capital whose contractual settlement is not merely financial; precious metals; payments whose
amount depends on an exchange rate, the legal interest rate, a unit of account or the price of other goods or services;
options over these. -/
def isFinancialPerformance (judgedFinancial : Bool) : Performance → Bool
  | .securities isShares n d mf => !(isShares && decide (10 * d ≤ 100 * n) && !mf)
  | .preciousMetals => true
  | .indexedPayment a b c e => a || b || c || e
  | .option u => u
  | .other => judgedFinancial

/-- Source: DL 53/2004 [anexo] art. 107 n.º 4 (vigor 2004-09-15). Several financial deals under a framework contract that can
be ended only as a whole on default count as one bilateral contract. -/
def countsAsOneContract (underFrameworkContract endsOnlyUnitarilyOnDefault : Bool) : Bool :=
  underFrameworkContract && endsOnlyUnitarilyOnDefault

/-- Source: DL 53/2004 [anexo] art. 107 n.º 5 (vigor 2004-09-15). Forward transactions outside n.º 1 follow the refusal rule
of the sale with retention of title (the credit of its n.º 5). -/
def followsRefusalRule (hasMarketPrice : Bool) (declared dueEnd : Date) : Bool :=
  !forwardRuleApplies hasMarketPrice declared dueEnd

theorem forward_claims_exclusive (agreed market : Int) :
    buyerForwardClaim agreed market = 0 ∨ sellerForwardClaim agreed market = 0 := by
  unfold buyerForwardClaim sellerForwardClaim; omega

theorem setoff_conserves (paid sc : Int) :
    (refundAfterSetOff paid sc).1 + min paid sc = paid ∧ (refundAfterSetOff paid sc).2 + min paid sc = sc ∧
    0 ≤ (refundAfterSetOff paid sc).1 ∧ 0 ≤ (refundAfterSetOff paid sc).2 := by
  unfold refundAfterSetOff; simp only; omega

/-- Of the two sides, the party that is owed the forward difference is a creditor of the insolvency exactly when the
other side is the insolvent. -/
theorem forward_credit_side (b s : Bool) :
    forwardClaimIsInsolvencyCredit b s = true ↔ (b = true ∧ s = true) ∨ (b = false ∧ s = false) := by
  cases b <;> cases s <;> simp [forwardClaimIsInsolvencyCredit]

/-! ## 108 — lease where the insolvent is the lessee -/

/-- Source: DL 53/2004 [anexo] art. 108 n.º 1 (vigor 1900-01-01). Notice, in days, with which the administrator may always
denounce the lease: 60, or the shorter one that the law or the contract makes sufficient. -/
def denunciationNotice (sufficientShorterNotice : Option Nat) : Nat :=
  match sufficientShorterNotice with
  | some k => min 60 k
  | none => 60

/-- Source: DL 53/2004 [anexo] art. 108 n.º 2 (vigor 1900-01-01). Housing of the insolvent: the administrator cannot denounce;
he may declare that rents falling due more than 60 days after his declaration cannot be claimed in the insolvency. -/
def rentClaimableAfterDeclaration (administratorDeclared : Nat) (due : Nat) : Bool := decide (due ≤ administratorDeclared + 60)

/-- Source: DL 53/2004 [anexo] art. 108 n.º 2 (vigor 1900-01-01). Housing of the insolvent: the landlord's credit for losses
from an eviction for non-payment of some of those rents is limited to the rents of one quarter (`quarterRent`). -/
def evictionIndemnity (losses quarterRent : Int) : Int := min losses quarterRent

/-- Source: DL 53/2004 [anexo] art. 108 n.º 3 (vigor 1900-01-01). End of the period for which the denouncing administrator
owes the rents: the end of the fixed term, or the date on which the insolvent could otherwise have denounced; the earlier
one if both exist. -/
def indemnityPeriodEnd (term : Option Nat) (earliestOwnDenunciation : Option Nat) : Option Nat :=
  match term, earliestOwnDenunciation with
  | some a, some b => some (min a b)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- Source: DL 53/2004 [anexo] art. 108 n.º 3 (vigor 1900-01-01). Credit on the insolvency after denunciation: the rents of
the period between the effect of the denunciation and the end of the period, less the lessor's saved costs and the gains from
another use of the thing due to the early end (all updated to the date of effect). -/
def denunciationCredit (rentsInPeriod savedCosts gains : Int) : Int := max 0 (rentsInPeriod - savedCosts - gains)

/-- Days of rent covered by the credit: from the effect of the denunciation to the end of the period. -/
def coveredDays (effect : Nat) (periodEnd : Nat) : Nat := periodEnd - effect

/-- Why a lessor wants to terminate. -/
inductive Ground
  | unpaidRent (periodEnd : Date)
  | financialDeterioration
  | other

/-- Source: DL 53/2004 [anexo] art. 108 n.º 4 (vigor 1900-01-01). After the declaration the lessor may not ask for
resolution because of rents for a period before the declaration, or because the lessee's finances got worse. -/
def lessorMayRequestResolution (declared : Date) : Ground → Bool
  | .unpaidRent e => !decide (e < declared)
  | .financialDeterioration => false
  | .other => true

/-- Source: DL 53/2004 [anexo] art. 108 n.º 5 (vigor 1900-01-01). Thing not yet delivered at the declaration: the right to
resolve belongs to the administrator and to the lessor, and ceases once the other has fixed a reasonable period and it has
ended. -/
def mayResolveUndelivered (delivered : Bool) (otherFixedPeriodEnd : Option Nat) (reasonable : Bool) (today : Nat) : Bool :=
  !delivered && (match otherFixedPeriodEnd with
    | some e => !reasonable || decide (today ≤ e)
    | none => true)

theorem notice_never_above_60 (k : Option Nat) : denunciationNotice k ≤ 60 := by
  unfold denunciationNotice; split <;> omega

/-- Delaying the effect of the denunciation never lengthens the period the credit covers. -/
theorem later_effect_fewer_days (e e' end_ : Nat) (h : e ≤ e') : coveredDays e' end_ ≤ coveredDays e end_ := by
  unfold coveredDays; omega

theorem credit_nonneg (r c g : Int) : 0 ≤ denunciationCredit r c g := by
  unfold denunciationCredit; omega

/-- Rent debts from before the declaration and a worse financial situation never give the lessor a right to resolve. -/
theorem no_resolution_for_old_arrears_or_finances (declared e : Date) (h : e < declared) :
    lessorMayRequestResolution declared (.unpaidRent e) = false ∧
    lessorMayRequestResolution declared .financialDeterioration = false := by
  simp [lessorMayRequestResolution, h]

/-! ## 115 — assignment and pledge of future credits -/

/-- Kinds of credit that the debtor may have assigned or pledged. -/
inductive FutureCredit
  | labourOrServices
  | successorBenefit
  | leaseRents (administratorCannotEnd : Bool)
  | other

/-- Source: DL 53/2004 [anexo] art. 115 n.º 1 (vigor 2004-09-15). Last day of income that the assignment or pledge by an
individual debtor still covers: the rest of the month of the declaration and the 24 months after it. -/
def individualCutoff (declared : Date) : Date := monthEnd declared 24

/-- Source: DL 53/2004 [anexo] art. 115 n.º 2 (vigor 2004-09-15). Last day of rents still covered, whether or not the debtor
is an individual: the rest of the month of the declaration and the next month. -/
def rentCutoff (declared : Date) : Date := monthEnd declared 1

/-- Source: DL 53/2004 [anexo] art. 115 n.º 1 e 2 (vigor 2004-09-15). Is the assignment or pledge effective for income that
accrues on `accrual`? Income before the declaration always; later income only up to the cut-off of the kind of credit. -/
def assignmentEffective (individual : Bool) (declared accrual : Date) : FutureCredit → Bool
  | .labourOrServices => !individual || decide (accrual ≤ individualCutoff declared)
  | .successorBenefit => !individual || decide (accrual ≤ individualCutoff declared)
  | .leaseRents cannotEnd => !cannotEnd || decide (accrual ≤ rentCutoff declared)
  | .other => true

/-- Source: DL 53/2004 [anexo] art. 115 n.º 3 (vigor 2004-09-15). The debtor of the assigned credits may set them off against
debts to the estate, unless the set-off is barred by the general rule on set-off against the estate. -/
def debtorMaySetOff (barredByGeneralSetOffRule : Bool) : Bool := !barredByGeneralSetOffRule

theorem monthEnd_valid (t : Date) (k : Nat) : (monthEnd t k).d = daysInMonth (monthEnd t k).y (monthEnd t k).m := rfl

theorem monthEnd_key_lt (t : Date) {j k : Nat} (h : j < k) : (monthEnd t j).key < (monthEnd t k).key := by
  unfold monthEnd Date.key
  have h1 := dim_bounds ((monthIndex t + j) / 12) ((monthIndex t + j) % 12 + 1)
  have h2 := dim_bounds ((monthIndex t + k) / 12) ((monthIndex t + k) % 12 + 1)
  simp only
  omega

/-- The 24-month cut-off for individuals is later than the one-month cut-off for rents. -/
theorem rent_cutoff_earlier (t : Date) : (rentCutoff t).key < (individualCutoff t).key :=
  monthEnd_key_lt t (by decide)

/-- Lease rents that the administrator cannot end are covered for less time than wages of an individual: income accruing
in the second month after the declaration is lost for rents but kept for wages. -/
example : assignmentEffective true ⟨2026, 3, 10⟩ ⟨2026, 5, 15⟩ (.leaseRents true) = false ∧
    assignmentEffective true ⟨2026, 3, 10⟩ ⟨2026, 5, 15⟩ .labourOrServices = true := by decide

/-! ## 128 — filing of a claim -/

/-- What a creditor's request contains. -/
structure ClaimFiling where
  originDueDateCapitalInterest : Bool   -- a)
  conditionsIndicated : Bool            -- b)
  natureIndicated : Bool                -- c), nature
  isSecured : Bool
  secureAssetsAndRegistryData : Bool    -- c), for secured claims
  hasPersonalGuarantees : Bool
  guarantorsIdentified : Bool           -- d)
  moratoryRateIndicated : Bool          -- e)
  bankIdentifier : Bool                 -- f)
  documentsAttached : Bool

/-- Source: DL 53/2004 [anexo] art. 128 n.º 1 (vigor 2022-04-11). Does the request contain everything required: the items
a) to f), the assets and registry data when the claim is secured, the guarantors when there are personal guarantees, and
all the documents of proof at hand. -/
def filingComplete (f : ClaimFiling) : Bool :=
  f.originDueDateCapitalInterest && f.conditionsIndicated && f.natureIndicated &&
  (!f.isSecured || f.secureAssetsAndRegistryData) &&
  (!f.hasPersonalGuarantees || f.guarantorsIdentified) &&
  f.moratoryRateIndicated && f.bankIdentifier && f.documentsAttached

/-- Source: DL 53/2004 [anexo] art. 128 n.º 1 (vigor 2022-04-11). The claim is filed in time if on or before the last day
fixed in the declaration. -/
def filedInTime (deadline filedOn : Nat) : Bool := decide (filedOn ≤ deadline)

/-- How a creditor delivers its request. -/
inductive Delivery | electronic | inPerson | email | registeredMail
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 128 n.º 2 e 3 (vigor 2022-04-11). Delivery methods: represented creditors file
electronically; creditors without a lawyer may deliver at the administrator's professional address or send by e-mail or
registered mail. -/
def deliveryAllowed (represented : Bool) : Delivery → Bool
  | .electronic => true
  | _ => !represented

/-- Source: DL 53/2004 [anexo] art. 128 n.º 3 (vigor 2022-04-11). Nat by which the administrator must give the unrepresented
creditor proof of receipt: at once when delivered in person (signing on delivery), otherwise three days after receipt. -/
def receiptProofDay (C : Cal) (d : Delivery) (received : Nat) : Nat :=
  match d with
  | .inPerson => received
  | _ => procEnd C received 3

/-- Source: DL 53/2004 [anexo] art. 128 n.º 4 (vigor 2022-04-11). Forms accepted: the portal form, or the EU model form
where the EU insolvency regulation applies. -/
def formAccepted (portalForm euModelForm regulationApplies : Bool) : Bool :=
  portalForm || (euModelForm && regulationApplies)

/-- Source: DL 53/2004 [anexo] art. 128 n.º 5 (vigor 2022-04-11). A creditor must file its claim to be paid in the process,
even if a final decision already recognised it. -/
def mustFileToBePaid (wantsPaymentInProcess : Bool) (_recognisedByFinalDecision : Bool) : Bool := wantsPaymentInProcess

theorem unrepresented_only_off_portal (d : Delivery) (h : deliveryAllowed true d = true) : d = .electronic := by
  cases d <;> simp [deliveryAllowed] at *

theorem proof_within_three_days (C : Cal) (d : Delivery) (r : Nat) : receiptProofDay C d r ≤ procEnd C r 3 := by
  cases d <;> simp [receiptProofDay] <;> exact Nat.le_trans (by omega) (procEnd_ge C r 3)

/-! ## 129 — list of recognised and unrecognised claims -/

/-- Source: DL 53/2004 [anexo] art. 129 n.º 1 (vigor 2024-11-10). Last day for the administrator to file the lists and the
proposal for ranking: 15 days (two weeks, see `fifteen_days_are_fourteen`) after the end of the period for claims. -/
def listsDeadline (C : Cal) (claimsEnd : Nat) : Nat := procEnd C claimsEnd 15

/-- Source: DL 53/2004 [anexo] art. 129 n.º 1 e 3 (vigor 2024-11-10). The lists are alphabetical and cover claimants and
creditors known from the books or otherwise; each unrecognised creditor has a stated reason. -/
def listsComplete (alphabetical coversKnownCreditors rankingProposal reasonsForUnrecognised : Bool) : Bool :=
  alphabetical && coversKnownCreditors && rankingProposal && reasonsForUnrecognised

/-- Status of a creditor in the lists. -/
inductive ListStatus
  | recognisedAsClaimed
  | recognisedWithoutClaim
  | recognisedOtherTerms
  | notRecognised
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 129 n.º 4 (vigor 2024-11-10). Whom the administrator must notify: unrecognised creditors, and
those recognised without having claimed or on terms different from the claim. -/
def mustNotify : ListStatus → Bool
  | .recognisedAsClaimed => false
  | _ => true

/-- Source: DL 53/2004 [anexo] art. 129 n.º 5 (vigor 2024-11-10). The notice also follows the EU regulation when the known
creditor (tax and social security authorities included) is resident or seated in another Member State. -/
def needsRegulationNotice (status : ListStatus) (otherMemberState : Bool) : Bool := mustNotify status && otherMemberState

/-- Source: DL 53/2004 [anexo] art. 129 n.º 6 (vigor 2024-11-10). E-mail notice is allowed where the claim was filed by
e-mail, and is deemed made on the day it is sent. -/
def emailNoticeAllowed (claimFiledByEmail : Bool) : Bool := claimFiledByEmail

/-- Source: DL 53/2004 [anexo] art. 129 n.º 6 (vigor 2024-11-10). The e-mail notice is deemed made on the day of sending. -/
def emailNoticeDay (sent : Nat) : Nat := sent

theorem recognised_as_claimed_not_notified : mustNotify .recognisedAsClaimed = false := rfl

/-- The deadline is at least 14 days after the end of the claims period, and never earlier than any shorter period. -/
theorem lists_deadline_ge (C : Cal) (e : Nat) : e + 14 ≤ listsDeadline C e := by
  have := procEnd_ge C e 15
  simpa [ccEff] using this

/-! ## 130 — challenging the list -/

/-- Source: DL 53/2004 [anexo] art. 130 n.º 1 (vigor 2022-08-26). Last day to challenge the list: 10 days after the end of
the period of 129 n.º 1, counted from that deadline whenever the list was actually filed. -/
def challengeEnd (C : Cal) (claimsEnd : Nat) : Nat := procEnd C (listsDeadline C claimsEnd) 10

/-- Grounds of a challenge (n.º 1): a claim wrongly included or wrongly left out, or a wrong amount or ranking, in either
direction. -/
inductive ChallengeGround
  | unduePresence | undueExclusion | omittedConditions | amountTooHigh | amountTooLow | rankingTooHigh | rankingTooLow
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 130 n.º 2 (vigor 2022-08-26). Last day for a creditor notified by registered letter: 10
days counted from the third business day after dispatch. -/
def challengeEndNotified (C : Cal) (dispatched : Nat) : Nat := procEnd C (addC C.biz dispatched 3) 10

/-- Outcome of the stage after the period for challenges. -/
inductive AfterChallenges
  | sentenceHomologatingList      -- n.º 3: no challenge, immediate sentence
  | sentenceCorrectingManifestError
  | challengesToBeAnswered
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 130 n.º 3 (vigor 2022-08-26). With no challenges the judge at once gives the sentence of
verification and ranking, approving the administrator's list (and, if he agrees, the ranking proposal), except for a
manifest error. -/
def afterChallengePeriod (challenges : Nat) (manifestError : Bool) : AfterChallenges :=
  if challenges = 0 then (if manifestError then .sentenceCorrectingManifestError else .sentenceHomologatingList)
  else .challengesToBeAnswered

/-- Source: DL 53/2004 [anexo] art. 130 n.º 3 (vigor 2022-08-26). The judge may adopt the administrator's ranking proposal
only if he agrees with it. -/
def mayAdoptRankingProposal (judgeAgrees : Bool) : Bool := judgeAgrees

/-- A creditor notified by registered letter can have a window that ends before the general one if the administrator filed
the list early and dispatched at once (day 0 is the end of the claims period; the list is filed on day 1 and posted on
day 1; no holidays). -/
theorem notified_window_can_end_before_general :
    challengeEndNotified plain 1 < challengeEnd plain 0 := by decide

/-- A notified creditor's window is never shorter than 10 days after the third business day. -/
theorem notified_window_ge (C : Cal) (x : Nat) : x + 3 + 10 ≤ challengeEndNotified C x := by
  unfold challengeEndNotified
  have h := procEnd_ge C (addC C.biz x 3) 10
  have h2 := Law.Prazos.addC_ge C.biz x 3
  simp [ccEff] at h
  omega

/-- The general challenge window starts at least 14 days after the end of claims and lasts at least 10 days more. -/
theorem general_window_ge (C : Cal) (e : Nat) : e + 24 ≤ challengeEnd C e := by
  unfold challengeEnd
  have h := procEnd_ge C (listsDeadline C e) 10
  have h2 := lists_deadline_ge C e
  simp [ccEff] at h
  omega

/-! ## 131 — answers to challenges -/

/-- Source: DL 53/2004 [anexo] art. 131 n.º 2 (vigor 2004-09-15). Challenges that only the holder of the claim may answer: the
claim was wrongly included, a condition was omitted, the amount is excessive, or the ranking is higher than correct. -/
def onlyHolderMayAnswer : ChallengeGround → Bool
  | .unduePresence => true
  | .omittedConditions => true
  | .amountTooHigh => true
  | .rankingTooHigh => true
  | .undueExclusion => false
  | .amountTooLow => false
  | .rankingTooLow => false

/-- Source: DL 53/2004 [anexo] art. 131 n.º 1 e 2 (vigor 2004-09-15). Who may answer a challenge: the administrator and any
interested person who takes the opposite view, the debtor included; but for the four grounds of n.º 2 only the holder. -/
def mayAnswer (g : ChallengeGround) (isHolder isAdministratorOrOtherInterested : Bool) : Bool :=
  if onlyHolderMayAnswer g then isHolder else isHolder || isAdministratorOrOtherInterested

/-- Source: DL 53/2004 [anexo] art. 131 n.º 3 (vigor 2004-09-15). Last day to answer: 10 days after the end of the challenge
period, or after the holder's notification when the holder is the one answering. -/
def answerEnd (C : Cal) (challengeEnd : Nat) (holderNotifiedOn : Option Nat) : Nat :=
  match holderNotifiedOn with
  | some n => procEnd C n 10
  | none => procEnd C challengeEnd 10

/-- Source: DL 53/2004 [anexo] art. 131 n.º 3 (vigor 2004-09-15). Without an answer in time the challenge is upheld. -/
def challengeUpheldByDefault (answeredInTime : Bool) : Bool := !answeredInTime

theorem holder_always_may_answer (g : ChallengeGround) (o : Bool) : mayAnswer g true o = true := by
  cases g <;> simp [mayAnswer, onlyHolderMayAnswer]

theorem stranger_cannot_answer_inclusion (o : Bool) : mayAnswer .unduePresence false o = false := by
  simp [mayAnswer, onlyHolderMayAnswer]

theorem administrator_may_answer_exclusion : mayAnswer .undueExclusion false true = true := by
  simp [mayAnswer, onlyHolderMayAnswer]

/-! ## 135 to 138 — opinion, saneamento, evidence, hearing -/

/-- Source: DL 53/2004 [anexo] art. 135 (vigor 1900-01-01). Last day for the creditors' committee to file its opinion on the
challenges: 10 days after the end of the period for answers. -/
def opinionEnd (C : Cal) (answersEnd : Nat) : Nat := procEnd C answersEnd 10

/-- What happens to a claim at the saneamento. -/
inductive ClaimOutcome
  | verifiedByDeclaration       -- n.º 1: in the list and not challenged
  | recognisedInConciliation    -- n.º 2
  | recognisedOnTheFile         -- n.º 5
  | provisional                 -- n.º 7: needs evidence
  | manifestError               -- n.º 1 exception
  | stillOpen
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 136 n.º 1, 2, 5 e 7 (vigor 2022-04-11). Fate of a claim: an unchallenged claim in the list
is declared verified with the value of a sentence, except for a manifest error; a challenged claim is recognised if all
those present approve it at the conciliation, or if the evidence on the file allows it; if it needs evidence it is
provisionally verified. -/
def claimOutcome (challenged manifestErr approvedByAllPresent provableOnFile needsEvidence : Bool) : ClaimOutcome :=
  if !challenged then (if manifestErr then .manifestError else .verifiedByDeclaration)
  else if approvedByAllPresent then .recognisedInConciliation
  else if provableOnFile then .recognisedOnTheFile
  else if needsEvidence then .provisional
  else .stillOpen

/-- Source: DL 53/2004 [anexo] art. 136 n.º 1 (vigor 2022-04-11). The conciliation is held within the 10 days following the
order that designates it. -/
def conciliationEnd (C : Cal) (order : Nat) : Nat := procEnd C order 10

/-- Source: DL 53/2004 [anexo] art. 136 n.º 1 (vigor 2022-04-11). Who is summoned to the conciliation: everyone who filed
challenges or answers, the creditors' committee and the administrator. -/
def summonedToConciliation (filedChallengeOrAnswer isCommittee isAdministrator : Bool) : Bool :=
  filedChallengeOrAnswer || isCommittee || isAdministrator

/-- Source: DL 53/2004 [anexo] art. 136 n.º 2 (vigor 2022-04-11). In the conciliation a claim is recognised if all those
present approve it, and only on the terms they approve. -/
def approvedByAllPresent (votes : List Bool) : Bool := votes.all id

/-- Source: DL 53/2004 [anexo] art. 137 (vigor 1900-01-01). Last day for evidence to be taken before the hearing: 20 days from
the order that determined it; the evidence benefits all interested parties. -/
def evidenceEnd (C : Cal) (order : Nat) : Nat := procEnd C order 20

/-- Source: DL 53/2004 [anexo] art. 138 (vigor 1900-01-01). The hearing is set for one of the 10 days after the evidence has been
taken or the period in the letters has ended. -/
def hearingDateValid (evidenceDone hearing : Nat) : Bool := decide (evidenceDone < hearing) && decide (hearing ≤ evidenceDone + 10)

theorem one_dissent_blocks (v : List Bool) (h : false ∈ v) : approvedByAllPresent v = false := by
  unfold approvedByAllPresent
  simpa using h

/-- An empty room approves everything: with nobody present the conciliation rule recognises any claim submitted to it.
This follows the words "todos os presentes". -/
theorem nobody_present_vacuous : approvedByAllPresent [] = true := rfl

theorem unchallenged_is_verified (me : Bool) (a b c : Bool) :
    claimOutcome false me a b c = if me then .manifestError else .verifiedByDeclaration := by
  simp [claimOutcome]

theorem hearing_within_ten_days (e h : Nat) (ok : hearingDateValid e h = true) : e < h ∧ h ≤ e + 10 := by
  simpa [hearingDateValid] using ok

/-! ## 140 — sentence -/

/-- Source: DL 53/2004 [anexo] art. 140 n.º 1 (vigor 1900-01-01). Last day for the sentence of verification and ranking: 10 days
after the end of the hearing. -/
def sentenceEnd (C : Cal) (hearingEnd : Nat) : Nat := procEnd C hearingEnd 10

/-- Kind of ranking. -/
inductive Ranking | general | special
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 140 n.º 2 (vigor 1900-01-01). Ranking is general for the estate's assets and special for
assets subject to a real guarantee or a privilege. -/
def rankingOf (hasRealGuaranteeOrPrivilege : Bool) : Ranking := if hasRealGuaranteeOrPrivilege then .special else .general

/-- A kind of preference. -/
inductive Preference | judicialMortgage | seizure | otherRealGuarantee | privilege
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 140 n.º 3 (vigor 1900-01-01). The preference of a judicial mortgage or of a seizure is
disregarded in the ranking. -/
def preferenceCounts : Preference → Bool
  | .judicialMortgage => false
  | .seizure => false
  | .otherRealGuarantee => true
  | .privilege => true

/-- Class of a debt. -/
inductive DebtClass | estateDebt | other
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Court costs paid by the plaintiff or by the executing creditor
are debts of the estate. -/
def classOfCostsPaid (paidByPlaintiffOrExecutingCreditor : Bool) : DebtClass :=
  if paidByPlaintiffOrExecutingCreditor then .estateDebt else .other

/-! ## 141 — separation of assets -/

/-- Source: DL 53/2004 [anexo] art. 141 n.º 1 (vigor 2004-09-15). The rules on claims also apply to the spouse's claim to take
out own assets and his or her share of the common ones, and to claims to separate assets of third parties wrongly seized. -/
inductive SeparationClaim | spouse | thirdParty | otherAssetsNotFullyOwned
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 141 n.º 2 b) (vigor 2004-09-15). Last day to contest the claim: 10 days after the end of
the period fixed in the declaration. -/
def contestEnd (C : Cal) (claimsEnd : Nat) : Nat := procEnd C claimsEnd 10

/-- Source: DL 53/2004 [anexo] art. 141 n.º 2 b) (vigor 2004-09-15). Last day for the claimant's answer: the 5 days following
the period to contest. -/
def separationAnswerEnd (C : Cal) (claimsEnd : Nat) : Nat := procEnd C (contestEnd C claimsEnd) 5

/-- The parties at the hearing. -/
inductive Party | claimant | contestant
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 141 n.º 2 c) (vigor 2004-09-15). Order of speaking: claimants' lawyers first. -/
def speakingOrder (ps : List Party) : List Party :=
  ps.filter (· == Party.claimant) ++ ps.filter (· == Party.contestant)

/-- Source: DL 53/2004 [anexo] art. 141 n.º 3 (vigor 2004-09-15). The judge may order the separation on the administrator's
request, with the favourable opinion of the creditors' committee if there is one. -/
def judgeMayOrderSeparation (requestedByAdministrator committeeExists committeeFavourable : Bool) : Bool :=
  requestedByAdministrator && (!committeeExists || committeeFavourable)

/-- Source: DL 53/2004 [anexo] art. 141 n.º 4 (vigor 2004-09-15). For movables the claimant must prove the identity of what
belongs to him, unless the things are fungible. -/
def mustProveIdentity (movable fungible : Bool) : Bool := movable && !fungible

/-- Source: DL 53/2004 [anexo] art. 141 n.º 5 (vigor 2004-09-15). Goods sent on consignment or commission and sold on credit:
the principal may claim the price owed by the buyer, to collect it. -/
def principalMayClaimPrice (consignmentOrCommission soldOnCredit : Bool) : Bool := consignmentOrCommission && soldOnCredit

theorem claimants_speak_first (ps : List Party) (i : Nat) (h : i < (ps.filter (· == Party.claimant)).length) :
    (speakingOrder ps)[i]? = (ps.filter (· == Party.claimant))[i]? := by
  unfold speakingOrder
  rw [List.getElem?_append_left h]

/-- The answer period always ends at least 15 days after the end of the claims period (10 + 5). -/
theorem separation_answer_ge (C : Cal) (e : Nat) : e + 15 ≤ separationAnswerEnd C e := by
  have h1 := procEnd_ge C e 10
  have h2 := procEnd_ge C (contestEnd C e) 5
  unfold separationAnswerEnd contestEnd at *
  simp [ccEff] at h1 h2
  omega

/-! ## 144 — assets seized late -/

/-- Source: DL 53/2004 [anexo] art. 144 n.º 1 (vigor 1900-01-01). For assets seized after the end of the period for claims, the right
to restitution or separation may still be exercised in the 5 days after the seizure. -/
def lateSeizureRequestEnd (C : Cal) (claimsEnd seizure : Nat) : Option Nat :=
  if claimsEnd < seizure then some (procEnd C seizure 5) else none

/-- Source: DL 53/2004 [anexo] art. 144 n.º 2 (vigor 1900-01-01). Creditors are cited by edict of 10
days; the debtor and the administrator, cited as well, contest in the following 5 days. Last day to
contest, the edict and the 5 days counted as one period from the citation. -/
def lateSeizureCitation (C : Cal) (citation : Nat) : Nat := cpcEnd C true citation (10 + 5)

theorem late_contest_after_edict (C : Cal) (c : Nat) : c + 10 < lateSeizureCitation C c :=
  Nat.lt_of_lt_of_le (Nat.add_lt_add_left (by decide : 10 < 15) c) (Law.Prazos.roll_ge _ _)

/-- Citation on 5 March 2026: the last day to contest is Friday the 20th. -/
example : lateSeizureCitation Law.Prazos.calendario (Date.toDays ⟨2026, 3, 5⟩) =
    Date.toDays ⟨2026, 3, 20⟩ := by
  decide +kernel

theorem no_late_window_before_claims_end (C : Cal) (e s : Nat) (h : s ≤ e) : lateSeizureRequestEnd C e s = none := by
  simp [lateSeizureRequestEnd, Nat.not_lt.mpr h]

/-! ## 146 — later verification of claims -/

/-- Source: DL 53/2004 [anexo] art. 146 n.º 1 (vigor 2012-05-20). Creditors cited by the electronic edict are deemed cited five days
after its publication. -/
def citedOn (publication : Nat) : Nat := publication + 5

/-- What is sought in the late action. -/
inductive LateKind | separationOrRestitution | otherClaim
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 146 n.º 2 b) (vigor 2012-05-20). Last day for another claim: six months after the sentence
declaring the insolvency became final, or, if later, three months after the claim arose. -/
def lateClaimDeadline (final : Date) (arose : Option Date) : Date :=
  match arose with
  | some a => if (addMonths final 6) < (addMonths a 3) then addMonths a 3 else addMonths final 6
  | none => addMonths final 6

/-- Source: DL 53/2004 [anexo] art. 146 n.º 2 (vigor 2012-05-20). May the action be brought on `filed`? Restitution or
separation: at any time. Another claim: not by a creditor already notified of the list, unless its claim arose later; and
within the deadline. -/
def lateActionAllowed (kind : LateKind) (notifiedOfList claimArosePostNotice : Bool) (final : Date) (arose : Option Date)
    (filed : Date) : Bool :=
  match kind with
  | .separationOrRestitution => true
  | .otherClaim => (!notifiedOfList || claimArosePostNotice) && decide (filed ≤ lateClaimDeadline final arose)

/-- Source: DL 53/2004 [anexo] art. 146 n.º 4 (vigor 2012-05-20). The action lapses, and the protest with it, if the plaintiff
negligently leaves it without steps for 30 days. -/
def actionLapses (negligent : Bool) (idleDays : Nat) : Bool := negligent && decide (30 ≤ idleDays)

theorem late_deadline_ge_six_months (final : Date) (a : Option Date) :
    addMonths final 6 ≤ lateClaimDeadline final a := by
  unfold lateClaimDeadline
  cases a with
  | none => exact Nat.le_refl _
  | some a =>
    simp only
    split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

theorem notified_creditor_cannot_sue_for_old_claims (final filed : Date) (a : Option Date) :
    lateActionAllowed .otherClaim true false final a filed = false := by
  simp [lateActionAllowed]

theorem separation_never_time_barred (n c : Bool) (f : Date) (a : Option Date) (g : Date) :
    lateActionAllowed .separationOrRestitution n c f a g = true := rfl

/-! ## 152 — publicity of the estate -/

/-- Source: DL 53/2004 [anexo] art. 152 n.º 1 (vigor 2017-07-01). The administrator publishes the composition of the estate once
liquidation has started or an advance sale is to be made, and proves it in the file within five days. -/
def publicationRequired (liquidationStarted advanceSale : Bool) : Bool := liquidationStarted || advanceSale

/-- Source: DL 53/2004 [anexo] art. 152 n.º 1 (vigor 2017-07-01). Last day to prove the publication in the file: five days. -/
def publicationProofEnd (C : Cal) (published : Nat) : Nat := procEnd C published 5

/-- Source: DL 53/2004 [anexo] art. 152 n.º 2 (vigor 2017-07-01). If the estate includes an enterprise the notice says so and,
where applicable, the assets by business area and that the sale will preferably be as a whole. -/
def noticeComplete (includesEnterprise mentionsEnterprise breaksDownByArea statesPreferenceForWhole : Bool)
    (breakdownApplicable : Bool) : Bool :=
  !includesEnterprise || (mentionsEnterprise && (!breakdownApplicable || breaksDownByArea) && statesPreferenceForWhole)

/-- Source: DL 53/2004 [anexo] art. 152 n.º 3 (vigor 2017-07-01). Assets found and seized after liquidation began follow the same
rules. -/
def laterAssetsFollowSameRules (foundAfterLiquidationBegan : Bool) : Bool := foundAfterLiquidationBegan

/-! ## 155 — report of the administrator -/

/-- Source: DL 53/2004 [anexo] art. 155 n.º 1 (vigor 1900-01-01). The report contains the five items; the remuneration for the
plan is required only when a plan seems advisable. -/
def reportComplete (analysisOfDebtorDocuments accountingOpinion prospectsAndCreditorsScenarios : Bool)
    (planAdvisable remunerationForPlan : Bool) (otherImportantElements : Bool) : Bool :=
  analysisOfDebtorDocuments && accountingOpinion && prospectsAndCreditorsScenarios &&
  (!planAdvisable || remunerationForPlan) && otherImportantElements

/-- Source: DL 53/2004 [anexo] art. 155 n.º 2 (vigor 1900-01-01). The inventory and the provisional list of creditors are annexed. -/
def annexesComplete (inventory provisionalList : Bool) : Bool := inventory && provisionalList

/-- Source: DL 53/2004 [anexo] art. 155 n.º 3 (vigor 1900-01-01). Latest day to file the report: eight days (one week) before
the assembly. -/
def reportLatest (assembly : Nat) : Nat := assembly - ccEff 8

/-- The same with "oito dias" read as eight calendar days. -/
def reportLatestLiteral (assembly : Nat) : Nat := assembly - 8

theorem report_week_vs_eight (a : Nat) (h : 8 ≤ a) : reportLatest a = reportLatestLiteral a + 1 := by
  simp [reportLatest, reportLatestLiteral, ccEff]; omega

/-! ## 156 — assembly on the report -/

/-- The state of a suspension of liquidation. -/
structure Suspension where
  start : Nat                     -- day of the deliberation
  planFiledOn : Option Nat
  failedOn : Option Nat          -- plan not admitted, approved or approved by the court
  revokedOn : Option Nat         -- n.º 6

/-- Source: DL 53/2004 [anexo] art. 156 n.º 4 (vigor 1900-01-01). The administrator has 60 days from the deliberation to present
the plan. -/
def planDeadline (C : Cal) (s : Suspension) : Nat := procEnd C s.start 60

/-- Source: DL 53/2004 [anexo] art. 156 n.º 3, 4 e 6 (vigor 1900-01-01). Is liquidation suspended on `today`? It stops if no plan
was presented within 60 days, if the plan is not admitted, approved or homologated, or if the assembly revokes it. -/
def suspended (C : Cal) (s : Suspension) (today : Nat) : Bool :=
  decide (s.start ≤ today) &&
  (match s.planFiledOn with
    | some f => decide (f ≤ planDeadline C s) || decide (today ≤ planDeadline C s)
    | none => decide (today ≤ planDeadline C s)) &&
  (match s.failedOn with | some d => decide (today < d) | none => true) &&
  (match s.revokedOn with | some d => decide (today < d) | none => true)

/-- Source: DL 53/2004 [anexo] art. 156 n.º 5 (vigor 1900-01-01). Suspension does not stop the advance sale of perishable assets;
other sales are stopped while it lasts. -/
def saleAllowedDuringSuspension (C : Cal) (s : Suspension) (today : Nat) (advanceSaleOfPerishable : Bool) : Bool :=
  advanceSaleOfPerishable || !suspended C s today

/-- Source: DL 53/2004 [anexo] art. 156 n.º 1 (vigor 1900-01-01). Those who must be given the opportunity to speak on the
report in the assembly. -/
def hearingOpportunityGiven (debtor creditorsCommittee workersRepresentatives : Bool) : Bool :=
  debtor && creditorsCommittee && workersRepresentatives

/-- Without a plan presented by the 60th day, the suspension is over afterwards. -/
theorem no_plan_no_suspension_after_deadline (C : Cal) (s : Suspension) (h : s.planFiledOn = none) (t : Nat)
    (ht : planDeadline C s < t) : suspended C s t = false := by
  have : ¬ t ≤ planDeadline C s := Nat.not_le.mpr ht
  simp [suspended, h, this]

/-- Once suspension has ended by failure of the plan it does not return. -/
theorem failed_plan_ends_suspension (C : Cal) (s : Suspension) (d t : Nat) (hd : s.failedOn = some d) (ht : d ≤ t) :
    suspended C s t = false := by
  have : ¬ t < d := Nat.not_lt.mpr ht
  simp [suspended, hd, this]

/-- The sale of perishable assets is never blocked by the suspension. -/
theorem perishables_always_sellable (C : Cal) (s : Suspension) (t : Nat) :
    saleAllowedDuringSuspension C s t true = true := rfl

/-! ## 158 — start of the sales -/

/-- Source: DL 53/2004 [anexo] art. 158 n.º 1 (vigor 2022-04-11). Sales start once the declaration is final and the assembly on the
report has been held, unless the creditors resolved otherwise. -/
def salesMayStart (declarationFinal assemblyHeld creditorsOpposed : Bool) : Bool := declarationFinal && assemblyHeld && !creditorsOpposed

/-- Source: DL 53/2004 [anexo] art. 158 n.º 1 (vigor 2022-04-11). Last day to file the liquidation plan: 10 days from the day
of the assembly. -/
def liquidationPlanEnd (C : Cal) (assembly : Nat) : Nat := procEnd C assembly 10

/-- Source: DL 53/2004 [anexo] art. 158 n.º 2 (vigor 2022-04-11). The administrator must promote the advance sale of assets that
cannot or should not be kept because of deterioration or depreciation. -/
def advanceSaleRequired (cannotBeKept shouldNotBeKept : Bool) : Bool := cannotBeKept || shouldNotBeKept

/-- The notice of an advance sale to the debtor, the committee and the judge must be given at least
two business days before the sale: two of them from the day of the notice to the eve of the sale
(«com a antecedência de, pelo menos, dois dias úteis antes da realização da venda»).

Source: DL 53/2004 [anexo] art. 158 n.º 3 (vigor 2022-04-11); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def advanceSaleNoticeOk (C : Cal) (notice sale : Nat) : Bool :=
  decide (addC C.biz (notice - 1) 2 < sale)

/-- Who may ask the judge to prevent the advance sale (n.º 4); the judge may also act of his own motion. -/
inductive Requester | debtor | creditorsCommittee | insolvencyCreditor | estateCreditor | judgeOwnMotion | stranger
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 158 n.º 4 (vigor 2022-04-11). The judge may prevent the sale on his own initiative or on
request of the debtor, the committee, or any creditor of the insolvency or of the estate; the decision cannot be appealed. -/
def mayRequestPrevention : Requester → Bool
  | .stranger => false
  | _ => true

/-- Source: DL 53/2004 [anexo] art. 158 n.º 4 (vigor 2022-04-11). The decision on preventing the advance sale cannot be appealed. -/
def preventionDecisionAppealable : Bool := false

/-- Source: DL 53/2004 [anexo] art. 158 n.º 5 (vigor 2022-04-11). The request must state its reasons; an alternative is
required only where one seems possible. -/
def preventionRequestAdmissible (statesReasons : Bool) (alternativePossible givesAlternative : Bool) : Bool :=
  statesReasons && (!alternativePossible || givesAlternative)

theorem notice_two_business_days (C : Cal) (n s : Nat) (h : advanceSaleNoticeOk C n s = true) : n + 2 ≤ s := by
  have := Law.Prazos.addC_ge C.biz (n - 1) 2
  have h' : addC C.biz (n - 1) 2 < s := by simpa [advanceSaleNoticeOk] using h
  omega

/-- A notice on a Friday cannot be followed by a sale on the Saturday or the Sunday (no holidays). -/
example : advanceSaleNoticeOk plain (Law.Date.toDays ⟨2026, 12, 11⟩) (Law.Date.toDays ⟨2026, 12, 12⟩) = false := by decide

/-- A notice on Sunday 13 December 2026 is too late for a sale on Tuesday the 15th; one on Thursday
the 10th is in time for a sale on Saturday the 12th. -/
example :
    advanceSaleNoticeOk plain (Date.toDays ⟨2026, 12, 13⟩) (Date.toDays ⟨2026, 12, 15⟩) = false ∧
    advanceSaleNoticeOk plain (Date.toDays ⟨2026, 12, 10⟩) (Date.toDays ⟨2026, 12, 12⟩) = true := by
  decide

/-! ## 161 — acts needing consent -/

/-- The facts of an act that may be of special relevance. -/
structure ActFacts where
  saleOfEnterpriseEstablishmentOrStock : Bool
  disposalOfAssetNeededBeforeClosure : Bool
  disposalOfStakeForLastingRelationship : Bool
  acquisitionOfRealEstate : Bool
  newLongTermContract : Bool
  assumesOthersObligationsOrGuarantees : Bool
  enterpriseAsset : Bool
  value : Int
  currentAsset : Bool
  easilyReplaced : Bool
  judgedSpecialUnderCriteria : Bool

/-- Source: DL 53/2004 [anexo] art. 161 n.º 3 g) (vigor 1900-01-01). Disposal of an enterprise asset for 10 000 euros or more
and at least 10 % of the value of the estate at the declaration, unless it is a current asset or easily replaced. -/
def highValueDisposal (f : ActFacts) (estateValueAtDeclaration : Int) : Bool :=
  f.enterpriseAsset && decide (1000000 ≤ f.value) && decide (estateValueAtDeclaration ≤ 10 * f.value) &&
  !f.currentAsset && !f.easilyReplaced

/-- Source: DL 53/2004 [anexo] art. 161 n.º 1 a 3 (vigor 1900-01-01). Is the act of special relevance: one of the listed acts
(alíneas a) to g)), or another one that the judgment under n.º 2 (risks, effects on the process, creditors' prospects,
recovery) places there. -/
def specialRelevance (f : ActFacts) (estateValueAtDeclaration : Int) : Bool :=
  f.saleOfEnterpriseEstablishmentOrStock || f.disposalOfAssetNeededBeforeClosure || f.disposalOfStakeForLastingRelationship ||
  f.acquisitionOfRealEstate || f.newLongTermContract || f.assumesOthersObligationsOrGuarantees ||
  highValueDisposal f estateValueAtDeclaration || f.judgedSpecialUnderCriteria

/-- Who consents. -/
inductive Consenter | committee | assembly
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 161 n.º 1 (vigor 1900-01-01). The creditors' committee consents, or the assembly if there is
no committee. -/
def consenter (committeeExists : Bool) : Consenter := if committeeExists then .committee else .assembly

/-- Source: DL 53/2004 [anexo] art. 161 n.º 4 (vigor 1900-01-01). A private sale of special relevance must be communicated, with
the buyer and the conditions, to the committee (if any) and to the debtor at least 15 days (two weeks) before the transaction. -/
def communicationInTime (communicated transaction : Nat) : Bool := decide (communicated + ccEff 15 ≤ transaction)

/-- Source: DL 53/2004 [anexo] art. 161 n.º 4 (vigor 1900-01-01). The communication goes to the committee, if there is one, and to the debtor. -/
def communicationAddressees (committeeExists committeeNotified debtorNotified : Bool) : Bool :=
  (!committeeExists || committeeNotified) && debtorNotified

/-- Source: DL 53/2004 [anexo] art. 161 n.º 5 (vigor 1900-01-01). The judge must stop the sale and call the assembly to consent
if asked by the debtor, or by a creditor or group whose claims reach at least one fifth of the non-subordinated claims, and
the applicant shows it is plausible that a sale to someone else would be better for the estate. -/
def judgeMustStopSale (specialPrivateSale byDebtor : Bool) (applicantClaims nonSubordinatedTotal : Int)
    (plausiblyBetterOffer : Bool) : Bool :=
  specialPrivateSale && (byDebtor || decide (nonSubordinatedTotal ≤ 5 * applicantClaims)) && plausiblyBetterOffer

/-- For an estate of 100 000 euros or less the 10 % limb of g) adds nothing to the 10 000 euro floor. -/
theorem high_value_floor_dominates (f : ActFacts) (estate : Int) (h : estate ≤ 10000000) :
    highValueDisposal f estate = (f.enterpriseAsset && decide (1000000 ≤ f.value) && !f.currentAsset && !f.easilyReplaced) := by
  unfold highValueDisposal
  by_cases h1 : 1000000 ≤ f.value
  · have : estate ≤ 10 * f.value := by omega
    simp [h1, this]
  · simp [h1]

/-- For an estate above 100 000 euros the percentage binds: a disposal qualifies only if it is worth more than the
10 000 euro floor (a tenth of the estate is then above the floor). -/
theorem high_value_percentage_binds (f : ActFacts) (estate : Int) (h : 10000000 < estate)
    (hv : highValueDisposal f estate = true) : 1000000 < f.value := by
  simp [highValueDisposal] at hv
  omega

/-- Two weeks, not 15 days: the notice may come 14 days before. -/
theorem notice_fourteen_days (t : Nat) (h : 14 ≤ t) : communicationInTime (t - 14) t = true := by
  simp [communicationInTime, ccEff]; omega

/-- A debtor's request needs no threshold of claims; a creditor's needs one fifth. -/
theorem debtor_needs_no_threshold (a n : Int) : judgeMustStopSale true true a n true = true := by
  simp [judgeMustStopSale]

end Law.Acts.DL_53_2004.P002
