import Law.Common
import Law.Civil.GeralObrigacoes
import Law.IRC.Rates
import Law.IRC.Base
import Law.IRC.Regimes

/-!
# CIRC (`Lei 2/2014 [anexo]`), batch 003: 68-A, 68-C, 75-A, 78, 79, 81, 83, 86, 92, 94, 95, 96

## Formalized
* **68-A / 68-C** hybrid mismatches: structured arrangement, inclusion, 25 % / 50 % association
  thresholds, the seven mismatch categories, the 12-month "prazo razoável", reverse hybrids.
* **75-A** transfer of tax benefits and of financing-cost carry-forwards in mergers.
* **78** who reports the option for the neutrality regime, and what goes in each tax file.
* **79** companies in liquidation (two-year watershed). **81** result of the winding-up share-out.
* **83** exit tax: base, deferral in fifths, due dates, interest, events ending the deferral.
* **86** incorporation of a sole trader's business. **92** the 90 % minimum tax.
* **94 / 95 / 96** withholding: scope, rates, delivery, refunds.

## Modelling choices and readings
* Money in integer cents (plain `Int`), rates in milli-percent, participations in basis points (`10000` = 100 %).
  Nothing is rounded unless stated: results are kept in the finer unit named in the docstring.
* Periods in months and years use `Law.Civil.GeralObrigacoes.addMonths` (Código Civil 279.º c)).
* Open-textured facts (significant influence, "fundado receio", "razoável esperar", ...) are `Bool`s.
* 68-A n.º 1 a): the "salvo quando" clause is read as belonging to ii) only and as requiring both
  ignorance and absence of benefit ("e").
* 79 n.º 4: whether the 65 % cap of 52.º n.º 2 survives is left as two readings.
* 83 n.º 7 b): which May is the second one is left as two readings (`instalmentDue`).
* 92 n.º 2: how excluded benefits enter the comparison is left as two readings (`floorA`, `floorB`).
* 94 n.º 3 c): the "corresponding" rate is read as the 35 % of 87.º n.º 4 h), whoever the holder is.
* 95 n.º 2: how the state surcharge brackets apply to one dividend is left as two readings.

## Findings
* `swiss_refund_gap`, `swiss_refund_before_exemption`: 95 n.º 1 refunds after *one* year also for the
  Swiss-parent exemption of 14.º n.º 8, which itself demands *two* years.
* `subsequent_move_deadlines_conflict`: 83 n.º 9 and 83 n.º 17 b) give different payment deadlines for
  the same event (a deferring company later moving its residence outside the EU/EEA).
* `n9_literal_scope`: read literally, 83 n.º 9 also cancels the deferral on a move to an EEA State with
  a recovery-assistance agreement, a destination for which n.º 2 grants it and n.º 16 c) keeps it.
  A purposive reading ("nem", as in n.º 16 b)) removes it.
* `profit_rights_sister_gap`: 68-A n.º 3 a) omits the profit-rights test of n.º 1 g) i)-ii) and
  68-C n.º 1 (literal reading).

## Not findings
* The DB text of 14.º n.º 3 d) asks for 24 months while 95 n.º 1 speaks of one year. Lei 7-A/2016
  (133.º, in the DB) changed both provisions to one year, so the 24 months is an artefact of the
  consolidated text, not a conflict in the law. `Law.IRC.Regimes.exempt14n3` follows the stale text.
* 95 n.º 3 cites "Diretiva n.º , do Conselho" without its number; not used here.

## Left out
* 68-A applies to tax periods starting on or after 2020-01-01 (Lei 24/2020, 5.º n.º 2). Definitions with no test to compute (c, h, i, j, l, m, n, o, q) appear only as inputs.
* 83 n.º 11 (reference to 74.º n.º 4) and n.º 14 (portaria); the portaria that allocates tax to assets
  (n.º 16 a), b)) is a parameter. 94 n.º 8 (reference to the CIRS); withholding waivers of 97.º and 98.º.
-/

namespace Law.Acts.Lei_2_2014.P003
open Law Law.Date Law.Civil.GeralObrigacoes

/-- Last day of the `k`-th month after the month of `t`. -/
def eomAfter (t : Date) (k : Nat) : Date :=
  let n := monthIndex t + k
  ⟨n / 12, n % 12 + 1, daysInMonth (n / 12) (n % 12 + 1)⟩

/-! ## 68-A — hybrid mismatches: definitions -/

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 a) (vigor 2020-07-06). "Acordo estruturado": i) the
mismatch is priced into the terms; or ii) the arrangement was designed to produce a hybrid mismatch,
except when neither the taxpayer nor an associated enterprise could reasonably be expected to know of
it and they did not share in the value of the tax advantage. -/
def structuredArrangement (pricedIn designedForMismatch couldBeExpectedToKnow sharedBenefit : Bool) : Bool :=
  pricedIn || (designedForMismatch && !(!couldBeExpectedToKnow && !sharedBenefit))

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 d) and k) (vigor 2020-07-06). "Inclusão": the amount is
taxable income in the payee jurisdiction, unless it comes from a payment under a financial instrument
that qualifies there for tax relief (exemption, reduced rate, credit or refund); credits for tax
withheld at source are not such relief. -/
def included (taxableInPayeeJurisdiction underFinancialInstrument exemptionOrReducedRate
    creditOrRefund onlyWithholdingCredit : Bool) : Bool :=
  taxableInPayeeJurisdiction &&
  !(underFinancialInstrument && (exemptionOrReducedRate || (creditOrRefund && !onlyWithholdingCredit)))

/-- The seven categories of 68-A n.º 1 b). -/
inductive MismatchKind
  | financialInstrument        -- i)
  | paymentToHybrid            -- ii)
  | paymentToEntityWithPE      -- iii)
  | paymentToDisregardedPE     -- iv)
  | paymentByHybrid            -- v)
  | deemedPayment              -- vi)
  | doubleDeduction            -- vii)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 e) (vigor 2020-07-06). "Dupla dedução": the same payment,
expense or loss is deducted in the payer jurisdiction and in the investor jurisdiction. -/
def isDoubleDeduction (deductedPayer deductedInvestor : Bool) : Bool := deductedPayer && deductedInvestor

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 f) (vigor 2020-07-06). "Dedução sem inclusão": deducted in
the payer jurisdiction with no corresponding inclusion in the payee jurisdiction. Not exclusive of a
double deduction: the same payment can be both, and n.º 1 p) accepts either. -/
def isDeductionWithoutInclusion (deductedPayer isIncluded : Bool) : Bool := deductedPayer && !isIncluded

/-- Holdings in basis points: capital, voting rights, rights to income. Direct plus indirect. -/
structure Stake where
  capital : Nat
  votes : Nat
  income : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 3 b) (vigor 2020-07-06). The 25 % association threshold
becomes 50 % when the mismatch falls under subparagraphs ii), iii), iv) or vii), or when the adjustment
is the one of 68-B n.º 3 b) (disregarded permanent establishment) or of 68-C (reverse hybrid). -/
def associationThreshold (k : Option MismatchKind) (adjustment68Bn3b adjustment68C : Bool) : Nat :=
  if adjustment68Bn3b || adjustment68C || k == some .paymentToHybrid || k == some .paymentToEntityWithPE
      || k == some .paymentToDisregardedPE || k == some .doubleDeduction
  then 5000 else 2500

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 3 c) (vigor 2020-07-06). A person acting together with
another as regards votes or capital is treated as holding the votes or capital of both. Rights to
income are not aggregated. -/
def actingTogether (own other : Stake) : Stake :=
  ⟨own.capital + other.capital, own.votes + other.votes, own.income⟩

/-- 68-A n.º 1 g) i)–ii): threshold reached in capital, votes or rights to income. -/
def reaches (t : Nat) (s : Stake) : Bool := t ≤ s.capital || t ≤ s.votes || t ≤ s.income

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 3 a) (vigor 2020-07-06). When one person holds at least the
threshold "das partes de capital, dos direitos de voto" of the taxpayer and of another entity, all of
them are associated with each other. The paragraph names capital and votes only. -/
def commonHolder (t : Nat) (inTaxpayer inOther : Stake) : Bool :=
  (t ≤ inTaxpayer.capital || t ≤ inTaxpayer.votes) && (t ≤ inOther.capital || t ≤ inOther.votes)

/-- Links between the taxpayer and another entity. `holders` lists, for each third person, its stakes in
the taxpayer and in the other entity. -/
structure Link where
  taxpayerInOther : Stake
  otherInTaxpayer : Stake
  sameConsolidatedGroup : Bool
  significantInfluence : Bool
  holders : List (Stake × Stake)

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 g) and n.º 3 a) (vigor 2020-07-06). "Empresa associada":
i) the taxpayer reaches the threshold in the other entity, ii) the other reaches it in the taxpayer,
iii) both are fully included in the same consolidated accounts, iv) significant influence in management
in either direction, or a common holder under n.º 3 a). `t` is `associationThreshold`. -/
def associated (t : Nat) (l : Link) : Bool :=
  reaches t l.taxpayerInOther || reaches t l.otherInTaxpayer || l.sameConsolidatedGroup ||
  l.significantInfluence || l.holders.any (fun p => commonHolder t p.1 p.2)

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 2 b) (vigor 2020-07-06). Inclusion within a reasonable
period: i) the payee's tax period of inclusion begins within 12 months of the end of the payer's tax
period; or ii) later inclusion is reasonably expected and the payment terms are at arm's length. -/
def includedInReasonableTime (payerPeriodEnd : Date) (payeePeriodStart : Option Date)
    (futureInclusionExpected armsLengthTerms : Bool) : Bool :=
  (match payeePeriodStart with
   | some s => decide (s ≤ addMonths payerPeriodEnd 12)
   | none => false) || (futureInclusionExpected && armsLengthTerms)

/-- Facts about one payment, expense or loss tested under 68-A n.º 1 b). -/
structure Mismatch where
  kind : MismatchKind
  /-- The payment, expense or loss is deducted in the payer jurisdiction. -/
  deductedPayer : Bool
  /-- It is also deducted in the investor jurisdiction. -/
  deductedInvestor : Bool
  /-- See `included`. -/
  isIncluded : Bool
  /-- The mismatch has the cause named in the subparagraph (qualification or allocation differences,
  payment to a disregarded PE, payment not recognised by the payee jurisdiction). For vii) the
  subparagraph names no cause and this field is ignored. -/
  hasStatutoryCause : Bool
  /-- Only for i): see `includedInReasonableTime`. -/
  inReasonableTime : Bool
  amount : Int
  /-- Part of the deduction set off in the payer jurisdiction against dual-inclusion income. -/
  setOffAgainstDualInclusion : Int
  /-- Between associated enterprises, head office and PE, or PEs of the same entity. -/
  betweenRelated : Bool
  structured : Bool
  /-- n.º 2 c): payment representing the underlying return, made by a financial trader under an
  on-market hybrid transfer. -/
  traderOnMarketTransfer : Bool
  /-- n.º 2 c): the payer jurisdiction taxes the trader on all amounts received on the instrument. -/
  traderTaxedOnReceipts : Bool

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 b) and n.º 2 a), c) (vigor 2020-07-06). Whether the facts
are a hybrid mismatch: the outcome and cause of the subparagraph, for i) no inclusion within a
reasonable period, a related-party relation or a structured arrangement, and not the on-market transfer
by a financial trader of n.º 2 c). -/
def isHybridMismatch (m : Mismatch) : Bool :=
  (match m.kind with
   | .doubleDeduction => isDoubleDeduction m.deductedPayer m.deductedInvestor
   | .financialInstrument =>
      isDeductionWithoutInclusion m.deductedPayer m.isIncluded && m.hasStatutoryCause && !m.inReasonableTime
   | _ => isDeductionWithoutInclusion m.deductedPayer m.isIncluded && m.hasStatutoryCause) &&
  (m.betweenRelated || m.structured) &&
  !(m.traderOnMarketTransfer && m.traderTaxedOnReceipts)

/-- Source: Lei 2/2014 [anexo] art. 68-A n.º 1 b) v), vi), vii) (vigor 2020-07-06). Amount caught: the
whole mismatch in i)–iv); in v), vi) and vii) not "se, e na medida em que" the deduction is set off
against dual-inclusion income in the payer jurisdiction. -/
def hybridAmount (m : Mismatch) : Int :=
  if isHybridMismatch m then
    match m.kind with
    | .paymentByHybrid | .deemedPayment | .doubleDeduction => max 0 (m.amount - m.setOffAgainstDualInclusion)
    | _ => m.amount
  else 0

/-- FINDING (drafting gap). Person P holds at least 25 % of the *rights to income* of the taxpayer and
of another entity, but less than 25 % of the capital and votes of at least one of them. Each is
associated with P under n.º 1 g), yet the two sisters are not associated with each other: n.º 3 a) lists
only "das partes de capital, dos direitos de voto" where n.º 1 g) i)–ii) and 68-C n.º 1 also list rights
to income or profits. Depends on the literal reading: the list has no "ou" before its last item, which
suggests words were dropped, and a purposive reading would restore them. The same words are in Lei
24/2020 (3.º). Assumes no other link in n.º 1 g) iii)–iv). -/
theorem profit_rights_sister_gap (a b : Stake) (ha : 2500 ≤ a.income) (hb : 2500 ≤ b.income)
    (h : a.capital < 2500 ∧ a.votes < 2500) :
    reaches 2500 a = true ∧ reaches 2500 b = true ∧
    associated 2500 ⟨⟨0, 0, 0⟩, ⟨0, 0, 0⟩, false, false, [(a, b)]⟩ = false := by
  refine ⟨by simp [reaches, ha], by simp [reaches, hb], ?_⟩
  have h1 : ¬ 2500 ≤ a.capital := by omega
  have h2 : ¬ 2500 ≤ a.votes := by omega
  simp [associated, reaches, commonHolder, h1, h2]

/-! ## 68-C — reverse hybrid mismatches -/

/-- Source: Lei 2/2014 [anexo] art. 68-C n.º 1 and n.º 3 (vigor 2020-07-06). A hybrid entity set up or
established in Portugal is treated as resident and taxed when associated non-resident entities, located
in jurisdictions that treat it as a taxpayer, hold in aggregate 50 % or more of the votes, the capital
or the rights to profits. `stakes` lists only such entities. Not applicable to a collective investment
vehicle. By Lei 24/2020 (5.º n.º 2) it applies to tax periods starting on or after 2022-01-01. -/
def reverseHybridResident (periodStart : Date) (hybrid establishedInPortugal collectiveInvestment : Bool)
    (stakes : List Stake) : Bool :=
  decide ((⟨2022, 1, 1⟩ : Date) ≤ periodStart) && hybrid && establishedInPortugal && !collectiveInvestment &&
  reaches 5000 ⟨(stakes.map (·.capital)).sum, (stakes.map (·.votes)).sum, (stakes.map (·.income)).sum⟩

/-- Source: Lei 2/2014 [anexo] art. 68-C n.º 2 (vigor 2020-07-06). Income brought into IRC: all of it,
except "na estrita medida em que" it is taxable under IRS or IRC directly in the hands of the members or
under the law of another jurisdiction. -/
def reverseHybridIncome (isResident : Bool) (income taxableElsewhere : Int) : Int :=
  if isResident then max 0 (income - taxableElsewhere) else 0

/-! ## 75-A — transfer of tax benefits and financing costs -/

inductive Restructuring | merger | division | assetContribution
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 75-A n.º 3 (vigor 1900-01-01). Deadline to file the request for
authorisation in a division or contribution of assets: 30 days from the application to register the
operation at the commercial registry. -/
def authorisationRequestDeadline (registrationApplication : Date) : Date :=
  registrationApplication.addDays 30

/-- Source: Lei 2/2014 [anexo] art. 75-A n.º 1 and n.º 3 (vigor 1900-01-01). The operation opens the
transfer: the special regime of 74.º applies and, for divisions and contributions of assets only, the
authorisation of the member of the Government for finance was obtained on a request filed in time. -/
def transferOpen (op : Restructuring) (regime74 authorised : Bool) (registration request : Date) : Bool :=
  regime74 && (op == .merger || (authorised && decide (request ≤ authorisationRequestDeadline registration)))

/-- Source: Lei 2/2014 [anexo] art. 75-A n.º 1 (vigor 1900-01-01). Tax benefits pass to the beneficiary
company provided it meets the conditions of each benefit. -/
def benefitTransferred (isOpen beneficiaryMeetsConditions : Bool) : Bool :=
  isOpen && beneficiaryMeetsConditions

/-- Source: Lei 2/2014 [anexo] art. 75-A n.º 2 (vigor 1900-01-01). Net financing costs not deducted by the
merged company, and its unused 30 % limit, generated in tax period `origin`, may be used by the
beneficiary in period `p` only until the end of the term the merged company had: five later periods
(67.º n.os 2 and 3). The operation does not restart the term. -/
def carryUsable (isOpen : Bool) (origin p : Nat) : Bool :=
  isOpen && decide (origin < p) && decide (p ≤ origin + 5)

/-! ## 78 — ancillary obligations -/

inductive Operation78 | merger | division | assetContribution | shareExchange
  deriving DecidableEq, Repr

inductive Party | beneficiary | contributor | residentMembers | acquired
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Who reports the option for the special
regime, in the annual return of 121.º for the tax period of the operation.
a) merger or division: the beneficiary, except when neither the beneficiaries nor the transferring
companies are resident or have a permanent establishment in Portugal, and then the resident members;
b) contribution of assets: the beneficiary, or the contributor when the beneficiary has neither;
c) share exchange: the acquired company when resident, and its resident members.
`...Present` means resident in Portugal or having a permanent establishment there. -/
def reportingParties (op : Operation78) (beneficiaryPresent transferorPresent acquiredResident
    hasResidentMembers : Bool) : List Party :=
  match op with
  | .merger | .division =>
      if !beneficiaryPresent && !transferorPresent then
        (if hasResidentMembers then [.residentMembers] else [])
      else [.beneficiary]
  | .assetContribution => if beneficiaryPresent then [.beneficiary] else [.contributor]
  | .shareExchange =>
      (if acquiredResident then [.acquired] else []) ++ (if hasResidentMembers then [.residentMembers] else [])

/-- Items of the tax documentation file (130.º) required by 78 n.os 2 to 6. -/
inductive FileItem
  | beneficiaryDeclaration74n3        -- n.º 2 a)
  | euAuthoritiesDeclaration          -- n.º 2 b), n.º 6 c)
  | foreignNotionalTaxDocument        -- n.º 3
  | transferorAccountsBefore          -- n.º 4 a)
  | assetListWithDifferentValues      -- n.º 4 b): also benefits and financing costs under 75-A
  | memberDeclarationMerger           -- n.º 5
  | memberDeclarationExchange         -- n.º 6 a)
  | acquirerMajorityDeclaration       -- n.º 6 b)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 78 n.º 2 and n.º 3 (vigor 1900-01-01). File of the merged, divided or
contributing company. Under 74.º n.º 1: the beneficiary's declaration that it keeps the tax values
(74.º n.º 3) and, unless only resident companies take part, the confirmed declarations of the EU tax
authorities. Under 74.º n.º 2 (foreign permanent establishment moved to a company of another Member
State): also the document stating the tax that would be due there without the Directive. -/
def transferorFile (under74n1 under74n2 onlyResidentCompanies : Bool) : List FileItem :=
  (if under74n1 then [.beneficiaryDeclaration74n3] else []) ++
  (if under74n2 || (under74n1 && !onlyResidentCompanies) then [.euAuthoritiesDeclaration] else []) ++
  (if under74n2 then [.foreignNotionalTaxDocument] else [])

/-- Source: Lei 2/2014 [anexo] art. 78 n.º 4 (vigor 1900-01-01). File of the beneficiary company of a
merger, division or contribution of assets: the transferor's accounts before the operation and the list of assets booked at values other than the tax
values, with depreciation, provisions, impairments, and the benefits or financing costs received. -/
def beneficiaryFile : List FileItem := [.transferorAccountsBefore, .assetListWithDifferentValues]

/-- Source: Lei 2/2014 [anexo] art. 78 n.º 5 and n.º 6 (vigor 1900-01-01). File of the members: in a
merger or division (76.º), one declaration on the operation and the shares; in a share exchange (77.º),
the declaration on the exchange, the acquirer's declaration that it holds the majority of votes, and,
if the acquired or acquiring company is resident in another Member State, the EU authorities'
declaration. -/
def memberFile (op : Operation78) (acquiredOrAcquirerInOtherMemberState : Bool) : List FileItem :=
  match op with
  | .merger | .division => [.memberDeclarationMerger]
  | .assetContribution => []
  | .shareExchange => [.memberDeclarationExchange, .acquirerMajorityDeclaration] ++
      (if acquiredOrAcquirerInOtherMemberState then [.euAuthoritiesDeclaration] else [])

/-! ## 79 — companies in liquidation -/

/-- Source: Lei 2/2014 [anexo] art. 79 n.º 2 a), c) (vigor 1900-01-01). The tax period of the dissolution
is split: accounts are closed at the dissolution date, and profit is determined separately for the part
up to that date and for the part after it. -/
def dissolutionSplit (periodStart dissolution periodEnd : Date) : (Date × Date) × (Date × Date) :=
  ((periodStart, dissolution), (dissolution.addDays 1, periodEnd))

/-- Source: Lei 2/2014 [anexo] art. 79 n.º 2 b) (vigor 1900-01-01). Calendar-year tax periods for which a
profit is determined annually during the liquidation: from the year of dissolution to the one
immediately before the year in which the liquidation closes. -/
def annualDeterminations (dissolution closing : Date) : List Nat :=
  (List.range (closing.y - dissolution.y)).map (dissolution.y + ·)

/-- Source: Lei 2/2014 [anexo] art. 79 n.º 3 (vigor 1900-01-01). "Quando o período de liquidação
ultrapasse dois anos". -/
def exceedsTwoYears (dissolution closing : Date) : Bool := decide (addYears dissolution 2 < closing)

/-- Readings of 79 n.º 4: losses deductible "nos termos do artigo 52.º" with or without its 65 % cap. -/
inductive LossReading | uncapped | capped65
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 79 n.º 4 (vigor 1900-01-01). Losses prior to the dissolution, still
deductible under 52.º at that date, deducted from the profit of the whole liquidation period: allowed
only if the liquidation does not exceed two years. -/
def priorLossDeduction (r : LossReading) (dissolution closing : Date) (pool whole : Int) : Int :=
  if exceedsTwoYears dissolution closing then 0
  else match r with
    | .uncapped => min (max pool 0) (max whole 0)
    | .capped65 => min (max pool 0) (Law.IRC.Base.lossCap (max whole 0))

/-- Source: Lei 2/2014 [anexo] art. 79 n.º 1, n.º 2 b), n.º 3, n.º 4 and n.º 5 (vigor 1900-01-01). Final
profits of a liquidation. Up to two years: one figure for the whole period (`whole`), which replaces the
provisional annual ones, less prior losses. Beyond two years the annual figures are definitive. The same
rules apply to a liquidation following a declaration of nullity or annulment of the company contract. -/
def finalProfits (r : LossReading) (dissolution closing : Date) (annual : List Int) (whole pool : Int) :
    List Int :=
  if exceedsTwoYears dissolution closing then annual
  else [whole - priorLossDeduction r dissolution closing pool whole]

/-- Sum of the positive profits. -/
def positiveTotal : List Int → Int
  | [] => 0
  | a :: l => max a 0 + positiveTotal l

theorem positiveTotal_ge (l : List Int) : max l.sum 0 ≤ positiveTotal l := by
  induction l with
  | nil => simp [positiveTotal]
  | cons a l ih => simp only [List.sum_cons, positiveTotal]; omega

/-- Passing two years never lowers the profit exposed to tax: when the annual figures add up to the
whole-period figure, the definitive annual profits total at least the single net figure, because a loss
year no longer offsets a profit year automatically and prior losses drop out of n.º 4. Carry-forward
between the definitive years under 52.º is outside this comparison. -/
theorem two_year_watershed (r : LossReading) (d c c' : Date) (annual : List Int) (pool : Int)
    (hlong : exceedsTwoYears d c = true) (hshort : exceedsTwoYears d c' = false) :
    positiveTotal (finalProfits r d c' annual annual.sum pool) ≤
    positiveTotal (finalProfits r d c annual annual.sum pool) := by
  have h := positiveTotal_ge annual
  have hd : 0 ≤ priorLossDeduction r d c' pool annual.sum := by
    cases r <;> simp [priorLossDeduction, hshort, Law.IRC.Base.lossCap] <;> omega
  simp only [finalProfits, hlong, hshort, if_true]
  simp only [Bool.false_eq_true, if_false, positiveTotal]
  omega

/-- One extra day matters: dissolved on 2024-03-10, closed on 2026-03-10 or the day after. -/
example : exceedsTwoYears ⟨2024, 3, 10⟩ ⟨2026, 3, 10⟩ = false ∧
    exceedsTwoYears ⟨2024, 3, 10⟩ ⟨2026, 3, 11⟩ = true := by decide

/-! ## 81 — result of the share-out -/

/-- Facts for one member of a liquidated company. -/
structure ShareOut where
  received : Int
  acquisitionCost : Int
  transparentCompany : Bool
  /-- n.º 5: liquidation result already imputed to the member. -/
  imputedLiquidationResult : Int
  /-- n.º 5: the member's part of profits retained while the company was transparent. -/
  retainedTransparentProfits : Int
  /-- n.º 2 b): tax losses deducted within the group regime. -/
  groupLossesDeducted : Int
  /-- n.º 2 b): distributions from the liquidated company that had the 51.º exemption. -/
  exemptDistributions : Int
  /-- The conditions of 51-C n.º 1 hold. -/
  meets51C : Bool
  listedTaxHaven : Bool
  acquired : Date
  liquidation : Date

/-- Source: Lei 2/2014 [anexo] art. 81 n.º 1 and n.º 5 (vigor 1900-01-01). Value attributed in the
share-out less the acquisition cost of the shares and other equity instruments; for a tax-transparent
company also less the liquidation result already imputed and the member's part of retained profits. It
is taxed in the tax period in which the value is made available. -/
def shareOutDifference (s : ShareOut) : Int :=
  s.received - s.acquisitionCost -
  (if s.transparentCompany then s.imputedLiquidationResult + s.retainedTransparentProfits else 0)

/-- Source: Lei 2/2014 [anexo] art. 81 n.º 2 a) and n.º 3 (vigor 1900-01-01). A positive difference is a
capital gain, outside taxable profit when the conditions of 51-C n.º 1 are met. -/
def shareOutGain (s : ShareOut) : Int :=
  if s.meets51C then 0 else max 0 (shareOutDifference s)

/-- Source: Lei 2/2014 [anexo] art. 81 n.º 2 b) and n.º 4 (vigor 1900-01-01). A negative difference is a
deductible capital loss only in the part exceeding the losses used in the group regime plus the exempt
distributions; nothing is deductible if the liquidated entity is resident in a listed privileged tax
jurisdiction or if the shares were held for less than four years (measured to the liquidation date). -/
def shareOutLoss (s : ShareOut) : Int :=
  if s.listedTaxHaven || decide (s.liquidation < addYears s.acquired 4) then 0
  else if shareOutDifference s < 0 then
    max 0 (-(shareOutDifference s) - (s.groupLossesDeducted + s.exemptDistributions))
  else 0

/-- Source: Lei 2/2014 [anexo] art. 81 n.º 6 (vigor 1900-01-01). Addition to the member's taxable profit,
in hundredths of a cent: 115 % of the loss deducted, if in one of the four tax periods after the
liquidation the company's activity comes to be carried on by a member or by a person in special
relations (63.º n.º 4) with the member or the company. `periodsAfter` = 1 for the first later period. -/
def lossClawback (periodsAfter : Nat) (activityResumedByMemberOrRelated : Bool) (lossDeducted : Int) : Int :=
  if 1 ≤ periodsAfter ∧ periodsAfter ≤ 4 ∧ activityResumedByMemberOrRelated then 115 * lossDeducted else 0

/-- For a member meeting 51-C n.º 1, n.º 3 exempts the gain but nothing in 81 removes the loss: with no
group losses or exempt distributions, a holding of four years, and no listed jurisdiction, the share-out
can only reduce taxable profit. 51-C n.º 1 itself leaves both gains *and* losses on a sale of the same
shares out of taxable profit. -/
theorem liquidation_only_reduces (s : ShareOut) (h : s.meets51C = true) (hh : s.listedTaxHaven = false)
    (h4 : ¬ s.liquidation < addYears s.acquired 4) (hg : s.groupLossesDeducted = 0)
    (he : s.exemptDistributions = 0) :
    shareOutGain s - shareOutLoss s = min 0 (shareOutDifference s) := by
  simp only [shareOutGain, shareOutLoss, h, hh, h4, hg, he, if_true, decide_false, Bool.or_self]
  simp only [Bool.false_eq_true, if_false]
  split <;> omega

/-! ## 83 — exit tax -/

/-- Destination of the residence or of the assets. `eeaAgreement`: EEA State outside the EU with an
agreement on recovery assistance equivalent to Directive 2010/24/EU. -/
inductive Destination | eu | eeaAgreement | eeaNoAgreement | other
  deriving DecidableEq, Repr

/-- 83 n.os 2, 15 and 16 b): EU Member State, or EEA State with the recovery-assistance agreement. -/
def Destination.privileged : Destination → Bool
  | .eu | .eeaAgreement => true
  | _ => false

structure ExitAsset where
  marketValue : Int
  taxValue : Int
  /-- n.º 10: stays effectively connected with a Portuguese permanent establishment of the same entity,
  contributes to its profit, and keeps the tax values (74.º n.º 3). -/
  staysInPortuguesePE : Bool
  isShareholding : Bool
  /-- n.º 15: the 51-C requirements hold at the date of cessation. -/
  meets51C : Bool

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 1, n.º 10, n.º 13 and n.º 15 (vigor 2019-05-04). Component of
taxable profit for one asset or liability at the date residence leaves Portugal: market value less tax
value, even if the item is not in the accounts. Nothing for items kept in a Portuguese permanent
establishment, unless the anti-abuse rule of 73.º n.º 10 applies; nothing for shareholdings meeting 51-C
when the move is to an EU State or an EEA State with the agreement. -/
def exitComponent (dest : Destination) (antiAbuse73n10 : Bool) (a : ExitAsset) : Int :=
  if a.staysInPortuguesePE && !antiAbuse73n10 then 0
  else if a.isShareholding && a.meets51C && dest.privileged then 0
  else a.marketValue - a.taxValue

/-- 83 n.º 2: balance of the positive and negative components. -/
def exitBalance (dest : Destination) (antiAbuse73n10 : Bool) (assets : List ExitAsset) : Int :=
  (assets.map (exitComponent dest antiAbuse73n10)).sum

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 2 and n.º 4 (vigor 2019-05-04). The tax on a positive balance
may be paid in yearly instalments only if the residence moves to an EU State or an EEA State with the
agreement and the option is made in the return of the period of cessation. Otherwise it is paid at once.
The option also obliges the company to deliver the asset statement (`assetStatementDeadline`); the text
does not say that missing it voids the option. -/
def deferralAvailable (dest : Destination) (balance : Int) (optionInReturn : Bool) : Bool :=
  dest.privileged && decide (0 < balance) && optionInReturn

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 2 c) (vigor 2019-05-04). Instalments are five, equal, each one
fifth of the tax. -/
def IsInstalmentPlan (tax : Int) (instalments : List Int) : Prop :=
  instalments.length = 5 ∧ ∀ i ∈ instalments, 5 * i = tax

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 4 (vigor 2019-05-04). Bank guarantee that may be demanded on a
well-founded fear of frustrated collection: the tax plus 25 %, in hundredths of a cent. -/
def guarantee (wellFoundedFear demanded : Bool) (tax : Int) : Int :=
  if wellFoundedFear && demanded then 125 * tax else 0

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 2 a) and n.º 7 a) (vigor 2019-05-04). Immediate payment, and the
first instalment, fall due at the end of the term for the return on cessation, which 120.º n.º 3 sets at
the last day of the third month after the month of cessation, working day or not. This is also the date
of 104.º n.º 1 b) from which interest runs. -/
def exitReturnDeadline (cessation : Date) : Date := eomAfter cessation 3

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 4 (vigor 2019-05-04). A company that opts for instalments must
deliver the official statement itemising the assets within the same term of 120.º n.º 3; `none` without
the option. -/
def assetStatementDeadline (opted : Bool) (cessation : Date) : Option Date :=
  if opted then some (exitReturnDeadline cessation) else none

/-- Which May is the second instalment due in? `fromTransferYear`: the year after the year of the
transfer, since the fractions are yearly "com início no período de tributação em que ocorre a
transferência". `fromFirstPayment`: the year after the first payment. -/
inductive MayReading | fromTransferYear | fromFirstPayment
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 7 (vigor 2019-05-04). Due date of instalment `k + 1` (`k` from 0
to 4): the first with the return; each other by 31 May of its year, working day or not, with the
interest of n.º 3. -/
def instalmentDue (r : MayReading) (cessation : Date) : Nat → Date
  | 0 => exitReturnDeadline cessation
  | k + 1 => match r with
    | .fromTransferYear => ⟨cessation.y + (k + 1), 5, 31⟩
    | .fromFirstPayment => ⟨(exitReturnDeadline cessation).y + (k + 1), 5, 31⟩

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 3 (vigor 2019-05-04). Interest on a deferred amount at the rate
of default interest (`rate`, yearly, milli-percent), counted from the day after the date of 104.º n.º 1
b) to the day of payment. Result × 1/(365 · 100000) cents; the 365-day year is our convention. -/
def deferralInterest (cessation payment : Date) (amount : Int) (rate : Int) : Int :=
  amount * rate * ((payment.toDays - (exitReturnDeadline cessation).toDays : Nat) : Int)

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 8 (vigor 2019-05-04). If any instalment is missed, all later ones
fall due at once and enforcement covers the whole debt. `unpaid` lists the unpaid instalments with their
due dates; the result is the sum enforceable at `today`. -/
def enforceable (today : Date) (unpaid : List (Date × Int)) : Int :=
  if unpaid.any (fun p => decide (p.1 < today)) then (unpaid.map (·.2)).sum else 0

/-- Events of 83 n.º 16 that end the deferral. -/
inductive DeferralEvent
  | assetsLost                          -- a) extinguished, transferred or no longer used in the activity
  | assetsMoved (to : Destination)      -- b)
  | residenceMoved (to : Destination)   -- c)
  | insolvencyOrLiquidation             -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 16 (vigor 2019-05-04). Whether the event ends the deferral: loss
of the assets and insolvency or liquidation always; a move of assets or of residence only towards a
State that is neither an EU Member State nor an EEA State with the agreement. -/
def endsDeferral : DeferralEvent → Bool
  | .assetsLost | .insolvencyOrLiquidation => true
  | .assetsMoved d | .residenceMoved d => !d.privileged

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 16 a), b) and n.º 17 (vigor 2019-05-04). Remaining tax that falls
due, before the interest of n.º 3: for assets, the part corresponding to them (`shareOfAssets`, set under
a portaria); for a move of residence, and under n.º 19 for insolvency or liquidation, all of it. -/
def amountAccelerated (e : DeferralEvent) (remaining shareOfAssets : Int) : Int :=
  if endsDeferral e then
    match e with
    | .assetsLost | .assetsMoved _ => shareOfAssets
    | _ => remaining
  else 0

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 17 and n.º 19 (vigor 2019-05-04). Latest payment date after an
event: 31 May of the following year for assets; the date of the transfer for a move of residence; for
insolvency or liquidation n.º 19 makes everything due on the event itself. -/
def paymentAfterEvent (e : DeferralEvent) (event : Date) : Option Date :=
  if endsDeferral e then
    match e with
    | .assetsLost | .assetsMoved _ => some ⟨event.y + 1, 5, 31⟩
    | _ => some event
  else none

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 18 and n.º 19 (vigor 2019-05-04). Sum enforced when the
accelerated amount is not paid: in every case the whole outstanding debt, so a default on the part of one
asset also makes every other instalment due. -/
def enforcedAfterDefault (e : DeferralEvent) (remainingWithInterest : Int) : Int :=
  if endsDeferral e then remainingWithInterest else 0

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 9 (vigor 2019-05-04). Destinations that oblige a company in
deferral to pay the rest, in the words of the paragraph: "um território ou país que não seja um Estado
membro da União Europeia ou para um país terceiro que seja parte do [EEE] com o qual esteja em vigor um
acordo". -/
def n9Literal (d : Destination) : Bool := decide (d ≠ .eu) || decide (d = .eeaAgreement)

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 9 (vigor 2019-05-04). Deadline of n.º 9, "no prazo estabelecido
na alínea b) do n.º 1 do artigo 104.º", i.e. the term for the return. `reference` is the cessation that
fixes the term: the original transfer out of Portugal, or the later move. -/
def n9Deadline (reference : Date) : Date := exitReturnDeadline reference

/-- Source: Lei 2/2014 [anexo] art. 83 n.º 12 and n.º 13 (vigor 2019-05-04). Losses from before the
cessation usable by the Portuguese permanent establishment that keeps the assets: in the proportion of
the market value of those assets (15.º n.º 1 c)), floored to the cent; none if 73.º n.º 10 applies. The
other limits of 52.º still apply. -/
def lossesToPE (antiAbuse73n10 : Bool) (losses marketValuePE marketValueTotal : Int) : Int :=
  if antiAbuse73n10 || decide (marketValueTotal ≤ 0) then 0 else losses * marketValuePE / marketValueTotal

/-- The two readings of n.º 7 b) give different dates exactly for cessations from October to December,
when the first payment falls in the next calendar year. -/
theorem may_readings_differ_iff (c : Date) (hm : 1 ≤ c.m ∧ c.m ≤ 12) (k : Nat) :
    instalmentDue .fromTransferYear c (k + 1) ≠ instalmentDue .fromFirstPayment c (k + 1) ↔ 10 ≤ c.m := by
  simp only [instalmentDue, exitReturnDeadline, eomAfter, monthIndex, ne_eq, Date.mk.injEq, and_true]
  omega

/-- For a cessation on 15 November 2025: first payment 28 February 2026, the second on 31 May 2026 (three
months later) or 31 May 2027. -/
example : instalmentDue .fromFirstPayment ⟨2025, 11, 15⟩ 0 = ⟨2026, 2, 28⟩ ∧
    instalmentDue .fromTransferYear ⟨2025, 11, 15⟩ 1 = ⟨2026, 5, 31⟩ ∧
    instalmentDue .fromFirstPayment ⟨2025, 11, 15⟩ 1 = ⟨2027, 5, 31⟩ := by decide

/-- The term for the return always ends after the cessation. -/
theorem exitReturnDeadline_after (c : Date) (hm : 1 ≤ c.m ∧ c.m ≤ 12) (hd : c.d ≤ 31) :
    c < exitReturnDeadline c := by
  show c.key < (exitReturnDeadline c).key
  simp only [key, exitReturnDeadline, eomAfter, monthIndex]
  generalize daysInMonth _ _ = x
  omega

/-- FINDING. A company in deferral later moves its residence to a State outside the EU and the EEA. Both
83 n.º 9 and 83 n.º 16 c) with 17 b) order payment of the rest, with different deadlines. 17 b) says by
the date of the move. N.º 9 says within the term for the return: counted from the move, that term always
ends later (first conjunct); counted from the original transfer out of Portugal, it had already ended
for every move made after the first payment date (second conjunct). Neither paragraph yields to the
other: n.º 16 is "sem prejuízo" of n.º 7, not of n.º 9, and the same Lei 32/2019 (2.º) wrote both. -/
theorem subsequent_move_deadlines_conflict (original move : Date) (hm : 1 ≤ move.m ∧ move.m ≤ 12)
    (hd : move.d ≤ 31) (later : instalmentDue .fromTransferYear original 0 < move) :
    paymentAfterEvent (.residenceMoved .other) move = some move ∧ n9Literal .other = true ∧
    move < n9Deadline move ∧ n9Deadline original < move :=
  ⟨by simp [paymentAfterEvent, endsDeferral, Destination.privileged], by decide,
    exitReturnDeadline_after move hm hd, later⟩

/-- FINDING (drafting). The literal n.º 9 ("ou para um país terceiro que seja parte") and n.º 16 c) differ
for exactly one destination, the EEA State with the agreement, for which n.º 2 grants the deferral. So a
company moving from Portugal straight to such a State may defer, but one that first moves to an EU State
and then there must pay everything. N.º 16 b) has the coherent wording: "nem um país terceiro".
Depends on the literal reading; reading n.º 9 like n.º 16 b) removes the mismatch. -/
theorem n9_literal_scope (d : Destination) :
    n9Literal d ≠ endsDeferral (.residenceMoved d) ↔ d = .eeaAgreement := by
  cases d <;> decide

/-! ## 86 — incorporation of a sole trader's business -/

/-- Source: Lei 2/2014 [anexo] art. 86 n.º 1 and n.º 1 a), b) (vigor 2023-01-01). When 38.º n.º 1 of the
CIRS applies, the company keeps the trader's tax values (`traderBasis`) and depreciation method, and the
result on a transferred asset is computed as if there had been no transfer. Otherwise the basis is the
value at which the company acquired it. `depreciation` = tax depreciation accumulated by the company. -/
def resultOnTransferredAsset (neutralityApplies : Bool) (proceeds traderBasis acquisitionValue
    depreciation : Int) : Int :=
  proceeds - ((if neutralityApplies then traderBasis else acquisitionValue) - depreciation)

/-- Regime applied to inventory adjustments, impairments and provisions received. -/
inductive AllowanceRegime | asForTheTrader | general
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 86 n.º 1 c) (vigor 2023-01-01). Inventory adjustments, impairment losses
and provisions transferred keep, for tax purposes, the regime they had for the individual. -/
def allowanceRegime (neutralityApplies : Bool) : AllowanceRegime :=
  if neutralityApplies then .asForTheTrader else .general

/-- Source: Lei 2/2014 [anexo] art. 86 n.º 2 (vigor 2023-01-01). Losses of the individual's business
activity, not yet deducted, that the new company may deduct in one period: at most 50 % of that period's
taxable profit (whole cents), only when 38.º n.º 1 of the CIRS applies. -/
def traderLossDeduction (neutralityApplies : Bool) (pool profit : Int) : Int :=
  if neutralityApplies && decide (0 < profit) then min (max pool 0) (profit / 2) else 0

/-- The inherited losses are used more slowly than the company's own: the 50 % cap never exceeds the 65 %
cap of 52.º n.º 2, and at least half of each profit stays taxable whatever the pool. -/
theorem trader_losses_slower (b : Bool) (pool profit : Int) (h : 0 ≤ profit) :
    traderLossDeduction b pool profit ≤ Law.IRC.Base.lossDeduction false pool profit ∧
    profit ≤ 2 * (profit - traderLossDeduction b pool profit) := by
  unfold traderLossDeduction Law.IRC.Base.lossDeduction Law.IRC.Base.lossCap
  cases b <;> simp <;> (repeat' split) <;> omega

/-! ## 92 — minimum tax -/

/-- Tax benefits sorted as in 92 n.os 1 to 3. -/
inductive Benefit
  | contractual                  -- n.º 2 a)
  | sifide2                      -- n.º 2 b)
  | freeZones                    -- n.º 2 c): EBF 33.º ff.
  | rateReduction                -- n.º 2 c)
  | ebf19 | ebf32A               -- n.º 2 d)
  | rfai                         -- n.º 2 e)
  | ebf41A                       -- n.º 2 g)
  | ebf43D                       -- n.º 2 i)
  | ebf19B                       -- n.º 2 j)
  | ebf41Bn6                     -- n.º 2 k)
  | foodDonations (toStateIpssOrNgo : Bool)  -- n.º 2 l): EBF 62.º
  | circBenefit                  -- n.º 3: benefits in the CIRC itself
  | circ43n13                    -- n.º 1: pension contributions of 43.º n.º 13
  | anyOther
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 92 n.º 1, n.º 2 and n.º 3 (vigor 2023-05-18). Whether a benefit counts
for the 90 % floor: all do, plus the regime of 43.º n.º 13, except the list of n.º 2 and the other
benefits in the Code. Food donations are excluded only when made to the State, private social solidarity
institutions or non-profit NGOs. -/
def countsForFloor : Benefit → Bool
  | .circ43n13 | .anyOther => true
  | .foodDonations ok => !ok
  | _ => false

/-- Amounts of one tax period, in cents. `ircActual` is the tax of 90.º n.º 1 as assessed;
`ircWithout` is the same tax recomputed without the counted benefits that work on the tax base.
`doubleTaxRelief` = deductions of 90.º n.º 2 a), b); `countedCredits`, `excludedCredits` = deductions of
90.º n.º 2 c) for benefits counted and excluded (`countsForFloor`). -/
structure Assessment where
  ircActual : Int
  ircWithout : Int
  doubleTaxRelief : Int
  countedCredits : Int
  excludedCredits : Int

/-- Source: Lei 2/2014 [anexo] art. 92 n.º 1 (vigor 2023-05-18). Tax after the deductions of 90.º n.º 2 a)
to c), in hundredths of a cent, with the floor: for entities mainly carrying on a commercial, industrial
or agricultural activity and for non-residents with a permanent establishment, not less than 90 % of the
amount without benefits. Reading A: excluded benefits (n.º 2) reduce both sides of the comparison. -/
def floorA (inScope : Bool) (a : Assessment) : Int :=
  let net := a.ircActual - a.doubleTaxRelief - a.countedCredits - a.excludedCredits
  let without := a.ircWithout - a.doubleTaxRelief - a.excludedCredits
  if inScope then max (max 0 (100 * net)) (90 * without) else max 0 (100 * net)

/-- Source: Lei 2/2014 [anexo] art. 92 n.º 1 and n.º 2 (vigor 2023-05-18). Reading B: excluded benefits are
left out of the comparison and deducted in full afterwards. -/
def floorB (inScope : Bool) (a : Assessment) : Int :=
  let net := a.ircActual - a.doubleTaxRelief - a.countedCredits
  let without := a.ircWithout - a.doubleTaxRelief
  if inScope then max 0 (max (100 * net) (90 * without) - 100 * a.excludedCredits)
  else max 0 (100 * (net - a.excludedCredits))

/-- Reading A never asks for less tax than reading B, and the difference is at most 10 % of the excluded
benefits. So the exclusion list is fully neutral only under reading B. -/
theorem floor_readings (s : Bool) (a : Assessment) (h : 0 ≤ a.excludedCredits) :
    0 ≤ floorA s a - floorB s a ∧ floorA s a - floorB s a ≤ 10 * a.excludedCredits := by
  cases s <;> simp only [floorA, floorB, if_true, Bool.false_eq_true, if_false] <;> omega

/-- The bound is reached: 1000 € of tax, 200 € of counted and 100 € of excluded credits. -/
example : floorA true ⟨100000, 100000, 0, 20000, 10000⟩ = 100 * 81000 ∧
    floorB true ⟨100000, 100000, 0, 20000, 10000⟩ = 100 * 80000 := by decide

/-! ## 94 — withholding tax -/

/-- Income kinds of 94 n.º 1. -/
inductive IncomeKind
  | intellectualProperty                                 -- a)
  | equipmentUse                                         -- b)
  | capital                                              -- c)
  | rent                                                 -- c)
  | boardRemuneration                                    -- d)
  /-- e); `raffleOrContest` marks raffles, loto, draws and contests, the prizes of 87.º n.º 4 d). -/
  | prize (raffleOrContest : Bool)
  | performers                                           -- f)
  | intermediation                                       -- g)
  /-- g); other services, with the sector exception (transport, communications, finance). -/
  | services (performedOrUsedInPortugal exceptedSector : Bool)
  deriving DecidableEq, Repr

structure Income where
  kind : IncomeKind
  /-- n.º 2: income listed in 4.º n.º 3 ... -/
  listed4n3 : Bool
  /-- ... and not excepted by 4.º n.º 4. -/
  excepted4n4 : Bool
  /-- The debtor is an IRC taxpayer, or the income is a cost of the business of an IRS taxpayer who keeps
  or must keep accounts. -/
  businessDebtor : Bool
  nonResidentHolder : Bool
  attributableToPortuguesePE : Bool
  /-- n.º 3 a): capital income excluded from an IRC exemption under 9.º, 10.º or the EBF. -/
  excludedFromExemption : Bool
  /-- n.º 3 c): account held for unidentified third parties, beneficial owner not identified. -/
  unidentifiedOwner : Bool
  /-- 87.º n.º 4 i): non-resident domiciled in a listed privileged tax jurisdiction. -/
  listedTaxHaven : Bool

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 1 and n.º 2 (vigor 1900-01-01). Income subject to withholding. It
must be obtained in Portugal. Capital income and rent need a business debtor; performers' income also a
non-resident holder; services must be performed or used in Portugal and not belong to transport,
communications or finance. -/
def subjectToWithholding (i : Income) : Bool :=
  i.listed4n3 && !i.excepted4n4 &&
  match i.kind with
  | .capital | .rent => i.businessDebtor
  | .performers => i.businessDebtor && i.nonResidentHolder
  | .services used excepted => used && !excepted
  | _ => true

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 3 (vigor 1900-01-01). Withholding is a payment on account except
when final: a) capital income excluded from an exemption; b) any income but rent of a non-resident
without a Portuguese permanent establishment to which it is attributable; c) capital income in accounts
for unidentified third parties, unless the beneficial owner is identified. -/
def isFinal (i : Income) : Bool :=
  (i.kind == .capital && i.excludedFromExemption) ||
  (i.kind != .rent && i.nonResidentHolder && !i.attributableToPortuguesePE) ||
  (i.kind == .capital && i.unidentifiedOwner)

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 5 (vigor 1900-01-01). Final withholding uses the rate of 87.º
(text in force from 2025-11-12): 35 % for unidentified owners (n.º 4 h)), for raffle and contest prizes of
non-residents (n.º 4 d)) and for capital income of holders in listed jurisdictions (n.º 4 i)); 25 % for
other non-residents (n.º 4); 17 % for the rest (n.º 1 and n.º 5). -/
def finalRate (i : Income) : Int :=
  if i.kind == .capital && i.unidentifiedOwner then 35000
  else if i.nonResidentHolder && !i.attributableToPortuguesePE then
    (if i.kind == .prize true || (i.kind == .capital && i.listedTaxHaven) then 35000 else 25000)
  else 17000

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 4 and n.º 5 (vigor 1900-01-01). Withholding rate: 25 %, or 21,5 %
on remuneration of members of governing bodies; if the withholding is final, the rate of 87.º. -/
def withholdingRate (i : Income) : Int :=
  if !subjectToWithholding i then 0
  else if isFinal i then finalRate i
  else if i.kind == .boardRemuneration then 21500
  else 25000

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 6 (vigor 1900-01-01). The duty arises on the date the CIRS sets
for the same obligation or, failing one, when the income is made available. -/
def withholdingDate (dateUnderIRS : Option Date) (madeAvailable : Date) : Date :=
  dateUnderIRS.getD madeAvailable

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 6 (vigor 1900-01-01). Amounts withheld are delivered to the State
by day 20 of the month after the one in which they were deducted. -/
def deliveryDeadline (deducted : Date) : Date :=
  let n := monthIndex deducted + 1
  ⟨n / 12, n % 12 + 1, 20⟩

inductive Withholder | debtor | registrarOrDepositary | assetManager
  deriving DecidableEq, Repr

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 7 and n.º 9 (vigor 1900-01-01). Who withholds: a resident asset
manager that pays the income and holds an account under DL 163/94 (5.º n.º 1) with the registrar or
depositary; otherwise, for securities subject to registration or deposit issued by residents, the
registrar or depositary; otherwise the debtor. -/
def withholder (paidByResidentAssetManagerWithAccount registeredSecurity residentIssuer : Bool) : Withholder :=
  if paidByResidentAssetManagerWithAccount then .assetManager
  else if registeredSecurity && residentIssuer then .registrarOrDepositary
  else .debtor

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 10 (vigor 1900-01-01). Income in kind: the base is the market
value plus the withholding itself, so `w` is the fixed point of `w = rate · (marketValue + w)`. -/
def IsInKindWithholding (rate : Int) (marketValue w : Int) : Prop :=
  100000 * w = rate * (marketValue + w)

/-- N.º 10 grosses up the rate: at 25 % the withholding is exactly one third of the market value, not one
quarter. -/
theorem in_kind_at_25 (v w : Int) : IsInKindWithholding 25000 v w ↔ 3 * w = v := by
  unfold IsInKindWithholding; omega

/-- The final 35 % becomes 35/65 (about 53,8 %) of the market value. -/
theorem in_kind_at_35 (v w : Int) : IsInKindWithholding 35000 v w ↔ 65 * w = 35 * v := by
  unfold IsInKindWithholding; omega

/-- The 21,5 % rate never reaches a non-resident member of a governing body without a Portuguese permanent
establishment: their withholding is final and n.º 5 sends it to the 25 % of 87.º n.º 4. -/
theorem board_rate_not_for_nonresidents (i : Income) (hk : i.kind = .boardRemuneration)
    (hs : subjectToWithholding i = true) (hn : i.nonResidentHolder = true)
    (hp : i.attributableToPortuguesePE = false) : withholdingRate i = 25000 := by
  simp [withholdingRate, hs, isFinal, finalRate, hk, hn, hp]

/-! ## 95 — refunds under EU law -/

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 1 (vigor 2016-03-31). Dividends covered by 14.º n.os 3, 6 and 8 on
which tax was withheld *only* because the minimum holding period was not met: refundable if withheld up
to the date on which one year of uninterrupted holding is completed, once it is completed.
`monthsAtWithholding` and `monthsHeld` are uninterrupted months at the withholding and in total. -/
def refundable95n1 (onlyHoldingPeriodFailed : Bool) (monthsAtWithholding monthsHeld : Nat) : Bool :=
  onlyHoldingPeriodFailed && decide (monthsAtWithholding ≤ 12) && decide (12 ≤ monthsHeld)

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 1 (vigor 2016-03-31). Last day to claim: two years from the date
on which the year of holding is completed. The proof of 14.º n.º 4 or n.º 9 must accompany the claim. -/
def claimDeadline95n1 (acquired : Date) : Date := addYears (addYears acquired 1) 2

/-- Conditions of 95 n.º 2 on payer and recipient. -/
structure EUDividend where
  /-- Distributor resident, subject to and not exempt from IRC, or subject to the tax of 7.º. -/
  payerTaxed : Bool
  recipientInOtherEUState : Bool
  recipientInEEA : Bool
  eeaCooperation : Bool
  /-- n.º 3: proof that the recipient meets 2.º of the Directive. -/
  directiveConditionsProved : Bool

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 2 and n.º 3 (vigor 2016-03-31). Access to the refund of excess
withholding: taxed resident payer, recipient resident in another EU State, or in the EEA with tax
cooperation equivalent to the EU's, and proof of the Directive conditions. -/
def eligible95n2 (d : EUDividend) : Bool :=
  d.payerTaxed && (d.recipientInOtherEUState || (d.recipientInEEA && d.eeaCooperation)) &&
  d.directiveConditionsProved

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 2 and n.º 3 (vigor 2016-03-31). Tax, in 10⁻⁵ cent, that the rates
of 87.º n.º 1 and 87-A n.º 1 would give on a dividend, with the surcharge brackets applied to all the
recipient's income (`worldIncome`, dividend included). Reading: the dividend is the top slice. -/
def comparisonTaxTop (dividend worldIncome : Int) : Int :=
  Law.IRC.Regimes.irc87 * dividend +
  (Law.IRC.derramaEstadual worldIncome - Law.IRC.derramaEstadual (worldIncome - dividend))

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 2 and n.º 3 (vigor 2016-03-31). Same tax, reading: the dividend
bears the average surcharge on all income, rounded down to 10⁻⁵ cent. -/
def comparisonTaxAverage (dividend worldIncome : Int) : Int :=
  Law.IRC.Regimes.irc87 * dividend + Law.IRC.derramaEstadual worldIncome * dividend / worldIncome

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 2 (vigor 2016-03-31). Refund: the withholding in excess of the
comparison tax, both in 10⁻⁵ cent. -/
def refund95n2 (eligible : Bool) (withheld comparisonTax : Int) : Int :=
  if eligible then max 0 (withheld - comparisonTax) else 0

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 3 (vigor 2016-03-31). Last day to claim: two years from the end of
the calendar year following the one of the taxable event. -/
def claimDeadline95n2 (taxableEvent : Date) : Date := ⟨taxableEvent.y + 3, 12, 31⟩

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 4 (vigor 2016-03-31). The refund is made by the end of the third
month after the one in which the necessary evidence was submitted. -/
def refundDeadline95 (evidenceSubmitted : Date) : Date := eomAfter evidenceSubmitted 3

/-- Source: Lei 2/2014 [anexo] art. 95 n.º 5 (vigor 2016-03-31). Interest to the claimant on a late refund, at
the compensatory-interest rate (`rate`, yearly, milli-percent), from the end of the term of n.º 4.
Result × 1/(365 · 100000) cents. -/
def lateRefundInterest95 (evidenceSubmitted refunded : Date) (amount : Int) (rate : Int) : Int :=
  amount * rate * ((refunded.toDays - (refundDeadline95 evidenceSubmitted).toDays : Nat) : Int)

/-- With income of at most 1 500 000 € no surcharge applies, so both readings give 17 %, and an EU recipient
recovers 8 points of a 25 % withholding. -/
theorem refund_small_income (dividend w : Int) (h0 : 0 ≤ dividend)
    (hw : w ≤ 150000000) :
    refund95n2 true (25000 * dividend) (comparisonTaxTop dividend w) = 8000 * dividend ∧
    refund95n2 true (25000 * dividend) (comparisonTaxAverage dividend w) = 8000 * dividend := by
  have e : ∀ x : Int, x ≤ 150000000 → Law.IRC.derramaEstadual x = 0 := by
    intro x hx; unfold Law.IRC.derramaEstadual Law.IRC.m1_5 Law.IRC.m7_5 Law.IRC.m35; omega
  have e1 := e w hw
  have e2 := e (w - dividend) (by omega)
  constructor
  · simp only [refund95n2, comparisonTaxTop, Law.IRC.Regimes.irc87, e1, e2, if_true]; omega
  · simp only [refund95n2, comparisonTaxAverage, Law.IRC.Regimes.irc87, e1, Int.zero_mul, Int.zero_ediv,
      if_true]
    omega

/-- A dividend that is the top slice above 35 000 000 € carries 17 % + 9 % = 26 %, above the 25 % withheld,
so nothing is refunded under the top-slice reading. -/
theorem no_refund_top_bracket (dividend w : Int) (h0 : 0 ≤ dividend) (h : 3500000000 ≤ w - dividend) :
    refund95n2 true (25000 * dividend) (comparisonTaxTop dividend w) = 0 := by
  have e : Law.IRC.derramaEstadual w - Law.IRC.derramaEstadual (w - dividend) = 9000 * dividend := by
    unfold Law.IRC.derramaEstadual Law.IRC.m1_5 Law.IRC.m7_5 Law.IRC.m35; omega
  simp only [refund95n2, comparisonTaxTop, Law.IRC.Regimes.irc87, e, if_true]; omega

/-- FINDING, first half. 95 n.º 1 covers the profits of 14.º n.º 8 (Swiss parent with at least 25 %), whose
exemption needs a holding "desde há pelo menos dois anos", but speaks of completing "o período de um ano".
A dividend paid between month 12 and month 24 is not exempt under n.º 8 and is never refundable under
95 n.º 1, however long the shares are then kept. Matters only to a Swiss parent that does not qualify
under 14.º n.º 3 (treaty State with cooperation, minimum foreign rate). -/
theorem swiss_refund_gap (pct m held : Nat) (h1 : 12 < m) (h2 : m < 24) :
    Law.IRC.Regimes.exempt14n8 pct m true true = false ∧ refundable95n1 true m held = false := by
  have a : ¬ 24 ≤ m := by omega
  have b : ¬ m ≤ 12 := by omega
  simp [Law.IRC.Regimes.exempt14n8, refundable95n1, a, b]

/-- FINDING, second half. The earlier dividend is better off: withheld in the first year, it is refundable
as soon as twelve months are completed, when the two years of 14.º n.º 8 are still not met. -/
theorem swiss_refund_before_exemption (pct m held : Nat) (h1 : m ≤ 12) (h2 : 12 ≤ held) (h3 : held < 24) :
    Law.IRC.Regimes.exempt14n8 pct held true true = false ∧ refundable95n1 true m held = true := by
  have a : ¬ 24 ≤ held := by omega
  simp [Law.IRC.Regimes.exempt14n8, refundable95n1, a, h1, h2]

/-! ## 96 — refunds under the interest and royalties Directive -/

/-- Source: Lei 2/2014 [anexo] art. 96 n.º 3 (vigor 1900-01-01). The exemption of interest and royalties
(14.º n.os 12 and 16) is refused, even if the other conditions of 14.º n.º 13 hold, when the minimum
holding was not kept without interruption for the two years before the date the duty to withhold
arises. -/
def interestRoyaltyExempt (otherConditions : Bool) (heldSince withholdingDuty : Date) : Bool :=
  otherConditions && decide (addYears heldSince 2 ≤ withholdingDuty)

/-- Source: Lei 2/2014 [anexo] art. 96 n.º 4 (vigor 1900-01-01). Tax withheld on interest and royalties only
because the holding period was not met is refundable if withheld up to the completion of two years of
uninterrupted holding (`heldUntil` = last day of holding so far), on a claim filed within two years of the
date the conditions were met, with proof of them. -/
def refundable96 (onlyHoldingPeriodFailed proof : Bool) (heldSince heldUntil withheld conditionsMet claim :
    Date) : Bool :=
  onlyHoldingPeriodFailed && proof && decide (withheld ≤ addYears heldSince 2) &&
  decide (addYears heldSince 2 ≤ heldUntil) && decide (claim ≤ addYears conditionsMet 2)

/-- Source: Lei 2/2014 [anexo] art. 96 n.º 5 and n.º 6 (vigor 1900-01-01). The refund is due one year after the
claim and the certificate are submitted (the later of the two), extended by the days the procedure was
stopped for reasons attributable to the claimant. -/
def refundDeadline96 (claim certificate : Date) (daysStoppedByClaimant : Nat) : Date :=
  (addYears (if claim ≤ certificate then certificate else claim) 1).addDays daysStoppedByClaimant

/-- Source: Lei 2/2014 [anexo] art. 96 n.º 5 (vigor 1900-01-01). Interest to the claimant on a late refund, at
the compensatory-interest rate, after the term of one year. Result × 1/(365 · 100000) cents. -/
def lateRefundInterest96 (deadline refunded : Date) (amount : Int) (rate : Int) : Int :=
  amount * rate * ((refunded.toDays - deadline.toDays : Nat) : Int)

end Law.Acts.Lei_2_2014.P003
