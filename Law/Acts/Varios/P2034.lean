import Law.Common

/-!
# Varios, batch 2034 — council plenary and president (DL 283/1993), liaison officers (DL 139/1994),
# SAR advisory commission (DL 15/1994, DL 253/1995), BRISA financial measures (DL 330-A/1995),
# Moral and Religious Education (DL 329/1998), registration of existing organisations (DL 88/1999),
# prison-service staff transition (DL 257/1999), bovine tuberculosis (DL 272/2000), Euro 2004 stadium
# loan subsidy (DL 284/2001), minors' data regulation (DL 67/2004), GNR and Polícia Marítima
# transition regimes (DL 159/2005, DL 220/2005), uranium miners' scope (DL 28/2005)

## Articles formalized
* DL 283/1993 [corpo] art. 4 (ordinary plenary every two months; extraordinary meetings and invitations on
  the president's initiative or at the request of one third of the members; 10 days' notice), art. 6
  (president elected from among the members for three years).
* DL 139/1994 [decreto] art. 1 (liaison officers: GNR officers or PSP police officers, three-year
  renewable and revocable commission; urgency presumed unless declared otherwise).
* DL 15/1994 [corpo] art. 3 and DL 253/1995 [corpo] art. 3 (identical texts: commission of 4 + 2 + 3 + 1 = 10;
  no pay for public-sector appointees; internal regulation within 60 days of the start of functions).
* DL 330-A/1995 [decreto] art. 7 (BRISA released from the listed debts; future commissions at 0 %).
* DL 329/1998 [corpo] art. 4 (who exercises the EMR / DPS option; express option naming the confession),
  art. 6 (minimum 10 per class, stepwise merging, maximum 25), art. 7 (homologation before use, experimental
  period of at least one year).
* DL 88/1999 [corpo] art. 15 (registration within 60 days of entry into force).
* DL 257/1999 [corpo] art. 4 (option within 60 days; transition to the same or the nearest higher index).
* DL 272/2000 [decreto] art. 8 (slaughter within 30 days of notification; comparative test 42 days after
  slaughter; movement ban with exceptions), art. 9 (mandatory total slaughter cases; contents of the
  proposal), art. 10 (marking within eight working days), art. 12 (two-year loss of compensation),
  art. 13 (coima frames in escudos), art. 16 (10/10/20/60 split of coima proceeds).
* DL 284/2001 [corpo] art. 1 (beneficiaries, ≥ 95 % club holding), art. 2 (Euribor 6M + spread; deduction of
  at most 3 points, club keeps at least 1 point; principal capped at 37,5 % of the reference value; at most
  10 years).
* DL 67/2004 [corpo] art. 4 (portaria within 90 days of entry into force).
* DL 159/2005 [decreto] art. 3 (36 years of service by 31-12-2006; five years in reserve; increased count of
  service up to 31-12-2005).
* DL 220/2005 [decreto] art. 3 (cut-offs 31-12-2005 / 31-12-2006; five years of pre-retirement outside service).
* DL 28/2005 [corpo] art. 2 (cumulative conditions of personal scope).

## Triaged
* DL 253/1995 [corpo] art. 7 (location and 24-hour operation of the RCCs: organisational).

## Modelling choices and readings
* Day periods counted from a trigger `t` are met by any act on or before `t.addDays k` (trigger day not
  counted); year periods keep month and day. Unknown entry-into-force dates are parameters.
* "com a antecedência de 10 dias" (DL 283/1993 art. 4 n.º 3): convocation at least 10 days before the meeting.
* "a solicitação de um terço dos seus membros": at least one third of all members (3·req ≥ members).
* "aluno maior de 16 anos" (DL 329/1998 art. 4 n.º 1) read as age in completed years > 16; the reading
  "16 completed" differs only at age 16 (`option_readings_differ_only_at_16`). Note only.
* DL 329/1998 art. 6: candidates of a class / of the same year / of the same cycle / of the school form a
  stepwise cascade; each step is open only when the previous one fails; n.º 3 is discretionary ("poderá"),
  so a Bool input. The 25 ceiling of n.º 4 binds every step. `every_count_ge_10_splittable` shows any
  pool of ≥ 10 candidates can be split into groups of 10–25, so the floor and ceiling never conflict.
* DL 257/1999 art. 4 n.º 3 b): target escalões given as a list of indices; the rule picks the first index
  ≥ the current one. If the target category has no index ≥ the current one the article is silent (`none`);
  note only.
* DL 272/2000 art. 10: working days = Monday–Friday not in a holiday predicate (parameter).
* DL 272/2000 art. 12 n.º 2: the start of the two-year loss is not stated; it is a parameter.
* DL 272/2000 art. 13: amounts kept in escudos as written; minimum 50 000$00 for both kinds of agent,
  maxima 750 000$00 (natural) and 9 000 000$00 (legal person). No euro conversion done.
* DL 272/2000 art. 16: shares are exact (milli-percent); the decree does not say how rounding remainders go.
* DL 284/2001: art. 1 says "até 3 pontos percentuais", art. 2 n.º 2 "dedução máxima de 3%"; both read as 3
  percentage points (3000 milli-percent). Rates may be negative (Euribor); the bonus is then 0.
  The 37,5 % cap of art. 2 n.º 4 is read as capping the subsidised principal.
* DL 159/2005 art. 3 n.º 4 and DL 220/2005 art. 3: the increase of EMGNR art. 101 (old wording) is a
  parameter; it is not in this batch.
* DL 15/1994 art. 3 and DL 253/1995 art. 3 are word-for-word identical; one set of definitions cites both.

## Findings
None.

## Left out
* DL 15/1994 / DL 253/1995 art. 3 n.º 4, 5, 7 (substitution, aggregated experts, seat); DL 329/1998 art. 7
  n.º 1–2 (programme contents); DL 272/2000 art. 8 a), d) (isolation, disinfection) beyond the Bool record;
  DL 257/1999 art. 4 n.º 4–7 (category correspondence, formalities, extra posts).
-/

namespace Law.Acts.Varios.P2034

open Law

/-! ## Helpers -/

/-- Act on `act` meets a period of `k` days running from `start` (start day not counted). -/
def withinDays (start act : Date) (k : Nat) : Bool := decide (act ≤ start.addDays k)

/-- Add `k` years keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## DL 283/1993 -/

/-- Source: DL 283/1993 [corpo] art. 4 n.º 2 a) (vigor 1900-01-01). Ordinary plenary meetings are held every
two months: number of ordinary meetings due in `months` months. -/
def ordinaryMeetingsDue (months : Nat) : Nat := months / 2

/-- Source: DL 283/1993 [corpo] art. 4 n.º 2 b) n.º 4 (vigor 1900-01-01). An extraordinary meeting (and,
by n.º 4, an invitation of outside personalities) is triggered by the president on his initiative or at the
request of at least one third of the members. -/
def presidentMustAct (presidentInitiative : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesting)

/-- Source: DL 283/1993 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Ordinary meetings are convened by the
president at least 10 days in advance. -/
def ordinaryConvocationValid (byPresident : Bool) (convened meeting : Date) : Bool :=
  byPresident && decide (convened.addDays 10 ≤ meeting)

/-- Source: DL 283/1993 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The president is elected from among the
Council's members for a three-year mandate; returns the end of the mandate, or `none` if ineligible. -/
def presidentMandateEnd (isMember : Bool) (elected : Date) : Option Date :=
  if isMember then some (addYears elected 3) else none

theorem one_third_threshold_sharp :
    presidentMustAct false 7 21 = true ∧ presidentMustAct false 6 21 = false := by decide

/-! ## DL 139/1994 -/

/-- Source: DL 139/1994 [decreto] art. 1 n.º 1 (vigor 2023-10-29). Corps of origin of a candidate. -/
inductive Corps | gnrOfficer | pspPoliceOfficer | other deriving DecidableEq, Repr

/-- Source: DL 139/1994 [decreto] art. 1 n.º 1 n.º 3 (vigor 2023-10-29). A liaison officer may be appointed
from GNR officers or PSP police officers, within the quota fixed by joint despacho. -/
def liaisonEligible (c : Corps) (withinQuota : Bool) : Bool := c != .other && withinQuota

/-- Source: DL 139/1994 [decreto] art. 1 n.º 1 (vigor 2023-10-29). Commission of three years, extendable,
revocable at any time: end of the current term given its start and the number of extensions. -/
def liaisonTermEnd (start : Date) (extensions : Nat) : Date := addYears start (3 * (extensions + 1))

/-- Source: DL 139/1994 [decreto] art. 1 n.º 2 (vigor 2023-10-29). The appointment is deemed made for urgent
reasons of service unless the contrary is expressly declared. -/
def urgentConvenience (expresslyDeclaredOtherwise : Bool) : Bool := !expresslyDeclaredOtherwise

/-! ## DL 15/1994 and DL 253/1995 — SAR advisory commission -/

/-- Source: DL 15/1994 [corpo] art. 3 n.º 2 (vigor 1999-10-19). Ministries represented on the commission.
Source: DL 253/1995 [corpo] art. 3 n.º 2 (vigor 1999-10-19). Identical text. -/
inductive Ministry | defesa | adminInterna | equipamento | saude deriving DecidableEq, Repr

/-- Source: DL 15/1994 [corpo] art. 3 n.º 2 (vigor 1999-10-19). Number of representatives per ministry.
Source: DL 253/1995 [corpo] art. 3 n.º 2 (vigor 1999-10-19). Identical text. -/
def seats : Ministry → Nat
  | .defesa => 4
  | .adminInterna => 2
  | .equipamento => 3
  | .saude => 1

/-- Total membership of the commission. -/
def totalSeats : Nat := seats .defesa + seats .adminInterna + seats .equipamento + seats .saude

/-- Source: DL 15/1994 [corpo] art. 3 n.º 3 (vigor 1999-10-19). Members drawn from public servants, officers
of the armed or security forces or public-enterprise workers serve cumulatively without pay.
Source: DL 253/1995 [corpo] art. 3 n.º 3 (vigor 1999-10-19). Identical text. -/
def memberPaid (publicSectorAppointee : Bool) : Option Bool :=
  if publicSectorAppointee then some false else none

/-- Source: DL 15/1994 [corpo] art. 3 n.º 6 (vigor 1999-10-19). Internal regulation by joint despacho within
60 days of the commission starting functions, on its proposal.
Source: DL 253/1995 [corpo] art. 3 n.º 6 (vigor 1999-10-19). Identical text. -/
def regulationInTime (startFunctions despacho : Date) (onProposal : Bool) : Bool :=
  onProposal && withinDays startFunctions despacho 60

theorem commission_has_ten_members_no_ministry_majority :
    totalSeats = 10 ∧ ∀ m, 2 * seats m < totalSeats := by
  refine ⟨by decide, ?_⟩; intro m; cases m <;> decide

/-! ## DL 330-A/1995 -/

/-- Source: DL 330-A/1995 [decreto] art. 7 (vigor 1900-01-01). BRISA's position on the items listed in art. 7
after the decree. -/
structure BrisaPosition where
  repaysDl315Loan : Bool          -- a) loan of DL 315/91 art. 3 n.º 2 and interest
  overdueGuaranteeFees : Int      -- b) overdue commissions on the State guarantees (escudos)
  futureFeeRate : Rate            -- b) rate of future commissions on those EIB loans
  subsidiaryLoanDuties : Bool     -- c) obligations under the State–EIB subsidiary loans
  servicesBrisaVIB : Bool         -- d) service of the "BRISA VI-B" EIB loan
  deriving DecidableEq, Repr

/-- Source: DL 330-A/1995 [decreto] art. 7 a) b) c) d) (vigor 1900-01-01). The measures: no repayment,
overdue commissions forgiven, future commission rate fixed at 0 %, subsidiary-loan duties cease, and the
BRISA VI-B debt service passes to the State. -/
def afterDecree : BrisaPosition :=
  { repaysDl315Loan := false, overdueGuaranteeFees := 0, futureFeeRate := 0,
    subsidiaryLoanDuties := false, servicesBrisaVIB := false }

/-- Future commission on a guaranteed principal under the decree. -/
def futureFee (principal : Cents) : Int := scaled principal afterDecree.futureFeeRate

theorem future_fee_always_zero (p : Cents) : futureFee p = 0 := by
  simp [futureFee, scaled, afterDecree]

/-! ## DL 329/1998 — Moral and Religious Education -/

/-- Source: DL 329/1998 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The option between EMR and DPS is taken by
the pupil if older than 16, otherwise by the encarregado de educação (who must be informed at enrolment). -/
def optionByPupil (ageCompleted : Nat) : Bool := decide (16 < ageCompleted)

/-- Alternative reading: "maior de 16 anos" = 16 completed. -/
def optionByPupilAlt (ageCompleted : Nat) : Bool := decide (16 ≤ ageCompleted)

theorem option_readings_differ_only_at_16 (a : Nat) :
    optionByPupil a ≠ optionByPupilAlt a ↔ a = 16 := by
  unfold optionByPupil optionByPupilAlt
  by_cases h : a = 16
  · subst h; decide
  · constructor
    · intro hne; exfalso; apply hne
      by_cases h2 : 16 < a
      · simp [h2, Nat.le_of_lt h2]
      · have : ¬ 16 ≤ a := by omega
        simp [h2, this]
    · intro e; exact absurd e h

/-- Source: DL 329/1998 [corpo] art. 4 n.º 1 n.º 2 (vigor 1900-01-01). The two alternative subjects. -/
inductive Subject | emr | dps deriving DecidableEq, Repr

/-- Source: DL 329/1998 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The option is valid only if express and,
for EMR, it identifies the religious confession. -/
def optionValid (s : Subject) (express : Bool) (confession : Option String) : Bool :=
  express && (s == .dps || confession.isSome)

/-- Source: DL 329/1998 [corpo] art. 6 n.º 1 n.º 4 (vigor 1900-01-01). Size bounds of an EMR group. -/
def groupSizeOk (n : Nat) : Bool := decide (10 ≤ n ∧ n ≤ 25)

/-- Source: DL 329/1998 [corpo] art. 6 (vigor 1900-01-01). How an EMR group of one confession is formed. -/
inductive Formation | ownClass | sameYear | mixedYears | none deriving DecidableEq, Repr

/-- Source: DL 329/1998 [corpo] art. 6 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Stepwise cascade: own class
if ≥ 10 candidates; else join classes of the same year; else, at the management's discretion, mix years of
the same or several cycles; each step only if the previous one does not reach 10. -/
def formation (inClass inYear inCyclesPool : Nat) (managementMixes : Bool) : Formation :=
  if 10 ≤ inClass then .ownClass
  else if 10 ≤ inYear then .sameYear
  else if managementMixes && 10 ≤ inCyclesPool then .mixedYears
  else .none

/-- Source: DL 329/1998 [corpo] art. 6 n.º 4 (vigor 1900-01-01). A concrete grouping is lawful only if
every group has at most 25 pupils (and at least 10, by n.º 1) and the timetable stays compatible. -/
def groupingLawful (groups : List Nat) (timetableCompatible : Bool) : Bool :=
  timetableCompatible && groups.all groupSizeOk

/-- Any pool of at least 10 candidates admits a number `m` of groups each between 10 and 25. -/
theorem every_count_ge_10_splittable (k : Nat) (h : 10 ≤ k) :
    ∃ m, 1 ≤ m ∧ 10 * m ≤ k ∧ k ≤ 25 * m := by
  by_cases h16 : k < 16
  · exact ⟨1, by omega, by omega, by omega⟩
  · exact ⟨(k + 24) / 25, by omega, by omega, by omega⟩

/-- Source: DL 329/1998 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Programmes may be applied only after
homologation by the Minister of Education, experimentally for at least one year: whether a programme may be
in use on `t` and whether its experimental phase may end on `endExp`. -/
def programmeMayApply (homologated : Bool) : Bool := homologated

/-- Source: DL 329/1998 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The experimental phase lasts at least one
year from first application. -/
def experimentalPhaseMayEnd (firstApplied endExp : Date) : Bool := decide (addYears firstApplied 1 ≤ endExp)

/-! ## DL 88/1999 -/

/-- Source: DL 88/1999 [corpo] art. 15 (vigor 1900-01-01). Existing entities wishing to be covered must
register (art. 10) within 60 days of the decree's entry into force (`vigor`, a parameter). -/
def existingEntityCovered (wishes : Bool) (vigor registered : Date) : Bool :=
  wishes && withinDays vigor registered 60

/-! ## DL 257/1999 -/

/-- Source: DL 257/1999 [corpo] art. 4 n.º 1 n.º 2 (vigor 1900-01-01). Staff serving in the DGSP on
commission, requisition or secondment (not in a managerial post) at publication may opt to transition by a
request filed within 60 days of entry into force. -/
def transitionOptionValid (servingAtPublication managerialPost : Bool) (vigor request : Date) : Bool :=
  servingAtPublication && !managerialPost && withinDays vigor request 60

/-- Source: DL 257/1999 [corpo] art. 4 n.º 3 b) n.º 5 (vigor 1900-01-01). Escalão index on transition to a
new category: the same index or, failing that, the nearest higher one; `targetIndices` are the category's
escalão indices in increasing order. `none`: no index ≥ current (case not covered by the text). -/
def transitionIndex (current : Nat) (targetIndices : List Nat) : Option Nat :=
  targetIndices.find? (fun i => current ≤ i)

theorem transition_index_not_lower (c : Nat) (l : List Nat) (i : Nat)
    (h : transitionIndex c l = some i) : c ≤ i := by
  unfold transitionIndex at h
  have := List.find?_some h
  simpa using this

/-! ## DL 272/2000 — bovine tuberculosis -/

/-- Source: DL 272/2000 [decreto] art. 8 n.º 1 b) (vigor 1900-01-01). Infected and suspect animals are
slaughtered within 30 days of official notification of the owner. -/
def slaughterInTime (notified slaughtered : Date) : Bool := withinDays notified slaughtered 30

/-- Source: DL 272/2000 [decreto] art. 8 n.º 1 e) (vigor 1900-01-01). Comparative intradermal test of the
whole herd 42 days after the slaughter of the animal. -/
def herdTestDate (slaughtered : Date) : Date := slaughtered.addDays 42

/-- Source: DL 272/2000 [decreto] art. 8 n.º 1 c) (vigor 1900-01-01). Purpose of a bovine movement from or
to the affected herd. -/
inductive Movement | immediateSlaughter | groupingCentre | other deriving DecidableEq, Repr

/-- Source: DL 272/2000 [decreto] art. 8 n.º 1 c) (vigor 1900-01-01). Movements are banned except to
immediate slaughter or a grouping centre, under official control. -/
def movementAllowed (mv : Movement) (officialControl : Bool) : Bool :=
  mv != .other && officialControl

/-- Source: DL 272/2000 [decreto] art. 8 n.º 1 n.º 2 (vigor 1900-01-01). The measures follow a suspect animal
in a holding or slaughterhouse; the decision must be reasoned and notified to the owner. -/
def sequestrationDecisionValid (suspectDetected reasoned notifiedOwner : Bool) : Bool :=
  suspectDetected && reasoned && notifiedOwner

/-- Source: DL 272/2000 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Grounds that make total slaughter
mandatory. -/
structure TotalSlaughterGrounds where
  noImprovementSixMonths : Bool   -- a)
  mycobacteriumIsolated : Bool    -- b)
  art8Infeasible : Bool           -- c)
  epidemiologicallyAdequate : Bool -- d) judgment
  deriving DecidableEq, Repr

/-- Source: DL 272/2000 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Total slaughter must be ordered when any
ground applies (otherwise it remains discretionary under n.º 1). -/
def totalSlaughterMandatory (g : TotalSlaughterGrounds) : Bool :=
  g.noImprovementSixMonths || g.mycobacteriumIsolated || g.art8Infeasible || g.epidemiologicallyAdequate

/-- Source: DL 272/2000 [decreto] art. 9 n.º 4 (vigor 1900-01-01). A regional proposal of total slaughter
must carry the epidemiological inquiry and the owner's commitment to the vacancy period and to restocking
from officially free herds. -/
def proposalComplete (inquiry ownerCommitment : Bool) : Bool := inquiry && ownerCommitment

/-- Working day: Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- The `n`-th working day strictly after `t` (fuel-bounded search). -/
def nthWorkingDayAfter (holiday : Date → Bool) : Date → Nat → Nat → Date
  | t, _, 0 => t
  | t, n, fuel + 1 =>
    let t' := t.addDays 1
    if isWorkingDay holiday t' then
      (if n ≤ 1 then t' else nthWorkingDayAfter holiday t' (n - 1) fuel)
    else nthWorkingDayAfter holiday t' n fuel

/-- Source: DL 272/2000 [decreto] art. 10 (vigor 1900-01-01). Animals for sanitary slaughter must be marked
within the eight working days following the communication of the results. -/
def markingDeadline (holiday : Date → Bool) (communicated : Date) : Date :=
  nthWorkingDayAfter holiday communicated 8 120

/-- Source: DL 272/2000 [decreto] art. 10 (vigor 1900-01-01). Marking on `marked` is timely. -/
def markingInTime (holiday : Date → Bool) (communicated marked : Date) : Bool :=
  decide (communicated < marked) && decide (marked ≤ markingDeadline holiday communicated)

/-- Results communicated on Wednesday 2000-11-08 with no holiday: deadline Monday 2000-11-20. -/
example : markingDeadline (fun _ => false) ⟨2000, 11, 8⟩ = ⟨2000, 11, 20⟩ := by decide +kernel

/-- Source: DL 272/2000 [decreto] art. 12 n.º 2 (vigor 1900-01-01). An owner found by epidemiological inquiry
responsible for reintroducing the disease after total slaughter loses any sanitary-slaughter compensation for
two years from `lossStart` (start not fixed by the text; parameter). -/
def compensationDue (responsibleForReintroduction : Bool) (lossStart t : Date) : Bool :=
  !(responsibleForReintroduction && decide (lossStart ≤ t) && decide (t < addYears lossStart 2))

/-- Source: DL 272/2000 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Kind of agent. -/
inductive Agent | natural | legal deriving DecidableEq, Repr

/-- Source: DL 272/2000 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Coima frame in escudos: 50 000$00 to
750 000$00 (natural person) or up to 9 000 000$00 (legal person). -/
def coimaFrame : Agent → Int × Int
  | .natural => (50000, 750000)
  | .legal => (50000, 9000000)

/-- Source: DL 272/2000 [decreto] art. 13 n.º 1 n.º 2 (vigor 1900-01-01). A coima is within the frame;
attempt and negligence are also punishable (same frame, no reduction stated here). -/
def coimaLawful (a : Agent) (amount : Int) : Bool :=
  decide ((coimaFrame a).1 ≤ amount ∧ amount ≤ (coimaFrame a).2)

theorem coima_frames_nested (x : Int) : coimaLawful .natural x = true → coimaLawful .legal x = true := by
  simp [coimaLawful, coimaFrame]; omega

/-- Source: DL 272/2000 [decreto] art. 16 (vigor 1900-01-01). Recipients of coima proceeds. -/
inductive Recipient | reporter | instructor | applier | state deriving DecidableEq, Repr

/-- Source: DL 272/2000 [decreto] art. 16 a) b) c) d) (vigor 1900-01-01). Share of each recipient
(milli-percent): 10 %, 10 %, 20 %, 60 %. -/
def proceedsShare : Recipient → Rate
  | .reporter => 10000
  | .instructor => 10000
  | .applier => 20000
  | .state => 60000

theorem proceeds_shares_sum_100 :
    proceedsShare .reporter + proceedsShare .instructor + proceedsShare .applier + proceedsShare .state
      = 100000 := by decide

/-! ## DL 284/2001 — Euro 2004 stadium loans -/

/-- Source: DL 284/2001 [corpo] art. 1 n.º 1 n.º 2 (vigor 1900-01-01). Borrower types. -/
inductive Borrower | club | clubCompany deriving DecidableEq, Repr

/-- Source: DL 284/2001 [corpo] art. 1 n.º 1 n.º 2 (vigor 1900-01-01). Eligible: promoting clubs with a
sports-development contract for a Euro 2004 stadium; their stadium companies if the clubs hold at least 95 %
of the capital (`clubHolding` in milli-percent). -/
def subsidyEligible (b : Borrower) (hasEuro2004Contract : Bool) (clubHolding : Rate) : Bool :=
  hasEuro2004Contract &&
  match b with
  | .club => true
  | .clubCompany => decide (95000 ≤ clubHolding)

/-- Source: DL 284/2001 [corpo] art. 2 n.º 1 (vigor 2004-07-12). Loan rate: six-month Euribor (penultimate
business day before each interest period) plus the negotiated spread (milli-percent). -/
def loanRate (euribor6m spread : Rate) : Rate := euribor6m + spread

/-- Source: DL 284/2001 [corpo] art. 2 n.º 2 (vigor 2004-07-12). Interest subsidy: deduction of at most 3
points, reduced so that the club bears at least 1 point. Source: DL 284/2001 [corpo] art. 1 n.º 1
(vigor 1900-01-01). Subsidy of up to 3 percentage points. -/
def subsidyRate (rate : Rate) : Rate := max 0 (min 3000 (rate - 1000))

/-- Rate borne by the club. -/
def clubRate (rate : Rate) : Rate := rate - subsidyRate rate

/-- Source: DL 284/2001 [corpo] art. 2 n.º 4 (vigor 2004-07-12). The subsidised principal is capped at 37,5 %
of the reference value of the contrato-programa (cents, floor). -/
def subsidisedPrincipal (loan reference : Cents) : Cents := min loan (reference * 375 / 1000)

/-- Source: DL 284/2001 [corpo] art. 2 n.º 5 (vigor 2004-07-12). The subsidy runs for the loan's life, at
most 10 years. -/
def subsidyYears (loanYears : Nat) : Nat := min loanYears 10

/-- Source: DL 284/2001 [corpo] art. 2 n.º 6 (vigor 2004-07-12). Documents the club must present to the bank:
Euro 2004 accreditation, authenticated contract copies, financial schedules. -/
def documentsComplete (accreditation contracts schedules : Bool) : Bool :=
  accreditation && contracts && schedules

theorem subsidy_bounds (r : Rate) : 0 ≤ subsidyRate r ∧ subsidyRate r ≤ 3000 := by
  unfold subsidyRate Rate at *; omega

/-- The club always bears at least 1 point, or the whole rate if it is below 1 point. -/
theorem club_bears_at_least_one_point (r : Rate) : min r 1000 ≤ clubRate r := by
  unfold clubRate subsidyRate Rate at *; omega

/-- Above 4 points the subsidy is the full 3 points. -/
theorem full_subsidy_above_four (r : Rate) (h : 4000 ≤ r) : subsidyRate r = 3000 := by
  unfold subsidyRate Rate at *; omega

/-! ## DL 67/2004 -/

/-- Source: DL 67/2004 [corpo] art. 4 (vigor 1900-01-01). The portaria of the Minister of the Presidency
regulating collection and processing of the minors' data is due within 90 days of entry into force. -/
def regulationDue (vigor portaria : Date) : Bool := withinDays vigor portaria 90

/-! ## DL 159/2005 — GNR -/

/-- Source: DL 159/2005 [decreto] art. 3 n.º 1 (vigor 2013-01-01). Cut-off for completing 36 years of service. -/
def gnrCutoff36 : Date := ⟨2006, 12, 31⟩

/-- Source: DL 159/2005 [decreto] art. 3 n.º 1 (vigor 2013-01-01). Military who complete 36 years of service
by 31-12-2006 may move to reserve/retirement under the regime applicable on that date, whenever they apply
(`completed36On` = date 36 years were completed, if ever). -/
def gnrOldRegime (completed36On : Option Date) : Bool :=
  match completed36On with
  | some d => decide (d ≤ gnrCutoff36)
  | none => false

/-- Source: DL 159/2005 [decreto] art. 3 n.º 3 (vigor 2013-01-01). Retirement without pension reduction, under
the rules in force until 31-12-2005, for those completing five years (continuous or not) in reserve, having
applied under n.º 1 or being in reserve at entry into force. `reserveDays` = days spent in reserve. -/
def gnrRetirementNoReduction (appliedUnderN1 inReserveAtVigor : Bool) (reserveYearsCompleted : Nat) : Bool :=
  (appliedUnderN1 || inReserveAtVigor) && decide (5 ≤ reserveYearsCompleted)

/-- Source: DL 159/2005 [decreto] art. 3 n.º 4 (vigor 2013-01-01). Effective service in the GNR or former
Guarda Fiscal up to 31-12-2005 counts with the increase of EMGNR art. 101 (old wording; `increase` in
milli-percent, parameter). Result in units of 1/100000 day. -/
def gnrCountedService (daysUpTo2005 daysAfter increase : Nat) : Nat :=
  daysUpTo2005 * (100000 + increase) + daysAfter * 100000

theorem gnr_counted_ge_actual (a b inc : Nat) : (a + b) * 100000 ≤ gnrCountedService a b inc := by
  unfold gnrCountedService; rw [Nat.add_mul, Nat.mul_add]; omega

theorem gnr_cutoff_sharp :
    gnrOldRegime (some ⟨2006, 12, 31⟩) = true ∧ gnrOldRegime (some ⟨2007, 1, 1⟩) = false := by decide

/-! ## DL 220/2005 — Polícia Marítima -/

/-- Source: DL 220/2005 [decreto] art. 3 n.º 1 (vigor 2013-01-01). The new wording of EPPM art. 49 n.º 1
applies only to service from the decree's entry into force: days of a service period that it governs. -/
def newArt49Days (vigor periodStart periodEnd : Date) : Nat :=
  if periodEnd ≤ vigor then 0
  else if vigor ≤ periodStart then periodEnd.toDays - periodStart.toDays
  else periodEnd.toDays - vigor.toDays

/-- Source: DL 220/2005 [decreto] art. 3 n.º 2 (vigor 2013-01-01). Aposentação conditions met by 31-12-2005
keep the old regime, whenever requested. -/
def pmOldRetirement (conditionsMetOn : Option Date) : Bool :=
  match conditionsMetOn with
  | some d => decide (d ≤ ⟨2005, 12, 31⟩)
  | none => false

/-- Source: DL 220/2005 [decreto] art. 3 n.º 3 (vigor 2013-01-01). Pre-retirement under the old art. 29 n.º 1
b) for conditions met by 31-12-2006. -/
def pmOldPreRetirement (conditionsMetOn : Option Date) : Bool :=
  match conditionsMetOn with
  | some d => decide (d ≤ ⟨2006, 12, 31⟩)
  | none => false

/-- Source: DL 220/2005 [decreto] art. 3 n.º 5 (vigor 2013-01-01). Aposentação without reduction (rules of
31-12-2005) after five years, continuous or not, of pre-retirement outside effective service, having applied
under the previous numbers or being in that situation at entry into force. -/
def pmRetirementNoReduction (appliedUnderPrev inSituationAtVigor : Bool) (yearsOutsideService : Nat) : Bool :=
  (appliedUnderPrev || inSituationAtVigor) && decide (5 ≤ yearsOutsideService)

theorem pm_preretirement_window_wider (d : Option Date) :
    pmOldRetirement d = true → pmOldPreRetirement d = true := by
  cases d with
  | none => simp [pmOldRetirement]
  | some x =>
    simp only [pmOldRetirement, pmOldPreRetirement, decide_eq_true_eq]
    intro h
    show x.key ≤ _
    have : x.key ≤ (⟨2005, 12, 31⟩ : Date).key := h
    simp [Date.key] at *; omega

/-! ## DL 28/2005 -/

/-- Source: DL 28/2005 [corpo] art. 2 a) b) (vigor 2010-06-15). Workers covered: (a) worked in ENU mining
areas, annexes or works at its dissolution or, if their contract ended earlier, for at least four years there;
and (b) the legal guarantee period is met. -/
def uraniumScope (workingAtDissolution : Bool) (yearsWorked : Nat) (guaranteeMet : Bool) : Bool :=
  (workingAtDissolution || decide (4 ≤ yearsWorked)) && guaranteeMet

end Law.Acts.Varios.P2034
