import Law.Common

/-!
# Portaria 1266/2001 (Regulamento do Sistema de Indemnização aos Investidores), batch 007

## Articles formalized
* Art. 4 n.ºs 1, 5, 6 (voluntary top-up participation of EU branches; exclusion timeline; cover after exclusion).
* Art. 9 n.ºs 1 to 3 (deadlines and means of paying the contributions).
* Art. 10 a) to c) (events that trigger the Sistema; 21-day verification by the Banco de Portugal).
* Art. 13 n.ºs 1, 3 c) to g) (25 000 € ceiling per investor and entity; aggregation; collective operations; payee).
* Art. 14 n.ºs 1, 2 (three-month payment deadline, exceptional extension).
* Art. 17 n.ºs 1 d) to f), 2, 3 (fines that revert to the Sistema even if challenged; carry-over of balances).
* Art. 19 n.ºs 1, 4, 5, 6 (three-member board; substitute of the chair; three-year terms; holding over).
* Art. 20 j) (annual report and accounts by 31 March).
* Art. 24 n.ºs 2, 3, 5, 6 (meetings, quorum of two, majority with casting vote).
* Art. 27 n.ºs 1 to 3 (supervisory committee: monthly meetings, seven days' written notice, informal meetings).

## Modelling choices and readings
* Periods in days are counted as calendar days on `Date.toDays` (the text does not say whether working days apply).
  Periods in months use `addMonths`, keeping the day of month or the last day of the target month.
* Money in cents; 25 000 € = `2500000`. Claims are taken already valued and converted to euros (art. 13 n.º 3 a), b));
  that valuation is an input.
* Art. 4 n.º 1: "nível ou âmbito ... inferiores" is read as: home ceiling below the Portuguese ceiling of art. 13 n.º 1,
  or home scope narrower (a judgment input). Whether the entity actually applies is a further input ("podem").
* Art. 4 n.º 6: for instruments the three months are counted from the exclusion date; for funds the cover lasts until the
  financial settlement of the operation, with no outer limit in the text. The relevant event date (`eventDate`) is read as
  the triggering date of art. 10.
* Art. 10 a): "no prazo máximo de 21 dias" is read as a duty on the Banco de Portugal (`triggerDate`): a verification is a
  trigger even if late. `triggerStrict` is the literal-conditional reading in which a late verification is not a trigger;
  `late_verification_readings_differ` shows the exact case where they differ. Not claimed as a finding: art. 10 b) still
  triggers on publication of a revocation, and the reading turns on DL 222/99, not read here.
* Art. 13 n.º 3 d): the equal split uses integer (floor) division of cents; the text says nothing on rounding.
  Art. 13 n.º 3 f): a group without legal personality is treated as one investor with its own ceiling; its claims do not
  count towards each member's ceiling (`group_vs_shares` shows the payout difference against splitting under d)/e)).
  Art. 13 n.º 3 g): the text names the holder as payee only if identified/identifiable before the date of n.º 1; it does
  not say who is paid otherwise, so `payee` returns `none` in that case.
* Art. 14 n.º 2: "prorrogado até seis meses" is read as a total period of at most six months (reading A). Reading B (six
  further months, nine in all) is `maxPaymentMonthsB`; the DB text does not settle it. The extension requires exceptional
  circumstances and a request of the Sistema to the CMVM; the text does not say the CMVM must approve, so approval is not
  modelled.
* Art. 17 n.º 1 d) requires participation "à data da infracção"; f) only says "que sejam participantes", with no date:
  encoded literally (participation at the date of the fine's application is the input for f)).
* Art. 19 n.º 4: if no member is designated, the most senior replaces the chair, ties broken by age; if both dates tie
  the text leaves it open (`substitute` returns `none`; `substitute_none_iff`). Harmless; noted, not a finding.
* Art. 19 n.º 5: the condition "desde que se mantenham no conselho directivo da CMVM e no conselho de administração do
  Banco de Portugal, respectivamente" binds the chair and the Banco de Portugal member; the member appointed by the
  Minister has no such condition.
* Art. 24 n.º 6: majority of votes cast; on a tie, the chair (or substitute) decides. With exactly two members present
  every disagreement is a tie, so the chair's view prevails (`two_present_chair_prevails`). This is the design, not a defect.

## Findings
None.

## Left out
Art. 4 n.ºs 2, 3, 4, 7 (subjection to the rules, agreements with the home system, notification of the home supervisor,
publicity: no decidable condition beyond what is modelled in n.º 5); art. 13 n.ºs 2, 3 a), b), 4 (valuation methods);
art. 14 n.ºs 3 to 6 (right survives the deadline, payment in euros, mandate, cost-sharing agreement); art. 17 n.º 1
a) to c), g) (list of other revenues); art. 19 n.ºs 2, 3, 7 (who appoints); art. 20 other than j) (competences);
art. 24 n.ºs 1, 4, 7; art. 27 n.º 4.
-/

namespace Law.Acts.Portaria_1266_2001.P007

open Law

/-! ### Calendar helper -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Art. 13 — ceiling and aggregation -/

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Ceiling of the reimbursement per investor: 25 000 €. -/
def ceiling : Cents := 2500000

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Reimbursement of a (valued) aggregate credit, up to the ceiling. -/
def reimbursement (credit : Cents) : Cents := max 0 (min credit ceiling)

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 3 d) (vigor 1900-01-01). Share of a collective operation: the agreed share if any provision says so, otherwise equal parts (floor). -/
def collectiveShare (total : Cents) (investors : Nat) (agreed : Option Cents) : Cents :=
  match agreed with
  | some s => s
  | none => if investors = 0 then 0 else total / (investors : Int)

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 3 c) (vigor 1900-01-01). Aggregate credit of one investor on one entity: all accounts, currencies and EU locations, plus (n.º 3 e)) its shares in collective operations. Group claims under f) are not included. -/
def aggregateCredit (accounts : List Cents) (collectiveShares : List Cents) : Cents :=
  accounts.foldl (· + ·) 0 + collectiveShares.foldl (· + ·) 0

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 3 c) (vigor 1900-01-01). Reimbursement of one investor on one entity. -/
def investorReimbursement (accounts collectiveShares : List Cents) : Cents :=
  reimbursement (aggregateCredit accounts collectiveShares)

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 3 f) (vigor 1900-01-01). Claims of a partnership/association without legal personality: aggregated and reimbursed as for one investor, separately from the members' own ceilings. -/
def groupReimbursement (groupClaims : List Cents) : Cents :=
  reimbursement (groupClaims.foldl (· + ·) 0)

/-- Source: Portaria 1266/2001 [corpo] art. 13 n.º 3 g) (vigor 1900-01-01). Payee when the investor is not the holder: the holder, if identified or identifiable before the date of n.º 1; otherwise the text gives no answer (`none`). -/
def payee {P : Type} (investor : P) (holder : Option P) (holderIdentifiedBefore : Bool) : Option P :=
  match holder with
  | none => some investor
  | some h => if holderIdentifiedBefore then some h else none

theorem reimbursement_le_ceiling (c : Cents) : reimbursement c ≤ ceiling := by
  unfold reimbursement ceiling Cents at *; omega

theorem reimbursement_nonneg (c : Cents) : 0 ≤ reimbursement c := by
  unfold reimbursement Cents at *; omega

theorem reimbursement_mono (a b : Cents) (h : a ≤ b) : reimbursement a ≤ reimbursement b := by
  unfold reimbursement Cents at *; omega

/-- Splitting a credit over two accounts never raises the payout: the ceiling applies to the sum (n.º 3 c)). -/
theorem split_accounts_no_gain (a b : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    investorReimbursement [a, b] [] ≤ reimbursement a + reimbursement b ∧
    investorReimbursement [a, b] [] ≤ ceiling := by
  simp only [investorReimbursement, aggregateCredit, List.foldl, reimbursement, ceiling]
  unfold Cents at *
  omega

/-- A 60 000 € collective claim of three members: under f) (group without legal personality) it is paid as one
investor (25 000 €); split in equal shares under d)/e) each member gets 20 000 € (60 000 € in all). -/
theorem group_vs_shares :
    groupReimbursement [6000000] = 2500000 ∧
    3 * investorReimbursement [] [collectiveShare 6000000 3 none] = 6000000 := by
  decide

/-! ### Art. 4 — voluntary participation of EU branches -/

/-- Source: Portaria 1266/2001 [corpo] art. 4 n.º 1 (vigor 1900-01-01). An entity may join the Sistema as a top-up: investment firm or credit institution authorised for investment operations, seated in another Member State, for its Portuguese branches' operations, when the home cover is lower in level (ceiling below art. 13 n.º 1) or narrower in scope. -/
def mayJoinAsTopUp (investmentFirmOrAuthorisedCI seatInOtherMemberState branchOperationsInPortugal : Bool)
    (homeCeiling : Cents) (homeScopeNarrower : Bool) : Bool :=
  investmentFirmOrAuthorisedCI && seatInOtherMemberState && branchOperationsInPortugal &&
    (decide (homeCeiling < ceiling) || homeScopeNarrower)

/-- Source: Portaria 1266/2001 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The Sistema may give notice of intended exclusion only after one month from notifying the home supervisor, if non-compliance persists and that supervisor consents. -/
def mayNoticeExclusion (supervisorNotified noticeDate : Date) (stillNonCompliant homeSupervisorConsents : Bool) : Bool :=
  stillNonCompliant && homeSupervisorConsents && decide (addMonths supervisorNotified 1 ≤ noticeDate)

/-- Source: Portaria 1266/2001 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Earliest date the exclusion may take effect: 12 months' prior notice. -/
def earliestExclusion (noticeDate : Date) : Date := addMonths noticeDate 12

/-- Source: Portaria 1266/2001 [corpo] art. 4 n.º 6 (vigor 1900-01-01). What kind of claim. -/
inductive AssetKind | funds | instruments
  deriving DecidableEq, Repr

/-- Source: Portaria 1266/2001 [corpo] art. 4 n.º 6 (vigor 1900-01-01). After exclusion, claims from branch operations made before the exclusion stay covered: funds until the operation's financial settlement; instruments for at most three months from the exclusion. -/
def coveredAfterExclusion (kind : AssetKind) (operationDate exclusion eventDate settlement : Date) : Bool :=
  decide (operationDate < exclusion) &&
    match kind with
    | .funds => decide (eventDate ≤ settlement)
    | .instruments => decide (eventDate ≤ addMonths exclusion 3)

/-- Example: supervisor notified 2024-01-31; notice possible from 2024-02-29; exclusion from 2025-02-28 at the earliest. -/
example : mayNoticeExclusion ⟨2024, 1, 31⟩ ⟨2024, 2, 29⟩ true true = true ∧
    mayNoticeExclusion ⟨2024, 1, 31⟩ ⟨2024, 2, 28⟩ true true = false ∧
    earliestExclusion ⟨2024, 2, 29⟩ = ⟨2025, 2, 28⟩ := by decide

/-- Operations made on or after the exclusion date are never covered, whatever the kind. -/
theorem not_covered_after (k : AssetKind) (o x e s : Date) (h : ¬ o < x) :
    coveredAfterExclusion k o x e s = false := by
  simp [coveredAfterExclusion, h]

/-! ### Art. 9 — paying the contributions -/

/-- Source: Portaria 1266/2001 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Contribution under art. 7 n.º 3 paid on time: within 20 days of sending the notification of art. 7 n.º 5. -/
def contributionOnTime (notificationSent paid : Date) : Bool :=
  decide (paid.toDays ≤ notificationSent.toDays + 20)

/-- Source: Portaria 1266/2001 [corpo] art. 9 n.º 2 (vigor 1900-01-01). A deadline fixed by the Sistema for loan-repayment contributions (art. 8 n.º 3) is valid only if not shorter than 20 days. -/
def validLoanDeadline (days : Nat) : Bool := decide (20 ≤ days)

/-- Source: Portaria 1266/2001 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Loan-repayment contribution paid on time under a valid fixed deadline. -/
def loanContributionOnTime (notificationSent paid : Date) (days : Nat) : Bool :=
  validLoanDeadline days && decide (paid.toDays ≤ notificationSent.toDays + days)

/-- Source: Portaria 1266/2001 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Permitted means of payment: credit to a Sistema account at the Banco de Portugal or at a credit institution designated by the Sistema. -/
def validPaymentAccount (atBancoDePortugal atDesignatedInstitution : Bool) : Bool :=
  atBancoDePortugal || atDesignatedInstitution

/-- Whatever valid deadline the Sistema fixes under n.º 2, a payment on time under n.º 1's 20 days is on time under it. -/
theorem n1_payment_meets_any_n2 (s p : Date) (d : Nat) (hv : validLoanDeadline d = true)
    (h : contributionOnTime s p = true) : loanContributionOnTime s p d = true := by
  simp [validLoanDeadline, contributionOnTime, loanContributionOnTime] at *
  omega

/-! ### Art. 10 — triggering -/

/-- Source: Portaria 1266/2001 [corpo] art. 10 (vigor 1900-01-01). Facts relevant to triggering the Sistema. -/
structure TriggerFacts where
  /-- a): unable to meet investor claims for reasons directly related to its financial situation. -/
  unableForFinancialReasons : Bool
  /-- Date the Banco de Portugal first became certain of the occurrence. -/
  firstCertified : Date
  /-- Date of the Banco de Portugal's verification (after hearing the CMVM), if any. -/
  verification : Option Date
  /-- b): date the Banco de Portugal made public the revocation of the authorisation, if any. -/
  revocationPublished : Option Date
  /-- c): claims from operations in Portugal of a branch of an entity seated in another Member State. -/
  euBranchClaims : Bool
  /-- c): date of receipt of the home supervisor's declaration that investors' rights are suspended, if any. -/
  suspensionDeclaration : Option Date

/-- Source: Portaria 1266/2001 [corpo] art. 10 a) (vigor 1900-01-01). The verification is due within 21 days of the first certification. -/
def verificationTimely (f : TriggerFacts) : Bool :=
  match f.verification with
  | some v => decide (v.toDays ≤ f.firstCertified.toDays + 21)
  | none => false

/-- Source: Portaria 1266/2001 [corpo] art. 10 (vigor 1900-01-01). Triggering date (reading: the 21 days are a duty, not a condition): a) verification; b) publication of revocation if earlier than the verification; c) receipt of the home supervisor's declaration for EU branches. -/
def triggerDate (f : TriggerFacts) : Option Date :=
  let a : Option Date := if f.unableForFinancialReasons then f.verification else none
  let b : Option Date :=
    match f.revocationPublished, f.verification with
    | some p, some v => if p < v then some p else none
    | some p, none => some p
    | none, _ => none
  let c : Option Date := if f.euBranchClaims then f.suspensionDeclaration else none
  match b with
  | some p => some p
  | none => match a with
    | some v => some v
    | none => c

/-- Source: Portaria 1266/2001 [corpo] art. 10 a) (vigor 1900-01-01). Alternative literal reading: a verification later than 21 days is not a trigger under a). -/
def triggerStrict (f : TriggerFacts) : Option Date :=
  triggerDate { f with verification := if verificationTimely f then f.verification else none }

/-- The two readings differ exactly in the case of a late verification with no earlier publication of revocation
(and no branch declaration). -/
theorem late_verification_readings_differ :
    let f : TriggerFacts := ⟨true, ⟨2024, 1, 1⟩, some ⟨2024, 3, 1⟩, none, false, none⟩
    triggerDate f = some ⟨2024, 3, 1⟩ ∧ triggerStrict f = none := by
  decide

/-- With a timely verification the readings agree. -/
theorem readings_agree_if_timely (f : TriggerFacts) (h : verificationTimely f = true) :
    triggerStrict f = triggerDate f := by
  simp [triggerStrict, h]

/-! ### Art. 14 — payment deadline -/

/-- Source: Portaria 1266/2001 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Normal deadline: three months from verification of admissibility and global amount of the claims. -/
def basePaymentMonths : Nat := 3

/-- Source: Portaria 1266/2001 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Maximum period on extension, reading A: six months in all. -/
def maxPaymentMonthsA : Nat := 6

/-- Source: Portaria 1266/2001 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Maximum period on extension, reading B: six further months. -/
def maxPaymentMonthsB : Nat := basePaymentMonths + 6

/-- Source: Portaria 1266/2001 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Months allowed for payment: three, or up to `extendedTo` (capped at six, reading A) in exceptional cases on the Sistema's request to the CMVM. -/
def paymentMonths (exceptional requestedToCMVM : Bool) (extendedTo : Nat) : Nat :=
  if exceptional && requestedToCMVM then max basePaymentMonths (min extendedTo maxPaymentMonthsA)
  else basePaymentMonths

/-- Source: Portaria 1266/2001 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Payment deadline date. -/
def paymentDeadline (admissibilityVerified : Date) (exceptional requestedToCMVM : Bool) (extendedTo : Nat) : Date :=
  addMonths admissibilityVerified (paymentMonths exceptional requestedToCMVM extendedTo)

theorem paymentMonths_bounds (e r : Bool) (n : Nat) :
    3 ≤ paymentMonths e r n ∧ paymentMonths e r n ≤ 6 := by
  unfold paymentMonths basePaymentMonths maxPaymentMonthsA
  split <;> omega

example : paymentDeadline ⟨2024, 8, 31⟩ false false 0 = ⟨2024, 11, 30⟩ := by decide

/-! ### Art. 17 — revenue -/

/-- Source: Portaria 1266/2001 [corpo] art. 17 n.º 1 d) (vigor 1900-01-01). Fine-type revenue items of n.º 1 d) to f). -/
inductive Fine
  /-- d) fine imposed by the Banco de Portugal under the RGICSF on an investment firm. -/
  | bdpOnInvestmentFirm (participantAtInfraction : Bool)
  /-- e) fine under the CVM on a participant for breach of its obligations in the Sistema. -/
  | cvmSystemObligations
  /-- f) fine under the CVM on an entity authorised for securities intermediation. -/
  | cvmIntermediary (isParticipant : Bool)
  deriving DecidableEq, Repr

/-- Source: Portaria 1266/2001 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Whether the proceeds revert to the Sistema; n.º 2: even if the fine is challenged in court (the `challenged` flag is irrelevant). -/
def revertsToSystem (f : Fine) (_challenged : Bool) : Bool :=
  match f with
  | .bdpOnInvestmentFirm p => p
  | .cvmSystemObligations => true
  | .cvmIntermediary p => p

/-- Source: Portaria 1266/2001 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Year-end balance always carried over to the next year. -/
def openingBalance (previousClosingBalance : Cents) : Cents := previousClosingBalance

theorem challenge_irrelevant (f : Fine) : revertsToSystem f true = revertsToSystem f false := by
  cases f <;> rfl

/-! ### Art. 19 — board -/

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Board size: chair and two members. -/
def boardSize : Nat := 3

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 4 (vigor 1900-01-01). A non-chair member, for the substitution rule. -/
structure Member where
  joined : Date
  born : Date

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Substitute of the chair (index 0 or 1 of the two members): the one designated, else the most senior, else the eldest; `none` if both dates tie. -/
def substitute (designated : Option Bool) (m0 m1 : Member) : Option Bool :=
  match designated with
  | some i => some i
  | none =>
    if m0.joined < m1.joined then some false
    else if m1.joined < m0.joined then some true
    else if m0.born < m1.born then some false
    else if m1.born < m0.born then some true
    else none

theorem substitute_none_iff (m0 m1 : Member) :
    substitute none m0 m1 = none ↔ m0.joined.key = m1.joined.key ∧ m0.born.key = m1.born.key := by
  show (if m0.joined.key < m1.joined.key then some false
    else if m1.joined.key < m0.joined.key then some true
    else if m0.born.key < m1.born.key then some false
    else if m1.born.key < m0.born.key then some true
    else none) = none ↔ _
  by_cases a : m0.joined.key < m1.joined.key <;> simp only [a, if_true, if_false]
  · simp; omega
  by_cases b : m1.joined.key < m0.joined.key <;> simp only [b, if_true, if_false]
  · simp; omega
  by_cases c : m0.born.key < m1.born.key <;> simp only [c, if_true, if_false]
  · simp; omega
  by_cases d : m1.born.key < m0.born.key <;> simp only [d, if_true, if_false]
  · simp; omega
  simp; omega

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Which seat a member holds. -/
inductive Seat | chairCMVM | memberBdP | memberMinister
  deriving DecidableEq, Repr

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 5 (vigor 1900-01-01). End of a three-year term (renewable). -/
def termEnd (start : Date) : Date := addMonths start 36

/-- Source: Portaria 1266/2001 [corpo] art. 19 n.º 6 (vigor 1900-01-01). In office on `today`: within the term while (for the CMVM chair and the BdP member) still on the respective board; after the term, until the successor takes office. -/
def inOffice (seat : Seat) (start today : Date) (stillOnHomeBoard successorTookOffice : Bool) : Bool :=
  let homeOk := match seat with
    | .memberMinister => true
    | _ => stillOnHomeBoard
  homeOk && (decide (today < termEnd start) || !successorTookOffice)

/-- The Minister's appointee does not lose office by leaving any board; the others do. -/
example : inOffice .memberMinister ⟨2024, 1, 1⟩ ⟨2025, 1, 1⟩ false false = true ∧
    inOffice .memberBdP ⟨2024, 1, 1⟩ ⟨2025, 1, 1⟩ false false = false := by decide

/-! ### Art. 20 j) — annual report -/

/-- Source: Portaria 1266/2001 [corpo] art. 20 j) (vigor 1900-01-01). Annual report and accounts submitted to the Minister by 31 March of the year `y`. -/
def reportOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ ⟨y, 3, 31⟩)

/-! ### Art. 24 — board meetings and voting -/

/-- Source: Portaria 1266/2001 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Ordinary meetings at least monthly (or more often if so resolved). -/
def ordinaryFrequencyOk (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- Source: Portaria 1266/2001 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Extraordinary meetings are convened by the chair, on own initiative or on request of any other member. -/
def mayConveneExtraordinary (byChair ownInitiative requestedByMember : Bool) : Bool :=
  byChair && (ownInitiative || requestedByMember)

/-- Source: Portaria 1266/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01). Quorum: two of the three members present. -/
def quorum (present : Nat) : Bool := decide (2 ≤ present ∧ present ≤ boardSize)

/-- Source: Portaria 1266/2001 [corpo] art. 24 n.º 6 (vigor 1900-01-01). Resolution adopted: quorum, and majority of votes, the chair (or substitute) having a casting vote on a tie. -/
def adopted (present yes no : Nat) (chairVotesYes : Bool) : Bool :=
  quorum present && decide (yes + no ≤ present) &&
    (decide (no < yes) || (decide (yes = no) && chairVotesYes))

/-- With two members present and both voting, the chair's (or substitute's) vote always decides. -/
theorem two_present_chair_prevails (yes no : Nat) (c : Bool) (h : yes + no = 2) (h1 : 1 ≤ yes) (h2 : 1 ≤ no) :
    adopted 2 yes no c = c := by
  have : yes = 1 ∧ no = 1 := by omega
  obtain ⟨rfl, rfl⟩ := this
  cases c <;> decide

/-- No quorum, no resolution. -/
theorem no_quorum_no_resolution (y n : Nat) (c : Bool) : adopted 1 y n c = false := by
  simp [adopted, quorum]

/-! ### Art. 27 — supervisory committee -/

/-- Source: Portaria 1266/2001 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Ordinary meetings at least once a month. -/
def supervisoryFrequencyOk (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- Source: Portaria 1266/2001 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Who may cause an extraordinary meeting (always convened by the committee's chair). -/
inductive Initiative | committeeChair | committeeMember | boardChair | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1266/2001 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Extraordinary meeting validly initiated. -/
def validInitiative : Initiative → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 1266/2001 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Meeting validly held: ordinary meeting on a pre-fixed date (no notice), or written notice with agenda at least seven days before, or (n.º 3) all members present and agreeing to deliberate. -/
def validlyConvened (prefixedOrdinary written withAgenda allPresentAndAgree : Bool) (sent meeting : Date) : Bool :=
  prefixedOrdinary || allPresentAndAgree ||
    (written && withAgenda && decide (sent.toDays + 7 ≤ meeting.toDays))

example : validlyConvened false true true false ⟨2024, 3, 1⟩ ⟨2024, 3, 8⟩ = true ∧
    validlyConvened false true true false ⟨2024, 3, 2⟩ ⟨2024, 3, 8⟩ = false := by decide

end Law.Acts.Portaria_1266_2001.P007
