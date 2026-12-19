import Law.Common

/-!
# DRR 1/2019/A — execution of the 2019 Azores regional budget, batch 007

Text: DB consolidated version (vigor shown by the DB as 1900-01-01 for every article).

## Articles formalized
* art. 5 (use of treasury balances, including earmarked ones; earmarked amounts restored by end of 2019);
* art. 8 (year-end deadlines: fund requisitions by the 15th of the preceding month, three PLCs by the 15th,
  30 November authorisation cut-off for goods and services and its exceptions, the 30 Dec / 24 Jan / 31 Jan
  closing dates, back-dating of late 2019 payments to 31 Dec 2019, exceptional extension to 29 Feb 2020);
* art. 9 (petty-cash funds: constitution conditions, restored by 30 Dec 2019);
* art. 14 (leases: finance member; Conselho do Governo above 100 000 €/year; short leases < 6 months);
* art. 16 (delegation of spending powers: who may delegate to whom, the 50 000 € and 2 500 € soft caps, the
  4 000 € furniture/equipment and representation reserve, validity across years);
* art. 17 (multi-year commitments: prior finance authorisation, per-year caps, extra-works exemption);
* art. 18 (reporting deadlines of autonomous funds and SPER entities; retention of transfers on default);
* art. 21 (tax/social-security status check before payments; retention capped at 25 %, pro-rata split).

## Modelling choices and readings
* Money in cents; the 25 % cap of art. 21 is kept exact via `Law.scaled` (units of 10⁻⁵ cent), no rounding.
* «até» (deadlines) and «a partir de» are read inclusively. A deadline «nos N dias subsequentes» to a date `t`
  ends on `t + N`.
* Judgment conditions («interesse público», «reconhecida necessidade», «casos excecionais devidamente
  fundamentados», «casos ponderosos», «devidamente justificados do ponto de vista funcional») are Bool inputs.
* Art. 16 n.os 2–3 «não devem … ultrapassar» are modelled as caps that bind unless the ponderous-case input holds.
* Art. 8 n.º 4: the trailing «desde que previamente autorizadas pelo membro … finanças» may qualify only the last
  item (Plan programmes) or every listed exception. Both readings are encoded (`art8Exempt`, `art8ExemptWide`);
  they differ exactly on the non-Plan exceptions without that authorisation (`art8_n4_readings_differ`). The
  narrow (last-item) reading is adopted.

## Notes (not findings)
* Art. 8 n.º 5 b) allows treasury operations «até 31 de janeiro de 2020» while n.º 7 forbids payments «a partir de
  31 de janeiro de 2020»: read inclusively both speak to 31 January (`art8_31jan_overlap`). The «salvo o disposto
  no n.º 7» of n.º 5 b) makes n.º 7 prevail, so 31 January is closed save the exceptional regime
  (`art8_treasury_open`).
* Autonomous services close a week before the treasuries (24 vs 31 Jan 2020, `art8_saf_close_earlier`).
* Art. 9 n.º 2 (30 Dec 2019) coincides with the art. 8 n.º 5 a) PAP deadline.
* Art. 14 n.º 2 removes Conselho authorisation for any lease under six months, whatever its annual value
  (`art14_short_lease_never_conselho`).
* Art. 16 n.º 4 reserves furniture/equipment above 4 000 € to the member of Government, so an alínea d) delegate
  cannot authorise such a purchase even within the 50 000 € cap (`art16_n4_cuts_into_d`); for alínea e)
  delegates the 2 500 € cap already lies below 4 000 € (`art16_n4_moot_for_e`).
* Art. 18: the 5-day financing report always falls before the 27th-day quarterly statements
  (`art18_financing_before_statements_2019`).
* Art. 21: retention never exceeds 25 % of the payment nor the debt; the n.º 5 split exhausts the retention
  (`art21_retention_le_cap`, `art21_retention_le_debt`, `art21_split_sum`).
* Arts. 5, 8 and 9 are tied by their own text to the 2019 budget year (dates in 2019/2020); they are formalized
  as written.

## Left out
Cross-referenced provisions (DLR 1/2019/A arts. 6 and 26, Lei 8/2012 art. 6, Lei 110/2009 art. 198) were not
read and are not encoded. Purely informational duties (art. 18 n.os 3, 5) have nothing to compute.

## Findings
None.
-/

namespace Law.Acts.DRR_1_2019_A.P007

open Law

/-! ## Art. 5 — treasury balances -/

/-- Source: DRR 1/2019/A [corpo] art. 5 (vigor 1900-01-01). Government may use treasury balances iff public interest,
acting through the finance member, and no delay in handing funds to third parties. -/
def art5MayUseBalances (publicInterest viaFinanceMember delaysThirdParties : Bool) : Bool :=
  publicInterest && viaFinanceMember && !delaysThirdParties

/-- Source: DRR 1/2019/A [corpo] art. 5 (vigor 1900-01-01). Earmarked balances used must be restored by the end of the
2019 economic year; non-earmarked ones carry no restoration deadline. -/
def art5RestoreBy (earmarked : Bool) : Option Date :=
  if earmarked then some ⟨2019, 12, 31⟩ else none

/-! ## Art. 8 — deadlines -/

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 1 (vigor 1900-01-01). Fund requisitions and payroll for month `m` of year
`y` must reach the regional public-accounting delegations by the 15th of the preceding month. -/
def art8RequisitionDue (y m : Nat) : Date :=
  if m ≤ 1 then ⟨y - 1, 12, 15⟩ else ⟨y, m - 1, 15⟩

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 2 (vigor 1900-01-01). Integrated services submit by the 15th of each month
three PLCs (personnel, running costs, investment), save duly reasoned exceptional cases. -/
def art8PlcCompliant (day plcs : Nat) (exceptional : Bool) : Bool :=
  exceptional || (day ≤ 15 && plcs == 3)

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 5 a) (vigor 1900-01-01). Deadline for PAPs, requisitions and other
withdrawal documents to enter the regional treasuries. -/
def art8PapDeadline : Date := ⟨2019, 12, 30⟩

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 5 c) (vigor 1900-01-01). Services with administrative and financial
autonomy may record revenue and pay until 24 January 2020. -/
def art8SafDeadline : Date := ⟨2020, 1, 24⟩

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 5 b) (vigor 1900-01-01). Treasury operations take place until 31 January
2020, «salvo o disposto no n.º 7». -/
def art8TreasuryDeadline : Date := ⟨2020, 1, 31⟩

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 7 (vigor 1900-01-01). Absolute outer limit for exceptional 2019 payments
authorised by Conselho do Governo resolution. -/
def art8ExceptionalLimit : Date := ⟨2020, 2, 29⟩

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 5 b) (vigor 1900-01-01). Literal n.º 5 b): treasury operation on `d` permitted. -/
def art8n5bPermits (d : Date) : Bool := decide (d ≤ art8TreasuryDeadline)

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 7 (vigor 1900-01-01). Literal n.º 7: payments on account of the 2019 budget
forbidden from 31 Jan 2020, unless exceptional, reasoned and authorised by CGR resolution and not after 29 Feb 2020
(authorisations not executed by then lapse). -/
def art8n7Forbids (d : Date) (exceptionalResolution : Bool) : Bool :=
  decide (art8TreasuryDeadline ≤ d) && !(exceptionalResolution && decide (d ≤ art8ExceptionalLimit))

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 5 b) (vigor 1900-01-01). Combined treasury rule: n.º 7 prevails over
n.º 5 b) by the latter's «salvo» clause. -/
def art8TreasuryOpen (d : Date) (exceptionalResolution : Bool) : Bool :=
  !art8n7Forbids d exceptionalResolution && (art8n5bPermits d || exceptionalResolution)

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 6 (vigor 1900-01-01). 2019 payments made after 30 Dec 2019 are recorded
with date 31 Dec 2019. -/
def art8RecordDate (paid : Date) : Date :=
  if art8PapDeadline < paid then ⟨2019, 12, 31⟩ else paid

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). Prior authorisation of goods/services charges ends on
30 November 2019. -/
def art8AuthorisationCutoff : Date := ⟨2019, 11, 30⟩

/-- Categories of n.º 4 exceptions. -/
inductive Art8Kind | staffTravel | unforeseenUrgent | fixedRunning | multiYearAssumed | planProgramme | ordinary
  deriving DecidableEq, Repr

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 4 (vigor 1900-01-01). Narrow reading: finance-member prior authorisation
qualifies only the Plan-programme exception. -/
def art8Exempt (k : Art8Kind) (financeAuth : Bool) : Bool :=
  match k with
  | .ordinary => false
  | .planProgramme => financeAuth
  | _ => true

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 4 (vigor 1900-01-01). Wide reading: the authorisation qualifies every
listed exception. -/
def art8ExemptWide (k : Art8Kind) (financeAuth : Bool) : Bool :=
  k != .ordinary && financeAuth

/-- Source: DRR 1/2019/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). A goods/services charge may be contracted iff exempt
under n.º 4, or it can be processed within the n.º 5 deadlines and was authorised by 30 Nov 2019. -/
def art8MayContract (k : Art8Kind) (financeAuth processableInTime : Bool) (authorised : Date) : Bool :=
  art8Exempt k financeAuth || (processableInTime && decide (authorised ≤ art8AuthorisationCutoff))

theorem art8_31jan_overlap :
    art8n5bPermits ⟨2020, 1, 31⟩ = true ∧ art8n7Forbids ⟨2020, 1, 31⟩ false = true := by decide

theorem art8_treasury_open :
    art8TreasuryOpen ⟨2020, 1, 30⟩ false = true ∧ art8TreasuryOpen ⟨2020, 1, 31⟩ false = false ∧
    art8TreasuryOpen ⟨2020, 2, 29⟩ true = true ∧ art8TreasuryOpen ⟨2020, 3, 1⟩ true = false := by decide

/-- Nothing is ever open after 29 Feb 2020. -/
theorem art8_hard_stop (d : Date) (e : Bool) (h : art8ExceptionalLimit < d) :
    art8TreasuryOpen d e = false := by
  have hk : (20200229 : Nat) < d.key := h
  have h1 : decide (art8TreasuryDeadline ≤ d) = true :=
    decide_eq_true (show (20200131 : Nat) ≤ d.key by omega)
  have h2 : decide (d ≤ art8ExceptionalLimit) = false :=
    decide_eq_false (fun h' => by have : d.key ≤ 20200229 := h'; omega)
  have h3 : decide (d ≤ art8TreasuryDeadline) = false :=
    decide_eq_false (fun h' => by have : d.key ≤ 20200131 := h'; omega)
  cases e <;> simp [art8TreasuryOpen, art8n7Forbids, art8n5bPermits, h1, h2, h3]

theorem art8_saf_close_earlier : art8SafDeadline < art8TreasuryDeadline := by decide

theorem art8_n4_readings_differ (k : Art8Kind) (a : Bool) :
    art8Exempt k a ≠ art8ExemptWide k a ↔ (k ≠ .ordinary ∧ k ≠ .planProgramme ∧ a = false) := by
  cases k <;> cases a <;> decide

/-! ## Art. 9 — petty cash -/

/-- Source: DRR 1/2019/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Petty-cash funds may be set up iff recognised need,
proposal of the head of service and order of the supervising member. -/
def art9MayConstitute (recognisedNeed proposal despacho : Bool) : Bool := recognisedNeed && proposal && despacho

/-- Source: DRR 1/2019/A [corpo] art. 9 n.º 2 (vigor 1900-01-01). Petty-cash funds restored by 30 Dec 2019. -/
def art9RestoreBy : Date := ⟨2019, 12, 30⟩

/-! ## Art. 14 — leases -/

inductive Authority | financeMember | conselhoGoverno | sectoralMember
  deriving DecidableEq, Repr

/-- Source: DRR 1/2019/A [corpo] art. 14 n.º 1 (vigor 1900-01-01). Annual-value threshold (100 000,00 €) above which a
lease goes to the Conselho do Governo Regional. -/
def art14Threshold : Cents := 10000000

/-- Source: DRR 1/2019/A [corpo] art. 14 n.º 2 (vigor 1900-01-01). Authorising body: leases under six months
(renewals included) only need the competent member; otherwise finance member, or Conselho above 100 000 €/year. -/
def art14Authority (annualValue : Cents) (monthsInclRenewals : Nat) : Authority :=
  if monthsInclRenewals < 6 then .sectoralMember
  else if annualValue > art14Threshold then .conselhoGoverno
  else .financeMember

/-- Source: DRR 1/2019/A [corpo] art. 14 n.º 3 (vigor 1900-01-01). Short leases require prior communication to the
finance member. -/
def art14PriorCommunication (monthsInclRenewals : Nat) : Bool := monthsInclRenewals < 6

theorem art14_short_lease_never_conselho (v : Cents) (m : Nat) (h : m < 6) :
    art14Authority v m ≠ .conselhoGoverno := by simp [art14Authority, h]

/-! ## Art. 16 — delegation -/

inductive Delegator | conselho | presidente | secretario | membro | diretorOuSAF
  deriving DecidableEq, Repr

inductive Delegatee | membroGoverno | subsecretario | gabinete | orgaoAutonomo | diretorRegional | dirigenteDelegacao
  | dirigenteDependente | outro
  deriving DecidableEq, Repr

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 1 (vigor 1900-01-01). Permitted delegations a)–e); «noutros» under d)
only if functionally justified. `notPresident` marks a member other than the President (b)). -/
def art16MayDelegate (from_ : Delegator) (to : Delegatee) (functionallyJustified : Bool) : Bool :=
  match from_, to with
  | .conselho, .membroGoverno => true
  | .presidente, .membroGoverno => true
  | .secretario, .subsecretario => true
  | .membro, .gabinete | .membro, .orgaoAutonomo | .membro, .diretorRegional
  | .membro, .dirigenteDelegacao => true
  | .membro, .outro => functionallyJustified
  | .diretorOuSAF, .dirigenteDependente => true
  | _, _ => false

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 2 (vigor 1900-01-01). Soft cap of 50 000,00 € on alínea d) delegations. -/
def art16CapD : Cents := 5000000

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 3 (vigor 1900-01-01). Soft cap of 2 500,00 € on alínea e) delegations. -/
def art16CapE : Cents := 250000

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 2 (vigor 1900-01-01). Value within the delegated power (n.os 2–3), the cap
lifted in duly justified ponderous cases; a)–c) delegations carry no cap. -/
def art16WithinCap (from_ : Delegator) (value : Cents) (ponderous : Bool) : Bool :=
  ponderous || match from_ with
    | .membro => decide (value ≤ art16CapD)
    | .diretorOuSAF => decide (value ≤ art16CapE)
    | _ => true

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 4 (vigor 1900-01-01). Furniture, office or IT equipment above 4 000,00 €,
and representation expenses of any value, need the member of Government's own authorisation. -/
def art16ReservedToMember (isEquipment isRepresentation : Bool) (value : Cents) : Bool :=
  isRepresentation || (isEquipment && decide (value > 400000))

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 4 (vigor 1900-01-01). A delegate (d) or e)) may authorise an expense iff
within the cap and not reserved to the member. -/
def art16DelegateMayAuthorise (from_ : Delegator) (value : Cents) (ponderous isEquipment isRepresentation : Bool) :
    Bool :=
  art16WithinCap from_ value ponderous && !art16ReservedToMember isEquipment isRepresentation value

/-- Source: DRR 1/2019/A [corpo] art. 16 n.º 5 (vigor 1900-01-01). Delegations stay valid across economic years while
delegator and delegate remain in office, unless the act says otherwise. -/
def art16StillValid (delegatorInOffice delegateInOffice actLimits : Bool) : Bool :=
  delegatorInOffice && delegateInOffice && !actLimits

theorem art16_n4_cuts_into_d (v : Cents) (h1 : 400000 < v) (h2 : v ≤ art16CapD) :
    art16WithinCap .membro v false = true ∧ art16DelegateMayAuthorise .membro v false true false = false := by
  have a : decide (v ≤ art16CapD) = true := decide_eq_true h2
  have b : decide (v > 400000) = true := decide_eq_true h1
  simp [art16DelegateMayAuthorise, art16WithinCap, art16ReservedToMember, a, b]

theorem art16_n4_moot_for_e (v : Cents) (h : art16WithinCap .diretorOuSAF v false = true) :
    art16ReservedToMember true false v = false := by
  have hv : v ≤ 250000 := by simpa [art16WithinCap, art16CapE] using h
  have : ¬ (v > 400000) := by unfold Cents at *; omega
  simp [art16ReservedToMember, this]

/-! ## Art. 17 — multi-year commitments -/

/-- Source: DRR 1/2019/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). Prior finance-member order needed for charges in
more than one year or in another year, unless from an approved multi-year programme or exempted by n.º 3 (extra or
unforeseen works whose initial contract had the order, with budget cover at the date of the addendum). -/
def art17NeedsFinanceOrder (multiYearOrOtherYear approvedProgramme extraWorks initialHadOrder cabimento : Bool) :
    Bool :=
  multiYearOrOtherYear && !approvedProgramme && !(extraWorks && initialHadOrder && cabimento)

/-- Source: DRR 1/2019/A [corpo] art. 17 n.º 2 (vigor 1900-01-01). Order and contract must fix the maximum charge for
every economic year charged. -/
def art17CapsFixed (yearsCharged : List Nat) (cap : Nat → Option Cents) : Bool :=
  yearsCharged.all (fun y => (cap y).isSome)

/-! ## Art. 18 — reporting deadlines -/

/-- Last day of quarter `q` (1–4) of year `y`. -/
def quarterEnd (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Source: DRR 1/2019/A [corpo] art. 18 n.º 1 (vigor 1900-01-01). Financing-operations report due within the five days
following the end of each quarter. -/
def art18FinancingDue (y q : Nat) : Date := (quarterEnd y q).addDays 5

/-- Source: DRR 1/2019/A [corpo] art. 18 n.º 2 a) (vigor 1900-01-01). Monthly budget-execution, arrears and available
funds maps due within eight days following the month. -/
def art18MonthlyDue (y m : Nat) : Date := (⟨y, m, Date.daysInMonth y m⟩ : Date).addDays 8

/-- Source: DRR 1/2019/A [corpo] art. 18 n.º 2 b) (vigor 1900-01-01). Quarterly trial balance, balance sheet, income
statement and debt stock (b), c)) of SPER entities due by the 27th of the month after the quarter. -/
def art18StatementsDue (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 27⟩ else ⟨y, 3 * q + 1, 27⟩

/-- Source: DRR 1/2019/A [corpo] art. 18 n.º 4 (vigor 1900-01-01). Autonomous funds' management accounts due by
30 April of the following year. -/
def art18AccountsDue (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-- Source: DRR 1/2019/A [corpo] art. 18 n.º 6 (vigor 1900-01-01). On any missed deadline all budget transfers are
retained, except those for personnel expenses. -/
def art18TransferRetained (anyDeadlineMissed isPersonnel : Bool) : Bool := anyDeadlineMissed && !isPersonnel

theorem art18_financing_before_statements_2019 :
    ∀ q ∈ [1, 2, 3, 4], art18FinancingDue 2019 q < art18StatementsDue 2019 q := by decide

/-! ## Art. 21 — tax and contribution status before payments -/

/-- Source: DRR 1/2019/A [corpo] art. 21 n.º 1 (vigor 1900-01-01). Status check required before paying when a regularity
certificate is legally required in the procedure and its validity has run out. -/
def art21CheckRequired (certificateRequired validityExpired : Bool) : Bool := certificateRequired && validityExpired

/-- Source: DRR 1/2019/A [corpo] art. 21 n.º 3 (vigor 1900-01-01). Amount retained, exact in 10⁻⁵ cent: the debt, capped
at 25 % of the payment (n.º 5: also for cumulative tax + contribution debts). -/
def art21Retention (payment debt : Cents) : Int :=
  min (debt * 100000) (scaled payment 25000)

/-- Source: DRR 1/2019/A [corpo] art. 21 n.º 5 (vigor 1900-01-01). Share of the retention for the tax creditor, pro rata
to the credits (floor); the remainder goes to the social-security creditor. -/
def art21TaxShare (retention taxDebt contribDebt : Nat) : Nat :=
  if taxDebt + contribDebt = 0 then 0 else retention * taxDebt / (taxDebt + contribDebt)

/-- Source: DRR 1/2019/A [corpo] art. 21 n.º 5 (vigor 1900-01-01). Social-security share: the rest of the retention. -/
def art21ContribShare (retention taxDebt contribDebt : Nat) : Nat :=
  retention - art21TaxShare retention taxDebt contribDebt

theorem art21_retention_le_cap (p d : Cents) : art21Retention p d ≤ scaled p 25000 :=
  Int.min_le_right _ _

theorem art21_retention_le_debt (p d : Cents) : art21Retention p d ≤ d * 100000 :=
  Int.min_le_left _ _

theorem art21_taxshare_le (r t c : Nat) : art21TaxShare r t c ≤ r := by
  unfold art21TaxShare
  split
  · exact Nat.zero_le _
  · apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm (t + c) r]
    exact Nat.mul_le_mul_left r (Nat.le_add_right t c)

theorem art21_split_sum (r t c : Nat) : art21TaxShare r t c + art21ContribShare r t c = r := by
  have := art21_taxshare_le r t c
  unfold art21ContribShare
  omega

end Law.Acts.DRR_1_2019_A.P007
