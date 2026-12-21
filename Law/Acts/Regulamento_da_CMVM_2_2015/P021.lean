import Law.Common

/-!
# Regulamento da CMVM n.º 2/2015 — arts. 103 and 107

Collective investment undertakings (OIC) regulation: when a transformation takes effect (art. 103) and the
transitional regime (art. 107).

## Formalized
* art. 103 — the transformation takes effect 40 days after notification of the CMVM authorization or, with no
  decision, after the term at which the authorization is deemed granted.
* art. 107 n.º 1–8 — transitional regime: adaptation deadline (26 Sept 2015), regularisation of art. 50 situations
  at the next new contract and its two-year deadline with the residual-duration exception, application of art. 26
  n.º 2 to pre-existing variable fees, the interim valuer regime (Reg. CMVM 8/2002), the phased application of
  RGOIC art. 144 n.º 4–7 to real estate (one sixth per complete civil semester) and the interim valuation interval,
  and the first depositary reports.

## Modelling choices and readings
* Entry into force: art. 108 ("no dia seguinte ao da sua publicação"), publication in DR n.º 138/2015 of
  2015-07-17 (header shown by the DB), so 2015-07-18. Defined locally with its own `Source:` line.
* art. 103: the date of the deemed (tacit) authorization depends on another article not in this batch, so it is an
  input. The main reading applies the 40 days to both branches ("40 dias após X ou ... após Y"); the alternative
  reading (effect immediately at the end of the tacit term) is `effectDateNoDelayOnTacit`;
  `art103_readings_differ_by_40_days` shows the two readings differ by exactly 40 days in the tacit case.
* art. 107 n.º 3: "antes de decorridos dois anos sobre a entrada em vigor" is read as on or before 2017-07-18;
  the exception compares the OIC's end date with one year after that date (open-ended OIC: never applies).
* art. 107 n.º 4: "período ... iniciado após entrada em vigor" read as a period starting on or after 2015-07-18.
* art. 107 n.º 6 a): the first *complete* civil semester after entry is 2016-H1 (2015-H2 began on 1 July, before
  entry). "Pelo menos um sexto" of a number of buildings is read as the ceiling of n/6 (whole buildings).
* art. 107 n.º 6 b): the interval is taken regardless of which end is larger; the mean of the experts' valuations is
  compared exactly (multiplying by the number of valuers), no rounding.
* art. 107 n.º 7–8: one-off reporting rules; encoded as which year/report they concern.

## Findings
* `art107_6_remaining_reading_slower_12`, `art107_6_remaining_reading_100` (depend on the reading):
  art. 107 n.º 6 a) brings under the new rules, in each complete civil semester, «pelo menos um
  sexto dos imóveis que ainda não são valorizados nos termos previstos nos referidos números». If
  the sixth is counted in each semester on the buildings still not covered (the "literal reading" of
  the docstrings), the minimum pace shrinks and full coverage takes far longer than the six
  semesters that "um sexto" suggests (12 buildings: 9 semesters; 100 buildings: 19 semesters, i.e.
  until mid-2025). If those words fix the set at the entry into force, the sixth is of the initial
  stock, six semesters are enough (`art107_6_initial_reading_done_in_6`) and the defect disappears.
  No other paragraph says on which set the sixth is counted. The rule is transitional, and the
  RGOIC, which this regulation develops, was revoked by DL 27/2023, art. 9 a).

## Left out
* Content of art. 50, art. 26 n.º 2, art. 80, RGOIC art. 144 n.º 4–7 and Reg. CMVM 8/2002 arts. 18–21, 2/2007
  art. 11: only referred to (not read); their satisfaction is a `Bool` input.
-/

namespace Law.Acts.Regulamento_da_CMVM_2_2015.P021

open Law

/-! ## Entry into force (art. 108) -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 108 (vigor 1900-01-01). Entry into force the day after
publication (DR n.º 138/2015, Série II, 2015-07-17): 2015-07-18. -/
def entryIntoForce : Date := ⟨2015, 7, 18⟩

/-! ## Art. 103 — effects of the transformation -/

/-- How the authorization of the transformation was obtained. -/
inductive Authorization where
  /-- Express CMVM decision notified to the management entity on this date. -/
  | notified (on : Date)
  /-- No decision: the authorization is deemed granted at the end of this term (input). -/
  | tacit (termEnd : Date)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 103 (vigor 1900-01-01). The transformation takes effect
40 days after the notification of the authorization or after the term of the deemed authorization. -/
def effectDelay : Nat := 40

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 103 (vigor 1900-01-01). Date on which the transformation
produces effects (main reading: 40 days in both branches). -/
def effectDate : Authorization → Date
  | .notified d => d.addDays effectDelay
  | .tacit d => d.addDays effectDelay

/-- Alternative reading of art. 103: with no decision, effects at the end of the tacit term itself. -/
def effectDateNoDelayOnTacit : Authorization → Date
  | .notified d => d.addDays effectDelay
  | .tacit d => d

/-- The two readings coincide for an express decision and differ by exactly 40 days in the tacit case. -/
theorem art103_readings_differ_by_40_days (d : Date) :
    effectDate (.notified d) = effectDateNoDelayOnTacit (.notified d) ∧
    effectDate (.tacit d) = (effectDateNoDelayOnTacit (.tacit d)).addDays 40 := by
  exact ⟨rfl, rfl⟩

/-! ## Art. 107 — transitional regime -/

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 1 (vigor 1900-01-01). Deadline for OIC already
constituted at entry into force to adapt portfolios and constitutive documents: 2015-09-26. -/
def adaptationDeadline : Date := ⟨2015, 9, 26⟩

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 1 (vigor 1900-01-01). An OIC complies with the
adaptation duty if it was constituted on or after entry into force (rules apply from the start), or it adapted
portfolio and documents by 26 Sept 2015. `adaptedOn = none`: not adapted. -/
def adaptationCompliant (constitutedOn : Date) (adaptedOn : Option Date) : Bool :=
  if constitutedOn < entryIntoForce then
    match adaptedOn with
    | some a => decide (a ≤ adaptationDeadline)
    | none => false
  else true

/-- The adaptation window is 70 days from entry into force. -/
theorem adaptation_window_70_days : entryIntoForce.addDays 70 = adaptationDeadline := by decide +kernel

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 3 (vigor 1900-01-01). Two years after entry into
force: last day for the new contracts regularising art. 50 situations (2017-07-18). -/
def newContractDeadline : Date := ⟨2017, 7, 18⟩

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 3 (vigor 1900-01-01). Exception: after the two
years the OIC's residual duration is under one year, i.e. it ends before 2018-07-18 (`none`: open-ended). -/
def residualUnderOneYear (oicEnd : Option Date) : Bool :=
  match oicEnd with
  | some e => decide (e < ⟨2018, 7, 18⟩)
  | none => false

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 2 e 3 (vigor 1900-01-01). A situation that
violates art. 50 at entry into force is regularised when a new contract is concluded; that new contract must be
concluded by 2017-07-18, unless the OIC's residual duration is then under one year. Returns whether the OIC
complies. `violatesArt50AtEntry` and `regularisedInNewContract` are inputs. -/
def art50TransitionCompliant (violatesArt50AtEntry : Bool) (newContractOn : Option Date)
    (regularisedInNewContract : Bool) (oicEnd : Option Date) : Bool :=
  if !violatesArt50AtEntry then true
  else
    match newContractOn with
    | some c => decide (c ≤ newContractDeadline) && regularisedInNewContract
    | none => residualUnderOneYear oicEnd

/-- An OIC ending before 2018-07-18 may keep the art. 50 situation without any new contract. -/
theorem art50_exception_example :
    art50TransitionCompliant true none false (some ⟨2018, 6, 30⟩) = true := by decide

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 4 (vigor 1900-01-01). For real-estate OIC that
already had a variable management fee at entry into force, art. 26 n.º 2 applies from the first computation
period started after entry into force: a period is governed iff it starts on or after 2015-07-18. -/
def art26n2AppliesToPeriod (hadVariableFeeAtEntry : Bool) (periodStart : Date) : Bool :=
  if hadVariableFeeAtEntry then decide (entryIntoForce ≤ periodStart) else true

/-- Which rules govern real-estate valuers of OIC. -/
inductive ValuerRegime where
  /-- Report content: Reg. CMVM 8/2002 art. 18; access: arts. 19 to 21. -/
  | reg8_2002
  /-- The special legislation on real-estate valuers. -/
  | specialLegislation
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 5 a) e b) (vigor 1900-01-01). Until the special
legislation on real-estate valuers of the financial system enters into force, the valuation report and access to
the activity are governed by Reg. CMVM 8/2002 (arts. 18 and 19 to 21). -/
def valuerRegime (specialLegislationInForce : Bool) : ValuerRegime :=
  if specialLegislationInForce then .specialLegislation else .reg8_2002

/-! ### Art. 107 n.º 6 — phased application of RGOIC art. 144 n.º 4–7 -/

/-- Index of a civil semester: `2*y` for Jan–Jun, `2*y+1` for Jul–Dec. -/
def semesterOf (t : Date) : Nat := 2 * t.y + (if t.m ≤ 6 then 0 else 1)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 6 a) (vigor 1900-01-01). The first complete civil
semester after entry into force (2015-07-18) is 2016-H1: 2015-H2 started on 1 July, before entry. -/
def firstCompleteSemester : Nat :=
  if entryIntoForce.m = 1 ∨ entryIntoForce.m = 7 then
    if entryIntoForce.d = 1 then semesterOf entryIntoForce else semesterOf entryIntoForce + 1
  else semesterOf entryIntoForce + 1

theorem firstCompleteSemester_is_2016_H1 : firstCompleteSemester = 2 * 2016 := by decide

/-- Ceiling division: "pelo menos um sexto" of whole buildings. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 6 a) (vigor 1900-01-01). Literal reading: in each
complete semester at least one sixth of the buildings still not valued under the new rules must be brought under
them. Minimum number to move this semester, given those still outside. -/
def minMovedRemaining (stillOutside : Nat) : Nat := ceilDiv stillOutside 6

/-- Buildings still outside the new rules after `k` complete semesters at the minimum pace (literal reading). -/
def outsideAfterRemaining (n0 : Nat) : Nat → Nat
  | 0 => n0
  | k + 1 => let r := outsideAfterRemaining n0 k; r - minMovedRemaining r

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 6 a) (vigor 1900-01-01). Alternative reading: one
sixth of the initial stock `n0` per semester; cumulative minimum after `k` semesters. -/
def minCoveredInitial (n0 k : Nat) : Nat := min n0 (ceilDiv (k * n0) 6)

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 6 a) (vigor 1900-01-01). A manager's schedule
(cumulative number of buildings covered after each complete semester, `covered k`) complies with the literal
reading for the first `K` semesters. -/
def scheduleCompliesRemaining (n0 : Nat) (covered : Nat → Nat) (K : Nat) : Bool :=
  (List.range K).all fun k =>
    decide (covered (k + 1) ≥ covered k + minMovedRemaining (n0 - covered k)) && decide (covered 0 = 0)

/-- Under the initial-stock reading, everything is covered after 6 complete semesters (end of 2018),
so there is no defect. -/
theorem art107_6_initial_reading_done_in_6 (n0 : Nat) : minCoveredInitial n0 6 = n0 := by
  unfold minCoveredInitial ceilDiv
  have : (6 * n0 + 6 - 1) / 6 = n0 := by omega
  rw [this]; exact Nat.min_self n0

/-- Finding (depends on the reading): literal reading, 12 buildings: still 3 outside after 6
semesters, all covered only after 9. -/
theorem art107_6_remaining_reading_slower_12 :
    outsideAfterRemaining 12 6 = 3 ∧ outsideAfterRemaining 12 8 = 1 ∧ outsideAfterRemaining 12 9 = 0 := by
  decide

/-- Finding (depends on the reading): literal reading, 100 buildings: 32 still outside after 6
semesters; full coverage only after 19 semesters (from 2016-H1, i.e. the end of 2025-H1). -/
theorem art107_6_remaining_reading_100 :
    outsideAfterRemaining 100 6 = 32 ∧ outsideAfterRemaining 100 18 = 1 ∧
    outsideAfterRemaining 100 19 = 0 := by
  decide

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 6 b) (vigor 1900-01-01). Buildings not yet under
the new rules are valued by the manager between the acquisition value and the simple mean of the experts'
valuations (cents; exact comparison, multiplying by the number of valuations). -/
def interimValuationOk (acquisition : Cents) (expertValuations : List Cents) (v : Cents) : Bool :=
  let k : Int := expertValuations.length
  let s : Int := expertValuations.foldl (· + ·) 0
  k > 0 && decide (min (acquisition * k) s ≤ v * k) && decide (v * k ≤ max (acquisition * k) s)

/-- When the experts' mean equals the acquisition value, the valuation is forced to that value. -/
theorem interim_valuation_forced (a b : Int) (v : Int) :
    interimValuationOk a [a + b, a - b] v = true → v = a := by
  intro h
  simp only [interimValuationOk, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, h1⟩, h2⟩ := h
  have hk : (([a + b, a - b] : List Int).length : Int) = 2 := rfl
  have hs : ([a + b, a - b] : List Int).foldl (· + ·) 0 = a * 2 := by
    simp only [List.foldl]; omega
  rw [hk, hs, Int.min_self] at h1
  rw [hk, hs, Int.max_self] at h2
  unfold Cents at *
  omega

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 7 (vigor 1900-01-01). The depositary's annual
report on real-estate OIC under art. 80 is first due for the activity of 2015. -/
def depositaryReportDueOII (year : Nat) : Bool := decide (2015 ≤ year)

/-- Where a depositary's annual report goes. -/
inductive ReportPlacement where
  /-- Annex to the report of Reg. CMVM 2/2007 art. 11. -/
  | annexToReg2_2007Art11
  /-- Regime of this regulation. -/
  | thisRegulation
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 2/2015 [decreto] art. 107 n.º 8 (vigor 1900-01-01). The depositary's annual
report on securities OIC for 2014 is an annex to the report of Reg. CMVM 2/2007 art. 11. -/
def depositaryReportPlacementOIM (year : Nat) : ReportPlacement :=
  if year = 2014 then .annexToReg2_2007Art11 else .thisRegulation

end Law.Acts.Regulamento_da_CMVM_2_2015.P021
