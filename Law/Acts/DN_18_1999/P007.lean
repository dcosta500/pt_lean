import Law.Common

/-!
# DN 18/1999 — Statutes of the ESEnfFG (anexo), batch 007: governing bodies and elections

## Articles formalized
All `[anexo]`, vigor 1900-01-01: 11, 13, 14, 15, 18, 19, 21, 22, 26, 35, 50, 51,
52, 54, 57, 58, 59, 60, 61.

## Modelling choices and readings
* Head counts are `Nat`. "Maioria absoluta" of a body = strictly more than half (`2*yes > n`);
  "dois terços" = `3*yes ≥ 2*n`; percentages of a corps are compared by cross-multiplication
  (no rounding: the statutes never say how a fractional subscriber count is rounded, art. 52 n.º 3
  only says the conselho directivo publishes the "número efectivo de subscritores").
* Business days ("dias úteis") are modelled as a `Nat` index on an abstract business-day calendar;
  hours (arts. 54, 57) as a `Nat` hour index. Which days are business days is outside the text.
* The method of Hondt (arts. 14 n.º 1, 26 n.º 1) is implemented directly; the statute gives no
  tie-break for equal quotients, so `dhondtBest` picks the first list (a modelling choice, not law).
* Judgment calls ("faltas justificadas", "julgado necessário", privacy/deontology) are `Bool` inputs.

## Findings
* Art. 15 c) and h): depends on the reading. By c) the deliberations are «tomadas por maioria
  absoluta da totalidade dos seus membros, salvo quando se dispuser de modo diferente»; by h), at
  a second call, the assembly may «deliberar desde que esteja presente um terço dos membros». If
  h) is only about presence, the majority of all members still applies and, with half of them or
  fewer present, nothing can pass (`assemblyPasses_other_false_if_at_most_half_present`,
  `second_call_quorum_reachable_below_majority`): the reduced quorum is of no use at its lower
  values. If h) is one of the cases where the text provides «de modo diferente», because it lets a
  third of the members «deliberar», the majority of all members does not apply to that meeting and
  there is no conflict; h) does not say which majority would.

## Notes (not findings)
* Art. 14 n.º 4 "mais de três faltas consecutivas ou cinco interpoladas": whether "mais de" also
  governs "cinco" is ambiguous; both readings are encoded and differ exactly at 5 interpolated
  absences (`absence_readings_differ_at_five`).
* Art. 14 n.º 1 requires suplentes "igual a 50%" of the efectivos, impossible exactly for an odd
  number of efectivos (`exact_half_impossible_odd`); art. 52 n.º 2 and art. 26 n.º 2 say "não
  inferior a / pelo menos 50%", which is used as the operative rule.
* Art. 15 g) and h) refer to "alíneas a) e m) do n.º 1 do artigo 13.º" (election of the mesa's
  vogais; four-year revision). Art. 13 n.º 1 n) (revision at any time) already requires a proposal
  by two thirds, so the cross-reference may have meant m) and n); read literally it still gives a
  coherent rule, so it is encoded literally.
* Art. 60 n.º 4 "Os membros referidos nas alíneas b) e a) são eleitos pelos seus pares": a) is the
  presidente do conselho directivo, a member by office; c)–e) get no selection rule. Probably meant
  b) to e). Encoded only as the composition (n.º 3) and the double-candidate list rule.
* Art. 18 n.º 4 / n.º 8 vs art. 52 n.º 1 and art. 51 n.º 3: if the electoral process starts with the
  announcement made exactly 30 business days ahead, the extended candidacy period of art. 18 n.º 8
  ends exactly on the art. 52 n.º 1 deadline (`cd_extended_period_fits_minimum_notice`); if the
  process "starts" later, the art. 18 windows can overrun art. 52.
* Art. 18 n.º 9 second round: a tie between the two lists leaves no one elected; no rule covers it.
* Art. 58 n.º 1 / 18 n.º 13 / 22 n.º 2 "renovados até ao máximo de dois mandatos consecutivos" is
  read as at most two consecutive mandates in total.
* Art. 61 is a spent transitional rule (first bodies after the 1999 statutes); encoded anyway.

## Left out
The purely attributive competences of arts. 13 n.º 1 a)–l), 21 n.os 1–2 and 3 a), c)–t), the CPA
cross-reference in art. 15 e), art. 54 n.º 2 (principles) and art. 59 n.os 6–7.
-/

namespace Law.Acts.DN_18_1999.P007

/-! ## Generic majorities -/

/-- Source: DN 18/1999 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Internal regulations of the governing
bodies need the absolute majority of the body's members. -/
def internalRegulationApproved (members yes : Nat) : Bool := 2 * yes > members

/-- Source: DN 18/1999 [anexo] art. 59 n.º 1 (vigor 1900-01-01). No body may deliberate without the
majority of its legal number of members (unless the statutes say otherwise). -/
def generalQuorum (legalMembers present : Nat) : Bool := 2 * present > legalMembers

/-- Source: DN 18/1999 [anexo] art. 59 n.os 2–3 (vigor 1900-01-01). Default rule: majority of the votes
cast; blank and null votes never count as votes cast. -/
def passesVotesCast (yes no _blank _null : Nat) : Bool := 2 * yes > yes + no

/-- Source: DN 18/1999 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Every vote concerning persons is by
secret ballot. -/
def secretBallotRequired (concernsPersons : Bool) : Bool := concernsPersons

/-- Source: DN 18/1999 [anexo] art. 59 n.º 5 (vigor 1900-01-01). A member of a deliberative body is
liable for unlawful deliberations unless absent or with opposition recorded in the minutes. -/
def memberLiable (present recordedOpposition : Bool) : Bool := present && !recordedOpposition

theorem blank_null_irrelevant (y n b1 b2 u1 u2 : Nat) :
    passesVotesCast y n b1 u1 = passesVotesCast y n b2 u2 := rfl

/-! ## Assembleia de escola (arts. 13–15) -/

/-- Source: DN 18/1999 [anexo] art. 13 n.º 1 m)–n) (vigor 1900-01-01). The assembleia may open the
revision of the Statutes four years after publication/last revision, or at any time on a proposal
of two thirds of its members. -/
def assemblyMayOpenRevision (yearsSincePublication members proposers : Nat) : Bool :=
  yearsSincePublication ≥ 4 || 3 * proposers ≥ 2 * members

/-- Source: DN 18/1999 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Right of the assembleia to information
on management matters of the conselho directivo: written, reasoned request, no breach of privacy or
professional deontology. -/
def assemblyInfoRight (withinCDCompetence inWriting reasoned violatesPrivacy violatesDeontology : Bool) :
    Bool :=
  withinCDCompetence && inWriting && reasoned && !violatesPrivacy && !violatesDeontology

/-- Source: DN 18/1999 [anexo] art. 13 n.º 3 (vigor 1900-01-01). After rejection of an activity plan or
annual report, new ones must be presented within at most 22 business days. -/
def newPlanDeadline (rejectionBD : Nat) : Nat := rejectionBD + 22

def newPlanOnTime (rejectionBD submissionBD : Nat) : Bool := submissionBD ≤ newPlanDeadline rejectionBD

/-- Source: DN 18/1999 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Assembly lists carry suplentes equal to
50 % of the efectivos (exact reading). -/
def assemblySubstitutesExact (efectivos suplentes : Nat) : Bool := 2 * suplentes == efectivos

theorem exact_half_impossible_odd (e s : Nat) (h : e % 2 = 1) :
    assemblySubstitutesExact e s = false := by
  simp [assemblySubstitutesExact]; omega

/-- Corps represented in the governing bodies. -/
inductive Corps | docente | naoDocente | estudante
  deriving DecidableEq, Repr

/-- Source: DN 18/1999 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Assembly mandate: three years for
teaching and non-teaching staff, one year for students. -/
def assemblyMandateYears : Corps → Nat
  | .docente => 3 | .naoDocente => 3 | .estudante => 1

/-- Readings of "mais de três faltas consecutivas ou cinco interpoladas". -/
inductive AbsenceReading | moreThanFive | fiveOrMore
  deriving DecidableEq, Repr

/-- Source: DN 18/1999 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Loss of assembly mandate for more than
three consecutive absences or (more than / at least) five interpolated ones, unless the assembleia
deems them justified. -/
def assemblyMandateLost (r : AbsenceReading) (consecutive interpolated : Nat) (justified : Bool) : Bool :=
  !justified &&
    (consecutive > 3 ||
      match r with
      | .moreThanFive => interpolated > 5
      | .fiveOrMore => interpolated ≥ 5)

theorem absence_readings_differ_at_five :
    assemblyMandateLost .moreThanFive 0 5 false = false ∧
    assemblyMandateLost .fiveOrMore 0 5 false = true := by decide

theorem absence_readings_agree_off_five (c i : Nat) (j : Bool) (h : i ≠ 5) :
    assemblyMandateLost .moreThanFive c i j = assemblyMandateLost .fiveOrMore c i j := by
  cases j <;> simp [assemblyMandateLost]
  by_cases h1 : c > 3 <;> simp [h1] <;> omega

/-- Source: DN 18/1999 [anexo] art. 14 n.º 5 (vigor 1900-01-01). With list and suplentes exhausted, a
new election by the corps is held only if the vacancies exceed half of that corps' seats. -/
def assemblyByElectionNeeded (seats vacancies remainingOnList : Nat) : Bool :=
  remainingOnList == 0 && 2 * vacancies > seats

theorem half_vacant_no_by_election (k : Nat) : assemblyByElectionNeeded (2 * k) k 0 = false := by
  simp [assemblyByElectionNeeded]

/-- Source: DN 18/1999 [anexo] art. 15 a), d) (vigor 1900-01-01). Mesa: the president plus three vogais
(one per corps); two ordinary meetings per year. -/
def mesaSize : Nat := 1 + 3
def assemblyOrdinaryMeetingsPerYear : Nat := 2

/-- Matters of art. 13 n.º 1 a) and m) carry a special regime in art. 15 g) and h). -/
inductive AssemblyMatter | electVogais | revisionAfterFourYears | other
  deriving DecidableEq, Repr

def AssemblyMatter.special : AssemblyMatter → Bool
  | .other => false | _ => true

/-- Source: DN 18/1999 [anexo] art. 15 c), g) (vigor 1900-01-01). Assembly deliberations: absolute
majority of all members; matters of art. 13 n.º 1 a) and m) need two thirds of the effective members. -/
def assemblyPasses (m : AssemblyMatter) (members yes : Nat) : Bool :=
  if m.special then 3 * yes ≥ 2 * members else 2 * yes > members

/-- Source: DN 18/1999 [anexo] art. 15 h) (vigor 1900-01-01). Second call, at least 24 hours after the
failed one: the assembly may deliberate with one third of its members present, except on the matters
of art. 13 n.º 1 a) and m). -/
def secondCallQuorum (m : AssemblyMatter) (members present hoursAfterFirst : Nat) : Bool :=
  hoursAfterFirst ≥ 24 && !m.special && 3 * present ≥ members

/-- Source: DN 18/1999 [anexo] art. 15 i) (vigor 1900-01-01). Two consecutive tied votes reject the
matter. -/
def rejectedByTies (firstTied secondTied : Bool) : Bool := firstTied && secondTied

/-- Source: DN 18/1999 [anexo] art. 15 f) (vigor 1900-01-01). A temporarily impeded president is
replaced by the teaching vogal. -/
def assemblyPresidentSubstitute : Corps := .docente

/-- With at most half of the members present, which the second-call quorum allows, no ordinary
deliberation reaches the absolute majority of all members of c). A conflict only if c) also
governs the second call. -/
theorem assemblyPasses_other_false_if_at_most_half_present (members present yes : Nat)
    (hy : yes ≤ present) (hp : 2 * present ≤ members) :
    assemblyPasses .other members yes = false := by
  simp [assemblyPasses, AssemblyMatter.special]; omega

theorem second_call_quorum_reachable_below_majority :
    ∃ members present, secondCallQuorum .other members present 24 = true ∧ 2 * present ≤ members ∧
      ∀ yes, yes ≤ present → assemblyPasses .other members yes = false :=
  ⟨12, 4, by decide, by decide, fun yes hy =>
    assemblyPasses_other_false_if_at_most_half_present 12 4 yes hy (by decide)⟩

/-! ## Method of Hondt (arts. 14 n.º 1, 26 n.º 1) -/

/-- Index of the list with the highest next quotient `v / (s+1)`; ties go to the first list
(modelling choice: the statute gives no tie-break). -/
def dhondtBest (votes seats : List Nat) : Nat :=
  go votes seats 0 0 0 0
where
  go : List Nat → List Nat → Nat → Nat → Nat → Nat → Nat
    | v :: vs, s :: ss, i, bi, bv, bs =>
      if v * (bs + 1) > bv * (s + 1) then go vs ss (i + 1) i v s else go vs ss (i + 1) bi bv bs
    | _, _, _, bi, _, _ => bi

/-- Source: DN 18/1999 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Seats allocated by the method of Hondt
(also art. 26 n.º 1). -/
def dhondt (votes : List Nat) : Nat → List Nat
  | 0 => votes.map (fun _ => 0)
  | n + 1 =>
    let s := dhondt votes n
    let i := dhondtBest votes s
    s.mapIdx (fun j x => if j = i then x + 1 else x)

example : dhondt [100, 80, 30] 5 = [3, 2, 0] := by decide

/-! ## Conselho directivo (arts. 18–19) -/

/-- Source: DN 18/1999 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Candidacy filed within 10 business days
of the start of the process, subscribed by at least 10 % of the corps. -/
def cdCandidacyValid (processStartBD filedBD corpsSize subscribers : Nat) : Bool :=
  filedBD ≤ processStartBD + 10 && 10 * subscribers ≥ corpsSize

/-- Source: DN 18/1999 [anexo] art. 18 n.º 8 (vigor 1900-01-01). If no candidacy appears, a new 10
business-day period opens in which half of the required subscribers suffice. -/
def cdExtendedCandidacyValid (processStartBD filedBD corpsSize subscribers : Nat) : Bool :=
  processStartBD + 10 < filedBD && filedBD ≤ processStartBD + 20 && 20 * subscribers ≥ corpsSize

/-- Source: DN 18/1999 [anexo] art. 18 n.os 3, 5, 7 (vigor 1900-01-01). The president is a professor of the
School named on the teaching list; the president has no suplente. -/
def cdPresidentEligible (isProfessor namedOnTeachingList : Bool) : Bool := isProfessor && namedOnTeachingList

/-- Source: DN 18/1999 [anexo] art. 18 n.º 9 (vigor 1900-01-01). First round: absolute majority of the
corps members in office; otherwise run-off between the two most voted lists, decided by absolute
majority of the votes cast. -/
def cdFirstRoundElected (membersInOffice votes : Nat) : Bool := 2 * votes > membersInOffice

def cdRunoffElected (votesThis votesOther : Nat) : Bool := 2 * votesThis > votesThis + votesOther

theorem cd_runoff_tie_elects_nobody (v : Nat) : cdRunoffElected v v = false := by
  simp [cdRunoffElected]; omega

/-- Source: DN 18/1999 [anexo] art. 18 n.º 11 (vigor 1900-01-01). CD mandate: three years, one year for
students. -/
def cdMandateYears : Corps → Nat
  | .estudante => 1 | _ => 3

/-- Source: DN 18/1999 [anexo] art. 18 n.º 12 (vigor 1900-01-01). A council elected mid-term only
completes the predecessor's mandate. -/
def interimMandateEnd (predecessorEndYear : Nat) : Nat := predecessorEndYear

/-- Source: DN 18/1999 [anexo] art. 18 n.º 13 (vigor 1900-01-01). The president may hold at most two
consecutive three-year mandates. -/
def cdPresidentMayStandAgain (consecutiveMandatesHeld : Nat) : Bool := consecutiveMandatesHeld < 2

/-- Source: DN 18/1999 [anexo] art. 19 a)–b) (vigor 1900-01-01). Monthly ordinary meetings outside the
holiday period; extraordinary ones when the president or the majority of members deem it necessary;
quorum is the majority of members. -/
def cdOrdinaryMeetingDue (inHolidayPeriod : Bool) : Bool := !inHolidayPeriod

def cdExtraordinaryMeeting (presidentDeemsNecessary : Bool) (members requesting : Nat) : Bool :=
  presidentDeemsNecessary || 2 * requesting > members

def cdQuorum (members present : Nat) : Bool := 2 * present > members

/-! ## Conselho científico and pedagógico (arts. 21, 22, 26) -/

/-- Source: DN 18/1999 [anexo] art. 21 n.º 3 b) (vigor 1900-01-01). Proposals to create or abolish
departments need a two-thirds qualified majority (read as of the council's members). -/
def departmentProposalPasses (members yes : Nat) : Bool := 3 * yes ≥ 2 * members

/-- Source: DN 18/1999 [anexo] art. 22 n.º 2 (vigor 1900-01-01). President of the conselho científico:
two-year mandate, at most two consecutive. -/
def ccPresidentMandateYears : Nat := 2
def ccPresidentMayStandAgain (consecutiveMandatesHeld : Nat) : Bool := consecutiveMandatesHeld < 2

/-- Source: DN 18/1999 [anexo] art. 26 n.os 2–3 (vigor 1900-01-01). Pedagogical council lists: suplentes
at least 50 % of efectivos for professors/assistants, equal to the efectivos for students. -/
def cpListValid (students : Bool) (efectivos suplentes : Nat) : Bool :=
  if students then suplentes == efectivos else 2 * suplentes ≥ efectivos

/-- Source: DN 18/1999 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Pedagogical council mandate: three years
for teachers, one for students. -/
def cpMandateYears (students : Bool) : Nat := if students then 1 else 3

/-- Maximum consecutive years in office under the two-consecutive-mandates cap. -/
def maxConsecutiveYears (mandateYears : Nat) : Nat := 2 * mandateYears

theorem president_caps :
    maxConsecutiveYears 3 = 6 ∧ maxConsecutiveYears ccPresidentMandateYears = 4 ∧
    maxConsecutiveYears (cdMandateYears .estudante) = 2 := by decide

/-! ## Conselho administrativo (art. 35) -/

/-- Source: DN 18/1999 [anexo] art. 35 a), c) (vigor 1900-01-01). The daily session (two members,
unanimity) may authorise purchases up to the per-authorisation direct-award ceiling (a parameter
from special legislation) or, whatever the value, those executing contracts or legal obligations. -/
def dailySessionAuthorises (ceiling value : Cents) (fromContractOrLegalDuty : Bool)
    (membersPresent : Nat) (unanimous : Bool) : Bool :=
  membersPresent ≥ 2 && unanimous && (fromContractOrLegalDuty || decide (value ≤ ceiling))

/-- Source: DN 18/1999 [anexo] art. 35 b)–c) (vigor 1900-01-01). Other sessions: monthly, or extraordinary
at any member's request; decisions by majority. -/
def adminExtraordinaryMeeting (anyMemberRequests : Bool) : Bool := anyMemberRequests

def adminOtherSessionPasses (votesCast yes : Nat) : Bool := 2 * yes > votesCast

/-- Source: DN 18/1999 [anexo] art. 35 c) (vigor 1900-01-01). Joint liability of members unless absent
or with recorded dissent. -/
def adminMemberJointlyLiable (present recordedDissent : Bool) : Bool := present && !recordedDissent

/-- Source: DN 18/1999 [anexo] art. 35 d) (vigor 1900-01-01). Fund requisitions and payment orders need
two members' signatures. -/
def paymentOrderValid (signatures : Nat) : Bool := signatures ≥ 2

/-! ## Electoral timetable (arts. 50–57), business-day indices -/

/-- Source: DN 18/1999 [anexo] art. 50 n.os 1–3 (vigor 1900-01-01). Electoral rolls published within 4
business days of scheduling; complaints open at least 3 business days; decided within 3. -/
def rollsTimely (schedulingBD publishedBD complaintsOpenBD complaintsCloseBD decidedBD : Nat) : Bool :=
  publishedBD ≤ schedulingBD + 4 && complaintsCloseBD ≥ complaintsOpenBD + 3 &&
    decidedBD ≤ complaintsCloseBD + 3

/-- Source: DN 18/1999 [anexo] art. 51 n.º 2 (vigor 1900-01-01). Elections fall between the 30th and the
45th business day of the school year. -/
def electionDateValid (bdOfSchoolYear : Nat) : Bool := 30 ≤ bdOfSchoolYear && bdOfSchoolYear ≤ 45

/-- Source: DN 18/1999 [anexo] art. 51 n.º 3 (vigor 1900-01-01). The election date is announced at least
30 business days ahead; public disclosure of candidacies never goes beyond the day before the eve
(calendar days). -/
def announcementTimely (announceBD electionBD : Nat) : Bool := announceBD + 30 ≤ electionBD

def disclosureEndsInTime (disclosureEndDay electionDay : Nat) : Bool := disclosureEndDay + 2 ≤ electionDay

/-- Source: DN 18/1999 [anexo] art. 52 n.os 1, 2, 3, 5 (vigor 1900-01-01). Lists filed with the CD
president at least 10 business days before the election, signed by 10 % of the corps, with
suplentes not fewer than 50 % of the efectivos (except CD lists); irregularities cured within two
business days of notice, on pain of rejection. -/
def listFiledInTime (filedBD electionBD : Nat) : Bool := filedBD + 10 ≤ electionBD

def listValid (forCD : Bool) (corpsSize subscribers efectivos suplentes : Nat) : Bool :=
  10 * subscribers ≥ corpsSize && (forCD || 2 * suplentes ≥ efectivos)

def irregularityCured (noticeBD cureBD : Nat) : Bool := cureBD ≤ noticeBD + 2

/-- Source: DN 18/1999 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Campaign runs from the 7th business day
before the election until 24 hours before the vote opens. -/
def campaignStartBD (electionBD : Nat) : Nat := electionBD - 7

def campaignEndHour (pollOpenHour : Nat) : Nat := pollOpenHour - 24

/-- Lists checked by the deadline and cured within two business days are settled before the campaign
starts (combining art. 52 n.os 1, 5 with art. 54 n.º 1). -/
theorem cured_lists_before_campaign (filedBD electionBD cureBD : Nat)
    (hf : listFiledInTime filedBD electionBD = true) (hc : irregularityCured filedBD cureBD = true) :
    cureBD < campaignStartBD electionBD := by
  simp [listFiledInTime, irregularityCured, campaignStartBD] at *; omega

/-- With the minimum notice of art. 51 n.º 3 and the process starting at the announcement, even the
extended CD candidacy period (art. 18 n.º 8) ends no later than the art. 52 n.º 1 deadline. -/
theorem cd_extended_period_fits_minimum_notice (announceBD electionBD filedBD corps subs : Nat)
    (ha : announcementTimely announceBD electionBD = true)
    (hc : cdExtendedCandidacyValid announceBD filedBD corps subs = true) :
    listFiledInTime filedBD electionBD = true := by
  simp [announcementTimely, cdExtendedCandidacyValid, listFiledInTime] at *; omega

/-- Source: DN 18/1999 [anexo] art. 57 n.os 1–2 (vigor 1900-01-01). Results posted within 24 hours of the
polls closing, report within the next 24 hours; results are then deemed approved except the election
of the CD president, which needs ministerial approval. -/
def resultsTimely (closeHour postedHour reportHour : Nat) : Bool :=
  postedHour ≤ closeHour + 24 && reportHour ≤ postedHour + 24

def resultsDeemedHomologated (reportDone isCDPresidentElection : Bool) : Bool :=
  reportDone && !isCDPresidentElection

/-! ## Mandates (art. 58) -/

/-- Source: DN 18/1999 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Mandates in the governing bodies may be
renewed up to two consecutive mandates. -/
def mayRenew (consecutiveMandatesHeld : Nat) : Bool := consecutiveMandatesHeld < 2

/-- Source: DN 18/1999 [anexo] art. 58 n.º 3 (vigor 1900-01-01). The mandate begins on the first business
day of the calendar year after the election (searched among the January days of that year). -/
def mandateStart (isBusinessDay : Date → Bool) (electionYear : Nat) : Option Date :=
  ((List.range 31).map (fun k => (⟨electionYear + 1, 1, k + 1⟩ : Date))).find? isBusinessDay

/-- Source: DN 18/1999 [anexo] art. 58 n.º 5 (vigor 1900-01-01). Renunciation is effective if
communicated in writing to the body's president (members of collegial bodies) or to the plenary of
the electing body (holders of single-person offices). -/
def renunciationValid (inWriting addressedToRightRecipient : Bool) : Bool :=
  inWriting && addressedToRightRecipient

/-- Source: DN 18/1999 [anexo] art. 58 n.º 8 (vigor 1900-01-01). After renunciation of a single-person
office, a new electoral period is scheduled within at most five business days. -/
def newElectoralPeriodTimely (renunciationBD scheduledBD : Nat) : Bool := scheduledBD ≤ renunciationBD + 5

/-- Source: DN 18/1999 [anexo] art. 58 n.º 9 (vigor 1900-01-01). Loss of mandate: permanent incapacity,
disciplinary penalty above reprimand, loss of the capacity in which elected, or absences above the
body's regulation limit. -/
def mandateLost (permanentIncapacity penaltyAboveReprimand lostCapacity : Bool)
    (absences absenceLimit : Nat) : Bool :=
  permanentIncapacity || penaltyAboveReprimand || lostCapacity || decide (absences > absenceLimit)

/-! ## Revision of the Statutes (art. 60) and first bodies (art. 61) -/

/-- Source: DN 18/1999 [anexo] art. 60 n.º 1 (vigor 1900-01-01). The Statutes may be revised four years
after publication/last revision, or by will of two thirds of the effective assembly members. -/
def revisionAllowed (yearsSince assemblyMembers supporters : Nat) : Bool :=
  yearsSince ≥ 4 || 3 * supporters ≥ 2 * assemblyMembers

/-- Source: DN 18/1999 [anexo] art. 60 n.os 3–5 (vigor 1900-01-01). Revision assembly: CD president, 3
professors, 2 assistants, 3 students, 1 non-teaching representative; candidate lists carry twice the
seats; approval by absolute majority of its members. -/
def revisionAssemblySize : Nat := 1 + 3 + 2 + 3 + 1

def revisionListValid (seats candidates : Nat) : Bool := candidates == 2 * seats

def revisionApproved (yes : Nat) : Bool := 2 * yes > revisionAssemblySize

theorem revision_needs_six (yes : Nat) : revisionApproved yes = true ↔ yes ≥ 6 := by
  simp [revisionApproved, revisionAssemblySize]; omega

/-- Under art. 13 n.º 1 m)–n) the assembleia's power to open a revision coincides with art. 60 n.º 1. -/
theorem revision_triggers_agree (y m p : Nat) : assemblyMayOpenRevision y m p = revisionAllowed y m p := rfl

/-- Source: DN 18/1999 [anexo] art. 61 (vigor 1900-01-01). The board draws up the electoral regulation
and holds the first elections within at most 60 days, holiday periods excluded. -/
def firstBodiesTimely (elapsedDays holidayDays : Nat) : Bool := elapsedDays - holidayDays ≤ 60

end Law.Acts.DN_18_1999.P007
