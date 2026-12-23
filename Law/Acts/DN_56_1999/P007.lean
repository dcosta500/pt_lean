import Law.Common
import Law.Prazos.Counting

/-!
# DN 56/1999 (estatutos da Escola): assembleia de escola, conselho directivo, conselho científico, conselho
# pedagógico, management instruments, general functioning rules and transitional elections

## Articles formalized
15 (composition of the assembleia de escola, 5 ex officio + 13 elected, mandates 3/2 years), 16 (two-thirds
majorities for suspension/dismissal of the conselho directivo and for the internal regulation), 17 (two ordinary
meetings, extraordinary meetings at the request of one third, composition of the mesa), 18 (resignation, suspension,
loss of mandate, replacements complete the mandate), 20 (election of the conselho directivo: lists 10 days before,
more than half of the votes expressed, run-off 8 days later, uninominal fallback, homologation), 21 (mandates, two
consecutive mandates, 90 days incapacity, intercalar election within 30 days), 23 (quorum of the conselho directivo),
25 (conselho científico: membership, cooptation, president, absolute majority, incompatibility), 27 (conselho
pedagógico 3+2+5, mandates, president among professores-coordenadores and adjuntos), 41 (annual plan, multi-year plan
of at least three years, annual report with accounts), 43 (substitution by the vice-president, 2 working days notice,
quorum and majority of votes expressed), 46 (transitional: first elections within 45 days, conselho directivo from
the 15th day after the assembly election). Nothing triaged (the triage file is empty).

## Modelling choices and readings
* Days are day numbers (`Nat`). "Até 10 dias antes" (art. 20 n.º 1 a)) is `filing + 10 ≤ election`; "oito dias
  depois" is `first + 8`; "no prazo de 30 dias" / "45 dias" are `≤ trigger + 30/45`; "a partir do 15.º dia após" is
  `≥ assemblyElection + 15`. The 2 working days of art. 43 n.º 2 (calendar `biz`) are counted back
  from the meeting: there are at least two from the day of the convocation, which counts, to the
  eve.
* Majorities: "dois terços" is `3 * yes ≥ 2 * members`; "maioria absoluta dos seus membros" / "maioria dos seus
  membros" is `2 * yes > members`; "mais de metade dos votos expressos" is `2 * v > expressed`. Which ballots count as
  "expressos" (blank votes or not) is left to the caller: `expressed` is an input.
* Art. 15 n.º 2 / art. 29 n.º 2 (read from the DB): the conselho consultivo is chaired by the president of the
  conselho directivo, so two ex officio seats (a) and d)) belong to the same person: 18 seats, 17 persons
  (`assembly_persons`).
* Art. 25 n.º 4 "não podendo o seu mandato ser renovado por mais de dois mandatos consecutivos" has two readings:
  at most two renewals (three consecutive mandates, `csPresCanStandLiteral`) or at most two consecutive mandates in
  all (`csPresCanStandStrict`); they differ exactly for a president who has held two consecutive mandates
  (`art25_readings_differ`).
* Judgment inputs ("motivo justificado", "fundamentação", homologation by the tutela, the presidency impediment) are
  `Bool` inputs.

## Findings
* `art18_no_loss_with_only_ordinary_meetings` (depends on the reading): art. 18 n.º 3 b) removes a
  member who misses «no período de um ano e sem motivo justificado, a mais de duas reuniões
  consecutivas», but art. 17 n.º 1 provides only «duas reuniões ordinárias anuais». If the «período
  de um ano» is the calendar or school year, in a year with no extraordinary meeting the ground can
  never be met, and a member can miss every meeting without justification. If it is any period of 12
  months, which may cross two school years, three ordinary meetings can fall within it when they are
  so spaced, and the ground can be met. The defect also disappears in the years with extraordinary
  meetings, which art. 17 n.º 2 allows and which count too.

## Notes (not findings)
* Art. 16 n.º 1 a) and art. 17 n.º 3-4: the mesa's president is the president of the conselho directivo by right,
  while n.º 4 says the mesa members «são eleitos por toda a assembleia»; read as covering the elected members only.
* Art. 20 n.º 2: no rule says who wins the run-off; with exactly two lists and `expressed` = list votes only, the
  first round fails only on a tie (`art20_two_lists_fail_only_on_tie`), so the run-off repeats the same contest.
  With a single list that fails the majority (only if blank votes count as expressed) there are no "duas listas mais
  votadas". Left as notes: the statute is silent rather than contradictory.
* Art. 46 n.ºs 2 and 4 together force the assembly election by day 30 after approval (`art46_feasible_iff`).
* Art. 23 n.º 2 (president or designated vice-president present, plus majority) is stricter than art. 43 n.º 3 and
  implies it (`art23_quorum_implies_art43`).
* Art. 27: students hold exactly half of the conselho pedagógico seats, so a regulation needs at least one
  non-student and one student vote (`art27_students_block`, `art27_students_alone_insufficient`).
* Vigor date 1900-01-01 is a DB artefact. Art. 46 is a spent transitional rule (1999), formalized as written.

## Left out
Art. 16 n.º 1, n.º 2 b) and c) and n.º 3 (competences of the assembly), art. 23 n.º 3 (minutes),
art. 25 n.os 5 and 6 (vice-president, secretary and commissions of the conselho científico), art. 27
n.os 2 and 5 (form of the election, vice-president and secretary of the conselho pedagógico), art.
41 n.º 1 (list of the instruments) and art. 46 n.º 1 (the former bodies stay until the new ones take
office).
-/

namespace Law.Acts.DN_56_1999.P007

open Law.Prazos

/-! ## Shared majorities -/

/-- Two-thirds of `members` (`3 * yes ≥ 2 * members`). -/
def twoThirds (yes members : Nat) : Bool := 2 * members ≤ 3 * yes

/-- More than half of `base`. -/
def moreThanHalf (yes base : Nat) : Bool := base < 2 * yes

/-! ## Art. 15 — assembleia de escola -/

/-- Electoral bodies (corpos). -/
inductive Corpo | docente | discente | naoDocente
  deriving DecidableEq, Repr

/-- Ex officio seats of the assembleia de escola. -/
inductive ExOfficio | presCD | presCC | presCP | presConsultivo | secretario
  deriving DecidableEq, Repr

/-- Source: DN 56/1999 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The five ex officio seats. -/
def exOfficioSeats : List ExOfficio := [.presCD, .presCC, .presCP, .presConsultivo, .secretario]

/-- Source: DN 56/1999 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Elected seats per body (5 docentes, 5 discentes, 3 não docentes). -/
def assemblyElectedSeats : Corpo → Nat
  | .docente => 5 | .discente => 5 | .naoDocente => 3

/-- Source: DN 56/1999 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Election by simple majority (plurality): a candidate beats another with more votes. -/
def pluralityBeats (votesA votesB : Nat) : Bool := votesB < votesA

/-- Source: DN 56/1999 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Mandate of elected members: 3 years, students 2. -/
def assemblyMandateYears : Corpo → Nat
  | .discente => 2 | _ => 3

/-- Source: DN 56/1999 [decreto] art. 29 n.º 2 (vigor 1900-01-01). The conselho consultivo is chaired by the president of the conselho directivo. -/
def holder : ExOfficio → ExOfficio
  | .presConsultivo => .presCD
  | x => x

/-- Source: DN 56/1999 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The ex officio seat of the consultivo's president is held by the conselho directivo's president. -/
def exOfficioPersons : List ExOfficio := (exOfficioSeats.map holder).eraseDups

/-- Total seats of the assembly. -/
def assemblySeats : Nat :=
  exOfficioSeats.length + assemblyElectedSeats .docente + assemblyElectedSeats .discente +
    assemblyElectedSeats .naoDocente

theorem assembly_seats : assemblySeats = 18 := by decide

/-- 18 seats but only 17 distinct persons (art. 15 n.º 2 with art. 29 n.º 2). -/
theorem assembly_persons :
    exOfficioPersons.length + assemblyElectedSeats .docente + assemblyElectedSeats .discente +
      assemblyElectedSeats .naoDocente = 17 := by decide

/-! ## Art. 16 — competences requiring qualified majorities -/

/-- Source: DN 56/1999 [decreto] art. 16 n.º 2 a) (vigor 1900-01-01). Suspension or dismissal of the conselho directivo (or a member): reasoned and approved by at least two thirds of the effective members. -/
def dismissalApproved (fundamentada : Bool) (yes effectiveMembers : Nat) : Bool :=
  fundamentada && twoThirds yes effectiveMembers

/-- Source: DN 56/1999 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The internal regulation is approved by two thirds of the members. -/
def assemblyRegulationApproved (yes members : Nat) : Bool := twoThirds yes members

/-- With the full 18-seat assembly, 12 votes are needed and suffice. -/
theorem art16_threshold_18 (yes : Nat) : dismissalApproved true yes 18 = true ↔ 12 ≤ yes := by
  simp [dismissalApproved, twoThirds]; omega

/-! ## Art. 17 — meetings and mesa -/

/-- Source: DN 56/1999 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Two ordinary meetings a year. -/
def ordinaryMeetingsPerYear : Nat := 2

/-- Source: DN 56/1999 [decreto] art. 17 n.º 2 (vigor 1900-01-01). An extraordinary meeting may be held at the request of one third of the members, on the president's initiative or at the request of the conselho directivo. -/
def extraordinaryMeetingAllowed (requesters members : Nat) (presidentInitiative cdRequest : Bool) : Bool :=
  decide (members ≤ 3 * requesters) || presidentInitiative || cdRequest

/-- A proposed mesa of the assembly. -/
structure Mesa where
  presidentIsPresCD : Bool
  vicePresidentCorpo : Corpo
  hasNaoDocenteRep : Bool
  hasDiscenteRep : Bool
  electedAtFirstMeeting : Bool
  electedByWholeAssembly : Bool

/-- Source: DN 56/1999 [decreto] art. 17 n.ºs 3 e 4 (vigor 1900-01-01). The mesa: president of the conselho directivo presiding, a vice-president who must be a docente, a non-teaching and a student representative, elected by the whole assembly at the first meeting of the mandate. -/
def mesaValid (m : Mesa) : Bool :=
  m.presidentIsPresCD && m.vicePresidentCorpo == .docente && m.hasNaoDocenteRep && m.hasDiscenteRep &&
    m.electedAtFirstMeeting && m.electedByWholeAssembly

/-! ## Art. 18 — resignation, suspension, loss of mandate -/

/-- Source: DN 56/1999 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Resignation by written, justified declaration. -/
def resignationValid (written justified : Bool) : Bool := written && justified

/-- Source: DN 56/1999 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Mandate suspended while the member is temporarily barred by law. -/
def mandateSuspended (legallyImpededNow : Bool) : Bool := legallyImpededNow

/-- Source: DN 56/1999 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Loss of mandate: change of the capacity in which the member sat, or more than two consecutive unjustified absences within a year. -/
def assemblyLosesMandate (changedCapacity : Bool) (consecutiveUnjustifiedInYear : Nat) : Bool :=
  changedCapacity || decide (2 < consecutiveUnjustifiedInYear)

/-- Source: DN 56/1999 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Members elected to fill vacancies only complete the outgoing member's mandate. -/
def replacementMandateEnd (outgoingMandateEnd _electionDay : Nat) : Nat := outgoingMandateEnd

/-- Finding (depends on the reading): if the «período de um ano» of art. 18 n.º 3 b) is the calendar
or school year and its meetings are only the ordinary ones (at most two), absences within the year
are at most two and the ground can never apply. If it is any 12 months, or there are extraordinary
meetings, it can. -/
theorem art18_no_loss_with_only_ordinary_meetings (meetingsInYear absences : Nat)
    (hm : meetingsInYear ≤ ordinaryMeetingsPerYear) (ha : absences ≤ meetingsInYear) :
    assemblyLosesMandate false absences = false := by
  simp [assemblyLosesMandate, ordinaryMeetingsPerYear] at *; omega

/-! ## Art. 20 — election of the conselho directivo -/

/-- Source: DN 56/1999 [decreto] art. 20 n.º 1 a) (vigor 1900-01-01). Lists must be filed at least 10 days before the election day. -/
def listFiledInTime (filingDay electionDay : Nat) : Bool := decide (filingDay + 10 ≤ electionDay)

/-- Outcome of the first round. -/
inductive CDOutcome
  | uninominal            -- no lists: uninominal ballot
  | elected (list : Nat)  -- index of the winning list
  | runoff (day : Nat)    -- run-off between the two most voted lists on this day
  deriving DecidableEq, Repr

/-- Index of the first list with more than half of the votes expressed, if any. -/
def firstMajority : List Nat → Nat → Nat → Option Nat
  | [], _, _ => none
  | v :: vs, e, i => if moreThanHalf v e then some i else firstMajority vs e (i + 1)

/-- Source: DN 56/1999 [decreto] art. 20 n.ºs 2 e 3 (vigor 1900-01-01). No lists: uninominal ballot; a list with more than half of the votes expressed is elected; otherwise a run-off between the two most voted lists eight days later. -/
def cdFirstRound (listVotes : List Nat) (expressed firstDay : Nat) : CDOutcome :=
  if listVotes.isEmpty then .uninominal
  else match firstMajority listVotes expressed 0 with
    | some i => .elected i
    | none => .runoff (firstDay + 8)

/-- Source: DN 56/1999 [decreto] art. 20 n.º 4 (vigor 1900-01-01). The election of the president requires homologation by the tutela. -/
def cdPresidentInOffice (elected homologated : Bool) : Bool := elected && homologated

/-- With two lists and only list votes counted as expressed, the first round fails only on a tie. -/
theorem art20_two_lists_fail_only_on_tie (a b d : Nat) :
    cdFirstRound [a, b] (a + b) d = .runoff (d + 8) ↔ a = b := by
  by_cases h1 : a + b < 2 * a
  · have : ¬ a = b := by omega
    simp [cdFirstRound, firstMajority, moreThanHalf, h1, this]
  · by_cases h2 : a + b < 2 * b
    · have : ¬ a = b := by omega
      simp [cdFirstRound, firstMajority, moreThanHalf, h1, h2, this]
    · have : a = b := by omega
      subst this
      have h3 : ¬ a + a < 2 * a := by omega
      simp [cdFirstRound, firstMajority, moreThanHalf, h3]

/-! ## Art. 21 — mandate of the conselho directivo -/

/-- Source: DN 56/1999 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Mandate: 3 years, students 2. -/
def cdMandateYears : Corpo → Nat
  | .discente => 2 | _ => 3

/-- Source: DN 56/1999 [decreto] art. 21 n.º 2 (vigor 1900-01-01). No more than two consecutive mandates: a further consecutive mandate is allowed only after fewer than two. -/
def cdMayServeAgain (consecutiveMandatesServed : Nat) : Bool := decide (consecutiveMandatesServed < 2)

/-- Source: DN 56/1999 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Temporary impossibility of the president: a vice-president designated by him takes over. -/
def cdActingPresident (presidentImpeded vpDesignated : Bool) : Bool := presidentImpeded && vpDesignated

/-- Source: DN 56/1999 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Incapacity beyond 90 days: the assembleia de escola must pronounce on substitution and an intercalar election. -/
def assemblyMustPronounce (incapacityDays : Nat) : Bool := decide (90 < incapacityDays)

/-- Source: DN 56/1999 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Vacancy, resignation, permanent incapacity or art. 24 cases: intercalar election determined within 30 days. -/
def intercalarInTime (triggerDay determinationDay : Nat) : Bool := decide (determinationDay ≤ triggerDay + 30)

/-- Source: DN 56/1999 [decreto] art. 21 n.º 6 (vigor 1900-01-01). Members elected under n.ºs 4 and 5 only complete the previous mandate. -/
def cdIntercalarMandateEnd (previousMandateEnd : Nat) : Nat := previousMandateEnd

/-! ## Art. 23 — quorum of the conselho directivo -/

/-- Source: DN 56/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Extraordinary meetings when the president, or a majority of the members, deem it necessary. -/
def cdExtraordinary (presidentDecides : Bool) (requesters members : Nat) : Bool :=
  presidentDecides || moreThanHalf requesters members

/-- Source: DN 56/1999 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Plenary quorum: the president (or, when impeded, the vice-president he designated) present, and a majority of members. -/
def cdQuorum (presidentPresent presidentImpeded designatedVpPresent : Bool) (present members : Nat) : Bool :=
  (presidentPresent || (presidentImpeded && designatedVpPresent)) && moreThanHalf present members

/-! ## Art. 25 — conselho científico -/

/-- Source: DN 56/1999 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Members by right: the president of the conselho directivo and professors in service at the School. -/
def csMemberByRight (isPresCD isProfessorInService : Bool) : Bool := isPresCD || isProfessorInService

/-- Coopted candidates. -/
inductive CooptKind | externalProfessor | researcher | recognisedExpert | other
  deriving DecidableEq, Repr

/-- Source: DN 56/1999 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Cooptation: one of the three categories, proposed by the president of the conselho directivo and approved by the conselho científico. -/
def csCooptValid (k : CooptKind) (proposedByPresCD approvedByCS : Bool) : Bool :=
  k != .other && proposedByPresCD && approvedByCS

/-- Source: DN 56/1999 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Invited teachers participate without voting rights. -/
def csHasVote (memberByRight coopted invited : Bool) : Bool := (memberByRight || coopted) && !invited

/-- Source: DN 56/1999 [decreto] art. 25 n.º 4 (vigor 1900-01-01). President elected every three years. -/
def csPresidentTermYears : Nat := 3

/-- Source: DN 56/1999 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Literal reading: at most two renewals, so a president who has held `held` consecutive mandates may stand again iff `held ≤ 2`. -/
def csPresCanStandLiteral (held : Nat) : Bool := decide (held ≤ 2)

/-- Source: DN 56/1999 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Strict reading: at most two consecutive mandates in all. -/
def csPresCanStandStrict (held : Nat) : Bool := decide (held < 2)

theorem art25_readings_differ (held : Nat) :
    csPresCanStandLiteral held ≠ csPresCanStandStrict held ↔ held = 2 := by
  simp [csPresCanStandLiteral, csPresCanStandStrict]; omega

/-- Source: DN 56/1999 [decreto] art. 25 n.º 7 (vigor 1900-01-01). The internal regulation needs an absolute majority of the members. -/
def csRegulationApproved (yes members : Nat) : Bool := moreThanHalf yes members

/-- Source: DN 56/1999 [decreto] art. 25 n.º 8 (vigor 1900-01-01). The presidencies of the conselho científico and pedagógico cannot be held by the same person. -/
def presidenciesCompatible (presCS presCP : Nat) : Bool := presCS != presCP

/-! ## Art. 27 — conselho pedagógico -/

/-- Teacher categories relevant for art. 27. -/
inductive TeacherCat | coordenador | adjunto | assistente
  deriving DecidableEq, Repr

/-- Representation on the conselho pedagógico. -/
inductive CPGroup | professores | assistentes | estudantes
  deriving DecidableEq, Repr

/-- Source: DN 56/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Seats: 3 professors, 2 assistants, 5 students. -/
def cpSeats : CPGroup → Nat
  | .professores => 3 | .assistentes => 2 | .estudantes => 5

/-- Source: DN 56/1999 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Mandate: 3 years, students 2. -/
def cpMandateYears : CPGroup → Nat
  | .estudantes => 2 | _ => 3

/-- Source: DN 56/1999 [decreto] art. 27 n.º 4 (vigor 1900-01-01). The president (3-year term) is elected by all members from among the professores-coordenadores and adjuntos sitting on the council. -/
def cpPresidentEligible (sitsOnCP : Bool) (c : TeacherCat) : Bool :=
  sitsOnCP && (c == .coordenador || c == .adjunto)

/-- Source: DN 56/1999 [decreto] art. 27 n.º 6 (vigor 1900-01-01). The internal regulation needs a majority of the members. -/
def cpRegulationApproved (yes members : Nat) : Bool := moreThanHalf yes members

def cpTotal : Nat := cpSeats .professores + cpSeats .assistentes + cpSeats .estudantes

/-- Students hold exactly half the seats: unanimous student opposition blocks the regulation. -/
theorem art27_students_block (yes : Nat) (h : yes ≤ cpTotal - cpSeats .estudantes) :
    cpRegulationApproved yes cpTotal = false := by
  simp [cpRegulationApproved, moreThanHalf, cpTotal, cpSeats] at *; omega

theorem art27_students_alone_insufficient :
    cpRegulationApproved (cpSeats .estudantes) cpTotal = false := by decide

/-! ## Art. 41 — management instruments -/

/-- Source: DN 56/1999 [decreto] art. 41 n.ºs 2 a 4 (vigor 1900-01-01). The activity plan is annual, the multi-year development plan covers never less than three years, and the activity report at the end of each economic year annexes the accounts. -/
def instrumentsValid (activityPlanYears multiYearPlanYears : Nat) (reportHasAccounts : Bool) : Bool :=
  activityPlanYears == 1 && decide (3 ≤ multiYearPlanYears) && reportHasAccounts

/-! ## Art. 43 — functioning of the organs -/

/-- Source: DN 56/1999 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Where a vice-president exists, he substitutes the president in absences and impediments. -/
def chairsMeeting (presidentAvailable hasVicePresident : Bool) : Option Bool :=
  if presidentAvailable then some true else if hasVicePresident then some false else none

/-- Convocation at least two working days ahead, counted back from the meeting, with the agenda
sent to all members.

Source: DN 56/1999 [decreto] art. 43 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def convocationValid (biz : Nat → Bool) (convocationDay meetingDay : Nat)
    (agendaSentToAll : Bool) : Bool :=
  decide (addC biz (convocationDay - 1) 2 < meetingDay) && agendaSentToAll

/-- For a meeting on Tuesday 17 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let convened := fun day : Law.Date =>
      convocationValid pt.biz day.toDays (Law.Date.toDays ⟨2026, 3, 17⟩) true
    convened ⟨2026, 3, 15⟩ = false ∧ convened ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DN 56/1999 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def generalQuorum (present members : Nat) : Bool := moreThanHalf present members

/-- Source: DN 56/1999 [decreto] art. 43 n.º 3 (vigor 1900-01-01). Approval by majority of votes expressed, unless a qualified majority applies (given as a predicate). -/
def generalApproved (qualified : Option (Nat → Bool)) (yes expressed : Nat) : Bool :=
  match qualified with
  | some q => q yes
  | none => moreThanHalf yes expressed

theorem art23_quorum_implies_art43 (pp pi vp : Bool) (present members : Nat) :
    cdQuorum pp pi vp present members = true → generalQuorum present members = true := by
  intro h
  unfold cdQuorum at h
  simp only [Bool.and_eq_true] at h
  exact h.2

/-! ## Art. 46 — transitional elections -/

/-- Source: DN 56/1999 [decreto] art. 46 n.º 2 (vigor 1900-01-01). First election of the assembly and of the conselho directivo within 45 days after approval of the statutes. -/
def firstElectionInTime (approvalDay electionDay : Nat) : Bool := decide (electionDay ≤ approvalDay + 45)

/-- Source: DN 56/1999 [decreto] art. 46 n.º 4 (vigor 1900-01-01). The conselho directivo election only from the 15th day after the assembly election. -/
def cdElectionNotTooEarly (assemblyDay cdDay : Nat) : Bool := decide (assemblyDay + 15 ≤ cdDay)

/-- Source: DN 56/1999 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The electoral commission named by the current management organ must cover the three bodies of electors. -/
def electoralCommissionValid (hasDocente hasDiscente hasNaoDocente : Bool) : Bool :=
  hasDocente && hasDiscente && hasNaoDocente

/-- Both transitional elections can be held in time iff the assembly is elected by day 30 after approval. -/
theorem art46_feasible_iff (approval asm : Nat) :
    (∃ cd, firstElectionInTime approval asm = true ∧ firstElectionInTime approval cd = true ∧
      cdElectionNotTooEarly asm cd = true) ↔ asm ≤ approval + 30 := by
  simp only [firstElectionInTime, cdElectionNotTooEarly, decide_eq_true_eq]
  constructor
  · rintro ⟨cd, _, h2, h3⟩; omega
  · intro h; exact ⟨asm + 15, by omega, by omega, by omega⟩

end Law.Acts.DN_56_1999.P007
