import Law.Common

/-!
# DL 166/2014 (PEPAL, Programa de Estágios Profissionais na Administração Local), batch 007

## Articles formalized
* Art. 4 (destinatários): registered unemployed, age ≤ 30 at the start of the traineeship (≤ 35 for persons with
  disability), qualification ≥ level 6 of the QNQ; n.º 2 waiver of the age limits; n.º 4 lower qualification for
  careers other than técnico superior.
* Art. 5 n.º 6: 5 % quota of the traineeships for persons with disability.
* Art. 8: selection deadline of four months from the notice, one extension of at most 30 working days, mandatory
  methods (curricular evaluation and individual interview), optional residence preference.
* Art. 10: automatic suspension (entity: ≤ 2 months; trainee: ≤ 6 months cumulative), no bolsa / meal payment while
  suspended, end date postponed but never beyond 18 months after the start.
* Art. 11: caducidade (5 consecutive / 10 interpolated unjustified absences, suspension days not counted), agreement,
  resolution with ≥ 30 days' notice and the compensation for the missing days.
* Art. 13: 12 months, not extendable.
* Art. 18: final evaluation on a 0-20 scale, communicated within 15 working days of the last day.
* Art. 20: certificate within 10 working days; tie-break preference (score ≥ 14, two years); reduced probation of
  180 days in LTFP art. 49 n.º 1 c).

## Modelling choices and readings
* Durations of art. 10 / 13 are counted in whole months from the start; the 18-month ceiling is `start + 18`.
* Working-day arithmetic depends on the holiday calendar, which the statute does not give: it is a parameter
  `addWD : Date → Nat → Date`. Calendar months use `addMonths` (same day number, valid for days ≤ 28).
* Art. 4 n.º 2: the waiver needs a "requerimento devidamente fundamentado" and a favourable DGAL opinion; both are
  `Bool` inputs (the grant itself is a decision, modelled as `waiverGranted`). The waiver covers both n.º 1 b) and
  n.º 5, so it removes the age limit entirely.
* Art. 4 n.º 4 says the programme "pode abranger" lower qualifications without a floor: modelled as a `Bool`
  `lowerQualAdmitted`, effective only for careers other than técnico superior (art. 1 n.º 2).
* Art. 5 n.º 6: the quota is met when reserved places ≥ 5 % of the total (exact, `100·r ≥ 5·n`); rounding is not
  stated. `quota_min_places` shows `⌈n/20⌉` is the least compliant number.
* Art. 10 n.º 1 a): "período não superior a dois meses" is read per suspension event; b) is cumulative.
* Art. 11 n.º 7: the compensation is counted in missing notice days (`30 − notice`); its value per day (bolsa) is a
  parameter. For the trainee, "reposição dos montantes pagos ou pagamento dos dias em falta" is an alternative the
  text does not resolve; only the day count is encoded.
* Art. 20 n.º 2: "a data mencionada no n.º 3 do artigo 18.º" is read as the day the evaluation is communicated
  (at the latest the 15-working-day deadline); the latest certificate date is computed from that deadline.
* Art. 20 n.º 5 reduces "para 180 dias" the period of LTFP art. 49 n.º 1 c) (240 days, técnico superior; read from
  the DB, `Lei 35/2014 [anexo] art. 49`), so it is modelled as applying only where c) applies, although the text
  says "no âmbito de carreiras gerais" (for assistente técnico, n.º 1 b), the period is already 180 days).
* Art. 20 n.º 3 speaks of "avaliação positiva" without a threshold; not needed for any computed rule (noted).

## Findings
* `maxLawfulSuspension`, `suspension_exceeds_slack`, `monthsCompletable`: depends on the reading.
  Art. 10 n.º 1 (wording in force since 2019-04-11) suspends the contract for up to «dois meses» for
  a fact of the entity (a)) and up to «seis meses» for a fact of the trainee (b)). By n.º 5 the
  suspension «não altera a sua duração, mas pode adiar a data do seu termo, desde que não ultrapasse
  18 meses após o seu início», and art. 13 fixes 12 months, so 6 months are left.
  - a) and b) add up within one traineeship, 2 + 6 = 8 months: a suspension of 7 or 8 months makes
    the 12 months impossible to complete (`monthsCompletable` < 12), although n.º 5 says that the
    duration does not change, and the article does not say what happens to the missing months;
  - the 18 months of n.º 5 also limit the suspensions, to 6 months in all: no month is lost. No
    defect.

## Left out
* Art. 5 n.ºs 1-5 (number of trainees fixed by portaria / despacho, distribution), art. 8 n.ºs 1, 5 (competence,
  parametrisation), art. 18 n.ºs 1-2 criteria and competence: organisational, noted only.
* Art. 11 n.º 2 b) and d) (impossibility, repeated breach) and n.º 4 (form of the agreement) are `Bool` inputs.
-/

namespace Law.Acts.DL_166_2014.P007

open Law

/-- Same calendar day `k` months later (the day is kept; valid for days ≤ 28). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-! ## Art. 4 — eligibility -/

/-- Careers relevant to art. 4 n.º 4 (art. 1 n.º 2 names técnico superior as the priority career). -/
inductive Career | tecnicoSuperior | other
  deriving DecidableEq, Repr

structure Candidate where
  registeredUnemployed : Bool   -- n.º 1 a): registered with the IEFP as unemployed
  ageAtStart : Nat              -- n.º 1 b): age at the start of the traineeship
  qualLevel : Nat               -- n.º 1 c): QNQ level
  disability : Bool             -- n.º 5
  deriving Repr

structure Application where
  career : Career
  waiverRequestReasoned : Bool  -- n.º 2: "requerimento devidamente fundamentado"
  dgalFavourable : Bool         -- n.º 2: "parecer favorável da DGAL"
  waiverGranted : Bool          -- n.º 2: the waiver is actually granted
  lowerQualAdmitted : Bool      -- n.º 4: the programme admits a lower qualification
  deriving Repr

/-- Source: DL 166/2014 [corpo] art. 4 n.º 1 b) (vigor 2019-04-11). General age limit: up to 30, inclusive. -/
def ageLimitGeneral : Nat := 30

/-- Source: DL 166/2014 [corpo] art. 4 n.º 5 (vigor 2019-04-11). Age limit of 35 for persons with disability. -/
def ageLimitDisability : Nat := 35

/-- Source: DL 166/2014 [corpo] art. 4 n.º 1 c) (vigor 2019-04-11). Minimum QNQ level 6 (licenciatura). -/
def minQualLevel : Nat := 6

/-- Source: DL 166/2014 [corpo] art. 4 n.º 2 (vigor 2019-04-11). The age waiver (n.º 1 b) and n.º 5) is effective only
on a reasoned request with a favourable DGAL opinion. -/
def ageWaived (a : Application) : Bool :=
  a.waiverRequestReasoned && a.dgalFavourable && a.waiverGranted

/-- Source: DL 166/2014 [corpo] art. 4 n.º 1 b) (vigor 2019-04-11). Age condition, with n.º 5 (35 for disability) and
the n.º 2 waiver. -/
def ageOk (c : Candidate) (a : Application) : Bool :=
  ageWaived a || c.ageAtStart ≤ (if c.disability then ageLimitDisability else ageLimitGeneral)

/-- Source: DL 166/2014 [corpo] art. 4 n.º 4 (vigor 2019-04-11). Qualification condition: level ≥ 6, or a lower level
admitted for a career other than técnico superior. -/
def qualOk (c : Candidate) (a : Application) : Bool :=
  decide (minQualLevel ≤ c.qualLevel) || (a.career != .tecnicoSuperior && a.lowerQualAdmitted)

/-- Source: DL 166/2014 [corpo] art. 4 n.º 1 (vigor 2019-04-11). The three requirements are cumulative. -/
def eligible (c : Candidate) (a : Application) : Bool :=
  c.registeredUnemployed && ageOk c a && qualOk c a

/-- A técnico superior traineeship never admits a qualification below level 6, whatever n.º 4 input. -/
theorem tecnicoSuperior_needs_level6 (c : Candidate) (a : Application)
    (h : a.career = .tecnicoSuperior) (hq : c.qualLevel < 6) : eligible c a = false := by
  simp [eligible, qualOk, h, minQualLevel]
  intro _ _; omega

/-- Without a waiver, disability raises the limit by exactly the ages 31-35. -/
theorem disability_window (c : Candidate) (a : Application) (hw : ageWaived a = false) :
    ageOk { c with disability := true } a = true ∧ ageOk { c with disability := false } a = false ↔
      30 < c.ageAtStart ∧ c.ageAtStart ≤ 35 := by
  simp [ageOk, hw, ageLimitDisability, ageLimitGeneral]
  exact And.comm

/-! ## Art. 5 n.º 6 — disability quota -/

/-- Source: DL 166/2014 [corpo] art. 5 n.º 6 (vigor 2019-04-11). 5 % of all traineeships of each edition are reserved
for persons with disability (exact comparison, no rounding stated). -/
def quotaMet (total reserved : Nat) : Bool := decide (5 * total ≤ 100 * reserved)

/-- The least compliant number of reserved places is `⌈total / 20⌉`. -/
theorem quota_min_places (n : Nat) :
    quotaMet n ((n + 19) / 20) = true ∧ ∀ r, r < (n + 19) / 20 → quotaMet n r = false := by
  simp only [quotaMet, decide_eq_true_eq, decide_eq_false_iff_not]
  constructor
  · omega
  · intro r hr; omega

/-! ## Art. 8 — selection procedure -/

/-- Source: DL 166/2014 [corpo] art. 8 n.º 2 (vigor 2019-04-11). Four months from the publication of the notice. -/
def selectionMonths : Nat := 4

/-- Source: DL 166/2014 [corpo] art. 8 n.º 3 (vigor 2019-04-11). One extension of at most 30 working days. -/
def maxExtensionWD : Nat := 30

/-- Source: DL 166/2014 [corpo] art. 8 n.º 3 (vigor 2019-04-11). Deadline for concluding selection, with an optional
single extension of `ext` working days (despacho of the minister, delegable). `none` if the extension is unlawful. -/
def selectionDeadline (addWD : Date → Nat → Date) (notice : Date) (ext : Option Nat) : Option Date :=
  let base := addMonths notice selectionMonths
  match ext with
  | none => some base
  | some k => if k ≤ maxExtensionWD then some (addWD base k) else none

/-- Source: DL 166/2014 [corpo] art. 8 n.º 4 (vigor 2019-04-11). Both methods are mandatory: curricular evaluation and
individual interview. (n.º 6: residence preference is optional and not a validity condition.) -/
def methodsOk (curricular interview : Bool) : Bool := curricular && interview

/-! ## Art. 13 / 10 — duration and suspension -/

/-- Source: DL 166/2014 [corpo] art. 13 (vigor 1900-01-01). The traineeship lasts 12 months, not extendable. -/
def durationMonths : Nat := 12

/-- Source: DL 166/2014 [corpo] art. 10 n.º 1 a) (vigor 2019-04-11). Entity-side suspension: at most two months. -/
def maxEntitySuspension : Nat := 2

/-- Source: DL 166/2014 [corpo] art. 10 n.º 1 b) (vigor 2019-04-11). Trainee-side suspension: at most six months
cumulative (illness, parental / adoption leave, accident). -/
def maxTraineeSuspension : Nat := 6

/-- Source: DL 166/2014 [corpo] art. 10 n.º 5 (vigor 2019-04-11). The end may not go beyond 18 months after the start. -/
def endCeilingMonths : Nat := 18

/-- Source: DL 166/2014 [corpo] art. 10 n.º 1 (vigor 2019-04-11). A suspension pattern (entity months, trainee months)
is within the limits of n.º 1. -/
def suspensionLawful (entity trainee : Nat) : Bool :=
  entity ≤ maxEntitySuspension && trainee ≤ maxTraineeSuspension

/-- Source: DL 166/2014 [corpo] art. 10 n.º 5 (vigor 2019-04-11). Month (from the start) of the end of the
traineeship: postponed by the suspension, capped at 18. -/
def endMonth (suspended : Nat) : Nat := min (durationMonths + suspended) endCeilingMonths

/-- Source: DL 166/2014 [corpo] art. 10 n.º 5 (vigor 2019-04-11). Months of traineeship that can actually be served. -/
def monthsCompletable (suspended : Nat) : Nat := endMonth suspended - suspended

/-- Source: DL 166/2014 [corpo] art. 10 n.º 3 (vigor 2019-04-11). Bolsa and meal payment are due only in months not
suspended. -/
def bolsaDue (suspendedThisMonth : Bool) : Bool := !suspendedThisMonth

/-- Largest suspension that n.º 1 allows if a) and b) add up. -/
def maxLawfulSuspension : Nat := maxEntitySuspension + maxTraineeSuspension

/-- Finding that depends on the reading: if the suspensions of n.º 1 a) and b) add up (8 months),
they exceed the 6 months that the 18-month ceiling leaves, and the 12 months cannot be completed
although n.º 5 says that the suspension does not alter the duration. No defect if n.º 5 also limits
the suspensions. -/
theorem suspension_exceeds_slack :
    suspensionLawful 2 6 = true ∧ maxLawfulSuspension = 8 ∧ monthsCompletable 8 = 10 ∧
    ∀ s, monthsCompletable s = durationMonths ↔ s ≤ endCeilingMonths - durationMonths := by
  refine ⟨by decide, rfl, by decide, ?_⟩
  intro s
  simp only [monthsCompletable, endMonth, durationMonths, endCeilingMonths]
  omega

/-! ## Art. 11 — termination -/

/-- Source: DL 166/2014 [corpo] art. 11 n.º 2 c) (vigor 1900-01-01). Five consecutive unjustified absence days. -/
def absConsecutive : Nat := 5

/-- Source: DL 166/2014 [corpo] art. 11 n.º 2 c) (vigor 1900-01-01). Ten interpolated unjustified absence days. -/
def absInterpolated : Nat := 10

/-- Inputs to art. 11 n.º 2. Absence counts already exclude suspension periods (n.º 3). -/
structure CaducityFacts where
  termElapsed : Bool             -- a)
  impossibility : Bool           -- b): supervening, absolute and definitive
  maxConsecutiveUnjust : Nat     -- c), excluding suspension days (n.º 3)
  totalUnjust : Nat              -- c), excluding suspension days (n.º 3)
  writtenNotice : Bool           -- c): written communication by the entity
  repeatedBreach : Bool          -- d)

/-- Source: DL 166/2014 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Caducidade grounds; c) as read with n.º 3. -/
def caducity (f : CaducityFacts) : Bool :=
  f.termElapsed || f.impossibility ||
  ((absConsecutive ≤ f.maxConsecutiveUnjust || absInterpolated ≤ f.totalUnjust) && f.writtenNotice) ||
  f.repeatedBreach

/-- Source: DL 166/2014 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Minimum notice for resolution (registered letter,
reasoned): 30 days. -/
def resolutionNotice : Nat := 30

/-- Source: DL 166/2014 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Resolution is regular with registered letter,
reasons stated and ≥ 30 days' notice. -/
def resolutionRegular (registered reasoned : Bool) (notice : Nat) : Bool :=
  registered && reasoned && decide (resolutionNotice ≤ notice)

/-- Source: DL 166/2014 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Missing notice days giving rise to compensation
under n.º 7 (zero when the notice is respected: no indemnity). -/
def missingDays (notice : Nat) : Nat := resolutionNotice - notice

/-- Source: DL 166/2014 [corpo] art. 11 n.º 7 a) (vigor 1900-01-01). Compensation due by the entity: the amount for
the missing days, at a daily value `daily` (parameter). -/
def entityCompensation (daily : Cents) (notice : Nat) : Cents := daily * (missingDays notice : Int)

/-- Compensation is due exactly when the notice is short. -/
theorem compensation_iff_short (notice : Nat) : 0 < missingDays notice ↔ notice < 30 := by
  simp [missingDays, resolutionNotice]; omega

/-! ## Art. 18 / 20 — evaluation, certificate, preferences -/

/-- Source: DL 166/2014 [corpo] art. 18 n.º 2 (vigor 2019-04-11). Scale of 0 to 20 valores. -/
def validScore (s : Nat) : Bool := decide (s ≤ 20)

/-- Source: DL 166/2014 [corpo] art. 18 n.º 3 (vigor 2019-04-11). Result communicated in writing within 15 working
days of the last day of the traineeship. -/
def evaluationDeadline (addWD : Date → Nat → Date) (lastDay : Date) : Date := addWD lastDay 15

/-- Source: DL 166/2014 [corpo] art. 20 n.º 2 (vigor 2019-04-11). Certificate within 10 working days after the date of
art. 18 n.º 3 (here: the latest communication date). -/
def certificateDeadline (addWD : Date → Nat → Date) (lastDay : Date) : Date :=
  addWD (evaluationDeadline addWD lastDay) 10

/-- Source: DL 166/2014 [corpo] art. 20 n.º 4 (vigor 2019-04-11). Minimum score for the preferences: 14. -/
def preferenceScore : Nat := 14

/-- Source: DL 166/2014 [corpo] art. 20 n.º 4 (vigor 2019-04-11). Two-year window after the end of the traineeship. -/
def preferenceYears : Nat := 2

/-- Source: DL 166/2014 [corpo] art. 20 n.º 4 (vigor 2019-04-11). Tie-break preference in a competition: score ≥ 14,
competition of the same promoting entity, técnico superior post matching the traineeship, application within two
years of the end; it only acts on equal classification. -/
def tieBreakPreference (score : Nat) (sameEntity tsPost functionsMatch : Bool)
    (traineeEnd application : Date) : Bool :=
  decide (preferenceScore ≤ score) && sameEntity && tsPost && functionsMatch &&
  decide (application ≤ addMonths traineeEnd (12 * preferenceYears))

/-- Source: Lei 35/2014 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Probation in an indefinite public employment
contract: 90 / 180 / 240 days for assistente operacional / assistente técnico / técnico superior. -/
inductive GeneralCareer | assistenteOperacional | assistenteTecnico | tecnicoSuperior
  deriving DecidableEq, Repr

/-- Source: Lei 35/2014 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Base probation period in days. -/
def ltfpProbation : GeneralCareer → Nat
  | .assistenteOperacional => 90
  | .assistenteTecnico => 180
  | .tecnicoSuperior => 240

/-- Source: DL 166/2014 [corpo] art. 20 n.º 5 (vigor 2019-04-11). Former trainee with score ≥ 14 hired within two
years on an indefinite contract: the period of LTFP art. 49 n.º 1 c) is reduced to 180 days. -/
def probation (c : GeneralCareer) (score : Nat) (withinTwoYears : Bool) : Nat :=
  if c = .tecnicoSuperior && decide (preferenceScore ≤ score) && withinTwoYears then 180 else ltfpProbation c

/-- The reduction is worth 60 days for técnico superior and nothing elsewhere. -/
theorem probation_reduction (c : GeneralCareer) (s : Nat) (w : Bool) :
    ltfpProbation c - probation c s w = if c = .tecnicoSuperior ∧ 14 ≤ s ∧ w = true then 60 else 0 := by
  cases c <;> cases w <;> by_cases h : 14 ≤ s <;> simp [probation, ltfpProbation, preferenceScore, h]

end Law.Acts.DL_166_2014.P007
