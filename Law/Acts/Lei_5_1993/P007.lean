import Law.Common
import Law.Majorias.Votes

/-!
# Lei 5/1993 (Regime Jurídico dos Inquéritos Parlamentares), batch 007

## Articles formalized
* art. 2 (two routes: plenary deliberation within 15 days of publication/distribution of the project;
  minority request by one fifth of the Deputados em efetividade, one per Deputado per legislative session;
  who may take the initiative of the plenary route),
* art. 4 (mandatory constitution of minority-requested commissions; the President may only check the
  formalities of n.º 3 and ask the first signatory to cure them; composition by the 8th day after publication
  of the request; debate scheduled on request of the requerentes or of a parliamentary group),
* art. 6 (who fixes the duration; substitute caps 2/2/1…; substitutes' rights per meeting; posse by the 15th
  day; conflict-of-interest declaration as condition of posse; conditions to start work, n.º 7 a)/b);
  presidency of minority commissions and the compensation of n.º 9; deliberations by majority of individual
  votes),
* art. 11 (180 days, +90 by the Plenário or, in minority commissions, as of right on request of the
  requerentes' groups; suspension during a secrecy incident; desistance needs the requerentes' consent;
  information when no conclusive report),
* art. 12 (grounds for replacing members; loss of membership for breach of secrecy or more than four
  unjustified absences; 2/3 deliberation on a breach of secrecy),
* art. 13 (documentary requests: mandatory in minority commissions when asked by the requerentes; 10-day
  reply with prorogation/cancellation only on weighty justification; content of the request),
* art. 16 (who must appear and who may depose in writing; 10-day written declaration; mandatory testimonies
  15 + 8 in minority commissions; requests until 15 days before the report deadline; experts need prior
  authorisation),
* art. 21 (appraisal scheduled within 30 days of publication of the report and voting declarations; 3 minutes
  per group; the report is not voted).

## Modelling choices and readings
* "Alínea a)" route = `Route.plenary`, "alínea b)" route = `Route.minority`.
* Day counts are calendar days through `Law.Date.toDays`: "até ao N.º dia posterior a X" and "até N dias após
  X" mean `act.toDays ≤ X.toDays + N`. The statute fixes no rule on working days.
* Art. 2 n.º 1 a) counts from «publicação … ou … distribuição em folhas avulsas»: read as whichever happens
  first (the project is public from then on); the alternative "whichever is later" is not encoded.
* Art. 2 n.º 1 b) "um por deputado e por sessão legislativa": each signatory must not have signed another
  minority request in the same session (`priorSigned`). Signatory sets of different requests in one session
  are therefore disjoint, which gives `minority_inquiries_per_session_le_five`.
* Art. 6 n.º 3 "dois grupos parlamentares com maior representatividade": groups are listed by decreasing
  representativeness; the text does not resolve ties for second place (note, not encoded).
* Art. 6 n.º 7 "mais de metade dos membros" = `2 * indicated > members`; "não estar indicada a maioria" =
  its negation (so exactly half counts as "not the majority").
* Art. 6 n.º 10 "maioria dos votos individualmente expressos": abstentions are not expressed votes; passes iff
  votes for > votes against, each Deputado counting one.
* Art. 6 n.º 9 is not restricted in its words to minority commissions; context (n.º 8) shows it compensates the
  group displaced by n.º 8. Both readings are encoded (`compensationOwedContextual`, `compensationOwedLiteral`)
  and `art6_9_readings_differ` gives the case (plenary route: the literal reading rewards a group that keeps
  its presidency).
* Art. 12 n.º 5 "maioria qualificada de dois terços": of whom is not said; two readings (members present, all
  members of the commission) are encoded and `art12_5_readings_differ` shows they diverge.
* Art. 13 n.º 5 10-day period counted from receipt of the request (the text gives no trigger).
* Art. 11 counts the 180 days from a `start` date given as input: the text does not say from when.
* Judgment facts (proportional composition, "justificação ponderosa", "escusa justificada", constitutionality of
  the object, fundamentação) are `Bool` inputs.

## FINDINGS
* `opposition_safeguard_bypassed_when_large_group_absent`,
  `sole_small_opposition_group_blocks_start`, `government_groups_alone_cannot_start_with_majority`:
  depends on the reading. By art. 6 n.º 7 a) the work starts with «mais de metade dos membros»
  indicated, if one of the groups is «de partido sem representação no Governo»; by b) it starts «Não
  estar indicada a maioria do número de deputados da comissão, desde que apenas falte a indicação
  dos deputados pertencentes a um grupo parlamentar». The article has no deadline nor a default rule
  for the group that does not indicate its members.
  - b) only applies when a majority is not indicated: if the only opposition group is missing, the
    work starts without it when it holds at least half of the seats, and never when it holds fewer,
    so a small group can block the start and a large one cannot;
  - b) applies even if a majority is not indicated, and prevents one group alone from blocking the
    start: it also covers the small group, a fortiori. The work starts in both cases. No defect.

## Notes (not findings)
* Art. 6 n.º 1 gives the President power to «fixar o número de membros da comissão», n.º 2 says the number and
  distribution are «fixados por deliberação da Assembleia da República, sob proposta do seu Presidente».
  Organisational overlap, read as: the President proposes, the Plenário fixes; nothing computable changes.
* Art. 11 shows two n.º 3 versions in the DB («requeridas … deputados» / «constituídas … Deputados»):
  DB artefact, same rule; encoded once.
* Art. 12 n.º 4 says the member «perde a qualidade» directly; n.ºs 5–6 add the commission's deliberation and
  the President's declaration for secrecy breaches. Encoded as: loss on recognised breach or > 4 absences.

## Left out
Organisational / reference only: art. 6 n.ºs 11–12, art. 12 n.ºs 2–3 (communication and announcement
of absences), art. 13 n.ºs 1–2 and 7, art. 16 n.ºs 5–6 (content and form of convocations), art. 21
n.ºs 2–4, 6–7. The crime of art. 19 and CRP art. 178 n.º 6 are only referenced, not encoded.
-/

namespace Law.Acts.Lei_5_1993.P007

open Law

/-- The two routes of art. 2 n.º 1: a) plenary deliberation, b) minority request. -/
inductive Route | plenary | minority
  deriving DecidableEq, Repr

/-! ## Art. 2 — initiative -/

/-- Earliest of the two optional trigger events (publication in the DAR, distribution in loose sheets). -/
def firstTrigger : Option Date → Option Date → Option Nat
  | some p, some d => some (min p.toDays d.toDays)
  | some p, none => some p.toDays
  | none, some d => some d.toDays
  | none, none => none

/-- Source: Lei 5/1993 [corpo] art. 2 n.º 1 a) (vigor 2007-04-04). Plenary deliberation must be taken by the
15th day after publication of the project in the DAR or its distribution (whichever first). -/
def plenaryDeliberationTimely (publication distribution : Option Date) (deliberation : Date) : Bool :=
  match firstTrigger publication distribution with
  | some t => decide (deliberation.toDays ≤ t + 15)
  | none => false

/-- Source: Lei 5/1993 [corpo] art. 2 n.º 1 b) (vigor 2007-04-04). Minority request: one fifth of the
`E` Deputados em efetividade, distinct signatories in office, none having already signed one this session. -/
def minorityRequestValid (E : Nat) (inOffice priorSigned : Nat → Bool) (signatories : List Nat) : Bool :=
  decide signatories.Nodup && decide (E ≤ 5 * signatories.length) &&
    signatories.all inOffice && signatories.all (fun d => !priorSigned d)

/-- Who may propose. -/
inductive Initiator
  | parliamentaryGroup | singleDeputyParty | committee | deputy | government | citizen
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 2 n.º 2 (vigor 2007-04-04). Initiative of a plenary-route inquiry:
parliamentary groups, Deputados of parties without a group, committees, Deputados; nobody else. -/
def canInitiatePlenary : Initiator → Bool
  | .parliamentaryGroup | .singleDeputyParty | .committee | .deputy => true
  | .government | .citizen => false

private theorem length_mul_le (E : Nat) :
    ∀ l : List Nat, (∀ s ∈ l, E ≤ 5 * s) → l.length * E ≤ 5 * l.sum
  | [], _ => by simp
  | s :: t, h => by
    have ih := length_mul_le E t (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have hs := h s List.mem_cons_self
    rw [List.length_cons, Nat.succ_mul, List.sum_cons]
    generalize t.length * E = A at *
    omega

/-- Since each Deputado may sign at most one minority request per session, the signatory sets of a
session's requests are disjoint subsets of the `E` Deputados: at most five minority inquiries per session. -/
theorem minority_inquiries_per_session_le_five (E : Nat) (hE : 0 < E) (sizes : List Nat)
    (hvalid : ∀ s ∈ sizes, E ≤ 5 * s) (hdisjoint : sizes.sum ≤ E) : sizes.length ≤ 5 := by
  have h := length_mul_le E sizes hvalid
  have : sizes.length * E ≤ 5 * E := Nat.le_trans h (Nat.mul_le_mul_left 5 hdisjoint)
  exact Nat.le_of_mul_le_mul_right this hE

/-! ## Art. 4 — mandatory constitution -/

/-- The formal conditions the President may check (n.ºs 2–3). -/
structure RequestFormalities where
  statesObject : Bool
  statesGrounds : Bool
  /-- number and identity of the signatories verified -/
  signatoriesVerified : Bool
  /-- object and grounds do not infringe the Constitution -/
  objectConstitutional : Bool
  deriving DecidableEq, Repr

inductive PresidentAction | accept | notifyFirstSignatory
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 4 n.ºs 2–3 (vigor 1900-01-01). The request is not open to appraisal or
refusal: the President accepts it unless a formal condition fails, and then notifies the first signatory to
cure it. `politicalAssessment` is the President's own view, which the article makes irrelevant. -/
def presidentAction (f : RequestFormalities) (_politicalAssessment : Bool) : PresidentAction :=
  if f.statesObject && f.statesGrounds && f.signatoriesVerified && f.objectConstitutional then .accept
  else .notifyFirstSignatory

/-- Source: Lei 5/1993 [corpo] art. 4 n.º 1 (vigor 1900-01-01). A minority-route commission is constituted
as of right once the request is accepted (originally or after cure). -/
def minorityCommissionConstituted (f : RequestFormalities) : Bool :=
  presidentAction f false == .accept

theorem president_has_no_discretion (f : RequestFormalities) (a b : Bool) :
    presidentAction f a = presidentAction f b := rfl

/-- Source: Lei 5/1993 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Composition defined by the 8th day after
publication of the request in the DAR. -/
def compositionTimely (requestPublished defined : Date) : Bool :=
  decide (defined.toDays ≤ requestPublished.toDays + 8)

/-- Source: Lei 5/1993 [corpo] art. 4 n.º 5 (vigor 1900-01-01). A debate must be scheduled, within the
n.º 4 period, when requested by the requerentes or by a parliamentary group. -/
def debateMustBeScheduled (requestedByRequerentes requestedByGroup : Bool) : Bool :=
  requestedByRequerentes || requestedByGroup

/-- Source: Lei 5/1993 [corpo] art. 4 n.ºs 4–5 (vigor 1900-01-01). The debate is scheduled within the same
8-day period as the composition. -/
def debateTimely (requestPublished scheduled : Date) : Bool :=
  compositionTimely requestPublished scheduled

/-! ## Art. 6 — functioning of the commission -/

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 1 (vigor 2024-06-07). The President fixes the inquiry's duration
for minority-route inquiries and for plenary ones whose resolution did not fix it. -/
def presidentFixesDuration (r : Route) (resolutionFixedDuration : Bool) : Bool :=
  r == .minority || !resolutionFixedDuration

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 3 (vigor 2024-06-07). Substitute cap by rank of representativeness
(0-based): two for each of the two largest groups, one for each other group. -/
def substituteCap (rank : Nat) : Nat := if rank < 2 then 2 else 1

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 3 (vigor 2024-06-07). Substitutes per group (groups listed by
decreasing representativeness) respect the caps. -/
def substitutesOkFrom : Nat → List Nat → Bool
  | _, [] => true
  | r, s :: t => decide (s ≤ substituteCap r) && substitutesOkFrom (r + 1) t

def substitutesOk (subs : List Nat) : Bool := substitutesOkFrom 0 subs

/-- Total cap for `n` groups. -/
def maxSubstitutes : Nat → Nat
  | 0 => 0
  | n + 1 => maxSubstitutes n + substituteCap n

theorem maxSubstitutes_eq (n : Nat) : maxSubstitutes n = n + min n 2 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [maxSubstitutes, ih, substituteCap]
    split <;> omega

/-- Rights of a substitute at a given meeting. -/
structure MeetingRights where
  attend : Bool
  speak : Bool
  vote : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 4 (vigor 2024-06-07). A substitute acting at a meeting is a full
member for that meeting; at other meetings may attend without speaking or voting. -/
def substituteRights (actingThisMeeting : Bool) : MeetingRights :=
  if actingThisMeeting then ⟨true, true, true⟩ else ⟨true, false, false⟩

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 5 (vigor 2024-06-07). Posse by the 15th day after publication in
the DAR of the resolution or request. -/
def posseTimely (published posse : Date) : Bool :=
  decide (posse.toDays ≤ published.toDays + 15)

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 6 (vigor 2024-06-07). Condition of posse (substitutes included):
declaration of no conflict of interest and commitment to impartiality. -/
def mayTakeOffice (noConflictDeclaration impartialityCommitment : Bool) : Bool :=
  noConflictDeclaration && impartialityCommitment

/-- A group's seats on the commission. -/
structure GroupSeats where
  allocated : Nat
  indicated : Nat
  inGovernment : Bool
  deriving DecidableEq, Repr

def totalAllocated (gs : List GroupSeats) : Nat := (gs.map (·.allocated)).sum
def totalIndicated (gs : List GroupSeats) : Nat := (gs.map (·.indicated)).sum

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 7 a) (vigor 2024-06-07). More than half indicated, from at least
two groups, one of them of a party without representation in the Government. -/
def startCondA (gs : List GroupSeats) : Bool :=
  decide (2 * totalIndicated gs > totalAllocated gs) &&
    decide ((gs.filter (fun g => g.indicated > 0)).length ≥ 2) &&
    gs.any (fun g => decide (g.indicated > 0) && !g.inGovernment)

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 7 b) (vigor 2024-06-07). Majority not indicated, but only one group
is missing indications. -/
def startCondB (gs : List GroupSeats) : Bool :=
  !decide (2 * totalIndicated gs > totalAllocated gs) &&
    (gs.filter (fun g => g.indicated < g.allocated)).length == 1

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 7 (vigor 2024-06-07). Work starts right after posse once a) or b)
holds. -/
def mayStartWork (posseGiven : Bool) (gs : List GroupSeats) : Bool :=
  posseGiven && (startCondA gs || startCondB gs)

/-- Finding that depends on the reading: if art. 6 n.º 7 b) only applies when a majority is not
indicated, with a majority indicated only by government groups work can never start. No defect if b)
also covers that case when a single group is missing. -/
theorem government_groups_alone_cannot_start_with_majority (posse : Bool) (gs : List GroupSeats)
    (hgov : ∀ g ∈ gs, g.indicated > 0 → g.inGovernment = true)
    (hmaj : 2 * totalIndicated gs > totalAllocated gs) : mayStartWork posse gs = false := by
  have hA : startCondA gs = false := by
    have : gs.any (fun g => decide (g.indicated > 0) && !g.inGovernment) = false := by
      rw [List.any_eq_false]
      intro g hg
      by_cases hi : g.indicated > 0
      · simp [hgov g hg hi]
      · simp [hi]
    simp [startCondA, this]
  have hB : startCondB gs = false := by simp [startCondB, hmaj]
  simp [mayStartWork, hA, hB]

/-- Under that same reading: the sole opposition group (4 of 10 seats) withholds its members; the
government group has indicated all 6: work cannot start. -/
theorem sole_small_opposition_group_blocks_start :
    mayStartWork true [⟨6, 6, true⟩, ⟨4, 0, false⟩] = false := by decide

/-- Under the same reading, the opposite case: the sole opposition group (5 of 10 seats) withholds
its members; two government groups indicate all 5 of theirs: work starts under b), with no
opposition member at all. -/
theorem opposition_safeguard_bypassed_when_large_group_absent :
    mayStartWork true [⟨3, 3, true⟩, ⟨2, 2, true⟩, ⟨5, 0, false⟩] = true := by decide

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 8 (vigor 2024-06-07). In minority-route commissions the chair comes
from the groups of the requerentes (whether by the CRP art. 178 n.º 6 distribution or by designation). -/
def chairOk (r : Route) (chairGroup : Nat) (requerenteGroups : List Nat) : Bool :=
  match r with
  | .minority => requerenteGroups.contains chairGroup
  | .plenary => true

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 9 (vigor 2024-06-07). Contextual reading: the group to which the
CRP distribution gave the chair of a minority commission, displaced by n.º 8, is owed a later chair. -/
def compensationOwedContextual (r : Route) (crpAssignedGroup : Nat) (requerenteGroups : List Nat) :
    Option Nat :=
  if r == .minority && !requerenteGroups.contains crpAssignedGroup then some crpAssignedGroup else none

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 9 (vigor 2024-06-07). Literal reading: any inquiry whose chair falls,
under CRP art. 178 n.º 6, to a non-requerente group. -/
def compensationOwedLiteral (_r : Route) (crpAssignedGroup : Nat) (requerenteGroups : List Nat) :
    Option Nat :=
  if !requerenteGroups.contains crpAssignedGroup then some crpAssignedGroup else none

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 9 (vigor 2024-06-07). The compensation is the chair of the next
commission constituted in the legislature, unless that is a minority-route inquiry commission. -/
def nextChairGoesTo (owed : Option Nat) (nextIsMinorityInquiry : Bool) : Option Nat :=
  if nextIsMinorityInquiry then none else owed

theorem art6_9_readings_differ :
    compensationOwedContextual .plenary 1 [2] = none ∧ compensationOwedLiteral .plenary 1 [2] = some 1 := by
  decide

inductive Vote | inFavour | against | abstain
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 6 n.º 10 (vigor 2024-06-07). A deliberation on the agenda passes by
majority of the votes individually expressed: one vote per Deputado, abstentions not counted. -/
def commissionDeliberationPasses (votes : List Vote) : Bool :=
  decide (votes.count .inFavour > votes.count .against)

/-! ## Art. 11 — duration -/

structure DurationInput where
  route : Route
  commissionRequestsExtension : Bool
  plenaryGrants : Bool
  /-- requested by the Deputados of the groups of the requerentes (n.º 3) -/
  requerentesGroupsRequest : Bool
  /-- days during which a secrecy incident was pending (n.º 4) -/
  suspendedDays : Nat
  deriving Repr

/-- Source: Lei 5/1993 [corpo] art. 11 n.ºs 2–3 (vigor 1900-01-01). The 90-day extension: discretionary
grant by the Plenário on the commission's reasoned request; in minority commissions, as of right on request
of the requerentes' groups. -/
def extensionGranted (d : DurationInput) : Bool :=
  (d.commissionRequestsExtension && d.plenaryGrants) ||
    (d.route == .minority && d.requerentesGroupsRequest)

/-- Source: Lei 5/1993 [corpo] art. 11 n.ºs 1, 2 and 4 (vigor 1900-01-01). Maximum duration in days:
180, plus 90 if extended, plus the days suspended by a secrecy incident. -/
def maxDuration (d : DurationInput) : Nat :=
  180 + (if extensionGranted d then 90 else 0) + d.suspendedDays

/-- Source: Lei 5/1993 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The commission is extinguished once the
maximum duration has run. -/
def extinguished (start today : Date) (d : DurationInput) : Bool :=
  decide (today.toDays > start.toDays + maxDuration d)

/-- Source: Lei 5/1993 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Desistance from the judicial incident needs
the requerentes' consent in minority commissions. -/
def desistanceAllowed (r : Route) (requerentesConsent : Bool) : Bool :=
  r == .plenary || requerentesConsent

/-- Source: Lei 5/1993 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Without an approved conclusive report, the
chair sends the President an information on the steps taken and the reasons for inconclusiveness. -/
def inconclusivenessInformationDue (conclusiveReportApproved : Bool) : Bool := !conclusiveReportApproved

theorem duration_le_270_without_suspension (d : DurationInput) (h : d.suspendedDays = 0) :
    maxDuration d ≤ 270 := by
  unfold maxDuration; split <;> omega

/-- In a minority commission the requerentes' groups alone secure 270 days, whatever the Plenário decides. -/
theorem minority_requerentes_secure_270 (d : DurationInput) (hr : d.route = .minority)
    (hq : d.requerentesGroupsRequest = true) (h : d.suspendedDays = 0) : maxDuration d = 270 := by
  simp [maxDuration, extensionGranted, hr, hq, h]

/-! ## Art. 12 — members -/

inductive ReplacementCause
  | mandateLost | mandateSuspended | justifiedExcuse | substituteArt6 | other
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 12 n.º 1 (vigor 2007-04-04). Members may only be replaced on loss or
suspension of mandate or justified excuse, without prejudice to the substitutes of art. 6 n.º 3. -/
def mayBeReplaced : ReplacementCause → Bool
  | .other => false
  | _ => true

/-- Source: Lei 5/1993 [corpo] art. 12 n.º 4 (vigor 2007-04-04). Loss of membership: breach of secrecy
(recognised under n.ºs 5–6) or unjustified absence from more than four meetings. -/
def losesMembership (secrecyBreachRecognised : Bool) (unjustifiedAbsences : Nat) : Bool :=
  secrecyBreachRecognised || decide (unjustifiedAbsences > 4)

/-- Source: Lei 5/1993 [corpo] art. 12 n.º 5 (vigor 2007-04-04). Breach of secrecy recognised by a 2/3
qualified majority, reading: two thirds of the members present. -/
def secrecyBreachRecognisedPresent (present inFavour : Nat) : Prop :=
  Law.Majorias.Votes.twoThirdsPresent present inFavour

/-- Source: Lei 5/1993 [corpo] art. 12 n.º 5 (vigor 2007-04-04). Same, reading: two thirds of all members of
the commission. -/
def secrecyBreachRecognisedMembers (members inFavour : Nat) : Prop :=
  Law.Majorias.Votes.twoThirdsEff members inFavour

theorem art12_5_readings_differ :
    secrecyBreachRecognisedPresent 9 6 ∧ ¬ secrecyBreachRecognisedMembers 17 6 := by
  unfold secrecyBreachRecognisedPresent secrecyBreachRecognisedMembers
    Law.Majorias.Votes.twoThirdsPresent Law.Majorias.Votes.twoThirdsEff
  omega

theorem fifth_unjustified_absence_is_the_cliff :
    losesMembership false 4 = false ∧ losesMembership false 5 = true := by decide

/-! ## Art. 13 — documentary requests -/

/-- Source: Lei 5/1993 [corpo] art. 13 n.ºs 3–4 (vigor 1900-01-01). A request for information/documents is
made when the commission approves it, or, in minority commissions, as of right when asked by the requerentes. -/
def documentRequestMade (r : Route) (askedByRequerentes commissionApproves : Bool) : Bool :=
  (r == .minority && askedByRequerentes) || commissionApproves

/-- Source: Lei 5/1993 [corpo] art. 13 n.º 6 (vigor 1900-01-01). The request cites this law and transcribes
art. 13 n.º 5 and art. 19 n.º 1. -/
def requestFormOk (citesLaw transcribes13_5 transcribes19_1 : Bool) : Bool :=
  citesLaw && transcribes13_5 && transcribes19_1

/-- Source: Lei 5/1993 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Reply due within 10 days of receipt, plus
any prorogation the commission grants on weighty justification. -/
def replyDeadline (received : Date) (weightyJustification : Bool) (prorogation : Nat) : Nat :=
  received.toDays + 10 + (if weightyJustification then prorogation else 0)

/-- Source: Lei 5/1993 [corpo] art. 13 n.º 5 (vigor 1900-01-01). The addressee is in default (exposed to the
crime of art. 19) when the deadline passes without reply, unless the commission cancelled the step on
weighty justification. -/
def inDefault (received today : Date) (replied : Option Date) (weightyJustification : Bool)
    (prorogation : Nat) (cancelled : Bool) : Bool :=
  !(weightyJustification && cancelled) &&
    match replied with
    | some r => decide (r.toDays > replyDeadline received weightyJustification prorogation)
    | none => decide (today.toDays > replyDeadline received weightyJustification prorogation)

/-! ## Art. 16 — testimonies and experts -/

inductive Deponent
  | president | exPresident | parPresident | exParPresident | primeMinister | exPrimeMinister | citizen
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 16 n.ºs 1–2 (vigor 1900-01-01). Whether a convened person must depose:
the President of the Republic never; an ex-President not on facts known in and because of office. -/
def mustDepose : Deponent → (factsFromOffice : Bool) → Bool
  | .president, _ => false
  | .exPresident, f => !f
  | _, _ => true

/-- Source: Lei 5/1993 [corpo] art. 16 n.ºs 2–3 (vigor 1900-01-01). Prerogative of deposing in writing. -/
def mayDeposeInWriting : Deponent → (factsFromOffice : Bool) → Bool
  | .president, _ => true
  | .exPresident, f => f
  | .parPresident, _ | .exParPresident, _ | .primeMinister, _ | .exPrimeMinister, _ => true
  | .citizen, _ => false

/-- Source: Lei 5/1993 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Written declaration of the n.º 3 office
holders due within 10 days of notification of the facts. -/
def writtenDeclarationTimely (notified submitted : Date) : Bool :=
  decide (submitted.toDays ≤ notified.toDays + 10)

/-- Source: Lei 5/1993 [corpo] art. 16 n.º 4 (vigor 1900-01-01). In minority commissions, the `ordinal`-th
(1-based) testimony requested by the requerentes is mandatory up to 15, by the other Deputados up to 8;
otherwise it depends on a commission deliberation. -/
def testimonyMandatory (r : Route) (byRequerentes : Bool) (ordinal : Nat) : Bool :=
  r == .minority && decide (1 ≤ ordinal) && decide (ordinal ≤ (if byRequerentes then 15 else 8))

/-- Source: Lei 5/1993 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Testimony held: mandatory, or approved. -/
def testimonyHeld (r : Route) (byRequerentes : Bool) (ordinal : Nat) (commissionApproves : Bool) : Bool :=
  testimonyMandatory r byRequerentes ordinal || commissionApproves

/-- Source: Lei 5/1993 [corpo] art. 16 n.º 7 (vigor 1900-01-01). Testimonies may be requested until 15 days
before the end of the period for the report. -/
def testimonyRequestTimely (requested reportDue : Date) : Bool :=
  decide (requested.toDays + 15 ≤ reportDue.toDays)

/-- Source: Lei 5/1993 [corpo] art. 16 n.º 8 (vigor 1900-01-01). Experts only with prior authorisation of the
President of the Assembleia. -/
def expertHireAllowed (priorAuthorisation : Bool) : Bool := priorAuthorisation

theorem mandatory_testimonies_cap :
    ((List.range 40).filter (testimonyMandatory .minority true)).length = 15 ∧
    ((List.range 40).filter (testimonyMandatory .minority false)).length = 8 ∧
    ((List.range 40).filter (testimonyMandatory .plenary true)).length = 0 := by decide

/-! ## Art. 21 — debate -/

/-- Source: Lei 5/1993 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Appraisal put on the agenda within 30 days of
publication of the report and of the voting declarations (the later of the two). -/
def appraisalScheduledTimely (reportPublished declarationsPublished scheduled : Date) : Bool :=
  decide (scheduled.toDays ≤ max reportPublished.toDays declarationsPublished.toDays + 30)

/-- Source: Lei 5/1993 [corpo] art. 21 n.º 5 (vigor 1900-01-01). Minutes for voting declarations, per group,
on top of the global debate times. -/
def votingDeclarationMinutesPerGroup : Nat := 3

inductive PlenaryItem | report | resolutionDraft | minutesPublication
  deriving DecidableEq, Repr

/-- Source: Lei 5/1993 [corpo] art. 21 n.ºs 6–8 (vigor 1900-01-01). What the Plenário votes on: resolution
drafts and publication of the minutes, never the report. -/
def plenaryVotesOn : PlenaryItem → Bool
  | .report => false
  | .resolutionDraft | .minutesPublication => true

end Law.Acts.Lei_5_1993.P007
