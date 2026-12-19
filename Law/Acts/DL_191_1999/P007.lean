import Law.Common

/-!
# DL 191/1999 (Regime da Tesouraria do Estado), annex, selected articles (batch 007)

## Articles formalized
* 14: incorrect DUC: the revenue service supplies the defect; if the DUC was filled in by the debtor and the service
  cannot supply it, the debtor is notified with a period fixed between 15 and 60 days.
* 15: means of payment (n.º 1), combination of means (n.º 2), refusal of a means whose amount differs from the
  revenue, except cash (n.º 3), refund of excess only from 5 euros (n.º 4), reversion to the State of an excess not
  claimed within three months of detection (n.º 5).
* 16: acceptance of cheques (four cumulative requisites, undated cheques dated by the collector, non-acceptance
  otherwise), refusal by the drawee bank on insufficient balance, and the portaria on mandatory certified cheques.
* 22: failure to pay within the voluntary period: mora and extraction of the certidão de dívida, the special-law
  exception and its limit in n.º 5, competence for interest, and the 30-day remittance of the certidão.
* 38: carry-over of balances between years, by account class (terceiros / disponibilidades) and side.
* 42: monthly accounting information to the DGO by the 15th of the following month; December by 15 February.
* 44: five-year retention of accounting documents.

## Modelling choices and readings
* "Três meses", "seis meses", "cinco anos" are counted by calendar months on the same day of the month, clamped to
  the last day of a shorter month (`addMonths`). This counting rule is a modelling choice, not read from the act.
* 15 n.º 4-5 and 16 n.º 4-5 are permissions ("poderá", "pode"); they are encoded as what is *allowed*. Whether the
  administration actually refunds or refuses is not decided.
* 38 n.º 2: the six months are read as counted from 1 January of the following year (the act does not say).
* 38 n.º 3-4: whether the balances excepted in n.º 3 (art. 30 n.º 1 c) and e)) are also subject to the annual
  Orçamento limit of n.º 4 ("Os saldos devedores referidos no número anterior") is a flag `exceptedUnderLimit`;
  `art38_readings_differ` gives the exact cases. The limit and its exceptions come from each year's Lei do
  Orçamento and are parameters.
* 44 n.º 3: the five years are read as counted from the date of archiving (the act gives no trigger).

## Notes (not findings)
* 15 n.º 3 makes refusal of a differing amount discretionary ("podem ser recusados"); for cheques 16 n.º 1 a) and
  n.º 3 make it mandatory. Special rule over general rule: `cheque_wrong_amount_never_accepted`.
* 16 n.º 1 a) requires the cheque amount to equal the whole DUC, so a cheque can never be one of several means
  combined under 15 n.º 2 for a positive DUC (`cheque_excludes_split`). This narrows 15 n.º 2 for cheques; read as
  intended, not a contradiction.
* 16 n.º 1 b)-n.º 2: an undated cheque always satisfies the date requisite (`undated_meets_date_req`); a
  post-dated cheque never does.
* 42: December information gets two months instead of one (`december_extra_month`).

## Findings
None.

## Left out
Arts. 48 and 49 (transitional rules expired 31 Dec 2001 and 31 Dec 1999) are triaged. Organisational content inside
the formalized articles (who regularizes in 14 n.º 1 beyond the decision, archive location in 44 n.º 1-2, the
content of the DGO balancete in 42 n.º 1, the limits of DL 454/91 arts. 8-9 referred to in 16 n.º 4, which are a
`Bool` input).
-/

namespace Law.Acts.DL_191_1999.P007

open Law

/-- Calendar-month addition, day clamped to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Article 14 -/

/-- What happens to a DUC with incorrections that prevent its processing after payment. -/
inductive DucFix
  | none            -- no blocking incorrection
  | serviceSupplies -- the service administering the revenue supplies it
  | notifyDebtor    -- the debtor is notified to supply it
  deriving DecidableEq, Repr

/-- Source: DL 191/1999 [anexo] art. 14 n.º 1-2 (vigor 1900-01-01). Who supplies an incorrect DUC: the service, unless the debtor filled it and the service cannot. -/
def art14Fix (blockingIncorrection filledByDebtor serviceCanSupply : Bool) : DucFix :=
  if !blockingIncorrection then .none
  else if filledByDebtor && !serviceCanSupply then .notifyDebtor
  else .serviceSupplies

/-- Source: DL 191/1999 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The period fixed in the notification must lie between 15 and 60 days. -/
def art14PeriodValid (days : Nat) : Bool := 15 ≤ days && days ≤ 60

/-- The debtor is only ever notified when the debtor filled in the DUC and the service cannot supply the defect. -/
theorem art14_notify_iff (b f s : Bool) :
    art14Fix b f s = .notifyDebtor ↔ b = true ∧ f = true ∧ s = false := by
  cases b <;> cases f <;> cases s <;> simp [art14Fix]

/-! ## Article 15 -/

/-- Means of payment of art. 15 n.º 1. -/
inductive Means
  | cash                 -- a) moeda corrente
  | cheque               -- b)
  | debit                -- b) débito em conta
  | accountTransfer      -- b) transferência conta a conta
  | fundsTransfer        -- b) transferência de fundos
  | otherBankingOrLegal  -- c)
  deriving DecidableEq, Repr

/-- One payment component: a means and its amount. -/
structure Component where
  means : Means
  amount : Cents
  deriving Repr

/-- Source: DL 191/1999 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Refusal of a means whose amount differs from the revenue it pays is allowed, except for cash. -/
def art15MayRefuse (c : Component) (revenue : Cents) : Bool :=
  c.means != .cash && c.amount != revenue

/-- Source: DL 191/1999 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Several means may be combined: the components together must cover the DUC. -/
def art15Covers (cs : List Component) (revenue : Cents) : Bool :=
  (cs.map (·.amount)).foldl (· + ·) 0 == revenue

/-- Source: DL 191/1999 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Refund of an excess collected is allowed only if it is 5 euros (500 cents) or more. -/
def art15RefundAllowed (excess : Cents) : Bool := 500 ≤ excess

/-- Source: DL 191/1999 [anexo] art. 15 n.º 5 (vigor 1900-01-01). End of the three-month claim period counted from detection of the error. -/
def art15ClaimDeadline (detected : Date) : Date := addMonths detected 3

/-- Source: DL 191/1999 [anexo] art. 15 n.º 5 (vigor 1900-01-01). The excess reverts to the State once the three months have run with no claim within them. -/
def art15RevertsToState (detected today : Date) (claim : Option Date) : Bool :=
  let dl := art15ClaimDeadline detected
  decide (dl < today) &&
    match claim with
    | none => true
    | some c => decide (dl < c)

/-- A cash component is never refusable, whatever its amount. -/
theorem cash_never_refused (a r : Cents) : art15MayRefuse ⟨.cash, a⟩ r = false := by
  simp [art15MayRefuse]

/-- A timely claim prevents reversion. -/
theorem timely_claim_blocks_reversion (d t c : Date) (h : c ≤ art15ClaimDeadline d) :
    art15RevertsToState d t (some c) = false := by
  simp only [art15RevertsToState]
  have : ¬ (art15ClaimDeadline d < c) := by
    intro h'; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h' h)
  simp [this]

/-! ## Article 16 -/

/-- A cheque presented in payment of a DUC. -/
structure Cheque where
  amount : Cents
  issueDate : Option Date   -- `none`: no issue date written
  toDGTAndCrossed : Bool     -- c) to the order of the Direcção-Geral do Tesouro and crossed
  ducNumberOnBack : Bool     -- d)
  deriving Repr

/-- Source: DL 191/1999 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The issue date taken into account: if absent, the collector writes the delivery date. -/
def art16EffectiveDate (c : Cheque) (delivery : Date) : Date := c.issueDate.getD delivery

/-- Source: DL 191/1999 [anexo] art. 16 n.º 1 b) (vigor 1900-01-01). The issue date must be the delivery date or one of the two preceding days. -/
def art16DateOk (c : Cheque) (delivery : Date) : Bool :=
  let e := (art16EffectiveDate c delivery).toDays
  let d := delivery.toDays
  decide (e ≤ d) && decide (d ≤ e + 2)

/-- Source: DL 191/1999 [anexo] art. 16 n.º 1 a)-d), n.º 3 (vigor 1900-01-01). Acceptance by the collector: all four requisites, else non-acceptance. -/
def art16Accepted (c : Cheque) (ducAmount : Cents) (delivery : Date) : Bool :=
  c.amount == ducAmount && art16DateOk c delivery && c.toDGTAndCrossed && c.ducNumberOnBack

/-- Source: DL 191/1999 [anexo] art. 16 n.º 4-5 (vigor 1900-01-01). Final outcome: collector acceptance, plus refusal by the drawee bank on insufficient balance within DL 454/91 arts. 8-9 (`Bool`), plus a certified cheque where a portaria requires it. -/
def art16Paid (c : Cheque) (ducAmount : Cents) (delivery : Date)
    (atDraweeBank insufficientBalance bankRefuses : Bool)
    (portariaRequiresCertified isCertified : Bool) : Bool :=
  art16Accepted c ducAmount delivery
    && !(atDraweeBank && insufficientBalance && bankRefuses)
    && (!portariaRequiresCertified || isCertified)

/-- An undated cheque always meets the date requisite. -/
theorem undated_meets_date_req (c : Cheque) (d : Date) (h : c.issueDate = none) :
    art16DateOk c d = true := by
  simp [art16DateOk, art16EffectiveDate, h]

/-- A post-dated cheque is never accepted. -/
theorem postdated_never_accepted (c : Cheque) (amt : Cents) (d i : Date)
    (h : c.issueDate = some i) (hp : d.toDays < i.toDays) : art16Accepted c amt d = false := by
  have : ¬ (i.toDays ≤ d.toDays) := by omega
  simp [art16Accepted, art16DateOk, art16EffectiveDate, h, this]

/-- Art. 16 n.º 1 a) and n.º 3 make non-acceptance of a cheque of a different amount mandatory, whereas
art. 15 n.º 3 only allows refusal. -/
theorem cheque_wrong_amount_never_accepted (c : Cheque) (amt : Cents) (d : Date) (h : c.amount ≠ amt) :
    art16Accepted c amt d = false ∧ art15MayRefuse ⟨.cheque, c.amount⟩ amt = true := by
  simp [art16Accepted, art15MayRefuse, h]

/-- For a positive DUC, an accepted cheque cannot be combined with any other positive component under art. 15
n.º 2: the components would exceed the DUC. -/
theorem cheque_excludes_split (c : Cheque) (amt other : Cents) (d : Date)
    (hc : art16Accepted c amt d = true) (ho : 0 < other) :
    art15Covers [⟨.cheque, c.amount⟩, ⟨.cash, other⟩] amt = false := by
  simp [art16Accepted] at hc
  obtain ⟨⟨⟨ha, -⟩, -⟩, -⟩ := hc
  simp [art15Covers, ha]
  unfold Cents at *
  omega

/-! ## Article 22 -/

/-- Situation of a debt after the voluntary payment period. -/
structure Debt where
  paidInVoluntaryPeriod : Bool
  specialLawExcepts : Bool              -- "salvo o disposto em lei especial"
  specialLawOnlyInterestBeforeCert : Bool -- n.º 5: the diploma only foresees payment with interest before the certidão

/-- Source: DL 191/1999 [anexo] art. 22 n.º 1 a) (vigor 1900-01-01). The debtor is in mora after missing the voluntary period, unless a special law provides otherwise. -/
def art22Mora (x : Debt) : Bool := !x.paidInVoluntaryPeriod && !x.specialLawExcepts

/-- Source: DL 191/1999 [anexo] art. 22 n.º 1 b), n.º 5 (vigor 1900-01-01). The certidão de dívida is extracted unless a special law excepts it; a diploma that only foresees payment with interest before the certidão is not an exception. -/
def art22Certidao (x : Debt) : Bool :=
  !x.paidInVoluntaryPeriod && (!x.specialLawExcepts || x.specialLawOnlyInterestBeforeCert)

/-- Who liquidates the default interest. -/
inductive InterestOffice
  | administeringService
  | executionOffice
  deriving DecidableEq, Repr

/-- Source: DL 191/1999 [anexo] art. 22 n.º 2-3 (vigor 1900-01-01). Interest is liquidated by the administering service, or by the execution office once execução fiscal is pending. -/
def art22InterestOffice (inExecution : Bool) : InterestOffice :=
  if inExecution then .executionOffice else .administeringService

/-- Source: DL 191/1999 [anexo] art. 22 n.º 4 (vigor 1900-01-01). When the extracting service differs from the execution service, the certidão is sent within 30 days. -/
def art22RemitDeadline (extracted : Date) (sameService : Bool) : Option Date :=
  if sameService then none else some (extracted.addDays 30)

/-- n.º 5: a special-law exception of the "interest before certidão" kind never stops the certidão. -/
theorem art22_n5_certidao (x : Debt) (h0 : x.paidInVoluntaryPeriod = false)
    (h : x.specialLawOnlyInterestBeforeCert = true) : art22Certidao x = true := by
  simp [art22Certidao, h0, h]

/-! ## Article 38 -/

inductive AccountClass | terceiros | disponibilidades deriving DecidableEq, Repr
inductive Side | credor | devedor deriving DecidableEq, Repr

/-- Source: DL 191/1999 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Credit balances of disponibilidades carried over must be regularized within six months (from 1 January of the following year, reading). -/
def art38RegularizeBy (year : Nat) : Date := addMonths ⟨year + 1, 1, 1⟩ 6

/-- Source: DL 191/1999 [anexo] art. 38 n.º 1-4 (vigor 1900-01-01). Whether a balance may pass to the following year. `art30ce`: the operation falls under art. 30 n.º 1 c) or e); `limit`/`oeException` come from the Lei do Orçamento; `exceptedUnderLimit` selects the reading of n.º 4. -/
def art38MayCarry (cls : AccountClass) (side : Side) (art30ce : Bool) (amount limit : Cents)
    (oeException exceptedUnderLimit : Bool) : Bool :=
  match cls, side with
  | .terceiros, .credor => true
  | .disponibilidades, .devedor => true
  | .disponibilidades, .credor => true          -- n.º 2, but with `art38RegularizeBy`
  | .terceiros, .devedor =>
      let withinLimit := decide (amount ≤ limit) || oeException
      if art30ce then (!exceptedUnderLimit || withinLimit) else withinLimit

/-- The two readings of n.º 3-4 differ exactly for art. 30 n.º 1 c)/e) balances above the limit with no
Orçamento exception. -/
theorem art38_readings_differ (ce : Bool) (a l : Cents) (oe : Bool) :
    art38MayCarry .terceiros .devedor ce a l oe false ≠ art38MayCarry .terceiros .devedor ce a l oe true ↔
      ce = true ∧ l < a ∧ oe = false := by
  unfold Cents at *
  cases ce <;> cases oe <;> by_cases h : a ≤ l <;> simp [art38MayCarry, h] <;> omega

/-- Ordinary debit balances of terceiros above the limit can never pass the year. -/
theorem art38_terceiros_over_limit (a l : Cents) (r : Bool) (h : l < a) :
    art38MayCarry .terceiros .devedor false a l false r = false := by
  have : ¬ a ≤ l := by unfold Cents at *; omega
  simp [art38MayCarry, this]

/-! ## Article 42 -/

/-- Source: DL 191/1999 [anexo] art. 42 n.º 1-2 (vigor 1900-01-01). Deadline for sending the month's accounting information to the DGO: the 15th of the following month; for December, 15 February of the following year. -/
def art42Deadline (year month : Nat) : Date :=
  if month = 12 then ⟨year + 1, 2, 15⟩ else ⟨year, month + 1, 15⟩

/-- December information gets a deadline two months after its month; every other month one. -/
theorem december_extra_month (y m : Nat) :
    (art42Deadline y m).key = if m = 12 then (y + 1) * 10000 + 215 else y * 10000 + (m + 1) * 100 + 15 := by
  unfold art42Deadline Date.key
  by_cases h : m = 12 <;> simp [h]

/-! ## Article 44 -/

/-- Source: DL 191/1999 [anexo] art. 44 n.º 3 (vigor 1900-01-01). Documents are kept for five years (from archiving, reading), on paper or in computer form. -/
def art44KeepUntil (archived : Date) : Date := addMonths archived 60

/-- Source: DL 191/1999 [anexo] art. 44 n.º 3 (vigor 1900-01-01). Whether a document must still be kept on a given day; a computer copy satisfies the duty. -/
def art44MustKeep (archived today : Date) : Bool := decide (today < art44KeepUntil archived)

/-- A document archived on 29 Feb is kept until 28 Feb five years later (clamping). -/
theorem art44_leap_example : art44KeepUntil ⟨2000, 2, 29⟩ = ⟨2005, 2, 28⟩ := by decide

end Law.Acts.DL_191_1999.P007
