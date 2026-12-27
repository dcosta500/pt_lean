import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 106/1998 (ajudas de custo e transporte na Administração Pública): kinds of trip, percentages, limits, classes

## Articles formalized
DL 106/1998 [corpo] art. 4 (daily trips), 5 (trips over successive days), 8 (percentages of the daily allowance),
9 (option for hotel reimbursement capped at 85,00 €), 10 (special cases by distance band), 12 (90-day limit and
extension), 22 (special reimbursement of transport: 10-day request), 25 (travel classes: rail, air,
family, missions, exceptional upgrade), 30 (carriers' accounts: 60 days after the month; year-end
carry-over), 35 (payment within 30 days), 36 (advances: up to 30 days renewable; accounts within 10
days of return).

## Modelling choices and readings
* Durations in minutes, distances in metres, money in `Cents`, percentages as `Rate`
  (milli-percent). The daily allowance amount ("importância diária que estiver fixada") is a
  parameter; amounts are kept exact via `scaled` (units of 10⁻⁵ cent), so a cent amount `c` compares
  as `c * 100000`.
* Art. 4/5: "num período de vinte e quatro horas" read as a duration of at most 24 hours; whether a longer trip implies
  "novas despesas" is a `Bool` input. `classify` then gives exactly one kind (`classify_daily_iff`).
* Art. 6 (outside the batch, read from the DB) is defined locally as `art6Entitled`: daily trips beyond 20 km,
  successive-day trips beyond 50 km of the domicílio necessário.
* Art. 8 n.º 4 a) and b): the departure-day and return-day tables are "(ver tabela no documento original)" in the DB
  (data gap). They are parameters (`departurePct`, `returnPct`); only c) (100 % for the other days) is encoded. N.º 5
  (no allowance for what is provided in kind) is applied to the daily-trip components and to the 100 % days, reading
  100 % as lunch 25 % + dinner 25 % + lodging 50 % (the split of n.º 2, which n.º 5 states the percentages
  correspond to). For departure/return days the split is unknown, so n.º 5 cannot be applied there.
* Art. 8 n.º 3: «só […] quando» sets a condition for the daily trips «que se não prolonguem para o
  dia seguinte»: in those, lodging counts only without regular public transport home by 22h. A trip
  of at most 24 hours that runs into the next day follows n.º 2 c) with no further condition. In the
  other reading lodging never counts in a trip that runs into the next day.
* Art. 10: "até 20 km" inclusive; "entre 20 km e 50 km" inclusive at both ends; "ultrapassem 50 km" strict. The
  director's appraisal, the reasoned despacho and the contents a)–g) of the n.º 2 despacho are inputs.
* Art. 12 n.º 2: "prorrogado até 90 dias" read as up to 90 further days (180 in all). In the other
  reading 90 days is the longest total, and the extension would add nothing to n.º 1.
* The act has no rule on how periods are counted; it says «dias seguidos» only in art. 12 n.º 1.
* Arts. 22 n.º 1 and 36 n.º 2: the 10 days are working days (`fimDiasUteis`), because the request
  and the accounts are acts of the interested party before the service (CPA art. 87 c)). The other
  reading counts consecutive days.
* Arts. 30 n.º 1 and 35: consecutive days, and an end on a Sunday or holiday passes to the next
  working day (`fimDoPrazo`; CC arts. 279 e) and 296). Sending accounts and paying a debt are not
  steps of an administrative procedure. The other reading counts working days.
* Art. 36 n.º 2: «sem o que não lhes podem ser disponibilizados outros abonos» refuses a further
  advance once the 10 days have ended, and while the accounts are missing. In the strict reading
  accounts rendered late refuse every later advance. An advance renewed during the trip has no
  return yet, and nothing is missing.

## Notes (not findings)
* Art. 10 n.º 4 (art. 8 n.º 2 amounts for trips beyond 50 km) gives, read literally, nothing art. 6 does not already
  give: any trip beyond 50 km is already entitled whether daily or successive (`art10_4_adds_no_entitlement`). Dead but
  harmless.
* Art. 10 n.º 1 and n.º 2 share the point 20 km; with art. 6 the bands leave no gap for daily trips
  (`daily_lunch_or_entitled`) and extend successive-day amounts to every distance ≥ 20 km (`successive_band_cover`).
* Art. 25 n.º 2 d) (rail) gives 1st class to those accompanying members of the Government, n.º 3 a) iv) (air)
  executive class to those accompanying members of the órgãos de soberania: different groups, by design of the text.

## Findings
None.

## Left out
Art. 25 n.º 4 and n.º 8 (class fixed by despacho: an input), art. 30 n.º 2 (general public-expense deadlines, by
reference), art. 22 n.º 2 and 36 n.º 1 beyond the right itself (documentary formalities).
-/

namespace Law.Acts.DL_106_1998.P007

open Law
open Law.Prazos (fimDiasUteis fimDoPrazo)

/-! ## Art. 4 and 5: kinds of trip -/

inductive TripKind | daily | successive
  deriving DecidableEq, Repr

/-- Source: DL 106/1998 [corpo] art. 4 (vigor 1900-01-01). A trip is daily if it lasts at most 24
hours (1440 minutes), or lasts longer without requiring new expenses. -/
def isDaily (minutes : Nat) (needsNewExpenses : Bool) : Bool :=
  minutes ≤ 1440 || (1440 < minutes && !needsNewExpenses)

/-- Source: DL 106/1998 [corpo] art. 5 (vigor 1900-01-01). A trip over successive days lasts more
than 24 hours and is not covered by the final part of art. 4 (it requires new expenses). -/
def isSuccessive (minutes : Nat) (needsNewExpenses : Bool) : Bool :=
  1440 < minutes && needsNewExpenses

def classify (minutes : Nat) (needsNewExpenses : Bool) : TripKind :=
  if isDaily minutes needsNewExpenses then .daily else .successive

/-- Art. 4 and 5 partition all trips: exactly one applies. -/
theorem art4_art5_partition (m : Nat) (e : Bool) :
    isDaily m e = !isSuccessive m e := by
  unfold isDaily isSuccessive
  cases e <;> by_cases h24 : m ≤ 1440 <;> simp [h24] <;> omega

theorem classify_daily_iff (m : Nat) (e : Bool) :
    classify m e = .successive ↔ isSuccessive m e = true := by
  unfold classify
  rw [art4_art5_partition]
  cases isSuccessive m e <;> simp

/-- 24 hours and 30 minutes with new expenses is a trip over successive days. -/
example : classify 1440 true = .daily ∧ classify 1470 true = .successive := by
  decide

/-! ## Art. 6 (outside the batch): distance thresholds -/

/-- Source: DL 106/1998 [corpo] art. 6 (vigor 2013-01-01). Right to the allowance: daily trips beyond 20 km and
successive-day trips beyond 50 km of the domicílio necessário (distance in metres). -/
def art6Entitled : TripKind → Nat → Bool
  | .daily, m => 20000 < m
  | .successive, m => 50000 < m

/-! ## Art. 8: percentages -/

structure DailyTrip where
  covers13to14 : Bool
  covers20to21 : Bool
  needsLodging : Bool
  extendsToNextDay : Bool
  noTransportHomeBy22 : Bool
  lunchInKind : Bool
  dinnerInKind : Bool
  lodgingInKind : Bool

/-- Source: DL 106/1998 [corpo] art. 8 n.ºs 2 c) e 3 (vigor 1900-01-01). A daily trip that ends on
the same day needs the lack of regular public transport home by 22h; one that runs into the next day
does not. -/
def lodgingCounted (t : DailyTrip) : Bool :=
  t.needsLodging && (t.extendsToNextDay || t.noTransportHomeBy22)

/-- Source: DL 106/1998 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Percentage of the daily allowance for a daily trip:
25 % for 13–14h, 25 % for 20–21h, 50 % for lodging; n.º 5 removes what is provided in kind. -/
def dailyPct (t : DailyTrip) : Rate :=
  (if t.covers13to14 && !t.lunchInKind then 25000 else 0) +
  (if t.covers20to21 && !t.dinnerInKind then 25000 else 0) +
  (if lodgingCounted t && !t.lodgingInKind then 50000 else 0)

theorem dailyPct_le_full (t : DailyTrip) : dailyPct t ≤ 100000 ∧ 0 ≤ dailyPct t := by
  unfold dailyPct; unfold Rate; split <;> split <;> split <;> omega

/-- From 12h on Monday to 10h on Tuesday, with lunch, dinner and hotel: 100 %, even with transport
home. The same meals and hotel in a trip that ends on Monday, with transport home by 22h: 50 %. -/
example : [true, false].map (fun next =>
      dailyPct ⟨true, true, true, next, false, false, false, false⟩) = [100000, 50000] := by
  decide

structure DayInKind where
  lunch : Bool
  dinner : Bool
  lodging : Bool

/-- Source: DL 106/1998 [corpo] art. 8 n.º 4 c) (vigor 1900-01-01). Each remaining day of a successive-day trip earns
100 %, less (n.º 5) the lunch 25 %, dinner 25 % and lodging 50 % shares provided in kind. -/
def middleDayPct (k : DayInKind) : Rate :=
  100000 - (if k.lunch then 25000 else 0) - (if k.dinner then 25000 else 0) - (if k.lodging then 50000 else 0)

/-- Source: DL 106/1998 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Total percentage for a successive-day trip:
departure-day and return-day percentages (tables missing from the DB: parameters) plus the remaining days. -/
def successivePct (departurePct returnPct : Rate) (middle : List DayInKind) : Rate :=
  departurePct + returnPct + (middle.map middleDayPct).foldr (· + ·) 0

theorem middleDayPct_bounds (k : DayInKind) : 0 ≤ middleDayPct k ∧ middleDayPct k ≤ 100000 := by
  unfold middleDayPct; unfold Rate; split <;> split <;> split <;> omega

/-- Allowance in units of 10⁻⁵ cent for a percentage of the daily amount. -/
def allowance (daily : Cents) (pct : Rate) : Int := scaled daily pct

/-! ## Art. 9: hotel reimbursement option -/

/-- Source: DL 106/1998 [corpo] art. 9 n.º 1 (vigor 2025-03-11). Hotel reimbursement cap: 85,00 €. -/
def hotelCap : Cents := 8500

/-- Source: DL 106/1998 [corpo] art. 9 n.º 1 (vigor 2025-03-11). The 50 % lodging share (in 10⁻⁵ cent), or, at the
interested party's option, the hotel expense reimbursed up to 85,00 €. -/
def lodgingAmount (daily expense : Cents) (optsReimbursement : Bool) : Int :=
  if optsReimbursement then (min expense hotelCap) * 100000 else scaled daily 50000

theorem reimbursement_capped (d e : Cents) : lodgingAmount d e true ≤ 8500 * 100000 := by
  unfold lodgingAmount hotelCap; simp only [if_true]; omega

/-- The option can only pay more than the 50 % share when the daily allowance is below 170,00 €. -/
theorem option_useless_from_170 (d e : Cents) (h : 17000 ≤ d) :
    lodgingAmount d e true ≤ lodgingAmount d e false := by
  unfold lodgingAmount hotelCap scaled; simp only [if_true]
  unfold Cents at *; omega

/-! ## Art. 10: special cases by distance -/

/-- Source: DL 106/1998 [corpo] art. 10 n.º 1 (vigor 2013-01-01). Lunch allowance of 25 % for trips up to 20 km, when
no transport allows lunch at home or in the social canteen, after the director's appraisal. -/
def art10LunchGrant (m : Nat) (noTransportForLunch directorApproves : Bool) : Option Rate :=
  if m ≤ 20000 && noTransportForLunch && directorApproves then some 25000 else none

/-- Source: DL 106/1998 [corpo] art. 10 n.º 3 (vigor 2013-01-01). The despacho must state elements a)–g). -/
structure Art10Despacho where
  distance : Bool
  meansOfTransport : Bool
  publicTransportAndTimetables : Bool
  distanceToStop : Bool
  meansToStop : Bool
  timeSpent : Bool
  inconvenience : Bool

def Art10Despacho.complete (d : Art10Despacho) : Bool :=
  d.distance && d.meansOfTransport && d.publicTransportAndTimetables && d.distanceToStop && d.meansToStop &&
  d.timeSpent && d.inconvenience

/-- Source: DL 106/1998 [corpo] art. 10 n.º 2 (vigor 2013-01-01). The director may grant the art. 8 n.º 4 amounts for
trips between 20 and 50 km, by a despacho containing the elements of n.º 3. -/
def art10SuccessiveGrant (m : Nat) (granted : Bool) (d : Art10Despacho) : Bool :=
  20000 ≤ m && m ≤ 50000 && granted && d.complete

/-- Source: DL 106/1998 [corpo] art. 10 n.º 4 (vigor 2013-01-01). The director may grant the art. 8 n.º 2 amounts for
trips beyond 50 km, by reasoned despacho. -/
def art10DailyGrant (m : Nat) (reasonedDespacho : Bool) : Bool :=
  50000 < m && reasonedDespacho

/-- Daily trips: art. 10 n.º 1 band and art. 6 together reach every distance. -/
theorem daily_lunch_or_entitled (m : Nat) :
    art6Entitled .daily m = true ∨ (art10LunchGrant m true true).isSome = true := by
  unfold art6Entitled art10LunchGrant
  by_cases h : m ≤ 20000 <;> simp [h] <;> omega

/-- Successive-day amounts: art. 6 plus the art. 10 n.º 2 band cover every distance of at least 20 km. -/
theorem successive_band_cover (m : Nat) (h : 20000 ≤ m) (d : Art10Despacho) (hd : d.complete = true) :
    art6Entitled .successive m = true ∨ art10SuccessiveGrant m true d = true := by
  unfold art6Entitled art10SuccessiveGrant
  by_cases h2 : m ≤ 50000 <;> simp [h, h2, hd] <;> omega

/-- Art. 10 n.º 4 is redundant: whenever it applies, art. 6 already entitles the trip whatever its kind. -/
theorem art10_4_adds_no_entitlement (m : Nat) (r : Bool) (k : TripKind) (h : art10DailyGrant m r = true) :
    art6Entitled k m = true := by
  unfold art10DailyGrant at h
  cases k <;> simp [art6Entitled] at * <;> omega

/-! ## Art. 12: time limit -/

/-- Source: DL 106/1998 [corpo] art. 12 (vigor 1900-01-01). Days of allowance paid for a run of consecutive days: at
most 90, extendable by up to 90 more in exceptional, reasoned cases by joint despacho of the three ministers. -/
def paidDays (consecutive extension : Nat) (exceptional jointDespacho : Bool) : Nat :=
  min consecutive (90 + if exceptional && jointDespacho then min extension 90 else 0)

theorem paidDays_le_180 (c e : Nat) (x j : Bool) : paidDays c e x j ≤ 180 := by
  unfold paidDays; split <;> omega

theorem paidDays_without_extension (c e : Nat) (x : Bool) : paidDays c e x false ≤ 90 := by
  unfold paidDays; simp; omega

/-! ## Art. 22: special transport reimbursement -/

/-- Source: DL 106/1998 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Transport expenses may be
reimbursed in special cases when public transport is not possible or convenient, on a reasoned
request filed within 10 working days of the diligence, if authorized. -/
def art22Reimbursable (specialCase publicTransportUnsuitable reasoned authorized : Bool)
    (diligence request : Date) : Bool :=
  specialCase && publicTransportUnsuitable && reasoned && authorized &&
  decide (request ≤ fimDiasUteis diligence 10)

/-- A diligence of Monday, 2 March 2026: the last day for the request is 16 March. -/
example : [16, 17].map (fun d => art22Reimbursable true true true true ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 25: travel classes -/

structure Traveller where
  governmentOrCabinet : Bool
  salaryIndex : Nat
  gratificationEquivalent : Bool
  accompaniesGovernment : Bool
  headOfMission : Bool
  topManagement1stGrade : Bool
  accompaniesSovereignOrgans : Bool

inductive RailClass | second | first
  deriving DecidableEq, Repr

def RailClass.rank : RailClass → Nat | .second => 0 | .first => 1

/-- Source: DL 106/1998 [corpo] art. 25 n.º 2 (vigor 2012-01-01). Rail: 1st class for members of the Government and
cabinets, pay at or above index 405, equivalent staff paid by gratification, staff accompanying Government members;
2nd class otherwise. -/
def railClass (t : Traveller) : RailClass :=
  if t.governmentOrCabinet || 405 ≤ t.salaryIndex || t.gratificationEquivalent || t.accompaniesGovernment
  then .first else .second

inductive AirClass | economy | executive
  deriving DecidableEq, Repr

def AirClass.rank : AirClass → Nat | .economy => 0 | .executive => 1

/-- Source: DL 106/1998 [corpo] art. 25 n.º 3 (vigor 2012-01-01). Air: executive class only on flights over four
hours (minutes > 240) for i)–iv) (a head of mission only on trips from or to the post); economy otherwise. -/
def airClass (t : Traveller) (minutes : Nat) (fromOrToPost : Bool) : AirClass :=
  if 240 < minutes &&
     (t.governmentOrCabinet || (t.headOfMission && fromOrToPost) || t.topManagement1stGrade ||
      t.accompaniesSovereignOrgans)
  then .executive else .economy

theorem short_flight_economy (t : Traveller) (m : Nat) (p : Bool) (h : m ≤ 240) :
    airClass t m p = .economy := by
  unfold airClass; simp; omega

/-- Source: DL 106/1998 [corpo] art. 25 n.º 6 (vigor 2012-01-01). Exceptional upgrade by ministerial despacho on a
reasoned proposal. -/
def upgradeRail (c : RailClass) (exceptional despacho : Bool) : RailClass :=
  if exceptional && despacho then .first else c

def upgradeAir (c : AirClass) (exceptional despacho : Bool) : AirClass :=
  if exceptional && despacho then .executive else c

/-- Source: DL 106/1998 [corpo] art. 25 n.º 7 (vigor 2012-01-01). In public-service missions everyone travels in the
class of the highest category among the members. -/
def missionRailClass (ms : List Traveller) : RailClass :=
  if ms.any (fun t => railClass t == .first) then .first else .second

def missionAirClass (ms : List Traveller) (minutes : Nat) (fromOrToPost : Bool) : AirClass :=
  if ms.any (fun t => airClass t minutes fromOrToPost == .executive) then .executive else .economy

/-- Source: DL 106/1998 [corpo] art. 25 n.º 5 (vigor 2012-01-01). A spouse or family member with a
legal right to transport travels in the same class as the official, whatever the transport (`Classe`
is `RailClass` or `AirClass`). -/
def familyClass {Classe : Type} (official : Classe) (entitledToTransport : Bool) : Option Classe :=
  if entitledToTransport then some official else none

theorem mission_rail_not_below (ms : List Traveller) (t : Traveller) (h : t ∈ ms) :
    (railClass t).rank ≤ (missionRailClass ms).rank := by
  unfold missionRailClass
  cases hc : railClass t
  · simp [RailClass.rank]
  · have : ms.any (fun t => railClass t == .first) = true := List.any_eq_true.2 ⟨t, h, by simp [hc]⟩
    simp [this, RailClass.rank]

/-! ## Art. 30, 35, 36: deadlines -/

/-- Source: DL 106/1998 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Last day for the carriers to send
their accounts: 60 days after the end of the month concerned. -/
def accountsDeadline (y m : Nat) : Date :=
  fimDoPrazo ⟨y, m, Date.daysInMonth y m⟩ 60

/-- Source: DL 106/1998 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Accounts for transport requisitioned in the last two
months of the year may be paid in the following year from that year's budget. -/
def payableNextYear (m : Nat) : Bool := m == 11 || m == 12

/-- The accounts of September 2026: the 60 days end on Sunday, 29 November, and pass to Monday. -/
example : accountsDeadline 2024 12 = ⟨2025, 3, 1⟩ ∧ accountsDeadline 2026 9 = ⟨2026, 11, 30⟩ := by
  decide +kernel

/-- Source: DL 106/1998 [corpo] art. 35 (vigor 1900-01-01). Allowances are paid at the latest 30
days after the documents are presented. -/
def paymentDeadline (presented : Date) : Date := fimDoPrazo presented 30

/-- Documents presented on 2 January 2026: 1 February is a Sunday. -/
example : paymentDeadline ⟨2026, 1, 2⟩ = ⟨2026, 2, 2⟩ := by
  decide +kernel

/-- Source: DL 106/1998 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Advances cover at most 30 days per authorization
(renewable). -/
def advanceAuthorizable (days : Nat) (directorAuthorizes : Bool) : Bool :=
  directorAuthorizes && days ≤ 30

/-- Source: DL 106/1998 [corpo] art. 36 n.º 2 (vigor 1900-01-01). On the day `hoje`, may a further
advance be authorized? Not once the 10 working days after the return have ended, while the accounts
are missing. `returned` is `none` during the trip. -/
def furtherAdvanceAllowed (hoje : Date) (returned accountsRendered : Option Date) : Bool :=
  !(returned.any fun r => decide (fimDiasUteis r 10 < hoje)) ||
    accountsRendered.any fun d => decide (d ≤ hoje)

/-- Return on Monday, 2 March 2026, and no accounts: a new advance is possible until 16 March and
refused from the 17th. Accounts of the 18th, already late, make it possible again on that day. -/
example : [4, 16, 17].map (fun d => furtherAdvanceAllowed ⟨2026, 3, d⟩ (some ⟨2026, 3, 2⟩) none) =
      [true, true, false] ∧
    [17, 18].map (fun d => furtherAdvanceAllowed ⟨2026, 3, d⟩ (some ⟨2026, 3, 2⟩)
      (some ⟨2026, 3, 18⟩)) = [false, true] ∧
    furtherAdvanceAllowed ⟨2026, 3, 4⟩ none none = true := by
  decide +kernel

/-- Source: DL 106/1998 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Officials travelling on public service have a right
to an advance of allowances and transport; n.º 2 bounds its form. -/
def advanceDue (onPublicService : Bool) (days : Nat) (directorAuthorizes : Bool) (previousOk : Bool) : Bool :=
  onPublicService && advanceAuthorizable days directorAuthorizes && previousOk

end Law.Acts.DL_106_1998.P007
