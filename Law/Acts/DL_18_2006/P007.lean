import Law.Common

/-!
# DL 18/2006 — Fundação Casa da Música (decree and Statutes), batch 007

## Articles formalized
* [decreto] art. 3 (initial patrimony 3 100 000 €, its split, the State's 10 000 000 € operating contribution
  and when it may be reduced, the payment schedule of the private founders' capital and of its reinforcement).
* [anexo] (Statutes) art. 6 (15-day period to appoint a natural-person representative, three-year mandates),
  7 (board composition 2 + 1 + 4, turnover rule for private seats, elections, three consecutive mandates,
  initial mandate ending 2008-12-31), 8 (board meetings, notice, quorum, simple majority, 6/7 qualified
  majority and its lapse below 60 %, casting vote, representation), 11 (grounds for dismissal, length of
  the new mandate, partial vs total renewal), 13 (founders' council: admission categories, lifelong
  membership, exit), 14 (founders' council meetings, notice, quorum, second call, majorities, representation),
  15 f) and j) (dated competences), 17 (fiscal council meetings, quorum, majority), 18 n.º 1 e) (28 February
  deadline for the fiscal council's opinion), 20 (accounts by 31 March, publication by 30 June).

## Modelling choices and readings
* Money in cents. Dates are `Law.Date`; day periods are calendar days (the Statutes do not say otherwise).
* Art. 8 n.º 3 "maioria qualificada de seis sétimos" does not name its base. Three readings are encoded:
  (A) 6/7 of votes cast (abstentions excluded, as for the simple majority), (C) 6/7 of members present or
  represented (the base art. 14 n.º 5 uses explicitly), (B) 6/7 of the seven members, i.e. six votes.
  `qualified_B_imp_C`, `qualified_C_imp_A` and `qualified_readings_strict` relate them. Main reading: C.
  Under every reading two votes against block (`two_against_block`): the State's two administrators
  (art. 7 n.º 2 a)) thus hold a veto over the art. 9 matters while art. 8 n.º 4 does not apply.
* Art. 8 n.º 3: the quorum counts members physically present ("presente"), unlike art. 14 n.º 3
  ("presente ou representada"). Each present member represents at most one other (n.º 7).
* Art. 8 n.º 4: lapse when 100 × State contribution < 60 × approved budget. Which art. 9 matters are
  qualified is a Bool input (art. 9 itself is outside this batch).
* Art. 3 n.º 3: the State owes at least `max 0 (min 10 000 000 (expense − revenue))`. `budget_cap_lapse`:
  with an approved budget above 16 666 666,67 € the 6/7 rule lapses even with the full contribution;
  `reduction_can_trigger_lapse`: a reduction that art. 3 n.º 3 allows can by itself trigger the lapse.
* Art. 3 n.º 8 "reforçada por igual montante" read as a reinforcement of exactly 1 900 000 €.
* Art. 7 n.º 3 read on the four private seats: at least one previous private administrator is
  reappointed and at least one is not, i.e. 1 ≤ reappointed ≤ previous − 1.
* Art. 11 n.º 3 "se deste tiverem decorrido mais de seis meses": more than six months of the designation
  year have elapsed when designation is after 1 July. If not, the designation year counts as one of the
  three "anos civis completos", so the mandate runs 2½ to 3 years; otherwise 3 to 3½ years
  (`mandate_short_case`, `mandate_long_case`). That is what the text says, so it is a note, not a finding.
* Art. 11 n.º 4 "mais de metade": more than 3½ of 7, i.e. 4 or more dismissed.
* Art. 14 n.º 3 second call: 8th day after the first call, or the next business day (Mon–Fri, minus a
  holiday predicate given as input). The search is bounded at 15 days.
* Art. 14 n.º 5: simple majority excludes abstentions; for admissions the base is "membros presentes ou
  representados", so abstentions count against (`admission_abstention_counts_against`).
* Art. 17 n.º 4 "maioria dos votos dos membros presentes": read as votes for > votes against, with the
  president's casting vote on a tie. Fiscal council size 3 is read from art. 16 n.º 1 (defined locally).
* Judgment conditions (statutory breaches, "grave dano", capacity to contribute, relevant services,
  urgency recognised by the president) are Bool inputs.

## Findings
* `fiscal_opinion_before_accounts`: depends on the reading. Art. 18 n.º 1 e) requires the fiscal
  council to present, «até 28 de Fevereiro de cada ano», its opinion on «o balanço e o relatório e
  contas do exercício anterior elaborados pelo conselho de administração», while by art. 20 n.º 1
  the board prepares the «documentos de prestação de contas» «até 31 de Março do ano seguinte». Both
  readings take the two expressions to mean the same accounts.
  - The board may use the whole period of art. 20 n.º 1 before it hands the accounts to the fiscal
    council, which then cannot meet its own deadline.
  - 31 March is only the latest date, and the board has to hand the accounts over in time for the
    opinion, by 28 February: both deadlines are met. No defect.

## Notes (not findings)
* Art. 3 n.º 1 adds up: 900 000 + 200 000 + 100 000 + 1 900 000 = 3 100 000 (`initial_patrimony_sums`).
* Art. 11 n.º 1 e) (dismissal if accounts not presented by 31 December of the following year) leaves nine
  months after the art. 20 n.º 1 deadline (`dismissal_ground_after_accounts_deadline`).
* Art. 15 f) "reunião ordinária a efectuar até 30 de Novembro" agrees with the November ordinary meeting of
  art. 14 n.º 1 (`november_meeting_meets_15f`); art. 15 j) (November 2006) precedes the first reinforcement
  instalment of art. 3 n.º 8 (2007-12-31).
* The 2006-2008 dates in art. 3 n.os 7-8, art. 7 n.º 8 and art. 15 j) are spent, but encoded as rules.

## Left out
Art. 3 n.os 2, 4-6 (no quantity: new founders, Orquestra contract-programme, municipal contracts, surface
right), art. 6 n.º 1, art. 13 n.os 5-7 and art. 18 other than n.º 1 e) (lists of organs and competences,
publication of the founders' list), art. 8 n.º 8, art. 14 n.os 7-8, art. 17 n.º 5 (minutes, preference right).
-/

namespace Law.Acts.DL_18_2006.P007

open Law

/-! ## Decree art. 3 — patrimony and contributions -/

/-- Source: DL 18/2006 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Initial financial patrimony (cents). -/
def initialPatrimony : Cents := 310000000
/-- Source: DL 18/2006 [decreto] art. 3 n.º 1 (vigor 1900-01-01). State share (Ministry of Finance). -/
def stateShare : Cents := 90000000
/-- Source: DL 18/2006 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Município do Porto share. -/
def portoShare : Cents := 20000000
/-- Source: DL 18/2006 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Grande área metropolitana do Porto share. -/
def gampShare : Cents := 10000000
/-- Source: DL 18/2006 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Private founders' capital. -/
def privateCapital : Cents := 190000000

theorem initial_patrimony_sums :
    stateShare + portoShare + gampShare + privateCapital = initialPatrimony := by decide

/-- Source: DL 18/2006 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Annual State operating contribution. -/
def stateOperatingContribution : Cents := 1000000000

/-- Source: DL 18/2006 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Lowest contribution the State may pay:
the 10 M€ may be reduced only by the amount by which it plus revenues exceeds the budgeted expense. -/
def minStateContribution (revenue expense : Cents) : Cents :=
  max 0 (min stateOperatingContribution (expense - revenue))

/-- Source: DL 18/2006 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A contribution `c` is lawful when it lies
between the permitted floor and the full amount. -/
abbrev lawfulStateContribution (revenue expense c : Cents) : Prop :=
  minStateContribution revenue expense ≤ c ∧ c ≤ stateOperatingContribution

/-- The permitted reduction never leaves revenue + contribution below the budgeted expense
(when the full contribution would have covered it). -/
theorem reduced_still_covers (revenue expense : Cents) (h : expense ≤ revenue + stateOperatingContribution) :
    expense ≤ revenue + minStateContribution revenue expense := by
  unfold minStateContribution stateOperatingContribution at *
  simp only [Cents] at *
  omega

/-- Source: DL 18/2006 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Private capital: half paid on the date the
Foundation is instituted, the whole by 2006-12-31. -/
abbrev initialPaymentsCompliant (paidAtInstitution paidBy2006End : Cents) : Prop :=
  2 * paidAtInstitution ≥ privateCapital ∧ paidBy2006End ≥ privateCapital

/-- Source: DL 18/2006 [decreto] art. 3 n.º 7 (vigor 1900-01-01). Deadline for the second half. -/
def initialSecondHalfDeadline : Date := ⟨2006, 12, 31⟩

/-- Source: DL 18/2006 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Optional reinforcement by an equal amount:
first half by 2007-12-31, the rest by 2008-12-31. -/
abbrev reinforcementCompliant (paidBy2007End paidBy2008End : Cents) : Prop :=
  2 * paidBy2007End ≥ privateCapital ∧ paidBy2008End ≥ privateCapital

/-- Source: DL 18/2006 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Deadline for the first half of the reinforcement. -/
def reinforcementFirstHalfDeadline : Date := ⟨2007, 12, 31⟩
/-- Source: DL 18/2006 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Deadline for the second half of the reinforcement. -/
def reinforcementSecondHalfDeadline : Date := ⟨2008, 12, 31⟩

/-! ## Statutes art. 6 — organs, representatives, mandates -/

inductive Organ | board | founders | fiscal
  deriving DecidableEq, Repr

/-- Source: DL 18/2006 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Last day for a legal person designated to an
organ to name its natural-person representative: 15 days after designation. -/
def representativeDeadline (designation : Date) : Date := designation.addDays 15

/-- Source: DL 18/2006 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Mandate length in years; the founders'
council follows art. 13 n.os 2-3 (lifelong membership, so no fixed mandate here). -/
def mandateYears : Organ → Option Nat
  | .board => some 3
  | .fiscal => some 3
  | .founders => none

/-! ## Statutes art. 7 — board composition and elections -/

/-- Source: DL 18/2006 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Board size. -/
def boardSize : Nat := 7

inductive Designator | state | portoAndGamp | privateFounders
  deriving DecidableEq, Repr

/-- Source: DL 18/2006 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Seats per designating entity after the
initial mandate. -/
def seats : Designator → Nat
  | .state => 2
  | .portoAndGamp => 1
  | .privateFounders => 4

theorem seats_fill_board :
    seats .state + seats .portoAndGamp + seats .privateFounders = boardSize := by decide

/-- Source: DL 18/2006 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Turnover of the private seats: of the
previous private administrators at least one is reappointed and at least one is not. -/
abbrev privateTurnoverOk (previousPrivate reappointed : Nat) : Prop :=
  1 ≤ reappointed ∧ reappointed + 1 ≤ previousPrivate

/-- With four private seats, the admissible number of reappointed private administrators is 1, 2 or 3. -/
theorem private_turnover_range (r : Nat) :
    privateTurnoverOk (seats .privateFounders) r ↔ 1 ≤ r ∧ r ≤ 3 := by
  simp only [privateTurnoverOk, seats]; omega

/-- Source: DL 18/2006 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Election of the four private administrators:
secret ballot, absolute majority of the private members of the founders' council (public members cannot vote). -/
abbrev privateElectionPasses (privateFounderCount votesFor : Nat) : Prop :=
  2 * votesFor > privateFounderCount

/-- Source: DL 18/2006 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Election of president and vice-presidents by
absolute majority of the board's members. -/
abbrev officerElectionPasses (votesFor : Nat) : Prop := 2 * votesFor > boardSize

theorem officer_needs_four (v : Nat) : officerElectionPasses v ↔ 4 ≤ v := by
  simp [officerElectionPasses, boardSize]; omega

/-- Source: DL 18/2006 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Board mandate in years. -/
def boardMandateYears : Nat := 3

/-- Source: DL 18/2006 [anexo] art. 7 n.º 7 (vigor 1900-01-01). An administrator who has served
`consecutive` consecutive mandates may be designated again only if this stays within three. -/
abbrev mayServeAnotherMandate (consecutive : Nat) : Prop := consecutive + 1 ≤ 3

/-- Source: DL 18/2006 [anexo] art. 7 n.º 8 (vigor 1900-01-01). End of the initial board's mandate. -/
def initialBoardMandateEnd : Date := ⟨2008, 12, 31⟩

theorem board_mandate_agrees_art6 : mandateYears .board = some boardMandateYears := rfl

/-! ## Statutes art. 8 — board meetings and voting -/

/-- Source: DL 18/2006 [anexo] art. 8 n.º 1 (vigor 1900-01-01). An extraordinary meeting may be requested by
a majority of the board's members. -/
abbrev extraordinaryRequestValid (requesters : Nat) : Prop := 2 * requesters > boardSize

/-- Source: DL 18/2006 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Postal notice sent at least 5 days ahead,
or 1 day in an urgency recognised by the president. -/
abbrev boardNoticeOk (sent meeting : Date) (urgencyRecognised : Bool) : Prop :=
  sent.toDays + (if urgencyRecognised then 1 else 5) ≤ meeting.toDays

/-- A board vote. `present` members attend; `represented` are absent members holding a letter of
representation; `favour`/`against` count votes (each member present or represented casts or abstains). -/
structure BoardVote where
  present : Nat
  represented : Nat
  favour : Nat
  against : Nat
  presidentInFavour : Bool
  deriving Repr

/-- Source: DL 18/2006 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Representation and vote counts are coherent:
each present member represents at most one other, and votes do not exceed members present or represented. -/
abbrev BoardVote.wellFormed (v : BoardVote) : Prop :=
  v.represented ≤ v.present ∧ v.present + v.represented ≤ boardSize ∧
  v.favour + v.against ≤ v.present + v.represented

/-- Source: DL 18/2006 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Quorum: a majority of members present. -/
abbrev BoardVote.quorum (v : BoardVote) : Prop := 2 * v.present > boardSize

/-- Source: DL 18/2006 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Simple majority of votes of members present or
represented, abstentions not counted (n.º 3); on a tie, the president's casting vote. -/
abbrev BoardVote.simplePasses (v : BoardVote) : Prop :=
  v.favour > v.against ∨ (v.favour = v.against ∧ v.presidentInFavour = true)

/-- Source: DL 18/2006 [anexo] art. 8 n.º 3 (vigor 1900-01-01). 6/7 qualified majority, reading A: of votes cast. -/
abbrev BoardVote.qualifiedA (v : BoardVote) : Prop := 7 * v.favour ≥ 6 * (v.favour + v.against)
/-- Source: DL 18/2006 [anexo] art. 8 n.º 3 (vigor 1900-01-01). 6/7 qualified majority, reading B: of all seven members. -/
abbrev BoardVote.qualifiedB (v : BoardVote) : Prop := 7 * v.favour ≥ 6 * boardSize
/-- Source: DL 18/2006 [anexo] art. 8 n.º 3 (vigor 1900-01-01). 6/7 qualified majority, reading C (main):
of members present or represented. -/
abbrev BoardVote.qualifiedC (v : BoardVote) : Prop := 7 * v.favour ≥ 6 * (v.present + v.represented)

/-- Source: DL 18/2006 [anexo] art. 8 n.º 4 (vigor 1900-01-01). The 6/7 rule lapses when the State's operating
contribution under decree art. 3 is below 60 % of the approved annual budget. -/
abbrev qualifiedLapses (stateContribution approvedBudget : Cents) : Prop :=
  100 * stateContribution < 60 * approvedBudget

/-- Source: DL 18/2006 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Whether a board resolution passes
(main reading C for the qualified majority; `qualifiedMatter` = art. 9 n.º 1 a), b), d), e) or n.º 2). -/
abbrev BoardVote.passes (v : BoardVote) (qualifiedMatter : Bool) (stateContribution approvedBudget : Cents) : Prop :=
  v.wellFormed ∧ v.quorum ∧
  (if qualifiedMatter = true ∧ ¬ qualifiedLapses stateContribution approvedBudget
   then v.qualifiedC else v.simplePasses)

theorem qualified_B_imp_C (v : BoardVote) (h : v.wellFormed) : v.qualifiedB → v.qualifiedC := by
  unfold BoardVote.qualifiedB BoardVote.qualifiedC BoardVote.wellFormed boardSize at *; omega

theorem qualified_C_imp_A (v : BoardVote) (h : v.wellFormed) : v.qualifiedC → v.qualifiedA := by
  unfold BoardVote.qualifiedA BoardVote.qualifiedC BoardVote.wellFormed at *; omega

/-- The readings really differ: 4 present, 4 for → A and C pass, B fails; 7 present, 6 for, 1 abstains →
A passes; 7 present, 5 for, 2 abstain → A passes, C fails. -/
theorem qualified_readings_strict :
    (let v : BoardVote := ⟨4, 0, 4, 0, true⟩; v.wellFormed ∧ v.qualifiedC ∧ ¬ v.qualifiedB) ∧
    (let v : BoardVote := ⟨7, 0, 5, 0, true⟩; v.wellFormed ∧ v.qualifiedA ∧ ¬ v.qualifiedC) := by
  decide

/-- Under every reading, two votes against block a qualified resolution. -/
theorem two_against_block (v : BoardVote) (h : v.wellFormed) (ha : 2 ≤ v.against) :
    ¬ v.qualifiedA ∧ ¬ v.qualifiedB ∧ ¬ v.qualifiedC := by
  unfold BoardVote.qualifiedA BoardVote.qualifiedB BoardVote.qualifiedC BoardVote.wellFormed boardSize at *
  omega

/-- Even the full 10 M€ contribution makes the 6/7 rule lapse once the approved budget exceeds 16 666 666,67 €. -/
theorem budget_cap_lapse (budget : Cents) (h : 1666666667 ≤ budget) :
    qualifiedLapses stateOperatingContribution budget := by
  unfold qualifiedLapses stateOperatingContribution; simp only [Cents] at *; omega

/-- A reduction permitted by decree art. 3 n.º 3 can by itself trigger art. 8 n.º 4: budget 12 M€,
revenues 5 M€ → the State may pay 7 M€ (58,3 %), and the 6/7 rule lapses. -/
theorem reduction_can_trigger_lapse :
    lawfulStateContribution 500000000 1200000000 700000000 ∧
    ¬ qualifiedLapses stateOperatingContribution 1200000000 ∧
    qualifiedLapses 700000000 1200000000 := by
  decide

/-! ## Statutes art. 11 — dismissal of the board -/

/-- Grounds for dismissal (art. 11 n.º 1). -/
structure DismissalFacts where
  statutoryBreach : Bool          -- a) manifest or repeated disregard of aims, rules or duties
  seriousDamage : Bool            -- b) wilful or culpable acts causing serious damage
  unjustifiedSuspension : Bool
  suspensionMonths : Nat          -- c)
  noOrdinaryMeetingMonths : Nat   -- d) months without holding or attending ordinary meetings
  accountsPresented : Option Date -- e) date the accounts of year `accountsYear` were presented
  accountsYear : Nat
  today : Date

/-- Source: DL 18/2006 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Some dismissal ground holds. -/
def DismissalFacts.groundHolds (f : DismissalFacts) : Prop :=
  f.statutoryBreach = true ∨ f.seriousDamage = true ∨
  (f.unjustifiedSuspension = true ∧ f.suspensionMonths > 6) ∨
  f.noOrdinaryMeetingMonths ≥ 6 ∨
  (let deadline : Date := ⟨f.accountsYear + 1, 12, 31⟩
   deadline < f.today ∧ match f.accountsPresented with
     | none => True
     | some d => deadline < d)

/-- Source: DL 18/2006 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The State may ask the Porto civil court to
dismiss, on a proposal of the founders' council, if a ground is imputable to the board. -/
abbrev mayRequestDismissal (f : DismissalFacts) (foundersProposal imputable : Bool) : Prop :=
  foundersProposal = true ∧ imputable = true ∧ f.groundHolds

/-- Source: DL 18/2006 [anexo] art. 11 n.º 3 (vigor 1900-01-01). End of the mandate of a board designated after
a total dismissal: three full civil years, not counting the designation year if more than six months of it
have elapsed. -/
def postDismissalMandateEnd (designation : Date) : Date :=
  if (⟨designation.y, 7, 1⟩ : Date) < designation then ⟨designation.y + 3, 12, 31⟩
  else ⟨designation.y + 2, 12, 31⟩

theorem mandate_short_case :
    postDismissalMandateEnd ⟨2025, 6, 30⟩ = ⟨2027, 12, 31⟩ := by decide
theorem mandate_long_case :
    postDismissalMandateEnd ⟨2025, 7, 2⟩ = ⟨2028, 12, 31⟩ := by decide

/-- Source: DL 18/2006 [anexo] art. 11 n.º 4 (vigor 1900-01-01). After a partial dismissal, the whole board is
designated anew when more than half the members were dismissed; otherwise vacancies are filled under art. 10. -/
abbrev wholeBoardRedesignated (dismissed : Nat) : Prop := 2 * dismissed > boardSize

theorem redesignation_from_four (k : Nat) : wholeBoardRedesignated k ↔ 4 ≤ k := by
  simp [wholeBoardRedesignated, boardSize]; omega

/-! ## Statutes art. 13 — founders' council membership -/

inductive FounderCategory
  | state | porto | gamp | initial
  | contributor   -- e) admitted, must pay the initial endowment
  | honorary      -- f) admitted for relevant services, exempt from the endowment
  deriving DecidableEq, Repr

/-- Source: DL 18/2006 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Admission conditions for categories e) and f):
a board proposal, a founders' council resolution (2/3 under art. 14 n.º 5), and the category's own
condition (e: capacity to contribute and initial endowment paid; f: relevant services, endowment waived). -/
abbrev admissible (c : FounderCategory) (boardProposal councilApproves capacity endowmentPaid services : Bool) : Prop :=
  match c with
  | .contributor => boardProposal = true ∧ councilApproves = true ∧ capacity = true ∧ endowmentPaid = true
  | .honorary => boardProposal = true ∧ councilApproves = true ∧ services = true
  | _ => True

/-- Source: DL 18/2006 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Membership is lifelong (n.º 3); it ends on the
date the council receives a renunciation (a) or on an expulsion resolution (b). -/
abbrev isMemberOn (admitted : Date) (renunciationReceived expelled : Option Date) (t : Date) : Prop :=
  admitted ≤ t ∧
  (match renunciationReceived with | none => True | some r => t < r) ∧
  (match expelled with | none => True | some e => t < e)

/-- Source: DL 18/2006 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Term of the founders' council vice-presidents
(re-election unlimited); they are elected by majority of the members. -/
def foundersVicePresidentYears : Nat := 3

/-! ## Statutes art. 14 — founders' council meetings and voting -/

/-- Source: DL 18/2006 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Ordinary meetings take place in March and November. -/
abbrev ordinaryMeetingMonth (m : Nat) : Prop := m = 3 ∨ m = 11

/-- Source: DL 18/2006 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Extraordinary meeting on the president's
initiative or at the request of at least 10 members. -/
abbrev foundersExtraordinaryValid (presidentInitiative : Bool) (requesters : Nat) : Prop :=
  presidentInitiative = true ∨ 10 ≤ requesters

/-- Source: DL 18/2006 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Notice at least 15 days ahead, by post or by
notice in at least two of the Porto dailies of largest circulation. -/
abbrev foundersNoticeOk (sent meeting : Date) (byPost : Bool) (newspapers : Nat) : Prop :=
  sent.toDays + 15 ≤ meeting.toDays ∧ (byPost = true ∨ 2 ≤ newspapers)

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- First business day on or after `d` (bounded search). -/
def nextBusinessDay (holiday : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => if isBusinessDay holiday d then d else nextBusinessDay holiday (d.addDays 1) n

/-- Source: DL 18/2006 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Second call: the 8th day after the first call,
or the next business day when that is not one. -/
def secondCallDate (holiday : Date → Bool) (firstCall : Date) : Date :=
  nextBusinessDay holiday (firstCall.addDays 8) 15

/-- Source: DL 18/2006 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Quorum: on first call a majority present or
represented; on second call any number. -/
abbrev foundersQuorum (members presentOrRepresented : Nat) (secondCall : Bool) : Prop :=
  secondCall = true ∨ 2 * presentOrRepresented > members

/-- Source: DL 18/2006 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Ordinary resolutions: majority of votes,
abstentions not counted, president's casting vote on a tie (n.º 4). -/
abbrev foundersSimplePasses (favour against : Nat) (presidentInFavour : Bool) : Prop :=
  favour > against ∨ (favour = against ∧ presidentInFavour = true)

/-- Source: DL 18/2006 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Admission of founders (art. 13 n.º 1 e), f)):
two thirds of the members present or represented. -/
abbrev admissionPasses (favour presentOrRepresented : Nat) : Prop :=
  3 * favour ≥ 2 * presentOrRepresented

/-- Source: DL 18/2006 [anexo] art. 14 n.º 6 (vigor 1900-01-01). Each member may represent at most one other. -/
abbrev foundersRepresentationOk (present represented : Nat) : Prop := represented ≤ present

/-- Abstentions are neutral for ordinary resolutions but act as votes against for admissions:
9 present, 5 for, 0 against, 4 abstain. -/
theorem admission_abstention_counts_against :
    foundersSimplePasses 5 0 false ∧ ¬ admissionPasses 5 9 := by decide

example : secondCallDate (fun _ => false) ⟨2026, 3, 2⟩ = ⟨2026, 3, 10⟩ := by decide +kernel
-- 2026-03-02 is a Monday; day 8 after it (2026-03-10) is a Tuesday.
example : secondCallDate (fun _ => false) ⟨2026, 3, 6⟩ = ⟨2026, 3, 16⟩ := by decide +kernel
-- Friday first call: day 8 is Saturday 2026-03-14, so Monday 2026-03-16.

/-! ## Statutes art. 15 — dated competences -/

/-- Source: DL 18/2006 [anexo] art. 15 f) (vigor 1900-01-01). Opinion on the annual plan and budget at the
ordinary meeting to be held by 30 November. -/
abbrev budgetOpinionMeetingOk (meeting : Date) : Prop :=
  ordinaryMeetingMonth meeting.m ∧ meeting ≤ ⟨meeting.y, 11, 30⟩

/-- Every valid November date (the art. 14 n.º 1 ordinary meeting) satisfies art. 15 f). -/
theorem november_meeting_meets_15f (d : Date) (hv : d.valid = true) (hm : d.m = 11) :
    budgetOpinionMeetingOk d := by
  refine ⟨Or.inr hm, ?_⟩
  simp [Date.valid, Date.daysInMonth, hm] at hv
  show d.y * 10000 + d.m * 100 + d.d ≤ d.y * 10000 + 11 * 100 + 30
  omega

/-- Source: DL 18/2006 [anexo] art. 15 j) (vigor 1900-01-01). The reinforcement of the founders' initial
contribution is decided at a meeting in November 2006. -/
abbrev reinforcementMeetingOk (meeting : Date) : Prop := meeting.y = 2006 ∧ meeting.m = 11

theorem reinforcement_meeting_precedes_payment (d : Date) (h : reinforcementMeetingOk d) (hd : d.d ≤ 31) :
    d < reinforcementFirstHalfDeadline := by
  obtain ⟨hy, hm⟩ := h
  show d.y * 10000 + d.m * 100 + d.d < 2007 * 10000 + 12 * 100 + 31
  omega

/-! ## Statutes art. 17 — fiscal council -/

/-- Source: DL 18/2006 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The fiscal council has three members. -/
def fiscalCouncilSize : Nat := 3

/-- Source: DL 18/2006 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Two ordinary meetings a year; an
extraordinary one on the president's initiative, at the request of two members, or of the board. -/
abbrev fiscalExtraordinaryValid (presidentInitiative boardRequest : Bool) (memberRequesters : Nat) : Prop :=
  presidentInitiative = true ∨ boardRequest = true ∨ 2 ≤ memberRequesters

/-- Source: DL 18/2006 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Fiscal council resolution: majority of members
present (no representation, n.º 2) with a majority of members present as quorum, and the president's casting
vote on a tie (n.º 3). -/
abbrev fiscalPasses (present favour against : Nat) (presidentInFavour : Bool) : Prop :=
  present ≤ fiscalCouncilSize ∧ 2 * present > fiscalCouncilSize ∧ favour + against ≤ present ∧
  (favour > against ∨ (favour = against ∧ presidentInFavour = true))

theorem fiscal_quorum_two (p : Nat) (hp : p ≤ fiscalCouncilSize) :
    2 * p > fiscalCouncilSize ↔ 2 ≤ p := by
  simp [fiscalCouncilSize] at *; omega

/-! ## Statutes arts. 18 and 20 — accounts deadlines -/

/-- Source: DL 18/2006 [anexo] art. 18 n.º 1 e) (vigor 1900-01-01). The fiscal council presents its opinion on the
accounts of year `y` to the board by 28 February of `y + 1`. -/
def fiscalOpinionDeadline (y : Nat) : Date := ⟨y + 1, 2, 28⟩

/-- Source: DL 18/2006 [anexo] art. 20 n.º 1 (vigor 1900-01-01). The board prepares the accounts and inventory of
year `y` (financial year = calendar year) by 31 March of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 18/2006 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Accounts of year `y` and the fiscal council's
opinion are published in a Porto daily by 30 June of `y + 1`. -/
def publicationDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Finding that depends on the reading: a board that uses its full art. 20 n.º 1 period (accounts
on 31 March) leaves no date on which the fiscal council can give its opinion on those accounts and
still meet the art. 18 n.º 1 e) deadline. There is no defect if the board has to hand the accounts
over in time for that opinion. -/
theorem fiscal_opinion_before_accounts (y : Nat) (opinion : Date)
    (hAfter : accountsDeadline y ≤ opinion) : ¬ opinion ≤ fiscalOpinionDeadline y := by
  intro h
  have h1 : (y + 1) * 10000 + 3 * 100 + 31 ≤ opinion.key := hAfter
  have h2 : opinion.key ≤ (y + 1) * 10000 + 2 * 100 + 28 := h
  omega

/-- The chain of deadlines is otherwise ordered: accounts, then publication. -/
theorem accounts_before_publication (y : Nat) : accountsDeadline y < publicationDeadline y := by
  show (y + 1) * 10000 + 3 * 100 + 31 < (y + 1) * 10000 + 6 * 100 + 30
  omega

/-- Art. 11 n.º 1 e) bites only nine months after the art. 20 n.º 1 deadline. -/
theorem dismissal_ground_after_accounts_deadline (y : Nat) :
    accountsDeadline y < (⟨y + 1, 12, 31⟩ : Date) := by
  show (y + 1) * 10000 + 3 * 100 + 31 < (y + 1) * 10000 + 12 * 100 + 31
  omega

end Law.Acts.DL_18_2006.P007
