import Law.Common

/-!
# Varios batch 1990 — Madeira/Azores regional decrees (TSDT points, glyphosate, dentists,
pedestrian routes, ambulance crews, health auxiliaries)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DLR 8/2019/M` (Madeira, TSDT careers):
  - art. 3 (vigor 2023-08-04): points per year 2004–2017 (1.5; −1 for negative evaluation; a
    higher recognised curricular weighting for 2004–2007), minimum six months of effective service,
    which absences are not effective service, carry-over of excess points, and the DL 25/2019
    transition not resetting points (`yearHalfPoints`, `effectiveMonths`, `pointsAfterChange`,
    `excessCarried`).
  - art. 3-B (vigor 2026-05-04) n.º 2–3: eligibility for moving from a virtual position to the next
    position of the single table, and the effects date (`repositionEligible`, `nextPosition`).
  - art. 5 (vigor 1900-01-01): share of the remuneration increment paid per month and the phased
    payment plan of arrears (`incrementShare`, `arrearsPlan`).
* `DLR 28/2020/A` (Azores, glyphosate in public spaces):
  - art. 3-B (vigor 2025-01-09): exceptional authorisation, its prior assessment and the 8-day
    prior written notice to three services (`exceptionalAuthorised`).
  - art. 4 (vigor 1900-01-01): one-year deadline for alternative methods (`art4Deadline`).
  - art. 5 (vigor 1900-01-01): coima frame 2 500–25 000 € (`glyphosateCoima`).
* `DLR 11/2021/M` (Madeira, dentist career): art. 5 (grades), art. 15 (admission), art. 17
  (180-day probation), art. 20 (working time), art. 21 (management posts, 3-year commissions).
* `DLR 24/2022/M` (Madeira, pedestrian routes): art. 2 (PR ≤ 30 km / GR), art. 13 (coima frames,
  deposit), art. 14 (15-day hearing, 20-day voluntary payment), art. 16 (destination of coimas).
* `DLR 37/2023/M` (Madeira, non-urgent ambulance crews): art. 2 (50 h course, 25 h recertification
  every 5 years, group 2 licence), art. 3 (schooling by birth date), art. 11 (coordinator
  commission of 3 years), art. 14 (90-day probation), art. 17 (7 h / 35 h).
* `DLR 38/2023/M` (Madeira, health auxiliary technicians): art. 2 (schooling by birth date),
  art. 9 (coordinator commission of 3 years), art. 11 (90-day probation), art. 14 (7 h / 35 h).

## Modelling choices
* Points in half-points (`Int`), so 1.5 = 3 and −1 = −2. Service per year in whole months; the
  absence threshold "superiores a seis meses" is `> 6`.
* DLR 8/2019/M entry into force: art. 7 "no dia seguinte ao da sua publicação"; publication
  2019-08-06 (DB header), so 2019-08-07; "mês seguinte" is September 2019.
* Art. 5 n.º 1 a) "com o acréscimo de 75 %" is read as 75 % of the remuneration increment.
* DLR 28/2020/A entry into force 2021-01-01 (art. 7). The one-year deadline of art. 4 is taken as
  the same calendar date one year later (2022-01-01).
* 8-day notice of art. 3-B n.º 3: calendar days between the written communication and the start
  of the application.
* Coimas in cents. Judgments ("situações de risco", "casos devidamente fundamentados",
  "gravidade da infração") are named `Bool` inputs.
* Birth-date bands (DLR 37/2023/M art. 3, DLR 38/2023/M art. 2) depend only on the birth year
  (cut-offs are 31 Dec / 1 Jan).

## Theorems
* `eligible_iff_absence_le_six`: with n.º 6 and n.º 7 combined, a year counts iff the excluded
  absences are at most six months; `absence_cliff`: six months of unpaid leave lose nothing,
  seven lose the whole year's points.
* `exceptionB_only_2004_2007`, `exceptionB_ge_default`.
* `arrearsPlan_total`: the arrears plan sums to 100 %.
* `art3B_overlaps_art4`: after 2022-01-01 an application authorised under art. 3-B is also within
  the literal scope of art. 4 (note, below).
* `seniorGraduated_needs_ten_years`: assistente graduado sénior needs ≥ 10 years from the
  specialist grade (5 as specialist before consultor + 5 as assistente graduado).
* `urgency_cap_below_overtime_threshold` (see Findings): under DLR 11/2021/M art. 20 the normal
  urgency work in an 8-week period is at most 96 h, below the 144 hours of the payment clause.
  `unpaid_band`: that clause alone pays nothing between 97 and 144 hours (see Notes).
  `national_threshold_matches`: 144 = 18 × 8, the DL 177/2009 art. 20 n.º 2 cap.
* `pedestrian_frames_touch`: the n.º 2 maximum equals the n.º 1 minimum for both kinds of person.
* `schooling_same`: DLR 37/2023/M art. 3 and DLR 38/2023/M art. 2 impose the same requirement;
  `schooling_monotone`.
* `dentist_probation_double`: 180 vs 90 days.

## Notes (not findings)
* DLR 28/2020/A art. 4 (transitional, never amended) reads "todo o processo de controlo de ervas
  espontâneas, em espaços públicos, deve ser feito com recurso a métodos alternativos", while
  arts. 3-A/3-B (vigor 2025-01-09) ban glyphosate only in urban zones, leisure spaces and roads
  with buffer strips, and authorise exceptional use. Art. 3-B is special and later, and art. 5 n.º 3
  refers to "artigos 1.º a 4.º" as a whole, so the coima is modelled on uses banned by art. 3-A and
  not authorised by art. 3-B. Art. 5 n.º 3 has a single frame for natural and legal persons.
* DLR 8/2019/M art. 3-B n.º 3 dates effects to the entry into force of Lei 34/2021, which is not
  stated in the article; it is a parameter.
* DLR 8/2019/M art. 5 n.º 1: whether the unpaid 25 % of May–November 2019 is later due is not said;
  n.º 2 covers only arrears "vencidos e não pagos" since 2018-01-01.
* `unpaid_band` is only arithmetic on the 144-hour clause. The hours between 96 and 144 do not stay
  unpaid: DLR 11/2021/M art. 20 n.º 4 keeps the «obrigação de prestar trabalho suplementar nos
  termos gerais». Art. 2 covers dentists «vinculados por contrato de trabalho, nos termos do Código
  do Trabalho», and by art. 268 n.º 1 of that Código (Lei 7/2009, annex) «O trabalho suplementar até
  100 horas anuais é pago pelo valor da retribuição horária» with increases; n.º 2 does the same
  above 100 hours.

## Findings
* `urgency_cap_below_overtime_threshold`: DLR 11/2021/M [decreto] art. 20 n.º 2 has two numbers that
  do not match. The normal work in urgency services is «até 12 horas de trabalho semanal normal»,
  which gives 96 hours in the «período de referência de 8 semanas», but the clause on extraordinary
  work is for what «exceda as 144 horas do período normal de trabalho». The 144 hours are 18 × 8,
  the value of DL 177/2009 art. 20 n.º 2 («até 18 horas de trabalho semanal normal»), which has the
  same clause.

## Left out
* DLR 8/2019/M art. 3 n.º 3 (no curricular weighting in place of the points); art. 3-B n.º 1
  (applies the regime of DL 25/2019) and n.º 4 (revoked).
* DLR 28/2020/A art. 5 n.ºs 1-2 (inspection and competence).
* DLR 11/2021/M art. 5 n.º 3 (regulation by portaria); art. 20 n.º 5 and the weekdays of n.º 1 (when
  the working week runs); art. 21 n.º 3 (care work kept while in a management post).
* DLR 24/2022/M art. 2 n.ºs 1 and 3 (numbering, requirements set by portaria); art. 13 n.º 3 (which
  accessory sanctions), the 48 hours of n.º 4, the return of the deposit in n.º 5 and n.ºs 7-11
  (service of notices); art. 14 n.º 1 (content of the order) and who does the works of n.º 3;
  art. 16 n.º 1 (competence).
* DLR 37/2023/M art. 2 n.º 3 (changes by despacho); art. 11 n.ºs 2-3 (complexity grade, functions);
  art. 17 n.ºs 2-4 (week of five and a half days, start of the week, records).
* DLR 38/2023/M art. 9 n.ºs 2-3 (complexity grade, functions); art. 14 n.ºs 2-5 (services from
  Monday to Sunday, week of five and a half days, start of the week, records).
-/

namespace Law.Acts.Varios.P1990

open Law

/-! ## DLR 8/2019/M art. 3 — points -/

/-- Source: DLR 8/2019/M [corpo] art. 3 n.º 7 (vigor 2023-08-04). Months of effective service in a year: only absences longer than six months for unpaid leave or mobility with suspended bond are discounted. -/
def effectiveMonths (excludedAbsence : Nat) : Nat :=
  if excludedAbsence > 6 then 12 - excludedAbsence else 12

/-- Source: DLR 8/2019/M [corpo] art. 3 n.º 6 (vigor 2023-08-04). A year earns points only with at least six months of effective service. -/
def yearCounts (excludedAbsence : Nat) : Bool := effectiveMonths excludedAbsence ≥ 6

/-- Source: DLR 8/2019/M [corpo] art. 3 n.º 1 (vigor 2023-08-04). Points (in half-points) for a year: 1.5 for 2004–2017, regardless of bond or evaluation; n.º 2 a) −1 for a negative evaluation; n.º 2 b) for 2004–2007, a higher recognised curricular-weighting score prevails; n.º 6 needs six months of service. `none` outside 2004–2017. -/
def yearHalfPoints (year : Nat) (excludedAbsence : Nat) (negative : Bool)
    (curricularHalf : Option Int) : Option Int :=
  if year < 2004 ∨ 2017 < year then none
  else if !yearCounts excludedAbsence then some 0
  else if negative then some (-2)
  else match curricularHalf with
    | some c => if year ≤ 2007 ∧ c > 3 then some c else some 3
    | none => some 3

/-- Source: DLR 8/2019/M [corpo] art. 3 n.º 4 (vigor 2023-08-04). At a mandatory change of position after 2018-01-01, points accumulated by 2017-12-31 beyond those required carry over. -/
def excessCarried (accumulated required : Int) : Int :=
  if accumulated > required then accumulated - required else 0

/-- Source: DLR 8/2019/M [corpo] art. 3 n.º 5 (vigor 2023-08-04). Points kept after a repositioning: the transition to position 1 / level 15 of técnico superior (DL 25/2019 art. 4) is not a change of position, so points are kept; any other change resets them. -/
def pointsAfterChange (accumulated : Int) (isDL25Transition : Bool) : Int :=
  if isDL25Transition then accumulated else 0

theorem eligible_iff_absence_le_six (a : Nat) : yearCounts a = true ↔ a ≤ 6 := by
  unfold yearCounts effectiveMonths
  by_cases h : a > 6 <;> simp [h] <;> omega

theorem absence_cliff :
    yearHalfPoints 2010 6 false none = some 3 ∧ yearHalfPoints 2010 7 false none = some 0 := by
  decide

theorem exceptionB_only_2004_2007 (y a : Nat) (c : Int) (h : 2008 ≤ y) (h2 : y ≤ 2017) :
    yearHalfPoints y a false (some c) = yearHalfPoints y a false none := by
  unfold yearHalfPoints
  have : ¬ (y < 2004 ∨ 2017 < y) := by omega
  simp only [this, if_false]
  split <;> try rfl
  have : ¬ (y ≤ 2007 ∧ c > 3) := by omega
  simp [this]

theorem exceptionB_ge_default (y a : Nat) (c : Int) (p : Int)
    (h : yearHalfPoints y a false (some c) = some p) (hc : yearCounts a = true) : p ≥ 3 := by
  unfold yearHalfPoints at h
  simp only [hc, Bool.not_true] at h
  split at h
  · simp at h
  · simp at h
    split at h <;> simp at h <;> omega

/-! ## DLR 8/2019/M art. 3-B — virtual positions -/

/-- Source: DLR 8/2019/M [corpo] art. 3-B n.º 2 (vigor 2026-05-04). Eligible: transitioned under DL 25/2019 art. 3 n.º 1 c) to técnico superior, ≥ 11 years in the current and former técnico principal category on 2022-12-31, and left in a virtual position. -/
def repositionEligible (transitionedUnderC : Bool) (seniorityYears20221231 : Nat)
    (virtualPosition : Bool) : Bool :=
  transitionedUnderC && seniorityYears20221231 ≥ 11 && virtualPosition

/-- Source: DLR 8/2019/M [corpo] art. 3-B n.º 2 (vigor 2026-05-04). The next nearest position of the single table above the virtual remuneration (`table` in ascending order). -/
def nextPosition (table : List Nat) (virtualPay : Nat) : Option Nat :=
  table.find? (fun p => p > virtualPay)

/-- Source: DLR 8/2019/M [corpo] art. 3-B n.º 3 (vigor 2026-05-04). Effects date of the n.º 2 repositioning: the entry into force of Lei 34/2021 (a parameter, not stated in the article). -/
def repositionEffects (lei34EntryIntoForce : Date) : Date := lei34EntryIntoForce

/-! ## DLR 8/2019/M art. 5 — payments -/

/-- Entry into force of DLR 8/2019/M (art. 7: day after publication on 2019-08-06). -/
def dlr8EntryIntoForce : Date := ⟨2019, 8, 7⟩

/-- Source: DLR 8/2019/M [corpo] art. 5 n.º 1 (vigor 1900-01-01). Percentage of the remuneration increment due for month (y, m): 75 % from May 2019 (paid from the month after entry into force, i.e. September 2019, with arrears to May), 100 % from December 2019. -/
def incrementShare (y m : Nat) : Nat :=
  let k := y * 12 + m
  if k ≥ 2019 * 12 + 12 then 100 else if k ≥ 2019 * 12 + 5 then 75 else 0

/-- Source: DLR 8/2019/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Phased plan for arrears since 2018-01-01: (year, month, %): 10 % the month after entry into force, 10 % Oct 2019, then 20 % in May/Oct 2020 and May/Oct 2021. -/
def arrearsPlan : List (Nat × Nat × Nat) :=
  [(2019, 9, 10), (2019, 10, 10), (2020, 5, 20), (2020, 10, 20), (2021, 5, 20), (2021, 10, 20)]

theorem arrearsPlan_total : (arrearsPlan.map (fun x => x.2.2)).foldl (· + ·) 0 = 100 := by decide

theorem incrementShare_monotone : ∀ y₁ m₁ y₂ m₂,
    y₁ * 12 + m₁ ≤ y₂ * 12 + m₂ → incrementShare y₁ m₁ ≤ incrementShare y₂ m₂ := by
  intro y₁ m₁ y₂ m₂ h
  unfold incrementShare
  simp only
  split <;> split <;> (try split) <;> (try split) <;> omega

/-! ## DLR 28/2020/A — glyphosate -/

/-- Source: DLR 28/2020/A [corpo] art. 3-B (vigor 2025-01-09). Exceptional authorisation in limited areas covered by art. 3-A, to prevent or correct risk (n.º 1), with a prior assessment by a responsible technician (n.º 2), accompanied by the description (applicator, dates, area) and communicated in writing at least 8 days before the application to the environment and forestry services and the GNR SEPNA (n.º 3). -/
def exceptionalAuthorised (limitedArea riskSituation priorAssessment descriptionIncluded : Bool)
    (notifiedEnv notifiedForest notifiedGNR : Bool) (communication start : Date) : Bool :=
  limitedArea && riskSituation && priorAssessment && descriptionIncluded &&
  notifiedEnv && notifiedForest && notifiedGNR &&
  decide (communication.toDays + 8 ≤ start.toDays)

/-- Entry into force of DLR 28/2020/A (art. 7). -/
def dlr28EntryIntoForce : Date := ⟨2021, 1, 1⟩

/-- Source: DLR 28/2020/A [corpo] art. 4 (vigor 1900-01-01). Within one year of entry into force all weed control in public spaces must use alternative methods: from this date on the obligation applies. -/
def art4Deadline : Date := ⟨2022, 1, 1⟩

/-- Source: DLR 28/2020/A [corpo] art. 4 (vigor 1900-01-01). Art. 4 read literally: a chemical (non-alternative) weed control in a public space on date `d` breaches it once the deadline has passed. -/
def art4Breach (publicSpace alternativeMethod : Bool) (d : Date) : Bool :=
  publicSpace && !alternativeMethod && decide (art4Deadline ≤ d)

/-- Source: DLR 28/2020/A [corpo] art. 5 n.º 3 (vigor 1900-01-01). Coima frame in cents (2 500 € – 25 000 €) for using glyphosate in public spaces contrary to arts. 1–4; modelled as a use banned by art. 3-A and not authorised under art. 3-B. `none` when no contraordenação. -/
def glyphosateCoima (bannedByArt3A authorisedArt3B : Bool) : Option (Cents × Cents) :=
  if bannedByArt3A && !authorisedArt3B then some (250000, 2500000) else none

theorem art3B_overlaps_art4 :
    exceptionalAuthorised true true true true true true true ⟨2025, 3, 1⟩ ⟨2025, 3, 9⟩ = true ∧
    art4Breach true false ⟨2025, 3, 9⟩ = true := by decide

theorem notice_seven_days_insufficient :
    exceptionalAuthorised true true true true true true true ⟨2025, 3, 1⟩ ⟨2025, 3, 8⟩ = false := by
  decide

/-! ## DLR 11/2021/M — dentist career -/

/-- Source: DLR 11/2021/M [decreto] art. 5 n.º 1 (vigor 1900-01-01). Specialist grade: completed higher academic training and registration with the Ordem dos Médicos Dentistas. -/
def specialistGrade (trainingCompleted omdRegistered : Bool) : Bool :=
  trainingCompleted && omdRegistered

/-- Source: DLR 11/2021/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). Consultant grade via a competition requiring, cumulatively, five years of effective work as specialist, curricular evaluation and the competence test. -/
def consultantGrade (yearsAsSpecialist : Nat) (curricularOk testOk : Bool) : Bool :=
  decide (yearsAsSpecialist ≥ 5) && curricularOk && testOk

inductive DentistCategory | assistente | graduado | graduadoSenior
  deriving DecidableEq, Repr

/-- Source: DLR 11/2021/M [decreto] art. 15 (vigor 1900-01-01). Admission: assistente needs the specialist grade; assistente graduado the consultant grade; sénior the consultant grade plus five years as assistente graduado. -/
def admissible : DentistCategory → (specialist consultant : Bool) → (yearsAsGraduado : Nat) → Bool
  | .assistente, s, _, _ => s
  | .graduado, _, c, _ => c
  | .graduadoSenior, _, c, y => c && decide (y ≥ 5)

/-- Years after obtaining the specialist grade (specialist years, then consultant/graduado years). -/
def seniorAdmissibleAt (yearsAsSpecialistBeforeConsultant yearsAsGraduado : Nat) (cur test : Bool) :
    Bool :=
  admissible .graduadoSenior true (consultantGrade yearsAsSpecialistBeforeConsultant cur test)
    yearsAsGraduado

theorem seniorGraduated_needs_ten_years (s g : Nat) (c t : Bool)
    (h : seniorAdmissibleAt s g c t = true) : s + g ≥ 10 := by
  unfold seniorAdmissibleAt admissible consultantGrade at h
  simp at h
  omega

/-- Source: DLR 11/2021/M [decreto] art. 17 (vigor 1900-01-01). Probation of an open-ended contract: 180 days, deemed served if immediately preceded by a fixed-term contract. -/
def dentistProbationDays (precededByFixedTerm : Bool) : Nat :=
  if precededByFixedTerm then 0 else 180

/-- Source: DLR 11/2021/M [decreto] art. 20 n.º 1-3 (vigor 1900-01-01). Normal period 8 h/day, 40 h/week, Mon–Fri; up to 12 h/week normal urgency work in at most two shifts of ≤ 12 h; average ≤ 48 h/week (incl. supplementary) over 6 months. -/
structure DentistWeek where
  maxDailyNormal : Nat
  weeklyNormal : Nat
  urgencyNormal : Nat
  urgencyShifts : List Nat

def dentistWeekOk (w : DentistWeek) : Bool :=
  w.maxDailyNormal ≤ 8 && w.weeklyNormal ≤ 40 && w.urgencyNormal ≤ 12 &&
  w.urgencyShifts.length ≤ 2 && w.urgencyShifts.all (· ≤ 12)

/-- Source: DLR 11/2021/M [decreto] art. 20 n.º 3 (vigor 1900-01-01). Average ≤ 48 h/week over the 6-month reference period (total hours vs number of weeks). -/
def dentistAverageOk (totalHours weeks : Nat) : Bool := totalHours ≤ 48 * weeks

/-- Source: DLR 11/2021/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). Hours paid as extraordinary in the 8-week reference period: those beyond 144. -/
def dentistExtraordinaryPaid (urgencyHours8w : Nat) : Nat := urgencyHours8w - 144

/-- Source: DLR 11/2021/M [decreto] art. 20 n.º 4 (vigor 1900-01-01). When needed, one weekly urgency period of up to 6 h of supplementary work. -/
def dentistUrgencySupplementOk (h : Nat) : Bool := h ≤ 6

/-- Finding (numbers that do not match): normal urgency work over the 8-week period is at most 8 ×
12 = 96 h, below the 144 hours of the payment clause. -/
theorem urgency_cap_below_overtime_threshold (ws : List DentistWeek) (h8 : ws.length = 8)
    (hok : ∀ w ∈ ws, dentistWeekOk w = true) :
    (ws.map (·.urgencyNormal)).foldl (· + ·) 0 ≤ 96 ∧ 96 < 144 := by
  have key : ∀ (l : List DentistWeek) (acc : Nat), (∀ w ∈ l, dentistWeekOk w = true) →
      (l.map (·.urgencyNormal)).foldl (· + ·) acc ≤ acc + 12 * l.length := by
    intro l
    induction l with
    | nil => intro acc _; simp
    | cons w t ih =>
      intro acc hall
      have hw := hall w (by simp)
      unfold dentistWeekOk at hw
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hw
      have := ih (acc + w.urgencyNormal) (fun x hx => hall x (by simp [hx]))
      simp only [List.map_cons, List.foldl_cons, List.length_cons]
      omega
  have := key ws 0 hok
  omega

/-- Arithmetic only, not a finding (see the header notes): the 144-hour clause alone pays nothing
for urgency hours in (96, 144]. The general rules on supplementary work (n.º 4) apply to them. -/
theorem unpaid_band (h : Nat) (h1 : 96 < h) (h2 : h ≤ 144) : dentistExtraordinaryPaid h = 0 := by
  unfold dentistExtraordinaryPaid; omega

/-- Source: DL 177/2009 [decreto] art. 20 n.º 2 (vigor 2013-01-05). National doctors' regime: up to 18 h/week normal urgency work, same 144-hour payment threshold over 8 weeks. -/
def nationalUrgencyCap : Nat := 18

theorem national_threshold_matches : nationalUrgencyCap * 8 = 144 ∧ 12 * 8 = 96 := by decide

/-- Source: DLR 11/2021/M [decreto] art. 21 (vigor 1900-01-01). Management posts: open to assistente graduado sénior, or assistente graduado in duly justified cases (n.º 1); held in 3-year renewable commissions (n.º 2). -/
def dentistManagementEligible (c : DentistCategory) (dulyJustified : Bool) : Bool :=
  match c with
  | .graduadoSenior => true
  | .graduado => dulyJustified
  | .assistente => false

/-- Source: DLR 11/2021/M [decreto] art. 21 n.º 2 (vigor 1900-01-01). End year of the k-th 3-year commission term (k = 0 first term), renewable for equal periods. -/
def dentistCommissionEnd (startYear k : Nat) : Nat := startYear + 3 * (k + 1)

/-! ## DLR 24/2022/M — pedestrian routes -/

inductive RouteClass | PR | GR deriving DecidableEq, Repr

/-- Source: DLR 24/2022/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Pequena Rota up to and including 30 km (in metres: ≤ 30 000), Grande Rota above. -/
def routeClass (lengthMetres : Nat) : RouteClass :=
  if lengthMetres ≤ 30000 then .PR else .GR

/-- Source: DLR 24/2022/M [corpo] art. 13 n.º 1 (vigor 2025-07-03). Coima frame (cents) for the n.º 1 a)–f) offences: 250–2 500 € natural persons, 500–10 000 € legal persons. -/
def routeCoimaN1 (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (50000, 1000000) else (25000, 250000)

/-- Source: DLR 24/2022/M [corpo] art. 13 n.º 2 (vigor 2025-07-03). Coima frame (cents) for entering/staying without paying the fee or refusing to show the receipt: 50–250 € natural, 150–500 € legal persons. -/
def routeCoimaN2 (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (15000, 50000) else (5000, 25000)

/-- Source: DLR 24/2022/M [corpo] art. 13 n.º 4-6 (vigor 2025-07-03). Deposit when notified on the spot: the minimum coima, within 48 h. -/
def routeDeposit (n2Offence legalPerson : Bool) : Cents :=
  if n2Offence then (routeCoimaN2 legalPerson).1 else (routeCoimaN1 legalPerson).1

/-- Source: DLR 24/2022/M [corpo] art. 13 n.º 6 (vigor 2025-07-03). Deposit made and no defence in time: the deposit becomes payment and the case is closed, unless an accessory sanction applies (then the case continues limited to it). -/
inductive DepositOutcome | closedPaid | continuesForAccessory | proceeds
  deriving DecidableEq, Repr

def depositOutcome (deposited defencePresented accessoryApplicable : Bool) : DepositOutcome :=
  if deposited && !defencePresented then
    (if accessoryApplicable then .continuesForAccessory else .closedPaid)
  else .proceeds

/-- Source: DLR 24/2022/M [corpo] art. 14 n.º 2 (vigor 1900-01-01). Hearing before a restoration order: 15 days from notification. -/
def restorationHearingEnd (notified : Date) : Date := notified.addDays 15

/-- Source: DLR 24/2022/M [corpo] art. 14 n.º 3-4 (vigor 1900-01-01). Costs of restoration works done for the offender go to tax enforcement if not paid within 20 days of notification. -/
def costsEnforceable (notified today : Date) (paid : Bool) : Bool :=
  !paid && decide ((notified.addDays 20) < today)

/-- Source: DLR 24/2022/M [corpo] art. 16 n.º 2 (vigor 1900-01-01). Share of coima proceeds (percent) to (instructing entity, promoter): 50/50 when the promoter is in the regional/local administration and responsible for maintenance under art. 7, else 100/0. -/
def coimaSplit (promoterPublicAndMaintains : Bool) : Nat × Nat :=
  if promoterPublicAndMaintains then (50, 50) else (100, 0)

theorem pedestrian_frames_touch (lp : Bool) : (routeCoimaN2 lp).2 = (routeCoimaN1 lp).1 := by
  cases lp <;> decide

/-! ## DLR 37/2023/M and DLR 38/2023/M -/

/-- Source: DLR 37/2023/M [decreto] art. 2 (vigor 1900-01-01). Qualification: course of ≥ 50 h (n.º 1), recertification of 25 h every five years (n.º 2), group 2 driving licence (n.º 4). -/
def ambulanceQualified (courseHours : Nat) (yearsSinceLastCert : Nat) (recertHours : Nat)
    (group2Licence : Bool) : Bool :=
  decide (courseHours ≥ 50) && group2Licence &&
  (decide (yearsSinceLastCert < 5) || decide (recertHours ≥ 25))

/-- Source: DLR 37/2023/M [decreto] art. 3 (vigor 1900-01-01). Minimum school year by birth year: ≤ 1966 → 4.º, 1967–1980 → 6.º, ≥ 1981 → 9.º. -/
def ambulanceMinSchooling (birthYear : Nat) : Nat :=
  if birthYear ≤ 1966 then 4 else if birthYear ≤ 1980 then 6 else 9

/-- Source: DLR 38/2023/M [decreto] art. 2 (vigor 1900-01-01). Minimum school year by birth year: ≤ 1966 → 4.º, 1967–1980 → 6.º, ≥ 1981 → 9.º. -/
def auxiliaryMinSchooling (birthYear : Nat) : Nat :=
  if birthYear ≤ 1966 then 4 else if birthYear ≤ 1980 then 6 else 9

theorem schooling_same (y : Nat) : ambulanceMinSchooling y = auxiliaryMinSchooling y := rfl

theorem schooling_monotone (a b : Nat) (h : a ≤ b) :
    auxiliaryMinSchooling a ≤ auxiliaryMinSchooling b := by
  unfold auxiliaryMinSchooling
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Source: DLR 37/2023/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Coordinator commission of three years, renewable: end year of the k-th term. -/
def ambulanceCoordinatorEnd (startYear k : Nat) : Nat := startYear + 3 * (k + 1)

/-- Source: DLR 38/2023/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Coordinator commission of three years, renewable: end year of the k-th term. -/
def auxiliaryCoordinatorEnd (startYear k : Nat) : Nat := startYear + 3 * (k + 1)

/-- Source: DLR 37/2023/M [decreto] art. 14 (vigor 1900-01-01). Probation of an open-ended contract: 90 days, deemed served if immediately preceded by a fixed-term contract. -/
def ambulanceProbationDays (precededByFixedTerm : Bool) : Nat :=
  if precededByFixedTerm then 0 else 90

/-- Source: DLR 38/2023/M [decreto] art. 11 (vigor 1900-01-01). Probation of an open-ended contract: 90 days, deemed served if immediately preceded by a fixed-term contract. -/
def auxiliaryProbationDays (precededByFixedTerm : Bool) : Nat :=
  if precededByFixedTerm then 0 else 90

theorem dentist_probation_double (b : Bool) :
    dentistProbationDays b = 2 * ambulanceProbationDays b ∧
    ambulanceProbationDays b = auxiliaryProbationDays b := by
  cases b <;> decide

/-- Source: DLR 37/2023/M [decreto] art. 17 n.º 1-3 (vigor 1900-01-01). Normal period 7 h/day and 35 h/week, Monday–Sunday; two rest days "sempre que possível" and a 5.5-day week under manifest need are not encoded (judgment); week runs Monday 0 h to Sunday 24 h. -/
def ambulanceWeekOk (maxDaily weekly : Nat) : Bool := maxDaily ≤ 7 && weekly ≤ 35

/-- Source: DLR 38/2023/M [decreto] art. 14 n.º 1-4 (vigor 1900-01-01). Normal period 7 h/day and 35 h/week, Monday–Sunday (including urgency, ICU and extended health-centre hours), 5.5-day week possible under manifest need. -/
def auxiliaryWeekOk (maxDaily weekly : Nat) : Bool := maxDaily ≤ 7 && weekly ≤ 35

end Law.Acts.Varios.P1990
