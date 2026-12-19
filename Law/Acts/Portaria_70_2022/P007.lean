import Law.Common

/-!
# Portaria 70/2022: cursos de Aprendizagem e Aprendizagem + (selected articles)

## Articles formalized
* 3: access conditions (level 4 Aprendizagem: 9.º ano and age ≤ 29; level 5 Aprendizagem +: age 18-29 and one of
  alíneas a)-c); over-29 admission with IEFP authorization (n.º 4); under-18 admission (n.º 5)).
* 4: size of training groups (15-20 / 15-30) and the authorized exception.
* 7 n.ºs 2, 4, 6, 7: extra hours (PAF 12-18 h, up to 250 h support, up to 18 h project), three periods, weekly load
  30-35 h with daily caps 6 / 7 h. The base loads of anexos I and II are not in the batch text and are parameters.
* 10: 0-20 scale, composition of the final jury, request for a new PAF.
* 11: progression, access to the PAF, period grade `0,20 FSC + 0,20 FC + 0,40 FT + 0,20 FCT`, final grade
  `0,75 CFP + 0,25 PAF`, pass marks.
* 12: Aprendizagem + grade `0,10 FGC + 0,55 FT + 0,20 FCT + 0,15 TP` and pass marks.
* 13: full and partial certificates, 10.º / 11.º ano equivalence, level-5 condition for case 3 n.º 3 b).
* 24: transitional regime (courses running at entry into force or starting within 90 days follow Portaria
  1497/2008); n.º 2 certificates.
* 26: entry into force on the first business day after publication; SIGO effects 90 days later.

## Modelling choices and readings
* Grades are in hundredths of a value (10 valores = 1000). Weighted formulas are kept exact (scaled numerators);
  the Portaria states no rounding rule, so none is applied. Component grades that are means of UC/UFCD are
  handled by `meanAtLeast` (sum ≥ threshold × count) and `all_ge_mean`.
* Judgment facts ("circunstâncias excecionais, devidamente fundamentadas", "condições pedagógicas adequadas",
  "particular vulnerabilidade social", "sempre que possível", authorizations) are `Bool` inputs.
* 3 n.º 5: "mediante autorização da Direção-Geral dos Estabelecimentos Escolares no caso da alínea b)" is read in two
  ways: (A) under-18 admission is open under any alínea of n.º 3, with DGEstE authorization required only under b);
  (B) under-18 admission exists only under b), with DGEstE authorization. `under18_readings_differ` gives the exact
  cases (a minor qualifying only under a) or c)). Reading B is suggested by the "sem prejuízo do disposto no n.º 5"
  in alínea b) only. Not a finding: n.º 5 is an exception to be authorized, so the gap only decides who authorizes.
* 7 n.º 7: "entre as trinta e as trinta e cinco horas, não podendo exceder as seis ou sete horas diárias
  respetivamente" pairs 30 h with 6 h/day and 35 h with 7 h/day; for 31-34 h the cap is not stated. Two readings:
  lenient (7 h unless the week is 30 h) and strict (6 h unless the week is 35 h). `strict_needs_six_days` shows that
  under the strict reading a 31-34 h week cannot fit in five days. Recorded as a reading, not a finding.
* 10 n.º 4: whether "por motivos justificados" qualifies only absence or also failure is a flag
  (`justifiedQualifiesBoth`); `retake_readings_differ`.
* 24 n.º 2: "emitidos antes da entrada em vigor da referida portaria": the nearest antecedent is Portaria 782/2009;
  the other reading is the present Portaria. Both are encoded with the cut-off date as a parameter (the entry into
  force of Portaria 782/2009 was not read from the DB and is not stated here). Note only.
* 26 n.º 1: holidays are an input predicate; business day = Monday-Friday and not a holiday.
  `entry_into_force_2022` checks the computed date (2022-02-03) against the DB `vigor` of art. 24.

## Notes (not findings)
* 11 n.º 5 and 12 n.º 6 (final grade ≥ 10) are implied by the other pass marks (`art11_final_pass_implied`,
  `art12_final_pass_implied`); conversely the PAF / project minimum is not implied by the final grade
  (`art11_paf_minimum_not_redundant`, `art12_tp_minimum_not_redundant`).
* Weights sum to 1 in both formulas (`art11_weights_sum`, `art12_weights_sum`).

## Left out
* Anexos I-III (hour tables, certificate models) are not in the batch text. 7 n.º 5 (extra FCT beyond the anexo II
  ceiling) needs the anexo II ceilings: modelled only as a flag-guarded allowance. 13 n.º 5 (registration in the
  Passaporte Qualifica) has no condition to decide beyond the reference.
-/

namespace Law.Acts.Portaria_70_2022.P007

open Law

/-- 10 valores in hundredths. -/
def passMark : Nat := 1000

/-- Source: Portaria 70/2022 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). Summative grades lie on the 0-20 scale. -/
def validGrade (g : Nat) : Bool := g ≤ 2000

/-- The mean of a list of grades is at least `t` (exact, no division). -/
def meanAtLeast (l : List Nat) (t : Nat) : Bool := t * l.length ≤ l.sum

theorem all_ge_mean (l : List Nat) (t : Nat) (h : ∀ g ∈ l, t ≤ g) : meanAtLeast l t = true := by
  unfold meanAtLeast
  simp only [decide_eq_true_eq]
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.length_cons, List.sum_cons]
    have hx := h x (List.mem_cons_self ..)
    have := ih (fun g hg => h g (List.mem_cons_of_mem _ hg))
    rw [Nat.mul_succ]; omega

/-! ## Art. 3: access -/

inductive Course | aprendizagem | aprendizagemPlus
  deriving DecidableEq, Repr

/-- Source: Portaria 70/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Level-4 Aprendizagem: cumulatively 9.º ano
(or equivalent) and age ≤ 29 at the start of training. -/
def eligibleLevel4 (age : Nat) (has9thGrade : Bool) : Bool := has9thGrade && age ≤ 29

/-- Alíneas of 3 n.º 3. -/
structure Level5Quals where
  /-- a) secondary course or equivalent -/
  secondary : Bool
  /-- b) basic level completed and attending a secondary-level education/training modality or RVCC -/
  basicAndAttendingSecondary : Bool
  /-- c) level-5 / DET / higher-education diploma and seeking requalification -/
  higherAndRequalifying : Bool

def Level5Quals.any (q : Level5Quals) : Bool := q.secondary || q.basicAndAttendingSecondary || q.higherAndRequalifying

/-- Source: Portaria 70/2022 [decreto] art. 3 n.ºs 3-5 (vigor 1900-01-01). Level-5 Aprendizagem +: one of a)-c) and age
18-29; over 29 with IEFP authorization (n.º 4); under 18, within compulsory schooling, by n.º 5 under reading A
(`readingB = false`: any alínea, DGEstE authorization only under b)) or B (only under b), with DGEstE authorization). -/
def eligibleLevel5 (readingB : Bool) (age : Nat) (q : Level5Quals)
    (iefpAuth : Bool) (compulsorySchooling : Bool) (dgesteAuth : Bool) : Bool :=
  q.any &&
  (if age < 18 then
      compulsorySchooling &&
      (if readingB then q.basicAndAttendingSecondary && dgesteAuth
       else (q.secondary || q.higherAndRequalifying) || (q.basicAndAttendingSecondary && dgesteAuth))
   else if age ≤ 29 then true
   else iefpAuth)

/-- The two readings of 3 n.º 5 differ exactly for a minor who qualifies under a) or c) but not (with authorization)
under b). -/
theorem under18_readings_differ (age : Nat) (q : Level5Quals) (i c d : Bool) :
    eligibleLevel5 false age q i c d ≠ eligibleLevel5 true age q i c d ↔
      (age < 18 ∧ c = true ∧ (q.secondary || q.higherAndRequalifying) = true ∧
        (q.basicAndAttendingSecondary && d) = false) := by
  cases q with
  | mk a b cc =>
    unfold eligibleLevel5 Level5Quals.any
    by_cases h1 : age < 18 <;> by_cases h2 : age ≤ 29 <;>
      cases a <;> cases b <;> cases cc <;> cases c <;> cases d <;> cases i <;> simp [h1, h2]

/-- Reading B is never wider than reading A. -/
theorem readingB_le_readingA (age : Nat) (q : Level5Quals) (i c d : Bool) :
    eligibleLevel5 true age q i c d = true → eligibleLevel5 false age q i c d = true := by
  cases q with
  | mk a b cc =>
    unfold eligibleLevel5 Level5Quals.any
    by_cases h1 : age < 18 <;> by_cases h2 : age ≤ 29 <;>
      cases a <;> cases b <;> cases cc <;> cases c <;> cases d <;> cases i <;> simp [h1, h2]

/-! ## Art. 4: training groups -/

/-- Source: Portaria 70/2022 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Minimum and maximum trainees per group. -/
def groupBounds : Course → Nat × Nat
  | .aprendizagem => (15, 20)
  | .aprendizagemPlus => (15, 30)

/-- Source: Portaria 70/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). A group is admissible within the bounds, or
outside them in exceptional, justified circumstances with adequate pedagogical conditions and IEFP authorization. -/
def groupAdmissible (c : Course) (n : Nat) (exceptionalJustified pedagogicallyAdequate iefpAuth : Bool) : Bool :=
  ((groupBounds c).1 ≤ n && n ≤ (groupBounds c).2) ||
  (exceptionalJustified && pedagogicallyAdequate && iefpAuth)

/-! ## Art. 7: hours -/

/-- Source: Portaria 70/2022 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Aprendizagem total: anexo I load (parameter)
plus 12-18 h for the PAF plus up to 250 h of support/civic activities. -/
def aprendizagemHoursOk (anexoI pafHours extraHours total : Nat) : Bool :=
  12 ≤ pafHours && pafHours ≤ 18 && extraHours ≤ 250 && total = anexoI + pafHours + extraHours

/-- Source: Portaria 70/2022 [decreto] art. 7 n.ºs 4-5 (vigor 1900-01-01). Aprendizagem + total: anexo II load
(parameter) plus up to 18 h for the project; extra FCT beyond the anexo II ceiling only if essential and in the
individual activity plan, up to the FCT ceiling (both parameters). -/
def aprendizagemPlusHoursOk (anexoII projectHours extraFct fctCeilingRoom : Nat) (essentialAndPlanned : Bool)
    (total : Nat) : Bool :=
  projectHours ≤ 18 && (extraFct = 0 || (essentialAndPlanned && extraFct ≤ fctCeilingRoom)) &&
  total = anexoII + projectHours + extraFct

/-- Source: Portaria 70/2022 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Aprendizagem courses have three periods. -/
def aprendizagemPeriods : Nat := 3

/-- Source: Portaria 70/2022 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Daily cap for a weekly load, under the lenient
(7 h unless the week is 30 h) or strict (6 h unless the week is 35 h) reading of "respetivamente". -/
def dailyCap (strict : Bool) (weekly : Nat) : Nat :=
  if strict then (if weekly = 35 then 7 else 6) else (if weekly = 30 then 6 else 7)

/-- Source: Portaria 70/2022 [decreto] art. 7 n.º 7 (vigor 1900-01-01). A weekly schedule (hours per day) is valid if
the week totals 30-35 h and no day exceeds the cap. -/
def scheduleOk (strict : Bool) (days : List Nat) : Bool :=
  let w := days.sum
  30 ≤ w && w ≤ 35 && days.all (· ≤ dailyCap strict w)

/-- The pairing is consistent at the endpoints: 5 × 6 = 30 and 5 × 7 = 35. -/
theorem endpoints_fit_five_days :
    scheduleOk true [6,6,6,6,6] = true ∧ scheduleOk false [7,7,7,7,7] = true := by decide

/-- Under the strict reading a 31-34 h week cannot be done in five days. -/
theorem strict_needs_six_days (a b c d e : Nat) (h : scheduleOk true [a,b,c,d,e] = true) :
    a + b + c + d + e = 30 ∨ a + b + c + d + e = 35 := by
  simp [scheduleOk, dailyCap] at h
  split at h <;> omega

/-! ## Art. 10: evaluation and jury -/

/-- Source: Portaria 70/2022 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Jury of the final evaluation: chaired by the
pedagogical head, with the FCT tutor whenever possible and compulsorily a trainer of another component (unless
sector regulation sets the PAF jury, n.º 5). -/
def juryOk (sectorRegulated sectorRuleMet : Bool) (chairIsPedagogicalHead tutorIncluded tutorPossible
    trainerOfOtherComponent : Bool) : Bool :=
  if sectorRegulated then sectorRuleMet
  else chairIsPedagogicalHead && (tutorIncluded || !tutorPossible) && trainerOfOtherComponent

/-- Source: Portaria 70/2022 [decreto] art. 10 n.º 4 (vigor 1900-01-01). A trainee may request a new PAF in writing
after failing or not attending; `justifiedQualifiesBoth` says whether "por motivos justificados" also governs
failure. -/
def mayRequestNewPaf (justifiedQualifiesBoth : Bool) (failed absent justified inWriting : Bool) : Bool :=
  inWriting &&
  (if justifiedQualifiesBoth then (failed || absent) && justified
   else failed || (absent && justified))

theorem retake_readings_differ (f a j w : Bool) :
    mayRequestNewPaf true f a j w ≠ mayRequestNewPaf false f a j w ↔ (w = true ∧ f = true ∧ j = false) := by
  cases f <;> cases a <;> cases j <;> cases w <;> decide

/-! ## Art. 11: Aprendizagem -/

/-- Source: Portaria 70/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Progression: ≥ 10 in every component at the
end of the period. -/
def progresses (components : List Nat) : Bool := components.all (passMark ≤ ·)

/-- Source: Portaria 70/2022 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Access to the PAF: ≥ 10 in every UC/UFCD up
to the end of the 3rd period and in the FCT. -/
def mayTakePaf (ucs : List Nat) (fct : Nat) : Bool := ucs.all (passMark ≤ ·) && passMark ≤ fct

/-- Source: Portaria 70/2022 [decreto] art. 11 n.º 4 b) (vigor 1900-01-01). 100 × period grade
= 20 FSC + 20 FC + 40 FT + 20 FCT. -/
def periodNum (fsc fc ft fct : Nat) : Nat := 20 * fsc + 20 * fc + 40 * ft + 20 * fct

theorem art11_weights_sum : 20 + 20 + 40 + 20 = 100 := rfl

/-- Source: Portaria 70/2022 [decreto] art. 11 n.º 4 c) (vigor 1900-01-01). 400 × final grade
= Σ(100 × period grades) + 100 × PAF, i.e. 0,75 × mean of the 3 periods + 0,25 × PAF. -/
def aprFinalNum (p1 p2 p3 : Nat) (paf : Nat) : Nat := p1 + p2 + p3 + 100 * paf

/-- Source: Portaria 70/2022 [decreto] art. 11 n.ºs 3 e 5 (vigor 1900-01-01). Completion: PAF ≥ 10 and final ≥ 10. -/
def aprCompletes (p1 p2 p3 : Nat) (paf : Nat) : Bool :=
  passMark ≤ paf && 400 * passMark ≤ aprFinalNum p1 p2 p3 paf

/-- A period whose components are all ≥ 10 has a period grade ≥ 10. -/
theorem period_ge_of_components (fsc fc ft fct : Nat)
    (h1 : passMark ≤ fsc) (h2 : passMark ≤ fc) (h3 : passMark ≤ ft) (h4 : passMark ≤ fct) :
    100 * passMark ≤ periodNum fsc fc ft fct := by
  unfold periodNum passMark at *; omega

/-- 11 n.º 5 is implied by n.ºs 1 and 3: periods ≥ 10 and PAF ≥ 10 give a final ≥ 10. -/
theorem art11_final_pass_implied (p1 p2 p3 : Nat) (paf : Nat)
    (h1 : 100 * passMark ≤ p1) (h2 : 100 * passMark ≤ p2) (h3 : 100 * passMark ≤ p3) (hp : passMark ≤ paf) :
    aprCompletes p1 p2 p3 paf = true := by
  unfold aprCompletes aprFinalNum passMark at *; simp; omega

/-- The PAF minimum is not redundant: a PAF of 4 with three 20-periods gives a final of 16 but no completion. -/
theorem art11_paf_minimum_not_redundant :
    400 * passMark ≤ aprFinalNum 200000 200000 200000 400 ∧ aprCompletes 200000 200000 200000 400 = false := by
  decide

/-! ## Art. 12: Aprendizagem + -/

/-- Source: Portaria 70/2022 [decreto] art. 12 n.º 5 (vigor 1900-01-01). 100 × final grade
= 10 FGC + 55 FT + 20 FCT + 15 TP. -/
def plusFinalNum (fgc ft fct tp : Nat) : Nat := 10 * fgc + 55 * ft + 20 * fct + 15 * tp

theorem art12_weights_sum : 10 + 55 + 20 + 15 = 100 := rfl

/-- Source: Portaria 70/2022 [decreto] art. 12 n.ºs 1-4, 6 (vigor 1900-01-01). Completion: every UC/UFCD ≥ 10, FCT ≥ 10,
project ≥ 10, final ≥ 10; FGC and FT are the means of their UC/UFCD (n.º 2). -/
def plusCompletes (fgcUcs ftUcs : List Nat) (fgc ft fct tp : Nat) : Bool :=
  fgcUcs.all (passMark ≤ ·) && ftUcs.all (passMark ≤ ·) && passMark ≤ fct && passMark ≤ tp &&
  100 * passMark ≤ plusFinalNum fgc ft fct tp

/-- 12 n.º 6 is implied by the other minimums (given that component grades are ≥ 10 as means of UC ≥ 10). -/
theorem art12_final_pass_implied (fgc ft fct tp : Nat)
    (h1 : passMark ≤ fgc) (h2 : passMark ≤ ft) (h3 : passMark ≤ fct) (h4 : passMark ≤ tp) :
    100 * passMark ≤ plusFinalNum fgc ft fct tp := by
  unfold plusFinalNum passMark at *; omega

/-- The project minimum is not redundant: TP = 0 with 20 elsewhere still yields a final of 17. -/
theorem art12_tp_minimum_not_redundant :
    100 * passMark ≤ plusFinalNum 2000 2000 2000 0 ∧ plusCompletes [2000] [2000] 2000 2000 2000 0 = false := by
  decide

/-! ## Art. 13: certificates -/

inductive Certificate | full | partialUnits | partial10th | partial11th | none
  deriving DecidableEq, Repr

/-- Source: Portaria 70/2022 [decreto] art. 13 n.ºs 1-3 (vigor 1900-01-01). Certificate due: full on completion;
otherwise for Aprendizagem a period-2 (11.º ano) or period-1 (10.º ano) partial certificate when the period grade is
≥ 10; otherwise a partial certificate if at least one UC/UFCD (or the FCT) was completed with ≥ 10. -/
def certificate (c : Course) (completed : Bool) (period1 period2 : Option Nat) (unitsPassed : Nat) :
    Certificate :=
  if completed then .full
  else if c == .aprendizagem && (match period2 with | some p => decide (100 * passMark ≤ p) | none => false) then
    .partial11th
  else if c == .aprendizagem && (match period1 with | some p => decide (100 * passMark ≤ p) | none => false) then
    .partial10th
  else if 0 < unitsPassed then .partialUnits
  else .none

/-- Source: Portaria 70/2022 [decreto] art. 13 n.º 4 (vigor 1900-01-01). In case 3 n.º 3 b) the level-5 qualification
requires completion of the secondary level. -/
def level5Awarded (admittedUnderB courseCompleted secondaryCompleted : Bool) : Bool :=
  courseCompleted && (!admittedUnderB || secondaryCompleted)

/-! ## Arts. 24 and 26: entry into force and transition -/

/-- First business day (Mon-Fri, not a holiday) strictly after `t`, searching `fuel` days. -/
def firstBusinessAfter (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let n := t.addDays 1
    if n.weekday < 5 && !holiday n then n else firstBusinessAfter holiday n fuel

/-- Source: Portaria 70/2022 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Entry into force: first business day after
publication. -/
def entryIntoForce (holiday : Date → Bool) (published : Date) : Date := firstBusinessAfter holiday published 14

/-- Publication date of Portaria 70/2022 (DR n.º 23/2022, Série I, 2022-02-02, from the DB header). -/
def published : Date := ⟨2022, 2, 2⟩

/-- Source: Portaria 70/2022 [decreto] art. 26 n.º 2 (vigor 1900-01-01). SIGO-related operation takes effect 90 days
after entry into force (electronic certificates of art. 14: once SIGO is ready, a `Bool`). -/
def sigoEffective (entry : Date) (today : Date) (isArt14ElectronicCert sigoReady : Bool) : Bool :=
  if isArt14ElectronicCert then sigoReady else decide ((entry.addDays 90) ≤ today)

/-- Wednesday 2022-02-02 → Thursday 2022-02-03 (no holiday that day), matching the DB vigor of art. 24. -/
theorem entry_into_force_2022 (holiday : Date → Bool) (h : holiday ⟨2022, 2, 3⟩ = false) :
    entryIntoForce holiday published = ⟨2022, 2, 3⟩ := by
  have e : published.addDays 1 = ⟨2022, 2, 3⟩ := by decide +kernel
  have w : Date.weekday ⟨2022, 2, 3⟩ = 3 := by decide +kernel
  unfold entryIntoForce firstBusinessAfter
  simp [e, h, w]

/-- Source: Portaria 70/2022 [decreto] art. 24 n.º 1 (vigor 2022-02-03). A course follows the old regime (Portaria
1497/2008 and Despacho 500/2022) if running at entry into force or started up to 90 days after it. -/
def oldRegimeApplies (entry : Date) (start : Date) : Bool :=
  start.toDays ≤ entry.toDays + 90

theorem transition_cutoff :
    oldRegimeApplies ⟨2022, 2, 3⟩ ⟨2022, 5, 4⟩ = true ∧ oldRegimeApplies ⟨2022, 2, 3⟩ ⟨2022, 5, 5⟩ = false := by
  decide

/-- Source: Portaria 70/2022 [decreto] art. 24 n.º 2 (vigor 2022-02-03). Anexo III of Portaria 782/2009 applies to
aprendizagem certificates issued before the entry into force of "a referida portaria"; `cutoff` is that date under the
chosen reading (Portaria 782/2009, or the present Portaria). -/
def annex782Applies (cutoff issued : Date) : Bool := decide (issued < cutoff)

end Law.Acts.Portaria_70_2022.P007
