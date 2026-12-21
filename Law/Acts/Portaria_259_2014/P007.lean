import Law.Common

/-!
# Portaria n.º 259/2014 (PEPAC-MNE, estágios no MNE) — batch 007

## Articles formalized
Context `decreto`: 7 (avaliação curricular, weights and tie-break), 8 (entrevista: weight,
duration, in person), 9 (eliminatory thresholds, successive lowering, final weighted mean, tie-break), 11 (deadlines,
response to the proposal, exclusion, vacancy filling), 12 (5 % quota), 14 n.º 2, 4, 5 (signature deadline,
rescheduling costs), 17 (duration and phases), 19 n.º 1, 2, 4 a), 5 (bolsa, health insurance, when payments are not
due), 25 n.º 2 to 4 (restitution, bar on reapplying, new contract in the first 30 days).
Triaged: none (empty triage file).

## Modelling choices and readings
* Grades are `Nat` in units of 10⁻⁴ valor ( 20 valores = `200000`), so 14 valores = `140000` and 0,5 = `5000`.
  Weighted means are kept exact (scaled by 100, no rounding: the statute does not say how to round).
* Art. 7 n.º 2 sub-scores (habilitação, experiência, línguas) and the interview score are inputs: how each is marked
  (n.º 3 to 5, art. 8 n.º 4) is judgement of the jury.
* Art. 9 n.º 1 "inferior a 14 valores na avaliação curricular e inferior a 10 valores na entrevista": read with the
  opening "os métodos de seleção são eliminatórios" as one threshold per method (`excludedPerMethod`). The literal
  conjunction (excluded only if both are below) is `excludedConjunctive`; `art9_readings_differ` gives the case.
* Art. 9 n.º 2: the curricular threshold after `k` lowerings is `140000 - 5000·k` (Int); a further lowering is due
  while fewer than `2 × vagas` candidates are at or above it. Only the curricular threshold is lowered ("uma vez
  concluído o método de avaliação curricular").
* Working-day deadlines (art. 11 n.º 1, 4, 5, 9; art. 17 n.º 2 a)) take the number of working days elapsed as input
  (no holiday calendar in the DB). Calendar-day deadlines (art. 11 n.º 13, art. 14 n.º 2, art. 25 n.º 4) use
  `Date.toDays`. "Até N dias antes" is read as at least N days before (date + N ≤ start).
* Art. 12: "quota de 5 %" is read as at least 5 % (100·reserved ≥ 5·total) in each area (n.º 2). The statute gives no
  rounding; DL 29/2001 was not read, so any rounding rule there is not applied.
* Art. 19: the country table of the annex is not in the batch; the monthly bolsa abroad is a parameter
  (`tableBolsa`). The IAS and the public-sector meal allowance are parameters.
* Art. 25 n.º 4 "pode celebrar novo contrato": discretionary; only the permission (cessation within the first 30
  consecutive days) is encoded.

## Notes (not findings)
* Art. 7 n.º 1 (60 %) and art. 8 n.º 1 (40 %) add up to 100 %; so do art. 7 n.º 2 a)-c) (`weights_sum`).
* Art. 9 n.º 4 b) (tie on the curricular grade) can never decide: with the exact weighted mean of n.º 3, equal final
  grades and equal interview grades force equal curricular grades (`art9_4b_unreachable`). It would matter only if
  the final grade were rounded, which the text does not say.
* Art. 12 with the "at least 5 %" reading: every area with 1 to 20 vacancies needs at least one reserved place, so an
  area with a single vacancy is wholly reserved (`art12_single_vacancy_area_reserved`). A rounding reading.
* Art. 19 n.º 5 c) withholds the bolsa for accident absences covered by "o contrato de seguro previsto no número
  anterior", but n.º 4 a) gives that insurance only outside the EU; inside the EU the bolsa is therefore always due
  for such absences (`art19_accident_inside_EU_paid`). Consistent, just worth knowing.
* Art. 11 n.º 13 (vacancies filled ≥ 10 days before start) leaves room for art. 14 n.º 2 (signature ≥ 5 days before
  start) (`art11_13_leaves_room_for_art14_2`).

## Findings
* Art. 9 n.º 2 (depends on the reading) sets no floor: the exclusion grade «é alterada
  sucessivamente para um valor de 0,5 pontos imediatamente inferior» when the approved are fewer
  than twice the vacancies.
  - If the lowering is repeated for as long as that condition holds, with no implicit minimum, and
    there are fewer candidates than twice the vacancies, every step triggers another
    (`art9_2_never_stops`), and after 28 steps the threshold is 0, so a candidate with 0 valores in
    the curricular evaluation passes (`art9_2_small_pool_admits_zero`).
  - If the lowering stops once it can add no more candidates, it always ends; and if the methods
    stay «eliminatórios» (n.º 1), that works as an implicit floor and 0 valores do not pass. The
    defect then disappears. No definition encodes that second reading.

## Left out
Art. 7 n.º 3-5, art. 8 n.º 2 and 4, art. 11 n.º 2, 3, 6-8, 14-16, art. 14 n.º 1 and 3, art. 17 n.º 2 c) content,
art. 19 n.º 3, 4 b)-d), 6-8, art. 25 n.º 1: descriptive, organisational or references to DL 18/2010 / the CPA.
-/

namespace Law.Acts.Portaria_259_2014.P007

open Law

/-! ## Art. 7 — avaliação curricular -/

/-- Source: Portaria 259/2014 [decreto] art. 7 n.º 1 (vigor 2024-09-14). Weight of the curricular evaluation, 60 %. -/
def weightCurricular : Nat := 60

/-- Source: Portaria 259/2014 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Weight of the interview, 40 %. -/
def weightInterview : Nat := 40

/-- Source: Portaria 259/2014 [decreto] art. 7 n.º 2 (vigor 2024-09-14). Curricular grade ×100: habilitação 60 %,
experiência 20 %, competência linguística 20 % (exact, in units of 10⁻⁶ valor). -/
def curricularScaled (habilitacao experiencia linguas : Nat) : Nat :=
  60 * habilitacao + 20 * experiencia + 20 * linguas

theorem weights_sum : weightCurricular + weightInterview = 100 ∧ 60 + 20 + 20 = 100 := by decide

/-- A candidate as seen by the tie-breaks of art. 7 n.º 6 and art. 9 n.º 4. -/
structure Candidate where
  curricular : Nat
  interview : Nat
  /-- academic degree level (higher = higher degree) -/
  degreeLevel : Nat
  /-- final classification in the highest degree held -/
  degreeGrade : Nat
  /-- position in submission order (lower = older submission) -/
  submissionRank : Nat
  deriving Repr, DecidableEq

/-- Source: Portaria 259/2014 [decreto] art. 7 n.º 6 (vigor 2024-09-14). Ordering of the curricular list (art. 11):
higher curricular grade first; on a tie (and no legal preference), higher degree, then higher grade in it, then older
submission. -/
def curricularBefore (preferA preferB : Bool) (a b : Candidate) : Bool :=
  if a.curricular ≠ b.curricular then a.curricular > b.curricular
  else if preferA ≠ preferB then preferA
  else if a.degreeLevel ≠ b.degreeLevel then a.degreeLevel > b.degreeLevel
  else if a.degreeGrade ≠ b.degreeGrade then a.degreeGrade > b.degreeGrade
  else a.submissionRank < b.submissionRank

/-! ## Art. 8 — entrevista -/

/-- Source: Portaria 259/2014 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Interview lasts 15 to 30 minutes; n.º 6: held
in person, never by remote means. -/
def interviewValid (minutes : Nat) (inPerson : Bool) : Bool :=
  15 ≤ minutes && minutes ≤ 30 && inPerson

/-! ## Art. 9 — ordenação final -/

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Base curricular threshold, 14 valores. -/
def curricularThreshold0 : Int := 140000

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Interview threshold, 10 valores. -/
def interviewThreshold : Nat := 100000

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Each method eliminatory: excluded if the
curricular grade is below the (possibly lowered) threshold, or the interview grade is below 10. -/
def excludedPerMethod (curThr : Int) (c : Candidate) : Bool :=
  decide ((c.curricular : Int) < curThr) || decide (c.interview < interviewThreshold)

/-- Literal conjunctive reading of art. 9 n.º 1 (both below). -/
def excludedConjunctive (curThr : Int) (c : Candidate) : Bool :=
  decide ((c.curricular : Int) < curThr) && decide (c.interview < interviewThreshold)

theorem art9_readings_differ :
    let c : Candidate := ⟨130000, 150000, 1, 150000, 0⟩
    excludedPerMethod curricularThreshold0 c = true ∧ excludedConjunctive curricularThreshold0 c = false := by
  decide

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Curricular threshold after `k` successive
lowerings of 0,5 valores. -/
def loweredThreshold (k : Nat) : Int := curricularThreshold0 - 5000 * (k : Int)

/-- Number of candidates approved in the curricular method at threshold `thr`. -/
def approvedCount (scores : List Nat) (thr : Int) : Nat :=
  (scores.filter (fun (s : Nat) => decide ((s : Int) ≥ thr))).length

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A further lowering is due while fewer than
twice the vacancies of the area are approved. -/
def loweringDue (scores : List Nat) (vagas : Nat) (k : Nat) : Bool :=
  decide (approvedCount scores (loweredThreshold k) < 2 * vagas)

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Number of lowerings applied, searched up to
`fuel` steps (the statute itself gives no bound). -/
def lowerings (scores : List Nat) (vagas : Nat) : Nat → Nat → Nat
  | 0, k => k
  | fuel + 1, k => if loweringDue scores vagas k then lowerings scores vagas fuel (k + 1) else k

/-- Finding (depends on the reading): if the lowering is repeated for as long as the condition of
n.º 2 holds, with fewer candidates than twice the vacancies every step triggers another. If it stops
once it can add no more candidates, the defect disappears. -/
theorem art9_2_never_stops (scores : List Nat) (vagas : Nat) (h : scores.length < 2 * vagas) :
    ∀ k, loweringDue scores vagas k = true := by
  intro k
  have := List.length_filter_le (fun (s : Nat) => decide ((s : Int) ≥ loweredThreshold k)) scores
  simp only [loweringDue, approvedCount, decide_eq_true_eq]
  omega

/-- Finding (depends on the reading): in that case, and with no implicit minimum, after 28 lowerings
the threshold is 0 and a candidate with 0 valores passes. If the method stays eliminatory, that
candidate does not pass. -/
theorem art9_2_small_pool_admits_zero (scores : List Nat) (vagas : Nat) (h : scores.length < 2 * vagas) :
    (∀ k < 28, loweringDue scores vagas k = true) ∧ loweredThreshold 28 = 0 ∧
      ∀ c : Candidate, c.curricular = 0 → decide ((c.curricular : Int) < loweredThreshold 28) = false := by
  refine ⟨fun k _ => art9_2_never_stops scores vagas h k, by decide, ?_⟩
  intro c hc
  simp [hc, loweredThreshold, curricularThreshold0]

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Final grade ×100 (0-20 scale): weighted
arithmetic mean, 60 % curricular (art. 7 n.º 1) and 40 % interview (art. 8 n.º 1), exact. -/
def finalScaled (c : Candidate) : Nat := weightCurricular * c.curricular + weightInterview * c.interview

/-- Source: Portaria 259/2014 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Final list order: higher final grade first;
on a tie (and no legal preference), higher interview, higher curricular, higher degree, older submission. -/
def finalBefore (preferA preferB : Bool) (a b : Candidate) : Bool :=
  if finalScaled a ≠ finalScaled b then finalScaled a > finalScaled b
  else if preferA ≠ preferB then preferA
  else if a.interview ≠ b.interview then a.interview > b.interview
  else if a.curricular ≠ b.curricular then a.curricular > b.curricular
  else if a.degreeLevel ≠ b.degreeLevel then a.degreeLevel > b.degreeLevel
  else a.submissionRank < b.submissionRank

/-- Note: tie-break b) of art. 9 n.º 4 never decides under the exact mean. -/
theorem art9_4b_unreachable (a b : Candidate) (hf : finalScaled a = finalScaled b)
    (hi : a.interview = b.interview) : a.curricular = b.curricular := by
  simp only [finalScaled, weightCurricular, weightInterview] at hf
  omega

/-- The final grade stays on the 0-20 scale. -/
theorem final_in_scale (c : Candidate) (hc : c.curricular ≤ 200000) (hi : c.interview ≤ 200000) :
    finalScaled c ≤ 100 * 200000 := by
  simp only [finalScaled, weightCurricular, weightInterview]; omega

/-! ## Art. 11 — prazos e notificações -/

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 1 (vigor 2024-09-14). Admitted list published within 10 working
days after applications close. -/
def admittedListOnTime (workingDaysAfterClose : Nat) : Bool := workingDaysAfterClose ≤ 10

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 4 (vigor 2024-09-14). Interviews held within the 30 working days
after the end of the n.º 3 stage. -/
def interviewsOnTime (workingDaysAfterStage3 : Nat) : Bool := workingDaysAfterStage3 ≤ 30

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 5 (vigor 2024-09-14). Provisional final list within 10 working
days after the interviews end. -/
def provisionalListOnTime (workingDaysAfterInterviews : Nat) : Bool := workingDaysAfterInterviews ≤ 10

/-- Answer to the internship proposal. -/
inductive Answer | accept | refuse
  deriving DecidableEq, Repr

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 9 (vigor 2024-09-14). Answer online within 2 working days; n.º 10:
refusal or no answer in time excludes the candidate. `answer = none` means no answer. -/
def excludedAfterProposal (answer : Option (Answer × Nat)) : Bool :=
  match answer with
  | some (.accept, wd) => decide (wd > 2)
  | some (.refuse, _) => true
  | none => true

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 12 (vigor 2024-09-14). After accepting, failing the preparatory
procedures gives the vacancy to the next candidate on the final list. -/
def vacancyPassesToNext (accepted procedureFulfilled : Bool) : Bool := accepted && !procedureFulfilled

/-- Source: Portaria 259/2014 [decreto] art. 11 n.º 13 (vigor 2024-09-14). Vacancies filled up to 10 consecutive days
before the planned start. -/
def filledOnTime (filled start : Date) : Bool := decide (filled.toDays + 10 ≤ start.toDays)

/-! ## Art. 12 — quota -/

/-- Source: Portaria 259/2014 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Eligible for the quota: disability with
incapacity of at least 60 % (degree in percent). -/
def quotaEligible (incapacityPct : Nat) : Bool := 60 ≤ incapacityPct

/-- Source: Portaria 259/2014 [decreto] art. 12 n.º 1 (vigor 1900-01-01) and n.º 2: at least 5 % of the places, in
each area, reserved for quota-eligible candidates. -/
def quotaMet (reserved total : Nat) : Bool := decide (5 * total ≤ 100 * reserved)

/-- Note: under this reading an area with 1 to 20 places needs a reserved place; an area with 1 place is wholly
reserved. -/
theorem art12_single_vacancy_area_reserved :
    (∀ t, 1 ≤ t → t ≤ 20 → quotaMet 0 t = false ∧ quotaMet 1 t = true) ∧ quotaMet 0 1 = false := by
  refine ⟨fun t h1 h2 => ?_, by decide⟩
  simp only [quotaMet, decide_eq_false_iff_not, decide_eq_true_eq]; omega

/-! ## Art. 14 — contrato de estágio -/

/-- Source: Portaria 259/2014 [decreto] art. 14 n.º 2 (vigor 2024-09-14). Contract signed in Lisbon up to 5 days before
the start of the internship. -/
def signedOnTime (signed start : Date) (inLisbon : Bool) : Bool :=
  decide (signed.toDays + 5 ≤ start.toDays) && inLisbon

/-- Source: Portaria 259/2014 [decreto] art. 14 n.º 4 (vigor 2024-09-14). The intern bears the rescheduling costs
when failing the scheduled preparatory procedures, unless (n.º 5) force majeure not imputable to the intern, proven
and accepted by the promoting entity. -/
def internBearsRescheduling (failedProcedure forceMajeure notImputable proven acceptedByPromoter : Bool) : Bool :=
  failedProcedure && !(forceMajeure && notImputable && proven && acceptedByPromoter)

/-- Note: filling a vacancy on the last allowed day still leaves 5 days to sign. -/
theorem art11_13_leaves_room_for_art14_2 (filled start : Date) (h : filledOnTime filled start = true) :
    ∃ s : Date, s = filled ∧ decide (s.toDays + 5 ≤ start.toDays) = true := by
  refine ⟨filled, rfl, ?_⟩
  simp only [filledOnTime, decide_eq_true_eq] at h
  simp only [decide_eq_true_eq]; omega

/-! ## Art. 17 — duração e estrutura -/

/-- Source: Portaria 259/2014 [decreto] art. 17 n.º 1 (vigor 1900-01-01). 12 months, no extension; n.º 2: three
sequential mandatory phases, the initial training at most 22 working days. -/
def structureValid (months initialWorkingDays : Nat) (extended attendedAll sequential : Bool) : Bool :=
  months == 12 && !extended && decide (initialWorkingDays ≤ 22) && attendedAll && sequential

/-! ## Art. 19 — bolsa e apoios -/

/-- Source: Portaria 259/2014 [decreto] art. 19 n.º 2 (vigor 2024-09-14). Monthly bolsa while in Portugal: 1,65 × IAS
(exact, in 1/100 cent). -/
def bolsaPortugalScaled (ias : Cents) : Int := 165 * ias

/-- Reasons for absence relevant to art. 19 n.º 5. -/
inductive MonthStatus
  | normal
  | suspended
  | unjustifiedAbsence
  | accidentAbsence
  deriving DecidableEq, Repr

/-- Source: Portaria 259/2014 [decreto] art. 19 n.º 4 a) (vigor 2024-09-14). Health insurance only when placed outside
the EU. -/
def healthInsured (outsideEU : Bool) : Bool := outsideEU

/-- Source: Portaria 259/2014 [decreto] art. 19 n.º 5 (vigor 2024-09-14). Bolsa and meal allowance not due under
suspension, unjustified absence, or justified accident absence whose liability is covered by the n.º 4 insurance. -/
def bolsaDue (status : MonthStatus) (outsideEU liabilityCovered : Bool) : Bool :=
  match status with
  | .normal => true
  | .suspended => false
  | .unjustifiedAbsence => false
  | .accidentAbsence => !(healthInsured outsideEU && liabilityCovered)

/-- Source: Portaria 259/2014 [decreto] art. 19 n.º 1 (vigor 2024-09-14). Monthly bolsa (×100, 1/100 cent): the
annex-table amount abroad (parameter, `tableBolsa` in cents), 1,65 IAS in Portugal (n.º 2); zero when not due (n.º 5).
Paid for each of the 12 months. -/
def monthlyBolsaScaled (ias tableBolsa : Cents) (inPortugal : Bool) (status : MonthStatus)
    (outsideEU liabilityCovered : Bool) : Int :=
  if bolsaDue status outsideEU liabilityCovered then
    (if inPortugal then bolsaPortugalScaled ias else 100 * tableBolsa)
  else 0

/-- Note: inside the EU there is no n.º 4 a) insurance, so accident absences never stop the bolsa. -/
theorem art19_accident_inside_EU_paid (covered : Bool) :
    bolsaDue .accidentAbsence false covered = true := by
  simp [bolsaDue, healthInsured]

/-! ## Art. 25 — suspensão e cessação -/

/-- How the contract ended. -/
inductive Ending
  | completed
  | resolutionByIntern
  | denunciaByIntern
  | nonCompletionImputable
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 259/2014 [decreto] art. 25 n.º 2 (vigor 2024-09-14). Resolution by the intern (DL 18/2010 art.
11.º-B n.º 5-7) or non-completion imputable to the intern: full restitution of travel, travel-medicine, special
passport and visa costs. -/
def mustRestitute (e : Ending) : Bool :=
  match e with
  | .resolutionByIntern | .nonCompletionImputable => true
  | _ => false

/-- Source: Portaria 259/2014 [decreto] art. 25 n.º 2 (vigor 2024-09-14). Amount to restitute (cents). -/
def restitution (e : Ending) (travel consult passport visa : Cents) : Cents :=
  if mustRestitute e then travel + consult + passport + visa else 0

/-- Source: Portaria 259/2014 [decreto] art. 25 n.º 3 (vigor 2024-09-14). Denúncia by the intern bars a new
application to PEPAC-MNE. -/
def barredFromReapplying (e : Ending) : Bool := e == .denunciaByIntern

/-- Source: Portaria 259/2014 [decreto] art. 25 n.º 4 (vigor 2024-09-14). The SG may conclude a new contract when the
contract ends within the first 30 consecutive days of execution. -/
def newContractPermitted (start ended : Date) : Bool := decide (ended.toDays < start.toDays + 30)

end Law.Acts.Portaria_259_2014.P007
