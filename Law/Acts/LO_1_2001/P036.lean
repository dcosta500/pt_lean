import Law.Common
import Law.Prazos.Counting

/-!
# LO 1/2001 (eleições dos titulares dos órgãos das autarquias locais), arts. 219 to 234 (selection)

## Articles formalized (LO 1/2001 [anexo])
* art. 219 (coima for breaching the duty of dispensa de funções), art. 220 (mandate length, intercalary completion),
* art. 222 (intercalary elections: 60 days, blackout windows of six months), art. 225 (installation deadlines),
* art. 226 (certidões in three days), art. 228 (25% reduction of day-deadlines, rounded up),
* art. 229 (continuous deadlines, closing hour of services, court office hours),
* art. 234 (communication of the elected, 30 days).

## Modelling choices and readings
* Art. 219: 100000$00 to 500000$00 is kept in escudos (no conversion to euros is stated in the text); bounds inclusive;
  the coima applies only when no other sanction is specially provided (Bool input).
* Art. 220 n.º 1: "ressalvado o disposto no artigo 235.º" is a Bool input (`art235Applies`); then the four years are not decided here.
* Art. 222 n.º 1: "dentro dos 60 dias posteriores" means the election day is at most 60 days after the fact; n.º 3 blackout:
  an election day is excluded when it lies in the closed interval six months before the end of the term for general elections
  up to that end, or after the general election up to six months later (inclusive). Months are calendar months, day clamped.
* Art. 225: "nos cinco dias subsequentes" / "até ao 20.º dia posterior" are on time when at most 5 / 20 days after the apuramento.
* Art. 228: "reduzidos em 25%, com arredondamento para a unidade superior" is read as: the reduced deadline is 75% of the
  original, rounded up (`ceil(3n/4)`). The other reading (reduction of 25% rounded up, i.e. deadline `n - ceil(n/4)`) is `reducedDeadlineAlt`.
* Art. 229 n.º 2: an act is on time on the last day when done up to the closing minute of the services.
* Art. 229 n.º 1 does not say what happens when the service is closed on the last day.
  - For an act that is not in court the end does not move (`deadlineLastDay`).
  - For an act in court it moves to the next day on which the court is open
    (`courtDeadlineLastDay`). This is a reading, the same as in batches 031 to 033: art. 231 applies
    to those acts the Código de Processo Civil except art. 139 n.os 4 and 5, and so also art. 138
    n.º 2. The alternative is that art. 229 is complete and nothing moves (`court_open_every_day`).
* Periods of 24, 48 or 72 hours for an act in court are not in this batch. Batches 031 to 033 count
  them hour by hour, and move an end with the court closed to its next opening, by the settled case
  law of the Tribunal Constitucional: Acórdão 444/2005
  (https://www.tribunalconstitucional.pt/tc/acordaos/20050444.html), which cites earlier rulings,
  and Acórdãos 486/2017 and 491/2017, for which art. 229 n.º 2 does not apply to them. The
  alternative is that they end when the court closes on the first, second or third day (n.º 2).

## Findings
None.

## Left out
* Art. 220 n.º 1 dissolution cases and art. 235; competence rules in arts. 222 n.º 2, 225 n.º 1 (who convokes).
-/

namespace Law.Acts.LO_1_2001.P036

open Law

/-- Add `k` calendar months to a date, clamping the day to the month length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months from a date, clamping the day to the month length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.y * 12 + (t.m - 1)) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Whole days from `a` to `b` (positive when `a` is before `b`). -/
def daysBetween (a b : Date) : Int := (b.toDays : Int) - (a.toDays : Int)

/-! ## Art. 219 -/

/-- Source: LO 1/2001 [anexo] art. 219 (vigor 1900-01-01). Coima in escudos (100000 to 500000) for breaching the duty of dispensa; None if another sanction is specially provided. -/
def art219CoimaBounds (otherSanctionProvided : Bool) : Option (Nat × Nat) :=
  if otherSanctionProvided then none else some (100000, 500000)

/-- Source: LO 1/2001 [anexo] art. 219 (vigor 1900-01-01). A coima amount (escudos) is lawful for the breach when within the inclusive frame and no other sanction is specially provided. -/
def art219CoimaValid (otherSanctionProvided : Bool) (amount : Nat) : Bool :=
  match art219CoimaBounds otherSanctionProvided with
  | none => false
  | some (lo, hi) => decide (lo ≤ amount ∧ amount ≤ hi)

/-! ## Art. 220 -/

/-- Source: LO 1/2001 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Four-year mandate: end date is the start plus four years (None when art. 235 is ressalvado, not decided here). -/
def mandateEnd (start : Date) (art235Applies : Bool) : Option Date :=
  if art235Applies then none else some (addMonths start 48)

/-- Source: LO 1/2001 [anexo] art. 220 n.º 2 (vigor 1900-01-01). After dissolution, the organ elected in intercalary elections completes the previous mandate: same end date. -/
def mandateEndAfterDissolution (previousEnd : Date) : Date := previousEnd

/-! ## Art. 222 -/

/-- Source: LO 1/2001 [anexo] art. 222 n.º 1 (vigor 2011-12-01). Intercalary election day is within 60 days after the fact (and not before it); a special provision may displace it. -/
def intercalaryWithin60 (fact electionDay : Date) (specialProvision : Bool) : Bool :=
  specialProvision || (decide (0 ≤ daysBetween fact electionDay) && decide (daysBetween fact electionDay ≤ 60))

/-- Source: LO 1/2001 [anexo] art. 222 n.º 3 (vigor 2011-12-01). Blackout: no intercalary election in the six months before the end of the term for general elections nor in the six months after them. -/
def intercalaryBlackout (termEnd generalElection day : Date) : Bool :=
  (decide (subMonths termEnd 6 ≤ day) && decide (day ≤ termEnd))
  || (decide (generalElection < day) && decide (day ≤ addMonths generalElection 6))

/-- Source: LO 1/2001 [anexo] art. 222 n.º 1 and 3 (vigor 2011-12-01). An intercalary election day is admissible when within the 60 days (or special provision) and outside the blackout. -/
def intercalaryDayAdmissible (fact day termEnd generalElection : Date) (specialProvision : Bool) : Bool :=
  intercalaryWithin60 fact day specialProvision && !intercalaryBlackout termEnd generalElection day

/-! ## Art. 225 -/

/-- Source: LO 1/2001 [anexo] art. 225 n.º 1 (vigor 1900-01-01). Convocation of the elected candidates within five days following the definitive apuramento. -/
def convocationOnTime (apuramento convocation : Date) : Bool :=
  decide (0 < daysBetween apuramento convocation) && decide (daysBetween apuramento convocation ≤ 5)

/-- Source: LO 1/2001 [anexo] art. 225 n.º 2 (vigor 1900-01-01). Installation of the organ up to the 20th day after the definitive apuramento (after the verification of identity and legitimacy). -/
def installationOnTime (apuramento installation : Date) (verificationDone : Bool) : Bool :=
  verificationDone && decide (0 < daysBetween apuramento installation) && decide (daysBetween apuramento installation ≤ 20)

/-! ## Art. 226 -/

/-- Source: LO 1/2001 [anexo] art. 226 (vigor 1900-01-01). Certidões for candidature filing and for apuramento geral are issued on request within three days. -/
def certidaoOnTime (request issue : Date) : Bool :=
  decide (0 ≤ daysBetween request issue) && decide (daysBetween request issue ≤ 3)

/-! ## Art. 228 -/

/-- Source: LO 1/2001 [anexo] art. 228 (vigor 1900-01-01). Deadline in days for intercalary elections: 75% of the original, rounded up. -/
def reducedDeadline (n : Nat) : Nat := (3 * n + 3) / 4

/-- Source: LO 1/2001 [anexo] art. 228 (vigor 1900-01-01). Alternative reading: the 25% reduction itself is rounded up. -/
def reducedDeadlineAlt (n : Nat) : Nat := n - (n + 3) / 4

/-- Source: LO 1/2001 [anexo] art. 228 (vigor 1900-01-01). Deadline in force given whether the election is intercalary. -/
def effectiveDeadline (intercalary : Bool) (n : Nat) : Nat := if intercalary then reducedDeadline n else n

/-! ## Art. 229 -/

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01). Continuous deadlines: the last day
is the start plus the days, with no suspension. Only for acts that are not in court: for the others
see `courtDeadlineLastDay`. -/
def deadlineLastDay (start : Date) (days : Nat) : Date := start.addDays days

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1; LO 1/2001 [anexo] art. 231;
Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Last day of a deadline in days for an act in
court: if the court is closed on that day, the next one on which it is open (`courtOpen`, by day
number). -/
def courtDeadlineLastDay (courtOpen : Nat → Bool) (start : Date) (days : Nat) : Date :=
  Date.ofDays (Law.Prazos.roll courtOpen (start.toDays + days))

/-- The reading in which nothing moves is that of a court open every day. -/
theorem court_open_every_day (start : Date) (days : Nat) :
    courtDeadlineLastDay (fun _ => true) start days = deadlineLastDay start days := by
  simp only [courtDeadlineLastDay, deadlineLastDay, Date.addDays]
  rw [Law.Prazos.roll_self _ _ rfl]

/-- Five days from Monday 18 August 2025 end on Saturday the 23rd; for an act in court, on Monday
the 25th. -/
theorem court_deadline_moves_to_monday :
    deadlineLastDay ⟨2025, 8, 18⟩ 5 = ⟨2025, 8, 23⟩ ∧
      courtDeadlineLastDay Law.Prazos.pt.opn ⟨2025, 8, 18⟩ 5 = ⟨2025, 8, 25⟩ := by
  decide +kernel

/-- Source: LO 1/2001 [anexo] art. 229 n.º 2 (vigor 1900-01-01). Where public services intervene,
the deadline ends at the services' closing minute on the last day. Checks only the end of the
deadline, and is not for periods in hours for an act in court. -/
def actOnTime (lastDay actDay : Date) (actMinute closingMinute : Nat) : Bool :=
  decide (actDay < lastDay) || (decide (actDay = lastDay) && decide (actMinute ≤ closingMinute))

/-- Source: LO 1/2001 [anexo] art. 229 n.º 3 (vigor 1900-01-01). Court office hours (minutes since midnight): 9h30-12h30 and 14h-18h. -/
def courtOfficeOpen (minute : Nat) : Bool :=
  (decide (570 ≤ minute) && decide (minute ≤ 750)) || (decide (840 ≤ minute) && decide (minute ≤ 1080))

/-- Source: LO 1/2001 [anexo] art. 229 n.º 3 (vigor 1900-01-01). Closing minute of the court offices on the last day (18h). -/
def courtClosingMinute : Nat := 1080

/-! ## Art. 234 -/

/-- Source: LO 1/2001 [anexo] art. 234 n.º 1 (vigor 1900-01-01). The mayor sends the names of those elected to the STAPE within 30 days after the election. -/
def electedListOnTime (election sent : Date) : Bool :=
  decide (0 ≤ daysBetween election sent) && decide (daysBetween election sent ≤ 30)

/-- Source: LO 1/2001 [anexo] art. 234 n.º 2 (vigor 1900-01-01). Later changes in composition are communicated within 30 days after they occur. -/
def compositionChangeOnTime (change sent : Date) : Bool :=
  decide (0 ≤ daysBetween change sent) && decide (daysBetween change sent ≤ 30)

/-! ## Theorems -/

/-- The reduced deadline never exceeds the original and stays positive for a positive deadline. -/
theorem reducedDeadline_bounds (n : Nat) (h : 0 < n) : reducedDeadline n ≤ n ∧ 0 < reducedDeadline n := by
  unfold reducedDeadline; omega

/-- Short deadlines are not shortened at all: with rounding up, deadlines of 1 to 3 days are unchanged. -/
theorem reducedDeadline_small : reducedDeadline 1 = 1 ∧ reducedDeadline 2 = 2 ∧ reducedDeadline 3 = 3 := by decide

/-- The art. 226 three-day certidão deadline is not shortened by art. 228. -/
theorem certidao_not_shortened : reducedDeadline 3 = 3 := by decide

/-- The two readings of art. 228 differ: for 30 days, 23 (round the result up) versus 22 (round the reduction up). -/
theorem art228_readings_differ : reducedDeadline 30 = 23 ∧ reducedDeadlineAlt 30 = 22 := by decide

/-- The reduction is monotone in the original deadline. -/
theorem reducedDeadline_mono (a b : Nat) (h : a ≤ b) : reducedDeadline a ≤ reducedDeadline b := by
  unfold reducedDeadline; omega

/-- A coima is never valid when another sanction is specially provided. -/
theorem art219_no_coima_if_other (a : Nat) : art219CoimaValid true a = false := rfl

/-- The coima is valid exactly on 100000..500000 when no other sanction applies. -/
theorem art219_valid_iff (a : Nat) : art219CoimaValid false a = true ↔ 100000 ≤ a ∧ a ≤ 500000 := by
  simp [art219CoimaValid, art219CoimaBounds]

/-- Installation on the 20th day is on time, on the 21st it is not (verification done). -/
theorem installation_cliff :
    installationOnTime ⟨2025, 10, 20⟩ ⟨2025, 11, 9⟩ true = true ∧
    installationOnTime ⟨2025, 10, 20⟩ ⟨2025, 11, 10⟩ true = false := by decide

/-- Blackout example: an election day within six months after a general election is excluded. -/
theorem blackout_example :
    intercalaryBlackout ⟨2029, 10, 10⟩ ⟨2025, 10, 12⟩ ⟨2026, 3, 1⟩ = true ∧
    intercalaryBlackout ⟨2029, 10, 10⟩ ⟨2025, 10, 12⟩ ⟨2026, 4, 13⟩ = false := by decide

/-- A court office is closed at lunch and after 18h; the last day filing at 18h00 is on time, 18h01 not. -/
theorem court_hours :
    courtOfficeOpen 800 = false ∧ courtOfficeOpen 1081 = false ∧
    actOnTime ⟨2025, 1, 10⟩ ⟨2025, 1, 10⟩ 1080 courtClosingMinute = true ∧
    actOnTime ⟨2025, 1, 10⟩ ⟨2025, 1, 10⟩ 1081 courtClosingMinute = false := by decide

end Law.Acts.LO_1_2001.P036
