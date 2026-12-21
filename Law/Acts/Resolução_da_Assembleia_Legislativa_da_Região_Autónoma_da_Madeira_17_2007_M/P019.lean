import Law.Common

/-!
# Resolução ALRAM 17/2007/M (Regimento of the Madeira Legislative Assembly), batch 019

## Articles formalized
2 (verification of powers: impugnation window, scope, 30-day instruction), 3 (temporary substitution: relevant motives,
30-day minimum, channel), 5 (loss of mandate: 10-day appeal, who may appeal, office kept until final deliberation),
7 d) (10 days to justify absences), 8 (powers; one tenth for n.º 1 l); e), i), j) only for groups; two interpellations),
17 (election of the President: 5 to 15 proposers, two days, absolute majority, second round, reopening), 18 (new election
in 15 days, remaining legislature), 19 (substitution of the President), 24 (Conferência: weighted votes, quorum, 5-minute
minimum, 24 hours), 26 (election of the Mesa: 5 to 15 proposers, absolute majority), 50 (legislative session and normal
period), 51 (at most three suspensions of at most 20 days), 52 (committees during suspension, 15 days before the session),
53 (extraordinary convocation, one third), 56 (48 hours), 58 (quorum), 60 (agenda fixed 48 hours ahead), 66 (agenda rights
by group size; the 15th of the month; 30 days), 69 (plenary days, voting day, 24-hour voting guide), 73 (grounds for
interruption), 74 (group interruption: once per meeting, 5 or 10 minutes), 81 (votos: 24 working hours, two minutes),
82 (first part of the order of the day at most two hours; prolongation rules).

## Modelling choices and readings
* Days, hours and minutes are `Nat` inputs counted by the caller; "dias úteis" (art. 81 n.º 2) means the caller counts
  only working-day hours. Dates (art. 50, art. 66 n.º 4) use `Law.Date`.
* Judgment calls ("motivo relevante" e) of art. 3, "indispensável" in art. 52, "jocosos, injuriosos ou difamatórios" in
  art. 81 n.º 6, "urgência" in art. 82 n.º 3) are `Bool` inputs.
* Majorities: "maioria absoluta" of a base `n` is `2 * v > n`. Art. 24 n.º 5 "por maioria" (weighted votes) is read as
  more votes for than against among those represented; the stricter absolute-majority-of-represented reading is also
  defined and `art24_readings_differ` shows they differ when someone abstains.
* Art. 17 n.os 3 to 5: the absolute majority of n.º 3 is read as also governing the second round (n.º 5 "Se nenhum
  candidato for eleito" presupposes the second round can fail).
* Art. 82 n.º 3 "prolongado entre as 15 e as 19 horas" is read as: the prolongation must lie within [15 h, 19 h].
* Assembly size: LO 1/2006 [decreto] art. 11 (read this session) fixes 47 deputies; used only in theorems.

## Findings
* Art. 66 n.º 1: «a) Até 7 deputados, inclusive, uma reunião; b) Com mais de 7 e até 15 deputados,
  inclusive, duas reuniões; c) Com mais de 16 deputados, três reuniões.» A group of exactly 16
  deputies falls in no alínea, so its number of meetings is not defined, while groups of 15 and of
  17 have two and three (`art66_gap_exactly_16`, `art66_not_monotone`). The group keeps the right
  itself, which the body of n.º 1 gives to all: «Os grupos parlamentares têm direito à fixação da
  ordem do dia de reuniões plenárias». A 16-deputy group is possible in a 47-seat assembly. The
  likely intended text of c) is "mais de 15", but no other paragraph says so.

## Notes (not findings)
* Art. 74 n.º 2 gives 5 minutes to groups with "menos de um décimo" and 10 minutes to groups with "mais de um décimo";
  exactly one tenth is uncovered, but that needs the assembly size to be a multiple of 10 (`art74_gap_iff`), so with 47
  deputies it never happens (`art74_no_gap_47`).
* Art. 82 n.º 3: with plenary on Tuesday to Friday (art. 69 n.º 2), one meeting a day (art. 69 n.º 1) and never on the
  1st day, only 3 days can be prolonged, so the "três vezes" cap binds only if a day has more than one meeting.
* Art. 8 n.º 2 (one tenth) needs 5 deputies of 47 (`art8_l_threshold_47`); art. 53 b) (one third) needs 16
  (`art53_one_third_47`); art. 58 n.º 1 quorum is 24 (`art58_quorum_47`).

## Left out
Art. 31 (organisational: duties of the secretaries). Art. 2 n.º 1, art. 5 n.os 1, 2, 5, 6, art. 7 a) to c),
art. 8 n.º 1 (list of powers except as used), n.º 3, art. 18 n.º 1, art. 24 n.os 1 to 3, 8, art. 26 n.º 4, art. 52 n.º 3
(captured as an exception), art. 56 n.º 2, art. 60 n.os 2 to 5, art. 66 n.os 3, 5, 7, art. 81 n.os 1, 7, art. 82 n.º 1
(competence or procedure without a decidable condition).
-/

namespace Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P019

open Law

/-- Absolute majority of a base `n`: more than half. -/
def absMajority (v n : Nat) : Bool := decide (2 * v > n)

/-! ## Art. 2 — verification of powers -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Eligibility is assessed only for an impugned mandate whose ground has no final judicial decision. -/
def art2_eligibilityAssessed (impugned finalJudicialDecision : Bool) : Bool :=
  impugned && !finalJudicialDecision

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 2 n.º 3 (vigor 1900-01-01). Any deputy may impugn, until the discussion of the opinion is closed. -/
def art2_impugnationTimely (isDeputy discussionClosed : Bool) : Bool :=
  isDeputy && !discussionClosed

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 2 n.º 5 (vigor 1900-01-01). With an impugnation, instruction may not exceed 30 days, not extendable. -/
def art2_instructionWithinLimit (impugned : Bool) (days : Nat) : Bool :=
  !impugned || decide (days ≤ 30)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 2 n.º 4 (vigor 1900-01-01). The impugned deputy keeps exercising functions until the Plenary's final (secret-ballot) deliberation. -/
def art2_keepsFunctions (finalDeliberationTaken mandateRejected : Bool) : Bool :=
  !(finalDeliberationTaken && mandateRejected)

/-! ## Art. 3 — temporary substitution -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 3 n.º 2 (vigor 1900-01-01). The closed list of relevant motives. -/
inductive Art3Motive
  | seriousProlongedIllness | urgentProfessionalActivity | partyFunctions
  | nationalOrRegionalFunctions | otherRelevantPersonalReasons
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 3 n.º 1 (vigor 1900-01-01). Substitution request: a relevant motive, a period of at least 30 days, and (n.º 3) the right channel with its consent declaration. -/
def art3_substitutionAdmissible (motive : Option Art3Motive) (periodDays : Nat)
    (inGroup viaGroupPresident viaPartyOrgan consentDeclared : Bool) : Bool :=
  motive.isSome && decide (periodDays ≥ 30) &&
  (if inGroup then viaGroupPresident else viaPartyOrgan) && consentDeclared

/-! ## Art. 5 — loss of mandate -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). Appeal to the Plenary within the 10 following days; the affected deputy needs no form, any other deputy (n.º 4) a written reasoned request in the same period. -/
def art5_appealAdmissible (isAffectedDeputy writtenReasoned : Bool) (daysElapsed : Nat) : Bool :=
  decide (daysElapsed ≤ 10) && (isAffectedDeputy || writtenReasoned)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). The deputy stays in office until the Plenary's final deliberation. -/
def art5_inOffice (plenaryFinalLossDeclared : Bool) : Bool := !plenaryFinalLossDeclared

/-! ## Art. 7 d) -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 7 d) (vigor 1900-01-01). Absences are justified within 10 days of the end of the justifying fact. -/
def art7_absenceJustifiedInTime (daysSinceEndOfFact : Nat) : Bool := decide (daysSinceEndOfFact ≤ 10)

/-! ## Art. 8 — powers of deputies -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 8 n.º 1 (vigor 1900-01-01). The powers of n.º 1, by alínea. -/
inductive Art8Power
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 8 n.º 2 (vigor 1900-01-01). Who may exercise a power: l) needs at least one tenth of the deputies (n.º 2); e), i), j) only parliamentary groups (n.º 4). -/
def art8_mayExercise (pw : Art8Power) (isGroup : Bool) (deputies total : Nat) : Bool :=
  match pw with
  | .l => decide (10 * deputies ≥ total)
  | .e | .i | .j => isGroup
  | _ => true

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 8 n.º 1 i) (vigor 1900-01-01). Interpellation opens at most two debates per legislative session. -/
def art8_interpellationAvailable (debatesAlreadyOpened : Nat) : Bool := decide (debatesAlreadyOpened < 2)

theorem art8_l_threshold_47 :
    art8_mayExercise .l false 4 47 = false ∧ art8_mayExercise .l false 5 47 = true := by decide

/-! ## Art. 17 and 26 — elections -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 17 n.º 1 (vigor 1900-01-01). A candidacy is signed by 5 to 15 deputies. -/
def art17_proposersOk (k : Nat) : Bool := decide (5 ≤ k ∧ k ≤ 15)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 17 n.º 2 (vigor 1900-01-01). Filed at least two days before the election day, with a declaration of acceptance. -/
def art17_candidacyValid (proposers filingDay electionDay : Nat) (accepted : Bool) : Bool :=
  art17_proposersOk proposers && decide (filingDay + 2 ≤ electionDay) && accepted

/-- Outcome of a presidential election. -/
inductive Art17Outcome | elected (candidate : Nat) | reopen
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 17 n.º 3 (vigor 1900-01-01). Two rounds (n.º 4): first-round winner with an absolute majority of deputies in office; else a second round between the two most voted (supplied by the caller); else (n.º 5) reopening. Candidates are indices with vote counts. -/
def art17_outcome (inOffice : Nat) (round1 : List (Nat × Nat)) (round2 : List (Nat × Nat)) : Art17Outcome :=
  match round1.find? (fun cv => absMajority cv.2 inOffice) with
  | some cv => .elected cv.1
  | none =>
    match round2.find? (fun cv => absMajority cv.2 inOffice) with
    | some cv => .elected cv.1
    | none => .reopen

/-- At most one candidate can reach an absolute majority when votes do not exceed the deputies in office. -/
theorem art17_unique_majority (v1 v2 n : Nat) (h : v1 + v2 ≤ n) :
    ¬ (absMajority v1 n = true ∧ absMajority v2 n = true) := by
  simp [absMajority]; omega

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 26 n.º 1 (vigor 1900-01-01). Lists for Secretaries and Vice-Secretaries (and, n.os 2-3, Vice-Presidents): 5 to 15 proposers, candidates' consent, absolute majority of deputies in office. -/
def art26_listElected (proposers votes inOffice : Nat) (consent : Bool) : Bool :=
  art17_proposersOk proposers && consent && absMajority votes inOffice

/-! ## Art. 18 and 19 — mandate and substitution of the President -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 18 n.º 3 (vigor 2009-01-16). After resignation or end of the deputy's mandate, a new election within 15 days; (n.º 4) for the rest of the legislature. -/
def art18_newElectionTimely (daysSinceVacancy : Nat) : Bool := decide (daysSinceVacancy ≤ 15)

/-- Who substitutes the President. -/
inductive Art19Substitute
  | designatedVP | samePartyOrDesignatedVP | deputyOfMajorityParty
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 19 n.º 2 (vigor 1900-01-01). Illness or official impediment over seven days, or absence abroad: a VP of the President's party or the designated VP; otherwise (n.º 1) the designated VP; with all VPs also absent (n.º 3), a deputy named by the majority party. -/
def art19_substitute (illnessOrOfficialDays : Nat) (abroad vpsAllAbsent : Bool) : Art19Substitute :=
  if vpsAllAbsent then .deputyOfMajorityParty
  else if illnessOrOfficialDays > 7 || abroad then .samePartyOrDesignatedVP
  else .designatedVP

/-! ## Art. 24 — Conferência dos Representantes -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 24 n.º 5 (vigor 2012-01-22). Without consensus, a decision passes by majority of weighted votes (n.º 4: one vote per deputy represented) with an absolute majority of deputies in office represented. Reading: more for than against. -/
def art24_decisionPasses (represented inOffice forV against : Nat) (consensus : Bool) : Bool :=
  consensus || (absMajority represented inOffice && decide (forV > against))

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 24 n.º 5 (vigor 2012-01-22). Stricter reading: more than half of the weighted votes represented. -/
def art24_decisionPassesStrict (represented inOffice forV : Nat) (consensus : Bool) : Bool :=
  consensus || (absMajority represented inOffice && absMajority forV represented)

theorem art24_readings_differ :
    art24_decisionPasses 30 47 14 10 false = true ∧ art24_decisionPassesStrict 30 47 14 false = false := by decide

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 24 n.º 7 (vigor 2012-01-22). With a global time fixed under n.º 6, a single-party deputy gets at least five minutes. -/
def art24_singleRepTimeOk (globalTimeFixed : Bool) (minutes : Nat) : Bool :=
  !globalTimeFixed || decide (minutes ≥ 5)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 24 n.º 6 (vigor 2012-01-22). Group share of the global time, proportional to its deputies (rounding not stated: floor). -/
def art24_groupShare (globalMinutes groupDeputies allGroupDeputies : Nat) : Nat :=
  globalMinutes * groupDeputies / allGroupDeputies

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 24 n.º 9 (vigor 2012-01-22). Single-party deputies are heard at least 24 hours before the proposed order of the day. -/
def art24_hearingTimely (hoursBefore : Nat) : Bool := decide (hoursBefore ≥ 24)

/-! ## Art. 50 to 53 — sessions, suspensions, convocation -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 50 n.º 2 (vigor 1900-01-01). Normal functioning: 1 October to 31 July. -/
def art50_inNormalPeriod (t : Date) : Bool := decide (t.m ≥ 10 ∨ t.m ≤ 7)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 50 n.º 1 (vigor 1900-01-01). A legislative session (except the first) lasts a year from 1 October: the start year of the session containing `t`. -/
def art50_sessionStartYear (t : Date) : Nat := if t.m ≥ 10 then t.y else t.y - 1

theorem art50_august_september_out (t : Date) (h : t.m = 8 ∨ t.m = 9) :
    art50_inNormalPeriod t = false := by
  simp [art50_inNormalPeriod]; omega

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 51 n.º 2 (vigor 1900-01-01). In a session, at most three suspensions, none over 20 days (n.º 1: on the President's proposal, Conferência heard). -/
def art51_suspensionsValid (durations : List Nat) : Bool :=
  decide (durations.length ≤ 3) && durations.all (fun d => decide (d ≤ 20))

theorem art51_sum_le (l : List Nat) (h : l.all (fun d => decide (d ≤ 20)) = true) :
    l.sum ≤ 20 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp [List.all_cons] at h
    have := ih (by simpa using h.2)
    simp [List.sum_cons, List.length_cons]; omega

/-- At most 60 days of suspension per session. -/
theorem art51_total_le_60 (l : List Nat) (h : art51_suspensionsValid l = true) : l.sum ≤ 60 := by
  simp [art51_suspensionsValid, Bool.and_eq_true] at h
  have := art51_sum_le l (by simpa using h.2)
  omega

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 52 n.º 1 (vigor 1900-01-01). A committee may sit during a suspension if indispensable, the Assembly so decides and a majority of its members agree; (n.º 3) not required of the Comissão de Regimento e Mandatos acting under arts. 2 and 5. -/
def art52_committeeMaySit (regimentoUnderArts2or5 indispensable assemblyDecides : Bool)
    (agreeing members : Nat) : Bool :=
  regimentoUnderArts2or5 || (indispensable && assemblyDecides && absMajority agreeing members)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 52 n.º 2 (vigor 1900-01-01). The President may convene a committee in the 15 days before the session starts. -/
def art52_preparatoryConvocation (daysBeforeSessionStart : Nat) : Bool :=
  decide (1 ≤ daysBeforeSessionStart ∧ daysBeforeSessionStart ≤ 15)

/-- Who triggers an extraordinary plenary. -/
inductive Art53Initiative
  | presidentOrStandingCommittee | deputies (k : Nat) | regionalGovernment
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 53 b) (vigor 1900-01-01). Extraordinary convocation outside the art. 50 period: the President or Standing Committee, one third of the deputies, or the Regional Government. -/
def art53_mustConvene (i : Art53Initiative) (total : Nat) : Bool :=
  match i with
  | .presidentOrStandingCommittee => true
  | .deputies k => decide (3 * k ≥ total)
  | .regionalGovernment => true

theorem art53_one_third_47 :
    art53_mustConvene (.deputies 15) 47 = false ∧ art53_mustConvene (.deputies 16) 47 = true := by decide

/-! ## Art. 56, 58, 60 -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 56 n.º 1 (vigor 1900-01-01). Plenary and committee meetings are convened at least 48 hours ahead, unless set at a previous meeting. -/
def art56_convocationValid (setAtPreviousMeeting : Bool) (hoursAhead : Nat) : Bool :=
  setAtPreviousMeeting || decide (hoursAhead ≥ 48)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 58 n.º 1 (vigor 1900-01-01). Plenary quorum: a majority of the legal number of members; (n.º 2) committees: more than half of members. -/
def art58_quorum (present members : Nat) : Bool := absMajority present members

theorem art58_quorum_47 : art58_quorum 23 47 = false ∧ art58_quorum 24 47 = true := by decide

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 60 n.º 1 (vigor 2012-01-22). The order of the day is fixed at least 48 hours ahead. -/
def art60_agendaTimely (hoursAhead : Nat) : Bool := decide (hoursAhead ≥ 48)

/-! ## Art. 66 — agenda-setting rights -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 66 n.º 1 (vigor 2012-01-22). Plenary meetings per session whose agenda a group may fix, by size, as written: up to 7 → 1; 8 to 15 → 2; more than 16 → 3; `none` where no alínea applies. -/
def art66_meetings (deputies : Nat) : Option Nat :=
  if deputies ≤ 7 then some 1
  else if deputies ≤ 15 then some 2
  else if deputies > 16 then some 3
  else none

/-- Finding: a group of exactly 16 deputies falls in no alínea, so its number of meetings is not
defined. It keeps the right to set the agenda, which the body of art. 66 n.º 1 gives to all. -/
theorem art66_gap_exactly_16 (k : Nat) : art66_meetings k = none ↔ k = 16 := by
  unfold art66_meetings
  by_cases h1 : k ≤ 7 <;> by_cases h2 : k ≤ 15 <;> by_cases h3 : k > 16 <;> simp [h1, h2, h3] <;> omega

theorem art66_not_monotone :
    art66_meetings 15 = some 2 ∧ art66_meetings 16 = none ∧ art66_meetings 17 = some 3 := by decide

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 66 n.º 4 (vigor 2012-01-22). Announced in the Conferência by the 15th of a month, the right takes effect in the following month. -/
def art66_effectiveNextMonth (announced : Date) : Bool := decide (announced.d ≤ 15)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 66 n.º 6 (vigor 2012-01-22). After approval on the generality on the agenda day (n.º 5), specialty and final global votes within 30 days. -/
def art66_finalVoteTimely (approvedInGenerality : Bool) (days : Nat) : Bool :=
  !approvedInGenerality || decide (days ≤ 30)

/-! ## Art. 69, 73, 74 -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 69 n.º 2 (vigor 2012-01-22). Plenary meetings Tuesday to Friday (`Date.weekday`: 0 = Monday), unless the Assembly or Conferência decide otherwise. -/
def art69_plenaryDay (t : Date) (decidedOtherwise : Bool) : Bool :=
  decidedOtherwise || decide (1 ≤ t.weekday ∧ t.weekday ≤ 4)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 69 n.º 3 (vigor 2012-01-22). Votes take place at the last meeting of the week unless the Conferência decides otherwise; (n.º 4) the voting guide is distributed at least 24 hours ahead. -/
def art69_votingOk (isLastMeetingOfWeek conferenciaDecidedOtherwise : Bool) (guideHoursAhead : Nat) : Bool :=
  (isLastMeetingOfWeek || conferenciaDecidedOtherwise) && decide (guideHoursAhead ≥ 24)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 73 (vigor 1900-01-01). The closed list of grounds for interrupting a meeting. -/
inductive Art73Ground
  | breaks | restoreOrder | lackOfQuorum | groupInterruptionRight | properConduct
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 73 (vigor 1900-01-01). A meeting may be interrupted only by the President's decision and for a listed ground. -/
def art73_interruptionAllowed (byPresident : Bool) (ground : Option Art73Ground) : Bool :=
  byPresident && ground.isSome

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 74 n.º 1 (vigor 1900-01-01). A group's interruption request cannot be refused if the group has not yet used it in that meeting. -/
def art74_mustGrant (alreadyUsedThisMeeting : Bool) : Bool := !alreadyUsedThisMeeting

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 74 n.º 2 (vigor 1900-01-01). Maximum interruption: 5 minutes below one tenth of the deputies, 10 minutes above; `none` at exactly one tenth (no text). -/
def art74_maxMinutes (groupDeputies total : Nat) : Option Nat :=
  if 10 * groupDeputies < total then some 5
  else if 10 * groupDeputies > total then some 10
  else none

theorem art74_gap_iff (k n : Nat) : art74_maxMinutes k n = none ↔ 10 * k = n := by
  unfold art74_maxMinutes
  by_cases h1 : 10 * k < n <;> by_cases h2 : 10 * k > n <;> simp [h1, h2] <;> omega

theorem art74_no_gap_47 (k : Nat) : art74_maxMinutes k 47 ≠ none := by
  rw [Ne, art74_gap_iff]; omega

/-! ## Art. 81 and 82 -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 81 n.º 2 (vigor 2012-01-22). A voto is delivered at least 24 hours (working days only) before the next Plenary, unless (n.º 5) the Plenary exceptionally admits it; (n.º 6) the Mesa may refuse jocose, insulting or defamatory votos. -/
def art81_votoAdmitted (workingHoursAhead : Nat) (plenaryAdmitsLate refusedByMesa : Bool) : Bool :=
  !refusedByMesa && (decide (workingHoursAhead ≥ 24) || plenaryAdmitsLate)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 81 n.º 3 (vigor 2012-01-22). One deputy per party speaks for at most two minutes; (n.º 4) a party that did not speak may make an oral vote declaration of at most two minutes. -/
def art81_speechOk (partySpokeInDiscussion isVoteDeclaration : Bool) (minutes : Nat) : Bool :=
  decide (minutes ≤ 2) && (!isVoteDeclaration || !partySpokeInDiscussion)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 82 n.º 2 (vigor 1900-01-01). When matters of art. 68 are on the order of the day, their first part lasts at most two hours. -/
def art82_firstPartOk (art68Matters : Bool) (minutes : Nat) : Bool :=
  !art68Matters || decide (minutes ≤ 120)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 82 n.º 3 (vigor 1900-01-01). Prolongation for urgency, within 15 h to 19 h, at most three times a parliamentary week and never on its 1st day (`dayOfWeek` counted from 1). -/
def art82_prolongationAllowed (urgent : Bool) (dayOfWeek priorThisWeek fromHour toHour : Nat) : Bool :=
  urgent && decide (dayOfWeek ≠ 1) && decide (priorThisWeek < 3) &&
  decide (15 ≤ fromHour ∧ fromHour < toHour ∧ toHour ≤ 19)

theorem art82_never_first_day (u : Bool) (p a b : Nat) :
    art82_prolongationAllowed u 1 p a b = false := by
  simp [art82_prolongationAllowed]

end Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P019
