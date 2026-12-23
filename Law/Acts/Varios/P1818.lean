import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1818: Lei 24/96, Lei 5/2007, DLR 13/2016/A, DL 80/2023, DR 10/2015, Lei 112/2017, Lei 7-A/2025,
DLR 7/2008/A

## Articles formalized
* Lei 24/96 art. 17 (consumer associations: national/regional/local membership minima 3000/500/100, generic vs
  specific interest, consumer cooperatives assimilated), art. 22 n.º 4 (consumer representation of at least 50 % in
  the Conselho Nacional do Consumo), art. 25 (regulations within 180 days of entry into force).
* Lei 5/2007 art. 51 (regulation by decree-law within 180 days, except matters reserved to the AR).
* DLR 13/2016/A anexo art. 7 (transitional marine protected areas: at most two years, extendable by one year;
  joint competence when fisheries are affected), anexo art. 27 (advisory council: 12 members, yearly ordinary
  meeting, extraordinary meeting at the director's initiative or at the request of at least one third).
* DL 80/2023 art. 6 (caução: floor 13 500 €/MVA, execution condition, restitution / loss), art. 14
  (non-transferability and its three exceptions, DGEG approval within 20 days), art. 14-A (calendar change /
  partial withdrawal: six-year window, two-year extension cap, 10-day decision, liminary refusal, caução executed),
  art. 20 (Sines high-demand zone; RNT operator; 5-day period counted from entry into force).
* DR 10/2015 anexo I art. 9 (internships at most one year), anexo II art. 15 (Assembleia dos Académicos:
  convocation at the President's initiative or at the request of 20 members, quorum 20), anexo II art. 20
  (three-year mandates from 1 January after election; new election of all office-holders on the President's
  vacancy; appointment of a substitute for the others; CEMA homologation).
* Lei 112/2017 art. 3 (who is covered and who may apply), art. 4 (number of posts; part-time periods added;
  IEFP full time = 1000 h/year), art. 8 (30-day opening deadline; admission requirements), art. 10 (10 working-day
  application period; selection methods; hearing after all methods), art. 15 (publication within 10 days),
  art. 17 (local authorities only after the DGAL survey, due by 31 October 2017), art. 18 (120-day authorisation;
  procedures starting in 2018; pay supplement equal to the difference).
* Lei 7-A/2025 art. 5 (internal-regulation changes within 60 days; the rights depend on them).
* DLR 7/2008/A art. 3 (regional public enterprises), art. 5 (participated enterprises; > 10 % presumption,
  except financial-sector holders), art. 17 (information notice within 60 days of election/appointment).

## Modelling choices and readings
* Lei 7-A/2025 art. 5: art. 116 of Lei 2/2008, which it republishes in annex II, says that «Salvo
  disposição em contrário no regulamento interno, à contagem dos prazos referidos nesta lei
  aplica-se o disposto no Código do Procedimento Administrativo». Art. 5 belongs to Lei 7-A/2025
  itself, which has no rule. Its 60 days are read by CPA art. 87 too, since the act is of the CEJ,
  before its own Conselho Geral, on the internal regulation of Lei 2/2008: the day of entry into
  force is out, Saturdays, Sundays and holidays do not count, and an end on a day when the service
  is closed moves to the next working day (`cpaEnd`). The alternative is 60 consecutive days, by
  art. 279 of the Código Civil.
* The day periods of the other acts use `Date.addDays` (trigger day + n). Working days (Lei 112/2017
  art. 10 n.º 5) skip Saturdays, Sundays and a `holiday` predicate given as input (no holiday
  calendar in the statute). Year periods keep day and month (`addYears`); the statutes do not say
  how 29 February rolls.
* Entry-into-force dates, procedure-closing dates and election dates are parameters (not in the batch).
* Judgment facts («necessidades permanentes», «vínculo jurídico adequado», «motivo não imputável ao Estado»,
  «interfira de forma significativa» with fisheries) are `Bool` inputs.
* Lei 24/96 art. 17 n.º 2: an association qualifies for the widest scope whose minimum it reaches *and* whose area
  it covers; the area is an input. Below 100 members no scope is reached (`scope_requires_100`).
* DL 80/2023 art. 6 n.º 2: power in kVA, money in cents; the floor is checked exactly as
  `caucao * 1000 ≥ 1 350 000 * kVA`.
* DLR 13/2016/A art. 7 n.º 3 «prorrogável por mais um ano» is read as a single extension (total cap 3 years).
* DLR 13/2016/A art. 27 n.º 2 «um terço dos seus membros» is computed on the 12 seats of n.º 1 (≥ 4 requesters).

## Notes (not findings)
* DL 80/2023 art. 6 n.º 6 and 7: the formulas for R, Q, D and S are images; the DB text has only «fórmula:em que:».
  Only their inputs are recorded (`CalendarChangeInputs`); the amounts are not computed (data gap within an
  otherwise formalized article).
* DL 80/2023 art. 20 n.º 3 refers to «o prazo de 5 dias previsto no n.º 1 do artigo 4.º», but art. 4 n.º 1 as read
  from the DB (vigor 2025-11-15) contains no 5-day period (art. 4 was redrafted). The Sines rule was spent at the
  2023 entry into force, so the dangling reference changes nothing today; the 5 days are taken from art. 20 itself.
* DR 10/2015 anexo II art. 15: the convocation request threshold (20) equals the quorum (20).
* DR 10/2015 anexo II art. 20: an election under n.º 2 (President's vacancy) also starts its mandate on 1 January
  of the following year under n.º 1, so a vacancy early in the year leaves months without a new President
  (`president_vacancy_gap`); the statute leaves the interim to the internal regulation (n.º 5).
* Lei 7-A/2025 art. 5: the DB text is truncated («na redação conferida pela presen»); DB artefact.
* Lei 24/96 art. 22 n.º 2 d), e) are revoked; n.º 1-3 are organisational. Lei 112/2017 art. 15 lists data to be
  published without a decidable condition beyond the 10-day deadline.

## Findings
* `internship_covered_but_not_eligible` (depends on the reading): Lei 112/2017 art. 3 n.º 1 c)
  brings into the law the persons with internship contracts made to meet permanent needs, but n.º 2
  and n.º 3, which say who «podem ser opositores» to the competitions, name only those who worked
  «nas condições referidas nas alíneas a) ou b)» of n.º 1. If n.º 2 and n.º 3 are the complete list,
  to which art. 5 n.º 1 also refers, a person covered only by c) is within the law but may not
  apply. If they are not, the defect disappears: art. 5 n.º 2 c) also lets apply «as pessoas que
  tenham exercido as mesmas funções ao abrigo dos contratos referidos, no período mencionado», which
  by art. 4 n.º 2 c) are «contratos emprego-inserção, contratos emprego-inserção+ ou contratos de
  estágio», and art. 8 n.º 1 a) integrates «as pessoas a que se refere o artigo 3.º», without
  leaving out those of c).

## Left out
Lei 24/96 art. 22 n.º 1-3 (functions and support), DLR 13/2016/A art. 7 n.º 2 (content of the portaria),
art. 27 n.º 3, DL 80/2023 art. 6 n.º 3, 4, 8, 9 (procedure/accounting), DR 10/2015 anexo I art. 9 n.º 1-2,
anexo II art. 15 n.º 1 (competences), Lei 112/2017 art. 10 n.º 1, 3, 4, 8, art. 17 n.º 2, DLR 7/2008/A art. 17
list of items a)-g).
-/

namespace Law.Acts.Varios.P1818

open Law
open Law.Prazos (Cal pt cpaEnd)

/-- Same day and month `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Lei 24/96 -/

inductive Scope | national | regional | local
  deriving DecidableEq, Repr

/-- Source: Lei 24/1996 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Minimum number of members per territorial scope. -/
def minMembers : Scope → Nat
  | .national => 3000
  | .regional => 500
  | .local => 100

/-- Source: Lei 24/1996 [corpo] art. 17 n.º 1, 2, 4 (vigor 1900-01-01). A body is a consumer association of the
given scope: legal personality, non-profit, main aim of protecting consumers (or a consumer cooperative, n.º 4),
action circumscribed to that area and at least the minimum membership. -/
def isConsumerAssociation (legalPerson nonProfit consumerAim consumerCoop : Bool) (area : Scope)
    (members : Nat) : Bool :=
  ((legalPerson && nonProfit && consumerAim) || consumerCoop) && decide (minMembers area ≤ members)

theorem scope_requires_100 (lp np ca cc : Bool) (s : Scope) (n : Nat) (h : n < 100) :
    isConsumerAssociation lp np ca cc s n = false := by
  cases s <;> simp [isConsumerAssociation, minMembers] <;> omega

inductive Interest | generic | specific | none
  deriving DecidableEq, Repr

/-- Source: Lei 24/1996 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Generic interest: statutory aim is consumers in
general; specific interest: the other associations (determined goods/services); both require organs freely
elected by universal secret vote of all members. -/
def interestType (aimConsumersInGeneral freeUniversalSecretVote : Bool) : Interest :=
  if !freeUniversalSecretVote then .none
  else if aimConsumersInGeneral then .generic else .specific

/-- Source: Lei 24/1996 [corpo] art. 22 n.º 4 (vigor 2014-07-29). Consumer representation not lower than 50 % of
the total members of the Conselho Nacional do Consumo. -/
def councilCompositionOk (consumerReps total : Nat) : Bool := decide (total ≤ 2 * consumerReps)

/-- Source: Lei 24/1996 [corpo] art. 25 (vigor 1900-01-01). Regulations implementing the law are published within
180 days after its entry into force. -/
def lei24RegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-! ## Lei 5/2007 -/

/-- Source: Lei 5/2007 [corpo] art. 51 (vigor 1900-01-01). Matters not reserved to the Assembleia da República
must be regulated by decree-law within 180 days; returns the deadline, or `none` for reserved matters. -/
def lei5RegulationDeadline (entryIntoForce : Date) (reservedToAR : Bool) : Option Date :=
  if reservedToAR then none else some (entryIntoForce.addDays 180)

/-! ## DLR 13/2016/A -/

/-- Source: DLR 13/2016/A [anexo] art. 7 n.º 3 (vigor 1900-01-01). Validity period (in months) of a transitional
marine protected area: at most two years, plus at most one extension of one year. -/
def transitionalMPAValid (initialMonths extensionMonths : Nat) : Bool :=
  decide (initialMonths ≤ 24) && decide (extensionMonths ≤ 12)

theorem transitionalMPA_total_le_36 (i e : Nat) (h : transitionalMPAValid i e = true) : i + e ≤ 36 := by
  simp [transitionalMPAValid] at h; omega

inductive MPACompetence | environment | environmentAndFisheries
  deriving DecidableEq, Repr

/-- Source: DLR 13/2016/A [anexo] art. 7 n.º 1, 4 (vigor 1900-01-01). Who issues the portaria: the environment
member alone, or jointly with fisheries when the ground is protection of fishery resources or the area interferes
significantly with fishing. -/
def mpaCompetence (fisheryResourcesGround interferesSignificantlyWithFishing : Bool) : MPACompetence :=
  if fisheryResourcesGround || interferesSignificantlyWithFishing then .environmentAndFisheries else .environment

/-- Source: DLR 13/2016/A [anexo] art. 27 n.º 1 (vigor 1900-01-01). Seats on the advisory council (alíneas a)-l)). -/
def advisoryCouncilSeats : Nat := 12

/-- Source: DLR 13/2016/A [anexo] art. 27 n.º 2 (vigor 1900-01-01). An extraordinary meeting is convened by the
director on his own initiative or at the request of at least one third of the members. -/
def extraordinaryMeetingDue (directorInitiative : Bool) (requesters : Nat) : Bool :=
  directorInitiative || decide (advisoryCouncilSeats ≤ 3 * requesters)

theorem four_requesters_suffice : extraordinaryMeetingDue false 4 = true ∧
    extraordinaryMeetingDue false 3 = false := by decide

/-- Source: DLR 13/2016/A [anexo] art. 27 n.º 2 (vigor 1900-01-01). Ordinary meetings per year. -/
def ordinaryMeetingsPerYear : Nat := 1

/-! ## DL 80/2023 -/

/-- Source: DL 80/2023 [corpo] art. 6 n.º 2 (vigor 2025-11-15). Floor of the caução: 13 500,00 € per MVA of
requested connection power (power in kVA, money in cents). -/
def caucaoAboveFloor (caucao : Cents) (powerKVA : Nat) : Bool :=
  decide ((1350000 : Int) * powerKVA ≤ caucao * 1000)

theorem caucao_floor_monotone (c : Cents) (p q : Nat) (hpq : p ≤ q)
    (h : caucaoAboveFloor c q = true) : caucaoAboveFloor c p = true := by
  simp [caucaoAboveFloor] at *; omega

/-- Source: DL 80/2023 [corpo] art. 6 n.º 5 (vigor 2025-11-15). DGEG orders execution of the caução, on the RESP
operator's proposal, if after the deadlines plus the period of the interpellation the installation does not meet
the calendar, for a reason not attributable to the Portuguese State. -/
def caucaoExecuted (operatorProposal deadlinesAndInterpellationElapsed calendarMet attributableToState : Bool) :
    Bool :=
  operatorProposal && deadlinesAndInterpellationElapsed && !calendarMet && !attributableToState

/-- Source: DL 80/2023 [corpo] art. 6 n.º 6, 7 (vigor 2025-11-15). Inputs of the execution formulas for a calendar
change (R from V, PR, PT, Q(t)) and partial withdrawal (D from V, PD, PT, S(t)); the formulas themselves are images
missing from the DB text. -/
structure CalendarChangeInputs where
  totalCaucao : Cents
  powerConcerned : Nat
  totalPower : Nat
  fullYearsElapsed : Nat

/-- Source: DL 80/2023 [corpo] art. 6 n.º 10, 11 (vigor 2025-11-15). After connection the caução is returned in
proportion to the calendar complied with; on definitive failure nothing is returned and the unused capacity is
lost. Returns (amount returned, unused capacity lost). `compliedMilli` is the share complied with in per-mille. -/
def caucaoRestitution (caucao : Cents) (connected definitiveFailure : Bool) (compliedMilli : Nat) : Cents × Bool :=
  if definitiveFailure then (0, true)
  else if connected then (caucao * (min compliedMilli 1000) / 1000, false)
  else (0, false)

theorem definitive_failure_returns_nothing (c : Cents) (conn : Bool) (k : Nat) :
    caucaoRestitution c conn true k = (0, true) := rfl

inductive TransferGround | none | groupRestructuring | establishmentTransfer | succession
  deriving DecidableEq, Repr

/-- Source: DL 80/2023 [corpo] art. 14 n.º 1, 2 (vigor 2025-11-15). Capacity is not transferable, except
a) merger/division/incorporation within the same group with full assumption of rights and obligations; b) transfer
of the establishment, same place, new operator assumes all obligations; c) succession on death under the same
conditions. -/
def transferAllowedGround (g : TransferGround) (sameGroupAndAssumesAll samePlaceAndAssumesAll
    successorAssumesAll : Bool) : Bool :=
  match g with
  | .none => false
  | .groupRestructuring => sameGroupAndAssumesAll
  | .establishmentTransfer => samePlaceAndAssumesAll
  | .succession => successorAssumesAll

/-- Source: DL 80/2023 [corpo] art. 14 n.º 3 (vigor 2025-11-15). The transfer needs DGEG approval, given within
20 days of the request. -/
def transferApprovalDeadline (request : Date) : Date := request.addDays 20

/-- Source: DL 80/2023 [corpo] art. 14 n.º 2, 3 (vigor 2025-11-15). Transfer is effective only with an exception
ground met and DGEG approval. -/
def transferEffective (g : TransferGround) (a b c dgegApproved : Bool) : Bool :=
  transferAllowedGround g a b c && dgegApproved

/-- Source: DL 80/2023 [corpo] art. 14-A n.º 3, 4 (vigor 2025-11-15). A calendar-change request is admissible if
filed within six years of the closing of the procedure and the extension sought is at most two years (in months);
otherwise DGEG refuses it liminarily. -/
def calendarChangeAdmissible (closing filed : Date) (extensionMonths : Nat) : Bool :=
  decide (filed ≤ addYears closing 6) && decide (extensionMonths ≤ 24)

/-- Source: DL 80/2023 [corpo] art. 14-A n.º 4 (vigor 2025-11-15). DGEG decides within at most 10 days. -/
def calendarChangeDecisionDeadline (request : Date) : Date := request.addDays 10

/-- Source: DL 80/2023 [corpo] art. 14-A n.º 5 (vigor 2025-11-15). Granting a calendar-change or partial-withdrawal
request entails execution of the caução under art. 6 n.º 6 and 7. -/
def grantEntailsExecution (granted : Bool) : Bool := granted

theorem late_request_refused (c f : Date) (m : Nat) (h : ¬ f ≤ addYears c 6) :
    calendarChangeAdmissible c f m = false := by
  simp [calendarChangeAdmissible, h]

/-- Source: DL 80/2023 [corpo] art. 20 n.º 1, 3 (vigor 1900-01-01). For the Sines zone (recognised by law as a
high-demand zone, RNT operator as RESP operator under n.º 2) the 5-day period runs from the entry into force. -/
def sinesInterestDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 5

/-! ## DR 10/2015 -/

/-- Source: DR 10/2015 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Internships last at most one year (months). -/
def internshipDurationOk (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: DR 10/2015 [anexo2] art. 15 n.º 2 (vigor 1900-01-01). The Assembleia dos Académicos meets when
convened by the President, on his initiative or on a request signed by 20 members. -/
def assemblyConvocationDue (presidentInitiative : Bool) (signatories : Nat) : Bool :=
  presidentInitiative || decide (20 ≤ signatories)

/-- Source: DR 10/2015 [anexo2] art. 15 n.º 3 (vigor 1900-01-01). Quorum: at least 20 members present. -/
def assemblyQuorum (present : Nat) : Bool := decide (20 ≤ present)

/-- Source: DR 10/2015 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). A three-year mandate starts on 1 January of the
year after the election; returns (start, end-exclusive). -/
def mandate (electionYear : Nat) : Date × Date := (⟨electionYear + 1, 1, 1⟩, ⟨electionYear + 4, 1, 1⟩)

inductive VacancyOutcome | newElectionOfAll | presidentAppoints
  deriving DecidableEq, Repr

/-- Source: DR 10/2015 [anexo2] art. 20 n.º 2, 3, 4 (vigor 1900-01-01). Death, permanent impediment or resignation
of the President triggers a new election of all office-holders; for any other office-holder the President appoints
an effective member until the end of the mandate. Both results are subject to CEMA homologation. -/
def vacancyOutcome (vacancyIsPresident : Bool) : VacancyOutcome :=
  if vacancyIsPresident then .newElectionOfAll else .presidentAppoints

/-- Source: DR 10/2015 [anexo2] art. 20 n.º 4 (vigor 1900-01-01). An election or appointment takes effect only if
homologated by the CEMA. -/
def officeEffective (cemaHomologated : Bool) : Bool := cemaHomologated

theorem president_vacancy_gap (y : Nat) :
    vacancyOutcome true = .newElectionOfAll ∧ (mandate y).1 = ⟨y + 1, 1, 1⟩ := ⟨rfl, rfl⟩

/-! ## Lei 112/2017 -/

/-- Start of the reference period (1 January 2017). -/
def refStart : Date := ⟨2017, 1, 1⟩
/-- End of the reference period (4 May 2017). -/
def refEnd : Date := ⟨2017, 5, 4⟩

inductive Contract | ordinary | cei | internship
  deriving DecidableEq, Repr

/-- A person's record, as facts. -/
structure Worker where
  contract : Contract
  workedInRefPeriod : Bool        -- functions exercised between 1 Jan and 4 May 2017, or part of it
  daysOfServiceAtStart : Nat       -- duration of functions at the start of the competition
  workedInLast3Years : Bool       -- some time in the three years before the start of the competition
  covered_art2 : Bool             -- art. 2 n.º 1 conditions (permanent needs, no adequate bond)
  internshipForPermanentNeeds : Bool

/-- Source: Lei 112/2017 [corpo] art. 3 n.º 1 a) (vigor 2020-04-06). Ordinary case: functions in the reference
period and for at least one year at the start of the competition (365 days used for «um ano»). -/
def coveredA (w : Worker) : Bool :=
  w.covered_art2 && w.contract == .ordinary && w.workedInRefPeriod && decide (365 ≤ w.daysOfServiceAtStart)

/-- Source: Lei 112/2017 [corpo] art. 3 n.º 1 b) (vigor 2020-04-06). CEI / CEI+ in the reference period, and the
same functions for some time in the three previous years. -/
def coveredB (w : Worker) : Bool :=
  w.covered_art2 && w.contract == .cei && w.workedInRefPeriod && w.workedInLast3Years

/-- Source: Lei 112/2017 [corpo] art. 3 n.º 1 c) (vigor 2020-04-06). Internship contracts concluded solely to
fill permanent needs, some time in the three previous years. -/
def coveredC (w : Worker) : Bool :=
  w.covered_art2 && w.contract == .internship && w.internshipForPermanentNeeds && w.workedInLast3Years

/-- Source: Lei 112/2017 [corpo] art. 3 n.º 1 (vigor 2020-04-06). Covered by the law. -/
def covered (w : Worker) : Bool := coveredA w || coveredB w || coveredC w

/-- Source: Lei 112/2017 [corpo] art. 3 n.º 2, 3, 4 (vigor 2020-04-06). May apply by these
paragraphs alone: persons in a) or b) whose situation was recognised (CAB opinion homologated /
executive of the local authority, or the head of service with ministerial homologation where no CAB
assessed it). -/
def mayApply (w : Worker) (recognised : Bool) : Bool :=
  (coveredA w || coveredB w) && recognised

/-- Finding (depends on the reading): if art. 3 n.os 2 and 3 are the complete list of who may apply,
a person with an internship contract is covered by n.º 1 c) and yet may not apply. There is no
defect if art. 5 n.º 2 c), with art. 4 n.º 2 c), also lets them apply. -/
theorem internship_covered_but_not_eligible :
    ∃ w : Worker, covered w = true ∧ ∀ r, mayApply w r = false :=
  ⟨⟨.internship, true, 400, true, true, true⟩, by decide, by intro r; cases r <;> decide⟩

/-- Source: Lei 112/2017 [corpo] art. 4 n.º 1, 2 (vigor 1900-01-01). Number of full-time posts: one per group of
the same functions (however many people held them), part-time normal periods being added to make up a post.
Each group is given by its summed part-time weekly hours and the full-time weekly hours; a group of full-time or
successive holders counts as one. -/
def postsForGroup (summedHours fullTimeHours : Nat) : Nat :=
  if fullTimeHours = 0 then 0 else (summedHours + fullTimeHours - 1) / fullTimeHours

/-- Source: Lei 112/2017 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Total posts over the groups of same functions. -/
def totalPosts (groups : List (Nat × Nat)) : Nat :=
  groups.foldl (fun acc g => acc + postsForGroup g.1 g.2) 0

/-- Source: Lei 112/2017 [corpo] art. 4 n.º 3, 4 (vigor 1900-01-01). IEFP trainers counted are those at full time
(1000 hours per year) in every year from 2015 to 2017. -/
def iefpTrainerCounts (hours2015 hours2016 hours2017 : Nat) : Bool :=
  decide (1000 ≤ hours2015) && decide (1000 ≤ hours2016) && decide (1000 ≤ hours2017)

theorem two_half_times_one_post : postsForGroup 40 40 = 1 ∧ postsForGroup 20 40 = 1 := by decide

/-- Source: Lei 112/2017 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Competitions open within 30 days of the entry
into force, or of the date the one-year period of art. 3 n.º 1 a) is completed (whichever is later). -/
def openingDeadline (entryIntoForce oneYearCompleted : Date) : Date :=
  (if entryIntoForce ≤ oneYearCompleted then oneYearCompleted else entryIntoForce).addDays 30

/-- Source: Lei 112/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Only candidates with the general and special
requirements for the career and category may be admitted. -/
def admitted (generalReq specialReq : Bool) : Bool := generalReq && specialReq

/-- Walk forward day by day with `fuel` steps, counting `k` working days. -/
def workingDaysAux (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _, t, 0 => t
  | fuel + 1, t, k + 1 =>
    let next := t.addDays 1
    if decide (next.weekday ≥ 5) || holiday next then workingDaysAux holiday fuel next (k + 1)
    else workingDaysAux holiday fuel next k

/-- `k` working days after `t`, skipping Saturdays, Sundays and `holiday` days (fuel: one year plus 2k days). -/
def addWorkingDays (holiday : Date → Bool) (t : Date) (k : Nat) : Date :=
  workingDaysAux holiday (2 * k + 366) t k

/-- Source: Lei 112/2017 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Applications are filed within 10 working days
(counted from the publication of the notice). -/
def applicationDeadline (holiday : Date → Bool) (noticePublished : Date) : Date :=
  addWorkingDays holiday noticePublished 10

-- A notice published on Wednesday 9 December 2026 with no holidays: deadline Wednesday 23 December 2026.
example : applicationDeadline (fun _ => false) ⟨2026, 12, 9⟩ = ⟨2026, 12, 23⟩ := by decide +kernel

inductive Method | curricular | interview
  deriving DecidableEq, Repr

/-- Source: Lei 112/2017 [corpo] art. 10 n.º 6 (vigor 1900-01-01). Selection methods: curricular evaluation
(weighting the time in the functions), plus the professional selection interview when there is more than one
candidate for the same post. -/
def selectionMethods (candidatesForPost : Nat) : List Method :=
  if 1 < candidatesForPost then [.curricular, .interview] else [.curricular]

/-- Source: Lei 112/2017 [corpo] art. 10 n.º 7 (vigor 1900-01-01). The hearing of interested parties takes place
after all the selection methods have been applied and before the final decision. -/
def hearingMayTakePlace (methodsApplied : List Method) (candidatesForPost : Nat) : Bool :=
  (selectionMethods candidatesForPost).all (fun m => methodsApplied.contains m)

theorem single_candidate_no_interview : selectionMethods 1 = [.curricular] := rfl

/-- Source: Lei 112/2017 [corpo] art. 15 n.º 1 (vigor 1900-01-01). The counts of requests and situations are
published on www.prevpap.gov.pt within the 10 days following the entry into force. -/
def publicationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 10

/-- Source: Lei 112/2017 [corpo] art. 17 n.º 1 (vigor 1900-01-01). DGAL survey deadline. -/
def dgalSurveyDeadline : Date := ⟨2017, 10, 31⟩

/-- Source: Lei 112/2017 [corpo] art. 17 n.º 1 (vigor 1900-01-01). In local authorities and the local business
sector the regime applies only once the DGAL survey is concluded. -/
def appliesLocally (localSector surveyConcluded : Bool) : Bool := !localSector || surveyConcluded

/-- Source: Lei 112/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The Government's legislative authorisation
lasts 120 days from the entry into force, and the resulting competitions start during 2018. -/
def authorisationEnd (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-- Source: Lei 112/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The competitions must start in 2018. -/
def competitionStartOk (start : Date) : Bool := start.y == 2018

/-- Source: Lei 112/2017 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Pay supplement equal to the difference between
the former base pay and the new pay position, due only while working in the operational programmes or
intermediate bodies. -/
def supplement (formerBase newPosition : Cents) (stillInProgrammes : Bool) : Cents :=
  if stillInProgrammes && decide (newPosition < formerBase) then formerBase - newPosition else 0

theorem supplement_preserves_pay (f n : Int) : n + supplement f n true = max f n := by
  unfold supplement
  rw [Int.max_def]
  by_cases h : n < f
  · have : ¬ f ≤ n := by omega
    simp [h, this]; omega
  · have : f ≤ n := by omega
    simp [h, this]

/-! ## Lei 7-A/2025 -/

/-- Source: Lei 7-A/2025 [decreto] art. 5; DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01).
Last day (day number) to present the changes to the internal regulation to the Conselho Geral: 60
days of the CPA from the entry into force. -/
def regulationChangeDeadline (C : Cal) (entryIntoForce : Date) : Nat :=
  cpaEnd C false entryIntoForce.toDays 60

/-- In force on 31 January 2025, the day after publication (art. 8): the 60 days end on 29 April.
Counted as consecutive days they would end on 1 April. -/
theorem alteracoes_ate_29_abril :
    regulationChangeDeadline pt ⟨2025, 1, 31⟩ = (⟨2025, 4, 29⟩ : Date).toDays ∧
      Date.addDays ⟨2025, 1, 31⟩ 60 = ⟨2025, 4, 1⟩ := by
  decide +kernel

/-- Source: Lei 7-A/2025 [decreto] art. 5 (vigor 1900-01-01). The rights under art. 11 n.º 8 and art. 31 n.º 16 of
Lei 2/2008 depend on the presentation of those changes. -/
def rightsAttributed (changesPresented : Bool) : Bool := changesPresented

/-! ## DLR 7/2008/A -/

/-- Source: DLR 7/2008/A [corpo] art. 3 n.º 1, 2 (vigor 1900-01-01). Dominant influence of the Region (alone or
jointly, directly or indirectly): majority of capital or voting rights, or right to appoint or dismiss the majority
of the management or supervisory organ. Shares in per-mille. -/
def dominantInfluence (capitalMilli votesMilli : Nat) (appointsMajority : Bool) : Bool :=
  decide (500 < capitalMilli) || decide (500 < votesMilli) || appointsMajority

/-- Source: DLR 7/2008/A [corpo] art. 3 n.º 1, 2 (vigor 1900-01-01). Regional public enterprise: a commercial
company under dominant influence, or a business entity governed by chapter III. -/
def isRegionalPublicEnterprise (commercialCompany chapterIIIEntity : Bool) (capitalMilli votesMilli : Nat)
    (appointsMajority : Bool) : Bool :=
  (commercialCompany && dominantInfluence capitalMilli votesMilli appointsMajority) || chapterIIIEntity

/-- Source: DLR 7/2008/A [corpo] art. 5 n.º 2, 3 (vigor 1900-01-01). A participation is permanent when not purely
financial; it is presumed permanent above 10 % of share capital, unless held by a financial-sector company. -/
def presumedPermanent (capitalMilli : Nat) (holderFinancialSector : Bool) : Bool :=
  decide (100 < capitalMilli) && !holderFinancialSector

/-- Source: DLR 7/2008/A [corpo] art. 5 n.º 1 (vigor 1900-01-01). Participated enterprise: permanent participation
of the Region without the public participations giving rise to art. 3 n.º 1 dominant influence. -/
def isParticipated (permanent : Bool) (capitalMilli votesMilli : Nat) (appointsMajority : Bool) : Bool :=
  permanent && !dominantInfluence capitalMilli votesMilli appointsMajority

theorem majority_never_participated (p : Bool) (c v : Nat) (a : Bool) (h : 500 < c) :
    isParticipated p c v a = false := by
  simp [isParticipated, dominantInfluence, h]

/-- Source: DLR 7/2008/A [corpo] art. 17 (vigor 1900-01-01). The information notice is published in the Jornal
Oficial within 60 days after the election or appointment of the corporate organs. -/
def informationNoticeDeadline (electionOrAppointment : Date) : Date := electionOrAppointment.addDays 60

end Law.Acts.Varios.P1818
