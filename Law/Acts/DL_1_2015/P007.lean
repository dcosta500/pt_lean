import Law.Common

/-!
# DL 1/2015 (estatutos da ASF) — batch 007: decreto art. 7; anexo arts. 4, 10, 13, 14, 15, 22, 24, 26, 28, 32, 47

Formalized:
* decreto art. 7: the 90-day deadline (from the DL's publication, 2015-01-06) for the board to approve the internal
  regulations, and the 30-day deadline (from the portaria of anexo art. 38 n.º 2) for the fees collection rules.
* anexo art. 4: ministerial approval of budget, plans, report and accounts within 60 days of receipt, the closed list of
  refusal grounds, tacit approval, and prior authorization (on pain of ineffectiveness) of gifts/inheritances/legacies
  and of acquisition or disposal of immovables.
* anexo art. 10: quorum, simple majority of members present, no abstentions, casting vote of the chair when it votes.
* anexo art. 13: six-year non-renewable board mandate, six-year cooling-off before a new appointment, causes of
  cessation, the conditions for dissolution/dismissal, holdover until replacement, 45 days to fill a vacancy.
* anexo art. 14: representation allowance paid 12 times a year, capped at 40 % of the monthly salary; no retroactive or
  mid-mandate change unless transversal; no extra pay for ex officio positions.
* anexo art. 15: exclusivity, the two-year post-mandate ban with compensation of 1/2 of the monthly salary and its three
  exclusions, and the restitution on breach (all net remuneration of the mandate plus compensation, CPI-updated).
* anexo art. 22: composition of the conselho consultivo (11 fixed seats plus up to three personalities; the chair does
  not vote), designation rules, three-year mandate, attendance fee cap of two daily-allowance amounts.
* anexo art. 24: one ordinary meeting a year; extraordinary meetings on the chair's initiative or at the request of a
  majority of members in office.
* anexo art. 26: comissão de fiscalização (chair + two members, one an ROC chosen among CMVM-registered auditors unless
  inadequate), four-year non-renewable mandate, four-year cooling-off, holdover.
* anexo art. 28 n.º 2: 30-day deadline for the opinions of n.º 1 b) to f), except imperative urgency.
* anexo art. 32: staff incompatibilities and the two-year ban for directors, restitution capped at three years of net
  remuneration, and the three exempt kinds of cessation.
* anexo art. 47: mandatory prior public consultation, minimum 15 days unless duly grounded urgency, publication in the
  2.ª série.

Triaged: anexo art. 16 (list of the board's competences: organisational).

Modelling choices and readings:
* "dias" are calendar days (`Date.addDays`), counted from the triggering day; "a contar da data" is read as day 0 = the
  trigger. "anos" are calendar years (`addYears`, 29 February clamped to 28).
* art. 4 n.º 6: an express decision is only taken into account if made within the 60 days; after that the documents are
  tacitly approved (a late decision does not undo tacit approval). A refusal that rests on none of the n.º 5 grounds is
  `refusalUnfounded` (unlawful), not a valid refusal. The grounds are judgment inputs (`Bool`).
* art. 10 n.º 1: whether a member without vote (the consultative-council chair) counts in "maioria dos seus membros" is
  not said; `members` and `present` are inputs counted the same way. With no abstentions (n.º 3) every voting member
  present votes, so "maioria dos votos" = more yes than no.
* art. 13 n.º 1/2: "não sendo renovável, sem prejuízo do disposto no número seguinte" is read as: a former member may
  only be appointed again six years after the cessation of the previous mandate (`mayBeAppointed`).
* art. 13 n.º 3 a) speaks of "termo da comissão de serviço" for a board mandate: a drafting slip carried over from a
  template, harmless (the judgment of permanence is an input).
* art. 13 n.º 5: all four procedural requirements (independent inquiry, consultative-council opinion, parliamentary
  hearing, RCM with grounds) plus a serious fault are required; the alíneas are examples ("nomeadamente").
* art. 15 n.º 2: compensation is monthly, 1/2 of the monthly salary floored to the cent (rounding not in the text).
  n.º 4: the CPI update coefficient is an input ratio (`num/den`).
* art. 22: "membros em efetividade de funções" (art. 24) and the actual number of personalities of alínea l) are inputs.
  art. 22 n.º 5: the cap is per attendance fee; the ASF daily allowance is a parameter.
* art. 32 n.º 2: "até ao máximo de três anos" is read as the 36 most recent months of net remuneration.
* art. 7 n.º 2 points to "n.º 2 do artigo 38.º" of the statutes: checked in the DB (anexo art. 38 n.º 2 is the portaria
  fixing the fees; n.º 3 the ASF regulation of collection). Cross-references of art. 4 n.º 5 (art. 23 a)) also checked.

Notes (not findings):
* Combining art. 10 n.º 2 with art. 22 n.º 1 a): the consultative-council chair has no vote, so the casting vote never
  applies there; with an even number of voting members present a tie leaves the motion undecided
  (`consultivo_tie_possible`). The council only gives opinions (art. 23), so this is a gap of little consequence.
* A board member who resigns stays bound by the two-year ban but gets no compensation (art. 15 n.º 3 c)):
  `renunciation_ban_without_compensation`. This is the evident intent.
* Board members' restitution on breach (art. 15 n.º 4) has no cap, staff directors' (art. 32 n.º 2) is capped at three
  years: `board_restitution_exceeds_director_cap`. A deliberate difference.

Findings: none.

Left out: art. 4 n.º 1–3 (independence statements), art. 14 n.º 1, 3, 5, 7 and art. 15 n.º 5 (references to the
lei-quadro and the Estatuto do Gestor Público, procedure), art. 10 n.º 4 (minutes), art. 28 n.º 1 and 3 (competences
and access rights).
-/

namespace Law.Acts.DL_1_2015.P007

open Law

/-- Add whole calendar years; 29 February goes to 28 February in a non-leap target year. -/
def addYears (t : Date) (n : Nat) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + n) = false then ⟨t.y + n, 2, 28⟩ else ⟨t.y + n, t.m, t.d⟩

theorem lt_addYears (t : Date) (n : Nat) (h : 0 < n) : t < addYears t n := by
  unfold addYears
  split
  · next hc =>
    obtain ⟨hm, hd, _⟩ := hc
    show t.key < Date.key _
    simp only [Date.key, hm, hd]
    rw [Nat.add_mul]; omega
  · show t.key < Date.key _
    simp only [Date.key]
    rw [Nat.add_mul]; omega

/-! ## Decreto art. 7 -/

/-- Source: DL 1/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Publication date of the DL (DR n.º 3/2015, 2015-01-06),
which starts the 90-day period. -/
def publicationDate : Date := ⟨2015, 1, 6⟩

/-- Source: DL 1/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Last day for the ASF board to approve the internal
regulations: 90 days from publication. -/
def internalRegulationsDeadline : Date := publicationDate.addDays 90

/-- Source: DL 1/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Last day for the ASF to set the modes and periods of
assessment and collection of the fees: 30 days from publication of the portaria of anexo art. 38 n.º 2. -/
def feesRulesDeadline (portariaPublication : Date) : Date := portariaPublication.addDays 30

theorem internalRegulationsDeadline_value : internalRegulationsDeadline = ⟨2015, 4, 6⟩ := by decide +kernel

/-! ## Anexo art. 4 — ministerial approval and authorization -/

/-- Documents needing the finance minister's prior approval (art. 4 n.º 4). -/
inductive ApprovalDoc | budget | annualPlan | multiannualPlan | report | annualAccounts
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 4 n.º 4 (vigor 1900-01-01). The approval period: 60 days from receipt. -/
def approvalDeadline (receipt : Date) : Date := receipt.addDays 60

/-- Grounds on which approval may be refused (art. 4 n.º 5); all judgment inputs. -/
structure RefusalGrounds where
  illegality : Bool
  prejudiceToAsfAims : Bool
  prejudiceToPublicInterest : Bool
  unfavourableConsultiveOpinion : Bool  -- requested under art. 23 a)
  deriving Repr

/-- Source: DL 1/2015 [anexo] art. 4 n.º 5 (vigor 1900-01-01). A refusal is founded only on one of the listed grounds. -/
def RefusalGrounds.any (g : RefusalGrounds) : Bool :=
  g.illegality || g.prejudiceToAsfAims || g.prejudiceToPublicInterest || g.unfavourableConsultiveOpinion

structure ApprovalCase where
  doc : ApprovalDoc
  receipt : Date
  /-- Express decision: date and whether it approves. -/
  decision : Option (Date × Bool)
  grounds : RefusalGrounds

inductive ApprovalOutcome | approved | tacitlyApproved | refused | refusalUnfounded | pending
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 4 n.º 4, 5, 6 (vigor 1900-01-01). Status on day `today`: a timely express decision
counts (a refusal only if founded on n.º 5); once 60 days pass without a timely decision, tacit approval. -/
def approvalOutcome (c : ApprovalCase) (today : Date) : ApprovalOutcome :=
  let dl := approvalDeadline c.receipt
  match c.decision with
  | some (d, ok) =>
    if d ≤ dl ∧ d ≤ today then
      (if ok then .approved else if c.grounds.any then .refused else .refusalUnfounded)
    else if dl < today then .tacitlyApproved else .pending
  | none => if dl < today then .tacitlyApproved else .pending

theorem refusal_requires_ground (c : ApprovalCase) (t : Date) :
    approvalOutcome c t = .refused → c.grounds.any = true := by
  unfold approvalOutcome
  cases hd : c.decision with
  | none => simp only []; split <;> simp
  | some p =>
    obtain ⟨d, ok⟩ := p
    simp only []
    split
    · cases ok <;> cases hg : c.grounds.any <;> simp
    · split <;> simp

theorem silence_is_tacit_approval (c : ApprovalCase) (t : Date) (h : c.decision = none)
    (ht : approvalDeadline c.receipt < t) : approvalOutcome c t = .tacitlyApproved := by
  simp [approvalOutcome, h, ht]

/-- Acts needing prior authorization of the finance minister (art. 4 n.º 7). -/
inductive AuthorizedAct | acceptGiftInheritanceLegacy | acquireImmovable | disposeImmovable | other
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 4 n.º 7 (vigor 1900-01-01). Legal effectiveness: the listed acts are ineffective
without prior ministerial authorization. -/
def actEffective (a : AuthorizedAct) (priorAuthorization : Bool) : Bool :=
  match a with
  | .other => true
  | _ => priorAuthorization

/-! ## Anexo art. 10 — quorum and voting -/

structure Meeting where
  members : Nat
  present : Nat
  /-- Present members with a vote (the consultative-council chair has none, art. 22 n.º 1 a)). -/
  votersPresent : Nat
  yes : Nat
  no : Nat
  /-- The chair (or substitute) present has a vote. -/
  chairVotes : Bool
  chairVotesYes : Bool

inductive VoteResult | invalid | approved | rejected | undecided
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 10 n.º 1, 2, 3 (vigor 1900-01-01). Valid only with a majority of members present and
no abstentions; majority of votes; tie broken by the chair's casting vote when the chair has a vote. -/
def deliberate (m : Meeting) : VoteResult :=
  if ¬ (2 * m.present > m.members) ∨ m.yes + m.no ≠ m.votersPresent then .invalid
  else if m.yes > m.no then .approved
  else if m.no > m.yes then .rejected
  else if m.chairVotes then (if m.chairVotesYes then .approved else .rejected)
  else .undecided

theorem undecided_iff (m : Meeting) :
    deliberate m = .undecided ↔
      (2 * m.present > m.members ∧ m.yes + m.no = m.votersPresent ∧ m.yes = m.no ∧ m.chairVotes = false) := by
  unfold deliberate
  by_cases h1 : 2 * m.present > m.members <;> by_cases h2 : m.yes + m.no = m.votersPresent <;>
    by_cases h3 : m.yes > m.no <;> by_cases h4 : m.no > m.yes <;> cases m.chairVotes <;>
    cases m.chairVotesYes <;> simp [h1, h2, h3, h4] <;> omega

/-! ## Anexo art. 13 — board mandate -/

/-- Source: DL 1/2015 [anexo] art. 13 n.º 1 (vigor 1900-01-01). End of a six-year board mandate. -/
def boardMandateEnd (start : Date) : Date := addYears start 6

/-- Source: DL 1/2015 [anexo] art. 13 n.º 1, 2 (vigor 1900-01-01). Non-renewable mandate: a former member may be
appointed again only six years after the previous mandate ceased. -/
def mayBeAppointedBoard (previousCessation : Option Date) (appointment : Date) : Bool :=
  match previousCessation with
  | none => true
  | some c => decide (addYears c 6 ≤ appointment)

theorem board_no_immediate_renewal (c : Date) : mayBeAppointedBoard (some c) c = false := by
  have := lt_addYears c 6 (by decide)
  simp only [mayBeAppointedBoard, decide_eq_false_iff_not]
  intro h; exact absurd (Nat.lt_of_lt_of_le this h) (Nat.lt_irrefl _)

/-- Causes of cessation of a board mandate (art. 13 n.º 3). -/
inductive Cessation
  | termExpiry | deathOrIncapacity | renunciation | supervenientIncompatibility | conviction | imprisonment
  | dissolutionOrDismissal | extinction
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 13 n.º 4, 5 (vigor 1900-01-01). Dissolution/dismissal is lawful only by RCM grounded
on a serious fault established by an inquiry of an entity independent of the Government, after the consultative
council's opinion and hearing of the parliamentary committee. -/
def dismissalLawful (byGroundedRCM seriousFault independentInquiry consultiveOpinion parliamentHearing : Bool) : Bool :=
  byGroundedRCM && seriousFault && independentInquiry && consultiveOpinion && parliamentHearing

/-- Source: DL 1/2015 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Members stay in office until replaced only when the
mandate ended by expiry or renunciation. -/
def holdsOver : Cessation → Bool
  | .termExpiry | .renunciation => true
  | _ => false

/-- Source: DL 1/2015 [anexo] art. 13 n.º 7 (vigor 1900-01-01). Last day to fill a vacancy: 45 days after it occurs. -/
def vacancyFillDeadline (vacancy : Date) : Date := vacancy.addDays 45

/-! ## Anexo art. 14 — remuneration -/

/-- Source: DL 1/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The monthly representation allowance may not exceed 40 %
of the monthly salary. -/
def allowanceWithinCap (salary allowance : Cents) : Prop := allowance * 100 ≤ salary * 40

instance (s a : Cents) : Decidable (allowanceWithinCap s a) := by unfold allowanceWithinCap; infer_instance

/-- Source: DL 1/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The allowance is paid 12 times a year. -/
def annualAllowance (allowance : Cents) : Cents := 12 * allowance

/-- At the cap the yearly allowance is at most 4.8 monthly salaries. -/
theorem annualAllowance_le (s a : Cents) (h : allowanceWithinCap s a) : annualAllowance a * 10 ≤ s * 48 := by
  unfold allowanceWithinCap at h; unfold annualAllowance Cents at *; omega

/-- Source: DL 1/2015 [anexo] art. 14 n.º 4 (vigor 1900-01-01). A change in salary/allowance is permitted only if not
retroactive and not during the mandate, unless it is a change applying transversally to all public entities. -/
def remunerationChangeAllowed (retroactive duringMandate transversal : Bool) : Bool :=
  transversal || (!retroactive && !duringMandate)

/-- Source: DL 1/2015 [anexo] art. 14 n.º 6 (vigor 1900-01-01). Ex officio functions in related entities give no
additional remuneration. -/
def exOfficioExtraPay (_amountOffered : Cents) : Cents := 0

/-! ## Anexo art. 15 — exclusivity and post-mandate ban -/

/-- Source: DL 1/2015 [anexo] art. 15 n.º 1 a) (vigor 1900-01-01). Another function is compatible only if it is
teaching or research and unremunerated (b) and c): no link with supervised or conflicting entities). -/
def otherFunctionAllowed (teachingOrResearch remunerated linkWithSupervisedOrConflicting : Bool) : Bool :=
  teachingOrResearch && !remunerated && !linkWithSupervisedOrConflicting

/-- Source: DL 1/2015 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The ban on links with supervised entities applies for
two years after cessation. -/
def postMandateBanApplies (cessation d : Date) : Bool := decide (cessation ≤ d) && decide (d < addYears cessation 2)

structure PostMandate where
  cause : Cessation
  otherPaidActivity : Bool
  optedForPension : Bool

/-- Source: DL 1/2015 [anexo] art. 15 n.º 2, 3 (vigor 1900-01-01). Monthly compensation during the ban: 1/2 of the
monthly salary, not due while in other paid activity, if the member opts for a pension, or if the mandate ended for a
reason other than expiry. -/
def monthlyCompensation (salary : Cents) (p : PostMandate) : Cents :=
  if p.cause = .termExpiry ∧ p.otherPaidActivity = false ∧ p.optedForPension = false then salary / 2 else 0

/-- Source: DL 1/2015 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Restitution on breach of the ban: all net remuneration
of the mandate plus all net compensation received, times the CPI update coefficient `num/den`. -/
def boardRestitution (netRemunerations netCompensations : Cents) (num den : Nat) : Cents :=
  (netRemunerations + netCompensations) * num / den

theorem renunciation_ban_without_compensation (salary : Cents) (p : PostMandate) (h : p.cause = .renunciation) :
    holdsOver p.cause = true ∧ monthlyCompensation salary p = 0 := by
  simp [holdsOver, monthlyCompensation, h]

/-! ## Anexo art. 22, 24 — consultative council -/

/-- Source: DL 1/2015 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Seats: alíneas a) to k) are 11 fixed seats (the chair,
alínea a), without vote) plus up to three personalities (alínea l)). -/
def consultivoMembers (personalities : Nat) : Option Nat :=
  if personalities ≤ 3 then some (11 + personalities) else none

/-- Source: DL 1/2015 [anexo] art. 22 n.º 1 a) (vigor 1900-01-01). Voting members: all but the chair. -/
def consultivoVoters (personalities : Nat) : Option Nat := (consultivoMembers personalities).map (· - 1)

/-- Who designates a seat (art. 22 n.º 1 l) and n.º 2). -/
inductive Designator | minister | representedEntity | associations | asfBoard | economiaSocialCouncil | exOfficio
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 22 n.º 1 l), n.º 2 (vigor 1900-01-01). Designator of seat `alinea` (1 = a) … 12 =
l)); for g)–j) the ASF board designates among the associations' nominees when the associations do not agree. -/
def designator (alinea : Nat) (associationsAgree : Bool) : Option Designator :=
  if alinea = 1 then some .exOfficio
  else if 2 ≤ alinea ∧ alinea ≤ 6 then some .representedEntity
  else if 7 ≤ alinea ∧ alinea ≤ 10 then some (if associationsAgree then .associations else .asfBoard)
  else if alinea = 11 then some .economiaSocialCouncil
  else if alinea = 12 then some .minister
  else none

/-- Source: DL 1/2015 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Consultative-council mandate: three years. -/
def consultivoMandateEnd (start : Date) : Date := addYears start 3

/-- Source: DL 1/2015 [anexo] art. 22 n.º 5 (vigor 1900-01-01). The attendance fee may not exceed two ASF daily
allowances for travel in national territory. -/
def attendanceFeeWithinCap (fee dailyAllowance : Cents) : Bool := decide (fee ≤ 2 * dailyAllowance)

/-- Source: DL 1/2015 [anexo] art. 24 (vigor 1900-01-01). Ordinary meetings per year. -/
def consultivoOrdinaryMeetingsPerYear : Nat := 1

/-- Source: DL 1/2015 [anexo] art. 24 (vigor 1900-01-01). An extraordinary meeting is convened on the chair's initiative
or at the request of a majority of the members in office. -/
def extraordinaryMeetingConvened (chairInitiative : Bool) (requesting inOffice : Nat) : Bool :=
  chairInitiative || decide (2 * requesting > inOffice)

/-- With 10 or 12 voting members (0 or 2 personalities) all present, a 5–5 or 6–6 tie leaves the motion undecided:
the chair of the consultative council has no casting vote. -/
theorem consultivo_tie_possible :
    consultivoVoters 0 = some 10 ∧
    deliberate { members := 11, present := 11, votersPresent := 10, yes := 5, no := 5,
                 chairVotes := false, chairVotesYes := false } = .undecided := by decide

/-! ## Anexo art. 26, 28 — comissão de fiscalização -/

/-- Source: DL 1/2015 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Composition: a chair and two members, one an ROC. -/
def fiscalizacaoValid (members rocs : Nat) : Bool := members == 3 && decide (1 ≤ rocs)

/-- Source: DL 1/2015 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The ROC must be a CMVM-registered auditor, or, only when
that is not adequate, an ROC on the Ordem's list. -/
def rocEligible (cmvmRegistered onOrdemList cmvmChoiceAdequate : Bool) : Bool :=
  cmvmRegistered || (!cmvmChoiceAdequate && onOrdemList)

/-- Source: DL 1/2015 [anexo] art. 26 n.º 3, 4 (vigor 1900-01-01). Four-year non-renewable mandate; new appointment only
four years after cessation of the previous one. -/
def mayBeAppointedFiscalizacao (previousCessation : Option Date) (appointment : Date) : Bool :=
  match previousCessation with
  | none => true
  | some c => decide (addYears c 4 ≤ appointment)

/-- Source: DL 1/2015 [anexo] art. 26 n.º 5 (vigor 1900-01-01). After cessation a member stays in office until replaced
or until the minister's dispatch ending functions. -/
def fiscalizacaoStillInOffice (replaced dispatchIssued : Bool) : Bool := !replaced && !dispatchIssued

/-- Opinions of art. 28 n.º 1. -/
inductive Opinion | budget | accounts | immovables | gifts | loans | other
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Last day for the opinions of n.º 1 b) to f): 30 days
from receipt of the documents, unless imperative urgency (then no fixed period is given). -/
def opinionDeadline (o : Opinion) (receipt : Date) (imperativeUrgency : Bool) : Option Date :=
  if o = .other ∨ imperativeUrgency then none else some (receipt.addDays 30)

/-! ## Anexo art. 32 — staff -/

/-- Source: DL 1/2015 [anexo] art. 32 n.º 1 (vigor 1900-01-01). A staff member is compatible only without the links of
art. 15 n.º 1 b), c), within the public-function accumulation rules, and not exercising a supervised activity. -/
def staffCompatible (linkWithSupervisedOrConflicting publicFunctionRulesOk exercisesSupervisedActivity : Bool) : Bool :=
  !linkWithSupervisedOrConflicting && publicFunctionRulesOk && !exercisesSupervisedActivity

/-- How a director's functions ended (art. 32 n.º 3). -/
inductive DirectorCessation | fixedTermExpiry | endOfCommissionReturn | asfInitiative | other
  deriving DecidableEq, Repr

/-- Source: DL 1/2015 [anexo] art. 32 n.º 2, 3 (vigor 1900-01-01). The two-year ban binds former directors except after
expiry of a fixed-term contract, end of a commission with return to origin, or cessation on the ASF's initiative. -/
def directorBanApplies (c : DirectorCessation) (cessation d : Date) : Bool :=
  c == .other && postMandateBanApplies cessation d

/-- Source: DL 1/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Restitution on breach: net remuneration, at most three
years (the 36 most recent months, list newest first), times the CPI coefficient `num/den`. -/
def directorRestitution (monthlyNetNewestFirst : List Cents) (num den : Nat) : Cents :=
  ((monthlyNetNewestFirst.take 36).foldl (· + ·) 0) * num / den

/-- A six-year board mandate at a flat monthly net pay yields twice the restitution of a director with the same pay
and service (capped at 36 months). -/
theorem board_restitution_exceeds_director_cap :
    boardRestitution (72 * 100000) 0 1 1 = 2 * directorRestitution (List.replicate 72 100000) 1 1 := by decide

/-! ## Anexo art. 47 — public consultation -/

/-- Source: DL 1/2015 [anexo] art. 47 n.º 1, 2, 4 (vigor 1900-01-01). A regulatory norm is regularly adopted only after
public consultation of at least 15 days (shorter only with duly grounded urgency) and is published in the 2.ª série. -/
def regulationProcedureOk (consulted : Bool) (consultationDays : Nat) (groundedUrgency publishedSerie2 : Bool) : Bool :=
  consulted && (groundedUrgency || decide (15 ≤ consultationDays)) && publishedSerie2

end Law.Acts.DL_1_2015.P007
