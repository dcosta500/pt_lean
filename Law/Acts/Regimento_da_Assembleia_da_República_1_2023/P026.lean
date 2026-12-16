import Law.Common
import Law.Majorias.Votes

/-!
# Regimento da Assembleia da República 1/2023 — voting timetable, legislative procedure deadlines

Text read from `data/dre.sqlite3` (anexo, vigor 1900-01-01).

## Articles formalized
95 (hora de votação), 96 (guião das votações), 98 (votação nominal / contagem), 100-B (interrupção),
104 (audições), 108 n.º 2 (plano de atividades), 118 n.º 2 (revisão constitucional), 124 (requisitos
formais), 125 (prazos de admissão), 126 (recurso), 128 (projetos de resolução), 128-A (urgência),
130 (comissão competente), 131 n.º 3 (nota técnica), 138 (relatório), 144 (conhecimento prévio),
148 (substituição do texto), 150 (especialidade), 151 (avocação), 156 (redação final),
157 (reclamações), 160–161 (veto político), 163 (veto por inconstitucionalidade).
Also read and encoded locally: Regimento art. 94 n.º 4 and CRP art. 136 n.ºs 2–3 (own `Source:` lines).

## Modelling choices
* Time: absolute hours `Nat` from day 0 at 00:00, day 0 being a Monday (`weekday d = d % 7`,
  0 = Monday … 4 = Friday). "Até às 18 horas" is inclusive. Day-counted deadlines use day indices;
  "N dias" for the 5-day publication lead of art. 144 is converted to `24·N` hours.
* Business days ("dias úteis", arts. 125, 130, 157): a predicate `isBD : Nat → Bool` on day indices is a
  parameter (holidays are outside the text); `bdCount isBD a b` counts business days in `(a, b]`.
* "um décimo dos Deputados" (arts. 98, 160) is counted against `E`, the Deputies em efetividade de
  funções (the text does not say; with no vacancies `E = 230` gives 23).
* Judgment calls (Conferência de Líderes heard, "especial urgência", "maior complexidade") are `Bool` inputs.

## Readings and notes (not findings)
* Art. 95 n.º 1 "na última reunião plenária de cada semana em que conste da ordem do dia ..." has two
  readings (last meeting of a week that has deliberative business / last meeting whose own agenda has
  it); `votingMeeting_readings_differ` shows a case where they differ, `votingMeeting_readings_agree` when they coincide.
* Art. 96: timely desagregação / avocação requests (n.º 4, 18h of the eve) may lawfully arrive after the
  guião distribution deadline (n.º 1), whose end is never later — `timely_request_after_guiao_deadline`; so read literally n.º 2 would let
  one group block their inclusion. The "versão definitiva" of n.º 6 is read as absorbing them; noted only.
* Art. 128-A n.º 5 "se nada tiver sido determinado nos termos do n.º 2": the determinations are listed in
  n.º 3 (n.º 2 is the initiative). Read as a reference to n.º 3; drafting slip, outcome unchanged.
* Under the default urgency regime (art. 128-A n.º 5 a), at most 4 days in committee) the 15-day nota técnica
  deadline (art. 131 n.º 3) can fall after the committee stage although n.º 4 annexes it to the report:
  `urgency_committee_shorter_than_nota_tecnica`. The 15 days are a maximum, so this is a tension only.
* Art. 128 n.º 2 and art. 148 n.º 2 give the same late-substitution consequence (vote moved to the next
  week's regimental votes); one function `substitutionOutcome` encodes both.
* "Sem votos contra" (arts. 156 n.ºs 2 and 5, 157 n.º 3) is a veto rule, incomparable with the absolute
  majority — `noVotesAgainst_incomparable_absEff`.
* Art. 144 n.ºs 4–5 waive only the "prazos"; distribution to Deputies (n.º 1) is still required.

## Findings
None.

## Left out
* The grid of potestative rights of anexo i (art. 104 n.º 3), the time grids of art. 104 n.º 10, the content
  lists of arts. 96 n.º 3, 124 n.ºs 2–4, 131 n.º 2 (no stated consequence), publication / numbering rules
  (arts. 125 n.ºs 4–7, 138 n.º 4, 148 n.ºs 3–4), competences of the revision commission (art. 118 n.º 2 a)–d)).
-/

namespace Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P026

open Law.Majorias.Votes

/-! ## Time helpers -/

/-- Absolute hour of hour `hh` on day `d`. -/
def hourAt (d hh : Nat) : Nat := d * 24 + hh

/-- 0 = Monday … 4 = Friday. -/
def weekday (d : Nat) : Nat := d % 7

/-- Business days in the half-open interval `(a, b]` of day indices. -/
def bdCount (isBD : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => isBD (a + 1 + i))).length

/-- A deadline of `n` business days counted from day `a` is met on day `b`. -/
def withinBD (isBD : Nat → Bool) (a n b : Nat) : Bool := a ≤ b && bdCount isBD a b ≤ n

/-! ## Art. 95 — hour of voting -/

inductive Period | morning | afternoon
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 95 n.º 1 (vigor 1900-01-01).
Reading A: the last plenary meeting of the week, if any meeting of the week has deliberative business.
Meetings are `(day, agendaHasDeliberativeMatters)` in chronological order. -/
def votingMeetingA (week : List (Nat × Bool)) : Option Nat :=
  if week.any (·.2) then (week.getLast?.map (·.1)) else none

/-- Reading B of art. 95 n.º 1: the last meeting whose own agenda has deliberative business. -/
def votingMeetingB (week : List (Nat × Bool)) : Option Nat :=
  ((week.filter (·.2)).getLast?).map (·.1)

theorem votingMeeting_readings_differ :
    votingMeetingA [(1, true), (3, false)] = some 3 ∧ votingMeetingB [(1, true), (3, false)] = some 1 := by
  decide

/-- The readings agree whenever the last meeting of the week has deliberative business. -/
theorem votingMeeting_readings_agree (w : List (Nat × Bool)) (d : Nat) :
    votingMeetingA (w ++ [(d, true)]) = votingMeetingB (w ++ [(d, true)]) := by
  simp [votingMeetingA, votingMeetingB, List.filter_append]

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 95 n.ºs 2–3 (vigor 1900-01-01).
Hour of the vote: 12h for a morning meeting, 18h for an afternoon one, unless the President, having heard
the Conferência de Líderes, fixed another hour announced at least one week (168 h) before the vote. -/
def votingHour (p : Period) (day : Nat) (alt : Option (Nat × Nat)) (conferenciaHeard : Bool) : Nat :=
  let dflt := match p with | .morning => 12 | .afternoon => 18
  match alt with
  | some (hh, announcedAt) =>
      if conferenciaHeard && announcedAt + 7 * 24 ≤ hourAt day hh then hh else dflt
  | none => dflt

/-! ## Art. 96 — voting script (guião) -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 96 n.º 1 (vigor 1900-01-01).
Latest absolute hour for distributing the guião: Wednesday 18h for Friday votes, otherwise 24 h before. -/
def guiaoDeadline (votingDay hh : Nat) : Nat :=
  if weekday votingDay = 4 then hourAt (votingDay - 2) 18 else hourAt votingDay hh - 24

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 96 n.º 2 (vigor 1900-01-01).
After the deadline the guião may be altered only if no parliamentary group objects. -/
def guiaoAlterable (now deadline : Nat) (someGroupObjects : Bool) : Bool :=
  now ≤ deadline || !someGroupObjects

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 96 n.º 4 (vigor 1900-01-01);
art. 151 n.º 3 (vigor 1900-01-01). Requests to split points and avocação requests: until 18h of the eve. -/
def eveDeadline (votingDay : Nat) : Nat := hourAt (votingDay - 1) 18

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 96 n.º 5 (vigor 1900-01-01).
After an avocação request, amendments must enter by the start of the voting plenary session. -/
def amendmentAfterAvocacaoTimely (submittedAt sessionStart : Nat) : Bool := submittedAt ≤ sessionStart

/-- For Friday votes the Wednesday rule is always stricter than a 24-hour rule would be. -/
theorem friday_rule_stricter (d hh : Nat) (hf : weekday d = 4) (h2 : 2 ≤ d) :
    guiaoDeadline d hh < hourAt d hh - 24 := by
  simp only [guiaoDeadline, hf, if_true, hourAt]
  have : (d - 2) * 24 + 48 = d * 24 := by
    have : d = (d - 2) + 2 := by omega
    rw [this]; simp [Nat.add_mul]
  omega

/-- A request made at the very end of the eve window (n.º 4) never comes before the guião deadline
(n.º 1), for votes at 12h or 18h on any day (equal only for an 18h vote on a day other than Friday). -/
theorem timely_request_after_guiao_deadline (d hh : Nat) (h2 : 2 ≤ d) (hh12 : 12 ≤ hh) (hh18 : hh ≤ 18) :
    guiaoDeadline d hh ≤ eveDeadline d := by
  simp only [guiaoDeadline, eveDeadline, hourAt]
  have e1 : (d - 1) * 24 + 24 = d * 24 := by
    have : d = (d - 1) + 1 := by omega
    rw [this]; simp [Nat.add_mul]
  have e2 : (d - 2) * 24 + 24 = (d - 1) * 24 := by
    have : d - 1 = (d - 2) + 1 := by omega
    rw [this]; simp [Nat.add_mul]
  split <;> omega

/-! ## Art. 98 — nominal and counted votes -/

inductive Matter
  | warPeace | siegeEmergency | presidentAccusation | amnesty | vetoReappraisal | other
  deriving DecidableEq, Repr

/-- Matters of art. 98 n.º 1 a)–e). -/
def nominalMatter : Matter → Bool
  | .other => false
  | _ => true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 98 n.º 6 (vigor 1900-01-01).
Requests under n.ºs 1, 2 and 4 are made in the Conferência de Líderes or at least 24 h in advance. -/
def requestTimely98 (atConferencia : Bool) (submittedAt voteAt : Nat) : Bool :=
  atConferencia || submittedAt + 24 ≤ voteAt

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 98 n.ºs 1–2 (vigor 1900-01-01).
Nominal vote: on request of 1/10 of the Deputies for the matters of n.º 1, or on any matter if the Assembly
or the Conferência de Líderes so decides. -/
def nominalVote (E requesters : Nat) (m : Matter) (assemblyOrCLDecided timely : Bool) : Bool :=
  timely && ((nominalMatter m && decide (10 * requesters ≥ E)) || assemblyOrCLDecided)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 94 n.º 4 (vigor 1900-01-01).
Where the Constitution requires a qualified majority, the vote is also electronic. -/
def electronicForQualified (qualifiedRequired : Bool) : Bool := qualifiedRequired

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 98 n.º 4 (vigor 1900-01-01).
Electronic count: qualified-majority votes, cases preset by the Conferência de Líderes, or an Assembly
decision on request of at least 1/10 of the Deputies. -/
def countedVote (E requesters : Nat) (qualifiedRequired clPreset assemblyDecides timely : Bool) : Bool :=
  electronicForQualified qualifiedRequired || (timely && (clPreset ||
    (assemblyDecides && decide (10 * requesters ≥ E))))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 98 n.º 7 (vigor 1900-01-01).
A decided nominal/electronic vote is moved to the next regimental voting day if any group so requires. -/
def nominalVoteDay (scheduled next : Nat) (someGroupRequestsPostponement : Bool) : Nat :=
  if someGroupRequestsPostponement then next else scheduled

/-- With 230 Deputies in office, 23 requesters are needed and suffice for an n.º 1 nominal vote. -/
theorem nominal_requesters_230 (r : Nat) :
    nominalVote 230 r .amnesty false true = true ↔ 23 ≤ r := by
  simp [nominalVote, nominalMatter]; omega

/-! ## Art. 100-B — interruption -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 100-B (vigor 1900-01-01).
A group may interrupt the proceedings once per meeting for at most 15 minutes. -/
def interruptionAllowed (usedThisMeeting : Bool) (minutes : Nat) : Bool :=
  !usedThisMeeting && minutes ≤ 15

/-- Total interruption time in one meeting is at most 15 minutes per group. -/
theorem interruptions_bounded (uses : List Nat)
    (h : ∀ m ∈ uses, interruptionAllowed false m = true) : uses.sum ≤ 15 * uses.length := by
  induction uses with
  | nil => simp
  | cons x xs ih =>
    have hx := h x (by simp)
    simp [interruptionAllowed] at hx
    have := ih (fun m hm => h m (by simp [hm]))
    simp [List.sum_cons, List.length_cons]; omega

/-! ## Art. 104 — parliamentary hearings -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 104 n.º 4 (vigor 1900-01-01).
A potestative right cannot be used more than twice in a row for the same member of Government.
`history` lists the previous targets, most recent first. -/
def potestativeAllowed (history : List Nat) (member : Nat) : Bool :=
  match history with
  | a :: b :: _ => !(a == member && b == member)
  | _ => true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 104 n.º 5 (vigor 1900-01-01).
Each minister must be heard by the standing committees at least four times per legislative session,
the budget hearing included. -/
def ministerHearingsOK (hearings : Nat) : Bool := 4 ≤ hearings

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 104 n.ºs 7 e 9 (vigor 1900-01-01).
Opening statement ≤ 15 min; second-round individual questions ≤ 2 min; the minister's answer time to each
questioner equals that questioner's time. -/
structure Hearing where
  openingMin : Nat
  secondRoundMin : List Nat
  deriving Repr

def hearingTimesOK (h : Hearing) : Bool :=
  h.openingMin ≤ 15 && h.secondRoundMin.all (· ≤ 2)

def ministerAnswerTime (questionerTime : Nat) : Nat := questionerTime

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 104 n.º 11 (vigor 1900-01-01).
A potestative right / approved request for a minister's hearing in the 15 days before a regimental hearing
adds an extra round to that hearing (requesting party first). Days are day indices. -/
def extraRound (requestDay hearingDay : Nat) : Bool :=
  requestDay < hearingDay && hearingDay ≤ requestDay + 15

/-- Three consecutive uses for the same member are never allowed. -/
theorem no_third_consecutive (m : Nat) (rest : List Nat) :
    potestativeAllowed (m :: m :: rest) m = false := by
  simp [potestativeAllowed]

/-! ## Art. 108 n.º 2 and art. 118 n.º 2 -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 108 n.º 2 (vigor 1900-01-01).
First-session activity plan and budget proposal within 15 days of the committee's installation. -/
def firstPlanTimely (installDay day : Nat) : Bool := day ≤ installDay + 15

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 118 n.ºs 1–2 (vigor 1900-01-01).
Initiative only by Deputies; once a revision project is filed, others must be filed within 30 days. -/
def revisionProjectAdmissible (byDeputies : Bool) (firstDay day : Nat) : Bool :=
  byDeputies && day ≤ firstDay + 30

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 118 n.º 2 (vigor 1900-01-01).
The Comissão Eventual de Revisão Constitucional is constituted once the 30-day period ends. -/
def revisionCommissionDay (firstDay : Nat) : Nat := firstDay + 30 + 1

/-! ## Art. 124 — formal requirements -/

structure BillForm where
  inArticles : Bool
  hasDesignation : Bool
  hasJustification : Bool
  fromRegionalAssembly : Bool
  deriving Repr

inductive Admission
  | admitted
  | notAdmitted
  /-- to be remedied within the given number of days (`none`: period fixed by the President). -/
  | remedy (days : Option Nat)
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 124 n.ºs 1, 5 e 6 (vigor 1900-01-01).
No articles ⇒ not admitted; missing designation or justification ⇒ remedy within 5 days (regional
assembly proposals: within the period fixed by the President). -/
def admission (b : BillForm) : Admission :=
  if !b.inArticles then .notAdmitted
  else if !b.hasDesignation || !b.hasJustification then
    .remedy (if b.fromRegionalAssembly then none else some 5)
  else .admitted

/-! ## Art. 125 — admission deadlines -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 125 n.ºs 2–3 (vigor 1900-01-01).
Admissibility note within 2 business days of entry; non-admission communicated within 2 business days of
receipt of the note. -/
def admissionTimely (isBD : Nat → Bool) (entry noteDay commDay : Nat) : Bool :=
  withinBD isBD entry 2 noteDay && withinBD isBD noteDay 2 commDay

/-! ## Art. 126 — appeal against admission -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 126 n.º 2 (vigor 1900-01-01).
Any Deputy may appeal, in writing and with reasons, until the end of the next meeting. -/
def appealTimely (written reasoned : Bool) (filedAt nextMeetingEnd : Nat) : Bool :=
  written && reasoned && filedAt ≤ nextMeetingEnd

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 126 n.ºs 3–4 (vigor 1900-01-01).
The committee has 48 h; the appeal is scheduled for the first plenary meeting after that period
(`meetings`: start hours of plenary meetings, ascending). -/
def appealPlenary (meetings : List Nat) (sentToCommittee : Nat) : Option Nat :=
  meetings.find? (fun m => sentToCommittee + 48 < m)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 126 n.º 5 (vigor 1900-01-01).
Each group speaks at most 4 minutes, unless the Conferência de Líderes raises the times. -/
def appealSpeakingCap (clRaise : Option Nat) : Nat := max 4 (clRaise.getD 4)

/-! ## Arts. 128 and 148 — substitution of text; resolution voting -/

inductive SubstOutcome | onTime | votedNextWeek | notProvided
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128 n.º 2 (vigor 1900-01-01);
art. 148 n.ºs 1–2 (vigor 1900-01-01). Substitution up to 48 h before the discussion; later, but before the
discussion ends, the vote moves to the next week's regimental votes. -/
def substitutionOutcome (substAt discussionStart discussionEnd : Nat) : SubstOutcome :=
  if substAt + 48 ≤ discussionStart then .onTime
  else if substAt < discussionEnd then .votedNextWeek
  else .notProvided

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128 n.º 3 (vigor 1900-01-01).
Committee discussion of a draft resolution requires its author's consent. -/
def resolutionInCommitteeAgenda (authorConsents : Bool) : Bool := authorConsents

inductive ResolutionVoting
  | single (byPoints : Bool)
  | generalityThenCommittee
  | otherRules
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128 n.ºs 5, 6 e 9 (vigor 1900-01-01).
One resolution on the topic: voted (by points if a group / sole Deputy asks); several with related object:
generality vote, approved ones go to committee. Conventions / specially regulated resolutions excluded. -/
def resolutionVoting (excluded : Bool) (affineCount : Nat) (pointsRequested : Bool) : ResolutionVoting :=
  if excluded then .otherRules
  else if 2 ≤ affineCount then .generalityThenCommittee
  else .single pointsRequested

/-! ## Art. 128-A — urgency -/

inductive Initiator
  | deputy | group | government
  /-- a regional legislative assembly; `own`: the bill is its own proposta de lei -/
  | regionalAssembly (own : Bool)
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128-A n.º 2 (vigor 1900-01-01).
Who may ask for urgency; regional assemblies only for their own propostas de lei. -/
def mayRequestUrgency : Initiator → Bool
  | .regionalAssembly own => own
  | _ => true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128-A n.º 5 a) (vigor 1900-01-01).
Committee examination period under urgency, absent a specific determination: at most 4 days. -/
def urgencyCommitteeDays (determined : Option Nat) : Nat := determined.getD 4

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 128-A n.º 5 b) (vigor 1900-01-01).
Final drafting under urgency: 2 days, or 1 in case of special urgency, absent a determination. -/
def urgencyFinalDraftDays (determined : Option Nat) (special : Bool) : Nat :=
  determined.getD (if special then 1 else 2)

/-! ## Arts. 130, 131, 138 — committee stage -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 130 a)–b) (vigor 1900-01-01).
A committee contests the distribution within 5 business days of the communication (committee seized) or
10 business days of the announcement (other committee). -/
def distributionObjectionTimely (isBD : Nat → Bool) (seized : Bool) (start day : Nat) : Bool :=
  withinBD isBD start (if seized then 5 else 10) day

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 131 n.º 3 (vigor 1900-01-01).
Technical note sent within 15 days of the committee being notified of the referral. -/
def notaTecnicaDeadline (referralDay : Nat) : Nat := referralDay + 15

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 138 n.ºs 1–3 (vigor 1900-01-01).
Committee report within 30 days of referral, extendable by 30 days by the President on the committee's
request; failure to approve it does not stop the procedure (hence no blocking output). -/
def reportDeadline (referralDay : Nat) (extended : Bool) : Nat :=
  referralDay + 30 + (if extended then 30 else 0)

theorem urgency_committee_shorter_than_nota_tecnica (r : Nat) :
    r + urgencyCommitteeDays none < notaTecnicaDeadline r ∧ notaTecnicaDeadline r < reportDeadline r false := by
  simp [urgencyCommitteeDays, notaTecnicaDeadline, reportDeadline]

/-! ## Art. 144 — prior knowledge -/

inductive Matter144 | warPeace | siegeEmergency | ordinary
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 144 n.ºs 2–3 (vigor 1900-01-01).
Publication lead in hours: 5 days, or — urgency, 2/3 of the Conferência weighted by Deputies represented —
the reduced lead, never below 48 h. -/
def publicationLead (reduced : Option Nat) (clFavour clTotal : Nat) : Nat :=
  match reduced with
  | some h => if 3 * clFavour ≥ 2 * clTotal ∧ 48 ≤ h ∧ h < 5 * 24 then h else 5 * 24
  | none => 5 * 24

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 144 n.ºs 1, 4 e 5 (vigor 1900-01-01).
A bill may be debated in plenary if distributed and either published with the required lead, or the
Conferência reached consensus to waive deadlines, or it concerns war/peace or states of exception. -/
def mayDebateInPlenary (m : Matter144) (distributed : Bool) (publishedAt debateAt : Nat)
    (reduced : Option Nat) (clFavour clTotal : Nat) (clConsensus : Bool) : Bool :=
  distributed && (m != .ordinary || clConsensus ||
    publishedAt + publicationLead reduced clFavour clTotal ≤ debateAt)

theorem publicationLead_ge_48 (r : Option Nat) (f t : Nat) : 48 ≤ publicationLead r f t := by
  unfold publicationLead; split
  · split <;> omega
  · omega

theorem undistributed_never_debated (m : Matter144) (pa da : Nat) (r : Option Nat) (f t : Nat) (c : Bool) :
    mayDebateInPlenary m false pa da r f t c = false := by simp [mayDebateInPlenary]

/-! ## Art. 150 — specialty stage -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 150 n.ºs 2, 5 e 6 (vigor 1900-01-01).
Specialty discussion and vote within 90 days of referral, unless the President fixed another period;
`extension`: further days granted by the President. -/
def specialtyDeadline (referralDay : Nat) (fixed : Option Nat) (extension : Nat) : Nat :=
  referralDay + fixed.getD 90 + extension

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 150 n.º 3 (vigor 1900-01-01).
For bills by Deputies or groups, the specialty stage may start only with the author's agreement or 45
days after referral. -/
def specialtyMayStart (byDeputies authorAgrees : Bool) (referralDay day : Nat) : Bool :=
  !byDeputies || authorAgrees || referralDay + 45 ≤ day

/-- Without the author's agreement the default specialty window is days 45–90: exactly half. -/
theorem specialty_window_half (r d : Nat) :
    (specialtyMayStart true false r d = true ∧ d ≤ specialtyDeadline r none 0) ↔ r + 45 ≤ d ∧ d ≤ r + 90 := by
  simp [specialtyMayStart, specialtyDeadline]

/-! ## Art. 151 — avocação -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 151 n.ºs 2–3 (vigor 1900-01-01).
Request by at least 10 Deputies or a group, entered by 18h of the day before the votes. -/
def avocacaoValid (deputies : Nat) (byGroup : Bool) (submittedAt votingDay : Nat) : Bool :=
  (byGroup || 10 ≤ deputies) && submittedAt ≤ eveDeadline votingDay

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 151 n.º 4 (vigor 1900-01-01).
After full rejection in committee, without an avocação request within 8 days of the committee vote the
initiative is definitively rejected (a late request is treated as no request). -/
def definitivelyRejected (fullRejection : Bool) (committeeVoteDay : Nat) (requestDay : Option Nat) : Bool :=
  fullRejection && match requestDay with
    | none => true
    | some d => committeeVoteDay + 8 < d

/-! ## Arts. 156–157 — final drafting and complaints -/

/-- "Sem votos contra". -/
def noVotesAgainst (against : Nat) : Bool := against == 0

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 156 n.ºs 2, 3 e 5 (vigor 1900-01-01).
Final drafting period (fixed by the Assembly/President, default 5 days); the committee decides without
votes against; the stage may be waived by a plenary decision without votes against. -/
def finalDraftDays (fixed : Option Nat) : Nat := fixed.getD 5

def finalDraftAdopted (committeeAgainst : Nat) : Bool := noVotesAgainst committeeAgainst

def finalDraftWaived (plenaryAgainst : Nat) : Bool := noVotesAgainst plenaryAgainst

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 157 n.ºs 1–3 (vigor 1900-01-01).
Complaints until the 3rd business day after publication (period removable/shortenable by a plenary decision
without votes against, `shortened`); the President decides within 24 h. -/
def complaintTimely (isBD : Nat → Bool) (publicationDay day : Nat) (shortened : Option Nat) : Bool :=
  withinBD isBD publicationDay (shortened.getD 3) day

def complaintDecisionTimely (complaintAt decisionAt : Nat) : Bool := decisionAt ≤ complaintAt + 24

theorem urgency_final_draft_shorter (special : Bool) :
    urgencyFinalDraftDays none special < finalDraftDays none := by
  cases special <;> decide

/-- "Sem votos contra" vs absolute majority of Deputies in office: neither implies the other. -/
theorem noVotesAgainst_incomparable_absEff :
    (noVotesAgainst 0 = true ∧ ¬ absEff 230 1) ∧ (noVotesAgainst 1 = false ∧ absEff 230 229) := by
  decide

/-! ## Arts. 160–161, 163 — reappraisal after a veto -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 160 n.º 1 (vigor 1900-01-01).
Reappraisal from the 15th day after receipt of the veto message, at a meeting set by the President on his
own initiative or that of 1/10 of the Deputies. -/
def reappraisalOK (receiptDay day : Nat) (presidentInitiative : Bool) (E requesters : Nat) : Bool :=
  receiptDay + 15 ≤ day && (presidentInitiative || decide (10 * requesters ≥ E))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 160 n.ºs 2 e 4 (vigor 1900-01-01).
Speakers: one author and one Deputy per group, once each; with amendments only the amended articles are
voted. -/
def reappraisalSpeakers (groups : Nat) : Nat := 1 + groups

def articlesVoted (all amended : List Nat) : List Nat := if amended.isEmpty then all else amended

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 136 n.ºs 2–3
(vigor 1997-10-05). Confirmation majority: absolute majority of Deputies in office, or 2/3 of those present
provided it exceeds that, for organic laws and the matters of n.º 3 (`reinforced`). -/
def vetoConfirmed (reinforced : Bool) (E p f : Nat) : Prop :=
  if reinforced then qualified E p f else absEff E f

inductive VetoOutcome | confirmed | amended | notConfirmed
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 161 n.ºs 1–3 (vigor 1900-01-01).
Confirmed: sent for promulgation within 8 days of receipt; amended: new decree sent for promulgation
(no special period); not confirmed: the initiative cannot be renewed in the same session. -/
def promulgationPeriod : VetoOutcome → Option Nat
  | .confirmed => some 8
  | _ => none

def renewableSameSession : VetoOutcome → Bool
  | .notConfirmed => false
  | _ => true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 163 n.ºs 1–2 (vigor 1900-01-01).
After a veto for unconstitutionality the decree goes to promulgation if the unconstitutional norms are
removed, if it is confirmed by 2/3 of those present exceeding the absolute majority in office, or (as a new
decree) if amended. -/
def sentAfterUnconstVeto (expurgated amended : Bool) (E p f : Nat) : Prop :=
  expurgated ∨ amended ∨ qualified E p f

/-- Confirmation under art. 163 always meets the ordinary art. 136 n.º 2 majority; the converse fails. -/
theorem confirm163_stronger (E p f : Nat) :
    sentAfterUnconstVeto false false E p f → vetoConfirmed false E p f := by
  intro h
  simp [sentAfterUnconstVeto] at h
  simpa [vetoConfirmed] using h.2

theorem confirm163_strictly_stronger :
    vetoConfirmed false 230 230 116 ∧ ¬ sentAfterUnconstVeto false false 230 230 116 := by
  refine ⟨by simp [vetoConfirmed, absEff], ?_⟩
  simp [sentAfterUnconstVeto, qualified, twoThirdsPresent]

end Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P026
