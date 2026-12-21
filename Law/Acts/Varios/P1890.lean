import Law.Common

/-!
# Varios batch 1890: DL 18/2014 art. 26, DL 236/2015 arts. 6, 14, DL 86-D/2016 arts. 6, 10, 13,
# DL 35-B/2016 arts. 2, 5, DL 95/2017 arts. 8, 9, DL 10/2020 arts. 3, 5, 7, DL 31/2020 arts. 2, 4-A, 11, 14

## Articles formalized
* DL 18/2014 art. 26 (organic diplomas due 60 days after entry into force; old rules apply meanwhile).
* DL 236/2015 art. 6 n.º 2 d), e) (GAMA: investigation start immediately or within two months; report published
  within 12 months of the accident); art. 14 n.º 6 (investigators: three-year renewable commission, merit and
  experience conditions, level 47 of the TRU).
* DL 86-D/2016 art. 6 (obligations of Carris assumed by the State, with the 2016-12-31 cut-offs and the conditions of
  al. f); n.º 2 loss coverage); art. 10 n.ºs 4 c), 5 (size of the Conselho Geral Consultivo, who can put a matter to
  it); art. 13 (two 60-day terms from the entry into force on 2017-02-01).
* DL 35-B/2016 art. 2 (exchange-rate correction: 5 % trigger, cumulative trigger, differential with salary updates,
  12,5 % per-semester cap, floor at the base and +25 % ceiling, exceptional portaria); art. 5 (review after 3 years).
* DL 95/2017 art. 8 (30-day information duty; monthly file by the 5th working day); art. 9 (CGA bears the deficit
  of the Fundo Especial).
* DL 10/2020 art. 3 (three-year renewable commission of coordinators; annual rotating coordinator-general); art. 5
  (commission terms; who bears which pay; coordinators' option n.º 7); art. 7 (transition unless opposition within
  10 days).
* DL 31/2020 art. 2 (scope and MCA exemptions), art. 4-A (prior authorisation in classified / regime-florestal
  areas, 45-day tacit approval), art. 11 (allocation of coima proceeds), art. 14 (entry into force).

## Modelling choices and readings
* Days are `Nat`; "N dias após / a contar de" a date does not count that date (last day = date + N). Month and
  year terms keep the day number, clamped to the end of the target month.
* Entry-into-force dates read in this session: DL 18/2014 art. 29 (day after publication 2014-02-04), DL 86-D/2016
  art. 15 (2017-02-01), DL 95/2017 art. 12 (day after publication 2017-08-10), DL 35-B/2016 art. 6 (day after
  publication 2016-06-30). Publication dates are those of the DB headers.
* DL 35-B/2016 art. 2: rates in milli-percent. The correction percentage is stateful (n.º 9 "a percentagem
  determinada no semestre anterior deve ser atualizada"): each triggered semester adds a factor to the percentage in
  force. n.º 3 "diferencial entre a taxa da atualização e a taxa de correção cambial" is read as correction minus
  update (the only sign that makes an update absorb the correction). n.º 5 caps the semester factor at 12,5 %;
  n.º 4 keeps the applied percentage in [0, 25 %]. n.º 8 (exceptional portaria) overrides all bounds and the trigger.
  When the single-semester variation reaches 5 % it is used; otherwise the cumulative variation (n.ºs 9, 10).
* DL 86-D/2016 art. 6 f): "factos formados até 31/12/2016 ou ... que, tendo tido início até essa data, se formaram
  posteriormente" is reduced to: the facts started on or before 2016-12-31.
* DL 95/2017 art. 9 is silent on a surplus (revenue above charges): the CGA charge is `max 0 (charges - revenue)`.
  Holidays for "dia útil" are a parameter.
* DL 10/2020 art. 3 n.º 4 "rotativamente": read as no coordinator serving again before the other three have served
  (any four consecutive years have four distinct forces). Art. 5 n.º 7 does not say who pays a coordinator who does
  not opt: `none`. Art. 7: the 10-day term has no stated trigger; it is counted from a parameter date.
* DL 31/2020: MCA is "declaração ou autorização" (art. 1, read in this session). Judgment matters (classified area,
  regime florestal, condições do deferimento) are inputs.

## Findings
* DL 31/2020 art. 2 n.º 3 b) (depends on the reading) «Estão dispensados de MCA ... [quando] o
  número de árvores seja inferior ou igual a 10» vs art. 4-A n.º 1 «Encontra-se sujeito a
  autorização prévia por parte do ICNF, IP, o corte ... em: a) Áreas classificadas». Art. 1 defines
  the MCA as the declaration *or authorisation* of cutting and art. 4-A n.º 3 calls the
  authorisation "o MCA"; art. 4-A (inserted later, vigor 2026-05-06) does not except art. 2 n.º 3
  nor does art. 2 n.º 3 except art. 4-A.
  - If the authorisation of art. 4-A is a form of the MCA, as arts. 1 and 4-A n.º 3 say, cutting ≤
    10 trees for sale in a classified area is both dispensed and subject to authorisation, and the
    act does not say which rule prevails.
  - If the exemption covers only the declaration, and the authorisation does not depend on it, the
    authorisation is always needed there and the defect disappears.
  - `mcaRequiredExemptionFirst` and `mcaRequiredAuthorisationFirst` encode the two outcomes; they
    differ exactly there (`small_cut_in_classified_area_readings_differ`).

## Notes (not findings)
* DL 35-B/2016 art. 2 n.º 1 applies to negative as well as positive variations, but n.º 4 floors the result at the
  base: starting from 0 %, a fall of the local currency changes nothing (`negative_variation_from_zero_no_effect`).
  This is explicit in n.º 4, so not a finding.
* DL 18/2014 art. 26, DL 86-D/2016 art. 13, DL 95/2017 art. 8 n.º 1 and DL 35-B/2016 art. 5 are spent terms
  (computed dates 2014-04-06, 2017-04-02, 2017-09-10, 2019-07-01), formalized for completeness.
* The 12-month report term of DL 236/2015 art. 6 e) always ends after the two-month start term of d).

## Left out
* Mission/attribution lists (DL 18/2014 arts. 11, 12, 21; DL 236/2015 art. 7), annex reference (DL 236/2015 art. 12):
  triaged. The conditions of art. 4-A n.º 4 are listed as an enumeration only.
-/

namespace Law.Acts.Varios.P1890
open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (29 February clamps to 28). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## DL 18/2014 -/

/-- Source: DL 18/2014 [decreto] art. 29 (vigor 1900-01-01). Entry into force: day after publication (2014-02-04). -/
def dl18_2014_inForce : Date := Date.addDays ⟨2014, 2, 4⟩ 1

/-- Source: DL 18/2014 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Last day to approve the organic diplomas of the MAM services: 60 days after entry into force. -/
def organicDiplomasDeadline : Date := Date.addDays dl18_2014_inForce 60

/-- Source: DL 18/2014 [decreto] art. 26 n.º 2 (vigor 1900-01-01). A service keeps its previous rules until its new organic diploma enters into force (`none` = not yet in force). -/
def governedByOldRules (newDiplomaInForce : Option Date) (t : Date) : Bool :=
  match newDiplomaInForce with
  | none => true
  | some d => decide (t < d)

theorem organicDiplomasDeadline_value : organicDiplomasDeadline = ⟨2014, 4, 6⟩ := by decide +kernel

/-! ## DL 236/2015 (GAMA) -/

/-- Source: DL 236/2015 [decreto] art. 6 n.º 2 d) (vigor 2024-11-21). The technical investigation starts immediately or, if not possible, within two months of the occurrence. -/
def investigationStartOk (occurrence start : Date) (immediateStartPossible : Bool) : Bool :=
  if immediateStartPossible then decide (start = occurrence)
  else decide (occurrence ≤ start ∧ start ≤ addMonths occurrence 2)

/-- Source: DL 236/2015 [decreto] art. 6 n.º 2 e) (vigor 2024-11-21). The investigation report is published within 12 months after the date of the accident. -/
def reportPublicationOk (accident publication : Date) : Bool :=
  decide (publication ≤ addMonths accident 12)

/-- The two-month start limit always precedes the 12-month report limit (valid dates). -/
theorem start_limit_before_report_limit (t : Date) (h : t.valid = true) :
    addMonths t 2 < addMonths t 12 := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, _⟩, _⟩ := h
  show Date.key _ < Date.key _
  simp only [addMonths, Date.key]
  have hd : ∀ y m, 1 ≤ Date.daysInMonth y m := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have hd2 : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have a1 := hd2 (t.y + (t.m - 1 + 2) / 12) ((t.m - 1 + 2) % 12 + 1)
  have a2 := hd (t.y + (t.m - 1 + 12) / 12) ((t.m - 1 + 12) % 12 + 1)
  have e1 : min t.d (Date.daysInMonth (t.y + (t.m - 1 + 2) / 12) ((t.m - 1 + 2) % 12 + 1)) ≤ 31 := by omega
  have e2 : 1 ≤ min t.d (Date.daysInMonth (t.y + (t.m - 1 + 12) / 12) ((t.m - 1 + 12) % 12 + 1)) := by omega
  omega

/-- Source: DL 236/2015 [decreto] art. 14 n.º 6 (vigor 2024-11-21). Investigators: appointed by the director, from professionals of recognised merit and proven experience in marine accident investigation. -/
def investigatorEligible (recognisedMerit provenExperience appointedByDirector : Bool) : Bool :=
  recognisedMerit && provenExperience && appointedByDirector

/-- Source: DL 236/2015 [decreto] art. 14 n.º 6 (vigor 2024-11-21). Investigators are paid at level 47 of the single pay table. -/
def investigatorPayLevel : Nat := 47

/-- Source: DL 236/2015 [decreto] art. 14 n.º 6 (vigor 2024-11-21). Three-year commission, renewable for equal periods: end of the commission after `renewals` renewals. -/
def investigatorCommissionEnd (start : Date) (renewals : Nat) : Date :=
  addYears start (3 * (renewals + 1))

/-! ## DL 86-D/2016 (Carris) -/

/-- Source: DL 86-D/2016 [decreto] art. 6 n.º 1 (vigor 2018-01-09). Reference date of all cut-offs. -/
def carrisCutoff : Date := ⟨2016, 12, 31⟩

/-- Kinds of liability listed in art. 6 n.º 1 a) to f). -/
inductive CarrisLiability where
  /-- a) financial debt (and its later financial charges). -/
  | financialDebt (recognisedOnBalanceAtCutoff : Bool)
  /-- b) pension complements under the company agreement as in force at the cut-off. -/
  | pensionComplement (retiredByCutoff inServiceAtCutoff : Bool)
  /-- c) consequences of the 2016-03-24 annulment of the subconcession award and contract. -/
  | subconcessionAnnulment (definitive : Bool)
  /-- d) compensation for the intermodal tickets public-service obligation. -/
  | intermodalCompensation
  /-- e) derivative contracts concluded by Carris. -/
  | derivatives (contractDate : Date) (definitive : Bool)
  /-- f) other definitive liabilities. -/
  | other (definitive diligentManagement : Bool) (factsStarted : Date) (revealedOnBalance2016 : Bool)

/-- Source: DL 86-D/2016 [decreto] art. 6 n.º 1 (vigor 2018-01-09). Whether the State assumes the liability. -/
def stateAssumes : CarrisLiability → Bool
  | .financialDebt onBal => onBal
  | .pensionComplement retired inService => retired || inService
  | .subconcessionAnnulment definitive => definitive
  | .intermodalCompensation => true
  | .derivatives d definitive => definitive && decide (d ≤ carrisCutoff)
  | .other definitive diligent started revealed =>
      definitive && diligent && decide (started ≤ carrisCutoff) && !revealed

/-- Source: DL 86-D/2016 [decreto] art. 6 n.º 2 (vigor 2018-01-09). Assumption of a) and b) recognised on the 2016 balance is made to cover losses. -/
def assumedForLossCoverage (l : CarrisLiability) (recognisedOnBalance : Bool) : Bool :=
  match l with
  | .financialDebt onBal => onBal
  | .pensionComplement r s => (r || s) && recognisedOnBalance
  | _ => false

/-- Al. f) never covers a liability already shown on the 2016 balance, nor facts started after the cut-off. -/
theorem other_excludes_balance_and_late_facts (def_ dil : Bool) (s : Date) (rev : Bool)
    (h : stateAssumes (.other def_ dil s rev) = true) : rev = false ∧ s ≤ carrisCutoff := by
  cases def_ <;> cases dil <;> cases rev <;> simp_all [stateAssumes]

/-- Source: DL 86-D/2016 [decreto] art. 10 n.º 5 (vigor 2017-11-15). Members of the Conselho Geral Consultivo: one per municipality served (b) plus eight single representatives (a, c to i). -/
def councilSize (municipalitiesServed : Nat) : Nat := 8 + municipalitiesServed

/-- Source: DL 86-D/2016 [decreto] art. 10 n.º 4 c) (vigor 2017-11-15). The council pronounces on other Carris matters submitted by a majority of its members or requested by the board. -/
def councilCanPronounce (municipalitiesServed membersSubmitting : Nat) (requestedByBoard : Bool) : Bool :=
  requestedByBoard || decide (2 * membersSubmitting > councilSize municipalitiesServed)

/-- Source: DL 86-D/2016 [decreto] art. 15 (vigor 1900-01-01). Entry into force on 2017-02-01. -/
def dl86D_2016_inForce : Date := ⟨2017, 2, 1⟩

/-- Source: DL 86-D/2016 [decreto] art. 13 n.ºs 1, 2 (vigor 1900-01-01). Last day for the pensions diploma (art. 6 b)) and for the State–Lisbon contract: 60 days after entry into force. -/
def carrisTransitionalDeadline : Date := Date.addDays dl86D_2016_inForce 60

theorem carrisTransitionalDeadline_value : carrisTransitionalDeadline = ⟨2017, 4, 2⟩ := by decide +kernel

/-! ## DL 35-B/2016 (exchange-rate correction) -/

/-- Source: DL 35-B/2016 [corpo] art. 2 n.ºs 1, 10 (vigor 2023-05-06). Trigger threshold 5 % (milli-percent). -/
def fxTrigger : Rate := 5000
/-- Source: DL 35-B/2016 [corpo] art. 2 n.º 5 (vigor 2023-05-06). Cap of the semester factor, 12,5 %. -/
def fxSemesterCap : Rate := 12500
/-- Source: DL 35-B/2016 [corpo] art. 2 n.º 4 (vigor 2023-05-06). Ceiling of the applied percentage above the base, 25 %. -/
def fxCeiling : Rate := 25000

structure FxInput where
  /-- variation of the mean euro/local rate, semester n vs n-1 (signed, milli-percent). -/
  variation : Rate
  /-- accumulated variation over successive semesters (n.ºs 9, 10). -/
  cumulative : Rate
  /-- rate of a periodic or extraordinary pay update during the period (0 if none), n.º 3. -/
  updateRate : Rate
  /-- percentage in force from the previous semester (n.º 9). -/
  prevPct : Rate
  /-- n.º 8: factor fixed by portaria in exceptional, reasoned cases after hearing the unions. -/
  exceptional : Option Rate

def absR (x : Int) : Int := if x < 0 then -x else x

/-- Source: DL 35-B/2016 [corpo] art. 2 n.ºs 1, 9, 10 (vigor 2023-05-06). The mechanism is triggered when the semester or cumulative variation is at least 5 %. -/
def fxTriggered (i : FxInput) : Bool :=
  decide (absR i.variation ≥ fxTrigger) || decide (absR i.cumulative ≥ fxTrigger)

/-- Source: DL 35-B/2016 [corpo] art. 2 n.ºs 3, 5 (vigor 2023-05-06). Semester factor: correction minus any pay update, capped at 12,5 %. -/
def fxSemesterFactor (i : FxInput) : Rate :=
  let measured := if absR i.variation ≥ fxTrigger then i.variation else i.cumulative
  min (measured - i.updateRate) fxSemesterCap

/-- Source: DL 35-B/2016 [corpo] art. 2 n.ºs 4, 8, 9 (vigor 2023-05-06). Applied percentage: previous plus the semester factor, kept in [0, 25 %]; the n.º 8 portaria overrides. -/
def fxAppliedPct (i : FxInput) : Rate :=
  match i.exceptional with
  | some p => p
  | none =>
    if fxTriggered i then max 0 (min (i.prevPct + fxSemesterFactor i) fxCeiling) else i.prevPct

/-- Source: DL 35-B/2016 [corpo] art. 2 n.ºs 1, 2 (vigor 2023-05-06). Amount paid, in 10⁻⁵ cent: the base (unchanged) times (100 % + percentage). -/
def fxAmountScaled (base : Cents) (pct : Rate) : Int := base * (100000 + pct)

theorem fxSemesterFactor_le (i : FxInput) : fxSemesterFactor i ≤ 12500 := by
  unfold fxSemesterFactor fxSemesterCap; exact Int.min_le_right _ _

theorem fxSemesterFactor_nonpos (i : FxInput) (hv : i.variation ≤ 0) (hc : i.cumulative ≤ 0)
    (hu : 0 ≤ i.updateRate) : fxSemesterFactor i ≤ 0 := by
  unfold fxSemesterFactor
  have : (if absR i.variation ≥ fxTrigger then i.variation else i.cumulative) ≤ 0 := by
    split <;> assumption
  exact Int.le_trans (Int.min_le_left _ _) (Int.sub_nonpos_of_le (Int.le_trans this hu))

theorem clamp_bounds (x : Int) : 0 ≤ max 0 (min x 25000) ∧ max 0 (min x 25000) ≤ 25000 := by omega
theorem clamp_step (p f : Int) (hp : 0 ≤ p) (hf : f ≤ 12500) :
    max 0 (min (p + f) 25000) - p ≤ 12500 := by omega
theorem clamp_nonpos (f : Int) (hf : f ≤ 0) : max 0 (min (0 + f) 25000) = 0 := by omega

/-- n.º 4: outside n.º 8, a percentage starting in range stays in [0, 25 %]. -/
theorem fxApplied_bounds (i : FxInput) (hx : i.exceptional = none)
    (h0 : 0 ≤ i.prevPct) (h1 : i.prevPct ≤ fxCeiling) :
    0 ≤ fxAppliedPct i ∧ fxAppliedPct i ≤ fxCeiling := by
  unfold fxAppliedPct fxCeiling at *
  rw [hx]
  cases fxTriggered i <;> simp only [Bool.false_eq_true, if_false, if_true]
  · exact ⟨h0, h1⟩
  · exact clamp_bounds _

/-- n.º 5: outside n.º 8, one semester never raises the percentage by more than 12,5 %. -/
theorem fxApplied_step_le_cap (i : FxInput) (hx : i.exceptional = none) (h0 : 0 ≤ i.prevPct) :
    fxAppliedPct i - i.prevPct ≤ fxSemesterCap := by
  have hf := fxSemesterFactor_le i
  unfold fxAppliedPct fxCeiling fxSemesterCap at *
  rw [hx]
  cases fxTriggered i <;> simp only [Bool.false_eq_true, if_false, if_true]
  · rw [Int.sub_self]; decide
  · exact clamp_step _ _ h0 hf

/-- n.º 4 floors the amount at the base: from 0 %, a fall of the local currency (with no pay update) has no effect. -/
theorem negative_variation_from_zero_no_effect (i : FxInput) (hx : i.exceptional = none)
    (hp : i.prevPct = 0) (hv : i.variation ≤ 0) (hc : i.cumulative ≤ 0) (hu : 0 ≤ i.updateRate) :
    fxAppliedPct i = 0 := by
  have hf := fxSemesterFactor_nonpos i hv hc hu
  unfold fxAppliedPct fxCeiling at *
  rw [hx, hp]
  cases fxTriggered i <;> simp only [Bool.false_eq_true, if_false, if_true]
  exact clamp_nonpos _ hf

/-- n.º 4 in money: with a non-negative base, the amount lies between the base and base + 25 %. -/
theorem fxAmount_bounds (base : Cents) (pct : Rate) (hb : 0 ≤ base) (h0 : 0 ≤ pct) (h1 : pct ≤ fxCeiling) :
    base * 100000 ≤ fxAmountScaled base pct ∧ fxAmountScaled base pct ≤ base * 125000 := by
  unfold fxAmountScaled fxCeiling Cents Rate at *
  constructor
  · exact Int.mul_le_mul_of_nonneg_left (by omega : (100000 : Int) ≤ 100000 + pct) hb
  · exact Int.mul_le_mul_of_nonneg_left (by omega : 100000 + pct ≤ (125000 : Int)) hb

/-- Source: DL 35-B/2016 [corpo] art. 6 (vigor 1900-01-01). Entry into force: day after publication (2016-06-30). -/
def dl35B_2016_inForce : Date := Date.addDays ⟨2016, 6, 30⟩ 1

/-- Source: DL 35-B/2016 [corpo] art. 5 (vigor 1900-01-01). The rules of art. 2 are reassessed three years after entry into force. -/
def fxReviewDate : Date := addYears dl35B_2016_inForce 3

theorem fxReviewDate_value : fxReviewDate = ⟨2019, 7, 1⟩ := by decide +kernel

/-! ## DL 95/2017 (Carris pensions) -/

/-- Source: DL 95/2017 [corpo] art. 12 (vigor 1900-01-01). Entry into force: day after publication (2017-08-10). -/
def dl95_2017_inForce : Date := Date.addDays ⟨2017, 8, 10⟩ 1

/-- Source: DL 95/2017 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Carris delivers the data to the ISS within at most 30 days of entry into force. -/
def carrisDataDeadline : Date := Date.addDays dl95_2017_inForce 30

theorem carrisDataDeadline_value : carrisDataDeadline = ⟨2017, 9, 10⟩ := by decide +kernel

/-- A working day: Monday to Friday and not a holiday (holidays are a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !holiday t

/-- The `n`-th working day (1-based) of a month, if any. -/
def nthWorkingDay (holiday : Date → Bool) (y m n : Nat) : Option Date :=
  let days := (List.range (Date.daysInMonth y m)).map (fun i => (⟨y, m, i + 1⟩ : Date))
  (days.filter (isWorkingDay holiday))[n - 1]?

/-- Source: DL 95/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The ISS sends the monthly complements file to the CGA by the 5th working day of the month. -/
def monthlyFileOnTime (holiday : Date → Bool) (y m : Nat) (sent : Date) : Bool :=
  match nthWorkingDay holiday y m 5 with
  | some d => decide (sent ≤ d)
  | none => false

/-- Example: with no holidays, the 5th working day of December 2026 is the 7th (1 Dec is a Tuesday). -/
example : nthWorkingDay (fun _ => false) 2026 12 5 = some ⟨2026, 12, 7⟩ := by decide +kernel

/-- Source: DL 95/2017 [corpo] art. 9 (vigor 1900-01-01). The CGA bears the difference between the Fundo Especial's charges and its earmarked revenue (nothing if revenue suffices). -/
def cgaFundoEspecialCharge (revenue charges : Cents) : Cents := max 0 (charges - revenue)

/-! ## DL 10/2020 (PUC-CPI) -/

/-- Source: DL 10/2020 [corpo] art. 3 n.º 3 (vigor 2023-02-01). Coordinators: three-year commission, renewable; end after `renewals` renewals. -/
def coordinatorCommissionEnd (start : Date) (renewals : Nat) : Date :=
  addYears start (3 * (renewals + 1))

inductive Force where
  | gnr | psp | pj | sef
  deriving DecidableEq, Repr

/-- Source: DL 10/2020 [corpo] art. 3 n.ºs 2, 4, 6 (vigor 2023-02-01). Coordinator-general designated yearly in rotation: any four consecutive years have four distinct forces (list = one entry per year). -/
def rotationValid : List Force → Bool
  | a :: b :: c :: d :: rest =>
      (decide (a ≠ b ∧ a ≠ c ∧ a ≠ d ∧ b ≠ c ∧ b ≠ d ∧ c ≠ d)) && rotationValid (b :: c :: d :: rest)
  | [a, b, c] => decide (a ≠ b ∧ a ≠ c ∧ b ≠ c)
  | [a, b] => decide (a ≠ b)
  | _ => true

/-- Source: DL 10/2020 [corpo] art. 3 n.º 2 (vigor 2023-02-01). The PJ coordinator heads the Europol and Interpol office. -/
def headsEuropolInterpol (f : Force) : Bool := f == .pj

/-- Under a valid rotation, the same force never serves two years running. -/
theorem rotation_no_consecutive_repeat (a : Force) (rest : List Force) :
    rotationValid (a :: a :: rest) = false := by
  match rest with
  | [] => simp [rotationValid]
  | [c] => simp [rotationValid]
  | c :: d :: r => simp [rotationValid]

/-- Source: DL 10/2020 [corpo] art. 5 n.ºs 1, 3 (vigor 1900-01-01). Staff of the PUC-CPI: three-year commission, renewable. -/
def staffCommissionEnd (start : Date) (renewals : Nat) : Date :=
  addYears start (3 * (renewals + 1))

inductive PucStaff where
  /-- n.º 1: police elements of art. 2 n.º 5 -/
  | police
  /-- n.º 3: support services -/
  | support
  /-- n.º 7: coordinators, with or without the option for the origin base pay; `originLimit` = what they earned at origin -/
  | coordinator (optsForOriginPay : Bool) (originLimit : Cents)

/-- Split of the remuneration: (paid by origin entity, paid by the Gabinete do SG-SSI). -/
structure CostSplit where
  origin : Cents
  gabinete : Cents
  deriving Repr

/-- Source: DL 10/2020 [corpo] art. 5 n.ºs 2, 4, 7 (vigor 1900-01-01). Who bears remuneration and shift supplement; `none` where art. 5 is silent (coordinator not opting). -/
def pucCostSplit (s : PucStaff) (remuneration shiftSupplement : Cents) : Option CostSplit :=
  match s with
  | .police => some ⟨remuneration, shiftSupplement⟩
  | .support => some ⟨0, remuneration + shiftSupplement⟩
  | .coordinator true lim =>
      let o := max 0 (min remuneration lim)
      some ⟨o, remuneration + shiftSupplement - o⟩
  | .coordinator false _ => none

/-- n.º 7: the origin force never pays more than the coordinator earned there, and the split covers the total. -/
theorem coordinator_split (lim rem sh : Cents) (hl : 0 ≤ lim) :
    ∃ c, pucCostSplit (.coordinator true lim) rem sh = some c ∧ c.origin ≤ lim ∧
      c.origin + c.gabinete = rem + sh := by
  unfold Cents at *
  refine ⟨_, rfl, ?_, ?_⟩ <;> dsimp only <;> omega

/-- Source: DL 10/2020 [corpo] art. 5 n.º 5 (vigor 1900-01-01). The commission may end at any time by SG-SSI decision on the coordinator-general's proposal (others heard) or at the worker's request. -/
def commissionEndable (proposalByCoordinatorGeneral othersHeard workerRequest : Bool) : Bool :=
  (proposalByCoordinatorGeneral && othersHeard) || workerRequest

/-- Source: DL 10/2020 [corpo] art. 7 (vigor 1900-01-01). Staff in mobility transit to commission of service unless the worker or the head of the entity opposes within 10 days of the trigger. -/
def transitsToCommission (trigger : Date) (workerOpposition headOpposition : Option Date) : Bool :=
  let timely : Option Date → Bool := fun
    | none => false
    | some d => decide (trigger ≤ d ∧ d ≤ Date.addDays trigger 10)
  !(timely workerOpposition || timely headOpposition)

/-! ## DL 31/2020 (manifesto de corte de árvores) -/

inductive CutOp where
  | corte | corteExtraordinario | desbaste | arranque
  deriving DecidableEq, Repr

inductive WoodUse where
  | market | industrialSelfConsumption | otherSelfConsumption
  deriving DecidableEq, Repr

/-- Source: DL 31/2020 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Cutting operators are covered when the wood goes to the market or to industrial self-consumption. -/
def cutterInScope (u : WoodUse) : Bool := u == .market || u == .industrialSelfConsumption

/-- Source: DL 31/2020 [corpo] art. 2 n.º 3 (vigor 1900-01-01). MCA exemption: exclusively non-industrial self-consumption, or at most 10 trees. -/
def mcaExempt (u : WoodUse) (trees : Nat) : Bool :=
  u == .otherSelfConsumption || decide (trees ≤ 10)

/-- Source: DL 31/2020 [corpo] art. 4-A n.º 1 (vigor 2026-05-06). Cutting in classified areas or areas under the regime florestal requires prior ICNF authorisation. -/
def needsPriorAuthorisation (classifiedArea regimeFlorestal : Bool) : Bool :=
  classifiedArea || regimeFlorestal

/-- Source: DL 31/2020 [corpo] art. 4-A n.º 3 (vigor 2026-05-06). ICNF decides within 45 days; otherwise tacit approval. -/
def authorisationOutcome (filed : Date) (decision : Option (Date × Bool)) (today : Date) : Option Bool :=
  let deadline := Date.addDays filed 45
  match decision with
  | some (d, granted) => if d ≤ deadline then some granted else some true
  | none => if deadline < today then some true else none

/-- Source: DL 31/2020 [corpo] art. 4-A n.º 4 (vigor 2026-05-06). Conditions that may be attached to the approval. -/
inductive ApprovalCondition where
  | selectiveCut | phasing | mosaics | protectionMeasures | reforestation | erosionProtection

/-- Reading A: art. 2 n.º 3 exemption prevails (no MCA of any form). -/
def mcaRequiredExemptionFirst (u : WoodUse) (trees : Nat) (_classified _regime : Bool) : Bool :=
  cutterInScope u && !mcaExempt u trees

/-- Reading B: art. 4-A authorisation applies regardless of the art. 2 n.º 3 exemption, which then
covers only the declaration. -/
def mcaRequiredAuthorisationFirst (u : WoodUse) (trees : Nat) (classified regime : Bool) : Bool :=
  cutterInScope u && (needsPriorAuthorisation classified regime || !mcaExempt u trees)

/-- Finding (depends on the reading): a cut of ≤ 10 trees for the market in a classified area is
dispensed if the exemption of art. 2 n.º 3 covers every form of the MCA, and needs authorisation if
it covers only the declaration. The two rules conflict only if the authorisation is a form of the
MCA. -/
theorem small_cut_in_classified_area_readings_differ :
    mcaRequiredExemptionFirst .market 10 true false = false ∧
    mcaRequiredAuthorisationFirst .market 10 true false = true := by decide

theorem readings_agree_outside_protected_areas (u : WoodUse) (n : Nat) :
    mcaRequiredExemptionFirst u n false false = mcaRequiredAuthorisationFirst u n false false := by
  cases u <;> simp [mcaRequiredExemptionFirst, mcaRequiredAuthorisationFirst, needsPriorAuthorisation,
    cutterInScope, mcaExempt]

/-- Source: DL 31/2020 [corpo] art. 11 (vigor 1900-01-01). Shares of the coima proceeds (milli-percent): State 35 %, ICNF 25 %, Fundo Florestal Permanente 25 %, entity that drew up the auto 15 %. -/
def coimaShares : List (String × Rate) :=
  [("Estado", 35000), ("ICNF", 25000), ("Fundo Florestal Permanente", 25000), ("autuante", 15000)]

/-- Source: DL 31/2020 [corpo] art. 11 (vigor 1900-01-01). Amount of each share, exact in 10⁻⁵ cent. -/
def coimaAllocation (amount : Cents) : List (String × Int) :=
  coimaShares.map (fun (who, r) => (who, scaled amount r))

theorem coimaShares_total : (coimaShares.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-- Source: DL 31/2020 [corpo] art. 14 (vigor 1900-01-01). Entry into force 180 days after publication (2020-06-30). -/
def dl31_2020_inForce : Date := Date.addDays ⟨2020, 6, 30⟩ 180

theorem dl31_2020_inForce_value : dl31_2020_inForce = ⟨2020, 12, 27⟩ := by decide +kernel

end Law.Acts.Varios.P1890
