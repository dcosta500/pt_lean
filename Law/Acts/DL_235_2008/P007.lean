import Law.Common
import Law.Majorias.Votes

/-!
# Decreto-Lei n.º 235/2008 (estatutos da Santa Casa da Misericórdia de Lisboa), batch 007

## Articles formalized
Decreto art. 3 (cessation of the comissões de serviço on entry into force, gestão corrente capped at 90 days),
art. 6 (entry into force 30 days after publication). Anexo (estatutos) art. 9 (mesa's deadlines of 31 October and
31 March, the acts that need prior authorisation of the tutela, the 5 % investment threshold, delegation on the
provedor's proposal), art. 10 (weekly meetings, quorum, majority of votes cast, provedor's casting vote,
impediments), art. 11 (provedor: joint appointment, three-year renewable term, 90-day notice before the term ends,
gestão corrente after a non-renewed term, cessation on 60 days' request or on reasoned dismissal), art. 13
(vice-provedor and vogais: appointment by the tutela after hearing the provedor, three-year term, art. 11 n.os 3-6
applied), art. 15 (conselho institucional: composition, three-year term, half-yearly meetings, quorum and voting),
art. 16 (conselho de jogos: composition, half-yearly meetings, non-voting participants), art. 17 (conselho de
auditoria: composition, chair, monthly meetings, three-year term ending at the member's request), art. 44 (budget
by 31 October of the preceding year, report and accounts by 31 March).

## Modelling choices and readings
* Publication date 2008-12-03 is the date in the DB header of the act. "30 dias após a sua publicação" is counted as
  calendar days with `Date.addDays`: entry into force 2009-01-02 (`art6_entryIntoForce_value`). The estatutos are
  annexed to and part of the decree (decreto art. 1), so art. 3 n.º 1 "entrada em vigor dos presentes estatutos" is
  the same date.
* Art. 3 n.º 3: the 90 days of gestão corrente are read as running from the cessation of the comissão (n.º 1); last
  day 2009-04-02 (`art3_lastDay_value`). The text does not say what happens if no substitute is appointed within the
  90 days: `art3_status_gap` shows that state exists. Recorded as a note (a spent transitional rule), not a finding.
* Votes: `present` members, `inFavour`, `against`; abstentions are not "votos expressos". Quorum "maioria dos seus
  membros em exercício efectivo de funções" is `2 * present > inOffice` (= `Votes.quorumReg`), majority of votes cast
  is `inFavour > against` (= `Votes.plurality`), with the provedor's casting vote on a tie (`mesaOutcome`).
* Art. 10 n.º 3: the seven impediments are Bool inputs; an impeded member does not vote. Whether he still counts for
  the quorum is not said; we count him (he is present and "em exercício efectivo de funções").
* Art. 15: the council is "presidido pelo provedor e composto por" nine members. Whether the provedor counts as a
  member for the quorum is not said; both sizes are modelled (`ciMembersExcludingProvedor` = 9,
  `ciMembersIncludingProvedor` = 10) and `art15_quorum_readings_differ` gives the case where they differ.
* Art. 9 n.º 1 m): "investimentos estratégicos e estruturantes, incluindo ..." is read as: every strategic investment
  needs authorisation, and the two listed kinds (board involvement in other-sector institutions, volume above 5 % of
  the annual budget) are deemed included. "Superior a 5 %" is strict: `100 * volume > 5 * budget`.
* Art. 13 n.º 3 applies art. 11 n.os 3-6 "com as devidas adaptações": the notice of n.º 3 goes to the tutela member
  (who alone appoints them); n.º 6 (salary by despacho of the tutela) is a parameter and not encoded.
* Three-year terms: `addYears` keeps the day, clamping 29 February.
* Years in art. 9 a)/b) and art. 44: the budget for year Y is due by 31 October of Y-1 (art. 44 n.º 1 says so; art. 9
  a) does not name the year), the report and accounts of year Y by 31 March of Y+1. `art9_art44_budget_deadlines_agree`
  and `art9_art44_accounts_deadlines_agree` check the two articles give the same dates.

## Findings
None. Art. 3 n.º 3's unregulated 91st day and the two quorum readings of art. 15 are notes.

## Left out
Art. 9 n.º 1 c)-g), j), n)-q) (plain competences, no condition); art. 10 n.os 4-6 (minutes, regimento); art. 11 n.º 6
and art. 15 n.º 6 (amounts fixed by the tutela / mesa); art. 15 n.º 2, art. 16 n.º 2, art. 17 n.º 2 (lists of
competences); art. 44 n.os 3-4 (annexes, POC).
-/

namespace Law.Acts.DL_235_2008.P007

open Law

/-! ## Helpers -/

/-- Add `k` years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- `act` is on or before `deadline`. -/
def onOrBefore (act deadline : Date) : Bool := act.toDays ≤ deadline.toDays

/-! ## Decreto art. 6 and art. 3 -/

/-- Publication date of DL 235/2008 (DR n.º 234/2008, Série I de 2008-12-03), from the DB header of the act. -/
def publication : Date := ⟨2008, 12, 3⟩

/-- Source: DL 235/2008 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem art6_entryIntoForce_value : entryIntoForce = ⟨2009, 1, 2⟩ := by decide +kernel

/-- Source: DL 235/2008 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Maximum days of gestão corrente. -/
def gestaoCorrenteMaxDays : Nat := 90

/-- Status of a holder of a cargo dirigente of the SCML on day `d` (decreto art. 3). -/
inductive DirigenteStatus | comissao | gestaoCorrente | substituted | unregulated
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [decreto] art. 3 n.os 1-3 (vigor 1900-01-01). The comissão ceases on entry into force
(n.º 1); the holder stays in gestão corrente until actually replaced (n.º 2), for at most 90 days (n.º 3).
`substitutedOn` is the date of the successor's appointment, if any. -/
def dirigenteStatus (d : Date) (substitutedOn : Option Date) : DirigenteStatus :=
  if d.toDays < entryIntoForce.toDays then .comissao
  else match substitutedOn with
    | some s => if s.toDays ≤ d.toDays then .substituted
                else if d.toDays ≤ entryIntoForce.toDays + gestaoCorrenteMaxDays then .gestaoCorrente
                else .unregulated
    | none => if d.toDays ≤ entryIntoForce.toDays + gestaoCorrenteMaxDays then .gestaoCorrente
              else .unregulated

/-- Last day on which gestão corrente is allowed. -/
def art3_lastDay : Date := entryIntoForce.addDays gestaoCorrenteMaxDays

theorem art3_lastDay_value : art3_lastDay = ⟨2009, 4, 2⟩ := by decide +kernel

/-- If nobody is appointed within the 90 days, on day 91 the holder is neither in gestão corrente nor replaced:
the decree says nothing about that state. -/
theorem art3_status_gap : dirigenteStatus ⟨2009, 4, 3⟩ none = .unregulated ∧
    dirigenteStatus ⟨2009, 4, 2⟩ none = .gestaoCorrente := by decide +kernel

/-! ## Anexo art. 9 -/

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 a) (vigor 2018-08-21). The plan and budget for `year` must reach the
tutela by 31 October (of the preceding year, art. 44 n.º 1), with the opinions of the conselho institucional and
the conselho de jogos. -/
def art9_budgetDeadline (year : Nat) : Date := ⟨year - 1, 10, 31⟩

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 a) (vigor 2018-08-21). Submission of the plan and budget is regular. -/
def art9_budgetSubmissionOk (year : Nat) (submitted : Date) (opinionCI opinionCJ : Bool) : Bool :=
  onOrBefore submitted (art9_budgetDeadline year) && opinionCI && opinionCJ

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 b) (vigor 2018-08-21). Report and accounts of `year`: by 31 March of
the following year, with the opinions of the conselho de auditoria and the conselho de jogos. -/
def art9_accountsSubmissionOk (year : Nat) (submitted : Date) (opinionCA opinionCJ : Bool) : Bool :=
  onOrBefore submitted ⟨year + 1, 3, 31⟩ && opinionCA && opinionCJ

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 m) (vigor 2018-08-21). An investment is strategic (and needs prior
authorisation of the tutela) if judged strategic/structuring, if it puts SCML representatives on the boards of
institutions active in other sectors, or if its volume exceeds 5 % of the annual budget. -/
def art9_strategicInvestment (judgedStrategic otherSectorBoards : Bool) (volume annualBudget : Nat) : Bool :=
  judgedStrategic || otherSectorBoards || decide (100 * volume > 5 * annualBudget)

/-- Acts of the mesa under art. 9 n.º 1 that are conditioned on the tutela. -/
inductive MesaAct
  | planAndBudget | reportAndAccounts | loanProposal | createLegalPerson | realEstate
  | strategicInvestment | otherCompetence
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 a), b), h), i), l), m) (vigor 2018-08-21). The act needs the
tutela's approval or authorisation (a), b), h): approval; i), l), m): prior authorisation). -/
def art9_needsTutela : MesaAct → Bool
  | .otherCompetence => false
  | _ => true

/-- Source: DL 235/2008 [anexo] art. 9 n.º 1 h) (vigor 2018-08-21). A loan proposal goes with the conselho de
auditoria's opinion and needs the tutela's approval. -/
def art9_loanOk (opinionCA tutelaApproves : Bool) : Bool := opinionCA && tutelaApproves

/-- Source: DL 235/2008 [anexo] art. 9 n.º 2 (vigor 2018-08-21). Delegation of competences by the mesa in one or
more of its members requires a proposal of the provedor and at least one delegate. -/
def art9_delegationValid (provedorProposal : Bool) (delegates : Nat) : Bool :=
  provedorProposal && decide (1 ≤ delegates)

/-- Exactly 5 % does not trigger m); anything above does. -/
theorem art9_threshold_strict :
    art9_strategicInvestment false false 5 100 = false ∧
    art9_strategicInvestment false false 6 100 = true := by decide

/-- The volume test is monotone: a larger investment never escapes authorisation. -/
theorem art9_threshold_monotone (j o : Bool) (v w b : Nat) (h : v ≤ w)
    (hv : art9_strategicInvestment j o v b = true) : art9_strategicInvestment j o w b = true := by
  unfold art9_strategicInvestment at *
  cases j <;> cases o <;> simp_all
  omega

/-! ## Anexo art. 44 and consistency with art. 9 -/

/-- Source: DL 235/2008 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Annual budget (current and investment) for
`year` sent to the tutela with the competent opinions by 31 October of the preceding year. -/
def art44_budgetDeadline (year : Nat) : Date := ⟨year - 1, 10, 31⟩

/-- Source: DL 235/2008 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Report and accounts of `year` submitted by
31 March (of the following year). -/
def art44_accountsDeadline (year : Nat) : Date := ⟨year + 1, 3, 31⟩

theorem art9_art44_budget_deadlines_agree (y : Nat) (s : Date) :
    art9_budgetSubmissionOk y s true true = onOrBefore s (art44_budgetDeadline y) := by
  simp [art9_budgetSubmissionOk, art9_budgetDeadline, art44_budgetDeadline]

theorem art9_art44_accounts_deadlines_agree (y : Nat) (s : Date) :
    art9_accountsSubmissionOk y s true true = onOrBefore s (art44_accountsDeadline y) := by
  simp [art9_accountsSubmissionOk, art44_accountsDeadline]

/-! ## Anexo art. 10: mesa -/

/-- Source: DL 235/2008 [anexo] art. 8 (vigor 1900-01-01). The mesa: provedor, vice-provedor and five vogais. -/
def mesaSize : Nat := 1 + 1 + 5

/-- Source: DL 235/2008 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Ordinary meetings per week; extraordinary
ones whenever convened by the provedor. -/
def mesaOrdinaryMeetingsPerWeek : Nat := 1

/-- Collegial vote with quorum of a majority of members in office, majority of votes cast and the provedor's
casting vote on a tie. `none`: no quorum. `provedorVotesFor`: how the provedor voted. -/
def collegialOutcome (inOffice present inFavour against : Nat) (provedorVotesFor : Bool) : Option Bool :=
  if 2 * present > inOffice then
    if inFavour > against then some true
    else if against > inFavour then some false
    else some provedorVotesFor
  else none

/-- Source: DL 235/2008 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Mesa deliberation: quorum of a majority of the
members in office, majority of votes cast, casting vote of the provedor. -/
def mesaOutcome (inOffice present inFavour against : Nat) (provedorVotesFor : Bool) : Option Bool :=
  collegialOutcome inOffice present inFavour against provedorVotesFor

/-- Grounds of impediment of art. 10 n.º 3 a)-g). -/
structure Impediments where
  ownInterest : Bool            -- a)
  familyInterest : Bool         -- b)
  similarQuestion : Bool        -- c)
  priorExpertOrCounsel : Bool   -- d)
  familyAsCounsel : Bool        -- e)
  lawsuitByInterested : Bool    -- f)
  appealOfOwnDecision : Bool    -- g)

/-- Source: DL 235/2008 [anexo] art. 10 n.º 3 (vigor 1900-01-01). A member of the mesa may not take part in the
deliberation if any ground a)-g) applies. -/
def mesaImpeded (i : Impediments) : Bool :=
  i.ownInterest || i.familyInterest || i.similarQuestion || i.priorExpertOrCounsel ||
  i.familyAsCounsel || i.lawsuitByInterested || i.appealOfOwnDecision

/-- With a full mesa the quorum is four. -/
theorem art10_quorum_full_mesa :
    (mesaOutcome mesaSize 3 3 0 true = none) ∧ (mesaOutcome mesaSize 4 4 0 true = some true) := by decide

/-- A quorate mesa can approve with a single vote in favour if the others present abstain. -/
theorem art10_single_vote_suffices : mesaOutcome mesaSize 4 1 0 false = some true := by decide

/-- With a quorum a decision is always reached (the casting vote rules out deadlock). -/
theorem art10_no_deadlock (e p f a : Nat) (b : Bool) (h : 2 * p > e) :
    (mesaOutcome e p f a b).isSome = true := by
  unfold mesaOutcome collegialOutcome
  rw [if_pos h]
  split
  · rfl
  · split <;> rfl

/-- Outside ties the rule is exactly `Votes.quorumReg` plus `Votes.plurality`. -/
theorem art10_matches_votes (e p f a : Nat) (b : Bool) (hne : f ≠ a) :
    mesaOutcome e p f a b = some true ↔ (Law.Majorias.Votes.quorumReg e p ∧ Law.Majorias.Votes.plurality f a) := by
  unfold mesaOutcome collegialOutcome Law.Majorias.Votes.quorumReg Law.Majorias.Votes.plurality
  by_cases hq : 2 * p > e
  · rw [if_pos hq]
    by_cases hfa : f > a
    · rw [if_pos hfa]; exact ⟨fun _ => ⟨hq, hfa⟩, fun _ => rfl⟩
    · have haf : a > f := by omega
      rw [if_neg hfa, if_pos haf]
      exact ⟨(fun h => nomatch h), fun h => absurd h.2 hfa⟩
  · rw [if_neg hq]
    exact ⟨(fun h => nomatch h), fun h => absurd h.1 hq⟩

/-! ## Anexo arts. 11 and 13: provedor, vice-provedor and vogais -/

/-- Source: DL 235/2008 [anexo] art. 11 n.º 2 (vigor 1900-01-01); art. 13 n.º 2 (vigor 1900-01-01). Term of the
provedor, vice-provedor and vogais in years, renewable for equal periods. -/
def mesaTermYears : Nat := 3

/-- Source: DL 235/2008 [anexo] art. 11 n.º 2 (vigor 1900-01-01). End of the `k`-th term (k ≥ 1) begun on
`appointed`. -/
def termEnd (appointed : Date) (k : Nat) : Date := addYears appointed (mesaTermYears * k)

/-- Source: DL 235/2008 [anexo] art. 11 n.º 3 (vigor 1900-01-01); art. 13 n.º 3 (vigor 1900-01-01). The holder
must give notice of the end of each term at least 90 days before it. -/
def renewalNoticeOk (noticeGiven termEndDate : Date) : Bool :=
  noticeGiven.toDays + 90 ≤ termEndDate.toDays

/-- Source: DL 235/2008 [anexo] art. 11 n.º 5 (vigor 1900-01-01); art. 13 n.º 3 (vigor 1900-01-01). Resignation
takes effect only on a request made at least 60 days in advance. -/
def resignationNoticeOk (requested effective : Date) : Bool :=
  requested.toDays + 60 ≤ effective.toDays

/-- Source: DL 235/2008 [anexo] art. 11 n.º 5 (vigor 1900-01-01); art. 13 n.º 3 (vigor 1900-01-01). Dismissal by
joint despacho (for the provedor) is lawful only on a ground: objectives not met, essential information withheld
from the tutela, or culpable / grossly negligent conduct harming the management or good name of the SCML. -/
def dismissalLawful (objectivesNotMet infoWithheld culpableConduct : Bool) : Bool :=
  objectivesNotMet || infoWithheld || culpableConduct

/-- Who appoints. -/
inductive MesaRole | provedor | viceProvedor | vogal
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [anexo] art. 11 n.º 1 (vigor 1900-01-01); art. 13 n.º 1 (vigor 1900-01-01). The appointment
is valid: provedor by joint despacho of the Primeiro-Ministro and the tutela; vice-provedor and vogais by the tutela
after hearing the provedor. -/
def appointmentValid (r : MesaRole) (pmSigned tutelaSigned provedorHeard : Bool) : Bool :=
  match r with
  | .provedor => pmSigned && tutelaSigned
  | _ => tutelaSigned && provedorHeard

/-- Status at date `d` of a member whose current term ends on `termEndDate` (art. 11 n.º 4). -/
inductive TermStatus | inOffice | gestaoCorrente | ended
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [anexo] art. 11 n.º 4 (vigor 1900-01-01); art. 13 n.º 3 (vigor 1900-01-01). Without
renewal the term ends at the end of the period and the holder stays in gestão corrente until a successor is
appointed (no time limit, unlike decreto art. 3 n.º 3). -/
def termStatus (d termEndDate : Date) (renewed : Bool) (successorOn : Option Date) : TermStatus :=
  if d.toDays ≤ termEndDate.toDays || renewed then .inOffice
  else match successorOn with
    | some s => if s.toDays ≤ d.toDays then .ended else .gestaoCorrente
    | none => .gestaoCorrente

/-- A provedor appointed on 2009-01-02 must give notice by 2011-10-04 for the first term ending 2012-01-02. -/
theorem art11_first_term_notice :
    termEnd ⟨2009, 1, 2⟩ 1 = ⟨2012, 1, 2⟩ ∧
    renewalNoticeOk ⟨2011, 10, 4⟩ ⟨2012, 1, 2⟩ = true ∧
    renewalNoticeOk ⟨2011, 10, 5⟩ ⟨2012, 1, 2⟩ = false := by decide +kernel

/-- Gestão corrente of a non-renewed provedor has no cap: a decade later, absent a successor, it continues. -/
theorem art11_gestaoCorrente_uncapped :
    termStatus ⟨2022, 1, 2⟩ ⟨2012, 1, 2⟩ false none = .gestaoCorrente := by decide +kernel

/-! ## Anexo arts. 15-17: councils -/

/-- Source: DL 235/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Members of the conselho institucional besides
its president (the provedor): 2 + 1 + 1 + 1 + 1 + 3. -/
def ciMembersExcludingProvedor : Nat := 2 + 1 + 1 + 1 + 1 + 3

/-- Source: DL 235/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The same count including the provedor. -/
def ciMembersIncludingProvedor : Nat := ciMembersExcludingProvedor + 1

/-- Source: DL 235/2008 [anexo] art. 15 n.º 3 (vigor 1900-01-01); art. 17 n.º 6 (vigor 1900-01-01). Term of the
members of the conselho institucional and of the conselho de auditoria, in years; it may end at any time. -/
def councilTermYears : Nat := 3

/-- Source: DL 235/2008 [anexo] art. 15 n.º 4 (vigor 1900-01-01); art. 16 n.º 3 (vigor 1900-01-01). Ordinary
meetings of the conselho institucional and the conselho de jogos: one per semester. -/
def ciCjOrdinaryMeetingsPerYear : Nat := 2

/-- Source: DL 235/2008 [anexo] art. 15 n.º 4 (vigor 1900-01-01). An extraordinary meeting of the conselho
institucional is validly convened by the provedor on his own initiative or at the request of a majority of its
members. -/
def ciExtraordinaryConvened (provedorInitiative : Bool) (requesting members : Nat) : Bool :=
  provedorInitiative || decide (2 * requesting > members)

/-- Source: DL 235/2008 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Deliberation of the conselho institucional:
same rule as the mesa (quorum of a majority in office, majority of votes cast, provedor's casting vote). Members
attending under n.º 7 (vice-provedor, vogais) have no vote and are not counted. -/
def ciOutcome (inOffice present inFavour against : Nat) (provedorVotesFor : Bool) : Option Bool :=
  collegialOutcome inOffice present inFavour against provedorVotesFor

/-- With five present the council is quorate if the provedor is not a member, but not if he is. -/
theorem art15_quorum_readings_differ :
    (ciOutcome ciMembersExcludingProvedor 5 5 0 true).isSome = true ∧
    (ciOutcome ciMembersIncludingProvedor 5 5 0 true).isSome = false := by decide

/-- Source: DL 235/2008 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Members of the conselho de jogos besides its
president (the provedor): one representative from each of eight areas. -/
def cjMembersExcludingProvedor : Nat := 8

/-- Participants in a meeting of the conselho de jogos. -/
inductive CjParticipant | provedor | representative | djAdministrator | viceProvedorOrVogal
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [anexo] art. 16 n.os 1 and 4 (vigor 1900-01-01). Who votes in the conselho de jogos: the
provedor and the representatives; the DJ's executive administrator always attends without vote; the vice-provedor
and vogais attend without vote only when convened by the provedor. -/
def cjHasVote : CjParticipant → Bool
  | .provedor | .representative => true
  | _ => false

/-- Source: DL 235/2008 [anexo] art. 16 n.º 4 (vigor 1900-01-01). May the participant attend? -/
def cjMayAttend (p : CjParticipant) (convenedByProvedor : Bool) : Bool :=
  match p with
  | .viceProvedorOrVogal => convenedByProvedor
  | _ => true

/-- Source: DL 235/2008 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Conselho de auditoria: Finance, the tutela's
ministry and a ROC appointed by the tutela. -/
def caMembers : Nat := 3

/-- Source: DL 235/2008 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Ordinary meetings of the conselho de auditoria
per year (monthly). -/
def caOrdinaryMeetingsPerYear : Nat := 12

/-- Members of the conselho de auditoria. -/
inductive CaMember | finance | tutelaMinistry | roc
  deriving DecidableEq, Repr

/-- Source: DL 235/2008 [anexo] art. 17 n.º 4 (vigor 1900-01-01). The chair is the Finance representative. -/
def caChair : CaMember := .finance

/-- Source: DL 235/2008 [anexo] art. 17 n.º 3 (vigor 1900-01-01). An extraordinary meeting is convened by the
chair, on his own initiative or at the request of a majority of members (2 of 3). -/
def caExtraordinaryConvened (chairInitiative : Bool) (requesting : Nat) : Bool :=
  chairInitiative || decide (2 * requesting > caMembers)

/-- Source: DL 235/2008 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Unlike the provedor (art. 11 n.º 5, 60 days),
an auditing-council member's term ends at any time on request, with no notice period. -/
def caResignationNoticeDays : Nat := 0

theorem art17_vs_art11_notice : caResignationNoticeDays < 60 := by decide

/-- Two members suffice to call an extraordinary meeting of the conselho de auditoria; one does not. -/
theorem art17_extraordinary_threshold :
    caExtraordinaryConvened false 2 = true ∧ caExtraordinaryConvened false 1 = false := by decide

end Law.Acts.DL_235_2008.P007
