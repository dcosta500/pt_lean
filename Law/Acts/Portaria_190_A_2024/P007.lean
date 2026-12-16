import Law.Common
import Law.Eleicoes.Hondt

/-!
# Portaria 190-A/2024 — Electoral Regulation of the Casa do Douro, batch 007

## Articles formalized
* [decreto] art. 5 (indication of cooperative / associative delegates by the 5th working day after the election).
* [anexo] art. 4 (electoral rolls: circle of inscription by largest production, tie-breaks, consultation and
  complaint window 47th–42nd working day, definitive rolls by the 39th day).
* [anexo] art. 6 (provisional publication of lists, challenge, regularity check, cure period, definitive admission).
* [anexo] art. 7 (polling stations: 7th / 6th / 5th working-day steps, three-member table, eligibility of
  table members, 48-hour posting).
* [anexo] art. 8 (opening hours 9–17, minutes sent by the end of the next working day).
* [anexo] art. 9 (general count by the 5th working day after the election, results published the same day).
* [anexo] art. 10 (municipal delegates: D'Hondt per circle, seat map, conditional "+ 1" seat, ≥ 25 proponents,
  one list per elector, list composition).
* [anexo] art. 11 (board: complete lists, ≥ 2 substitutes, 200–300 proponents, absolute majority, run-off two
  weeks later between the two most voted lists).
* [anexo] art. 12 (first meeting of the council within 10 working days of publication of results).

## Modelling choices and readings
* Working days: an abstract calendar `Cal` = strictly increasing enumeration `bd` of the day numbers
  (`Date.toDays`) of the working days (holidays are whatever the caller leaves out). "k-th working day before the
  election" is `bd (n + 1 - k)` where `bd n` is the last working day strictly before the election day; "k-th
  working day after" is `bd (m + k)` where `bd m` is the last working day on or before the reference day.
  `weekdayCal` is the Monday–Friday instance (no holidays) used for concrete cases.
* Hours: the end of day `d` is hour `24 * (d + 1)`; "24 horas" / "72 horas" / "48 horas" are continuous hours.
* Art. 4 n.º 4: the area / domicile tie-breaks are applied among the circles tied on production (reading A,
  `circleA`); the literal alternative applies the area criterion over all circles (reading B, `circleB`).
  `circle_readings_differ` shows they part. A tie between three or more circles is handled like a two-way tie
  ("com as necessárias adaptações", n.º 5; n.º 6 lets the commission set supplementary criteria).
* Art. 7 n.º 5 "não podem ser candidatos por nenhuma lista e residir no círculo": read as two separate bars
  (`mesaEligible`); the literal conjunctive reading (bar only when both hold) is `mesaEligibleLiteral`, and
  `mesa_readings_differ` gives exactly the cases where they part. Kept as a note, not a finding: the separate-bars
  reading is the natural one.
* Art. 10 n.º 1: seats are computed with `Law.Eleicoes.Hondt.seatsL`; its tie-break between equal quotients is
  that module's own and is not stated in this Portaria.
* Art. 11 n.º 3/6: "votos expressos" = votes cast for lists (blank / void votes not counted, a reading).
  "no mesmo dia da segunda semana seguinte" = 14 days later.
* Judgment calls (supplementary criteria, decisions on complaints, "reconhecido mérito e idoneidade") are inputs.

## Findings
1. Art. 6 n.º 1 / n.º 2: lists are published as provisionally admitted on the 19th working day before the
   election, but the challenge against "as listas provisoriamente admitidas" must be filed by the 23rd working day
   before — four working days before they are published (`impugnation_closes_before_publication`). With the
   delivery window of [anexo] art. 5 n.º 1 (38th–29th working day) the whole challenge window lies between delivery
   and publication, so no elector can see the provisionally admitted lists before the challenge period ends.
2. Art. 6 n.º 4 / n.º 5: the commission checks regularity until the 10th working day before; notification
   follows within 24 h of the end of that period and the representative has 72 h to cure; but definitive admission
   and posting must happen by the 8th working day before. Whenever the 10th–8th working days are three
   consecutive calendar days (e.g. Mon–Wed in a plain week) the cure period still runs when the definitive
   decision is due, even with notification at the very end of the check period (`cure_overruns_definitive`,
   `weekday_cure_overrun_iff`, `cure_overrun_example`).
3. Art. 10 n.º 6 vs [anexo] art. 5 n.º 2: art. 10 n.º 6 requires substitutes "em número igual ao de candidatos
   efetivos, num máximo de três" (= min(effectives, 3)); art. 5 n.º 2 requires "candidatos suplentes em número de
   três" for every list. Both can hold only when the circle elects ≥ 3 (`substitutes_conflict_iff`); in the seat map
   8 of the 17 circles elect 1 or 2 delegates (`circles_below_three`). Lex specialis (art. 10 for the council) would
   resolve it in favour of art. 10 n.º 6.

## Notes (not findings)
* Art. 9 n.º 1 refers to appeals "apresentados nos termos do n.º 4 do artigo anterior"; appeals are in art. 8
  n.º 3 (n.º 4 is the minutes). Harmless: art. 8 n.º 3 itself says they are decided at the general count.
* Art. 6 n.º 4 says "suprimi-las" (suppress) for "supri-las" (cure); drafting slip.
* Art. 4 n.º 11 counts "39.º dia" (calendar) while the rest counts working days; the complaint window still always
  ends before it (`complaints_before_definitive`).
* Art. 11 n.º 2 (≥ 2 substitutes for the board) is compatible with [anexo] art. 5 n.º 2 (three).
* Art. 11 n.º 6: a tie for second place, or a tie in the run-off, is not resolved by the text.
* Left out: art. 4 n.º 7 (roll entries: NIF, name, alphabetical), art. 7 n.º 1 grouping of rolls, art. 8 n.º 2
  ("de imediato"), art. 12 n.º 2 (election of the council's table under the Estatutos) — no decidable content.
-/

namespace Law.Acts.Portaria_190_A_2024.P007

open Law

/-! ## Working-day calendar -/

/-- A working-day calendar: `bd i` is the day number (`Date.toDays`) of the `i`-th working day. -/
structure Cal where
  bd : Nat → Nat
  mono : ∀ i, bd i < bd (i + 1)

theorem Cal.lt_of_lt (c : Cal) {i j : Nat} (h : i < j) : c.bd i < c.bd j := by
  induction j with
  | zero => omega
  | succ j ih =>
    have := c.mono j
    by_cases hij : i = j
    · subst hij; exact this
    · have := ih (by omega); omega

theorem Cal.add_le (c : Cal) (i : Nat) : ∀ k, c.bd i + k ≤ c.bd (i + k)
  | 0 => Nat.le_refl _
  | k + 1 => by
    have := Cal.add_le c i k; have := c.mono (i + k)
    show c.bd i + (k + 1) ≤ c.bd (i + k + 1); omega

/-- `k`-th working day before an election, `bd n` being the last working day strictly before it. -/
def before (c : Cal) (n k : Nat) : Nat := c.bd (n + 1 - k)

/-- `k`-th working day after a reference day, `bd m` being the last working day on or before it. -/
def after (c : Cal) (m k : Nat) : Nat := c.bd (m + k)

/-- Monday–Friday calendar without holidays (`toDays ≡ 5 mod 7` is a Monday). -/
def weekdayCal : Cal where
  bd i := 5 + 7 * (i / 5) + i % 5
  mono := by intro i; omega

/-- Hour (counted from day 0) at which day `d` ends. -/
def endHour (d : Nat) : Nat := 24 * (d + 1)

/-! ## [decreto] art. 5 — cooperative and associative delegates -/

/-- Source: Portaria 190-A/2024 [decreto] art. 4 n.º 1 (vigor 2024-10-22). Date of the first election. -/
def firstElection : Date := ⟨2024, 12, 21⟩

/-- Source: Portaria 190-A/2024 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Collective associates must indicate
their cooperative / associative delegate in writing by the 5th working day after the election date (decreto art. 4
n.º 1); `m` locates the election day in the calendar; n.º 2: the council's table then checks conformity
(`tableVerified`). -/
def delegateIndicationValid (c : Cal) (m : Nat) (inWriting tableVerified : Bool) (day : Nat) : Bool :=
  inWriting && decide (day ≤ after c m 5) && tableVerified

/-! ## [anexo] art. 4 — electoral rolls -/

/-- A vineyard holding of an elector in one circle: production declared to the IVDP in the campaign of the
previous calendar year (n.º 3), and vineyard area. -/
structure Holding where
  circle : Nat
  prod : Nat
  area : Nat
  deriving Repr, DecidableEq

def maxOf (f : Holding → Nat) (hs : List Holding) : Nat := hs.foldl (fun a h => max a (f h)) 0

/-- Pick by `f`; if a unique holding is maximal, its circle; otherwise `none`. -/
def uniqueMax (f : Holding → Nat) (hs : List Holding) : Option Nat :=
  match hs.filter (fun h => f h == maxOf f hs) with
  | [h] => some h.circle
  | _ => none

/-- Source: Portaria 190-A/2024 [anexo] art. 4 n.º 2–4 (vigor 1900-01-01). Circle of inscription: largest
production; on a production tie (or no declared production: all at 0) the largest vineyard area among the tied
circles; on an area tie, the circle of the seat / fiscal domicile (reading A). -/
def circleA (hs : List Holding) (domicile : Nat) : Nat :=
  let top := hs.filter (fun h => h.prod == maxOf Holding.prod hs)
  match top with
  | [h] => h.circle
  | _ => (uniqueMax Holding.area top).getD domicile

/-- Source: Portaria 190-A/2024 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Literal alternative: on a production
tie the largest area over all circles of the elector decides (reading B). -/
def circleB (hs : List Holding) (domicile : Nat) : Nat :=
  let top := hs.filter (fun h => h.prod == maxOf Holding.prod hs)
  match top with
  | [h] => h.circle
  | _ => (uniqueMax Holding.area hs).getD domicile

/-- Equal production in circles 1 and 2, but the largest vineyard is in circle 3 (lower production). -/
theorem circle_readings_differ :
    circleA [⟨1, 100, 5⟩, ⟨2, 100, 6⟩, ⟨3, 50, 9⟩] 0 = 2 ∧
    circleB [⟨1, 100, 5⟩, ⟨2, 100, 6⟩, ⟨3, 50, 9⟩] 0 = 3 := by decide

/-- No declared production: area decides, then domicile; both readings agree. -/
example : circleA [⟨1, 0, 5⟩, ⟨2, 0, 5⟩] 7 = 7 ∧ circleA [⟨1, 0, 5⟩, ⟨2, 0, 6⟩] 7 = 2 := by decide

/-- Source: Portaria 190-A/2024 [anexo] art. 4 n.º 5 (vigor 1900-01-01). No elector may be inscribed in a
parish outside the circle he belongs to. -/
def parishInscriptionValid (parishCircle electorCircle : Nat) : Bool := parishCircle == electorCircle

/-- Source: Portaria 190-A/2024 [anexo] art. 4 n.º 8, 10 (vigor 1900-01-01). Provisional rolls are open for
consultation, and complaints received, between the 47th and the 42nd working day before the election. -/
def complaintWindow (c : Cal) (n day : Nat) : Bool :=
  decide (before c n 47 ≤ day) && decide (day ≤ before c n 42)

/-- Source: Portaria 190-A/2024 [anexo] art. 4 n.º 11 (vigor 1900-01-01). Rolls become definitive by the 39th
(calendar) day before the election day `E`. -/
def definitiveRollsTimely (E day : Nat) : Bool := decide (day + 39 ≤ E)

/-- The complaint window always closes at least 42 calendar days before the election, hence before the
definitive-rolls deadline of n.º 11. -/
theorem complaints_before_definitive (c : Cal) (n E : Nat) (hn : 41 ≤ n) (hE : c.bd n < E) :
    before c n 42 + 42 ≤ E := by
  have := Cal.add_le c (n + 1 - 42) 41
  have h : n + 1 - 42 + 41 = n := by omega
  rw [h] at this
  unfold before; omega

/-! ## [anexo] art. 6 — admission, challenge and posting of lists -/

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 1 (vigor 2024-12-07). Publication of provisionally admitted
lists on the 19th working day before the election. -/
def publicationDay (c : Cal) (n : Nat) : Nat := before c n 19

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 2 (vigor 2024-12-07). A written, specified challenge by an
identified elector is timely if filed by the 23rd working day before the election. -/
def challengeTimely (c : Cal) (n : Nat) (identified inWriting specified : Bool) (day : Nat) : Bool :=
  identified && inWriting && specified && decide (day ≤ before c n 23)

/-- Finding 1: the challenge deadline (23rd working day before) falls before the publication of the lists to
be challenged (19th working day before), in every calendar. -/
theorem impugnation_closes_before_publication (c : Cal) (n : Nat) (hn : 22 ≤ n) (identified inWriting specified : Bool)
    (day : Nat) (h : challengeTimely c n identified inWriting specified day = true) :
    day < publicationDay c n := by
  simp only [challengeTimely, Bool.and_eq_true, decide_eq_true_eq] at h
  have := Cal.lt_of_lt c (i := n + 1 - 23) (j := n + 1 - 19) (by omega)
  unfold publicationDay before at *; omega

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 3 (vigor 2024-12-07). End (hour) of the regularity-check
period: the 10th working day before the election. -/
def regularityEnd (c : Cal) (n : Nat) : Nat := endHour (before c n 10)

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 4 (vigor 2024-12-07). Notification at hour `t` must come
within 24 hours after the end of the check period; the list is finally rejected unless cured within 72 hours. -/
def notificationTimely (c : Cal) (n t : Nat) : Bool :=
  decide (regularityEnd c n ≤ t) && decide (t ≤ regularityEnd c n + 24)

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 4 (vigor 2024-12-07). End of the 72-hour cure period. -/
def cureEnd (t : Nat) : Nat := t + 72

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 4 (vigor 2024-12-07). Irregular list survives iff cured
(at hour `cureHour`) within 72 hours of notification. -/
def listSurvivesIrregularity (notifiedAt : Nat) (cureHour : Option Nat) : Bool :=
  match cureHour with
  | some h => decide (h ≤ cureEnd notifiedAt)
  | none => false

/-- Source: Portaria 190-A/2024 [anexo] art. 6 n.º 5 (vigor 2024-12-07). Definitive admission, posting and
notification by the end of the 8th working day before the election. -/
def definitiveEnd (c : Cal) (n : Nat) : Nat := endHour (before c n 8)

/-- Finding 2: when the 10th and 8th working days before are two calendar days apart, every permitted
notification leaves the cure period running past the deadline for the definitive decision. -/
theorem cure_overruns_definitive (c : Cal) (n : Nat)
    (h3 : c.bd (n + 1 - 8) ≤ c.bd (n + 1 - 10) + 2) (t : Nat) (ht : notificationTimely c n t = true) :
    definitiveEnd c n < cureEnd t := by
  simp only [notificationTimely, Bool.and_eq_true, decide_eq_true_eq] at ht
  unfold definitiveEnd cureEnd regularityEnd endHour before at *; omega

/-- In a Monday–Friday calendar the gap condition holds exactly when the 10th working day before is a
Monday, Tuesday or Wednesday. -/
theorem weekday_cure_overrun_iff (j : Nat) :
    weekdayCal.bd (j + 2) ≤ weekdayCal.bd j + 2 ↔ j % 5 ≤ 2 := by
  simp only [weekdayCal]; omega

/-- Concrete case (weekday calendar, 10th working day before = a Monday). -/
theorem cure_overrun_example :
    ∀ t, notificationTimely weekdayCal 9 t = true → definitiveEnd weekdayCal 9 < cureEnd t :=
  cure_overruns_definitive weekdayCal 9 (by decide)

/-! ## [anexo] art. 7 — polling-station tables -/

/-- Source: Portaria 190-A/2024 [anexo] art. 7 n.º 2, 3, 6, 7 (vigor 2024-12-07). Deadlines (working days
before the election): locations, rolls and table appointments by the 7th; list delegates indicated by the 6th;
materials (incl. delegates' names) sent to table presidents by the 5th. -/
structure Art7Days where
  locationsAndTables : Nat
  delegatesIndicated : Nat
  materialsSent : Nat

def art7Timely (c : Cal) (n : Nat) (d : Art7Days) : Bool :=
  decide (d.locationsAndTables ≤ before c n 7) && decide (d.delegatesIndicated ≤ before c n 6) &&
    decide (d.materialsSent ≤ before c n 5)

/-- The chain art. 6 n.º 5 (8th) → art. 7 n.º 2/3 (7th) → n.º 6 (6th) → n.º 7 (5th) is strictly ordered, so the
delegates' names are due before the materials that must contain them. -/
theorem deadlines_chain (c : Cal) (n : Nat) (hn : 7 ≤ n) :
    before c n 8 < before c n 7 ∧ before c n 7 < before c n 6 ∧ before c n 6 < before c n 5 := by
  unfold before
  exact ⟨Cal.lt_of_lt c (by omega), Cal.lt_of_lt c (by omega), Cal.lt_of_lt c (by omega)⟩

/-- Source: Portaria 190-A/2024 [anexo] art. 7 n.º 3 (vigor 2024-12-07). A table: president and two members,
one of whom is secretary. -/
structure Mesa where
  presidente : Nat
  vogal1 : Nat
  vogal2 : Nat
  secretaryIsVogal1 : Bool

def mesaWellFormed (m : Mesa) : Bool :=
  m.presidente != m.vogal1 && m.presidente != m.vogal2 && m.vogal1 != m.vogal2

/-- Source: Portaria 190-A/2024 [anexo] art. 7 n.º 4, 5 (vigor 2024-12-07). Table member: an associate or a
person of recognised merit, not a candidate on any list and not resident in the assembly's circle (two bars). -/
def mesaEligible (associate meritAndProbity candidate residentInCircle : Bool) : Bool :=
  (associate || meritAndProbity) && !candidate && !residentInCircle

/-- Source: Portaria 190-A/2024 [anexo] art. 7 n.º 5 (vigor 2024-12-07). Literal conjunctive reading: barred
only if both a candidate and resident. -/
def mesaEligibleLiteral (associate meritAndProbity candidate residentInCircle : Bool) : Bool :=
  (associate || meritAndProbity) && !(candidate && residentInCircle)

theorem mesa_readings_differ (a m c r : Bool) :
    mesaEligible a m c r ≠ mesaEligibleLiteral a m c r ↔ (a || m) = true ∧ (c != r) = true := by
  cases a <;> cases m <;> cases c <;> cases r <;> decide

/-- Source: Portaria 190-A/2024 [anexo] art. 7 n.º 8 (vigor 2024-12-07). The table president posts the lists at
least 48 hours in advance (posting hour `h`; voting opens at 9h on election day `E`, art. 8 n.º 1). -/
def postingTimely (h E : Nat) : Bool := decide (h + 48 ≤ 24 * E + 9)

/-! ## [anexo] art. 8 and 9 — voting and count -/

/-- Source: Portaria 190-A/2024 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Polling stations are open from 9:00
to 17:00 (`minute` of the day). -/
def pollingOpen (minute : Nat) : Bool := decide (9 * 60 ≤ minute) && decide (minute < 17 * 60)

/-- Source: Portaria 190-A/2024 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Minutes and ballots sent to the
commission by the end of the next working day after the election (`bd m` = last working day ≤ election day). -/
def minutesTimely (c : Cal) (m day : Nat) : Bool := decide (day ≤ after c m 1)

/-- Source: Portaria 190-A/2024 [anexo] art. 9 n.º 1, 2 (vigor 1900-01-01). General count (after deciding the
appeals of art. 8 n.º 3) by the 5th working day after the election; results published the same day. -/
def countTimely (c : Cal) (m countDay publishDay : Nat) (appealsDecided : Bool) : Bool :=
  appealsDecided && decide (countDay ≤ after c m 5) && decide (publishDay = countDay)

/-- Source: Portaria 190-A/2024 [anexo] art. 8 n.º 3 (vigor 1900-01-01). An appeal against a table's act is
decided at the general count. -/
def appealDecisionDay (countDay : Nat) : Nat := countDay

theorem minutes_before_count (c : Cal) (m : Nat) : after c m 1 < after c m 5 := by
  unfold after; exact Cal.lt_of_lt c (by omega)

/-! ## [anexo] art. 10 — regional council of winegrowers -/

/-- Source: Portaria 190-A/2024 [anexo] art. 10 n.º 2, 3 (vigor 1900-01-01). Seat map (anexo): circle, number
of municipal delegates, conditional "+ 1" seat. -/
def seatMap : List (String × Nat × Bool) :=
  [("Alijó", 7, false), ("Armamar", 2, false), ("Carrazeda de Ansiães", 2, false),
   ("Freixo de Espada à Cinta", 1, false), ("Lamego", 5, false), ("Meda", 1, false),
   ("Mesão Frio", 2, false), ("Moncorvo", 1, false), ("Murça", 3, false), ("Peso da Régua", 5, false),
   ("São João da Pesqueira", 5, false), ("Sabrosa", 3, false), ("Santa Marta de Penaguião", 5, false),
   ("Tabuaço", 2, false), ("Vila Flor", 1, false), ("Vila Nova de Foz Côa", 3, false), ("Vila Real", 3, true)]

/-- Source: Portaria 190-A/2024 [anexo] art. 10 n.º 2, 3 (vigor 1900-01-01). Seats to fill in a circle; the
conditional seat counts when the situation of Estatutos art. 14 n.º 2 occurs (`conditionMet`). -/
def seatsToFill (seats : Nat) (conditional conditionMet : Bool) : Nat :=
  seats + (if conditional && conditionMet then 1 else 0)

theorem seatMap_total :
    (seatMap.map (fun e => seatsToFill e.2.1 e.2.2 false)).foldl (· + ·) 0 = 51 ∧
    (seatMap.map (fun e => seatsToFill e.2.1 e.2.2 true)).foldl (· + ·) 0 = 52 := by decide

/-- Source: Portaria 190-A/2024 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Proportional representation, highest
average (D'Hondt) per circle: seats of each list given its votes. -/
def councilSeats (votes : List Nat) (seats : Nat) (conditional conditionMet : Bool) : List Nat :=
  Law.Eleicoes.Hondt.seatsL votes (seatsToFill seats conditional conditionMet)

example : councilSeats [500, 300, 100] 5 false false = [3, 2, 0] := by decide +kernel

/-- Source: Portaria 190-A/2024 [anexo] art. 10 n.º 4, 5 (vigor 1900-01-01). A council list needs ≥ 25
proponents among individual associates inscribed in the circle; each elector subscribes / joins at most one list,
in his own circle. -/
def councilProponentsValid (proponentsInCircle : Nat) : Bool := decide (25 ≤ proponentsInCircle)

def electorSubscriptionValid (listsSubscribedOrJoined : Nat) (sameCircle : Bool) : Bool :=
  decide (listsSubscribedOrJoined ≤ 1) && (listsSubscribedOrJoined == 0 || sameCircle)

/-- Source: Portaria 190-A/2024 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Effectives = seats to fill (incl. the
conditional seat); substitutes = effectives, at most three. -/
def councilListComposition (toFill effectives substitutes : Nat) : Bool :=
  effectives == toFill && substitutes == min effectives 3

/-- Source: Portaria 190-A/2024 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Every list: effectives equal to the
mandates to fill, and three substitutes. -/
def art5Composition (toFill effectives substitutes : Nat) : Bool :=
  effectives == toFill && substitutes == 3

/-- Finding 3: a council list can satisfy both art. 10 n.º 6 and art. 5 n.º 2 only when ≥ 3 seats are filled. -/
theorem substitutes_conflict_iff (toFill : Nat) :
    (∃ e s, councilListComposition toFill e s = true ∧ art5Composition toFill e s = true) ↔ 3 ≤ toFill := by
  constructor
  · rintro ⟨e, s, h1, h2⟩
    simp only [councilListComposition, art5Composition, Bool.and_eq_true, beq_iff_eq] at h1 h2
    omega
  · intro h
    have hm : min toFill 3 = 3 := by omega
    refine ⟨toFill, 3, ?_, ?_⟩ <;> simp [councilListComposition, art5Composition, hm]

theorem circles_below_three : (seatMap.filter (fun e => e.2.1 < 3)).length = 8 := by decide

/-! ## [anexo] art. 11 — board -/

/-- Source: Portaria 190-A/2024 [anexo] art. 11 n.º 1, 2, 4 (vigor 1900-01-01). A board list: complete, with
the office of each candidate, at least two substitutes, 200 to 300 proponents among inscribed individual
associates. -/
def boardListValid (complete officesSpecified : Bool) (substitutes proponents : Nat) : Bool :=
  complete && officesSpecified && decide (2 ≤ substitutes) && decide (200 ≤ proponents) &&
    decide (proponents ≤ 300)

/-- Outcome of the board election. -/
inductive BoardOutcome
  | elected (list : Nat)
  | runoff
  deriving DecidableEq, Repr

/-- Source: Portaria 190-A/2024 [anexo] art. 11 n.º 3, 6 (vigor 1900-01-01). A list with an absolute majority
of the votes cast is elected; otherwise a run-off between the two most voted lists. -/
def boardFirstRound (votes : List Nat) : BoardOutcome :=
  let total := votes.foldl (· + ·) 0
  match (List.range votes.length).find? (fun i => decide (total < 2 * votes.getD i 0)) with
  | some i => .elected i
  | none => .runoff

example : boardFirstRound [60, 30, 10] = .elected 0 ∧ boardFirstRound [50, 30, 20] = .runoff := by decide

/-- Two lists cannot both hold an absolute majority of the same votes. -/
theorem absolute_majority_unique (total a b : Nat) (hsum : a + b ≤ total) :
    ¬ (total < 2 * a ∧ total < 2 * b) := by omega

/-- Source: Portaria 190-A/2024 [anexo] art. 11 n.º 6 (vigor 1900-01-01). The run-off takes place on the same
weekday of the second following week (14 days later), same places and hours. -/
def runoffDate (election : Date) : Date := election.addDays 14

example : runoffDate firstElection = ⟨2025, 1, 4⟩ ∧ (runoffDate firstElection).weekday = firstElection.weekday := by
  decide +kernel

/-! ## [anexo] art. 12 — installation -/

/-- Source: Portaria 190-A/2024 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The commission fixes the first
meeting of the council within 10 working days of the publication of results (`bd m` = last working day on or before
publication); at it the board takes office (n.º 2). -/
def firstMeetingTimely (c : Cal) (m day publication : Nat) : Bool :=
  decide (publication ≤ day) && decide (day ≤ after c m 10)

end Law.Acts.Portaria_190_A_2024.P007
