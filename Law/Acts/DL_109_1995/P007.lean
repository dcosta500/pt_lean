import Law.Common

/-!
# DL 109/1995: sistema multimunicipal do Algarve (ALGAR), concession and company statutes, selected articles

## Articles formalized
* decreto art. 5: exclusive concession to ALGAR until 31 December 2034 (n.º 2 revoked).
* decreto art. 10: caução of 5 % of the previous year's turnover, due within 90 days after ALGAR stops being
  majority-held by public entities.
* anexo (statutes) art. 6: non-voting preference shares up to 50 % of capital; redemption at nominal value plus a
  premium fixed by the shareholders.
* anexo art. 8 n.ºs 3-12: consent to share transfers (60 days, silence = free transfer, lawful refusal with
  motive, compulsory acquisition at the deal's price or at real value), shareholders' pre-emption (30 days,
  pro rata allocation including the intended acquirer if a shareholder).
* anexo art. 11 n.º 2: three-year terms, election year counted as complete, renewable.
* anexo art. 12: minority (voted against, at least 10 % of capital) designates one administrator.
* anexo art. 13: participation requires registration of shares at least 10 days before the first-call date;
  representation by any person with a letter to the chair.
* anexo art. 15: annual meeting in the first quarter after the financial year; extraordinary meeting on request
  of the board, the conselho fiscal or holders of at least 5 % of capital.
* anexo art. 16: registered-letter convocation while all shares are registered; first-call quorum of more than
  two thirds of capital; alternative date more than 15 days later.
* anexo art. 17 n.º 3: resolutions need votes of shares representing more than 50 % of capital.
* anexo art. 22: board meetings (convocation by the chair or two administrators, monthly minimum, 5 days' written
  notice unless all present/represented or fixed periodic meetings).
* anexo art. 23: board quorum (majority of members present or represented), majority of votes cast, proxy only
  for one meeting by another administrator, postal vote.
* anexo art. 25-A: conselho consultivo (opinions by majority of members present, quarterly meetings, extraordinary
  meetings called by the board chair or at least 1/3 of the system's users).

## Modelling choices and readings
* Days are day numbers (`Nat`); money in cents. 10 n.º 2: rounding not stated, the caução floors.
* 8 n.º 8: "qualquer interesse relevante da sociedade" is a `Bool` input. 8 n.º 10: the "valor real" (CSC art.
  105 n.º 2) is a parameter, not computed.
* 8 n.º 11 sets no deadline for the company to pass the information to the shareholders: the 30 days run from the
  shareholder's receipt, an input. 8 n.º 12 does not say how to round fractional shares: allocations floor and the
  remainder is left unallocated (`allocation_le_total`).
* 8 n.º 9 says the company must "adquirir as ações por outra pessoa"; read as "adquirir ou fazer adquirir" (the
  CSC formula): the obligation is the company's, the buyer may be a third person. Drafting slip, no finding.
* 15 n.º 1: the financial year is taken to be the calendar year (not stated in this batch).
* 23 n.º 2: "maioria dos votos emitidos" with abstentions read in two ways (A: abstentions are not votes cast; B:
  they are); `abstention_readings_differ`. Whether postal votes (n.º 4) count towards the quorum of n.º 1 is not
  said: flag `postalCountsForQuorum`.
* 6 + 16 n.º 2 + 17 n.º 3: read literally over the whole share capital, a company that issues the full 50 % of
  non-voting shares allowed by art. 6 could never pass a resolution (`literal_deadlock_at_cap`), and above 1/3 of
  non-voting shares the first-call quorum is unreachable (`literal_quorum_unreachable`). This is NOT a finding:
  CSC art. 341 n.º 6 (read in this session) says non-voting shares do not count "para a determinação da
  representação do capital exigida ... para as deliberações", so the base is voting capital (`csc_reading_ok`).
  CSC art. 342 n.º 3 also gives those shares votes after two years of unpaid priority dividend.
* 17 n.º 3 with 16: no second-call quorum is set, but any resolution needs yes-votes above 50 % of capital, so a
  second-call meeting with half the capital or less can never decide (`resolution_needs_half_present`).
* 10: n.º 1 states the duty, but n.º 3 makes the caução due only once public entities lose the majority; while the
  company is publicly held nothing is due (`no_caucao_while_public`). Design choice, not a finding.

## Findings
None.

## Left out
Organisational content: list of organs (11 n.º 1), the competences of the general meeting (17 n.ºs 1-2), the
consultative council's remit, composition and logistic support (25-A n.ºs 1, 3, 5).
-/

namespace Law.Acts.DL_109_1995.P007

open Law

/-! ## Decreto art. 5: concession term -/

/-- Source: DL 109/1995 [decreto] art. 5 n.º 1 (vigor 2014-07-03). Last day of ALGAR's exclusive concession. -/
def concessionEnd : Date := ⟨2034, 12, 31⟩

/-- Source: DL 109/1995 [decreto] art. 5 n.º 1 (vigor 2014-07-03). The exclusive concession is in force on `d`
(up to and including 31 December 2034). -/
def concessionInForce (d : Date) : Bool := decide (d ≤ concessionEnd)

theorem concession_over_2035 : concessionInForce ⟨2035, 1, 1⟩ = false := by decide

/-! ## Decreto art. 10: caução -/

/-- Source: DL 109/1995 [decreto] art. 10 n.º 2 (vigor 2014-07-03). Caução: 5 % of the previous year's turnover
(cents, floored). -/
def caucao (turnoverPrevYear : Cents) : Cents := turnoverPrevYear * 5 / 100

/-- Source: DL 109/1995 [decreto] art. 10 n.ºs 1, 3 (vigor 2014-07-03). Whether the caução is overdue on day
`today`: due only once ALGAR ceases to be majority-held by public entities (on day `lostDay`), at most 90 days
later. -/
def caucaoOverdue (lostPublicMajority : Option Nat) (provided : Bool) (today : Nat) : Bool :=
  match lostPublicMajority with
  | none => false
  | some lostDay => !provided && decide (lostDay + 90 < today)

theorem no_caucao_while_public (p : Bool) (t : Nat) : caucaoOverdue none p t = false := rfl

theorem caucao_mono (a b : Cents) (h : a ≤ b) : caucao a ≤ caucao b := by
  unfold caucao Cents at *
  exact Int.ediv_le_ediv (by decide) (by omega)

/-! ## Anexo art. 6: non-voting preference shares -/

/-- Source: DL 109/1995 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Non-voting preference shares may be issued up to
50 % of the share capital. -/
def preferenceIssueOk (nonVoting capital : Nat) : Prop := 2 * nonVoting ≤ capital

/-- Source: DL 109/1995 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Redemption price: nominal value plus the premium
fixed by the shareholders' resolution (possibly zero). -/
def redemptionPrice (nominal premium : Cents) : Cents := nominal + premium

/-! ## Anexo art. 8: transfer of shares -/

/-- The company's reaction to a consent request. -/
inductive Reply where
  | silent
  | accept (day : Nat)
  | refuse (day : Nat) (relevantInterest motiveStated : Bool)
  deriving DecidableEq, Repr

/-- Outcome of the consent stage. -/
inductive ConsentOutcome where
  /-- Transfer allowed; the pre-emption stage (n.º 11) follows. -/
  | preemptionStage
  /-- Lawful refusal: the company must acquire (or have acquired) the shares (n.º 9). -/
  | companyMustAcquire
  /-- Refusal without a relevant interest or without the stated motive: not lawful under n.º 8. -/
  | unlawfulRefusal
  deriving DecidableEq, Repr

/-- Source: DL 109/1995 [anexo] art. 8 n.ºs 3, 6, 7, 8, 9, 11 (vigor 2014-07-03). Consent stage: the company has
60 days from receipt of the registered letter (`received`); silence or a late reply means the transfer is free
(subject to pre-emption); a timely refusal is lawful only with a relevant company interest and the motive stated,
and then obliges the company to acquire. -/
def consentOutcome (received : Nat) (r : Reply) : ConsentOutcome :=
  match r with
  | .silent => .preemptionStage
  | .accept _ => .preemptionStage
  | .refuse day interest motive =>
    if day ≤ received + 60 then
      (if interest && motive then .companyMustAcquire else .unlawfulRefusal)
    else .preemptionStage

theorem late_refusal_is_silence (rec day : Nat) (i m : Bool) (h : rec + 60 < day) :
    consentOutcome rec (.refuse day i m) = .preemptionStage := by
  simp [consentOutcome]; omega

/-- Source: DL 109/1995 [anexo] art. 8 n.ºs 9, 10 (vigor 2014-07-03). Price of the compulsory acquisition after a
lawful refusal: the deal's price, or the real value (CSC art. 105 n.º 2, a parameter) for a gratuitous transfer or
a proven simulated price. -/
def acquisitionPrice (dealPrice realValue : Cents) (gratuitous simulationProven : Bool) : Cents :=
  if gratuitous || simulationProven then realValue else dealPrice

/-- Source: DL 109/1995 [anexo] art. 8 n.º 11 (vigor 2014-07-03). A shareholder's pre-emption declaration is in
time if made within 30 days of receiving the company's communication. -/
def preemptionInTime (receivedInfo declared : Nat) : Bool := decide (declared ≤ receivedInfo + 30)

/-- Source: DL 109/1995 [anexo] art. 8 n.º 12 (vigor 2014-07-03). Pro rata allocation of `total` shares to a
participant holding `h` out of the `pool` held by all participants (preferring shareholders plus the intended
acquirer if already a shareholder); floored. -/
def allocation (total h pool : Nat) : Nat := total * h / pool

theorem allocation_le_total (total h pool : Nat) (hp : h ≤ pool) : allocation total h pool ≤ total := by
  unfold allocation
  rcases Nat.eq_zero_or_pos pool with h0 | h0
  · simp [h0]
  · apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm pool total]
    exact Nat.mul_le_mul_left total hp

theorem allocation_mono (total h h' pool : Nat) (hh : h ≤ h') :
    allocation total h pool ≤ allocation total h' pool :=
  Nat.div_le_div_right (Nat.mul_le_mul_left total hh)

/-! ## Anexo art. 11 n.º 2: terms of office -/

/-- Source: DL 109/1995 [anexo] art. 11 n.º 2 (vigor 2014-07-03). Last calendar year of a three-year term, the year
of election counting as complete. -/
def termLastYear (electionYear : Nat) : Nat := electionYear + 2

/-- Source: DL 109/1995 [anexo] art. 11 n.º 2 (vigor 2014-07-03). A member elected on `elected` is still within the
term on `d`. Re-election (any number of times) starts a new term. -/
def inTerm (elected d : Date) : Bool := decide (elected ≤ d ∧ d.y ≤ termLastYear elected.y)

/-- Elected on 31 December, the "three-year" term lasts two years and one day. -/
theorem late_election_short_term :
    inTerm ⟨2026, 12, 31⟩ ⟨2028, 12, 31⟩ = true ∧ inTerm ⟨2026, 12, 31⟩ ⟨2029, 1, 1⟩ = false ∧
    Date.toDays ⟨2028, 12, 31⟩ - Date.toDays ⟨2026, 12, 31⟩ = 731 := by decide

/-! ## Anexo art. 12: minority administrator -/

/-- Source: DL 109/1995 [anexo] art. 12 (vigor 1900-01-01). A minority that voted against the winning proposal in
the election of administrators may designate one administrator if it holds at least 10 % of capital. -/
def minorityMayDesignate (votedAgainst : Bool) (minorityCapital capital : Nat) : Bool :=
  votedAgainst && decide (capital ≤ 10 * minorityCapital)

/-! ## Anexo art. 13: participation and representation -/

/-- Source: DL 109/1995 [anexo] art. 13 n.º 1 (vigor 2014-07-03). A voting shareholder may take part if the shares
were registered in the company's book in their name at least 10 days before the first-call date. -/
def mayParticipate (hasVote : Bool) (registeredDay firstCallDay : Nat) : Bool :=
  hasVote && decide (registeredDay + 10 ≤ firstCallDay)

/-- Source: DL 109/1995 [anexo] art. 13 n.º 2 (vigor 2014-07-03). Representation by any person is valid with a
letter addressed to the chair of the general meeting. -/
def representationOk (letterToChair : Bool) : Bool := letterToChair

/-! ## Anexo art. 15: meetings -/

/-- Source: DL 109/1995 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The annual meeting for financial year `fy`
(calendar year assumed) falls in January-March of the next year. -/
def annualMeetingOk (fy : Nat) (d : Date) : Bool := decide (d.y = fy + 1 ∧ 1 ≤ d.m ∧ d.m ≤ 3)

/-- Source: DL 109/1995 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The general meeting must also meet on request of
the board, the conselho fiscal, or shareholders with at least 5 % of capital. -/
def extraordinaryRequestOk (byBoard byFiscal : Bool) (requestersCapital capital : Nat) : Bool :=
  byBoard || byFiscal || decide (capital ≤ 20 * requestersCapital)

/-! ## Anexo arts. 16 and 17: convocation, quorum and majority -/

/-- Source: DL 109/1995 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Registered letter may replace publication of the
notice while all shares are registered (nominativas). -/
def registeredLetterAllowed (allSharesNominative : Bool) : Bool := allSharesNominative

/-- Source: DL 109/1995 [anexo] art. 16 n.º 2 (vigor 1900-01-01). First-call quorum: shareholders present or
represented hold more than two thirds of `base` (the capital counted). -/
def firstCallQuorum (present base : Nat) : Prop := 2 * base < 3 * present

/-- Source: DL 109/1995 [anexo] art. 16 n.º 3 (vigor 1900-01-01). The alternative date set in the notice must be
more than 15 days after the first date. -/
def alternativeDateOk (firstDay altDay : Nat) : Prop := firstDay + 15 < altDay

/-- Source: DL 109/1995 [anexo] art. 17 n.º 3 (vigor 2014-07-03). A resolution passes with votes of shares
representing more than 50 % of `base` (unless law or the statutes require more). -/
def resolutionPasses (yes base : Nat) : Prop := base < 2 * yes

/-- Literal reading: base = whole share capital, but only voting shares can be present and vote. With the full
50 % non-voting issue allowed by art. 6, no resolution can pass. -/
theorem literal_deadlock_at_cap (capital nonVoting yes : Nat) (hcap : 2 * nonVoting = capital)
    (hyes : yes ≤ capital - nonVoting) : ¬ resolutionPasses yes capital := by
  unfold resolutionPasses; omega

/-- Literal reading: with at least one third of capital non-voting, the first-call quorum cannot be met. -/
theorem literal_quorum_unreachable (capital nonVoting present : Nat) (h : capital ≤ 3 * nonVoting)
    (hp : present ≤ capital - nonVoting) : ¬ firstCallQuorum present capital := by
  unfold firstCallQuorum; omega

/-- CSC art. 341 n.º 6 reading (base = voting capital): full attendance always meets the quorum and a unanimous
vote always passes, whatever the art. 6 issue. -/
theorem csc_reading_ok (capital nonVoting : Nat) (h : nonVoting < capital) :
    firstCallQuorum (capital - nonVoting) (capital - nonVoting) ∧
    resolutionPasses (capital - nonVoting) (capital - nonVoting) := by
  unfold firstCallQuorum resolutionPasses; omega

/-- Even with no second-call quorum, a resolution needs more than half of the capital present. -/
theorem resolution_needs_half_present (yes present base : Nat) (hy : yes ≤ present)
    (h : resolutionPasses yes base) : base < 2 * present := by
  unfold resolutionPasses at h; omega

/-! ## Anexo art. 22: board meetings -/

/-- Source: DL 109/1995 [anexo] art. 22 n.º 1 (vigor 1900-01-01). The board meets when convened by the chair or by
two administrators. -/
def boardConvocationOk (byChair : Bool) (administratorsCalling : Nat) : Bool :=
  byChair || decide (2 ≤ administratorsCalling)

/-- Source: DL 109/1995 [anexo] art. 22 n.º 2 (vigor 1900-01-01). At least one board meeting in each month. -/
def monthlyMinimumOk (meetingsPerMonth : List Nat) : Bool := meetingsPerMonth.all (1 ≤ ·)

/-- Source: DL 109/1995 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Written notice at least 5 days ahead, dispensed if
all administrators are present or represented or for fixed periodic meetings approved in earlier minutes. -/
def boardNoticeOk (noticeDay meetingDay : Nat) (allPresentOrRepresented fixedPeriodic : Bool) : Bool :=
  allPresentOrRepresented || fixedPeriodic || decide (noticeDay + 5 ≤ meetingDay)

/-! ## Anexo art. 23: board quorum and voting -/

/-- Source: DL 109/1995 [anexo] art. 23 n.ºs 1, 4 (vigor 1900-01-01). Quorum: a majority of the members present or
represented; whether postal voters count is a flag. -/
def boardQuorum (members present represented postal : Nat) (postalCountsForQuorum : Bool) : Prop :=
  members < 2 * (present + represented + (if postalCountsForQuorum then postal else 0))

/-- Source: DL 109/1995 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Majority of votes cast. Reading A: abstentions
are not votes cast; reading B: they are. -/
def boardPasses (yes no abstain : Nat) (abstentionsCast : Bool) : Prop :=
  if abstentionsCast then yes + no + abstain < 2 * yes else no < yes

/-- Source: DL 109/1995 [anexo] art. 23 n.º 3 (vigor 1900-01-01). A proxy is valid if held by another administrator,
given by letter to the chair, for this one meeting. -/
def boardProxyOk (proxyIsAdministrator letterToChair : Bool) (letterMeeting thisMeeting : Nat) : Bool :=
  proxyIsAdministrator && letterToChair && decide (letterMeeting = thisMeeting)

theorem abstention_readings_differ : boardPasses 2 1 1 false ∧ ¬ boardPasses 2 1 1 true := by
  simp [boardPasses]

/-- Under reading A a single favourable vote carries if everyone else abstains. -/
theorem single_vote_carries_A (abstain : Nat) : boardPasses 1 0 abstain false := by
  simp [boardPasses]

/-! ## Anexo art. 25-A: conselho consultivo -/

/-- Source: DL 109/1995 [anexo] art. 25-A n.º 2 (vigor 2014-07-03). A (non-binding) opinion is approved by a
majority of the members present. -/
def opinionApproved (yes present : Nat) : Prop := present < 2 * yes

/-- Source: DL 109/1995 [anexo] art. 25-A n.º 4 (vigor 2014-07-03). An extraordinary meeting is validly called by
the board chair or by at least 1/3 of the system's users (regular meetings are quarterly, called by the board
chair). -/
def consultativeExtraordinaryOk (byBoardChair : Bool) (usersCalling users : Nat) : Bool :=
  byBoardChair || decide (users ≤ 3 * usersCalling)

/-- Source: DL 109/1995 [anexo] art. 25-A n.º 4 (vigor 2014-07-03). Regular meetings: at least one per quarter. -/
def quarterlyOk (meetingsPerQuarter : List Nat) : Bool := meetingsPerQuarter.all (1 ≤ ·)

end Law.Acts.DL_109_1995.P007
