import Law.Common

/-!
# RAR 20/1990 (Convention on the Rights of the Child): definition of child, juvenile sentencing,
# armed conflict ages, the Committee, reporting, amendment and denunciation

## Articles formalized
1 (who is a child), 37 (no death penalty / life without release for offences under 18; conditions of deprivation of
liberty; separation from adults; family contact), 38 (ages 15 and 18 in armed conflict; priority to the oldest recruits),
43 (Committee: 18 members, nomination, election calendar, quorum and majority, four-year terms, staggering of the first
election, vacancies, two-year secretariat), 44 (initial report within two years, then every five years; base information;
Committee report every two years), 50 (amendment: one-third for a conference, majority of present and voting, entry into
force on approval by the General Assembly and acceptance by two thirds; binding only on accepting States), 52 (denunciation
takes effect one year after receipt).

## Modelling choices and readings
* Ages are completed years (`Nat`). Art. 1: "menor de 18 anos" is `age < 18`; the applicable law's age of majority is a
  parameter `majority`, and "atingir a maioridade mais cedo" removes child status once `majority ≤ age`.
* Art. 38 n.º 3: "não tenham a idade de 15 anos" is `age < 15`; the priority group "superior a 15 anos e inferior a 18" is
  read, in completed years, as `15 ≤ age < 18` (a person aged 15 years and some months is above 15). With completed years
  read strictly (`15 < age`) a recruit aged exactly 15 would fall outside the priority rule; we note this, not a finding.
* Periods in months (art. 43 n.º 4, art. 44, art. 50 n.º 1) are counted on a month timeline (`Nat` = month index);
  the Convention gives no day-counting rule. Art. 52's year is computed on dates with `addYears`, clamping 29 February to
  28 February (modelling choice).
* Art. 43 n.º 5: a candidate is elected iff it has an absolute majority of the votes of those present and voting
  (`2 * votes > voting`) and fewer than `seats` candidates have strictly more votes ("maior número de votos").
* Judgement-laden facts (lawfulness, arbitrariness, last resort, best interest, exceptional circumstances, approval by the
  General Assembly) are `Bool` inputs.
* Art. 44 n.º 1 b) "de cinco em cinco anos" does not say from when: two readings are modelled (from the two-year deadline,
  or from the actual submission of the previous report) and shown to differ (`art44_readings_differ`).

## Notes (not findings)
* Art. 37 a) protects by age at the offence (under 18), not by child status: someone who reached majority earlier under
  the applicable law (art. 1) is no longer a child yet is still protected (`art37_wider_than_child`).
* Art. 38 n.os 2 and 3 use 15, not the 18 of art. 1: a child of 15–17 may be recruited and the duty of n.º 2 does not cover
  them (`art38_gap_15_to_17`). This is the Convention's deliberate choice, not an inconsistency.
* Art. 43: 18 seats with five shortened first terms make the biennial elections alternate between 5 and 13 seats
  (`art43_alternation`). The first-election sentences of n.os 4 and 6 are spent.
* Art. 43 n.º 5 has no rule for ties at the last seat or for seats left unfilled when too few candidates reach an absolute
  majority (`art43_may_underfill`, `art43_tie_overfills`); further ballots are a matter of procedure.
* Art. 43 n.º 4: the invitation four months ahead plus the two-month nomination window always leave at least two months
  for the alphabetical list (`art43_list_time`).

## Findings
None.

## Left out
Art. 37 d) (procedural rights, no decidable condition beyond their existence); art. 38 n.os 1 and 4 (general duties);
art. 43 n.os 1, 8, 10 to 12 (organisation, venue, staff, emoluments); art. 44 n.os 2, 4 and 6 (content, requests,
dissemination). Art. 54 is triaged.
-/

namespace Law.Acts.RAR_20_1990.P007

open Law

/-! ## Art. 1 -/

/-- Source: RAR 20/1990 [corpo] art. 1 (vigor 1900-01-01). A child is a person under 18 unless majority is attained
earlier under the applicable law (`majority` = age of majority under that law). -/
def isChild (age majority : Nat) : Bool := age < 18 && age < majority

theorem child_under_18 (age m : Nat) (h : isChild age m = true) : age < 18 := by
  simp [isChild] at h; omega

theorem child_iff_under18_when_majority_late (age m : Nat) (hm : 18 ≤ m) :
    isChild age m = true ↔ age < 18 := by
  simp [isChild]; omega

/-! ## Art. 37 -/

/-- Source: RAR 20/1990 [corpo] art. 37 a) (vigor 1900-01-01). Death penalty or life imprisonment without possibility of
release may not be imposed for an offence committed under 18 (age at the time of the offence). -/
def severeSentenceBarred (ageAtOffence : Nat) : Bool := ageAtOffence < 18

/-- Source: RAR 20/1990 [corpo] art. 37 b) (vigor 1900-01-01). Arrest, detention or imprisonment of a child is permitted
only if lawful, not arbitrary, used as a last resort and for the shortest appropriate time. -/
def detentionPermitted (lawful arbitrary lastResort shortest : Bool) : Bool :=
  lawful && !arbitrary && lastResort && shortest

/-- Source: RAR 20/1990 [corpo] art. 37 c) (vigor 1900-01-01). A child deprived of liberty is separated from adults unless
the child's best interest makes it inadvisable. -/
def mustSeparateFromAdults (bestInterestAgainst : Bool) : Bool := !bestInterestAgainst

/-- Source: RAR 20/1990 [corpo] art. 37 c) (vigor 1900-01-01). Right to contact with family by correspondence and visits,
save in exceptional circumstances. -/
def familyContactRight (exceptional : Bool) : Bool := !exceptional

/-- Art. 37 a) is wider than child status: a 17-year-old who reached majority at 16 is not a child but is protected. -/
theorem art37_wider_than_child :
    isChild 17 16 = false ∧ severeSentenceBarred 17 = true := by decide

theorem art37_children_protected (age m : Nat) (h : isChild age m = true) :
    severeSentenceBarred age = true := by
  simp [isChild, severeSentenceBarred] at *; omega

theorem art37_detention_any_failure (l a r s : Bool) :
    detentionPermitted l a r s = true ↔ (l = true ∧ a = false ∧ r = true ∧ s = true) := by
  cases l <;> cases a <;> cases r <;> cases s <;> decide

/-! ## Art. 38 -/

/-- Source: RAR 20/1990 [corpo] art. 38 n.º 2 (vigor 1900-01-01). States must ensure no person under 15 takes a direct
part in hostilities. -/
def directParticipationBarred (age : Nat) : Bool := age < 15

/-- Source: RAR 20/1990 [corpo] art. 38 n.º 3 (vigor 1900-01-01). No recruitment into the armed forces of persons who have
not attained 15. -/
def recruitmentPermitted (age : Nat) : Bool := 15 ≤ age

/-- Source: RAR 20/1990 [corpo] art. 38 n.º 3 (vigor 1900-01-01). The priority group: aged over 15 and under 18
(completed years, `15 ≤ age < 18`). -/
def priorityGroup (age : Nat) : Bool := 15 ≤ age && age < 18

/-- Source: RAR 20/1990 [corpo] art. 38 n.º 3 (vigor 1900-01-01). A recruitment respects the priority to the oldest if no
recruit of the priority group is younger than a passed-over member of the group, and nobody under 15 is recruited. -/
def respectsPriority (recruited passedOver : List Nat) : Bool :=
  recruited.all recruitmentPermitted &&
  recruited.all (fun p => !priorityGroup p || passedOver.all (fun q => !priorityGroup q || q ≤ p))

theorem art38_recruits_not_in_hostilities_bar (age : Nat) (h : recruitmentPermitted age = true) :
    directParticipationBarred age = false := by
  simp [recruitmentPermitted, directParticipationBarred] at *; omega

/-- Ages 15–17 are children (with majority at 18) yet neither n.º 2 nor the recruitment bar of n.º 3 covers them. -/
theorem art38_gap_15_to_17 (age : Nat) (h1 : 15 ≤ age) (h2 : age < 18) :
    isChild age 18 = true ∧ directParticipationBarred age = false ∧ recruitmentPermitted age = true := by
  simp [isChild, directParticipationBarred, recruitmentPermitted]; omega

example : respectsPriority [17, 20] [16, 15] = true := by decide
example : respectsPriority [16] [17] = false := by decide
example : respectsPriority [14] [] = false := by decide

/-! ## Art. 43 -/

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Number of members of the Committee. -/
def committeeSize : Nat := 18

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Each State Party may nominate one expert from among its
own nationals. -/
def nominationValid (nominees : Nat) (nationalOfState : Bool) : Bool := nominees ≤ 1 && nationalOfState

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 4 (vigor 1900-01-01). The first election is held within six months of the
Convention's entry into force (month timeline). -/
def firstElectionInTime (entryIntoForce election : Nat) : Bool :=
  entryIntoForce ≤ election && election ≤ entryIntoForce + 6

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 4 (vigor 1900-01-01). Elections every two years after the first:
the `k`-th election (k = 0 first) is due at month `first + 24 k`. -/
def electionMonth (first k : Nat) : Nat := first + 24 * k

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 4 (vigor 1900-01-01). The invitation is sent at least four months before the
election; nominations are due within two months of it. -/
def invitationInTime (invitation election : Nat) : Bool := invitation + 4 ≤ election

def nominationDeadline (invitation : Nat) : Nat := invitation + 2

theorem art43_list_time (inv el : Nat) (h : invitationInTime inv el = true) :
    nominationDeadline inv + 2 ≤ el := by
  simp [invitationInTime, nominationDeadline] at *; omega

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 5 (vigor 1900-01-01). Quorum of a meeting of States Parties: two thirds of the
States Parties. -/
def quorum (present parties : Nat) : Bool := 2 * parties ≤ 3 * present

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 5 (vigor 1900-01-01). A candidate (index `i` in `votes`) is elected iff
it has an absolute majority of the votes of those present and voting and fewer than `seats` candidates got more votes. -/
def elected (votes : List Nat) (voting seats i : Nat) : Bool :=
  let v := votes.getD i 0
  2 * v > voting && (votes.filter (fun w => w > v)).length < seats

def electedCount (votes : List Nat) (voting seats : Nat) : Nat :=
  ((List.range votes.length).filter (elected votes voting seats)).length

/-- Scattered votes: three candidates, five voters, two seats; nobody reaches an absolute majority. -/
theorem art43_may_underfill : electedCount [2, 2, 1] 5 2 = 0 := by decide

/-- A tie at the last seat: one seat, both candidates hold an absolute majority of the (multi-vote) ballots. -/
theorem art43_tie_overfills : electedCount [6, 6] 10 1 = 2 := by decide

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 6 (vigor 1900-01-01). Term of a member in years: four, except five members of
the first election whose term ends after two years (seats `0..4`). -/
def firstTermYears (seat : Nat) : Nat := if seat < 5 then 2 else 4

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 6 (vigor 1900-01-01). Seat `s` falls vacant at the biennial election `k ≥ 1`
(year `2k` after the first election) when its current four-year term ends there. -/
def seatUpAt (seat k : Nat) : Bool :=
  0 < k && firstTermYears seat ≤ 2 * k && (2 * k - firstTermYears seat) % 4 == 0

def seatsUpAt (k : Nat) : Nat := ((List.range committeeSize).filter (fun s => seatUpAt s k)).length

/-- Biennial elections alternate between 5 and 13 seats. -/
theorem art43_alternation :
    ∀ k, k < 40 → seatsUpAt (k + 1) = (if k % 2 = 0 then 5 else 13) := by decide

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 7 (vigor 1900-01-01). A vacancy is filled by an expert designated by the
nominating State, among its nationals, subject to the Committee's approval, for the rest of the term. -/
def vacancyFilled (designatedByNominatingState national committeeApproves : Bool) : Bool :=
  designatedByNominatingState && national && committeeApproves

/-- Source: RAR 20/1990 [corpo] art. 43 n.º 9 (vigor 1900-01-01). The Committee elects its officers for two years. -/
def officersTermYears : Nat := 2

/-! ## Art. 44 -/

/-- Source: RAR 20/1990 [corpo] art. 44 n.º 1 a) (vigor 1900-01-01). The initial report is due within two years of the
Convention's entry into force for the State (month timeline). -/
def initialReportDue (entryForState : Nat) : Nat := entryForState + 24

/-- Source: RAR 20/1990 [corpo] art. 44 n.º 1 b) (vigor 1900-01-01). Periodic report `n ≥ 1`, reading A: every five years
counted from the initial deadline. -/
def periodicDueA (entryForState n : Nat) : Nat := initialReportDue entryForState + 60 * n

/-- Source: RAR 20/1990 [corpo] art. 44 n.º 1 b) (vigor 1900-01-01). Next report, reading B: five years after the actual
submission of the previous report. -/
def periodicDueB (previousSubmitted : Nat) : Nat := previousSubmitted + 60

theorem art44_readings_agree_if_on_deadline (e : Nat) :
    periodicDueB (initialReportDue e) = periodicDueA e 1 := by
  simp [periodicDueA, periodicDueB]

/-- An initial report submitted one year late shifts the next deadline by a year under reading B only. -/
theorem art44_readings_differ : periodicDueB (initialReportDue 0 + 12) ≠ periodicDueA 0 1 := by decide

/-- Source: RAR 20/1990 [corpo] art. 44 n.º 3 (vigor 1900-01-01). Base information must be repeated in a periodic report
unless a complete initial report was submitted. -/
def mustRepeatBaseInfo (completeInitialReport : Bool) : Bool := !completeInitialReport

/-- Source: RAR 20/1990 [corpo] art. 44 n.º 5 (vigor 1900-01-01). The Committee reports to the General Assembly every two
years: report `k` at month `start + 24 k`. -/
def committeeReportMonth (start k : Nat) : Nat := start + 24 * k

/-! ## Art. 50 -/

/-- Source: RAR 20/1990 [corpo] art. 50 n.º 1 (vigor 1900-01-01). The conference is convened if, within four months of the
communication, at least one third of the States Parties favour it. -/
def conferenceConvened (communication replyMonth inFavour parties : Nat) : Bool :=
  replyMonth ≤ communication + 4 && parties ≤ 3 * inFavour

/-- Source: RAR 20/1990 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Adoption by a majority of States present and voting. -/
def amendmentAdopted (yes voting : Nat) : Bool := 2 * yes > voting

/-- Source: RAR 20/1990 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Entry into force: approved by the General Assembly and
accepted by a two-thirds majority of the States Parties. -/
def amendmentInForce (adopted gaApproved : Bool) (accepting parties : Nat) : Bool :=
  adopted && gaApproved && 2 * parties ≤ 3 * accepting

/-- Source: RAR 20/1990 [corpo] art. 50 n.º 3 (vigor 1900-01-01). An amendment in force binds only the States that accepted
it. -/
def amendmentBinds (inForce accepted : Bool) : Bool := inForce && accepted

theorem art50_nonaccepting_not_bound (f : Bool) : amendmentBinds f false = false := by
  cases f <;> rfl

/-- Acceptance needs twice the support needed to convene a conference. -/
theorem art50_force_implies_conference_support (a g : Bool) (acc p : Nat)
    (h : amendmentInForce a g acc p = true) : p ≤ 3 * acc := by
  simp [amendmentInForce] at h; omega

/-! ## Art. 52 -/

/-- Add `k` years to a date; 29 February maps to 28 February in a non-leap target year (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Source: RAR 20/1990 [corpo] art. 52 (vigor 1900-01-01). A denunciation takes effect one year after the Secretary-General
receives the written notification. -/
def denunciationEffective (receipt : Date) : Date := addYears receipt 1

/-- Source: RAR 20/1990 [corpo] art. 52 (vigor 1900-01-01). Whether the Convention still binds the denouncing State on
date `d`. -/
def stillBound (receipt d : Date) : Bool := decide (d < denunciationEffective receipt)

example : denunciationEffective ⟨2024, 2, 29⟩ = ⟨2025, 2, 28⟩ := by decide
example : stillBound ⟨2026, 3, 10⟩ ⟨2027, 3, 9⟩ = true ∧ stillBound ⟨2026, 3, 10⟩ ⟨2027, 3, 10⟩ = false := by decide

end Law.Acts.RAR_20_1990.P007
