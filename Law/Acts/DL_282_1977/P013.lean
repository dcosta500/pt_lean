import Law.Common

/-!
# Decreto-Lei n.º 282/77 (Estatuto da Ordem dos Médicos, anexo) — batch 013

Articles formalized (context `anexo`): 11, 13 (al. i) and j)), 15 (al. m)), 18, 20 (n.º 1, 2), 21, 26, 27, 28, 29, 30,
36, 37, 38, 39, 40, 43, 48, 49, 54, 59, 60, 62, 74. Nothing triaged.

## Modelling choices and readings
* Time is a day ordinal (`Nat`, e.g. `Date.toDays`); "N dias" periods are `start + N`, the last day counting.
  Art. 11 c) "um mês" uses `addMonths` on calendar dates (same day next month, clipped to the month's end).
  Mandates (art. 18, three years) are counted in whole years.
* Votes: `yes`, `no`; abstentions/blank are the rest of the voters. "Maioria simples" = `yes > no`.
  Art. 30 n.º 1 "maioria simples dos médicos presentes" is read as `yes > no` among the votes cast; the alternative
  reading (`2 * yes > present`) is encoded too (`art30_readings_differ`).
* Art. 43 "maioria simples de votos de todos os seus membros com direito a voto" is read as more than half of all
  voting members (absent members count against), `art43_absent_count_against`.
* Thresholds "superior a X %" are strict: `100 * voters > X * inscribed`.
* Art. 20 n.º 2 has an unclosed parenthesis: «mínimo de cinquenta médicos (ou 10% dos inscritos…». Read as two
  alternative ways of qualifying (either suffices). Art. 27 «duzentos ou a um terço» is read the same way.
* Art. 59 n.º 2 «metade e mais um»: read literally as `present ≥ n/2 + 1` over the rationals (`2*p ≥ n+2`); the
  usual "absolute majority" reading (`2*p > n`) differs exactly for odd `n` (`art59_half_plus_one_readings_differ`).
* Art. 15 m): the proviso «desde que não exerçam a profissão» is read as applying to both cases (incapacity and
  retirement).
* Art. 74 n.º 2: suspension length in months, `≤ 60`; the statute sets no minimum.
* Discretion (urgency "comprovada", "motivo" of a request, whether a meeting is "expressamente convocada") are Bool inputs.

## Notes (not findings)
* Art. 38 requires the regional convocation to state «a hora e local … bem como a ordem dos trabalhos» but, unlike
  art. 28 (district), not the day (`art38_day_not_required`). A drafting slip: the day is implied by the
  ten-day notice rule; left as a note.
* Art. 54 «no fim do termo normal do mandato do substituto» literally refers to the substitute's mandate; read as
  the mandate of the president replaced (same as art. 21 n.º 3 «órgãos substituídos»).
* Art. 54 imposes a new election within 90 days even if the term ends sooner; the person elected then serves until
  the end of the original term, which may already have passed or be reached on election day
  (`art54_late_impediment_empty_term`). A dead consequence, harmless, noted only.
* Art. 29/30 (district) and 39/40 (regional): a second call meets "with any number", but a district resolution is
  valid only if more than 10 % of inscribed doctors voted (`art30_second_call_small_invalid`); a regional ordinary
  meeting has no such floor (only extraordinary ones, art. 40 n.º 2) (`art40_ordinary_no_turnout_floor`).
* Art. 59 n.º 2 / art. 60 n.º 3: the one-hour second call of the plenary is never deliberative unless the quorum
  appears (`art59_second_call_adds_no_power`).

## Findings
None.

## Left out
Art. 13 al. a)–h) (general duties, open-textured); art. 15 al. a)–l) (rights without a decidable condition);
art. 20 n.º 3, 4 (electoral commission, programmes: organisational); art. 61 composition is not encoded.
-/

namespace Law.Acts.DL_282_1977.P013

open Law

/-! ## Helpers -/

/-- Last day of a period of `n` days counted from `start` (the last day counts). -/
def deadline (start n : Nat) : Nat := start + n

/-- An act done on day `act` is in time for a period of `n` days from `start`. -/
def inTime (start n act : Nat) : Bool := decide (act ≤ deadline start n)

/-- Same day one month later, clipped to the last day of that month. -/
def addMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, min t.d 31⟩
  else ⟨t.y, t.m + 1, min t.d (Date.daysInMonth t.y (t.m + 1))⟩

/-- Simple majority of votes cast: more yes than no. -/
def simpleMajority (yes no : Nat) : Bool := decide (yes > no)

/-- Turnout strictly above `pct` % of `inscribed`. -/
def turnoutAbove (pct voters inscribed : Nat) : Bool := decide (100 * voters > pct * inscribed)

/-! ## Art. 11 — annulment of registration -/

/-- Source: DL 282/1977 [anexo] art. 11 c) (vigor 1900-01-01). Non-payment ground: at least six months of
quotas unpaid, a warning received, and no payment within one month after its receipt (as of `today`). -/
def art11cNonPayment (monthsUnpaid : Nat) (warningReceived : Option Date) (paid : Option Date) (today : Date) : Bool :=
  match warningReceived with
  | none => false
  | some r =>
    decide (6 ≤ monthsUnpaid) &&
    decide (addMonth r < today) &&
    (match paid with
     | none => true
     | some p => decide (addMonth r < p))

/-- Source: DL 282/1977 [anexo] art. 11 (vigor 1900-01-01). Registration is annulled: a) expulsion;
b) on request after voluntarily ceasing practice; c) non-payment as in `art11cNonPayment`. -/
def art11Annul (expelled requested ceasedVoluntarily nonPayment : Bool) : Bool :=
  expelled || (requested && ceasedVoluntarily) || nonPayment

/-- A request alone, without having voluntarily ceased practice, never annuls (art. 11 b)). -/
theorem art11_request_needs_cessation (np : Bool) :
    art11Annul false true false np = np := by cases np <;> rfl

/-- Without a received warning, unpaid quotas never annul, however long. -/
theorem art11c_needs_warning (m : Nat) (p : Option Date) (t : Date) :
    art11cNonPayment m none p t = false := rfl

/-- Paying within the month after receipt saves the registration. -/
theorem art11c_payment_in_month_saves (m : Nat) (r p t : Date) (h : ¬ addMonth r < p) :
    art11cNonPayment m (some r) (some p) t = false := by
  simp [art11cNonPayment, h]

/-! ## Art. 13 i), j) — duties to communicate and pay -/

/-- Events that must be communicated under art. 13 i). -/
inductive Art13Event
  | residenceChange | retirement | prolongedIllness | militaryService
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 13 i) (vigor 1900-01-01). A change of residence, retirement or impediment
by prolonged illness or military service is communicated to the Order within thirty days of the event. -/
def art13iComplies (_ev : Art13Event) (eventDay commDay : Option Nat) : Bool :=
  match eventDay, commDay with
  | some e, some c => inTime e 30 c
  | some _, none => false
  | none, _ => true

/-- Source: DL 282/1977 [anexo] art. 13 j) (vigor 1900-01-01). Duty to pay quotas and other regulatory debts:
complied with when nothing is outstanding. -/
def art13jComplies (outstandingCents : Cents) : Bool := decide (outstandingCents ≤ 0)

/-! ## Art. 15 m) — quota exemption -/

/-- Source: DL 282/1977 [anexo] art. 15 m) (vigor 1900-01-01). Exempt from quotas during total incapacity for
work exceeding sixty days, or after retirement, provided the doctor does not practise. -/
def art15mExempt (totalIncapacityDays : Nat) (retired practising : Bool) : Bool :=
  !practising && (decide (totalIncapacityDays > 60) || retired)

/-- Exactly sixty days of incapacity give no exemption; sixty-one do. -/
theorem art15m_cliff : art15mExempt 60 false false = false ∧ art15mExempt 61 false false = true := by decide

/-- A practising doctor is never exempt (reading: proviso covers both cases). -/
theorem art15m_practising_never (d : Nat) (r : Bool) : art15mExempt d r true = false := rfl

/-! ## Art. 18 — mandates -/

/-- Source: DL 282/1977 [anexo] art. 18 (vigor 1900-01-01). Mandate of elected organs: three years. -/
def mandateYears : Nat := 3

/-- Source: DL 282/1977 [anexo] art. 18 (vigor 1900-01-01). Re-election, in whole or in part, is allowed with no
limit: any sequence of consecutive mandates is admissible. -/
def art18ReelectionOk (_consecutiveMandates : Nat) : Bool := true

/-- Art. 18 sets no term limit: tenure grows without bound. -/
theorem art18_tenure_unbounded (k : Nat) : ∃ n, art18ReelectionOk n = true ∧ n * mandateYears ≥ k :=
  ⟨k, rfl, by unfold mandateYears; omega⟩

/-! ## Art. 20 — lists -/

/-- Source: DL 282/1977 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Election by lists unless an express provision
says otherwise. -/
def art20ByLists (expressException : Bool) : Bool := !expressException

/-- Source: DL 282/1977 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A list is validly proposed by at least fifty
doctors or by 10 % of those inscribed in the area with full statutory rights (reading: either suffices). -/
def art20ListOk (proposers inscribedFull : Nat) : Bool :=
  decide (50 ≤ proposers) || decide (10 * proposers ≥ inscribedFull)

/-- Under the "either suffices" reading, fifty proposers always suffice, and in an area with at most 490
fully-entitled doctors the 10 % route asks for fewer than fifty. -/
theorem art20_small_area (n : Nat) (h : n ≤ 490) :
    art20ListOk ((n + 9) / 10) n = true ∧ (n + 9) / 10 < 50 := by
  refine ⟨?_, by omega⟩
  simp only [art20ListOk, Bool.or_eq_true, decide_eq_true_eq]
  right; omega

/-! ## Art. 21 — dismissal of organs -/

/-- Source: DL 282/1977 [anexo] art. 21 n.º 1 (vigor 1900-01-01). An assembly may end the mandate of an organ
when expressly convened to appraise it, the dismissal is approved, and voters exceed 20 % of inscribed doctors. -/
def art21DismissalValid (expresslyConvened approved : Bool) (voters inscribed : Nat) : Bool :=
  expresslyConvened && approved && turnoutAbove 20 voters inscribed

/-- Source: DL 282/1977 [anexo] art. 21 n.º 2 (vigor 1900-01-01). After dismissing all or most members, a
provisional commission is elected and elections are held within ninety days. -/
def art21ElectionInTime (dismissalDay electionDay : Nat) : Bool := inTime dismissalDay 90 electionDay

/-- Source: DL 282/1977 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A provisional commission is required when the
assembly dismisses the whole or the majority of the members of an organ. -/
def art21CommissionRequired (dismissed members : Nat) : Bool := decide (2 * dismissed > members)

/-- Source: DL 282/1977 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Organs elected after a dismissal end their
mandate at the normal end of the replaced organs' mandate (years). -/
def art21ReplacementEnd (replacedStartYear : Nat) : Nat := replacedStartYear + mandateYears

/-- A dismissal that meets art. 21's 20 % turnout also meets art. 30's 10 % validity floor. -/
theorem art21_turnout_implies_art30 (v n : Nat) (h : turnoutAbove 20 v n = true) :
    turnoutAbove 10 v n = true := by
  simp only [turnoutAbove, decide_eq_true_eq] at *; omega

/-! ## Art. 26, 36 — ordinary meetings -/

/-- Source: DL 282/1977 [anexo] art. 26 (vigor 1900-01-01). District assembly: elective ordinary meeting every
three years (mesa, district council, consultative members of the regional council) and at least one meeting per
year on the district council's activity. Checks one year: is it an election year, how many activity meetings. -/
def art26YearOk (yearsSinceLastElection activityMeetings : Nat) (electedThisYear : Bool) : Bool :=
  decide (1 ≤ activityMeetings) && (decide (yearsSinceLastElection < 3) || electedThisYear)

/-- Source: DL 282/1977 [anexo] art. 36 (vigor 1900-01-01). Regional assembly: elective ordinary meeting every
three years (mesa, executive members of the regional council, regional disciplinary and fiscal councils) and at least
one meeting per year on the regional council's activity. -/
def art36YearOk (yearsSinceLastElection activityMeetings : Nat) (electedThisYear : Bool) : Bool :=
  decide (1 ≤ activityMeetings) && (decide (yearsSinceLastElection < 3) || electedThisYear)

/-- The three-year electoral cycle of art. 26 / 36 matches art. 18's mandate: when a mandate has run out, a
compliant year must hold the election. -/
theorem art26_cycle_matches_mandate (m : Nat) (h : mandateYears ≤ m) :
    art26YearOk m 1 false = false := by
  unfold mandateYears at h
  simp [art26YearOk]; omega

/-! ## Art. 27, 37 — extraordinary meetings -/

/-- Source: DL 282/1977 [anexo] art. 27 (vigor 1900-01-01). District assembly meets extraordinarily on the
president of the mesa's initiative, on request of the regional or district council, or of 200 doctors or one third of
those inscribed in the district (reading: either number suffices). -/
def art27Triggered (presidentInitiative councilRequest : Bool) (requesters inscribed : Nat) : Bool :=
  presidentInitiative || councilRequest || decide (200 ≤ requesters) || decide (3 * requesters ≥ inscribed)

/-- In a district with at most 597 inscribed, a third is fewer than 200 requesters. -/
theorem art27_small_district (n : Nat) (h : n ≤ 597) :
    art27Triggered false false ((n + 2) / 3) n = true ∧ (n + 2) / 3 < 200 := by
  refine ⟨?_, by omega⟩
  simp only [art27Triggered, Bool.or_eq_true, decide_eq_true_eq, Bool.false_eq_true, false_or]
  right; omega

/-- Source: DL 282/1977 [anexo] art. 37 n.º 1, 3 (vigor 1900-01-01). Regional assembly meets extraordinarily when
the president of the mesa deems it necessary, on request of the regional council, or on a written, reasoned request
with a proposed agenda by at least 200 doctors inscribed in the region. -/
def art37Triggered (presidentDecides councilRequest : Bool) (requesters : Nat)
    (written reasoned withAgenda : Bool) : Bool :=
  presidentDecides || ((councilRequest || decide (200 ≤ requesters)) && written && reasoned && withAgenda)

/-- Source: DL 282/1977 [anexo] art. 37 n.º 2 (vigor 1900-01-01). The president convenes within thirty days of
receiving the request. -/
def art37ConvenedInTime (receiptDay convocationDay : Nat) : Bool := inTime receiptDay 30 convocationDay

/-- Source: DL 282/1977 [anexo] art. 37 n.º 4 (vigor 1900-01-01). A requested meeting takes place only if at
least two thirds of the requesters are present (checked by roll call). -/
def art37RequestedMeetingHeld (requesters requestersPresent : Nat) : Bool :=
  decide (3 * requestersPresent ≥ 2 * requesters)

/-- A request by exactly 200 doctors needs at least 134 of them present. -/
theorem art37_200_needs_134 :
    art37RequestedMeetingHeld 200 133 = false ∧ art37RequestedMeetingHeld 200 134 = true := by decide

/-! ## Art. 28, 38 — convocation -/

/-- Contents of a convocation notice. -/
structure Notice where
  day : Bool
  hour : Bool
  place : Bool
  agenda : Bool
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 28 (vigor 1900-01-01). District assembly convened by the president of the
mesa (or substitute) at least ten days before the meeting, stating day, hour, place and agenda. -/
def art28Ok (byPresidentOrSubstitute : Bool) (noticeDay meetingDay : Nat) (n : Notice) : Bool :=
  byPresidentOrSubstitute && decide (noticeDay + 10 ≤ meetingDay) && n.day && n.hour && n.place && n.agenda

/-- Source: DL 282/1977 [anexo] art. 38 (vigor 1900-01-01). Regional assembly convened by the president of the
mesa (or vice-president), notice to members and published in a regional daily newspaper at least ten days before,
stating hour, place and agenda. -/
def art38Ok (byPresidentOrVice publishedInDaily : Bool) (noticeDay meetingDay : Nat) (n : Notice) : Bool :=
  byPresidentOrVice && publishedInDaily && decide (noticeDay + 10 ≤ meetingDay) && n.hour && n.place && n.agenda

/-- Art. 38 does not list the day among the notice's contents; art. 28 does. -/
theorem art38_day_not_required :
    art38Ok true true 0 10 ⟨false, true, true, true⟩ = true ∧
    art28Ok true 0 10 ⟨false, true, true, true⟩ = false := by decide

/-! ## Art. 29, 30 — district assembly quorum and votes -/

/-- Source: DL 282/1977 [anexo] art. 29 (vigor 1900-01-01). The district assembly is constituted with a majority
of inscribed doctors present; one hour after the time in the convocation, with any number. -/
def art29Constituted (present inscribed minutesAfter : Nat) : Bool :=
  decide (2 * present > inscribed) || decide (60 ≤ minutesAfter)

/-- Source: DL 282/1977 [anexo] art. 30 (vigor 1900-01-01). A resolution passes by simple majority, is valid only
if voters exceed 10 % of inscribed doctors, and only on agenda items. -/
def art30Valid (yes no voters inscribed : Nat) (onAgenda : Bool) : Bool :=
  simpleMajority yes no && turnoutAbove 10 voters inscribed && onAgenda

/-- Alternative reading of art. 30 n.º 1: more than half of the doctors present vote yes. -/
def art30ValidPresent (yes present voters inscribed : Nat) (onAgenda : Bool) : Bool :=
  decide (2 * yes > present) && turnoutAbove 10 voters inscribed && onAgenda

/-- The two readings differ when abstentions are many. -/
theorem art30_readings_differ :
    art30Valid 30 20 100 500 true = true ∧ art30ValidPresent 30 100 100 500 true = false := by decide

/-- A second-call meeting with at most 10 % of inscribed doctors present is constituted but can never pass a
valid resolution. -/
theorem art30_second_call_small_invalid (y n v present ins : Nat) (b : Bool)
    (hv : v ≤ present) (hp : 10 * present ≤ ins) :
    art29Constituted present ins 60 = true ∧ art30Valid y n v ins b = false := by
  refine ⟨by simp [art29Constituted], ?_⟩
  simp only [art30Valid, turnoutAbove]
  have : ¬ (100 * v > 10 * ins) := by omega
  simp [this]

/-! ## Art. 39, 40 — regional assembly quorum and votes -/

/-- Source: DL 282/1977 [anexo] art. 39 (vigor 1900-01-01). Regional assembly starts at the scheduled hour with a
majority of members (first call) and one hour later with any number (second call). -/
def art39Starts (present members minutesAfter : Nat) : Bool :=
  decide (2 * present > members) || decide (60 ≤ minutesAfter)

/-- Outcome of a vote in the regional assembly. -/
inductive Outcome
  | approved | rejected | postponed
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Simple majority unless the convocation sets
another rule; a tie leads to a new vote, and a second tie postpones to a new meeting. `special` is the rule set in
the convocation, if any. -/
def art40Outcome (special : Option (Nat → Nat → Bool)) (y1 n1 y2 n2 : Nat) : Outcome :=
  match special with
  | some rule => if rule y1 n1 then .approved else .rejected
  | none =>
    if y1 > n1 then .approved else if n1 > y1 then .rejected
    else if y2 > n2 then .approved else if n2 > y2 then .rejected
    else .postponed

/-- Source: DL 282/1977 [anexo] art. 40 n.º 2, 3 (vigor 1900-01-01). A deliberation binds only if on the agenda
and, in an extraordinary meeting, if voters exceed 10 % of inscribed doctors. -/
def art40Binding (outcome : Outcome) (extraordinary onAgenda : Bool) (voters inscribed : Nat) : Bool :=
  decide (outcome = .approved) && onAgenda && (!extraordinary || turnoutAbove 10 voters inscribed)

/-- Two ties in a row always postpone (no casting vote). -/
theorem art40_double_tie (a b : Nat) : art40Outcome none a a b b = .postponed := by
  simp [art40Outcome]

/-- An ordinary regional meeting has no turnout floor: one vote at a second-call meeting can bind. -/
theorem art40_ordinary_no_turnout_floor (ins : Nat) :
    art39Starts 1 ins 60 = true ∧ art40Binding (art40Outcome none 1 0 0 0) false true 1 ins = true := by
  simp [art39Starts, art40Binding, art40Outcome]

/-! ## Art. 43 — regional council -/

/-- Source: DL 282/1977 [anexo] art. 43 (vigor 1900-01-01). The regional council meets in principle weekly;
deliberations need a majority of all members with voting rights; minutes of each meeting are drawn up. -/
def art43Passes (yes votingMembers : Nat) (minutesDrawn : Bool) : Bool :=
  decide (2 * yes > votingMembers) && minutesDrawn

/-- Absent members count against: 3 of 7 yes with 4 present (3 yes, 1 no) does not pass. -/
theorem art43_absent_count_against :
    art43Passes 3 7 true = false ∧ simpleMajority 3 1 = true := by decide

/-! ## Art. 48, 49, 54 — president of the Order -/

/-- Source: DL 282/1977 [anexo] art. 48 (vigor 1900-01-01). Eligible for president: full statutory rights and at
least ten years of professional practice (elected by secret, direct, universal vote). -/
def art48Eligible (fullRights : Bool) (yearsPractice : Nat) : Bool := fullRights && decide (10 ≤ yearsPractice)

/-- Source: DL 282/1977 [anexo] art. 49 (vigor 1900-01-01). A candidacy is admissible when subscribed by at least
500 doctors with full rights, filed with the president of the CNE (or legal substitute) with a CV and an individual
acceptance, no later than thirty days before the election day. -/
def art49CandidacyOk (subscribersFull : Nat) (cv acceptance toCNE : Bool) (filingDay electionDay : Nat) : Bool :=
  decide (500 ≤ subscribersFull) && cv && acceptance && toCNE && decide (filingDay + 30 ≤ electionDay)

/-- Source: DL 282/1977 [anexo] art. 54 (vigor 1900-01-01). Permanent impediment of the president: new election
within the following ninety days. -/
def art54ElectionInTime (impedimentDay electionDay : Nat) : Bool :=
  decide (impedimentDay < electionDay) && inTime impedimentDay 90 electionDay

/-- Source: DL 282/1977 [anexo] art. 54 (vigor 1900-01-01). The president so elected leaves office at the normal
end of the replaced mandate (day ordinal `termEnd`); days actually served. -/
def art54DaysServed (electionDay termEnd : Nat) : Nat := termEnd - electionDay

/-- If the impediment falls within the last ninety days of the term, an election held in time may produce a
president with no days left to serve. -/
theorem art54_late_impediment_empty_term (imp termEnd : Nat) (h : termEnd < imp + 90) (h2 : imp < termEnd) :
    art54ElectionInTime imp termEnd = true ∧ art54DaysServed termEnd termEnd = 0 := by
  simp [art54ElectionInTime, art54DaysServed, inTime, deadline]; omega

/-! ## Art. 59, 60 — plenary of the regional councils -/

/-- Source: DL 282/1977 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Convened by the president of the Order (or
legal substitute) at least twenty days before, or ten in proven urgency, by registered letter and public notice in a
daily newspaper of each region, stating the agenda. -/
def art59ConvocationOk (byPresident urgencyProven registeredLetter dailyNotice withAgenda : Bool)
    (noticeDay meetingDay : Nat) : Bool :=
  byPresident && registeredLetter && dailyNotice && withAgenda &&
    decide (noticeDay + (if urgencyProven then 10 else 20) ≤ meetingDay)

/-- Source: DL 282/1977 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Quorum «metade e mais um» (literal reading:
at least n/2 + 1). -/
def art59Quorum (present members : Nat) : Bool := decide (2 * present ≥ members + 2)

/-- Alternative reading of «metade e mais um»: absolute majority. -/
def art59QuorumAbs (present members : Nat) : Bool := decide (2 * present > members)

/-- Source: DL 282/1977 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Without quorum at the scheduled hour, the plenary
meets one hour later with any number, but is deliberative only if the quorum is then present. -/
def art59Deliberative (presentAtHour presentLater members : Nat) : Bool :=
  art59Quorum presentAtHour members || art59Quorum presentLater members

/-- Source: DL 282/1977 [anexo] art. 60 (vigor 1900-01-01). A plenary decision is valid if approved by secret
ballot by simple majority of members present and on the agenda, and binding only with the art. 59 n.º 2 quorum. -/
def art60Binding (yes present members : Nat) (secret onAgenda : Bool) : Bool :=
  secret && decide (2 * yes > present) && onAgenda && art59Quorum present members

/-- The two readings of «metade e mais um» differ exactly for odd membership. -/
theorem art59_half_plus_one_readings_differ (n : Nat) :
    (art59Quorum ((n + 1) / 2) n ≠ art59QuorumAbs ((n + 1) / 2) n) ↔ n % 2 = 1 := by
  simp only [art59Quorum, art59QuorumAbs, ne_eq, decide_eq_decide]
  omega

/-- The second call adds no deliberative power: the plenary deliberates only with the quorum at some point. -/
theorem art59_second_call_adds_no_power (a b n : Nat) (ha : art59Quorum a n = false)
    (hb : art59Quorum b n = false) : art59Deliberative a b n = false := by
  simp [art59Deliberative, ha, hb]

/-- Urgency halves the minimum notice. -/
theorem art59_urgency_window (d : Nat) :
    art59ConvocationOk true true true true true 0 d = decide (10 ≤ d) ∧
    art59ConvocationOk true false true true true 0 d = decide (20 ≤ d) := by
  simp [art59ConvocationOk]

/-! ## Art. 62 — National Executive Council -/

/-- Status of a CNE decision. -/
inductive Art62Status
  | rejected | inForce | suspendedOnAppeal
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 62 (vigor 1900-01-01). Decisions by majority; the minority may appeal to the
plenary of the regional councils with suspensive effect. -/
def art62Status (yes no : Nat) (minorityAppealed : Bool) : Art62Status :=
  if yes > no then (if minorityAppealed then .suspendedOnAppeal else .inForce) else .rejected

/-- An appeal by the minority always suspends an approved decision. -/
theorem art62_appeal_suspends (y n : Nat) (h : y > n) : art62Status y n true = .suspendedOnAppeal := by
  simp [art62Status, h]

/-! ## Art. 74 — disciplinary sanctions -/

/-- Disciplinary sanctions; suspension carries its length in months. -/
inductive Sanction
  | advertencia | censura | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 74 (vigor 1900-01-01). Sanctions: warning, censure, suspension, expulsion;
suspension may not exceed five years (60 months). -/
def Sanction.valid : Sanction → Bool
  | .suspensao m => decide (m ≤ 60)
  | _ => true

/-- Source: DL 282/1977 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Gravity order of the sanctions. -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .suspensao _ => 2 | .expulsao => 3

/-- Only expulsion annuls registration (art. 11 a)); a valid suspension, however long, never does by itself. -/
theorem art74_only_expulsion_annuls (s : Sanction) :
    art11Annul (decide (s = .expulsao)) false false false = true ↔ s = .expulsao := by
  cases s <;> simp [art11Annul]

/-- Suspension is capped at five years. -/
theorem art74_suspension_cap (m : Nat) : (Sanction.suspensao m).valid = true ↔ m ≤ 60 := by
  simp [Sanction.valid]

end Law.Acts.DL_282_1977.P013
