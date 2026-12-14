import Law.Common

/-!
# Decreto-Lei 119/83 (Estatuto das IPSS, anexo), batch 001

## Articles formalized
art. 14-A (accounts: publication deadline, programme and dismissal chain), 16 (majority, casting vote, secret ballot,
minutes), 17 (convening, quorum, vacancies, void vote of interested member), 18 (remuneration of administrators),
21 and 64-B (eligibility), 21-C (mandate, possession, limit on consecutive presidencies), 23 (works, sale and lease of
property), 35 (grounds for judicial dismissal), 35-B and 64 (provisional management commission), 56 (voting rights),
58 (competence of the general assembly), 59-A (ordinary sessions), 59-B (extraordinary sessions), 60 (convening),
61 (functioning), 62 (deliberations), 64-C (representatives' mandate), 66 and 67 (extinction), 89 (unions).

## Modelling choices and readings
* Dates fixed by the calendar use `Law.Date`; periods counted from an event ("30 dias") use `Day := Nat` (a day number),
  so that arithmetic is exact. "Com pelo menos 15 dias de antecedência" is read as `convocation + 15 <= meeting`.
* Art. 16 n.º 1: "maioria de votos dos titulares presentes" is read as more votes for than against (abstentions count
  for neither); on a tie the president's side wins (his vote is already counted inside the tally).
* Art. 18 n.º 2: "não podendo exceder 4 IAS ou, no caso das fundações de solidariedade social, pôr em causa [o limite
  de despesas próprias]" is read as an alternative: for foundations the 4 IAS cap is replaced by the own-expenses limit.
  The IAS is a parameter. The ratios are milli-percent (`Law.Rate`). "Maiores" (art. 21) is the input `isAdult`.
* Art. 62 n.º 3: "dois terços dos votos expressos" counts only votes for and against. With no vote expressed, the
  literal condition `3*0 >= 2*0` holds; see `qualified_without_votes`.
* Art. 66 n.º 2 d) "durante o período de 1 ano" is read as at least 12 months below the minimum of art. 53 (a parameter).
* Art. 17 n.º 5: the text voids the vote on a matter that directly concerns and interests the member, or his
  spouse, partner, ascendants, descendants, or any relative or in-law in the straight line or up to 2nd collateral degree.
* Art. 35 n.º 2 e) cites "n.os 4 e 5 do artigo 14.º-A" for the programme, but the programme is in n.os 5 and 6 of that
  article (n.º 4 only communicates results). Treated as a misnumbering; `ministerMayRequest` follows art. 14-A n.º 5 and 6.

## Findings
None.

## Left out
Art. 14-A n.º 4 (communication) and n.º 7 (which member of the Government exercises the powers: competence); art. 35
n.º 4 (procedural norm); art. 18 n.º 3's audit is an input. The art. 53 minimum and art. 22 are outside the batch.
-/

namespace Law.Acts.DL_119_1983.P001

open Law

/-- A day number (days since some fixed origin), for periods counted from an event. -/
abbrev Day := Nat

/-! ## Art. 14-A: accounts -/

/-- Source: DL 119/1983 [anexo] art. 14-A n.º 2 (vigor 2014-11-15). Accounts of year `y` must be published on the institution's website by 31 May of year `y+1`. -/
def accountsPublicationDeadline (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 119/1983 [anexo] art. 14-A n.º 2 (vigor 2014-11-15). The accounts for year `y` were published in time iff the publication date is not after 31 May of `y+1`. -/
def accountsPublishedInTime (y : Nat) (published : Date) : Prop :=
  published ≤ accountsPublicationDeadline y

/-- Source: DL 119/1983 [anexo] art. 14-A n.º 5 (vigor 2014-11-15). If the accounts were not presented in time (n.º 3), the competent body may order the administration to present a programme to restore legality and financial balance. -/
def mayOrderProgramme (accountsPresentedInTime : Bool) : Bool := !accountsPresentedInTime

/-- Source: DL 119/1983 [anexo] art. 14-A n.º 6 (vigor 2014-11-15). If the programme ordered under n.º 5 was not presented or not approved, the competent body may ask the court to dismiss the administration (arts. 35 and 35-A). -/
def mayRequestDismissalAfterProgramme (programmeOrdered programmePresented programmeApproved : Bool) : Bool :=
  programmeOrdered && (!programmePresented || !programmeApproved)

/-! ## Art. 16: functioning of the organs -/

/-- Source: DL 119/1983 [anexo] art. 16 n.º 1 (vigor 1900-01-01). A resolution passes when votes for exceed votes against; on a tie the president's casting vote decides (default rule, statutes or law may differ). -/
def resolutionPasses (votesFor votesAgainst : Nat) (presidentSideFor : Bool) : Bool :=
  if votesFor > votesAgainst then true
  else if votesFor = votesAgainst then presidentSideFor
  else false

/-- Source: DL 119/1983 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Votes on elections of organs or matters personal to members must be by secret ballot, and so must any further case the statutes provide. -/
def secretBallotRequired (isElection isPersonalMatter statutesRequire : Bool) : Bool :=
  isElection || isPersonalMatter || statutesRequire

/-- Source: DL 119/1983 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Minutes are valid only if signed by all members present or, for the general assembly, by the members of its board (mesa). Members are identified by number. -/
def minutesValid (isGeneralAssembly : Bool) (present mesa signers : List Nat) : Prop :=
  ∀ m, m ∈ (if isGeneralAssembly then mesa else present) → m ∈ signers

/-! ## Art. 17: administration and supervisory organs -/

/-- Source: DL 119/1983 [anexo] art. 17 n.º 1 (vigor 2014-11-15). An organ is convened by its president on his own initiative or at the request of a majority of its members. -/
def requestObligesConvening (members requesters : Nat) : Bool := 2 * requesters > members

/-- Source: DL 119/1983 [anexo] art. 17 n.º 2 (vigor 2014-11-15). The organ may deliberate only with a majority of its members present. -/
def hasQuorum (members present : Nat) : Bool := 2 * present > members

/-- Source: DL 119/1983 [anexo] art. 17 n.º 3 (vigor 2014-11-15). When a majority of seats are vacant, they must be filled within one month. -/
def vacancyFillingRequired (members vacant : Nat) : Bool := 2 * vacant > members

/-- Date one month later, clamped to the length of the target month. -/
def addOneMonth (t : Date) : Date :=
  let (y, m) := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 119/1983 [anexo] art. 17 n.º 3 (vigor 2014-11-15). Last day to fill the vacancies: one month after they occurred. -/
def vacancyFillingDeadline (vacancyDate : Date) : Date := addOneMonth vacancyDate

/-- Source: DL 119/1983 [anexo] art. 17 n.º 4 (vigor 2014-11-15). A replacement only completes the mandate: it ends when the replaced member's mandate would have ended. -/
def replacementMandateEnd (originalEnd : Date) : Date := originalEnd

/-- Relationship of a person interested in a matter to the voting member (art. 17 n.º 5). -/
inductive Relation where
  | member
  | spouse
  | partner
  | ascendant
  | descendant
  | straightLineKin
  | straightLineInLaw
  | collateralKin (degree : Nat)
  | collateralInLaw (degree : Nat)
  deriving DecidableEq, Repr

/-- The persons covered by art. 17 n.º 5. -/
def Relation.covered : Relation → Bool
  | .collateralKin d | .collateralInLaw d => decide (d ≤ 2)
  | _ => true

/-- Source: DL 119/1983 [anexo] art. 17 n.º 5 (vigor 2014-11-15). A member's vote is void on a matter that directly concerns him and in which he, or a person covered by the article, is interested. -/
def voteVoid (matterDirectlyConcernsMember : Bool) (interested : Relation) : Bool :=
  matterDirectlyConcernsMember && interested.covered

/-! ## Art. 18: remuneration of administrators -/

/-- The organs of an institution relevant to art. 18. -/
inductive Organ where
  | administration
  | supervision
  | assemblyBoard
  deriving DecidableEq, Repr

/-- Source: DL 119/1983 [anexo] art. 18 n.º 3 (vigor 2014-11-15). Ratios (milli-percent) over the last three years that, after an audit ordered by the minister, bar remuneration. -/
structure Ratios where
  solvency : Rate
  indebtedness : Rate
  financialAutonomy : Rate
  netProfitabilityNegativeThreeYears : Bool

/-- Source: DL 119/1983 [anexo] art. 18 n.º 3 (vigor 2014-11-15). Number of the four ratio conditions a) to d) that hold: solvency under 50 %, overall indebtedness over 150 %, autonomy under 25 %, negative profitability. -/
def ratioConditionsMet (r : Ratios) : Nat :=
  (if r.solvency < 50000 then 1 else 0) + (if r.indebtedness > 150000 then 1 else 0)
    + (if r.financialAutonomy < 25000 then 1 else 0) + (if r.netProfitabilityNegativeThreeYears then 1 else 0)

/-- Source: DL 119/1983 [anexo] art. 18 n.º 3 (vigor 2014-11-15). No remuneration when an audit ordered by the minister shows at least two of the four ratio conditions. -/
def remunerationBarredByAudit (auditOrdered : Bool) (r : Ratios) : Bool :=
  auditOrdered && decide (2 ≤ ratioConditionsMet r)

/-- Source: DL 119/1983 [anexo] art. 18 n.º 1 (vigor 2014-11-15). Holding office is unpaid, but expenses incurred because of it may be reimbursed. -/
def expensesMayBePaid (derivedFromOffice : Bool) : Bool := derivedFromOffice

/-- Source: DL 119/1983 [anexo] art. 18 n.º 2 (vigor 2014-11-15). Only members of the administration may be paid, when volume or complexity requires prolonged presence, the statutes allow it, the amount does not exceed 4 times the IAS (for solidarity foundations: the own-expenses limit is not breached instead), and n.º 3 does not bar it. -/
def remunerationAllowed (organ : Organ) (prolongedPresenceNeeded statutesAllow isFoundation : Bool)
    (amount ias : Cents) (foundationLimitBreached : Bool) (auditOrdered : Bool) (r : Ratios) : Bool :=
  decide (organ = Organ.administration) && prolongedPresenceNeeded && statutesAllow
    && (if isFoundation then !foundationLimitBreached else decide (amount ≤ 4 * ias))
    && !remunerationBarredByAudit auditOrdered r

/-! ## Arts. 21 and 64-B: eligibility -/

/-- Source: DL 119/1983 [anexo] art. 21 n.º 1 (vigor 2014-11-15). Eligible for the social organs: members in full enjoyment of associative rights, of age, with at least one year of membership (or the longer period the statutes require). -/
def eligible (fullRights isAdult : Bool) (yearsAsMember statutesMinYears : Nat) : Bool :=
  fullRights && isAdult && decide (max 1 statutesMinYears ≤ yearsAsMember)

/-- Source: DL 119/1983 [anexo] art. 21 n.º 2 (vigor 2014-11-15). An election of an ineligible candidate is null. -/
def electionNull (fullRights isAdult : Bool) (yearsAsMember statutesMinYears : Nat) : Bool :=
  !eligible fullRights isAdult yearsAsMember statutesMinYears

/-- Source: DL 119/1983 [anexo] art. 64-B n.º 1 (vigor 2014-11-15). Eligible for the assembly of representatives: effective members who meet the three conditions of art. 21 n.º 1. -/
def eligibleRepresentative (isEffectiveMember fullRights isAdult : Bool) (yearsAsMember statutesMinYears : Nat) : Bool :=
  isEffectiveMember && eligible fullRights isAdult yearsAsMember statutesMinYears

/-- Source: DL 119/1983 [anexo] art. 64-B n.º 2 (vigor 2014-11-15). The election of an ineligible representative is null. -/
def representativeElectionNull (isEffectiveMember fullRights isAdult : Bool) (yearsAsMember statutesMinYears : Nat) : Bool :=
  !eligibleRepresentative isEffectiveMember fullRights isAdult yearsAsMember statutesMinYears

/-! ## Art. 21-C: mandate -/

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 1 (vigor 2026-07-12). A mandate lasts four years. -/
def mandateYears : Nat := 4

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 2 (vigor 2026-07-12). Office holders stay in office until their successors take possession. -/
def stillInOffice (mandateExpired successorTookPossession : Bool) : Bool :=
  !mandateExpired || !successorTookPossession

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 4 (vigor 2026-07-12). Possession must be given by the outgoing assembly president by the 30th day after the election. -/
def possessionDeadline (election : Day) : Day := election + 30

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 3 and n.º 5 (vigor 2026-07-12). Exercise of the mandate begins on possession; if the outgoing president has not given possession by the 30th day after the election, those elected by the general assembly take office without possession, unless the election resolution is suspended by an injunction. -/
def mayExercise (electionDay today : Day) (tookPossession electedByGeneralAssembly electionSuspended : Bool) : Bool :=
  tookPossession || (electedByGeneralAssembly && !electionSuspended && decide (possessionDeadline electionDay < today))

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 6 and n.º 7 and n.º 8 (vigor 2026-07-12). The president may be elected for three consecutive mandates, and exceptionally up to two more if replacement is impossible for one of the four listed reasons and the general assembly so decides by a reasoned resolution recorded in the minutes. -/
def presidentMayStand (priorConsecutive : Nat) (noCandidates noQualifiedMembers localContext institutionalContinuity
    reasonedResolutionInMinutes : Bool) : Bool :=
  decide (priorConsecutive < 3) ||
    (decide (priorConsecutive < 5) && (noCandidates || noQualifiedMembers || localContext || institutionalContinuity)
      && reasonedResolutionInMinutes)

/-- Source: DL 119/1983 [anexo] art. 21-C n.º 9 (vigor 2026-07-12). Breach of art. 21-C makes the election null. -/
def presidentElectionNull (priorConsecutive : Nat) (a b c d resolution : Bool) : Bool :=
  !presidentMayStand priorConsecutive a b c d resolution

/-! ## Art. 23: works, sale and lease of property -/

/-- Source: DL 119/1983 [anexo] art. 23 n.º 1 and n.º 2 (vigor 2014-11-15). Construction or major repair contracts must follow the Public Contracts Code, except works by direct administration up to 25 000 € (2 500 000 cents), and not for institutions receiving no public financial support. -/
def publicContractsCodeApplies (receivesPublicSupport directAdministration : Bool) (amount : Cents) : Bool :=
  receivesPublicSupport && !(directAdministration && decide (amount ≤ 2500000))

/-- Source: DL 119/1983 [anexo] art. 23 n.º 3, n.º 4 and n.º 5 (vigor 2014-11-15). Sales and leases may be negotiated directly if advantageous or urgent (urgency justified in minutes), and in any case at no less than the market price per official valuation; housing leases are outside these rules (general lease regime). -/
def saleOrLeaseAllowed (isHousingLease directNegotiation foreseeableAdvantage urgentJustifiedInMinutes : Bool)
    (price officialValuation : Cents) : Bool :=
  isHousingLease ||
    ((!directNegotiation || foreseeableAdvantage || urgentJustifiedInMinutes) && decide (officialValuation ≤ price))

/-! ## Art. 35: dismissal of the administration -/

/-- Source: DL 119/1983 [anexo] art. 35 n.º 1 (vigor 2014-11-15). Ground for judicial dismissal: repeated acts or systematic omission of legal or statutory duties that harm the institution or its beneficiaries. -/
def dismissalGround (repeatedActsOrSystematicOmission harmful : Bool) : Bool :=
  repeatedActsOrSystematicOmission && harmful

/-- Source: DL 119/1983 [anexo] art. 35 n.º 2 (vigor 2014-11-15). The six situations a) to f) in which the minister may ask the court for dismissal; d) is no presentation of accounts for two consecutive years, e) is the programme not presented or not approved (art. 14-A). -/
def ministerMayRequest (inadequateProgramme unmetObjectives graveIrregularities : Bool)
    (accountsMissingYear1 accountsMissingYear2 : Bool) (programmeNotPresentedOrApproved gravelyHarmfulActs : Bool) : Bool :=
  inadequateProgramme || unmetObjectives || graveIrregularities
    || (accountsMissingYear1 && accountsMissingYear2) || programmeNotPresentedOrApproved || gravelyHarmfulActs

/-- Source: DL 119/1983 [anexo] art. 35 n.º 3 (vigor 2014-11-15). Unions, federations and confederations may ask the ministry to bring the dismissal claim if they know of facts of the kind in n.º 2 f). -/
def federationMayAskMinistry (knowsFactsOfGravelyHarmfulActs : Bool) : Bool := knowsFactsOfGravelyHarmfulActs

/-! ## Arts. 35-B and 64: provisional management commission -/

/-- Composition of a provisional commission. -/
inductive Composition where
  | members
  | judicialAdministrator
  | other
  deriving DecidableEq, Repr

/-- Source: DL 119/1983 [anexo] art. 35-B n.º 2 (vigor 2014-11-15). An institution without members has a commission composed of one judicial administrator. -/
def compositionRequired (institutionHasMembers : Bool) (c : Composition) : Bool :=
  if institutionHasMembers then true else decide (c = Composition.judicialAdministrator)

/-- Source: DL 119/1983 [anexo] art. 35-B n.º 3 (vigor 2014-11-15). The commission's mandate is one year, extendable up to three. -/
def commissionMandateAllowed (totalYears : Nat) : Bool := decide (1 ≤ totalYears ∧ totalYears ≤ 3)

/-- Source: DL 119/1983 [anexo] art. 35-B n.º 4 (vigor 2014-11-15). While the commission serves, the other compulsory organs are suspended in operation and competences. -/
def otherOrgansSuspended (commissionInOffice : Bool) : Bool := commissionInOffice

/-- Source: DL 119/1983 [anexo] art. 64 n.º 1 (vigor 2014-11-15). If the assembly convened for elections does not hold them on the set date or within the set period, recourse may be had to the Arbitral Court, which appoints the commission. -/
def mayAppealToArbitralCourt (electionAssemblyConvened electionsHeldInTime : Bool) : Bool :=
  electionAssemblyConvened && !electionsHeldInTime

/-- Source: DL 119/1983 [anexo] art. 64 n.º 2 (vigor 2014-11-15). The mandate is one year, judicially extendable up to three if indispensable to normalize management. -/
def arbitralCommissionMandateAllowed (totalYears : Nat) (judiciallyExtended indispensable : Bool) : Bool :=
  decide (1 ≤ totalYears) &&
    (decide (totalYears ≤ 1) || (decide (totalYears ≤ 3) && judiciallyExtended && indispensable))

/-! ## Art. 56: voting -/

/-- Source: DL 119/1983 [anexo] art. 56 n.º 2 (vigor 2014-11-15). Active electoral capacity: at least one year of membership, or the longer period the statutes require. -/
def activeElectoralCapacity (yearsAsMember statutesMinYears : Nat) : Bool :=
  decide (max 1 statutesMinYears ≤ yearsAsMember)

/-- Source: DL 119/1983 [anexo] art. 56 n.º 1 and n.º 3 (vigor 2014-11-15). Each member has one vote; a member may represent at most one other member, so one person casts at most two votes. -/
def votesCast (represented : Nat) : Nat := 1 + represented

/-- Source: DL 119/1983 [anexo] art. 56 n.º 3 (vigor 2014-11-15). Representation by another member is valid only if the member represents at most one associate. -/
def representationValid (represented : Nat) : Bool := decide (represented ≤ 1)

/-- Source: DL 119/1983 [anexo] art. 56 n.º 4 (vigor 2014-11-15). Mail voting needs the statutes to admit it, an expressly stated direction on each agenda item, and the statutory form of signature recognition. -/
def mailVoteValid (statutesAdmit directionStatedForEveryItem signatureRecognised : Bool) : Bool :=
  statutesAdmit && directionStatedForEveryItem && signatureRecognised

/-! ## Art. 58: competence of the general assembly -/

/-- Matters of art. 58 n.º 1. -/
inductive Matter where
  | guidelines            -- a)
  | electionsAndDismissal -- b)
  | budgetAndAccounts     -- c)
  | propertyAcquisitionOrSale -- d)
  | statutesOrDissolution -- e) statutes, extinction, split, merger
  | suingOfficers         -- f)
  | joiningFederations    -- g)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 119/1983 [anexo] art. 58 n.º 1 (vigor 2014-11-15). The general assembly decides all matters not attributed to other organs by law or statutes, and necessarily those of alíneas a) to g). -/
def assemblyDecides (m : Matter) (attributedToOtherOrgan : Bool) : Bool :=
  decide (m ≠ Matter.other) || !attributedToOtherOrgan

/-- Source: DL 119/1983 [anexo] art. 58 n.º 1 b) and n.º 2 (vigor 2014-11-15). Whatever the designation method, the assembly must elect a majority of the members of each administration or supervision organ (the board, all or a majority). -/
def designationCompliant (organSize electedByAssembly : Nat) : Bool := decide (organSize < 2 * electedByAssembly)

/-! ## Arts. 59-A and 59-B: sessions -/

/-- Source: DL 119/1983 [anexo] art. 59-A a) (vigor 2014-11-15). At the end of each mandate, the ordinary session to elect the organs is held by the end of December of the year the mandate ends. -/
def electionSessionDeadline (mandateEndYear : Nat) : Date := ⟨mandateEndYear, 12, 31⟩

/-- Source: DL 119/1983 [anexo] art. 59-A b) (vigor 2014-11-15). Session to approve the accounts and the supervisory opinion for year `y` is held by 31 March of `y+1`. -/
def accountsSessionDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 119/1983 [anexo] art. 59-A c) (vigor 2014-11-15). Session on the action programme and budget of year `y+1` is held by 30 November of year `y`. -/
def budgetSessionDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: DL 119/1983 [anexo] art. 59-B n.º 1 (vigor 2014-11-15). An extraordinary session is requested by at least 10 % of the members in full enjoyment of their rights (unless the statutes provide otherwise). -/
def requestersSufficient (statutesDifferent statutesAllow : Bool) (membersInFullRights requesters : Nat) : Bool :=
  if statutesDifferent then statutesAllow else decide (membersInFullRights ≤ 10 * requesters)

/-- Source: DL 119/1983 [anexo] art. 59-B n.º 2 (vigor 2014-11-15). The extraordinary meeting must take place within 30 days of receiving the request. -/
def extraordinaryMeetingDeadline (requestReceived : Day) : Day := requestReceived + 30

/-! ## Arts. 60 to 62: convening and deliberations -/

/-- The means by which a convocation was made (art. 60). -/
structure Convocation where
  sentDay : Nat
  postedAtSeat : Bool
  sentToEachMemberByEmailOrPost : Bool
  publicisedInEditionsWebsiteAndPremises : Bool
  documentsAvailableAtSeatAndWebsite : Bool

/-- Source: DL 119/1983 [anexo] art. 60 n.º 1, n.º 2, n.º 3 and n.º 6 (vigor 2015-08-02). Convocation at least 15 days ahead, posted at the seat, sent personally to every member by email or postal notice, publicised in the association's editions, website and premises, with agenda documents available at seat and website once sent. -/
def convocationValid (c : Convocation) (meetingDay : Day) : Bool :=
  decide (c.sentDay + 15 ≤ meetingDay) && c.postedAtSeat && c.sentToEachMemberByEmailOrPost
    && c.publicisedInEditionsWebsiteAndPremises && c.documentsAvailableAtSeatAndWebsite

/-- Source: DL 119/1983 [anexo] art. 61 n.º 1 (vigor 2014-11-15). The assembly sits at the set time if more than half of the members with voting rights are present, or 30 minutes later with any number, unless the statutes provide otherwise (`statutory = some answer`). -/
def mayStart (statutory : Option Bool) (membersWithVote present minutesAfterScheduled : Nat) : Bool :=
  match statutory with
  | some b => b
  | none => decide (membersWithVote < 2 * present) || decide (30 ≤ minutesAfterScheduled)

/-- Source: DL 119/1983 [anexo] art. 61 n.º 3 (vigor 2014-11-15). An extraordinary assembly convened at members' request may sit only if three quarters of the requesters are present. -/
def requestedAssemblyMaySit (requesters presentRequesters : Nat) : Bool :=
  decide (3 * requesters ≤ 4 * presentRequesters)

/-- Source: DL 119/1983 [anexo] art. 62 n.º 1 (vigor 2014-11-15). A resolution on a matter off the agenda is voidable unless all members in full rights are present or represented and all agree to the addition. -/
def resolutionVoidable (onAgenda allPresentOrRepresented allAgree : Bool) : Bool :=
  !onAgenda && !(allPresentOrRepresented && allAgree)

/-- Source: DL 119/1983 [anexo] art. 62 n.º 2 (vigor 2014-11-15). Simple majority of the votes, abstentions not counted. -/
def simpleMajority (votesFor votesAgainst : Nat) : Bool := decide (votesAgainst < votesFor)

/-- Source: DL 119/1983 [anexo] art. 62 n.º 3 (vigor 2014-11-15). Matters e), f) and g) of art. 58 n.º 1 need at least two thirds of the votes expressed (for and against); the statutes may demand more (`statutesPermille`, parts per thousand, 0 if none). -/
def qualifiedMajority (votesFor votesAgainst statutesPermille : Nat) : Bool :=
  decide (2 * (votesFor + votesAgainst) ≤ 3 * votesFor)
    && decide (statutesPermille * (votesFor + votesAgainst) ≤ 1000 * votesFor)

/-- Source: DL 119/1983 [anexo] art. 62 n.º 2 and n.º 3 (vigor 2014-11-15). The majority required for a matter of art. 58 n.º 1: qualified for e), f), g), simple otherwise. -/
def deliberationApproved (m : Matter) (votesFor votesAgainst statutesPermille : Nat) : Bool :=
  if m = Matter.statutesOrDissolution ∨ m = Matter.suingOfficers ∨ m = Matter.joiningFederations
  then qualifiedMajority votesFor votesAgainst statutesPermille else simpleMajority votesFor votesAgainst

/-- Source: DL 119/1983 [anexo] art. 62 n.º 4 (vigor 2014-11-15). A dissolution approved by the assembly does not take place if at least the minimum number of members of art. 53 declare themselves ready to keep the association, however many vote against. -/
def dissolutionProceeds (approved : Bool) (minimumMembers membersWillingToContinue : Nat) : Bool :=
  approved && decide (membersWillingToContinue < minimumMembers)

/-! ## Art. 64-C: representatives -/

/-- Source: DL 119/1983 [anexo] art. 64-C n.º 1 (vigor 2014-11-15). A representatives' mandate is four years, renewable, up to 12 consecutive years. -/
def representativeMandateAllowed (consecutiveYearsAfterMandate : Nat) : Bool := decide (consecutiveYearsAfterMandate ≤ 12)

/-- Source: DL 119/1983 [anexo] art. 64-C n.º 2 (vigor 2014-11-15). A permanent vacancy is filled by the next candidate, in list order (including substitutes), of the list on which the holder was elected, skipping those already serving or who left. -/
def replacementRepresentative (list inOffice vacated : List Nat) : Option Nat :=
  list.find? (fun c => !(inOffice.contains c) && !(vacated.contains c))

/-! ## Arts. 66 and 67: extinction -/

/-- Source: DL 119/1983 [anexo] art. 66 n.º 1 (vigor 2014-11-15). Causes of automatic extinction a) to e). -/
inductive ExtinctionCause where
  | assemblyResolution | termExpired | otherStatutoryCause | allMembersGone | insolvencyDeclared
  deriving DecidableEq, Repr

/-- Source: DL 119/1983 [anexo] art. 66 n.º 2 (vigor 2014-11-15). Grounds a) to e) on which the Arbitral Court may extinguish an association. -/
structure ArbitralGrounds where
  purposeExhausted : Bool
  realPurposeDiffers : Bool
  purposePursuedByIllicitMeans : Bool
  monthsBelowMinimumMembers : Nat
  lacksMeansAndNoHope : Bool

/-- Source: DL 119/1983 [anexo] art. 66 n.º 2 (vigor 2014-11-15). The court may extinguish the association on any one of the five grounds; d) is at least a year (12 months) below the minimum of art. 53. -/
def arbitralExtinctionPossible (g : ArbitralGrounds) : Bool :=
  g.purposeExhausted || g.realPurposeDiffers || g.purposePursuedByIllicitMeans
    || decide (12 ≤ g.monthsBelowMinimumMembers) || g.lacksMeansAndNoHope

/-- Source: DL 119/1983 [anexo] art. 67 n.º 1 and n.º 4 (vigor 1900-01-01). Extinction by term or statutory cause occurs only if the assembly does not, within 30 days after the date it should occur, extend the association or amend the statutes; extinction by insolvency occurs with the declaration itself; the other causes are not conditioned here. -/
def extinctionTakesEffect (c : ExtinctionCause) (due : Day) (assemblyDecisionDay : Option Day) : Bool :=
  match c with
  | .termExpired | .otherStatutoryCause =>
      match assemblyDecisionDay with
      | none => true
      | some d => decide (due + 30 < d)
  | _ => true

/-- Source: DL 119/1983 [anexo] art. 67 n.º 2 (vigor 1900-01-01). After a notice published in two newspapers and posted, the association is extinct if within 30 days after publication nothing is communicated that obstructs extinction. -/
def disappearanceExtinct (noticePublishedDay : Day) (obstaclesCommunicatedDays : List Day) : Bool :=
  obstaclesCommunicatedDays.all (fun d => decide (noticePublishedDay + 30 < d))

/-- Source: DL 119/1983 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Declaration of extinction by the Arbitral Court's grounds may be sought in court by the public prosecutor or any interested person. -/
def mayRequestDeclaration (isProsecutor isInterested : Bool) : Bool := isProsecutor || isInterested

/-! ## Art. 89: unions, federations and confederations -/

/-- Source: DL 119/1983 [anexo] art. 89 n.º 3 (vigor 2014-11-15). A union, federation or confederation representing fewer than 3 institutions cannot be an IPSS. -/
def unionMayBeIPSS (institutionsRepresented : Nat) : Bool := decide (3 ≤ institutionsRepresented)

/-- Source: DL 119/1983 [anexo] art. 89 n.º 4 (vigor 2014-11-15). Each year the union must send the minister the report and accounts of the past year. -/
def annualReportDutyMet (sentReportAndAccountsForYear : Bool) : Bool := sentReportAndAccountsForYear

/-! ## Theorems -/

/-- Art. 21-C n.º 6 to 8: a president can never stand for a sixth consecutive mandate, whatever reasons are given. -/
theorem president_never_sixth (n : Nat) (h : 5 ≤ n) (a b c d r : Bool) :
    presidentMayStand n a b c d r = false := by
  unfold presidentMayStand
  have h1 : ¬ n < 3 := by omega
  have h2 : ¬ n < 5 := by omega
  simp [h1, h2]

/-- Art. 21-C n.º 6 and n.º 7: after three mandates, a fourth needs a listed reason and a reasoned resolution. -/
theorem president_fourth_needs_reason (a b c d : Bool) :
    presidentMayStand 3 a b c d false = false := by
  simp [presidentMayStand]

/-- Art. 64-C n.º 1: representatives can serve at most three consecutive four-year mandates. -/
theorem representatives_at_most_three_mandates (k : Nat) :
    representativeMandateAllowed (4 * k) = true ↔ k ≤ 3 := by
  simp [representativeMandateAllowed]
  omega

/-- Arts. 21 n.º 1 and 56 n.º 2: with the same statutory minimum, every eligible member has active electoral capacity. -/
theorem eligible_has_active_capacity (f a : Bool) (y s : Nat) (h : eligible f a y s = true) :
    activeElectoralCapacity y s = true := by
  simp [eligible, activeElectoralCapacity] at *
  exact h.2

/-- Art. 56 n.º 3: no person ever casts more than two votes in the general assembly. -/
theorem at_most_two_votes (k : Nat) (h : representationValid k = true) : votesCast k ≤ 2 := by
  simp [representationValid, votesCast] at *
  omega

/-- Arts. 14-A n.º 2 and 59-A b): the accounts must be approved (by 31 March) before they must be published (31 May). -/
theorem approval_before_publication (y : Nat) :
    accountsSessionDeadline y < accountsPublicationDeadline y := by
  show (accountsSessionDeadline y).key < (accountsPublicationDeadline y).key
  simp only [accountsSessionDeadline, accountsPublicationDeadline, Date.key]
  omega

/-- Arts. 59-B n.º 2 and 60 n.º 1: to meet by the deadline of 59-B, the convocation of a requested session must go out within the first 15 of the 30 days. -/
theorem requested_session_convocation_latest_day (req : Nat) (c : Convocation) (meeting : Nat)
    (hv : convocationValid c meeting = true) (hd : meeting ≤ extraordinaryMeetingDeadline req) :
    c.sentDay ≤ req + 15 := by
  have h1 : c.sentDay + 15 ≤ meeting := by
    unfold convocationValid at hv
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
    exact hv.1.1.1.1
  have h2 : meeting ≤ req + 30 := hd
  clear hd hv
  omega

/-- Art. 61 n.º 3: with at most two requesters, all of them must attend. -/
theorem few_requesters_all_must_attend (r p : Nat) (hr : r ≤ 2) (hp : p ≤ r)
    (h : requestedAssemblyMaySit r p = true) : p = r := by
  simp [requestedAssemblyMaySit] at h
  omega

/-- Art. 62 n.º 3: the literal two-thirds condition is met when no vote at all is expressed. -/
theorem qualified_without_votes : qualifiedMajority 0 0 0 = true := by decide

/-- Art. 62 n.º 3 versus n.º 2: when at least one vote is expressed, a qualified majority implies a simple majority. -/
theorem qualified_implies_simple (f a s : Nat) (hv : 0 < f + a) (h : qualifiedMajority f a s = true) :
    simpleMajority f a = true := by
  simp [qualifiedMajority, simpleMajority] at *
  omega

/-- Art. 17 n.º 5: a relative in the third collateral degree is not covered, a second-degree one is. -/
theorem collateral_degree_boundary :
    (Relation.collateralKin 2).covered = true ∧ (Relation.collateralKin 3).covered = false := by decide

/-- Art. 17 n.º 2 and n.º 3: when a majority of seats are vacant, no majority of the full organ can be present (quorum impossible until filled), if the quorum is counted over all seats. -/
theorem quorum_impossible_with_majority_vacant (members vacant : Nat) (hv : vacant ≤ members)
    (h : vacancyFillingRequired members vacant = true) (present : Nat) (hp : present ≤ members - vacant) :
    hasQuorum members present = false := by
  simp [vacancyFillingRequired, hasQuorum] at *
  omega

/-- Art. 18 n.º 3: any two of the four ratio conditions bar remuneration (after an audit). -/
theorem two_ratios_bar_remuneration (r : Ratios) (h : 2 ≤ ratioConditionsMet r) :
    remunerationBarredByAudit true r = true := by
  simp [remunerationBarredByAudit, h]

/-- Art. 18 n.º 2: members of the supervisory organ or assembly board can never be remunerated. -/
theorem only_administration_paid (o : Organ) (p s f : Bool) (am ias : Cents) (fl au : Bool) (r : Ratios)
    (h : remunerationAllowed o p s f am ias fl au r = true) : o = Organ.administration := by
  simp [remunerationAllowed] at h
  exact h.1.1.1.1

end Law.Acts.DL_119_1983.P001
