import Law.Common

/-!
# Decreto-Lei n.º 13/2018 (regime jurídico do internato médico), batch 007

## Articles formalized
Art. 7 (orientadores de formação: eligibility, at most 3 hours a week), art. 10 (start of the internship on the first
working day of the year with effects on 1 January, bar on the next competition after a no-show or withdrawal,
postponement, reporting by 1 February), art. 11 (type of bond, duration, 18-month extension after completion),
art. 13 (40-hour week, 12-hour weekly ceilings on emergency work and on emergency overtime), art. 17 (emergency
overtime pay at 80 % of the assistant's hourly value from the 4.º ano, assistant pay after completion), art. 24
(12-month formação geral, autonomous practice), art. 27 (change of specialty: termination of the bond by 31 May,
first-half exception and the 5 % quota), art. 30 (cessation after programme duration + 50 %, excluded periods,
junta médica), art. 37 (vagas preferenciais: 3-year stay, 3-year bar on SNS contracts, exception), art. 38
(ranking: 20 % normalised grade + 80 % PNA, tie-breaks), art. 42 (regulations within 90 days, with the entry into
force read from art. 45), art. 43 n.os 2 to 4 (transitional ranking regime and the new PNA model).

## Modelling choices and readings
* Working days are a parameter `isWorkingDay` (holidays are not in the act). "Dias" in art. 42 are calendar days.
* Periods in months or years (art. 11 n.º 6, art. 37 n.os 5 and 9) shift the month/year and keep the day; dates are
  compared on `Date.key`, so a shifted date like 30 February only serves as a bound and is never displayed.
* Art. 7 n.º 2: "preferencialmente, com horário semanal completo" is a preference, not a condition
  (`full_time_not_required`). The 3 hours are counted inside the normal weekly period of art. 13 n.º 1.
* Art. 10 n.º 3: an authorised postponement (n.º 4) is read as moving the date on which the intern must appear
  (n.º 5), so a no-show on the original date with an authorised postponement does not trigger the bar. The bar
  applies only to candidates entering formação especializada, as the text says.
* Art. 11 n.º 6: the extension applies only to the bonds of n.º 1 (CTFP a termo resolutivo incerto, comissão de
  serviço), the only ones "referidos no número anterior"; the comissão normal de serviço of a member of the Armed
  Forces (n.os 2 and 3) is not extended (`armed_forces_bond_not_extended`). Condition b) ("nele venha a ser
  recrutado") is a `Bool` input known when the extension is assessed.
* Art. 13 n.os 5 and 6: "a cumprir num único período" is a count of periods at most 1 (none when no hours).
  N.º 5 caps emergency work within the normal schedule, n.º 6 caps emergency overtime, so a week may hold up to
  24 emergency hours (`max_weekly_emergency_hours`).
* Art. 17 n.º 2: amounts are in units of 10⁻⁵ cent (`Law.scaled`); the assistant's hourly value is a parameter.
  Below the 4.º ano the act sends the matter to the "diploma próprio" (n.º 1): `none`.
* Art. 27 n.º 3: "primeira metade do programa formativo" is strict (elapsed × 2 < duration). The 5 % quota is
  rounded down (`quotaFloor`); the act does not say how to round, `quota_readings_differ` shows that with fewer than
  20 vagas the floor reading gives 0 places while the ceiling reading gives 1. Left as a note: the quota rules are
  delegated to the regulamento do internato médico (n.º 1).
* Art. 30: the count runs in days from the start of formação especializada; the excluded periods of n.º 2 are
  subtracted; "superior" is strict. N.º 3 compares the total sick-leave days with the same limit (duration + 50 %).
  Because sick leave is excluded from the count (n.º 2 b)), sick leave alone never ends the bond
  (`sick_leave_alone_never_ends_bond`); n.º 3 is the safeguard for that case (a referral, not an automatic end).
* Art. 37 n.º 9: the 3-year bar is counted from the breach (the text gives no start). "Incumprimento" is leaving the
  establishment before the 3 years of n.º 5 have run.
* Art. 38 and 43 n.º 3: grades are natural numbers on one common scale; the weighted score is 20 × grade + 80 × PNA.
  Under art. 38 a lottery is reached only between candidates with the same grade and the same PNA
  (`art38_lottery_only_between_identical`); within a weighted tie a higher PNA always comes with a lower grade
  (`art38_tie_higher_pna_lower_grade`). Art. 43 n.º 3 applies to candidates who started the integrated Medicine
  course on or before the publication date (2018-02-26), "após a publicação" being read as strictly after.
  Art. 43 n.º 3 names no lottery: an equal PNA without the despacho in force is left unresolved (n.º 1 sends the
  matter to art. 79 of Portaria 224-B/2015, not read here).
* Art. 42/45: the act was published on 2018-02-26 (DR n.º 40/2018, from the DB header); art. 45 sets entry into force
  on the first working day of the following month.

## Findings
None.

## Left out
Art. 7 n.os 3 and 4 (functions and curricular effects delegated to regulations); art. 10 n.º 7 (information to the
Ordem dos Médicos); art. 11 n.os 4 and 7 (transfer of the contractual position, adaptations for the Regions);
art. 13 n.os 3 and 4 (organisation of schedules), rest rules referred to in n.º 5; art. 17 n.º 1; art. 24 n.º 2;
art. 27 n.os 1 and 5 (delegated to the regulamento); art. 30 n.º 1 "sem prejuízo do artigo 23.º"; art. 37 n.os 1 to
3, 6, 8, 11 (fixing of vagas, incentives by portaria, reference to art. 28); art. 43 n.os 1 and 5 (references to
Portaria 224-B/2015 and DL 203/2004). Note: art. 17 n.º 1 sends pay to a "diploma próprio" and art. 43 n.º 5 keeps
DL 203/2004 in force for pay; read together, not a conflict.
-/

namespace Law.Acts.DL_13_2018.P007

open Law

/-! ## Date helpers -/

/-- Shift a date by `k` months, keeping the day (used only as a bound, compared on `Date.key`). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-- Shift a date by `k` years, keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- First working day of month `m` of year `y`, given a working-day calendar. -/
def firstWorkingDayOfMonth (isWorkingDay : Date → Bool) (y m : Nat) : Option Date :=
  ((List.range 31).map (fun i => (⟨y, m, i + 1⟩ : Date))).find? isWorkingDay

/-- A calendar with every Monday to Friday working (no holidays); only for examples. -/
def weekdaysOnly (t : Date) : Bool := t.weekday < 5

/-! ## Art. 7 — orientadores de formação -/

/-- Source: DL 13/2018 [corpo] art. 7 n.º 1 (vigor 2018-07-24). Weekly ceiling on the time given to an orientador
inside the normal working period: 3 hours. -/
def maxGuidanceHoursPerWeek : Nat := 3

/-- Source: DL 13/2018 [corpo] art. 7 n.º 1 (vigor 2018-07-24). The guidance time granted in a week is lawful when it
does not exceed 3 hours. -/
def guidanceTimeLawful (hoursPerWeek : Nat) : Bool := hoursPerWeek ≤ maxGuidanceHoursPerWeek

structure OrientadorCandidate where
  /-- Holds at least the grade of specialist. -/
  specialistOrHigher : Bool
  /-- Linked to the establishment or health service of placement. -/
  linkedToPlacement : Bool
  /-- Full weekly schedule (a preference only). -/
  fullWeeklySchedule : Bool

/-- Source: DL 13/2018 [corpo] art. 7 n.º 2 (vigor 2018-07-24). An orientador must be a doctor with at least the
specialist grade, linked to the placement establishment; a full weekly schedule is only preferred. -/
def eligibleOrientador (c : OrientadorCandidate) : Bool := c.specialistOrHigher && c.linkedToPlacement

theorem full_time_not_required (s l : Bool) :
    eligibleOrientador ⟨s, l, false⟩ = eligibleOrientador ⟨s, l, true⟩ := rfl

/-! ## Art. 10 — start of the internship -/

/-- Source: DL 13/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The internship starts on the first working day of
the calendar year (the day interns must appear, n.º 2). -/
def internshipStartDay (isWorkingDay : Date → Bool) (y : Nat) : Option Date :=
  firstWorkingDayOfMonth isWorkingDay y 1

/-- Source: DL 13/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The start produces effects on 1 January. -/
def internshipEffectsDate (y : Nat) : Date := ⟨y, 1, 1⟩

structure StartFacts where
  /-- The candidate is entering formação especializada (not formação geral). -/
  entersSpecialisedTraining : Bool
  /-- Did not appear on the date of n.º 1. -/
  noShowOnStartDate : Bool
  /-- Withdrew in the year of entry into formação especializada. -/
  withdrewInEntryYear : Bool
  /-- Postponement authorised by ACSS under n.º 4 (justified case: illness, parenthood, ...). -/
  postponementAuthorised : Bool

/-- Source: DL 13/2018 [corpo] art. 10 n.º 3 (vigor 1900-01-01). A no-show on the start date (unless the start was
postponed under n.º 4) or a withdrawal in the year of entry bars the candidate from the next competition for entry. -/
def barredFromNextCompetition (f : StartFacts) : Bool :=
  f.entersSpecialisedTraining &&
    ((f.noShowOnStartDate && !f.postponementAuthorised) || f.withdrewInEntryYear)

/-- Source: DL 13/2018 [corpo] art. 10 n.º 5 (vigor 1900-01-01). After an authorised postponement the intern appears
on the day after the impediment ends, or on the date agreed with the direção do internato médico. -/
def postponedPresentationDate (impedimentEnd : Date) (agreed : Option Date) : Date :=
  agreed.getD (impedimentEnd.addDays 1)

/-- Source: DL 13/2018 [corpo] art. 10 n.º 6 (vigor 1900-01-01). No-shows of the year `y` intake must be reported to
ACSS by 1 February. -/
def noShowReportOnTime (y : Nat) (reported : Date) : Bool := decide (reported ≤ ⟨y, 2, 1⟩)

theorem postponement_does_not_bar (w : Bool) :
    barredFromNextCompetition ⟨true, true, w, true⟩ = w := by cases w <;> rfl

theorem formacao_geral_never_barred (n w p : Bool) :
    barredFromNextCompetition ⟨false, n, w, p⟩ = false := rfl

/-- 1 January is never the start day when it is not a working day: the start may fall after the effects date. -/
example : internshipStartDay weekdaysOnly 2022 = some ⟨2022, 1, 3⟩ := by decide

/-! ## Art. 11 — bond -/

inductive Bond
  | ctfpTermoIncerto
  | comissaoServico
  | comissaoNormalServico
  deriving DecidableEq, Repr

structure BondFacts where
  /-- Belongs (or was admitted during the internship) to the permanent staff of the Armed Forces. -/
  armedForcesPermanent : Bool
  /-- Holds a previously constituted indefinite public-employment relationship. -/
  priorIndefinitePublicEmployment : Bool

/-- Source: DL 13/2018 [corpo] art. 11 n.os 1 a 3 (vigor 1900-01-01). Armed Forces members: comissão normal de
serviço; holders of an indefinite public-employment relationship: comissão de serviço; otherwise a CTFP a termo
resolutivo incerto. -/
def bondType (f : BondFacts) : Bond :=
  if f.armedForcesPermanent then .comissaoNormalServico
  else if f.priorIndefinitePublicEmployment then .comissaoServico
  else .ctfpTermoIncerto

/-- Source: DL 13/2018 [corpo] art. 11 n.º 5 (vigor 1900-01-01). The bond lasts for the programme duration, including
repetitions and suspensions (in months). -/
def bondDurationMonths (programme repetitions suspensions : Nat) : Nat :=
  programme + repetitions + suspensions

structure ExtensionFacts where
  completedWithSuccess : Bool
  /-- a) the specialty is identified in the first simplified procedure for entry into the medical careers. -/
  specialtyInFirstSimplifiedProcedure : Bool
  /-- b) the doctor applies and is recruited for one of its posts. -/
  appliesAndRecruited : Bool

/-- Source: DL 13/2018 [corpo] art. 11 n.º 6 (vigor 1900-01-01). The bonds of n.º 1 may continue for 18 months from
the homologation of the final evaluation list if the training was completed and conditions a) and b) both hold;
returns the end of the extension. -/
def extensionEnd (b : Bond) (f : ExtensionFacts) (homologation : Date) : Option Date :=
  if b ≠ .comissaoNormalServico && f.completedWithSuccess && f.specialtyInFirstSimplifiedProcedure
      && f.appliesAndRecruited then
    some (addMonths homologation 18)
  else none

theorem armed_forces_bond_not_extended (p : Bool) (f : ExtensionFacts) (h : Date) :
    extensionEnd (bondType ⟨true, p⟩) f h = none := by
  simp [extensionEnd, bondType]

/-! ## Art. 13 — working time -/

/-- Source: DL 13/2018 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Normal working period: 40 hours a week. -/
def normalWeeklyHours : Nat := 40

/-- Source: DL 13/2018 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Work in emergency, intensive and intermediate care
units within the schedule: at most 12 hours a week, in a single period. -/
def emergencyWorkLawful (hours periods : Nat) : Bool :=
  hours ≤ 12 && periods ≤ 1 && (hours = 0 || periods = 1) && hours ≤ normalWeeklyHours

/-- Source: DL 13/2018 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Emergency overtime only when indispensable for the
normal functioning of the units, at most 12 hours in each week, in a single period. -/
def emergencyOvertimeLawful (indispensable : Bool) (hours periods : Nat) : Bool :=
  hours = 0 || (indispensable && hours ≤ 12 && periods = 1)

theorem max_weekly_emergency_hours (h₁ p₁ h₂ p₂ : Nat) (ind : Bool)
    (h₁ok : emergencyWorkLawful h₁ p₁ = true) (h₂ok : emergencyOvertimeLawful ind h₂ p₂ = true) :
    h₁ + h₂ ≤ 24 := by
  simp [emergencyWorkLawful, emergencyOvertimeLawful] at h₁ok h₂ok
  omega

theorem overtime_needs_indispensability (h p : Nat) (hp : 0 < h) :
    emergencyOvertimeLawful false h p = false := by
  simp [emergencyOvertimeLawful]; omega

/-! ## Art. 17 — pay -/

/-- Source: DL 13/2018 [corpo] art. 17 n.º 2 (vigor 2025-03-28). Hourly pay for overtime in emergency service from the
4.º ano of formação especializada on: 80 % of the hourly value of the first pay position of assistente (units of
10⁻⁵ cent). Earlier years: governed by the separate diploma (n.º 1), `none`. -/
def emergencyOvertimeHourly (trainingYear : Nat) (assistantHourly : Cents) : Option Int :=
  if 4 ≤ trainingYear then some (scaled assistantHourly 80000) else none

/-- Source: DL 13/2018 [corpo] art. 17 n.º 3 (vigor 2025-03-28). After completing formação especializada with
success, the intern is paid as the first position of assistente from the date of homologation of the final
evaluation; before that date, the internship pay applies. -/
def monthlyPay (completedWithSuccess : Bool) (homologation today : Date) (internPay assistantFirst : Cents) : Cents :=
  if completedWithSuccess && decide (homologation ≤ today) then assistantFirst else internPay

theorem overtime_rate_below_assistant (y : Nat) (v : Cents) (hy : 4 ≤ y) (hv : 0 < v) :
    ∃ x, emergencyOvertimeHourly y v = some x ∧ x < scaled v 100000 := by
  refine ⟨scaled v 80000, by simp [emergencyOvertimeHourly, hy], ?_⟩
  simp only [scaled, Cents] at *
  omega

/-! ## Art. 24 — formação geral -/

/-- Source: DL 13/2018 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Duration of formação geral: 12 months. -/
def generalTrainingMonths : Nat := 12

/-- Source: DL 13/2018 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Autonomous practice of medicine is recognised once
the 12-month formação geral is concluded with success. -/
def autonomousPracticeRecognised (monthsDone : Nat) (approved : Bool) : Bool :=
  generalTrainingMonths ≤ monthsDone && approved

/-! ## Art. 27 — change of specialty -/

inductive Applicant
  /-- Intern in formação especializada, in the first half of the programme at the application date. -/
  | internFirstHalf
  /-- Intern in formação especializada past the first half. -/
  | internLater
  /-- Holder of the grade of specialist, applying for a second specialty. -/
  | specialist
  /-- Any other candidate. -/
  | other
  deriving DecidableEq, Repr

/-- Source: DL 13/2018 [corpo] art. 27 n.º 3 (vigor 1900-01-01). An intern is in the first half of the programme when
less than half of its duration has elapsed. -/
def classifyIntern (elapsedMonths programmeMonths : Nat) : Applicant :=
  if elapsedMonths * 2 < programmeMonths then .internFirstHalf else .internLater

/-- Source: DL 13/2018 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Interns past the first half who want to apply in year
`y` must end their bond by 31 May of that year. -/
def bondTerminationDeadline (a : Applicant) (y : Nat) : Option Date :=
  if a = .internLater then some ⟨y, 5, 31⟩ else none

/-- Source: DL 13/2018 [corpo] art. 27 n.os 3 e 4 (vigor 1900-01-01). First-half interns and specialists compete within
the 5 % limit of the places. -/
def inFivePercentQuota (a : Applicant) : Bool := a = .internFirstHalf || a = .specialist

/-- Source: DL 13/2018 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The 5 % limit, rounded down (rounding not stated). -/
def quotaFloor (places : Nat) : Nat := places * 5 / 100

/-- Alternative reading of the 5 % limit, rounded up. -/
def quotaCeil (places : Nat) : Nat := (places * 5 + 99) / 100

/-- Source: DL 13/2018 [corpo] art. 27 n.º 2 (vigor 1900-01-01). An application in year `y` is admissible if the
candidate is not barred under art. 10 n.º 3 and, for interns past the first half, the bond ended by 31 May. -/
def applicationAdmissible (a : Applicant) (y : Nat) (barredArt10 : Bool) (bondEnded : Option Date) : Bool :=
  !barredArt10 &&
    match bondTerminationDeadline a y with
    | none => true
    | some dl => match bondEnded with
      | some e => decide (e ≤ dl)
      | none => false

theorem quota_readings_differ (n : Nat) (h0 : 0 < n) (h : n < 20) :
    quotaFloor n = 0 ∧ quotaCeil n = 1 := by
  simp only [quotaFloor, quotaCeil]; omega

theorem midpoint_is_not_first_half (p : Nat) : classifyIntern p (2 * p) = .internLater := by
  simp [classifyIntern]; omega

/-! ## Art. 30 — cessation -/

structure ExcludedPeriods where
  parenthood : Nat
  sickLeave : Nat
  suspensionArt22 : Nat
  doctoralStatus : Nat

/-- Source: DL 13/2018 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Days not counted: parenthood protection, justified
sick leave, the art. 22 n.º 1 suspension, interno doutorando status. -/
def excludedDays (e : ExcludedPeriods) : Nat :=
  e.parenthood + e.sickLeave + e.suspensionArt22 + e.doctoralStatus

/-- Source: DL 13/2018 [corpo] art. 30 n.º 1 (vigor 1900-01-01). The bond ends when the counted time since the start
of formação especializada exceeds the programme duration plus 50 % (days). -/
def bondCeases (programmeDays elapsedDays : Nat) (e : ExcludedPeriods) : Bool :=
  decide ((elapsedDays - excludedDays e) * 2 > programmeDays * 3)

/-- Source: DL 13/2018 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Referral to a junta médica when sick leave reaches the
limit of n.º 1 (programme duration plus 50 %). -/
def juntaMedicaReferral (programmeDays sickDays : Nat) : Bool :=
  decide (sickDays * 2 ≥ programmeDays * 3)

theorem sick_leave_alone_never_ends_bond (prog sick : Nat) :
    bondCeases prog sick ⟨0, sick, 0, 0⟩ = false := by
  simp [bondCeases, excludedDays]

theorem cessation_monotone (prog d₁ d₂ : Nat) (e : ExcludedPeriods) (hd : d₁ ≤ d₂)
    (h : bondCeases prog d₁ e = true) : bondCeases prog d₂ e = true := by
  simp [bondCeases] at *; omega

/-! ## Art. 37 — vagas preferenciais -/

/-- Source: DL 13/2018 [corpo] art. 37 n.º 4 (vigor 2021-01-01). An intern trained elsewhere returns to the
establishment of origin once it acquires training capacity, after finishing the current stage. -/
def mustMoveToOrigin (originHasCapacity currentStageFinished : Bool) : Bool :=
  originHasCapacity && currentStageFinished

/-- Source: DL 13/2018 [corpo] art. 37 n.º 5 (vigor 2021-01-01). After the internship, the doctor must serve 3 years in
the establishment where the need arose: the obligation ends 3 years after starting there. -/
def stayObligationEnd (startAtOrigin : Date) : Date := addYears startAtOrigin 3

/-- Source: DL 13/2018 [corpo] art. 37 n.º 5 (vigor 2021-01-01). Breach: leaving before the 3 years have run. -/
def stayBreached (startAtOrigin leftOn : Date) : Bool := decide (leftOn < stayObligationEnd startAtOrigin)

/-- Source: DL 13/2018 [corpo] art. 37 n.os 9 e 10 (vigor 2021-01-01). After a breach, no contract with SNS services or
bodies under the Ministry of Health for 3 years, unless the minister (or regional secretary) authorises a contract
with another establishment considered carenciado. -/
def contractBarred (startAtOrigin leftOn proposedContract : Date)
    (authorisedOtherCarenciado : Bool) : Bool :=
  stayBreached startAtOrigin leftOn && !authorisedOtherCarenciado &&
    decide (proposedContract < addYears leftOn 3)

/-- Source: DL 13/2018 [corpo] art. 37 n.º 7 (vigor 2021-01-01). The internship CTFP stays in force until the post-
internship employment contract is concluded. -/
def internshipContractInForce (postInternshipContractConcluded : Bool) : Bool :=
  !postInternshipContractConcluded

theorem full_stay_never_barred (s l c : Date) (a : Bool) (h : stayObligationEnd s ≤ l) :
    contractBarred s l c a = false := by
  simp only [contractBarred, stayBreached]
  have : ¬ l < stayObligationEnd s := fun h' =>
    Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h' h)
  simp [this]

/-! ## Art. 38 and 43 — ranking -/

structure Candidate where
  /-- Final normalised grade of the Medicine degree (common scale). -/
  grade : Nat
  /-- Final mark in the prova nacional de acesso (same scale). -/
  pna : Nat

/-- Source: DL 13/2018 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Weighted score: 20 % normalised grade + 80 % PNA
(scaled by 100). -/
def weightedScore (c : Candidate) : Nat := 20 * c.grade + 80 * c.pna

/-- Source: DL 13/2018 [corpo] art. 38 n.os 2 e 3 (vigor 1900-01-01). `a` is placed before `b` for formação
especializada: higher weighted score, then higher PNA; a remaining tie goes to lottery. -/
def ranksAboveArt38 (a b : Candidate) : Bool :=
  weightedScore a > weightedScore b || (weightedScore a == weightedScore b && a.pna > b.pna)

/-- Source: DL 13/2018 [corpo] art. 38 n.os 4 e 5 (vigor 1900-01-01). Formação geral: higher normalised grade first;
a tie goes to lottery. -/
def ranksAboveGeneral (a b : Candidate) : Bool := a.grade > b.grade

/-- Source: DL 13/2018 [corpo] art. 43 n.º 3 (vigor 1900-01-01). The weighting of art. 38 n.º 2 a) applies only to
candidates who started the integrated Medicine course after the publication (2018-02-26). -/
def usesArt38Weighting (courseStart : Date) : Bool := decide ((⟨2018, 2, 26⟩ : Date) < courseStart)

/-- Source: DL 13/2018 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Transitional ranking: 100 % PNA; ties broken by the
normalised grade once the despacho of art. 38 n.º 2 a) is in force. -/
def ranksAboveTransitional (despachoInForce : Bool) (a b : Candidate) : Bool :=
  a.pna > b.pna || (a.pna == b.pna && despachoInForce && a.grade > b.grade)

/-- Source: DL 13/2018 [corpo] art. 43 n.os 3 e 4 (vigor 1900-01-01). Ranking rule for a candidate pair in formação
especializada given the cohort, and for formação geral (n.º 4: art. 38 n.º 4 applies once the despacho is in
force; `none` before). -/
def ranksAbove (specialised : Bool) (courseStart : Date) (despachoInForce : Bool) (a b : Candidate) : Option Bool :=
  if specialised then
    some (if usesArt38Weighting courseStart then ranksAboveArt38 a b
          else ranksAboveTransitional despachoInForce a b)
  else if despachoInForce then some (ranksAboveGeneral a b) else none

/-- Source: DL 13/2018 [corpo] art. 43 n.º 2 (vigor 1900-01-01). The new PNA model applies to competitions opened in
calendar year 2019 or later. -/
def newPnaModel (competitionYear : Nat) : Bool := 2019 ≤ competitionYear

theorem art38_lottery_only_between_identical (a b : Candidate)
    (h₁ : ranksAboveArt38 a b = false) (h₂ : ranksAboveArt38 b a = false) :
    a.grade = b.grade ∧ a.pna = b.pna := by
  simp [ranksAboveArt38, weightedScore] at h₁ h₂
  omega

theorem art38_tie_higher_pna_lower_grade (a b : Candidate)
    (h : weightedScore a = weightedScore b) (hp : a.pna > b.pna) : a.grade < b.grade := by
  simp [weightedScore] at h; omega

/-- With the two weightings, the order of two candidates can flip. -/
example : ranksAboveArt38 ⟨100, 60⟩ ⟨0, 70⟩ = true ∧ ranksAboveTransitional true ⟨100, 60⟩ ⟨0, 70⟩ = false := by
  decide

/-! ## Art. 42 and 45 — regulations -/

/-- Source: DL 13/2018 [corpo] art. 45 (vigor 1900-01-01). Entry into force: first working day of the month after
publication (published 2018-02-26, so March 2018). -/
def entryIntoForce (isWorkingDay : Date → Bool) : Option Date :=
  firstWorkingDayOfMonth isWorkingDay 2018 3

/-- Source: DL 13/2018 [corpo] art. 42 (vigor 1900-01-01). The regulations are due within 90 days of entry into
force. -/
def regulationDeadline (isWorkingDay : Date → Bool) : Option Date :=
  (entryIntoForce isWorkingDay).map (·.addDays 90)

/-- With no holiday in early March 2018, the regulations were due by 30 May 2018. -/
example : regulationDeadline weekdaysOnly = some ⟨2018, 5, 30⟩ := by decide

end Law.Acts.DL_13_2018.P007
