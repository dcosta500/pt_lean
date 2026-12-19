import Law.Common
import Law.Majorias.Votes

/-!
# Regimento da Assembleia da República 1/2023: mandates, Mesa, committees, agenda, debates, votes

## Articles formalized
* [decreto] 6 (transitional deadlines): 14 September 2023, 45 days after entry into force, gender impact
  assessment kept until the global regime is approved.
* [anexo] 2 (verification of powers): scope, impugnation window, speaking times 15/5 min, 30-day instruction.
* [anexo] 3 (loss of mandate): fourth meeting / four absences per session unless justified, 5-day justification,
  10-day appeal, 15 min before the Plenário.
* [anexo] 14 (President's mandate): new election within 15 days, for the rest of the legislature.
* [anexo] 15 (substitution of the President): > 7 days rule and the rotation quotient months / Vice-Presidents.
* [anexo] 20 (Conferência de Líderes): weighted votes and the decision rule (also used by art. 59 n.º 2).
* [anexo] 23 (election of the Mesa): absolute majority of Deputies em efetividade, proposal rights, Mesa quorum,
  communication condition.
* [anexo] 29 (committees): order of choice of chairs, voting rights of non-permanent members, weighted votes.
* [anexo] 37, 50, 52, 55, 57, 59, 62, 63, 64, 65, 69, 72, 73, 79, 94: thresholds, deadlines, time limits,
  the weekly timetable and the voting forms.

## Modelling choices and readings
* Days are day indices (`Nat`), minutes and hours are `Nat`; "duas semanas" = 14 days.
* Judgment facts ("motivo justificado", "indispensável ao bom andamento", "efetiva conexão material",
  "casos excecionais devidamente fundamentados") are `Bool` inputs.
* Art. 3 n.º 1 b): "não tome assento ... até à quarta reunião" is read as: not seated at the end of the fourth
  meeting; "deixe de comparecer a quatro reuniões" as four or more unjustified absences in one session.
* Art. 20 n.º 4 "por maioria" is ambiguous between more weighted votes for than against (`simple`) and more than
  half of the weighted votes represented (`absolute`); `conf_readings_differ` gives the case. Either way a group
  with an absolute majority of the Deputies em efetividade decides alone (`conf_majority_group_decides`).
  How a Deputado único representante de um partido votes there is not stated (n.º 3 weights only group
  representatives); such Deputies are left out of the weights.
* Art. 23 n.º 2: "Cada um dos quatro maiores grupos parlamentares propõe um Vice-Presidente e, tendo um décimo ou
  mais ..., pelo menos um Secretário" can be read as giving the Secretary right to any group with ≥ 1/10 (A) or only
  to those of the four largest that have ≥ 1/10 (B). With four Secretaries (art. 22 n.º 2, read from the DB),
  reading A cannot be honoured when five groups have ≥ 1/10 (`readingA_unsatisfiable`); reading B always can
  (`readingB_le_four`). So art. 22 forces reading B; noted, not a finding.
* Art. 23 n.º 5: Mesa quorum = President plus at least half of the other 12 members (art. 22 n.º 2).
* Art. 15 n.º 3 "quociente" is kept as an exact fraction (`months`, `vps`) and compared with the floor reading.
* Art. 29 n.º 7 and art. 94 n.º 3: each group's votes equal its seats, cast with the bancada; the individual
  dissenters are only reported, so they are not in the tally. `weighted_majority_group_decides`.
* Art. 63 vs art. 65 n.º 1: an initiative dragged into a common scheduling needs only the 15-day report period,
  so it can be discussed 15 days after entry while art. 63 asks ≥ 30 days for scheduled initiatives
  (`arrastamento_below_art63`). Read as lex specialis for arrastamento; noted, not a finding.
* Art. 72 n.º 5: request times are hours counted from Monday 00:00 of the debate week (Friday of the previous week
  = -72 h, as an `Int`).

## Findings
None.

## Left out
* Art. 28 (competences of Secretários and Vice-Secretários): triaged, organisational.
* Art. 29 n.ºs 1-2 (proportionality: the method is not stated), art. 57 n.ºs 1, 4, 8, 11 (organisational
  discretion of the President), art. 62 n.º 1 and art. 72 n.º 3 (the grid of annex I is not in this batch),
  art. 73 n.ºs 5-6 (contents of the report), art. 3 n.º 1 a) and n.º 8 (remissions to the Estatuto dos Deputados and
  to the CRP / Tribunal Constitucional law), art. 79 n.º 1 (list of purposes, all permitted).
-/

namespace Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P025

open Law
open Law.Majorias.Votes (absEff)

/-! ## [decreto] Article 6: transitional provisions -/

/-- Source: Regimento da Assembleia da República 1/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Deadline for the
Conferência de Líderes to approve the implementing norms (time grids): 14 September 2023. -/
def leadersNormsDeadline : Date := ⟨2023, 9, 14⟩

/-- Source: Regimento da Assembleia da República 1/2023 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Committees revise
their rules within 45 days after the entry into force (`entry`, a parameter). -/
def committeeRulesDeadline (entry : Date) : Date := entry.addDays 45

/-- Source: Regimento da Assembleia da República 1/2023 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Gender impact
assessment of RAR 1/2020 stays mandatory until the global impact-assessment regime is approved. -/
def genderImpactRequired (globalRegimeApproved : Bool) : Bool := !globalRegimeApproved

/-! ## Article 2: verification of powers -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 2 n.º 2 (vigor 1900-01-01). The eligibility of a
Deputy is examined only if the mandate is impugned on a fact not already decided by a final court decision; the
formal regularity is always examined. -/
def eligibilityExamined (impugned decidedWithResJudicata : Bool) : Bool := impugned && !decidedWithResJudicata

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Any Deputy may
impugn, until the discussion of the opinion is closed. -/
def impugnationTimely (isDeputy discussionClosed : Bool) : Bool := isDeputy && !discussionClosed

/-- Where the impugned Deputy speaks (art. 2 n.º 5, art. 3 n.º 7). -/
inductive Forum | committee | plenary
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 2 n.º 5 (vigor 1900-01-01). Maximum speaking
time for the defence: 15 minutes in committee, 5 in the Plenário. -/
def defenceMinutes : Forum → Nat
  | .committee => 15
  | .plenary => 5

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 2 n.º 6 (vigor 1900-01-01). If impugned, the
instruction may last at most 30 days, not extendable; otherwise no limit is set here. -/
def instructionOk (impugned : Bool) (days : Nat) : Bool := !impugned || days ≤ 30

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 2 n.º 4 (vigor 1900-01-01). The impugned Deputy
keeps exercising functions until the Plenário's final (secret-ballot) deliberation. -/
def exercisesFunctions2 (finalPlenaryDeliberationAgainst : Bool) : Bool := !finalPlenaryDeliberationAgainst

/-! ## Article 3: loss of mandate -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Loss of mandate:
a case of the Estatuto dos Deputados (a), or (b) not seated by the fourth meeting, or four or more unjustified
plenary absences in the legislative session. `seatedAtMeeting = none`: never seated. -/
def losesMandate (statuteCase : Bool) (seatedAtMeeting : Option Nat) (meetingsHeld unjustifiedAbsences : Nat)
    (seatingJustified : Bool) : Bool :=
  let notSeated := match seatedAtMeeting with
    | none => decide (meetingsHeld ≥ 4)
    | some k => decide (k > 4)
  statuteCase || (notSeated && !seatingJustified) || decide (unjustifiedAbsences ≥ 4)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 3 n.º 2 (vigor 1900-01-01). The justification is
filed with the President within 5 days of the end of the justifying fact. -/
def justificationTimely (endOfFact filed : Nat) : Bool := endOfFact ≤ filed && filed ≤ endOfFact + 5

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 3 n.º 5 (vigor 1900-01-01). Appeal to the Plenário
within the 10 days following the notification; n.º 6: any other Deputy, same period, written and reasoned. -/
def appealTimely (notified filed : Nat) (concerned writtenReasoned : Bool) : Bool :=
  notified ≤ filed && filed ≤ notified + 10 && (concerned || writtenReasoned)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 3 n.º 7 (vigor 1900-01-01). The Plenário
decides without debate; the Deputy may speak up to 15 minutes. -/
def lossAppealSpeakingMinutes : Nat := 15

/-- Four unjustified absences suffice whatever else happens; three never do on their own. -/
theorem four_absences_cliff (sc : Bool) (s : Option Nat) (m : Nat) (j : Bool) :
    losesMandate sc s m 4 j = true ∧ losesMandate false (some 1) m 3 j = false := by
  constructor
  · simp [losesMandate]
  · simp [losesMandate]

/-! ## Article 14: mandate of the President -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 14 n.º 3 (vigor 1900-01-01). After renunciation
(effective immediately, n.º 2) or vacancy, a new election within 15 days. -/
def newElectionTimely (vacancy election : Nat) : Bool := vacancy ≤ election && election ≤ vacancy + 15

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The new President
serves for the rest of the legislature (end day `legEnd`). -/
def newPresidentTerm (election legEnd : Nat) : Nat := legEnd - election

/-! ## Article 15: substitution of the President -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Illness, official
impediment longer than 7 days or absence abroad: the Vice-President of the President's own group, or one he
designates, substitutes (n.º 1 otherwise: any Vice-President). -/
def longAbsenceRule (illness abroad : Bool) (impedimentDays : Nat) : Bool :=
  illness || abroad || decide (impedimentDays > 7)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Each Vice-President's
share of substitution, in months: the quotient months of the session / number of Vice-Presidents, as the exact
fraction `(months, vps)`. -/
def substitutionShare (months vps : Nat) : Nat × Nat := (months, vps)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Vice-Presidents
start in decreasing order of the size of the proposing group (same order as art. 29 n.º 3). -/
def startsBefore (seatsA seatsB : Nat) : Bool := seatsA > seatsB

/-- The floor reading of the quotient leaves `months % vps` months without an assigned Vice-President. -/
theorem floor_quotient_gap (months vps : Nat) :
    vps * (months / vps) + months % vps = months := Nat.div_add_mod months vps

/-! ## Article 20: Conferência de Líderes -/

/-- A group at the Conferência: seats represented (n.º 3: votes = Deputies represented) and its vote. -/
structure ConfVote where
  seats : Nat
  vote : Option Bool   -- some true: for; some false: against; none: abstains
  deriving Repr

/-- Weighted votes in favour. -/
def weightFor : List ConfVote → Nat
  | [] => 0
  | v :: vs => (if v.vote = some true then v.seats else 0) + weightFor vs

/-- Weighted votes against. -/
def weightAgainst : List ConfVote → Nat
  | [] => 0
  | v :: vs => (if v.vote = some false then v.seats else 0) + weightAgainst vs

/-- Weighted votes represented. -/
def weightRepresented : List ConfVote → Nat
  | [] => 0
  | v :: vs => v.seats + weightRepresented vs

theorem weightAgainst_le (vs : List ConfVote) : weightAgainst vs ≤ weightRepresented vs := by
  induction vs with
  | nil => simp [weightAgainst, weightRepresented]
  | cons v vs ih => simp only [weightAgainst, weightRepresented]; split <;> omega

theorem weightFor_le (vs : List ConfVote) : weightFor vs ≤ weightRepresented vs := by
  induction vs with
  | nil => simp [weightFor, weightRepresented]
  | cons v vs ih => simp only [weightFor, weightRepresented]; split <;> omega

/-- Reading of "por maioria" in art. 20 n.º 4. -/
inductive MajReading | simple | absolute
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Failing consensus,
decision by majority of weighted votes (n.º 3), provided the groups represented hold an absolute majority of the
Deputies em efetividade `E`. -/
def confDecides (r : MajReading) (E : Nat) (consensus : Bool) (vs : List ConfVote) : Bool :=
  consensus ||
    (decide (2 * weightRepresented vs > E) &&
      match r with
      | .simple => decide (weightFor vs > weightAgainst vs)
      | .absolute => decide (2 * weightFor vs > weightRepresented vs))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 20 n.º 2 (vigor 1900-01-01). The Government
may intervene only on matters not exclusively concerning the Assembleia. -/
def governmentMayIntervene (exclusivelyAssembly : Bool) : Bool := !exclusivelyAssembly

/-- The two readings of "por maioria" differ: 100 for, 80 against, 50 abstaining (E = 230). -/
theorem conf_readings_differ :
    let vs := [⟨100, some true⟩, ⟨80, some false⟩, ⟨50, none⟩]
    confDecides .simple 230 false vs = true ∧ confDecides .absolute 230 false vs = false := by decide

/-- A single group with an absolute majority of the Deputies em efetividade decides alone, under both readings,
against all the other represented groups (whose seats, with its own, cannot exceed `E`). -/
theorem conf_majority_group_decides (r : MajReading) (E s o : Nat) (h : 2 * s > E) (hE : s + o ≤ E) :
    confDecides r E false [⟨s, some true⟩, ⟨o, some false⟩] = true := by
  cases r <;> simp [confDecides, weightFor, weightAgainst, weightRepresented] <;> omega

/-! ## Article 23: election of the Mesa -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 22 n.º 2 (vigor 1900-01-01). The Mesa: the
President, four Vice-Presidents, four Secretários and four Vice-Secretários. -/
def mesaVPs : Nat := 4
/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Four Secretários. -/
def mesaSecretaries : Nat := 4
/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Members other than
the President: 4 + 4 + 4. -/
def mesaOthers : Nat := mesaVPs + mesaSecretaries + 4

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 23 n.º 3 (vigor 1900-01-01). A candidate is
elected with the absolute majority of the votes of the Deputies em efetividade `E`; otherwise n.º 4: new ballot for
that place in the same meeting. -/
def mesaCandidateElected (E votes : Nat) : Prop := absEff E votes

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 23 n.º 5 (vigor 1900-01-01). Quorum of the Mesa:
the President and half of the remaining members elected. -/
def mesaQuorum (presidentElected : Bool) (othersElected : Nat) : Bool :=
  presidentElected && decide (2 * othersElected ≥ mesaOthers)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 23 n.º 6 (vigor 1900-01-01). At the end of the
meeting the composition is communicated to the PR and PM even with vacancies, provided the Vice-Presidents are in. -/
def mesaCommunicable (vpsElected : Nat) : Bool := decide (vpsElected ≥ mesaVPs)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Rank of a group
by size (0 = largest) and its share of Deputies `seats/total`: each of the four largest proposes a Vice-President;
a group with at least one tenth proposes at least one Secretário and one Vice-Secretário (reading A: any such group;
reading B: only among the four largest). -/
def proposesVP (rank : Nat) : Bool := decide (rank < 4)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Secretary right,
reading A (`fourLargestOnly = false`) or B (`true`). -/
def proposesSecretary (fourLargestOnly : Bool) (rank seats total : Nat) : Bool :=
  decide (10 * seats ≥ total) && (!fourLargestOnly || proposesVP rank)

/-- Number of Secretary places guaranteed under a reading; `i` is the rank of the first group of the list
(groups listed by decreasing size). -/
def guaranteedSecretaries (fourLargestOnly : Bool) (total : Nat) : Nat → List Nat → Nat
  | _, [] => 0
  | i, s :: rest => (if proposesSecretary fourLargestOnly i s total then 1 else 0) +
      guaranteedSecretaries fourLargestOnly total (i + 1) rest

/-- Reading A asks for five Secretaries when five groups have ≥ 23 of 230 Deputies, more than the four of
art. 22 n.º 2. -/
theorem readingA_unsatisfiable :
    guaranteedSecretaries false 230 0 [100, 30, 27, 25, 23, 25] > mesaSecretaries := by decide

/-- Reading B never asks for more than four (counting from the largest group). -/
theorem readingB_le_four (total : Nat) (seats : List Nat) (i : Nat) :
    guaranteedSecretaries true total i seats ≤ 4 - i := by
  induction seats generalizing i with
  | nil => simp [guaranteedSecretaries]
  | cons s rest ih =>
    have := ih (i + 1)
    simp only [guaranteedSecretaries, proposesSecretary, proposesVP]
    split
    · rename_i h
      simp at h
      omega
    · omega

/-- Under the President-plus-half rule, the President and 6 of the 12 others form the Mesa quorum; 5 do not. -/
theorem mesa_quorum_threshold : mesaQuorum true 6 = true ∧ mesaQuorum true 5 = false := by decide

/-! ## Article 29: committees -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Groups choose
committee chairs in order of priority, beginning with the most representative (ties: not settled by the text). -/
def chairChoosesBefore (seatsA seatsB : Nat) : Bool := seatsA > seatsB

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 29 n.º 6 b) (vigor 1900-01-01). Non-permanent
members of a mixed committee have all rights of permanent members except the vote. -/
def committeeMemberVotes (permanent : Bool) : Bool := permanent

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 29 n.º 7 (vigor 1900-01-01). In committee votes
each group's votes reproduce its representativeness in the Assembleia (seats, cast with the bancada); individual
dissenters are only reported. Adopted iff weighted votes for exceed those against. -/
def committeeAdopts (vs : List ConfVote) : Bool := decide (weightFor vs > weightAgainst vs)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 94 n.º 3 (vigor 1900-01-01). In votes by
"levantados e sentados" the Mesa counts by the representativeness of the groups: the same weighted tally. -/
def standingSittingAdopts (vs : List ConfVote) : Bool := committeeAdopts vs

/-- A group with more seats than all the others together decides every weighted committee or standing vote. -/
theorem weighted_majority_group_decides (s : Nat) (others : List ConfVote) (h : s > weightRepresented others) :
    committeeAdopts (⟨s, some true⟩ :: others) = true ∧ committeeAdopts (⟨s, some false⟩ :: others) = false := by
  have h1 := weightAgainst_le others
  have h2 := weightFor_le others
  constructor <;> simp [committeeAdopts, weightFor, weightAgainst] <;> omega

/-! ## Article 37: eventual committees -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Initiative to set
up an eventual committee (other than inquiry, governed elsewhere): at least 10 Deputies or a parliamentary group. -/
def eventualCommitteeInitiativeOk (isInquiry : Bool) (deputies : Nat) (byGroup : Bool) : Bool :=
  !isInquiry && (decide (deputies ≥ 10) || byGroup)

/-! ## Article 50: extraordinary committee meetings -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Outside the normal
period or during suspensions: indispensable, deliberated by the Assembleia, with the assent of the majority of the
committee members. n.º 3: this does not apply to the committee on verification of powers, loss of mandate or
immunity (read: it may meet without these conditions). -/
def extraordinaryCommitteeOk (powersCommittee indispensable assemblyDeliberated : Bool)
    (assenting members : Nat) : Bool :=
  powersCommittee || (indispensable && assemblyDeliberated && decide (2 * assenting > members))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 50 n.º 2 (vigor 1900-01-01). The President may
convene a committee in the 15 days before the start of the legislative session. -/
def preparatoryConvocationOk (sessionStart day : Nat) : Bool := day < sessionStart && sessionStart ≤ day + 15

/-! ## Article 52: suspension of plenary meetings -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 52 n.º 2 (vigor 1900-01-01). A suspension for
committee work may not exceed two weeks, except during the specialty phase of the State Budget. -/
def plenarySuspensionOk (days : Nat) (budgetSpecialtyPhase : Bool) : Bool :=
  budgetSpecialtyPhase || decide (days ≤ 14)

/-! ## Article 55: convocation -/

/-- Kind of meeting for art. 55. -/
inductive MeetingKind | regularPlenary | otherDayPlenary | committee
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 55 n.ºs 1-2 (vigor 1900-01-01). Plenary
meetings are convened with ≥ 24 h notice unless set at the previous meeting; plenaries on other days and committee
meetings must be convened in writing so that the Deputy has effective knowledge ≥ 24 h before. -/
def convocationOk (k : MeetingKind) (setAtPrevious written : Bool) (hoursNotice : Nat) : Bool :=
  match k with
  | .regularPlenary => setAtPrevious || decide (hoursNotice ≥ 24)
  | _ => written && decide (hoursNotice ≥ 24)

/-! ## Article 57: weekly organisation -/

inductive Day | mon | tue | wed | thu | fri | sat | sun
  deriving DecidableEq, Repr

inductive Half | morning | afternoon
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 5 (vigor 1900-01-01). Plenary meetings:
Wednesday and Thursday afternoons, Friday morning. -/
def plenarySlot : Day → Half → Bool
  | .wed, .afternoon | .thu, .afternoon | .fri, .morning => true
  | _, _ => false

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 6 (vigor 1900-01-01). Start time: 10 h in
the morning, 15 h in the afternoon. -/
def plenaryStartHour : Half → Nat
  | .morning => 10
  | .afternoon => 15

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 7 (vigor 1900-01-01). Committees: Tuesday
and Wednesday morning by default. -/
def committeeSlot : Day → Half → Bool
  | .tue, _ | .wed, .morning => true
  | _, _ => false

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 7 (vigor 1900-01-01). If necessary:
Wednesday, Thursday and Friday afternoons, after the end of the plenary meeting. -/
def committeeSlotIfNeeded : Day → Half → Bool
  | .wed, .afternoon | .thu, .afternoon | .fri, .afternoon => true
  | _, _ => false

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 10 (vigor 1900-01-01). Thursday morning
is reserved for parliamentary group meetings. -/
def groupSlot : Day → Half → Bool
  | .thu, .morning => true
  | _, _ => false

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 9 (vigor 1900-01-01). Contact with
voters, as a rule on Monday. -/
def voterContactDay (d : Day) : Bool := d == .mon

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Periods of political
work with voters, at the Conferência's request: at most two weeks. -/
def politicalWorkPeriodOk (days : Nat) : Bool := decide (days ≤ 14)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Suspension for a
group's jornadas parlamentares or party congress: requested at least two weeks in advance; n.º 12: no simultaneous
jornadas of two or more groups without their express agreement. -/
def jornadasOk (requestDay startDay : Nat) (overlapsOther agreement : Bool) : Bool :=
  decide (requestDay + 14 ≤ startDay) && (!overlapsOther || agreement)

/-- The default timetable has no clash: plenary, default committee, group and Monday slots are pairwise disjoint,
and the "if needed" committee slots fall only in afternoons (after plenary, or free on Friday afternoon). -/
theorem timetable_disjoint (d : Day) (h : Half) :
    !(plenarySlot d h && committeeSlot d h) && !(plenarySlot d h && groupSlot d h) &&
    !(committeeSlot d h && groupSlot d h) && !(voterContactDay d && (plenarySlot d h || committeeSlot d h ||
      groupSlot d h || committeeSlotIfNeeded d h)) && (!committeeSlotIfNeeded d h || h == .afternoon) := by
  cases d <;> cases h <;> decide

/-! ## Article 59: order of the day -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 1 (vigor 1900-01-01). The order of the day
is fixed at least 15 days in advance. -/
def agendaFixedInTime (fixDay meetingDay : Nat) : Bool := decide (fixDay + 15 ≤ meetingDay)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Failing consensus the
Conferência decides under art. 20 n.ºs 3-4. -/
def agendaConferenceDecides (r : MajReading) (E : Nat) (consensus : Bool) (vs : List ConfVote) : Bool :=
  confDecides r E consensus vs

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 6 (vigor 1900-01-01). Appeal against the
agenda: voted without debate, the appellant may speak up to 2 minutes. -/
def agendaAppealMinutes : Nat := 2

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 7 (vigor 1900-01-01). Fixed agendas are
published within 24 hours. -/
def agendaPublishedInTime (fixedHour publishedHour : Nat) : Bool :=
  fixedHour ≤ publishedHour && publishedHour ≤ fixedHour + 24

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 8 (vigor 1900-01-01). The order of the day
can be set aside or interrupted only where the Regimento expressly provides or by a Plenário deliberation with no
votes against (n.º 9: the sequence may be changed by a plain deliberation). -/
def agendaInterruptionOk (expresslyProvided plenaryDeliberated : Bool) (votesAgainst : Nat) : Bool :=
  expresslyProvided || (plenaryDeliberated && votesAgainst == 0)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 10 (vigor 1900-01-01). At most one
potestative right per fortnight per group or single-party Deputy, unless a deliberation with no votes against. -/
def potestativeRightOk (usedThisFortnight : Nat) (deliberationNoVotesAgainst : Bool) : Bool :=
  deliberationNoVotesAgainst || usedThisFortnight == 0

/-! ## Article 62: potestative scheduling -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 62 n.º 2 a) (vigor 1900-01-01). A potestative
meeting on initiatives: up to seven of the holder's initiatives on the same subject; the Conferência, with the
holder's agreement, may add related ones of other parties, at most two per party. -/
def potestativeSetOk (own : Nat) (othersPerParty : List Nat) (holderAgrees : Bool) : Bool :=
  decide (own ≤ 7) && (othersPerParty.all (· == 0) || (holderAgrees && othersPerParty.all (· ≤ 2)))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 62 n.º 3 (vigor 1900-01-01). The time limit of
art. 138 does not apply when the potestative agenda is based on a legislative initiative. -/
def art138LimitApplies (potestativeOnInitiative : Bool) : Bool := !potestativeOnInitiative

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 62 n.º 4 (vigor 1900-01-01). The right is
announced at the latest during the Conferência that schedules the relevant fortnight. -/
def potestativeAnnouncedInTime (announcedHour conferenceEndHour : Nat) : Bool := announcedHour ≤ conferenceEndHour

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 62 n.ºs 5-6 (vigor 1900-01-01). If the author
asked for the generality vote the same day and the initiative was approved, specialty and final global votes are due
within 30 days. Returns the deadline day, if any. -/
def potestativeFinalVoteDeadline (approvalDay : Nat) (sameDayVoteRequested approved : Bool) : Option Nat :=
  if sameDayVoteRequested && approved then some (approvalDay + 30) else none

/-! ## Article 63: common scheduling -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 63 (vigor 1900-01-01). Scheduling of bills
respects prior admission, the committee report period, and at least 30 days between entry and the scheduled date
(read as the date of the meeting). -/
def commonSchedulingOk (entryDay : Nat) (admitted reportPeriodRespected : Bool) (meetingDay : Nat) : Bool :=
  admitted && reportPeriodRespected && decide (entryDay + 30 ≤ meetingDay)

/-! ## Article 64: priority and potestative scheduling -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Priority scheduling:
bills distributed by the start of the Conferência. -/
def priorityDistributedInTime (distributedHour conferenceStartHour : Nat) : Bool :=
  distributedHour ≤ conferenceStartHour

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Potestative
scheduling: object and nature indicated ≥ 15 days ahead (a); more than one initiative stated expressly (b);
initiatives entered or identified ≥ 10 days before the meeting (c). -/
def potestativeSchedulingOk (indicatedDay meetingDay : Nat) (initiatives : Nat) (statedExpressly : Bool)
    (onInitiatives : Bool) (initiativesDay : Nat) : Bool :=
  decide (indicatedDay + 15 ≤ meetingDay) && (decide (initiatives ≤ 1) || statedExpressly) &&
    (!onInitiatives || decide (initiativesDay + 10 ≤ meetingDay))

/-! ## Article 65: scheduling by dragging (arrastamento) -/

inductive SchedKind | common | priority | potestative | petition
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 65 n.ºs 1-4 e 6 (vigor 1900-01-01). Common
scheduling and petitions: request and initiative by the Friday of the week of the Conferência, admitted, 15-day
report period elapsed before the meeting; priority and potestative: request and initiative by the Friday of the week
before the meeting, admitted; always a material connection recognised by the President (n.º 3); potestative: the
holder's authorisation (n.º 4). -/
def arrastamentoOk (k : SchedKind) (entryDay requestDay fridayConfWeek fridayWeekBefore meetingDay : Nat)
    (admitted connection holderAuthorised : Bool) : Bool :=
  admitted && connection &&
  match k with
  | .common | .petition =>
      decide (entryDay ≤ fridayConfWeek) && decide (requestDay ≤ fridayConfWeek) &&
        decide (entryDay + 15 ≤ meetingDay)
  | .priority => decide (entryDay ≤ fridayWeekBefore) && decide (requestDay ≤ fridayWeekBefore)
  | .potestative => decide (entryDay ≤ fridayWeekBefore) && decide (requestDay ≤ fridayWeekBefore) &&
      holderAuthorised

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 65 n.º 5 (vigor 1900-01-01). Verification of the
material connection may be asked until the end of the day after the communication of the requests. -/
def connectionChallengeInTime (communicationDay requestDay : Nat) : Bool :=
  communicationDay ≤ requestDay && requestDay ≤ communicationDay + 1

/-- A dragged initiative (Conferência on Wednesday = day 2, agenda fixed that day for day 19 per art. 59 n.º 1,
initiative entered on Friday = day 4) satisfies art. 65 n.º 1 but is discussed 15 days after entry, below the
30 days of art. 63. -/
theorem arrastamento_below_art63 :
    agendaFixedInTime 2 19 = true ∧
    arrastamentoOk .common 4 4 4 0 19 true true false = true ∧
    commonSchedulingOk 4 true true 19 = false := by decide

/-! ## Article 69: interruption of meetings -/

inductive InterruptionCause
  | groupRequest (deliberated : Bool) (minutes : Nat)
  | lackOfQuorum
  | goodOrder

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 69 n.ºs 1-2 (vigor 1900-01-01). Meetings may be
interrupted only by Plenário deliberation at a group's request (at most 30 minutes), or by the President for lack of
quorum or for the orderly conduct of business. -/
def interruptionOk : InterruptionCause → Bool
  | .groupRequest d m => d && decide (m ≤ 30)
  | .lackOfQuorum | .goodOrder => true

/-! ## Article 72: urgency debates -/

def dayIndex : Day → Int
  | .mon => 0 | .tue => 1 | .wed => 2 | .thu => 3 | .fri => 4 | .sat => 5 | .sun => 6

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 72 n.º 5 (vigor 1900-01-01). Request window, in
hours from Monday 00:00 of the debate week: Wednesday/Thursday debates from the previous Friday until 11 h of the day
itself; Friday debates from Monday of the same week until 18 h of the eve. -/
def urgencyRequestInTime (debate : Day) (t : Int) : Bool :=
  match debate with
  | .wed | .thu => decide (-72 ≤ t) && decide (t ≤ dayIndex debate * 24 + 11)
  | .fri => decide (0 ≤ t) && decide (t ≤ 3 * 24 + 18)
  | _ => false

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 72 n.ºs 1 e 4 (vigor 1900-01-01). One potestative
urgency debate per fortnight; a single-party Deputy has one per legislature. -/
def urgencyPotestativeOk (debatesThisFortnight : Nat) (singleDeputy : Bool) (usedInLegislature : Nat) : Bool :=
  debatesThisFortnight == 0 && (!singleDeputy || usedInLegislature == 0)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 72 n.ºs 7 e 9 (vigor 1900-01-01). Opening by
the proposing party ≤ 6 minutes; the grid gives the Government ≥ 6 minutes and each single-party Deputy ≥ 1 minute. -/
def urgencyTimesOk (openingMin governmentMin : Nat) (singleDeputyMins : List Nat) : Bool :=
  decide (openingMin ≤ 6) && decide (governmentMin ≥ 6) && singleDeputyMins.all (· ≥ 1)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 72 n.ºs 10-11 (vigor 1900-01-01). Joint urgency
debate of three groups, traded for their weekly political statements; Government presence not mandatory. -/
def jointUrgencyOk (groups : Nat) (tradesStatements : Bool) : Bool := decide (groups ≥ 3) && tradesStatements

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 72 n.º 6 (vigor 1900-01-01). The Government must
be represented in the potestative debate (n.º 10: not in the joint one). -/
def governmentMustAttend (joint : Bool) : Bool := !joint

/-- A request at 12 h on Thursday is too late for Thursday's debate but in time for Friday's. -/
theorem thursday_noon_request :
    urgencyRequestInTime .thu (3 * 24 + 12) = false ∧ urgencyRequestInTime .fri (3 * 24 + 12) = true := by decide

/-! ## Article 73: thematic debate -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 73 n.º 2 (vigor 1900-01-01). The date is fixed
15 days in advance. -/
def thematicDateInTime (fixDay debateDay : Nat) : Bool := decide (fixDay + 15 ≤ debateDay)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 73 n.º 3 (vigor 1900-01-01). A debate required
by law: the Assembleia decides on holding or scheduling it within 10 days. -/
def legalDebateDecisionInTime (triggerDay decisionDay : Nat) : Bool :=
  triggerDay ≤ decisionDay && decisionDay ≤ triggerDay + 10

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 73 n.º 7 (vigor 1900-01-01). Single-party
Deputies: a global time of one minute. -/
def thematicSingleDeputyMinutes : Nat := 1

/-! ## Article 79: Government statements -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 79 n.ºs 2-3 (vigor 1900-01-01). Weekly Government
statement in the political statements item: theme notified beforehand, after the groups' statements, ≤ 6 minutes,
followed by a debate of ≤ 30 minutes. -/
def governmentStatementOk (priorNotice afterGroups : Bool) (statementMin debateMin statementsThisWeek : Nat) : Bool :=
  priorNotice && afterGroups && decide (statementMin ≤ 6) && decide (debateMin ≤ 30) && statementsThisWeek == 0

/-! ## Article 94: forms of voting -/

inductive VoteForm | standingSitting | electronic | nominal | secret
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 94 n.ºs 1, 2 e 4 (vigor 1900-01-01). A vote is
regular if it is not a vote between alternatives and, where the Constitution requires a qualified majority, it is
also held electronically. -/
def voteFormsOk (forms : List VoteForm) (alternative crpQualified : Bool) : Bool :=
  !forms.isEmpty && !alternative && (!crpQualified || forms.contains .electronic)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 94 n.º 1 a) (vigor 1900-01-01). The usual form. -/
def usualForm : VoteForm := .standingSitting

/-- The usual form alone is never enough for a vote that the Constitution subjects to a qualified majority. -/
theorem usual_form_insufficient_for_qualified : voteFormsOk [usualForm] false true = false := by decide

end Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P025
