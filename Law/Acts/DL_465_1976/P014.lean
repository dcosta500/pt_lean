import Law.Common

/-!
# Decreto-Lei n.º 465/76 (Estatutos do Cofre de Previdência, anexo), batch 014

## Articles formalized
Anexo art. 68 (cap on the refund of salary lost through illness; revision trigger), art. 70 (unclaimed refunds
revert after one year), art. 82 (opening hours of the voting assembly), art. 86 (ordinary session calendar and
extraordinary-session triggers), art. 87 (quorum and majority of the general assembly), art. 88 (30-day notice in at
least six newspapers; second session one hour later with any number), art. 95 (direction: quorum, substitutes),
art. 96 n.º 2 (when the secretariat's deliberations go to the direction), art. 97 d) and n) (triennial technical
balance; merger condition of more than two thirds public-sector members), art. 98 n.os 2-3 (budget transfers within
the authorised total; death/funeral subsidies, refunds and 50 % quota restitution paid when due even if unbudgeted),
art. 102 (30-day appeal to the general assembly), art. 106 b) (10 % of the gross fine share), art. 114 (Fundo de
Auxílio de Pensões quota equal to the CGA rate) and the Tabela B pro-rata formula `S = (N/a) × V`, which the DB
attaches to the text of art. 114.

## Modelling choices and readings
* Money in non-negative cents (`Nat`); rates in milli-percent (7,5 % = 7500). The statute fixes no rounding: the
  7,5 % cap and the Tabela B pro-rata use floor division to the cent.
* Art. 68 n.º 1: "durante noventa dias em cada ano" is read as a per-year budget of 90 days of lost base salary; the
  input `usedDays` is the days already refunded in the same year. Both limits apply ("nem exceder"), so the cap is
  their minimum.
* Art. 68 n.º 2: "desde que excedam, anualmente, 10 % dos rendimentos" is read as the year's total refunds strictly
  above 10 % of the income of the capitalised funds.
* Art. 70 and art. 102 / art. 96 n.º 2 b): "um ano" ends on the same calendar date of the next year; "trinta dias"
  are counted as consecutive days with `Date.addDays`; a claim/request on the last day is in time.
* Art. 82: "desde as 9 até às 19 horas" is read as the closed interval [9:00, 19:00] (minutes since midnight).
* Art. 86 n.º 3: the members' route is art. 8 n.º 1 c) (request signed by fifty or more members), encoded locally.
* Art. 87: the majority is "maioria dos votos presentes", read as more than half of those present
  (`2·favour > present`). The ordinary assembly has no quorum; the extraordinary one needs 100 members on first call.
* Art. 97 d): "pelo menos trienalmente" is read as at most three years between consecutive technical balances.
* Art. 97 n): "mais de dois terços" is strict (`3·public > 2·total`).

## Notes (not findings)
* Art. 87 n.º 2 + art. 88 n.º 2: the 100-member first-call quorum of an extraordinary assembly only delays it by one
  hour; the second session is valid with any number (`extraordinary_quorum_delays_only_one_hour`). In particular the
  50 requesting members of art. 8 c) can always hold the session they asked for, one hour late
  (`requesters_alone_suffice_after_one_hour`). This is the design of the statute, not a gap.
* Art. 106 e) («reembolsos ... não forem levantados nos prazos estabelecidos») is the counterpart of art. 70.
* Art. 96 n.º 3 b) ends without a full stop («Os dois trabalhadores do Cofre»): DB/drafting artefact, no effect.
* The Tabela B formula and the Tabela A/B headings are printed inside art. 114 in the DB; the tables themselves are
  "ver documento original" and are not encoded (the number `a` of years and the column (A) are inputs).

## Left out
Art. 86 n.º 2 subject matter of each session, art. 95 n.os 1-3 (distribution of offices, substitutes: encoded only as
the substitution rule), art. 96 n.os 1 and 3 (composition of the secretariat), the rest of art. 97 (list of
competences with no decidable condition), art. 98 n.º 1, art. 106 a), c)-h) and art. 114 a), c)-e) (lists of fund
sources).
-/

namespace Law.Acts.DL_465_1976.P014

open Law

/-! ## Art. 68: refund of salary lost through illness -/

/-- Source: DL 465/1976 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Days still refundable this year: at most 90 days
per year, minus those already refunded. -/
def refundableDays (daysLost usedDays : Nat) : Nat := min daysLost (90 - usedDays)

/-- Source: DL 465/1976 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Maximum refund: the lost base salary within the
yearly 90 days, and never more than 7,5 % of the member's registered subsidy (floor to the cent). -/
def refundCap (dailyBase daysLost usedDays subsidy : Nat) : Nat :=
  min (dailyBase * refundableDays daysLost usedDays) (subsidy * 7500 / 100000)

/-- Source: DL 465/1976 [anexo] art. 68 n.º 2 (vigor 1900-01-01). The general assembly may revise the refund amounts
when the year's refunds exceed 10 % of the income of the capitalised funds. -/
def refundsRevisable (annualRefunds capitalIncome : Nat) : Bool := 10 * annualRefunds > capitalIncome

/-- The refund never exceeds 90 days of base salary, whatever was already used. -/
theorem refundCap_le_90_days (b d u s : Nat) : refundCap b d u s ≤ b * 90 := by
  unfold refundCap refundableDays
  have h : min d (90 - u) ≤ 90 := by omega
  exact Nat.le_trans (Nat.min_le_left _ _) (Nat.mul_le_mul_left _ h)

/-- Once 90 days have been refunded in the year, nothing more can be refunded that year. -/
theorem refundCap_zero_after_90 (b d u s : Nat) (h : 90 ≤ u) : refundCap b d u s = 0 := by
  unfold refundCap refundableDays
  have : 90 - u = 0 := by omega
  simp [this]

/-- The 7,5 % subsidy limit binds independently of the salary lost. -/
theorem refundCap_le_subsidy_limit (b d u s : Nat) : refundCap b d u s ≤ s * 7500 / 100000 :=
  Nat.min_le_right _ _

/-! ## Art. 70: unclaimed refunds revert to the Cofre -/

/-- Same calendar date one year later (end of a one-year period). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: DL 465/1976 [anexo] art. 70 (vigor 1900-01-01). A granted refund reverts to the Cofre when it is not
claimed within one year of the date of the decision granting it (`claim = none`: never claimed). -/
def refundReverts (granted : Date) (claim : Option Date) : Bool :=
  match claim with
  | none => true
  | some c => decide (oneYearAfter granted < c)

/-! ## Art. 82: voting assembly hours -/

/-- Source: DL 465/1976 [anexo] art. 82 (vigor 1900-01-01). The voting assembly at the Lisbon seat is open from 9:00
to 19:00 (minutes since midnight); at the general-assembly venue, from the start to the end of the assembly. -/
def votingOpen (atSeat : Bool) (t assemblyStart assemblyEnd : Nat) : Bool :=
  if atSeat then 9 * 60 ≤ t && t ≤ 19 * 60 else assemblyStart ≤ t && t ≤ assemblyEnd

/-! ## Art. 86 and art. 8 c): sessions of the general assembly -/

/-- Source: DL 465/1976 [anexo] art. 8 n.º 1 c) (vigor 1900-01-01). Members may request an extraordinary assembly
when the request is signed by fifty or more members. -/
def membersRequestValid (signatures : Nat) : Bool := 50 ≤ signatures

/-- Source: DL 465/1976 [anexo] art. 86 n.º 2 (vigor 1900-01-01). The first ordinary session of year `y` (accounts of
the previous year) takes place by 31 March. -/
def firstOrdinaryOnTime (y : Nat) (d : Date) : Bool := d.y == y && decide (d ≤ ⟨y, 3, 31⟩)

/-- Source: DL 465/1976 [anexo] art. 86 n.º 2 (vigor 1900-01-01). The second ordinary session of year `y` (budget for
the next year, elections) takes place in the first fortnight of December. -/
def secondOrdinaryOnTime (y : Nat) (d : Date) : Bool := d.y == y && d.m == 12 && 1 ≤ d.d && d.d ≤ 15

/-- Source: DL 465/1976 [anexo] art. 86 n.º 3 (vigor 1900-01-01). An extraordinary session is held when the direction
or the fiscal council deem it convenient, when the plenary of the Cofre's workers requests it, or on a members'
request under art. 8 c). -/
def extraordinaryTriggered (direction fiscalCouncil workersPlenary : Bool) (memberSignatures : Nat) : Bool :=
  direction || fiscalCouncil || workersPlenary || membersRequestValid memberSignatures

/-! ## Art. 87-88: quorum, majority, notice -/

/-- Source: DL 465/1976 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Decisions are valid with the majority of the votes
present. -/
def decisionValid (present favour : Nat) : Bool := 2 * favour > present

/-- Source: DL 465/1976 [anexo] art. 87 (vigor 1900-01-01). Quorum: the ordinary assembly sits with whoever is present;
the extraordinary one needs 100 members on first call and any number on second call. -/
def quorumMet (extraordinary secondCall : Bool) (present : Nat) : Bool :=
  if extraordinary && !secondCall then 100 ≤ present else true

/-- Source: DL 465/1976 [anexo] art. 88 n.º 1 (vigor 1981-04-01). Valid convocation: by the president, at least
thirty days in advance, by notices in at least six of the main Lisbon and Porto newspapers. -/
def convocationValid (byPresident : Bool) (published session : Date) (newspapers : Nat) : Bool :=
  byPresident && decide (published.addDays 30 ≤ session) && 6 ≤ newspapers

/-- Source: DL 465/1976 [anexo] art. 88 n.º 2 (vigor 1981-04-01). When the assembly cannot sit (no quorum or force
majeure), the new session starts one hour later (minutes since midnight) and its deliberations are valid whatever the
number present. -/
def secondSessionStart (firstStart : Nat) : Nat := firstStart + 60

/-- Source: DL 465/1976 [anexo] art. 88 n.º 2 (vigor 1981-04-01). The assembly can deliberate: on the first session
when the quorum of art. 87 is met, otherwise always on the session one hour later. -/
def canDeliberate (extraordinary : Bool) (present : Nat) (oneHourLater : Bool) : Bool :=
  quorumMet extraordinary oneHourLater present || oneHourLater

theorem ordinary_always_quorate (p : Nat) (s : Bool) : quorumMet false s p = true := by
  simp [quorumMet]

theorem extraordinary_quorum_delays_only_one_hour (e : Bool) (p : Nat) :
    canDeliberate e p true = true := by
  simp [canDeliberate]

/-- The 50 members who can force an extraordinary assembly (art. 8 c)) cannot reach the first-call quorum alone, but
can always deliberate one hour later. -/
theorem requesters_alone_suffice_after_one_hour :
    membersRequestValid 50 = true ∧ quorumMet true false 50 = false ∧ canDeliberate true 50 true = true := by
  decide

/-! ## Art. 95-96: direction and secretariat -/

/-- Source: DL 465/1976 [anexo] art. 95 n.º 4 (vigor 1900-01-01). The direction functions only with a majority of its
members present. -/
def directionQuorum (members present : Nat) : Bool := 2 * present > members

/-- Who replaces an absent direction member. -/
inductive Replacement | substitute | plenaryAppoints
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 95 n.os 2-3 (vigor 1900-01-01). An absent effective member is replaced by the
respective substitute, except members who are workers of the Cofre: they have no substitute and the plenary appoints
another. -/
def replacement (isCofreWorker : Bool) : Replacement :=
  if isCofreWorker then .plenaryAppoints else .substitute

/-- Source: DL 465/1976 [anexo] art. 96 n.º 2 (vigor 1981-04-01). A secretariat deliberation goes to the direction
when it was not unanimous, or when the interested parties ask within thirty days of learning of it. -/
def secretariatToDirection (unanimous : Bool) (known : Date) (request : Option Date) : Bool :=
  !unanimous ||
    match request with
    | none => false
    | some r => decide (r ≤ known.addDays 30)

/-! ## Art. 97: technical balance and merger -/

/-- Source: DL 465/1976 [anexo] art. 97 d) (vigor 1900-01-01). The technical balance is made at least every three
years: the year of the next balance is at most three years after the previous one. -/
def technicalBalanceOnTime (previousYear nextYear : Nat) : Bool := nextYear ≤ previousYear + 3

/-- Source: DL 465/1976 [anexo] art. 97 n) (vigor 1900-01-01). The direction may negotiate a merger with a similar
institution only if more than two thirds of its members are public-sector workers. -/
def mergerAllowed (members publicWorkers : Nat) : Bool := 3 * publicWorkers > 2 * members

theorem merger_exact_two_thirds_excluded (k : Nat) : mergerAllowed (3 * k) (2 * k) = false := by
  simp [mergerAllowed]; omega

/-! ## Art. 98: budget execution -/

/-- Source: DL 465/1976 [anexo] art. 98 n.º 2 (vigor 1900-01-01). Transfers between budget items are allowed only if
the total expenditure authorised by the general assembly is not exceeded. -/
def transfersAllowed (authorisedTotal : Nat) (itemsAfter : List Nat) : Bool :=
  itemsAfter.foldl (· + ·) 0 ≤ authorisedTotal

/-- Benefits that art. 98 n.º 3 orders paid as soon as due. -/
inductive Benefit | deathSubsidy | mourningSubsidy | funeralSubsidy | lostSalaryRefund | quotaRestitution50
  | other
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 98 n.º 3 (vigor 1900-01-01). Death, mourning and funeral subsidies, refunds of
lost salary and the 50 % quota restitution are paid when due even without a budgeted amount; other expenditure needs
budget cover. -/
def payNow (b : Benefit) (due budgeted : Bool) : Bool :=
  due && (b != .other || budgeted)

/-! ## Art. 102: appeal -/

/-- Source: DL 465/1976 [anexo] art. 102 n.º 1 (vigor 1980-01-01). Members may appeal from the direction's
deliberations to the general assembly within thirty days of the communication to them. -/
def appealInTime (communicated filed : Date) : Bool := decide (filed ≤ communicated.addDays 30)

/-! ## Art. 106 b) and art. 114: funds -/

/-- Source: DL 465/1976 [anexo] art. 106 b) (vigor 1976-07-05). The Cofre receives 10 % of the gross part of fines
belonging to its members (exact, in 10⁻⁵ cent). -/
def fineShare (grossMemberFines : Cents) : Int := scaled grossMemberFines 10000

/-- Source: DL 465/1976 [anexo] art. 114 b) (vigor 1900-01-01). The workers' quota to the Fundo de Auxílio de Pensões
equals the rate fixed by the CGA for the civil service (a parameter, milli-percent). -/
def pensionFundQuota (salary : Cents) (cgaRate : Rate) : Int := scaled salary cgaRate

/-- Source: DL 465/1976 [anexo] art. 114 (vigor 1900-01-01). Tabela B (printed with art. 114): a member with fewer
than `a` years of membership gets `S = (N/a) × V` (floor to the cent); with `a` years or more, the full `V`. -/
def deathSubsidyProRata (n a v : Nat) : Nat := if n < a then n * v / a else v

theorem deathSubsidyProRata_le (n a v : Nat) : deathSubsidyProRata n a v ≤ v := by
  unfold deathSubsidyProRata
  split
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm n v, Nat.mul_comm a v]
    exact Nat.mul_le_mul_left _ (Nat.le_of_lt h)
  · exact Nat.le_refl _

/-- No cliff at `a` years: the formula already gives `V` at `N = a` (for `a > 0`). -/
theorem deathSubsidyProRata_continuous (a v : Nat) (h : 0 < a) : a * v / a = v := by
  rw [Nat.mul_comm]; exact Nat.mul_div_cancel v h

end Law.Acts.DL_465_1976.P014
