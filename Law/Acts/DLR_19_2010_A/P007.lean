import Law.Common
import Law.Prazos.Counting

/-!
# DLR 19/2010/A (Azores environmental participation, ONGA register, support, CRADS): batch 007

## Articles formalized
3 (three-yearly state-of-environment report and its minimum content), 5 (access to environmental information: 30/60-day
deadline, closed list of refusal grounds, public-interest and emissions overrides, transfer), 8 (admission to the regional
ONGA register: 50 members / 100 resident members, aggregation count), 11 (30 working days for changes, 30 April annual
filing), 13 (annulment of registration, two-year suspension), 14 (audit triggers: 12 / 18 months), 18 (50 % cap on
infrastructure cooperation, lifted for joint contracts), 23 (rejection of support requests, 10 working days),
25 (15-day decision, 80 % advance, 30 working days, 12 months, publication), 41 (composition of CRADS, at most five guests),
42 (two-year mandate, six-month extension, loss of mandate, 15-day appeal), 44 (expenses of members and guests),
47 (meetings, notice periods, agenda proposals), 48 (quorum, urgency, majority, casting vote).

## Modelling choices and readings
* Judgment facts ("razoável", "fortes indícios", "responder adequadamente", the facts of each refusal ground, the
  public-interest weighing of art. 5 n.º 6) are `Bool` inputs.
* Art. 14 n.º 6 b) and c): «há mais de 12 meses» and «há mais de 18 meses» are read from date to
  date (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the months end.
* "Dias úteis" and elapsed days/months, except those of art. 14, are `Nat` inputs; fixed calendar
  dates use `Law.Date`. Art. 13 n.º 2 "prazo superior
  a dois anos" is counted on the same calendar day two years later (a suspension starting on 29 February ends on
  29 February two years later, an invalid date compared by key; immaterial).
* Art. 5 n.º 4: the 60-day extension requires both the justification (volume and complexity) and informing the applicant.
* Art. 5 n.º 6 is read literally: when the information relates directly to emissions, none of the grounds of n.º 5 can be
  invoked (`art5_emissions_bar_every_ground`, including national defence and public security). The specific emissions
  exception inside n.º 5 e) is therefore redundant (note only). For information the authority does not hold, n.º 7
  (transfer) still applies, so the override does not make the authority produce what it lacks.
* Art. 41: voting members counted as the president plus a) to q) (with m), n), q) one per organisation) plus up to three
  under r); the non-voting participants of n.º 2 and the guests of n.os 3-4 are not members (`art41_min_voting_members`).
* Art. 48 n.º 4 "maioria dos membros em efetividade de funções" is read literally as an absolute majority of the members in
  office (reading A); the alternative reading B (majority of the votes of those present) is also defined. The casting vote
  ("voto de qualidade") breaks an exact half/half split.

## Findings
* Art. 48 n.os 2 and 4 (depends on the reading): the second-call quorum lets the plenary deliberate
  with one third of the members in office present, but n.º 4 asks for a «maioria dos membros em
  efetividade de funções», and the article does not say how the two combine. Under reading A, a
  second-call meeting with fewer than half the members present can adopt nothing except by consensus
  (`art48_second_call_cannot_vote`, `art48_second_call_quorum_reachable_without_majority`). Under
  reading B, the majority is of those present, the meeting can decide by vote and the defect
  disappears (`art48_readings_differ`).
* Art. 47 n.º 5 fixes the deadline for agenda proposals by reference to "os prazos estabelecidos no número anterior", but
  n.º 4 reads "(Revogado.)": in the text in force the reference points to a revoked number. Only the
  reference is wrong, the deadline is not lost: the nearest number with text is n.º 3, which sets
  the two notice periods of the agenda, and gives 10/6 days before the meeting. DRR 14/2014/A art. 8
  n.º 4 has the same words right after the agenda rule. `art47_proposal_readings_differ` compares
  this with the two other readings: n.º 2 (convocation notice, 17/10 days) and no deadline. DLR
  12/2019/A, which gave art. 47 its wording, is not in the DB.

## Notes (not findings)
* Art. 48 n.º 1 counts "membros com direito a voto" while n.os 2 and 4 count "membros em efetividade de funções"; for
  CRADS members both coincide (the non-voting participants of art. 41 n.os 2-4 are not members).
* Art. 18 n.º 4 lifts the 50 % cap entirely for joint contracts (`art18_joint_uncapped`): a design choice stated in the text.

## Left out
Art. 3 n.º 1 and art. 8 n.os 1, 5 (competence/publicity), art. 14 n.os 4-5 (composition of the audit
commission), art. 44 n.º 1 (list of powers), art. 25 n.º 2 (inter-departmental articulation).
-/

namespace Law.Acts.DLR_19_2010_A.P007

open Law

/-! ## Art. 3 — state-of-environment report -/

/-- Source: DLR 19/2010/A [corpo] art. 3 n.º 3 (vigor 1900-01-01). The fourteen minimum topics a) to n) of the report. -/
inductive ReportTopic
  | general | climate | ocean | freshwater | landUse | protectedAreas | airNoise
  | energy | transport | waste | risks | education | legislation | investment
  deriving DecidableEq, Repr

/-- Source: DLR 19/2010/A [corpo] art. 3 n.º 3 (vigor 1900-01-01). List of all mandatory topics. -/
def ReportTopic.all : List ReportTopic :=
  [.general, .climate, .ocean, .freshwater, .landUse, .protectedAreas, .airNoise,
   .energy, .transport, .waste, .risks, .education, .legislation, .investment]

/-- Source: DLR 19/2010/A [corpo] art. 3 n.º 3 (vigor 1900-01-01). A report complies iff it covers "pelo menos" every topic. -/
def reportContentCompliant (covers : ReportTopic → Bool) : Bool := ReportTopic.all.all covers

/-- Source: DLR 19/2010/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). The Government presents the report "de três em três anos":
the next report is due in the third year after the previous one. -/
def nextReportDueYear (lastReportYear : Nat) : Nat := lastReportYear + 3

/-- Source: DLR 19/2010/A [corpo] art. 3 n.º 2 (vigor 1900-01-01). Presentation in year `y` respects the periodicity. -/
def reportOnTime (lastReportYear y : Nat) : Bool := y ≤ nextReportDueYear lastReportYear

theorem art3_one_missing_topic_fails (covers : ReportTopic → Bool) (t : ReportTopic) (h : covers t = false) :
    reportContentCompliant covers = false := by
  cases t <;> simp [reportContentCompliant, ReportTopic.all, h]

/-! ## Art. 5 — access to environmental information -/

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 4 (vigor 1900-01-01). Inputs for the response deadline. -/
structure InfoRequest where
  volumeComplexityJustifies : Bool   -- "o volume e a complexidade da informação justificarem"
  applicantInformedOfExtension : Bool -- informed of the extension and its reasons
  deriving Repr

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 4 (vigor 1900-01-01). Days after the request: 30, or 60 when extended and notified. -/
def infoDeadlineDays (r : InfoRequest) : Nat :=
  if r.volumeComplexityJustifies && r.applicantInformedOfExtension then 60 else 30

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 4 (vigor 1900-01-01). Response on day `d` after the request is timely. -/
def infoTimely (r : InfoRequest) (d : Nat) : Bool := d ≤ infoDeadlineDays r

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 3 (vigor 1900-01-01). Information goes in the requested form unless another
form is reasonable and justified, or it was already disclosed otherwise; no proof of interest may be required. -/
def formCompliant (givenInRequestedForm otherFormReasonable otherFormJustified alreadyDisclosed : Bool) : Bool :=
  givenInRequestedForm || (otherFormReasonable && otherFormJustified) || alreadyDisclosed

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 5 (vigor 1900-01-01). The closed list of refusal grounds a) to g). -/
inductive RefusalGround
  | notHeldVagueOrUnreasonable | proceedingsConfidentiality | unfinishedOrInternal
  | intlRelationsDefenceSecurity | ipOrCommercialSecret | personalData | environmentAtRisk
  deriving DecidableEq, Repr

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 5 (vigor 1900-01-01). A refusal invoking one ground. -/
structure Refusal where
  ground : RefusalGround
  groundFactsEstablished : Bool  -- the facts of the invoked ground hold
  publicInterestPrevails : Bool  -- n.º 6 weighing of the public interest in disclosure
  relatesToEmissions : Bool      -- "se relacionar directamente com emissões para o ambiente"
  deriving Repr

/-- Source: DLR 19/2010/A [corpo] art. 5 n.os 5-6 (vigor 1900-01-01). A refusal is lawful only on a listed ground whose facts
hold, not outweighed by the public interest, and never for information relating directly to emissions. -/
def refusalLawful (r : Refusal) : Bool :=
  r.groundFactsEstablished && !r.publicInterestPrevails && !r.relatesToEmissions

/-- Source: DLR 19/2010/A [corpo] art. 5 n.º 7 (vigor 1900-01-01). An authority not holding the information must transfer
the request to the appropriate authority and inform the applicant. -/
def mustTransfer (holdsInformation : Bool) : Bool := !holdsInformation

theorem art5_extension_needs_notice (r : InfoRequest) (h : r.applicantInformedOfExtension = false) :
    infoDeadlineDays r = 30 := by
  simp [infoDeadlineDays, h]

theorem art5_deadline_bounds (r : InfoRequest) : 30 ≤ infoDeadlineDays r ∧ infoDeadlineDays r ≤ 60 := by
  unfold infoDeadlineDays; split <;> omega

/-- The emissions override bars every ground, including international relations, defence and public security. -/
theorem art5_emissions_bar_every_ground (r : Refusal) (h : r.relatesToEmissions = true) :
    refusalLawful r = false := by
  simp [refusalLawful, h]

/-! ## Art. 8 — admission to the regional register -/

/-- Source: DLR 19/2010/A [corpo] art. 8 n.º 2 (vigor 1900-01-01). Regional ONGA: meets art. 6, seat in the Azores, ≥ 50 members. -/
def regionalNgoAdmissible (meetsArt6 seatInAzores : Bool) (members : Nat) : Bool :=
  meetsArt6 && seatInAzores && decide (50 ≤ members)

/-- Source: DLR 19/2010/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). Branch of a national/international association: ≥ 100
members resident in the Azores. -/
def branchAdmissible (residentMembersAzores : Nat) : Bool := decide (100 ≤ residentMembersAzores)

/-- A member association of a grouping of associations. -/
structure MemberOrg where
  members : Nat
  exclusivelyEnvironmental : Bool
  deriving Repr

/-- Source: DLR 19/2010/A [corpo] art. 8 n.º 4 (vigor 1900-01-01). Members of a grouping: sum over member associations,
counting only those exclusively devoted to the environment. -/
def aggregatedMembers : List MemberOrg → Nat
  | [] => 0
  | o :: os => (if o.exclusivelyEnvironmental then o.members else 0) + aggregatedMembers os

theorem art8_non_exclusive_ignored (o : MemberOrg) (os : List MemberOrg) (h : o.exclusivelyEnvironmental = false) :
    aggregatedMembers (o :: os) = aggregatedMembers os := by
  simp [aggregatedMembers, h]

theorem art8_cliff : regionalNgoAdmissible true true 49 = false ∧ regionalNgoAdmissible true true 50 = true := by decide

/-! ## Art. 11 — duties of registered organisations -/

/-- Source: DLR 19/2010/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Changes to the listed elements sent within 30 working days. -/
def changeReportedOnTime (workingDaysAfterChange : Nat) : Bool := workingDaysAfterChange ≤ 30

/-- Source: DLR 19/2010/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). Annual filing (plans, reports, accounts, number of members
at 31 December of the previous year) due by 30 April of year `y`. -/
def annualFilingDeadline (y : Nat) : Date := ⟨y, 4, 30⟩

/-- Source: DLR 19/2010/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). The membership count is the one at 31 December of `y - 1`. -/
def membershipReferenceDate (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: DLR 19/2010/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). Filing on date `d` for year `y` is timely. -/
def annualFilingOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ annualFilingDeadline y)

/-! ## Art. 13 — annulment of registration -/

/-- Source: DLR 19/2010/A [corpo] art. 13 n.os 1-2 (vigor 1900-01-01). Annulment on request, by reasoned decision after an
audit, or when a suspension has lasted more than two years (`suspendedSince`, evaluated on `today`). -/
def annulmentGround (onRequest afterAuditDecision : Bool) (suspendedSince : Option Date) (today : Date) : Bool :=
  onRequest || afterAuditDecision ||
    (match suspendedSince with
     | some s => decide (today > ⟨s.y + 2, s.m, s.d⟩)
     | none => false)

theorem art13_exactly_two_years_not_enough (s : Date) :
    annulmentGround false false (some s) ⟨s.y + 2, s.m, s.d⟩ = false := by
  simp only [annulmentGround, Bool.false_or]
  exact decide_eq_false (Nat.lt_irrefl _)

/-! ## Art. 14 — audits -/

/-- Source: DLR 19/2010/A [corpo] art. 14 n.º 6 (vigor 1900-01-01). Inputs for an extraordinary audit. -/
structure AuditIndicators where
  executionReportsLate : Bool        -- reports on financed actions not presented in time
  failsRegistrationRequirements : Bool
  inactiveSince : Option Date        -- `none`: the organisation is active
  noAssemblySince : Option Date      -- day of the last general assembly; `none`: not in question
  irregularUseOfSupport : Bool
  today : Date
  deriving Repr

/-- Source: DLR 19/2010/A [corpo] art. 14 n.º 6 (vigor 1900-01-01). Triggers: late reports, or strong indications of
requirements not met, no activity for more than 12 months, no general assembly for more than 18 months, or irregularity. -/
def extraordinaryAuditTriggered (i : AuditIndicators) : Bool :=
  i.executionReportsLate || i.failsRegistrationRequirements ||
    i.inactiveSince.any (fun d => decide (Law.Prazos.addMonths d 12 < i.today)) ||
    i.noAssemblySince.any (fun d => decide (Law.Prazos.addMonths d 18 < i.today)) ||
    i.irregularUseOfSupport

/-- On 10 January 2026 neither period has passed yet; the next day each one has. -/
theorem art14_boundaries :
    let idle : Date := ⟨2025, 1, 10⟩
    let unmet : Date := ⟨2024, 7, 10⟩
    let f : Option Date → Option Date → Nat → Bool := fun a g d =>
      extraordinaryAuditTriggered ⟨false, false, a, g, false, ⟨2026, 1, d⟩⟩
    f (some idle) (some unmet) 10 = false ∧ f (some idle) none 11 = true ∧
      f none (some unmet) 11 = true := by decide

/-! ## Art. 18 — cooperation contracts -/

/-- Source: DLR 19/2010/A [corpo] art. 18 n.os 3-4 (vigor 1900-01-01). Cooperation for infrastructure, seats and installations
may not exceed 50 % of the investment, except in contracts concluded jointly with several entities with a common object. -/
def cooperationWithinCap (investment support : Cents) (infrastructure jointContract : Bool) : Bool :=
  if infrastructure && !jointContract then decide (2 * support ≤ investment) else true

theorem art18_joint_uncapped (inv : Cents) : cooperationWithinCap inv inv true true = true ∧
    (0 < inv → cooperationWithinCap inv inv true false = false) := by
  unfold Cents at *
  refine ⟨by simp [cooperationWithinCap], fun h => ?_⟩
  simp [cooperationWithinCap]; omega

/-! ## Art. 23 — rejection of support requests -/

/-- Source: DLR 19/2010/A [corpo] art. 23 n.º 1 (vigor 1900-01-01). Liminary rejection: access conditions of art. 16 not met or
request outside the scope/modalities of art. 17. -/
def liminaryRejection (meetsArt16 withinArt17 : Bool) : Bool := !meetsArt16 || !withinArt17

/-- Source: DLR 19/2010/A [corpo] art. 23 n.º 2 (vigor 1900-01-01). Rejection when information requested under art. 22 n.º 4 is
not answered adequately within 10 working days (`answeredOnWorkingDay = none`: no answer). -/
def rejectionForNoAnswer (infoRequested : Bool) (answeredOnWorkingDay : Option Nat) (adequate : Bool) : Bool :=
  infoRequested &&
    (match answeredOnWorkingDay with
     | none => true
     | some d => !(decide (d ≤ 10) && adequate))

/-! ## Art. 25 — grant of support -/

/-- Source: DLR 19/2010/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). Decision within 15 consecutive days of the completion of the
assessment committee's report. -/
def decisionDeadline (reportCompleted : Date) : Date := reportCompleted.addDays 15

/-- Source: DLR 19/2010/A [corpo] art. 25 n.º 3 (vigor 1900-01-01). An advance is possible only when the support is granted in
full, and up to 80 % of the total amount. -/
def advanceAllowed (grantedInFull : Bool) (total advance : Cents) : Bool :=
  grantedInFull && decide (0 ≤ advance) && decide (100 * advance ≤ 80 * total)

/-- Source: DLR 19/2010/A [corpo] art. 25 n.º 4 (vigor 1900-01-01). The remainder is paid when invoices/receipts and the report
are presented within 30 working days of the conclusion of the action. -/
def remainderPayable (invoicesPresented reportPresented : Bool) (workingDaysAfterConclusion : Nat) : Bool :=
  invoicesPresented && reportPresented && decide (workingDaysAfterConclusion ≤ 30)

/-- Source: DLR 19/2010/A [corpo] art. 25 n.º 5 (vigor 1900-01-01). Months allowed to carry out the action from signature:
12, unless the contract sets another period. -/
def executionMonths (contractPeriod : Option Nat) : Nat := contractPeriod.getD 12

/-- Source: DLR 19/2010/A [corpo] art. 25 n.º 6 (vigor 1900-01-01). The grant takes effect only after publication in the
Jornal Oficial. -/
def grantEffective (publishedInJornalOficial : Bool) : Bool := publishedInJornalOficial

theorem art25_remainder_at_least_20 (total advance : Cents) (h : advanceAllowed true total advance = true) :
    20 * total ≤ 100 * (total - advance) := by
  unfold Cents at *
  simp only [advanceAllowed, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 : (100 : Int) * advance ≤ 80 * total := h.2
  omega

theorem art25_no_advance_if_partial (t a : Cents) : advanceAllowed false t a = false := rfl

/-! ## Art. 41 — composition of CRADS -/

/-- Source: DLR 19/2010/A [corpo] art. 41 n.º 1 (vigor 2019-05-31). Variable parts of the composition. -/
structure CradsComposition where
  registeredNgos : Nat       -- m) one per registered ONGA
  consumerAssociations : Nat -- n) one per consumer association seated in the Azores
  scoutOrganisations : Nat   -- q) one per recognised guide/scout organisation
  otherEntities : Nat        -- r) "até três"
  deriving Repr

/-- Source: DLR 19/2010/A [corpo] art. 41 n.º 1 r) (vigor 2019-05-31). At most three other entities. -/
def compositionValid (c : CradsComposition) : Bool := c.otherEntities ≤ 3

/-- Source: DLR 19/2010/A [corpo] art. 41 n.º 1 (vigor 2019-05-31). Voting members: president, the twelve single seats a) to l),
o) and p), plus m), n), q) per organisation and r). -/
def votingMembers (c : CradsComposition) : Nat :=
  1 + 12 + 2 + c.registeredNgos + c.consumerAssociations + c.scoutOrganisations + c.otherEntities

/-- Source: DLR 19/2010/A [corpo] art. 41 n.os 3-4 (vigor 2019-05-31). Guests, invited by the president or on proposal of the
majority of members, without vote and at most five per meeting. -/
def guestsAllowed (byPresident proposalMembers members guests : Nat) : Bool :=
  (byPresident > 0 || decide (2 * proposalMembers > members)) && decide (guests ≤ 5)

theorem art41_min_voting_members (c : CradsComposition) : 15 ≤ votingMembers c := by
  unfold votingMembers; omega

/-! ## Art. 42 — mandate -/

/-- Source: DLR 19/2010/A [corpo] art. 42 n.º 1 (vigor 2019-05-31). Term of designation in years (renewable). -/
def mandateYears : Nat := 2

/-- Source: DLR 19/2010/A [corpo] art. 42 n.º 3 (vigor 2019-05-31). After the term ends, the mandate is extended until a new
representative is designated, for at most six months. -/
def mandateExtended (monthsAfterTerm : Nat) (newRepresentativeDesignated : Bool) : Bool :=
  !newRepresentativeDesignated && decide (monthsAfterTerm ≤ 6)

/-- Source: DLR 19/2010/A [corpo] art. 42 n.º 6 (vigor 2019-05-31). Loss of mandate: representation ceased, or three
unjustified absences from meetings (ordinary or extraordinary). -/
def losesMandate (representationCeased : Bool) (unjustifiedAbsences : Nat) : Bool :=
  representationCeased || decide (3 ≤ unjustifiedAbsences)

/-- Source: DLR 19/2010/A [corpo] art. 42 n.º 9 (vigor 2019-05-31). Appeal to the plenary within fifteen days of notification. -/
def appealDeadline (notified : Date) : Date := notified.addDays 15

theorem art42_max_total_months (m : Nat) (h : mandateExtended m false = true) : mandateYears * 12 + m ≤ 30 := by
  unfold mandateYears; simp [mandateExtended] at h; omega

/-! ## Art. 44 — members and guests -/

/-- Source: DLR 19/2010/A [corpo] art. 44 n.os 3-4 (vigor 2019-05-31). Who bears participation expenses. -/
inductive ExpensePayer | representedEntity | regionalAdministration | none
  deriving DecidableEq, Repr

/-- Source: DLR 19/2010/A [corpo] art. 44 n.os 3-4 (vigor 2019-05-31). Members' expenses are borne by the represented entity;
guests not holding public functions in the Azores regional administration are paid transport and lodging. -/
def expensePayer (isMember isGuest regionalPublicFunctions : Bool) : ExpensePayer :=
  if isMember then .representedEntity
  else if isGuest && !regionalPublicFunctions then .regionalAdministration
  else .none

/-- Source: DLR 19/2010/A [corpo] art. 44 n.º 2 (vigor 2019-05-31). Members are released from professional activity for CRADS
work on prior notice to the employer. -/
def releasedFromWork (priorNoticeToEmployer : Bool) : Bool := priorNoticeToEmployer

/-! ## Art. 47 — functioning -/

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 1 (vigor 2019-05-31). Ordinary meetings per year. -/
def ordinaryMeetingsPerYear : Nat := 2

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 1 (vigor 2019-05-31). Extraordinary meeting: convened by the president on his own
initiative or at the request of at least one third of the members. -/
def extraordinaryConvened (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (3 * requesters ≥ members)

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 2 (vigor 2019-05-31). Minimum notice of convocation, in days: 15 ordinary, 8 extraordinary. -/
def convocationNotice (ordinary : Bool) : Nat := if ordinary then 15 else 8

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 3 (vigor 2019-05-31). Minimum notice of the agenda, in days: 8 ordinary, 4 extraordinary. -/
def agendaNotice (ordinary : Bool) : Nat := if ordinary then 8 else 4

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 5 (vigor 2019-05-31). Readings of "até dois dias antes dos prazos estabelecidos no
número anterior": literal (n.º 4 revoked, no deadline), n.º 3 (agenda) or n.º 2 (convocation). -/
inductive ProposalReading | literalRevoked | agendaNotice | convocationNotice
  deriving DecidableEq, Repr

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 5 (vigor 2019-05-31). Days before the meeting by which an agenda proposal must reach
the secretary-general (`none`: no deadline). -/
def proposalDeadlineDays (r : ProposalReading) (ordinary : Bool) : Option Nat :=
  match r with
  | .literalRevoked => none
  | .agendaNotice => some (agendaNotice ordinary + 2)
  | .convocationNotice => some (convocationNotice ordinary + 2)

/-- Source: DLR 19/2010/A [corpo] art. 47 n.º 5 (vigor 2019-05-31). An agenda proposal needs at least five members and must be
sent at least the deadline's number of days before the meeting. -/
def agendaProposalAdmissible (r : ProposalReading) (ordinary : Bool) (proposers daysBeforeMeeting : Nat) : Bool :=
  decide (5 ≤ proposers) &&
    (match proposalDeadlineDays r ordinary with
     | none => true
     | some k => decide (k ≤ daysBeforeMeeting))

/-- Finding: n.º 5 refers to the revoked n.º 4. The natural reading is n.º 3 (10/6 days); n.º 2 and
"no deadline" are here only for comparison. -/
theorem art47_proposal_readings_differ :
    proposalDeadlineDays .literalRevoked true = none ∧
    proposalDeadlineDays .agendaNotice true = some 10 ∧ proposalDeadlineDays .agendaNotice false = some 6 ∧
    proposalDeadlineDays .convocationNotice true = some 17 ∧ proposalDeadlineDays .convocationNotice false = some 10 ∧
    agendaProposalAdmissible .literalRevoked true 5 1 = true ∧
    agendaProposalAdmissible .agendaNotice true 5 1 = false := by decide

theorem art47_agenda_after_convocation (o : Bool) : agendaNotice o < convocationNotice o := by
  cases o <;> decide

/-! ## Art. 48 — quorum and deliberations -/

/-- Source: DLR 19/2010/A [corpo] art. 48 n.º 1 (vigor 2019-05-31). First call: at least half of the voting members present. -/
def firstCallQuorum (votingMembers present : Nat) : Bool := decide (votingMembers ≤ 2 * present)

/-- Source: DLR 19/2010/A [corpo] art. 48 n.º 2 (vigor 2019-05-31). Second call (half an hour later): deliberation only with at
least one third of the members in office present. -/
def secondCallQuorum (inOffice present : Nat) : Bool := decide (inOffice ≤ 3 * present)

/-- Source: DLR 19/2010/A [corpo] art. 48 n.º 3 (vigor 2019-05-31). Matters off the agenda: only in ordinary meetings with at least
two thirds of the members recognising urgency. -/
def offAgendaAllowed (ordinary : Bool) (members recognising : Nat) : Bool :=
  ordinary && decide (2 * members ≤ 3 * recognising)

/-- Source: DLR 19/2010/A [corpo] art. 48 n.º 4 (vigor 2019-05-31). Reading A: consensus, or a majority of the members in office,
the president's casting vote breaking an exact half/half split. -/
def passesA (consensus : Bool) (inOffice yes : Nat) (presidentVotesYes : Bool) : Bool :=
  consensus || decide (2 * yes > inOffice) || (decide (2 * yes = inOffice) && presidentVotesYes)

/-- Source: DLR 19/2010/A [corpo] art. 48 n.º 4 (vigor 2019-05-31). Reading B: consensus, or a majority of the votes of those
present (yes against no), casting vote on a tie. -/
def passesB (consensus : Bool) (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  consensus || decide (yes > no) || (decide (yes = no) && decide (0 < yes) && presidentVotesYes)

/-- Finding (depends on the reading): under reading A, with fewer than half the members in office
present, nothing passes without consensus. Under reading B it can (`art48_readings_differ`). -/
theorem art48_second_call_cannot_vote (inOffice present yes : Nat) (pv : Bool)
    (hp : 2 * present < inOffice) (hy : yes ≤ present) : passesA false inOffice yes pv = false := by
  simp [passesA]; omega

/-- Under reading A, such a meeting is nevertheless quorate at second call (e.g. 30 members in
office, 10 present). -/
theorem art48_second_call_quorum_reachable_without_majority :
    secondCallQuorum 30 10 = true ∧ ∀ yes ≤ 10, ∀ pv, passesA false 30 yes pv = false := by
  refine ⟨by decide, fun yes hy pv => art48_second_call_cannot_vote 30 10 yes pv (by omega) hy⟩

/-- The 10 members present all vote in favour, out of 30 in office: nothing passes under reading A,
and the deliberation passes under reading B. -/
theorem art48_readings_differ : passesA false 30 10 true = false ∧ passesB false 10 0 true = true := by decide

end Law.Acts.DLR_19_2010_A.P007
