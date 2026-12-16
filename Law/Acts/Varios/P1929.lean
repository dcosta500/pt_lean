import Law.Common

/-!
# Varios batch 1929: DL 129/1993 (social action in higher education), DL 287/1993 (statutes of a State-owned
# company), DL 147/1994 (consolidated accounts of insurers), DL 218/1995 (coimas), DL 246/1998 (women's NGOs),
# DL 229/1998 (Fundo de Contragarantia Mútuo)

## Articles formalized
* DL 129/1993 arts. 27 (running costs ≤ 20 % of the art. 5 financing; favourable factor), 29 (90-day deadline from
  entry into force; transitional functioning; lapse of the old staff tables; appointment of the vice-presidents).
* DL 287/1993 [decreto] art. 6 (accounts sent ≥ 30 days before the annual general meeting; quarterly reports of the
  conselho fiscal); [anexo] arts. 9 (four-year terms, unlimited re-election, holdover), 12 (n.º 2 g: general-meeting
  authorisation above 20 % of share capital), 13 (convocation: ≥ 30 days, registered letter, agenda), 20 (board:
  extraordinary convocation, quorum, single-use proxy, majority with casting vote), 25 (conselho fiscal: monthly
  meeting, majority with casting vote), 27 (≥ 20 % of the net profit to the legal reserve).
* DL 147/1994 arts. 1 (c: associate presumed at ≥ 20 % of the votes), 2 (who must consolidate; exclusive control
  a)-g); joint control; n.º 4 aggregation and deduction of votes), 4 (exemption: 100 % or ≥ 90 % with approval,
  board-qualifying shares ignored, cumulative conditions a)-f), listed companies excluded).
* DL 218/1995 arts. 4 (coima frames in escudos by offender and culpability; grave under the Código da Estrada),
  5 (20/20/60 split of the proceeds).
* DL 246/1998 arts. 4 (15-day decision), 5 (10-day appeals, president then minister), 6 (10-day publication,
  regardless of appeal), 7 (support ≤ 70 % of the programme; facilities never funded), 12 (1 April–30 June window;
  30-day decision, suspended while clarifications are pending), 14 (two or more instalments; first within 30 days of
  signature), 15 (31 January annual report; final report 60 days after the action; two-year bar).
* DL 229/1998 arts. 2 (n.os 4, 5, 6, 7, 8, 10, 11, 12: caps on lines b)-d), per-operation cover, eligibility),
  6 (chair's casting vote, three-year renewable terms, invitees without vote), 9 (State liability only after 30 days
  of default; no execution against the State on a title against the Fund).

Nothing triaged.

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted, last day = X + N calendar days (`withinDays`).
  "Pelo menos N dias antes de Y": the act is at least N calendar days before Y (`atLeastDaysBefore`).
* Percentage caps are compared exactly on integers (`x * 100 ≤ p * base`); "superior a 20 %" is strict.
* DL 129/1993 has no entry-into-force article in the DB (arts. 30 and 5 read): the entry date is a parameter.
* "Maioria" in DL 287/1993 arts. 20 n.º 6 and 25 n.º 2 = more votes for than against; the chair breaks a tie.
  Art. 20 n.º 1 "a solicitação de dois administradores" read as at least two.
* DL 147/1994 art. 2 n.º 2 d): «estes» read as the voting rights by which the majority was appointed (≥ 40 % of the
  total), and «superior àquela» as larger than the parent's own fraction of capital. N.º 4 applies to a), b), d), e)
  via `art2n4Votes` / `art2n4Total`.
* DL 218/1995 amounts are in escudos (Int), as in the text. The text gives natural persons a single frame
  (50 000$00–500 000$00) whatever the culpability; attempt is punishable (n.º 2) but no special frame is stated.
* DL 246/1998 art. 6: the 10 days have no stated trigger; read from the art. 4 decision. Art. 15 n.º 2: the start of
  the two years is not stated; it is a parameter (e.g. the finding of the irregularity).
* DL 229/1998 art. 9 n.º 4: «decorridos 30 dias sobre a constituição em mora» — the State may be demanded from the
  31st day after the day of default.
* Judgement facts (dominant influence, "relevante interesse", financial difficulty under EU State-aid law, the
  favourable consideration of art. 27 n.º 2) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* DL 246/1998 art. 5: the non-conformity despacho is issued by the president of the CIDM (art. 4), yet the first
  appeal lies «para o presidente da CIDM», i.e. to its own author (in substance a reclamação), and only then to the
  minister. The chain still works (`art5NextInstance`).
* DL 246/1998 arts. 4-7 (vigor 1999-05-31) speak of the CIDM, art. 12 n.º 2 (vigor 1900-01-01) of the
  «Alto-Comissário»; the DB carries different versions of the act.
* DL 229/1998 art. 2 n.º 4: the base («garantias prestadas pelo Fundo nos termos do n.º 1 no ano transato») includes
  line e), while n.º 12 says e) amounts «não são considerados para efeitos dos limites previstos nos n.os 4 e 5». If
  n.º 12 only removes e) from the numerator, crisis guarantees of one year enlarge the b)-d) room of the next
  (`art2n4_readings_differ`). Both readings are tenable, so this is recorded as a note.
* DL 229/1998 art. 2 n.º 10 «Sem prejuízo do disposto na alínea a) do n.º 1 do artigo 2.º» is read as the same
  article's n.º 1 a) (the SGM line is exempt from the financial-sector exclusion).
* DL 229/1998 art. 2 n.º 5: with no outstanding a) guarantees no b)-d) guarantee can be issued (`art2n5_zero_base`).
* DL 147/1994 art. 2 n.º 2 c) (dominant influence by contract) is also covered by f) (`art2_c_implies_f`):
  redundancy.

## Left out
DL 129/1993 art. 29 n.º 3 (approval of the staff tables by joint portaria: organisational); the content of
art. 7 n.º 2 b) and art. 14 n.º 2 DL 129/1993; the objectives list of DL 246/1998 art. 7 n.º 2 (one `Bool`); the
list of receipts of DL 229/1998 art. 9 n.º 1; the definitions of SME / Mid Cap (DL 372/2007, DL 81/2017).
-/

namespace Law.Acts.Varios.P1929

open Law

/-! ## Shared helpers -/

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- `act` is at least `n` calendar days before `event`. -/
def atLeastDaysBefore (act event : Date) (n : Nat) : Bool := decide (act.toDays + n ≤ event.toDays)

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Simple majority of votes cast, the chair breaking a tie. -/
def majorityWithCasting (votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && chairVotesFor)

/-! ## DL 129/1993 -/

/-- Source: DL 129/1993 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Running costs of an institution's social-action services do not exceed 20 % of the art. 5 financing. -/
def art27WithinCap (runningCosts financing : Cents) : Bool := decide (runningCosts * 100 ≤ 20 * financing)

/-- Source: DL 129/1993 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Compliance with n.º 1 counts favourably in the art. 7 n.º 2 b) criteria. -/
def art27FavourableFactor (runningCosts financing : Cents) : Bool := art27WithinCap runningCosts financing

theorem art27_cap_monotone (c f f' : Cents) (hf : f ≤ f') (h : art27WithinCap c f = true) :
    art27WithinCap c f' = true := by
  unfold art27WithinCap at *
  simp only [decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- Source: DL 129/1993 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Institutions take the measures to apply the new structure within 90 days of entry into force (entry date: parameter). -/
def art29MeasuresTimely (entryIntoForce done : Date) : Bool := withinDays entryIntoForce done 90

/-- Which regime the existing social services of higher education follow. -/
inductive ServicesRegime | currentTerms | newStructure
  deriving DecidableEq, Repr

/-- Source: DL 129/1993 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Existing social services and polytechnic committees keep functioning on current terms until the n.º 1 procedures are concluded. -/
def art29Regime (proceduresConcluded : Bool) : ServicesRegime :=
  if proceduresConcluded then .newStructure else .currentTerms

/-- Source: DL 129/1993 [corpo] art. 29 n.º 4 (vigor 1900-01-01). The current staff tables lapse when the tables approved under n.º 3 enter into force. -/
def art29OldTablesInForce (newTablesInForce : Bool) : Bool := !newTablesInForce

/-- Source: DL 129/1993 [corpo] art. 29 n.º 5 (vigor 1900-01-01). Current vice-presidents may be appointed administrators for social action under art. 14 n.º 2 (its conditions: input). -/
def art29VicePresidentAppointable (isCurrentVicePresident art14n2Met : Bool) : Bool :=
  isCurrentVicePresident && art14n2Met

/-! ## DL 287/1993 -/

/-- Source: DL 287/1993 [decreto] art. 6 n.º 1 (vigor 2007-04-04). The board sends the management report, accounts and any needed additional elements to the Minister of Finance at least 30 days before the annual general meeting. -/
def dl287Art6AccountsTimely (sent agm : Date) (reportAndAccounts additionalElements : Bool) : Bool :=
  reportAndAccounts && additionalElements && atLeastDaysBefore sent agm 30

/-- Source: DL 287/1993 [decreto] art. 6 n.º 2 (vigor 2007-04-04). The conselho fiscal sends a short report to the Ministry of Finance every quarter: a year complies when all four quarterly reports were sent. -/
def dl287Art6QuarterlyReportsOk (q1 q2 q3 q4 : Bool) : Bool := q1 && q2 && q3 && q4

/-- Source: DL 287/1993 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Members of the general-meeting board, board of directors and conselho fiscal are elected for four years; re-election any number of times. -/
def anexoArt9TermEnd (elected : Date) : Date := addYears elected 4

/-- Source: DL 287/1993 [anexo] art. 9 n.os 1-2 (vigor 1900-01-01). A member is in office during the four-year term and, after it, until the successors are elected. -/
def anexoArt9InOffice (elected today : Date) (successorsElected : Option Date) : Bool :=
  decide (today < anexoArt9TermEnd elected) ||
    match successorsElected with
    | none => true
    | some s => decide (today < s)

/-- Holdover: with no successors elected, a member stays in office however long after the term. -/
theorem anexoArt9_holdover (e t : Date) : anexoArt9InOffice e t none = true := by
  simp [anexoArt9InOffice]

/-- Acts listed in art. 12 n.º 2 g). -/
inductive AssetAct | acquireRealEstate | disposeRealEstate | investment | other
  deriving DecidableEq, Repr

/-- Source: DL 287/1993 [anexo] art. 12 n.º 2 g) (vigor 1900-01-01). Acquisition or disposal of real estate and investments need general-meeting authorisation when worth more than 20 % of the share capital. -/
def anexoArt12gNeedsAuthorisation (act : AssetAct) (value shareCapital : Cents) : Bool :=
  act != .other && decide (value * 100 > 20 * shareCapital)

theorem anexoArt12g_exactly_20_free (k : AssetAct) (cap : Cents) :
    anexoArt12gNeedsAuthorisation k (cap / 5 * 1) (cap / 5 * 5) = false := by
  unfold anexoArt12gNeedsAuthorisation
  unfold Cents at *
  cases k <;> simp <;> omega

/-- Source: DL 287/1993 [anexo] art. 13 (vigor 1900-01-01). The general meeting is convened by the chair of its board (or substitute), at least 30 days ahead, by registered letter to the State shareholder stating the agenda. -/
def anexoArt13ConvocationValid (byChairOrSubstitute registeredLetter agendaStated : Bool) (sent meeting : Date) :
    Bool :=
  byChairOrSubstitute && registeredLetter && agendaStated && atLeastDaysBefore sent meeting 30

/-- Source: DL 287/1993 [anexo] art. 20 n.º 1 (vigor 1900-01-01). An extraordinary board meeting is convened by the chair on his own initiative or at the request of (at least) two directors. -/
def anexoArt20ExtraordinaryConvened (chairOwnInitiative : Bool) (requestingDirectors : Nat) : Bool :=
  chairOwnInitiative || decide (requestingDirectors ≥ 2)

/-- Source: DL 287/1993 [anexo] art. 20 n.º 4 (vigor 1900-01-01). The board deliberates only with a majority of its members present or represented. -/
def anexoArt20Quorum (members presentOrRepresented : Nat) : Bool := decide (2 * presentOrRepresented > members)

/-- Source: DL 287/1993 [anexo] art. 20 n.º 5 (vigor 1900-01-01). A director may be represented by another director by letter to the chair; each proxy letter is usable only once. -/
def anexoArt20ProxyValid (byLetterToChair representativeIsDirector : Bool) (previousUses : Nat) : Bool :=
  byLetterToChair && representativeIsDirector && previousUses == 0

/-- Source: DL 287/1993 [anexo] art. 20 n.º 6 (vigor 1900-01-01). Board resolutions pass by majority, the chair (or substitute) having a casting vote on a tie; requires the n.º 4 quorum. -/
def anexoArt20Passes (members presentOrRepresented votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  anexoArt20Quorum members presentOrRepresented && majorityWithCasting votesFor votesAgainst chairVotesFor

/-- On a tie, the outcome is the chair's vote. -/
theorem anexoArt20_tie_chair (m p v : Nat) (c : Bool) (hq : anexoArt20Quorum m p = true) :
    anexoArt20Passes m p v v c = c := by
  simp [anexoArt20Passes, hq, majorityWithCasting]

/-- Source: DL 287/1993 [anexo] art. 25 n.º 1 (vigor 1900-01-01). The conselho fiscal meets ordinarily once a month (a month complies with at least one ordinary meeting), extraordinarily when convened by its chair. -/
def anexoArt25MonthCompliant (ordinaryMeetings : Nat) : Bool := decide (ordinaryMeetings ≥ 1)

/-- Source: DL 287/1993 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Conselho fiscal resolutions pass by majority, the chair having a casting vote on a tie. -/
def anexoArt25Passes (votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  majorityWithCasting votesFor votesAgainst chairVotesFor

/-- Allocation of the approved net annual profit. -/
structure ProfitAllocation where
  legalReserve : Cents
  participation : Cents
  remainder : Cents
  deriving Repr

/-- Source: DL 287/1993 [anexo] art. 27 (vigor 1900-01-01). At least 20 % to the legal reserve (no ceiling), a profit-sharing percentage to workers and directors, the rest as the general meeting decides on the board's proposal. -/
def anexoArt27Valid (profit : Cents) (a : ProfitAllocation) (boardProposalPresented : Bool) : Bool :=
  boardProposalPresented && decide (a.legalReserve * 100 ≥ 20 * profit) && decide (a.participation ≥ 0) &&
    decide (a.remainder ≥ 0) && decide (a.legalReserve + a.participation + a.remainder = profit)

/-- Profit sharing and the free remainder together take at most 80 % of the profit. -/
theorem anexoArt27_rest_le_80 (p : Cents) (a : ProfitAllocation) (b : Bool) (h : anexoArt27Valid p a b = true) :
    (a.participation + a.remainder) * 100 ≤ 80 * p := by
  simp only [anexoArt27Valid, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-! ## DL 147/1994 -/

/-- Source: DL 147/1994 [corpo] art. 1 c) (vigor 1900-01-01). Associate: a participated company over which the participant has significant influence, presumed (rebuttably) at 20 % or more of the voting rights. -/
def dl147Art1Associate (participated influenceShown presumptionRebutted : Bool) (votes totalVotes : Nat) : Bool :=
  participated && (influenceShown || (decide (5 * votes ≥ totalVotes) && !presumptionRebutted))

/-- Source: DL 147/1994 [corpo] art. 2 n.º 4 a) (vigor 1900-01-01). Votes of the parent include those of its subsidiaries, their subsidiaries and persons acting on its account. -/
def art2n4Votes (own subsidiaries nominees : Nat) : Nat := own + subsidiaries + nominees

/-- Source: DL 147/1994 [corpo] art. 2 n.º 4 b) (vigor 1900-01-01). Total votes of the subsidiary exclude votes on own shares held by it, its subsidiaries or nominees. -/
def art2n4Total (total treasury : Nat) : Nat := total - treasury

/-- Facts relevant to exclusive control under art. 2 n.º 2 (votes already aggregated under n.º 4). -/
structure ControlFacts where
  votes : Nat
  totalVotes : Nat
  holdsCapital : Bool
  rightToAppointOrRemoveMajority : Bool
  dominantInfluenceByContract : Bool
  majorityAppointedByItsVotes : Bool
  ownCapitalFraction : Nat
  largestOtherCapitalFraction : Nat
  agreementGivesVoteMajority : Bool
  dominantInfluenceInFact : Bool
  unifiedManagement : Bool
  deriving Repr

/-- Source: DL 147/1994 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Exclusive control: any of a)-g). -/
def art2ExclusiveControl (f : ControlFacts) : Bool :=
  decide (2 * f.votes > f.totalVotes) ||                                        -- a)
  (f.rightToAppointOrRemoveMajority && f.holdsCapital) ||                       -- b)
  (f.dominantInfluenceByContract && f.holdsCapital) ||                          -- c)
  (f.holdsCapital && f.majorityAppointedByItsVotes && decide (5 * f.votes ≥ 2 * f.totalVotes) &&
    decide (f.largestOtherCapitalFraction ≤ f.ownCapitalFraction)) ||          -- d)
  f.agreementGivesVoteMajority ||                                               -- e)
  f.dominantInfluenceInFact ||                                                  -- f)
  f.unifiedManagement                                                           -- g)

/-- Source: DL 147/1994 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Joint control: effective control by a limited number of holders, decisions by common accord. -/
def art2JointControl (limitedHolders commonAccord : Bool) : Bool := limitedHolders && commonAccord

/-- Type of the would-be parent under art. 2 n.º 1. -/
inductive ParentKind | insurer | holding | other
  deriving DecidableEq, Repr

/-- Source: DL 147/1994 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Duty to consolidate: an insurer (SA or mutual) controlling some company; a holding company controlling at least one insurer; another company controlling more than one company of types a) or b). -/
def art2MustConsolidate (k : ParentKind) (controlledCompanies controlledInsurers controlledTypeAB : Nat) : Bool :=
  match k with
  | .insurer => decide (controlledCompanies ≥ 1)
  | .holding => decide (controlledInsurers ≥ 1)
  | .other => decide (controlledTypeAB ≥ 2)

/-- d) gives control at 40 % of the votes without a majority. -/
theorem art2_d_without_majority :
    art2ExclusiveControl ⟨40, 100, true, false, false, true, 40, 30, false, false, false⟩ = true := by decide

/-- c) is covered by f) whenever dominant influence by contract is also dominant influence in fact. -/
theorem art2_c_implies_f (f : ControlFacts) (h : f.dominantInfluenceInFact = true) :
    art2ExclusiveControl f = true := by
  simp [art2ExclusiveControl, h]

/-- Cumulative conditions of art. 4 n.º 3 a)-f). -/
structure Art4Conditions where
  parentIsInsurerAndGuarantor : Bool
  consolidatedByEUParent : Bool
  preparedUnderParentLaw : Bool
  publishedInPortuguese : Bool
  annexMentionsParent : Bool
  annexWithFigures : Bool
  deriving Repr

/-- Source: DL 147/1994 [corpo] art. 4 n.os 1-2 (vigor 1900-01-01). Holding test: the EU parent owns all, or at least 90 % with the other holders' approval; shares held by board/audit members by legal or statutory duty are ignored. -/
def art4HoldingTest (parentShares totalShares boardQualifyingShares : Nat) (othersApproved : Bool) : Bool :=
  let total := totalShares - boardQualifyingShares
  decide (parentShares ≥ total) || (decide (10 * parentShares ≥ 9 * total) && othersApproved)

/-- Source: DL 147/1994 [corpo] art. 4 (vigor 1900-01-01). Exemption from art. 2: seat in Portugal, subsidiary of an EU parent, holding test, all n.º 3 conditions, and no securities admitted (or being admitted) to a regulated market (n.º 4). -/
def art4Exempt (seatInPortugal subsidiaryOfEUParent : Bool) (parentShares totalShares boardShares : Nat)
    (othersApproved : Bool) (c : Art4Conditions) (listedOrBeingListed : Bool) : Bool :=
  seatInPortugal && subsidiaryOfEUParent && art4HoldingTest parentShares totalShares boardShares othersApproved &&
    c.parentIsInsurerAndGuarantor && c.consolidatedByEUParent && c.preparedUnderParentLaw &&
    c.publishedInPortuguese && c.annexMentionsParent && c.annexWithFigures && !listedOrBeingListed

/-- Owning everything except board-qualifying shares counts as owning all: no approval needed. -/
theorem art4_board_shares_ignored (p b : Nat) : art4HoldingTest p (p + b) b false = true := by
  simp [art4HoldingTest]

/-! ## DL 218/1995 -/

inductive Offender | natural | legal
  deriving DecidableEq, Repr

inductive Culpability | intent | negligence
  deriving DecidableEq, Repr

/-- Source: DL 218/1995 [corpo] art. 4 n.os 1-3 (vigor 1900-01-01). Coima frame in escudos for breach of art. 1 n.º 1 and art. 2: 50 000$00 to 500 000$00; for legal persons up to 6 000 000$00 (intent) or 3 000 000$00 (negligence); attempt and negligence punishable. Returns (min, max). -/
def dl218Art4Frame : Offender → Culpability → Int × Int
  | .natural, _ => (50000, 500000)
  | .legal, .intent => (50000, 6000000)
  | .legal, .negligence => (50000, 3000000)

/-- Source: DL 218/1995 [corpo] art. 4 n.º 4 (vigor 1900-01-01). For the Código da Estrada the offence is a grave contra-ordenação. -/
def dl218Art4RoadCodeGrave : Bool := true

theorem dl218Art4_legal_negligence_half :
    (dl218Art4Frame .legal .negligence).2 * 2 = (dl218Art4Frame .legal .intent).2 := by decide

/-- Source: DL 218/1995 [corpo] art. 5 (vigor 1900-01-01). Proceeds of the coimas: 20 % to the reporting entity, 20 % to the DRARN or protected-area authority that instructed, 60 % (here the remainder, absorbing rounding) to the State. -/
def dl218Art5Split (fine : Int) : Int × Int × Int :=
  let a := fine * 20 / 100
  let b := fine * 20 / 100
  (a, b, fine - a - b)

theorem dl218Art5_sums (f : Int) :
    (dl218Art5Split f).1 + (dl218Art5Split f).2.1 + (dl218Art5Split f).2.2 = f := by
  simp [dl218Art5Split]; omega

/-! ## DL 246/1998 -/

/-- Source: DL 246/1998 [corpo] art. 4 (vigor 1999-05-31). The president of the CIDM issues the conformity despacho within 15 days of receipt of the application and documents. -/
def dl246Art4DecisionTimely (received decided : Date) : Bool := withinDays received decided 15

/-- Appeal instances of art. 5. -/
inductive Instance | presidentCIDM | minister
  deriving DecidableEq, Repr

/-- Source: DL 246/1998 [corpo] art. 5 (vigor 1999-05-31). From a non-conformity despacho, appeal to the president of the CIDM, then to the minister; nothing further administratively. -/
def art5NextInstance : Option Instance → Option Instance
  | none => some .presidentCIDM
  | some .presidentCIDM => some .minister
  | some .minister => none

/-- Source: DL 246/1998 [corpo] art. 5 (vigor 1999-05-31). Each appeal is lodged within 10 days of notification of the decision appealed. -/
def art5AppealTimely (notified lodged : Date) : Bool := withinDays notified lodged 10

/-- Source: DL 246/1998 [corpo] art. 6 (vigor 1999-05-31). An extract of the art. 4 decision is sent for publication in the Diário da República within 10 days (read from the decision), whether or not an appeal is lodged. -/
def art6PublicationTimely (decided published : Date) : Bool := withinDays decided published 10

/-- Source: DL 246/1998 [corpo] art. 7 n.os 2-4 (vigor 1999-05-31). State support to an ONGM programme: only for equality-promoting activities, at most 70 % of the programme's value, never for acquiring, building, maintaining or repairing its premises. -/
def art7SupportOk (equalityPurpose : Bool) (support programmeValue premisesExpensesFunded : Cents) : Bool :=
  equalityPurpose && decide (support * 100 ≤ 70 * programmeValue) && decide (premisesExpensesFunded = 0)

theorem art7_own_share_30 (e : Bool) (s v p : Cents) (h : art7SupportOk e s v p = true) :
    (v - s) * 100 ≥ 30 * v := by
  simp only [art7SupportOk, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-- Source: DL 246/1998 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Applications are submitted from 1 April to 30 June of each year. -/
def art12InWindow (d : Date) : Bool := decide ((⟨d.y, 4, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨d.y, 6, 30⟩ : Date))

/-- Source: DL 246/1998 [corpo] art. 12 n.os 2-3 (vigor 1900-01-01). Decision within 30 days after the end of the reception period (30 June), extended by the days suspended while clarifications or documents are requested. -/
def art12DecisionDeadline (year suspendedDays : Nat) : Date := (⟨year, 6, 30⟩ : Date).addDays (30 + suspendedDays)

example : art12DecisionDeadline 1999 0 = ⟨1999, 7, 30⟩ := by decide

/-- Source: DL 246/1998 [corpo] art. 14 (vigor 1900-01-01). Support is paid in two or more instalments, the first within 30 days of signature of the contract. -/
def art14PaymentOk (instalments : Nat) (signed firstPaid : Date) : Bool :=
  decide (instalments ≥ 2) && withinDays signed firstPaid 30

/-- Source: DL 246/1998 [corpo] art. 15 n.º 1 c) (vigor 1900-01-01). The annual report on the previous year's actions is due by 31 January. -/
def art15AnnualReportTimely (reportYear : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ (⟨reportYear + 1, 1, 31⟩ : Date))

/-- Source: DL 246/1998 [corpo] art. 15 n.º 1 d) (vigor 1900-01-01). The detailed activity and spending report is due within 60 days of the end of the action. -/
def art15FinalReportTimely (actionEnd submitted : Date) : Bool := withinDays actionEnd submitted 60

/-- Source: DL 246/1998 [corpo] art. 15 n.º 2 (vigor 1900-01-01). After irregularities in the use of funds, the ONGM may not apply for any support for two years (start date: parameter). -/
def art15Barred (irregularity : Bool) (barStart today : Date) : Bool :=
  irregularity && decide (today < addYears barStart 2)

/-! ## DL 229/1998 -/

/-- Lines of art. 2 n.º 1. -/
inductive Line | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Lines b), c), d) subject to the n.os 4, 5, 7 limits. -/
def Line.isBCD : Line → Bool
  | .b | .c | .d => true
  | _ => false

/-- Fund book at the time of a new guarantee. -/
structure FundBook where
  /-- b)-d) amounts guaranteed so far this year. -/
  bcdThisYear : Cents
  /-- Total guarantees given under n.º 1 last year (base of n.º 4). -/
  totalLastYear : Cents
  /-- Outstanding b)-d) guarantees. -/
  bcdOutstanding : Cents
  /-- Outstanding a) guarantees. -/
  aOutstanding : Cents
  deriving Repr

/-- Source: DL 229/1998 [corpo] art. 2 n.º 4 (vigor 2026-06-06). Annual b)-d) amounts ≤ 30 % of last year's total guarantees. -/
def art2n4Ok (bk : FundBook) (amount : Cents) : Bool :=
  decide ((bk.bcdThisYear + amount) * 100 ≤ 30 * bk.totalLastYear)

/-- Source: DL 229/1998 [corpo] art. 2 n.º 5 (vigor 2026-06-06). Outstanding b)-d) guarantees ≤ 20 % of outstanding a) guarantees. -/
def art2n5Ok (bk : FundBook) (amount : Cents) : Bool :=
  decide ((bk.bcdOutstanding + amount) * 100 ≤ 20 * bk.aOutstanding)

/-- Source: DL 229/1998 [corpo] art. 2 n.º 8 (vigor 2026-06-06). Cover per operation: at most 50 % of the instrument for b) and d), 40 % for c); no cap stated for a) and e). -/
def art2n8Ok (l : Line) (guaranteed instrument : Cents) : Bool :=
  match l with
  | .b | .d => decide (guaranteed * 100 ≤ 50 * instrument)
  | .c => decide (guaranteed * 100 ≤ 40 * instrument)
  | _ => true

/-- Beneficiary facts. -/
structure Beneficiary where
  inFinancialDifficulty : Bool
  financialSector : Bool
  independentRatingDone : Bool
  deriving Repr

/-- Source: DL 229/1998 [corpo] art. 2 n.os 4-12 (vigor 2026-06-06). A new guarantee may be issued when: risk analysis done (n.º 11); beneficiary not in the financial sector, except line a) (n.º 10); for b)-d), not in difficulty and (for b) independently rated (n.º 7), within n.os 4 and 5; within the per-operation cap (n.º 8). Line e) is outside n.os 4-5 (n.º 12). The limits only block new guarantees (n.º 6). -/
def art2NewGuaranteeAllowed (l : Line) (bk : FundBook) (amount instrument : Cents) (ben : Beneficiary)
    (riskAnalysisDone : Bool) : Bool :=
  riskAnalysisDone && (l == .a || !ben.financialSector) && art2n8Ok l amount instrument &&
    (!l.isBCD || (!ben.inFinancialDifficulty && (l != .b || ben.independentRatingDone) &&
      art2n4Ok bk amount && art2n5Ok bk amount))

/-- With no outstanding a) guarantees, no positive b)-d) guarantee can be issued. -/
theorem art2n5_zero_base (bk : FundBook) (amt : Cents) (h0 : bk.aOutstanding = 0) (hb : bk.bcdOutstanding ≥ 0)
    (ha : amt > 0) : art2n5Ok bk amt = false := by
  simp only [art2n5Ok, h0, decide_eq_false_iff_not]
  unfold Cents at *
  omega

/-- Line e) guarantees ignore the volume limits of n.os 4-5. -/
theorem art2_e_ignores_volume (bk : FundBook) (amt ins : Cents) (ben : Beneficiary) :
    art2NewGuaranteeAllowed .e bk amt ins ben true = !ben.financialSector := by
  simp [art2NewGuaranteeAllowed, art2n8Ok, Line.isBCD]

/-- N.º 4 base under the narrow reading of n.º 12 (e) counted in the base) vs the broad one (e) excluded). -/
def art2n4Base (totalLastYear eLastYear : Cents) (excludeE : Bool) : Cents :=
  if excludeE then totalLastYear - eLastYear else totalLastYear

theorem art2n4_readings_differ :
    art2n4Base 1000 500 false * 30 / 100 = 300 ∧ art2n4Base 1000 500 true * 30 / 100 = 150 := by decide

/-- Voting members of the conselho geral. -/
inductive GeneralCouncilSeat | dgtfChair | dgo | iapmei | turismo | manager | sgm | invitee
  deriving DecidableEq, Repr

/-- Source: DL 229/1998 [corpo] art. 6 n.os 1, 3 (vigor 1900-01-01). The six members vote; entities invited for a meeting do not. -/
def art6HasVote : GeneralCouncilSeat → Bool
  | .invitee => false
  | _ => true

/-- Source: DL 229/1998 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The chair (head of the DGTF) has a casting vote on a tie. -/
def art6Passes (votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Bool :=
  majorityWithCasting votesFor votesAgainst chairVotesFor

/-- Source: DL 229/1998 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Members serve renewable three-year periods. -/
def art6TermEnd (start : Date) : Date := addYears start 3

/-- Six voting seats: an even number, so the casting vote can decide. -/
theorem art6_even_voters :
    ([GeneralCouncilSeat.dgtfChair, .dgo, .iapmei, .turismo, .manager, .sgm, .invitee].filter art6HasVote).length
      = 6 := by decide

/-- Source: DL 229/1998 [corpo] art. 9 n.os 3-4 (vigor 1900-01-01). If the Fund defaults, its creditors may demand the State, but not before 30 days have elapsed since the default. -/
def art9CanDemandState (fundInDefault : Bool) (defaultDate today : Date) : Bool :=
  fundInDefault && decide (defaultDate.toDays + 30 < today.toDays)

/-- Source: DL 229/1998 [corpo] art. 9 n.º 5 (vigor 1900-01-01). No execution against the State on an enforceable title against the Fund. -/
def art9ExecutionAgainstState (titleAgainstStateItself : Bool) : Bool := titleAgainstStateItself

theorem art9_not_within_30 (d t : Date) (h : t.toDays ≤ d.toDays + 30) : art9CanDemandState true d t = false := by
  simp [art9CanDemandState]; omega

end Law.Acts.Varios.P1929
