import Law.Common

/-!
# DL 177/2009 — special medical career (carreira especial médica), batch 007

## Articles formalized (all, [decreto])
5 (acquisition of the grades especialista / consultor), 7-B (general and family medicine: list-size cap),
15 (admission requirements per category), 20 (working time), 23 (direction and leadership: eligibility,
3-year renewable commission), 24 (90-day probation, deemed fulfilled after specialised training),
25 (training leave: 15 working days, ministerial extension), 35 (final provision: cessation of DL 324/99 and
325/99, 24-month safeguard window, pending competitions).

## Modelling choices and readings
* Grades and categories are enumerations; years of service are whole years (`Nat`), as the text counts them.
* Art. 5 n.º 2: the three cumulative bases of the competition (curricular evaluation, competence test, five years
  as especialista) are inputs; passing the first two is a judgment of the jury (`Bool`).
* Art. 7-B n.º 1 a): "no máximo 1900 utentes, correspondentes a 2358 unidades ponderadas". Main reading: both caps
  apply; the alternative (only the head-count cap, the weighted figure being a mere equivalence) is encoded and
  `list_readings_differ` gives a case where they part (a list of 1900 users weighing more than 2358 units).
  Weighted units are counted in hundredths. The rest of art. 7-B lists functions with nothing to compute.
* Art. 20: hours are whole hours. n.º 2 is checked on the 8-week reference period; n.º 3 on a 6-month reference
  period, given as total hours and number of weeks (average = total / weeks, compared without division).
* Art. 23 n.º 1: "em casos devidamente fundamentados" is a `Bool` input that opens the post to assistente graduado.
* Art. 24 n.º 2: "imediatamente precedido" and "mesmo órgão ou serviço" are `Bool` inputs.
* Art. 25: working days are an input count; the alternative IRCT ceiling is an `Option Nat`.
* Art. 35 n.º 4: the DB extract of DL 177/2009 has no entry-into-force article that we read, so the entry date is a
  parameter; "24 meses" is counted as the same calendar day two years later (no end-of-month normalisation).

## Theorems
* `consultor_min_years`, `senior_min_years`: at least 5 years as especialista before becoming consultor, hence
  admission as assistente graduado sénior needs at least 5 + 3 = 8 years after the specialty title.
* `urgency_period_consistent`: 18 h/week over 8 weeks is exactly the 144 h of n.º 2's overtime threshold.
* `max_weekly_within_48`: 40 normal + 6 extra urgency hours (n.º 4) stays within the 48 h average of n.º 3;
  n.º 4 alone cannot breach n.º 3 (general overtime on top can).
* `two_shifts_cover_18`: two shifts of at most 12 h can cover the 18 h urgency allowance.
* `leadership_requires_consultor`: anyone eligible for direction under art. 23 holds the consultor grade.

## Notes (not findings)
* Art. 20 n.º 1 organises work "de segunda a sexta-feira" while n.º 5 places urgency hours from Monday 0h to Sunday
  24h; n.º 1 is "sem prejuízo do disposto nos números seguintes", so there is no conflict.
* Art. 35 n.º 1 refers to the IRCT "previstos no artigo 27.º" (not in this batch); not checked here.

## Findings
None.

## Left out
Art. 5 n.º 3 and art. 35 n.º 3 (pure references to a portaria / Lei 12-A/2008), art. 7-B function lists, art. 25
n.º 1-2 (programmatic aims of training), art. 23 n.º 2 remuneration ("diploma próprio").
-/

namespace Law.Acts.DL_177_2009.P007

open Law

/-! ## Grades and categories -/

inductive Grade | especialista | consultor
  deriving DecidableEq, Repr

inductive Category | assistente | assistenteGraduado | assistenteGraduadoSenior
  deriving DecidableEq, Repr

/-- Source: DL 177/2009 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The grade of especialista is acquired with the
specialist title, after successfully completing the specialty residency (internato). -/
def acquiresEspecialista (internatoConcluidoComAproveitamento : Bool) : Bool :=
  internatoConcluidoComAproveitamento

/-- Source: DL 177/2009 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The grade of consultor is acquired through a
competition based cumulatively on a) curricular evaluation, b) a competence test and c) five years of effective
work with the grade of especialista. -/
def acquiresConsultor (holdsEspecialista avaliacaoCurricularOk provaOk : Bool)
    (anosComoEspecialista : Nat) : Bool :=
  holdsEspecialista && avaliacaoCurricularOk && provaOk && decide (5 ≤ anosComoEspecialista)

/-- Applicant profile for art. 15. -/
structure Applicant where
  hasEspecialista : Bool
  hasConsultor : Bool
  anosComoAssistenteGraduado : Nat
  deriving Repr

/-- Source: DL 177/2009 [decreto] art. 15 n.º 1-3 (vigor 1900-01-01). Admission requirements: assistente needs the
especialista grade; assistente graduado needs consultor; sénior needs consultor plus three years of effective work
as assistente graduado. -/
def admissible (a : Applicant) : Category → Bool
  | .assistente => a.hasEspecialista
  | .assistenteGraduado => a.hasConsultor
  | .assistenteGraduadoSenior => a.hasConsultor && decide (3 ≤ a.anosComoAssistenteGraduado)

theorem consultor_min_years (e c p : Bool) (n : Nat) (h : acquiresConsultor e c p n = true) : 5 ≤ n := by
  simp [acquiresConsultor] at h; exact h.2

/-- Career path: years as especialista before the consultor grade, then years as assistente graduado. Admission to
sénior via art. 5 n.º 2 and art. 15 n.º 3 needs at least 8 years after the specialist title. -/
theorem senior_min_years (e c p : Bool) (yEsp yGrad : Nat)
    (hc : acquiresConsultor e c p yEsp = true)
    (hs : admissible ⟨true, true, yGrad⟩ .assistenteGraduadoSenior = true) : 8 ≤ yEsp + yGrad := by
  have := consultor_min_years e c p yEsp hc
  simp [admissible] at hs; omega

/-! ## Art. 7-B — list size in general and family medicine -/

/-- Source: DL 177/2009 [decreto] art. 7-B n.º 1 a) (vigor 2013-01-05). The assistente's list in general and family
medicine has at most 1900 users, corresponding to 2358 weighted units (main reading: both caps apply). Weighted
units in hundredths. -/
def listWithinCap (utentes unidadesPonderadas100 : Nat) : Bool :=
  decide (utentes ≤ 1900) && decide (unidadesPonderadas100 ≤ 235800)

/-- Source: DL 177/2009 [decreto] art. 7-B n.º 1 a) (vigor 2013-01-05). Alternative reading: only the head-count cap
binds, the 2358 weighted units being a stated equivalence. -/
def listWithinCapHeadcount (utentes _unidadesPonderadas100 : Nat) : Bool :=
  decide (utentes ≤ 1900)

theorem list_readings_differ :
    listWithinCap 1900 240000 = false ∧ listWithinCapHeadcount 1900 240000 = true := by decide

theorem list_main_stricter (u w : Nat) (h : listWithinCap u w = true) : listWithinCapHeadcount u w = true := by
  simp [listWithinCap, listWithinCapHeadcount] at *; exact h.1

/-! ## Art. 20 — working time -/

/-- Source: DL 177/2009 [decreto] art. 20 n.º 1 (vigor 2013-01-05). Normal working period: 8 hours a day and
40 hours a week. -/
def normalDailyHours : Nat := 8
/-- Source: DL 177/2009 [decreto] art. 20 n.º 1 (vigor 2013-01-05). Weekly normal working period, Monday to Friday. -/
def normalWeeklyHours : Nat := 40

/-- One week of the 8-week reference period of art. 20 n.º 2: normal urgency/ICU hours and the length of each
shift (jornada) worked there. -/
structure UrgencyWeek where
  hours : Nat
  shifts : List Nat
  deriving Repr

/-- Source: DL 177/2009 [decreto] art. 20 n.º 2 (vigor 2013-01-05). The 40-hour regime may require up to 18 weekly
normal hours in urgency, ICU and intermediate-care units, in up to two shifts of at most 12 hours each. -/
def urgencyWeekLawful (w : UrgencyWeek) : Bool :=
  decide (w.hours ≤ 18) && decide (w.shifts.length ≤ 2) && w.shifts.all (· ≤ 12) &&
    decide (w.shifts.foldl (· + ·) 0 = w.hours)

/-- Source: DL 177/2009 [decreto] art. 20 n.º 2 (vigor 2013-01-05). Over the 8-week reference period, urgency hours
beyond 144 are paid as overtime. -/
def urgencyOvertimeHours (totalUrgencyHours8Weeks : Nat) : Nat := totalUrgencyHours8Weeks - 144

theorem urgency_period_consistent : 18 * 8 = 144 := rfl

theorem two_shifts_cover_18 : urgencyWeekLawful ⟨18, [12, 6]⟩ = true := by decide

/-- Source: DL 177/2009 [decreto] art. 20 n.º 3 (vigor 2013-01-05). On average no more than 48 hours a week,
overtime included, over a 6-month reference period (total hours over `weeks` weeks). -/
def averageWithin48 (totalHours weeks : Nat) : Bool := decide (totalHours ≤ 48 * weeks)

/-- Source: DL 177/2009 [decreto] art. 20 n.º 4 (vigor 2013-01-05). When necessary, one single weekly period of up to
6 hours of extra work in urgency / ICU / intermediate care, on top of general overtime. -/
def urgencyExtraLawful (periods : Nat) (hours : Nat) : Bool := decide (periods ≤ 1) && decide (hours ≤ 6)

theorem max_weekly_within_48 (weeks extra : Nat) (h : urgencyExtraLawful 1 extra = true) :
    averageWithin48 ((normalWeeklyHours + extra) * weeks) weeks = true := by
  simp [urgencyExtraLawful, averageWithin48, normalWeeklyHours] at *
  have : (40 + extra) * weeks ≤ 48 * weeks := Nat.mul_le_mul_right _ (by omega)
  exact this

/-- Source: DL 177/2009 [decreto] art. 20 n.º 5 (vigor 2013-01-05). Urgency normal hours fall between 0h Monday and
24h Sunday: any weekday (0 = Monday … 6 = Sunday) is allowed, unlike the Monday–Friday rule of n.º 1. -/
def urgencyDayAllowed (weekday : Nat) : Bool := decide (weekday ≤ 6)

/-- Source: DL 177/2009 [decreto] art. 20 n.º 1 (vigor 2013-01-05). Ordinary normal work is organised Monday to
Friday. -/
def ordinaryDayAllowed (weekday : Nat) : Bool := decide (weekday ≤ 4)

/-! ## Art. 23 — direction, leadership, coordination -/

/-- Source: DL 177/2009 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Eligible for direction/leadership/coordination:
assistente graduado sénior, or, in duly justified cases, assistente graduado. -/
def eligibleForLeadership (c : Category) (casoFundamentado : Bool) : Bool :=
  match c with
  | .assistenteGraduadoSenior => true
  | .assistenteGraduado => casoFundamentado
  | .assistente => false

/-- Source: DL 177/2009 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Commission of service of three years, renewable
for equal periods: the end of the current term after `renewals` renewals, in years from the start. -/
def commissionEndYear (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Source: DL 177/2009 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Management functions prevail over clinical care
when they collide. -/
def prevailingActivity (managementDuty clinicalDuty : Bool) : Option String :=
  if managementDuty then some "management" else if clinicalDuty then some "clinical" else none

/-- A category held after admission under art. 15 implies the grade; for graduado and sénior that is consultor. -/
theorem leadership_requires_consultor (a : Applicant) (c : Category) (f : Bool)
    (hadm : admissible a c = true) (hel : eligibleForLeadership c f = true) : a.hasConsultor = true := by
  cases c <;> simp_all [admissible, eligibleForLeadership]

/-! ## Art. 24 — probation -/

/-- Source: DL 177/2009 [decreto] art. 24 n.º 1-2 (vigor 1900-01-01). Probation of an open-ended contract lasts 90
days; it counts as served when the contract was immediately preceded by an uncertain-term contract or commission of
service for specialised medical training with the same body. -/
def probationDaysRemaining (daysServed : Nat) (precededByTrainingBond immediately sameBody : Bool) : Nat :=
  if precededByTrainingBond && immediately && sameBody then 0 else 90 - daysServed

/-! ## Art. 25 — training leave -/

/-- Source: DL 177/2009 [decreto] art. 25 n.º 3-4 (vigor 1900-01-01). Paid training leave: up to 15 working days a
year when authorised (or the IRCT ceiling, if one is set); more than that only by the health minister (or delegate)
on a duly justified proposal for training of interest to the services. -/
def trainingLeaveLawful (workingDaysThisYear : Nat) (authorised : Bool) (irctCeiling : Option Nat)
    (ministerialGrant fundamentada interesseServicos : Bool) : Bool :=
  let cap := irctCeiling.getD 15
  authorised && (decide (workingDaysThisYear ≤ cap) ||
    (ministerialGrant && fundamentada && interesseServicos))

/-! ## Art. 35 — final provision -/

/-- Source: DL 177/2009 [decreto] art. 35 n.º 2 (vigor 1900-01-01). DL 324/99 and DL 325/99 stop applying to the
medical career once the collective agreement of n.º 1 is in force. -/
def oldRegimesApply (irctStart : Option Date) (today : Date) : Bool :=
  match irctStart with
  | none => true
  | some s => decide (today < s)

/-- Regimes listed in art. 35 n.º 4 a)-d). -/
inductive LegacyRegime | estatutoSNSArts20a22 | dl324_99 | dl325_99 | dl73_90Art47
  deriving DecidableEq, Repr

/-- Source: DL 177/2009 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Situations constituted under one of the listed
regimes before, or within 24 months from, the decree's entry into force (`entry`, a parameter) are safeguarded. -/
def safeguarded (entry constituted : Date) (_r : LegacyRegime) : Bool :=
  decide (constituted ≤ ⟨entry.y + 2, entry.m, entry.d⟩)

/-- Source: DL 177/2009 [decreto] art. 35 n.º 5 (vigor 1900-01-01). Access competitions pending at entry into force
remain valid until the vacancies are filled by the selected candidates. -/
def pendingCompetitionValid (pendingAtEntry vacanciesFilled : Bool) : Bool :=
  pendingAtEntry && !vacanciesFilled

end Law.Acts.DL_177_2009.P007
