import Law.Common

/-!
# Lei n.º 14/2002 (trade-union rights of PSP police officers) — batch 007

## Articles formalized
Context `corpo`: 12, 13, 14, 15, 17, 17-A, 18, 19, 21, 22, 23, 27, 30, 31, 34, 36, 37, 38. Nothing
triaged.

## Modelling choices and readings
* Calendar periods are counted on day numbers (`Date.toDays`); "no prazo de N dias" after an event means the act's
  day number is at most the event's plus N. The statute does not say how periods are counted; this is a reading.
* Working days ("dias úteis"): Monday–Friday that are not holidays; holidays are an input predicate `hol`.
  "Com a antecedência de k dias úteis" counts back from the start: at least k working days in the
  half-open interval [communication, start) (`noticeOnTime`). The working-day search in
  `firstWorkingAfter` uses a 60-day fuel bound.
* "Até 15 de janeiro de cada ano": the communication date is on or before 15 January of that year.
* Art. 12 n.º 2: the number of credit holders is 0 below 100 members, 1 from 100 to 200 inclusive, and one per 200
  "ou fração" above 200 (ceiling). `creditHolders_eq_ceil` shows that from 100 members on, alínea a) is just the
  alínea b) formula. Which members are designated is the union's choice: a member's rank in the designation is input.
* Art. 12 n.º 1: an absence's ordinal in the calendar year is input; justified up to the 33rd; it counts as service
  but is unpaid. The relation between the n.º 1 absences and the n.º 2 paid credit days is not stated (reading: two
  separate regimes, as n.º 1 opens with "sem prejuízo do disposto no número seguinte").
* Art. 17 n.º 2: tacit deferral is avoided only if an express refusal is both issued and notified within 20 days
  (reading of "proferido ... no prazo de 20 dias ... e notificado").
* Art. 17-A n.º 2: the mandate is measured in months (≤ 48).
* Art. 21: `appealPending` makes the n.º 4 impediment ineffective (n.º 6 suspensive effect).
* Art. 30 n.º 1 "mais de seis anos": the request date is strictly after the sixth anniversary of the start of
  effective service (`addYears`, last day of month if the day does not exist). N.º 5 (regime of art. 49 of DL
  243/2015) is a bare reference and is not encoded.
* Art. 31 n.º 2 c): a federation needs at least one member association (otherwise "individualmente" would be vacuous);
  this is a reading. `federation_does_not_aggregate` shows representativeness is not summed.
* Art. 37: supplementary negotiation is modelled on working-day indices counted from the closure of the negotiation.
* Art. 38 n.º 6: when information was requested under art. 32 n.º 3, the 20 days run from the working day after its
  receipt instead of from the receipt of the draft.

## Notes (not findings)
* Art. 13, 14 speak of "crédito de horas" for the directors' credit that art. 12 n.º 2 grants in days; terminology only.
* Art. 18 n.º 3 lists both "comandos territoriais" (d) and their "divisões policiais" (f) as organic units, so the
  10 % test may be run on either; `unit_choice_matters` shows the two choices can give different results. Which unit
  applies follows from where the delegate is elected under the union's statutes; recorded as a note.

## Findings
None.

## Left out
Art. 12 n.º 4 and art. 34 n.º 3, 6 (bare references); art. 21 n.º 3 (discretionary authorisation, covered through the
art. 22 procedure); art. 27 n.º 1, 2, 6; art. 34 n.º 1, 2, 4; art. 38 n.º 2 to 4 (descriptive or referring to "a lei").
-/

namespace Law.Acts.Lei_14_2002.P007

open Law

/-! ## Calendar helpers -/

/-- Working day: Monday–Friday and not a holiday (`hol` is an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- Number of working days in the half-open interval (a, b], on day numbers. -/
def workingDaysAfter (hol : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay hol (Date.ofDays (a.toDays + i + 1)))).length

/-- Number of working days in the half-open interval [a, b), on day numbers. -/
def workingDaysBefore (hol : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isWorkingDay hol (Date.ofDays (a.toDays + i)))).length

/-- A communication on `comm` gives at least `k` working days' notice of `start`: `k` of them from
the day of the communication, which counts, to the eve of `start`.

Source: Lei 14/2002 [corpo] arts. 13 n.º 4, 15, 19 n.º 3, 27 n.º 3, 36 (vigor 2019-10-16); DL
47344/1966 [anexo] art. 279 b) (vigor 1900-01-01), counted back. -/
def noticeOnTime (hol : Date → Bool) (k : Nat) (comm start : Date) : Bool :=
  decide (k ≤ workingDaysBefore hol comm start)

/-- With no holidays, two working days ahead of Tuesday 17 March 2026 is Friday the 13th; Sunday the
15th is too late. -/
example :
    noticeOnTime (fun _ => false) 2 ⟨2026, 3, 13⟩ ⟨2026, 3, 17⟩ = true ∧
    noticeOnTime (fun _ => false) 2 ⟨2026, 3, 15⟩ ⟨2026, 3, 17⟩ = false := by decide +kernel

/-- A working-day notice of `k ≥ 1` days always implies at least `k` calendar days. -/
theorem noticeOnTime_calendar (hol : Date → Bool) (k : Nat) (comm start : Date) (hk : 1 ≤ k)
    (h : noticeOnTime hol k comm start = true) : comm.toDays + k ≤ start.toDays := by
  simp only [noticeOnTime, decide_eq_true_eq, workingDaysBefore] at h
  have := List.length_filter_le
    (fun i => isWorkingDay hol (Date.ofDays (comm.toDays + i)))
    (List.range (start.toDays - comm.toDays))
  simp only [List.length_range] at this
  omega

/-- Offset (≥ `i`) of the first working day after day number `n`, searching with `fuel`. -/
def firstWorkingAfter (hol : Date → Bool) (n : Nat) : Nat → Nat → Nat
  | 0, i => i
  | fuel + 1, i => if isWorkingDay hol (Date.ofDays (n + i)) then i else firstWorkingAfter hol n fuel (i + 1)

theorem firstWorkingAfter_ge (hol : Date → Bool) (n : Nat) :
    ∀ fuel i, i ≤ firstWorkingAfter hol n fuel i := by
  intro fuel
  induction fuel with
  | zero => intro i; simp [firstWorkingAfter]
  | succ f ih =>
    intro i
    simp only [firstWorkingAfter]
    split
    · exact Nat.le_refl i
    · exact Nat.le_trans (Nat.le_succ i) (ih (i + 1))

/-- Day number of the working day immediately after day `t`. -/
def nextWorkingDayNum (hol : Date → Bool) (t : Date) : Nat := t.toDays + firstWorkingAfter hol t.toDays 60 1

/-- 15 January of year `y`. -/
def jan15 (y : Nat) : Date := ⟨y, 1, 15⟩

/-- Within `n` calendar days after `event`. -/
def withinDays (n : Nat) (event act : Date) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Same month and day `n` years later; last day of the month if that day does not exist. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 12 — absences and credit of the union directors -/

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 1 (vigor 2019-10-16). Annual cap of justified absences of directors. -/
def maxJustifiedAbsences : Nat := 33

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 1 (vigor 2019-10-16). The `ordinal`-th absence of the year by a director
for union duties is justified (n.º 3: not for federations, unions or confederations). -/
def absenceJustified (federationLevel forUnionDuties : Bool) (ordinal : Nat) : Bool :=
  !federationLevel && forUnionDuties && decide (ordinal ≤ maxJustifiedAbsences)

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 1 (vigor 2019-10-16). A justified absence counts as effective service for
all legal purposes but is not paid ("salvo quanto à remuneração"). -/
def absenceEffects (justified : Bool) : Bool × Bool := (justified, false)  -- (counts as service, paid)

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 2 (vigor 2019-10-16). Paid credit days per month of a credit holder. -/
def creditDaysPerMonth : Nat := 4

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 2 a) b) (vigor 2019-10-16). Number of directors who may hold the credit:
one for 100..200 members, one per 200 members or fraction above 200, none below 100. -/
def creditHolders (members : Nat) : Nat :=
  if members < 100 then 0 else if members ≤ 200 then 1 else (members + 199) / 200

/-- Source: Lei 14/2002 [corpo] art. 12 n.º 2, 3 (vigor 2019-10-16). The director ranked `rank` (1-based) in the
union's designation holds the 4-day credit; never for federations, unions or confederations. -/
def directorHasCredit (federationLevel : Bool) (members rank : Nat) : Bool :=
  !federationLevel && decide (1 ≤ rank) && decide (rank ≤ creditHolders members)

/-- From 100 members on, alínea a) coincides with the "per 200 or fraction" formula of alínea b). -/
theorem creditHolders_eq_ceil (n : Nat) (h : 100 ≤ n) : creditHolders n = (n + 199) / 200 := by
  unfold creditHolders; repeat' split
  all_goals omega

theorem creditHolders_mono (a b : Nat) (h : a ≤ b) : creditHolders a ≤ creditHolders b := by
  unfold creditHolders; repeat' split
  all_goals omega

/-- Each additional member raises the number of credit holders by at most one. -/
theorem creditHolders_step (n : Nat) : creditHolders (n + 1) ≤ creditHolders n + 1 := by
  unfold creditHolders; repeat' split
  all_goals omega

/-- The paid credit of a holder (48 days a year) exceeds the 33 justified unpaid absences of n.º 1. -/
theorem credit_exceeds_absences : maxJustifiedAbsences < 12 * creditDaysPerMonth := by decide

/-! ## Art. 13 — formalities of the directors' credit -/

/-- Source: Lei 14/2002 [corpo] art. 13 n.º 1, 2, 3 (vigor 2019-10-16). The yearly communication (to the PSP national
directorate and to the services) is on time by 15 January, or within 15 days after a change of the board. -/
def directorCommOnTime (year : Nat) (boardChange : Option Date) (comm : Date) : Bool :=
  match boardChange with
  | none => decide (comm ≤ jan15 year)
  | some c => withinDays 15 c comm

/-- Source: Lei 14/2002 [corpo] art. 13 n.º 4 (vigor 2019-10-16). Notice of the days of absence: two working days in
advance, or, if that was impossible, on one of the two working days immediately after the (first) day of absence. -/
def absenceNoticeOnTime (hol : Date → Bool) (impossible : Bool) (comm start : Date) : Bool :=
  noticeOnTime hol 2 comm start ||
    (impossible && isWorkingDay hol comm &&
      decide (1 ≤ workingDaysAfter hol start comm) && decide (workingDaysAfter hol start comm ≤ 2))

/-! ## Art. 14, 15, 17 — accumulation of credits -/

/-- Source: Lei 14/2002 [corpo] art. 14 n.º 2, 3 (vigor 2019-10-16). The list of directors who may accumulate credits
is on time by 15 January of the year or within 15 days after an election. -/
def accumulationListOnTime (year : Nat) (election : Option Date) (comm : Date) : Bool :=
  decide (comm ≤ jan15 year) || (match election with | some e => withinDays 15 e comm | none => false)

/-- Source: Lei 14/2002 [corpo] art. 15 (vigor 2019-10-16). Use of accumulated credits is notified two working days
before it begins. -/
def accumulatedUseNoticeOnTime (hol : Date → Bool) (comm start : Date) : Bool := noticeOnTime hol 2 comm start

/-- Source: Lei 14/2002 [corpo] art. 17 n.º 1 (vigor 2019-10-16). A refusal of accumulation is valid only for relevant
prejudice to the public interest, by reasoned order of the Minister of Internal Administration, the PSP national
director having been heard. -/
def refusalValid (relevantPrejudice reasonedMinisterialOrder nationalDirectorHeard : Bool) : Bool :=
  relevantPrejudice && reasonedMinisterialOrder && nationalDirectorHeard

/-- Source: Lei 14/2002 [corpo] art. 17 n.º 2 (vigor 2019-10-16). The accumulation is granted unless a valid express
refusal was issued and notified to the union within 20 days of the request. -/
def accumulationGranted (valid : Bool) (request : Date) (refusalIssued refusalNotified : Option Date) : Bool :=
  match refusalIssued, refusalNotified with
  | some i, some n => !(valid && withinDays 20 request i && withinDays 20 request n)
  | _, _ => true

/-- A refusal notified on day 21 comes too late: the request is tacitly granted. -/
theorem late_refusal_granted (valid : Bool) (r i n : Date) (hn : n.toDays = r.toDays + 21) :
    accumulationGranted valid r (some i) (some n) = true := by
  simp only [accumulationGranted, withinDays]
  have : ¬ n.toDays ≤ r.toDays + 20 := by omega
  simp [this]

/-! ## Art. 17-A, 18, 19 — union delegates -/

/-- Source: Lei 14/2002 [corpo] art. 17-A n.º 1, 2 (vigor 2019-10-16). A delegate's mandate is valid when the
delegate was elected by direct and secret vote and the mandate lasts at most four years (48 months). -/
def delegateMandateValid (directSecretVote : Bool) (months : Nat) : Bool := directSecretVote && decide (months ≤ 48)

/-- Source: Lei 14/2002 [corpo] art. 18 n.º 1 (vigor 2019-10-16). Paid hours per month of a delegate's credit. -/
def delegateHoursPerMonth : Nat := 12

/-- Source: Lei 14/2002 [corpo] art. 18 n.º 3 (vigor 2019-10-16). Organic units for the 10 % test. -/
inductive OrgUnit
  | direcaoNacional | servicosSociais | unidadeEspecial | comandoTerritorial | ensinoPolicial | divisaoPolicial
  deriving DecidableEq, Repr

/-- Source: Lei 14/2002 [corpo] art. 18 n.º 1, 2 a) b) (vigor 2019-10-16). A delegate has the 12-hour credit unless the
union has fewer members than 10 % of the officers in active service in the unit (from the PSP social balance), or
the delegate belongs to a federation, union or confederation. -/
def delegateHasCredit (federationLevel : Bool) (membersInUnit officersInUnit : Nat) : Bool :=
  !federationLevel && !decide (10 * membersInUnit < officersInUnit)

/-- Exactly 10 % suffices; one member fewer below the threshold loses the credit. -/
theorem delegate_threshold_exact (k : Nat) :
    delegateHasCredit false k (10 * k) = true ∧ delegateHasCredit false k (10 * k + 1) = false := by
  constructor <;> simp [delegateHasCredit] <;> (try omega)

/-- The 10 % test can pass in a division and fail in its territorial command (or vice versa), so the choice of unit
under art. 18 n.º 3 d)/f) matters. -/
theorem unit_choice_matters :
    delegateHasCredit false 30 300 = true ∧ delegateHasCredit false 30 1000 = false := by decide

/-- Source: Lei 14/2002 [corpo] art. 19 n.º 1, 2 (vigor 2019-10-16). Communication of the delegates by 15 January, or
within 15 days after a new election of delegates. -/
def delegateCommOnTime (year : Nat) (newElection : Option Date) (comm : Date) : Bool :=
  match newElection with
  | none => decide (comm ≤ jan15 year)
  | some e => withinDays 15 e comm

/-- Source: Lei 14/2002 [corpo] art. 19 n.º 3 (vigor 2019-10-16). Use of the credit is notified two working days in
advance, with the union board's declaration attesting the union nature of the activity. -/
def delegateUseNoticeOk (hol : Date → Bool) (boardDeclaration : Bool) (comm start : Date) : Bool :=
  boardDeclaration && noticeOnTime hol 2 comm start

/-! ## Art. 21, 22, 23 — union elections -/

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 1 a) (vigor 2019-10-16). Polling-board members: at most three, at most one
day each (`index` is the member's 1-based rank). -/
def boardMemberDispensationOk (index days : Nat) : Bool := decide (1 ≤ index ∧ index ≤ 3 ∧ days ≤ 1)

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 1 c) (vigor 2019-10-16). Members of competing lists: at most five days for
pre-election activities. -/
def candidateDispensationOk (days : Nat) : Bool := decide (days ≤ 5)

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 1 b), d) (vigor 2019-10-16). Voters: only the time strictly necessary to
vote; scrutineers: one per list per polling station, during voting and counting. -/
def otherDispensationOk (isVoter strictlyNecessary : Bool) (scrutineersOfListAtStation : Nat) : Bool :=
  (!isVoter || strictlyNecessary) && decide (scrutineersOfListAtStation ≤ 1)

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 2 (vigor 2019-10-16). Election dispensations are not charged to any other
credit and count as effective service: (charged to credit, counts as service). -/
def dispensationEffects : Bool × Bool := (false, true)

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 4, 5, 6 (vigor 2019-10-16). An impediment needs grave prejudice to the public
interest and an order of the national director; it is suspended while the hierarchical appeal is pending. -/
def impedimentInForce (gravePrejudice nationalDirectorOrder appealPending : Bool) : Bool :=
  gravePrejudice && nationalDirectorOrder && !appealPending

/-- Source: Lei 14/2002 [corpo] art. 21 n.º 5 (vigor 2019-10-16). The necessary hierarchical appeal to the minister is
lodged within five days of notification. -/
def impedimentAppealOnTime (notification lodged : Date) : Bool := withinDays 5 notification lodged

/-- Source: Lei 14/2002 [corpo] art. 22 n.º 1, 2 (vigor 1900-01-01). Polling stations on PSP premises: the request (with
act, places, board members and opening period) reaches the national director at least 20 days before the vote; it is
granted by express order or tacitly if no order is issued within 10 days. -/
def pollingStationAuthorized (contentsComplete : Bool) (request vote : Date) (order : Option (Date × Bool)) : Bool :=
  contentsComplete && decide (request.toDays + 20 ≤ vote.toDays) &&
    (match order with
     | some (d, grant) => if withinDays 10 request d then grant else true
     | none => true)

/-- A refusal issued after the 10th day is ineffective: a complete, timely request stays tacitly authorized. -/
theorem late_refusal_ineffective (request vote d : Date) (h : request.toDays + 20 ≤ vote.toDays)
    (hd : request.toDays + 10 < d.toDays) :
    pollingStationAuthorized true request vote (some (d, false)) = true := by
  have : ¬ d.toDays ≤ request.toDays + 10 := by omega
  simp [pollingStationAuthorized, withinDays, h, this]

/-- Source: Lei 14/2002 [corpo] art. 23 n.º 1, 2 (vigor 1900-01-01). Use of the polling premises between 8:00 and 22:00
(minutes from midnight), without harming the normal operation of the services. -/
def pollingHoursOk (startMin endMin : Nat) (harmsServices : Bool) : Bool :=
  decide (8 * 60 ≤ startMin ∧ startMin ≤ endMin ∧ endMin ≤ 22 * 60) && !harmsServices

/-! ## Art. 27 — union meetings -/

/-- Source: Lei 14/2002 [corpo] art. 27 n.º 3, 4 (vigor 2019-10-16). A meeting on PSP premises is notified to the head
of service at least four working days in advance, announcing the number of directors who will attend. -/
def meetingNoticeOk (hol : Date → Bool) (announcesDirectors : Bool) (comm meeting : Date) : Bool :=
  announcesDirectors && noticeOnTime hol 4 comm meeting

/-- Source: Lei 14/2002 [corpo] art. 27 n.º 5 (vigor 2019-10-16). An officer's participation within service hours may
not exceed 15 hours a year (in minutes, cumulative including the new meeting) and must be communicated. -/
def meetingParticipationOk (communicated : Bool) (minutesUsedThisYear meetingMinutes : Nat) : Bool :=
  communicated && decide (minutesUsedThisYear + meetingMinutes ≤ 15 * 60)

/-! ## Art. 30 — special leave -/

/-- Source: Lei 14/2002 [corpo] art. 30 n.º 1, 2 (vigor 2019-10-16). Unpaid leave to serve in the union may be granted
(discretionary) on the union's request with the officer's express agreement, to officers with more than six years of
effective service. -/
def specialLeaveEligible (unionRequest officerAgreement : Bool) (serviceStart request : Date) : Bool :=
  unionRequest && officerAgreement && decide (addYears serviceStart 6 < request)

/-- Source: Lei 14/2002 [corpo] art. 30 n.º 3 (vigor 2019-10-16). Leave granted for one year, tacitly renewed: end of
the current period after `renewals` renewals. -/
def specialLeaveEnd (grant : Date) (renewals : Nat) : Date := addYears grant (renewals + 1)

/-- Exactly six years of service is not "mais de seis anos". -/
theorem six_years_not_enough (s : Date) : specialLeaveEligible true true s (addYears s 6) = false := by
  unfold specialLeaveEligible
  simp only [Bool.true_and, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-! ## Art. 31 — legitimacy for collective bargaining -/

/-- An association: members, total officers in active service, and optionally (career members, career total). -/
structure Assoc where
  members : Nat
  totalOfficers : Nat
  career : Option (Nat × Nat) := none

/-- Source: Lei 14/2002 [corpo] art. 31 n.º 2 a) b) (vigor 2019-10-16). At least 5 % of all officers, or, for a
career association, at least 20 % of that career's officers (from the PSP annual social balance). -/
def assocLegit (a : Assoc) : Bool :=
  decide (5 * a.totalOfficers ≤ 100 * a.members) ||
    (match a.career with | some (m, t) => decide (20 * t ≤ 100 * m) | none => false)

/-- Source: Lei 14/2002 [corpo] art. 31 n.º 1, 2 c) (vigor 2019-10-16). A registered federation representing police
interests is legitimate when each of its (at least one) member associations is individually legitimate. -/
def federationLegit (registered representsPolice : Bool) (assocs : List Assoc) : Bool :=
  registered && representsPolice && !assocs.isEmpty && assocs.all assocLegit

/-- Source: Lei 14/2002 [corpo] art. 31 n.º 1, 2 (vigor 2019-10-16). Legitimacy of a registered association. -/
def associationLegit (registered representsPolice : Bool) (a : Assoc) : Bool :=
  registered && representsPolice && assocLegit a

/-- A career association can be legitimate with 1 % of all officers (20 % of a career of 1 000 in a force of 20 000). -/
theorem career_route_lower :
    assocLegit ⟨200, 20000, some (200, 1000)⟩ = true ∧ assocLegit ⟨200, 20000, none⟩ = false := by decide

/-- Representativeness is not aggregated: two 3 % associations (6 % together) do not make a legitimate federation. -/
theorem federation_does_not_aggregate :
    federationLegit true true [⟨600, 20000, none⟩, ⟨600, 20000, none⟩] = false ∧
      assocLegit ⟨1200, 20000, none⟩ = true := by decide

/-! ## Art. 34, 36, 37 — negotiation -/

/-- Source: Lei 14/2002 [corpo] art. 34 n.º 5 (vigor 2019-10-16). Days the Government has after a sectoral agreement:
to submit the authorization request to the Assembleia when the matter needs legislative authorization (45), otherwise
to adopt the measures (180, unless another period is agreed). -/
def agreementDeadlineDays (needsLegislativeAuthorization : Bool) (agreedPeriod : Option Nat) : Nat :=
  if needsLegislativeAuthorization then 45 else agreedPeriod.getD 180

/-- Source: Lei 14/2002 [corpo] art. 36 (vigor 2019-10-16). Negotiation meetings are convened at least five working
days ahead unless the parties agree otherwise. -/
def convocationOk (hol : Date → Bool) (partiesAgree : Bool) (comm meeting : Date) : Bool :=
  partiesAgree || noticeOnTime hol 5 comm meeting

/-- Source: Lei 14/2002 [corpo] art. 37 n.º 2, 3 (vigor 2019-10-16). Supplementary negotiation, on working-day
indices from the closure: requested at the last meeting (index 0) or in writing within five working days; it is then
mandatory and lasts at most 15 working days. Returns the latest working-day index at which it may end. -/
def supplementaryEnd (requestedAtLastMeeting : Bool) (writtenRequestDay : Nat) : Option Nat :=
  if requestedAtLastMeeting then some 15
  else if writtenRequestDay ≤ 5 then some (writtenRequestDay + 15) else none

/-- Source: Lei 14/2002 [corpo] art. 37 n.º 4 (vigor 2019-10-16). The Government side is presided by the Minister of
Internal Administration. -/
def supplementaryCompositionOk (presidedByInternalAdministrationMinister : Bool) : Bool :=
  presidedByInternalAdministrationMinister

/-- A supplementary negotiation ends at the latest 20 working days after the closure of the negotiation. -/
theorem supplementary_bound (b : Bool) (d e : Nat) (h : supplementaryEnd b d = some e) : e ≤ 20 := by
  unfold supplementaryEnd at h
  split at h
  · cases h; omega
  · split at h
    · cases h; omega
    · cases h

/-! ## Art. 38 — participation -/

/-- Source: Lei 14/2002 [corpo] art. 38 n.º 1 a)–j) (vigor 2019-10-16). Matters of union participation. -/
inductive ParticipationMatter
  | safetyHealth | socialSecurityManagement | retirementRegime | trainingPolicy | economicPlans
  | serviceQuality | managementAudits | legislativeAuthorizationRequests | workAccidents | opinionOnPspLegislation
  deriving DecidableEq, Repr

/-- Source: Lei 14/2002 [corpo] art. 38 n.º 4 (vigor 2019-10-16). Participation in retirement changes and in
non-negotiated PSP legislation is a consultation, needing a written document when the Government initiates it. -/
def consultationOk (m : ParticipationMatter) (governmentInitiative writtenDocument : Bool) : Bool :=
  match m with
  | .retirementRegime | .opinionOnPspLegislation => !governmentInitiative || writtenDocument
  | _ => true

/-- Source: Lei 14/2002 [corpo] art. 38 n.º 5, 6 (vigor 2019-10-16). Day number from which the 20-day period runs: the
receipt of the draft, or the working day after receipt of information requested under art. 32 n.º 3. -/
def consultationStart (hol : Date → Bool) (draftReceived : Date) (infoReceived : Option Date) : Nat :=
  match infoReceived with
  | none => draftReceived.toDays
  | some i => nextWorkingDayNum hol i

/-- Source: Lei 14/2002 [corpo] art. 38 n.º 5, 6 (vigor 2019-10-16). The written-appraisal period is at least 20 days,
unless expressly agreed otherwise. -/
def appraisalPeriodOk (hol : Date → Bool) (expressAgreement : Bool) (draftReceived : Date)
    (infoReceived : Option Date) (periodEnd : Date) : Bool :=
  expressAgreement || decide (consultationStart hol draftReceived infoReceived + 20 ≤ periodEnd.toDays)

/-- With requested information, the period ends more than 20 days after that information was received. -/
theorem appraisal_after_info (hol : Date → Bool) (d i e : Date)
    (h : appraisalPeriodOk hol false d (some i) e = true) : i.toDays + 20 < e.toDays := by
  simp only [appraisalPeriodOk, consultationStart, nextWorkingDayNum, Bool.false_or, decide_eq_true_eq] at h
  have := firstWorkingAfter_ge hol i.toDays 60 1
  omega

end Law.Acts.Lei_14_2002.P007
