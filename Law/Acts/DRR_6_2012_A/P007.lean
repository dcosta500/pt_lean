import Law.Common

/-!
# DRR 6/2012/A, batch 007: execution of the 2012 Azores regional budget

## Articles formalized
* art. 6 (duodecimal regime): the 2012 exemptions of n.º 1 (dotações up to 37 500 euros, fixed monthly or
  certain-date charges, chapter 50, double cabimento or refund), the n.º 2 exemption (reinforcements / entries to
  be applied without delay), anticipation of twelfths by the vice-president (delegable to the director regional of
  Budget and Treasury) and, in services with private budgets, by the regional secretary, or by the vice-president
  when the dotação exceeds 62 500 euros.
* art. 8 (deadlines): funds requests by day 15 of the previous month; ban on acquisition charges that cannot be
  processed in time, prior authorization by 30 November, and the n.º 3 exceptions; the entry deadlines
  (2012-12-31, or 2013-01-08 for expenses that must be continued), delegation operations by 2013-01-21 with
  late dispatch up to 2013-01-25, SAFIRA payments by 2013-01-18, the «Pagamento referente ao dia 31 de dezembro de
  2012» designation, and the cofres cut-off (from 2013-01-31; exceptionally by resolution, never after 2013-03-31).
* art. 9 (petty-cash funds): the two ways to constitute them and the 2013-03-31 deadline for the n.º 1 funds.
* art. 14 (leases): vice-president authorization, Council above 100 000 euros annual, and the short-lease
  (< 6 months incl. renewals) exception with the competent secretary and prior communication to the vice-president.
* art. 16 (delegation): who may delegate to whom (a)–e)), the 50 000 / 2 500 euro ceilings unless a weighty
  justified case, the member-of-Government reserve for furniture / office / IT equipment above 4 000 euros and
  representation expenses, and the validity of delegations across years.
* art. 17 (multi-year charges): vice-president prior authorization, the approved-programme exception, the
  per-year ceiling to be fixed, and the dispensation for extra / unforeseen works.
* art. 18 (reporting): the 10-day quarterly financing report, 10-day monthly maps, 25-day quarterly execution
  report, accounts by 30 April of the following year (autonomous funds and services), 15-day quarterly and
  semestral Plan reports, and retention of all transfers except those for personnel when late.
* art. 19 (tax / social-security status): when the check is due, the certificate or consent, retention of the debt
  capped at 25 % of the payment, and the proportional split between tax and social-security creditors.

## Modelling choices and readings
* Money in cents; 25 % is `Law.scaled p 25000`, exact in units of 10⁻⁵ cent (the text does not round).
* "até (euro) 37 500" and "não devem ultrapassar o limite" are inclusive; "exceda", "superior a" are strict.
* Art. 6 n.º 1 is limited by its own words to 2012 ("Em 2012"), so the exemption takes the year as input;
  n.º 2 carries no year.
* Art. 8 dates carry the years the text gives; n.º 2 "30 de novembro" is read as 2012 (the budget year of the act).
  n.º 6 "a partir de 31 de janeiro" makes 31 January itself excluded; "nunca para além de 31 de março" includes
  31 March.
* "nos N dias subsequentes ao final de cada mês / trimestre / semestre" = last day of the period + N calendar days.
* Art. 14 duration "inferior a seis meses" is read on dates: the end (exclusive) of the whole term, renewals
  included, falls before the same calendar day six months after the start.
* Art. 16 n.º 4 is read as restricting delegates who are not members of the Government (alíneas d) and e)); the
  scope of the competences of DLR 3/2012/A art. 20 is not modelled (only the delegation map of this article).
* Art. 18 n.º 7 and art. 19 n.º 4 cross-refer to DLR 3/2012/A art. 19 and Lei 110/2009 art. 198: kept as
  references, with no claim about their content.
* Judgment calls (reconhecida necessidade, imprevistas e inadiáveis, casos ponderosos, devidamente justificados,
  fundamentados) are Boolean inputs.

## Findings
None.

## Notes (not findings)
* Art. 14 n.º 2: a lease shorter than six months escapes the Council of Government whatever its annual value
  (`short_lease_any_value_skips_council`); this is the explicit exception, not a gap.
* Art. 16 n.º 4: a delegate under d) can authorize up to 50 000 euros in general but not furniture above 4 000
  (`furniture_reserve_inside_d_ceiling`); under e) the 2 500 ceiling already sits below 4 000, so n.º 4 binds
  only in a weighty case (`e_ceiling_below_furniture_threshold`).
* Art. 9 n.º 2 allows petty-cash funds to be returned to the cofres until 2013-03-31, while art. 8 n.º 6 closes the
  cofres to 2012 revenue from 2013-01-31 except by resolution; whether a reposição counts as revenue is not said
  (`petty_cash_window_after_cofres_cutoff`). The outer dates coincide.
* Art. 6 n.º 4: in private budgets, the band (37 500, 62 500] is subject to twelfths but anticipation needs only
  the regional secretary (`private_budget_secretary_band`).
-/

namespace Law.Acts.DRR_6_2012_A.P007

open Law

/-! ## Art. 6 — duodecimal regime -/

/-- A budget dotação and the facts art. 6 turns on. -/
structure Dotacao where
  year : Nat
  value : Cents
  fixedMonthlyOrCertainDate : Bool
  chapter50 : Bool
  doubleCabimentoOrRefund : Bool
  /-- n.º 2: reinforced, or an entry that must be applied without delay to its purpose. -/
  reinforcedForImmediateUse : Bool
  deriving Repr

/-- Source: DRR 6/2012/A [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Ceiling 37 500 euros (inclusive). -/
def art6SmallCeiling : Cents := 3750000

/-- Source: DRR 6/2012/A [corpo] art. 6 n.º 1 (vigor 1900-01-01). The four 2012 exemptions from twelfths. -/
def exemptN1 (d : Dotacao) : Bool :=
  d.year == 2012 &&
    (decide (d.value ≤ art6SmallCeiling) || d.fixedMonthlyOrCertainDate || d.chapter50 ||
      d.doubleCabimentoOrRefund)

/-- Source: DRR 6/2012/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). Exempt from twelfths (n.º 1 or n.º 2). -/
def exemptFromTwelfths (d : Dotacao) : Bool := exemptN1 d || d.reinforcedForImmediateUse

/-- Authorities named in this batch. -/
inductive Authority
  | vicePresident
  | directorBudgetTreasury
  | secretaryTutela
  | competentSecretary
  | council
  | member
  deriving DecidableEq, Repr

/-- Source: DRR 6/2012/A [corpo] art. 6 n.º 4 (vigor 1900-01-01). Private-budget threshold 62 500 euros. -/
def art6PrivateThreshold : Cents := 6250000

/-- Source: DRR 6/2012/A [corpo] art. 6 n.º 3 e n.º 4 (vigor 1900-01-01). Whether `a` may authorize the
anticipation of twelfths of a non-exempt dotação; `delegated` = the vice-president delegated to the director. -/
def mayAnticipate (privateBudget : Bool) (dotacao : Cents) (delegated : Bool) (a : Authority) : Bool :=
  if privateBudget then
    if dotacao > art6PrivateThreshold then a == .vicePresident else a == .secretaryTutela
  else a == .vicePresident || (delegated && a == .directorBudgetTreasury)

theorem n1_only_in_2012 (d : Dotacao) (h : d.year ≠ 2012) :
    exemptFromTwelfths d = d.reinforcedForImmediateUse := by
  simp [exemptFromTwelfths, exemptN1, h]

theorem private_budget_secretary_band (v : Cents) (h1 : art6SmallCeiling < v)
    (h2 : v ≤ art6PrivateThreshold) :
    exemptN1 ⟨2012, v, false, false, false, false⟩ = false ∧
      mayAnticipate true v false .secretaryTutela = true := by
  unfold art6SmallCeiling art6PrivateThreshold at *
  simp only [Cents] at *
  simp [exemptN1, mayAnticipate, art6SmallCeiling, art6PrivateThreshold]
  omega

/-! ## Art. 8 — deadlines -/

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 1 (vigor 1900-01-01). Funds requests / pay sheets for month `m`
of year `y` must be received by day 15 of the previous month. -/
def fundsRequestDeadline (y m : Nat) : Date :=
  if m = 1 then ⟨y - 1, 12, 15⟩ else ⟨y, m - 1, 15⟩

/-- Kinds of expense relevant to art. 8 n.º 3. -/
inductive ExpenseKind
  | travel
  | unforeseenUrgent
  | certainPermanent
  | multiyearLegallyAssumed
  | planProgramme
  | other
  deriving DecidableEq, Repr

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). Expenses excepted from the n.º 2 ban. -/
def art8Excepted : ExpenseKind → Bool
  | .other => false
  | _ => true

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 2 (vigor 1900-01-01). Last day for prior authorization (2012). -/
def priorAuthorizationDeadline : Date := ⟨2012, 11, 30⟩

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 2 e n.º 3 (vigor 1900-01-01). An acquisition charge may be
contracted: excepted kind, or processable within the n.º 4 deadlines and authorized by 30 November. -/
def mayContract (k : ExpenseKind) (processableInTime : Bool) (authorizedOn : Date) : Bool :=
  art8Excepted k || (processableInTime && decide (authorizedOn ≤ priorAuthorizationDeadline))

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 4 a) (vigor 1900-01-01). Entry deadline at the delegations:
2012-12-31, or 2013-01-08 for expenses that must by nature be continued or carried out until that date. -/
def entryDeadline (continuedByNature : Bool) : Date :=
  if continuedByNature then ⟨2013, 1, 8⟩ else ⟨2012, 12, 31⟩

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 4 b) (vigor 1900-01-01). All delegation operations by 2013-01-21. -/
def operationsDeadline : Date := ⟨2013, 1, 21⟩

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 4 b) (vigor 1900-01-01). Dispatch of payment authorizations on
`day`: by 2013-01-21, or up to 2013-01-25 for documents entered after 2012-12-31 or returned for rectification. -/
def mayDispatchPaymentAuth (day entered : Date) (returnedForRectification : Bool) : Bool :=
  decide (day ≤ operationsDeadline) ||
    ((decide (entered > (⟨2012, 12, 31⟩ : Date)) || returnedForRectification) &&
      decide (day ≤ (⟨2013, 1, 25⟩ : Date)))

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 4 c) (vigor 1900-01-01). Autonomous services pay via SAFIRA
only until 2013-01-18. -/
def safiraDeadline : Date := ⟨2013, 1, 18⟩

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 5 (vigor 1900-01-01). 2012 payments made after 2012-12-31 carry
the designation «Pagamento referente ao dia 31 de dezembro de 2012». -/
def needsDec31Designation (paidOn : Date) : Bool := decide (paidOn > (⟨2012, 12, 31⟩ : Date))

/-- Source: DRR 6/2012/A [corpo] art. 8 n.º 6 (vigor 1900-01-01). The cofres may record 2012 revenue or pay
2012 expenses on `day`: before 2013-01-31; or, in a justified case authorized by Government resolution, up to
2013-03-31. -/
def cofresMayOperate (day : Date) (exceptionalByResolution : Bool) : Bool :=
  decide (day < (⟨2013, 1, 31⟩ : Date)) ||
    (exceptionalByResolution && decide (day ≤ (⟨2013, 3, 31⟩ : Date)))

theorem late_dispatch_window :
    mayDispatchPaymentAuth ⟨2013, 1, 25⟩ ⟨2013, 1, 5⟩ false = true ∧
      mayDispatchPaymentAuth ⟨2013, 1, 25⟩ ⟨2012, 12, 20⟩ false = false ∧
      mayDispatchPaymentAuth ⟨2013, 1, 26⟩ ⟨2013, 1, 5⟩ true = false := by decide

/-- Every dispatch allowed by n.º 4 b) falls before the n.º 6 cofres cut-off. -/
theorem dispatch_before_cofres_cutoff (day e : Date) (r : Bool)
    (h : mayDispatchPaymentAuth day e r = true) : cofresMayOperate day false = true := by
  simp [mayDispatchPaymentAuth, cofresMayOperate, operationsDeadline] at *
  show day.key < 20130131
  rcases h with h | ⟨_, h⟩
  · exact Nat.lt_of_le_of_lt h (by decide)
  · exact Nat.lt_of_le_of_lt h (by decide)

theorem cofres_never_after_march (day : Date) (b : Bool) (h : cofresMayOperate day b = true) :
    day ≤ (⟨2013, 3, 31⟩ : Date) := by
  simp [cofresMayOperate] at h
  show day.key ≤ 20130331
  rcases h with h | ⟨_, h⟩
  · exact Nat.le_of_lt (Nat.lt_of_lt_of_le h (by decide))
  · exact h

/-! ## Art. 9 — petty-cash funds -/

/-- Source: DRR 6/2012/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Fund on the Vice-President's Cabinet budget:
recognized need, proposal of the secretary of tutela and dispatch of the vice-president. -/
def mayConstituteCabinetFund (recognizedNeed secretaryProposal vpDispatch : Bool) : Bool :=
  recognizedNeed && secretaryProposal && vpDispatch

/-- Source: DRR 6/2012/A [corpo] art. 9 n.º 3 (vigor 1900-01-01). Fund on a service's own budget: service
within art. 3 n.º 1 of the act, proposal of the secretary and dispatch of the vice-president. -/
def mayConstituteServiceFund (serviceInArt3N1 secretaryProposal vpDispatch : Bool) : Bool :=
  serviceInArt3N1 && secretaryProposal && vpDispatch

/-- Source: DRR 6/2012/A [corpo] art. 9 n.º 2 (vigor 1900-01-01). n.º 1 funds reconfirmed or returned by
2013-03-31. -/
def pettyCashDeadline : Date := ⟨2013, 3, 31⟩

theorem petty_cash_window_after_cofres_cutoff :
    decide ((⟨2013, 2, 15⟩ : Date) ≤ pettyCashDeadline) = true ∧
      cofresMayOperate ⟨2013, 2, 15⟩ false = false := by decide

/-! ## Art. 14 — leases -/

/-- Same calendar day `k` months later (day not clamped; used only as an order key). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Source: DRR 6/2012/A [corpo] art. 14 n.º 2 (vigor 1900-01-01). Duration incl. renewals under six months. -/
def shortLease (start endExcl : Date) : Bool := decide (endExcl < addMonths start 6)

/-- Source: DRR 6/2012/A [corpo] art. 14 n.º 1 (vigor 1900-01-01). Annual-value threshold 100 000 euros. -/
def leaseCouncilThreshold : Cents := 10000000

/-- Source: DRR 6/2012/A [corpo] art. 14 n.º 1 e n.º 2 (vigor 1900-01-01). Authority for a lease: competent
secretary if short; else Council (on vice-president's proposal) above 100 000 euros annual; else vice-president. -/
def leaseAuthority (annual : Cents) (start endExcl : Date) : Authority :=
  if shortLease start endExcl then .competentSecretary
  else if annual > leaseCouncilThreshold then .council
  else .vicePresident

/-- Source: DRR 6/2012/A [corpo] art. 14 n.º 3 (vigor 1900-01-01). Short leases need prior communication to
the vice-president. -/
def needsPriorCommunicationToVP (start endExcl : Date) : Bool := shortLease start endExcl

theorem short_lease_any_value_skips_council (annual : Cents) :
    leaseAuthority annual ⟨2012, 3, 1⟩ ⟨2012, 8, 31⟩ = .competentSecretary := by
  have hs : shortLease ⟨2012, 3, 1⟩ ⟨2012, 8, 31⟩ = true := by decide
  simp [leaseAuthority, hs]

theorem six_month_lease_not_short :
    leaseAuthority 10000001 ⟨2012, 3, 1⟩ ⟨2012, 9, 1⟩ = .council := by decide

/-! ## Art. 16 — delegation of competences -/

/-- The alíneas of art. 16 n.º 1. -/
inductive Alinea | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Delegators of art. 16 n.º 1. -/
inductive Delegator
  | council | president | secretary | member | directorOrAutonomousOrgan
  deriving DecidableEq, Repr

/-- Delegatees of art. 16 n.º 1. -/
inductive Delegatee
  | anyMember | otherMember | subsecretary
  /-- cabinet members, organs of autonomous services, directors, heads of delegations, others if justified -/
  | cabinetServiceOrDirector
  | subordinateHead
  deriving DecidableEq, Repr

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 1 (vigor 1900-01-01). Which alínea (if any) allows `f` to
delegate to `t`; for `cabinetServiceOrDirector` "outros" need functional justification. -/
def delegationAlinea (f : Delegator) (t : Delegatee) (functionallyJustified : Bool) : Option Alinea :=
  match f, t with
  | .council, .anyMember => some .a
  | .president, .otherMember => some .b
  | .secretary, .subsecretary => some .c
  | .member, .cabinetServiceOrDirector => if functionallyJustified then some .d else none
  | .directorOrAutonomousOrgan, .subordinateHead => some .e
  | _, _ => none

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 2 e n.º 3 (vigor 1900-01-01). Ceiling of a delegation: 50 000
euros under d), 2 500 under e), none for a)–c). -/
def delegationCeiling : Alinea → Option Cents
  | .d => some 5000000
  | .e => some 250000
  | _ => none

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 2 e n.º 3 (vigor 1900-01-01). The delegation stays within the
ceiling (inclusive), unless a weighty, duly justified case. -/
def withinDelegationCeiling (al : Alinea) (amount : Cents) (weightyCase : Bool) : Bool :=
  match delegationCeiling al with
  | none => true
  | some c => weightyCase || decide (amount ≤ c)

/-- Expense types relevant to art. 16 n.º 4. -/
inductive ExpenseType | furnitureOfficeIT | representation | other
  deriving DecidableEq, Repr

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 4 (vigor 1900-01-01). Furniture, office or IT equipment above
4 000 euros and every representation expense need the member of Government's authorization. -/
def reservedToMember (t : ExpenseType) (amount : Cents) : Bool :=
  match t with
  | .furnitureOfficeIT => decide (amount > 400000)
  | .representation => true
  | .other => false

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 2 a n.º 4 (vigor 1900-01-01). A delegate under alínea `al` may
authorize the expense; delegates under d) and e) are not members of Government (reading in the header). -/
def delegateMayAuthorize (al : Alinea) (t : ExpenseType) (amount : Cents) (weightyCase : Bool) : Bool :=
  withinDelegationCeiling al amount weightyCase &&
    !((al == .d || al == .e) && reservedToMember t amount)

/-- Source: DRR 6/2012/A [corpo] art. 16 n.º 5 (vigor 1900-01-01). A delegation stays valid (across economic
years) while delegator and delegate remain in office, unless the act provides otherwise. -/
def delegationValid (delegatorInOffice delegateInOffice actProvidesOtherwise : Bool) : Bool :=
  delegatorInOffice && delegateInOffice && !actProvidesOtherwise

theorem furniture_reserve_inside_d_ceiling :
    delegateMayAuthorize .d .other 5000000 false = true ∧
      delegateMayAuthorize .d .furnitureOfficeIT 400001 false = false := by decide

theorem e_ceiling_below_furniture_threshold (amount : Cents)
    (h : withinDelegationCeiling .e amount false = true) :
    reservedToMember .furnitureOfficeIT amount = false := by
  revert h
  simp [withinDelegationCeiling, delegationCeiling, reservedToMember]
  intro h1; exact Int.le_trans h1 (by decide)

/-! ## Art. 17 — multi-year charges -/

/-- Source: DRR 6/2012/A [corpo] art. 17 n.º 3 (vigor 1900-01-01). Extra / unforeseen works on a contract
whose initial contract had the n.º 1 dispatch, with cabimento in the budget in force at the addendum. -/
def extraWorksDispensed (extraOrUnforeseenWorks initialHadDispatch cabimento : Bool) : Bool :=
  extraOrUnforeseenWorks && initialHadDispatch && cabimento

/-- Source: DRR 6/2012/A [corpo] art. 17 n.º 1 e n.º 3 (vigor 1900-01-01). Prior vice-president dispatch is
needed for acts with charges in more than one year or in another year, unless from an approved multi-year
programme or dispensed under n.º 3. -/
def needsVPDispatch (multiYearOrOtherYear fromApprovedProgramme dispensed : Bool) : Bool :=
  multiYearOrOtherYear && !fromApprovedProgramme && !dispensed

/-- Source: DRR 6/2012/A [corpo] art. 17 n.º 2 (vigor 1900-01-01). Dispatch and contract both fix the maximum
charge for each economic year. -/
def annualCapsFixed (dispatchFixes contractFixes : Bool) : Bool := dispatchFixes && contractFixes

/-! ## Art. 18 — reporting -/

/-- Last day of month `m` of year `y`. -/
def lastDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 1 (vigor 1900-01-01). Quarterly financing operations report:
10 days after the quarter ends. -/
def financingReportDeadline (y q : Nat) : Date := (lastDay y (3 * q)).addDays 10

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 2 a) (vigor 1900-01-01). Monthly execution maps: 10 days after
the month. -/
def monthlyMapsDeadline (y m : Nat) : Date := (lastDay y m).addDays 10

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 2 b) (vigor 1900-01-01). Quarterly execution report: 25 days
after the quarter ends. -/
def quarterlyReportDeadline (y q : Nat) : Date := (lastDay y (3 * q)).addDays 25

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 4 (vigor 1900-01-01). Accounts of autonomous funds and services
for year `y`: by 30 April of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 6 a) (vigor 1900-01-01). Plan financial execution: 15 days after
the quarter ends. -/
def planFinancialDeadline (y q : Nat) : Date := (lastDay y (3 * q)).addDays 15

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 6 b) (vigor 1900-01-01). Plan material execution: 15 days after
semester `s` (1 or 2) ends. -/
def planMaterialDeadline (y s : Nat) : Date := (lastDay y (6 * s)).addDays 15

/-- Source: DRR 6/2012/A [corpo] art. 18 n.º 7 (vigor 1900-01-01). Missing a deadline retains every budget
transfer except those meant for personnel expenses. -/
def transferRetained (deadlineMissed forPersonnel : Bool) : Bool := deadlineMissed && !forPersonnel

theorem q4_deadlines_2012 :
    financingReportDeadline 2012 4 = ⟨2013, 1, 10⟩ ∧ planFinancialDeadline 2012 4 = ⟨2013, 1, 15⟩ ∧
      quarterlyReportDeadline 2012 4 = ⟨2013, 1, 25⟩ ∧ planMaterialDeadline 2012 2 = ⟨2013, 1, 15⟩ := by
  decide +kernel

theorem financing_before_report_2012 :
    ∀ q ∈ [1, 2, 3, 4], financingReportDeadline 2012 q < quarterlyReportDeadline 2012 q := by
  decide +kernel

theorem personnel_never_retained (b : Bool) : transferRetained b true = false := by
  simp [transferRetained]

/-! ## Art. 19 — tax and social-security status -/

/-- Source: DRR 6/2012/A [corpo] art. 19 n.º 1 (vigor 1900-01-01). The paying entity must check the status:
the procedure requires a certificate and its validity has lapsed. -/
def mustCheckStatus (certificateRequired validityLapsed : Bool) : Bool :=
  certificateRequired && validityLapsed

/-- Source: DRR 6/2012/A [corpo] art. 19 n.º 2 (vigor 1900-01-01). The certificate is demanded unless the
interested party consents to consultation. -/
def certificateDemanded (mustCheck consentsToConsultation : Bool) : Bool :=
  mustCheck && !consentsToConsultation

/-- Source: DRR 6/2012/A [corpo] art. 19 n.º 3 e n.º 5 (vigor 1900-01-01). Retention (units of 10⁻⁵ cent):
the debt (tax + social security), capped at 25 % of the payment; nothing if regularised. -/
def retention (payment taxDebt ssDebt : Cents) (regularised : Bool) : Int :=
  if regularised then 0 else min ((taxDebt + ssDebt) * 100000) (scaled payment 25000)

/-- Source: DRR 6/2012/A [corpo] art. 19 n.º 5 (vigor 1900-01-01). Split of the retained amount `r` into
`tax` and `ss` shares, in proportion to the two credits. -/
def proportionalSplit (r taxDebt ssDebt tax ss : Int) : Prop :=
  tax + ss = r ∧ tax * (taxDebt + ssDebt) = r * taxDebt

theorem retention_le_quarter (p t s : Cents) (b : Bool) (hp : 0 ≤ p) :
    retention p t s b ≤ scaled p 25000 := by
  unfold retention scaled
  simp only [Cents] at *
  split
  · omega
  · exact Int.min_le_right _ _

theorem retention_le_debt (p t s : Cents) :
    retention p t s false ≤ (t + s) * 100000 := by
  simp [retention]
  exact Int.min_le_left _ _

end Law.Acts.DRR_6_2012_A.P007
