import Law.Common

/-!
# DLR 23/2023/A batch 025 — Azores teaching-career statute (ECD-RAA): time recovery (decreto
arts. 2, 3-A, 4), recruitment, provisional bond and accompaniment period, progression, evaluation,
bonifications for degrees, remuneration of other functions and hourly pay (anexo)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[decreto] art. 2`: inter-career time recovery, capped at three years; first tranche on
  2024-03-31 (50 %, or all up to 365 days when the total is under 730 days), remainder after the
  next change of escalão; who is covered (`firstTranche`, `secondTranche`, `art2Covered`).
* `[decreto] art. 3-A`: recovery of the frozen periods 2005-08-30..2007-12-31 and
  2011-01-01..2017-12-31 in four tranches (599 + 3 × 598 days), carry-over, 365-day minimum stay,
  Madeira-origin teachers, termination (`schedule3A`, `recoveredAt`, `minStayOk`).
* `[decreto] art. 4`: transitional option for pre-school / 1.º ciclo monodocência teachers aged 51+
  (`art4Eligible`, `OptionArt4`, `optionActive`, dispensation ≤ 2 school years with 35 h/week).
* `[anexo] art. 9` n.os 4–5: 30-day homologation deadline and the two-specialist review.
* `[anexo] art. 28`: antecedence of leave requests (10 / 30 / 15 days), 5 working or 8 consecutive
  days to notify the decision, liminar rejection when the applicant misses a deadline.
* `[anexo] art. 35`: general admission requirements, health document dispensed after interruptions
  ≤ 180 days, Portuguese-language test (mandatory / waived), its three-member jury.
* `[anexo] art. 37`: eliminatory medical exam, 10 working-day appeal without suspensive effect.
* `[anexo] art. 40`: staffing references ⌈pupils / 18⌉ and classes of 20, three-year indicator.
* `[anexo] art. 42`: conversion of the provisional open-ended contract and when the accompaniment
  period is deemed fulfilled by prior fixed-term service.
* `[anexo] arts. 43, 44, 45`: accompaniment period outcomes by menção, 30-day programme approval,
  suspension causes, end after ≥ 90 days of lessons with conversion on day 1 of the next month,
  eligibility and monthly 15 % gratification of the professor acompanhante.
* `[anexo] art. 58`: ten escalões of four years except the fifth (two), extra period after a
  menção below Bom, effect on the first day of the next month.
* `[anexo] art. 62`: evaluation thresholds (90 lesson days; fixed-term biennial with 120 days per
  year; annual on request; exemption one year before retirement; last escalão quadrennial).
* `[anexo] art. 64`: evaluation commission composition and majority of its members.
* `[anexo] art. 68`: reclamação (10 / 15 working days) and recurso (5 working days, suspensive,
  30-day decision).
* `[anexo] art. 69`: effects of each menção (−1 year, −6 months, counts, antiguidade only, not
  counted and bars contracts), Excelente bonus vs prize, transfer after 2 consecutive / 3 interpolated
  Insuficiente.
* `[anexo] art. 70` n.os 3, 5, 6: 60-day deadline after late delivery, uncounted delay, interim
  evaluation, interim ≥ Bom supersedes.
* `[anexo] art. 71`: executive-organ evaluation weights (competences ≤ 30 %, goals ≥ 70 %),
  ≥ 5 competences and ≥ 3 goals, cessation the day after an Insuficiente notification.
* `[anexo] arts. 72, 73`: service-time bonifications for master's / doctorate / DESE degrees,
  sabbatical exclusions and the deduction rule.
* `[anexo] art. 78`: 15 % of index 100 for other educational functions and for mediated recurrent
  teaching.
* `[anexo] art. 79`: hourly pay formulas (Rb × 12)/(52 × N) and (Rb × 14)/(36 × N).

## Triaged
* `[anexo] art. 34` (organisational: the concurso is annual and has a centralised phase; the rules
  are left to a separate regulation).

## Modelling choices
* Day counts (continuous or working, as the text says) are `Nat` inputs; dates use `Law.Date`.
* The value of index 100 of the salary scale (anexo I) and the Rb of each escalão are parameters.
* Percentages: 15 % is `15000` milli-percent; amounts are kept exact via `Law.scaled`
  (units of 10⁻⁵ cent). Hourly rates are kept as exact fractions and compared by
  cross-multiplication.
* "até três anos" (art. 2) is read as a cap of `3 * 365 = 1095` days on the recoverable time;
  "50 %" of an odd number of days is floored (the text does not round).
* Judgement facts (habilitação, robustez física, "domínio diretamente relacionado", serving in the
  regional system...) are `Bool` inputs.
* The school-year start (art. 42 n.º 2) is an input date; the statute in this batch does not fix it.

## Theorems
* `firstTranche_continuous_730`, `firstTranche_ge_half`, `firstTranche_le_cap`,
  `tranches_sum`: art. 2 n.º 1 a) has no cliff at 730 days; the "salvo" branch is never worse.
* `schedule3A_total`, `frozen_days`, `recovered_lt_frozen`: art. 3-A returns 2393 of the 3411
  calendar days of the two freezing periods.
* `art2_sum_of_escaloes`, `career_to_top`: art. 58 n.º 4 gives 38 years for all ten escalões
  (34 to reach the tenth).
* `excelente_fifth_meets_min_stay`: the shortest progression module (fifth escalão with
  Excelente, 12 months) still respects art. 3-A n.º 3's 365-day minimum.
* `art28_readings_differ`: "cinco dias úteis ou oito dias consecutivos" read as alternative vs
  cumulative.
* `staffing_ceiling`: art. 40 n.º 1 a) cliff at multiples of 18.
* `conversion_dates_differ` (note): art. 42 n.º 2 vs art. 44 n.º 3.
* `weights_redundant`: art. 71 n.º 7's two limits are one constraint once weights sum to 100.
* `doctorate_path_independent`, `doctorate_path_dependent_short_lic` (note).
* `sabbatical_master_literal_gap` (FINDING, depends on the reading),
  `sabbatical_master_intended`.
* `art73_net_zero_after_master`: art. 73 n.º 4 wipes the DESE bonus after any art. 72 bonus.
* `letivo_hourly_gt_normal`, `formador_coeff_gt_normal`.

## Findings
* DLR 23/2023/A [anexo] art. 72 n.º 4 (depends on the reading): «especificamente para a aquisição da
  formação a que se referem os n.os 2 e 3, de licença sabática ou de regime de equiparação a
  bolseiro, não beneficia da bonificação ali prevista». N.º 3 only extends n.os 1–2 to teachers
  dispensed from professionalização. If «n.os 2 e 3» is taken literally (`bonus72Literal`), the
  sabbatical exclusion covers every doctorate and the master's of dispensed teachers, but not the
  master's (n.º 1) of an ordinary professionalised teacher: the latter keeps the 2-year bonus after
  a sabbatical, while a dispensed teacher in the same situation loses it
  (`sabbatical_master_literal_gap`). If the exclusion also covers the master's of n.º 1, because n.º
  3 brings n.º 1 in or the reference should be to n.os 1 to 3 (`bonus72Intended`), both lose it and
  the defect disappears; nor is there one if the difference is a choice of the law. The text does
  not settle it. Compare art. 73 n.º 3, which excludes the bonus of its own preceding number.

## Notes (not findings)
* Art. 42 n.º 2 converts the provisional contract "no primeiro dia do ano escolar imediato";
  art. 44 n.º 3 converts it "no dia 1 do mês seguinte" to the first evaluation. The dates differ
  unless the evaluation falls in the month before the school year starts
  (`conversion_dates_differ`). Art. 44 is the article on interrupted periods and can be read as
  the special rule for them, so this is recorded as a note.
* Art. 72 n.º 2: a teacher with a licenciatura shorter than four years gets no master's bonus
  (n.º 1) but gets 2 years for a later doctorate "com mestrado", against 4 years for a direct
  doctorate (`doctorate_path_dependent_short_lic`). Plausibly intended; noted.
* Art. 28: an executive-organ member requesting leave for training abroad falls under both n.º 2
  (30 days, to the executive organ) and n.º 3 (15 days, to the direção regional); the text does not
  say which prevails. `requiredAntecedence` applies the stricter 30 days.
* Art. 68 n.º 2 does not say knowledge of what starts the 5-day recurso period (the homologation or
  the reclamação decision); the trigger is an input.
* Art. 71 n.º 7 "máxima de 30 %" / "mínima de 70 %" are redundant once the two weights sum to 100.

## Left out
Art. 4 a) (reduction under art. 117, not in this batch), art. 73 n.º 1 (target escalão depends on
the ingress rules, not in this batch), art. 78 n.º 3 (fixed by another diploma), art. 79 N for
lective service (art. 111, not in this batch; a parameter here).
-/

namespace Law.Acts.DLR_23_2023_A.P025

open Law

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

theorem firstOfNextMonth_after (t : Date) (h : t.valid = true) : t < firstOfNextMonth t := by
  unfold firstOfNextMonth Date.valid at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨_, hm⟩, _⟩, hd⟩ := h
  have hd31 : t.d ≤ 31 := by
    unfold Date.daysInMonth at hd; split at hd <;> (try split at hd) <;> omega
  split <;> show Date.key _ < Date.key _ <;> simp only [Date.key] <;> omega

/-! ## Qualitative evaluation grades -/

inductive Mencao | excelente | muitoBom | bom | regular | insuficiente
  deriving DecidableEq, Repr

def Mencao.rank : Mencao → Nat
  | .excelente => 5 | .muitoBom => 4 | .bom => 3 | .regular => 2 | .insuficiente => 1

def Mencao.atLeastBom (m : Mencao) : Bool := 3 ≤ m.rank

/-! ## Decreto art. 2 — inter-career time recovery -/

/-- Source: DLR 23/2023/A [decreto] art. 2 n.º 1 (vigor 2025-01-01). Recoverable time: the excess
over the sum of escalão durations, "até três anos" (read as 1095 days). -/
def recoverable (excessDays : Nat) : Nat := min excessDays (3 * 365)

/-- Source: DLR 23/2023/A [decreto] art. 2 n.º 1 a) (vigor 2025-01-01). Tranche of 2024-03-31:
50 % of the time, unless the total is under 730 days, in which case all of it up to 365 days. -/
def firstTranche (excessDays : Nat) : Nat :=
  let t := recoverable excessDays
  if t < 730 then min t 365 else t / 2

/-- Source: DLR 23/2023/A [decreto] art. 2 n.º 1 b) (vigor 2025-01-01). The rest, after the next
change of escalão ("quando aplicável"). -/
def secondTranche (excessDays : Nat) : Nat := recoverable excessDays - firstTranche excessDays

/-- Date of the first tranche. -/
def firstTrancheDate : Date := ⟨2024, 3, 31⟩

/-- Source: DLR 23/2023/A [decreto] art. 2 n.º 2 (vigor 2025-01-01). Who each module applies to:
quadro teachers serving in the regional system in 2023/2024 (module a)); for module b), also
between 2024-09-01 and the subsequent reposition. -/
def art2Covered (quadroRAA servedSY2023_24 servedSince20240901 : Bool) : Bool × Bool :=
  (quadroRAA && servedSY2023_24, quadroRAA && servedSY2023_24 && servedSince20240901)

/-- No cliff at 730 days: both branches give 365 there. -/
theorem firstTranche_continuous_730 : firstTranche 729 = 365 ∧ firstTranche 730 = 365 := by decide

/-- The "salvo" branch is never less than half. -/
theorem firstTranche_ge_half (e : Nat) : recoverable e / 2 ≤ firstTranche e := by
  unfold firstTranche; simp only; split <;> omega

theorem firstTranche_le_cap (e : Nat) : firstTranche e ≤ recoverable e ∧ recoverable e ≤ 1095 := by
  unfold firstTranche recoverable; simp only; split <;> omega

theorem tranches_sum (e : Nat) : firstTranche e + secondTranche e = recoverable e := by
  have := (firstTranche_le_cap e).1; unfold secondTranche; omega

/-! ## Decreto art. 3-A — recovery of frozen service time -/

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 1 (vigor 2025-01-01). Recovery calendar. -/
def schedule3A : List (Date × Nat) :=
  [(⟨2024, 9, 1⟩, 599), (⟨2025, 7, 1⟩, 598), (⟨2026, 7, 1⟩, 598), (⟨2027, 7, 1⟩, 598)]

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 1 (vigor 2025-01-01). Freezing periods
(inclusive bounds). -/
def frozenPeriods : List (Date × Date) :=
  [(⟨2005, 8, 30⟩, ⟨2007, 12, 31⟩), (⟨2011, 1, 1⟩, ⟨2017, 12, 31⟩)]

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 1 (vigor 2025-01-01) and n.º 4. Eligibility:
quadro teacher covered by a freezing period, in efetividade de funções in the regional system;
Madeira-origin teachers under DLR 23/2018/M integrated after 2005-08-30 keep that regime instead. -/
def art3AEligible (quadroRAA coveredByFreeze inService madeiraOrigin : Bool) : Bool :=
  quadroRAA && coveredByFreeze && inService && !madeiraOrigin

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 5 (vigor 2025-01-01). Days credited at each
tranche, given the teacher's still-unrecovered days (recovery stops when none remain) and whether
the public-employment bond with the education department still exists. -/
def recoveredAt (tranche remaining : Nat) (bondActive : Bool) : Nat :=
  if bondActive then min tranche remaining else 0

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 2 (vigor 2025-01-01). Time credited beyond the
module needed for one progression spills over to the next escalão(ões): number of progressions
and the leftover, for a uniform module length. -/
def spill (credited moduleDays : Nat) : Nat × Nat := (credited / moduleDays, credited % moduleDays)

/-- Source: DLR 23/2023/A [decreto] art. 3-A n.º 3 (vigor 2025-01-01). At least 365 days in the
current escalão before progressing (provisional stay in the previous one counts as served in the
next). -/
def minStayOk (daysInEscalao : Nat) : Bool := 365 ≤ daysInEscalao

theorem schedule3A_total : (schedule3A.map Prod.snd).foldl (· + ·) 0 = 2393 := by decide

/-- Calendar days of both freezing periods. -/
theorem frozen_days :
    (frozenPeriods.map fun p => p.2.toDays - p.1.toDays + 1).foldl (· + ·) 0 = 3411 := by decide

theorem recovered_lt_frozen :
    (schedule3A.map Prod.snd).foldl (· + ·) 0 <
      (frozenPeriods.map fun p => p.2.toDays - p.1.toDays + 1).foldl (· + ·) 0 := by decide

theorem recoveredAt_le (t r : Nat) (b : Bool) : recoveredAt t r b ≤ r := by
  unfold recoveredAt; split <;> omega

/-! ## Decreto art. 4 — transitional option for monodocência teachers aged 51+ -/

/-- Source: DLR 23/2023/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). Pre-school / 1.º ciclo
monodocência teachers aged 51+ at the decree's entry into force may opt. -/
def art4Eligible (monodocencia : Bool) (ageAtEntryIntoForce : Nat) : Bool :=
  monodocencia && 51 ≤ ageAtEntryIntoForce

inductive OptionArt4 | reductionArt117 | eightHoursAt60 | dispensationAt60
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [decreto] art. 4 n.º 1 b), c) (vigor 1900-01-01). Options b) and c)
start only after the teacher turns 60; c) lasts at most two school years. Option a) follows art.
117 (outside this batch) and is left as `true` here. -/
def optionActive (o : OptionArt4) (age schoolYearsUsed : Nat) : Bool :=
  match o with
  | .reductionArt117 => true
  | .eightHoursAt60 => 60 ≤ age
  | .dispensationAt60 => 60 ≤ age && schoolYearsUsed < 2

/-- Source: DLR 23/2023/A [decreto] art. 4 n.º 1 b) and n.º 2 (vigor 1900-01-01). Weekly
lective reduction (option b): 8 hours) and weekly establishment work owed while on the option c)
dispensation (35 hours). -/
def reductionHoursB : Nat := 8
def establishmentHoursC : Nat := 35

/-! ## Anexo art. 9 — occupational disease: homologation -/

/-- Source: DLR 23/2023/A [anexo] art. 9 n.º 4 (vigor 1900-01-01). The director regional decides
on homologation of the medical board's opinion within 30 days. -/
def homologationOnTime (daysSinceOpinion : Nat) : Bool := daysSinceOpinion ≤ 30

/-- Source: DLR 23/2023/A [anexo] art. 9 n.º 5 (vigor 1900-01-01). Optional second opinion by two
specialists, one of them indicated by the teacher. -/
def specialistPanelOk (size chosenByTeacher : Nat) : Bool := size = 2 && chosenByTeacher = 1

/-! ## Anexo art. 28 — leave requests -/

/-- Source: DLR 23/2023/A [anexo] art. 28 n.os 1–3 (vigor 1900-01-01). Minimum antecedence:
10 days; 30 days with travel abroad; 15 days for executive-organ members asking for training
(when both n.º 2 and n.º 3 apply we take the stricter 30, see the note). -/
def requiredAntecedence (abroad execMemberTraining : Bool) : Nat :=
  if abroad then 30 else if execMemberTraining then 15 else 10

/-- Source: DLR 23/2023/A [anexo] art. 28 n.º 5 (vigor 1900-01-01). Missing the antecedence
deadline means liminar rejection. -/
def liminarRejection (abroad execMemberTraining : Bool) (antecedenceDays : Nat) : Bool :=
  antecedenceDays < requiredAntecedence abroad execMemberTraining

/-- Source: DLR 23/2023/A [anexo] art. 28 n.º 4 (vigor 1900-01-01). Decision notified within five
working days or eight consecutive days of the request: alternative reading (either suffices). -/
def notifiedOnTimeAlt (workingDays calendarDays : Nat) : Bool := workingDays ≤ 5 || calendarDays ≤ 8

/-- Same, cumulative reading (both limits). -/
def notifiedOnTimeCum (workingDays calendarDays : Nat) : Bool := workingDays ≤ 5 && calendarDays ≤ 8

/-- Notified on day 9 (calendar) = 5th working day after a long weekend: on time only under the
alternative reading. -/
theorem art28_readings_differ :
    notifiedOnTimeAlt 5 9 = true ∧ notifiedOnTimeCum 5 9 = false := by decide

/-! ## Anexo art. 35 — admission requirements -/

/-- Source: DLR 23/2023/A [anexo] art. 35 n.º 1 a)–e) and n.º 5 (vigor 1900-01-01). General
requirements; alcoholism or illicit-drug dependence is impeditive. -/
def generalRequirements (nationalityOrAuthorised habilitacoes military notBarred fitness
    vaccinated addiction : Bool) : Bool :=
  nationalityOrAuthorised && habilitacoes && military && notBarred && fitness && vaccinated &&
    !addiction

/-- Source: DLR 23/2023/A [anexo] art. 35 n.os 6–8 (vigor 1900-01-01). The fitness document is
needed for the first contract and after an interruption over 180 days; otherwise a declaration. -/
def fitnessDocumentRequired (firstContract : Bool) (interruptionDays : Nat) : Bool :=
  firstContract || 180 < interruptionDays

/-- Source: DLR 23/2023/A [anexo] art. 35 n.os 9, 11 (vigor 1900-01-01). Language test: mandatory
for non-Portuguese non-lusophone nationals, optional otherwise ("pode ser exigida"), waived with
≥ 5 years of service in the Portuguese public network. Returns (mandatory, may be required). -/
def languageTest (portuguese lusophone : Bool) (yearsPublicService : Nat) : Bool × Bool :=
  let waived := 5 ≤ yearsPublicService
  (!waived && !portuguese && !lusophone, !waived)

/-- Source: DLR 23/2023/A [anexo] art. 35 n.º 10 (vigor 1900-01-01). Jury: three Portuguese
teachers with a definitive school-quadro bond and ≥ 5 years of service each. -/
def languageJuryOk (members : List (Bool × Nat)) : Bool :=
  members.length = 3 && members.all fun (definitive, years) => definitive && 5 ≤ years

/-! ## Anexo art. 37 — medical verification -/

/-- Source: DLR 23/2023/A [anexo] art. 37 n.os 2–3 (vigor 1900-01-01). The exam is eliminatory;
appeal to the medical board within 10 working days, without suspensive effect (the exclusion
stands meanwhile), costs borne by the appellant. Returns (appeal admissible, admitted now). -/
def medicalOutcome (passed : Bool) (workingDaysToAppeal : Nat) : Bool × Bool :=
  (!passed && workingDaysToAppeal ≤ 10, passed)

/-! ## Anexo art. 40 — staffing references -/

/-- Source: DLR 23/2023/A [anexo] art. 40 n.º 1 a) (vigor 1900-01-01). Pre-school and 1.º ciclo
posts: pupils / 18 rounded up. -/
def preschoolPosts (pupils : Nat) : Nat := (pupils + 17) / 18

/-- Source: DLR 23/2023/A [anexo] art. 40 n.º 1 b) (vigor 1900-01-01). Projected classes for the
2.º/3.º ciclos and secundário, with classes of 20 pupils (rounded up). -/
def projectedClasses (pupils : Nat) : Nat := (pupils + 19) / 20

/-- Source: DLR 23/2023/A [anexo] art. 40 n.º 2 (vigor 1900-01-01). Systematic fixed-term hiring
for permanent needs for more than three years indicates the need to revise the quadros. -/
def revisionIndicator (systematicForPermanentNeeds : Bool) (years : Nat) : Bool :=
  systematicForPermanentNeeds && 3 < years

theorem staffing_ceiling (k : Nat) :
    preschoolPosts (18 * k) = k ∧ preschoolPosts (18 * k + 1) = k + 1 := by
  unfold preschoolPosts; omega

theorem preschoolPosts_mono (a b : Nat) (h : a ≤ b) : preschoolPosts a ≤ preschoolPosts b := by
  unfold preschoolPosts; exact Nat.div_le_div_right (by omega)

/-! ## Anexo arts. 42–45 — provisional bond and accompaniment period -/

/-- Source: DLR 23/2023/A [anexo] art. 42 n.º 3 (vigor 1900-01-01). Accompaniment deemed
fulfilled by prior fixed-term service with full timetable and ≥ Bom: ≥ 1 school year in the same
level and group, or ≥ 3 school years in any. -/
def accompanimentSupplied (yearsSameGroup yearsAnyGroup : Nat) (fullTimetable : Bool)
    (m : Mencao) : Bool :=
  fullTimetable && m.atLeastBom && (1 ≤ yearsSameGroup || 3 ≤ yearsAnyGroup)

/-- Source: DLR 23/2023/A [anexo] art. 42 n.os 1–2 (vigor 1900-01-01). The provisional contract
becomes definitive (no formalities) when the accompaniment period was completed with ≥ Bom (or
supplied under n.º 3) and the teacher holds professional qualification; the date is the first day
of the next school year (input). -/
def art42Conversion (accompanimentDone : Bool) (m : Mencao) (supplied professionalQual : Bool)
    (nextSchoolYearStart : Date) : Option Date :=
  if ((accompanimentDone && m.atLeastBom) || supplied) && professionalQual
  then some nextSchoolYearStart else none

/-- Source: DLR 23/2023/A [anexo] art. 43 n.os 5–7 (vigor 1900-01-01). Outcome of the accompaniment
period by menção. -/
inductive AccOutcome | countsForProgression | repeatPeriod | contractEnds | contractEndsAndBarred
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 43 n.os 5–7 (vigor 1900-01-01). ≥ Bom: time counts;
Regular: repeat the first time, cessation the second; Insuficiente: cessation and bar until the
training of art. 69 n.º 7 is proven. -/
def accOutcome (m : Mencao) (priorRegular : Bool) : AccOutcome :=
  match m with
  | .regular => if priorRegular then .contractEnds else .repeatPeriod
  | .insuficiente => .contractEndsAndBarred
  | _ => .countsForProgression

/-- Source: DLR 23/2023/A [anexo] art. 43 n.os 2, 4 (vigor 1900-01-01). One school year; work
programme approved by the conselho pedagógico within 30 days of the start of functions. -/
def programmeOnTime (daysSinceStart : Nat) : Bool := daysSinceStart ≤ 30

inductive SuspensionCause | parentalLeave | workAccident | occupationalDisease | quarantine
  | prolongedIllness | other
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 44 n.º 1 (vigor 1900-01-01). Causes that suspend the
accompaniment period. -/
def suspends : SuspensionCause → Bool
  | .other => false
  | _ => true

/-- Source: DLR 23/2023/A [anexo] art. 44 n.º 3 (vigor 1900-01-01). The period ends with the first
evaluation, provided ≥ 90 days of lessons; conversion (where applicable) on day 1 of the next
month. -/
def art44Conversion (lessonDays : Nat) (evaluationDate : Date) (applies : Bool) : Option Date :=
  if applies && 90 ≤ lessonDays then some (firstOfNextMonth evaluationDate) else none

/-- Note: art. 42 n.º 2 and art. 44 n.º 3 give different conversion dates for an evaluation in
January with the next school year starting on an illustrative 1 September. -/
theorem conversion_dates_differ :
    art42Conversion true .bom false true ⟨2025, 9, 1⟩ ≠ art44Conversion 120 ⟨2025, 1, 15⟩ true := by
  decide

/-- Source: DLR 23/2023/A [anexo] art. 45 n.º 1 (vigor 1900-01-01). The professor acompanhante has
a definitive bond to the unit (group/department is only preferential); the ≥ Bom evaluation in the
previous period is read as a requirement. -/
def acompanhanteEligible (definitiveBond : Bool) (prev : Mencao) : Bool :=
  definitiveBond && prev.atLeastBom

/-- Source: DLR 23/2023/A [anexo] art. 45 n.º 3 (vigor 1900-01-01). Monthly gratification: 15 % of
index 100 per orientando, for each month of effective guidance (exact, in 10⁻⁵ cent). -/
def acompanhanteGratification (index100 : Cents) (orientandos months : Nat) : Int :=
  scaled index100 15000 * orientandos * months

/-! ## Anexo art. 58 — progression -/

/-- Source: DLR 23/2023/A [anexo] art. 58 n.º 4 (vigor 1900-01-01). Duration of escalão `k`
(1..10) in years: four, except the fifth (two). -/
def escalaoYears (k : Nat) : Nat := if k = 5 then 2 else 4

/-- Source: DLR 23/2023/A [anexo] art. 58 n.os 2–3 and art. 69 n.os 1–2 (vigor 1900-01-01).
Months of service needed to leave escalão `k`: base module, minus 12 months for Excelente or 6
for Muito Bom; a menção below Bom adds an identical period (the whole module again). -/
def progressionMonths (k : Nat) (m : Mencao) : Nat :=
  let base := 12 * escalaoYears k
  match m with
  | .excelente => base - 12
  | .muitoBom => base - 6
  | .bom => base
  | .regular | .insuficiente => 2 * base

/-- Source: DLR 23/2023/A [anexo] art. 58 n.º 5 (vigor 1900-01-01). Progression takes effect on
the first day of the month after the requirements are met. -/
def progressionEffect (requirementsMet : Date) : Date := firstOfNextMonth requirementsMet

/-- Sum of the durations of all ten escalões (the reference of decreto art. 2 n.º 1). -/
theorem art2_sum_of_escaloes : ((List.range 10).map fun i => escalaoYears (i + 1)).foldl (· + ·) 0
    = 38 := by decide

/-- Years to reach the tenth escalão with Bom throughout. -/
theorem career_to_top : ((List.range 9).map fun i => escalaoYears (i + 1)).foldl (· + ·) 0 = 34 := by
  decide

/-- The shortest module (5th escalão, Excelente: 12 months) still meets the 365-day minimum stay
of decreto art. 3-A n.º 3 (12 months ≥ 365 days). -/
theorem excelente_fifth_meets_min_stay : progressionMonths 5 .excelente = 12 ∧
    ∀ k m, 1 ≤ k → k ≤ 10 → 12 ≤ progressionMonths k m := by
  refine ⟨by decide, ?_⟩
  intro k m _ _; unfold progressionMonths escalaoYears; cases m <;> simp only <;> split <;> omega

/-! ## Anexo art. 62 — evaluation scope and periodicity -/

/-- Source: DLR 23/2023/A [anexo] art. 62 n.os 2, 8 (vigor 1900-01-01). Full evaluation needs
≥ 90 lesson days per school year; otherwise (a full year of service, or dispensation) a report. -/
inductive EvalMode | full | report | none
  deriving DecidableEq, Repr

def evalMode (lessonDays : Nat) (yearOfServiceOrDispensed : Bool) : EvalMode :=
  if 90 ≤ lessonDays then .full else if yearOfServiceOrDispensed then .report else .none

/-- Source: DLR 23/2023/A [anexo] art. 62 n.os 5–6 (vigor 1900-01-01). Fixed-term teachers: biennial
evaluation with ≥ 120 days of effective service in each year; annual if requested. -/
def fixedTermEvaluable (daysYear1 daysYear2 : Nat) (annualRequested : Bool) : Bool :=
  if annualRequested then 120 ≤ daysYear1 else 120 ≤ daysYear1 && 120 ≤ daysYear2

/-- Source: DLR 23/2023/A [anexo] art. 62 n.os 2–3, 11 (vigor 1900-01-01). Interval between
evaluations in years (once per escalão; quadrennial in the last escalão) and the exemption of
teachers within one year of retirement (unless for progression). -/
def evalIntervalYears (k : Nat) : Nat := if k = 10 then 4 else escalaoYears k

def exemptNearRetirement (yearsToRetirement : Nat) (forProgression : Bool) : Bool :=
  yearsToRetirement ≤ 1 && !forProgression

/-! ## Anexo art. 64 — evaluation commission -/

/-- Source: DLR 23/2023/A [anexo] art. 64 n.os 1, 3 (vigor 1900-01-01). Odd number of members, all
with a definitive bond, none an evaluator, president member of the pedagogical council. -/
def commissionOk (size : Nat) (allDefinitive anyEvaluator presidentInCP : Bool) : Bool :=
  size % 2 = 1 && allDefinitive && !anyEvaluator && presidentInCP

/-- Source: DLR 23/2023/A [anexo] art. 64 n.º 5 (vigor 1900-01-01). Majority of its members (not of
those present). -/
def commissionPasses (size votesFor : Nat) : Bool := size < 2 * votesFor

/-- With an odd membership the absolute majority is (n+1)/2. -/
theorem commission_majority_odd (n v : Nat) (h : n % 2 = 1) :
    commissionPasses n v = true ↔ (n + 1) / 2 ≤ v := by
  unfold commissionPasses; simp only [decide_eq_true_eq]; omega

/-! ## Anexo art. 68 — reclamação and recurso -/

/-- Source: DLR 23/2023/A [anexo] art. 68 n.º 1 (vigor 1900-01-01). Reclamação within 10 working
days of knowledge; decision within 15 working days. -/
def reclamacaoOnTime (wd : Nat) : Bool := wd ≤ 10
def reclamacaoDecisionOnTime (wd : Nat) : Bool := wd ≤ 15

/-- Source: DLR 23/2023/A [anexo] art. 68 n.os 2–3 (vigor 1900-01-01). Recurso to the director
regional within 5 working days, with suspensive effect, decided within 30 days; it cannot rest on
comparison with other teachers' results. -/
def recursoAdmissible (wd : Nat) (basedOnComparison : Bool) : Bool := wd ≤ 5 && !basedOnComparison
def recursoDecisionOnTime (days : Nat) : Bool := days ≤ 30

/-! ## Anexo art. 69 — effects of the evaluation -/

/-- Source: DLR 23/2023/A [anexo] art. 69 n.os 1–6 (vigor 1900-01-01). Effect on the evaluated
period: (counts for progression, counts for antiguidade, bars a new contract, months of
reduction). Excelente's reduction only if the teacher did not opt for the performance prize
(n.º 3). -/
def effect69 (m : Mencao) (optedPrize : Bool) : Bool × Bool × Bool × Nat :=
  match m with
  | .excelente => (true, true, false, if optedPrize then 0 else 12)
  | .muitoBom => (true, true, false, 6)
  | .bom => (true, true, false, 0)
  | .regular => (false, true, false, 0)
  | .insuficiente => (false, false, true, 0)

/-- Source: DLR 23/2023/A [anexo] art. 69 n.º 11 (vigor 1900-01-01). Quadro teachers with two
consecutive or three interpolated Insuficiente move to the técnica / técnica superior career. -/
def countInsuf (l : List Mencao) : Nat := (l.filter (· == .insuficiente)).length

def twoConsecutiveInsuf : List Mencao → Bool
  | a :: b :: t => (a == .insuficiente && b == .insuficiente) || twoConsecutiveInsuf (b :: t)
  | _ => false

def careerTransfer (history : List Mencao) : Bool :=
  twoConsecutiveInsuf history || 3 ≤ countInsuf history

/-- Source: DLR 23/2023/A [anexo] art. 69 n.os 8–9 (vigor 1900-01-01). Interim evaluation after the
first Regular or Insuficiente (career teacher) or first Regular (fixed-term). -/
def interimRequired (careerTeacher firstSuch : Bool) (m : Mencao) : Bool :=
  firstSuch && (m == .regular || (careerTeacher && m == .insuficiente))

theorem transfer_example :
    careerTransfer [.insuficiente, .bom, .insuficiente] = false ∧
    careerTransfer [.insuficiente, .bom, .insuficiente, .bom, .insuficiente] = true := by decide

/-! ## Anexo art. 70 — guarantees -/

/-- Source: DLR 23/2023/A [anexo] art. 70 n.º 3 (vigor 1900-01-01). When the report or training is
delivered after 31 August, the evaluation is concluded within 60 days of delivery, and the delay
between the due date and completion is not counted for progression. Returns (deadline for
concluding, days not counted). -/
def lateDelivery (due delivered : Date) : Date × Nat :=
  (delivered.addDays 60, delivered.toDays - due.toDays)

/-- Source: DLR 23/2023/A [anexo] art. 70 n.os 5–6 (vigor 1900-01-01). Interim evaluation in the
first half of the next period; an interim menção ≥ Bom supersedes the earlier one for progression. -/
def effectiveForProgression (earlier : Mencao) (interim : Option Mencao) : Mencao :=
  match interim with
  | some i => if i.atLeastBom then i else earlier
  | none => earlier

def interimInFirstHalf (dayOfPeriod periodDays : Nat) : Bool := 2 * dayOfPeriod ≤ periodDays

/-! ## Anexo art. 71 — evaluation of executive organs -/

/-- Source: DLR 23/2023/A [anexo] art. 71 n.os 5–7 (vigor 1900-01-01). At least five competences,
at least three goals, competences weigh at most 30 % and goals at least 70 % of the final mark. -/
def execEvalSetupOk (nComp nGoals wComp wGoals : Nat) : Bool :=
  5 ≤ nComp && 3 ≤ nGoals && wComp + wGoals = 100 && wComp ≤ 30 && 70 ≤ wGoals

/-- Source: DLR 23/2023/A [anexo] art. 71 n.º 11 (vigor 1900-01-01). Insuficiente: the members cease
functions the day after notification (current management until the new organ takes office). -/
def execCessation (notified : Date) : Date := notified.addDays 1

theorem weights_redundant (wc wg : Nat) (h : wc + wg = 100) : wc ≤ 30 ↔ 70 ≤ wg := by omega

/-! ## Anexo arts. 72–73 — bonifications for further degrees -/

inductive Degree | licenciatura | mestrado | doutoramento
  deriving DecidableEq, Repr

/-- Source: DLR 23/2023/A [anexo] art. 72 n.os 1–3 (vigor 1900-01-01). Years of bonification for a
newly acquired degree, by highest degree held before: mestrado after a ≥ 4-year licenciatura: 2;
doutoramento after licenciatura: 4, after mestrado: 2. Applies to professionalised career teachers
and to those dispensed from professionalização. -/
def bonusBase (acquired prior : Degree) (licAtLeast4Years : Bool) : Nat :=
  match acquired, prior with
  | .mestrado, .licenciatura => if licAtLeast4Years then 2 else 0
  | .doutoramento, .licenciatura => 4
  | .doutoramento, .mestrado => 2
  | _, _ => 0

/-- Source: DLR 23/2023/A [anexo] art. 72 n.º 4 (vigor 1900-01-01). Literal reading: the
sabbatical/bolseiro exclusion covers training "a que se referem os n.os 2 e 3", i.e. every
doctorate (n.º 2) and the degrees of teachers dispensed from professionalização (n.º 3). -/
def bonus72Literal (acquired prior : Degree) (lic4 dispensed sabbatical : Bool) : Nat :=
  if sabbatical && (acquired == .doutoramento || dispensed) then 0
  else bonusBase acquired prior lic4

/-- The other reading of art. 72 n.º 4: the exclusion covers any degree under the article. -/
def bonus72Intended (acquired prior : Degree) (lic4 _dispensed sabbatical : Bool) : Nat :=
  if sabbatical then 0 else bonusBase acquired prior lic4

/-- FINDING (depends on the reading): if art. 72 n.º 4 is taken literally, a professionalised
teacher who took a master's on sabbatical keeps the 2-year bonus and a dispensed teacher in the same
position loses it. -/
theorem sabbatical_master_literal_gap :
    bonus72Literal .mestrado .licenciatura true false true = 2 ∧
    bonus72Literal .mestrado .licenciatura true true true = 0 := by decide

/-- If the exclusion covers any degree, every teacher who took a master's on sabbatical loses the
bonus and the defect disappears. -/
theorem sabbatical_master_intended (p : Degree) (l d : Bool) :
    bonus72Intended .mestrado p l d true = 0 := by simp [bonus72Intended]

/-- The two readings coincide except for a professionalised teacher's master's on sabbatical. -/
theorem readings_agree_elsewhere (a p : Degree) (l d s : Bool)
    (h : ¬ (s = true ∧ a = .mestrado ∧ d = false)) :
    bonus72Literal a p l d s = bonus72Intended a p l d s := by
  cases s <;> cases a <;> cases d <;> simp_all [bonus72Literal, bonus72Intended, bonusBase]

theorem doctorate_path_independent :
    bonusBase .mestrado .licenciatura true + bonusBase .doutoramento .mestrado true =
      bonusBase .doutoramento .licenciatura true := by decide

/-- Note: with a short licenciatura, the route via a master's yields 2 years, the direct one 4. -/
theorem doctorate_path_dependent_short_lic :
    bonusBase .mestrado .licenciatura false + bonusBase .doutoramento .mestrado false = 2 ∧
      bonusBase .doutoramento .licenciatura false = 4 := by decide

/-- Source: DLR 23/2023/A [anexo] art. 73 n.os 2–4 (vigor 1900-01-01). DESE / specialised /
post-graduate course: one year of bonification, once in the career, for definitive-quadro teachers;
none if obtained on sabbatical or as bolseiro; minus any art. 72 bonification already obtained for a
master's or doctorate by a licenciado (truncated at 0). -/
def bonus73 (definitive alreadyUsed sabbatical : Bool) (art72Years : Nat) : Nat :=
  if definitive && !alreadyUsed && !sabbatical then 1 - art72Years else 0

theorem art73_net_zero_after_master (d u s : Bool) (y : Nat) (hy : 1 ≤ y) : bonus73 d u s y = 0 := by
  unfold bonus73; split <;> omega

/-! ## Anexo art. 78 — remuneration of other educational functions -/

/-- Source: DLR 23/2023/A [anexo] art. 78 n.os 2, 4 (vigor 1900-01-01). Supplement of 15 % of
index 100 (anexo I) for other educational functions by specialised teachers, and gratification of
the same amount for direct service in mediated recurrent teaching (exact, 10⁻⁵ cent). -/
def otherFunctionsSupplement (index100 : Cents) (qualified exercising : Bool) : Int :=
  if qualified && exercising then scaled index100 15000 else 0

/-- Source: DLR 23/2023/A [anexo] art. 78 n.º 1 (vigor 1900-01-01). The resulting pay is higher than
the escalão pay whenever index 100 is positive. -/
theorem otherFunctions_superior (rb index100 : Cents) (h : 0 < index100) :
    rb * 100000 < rb * 100000 + otherFunctionsSupplement index100 true true := by
  simp only [Cents] at *
  unfold otherFunctionsSupplement scaled; simp only [Bool.and_self, ↓reduceIte]; omega

/-! ## Anexo art. 79 — hourly pay -/

/-- An exact fraction num/den (den > 0). -/
structure Frac where
  num : Int
  den : Int

def Frac.lt (a b : Frac) : Prop := a.num * b.den < b.num * a.den

/-- Source: DLR 23/2023/A [anexo] art. 79 n.os 1–3 (vigor 1900-01-01). Hourly pay (Rb × 12)/(52 × N):
N = 35 for the normal rate, N = weekly lective hours (art. 111) for lective service. -/
def hourly (rb : Cents) (n : Nat) : Frac := ⟨rb * 12, 52 * n⟩

def normalHourly (rb : Cents) : Frac := hourly rb 35

/-- Source: DLR 23/2023/A [anexo] art. 79 n.os 4–5 (vigor 1900-01-01). Trainers: (Rb × 14)/(36 × N),
Rb of a professionalised licenciado, 36 weeks, N the lective timetable of the level taught. -/
def formadorHourly (rbLic : Cents) (n : Nat) : Frac := ⟨rbLic * 14, 36 * n⟩

/-- Lective hourly pay exceeds the normal one whenever the lective component is under 35 hours. -/
theorem letivo_hourly_gt_normal (rb : Cents) (n : Nat) (hrb : 0 < rb) (hn : n < 35) :
    (normalHourly rb).lt (hourly rb n) := by
  simp only [Cents] at *
  unfold normalHourly hourly Frac.lt; simp only
  have : (52 * (n : Int)) < 52 * 35 := by omega
  have h2 : rb * 12 * (52 * (n : Int)) < rb * 12 * (52 * 35) :=
    Int.mul_lt_mul_of_pos_left this (by omega)
  have e1 : rb * 12 * (52 * ((35 : Nat) : Int)) = rb * 12 * (52 * 35) := rfl
  rw [e1]; exact h2

/-- For the same Rb and N, the trainer formula pays more per hour (14/36 > 12/52). -/
theorem formador_coeff_gt_normal (rb : Cents) (n : Nat) (hrb : 0 < rb) (hn : 0 < n) :
    (hourly rb n).lt (formadorHourly rb n) := by
  unfold hourly formadorHourly Frac.lt; simp only
  simp only [Cents] at *
  have hp : 0 < rb * (n : Int) := Int.mul_pos hrb (by omega)
  have e1 : rb * 12 * (36 * (n : Int)) = (rb * n) * (12 * 36) := by ac_rfl
  have e2 : rb * 14 * (52 * (n : Int)) = (rb * n) * (14 * 52) := by ac_rfl
  rw [e1, e2]; exact Int.mul_lt_mul_of_pos_left (by decide) hp

end Law.Acts.DLR_23_2023_A.P025
