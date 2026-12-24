import Law.Common
import Law.Prazos.Auxiliares
import Law.Profissoes.Ordens

/-!
# DL 349/1999 (Associação / Ordem dos Engenheiros Técnicos), batch 013: installing commission, national and
# regional organs, congress, elections, internal referendum, members' duties, disciplinary prescription

## Articles formalized
* `[decreto]` art. 2 (installing commission: 30-day nomination, 5 to 9 members, mandate ≤ one year).
* `[anexo]` (Estatuto da OET) arts. 12, 13, 15, 21, 22, 25, 28, 32, 33, 34, 35, 37, 38, 39, 42, 44, 45, 46, 49, 50,
  52, 62.
* Triaged: `[anexo]` art. 1 (name, nature and seat: organisational).

## Modelling choices and readings
* Periods in "dias" are calendar days (`Law.Date.toDays`); "dias úteis" are Monday to
  Friday minus a caller-supplied holiday predicate, and a period ends on its last one.
  Periods in months/years use `addMonths` (same day of month, or the
  last day of the target month). Periods in hours (art. 39 n.º 2, art. 46 n.º 3) are `Nat` hour inputs.
* "N dias antes da data" (arts. 32, 33 n.º 1, 37 n.º 2, 44 n.º 2) is read as "at least N days before" (deadline,
  earlier is allowed). Art. 35 n.º 2 "até 10 dias úteis antes": the working days from the dispatch day (inclusive)
  to the election day (exclusive) must be at least 10.
* Art. 12 n.º 2-3: mandates of three years; at most three consecutive mandates in the same office. Mandate lengths are
  in months, in the shape of `Law.Profissoes.Ordens` so the OET can be compared with the Bar
  (`oet_three_mandates_oa_forbids`). n.ºs 4-5 (remuneration, secondment) leave everything to regulation/law.
* Art. 21 n.º 5 "um mínimo de 5 % ou de 100 membros": either threshold suffices.
* Art. 25 n.º 1 "desde que em número não inferior a 75" has two readings: the proposers must number ≥ 75
  (`delegationProposalOk`, used), or the members of the area must number ≥ 75 (`delegationProposalOkAreaReading`);
  they differ (`delegation_readings_differ`).
* Art. 28 n.º 1 "com frequência não inferior a dois anos" is read as "at least once every two years" (interval between
  congresses ≤ 24 months); the literal "interval not less than two years" reading is `congressIntervalLiteral`; the
  two agree only at exactly 24 months (`congress_readings_agree_only_at_24`). Not claimed as a finding.
* Art. 42 n.º 2: the CDN candidates, the bastonário and the vice-presidents can run for one office only.
* Art. 45 n.º 2: when less than one year is left before the new mandate, no early election is due (`none`).
* Art. 50 n.º 2 "voto expresso de dois terços dos membros inscritos": yes votes ≥ 2/3 of the roll.
* Art. 52 n.º 3 suspends the *rights* of the member (not the registration), so the fee exemption of n.º 2 (suspended
  registration) does not apply to a member whose rights were suspended for arrears (`arrears_do_not_exempt`).
* Art. 62: the prescription date is the latest of (start + 3 years) and, when the infraction is also a crime with a
  longer limitation period, (practice + that period); the start is the practice, or the cessation of functions for
  office holders (n.º 2). That the criminal period runs from the practice is a reading.

## Notes (not findings)
* `roll_complaint_decision_due_before_mesa_of_last_day` and `roll_complaint_due_before_lists_close`
  were listed as a finding, which is withdrawn, because the Estatuto has another wording: by Lei
  157/2015 art. 2 it «passa a ter a redação constante do anexo I à presente lei». The DB still
  prints arts. 33 and 37 in the wording of 2011, where the «mesa eleitoral» decides the complaints
  on the rolls «no prazo de 4 dias» and can be constituted «até cinco dias antes da data das
  eleições ou do referendo». In the wording that Lei 157/2015 first gave, art. 53 n.º 2 still had
  the elector «reclamar para a mesa eleitoral»: the DB shows it in annex II, the republication (art.
  6). Lei 70/2023 art. 2 changed it: since 2024-03-01, in annex I, the elector can «reclamar para a
  comissão eleitoral».
* `[decreto]` art. 2 has two paragraphs numbered "3" (DB text as published); the second is encoded as the mandate
  rule. The article is a 1999 transitional rule whose commission has long been spent; formalized as written.
* The DB gives art. 25 a vigor date of 2027-07-27, after the snapshot; cited as shown.
* Art. 21 n.º 2 f) lets a section assembly "pedir a convocação" of the assembleia de representantes, while art. 15
  n.º 5 convenes it extraordinarily only "por iniciativa do conselho directivo nacional": the request is not binding.
* Art. 13 n.º 5 b) and art. 15 n.º 5 are in the right order: the representatives' meeting (by 30 November) precedes
  the general assembly's plan-and-budget deadline (15 December) every year (`ar_before_ag_plan`).

## Findings
None.

## Left out
Art. 12 n.ºs 4-5; art. 13 n.º 5-7 content other than the dates; art. 15 n.º 4 and art. 21 n.º 2, art. 22 n.º 2
(lists of competences, except the 30-day deadline in art. 22 n.º 2 e)); art. 25 n.º 4; art. 28 n.ºs 3-4; art. 44
n.ºs 4-5 (identification contents); art. 49 n.ºs 1-2 (duty to debate); art. 52 n.º 1 (list of duties).
-/

namespace Law.Acts.DL_349_1999.P013

open Law
open Law.Prazos (dentroDeDiasUteis semFeriados)
open Law.Profissoes.Ordens (sumL sumL_le_len_mul oaMandateOk)

/-! ## Date helpers -/

/-- `d` plus `n` months: same day-of-month, or the last day of the target month if it does not exist. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- Monday to Friday and not a holiday (holidays are a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  decide (Date.weekday t < 5) && !holiday t

/-- Working days among the `n` days starting at day number `s` (inclusive). -/
def workingDaysFrom (holiday : Date → Bool) (s : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => workingDaysFrom holiday s n + (if isWorkingDay holiday (Date.ofDays (s + n)) then 1 else 0)

/-- Not before `start`, nor after the last of the `k` working days that follow it. -/
def withinWorkingDays (holiday : Date → Bool) (k : Nat) (start done : Date) : Bool :=
  decide (start.toDays ≤ done.toDays) && dentroDeDiasUteis (semFeriados holiday) start k done

/-- From Tuesday, 6 January 2026: eight working days end on Friday the 16th, and three on Friday the
9th. -/
example : [16, 17].map (fun d => withinWorkingDays (fun _ => false) 8 ⟨2026, 1, 6⟩ ⟨2026, 1, d⟩) =
      [true, false] ∧
    [9, 10].map (fun d => withinWorkingDays (fun _ => false) 3 ⟨2026, 1, 6⟩ ⟨2026, 1, d⟩) =
      [true, false] := by decide +kernel

/-- `a` is at least `n` calendar days before `b`. -/
def atLeastDaysBefore (n : Nat) (a b : Date) : Bool := decide (a.toDays + n ≤ b.toDays)

/-- `b` is after `a` and at most `n` calendar days after it. -/
def withinDaysAfter (n : Nat) (a b : Date) : Bool :=
  decide (a.toDays ≤ b.toDays) && decide (b.toDays ≤ a.toDays + n)

/-! ## `[decreto]` art. 2 — installing commission -/

/-- Source: DL 349/1999 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The portaria naming the installing commission
is due within 30 days of the decree's entry into force (a parameter). -/
def commissionNamedOnTime (entryIntoForce portaria : Date) : Bool :=
  withinDaysAfter 30 entryIntoForce portaria

/-- Source: DL 349/1999 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Five to nine members, with the different
associations of technical engineers represented (a judgment input). -/
def commissionCompositionOk (members : Nat) (associationsRepresented : Bool) : Bool :=
  decide (5 ≤ members ∧ members ≤ 9) && associationsRepresented

/-- Source: DL 349/1999 [decreto] art. 2 n.º 3 (second) (vigor 1900-01-01). The commission's mandate ends at the
investiture of the national organs, and in any case one year after it started. -/
def commissionMandateEnd (start : Date) (investiture : Option Date) : Date :=
  let cap := addMonths start 12
  match investiture with
  | some i => if i < cap then i else cap
  | none => cap

theorem commission_mandate_le_one_year (s : Date) (i : Option Date) :
    (commissionMandateEnd s i).key ≤ (addMonths s 12).key := by
  unfold commissionMandateEnd
  cases i with
  | none => exact Nat.le_refl _
  | some i =>
    simp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Art. 12 — terms of office -/

/-- Source: DL 349/1999 [anexo] art. 12 n.ºs 2-3 (vigor 2011-07-27). Consecutive mandates (months) in one office:
each at most three years, re-election allowed but no more than three consecutive mandates. -/
def oetMandateOk (c : List Nat) : Prop := c.length ≤ 3 ∧ ∀ d ∈ c, d ≤ 36

instance (c : List Nat) : Decidable (oetMandateOk c) := by unfold oetMandateOk; infer_instance

/-- Consecutive tenure in one office is at most nine years. -/
theorem oet_tenure_le_108_months (c : List Nat) (h : oetMandateOk c) : sumL c ≤ 108 := by
  have := sumL_le_len_mul c 36 h.2
  have := Nat.mul_le_mul_right 36 h.1
  omega

/-- Three full consecutive mandates are allowed at the OET but not at the Bar (Lei 145/2015, as encoded in
`Law.Profissoes.Ordens`). -/
theorem oet_three_mandates_oa_forbids :
    oetMandateOk [36, 36, 36] ∧ ¬ oaMandateOk [36, 36, 36] := by
  unfold oaMandateOk; decide

/-! ## Art. 13 — general assembly -/

/-- Who may request an extraordinary general assembly. -/
structure AGRequest where
  cdn : Bool
  representatives : Bool
  sectionBoards : Bool
  members : Nat
  agendaAttached : Bool

/-- Source: DL 349/1999 [anexo] art. 13 n.º 4 (vigor 2011-07-27). The president of the mesa must convene an
extraordinary general assembly when the CDN, the assembleia de representantes, the section boards or at least 300
effective members request it, with a proposed agenda. -/
def agExtraordinaryDue (r : AGRequest) : Bool :=
  (r.cdn || r.representatives || r.sectionBoards || decide (300 ≤ r.members)) && r.agendaAttached

/-- Source: DL 349/1999 [anexo] art. 13 n.º 5 a) (vigor 2011-07-27). The report and consolidated accounts of year
`y` are voted by 30 April of `y + 1`. -/
def agAccountsOnTime (y : Nat) (d : Date) : Bool := decide (d.y = y + 1 ∧ d ≤ ⟨y + 1, 4, 30⟩)

/-- Source: DL 349/1999 [anexo] art. 13 n.º 5 b) (vigor 2011-07-27). The plan of activities and consolidated budget
are voted by 15 December of each year. -/
def agPlanDeadline (y : Nat) : Date := ⟨y, 12, 15⟩

/-! ## Art. 15 — assembleia de representantes -/

/-- Source: DL 349/1999 [anexo] art. 15 n.º 5 (vigor 2011-07-27). The ordinary meeting (plan, budget, fees) is held
by 30 November; an extraordinary meeting only on the CDN's initiative. -/
def arOrdinaryDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: DL 349/1999 [anexo] art. 15 n.º 5 (vigor 2011-07-27). Extraordinary meetings: on the CDN's initiative
only (a request by a section assembly under art. 21 n.º 2 f) does not by itself convene it). -/
def arExtraordinaryConvened (cdnInitiative : Bool) (_sectionAssemblyRequest : Bool) : Bool := cdnInitiative

theorem ar_before_ag_plan (y : Nat) : arOrdinaryDeadline y < agPlanDeadline y := by
  show y * 10000 + 11 * 100 + 30 < y * 10000 + 12 * 100 + 15
  omega

/-! ## Arts. 21-22 — section assemblies and section boards -/

/-- Source: DL 349/1999 [anexo] art. 21 n.º 5 (vigor 2011-07-27). An extraordinary section assembly is held on the
initiative of the section board or fiscal council, or at the request of at least 5 % or 100 effective members. -/
def sectionAssemblyExtraordinary (boardOrFiscal : Bool) (sectionMembers requesters : Nat) : Bool :=
  boardOrFiscal || decide (20 * requesters ≥ sectionMembers) || decide (100 ≤ requesters)

/-- Above 2000 members the 100-member threshold is the lower one; at or below, 5 % is. -/
theorem section_threshold_switch (n : Nat) :
    (sectionAssemblyExtraordinary false n 100 = true) ∧
    (n ≤ 2000 → sectionAssemblyExtraordinary false n ((n + 19) / 20) = true) := by
  constructor
  · simp [sectionAssemblyExtraordinary]
  · intro _; simp [sectionAssemblyExtraordinary]; omega

/-- Source: DL 349/1999 [anexo] art. 21 n.ºs 3-4 (vigor 2011-07-27). The mesa has three members (president and
two secretaries); the ordinary session (budget, management acts) is held in March. -/
def sectionOrdinaryOk (d : Date) (mesaSize : Nat) : Bool := decide (d.m = 3) && decide (mesaSize = 3)

/-- Source: DL 349/1999 [anexo] art. 22 n.º 1 (vigor 2011-07-27). Section board: president, vice-president,
secretary, treasurer and one vogal. -/
def sectionBoardSize : Nat := 5

/-- Source: DL 349/1999 [anexo] art. 22 n.º 2 e) (vigor 2011-07-27). The report and accounts of the previous year go
to the section fiscal council at least 30 days before the section assembly. -/
def sectionAccountsOnTime (delivered assembly : Date) : Bool := atLeastDaysBefore 30 delivered assembly

/-! ## Art. 25 — delegations -/

/-- Source: DL 349/1999 [anexo] art. 25 n.ºs 1-3 (vigor 2027-07-27). A delegation can be created on the proposal of
at least 50 % of the members with professional domicile in the area, and not fewer than 75 proposers; in the
autonomous regions (an island or group of islands) regardless of numbers; always with the section assembly's
approval. -/
def delegationProposalOk (autonomousRegion : Bool) (areaMembers proposers : Nat) (assemblyApproved : Bool) : Bool :=
  (autonomousRegion || (decide (2 * proposers ≥ areaMembers) && decide (75 ≤ proposers))) && assemblyApproved

/-- Alternative reading of art. 25 n.º 1: the 75 refers to the members of the area. -/
def delegationProposalOkAreaReading (autonomousRegion : Bool) (areaMembers proposers : Nat)
    (assemblyApproved : Bool) : Bool :=
  (autonomousRegion || (decide (2 * proposers ≥ areaMembers) && decide (75 ≤ areaMembers))) && assemblyApproved

theorem delegation_readings_differ :
    delegationProposalOkAreaReading false 100 50 true = true ∧ delegationProposalOk false 100 50 true = false := by
  decide

/-- On the mainland, an area with fewer than 75 members can never have a delegation (either reading). -/
theorem delegation_small_area_impossible (m p : Nat) (b : Bool) (h : m < 75) (hp : p ≤ m) :
    delegationProposalOk false m p b = false := by
  simp [delegationProposalOk]; omega

/-! ## Art. 28 — congress -/

/-- Source: DL 349/1999 [anexo] art. 28 n.ºs 1-2 (vigor 2011-07-27). Congresses at least every two years (interval
in months ≤ 24), held in turn in the regional sections (two consecutive congresses not in the same section). -/
def congressOk (intervalMonths : Nat) (prevSection nextSection : Nat) : Bool :=
  decide (intervalMonths ≤ 24) && decide (prevSection ≠ nextSection)

/-- Literal alternative reading of art. 28 n.º 1: an interval not less than two years. -/
def congressIntervalLiteral (intervalMonths : Nat) : Bool := decide (24 ≤ intervalMonths)

theorem congress_readings_agree_only_at_24 (m : Nat) (s t : Nat) (h : s ≠ t) :
    (congressOk m s t = congressIntervalLiteral m) ↔ m = 24 := by
  simp [congressOk, congressIntervalLiteral, h]; omega

/-! ## Arts. 32-39 — electoral acts -/

/-- Source: DL 349/1999 [anexo] art. 32 (vigor 1900-01-01). Elections and referendums are announced (posting at the
national and regional seats and two newspapers) at least 60 days before. -/
def convocationOk (posted twoNewspapers : Bool) (announcement act : Date) : Bool :=
  posted && twoNewspapers && atLeastDaysBefore 60 announcement act

/-- Source: DL 349/1999 [anexo] art. 33 n.º 1 (vigor 2011-07-27). The electoral rolls are posted 45 days before the
election. -/
def rollsPostedOk (posting election : Date) : Bool := atLeastDaysBefore 45 posting election

/-- Source: DL 349/1999 [anexo] art. 33 n.º 2 (vigor 2011-07-27). A complaint on the rolls is filed in the 15 days
following the posting and decided by the mesa eleitoral within 4 days. -/
def rollComplaintTimely (posting complaint : Date) : Bool :=
  decide (posting.toDays < complaint.toDays) && decide (complaint.toDays ≤ posting.toDays + 15)

/-- Source: DL 349/1999 [anexo] art. 33 n.º 2 (vigor 2011-07-27). Day number by which the mesa must decide. -/
def rollComplaintDecisionDue (complaint : Date) : Nat := complaint.toDays + 4

/-- Source: DL 349/1999 [anexo] art. 34 (vigor 1900-01-01). Polling stations are open at least ten hours (minutes). -/
def pollingHoursOk (openMinutes : Nat) : Bool := decide (600 ≤ openMinutes)

/-- Source: DL 349/1999 [anexo] art. 35 n.º 2 (vigor 2011-07-27). Ballots and candidate lists are sent to the
effective members at least 10 working days before the election (dispatch day counted, election day not). -/
def ballotsSentOk (holiday : Date → Bool) (dispatch election : Date) : Bool :=
  decide (dispatch.toDays ≤ election.toDays) &&
    decide (10 ≤ workingDaysFrom holiday dispatch.toDays (election.toDays - dispatch.toDays))

/-- Source: DL 349/1999 [anexo] art. 37 n.ºs 1-2 (vigor 2011-07-27). A mesa in every regional seat, constituted by
the section assembly at least five days before the election, presided by its representative and with one member
of each competing list. -/
def mesaOk (inEveryRegionalSeat : Bool) (constituted election : Date) (lists members : Nat) : Bool :=
  inEveryRegionalSeat && atLeastDaysBefore 5 constituted election && decide (members = 1 + lists)

/-- Source: DL 349/1999 [anexo] art. 38 n.º 2 (vigor 2011-07-27). The final count is made at the seat within seven
days of the vote. -/
def finalCountOnTime (vote count : Date) : Bool := withinDaysAfter 7 vote count

/-- Source: DL 349/1999 [anexo] art. 39 n.ºs 1-4 (vigor 2011-07-27). Electoral complaint and appeal chain: complaint
to the mesa within 3 days after the vote; decision within 48 hours; appeal to the CDN within 8 working days of the
communication of the decision; CDN convened within the 8 following days. -/
structure ElectoralChallenge where
  voteEnd : Date
  complaint : Date
  decisionHours : Nat
  communicated : Date
  appeal : Date
  cdnConvened : Date

/-- Source: DL 349/1999 [anexo] art. 39 n.º 1 (vigor 2011-07-27). Complaint within three days after the vote. -/
def complaintTimely (c : ElectoralChallenge) : Bool := withinDaysAfter 3 c.voteEnd c.complaint

/-- Source: DL 349/1999 [anexo] art. 39 n.º 2 (vigor 2011-07-27). The mesa decides within 48 hours. -/
def mesaDecisionTimely (c : ElectoralChallenge) : Bool := decide (c.decisionHours ≤ 48)

/-- Source: DL 349/1999 [anexo] art. 39 n.º 3 (vigor 2011-07-27). Appeal within 8 working days of the communication. -/
def appealTimely (holiday : Date → Bool) (c : ElectoralChallenge) : Bool :=
  withinWorkingDays holiday 8 c.communicated c.appeal

/-- Source: DL 349/1999 [anexo] art. 39 n.º 4 (vigor 2011-07-27). The CDN is convened within the 8 following days. -/
def cdnConvenedTimely (c : ElectoralChallenge) : Bool := withinDaysAfter 8 c.appeal c.cdnConvened

/-! ## Arts. 42-46 — candidacies -/

/-- Offices relevant to art. 42 n.º 2. -/
inductive Office where
  | bastonario | vicePresidente | cdn | other (n : Nat)
  deriving DecidableEq, Repr

def Office.exclusive : Office → Bool
  | .bastonario | .vicePresidente | .cdn => true
  | .other _ => false

/-- Source: DL 349/1999 [anexo] art. 42 n.ºs 1-2 (vigor 2011-07-27). Eligible iff effective member for more than six
months with full rights; a candidate to the CDN, bastonário or vice-president runs for that office only. -/
def eligible (admission election : Date) (fullRights : Bool) (offices : List Office) : Bool :=
  fullRights && decide (addMonths admission 6 < election) &&
    (!(offices.any Office.exclusive) || decide (offices.length = 1))

/-- Scope of a candidacy (art. 44 n.º 3). -/
inductive CandidacyScope where
  | allOrgans | nationalOrgans | regionalOrgans (region : Nat) | collegeBoard (college : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 349/1999 [anexo] art. 44 n.ºs 1-3 (vigor 2011-07-27). Delivered to the mesa of the section assembly
with each candidate's acceptance and the programme, at least 30 days before the election, subscribed by at least
100 effective members (any of the four scopes). -/
def candidacyOk (_scope : CandidacyScope) (acceptances programme : Bool) (delivered election : Date)
    (subscribers : Nat) : Bool :=
  acceptances && programme && atLeastDaysBefore 30 delivered election && decide (100 ≤ subscribers)

/-- Source: DL 349/1999 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Ordinary elections are held in the last quarter of
the year in which the mandate ends. -/
def ordinaryElectionOk (mandateEndYear : Nat) (d : Date) : Bool :=
  decide (d.y = mandateEndYear ∧ 10 ≤ d.m ∧ d.m ≤ 12)

/-- Source: DL 349/1999 [anexo] art. 45 n.º 2 (vigor 1900-01-01). After loss of quorum or dismissal, elections within
the three following months, unless less than one year is left before the new mandate (`none`: no early election). -/
def earlyElectionDeadline (event newMandateStart : Date) : Option Date :=
  if newMandateStart < addMonths event 12 then none else some (addMonths event 3)

/-- Source: DL 349/1999 [anexo] art. 46 n.ºs 1-3 (vigor 1900-01-01). Regularisation of candidacies: verification within
5 days after the delivery deadline; the first subscriber fixes the irregularities within 3 working days of the
return; otherwise rejection within 24 hours. -/
structure Regularisation where
  deliveryClose : Date
  verified : Date
  returned : Date
  fixed : Option Date
  rejectionHours : Nat

def regularisationVerifiedOnTime (r : Regularisation) : Bool := withinDaysAfter 5 r.deliveryClose r.verified

/-- Source: DL 349/1999 [anexo] art. 46 n.ºs 2-3 (vigor 1900-01-01). The candidacy stands iff fixed within three
working days; otherwise it must be rejected within 24 hours of the end of that period. -/
def candidacyStands (holiday : Date → Bool) (r : Regularisation) : Bool :=
  match r.fixed with
  | some f => withinWorkingDays holiday 3 r.returned f
  | none => false

def rejectionOnTime (r : Regularisation) : Bool := decide (r.rejectionHours ≤ 24)

/-! ### Roll complaints vs the composition of the mesa (not a finding, see Notes) -/

/-- Not a finding, because Lei 157/2015 art. 2 replaced the wording of the Estatuto: even a
complaint filed the day after a rolls posting made 45 days before is due for decision 40 days before
the election, ten days before the candidacies (and so the competing lists that must sit in the mesa)
close. -/
theorem roll_complaint_due_before_lists_close (posting complaint election : Date)
    (hp : posting.toDays + 45 = election.toDays) (hc : complaint.toDays = posting.toDays + 1) :
    rollsPostedOk posting election = true ∧ rollComplaintTimely posting complaint = true ∧
    rollComplaintDecisionDue complaint + 30 < election.toDays := by
  simp [rollsPostedOk, rollComplaintTimely, rollComplaintDecisionDue, atLeastDaysBefore]; omega

/-- Not a finding, for the same reason: every decision on a timely roll complaint is due at least 26
days before the election, i.e. before a mesa constituted on the last day art. 37 n.º 2 allows (5
days before) exists. -/
theorem roll_complaint_decision_due_before_mesa_of_last_day
    (posting complaint constituted election : Date)
    (hp : rollsPostedOk posting election = true) (hc : rollComplaintTimely posting complaint = true)
    (hm : constituted.toDays + 5 = election.toDays) :
    rollComplaintDecisionDue complaint + 26 ≤ election.toDays ∧
    rollComplaintDecisionDue complaint < constituted.toDays := by
  simp [rollsPostedOk, rollComplaintTimely, rollComplaintDecisionDue, atLeastDaysBefore] at *; omega

/-! ## Arts. 49-50 — internal referendum -/

/-- Source: DL 349/1999 [anexo] art. 49 n.º 3 (vigor 2011-07-27). A proposal subscribed by at least 3 % of the
effective members in full rights cannot be amended. -/
def referendumProposalLocked (effectiveMembers subscribers : Nat) : Bool :=
  decide (100 * subscribers ≥ 3 * effectiveMembers)

/-- Source: DL 349/1999 [anexo] art. 50 n.º 1 (vigor 2011-07-27). Binding iff the voters exceed half the effective
members on the rolls. -/
def referendumBinding (onRoll voters : Nat) : Bool := decide (2 * voters > onRoll)

/-- Source: DL 349/1999 [anexo] art. 50 n.º 2 (vigor 2011-07-27). Dissolution needs the yes vote of two thirds of
the members on the rolls. -/
def dissolutionApproved (onRoll yes : Nat) : Bool := decide (3 * yes ≥ 2 * onRoll)

/-- A dissolution vote that reaches its two-thirds threshold is always binding (non-empty roll). -/
theorem dissolution_implies_binding (onRoll voters yes : Nat) (h0 : 0 < onRoll) (hy : yes ≤ voters)
    (h : dissolutionApproved onRoll yes = true) : referendumBinding onRoll voters = true := by
  simp [dissolutionApproved, referendumBinding] at *; omega

/-! ## Art. 52 — fees -/

/-- Source: DL 349/1999 [anexo] art. 52 n.º 2 (vigor 2011-07-27). Fees are due unless the registration is suspended,
except where the suspension results from disciplinary proceedings. -/
def feesDue (registrationSuspended disciplinarySuspension : Bool) : Bool :=
  !registrationSuspended || disciplinarySuspension

/-- Source: DL 349/1999 [anexo] art. 52 n.º 3 (vigor 2011-07-27). Arrears of more than six months automatically
suspend the rights of an effective member. -/
def rightsSuspended (oldestUnpaidDue today : Date) : Bool := decide (addMonths oldestUnpaidDue 6 < today)

/-- Suspension of rights for arrears is not suspension of the registration: fees keep falling due. -/
theorem arrears_do_not_exempt (due today : Date) (_h : rightsSuspended due today = true) :
    feesDue false false = true := rfl

/-! ## Art. 62 — disciplinary prescription -/

/-- `x` if the condition holds and `x` is later than `b`, else `b`. -/
def laterIf (c : Bool) (b x : Date) : Date := if c && decide (b < x) then x else b

theorem key_le_laterIf (c : Bool) (b x : Date) : b.key ≤ (laterIf c b x).key := by
  unfold laterIf
  by_cases h : (c && decide (b < x)) = true
  · rw [if_pos h]
    simp at h
    exact Nat.le_of_lt h.2
  · rw [if_neg h]; exact Nat.le_refl _

/-- Source: DL 349/1999 [anexo] art. 62 n.ºs 1-3 (vigor 2011-02-27). Prescription date of a disciplinary procedure:
3 years from the practice (or from cessation of functions for office holders), or the criminal limitation period
from the practice when the infraction is also a crime and that period is longer. -/
def prescriptionDate (practice : Date) (officeHolderCessation : Option Date) (criminalYears : Option Nat) : Date :=
  let base := addMonths (officeHolderCessation.getD practice) 36
  match criminalYears with
  | some n => laterIf (decide (3 < n)) base (addMonths practice (12 * n))
  | none => base

/-- Source: DL 349/1999 [anexo] art. 62 n.º 4 (vigor 2011-02-27). Liability remains during suspension and after
leaving the Ordem for facts committed before leaving. -/
def disciplinaryLiable (fact : Date) (left : Option Date) (_suspended : Bool) : Bool :=
  match left with
  | some l => decide (fact < l)
  | none => true

theorem prescription_not_before_three_years (p : Date) (c : Option Date) (n : Option Nat) :
    (addMonths (c.getD p) 36).key ≤ (prescriptionDate p c n).key := by
  cases n with
  | none => exact Nat.le_refl _
  | some n => exact key_le_laterIf _ _ _

end Law.Acts.DL_349_1999.P013
