import Law.Common
import Law.Profissoes.Ordens
import Law.Majorias.Votes

/-!
# Lei n.º 117/2015 (Estatuto da Ordem dos Médicos) — batch 023

## Articles formalized
* `anexo` (Estatuto): arts. 55, 56, 57, 62, 64-C, 66, 73, 76-A, 95, 99, 110-B, 114, 117, 119, 125, 141,
  145, 148, 154, 155, 156, 156-A, 160.
* `anexo2` (disciplinary rules): art. 6 (limitation of disciplinary proceedings).
Triaged: none.

## Modelling choices and readings
* Day periods are abstract day indices (ℕ); the statute does not say whether they are calendar or
  working days except in art. 99 ("dias úteis"), where the indices count working days. Art. 56 uses
  hours (the 48-hour notice), with day = hour / 24. Calendar deadlines (arts. 154, 160) use `Law.Date`.
* Art. 56 n.º 2: "um terço dos membros" = 3·signers ≥ members; the number of members of the conselho
  nacional is a parameter (it is set in another article, not read here).
* Art. 57: "maioria" = more votes for than against. A secret-ballot tie goes to an immediate revote,
  then to the next meeting, then to a nominal (open) vote, where the casting vote of n.º 2 applies.
* Art. 62 n.º 1 c): "por maioria absoluta" of the twelve members of a) and b) (`Votes.absEff 12`).
  N.º 4: the president is chosen "de entre os não médicos": modelled as members of b) or c); whether
  the provedor (member by inerência, without vote) is eligible is left as an input.
* Art. 66 n.º 1: size = ⌊doctors / 1500⌋, plus one if even, at least 7; non-inscribed members at least
  one third (3·ni ≥ size). N.º 2: the three suplentes are "médicos".
* Arts. 95 b) and 156 n.º 1 b): 2 % = 2000 milli-percent (`Rate`), compared exactly in cents.
* Art. 125 n.º 4: shortfall of training in months against the Portuguese requirement; "substancialmente
  diferentes" is a Boolean input.
* Art. 145 n.º 6: "dois terços dos votos de todos os membros" = `Ordens.osaeTwoThirds`.
* Art. 155 n.º 3: "maioria absoluta" read as of the members in office of the assembleia de
  representantes (`Votes.absEff`); art. 156-A n.º 2: two thirds of the members present.
* `anexo2` art. 6: periods in months (5 years = 60, 1 year = 12); n.º 9 "prazo normal ... acrescido de
  metade" read as the period applicable under n.ºs 1–2 (`normalPeriod`), measured from the start and net
  of suspension time; interruptions (n.º 8) restart the ordinary period from the notification.

## Findings
* `cdr_minimal_composition_broken_by_replacement`: depends on the reading. Art. 66 n.º 1 requires
  «no mínimo um terço» of the conselho disciplinar regional to be personalities not inscribed in the
  Order, and n.º 2 has the lists name «como suplentes, três médicos, para a substituição de algum
  dos membros, em caso de morte, incapacidade ou renúncia». n.º 5 makes the election guarantee both
  kinds of members, but says nothing on the suplentes; art. 15 n.º 1 only fixes their number in
  general.
  - The three doctors replace any member: for every region size, if the list elected exactly the
    minimum third of non-inscribed members, the replacement of any one of them by a suplente leaves
    the council below the one-third floor.
  - The three doctors replace only the members who are doctors, since the floor of n.º 1 must still
    be met. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 148 is the rule of Lei 2/2013 art. 21 n.º 5 (`binding148_iff_lapp`), but with "membros efetivos
  inscritos" as base where the framework says "membros da associação".
* Art. 62: with all 15 voting members voting for or against, a tie is impossible
  (`supervision_full_vote_no_tie`); the casting vote of n.º 5 only matters with absences or abstentions.
  The six members of a) alone cannot co-opt the members of c) (`doctors_alone_cannot_coopt`).
* Art. 66 n.º 2 (three suplentes) departs from the 30 % rule of art. 15 n.º 1 for councils above
  ten members (`cdr_suplentes_below_general_rule`); art. 15 n.º 1 itself admits "disposição legal
  expressa em contrário".
* Art. 99 n.º 3 gives the hearing period only a floor ("não inferior a 10 dias úteis") and the tacit
  acceptance of n.º 4 runs only after the hearing, so the time to a final refusal has no upper bound
  (`refusal_delay_unbounded`).
* Art. 125 n.º 4 b) second limb and c) overlap when the shortfall is under a year and the subjects are
  substantially different (`jury_outcomes_overlap`); the jury's opinion decides.
* Art. 145 n.º 7 lets the incapacity deliberation proceed without the interessado's experts, so the
  commission of n.º 3 b) may have three members instead of five (`commission_without_interessado`).
* Arts. 95 b) and 156 n.º 1 b): if each region pays 2 % of its quotas, the 2 % national floor of art.
  95 b) is met (`regional_floor_implies_national_floor`), unless the two are read as cumulative.
* `anexo2` art. 6 n.º 9: read with the fixed 5-year period, the cap (90 months) would cut short a
  longer criminal period admitted by n.º 2 (`cap_readings_differ`); the reading adopted avoids that.
* Art. 73 n.º 3 has the minister ask the Order for a revision of programmes the minister defines
  (n.º 1); modelled as a ground that makes the revision due at any time.

## Left out
Lists of competences and revenues (arts. 64-C n.º 1, 76-A n.º 2, 155 n.º 1, 156 n.ºs 2–3), duties
other than art. 141 f), art. 114 n.ºs 1–2 (reference to Lei 9/2009), art. 145 n.ºs 4–5, 8–9, 12–13
(procedure), art. 160 n.ºs 2–3 (information on request), art. 66 n.ºs 4–6, art. 62 n.ºs 2 and 6.
-/

namespace Law.Acts.Lei_117_2015.P023

open Law

/-! ## Art. 55 — ordinary meetings of the conselho nacional -/

/-- Source: Lei 117/2015 [anexo] art. 55 n.º 1 (vigor 2024-04-01). Convocation by the bastonário with
agenda and documents, at least five days before the meeting (day indices). -/
def ordinaryConvocationOk (byBastonario agenda documents : Bool) (convDay meetDay : Nat) : Prop :=
  byBastonario = true ∧ agenda = true ∧ documents = true ∧ convDay + 5 ≤ meetDay

/-- Source: Lei 117/2015 [anexo] art. 55 n.º 2 (vigor 2024-04-01). Any regional council may request
the inclusion of items in the agenda (no other body is given the right here). -/
def mayRequestAgendaItem (isRegionalCouncil : Bool) : Bool := isRegionalCouncil

/-! ## Art. 56 — extraordinary meetings -/

/-- Source: Lei 117/2015 [anexo] art. 56 n.º 2 (vigor 2024-04-01). The president must convene when a
regional council asks in writing, or when at least one third of the members ask in writing stating
the subject. -/
def mustConveneExtraordinary (members signers : Nat) (regionalCouncilWritten membersWritten
    subjectStated : Bool) : Prop :=
  regionalCouncilWritten = true ∨
    (membersWritten = true ∧ subjectStated = true ∧ 3 * signers ≥ members)

/-- Source: Lei 117/2015 [anexo] art. 56 n.ºs 3–4 (vigor 2024-04-01). The meeting is set for one of the
15 days following the request, convened at least 48 hours ahead, with the subjects expressly listed.
Times in hours; day = hour / 24. -/
def extraordinaryConvocationOk (reqH convH meetH : Nat) (subjectsListed : Bool) : Prop :=
  reqH ≤ convH ∧ reqH / 24 < meetH / 24 ∧ meetH / 24 ≤ reqH / 24 + 15 ∧ convH + 48 ≤ meetH ∧
    subjectsListed = true

/-- The two constraints of n.º 3 are always jointly satisfiable: convening at once for the third day
after the request works. -/
theorem extraordinary_always_feasible (reqH : Nat) :
    extraordinaryConvocationOk reqH reqH ((reqH / 24 + 3) * 24) true := by
  unfold extraordinaryConvocationOk
  refine ⟨Nat.le_refl _, ?_, ?_, ?_, rfl⟩ <;> omega

/-- An extraordinary meeting cannot be held on the day of the request, even with 48 hours' notice
already given before it. -/
theorem extraordinary_not_same_day (reqH convH meetH : Nat) (s : Bool)
    (h : extraordinaryConvocationOk reqH convH meetH s) : reqH < meetH := by
  unfold extraordinaryConvocationOk at h; omega

/-! ## Art. 57 — deliberations of the conselho nacional -/

/-- Source: Lei 117/2015 [anexo] art. 57 n.ºs 1–2 (vigor 2024-04-01). Open vote: majority; on a tie the
president's side prevails (casting vote). -/
def openVoteApproves (fav agst : Nat) (presidentFavours : Bool) : Bool :=
  if agst < fav then true else if fav < agst then false else presidentFavours

/-- Outcome of a secret-ballot round. -/
inductive SecretOutcome
  | approved | rejected | immediateRevote | adjournToNextMeeting | nominalVote
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 57 n.ºs 2–3 (vigor 2024-04-01). Secret ballot: no casting vote.
Round 0 = first vote; round 1 = immediate revote; round 2 = first vote of the next meeting; a tie in
round 2 leads to a nominal vote. -/
def secretRound (round fav agst : Nat) : SecretOutcome :=
  if agst < fav then .approved
  else if fav < agst then .rejected
  else match round with
    | 0 => .immediateRevote
    | 1 => .adjournToNextMeeting
    | _ => .nominalVote

/-- Source: Lei 117/2015 [anexo] art. 57 n.º 1 (vigor 2024-04-01). Appeal to the conselho de
supervisão, with suspensive effect, needs two defeated members. -/
def appealAllowed (defeatedAppellants : Nat) : Prop := 2 ≤ defeatedAppellants

/-- A secret-ballot tie never yields a decision in the first two rounds and never uses the casting
vote; the nominal vote of n.º 3 is open, so the casting vote decides it. -/
theorem secret_tie_path (k : Nat) :
    secretRound 0 k k = .immediateRevote ∧ secretRound 1 k k = .adjournToNextMeeting ∧
      secretRound 2 k k = .nominalVote ∧ openVoteApproves k k true = true ∧
      openVoteApproves k k false = false := by
  simp [secretRound, openVoteApproves]

/-! ## Art. 62 — conselho de supervisão -/

/-- Groups of members of the conselho de supervisão. -/
inductive SupGroup
  | provedor | doctorA | academicB | meritC
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 62 n.º 1 (vigor 2024-04-01). Seats per group: provedor plus
6 + 6 + 3. -/
def supSeats : SupGroup → Nat
  | .provedor => 1 | .doctorA => 6 | .academicB => 6 | .meritC => 3

/-- Source: Lei 117/2015 [anexo] art. 62 n.º 3 (vigor 2024-04-01). The provedor has no vote. -/
def supVotes (g : SupGroup) : Bool := g != .provedor

/-- Number of voting members (n.ºs 1 and 3). -/
def supVotingMembers : Nat :=
  [SupGroup.provedor, .doctorA, .academicB, .meritC].foldl
    (fun acc g => if supVotes g then acc + supSeats g else acc) 0

/-- Source: Lei 117/2015 [anexo] art. 62 n.º 1 c) (vigor 2024-04-01). The three members of c) are
co-opted by an absolute majority of the twelve members of a) and b), by secret vote. -/
def cooptationOk (fav : Nat) (secret : Bool) : Prop := Majorias.Votes.absEff 12 fav ∧ secret = true

/-- Source: Lei 117/2015 [anexo] art. 62 n.º 4 (vigor 2024-04-01). The president is elected from
among the non-doctors; the provedor's eligibility is an input. -/
def presidentEligible (provedorEligible : Bool) : SupGroup → Bool
  | .doctorA => false
  | .academicB => true
  | .meritC => true
  | .provedor => provedorEligible

/-- Source: Lei 117/2015 [anexo] art. 62 n.º 5 (vigor 2024-04-01). Majority with the president's
casting vote on a tie. -/
def supervisionApproves (fav agst : Nat) (presidentFavours : Bool) : Bool :=
  openVoteApproves fav agst presidentFavours

theorem sup_voting_members : supVotingMembers = 15 := by decide

/-- The casting vote can only matter with absences or abstentions: a full vote of 15 cannot tie. -/
theorem supervision_full_vote_no_tie (fav agst : Nat) (h : fav + agst = supVotingMembers) :
    fav ≠ agst := by
  rw [sup_voting_members] at h; omega

/-- The six elected doctors alone cannot co-opt the members of c); seven of the twelve are needed. -/
theorem doctors_alone_cannot_coopt : ¬ cooptationOk 6 true ∧ cooptationOk 7 true := by
  unfold cooptationOk Majorias.Votes.absEff; decide

/-! ## Art. 64-C — conselho nacional de disciplina -/

/-- Source: Lei 117/2015 [anexo] art. 64-C n.º 2 (vigor 2024-04-01). Appeals are limited to the
legality of the decision. -/
def appealGroundAdmissible (isLegalityQuestion : Bool) : Bool := isLegalityQuestion

/-- Source: Lei 117/2015 [anexo] art. 64-C n.º 3 (vigor 2024-04-01). Appeals are mandatory and
suspensive and must be decided within 45 days, failing which they are tacitly rejected. -/
def appealTacitlyRejected (filedDay : Nat) (decidedDay : Option Nat) (today : Nat) : Prop :=
  filedDay + 45 < today ∧ ∀ d, decidedDay = some d → filedDay + 45 < d

/-- Source: Lei 117/2015 [anexo] art. 64-C n.º 3 (vigor 2024-04-01). While an appeal is pending the
regional decision cannot be enforced (suspensive effect). -/
def regionalDecisionEnforceable (appealPending : Bool) : Bool := !appealPending

/-- A decision on day 45 or earlier prevents tacit rejection. -/
theorem timely_decision_no_tacit (f d t : Nat) (h : d ≤ f + 45) :
    ¬ appealTacitlyRejected f (some d) t := by
  intro ⟨_, h2⟩; have := h2 d rfl; omega

/-! ## Art. 66 — conselho disciplinar regional -/

/-- Source: Lei 117/2015 [anexo] art. 66 n.º 1 (vigor 2024-04-01). One member per 1500 doctors
inscribed in the region; one more if the number is even; at least seven. -/
def cdrSize (doctors : Nat) : Nat :=
  let k := doctors / 1500
  let k' := if k % 2 = 0 then k + 1 else k
  max 7 k'

/-- Source: Lei 117/2015 [anexo] art. 66 n.º 1 (vigor 2024-04-01). At least one third of the members
are non-inscribed personalities. -/
def cdrCompositionOk (doctors nonInscribed : Nat) : Prop :=
  nonInscribed ≤ cdrSize doctors ∧ 3 * nonInscribed ≥ cdrSize doctors

/-- Source: Lei 117/2015 [anexo] art. 66 n.º 2 (vigor 2024-04-01). The three suplentes are doctors:
replacing a member by a suplente lowers the count of non-inscribed members if the member replaced was
non-inscribed. -/
def nonInscribedAfterReplacement (nonInscribed : Nat) (replacedWasNonInscribed : Bool) : Nat :=
  if replacedWasNonInscribed then nonInscribed - 1 else nonInscribed

/-- Source: Lei 117/2015 [anexo] art. 66 n.º 2 (vigor 2024-04-01). Number of suplentes on each list. -/
def cdrSuplentes : Nat := 3

/-- Source: Lei 117/2015 [anexo] art. 15 n.º 1 (vigor 2024-04-01). General rule: lists carry
suplentes in the proportion of 30 % of the effective members (read as at least 30 %). -/
def generalSuplentesOk (effective suplentes : Nat) : Prop := 10 * suplentes ≥ 3 * effective

theorem cdrSize_odd (d : Nat) : cdrSize d % 2 = 1 := by
  unfold cdrSize; simp only []; split <;> omega

theorem cdrSize_ge_seven (d : Nat) : 7 ≤ cdrSize d := by
  unfold cdrSize; simp only []; split <;> omega

theorem cdrSize_monotone (a b : Nat) (h : a ≤ b) : cdrSize a ≤ cdrSize b := by
  unfold cdrSize; simp only []
  have : a / 1500 ≤ b / 1500 := Nat.div_le_div_right h
  split <;> split <;> omega

/-- Finding that depends on the reading: whatever the size of the region, a council elected with
exactly the minimum third of non-inscribed members falls below that minimum when one of them is
replaced by a suplente. If the three doctors replace only doctors, there is no defect. -/
theorem cdr_minimal_composition_broken_by_replacement (d : Nat) :
    let ni := (cdrSize d + 2) / 3
    cdrCompositionOk d ni ∧ ¬ cdrCompositionOk d (nonInscribedAfterReplacement ni true) := by
  have h7 := cdrSize_ge_seven d
  simp only [cdrCompositionOk, nonInscribedAfterReplacement, if_true]
  generalize cdrSize d = s at *
  omega

/-- Three suplentes meet the general 30 % rule only for councils of at most ten members, i.e. up to
the size reached with fewer than 15 000 doctors. -/
theorem cdr_suplentes_below_general_rule :
    generalSuplentesOk (cdrSize 0) cdrSuplentes ∧ ¬ generalSuplentesOk (cdrSize 15000) cdrSuplentes := by
  unfold generalSuplentesOk cdrSuplentes; decide

/-! ## Art. 73 — internship programmes -/

/-- Source: Lei 117/2015 [anexo] art. 73 n.ºs 1 and 3 (vigor 2024-04-01). Revision every five years,
or at any time on a reasoned request by the minister of health. -/
def programmeRevisionDue (lastRevisionYear year : Nat) (reasonedMinisterialRequest : Bool) : Prop :=
  lastRevisionYear + 5 ≤ year ∨ reasonedMinisterialRequest = true

/-- Source: Lei 117/2015 [anexo] art. 73 n.ºs 1–2 (vigor 2024-04-01). Programmes are defined and
approved by the minister of health after hearing the Order. -/
def programmeValid (approvedByMinister orderHeard : Bool) : Bool := approvedByMinister && orderHeard

/-! ## Art. 76-A — conselho nacional do médico interno -/

/-- Source: Lei 117/2015 [anexo] art. 76-A n.º 1 (vigor 2024-04-01). 18 doctors, 6 from each region
(one of them president). `perRegion` lists the members from each region. -/
def cnmiCompositionOk (perRegion : List Nat) : Prop :=
  (∀ x ∈ perRegion, x = 6) ∧ Profissoes.Ordens.sumL perRegion = 18

/-- Source: Lei 117/2015 [anexo] art. 76-A n.º 3 (vigor 2024-04-01). Elected by and from the interns,
by lists and simple majority: the list with more votes than every other wins. -/
def cnmiListWins (w : Nat) (others : List Nat) : Prop := ∀ o ∈ others, o < w

/-- The composition rule can be met only if the Order has exactly three regions. -/
theorem cnmi_needs_three_regions (l : List Nat) (h : cnmiCompositionOk l) : l.length = 3 := by
  obtain ⟨hall, hsum⟩ := h
  have : Profissoes.Ordens.sumL l = l.length * 6 := by
    have key : ∀ l : List Nat, (∀ x ∈ l, x = 6) → Profissoes.Ordens.sumL l = l.length * 6 := by
      intro l; induction l with
      | nil => intro _; rfl
      | cons a t ih =>
        intro hl
        simp only [Profissoes.Ordens.sumL, List.length_cons]
        rw [hl a (by simp), ih (fun x hx => hl x (by simp [hx]))]
        rw [Nat.succ_mul]; omega
    exact key l hall
  omega

/-! ## Arts. 95 and 156 — fundo de solidariedade and collection of quotas -/

/-- Source: Lei 117/2015 [anexo] art. 95 b) (vigor 1900-01-01). Minimum share of quotas effectively
collected going to the solidarity fund: 2 %. -/
def solidarityFloor : Rate := 2000

/-- Source: Lei 117/2015 [anexo] art. 95 b) (vigor 1900-01-01). The annual contribution decided by the
conselho nacional is never below 2 % of the quotas effectively collected. -/
def nationalContributionOk (quotasCollected contribution : Cents) : Prop :=
  contribution * 100000 ≥ quotasCollected * solidarityFloor

/-- Source: Lei 117/2015 [anexo] art. 156 n.º 1 b) (vigor 1900-01-01). Each region contributes at
least 2 % of the quotas it effectively collected to the solidarity fund. -/
def regionalContributionOk (quotasCollected contribution : Cents) : Prop :=
  contribution * 100000 ≥ quotasCollected * 2000

/-- Sum of the first / second components. -/
def sumFst : List (Cents × Cents) → Cents
  | [] => 0
  | p :: t => p.1 + sumFst t

def sumSnd : List (Cents × Cents) → Cents
  | [] => 0
  | p :: t => p.2 + sumSnd t

/-- If every region meets art. 156 n.º 1 b), the aggregate meets the floor of art. 95 b). -/
theorem regional_floor_implies_national_floor :
    ∀ l : List (Cents × Cents), (∀ p ∈ l, regionalContributionOk p.1 p.2) →
      nationalContributionOk (sumFst l) (sumSnd l) := by
  intro l; induction l with
  | nil => intro _; unfold nationalContributionOk solidarityFloor; simp [sumFst, sumSnd]
  | cons p t ih =>
    intro h
    have hp := h p (by simp)
    have ht := ih (fun q hq => h q (by simp [hq]))
    unfold nationalContributionOk solidarityFloor at *
    unfold regionalContributionOk at hp
    simp only [sumFst, sumSnd]
    unfold Cents at *
    rw [Int.add_mul, Int.add_mul]; omega

/-! ## Art. 99 — refusal of inscription -/

/-- Grounds on which a refusal may be based. -/
inductive RefusalGround
  | noLegalQualification | judicialInhibition | failedCommunicationTest | other
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 99 n.º 1 (vigor 2024-04-01). Only three grounds are lawful. -/
def refusalGroundLawful : RefusalGround → Bool
  | .other => false
  | _ => true

/-- Refusal procedure, in working days. `intentAt`: working days from the request to the notice of
the intention to refuse; `hearing`: period granted to the applicant; `finalNoticeAfterHearing`:
working days from the end of the hearing to the notice of the reasoned refusal. -/
structure RefusalProc where
  ground : RefusalGround
  intentAt : Option Nat
  hearing : Nat
  finalNoticeAfterHearing : Option Nat

/-- Source: Lei 117/2015 [anexo] art. 99 n.ºs 1–4 (vigor 2024-04-01). The refusal stands only if the
regional council pronounced within 20 working days, granted a hearing of at least 10 working days and
notified the reasoned decision within 10 working days after it, on a lawful ground; otherwise the
inscription is effective (n.º 2) or tacitly accepted (n.º 4). -/
def refusalStands (p : RefusalProc) : Prop :=
  refusalGroundLawful p.ground = true ∧ (∃ d, p.intentAt = some d ∧ d ≤ 20) ∧ 10 ≤ p.hearing ∧
    ∃ f, p.finalNoticeAfterHearing = some f ∧ f ≤ 10

/-- Source: Lei 117/2015 [anexo] art. 99 n.ºs 2 and 4 (vigor 2024-04-01). -/
def inscriptionAccepted (p : RefusalProc) : Prop := ¬ refusalStands p

/-- Total working days from request to the final refusal notice. -/
def refusalDay (p : RefusalProc) : Option Nat :=
  match p.intentAt, p.finalNoticeAfterHearing with
  | some d, some f => some (d + p.hearing + f)
  | _, _ => none

/-- No floor on the hearing's length means no ceiling on the time to a final refusal. -/
theorem refusal_delay_unbounded (N : Nat) : ∃ p, refusalStands p ∧ ∃ t, refusalDay p = some t ∧ N < t :=
  ⟨⟨.noLegalQualification, some 20, N + 10, some 10⟩,
    ⟨rfl, ⟨20, rfl, by omega⟩, show 10 ≤ N + 10 by omega, ⟨10, rfl, by omega⟩⟩, ⟨N + 40, by simp [refusalDay]; omega, by omega⟩⟩

/-- A refusal can never be notified earlier than 10 working days after the intention. -/
theorem refusal_not_before_hearing (p : RefusalProc) (h : refusalStands p) :
    ∃ d t, p.intentAt = some d ∧ refusalDay p = some t ∧ d + 10 ≤ t := by
  obtain ⟨_, ⟨d, hd, _⟩, hh, ⟨f, hf, _⟩⟩ := h
  exact ⟨d, d + p.hearing + f, hd, by simp [refusalDay, hd, hf], by omega⟩

/-! ## Art. 110-B — maximum duration of internships -/

/-- Source: Lei 117/2015 [anexo] art. 110-B (vigor 2024-04-01). At most 18 months, not renewable. -/
def stageOk (months : Nat) (renewed : Bool) : Prop := months ≤ 18 ∧ renewed = false

/-! ## Art. 114 — establishment -/

/-- Source: Lei 117/2015 [anexo] art. 114 n.º 3 (vigor 2024-04-01). If the fact arises after the
recognition request, the professional organisation must be identified within 60 days. -/
def organisationIdentifiedInTime (requestDay factDay idDay : Nat) : Prop :=
  requestDay < factDay → (factDay ≤ idDay ∧ idDay ≤ factDay + 60)

/-! ## Art. 117 — professional organisations of other Member States -/

/-- Source: Lei 117/2015 [anexo] art. 117 n.ºs 1–2 (vigor 2024-04-01). A permanent representation in
Portugal of an EU/EEA organisation of professionals equated to doctors is equated to a doctors'
company if the voting capital belongs mostly to the professionals and/or other such organisations, or,
without share capital, if they hold the majority of voting rights. -/
def equatedToDoctorsCompany (permanentRepPT euEea profsEquated hasShareCapital : Bool)
    (qualifyingVotingCapital totalVotingCapital qualifyingVotes totalVotes : Nat) : Prop :=
  permanentRepPT = true ∧ euEea = true ∧ profsEquated = true ∧
    (if hasShareCapital then 2 * qualifyingVotingCapital > totalVotingCapital
     else 2 * qualifyingVotes > totalVotes)

/-! ## Art. 119 — suspension of inscription -/

/-- Source: Lei 117/2015 [anexo] art. 119 n.ºs 1, 2 and 5 (vigor 2024-04-01). A voluntary suspension
needs a reasoned request with the cédula and quotas paid up to the date sought, for at least six
months unless a special justification is approved by the regional council. -/
def voluntarySuspensionGrantable (reasoned cedulaAttached quotasPaid : Bool) (months : Nat)
    (specialJustificationApproved : Bool) : Prop :=
  reasoned = true ∧ cedulaAttached = true ∧ quotasPaid = true ∧
    (6 ≤ months ∨ specialJustificationApproved = true)

/-- Source: Lei 117/2015 [anexo] art. 119 n.º 4 (vigor 2024-04-01). While suspended the doctor may not
practise and owes no quotas. -/
def maySuspendedPractise (suspended : Bool) : Bool := !suspended

/-- Source: Lei 117/2015 [anexo] art. 119 n.º 4 (vigor 2024-04-01). Quotas owed for `months` of which
`suspendedMonths` were under suspension. -/
def quotaMonthsOwed (months suspendedMonths : Nat) : Nat := months - suspendedMonths

/-- Source: Lei 117/2015 [anexo] art. 119 n.º 6 (vigor 2024-04-01). The suspension takes effect on
notification, unless the regional council gives it retroactive effect. -/
def suspensionEffectiveFrom (notifiedDay : Nat) (retroactiveDay : Option Nat) : Nat :=
  retroactiveDay.getD notifiedDay

/-! ## Art. 125 — inscription in the colleges of specialty -/

/-- Who decides the request. -/
inductive SpecialtyAssessor | regionalCouncil | nationalJury
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 125 n.ºs 1–2 (vigor 2024-04-01). Completed internship or an
automatically recognised title: regional council; otherwise a national jury. -/
def specialtyAssessor (internshipCompleted automaticRecognition : Bool) : SpecialtyAssessor :=
  if internshipCompleted || automaticRecognition then .regionalCouncil else .nationalJury

/-- Source: Lei 117/2015 [anexo] art. 125 n.º 4 b) (vigor 2024-04-01). Complementary internship:
shortfall of at least one year, or substantially different subjects. -/
def juryStageCase (shortfallMonths : Nat) (substantiallyDifferent : Bool) : Prop :=
  12 ≤ shortfallMonths ∨ substantiallyDifferent = true

/-- Source: Lei 117/2015 [anexo] art. 125 n.º 4 c) (vigor 2024-04-01). Specialty exam: shorter
training, but by less than a year. -/
def juryExamCase (shortfallMonths : Nat) : Prop := 0 < shortfallMonths ∧ shortfallMonths < 12

/-- Source: Lei 117/2015 [anexo] art. 125 n.º 4 a) (vigor 2024-04-01). Title granted when there are no
substantial differences (judgment input). -/
def juryGrantCase (noSubstantialDifferences : Bool) : Prop := noSubstantialDifferences = true

/-- Source: Lei 117/2015 [anexo] art. 125 n.ºs 6–8 (vigor 2024-04-01). After a refusal by the
conselho nacional, a favourable decision of the minister (alternative to the appeal to the conselho de
supervisão) makes the inscription mandatory. -/
def specialtyInscriptionAfterRefusal (supervisionAppealUpheld ministerFavourable : Bool) : Bool :=
  supervisionAppealUpheld || ministerFavourable

theorem jury_outcomes_overlap : ∃ m s, juryStageCase m s ∧ juryExamCase m :=
  ⟨6, true, Or.inr rfl, by unfold juryExamCase; omega⟩

/-- Every positive shortfall falls in b) or c). -/
theorem jury_shortfall_covered (m : Nat) (h : 0 < m) (s : Bool) :
    juryStageCase m s ∨ juryExamCase m := by
  unfold juryStageCase juryExamCase; omega

/-! ## Art. 141 — duties -/

/-- Source: Lei 117/2015 [anexo] art. 141 f) (vigor 2024-04-01). Addresses and any change affecting
identification or rights are communicated within 30 days. -/
def communicationOnTime (changeDay commDay : Nat) : Prop := changeDay ≤ commDay ∧ commDay ≤ changeDay + 30

/-! ## Art. 145 — capacity to practise -/

/-- Source: Lei 117/2015 [anexo] art. 145 n.ºs 3 b), 4 and 7 (vigor 2024-04-01). Expert commission:
two named by the regional council, two by the interessado (or legal representative), one by the
conselho nacional de disciplina; the interessado's refusal to name does not block the deliberation. -/
def commissionMembers (interessadoNames : Bool) : Nat := 2 + (if interessadoNames then 2 else 0) + 1

/-- Source: Lei 117/2015 [anexo] art. 145 n.º 3 (vigor 2024-04-01). Grounds for opening incapacity
proceedings. -/
def incapacityProceedingsOpen (judiciallyIncapable expertOpinionIncapable : Bool) : Bool :=
  judiciallyIncapable || expertOpinionIncapable

/-- Source: Lei 117/2015 [anexo] art. 145 n.º 6 (vigor 2024-04-01). Two thirds of the votes of all the
members of the conselho nacional de disciplina. -/
def incapacityDeclared (members fav : Nat) : Prop := Profissoes.Ordens.osaeTwoThirds fav members

/-- Source: Lei 117/2015 [anexo] art. 145 n.ºs 10–11 (vigor 2024-04-01). A totally impeded doctor may
seek reinscription after three years; it is granted only on proven dignity of conduct in the last
three years and complete recovery. -/
def reinscriptionGranted (totallyImpeded : Bool) (monthsSinceDecision : Nat)
    (dignityProven fullRecovery : Bool) : Prop :=
  totallyImpeded = true ∧ 36 ≤ monthsSinceDecision ∧ dignityProven = true ∧ fullRecovery = true

theorem commission_without_interessado :
    commissionMembers true = 5 ∧ commissionMembers false = 3 := by decide

/-! ## Art. 148 — internal referendum -/

/-- Source: Lei 117/2015 [anexo] art. 148 (vigor 2024-04-01). Binding if more than half of the
effective inscribed members vote, or if the proposal gets more than 66 % with participation above
40 %. `m` members, `v` voters, `y` yes votes. -/
def binding148 (m v y : Nat) : Prop := 2 * v > m ∨ (100 * y > 66 * v ∧ 100 * v > 40 * m)

theorem binding148_iff_lapp (m v y : Nat) : binding148 m v y ↔ Profissoes.Ordens.binding m v y :=
  Iff.rfl

/-! ## Art. 154 — budgets -/

/-- Source: Lei 117/2015 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Regional bodies send their
approved budgets to the conselho nacional by 15 November. -/
def regionalBudgetOnTime (y : Nat) (sent : Date) : Prop := sent ≤ ⟨y, 11, 15⟩

/-- Source: Lei 117/2015 [anexo] art. 154 n.º 3 (vigor 1900-01-01). The national budget is approved by
31 December. -/
def nationalBudgetOnTime (y : Nat) (approved : Date) : Prop := approved ≤ ⟨y, 12, 31⟩

/-- Source: Lei 117/2015 [anexo] art. 154 n.º 1 (vigor 1900-01-01). Regional and local budgets are
proposed by the executive body and approved by the respective assembly. -/
def regionalBudgetValid (proposedByExecutive approvedByAssembly : Bool) : Bool :=
  proposedByExecutive && approvedByAssembly

/-- Every year, the conselho nacional has 46 days between the two deadlines. -/
theorem budget_window (y : Nat) : Date.toDays ⟨y, 12, 31⟩ = Date.toDays ⟨y, 11, 15⟩ + 46 := by
  simp [Date.toDays]

/-! ## Art. 155 — revenue -/

/-- Source: Lei 117/2015 [anexo] art. 155 n.º 2 (vigor 2024-04-01). State financing only as
consideration for determined services, set by protocol and outside the Order's legal duties. -/
def stateFinancingAllowed (determinedServices protocol withinLegalDuties : Bool) : Bool :=
  determinedServices && protocol && !withinLegalDuties

/-- Body approving a fee. -/
inductive FeeBody | assembleiaRepresentantes | conselhoSupervisao
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 155 n.ºs 3 and 5 (vigor 2024-04-01). Fees on access to
inscription are approved by the conselho de supervisão; all other quotas and fees by the assembleia de
representantes. -/
def feeBody (accessFee : Bool) : FeeBody :=
  if accessFee then .conselhoSupervisao else .assembleiaRepresentantes

/-- Source: Lei 117/2015 [anexo] art. 155 n.º 3 (vigor 2024-04-01). Quotas and (non-access) fees:
proposal of the conselho nacional, grounded study, absolute majority of the assembleia de
representantes (`members` in office). -/
def feeDeliberationOk (cnProposal study : Bool) (members fav : Nat) : Prop :=
  cnProposal = true ∧ study = true ∧ Majorias.Votes.absEff members fav

/-! ## Art. 156 — collection of revenue (n.º 1 b) encoded with art. 95 above) -/

/-- Source: Lei 117/2015 [anexo] art. 156 n.º 1 a) (vigor 1900-01-01). Each region shares in the
national budget in proportion (to its quotas): share·totalQuotas = nationalBudget·regionQuotas. -/
def proportionalShareOk (regionQuotas totalQuotas nationalBudget share : Cents) : Prop :=
  share * totalQuotas = nationalBudget * regionQuotas

/-! ## Art. 156-A — real estate -/

/-- Source: Lei 117/2015 [anexo] art. 156-A n.º 2 (vigor 2024-04-01). Sale, encumbrance or purchase of
real estate: proposal of the conselho nacional and two thirds of the members present at the assembleia
de representantes. -/
def realEstateActApproved (cnProposal : Bool) (present fav : Nat) : Prop :=
  cnProposal = true ∧ Majorias.Votes.twoThirdsPresent present fav

/-- With low attendance, buying a building needs fewer votes than fixing the quotas. -/
theorem realestate_easier_than_fees :
    ∃ members present fav, realEstateActApproved true present fav ∧ ¬ feeDeliberationOk true true members fav :=
  ⟨100, 30, 20, by
    unfold realEstateActApproved feeDeliberationOk Majorias.Votes.twoThirdsPresent Majorias.Votes.absEff
    decide⟩

/-! ## Art. 160 — annual report -/

/-- Source: Lei 117/2015 [anexo] art. 160 n.º 1 (vigor 2024-04-01). The annual report goes to the
Assembleia da República and the Government by 31 March of each year. -/
def annualReportOnTime (y : Nat) (sent : Date) (toAR toGov : Bool) : Prop :=
  sent ≤ ⟨y, 3, 31⟩ ∧ toAR = true ∧ toGov = true

/-! ## `anexo2` art. 6 — limitation of disciplinary proceedings (months) -/

/-- Kind of infraction (n.º 4). -/
inductive InfractionKind | instant | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo2] art. 6 n.ºs 1, 3 and 4 (vigor 1900-01-01). The period runs from the
practice (instant), the last act (continued) or the end of the consummation (permanent). -/
def prescriptionStart : InfractionKind → (practice lastAct cessation : Nat) → Nat
  | .instant, p, _, _ => p
  | .continued, _, l, _ => l
  | .permanent, _, _, c => c

/-- Source: Lei 117/2015 [anexo2] art. 6 n.ºs 1–2 (vigor 1900-01-01). Five years, or the longer
period of limitation of the crime the infraction also constitutes. -/
def normalPeriod (criminalPeriod : Option Nat) : Nat :=
  match criminalPeriod with
  | none => 60
  | some c => max 60 c

/-- Source: Lei 117/2015 [anexo2] art. 6 n.ºs 6–9 (vigor 1900-01-01). `t`: months since the start;
`lastInterruption`: months since the start of the last notification of instauration or accusation
(0 if none); `suspSince`: suspension months after it; `suspTotal`: all suspension months. Prescribed if
the ordinary period ran since the last interruption net of suspension, or the normal period plus half
ran since the start net of suspension. -/
def prescribed (criminal : Option Nat) (t lastInterruption suspSince suspTotal : Nat) : Prop :=
  normalPeriod criminal ≤ t - lastInterruption - suspSince ∨
    normalPeriod criminal + normalPeriod criminal / 2 ≤ t - suspTotal

/-- Source: Lei 117/2015 [anexo2] art. 6 n.º 5 (vigor 1900-01-01). Also prescribed if the proceedings
are not opened within one year of knowledge by the competent body (or of the complaint). -/
def prescribedForInaction (knowledge : Nat) (instauration : Option Nat) (now : Nat) : Prop :=
  match instauration with
  | none => knowledge + 12 ≤ now
  | some i => knowledge + 12 ≤ i

/-- Without suspension, no chain of interruptions keeps a non-criminal infraction alive past 7,5 years. -/
theorem absolute_cap (t i s : Nat) (h : 90 ≤ t) : prescribed none t i s 0 := by
  simp only [prescribed, normalPeriod]; omega

/-- Read with the fixed 5-year period, the cap of n.º 9 would fall short of a 10-year criminal period
of n.º 2; with the applicable period it is 15 years. -/
theorem cap_readings_differ :
    normalPeriod none + normalPeriod none / 2 < normalPeriod (some 120) ∧
      normalPeriod (some 120) + normalPeriod (some 120) / 2 = 180 := by decide

end Law.Acts.Lei_117_2015.P023
